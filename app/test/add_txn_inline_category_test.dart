/// 记账弹层分类行内新建（2026-09-12 统一件延伸）可测面：
/// chips 尾部「＋ 新建类别」→ promptNewName → insertCategory（kind 随当前收支档）
/// → invalidate 回选新建项。Web 端交互链归 ui_selftest；此处测持久化+渲染逻辑。
library;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/ui.dart' show PromptFormDialog;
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

  // 2026-10-24 弹窗终极统一：容器=showAppDialog 的 Material（无
  // AlertDialog widget）——锚内容件 PromptFormDialog
  Finder dialogField() => find.descendant(
      of: find.byType(PromptFormDialog), matching: find.byType(TextField));

  /// 输入后先失焦再关弹层：带焦点 pop 会触发框架 detached-EditableText
  /// composing-rect 断言级联（实测 7 帧），毒化后续帧导致找不到 chips。
  Future<void> closeDialog(WidgetTester tester, String button,
      {bool twoButtons = false}) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    // 2026-11-06 取消统一律后：主弹层取消/保存并排同屏两个「取消」相关钮
    // ——twoButtons=false 时取最后一个（主弹层行内钮在语义树后）
    final f = find.text(button);
    await tester.tap(twoButtons ? f.first : f.last);
  }

  testWidgets('＋ 新建类别：默认支出档建一级分类并回选', (tester) async {
    await pumpSheet(tester);

    // 2026-11-13 分类级联批：chips → 级联下拉，「新建类别」在下拉菜单内
    await tester.tap(find.text('分类'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    await tester.tap(find.text('新建类别').last);
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    await tester.enterText(dialogField(), '宠物开销');
    await closeDialog(tester, '确定');
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    final cats = await scanCategories(db);
    final created = cats.where((c) => c.name == '宠物开销').toList();
    expect(created, hasLength(1), reason: '落库一条');
    expect(created.single.kind, 'expense', reason: 'kind 随当前收支档（默认支出）');
    expect(created.single.parentUuid, isNull, reason: '行内建=一级分类（结构编辑归管理页）');
    expect(find.text('宠物开销'), findsOneWidget, reason: '新建后 chips 即现');
  });

  testWidgets('切收入档行内新建 → kind=income；取消不落库', (tester) async {
    await pumpSheet(tester);

    await tester.tap(find.text('收入'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    await tester.tap(find.text('分类'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    await tester.tap(find.text('新建类别').last);
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    await tester.enterText(dialogField(), '副业稿费');
    await closeDialog(tester, '确定');
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    final cats = await scanCategories(db);
    final created = cats.where((c) => c.name == '副业稿费').toList();
    expect(created, hasLength(1));
    expect(created.single.kind, 'income');

    // 取消路径：弹层输名后取消 → 不落库（2026-11-13 级联批：先开下拉）
    final before = (await scanCategories(db)).length;
    await tester.tap(find.text('分类'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    await tester.tap(find.text('新建类别').last);
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    await tester.enterText(dialogField(), '不应存在');
    await closeDialog(tester, '取消', twoButtons: false);
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    final after = await scanCategories(db);
    expect(after, hasLength(before), reason: '取消不落库');
    expect(after.where((c) => c.name == '不应存在'), isEmpty);
  });
}
