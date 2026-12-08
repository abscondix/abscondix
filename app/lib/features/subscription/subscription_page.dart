/// 订阅管理页（2026-09-14 功能池一队）：从流水识别周期扣款 → 月/年均总览
/// → 一键转订阅物品（复用物品域续费提醒 premium/grace，见保单批）。
library;

import '../../core/errors.dart' show AppException;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/money.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../l10n/app_localizations.dart';
import '../items/providers.dart'
    show itemCategoriesProvider, itemDaoProvider, itemKindsProvider;
import '../settings/layout_prefs.dart' show prefsDaoProvider;
import 'providers.dart';
import 'subscription_engine.dart';

class SubscriptionPage extends ConsumerWidget {
  const SubscriptionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final subs = ref.watch(subscriptionsProvider).valueOrNull ?? const [];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.subTitle)),
      body: subs.isEmpty
          ? EmptyState(
              icon: Icons.subscriptions_outlined,
              message: l10n.subEmpty,
              actionLabel: l10n.done,
              onAction: () => Navigator.of(context).maybePop(),
            )
          : ListView(
              children: [
                _totalsCard(context, l10n, subs),
                for (final s in subs) _row(context, ref, l10n, s),
                Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: sectionPadding(), vertical: formGap()),
                  child: Text(l10n.subEmptyHint,
                      style: textCaption(context)),
                ),
                SizedBox(height: pageBottomPad()),
              ],
            ),
    );
  }

  Widget _totalsCard(
      BuildContext context, AppLocalizations l10n, List<SubscriptionCandidate> subs) {
    final monthly = subs.fold<int>(0, (s, e) => s + e.monthlyCostCents);
    return Card(
      margin: EdgeInsets.fromLTRB(sectionPadding(), rowGap(), sectionPadding(), fineGap()),
      child: Padding(
        padding: EdgeInsets.all(sectionPadding()),
        child: Row(children: [
          Expanded(
            child: _metric(context, l10n.subMonthlyTotal, formatCents(monthly),
                color: context.tokens.dangerBright),
          ),
          SizedBox(width: formGap()),
          Expanded(
            child: _metric(context, l10n.subYearlyTotal, formatCents(monthly * 12),
                color: context.tokens.textSecondary),
          ),
        ]),
      ),
    );
  }

  Widget _metric(BuildContext context, String label, String value, {Color? color}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label,
          style: textCaption(context)),
      SizedBox(height: fineGap() / 2),
      Text('¥$value',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
              fontSize: fontSizeTitle(),
              fontWeight: FontWeight.w600,
              fontFeatures: kTabularNums,
              color: color)),
    ]);
  }

  Widget _row(BuildContext context, WidgetRef ref, AppLocalizations l10n,
      SubscriptionCandidate s) {
    final cycleLabel = switch (s.cycle) {
      'monthly' => l10n.subCycleMonthly,
      'quarterly' => l10n.subCycleQuarterly,
      _ => l10n.subCycleYearly,
    };
    return ListTile(
      leading:  Icon(Icons.autorenew, size: fontSizeTitle()),
      title: Text(s.note, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
          '$cycleLabel · ${currencySymbol(s.currency)}${formatCents(s.amountCents)} · '
          '${l10n.subLastCharge(s.lastChargeYmd)} · '
          '${l10n.subNextExpected(s.nextExpectedYmd)} · '
          '${l10n.subChargeCount(s.count.toString())}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style:  TextStyle(fontSize: fontSizeSm())),
      trailing: IconButton(
        icon:  Icon(Icons.more_vert, size: fontSizeTitle()),
        onPressed: () => _actions(context, ref, l10n, s),
      ),
    );
  }

  Future<void> _actions(BuildContext context, WidgetRef ref,
      AppLocalizations l10n, SubscriptionCandidate s) async {
    final action = await showActionSheet<String>(
      context,
      actions: [
        ('toItem', Icons.inventory_2_outlined, l10n.subToItem, danger: false),
        ('ignore', Icons.visibility_off_outlined, l10n.subIgnore, danger: false),
      ],
    );
    if (action == null || !context.mounted) return;
    if (action == 'ignore') {
      // 审查 CR-B9-007：先 await 加载完成再合并——旧实现 Future 未完成时
      // 以空集覆盖写回，历史忽略键丢失（同步后已忽略订阅重现）
      final current = await ref.read(subDismissedProvider.future);
      await dismissSubscription(ref.read(prefsDaoProvider), current, s.key);
      ref.invalidate(subDismissedProvider);
      return;
    }
    // 转为订阅物品：virtual kind 下 find-or-create「订阅」分类（续费提醒复用）
    try {
      final cats = ref.read(itemCategoriesProvider).valueOrNull ?? const [];
      var target = cats
          .where((c) => c.kind == 'virtual' && c.name == l10n.subTitle)
          .firstOrNull;
      if (target == null) {
        final dao = ref.read(itemDaoProvider);
        final kinds = ref.read(itemKindsProvider).valueOrNull ?? const {'physical', 'virtual'};
        if (!kinds.contains('virtual')) {
          await dao.insertItemCategory(kind: 'virtual', name: l10n.defaultCategoryName);
          ref.invalidate(itemKindsProvider);
        }
        await dao.insertItemCategory(kind: 'virtual', name: l10n.subTitle);
        ref.invalidate(itemCategoriesProvider);
        final fresh = await ref.read(itemCategoriesProvider.future);
        target = fresh
            .where((c) => c.kind == 'virtual' && c.name == l10n.subTitle)
            .firstOrNull;
      }
      if (target == null) throw AppException('sub_category_create_failed'); // 2026-12-06 code 化
      await ref.read(itemDaoProvider).insertItem(
            kind: 'virtual',
            name: s.note,
            categoryUuid: target.uuid,
            issuer: s.note,
            priceCents: s.amountCents,
            validUntil: s.nextExpectedYmd,
            autoRenew: true,
            note: l10n.subTitle,
          );
      ref.invalidate(itemCategoriesProvider);
      if (context.mounted) {
        showAppSnackBar(context, message: l10n.subCreated);
      }
    } catch (e) {
      if (context.mounted) {
        showAppSnackBar(context, message: '$e', isError: true);
      }
    }
  }
}
