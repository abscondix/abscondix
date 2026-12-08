/// 预期项详情弹层（2026-11-07 预算格批）。
/// spec：docs/spec/spec-ledger-forecast.md §6.2/§10——详情字段 + 「记一笔」
/// 转记账（预填表单，确认才落账——预期态隔离律）+ 编辑 + 删除（软删）。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/money.dart';
import '../../core/time.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../data/forecast_dao.dart';
import '../../l10n/app_localizations.dart';
import 'account_providers.dart' show accountsProvider;
import 'add_transaction_sheet.dart' show showAddTransactionSheet;
import 'forecast_form.dart' show showForecastFormDialog;
import 'providers.dart' show categoriesProvider, dbProvider;

Future<void> showForecastDetailSheet(BuildContext context, ForecastEntry e) {
  //（2026-11-12 全屏铺开批⑨：查看型详情全屏；内容自带标题——壳不重复）
  return showDtSheet<void>(
    context: context,
    fullscreen: true,
    fullscreenTitle: '',
    onWillClose: FormCloseGuard().intercept,
    builder: (_) => _ForecastDetailSheet(entry: e),
  );
}

class _ForecastDetailSheet extends ConsumerWidget {
  const _ForecastDetailSheet({required this.entry});

  final ForecastEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final accounts = ref.watch(accountsProvider).valueOrNull ?? const [];
    final cats = ref.watch(categoriesProvider).valueOrNull ?? const [];
    final accountName =
        accounts.where((a) => a.uuid == entry.accountUuid).firstOrNull?.name;
    final cat =
        cats.where((c) => c.uuid == entry.categoryUuid).firstOrNull;
    final today = todayYmd();
    final expired = entry.repeat == 'none'
        ? entry.expectedDate.compareTo(today) < 0
        : (entry.repeatUntil != null &&
            entry.repeatUntil!.compareTo(today) < 0);
    // 循环项下一期（从今天起的首个发生日）
    String? next;
    if (entry.repeat != 'none' && !expired) {
      final occ = ForecastDao.occurrencesInRange(
        expectedDate: entry.expectedDate,
        repeat: entry.repeat,
        repeatUntil: entry.repeatUntil,
        fromYmd: today,
        toYmd: ymdPlusDays(today, 400),
      );
      if (occ.isNotEmpty) next = occ.first;
    }

    final dirLabel = entry.isIncome ? l10n.kindIncome : l10n.kindExpense;
    final certainty = switch (entry.certainty) {
      'committed' => l10n.fcCertaintyCommitted,
      'likely' => l10n.fcCertaintyLikely,
      'possible' => l10n.fcCertaintyPossible,
      _ => entry.certainty,
    };
    final repeatLabel = switch (entry.repeat) {
      'none' => l10n.fcRepeatNone,
      'weekly' => l10n.fcRepeatWeekly,
      'monthly' => l10n.fcRepeatMonthly,
      'quarterly' => l10n.fcRepeatQuarterly,
      'yearly' => l10n.fcRepeatYearly,
      _ => entry.repeat,
    };

    final rows = <(String, String)>[
      (l10n.detailKind, dirLabel),
      (l10n.detailCategory, cat?.name ?? l10n.fcCategoryUnset),
      (
        l10n.detailAmount,
        '${entry.isIncome ? '+' : '-'}${formatCents(entry.amount)}'
      ),
      (l10n.fcFieldExpectedDate, entry.expectedDate),
      (l10n.fcFieldRepeat,
        '$repeatLabel${entry.repeatUntil != null ? ' · ${l10n.fcFieldRepeatUntil} ${entry.repeatUntil}' : ''}'),
      (l10n.fcFieldCertainty, certainty),
      (l10n.fcFieldAccount, accountName ?? l10n.fcAccountUnset),
      if (entry.note != null && entry.note!.isNotEmpty)
        (l10n.detailNote, entry.note!),
      if (next != null) (l10n.fcNextOccurrence, next),
      (l10n.detailUuid, entry.uuid),
    ];

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            sectionPadding(), rowGap(), sectionPadding(), blockGap()),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.fcDetailTitle,
                style: TextStyle(
                    fontSize: fontSizeLg(), fontWeight: FontWeight.w600)),
            if (expired) ...[
              SizedBox(height: fineGap()),
              Text(l10n.fcExpiredTag,
                  style: TextStyle(
                      fontSize: fontSizeSm(), color: context.tokens.textTertiary)),
            ],
            SizedBox(height: rowGap()),
            for (final (label, value) in rows) _row(context, label, value),
            SizedBox(height: blockGap()),
            // 记一笔（转记账）：预填表单，确认才落账
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(context);
                showAddTransactionSheet(
                  context,
                  prefillKind: entry.direction,
                  prefillCategoryUuid: entry.categoryUuid,
                  prefillAccountUuid: entry.accountUuid,
                  prefillAmountCents: entry.amount,
                  prefillNote: entry.note,
                  prefillOccurredAt: DateTime.parse(next ?? entry.expectedDate),
                );
              },
              icon: const Icon(Icons.edit_note, size: 18),
              label: Text(l10n.fcRecordNow),
            ),
            SizedBox(height: fineGap()),
            Text(l10n.fcRecordHint,
                textAlign: TextAlign.center,
                style: textCaption(context)),
            SizedBox(height: formGap()),
            FilledButton.tonalIcon(
              onPressed: () {
                Navigator.pop(context);
                showForecastFormDialog(context, entry: entry);
              },
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: Text(l10n.btnUpdate),
            ),
            SizedBox(height: formGap()),
            FilledButton.tonalIcon(
              style: FilledButton.styleFrom(
                  foregroundColor: context.tokens.dangerBright),
              onPressed: () async {
                final ok = await confirmDangerous(
                  context,
                  title: l10n.fcDeleteTitle,
                  message: l10n.fcDeleteConfirm,
                  confirmLabel: l10n.deleteItem,
                );
                if (ok != true) return;
                await ref.read(dbProvider).forecastDao.softDeleteEntry(entry.uuid);
                if (!context.mounted) return;
                Navigator.pop(context);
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
                style: TextStyle(
                    fontSize: fontSizeBase(), fontFeatures: kTabularNums)),
          ),
        ],
      ),
    );
  }
}
