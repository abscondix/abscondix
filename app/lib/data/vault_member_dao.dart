/// 保险箱收纳登记（批B 2026-10-25：保险箱=收纳容器——+ 号从物品域各格
/// 选**已存条目**挪入，原位置隐藏；移出即还原。登记表 records 路由
/// `vault_members`：{table, target_uuid}=哪个表的哪条在箱（业务表零改动
/// ——跨类型收纳的通用归属层；同步随 records 管道）。
library;

import 'package:drift/drift.dart' show DatabaseAccessor, DriftAccessor;

import '../core/time.dart' show nowUtcIso;
import '../core/uuid.dart' show newUuid;
import 'app_db.dart';
import 'row_store.dart';
import 'tables.dart' show Records;

part 'vault_member_dao.g.dart';

/// 收纳登记实体
class VaultMember {
  VaultMember({
    required this.uuid,
    this.ownerId = 'me',
    required this.table,
    required this.targetUuid,
    required this.createdAt,
    required this.updatedAt,
    this.deleted = false,
  });

  final String uuid;
  final String ownerId;

  /// 来源表名（'items'/'album_photos'/'vault_entries'/'place_favs'/
  /// 'emergency_kits' 等——挪入不物理移动，只登记）
  final String table;
  final String targetUuid;
  final String createdAt;
  final String updatedAt;
  final bool deleted;

  static VaultMember fromWire(Map<String, Object?> j) => VaultMember(
        uuid: j['uuid'] as String,
        ownerId: j['owner_id'] as String? ?? 'me',
        table: j['table'] as String,
        targetUuid: j['target_uuid'] as String,
        createdAt: j['created_at'] as String,
        updatedAt: j['updated_at'] as String,
        deleted: j['deleted'] as bool? ?? false,
      );
}

@DriftAccessor(tables: [Records])
class VaultMemberDao extends DatabaseAccessor<AppDb>
    with _$VaultMemberDaoMixin {
  VaultMemberDao(super.attachedDatabase);

  static const table = 'vault_members';

  RowStore get _rs => attachedDatabase.rs;

  /// 挪入（登记）；幂等（同 table+target 已在箱=no-op）
  Future<void> moveIn({required String table, required String targetUuid}) async {
    if (await isInVault(table, targetUuid)) return;
    final now = nowUtcIso();
    await _rs.put(VaultMemberDao.table, {
      'uuid': newUuid(),
      'owner_id': 'me',
      'table': table,
      'target_uuid': targetUuid,
      'created_at': now,
      'updated_at': now,
      'deleted': false,
    });
  }

  /// 移出（软删登记——同步传播；原位置随过滤解除恢复显示）
  Future<void> moveOut(String memberUuid) async {
    final j = await _rs.byUuid(table, memberUuid);
    if (j == null) return;
    await _rs.put(table, {
      ...j,
      'deleted': true,
      'updated_at': nowUtcIso(),
    });
  }

  Future<bool> isInVault(String table, String targetUuid) async {
    // 注意扫自己的登记表（VaultMemberDao.table）——参数 table 是来源表名，
    // 变量遮蔽下写 scan(table) 会错查来源表（批B 自测实锚）
    final rows = await _rs.scan(VaultMemberDao.table);
    return rows.any((j) =>
        j['deleted'] != true &&
        j['table'] == table &&
        j['target_uuid'] == targetUuid);
  }

  /// 在箱集合（各列表过滤用：命中即隐藏）
  Stream<Set<(String, String)>> watchInVault() {
    return _rs.watch(table).map((rows) => {
          for (final j in rows)
            if (j['deleted'] != true) (j['table'] as String, j['target_uuid'] as String),
        });
  }

  /// 在箱登记全量（保险箱列表用——按挪入时间新→旧）
  Stream<List<VaultMember>> watchAll() {
    return _rs.watch(table).map((rows) {
      final list =
          rows.map(VaultMember.fromWire).where((m) => !m.deleted).toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }
}
