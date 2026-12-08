import '../../data/entities.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config.dart';
import '../../../core/money.dart';
import '../../../data/account_dao.dart';
import '../../../l10n/app_localizations.dart';
import 'account_providers.dart';
import 'providers.dart' show currentBookProvider;
import '../../core/ui.dart';

/// 新建/编辑账户弹层（编辑态可重设期初余额；重设按差值记调整流水，不重写历史）。
/// 管理页"新建账户"与账户详情页 AppBar 编辑共用。
/// 2026-09-29 治理批：转 StatefulWidget 自持 controller（原函数版建 3 个
/// controller 从不 dispose 泄漏；生命周期对齐见坑档 §二.12/统一件先例）。
/// 验收批 2026-10-18：AlertDialog→FormSheet 底部弹层——键盘上推形态对
/// 高表单不可用实锚（弹框被顶起只剩按钮行可见，字段全在屏外）。
Future<void> showAccountDialog(
  BuildContext context,
  WidgetRef ref, {
  AccountEntry? existing,
}) {
  final l10n = AppLocalizations.of(context)!;
  final guard = FormCloseGuard();
  return showFormSheet<void>(
    context: context,
    // 2026-11-12 全屏铺开批②：账户表单全屏（dirty=任一字段偏离初始；
    // 标题上移 AppBar——FormSheet 内 title 置 null 防重复）
    fullscreen: true,
    fullscreenTitle: existing == null ? l10n.accountNew : l10n.accountEdit,
    onWillClose: guard.intercept,
    builder: (_) =>
        _AccountDialog(ref: ref, existing: existing, closeGuard: guard),
  );
}

class _AccountDialog extends StatefulWidget {
  const _AccountDialog({required this.ref, this.existing, this.closeGuard});

  final WidgetRef ref;
  final AccountEntry? existing;

  /// 全屏壳返回守卫（2026-11-12 铺开批②）。
  final FormCloseGuard? closeGuard;

  @override
  State<_AccountDialog> createState() => _AccountDialogState();
}

class _AccountDialogState extends State<_AccountDialog> {
  AccountEntry? get existing => widget.existing;
  late final TextEditingController _nameCtrl = TextEditingController(
    text: widget.existing?.name ?? '',
  );
  late final TextEditingController _instCtrl = TextEditingController(
    text: widget.existing?.institution ?? '',
  );
  late final TextEditingController _initCtrl = TextEditingController();
  late String _kind = widget.existing?.kind ?? 'savings';
  late String _status = widget.existing?.status ?? 'on';
  late String _currency = widget.existing?.currency ?? 'CNY';

  // 弹层内联校验（2026-09-24 统一件）：State 里直接挂 setState（原函数版
  // 需要 setDialogHook 中转——StatefulBuilder 闭包重建会重执行）
  late final InlineFormErrors _errs = InlineFormErrors((fn) => setState(fn));

  @override
  void initState() {
    super.initState();
    widget.closeGuard?.bind(_confirmClose);
  }

  /// 未保存修改判定（2026-11-12 铺开批②）：文本/类型/状态/币种任一偏离
  /// 打开时的值（编辑态以 existing 为基线）。
  bool get _dirty =>
      _nameCtrl.text != (existing?.name ?? '') ||
      _instCtrl.text != (existing?.institution ?? '') ||
      _initCtrl.text.isNotEmpty ||
      _kind != (existing?.kind ?? 'savings') ||
      _status != (existing?.status ?? 'on') ||
      _currency != (existing?.currency ?? 'CNY');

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
  void dispose() {
    widget.closeGuard?.unbind();
    _nameCtrl.dispose();
    _instCtrl.dispose();
    _initCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final existing = widget.existing;
    // 批 2026-10-18：FormSheet 形态（键盘避让+内部滚动+动作区常驻底部）
    final fields = Padding(
      padding: EdgeInsets.symmetric(horizontal: sectionPadding()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _nameCtrl,
            autofocus: existing == null,
            onChanged: (_) => _errs.clear('name'),
            decoration: InputDecoration(
              labelText: reqMark(l10n.accountName),
              errorText: _errs.of('name'),
              border: const OutlineInputBorder(),
            ),
          ),
          SizedBox(height: formGap()),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'savings', label: Text(l10n.kindSavings)),
              ButtonSegment(value: 'credit', label: Text(l10n.kindCredit)),
              ButtonSegment(
                value: 'counterparty',
                label: Text(l10n.kindCounterparty),
              ),
              ButtonSegment(
                value: 'virtual',
                label: Text(l10n.kindVirtualWallet),
              ),
            ],
            selected: {_kind},
            onSelectionChanged: (s) => setState(() => _kind = s.first),
          ),
          if (widget.existing != null) ...[
            SizedBox(height: formGap()),
            SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'on', label: Text(l10n.accShow)),
                ButtonSegment(value: 'hidden', label: Text(l10n.accHide)),
                ButtonSegment(value: 'off', label: Text(l10n.bookClosed)),
              ],
              selected: {_status},
              onSelectionChanged: (s) => setState(() => _status = s.first),
            ),
          ],
          SizedBox(height: formGap()),
          DropdownButtonFormField<String>(
            initialValue: _currency,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: l10n.accountCurrency,
              border: const OutlineInputBorder(),
            ),
            items: [
              for (final c in AccountDao.currencies)
                DropdownMenuItem(
                  value: c,
                  child: Text('$c ${currencySymbol(c)}'),
                ),
            ],
            onChanged: (v) => setState(() => _currency = v ?? 'CNY'),
          ),
          SizedBox(height: formGap()),
          TextField(
            controller: _instCtrl,
            decoration: InputDecoration(
              labelText: l10n.accountInstitution,
              border: const OutlineInputBorder(),
            ),
          ),
          SizedBox(height: formGap()),
          TextField(
            controller: _initCtrl,
            keyboardType: const TextInputType.numberWithOptions(
              signed: true,
              decimal: true,
            ),
            decoration: InputDecoration(
              labelText: existing == null
                  ? l10n.initialBalance
                  : l10n.targetBalance,
              // 审查 CR-A3-015：非法金额不再静默忽略（原 parse 返回 null 直接跳过）
              errorText: _errs.of('init'),
              border: const OutlineInputBorder(),
            ),
          ),
          SizedBox(height: blockGap()),
        ],
      ),
    );
    return FormSheet(
      // 全屏铺开批②：标题已上移壳 AppBar
      title: widget.closeGuard == null
          ? Text(existing == null ? l10n.accountNew : l10n.accountEdit)
          : null,
      actions: formDialogActions(
        context,
        onCancel: _requestClose,
        onDelete: existing == null
            ? null
            : () async {
                final ok = await confirmDangerous(
                  context,
                  title: l10n.accountDeleteTitle,
                  message: l10n.accountDeleteConfirm(existing.name),
                  confirmLabel: l10n.deleteItem,
                );
                if (ok != true) return;
                // 会计原则（2026-09-03）：软删账户，流水与调整记录全部保留在明细
                await widget.ref
                    .read(accountDaoProvider)
                    .softDeleteAccount(existing.uuid);
                if (context.mounted) Navigator.pop(context);
              },
        onConfirm: () async {
          final name = _nameCtrl.text.trim();
          if (name.isEmpty) {
            _errs.set('name', l10n.toastAccountNameRequired);
            return;
          }
          // 审查 CR-A3-015：金额先解析校验（非法=内联报错中止，不静默忽略）
          final initRaw = _initCtrl.text.trim();
          final initCents = initRaw.isEmpty
              ? null
              : parseYuanToCents(initRaw, allowNegative: true);
          if (initRaw.isNotEmpty && initCents == null) {
            _errs.set('init', l10n.accBalanceInvalid);
            return;
          }
          final dao = widget.ref.read(accountDaoProvider);
          // 拍板 2026-10-05：账户流水（期初/调整）落当前选中账本
          // （缺省回落默认）——与导入/手工记账同口径
          final bookUuid = widget.ref
              .read(currentBookProvider)
              .valueOrNull
              ?.uuid;
          if (existing == null) {
            await dao.insertAccount(
              name: name,
              kind: _kind,
            status: _status,
              currency: _currency,
              institution: _instCtrl.text.trim().isEmpty
                  ? null
                  : _instCtrl.text.trim(),
              // 期初允许负数（信用卡负债）；-100 之类经 allowNegative 解析
              initialBalanceCents: initCents,
              bookUuid: bookUuid,
            );
          } else {
            await dao.updateAccount(
              existing.uuid,
              name: name,
              kind: _kind,
            status: _status,
              currency: _currency,
              institution: _instCtrl.text.trim().isEmpty
                  ? null
                  : _instCtrl.text.trim(),
            );
            if (initCents != null) {
              // 会计追加语义（2026-09-03）：输入的是目标余额，按差值记一笔
              // 调整明细，历史流水与既有余额一律不重算
              await dao.adjustBalanceTo(
                existing.uuid,
                initCents,
                bookUuid: bookUuid,
              );
            }
          }
          if (context.mounted) Navigator.pop(context);
        },
        confirmLabel: existing == null ? l10n.save : l10n.btnUpdate,
      ),
      child: fields,
    );
  }
}
