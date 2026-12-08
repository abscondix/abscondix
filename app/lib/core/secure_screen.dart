/// 防截屏/录屏（审查 CR-B5-010；2026-10-22 批次3 全局默认化）：仅 Android
/// 生效（FLAG_SECURE——系统截图/录屏/最近任务预览均被屏蔽）；iOS/Web/桌面
/// no-op（iOS 无系统级截屏禁止 API，录屏遮蔽/后台遮罩属增强另批）。
/// 任何失败静默降级（不影响功能）。
library;

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart' show ValueNotifier;
import 'package:flutter/services.dart' show MethodChannel;

import '../data/app_db.dart' show AppDb;

/// 与 MainActivity 的 abscondix/secure 通道对应。
Future<void> setSecureScreen(bool on) async {
  if (!secureScreenSupported) return;
  try {
    await const MethodChannel('abscondix/secure')
        .invokeMethod<void>('setSecure', on);
  } catch (_) {/* 通道缺失/平台拒绝：安全降级为不启用 */}
}

/// 防截屏能力探测（设置项显隐）：Android（FLAG_SECURE 禁截屏/录屏）与
/// iOS（录屏检测+遮蔽；2026-10-24 开关联动——放开开关=录屏显示内容）。
bool get secureScreenSupported =>
    !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);

/// 全局默认态应用（2026-10-22 项目决策：**默认禁止截屏**，用户可手动
/// 允许）。meta `allow_screenshot`：'1'=允许（FLAG_SECURE off）。
/// 启动（main）与设置开关切换、vault 离屏恢复三处调用。
Future<void> applySecureDefault(AppDb db) async {
  final allow = await db.getMeta('allow_screenshot') == '1';
  allowScreenCaptureNotifier.value = allow; // iOS 录屏遮蔽同开关联动
  await setSecureScreen(!allow);
}

/// iOS 录屏防护（2026-10-23 批；2026-10-24 开关联动）：iOS 无系统级截屏
/// 禁止 API——录屏检测（native 推 capturedChanged）+ 全屏遮蔽
/// （MaterialApp.builder 消费本 notifier）。Android/Web 上恒 false（no-op）。
/// 用户放开「允许截屏」（meta allow_screenshot=1，三端同开关）时**不遮蔽**
/// ——iOS 开关语义=「录屏时显示内容」，与 Android「允许截屏」对称。
final screenCapturedNotifier = ValueNotifier<bool>(false);

/// 允许截屏开关快照（applySecureDefault 时更新——遮蔽判定用，不读 db）
final allowScreenCaptureNotifier = ValueNotifier<bool>(false);

bool _captureGuardInited = false;

/// 初始化录屏防护（main 里 iOS 平台调用；幂等）。
void initScreenCaptureGuard() {
  if (_captureGuardInited) return;
  if (!kIsWeb && defaultTargetPlatform != TargetPlatform.iOS) return;
  _captureGuardInited = true;
  const MethodChannel('abscondix/capture-guard')
      .setMethodCallHandler((call) async {
    if (call.method == 'capturedChanged' && call.arguments is bool) {
      screenCapturedNotifier.value = call.arguments as bool;
    }
    return null;
  });
}
