/// 原型壳：四域 IA（B 骨架）+ 全局条 + 412 画布约束。
///
/// 域注册表（C 内核）：_domains 列表即导航数据源——新域=加一行注册。
/// 原型阶段先做 390-420dp 基线形态（底部 NavigationBar）；宽屏 Rail 后续批。
library;

import 'package:flutter/material.dart';

import 'proto_capture_sheet.dart';
import 'proto_global_bar.dart';
import 'proto_prefs.dart';
import 'proto_ledger.dart';
import 'proto_misc.dart';
import 'proto_theme.dart';
import 'proto_today.dart';

class DomainSpec {
  final String id;
  final String label;
  final IconData icon;
  final WidgetBuilder builder;
  const DomainSpec(this.id, this.label, this.icon, this.builder);
}

/// 域注册表（新增数据品类=在此注册一行；宽版 Rail 自动扩展渲染）
const List<DomainSpec> _domains = [
  DomainSpec('ledger', '记账', Icons.receipt_long_outlined, _ledger),
  DomainSpec('items', '物品', Icons.inventory_2_outlined, _items),
  DomainSpec('health', '健康', Icons.favorite_outline, _health),
  DomainSpec('today', '事务', Icons.event_note_outlined, _today),
];

Widget _ledger(BuildContext _) => const ProtoLedgerPage();
Widget _items(BuildContext _) => const ProtoItemsPage();
Widget _health(BuildContext _) => const ProtoHealthPage();
Widget _today(BuildContext _) => const ProtoTodayPage();

class ProtoShell extends StatefulWidget {
  const ProtoShell({super.key});
  @override
  State<ProtoShell> createState() => _ProtoShellState();
}

class _ProtoShellState extends State<ProtoShell> {
  int _index = 3; // 落地页=事务域（IA 定稿：今日要务驱动）

  @override
  void initState() {
    super.initState();
    protoFabLeft.addListener(_onFabPos); // 左利手切换即时生效
  }

  @override
  void dispose() {
    protoFabLeft.removeListener(_onFabPos);
    super.dispose();
  }

  void _onFabPos() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProtoTokens.surfaceContainer,
      // 412 手机画布居中（原型任何窗口宽度打开都是基线形态）
      body: Center(
        child: Container(
          width: 412,
          decoration: BoxDecoration(
            color: ProtoTokens.surface,
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .12), blurRadius: 24)],
          ),
          child: ClipRect(
            child: Scaffold(
              backgroundColor: ProtoTokens.surface,
              appBar: const ProtoGlobalBar(preferredHeight: 104),
              body: _domains[_index].builder(context),
              floatingActionButtonLocation: protoFabLeft.value
                  ? FloatingActionButtonLocation.startFloat
                  : FloatingActionButtonLocation.endFloat,
              floatingActionButton: _fabOf(_index),
              bottomNavigationBar: NavigationBar(
                selectedIndex: _index,
                onDestinationSelected: (i) => setState(() => _index = i),
                destinations: [
                  for (final d in _domains)
                    NavigationDestination(icon: Icon(d.icon), label: d.label),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 域 FAB 工厂（v13 统一律：新增一律右下——默认右下角右利手，设置可切左下）
Widget? _fabOf(int domain) {
  // 用 Builder 拿 context；domain 映射各域新增 sheet
  switch (domain) {
    case 0: return const ProtoAddFab(label: '记一笔', sheet: 0);
    case 1: return const ProtoAddFab(label: '新增物品', sheet: 1);
    case 2: return const ProtoAddFab(label: '记一笔数据', sheet: 2);
    case 3: return const ProtoAddFab(label: '速记', sheet: 3);
    default: return null;
  }
}

class ProtoAddFab extends StatelessWidget {
  final String label;
  final int sheet; // 0=记账 1=物品 2=健康指标 3=速记
  const ProtoAddFab({super.key, required this.label, required this.sheet});
  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () {
        switch (sheet) {
          case 0: showProtoCaptureSheet(context);
          case 1: showProtoItemSheet(context);
          case 2: showProtoMetricSheet(context);
          case 3: showProtoQuickNoteSheet(context);
        }
      },
      icon: const Icon(Icons.add, size: 24),
      label: Text(label),
    );
  }
}

/// 占位：全局条 ⌘K 面板入口实现（本文件尾部给最小可看版本）
extension _Unused on Never {}