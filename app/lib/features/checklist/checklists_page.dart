/// 事务清单（v1.3 N3，2026-10-05 定稿：飞行员检查清单模式）：
/// 可复用清单模板（预置 6 张：旅行/医疗急救/考试/搬家/购物/居家事务）
/// + 用户自建；照单核对勾选、一键重置；E2EE 多端同步。
/// 入口=日程页 AppBar（清单=「事前准备」，与日程语义最亲）。
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

import 'dart:convert' show jsonDecode;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../data/checklist_dao.dart';
import '../../l10n/app_localizations.dart';
import '../ledger/providers.dart' show dbProvider;

final checklistsProvider = StreamProvider<List<Checklist>>((ref) {
  return ref.watch(dbProvider).checklistDao.watchAll();
});

// ============================================================
// 清单列表页
// ============================================================

class ChecklistsPage extends ConsumerWidget {
  const ChecklistsPage({super.key});

  /// 预置内容查找（重置为预置用，2026-10-06 用户需求）：uuid →
  /// [ChecklistDao.presetUuids] 索引 → 种子 JSON 对应语言条目。
  /// 找不到（非预置/资产异常）返回 null——调用方静默不出入口。
  static Future<({String title, List<Map<String, dynamic>> items})?>
  presetContentOf(String uuid, String localeName) async {
    final idx = ChecklistDao.presetUuids.indexOf(uuid);
    if (idx < 0) return null;
    try {
      final raw = await rootBundle.loadString(
        'assets/config/checklist_seeds.json',
      );
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final lists =
          (data[localeName == 'zh' ? 'zh' : 'en'] as List?) ?? const [];
      if (idx >= lists.length) return null;
      final cl = lists[idx] as Map<String, dynamic>;
      return (
        title: cl['title'] as String,
        items: [
          for (final e in (cl['items'] as List)) e as Map<String, dynamic>,
        ],
      );
    } catch (_) {
      return null; // 资产缺失/损坏：重置入口自然失效，不阻断其他功能
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final lists =
        ref.watch(checklistsProvider).valueOrNull ?? const <Checklist>[];
    final presets = lists.where((c) => c.preset).toList();
    final mine = lists.where((c) => !c.preset).toList();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.clPageTitle)),
      body: ListView(
        padding: EdgeInsets.only(bottom: listBottomPadding()),
        children: [
          if (lists.isEmpty)
            Padding(
              padding: EdgeInsets.all(sectionPadding()),
              child: Center(
                child: TextButton.icon(
                  onPressed: () => _create(context, ref),
                  icon: const Icon(Icons.playlist_add_check_outlined),
                  label: Text(l10n.clCreate),
                ),
              ),
            )
          else ...[
            if (presets.isNotEmpty) ...[
              _sectionHeader(context, l10n.clPresetSection),
              for (final c in presets) _tile(context, ref, c),
            ],
            _sectionHeader(context, l10n.clMySection),
            if (mine.isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: sectionPadding()),
                child: Text(l10n.clMyEmpty, style: textCaption(context)),
              )
            else
              for (final c in mine) _tile(context, ref, c),
          ],
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'cl-add',
        onPressed: () => _create(context, ref),
        tooltip: l10n.clCreate,
        child: const Icon(Icons.playlist_add_check_outlined),
      ),
    );
  }

  Widget _sectionHeader(BuildContext context, String text) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        sectionPadding(),
        formGap(),
        fineGap(),
        fineGap(),
      ),
      child: Text(text, style: textCaption(context)),
    );
  }

  Widget _tile(BuildContext context, WidgetRef ref, Checklist c) {
    final l10n = AppLocalizations.of(context)!;
    final done = c.items.where((i) => i.done).length;
    // 三轮：清单卡统一（青绿大圆角——记账/物品同款 RecordCard）
    return RecordCard(
      child: ListTile(
        leading: Icon(
          c.preset
              ? Icons.library_books_outlined
              : Icons.playlist_add_check_outlined,
          size: fontSizeTitle(),
          color: context.tokens.textTertiary,
        ),
        title: Text(
          c.title,
          style: textBody(context),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          c.items.any((i) => i.detail != null)
              ? l10n.clSubtitleRich(c.items.length.toString())
              : l10n.clSubtitle(c.items.length.toString()),
          style: textCaption(context),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (done > 0)
              Text('$done/${c.items.length}', style: textCaption(context)),
            // 复制（2026-10-06 用户需求：复制预置改一改=快速自建）
            IconButton(
              tooltip: l10n.clCopy,
              icon: Icon(
                Icons.content_copy,
                size: iconSizeMd(),
                color: context.tokens.textTertiary,
              ),
              onPressed: () async {
                await ref
                    .read(dbProvider)
                    .checklistDao
                    .copy(c.uuid, newTitle: '${c.title}${l10n.clCopySuffix}');
                if (context.mounted) {
                  showAppSnackBar(context, message: l10n.clCopied);
                }
              },
            ),
          ],
        ),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => ChecklistDetailPage(uuid: c.uuid)),
        ),
      ),
    );
  }

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    await showChecklistEditor(context, ref, null);
  }
}

// ============================================================
// 清单详情页（核对视图）
// ============================================================

class ChecklistDetailPage extends ConsumerStatefulWidget {
  const ChecklistDetailPage({super.key, required this.uuid});

  final String uuid;

  @override
  ConsumerState<ChecklistDetailPage> createState() =>
      _ChecklistDetailPageState();
}

class _ChecklistDetailPageState extends ConsumerState<ChecklistDetailPage> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final lists =
        ref.watch(checklistsProvider).valueOrNull ?? const <Checklist>[];
    final c = lists.where((x) => x.uuid == widget.uuid).firstOrNull;
    if (c == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(l10n.clGone)),
      );
    }
    final done = c.items.where((i) => i.done).length;
    final all = c.items.length;
    // 带说明的条目索引（一键展开/收起的作用集，2026-10-06 用户需求）
    final detailIdx = [
      for (var i = 0; i < c.items.length; i++)
        if (c.items[i].detail != null && c.items[i].detail!.isNotEmpty) i,
    ];
    final allOpen = detailIdx.isNotEmpty && detailIdx.every(_expanded.contains);
    return Scaffold(
      appBar: AppBar(
        title: Text(c.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          if (detailIdx.isNotEmpty)
            IconButton(
              tooltip: allOpen ? l10n.clCollapseAll : l10n.clExpandAll,
              icon: Icon(allOpen ? Icons.unfold_less : Icons.unfold_more),
              onPressed: () => setState(() {
                if (allOpen) {
                  _expanded.clear();
                } else {
                  _expanded.addAll(detailIdx);
                }
              }),
            ),
          IconButton(
            tooltip: l10n.clEdit,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => showChecklistEditor(context, ref, c),
          ),
        ],
      ),
      body: ListView.builder(
        padding: EdgeInsets.only(bottom: listBottomPadding()),
        itemCount: all,
        itemBuilder: (context, i) {
          final item = c.items[i];
          return _itemTile(context, ref, c, item, i);
        },
      ),
      bottomNavigationBar: all == 0
          ? null
          : SafeArea(
              child: Padding(
                padding: EdgeInsets.all(sectionPadding()),
                child: Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(radiusCard()),
                        child: LinearProgressIndicator(
                          value: all == 0 ? 0 : done / all,
                          minHeight: 6,
                        ),
                      ),
                    ),
                    SizedBox(width: formGap()),
                    Text(
                      '$done / $all',
                      style: TextStyle(
                        fontSize: fontSizeBase(),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: formGap()),
                    // 一键重置（2026-10-06 验收反馈：AppBar 图标看不到——
                    // 挪到底部进度旁常驻大按钮）
                    FilledButton.tonalIcon(
                      onPressed: done == 0
                          ? null
                          : () async {
                              await ref
                                  .read(dbProvider)
                                  .checklistDao
                                  .resetChecks(widget.uuid);
                              if (context.mounted) {
                                showAppSnackBar(
                                  context,
                                  message: l10n.clResetDone,
                                );
                              }
                            },
                      icon: Icon(Icons.restart_alt, size: iconSizeMd()),
                      label: Text(l10n.clResetChecks),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  /// 展开态（2026-10-06 UI/UX 统一批交互重设计，项目决策）：
  /// **整行点击=勾选**（飞行员清单语义——核对是主操作，全行热区）；
  /// 说明展开只走右侧 chevron 独立按钮（仅有说明的条目显示）；展开块=
  /// 缩进+左侧引导线+caption 样式，与标题拉开信息层级（治「堆叠看不清」）。
  final Set<int> _expanded = {};

  Widget _itemTile(
    BuildContext context,
    WidgetRef ref,
    Checklist c,
    ChecklistItem item,
    int i,
  ) {
    final open = _expanded.contains(i);
    final hasDetail = item.detail != null && item.detail!.isNotEmpty;
    return ListTile(
      leading: Checkbox(
        value: item.done,
        onChanged: (_) =>
            ref.read(dbProvider).checklistDao.toggleItem(widget.uuid, i),
      ),
      title: Text(
        item.title,
        style: textBody(context).copyWith(
          decoration: item.done ? TextDecoration.lineThrough : null,
          color: item.done ? context.tokens.textTertiary : null,
        ),
      ),
      subtitle: open && hasDetail
          ? Container(
              margin: EdgeInsets.only(top: fineGap()),
              padding: EdgeInsets.only(left: formGap()),
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(
                    color: context.tokens.textTertiary,
                    width: indentGuideWidth(),
                  ),
                ),
              ),
              child: Text(item.detail!, style: textCaption(context)),
            )
          : null,
      trailing: hasDetail
          ? IconButton(
              icon: Icon(
                open ? Icons.expand_less : Icons.expand_more,
                size: fontSizeTitle(),
              ),
              color: context.tokens.textTertiary,
              onPressed: () => setState(() {
                if (!_expanded.remove(i)) _expanded.add(i);
              }),
            )
          : null,
      // 点行=勾选（大热区主操作）；展开只走 chevron——两者互不误触
      onTap: () => ref.read(dbProvider).checklistDao.toggleItem(widget.uuid, i),
      contentPadding: EdgeInsets.symmetric(
        horizontal: sectionPadding(),
        vertical: 2,
      ),
    );
  }
}

// ============================================================
// 清单编辑器（新建/编辑：标题 + 条目[标题+可选说明]动态增删）
// 2026-12-06 State 化重构（UI 深审技术债根治）：控制器组由
// _ChecklistEditorForm 的 State 持有——dispose 随 State 卸载（框架保证
// 弹层动画播完后销毁=e2ee_section _E2eePassDialog 先例）；确定时返回
// 数据快照（_EditorSnapshot），外层函数用快照落库（控制器销毁后快照
// 仍可用——原函数式控制器的「保存读 text 与 dispose 时序冲突」根源消除）
// ============================================================

class _EditorSnapshot {
  const _EditorSnapshot(this.title, this.items, this.didReset);
  final String title;
  final List<ChecklistItem> items;
  final bool didReset;
}

Future<void> showChecklistEditor(
  BuildContext context,
  WidgetRef ref,
  Checklist? existing,
) async {
  final l10n = AppLocalizations.of(context)!;
  final guard = FormCloseGuard();
  final snap = await showFormSheetViewport<_EditorSnapshot?>(
    context: context,
    fullscreen: true,
    fullscreenTitle: l10n.clCreateTitle,
    onWillClose: guard.intercept,
    // 验收批 2026-10-19：自写 modal→FormSheet 统一件（用户实锚：条目少时
    // Expanded 撑满 0.8 高——「添加条目」与「确定」间大段空白；统一容器
    // 后内容自适应高度，条目多时 FormSheet 自带内滚+高度上限）
    builder: (ctx) => _ChecklistEditorForm(existing: existing, guard: guard),
  );
  if (snap == null) return; // 取消（含守卫拦截）/校验失败
  final dao = ref.read(dbProvider).checklistDao;
  if (existing == null) {
    await dao.insert(title: snap.title, items: snap.items);
  } else {
    // 保留未改条目的勾选状态：标题匹配的沿用 done（重置后全清——出厂态）
    final old = snap.didReset
        ? const <String, bool>{}
        : {for (final i in existing.items) i.title: i.done};
    await dao.save(
      existing.uuid,
      title: snap.title,
      items: [
        for (final b in snap.items)
          ChecklistItem(
            title: b.title,
            detail: b.detail,
            done: old[b.title] ?? false,
          ),
      ],
    );
  }
  ref.invalidate(checklistsProvider);
  if (context.mounted) {
    showAppSnackBar(
      context,
      message: existing == null ? l10n.clCreated : l10n.clSaved,
    );
  }
}

/// 清单编辑器弹层体（State 持控制器组——生命周期=弹层动画，见文件头批注）
class _ChecklistEditorForm extends StatefulWidget {
  const _ChecklistEditorForm({required this.existing, required this.guard});

  final Checklist? existing;
  final FormCloseGuard guard;

  @override
  State<_ChecklistEditorForm> createState() => _ChecklistEditorFormState();
}

class _ChecklistEditorFormState extends State<_ChecklistEditorForm> {
  late final TextEditingController title =
      TextEditingController(text: widget.existing?.title ?? '');
  // 新建预置一条空行（零条目启动=用户还得先点「添加」，多一步无意义）
  late final items = <(TextEditingController, TextEditingController)>[
    if (widget.existing == null) (TextEditingController(), TextEditingController()),
    for (final i in (widget.existing?.items ?? const <ChecklistItem>[]))
      (
        TextEditingController(text: i.title),
        TextEditingController(text: i.detail ?? ''),
      ),
  ];
  // 弹层内做过「重置为预置」=保存时勾选全清（出厂内容；否则同标题沿用
  // 勾选的逻辑会把旧勾选带回归零后的出厂条目——2026-10-06 自查实锚）
  var didReset = false;

  @override
  void initState() {
    super.initState();
    widget.guard.bind(_confirmClose);
  }

  @override
  void dispose() {
    // 框架时机=弹层退出动画播完后（State 化根治的核心收益）
    widget.guard.unbind();
    title.dispose();
    for (final c in items) {
      c.$1.dispose();
      c.$2.dispose();
    }
    super.dispose();
  }

  bool get _touched =>
      title.text.trim().isNotEmpty ||
      items.any((c) => c.$1.text.trim().isNotEmpty || c.$2.text.isNotEmpty) ||
      didReset;

  Future<bool> _confirmClose() async {
    if (!_touched) return true;
    final l10n = AppLocalizations.of(context)!;
    return confirmDialog(context,
        message: l10n.formDiscardChangesHint,
        confirmLabel: l10n.formDiscardChangesConfirm,
        confirmColor: Theme.of(context).colorScheme.error);
  }

  Future<bool> _validate() async {
    final l10n = AppLocalizations.of(context)!;
    if (title.text.trim().isEmpty) {
      await showKeyboardSafeDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          content: Text(l10n.clErrTitleEmpty),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: Text(l10n.confirm),
            ),
          ],
        ),
      );
      return false;
    }
    if (items.where((it) => it.$1.text.trim().isNotEmpty).isEmpty) {
      await showKeyboardSafeDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          content: Text(l10n.clErrNoItems),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: Text(l10n.confirm),
            ),
          ],
        ),
      );
      return false;
    }
    return true;
  }

  Future<void> _confirm() async {
    if (!await _validate()) return;
    if (!mounted) return;
    final built = [
      for (final it in items)
        if (it.$1.text.trim().isNotEmpty)
          ChecklistItem(
            title: it.$1.text,
            detail: it.$2.text.trim().isEmpty ? null : it.$2.text,
            done: false,
          ),
    ];
    Navigator.pop(context, _EditorSnapshot(title.text, built, didReset));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final existing = widget.existing;
    final fields = Padding(
      padding: EdgeInsets.symmetric(horizontal: sectionPadding()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: title,
            autofocus: existing == null,
            decoration: InputDecoration(
              labelText: reqMark(l10n.clFieldTitle),
              border: const OutlineInputBorder(),
            ),
          ),
          SizedBox(height: formGap()),
          // 条目拖拽排序（2026-10-06 用户需求）：与布局编辑器同款
          // ReorderableListView.builder+onReorderItem（已修正索引，
          // listReordered 纯函数落位——统一模式）。TextField 行长按
          // =文本选择，故拖拽只走行首把手（DragStartListener 即按即拖）。
          // 验收批 2026-10-18：「添加条目」改**内容流末位**（紧贴最后
          // 一条）；2026-10-19 高度上限（shrinkWrap 无界=FormSheet 滚动
          // 嵌套失效实锚——超长条目自身内滚，短列表贴合无空白）。
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: clItemsMaxHeight()),
            child: ReorderableListView.builder(
              shrinkWrap: true,
              itemCount: items.length + 1, // +1=尾部「添加条目」行
              onReorderItem: (o, n) {
                setState(() {
                  // n 含添加行索引空间：clamp 到条目界内（尾插合法）
                  final next = listReordered(
                    items,
                    o,
                    n.clamp(0, items.length),
                  );
                  items
                    ..clear()
                    ..addAll(next);
                });
              },
              itemBuilder: (ctx, i) {
                // 尾部添加行（不可拖/无把手——内容流内新增入口）
                if (i == items.length) {
                  return Padding(
                    key: const ValueKey('cl-add-row'),
                    padding: EdgeInsets.only(bottom: formGap()),
                    child: OutlinedButton.icon(
                      onPressed: () => setState(
                        () => items.add((
                          TextEditingController(),
                          TextEditingController(),
                        )),
                      ),
                      icon: const Icon(Icons.add),
                      label: Text(l10n.clAddItem),
                    ),
                  );
                }
                // key=控制器对身份（记录结构等值）：随条目移动而非位置
                return Padding(
                  key: ValueKey(items[i]),
                  padding: EdgeInsets.only(bottom: formGap()),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ReorderableDragStartListener(
                        index: i,
                        child: Padding(
                          padding: EdgeInsets.only(top: fineGap()),
                          child: Icon(
                            Icons.drag_handle,
                            size: iconSizeMd(),
                            color: ctx.tokens.textTertiary,
                          ),
                        ),
                      ),
                      SizedBox(width: fineGap()),
                      Expanded(
                        child: Column(
                          children: [
                            TextField(
                              controller: items[i].$1,
                              decoration: InputDecoration(
                                labelText: '\${l10n.clFieldItem} \${i + 1}',
                                isDense: true,
                                border: const OutlineInputBorder(),
                              ),
                            ),
                            SizedBox(height: fineGap()),
                            TextField(
                              controller: items[i].$2,
                              maxLines: 2,
                              decoration: InputDecoration(
                                labelText: l10n.clFieldDetail,
                                isDense: true,
                                border: const OutlineInputBorder(),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.remove_circle_outline,
                          size: iconSizeMd(),
                          color: Theme.of(ctx).colorScheme.error,
                        ),
                        onPressed: items.length == 1
                            ? null
                            : () => setState(() => items.removeAt(i)),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          // 重置为预置（2026-10-06 用户需求：编辑预置清单搞错/搞漏可
          // 恢复出厂——只影响这一张清单；自建/副本无出厂内容不出入口）。
          // 弹层内重置=只改输入框，确定才落库（取消=放弃重置）。
          if (existing?.preset == true) ...[
            SizedBox(height: formGap()),
            OutlinedButton.icon(
              onPressed: () async {
                final okReset = await confirmDangerous(
                  context,
                  message: l10n.clResetPresetConfirm,
                  confirmLabel: l10n.clResetPreset,
                );
                if (!okReset) return;
                final p = await ChecklistsPage.presetContentOf(
                  existing!.uuid,
                  l10n.localeName,
                );
                if (p == null) return;
                didReset = true;
                setState(() {
                  title.text = p.title;
                  // 此分支立即 dispose 旧控制器是历史时序（重置为预置用例
                  // 钉死勿改——同帧换绑的 FakeAsync 时序与 Reorderable 动画
                  // 兼容已验证）
                  for (final c in items) {
                    c.$1.dispose();
                    c.$2.dispose();
                  }
                  items
                    ..clear()
                    ..addAll([
                      for (final e in p.items)
                        (
                          TextEditingController(text: e['t'] as String),
                          TextEditingController(
                            text: (e['d'] as String?) ?? '',
                          ),
                        ),
                    ]);
                });
              },
              icon: Icon(
                Icons.restart_alt,
                size: iconSizeMd(),
                color: Theme.of(context).colorScheme.error,
              ),
              label: Text(l10n.clResetPreset),
            ),
          ],
          SizedBox(height: blockGap()),
        ],
      ),
    );
    return FormSheetViewportLayout(
      title: Text(
        existing == null ? l10n.clCreateTitle : l10n.clEditTitle(existing.title),
      ),
      actions: formDialogActions(
        context,
        onConfirm: _confirm,
      ),
      child: fields,
    );
  }
}

