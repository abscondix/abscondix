/// 管理子区 section 左右边距统一回归（2026-09-25 间距审计批）：
/// 管理子区 ListView 无壳 padding，各 section 根部必须自带
/// `EdgeInsets.symmetric(horizontal: sectionPadding())`——实锚：洞察区
/// 曾裸 Column 贴边 0px，与模型/隐私区 16px 同页混用（用户视觉反馈）。
library;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/config.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/insight/insight_section.dart';
import 'package:abscondix/features/ledger/providers.dart' show dbProvider;
import 'package:abscondix/l10n/app_localizations.dart';

void main() {
  late AppDb db;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
    await db.setMeta('ui_locale', 'zh');
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> pump(WidgetTester tester, Widget child) async {
    final c = ProviderContainer(overrides: [dbProvider.overrideWithValue(db)]);
    addTearDown(c.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('zh'),
          home: Scaffold(body: ListView(children: [child])),
        ),
      ),
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
  }

  testWidgets('洞察区：内容左边距 = sectionPadding()（不再贴边）', (tester) async {
    await pump(tester, const InsightSection());
    final sw = find.byType(SwitchListTile).first;
    expect(tester.getTopLeft(sw).dx, closeTo(kSectionPadding, 0.5),
        reason: 'section 根部必须包 horizontal sectionPadding()');
  });
}
