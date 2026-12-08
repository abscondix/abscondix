import '../../../data/entities.dart';
import 'package:flutter/material.dart';
import '../../../core/config.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../providers.dart';
import '../../../core/theme.dart';
import '../../../core/ui.dart';

/// 事件历史底部抽屉（切片2）：按时间新→旧展示 watchItemEvents 流。
Future<void> showItemEventsSheet(BuildContext context,
    {required String itemUuid, required String itemName}) {
  // 批2（2026-10-17）：容器规格统一 showDtSheet（保留 maxHeight 约束——
  // 事件流可能超长，独立内滚）
  //（2026-11-12 全屏铺开批⑨：查看型历史全屏——超长事件流整屏内滚）
  return showDtSheet(
    context: context,
    fullscreen: true,
    fullscreenTitle: itemName,
    onWillClose: FormCloseGuard().intercept,
    builder: (_) => _ItemEventsSheet(itemUuid: itemUuid, itemName: itemName),
  );
}

class _ItemEventsSheet extends ConsumerWidget {
  const _ItemEventsSheet({required this.itemUuid, required this.itemName});

  final String itemUuid;
  final String itemName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final events = ref.watch(itemEventsProvider(itemUuid));
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(20, sectionPadding(), 20, formGap()),
          child: Text(l10n.eventsHistoryTitle(itemName),
              style: TextStyle(fontSize: fontSizeLg(), fontWeight: FontWeight.w600)),
        ),
        const Divider(height: 1),
        Flexible(
          child: events.when(
            data: (list) => list.isEmpty
                ? EmptyState(icon: Icons.history, message: l10n.noEvents)
                : ListView.builder(
                    shrinkWrap: true,
                    itemCount: list.length,
                    itemBuilder: (_, i) => _eventTile(context, list[i]),
                  ),
            loading: () => Padding(
                padding: EdgeInsets.all(emptyPadding()), child: Center(child: CircularProgressIndicator())),
            error: (e, _) => Padding(
                padding: EdgeInsets.all(emptyPadding()),
                child: Center(child: Text(l10n.loadFailed(e.toString())))),
          ),
        ),
      ],
    );
  }

  Widget _eventTile(BuildContext context, ItemEventEntry e) {
    final l10n = AppLocalizations.of(context)!;
    final typeName = itemEventTypeName(e.eventType, l10n);
    final subtitle = [
      e.eventDate,
      if (e.expectedReturnDate != null) l10n.expectedReturnOn(e.expectedReturnDate!),
      if ((e.note ?? '').isNotEmpty) e.note!,
    ].join('　');
    return ListTile(
      dense: true,
      leading: Icon(_iconFor(e.eventType), size: 20, color: context.tokens.textTertiary),
      title: Text(
        e.counterparty == null || e.counterparty!.isEmpty ? typeName : '$typeName · ${e.counterparty}',
        style: textBody(context),
      ),
      // 信息型副标题不截断（2026-10-28 审计批）
      subtitle: Text(subtitle,
          
          style: TextStyle(fontSize: fontSizeSm())),
    );
  }

  static IconData _iconFor(String type) => switch (type) {
        'lend' => Icons.outbox_outlined,
        'return' => Icons.inbox_outlined,
        'transfer' => Icons.swap_horiz,
        'confiscate' => Icons.gavel_outlined,
        'lose' => Icons.search_off,
        'discard' => Icons.delete_outline,
        'consume' => Icons.local_fire_department_outlined,
        'sell' => Icons.currency_yen_outlined,
        'note' => Icons.sticky_note_2_outlined,
        _ => Icons.event_outlined,
      };
}
