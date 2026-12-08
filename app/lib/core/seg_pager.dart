/// DtSegPager — DtSegmented + PageView 联动统一件（2026-10-13 二轮验收⑦）。
///
/// 背景：健康/事务/物品三域各持一份「segmented+PageView+联动」复制代码，
/// 是行为漂移的根源（物品域漏做滑动实锚）。本件单源收口：
/// - 格点/滑动双向联动（点格 animateToPage、滑页回写 selectedIndex）
/// - **循环滑动**：无限页技巧（base+index，modulo 取模）——最右再右滑回
///   最左、最左再左滑回最右（项目决策要求）
/// - labels 与 pages 一一对应（三轮修订：应急包不再特殊化——同为占页格，
///   之前「点按推路由」的特殊格机制随需求消失，组件不保留无用户分支）
/// - [trailing]：segmented 行尾部件（域 gear 按钮位）
/// - pages 数量动态变化（物品 kind 集合数据加载后增减）：didUpdateWidget
///   重算 base 并保持当前格
library;

import 'package:flutter/material.dart';

import 'segmented.dart' show DtSegmented;
import 'config.dart';

/// 外部句柄：返回键拦截等场景强制跳格（`jumpToSegment(0)`=回第一格）。
class DtSegPagerController {
  DtSegPagerController({int initialSegment = 0})
      : page = PageController(initialPage: initialSegment);

  /// 无限页基址随 pages 数量在 widget 内重算；初始 0 即首格。
  final PageController page;
  int _base = 0;
  bool _hasBase = false;

  void jumpToSegment(int segment, {bool animate = false}) {
    final target = _base + segment;
    if (animate) {
      page.animateToPage(target,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic);
    } else {
      page.jumpToPage(target);
    }
  }
}

class DtSegPager extends StatefulWidget {
  const DtSegPager({
    super.key,
    required this.labels,
    required this.pages,
    required this.selectedIndex,
    required this.onChanged,
    this.controller,
    this.trailing,
    this.header,
    this.padding,
  }) : assert(labels.length == pages.length, 'labels 与 pages 一一对应');

  /// segmented 标签（与 [pages] 一一对应）。
  final List<String> labels;

  /// 各格的页。
  final List<Widget> pages;

  /// 当前格 index（外部 provider 单源）。
  final int selectedIndex;

  /// 格变化（点/滑同源）。
  final void Function(int segmentIndex) onChanged;

  /// 外部句柄（可空=组件自管）。
  final DtSegPagerController? controller;

  /// segmented 行尾（域 gear 按钮位）。
  final Widget? trailing;

  /// segmented 与 PageView 之间的域级筛选插槽（八轮：记账月 chips——
  /// 域级共享筛选不随页复制，放头部插槽单源）。
  final Widget? header;

  /// segmented 行外边距（默认域头规格）。
  final EdgeInsets? padding;

  @override
  State<DtSegPager> createState() => _DtSegPagerState();
}

class _DtSegPagerState extends State<DtSegPager> {
  DtSegPagerController? _own;

  DtSegPagerController get ctrl => widget.controller ?? (_own ??= DtSegPagerController());

  @override
  void initState() {
    super.initState();
    _applyBase();
  }

  @override
  void didUpdateWidget(covariant DtSegPager old) {
    super.didUpdateWidget(old);
    final baseChanged = old.pages.length != widget.pages.length;
    if (baseChanged || old.selectedIndex != widget.selectedIndex) {
      _applyBase();
      // 外部 selectedIndex 变化（非滑动来源，如返回键/深链）→ 页同步
      if (ctrl.page.hasClients) {
        ctrl.jumpToSegment(widget.selectedIndex);
      }
    }
  }

  void _applyBase() {
    final n = widget.pages.length;
    ctrl._base = n * 4096;
    if (!ctrl._hasBase) {
      ctrl._hasBase = true;
      // 首次：jump 到 base+当前格（initialPage 只能 0，无法预置 base）
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && ctrl.page.hasClients) {
          ctrl.page.jumpToPage(ctrl._base + widget.selectedIndex);
        }
      });
    }
  }

  @override
  void dispose() {
    _own?.page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.pages.length;
    return Column(children: [
      Padding(
        padding: widget.padding ??
            EdgeInsets.fromLTRB(
                sectionPadding(), formGap(), sectionPadding(), 0),
        child: Row(children: [
          Expanded(
            child: DtSegmented(
              index: widget.selectedIndex,
              labels: widget.labels,
              onChanged: (i) {
                ctrl.jumpToSegment(i, animate: true);
                widget.onChanged(i);
              },
            ),
          ),
          if (widget.trailing != null) ...[
            SizedBox(width: rowGap()),
            widget.trailing!,
          ],
        ]),
      ),
      if (widget.header != null) widget.header!,
      Expanded(
        // 循环滑动：无限页 modulo——最右再右滑=最左，最左再左滑=最右。
        // onPageChanged 推迟帧后回调：首帧 jumpToPage(base+seg) 对齐基址时
        // 会在 layout 期触发 onPageChanged，同步 setState 会炸 build
        // （quick_capture HealthPage 实锚）——帧后回调干净。
        child: PageView.builder(
          controller: ctrl.page,
          onPageChanged: (i) {
            if (n == 0) return;
            final seg = i % n;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) widget.onChanged(seg);
            });
          },
          itemBuilder: (context, i) => widget.pages[i % n],
        ),
      ),
    ]);
  }
}
