/// 预算格（2026-11-07 预算格批）页面级测试：
/// 四格结构/FAB 表单/预期不落账（核心不变量）/缺口警示/详情转记账预填/
/// 到期分组。spec：docs/spec/spec-ledger-forecast.md。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/time.dart' show todayYmd, ymdPlusDays;
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/main.dart';

import 'helpers.dart';
import 'widget_test.dart' show navTab;

void main() {
  late AppDb db;
  late ProviderContainer container;

  setUp(() async {
    (db, container) = await bootTestEnv(items: false);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<void> pumpLedger(WidgetTester tester) async {
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container, child: const AbscondixApp()));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    await tester.tap(navTab('记账'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
  }

  Future<void> goBudget(WidgetTester tester) async {
    await tester.tap(find.text('预算'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
  }

  /// 竖向滚动直到目标构建可见（ListView 惰性：折叠线下未构建；不可用
  /// scrollUntilVisible——域内首个 Scrollable=PageView 横向滚轴，拖不动
  /// 竖列表——实锚见本批）。对拖 ListView 本体（helpers.scrollAndTap 同法）。
  Future<void> scrollUntilFound(WidgetTester tester, Finder f) async {
    var found = f.evaluate().isNotEmpty;
    for (var i = 0; i < 14 && !found; i++) {
      await tester.drag(find.byType(ListView).first, const Offset(0, -240));
      await tester.pumpAndSettle(const Duration(milliseconds: 200));
      found = f.evaluate().isNotEmpty;
    }
    expect(found, isTrue, reason: '滚动后目标应已构建可见');
  }

  testWidgets('四格结构 + 免责提示条 + 空态 + 账本筛选隐藏', (tester) async {
    await pumpLedger(tester);
    await goBudget(tester);

    // 免责提示条（健康域同款明示纪律）
    expect(find.textContaining('不会自动记入明细'), findsOneWidget);
    // 空态引导（统一律：无页内新增钮，指路 FAB）
    expect(find.textContaining('还没有预期收支'), findsOneWidget);
    // 预算格不挂账本：账本筛选 chip 隐藏（spec §3.1/决策⑤）
    expect(find.text('账本'), findsNothing);
    // 账户/期间筛选保留（「账户」=格标签+筛选 chip 双命中；期间 chip 顶标
    // =粒度名，默认「月」）
    expect(find.text('账户'), findsNWidgets(2));
    expect(find.text('月'), findsWidgets);
  });

  testWidgets('FAB 新增预期 → 落库且【不产生任何流水】（预期态隔离律）',
      (tester) async {
    final txnsBefore = (await scanTxns(db)).length;
    await pumpLedger(tester);
    await goBudget(tester);

    // + = 新增预期（格感知 FAB 分支）
    await tester.tap(find.byTooltip('加预期'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('新增预期'), findsOneWidget);

    // 金额必填 + 备注（备注=行标题——无分类时回退显示，便于唯一定位行）
    await tester.enterText(find.byType(TextField).at(0), '3500');
    await tester.enterText(find.byType(TextField).at(1), '测试预期');
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));

    // 列表在卡片区之下（折叠线下，ListView 惰性未构建）——滚到行可见
    await scrollUntilFound(tester, find.text('测试预期'));
    expect(find.text('测试预期'), findsOneWidget, reason: '预期行（备注=标题）');

    // **核心不变量：预期全链路（新增/显示）不写 transactions**
    final txnsAfter = (await scanTxns(db)).length;
    expect(txnsAfter, txnsBefore, reason: '预期态隔离律：永不落账');
  });

  testWidgets('缺口警示：刚性支出击穿余额 → 保守/中性情景可见警示条',
      (tester) async {
    await db.forecastDao.insertEntry(
      direction: 'expense',
      amount: 999999999, // ¥1000 万——任何种子余额必被击穿
      expectedDate: ymdPlusDays(todayYmd(), 3),
      certainty: 'committed',
      note: '巨额房贷',
    );
    await pumpLedger(tester);
    await goBudget(tester);

    expect(find.textContaining('缺口'), findsOneWidget, reason: '缺口警示条');
    // 本期预期卡三值可见
    expect(find.text('本期预期'), findsOneWidget);
    expect(find.text('预期净流'), findsOneWidget);
  });

  testWidgets('详情弹层 → 记一笔=预填记账表单（金额/方向带入，确认才落账）',
      (tester) async {
    final txnsBefore = (await scanTxns(db)).length;
    await db.forecastDao.insertEntry(
      direction: 'income',
      amount: 500000,
      expectedDate: ymdPlusDays(todayYmd(), 8),
      certainty: 'likely',
      note: '工资预期',
    );
    await pumpLedger(tester);
    await goBudget(tester);

    await scrollAndTap(tester, find.textContaining('工资预期'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('预期详情'), findsOneWidget);

    await tester.tap(find.text('记一笔'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    // 预填金额（分→元格式化，无千分位）出现在记账表单
    expect(find.widgetWithText(TextField, '5000.00'), findsOneWidget,
        reason: '转记账预填金额');

    // 不保存直接关——不落账（预填≠自动记账）
    //（2026-11-12 全屏铺开：预填=dirty，退出先过「放弃修改」守卫——
    //  这正是预期态隔离的产品语义；closeTop 的 back 会停在守卫弹窗）
    await tester.tap(find.text('取消').last);
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    await tester.tap(find.text('放弃修改'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    // 详情弹层（居中壳）仍开——barrier 点关
    await closeTop(tester, tester.view.physicalSize.width /
        tester.view.devicePixelRatio);
    final txnsAfter = (await scanTxns(db)).length;
    expect(txnsAfter, txnsBefore, reason: '未确认保存=零流水');
  });

  testWidgets('已过期单次 → 「已过期」分组 + 可批量清理', (tester) async {
    final u1 = await db.forecastDao.insertEntry(
      direction: 'expense',
      amount: 1200,
      expectedDate: ymdPlusDays(todayYmd(), -1), // 相对 now 生成（禁绝对日期）
      note: '过期房租',
    );
    await pumpLedger(tester);
    await goBudget(tester);

    await scrollUntilFound(tester, find.text('已过期'));
    expect(find.text('已过期'), findsOneWidget);
    // 行在组头之下（ListView 惰性）——滚到行本身
    await scrollUntilFound(tester, find.textContaining('过期房租'));
    expect(find.textContaining('过期房租'), findsOneWidget);

    // 清理=软删（回收站可恢复）
    await scrollAndTap(tester, find.text('清理已过期'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.textContaining('已清理 1 条'), findsOneWidget);
    final row = await db.rs.byUuid('forecast_entries', u1);
    expect(row?['deleted'], isTrue);
  });
}
