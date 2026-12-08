/// 账户格（2026-11-07 记账域重构批）：账户概览。
///
/// 净资产大数字（资产-负债）+ 资产/负债分区 + 各账户卡（名称/类型/币种/
/// 余额/本月净流入）。受账户 status 三态控制（off/hidden 不显示）。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config.dart';
import '../../../core/money.dart';
import '../../../core/theme.dart';
import '../../../core/ui.dart';
import '../../../core/design_tokens.dart';
import '../../../data/entities.dart';
import '../../../l10n/app_localizations.dart';
import '../account_providers.dart';
import 'account_detail_page.dart';

class LedgerAccountsPage extends ConsumerWidget {
  const LedgerAccountsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final accounts = ref.watch(accountsProvider).valueOrNull ?? const [];
    final balances = ref.watch(accountBalancesProvider).valueOrNull ?? {};
    final visible = accounts
        .where((a) => a.status != 'off' && a.status != 'hidden')
        .toList();

    final assets =
        visible.where((a) => (balances[a.uuid] ?? 0) >= 0).toList();
    final liabilities =
        visible.where((a) => (balances[a.uuid] ?? 0) < 0).toList();
    int net = 0;
    for (final a in visible) {
      net += balances[a.uuid] ?? 0;
    }

    return ListView(
      padding: EdgeInsets.only(bottom: listBottomPadding()),
      children: [
        // 净资产大数字
        Container(
          margin: EdgeInsets.symmetric(
              horizontal: sectionPadding(), vertical: tightGap()),
          padding: EdgeInsets.all(blockGap()),
          decoration: BoxDecoration(
            color: context.dt.secondaryContainer,
            borderRadius: BorderRadius.circular(DtRadius.card),
          ),
          child: Column(children: [
            Text(l10n.overviewNetWorth,
                style: TextStyle(
                    fontSize: 12,
                    color: context.dt.onSecondaryContainer.withValues(alpha: .72))),
            SizedBox(height: fineGap()),
            Text(
              formatCents(net),
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: net >= 0
                    ? context.dt.onSecondaryContainer
                    : context.dt.error,
                fontFeatures: kTabularNums,
              ),
            ),
          ]),
        ),
        if (assets.isNotEmpty) ...[
          _sectionLabel(context, l10n.accountsAssets),
          for (final a in assets)
            _accountCard(context, ref, l10n, a, balances[a.uuid] ?? 0),
        ],
        if (liabilities.isNotEmpty) ...[
          _sectionLabel(context, l10n.accountsLiabilities),
          for (final a in liabilities)
            _accountCard(context, ref, l10n, a, balances[a.uuid] ?? 0),
        ],
      ],
    );
  }

  Widget _sectionLabel(BuildContext context, String text) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          sectionPadding() + 4, blockGap(), sectionPadding() + 4, tightGap()),
      child: Text(text,
          style: TextStyle(
              fontSize: fontSizeSm(), fontWeight: FontWeight.w600)),
    );
  }

  Widget _accountCard(BuildContext context, WidgetRef ref,
      AppLocalizations l10n, AccountEntry a, int balance) {
    final icon = switch (a.kind) {
      'savings' => Icons.account_balance,
      'credit' => Icons.credit_card,
      'virtual' => Icons.wallet_outlined,
      'counterparty' => Icons.swap_horiz,
      _ => Icons.account_balance_wallet,
    };
    return RecordCard(
      child: ListTile(
        leading: CircleAvatar(child: Icon(icon, size: iconSizeMd())),
        title: Text(a.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${currencySymbol(a.currency)} · ${_kindLabel(l10n, a.kind)}',
          style: textCaption(context),
        ),
        trailing: Text(
          '${balance >= 0 ? '' : '-'}${currencySymbol(a.currency)}${formatCents(balance.abs())}',
          style: TextStyle(
            fontSize: fontSizeLg(),
            fontWeight: FontWeight.w600,
            color: balance < 0 ? context.dt.error : null,
            fontFeatures: kTabularNums,
          ),
        ),
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => AccountDetailPage(accountUuid: a.uuid))),
      ),
    );
  }

  String _kindLabel(AppLocalizations l10n, String kind) => switch (kind) {
        'savings' => l10n.kindSavings,
        'credit' => l10n.kindCredit,
        'virtual' => l10n.kindVirtualWallet,
        'counterparty' => l10n.kindCounterparty,
        _ => kind,
      };
}
