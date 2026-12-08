/// 预期项表单（2026-11-07 预算格批）：新增/编辑预期收支。
/// spec：docs/spec/spec-ledger-forecast.md §6.3——方向/金额/分类/预期日期/
/// 重复/确定性三档/账户/备注；FormSheet form 族（行内取消）。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/money.dart';
import '../../core/theme.dart' show textCaption;
import '../../core/time.dart';
import '../../core/ui.dart';
import '../../data/forecast_dao.dart';
import '../../l10n/app_localizations.dart';
import '../ledger/providers.dart' show dbProvider;
import 'account_providers.dart' show accountsProvider;
import 'providers.dart' show categoriesProvider;

/// 新增/编辑预期项。entry 传=编辑态（预填全量现值）。
Future<void> showForecastFormDialog(BuildContext context,
    {ForecastEntry? entry}) {
  final l10n = AppLocalizations.of(context)!;
  final guard = FormCloseGuard();
  return showFormSheet<void>(
    context: context,
    // 2026-11-12 全屏铺开批②：预算表单全屏（标题上移 AppBar）
    fullscreen: true,
    fullscreenTitle: entry == null ? l10n.fcFormNew : l10n.fcFormEdit,
    onWillClose: guard.intercept,
    builder: (_) => _ForecastForm(existing: entry, closeGuard: guard),
  );
}

String _repeatLabel(AppLocalizations l10n, String r) => switch (r) {
      'none' => l10n.fcRepeatNone,
      'weekly' => l10n.fcRepeatWeekly,
      'monthly' => l10n.fcRepeatMonthly,
      'quarterly' => l10n.fcRepeatQuarterly,
      'yearly' => l10n.fcRepeatYearly,
      _ => r,
    };

class _ForecastForm extends ConsumerStatefulWidget {
  const _ForecastForm({this.existing, this.closeGuard});

  final ForecastEntry? existing;

  /// 全屏壳返回守卫（2026-11-12 铺开批②）。
  final FormCloseGuard? closeGuard;

  @override
  ConsumerState<_ForecastForm> createState() => _ForecastFormState();
}

class _ForecastFormState extends ConsumerState<_ForecastForm> {
  late final TextEditingController _amountCtrl = TextEditingController(
    text: widget.existing == null ? '' : formatCents(widget.existing!.amount),
  );
  late final TextEditingController _noteCtrl = TextEditingController(
    text: widget.existing?.note ?? '',
  );
  late String _direction = widget.existing?.direction ?? 'expense';
  late String _repeat = widget.existing?.repeat ?? 'none';
  late String? _repeatUntil = widget.existing?.repeatUntil;
  late String _certainty = widget.existing?.certainty ?? 'likely';
  late String? _categoryUuid = widget.existing?.categoryUuid;
  late String? _accountUuid = widget.existing?.accountUuid;
  late DateTime _date = widget.existing == null
      ? appNow()
      : DateTime.parse(widget.existing!.expectedDate);

  late final InlineFormErrors _errs = InlineFormErrors((fn) => setState(fn));

  /// 未保存修改判定（2026-11-12 铺开批②）：偏离打开基线（编辑态=现值）。
  bool get _dirty =>
      _amountCtrl.text !=
          (widget.existing == null
              ? ''
              : formatCents(widget.existing!.amount)) ||
      _noteCtrl.text != (widget.existing?.note ?? '') ||
      _direction != (widget.existing?.direction ?? 'expense') ||
      _repeat != (widget.existing?.repeat ?? 'none') ||
      _repeatUntil != (widget.existing?.repeatUntil) ||
      _certainty != (widget.existing?.certainty ?? 'likely') ||
      _categoryUuid != (widget.existing?.categoryUuid) ||
      _accountUuid != (widget.existing?.accountUuid);

  Future<bool> _confirmClose() async {
    if (!_dirty) return true;
    final l10n = AppLocalizations.of(context)!;
    return confirmDialog(
      context,
      message: l10n.formDiscardChangesHint,
      confirmLabel: l10n.formDiscardChangesConfirm,
      confirmColor: Theme.of(context).colorScheme.error,
    );
  }

  Future<void> _requestClose() async {
    if (await _confirmClose() && mounted) Navigator.pop(context);
  }

  @override
  void initState() {
    super.initState();
    widget.closeGuard?.bind(_confirmClose);
  }

  @override
  void dispose() {
    widget.closeGuard?.unbind();
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100), // 预期=未来计划，允许远期
    );
    if (d != null && mounted) setState(() => _date = d);
  }

  Future<void> _pickUntil() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _repeatUntil == null
          ? _date
          : DateTime.parse(_repeatUntil!),
      firstDate: _date,
      lastDate: DateTime(2100),
    );
    if (d != null && mounted) setState(() => _repeatUntil = localYmd(d));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cats = ref.watch(categoriesProvider).valueOrNull ?? const [];
    final accounts = (ref.watch(accountsProvider).valueOrNull ?? const [])
            .where((a) => a.status == 'on')
            .toList();
    final kindCats = cats.where((c) => c.kind == _direction).toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    // 方向切换时分类跟随（旧方向分类不可选）
    if (_categoryUuid != null &&
        !kindCats.any((c) => c.uuid == _categoryUuid)) {
      _categoryUuid = null;
    }
    if (_accountUuid != null &&
        !accounts.any((a) => a.uuid == _accountUuid)) {
      _accountUuid = null;
    }
    final selCat = kindCats.where((c) => c.uuid == _categoryUuid).firstOrNull;
    final fields = Padding(
      padding: EdgeInsets.symmetric(horizontal: sectionPadding()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 方向
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'expense', label: Text(l10n.kindExpense)),
              ButtonSegment(value: 'income', label: Text(l10n.kindIncome)),
            ],
            selected: {_direction},
            onSelectionChanged: (s) => setState(() => _direction = s.first),
          ),
          SizedBox(height: formGap()),
          // 金额
          TextField(
            controller: _amountCtrl,
            autofocus: widget.existing == null,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => _errs.clear('amount'),
            decoration: InputDecoration(
              labelText: reqMark(l10n.fcFieldAmount),
              errorText: _errs.of('amount'),
              border: const OutlineInputBorder(),
            ),
          ),
          SizedBox(height: formGap()),
          // 分类（fixed 分类带「固定」标+软引导）
          DropdownButtonFormField<String>(
            initialValue: _categoryUuid,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: l10n.fcFieldCategory,
              border: const OutlineInputBorder(),
            ),
            items: [
              DropdownMenuItem(
                value: null,
                child: Text(l10n.fcCategoryUnset,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              for (final c in kindCats)
                DropdownMenuItem(
                  value: c.uuid,
                  child: Text(
                    c.fixedFlag ? '${c.name} · ${l10n.overviewFixedTag}' : c.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (v) => setState(() => _categoryUuid = v),
          ),
          if (selCat?.fixedFlag == true && _repeat == 'none') ...[
            SizedBox(height: fineGap()),
            Text(l10n.fcFixedHint, style: textCaption(context)),
          ],
          SizedBox(height: formGap()),
          // 预期日期
          InkWell(
            onTap: _pickDate,
            borderRadius: BorderRadius.circular(radiusCard()),
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: l10n.fcFieldExpectedDate,
                border: const OutlineInputBorder(),
              ),
              child: Text(localYmd(_date)),
            ),
          ),
          SizedBox(height: formGap()),
          // 重复
          DropdownButtonFormField<String>(
            initialValue: _repeat,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: l10n.fcFieldRepeat,
              border: const OutlineInputBorder(),
            ),
            items: [
              for (final r in ForecastDao.repeats)
                DropdownMenuItem(value: r, child: Text(_repeatLabel(l10n, r))),
            ],
            onChanged: (v) => setState(() => _repeat = v ?? 'none'),
          ),
          if (_repeat != 'none') ...[
            SizedBox(height: formGap()),
            InkWell(
              onTap: _pickUntil,
              borderRadius: BorderRadius.circular(radiusCard()),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: l10n.fcFieldRepeatUntil,
                  border: const OutlineInputBorder(),
                ),
                child: Text(_repeatUntil == null
                    ? l10n.fcRepeatUntilUnset
                    : _repeatUntil!),
              ),
            ),
          ],
          SizedBox(height: formGap()),
          // 确定性三档
          SegmentedButton<String>(
            segments: [
              ButtonSegment(
                  value: 'committed', label: Text(l10n.fcCertaintyCommitted)),
              ButtonSegment(
                  value: 'likely', label: Text(l10n.fcCertaintyLikely)),
              ButtonSegment(
                  value: 'possible', label: Text(l10n.fcCertaintyPossible)),
            ],
            selected: {_certainty},
            onSelectionChanged: (s) => setState(() => _certainty = s.first),
          ),
          SizedBox(height: formGap()),
          // 账户（可选）
          DropdownButtonFormField<String>(
            initialValue: _accountUuid,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: l10n.fcFieldAccount,
              border: const OutlineInputBorder(),
            ),
            items: [
              DropdownMenuItem(
                value: null,
                child: Text(l10n.fcAccountUnset,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              for (final a in accounts)
                DropdownMenuItem(
                  value: a.uuid,
                  child: Text(a.name,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (v) => setState(() => _accountUuid = v),
          ),
          SizedBox(height: formGap()),
          TextField(
            controller: _noteCtrl,
            decoration: InputDecoration(
              labelText: l10n.fcFieldNote,
              border: const OutlineInputBorder(),
            ),
          ),
          SizedBox(height: blockGap()),
        ],
      ),
    );
    final existing = widget.existing;
    return FormSheet(
      // 全屏铺开批②：标题已上移壳 AppBar
      title: widget.closeGuard == null
          ? Text(existing == null ? l10n.fcFormNew : l10n.fcFormEdit)
          : null,
      actions: formDialogActions(
        context,
        onCancel: _requestClose,
        onDelete: existing == null
            ? null
            : () async {
                final ok = await confirmDangerous(
                  context,
                  title: l10n.fcDeleteTitle,
                  message: l10n.fcDeleteConfirm,
                  confirmLabel: l10n.deleteItem,
                );
                if (ok != true) return;
                await ref
                    .read(dbProvider)
                    .forecastDao
                    .softDeleteEntry(existing.uuid);
                if (context.mounted) Navigator.pop(context);
              },
        onConfirm: () async {
          final cents = parseYuanToCents(_amountCtrl.text.trim());
          if (cents == null || cents <= 0) {
            _errs.set('amount', l10n.fcAmountInvalid);
            return;
          }
          final dao = ref.read(dbProvider).forecastDao;
          final dateYmd = localYmd(_date);
          final note = _noteCtrl.text.trim();
          if (existing == null) {
            await dao.insertEntry(
              direction: _direction,
              amount: cents,
              expectedDate: dateYmd,
              repeat: _repeat,
              repeatUntil: _repeatUntil,
              certainty: _certainty,
              accountUuid: _accountUuid,
              categoryUuid: _categoryUuid,
              note: note.isEmpty ? null : note,
            );
          } else {
            await dao.updateEntry(
              existing.uuid,
              direction: _direction,
              amount: cents,
              expectedDate: dateYmd,
              repeat: _repeat,
              repeatUntil: _repeatUntil,
              certainty: _certainty,
              accountUuid: _accountUuid,
              categoryUuid: _categoryUuid,
              note: note.isEmpty ? null : note,
            );
          }
          if (context.mounted) Navigator.pop(context);
        },
        confirmLabel: existing == null ? l10n.save : l10n.btnUpdate,
      ),
      child: fields,
    );
  }
}
