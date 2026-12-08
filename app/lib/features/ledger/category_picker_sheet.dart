/// 分类单栏选择弹层（2026-12-06 负责人批：原一级/二级两连下拉不方便——
/// 改「一个分类栏：显示一级分类，点选某个一级即自动展开其二级」）。
///
/// 交互（负责人原话语义）：
/// - 列表=一级分类；点选一级 → 该一级下有二级=展开显示二级子行；
///   无二级=直接选定该一级
/// - 已展开的一级再点一次=选定「就用这一级」（不带二级）
/// - 展开的二级子行点选=选定二级
/// - 行内新建：顶部「新建一级」+展开区尾部「新建二级」（挂当前展开的一级）
/// 弹层返回选中的 categoryUuid（null=取消）——选中态回显由调用方渲染。
library;

import 'package:flutter/material.dart';

import '../../core/config.dart';
import '../../core/theme.dart';
import '../../data/entities.dart';
import '../../l10n/app_localizations.dart';

/// 弹出分类选择。[categories]=当前 kind 的候选分类全集（调用方已过滤）；
/// [selectedUuid]=进入时选中（含二级——反推展开态）；[onNewTop]/[onNewSub]=
/// 行内新建回调（返回新分类 uuid，弹层直接回选；null=取消）。返回选中的
/// categoryUuid（null=取消未改）。
Future<String?> showCategoryPickerSheet(
  BuildContext context, {
  required List<Category> categories,
  String? selectedUuid,
  Future<String?> Function()? onNewTop,
  Future<String?> Function(String topUuid)? onNewSub,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _CategoryPickerSheet(
        categories: categories,
        selectedUuid: selectedUuid,
        onNewTop: onNewTop,
        onNewSub: onNewSub),
  );
}

class _CategoryPickerSheet extends StatefulWidget {
  const _CategoryPickerSheet(
      {required this.categories, this.selectedUuid, this.onNewTop, this.onNewSub});

  final List<Category> categories;
  final String? selectedUuid;
  final Future<String?> Function()? onNewTop;
  final Future<String?> Function(String topUuid)? onNewSub;

  @override
  State<_CategoryPickerSheet> createState() => _CategoryPickerSheetState();
}

class _CategoryPickerSheetState extends State<_CategoryPickerSheet> {
  late final String? _selected = widget.selectedUuid;
  late final List<Category> _tops = widget.categories
      .where((c) => c.parentUuid == null)
      .toList()
    ..sort((a, b) => a.name.compareTo(b.name));

  /// 当前展开的一级 uuid（进入时=选中所属一级；null=无展开）
  String? _expanded;

  List<Category> _subsOf(String topUuid) => widget.categories
      .where((c) => c.parentUuid == topUuid)
      .toList()
    ..sort((a, b) => a.name.compareTo(b.name));

  @override
  void initState() {
    super.initState();
    final cur = widget.categories
        .where((c) => c.uuid == widget.selectedUuid)
        .firstOrNull;
    _expanded = cur == null ? null : (cur.parentUuid ?? cur.uuid);
  }

  void _select(String uuid) => Navigator.pop(context, uuid);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final subNameOf = <String, String>{
      for (final c in widget.categories)
        if (c.parentUuid != null) c.uuid: c.name,
    };
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
            left: sectionPadding(),
            right: sectionPadding(),
            top: blockGap(),
            bottom: MediaQuery.viewInsetsOf(context).bottom + blockGap()),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.only(bottom: formGap()),
              child: Text(l10n.categoryPickerTitle,
                  style: textSubtitle(context)),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final t in _tops) ..._topRows(t, subNameOf),
                  if (widget.onNewTop != null)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.add, size: iconSizeSm()),
                      title: Text(l10n.newCategoryInline,
                          style: textBodySecondary(context)),
                      onTap: () async {
                        final nav = Navigator.of(context);
                        final v = await widget.onNewTop!();
                        if (v != null) nav.pop(v);
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _topRows(Category t, Map<String, String> subNameOf) {
    final l10n = AppLocalizations.of(context)!;
    final subs = _subsOf(t.uuid);
    final expanded = _expanded == t.uuid;
    final selectedHere = _selected == t.uuid ||
        subs.any((s) => s.uuid == _selected);
    return [
      ListTile(
        dense: true,
        contentPadding: EdgeInsets.zero,
        title: Text(t.name, style: textBody(context)),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          if (selectedHere)
            Icon(Icons.check, size: iconSizeSm(), color: context.tokens.textPrimary),
          Icon(expanded && subs.isNotEmpty ? Icons.expand_less : Icons.expand_more,
              size: iconSizeSm()),
        ]),
        onTap: () => setState(() {
          if (!expanded && subs.isNotEmpty) {
            _expanded = t.uuid; // 首点：展开二级
            return;
          }
          // 无二级（首点即选）或已展开（再点=就用这一级）
          _select(t.uuid);
        }),
      ),
      if (expanded) ...[
        for (final s in subs)
          Padding(
            padding: EdgeInsets.only(left: categoryIndent()),
            child: ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(subNameOf[s.uuid] ?? s.name,
                  style: textBodySecondary(context)),
              trailing: _selected == s.uuid
                  ? Icon(Icons.check,
                      size: iconSizeSm(), color: context.tokens.textPrimary)
                  : null,
              onTap: () => _select(s.uuid),
            ),
          ),
        if (widget.onNewSub != null)
          Padding(
            padding: EdgeInsets.only(left: categoryIndent()),
            child: ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.add, size: iconSizeSm()),
              title: Text(l10n.newCategoryInline,
                  style: textBodySecondary(context)),
              onTap: () async {
                final nav = Navigator.of(context);
                final v = await widget.onNewSub!(t.uuid);
                if (v != null) nav.pop(v);
              },
            ),
          ),
      ],
    ];
  }
}
