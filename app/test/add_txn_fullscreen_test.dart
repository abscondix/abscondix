/// 交易表单全屏试点（2026-11-12）：返回管线三态——空表单直关 /
/// dirty 先确认 / 确认放弃才关。壳=App 全屏（AppBar × + Scaffold）。
library;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/ledger/add_transaction_sheet.dart';
import 'package:abscondix/features/ledger/providers.dart' show dbProvider;
import 'package:abscondix/l10n/app_localizations.dart';

void main() {
  late AppDb db;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> open(WidgetTester tester) async {
    final c = ProviderContainer(overrides: [dbProvider.overrideWithValue(db)]);
    addTearDown(c.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('zh'),
          home: const Scaffold(),
        ),
      ),
    );
    final ctx = tester.element(find.byType(Scaffold));
    showAddTransactionSheet(ctx);
    await tester.pumpAndSettle();
  }

  testWidgets('全屏壳：AppBar × + 取消/保存行内并排', (tester) async {
    await open(tester);
    expect(find.byType(AppBar), findsOneWidget);
    expect(find.byIcon(Icons.close), findsOneWidget);
    // 行内取消/保存仍并排（统一律不变）
    expect(find.widgetWithText(OutlinedButton, '取消'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, '保存'), findsOneWidget);
  });

  testWidgets('空表单：行内取消直接关闭（无确认弹窗）', (tester) async {
    await open(tester);
    await tester.tap(find.widgetWithText(OutlinedButton, '取消'));
    await tester.pumpAndSettle();
    expect(find.byType(AppBar), findsNothing);
    expect(find.text('放弃修改'), findsNothing);
  });

  testWidgets('空表单：AppBar × 直接关闭', (tester) async {
    await open(tester);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.byType(AppBar), findsNothing);
  });

  testWidgets('dirty：取消先弹「放弃修改」确认；确认后才关闭', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField).first, '38.5');
    await tester.pump();
    await tester.tap(find.widgetWithText(OutlinedButton, '取消'));
    await tester.pumpAndSettle();
    // 表单还在（守卫弹窗已开）
    expect(find.byType(AppBar), findsOneWidget);
    expect(find.text('放弃修改'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, '放弃修改'));
    await tester.pumpAndSettle();
    expect(find.byType(AppBar), findsNothing);
  });

  testWidgets('dirty：× 与行内取消同管线（确认弹窗「不放弃」=留在表单）',
      (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField).first, '12');
    await tester.pump();
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text('放弃修改'), findsOneWidget);
    // 选择留在表单（确认弹窗的取消钮）
    await tester.tap(find.widgetWithText(TextButton, '取消').first);
    await tester.pumpAndSettle();
    expect(find.byType(AppBar), findsOneWidget);
    expect(find.text('放弃修改'), findsNothing);
    // 输入未丢
    expect(find.widgetWithText(TextField, '12'), findsOneWidget);
  });
}
