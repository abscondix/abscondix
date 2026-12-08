/// 冲突快照（Q1 质量债，schema v11，2026-10-02 设计拍板）：
/// LWW 覆盖前败者留档、30 天清理、找回=正常新写回、墓碑走回收站不快照、
/// 豁免表口（N1 预留）。设计决策见 trash_dao.dart 注释链。
library;

import 'dart:convert';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/sync_dao.dart' show SyncDao;
import 'package:abscondix/data/tables.dart' show kNoSnapshotTables;

void main() {
  late AppDb db;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  // 本地现行行（明文 payload——无 E2EE 场景，mergeCipherRows 跳过解密验证）
  Future<void> putLocal(String uuid, String name, String at) async {
    await db.rs.putCipher('items', uuid, at, at,
        payload: jsonEncode({'name': name, 'kind': 'physical'}));
  }

  // 远端行（冲突胜者形态：updated_at 更新）
  Map<String, Object?> remote(String uuid, String name, String at,
      {bool deleted = false}) {
    return {
      'table': 'items',
      'id': uuid,
      'payload': jsonEncode({'name': name, 'kind': 'physical'}),
      'updated_at': at,
      'deleted': deleted,
      'group_id': null,
    };
  }

  test('冲突覆盖 → 败者快照留档（内容完整+展示名缓存）', () async {
    await putLocal('u1', '旧版上衣', '2026-10-01T10:00:00.000000Z');
    final (merged, _) = await db.syncDao.mergeCipherRows(
        [remote('u1', '新版上衣', '2026-10-02T10:00:00.000000Z')]);
    expect(merged, 1);
    final snaps = await db.trashDao.listConflicts();
    expect(snaps.length, 1, reason: '败者留档恰好一条');
    final s = snaps.first;
    expect(jsonDecode(s.payload)['name'], '旧版上衣', reason: '快照=被覆盖的旧版');
    expect(s.loserUpdatedAt, '2026-10-01T10:00:00.000000Z');
    expect(s.winnerUpdatedAt, '2026-10-02T10:00:00.000000Z');
    expect(s.displayName, '旧版上衣', reason: '展示名在快照时刻解密缓存');
  });

  test('找回 → 行恢复旧内容+updated_at 刷新+快照消费', () async {
    await putLocal('u2', '旧版裤子', '2026-10-01T10:00:00.000000Z');
    await db.syncDao
        .mergeCipherRows([remote('u2', '新版裤子', '2026-10-02T10:00:00.000000Z')]);
    var snaps = await db.trashDao.listConflicts();
    expect(snaps.length, 1);

    await db.trashDao.restoreConflict(snaps.first.id);

    final row = await db.rs.byUuid('items', 'u2');
    expect(row?['name'], '旧版裤子', reason: '找回=恢复败者内容');
    final curRow = await (db.select(db.records)
          ..where((r) => r.table.equals('items') & r.uuid.equals('u2')))
        .getSingle();
    expect(curRow.updatedAt.compareTo('2026-10-02T10:00:00.000000Z'),
        greaterThan(0), reason: 'updated_at 刷新为写回时刻(参与 LWW)');
    snaps = await db.trashDao.listConflicts();
    expect(snaps.isEmpty, true, reason: '找回即消费快照');
  });

  test('墓碑胜者（远端删除覆盖）→ 不快照（走回收站软删兜底）', () async {
    await putLocal('u3', '将被远端删', '2026-10-01T10:00:00.000000Z');
    await db.syncDao.mergeCipherRows(
        [remote('u3', 'x', '2026-10-02T10:00:00.000000Z', deleted: true)]);
    final snaps = await db.trashDao.listConflicts();
    expect(snaps.isEmpty, true, reason: '墓碑走软删+回收站，不进冲突快照');
  });

  test('更旧+同刻规范序更小（本地胜）→ 跳过且不快照', () async {
    await putLocal('u4', '现行', '2026-10-02T10:00:00.000000Z');
    // 同刻：'同刻'(U+540C) < '现行'(U+73B0) 规范序 → incoming 负，本地胜（CR-A2-006）
    await db.syncDao
        .mergeCipherRows([remote('u4', '同刻', '2026-10-02T10:00:00.000000Z')]);
    await db.syncDao
        .mergeCipherRows([remote('u4', '更旧', '2026-10-01T09:00:00.000000Z')]);
    final snaps = await db.trashDao.listConflicts();
    expect(snaps.isEmpty, true, reason: '更旧与同刻落后分支均无覆盖无快照');
    final row = await db.rs.byUuid('items', 'u4');
    expect(row?['name'], '现行');
  });

  test('CR-A2-006 同刻 tie-break：规范序决胜——两端相反收件顺序收敛同一结果', () async {
    // 规范序与 map 插入序无关（直接钉死）
    expect(SyncDao.canonicalJsonOf({'a': 1, 'b': 2}),
        SyncDao.canonicalJsonOf({'b': 2, 'a': 1}));

    // 端 A：本地 'A 内容'，同刻收到 'B 内容'（规范序大）→ B 胜
    await putLocal('t1', 'A 内容', '2026-10-02T10:00:00.000000Z');
    await db.syncDao.mergeCipherRows(
        [remote('t1', 'B 内容', '2026-10-02T10:00:00.000000Z')]);
    expect((await db.rs.byUuid('items', 't1'))?['name'], 'B 内容',
        reason: '同刻 incoming 规范序大者胜（旧实现本地胜→两端永久发散）');
    expect((await db.trashDao.listConflicts()).length, 1,
        reason: '同刻被覆盖的本地版同样留档可找回');

    // 端 B：本地 'B 内容'，同刻收到 'A 内容'（规范序小）→ 保持 B
    final db2 = AppDb.test(NativeDatabase.memory());
    addTearDown(db2.close);
    await db2.rs.putCipher('items', 't1', '2026-10-02T10:00:00.000000Z',
        '2026-10-02T10:00:00.000000Z',
        payload: jsonEncode({'name': 'B 内容', 'kind': 'physical'}));
    await db2.syncDao.mergeCipherRows(
        [remote('t1', 'A 内容', '2026-10-02T10:00:00.000000Z')]);
    expect((await db2.rs.byUuid('items', 't1'))?['name'], 'B 内容',
        reason: '同一对决另一端收敛到同一版本');
  });

  test('30 天过期清理：过期清走、未过期保留', () async {
    await putLocal('u5', 'a', '2026-09-01T00:00:00.000000Z');
    await db.syncDao
        .mergeCipherRows([remote('u5', 'b', '2026-09-02T00:00:00.000000Z')]);
    // capturedAt 是快照时刻（now）——30 天内；手动把一条改成 40 天前模拟过期
    await db.customStatement(
        "UPDATE conflict_snapshots SET captured_at = '2026-08-20T00:00:00.000000Z'");
    final n = await db.trashDao.purgeExpiredConflicts();
    expect(n, 1, reason: '过期件清走');
    expect((await db.trashDao.listConflicts()).isEmpty, true);
  });

  test('豁免表注册（N1 预留口）：注册后覆盖不快照', () async {
    kNoSnapshotTables.add('forget_items'); // 测试注入，测完移除
    try {
      await db.rs.putCipher('forget_items', 'f1', '2026-10-01T10:00:00.000000Z',
          '2026-10-01T10:00:00.000000Z', payload: jsonEncode({'name': 'x'}));
      final (merged, _) = await db.syncDao.mergeCipherRows([
        {
          'table': 'forget_items',
          'id': 'f1',
          'payload': jsonEncode({'name': 'y'}),
          'updated_at': '2026-10-02T10:00:00.000000Z',
          'deleted': false,
          'group_id': null,
        }
      ]);
      expect(merged, 1);
      expect((await db.trashDao.listConflicts()).isEmpty, true,
          reason: '豁免表连本机留档都不留（到期即焚语义预留）');
    } finally {
      kNoSnapshotTables.remove('forget_items');
    }
  });
}
