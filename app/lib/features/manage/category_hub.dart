/// 分类中心（2026-09-12 项目决策：管理页「分类」重构为子 tab 统一管理）：
/// 记账 / 各物品种类（实物、虚拟、自建…）/ 检查种类 / 指标种类——同一模式：
/// 树型域走分类树组件，字典型域走 KindListEditor（user_prefs 可同步）；
/// ＋新种类=新建物品 kind（一棵新树，零迁表）。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../data/entities.dart';
import '../../l10n/app_localizations.dart';
import '../health/health_providers.dart' show examKindLabel, metricTypeLabel;
import '../health/kind_prefs.dart';
import '../items/pages/item_categories_section.dart';
import '../items/providers.dart'
    show
        itemDaoProvider,
        itemKindsProvider,
        kindDisplayName,
        locationDictProvider;
import '../ledger/providers.dart' show daoProvider, categoriesProvider;
import '../settings/layout_prefs.dart' show prefsDaoProvider;

/// 分类中心域 scope（2026-10-09 统一验收批②：按域拆分——记账分类留
/// 记账设置；物品 kind 分类+位置词典进物品设置；检查/指标种类进健康
/// 设置；full=全量（旧区兼容）。
enum CategoryHubScope { full, ledger, items, health }

class CategoryHub extends ConsumerStatefulWidget {
  const CategoryHub({super.key, this.scope = CategoryHubScope.full});

  final CategoryHubScope scope;

  @override
  ConsumerState<CategoryHub> createState() => _CategoryHubState();
}

class _CategoryHubState extends ConsumerState<CategoryHub> {
  int _tab = 0; // 0=记账 | 1..n=物品各种类 | 末三=检查种类|指标种类|位置

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final kinds =
        ref.watch(itemKindsProvider).valueOrNull ??
        const {'physical', 'virtual'};
    final itemKindList = kinds.toList()..sort();
    // scope 过滤（labels/body 同源序：记账 | 物品 kinds | 检查 | 指标 | 位置）
    final full = [
      (l10n.navLedger, const SizedBox()), // 占位——真实 body 按 _tab 全序分发
      for (final k in itemKindList)
        (kindDisplayName(k, l10n), const SizedBox()),
      (l10n.catTabExamKinds, const SizedBox()),
      (l10n.catTabMetricKinds, const SizedBox()),
      (l10n.catTabLocations, const SizedBox()),
    ];
    final activeIdx = <int>[];
    for (var i = 0; i < full.length; i++) {
      switch (widget.scope) {
        case CategoryHubScope.full:
          activeIdx.add(i);
        case CategoryHubScope.ledger:
          if (i == 0) {
            activeIdx.add(i);
          }
        case CategoryHubScope.items:
          // 各物品 kind（1..len）+ 位置（full 序末位）
          if (i > 0 && i <= itemKindList.length || i == full.length - 1) {
            activeIdx.add(i);
          }
        case CategoryHubScope.health:
          if (i >= 1 + itemKindList.length && i <= itemKindList.length + 2) {
            activeIdx.add(i);
          }
      }
    }
    final labels = [for (final i in activeIdx) full[i].$1];
    // 全序 tab 序号（body 分发用全序 index；_tab=scope 内局部序）
    int globalOf(int local) => activeIdx[local];
    if (_tab >= labels.length) _tab = 0;
    final g = globalOf(_tab);

    // body 高度随内容自适应（2026-09-12 真机实锚：固定 420 内滚导致组尾横线
    // 不随内容延长——chips 行替代 TabBar，内容 Column 直嵌页面滚动流）
    Widget body;
    if (g == 0) {
      body = const LedgerCategoriesTree();
    } else if (g < 1 + itemKindList.length) {
      body = ItemKindCategoryTree(kind: itemKindList[g - 1]);
    } else if (g == full.length - 3) {
      body = _KindListEditor(
        provider: examKindsProvider,
        namesProvider: examKindNamesProvider,
        prefKey: kPrefExamKinds,
        emptyHint: l10n.kindListHint,
      );
    } else if (g == full.length - 2) {
      body = _KindListEditor(
        provider: metricTypesProvider,
        namesProvider: metricKindNamesProvider,
        prefKey: kPrefMetricKinds,
        emptyHint: l10n.kindListHint,
      );
    } else {
      body = const _LocationDictEditor();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: sectionPadding()),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < labels.length; i++)
                  Padding(
                    padding: EdgeInsets.only(right: fineGap()),
                    child: ChoiceChip(
                      label: Text(labels[i], maxLines: 1),
                      selected: _tab == i,
                      onSelected: (_) => setState(() => _tab = i),
                    ),
                  ),
              ],
            ),
          ),
        ),
        SizedBox(height: fineGap()),
        body,
        // ＋新种类（物品 kind：新建一棵分类树即生效——与表单下拉同源；
        // 仅 full/items scope 显示——ledger/health 域无关）
        if (widget.scope == CategoryHubScope.full ||
            widget.scope == CategoryHubScope.items)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: sectionPadding()),
            child: TextButton.icon(
              onPressed: () async {
                final name = await promptNewName(
                  context,
                  title: l10n.newKindTitle,
                  label: l10n.newKind,
                );
                if (name == null) return;
                await ref
                    .read(itemDaoProvider)
                    .insertItemCategory(
                      kind: name,
                      name: l10n.defaultCategoryName,
                    );
                ref.invalidate(itemKindsProvider);
                if (mounted) setState(() => _tab = 1);
              },
              icon: Icon(Icons.add, size: fontSizeTitle()),
              label: Text(l10n.newKind),
            ),
          ),
      ],
    );
  }
}

/// 记账分类树（从管理页迁入分类中心；两级 + 收支档）
class LedgerCategoriesTree extends ConsumerWidget {
  const LedgerCategoriesTree({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final cats = ref.watch(categoriesProvider).valueOrNull ?? const [];
    final tops = cats.where((c) => c.parentUuid == null).toList();
    List<Category> childrenOf(String parent) =>
        cats.where((c) => c.parentUuid == parent).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final top in tops)
          ExpansionTile(
            leading: Icon(
              top.kind == 'expense' ? Icons.arrow_outward : Icons.south_west,
              size: 20,
            ),
            title: Text(
              l10n.categoryWithKind(
                top.name,
                top.kind == 'expense' ? l10n.kindExpense : l10n.kindIncome,
              ),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.more_vert, size: 20),
              onPressed: () => _categoryActions(context, ref, top),
            ),
            children: [
              CategorySubRows(
                subs: [
                  for (final sub in childrenOf(top.uuid))
                    (uuid: sub.uuid, name: sub.name),
                ],
                onTapSub: (uuid) => _categoryActions(
                  context,
                  ref,
                  cats.firstWhere((c) => c.uuid == uuid),
                ),
                addLabel: l10n.addSubOf(top.name),
                onAdd: () => _addSub(context, ref, top),
              ),
            ],
          ),
        AddRowTile(
          label: l10n.newTopCategory,
          onTap: () => _addTop(context, ref),
        ),
      ],
    );
  }

  Future<void> _addTop(BuildContext context, WidgetRef ref) async {
    final result = await showKeyboardSafeDialog<(String, String)>(
      context: context,
      builder: (ctx) => const _NewCategoryDialog(),
    );
    if (result == null) return;
    await ref
        .read(daoProvider)
        .insertCategory(name: result.$1, kind: result.$2);
  }

  Future<void> _addSub(
    BuildContext context,
    WidgetRef ref,
    Category parent,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final name = await promptNewName(
      context,
      title: l10n.newSubUnder(parent.name),
      label: l10n.fieldCategory,
    );
    if (name == null) return;
    await ref
        .read(daoProvider)
        .insertCategory(name: name, kind: parent.kind, parentUuid: parent.uuid);
  }

  Future<void> _categoryActions(
    BuildContext context,
    WidgetRef ref,
    Category c,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    // 统一菜单件（2026-09-12：与种类编辑器/物品分类同一函数）
    final action = await showActionSheet<String>(
      context,
      actions: [
        ('rename', Icons.edit_outlined, l10n.rename, danger: false),
        ('disable', Icons.block, l10n.disableKeepHistory, danger: false),
      ],
    );
    if (action == null || !context.mounted) return;
    if (action == 'rename') {
      final name = await promptNewName(
        context,
        title: l10n.renameCategory,
        label: l10n.fieldCategory,
      );
      if (name != null) {
        await ref.read(daoProvider).renameCategory(c.uuid, name);
      }
    } else if (action == 'disable') {
      await ref.read(daoProvider).disableCategory(c.uuid);
    }
  }
}

class _NewCategoryDialog extends StatefulWidget {
  const _NewCategoryDialog();

  @override
  State<_NewCategoryDialog> createState() => _NewCategoryDialogState();
}

class _NewCategoryDialogState extends State<_NewCategoryDialog> {
  final _ctrl = TextEditingController();
  String _kind = 'expense';

  // 2026-12-06 UI 深审修复：State 整体无 dispose——弹层每次开关必漏
  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.newTopCategory),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'expense', label: Text(l10n.kindExpense)),
              ButtonSegment(value: 'income', label: Text(l10n.kindIncome)),
            ],
            selected: {_kind},
            onSelectionChanged: (s) => setState(() => _kind = s.first),
          ),
          SizedBox(height: rowGap()),
          TextField(
            controller: _ctrl,
            autofocus: true,
            decoration: InputDecoration(
              hintText: reqMark(l10n.categoryNameHint),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () {
            final name = _ctrl.text.trim();
            if (name.isNotEmpty) {
              Navigator.pop(context, (name, _kind));
            }
          },
          child: Text(l10n.confirm),
        ),
      ],
    );
  }
}

/// 字典型种类编辑器（检查种类/指标种类共用）：列表 + 新增 + **重命名** +
/// 删除（确认），存 user_prefs（跨端同步）。重命名只改显示名（id 稳定——
/// 历史行存 id，显示自动跟随）；删除后历史行仍显示原值（开放字符串语义）。
class _KindListEditor extends ConsumerWidget {
  const _KindListEditor({
    required this.provider,
    required this.namesProvider,
    required this.prefKey,
    required this.emptyHint,
  });

  final FutureProvider<List<KindEntry>> provider;
  final FutureProvider<Map<String, String>> namesProvider;
  final String prefKey;
  final String emptyHint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final kinds = ref.watch(provider).valueOrNull ?? const <KindEntry>[];

    Future<void> save(List<KindEntry> next) async {
      await saveKindList(ref.read(prefsDaoProvider), prefKey, next);
      ref.invalidate(provider);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            sectionPadding(),
            rowGap(),
            sectionPadding(),
            fineGap(),
          ),
          child: Text(emptyHint, style: textCaption(context)),
        ),
        for (final k in kinds)
          AppListTile(
            icon: Icons.label_outline,
            title: prefKey == kPrefExamKinds
                ? examKindLabel(
                    k.id,
                    l10n,
                    ref.watch(examKindNamesProvider).valueOrNull,
                  )
                : metricTypeLabel(
                    k.id,
                    l10n,
                    ref.watch(metricKindNamesProvider).valueOrNull,
                  ),
            iconSize: 20,
            contentPadding: EdgeInsets.symmetric(horizontal: sectionPadding()),
            dense: true,
            subtitle: k.name == k.id
                ? null
                : Padding(
                    padding: EdgeInsets.only(top: fineGap() / 2),
                    child: Text(
                      l10n.kindIdSubtitle(k.id),
                      style: textCaption(context),
                    ),
                  ),
            trailing: IconButton(
              icon: Icon(Icons.more_vert, size: fontSizeTitle()),
              onPressed: () => _action(context, ref, k, kinds, save),
            ),
          ),
        AddRowTile(
          label: l10n.kindListAdd,
          onTap: () async {
            final name = await promptNewName(
              context,
              title: l10n.kindListAdd,
              label: l10n.fieldCategory,
            );
            if (name == null) return;
            if (!kinds.any((e) => e.id == name)) {
              await save([...kinds, KindEntry(id: name, name: name)]);
            }
          },
        ),
      ],
    );
  }

  Future<void> _action(
    BuildContext context,
    WidgetRef ref,
    KindEntry k,
    List<KindEntry> kinds,
    Future<void> Function(List<KindEntry>) save,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    // 统一菜单件（与记账/物品分类同一 showActionSheet）
    final action = await showActionSheet<String>(
      context,
      actions: [
        ('rename', Icons.edit_outlined, l10n.rename, danger: false),
        ('remove', Icons.delete_outline, l10n.kindRemoveTitle, danger: true),
      ],
    );
    if (action == null || !context.mounted) return;
    if (action == 'rename') {
      final name = await promptNewName(
        context,
        title: l10n.rename,
        label: l10n.kindNewNameLabel,
      );
      if (name == null || name == k.name) return;
      await renameKind(ref.read(prefsDaoProvider), prefKey, kinds, k.id, name);
      ref.invalidate(provider);
      ref.invalidate(namesProvider);
      return;
    }
    final ok = await confirmDangerous(
      context,
      title: l10n.kindRemoveTitle,
      message: l10n.kindRemoveConfirm,
      confirmLabel: l10n.kindDeleteAction,
    );
    if (ok) {
      await save(kinds.where((x) => x.id != k.id).toList());
      ref.invalidate(namesProvider);
    }
  }
}

/// 位置词典编辑器（2026-09-12 并入分类中心：房间→收纳建议两级；词典只作
/// 表单建议，删除不影响已录入物品的位置值——与物品表单建议 chips 同源）。
class _LocationDictEditor extends ConsumerWidget {
  const _LocationDictEditor();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final dict = ref.watch(locationDictProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            sectionPadding(),
            rowGap(),
            sectionPadding(),
            fineGap(),
          ),
          child: Text(l10n.locDictHint, style: textCaption(context)),
        ),
        for (final room in dict.rooms)
          ExpansionTile(
            dense: true,
            leading: const Icon(Icons.place_outlined, size: 20),
            title: Text(room),
            trailing: IconButton(
              icon: const Icon(Icons.more_vert, size: 20),
              onPressed: () => _roomActions(context, ref, room),
            ),
            children: [
              for (final spot in dict.spotsOf(room))
                AppListTile(
                  icon: Icons.subdirectory_arrow_right,
                  title: spot,
                  iconSize: 18,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: sectionPadding(),
                  ),
                  dense: true,
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, size: 18),
                    onPressed: () async {
                      final ok = await confirmDangerous(
                        context,
                        title: l10n.locRemoveSpot,
                        message: l10n.locRemoveSpotConfirm(spot),
                        confirmLabel: l10n.kindDeleteAction,
                      );
                      if (ok) {
                        await ref
                            .read(locationDictProvider.notifier)
                            .removeSpot(room, spot);
                      }
                    },
                  ),
                ),
              AddRowTile(
                indent: true,
                label: l10n.locAddSpotOf(room),
                onTap: () async {
                  final spot = await promptNewName(
                    context,
                    title: l10n.locAddSpot,
                    label: l10n.locAddSpot,
                  );
                  if (spot == null) return;
                  await ref
                      .read(locationDictProvider.notifier)
                      .rememberSpot(room, spot);
                },
              ),
            ],
          ),
        AddRowTile(
          label: l10n.locAddRoom,
          onTap: () async {
            final room = await promptNewName(
              context,
              title: l10n.locAddRoom,
              label: l10n.locAddRoom,
            );
            if (room == null) return;
            await ref.read(locationDictProvider.notifier).rememberRoom(room);
          },
        ),
      ],
    );
  }

  Future<void> _roomActions(
    BuildContext context,
    WidgetRef ref,
    String room,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final action = await showActionSheet<String>(
      context,
      actions: [
        ('addSpot', Icons.add, l10n.locAddSpot, danger: false),
        ('remove', Icons.delete_outline, l10n.locRemoveRoom, danger: true),
      ],
    );
    if (action == null || !context.mounted) return;
    if (action == 'addSpot') {
      final spot = await promptNewName(
        context,
        title: l10n.locAddSpotOf(room),
        label: l10n.locAddSpot,
      );
      if (spot == null) return;
      await ref.read(locationDictProvider.notifier).rememberSpot(room, spot);
      return;
    }
    final ok = await confirmDangerous(
      context,
      title: l10n.locRemoveRoom,
      message: l10n.locRemoveRoomConfirm(room),
      confirmLabel: l10n.kindDeleteAction,
    );
    if (ok) {
      await ref.read(locationDictProvider.notifier).removeRoom(room);
    }
  }
}
