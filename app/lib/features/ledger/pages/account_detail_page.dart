import '../../../data/entities.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config.dart';
import '../../../core/money.dart';
import '../../../data/account_dao.dart';
import '../../../l10n/app_localizations.dart';
import '../account_providers.dart';
import '../account_dialog.dart';
import '../account_ui.dart';
import '../txn_detail_sheet.dart';
import '../../../core/theme.dart';
import '../../../core/ui.dart';

/// 账户详情页（待办池 #2b，2026-09-04）：
/// 管理页账户卡片点击进入——期初/当前余额 + 该账户逐笔流水（含转入侧），逐笔可点看详情。
/// 编辑入口在 AppBar（原卡片点击即编辑改为进详情页）。
class AccountDetailPage extends ConsumerWidget {
  const AccountDetailPage({super.key, required this.accountUuid});

  final String accountUuid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final accounts = ref.watch(accountsProvider).valueOrNull ?? const [];
    final account = accounts.where((a) => a.uuid == accountUuid).firstOrNull;
    if (account == null) {
      // 账户被软删：列表流已不含，直接退页面壳
      return Scaffold(appBar: AppBar(), body: const SizedBox.shrink());
    }
    final txns =
        ref.watch(accountTxnsProvider(accountUuid)).valueOrNull ?? const [];
    final balance = ref.watch(accountBalanceProvider(accountUuid)).valueOrNull;
    final initial = _initialCents(txns);
    final balances = ref.watch(accountBalancesAtProvider).valueOrNull;
    final symbol = currencySymbol(account.currency);

    return Scaffold(
      appBar: AppBar(
        title: Text(account.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: l10n.accountEdit,
            onPressed: () => showAccountDialog(context, ref, existing: account),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.only(bottom: listBottomPadding()),
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
                sectionPadding(), rowGap(), sectionPadding(), fineGap()),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(accountKindIcon(account.kind), size: iconSizeMd(), color: context.tokens.textTertiary),
                    SizedBox(width: tightGap()),
                    // 长机构名窄屏截断（2026-09-29 交互态批实锚：裸 Text 在
                    // Row 里无界，390px 溢出 279px）
                    Flexible(
                      child: Text(
                        '${accountKindLabel(l10n, account.kind)} · ${account.currency}'
                        '${account.institution != null && account.institution!.isNotEmpty ? ' · ${account.institution}' : ''}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textCaption(context),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: rowGap()),
                Row(
                  children: [
                    Expanded(
                      child: _balanceCard(context,
                          l10n.setInitialBalance,
                          '$symbol${formatCents(initial)}'),
                    ),
                    SizedBox(width: formGap()),
                    Expanded(
                      child: _balanceCard(context, l10n.currentBalanceLabel,
                          '$symbol${formatCents(balance ?? 0)}'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
                sectionPadding(), blockGap(), sectionPadding(), fineGap()),
            child: Text(l10n.accountTxns,
                style:  TextStyle(
                    fontWeight: FontWeight.w600, color: context.tokens.textTertiary)),
          ),
          if (txns.isEmpty)
            EmptyState(icon: Icons.receipt_long, message: l10n.accountTxnsEmpty)
          else
            for (final t in txns)
              _txnRow(context, ref, t, account, accounts, balances),
        ],
      ),
    );
  }

  /// 期初余额 = 该账户 kInitialNote 调整流水的带符号和（正=adjust_in 负=adjust_out）
  int _initialCents(List<TransactionEntry> txns) {
    var sum = 0;
    for (final t in txns) {
      if (t.note == AccountDao.kInitialNote && t.accountUuid == accountUuid) {
        sum += t.kind == 'adjust_in' ? t.amount : -t.amount;
      }
    }
    return sum;
  }

  Widget _balanceCard(BuildContext context, String label, String value) {
    return Container(
      padding: EdgeInsets.all(sectionPadding()),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(radiusSm()),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: textCaption(context)),
          SizedBox(height: fineGap()),
          Text(value,
              style:  TextStyle(
                  fontSize: fontSizeLg(), fontWeight: FontWeight.w600, fontFeatures: kTabularNums)),
        ],
      ),
    );
  }

  Widget _txnRow(
    BuildContext context,
    WidgetRef ref,
    TransactionEntry t,
    AccountEntry account,
    List<AccountEntry> accounts,
    Map<({String uuid, String accountUuid}), int>? balances,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final isTransfer = t.kind == 'transfer_out';
    final isAdjust = t.kind == 'adjust_in' || t.kind == 'adjust_out';
    final isInitial = isAdjust && t.note == AccountDao.kInitialNote;
    // 转入侧：本行是别的账户转进本账户
    final isInflow = t.transferToAccountUuid == account.uuid;
    final fromName =
        accounts.where((a) => a.uuid == t.accountUuid).firstOrNull?.name;
    final toName =
        accounts.where((a) => a.uuid == t.transferToAccountUuid).firstOrNull?.name;
    final local = DateTime.parse(t.occurredAt).toLocal();
    // 本账户侧的时点余额（含本笔）
    final sideBalance = balanceAtOf(balances, t.uuid, account.uuid);
    final sideSymbol = symbolOfSide(t, isInflow, account, accounts);

    final TxnVisual v;
    if (isInflow) {
      v = (
        title: l10n.fromAccountLine(fromName ?? '?'),
        leadingIcon: Icons.swap_horiz,
        trailingText:
            '+$sideSymbol${formatCents(t.transferToAmount ?? t.amount)}',
        trailingColor: context.tokens.success,
      );
    } else if (isTransfer) {
      v = transferTxnVisual(context, t, l10n.transferToLine(toName ?? '?'));
    } else if (isAdjust) {
      v = adjustTxnVisual(context, l10n, t, isInitial: isInitial);
    } else {
      v = incomeExpenseTxnVisual(
          context,
          t,
          t.note == null || t.note!.isEmpty
              ? (t.kind == 'income' ? l10n.kindIncome : l10n.kindExpense)
              : '${t.note}');
    }
    final title = v.title;
    final trailingText = v.trailingText;
    final trailingColor = v.trailingColor;
    final leadingIcon = v.leadingIcon;

    return AmountListRow(
      leading: CircleAvatar(
        radius: txnAvatarRadius(),
        child: Icon(leadingIcon, size: iconSizeMd()),
      ),
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '${local.month}/${local.day} ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}'
        '${sideBalance != null ? '　${l10n.balanceInline('$sideSymbol${formatCents(sideBalance)}')}' : ''}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: textCaption(context),
      ),
      // 行结构治本（2026-10-02）：ListTile→显式 Row+Expanded（同 ledger_home，
      // 窄屏×字体缩放 trailing 出屏实锚）
      trailingText: trailingText,
      trailingStyle: TextStyle(
        fontSize: fontSizeLg(),
        fontWeight: FontWeight.w600,
        color: trailingColor,
        fontFeatures: kTabularNums,
      ),
      onTap: () => showTxnDetailSheet(context, t),
    );
  }

  /// 本账户侧的金额符号：转入侧按到账币种（=本账户币种），其余按流水币种
  String symbolOfSide(TransactionEntry t, bool isInflow, AccountEntry account,
      List<AccountEntry> accounts) {
    if (isInflow) return currencySymbol(account.currency);
    return currencySymbol(t.currency);
  }
}


