/// 运行环境判定（2026-09-24 前台周期同步批）：widget 测试环境跳过周期 Timer——
/// periodic Timer 在 testWidgets 收尾必炸（pending timer 断言，pitfalls 同类）。
/// web 无 dart:io：Platform.environment 访问抛 UnsupportedError → catch 归 false。
library;

import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;

bool _detect() {
  if (kIsWeb) return false;
  try {
    // 值形态平台差异（2026-10-18 实锚）：Windows flutter test 注入 '1'，
    // Mac 注入 'true'——旧判 == '1' 在 Mac 恒 false（缩略图短路失效→
    // widget 测试 codec pending 挂死）。两种形态都认。
    final v = Platform.environment['FLUTTER_TEST'];
    return v == '1' || v == 'true';
  } catch (_) {
    return false;
  }
}

final bool _inTestEnv = _detect();

/// 是否运行在 `flutter test` 环境（VM 测试进程带 FLUTTER_TEST=1）。
bool get isInTestEnv => _inTestEnv;

/// 截图测试模式（验收批 2026-10-18 真机截图机制）：`--dart-define=
/// SCREENSHOT_MODE=1` 构建（仅 flutter drive 采集时传）——跳过全局锁门
/// 与隐私首问（真机数据有主口令，冷启动锁门挡驱动实锚）。发布构建不传
/// 该 define=恒 false，零影响。
const bool kScreenshotMode = bool.fromEnvironment('SCREENSHOT_MODE') ||
    // bool.fromEnvironment 只认 "true"/"false"——"1" 形态兼容（与
    // FLUTTER_TEST 平台差异同款坑：实测 env=1 时 bool 得 false）
    String.fromEnvironment('SCREENSHOT_MODE') == '1';
