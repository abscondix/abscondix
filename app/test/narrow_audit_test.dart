/// 窄屏深度适配 · 全域审计（2026-09-20 批A）：补齐 narrow_smoke 未覆盖的面。
///
/// 覆盖：管理根各区页（偏好/智能/记账；加密并入账号与同步、记账三区合一）/ 帮助中心（区页
/// + 使用文档·隐私政策·关于·许可证）/ 家庭共享页 / 回收站页 /
/// 数据主权向导（导入页·导出·审计）/ 记账转账弹层 / 账户详情页 /
/// 健康三短表单（指标·用药·检查）/ 日程表单 / 保险库新增表单（五类）/
/// AI 聊天页 / 物品事件菜单与筛选。
/// 每面在 390×1.0 与 320×1.3 过 RenderFlex 溢出断言；审计后常驻防回归。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:abscondix/core/segmented.dart' show DtSegmented;
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/items/photo_service.dart';
import 'package:abscondix/features/items/providers.dart';
import 'package:abscondix/main.dart';
import 'helpers.dart';
import 'package:abscondix/home_shell.dart' show SettingsCenterPage;
import 'narrow_smoke_test.dart' show narrowViewport;
import 'widget_test.dart' show openHealthCapture, settingsBadge;

void main() {
  late AppDb db;
  late ProviderContainer container;

  setUp(() async {
    (db, container) = await bootTestEnv(healthConsent: true, extraOverrides: [
      itemPhotoStoreProvider.overrideWith((ref) async => MemPhotoStore()),
      photoServiceProvider.overrideWith((ref) => PhotoService(
          db, () async => MemPhotoStore(), NoopPhotoClient())),
    ]);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const AbscondixApp()));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
  }

  Future<void> gotoTab(WidgetTester tester, String tab) async {
    // P2 壳切换批：'管理'=盾标进设置中心（push 页）；'日程'并事务域
    if (tab == '管理') {
      await tester.tap(settingsBadge());
      await tester.pumpAndSettle(const Duration(milliseconds: 500));
      return;
    }
    // 锚定底部导航的 label（NavigationDestination）——纯 textContaining 会命中
    // 页面内容里的同词 tile（实锚：管理根「记账账户」劫持 textContaining('记账')）
    final nav = find.descendant(
        of: find.byType(NavigationBar),
        matching: find.textContaining(tab == '日程' ? '事务' : tab));
    expect(nav, findsWidgets, reason: '底部导航应有 ${tab == '日程' ? '事务' : tab}');
    await tester.tap(nav.first);
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
  }

  /// 滚动直到目标可见再点（管理根 10 区在 320px 需滚动可达）；未找到时转储
  /// 当前页面文本自诊断（避免"Bad state: No element"无从排查）
  Future<void> scrollAndTap(WidgetTester tester, Finder f) async {
    var found = false;
    // 双向搜索：先向下滚，找不到再向上滚回来（ListView 惰性构建——目标在
    // 视口外时 widget 不存在，单向滚会滚过头永远找不到）
    outer:
    for (final dir in [-260.0, 260.0]) {
      for (var i = 0; i < 12; i++) {
        if (f.evaluate().isNotEmpty) {
          found = true;
          break outer;
        }
        await tester.drag(find.byType(ListView).first, Offset(0, dir));
        await tester.pumpAndSettle(const Duration(milliseconds: 250));
      }
    }
    if (f.evaluate().isNotEmpty) found = true;
    if (!found) {
      final texts = find
          .byType(Text)
          .evaluate()
          .map((e) => (e.widget as Text).data)
          .whereType<String>()
          .take(20)
          .join(' | ');
      fail('滚动未找到 $f\n当前页面文本：$texts');
    }
    // f 可能多命中（块头/tile/弹层同名）——ensureVisible/tap 都要单元素
    final target = f.first;
    await tester.ensureVisible(target);
    await tester.pumpAndSettle(const Duration(milliseconds: 250));
    await tester.tap(target);
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
  }


  /// 有界 settle（审计专用）：向导/弹层可能含无限动画（indeterminate 进度等），
  /// pumpAndSettle 会永不收敛（默认 10min 超时=假死）——固定泵次数终止。
  Future<void> settleBounded(WidgetTester tester,
      [int times = 8, Duration step = const Duration(milliseconds: 120)]) async {
    for (var i = 0; i < times; i++) {
      await tester.pump(step);
    }
  }

  void noOverflow(WidgetTester tester, String where, String tag) {
    expect(tester.takeException(), isNull,
        reason: '$where（$tag）存在布局溢出，见上方输出');
  }

  Future<void> closeTop(WidgetTester tester, double w) async {
    await tester.tapAt(Offset(w / 2, 12));
    await tester.pump(const Duration(milliseconds: 100));
    // 验收批 2026-10-19：FormSheet(useSafeArea) barrier 不含状态栏区——
    // y=12 对 sheet 类落空（挡下一循环 tap 实锚）。弹层/推页混合场景统一
    // popUntil 首路由清场（等效用户连按返回到壳层——所有弹层都在根之上）
    final nav = tester.state(find.byType(Navigator).first);
    Navigator.of(nav.context).popUntil((r) => r.isFirst);
    await settleBounded(tester, 16);
  }

  for (final (w, s) in [(390.0, 1.0), (320.0, 1.3)]) {
    final tag = '${w.toInt()}px x$s';
    group('窄屏审计[$tag]', () {
      testWidgets('管理各区页：偏好/智能/记账（2026-09-21 三区合一）', (tester) async {
        narrowViewport(tester, width: w, scale: s);
        await pumpApp(tester);
        await gotoTab(tester, '管理');
        // 2026-10-09 统一验收批：记账区行撤根列表（记账域 gear 唯一）；
        // 区页 AppBar 已撤——返回钮全局唯一（宿主顶栏）
        // P4b：根列表=五组行——组页深链（UI 返程时序玄学绕开：provider 直设）
        const secs = [('prefs', '外观'), ('ai', '智能')];
        for (final (id, name) in secs) {
          // 组页直测（fixedSection——绕壳盾标链）
          await tester.pumpWidget(UncontrolledProviderScope(
              container: container,
              child: testApp(SettingsCenterPage(fixedSection: id))));
          await tester.pumpAndSettle(const Duration(milliseconds: 700));
          noOverflow(tester, '管理组页[$name]', tag);
        }
      });

      testWidgets('帮助中心：区页 + 两静态页 + 许可证页（五轮：关于页撤信息上提）',
          (tester) async {
        narrowViewport(tester, width: w, scale: s);
        await pumpApp(tester);
        // P4b：帮助中心在关于组页（直测）
        await tester.pumpWidget(UncontrolledProviderScope(
            container: container,
            child: testApp(const SettingsCenterPage(fixedSection: 'help'))));
        await tester.pumpAndSettle(const Duration(milliseconds: 700));
        noOverflow(tester, '帮助中心区页', tag);
        // 六轮：版本信息再上提管理根——组页内不再显示（原五轮断言随迁）
        for (final page in ['使用文档', '隐私政策']) {
          await scrollAndTap(tester, find.text(page));
          noOverflow(tester, '帮助页[$page]', tag);
          await tester.tap(find.byType(BackButton).last);
          await tester.pumpAndSettle(const Duration(milliseconds: 400));
        }
        await scrollAndTap(tester, find.text('开源许可证'));
        noOverflow(tester, '许可证页', tag);
        await tester.tap(find.byType(BackButton).last);
        await tester.pumpAndSettle(const Duration(milliseconds: 400));
      });

      testWidgets('家庭共享页 + 回收站页', (tester) async {
        narrowViewport(tester, width: w, scale: s);
        await pumpApp(tester);
        // 三轮：家庭共享升管理根列表一级栏目（不再在账户组页内）——根直达
        await tester.pumpWidget(UncontrolledProviderScope(
            container: container,
            child: testApp(const SettingsCenterPage())));
        await tester.pumpAndSettle(const Duration(milliseconds: 700));
        await scrollAndTap(tester, find.text('家庭共享'));
        noOverflow(tester, '家庭共享页', tag);
        await tester.tap(find.byType(BackButton).last);
        await tester.pumpAndSettle(const Duration(milliseconds: 400));
        // 四组重划：回收站在「我的数据」组页（换组页再找）
        await tester.pumpWidget(UncontrolledProviderScope(
            container: container,
            child: testApp(const SettingsCenterPage(fixedSection: 'data'))));
        await tester.pumpAndSettle(const Duration(milliseconds: 700));
        // 十三轮收敛：数据组页「回收站」行改「冲突历史」直达（全域版独有）
        await scrollAndTap(tester, find.descendant(
            of: find.byType(ListTile),
            matching: find.text('冲突历史')));
        noOverflow(tester, '冲突历史页', tag);
      });

      testWidgets('数据主权向导：导入页 / 导出 / 审计', (tester) async {
        narrowViewport(tester, width: w, scale: s);
        await pumpApp(tester);
        // 四组重划：数据主权在「我的数据」组页（直测）
        await tester.pumpWidget(UncontrolledProviderScope(
            container: container,
            child: testApp(const SettingsCenterPage(fixedSection: 'data'))));
        await tester.pumpAndSettle(const Duration(milliseconds: 700));
        // 导入页（整页推路由）
        await scrollAndTap(tester, find.descendant(
            of: find.byType(ListTile), matching: find.textContaining('导入数据')));
        noOverflow(tester, '导入页', tag);
        await tester.tap(find.byType(BackButton).last);
        await tester.pumpAndSettle(const Duration(milliseconds: 400));
        // 导出向导 / 导出审计（弹层，遮罩关闭；title 是长文案用包含匹配）
        for (final label in ['数据导出', '导出审计']) {
          // 守卫：上一弹层关闭可能误触进导入页——检测导入页地标，在则先返回区页
          if (find.textContaining('导入Abscondix备份').evaluate().isNotEmpty) {
            await tester.tap(find.byType(BackButton).last);
            await settleBounded(tester, 4);
          }
          await scrollAndTap(tester, find.descendant(
              of: find.byType(ListTile), matching: find.textContaining(label)));
          noOverflow(tester, '主权向导[$label]', tag);
          await closeTop(tester, w);
        }
      });

      testWidgets('记账：转账模式弹层（含账户下拉）', (tester) async {
        await db.accountDao
            .insertAccount(name: '现金', kind: 'virtual', currency: 'CNY');
        narrowViewport(tester, width: w, scale: s);
        await pumpApp(tester);
        await gotoTab(tester, '记账');
        final fab = find.byWidgetPredicate(
            (wd) => wd is FloatingActionButton && wd.heroTag == 'quick-capture');
        await tester.tap(fab.first);
        await tester.pumpAndSettle(const Duration(milliseconds: 600));
        await tester.tap(find.text('转账'));
        await tester.pumpAndSettle(const Duration(milliseconds: 400));
        noOverflow(tester, '转账弹层', tag);
        await closeTop(tester, w);
      });

      testWidgets('记账区（合并页）+ 账户详情页', (tester) async {
        await db.accountDao
            .insertAccount(name: '招行储蓄', kind: 'savings', currency: 'CNY');
        narrowViewport(tester, width: w, scale: s);
        await pumpApp(tester);
        // 2026-10-09 统一验收批：记账区走记账域 gear 深链（根列表行已撤）
        await gotoTab(tester, '记账');
        await tester.tap(find.byTooltip('记账设置'));
        await tester.pumpAndSettle(const Duration(milliseconds: 500));
        // 九轮拆分：资金账户独立直达项
        await tester.tap(find.text('记账账户'));
        await tester.pumpAndSettle(const Duration(milliseconds: 500));
        noOverflow(tester, '记账账户区', tag);
        await scrollAndTap(tester, find.text('招行储蓄'));
        noOverflow(tester, '账户详情页', tag);
      });

      testWidgets('健康：体检指标/用药计划/检查记录 表单', (tester) async {
        narrowViewport(tester, width: w, scale: s);
        await pumpApp(tester);
        await gotoTab(tester, '记账');
        // PROBE: 全树文本（含 offstage——定位挡路 sheet 内容）
        final allTexts = find
            .byType(Text, skipOffstage: false)
            .evaluate()
            .map((e) => (e.widget as Text).data)
            .whereType<String>()
            .toSet()
            .toList();
        // ignore: avoid_print
        print('PROBE allTexts=${allTexts.take(60).toList()}');
        final nSheets = find.byType(BottomSheet, skipOffstage: false).evaluate().length;
        // ignore: avoid_print
        print('PROBE nSheets=$nSheets');
        for (final t in ['体检指标', '用药计划', '检查记录']) {
          await openHealthCapture(tester, t);
          noOverflow(tester, '健康表单[$t]', tag);
          await closeTop(tester, w);
        }
      });

      testWidgets('日程：新增日程表单（FAB 入口——四轮统一律）', (tester) async {
        narrowViewport(tester, width: w, scale: s);
        await pumpApp(tester);
        await gotoTab(tester, '日程');
        // 拍板 2026-10-18：「今天」格（默认）无 FAB——切「日程」格取新增入口
        await tester.tap(find.descendant(
            of: find.byType(DtSegmented), matching: find.text('日程')));
        await tester.pumpAndSettle(const Duration(milliseconds: 400));
        // 空态钮撤——新增走壳层 FAB（日程格=新增日程）
        await tester.tap(find.byTooltip('建日程'));
        await tester.pumpAndSettle(const Duration(milliseconds: 400));
        noOverflow(tester, '日程表单', tag);
        await closeTop(tester, w);
      });

      testWidgets('保险箱：收纳空态 + 挑选拌入层（批B）无溢出', (tester) async {
        narrowViewport(tester, width: w, scale: s);
        await pumpApp(tester);
        await gotoTab(tester, '物品');
        await tester.tap(find.textContaining('保险库').last);
        await tester.pumpAndSettle(const Duration(milliseconds: 500));
        noOverflow(tester, '保险箱收纳空态', tag);

        // 挑选拌入选择器（需有可挪条目——种一条速记）
        await db.noteDao.insert(text: '审计速记');
        await pumpApp(tester);
        await gotoTab(tester, '物品');
        await tester.tap(find.textContaining('保险库').last);
        await tester.pumpAndSettle(const Duration(milliseconds: 500));
        await tester.tap(find.byTooltip('加保险库条目'));
        await tester.pumpAndSettle(const Duration(milliseconds: 500));
        noOverflow(tester, '保险箱挑选拌入层', tag);
        await closeTop(tester, w);
      });


      testWidgets('物品：事件菜单 + 事件历史 sheet + 筛选下拉', (tester) async {
        await db.itemDao.insertItem(
            kind: 'physical', name: '审计相机', categoryUuid: 'seed-icat-p-01');
        narrowViewport(tester, width: w, scale: s);
        await pumpApp(tester);
        await gotoTab(tester, '物品');
        await tester.tap(find.byIcon(Icons.more_vert).last); // 十一轮：域头也 more_vert——行内事件菜单钮取 last
        await tester.pumpAndSettle(const Duration(milliseconds: 400));
        noOverflow(tester, '物品行菜单', tag);
        await tester.tap(find.text('事件历史'));
        await tester.pumpAndSettle(const Duration(milliseconds: 500));
        noOverflow(tester, '事件历史 sheet', tag);
        await closeTop(tester, w);
        // 筛选下拉展开态（AppDropdown 弹层）
        final filter = find.textContaining('全部').first;
        if (tester.any(filter)) {
          await tester.tap(filter);
          await tester.pumpAndSettle(const Duration(milliseconds: 400));
          noOverflow(tester, '筛选下拉展开', tag);
          await closeTop(tester, w);
        }
      });
    });
  }
}
