/// 命令面板 core 件（IA 定稿核心枢纽：搜索+跳转）
///
/// 从原型 v10 提升；**数据与文案全部注入**（items/hints 由调用方提供
/// ——域层组数据源+l10n）。2026-11-21：AI 对话态随 AI 模块下线移除。
library;

import 'package:flutter/material.dart';

import 'design_tokens.dart';

import '../../core/ui.dart' show showKeyboardSafeDialog;

class DtPaletteItem {
  final String title, sub, group;
  final IconData icon;
  const DtPaletteItem(this.title, this.sub, this.group, this.icon);
}

Future<void> showDtPalette(
  BuildContext context, {
  required List<DtPaletteItem> items,
  required ValueChanged<DtPaletteItem> onSelect,
  required String searchLabel,
  String? searchHint,
}) {
  return showKeyboardSafeDialog<void>(
    context: context,
    builder: (_) => _DtPaletteDialog(
      items: items,
      onSelect: onSelect,
      searchLabel: searchLabel,
      searchHint: searchHint ?? '',
    ),
  );
}

class _DtPaletteDialog extends StatefulWidget {
  final List<DtPaletteItem> items;
  final ValueChanged<DtPaletteItem> onSelect;
  final String searchLabel;
  final String searchHint;

  const _DtPaletteDialog({
    required this.items,
    required this.onSelect,
    required this.searchLabel,
    required this.searchHint,
  });

  @override
  State<_DtPaletteDialog> createState() => _DtPaletteDialogState();
}

class _DtPaletteDialogState extends State<_DtPaletteDialog> {
  final _ctrl = TextEditingController();
  String _q = '';

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  List<DtPaletteItem> get _filtered {
    final q = _q.trim();
    if (q.isEmpty) return widget.items.take(9).toList();
    return widget.items
        .where(
          (e) =>
              e.title.contains(q) || e.sub.contains(q) || e.group.contains(q),
        )
        .take(8)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: context.dt.surfaceContainerLow,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DtRadius.card),
      ),
      contentPadding: EdgeInsets.zero,
      content: _searchView(),
    );
  }

  Widget _searchView() {
    final items = _filtered;
    final q = _q.trim();
    return SizedBox(
      width: 380,
      // 键盘态整体可滚（2026-10-27 用户实锚：输入法弹出后面板内容被
      // 折叠不可见且无法滑动——原实现仅结果区可滚，整体超高的部分被裁）
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: TextField(
                controller: _ctrl,
                autofocus: true,
                onChanged: (v) => setState(() => _q = v),
                // 文字色显式钉 onSurface：fillColor 是固定浅色 token（不随 App
                // 主题切换）——走主题默认色在暗色/ink 主题下=白字浅底看不清
                // （10-09 用户走查实锚）
                style: TextStyle(color: context.dt.onSurface),
                cursorColor: context.dt.onSurface,
                decoration: InputDecoration(
                  hintText: widget.searchHint,
                  hintStyle: TextStyle(color: context.dt.onSurfaceVariant),
                  prefixIcon: Icon(
                    Icons.search,
                    size: 20,
                    color: context.dt.onSurfaceVariant,
                  ),
                  filled: true,
                  fillColor: context.dt.surfaceContainerHigh,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(DtRadius.control),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 13,
                  ),
                ),
              ),
            ),
            if (q.isNotEmpty)
              // 搜索钮=跳首个过滤命中（回车语义）
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(
                      backgroundColor: context.dt.surfaceContainerHigh,
                      foregroundColor: context.dt.onSurface,
                    ),
                    onPressed: items.isEmpty
                        ? null
                        : () {
                            Navigator.pop(context);
                            widget.onSelect(items.first);
                          },
                    icon: const Icon(Icons.search, size: 18),
                    label: Text(widget.searchLabel),
                  ),
                ),
              ),
            Flexible(
              child: items.isEmpty
                  ? const SizedBox(height: 40)
                  : ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 300),
                      child: ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(), // 外层滚动接管
                        itemCount: items.length,
                        itemBuilder: (_, i) {
                          final it = items[i];
                          return ListTile(
                            dense: true,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                DtRadius.control,
                              ),
                            ),
                            hoverColor: context.dt.surfaceContainerHigh,
                            leading: Icon(
                              it.icon,
                              size: 20,
                              color: context.dt.onSurfaceVariant,
                            ),
                            title: Text(
                              it.title,
                              style: TextStyle(
                                fontSize: 14.5,
                                color: context.dt.onSurface,
                              ),
                            ),
                            subtitle: Text(
                              '${it.group} · ${it.sub}',
                              style: TextStyle(
                                fontSize: 12,
                                color: context.dt.onSurfaceVariant,
                              ),
                            ),
                            onTap: () {
                              Navigator.pop(context);
                              widget.onSelect(it);
                            },
                          );
                        },
                      ),
                    ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
