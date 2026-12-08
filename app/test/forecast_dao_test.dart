import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:abscondix/core/time.dart' show localYmd;
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/forecast_dao.dart';
import 'package:abscondix/data/sync_dao.dart' show RowStoreTables;

/// 预期项 DAO（2026-11-07 预算格批）：CRUD/校验/锚点推导制展开/过期清理。
void main() {
  late AppDb db;

  setUp(() {
    db = AppDb.test(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('CRUD（records 单表 forecast_entries 路由）', () {
    test('新增/改/软删', () async {
      final dao = db.forecastDao;
      final uuid = await dao.insertEntry(
        direction: 'expense',
        amount: 350000,
        expectedDate: '2026-12-01',
        repeat: 'monthly',
        certainty: 'committed',
        note: '房贷',
      );
      final e = (await dao.watchEntries().first).single;
      expect(e.uuid, uuid);
      expect(e.amount, 350000);
      expect(e.certainty, 'committed');
      expect(e.repeat, 'monthly');
      expect(e.isIncome, isFalse);

      await dao.updateEntry(uuid, amount: 360000, note: '房贷（利率调整）');
      final e2 = (await dao.watchEntries().first).single;
      expect(e2.amount, 360000);
      expect(e2.note, '房贷（利率调整）');
      expect(e2.certainty, 'committed', reason: '未传字段不改');

      await dao.softDeleteEntry(uuid);
      expect(await dao.watchEntries().first, isEmpty);
    });

    test('可清空字段：null=清空；显式传值=保留（全量状态约定）', () async {
      final dao = db.forecastDao;
      final uuid = await dao.insertEntry(
        direction: 'income',
        amount: 500000,
        expectedDate: '2026-12-15',
        accountUuid: 'acc-1',
        categoryUuid: 'cat-1',
        note: '工资',
        repeat: 'monthly',
        repeatUntil: '2027-06-15',
      );
      // 全量状态调用：清 note/account/repeat_until，显式保留分类
      await dao.updateEntry(uuid,
          note: null, accountUuid: null, repeatUntil: null, categoryUuid: 'cat-1');
      var e = (await dao.watchEntries().first).single;
      expect(e.note, isNull);
      expect(e.accountUuid, isNull);
      expect(e.repeatUntil, isNull);
      expect(e.categoryUuid, 'cat-1');
      // 再清分类
      await dao.updateEntry(uuid, categoryUuid: null);
      e = (await dao.watchEntries().first).single;
      expect(e.categoryUuid, isNull);
    });

    test('group_id 不写回 payload（CR-B7-011 同款契约）', () async {
      final dao = db.forecastDao;
      final uuid = await dao.insertEntry(
          direction: 'expense', amount: 100, expectedDate: '2026-12-01');
      await db.rs.setGroup(
          'forecast_entries', uuid, 'g-1', '2026-12-01T00:00:00.000000Z');
      await dao.updateEntry(uuid, amount: 200);
      final row = await db
          .customSelect(
              "SELECT payload FROM records WHERE \"table\"='forecast_entries' AND uuid='$uuid'")
          .getSingle();
      expect((row.data['payload'] as String).contains('group_id'), isFalse,
          reason: 'payload 不带列（toWire 契约）');
    });
  });

  group('校验', () {
    test('坏方向/坏金额/坏日期/坏重复/坏档位/坏截止抛错', () async {
      final dao = db.forecastDao;
      expect(
          () => dao.insertEntry(
              direction: 'transfer', amount: 100, expectedDate: '2026-12-01'),
          throwsArgumentError);
      expect(
          () => dao.insertEntry(
              direction: 'expense', amount: 0, expectedDate: '2026-12-01'),
          throwsArgumentError);
      expect(
          () => dao.insertEntry(
              direction: 'expense', amount: -5, expectedDate: '2026-12-01'),
          throwsArgumentError);
      expect(
          () => dao.insertEntry(
              direction: 'expense', amount: 100, expectedDate: '2026/12/01'),
          throwsArgumentError);
      expect(
          () => dao.insertEntry(
              direction: 'expense',
              amount: 100,
              expectedDate: '2026-02-30'),
          throwsArgumentError);
      expect(
          () => dao.insertEntry(
              direction: 'expense',
              amount: 100,
              expectedDate: '2026-12-01',
              repeat: 'biweekly'),
          throwsArgumentError);
      expect(
          () => dao.insertEntry(
              direction: 'expense',
              amount: 100,
              expectedDate: '2026-12-01',
              certainty: 'maybe'),
          throwsArgumentError);
      expect(
          () => dao.insertEntry(
              direction: 'expense',
              amount: 100,
              expectedDate: '2026-12-01',
              repeatUntil: '2026-11-01'),
          throwsArgumentError,
          reason: '截止早于预期日');
    });
  });

  group('展开（锚点推导制）', () {
    test('monthly：31 号锚点 2 月收口 28、3 月回到 31（锚点不被短月带偏）',
        () {
      final out = ForecastDao.occurrencesInRange(
        expectedDate: '2026-01-31',
        repeat: 'monthly',
        fromYmd: '2026-01-01',
        toYmd: '2026-04-30',
      );
      expect(out, ['2026-01-31', '2026-02-28', '2026-03-31', '2026-04-30']);
    });

    test('monthly：闰年 2 月收口 29', () {
      final out = ForecastDao.occurrencesInRange(
        expectedDate: '2028-01-31',
        repeat: 'monthly',
        fromYmd: '2028-01-01',
        toYmd: '2028-03-31',
      );
      expect(out, ['2028-01-31', '2028-02-29', '2028-03-31']);
    });

    test('monthly：from 晚于锚点=从区间起逐期推导（锚点日保留）', () {
      // 锚点 2026-08-15，区间从 2026-11-01：11/15、12/15（不是从锚点滚动值）
      final out = ForecastDao.occurrencesInRange(
        expectedDate: '2026-08-15',
        repeat: 'monthly',
        fromYmd: '2026-11-01',
        toYmd: '2026-12-31',
      );
      expect(out, ['2026-11-15', '2026-12-15']);
    });

    test('quarterly：隔 3 月；yearly：隔年同月', () {
      expect(
          ForecastDao.occurrencesInRange(
            expectedDate: '2026-02-28',
            repeat: 'quarterly',
            fromYmd: '2026-01-01',
            toYmd: '2026-12-31',
          ),
          ['2026-02-28', '2026-05-28', '2026-08-28', '2026-11-28']);
      expect(
          ForecastDao.occurrencesInRange(
            expectedDate: '2026-03-01',
            repeat: 'yearly',
            fromYmd: '2026-01-01',
            toYmd: '2029-12-31',
          ),
          ['2026-03-01', '2027-03-01', '2028-03-01', '2029-03-01']);
    });

    test('weekly：7 天步进；from 前推进不丢对齐', () {
      final out = ForecastDao.occurrencesInRange(
        expectedDate: '2026-11-02', // 周一
        repeat: 'weekly',
        fromYmd: '2026-11-16',
        toYmd: '2026-11-30',
      );
      expect(out, ['2026-11-16', '2026-11-23', '2026-11-30']);
    });

    test('none：单次——区间内含=返回一项，区外=空', () {
      expect(
          ForecastDao.occurrencesInRange(
            expectedDate: '2026-11-20',
            repeat: 'none',
            fromYmd: '2026-11-01',
            toYmd: '2026-11-30',
          ),
          ['2026-11-20']);
      expect(
          ForecastDao.occurrencesInRange(
            expectedDate: '2026-10-20',
            repeat: 'none',
            fromYmd: '2026-11-01',
            toYmd: '2026-11-30',
          ),
          isEmpty);
    });

    test('repeat_until：截断展开', () {
      final out = ForecastDao.occurrencesInRange(
        expectedDate: '2026-11-05',
        repeat: 'monthly',
        repeatUntil: '2026-12-05',
        fromYmd: '2026-11-01',
        toYmd: '2027-03-31',
      );
      expect(out, ['2026-11-05', '2026-12-05']);
    });

    test('until 月内收口日越界：被 toYmd 过滤', () {
      // until=2026-11-07，11 月期次收口为 11-30 > until → 不含
      final out = ForecastDao.occurrencesInRange(
        expectedDate: '2026-08-31',
        repeat: 'monthly',
        fromYmd: '2026-08-01',
        toYmd: '2026-11-07',
      );
      expect(out, ['2026-08-31', '2026-09-30', '2026-10-31']);
    });
  });

  group('过期清理', () {
    test('单次过期清、循环未到期留、循环 until 过期清', () async {
      final dao = db.forecastDao;
      final today = '2026-11-07';
      await dao.insertEntry(
          direction: 'expense',
          amount: 100,
          expectedDate: '2026-11-01'); // 单次已过期 → 清
      final stay = await dao.insertEntry(
          direction: 'expense',
          amount: 200,
          expectedDate: '2026-11-20'); // 单次未到期 → 留
      final loopStay = await dao.insertEntry(
          direction: 'expense',
          amount: 300,
          expectedDate: '2026-01-15',
          repeat: 'monthly'); // 循环无期限 → 留
      await dao.insertEntry(
          direction: 'expense',
          amount: 400,
          expectedDate: '2025-01-01',
          repeat: 'yearly',
          repeatUntil: '2026-10-31'); // 循环 until 已过 → 清

      final n = await dao.purgeExpired(today);
      expect(n, 2);
      final rest = await dao.watchEntries().first;
      expect(rest.map((e) => e.uuid).toSet(), {stay, loopStay});
    });

    test('清理走软删（回收站可恢复）', () async {
      final dao = db.forecastDao;
      final uuid = await dao.insertEntry(
          direction: 'expense', amount: 100, expectedDate: '2026-11-01');
      await dao.purgeExpired('2026-11-07');
      final row = await db.rs.byUuid('forecast_entries', uuid);
      expect(row?['deleted'], isTrue,
          reason: '软删非物理删（同步 LWW 传播+回收站恢复依赖）');
    });
  });

  test('同步白名单注册（两端同批纪律——App 侧）', () {
    expect(RowStoreTables.e2eeOnly, contains('forecast_entries'));
  });

  test('localYmd 辅助（展开输出格式自证：定长 yyyy-MM-dd）', () {
    expect(localYmd(DateTime(2026, 11, 7)), '2026-11-07');
  });
}
