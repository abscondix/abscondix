/// 布局偏好统一存取（2026-09-12 偏好同步化重构）：
/// 存储从 meta（本地、不参与同步）迁到 `user_prefs`（E2EE 门控可同步——
/// 手机改布局 web 随行生效）；meta 存量值首读一次性搬迁；「默认布局」开关=
/// 开时忽略自定义序（自定义保留，关开关即恢复）。
/// tab 布局与仪表盘卡布局共用同一模式/函数（项目决策：所有布局同款交互）。
library;

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/app_db.dart';
import '../../data/prefs_dao.dart';
import '../ledger/providers.dart' show dbProvider;

final prefsDaoProvider = Provider<PrefsDao>((ref) => PrefsDao(ref.watch(dbProvider).rs));

/// 偏好域变更流（本地写 + 跨端 pull 合并均触发）——各偏好 provider 声明
/// 依赖此流即得「一端改、他端同步后自动跟随」（2026-09-12 真机实锚：pull
/// 合并不刷新 FutureProvider，布局不跟随——此流是跟随的根驱动）。
final prefsChangesProvider = StreamProvider<void>(
    (ref) => ref.watch(prefsDaoProvider).watchChanges());

/// user_prefs 键（值=JSON 有序数组；'!' 前缀=隐藏原位；开关键=同名 + '_default'）
const kPrefTabLayout = 'tab_layout';
const kPrefDashLayout = 'dash_layout';

String _bare(String s) => s.startsWith('!') ? s.substring(1) : s;

/// 解析布局 JSON（纯函数，可测）：未知 id 剔除、新 id 补尾；损坏/空→默认序
List<String> parseLayout(String? raw, List<String> defaults) {
  if (raw == null || raw.trim().isEmpty) return List.of(defaults);
  try {
    final parsed = (jsonDecode(raw) as List).whereType<String>().toList();
    final known = parsed
        .map((s) => s.startsWith('!') ? '!${_bare(s)}' : s)
        .where((s) => defaults.contains(_bare(s)))
        .toList();
    final covered = known.map(_bare).toSet();
    final newIds = defaults.where((id) => !covered.contains(id));
    return [...known, ...newIds];
  } catch (_) {
    return List.of(defaults);
  }
}

/// 读存储序（含 meta→user_prefs 一次性搬迁；搬迁后 meta 清空防回退）
Future<List<String>> loadLayoutStored(
    PrefsDao prefs, AppDb db, String key, List<String> defaults) async {
  var raw = await prefs.get(key);
  if (raw == null) {
    final legacy = await db.getMeta(key);
    if (legacy != null && legacy.trim().isNotEmpty) {
      await prefs.set(key, legacy);
      await db.setMeta(key, null);
      raw = legacy;
    }
  }
  return parseLayout(raw, defaults);
}

/// 「默认布局」开关（开=忽略自定义用默认序；自定义序保留）
Future<bool> loadUseDefault(PrefsDao prefs, String key) async =>
    await prefs.get('$key$_kDefaultSuffix') == '1';

const _kDefaultSuffix = '_default';

Future<void> saveUseDefault(PrefsDao prefs, String key, bool useDefault) async {
  await prefs.set('$key$_kDefaultSuffix', useDefault ? '1' : null);
}

/// 保存自定义布局（items 含 '!' 原位前缀）+ 开关，一次落库
Future<void> saveLayout(
    PrefsDao prefs, String key, List<String> items, bool useDefault) async {
  await prefs.set(key, jsonEncode(items));
  await saveUseDefault(prefs, key, useDefault);
}

/// 生效序（开关开→默认序；否则存储序）
List<String> effectiveLayout(List<String> stored, bool useDefault, List<String> defaults) =>
    useDefault ? List.of(defaults) : stored;
