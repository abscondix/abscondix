import 'package:abscondix/data/account_dao.dart';
import 'helpers.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/seed.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// 账户域 DAO（spec-currency-accounts.md 切片1）：CRUD/余额推导/期初调整/统计排除。
void main() {
  late AppDb db;
  late AccountDao dao;
  late LedgerDao ledgerDao;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
    await seedIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    dao = db.accountDao;
    ledgerDao = db.ledgerDao;
  });

  tearDown(() async {
    await db.close();
  });

  test('CRUD：插入/更新/软删/列表序', () async {
    final u1 = await dao.insertAccount(name: '招行储蓄', kind: 'savings', currency: 'CNY');
    await dao.insertAccount(name: '美元 Visa', kind: 'credit', currency: 'USD', institution: 'Visa');
    var list = await dao.watchAccounts().first;
    expect(list.length, 2);
    expect(list.map((a) => a.currency), containsAll(['CNY', 'USD']));

    await dao.updateAccount(u1, name: '招行卡');
    expect((await dao.accountByUuid(u1))!.name, '招行卡');

    await dao.softDeleteAccount(u1);
    list = await dao.watchAccounts().first;
    expect(list.length, 1);
    expect(list.first.name, '美元 Visa');
  });

  test('参数防御：空名/未知 kind/未知币种', () async {
    expect(() => dao.insertAccount(name: ' ', kind: 'savings'),
        throwsArgumentError);
    expect(() => dao.insertAccount(name: 'x', kind: 'bank'),
        throwsArgumentError);
    expect(() => dao.insertAccount(name: 'x', kind: 'savings', currency: 'XYZ'),
        throwsArgumentError);
    // CR-A3-012：update 与 insert 同口径校验币种（非法串可污染汇率请求路径）
    expect(() => dao.updateAccount('any', currency: 'XYZ'),
        throwsArgumentError);
    expect(() => dao.updateAccount('any', currency: 'usd;drop'),
        throwsArgumentError);
  });

  test('余额推导：期初+收支±；adjust 不进月度统计', () async {
    final book = await ledgerDao.defaultBook();
    final u = await dao.insertAccount(
        name: '现金', kind: 'virtual', initialBalanceCents: 500000);
    // 月度统计基线（未含期初）
    final before = await ledgerDao.monthTotals('2026-09');

    await ledgerDao.insertTransaction(
        bookUuid: book!.uuid,
        categoryUuid: 'sc2-e-survival-food',
        kind: 'income',
        amount: 10000,
        occurredAt: DateTime(2026, 9, 10),
        accountUuid: u);
    await ledgerDao.insertTransaction(
        bookUuid: book.uuid,
        categoryUuid: 'sc2-e-survival-food',
        kind: 'expense',
        amount: 3000,
        occurredAt: DateTime(2026, 9, 11),
        accountUuid: u);

    final balance = await dao.watchBalance(u).first;
    expect(balance, 500000 + 10000 - 3000, reason: '期初 5000 + 收 100 - 支 30');

    final after = await ledgerDao.monthTotals('2026-09');
    expect(after['income']! - before['income']!, 10000, reason: 'income 进统计');
    expect(after['expense']! - before['expense']!, 3000, reason: 'expense 进统计');
    // 「期初 5000 不进收支统计」由上面的 delta==10000 已覆盖（若混入则 delta=510000）
    // ——旧行 `isNot(contains(500000))` 对 int 恒真（CR-C1-004），已删除
  });

  test('monthTotals 只含 expense/income（CR-A3-009）：adjust/transfer 不外泄键', () async {
    final book = await ledgerDao.defaultBook();
    final a = await dao.insertAccount(name: '统计', kind: 'virtual');
    const t = '2026-09-15T10:00:00.000000Z';
    for (final (uuid, kind, amount) in [
      ('mt-adj', 'adjust_in', 500),
      ('mt-tra', 'transfer_out', 900),
    ]) {
      await db.rs.put('transactions', {
        'uuid': uuid, 'owner_id': 'me', 'created_at': t, 'updated_at': t,
        'deleted': false, 'book_uuid': book!.uuid,
        'category_uuid': 'sc2-e-survival-food', 'kind': kind, 'amount': amount,
        'currency': 'CNY', 'occurred_at': t, 'account_uuid': a,
      });
    }
    final totals = await ledgerDao.monthTotals('2026-09');
    expect(totals.keys.toSet(), {'expense', 'income'},
        reason: 'CR-A3-009：额外 kind 不得进入统计 map');
    expect(totals['expense'], 0);
    expect(totals['income'], 0);
  });

  test('CR-B8-004 watchBalances：一次聚合同 watchBalance 逐账户（含转账两侧）', () async {
    final book = await ledgerDao.defaultBook();
    final a = await dao.insertAccount(
        name: 'A', kind: 'virtual', initialBalanceCents: 100000);
    final b = await dao.insertAccount(
        name: 'B', kind: 'virtual', initialBalanceCents: 200000);
    await ledgerDao.insertTransaction(
        bookUuid: book!.uuid, categoryUuid: 'sc2-e-survival-food', kind: 'expense',
        amount: 30000, occurredAt: DateTime(2026, 9, 10), accountUuid: a);
    await dao.transferBetweenAccounts(
        fromAccountUuid: a, toAccountUuid: b, fromAmountCents: 50000);

    final map = await dao.watchBalances().first;
    expect(map[a], await dao.watchBalance(a).first, reason: 'A 聚合=逐户口径');
    expect(map[b], await dao.watchBalance(b).first, reason: 'B 聚合=逐户口径');
    expect(map[a], 100000 - 30000 - 50000);
    expect(map[b], 200000 + 50000);
  });

  test('余额调整（会计追加语义）：按差值追加明细，历史流水不重算', () async {
    final book = await ledgerDao.defaultBook();
    final u = await dao.insertAccount(
        name: '现金', kind: 'virtual', initialBalanceCents: 1000000);
    // 消费几笔后余额 9000
    await ledgerDao.insertTransaction(
        bookUuid: book!.uuid, categoryUuid: 'sc2-e-survival-food', kind: 'expense',
        amount: 100000, occurredAt: DateTime(2026, 9, 10), accountUuid: u, currency: 'CNY');

    // 调整为 12000：差值 +3000 记一笔调整，原期初 10000 不动
    final delta = await dao.adjustBalanceTo(u, 1200000);
    expect(delta, 300000, reason: '12000-9000=+3000');
    expect(await dao.watchBalance(u).first, 1200000);

    // 明细：期初行仍 10000，消费行仍在，新调整行 +3000（无隐藏无重写）
    final all = await scanTxns(db);
    final initials = all.where((t) => t.note == AccountDao.kInitialNote);
    expect(initials.length, 1, reason: '期初只写一次，不重写');
    expect(initials.first.amount, 1000000);
    expect(all.where((t) => t.kind == 'adjust_in' && t.note != AccountDao.kInitialNote)
        .fold<int>(0, (s, t) => s + t.amount), 300000);

    // 目标=当前：差值 0 不记
    expect(await dao.adjustBalanceTo(u, 1200000), 0);

    // 负调整（目标 11000）：-1000
    expect(await dao.adjustBalanceTo(u, 1100000), -100000);
    expect(await dao.watchBalance(u).first, 1100000);
  });

  test('删除账户：流水全保留（会计原则），仅账户软删', () async {
    final book = await ledgerDao.defaultBook();
    final u = await dao.insertAccount(
        name: '零钱', kind: 'virtual', initialBalanceCents: 8800);
    await ledgerDao.insertTransaction(
        bookUuid: book!.uuid,
        categoryUuid: 'sc2-e-survival-food',
        kind: 'expense',
        amount: 500,
        occurredAt: DateTime(2026, 9, 12),
        accountUuid: u);
    await dao.softDeleteAccount(u);
    expect(await dao.watchAccounts().first, isEmpty);
    final all = await scanTxns(db);
    expect(all.where((t) => t.accountUuid == u).length, 2,
        reason: '期初+消费流水保留在明细');
  });

  test('转账（同币种）：单条流水 rate=1:1，两侧余额联动，不进收支统计', () async {
    // 转账不依赖账本（bookUuid 自动挂最早账本）
    final from = await dao.insertAccount(
        name: '招行', kind: 'savings', initialBalanceCents: 100000);
    final to = await dao.insertAccount(name: '零钱', kind: 'virtual');
    final before = await ledgerDao.monthTotals('2026-09');
    // 一笔消费也挂 from 账户（对账公式覆盖收支分支）
    final book = await ledgerDao.defaultBook();
    await ledgerDao.insertTransaction(
        bookUuid: book!.uuid, categoryUuid: 'sc2-e-survival-food', kind: 'expense',
        amount: 500, occurredAt: DateTime(2026, 9, 5),
        accountUuid: from, currency: 'CNY');

    await dao.transferBetweenAccounts(
        fromAccountUuid: from, toAccountUuid: to, fromAmountCents: 30000);
    // 一笔收入挂 to 账户（全 kind 覆盖 + 对账公式收入分支）
    await ledgerDao.insertTransaction(
        bookUuid: book.uuid, categoryUuid: 'sc2-i-labor-salary', kind: 'income',
        amount: 2000, occurredAt: DateTime(2026, 9, 6),
        accountUuid: to, currency: 'CNY');

    expect(await dao.watchBalance(from).first, 69500);
    expect(await dao.watchBalance(to).first, 32000);
    final after = await ledgerDao.monthTotals('2026-09');
    expect(after['income']! - before['income']!, 2000, reason: '只有收入进统计，转账不计');
    expect(after['expense']! - before['expense']!, 500, reason: '只有消费进支出，转账不计');
    // 单条流水：一次转账=一行（2026-09-02 项目决策）
    final txns = await scanTxns(db);
    expect(txns.where((t) => t.kind == 'transfer_out').length, 1);
    final t = txns.firstWhere((t) => t.kind == 'transfer_out');
    expect(t.transferToAccountUuid, to);
    expect(t.transferToAmount, 30000);
    expect(t.transferRateX10000, 10000);
    // 会计级对账（2026-09-03 项目决策）：明细全量可见，无隐藏流水
    final visible = await ledgerDao.watchTransactions().first;
    expect(visible.map((x) => x.kind),
        containsAll(['expense', 'income', 'adjust_in', 'transfer_out']),
        reason: '收支/期初/转账全部可见');
    // 账户余额 = 可见流水中该账户相关行之和（一分不差）
    final sum = visible
        .where((x) => x.accountUuid == from || x.transferToAccountUuid == from)
        .fold<int>(0, (acc, x) {
      if (x.accountUuid == from) {
        return acc + (x.kind == 'expense' || x.kind == 'adjust_out' || x.kind == 'transfer_out'
            ? -x.amount : x.amount);
      }
      return acc + (x.transferToAmount ?? 0);
    });
    expect(sum, await dao.watchBalance(from).first, reason: '对账：余额=流水和');
  });

  test('换汇（跨币种）：单条流水+汇率快照，默认按最近汇率推算，防御校验', () async {
    final cny = await dao.insertAccount(
        name: '人民币卡', kind: 'savings', initialBalanceCents: 70000);
    final usd = await dao.insertAccount(
        name: '美元户', kind: 'savings', currency: 'USD');

    await dao.transferBetweenAccounts(
        fromAccountUuid: cny, toAccountUuid: usd,
        fromAmountCents: 70000, toAmountCents: 10000);

    expect(await dao.watchBalance(cny).first, 0);
    expect(await dao.watchBalance(usd).first, 10000);
    final t = (await scanTxns(db))
        .firstWhere((x) => x.kind == 'transfer_out');
    expect(t.transferRateX10000, (10000 * 10000) ~/ 70000,
        reason: '1 CNY≈0.1429 USD');

    // 默认汇率：不传 toAmount/rate 时按最近一次快照推算
    await dao.transferBetweenAccounts(
        fromAccountUuid: cny, toAccountUuid: usd, fromAmountCents: 7000);
    final t2 = (await scanTxns(db))
        .where((x) => x.kind == 'transfer_out')
        .toList()[1];
    expect(t2.transferToAmount, 7000 * t.transferRateX10000! ~/ 10000,
        reason: '按最近快照推算（万分精度截断误差±1分）');

    // 防御：同账户 / 非正金额
    expect(
        () => dao.transferBetweenAccounts(
            fromAccountUuid: cny, toAccountUuid: cny, fromAmountCents: 100),
        throwsArgumentError);
    expect(
        () => dao.transferBetweenAccounts(
            fromAccountUuid: cny, toAccountUuid: usd,
            fromAmountCents: 0),
        throwsArgumentError);
  });

  test('分币种月统计（切片4）：币种不混合相加；时点余额精确到同秒', () async {
    final book = await ledgerDao.defaultBook();
    final cny = await dao.insertAccount(name: '卡', kind: 'savings', initialBalanceCents: 100000);
    final usd = await dao.insertAccount(name: '美元户', kind: 'savings', currency: 'USD');

    // CNY 支出 100、USD 支出 5
    await ledgerDao.insertTransaction(
        bookUuid: book!.uuid, categoryUuid: 'sc2-e-survival-food', kind: 'expense',
        amount: 10000, occurredAt: DateTime(2026, 9, 10), accountUuid: cny, currency: 'CNY');
    await ledgerDao.insertTransaction(
        bookUuid: book.uuid, categoryUuid: 'sc2-e-survival-food', kind: 'expense',
        amount: 500, occurredAt: DateTime(2026, 9, 11), accountUuid: usd, currency: 'USD');
    await ledgerDao.insertTransaction(
        bookUuid: book.uuid, categoryUuid: 'sc2-i-labor-salary', kind: 'income',
        amount: 300, occurredAt: DateTime(2026, 9, 12), accountUuid: usd, currency: 'USD');

    final by = await ledgerDao.monthTotalsByCurrency('2026-09');
    expect(by.length, 2, reason: '两个币种各一行');
    final cnyRow = by.firstWhere((c) => c.currency == 'CNY');
    expect(cnyRow.expense, 10000);
    expect(cnyRow.income, 0);
    final usdRow = by.firstWhere((c) => c.currency == 'USD');
    expect(usdRow.expense, 500, reason: '美元支出按分计不折算');
    expect(usdRow.income, 300);

    // 时点余额：用"远未来"时刻的流水断言（含本笔）——
    // 勿用固定日期（2026-09-10 实锚：日期跨过用例固定日后，期初流水（真实时钟）
    // 与固定日消费的先后排序翻转 → flaky；踩坑速查"测试勿依赖墙钟"）
    final future = DateTime.now().toUtc().add(const Duration(days: 400));
    await ledgerDao.insertTransaction(
        bookUuid: book.uuid, categoryUuid: 'sc2-e-survival-food', kind: 'expense',
        amount: 100, occurredAt: future, accountUuid: cny, currency: 'CNY');
    final txns = await scanTxns(db);
    final fTxn = txns.firstWhere(
        (t) => t.accountUuid == cny && t.amount == 100 && t.kind == 'expense');
    expect(await dao.watchBalanceAt(cny, fTxn.occurredAt, fTxn.createdAt,
        uuid: fTxn.uuid).first,
        89900, // 期初 100000 − 月内消费 10000 − 本笔 100（含本笔；远未来必晚于期初）
        reason: '时点余额含本笔');
  });

  test('批量时点余额（待办池#4）：全表一条 SQL，与单行 watchBalanceAt 逐行一致（含转账两侧）', () async {
    final book = await ledgerDao.defaultBook();
    final a = await dao.insertAccount(name: 'A卡', kind: 'savings', initialBalanceCents: 100000);
    final b = await dao.insertAccount(name: 'B户', kind: 'virtual', initialBalanceCents: 20000);

    await ledgerDao.insertTransaction(
        bookUuid: book!.uuid, categoryUuid: 'sc2-e-survival-food', kind: 'expense',
        amount: 3000, occurredAt: DateTime(2026, 9, 5, 8), accountUuid: a, currency: 'CNY');
    await dao.transferBetweenAccounts(
        fromAccountUuid: a, toAccountUuid: b, fromAmountCents: 50000);
    await ledgerDao.insertTransaction(
        bookUuid: book.uuid, categoryUuid: 'sc2-i-labor-salary', kind: 'income',
        amount: 700, occurredAt: DateTime(2026, 9, 5, 9), accountUuid: b, currency: 'CNY');

    final map = await dao.watchBalancesAtAll().first;
    final all = await scanTxns(db);
    var checked = 0;
    for (final t in all) {
      if (t.accountUuid != null) {
        final expected = await dao.watchBalanceAt(
            t.accountUuid!, t.occurredAt, t.createdAt, uuid: t.uuid).first;
        expect(map[(uuid: t.uuid, accountUuid: t.accountUuid!)], expected,
            reason: '自身侧(${t.kind})批量=单行');
        checked++;
      }
      if (t.transferToAccountUuid != null) {
        final expected =
            await dao.watchBalanceAt(
                t.transferToAccountUuid!, t.occurredAt, t.createdAt, uuid: t.uuid).first;
        expect(map[(uuid: t.uuid, accountUuid: t.transferToAccountUuid!)], expected,
            reason: '转入侧批量=单行');
        checked++;
      }
    }
    expect(checked, greaterThanOrEqualTo(5), reason: '覆盖期初×2+支出+转账+收入，两侧全查');

    // 软删后批量 map 不含该行（余额推导一律过滤软删）
    await ledgerDao.softDeleteTransaction(all.first.uuid);
    final after = await dao.watchBalancesAtAll().first;
    expect(after.containsKey((uuid: all.first.uuid, accountUuid: all.first.accountUuid!)), isFalse);
  });

  test('时点余额 tie-break（CR-A3-011）：同 occurred+created 按 uuid 决胜，单行=批量', () async {
    final book = await ledgerDao.defaultBook();
    final a = await dao.insertAccount(
        name: '同刻', kind: 'virtual', initialBalanceCents: 0);
    const t = '2026-09-20T10:00:00.000000Z';
    for (final (uuid, amount) in [('txn-aaa', 100), ('txn-zzz', 700)]) {
      await db.rs.put('transactions', {
        'uuid': uuid, 'owner_id': 'me', 'created_at': t, 'updated_at': t,
        'deleted': false, 'book_uuid': book!.uuid,
        'category_uuid': 'sc2-e-survival-food', 'kind': 'expense', 'amount': amount,
        'currency': 'CNY', 'occurred_at': t, 'account_uuid': a,
      });
    }
    final map = await dao.watchBalancesAtAll().first;
    expect(map[(uuid: 'txn-aaa', accountUuid: a)], -100,
        reason: 'uuid 小者在前：只含自己');
    expect(map[(uuid: 'txn-zzz', accountUuid: a)], -800,
        reason: 'uuid 大者含两笔（含本笔）');
    for (final uuid in ['txn-aaa', 'txn-zzz']) {
      final single = await dao.watchBalanceAt(a, t, t, uuid: uuid).first;
      expect(single, map[(uuid: uuid, accountUuid: a)],
          reason: '$uuid 单行口径=批量口径');
    }
  });

  test('账户逐笔流水（待办池#2b）：自身侧+转入侧齐全，新→旧，软删不计', () async {
    final book = await ledgerDao.defaultBook();
    final a = await dao.insertAccount(name: 'A卡', kind: 'savings', initialBalanceCents: 100000);
    final b = await dao.insertAccount(name: 'B户', kind: 'virtual');

    await ledgerDao.insertTransaction(
        bookUuid: book!.uuid, categoryUuid: 'sc2-e-survival-food', kind: 'expense',
        amount: 3000, occurredAt: DateTime(2026, 9, 5, 8), accountUuid: a, currency: 'CNY');
    await dao.transferBetweenAccounts(
        fromAccountUuid: a, toAccountUuid: b, fromAmountCents: 50000,
        occurredAt: DateTime(2026, 9, 5, 8, 30));
    await ledgerDao.insertTransaction(
        bookUuid: book.uuid, categoryUuid: 'sc2-i-labor-salary', kind: 'income',
        amount: 700, occurredAt: DateTime(2026, 9, 5, 9), accountUuid: b, currency: 'CNY');

    final aTxns = await dao.watchAccountTransactions(a).first;
    expect(aTxns.map((t) => t.kind), containsAll(['adjust_in', 'expense', 'transfer_out']),
        reason: 'A 侧：期初+支出+转出（无 B 的收入）');
    expect(aTxns.length, 3);
    final bTxns = await dao.watchAccountTransactions(b).first;
    expect(bTxns.map((t) => t.kind), containsAll(['income', 'transfer_out']),
        reason: 'B 侧：收入+转入侧转账');
    expect(bTxns.length, 2);
    // 新→旧：9 点收入在最前
    expect(bTxns.first.kind, 'income');

    // 软删转账后两侧都不再出现
    final transfer = aTxns.firstWhere((t) => t.kind == 'transfer_out');
    await ledgerDao.softDeleteTransaction(transfer.uuid);
    expect((await dao.watchAccountTransactions(a).first)
        .where((t) => t.kind == 'transfer_out'), isEmpty);
    expect((await dao.watchAccountTransactions(b).first)
        .where((t) => t.kind == 'transfer_out'), isEmpty);
  });

  test('折算 CNY 汇率（切片4）：双向查快照，CNY=1:1', () async {
    final cny = await dao.insertAccount(name: '卡', kind: 'savings', initialBalanceCents: 70000);
    final usd = await dao.insertAccount(name: '美元户', kind: 'savings', currency: 'USD');
    // ¥700→：1 CNY=0.1429 USD
    await dao.transferBetweenAccounts(
        fromAccountUuid: cny, toAccountUuid: usd,
        fromAmountCents: 70000, toAmountCents: 10000);

    expect(await dao.rateToCny('CNY'), 10000);
    final r = await dao.rateToCny('USD');
    expect(r, isNotNull);
    expect(r, (10000 * 10000) ~/ ((10000 * 10000) ~/ 70000),
        reason: '反向快照：1 USD≈7 CNY');
    expect(await dao.rateToCny('EUR'), isNull, reason: '无快照币种 null（展示层 1:1）');
  });

  test('流水账本归属（拍板 2026-10-05）：传入 bookUuid 优先；缺省回落默认', () async {
    final def = (await ledgerDao.defaultBook())!;
    final b2 = await ledgerDao.insertBook(name: '家庭账本');
    expect(b2, isNot(def.uuid));

    // 期初（insertAccount 传 bookUuid）→ 落传入账本
    final a = await dao.insertAccount(
        name: 'A', kind: 'savings', currency: 'CNY',
        initialBalanceCents: 100000, bookUuid: b2);
    var txns = await db.rs.scan('transactions');
    final initial = txns.firstWhere((t) => t['kind'] == 'adjust_in');
    expect(initial['book_uuid'], b2, reason: '期初落传入账本');

    // 转账传 bookUuid → 落传入账本
    final b = await dao.insertAccount(name: 'B', kind: 'savings', currency: 'CNY');
    await dao.transferBetweenAccounts(
        fromAccountUuid: a, toAccountUuid: b,
        fromAmountCents: 1000, bookUuid: b2);
    txns = await db.rs.scan('transactions');
    final transfer = txns.firstWhere((t) => t['kind'] == 'transfer_out');
    expect(transfer['book_uuid'], b2);

    // 调整缺省（不传）→ 回落默认账本（DAO 兜底语义）
    await dao.adjustBalanceTo(b, 5000);
    txns = await db.rs.scan('transactions');
    final adj = txns.where((t) => t['kind'] == 'adjust_in').toList();
    expect(adj.last['book_uuid'], def.uuid, reason: '缺省回落默认账本');
  });
}
