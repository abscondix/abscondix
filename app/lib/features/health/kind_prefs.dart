/// 健康域种类字典（2026-09-12 分类中心统一化 + 重命名支持）：
/// user_prefs KV=JSON 数组 `[{"id":"exam","name":"体检"}...]`（**id 稳定**=
/// 行上存储值，name=显示名可改）；旧格式 `["exam",...]` 自动兼容（id=name）。
/// 重命名只改 name——历史行存 id，显示自动跟随（预置键无字典项时回落 l10n）。
library;

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/health_dao.dart';
import '../../data/prefs_dao.dart';
import '../settings/layout_prefs.dart'
    show prefsDaoProvider, prefsChangesProvider;

const kPrefExamKinds = 'health_exam_kinds';
const kPrefMetricKinds = 'health_metric_kinds';

class KindEntry {
  const KindEntry({required this.id, required this.name});
  final String id; // 稳定标识=行存储值
  final String name; // 显示名（可重命名）
}

List<KindEntry> get kDefaultExamKinds =>
    [for (final k in const ['exam', 'blood', 'imaging', 'other']) KindEntry(id: k, name: k)];
List<KindEntry> get kDefaultMetricKinds =>
    [for (final k in HealthDao.metricTypes) KindEntry(id: k, name: k)];

Future<List<KindEntry>> _load(Ref ref, String key, List<KindEntry> defaults) async {
  final raw = await ref.watch(prefsDaoProvider).get(key);
  if (raw == null || raw.trim().isEmpty) return defaults;
  try {
    final list = jsonDecode(raw) as List;
    final entries = <KindEntry>[];
    for (final e in list) {
      if (e is String) {
        // 旧格式（id=name）：无缝升级读取
        if (e.trim().isNotEmpty) entries.add(KindEntry(id: e, name: e));
      } else if (e is Map && e['id'] is String) {
        entries.add(KindEntry(id: e['id'] as String, name: (e['name'] as String?) ?? e['id'] as String));
      }
    }
    return entries.isEmpty ? defaults : entries;
  } catch (_) {
    return defaults;
  }
}

/// 检查记录种类（表单下拉/显示/分类中心共用；跨端 pull 后自动跟随）
final examKindsProvider = FutureProvider<List<KindEntry>>((ref) {
  ref.watch(prefsChangesProvider);
  return _load(ref, kPrefExamKinds, kDefaultExamKinds);
});

/// 体检指标类型（同上）
final metricTypesProvider = FutureProvider<List<KindEntry>>((ref) {
  ref.watch(prefsChangesProvider);
  return _load(ref, kPrefMetricKinds, kDefaultMetricKinds);
});

/// id→显示名映射（显示跟随重命名的查询面）
// 只收**已改名**项（name != id）：默认态映射为空 → 显示函数回落 l10n 预置名
// （防默认 name=id 把「血糖」顶成裸 id——widget_test 实锚）
final examKindNamesProvider = FutureProvider<Map<String, String>>((ref) async {
  ref.watch(prefsChangesProvider);
  return {
    for (final e in await ref.watch(examKindsProvider.future))
      if (e.name != e.id) e.id: e.name,
  };
});

final metricKindNamesProvider = FutureProvider<Map<String, String>>((ref) async {
  ref.watch(prefsChangesProvider);
  return {
    for (final e in await ref.watch(metricTypesProvider.future))
      if (e.name != e.id) e.id: e.name,
  };
});

Future<void> saveKindList(PrefsDao prefs, String key, List<KindEntry> kinds) async {
  await prefs.set(key, jsonEncode([
        for (final e in kinds) {'id': e.id, 'name': e.name},
      ]));
}

/// 重命名（只改 name，id 不动——历史行显示自动跟随）
Future<void> renameKind(PrefsDao prefs, String key, List<KindEntry> kinds,
    String id, String newName) async {
  await saveKindList(prefs, key, [
    for (final e in kinds) e.id == id ? KindEntry(id: e.id, name: newName) : e,
  ]);
}
