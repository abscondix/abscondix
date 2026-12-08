import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

import '../core/config.dart';
import '../core/crypto/field_cipher.dart';
import '../features/sync/meta_keys.dart' show kMetaUserId;
import 'app_db.dart';
import 'row_store.dart';
import 'tables.dart';
import '../core/diag_log.dart' show diagLog;

part 'sync_dao.g.dart';

/// 组密钥解析器（批4）：groupId → GDEK 加密器（未缓存/无组返回 null）。
typedef GroupCipherResolver = Future<FieldCipher?> Function(String groupId);

/// 同步专用 DAO（H2 单表化重写）：读 records 脏行与 LWW 合并。
///
/// - **v4 密文管道（E2EE）**：payload 与本地存储同一密文形态（AC⑥）——
///   push 直接输出 payload 列（明文态行现场 seal），pull 密文行直写（零解密，
///   解密延后到读取）。
/// - v3 明文管道（迁移期兼容）：payload 解析为明文 wire 输出/写入。
/// - LWW 仲裁按 updated_at（行级，严格大于才覆盖；相等跳过保幂等）。
@DriftAccessor(tables: [Records])
class SyncDao extends DatabaseAccessor<AppDb> with _$SyncDaoMixin {
  SyncDao(super.attachedDatabase);

  static const tableKeys = RowStoreTables.legacy;

  Future<List<RecordRow>> _dirty(
      String? since, int limitTotal, List<String> tables,
      {String? atTs, Set<String>? excludeUuids}) async {
    return (db.select(db.records)
          ..where((r) {
            var cond = r.table.isIn(tables);
            if (atTs != null) {
              // 审查 CR-A2-001：按指定时刻取行（同刻排水用；忽略 since）
              cond = cond & r.updatedAt.equals(atTs);
            } else if (since != null) {
              cond = cond & r.updatedAt.isBiggerThanValue(since);
            }
            if (excludeUuids != null && excludeUuids.isNotEmpty) {
              cond = cond & r.uuid.isNotIn(excludeUuids.toList());
            }
            return cond;
          })
          ..orderBy([(r) => OrderingTerm.asc(r.updatedAt)])
          ..limit(limitTotal))
        .get();
  }

  /// 同刻 tie-break（审查 CR-A2-006）：双方明文按 [canonicalJsonOf] 比较，
  /// incoming 严格大者胜；任一侧不可得/解不开 → false（本地胜，保守不覆盖）。
  static Future<bool> _sameTsIncomingWins(String table, String id,
      RecordRow old, Map<String, Object?>? incoming, FieldCipher? personal) async {
    if (incoming == null) return false;
    final local = await localPlainForTie(table, id, old.payload, personal);
    if (local == null) return false;
    // 只比业务内容：剔除行上列——读取时它们总被列覆盖（_syncColumns），且
    // 「只改列不重封」路径（软删/加组/scope 打标）让 payload 内值与列合法漂移，
    // 算进去会把同内容误判成不同版本（family_sync_simulation 实锚）。
    final wins = canonicalJsonOf(_tieComparable(incoming))
            .compareTo(canonicalJsonOf(_tieComparable(local))) >
        0;
    return wins;
  }

  /// tie-break 比较面（剔行上列）
  static const _tieStripKeys = {
    'uuid', 'owner_id', 'created_at', 'updated_at', 'deleted', 'group_id',
  };

  static Map<String, Object?> _tieComparable(Map<String, Object?> m) {
    final out = Map<String, Object?>.from(m);
    for (final k in _tieStripKeys) {
      out.remove(k);
    }
    return out;
  }

  /// 本地 payload 明文（tie-break 用）：明文 JSON 直解；密文→DEK 附 AAD 解。
  @visibleForTesting
  static Future<Map<String, Object?>?> localPlainForTie(
      String table, String id, String payload, FieldCipher? personal) async {
    if (!isCipherEnvelope(payload)) {
      try {
        return Map<String, Object?>.from(jsonDecode(payload) as Map);
      } catch (_) {
        return null;
      }
    }
    if (personal == null) return null;
    try {
      return Map<String, Object?>.from((await personal.open(payload,
          aad: FieldCipher.rowAad(table, id))) as Map);
    } catch (_) {
      return null;
    }
  }

  /// 键递归排序的规范 JSON（tie-break 决胜序——与 map 插入序无关，
  /// 两端对同一逻辑内容得到同一字符串）
  @visibleForTesting
  static String canonicalJsonOf(Object? v) {
    if (v is Map) {
      final keys = v.keys.map((k) => k.toString()).toList()..sort();
      return '{${keys.map((k) => '${jsonEncode(k)}:${canonicalJsonOf(v[k])}').join(',')}}';
    }
    if (v is List) return '[${v.map(canonicalJsonOf).join(',')}]';
    return jsonEncode(v);
  }

  /// v4 密文行（push）：{table,id,updated_at,deleted,payload}。
  /// payload 列为明文（未启用 E2EE 时期写入）的行现场 seal——只转换输出，不改库。
  /// 白名单字段以行上明文列为准（touchDeleted 只改列）。
  /// [tables] 默认全量可同步集（legacy+E2EE 门控路由）；E2EE 门控路由
  /// （保险库/日程/健康）仅经此密文管道上行，v3 明文管道永不携带（红线）。
  Future<List<Map<String, Object?>>> dirtyCipherRows(String? since,
      {int limitTotal = kSyncBatchLimit,
      List<String> tables = RowStoreTables.syncable,
      GroupCipherResolver? groupCipher,
      String? atTs,
      Set<String>? excludeUuids}) async {
    final rows = await _dirty(since, limitTotal, tables,
        atTs: atTs, excludeUuids: excludeUuids);
    final cipher = await attachedDatabase.rs.cipherOrNull();
    final out = <Map<String, Object?>>[];
    for (final r in rows) {
      final groups = RowStore.splitGroups(r.groupId);
      if (groups.isNotEmpty) {
        // 多组共享（V3）：按组展开成多份 wire 行（每份用该组 GDEK 封；server 侧
        // user_id=组 ID 各存一行）。本地 at-rest 仍个人 DEK。
        final plain = await _openRow(r, cipher);
        if (plain == null) continue;
        final env = _withEnvelope(plain, r);
        // unify U0：组行携带原始 owner user id（真实化后的；'me'=缺省不上行）
        final owner = (r.ownerId.isEmpty || r.ownerId == 'me') ? null : r.ownerId;
        for (final gid in groups) {
          final g = await groupCipher?.call(gid);
          if (g == null) continue; // 该组无密钥：跳过（不上行）
          out.add({
            'table': r.table,
            'id': r.uuid,
            'updated_at': r.updatedAt,
            'deleted': r.deleted,
            // CR-A1a-005：v2 AAD 绑行身份（表+行 id；组行 wire 与本地同一逻辑行）
            'payload':
                await g.seal(env, aad: FieldCipher.rowAad(r.table, r.uuid)),
            'group_id': gid,
            'owner': ?owner,
          });
        }
        continue;
      }
      if (!isCipherEnvelope(r.payload)) {
        final c = cipher;
        if (c == null) {
          // 无 DEK：v4 管道前置已保证 unlocked，此处防御性跳过（不允许明文上行）
          continue;
        }
        out.add({
          'table': r.table,
          'id': r.uuid,
          'updated_at': r.updatedAt,
          'deleted': r.deleted,
          'payload': await c.seal(_syncPlain(r),
              aad: FieldCipher.rowAad(r.table, r.uuid)),
        });
      } else {
        out.add({
          'table': r.table,
          'id': r.uuid,
          'updated_at': r.updatedAt,
          'deleted': r.deleted,
          'payload': r.payload,
        });
      }
    }
    return out;
  }

  /// 打开行 payload（密文→解密，明文→解析）；无密钥且为密文 → null；
  /// 解密认证失败（跨行搬运/损坏，CR-A1a-005）→ null 不上行
  Future<Map<String, Object?>?> _openRow(RecordRow r, FieldCipher? cipher) async {
    if (!isCipherEnvelope(r.payload)) {
      return Map<String, Object?>.from(jsonDecode(r.payload) as Map);
    }
    if (cipher == null) return null;
    try {
      return Map<String, Object?>.from((await cipher.open(r.payload,
          aad: FieldCipher.rowAad(r.table, r.uuid))) as Map);
    } catch (e) {
      diagLog.w('sync', '本地密文行不可读（跳过上推）: ${r.table}/${r.uuid} ($e)');
      return null;
    }
  }

  static Map<String, Object?> _withEnvelope(Map<String, Object?> j, RecordRow r) {
    j['uuid'] = r.uuid;
    j['owner_id'] = r.ownerId;
    j['created_at'] = r.createdAt;
    j['updated_at'] = r.updatedAt;
    j['deleted'] = r.deleted;
    return j;
  }

  /// 明文 wire 行（**测试/诊断助手**）：2026-09-14 v3 明文同步管道已移除——
  /// 此方法仅供测试读取本地明文行；生产同步一律走密文管道。只含 legacy 七表。
  Future<Map<String, List<Map<String, Object?>>>> plainRowsByTable(String? since,
      {int limitTotal = kSyncBatchLimit}) async {
    final rows = await _dirty(since, limitTotal, RowStoreTables.legacy);
    final out = <String, List<Map<String, Object?>>>{
      for (final t in tableKeys) t: <Map<String, Object?>>[],
    };
    for (final r in rows) {
      if (isCipherEnvelope(r.payload)) {
        // 密文行出现在 v3 路径=状态异常（E2EE 已启用应走 v4）；不静默
        throw StateError('v3 明文管道遇到密文 payload（E2EE 已启用？应走 v4）');
      }
      out[r.table]!.add(_syncPlain(r));
    }
    return out;
  }

  /// payload 解析 + 白名单列覆盖（deleted/updated_at 等以列为准）
  static Map<String, Object?> _syncPlain(RecordRow r) {
    final j = Map<String, Object?>.from(jsonDecode(r.payload) as Map);
    j['uuid'] = r.uuid;
    j['owner_id'] = r.ownerId;
    j['created_at'] = r.createdAt;
    j['updated_at'] = r.updatedAt;
    j['deleted'] = r.deleted;
    return j;
  }

  /// v4 密文行合并（pull）：LWW 按 updated_at + **将写入/同刻行的逐行解密验证**
  /// （换 DEK 重启用场景下 server 旧密文对新密钥不可读——MAC 失败行跳过不混库，
  /// 计入 skippedBadCipher；正确性优先于"零解密写"性能措辞，偏离记入报告）。
  /// 审查 CR-A2-003：严格旧于本地且非墓碑的行先于解密短路（注定 LWW 跳过——
  /// 相B 每轮全量 pull 时不再固定全量解密），同刻行仍需解密做 tie-break。
  /// 返回 (merged, skippedBadCipher)。
  Future<(int, int)> mergeCipherRows(List<Map<String, Object?>> rows,
      {GroupCipherResolver? groupCipher,
      Set<String>? presetUuids,
      void Function(Map<String, Object?> row)? onMissingKey}) async {
    if (rows.isEmpty) return (0, 0);
    final existing = await _existingMeta(
        rows.map((r) => (table: r['table'] as String, uuid: r['id'] as String)).toList());
    final personal = await attachedDatabase.rs.cipherOrNull();
    var n = 0;
    var bad = 0;
    for (final r in rows) {
      final gid = r['group_id'] as String?;
      final payload = r['payload'] as String;
      final old = existing['${r['table']}/${r['id']}'];
      final cur = r['updated_at'] as String;
      final isTombstone = r['deleted'] == true;
      // 审查 CR-A2-003：严格旧于本地且非墓碑 → 注定被 LWW 跳过，无需解密验证
      // （旧实现全量行先解密再比较——相B 每轮固定全量解密开销）；只并组归属后短路。
      if (old != null && cur.compareTo(old.updatedAt) < 0 && !isTombstone) {
        if (gid != null) {
          final newCsv = RowStore.addGroupCsv(old.groupId, gid);
          if (newCsv != old.groupId) {
            await attachedDatabase.rs.setGroup(
                r['table'] as String, r['id'] as String, newCsv, old.updatedAt);
          }
        }
        continue;
      }
      // 审查 CR-A1a-005：v2 密文 AAD 绑行身份——组行 wire 与本地重封一致用表+行 id；
      // 恶意 server 把行 A 密文挂到行 B 时此处认证失败（bad 跳过，不入库）。
      final rowAad =
          FieldCipher.rowAad(r['table'] as String, r['id'] as String);
      final String storePayload;
      // 组行明文（墓碑属主判定用；私有行不需要）
      Map<String, Object?>? groupPlain;
      // 审查 CR-A2-006：同刻 tie-break 用的 incoming 明文（组行=解出明文；
      // 私有序=解密验证顺手捕获；明文态=直解；不可得=null→本地胜保守）
      Map<String, Object?>? incomingPlain;
      if (gid != null) {
        // 家庭共享（批4）：组行用 GDEK 解、再以个人 DEK 重封落本地（at-rest 链不变）
        final g = await groupCipher?.call(gid);
        if (g == null || personal == null) {
          // 审查 CR-A1a-002：密钥缺失=可能瞬时（预热失败）——回报调用方，
          // 供游标推进避让；否则瞬时缺钥会变成永久漏行。
          onMissingKey?.call(r);
          bad++;
          continue;
        }
        try {
          groupPlain =
              Map<String, Object?>.from((await g.open(payload, aad: rowAad)) as Map);
        } catch (e) {
          bad++;
          diagLog.w('sync', '组行解密失败: ${r['id']} ($e)');
          continue;
        }
        incomingPlain = groupPlain;
        storePayload = await personal.seal(groupPlain, aad: rowAad);
      } else {
        // 解密验证：不可读（旧密钥密文/损坏/跨行替换）→ 跳过不污染本地库
        if (personal != null) {
          try {
            incomingPlain = Map<String, Object?>.from(
                (await personal.open(payload, aad: rowAad)) as Map);
          } catch (e) {
            bad++;
            diagLog.w('sync', '私有行解密失败: ${r['id']} ($e)');
            continue;
          }
        } else if (!isCipherEnvelope(payload)) {
          try {
            incomingPlain = Map<String, Object?>.from(jsonDecode(payload) as Map);
          } catch (_) {/* 明文损坏：tie-break 不可得→保守本地胜 */}
        }
        storePayload = payload;
      }

      // 墓碑属主判定（2026-10-01 数据消失事故治本）：取消共享墓碑=payload
      // 带 owner_id（_payloadOf 只去 group_id）。**自有行的墓碑只摘组归属、
      // 不删本机行**——取消共享=退出组可见性，不是删作者数据；旧实现无
      // 属主判定，作者其他设备（如同账号 web 端）/updated_at 落后的副本
      // 一律被删（真机实锚：取消共享后裤子上衣从物品列表消失、共享树仍在）。
      if (isTombstone && gid != null) {
        final owner = (groupPlain?['owner_id'] as String?) ?? 'me';
        final myUid = await attachedDatabase.getMeta(kMetaUserId);
        final mine = owner == 'me' || owner.isEmpty || owner == myUid;
        if (mine) {
          if (old != null) {
            final remain = RowStore.splitGroups(old.groupId)
                .where((g) => g != gid)
                .toList();
            await attachedDatabase.rs.setGroup(
                r['table'] as String,
                r['id'] as String,
                remain.isEmpty ? null : remain.join(','),
                old.updatedAt);
          }
          n++;
          continue;
        }
        // 墓碑预置保护（2026-10-01 三问批拍板A）：他人墓碑击中**预置行**
        // （种子目录确定性 uuid，两端同 uuid 播种）——不删本机行：摘组 +
        // 属主认领为本机。预置=环境设施，删除伤成员自己的库（真机实锚：
        // A 域共享→取消后 B 的预置分类全灭）；认领后 own-过滤/播种判缺
        // 均按本机行处理，内容两端一致无损。
        if (presetUuids != null && presetUuids.contains(r['id'])) {
          if (old != null) {
            final remain = RowStore.splitGroups(old.groupId)
                .where((g) => g != gid)
                .toList();
            await attachedDatabase.rs.claimRow(
                r['table'] as String,
                r['id'] as String,
                remain.isEmpty ? null : remain.join(','),
                myUid ?? 'me',
                cur);
          }
          n++;
          continue;
        }
      }

      // 多组（V3）：并入组归属（本地已有组则 union——不因 stale/自身副本丢组）
      // **墓碑不回填**（2026-10-01 复活事故治本）：等值跳过时把组加回=刚
      // 取消共享的行被自己的墓碑回声重新入组（B 端「消失又复活」闪烁源）
      final newCsv = (gid != null && !isTombstone)
          ? RowStore.addGroupCsv(old?.groupId, gid)
          : old?.groupId;
      if (old != null) {
        final cmp = cur.compareTo(old.updatedAt);
        // 审查 CR-A2-006：同刻（cmp==0）不再无脑「本地胜」——按解出明文的
        // 规范序确定性决胜，各端收敛到同一版本（服务器先到者保留不影响收敛）。
        final incomingWins = cmp > 0 ||
            (cmp == 0 &&
                await _sameTsIncomingWins(r['table'] as String,
                    r['id'] as String, old, incomingPlain, personal));
        if (!incomingWins) {
          // payload 不覆盖；但若并入了新组，仅更新组归属（updated_at 不动）
          if (newCsv != old.groupId) {
            await attachedDatabase.rs.setGroup(
                r['table'] as String, r['id'] as String, newCsv, old.updatedAt);
          }
          continue;
        }
      }
      // Q1 冲突快照（2026-10-02）：非墓碑胜者即将覆盖本地现行行——败者
      // 完整留档（仅本机，30 天可找回）。墓碑胜者走现有软删+回收站兜底，
      // 不重复快照；豁免表（kNoSnapshotTables，N1 预留）跳过。
      if (old != null && !isTombstone) {
        await attachedDatabase.trashDao.snapshotLoser(old, cur);
      }
      await attachedDatabase.rs.putCipher(
        r['table'] as String,
        r['id'] as String,
        cur, // v4 pull 行无 created_at（server 不存）——以 updated_at 代（本地仅展示用）
        cur,
        // unify U0：原始 owner 透传落列（wire 无 owner=未提供，回缺省 'me'）
        ownerId: (r['owner'] as String?) ?? 'me',
        deleted: r['deleted'] as bool? ?? false,
        groupId: newCsv,
        payload: storePayload,
      );
      n++;
    }
    return (n, bad);
  }

  /// v3 明文合并（pull）：LWW + put（DEK 可用时 payload 落密文，否则明文——
  /// 与本地存储态一致）。
  Future<int> mergeWire(String table, List<Map<String, Object?>> rows) async {
    if (rows.isEmpty) return 0;
    final existing = await _existingMeta(
        [for (final r in rows) (table: table, uuid: r['uuid'] as String)]);
    var n = 0;
    for (final r in rows) {
      final old = existing['$table/${r['uuid']}'];
      final cur = r['updated_at'] as String;
      if (old != null && cur.compareTo(old.updatedAt) <= 0) continue;
      // Q1 冲突快照（2026-10-02，同 mergeCipherRows 语义）：明文管道覆盖前留档
      if (old != null && (r['deleted'] as bool? ?? false) != true) {
        await attachedDatabase.trashDao.snapshotLoser(old, cur);
      }
      await attachedDatabase.rs.put(table, r);
      n++;
    }
    return n;
  }

  Future<Map<String, RecordRow>> _existingMeta(
      List<({String table, String uuid})> keys) async {
    if (keys.isEmpty) return {};
    final byTable = <String, List<String>>{};
    for (final k in keys) {
      byTable.putIfAbsent(k.table, () => []).add(k.uuid);
    }
    final out = <String, RecordRow>{};
    for (final e in byTable.entries) {
      final rows = await (db.select(db.records)
            ..where((r) => r.table.equals(e.key) & r.uuid.isIn(e.value)))
          .get();
      for (final r in rows) {
        out['${r.table}/${r.uuid}'] = r;
      }
    }
    return out;
  }
}

/// 表路由名集合（**唯一来源**——M1-1 去重：RowStore 侧的复制清单已删；
/// 独立常量避免 DAO ↔ store 相互 import）
class RowStoreTables {
  /// v3 明文管道表（迁移期兼容）——新域**永不加入**（明文上行红线）
  static const legacy = [
    'books',
    'categories',
    'transactions',
    'items',
    'item_events',
    'item_categories',
    'accounts',
  ];

  /// E2EE 门控路由（2026-09-08 records 域多端同步）：
  /// 仅走 v4 密文管道；未启用 E2EE = 纯本地不同步。
  /// 保险库（密码）/健康（PIPL 敏感）明文上行=红线，日程同机制统一。
  static const e2eeOnly = [
    'schedules',
    'vault_entries',
    'health_visits',
    'health_metrics',
    'health_medications',
    'health_exams',
    'ai_messages', // 对话记录原文（历史功能遗留表；透明可查，随 E2EE 体系同步）
    'ai_sessions', // 会话元数据（域标签+重命名标题）
    'user_prefs', // 可同步用户偏好（2026-09-12 跨端布局/种类字典；uuid=key KV 行）
    // 出网脱敏映射（v2 P2 拍板③：随行同步——换设备同会话续用占位符还原；
    // 密文保护，泄露面=已脱敏词条本身）
    'ai_redaction_map',
    // 隐私档案（v2 P2 拍板④：独立 records 路由——脱敏词条语义与 vault 凭据分离）
    'privacy_profile',
    // 家庭共享共享范围配置（unify U1a：树形粒度，组行随 GDEK 同步）
    'share_scope',
    // 地点收藏（v1.3 N2 重做版 2026-10-06：地图式收藏——饭馆/秘密地点等
    // 有价值个人数据，多端同步；走 E2EE 密文管道同 vault/健康口径）
    'place_favs',
    // 事务清单（v1.3 N3 2026-10-05：飞行员检查清单模式——预置急救/旅行
    // 等知识型清单+自建；多端加密同步）
    'checklists',
    // 相册（2026-10-16 附件统一批·2b 相册语义重定义）：独立隐私照片库
    // ——每行一张照片（photo_meta 单元素数组）；不聚合业务照片
    'album_photos',
    // 资料速记（2026-10-25 A1）：永久备忘——10-29 补同步注册（此前漏配
    // 两端白名单：本机/整库备份正常，跨设备不生效）
    'notes',
    // 保险箱收纳登记（2026-10-25 批B）：哪张表的哪条在箱——同上补注册
    'vault_members',
    // 应急包随包文件（2026-11-05 P4）：全局池——行（name+photo_meta）走
    // records 密文管道，文件本体走 blob 通道（photoMetaTables 同步注册）
    'kit_files',
    // 预算预期项（2026-11-07 预算格批）：计划态收支预期+余额推演数据源，
    // 与 transactions（事实态）物理隔离（spec-ledger-forecast）——同上
    // 「两端同批」纪律（server e2ee.ts ALLOWED_TABLES 同批扩）
    'forecast_entries',
    // 记账成员（2026-12-06 负责人需求）：流水 member_uuid 引用的成员表
    // ——预置常用+行内自建；两端同批（server e2ee.ts 同步扩）
    'members',
  ];

  /// v4 密文管道全量集合
  static const syncable = [...legacy, ...e2eeOnly];
}
