import 'dart:convert';

import 'package:abscondix/core/export/exporter.dart';
import 'package:abscondix/core/export/outlet.dart';
import 'package:abscondix/core/export/xlsx_exporter.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/seed.dart';
import 'package:abscondix/features/import/bill_import.dart';
import 'package:abscondix/features/import/importer.dart';
import 'package:abscondix/features/import/json_restore.dart';
import 'package:abscondix/features/import/xlsx_importer.dart';
import 'package:excel/excel.dart' as x;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

/// 反馈批1（2026-09-06）：xlsx 多 sheet roundtrip、json 域过滤、审计单条删、
/// 时分秒精确范围。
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

  Future<void> seedAll(AppDb db) async {
    final ledger = db.ledgerDao;
    final book = await ledger.defaultBook();
    final cats = await scanCategories(db);
    final expenseCat = cats.firstWhere((c) => c.kind == 'expense');
    final incomeCat = cats.firstWhere((c) => c.kind == 'income');
    final acc = await db.accountDao
        .insertAccount(name: '验证卡', kind: 'savings', initialBalanceCents: 50000);
    await ledger.insertTransaction(
        bookUuid: book!.uuid,
        categoryUuid: expenseCat.uuid,
        kind: 'expense',
        amount: 4500,
        note: 'xlsx备注,含逗号',
        occurredAt: DateTime(2026, 9, 6, 12, 30, 45),
        accountUuid: acc);
    await ledger.insertTransaction(
        bookUuid: book.uuid,
        categoryUuid: incomeCat.uuid,
        kind: 'income',
        amount: 123400,
        note: null,
        occurredAt: DateTime(2026, 9, 6, 9, 5, 0));
    final itemCats = await scanItemCategories(db);
    final item = await db.itemDao.insertItem(
        kind: 'physical',
        name: 'xlsx物品',
        categoryUuid: itemCats.first.uuid,
        priceCents: 899900,
        note: '物品备注');
    await db.itemDao.insertItemEvent(
        itemUuid: item, eventType: 'note', eventDate: '2026-09-01', note: '事件');
  }

  test('xlsx 全量 roundtrip：导出→新库导入（流水预览确认 + 其余 sheet 合并）', () async {
    await seedAll(db);
    final exporter = AppExporter(db);
    final payload = await AppXlsxExporter(exporter).buildXlsx();
    expect(payload.filename, endsWith('.xlsx'));
    expect(payload.bytes.length, greaterThan(1000));

    // 新库导入
    final db2 = AppDb.test(NativeDatabase.memory());
    await seedIfEmpty(db2, lang: 'zh', catalog: loadTestSeedCatalog());
    await seedItemsIfEmpty(db2, lang: 'zh', catalog: loadTestSeedCatalog());
    final importer = XlsxImporter(db2);
    final excel = importer.decode(payload.bytes);

    // 非流水 sheet：LWW 合并（账户域+物品域；记账域的账本/分类随选记账时合并——
    // 此处流水走预览管线，账本/分类手动调 mergeDomains({ledger}) 合并）
    final merged = await importer.mergeDomains(excel,
        {ExportDomain.accounts, ExportDomain.items, ExportDomain.ledger});
    expect(merged.merged, greaterThan(0), reason: '账户+物品+物品分类+物品事件+账本/分类有写入');

    // 账户到库
    final accounts2 = await scanAccounts(db2);
    expect(accounts2.any((a) => a.name == '验证卡'), true);

    // 物品到库（价格分往返：8999.00 → 899900）
    final items2 = await scanItems(db2);
    final item2 = items2.firstWhere((i) => i.name == 'xlsx物品');
    expect(item2.priceCents, 899900);
    expect(item2.note, '物品备注');

    // 物品事件到库
    final events2 = await scanItemEvents(db2);
    expect(events2.any((e) => e.note == '事件'), true);

    // 流水 sheet：CSV 文本 → parseBillCsv → 预览 → 确认
    final csvText = importer.ledgerSheetAsCsv(excel);
    final parsed = parseBillCsv(csvText);
    expect(parsed, isNotNull);
    expect(parsed!.source, BillSource.abscondix);
    final billImporter = BillImporter(db2);
    final preview = await billImporter.preview(parsed);
    final chosen = preview.where((i) => i.importable).toList();
    expect(chosen.length, 2, reason: '支出+收入两行可导入');
    expect(chosen.every((i) => i.categoryUuid != null), true,
        reason: 'Abscondix分类名自动映射（备注含逗号行不炸）');
    final book2 = await db2.ledgerDao.defaultBook();
    final result = await billImporter.confirm(chosen, bookUuid: book2!.uuid);
    expect(result.added, 2);

    final txns2 = await scanTxns(db2);
    final expense = txns2.firstWhere((t) => t.amount == 4500);
    expect(expense.note, 'xlsx备注,含逗号', reason: 'CSV 转义往返');
    final income = txns2.firstWhere((t) => t.amount == 123400);
    expect(DateTime.parse(income.occurredAt).toLocal(), DateTime(2026, 9, 6, 9, 5, 0));

    // 幂等：同一 xlsx 再合并一次 → 全部保留旧值（不重复）
    final again = await importer.mergeDomains(excel,
        {ExportDomain.accounts, ExportDomain.items, ExportDomain.ledger});
    expect(again.merged, 0);
    final accounts3 = await scanAccounts(db2);
    expect(accounts3.where((a) => a.name == '验证卡').length, 1);
    await db2.close();
  });

  test('CR-B9-002 xlsx 域选择生效：只选账户 → 仅账户 sheet（不再夹带流水/物品）', () async {
    await seedAll(db);
    final exporter = AppExporter(db);
    final payload = await AppXlsxExporter(exporter)
        .buildXlsx(domains: {ExportDomain.accounts});
    // 域裁剪后不再满足导入器的「记账 sheet 必备」格式——用 excel 包直读 sheet 名
    final excel = x.Excel.decodeBytes(payload.bytes);
    expect(excel.tables.keys.toSet(), {'账户'},
        reason: '仅账户域：记账/物品等 sheet 不得出现（旧实现无条件三域导出）');
    expect(payload.counts.containsKey(ExportDomain.accounts), isTrue);
    expect(payload.counts.containsKey(ExportDomain.ledger), isFalse);
    expect(payload.counts.containsKey(ExportDomain.items), isFalse);

    // 显式空集=兼容旧调用（全集）
    final full = await AppXlsxExporter(exporter).buildXlsx(domains: {});
    expect(x.Excel.decodeBytes(full.bytes).tables.keys.toSet(),
        containsAll({'记账', '账户', '物品'}),
        reason: 'xlsx sheet 名=数据契约（导入按名匹配，旧备份兼容）——UI 域名展示不落 sheet 名');
  });

  test('json 域过滤：只恢复所选域', () async {
    await seedAll(db);
    final data = jsonDecode(utf8.decode(
        (await AppExporter(db).buildJson(domains: {
      ExportDomain.ledger,
      ExportDomain.items,
      ExportDomain.accounts
    })).bytes)) as Map<String, dynamic>;

    final db2 = AppDb.test(NativeDatabase.memory());
    await seedIfEmpty(db2, lang: 'zh', catalog: loadTestSeedCatalog());
    await seedItemsIfEmpty(db2, lang: 'zh', catalog: loadTestSeedCatalog());

    // 只恢复账户域：无流水/无物品
    final r = await JsonRestore(db2)
        .restore(data, domains: {ExportDomain.accounts});
    expect((await scanAccounts(db2)).length, 1);
    expect(await scanItems(db2), isEmpty,
        reason: '物品域未选不导入（种子物品除外？——种子在 items 表：验证"xlsx物品"不在');
    expect((await scanItems(db2)).any((i) => i.name == 'xlsx物品'), false);
    final txns2 = await scanTxns(db2);
    expect(txns2.any((t) => t.amount == 4500), false, reason: '记账域未选不导入流水');
    expect(r.inserted, 1, reason: '只插入账户 1 行');
    await db2.close();
  });

  test('审计单条删除：只删目标记录', () async {
    await seedAll(db);
    final audit = ExportAuditLogDao(db);
    final outlet = FileExportOutlet(db, auditDao: audit);
    await outlet.deliver(OutletRequest(
        domains: {ExportDomain.ledger}, format: ExportFormat.csv));
    await outlet.deliver(OutletRequest(
        domains: {ExportDomain.accounts}, format: ExportFormat.json));
    final logs = await audit.watchLogs().first;
    expect(logs.length, 2);

    // 同秒时间戳顺序不稳定：按 format 定位目标（勿依赖排序）
    final jsonLog = logs.firstWhere((l) => l.format == 'json');
    await audit.deleteById(jsonLog.uuid);
    final after = await audit.watchLogs().first;
    expect(after.length, 1);
    expect(after.single.format, 'csv');
  });

  test('时分秒精确范围：本地时刻边界（含秒级过滤与时区换算）', () async {
    await seedAll(db);
    // 本地 2026-09-06 10:00:00 — 12:00:00：命中 12:30:45? 否（>12:00）→ 只命中无（收入 9:05 也出界）
    final exporter = AppExporter(db);
    final p1 = await exporter.buildJson(
        domains: {ExportDomain.ledger},
        rangeFrom: DateTime(2026, 9, 6, 10, 0, 0),
        rangeTo: DateTime(2026, 9, 6, 12, 0, 0));
    final d1 =
        (jsonDecode(utf8.decode(p1.bytes)) as Map)['transactions'] as List;
    expect(d1, isEmpty, reason: '两笔都在窗口外（9:05 与 12:30:45）');

    // 放宽到 12:31:00 → 恰好纳入 12:30:45
    final p2 = await exporter.buildJson(
        domains: {ExportDomain.ledger},
        rangeFrom: DateTime(2026, 9, 6, 10, 0, 0),
        rangeTo: DateTime(2026, 9, 6, 12, 31, 0));
    final d2 =
        (jsonDecode(utf8.decode(p2.bytes)) as Map)['transactions'] as List;
    expect(d2.length, 1, reason: '秒级上界精确纳行（12:30:45 ≤ 12:31:00）');
  });
}
