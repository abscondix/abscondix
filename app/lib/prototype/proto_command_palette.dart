/// ⌘K 命令面板（IA 定稿核心枢纽）：搜索 + 跳转。
///
/// v9 重写：键盘导航整体砍掉（按键体验=web 端优化批再做——2026-10-08
/// 拍板）；本版纯鼠标交互。旧版 KeyboardListener 与 TextField 共享
/// FocusNode=未定义行为（全屏焦点环/输入框不渲染/首开卡顿三症状同源）。
library;

import 'package:flutter/material.dart';

import 'proto_data.dart';
import 'proto_theme.dart';

class PaletteItem {
  final String title, sub;
  final IconData? icon;
  final String group;
  const PaletteItem(this.title, this.sub, this.icon, this.group);
}

Future<void> showProtoPalette(BuildContext context,
    {void Function(int)? onGoDomain}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _PaletteDialog(onGoDomain: onGoDomain),
  );
}

class _PaletteDialog extends StatefulWidget {
  final void Function(int)? onGoDomain;
  const _PaletteDialog({this.onGoDomain});
  @override
  State<_PaletteDialog> createState() => _PaletteDialogState();
}

class _PaletteDialogState extends State<_PaletteDialog> {
  final _ctrl = TextEditingController();
  String _q = '';

  static const _jump = [
    PaletteItem('去记账', '域', Icons.receipt_long_outlined, '跳转'),
    PaletteItem('去物品', '域', Icons.inventory_2_outlined, '跳转'),
    PaletteItem('去健康', '域', Icons.favorite_outline, '跳转'),
    PaletteItem('去事务·今日', '域', Icons.event_note_outlined, '跳转'),
    PaletteItem('记一笔', '动作', Icons.add_circle_outline, '跳转'),
    PaletteItem('新建清单项', '动作', Icons.checklist, '跳转'),
    PaletteItem('设置中心', '页面', Icons.settings_outlined, '跳转'),
  ];

  List<PaletteItem> get _data => [
        for (final g in txns)
          for (final t in g.rows)
            PaletteItem(t.title, t.sub, Icons.receipt, '数据'),
        for (final t in todos)
          PaletteItem(t.title, t.sub, Icons.task_alt, '数据'),
      ];

  List<PaletteItem> get _filtered {
    final q = _q.trim();
    if (q.isEmpty) return [..._jump.take(5), ..._data.take(4)];
    return [..._jump, ..._data]
        .where((e) =>
            e.title.contains(q) || e.sub.contains(q) || e.group.contains(q))
        .take(8)
        .toList();
  }

  void _go(PaletteItem item) {
    Navigator.of(context).pop();
    final j = _jump.indexOf(item);
    if (j >= 0 && j <= 3) widget.onGoDomain?.call(j);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = _filtered;
    final q = _q.trim();
    return AlertDialog(
      backgroundColor: ProtoTokens.surfaceContainerLow,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      titlePadding: EdgeInsets.zero,
      contentPadding: EdgeInsets.zero,
      title: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
        child: Text('搜索、跳转',
            style: TextStyle(
                fontSize: 13,
                color: ProtoTokens.onSurfaceVariant,
                fontWeight: FontWeight.w500)),
      ),
      content: _searchView(items, q),
    );
  }

  /// 搜索态：跳转/数据命中
  Widget _searchView(List<PaletteItem> items, String q) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      // 输入框
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
        child: TextField(
          controller: _ctrl,
          autofocus: true,
          onChanged: (v) => setState(() => _q = v),
          decoration: InputDecoration(
            hintText: '关键词…',
            prefixIcon: Icon(Icons.search,
                size: 20, color: ProtoTokens.onSurfaceVariant),
            filled: true,
            fillColor: ProtoTokens.surfaceContainerHigh,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          ),
        ),
      ),
      // 命中结果
      Flexible(
        child: items.isEmpty
            ? const Padding(
                padding: EdgeInsets.all(20),
                child: Text('无匹配',
                    style: TextStyle(
                        fontSize: 13.5,
                        color: ProtoTokens.onSurfaceVariant)),
              )
            : ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 300),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: items.length,
                  itemBuilder: (_, i) {
                    final it = items[i];
                    return ListTile(
                      dense: true,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      hoverColor: ProtoTokens.surfaceContainerHigh,
                      leading: Icon(it.icon,
                          size: 20, color: ProtoTokens.onSurfaceVariant),
                      title: Text(it.title,
                          style: const TextStyle(fontSize: 14.5)),
                      subtitle: Text('${it.group} · ${it.sub}',
                          style: const TextStyle(fontSize: 12)),
                      onTap: () => _go(it),
                    );
                  },
                ),
              ),
      ),
      const SizedBox(height: 8),
    ]);
  }
}
