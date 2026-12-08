import 'package:abscondix/data/app_db.dart';
import 'helpers.dart';
import 'package:abscondix/data/seed.dart';
import 'package:abscondix/features/import/bill_import.dart';
import 'package:abscondix/features/import/importer.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Importer 集成：解析 → 预览去重标记 → 确认入库 → 重复导入 0 新增（AC-6）。
void main() {
  late AppDb db;
  late BillImporter importer;

  const csv = '''
交易时间,交易分类,交易对方,对方账号,商品说明,收/支,金额,收/付款方式,交易状态,备注,订单号
2026-07-15 12:33:45,餐饮美食,肯德基,kfc@x,肯德基宅急送,支出,35.00,余额宝,交易成功,,A1
2026-07-16 18:20:11,交通出行,滴滴出行,di@x,快车,支出,23.50,花呗,交易成功,,A2
2026-07-16 19:20:11,餐饮美食,肯德基,kfc@x,肯德基宅急送,支出,35.00,余额宝,交易成功,,A3
''';

  setUp(() async {
    setBillCatalog(loadTestBillCatalog());
    db = AppDb.test(NativeDatabase.memory());
    await seedIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    await seedItemsIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    importer = BillImporter(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('首次导入 3 笔；同文件再导 0 新增（AC-6 去重）', () async {
    final book = (await db.ledgerDao.defaultBook())!;

    final parsed1 = parseBillCsv(csv)!;
    final items1 = await importer.preview(parsed1);
    expect(items1.length, 3);
    expect(items1.every((i) => !i.duplicate), isTrue, reason: '首导无重复');
    expect(items1[0].categoryUuid, 'sc2-e-survival-food', reason: '餐饮美食→餐饮');
    expect(items1[1].categoryUuid, 'sc2-e-survival-commute', reason: '交通出行→交通');

    final r1 = await importer.confirm(items1, bookUuid: book.uuid);
    expect(r1.added, 3);
    expect(r1.skippedDuplicate, 0);
    expect((await scanTxns(db)).length, 3);

    // 同文件第二次：预览全部标重复 → 确认 0 新增
    final items2 = await importer.preview(parseBillCsv(csv)!);
    expect(items2.every((i) => i.duplicate), isTrue, reason: '同指纹全部命中');
    final r2 = await importer.confirm(items2, bookUuid: book.uuid);
    expect(r2.added, 0);
    expect(r2.skippedDuplicate, 3);
    expect((await scanTxns(db)).length, 3, reason: '物理行数不增');
  });

  test('CR-A3-007 同批同指纹第二笔：疑似不静默吞（两笔均入库）', () async {
    final book = (await db.ledgerDao.defaultBook())!;
    const sameBatch = '''
交易时间,交易分类,交易对方,对方账号,商品说明,收/支,金额,收/付款方式,交易状态,备注,订单号
2026-07-18 09:00:00,餐饮美食,肯德基,kfc@x,同款套餐,支出,35.00,余额宝,交易成功,,C1
2026-07-18 09:00:00,餐饮美食,肯德基,kfc@x,同款套餐,支出,35.00,余额宝,交易成功,,C2
''';
    final items = await importer.preview(parseBillCsv(sameBatch)!);
    expect(items.length, 2);
    expect(items[1].suspectedDuplicate, isTrue, reason: '同批同时间+金额 → 疑似提示');
    final r = await importer.confirm(items, bookUuid: book.uuid);
    expect(r.added, 2, reason: '两笔真实同额消费各入一笔（旧实现 confirm 内 existing.add 吞第二笔）');
    expect((await scanTxns(db)).length, 2);
  });

  test('不同时间/金额/备注的同名消费不去重', () async {
    final book = (await db.ledgerDao.defaultBook())!;
    const csv2 = '''
交易时间,交易分类,交易对方,对方账号,商品说明,收/支,金额,收/付款方式,交易状态,备注,订单号
2026-07-17 12:33:45,餐饮美食,肯德基,kfc@x,肯德基宅急送,支出,35.00,余额宝,交易成功,,B1
''';
    final items = await importer.preview(parseBillCsv(csv)!);
    await importer.confirm(items, bookUuid: book.uuid);

    final items2 = await importer.preview(parseBillCsv(csv2)!);
    expect(items2.single.duplicate, isFalse, reason: '时间不同 → 新记录');
    final r = await importer.confirm(items2, bookUuid: book.uuid);
    expect(r.added, 1);
  });

  test('映射与行方向 kind 不符时降级为 null（防种子/映射表变更导致 UI 崩）', () async {
    // 微信发红包：支出 + 交易类型含'红包'（defaultCategoryFor 已不映射；
    // 此处验证 preview 的库内 kind 校验兜底：即便映射表给出收入类 uuid 也被降级）
    const wechatRedPacketSend = '''
交易时间,交易类型,交易对方,商品,收/支,金额(元),支付方式,当前状态,交易单号,商户单号,备注
2026-07-05 14:30:02,微信红包,李四,发红包,支出,¥20.00,零钱,支付成功,1000,,
''';
    final items = await importer.preview(parseBillCsv(wechatRedPacketSend)!);
    expect(items.single.categoryUuid, isNull, reason: '发红包不预选收入分类');

    final book = (await db.ledgerDao.defaultBook())!;
    items.single.categoryUuid = 'sc2-e-survival-food'; // 用户手选支出分类
    final r = await importer.confirm(items, bookUuid: book.uuid);
    expect(r.added, 1);
    final saved = (await scanTxns(db)).single;
    expect(saved.kind, 'expense', reason: 'kind 由行方向决定，不受分类选择影响');
  });

  test('疑似重复：时间金额相同备注不同 → 提示但可导入（跨来源同账单场景）', () async {
    final book = (await db.ledgerDao.defaultBook())!;
    final items1 = await importer.preview(parseBillCsv(csv)!);
    await importer.confirm(items1, bookUuid: book.uuid);

    // 同时间同金额、不同备注（如三家的"6月工资"备注各不相同）
    const csv2 = '''
交易时间,交易分类,交易对方,对方账号,商品说明,收/支,金额,收/付款方式,交易状态,备注,订单号
2026-07-15 12:33:45,餐饮美食,肯德基,kfc@x,另一家店的午市套餐,支出,35.00,余额宝,交易成功,,C1
2026-07-15 12:33:45,餐饮美食,肯德基,kfc@x,肯德基宅急送,支出,35.00,余额宝,交易成功,,C2
''';
    final items2 = await importer.preview(parseBillCsv(csv2)!);
    expect(items2[0].suspectedDuplicate, isTrue, reason: '时间金额同、备注不同 → 疑似');
    expect(items2[0].duplicate, isFalse);
    expect(items2[0].importable, isTrue, reason: '疑似不拦截（同日同金额的不同消费客观存在）');
    expect(items2[1].duplicate, isTrue, reason: '完全同指纹 → 严格重复');

    final r = await importer.confirm(items2, bookUuid: book.uuid);
    expect(r.added, 1, reason: '仅疑似行导入，严格重复行跳过');
  });

  test('批内疑似重复：同文件内两笔同时间同金额不同备注', () async {
    const csv3 = '''
交易时间,交易分类,交易对方,对方账号,商品说明,收/支,金额,收/付款方式,交易状态,备注,订单号
2026-07-16 12:00:00,餐饮美食,A店,a@x,午餐A,支出,20.00,现金,交易成功,,D1
2026-07-16 12:00:00,餐饮美食,B店,b@x,午餐B,支出,20.00,现金,交易成功,,D2
''';
    final items = await importer.preview(parseBillCsv(csv3)!);
    expect(items[0].suspectedDuplicate, isFalse, reason: '批内第一笔无前置可比');
    expect(items[1].suspectedDuplicate, isTrue, reason: '与批内前一笔时间金额相同');
    expect(items.every((i) => i.importable), isTrue);
  });

  test('入库字段正确：金额分/kind/备注=商品说明/occurred_at 定长', () async {
    final book = (await db.ledgerDao.defaultBook())!;
    final items = await importer.preview(parseBillCsv(csv)!);
    await importer.confirm(items, bookUuid: book.uuid);

    final rows = await scanTxns(db);
    final first = rows.firstWhere((t) => t.amount == 3500 && t.note == '肯德基宅急送');
    expect(first.kind, 'expense');
    expect(first.categoryUuid, 'sc2-e-survival-food');
    expect(first.bookUuid, book.uuid);
    expect(RegExp(r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}\.\d{6}Z$').hasMatch(first.occurredAt), isTrue);
    expect(first.deleted, false);
  });

  test('软删交易不被重导入复活（CR-A3-001）：去重指纹含已删除行', () async {
    final book = (await db.ledgerDao.defaultBook())!;
    await importer.confirm(await importer.preview(parseBillCsv(csv)!),
        bookUuid: book.uuid);

    // 软删一笔（行保留、deleted=true）
    final target = (await scanTxns(db)).firstWhere((t) => t.amount == 3500);
    await db.ledgerDao.softDeleteTransaction(target.uuid);

    // 同文件再导：已删指纹仍命中 → 预览标重复、确认零新增（不复活）
    final items2 = await importer.preview(parseBillCsv(csv)!);
    expect(items2.where((i) => i.duplicate).length, 3, reason: '含已删行全部命中');
    final r2 = await importer.confirm(items2, bookUuid: book.uuid);
    expect(r2.added, 0, reason: '软删不得导致去重漏判');

    final rows = await db.rs.scan('transactions');
    final still = rows.firstWhere((r) => r['uuid'] == target.uuid);
    expect(still['deleted'], isTrue, reason: '已删行保持删除态（未被复活）');
    expect(rows.where((r) => r['deleted'] != true).length, 2,
        reason: '活行数不变（3 导 −1 删）');
  });
}
