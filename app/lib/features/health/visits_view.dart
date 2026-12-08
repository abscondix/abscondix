/// 就诊记录视图 + 分段表单（VisitDialog）。
// （2026-09-18 质量清洗批：自 health_page.dart 拆出，纯移动零行为变化）
library;
import '../../core/diag_log.dart' show diagLog;
import 'dart:async' show unawaited;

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
import '../schedule/schedule_page.dart' show notifyProvider, rescheduleNotify;
import '../items/attachment_field.dart' show AttachmentField;
import '../items/photo_store.dart'
    show ItemPhotoMetaEntry, parsePhotoMeta, encodePhotoMeta;
import '../items/providers.dart' show photoServiceProvider;
import '../items/photo_service.dart' show PhotoService;
import 'exam_photo_section.dart' show discardAddedPhotos;
import 'health_providers.dart';

/// 就诊记录编辑入口（跨域跳转/命令面板用——P2b UI 级跳转）
Future<void> showVisitFormDialog(BuildContext context, [HealthVisitEntry? existing]) {
  //（2026-11-12 全屏铺开批⑤）
  final l10n = AppLocalizations.of(context)!;
  final guard = FormCloseGuard();
  return showFormSheetViewport(
      context: context,
      fullscreen: true,
      fullscreenTitle: existing == null ? l10n.healthAdd : l10n.healthEdit,
      onWillClose: guard.intercept,
      builder: (_) => VisitDialog(existing: existing, closeGuard: guard));
}

/// 就诊记录 Tab
class HealthVisitsView extends ConsumerWidget {
  const HealthVisitsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(children: healthVisitsChildren(context, ref));
  }
}

/// 就诊区块 children（2026-10-12 B 批：健康三格合并——档案格联合滚动复用；
/// 空态=任务卡进滚动流）
List<Widget> healthVisitsChildren(BuildContext context, WidgetRef ref) {
  final l10n = AppLocalizations.of(context)!;
  final visits =
      ref.watch(healthVisitsProvider).valueOrNull ?? const <HealthVisitEntry>[];

  if (visits.isEmpty) {
    return [
      // 四轮统一律：空态不设钮——新增唯一入口=壳层 FAB（档案格=新增就诊）
      EmptyTaskCard(message: l10n.healthEmpty),
    ];
  }
  return const HealthVisitsView()
      ._grouped(context, ref, visits, l10n); // 同文件私有可达
}

extension HealthVisitsTiles on HealthVisitsView {
  /// 按年分组倒序
  List<Widget> _grouped(
      BuildContext context, WidgetRef ref, List<HealthVisitEntry> visits, AppLocalizations l10n) {
    final tokens = context.tokens;
    return yearGroupedSections<HealthVisitEntry>(
        items: visits,
        dateOf: (v) => v.date,
        yearLabel: l10n.healthYearLabel,
        tileOf: (v) => RecordCard(child: _tile(context, ref, v, tokens, l10n)), // 四轮：记录卡统一
        tokens: tokens);
  }

  Widget _tile(BuildContext context, WidgetRef ref, HealthVisitEntry v,
      DesignTokens tokens, AppLocalizations l10n) {
    return ListTile(
      leading: DateChip(v.date, tokens: tokens),
      title: Text(
        v.listTitle.isEmpty ? l10n.healthVisitFallback : v.listTitle,
        style:  textBody(context),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      // 统一行副标题（2026-10-01 验收批）：徽章独立行永不截断
      subtitle: SharedRowSubtitle(
        text: [
          if ((v.department ?? '').isNotEmpty) v.department!,
          if ((v.doctor ?? '').isNotEmpty) v.doctor!,
          if ((v.diagnosis ?? '').isNotEmpty) v.diagnosis!,
          if (v.followupDate != null) l10n.healthFollowupOn(v.followupDate!),
        ].join(' · '),
        style: textCaption(context),
        // 信息型副标题不截断（2026-10-28 审计批：原 maxLines 2 硬切）
        groupId: v.groupId,
        ownerId: v.ownerId,
      ),
      trailing: v.followupDate == null
          ? null
          : (v.followupScheduleUuid == null
              ? IconButton(
                  icon: Icon(Icons.event_available_outlined, color: tokens.successBright),
                  tooltip: l10n.healthFollowupGen,
                  onPressed: () => _genFollowup(context, ref, v, l10n),
                )
              : Tooltip(
                  message: l10n.healthFollowupDone,
                  child: Icon(Icons.event_available, color: tokens.successBright),
                )),
      onTap: () => showVisitFormDialog(context, v),
    );
  }

  /// 复诊生成在途守卫（审查 CR-B4-012）：快速双击旧实现会插两条日程，
  /// 第二条回填 followupScheduleUuid 后第一条成孤儿；按 visit uuid 忽略重复。
  static final _followupBusy = <String>{};

  /// 复诊日期 → 一键生成日程条目（kind=event，提前 1 天 09:00 提醒）
  Future<void> _genFollowup(
      BuildContext context, WidgetRef ref, HealthVisitEntry v, AppLocalizations l10n) async {
    if (!_followupBusy.add(v.uuid)) return;
    try {
      await _genFollowupInner(context, ref, v, l10n);
    } finally {
      _followupBusy.remove(v.uuid);
    }
  }

  Future<void> _genFollowupInner(
      BuildContext context, WidgetRef ref, HealthVisitEntry v, AppLocalizations l10n) async {
    final db = ref.read(dbProvider);
    final where = [
      if (v.listTitle.isNotEmpty) v.listTitle,
      if ((v.department ?? '').isNotEmpty) v.department!,
    ].join(' · ');
    final suuid = await db.scheduleDao.insertEntry(
        title: l10n.healthFollowupSchTitle(where.isEmpty ? l10n.healthVisitFallback : where),
        date: v.followupDate!,
        kind: 'event',
        remindMinutes: followupRemindMinutes());
    await db.healthDao.setFollowupSchedule(v.uuid, suuid);
    // 通知联动（带提醒先请求权限；失败不阻断记录生成）
    try {
      await ref.read(notifyProvider).requestPermission();
      final saved = await db.scheduleDao.entryByUuid(suuid);
      await rescheduleNotify(ref, saved,
          bodyOf: (t) => t.contains('-') ? l10n.schStartsAtDay(t) : l10n.schStartsAt(t));
    } catch (e) {
      // 2026-12-06 UI 深审修复：整段吞错=用户以为有提醒实际没有（权限拒/调度失败）
      diagLog.w('visit-notify', '复诊提醒创建失败（记录已存）: $e');
    }
    if (context.mounted) {
      showAppSnackBar(context, message: l10n.healthFollowupDone);
    }
  }
}

/// 新增/编辑就诊弹层
class VisitDialog extends ConsumerStatefulWidget {
  const VisitDialog({super.key, this.existing, this.closeGuard});

  final HealthVisitEntry? existing;

  /// 全屏壳返回守卫（2026-11-12 铺开批⑤）。
  final FormCloseGuard? closeGuard;

  @override
  ConsumerState<VisitDialog> createState() => VisitDialogState();
}

class VisitDialogState extends ConsumerState<VisitDialog> {
  /// 弹层内联校验错误（2026-09-24 统一件，见 core/ui.dart 组注释）
  late final _errs = InlineFormErrors(setState);

  late final _org = TextEditingController(text: widget.existing?.org ?? '');
  late final _department = TextEditingController(text: widget.existing?.department ?? '');
  late final _doctor = TextEditingController(text: widget.existing?.doctor ?? '');
  late final _complaint = TextEditingController(text: widget.existing?.chiefComplaint ?? '');
  late final _diagnosis = TextEditingController(text: widget.existing?.diagnosis ?? '');
  late final _treatment = TextEditingController(text: widget.existing?.treatment ?? '');
  late final _note = TextEditingController(text: widget.existing?.note ?? '');
  DateTime _date = appNow();
  DateTime? _followup;

  // 附件统一区（2026-10-16 附件统一模型批·就诊补挂）：照片/文本/录音/视频
  // ——photo_meta 同 items/exams 契约，records 路由零迁表
  late List<ItemPhotoMetaEntry> _photos =
      parsePhotoMeta(widget.existing?.photoMeta);

  /// 保存成功标记（CR-B4-013 同源）：dispose 时未提交才回收本次新增
  bool _committed = false;

  /// 照片服务（dispose 时 ref 不可用——initState 先取引用）
  late final PhotoService _photoSvc;

  bool _touched = false; // 交互即脏（2026-11-12 铺开批⑤）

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
    bindTextChangeListeners([_org, _department, _doctor, _complaint,
        _diagnosis, _treatment, _note], () => _touched = true);
    _photoSvc = ref.read(photoServiceProvider); // dispose 回收用（ref 仅此处可用）
    final e = widget.existing;
    if (e != null) {
      _date = DateTime.parse(e.date);
      _followup = e.followupDate == null ? null : DateTime.parse(e.followupDate!);
    }
  }

  @override
  void dispose() {
    widget.closeGuard?.unbind();
    // CR-B4-013 同源：取消时回收本次新增附件文件（持久化基线不动）
    if (!_committed) {
      unawaited(discardAddedPhotos(_photoSvc,
          parsePhotoMeta(widget.existing?.photoMeta), _photos));
    }
    _org.dispose();
    _department.dispose();
    _doctor.dispose();
    _complaint.dispose();
    _diagnosis.dispose();
    _treatment.dispose();
    _note.dispose();
    super.dispose();
  }

  String _fmt(DateTime d) => localYmd(d); // CR-B4-007：收敛 core/time

  Future<void> _save() async {
    final dao = ref.read(dbProvider).healthDao;
    final photoMeta = encodePhotoMeta(_photos);
    await runFormSave(context, _errs, () async {
      if (widget.existing == null) {
        await dao.insertEntry(
          date: _fmt(_date),
          org: _org.text,
          department: _department.text,
          doctor: _doctor.text,
          chiefComplaint: _complaint.text,
          diagnosis: _diagnosis.text,
          treatment: _treatment.text,
          followupDate: _followup == null ? null : _fmt(_followup!),
          note: _note.text,
          photoMeta: photoMeta,
        );
      } else {
        await dao.updateEntry(
          widget.existing!.uuid,
          date: _fmt(_date),
          org: _org.text,
          department: _department.text,
          doctor: _doctor.text,
          chiefComplaint: _complaint.text,
          diagnosis: _diagnosis.text,
          treatment: _treatment.text,
          followupDate: _followup == null ? '' : _fmt(_followup!), // 空串=清除
          note: _note.text,
          photoMeta: photoMeta ?? '', // 空串=清除照片关联（文件本体由预览删除路径清）
        );
      }
      _committed = true; // 落库成功→dispose 不回收新增照片（CR-B4-013）
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Future<DateTime?> pick(DateTime? cur) => showDatePicker(
        context: context,
        initialDate: cur ?? appNow(),
        firstDate: DateTime(2000),
        lastDate: DateTime(2100));

    Widget field(TextEditingController c, String label, {int maxLines = 1}) => TextField(
          controller: c,
          maxLines: maxLines,
          decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        );

    // 交互 P2：长表单改分段 bottom sheet（基础→详情→关联），窄屏全宽友好
    return FormSheetViewportLayout(
      // 全屏铺开批⑤：标题已上移壳 AppBar
      title: widget.closeGuard == null
          ? Text(widget.existing == null ? l10n.healthAdd : l10n.healthEdit)
          : null,
      actions: formDialogActions(context,
          onCancel: _requestClose,
          onDelete: widget.existing == null
              ? null
              : () async {
                  await ref.read(dbProvider).healthDao.softDeleteEntry(widget.existing!.uuid);
                  if (context.mounted) Navigator.pop(context);
                },
          onConfirm: _save),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: sectionPadding()),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FormSegmentHeader(l10n.segBasic,
                icon: Icons.info_outline, first: true),
            OutlinedButton(
              onPressed: () async {
                final d = await pick(_date);
                if (d != null && mounted) setState(() => _date = d);
              },
              child: Text(l10n.healthDatePick(_fmt(_date))),
            ),
            SizedBox(height: formGap()),
            // DAO 兜底校验内联（2026-09-24 统一件）
            InlineErrorText(_errs.of('form')),
            field(_org, l10n.healthOrg),
            SizedBox(height: formGap()),
            field(_department, l10n.healthDepartment),
            SizedBox(height: formGap()),
            field(_doctor, l10n.healthDoctor),
            FormSegmentHeader(l10n.segDetail, icon: Icons.notes_outlined),
            field(_complaint, l10n.healthChiefComplaint, maxLines: 2),
            SizedBox(height: formGap()),
            field(_diagnosis, l10n.healthDiagnosis, maxLines: 2),
            SizedBox(height: formGap()),
            field(_treatment, l10n.healthTreatment, maxLines: 2),
            SizedBox(height: formGap()),
            field(_note, l10n.healthNote, maxLines: 2),
            FormSegmentHeader(l10n.segLink, icon: Icons.event_available_outlined),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      final d = await pick(_followup);
                      if (d != null && mounted) setState(() => _followup = d);
                    },
                    child: Text(_followup == null
                        ? l10n.healthFollowupPick
                        : l10n.healthFollowupOn(_fmt(_followup!))),
                  ),
                ),
                if (_followup != null) ...[
                  SizedBox(width: formGap()),
                  IconButton(
                    tooltip: l10n.healthFollowupClear,
                    icon: const Icon(Icons.clear),
                    onPressed: () => setState(() => _followup = null),
                  ),
                ],
              ],
            ),
            // 附件统一区（2026-10-16 附件统一模型批·就诊补挂）：
            // 删除=立即物理删（exam 同款默认语义）
            FormSegmentHeader(l10n.segExtra, icon: Icons.attach_file_outlined),
            AttachmentField(
              all: _photos,
              onAllChanged: (v) => setState(() => _photos = v),
              groupId: widget.existing?.groupId,
            ),
            SizedBox(height: blockGap()),
          ],
        ),
      ),
    );
  }
}
