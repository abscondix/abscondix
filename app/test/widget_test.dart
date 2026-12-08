// ignore_for_file: unused_import
import 'dart:convert';
import 'dart:typed_data';

import 'helpers.dart';
import 'package:abscondix/core/brand_mark.dart' show BrandMark;
import 'package:abscondix/core/global_bar.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/seed.dart';
import 'package:abscondix/features/items/attachment_field.dart';
import 'package:abscondix/features/insight/insight_digest.dart';
import 'package:abscondix/features/insight/insight_engine.dart';
import 'package:abscondix/features/items/item_form.dart';
import 'package:abscondix/features/items/photo_service.dart';
import 'package:abscondix/features/items/photo_store.dart';
import 'package:abscondix/features/items/providers.dart';
import 'package:abscondix/features/items/location_dict.dart';
import 'package:abscondix/features/ledger/add_transaction_sheet.dart';
import 'package:abscondix/features/ledger/providers.dart';
import 'package:abscondix/features/settings/locale_provider.dart';
import 'package:abscondix/l10n/app_localizations.dart';
import 'package:abscondix/main.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// 导航 tab 点击锚（窄=NavigationBar/宽=NavigationRail，且排除页面同名标题）
Finder navTab(String label) => find.descendant(
    of: find.byWidgetPredicate(
        (w) => w is NavigationBar || w is NavigationRail),
    matching: find.text(label));

/// P2 壳切换批：品牌标点击锚（DtGlobalBar 品牌标 = 设置中心入口；
/// 2026-11-07 图标批：盾形 ClipPath 退役 → BrandMark 双凹夹菱）
Finder settingsBadge() => find.descendant(
    of: find.byType(DtGlobalBar), matching: find.byType(BrandMark));


/// 6 tab 导航（2026-09-07）：窄视口点击区挤压——点导航的用例放大视口
/// （与懒构建列表同款手法；Material NavigationBar 舒适上限 5 tab）。
void wideViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 2000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// 健康快捷录入（四轮统一律：FAB=唯一新增入口；2026-10-16 2c 就医拆
/// tab：care 混排格拆就诊/检查两格——FAB 按格直派，弹层选择撤；
/// [typeLabel] zh：就诊记录/体检指标/用药计划/检查记录）
Future<void> openHealthCapture(WidgetTester tester, String typeLabel) async {
  await tester.tap(find.descendant(
      of: find.byType(NavigationBar), matching: find.text('健康')));
  await tester.pumpAndSettle(const Duration(milliseconds: 400));
  // 2c 四格：用药/指标/就诊/检查（FAB 按格直派对应表单）
  const segOf = {
    '就诊记录': '就诊',
    '体检指标': '指标',
    '用药计划': '用药',
    '检查记录': '检查',
  };
  await tester.tap(find.text(segOf[typeLabel]!));
  await tester.pumpAndSettle(const Duration(milliseconds: 400));
  // FAB tooltip=格内直派动作（就诊格=新增就诊/检查格=新增检查——与
  // typeLabel 同名；指标/用药同理）
  await tester.tap(find.byTooltip(typeLabel == '就诊记录' ? '新增就诊' : typeLabel == '检查记录' ? '新增检查' : typeLabel));
  await tester.pumpAndSettle(const Duration(milliseconds: 200));
}

void main() {
  // 内存库隔离：不触碰真实应用库，也避免 drift 定时器挂起测试
  late AppDb db;
  late ProviderContainer container;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
    // 词典播种语言跟随 ui_locale（测试系统 en，显式中文用户）
    await db.setMeta('ui_locale', 'zh');
    // 跳过隐私首开引导（2026-09-07）：新库必弹对话框会挡住导航点击
    await db.setMeta('privacy_first_ask_shown', '1');
    await seedIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    await seedItemsIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    container = ProviderContainer(
      overrides: [
        dbProvider.overrideWithValue(db),
        // 测试环境系统 locale=en，中文断言统一固定 zh（i18n 2026-09-01）
        localeProvider.overrideWith((ref) =>
            LocaleNotifier(ref.watch(dbProvider), initial: const Locale('zh'))),
        // 照片统一接口（2026-09-10）：内存空 store——miss 即占位（占位语义回归钉死），
        // 零插件零网络（真实 provider 在 fake_async 会挂死 settle）
        itemPhotoStoreProvider.overrideWith((ref) async => MemPhotoStore()),
        photoServiceProvider.overrideWith((ref) => PhotoService(
            db, () async => MemPhotoStore(), NoopPhotoClient())),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  testWidgets('记账主页冒烟测试：标题 + FAB 存在，不崩溃', (tester) async {
    wideViewport(tester);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const AbscondixApp(),
      ),
    );
    // 同意门 provider 是 FutureProvider（测试环境即时 true，但仍需微任务
    // 解析）——先解析完再断言（2026-11-24 批：gate 加载中渲染等待页而非
    // 直接放行 shell，首帧内容=spinner）
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    expect(find.text('记账'), findsWidgets);
    // 拍板 2026-10-18：初始域=「今天」格（聚合统计页）无 FAB——
    // 壳层不挂（钉死）；切记账域后 FAB 恢复
    expect(find.byType(FloatingActionButton), findsNothing,
        reason: '「今天」格无新增语义——FAB 由壳层不挂');
    // 让流的首帧完成
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.byType(MaterialApp), findsOneWidget);
  });

  testWidgets('洞察卡（P4.2）：默认关闭不显示；开启引擎命中后今日视图出卡；管理页开关+参数组', (tester) async {
    wideViewport(tester);
    // 造命中数据：逾期日程 ×3（pile 规则）
    for (var i = 1; i <= 3; i++) {
      await db.scheduleDao.insertEntry(title: '过期$i', date: '2026-08-0$i');
    }

    // 10-12 批：DashboardPage 撤销——洞察卡在今日视图摘要区（落地页）
    await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const AbscondixApp()));
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    expect(find.textContaining('日程已逾期'), findsNothing, reason: '默认关闭零打扰');

    // 设置中心 → 智能 AI 组页 → 开洞察卡开关（P4b 五组行）
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container, child: const AbscondixApp()));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    await tester.tap(settingsBadge());
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    // 2026-09-11 重排：洞察并入「智能」组（与 AI 同组），先展开组
    // 2022-10-13 二轮拆组：智能 AI 独立组页（洞察/AI/模型）
    await tester.tap(find.text('智能'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    await tester.tap(find.text('洞察卡'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    // 引擎命中出卡——10-12 批：DashboardPage 撤销，洞察卡迁今日视图
    // 摘要区（InsightDigest）——直测组件渲染链（引擎触发=meta 开关，
    // 壳挂载由今日视图结构锚覆盖）
    await InsightEngine(db).run();
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: testApp(const Scaffold(body: InsightDigest()))));
    await tester.pumpAndSettle(const Duration(milliseconds: 800));
    expect(find.textContaining('日程已逾期 3'), findsOneWidget,
        reason: '洞察命中卡渲染（InsightDigest）');
    // 参数表单四项在开启后可见
    // （管理页参数输入框已在开关用例覆盖渲染，这里断言卡文案即可）
  });

  testWidgets('物品页冒烟：切到物品 tab，标题与 kind 切换渲染', (tester) async {
    wideViewport(tester);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const AbscondixApp(),
      ),
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 200));

    await tester.tap(navTab('物品'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));

    expect(find.text('物品'), findsWidgets, reason: 'AppBar 标题与导航项同名');
    // 2026-10-09 批⑤：kind chips 撤——实物/虚拟升一级 segmented 格
    expect(find.text('实物'), findsOneWidget, reason: '一级 segmented 实物格');
    expect(find.text('虚拟'), findsOneWidget, reason: '一级 segmented 虚拟格');
    expect(find.text('暂无物品，点 + 新增'), findsOneWidget, reason: '空库空列表态');
  });

  testWidgets('事件操作冒烟：条目菜单含借出/事件历史；DAO 借出后状态 chip 变「借出中」', (tester) async {
    wideViewport(tester);
    final uuid = await db.itemDao.insertItem(
        kind: 'physical', name: '冒烟相机', categoryUuid: 'seed-icat-p-01');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const AbscondixApp(),
      ),
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 200));

    await tester.tap(navTab('物品'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    expect(find.text('冒烟相机'), findsOneWidget);
    expect(find.text('在库'), findsOneWidget, reason: '初始状态 chip');

    await tester.tap(find.byIcon(Icons.more_vert).last); // 十一轮：域头 also more_vert——行内钮取 last
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    expect(find.text('借出'), findsOneWidget, reason: '菜单有借出入口');
    expect(find.text('事件历史'), findsOneWidget, reason: '菜单有历史入口');
    expect(find.text('归还'), findsNothing, reason: '在库状态无归还项');

    await tester.tapAt(const Offset(10, 10)); // 关闭菜单
    await tester.pumpAndSettle(const Duration(milliseconds: 200));

    // 走 DAO 事件联动（表单交互由人工验收），UI 流应反映新状态
    await db.itemDao.applyEvent(
        itemUuid: uuid, eventType: 'lend', eventDate: '2026-08-30',
        counterparty: '张三', expectedReturnDate: '2026-09-13');
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    expect(find.text('借出中'), findsOneWidget, reason: '事件联动后状态 chip 更新');
  });

  testWidgets('到期提醒冒烟：明天保修到期的物品在条目内出现提醒行（合二为一）', (tester) async {
    wideViewport(tester);
    final n = DateTime.now().add(const Duration(days: 1));
    final tomorrow =
        '${n.year}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
    await db.itemDao.insertItem(
        kind: 'physical', name: '冒烟扫地机器人', categoryUuid: 'seed-icat-p-02',
        warrantyUntil: tomorrow);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const AbscondixApp(),
      ),
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 200));

    await tester.tap(navTab('物品'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));

    expect(find.text('冒烟扫地机器人'), findsOneWidget);
    expect(find.text('保修到期 · 剩 1 天'), findsOneWidget, reason: '条目内提醒行（无头部提醒区）');
    expect(find.text('到期提醒（1）'), findsNothing, reason: '头部提醒区已撤');
  });

  testWidgets('照片冒烟（切片4）：列表条目显示缩略图；新增表单有照片区与添加按钮', (tester) async {
    wideViewport(tester);
    // 内存 FakeStore：widget 层冒烟不做真实 IO（fake_async 中文件 IO 永不完成；
    // IO 实现由 photo_store_io_test.dart 覆盖）
    final store = MemPhotoStore();
    const pngB64 =
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==';
    final png = Uint8List.fromList(base64Decode(pngB64));
    final saved = await store.save(png, ext: 'png');
    await db.itemDao.insertItem(
        kind: 'physical',
        name: '冒烟手机',
        categoryUuid: 'seed-icat-p-01',
        photoMeta: encodePhotoMeta(
            [ItemPhotoMetaEntry(file: saved.file, fek: saved.fek, note: '背面')]));
    final c2 = ProviderContainer(overrides: [
      dbProvider.overrideWithValue(db),
      itemPhotoStoreProvider.overrideWith((ref) async => store),
      localeProvider.overrideWith((ref) =>
          LocaleNotifier(ref.watch(dbProvider), initial: const Locale('zh'))),
    ]);
    addTearDown(c2.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: c2, child: const AbscondixApp()),
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    await tester.tap(navTab('物品'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));

    expect(find.text('冒烟手机'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget, reason: '条目 leading 第一张照片缩略图');

    // 新增物品表单（交互 P1：页面 FAB 已撤——Quick Capture 角标承载入口）
    final fab = find.byTooltip('加物品');
    await tester.tap(fab);
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    // 2026-10-16 附件统一批：照片区并入附件统一区——节标题=attachSectionTitle
    expect(find.text('附件（端到端加密）'), findsOneWidget,
        reason: 'physical 表单附件统一区（照片墙内嵌）');
    // 2026-10-16 验收批：四类添加入口统一为四格按钮（照片=首格）
    expect(find.byIcon(Icons.add_a_photo_outlined), findsOneWidget, reason: '添加照片按钮');
  });

  testWidgets('位置建议：已选「随身/挂脖」后聚焦仍显示全量候选（仅排除已选值自身）', (tester) async {
    wideViewport(tester);
    // 表单照片区 watch photoStore，IO 实现在 fake_async 永不完成 → 内存 FakeStore
    // 位置词典：业务种子从资产读（testWidgets rootBundle 时序不稳）→ 显式注入
    final c2 = ProviderContainer(overrides: [
      dbProvider.overrideWithValue(db),
      itemPhotoStoreProvider.overrideWith((ref) async => MemPhotoStore()),
      locationDictProvider.overrideWith((ref) => LocationDictNotifier(
          LocationDict(ref.watch(dbProvider), catalog: loadTestLocationSeeds()))),
    ]);
    addTearDown(c2.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c2,
        child: MaterialApp(
          // 裸壳补 l10n delegates（ItemFormDialog 依赖 AppLocalizations）
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('zh'),
          home: const Scaffold(body: ItemFormDialog()),
        ),
      ),
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 300)); // 位置词典播种

    // 复现反馈场景：在哪=随身、放哪=挂脖（均为预置词典项）
    final roomField = find.widgetWithText(TextField, '位置·在哪');
    final spotField = find.widgetWithText(TextField, '位置·放哪');
    await tester.enterText(roomField, '随身');
    await tester.pump();
    await tester.enterText(spotField, '挂脖');
    await tester.pump();

    // 聚焦「在哪」：其余房间候选全量可见，已选的随身不重复出现
    await tester.ensureVisible(roomField);
    await tester.tap(roomField);
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.widgetWithText(InputChip, '厨房'), findsOneWidget, reason: '已填值不再滤掉其余候选');
    expect(find.widgetWithText(InputChip, '客厅'), findsOneWidget);
    expect(find.widgetWithText(InputChip, '随身'), findsNothing, reason: '已选值自身排除');
    expect(find.text('无匹配预置，直接输入即可（保存后自动记住）'), findsNothing, reason: '词典非空不提示无匹配');

    // 聚焦「放哪」：随身的收纳候选全量可见（房间级联保留），已选的挂脖排除
    await tester.ensureVisible(spotField);
    await tester.tap(spotField);
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.widgetWithText(InputChip, '手腕'), findsOneWidget, reason: '房间级联：随身下收纳');
    expect(find.widgetWithText(InputChip, '身上'), findsOneWidget);
    expect(find.widgetWithText(InputChip, '挂脖'), findsNothing, reason: '已选值自身排除');
    expect(find.text('无匹配预置，直接输入即可（保存后自动记住）'), findsNothing);
  });

  testWidgets('i18n：切英文导航变 Ledger；占位语种映射英文且持久化原始选择；跟随系统(en)显英文', (tester) async {
    wideViewport(tester);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const AbscondixApp()),
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.text('记账'), findsWidgets, reason: '测试 override 初始 zh（tab+标题）');

    // 手选英文：试点文案切换
    await container.read(localeProvider.notifier).set(const Locale('en'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.text('Records'), findsWidgets);
    // P2 壳：管理 tab 下线——改断设置中心入口（盾标徽标常在）+记账域仍在
    expect(find.byType(DtGlobalBar), findsOneWidget, reason: '全局条在（含设置入口）');
    expect(find.text('记账'), findsNothing, reason: '旧文案不再出现');
    expect(await db.getMeta('ui_locale'), 'en');

    // 2026-11-21：fr 有自己的 ARB（不再映射英文）——导航应为法语
    await container.read(localeProvider.notifier).setByCode('fr');
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.text('Comptes'), findsWidgets, reason: '法语 ARB 生效');
    expect(await db.getMeta('ui_locale'), 'fr', reason: '持久化原始选择');

    // 跟随系统：测试环境 locale=en → 英文兜底逻辑同路径
    await container.read(localeProvider.notifier).set(null);
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(await db.getMeta('ui_locale'), 'system');
    expect(find.text('Records'), findsWidgets);
  });

  testWidgets('记账挂账户（切片2）：选账户保存后交易归属正确且余额联动', (tester) async {
    wideViewport(tester);
    final accDao = db.accountDao;
    final cash = await accDao.insertAccount(name: '现金', kind: 'virtual', initialBalanceCents: 50000);
    await accDao.insertAccount(name: '美元卡', kind: 'credit', currency: 'USD');

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const AbscondixApp()),
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    // P2 壳：落地页=事务域（FAB 主钮=新日程）——先切记账域再开记账弹层
    await tester.tap(navTab('记账').first);
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    // 明细页 FAB 打开记账弹层（2026-11-13 级联批：chips→下拉——直接带
    // prefill 打开（分类/金额预填），选账户后保存验链路）
    final cats2 = await container.read(categoriesProvider.future);
    final expenseCat2 = cats2.firstWhere((c) => c.kind == 'expense');
    showAddTransactionSheet(tester.element(find.byType(Scaffold).first),
        prefillCategoryUuid: expenseCat2.uuid,
        prefillAmountCents: 1234);
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    await tester.pump();
    // 选账户=现金：descendant 定位弹层内的「账户」下拉（避免与筛选条
    // chip 撞文案——2026-11-07 重构批实锚）
    final sheetAccount = find.descendant(
        of: find.byType(AddTransactionSheet),
        matching: find.text('账户'));
    if (sheetAccount.evaluate().isNotEmpty) {
      await tester.tap(sheetAccount.first);
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
      await tester.tap(find.text('现金（¥）').last);
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
    }
    // 弹层取消钮统一底栏后内容区变矮——保存钮滚到可见再点（2026-11-06）
    await tester.scrollUntilVisible(
        find.text('保存'), 120, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    final txns = await scanTxns(db);
    final t = txns.lastWhere((x) => x.kind == 'expense');
    expect(t.accountUuid, cash, reason: '交易挂到现金账户');
    expect(t.amount, 1234);
    final balance = await db.accountDao.watchBalance(cash).first;
    expect(balance, 50000 - 1234, reason: '余额联动：期初500-支出12.34');
  });

  testWidgets('流水详情弹层（待办池#2a）：点明细行看全字段；删除可撤销', (tester) async {
    wideViewport(tester);
    final accDao = db.accountDao;
    final cash =
        await accDao.insertAccount(name: '现金', kind: 'virtual', initialBalanceCents: 50000);
    await db.ledgerDao.insertTransaction(
      bookUuid: (await db.ledgerDao.defaultBook())!.uuid,
      categoryUuid: 'sc2-e-survival-food',
      kind: 'expense',
      amount: 1234,
      note: '午餐',
      tags: '["工作日"]',
      // 本月相对日期（2026-10-01 实锚：硬编码 9 月在 10 月跑 → 当前月视图
      // 无此行 → tap 假失败；CI 昨夜 9 月绿纯属日期运气）
      occurredAt: DateTime(DateTime.now().year, DateTime.now().month, 1, 12, 30),
      accountUuid: cash,
      currency: 'CNY',
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const AbscondixApp()),
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    await tester.tap(navTab('记账'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    await tester.tap(find.textContaining('午餐'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    expect(find.text('流水详情'), findsOneWidget);
    // 类型标签锚定弹层内（P3 概览卡也有「支出」防歧义）；2026-10-24 弹窗
    // 统一后无 Dialog widget——经弹层独有字段「流水号」的 Material 祖先锚
    final sheet = find
        .ancestor(of: find.text('流水号'), matching: find.byType(Material))
        .first;
    expect(find.descendant(of: sheet, matching: find.text('支出')),
        findsOneWidget);
    expect(find.textContaining('12.34'), findsWidgets);
    expect(find.text('现金'), findsWidgets);
    expect(find.text('工作日'), findsOneWidget);
    expect(find.text('流水号'), findsOneWidget);
    expect(find.text('发生时间'), findsOneWidget);

    // 删除 → 软删（列表消失），提示"已移入回收站"（无内联撤销，走回收站）
    await tester.ensureVisible(find.text('删除此笔流水'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    await tester.tap(find.text('删除此笔流水'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 200));
    var txns = await scanTxns(db);
    expect(txns.where((x) => x.kind == 'expense').first.deleted, isTrue,
        reason: '弹层删除=软删');
    expect(find.text('已移入回收站'), findsOneWidget, reason: '轻提示，无撤销按钮');
    expect(find.text('撤销'), findsNothing);

    // 十三轮收敛：全量「已删除」撤（在哪删的去哪找——就近找回走各域齿轮
    // 分域回收站）；数据组页「回收站」行=「冲突历史」直达（全域版独有）
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    // 放大视口：整页懒构建一次性渲染（免滚动定位折叠组内条目）
    tester.view.physicalSize = const Size(1200, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.tap(settingsBadge());
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    await tester.tap(find.text('数据')); // 四组重划：数据组页=冲突历史直达
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.text('冲突历史'), findsWidgets, reason: '数据组页=冲突历史直达（收敛）');
    // 直达页为冲突专属（无已删除 tab）；被删流水的找回走记账域齿轮分域回收站
    await tester.tap(find.descendant(
        of: find.byType(ListTile), matching: find.text('冲突历史')).first);
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.text('暂无冲突记录'), findsOneWidget, reason: '冲突专属页（本次无冲突）');
    expect(find.text('已删除'), findsNothing, reason: '全域版已删除 tab 已撤');
    await tester.tap(find.byIcon(Icons.arrow_back).last);
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    await tester.tap(find.byIcon(Icons.arrow_back).last);
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    await tester.tap(find.byIcon(Icons.arrow_back).last);
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    // 记账域齿轮 → 分域回收站（就近找回）
    await tester.tap(navTab('记账').first);
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    await tester.tap(find.byIcon(Icons.more_vert).last); // 域头齿轮（行内钮取 last 同既有惯例）
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    await tester.tap(find.text('回收站'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.textContaining('12.34'), findsOneWidget, reason: '分域回收站里有被删流水');
    await tester.tap(find.byIcon(Icons.settings_backup_restore));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 200));
    txns = await scanTxns(db);
    expect(txns.where((x) => x.kind == 'expense').first.deleted, isFalse,
        reason: '回收站恢复=撤销删除');
    expect(find.text('回收站是空的'), findsOneWidget, reason: '恢复后回收站空');
  });

  testWidgets('账户详情页（待办池#2b）：卡片点击进入，期初/当前余额/逐笔流水可见，逐笔可点', (tester) async {
    wideViewport(tester);
    final accDao = db.accountDao;
    final a = await accDao.insertAccount(
        name: '现金', kind: 'virtual', initialBalanceCents: 50000);
    final b = await accDao.insertAccount(name: '储蓄卡', kind: 'savings');
    await db.ledgerDao.insertTransaction(
      bookUuid: (await db.ledgerDao.defaultBook())!.uuid,
      categoryUuid: 'sc2-e-survival-food',
      kind: 'expense',
      amount: 1234,
      occurredAt: DateTime(2026, 9, 2, 9),
      accountUuid: a,
      currency: 'CNY',
    );
    await accDao.transferBetweenAccounts(
        fromAccountUuid: a, toAccountUuid: b, fromAmountCents: 10000);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const AbscondixApp()),
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    // 设置中心 → 记账域 gear 深链（2026-10-09 统一验收批：根列表行已撤）
    // → 点「现金」卡片进详情页
    await tester.tap(navTab('记账').first);
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    await tester.tap(find.byTooltip('记账设置'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    await tester.tap(find.text('记账账户')); // 九轮拆分：账户独立直达
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    await tester.tap(find.text('现金'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    expect(find.text('现金'), findsOneWidget, reason: 'AppBar 标题=账户名（原管理页被路由盖住）');
    expect(find.text('逐笔流水'), findsOneWidget);
    expect(find.text('期初余额'), findsWidgets, reason: '余额卡 + 期初流水行');
    expect(find.text('当前余额'), findsOneWidget);
    expect(find.text('¥387.66'), findsOneWidget,
        reason: '当前余额：50000-1234-10000=38766 分');
    expect(find.text('转账至 储蓄卡'), findsOneWidget, reason: '转出流水行');

    // 逐笔可点：点流水行出详情弹层
    await tester.tap(find.text('转账至 储蓄卡'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.text('流水详情'), findsOneWidget);

    // 详情页编辑入口在 AppBar
    await tester.tapAt(const Offset(10, 10)); // 关弹层
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.byIcon(Icons.edit_outlined), findsOneWidget, reason: '编辑入口');
  });

  testWidgets('健康域知情门（P3 三件之三）：未同意只见门页无新增入口；同意后进空态', (tester) async {
    wideViewport(tester);
    await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const AbscondixApp()));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));

    await tester.tap(navTab('健康'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));

    expect(find.text('开启健康档案'), findsOneWidget);
    // 交互 P1：全局 Quick Capture 主钮（记账）保留；健康录入角标不出现
    // （PIPL 单独同意：未同意不建健康数据——入口不渲染）
    expect(find.byTooltip('记健康'), findsNothing, reason: '未同意无健康录入入口');
    expect(find.textContaining('不提供医疗建议'), findsOneWidget, reason: '非械宣称红线声明');

    await tester.tap(find.text('同意并开启'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    // 2c 四格=用药/指标/就诊/检查；各格独立空态
    expect(find.text('用药'), findsOneWidget, reason: '四格 segmented 在');
    await tester.tap(find.text('就诊'));
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    expect(find.textContaining('还没有就诊记录'), findsOneWidget,
        reason: '就诊·空态');
    expect(await db.getMeta('health_consent'), '1');
  });

  testWidgets('就诊记录（切片1）：新增→列表出现机构/科室/诊断；复诊一键生成日程', (tester) async {
    wideViewport(tester);
    await db.setMeta('health_consent', '1');
    await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const AbscondixApp()));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));

    await tester.tap(navTab('健康'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));

    // 新增就诊：填机构/科室/诊断，存复诊日期留待下一步
    await openHealthCapture(tester, '就诊记录');
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    await tester.enterText(find.widgetWithText(TextField, '医疗机构'), '市一医院');
    await tester.enterText(find.widgetWithText(TextField, '科室'), '心内科');
    await tester.enterText(
        find.widgetWithText(TextField, '诊断（医生原话，手动录入）'), '高血压');
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    expect(find.text('市一医院'), findsOneWidget);
    expect(find.textContaining('心内科 · 高血压'), findsOneWidget, reason: '副行=科室·诊断');

    // 编辑：补复诊日期（数字键入太深，直接 DAO 层改后重开页面验证生成按钮）
    final visit = (await db.healthDao.watchEntries().first).single;
    await db.healthDao.updateEntry(visit.uuid, followupDate: '2027-01-08');
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.textContaining('复诊 2027-01-08'), findsOneWidget);

    // 一键生成日程：按钮出现 → 点击 → 变已生成态 + schedules 路由有条目
    expect(find.byIcon(Icons.event_available_outlined), findsOneWidget);
    await tester.tap(find.byIcon(Icons.event_available_outlined));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    final schedules = await db.scheduleDao.watchEntries().first;
    expect(schedules, hasLength(1));
    expect(schedules.single.title, '复诊：市一医院 · 心内科');
    expect(schedules.single.date, '2027-01-08');
    expect(schedules.single.kind, 'event');
    expect((await db.healthDao.entryByUuid(visit.uuid))!.followupScheduleUuid,
        schedules.single.uuid, reason: '关联落库=去重依据');
    expect(find.byIcon(Icons.event_available), findsOneWidget, reason: '已生成态图标');
    expect(find.byIcon(Icons.event_available_outlined), findsNothing);
  });

  testWidgets('体检指标（切片2）：新增→筛选→摘要卡（最新/最早/条数）', (tester) async {
    await db.setMeta('health_consent', '1');
    await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const AbscondixApp()));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));

    // 预置三条：体重×2 + 血压 + 身高（DAO 直入，UI 验筛选/摘要/单位展示）
    final dao = db.healthDao;
    await dao.insertMetric(date: '2026-08-01', type: 'weight', value: '70.2');
    await dao.insertMetric(date: '2026-09-08', type: 'weight', value: '66.5');
    await dao.insertMetric(date: '2026-09-08', type: 'bp', value: '120/80');
    await dao.insertMetric(date: '2026-09-08', type: 'height', value: '172');

    await tester.tap(navTab('健康'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    await tester.tap(find.text('指标'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));

    // 全部：列表含各类型+单位后缀；摘要卡不显示（混合类型无意义）
    // 注：格式统一（CR-B4-014）后，与其它卡片同文案的位置可能 >1——断言至少一处
    expect(find.text('66.5 kg'), findsWidgets);
    expect(find.text('120/80 mmHg'), findsOneWidget);
    expect(find.text('172 cm'), findsOneWidget, reason: '身高带 cm 单位');
    expect(find.widgetWithText(ChoiceChip, '身高'), findsOneWidget, reason: '预置身高筛选');
    expect(find.text('最新'), findsNothing, reason: '未选类型时无摘要卡');

    // 筛选体重 → 摘要卡出现：最新 66.5 kg/2026-09-08，最早 70.2 kg/2026-08-01，2 条
    await tester.tap(find.widgetWithText(ChoiceChip, '体重'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    expect(find.textContaining('120/80'), findsNothing, reason: '血压被筛掉');
    expect(find.text('最新'), findsOneWidget);
    expect(find.text('66.5 kg'), findsWidgets, reason: '摘要卡+列表行各一处');
    expect(find.text('70.2 kg'), findsWidgets);
    expect(find.text('2 条'), findsOneWidget);

    // 新增弹层：类型下拉含预置五项+自定义
    await openHealthCapture(tester, '体检指标');
    expect(find.text('指标类型'), findsOneWidget);
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
  });

  testWidgets('用药计划（切片3）：新增→列表（剂量/时刻/长期/提醒标）；已结束排后', (tester) async {
    await db.setMeta('health_consent', '1');
    // DAO 直入两条：用药中 + 已结束
    final dao = db.healthDao;
    await dao.insertMedication(
        name: '阿司匹林',
        dosage: '1 片 100mg',
        times: ['08:00', '20:00'],
        startDate: '2026-09-01',
        remind: true);
    await dao.insertMedication(
        name: '旧药', times: ['09:00'], startDate: '2026-08-01', endDate: '2026-08-31');

    await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const AbscondixApp()));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    await tester.tap(navTab('健康'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    await tester.tap(find.text('用药'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));

    // 顺序：用药中在前，已结束在后
    expect(tester.getTopLeft(find.text('阿司匹林')).dy,
        lessThan(tester.getTopLeft(find.text('旧药')).dy));
    expect(find.textContaining('1 片 100mg · 08:00 / 20:00'), findsOneWidget);
    expect(find.textContaining('长期'), findsOneWidget);
    expect(find.textContaining('提醒开'), findsOneWidget);
    expect(find.textContaining('至 2026-08-31'), findsOneWidget, reason: '已结束药显示截止日');

    // 新增弹层冒烟：药名+时刻 chips+提醒开关齐全
    await openHealthCapture(tester, '用药计划');
    expect(find.text('药名 *'), findsOneWidget);
    expect(find.text('08:00'), findsOneWidget, reason: '新计划默认一个时刻');
    expect(find.text('到点提醒'), findsOneWidget);
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
  });

  testWidgets('检查记录（切片5）：列表按年分组+类型/机构/首行/照片数；弹层含照片区', (tester) async {
    await db.setMeta('health_consent', '1');
    final dao = db.healthDao;
    await dao.insertExam(
        date: '2026-09-08',
        kind: 'blood',
        org: '市一医院',
        items: '血常规：正常\n血糖 5.6',
        conclusion: '无明显异常',
        photoMeta: '[{"file":"a.jpg"},{"file":"b.jpg"}]');

    await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const AbscondixApp()));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    await tester.tap(navTab('健康'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    // 2c 四格：检查独立格
    await tester.tap(find.text('检查'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));

    expect(find.text('市一医院'), findsOneWidget, reason: '标题=机构');
    expect(find.textContaining('血检 · 血常规：正常 · 2 张照片'), findsOneWidget,
        reason: '副行=类型·首行·照片数');

    // 编辑弹层：照片区标题+缩略图占位（文件本体在测试库不存在→缺失占位，预期）
    await tester.tap(find.text('市一医院'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.text('检查类型'), findsOneWidget);
    // 2026-10-16 附件统一批：ExamPhotoSection 并入 AttachmentField 统一件
    expect(find.byType(AttachmentField), findsOneWidget);
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
  });
}

/// 内存照片存储已提为共享件 helpers.MemPhotoStore（2026-09-18，Quick Capture
/// 测试复用）。

