/// 用药计划视图 + 用药表单（MedDialog）。
// （2026-09-18 质量清洗批：自 health_page.dart 拆出，纯移动零行为变化）
library;

import '../../core/diag_log.dart' show diagLog;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/theme.dart';
import '../../core/time.dart';
import '../../core/ui.dart';
import '../../data/health_dao.dart';
import '../../l10n/app_localizations.dart';
import '../groups/shared_badge.dart';
import '../ledger/providers.dart' show dbProvider;
import '../schedule/schedule_page.dart' show notifyProvider;
import 'med_booking.dart';
import 'health_providers.dart';

/// 用药计划 Tab：用药中在前、已结束灰显；remind 开关联动通知预订
class HealthMedsView extends ConsumerWidget {
  const HealthMedsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = context.tokens;
    final meds =
        ref.watch(healthMedsProvider).valueOrNull ??
        const <HealthMedicationEntry>[];

    if (meds.isEmpty) {
      // 四轮统一律：空态不设钮——新增唯一入口=壳层 FAB
      return EmptyState(
        icon: Icons.medication_outlined,
        message: l10n.medEmpty,
      );
    }
    return ListView.builder(
      padding: EdgeInsets.only(top: fineGap(), bottom: listBottomPadding()),
      itemCount: meds.length,
      itemBuilder: (_, i) {
        final m = meds[i];
        final active = m.isActiveOn(_todayYmd());
        return RecordCard(
          child: ListTile(
            leading: Icon(
              active ? Icons.medication : Icons.medication_outlined,
              color: active ? tokens.successBright : tokens.textTertiary,
            ),
            title: Text(
              m.name,
              style: TextStyle(
                fontSize: fontSizeBase(),
                color: active ? null : tokens.textTertiary,
              ),
            ),
            // 统一行副标题（2026-10-01 验收批）：徽章独立行永不截断
            subtitle: SharedRowSubtitle(
              text: [
                if ((m.dosage ?? '').isNotEmpty) m.dosage!,
                m.times.join(' / '),
                m.endDate == null
                    ? l10n.medOngoing
                    : l10n.medEndsOn(m.endDate!),
                if (m.remind) l10n.medRemindOn,
              ].join(' · '),
              style: textCaption(context),
              groupId: m.groupId,
              ownerId: m.ownerId,
            ),
            //（2026-11-12 全屏铺开批④）
            onTap: () {
              final g = FormCloseGuard();
              showFormSheet<void>(
                context: context,
                fullscreen: true,
                fullscreenTitle: l10n.medEdit,
                onWillClose: g.intercept,
                builder: (dctx) => MedDialog(existing: m, closeGuard: g),
              );
            },
          ),
        );
      },
    );
  }

  static String _todayYmd() =>
      localYmd(appNow()); // CR-B4-007：收敛 core/time
}

/// 新增/编辑用药弹层（时刻表 chips；提醒开关打开时请求权限并全簿重排）
class MedDialog extends ConsumerStatefulWidget {
  const MedDialog({super.key, this.existing, this.closeGuard});

  final HealthMedicationEntry? existing;

  /// 全屏壳返回守卫（2026-11-12 铺开批④）。
  final FormCloseGuard? closeGuard;

  @override
  ConsumerState<MedDialog> createState() => MedDialogState();
}

class MedDialogState extends ConsumerState<MedDialog> {
  /// 弹层内联校验错误（2026-09-24 统一件，见 core/ui.dart 组注释）
  late final _errs = InlineFormErrors(setState);

  late final _name = TextEditingController(text: widget.existing?.name ?? '');
  late final _dosage = TextEditingController(
    text: widget.existing?.dosage ?? '',
  );
  late final _note = TextEditingController(text: widget.existing?.note ?? '');
  late List<String> _times;
  DateTime _start = appNow();
  DateTime? _end;
  bool _remind = false;

  bool _touched = false; // 交互即脏（2026-11-12 铺开批④）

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
    bindTextChangeListeners([_name, _dosage, _note], () => _touched = true);
    final e = widget.existing;
    if (e == null) {
      _times = ['08:00'];
    } else {
      _times = [...e.times];
      _start = DateTime.parse(e.startDate);
      _end = e.endDate == null ? null : DateTime.parse(e.endDate!);
      _remind = e.remind;
    }
  }

  @override
  void dispose() {
    widget.closeGuard?.unbind();
    _name.dispose();
    _dosage.dispose();
    _note.dispose();
    super.dispose();
  }

  String _fmt(DateTime d) => d.toIso8601String().substring(0, 10);

  Future<void> _save() async {
    final dao = ref.read(dbProvider).healthDao;
    try {
      if (widget.existing == null) {
        await dao.insertMedication(
          name: _name.text,
          dosage: _dosage.text,
          times: _times,
          startDate: _fmt(_start),
          endDate: _end == null ? null : _fmt(_end!),
          remind: _remind,
          note: _note.text,
        );
      } else {
        await dao.updateMedication(
          widget.existing!.uuid,
          name: _name.text,
          dosage: _dosage.text,
          times: _times,
          startDate: _fmt(_start),
          endDate: _end == null ? '' : _fmt(_end!), // 空串=清除=长期
          remind: _remind,
          note: _note.text,
        );
      }
      if (_remind) {
        try {
          await ref.read(notifyProvider).requestPermission();
        } catch (e) {
          diagLog.w('med-notify', '提醒权限请求失败（记录已存，提醒不生效）: $e');
        }
        await rebookMedications(ref.read(dbProvider), ref.read(notifyProvider));
      }
      if (mounted) Navigator.pop(context);
    } on ArgumentError catch (err) {
      // DAO 兜底校验内联弹层底部（2026-09-24 统一件：SnackBar 被弹层盖住）
      if (mounted) {
        // 逐字段映射（药名/时刻），其余落 form 底部
        if (err.name == 'name') {
          _errs.set('name', errorMessageOf(AppLocalizations.of(context)!, err));
        } else {
          _errs.set('form', errorMessageOf(AppLocalizations.of(context)!, err));
        }
      }
    }
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (t == null) return;
    final hhmm =
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    setState(() => _times = [..._times, hhmm]..sort());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // 验收批 2026-10-19：FormSheet 形态（键盘避让+内部滚动+动作区常驻；
    // 原 DialogScrollBody=AlertDialog 滚动包装，FormSheet 自带滚动故展开）
    final fields = Padding(
      padding: EdgeInsets.symmetric(horizontal: sectionPadding()),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // DAO 兜底校验内联（2026-09-24 统一件）
          InlineErrorText(_errs.of('form')),
          TextField(
            controller: _name,
            onChanged: (_) => _errs.clear('name'),
            decoration: InputDecoration(
              labelText: reqMark(l10n.medName),
              errorText: _errs.of('name'),
              border: const OutlineInputBorder(),
            ),
          ),
          SizedBox(height: formGap()),
          TextField(
            controller: _dosage,
            decoration: InputDecoration(
              labelText: l10n.medDosage,
              border: const OutlineInputBorder(),
            ),
          ),
          SizedBox(height: formGap()),
          // 每日时刻必填（dao 校验 1~N 个）——reqMark 统一星号（2026-09-26 批）
          Text(reqMark(l10n.medTimes), style: textCaption(context)),
          SizedBox(height: fineGap()),
          Wrap(
            spacing: fineGap(),
            runSpacing: fineGap(),
            children: [
              for (final t in _times)
                InputChip(
                  label: Text(t),
                  onDeleted: () => setState(
                    () => _times = _times.where((x) => x != t).toList(),
                  ),
                ),
              if (_times.length < medMaxTimesPerDay())
                ActionChip(label: Text(l10n.medAddTime), onPressed: _pickTime),
            ],
          ),
          SizedBox(height: formGap()),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    final d = await pickLocalDate(
                      context,
                      initialDate: _start,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (d != null && mounted) setState(() => _start = d);
                  },
                  child: Text(l10n.medStartPick(_fmt(_start))),
                ),
              ),
              SizedBox(width: formGap()),
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    final d = await pickLocalDate(
                      context,
                      initialDate: _end ?? _start,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (d != null) setState(() => _end = d);
                  },
                  child: Text(
                    _end == null
                        ? l10n.medEndPick
                        : l10n.medEndsOn(_fmt(_end!)),
                  ),
                ),
              ),
              if (_end != null)
                IconButton(
                  tooltip: l10n.medEndClear,
                  icon: const Icon(Icons.clear),
                  onPressed: () => setState(() => _end = null),
                ),
            ],
          ),
          SizedBox(height: formGap()),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.medRemind),
            value: _remind,
            onChanged: (v) => setState(() => _remind = v),
          ),
          SizedBox(height: formGap()),
          noteField(_note, l10n),
          SizedBox(height: blockGap()),
        ],
      ),
    );
    return FormSheet(
      // 全屏铺开批④：标题已上移壳 AppBar
      title: widget.closeGuard == null
          ? Text(widget.existing == null ? l10n.medAdd : l10n.medEdit)
          : null,
      actions: formDialogActions(
        context,
        onCancel: _requestClose,
        onDelete: widget.existing == null
            ? null
            : () async {
                await ref
                    .read(dbProvider)
                    .healthDao
                    .softDeleteMedication(widget.existing!.uuid);
                await rebookMedications(
                  ref.read(dbProvider),
                  ref.read(notifyProvider),
                );
                if (context.mounted) Navigator.pop(context);
              },
        onConfirm: _save,
      ),
      child: fields,
    );
  }
}

/// 用药表单直开（空态/快捷录入共用）
void showMedFormDialog(BuildContext context) {
  // 验收批 2026-10-19：AlertDialog→FormSheet（高表单键盘上推根治——同批）
  //（2026-11-12 全屏铺开批④）
  final l10n = AppLocalizations.of(context)!;
  final guard = FormCloseGuard();
  showFormSheet<void>(
    context: context,
    fullscreen: true,
    fullscreenTitle: l10n.medAdd,
    onWillClose: guard.intercept,
    builder: (dctx) => MedDialog(existing: null, closeGuard: guard),
  );
}
