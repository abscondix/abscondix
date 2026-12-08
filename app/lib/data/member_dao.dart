/// 记账成员 DAO（2026-12-06 负责人需求：记一笔时标记「本人/父母/配偶/
/// 孩子」等成员——这笔钱为谁而花）。members 表（RowStore 密文管道）；
/// 预置常用成员+表单行内自建；流水经 transactions.member_uuid 引用。
library;

import 'package:drift/drift.dart';

import '../core/errors.dart' show AppException;
import '../core/time.dart' show nowUtcIso;
import '../core/uuid.dart';
import 'app_db.dart';
import 'entities.dart';
import 'row_store.dart';

/// 预置成员目录（确定性 uuid——两端同 uuid 播种，墓碑/预置保护同口径）
/// 2026-12-07 负责人验收批：收敛为本人/配偶/父母/子女四条（原父/母/子/女
/// 四分法拆得太细——「父母」合并、「子女」合并）；旧六分法预置（father/
/// mother/son/daughter uuid）播种时软删清退（重整=墓碑同步两端口径一致）。
class MemberSeed {
  const MemberSeed(this.uuid, this.zh, this.en, this.sortOrder);
  final String uuid;
  final String zh;
  final String en;
  final int sortOrder;
}

/// 本人 uuid（表单默认成员=本人的常量出口——记账不选即本人语义）
const String kSelfMemberUuid = 'seed-member-self';

const kMemberSeeds = <MemberSeed>[
  MemberSeed(kSelfMemberUuid, '本人', 'Self', 0),
  MemberSeed('seed-member-spouse', '配偶', 'Spouse', 1),
  MemberSeed('seed-member-parents', '父母', 'Parents', 2),
  MemberSeed('seed-member-children', '子女', 'Children', 3),
];

/// 旧六分法预置 uuid（清退名单——播种时软删，防升级端残留）
const kLegacyMemberSeeds = <String>[
  'seed-member-father',
  'seed-member-mother',
  'seed-member-son',
  'seed-member-daughter',
];

class MemberDao extends DatabaseAccessor<AppDb> {
  MemberDao(super.db);
  RowStore get _rs => db.rs;

  /// 全量成员（未软删，按 sortOrder/创建序）——表单下拉数据源
  Stream<List<MemberEntry>> watchMembers() {
    return _rs.watch('members').map((rows) {
      final list = rows.map(MemberEntry.fromWire).toList()
        ..sort((a, b) {
          final c = a.sortOrder.compareTo(b.sortOrder);
          return c != 0 ? c : a.createdAt.compareTo(b.createdAt);
        });
      return list;
    });
  }

  Future<List<MemberEntry>> scanMembers() async {
    final rows = await _rs.scan('members');
    final list = rows.map(MemberEntry.fromWire).toList()
      ..sort((a, b) {
        final c = a.sortOrder.compareTo(b.sortOrder);
        return c != 0 ? c : a.createdAt.compareTo(b.createdAt);
      });
    return list;
  }

  Future<MemberEntry?> memberByUuid(String uuid) async {
    final j = await _rs.byUuid('members', uuid);
    return j == null ? null : MemberEntry.fromWire(j);
  }

  /// 行内新建（表单 onNew）：重名幂等返回既有行
  Future<String> insertMember(String name) async {
    if (name.trim().isEmpty) {
      throw AppException('member_name_empty', field: 'name');
    }
    final existing = await scanMembers();
    final dup = existing
        .where((m) => m.name.trim() == name.trim())
        .firstOrNull;
    if (dup != null) return dup.uuid;
    final now = nowUtcIso();
    final e = MemberEntry(
      uuid: newUuid(),
      createdAt: now,
      updatedAt: now,
      name: name.trim(),
      sortOrder: (existing.map((m) => m.sortOrder).fold(0, (a, b) => a > b ? a : b)) + 1,
    );
    await _rs.put('members', e.toWire());
    return e.uuid;
  }

  /// 预置播种（逐 uuid 判缺——「members 在而预置缺」部分态可补；幂等）+
  /// 旧六分法清退（father/mother/son/daughter 软删——2026-12-07 收敛四分法）
  Future<int> seedMembersIfEmpty(String lang) async {
    final zh = lang == 'zh';
    var n = 0;
    for (final s in kMemberSeeds) {
      final old = await memberByUuid(s.uuid);
      if (old != null) continue;
      final now = nowUtcIso();
      await _rs.put(
          'members',
          MemberEntry(
            uuid: s.uuid,
            createdAt: now,
            updatedAt: now,
            name: zh ? s.zh : s.en,
            sortOrder: s.sortOrder,
          ).toWire());
      n++;
    }
    // 清退：已不在新体系的旧预置（未删的）——软删走墓碑（两端口径一致）
    for (final legacy in kLegacyMemberSeeds) {
      final row = await memberByUuid(legacy);
      if (row == null || row.deleted) continue;
      await softDelete(legacy);
    }
    return n;
  }

  /// 软删除（预置成员删除走墓碑——两端一致；流水引用不级联清（历史
  /// 流水的成员标记保留，显示时 miss 回落「未指定」）
  Future<void> softDelete(String uuid) =>
      _rs.touchDeleted('members', uuid, true, nowUtcIso());

  Future<void> restore(String uuid) =>
      _rs.touchDeleted('members', uuid, false, nowUtcIso());

  /// 跨表成员名解析（明细显示用）：uuid→name；miss（成员被删/异端未到）
  ///  null 由调用方按「未指定」处理
  Future<Map<String, String>> memberNamesOf(Iterable<String?> uuids) async {
    final out = <String, String>{};
    for (final u in uuids) {
      if (u == null || u.isEmpty || out.containsKey(u)) continue;
      final m = await memberByUuid(u);
      if (m != null) out[u] = m.name;
    }
    return out;
  }
}
