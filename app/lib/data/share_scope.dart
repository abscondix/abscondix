/// share_scope——家庭共享「共享范围」的显式配置（unify U1a；
/// 树形粒度 domain/container/row）。
///
/// 一行=一个共享决定：{domain, level, table?, ref?, group}——**一组一行**
/// （多组共享=同 key 多行，各自进组随 GDEK 同步，组内成员各自可见）。
/// 行本身是 records 路由 `share_scope` 的组行（group_id=所涉组）。
/// uuid 由 key 确定性派生（幂等 upsert + 多端 LWW 收敛到同一行）。
///
/// 粒度矩阵（拍板④）：
/// - ledger：domain=全域记账｜container(table=books,ref=账本uuid)｜row(table=transactions)
/// - items：domain=全域物品｜container(item_categories,ref=分类uuid=子树语义)｜row(items)
/// - schedules：domain=全域日程｜row（无容器级）
/// - health：domain=全域健康｜container(table=health_*，ref 空=该类型）｜row(health_*)
/// - vault：仅 row（拍板⑨）
library;

import 'dart:convert' show utf8;

import 'package:crypto/crypto.dart';

import 'row_store.dart';

/// 五域名（vault 无 domain/container 级，但域名单仍用于 row 级 key）
const kShareDomains = ['ledger', 'items', 'schedules', 'health', 'vault'];

const kScopeLevelDomain = 'domain';
const kScopeLevelContainer = 'container';
const kScopeLevelRow = 'row';

/// ledger 域的表集（domain 级共享覆盖面）
const _ledgerTables = {'books', 'categories', 'transactions', 'accounts'};
/// items 域的表集
const _itemsTables = {'items', 'item_events', 'item_categories'};
/// health 域的表集
const _healthTables = {
  'health_visits',
  'health_metrics',
  'health_medications',
  'health_exams',
};

class ShareScopeEntry {
  const ShareScopeEntry({
    required this.uuid,
    required this.domain,
    required this.level,
    required this.group,
    this.table,
    this.ref,
    this.ownerId,
  });

  final String uuid;
  final String domain;
  final String level;
  final String group;
  final String? table;
  final String? ref;

  /// scope 创建者（二轮 Bug2 修复）：域/容器级自动入组**只对创建者生效**——
  /// A 勾「日程全域」只共享 A 的日程；B 收到该 scope 仅供展示，
  /// B 的新增不自动入组（谁的行谁做主）。
  final String? ownerId;

  /// 本机视角是否「自己的 scope」（owner 缺省='me' 本机未真实化数据）
  bool ownTo(String? myUid) {
    final o = ownerId ?? 'me';
    return o == 'me' || o.isEmpty || o == myUid;
  }

  static String keyOf(String domain, String level, String? table, String? ref,
          String group, {String? owner}) =>
      '$domain|$level|${table ?? ''}|${ref ?? ''}|$group'
      '${owner == null ? '' : '|$owner'}';

  /// 确定性 uuid：同 key 全端派生一致（幂等 upsert + LWW 收敛）。
  /// [owner] 非空=**属主分行**（CR-B1-005：两成员对同一域/容器节点共享时
  /// 各自独立成行，互不顶替；null=存量 legacy 行派生，读兼容/移除兜底用）。
  static String uuidOf(String domain, String level, String? table, String? ref,
      String group, {String? owner}) {
    final h = sha256.convert(
        utf8.encode(keyOf(domain, level, table, ref, group, owner: owner)));
    return 'ss_${h.toString().substring(0, 28)}';
  }

  static ShareScopeEntry? fromWire(Map<String, Object?> j) {
    final domain = j['domain'] as String?;
    final level = j['level'] as String?;
    final group = j['group'] as String?;
    if (domain == null || level == null || group == null) return null;
    return ShareScopeEntry(
      uuid: j['uuid'] as String,
      domain: domain,
      level: level,
      group: group,
      table: j['table'] as String?,
      ref: j['ref'] as String?,
      ownerId: j['owner_id'] as String?,
    );
  }

  Map<String, Object?> toWire({required String createdAt, required String updatedAt, String ownerId = 'me'}) => {
        'uuid': uuid,
        'owner_id': ownerId,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'deleted': false,
        'domain': domain,
        'level': level,
        'table': table,
        'ref': ref,
        'group': group,
      };
}

/// 本地有效（未删）scope 行全集。
/// CR-A4-004：空表快速路径（SQL 探测不读 payload）——无 scope 用户的写入
/// 钩子不再每次全表扫描+逐行解密。
Future<List<ShareScopeEntry>> loadScopes(RowStore rs) async {
  if (!await rs.hasRows('share_scope')) return const [];
  final out = <ShareScopeEntry>[];
  for (final row in await rs.scan('share_scope')) {
    if (row['deleted'] == true) continue;
    final e = ShareScopeEntry.fromWire(row);
    if (e != null) out.add(e);
  }
  return out;
}

/// items 分类祖先链（含自身）
Future<Set<String>> _categoryChain(RowStore rs, String? catUuid) async {
  final out = <String>{};
  var cur = catUuid;
  while (cur != null && cur.isNotEmpty && !out.contains(cur)) {
    out.add(cur);
    final c = await rs.byUuid('item_categories', cur);
    if (c == null) break;
    cur = c['parent_uuid'] as String?;
  }
  return out;
}

/// 单条 scope 是否覆盖某新行
Future<bool> _covers(
    RowStore rs, ShareScopeEntry s, String table, Map<String, Object?> row) async {
  switch (s.domain) {
    case 'ledger':
      if (!_ledgerTables.contains(table)) return false;
      if (s.level == kScopeLevelDomain) return true;
      if (s.level == kScopeLevelContainer) {
        return table == 'transactions' && s.ref == row['book_uuid'];
      }
      return s.level == kScopeLevelRow &&
          s.table == table &&
          s.ref == row['uuid'];
    case 'items':
      if (!_itemsTables.contains(table)) return false;
      if (s.level == kScopeLevelDomain) return true;
      if (s.level == kScopeLevelContainer) {
        // 子树语义：分类自身/子孙分类挂的物品/物品的事件，祖先链含 ref 即覆盖
        final chain = await _categoryChain(
            rs, row['category_uuid'] as String? ?? row['parent_uuid'] as String?);
        return chain.contains(s.ref);
      }
      return s.level == kScopeLevelRow &&
          s.table == table &&
          s.ref == row['uuid'];
    case 'schedules':
      if (table != 'schedules') return false;
      if (s.level == kScopeLevelDomain) return true;
      return s.level == kScopeLevelRow && s.ref == row['uuid'];
    case 'health':
      if (!_healthTables.contains(table)) return false;
      if (s.level == kScopeLevelDomain) return true;
      if (s.level == kScopeLevelContainer) {
        return s.table == table; // 类型级：表名即类型，ref 空
      }
      return s.level == kScopeLevelRow &&
          s.table == table &&
          s.ref == row['uuid'];
    case 'vault':
      // 拍板⑨：仅单条；新行无既有 scope 命中（单条共享行本身已带标记）
      return s.level == kScopeLevelRow &&
          s.table == table &&
          s.ref == row['uuid'];
  }
  return false;
}

/// 新行入组判定：按本地 share_scope 配置返回应并入的组集合（写入钩子用）。
/// **只应用 myUid 自己的 scope**（二轮 Bug2 修复：他人创建的域/容器 scope
/// 仅供展示，不驱动本机新行自动入组）。空=无匹配（零 scope 快速路径）。
Future<Set<String>> scopeGroupsForNewRow(
    RowStore rs, String table, Map<String, Object?> row,
    {String? myUid}) async {
  final scopes = await loadScopes(rs);
  if (scopes.isEmpty) return const <String>{};
  final out = <String>{};
  for (final s in scopes) {
    if (!s.ownTo(myUid)) continue; // 他人的 scope 不入组
    if (await _covers(rs, s, table, row)) out.add(s.group);
  }
  return out;
}

/// 上级（域/容器级）scope 是否把该行覆盖进指定组——行级取消共享的守卫
/// （2026-10-01 验收后批治本）：上级覆盖中的单条取消=数据出组+墓碑，但
/// scope 仍覆盖该行（未来编辑按钩子重新入组）→ B 端「消失又复活」、
/// A 端树仍显示已共享——三处矛盾。只认 myUid 自己的 scope（与
/// scopeGroupsForNewRow 同口径）。
Future<bool> ancestorScopeCovers(
    RowStore rs, String table, Map<String, Object?> row, String group,
    {String? myUid}) async {
  for (final s in await loadScopes(rs)) {
    if (s.group != group || s.level == kScopeLevelRow) continue;
    if (!s.ownTo(myUid)) continue;
    if (await _covers(rs, s, table, row)) return true;
  }
  return false;
}
