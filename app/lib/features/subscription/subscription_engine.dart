import '../../core/config.dart';
import '../../data/entities.dart';

/// 订阅识别引擎（2026-09-14 功能池一队）：从流水识别**周期扣款**——
/// 同备注（收款方）+同金额+支出，相邻间隔稳定落在月/季/年窗口 → 判定订阅。
/// 纯函数（零 IO，可测）；不含任何持久化（忽略列表由调用方经 user_prefs 提供）。
class SubscriptionCandidate {
  const SubscriptionCandidate({
    required this.note,
    required this.amountCents,
    required this.currency,
    required this.cycle,
    required this.count,
    required this.lastChargeYmd,
    required this.nextExpectedYmd,
  });

  final String note;
  final int amountCents;
  final String currency;

  /// 'monthly' | 'quarterly' | 'yearly'
  final String cycle;
  final int count;
  final String lastChargeYmd;
  final String nextExpectedYmd;

  /// 折合月成本（分；季/年除算取整——展示口径，误差不入账）
  int get monthlyCostCents => switch (cycle) {
        'monthly' => amountCents,
        'quarterly' => (amountCents / 3).round(),
        _ => (amountCents / 12).round(),
      };

  /// 忽略/去重键（备注+金额）
  String get key => '$note|$amountCents';
}

/// 识别订阅（[dismissed]=用户已忽略的键集合）
List<SubscriptionCandidate> detectSubscriptions(
  List<TransactionEntry> txns, {
  Set<String> dismissed = const {},
}) {
  final groups = <String, List<TransactionEntry>>{};
  for (final t in txns) {
    if (t.deleted || t.kind != 'expense') continue;
    final note = (t.note ?? '').trim();
    if (note.isEmpty || t.amount <= 0) continue;
    groups.putIfAbsent('$note|${t.amount}', () => []).add(t);
  }

  final out = <SubscriptionCandidate>[];
  for (final e in groups.entries) {
    if (e.value.length < kSubMinCount) continue;
    final list = e.value..sort((a, b) => a.occurredAt.compareTo(b.occurredAt));
    final days = <int>[];
    for (var i = 1; i < list.length; i++) {
      days.add(_daysBetween(list[i - 1].occurredAt, list[i].occurredAt));
    }
    final cycle = matchCycle(days);
    if (cycle == null) continue;
    if (dismissed.contains(e.key)) continue;
    final last = list.last;
    out.add(SubscriptionCandidate(
      note: (last.note ?? '').trim(),
      amountCents: last.amount,
      currency: last.currency,
      cycle: cycle,
      count: list.length,
      lastChargeYmd: last.occurredAt.substring(0, 10),
      nextExpectedYmd: nextOccurrenceYmd(last.occurredAt.substring(0, 10), cycle),
    ));
  }
  out.sort((a, b) => b.monthlyCostCents.compareTo(a.monthlyCostCents));
  return out;
}

/// 全部相邻间隔落入同一周期窗口才算命中（容差由窗口宽度承担）
String? matchCycle(List<int> intervals) {
  if (intervals.isEmpty) return null;
  for (final c in const ['monthly', 'quarterly', 'yearly']) {
    final (min, max) = cycleWindow(c);
    if (intervals.every((d) => d >= min && d <= max)) return c;
  }
  return null;
}

(int, int) cycleWindow(String cycle) => switch (cycle) {
      'monthly' => (kSubMonthlyMinDays, kSubMonthlyMaxDays),
      'quarterly' => (kSubQuarterlyMinDays, kSubQuarterlyMaxDays),
      _ => (kSubYearlyMinDays, kSubYearlyMaxDays),
    };

/// 下次预计扣款（日历推进 + **日钳制**：目标月无该日则取月末——
/// 如 1-31 月推 → 2-28/29，符合订阅直觉）
String nextOccurrenceYmd(String ymd, String cycle) {
  final d = DateTime.parse(ymd);
  final monthsToAdd = switch (cycle) {
    'monthly' => 1,
    'quarterly' => 3,
    _ => 12,
  };
  final totalMonths = d.year * 12 + (d.month - 1) + monthsToAdd;
  final ty = totalMonths ~/ 12;
  final tm = totalMonths % 12 + 1;
  final lastDay = DateTime(ty, tm + 1, 0).day; // 目标月最后一天
  final td = d.day > lastDay ? lastDay : d.day;
  return '${ty.toString().padLeft(4, '0')}-'
      '${tm.toString().padLeft(2, '0')}-'
      '${td.toString().padLeft(2, '0')}';
}

int _daysBetween(String a, String b) {
  final da = DateTime.parse(a.substring(0, 10));
  final db = DateTime.parse(b.substring(0, 10));
  return db.difference(da).inDays;
}
