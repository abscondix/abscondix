import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import '../core/errors.dart';

import '../../core/time.dart';
import '../../core/uuid.dart';
import 'app_db.dart';
import 'row_store.dart';
import 'tables.dart';

part 'schedule_dao.g.dart';

/// 日程实体（v1.2 P3；records 路由 `schedules`——零迁表）。
/// date=yyyy-MM-dd；time=HH:mm（null=全天）；kind=todo|event|anniversary；
/// repeat=none|daily|weekly|monthly|yearly；done=完成时刻（todo 用）。
class ScheduleEntry {
  ScheduleEntry({
    required this.uuid,
    this.ownerId = 'me',
    required this.createdAt,
    required this.updatedAt,
    this.deleted = false,
    required this.title,
    required this.date,
    this.time,
    this.kind = 'todo',
    this.repeat = 'none',
    this.remindMinutes = 0,
    this.doneAt,
    this.note,
    this.groupId,
  });

  final String uuid;
  final String ownerId;
  final String createdAt;
  final String updatedAt;
  final bool deleted;
  final String title;
  final String date; // yyyy-MM-dd
  final String? time; // HH:mm
  final String kind;
  final String repeat;
  final int remindMinutes; // 0=不提醒
  final String? doneAt; // 完成时刻（ISO）
  final String? note;

  /// 家庭共享组归属（V3 C3）：非空=共享日程（列字段，不入 payload）
  final String? groupId;

  bool get isDone => doneAt != null;

  DateTime? get dueAt => time == null
      ? null
      : DateTime.parse('${date}T${time!}:00');

  static ScheduleEntry fromWire(Map<String, Object?> j) => ScheduleEntry(
        uuid: j['uuid'] as String,
        ownerId: j['owner_id'] as String? ?? 'me',
        createdAt: j['created_at'] as String,
        updatedAt: j['updated_at'] as String,
        deleted: j['deleted'] as bool? ?? false,
        title: j['title'] as String,
        date: j['date'] as String,
        time: j['time'] as String?,
        kind: j['kind'] as String? ?? 'todo',
        repeat: j['repeat'] as String? ?? 'none',
        remindMinutes: (j['remind_minutes'] as num?)?.toInt() ?? 0,
        doneAt: j['done_at'] as String?,
        note: j['note'] as String?,
        groupId: j['group_id'] as String?,
      );

  Map<String, Object?> toWire() => {
        'uuid': uuid,
        'owner_id': ownerId,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'deleted': deleted,
        'title': title,
        'date': date,
        'time': time,
        'kind': kind,
        'repeat': repeat,
        'remind_minutes': remindMinutes,
        'done_at': doneAt,
        'note': note,
      };
}

/// 日程 DAO（v1.2 P3）。
@DriftAccessor(tables: [Records])
class ScheduleDao extends DatabaseAccessor<AppDb> with _$ScheduleDaoMixin {
  ScheduleDao(super.attachedDatabase);

  static const table = 'schedules';

  static const kinds = {'todo', 'event', 'anniversary'};
  static const repeats = {'none', 'daily', 'weekly', 'monthly', 'yearly'};

  RowStore get _rs => attachedDatabase.rs;

  Future<String> insertEntry({
    required String title,
    required String date,
    String? time,
    String kind = 'todo',
    String repeat = 'none',
    int remindMinutes = 0,
    String? note,
  }) async {
    _validate(title: title, date: date, time: time, kind: kind, repeat: repeat);
    final now = nowUtcIso();
    final uuid = newUuid();
    await _rs.put(table, ScheduleEntry(
          uuid: uuid,
          createdAt: now,
          updatedAt: now,
          title: title.trim(),
          date: date,
          time: time,
          kind: kind,
          repeat: repeat,
          remindMinutes: remindMinutes,
          note: note,
        ).toWire());
    return uuid;
  }

  /// 部分更新：null=不改；**time/note 例外——传 null 即清空**（审查 CR-B7-002：
  /// 旧 null-aware 元素让“删空备注/改回全天”永远保存不了，调用方总是传全量状态）。
  Future<void> updateEntry(String uuid,
      {String? title, String? date, String? time, String? kind, String? repeat, int? remindMinutes, String? note}) async {
    final j = await _rs.byUuid(table, uuid);
    if (j == null) return;
    // 审查 CR-B7-011：group_id 的权威在行列（byUuid 会把组行 group_id 并入 map），
    // payload 不带（与 ScheduleEntry.toWire 同口径）——否则改一次日程 payload 就被
    // 写回 group_id，处处绕过「不入 payload」契约
    j.remove('group_id');
    final merged = {
      ...j,
      'title': ?title,
      'date': ?date,
      'time': time, // null=全天（清空）
      'kind': ?kind,
      'repeat': ?repeat,
      'remind_minutes': ?remindMinutes,
      'note': note, // null=无备注（清空）
      'updated_at': nowUtcIso(),
    };
    _validate(
        title: merged['title'] as String,
        date: merged['date'] as String,
        time: merged['time'] as String?,
        kind: merged['kind'] as String,
        repeat: merged['repeat'] as String);
    await _rs.put(table, merged);
  }

  /// 完成/取消完成（todo）；重复日程完成时推进下一次日期（done 清零）
  Future<void> toggleDone(String uuid) async {
    final j = await _rs.byUuid(table, uuid);
    if (j == null) return;
    j.remove('group_id'); // CR-B7-011：payload 不带列（同 toWire）
    final e = ScheduleEntry.fromWire(j);
    final now = nowUtcIso();
    if (!e.isDone) {
      if (e.repeat != 'none') {
        // 重复日程：推进日期，不落 done（下一次继续提醒）。
        // 审查 CR-B7-003（项目决策 2026-10-05）：从**今天**追赶到下一个未来
        // 发生日——旧实现只 +1 周期，逾期多次的日程完成一次后日期仍在过去，
        // 提醒不再排定（triggerAt 为过去即跳过），用户须反复点完成。
        final today = todayYmd();
        var next = nextOccurrence(e.date, e.repeat);
        // 防御上限：nextOccurrence 恒严格推进；上限仅防未来实现退化
        for (var i = 0; i < 100000 && next.compareTo(today) <= 0; i++) {
          next = nextOccurrence(next, e.repeat);
        }
        await _rs.put(table, {...j, 'date': next, 'updated_at': now});
      } else {
        await _rs.put(table, {...j, 'done_at': now, 'updated_at': now});
      }
    } else {
      await _rs.put(table, {...j, 'done_at': null, 'updated_at': now});
    }
  }

  Future<void> softDeleteEntry(String uuid) =>
      _rs.touchDeleted(table, uuid, true, nowUtcIso());

  Future<ScheduleEntry?> entryByUuid(String uuid) async {
    final j = await _rs.byUuid(table, uuid);
    return j == null ? null : ScheduleEntry.fromWire(j);
  }

  /// 全部未删，按日期+时间排序
  Stream<List<ScheduleEntry>> watchEntries() {
    return _rs.watch(table).map((rows) {
      final list = rows.map(ScheduleEntry.fromWire).toList()
        ..sort((a, b) {
          final c = a.date.compareTo(b.date);
          if (c != 0) return c;
          return (a.time ?? '99:99').compareTo(b.time ?? '99:99');
        });
      return list;
    });
  }

  /// 今日+逾期未完成（**测试/诊断助手**；生产 UI 未接线——仪表盘只有计数卡。
  /// 审查 CR-B7-013：保留为诊断入口，勿在无消费方时误当生产路径）
  @visibleForTesting
  Future<List<ScheduleEntry>> dueToday(String todayYmd) async {
    final rows = await _rs.scan(table);
    return [
      for (final j in rows)
        if (j['deleted'] != true && j['done_at'] == null)
          ScheduleEntry.fromWire(j)
    ].where((e) => e.date.compareTo(todayYmd) <= 0).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  static void _validate(
      {required String title, required String date, String? time, required String kind, required String repeat}) {
    if (title.trim().isEmpty) throw AppException('sch_title_empty', field: 'title');
    if (!isValidYmd(date)) {
      // CR-B7-018 历法校验（2026-13-45/2026-02-30 不得入库）；
      // CR-B4-006 抽出 core/time 公共件（health 域同源）
      throw AppException('sch_date_format', field: 'date');
    }
    if (time != null && !isValidHhmm(time)) {
      throw AppException('sch_time_format', field: 'time');
    }
    if (!kinds.contains(kind)) throw AppException('sch_kind_unknown', field: 'kind');
    if (!repeats.contains(repeat)) throw AppException('sch_repeat_unknown', field: 'repeat');
  }

  /// 下一次发生日（repeat 推进；月末溢出收口到月末）
  static String nextOccurrence(String ymd, String repeat) {
    final d = DateTime.parse(ymd);
    DateTime next;
    switch (repeat) {
      case 'daily':
        next = d.add(const Duration(days: 1));
      case 'weekly':
        next = d.add(const Duration(days: 7));
      case 'monthly':
        // 月末收口：按目标年月算实际天数（2026-01-31 → 02-28；不能让 DateTime 溢出滚动）
        final ty = d.month == 12 ? d.year + 1 : d.year;
        final tm = d.month == 12 ? 1 : d.month + 1;
        next = DateTime(ty, tm, _clampDay(d.day, tm, year: ty));
      case 'yearly':
        next = DateTime(d.year + 1, d.month, _clampDay(d.day, d.month, year: d.year + 1));
      default:
        return ymd;
    }
    return localYmd(next); // CR-B7-010：日期出口收敛 core/time
  }

  /// [month] 在 [year] 年的实际天数内的收口（day=0 取上月底）
  static int _clampDay(int day, int month, {required int year}) =>
      clampDayToMonth(day, month, year: year);
}
