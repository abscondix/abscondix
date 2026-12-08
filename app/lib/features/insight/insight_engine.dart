/// 洞察引擎（P4.2）：采集快照 → 规则评估 → 写 records 路由 `insight_cards`。
/// 触发点：App 启动/回前台（HomeShell），仅当 meta `insight_enabled`='1'。
/// 卡稳定 id=rule（命中继续存在，不命中即软删——重新评估幂等）；
/// insight_cards 不进同步路由（本地洞察，RowStoreTables 不含）。
library;

import 'dart:convert';

import '../../core/config.dart';
import '../../core/time.dart';
import '../../data/app_db.dart';
import '../../data/entities.dart'
    show Category, TransactionEntry;
import 'insight_rules.dart';

const kMetaInsightEnabled = 'insight_enabled';
const kMetaInsightParams = 'insight_params';

/// 用药窗口全开哨兵（审查 CR-B8-017：语义=不限窗口；ISO 日期字典序边界）。
const String kMedWindowOpenFrom = '0000-00-00';
const String kMedWindowOpenTo = '9999-99-99';

class InsightEngine {
  InsightEngine(this._db);

  final AppDb _db;

  static const table = 'insight_cards';

  Future<InsightParams> readParams() async {
    final raw = await _db.getMeta(kMetaInsightParams);
    if (raw == null || raw.isEmpty) return const InsightParams();
    try {
      return InsightParams.fromJson(
          Map<String, Object?>.from(jsonDecode(raw) as Map));
    } catch (_) {
      return const InsightParams();
    }
  }

  Future<void> writeParams(InsightParams p) => _db.setMeta(
      kMetaInsightParams,
      // 审查 CR-B8-011：写入前 clamp 到合理区间——负值/0 会让规则恒命中或恒不命中
      jsonEncode(InsightParams(
        deficitMonths: p.deficitMonths.clamp(1, 120),
        categorySharePercent: p.categorySharePercent.clamp(1, 100),
        schedulePileCount: p.schedulePileCount.clamp(1, 1000),
        medsEndingDays: p.medsEndingDays.clamp(1, 180),
      ).toJson()));

  /// 跑一轮：返回命中规则数（0=无卡；异常上抛由调用方吞）
  Future<int> run() async {
    final data = await _collect();
    final params = await readParams();
    final hits = evaluateAll(data, params);
    final now = nowUtcIso();

    // 幂等同步卡表：命中→upsert（updated_at 刷新）；未命中旧卡→软删
    final hitIds = hits.map((h) => h.ruleId).toSet();
    final existing = await _db.rs.scan(table);
    for (final j in existing) {
      final ruleId = j['rule_id'] as String?;
      if (ruleId != null && !hitIds.contains(ruleId) && j['deleted'] != true) {
        await _db.rs.touchDeleted(table, j['uuid'] as String, true, now);
      }
    }
    for (final h in hits) {
      final old = existing
          .where((j) => j['rule_id'] == h.ruleId)
          .firstOrNull;
      await _db.rs.put(table, {
        'uuid': old?['uuid'] ?? 'insight-${h.ruleId}',
        'owner_id': 'me',
        'created_at': old?['created_at'] ?? now,
        'updated_at': now,
        'deleted': false,
        'rule_id': h.ruleId,
        'params_json': jsonEncode(h.params),
        'hit_at': now,
      });
    }
    return hits.length;
  }

  Future<InsightData> _collect() async {
    // M1-4/5 去重：wire→实体装配统一走 entities 的 fromWire（与 ai 同源）
    final txns = [
      for (final j in await _db.rs.scan('transactions'))
        if (j['deleted'] != true) TransactionEntry.fromWire(j),
    ];
    final categories = [
      for (final j in await _db.rs.scan('categories'))
        if (j['deleted'] != true) Category.fromWire(j),
    ];
    final reminders =
        await _db.itemDao.watchReminders(aheadDays: reminderAheadDays()).first;

    final schedRows = await _db.rs.scan('schedules');
    final schedules = [
      for (final j in schedRows)
        if (j['deleted'] != true)
          ScheduleLike(
              date: j['date'] as String, done: j['done_at'] != null),
    ];
    // 全量用药（窗口全开哨兵；remind 关的已在 medicationsToBook 过滤）
    final meds = await _db.healthDao
        .medicationsToBook(kMedWindowOpenFrom, kMedWindowOpenTo);

    return InsightData(
      txns: txns,
      categories: categories,
      reminders: reminders,
      schedules: schedules,
      medications: meds,
      todayYmd: todayYmd(),
    );
  }
}
