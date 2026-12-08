/// 健康录入入口：Quick Capture 四类型选择 → 各域表单直开。
// （2026-09-18 质量清洗批：自 health_page.dart 拆出，纯移动零行为变化）
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/ui.dart';
import '../../l10n/app_localizations.dart';
import '../ledger/providers.dart' show dbProvider;
import 'visits_view.dart';
import 'metrics_view.dart';
import 'meds_view.dart';
import 'exams_view.dart';

/// 健康快捷录入（Quick Capture 抽提 2026-09-18）：四类型选择 sheet → 对应表单。
/// 同意门（PIPL 单独同意）：未同意不建任何数据——入口本就不渲染（角标隐藏），
/// 此处守卫为纵深防御，静默返回。
Future<void> showHealthCapturePicker(BuildContext context, WidgetRef ref) async {
  final consented =
      await ref.read(dbProvider).getMeta('health_consent') == '1';
  if (!consented || !context.mounted) return;
  final l10n = AppLocalizations.of(context)!;
  final type = await showActionSheet<int>(context, actions: [
    (0, Icons.local_hospital_outlined, l10n.quickCaptureHealthVisit, danger: false),
    (1, Icons.show_chart_outlined, l10n.quickCaptureHealthMetric, danger: false),
    (2, Icons.medication_outlined, l10n.quickCaptureHealthMed, danger: false),
    (3, Icons.assignment_outlined, l10n.quickCaptureHealthExam, danger: false),
  ]);
  if (type == null || !context.mounted) return;
  switch (type) {
    case 1:
      showMetricFormDialog(context);
    case 2:
      showMedFormDialog(context);
    case 3:
      showExamFormDialog(context);
    default:
      showVisitFormDialog(context);
  }
}
