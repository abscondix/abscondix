/// 悬浮钮滚动自动隐藏（2026-09-20 遮挡批）：下滚滑出 / 上滚回弹 / 切 tab 复位。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/main.dart';
import 'helpers.dart';

void main() {
  late AppDb db;
  late ProviderContainer container;

  setUp(() async {
    (db, container) = await bootTestEnv();
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  testWidgets('记账页下滚 → 悬浮钮滑出；上滚 → 回弹；切 tab → 复位', (tester) async {
    // 造 40 笔流水（可滚动）
    final book = (await db.ledgerDao.defaultBook())!;
    for (var i = 0; i < 40; i++) {
      await db.ledgerDao.insertTransaction(
        bookUuid: book.uuid,
        categoryUuid: 'sc2-e-survival-food',
        kind: 'expense',
        amount: 100 + i,
        occurredAt: DateTime.now().subtract(Duration(minutes: i)),
        note: '自动隐藏测试 $i',
      );
    }
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const AbscondixApp()));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    // 落地页=事务域（P2 壳）——本用例测记账页，先切记账域
    await tester.tap(find.descendant(
        of: find.byType(NavigationBar), matching: find.text('记账')));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));

    Finder slideOf(Finder fab) => find.ancestor(
        of: fab, matching: find.byType(AnimatedSlide));
    final capture = find.byWidgetPredicate(
        (w) => w is FloatingActionButton && w.heroTag == 'quick-capture');
    // P2 壳切换批：全局搜索从左下浮钮收进全局条（旧 heroTag
    // 'global-search' 下线）——本用例只跟踪 quick-capture
    await tester.pumpAndSettle();
    expect(tester.widget<AnimatedSlide>(slideOf(capture)).offset, Offset.zero,
        reason: '初始悬浮钮可见');

    // 下滚（手指上拖）→ 滑出
    await tester.drag(find.byType(ListView).first, const Offset(0, -500));
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    expect(tester.widget<AnimatedSlide>(slideOf(capture)).offset.dy, greaterThan(0),
        reason: '下滚后悬浮钮滑出');

    // 上滚 → 回弹
    await tester.drag(find.byType(ListView).first, const Offset(0, 500));
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    expect(tester.widget<AnimatedSlide>(slideOf(capture)).offset, Offset.zero,
        reason: '上滚后悬浮钮回弹');

    // 再下滚隐藏 → 切域复位（P2：切物品域）
    await tester.drag(find.byType(ListView).first, const Offset(0, -500));
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    expect(tester.widget<AnimatedSlide>(slideOf(capture)).offset.dy, greaterThan(0));
    final nav = find.descendant(
        of: find.byType(NavigationBar), matching: find.textContaining('物品'));
    await tester.tap(nav.first);
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    expect(tester.widget<AnimatedSlide>(slideOf(capture)).offset, Offset.zero,
        reason: '切域后悬浮钮复位');
  });
}
