/// 窄屏适配冒烟（2026-09-11 起，2026-09-16 扩为矩阵）：屏宽 × 字体缩放渲染，
/// 抓 RenderFlex overflow（溢出在测试里表现为 exception——逐一断言 null）。
/// 目的=暴露真实溢出清单，修复后本测试常驻防回归。
///
/// 2026-09-16 窄屏适配批：加「字体缩放」维度——系统字体放大（无障碍）与窄屏
/// 叠加是历史上最典型的溢出源（实锚：320px 物品页筛选下拉溢出 34px，字体 1.5
/// 时 390px 也溢出 47px；根因 DropdownButton 未 isExpanded）。
library;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/seed.dart';
import 'package:abscondix/core/ui.dart';
import 'package:abscondix/l10n/app_localizations.dart';
import 'package:abscondix/main.dart';
import 'package:abscondix/features/ledger/providers.dart';
import 'package:abscondix/features/settings/locale_provider.dart';
import 'helpers.dart';
import 'widget_test.dart' show wideViewport, navTab, settingsBadge;
import 'package:abscondix/core/global_bar.dart';

/// 手机视口（Redmi K30 Pro 逻辑宽 393；默认取整 390）。
/// [width] 屏宽逻辑像素，[scale] 系统字体缩放（textScaleFactor）。
void narrowViewport(WidgetTester tester, {double width = 390, double scale = 1.0}) {
  tester.view.physicalSize = Size(width, 844);
  tester.view.devicePixelRatio = 1.0;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// 窄屏矩阵：320=小屏手机，390=常见手机；字体 1.0/1.3/1.5（无障碍放大档）。
const kViewportMatrix = <(double, double)>[
  (320, 1.0),
  (390, 1.0),
  (320, 1.3),
  (390, 1.3),
  (320, 1.5),
  (390, 1.5),
];

void main() {
  late AppDb db;
  late ProviderContainer container;

  setUp(() async {
    (db, container) = await bootTestEnv(healthConsent: true);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  // 四域逐个进入（P2 壳切换批：旧六 tab 下线——仪表盘撤、管理=盾标设置中心、
  // 日程并事务域）；任何 RenderFlex overflow 都会作为 exception 抛给 binding
  // ——逐一收网（管理页由「交互P1P2新面」组的设置中心用例覆盖）。
  final tabs = ['记账', '物品', '健康', '事务'];

  for (final (w, s) in kViewportMatrix) {
    for (final tab in tabs) {
      testWidgets('窄屏 ${w.toInt()}px x$s $tab：无布局溢出', (tester) async {
        narrowViewport(tester, width: w, scale: s);
        await tester.pumpWidget(UncontrolledProviderScope(
            container: container, child: const AbscondixApp()));
        await tester.pumpAndSettle(const Duration(milliseconds: 300));

        // 锚定底栏防撞页面同名文本；文本含匹配兜底截断
        final dest = find.descendant(
            of: find.byType(NavigationBar),
            matching: find.textContaining(tab));
        expect(dest, findsWidgets, reason: '底部导航应含 $tab');
        await tester.tap(dest.first);
        await tester.pumpAndSettle(const Duration(milliseconds: 500));

        // 核心断言：无未处理布局异常（overflow 会在此暴露）
        expect(tester.takeException(), isNull,
            reason: '$tab 页在 ${w.toInt()}px x$s 存在布局溢出，见上方输出');
      });
    }
  }

  // ---- 窄屏深扫（2026-09-12 批）：新面逐一进弹层/子页抓溢出 ----
  // 2026-09-16：参数化到「390×1.0 基准 + 320×1.3 最恶劣组合」两档。

  final deepViewports = <(double, double)>[(390, 1.0), (320, 1.3)];

  for (final (w, s) in deepViewports) {
    final tag = '${w.toInt()}px x$s';

    testWidgets('窄屏[$tag]：物品 gear→分类与位置（子 tab 逐个）无溢出', (tester) async {
      narrowViewport(tester, width: w, scale: s);
      await tester.pumpWidget(UncontrolledProviderScope(
          container: container, child: const AbscondixApp()));
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
      // 2026-10-09 二轮批②：分类中心按域拆分——物品 gear=kind 分类+位置
      await tester.tap(find.descendant(
          of: find.byType(NavigationBar), matching: find.text('物品')));
      await tester.pumpAndSettle(const Duration(milliseconds: 500));
      await tester.tap(find.byTooltip('物品设置'));
      await tester.pumpAndSettle(const Duration(milliseconds: 500));
      await tester.tap(find.text('物品分类与位置'));
      await tester.pumpAndSettle(const Duration(milliseconds: 500));
      // 循环滚动找 hub（位置锚点确认在屏）
      var opened = false;
      for (var i = 0; i < 10 && !opened; i++) {
        if (find.text('位置').evaluate().isNotEmpty) {
          opened = true;
          break;
        }
        await tester.drag(find.byType(ListView).first, const Offset(0, -240));
        await tester.pumpAndSettle(const Duration(milliseconds: 300));
      }
      expect(opened, isTrue, reason: '分类与位置（位置锚点）滚动可达');
      // chips 行锚定（singleChildScrollView）——scope=items 三 tab
      final chipsRow = find.ancestor(
          of: find.text('位置'), matching: find.byType(SingleChildScrollView));
      for (final t in ['实物', '虚拟', '位置']) {
        final hubChip = find.descendant(of: chipsRow, matching: find.text(t));
        expect(hubChip, findsOneWidget, reason: 'hub 子 chip[$t] 在 chips 行');
        await tester.tap(hubChip);
        await tester.pumpAndSettle(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull, reason: '分类与位置子 chip[$t] 窄屏溢出');
      }
    });

    testWidgets('窄屏[$tag]：记账弹层（含＋新建类别 chip）无溢出', (tester) async {
      narrowViewport(tester, width: w, scale: s);
      await tester.pumpWidget(UncontrolledProviderScope(
          container: container, child: const AbscondixApp()));
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
      await tester.tap(navTab('记账'));
      await tester.pumpAndSettle(const Duration(milliseconds: 400));
      // Quick Capture 主钮（heroTag quick-capture；窄屏另有左下搜索小 FAB 勿撞）
      final fab = find.byWidgetPredicate(
          (wd) => wd is FloatingActionButton && wd.heroTag == 'quick-capture');
      await tester.tap(fab.first);
      await tester.pumpAndSettle(const Duration(milliseconds: 600));
      expect(tester.takeException(), isNull, reason: '记账弹层窄屏溢出');
      // 2026-11-13 级联批：chips→下拉，「新建类别」在下拉菜单（关闭态）
      // ——改断言一级下拉 label 在（级联形态本身即防溢出方案）
      expect(find.text('分类'), findsOneWidget, reason: '分类字段在');
    });

    testWidgets('窄屏[$tag]：物品编辑表单（含状态下拉）无溢出', (tester) async {
      narrowViewport(tester, width: w, scale: s);
      await tester.pumpWidget(UncontrolledProviderScope(
          container: container, child: const AbscondixApp()));
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
      await tester.tap(navTab('物品'));
      await tester.pumpAndSettle(const Duration(milliseconds: 500));
      // 四轮统一律：空态钮撤——新增走壳层 FAB
      await tester.tap(find.byTooltip('加物品'));
      await tester.pumpAndSettle(const Duration(milliseconds: 600));
      expect(tester.takeException(), isNull, reason: '物品表单（新增态）窄屏溢出');
    });
  }

  // 布局编辑弹层：直弹编辑器（导航路径脆弱——弹层自身才是溢出检测面；
  // 交互链已有 layout_editor_test 全量覆盖）
  for (final (w, s) in deepViewports) {
    testWidgets('窄屏[${w.toInt()}px x$s]：布局编辑弹层（含默认开关）无溢出',
        (tester) async {
      narrowViewport(tester, width: w, scale: s);
      await tester.pumpWidget(MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('zh'),
        home: Scaffold(
          body: Builder(
            builder: (ctx) => Center(
              child: TextButton(
                onPressed: () => showLayoutEditor(
                  ctx,
                  title: '布局',
                  all: const [
                    LayoutEditItem('a', '甲乙丙丁'), LayoutEditItem('b', '乙'),
                    LayoutEditItem('c', '丙'), LayoutEditItem('d', '丁'),
                  ],
                  layout: const ['a', 'b', 'c', 'd'],
                  useDefault: false,
                  lockedIds: const {'a'},
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull, reason: '布局编辑弹层窄屏溢出');
      expect(find.text('默认布局'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  // ---- 真实长文案深度变体（2026-09-11 第二批）----
  // 构造真实用户数据形态：超长商品/机构/备注/标题 + 大金额 + 多币种极端值，
  // 逐页窄/宽双视口断言——种子空库干净不代表真实数据不炸（弹性收缩的真实考验）。
  group('长文案数据变体', () {
    late AppDb longDb;
    late ProviderContainer longContainer;

    setUp(() async {
      longDb = AppDb.test(NativeDatabase.memory());
      await longDb.setMeta('ui_locale', 'zh');
      await longDb.setMeta('privacy_first_ask_shown', '1');
      await longDb.setMeta('health_consent', '1');
      await seedIfEmpty(longDb, lang: 'zh', catalog: loadTestSeedCatalog());
      await seedItemsIfEmpty(longDb, lang: 'zh', catalog: loadTestSeedCatalog());
      await _seedLongData(longDb);
      longContainer = ProviderContainer(overrides: [
        dbProvider.overrideWithValue(longDb),
        localeProvider.overrideWith((ref) =>
            LocaleNotifier(ref.watch(dbProvider), initial: const Locale('zh'))),
      ]);
    });

    tearDown(() async {
      longContainer.dispose();
      await longDb.close();
    });

    for (final wide in [false, true]) {
      for (final scale in [1.0, 1.3]) {
        for (final tab in tabs) {
          testWidgets(
              '${wide ? '宽' : '窄'}屏 x$scale 长文案 $tab：无布局溢出', (tester) async {
            if (wide) {
              wideViewport(tester);
            } else {
              narrowViewport(tester, scale: scale);
            }
            tester.platformDispatcher.textScaleFactorTestValue = scale;
            await tester.pumpWidget(UncontrolledProviderScope(
                container: longContainer, child: const AbscondixApp()));
            await tester.pumpAndSettle(const Duration(milliseconds: 300));
            final dest = find.descendant(
                of: find.byType(NavigationBar),
                matching: find.textContaining(tab));
            expect(dest, findsWidgets);
            await tester.tap(dest.first);
            await tester.pumpAndSettle(const Duration(milliseconds: 600));
            expect(tester.takeException(), isNull,
                reason: '$tab 页（${wide ? '宽' : '窄'}屏 x$scale·长文案）存在布局溢出');
          });
        }
      }
    }
  });

  // ---- 交互 P1/P2 新面窄屏深扫（2026-09-18 窄屏适配批）----
  // 管理子壳区页 / Quick Capture 就诊 FormSheet / 命令面板（自适应留白）/
  // 交易明细 sheet——P1/P2 落地的新交互容器逐一在 390/320 × 1.0/1.3 过溢出。
  group('交互P1P2新面', () {
    for (final (w, s) in deepViewports) {
      final tag = '${w.toInt()}px x$s';

      testWidgets('窄屏[$tag]：命令面板（自适应留白）无溢出', (tester) async {
        narrowViewport(tester, width: w, scale: s);
        await tester.pumpWidget(UncontrolledProviderScope(
            container: container, child: const AbscondixApp()));
        await tester.pumpAndSettle(const Duration(milliseconds: 300));
        // P2 壳切换批：入口=全局条搜索（旧左下 global-search 浮钮下线；
        // 面板为 core/command_palette 新件——输入框无旧 cmd-palette-input key）
        await tester.tap(find.descendant(
            of: find.byType(DtGlobalBar), matching: find.byIcon(Icons.search)));
        await tester.pumpAndSettle(const Duration(milliseconds: 400));
        await tester.enterText(find.byType(TextField), '记');
        await tester.pumpAndSettle(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull, reason: '命令面板窄屏溢出');
        expect(find.byType(TextField), findsOneWidget, reason: '输入框在');
        // Dialog 吃 barrier tap：点顶部遮罩关闭
        await tester.tapAt(Offset(w / 2, 12));
        await tester.pumpAndSettle(const Duration(milliseconds: 300));
      });

      testWidgets('窄屏[$tag]：管理子壳根+账号与同步+主权区页无溢出', (tester) async {
        narrowViewport(tester, width: w, scale: s);
        await tester.pumpWidget(UncontrolledProviderScope(
            container: container, child: const AbscondixApp()));
        await tester.pumpAndSettle(const Duration(milliseconds: 300));
        await tester.tap(settingsBadge());
        await tester.pumpAndSettle(const Duration(milliseconds: 500));
        expect(tester.takeException(), isNull, reason: '管理根列表溢出');

        // 四组重划：数据主权（导出/回收站）在「我的数据」组页
        await tester.tap(find.text('数据'));
        await tester.pumpAndSettle(const Duration(milliseconds: 700));
        expect(tester.takeException(), isNull, reason: '数据组页溢出');
        await scrollAndTap(tester, find.text('数据导出')); // exportEntry tile
        await tester.pumpAndSettle(const Duration(milliseconds: 500));
        expect(tester.takeException(), isNull, reason: '数据主权 区页溢出');
      });

      testWidgets('窄屏[$tag]：就诊 FormSheet 分段无溢出', (tester) async {
        await db.setMeta('health_consent', '1');
        narrowViewport(tester, width: w, scale: s);
        await tester.pumpWidget(UncontrolledProviderScope(
            container: container, child: const AbscondixApp()));
        await tester.pumpAndSettle(const Duration(milliseconds: 300));
        await tester.tap(navTab('健康'));
        await tester.pumpAndSettle(const Duration(milliseconds: 500));
        // 2c 拆格：就诊格 FAB 直派新增就诊（弹层选择撤）
        await tester.tap(find.text('就诊'));
        await tester.pumpAndSettle(const Duration(milliseconds: 500));
        await tester.tap(find.byTooltip('新增就诊'));
        await tester.pumpAndSettle(const Duration(milliseconds: 500));
        expect(tester.takeException(), isNull, reason: '就诊 FormSheet 窄屏溢出');
        expect(find.text('基础信息'), findsOneWidget, reason: '分段标题在');
        // 遮罩关闭（sheet 无取消语义差异，barrier tap=dismiss）
        await tester.tapAt(Offset(w / 2, 12));
        await tester.pumpAndSettle(const Duration(milliseconds: 300));
      });

      testWidgets('窄屏[$tag]：交易明细 sheet（长备注）无溢出', (tester) async {
        // 走 dao（带 bookUuid）——ledger 列表按当前账本过滤，裸 rs.put 不入列
        final book = (await db.ledgerDao.defaultBook())!;
        await db.ledgerDao.insertTransaction(
          bookUuid: book.uuid,
          categoryUuid: 'sc2-e-survival-food',
          kind: 'expense',
          amount: 123456789,
          occurredAt: DateTime.now(),
          note: '窄屏长备注测试：网购大家电冰箱洗衣机烘干机三件套（含安装费与十年延保服务）分期第一期',
        );
        narrowViewport(tester, width: w, scale: s);
        await tester.pumpWidget(UncontrolledProviderScope(
            container: container, child: const AbscondixApp()));
        await tester.pumpAndSettle(const Duration(milliseconds: 400));
        await tester.tap(navTab('记账'));
        await tester.pumpAndSettle(const Duration(milliseconds: 500));
        await tester.tap(find.textContaining('窄屏长备注测试').first);
        await tester.pumpAndSettle(const Duration(milliseconds: 500));
        expect(tester.takeException(), isNull, reason: '交易明细 sheet 窄屏溢出');
        await tester.tapAt(Offset(w / 2, 12));
        await tester.pumpAndSettle(const Duration(milliseconds: 300));
      });
    }
  });
}

/// 构造极端但真实的长文案数据（各域挑展示列表行的关键字段下毒）
Future<void> _seedLongData(AppDb db) async {
  final accUuid = await db.accountDao
      .insertAccount(name: '长测账户', kind: 'savings', currency: 'CNY');
  // 明细：长备注 + 大金额 + 多币种大数
  for (var i = 0; i < 5; i++) {
    await db.rs.put('transactions', {
      'uuid': 'long-txn-$i',
      'owner_id': 'me',
      'kind': 'expense',
      'amount': 123456789 + i, // ¥1,234,567.89
      'currency': i.isEven ? 'CNY' : 'JPY',
      'account_uuid': accUuid,
      'category_uuid': null,
      'note': '超长备注文本：网购大家电冰箱洗衣机烘干机三件套（含安装费与十年延保服务）分期第一期 $i',
      'occurred_at': '2026-09-0${i + 1}T10:00:00.000Z',
      'created_at': '2026-09-0${i + 1}T10:00:00.000Z',
      'updated_at': '2026-09-0${i + 1}T10:00:00.000Z',
      'deleted': false,
    });
  }
  // 物品：长名称+长位置+长备注
  await db.rs.put('items', {
    'uuid': 'long-item-1',
    'owner_id': 'me',
    'name': '戴森 V15 Detect Absolute 无线吸尘器（长名称测试：含激光探测与全套配件收纳架）',
    'kind': 'physical',
    'category_uuid': null,
    'location': '客厅电视柜下层储物格（左侧靠墙第三个抽屉）',
    'note': '购买于官方旗舰店，保修期内，附件含五个吸头与两根延长杆',
    'purchase_date': '2025-11-11',
    'purchase_price': 439900,
    'warranty_until': '2028-11-11',
    'photo_meta': null,
    'created_at': '2026-09-01T00:00:00.000Z',
    'updated_at': '2026-09-01T00:00:00.000Z',
    'deleted': false,
  });
  // 日程：长标题
  await db.rs.put('schedules', {
    'uuid': 'long-sch-1',
    'owner_id': 'me',
    'title': '年度体检复查与牙科洁牙以及眼科验光配镜（长标题测试，一天多个项目）',
    'date': '2026-09-12',
    'time': '09:30',
    'remind_minutes': 30,
    'note': '携带既往报告与医保卡，先到三楼抽血',
    'done': false,
    'deleted': false,
    'created_at': '2026-09-01T00:00:00.000Z',
    'updated_at': '2026-09-01T00:00:00.000Z',
  });
  // 健康：长机构+长项目文本
  await db.rs.put('health_exams', {
    'uuid': 'long-exam-1',
    'owner_id': 'me',
    'date': '2026-09-05',
    'kind': 'blood',
    'org': '市第一人民医院国际医学部健康管理中心（长机构名测试）',
    'items': '血常规五分类：各项指标均在参考区间内；血脂四项：低密度脂蛋白胆固醇轻度偏高\n尿常规：正常',
    'conclusion': '总体无明显异常，建议低脂饮食并三个月后复查血脂',
    'photo_meta': null,
    'deleted': false,
    'created_at': '2026-09-05T00:00:00.000Z',
    'updated_at': '2026-09-05T00:00:00.000Z',
  });
  // 保险库：长条目名
  await db.rs.put('vault_entries', {
    'uuid': 'long-vault-1',
    'owner_id': 'me',
    'title': '公司统一身份认证平台（SSO）超长条目名称测试含部门与系统说明',
    'username': 'zhangsan@example-corp.com',
    'secret_cipher': null,
    'note': '密码按季度轮换，联系 IT 服务台重置',
    'deleted': false,
    'created_at': '2026-09-01T00:00:00.000Z',
    'updated_at': '2026-09-01T00:00:00.000Z',
  });
}
