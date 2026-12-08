/// io 版 exitApp：iOS 用 exit(0)——SystemNavigator.pop 在 iOS 上
/// 无反应（2026-11-29 真机实锚：同意门「退出应用」点了没动静）；
/// Android 沿用 SystemNavigator.pop（标准退出路径）。
library;

import 'dart:io' show Platform, exit;

import 'package:flutter/services.dart' show SystemNavigator;

Future<void> exitApp() async {
  if (Platform.isIOS) {
    exit(0);
  }
  await SystemNavigator.pop();
}
