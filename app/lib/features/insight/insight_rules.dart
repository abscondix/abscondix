/// 洞察规则库（P4.2，2026-09-09 拍板④初版规则包）：纯函数，数据快照→命中。
/// 零 token 零延迟零出口；参数全用户可调（管理页「洞察」组），默认关闭不骚扰。
/// 通知不泄露触发原因（隐私红线）——本版只在仪表盘展示，不发系统通知。
library;

import '../../core/time.dart';
import '../../data/entities.dart';
import '../../data/health_dao.dart';
import '../../data/item_dao.dart';

/// 用户可调参数（meta `insight_params` JSON；数值默认进 config.dart）
class InsightParams {
  const InsightParams({
    this.deficitMonths = kInsightDeficitMonths,
    this.categorySharePercent = kInsightCategorySharePercent,
    this.schedulePileCount = kInsightSchedulePileCount,
    this.medsEndingDays = kInsightMedsEndingDays,
  });

  final int deficitMonths; // 连续赤字月数阈值
  final int categorySharePercent; // 单类支出占比阈值 %
  final int schedulePileCount; // 逾期日程堆积条数阈值
  final int medsEndingDays; // 用药即将结束天数窗

  Map<String, Object?> toJson() => {
        'deficit_months': deficitMonths,
        'category_share_percent': categorySharePercent,
        'schedule_pile_count': schedulePileCount,
        'meds_ending_days': medsEndingDays,
      };

  static InsightParams fromJson(Map<String, Object?> j) => InsightParams(
        deficitMonths: (j['deficit_months'] as num?)?.toInt() ?? kInsightDeficitMonths,
        categorySharePercent:
            (j['category_share_percent'] as num?)?.toInt() ?? kInsightCategorySharePercent,
        schedulePileCount:
            (j['schedule_pile_count'] as num?)?.toInt() ?? kInsightSchedulePileCount,
        medsEndingDays:
            (j['meds_ending_days'] as num?)?.toInt() ?? kInsightMedsEndingDays,
      );
}

// 默认值与 rule id 常量（config.dart 参数化纪律——集中此处+config）
const int kInsightDeficitMonths = 3; // 连续赤字月数（2026-09-09 项目决策：3=一个季度）
const int kInsightCategorySharePercent = 50;
const int kInsightSchedulePileCount = 3;
const int kInsightMedsEndingDays = 7;

const kRuleDeficitStreak = 'deficit_streak';
const kRuleCategoryShare = 'category_share';
const kRuleWarrantySoon = 'warranty_soon';
const kRuleBorrowOverdue = 'borrow_overdue';
const kRuleSchedulePile = 'schedule_pile';
const kRuleMedsEnding = 'meds_ending';
const kAllRuleIds = [
  kRuleDeficitStreak,
  kRuleCategoryShare,
  kRuleWarrantySoon,
  kRuleBorrowOverdue,
  kRuleSchedulePile,
  kRuleMedsEnding,
];

/// 命中（一条=一张卡；params 供展示层 l10n 插值）
class InsightHit {
  const InsightHit(this.ruleId, this.params);

  final String ruleId;
  final Map<String, String> params;
}

/// 规则输入快照（引擎采集，规则只读——纯函数可测）
class InsightData {
  const InsightData({
    required this.txns,
    required this.categories,
    required this.reminders,
    required this.schedules,
    required this.medications,
    required this.todayYmd,
  });

  /// 全部交易（未删）；月度/分类聚合由规则内存计算（金额不混合：按币种分组）
  final List<TransactionEntry> txns;
  final List<Category> categories;
  final List<ItemReminder> reminders;
  final List<ScheduleLike> schedules;
  final List<HealthMedicationEntry> medications;
  final String todayYmd;
}

/// 日程最小面（避免依赖 schedule DAO 实体循环 import）
class ScheduleLike {
  const ScheduleLike({required this.date, required this.done});

  final String date;
  final bool done;
}

/// 全规则评估：返回命中列表（顺序=命中优先级：超期类在前，结构类在后）
List<InsightHit> evaluateAll(InsightData d, InsightParams p) {
  final hits = <InsightHit>[];
  final month = d.todayYmd.substring(0, 7);

  // ① 借出超期（含今日到期）
  final overdueReturns = d.reminders
      .where((r) => r.type == 'return_due' && r.deadline.compareTo(d.todayYmd) <= 0)
      .length;
  if (overdueReturns > 0) {
    hits.add(InsightHit(kRuleBorrowOverdue, {'n': '$overdueReturns'}));
  }

  // ② 逾期日程堆积
  final overdueSchedules = d.schedules
      .where((s) => !s.done && s.date.compareTo(d.todayYmd) < 0)
      .length;
  if (overdueSchedules >= p.schedulePileCount) {
    hits.add(InsightHit(kRuleSchedulePile, {'n': '$overdueSchedules'}));
  }

  // ③ 保修临期（复用到期提醒窗口）
  final warrantySoon =
      d.reminders.where((r) => r.type == 'warranty').length;
  if (warrantySoon > 0) {
    hits.add(InsightHit(kRuleWarrantySoon, {'n': '$warrantySoon'}));
  }

  // ④ 用药即将结束
  final medsEnd = DateTime.parse('${d.todayYmd}T00:00:00')
      .add(Duration(days: p.medsEndingDays))
      .toIso8601String()
      .substring(0, 10);
  final medsEnding = d.medications
      .where((m) =>
          m.endDate != null &&
          m.endDate!.compareTo(d.todayYmd) >= 0 &&
          m.endDate!.compareTo(medsEnd) <= 0)
      .length;
  if (medsEnding > 0) {
    hits.add(InsightHit(kRuleMedsEnding, {'n': '$medsEnding', 'days': '${p.medsEndingDays}'}));
  }

  // ⑤ 连续赤字（按币种各自 streak；任一币种达标即命中——金额不跨币种相加）
  final byCurMonth = <String, Map<String, (int e, int i)>>{}; // cur → month → (支出,收入)
  for (final t in d.txns) {
    final ym = localYm(t.occurredAt); // CR-B8-001：本地月口径
    final m = byCurMonth.putIfAbsent(t.currency, () => {});
    final cur = m[ym] ?? (0, 0);
    m[ym] = (
      cur.$1 + (t.kind == 'expense' ? t.amount : 0),
      cur.$2 + (t.kind == 'income' ? t.amount : 0),
    );
  }
  final months = recentMonthKeys(month, kInsightLookbackMonths); // 旧→新
  for (final e in byCurMonth.entries) {
    var streak = 0;
    for (var i = months.length - 1; i >= 0; i--) {
      final v = e.value[months[i]];
      if (v == null) break; // 无流水的月断链
      if (v.$1 > v.$2) {
        streak++;
      } else {
        break;
      }
    }
    if (streak >= p.deficitMonths && p.deficitMonths > 0) {
      hits.add(InsightHit(
          kRuleDeficitStreak, {'n': '$streak', 'cur': e.key}));
      break; // 每规则至多一卡
    }
  }

  // ⑥ 单类支出占比（本月主导币种内）
  final domCur = _dominantCurrency(byCurMonth, month);
  if (domCur != null) {
    final catTotals = <String, int>{};
    var total = 0;
    for (final t in d.txns) {
      if (localYm(t.occurredAt) != month) continue; // CR-B8-001：本地月口径
      if (t.currency != domCur || t.kind != 'expense') continue;
      catTotals[t.categoryUuid] = (catTotals[t.categoryUuid] ?? 0) + t.amount;
      total += t.amount;
    }
    if (total > 0) {
      var topUuid = '';
      var topAmt = 0;
      for (final e in catTotals.entries) {
        if (e.value > topAmt) {
          topUuid = e.key;
          topAmt = e.value;
        }
      }
      final share = (topAmt * 100 / total).round();
      final catName = d.categories
          .where((c) => c.uuid == topUuid)
          .map((c) => c.name)
          .firstOrNull;
      if (share >= p.categorySharePercent && catName != null) {
        hits.add(InsightHit(
            kRuleCategoryShare, {'cat': catName, 'share': '$share', 'cur': domCur}));
      }
    }
  }

  return hits;
}

String? _dominantCurrency(
    Map<String, Map<String, (int, int)>> byCurMonth, String month) {
  String? dom;
  var maxE = 0;
  for (final e in byCurMonth.entries) {
    final v = e.value[month]?.$1 ?? 0;
    if (v > maxE) {
      maxE = v;
      dom = e.key;
    }
  }
  return dom;
}

/// 赤字回看窗口（月）：阈值上限 + 余量
const int kInsightLookbackMonths = 24;
