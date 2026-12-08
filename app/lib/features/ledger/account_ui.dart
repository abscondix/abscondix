/// 账户/流水展示件（M2 UI 公共件）：账户种类图标与显示名、流水行视觉
/// （转账/调整/收支三件）——accounts_section 与 account_detail_page、
/// account_detail_page 与 ledger_home_page 的逐字副本合一。
library;

import 'package:flutter/material.dart';

import '../../core/money.dart';
import '../../core/theme.dart';
import '../../data/entities.dart';
import '../../l10n/app_localizations.dart';

/// 账户种类图标
IconData accountKindIcon(String kind) => switch (kind) {
      'savings' => Icons.savings_outlined,
      'credit' => Icons.credit_card,
      'virtual' => Icons.account_balance_wallet_outlined,
      _ => Icons.account_balance_outlined,
    };

/// 账户种类显示名（未知识别=原样透传，开放字符串语义）
String accountKindLabel(AppLocalizations l10n, String kind) => switch (kind) {
      'savings' => l10n.kindSavings,
      'credit' => l10n.kindCredit,
      'virtual' => l10n.kindVirtualWallet,
      _ => kind,
    };

/// 流水行视觉四元组（title/leadingIcon/trailingText/trailingColor）
typedef TxnVisual = ({
  String title,
  IconData leadingIcon,
  String trailingText,
  Color trailingColor,
});

/// 转账行（转出侧）：swap 图标 + 负号金额 + info 色
TxnVisual transferTxnVisual(
        BuildContext context, TransactionEntry t, String title) =>
    (
      title: title,
      leadingIcon: Icons.swap_horiz,
      trailingText: '-${currencySymbol(t.currency)}${formatCents(t.amount)}',
      trailingColor: context.tokens.info,
    );

/// 期初/调整行：[isInitial] 区分期初（flag）与手工调整（tune）；notice 色
TxnVisual adjustTxnVisual(BuildContext context, AppLocalizations l10n,
        TransactionEntry t, {required bool isInitial}) =>
    (
      title: isInitial ? l10n.initialBalanceRow : l10n.balanceAdjustRow,
      leadingIcon: isInitial ? Icons.flag_outlined : Icons.tune,
      trailingText:
          '${t.kind == 'adjust_in' ? '+' : '-'}${currencySymbol(t.currency)}${formatCents(t.amount)}',
      trailingColor: context.tokens.notice,
    );

/// 普通收支行：分类图标 + 红绿尾注（2026-10-02 真机实锚：浅色主题必须 danger/
/// success 实色，禁用 textOnAccent）
TxnVisual incomeExpenseTxnVisual(
        BuildContext context, TransactionEntry t, String title) =>
    (
      title: title,
      leadingIcon: Icons.category_outlined,
      trailingText:
          '${t.kind == 'expense' ? '-' : '+'}${currencySymbol(t.currency)}${formatCents(t.amount)}',
      trailingColor:
          t.kind == 'income' ? context.tokens.success : context.tokens.danger,
    );
