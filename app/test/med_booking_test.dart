import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:abscondix/core/notify/schedule_notify.dart' show NotifyService;
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/health/med_booking.dart';

/// 用药提醒预订（v1.2 P3 切片3）：id 稳定性 / 窗口推导 / 触发阈值 +
/// CR-B4-001/002 修复回归（id 含时刻；重排覆盖历史全量撤销）。
void main() {
  test('medNotifyIdOf：uuid+日+时刻 稳定映射（CR-B4-001：时刻入键）', () {
    expect(medNotifyIdOf('u1', '2026-09-08', '08:00'),
        medNotifyIdOf('u1', '2026-09-08', '08:00'));
    expect(
        medNotifyIdOf('u1', '2026-09-08', '08:00'),
        isNot(medNotifyIdOf('u1', '2026-09-08', '20:00')),
        reason: '同药同日不同时刻必须不同 id（旧实现折叠成同一 id，只响最后一个）');
    expect(medNotifyIdOf('u1', '2026-09-08', '08:00'),
        isNot(medNotifyIdOf('u1', '2026-09-09', '08:00')));
    expect(medNotifyIdOf('u1', '2026-09-08', '08:00'),
        isNot(medNotifyIdOf('u2', '2026-09-08', '08:00')));
  });

  test('medWindowDays：today 起含当天共 7 天', () {
    final days = medWindowDays('2026-09-08');
    expect(days, hasLength(7));
    expect(days.first, '2026-09-08');
    expect(days.last, '2026-09-14');
    // 跨月窗口
    final crossMonth = medWindowDays('2026-09-28');
    expect(crossMonth.last, '2026-10-04');
    // CR-B4-016：历法字段推进（跨月/跨年连续，无跳日/重日）
    expect(medWindowDays('2026-12-29').last, '2027-01-04');
    final feb = medWindowDays('2026-02-25');
    expect(feb, ['2026-02-25', '2026-02-26', '2026-02-27', '2026-02-28',
        '2026-03-01', '2026-03-02', '2026-03-03']);
  });

  test('medTriggerAt：畸形日期/时刻返回 null 跳过（审查 CR-B4-006）', () {
    final now = DateTime(2026, 9, 8, 7, 0);
    expect(medTriggerAt('2026-02-30', '08:00', now), isNull);
    expect(medTriggerAt('2026-09-08', '25:99', now), isNull);
    expect(medTriggerAt('bad', '08:00', now), isNull);
  });

  test('medTriggerAt：未来时刻返回本地时刻；不足 30 秒/已过去=null', () {
    final now = DateTime(2026, 9, 8, 7, 59, 50);
    // 08:00 距 now 仅 10 秒 → null
    expect(medTriggerAt('2026-09-08', '08:00', now), isNull);
    // 08:01 距 now 70 秒 → 调度
    final t = medTriggerAt('2026-09-08', '08:01', now);
    expect(t, DateTime(2026, 9, 8, 8, 1));
    // 已过去 → null
    expect(medTriggerAt('2026-09-08', '07:00', now), isNull);
    // 窗口后几天照常
    expect(medTriggerAt('2026-09-10', '08:00', now), DateTime(2026, 9, 10, 8));
  });

  test('medNotifyIdsToCancel：软删行也在撤销清单（CR-B4-002）', () {
    final days = ['2026-09-08', '2026-09-09'];
    final ids = medNotifyIdsToCancel([
      {'uuid': 'u1', 'times': '08:00,20:00'}, // wire 形态：逗号串
      {'uuid': 'u2', 'times': ['12:00'], 'deleted': true}, // List 兼容形态
      {'uuid': 'u3', 'times': 42}, // 畸形行跳过
    ], days);
    expect(ids, hasLength(6), reason: 'u1×2日×2时刻 + u2×2日×1时刻；坏行跳过');
    expect(ids, contains(medNotifyIdOf('u1', '2026-09-09', '20:00')));
    expect(ids, contains(medNotifyIdOf('u2', '2026-09-08', '12:00')));
  });

  group('rebookMedications（CR-B4-001/002 端到端）', () {
    late AppDb db;
    late _FakeNotify notify;
    late String today;

    setUp(() async {
      db = AppDb.test(NativeDatabase.memory());
      notify = _FakeNotify();
      final n = DateTime.now();
      String p2(int v) => v.toString().padLeft(2, '0');
      today = '${n.year}-${p2(n.month)}-${p2(n.day)}';
    });
    tearDown(() async => db.close());

    test('多时刻都预订（CR-B4-001）；关提醒/软删后旧 id 全撤销（CR-B4-002）', () async {
      final a = await db.healthDao.insertMedication(
          name: 'A', times: ['08:00', '20:00'], startDate: today, remind: true);
      final b = await db.healthDao.insertMedication(
          name: 'B', times: ['12:00'], startDate: today, remind: true);
      await rebookMedications(db, notify);
      final days = medWindowDays(today);
      final last = days.last; // 窗口末日必为未来——调度确定性锚
      expect(notify.scheduled, contains(medNotifyIdOf(a, last, '08:00')));
      expect(notify.scheduled, contains(medNotifyIdOf(a, last, '20:00')),
          reason: '同药同日两时刻都要在（CR-B4-001）');

      // 关 B 提醒 → 重排：B 的窗口内全部旧 id 必须被撤销、且不再预订
      await db.healthDao.updateMedication(b, remind: false);
      notify.cancels.clear();
      notify.scheduled.clear();
      await rebookMedications(db, notify);
      final bIds = [for (final d in days) medNotifyIdOf(b, d, '12:00')];
      expect(notify.cancels.toSet().containsAll(bIds), isTrue,
          reason: '关提醒后旧通知必须全撤（旧实现取消集=活动集 → 残留 7 天）');
      expect(notify.scheduled.toSet().intersection(bIds.toSet()), isEmpty,
          reason: '关提醒不再预订');

      // 软删 A → 重排：A 的 id 也必须被撤销
      await db.healthDao.softDeleteMedication(a);
      notify.cancels.clear();
      notify.scheduled.clear();
      await rebookMedications(db, notify);
      final aIds = [
        for (final d in days)
          for (final t in ['08:00', '20:00']) medNotifyIdOf(a, d, t)
      ];
      expect(notify.cancels.toSet().containsAll(aIds), isTrue,
          reason: '软删后旧通知必须全撤');
      expect(notify.scheduled.toSet().intersection(aIds.toSet()), isEmpty);
      expect(notify.scheduled, isEmpty, reason: '两药均不在活动集：无新预订');
    });
  });
}

class _FakeNotify implements NotifyService {
  final cancels = <int>[];
  final scheduled = <int>[];
  @override
  Future<void> initialize() async {}
  @override
  Future<bool> requestPermission() async => true;
  @override
  Future<void> schedule(
      int id, String title, String body, DateTime localWhen,
      {String? bellHint}) async {
    scheduled.add(id);
  }

  @override
  Future<void> cancel(int id) async {
    cancels.add(id);
  }

  @override
  Future<void> showNow(int id, String title, String body) async {}
}
