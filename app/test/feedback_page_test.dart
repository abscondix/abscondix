/// 反馈页（2026-11-29 mailto 改版）：邮箱地址展示 + 复制（统一剪贴板件）
/// + 打开邮件按钮（mailto 预填版本/平台）。旧站内表单通道已撤。
library;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'
    show Clipboard, SystemChannels;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/crypto/key_vault.dart';
import 'package:abscondix/core/crypto/token_store.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/help/feedback_page.dart';
import 'package:abscondix/features/ledger/providers.dart';
import 'package:abscondix/features/settings/locale_provider.dart';
import 'package:abscondix/features/sync/sync_providers.dart';
import 'package:abscondix/l10n/app_localizations.dart';

void main() {
  late AppDb db;
  late TokenStore tokens;
  late ProviderContainer container;
  String? clipText; // 剪贴板通道 mock（测试 VM 无平台通道——golden 同款模式）

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      switch (call.method) {
        case 'Clipboard.setData':
          clipText = (call.arguments as Map?)?['text'] as String?;
          return null;
        case 'Clipboard.getData':
          return clipText == null ? null : <String, dynamic>{'text': clipText};
        default:
          return null;
      }
    });
  });

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
    await db.setMeta('ui_locale', 'zh');
    tokens = TokenStore(MemoryKeyVault());
    container = ProviderContainer(overrides: [
      dbProvider.overrideWithValue(db),
      localeProvider.overrideWith((ref) =>
          LocaleNotifier(ref.watch(dbProvider), initial: const Locale('zh'))),
      tokenStoreProvider.overrideWithValue(tokens),
    ]);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Widget host() => UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('zh'),
          home: const FeedbackPage(),
        ),
      );

  testWidgets('渲染：邮箱地址 + 说明 + 打开邮件/复制入口（无需登录）', (tester) async {
    await tester.pumpWidget(host());
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }

    expect(find.text('support@abscondix.com'), findsOneWidget);
    expect(find.textContaining('服务器故障期间也能送达'), findsOneWidget);
    expect(find.text('打开邮件客户端'), findsOneWidget);
    expect(find.byTooltip('复制邮箱地址'), findsOneWidget);
    // mailto 流程页无登录前置（邮件不依赖服务器——旧站内通道的登录门槛撤销）
    expect(find.textContaining('登录'), findsNothing);
  });

  testWidgets('复制：点击后地址进剪贴板', (tester) async {
    await tester.pumpWidget(host());
    // 不用 pumpAndSettle：snackbar 自动消失定时器会让它等到 10 分钟超时
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    await tester.tap(find.byTooltip('复制邮箱地址'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 300)); // snackbar 入场
    final data = await Clipboard.getData('text/plain');
    expect(data?.text, 'support@abscondix.com');
    expect(find.textContaining('已复制'), findsOneWidget);
  });
}
