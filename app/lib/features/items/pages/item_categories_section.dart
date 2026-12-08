import '../../../data/entities.dart';
import 'package:flutter/material.dart';
import '../../../core/ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../providers.dart';

/// 单 kind 分类树（2026-09-12 分类中心统一化：从 ItemCategoriesSection 拆出——
/// kind 切换/新建种类上移到 CategoryHub 的子 tab 层，这里只管一棵树）。
class ItemKindCategoryTree extends ConsumerWidget {
  const ItemKindCategoryTree({super.key, required this.kind});

  final String kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final cats = ref.watch(itemCategoriesProvider).valueOrNull ?? const [];
    final tree = cats.where((c) => c.kind == kind).toList();
    final tops = tree.where((c) => c.parentUuid == null).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final top in tops)
          ExpansionTile(
            dense: true,
            leading: const Icon(Icons.category_outlined, size: 20),
            title: Text(l10n.categoryWithCount(
                top.name, tree.where((c) => c.parentUuid == top.uuid).length.toString())),
            trailing: IconButton(
              icon: const Icon(Icons.more_vert, size: 20),
              onPressed: () => _categoryActions(context, ref, top),
            ),
            children: [
              CategorySubRows(
                subs: [
                  for (final sub in tree.where((c) => c.parentUuid == top.uuid))
                    (uuid: sub.uuid, name: sub.name),
                ],
                onTapSub: (uuid) => _categoryActions(context, ref,
                    tree.firstWhere((c) => c.uuid == uuid)),
                addLabel: l10n.addSubOf(top.name),
                onAdd: () => _newCategory(context, ref, parent: top),
              ),
            ],
          ),
        AddRowTile(
          label: l10n.newTopCategoryKind(kindDisplayName(kind, l10n)),
          onTap: () => _newCategory(context, ref, kind: kind),
        ),
      ],
    );
  }

  Future<void> _newCategory(BuildContext context, WidgetRef ref,
      {String? kind, ItemCategory? parent}) async {
    final l10n = AppLocalizations.of(context)!;
    final name = await _prompt(
      context,
      parent == null ? l10n.newTopCategory : l10n.newSubUnder(parent.name),
      l10n.nameHint,
    );
    if (name == null || name.trim().isEmpty) return;
    await ref.read(itemDaoProvider).insertItemCategory(
          kind: kind ?? parent!.kind,
          name: name.trim(),
          parentUuid: parent?.uuid,
        );
  }

  Future<void> _categoryActions(
      BuildContext context, WidgetRef ref, ItemCategory c) async {
    final l10n = AppLocalizations.of(context)!;
    // 统一菜单件（2026-09-12：全库行操作菜单一律 showActionSheet）。
    // unify U3 拍板④：子树共享/取消入口撤除——集中在组详情共享范围树
    final action = await showActionSheet<String>(
      context,
      actions: [
        ('rename', Icons.edit_outlined, l10n.rename, danger: false),
        ('disable', Icons.block, l10n.disableKeepHistoryItems, danger: false),
      ],
    );
    if (action == null || !context.mounted) return;
    if (action == 'rename') {
      final name = await _prompt(context, l10n.renameCategory, c.name);
      if (name != null && name.trim().isNotEmpty) {
        await ref.read(itemDaoProvider).renameItemCategory(c.uuid, name.trim());
      }
    } else if (action == 'disable') {
      await ref.read(itemDaoProvider).disableItemCategory(c.uuid);
    }
  }
}

Future<String?> _prompt(BuildContext context, String title, String hint) {
  final l10n = AppLocalizations.of(context)!;
  final ctrl = TextEditingController();
  return showKeyboardSafeDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: ctrl,
        autofocus: true,
        decoration: InputDecoration(hintText: reqMark(hint)),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)),
        FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: Text(l10n.confirm)),
      ],
    ),
  );
}
