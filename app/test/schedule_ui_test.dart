/// 日程弹层 widget 测试（审查 B7-020 补强，2026-10-05）：
/// 新增渲染/内联校验（不落库）/保存落库；编辑清空时间（CR-B7-002 UI 路径）。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/time.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/schedule_dao.dart';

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

  Widget host({ScheduleEntry? existing}) =>
      scheduleFormHost(container, existing: existing);

  testWidgets('新增：空标题内联报错（不落库）→ 填标题保存落库', (tester) async {
    await tester.pumpWidget(host());
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.text('新增'), findsOneWidget);
    expect(find.text('备注（可空）'), findsOneWidget);

    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    expect(find.text('标题不能为空'), findsOneWidget, reason: '弹层内联校验（不只靠 DAO 抛错）');
    expect(await db.scheduleDao.watchEntries().first, isEmpty);

    await tester.enterText(find.byType(TextField).first, '买牛奶');
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 5)); // 烧 SnackBar 定时器
    await tester.pumpAndSettle(); // 清收尾零时长 timer（测试卫生）
    // 非流读取（drift watch 取消订阅会留 0 时长清理 timer，与 widget 测试
    // 的 pending-timer 校验冲突——实锚）
    final rows = await db.rs.scan('schedules');
    expect(rows.single['title'], '买牛奶');
  });

  testWidgets('编辑清空时间（CR-B7-002 UI 路径）：清空按钮 → 保存后 time 为 null',
      (tester) async {
    final uuid = await db.scheduleDao
        .insertEntry(title: '开周会', date: todayYmd(), time: '08:00');
    final e = await db.scheduleDao.entryByUuid(uuid);

    await tester.pumpWidget(host(existing: e));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.text('08:00'), findsOneWidget);

    await tester.tap(find.byTooltip('全天'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 5)); // 烧 SnackBar 定时器
    await tester.pumpAndSettle(); // 清收尾零时长 timer（测试卫生）

    final saved = await db.scheduleDao.entryByUuid(uuid);
    expect(saved!.time, isNull, reason: 'UI 清空 → 落库 null（B7-002 回归）');
  });
}
