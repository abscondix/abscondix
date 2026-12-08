import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/crypto/web_dbk.dart'
    show webDbkStartupPending, webMirrorRead, webMirrorWrite;
import '../../../data/app_db.dart';
import '../ledger/providers.dart' show dbProvider;

/// UI 语言（2026-09-01 i18n 基建）。
///
/// 语义：
/// - state == null → 跟随操作系统语言（本机中文即中文）
/// - state 为手选 Locale → 持久化到 meta KV（key: [kMetaUiLocale]）
/// - 占位语种（fr/ar/es，无 arb）经 [resolve] 映射为英文显示；
///   原始选择仍被持久化，将来补齐 arb 后无缝生效
/// - 未知的系统语言在 MaterialApp 层兜底英文（localeResolutionCallback）
class LocaleNotifier extends StateNotifier<Locale?> {
  LocaleNotifier(this._db, {Locale? initial}) : super(initial) {
    restored = initial != null ? Future.value() : _restore();
  }

  /// 语言恢复完成信号（main 等待它后再播种——种子语言依赖 ui_locale meta）
  late final Future<void> restored;

  static const kMetaUiLocale = 'ui_locale';
  static const kSystemValue = 'system';

  /// 语言选择器条目（语言名用各自原生名，不随界面语言翻译——通用惯例）。
  /// 2026-11-21：八语言全量 ARB（核心 key 已翻译，其余英文兜底渐进）。
  static const choices = <(String, String, bool)>[
    ('system', '', true),
    ('zh', '中文', true),
    ('en', 'English', true),
    ('es', 'Español', true),
    ('ja', '日本語', true),
    ('de', 'Deutsch', true),
    ('fr', 'Français', true),
    ('pt', 'Português', true),
    ('ar', 'العربية', true),
    // 2026-11-30 五语言批（一档 ru/id/it/tr + 二档提档 pl）
    ('ru', 'Русский', true),
    ('id', 'Bahasa Indonesia', true),
    ('it', 'Italiano', true),
    ('tr', 'Türkçe', true),
    ('pl', 'Polski', true),
  ];

  /// 已提供 arb 的语种（= MaterialApp.supportedLocales）
  /// 2026-11-30 五语言批：+ ru/id/it/tr/pl（13 语言）
  static const translated = [
    'zh', 'en', 'es', 'ja', 'de', 'fr', 'pt', 'ar',
    'ru', 'id', 'it', 'tr', 'pl',
  ];

  final AppDb _db;

  Future<void> _restore() async {
    // 影子配置优先（批次4 web at-rest）：密文库冷启动锁门期 db 读挂起，
    // mirror 即终值；gate 放行后 main 延迟任务 invalidate 本 provider 校正。
    // 非 web 平台 mirror 恒 null 且不 pending，直接走 db。
    final m = webMirrorRead(kMetaUiLocale);
    if (m != null && m != kSystemValue && mounted) state = resolve(m);
    if (await webDbkStartupPending()) return;
    final v = await _db.getMeta(kMetaUiLocale);
    if (v == null) {
      await _maybeInheritEntryLang(); // URL ?lang 语言继承（2026-11-30）
      return;
    }
    if (v == kSystemValue || !mounted) return;
    state = resolve(v);
  }

  /// web 端 URL ?lang 语言继承（2026-11-30）：URL 带 lang 参数（部署方
  /// 入口/转发链接可显式指定语言）且本机从未选择过语言（ui_locale meta
  /// 空）时，作为首次语言意向持久化；已选过（含显式「跟随系统」）则不
  /// 覆盖——App 内偏好优先。仅 web 端：原生端无 URL 语义。
  Future<void> _maybeInheritEntryLang() async {
    if (!kIsWeb) return;
    final code = Uri.base.queryParameters['lang'];
    if (code == null || !translated.contains(code)) return;
    await _db.setMeta(kMetaUiLocale, code);
    webMirrorWrite(kMetaUiLocale, code); // 影子同步（锁门期语言快照同款）
    if (mounted) state = resolve(code);
  }

  /// 手选语言（null = 跟随系统）并持久化
  Future<void> set(Locale? locale) async {
    state = locale;
    final code = locale == null ? kSystemValue : locale.languageCode;
    await _db.setMeta(kMetaUiLocale, code);
    webMirrorWrite(kMetaUiLocale, code); // 影子同步（web 锁门期语言快照）
  }

  /// 按语种 code 手选（选择器入口）：占位语种持久化**原始选择**（如 fr），
  /// 界面暂显英文；将来补齐该语种 arb 后无需任何迁移即自动生效。
  /// 注：选择器高亮显示的是"当前生效语言"（占位语种显示 English），属预期。
  Future<void> setByCode(String code) async {
    await _db.setMeta(kMetaUiLocale, code);
    webMirrorWrite(kMetaUiLocale, code); // 影子同步（web 锁门期语言快照）
    if (mounted) state = resolve(code);
  }

  /// 原始选择 → MaterialApp 实际使用的 locale：
  /// 占位语种映射英文；已翻译语种原样返回；'system' → null（跟系统）
  static Locale? resolve(String code) {
    if (code == kSystemValue) return null;
    if (translated.contains(code)) return Locale(code);
    return null;
  }
}

final localeProvider =
    StateNotifierProvider<LocaleNotifier, Locale?>((ref) {
  return LocaleNotifier(ref.watch(dbProvider));
});
