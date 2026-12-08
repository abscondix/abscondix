import '../../data/entities.dart';

import 'package:flutter/material.dart';

import '../../core/config.dart';
import '../../core/ui.dart';
import '../../../l10n/app_localizations.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/money.dart';
import 'account_dialog.dart';
import 'account_ui.dart';
import 'account_providers.dart';
import 'pages/account_detail_page.dart';
import '../../core/theme.dart';

/// 管理页的账户区块（spec-currency-accounts.md 切片1）：
/// 多币种资金容器（储蓄/信用/虚拟钱包），余额由流水推导（含期初调整）。
/// 待办池 #2b：卡片点击进入账户详情页（编辑入口在详情页 AppBar）。
class AccountsSection extends ConsumerWidget {
  const AccountsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final accounts = ref.watch(accountsProvider).valueOrNull ?? const [];

    // UI 重构二期批1 收尾（2026-10-17）：块内文字头收敛为 ManageGroupCard
    // 卡头（区页 _subHeader 双层头同步撤）；外层水平 padding 由卡统一
    return ManageGroupCard(
      title: l10n.sectionAccounts,
      children: [
        for (final a in accounts) _AccountTile(account: a),
        AppListTile(
          icon: Icons.add,
          title: l10n.accountNew,
          iconSize: iconSizeMd(),
          dense: true,
          onTap: () => showAccountDialog(context, ref),
        ),
      ],
    );
  }
}

class _AccountTile extends ConsumerWidget {
  const _AccountTile({required this.account});

  final AccountEntry account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    // CR-A3-004：全量 map 一次查（替代每行 family 订阅的全表遍历/解密）
    final balances = ref.watch(accountBalancesProvider).valueOrNull;
    final balance = balances?[account.uuid] ?? 0;
    final symbol = currencySymbol(account.currency);
    return AmountListRow(
      dense: true,
      leading: Icon(
        accountKindIcon(account.kind),
        size: 20,
        color: context.tokens.textTertiary,
      ),
      title: Text(account.name +
          (account.status == 'hidden' ? '（${l10n.accHidden}）' : '')),
      subtitle: Text(
        '${accountKindLabel(l10n, account.kind)} · ${account.currency}'
        '${account.institution != null && account.institution!.isNotEmpty ? ' · ${account.institution}' : ''}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: fontSizeSm()),
      ),
      // 行结构治本（2026-10-02）：ListTile→显式 Row+Expanded（余额 trailing
      // 与流水行同族出屏风险；限宽逻辑内置于 AmountListRow）
      trailingText: '$symbol${formatCents(balance)}'
          '${account.status == 'off' ? ' · ${l10n.bookClosed}' : ''}',
      trailingStyle: TextStyle(
        fontSize: fontSizeBase(),
        fontWeight: FontWeight.w600,
        fontFeatures: kTabularNums,
      ),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => AccountDetailPage(accountUuid: account.uuid),
        ),
      ),
    );
  }
}
