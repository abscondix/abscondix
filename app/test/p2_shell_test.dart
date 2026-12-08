/// P2 壳切换批结构锚（migration-plan P2 验收）：
/// 四域可达（域内旧页面过渡态）+ 落地页=事务域 + 全局条三件套 +
/// 盾标→设置中心临时页 + 命令面板（2026-10-27 起=纯记录搜索）。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/global_bar.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/manage/pages/manage_page.dart';
import 'package:abscondix/home_shell.dart'
    show kDomains, kLandingDomainIndex, SettingsCenterPage;
import 'package:abscondix/main.dart';

import 'helpers.dart';
import 'widget_test.dart' show settingsBadge;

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

  testWidgets('四域注册表 + 落地页=事务域 + 全局条三件套', (tester) async {
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container, child: const AbscondixApp()));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));

    // 域注册表：四域（IA 定稿顺序：记账/物品/健康/事务）
    expect(kDomains.map((d) => d.id).toList(),
        ['ledger', 'items', 'health', 'today']);
    expect(kLandingDomainIndex, 3, reason: '落地页=事务域（IA：今日要务驱动）');

    // 底栏四域直显（dtCompactTabMax 容量内）
    final bar = find.byType(NavigationBar);
    expect(bar, findsOneWidget);
    for (final label in ['记账', '物品', '健康', '事务']) {
      expect(find.descendant(of: bar, matching: find.text(label)),
          findsOneWidget,
          reason: '底栏含 $label');
    }
    // 旧六 tab 不再出现在底栏
    for (final gone in ['仪表盘', '管理', '日程']) {
      expect(find.descendant(of: bar, matching: find.text(gone)), findsNothing,
          reason: '旧 tab[$gone] 已下线');
    }

    // 全局条三件套（搜索条 + 通知 + 盾标）——律 4 右上角唯一合法内容
    expect(find.byType(DtGlobalBar), findsOneWidget);
    expect(
        find.descendant(
            of: find.byType(DtGlobalBar),
            matching: find.byIcon(Icons.search)),
        findsOneWidget);
    expect(
        find.descendant(
            of: find.byType(DtGlobalBar),
            matching: find.byIcon(Icons.notifications_outlined)),
        findsOneWidget);
    expect(settingsBadge(), findsOneWidget);

    // 落地页=事务域·今日视图（P3：三源合一落地页——hero 与 segmented 首
    // 格同文 schToday「今天」=2 处合理）
    expect(find.text('今天'), findsWidgets, reason: '今日视图 hero+segmented 首格（IA：今日要务驱动）');
    expect(find.text('日程'), findsWidgets, reason: '四段 segmented 日程格');
    expect(find.text('清单'), findsOneWidget, reason: '四段 segmented 清单格');
    expect(find.text('健忘'), findsOneWidget, reason: '四段 segmented 健忘格');
    // 2026-10-19 polish：零值摘要卡不占位——空库下不渲染「本月支出」噪声卡
    expect(find.textContaining('本月支出'), findsNothing,
        reason: '零值摘要卡不占位（polish）');
  });

  testWidgets('盾标 → 设置中心临时页（P4 前管理内容可达）', (tester) async {
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container, child: const AbscondixApp()));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    await tester.tap(settingsBadge());
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    expect(find.byType(SettingsCenterPage), findsOneWidget,
        reason: '设置中心临时页承载 ManagePage');
    expect(find.byType(ManagePage), findsOneWidget);
    expect(find.text('个性化'), findsOneWidget, reason: '管理根列表可达（四组行）');
  });

  testWidgets('命令面板=纯记录搜索（跳转项已撤——2026-10-27 项目决策）',
      (tester) async {
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container, child: const AbscondixApp()));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    await tester.tap(find.descendant(
        of: find.byType(DtGlobalBar), matching: find.byIcon(Icons.search)));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));

    // 跳转命令项整体撤：原「分类中心/物品」等跳转项不再出现；
    // 面板=纯记录搜索（命中记录直达详情，见 recordEntries 路径）
    await tester.enterText(find.byType(TextField), '分类');
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.text('分类中心'), findsNothing, reason: '跳转项已撤');
    expect(find.byType(AlertDialog), findsOneWidget, reason: '面板仍开（纯搜索）');
  });
}
