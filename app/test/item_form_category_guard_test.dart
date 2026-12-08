/// 物品表单分类下拉防护（批A4 用户实锚：「默认分类不见了」反复出现——
/// CI 钉死：新库种子下，实物/虚拟表单的分类下拉必须含各自默认分类）。
library;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/seed.dart';
import 'package:abscondix/features/items/item_form.dart';
import 'package:abscondix/features/items/providers.dart';
import 'package:abscondix/features/ledger/providers.dart' show dbProvider;
import 'package:abscondix/features/settings/locale_provider.dart';
import 'package:abscondix/l10n/app_localizations.dart';

import 'helpers.dart';

void main() {
  late AppDb db;
  late ProviderContainer c;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
    await db.setMeta('ui_locale', 'zh');
    await db.setMeta('privacy_first_ask_shown', '1');
    await seedIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    await seedItemsIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    c = ProviderContainer(overrides: [
      dbProvider.overrideWithValue(db),
      localeProvider.overrideWith((ref) =>
          LocaleNotifier(db, initial: const Locale('zh'))),
      itemPhotoStoreProvider.overrideWith((ref) async => MemPhotoStore()),
    ]);
  });

  tearDown(() async {
    c.dispose();
    await db.close();
  });

  Future<void> pumpForm(WidgetTester tester, {String? kind}) async {
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('zh'),
        home: const Scaffold(body: SizedBox()),
      ),
    ));
    // ignore: unawaited_futures
    showItemFormDialog(tester.element(find.byType(Scaffold)), initialKind: kind);
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
  }

  for (final (kind, defaultCat) in [('physical', '电子设备'), ('virtual', '会员')]) {
    testWidgets('$kind 格新增表单：分类下拉含默认分类（防护钉死）',
        (tester) async {
      await pumpForm(tester, kind: kind);

      // 打开分类下拉（AppDropdown 菜单在 overlay）
      await tester.tap(find.textContaining('分类'));
      await tester.pumpAndSettle(const Duration(milliseconds: 300));

      expect(find.text(defaultCat), findsOneWidget,
          reason: '$kind 默认分类必须出现在下拉（「不见了」bug 的 CI 防护）');
    });
  }
}
