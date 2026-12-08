import 'package:flutter/material.dart';

import '../../core/config.dart';
import '../../core/time.dart' show localYmd, ymdPlusDays;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/entities.dart';
import '../../l10n/app_localizations.dart';
import 'providers.dart';
import '../../core/ui.dart';

/// 事件表单对话框（切片2）：发起借出/归还/转移/没收/报失/报废/消耗/出售/备注，
/// 或经"其他"自由填写事件类型（spec §2 开放类型）。保存走 applyEvent（状态联动）。
class ItemEventDialog extends ConsumerStatefulWidget {
  const ItemEventDialog({super.key, required this.item, this.presetType, this.closeGuard});

  /// 全屏壳返回守卫（2026-11-12 铺开批③）。
  final FormCloseGuard? closeGuard;

  final ItemEntry item;

  /// 从条目菜单进入时预选的类型；null = 未预选
  final String? presetType;

  @override
  ConsumerState<ItemEventDialog> createState() => _ItemEventDialogState();
}

class _ItemEventDialogState extends ConsumerState<ItemEventDialog> {
  static const _custom = '__custom__';

  late String? _type; // 预置类型或 _custom
  final _customTypeCtrl = TextEditingController();
  final _counterpartyCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  bool _touched = false; // 交互即脏（2026-11-12 铺开批③）
  late String _eventDate;
  String? _expectedReturnDate;

  /// 弹层内联校验错误（2026-09-24 统一件，见 core/ui.dart 组注释）
  late final _errs = InlineFormErrors(setState);

  Future<bool> _confirmClose() async {
    if (!_touched) return true;
    final l10n = AppLocalizations.of(context)!;
    return confirmDialog(
      context,
      message: l10n.formDiscardChangesHint,
      confirmLabel: l10n.formDiscardChangesConfirm,
      confirmColor: Theme.of(context).colorScheme.error,
    );
  }

  @override
  void initState() {
    super.initState();
    widget.closeGuard?.bind(_confirmClose);
    bindTextChangeListeners([_customTypeCtrl, _counterpartyCtrl, _noteCtrl], () => _touched = true);
    _type = itemEventTypeCodes.contains(widget.presetType)
        ? widget.presetType
        : null;
    _eventDate = localYmd(DateTime.now());
    if (widget.presetType == 'lend') {
      _expectedReturnDate = ymdPlusDays(_eventDate, kDefaultLendDays);
    }
  }

  @override
  @override
  void dispose() {
    widget.closeGuard?.unbind();
    _customTypeCtrl.dispose();
    _counterpartyCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(void Function(String) set) async {
    final d = await pickLocalDate(
      context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1990),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (d != null && mounted) setState(() => set(localYmd(d)));
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final eventType = _type == _custom ? _customTypeCtrl.text.trim() : _type;
    if (eventType == null || eventType.isEmpty) {
      // 弹层内联校验（2026-09-24 统一件）：SnackBar 会被本弹层盖住
      _errs.set('type', l10n.toastTypeRequired);
      return;
    }
    final counterparty = _counterpartyCtrl.text.trim();
    if (const ['lend', 'transfer', 'confiscate'].contains(eventType) &&
        counterparty.isEmpty) {
      _errs.set('counterparty', l10n.toastCounterpartyRequired);
      return;
    }
    if (eventType == 'lend' && _expectedReturnDate == null) {
      _errs.set('return', l10n.toastReturnDateRequired);
      return;
    }
    await ref
        .read(itemDaoProvider)
        .applyEvent(
          itemUuid: widget.item.uuid,
          eventType: eventType,
          eventDate: _eventDate,
          counterparty: counterparty.isEmpty ? null : counterparty,
          expectedReturnDate: eventType == 'lend' ? _expectedReturnDate : null,
          note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
        );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isLend = _type == 'lend';
    final needCounterparty = const [
      'lend',
      'transfer',
      'confiscate',
    ].contains(_type);
    // 验收批 2026-10-19：FormSheet 形态（键盘避让+内部滚动+动作区常驻）
    final fields = Padding(
      padding: EdgeInsets.symmetric(horizontal: sectionPadding()),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<String?>(
            initialValue: _type,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: reqMark(l10n.eventTypeLabel),
              border: const OutlineInputBorder(),
            ),
            items: [
              for (final e in itemEventTypeCodes)
                DropdownMenuItem(
                  value: e,
                  child: Text(
                    itemEventTypeName(e, l10n),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              DropdownMenuItem(value: _custom, child: Text(l10n.eventOther)),
            ],
            onChanged: (v) => setState(() {
              _type = v;
              _errs.clear('type');
            }),
          ),
          if (_type == _custom) ...[
            SizedBox(height: formGap()),
            TextField(
              controller: _customTypeCtrl,
              autofocus: true,
              onChanged: (_) => _errs.clear('type'),
              decoration: InputDecoration(
                labelText: reqMark(l10n.customTypeLabel),
                errorText: _errs.of('type'),
                hintText: l10n.customTypeHint,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
          SizedBox(height: formGap()),
          _dateTile(l10n.eventDateLabel, _eventDate, (v) => _eventDate = v),
          SizedBox(height: formGap()),
          TextField(
            controller: _counterpartyCtrl,
            onChanged: (_) => _errs.clear('counterparty'),
            decoration: InputDecoration(
              labelText: needCounterparty
                  ? reqMark(l10n.counterpartyRequired)
                  : l10n.counterpartyLabel,
              errorText: needCounterparty ? _errs.of('counterparty') : null,
              hintText: l10n.counterpartyHint,
              border: const OutlineInputBorder(),
            ),
          ),
          if (isLend) ...[
            SizedBox(height: formGap()),
            _dateTile(reqMark(l10n.expectedReturnLabel), _expectedReturnDate, (
              v,
            ) {
              _expectedReturnDate = v;
              _errs.clear('return');
            }),
            InlineErrorText(_errs.of('return')),
          ],
          SizedBox(height: formGap()),
          TextField(
            controller: _noteCtrl,
            decoration: InputDecoration(
              labelText: l10n.noteLabel,
              border: const OutlineInputBorder(),
            ),
          ),
          SizedBox(height: blockGap()),
        ],
      ),
    );
    return FormSheet(
      title: Text(l10n.recordEventTitle(widget.item.name)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(l10n.btnRecord)),
      ],
      child: fields,
    );
  }

  Widget _dateTile(String label, String? value, void Function(String) setter) =>
      datePickTile(
        context,
        label: label,
        value: value,
        onTap: () => _pickDate(setter),
      );
}

Future<void> showItemEventDialog(
  BuildContext context, {
  required ItemEntry item,
  String? presetType,
}) {
  // 验收批 2026-10-19：AlertDialog→FormSheet（多字段表单同批 sheet 化）
  //（2026-11-12 全屏铺开批③）
  final guard = FormCloseGuard();
  return showFormSheet<void>(
    context: context,
    fullscreen: true,
    fullscreenTitle: item.name,
    onWillClose: guard.intercept,
    builder: (_) =>
        ItemEventDialog(item: item, presetType: presetType, closeGuard: guard),
  );
}
