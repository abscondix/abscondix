/// 加密行存（H2 核心）：records 单表的统一读写层。
///
/// - payload 双态：密文 envelope（DEK 可用）/ 明文 JSON（未启用 E2EE，边界不变）。
///   密文形态与同步 v4 契约一致（AC⑥：push/pull 零二次加解密）。
/// - watch：SQL 只过滤白名单列（table/deleted），业务过滤排序在解密后的内存做；
///   增量缓存（uuid→payload 相同不重解）保证稳态零解密、千行级低延迟。
/// - ensureAtRestEncrypted：密钥事件（启用 E2EE/恢复密钥/启动检测）后，
///   全量明文行转密文 + VACUUM（覆盖明文磁盘页）+ meta 标记。
library;

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

import 'app_db.dart';
import '../core/crypto/field_cipher.dart';
import '../core/crypto/master_key.dart';
import '../core/time.dart' show nowUtcIso;
import '../features/sync/meta_keys.dart' show kMetaUserId;
import 'share_scope.dart' show scopeGroupsForNewRow;
import '../core/diag_log.dart' show diagLog;

/// 清空本机数据保留集（2026-09-12 动态化根治：表清单零硬编码——表名曾写错
/// 漏删用药计划实锚 'health_medications'≠'health_meds'）。records 内全部业务表
/// 一律物理删；保留集只放**非用户数据**的系统表（当前为空——meta/密钥不在
/// records，天然不受影响；预置种子下次启动 seedIfEmpty 自动重建）。
const kWipeKeepTables = <String>{};



class RowStore {
  RowStore(this.db, this.masterKey) {
    // 2026-12-05 屏幕冻结根修：密钥状态变化（解锁/锁定/换钥）不写表，
    // drift watch 不会自发重发——UI 数据流冻结在旧可见性快照。挂接
    // MasterKey 状态钩子，状态一变即触发 records 表失效通知（全数据流重查）。
    masterKey.addOnKeyStateChanged(notifyRecordsChanged);
  }

  final AppDb db;
  final MasterKeyService masterKey;

  // 业务表路由名唯一来源 = sync_dao.RowStoreTables（M1-1 去重：此前的
  // `RowStore.tables` 复制已删——全仓零引用，且双份清单会漂移）。


  FieldCipher? _cipherCache;
  final Map<String, Map<String, Map<String, Object?>>> _plainCache = {};

  /// 明文 payload 缓存分表上限（审查 CR-A4-008）；FIFO 淘汰最旧插入条目。
  static const kPlainCacheMaxPerTable = 1000;

  /// 缓存条数（测试锚：钉上限与淘汰行为）
  @visibleForTesting
  int plainCacheRowsIn(String tableName) => _plainCache[tableName]?.length ?? 0;

  /// 加密器：DEK 不可用返回 null（payload 走明文 JSON）
  Future<FieldCipher?> _cipher() async {
    if (await masterKey.status() != MasterKeyStatus.unlocked) return null;
    return _cipherCache ??= await masterKey.requireCipher();
  }

  /// 公开版（同步层转换/诊断用）
  Future<FieldCipher?> cipherOrNull() => _cipher();

  /// 密钥态失效（测试模拟安全存储被清后重建实例用）
  void resetCipherCache() {
    _cipherCache = null;
  }

  Future<String> _serialize(String tableName, Map<String, Object?> row) async {
    final cipher = await _cipher();
    if (cipher != null) {
      // 审查 CR-A1a-005：v2 信封把密文绑到行身份（table|uuid）
      return cipher.seal(row,
          aad: FieldCipher.rowAad(tableName, row['uuid'] as String));
    }
    // 审查 CR-A1b-003：E2EE 已配置但 DEK 不可用（锁定/待恢复）——fail-closed，
    // 拒绝以明文写入（旧行为静默落明文，与 at-rest 承诺矛盾）。未配置 E2EE
    // （notSet）时明文仍为合法双态边界。
    if (await masterKey.status() == MasterKeyStatus.locked) {
      throw MasterKeyException('密钥不可用，已拒绝明文写入', code: 'mk_unavailable');
    }
    return jsonEncode(row);
  }

  /// 解析 payload（双态兼容：密文 envelope / 明文 JSON）；带增量缓存。
  /// 白名单字段以**行上明文列为准**（touchDeleted 只改列不改 payload——
  /// 列是权威源，payload 内白名单字段被覆盖）。
  /// 密文 envelope + 密钥不可用 → 返回 null（fail-closed，调用方按行不可见
  /// 处理）——审查 CR-A1b-003：旧行为落入 jsonDecode 把 envelope 解成
  /// `{v,alg,iv,ct}` 垃圾行返回给调用方。
  Future<Map<String, Object?>?> _parse(String tableName, RecordRow row) async {
    final cached = _plainCache[tableName]?[row.uuid];
    // CR-A4-007：缓存指纹=payload 全串（旧实现只比长度——同长异内容误判命中）
    final payloadKey = row.payload;
    if (cached != null && cached['\$plen'] == payloadKey) {
      return _syncColumns(cached, row);
    }
    final cipher = await _cipher();
    final Map<String, Object?> plain;
    final isEnvelope = isCipherEnvelope(row.payload);
    if (isEnvelope && cipher != null) {
      // 审查 CR-A1a-005：v2 密文带行身份 AAD——跨行搬运/篡改在此认证失败；
      // 失败按行不可见处理（fail-closed），不让单行损坏炸穿整表读取。
      try {
        plain = Map<String, Object?>.from((await cipher.open(row.payload,
            aad: FieldCipher.rowAad(tableName, row.uuid))) as Map);
      } catch (e) {
        diagLog.w('row-store', '密文行不可读（按不可见处理）: $tableName/${row.uuid} ($e)');
        return null;
      }
    } else if (isEnvelope) {
      return null;
    } else {
      plain = Map<String, Object?>.from(jsonDecode(row.payload) as Map);
    }
    final out = _syncColumns({...plain, '\$plen': payloadKey}, row);
    final tableCache = _plainCache.putIfAbsent(tableName, () => {});
    tableCache[row.uuid] = out;
    // 审查 CR-A4-008：分表缓存上限（FIFO 淘汰最旧插入条目）——淘汰只是
    // 重新解析，语义无害；防止大表全量明文常驻内存。
    if (tableCache.length > kPlainCacheMaxPerTable) {
      tableCache.remove(tableCache.keys.first);
    }
    return out;
  }

  static Map<String, Object?> _syncColumns(Map<String, Object?> j, RecordRow row) {
    j['uuid'] = row.uuid;
    j['owner_id'] = row.ownerId;
    j['created_at'] = row.createdAt;
    j['updated_at'] = row.updatedAt;
    j['deleted'] = row.deleted;
    // 家庭共享（批4）：仅共享行暴露 group_id（私有行保持键集不变——导出/实体兼容）
    if (row.groupId != null) j['group_id'] = row.groupId;
    return j;
  }

  Map<String, Object?> _strip(Map<String, Object?> j) =>
      Map<String, Object?>.fromEntries(j.entries.where((e) => e.key != r'$plen'));

  // ---------- 写 ----------

  /// upsert 一行（wire 格式整行 map，含白名单字段）；DEK 可用时 payload=密文。
  Future<void> put(String tableName, Map<String, Object?> wire) async {
    // unify U0（2026-09-23 数据区批①）：本机行 owner 缺省（null/'me'）在已
    // 配置账号时替换为真实账号 id——消灭 'me' 双轨判定面（存量 'me' 行的
    // 读取判定兼容不变：ownTo/mine 含 'me'）。myUid 无条件取一次，与 scope
    // 匹配共用（查询数与规范化前相同——prefs_and_kinds 时序敏感实锚）。
    final myUid = await db.getMeta(kMetaUserId);
    final wireOwner = wire['owner_id'] as String?;
    final hasAccount = myUid != null && myUid.isNotEmpty;
    if (hasAccount &&
        (wireOwner == null || wireOwner.isEmpty || wireOwner == 'me')) {
      wire = {...wire, 'owner_id': myUid};
    }
    final effectiveOwner = wire['owner_id'] as String? ?? 'me';
    // unify U1a 写入钩子（前置匹配）：scope 命中计算放在 INSERT **之前**——
    /// INSERT 与流通知之间不得再夹 await（drift watch 事件夹进 put 会打断
    /// 订阅方 provider 的完成时序，prefs_and_kinds 实锚 30s 挂死）。
    Set<String>? hookGroups;
    if (tableName != 'share_scope') {
      hookGroups = await _scopeMatch(tableName, wire, myUid: myUid);
    }
    // 深审批注（2026-12-06 撤回剥离方案）：payload 携带 group_id 是**合法
    // 数据通道**（明文 put 携带→byUuid 读回，item_dao_test M1-7 钉死语义）；
    // 列是查询侧权威面——双通道并存为既有设计，非「残留」。勿在此剥离。
    final payload = await _serialize(tableName, wire);
    _plainCache[tableName]?.remove(wire['uuid'] as String);
    await (db.into(db.records).insert(
      RecordsCompanion.insert(
        table: tableName,
        uuid: wire['uuid'] as String,
        createdAt: wire['created_at'] as String,
        updatedAt: wire['updated_at'] as String,
        ownerId: Value(effectiveOwner),
        deleted: Value(wire['deleted'] as bool? ?? false),
        payload: payload,
      ),
      onConflict: DoUpdate(
        (old) => RecordsCompanion(
          updatedAt: Value(wire['updated_at'] as String),
          ownerId: Value(effectiveOwner),
          deleted: Value(wire['deleted'] as bool? ?? false),
          payload: Value(payload),
        ),
      ),
    ));
    if (hookGroups != null && hookGroups.isNotEmpty) {
      await _applyScopeStamp(tableName, wire, hookGroups);
    }
  }

  /// scope 匹配（含零 scope 快速路径）；异常吞掉=无组。
  /// myUid 由 put 取好传入（一次查询两用；null=本机未配置账号）
  Future<Set<String>> _scopeMatch(
      String tableName, Map<String, Object?> wire,
      {String? myUid}) async {
    try {
      return await scopeGroupsForNewRow(this, tableName, wire, myUid: myUid);
    } catch (e) {
      // CR-A4-005：吞异常仍不阻断业务写，但必须留痕——否则用户以为已共享
      // 的数据静默保持私有（密文损坏/分类链异常等根因不可见）
      diagLog.w('row-store', 'scope 匹配失败（行保持私有）: $tableName/$e');
      return const <String>{};
    }
  }

  /// 命中后的打标（INSERT 后执行，仅命中时）：已含组跳过防 updated_at 抖动；
  /// transactions 的分类/账户连带并入（结构随行 §11.3）。
  Future<void> _applyScopeStamp(
      String tableName, Map<String, Object?> wire, Set<String> groups) async {
    try {
      final uuid = wire['uuid'] as String;
      final t = nowUtcIso();
      final add = await _mergeGroups(tableName, uuid, groups, t);
      if (add.isEmpty) return;
      if (tableName == 'transactions') {
        final cat = wire['category_uuid'] as String?;
        if (cat != null && cat.isNotEmpty) {
          await _mergeGroups('categories', cat, add, t);
        }
        for (final k in ['account_uuid', 'transfer_to_account_uuid']) {
          final a = wire[k] as String?;
          if (a != null && a.isNotEmpty) {
            await _mergeGroups('accounts', a, add, t);
          }
        }
      }
    } catch (e) {/* 打标失败不阻断业务写（CR-A4-005：留痕便于定位静默未共享） */
      diagLog.w('row-store', 'scope 打标失败: $tableName/$e');
    }
  }

  /// 并组落库（审查 CR-A4-013 去重：原 `_applyScopeStamp` 与 `_hookJoin` 两段
  /// 同构）：读行 → 差集 → CSV 并集 → setGroup；返回本次真正并入的组（已全含=空）。
  Future<Set<String>> _mergeGroups(
      String table, String uuid, Set<String> groups, String t) async {
    final row = await byUuid(table, uuid);
    if (row == null) return const <String>{};
    final add = groups
        .difference(RowStore.splitGroups(row['group_id'] as String?).toSet());
    if (add.isEmpty) return const <String>{};
    var csv = row['group_id'] as String?;
    for (final g in add) {
      csv = RowStore.addGroupCsv(csv, g);
    }
    await setGroup(table, uuid, csv, t);
    return add;
  }

  /// 表内是否存在未删行（SQL 探测，不读 payload）——CR-A4-004 写路径快速路径：
  /// 无 share_scope 的用户每次 put 不再全表扫描+逐行解密
  Future<bool> hasRows(String tableName) async {
    final rows = await db.customSelect(
      'SELECT 1 AS x FROM records WHERE "table" = ? AND deleted = 0 LIMIT 1',
      variables: [Variable<String>(tableName)],
      readsFrom: {db.records},
    ).get();
    return rows.isNotEmpty;
  }

  /// 整表清空（2026-09-11 清空本机数据：物理删，仅限白名单表）
  /// 动态发现全部业务表名（2026-09-12 零硬编码根治漏表）
  Future<List<String>> allTableNames() async {
    final q = db.selectOnly(db.records)..addColumns([db.records.table]);
    final rows = await q.get();
    return {for (final r in rows) r.read(db.records.table)!}.toList()..sort();
  }

  /// 仅删本机指定行（不生成同步墓碑；用于资料修复：删本地 profile 后
  /// 下一次全量 pull 用服务器资料覆盖，不会把服务器行也删掉）。
  Future<void> deleteLocalRow(String tableName, String uuid) async {
    _plainCache[tableName]?.remove(uuid);
    await (db.delete(db.records)
          ..where((r) => r.table.equals(tableName) & r.uuid.equals(uuid)))
        .go();
  }

  Future<void> deleteAll(String tableName) async {
    if (kWipeKeepTables.contains(tableName)) {
      throw ArgumentError('deleteAll 保留表: $tableName');
    }
    _plainCache.remove(tableName);
    await (db.delete(db.records)
          ..where((r) => r.table.equals(tableName)))
        .go();
  }

  /// 密文行直写（v4 pull 合并：payload 原样入库，解密延后到读取——零解密写）
  Future<void> putCipher(
      String tableName, String uuid, String createdAt, String updatedAt,
      {String ownerId = 'me',
      bool deleted = false,
      String? groupId,
      required String payload}) {
    _plainCache[tableName]?.remove(uuid);
    return (db.into(db.records).insert(
      RecordsCompanion.insert(
        table: tableName,
        uuid: uuid,
        createdAt: createdAt,
        updatedAt: updatedAt,
        ownerId: Value(ownerId),
        deleted: Value(deleted),
        groupId: Value(groupId),
        payload: payload,
      ),
      onConflict: DoUpdate(
        (old) => RecordsCompanion(
          updatedAt: Value(updatedAt),
          deleted: Value(deleted),
          groupId: Value(groupId),
          payload: Value(payload),
        ),
      ),
    ));
  }

  // ---------- 家庭共享（批4） ----------

  /// 设置行的组归属：只改 group_id 列 + updated_at（payload 不动，本地仍个人 DEK）。
  /// [groupId] 可为**逗号分隔多组**（多组共享，V3）；null/空 = 私有。
  ///
  /// unify U0（2026-09-22）：行**首次成为组行**且 owner 仍为本机缺省（'me'/空）
  /// 时，把 owner_id 真实化为当前账号 user id（meta kMetaUserId；缺省则不动）——
  /// 「谁的行谁做主」的写入侧保证（打组标的操作者即合法 owner；多组追加/他人
  /// 行已真实化则不覆盖）。
  Future<void> setGroup(
      String tableName, String uuid, String? groupId, String updatedAt) async {    String? ownerStamp;
    if (groupId != null && groupId.isNotEmpty) {
      final cur = await byUuid(tableName, uuid);
      final curOwner = cur?['owner_id'] as String?;
      if (cur != null &&
          (curOwner == null || curOwner.isEmpty || curOwner == 'me')) {
        final me = await db.getMeta(kMetaUserId);
        if (me != null && me.isNotEmpty) ownerStamp = me;
      }
    }
    _plainCache[tableName]?.remove(uuid);
    await (db.update(db.records)
          ..where((r) => r.table.equals(tableName) & r.uuid.equals(uuid)))
        .write(RecordsCompanion(
            groupId: Value(groupId == null || groupId.isEmpty ? null : groupId),
            updatedAt: Value(updatedAt),
            ownerId: ownerStamp == null
                ? const Value.absent()
                : Value(ownerStamp)));
  }

  /// 墓碑预置保护（2026-10-01 三问批拍板A）：预置行被**他人**墓碑击中时不
  /// 删本机行——摘组并把属主认领为本机账号。预置内容两端一致（种子目录
  /// 确定性 uuid），认领无损；own-过滤/后续播种判缺均按本机行处理。
  /// owner 列即读取口径（_syncPlain/watch 均以列覆盖 payload 内值）。
  Future<void> claimRow(String tableName, String uuid, String? groupId,
      String ownerId, String updatedAt) async {
    _plainCache[tableName]?.remove(uuid);
    await (db.update(db.records)
          ..where((r) => r.table.equals(tableName) & r.uuid.equals(uuid)))
        .write(RecordsCompanion(
            groupId: Value(groupId == null || groupId.isEmpty ? null : groupId),
            ownerId: Value(ownerId),
            updatedAt: Value(updatedAt)));
  }

  /// 解析 group_id 列为组列表（逗号分隔；null/空 = []）
  static List<String> splitGroups(String? csv) => (csv == null || csv.isEmpty)
      ? const []
      : csv.split(',').where((s) => s.isNotEmpty).toList();

  /// 并入一个组（去重）→ 新 CSV（无组则 null）
  static String? addGroupCsv(String? csv, String groupId) {
    final s = [...splitGroups(csv)];
    if (!s.contains(groupId)) s.add(groupId);
    return s.isEmpty ? null : s.join(',');
  }

  /// 轮换后重推：属于该组（CSV 含之）的行 updated_at 刷新（同步 push 用新 GDEK 重封）。
  /// 返回刷新行数。
  Future<int> bumpGroupRows(String groupId, String updatedAt) async {
    _plainCache.clear();
    final rows =
        await (db.select(db.records)..where((r) => r.groupId.isNotNull())).get();
    var n = 0;
    for (final r in rows) {
      if (!splitGroups(r.groupId).contains(groupId)) continue;
      n += await (db.update(db.records)
            ..where((t) => t.table.equals(r.table) & t.uuid.equals(r.uuid)))
          .write(RecordsCompanion(updatedAt: Value(updatedAt)));
    }
    return n;
  }

  /// 部分更新白名单列（软删/恢复：不动 payload）
  Future<void> touchDeleted(String tableName, String uuid, bool deleted, String updatedAt) {
    _plainCache[tableName]?[uuid]?['deleted'] = deleted;
    return (db.update(db.records)
          ..where((r) => r.table.equals(tableName) & r.uuid.equals(uuid)))
        .write(RecordsCompanion(deleted: Value(deleted), updatedAt: Value(updatedAt)));
  }

  // ---------- 读 ----------

  /// 全表 wire 行（含软删；[since] 只取 updated_at >）
  Future<List<Map<String, Object?>>> scan(String tableName, {String? since}) async {
    final q = db.select(db.records)
      ..where((r) =>
          r.table.equals(tableName) &
          (since == null ? const Constant(true) : r.updatedAt.isBiggerThanValue(since)));
    final rows = await q.get();
    final out = <Map<String, Object?>>[];
    for (final r in rows) {
      final j = await _parse(tableName, r);
      if (j != null) out.add(_strip(j));
    }
    return out;
  }

  /// 单行（uuid）；不存在（或密文+无钥不可读）返回 null
  Future<Map<String, Object?>?> byUuid(String tableName, String uuid) async {
    final rows = await (db.select(db.records)
          ..where((r) => r.table.equals(tableName) & r.uuid.equals(uuid)))
        .get();
    if (rows.isEmpty) return null;
    final j = await _parse(tableName, rows.single);
    return j == null ? null : _strip(j);
  }

  /// 明文行 watch：SQL 过滤白名单（table/deleted），每行解密；drift 表变更自动重发。
  /// 业务字段过滤/排序由调用方在内存做。
  /// 上锁联动（2026-09-11 退出登录全锁）：清缓存——数据不可见由全局锁定门
  /// 接管（整树不渲染）；此处保证解锁后不吐旧明文缓存。
  /// 2026-12-05：逻辑并入 [notifyRecordsChanged]（清缓存+表失效通知——
  /// 锁定同样要重发流，UI 从「部分可见」收敛到「密文不可见」）。
  Future<void> onLocked() async {
    notifyRecordsChanged();
  }

  /// 密钥状态变化联动（2026-12-05 屏幕冻结根修）：drift watch 只在表写
  /// 入时重发，而锁定/解锁改变密文行可见性却不写表——流冻结在旧快照
  /// （真机实锚：解锁后只显示部分数据/立即同步无反应/重启才全量，库内
  /// 行始终完整）。清两级缓存（明文缓存含旧可见性结果、cipher 可能换）
  /// + 手动触发 records 表失效通知——全部「SQL 只过滤白名单列」的
  /// watch 立即重查重发。
  Future<void> notifyRecordsChanged() async {
    _plainCache.clear();
    _cipherCache = null;
    db.markTablesUpdated([db.records]);
  }

  Stream<List<Map<String, Object?>>> watch(String tableName, {bool includeDeleted = false}) {
    final q = db.select(db.records)
      ..where((r) =>
          r.table.equals(tableName) &
          (includeDeleted ? const Constant(true) : r.deleted.equals(false)));
    return q.watch().asyncMap((rows) async {
      final out = <Map<String, Object?>>[];
      for (final r in rows) {
        final j = await _parse(tableName, r);
        if (j != null) out.add(_strip(j));
      }
      return out;
    });
  }

  // ---------- at-rest 加密转换（密钥事件触发） ----------

  /// 全量明文 payload → 密文，存量 v1 密文 → v2（行身份 AAD，CR-A1a-005）+
  /// VACUUM。幂等：无待转换行则跳过。返回转换/升级行数（0=无需处理）。
  /// 前置：DEK 可用（调用方保证）。
  /// 性能：batch 单事务（AC④ 千行 <3s——逐行事务会放大 fsync 成本）。
  Future<int> ensureAtRestEncrypted() async {
    final cipher = await _cipher();
    if (cipher == null) return 0;
    final rows = await db.select(db.records).get();
    final plainRows =
        rows.where((r) => !isCipherEnvelope(r.payload)).toList();
    // 存量 v1（无行身份 AAD）升级为 v2：一次性、幂等（v2 行不再入选）。
    // 不可解的行（异 DEK 残留等）跳过不动——升级失败不得让启动链路崩。
    final legacyRows = rows
        .where((r) => isCipherEnvelope(r.payload) && !r.payload.contains('"v":"2"'))
        .toList();
    if (plainRows.isEmpty && legacyRows.isEmpty) {
      return 0;
    }
    // 先逐行 seal（AES 每行 ~0.6ms），再 batch 单事务写（避免逐行 fsync）
    final sealed = <(String, String, String)>[]; // (table, uuid, payload)
    for (final r in plainRows) {
      final plain = Map<String, Object?>.from(jsonDecode(r.payload) as Map);
      sealed.add((r.table, r.uuid,
          await cipher.seal(plain, aad: FieldCipher.rowAad(r.table, r.uuid))));
    }
    var upgraded = 0;
    for (final r in legacyRows) {
      try {
        final plain = Map<String, Object?>.from((await cipher.open(r.payload)) as Map);
        sealed.add((r.table, r.uuid,
            await cipher.seal(plain, aad: FieldCipher.rowAad(r.table, r.uuid))));
        upgraded++;
      } catch (e) {
        diagLog.w('row-store', 'v1 密文升级跳过（不可解）: ${r.table}/${r.uuid} ($e)');
      }
    }
    await db.batch((b) {
      for (final (table, uuid, payload) in sealed) {
        b.update(
          db.records,
          RecordsCompanion(payload: Value(payload)),
          where: (t) => t.table.equals(table) & t.uuid.equals(uuid),
        );
      }
    });
    _plainCache.clear();
    // VACUUM 覆盖明文磁盘页（AC②；web/wasm 同样支持）
    await db.customStatement('VACUUM');
    return plainRows.length + upgraded;
  }

  /// 当前是否存在明文 payload 行（诊断/AC 测试）
  Future<int> plainRowCount() async {
    final rows = await db.select(db.records).get();
    return rows.where((r) => !isCipherEnvelope(r.payload)).length;
  }

  /// 当前是否存在密文 payload 行（与 [plainRowCount] 对称；安全守卫用）：
  /// 「本机有密文行」意味着存在依赖某把 DEK 的数据——丢钥/换钥前必须先确保
  /// 这些行可弃（审查 A1b 待复核项收口：清库半途失败残留 + 后续注册/启用会
  /// 把旧密文行永久钉死并推给服务器）。
  Future<bool> hasCipherPayloadRows() async {
    final rows = await db.select(db.records).get();
    return rows.any((r) => isCipherEnvelope(r.payload));
  }
}
