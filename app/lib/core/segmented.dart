/// 圆角 segmented 统一件（core 版，从原型 ProtoSegmented 提升）
///
/// 十二律律 6：双态/多态切换一律用本件，禁用原生 TabBar
/// （v4 矩形 hover 实锚+v6 渐变闪烁实锚——选中色即时切换无中间态）。
library;

import 'package:flutter/material.dart';

import 'design_tokens.dart';

/// 选中=secondaryContainer 胶囊，即时切换（无渐变动画——v6 实锚）。
/// labels 由调用方传入（l10n 文案在外层组好——本件零文案）。
class DtSegmented extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;
  final List<String> labels;
  const DtSegmented({
    super.key,
    required this.index,
    required this.onChanged,
    required this.labels,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.dt;
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.surfaceContainer,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(children: [
        for (final (i, label) in labels.indexed)
          Expanded(
            child: GestureDetector(
              onTap: () => onChanged(i),
              child: Container(
                height: double.infinity,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: i == index
                      ? c.secondaryContainer
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(DtRadius.control),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: i == index ? FontWeight.w600 : FontWeight.w400,
                    color: i == index
                        ? c.onSecondaryContainer
                        : c.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}
