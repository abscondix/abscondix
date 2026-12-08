import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/seed.dart';
import 'package:abscondix/features/ledger/providers.dart';
import 'package:abscondix/features/schedule/schedule_page.dart';
import 'package:abscondix/features/settings/locale_provider.dart';
import 'package:abscondix/main.dart';

import 'helpers.dart';

/// 导航 tab 点击锚（窄=NavigationBar/宽=NavigationRail，且排除页面同名标题）
Finder navTab(String label) => find.descendant(
    of: find.byWidgetPredicate(
        (w) => w is NavigationBar || w is NavigationRail),
    matching: find.text(label));

/// 白屏复现（2026-09-08 用户实锚：新建日程后日程 tab 白屏）
void main() {
  testWidgets('新建一条日程后日程页正常渲染', (tester) async {
    tester.view.physicalSize = const Size(1200, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final db = AppDb.test(NativeDatabase.memory());
    await db.setMeta('ui_locale', 'zh');
    await db.setMeta('privacy_first_ask_shown', '1');
    await seedIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    await seedItemsIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    // 直接造一条"今天带时间"的日程（用户场景）
    final n = DateTime.now();
    String p2(int v) => v.toString().padLeft(2, '0');
    await db.scheduleDao.insertEntry(
        title: '测试事务',
        date: '${n.year.toString().padLeft(4, '0')}-${p2(n.month)}-${p2(n.day)}',
        time: '${p2((n.hour + 1) % 24)}:30',
        remindMinutes: 15);
    final container = ProviderContainer(overrides: [
      dbProvider.overrideWithValue(db),
      localeProvider.overrideWith((ref) =>
          LocaleNotifier(ref.watch(dbProvider), initial: const Locale('zh'))),
    ]);
    addTearDown(() async {
      container.dispose();
      await db.close();
    });
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const AbscondixApp(),
    ));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    // 切到日程 tab
    await tester.tap(navTab('事务'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.text('测试事务'), findsOneWidget);
    expect(find.byType(SchedulePage), findsOneWidget);
  });
}
