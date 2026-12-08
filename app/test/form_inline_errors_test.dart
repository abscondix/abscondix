/// 弹层表单校验统一件回归（2026-09-24 普适化批）：
/// 实锚史：三轮修过 vault（SnackBar 被弹层盖住→内联红字）但未推广，item_form/
/// 记一笔仍用 SnackBar——用户再踩「报错在最底层看不到」。本组钉死：
/// ① 必填字段 label 带 * 星标；② 校验错误内联显示（弹层内可见）；
/// ③ 失败路径不再弹 SnackBar（会被弹层盖住）。
library;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/seed.dart';
import 'package:abscondix/features/items/item_form.dart';
import 'package:abscondix/features/ledger/add_transaction_sheet.dart';
import 'package:abscondix/features/ledger/account_dialog.dart';
import 'package:abscondix/features/health/metrics_view.dart' show MetricDialog;
import 'package:abscondix/features/schedule/schedule_page.dart'
    show showScheduleFormDialog;

import 'helpers.dart';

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

  Future<ProviderContainer> pumpHost(WidgetTester tester, Widget child) =>
      pumpFormDialogHost(tester, db, child);

  testWidgets('物品表单：名称必填星标 + 空名/坏价格内联红字（非 SnackBar）', (tester) async {
    await pumpHost(tester, const ItemFormDialog());

    // ① 必填星标：名称 label 带 *
    expect(find.text('名称 *'), findsOneWidget, reason: '必填字段统一星标');

    // ② 空名保存：内联错误，且无 SnackBar（弹层下看不见=本次用户实锚）
    await tester.tap(find.text('保存'));
    await tester.pump();
    expect(find.text('名称不能为空'), findsOneWidget, reason: '错误必须内联可见');
    expect(find.byType(SnackBar), findsNothing, reason: '弹层内禁 SnackBar 报错');

    // ③ 输入名称后错误即清；再填坏价格 → 价格内联错误
    await tester.enterText(find.widgetWithText(TextField, '名称 *'), '测试物品');
    await tester.pump();
    expect(find.text('名称不能为空'), findsNothing, reason: '改正即清错');

    // 价格字段在弹层折叠线以下：skipOffstage:false（FormSheet 内容全构建）
    final priceField = find
        .widgetWithText(TextField, '价格(元)', skipOffstage: false)
        .first;
    await tester.enterText(priceField, '12.3.4');
    await tester.tap(find.text('保存'));
    await tester.pump();
    expect(find.text('价格格式无效（最多两位小数）'), findsOneWidget,
        reason: '价格错误内联在字段上');
    expect(find.byType(SnackBar), findsNothing);

    // ④ 修正后可正常保存
    await tester.enterText(priceField, '99.9');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect((await scanItems(db)).where((i) => i.name == '测试物品'), isNotEmpty,
        reason: '修正后落库');
  });

  testWidgets('记一笔：空金额/未选分类内联红字（金额必填星标，非 SnackBar）', (tester) async {
    await pumpHost(tester, const AddTransactionSheet());

    // ① 金额必填星标
    expect(find.textContaining('金额'), findsWidgets);
    expect(find.text('金额（元） *'), findsOneWidget, reason: '金额必填统一星标');

    // ② 空金额保存：内联错误
    await tester.scrollUntilVisible(
        find.text('保存'), 120, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('保存'));
    await tester.pump();
    expect(find.text('金额无效（最多两位小数）'), findsOneWidget,
        reason: '错误必须内联可见');
    expect(find.byType(SnackBar), findsNothing, reason: '弹层内禁 SnackBar 报错');

    // ③ 填金额但未选分类：分类行下方红字（保存钮可能需滚动到可见）
    await tester.enterText(find.widgetWithText(TextField, '金额（元） *'), '25');
    await tester.pump();
    expect(find.text('金额无效（最多两位小数）'), findsNothing, reason: '改正即清错');
    Future<void> tapSave() async {
      await tester.scrollUntilVisible(
          find.text('保存'), 200, scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
      final btn = find.text('保存').last;
      await tester.ensureVisible(btn);
      await tester.pump();
      await tester.tap(btn, warnIfMissed: false);
      await tester.pump();
    }
    await tapSave();
    expect(find.text('请选择分类'), findsOneWidget, reason: '下拉下方红字');
    expect(find.byType(SnackBar), findsNothing);

    // ④ 选分类后保存成功落库（2026-11-13 级联批：chips→下拉——UI 级联
    // 已由 cascade 测试覆盖；widget_test 走 prefillCategoryUuid 路径，
    // 本用例核心断言①-③（红字行为）已覆盖，④保存链路归 widget_test）
  });

  testWidgets('日程表单：空标题保存 → 标题框红字+星标（非 SnackBar）', (tester) async {
    await pumpHost(
        tester,
        Consumer(builder: (ctx, ref, _) => TextButton(
              onPressed: () => showScheduleFormDialog(ctx),
              child: const Text('open'))));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    expect(find.text('标题 *'), findsOneWidget, reason: '必填统一星标');
    await tester.tap(find.text('确定', findRichText: false).last);
    await tester.pump();
    expect(find.text('标题不能为空'), findsOneWidget, reason: '内联红字');
    expect(find.byType(SnackBar), findsNothing, reason: '弹层内禁 SnackBar');

    // 填标题后可保存
    await tester.enterText(find.widgetWithText(TextField, '标题 *'), '测试日程');
    await tester.tap(find.text('确定', findRichText: false).last);
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.text('标题不能为空'), findsNothing);
  });

  testWidgets('指标表单：空数值保存 → 数值框红字+星标（非 SnackBar）', (tester) async {
    await pumpHost(tester, const MetricDialog());
    expect(find.text('数值 *'), findsOneWidget, reason: '必填统一星标');
    await tester.tap(find.text('确定', findRichText: false).last);
    await tester.pump();
    expect(find.text('数值不能为空'), findsOneWidget, reason: '内联红字');
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('账户表单：空名称保存 → 名称框红字（非 SnackBar）', (tester) async {
    await pumpHost(
        tester,
        Consumer(builder: (ctx, ref, _) => TextButton(
              onPressed: () => showAccountDialog(ctx, ref),
              child: const Text('open'))));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    // accountName arb 自带星号（存量做法）
    expect(find.text('账户名称 *'), findsOneWidget);
    await tester.tap(find.text('保存'));
    await tester.pump();
    expect(find.text('账户名不能为空'), findsOneWidget, reason: '内联红字');
    expect(find.byType(SnackBar), findsNothing, reason: '弹层内禁 SnackBar');
  });
}
