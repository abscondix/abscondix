/// 重启后提醒一次性告知（2026-10-06 B7-015 真机复查沉淀）：
/// ①helper 本体——首次出示一次并落旗、二次静默；
/// ②保存接线——带提醒的日程保存成功（err==null 且 remind>0）后出示，
/// 且仅首次（meta 旗幂等）。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/notify/schedule_notify.dart';
import 'package:abscondix/core/time.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/schedule_dao.dart';
import 'package:abscondix/features/schedule/schedule_page.dart';
import 'package:abscondix/features/sync/meta_keys.dart' show kMetaRebootHintShown;

import 'helpers.dart';

/// 假通知服务：保存链 err==null 门需要（真插件在测试环境抛
/// MissingPluginException → NOTIFY_FAIL 会把提示门堵死）。
class _FakeNotify implements NotifyService {
  @override
  Future<void> initialize() async {}
  @override
  Future<bool> requestPermission() async => true;
  @override
  Future<void> schedule(
      int id, String title, String body, DateTime localWhen,
      {String? bellHint}) async {}
  @override
  Future<void> cancel(int id) async {}
  @override
  Future<void> showNow(int id, String title, String body) async {}
}

void main() {
  late AppDb db;
  late ProviderContainer container;

  setUp(() async {
    (db, container) = await bootTestEnv(extraOverrides: [
      notifyProvider.overrideWith((ref) => _FakeNotify()),
    ]);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Widget host({ScheduleEntry? existing}) =>
      scheduleFormHost(container, existing: existing);

  testWidgets('helper：首次出示并落旗 → 关掉 → 二次调用静默', (tester) async {
    await tester.pumpWidget(testApp(Scaffold(
      body: Builder(
        builder: (ctx) => Center(
          child: TextButton(
            onPressed: () => maybeShowRebootHint(ctx, db),
            child: const Text('go'),
          ),
        ),
      ),
    )));

    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.text('关于重启后提醒的说明'), findsOneWidget);
    // 语气中立性锚：不出现任何强制/威胁措辞（正文含「由你决定」）
    expect(find.textContaining('由你决定'), findsOneWidget);
    // 落旗在出示时（非关闭时）
    expect(await db.getMeta(kMetaRebootHintShown), '1');

    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();
    expect(find.text('关于重启后提醒的说明'), findsNothing);

    // 二次调用：旗已立 → 直接 no-op 不再出示
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.text('关于重启后提醒的说明'), findsNothing);
  });

  testWidgets('保存接线：带提醒的日程保存成功 → 出示一次；再存不再出示',
      (tester) async {
    // 明天 23:00 + 提前 30 分钟（编辑弹层预填，免 dropdown 编舞；
    // 未来时刻保证 rescheduleNotify 走 schedule 成功路径 err==null）
    final tomorrow = localYmd(DateTime.now().add(const Duration(days: 1)));
    final uuid = await db.scheduleDao
        .insertEntry(title: '吃药', date: tomorrow, time: '23:00', remindMinutes: 30);
    final e = await db.scheduleDao.entryByUuid(uuid);

    await tester.pumpWidget(host(existing: e));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    // 表单已关，一次性告知在根层弹出（唯一弹层）
    expect(find.text('关于重启后提醒的说明'), findsOneWidget);
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();
    expect(find.text('关于重启后提醒的说明'), findsNothing);
    expect(await db.getMeta(kMetaRebootHintShown), '1');

    // 第二次保存（同条目编辑）：旗已立 → 不再出示
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    expect(find.text('关于重启后提醒的说明'), findsNothing);
  });
}
