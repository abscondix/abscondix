/// 账本共享服务（批4 + V2b/C1 + V3 C3/C2 + **多组**）：
/// - **共享**（book / 整域 / 单条 / 类别子树）：给相关行**并入**目标组（`group_id` 列存
///   逗号分隔多组 → 一行可同时共享到多个组；V3 多组）。
/// - **取消共享**：清除该行**全部组**归属，并向每个组各推一条墓碑（家人软删）。
/// - 分类/账户 GC：取消后不再被**任何**共享行引用者一并取消。
/// - server 零改动：多组由客户端按组展开成多份 wire 行（server 每份 `user_id=组 ID`）。
library;

import 'dart:convert';

import '../../core/crypto/field_cipher.dart';
import '../../core/crypto/group_key.dart';
import '../../core/errors.dart';
import '../../core/time.dart';
import '../../data/app_db.dart';
import '../../data/row_store.dart';
import '../../data/share_scope.dart';
import '../items/photo_store.dart';
import '../sync/meta_keys.dart';
import 'group_key_store.dart';
import 'group_service.dart';
import 'tombstone_queue.dart';
import '../../core/diag_log.dart' show diagLog;

/// 行级取消共享与上级 scope 冲突（2026-10-01 验收后批治本）：
/// 数据会出组+推墓碑，但域/容器 scope 仍覆盖该行——未来任何编辑按写入
/// 钩子重新入组 → B 端「消失又复活」、A 端树仍显示已共享（祖先态）——
/// 三处互相矛盾。取消须先撤销上级（树 UI 已禁用行勾选，此处为服务层
/// 同源守卫——legacy/多点路径同一规则）。
class GroupShareConflictException extends AppException {
  /// 审查 B1 P3：由裸 Exception 收编 `AppException`——code 走统一 l10n 出口
  /// （此前 UI 侧 `'$e'` 只显示硬编码中文，en 用户看中文）。
  GroupShareConflictException() : super('share_conflict_ancestor');

  @override
  String toString() => message ?? 'share_conflict_ancestor';
}

/// 共享节点种类（M1-8 去重：share/unshare 两门面共用同一 (domain,level) 映射）
enum ShareNodeKind {
  domain,
  book,
  itemCategory,
  healthType,
  transaction,
  item,
  schedule,
  healthRow,
  vaultRow,
}

/// (domain, level) → 节点种类；非法组合=null（调用方保留完整错误文案）。
ShareNodeKind? shareNodeKindOf(String domain, String level) =>
    switch ((domain, level)) {
      ('ledger', 'domain') ||
      ('items', 'domain') ||
      ('schedules', 'domain') ||
      ('health', 'domain') =>
        ShareNodeKind.domain,
      ('ledger', 'container') => ShareNodeKind.book,
      ('items', 'container') => ShareNodeKind.itemCategory,
      ('health', 'container') => ShareNodeKind.healthType,
      ('ledger', 'row') => ShareNodeKind.transaction,
      ('items', 'row') => ShareNodeKind.item,
      ('schedules', 'row') => ShareNodeKind.schedule,
      ('health', 'row') => ShareNodeKind.healthRow,
      ('vault', 'row') => ShareNodeKind.vaultRow,
      _ => null,
    };

class GroupSharingService {
  GroupSharingService(this.db, this._groups, this._keyStore);

  final AppDb db;
  final GroupService _groups;
  final GroupKeyStore _keyStore;

  Future<FieldCipher> _cipher(String groupId) async {
    final cached = await _keyStore.cipherFor(groupId);
    if (cached != null) return cached;
    await _groups.gdekFor(groupId); // 拉自己组信封 → 解 GDEK → 缓存
    final c = await _keyStore.cipherFor(groupId);
    if (c == null) throw AppException('group_key_unavailable');
    return c;
  }

  /// unify U0：共享动作前确保账号 user id 已落 meta（owner 真实化取值源）。
  /// 注册流 redeem 直接写入；更换账号流靠 whoAmI 回写——此处兜底（离线跳过，
  /// 行保持 'me' 按「未提供 owner」语义处理）。
  Future<void> _ensureOwnerMeta() async {
    final cur = await db.getMeta(kMetaUserId);
    if (cur != null && cur.isNotEmpty) return;
    try {
      await _groups.whoAmI(); // 成功即回写 meta（GroupService.whoAmI 内）
    } catch (_) {/* 未配置/离线：不阻断共享 */}
  }

  // ---------- share_scope 配置行（unify U1a：共享范围唯一事实源） ----------

  /// 写/复活一条 scope 配置行（确定性 uuid 幂等；行进组随 GDEK 同步；
  /// setGroup 顺带 owner 真实化）。
  /// CR-B1-005：uuid 带**属主段**——两成员对同一域/容器节点各自成行；存量
  /// legacy（无属主段）行仅在本机自有时原地升级复用，他人行不动（旧实现
  /// 复用 existing 的 owner → 后来者顶替/勾了不生效）。
  Future<void> _scopePut(String domain, String level, String? table,
      String? ref, String group) async {
    final myKey = (await _myUid()) ?? 'me';
    final now = nowUtcIso();
    final uuid = ShareScopeEntry.uuidOf(domain, level, table, ref, group,
        owner: myKey);
    var existing = await db.rs.byUuid('share_scope', uuid);
    if (existing == null) {
      final legacy = await db.rs.byUuid('share_scope',
          ShareScopeEntry.uuidOf(domain, level, table, ref, group));
      if (legacy != null) {
        final e = ShareScopeEntry.fromWire(legacy);
        if (e != null && e.ownTo(myKey)) existing = legacy;
      }
    }
    final useUuid = (existing?['uuid'] as String?) ?? uuid;
    await db.rs.put('share_scope', {
      'uuid': useUuid,
      'owner_id': existing?['owner_id'] ?? myKey,
      'created_at': existing?['created_at'] ?? now,
      'updated_at': now,
      'deleted': false,
      'domain': domain,
      'level': level,
      'table': table,
      'ref': ref,
      'group': group,
    });
    var csv = existing?['group_id'] as String?;
    csv = RowStore.addGroupCsv(csv, group);
    await db.rs.setGroup('share_scope', useUuid, csv, now);
  }

  /// 软删 scope 配置行（墓碑随组同步；[group] 空=该 key 全部组）。
  /// CR-B1-005：只软删**本机自有**行——他人分行的 scope 不得被本机取消波及。
  Future<void> _scopeRemove(String domain, String level, String? table,
      String? ref, {String? group}) async {
    final now = nowUtcIso();
    final myUid = await _myUid();
    final scopes = await loadScopes(db.rs);
    for (final s in scopes) {
      if (s.domain != domain || s.level != level) continue;
      if (group != null && s.group != group) continue;
      if ((s.table ?? '') != (table ?? '') || (s.ref ?? '') != (ref ?? '')) {
        continue;
      }
      if (!s.ownTo(myUid)) continue;
      final existing = await db.rs.byUuid('share_scope', s.uuid);
      if (existing == null) continue;
      await db.rs.put('share_scope', {...existing, 'updated_at': now, 'deleted': true});
    }
  }

  static bool _isShared(Map<String, Object?> row) =>
      RowStore.splitGroups(row['group_id'] as String?).isNotEmpty;

  /// 属主硬边界（审查 CR-B1-001）：共享服务的所有行级操作只允许作用于
  /// **本机自有行**（owner='me'/空 或 本机真实 uid）。同组其他成员的行经
  /// pull 落本机（owner_id=对方 uid）——既不可被本机转共享，也不可被本机
  /// 取消共享：组归属只能由行主本人的设备调整。
  static bool _isOwnRow(Map<String, Object?> row, String? myUid) {
    final o = (row['owner_id'] as String?) ?? 'me';
    return o == 'me' || o.isEmpty || o == myUid;
  }

  Future<String?> _myUid() => db.getMeta(kMetaUserId);

  /// 并入某组（多组：追加而非替换）。
  /// 审查 CR-B1-001：**属主硬边界**——仅自有行可入组；非自有/不存在一律
  /// 静默跳过（返回 false）。所有共享入口都经此收口。
  Future<bool> _addGroup(RowStore rs, String table, String uuid, String? curCsv,
      String groupId, String now) async {
    final row = await rs.byUuid(table, uuid);
    if (row == null || !_isOwnRow(row, await _myUid())) return false;
    await rs.setGroup(table, uuid, RowStore.addGroupCsv(curCsv, groupId), now);
    return true;
  }

  // ---------- 账本共享（账本级） ----------

  Future<int> shareBook(String bookUuid, String groupId) async {
    await _ensureOwnerMeta();
    final rs = db.rs;
    final book = await rs.byUuid('books', bookUuid);
    if (book == null) return 0;
    if (!_isOwnRow(book, await _myUid())) return 0; // 审查 CR-B1-001：仅自有
    await _scopePut('ledger', kScopeLevelContainer, 'books', bookUuid, groupId);
    final now = nowUtcIso();
    var count = 0;

    await _addGroup(rs, 'books', bookUuid, book['group_id'] as String?, groupId, now);
    count++;

    final catIds = <String>{};
    final accIds = <String>{};
    for (final t in await rs.scan('transactions')) {
      if (t['book_uuid'] != bookUuid) continue;
      await _addGroup(rs, 'transactions', t['uuid'] as String, t['group_id'] as String?, groupId, now);
      count++;
      catIds.add(t['category_uuid'] as String);
      for (final k in ['account_uuid', 'transfer_to_account_uuid']) {
        final a = t[k] as String?;
        if (a != null && a.isNotEmpty) accIds.add(a);
      }
    }
    for (final id in catIds) {
      final c = await rs.byUuid('categories', id);
      if (c == null) continue;
      await _addGroup(rs, 'categories', id, c['group_id'] as String?, groupId, now);
      count++;
    }
    for (final id in accIds) {
      final a = await rs.byUuid('accounts', id);
      if (a == null) continue;
      await _addGroup(rs, 'accounts', id, a['group_id'] as String?, groupId, now);
      count++;
    }
    return count;
  }

  /// 取消共享账本：[group] 空=清全部组；否则仅移出指定组。
  Future<int> unshareBook(String bookUuid, {String? group}) async {
    await _guardUnshareBulk(['books', 'transactions'], group);
    await _scopeRemove('ledger', kScopeLevelContainer, 'books', bookUuid,
        group: group);
    final rs = db.rs;
    final book = await rs.byUuid('books', bookUuid);
    if (book == null || !_isShared(book)) return 0;
    final now = nowUtcIso();
    final tombstones = <Map<String, Object?>>[];
    final only = group != null ? {group} : null;

    await _unshareRow(rs, 'books', bookUuid, book['group_id'] as String?, now, tombstones,
        groups: only);
    for (final t in await rs.scan('transactions')) {
      if (t['book_uuid'] != bookUuid || !_isShared(t)) continue;
      await _unshareRow(
          rs, 'transactions', t['uuid'] as String, t['group_id'] as String?, now, tombstones,
          groups: only);
    }

    // 结构 GC：不再被任何共享流水引用的分类/账户一并取消
    final keepCats = <String>{};
    final keepAccs = <String>{};
    for (final t in await rs.scan('transactions')) {
      if (t['deleted'] == true || !_isShared(t)) continue;
      keepCats.add(t['category_uuid'] as String);
      for (final k in ['account_uuid', 'transfer_to_account_uuid']) {
        final a = t[k] as String?;
        if (a != null && a.isNotEmpty) keepAccs.add(a);
      }
    }
    for (final c in await rs.scan('categories')) {
      if (!_isShared(c) || keepCats.contains(c['uuid'])) continue;
      await _unshareRow(
          rs, 'categories', c['uuid'] as String, c['group_id'] as String?, now, tombstones,
          groups: only);
    }
    for (final a in await rs.scan('accounts')) {
      if (!_isShared(a) || keepAccs.contains(a['uuid'])) continue;
      await _unshareRow(
          rs, 'accounts', a['uuid'] as String, a['group_id'] as String?, now, tombstones,
          groups: only);
    }

    await _appendTombstones(tombstones);
    return tombstones.length;
  }

  /// 某账本归属组（CSV；null=私有）
  Future<String?> groupOfBook(String bookUuid) async =>
      (await db.rs.byUuid('books', bookUuid))?['group_id'] as String?;

  // ---------- 整域共享（V2b C1 + unify U1b 扩 ledger/health 全域） ----------

  static const _domainTables = {
    'ledger': ['books', 'transactions', 'categories', 'accounts'],
    'items': ['items', 'item_events', 'item_categories'],
    'schedules': ['schedules'],
    'health': [
      'health_visits',
      'health_metrics',
      'health_medications',
      'health_exams',
    ],
  };

  /// 共享时旧信封 FEK 需转原始（家人 GDEK 解行即得 FEK）；照片表集合复用
  /// items 域统一注册表 `photoMetaTables`（CR-B3-004：禁止两份独立维护，
  /// 新域接入只改 photo_store.dart 一处——见 AGENTS「照片统一管线纪律」）。

  /// 共享整域：该域全部现有行**并入**组（未来新增由 put 钩子按 scope 入组）
  ///
  /// 审查 B1 P3：① 域名校验前置（旧实现先写 scope 再抛 ArgumentError，留幽灵
  /// scope）；② 软删行不打标（成员端不再收到已删行）；③ 照片 FEK 原始化
  /// 预扫描、失败在写 scope 前中止（key 不符时不再留下「UI 已勾但无数据」态）。
  Future<int> shareDomain(String domain, String groupId) async {
    await _ensureOwnerMeta();
    final tables = _domainTables[domain];
    if (tables == null) throw ArgumentError('未知共享域：$domain');
    final myUid = await _myUid();
    final targets = <(String, Map<String, Object?>)>[];
    for (final t in tables) {
      for (final row in await db.rs.scan(t)) {
        if (row['deleted'] == true) continue;
        if (!_isOwnRow(row, myUid)) continue; // 审查 CR-B1-001：仅自有行
        targets.add((t, row));
      }
    }
    for (final (t, row) in targets) {
      if (photoMetaTables.contains(t)) await _rawifyFeks(row, t);
    }
    await _scopePut(domain, kScopeLevelDomain, null, null, groupId);
    final now = nowUtcIso();
    var count = 0;
    for (final (t, row) in targets) {
      await _addGroup(
          db.rs, t, row['uuid'] as String, row['group_id'] as String?, groupId, now);
      count++;
    }
    return count;
  }

  /// 取消整域共享：[group] 空=清全部组；否则仅移出指定组（P7「移出本组」）
  Future<int> unshareDomain(String domain, {String? group}) async {
    await _guardUnshareBulk(_domainTables[domain] ?? const [], group);
    await _scopeRemove(domain, kScopeLevelDomain, null, null, group: group);
    final tables = _domainTables[domain];
    if (tables == null) throw ArgumentError('未知共享域：$domain');
    final now = nowUtcIso();
    final tombstones = <Map<String, Object?>>[];
    for (final t in tables) {
      for (final row in await db.rs.scan(t)) {
        if (!_isShared(row)) continue;
        await _unshareRow(
            db.rs, t, row['uuid'] as String, row['group_id'] as String?, now, tombstones,
            groups: group != null ? {group} : null);
      }
    }
    await _appendTombstones(tombstones);
    return tombstones.length;
  }

  // ---------- 单条共享（V3 C3：物品/日程逐条） ----------

  Future<String?> groupOfItem(String itemUuid) async =>
      (await db.rs.byUuid('items', itemUuid))?['group_id'] as String?;

  Future<String?> groupOfSchedule(String scheduleUuid) async =>
      (await db.rs.byUuid('schedules', scheduleUuid))?['group_id'] as String?;

  /// 分类祖先链（含自身）——共享物品时连带其分类树，家人可正确解析名称
  Future<List<String>> _itemCategoryChain(String? catUuid) async {
    final out = <String>[];
    final seen = <String>{};
    var cur = catUuid;
    while (cur != null && cur.isNotEmpty && !seen.contains(cur)) {
      seen.add(cur);
      final c = await db.rs.byUuid('item_categories', cur);
      if (c == null) break;
      out.add(cur);
      cur = c['parent_uuid'] as String?;
    }
    return out;
  }

  /// 共享单条物品：物品 + 其事件 + 其分类（含祖先链）并入组
  Future<int> shareItem(String itemUuid, String groupId) async {
    await _ensureOwnerMeta();
    final rs = db.rs;
    final item = await rs.byUuid('items', itemUuid);
    if (item == null) return 0;
    if (!_isOwnRow(item, await _myUid())) return 0; // 审查 CR-B1-001：仅自有
    // 审查 B1 P3：rawify 先于 scopePut——旧 FEK 解不开时中止且不留幽灵 scope
    await _rawifyFeks(item, 'items');
    await _scopePut('items', kScopeLevelRow, 'items', itemUuid, groupId);
    final now = nowUtcIso();
    var count = 0;
    await _addGroup(rs, 'items', itemUuid, item['group_id'] as String?, groupId, now);
    count++;
    for (final ev in await rs.scan('item_events')) {
      if (ev['item_uuid'] != itemUuid) continue;
      await _addGroup(
          rs, 'item_events', ev['uuid'] as String, ev['group_id'] as String?, groupId, now);
      count++;
    }
    for (final cid in await _itemCategoryChain(item['category_uuid'] as String?)) {
      final c = await rs.byUuid('item_categories', cid);
      if (c == null) continue;
      await _addGroup(rs, 'item_categories', cid, c['group_id'] as String?, groupId, now);
      count++;
    }
    return count;
  }

  /// 取消单条物品共享：[group] 空=清全部组；否则仅移出指定组；分类 GC
  Future<int> unshareItem(String itemUuid, {String? group}) async {
    await _guardUnshareRow('items', itemUuid, group);
    await _scopeRemove('items', kScopeLevelRow, 'items', itemUuid, group: group);
    final rs = db.rs;
    final item = await rs.byUuid('items', itemUuid);
    if (item == null || !_isShared(item)) return 0;
    final now = nowUtcIso();
    final tombstones = <Map<String, Object?>>[];
    final only = group != null ? {group} : null;

    await _unshareRow(rs, 'items', itemUuid, item['group_id'] as String?, now, tombstones,
        groups: only);
    for (final ev in await rs.scan('item_events')) {
      if (ev['item_uuid'] != itemUuid || !_isShared(ev)) continue;
      await _unshareRow(
          rs, 'item_events', ev['uuid'] as String, ev['group_id'] as String?, now, tombstones,
          groups: only);
    }
    await _gcItemCategories(rs, now, tombstones, groups: only);
    await _appendTombstones(tombstones);
    return tombstones.length;
  }

  /// 分类 GC：不再被任何共享物品引用的分类清归属+墓碑。
  /// [groups]：只移出这些组（审查 CR-B1-003——此前漏传导致误清他组归属）；
  /// 且只处理自有分类（审查 CR-B1-001 属主边界）。
  Future<void> _gcItemCategories(RowStore rs, String now,
      List<Map<String, Object?>> tombstones, {Set<String>? groups}) async {
    final keep = <String>{};
    for (final it in await rs.scan('items')) {
      if (it['deleted'] == true || !_isShared(it)) continue;
      keep.addAll(await _itemCategoryChain(it['category_uuid'] as String?));
    }
    final myUid = await _myUid();
    for (final c in await rs.scan('item_categories')) {
      if (!_isShared(c) || keep.contains(c['uuid'])) continue;
      if (!_isOwnRow(c, myUid)) continue;
      await _unshareRow(rs, 'item_categories', c['uuid'] as String,
          c['group_id'] as String?, now, tombstones,
          groups: groups);
    }
  }

  // ---------- 按物品类别子树共享（V3 C2） ----------

  Future<List<String>> _itemCategorySubtree(String catUuid) async {
    final all = await db.rs.scan('item_categories');
    final children = <String, List<String>>{};
    for (final c in all) {
      final p = c['parent_uuid'] as String?;
      if (p != null && p.isNotEmpty) (children[p] ??= []).add(c['uuid'] as String);
    }
    final out = <String>[];
    final seen = <String>{};
    final stack = <String>[catUuid];
    while (stack.isNotEmpty) {
      final cur = stack.removeLast();
      if (!seen.add(cur)) continue;
      out.add(cur);
      stack.addAll(children[cur] ?? const []);
    }
    return out;
  }

  Future<String?> groupOfItemCategory(String catUuid) async =>
      (await db.rs.byUuid('item_categories', catUuid))?['group_id'] as String?;

  /// 共享物品类别子树：子树+祖先分类 + 子树内全部物品（连带事件）并入组
  ///
  /// 审查 B1 P3：只处理**自有未删**行——① 成员本机含他人 pull 来的行时，
  /// 他人遗留旧 FEK 信封（本机 DEK 解不开）不再拖垮整个容器共享；② 照片
  /// FEK 原始化预扫描、失败在写 scope 前中止（不留幽灵 scope）；③ 软删行
  /// 不打标（成员端不再收到已删内容）。
  Future<int> shareItemCategory(String catUuid, String groupId) async {
    await _ensureOwnerMeta();
    final rs = db.rs;
    final root = await rs.byUuid('item_categories', catUuid);
    if (root == null) return 0;
    final myUid = await _myUid();
    if (!_isOwnRow(root, myUid)) return 0; // 审查 CR-B1-001：仅自有
    final subtree = (await _itemCategorySubtree(catUuid)).toSet();
    final ancestors = await _itemCategoryChain(catUuid);
    final items = [
      for (final it in await rs.scan('items'))
        if (subtree.contains(it['category_uuid']) &&
            it['deleted'] != true &&
            _isOwnRow(it, myUid))
          it
    ];
    for (final it in items) {
      await _rawifyFeks(it, 'items');
    }
    await _scopePut('items', kScopeLevelContainer, 'item_categories', catUuid,
        groupId);
    final now = nowUtcIso();
    var count = 0;
    for (final cid in {...subtree, ...ancestors}) {
      final c = await rs.byUuid('item_categories', cid);
      if (c == null || c['deleted'] == true) continue;
      await _addGroup(rs, 'item_categories', cid, c['group_id'] as String?, groupId, now);
      count++;
    }
    final events = await rs.scan('item_events');
    for (final it in items) {
      await _addGroup(rs, 'items', it['uuid'] as String, it['group_id'] as String?, groupId, now);
      count++;
      for (final ev in events) {
        if (ev['item_uuid'] != it['uuid'] || ev['deleted'] == true) continue;
        await _addGroup(
            rs, 'item_events', ev['uuid'] as String, ev['group_id'] as String?, groupId, now);
        count++;
      }
    }
    return count;
  }

  /// 取消类别子树共享：[group] 空=清全部组；否则仅移出指定组；分类 GC
  Future<int> unshareItemCategory(String catUuid, {String? group}) async {
    await _guardUnshareBulk(
        ['item_categories', 'items', 'item_events'], group);
    await _scopeRemove('items', kScopeLevelContainer, 'item_categories', catUuid,
        group: group);
    final rs = db.rs;
    final cat = await rs.byUuid('item_categories', catUuid);
    if (cat == null || !_isShared(cat)) return 0;
    final now = nowUtcIso();
    final tombstones = <Map<String, Object?>>[];
    final only = group != null ? {group} : null;
    final subtree = (await _itemCategorySubtree(catUuid)).toSet();
    for (final it in await rs.scan('items')) {
      if (!subtree.contains(it['category_uuid']) || !_isShared(it)) continue;
      await _unshareRow(
          rs, 'items', it['uuid'] as String, it['group_id'] as String?, now, tombstones,
          groups: only);
      for (final ev in await rs.scan('item_events')) {
        if (ev['item_uuid'] != it['uuid'] || !_isShared(ev)) continue;
        await _unshareRow(
            rs, 'item_events', ev['uuid'] as String, ev['group_id'] as String?, now, tombstones,
            groups: only);
      }
    }
    await _gcItemCategories(rs, now, tombstones, groups: only);
    await _appendTombstones(tombstones);
    return tombstones.length;
  }

  /// 共享单条日程
  Future<int> shareSchedule(String scheduleUuid, String groupId) async {
    await _ensureOwnerMeta();
    final row = await db.rs.byUuid('schedules', scheduleUuid);
    if (row == null) return 0;
    if (!_isOwnRow(row, await _myUid())) return 0; // 审查 CR-B1-001：仅自有
    await _scopePut('schedules', kScopeLevelRow, 'schedules', scheduleUuid,
        groupId);
    await _addGroup(
        db.rs, 'schedules', scheduleUuid, row['group_id'] as String?, groupId, nowUtcIso());
    return 1;
  }

  /// 取消单条日程共享：[group] 空=清全部组；否则仅移出指定组
  Future<int> unshareSchedule(String scheduleUuid, {String? group}) async {
    await _guardUnshareRow('schedules', scheduleUuid, group);
    await _scopeRemove('schedules', kScopeLevelRow, 'schedules', scheduleUuid,
        group: group);
    final rs = db.rs;
    final row = await rs.byUuid('schedules', scheduleUuid);
    if (row == null || !_isShared(row)) return 0;
    final tombstones = <Map<String, Object?>>[];
    await _unshareRow(rs, 'schedules', scheduleUuid,
        row['group_id'] as String?, nowUtcIso(), tombstones,
        groups: group != null ? {group} : null);
    await _appendTombstones(tombstones);
    return 1;
  }

  // ---------- unify U1b 新粒度：记账全域/单条流水 + 健康类型/单条 + 保险库单条 ----------

  /// 共享单条流水：流水 + 结构随行（账本/分类/账户——对端解析必需，§11.3）
  Future<int> shareTransaction(String txnUuid, String groupId) async {
    await _ensureOwnerMeta();
    final rs = db.rs;
    final txn = await rs.byUuid('transactions', txnUuid);
    if (txn == null) return 0;
    if (!_isOwnRow(txn, await _myUid())) return 0; // 审查 CR-B1-001：仅自有
    await _scopePut('ledger', kScopeLevelRow, 'transactions', txnUuid, groupId);
    final now = nowUtcIso();
    var count = 0;
    for (final e in [
      ('transactions', txnUuid),
      ('books', txn['book_uuid'] as String?),
      ('categories', txn['category_uuid'] as String?),
      ('accounts', txn['account_uuid'] as String?),
      ('accounts', txn['transfer_to_account_uuid'] as String?),
    ]) {
      if (e.$2 == null || e.$2!.isEmpty) continue;
      final row = await rs.byUuid(e.$1, e.$2!);
      if (row == null) continue;
      await _addGroup(rs, e.$1, e.$2!, row['group_id'] as String?, groupId, now);
      count++;
    }
    return count;
  }

  /// 取消单条流水：墓碑 + 结构 GC（账本/分类/账户不再被共享流水引用则移出）
  Future<int> unshareTransaction(String txnUuid, {String? group}) async {
    await _guardUnshareRow('transactions', txnUuid, group);
    await _scopeRemove('ledger', kScopeLevelRow, 'transactions', txnUuid,
        group: group);
    final rs = db.rs;
    final only = group != null ? {group} : null;
    final now = nowUtcIso();
    final tombstones = <Map<String, Object?>>[];
    final txn = await rs.byUuid('transactions', txnUuid);
    if (txn == null || !_isShared(txn)) return 0;
    await _unshareRow(rs, 'transactions', txnUuid,
        txn['group_id'] as String?, now, tombstones, groups: only);

    // 结构 GC：引用行不再被任何共享流水引用 → 移出同组
    final keep = <String>{};
    for (final t in await rs.scan('transactions')) {
      if (t['deleted'] == true || !_isShared(t)) continue;
      keep.add(t['book_uuid'] as String);
      keep.add(t['category_uuid'] as String);
      for (final k in ['account_uuid', 'transfer_to_account_uuid']) {
        final a = t[k] as String?;
        if (a != null && a.isNotEmpty) keep.add(a);
      }
    }
    for (final e in [
      ('books', txn['book_uuid'] as String?),
      ('categories', txn['category_uuid'] as String?),
      ('accounts', txn['account_uuid'] as String?),
      ('accounts', txn['transfer_to_account_uuid'] as String?),
    ]) {
      if (e.$2 == null || e.$2!.isEmpty || keep.contains(e.$2)) continue;
      final row = await rs.byUuid(e.$1, e.$2!);
      if (row == null || !_isShared(row)) continue;
      await _unshareRow(rs, e.$1, e.$2!, row['group_id'] as String?, now,
          tombstones, groups: only);
    }
    await _appendTombstones(tombstones);
    return tombstones.length;
  }

  /// 共享健康类型（table=health_visits/...）：该表现有行并入 + 新行由钩子入组
  ///
  /// 审查 B1 P3：表名白名单前置（旧实现任意表名都先写 scope，未知表留幽灵
  /// scope）；软删行不打标；照片 FEK 原始化失败在写 scope 前中止（同 shareDomain）。
  Future<int> shareHealthType(String table, String groupId) async {
    await _ensureOwnerMeta();
    final healthTables = _domainTables['health'] ?? const [];
    if (!healthTables.contains(table)) throw ArgumentError('未知健康表：$table');
    final myUid = await _myUid();
    final targets = <Map<String, Object?>>[];
    for (final row in await db.rs.scan(table)) {
      if (row['deleted'] == true) continue;
      if (!_isOwnRow(row, myUid)) continue; // 审查 CR-B1-001：仅自有行
      targets.add(row);
    }
    for (final row in targets) {
      if (photoMetaTables.contains(table)) await _rawifyFeks(row, table);
    }
    await _scopePut('health', kScopeLevelContainer, table, null, groupId);
    final now = nowUtcIso();
    var count = 0;
    for (final row in targets) {
      await _addGroup(db.rs, table, row['uuid'] as String,
          row['group_id'] as String?, groupId, now);
      count++;
    }
    return count;
  }

  Future<int> unshareHealthType(String table, {String? group}) async {
    await _guardUnshareBulk([table], group);
    await _scopeRemove('health', kScopeLevelContainer, table, null,
        group: group);
    return _unshareFlatTable(table, group: group);
  }

  /// 共享健康单条
  Future<int> shareHealthRow(String table, String rowUuid, String groupId) async {
    await _ensureOwnerMeta();
    final row = await db.rs.byUuid(table, rowUuid);
    if (row == null || !_isOwnRow(row, await _myUid())) return 0; // CR-B1-001
    // 审查 B1 P3：rawify 先于 scopePut（失败不留幽灵 scope；_shareFlatRow 内幂等）
    if (photoMetaTables.contains(table)) await _rawifyFeks(row, table);
    await _scopePut('health', kScopeLevelRow, table, rowUuid, groupId);
    return _shareFlatRow(table, rowUuid, groupId);
  }

  Future<int> unshareHealthRow(String table, String rowUuid, {String? group}) async {
    await _guardUnshareRow(table, rowUuid, group);
    await _scopeRemove('health', kScopeLevelRow, table, rowUuid, group: group);
    return _unshareFlatRow(table, rowUuid, group: group);
  }

  /// 共享保险库单条（拍板⑨：仅此粒度；照片 FEK 转原始）
  Future<int> shareVaultEntry(String entryUuid, String groupId) async {
    await _ensureOwnerMeta();
    final row = await db.rs.byUuid('vault_entries', entryUuid);
    if (row == null || !_isOwnRow(row, await _myUid())) return 0; // CR-B1-001
    // 审查 B1 P3：rawify 先于 scopePut（失败不留幽灵 scope；_shareFlatRow 内幂等）
    if (photoMetaTables.contains('vault_entries')) {
      await _rawifyFeks(row, 'vault_entries');
    }
    await _scopePut('vault', kScopeLevelRow, 'vault_entries', entryUuid, groupId);
    return _shareFlatRow('vault_entries', entryUuid, groupId);
  }

  Future<int> unshareVaultEntry(String entryUuid, {String? group}) async {
    await _guardUnshareRow('vault_entries', entryUuid, group);
    await _scopeRemove('vault', kScopeLevelRow, 'vault_entries', entryUuid,
        group: group);
    return _unshareFlatRow('vault_entries', entryUuid, group: group);
  }

  Future<int> _shareFlatRow(String table, String rowUuid, String groupId) async {
    final row = await db.rs.byUuid(table, rowUuid);
    if (row == null) return 0;
    if (!_isOwnRow(row, await _myUid())) return 0; // 审查 CR-B1-001：仅自有
    if (photoMetaTables.contains(table)) await _rawifyFeks(row, table);
    await _addGroup(db.rs, table, rowUuid, row['group_id'] as String?, groupId,
        nowUtcIso());
    return 1;
  }

  // ---------- 取消共享前置守卫（2026-10-01 验收后批治本） ----------

  /// 密钥 fail-fast：墓碑封包必需组密钥——**先验后改**，杜绝旧行为的
  /// 半状态（scopeRemove 已执行 → _unshareRow 封墓碑才抛 → scope 没了、
  /// stamp 还在、墓碑没出——真机「无法取消共享」实锚形态之一，重试也
  /// 永远失败在同一步）。
  Future<void> _requireCiphers(Iterable<String> groups) async {
    for (final g in groups) {
      await _cipher(g); // 不可用即抛（组密钥不可用，请重新进入该组）
    }
  }

  /// 行级取消守卫：目标组的上级（域/容器）scope 仍覆盖该行时拒绝——
  /// 与树 UI 的禁用规则同源（ShareTreeLogic.ancestorCovered /
  /// share_scope.ancestorScopeCovers），取消须先撤销上级。
  Future<void> _requireNoAncestorCover(
      String table, String rowUuid, String group) async {
    final row = await db.rs.byUuid(table, rowUuid);
    if (row == null) return;
    final myUid = await db.getMeta(kMetaUserId);
    if (await ancestorScopeCovers(db.rs, table, row, group, myUid: myUid)) {
      throw GroupShareConflictException();
    }
  }

  /// 行级取消统一前置：密钥 fail-fast + 上级覆盖拒绝（group=null=全清时
  /// 对行上现存每个组做同样校验——不变量与单组取消一致）
  Future<void> _guardUnshareRow(
      String table, String rowUuid, String? group) async {
    final row = await db.rs.byUuid(table, rowUuid);
    if (row == null) return;
    final all = RowStore.splitGroups(row['group_id'] as String?).toSet();
    final targets = group == null ? all : all.where((g) => g == group).toSet();
    if (targets.isEmpty) return; // 行未共享——后续 _isShared 短路返回
    await _requireCiphers(targets);
    for (final g in targets) {
      await _requireNoAncestorCover(table, rowUuid, g);
    }
  }

  /// 批量取消（域/容器/整表）密钥探测：涉及组的墓碑封包全部先验后改
  Future<void> _guardUnshareBulk(
      List<String> tables, String? group) async {
    final involved = <String>{};
    for (final t in tables) {
      for (final row in await db.rs.scan(t)) {
        final csv = row['group_id'] as String?;
        if (csv == null || csv.isEmpty) continue;
        for (final g in RowStore.splitGroups(csv)) {
          if (group == null || g == group) involved.add(g);
        }
      }
    }
    await _requireCiphers(involved);
  }

  Future<int> _unshareFlatRow(String table, String rowUuid, {String? group}) async {
    final rs = db.rs;
    final row = await rs.byUuid(table, rowUuid);
    if (row == null || !_isShared(row)) return 0;
    final tombstones = <Map<String, Object?>>[];
    await _unshareRow(rs, table, rowUuid, row['group_id'] as String?,
        nowUtcIso(), tombstones, groups: group != null ? {group} : null);
    await _appendTombstones(tombstones);
    return 1;
  }

  /// 平表整表移出组（健康类型取消用）
  Future<int> _unshareFlatTable(String table, {String? group}) async {
    final rs = db.rs;
    final now = nowUtcIso();
    final only = group != null ? {group} : null;
    final tombstones = <Map<String, Object?>>[];
    for (final row in await rs.scan(table)) {
      if (!_isShared(row)) continue;
      await _unshareRow(rs, table, row['uuid'] as String,
          row['group_id'] as String?, now, tombstones, groups: only);
    }
    await _appendTombstones(tombstones);
    return tombstones.length;
  }

  /// 统一门面（树勾选 UI 用）：按节点描述分发到具体粒度操作
  Future<void> shareNode({
    required String domain,
    required String level,
    String? table,
    String? ref,
    required String group,
  }) =>
      _nodeOp(
          share: true,
          domain: domain,
          level: level,
          table: table,
          ref: ref,
          group: group);

  /// 统一门面：仅移出指定组（P7 组页语义；全清入口=各 unshare* 不传 group）
  Future<void> unshareNode({
    required String domain,
    required String level,
    String? table,
    String? ref,
    required String group,
  }) =>
      _nodeOp(
          share: false,
          domain: domain,
          level: level,
          table: table,
          ref: ref,
          group: group);

  /// share/unshare 共同分发（M1-8：case 表唯一，方向由 [share] 定）
  Future<void> _nodeOp({
    required bool share,
    required String domain,
    required String level,
    String? table,
    String? ref,
    required String group,
  }) async {
    final kind = shareNodeKindOf(domain, level);
    if (kind == null) {
      throw ArgumentError('非法共享节点：$domain/$level/$table/$ref');
    }
    switch (kind) {
      case ShareNodeKind.domain:
        if (share) {
          await shareDomain(domain, group);
        } else {
          await unshareDomain(domain, group: group);
        }
      case ShareNodeKind.book:
        if (share) {
          await shareBook(ref!, group);
        } else {
          await unshareBook(ref!, group: group);
        }
      case ShareNodeKind.itemCategory:
        if (share) {
          await shareItemCategory(ref!, group);
        } else {
          await unshareItemCategory(ref!, group: group);
        }
      case ShareNodeKind.healthType:
        if (share) {
          await shareHealthType(table!, group);
        } else {
          await unshareHealthType(table!, group: group);
        }
      case ShareNodeKind.transaction:
        if (share) {
          await shareTransaction(ref!, group);
        } else {
          await unshareTransaction(ref!, group: group);
        }
      case ShareNodeKind.item:
        if (share) {
          await shareItem(ref!, group);
        } else {
          await unshareItem(ref!, group: group);
        }
      case ShareNodeKind.schedule:
        if (share) {
          await shareSchedule(ref!, group);
        } else {
          await unshareSchedule(ref!, group: group);
        }
      case ShareNodeKind.healthRow:
        if (share) {
          await shareHealthRow(table!, ref!, group);
        } else {
          await unshareHealthRow(table!, ref!, group: group);
        }
      case ShareNodeKind.vaultRow:
        if (share) {
          await shareVaultEntry(ref!, group);
        } else {
          await unshareVaultEntry(ref!, group: group);
        }
    }
  }

  // ---------- 内部 ----------

  /// 行内照片 FEK：旧格式 `{...}` 信封（DEK 包裹）→ 原始 hex（保留原始 updated_at）。
  Future<void> _rawifyFeks(Map<String, Object?> row, String table) async {
    final photos = parsePhotoMeta(row['photo_meta'] as String?);
    if (photos.isEmpty) return;
    final hasLegacy =
        photos.any((p) => p.fek != null && p.fek!.trimLeft().startsWith('{'));
    if (!hasLegacy) return;
    final cipher = await db.rs.cipherOrNull();
    if (cipher == null) return;
    final out = <ItemPhotoMetaEntry>[];
    for (final p in photos) {
      if (p.fek == null || !p.fek!.trimLeft().startsWith('{')) {
        out.add(p);
        continue;
      }
      try {
        final wrapped =
            Map<String, Object?>.from((await cipher.open(p.fek!)) as Map);
        out.add(ItemPhotoMetaEntry(
            file: p.file, fek: wrapped['fek'] as String, note: p.note));
      } catch (e) {
        // 项目决策（2026-09-28）：失败=**中止共享**并报错——旧信封 FEK 本机
        // 解不开即成员也永远解不开（共享出去=损坏照片），且修正 P3c 旧注释
        // 的误读：这不是明文回退，照片 blob 恒加密，问题在密钥不可推导
        diagLog.w('share', '照片 FEK 解包失败，中止共享: ${p.file} ($e)');
        throw GroupKeyException(
            '照片密钥解包失败（本机密钥不匹配）——请先恢复密钥再共享该内容',
            code: 'gk_photo_fek_fail');
      }
    }
    await db.rs.put(table, {...row, 'photo_meta': encodePhotoMeta(out)});
  }

  /// 取消一行共享：[groups] 空=该行全部组；否则仅移出指定组。
  /// 每个移出组各推一条墓碑（家人软删），保留剩余组归属。
  Future<void> _unshareRow(RowStore rs, String table, String uuid, String? csv,
      String now, List<Map<String, Object?>> tombstones,
      {Set<String>? groups}) async {
    final all = RowStore.splitGroups(csv);
    final targets =
        groups == null ? all : all.where(groups.contains).toSet();
    if (targets.isEmpty) return;
    final row = await rs.byUuid(table, uuid);
    if (row == null) return;
    // 审查 CR-B1-001（镜像口）：非自有行不可被本机取消共享——他人共享行的
    // 组归属只能由行主本人调整（本机对其只读）。
    if (!_isOwnRow(row, await _myUid())) return;
    final payload = _payloadOf(row);
    for (final gid in targets) {
      final cipher = await _cipher(gid);
      tombstones.add({
        'table': table,
        'id': uuid,
        'updated_at': now,
        'deleted': true,
        // CR-A1a-005：墓碑 wire 同样 v2 AAD 绑行身份（接收端按表+行 id 认证）
        'payload': await cipher.seal(payload, aad: FieldCipher.rowAad(table, uuid)),
        'group_id': gid,
      });
    }
    final remain = all.where((g) => !targets.contains(g)).toList();
    await rs.setGroup(table, uuid, remain.isEmpty ? null : remain.join(','), now);
  }

  /// 墓碑 payload：去掉 group_id（wire 字段单独携带），保留业务字段
  static Map<String, Object?> _payloadOf(Map<String, Object?> row) =>
      Map<String, Object?>.from(row)..remove('group_id');

  /// 追加墓碑到 meta 队列（同步轮 flush）。
  /// CR-B1-006：与 flush 共用 `groupTombstoneLock`——读改写不得与推送交错。
  Future<void> _appendTombstones(List<Map<String, Object?>> rows) async {
    if (rows.isEmpty) return;
    await groupTombstoneLock.run(() async {
      final existing = await db.getMeta(kMetaGroupTombstones);
      final list = <Object?>[];
      if (existing != null && existing.isNotEmpty) {
        try {
          list.addAll(jsonDecode(existing) as List);
        } catch (_) {/* 坏数据忽略 */}
      }
      list.addAll(rows);
      await db.setMeta(kMetaGroupTombstones, jsonEncode(list));
    });
  }
}
