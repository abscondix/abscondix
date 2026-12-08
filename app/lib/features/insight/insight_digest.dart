/// 洞察摘要卡（2026-10-12 批：DashboardPage 撤销——洞察命中卡迁事务域
/// 今日视图摘要区；渲染/文案逻辑自 dashboard_page 平移公共化）
library;

import 'dart:convert' show jsonDecode;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../ledger/providers.dart' show dbProvider;
import 'insight_section.dart' show insightEnabledProvider;

/// 洞察卡（P4.2）：rule_id + params → 展示层 l10n；仅本地路由不同步
final insightCardsProvider =
    StreamProvider<List<Map<String, Object?>>>((ref) {
  return ref.watch(dbProvider).rs.watch('insight_cards').map(
      (rows) => [for (final j in rows) if (j['deleted'] != true) j]);
});

/// rule_id + params JSON → 本地化文案（未识别规则不渲染内容）
String insightCardText(AppLocalizations l10n, String ruleId, String? paramsJson) {
  Map<String, String> p = const {};
  if (paramsJson != null && paramsJson.isNotEmpty) {
    try {
      p = Map<String, String>.from(
          jsonDecode(paramsJson) as Map); // params 值均为字符串字面量
    } catch (_) {}
  }
  String v(String k, [String d = '']) => p[k] ?? d;
  return switch (ruleId) {
    'deficit_streak' => l10n.insRuleDeficit(v('n'), v('cur')),
    'category_share' => l10n.insRuleShare(v('cat'), v('share')),
    'warranty_soon' => l10n.insRuleWarranty(v('n')),
    'borrow_overdue' => l10n.insRuleBorrow(v('n')),
    'schedule_pile' => l10n.insRulePile(v('n')),
    'meds_ending' => l10n.insRuleMeds(v('n'), v('days')),
    _ => '',
  };
}

/// 今日视图洞察摘要区：开关关/无命中=零渲染（零打扰）
class InsightDigest extends ConsumerWidget {
  const InsightDigest({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final enabled = ref.watch(insightEnabledProvider).valueOrNull ?? false;
    if (!enabled) return const SizedBox.shrink();
    final cards = ref.watch(insightCardsProvider).valueOrNull ?? const [];
    if (cards.isEmpty) return const SizedBox.shrink();
    final tokens = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final c in cards)
          Container(
            margin: EdgeInsets.only(bottom: fineGap()),
            padding: EdgeInsets.all(rowGap()),
            decoration: BoxDecoration(
              color: tokens.surfaceSunken,
              borderRadius: BorderRadius.circular(kRadiusCard),
            ),
            child: Row(
              children: [
                Icon(Icons.lightbulb_outline,
                    size: fontSizeTitle(), color: tokens.notice),
                SizedBox(width: formGap()),
                Expanded(
                    child: Text(
                  insightCardText(l10n, c['rule_id'] as String? ?? '',
                      c['params_json'] as String?),
                  style: textBody(context),
                )),
              ],
            ),
          ),
      ],
    );
  }
}
