import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/seed.dart';
import 'package:abscondix/features/items/pages/place_fav_section.dart'
    show PlaceFavSection, showPlaceFavForm;

import 'helpers.dart';

/// 地点收藏（v1.3 N2 重做版）：物品页第四形态——chip 切换/添加/分组分段/
/// 编辑/删除。与物品位置建议不联动（回退验证：物品表单无收藏 UI）。
void main() {
  late AppDb db;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
    await db.setMeta('ui_locale', 'zh');
    await seedIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    await seedItemsIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> pumpPage(WidgetTester tester) async {
    // 2026-10-25 批A2：地点格撤（并入资料页分类）——直接泵 PlaceFavSection
    // 组件测表单链（FAB 入口与生产资料页 place 段同款 showPlaceFavForm）
    await pumpFormDialogHost(tester, db, const PlaceFavSection(),
        fab: (ctx, ref) => showPlaceFavForm(ctx, ref));
  }

  testWidgets('空态 → 添加地点（名称+备注+分组）→ 分组分段展示', (tester) async {
    await pumpPage(tester);
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.text('暂无收藏地点——饭馆、秘密去处、常去的地方，收藏起来'),
        findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    await tester.enterText(
        find.widgetWithText(TextField, '地点名称 *'), '老王火锅');
    await tester.enterText(find.widgetWithText(TextField, '备注（可选）'), '周三半价');
    await tester.enterText(find.widgetWithText(TextField, '分组（可选）'), '美食');
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    expect(find.text('老王火锅'), findsOneWidget);
    expect(find.text('周三半价'), findsOneWidget);
    expect(find.text('美食'), findsWidgets, reason: '分组段头出现');
    final rows = await db.placeFavDao.watchAll().first;
    expect(rows.single.name, '老王火锅');
    expect(rows.single.group, '美食');
    // SnackBar 计时器烧掉（坑档 §二.29）
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
  });

  testWidgets('分组建议 chips 来自已有分组；编辑清组→移到未分组', (tester) async {
    await db.placeFavDao.insert(name: '甲店', group: '美食');
    await pumpPage(tester);
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.text('美食'), findsWidgets, reason: '分组段头+建议 chip 都在');
    // 2026-10-24 弹窗统一：FormSheet 内容区可滚动——chips 在表单底部，
    // 弹窗限高时在视口裁剪区外（find 可见 hit 不可达），须先滚入再点
    final chip = find.byType(InputChip);
    await tester.ensureVisible(chip);
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    await tester.tap(chip);
    await tester.enterText(
        find.widgetWithText(TextField, '地点名称 *'), '乙店');
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    var rows = await db.placeFavDao.watchAll().first;
    expect(rows.firstWhere((x) => x.name == '乙店').group, '美食',
        reason: '建议 chip 点选填入分组');

    // 编辑乙店：清组 → 移到「未分组」段
    await tester.tap(find.text('乙店'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    await tester.enterText(find.widgetWithText(TextField, '分组（可选）'), '');
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    rows = await db.placeFavDao.watchAll().first;
    expect(rows.firstWhere((x) => x.name == '乙店').group, isNull);
    expect(find.text('未分组'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
  });

  testWidgets('删除：确认弹层 → 软删（列表消失）', (tester) async {
    await db.placeFavDao.insert(name: '要删的店');
    await pumpPage(tester);
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.text('要删的店'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    await tester.tap(find.text('删除').last, warnIfMissed: false);
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.text('要删的店'), findsNothing);
    expect(await db.placeFavDao.watchAll().first, isEmpty);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
  });

  test('回退验证：物品表单无地点收藏 UI（项目决策完全回退）', () async {
    // 静态断言：ItemFormDialog 源码不含收藏方法（编译期保障走 analyze；
    // 此处运行期断言词典收藏 API 仍在（数据保留），但表单 widget 树不涉。
    final src = await File('lib/features/items/item_form.dart').readAsString();
    expect(src.contains('_favActionRow'), isFalse);
    expect(src.contains('_favQuickRow'), isFalse);
  });
}

