import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/seed.dart';
import 'package:abscondix/features/ledger/providers.dart';
import 'package:abscondix/features/settings/locale_provider.dart';
import 'package:abscondix/main.dart';

import 'helpers.dart';

void main() {
  testWidgets('最小 HomeShell pump', (tester) async {
    final db = AppDb.test(NativeDatabase.memory());
    await db.setMeta('ui_locale', 'zh');
    await seedIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    await seedItemsIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    final container = ProviderContainer(
      overrides: [
        dbProvider.overrideWithValue(db),
        localeProvider.overrideWith((ref) =>
            LocaleNotifier(ref.watch(dbProvider), initial: const Locale('zh'))),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await db.close();
    });
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const AbscondixApp(),
    ));
    // 2026-09-11 UI P3：仪表盘卡片交错进入带延迟 Timer——pumpAndSettle 冲洗
    // 动画队列后断言（原意「最小 pump 不崩」语义不变）
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.byType(Navigator), findsOneWidget);
  });
}
