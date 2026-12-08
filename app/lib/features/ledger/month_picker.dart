import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';
import '../../core/config.dart';
import '../../core/theme.dart';
import '../../core/time.dart' show appNow;

/// 年-月选择对话框（零依赖）：替代"日历选日再取月"的误用，
/// 两个页面（明细/统计）共用，写入 selectedMonthProvider。
Future<void> pickMonth(BuildContext context, WidgetRef ref) async {
  final current = ref.read(selectedMonthProvider);
  final parts = current.split('-');
  final initialYear = int.parse(parts[0]);
  final initialMonth = int.parse(parts[1]);
  var year = initialYear;
  final now = appNow();

  final picked = await showDialog<(int, int)>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: year > 2000 ? () => setState(() => year--) : null,
            ),
            Text(AppLocalizations.of(ctx)!.yearLabel(year.toString())),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: year < now.year ? () => setState(() => year++) : null,
            ),
          ],
        ),
        // Wrap 流式（2026-09-07 项目决策，Grid 固定格点二次事故后弃用）：
        // 屏宽够=3 列 × 4 行（单元更大更松），数字两位（08/12）单行；
        // 窄屏/大字体下 Wrap 自动换行兜底（永不溢出）。
        content: LayoutBuilder(builder: (ctx, constraints) {
          final maxW = MediaQuery.of(ctx).size.width - kDialogSideMargin;
          // A3-013：宽度夹取/列数/间距全部参数化（列数=产品形态，窄屏 Wrap 兜底）
          final width =
              maxW.clamp(monthPickerMinWidth(), monthPickerMaxWidth());
          final perRow = monthPickerPerRow();
          final gap = formGap();
          final cellW = (width - gap * (perRow - 1)) / perRow;
          final l10n = AppLocalizations.of(ctx)!;
          return SizedBox(
            width: width,
            child: Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (var m = 1; m <= 12; m++)
                  SizedBox(
                    width: cellW,
                    height: monthCellHeight(),
                    child: FilledButton.tonal(
                      style: (year == now.year && m == now.month)
                          ? FilledButton.styleFrom(
                              side: BorderSide(color: context.tokens.noticeSoft))
                          : null,
                      onPressed: () => Navigator.pop(ctx, (year, m)),
                      child: Text(
                        l10n.monthShort(m.toString().padLeft(2, '0')),
                        maxLines: 1,
                        style: (year == initialYear && m == initialMonth)
                            ? const TextStyle(fontWeight: FontWeight.bold)
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
          );
        }),      ),
    ),
  );
  if (picked != null) {
    ref.read(selectedMonthProvider.notifier).state =
        '${picked.$1.toString().padLeft(4, '0')}-${picked.$2.toString().padLeft(2, '0')}';
  }
}
