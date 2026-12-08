/// 健忘（即焚速记）——五轮重设计：风格对齐日程/清单（FAB 新增+表单弹层
/// +RecordCard 条目列表）；原页内输入卡形态撤（用户反馈「风格与其他完全
/// 不一样」）。数据与焚毁语义不变（本地 only/到期自愈清扫/了结）。
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/env.dart' show isInTestEnv;
import '../../core/money.dart';
import '../../core/ui.dart'
    show RecordCard, showAppSnackBar, EmptyTaskCard, FormSheet, showFormSheet,
    reqMark, FormCloseGuard, confirmDialog, bindTextChangeListeners;
import '../../data/app_db.dart';
import '../../l10n/app_localizations.dart';
import '../ledger/providers.dart' show dbProvider;

final forgetListProvider =
    FutureProvider.autoDispose<List<ForgetNoteRow>>((ref) async {
  return ref.watch(dbProvider).forgetDao.listActive();
});

/// 新增健忘弹层（五轮：FAB 唯一入口——内容+方向/金额/有效期一屏表单，
/// 校验就地呈现不通过不关层；字段布局沿用原选项弹层）。
Future<void> showForgetFormDialog(BuildContext context, WidgetRef ref,
    {ForgetNoteRow? existing}) async {
  final l10n = AppLocalizations.of(context)!;
  //（2026-11-12 全屏铺开批⑥：健忘卡表单全屏）
  final guard = FormCloseGuard();
  final result = await showFormSheet<(String, int)>(
    context: context,
    fullscreen: true,
    fullscreenTitle: l10n.forgetTitle,
    onWillClose: guard.intercept,
    builder: (_) => _ForgetFormSheet(existing: existing, closeGuard: guard),
  );
  if (result == null) return;
  final (content, days) = result;
  if (existing != null) {
    // 编辑=删旧建新（即焚条目无更新语义——重置 TTL 起点符合直觉）
    await ref.read(dbProvider).forgetDao.remove(existing.uuid);
  }
  await ref.read(dbProvider).forgetDao.add(
      content: content,
      amount: null, // 六轮简化：健忘=纯速记便签（方向/金额撤——真记账走记账域）
      direction: 'none',
      expiresAt: DateTime.now().toUtc().add(Duration(days: days)));
  ref.invalidate(forgetListProvider);
  if (context.mounted) {
    showAppSnackBar(context, message: l10n.forgetAdded(days));
  }
}

/// 健忘表单弹层（2026-10-19 controller 治理）：State 自持 content/daysCtl，
/// 退出动画播完才 dispose；校验就地呈现，通过后 pop (content, days)。
class _ForgetFormSheet extends ConsumerStatefulWidget {
  const _ForgetFormSheet({this.existing, this.closeGuard});

  /// 全屏壳返回守卫（2026-11-12 铺开批⑥）。
  final FormCloseGuard? closeGuard;

  final ForgetNoteRow? existing;

  @override
  ConsumerState<_ForgetFormSheet> createState() => _ForgetFormSheetState();
}

class _ForgetFormSheetState extends ConsumerState<_ForgetFormSheet> {
  late final TextEditingController _content;
  late final TextEditingController _daysCtl;
  late int _days;
  late bool _custom;
  bool _daysError = false;
  bool _contentError = false;

  bool _touched = false; // 交互即脏（2026-11-12 铺开批⑥）  // ignore: prefer_final_fields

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

  Future<void> _requestClose() async {
    if (await _confirmClose() && mounted) Navigator.pop(context);
  }

  @override
  void initState() {
    super.initState();
    widget.closeGuard?.bind(_confirmClose);
    final e = widget.existing;
    _content = TextEditingController(text: e?.content ?? '');
    _days = e == null
        ? forgetTtlDefaultDays()
        : DateTime.parse(e.expiresAt)
                .difference(DateTime.now().toUtc())
                .inDays +
            1;
    _custom = !forgetTtlChoicesDays().contains(_days);
    _daysCtl = TextEditingController(text: _custom ? '$_days' : '');
    bindTextChangeListeners([_content, _daysCtl], () => _touched = true);
  }

  @override
  void dispose() {
    widget.closeGuard?.unbind();
    _content.dispose();
    _daysCtl.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    final e = widget.existing;
    if (e == null) return;
    await ref.read(dbProvider).forgetDao.remove(e.uuid);
    ref.invalidate(forgetListProvider);
    if (mounted) Navigator.pop(context);
  }

  void _submit() {
    final text = _content.text.trim();
    var ok = true;
    var days = _days;
    if (text.isEmpty) {
      _contentError = true;
      ok = false;
    } else {
      _contentError = false;
    }
    if (_custom) {
      final d = int.tryParse(_daysCtl.text.trim());
      if (d == null || d < 1 || d > forgetTtlMaxDays()) {
        _daysError = true;
        ok = false;
      } else {
        _daysError = false;
        days = d;
      }
    }
    setState(() {});
    if (!ok) return;
    Navigator.pop(context, (text, days));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // 2026-10-20 弹层统一批：原自定义 showModalBottomSheet（侧边距/无拖把/
    // 动作区自拼）→ FormSheet 统一容器（键盘避让/滚动/动作区常驻）。
    return FormSheet(
      // 全屏铺开批⑥：标题已上移壳 AppBar
      title: widget.closeGuard == null ? Text(l10n.forgetTitle) : null,
      actions: [
        if (widget.existing != null)
          TextButton(
              style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error),
              onPressed: _delete,
              child: Text(l10n.deleteItem)),
        TextButton(onPressed: _requestClose, child: Text(l10n.cancel)),
        FilledButton(onPressed: _submit, child: Text(l10n.forgetSave)),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _content,
            maxLength: forgetContentMaxChars(),
            maxLines: 1,
            autofocus: true,
            decoration: InputDecoration(
              isDense: true,
              labelText: reqMark(l10n.forgetHint),
              counterText: '',
              border: const OutlineInputBorder(),
              errorText: _contentError ? l10n.forgetNeedContent : null,
            ),
          ),
          SizedBox(height: formGap()),
          Text(l10n.forgetTtlLabel,
              style: TextStyle(
                  fontSize: fontSizeSm(),
                  color: Theme.of(context).colorScheme.outline)),
          Wrap(
            spacing: formGap(),
            runSpacing: fineGap(),
            children: [
              for (final d in forgetTtlChoicesDays())
                ChoiceChip(
                  label: Text(l10n.forgetTtlDays(d)),
                  selected: !_custom && _days == d,
                  onSelected: (_) => setState(() {
                    _custom = false;
                    _days = d;
                    _daysError = false;
                  }),
                ),
              ChoiceChip(
                label: Text(l10n.forgetTtlCustom),
                selected: _custom,
                onSelected: (_) => setState(() => _custom = true),
              ),
            ],
          ),
          if (_custom) ...[
            SizedBox(height: fineGap()),
            TextField(
              controller: _daysCtl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                isDense: true,
                labelText:
                    reqMark(l10n.forgetTtlCustomLabel(forgetTtlMaxDays())),
                border: const OutlineInputBorder(),
                errorText: _daysError
                    ? l10n.forgetTtlInvalid(forgetTtlMaxDays())
                    : null,
              ),
            ),
          ],
        ],
      ),
    );
  }

}

String? _dirLabelStatic(AppLocalizations l10n, String direction) =>
    switch (direction) {
      'out' => l10n.forgetDirOut,
      'in' => l10n.forgetDirIn,
      _ => null,
    };

/// 健忘条目列表（五轮：对齐清单形态——空态+RecordCard 条目；过期自愈
/// 清扫周期保留）。
class ForgetListView extends ConsumerStatefulWidget {
  const ForgetListView({super.key});

  @override
  ConsumerState<ForgetListView> createState() => _ForgetListViewState();
}

class _ForgetListViewState extends ConsumerState<ForgetListView> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    // 分钟级自愈（测试环境跳过——pending timer 炸 widget 测试，原实锚保留）
    _tick = isInTestEnv
        ? null
        : Timer.periodic(const Duration(minutes: 1), (_) => _onTick());
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _onTick() async {
    final notes = ref.read(forgetListProvider).valueOrNull ?? const [];
    final now = DateTime.now().toUtc();
    if (notes.any((n) => DateTime.parse(n.expiresAt).isBefore(now))) {
      await ref.read(dbProvider).forgetDao.purgeExpired();
      ref.invalidate(forgetListProvider);
    }
  }

  Future<void> _settle(String uuid) async {
    await ref.read(dbProvider).forgetDao.remove(uuid);
    ref.invalidate(forgetListProvider);
    if (mounted) {
      showAppSnackBar(
          context, message: AppLocalizations.of(context)!.forgetBurned);
    }
  }

  String _burnLabel(AppLocalizations l10n, String expiresAt) {
    final left = DateTime.parse(expiresAt).difference(DateTime.now().toUtc());
    if (left.isNegative) return l10n.forgetBurnNow;
    final h = left.inHours;
    if (h >= 48) return l10n.forgetBurnInDays((h / 24).ceil());
    if (h >= 24) return l10n.forgetBurnTomorrow;
    return l10n.forgetBurnToday;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final notes =
        ref.watch(forgetListProvider).valueOrNull ?? const <ForgetNoteRow>[];
    return notes.isEmpty
        // 四轮统一律：空态不设钮——新增唯一入口=壳层 FAB（健忘格）
        ? ListView(children: [EmptyTaskCard(message: l10n.forgetEmpty)])
        : ListView(
            padding: EdgeInsets.only(
                top: formGap(), bottom: listBottomPadding()),
            children: [
              for (final n in notes) _row(context, l10n, n),
            ],
          );
  }

  Widget _row(BuildContext context, AppLocalizations l10n, ForgetNoteRow n) {
    final left = DateTime.parse(n.expiresAt).difference(DateTime.now().toUtc());
    final red = left.inHours < forgetExpiryRedHours();
    final dir = _dirLabelStatic(l10n, n.direction);
    final sub = n.amount == null
        ? (dir ?? '')
        : [?dir, formatCents(n.amount!)].join(' ');
    return RecordCard(
      child: ListTile(
        dense: true,
        contentPadding:
            EdgeInsets.symmetric(horizontal: sectionPadding()),
        // 六轮：点行=编辑（内容/TTL 重置+弹层内删除）
        onTap: () => showForgetFormDialog(context, ref, existing: n),
        title: Text(n.content, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: sub.isEmpty ? null : Text(sub),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(_burnLabel(l10n, n.expiresAt),
              style: TextStyle(
                  fontSize: fontSizeSm(),
                  color: red ? Theme.of(context).colorScheme.error : null)),
          IconButton(
            tooltip: l10n.forgetSettleTooltip,
            icon:
                Icon(Icons.local_fire_department_outlined, size: iconSizeMd()),
            onPressed: () => _settle(n.uuid),
          ),
        ]),
      ),
    );
  }
}
