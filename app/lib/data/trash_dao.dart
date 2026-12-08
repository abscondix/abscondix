import 'package:drift/drift.dart';

import '../core/config.dart';
import '../core/time.dart';
import '../features/sync/meta_keys.dart' show kMetaConflictsPurgedAt;
import 'app_db.dart';
import 'row_store.dart';
import 'tables.dart';

part 'trash_dao.g.dart';

/// 回收站聚合行（跨域软删记录的公共投影）。
/// domain: txn / item / account / category / item_category /
///         schedule / vault / health_visit / health_metric /
///         health_medication / health_exam / forecast
class TrashEntry {
  const TrashEntry({
    required this.domain,
    required this.uuid,
    required this.deletedAt,
    this.name,
    this.kind,
    this.detail,
    this.amount = 0,
    this.currency,
  });

  final String domain;
  final String uuid;
  final String deletedAt; // = 软删时刻 updated_at
  final String? name; // txn/forecast=分类名(join) / 其余=自身名称
  final String? kind; // txn=流水 kind / forecast=direction / item=物品 kind / account/category=kind
  final String? detail; // txn=note / forecast=expected_date / item=status / account=institution
  final int amount; // 仅 txn/forecast 有值（分）
  final String? currency; // txn/account 币种
}

/// 回收站 DAO（H2 单表化：跨域聚合在内存做——records 为同一物理表，
/// 任一域 watch 都随全表变更重发，单流驱动即可覆盖五域联动）。
/// 只恢复不物理删（会计原则：历史流水永不物理删；同步 LWW 依赖软删经
/// updated_at 传播，物理删会让其他端无法感知）。
@DriftAccessor(tables: [Records, ConflictSnapshots])
class TrashDao extends DatabaseAccessor<AppDb> with _$TrashDaoMixin {
  TrashDao(super.attachedDatabase);

  RowStore get _rs => attachedDatabase.rs;

  static const domains = {
    'txn', 'item', 'account', 'category', 'item_category',
    // 审查 CR-B9-001：扩域——此前健康/日程/保险库软删无回收入口=事实永久删
    'schedule', 'vault',
    'health_visit', 'health_metric', 'health_medication', 'health_exam',
    // 预算预期项（2026-11-07 预算格批）：软删进回收站可恢复
    'forecast',
  };

  static const _domainTables = {
    'txn': 'transactions',
    'item': 'items',
    'account': 'accounts',
    'category': 'categories',
    'item_category': 'item_categories',
    'schedule': 'schedules',
    'vault': 'vault_entries',
    'health_visit': 'health_visits',
    'health_metric': 'health_metrics',
    'health_medication': 'health_medications',
    'health_exam': 'health_exams',
    'forecast': 'forecast_entries',
  };

  Stream<List<TrashEntry>> watchTrash() {
    return _rs.watch('transactions', includeDeleted: true).asyncMap((_) async {
      final out = <TrashEntry>[];
      // txn（分类名 join 在内存做）
      final catNames = <String, String>{
        for (final c in await _rs.scan('categories'))
          if (c['uuid'] != null) c['uuid'] as String: c['name'] as String? ?? '',
      };
      for (final t in _domainTables.entries) {
        for (final j in await _rs.scan(t.value)) {
          if (j['deleted'] != true) continue;
          out.add(TrashEntry(
            domain: t.key,
            uuid: j['uuid'] as String,
            deletedAt: j['updated_at'] as String,
            name: _nameOf(t.key, j, catNames),
            kind: j['kind'] as String? ?? j['direction'] as String?,
            detail: _detailOf(t.key, j),
            amount: t.key == 'txn' || t.key == 'forecast'
                ? (j['amount'] as num?)?.toInt() ?? 0
                : 0,
            currency:
                t.key == 'txn' || t.key == 'account' ? j['currency'] as String? : null,
          ));
        }
      }
      out.sort((a, b) => b.deletedAt.compareTo(a.deletedAt));
      return out;
    });
  }

  /// 软删条数轻量流（审查 CR-B2-004）：管理页入口只需条数——单条 SQL COUNT
  /// 不读 payload（watchTrash 的 scan 逐行解密，任一 records 写入都会全量重扫）；
  /// 域集合与 watchTrash 严格一致（books 等非回收站域不计）。
  Stream<int> watchDeletedCount() {
    final tables = _domainTables.values.toList();
    final slots = List.filled(tables.length, '?').join(',');
    return customSelect(
      'SELECT COUNT(*) AS c FROM records '
      'WHERE deleted = 1 AND "table" IN ($slots)',
      variables: [for (final t in tables) Variable<String>(t)],
      readsFrom: {attachedDatabase.records},
    ).watch().map((rows) => rows.single.read<int>('c'));
  }

  /// 展示名（审查 CR-B9-001 扩域后集中分发；各域字段不同）
  static String? _nameOf(String domain, Map<String, Object?> j,
      Map<String, String> catNames) {
    switch (domain) {
      case 'txn':
      case 'forecast': // 同 txn：展示分类名（join 内存做）
        return catNames[j['category_uuid'] as String?] ?? '';
      case 'schedule':
        return j['title'] as String?;
      case 'vault':
        final t = (j['title'] as String?)?.trim();
        return (t == null || t.isEmpty) ? j['site'] as String? : t;
      case 'health_visit':
        final org = (j['org'] as String?)?.trim();
        return (org == null || org.isEmpty) ? j['department'] as String? : org;
      case 'health_metric':
        return j['type'] as String?;
      case 'health_medication':
        return j['name'] as String?;
      case 'health_exam':
        return j['kind'] as String?;
      default:
        return j['name'] as String?;
    }
  }

  /// 副标题（日期/账号/剂量/数值等轻量线索）
  static String? _detailOf(String domain, Map<String, Object?> j) {
    switch (domain) {
      case 'txn':
        return j['note'] as String?;
      case 'forecast':
        return j['expected_date'] as String?;
      case 'item':
        return j['status'] as String?;
      case 'account':
        return j['institution'] as String?;
      case 'schedule':
      case 'health_visit':
        return j['date'] as String?;
      case 'vault':
        return j['username'] as String?;
      case 'health_metric':
        return j['value'] as String?;
      case 'health_medication':
        return j['dosage'] as String?;
      case 'health_exam':
        return j['org'] as String?;
      default:
        return null;
    }
  }

  /// 恢复（撤销删除）：deleted=0 且刷新 updated_at（同步靠它传播恢复）。
  /// 物品恢复为纯撤销（不动 status、不记事件——状态流转走物品域自身菜单）。
  Future<void> restore(String domain, String uuid) async {
    final table = _domainTables[domain];
    if (table == null) {
      throw ArgumentError.value(domain, 'domain', '未知回收站域');
    }
    await _rs.touchDeleted(table, uuid, false, nowUtcIso());
  }

  // ===== 冲突快照（Q1 质量债，schema v11，2026-10-02 设计拍板）=====
  // 仅本机不同步、30 天清理、找回=正常新写回参与 LWW。豁免口见
  // tables.dart kNoSnapshotTables（N1 健忘事务预留）。

  /// LWW 覆盖前的败者留档（由 SyncDao 覆盖分支调用；[loser] 为被覆盖的
  /// 本地现行行——payload 存储态原样，at-rest 链不变）。
  /// [winnerUpdatedAt] 仅作展示指纹。displayName 在此刻解密一次缓存
  /// （列表零解密开销；DEK 不可用/无名字段时留空由 UI 兜底）。
  Future<void> snapshotLoser(RecordRow loser, String winnerUpdatedAt) async {
    if (kNoSnapshotTables.contains(loser.table)) return;
    String? name;
    try {
      final wire = await _rs.byUuid(loser.table, loser.uuid);
      name = (wire?['name'] as String?)?.trim();
      name = (name == null || name.isEmpty) ? null : name;
    } catch (_) {/* 解密失败/列不存在——展示名留空 */}
    await into(attachedDatabase.conflictSnapshots).insert(
        ConflictSnapshotsCompanion.insert(
      table: loser.table,
      uuid: loser.uuid,
      loserUpdatedAt: loser.updatedAt,
      winnerUpdatedAt: winnerUpdatedAt,
      capturedAt: nowUtcIso(),
      createdAt: loser.createdAt,
      ownerId: loser.ownerId,
      deleted: loser.deleted,
      groupId: Value(loser.groupId),
      payload: loser.payload,
      displayName: Value(name),
    ));
  }

  /// 冲突历史流（capturedAt 倒序；UI 分区数据源，找回/清理自动刷新）。
  Stream<List<ConflictSnapshotRow>> watchConflicts() {
    return (select(attachedDatabase.conflictSnapshots)
          ..orderBy([(t) => OrderingTerm.desc(t.capturedAt)]))
        .watch();
  }

  /// 冲突快照条数轻量流（十三轮收敛批，照 watchDeletedCount 纪律）：
  /// 数据组页入口只需条数，不拉全量 payload。
  Stream<int> watchConflictsCount() {
    return customSelect(
      'SELECT COUNT(*) AS c FROM conflict_snapshots',
      readsFrom: {attachedDatabase.conflictSnapshots},
    ).watch().map((rows) => rows.single.read<int>('c'));
  }

  /// 冲突历史一次性列表（测试/非流场景）。
  Future<List<ConflictSnapshotRow>> listConflicts() {
    return (select(attachedDatabase.conflictSnapshots)
          ..orderBy([(t) => OrderingTerm.desc(t.capturedAt)]))
        .get();
  }

  /// 找回：以快照内容 + 新 updated_at 正常写回（参与后续 LWW——若其他端
  /// 已有更新版，本找回版正常让位并再次快照，语义自洽不死循环）；
  /// 找回即消费快照（删除该条）。
  Future<void> restoreConflict(int snapshotId) async {
    final snap = await (select(attachedDatabase.conflictSnapshots)
          ..where((t) => t.id.equals(snapshotId)))
        .getSingle();
    final now = nowUtcIso();
    await attachedDatabase.rs.putCipher(
      snap.table,
      snap.uuid,
      snap.createdAt, // 行本体 created_at 保留原值（业务创建时刻）
      now, // updated_at 刷新=作为新版本参与同步
      ownerId: snap.ownerId,
      deleted: false, // 找回=现行态（败者快照本就来自非墓碑覆盖）
      groupId: snap.groupId,
      payload: snap.payload, // 存储态原样（密文不二次解封，链不变）
    );
    await (delete(attachedDatabase.conflictSnapshots)
          ..where((t) => t.id.equals(snapshotId)))
        .go();
  }

  /// 30 天过期清理（惰性时机调用：回收站页打开时）。返回清理条数。
  Future<int> purgeExpiredConflicts() async {
    final cutoff = DateTime.now().toUtc()
        .subtract(Duration(days: kConflictSnapshotKeepDays))
        .toIso8601String();
    return (delete(attachedDatabase.conflictSnapshots)
          ..where((t) => t.capturedAt.isSmallerThanValue(cutoff)))
        .go();
  }

  /// 惰性清理（审查 CR-A2-007）：启动/同步尾部调用——24h 节流，避免
  /// 「长期不开回收站=快照只增不减」。返回本次清理条数（节流期内=0）。
  Future<int> maybePurgeExpiredConflicts() async {
    final now = DateTime.now().toUtc();
    final last = await attachedDatabase.getMeta(kMetaConflictsPurgedAt);
    if (last != null) {
      final t = DateTime.tryParse(last);
      if (t != null && now.difference(t).inHours < 24) return 0;
    }
    final n = await purgeExpiredConflicts();
    await attachedDatabase.setMeta(kMetaConflictsPurgedAt, now.toIso8601String());
    return n;
  }
}
