/// 检查记录视图 + 检查表单（ExamDialog，照片区走 items 管线）。
// （2026-09-18 质量清洗批：自 health_page.dart 拆出，纯移动零行为变化）
library;

import 'dart:async' show unawaited;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/time.dart' show appNow;
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../data/health_dao.dart';
import '../../l10n/app_localizations.dart';
import '../groups/shared_badge.dart';
import '../ledger/providers.dart' show dbProvider;
import 'kind_prefs.dart';
import '../settings/layout_prefs.dart' show prefsDaoProvider;
import 'exam_photo_section.dart' show discardAddedPhotos;
import 'ocr/exam_items_writer.dart';
import '../items/photo_store.dart'
    show ItemPhotoMetaEntry, parsePhotoMeta, encodePhotoMeta;
import '../items/providers.dart' show photoServiceProvider;
import '../items/photo_service.dart' show PhotoService;
import '../items/attachment_field.dart' show AttachmentField;
import 'health_providers.dart';

/// 检查记录 Tab（切片5）：体检/血检/影像等，按年分组；照片附件走 items 管线
class HealthExamsView extends ConsumerWidget {
  const HealthExamsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(children: healthExamsChildren(context, ref));
  }
}

/// 检查区块 children（2026-10-12 B 批：档案格联合滚动复用）
List<Widget> healthExamsChildren(BuildContext context, WidgetRef ref) {
  final l10n = AppLocalizations.of(context)!;
  final exams =
      ref.watch(healthExamsProvider).valueOrNull ?? const <HealthExamEntry>[];

  if (exams.isEmpty) {
    return [
      // 四轮统一律：空态不设钮——新增唯一入口=壳层 FAB（档案格=新增就诊）
      EmptyState(icon: Icons.assignment_outlined, message: l10n.examEmpty),
    ];
  }
  final tokens = context.tokens;
  return yearGroupedSections<HealthExamEntry>(
    items: exams,
    dateOf: (e) => e.date,
    yearLabel: l10n.healthYearLabel,
    tileOf: (e) => RecordCard(
      // 三轮：记录卡统一（青绿大圆角——记账/物品同款）
      child: const HealthExamsView()._tile(context, ref, e, tokens, l10n),
    ), // 同文件私有可达
    tokens: tokens,
  );
}

extension HealthExamsTiles on HealthExamsView {
  Widget _tile(
    BuildContext context,
    WidgetRef ref,
    HealthExamEntry e,
    DesignTokens tokens,
    AppLocalizations l10n,
  ) {
    final photos = parsePhotoMeta(e.photoMeta);
    final firstLine = (e.items ?? e.conclusion ?? '')
        .split('\n')
        .where((l) => l.trim().isNotEmpty)
        .firstOrNull;
    return ListTile(
      leading: DateChip(e.date, tokens: tokens),
      title: Text(
        (e.org ?? '').isEmpty
            ? examKindLabel(
                e.kind,
                l10n,
                ref.watch(examKindNamesProvider).valueOrNull,
              )
            : e.org!,
        style: textBody(context),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      // Text.rich：正文+共享徽章连续语义（Row 包裹文本不导出语义树）
      // 统一行副标题（2026-10-01 验收批）：徽章独立行永不截断
      subtitle: SharedRowSubtitle(
        text: [
          examKindLabel(
            e.kind,
            l10n,
            ref.watch(examKindNamesProvider).valueOrNull,
          ),
          ?firstLine,
          if (photos.isNotEmpty) l10n.examPhotoN('${photos.length}'),
        ].join(' · '),
        style: textCaption(context),
        groupId: e.groupId,
        ownerId: e.ownerId,
      ),
      // 验收批 2026-10-19：AlertDialog→FormSheet（同批 sheet 化）
      //（2026-11-12 全屏铺开批⑤）
      onTap: () {
        final g = FormCloseGuard();
        showFormSheetViewport<void>(
          context: context,
          fullscreen: true,
          fullscreenTitle: l10n.examEdit,
          onWillClose: g.intercept,
          builder: (dctx) => ExamDialog(existing: e, closeGuard: g),
        );
      },
    );
  }
}

/// 新增/编辑检查弹层（照片区经 ExamPhotoSection，保存时 encode 落 payload）
class ExamDialog extends ConsumerStatefulWidget {
  const ExamDialog({super.key, this.existing, this.closeGuard});

  final HealthExamEntry? existing;

  /// 全屏壳返回守卫（2026-11-12 铺开批⑤）。
  final FormCloseGuard? closeGuard;

  @override
  ConsumerState<ExamDialog> createState() => ExamDialogState();
}

class ExamDialogState extends ConsumerState<ExamDialog> {
  /// 弹层内联校验错误（2026-09-24 统一件，见 core/ui.dart 组注释）
  late final _errs = InlineFormErrors(setState);

  late final _org = TextEditingController(text: widget.existing?.org ?? '');
  late final _items = TextEditingController(text: widget.existing?.items ?? '');
  late final _conclusion = TextEditingController(
    text: widget.existing?.conclusion ?? '',
  );
  late final _note = TextEditingController(text: widget.existing?.note ?? '');
  late List<ItemPhotoMetaEntry> _photos;

  /// 保存成功标记（审查 CR-B4-013）：dispose 时未提交才回收本次新增照片
  bool _committed = false;

  /// 照片服务（dispose 时 ref 不可用——initState 先取引用）
  late final PhotoService _photoSvc;

  DateTime _date = appNow();
  String _kind = 'exam';

  /// 种类字典 + 当前值兜底（编辑历史行时种类可能已不在字典——置顶防下拉失配）
  List<KindEntry> _kindsWithCurrent(WidgetRef ref) {
    final kinds = ref.watch(examKindsProvider).valueOrNull ?? kDefaultExamKinds;
    return kinds.any((e) => e.id == _kind)
        ? kinds
        : [KindEntry(id: _kind, name: _kind), ...kinds];
  }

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
    bindTextChangeListeners([_org, _items, _conclusion, _note], () => _touched = true);
    _photoSvc = ref.read(photoServiceProvider); // dispose 回收用（ref 仅此处可用）
    final e = widget.existing;
    if (e != null) {
      _date = DateTime.parse(e.date);
      _kind = e.kind;
    }
    _photos = parsePhotoMeta(widget.existing?.photoMeta);
  }

  @override
  void dispose() {
    widget.closeGuard?.unbind();
    // 审查 CR-B4-013：取消（返回/点遮罩/取消按钮）回收本次新增照片——
    // 持久化基线不动；保存成功的路径经 _committed 跳过。
    if (!_committed) {
      unawaited(
        discardAddedPhotos(
          _photoSvc,
          parsePhotoMeta(widget.existing?.photoMeta),
          _photos,
        ),
      );
    }
    _org.dispose();
    _items.dispose();
    _conclusion.dispose();
    _note.dispose();
    super.dispose();
  }

  String _fmt(DateTime d) => d.toIso8601String().substring(0, 10);

  /// 转文字写入（S2）：合并进弹层 items 编辑框（所见即所得）+ 已落库记录经
  /// DAO 常规路径即时追加（updated_at 推进）；新记录未落库→仅回填，随保存落库。
  Future<void> _appendOcrItems(String ocrText) async {
    final base = _items.text;
    _items.text = mergeExamItems(base, ocrText); // 弹层即时可见；「确认」重写同值（幂等）
    await appendExamItemsOcr(
      ref.read(dbProvider).healthDao,
      widget.existing?.uuid,
      base,
      ocrText,
    );
  }

  Future<void> _save() async {
    final dao = ref.read(dbProvider).healthDao;
    final photoMeta = encodePhotoMeta(_photos);
    await runFormSave(context, _errs, () async {
      if (widget.existing == null) {
        await dao.insertExam(
          date: _fmt(_date),
          kind: _kind,
          org: _org.text,
          items: _items.text,
          conclusion: _conclusion.text,
          photoMeta: photoMeta,
          note: _note.text,
        );
      } else {
        await dao.updateExam(
          widget.existing!.uuid,
          date: _fmt(_date),
          kind: _kind,
          org: _org.text,
          items: _items.text,
          conclusion: _conclusion.text,
          photoMeta: photoMeta ?? '', // 空串=清除照片关联（文件本体由预览删除路径清）
          note: _note.text,
        );
      }
      _committed = true; // 落库成功→dispose 不回收新增照片（审查 CR-B4-013）
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget field(TextEditingController c, String label, {int maxLines = 1}) =>
        TextField(
          controller: c,
          maxLines: maxLines,
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
          ),
        );

    // 验收批 2026-10-19：FormSheet 形态（键盘避让+内部滚动+动作区常驻）
    final fields = Padding(
      padding: EdgeInsets.symmetric(horizontal: sectionPadding()),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // DAO 兜底校验内联（2026-09-24 统一件）
          InlineErrorText(_errs.of('form')),
          OutlinedButton(
            onPressed: () async {
              final d = await pickLocalDate(
                context,
                initialDate: _date,
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
              );
              if (d != null && mounted) setState(() => _date = d);
            },
            child: Text(l10n.examDatePick(_fmt(_date))),
          ),
          SizedBox(height: formGap()),
          // 检查种类（统一件：字典可编辑可同步 + 行内新建）
          AppDropdown<String>(
            value: _kind,
            label: l10n.examKind,
            options: [
              for (final k in _kindsWithCurrent(ref))
                (
                  k.id,
                  examKindLabel(
                    k.id,
                    l10n,
                    ref.watch(examKindNamesProvider).valueOrNull,
                  ),
                ),
            ],
            onNew: () async {
              final name = await promptNewName(
                context,
                title: l10n.kindListAdd,
                label: l10n.examKind,
              );
              if (name == null) return null;
              final kinds =
                  ref.read(examKindsProvider).valueOrNull ?? kDefaultExamKinds;
              if (!kinds.any((e) => e.id == name)) {
                await saveKindList(ref.read(prefsDaoProvider), kPrefExamKinds, [
                  ...kinds,
                  KindEntry(id: name, name: name),
                ]);
                ref.invalidate(examKindsProvider);
              }
              return name;
            },
            onChanged: (v) => setState(() => _kind = v ?? 'exam'),
          ),
          SizedBox(height: formGap()),
          field(_org, l10n.examOrg),
          SizedBox(height: formGap()),
          field(_items, l10n.examItems, maxLines: 4),
          SizedBox(height: formGap()),
          field(_conclusion, l10n.examConclusion, maxLines: 2),
          SizedBox(height: formGap()),
          SizedBox(height: formGap()),
          // 附件统一区（2026-10-16 附件统一模型批）：ExamPhotoSection+
          // AttachmentField.mixed 两段并入统一件；OCR/组作用域/立即删
          // 语义经参数注入（onOcrWrite/groupId/onPhotoRemove=null 默认）
          AttachmentField(
            all: _photos,
            onAllChanged: (v) => setState(() => _photos = v),
            groupId: widget.existing?.groupId,
            onOcrWrite: _appendOcrItems,
          ),
          SizedBox(height: formGap()),
          field(_note, l10n.healthNote, maxLines: 2),
          SizedBox(height: blockGap()),
        ],
      ),
    );
    return FormSheetViewportLayout(
      // 全屏铺开批⑤：标题已上移壳 AppBar（下方原 title 行随 closeGuard 判空）
      title: widget.closeGuard == null
          ? Text(widget.existing == null ? l10n.examAdd : l10n.examEdit)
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
                    .softDeleteExam(widget.existing!.uuid);
                if (context.mounted) Navigator.pop(context);
              },
        onConfirm: _save,
      ),
      child: fields,
    );
  }
}

/// 检查表单直开（空态/快捷录入共用）
void showExamFormDialog(BuildContext context) {
  // 验收批 2026-10-19：AlertDialog→FormSheet（同批 sheet 化）
  //（2026-11-12 全屏铺开批⑤）
  final l10n = AppLocalizations.of(context)!;
  final guard = FormCloseGuard();
  showFormSheetViewport<void>(
    context: context,
    fullscreen: true,
    fullscreenTitle: l10n.examAdd,
    onWillClose: guard.intercept,
    builder: (dctx) => ExamDialog(existing: null, closeGuard: guard),
  );
}
