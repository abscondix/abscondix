import 'dart:convert';

import 'package:abscondix/core/csv.dart' show csvField;
import 'package:abscondix/core/export/exporter.dart';
import 'package:abscondix/core/export/outlet.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/seed.dart';
import 'package:abscondix/features/import/bill_import.dart';
import 'package:abscondix/features/import/importer.dart';
import 'package:abscondix/features/import/json_restore.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

/// P2.5 包1 AC 测试：JSON/CSV roundtrip、LWW 仲裁、审计日志、零网络结构。
void main() {
  late AppDb db;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
    await seedIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    await seedItemsIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    setBillCatalog(loadTestBillCatalog());
  });

  tearDown(() async {
    await db.close();
  });

  /// 造一套全形态数据：收支/转账/期初/软删流水 + 账户 + 物品/事件/分类
  Future<AppDb> seedFull(AppDb db) async {
    final ledger = db.ledgerDao;
    final book = await ledger.defaultBook();
    final cats = await scanCategories(db);
    final expenseCat = cats.firstWhere((c) => c.kind == 'expense');
    final incomeCat = cats.firstWhere((c) => c.kind == 'income');

    final a = await db.accountDao
        .insertAccount(name: 'A卡', kind: 'savings', initialBalanceCents: 100000);
    final b = await db.accountDao.insertAccount(name: 'B户', kind: 'virtual');

    await ledger.insertTransaction(
        bookUuid: book!.uuid,
        categoryUuid: expenseCat.uuid,
        kind: 'expense',
        amount: 3000,
        note: '午饭',
        occurredAt: DateTime(2026, 9, 1, 12, 0, 0),
        accountUuid: a);
    await ledger.insertTransaction(
        bookUuid: book.uuid,
        categoryUuid: incomeCat.uuid,
        kind: 'income',
        amount: 700000,
        note: '工资',
        occurredAt: DateTime(2026, 9, 5, 9, 0, 0),
        accountUuid: b);
    await db.accountDao.transferBetweenAccounts(
        fromAccountUuid: a,
        toAccountUuid: b,
        fromAmountCents: 50000,
        occurredAt: DateTime(2026, 9, 6, 8, 30, 0));
    // 软删一笔（回收站哲学：软删是数据，导出须保真）
    final all = await scanTxns(db);
    await ledger.softDeleteTransaction(
        all.firstWhere((t) => t.kind == 'expense').uuid);

    final itemCats = await scanItemCategories(db);
    final item = await db.itemDao.insertItem(
        kind: 'physical',
        name: '测试物品',
        categoryUuid: itemCats.first.uuid,
        note: '备注');
    await db.itemDao.insertItemEvent(
        itemUuid: item,
        eventType: 'note',
        eventDate: '2026-09-01',
        note: '事件备注');
    return db;
  }

  test('JSON roundtrip：全量导出→空库恢复，行数与抽样字段一致（含软删行）', () async {
    await seedFull(db);
    final outlet = FileExportOutlet(db, auditDao: ExportAuditLogDao(db));
    final payload = await outlet.deliver(OutletRequest(
      domains: {ExportDomain.ledger, ExportDomain.items, ExportDomain.accounts},
      format: ExportFormat.json,
    ));

    // 导出结构
    final data = jsonDecode(utf8.decode(payload.bytes)) as Map<String, dynamic>;
    expect(data['app'], 'abscondix');
    expect(data['exportVersion'], kExportVersion);
    expect(data['schemaVersion'], db.schemaVersion);

    // 恢复到全新空库
    final db2 = AppDb.test(NativeDatabase.memory());
    await seedIfEmpty(db2, lang: 'zh', catalog: loadTestSeedCatalog());
    final result = await JsonRestore(db2).restore(data);
    // 空库已播种（1 账本 + 分类树种子），业务数据应全部插入
    final txns2 = await scanTxns(db2);
    final txns1 = await scanTxns(db);
    expect(txns2.length, txns1.length, reason: '流水行数一致');
    final accounts2 = await scanAccounts(db2);
    expect(accounts2.length, 2);
    final items2 = await scanItems(db2);
    expect(items2.length, 1);
    final events2 = await scanItemEvents(db2);
    expect(events2.length, 1);

    // 抽样字段：软删行保真、转账三列保真、金额保真
    final softDeleted = txns2.where((t) => t.deleted).toList();
    expect(softDeleted.length, 1);
    expect(softDeleted.single.kind, 'expense');
    final transfer = txns2.firstWhere((t) => t.kind == 'transfer_out');
    expect(transfer.transferToAccountUuid, isNotNull);
    expect(transfer.transferToAmount, 50000);
    final income = txns2.firstWhere((t) => t.kind == 'income');
    expect(income.amount, 700000);
    expect(income.note, '工资');

    // 同一份再导一次：全部 skip（幂等，不重复插入）
    final again = await JsonRestore(db2).restore(data);
    expect(again.inserted, 0);
    final txns3 = await scanTxns(db2);
    expect(txns3.length, txns1.length);
    expect(result.inserted, greaterThan(0));
    await db2.close();
  });

  test('JSON 恢复 LWW：updated_at 新者胜，旧者不覆盖', () async {
    await seedFull(db);
    final payload = await AppExporter(db)
        .buildJson(domains: {ExportDomain.ledger}, rangeFrom: null, rangeTo: null);
    final data = jsonDecode(utf8.decode(payload.bytes)) as Map<String, dynamic>;

    final db2 = AppDb.test(NativeDatabase.memory());
    await seedIfEmpty(db2, lang: 'zh', catalog: loadTestSeedCatalog());
    await JsonRestore(db2).restore(data); // 先同步一份

    // 本地改一笔（updated_at 更新）：恢复不覆盖本地新值
    final local = await scanTxns(db2);
    final victim = local.firstWhere((t) => t.kind == 'income');
    await db2.rs.put('transactions', {
      ...victim.toWire(),
      'note': '本地改过',
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });

    final r2 = await JsonRestore(db2).restore(data);
    expect(r2.updated, 0, reason: '导出数据不比本地新，无更新');
    final after = (await scanTxns(db2)).firstWhere((t) => t.uuid == victim.uuid);
    expect(after.note, '本地改过');
    await db2.close();
  });

  test('CSV roundtrip：识别为Abscondix来源，收支行完整回读，转账/调整行跳过', () async {
    await seedFull(db);
    final outlet = FileExportOutlet(db, auditDao: ExportAuditLogDao(db));
    final payload = await outlet
        .deliver(OutletRequest(domains: {ExportDomain.ledger}, format: ExportFormat.csv));
    final csv = utf8.decode(payload.bytes, allowMalformed: false);

    // 自家导入器识别（abscondix 放检测链末位，靠"数据来源"列甄别）
    final parsed = parseBillCsv(csv);
    expect(parsed, isNotNull);
    expect(parsed!.source, BillSource.abscondix);
    final importable = parsed.rows.where((r) => r.importable).toList();
    expect(importable.length, 1,
        reason: '收入一行可导入；软删支出不入 CSV（CR-A3-001）；转账/调整行为跳过行');

    // 回读：空库播种后导入，金额/分类/备注一致
    final db2 = AppDb.test(NativeDatabase.memory());
    await seedIfEmpty(db2, lang: 'zh', catalog: loadTestSeedCatalog());
    final book2 = await db2.ledgerDao.defaultBook();
    final importer = BillImporter(db2);
    final preview = await importer.preview(parsed);
    final chosen = preview.where((i) => i.importable).toList();
    expect(chosen.length, 1);
    expect(chosen.every((i) => i.categoryUuid != null), true,
        reason: 'Abscondix导出分类名按名称+方向自动映射，无需人工指定');
    final result = await importer.confirm(chosen, bookUuid: book2!.uuid);
    expect(result.added, 1);

    final txns2 = await scanTxns(db2);
    expect(txns2.where((t) => t.kind == 'expense'), isEmpty,
        reason: '软删行不随 CSV 回读复活（CR-A3-001）');
    final inc = txns2.firstWhere((t) => t.kind == 'income');
    expect(inc.amount, 700000);

    // 时间保真（秒级整点 → 本地往返一致）
    expect(DateTime.parse(inc.occurredAt).toLocal(),
        DateTime(2026, 9, 5, 9, 0, 0));
    await db2.close();
  });

  test('CSV 转义：备注含逗号/引号/换行的字段 RFC4180 往返', () {
    const fields = ['普通', '含,逗号', '含"引号', '含\n换行'];
    final line = fields.map(csvField).join(',');
    expect(line, '普通,"含,逗号","含""引号","含\n换行"');
  });

  test('审计日志：deliver 写入 outlet/域/格式/条数/去向，可清除', () async {
    await seedFull(db);
    final audit = ExportAuditLogDao(db);
    final outlet = FileExportOutlet(db, auditDao: audit);
    final payload = await outlet.deliver(OutletRequest(
      domains: {ExportDomain.ledger, ExportDomain.accounts},
      format: ExportFormat.json,
      destination: 'file:test.json',
    ));
    final logs = await audit.watchLogs().first;
    expect(logs.length, 1);
    final l = logs.single;
    expect(l.outletId, 'file_export');
    expect(l.domains, contains('ledger'));
    expect(l.format, 'json');
    expect(l.destination, 'file:test.json');
    expect(l.itemCount, payload.itemCount);
    expect(l.itemCount, greaterThan(0));

    await audit.clearAll();
    expect((await audit.watchLogs().first), isEmpty);
  });

  test('范围过滤：时间范围仅截取范围内流水（occurredAt 口径）', () async {
    await seedFull(db);
    // 只设下界（不设上界）：避免对"今天"的依赖（期初流水 occurredAt=now）
    final payload = await AppExporter(db)
        .buildJson(domains: {ExportDomain.ledger}, rangeFrom: DateTime(2026, 9, 5));
    final data = jsonDecode(utf8.decode(payload.bytes)) as Map<String, dynamic>;
    final txns = (data['transactions'] as List).cast<Map<String, dynamic>>();
    expect(txns.length, 3,
        reason: '9/5 收入 + 9/6 转账 + 期初调整（now≥9/5 恒真）；9/1 支出（含软删）被范围过滤');
    for (final t in txns) {
      expect(t['occurredAt'], isNot(contains('2026-09-01')));
    }
  });

  test('Abscondix CSV 不会误判别家来源（检测链顺序）', () {
    final alipayCsv = '交易时间,收/支,金额,交易状态,商品说明\n'
        '2026-09-01 12:00:00,支出,30.00,交易成功,午饭\n';
    final parsed = parseBillCsv(alipayCsv);
    expect(parsed!.source, BillSource.alipay, reason: '支付宝文件仍识别为支付宝');
  });

  test('CSV 排除软删流水、JSON 保真含软删（CR-A3-001）', () async {
    await seedFull(db); // 内含一笔软删的“午饭”流水
    final csv = utf8.decode((await AppExporter(db).buildCsv()).bytes);
    expect(csv.contains('工资'), isTrue, reason: '活行照常导出');
    expect(csv.contains('午饭'), isFalse,
        reason: '软删行不入 CSV——否则自家导入器回读会把它当新交易复活');

    final data = jsonDecode(utf8.decode((await AppExporter(db)
            .buildJson(domains: {ExportDomain.ledger}))
        .bytes)) as Map<String, dynamic>;
    final txns = (data['transactions'] as List).cast<Map<String, dynamic>>();
    expect(txns.any((t) => t['note'] == '午饭' && t['deleted'] == true), isTrue,
        reason: '全量保真备份仍含软删行（JSON 恢复保真语义不变）');
  });
}
