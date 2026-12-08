import 'package:drift/drift.dart';

import '../core/errors.dart';
import '../../core/time.dart';
import '../../core/uuid.dart';
import 'app_db.dart';
import 'row_store.dart';
import 'tables.dart';

part 'forecast_dao.g.dart';

/// 预期项实体（2026-11-07 预算格批；records 路由 `forecast_entries`）。
/// 设计定稿：docs/spec/spec-ledger-forecast.md。
///
/// **预期态隔离律（最高原则）**：本表是计划态，与 transactions（事实态）
/// 物理隔离——到期只改显示态（已过期），**永不写流水**（或有事项不入账，
/// IAS 37 / 企业会计准则第 13 号精神；AGENTS 会计准则第 1 条：历史流水
/// 只追加）。落账唯一路径=用户主动「转记账」（预填表单，确认才入账）。
class ForecastEntry {
  ForecastEntry({
    required this.uuid,
    this.ownerId = 'me',
    required this.createdAt,
    required this.updatedAt,
    this.deleted = false,
    required this.direction,
    required this.amount,
    required this.expectedDate,
    this.repeat = 'none',
    this.repeatUntil,
    this.certainty = 'likely',
    this.accountUuid,
    this.categoryUuid,
    this.note,
  });

  final String uuid;
  final String ownerId;
  final String createdAt;
  final String updatedAt;
  final bool deleted;

  /// 'income' | 'expense'（金额恒正，方向由此决定——对齐 Transaction.kind）
  final String direction;

  /// 金额（分，恒正）
  final int amount;

  /// 预期发生日 'yyyy-MM-dd'（日级：发薪日/还款日均为日级，对齐 schedules）
  final String expectedDate;

  /// 'none' | 'weekly' | 'monthly' | 'quarterly' | 'yearly'
  /// （季付=房贷/保险常见，较 schedules 增 quarterly）
  final String repeat;

  /// 重复截止 'yyyy-MM-dd'（null=无期限；仅 repeat≠none 有意义）
  final String? repeatUntil;

  /// 'committed'（已确定/承诺事项）| 'likely'（大概率/默认）
  /// | 'possible'（不确定/或有事项）
  final String certainty;

  /// 预期落账账户（null=未指定：只进全局推演，不进单账户曲线）
  final String? accountUuid;
  final String? categoryUuid;
  final String? note;

  bool get isIncome => direction == 'income';

  static ForecastEntry fromWire(Map<String, Object?> j) => ForecastEntry(
        uuid: j['uuid'] as String,
        ownerId: j['owner_id'] as String? ?? 'me',
        createdAt: j['created_at'] as String,
        updatedAt: j['updated_at'] as String,
        deleted: j['deleted'] as bool? ?? false,
        direction: j['direction'] as String,
        amount: (j['amount'] as num).toInt(),
        expectedDate: j['expected_date'] as String,
        repeat: j['repeat'] as String? ?? 'none',
        repeatUntil: j['repeat_until'] as String?,
        certainty: j['certainty'] as String? ?? 'likely',
        accountUuid: j['account_uuid'] as String?,
        categoryUuid: j['category_uuid'] as String?,
        note: j['note'] as String?,
      );

  Map<String, Object?> toWire() => {
        'uuid': uuid,
        'owner_id': ownerId,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'deleted': deleted,
        'direction': direction,
        'amount': amount,
        'expected_date': expectedDate,
        'repeat': repeat,
        'repeat_until': repeatUntil,
        'certainty': certainty,
        'account_uuid': accountUuid,
        'category_uuid': categoryUuid,
        'note': note,
      };
}

/// 预期项 DAO（2026-11-07 预算格批）。
@DriftAccessor(tables: [Records])
class ForecastDao extends DatabaseAccessor<AppDb> with _$ForecastDaoMixin {
  ForecastDao(super.attachedDatabase);

  static const table = 'forecast_entries';

  static const directions = {'income', 'expense'};
  static const repeats = {'none', 'weekly', 'monthly', 'quarterly', 'yearly'};
  static const certainties = {'committed', 'likely', 'possible'};

  RowStore get _rs => attachedDatabase.rs;

  Future<String> insertEntry({
    required String direction,
    required int amount,
    required String expectedDate,
    String repeat = 'none',
    String? repeatUntil,
    String certainty = 'likely',
    String? accountUuid,
    String? categoryUuid,
    String? note,
  }) async {
    _validate(
      direction: direction,
      amount: amount,
      expectedDate: expectedDate,
      repeat: repeat,
      repeatUntil: repeatUntil,
      certainty: certainty,
    );
    final now = nowUtcIso();
    final uuid = newUuid();
    await _rs.put(
        table,
        ForecastEntry(
          uuid: uuid,
          createdAt: now,
          updatedAt: now,
          direction: direction,
          amount: amount,
          expectedDate: expectedDate,
          repeat: repeat,
          repeatUntil: repeatUntil,
          certainty: certainty,
          accountUuid: accountUuid,
          categoryUuid: categoryUuid,
          note: note,
        ).toWire());
    return uuid;
  }

  /// 部分更新：不可清空字段 null=不改；**可清空字段（repeat_until/
  /// account_uuid/category_uuid/note）null=清空**——schedule CR-B7-002 同款
  /// 约定：表单是全量表单（打开=带全量现值），调用方总是传全量状态。
  Future<void> updateEntry(String uuid,
      {String? direction,
      int? amount,
      String? expectedDate,
      String? repeat,
      String? repeatUntil,
      String? certainty,
      String? accountUuid,
      String? categoryUuid,
      String? note}) async {
    final j = await _rs.byUuid(table, uuid);
    if (j == null) return;
    j.remove('group_id'); // CR-B7-011 同款：payload 不带列（与 toWire 同口径）
    final merged = {
      ...j,
      'direction': ?direction,
      'amount': ?amount,
      'expected_date': ?expectedDate,
      'repeat': ?repeat,
      'repeat_until': repeatUntil, // null=清空（无期限）
      'certainty': ?certainty,
      'account_uuid': accountUuid, // null=清空（未指定）
      'category_uuid': categoryUuid,
      'note': note,
      'updated_at': nowUtcIso(),
    };
    _validate(
      direction: merged['direction'] as String,
      amount: merged['amount'] as int,
      expectedDate: merged['expected_date'] as String,
      repeat: merged['repeat'] as String,
      repeatUntil: merged['repeat_until'] as String?,
      certainty: merged['certainty'] as String,
    );
    await _rs.put(table, merged);
  }

  Future<void> softDeleteEntry(String uuid) =>
      _rs.touchDeleted(table, uuid, true, nowUtcIso());

  Future<ForecastEntry?> entryByUuid(String uuid) async {
    final j = await _rs.byUuid(table, uuid);
    return j == null ? null : ForecastEntry.fromWire(j);
  }

  /// 全部未删，按预期日+金额排序（旧→新）
  Stream<List<ForecastEntry>> watchEntries() {
    return _rs.watch(table).map((rows) {
      final list = rows.map(ForecastEntry.fromWire).toList()
        ..sort((a, b) {
          final c = a.expectedDate.compareTo(b.expectedDate);
          if (c != 0) return c;
          return a.amount.compareTo(b.amount);
        });
      return list;
    });
  }

  /// 批量清理已过期预期（软删，进回收站可恢复）。返回清理条数。
  /// 过期定义：单次（repeat=none）= expected_date < today；
  /// 循环 = repeat_until < today（整条不再有未来发生日）。
  Future<int> purgeExpired(String todayYmdStr) async {
    final rows = await _rs.scan(table);
    var n = 0;
    for (final j in rows) {
      if (j['deleted'] == true) continue;
      final repeat = j['repeat'] as String? ?? 'none';
      final until = j['repeat_until'] as String?;
      final expired = repeat == 'none'
          ? (j['expected_date'] as String).compareTo(todayYmdStr) < 0
          : until != null && until.compareTo(todayYmdStr) < 0;
      if (!expired) continue;
      await softDeleteEntry(j['uuid'] as String);
      n++;
    }
    return n;
  }

  static void _validate({
    required String direction,
    required int amount,
    required String expectedDate,
    required String repeat,
    String? repeatUntil,
    required String certainty,
  }) {
    if (!directions.contains(direction)) {
      throw AppException('fc_direction_unknown', field: 'direction');
    }
    if (amount <= 0) throw AppException('fc_amount_positive', field: 'amount');
    if (!isValidYmd(expectedDate)) {
      throw AppException('fc_date_format', field: 'expected_date');
    }
    if (!repeats.contains(repeat)) {
      throw AppException('fc_repeat_unknown', field: 'repeat');
    }
    if (!certainties.contains(certainty)) {
      throw AppException('fc_certainty_unknown', field: 'certainty');
    }
    if (repeatUntil != null && !isValidYmd(repeatUntil)) {
      throw AppException('fc_until_format', field: 'repeat_until');
    }
    if (repeatUntil != null && repeatUntil.compareTo(expectedDate) < 0) {
      throw AppException('fc_until_before_date', field: 'repeat_until');
    }
  }

  // ===== 循环展开（推演/列表渲染共用；纯函数，静态可单测）=====

  /// 展开区间 [fromYmd, toYmd]（含端）内的全部发生日（升序）。
  ///
  /// **锚点推导制**：每个期次的发生日 = 收口(锚点日, 该期年月)——锚点
  /// 1/31 的月付在 2 月收口为 2/28（闰年 2/29）后，3 月仍是 3/31，不会
  /// 被一个短月永久带偏（房贷还款日语义）。与 ScheduleDao.nextOccurrence
  /// 的「上次发生日推进制」**刻意区分**：日程是完成推进语义（收口值会
  /// 滚入下一次），预算是日历展开语义（各期独立从锚点推导）。
  static List<String> occurrencesInRange({
    required String expectedDate,
    required String repeat,
    String? repeatUntil,
    required String fromYmd,
    required String toYmd,
  }) {
    if (toYmd.compareTo(fromYmd) < 0) return const [];
    final until =
        (repeatUntil != null && repeatUntil.compareTo(toYmd) < 0) ? repeatUntil : toYmd;
    final out = <String>[];
    switch (repeat) {
      case 'none':
        if (expectedDate.compareTo(fromYmd) >= 0 &&
            expectedDate.compareTo(until) <= 0) {
          out.add(expectedDate);
        }
      case 'weekly':
        var d = expectedDate;
        // 防御上限（ymdPlusDays 按历法字段加减，恒严格推进）
        for (var i = 0; i < 100000 && d.compareTo(fromYmd) < 0; i++) {
          d = ymdPlusDays(d, 7);
        }
        while (d.compareTo(until) <= 0) {
          out.add(d);
          d = ymdPlusDays(d, 7);
        }
      case 'monthly' || 'quarterly' || 'yearly':
        final step = switch (repeat) {
          'monthly' => 1,
          'quarterly' => 3,
          _ => 12,
        };
        final a = DateTime.parse(expectedDate);
        final untilD = DateTime.parse(until);
        // 逐期（年月）生成：期年月 ≤ until 年月；日=锚点日收口当月
        for (var k = 0; ; k++) {
          final total = (a.month - 1) + k * step;
          final y = a.year + total ~/ 12;
          final m = total % 12 + 1;
          if (y > untilD.year || (y == untilD.year && m > untilD.month)) break;
          final day = clampDayToMonth(a.day, m, year: y);
          final ymd = localYmd(DateTime(y, m, day));
          if (ymd.compareTo(fromYmd) >= 0 && ymd.compareTo(until) <= 0) {
            out.add(ymd);
          }
          if (k > 100000) break; // 防御上限（锚点远古+until 远未来）
        }
    }
    return out;
  }
}
