import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:abscondix/core/crypto/key_vault.dart';
import 'package:abscondix/core/crypto/master_key.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/entities.dart';
import 'package:abscondix/data/health_dao.dart';
import 'package:abscondix/data/item_dao.dart';
import 'package:abscondix/features/insight/insight_engine.dart';
import 'package:abscondix/features/insight/insight_rules.dart';

/// 洞察规则库 + 引擎（P4.2）：六规则纯函数命中/不命中；引擎幂等（命中留存/未命中软删）。
void main() {
  late AppDb db;

  setUp(() {
    db = AppDb.test(NativeDatabase.memory(),
        masterKey: MasterKeyService(MemoryKeyVault(),
            argon2Memory: 16 * 1024, argon2Iters: 1, argon2Par: 1));
  });

  tearDown(() async {
    await db.close();
  });

  TransactionEntry mkTxn(String ym, int amount, String kind,
      {String cur = 'CNY', String cat = 'c1'}) {
    final iso = '$ym-01T00:00:00.000000Z';
    return TransactionEntry(
      uuid: 't-$ym-$kind-$amount-$cur',
      createdAt: iso,
      updatedAt: iso,
      bookUuid: 'b1',
      categoryUuid: cat,
      kind: kind,
      amount: amount,
      currency: cur,
      occurredAt: iso,
    );
  }

  Category mkCat(String uuid, String name) => Category(
      uuid: uuid, createdAt: '2026-01-01T00:00:00.000000Z',
      updatedAt: '2026-01-01T00:00:00.000000Z', name: name, kind: 'expense');

  InsightData mkData({
    List<TransactionEntry> txns = const [],
    List<Category> cats = const [],
    List<ItemReminder> reminders = const [],
    List<ScheduleLike> schedules = const [],
    List<HealthMedicationEntry> meds = const [],
    String today = '2026-09-09',
  }) =>
      InsightData(
        txns: txns,
        categories: cats,
        reminders: reminders,
        schedules: schedules,
        medications: meds,
        todayYmd: today,
      );

  test('连续赤字：连续 N 月支出>收入命中（默认阈值=3 季度，2026-09-09 拍板）；断链；币种独立', () {
    final txns = [
      mkTxn('2026-06', 5000, 'expense'),
      mkTxn('2026-06', 1000, 'income'),
      mkTxn('2026-07', 5000, 'expense'),
      mkTxn('2026-07', 1000, 'income'),
      mkTxn('2026-08', 6000, 'expense'),
      mkTxn('2026-08', 2000, 'income'),
      mkTxn('2026-09', 3000, 'expense'),
      mkTxn('2026-09', 2900, 'income'),
    ];
    var hits = evaluateAll(mkData(txns: txns), const InsightParams());
    expect(hits.any((h) => h.ruleId == kRuleDeficitStreak), isTrue,
        reason: '6/7/8/9 四连赤字 ≥ 默认3');

    // 两连赤字 < 默认 3 不命中
    hits = evaluateAll(
        mkData(txns: [
          mkTxn('2026-08', 5000, 'expense'),
          mkTxn('2026-08', 1000, 'income'),
          mkTxn('2026-09', 5000, 'expense'),
          mkTxn('2026-09', 1000, 'income'),
        ]),
        const InsightParams());
    expect(hits.any((h) => h.ruleId == kRuleDeficitStreak), isFalse);

    // 9 月转盈（收入 9900 > 支出 3000）→ 断链不命中
    final ok = [...txns..removeLast(), mkTxn('2026-09', 9900, 'income')];
    hits = evaluateAll(mkData(txns: ok), const InsightParams());
    expect(hits.any((h) => h.ruleId == kRuleDeficitStreak), isFalse);

    // 币种独立：USD 两连赤字（显式阈值 2）不影响 CNY
    hits = evaluateAll(
        mkData(txns: [
          mkTxn('2026-08', 100, 'expense', cur: 'USD'),
          mkTxn('2026-08', 1, 'income', cur: 'USD'),
          mkTxn('2026-09', 100, 'expense', cur: 'USD'),
          mkTxn('2026-09', 1, 'income', cur: 'USD'),
          mkTxn('2026-09', 500, 'expense', cur: 'CNY'),
          mkTxn('2026-09', 900, 'income', cur: 'CNY'),
        ]),
        const InsightParams(deficitMonths: 2));
    expect(
        hits.where((h) => h.ruleId == kRuleDeficitStreak).single.params['cur'],
        'USD');
  });

  test('单类占比：主导币种内 top 类超阈值命中（跨币种不相加）', () {
    final txns = [
      mkTxn('2026-09', 8000, 'expense', cat: 'food'),
      mkTxn('2026-09', 1000, 'expense', cat: 'other'),
      mkTxn('2026-09', 1000, 'expense', cat: 'other2'),
      mkTxn('2026-09', 500, 'expense', cat: 'big', cur: 'USD'), // 非主导币种（支出额小）
    ];
    final hits = evaluateAll(
        mkData(txns: txns, cats: [mkCat('food', '餐饮'), mkCat('big', '大件')]),
        const InsightParams());
    final hit = hits.where((h) => h.ruleId == kRuleCategoryShare).single;
    expect(hit.params['cat'], '餐饮');
    expect(hit.params['share'], '80');
  });

  test('借出超期/保修临期/逾期堆积/用药将止：计数与阈值', () {
    final hits = evaluateAll(
        mkData(
          reminders: [
            const ItemReminder(
                itemUuid: 'i1', itemName: 'A', type: 'return_due', deadline: '2026-09-01'),
            const ItemReminder(
                itemUuid: 'i2', itemName: 'B', type: 'return_due', deadline: '2026-09-09'),
            // 窗口过滤在采集层（watchReminders）——规则只数给到手的，此处只给窗内项
            const ItemReminder(
                itemUuid: 'i3', itemName: 'C', type: 'warranty', deadline: '2026-09-12'),
          ],
          schedules: [
            const ScheduleLike(date: '2026-09-01', done: false),
            const ScheduleLike(date: '2026-09-02', done: false),
            const ScheduleLike(date: '2026-09-03', done: false),
            const ScheduleLike(date: '2026-09-04', done: false),
            const ScheduleLike(date: '2026-09-10', done: false), // 未逾期
            const ScheduleLike(date: '2026-09-01', done: true),  // 已完成
          ],
          meds: [
            HealthMedicationEntry(
                uuid: 'm1',
                createdAt: '2026-01-01T00:00:00.000000Z',
                updatedAt: '2026-01-01T00:00:00.000000Z',
                name: '药',
                times: const ['08:00'],
                startDate: '2026-01-01',
                endDate: '2026-09-12'), // 3 天后止
          ],
        ),
        const InsightParams());
    expect(hits.where((h) => h.ruleId == kRuleBorrowOverdue).single.params['n'], '2',
        reason: '已到+已过约定归还日');
    expect(hits.where((h) => h.ruleId == kRuleWarrantySoon).single.params['n'], '1');
    expect(hits.where((h) => h.ruleId == kRuleSchedulePile).single.params['n'], '4');
    expect(hits.where((h) => h.ruleId == kRuleMedsEnding).single.params['days'], '7');
  });

  test('引擎幂等：命中留存/条件消失软删/params 持久化', () async {
    final engine = InsightEngine(db);
    // 造逾期日程 ×3（触发 pile）
    for (var i = 1; i <= 3; i++) {
      await db.scheduleDao.insertEntry(title: 't$i', date: '2026-08-0$i');
    }
    final n1 = await engine.run();
    expect(n1, 1, reason: '仅 schedule_pile 命中');
    final rows1 = await db.rs.scan('insight_cards');
    expect(rows1.where((j) => j['deleted'] != true), hasLength(1));
    expect(rows1.single['rule_id'], kRuleSchedulePile);

    // 幂等：再跑一遍卡数不变、uuid 稳定
    await engine.run();
    final rows2 = await db.rs.scan('insight_cards');
    expect(rows2.where((j) => j['deleted'] != true), hasLength(1));
    expect(rows2.single['uuid'], rows1.single['uuid']);

    // 条件消失（全部完成）→ 卡软删
    for (var i = 1; i <= 3; i++) {
      final e = (await db.scheduleDao.watchEntries().first)
          .firstWhere((x) => x.title == 't$i');
      await db.scheduleDao.toggleDone(e.uuid);
    }
    final n3 = await engine.run();
    expect(n3, 0);
    final rows3 = await db.rs.scan('insight_cards');
    expect(rows3.where((j) => j['deleted'] != true), isEmpty);

    // params 读写 roundtrip
    await engine.writeParams(const InsightParams(deficitMonths: 5));
    expect((await engine.readParams()).deficitMonths, 5);
  });

  test('insight_cards 不进同步路由集合（本地洞察不同步）', () async {
    await db.rs.put('insight_cards', {
      'uuid': 'insight-x',
      'created_at': '2026-09-09T00:00:00.000000Z',
      'updated_at': '2026-09-09T00:00:00.000000Z',
      'rule_id': 'x',
    });
    final plain = await db.syncDao.plainRowsByTable(null);
    expect(plain.containsKey('insight_cards'), isFalse);
    final cipherRows = await db.syncDao.dirtyCipherRows(null);
    expect(cipherRows.where((r) => r['table'] == 'insight_cards'), isEmpty);
  });
}
