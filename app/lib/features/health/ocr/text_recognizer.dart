/// 端上 OCR——转文字记录（2026-09-10）。
///
/// 合规红线：**健康数据不出设备**——识别全部端上完成（Android：
/// ML Kit 中文模型 v2，离线 bundled，免费）；云 OCR 不进方案。
///
/// 平台门控（照 master_key.dart 直连条件 import 实锚写法）：
/// - 生产入口 `ocrRecognizerProvider`（本文件）经条件 import 取平台工厂：
///   IO 平台 → ocr_io.dart（仅 Android 真正启用；Windows 桌面 supported=false）
///   Web    → ocr_stub.dart（supported=false）
/// - VM 单测跑在 Windows：编译进 ocr_io 但 isAndroid=false → supported=false，
///   永不触 ML Kit 平台通道；widget 测试用 provider override 注入 fake。
library;

import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'ocr_stub.dart' if (dart.library.io) 'ocr_io.dart' as ocrimpl;

/// 文字识别器抽象（S1 契约）。
abstract class TextRecognizer {
  /// 当前平台是否可用（仅 Android=true；web/desktop=false → UI 无入口）
  bool get supported;

  /// 识别图片字节，返回拼接文本。
  /// - 成功：返回识别文本（可能为空串=图中无文字）
  /// - 初始化失败/异常：返回 null（不抛——调用方轻提示，不阻断）
  Future<String?> recognize(Uint8List imageBytes);

  /// 释放原生资源（审查 CR-B4-009：ML Kit 识别器单例，provider onDispose 调用）。
  /// 默认 no-op；持有原生资源的实现自行覆盖。
  void close() {}
}

/// 平台工厂由条件 import 实现（ocr_io / ocr_stub 同名符号）。
TextRecognizer createPlatformTextRecognizer() => ocrimpl.createTextRecognizer();

/// OCR 识别器 provider（测试 override 注入 fake 三态：文本/空/异常）。
final ocrRecognizerProvider = Provider<TextRecognizer>((ref) {
  final recognizer = createPlatformTextRecognizer();
  ref.onDispose(recognizer.close);
  return recognizer;
});
