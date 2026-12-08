/// 账本直达页回归（2026-10-18 用户验收批）：
/// ① 单账本也必须显示行（用户实锚「只有一个日常账本时该页面不显示」）；
/// ② 长按菜单改名/删除（本批新功能——DAO renameBook/deleteBook 落库）。
library;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/ledger/providers.dart';
import 'package:abscondix/home_shell.dart' show SettingsCenterPage;
import 'package:abscondix/l10n/app_localizations.dart';

void main() {
  late AppDb db;
  late ProviderContainer container;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
    container = ProviderContainer(overrides: [dbProvider.overrideWithValue(db)]);
    addTearDown(container.dispose);
    addTearDown(db.close);
  });

  Future<void> pump(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('zh'),
        home: child,
      ),
    ));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
  }

  testWidgets('单账本：直达页显示该账本行（不隐藏）', (tester) async {
    await db.ledgerDao.insertBook(name: '日常账本');
    await pump(tester, const SettingsCenterPage(fixedSection: 'ledger'));
    expect(find.text('日常账本'), findsOneWidget,
        reason: '单账本也必须显示（用户实锚：单账本时页面看不到账本行）');
  });

  testWidgets('两账本：均显示+删除走长按菜单（软删行，流水不动）', (tester) async {
    final u1 = await db.ledgerDao.insertBook(name: '账本A');
    await db.ledgerDao.insertBook(name: '账本B');
    await pump(tester, const SettingsCenterPage(fixedSection: 'ledger'));
    expect(find.text('账本A'), findsOneWidget);
    expect(find.text('账本B'), findsOneWidget);

    // 长按 → 菜单 → 删除 → 确认
    await tester.longPress(find.text('账本A'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('删除账本'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('删除账本').last); // confirmDangerous 确认钮
    await tester.pumpAndSettle();
    expect(find.text('账本A'), findsNothing, reason: '删除后行消失');
    expect(find.text('账本B'), findsOneWidget);

    // DAO 层：软删=行标记 deleted（books 流不吐），物理行仍在
    final raw = await db.rs.byUuid('books', u1);
    expect(raw?['deleted'], true, reason: '软删标记（回收站可恢复）');
  });
}
