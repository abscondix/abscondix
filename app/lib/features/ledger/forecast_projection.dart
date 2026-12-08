/// 预算推演（2026-11-07 预算格批）：现金预算/情景规划的纯函数实现。
/// spec：docs/spec/spec-ledger-forecast.md §5。
///
/// 输入金额须同币种（一期全按主币口径；多币种折算由调用方在入参前完成，
/// 同概览格）。**推演永不写 transactions**（预期态隔离律）。
library;

import '../../core/time.dart' show ymdPlusDays;
import '../../data/forecast_dao.dart' show ForecastEntry, ForecastDao;

/// 情景（敏感性分析三档）：保守=只算已确定（承诺事项——刚性支出口径）；
/// 中性=+大概率（默认）；乐观=全部（含或有事项）。
enum ForecastScenario { conservative, neutral, optimistic }

/// 推演曲线上的一个时点（该日全部事件结算后的累计余额）
class ForecastPoint {
  const ForecastPoint({required this.date, required this.balance});

  final String date; // yyyy-MM-dd
  final int balance; // 分
}

/// 推演结果
class ForecastProjection {
  const ForecastProjection({
    required this.startBalance,
    required this.endBalance,
    required this.low,
    required this.points,
  });

  /// 起点余额（当前实际余额，调用方从流水推导后传入）
  final int startBalance;

  /// 视界末余额
  final int endBalance;

  /// 全程最低点（无事件=null）。含日内低点：同日多事件按「支出在前」
  /// 结算，最低点反映最坏日内时序（账单先扣、工资后到不掩盖缺口）。
  final ForecastPoint? low;

  /// 按日合并的累计余额序列（升序；仅事件日，无事件的日期不占点）
  final List<ForecastPoint> points;

  /// 资金缺口：最低点为负
  bool get shortfall => (low?.balance ?? 0) < 0;
}

/// 情景过滤：该确定性档位在本情景下是否计入
bool certaintyInScenario(String certainty, ForecastScenario s) {
  switch (s) {
    case ForecastScenario.conservative:
      return certainty == 'committed';
    case ForecastScenario.neutral:
      return certainty == 'committed' || certainty == 'likely';
    case ForecastScenario.optimistic:
      return true;
  }
}

/// 余额推演：把 [entries] 展开到 [todayYmd, todayYmd+horizonDays]，
/// 按日结算得累计余额曲线。
///
/// [accountUuid]=null → 全局口径（含未指定账户的预期项——它们只进全局，
/// 不进任何单账户曲线）；非空 → 单账户口径（只算命中账户的预期项）。
ForecastProjection projectBalances({
  required int startBalance,
  required List<ForecastEntry> entries,
  required String todayYmd,
  required int horizonDays,
  ForecastScenario scenario = ForecastScenario.neutral,
  String? accountUuid,
}) {
  final horizonEnd = ymdPlusDays(todayYmd, horizonDays);
  // (date, signedAmount)；同日排序时支出（负）在前——保守现金预算口径
  final events = <(String, int)>[];
  for (final e in entries) {
    if (!certaintyInScenario(e.certainty, scenario)) continue;
    if (accountUuid != null && e.accountUuid != accountUuid) continue;
    final dates = ForecastDao.occurrencesInRange(
      expectedDate: e.expectedDate,
      repeat: e.repeat,
      repeatUntil: e.repeatUntil,
      fromYmd: todayYmd,
      toYmd: horizonEnd,
    );
    final signed = e.isIncome ? e.amount : -e.amount;
    for (final d in dates) {
      events.add((d, signed));
    }
  }
  if (events.isEmpty) {
    return ForecastProjection(
        startBalance: startBalance,
        endBalance: startBalance,
        low: null,
        points: const []);
  }
  events.sort((a, b) {
    final c = a.$1.compareTo(b.$1);
    return c != 0 ? c : a.$2.compareTo(b.$2);
  });

  final points = <ForecastPoint>[];
  var bal = startBalance;
  ForecastPoint? low;
  for (final (d, amt) in events) {
    bal += amt;
    if (low == null || bal < low.balance) low = ForecastPoint(date: d, balance: bal);
    if (points.isNotEmpty && points.last.date == d) {
      points[points.length - 1] = ForecastPoint(date: d, balance: bal);
    } else {
      points.add(ForecastPoint(date: d, balance: bal));
    }
  }
  return ForecastProjection(
    startBalance: startBalance,
    endBalance: bal,
    low: low,
    points: points,
  );
}

/// 期间预期合计（本期预期卡数据源）：[fromYmd, toYmd]（含端）内全部
/// 发生日（含已到期=完整计划视角）的收入/支出/净流三值（分）。
/// 不过情景过滤——计划视角看「写下的全部预期」；情景分档只在推演卡。
class ForecastTotals {
  const ForecastTotals({required this.income, required this.expense});

  final int income;
  final int expense;

  int get net => income - expense;
}

ForecastTotals forecastTotalsInRange({
  required List<ForecastEntry> entries,
  required String fromYmd,
  required String toYmd,
}) {
  var income = 0, expense = 0;
  for (final e in entries) {
    final dates = ForecastDao.occurrencesInRange(
      expectedDate: e.expectedDate,
      repeat: e.repeat,
      repeatUntil: e.repeatUntil,
      fromYmd: fromYmd,
      toYmd: toYmd,
    );
    if (dates.isEmpty) continue;
    // 循环项按发生次数计（月工资在 3 个月期间=3 次）
    if (e.isIncome) {
      income += e.amount * dates.length;
    } else {
      expense += e.amount * dates.length;
    }
  }
  return ForecastTotals(income: income, expense: expense);
}
