import 'package:flutter_test/flutter_test.dart';
import 'package:abscondix/features/ledger/forecast_projection.dart';
import 'package:abscondix/data/forecast_dao.dart';

/// 余额推演纯函数（2026-11-07 预算格批）：情景过滤/曲线累计/缺口检测/
/// 日内保守时序/账户口径/期间合计。
void main() {
  ForecastEntry e({
    required String direction,
    required int amount,
    required String date,
    String repeat = 'none',
    String? repeatUntil,
    String certainty = 'likely',
    String? accountUuid,
  }) =>
      ForecastEntry(
        uuid: 'u-$date-$amount-$certainty',
        createdAt: '2026-01-01T00:00:00.000000Z',
        updatedAt: '2026-01-01T00:00:00.000000Z',
        direction: direction,
        amount: amount,
        expectedDate: date,
        repeat: repeat,
        repeatUntil: repeatUntil,
        certainty: certainty,
        accountUuid: accountUuid,
      );

  group('情景过滤（敏感性分析三档）', () {
    final entries = [
      e(direction: 'expense', amount: 1000, date: '2026-11-10', certainty: 'committed'),
      e(direction: 'expense', amount: 2000, date: '2026-11-11', certainty: 'likely'),
      e(direction: 'income', amount: 5000, date: '2026-11-12', certainty: 'possible'),
    ];

    test('保守=仅 committed；中性=+likely；乐观=全部', () {
      final c = projectBalances(
          startBalance: 10000,
          entries: entries,
          todayYmd: '2026-11-07',
          horizonDays: 30,
          scenario: ForecastScenario.conservative);
      expect(c.endBalance, 9000);

      final n = projectBalances(
          startBalance: 10000,
          entries: entries,
          todayYmd: '2026-11-07',
          horizonDays: 30);
      expect(n.endBalance, 10000 - 1000 - 2000 + 0, reason: 'possible 不计');

      final o = projectBalances(
          startBalance: 10000,
          entries: entries,
          todayYmd: '2026-11-07',
          horizonDays: 30,
          scenario: ForecastScenario.optimistic);
      expect(o.endBalance, 10000 - 3000 + 5000);
    });
  });

  group('缺口检测', () {
    test('刚性支出击穿余额 → shortfall + 最低点日期', () {
      final p = projectBalances(
          startBalance: 100000, // ¥1000
          entries: [
            e(direction: 'expense', amount: 350000, date: '2026-11-20',
                certainty: 'committed'),
          ],
          todayYmd: '2026-11-07',
          horizonDays: 30);
      expect(p.shortfall, isTrue);
      expect(p.low!.date, '2026-11-20');
      expect(p.low!.balance, 100000 - 350000);
      expect(p.endBalance, 100000 - 350000);
    });

    test('同日收支柱：支出在前（保守日内时序——工资后到不掩盖缺口）', () {
      final p = projectBalances(
          startBalance: 50000, // ¥500
          entries: [
            e(direction: 'income', amount: 500000, date: '2026-11-15'),
            e(direction: 'expense', amount: 300000, date: '2026-11-15'),
          ],
          todayYmd: '2026-11-07',
          horizonDays: 30);
      // 日内：先 -3000 → -2500（低点），再 +5000 → +2500（日终）
      expect(p.low!.balance, 50000 - 300000);
      expect(p.points.single.balance, 50000 + 500000 - 300000,
          reason: '同日合并为日终一点');
    });

    test('无缺口', () {
      final p = projectBalances(
          startBalance: 500000,
          entries: [e(direction: 'expense', amount: 100000, date: '2026-11-10')],
          todayYmd: '2026-11-07',
          horizonDays: 30);
      expect(p.shortfall, isFalse);
    });

    test('无事件 → low=null、end=start', () {
      final p = projectBalances(
          startBalance: 123456,
          entries: const [],
          todayYmd: '2026-11-07',
          horizonDays: 30);
      expect(p.low, isNull);
      expect(p.endBalance, 123456);
      expect(p.points, isEmpty);
      expect(p.shortfall, isFalse);
    });
  });

  group('展开集成（锚点推导制进曲线）', () {
    test('月付 31 号：2 月收口 28、3 月回到 31（各期独立从锚点推导）', () {
      final p = projectBalances(
          startBalance: 1000000,
          entries: [
            e(direction: 'expense', amount: 100000, date: '2026-12-31',
                repeat: 'monthly', certainty: 'committed'),
          ],
          todayYmd: '2026-12-01',
          horizonDays: 120); // 视界至 2027-03-31
      expect(p.points.map((x) => x.date).toList(),
          ['2026-12-31', '2027-01-31', '2027-02-28', '2027-03-31']);
      expect(p.endBalance, 1000000 - 4 * 100000);
    });
  });

  group('账户口径', () {
    test('单账户只算命中项；全局含未指定项', () {
      final entries = [
        e(direction: 'expense', amount: 100, date: '2026-11-10', accountUuid: 'a'),
        e(direction: 'expense', amount: 200, date: '2026-11-10', accountUuid: 'b'),
        e(direction: 'income', amount: 400, date: '2026-11-10'), // 未指定
      ];
      final pa = projectBalances(
          startBalance: 1000,
          entries: entries,
          todayYmd: '2026-11-07',
          horizonDays: 30,
          accountUuid: 'a');
      expect(pa.endBalance, 900);
      final pg = projectBalances(
          startBalance: 1000,
          entries: entries,
          todayYmd: '2026-11-07',
          horizonDays: 30);
      expect(pg.endBalance, 1000 - 100 - 200 + 400);
    });
  });

  group('视界截断', () {
    test('视界外事件不进曲线', () {
      final p = projectBalances(
          startBalance: 1000,
          entries: [e(direction: 'income', amount: 99999, date: '2026-12-31')],
          todayYmd: '2026-11-07',
          horizonDays: 30); // 视界至 2026-12-07
      expect(p.endBalance, 1000);
    });
  });

  group('期间预期合计（本期预期卡）', () {
    test('循环项按发生次数计；possible 也计（计划视角）', () {
      final t = forecastTotalsInRange(
        entries: [
          e(direction: 'income', amount: 500000, date: '2026-10-15',
              repeat: 'monthly', certainty: 'likely'),
          e(direction: 'expense', amount: 100000, date: '2026-11-15',
              certainty: 'possible'),
        ],
        fromYmd: '2026-11-01',
        toYmd: '2026-12-31',
      );
      expect(t.income, 1000000, reason: '11/15+12/15 两次月工资');
      expect(t.expense, 100000);
      expect(t.net, 900000);
    });

    test('已到期单次也计（完整计划视角）', () {
      final t = forecastTotalsInRange(
        entries: [e(direction: 'expense', amount: 300, date: '2026-11-02')],
        fromYmd: '2026-11-01',
        toYmd: '2026-11-30',
      );
      expect(t.expense, 300);
    });
  });
}
