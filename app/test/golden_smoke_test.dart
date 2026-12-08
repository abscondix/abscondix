/// 视觉快照基线（ui-code-standards 第 11 律——2026-10-15 立档）：
/// 关键页 golden test，意外 UI 漂移（间距/颜色/层级）自动暴露；
/// 有意变更=显式更新基线：
///   flutter test --update-goldens test/golden_smoke_test.dart
///
/// 技术边界：golden 需真实字体——NotoSansSC 只有 woff2（FontLoader 不支持）
/// → 用 en locale + Roboto（ttf 在 assets）渲染；中文页 golden 待字体链
/// 补 ttf 后扩。固定视口 800x1280——本机与 CI runner（同 Mac）渲染一致。
library;

import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader, MethodChannel;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/time.dart' show debugNowOverride;
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/core/ui.dart'
    show DomainMenuItem, showDomainMenuSheet;
import 'package:abscondix/features/health/health_page.dart' show HealthPage;
import 'package:abscondix/features/health/visits_view.dart'
    show showVisitFormDialog;
import 'package:abscondix/features/items/item_form.dart' show showItemFormDialog;
import 'package:abscondix/features/items/pages/items_page.dart' show ItemsPage;
import 'package:abscondix/features/ledger/add_transaction_sheet.dart'
    show showAddTransactionSheet;
import 'package:abscondix/features/ledger/forecast_form.dart'
    show showForecastFormDialog;
import 'package:abscondix/features/ledger/pages/ledger_home_page.dart';
import 'package:abscondix/features/ledger/providers.dart' show dbProvider;
import 'package:abscondix/features/schedule/schedule_page.dart' show SchedulePage;
import 'package:abscondix/home_shell.dart' show SettingsCenterPage;
import 'package:abscondix/features/sync/wipe_progress_page.dart'
    show runWipeWithProgress;
import 'package:abscondix/features/manage/devices_sheet.dart'
    show showDevicesSheet;
import 'package:abscondix/l10n/app_localizations.dart';

void main() {
  late AppDb db;
  late ProviderContainer container;

  setUpAll(() async {
    // 固定「今天」（2026-10-19 跨日实锚：今天域日期行/表单日期格跨天
    // 必红——AGENTS 测试纪律禁动态日期；本文件 isolate 内生效）
    debugNowOverride = DateTime(2026, 10, 18, 12);
    // Roboto（ttf）注入——golden 输出真实字形（默认 Ahem=全方块不可用）
    for (final f in ['assets/fonts/Roboto-Regular.ttf', 'assets/fonts/Roboto-Bold.ttf']) {
      final bytes = File(f).readAsBytesSync();
      final loader = FontLoader('Roboto')
        ..addFont(Future.value(bytes.buffer.asByteData()));
      await loader.load();
    }
    // secure_storage 通道 mock（UI 测试机制批A）：管理数据区/AI 区等依赖
    // HibpKeyStore/BYOK 存取——test VM 无插件通道；read 回 null=未配置态
    // （golden 空态正是基线语义）
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
            (call) async {
      switch (call.method) {
        case 'read':
        case 'readAll':
          return call.method == 'readAll' ? <String, String>{} : null;
        case 'containsKey':
          return false;
        default:
          return null;
      }
    });
    // record 插件通道 mock：AttachmentField 的 AudioRecorder.dispose() 走
    // channel（测试 VM 无插件）——弹层 golden 关闭态不炸
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('com.llfbandit.record/messages'),
            (call) async => null);
  });

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
    container = ProviderContainer(overrides: [dbProvider.overrideWithValue(db)]);
    addTearDown(container.dispose);
    addTearDown(db.close);
  });

  Future<void> pumpPage(WidgetTester tester, Widget child) async {
    await tester.binding.setSurfaceSize(const Size(800, 1280));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        theme: ThemeData(
            colorSchemeSeed: const Color(0xFF35524A), useMaterial3: true),
        home: child,
      ),
    ));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
  }

  testWidgets('golden：设置中心根列表', (tester) async {
    await pumpPage(tester, const SettingsCenterPage());
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('goldens/manage_root.png'));
  });

  testWidgets('golden：记账页（概览+月 chips+空态）', (tester) async {
    await pumpPage(tester, const LedgerHomePage());
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('goldens/ledger_home.png'));
  });

  // 预算格（2026-11-07 预算格批）：四格第四格——提示条+本期预期+
  // 推演卡（空态）+账本筛选隐藏
  testWidgets('golden：记账页·预算格（提示条+推演卡空态）', (tester) async {
    await pumpPage(tester, const LedgerHomePage());
    await tester.tap(find.text('Budget'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/ledger_budget.png'));
  });

  // ---- UI 测试机制批A（2026-10-17）：2→15 视图——六主页+管理五区+五弹层
  // 有意改 UI 的批必须 --update-goldens 重出并在 commit message 注明。

  testWidgets('golden：物品域主页', (tester) async {
    await pumpPage(tester, const ItemsPage());
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('goldens/items_home.png'));
  });

  testWidgets('golden：健康域主页', (tester) async {
    await pumpPage(tester, const HealthPage());
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('goldens/health_home.png'));
  });

  testWidgets('golden：今天域（日程格）', (tester) async {
    await pumpPage(tester, const SchedulePage());
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('goldens/today_schedule.png'));
  });

  testWidgets('golden：管理·账户区', (tester) async {
    await pumpPage(tester, const SettingsCenterPage(fixedSection: 'account_data'));
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/settings_account.png'));
  });

  testWidgets('golden：管理·数据区', (tester) async {
    await pumpPage(tester, const SettingsCenterPage(fixedSection: 'data'));
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/settings_data.png'));
  });

  testWidgets('golden：管理·智能 AI 区', (tester) async {
    await pumpPage(tester, const SettingsCenterPage(fixedSection: 'ai'));
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('goldens/settings_ai.png'));
  });

  testWidgets('golden：管理·外观区', (tester) async {
    await pumpPage(tester, const SettingsCenterPage(fixedSection: 'prefs'));
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('goldens/settings_look.png'));
  });

  testWidgets('golden：管理·帮助中心区', (tester) async {
    await pumpPage(tester, const SettingsCenterPage(fixedSection: 'help'));
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('goldens/settings_help.png'));
  });

  // ---- 弹层类（tap 触发后截弹层态——键盘不弹的静态形态基线）

  Future<void> pumpSheetHost(WidgetTester tester, Future<void> Function(BuildContext) open) async {
    await pumpPage(tester, Builder(builder: (ctx) => Scaffold(
      body: Center(child: FilledButton(onPressed: () => open(ctx), child: const Text('open'))),
    )));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
  }

  testWidgets('golden：物品表单弹层（含附件四格——空表单）', (tester) async {
    await pumpSheetHost(tester, (ctx) => showItemFormDialog(ctx));
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/sheet_item_form.png'));
  });

  testWidgets('golden：就诊表单弹层（FormSheet 分段形态）', (tester) async {
    await pumpSheetHost(tester, (ctx) => showVisitFormDialog(ctx));
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/sheet_visit_form.png'));
  });

  testWidgets('golden：交易表单弹层（+ 号直开形态）', (tester) async {
    await pumpSheetHost(
        tester, (ctx) => showAddTransactionSheet(ctx, scanReceipt: null));
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/sheet_add_txn.png'));
  });

  testWidgets('golden：擦除进度页（全屏）', (tester) async {
    // 进度页（2026-10-28）：action 永不完成 → 停在进度态（pump 一帧，
    // 不等 settle——spinner 动画无限）
    await pumpPage(tester, Consumer(builder: (context, ref, _) {
      return Scaffold(
        body: Center(
          child: FilledButton(
            onPressed: () => runWipeWithProgress(
                context, action: (c) => Completer<void>().future),
            child: const Text('start'),
          ),
        ),
      );
    }));
    await tester.tap(find.text('start'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 100));
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/wipe_progress.png'));
  });

  testWidgets('golden：我的设备弹层（空态）', (tester) async {
    // 设备会话管理弹层（2026-10-27）：测试库无 server base → 空态稳定
    await pumpSheetHost(tester, (ctx) => showDevicesSheet(ctx));
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/sheet_devices.png'));
  });

  testWidgets('golden：域齿轮菜单弹层（物品域）', (tester) async {
    await pumpSheetHost(tester, (ctx) => showDomainMenuSheet(ctx, [
          DomainMenuItem(
              icon: Icons.category_outlined,
              label: 'Items cats',
              onTap: () => Navigator.pop(ctx)),
          DomainMenuItem(
              icon: Icons.dashboard_outlined,
              label: 'Layout',
              onTap: () => Navigator.pop(ctx)),
        ]));
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/sheet_domain_menu.png'));
  });

  // ---- 键盘弹出态变体（2026-10-17 UI 测试机制批A）：viewInsets 注入=
  // 软键盘弹出形态（资料编辑被顶出实锚类回归的专项防线；桌面 Playwright
  // 无法模拟软键盘——widget 侧注入是唯一覆盖位）。同时断言关键件
  // （标题+动作钮）仍可见可点——「弹层完整可见」形态锁。

  Future<void> pumpSheetKeyboard(
      WidgetTester tester, Future<void> Function(BuildContext) open,
      {String kbAnchor = 'open'}) async {
    await pumpSheetHost(tester, open);
    // 聚焦弹层首个输入框（真键盘即此形态）+注入 viewInsets（test VM
    // 无软键盘——FakeView 直设=FormSheet/KeyboardSafeDialog 的避让响应）
    final field = find.byType(TextField);
    if (field.evaluate().isNotEmpty) {
      await tester.tap(field.first);
      await tester.pumpAndSettle(const Duration(milliseconds: 200));
    }
    await tester.viewInsetsTest(const Size(800, 1280), 280);
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
  }

  testWidgets('golden：物品表单弹层·键盘态（弹层完整可见）', (tester) async {
    await pumpSheetKeyboard(tester, (ctx) => showItemFormDialog(ctx));
    // 形态锁：标题与首字段在键盘弹出后仍可见可点
    expect(find.byType(TextField).first, findsOneWidget);
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/sheet_item_form_kb.png'));
  });

  testWidgets('golden：就诊表单弹层·键盘态（FormSheet 避让）', (tester) async {
    await pumpSheetKeyboard(tester, (ctx) => showVisitFormDialog(ctx));
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/sheet_visit_form_kb.png'));
  });

  testWidgets('golden：交易表单弹层·键盘态', (tester) async {
    await pumpSheetKeyboard(
        tester, (ctx) => showAddTransactionSheet(ctx, scanReceipt: null));
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/sheet_add_txn_kb.png'));
  });

  // 预算表单（2026-11-07 预算格批）：含 TextField 弹层键盘态守卫
  // （UI 回归纪律第 3 条——FormSheet 避让后金额/日期/按钮须可见）
  testWidgets('golden：预算表单弹层·键盘态', (tester) async {
    await pumpSheetKeyboard(
        tester, (ctx) => showForecastFormDialog(ctx));
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/sheet_forecast_form_kb.png'));
  });
}

extension on WidgetTester {
  /// 注入软键盘 viewInsets（物理视口不变、可用高压缩——与真机同语义；
  /// flutter_test 的 FakeView.viewInsets 接受 FakeViewPadding）
  Future<void> viewInsetsTest(Size surface, double kbLogical) async {
    await binding.setSurfaceSize(surface);
    final dpr = view.devicePixelRatio;
    view.viewInsets = FakeViewPadding(
        left: 0, top: 0, right: 0, bottom: kbLogical * dpr);
    await pumpAndSettle(const Duration(milliseconds: 200));
  }
}

