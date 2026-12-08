/// P3 物品域批结构锚（migration-plan P3 验收）：保险库一级化——
/// 物品｜地点｜保险库 三态一级 segmented（DtSegmented 统一件）；物品卡
/// Material 化；域内设置 gear（分类与位置/订阅/已流转开关）。
/// 保险库内行为由 vault_embed_test 守护；地点形态由 place_fav_section_test 守护。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/segmented.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/items/providers.dart';
import 'package:abscondix/main.dart';

import 'helpers.dart';
import 'widget_test.dart' show navTab, wideViewport;

void main() {
  late AppDb db;
  late ProviderContainer container;

  setUp(() async {
    (db, container) = await bootTestEnv();
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<void> pumpItems(WidgetTester tester) async {
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container, child: const AbscondixApp()));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    await tester.tap(navTab('物品'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
  }

  testWidgets('一级 segmented（批⑤：各 kind｜地点｜保险库｜应急包）；无 AppBar', (tester) async {
    wideViewport(tester);
    await pumpItems(tester);

    expect(find.byType(DtSegmented), findsOneWidget, reason: '统一件 segmented');
    // 2026-10-09 批⑤：kind 升一级平级（实物/虚拟），无「物品 N」总格
    expect(find.text('实物'), findsOneWidget, reason: '实物格（kind 一级）');
    expect(find.text('虚拟'), findsOneWidget, reason: '虚拟格（kind 一级）');
    // 二轮验收⑥：保险库计数撤（未解锁不应泄露条数）
    expect(find.text('保险库'), findsOneWidget, reason: '保险库格（无计数）');
    expect(find.text('应急包'), findsOneWidget, reason: '应急包格（批③）');
    // 批A2（2026-10-25）：地点格撤（并入资料页分类）+「珍藏」更名「资料」
    expect(find.textContaining('地点'), findsNothing, reason: '地点格已并入资料');
    expect(find.text('资料'), findsOneWidget, reason: '资料格（原珍藏）');
    expect(find.text('物品 0'), findsNothing, reason: '总格已撤（kind 平级）');
    // IA §1：域页无自建 AppBar（全局条唯一顶部）
    expect(
        find.descendant(
            of: find.byType(Scaffold).first, matching: find.byType(AppBar)),
        findsNothing);
    expect(find.byTooltip('物品设置'), findsOneWidget, reason: '域内设置 gear');
  });

  testWidgets('segmented 切保险库→锁语义空态（E2EE 关）；切资料→聚合空态', (tester) async {
    wideViewport(tester);
    await pumpItems(tester);

    await tester.tap(find.text('保险库'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(container.read(itemsSegProvider), 'vault');
    expect(find.textContaining('保险箱是空的'), findsOneWidget,
        reason: '批B 收纳空态（非锁门）');

    // 批A2：切资料格（原珍藏——聚合视图空态引导）
    await tester.tap(find.text('资料'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(container.read(itemsSegProvider), 'album');
    expect(find.text('资料库还是空的'), findsOneWidget, reason: '资料聚合空态');
  });

  testWidgets('物品卡 Material 化（surfaceContainerHigh 圆角卡）+ 行内状态 chip', (tester) async {
    await db.itemDao.insertItem(
        kind: 'physical', name: '锚测试相机', categoryUuid: 'seed-icat-p-01');
    await pumpItems(tester);

    expect(find.text('锚测试相机'), findsOneWidget);
    // 状态 chip（在_place 默认）与卡片 Material 容器
    expect(find.textContaining('在库'), findsWidgets, reason: '状态 chip 在卡内');
    final card = find.byType(Material);
    expect(card, findsWidgets, reason: '卡片=Material 承载（ink 可见）');
    // 点行开编辑表单
    await tester.tap(find.text('锚测试相机'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('取消'), findsWidgets, reason: '编辑表单可开');
  });

  testWidgets('gear 域内设置菜单：分类与位置深链 + 订阅 + 已流转开关', (tester) async {
    wideViewport(tester);
    await pumpItems(tester);

    await tester.tap(find.byTooltip('物品设置'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('物品分类与位置'), findsOneWidget);
    // 订阅管理已归设置中心·账号与数据组（2026-10-09 统一验收批）
    expect(find.textContaining('已流转'), findsOneWidget, reason: '终端态显示开关在菜单');

    // 深链进物品分类与位置页（fixedSection items_cats——批①②：
    // kind 分类+位置词典，返回=pop 回物品页）
    await tester.tap(find.text('物品分类与位置'));
    await tester.pumpAndSettle(const Duration(milliseconds: 600));
    expect(find.textContaining('位置'), findsWidgets, reason: '位置词典在 items_cats 页');
  });
}
