/// 帮助中心（2026-09-19）：入口齐全 + 关于页字段。
library;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/config.dart';
import 'package:abscondix/core/crypto/key_vault.dart';
import 'package:abscondix/core/crypto/token_store.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/help/help_footer_info.dart';
import 'package:abscondix/features/help/help_section.dart';
import 'package:abscondix/features/ledger/providers.dart' show dbProvider;
import 'package:abscondix/features/sync/sync_providers.dart';
import 'package:abscondix/l10n/app_localizations.dart';

void main() {
  late AppDb db;
  late ProviderContainer container;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
    await db.setMeta('ui_locale', 'zh');
    container = ProviderContainer(overrides: [
      dbProvider.overrideWithValue(db),
      tokenStoreProvider.overrideWithValue(TokenStore(MemoryKeyVault())),
    ]);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Widget app(Widget home) => UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('zh'),
          home: home,
        ),
      );

  testWidgets('帮助中心入口齐全', (tester) async {
    await tester.pumpWidget(app(
        Scaffold(body: ListView(children: const [HelpSection()]))));
    for (final k in [
      '使用文档',
      '更新 / 下载安装包',
      '反馈 Bug / 建议',
      '隐私政策',
      '开源许可证',
      // 五轮：关于页撤——版本/服务器上提组页尾（HelpFooterInfo）
    ]) {
      expect(find.text(k), findsOneWidget, reason: '缺少入口：$k');
    }
    expect(find.text('关于'), findsNothing, reason: '关于页入口已撤（信息上提）');
  });

  testWidgets('帮助中心尾行显示版本/服务器（五轮：关于页撤信息上提）', (tester) async {
    await tester.pumpWidget(app(const HelpFooterInfo()));
    await tester.pump();
    // 版本/构建常显；服务器未配置时空串不显示（配置态由账户状态卡覆盖）
    for (final k in ['版本', '构建']) {
      expect(find.textContaining(k), findsOneWidget, reason: '缺少字段：$k');
    }
  });

  group('更新源回落 resolveUpdateBase（2026-10-02 默认服务器批）', () {
    test('用户已配置永远优先——不回落默认源', () {
      expect(resolveUpdateBase('https://my.selfhost.example'),
          'https://my.selfhost.example');
    });

    test('空白配置视同未配置', () {
      expect(resolveUpdateBase('   '), '');
    });

    test('未配置且编译期默认为空（开源构建形态）→ 不回落，维持中立', () {
      // 本测试进程未传 --dart-define=DEFAULT_SERVER_BASE，
      // kDefaultUpdateServerBase 恒为 ''——即 abscondix 开源构建的行为锚：
      // 未配置服务器时更新检查保持「提示先配置」现状。
      // （回落非空形态=官方 APK 构建注入后行为，只能真机/集成验证。）
      expect(kDefaultUpdateServerBase, '');
      expect(resolveUpdateBase(''), '');
    });
  });
}
