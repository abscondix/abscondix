import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/forget/forget_card.dart';

import 'helpers.dart';

/// 健忘（五轮重设计：FAB 新增+弹层表单+条目列表——对齐清单形态）。
/// 渲染/新建表单落库/倒计时分档/了结。SnackBar 计时器按坑档 §二.29：
/// 断言后 pump(5s) 烧掉再收尾。
void main() {
  late AppDb db;

  setUp(() {
    db = AppDb.test(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> burnSnack(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
  }

  testWidgets('空态：空态文案（四轮律：无钮，新增走 FAB）', (tester) async {
    await pumpFormDialogHost(tester, db, const ForgetListView());
    expect(find.text('暂无速记——写一句，到期自动焚毁'), findsOneWidget);
    expect(find.byIcon(Icons.send_outlined), findsNothing, reason: '页内输入钮已撤');
  });

  testWidgets('新建弹层：内容+默认 TTL 落库 + SnackBar', (tester) async {
    await pumpFormDialogHost(tester, db, const ForgetListView(),
        fab: (ctx, ref) => showForgetFormDialog(ctx, ref));
    final before = DateTime.now().toUtc();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    await tester.enterText(find.byType(TextField).first, '还同事 50');
    await tester.tap(find.text('保存'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250)); // 全屏壳 SnackBar 迁移帧（2026-11-12 铺开批：单帧观察点会撞新旧两帧）
    expect(find.text('已记下，7 天后焚'), findsOneWidget);

    final rows = await db.forgetDao.listActive();
    expect(rows.length, 1);
    expect(rows.first.content, '还同事 50');
    final ttl = DateTime.parse(rows.first.expiresAt).difference(before).inDays;
    expect(ttl, 7, reason: '默认有效期=配置档 7 天');
    await burnSnack(tester);
    expect(find.text('还同事 50'), findsOneWidget, reason: '列表已显示');
  });

  testWidgets('倒计时分档：剩 N 天/明天焚/今天焚（临焚）', (tester) async {
    final now = DateTime.now().toUtc();
    await db.forgetDao.add(
        content: '三天条', expiresAt: now.add(const Duration(days: 3)));
    await db.forgetDao.add(
        content: '明天的', expiresAt: now.add(const Duration(hours: 25)));
    await db.forgetDao.add(
        content: '今天走', expiresAt: now.add(const Duration(hours: 10)));
    await pumpFormDialogHost(tester, db, const ForgetListView());
    expect(find.text('剩 3 天'), findsOneWidget);
    expect(find.text('明天焚'), findsOneWidget);
    expect(find.text('今天焚'), findsOneWidget);
  });

  testWidgets('了结：立即物理删 + SnackBar', (tester) async {
    await db.forgetDao.add(
        content: '要了结的',
        amount: 2000,
        direction: 'out',
        expiresAt: DateTime.now().toUtc().add(const Duration(days: 5)));
    await pumpFormDialogHost(tester, db, const ForgetListView());
    expect(find.text('要了结的'), findsOneWidget);
    expect(find.text('借出 20.00'), findsOneWidget, reason: '方向+金额副标题');

    await tester.tap(find.byIcon(Icons.local_fire_department_outlined));
    await tester.pump();
    expect(find.text('已焚毁'), findsOneWidget);
    expect(await db.forgetDao.listActive(), isEmpty, reason: '物理删即刻生效');
    await burnSnack(tester);
    expect(find.text('要了结的'), findsNothing);
  });
}
