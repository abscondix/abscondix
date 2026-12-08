/// 剪贴板统一件（2026-10-22 抽象批）。
///
/// 背景：13 处裸 `Clipboard.setData` 散落，敏感内容（密码/恢复码/token/
/// 邀请码/领取材料）与普通文本不分——vault 与恢复码各有 30s 自动清空实现
/// （两份相似代码=统一律违规）。收口：敏感复制自动限时清空（CR-B5-001
/// 语义：读到不同内容跳过、读取被拦/异常一律清——隐私优先）。
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;

import 'config.dart' show clipboardClearSec;
import 'ui.dart' show shouldClearClipboard, showAppSnackBar;

/// 全局清空定时器：新敏感复制覆盖旧的（旧Timer取消，避免重复清新内容）。
Timer? _clearTimer;

/// 复制到剪贴板。
/// - [sensitive]=true：[clipboardClearSec] 秒后自动清空（密码/恢复码/token/
///   邀请码/应急包领取材料等凭证类**必传 true**）；清空不随页面退出取消
///   （离开页面仍清=安全语义）。
/// - [toastMessage] 非空且 [context] 可用：复制成功后弹统一 SnackBar。
Future<void> copyToClipboard(
  String text, {
  bool sensitive = false,
  String? toastMessage,
  BuildContext? context,
}) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (toastMessage != null && context != null && context.mounted) {
    showAppSnackBar(context, message: toastMessage);
  }
  if (!sensitive) return;
  _clearTimer?.cancel();
  _clearTimer = Timer(Duration(seconds: clipboardClearSec()), () async {
    var clear = true;
    try {
      final data = await Clipboard.getData('text/plain');
      clear = shouldClearClipboard(data?.text, text);
    } catch (_) {
      clear = true; // 读取异常：隐私优先（宁可误清，不残留）
    }
    if (!clear) return;
    try {
      await Clipboard.setData(const ClipboardData(text: ''));
    } catch (_) {/* 平台拒绝：尽力而为 */}
  });
}
