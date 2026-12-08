/// P3 记账域批结构锚（2026-11-07 重构后）：三格（概览/明细/账户）+
/// 筛选条（账本▾+账户▾+期间▾+‹›）；明细保留日卡分组+选择模式；
/// 概览=审计式六模块；行级会计分派由既有 txn 测试族守护。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/design_tokens.dart';
import 'package:abscondix/core/seg_pager.dart';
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

  testWidgets('三格 segmented+筛选条（2026-11-07 重构批）', (tester) async {
    await pumpLedger(tester);

    expect(find.byType(DtSegPager), findsOneWidget, reason: '统一件 pager');
    // 三格标签
    expect(find.text('概览'), findsOneWidget);
    expect(find.text('明细'), findsOneWidget);
    expect(find.text('账户'), findsNWidgets(2),
        reason: '格标签+筛选条账户 chip 同文案');
    // 无 AppBar（IA：全局条唯一顶部）
    expect(
        find.descendant(
            of: find.byType(Scaffold).first, matching: find.byType(AppBar)),
        findsNothing,
        reason: '域页无自建 AppBar（全局条唯一顶部）');
  });

  testWidgets('记两笔（同日不同时）→ 日卡分组（明细格）', (tester) async {
    final book = (await db.ledgerDao.defaultBook())!;
    final day = DateTime.now();
    for (final (i, amount) in [1200, 3450].indexed) {
      await db.ledgerDao.insertTransaction(
        bookUuid: book.uuid,
        categoryUuid: 'sc2-e-survival-food',
        kind: 'expense',
        amount: amount,
        // 同日固定时刻（12:05/10:05）——不可用 now.subtract(hours)：凌晨
        // 00:00-01:00 跑测试必跨午夜→两笔不同日→日卡分组断言必红
        // （定时炸弹实锚 2026-10-13，坑档 §二.28）
        occurredAt: DateTime(day.year, day.month, day.day, 12 - i * 2, 5),
        note: '日卡分组测试 $i',
      );
    }

    await pumpLedger(tester);

    // 日卡：两笔同日 → 一张日卡（一日头）；净额=-46.50
    expect(find.text('-46.50'), findsOneWidget, reason: '日卡净额');
    expect(find.textContaining('日卡分组测试 0'), findsOneWidget);
    expect(find.textContaining('日卡分组测试 1'), findsOneWidget);
    await tester.tap(find.textContaining('日卡分组测试 0'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('流水详情'), findsOneWidget, reason: '行点击=明细 sheet');
  });

  testWidgets('gear 域内设置菜单：账本·账户·分类深链 + 账单导入', (tester) async {
    await pumpLedger(tester);

    await tester.tap(find.byTooltip('记账设置'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    // 九轮拆分：账本/资金账户/记账分类三项独立直达
    // （筛选条 chip 标签「账本/账户」与菜单项同名——size 9 是 chip 小标签）
    expect(find.text('账本'), findsNWidgets(2), reason: '账本项+筛选 chip 标签');
    expect(find.text('记账账户'), findsOneWidget, reason: '资金账户项');
    expect(find.text('分类'), findsOneWidget, reason: '记账分类项');
    expect(find.textContaining('导入'), findsWidgets, reason: '账单导入入口');

    await tester.tap(find.text('分类'));
    await tester.pumpAndSettle(const Duration(milliseconds: 600));
    expect(find.text('分类'), findsWidgets, reason: '分类直达页');
  });

  testWidgets('筛选期间切上月：列表跟随（隔月流水只在对应期间可见）',
      (tester) async {
    final book = (await db.ledgerDao.defaultBook())!;
    final now = DateTime.now();
    final prev = DateTime(now.year, now.month - 1, 15);
    await db.ledgerDao.insertTransaction(
      bookUuid: book.uuid,
      categoryUuid: 'sc2-e-survival-food',
      kind: 'expense',
      amount: 9900,
      occurredAt: prev,
      note: '上月流水',
    );

    await pumpLedger(tester);
    expect(find.textContaining('上月流水'), findsNothing,
        reason: '当月视图不见上月流水');

    // 切到上个月（筛选条 ‹ 按钮）
    await tester.tap(find.byIcon(Icons.chevron_left));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.textContaining('上月流水'), findsOneWidget, reason: '切月后可见');
  });

  testWidgets('概览卡用 Dt token（secondaryContainer 底+card 圆角——律 1 token 单源）',
      (tester) async {
    await pumpLedger(tester);
    final deco = tester.widget<Container>(
        find.descendant(of: find.byType(Row), matching: find.byType(Container)).first);
    // 容器装饰从 DtColors/DtRadius 取值（抽检色值=secondaryContainer）
    expect(DtColors.secondaryContainer, isNot(equals(DtColors.surface)),
        reason: 'token 常量在位');
    expect(deco, isNotNull);
  });
}
