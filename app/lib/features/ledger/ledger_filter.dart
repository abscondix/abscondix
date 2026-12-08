/// 记账域筛选与期间系统（2026-11-07 记账域重构批）。
///
/// 账本/账户=筛选项（负责人定档：非格）——多选过滤概览与明细；
/// 期间=周/月/季/年（周起点按 locale 默认+偏好覆盖；自然月季年+可改）。
library;

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ledger/providers.dart' show dbProvider;
import '../../core/time.dart' show appNow;

// ==================== 期间 ====================

/// 期间粒度
enum LedgerPeriodType { week, month, quarter, year }

/// 一个期间区间（本地时区；start 含 end 不含）
class LedgerPeriod {
  const LedgerPeriod({
    required this.type,
    required this.start,
    required this.end,
    required this.label,
  });

  final LedgerPeriodType type;
  final DateTime start;
  final DateTime end;
  final String label;

  /// 上一期
  LedgerPeriod prev() {
    final d = shift(-1);
    return LedgerPeriod.of(type, d, weekStart: _weekStartCache);
  }

  /// 下一期
  LedgerPeriod next() {
    final d = shift(1);
    return LedgerPeriod.of(type, d, weekStart: _weekStartCache);
  }

  DateTime shift(int n) {
    switch (type) {
      case LedgerPeriodType.week:
        return start.add(Duration(days: 7 * n));
      case LedgerPeriodType.month:
        return DateTime(start.year, start.month + n, 1);
      case LedgerPeriodType.quarter:
        return DateTime(start.year, start.month + 3 * n, 1);
      case LedgerPeriodType.year:
        return DateTime(start.year + n, 1, 1);
    }
  }

  /// 周起始（1=周一/Dart weekday 语义；7=周日）——of 工厂注入+缓存
  // ignore: unnecessary_getters_setters
  static int weekStart = 1;
  static int _weekStartCache = 1;

  /// 当前锚点所在期间
  factory LedgerPeriod.of(LedgerPeriodType type, DateTime anchor,
      {int? weekStart}) {
    final ws = weekStart ?? LedgerPeriod.weekStart;
    _weekStartCache = ws;
    final a = DateTime(anchor.year, anchor.month, anchor.day);
    switch (type) {
      case LedgerPeriodType.week:
        // Dart weekday: 1=Mon..7=Sun；起点=本周第 ws 天
        final diff = (a.weekday - ws) % 7;
        final s = a.subtract(Duration(days: diff));
        final e = s.add(const Duration(days: 7));
        return LedgerPeriod(
            type: type, start: s, end: e, label: _weekLabel(s, ws));
      case LedgerPeriodType.month:
        final s = DateTime(a.year, a.month, 1);
        final e = DateTime(a.year, a.month + 1, 1);
        return LedgerPeriod(type: type, start: s, end: e, label: '${a.year}-${a.month.toString().padLeft(2, '0')}');
      case LedgerPeriodType.quarter:
        final q = (a.month - 1) ~/ 3;
        final s = DateTime(a.year, q * 3 + 1, 1);
        final e = DateTime(a.year, q * 3 + 4, 1);
        return LedgerPeriod(type: type, start: s, end: e, label: 'Q${q + 1} ${a.year}');
      case LedgerPeriodType.year:
        final s = DateTime(a.year, 1, 1);
        final e = DateTime(a.year + 1, 1, 1);
        return LedgerPeriod(type: type, start: s, end: e, label: '${a.year}');
    }
  }

  static String _weekLabel(DateTime s, int ws) {
    final e = s.add(const Duration(days: 6));
    String d(DateTime x) => '${x.month}/${x.day}';
    return '${d(s)}–${d(e)}';
  }

  /// 交易时间（本地 ISO）是否落在本期间
  bool contains(String occurredAtLocal) {
    final t = DateTime.parse(occurredAtLocal);
    return !t.isBefore(start) && t.isBefore(end);
  }
}

// ==================== 筛选状态 ====================

/// 记账域筛选（books/accounts null=全部显示态；期间含类型+锚点）
class LedgerFilter {
  const LedgerFilter({
    this.bookUuids,
    this.accountUuids,
    this.periodType = LedgerPeriodType.month,
    this.anchor,
  });

  /// null=全部（显示态账本）；非空=仅这些
  final Set<String>? bookUuids;
  final Set<String>? accountUuids;
  final LedgerPeriodType periodType;
  final DateTime? anchor;

  LedgerFilter copyWith({
    Set<String>? bookUuids,
    bool clearBooks = false,
    Set<String>? accountUuids,
    bool clearAccounts = false,
    LedgerPeriodType? periodType,
    DateTime? anchor,
  }) =>
      LedgerFilter(
        bookUuids: clearBooks ? null : (bookUuids ?? this.bookUuids),
        accountUuids: clearAccounts ? null : (accountUuids ?? this.accountUuids),
        periodType: periodType ?? this.periodType,
        anchor: anchor ?? this.anchor,
      );

  /// 当前期间（anchor null=今天）
  LedgerPeriod currentPeriod() =>
      LedgerPeriod.of(periodType, anchor ?? appNow());

  Map<String, dynamic> toJson() => {
        if (bookUuids != null) 'books': bookUuids!.toList(),
        if (accountUuids != null) 'accounts': accountUuids!.toList(),
        'period': periodType.name,
      };

  static LedgerFilter fromJson(Map<String, dynamic>? j) {
    if (j == null) return const LedgerFilter();
    return LedgerFilter(
      bookUuids: (j['books'] as List?)?.cast<String>().toSet(),
      accountUuids: (j['accounts'] as List?)?.cast<String>().toSet(),
      periodType: LedgerPeriodType.values
          .firstWhere((t) => t.name == j['period'], orElse: () => LedgerPeriodType.month),
    );
  }
}

const _kFilterPrefKey = 'ledger_filter';

/// 筛选 Provider（user_prefs 持久化——跨启动保留）
final ledgerFilterProvider =
    StateNotifierProvider<LedgerFilterNotifier, LedgerFilter>((ref) {
  return LedgerFilterNotifier(ref);
});

class LedgerFilterNotifier extends StateNotifier<LedgerFilter> {
  LedgerFilterNotifier(this._ref) : super(const LedgerFilter()) {
    _load();
  }

  final Ref _ref;

  Future<void> _load() async {
    try {
      final db = _ref.read(dbProvider);
      final raw = await db.getMeta(_kFilterPrefKey);
      if (raw != null && raw.isNotEmpty) {
        state = LedgerFilter.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      }
    } catch (_) {/* 损坏回落默认 */}
  }

  Future<void> _persist() async {
    try {
      final db = _ref.read(dbProvider);
      await db.setMeta(_kFilterPrefKey, jsonEncode(state.toJson()));
    } catch (_) {/* 持久化失败不阻断 */}
  }

  void setBooks(Set<String>? uuids) {
    state = state.copyWith(bookUuids: uuids, clearBooks: uuids == null);
    _persist();
  }

  void toggleBook(String uuid) {
    final cur = {...(state.bookUuids ?? <String>{})};
    if (!cur.remove(uuid)) cur.add(uuid);
    setBooks(cur.isEmpty ? null : cur);
  }

  void setAccounts(Set<String>? uuids) {
    state =
        state.copyWith(accountUuids: uuids, clearAccounts: uuids == null);
    _persist();
  }

  void toggleAccount(String uuid) {
    final cur = {...(state.accountUuids ?? <String>{})};
    if (!cur.remove(uuid)) cur.add(uuid);
    setAccounts(cur.isEmpty ? null : cur);
  }

  void setPeriodType(LedgerPeriodType t) {
    state = state.copyWith(periodType: t, anchor: appNow());
    _persist();
  }

  void shiftPeriod(int n) {
    final p = state.currentPeriod();
    final next = n > 0 ? p.next() : p.prev();
    state = state.copyWith(anchor: next.start);
    _persist();
  }

  void resetToNow() {
    state = state.copyWith(anchor: appNow());
    _persist();
  }
}
