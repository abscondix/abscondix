/// 域格布局编辑页（2026-10-14 件⑤）：↑↓ 排序 + 开关显隐 + 默认格选择。
/// 统一件——固定格域（health/today）的齿轮菜单「编辑布局」进此页；
/// 约束防呆：最后一格不可关；默认格被关时自动迁移到首个可见格。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/domain_layout.dart';
import '../../core/seg_pager.dart';
import '../../core/ui.dart' show LayoutEditItem, showLayoutEditor;
import '../../l10n/app_localizations.dart';
import '../ledger/providers.dart' show dbProvider;

/// 域布局流（件⑤统一模块）：watch 驱动——编辑保存后 invalidate 即全端刷新
/// （autoDispose：无消费者即退订；family 参数=域 id）。
final domainLayoutProvider =
    FutureProvider.autoDispose.family<DomainLayout?, String>((ref, domain) {
  return readDomainLayout(ref.watch(dbProvider), domain);
});

/// 格定义（编辑页入参）：id 稳定标识 + 显示名
class LayoutTabSpec {
  final String id;
  final String label;
  const LayoutTabSpec(this.id, this.label);
}

/// 打开布局编辑（十六轮改拖动统一件——复用 showLayoutEditor：长按拖动
/// 排序+开关显隐+「默认布局」开关；撤自写箭头版=重复轮子实锚）。
/// 语义映射：**顺序第一的可见格=默认格**（无最近记录时落点——重排即改
/// 默认，交互合一）；「默认布局」开=清自定义（删 meta 回全量默认）。
/// 返回 true=已保存（调用方 invalidate domainLayoutProvider）。
Future<bool> showDomainLayoutEditor(BuildContext context, WidgetRef ref,
    {required String domain, required List<LayoutTabSpec> tabs,
    String? title}) async {
  final l10n = AppLocalizations.of(context)!;
  final db = ref.read(dbProvider);
  final layout = await readDomainLayout(db, domain);
  if (!context.mounted) return false;
  // 现状 → 编辑器条目序（隐藏=原位 '!' 前缀；未记录的新格补尾）
  final order = layout?.order ?? [for (final t in tabs) t.id];
  final items = [
    ...order,
    for (final t in tabs)
      if (!order.contains(t.id)) t.id,
  ];
  final off = layout?.off ?? <String>{};

  final r = await showLayoutEditor(
    context,
    // 批A3：标题参数化（复用同一编辑器——分类顺序/域布局各自标题，
    // 用户可见语义清晰；此前写死「编辑布局」）
    title: title ?? l10n.layoutEditEntry,
    all: [for (final t in tabs) LayoutEditItem(t.id, t.label)],
    layout: [
      for (final id in items) off.contains(id) ? '!$id' : id,
    ],
    useDefault: layout == null,
    lockedIds: const {},
  );
  if (r == null) return false; // 取消
  if (r.useDefault) {
    // 「默认布局」=删自定义键（2026-10-16 修复：原实现写入显式默认布局
    // ——重进编辑器开关假错「未开启」实锚；真删键=读取回落全量默认序）
    await deleteDomainLayout(db, domain);
    return true;
  }
  final nextOrder = <String>[];
  final nextOff = <String>{};
  for (final raw in r.items) {
    if (raw.startsWith('!')) {
      final id = raw.substring(1);
      nextOrder.add(id);
      nextOff.add(id);
    } else {
      nextOrder.add(raw);
    }
  }
  await saveDomainLayout(
      db, domain, DomainLayout(order: nextOrder, off: nextOff));
  return true;
}

/// 域格宿主统一件（件⑤治本——dup 闸执法产物）：布局应用+最近格恢复/持久化
/// +DtSegPager 装配收口。页面只声明**全量格**（id 序+label/page 构建器），
/// 恢复（last 优先回落 default）/越界回落/保存 last_tab 全在本件——禁止
/// 页面再手写这套样板（health/schedule 两份复制撞闸实锚）。
/// 编辑布局入口仍由页面菜单挂（showDomainLayoutEditor），保存后
/// invalidate(domainLayoutProvider) 即本件自动重排。
class DomainTabsHost extends ConsumerStatefulWidget {
  const DomainTabsHost({
    super.key,
    required this.domain,
    required this.tabIds,
    required this.labelOf,
    required this.pageOf,
    required this.segProvider,
    this.controller,
    this.trailing,
    this.header,
  });

  /// 域 id（布局/last_tab meta 键）
  final String domain;

  /// 全量格 id（顺序=默认序；未知格版本演进补尾、全隐回退防锁死）
  final List<String> tabIds;
  final String Function(String id) labelOf;
  final Widget Function(String id) pageOf;

  /// 当前格全局 provider（id 语义——quick_capture 等跨件消费方同读）
  final StateProvider<String> segProvider;

  /// 外部句柄（可空=DtSegPager 自管——仅需要主动动画跳格的页面传，
  /// 如事务域「看全部」；provider 驱动的选中变化 DtSegPager 自动同步）
  final DtSegPagerController? controller;
  final Widget? trailing;
  final Widget? header;

  @override
  ConsumerState<DomainTabsHost> createState() => _DomainTabsHostState();
}

class _DomainTabsHostState extends ConsumerState<DomainTabsHost> {
  @override
  void initState() {
    super.initState();
    _restoreInitialTab();
  }

  /// 初始格恢复（一次性，毫秒级）：last 优先；无记录/被隐藏=默认格
  Future<void> _restoreInitialTab() async {
    final db = ref.read(dbProvider);
    final layout = await readDomainLayout(db, widget.domain);
    final last = await readLastTab(db, widget.domain);
    if (!mounted) return;
    final visible = applyTabs(widget.tabIds, layout);
    final target = (last != null && visible.contains(last))
        ? last
        : resolveDefaultTab(visible, layout);
    if (ref.read(widget.segProvider) != target) {
      ref.read(widget.segProvider.notifier).state = target;
    }
  }

  @override
  Widget build(BuildContext context) {
    // 布局 watch（编辑保存 → invalidate → 自动重排；首帧 null=默认序）
    final layout = ref.watch(domainLayoutProvider(widget.domain)).valueOrNull;
    final visible = applyTabs(widget.tabIds, layout);
    final cur = ref.watch(widget.segProvider);
    // 当前格被隐藏（布局刚改）→ 回落 0，不越界
    final sel = visible.indexOf(cur).clamp(0, visible.length - 1);
    return DtSegPager(
      controller: widget.controller,
      selectedIndex: sel,
      onChanged: (i) {
        ref.read(widget.segProvider.notifier).state = visible[i];
        // 最近格持久化（fire-and-forget；id 稳定不受重排影响）
        saveLastTab(ref.read(dbProvider), widget.domain, visible[i]);
      },
      labels: [for (final id in visible) widget.labelOf(id)],
      pages: [for (final id in visible) widget.pageOf(id)],
      trailing: widget.trailing,
      header: widget.header,
    );
  }
}
