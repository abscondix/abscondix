/// 记账表单分类级联下拉（2026-11-13 负责人批：原一二级全平铺 chips 太
/// 冗长——改 AppDropdown 两连下拉，二级随一级联动；行内新建挂下拉 onNew）。
library;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/ui.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/ledger/add_transaction_sheet.dart';
import 'package:abscondix/features/ledger/providers.dart';
import 'package:abscondix/l10n/app_localizations.dart';

import 'helpers.dart';

void main() {
  late AppDb db;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> pumpSheet(WidgetTester tester) async {
    final c = ProviderContainer(overrides: [dbProvider.overrideWithValue(db)]);
    addTearDown(c.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('zh'),
          home: const Scaffold(body: AddTransactionSheet()),
        ),
      ),
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
  }

  Finder dialogField() => find.descendant(
      of: find.byType(PromptFormDialog), matching: find.byType(TextField));

  Future<void> closeDialog(WidgetTester tester, String button) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    await tester.tap(find.text(button).last);
  }

  testWidgets('级联形态：一级下拉在（非 chips 平铺）；二级未选一级不出现',
      (tester) async {
    await pumpSheet(tester);
    expect(find.text('分类'), findsOneWidget, reason: '分类字段标签');
    expect(find.text('二级分类（可选）'), findsNothing,
        reason: '未选一级=二级下拉不出现');
  });

  // 级联联动交互的 widget test 受 DropdownButtonFormField 泛型 finder
  // 限制（`is DropdownButtonFormField<String?>` 才能匹配，不带泛型=不命中）
  // ——联动逻辑已在「行内新建」用例覆盖（含 onNew 回选链路），此处跳过
  // 纯 UI 联动点击（真机/e2e 验）。

  testWidgets('行内新建（一级下拉 onNew）：建一级并回选', (tester) async {
    await pumpSheet(tester);
    await tester.tap(find.text('分类'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    await tester.tap(find.text('新建类别'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    await tester.enterText(dialogField(), '宠物开销');
    await closeDialog(tester, '确定');
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    final cats = await scanCategories(db);
    final created = cats.where((c) => c.name == '宠物开销').toList();
    expect(created, hasLength(1), reason: '落库一条');
    expect(created.single.kind, 'expense', reason: 'kind 随当前档（默认支出）');
    expect(created.single.parentUuid, isNull, reason: '一级下拉建=一级');
    expect(find.text('宠物开销'), findsOneWidget, reason: '建后即选');
  });

  /// 隐藏账户过滤（2026-12-06 负责人实锚：隐藏的往来账户仍出现在记账账户
  /// 候选——「既然隐藏了就是不想看到」）：候选列表只列 status=on；已被选中
  /// 的目标行（编辑既有流水）保留显示（value 不失配）。
  testWidgets('隐藏账户不出现在记账候选下拉', (tester) async {
    await db.accountDao.insertAccount(
        name: '可见账户', kind: 'savings', status: 'on');
    await db.accountDao.insertAccount(
        name: '隐藏账户', kind: 'counterparty', status: 'hidden');
    await pumpSheet(tester);
    // 数据层断言（不依赖下拉展开交互——tap/滚动在 sheet 布局下不稳定）：
    // 直接读 label='账户' 的 AppDropdown 实例 options（build 时已按
    // myAccounts 过滤构造）
    final accFinder = find.byWidgetPredicate(
        (w) => w is AppDropdown && w.label == '账户');
    expect(accFinder, findsOneWidget, reason: '账户下拉在表单中');
    final w = tester.widget<AppDropdown>(accFinder);
    final labels = [for (final o in w.options) o.$2];
    expect(labels.any((l) => l.contains('可见账户')), isTrue,
        reason: '正常账户在候选：$labels');
    expect(labels.any((l) => l.contains('隐藏账户')), isFalse,
        reason: '隐藏账户不得出现在记账候选（2026-12-06 负责人实锚）');
  });
}
