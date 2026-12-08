import Flutter
import UIKit
import Vision

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    // 端上 OCR（2026-10-19 A 方案）：Apple Vision 系统框架——替代 MLKit
    // （MLKit 无 iOS 模拟器 slice；iOS 本就不该依赖它）。健康数据不出设备
    // 红线不变：识别全在端上、字节不落盘（内存直传）。
    VisionOcr.register(with: engineBridge.pluginRegistry.registrar(forPlugin: "VisionOcr")!)
    // 录屏防护（2026-10-23 批）：iOS 无系统级截屏禁止 API——录屏检测+遮蔽
    CaptureGuard.register(
      with: engineBridge.pluginRegistry.registrar(forPlugin: "CaptureGuard")!)
  }
}

/// Vision OCR 通道（abscondix/ocr）：recognize(bytes) -> String（行以 \n 拼接）
enum VisionOcr {
  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "abscondix/ocr", binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { call, result in
      guard call.method == "recognize" else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard let args = call.arguments as? [String: Any],
            let data = args["bytes"] as? FlutterStandardTypedData else {
        result(FlutterError(code: "bad_args", message: "bytes required", details: nil))
        return
      }
      recognize(data.data) { text in
        DispatchQueue.main.async { result(text) }
      }
    }
  }

  /// 异步识别（后台队列——不阻塞主线程）。失败回 nil（S1 契约：不抛）。
  static func recognize(_ data: Data, completion: @escaping (String?) -> Void) {
    DispatchQueue.global(qos: .userInitiated).async {
      let request = VNRecognizeTextRequest()
      request.recognitionLevel = .accurate
      request.usesLanguageCorrection = true
      request.recognitionLanguages = ["zh-Hans", "en-US"]
      let handler = VNImageRequestHandler(data: data, options: [:])
      do {
        try handler.perform([request])
        let lines = (request.results ?? []).compactMap {
          $0.topCandidates(1).first?.string
        }
        completion(lines.joined(separator: "\n"))
      } catch {
        completion(nil)
      }
    }
  }
}

/// 录屏防护通道（abscondix/capture-guard，2026-10-23 批）：iOS 无系统级截屏
/// 禁止 API（Android FLAG_SECURE 同类物不存在）——能做的=**录屏检测+遮蔽**
/// （UIScreen.isCaptured）。native 主动推 capturedChanged(bool) → Flutter
/// 侧盖全屏遮罩（core/secure_screen.dart 的 captureGuard）。截屏（系统
/// 截图）无法拦截——iOS 平台能力边界（AGENTS 已文档化）。
enum CaptureGuard {
  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "abscondix/capture-guard", binaryMessenger: registrar.messenger())

    func push(_ captured: Bool) {
      channel.invokeMethod("capturedChanged", arguments: captured)
    }
    // 初始态 + 变化推送（主线程保证 channel 调用安全）
    DispatchQueue.main.async { push(UIScreen.main.isCaptured) }
    NotificationCenter.default.addObserver(
      forName: UIScreen.capturedDidChangeNotification, object: nil,
      queue: .main
    ) { _ in
      push(UIScreen.main.isCaptured)
    }
  }
}
