/// 域格布局服务（2026-10-14 件⑤·四域统一模块）：
/// 每域内 segmented 格的**显隐+顺序+默认格**与**最近格**持久化。
///
/// 设计定稿：
/// - meta 单键 `domain_layout`：`{"<domain>":{"order":[...],"off":[...],"default":"<id>"}}`
///   ——单键整存原子性好，避免多键半写态。
/// - meta 单键 `domain_last_tab`：`{"<domain>":"<id>"}`——再次进入=最近格。
/// - 域按格性质分两档能力（统一接入、能力适配）：
///   * **固定格域**（health 三格 / today 四格）：完整布局编辑（显隐/排序/默认）
///   * **动态格域**（ledger=books / items=kinds+固定三格混合）：布局意义弱
///     ——只做 last_tab 持久化（在哪删的去哪找同哲学：格是数据投影不是配置）
/// - 格一律以**稳定字符串 id**标识（非 index）——重排/增删后 index 语义漂移，
///   provider/布局/last_tab 全链 id 语义。
/// - 新域接入三步：①定义 `List<String> kXxTabIds`（顺序=默认序）②seg provider
///   用 id 语义 ③菜单挂「编辑布局」（固定格域）。apply() 对未知 id 容错补尾。
library;

import 'dart:convert';

import '../data/app_db.dart';

const _kLayoutMeta = 'domain_layout';
const _kLastTabMeta = 'domain_last_tab';

/// 布局（单域）：order=全量 id 的期望序（off 的也含在内——序保完整），
/// off=隐藏格集合，defaultTab=默认格 id（必须不在 off 中）。
class DomainLayout {
  final List<String> order;
  final Set<String> off;
  final String? defaultTab;

  const DomainLayout({required this.order, required this.off, this.defaultTab});

  Map<String, dynamic> toJson() => {
        'order': order,
        'off': off.toList(),
        if (defaultTab != null) 'default': defaultTab,
      };

  static DomainLayout? fromJson(Map<String, dynamic> j) {
    final order = j['order'];
    if (order is! List) return null;
    final ids = [for (final x in order) '$x'];
    if (ids.isEmpty) return null;
    final offJ = j['off'];
    final off = offJ is List ? {for (final x in offJ) '$x'} : <String>{};
    final d = j['default'];
    return DomainLayout(
        order: ids, off: off, defaultTab: d is String ? d : null);
  }
}

/// 读某域布局（null=未配置=全默认）
Future<DomainLayout?> readDomainLayout(AppDb db, String domain) async {
  final raw = await db.getMeta(_kLayoutMeta);
  if (raw == null || raw.isEmpty) return null;
  try {
    final j = jsonDecode(raw);
    if (j is! Map<String, dynamic>) return null;
    final d = j[domain];
    if (d is! Map<String, dynamic>) return null;
    return DomainLayout.fromJson(d);
  } catch (_) {
    return null; // 损坏容错=默认布局
  }
}

/// 写某域布局（整键合并写——他域不动）
Future<void> saveDomainLayout(AppDb db, String domain, DomainLayout layout) async {
  final raw = await db.getMeta(_kLayoutMeta);
  var root = <String, dynamic>{};
  if (raw != null && raw.isNotEmpty) {
    try {
      final j = jsonDecode(raw);
      if (j is Map<String, dynamic>) root = j;
    } catch (_) {/* 损坏重整 */}
  }
  root[domain] = layout.toJson();
  await db.setMeta(_kLayoutMeta, jsonEncode(root));
}

/// 删某域布局键（2026-10-16 修复：编辑器「默认布局」原实现写入显式默认
/// 布局而非删键——重进编辑器 layout!=null → 开关显示未开启（功能等效、
/// UI 假错实锚）。真删键=「无自定义」语义干净，读取回落全量默认序。）
Future<void> deleteDomainLayout(AppDb db, String domain) async {
  final raw = await db.getMeta(_kLayoutMeta);
  if (raw == null || raw.isEmpty) return;
  try {
    final j = jsonDecode(raw);
    if (j is! Map<String, dynamic>) return;
    j.remove(domain);
    await db.setMeta(_kLayoutMeta, jsonEncode(j));
  } catch (_) {/* 损坏重整：不动 */}
}

/// 布局应用到全量格 id 列表：按 order 重排（未记录的补尾）+滤 off；
/// 全滤空时回退全量（防把域锁死）。返回应用后的可见格 id 序列。
List<String> applyTabs(List<String> fullIds, DomainLayout? layout) {
  if (layout == null) return List.of(fullIds);
  final known = fullIds.toSet();
  final ordered = [
    for (final id in layout.order)
      if (known.contains(id) && !layout.off.contains(id)) id,
    ...fullIds.where((id) => !layout.order.contains(id) && !layout.off.contains(id)),
  ];
  return ordered.isEmpty ? List.of(fullIds) : ordered;
}

/// 可见格里解析默认格：布局 default（合法且可见）> 全量第一个可见 > fullIds.first
String resolveDefaultTab(List<String> visibleIds, DomainLayout? layout) {
  final d = layout?.defaultTab;
  if (d != null && visibleIds.contains(d)) return d;
  return visibleIds.first;
}

/// 读某域最近格（null=未记录——调用方回落默认格）
Future<String?> readLastTab(AppDb db, String domain) async {
  final raw = await db.getMeta(_kLastTabMeta);
  if (raw == null || raw.isEmpty) return null;
  try {
    final j = jsonDecode(raw);
    if (j is! Map<String, dynamic>) return null;
    final v = j[domain];
    return v is String && v.isNotEmpty ? v : null;
  } catch (_) {
    return null;
  }
}

/// 写某域最近格（整键合并写）
Future<void> saveLastTab(AppDb db, String domain, String tabId) async {
  final raw = await db.getMeta(_kLastTabMeta);
  var root = <String, dynamic>{};
  if (raw != null && raw.isNotEmpty) {
    try {
      final j = jsonDecode(raw);
      if (j is Map<String, dynamic>) root = j;
    } catch (_) {/* 损坏重整 */}
  }
  root[domain] = tabId;
  await db.setMeta(_kLastTabMeta, jsonEncode(root));
}
