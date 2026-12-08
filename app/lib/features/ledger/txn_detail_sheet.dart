import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/money.dart';
import '../../data/account_dao.dart';
import '../../data/entities.dart';
import '../../l10n/app_localizations.dart';
import 'account_providers.dart';
import 'providers.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';

/// 打开流水详情底部弹层（待办池 #2，2026-09-04）：
/// 明细行点击 → 完整字段（类型/分类/金额/账户/时点余额/转入方/汇率/币种/备注/标签/时间/uuid）
/// + 删除入口（软删 + 撤销可逆，与列表划删同语义）。
Future<void> showTxnDetailSheet(BuildContext context, TransactionEntry txn) {
  // 批2（2026-10-17）：容器规格统一 showDtSheet（拖把/背景/顶角单源）
  //（2026-11-12 全屏铺开批⑨：查看型详情全屏——无输入，guard 空挂直关；
  //  内容自带「流水详情」标题行——壳 AppBar 不重复标题只留 ×）
  return showDtSheet<void>(
    context: context,
    fullscreen: true,
    fullscreenTitle: '',
    onWillClose: FormCloseGuard().intercept,
    builder: (_) => _TxnDetailSheet(txn: txn),
  );
}

class _TxnDetailSheet extends ConsumerWidget {
  const _TxnDetailSheet({required this.txn});

  final TransactionEntry txn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final accounts = ref.watch(accountsProvider).valueOrNull ?? const [];
    final cats = ref.watch(categoriesProvider).valueOrNull ?? const [];
    final accountName =
        accounts.where((a) => a.uuid == txn.accountUuid).firstOrNull?.name;
    final toAccount =
        accounts.where((a) => a.uuid == txn.transferToAccountUuid).firstOrNull;
    final catName =
        cats.where((c) => c.uuid == txn.categoryUuid).firstOrNull?.name;
    // 成员名（2026-12-06 成员批）：member_uuid → members 表名；miss=不显示行
    final memberName = txn.memberUuid == null
        ? null
        : (ref.watch(membersProvider).valueOrNull ?? const [])
            .where((m) => m.uuid == txn.memberUuid)
            .firstOrNull
            ?.name;
    // 时点余额（该笔扣完后）：与明细行副标题同口径（批量 map，待办池 #4）
    final balanceAfter = txn.accountUuid == null
        ? null
        : balanceAtOf(ref.watch(accountBalancesAtProvider).valueOrNull, txn.uuid,
            txn.accountUuid!);

    final isTransfer = txn.kind == 'transfer_out';
    final isAdjust = txn.kind == 'adjust_in' || txn.kind == 'adjust_out';
    final isInitial = isAdjust && txn.note == AccountDao.kInitialNote;
    final isExpense = txn.kind == 'expense';
    final fromSymbol = currencySymbol(txn.currency);

    final String kindLabel = switch (txn.kind) {
      'expense' => l10n.kindExpense,
      'income' => l10n.kindIncome,
      'transfer_out' => l10n.kindTransferRow,
      'adjust_in' || 'adjust_out' =>
        isInitial ? l10n.initialBalanceRow : l10n.balanceAdjustRow,
      _ => txn.kind,
    };
    final String sign = isTransfer || isExpense
        ? '-'
        : (txn.kind == 'income' || txn.kind == 'adjust_in' ? '+' : '-');
    final rate = txn.transferRateX10000 ?? fxRateScale();
    final toSymbol = currencySymbol(toAccount?.currency ?? txn.currency);

    final rows = <(String, String)>[
      (l10n.detailKind, kindLabel),
      if (!isTransfer && !isAdjust)
        (l10n.detailCategory, catName ?? '—'),
      (l10n.detailAmount,
          '$sign$fromSymbol${formatCents(txn.amount)}'),
      if (accountName != null) (l10n.detailAccount, accountName),
      if (balanceAfter != null)
        (l10n.detailBalanceAfter, '$fromSymbol${formatCents(balanceAfter)}'),
      if (isTransfer) ...[
        (l10n.detailTransferTo, toAccount?.name ?? '—'),
        (
          l10n.detailReceived,
          '$toSymbol${formatCents(txn.transferToAmount ?? txn.amount)}'
        ),
        if (rate != fxRateScale())
          (
            l10n.detailRate,
            l10n.rateOneTo(
                fromSymbol, (rate / fxRateScale()).toStringAsFixed(4), toSymbol)
          ),
      ],
      (l10n.detailCurrency, txn.currency),
      if (memberName != null) (l10n.memberPicker, memberName),
      (l10n.detailNote, _noteText(l10n)),
      if (_tagsText() != null) (l10n.detailTags, _tagsText()!),
      (l10n.detailOccurredAt, _fmtLocal(txn.occurredAt)),
      (l10n.detailCreatedAt, _fmtLocal(txn.createdAt)),
      (l10n.detailUuid, txn.uuid),
    ];

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            sectionPadding(), rowGap(), sectionPadding(), blockGap()),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.txnDetailTitle,
                style:  TextStyle(
                    fontSize: fontSizeLg(), fontWeight: FontWeight.w600)),
            SizedBox(height: rowGap()),
            for (final (label, value) in rows) _row(context, label, value),
            SizedBox(height: blockGap()),
            FilledButton.tonalIcon(
              style: FilledButton.styleFrom(
                  foregroundColor: context.tokens.dangerBright),
              onPressed: () async {
                final dao = ref.read(daoProvider);
                await dao.softDeleteTransaction(txn.uuid);
                if (!context.mounted) return;
                Navigator.pop(context);
                // 撤销入口移到管理页回收站（2026-09-04 用户需求）
                showAppSnackBar(context, message: l10n.movedToTrash);
              },
              icon: const Icon(Icons.delete_outline, size: 18),
              label: Text(l10n.detailDelete),
            ),
          ],
        ),
      ),
    );
  }

  String _noteText(AppLocalizations l10n) {
    final n = txn.note;
    if (n == null || n.trim().isEmpty) return l10n.noNote;
    return n;
  }

  String? _tagsText() {
    final raw = txn.tags;
    if (raw == null || raw.isEmpty) return null;
    try {
      final list = jsonDecode(raw);
      if (list is List && list.every((e) => e is String)) {
        return list.join(' · ');
      }
    } catch (_) {}
    return raw;
  }

  String _fmtLocal(String utcIso) {
    final d = DateTime.parse(utcIso).toLocal();
    String p2(int v) => v.toString().padLeft(2, '0');
    return '${d.year}-${p2(d.month)}-${p2(d.day)} '
        '${p2(d.hour)}:${p2(d.minute)}:${p2(d.second)}';
  }

  Widget _row(BuildContext context, String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: formGap()),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: detailLabelWidth(),
            child: Text(label,
                style: TextStyle(
                    fontSize: fontSizeBase(), color: context.tokens.textTertiary)),
          ),
          Expanded(
            child: Text(value,
                style:  TextStyle(fontSize: fontSizeBase(), fontFeatures: kTabularNums)),
          ),
        ],
      ),
    );
  }
}
