import 'dart:ui' show PlatformDispatcher;

import '../data/app_db.dart';

/// 种子播种语言（方案 B，2026-09-01）：预置数据（词典/分类树/默认账本）首次播种时
/// 按此选套。手选语言（meta `ui_locale`）优先；未选 = 跟随系统语言；
/// 非 zh 一律英文。已播种数据不随界面语言变化（数据稳定性）。
/// key 与 LocaleNotifier.kMetaUiLocale 一致（跨模块字面量，勿改名）。
Future<String> seedLang(AppDb db) async {
  final uiLocale = await db.getMeta('ui_locale');
  if (uiLocale != null && uiLocale != 'system') return uiLocale;
  final sys = PlatformDispatcher.instance.locale.languageCode;
  return sys == 'zh' ? 'zh' : 'en';
}
