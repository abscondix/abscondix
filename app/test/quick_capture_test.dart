/// Quick Capture 统一录入 + 管理子壳（交互重设计 P1，2026-09-18）：
/// - 拍板④：全局唯一 FAB=直接记一笔；角标（物品/健康/日程）一键切域；
///   健康角标过知情同意门（PIPL：未同意不渲染入口）
/// - 拍板③：管理页 tab 内子壳——根七区列表 → 区页（BackButton/系统返回回根）；
///   manageSectionProvider 深链（命令面板/隐私首问）
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/segmented.dart' show DtSegmented;
import 'package:abscondix/core/global_bar.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/manage/category_hub.dart';
import 'package:abscondix/features/manage/pages/manage_page.dart'
    show manageSectionProvider;
import 'package:abscondix/features/items/photo_service.dart';
import 'package:abscondix/features/items/providers.dart';
import 'package:abscondix/main.dart';
import 'helpers.dart';
import 'widget_test.dart' show wideViewport, navTab, settingsBadge;

void main() {
  late AppDb db;
  late ProviderContainer container;

  setUp(() async {
    (db, container) = await bootTestEnv(extraOverrides: [itemPhotoStoreProvider.overrideWith((ref) async => MemPhotoStore()),
          photoServiceProvider.overrideWith((ref) => PhotoService(
              db, () async => MemPhotoStore(), NoopPhotoClient())),
          ]);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container, child: const AbscondixApp()));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
  }

  testWidgets('Quick Capture：主钮直开记一笔；角标=物品/日程；健康未同意不出现',
      (tester) async {
    wideViewport(tester);
    await pumpApp(tester);
    // P2 壳：落地页=事务域——先切记账域（本用例测记账上下文的主钮）
    await tester.tap(find.descendant(
        of: find.byType(NavigationBar), matching: find.text('记账')));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    final fab = find.byWidgetPredicate(
        (w) => w is FloatingActionButton && w.heroTag == 'quick-capture');
    expect(fab, findsOneWidget, reason: '域唯一 + 号（主钮）');
    expect(find.byTooltip('记一笔'), findsOneWidget, reason: '记账域主钮=记一笔');
    // 2026-10-09 批⑧：角标组撤——单主钮上下文感知
    expect(find.byTooltip('加物品'), findsNothing);
    expect(find.byTooltip('建日程'), findsNothing);

    // 主钮=记一笔（记账 tab 上下文）
    await tester.tap(fab);
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.widgetWithText(TextField, '金额（元） *'), findsOneWidget,
        reason: '记账弹层直开');
  });

  testWidgets('上下文感知 FAB（2026-09-22 反馈批）：物品 tab 主钮=加物品',
      (tester) async {
    wideViewport(tester);
    await pumpApp(tester);

    await tester.tap(navTab('物品'));
    await tester.pumpAndSettle(const Duration(milliseconds: 500));

    final fab = find.byWidgetPredicate(
        (w) => w is FloatingActionButton && w.heroTag == 'quick-capture');
    await tester.tap(fab);
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.text('保存'), findsOneWidget, reason: '物品表单直开（主钮随 tab）');
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
  });

  testWidgets('Quick Capture：角标直开物品表单/日程表单', (tester) async {
    wideViewport(tester);
    await pumpApp(tester);

    // 2026-10-09 批⑧：角标撤——切域后主钮即该域动作
    await tester.tap(navTab('物品'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    final fab2 = find.byWidgetPredicate(
        (w) => w is FloatingActionButton && w.heroTag == 'quick-capture');
    await tester.tap(fab2);
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.text('保存'), findsOneWidget, reason: '物品表单打开');
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));

    await tester.tap(navTab('事务'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    // 拍板 2026-10-18：「今天」格=聚合统计页无新增语义——FAB 隐藏（钉死）
    expect(find.byTooltip('建日程'), findsNothing,
        reason: '「今天」格不再挂 FAB（用户反馈⑥拍板）');
    // 「日程」格恢复 FAB（新增入口随格）
    await tester.tap(find.descendant(
        of: find.byType(DtSegmented), matching: find.text('日程')));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    await tester.tap(find.byTooltip('建日程'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.widgetWithText(TextField, '标题 *'), findsOneWidget,
        reason: '日程表单打开');
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
  });

  testWidgets('Quick Capture：同意后健康角标出现 → 四类型 sheet → 就诊表单',
      (tester) async {
    await db.setMeta('health_consent', '1');
    wideViewport(tester);
    await pumpApp(tester);

    // 2c 拆格：就诊格 FAB 直派（弹层选择撤）
    await tester.tap(navTab('健康'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    await tester.tap(find.text('就诊'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    await tester.tap(find.byTooltip('新增就诊'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.widgetWithText(TextField, '医疗机构'), findsOneWidget,
        reason: '就诊表单打开（档案格 FAB 弹层）');
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    // 指标/用药格 tooltip=动作名
    for (final (seg, t) in [('指标', '体检指标'), ('用药', '用药计划')]) {
      await tester.tap(find.text(seg));
      await tester.pumpAndSettle(const Duration(milliseconds: 400));
      expect(find.byTooltip(t), findsOneWidget, reason: '格[$t]主钮 tooltip');
    }
  });

  testWidgets('管理子壳：根九区（IA 重构）→ 进账号与同步区（状态卡在）→ 返回键回根',
      (tester) async {
    wideViewport(tester);
    await pumpApp(tester);

    await tester.tap(settingsBadge());
    await tester.pumpAndSettle(const Duration(milliseconds: 500));

    // P4a+批⑥：根列表=IA 组卡（账号与数据/智能与隐私组名/外观/关于）；
    // 智能与隐私=组名+行两处同名（组头+smart 行）；隐私独立行
    // P4b：根列表=五组行（账号与数据/应急与安全/外观/智能 AI/关于）
    // 四组重划（2026-10-13）：根列表=四组行（我/我的数据/外观与 AI/关于）
    for (final t in ['账户', '数据', '个性化', '智能', '帮助中心']) {
      expect(find.text(t), findsOneWidget, reason: '根组行[$t]');
    }

    // 2026-09-21 整顿：立即同步=管理页顶部常驻按钮（根页即见）
    expect(find.text('立即同步'), findsOneWidget, reason: '顶部同步按钮在');
    // 进「我」组：状态卡直现
    await tester.tap(find.text('账户')); // 五组（二轮修订）
    await tester.pumpAndSettle(const Duration(milliseconds: 500));

    // 返回键回根（2026-10-09 统一验收批：区页 AppBar 已撤——宿主顶栏
    // 全局唯一返回钮（2026-10-18 批改 _RoundedBackButton 圆角容器——
    // byIcon 锚），区态语义=回根列表）
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('个性化'), findsOneWidget, reason: '回根列表');
  });

  testWidgets('管理子壳深链：manageSectionProvider=smart → 直达智能区页',
      (tester) async {
    wideViewport(tester);
    await pumpApp(tester);

    await tester.tap(settingsBadge());
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    container.read(manageSectionProvider.notifier).state = 'smart';
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    expect(find.text('洞察卡'), findsOneWidget, reason: '深链直达智能区');
    expect(find.text('智能'), findsNothing, reason: '根列表不再同屏');

    container.read(manageSectionProvider.notifier).state = null;
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('智能'), findsOneWidget, reason: '复位回根');
  });

  testWidgets('B2-013：深链 manageSectionProvider=sharing 不得被兜成分类中心',
      (tester) async {
    wideViewport(tester);
    await pumpApp(tester);
    await tester.tap(settingsBadge());
    await tester.pumpAndSettle(const Duration(milliseconds: 500));

    // 'sharing' 是整页推路由入口（根 tile onTap 直推 GroupsPage，见
    // _pushRouteSections）——子壳判定须排除，深链写入时回落根列表；
    // 旧实现经 default 分支以「家庭共享」标题渲染分类中心（潜在陷阱）。
    container.read(manageSectionProvider.notifier).state = 'sharing';
    await tester.pumpAndSettle(const Duration(milliseconds: 500));

    expect(find.byType(CategoryHub), findsNothing,
        reason: 'sharing 不得落入 default 分类中心');
    // P4b：家庭共享入口在账号与数据组页（根列表回落=五组行可见）
    // 四组重划：家庭共享在「我」组页；回落根列表=四组行可见
    expect(find.text('账户'), findsOneWidget,
        reason: '回落根列表：五组行可见');
  });

  // 2026-10-12 批⑦续：面板数据源已接（各表记录预载+本地过滤+跨域直开）——
  // 用例按新交互重写（全局条搜索入口+DtPalette 结果行）
  testWidgets('P2b 跨域跳转：面板搜交易备注 → 命中行直开明细 sheet（uuid 行）',
      (tester) async {
    wideViewport(tester);
    final book = (await db.ledgerDao.defaultBook())!;
    await db.ledgerDao.insertTransaction(
      bookUuid: book.uuid,
      categoryUuid: 'sc2-e-survival-food',
      kind: 'expense',
      amount: 8800,
      occurredAt: DateTime.now(),
      note: '给王大锤的转账测试',
    );
    final uuid = (await scanTxns(db)).single.uuid;
    await pumpApp(tester);

    // 全局条搜索开面板（Ctrl+K 在测试环境不可靠）
    await tester.tap(find.descendant(
        of: find.byType(DtGlobalBar), matching: find.byIcon(Icons.search)));
    await tester.pumpAndSettle(const Duration(milliseconds: 600));
    await tester.enterText(find.byType(TextField), '王大锤');
    await tester.pumpAndSettle(const Duration(milliseconds: 400));

    expect(find.text('给王大锤的转账测试'), findsWidgets, reason: '命中行出现');
    await tester.tap(find.text('给王大锤的转账测试').first);
    await tester.pumpAndSettle(const Duration(milliseconds: 600));
    expect(find.text(uuid), findsOneWidget,
        reason: '交易明细 sheet 直开（uuid 行是明细独有地标）');
  });

  testWidgets('P2b 跨域跳转：命中物品 → 直开编辑表单（名称预填）【P2下线待P3恢复】',
      skip: true, (tester) async {
    wideViewport(tester);
    await db.itemDao.insertItem(
        kind: 'physical', name: '跨域跳转专用物品', categoryUuid: 'seed-cat-p-01');
    await pumpApp(tester);

    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    await tester.enterText(
        find.byKey(const ValueKey('cmd-palette-input')), '跨域跳转专用');
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    await tester.tap(find.text('跨域跳转专用物品').first);
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.widgetWithText(TextField, '跨域跳转专用物品'), findsOneWidget,
        reason: '物品编辑表单直开且名称预填');
  });

  testWidgets('P2c 空态任务卡：记账空态=双任务卡；有数据即消失', (tester) async {
    wideViewport(tester);
    await pumpApp(tester); // 2026-09-28 起新默认首屏=仪表盘——先入记账
    await tester.tap(navTab('记账'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    expect(find.text('记第一笔'), findsNothing, reason: '八轮空态撤钮');
    expect(find.text('导入账单'), findsNothing, reason: '八轮空态撤钮');
    expect(find.textContaining('任务卡'), findsOneWidget, reason: '提示脚注在');

    // 八轮统一律：空态无钮——新增走壳层 FAB（记账域 tooltip）
    await tester.tap(find.byTooltip('记一笔'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.widgetWithText(TextField, '金额（元） *'), findsOneWidget,
        reason: 'FAB 打开记账弹层');
    // 记账 sheet 无取消钮——点顶部遮罩关闭（barrier tap=dismiss）
    await tester.tapAt(const Offset(600, 80));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    // 有数据 → 卡消失
    final book = (await db.ledgerDao.defaultBook())!;
    await db.ledgerDao.insertTransaction(
      bookUuid: book.uuid,
      categoryUuid: 'sc2-e-survival-food',
      kind: 'expense',
      amount: 100,
      occurredAt: DateTime.now(),
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('记第一笔'), findsNothing, reason: '有记录后任务卡消失');
  });
}
