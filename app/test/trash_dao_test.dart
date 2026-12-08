import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/seed.dart';
import 'package:abscondix/data/trash_dao.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

/// 回收站 DAO（2026-09-04 用户需求）：五域软删聚合 + 恢复（只恢复不物理删）。
void main() {
  late AppDb db;
  late TrashDao trash;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
    await seedIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    await seedItemsIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    trash = db.trashDao;
  });

  tearDown(() async {
    await db.close();
  });

  test('五域软删全部进回收站，按删除时间新→旧', () async {
    // 流水：插入后软删
    final book = (await db.ledgerDao.defaultBook())!;
    await db.ledgerDao.insertTransaction(
        bookUuid: book.uuid, categoryUuid: 'sc2-e-survival-food', kind: 'expense',
        amount: 1234, note: '午餐', occurredAt: DateTime(2026, 9, 1));
    final txn = (await scanTxns(db)).firstWhere((t) => t.kind == 'expense');
    await db.ledgerDao.softDeleteTransaction(txn.uuid);
    // 物品：插入后软删
    final itemUuid = await db.itemDao.insertItem(
        kind: 'physical', name: '电钻', categoryUuid: 'seed-icat-p-05');
    await db.itemDao.softDeleteItem(itemUuid);
    // 账户：插入后软删
    final accUuid = await db.accountDao.insertAccount(name: '现金', kind: 'virtual');
    await db.accountDao.softDeleteAccount(accUuid);
    // 分类：停用（软删）
    await db.ledgerDao.disableCategory('sc2-e-survival-food');
    // 物品分类：停用（软删）
    await db.itemDao.disableItemCategory('seed-icat-p-05');

    final entries = await trash.watchTrash().first;
    final domains = entries.map((e) => e.domain).toSet();
    expect(domains, containsAll(['txn', 'item', 'account', 'category', 'item_category']),
        reason: '五域全收录');
    expect(entries.length, 5);

    // 流水行投影：分类名 join、金额、备注
    final t = entries.firstWhere((e) => e.domain == 'txn');
    expect(t.name, isNotEmpty, reason: '分类名 join 出');
    expect(t.amount, 1234);
    expect(t.detail, '午餐');
    expect(t.currency, 'CNY');
    // 物品/账户行：名称与 kind
    expect(entries.firstWhere((e) => e.domain == 'item').name, '电钻');
    expect(entries.firstWhere((e) => e.domain == 'account').name, '现金');

    // 新→旧（updated_at 字典序倒序）
    for (var i = 1; i < entries.length; i++) {
      expect(entries[i - 1].deletedAt.compareTo(entries[i].deletedAt) >= 0, isTrue);
    }
  });

  test('restore 各域：deleted=0 且 updated_at 刷新，从回收站消失', () async {
    final book = (await db.ledgerDao.defaultBook())!;
    await db.ledgerDao.insertTransaction(
        bookUuid: book.uuid, categoryUuid: 'sc2-e-survival-food', kind: 'expense',
        amount: 100, occurredAt: DateTime(2026, 9, 1));
    final txn = (await scanTxns(db)).firstWhere((t) => t.kind == 'expense');
    await db.ledgerDao.softDeleteTransaction(txn.uuid);
    final oldUpdated = txn.updatedAt;

    final itemUuid = await db.itemDao.insertItem(
        kind: 'physical', name: '相机', categoryUuid: 'seed-icat-p-05');
    await db.itemDao.softDeleteItem(itemUuid);
    final accUuid = await db.accountDao.insertAccount(name: '零钱', kind: 'virtual');
    await db.accountDao.softDeleteAccount(accUuid);

    expect((await trash.watchTrash().first).length, 3);

    await trash.restore('txn', txn.uuid);
    await trash.restore('item', itemUuid);
    await trash.restore('account', accUuid);

    expect(await trash.watchTrash().first, isEmpty, reason: '全部恢复后回收站空');

    final t = (await scanTxns(db)).firstWhere((r) => r.uuid == txn.uuid);
    expect(t.deleted, false);
    expect(t.updatedAt.compareTo(oldUpdated) > 0, isTrue, reason: '恢复刷新 updated_at（同步感知）');
    final i = (await scanItems(db)).firstWhere((r) => r.uuid == itemUuid);
    expect(i.deleted, false);
    final a = (await scanAccounts(db)).firstWhere((r) => r.uuid == accUuid);
    expect(a.deleted, false);

    // 恢复后脏行带出（同步能感知恢复；未启用 E2EE 走 v3 明文管道）
    final dirty = await db.syncDao.plainRowsByTable(oldUpdated);
    expect(dirty['transactions']!.map((r) => r['uuid']), contains(txn.uuid));
  });

  test('防御：未知域 restore 抛 ArgumentError', () async {
    expect(() => trash.restore('unknown', 'x'), throwsArgumentError);
  });

  test('恢复不物理删：库里始终一行（软删/恢复只翻转 deleted）', () async {
    final book = (await db.ledgerDao.defaultBook())!;
    await db.ledgerDao.insertTransaction(
        bookUuid: book.uuid, categoryUuid: 'sc2-e-survival-food', kind: 'expense',
        amount: 100, occurredAt: DateTime(2026, 9, 1));
    final txn = (await scanTxns(db)).firstWhere((t) => t.kind == 'expense');
    await db.ledgerDao.softDeleteTransaction(txn.uuid);
    await trash.restore('txn', txn.uuid);
    final all = await scanTxns(db);
    expect(all.where((t) => t.uuid == txn.uuid).length, 1);
    expect(all.firstWhere((t) => t.uuid == txn.uuid).deleted, false);
  });

  test('扩域（CR-B9-001）：日程/保险库/健康四类软删可找回', () async {
    final sched = await db.scheduleDao.insertEntry(title: '交房租', date: '2026-10-01');
    await db.scheduleDao.softDeleteEntry(sched);
    final vault = await db.vaultDao
        .insertEntry(site: 'example.com', username: 'me', password: 'pw');
    await db.vaultDao.softDeleteEntry(vault);
    final visit = await db.healthDao.insertEntry(date: '2026-10-02', org: '医院');
    await db.healthDao.softDeleteEntry(visit);
    final metric = await db.healthDao
        .insertMetric(date: '2026-10-02', type: 'weight', value: '70');
    await db.healthDao.softDeleteMetric(metric);
    final med = await db.healthDao.insertMedication(
        name: '维生素', times: const ['08:00'], startDate: '2026-10-01');
    await db.healthDao.softDeleteMedication(med);
    final exam = await db.healthDao.insertExam(date: '2026-10-03', org: '体检中心');
    await db.healthDao.softDeleteExam(exam);

    final entries = await trash.watchTrash().first;
    final domains = entries.map((e) => e.domain).toSet();
    expect(
        domains,
        containsAll(const [
          'schedule', 'vault', 'health_visit', 'health_metric',
          'health_medication', 'health_exam',
        ]),
        reason: '扩域后六类软删全部可回收（修复前无入口=事实永久删）');
    expect(entries.firstWhere((e) => e.domain == 'schedule').name, '交房租');
    expect(entries.firstWhere((e) => e.domain == 'vault').name, 'example.com');
    expect(entries.firstWhere((e) => e.domain == 'health_metric').detail, '70');

    // 找回：恢复后从回收站消失、行实体还在且未删
    await trash.restore('schedule', sched);
    final after = await trash.watchTrash().first;
    expect(after.where((e) => e.domain == 'schedule'), isEmpty);
    final row = await db.rs.byUuid('schedules', sched);
    expect(row, isNotNull);
    expect(row!['deleted'], false);
  });

  test('CR-A2-007 惰性清理：过期件首调清走；24h 节流期内不重复执行', () async {
    Future<void> snap(String uuid, Duration age) async {
      final at = DateTime.now().toUtc().subtract(age).toIso8601String();
      await db.into(db.conflictSnapshots).insert(
          ConflictSnapshotsCompanion.insert(
              table: 'items',
              uuid: uuid,
              loserUpdatedAt: at,
              winnerUpdatedAt: at,
              capturedAt: at,
              createdAt: at,
              ownerId: 'me',
              deleted: false,
              payload: '{}'));
    }

    await snap('old1', const Duration(days: 40));
    await snap('old2', const Duration(days: 40));
    await snap('fresh1', const Duration(days: 1));
    expect(await trash.maybePurgeExpiredConflicts(), 2, reason: '40 天件清理');
    expect((await trash.listConflicts()).length, 1, reason: '1 天件保留');

    // 节流：24h 内再调不执行（新过期件留到下一窗口）
    await snap('old3', const Duration(days: 40));
    expect(await trash.maybePurgeExpiredConflicts(), 0, reason: '节流期内不清理');
    expect((await trash.listConflicts()).length, 2);
  });
}
