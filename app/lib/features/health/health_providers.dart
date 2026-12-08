/// 健康域共享件：数据流 providers + 显示名/单位助手 + DateChip（四视图与跨域引用方共用）。
// （2026-09-18 质量清洗批：自 health_page.dart 拆出，纯移动零行为变化）
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/theme.dart';
import '../../core/time.dart';
import '../../data/health_dao.dart';
import '../../l10n/app_localizations.dart';
import '../ledger/providers.dart' show dbProvider;

/// 知情同意态（false=未同意，进域只看得到门页，不建任何数据）
final healthConsentProvider = FutureProvider<bool>(
    (ref) async => await ref.watch(dbProvider).getMeta('health_consent') == '1');

/// 就诊记录流（Riverpod 管理订阅——vault 切片实锚：裸流在测试环境挂死）
final healthVisitsProvider = StreamProvider<List<HealthVisitEntry>>(
    (ref) => ref.watch(dbProvider).healthDao.watchEntries());

/// 体检指标流
final healthMetricsProvider = StreamProvider<List<HealthMetricEntry>>(
    (ref) => ref.watch(dbProvider).healthDao.watchMetrics());

/// 指标类型显示名（预置→l10n；**字典重命名跟随**：非预置 id 查 names 映射；
/// 兜底原样——开放字符串语义）
String metricTypeLabel(String? t, AppLocalizations l10n, [Map<String, String>? names]) {
  if (t == null) return l10n.metricAll;
  return switch (t) {
    'bp' => names?['bp'] ?? l10n.metricTypeBp,
    'glucose' => names?['glucose'] ?? l10n.metricTypeGlucose,
    'weight' => names?['weight'] ?? l10n.metricTypeWeight,
    'height' => names?['height'] ?? l10n.metricTypeHeight,
    'hr' => names?['hr'] ?? l10n.metricTypeHr,
    'temp' => names?['temp'] ?? l10n.metricTypeTemp,
    _ => names?[t] ?? t,
  };
}

/// 预置类型默认单位（展示层拼接，value 仍自由文本）；自定义/null=无
String? metricUnitLabel(String? t, AppLocalizations l10n) => switch (t) {
      'bp' => l10n.metricUnitBp,
      'glucose' => l10n.metricUnitGlucose,
      'weight' => l10n.metricUnitWeight,
      'height' => l10n.metricUnitHeight,
      'hr' => l10n.metricUnitHr,
      'temp' => l10n.metricUnitTemp,
      _ => null,
    };

String valueWithUnit(String value, String? type, AppLocalizations l10n) {
  final u = metricUnitLabel(type, l10n);
  return u == null ? value : '$value $u';
}

/// 条目日期列（长期数据跨年——完整年月日：年份小字 + 月日大字；
/// FittedBox 防列表行高约束下溢出）
class DateChip extends StatelessWidget {
  const DateChip(this.ymd, {super.key, this.tokens});

  final String ymd;
  final DesignTokens? tokens;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: visitDateChipWidth(),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(ymd.substring(0, 4),
                style: TextStyle(
                    fontSize: fontSizeXs(),
                    color: (tokens ?? context.tokens).textTertiary)),
            Text(ymd.substring(5),
                style: TextStyle(
                    fontSize: fontSizeLg(),
                    fontWeight: FontWeight.w600,
                    fontFeatures: kTabularNums)),
          ],
        ),
      ),
    );
  }
}

/// 用药计划流（依赖"今天"——供应端每帧重算排序）
final healthMedsProvider = StreamProvider<List<HealthMedicationEntry>>((ref) {
  final today = localYmd(DateTime.now()); // CR-B4-007：日期出口收敛 core/time
  return ref.watch(dbProvider).healthDao.watchMedications(today);
});

/// 检查记录流
final healthExamsProvider = StreamProvider<List<HealthExamEntry>>(
    (ref) => ref.watch(dbProvider).healthDao.watchExams());

/// 检查类型显示名
String examKindLabel(String kind, AppLocalizations l10n, [Map<String, String>? names]) =>
    switch (kind) {
      'exam' => names?['exam'] ?? l10n.examKindExam,
      'blood' => names?['blood'] ?? l10n.examKindBlood,
      'imaging' => names?['imaging'] ?? l10n.examKindImaging,
      'other' => names?['other'] ?? l10n.examKindOther,
      _ => names?[kind] ?? kind, // 自定义/已重命名跟随字典；兜底原样
    };

/// 健康域格 id（件⑤·id 语义：重排/增删后 index 漂移，一律字符串 id；
/// 2026-10-16 2c 就医拆 tab：care（混排档案）拆 visits+exams 两格——
/// 旧布局含 care 的 order/off 自动失效（applyTabs 滤未知 id+新格补尾））
const kHealthTabIds = ['meds', 'metrics', 'visits', 'exams'];

/// 健康域当前格（件⑤ 改 id 语义——布局显隐/排序后 index 不再稳定；
/// 消费方 switch id 字符串：'meds'/'metrics'/'visits'/'exams'）
final healthSegProvider = StateProvider<String>((ref) => 'meds');
