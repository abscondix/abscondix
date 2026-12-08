import 'dart:ui' show Locale;

import 'package:drift/native.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    show AndroidScheduleMode;
import 'package:flutter_test/flutter_test.dart';
import 'package:abscondix/core/notify/schedule_notify.dart';
import 'package:abscondix/core/time.dart' show todayYmd, ymdPlusDays;
import 'package:abscondix/features/schedule/schedule_page.dart'
    show notifyErrorText;
import 'package:abscondix/l10n/app_localizations.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/schedule_dao.dart';
import 'package:abscondix/data/sync_dao.dart' show RowStoreTables;

/// 日程 DAO（v1.2 P3）：CRUD/校验/完成语义（重复推进）/分组依据。
void main() {
  late AppDb db;

  setUp(() {
    db = AppDb.test(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('CRUD：新增/改/软删（records 单表 schedules 路由）', () async {
    final dao = db.scheduleDao;
    final uuid = await dao.insertEntry(
        title: '体检', date: '2026-09-10', time: '09:30', kind: 'event');
    final e = (await dao.watchEntries().first).single;
    expect(e.title, '体检');
    expect(e.time, '09:30');

    await dao.updateEntry(uuid, title: '年度体检');
    expect((await dao.watchEntries().first).single.title, '年度体检');

    await dao.softDeleteEntry(uuid);
    expect(await dao.watchEntries().first, isEmpty);
  });

  test('校验：空标题/坏日期/坏时间/未知类型/未知重复抛错', () async {
    final dao = db.scheduleDao;
    expect(() => dao.insertEntry(title: ' ', date: '2026-09-10'), throwsArgumentError);
    expect(() => dao.insertEntry(title: 't', date: '2026/09/10'), throwsArgumentError);
    expect(() => dao.insertEntry(title: 't', date: '2026-09-10', time: '9:30'), throwsArgumentError);
    expect(() => dao.insertEntry(title: 't', date: '2026-09-10', kind: 'x'), throwsArgumentError);
    expect(() => dao.insertEntry(title: 't', date: '2026-09-10', repeat: 'x'), throwsArgumentError);
    // CR-B7-018：形状对但取值非法（历法外/时刻越界）不得入库
    expect(() => dao.insertEntry(title: 't', date: '2026-13-45'), throwsArgumentError);
    expect(() => dao.insertEntry(title: 't', date: '2026-02-30'), throwsArgumentError);
    expect(() => dao.insertEntry(title: 't', date: '2026-09-10', time: '25:00'), throwsArgumentError);
    expect(() => dao.insertEntry(title: 't', date: '2026-09-10', time: '09:99'), throwsArgumentError);
  });

  test('CR-B7-011：更新日程不把 group_id 写回 payload（列归属保留）', () async {
    final dao = db.scheduleDao;
    final uuid = await dao.insertEntry(title: '组日程', date: '2026-09-10');
    await db.rs.setGroup(
        'schedules', uuid, 'g-1', '2026-09-10T00:00:00.000000Z');
    await dao.updateEntry(uuid, title: '改名');
    final row = await db
        .customSelect(
            "SELECT payload FROM records WHERE \"table\"='schedules' AND uuid='$uuid'")
        .getSingle();
    expect((row.data['payload'] as String).contains('group_id'), isFalse,
        reason: 'payload 不带列（toWire 契约）');
    expect((await db.rs.byUuid('schedules', uuid))?['group_id'], 'g-1',
        reason: '列归属保留');
  });

  test('完成语义：一次性=done 落时间戳；重复=日期推进且 done 不落', () async {
    final dao = db.scheduleDao;
    final once = await dao.insertEntry(title: '买票', date: '2026-09-10');
    await dao.toggleDone(once);
    var e = (await dao.watchEntries().first).firstWhere((x) => x.uuid == once);
    expect(e.isDone, isTrue, reason: '一次性日程完成=done');
    await dao.toggleDone(once); // 再点=取消
    e = (await dao.watchEntries().first).firstWhere((x) => x.uuid == once);
    expect(e.isDone, isFalse);

    // 重复=推进且不落 done；日期一律落到**未来**（CR-B7-003 项目决策：
    // 逾期多次完成一次即追上下一次，不再停在过去导致提醒失效）
    final today = todayYmd();
    final weekly = await dao.insertEntry(
        title: '周会', date: ymdPlusDays(today, -21), repeat: 'weekly');
    await dao.toggleDone(weekly);
    final w = (await dao.watchEntries().first).firstWhere((x) => x.uuid == weekly);
    expect(w.isDone, isFalse, reason: '重复日程完成=推进下次，不落 done');
    expect(w.date.compareTo(today), greaterThan(0), reason: '必须落在未来');
    expect(w.date, ymdPlusDays(today, 7),
        reason: '逾期 21 天（周重复）→ 追到下一个未来发生日 = 今天+7');

    // 未来日程（今天+3，weekly）：完成仅推进一期（+7）
    final future = await dao.insertEntry(
        title: '未来周会', date: ymdPlusDays(today, 3), repeat: 'weekly');
    await dao.toggleDone(future);
    final f = (await dao.watchEntries().first).firstWhere((x) => x.uuid == future);
    expect(f.date, ymdPlusDays(today, 10));
  });

  test('重复推进：daily/weekly/monthly(月末收口)/yearly(闰年)', () {
    expect(ScheduleDao.nextOccurrence('2026-09-07', 'daily'), '2026-09-08');
    expect(ScheduleDao.nextOccurrence('2026-09-07', 'weekly'), '2026-09-14');
    expect(ScheduleDao.nextOccurrence('2026-01-31', 'monthly'), '2026-02-28',
        reason: '1月31日 → 2月28日（2026 非闰）');
    expect(ScheduleDao.nextOccurrence('2024-02-29', 'yearly'), '2025-02-28',
        reason: '闰日 → 平年 2 月 28');
    expect(ScheduleDao.nextOccurrence('2026-12-31', 'monthly'), '2027-01-31');
  });

  test('dueToday：今日+逾期未完成（提醒条数据源）', () async {
    final dao = db.scheduleDao;
    await dao.insertEntry(title: '逾期', date: '2026-09-01');
    await dao.insertEntry(title: '今日', date: '2026-09-07');
    await dao.insertEntry(title: '未来', date: '2026-09-20');
    await dao.insertEntry(title: '今日已完成', date: '2026-09-07');
    final all = await dao.watchEntries().first;
    await dao.toggleDone(all.firstWhere((e) => e.title == '今日已完成').uuid);
    final due = await dao.dueToday('2026-09-07');
    expect(due.map((e) => e.title).toSet(), {'逾期', '今日'});
  });

  test('通知触发时刻推导：date+time-remind；全天=09:00；已过去=null 不调度', () {
    final now = DateTime.now();
    String p2(int v) => v.toString().padLeft(2, '0');
    String ymd(DateTime d) =>
        '${d.year.toString().padLeft(4, '0')}-${p2(d.month)}-${p2(d.day)}';
    // 明天 09:30 的日程提前 15 分 → 明天 09:15
    final tomorrow = now.add(const Duration(days: 1));
    final t1 = triggerAt(date: ymd(tomorrow), time: '09:30', remindMinutes: 15);
    expect(t1, isNotNull);
    expect(t1!.hour, 9);
    expect(t1.minute, 15);
    // 全天（无 time）→ 09:00
    final t2 = triggerAt(date: ymd(tomorrow), time: null, remindMinutes: 0);
    expect(t2!.hour, 9);
    // 昨天已过去 → null
    final yesterday = now.subtract(const Duration(days: 1));
    expect(triggerAt(date: ymd(yesterday), time: '10:00', remindMinutes: 0), isNull);
    // 提前量把时刻拉到过去 → null
    expect(
        triggerAt(date: ymd(now), time: '00:01', remindMinutes: 1440), isNull);
  });

  test('notifyIdOf：uuid 稳定映射（同 uuid 同 id；不同 uuid 不同 id）', () {
    const u = 'abc-123';
    expect(notifyIdOf(u), notifyIdOf(u));
    expect(notifyIdOf(u), isNot(notifyIdOf('abc-124')));
  });

  test('CR-B7-005 调度模式：精确权限可用→alarmClock；不可用→inexact 降级（提醒不丢）', () {
    expect(scheduleModeFor(true), AndroidScheduleMode.alarmClock);
    expect(scheduleModeFor(false), AndroidScheduleMode.inexactAllowWhileIdle);
  });

  test('CR-B7-002 清空语义：note/time 传 null 即清空（不再被 null-aware 吞掉）', () async {
    final dao = db.scheduleDao;
    final uuid = await dao.insertEntry(
        title: '复诊', date: '2026-09-10', time: '09:30', note: '带报告');
    await dao.updateEntry(uuid, time: null, note: null);
    final e = (await dao.watchEntries().first).single;
    expect(e.time, isNull, reason: '时间清空=全天');
    expect(e.note, isNull, reason: '备注清空');
    expect(e.title, '复诊', reason: '未传字段保留');
  });

  test('CR-B7-007 重排错误→l10n 文案（内部异常串不外漏）', () async {
    final zh = await AppLocalizations.delegate.load(const Locale('zh'));
    expect(notifyErrorText(zh, null), isNull);
    expect(notifyErrorText(zh, 'TOO_CLOSE:15'), contains('15'));
    expect(notifyErrorText(zh, 'NOTIFY_FAIL'), zh.schNotifyFail);
    expect(notifyErrorText(zh, 'NOTIFY_FAIL:PlatformException(foo)'),
        zh.schNotifyFail,
        reason: '异常细节不得直出用户');
  });

  test('同步路由（2026-09-08 多端同步落地）：schedules 走 v4 密文管道，v3 明文管道永不携带', () async {
    await db.scheduleDao.insertEntry(title: 't', date: '2026-09-07');
    final plain = await db.syncDao.plainRowsByTable(null);
    expect(plain.keys, isNot(contains('schedules')), reason: 'v3 明文管道只含 legacy 七表');
    expect(RowStoreTables.e2eeOnly, contains('schedules'),
        reason: 'v4 门控集包含日程（E2EE 启用后密文同步）');
    // 未解锁 DEK 时密文管道防御性跳过明文行（不允许明文上行）
    final cipherRows = await db.syncDao.dirtyCipherRows(null);
    expect(cipherRows.where((r) => r['table'] == 'schedules'), isEmpty);
  });
}
