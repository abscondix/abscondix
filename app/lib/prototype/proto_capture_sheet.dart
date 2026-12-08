/// 域内新增交互（原型）：记一笔表单（bottom sheet）+ 速记 + 新增物品。
///
/// 记一笔=全 App 最高频操作——「金额优先」布局：大号金额输入在顶，
/// 分类 chips 次之，账户/备注收底。
library;

import 'package:flutter/material.dart';

import 'proto_theme.dart';

void showProtoCaptureSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: ProtoTokens.surfaceContainerLow,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (_) => const _CaptureSheet(),
  );
}

class _CaptureSheet extends StatelessWidget {
  const _CaptureSheet();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        // 金额优先：大输入
        TextField(
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: const TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.w600,
              fontFeatures: [FontFeature.tabularFigures()]),
          decoration: InputDecoration(
            prefixText: '¥ ',
            prefixStyle: TextStyle(
                fontSize: 28,
                color: ProtoTokens.onSurfaceVariant,
                fontWeight: FontWeight.w400),
            hintText: '0.00',
            border: InputBorder.none,
            filled: true,
            fillColor: ProtoTokens.surfaceContainerHigh,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          ),
        ),
        const SizedBox(height: 12),
        // 支出/收入/转账 segmented
        const ProtoQuickSegmented(labels: ['支出', '收入', '转账']),
        const SizedBox(height: 12),
        // 分类 chips（tonal 彩色）
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _cat('🛒 餐饮', ProtoTokens.coralContainer),
            _cat('🚇 交通', ProtoTokens.blueContainer),
            _cat('🏠 住房', ProtoTokens.slateContainer),
            _cat('💰 工资', ProtoTokens.primaryContainer),
            _cat('➕ 更多', ProtoTokens.surfaceContainerHigh),
          ],
        ),
        const SizedBox(height: 12),
        // 账户+备注行
        Row(children: [
          Expanded(
            child: TextField(
              decoration: _lineDeco('账户：微信支付', Icons.account_balance_wallet),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
                decoration: _lineDeco('备注', Icons.notes)),
          ),
        ]),
        const SizedBox(height: 16),
        FilledButton(
          style: FilledButton.styleFrom(
              backgroundColor: ProtoTokens.primary,
              foregroundColor: ProtoTokens.onPrimary,
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28))),
          onPressed: () => Navigator.pop(context),
          child: const Text('保存', style: TextStyle(fontSize: 16)),
        ),
      ]),
    );
  }

  static InputDecoration _lineDeco(String hint, IconData icon) =>
      InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, size: 19, color: ProtoTokens.onSurfaceVariant),
        isDense: true,
        filled: true,
        fillColor: ProtoTokens.surfaceContainerHigh,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none),
      );

  static Widget _cat(String label, Color bg) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
            color: bg, borderRadius: BorderRadius.circular(12)),
        child: Text(label, style: const TextStyle(fontSize: 13.5)),
      );
}

/// 三态小 segmented（支出/收入/转账——与 ProtoSegmented 区分：更小更轻）
class ProtoQuickSegmented extends StatefulWidget {
  final List<String> labels;
  const ProtoQuickSegmented({super.key, required this.labels});
  @override
  State<ProtoQuickSegmented> createState() => _ProtoQuickSegmentedState();
}

class _ProtoQuickSegmentedState extends State<ProtoQuickSegmented> {
  int _i = 0;
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: ProtoTokens.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(children: [
        for (final (i, l) in widget.labels.indexed)
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _i = i),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: i == _i
                      ? ProtoTokens.secondaryContainer
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(l,
                    style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: i == _i ? FontWeight.w600 : FontWeight.w400,
                        color: i == _i
                            ? ProtoTokens.onSecondaryContainer
                            : ProtoTokens.onSurfaceVariant)),
              ),
            ),
          ),
      ]),
    );
  }
}

/// 速记（今日页速记条 → 极简输入：一行文本，可转事务/清单/健忘）
void showProtoQuickNoteSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: ProtoTokens.surfaceContainerLow,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (_) => Padding(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TextField(
          autofocus: true,
          decoration: InputDecoration(
            hintText: '想到什么，写下来…',
            border: InputBorder.none,
            filled: true,
            fillColor: ProtoTokens.surfaceContainerHigh,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          ),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Text('归类：',
              style: TextStyle(
                  fontSize: 13, color: ProtoTokens.onSurfaceVariant)),
          const SizedBox(width: 8),
          const Expanded(child: ProtoQuickSegmented(labels: ['速记', '清单', '健忘'])),
        ]),
        const SizedBox(height: 14),
        FilledButton(
          style: FilledButton.styleFrom(
              backgroundColor: ProtoTokens.primary,
              foregroundColor: ProtoTokens.onPrimary,
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24))),
          onPressed: () => Navigator.pop(context),
          child: const Text('记下', style: TextStyle(fontSize: 15)),
        ),
      ]),
    ),
  );
}


/// 新增物品（简版）
void showProtoItemSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: ProtoTokens.surfaceContainerLow,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (_) => Padding(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TextField(
          autofocus: true,
          decoration: _lineDeco2('物品名称', Icons.label),
        ),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [
          _cat2('🧥 衣物'), _cat2('💻 数码'), _cat2('🪑 家具'), _cat2('🍚 厨房'),
        ]),
        const SizedBox(height: 12),
        TextField(decoration: _lineDeco2('位置：选择或输入', Icons.place)),
        const SizedBox(height: 14),
        _saveBtn(context, '保存物品'),
      ]),
    ),
  );
}

/// 记录指标（简版）
void showProtoMetricSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: ProtoTokens.surfaceContainerLow,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (_) => Padding(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Wrap(spacing: 8, runSpacing: 8, children: [
          _cat2('🩺 血压'), _cat2('⚖️ 体重'), _cat2('❤️ 心率'), _cat2('😴 睡眠'),
        ]),
        const SizedBox(height: 12),
        TextField(
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            hintText: '数值',
            border: InputBorder.none,
            filled: true,
            fillColor: ProtoTokens.surfaceContainerHigh,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          ),
        ),
        const SizedBox(height: 14),
        _saveBtn(context, '记录'),
      ]),
    ),
  );
}

// —— 简版 sheet 的小件 ——

InputDecoration _lineDeco2(String hint, IconData icon) => InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, size: 19, color: ProtoTokens.onSurfaceVariant),
      isDense: true,
      filled: true,
      fillColor: ProtoTokens.surfaceContainerHigh,
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
    );

Widget _cat2(String label) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
          color: ProtoTokens.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(12)),
      child: Text(label, style: const TextStyle(fontSize: 13.5)),
    );

Widget _saveBtn(BuildContext context, String label) => FilledButton(
      style: FilledButton.styleFrom(
          backgroundColor: ProtoTokens.primary,
          foregroundColor: ProtoTokens.onPrimary,
          minimumSize: const Size.fromHeight(48),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24))),
      onPressed: () => Navigator.pop(context),
      child: Text(label, style: const TextStyle(fontSize: 15)),
    );
