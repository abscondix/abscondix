import 'dart:convert';
import '../core/errors.dart';

import 'package:drift/drift.dart';

import '../core/crypto/key_vault.dart';
import '../core/crypto/master_key.dart';
import '../core/time.dart';
import '../core/uuid.dart';
import 'account_dao.dart';
import 'checklist_dao.dart';
import 'forecast_dao.dart';
import 'member_dao.dart';
import 'note_dao.dart';
import 'vault_member_dao.dart';
import 'entities.dart';
import 'forget_dao.dart';
import 'health_dao.dart';
import 'item_dao.dart';
import 'place_fav_dao.dart';
import 'platform_db.dart';
import 'row_store.dart';
import 'schedule_dao.dart';
import 'sync_dao.dart';
import 'trash_dao.dart';
import 'vault_dao.dart';
import 'tables.dart';

part 'app_db.g.dart';

@DriftDatabase(
  tables: [Records, MetaEntries, ExportLogs, ConflictSnapshots, ForgetNotes],
  daos: [LedgerDao, SyncDao, ItemDao, AccountDao, TrashDao, VaultDao, ScheduleDao, HealthDao, ForgetDao, PlaceFavDao, ChecklistDao, NoteDao, VaultMemberDao, ForecastDao],
)
class AppDb extends _$AppDb {
  AppDb() : super(_open()) {
    _mk = MasterKeyService(PlatformKeyVault());
  }

  AppDb.test(super.e, {MasterKeyService? masterKey}) {
    _mk = masterKey ?? MasterKeyService(MemoryKeyVault(),
        argon2Memory: kTestArgon2MemoryKiB, argon2Iters: 1, argon2Par: 1);
  }

  /// 测试注入用的轻量 Argon2 内存参数（生产参数见 config kArgon2MemoryKiB）
  static const kTestArgon2MemoryKiB = 16 * 1024;

  late final MasterKeyService _mk;

  /// 主密钥服务（单例随 db；providers 与测试共用同一实例——
  /// MasterKeyService 持内存态 DEK，多实例=状态分裂，历史踩坑实录）
  MasterKeyService get masterKey => _mk;

  RowStore? _rowStore;

  /// 加密行存（H2）：首次访问惰性构造（db ← row_store 同库循环 import 可控）
  RowStore get rs => _rowStore ??= RowStore(this, _mk);

  /// 记账成员 DAO（2026-12-06）：纯 RowStore 型（不依赖 drift 表 accessor
  /// 机制——members 是 records 的逻辑表）——手工惰性挂载
  MemberDao? _memberDao;
  MemberDao get memberDao => _memberDao ??= MemberDao(this);

  @override
  int get schemaVersion => 13;

  /// v8 及之前的业务表（7 张明文列表）→ v9 records 单表化（H2 at-rest）。
  /// 列名清单 = v8 物理列（snake_case，与 wire 契约一致）。
  static const _legacyTables = <String, List<String>>{
    'books': [
      'uuid', 'owner_id', 'created_at', 'updated_at', 'deleted',
      'name', 'currency', 'note',
    ],
    'categories': [
      'uuid', 'owner_id', 'created_at', 'updated_at', 'deleted',
      'parent_uuid', 'name', 'kind', 'sort_order', 'icon',
    ],
    'transactions': [
      'uuid', 'owner_id', 'created_at', 'updated_at', 'deleted',
      'book_uuid', 'category_uuid', 'kind', 'amount', 'currency', 'note',
      'tags', 'occurred_at', 'account_uuid', 'transfer_to_account_uuid',
      'transfer_to_amount', 'transfer_rate_x10000',
    ],
    'items': [
      'uuid', 'owner_id', 'created_at', 'updated_at', 'deleted',
      'kind', 'name', 'category_uuid', 'status', 'quantity', 'return_days',
      'tags', 'note', 'acquired_date', 'price_cents', 'location_room',
      'location_spot', 'warranty_until', 'photo_meta', 'issuer', 'valid_until',
      'auto_renew', 'balance_cents', 'website', 'account_ref',
    ],
    'item_events': [
      'uuid', 'owner_id', 'created_at', 'updated_at', 'deleted',
      'item_uuid', 'event_type', 'counterparty', 'event_date',
      'expected_return_date', 'note',
    ],
    'item_categories': [
      'uuid', 'owner_id', 'created_at', 'updated_at', 'deleted',
      'kind', 'parent_uuid', 'name', 'sort_order', 'icon',
    ],
    'accounts': [
      'uuid', 'owner_id', 'created_at', 'updated_at', 'deleted',
      'name', 'kind', 'currency', 'institution', 'sort_order', 'note',
    ],
  };

  /// 旧结构中的 bool 列（SQLite 存 0/1；其余 int 列保持 int）
  static const _boolColumns = {'deleted', 'auto_renew'};

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, from, to) async {
          // 降级防护（Q2 质量债 2026-10-02 实测实锚）：drift 对 user_version
          // 高于 App 期望的行为是「静默放行 + onUpgrade(from>to) 空跑 + 把
          // user_version 倒写回旧值」——为将来重装新版埋重复迁移雷（雷形：
          // 新版重开触发 v(n-1)→v(n) 二次迁移，ALTER 重复列直接崩）。本拦截
          // 在 drift 改写 user_version **之前**抛出：打开失败但库版本号原样
          // 保持——用户重装新版即无损恢复（演练见 migration_rollback_test）。
          if (from > to) {
            throw StateError('数据库来自更新版本（v$from），本应用仅支持到 '
                'v$to——数据未改动，请安装新版应用后再打开');
          }
          if (from == 1) {
            await m.createTable(metaEntries);
          }
          if (from < 3) {
            // v2 → v3+：物品域三表（v9 前旧结构，raw SQL 直建——v9 单表化只读它们）
            await customStatement(
                'CREATE TABLE IF NOT EXISTS items ("uuid" TEXT NOT NULL PRIMARY KEY, '
                '"owner_id" TEXT NOT NULL DEFAULT \'me\', "created_at" TEXT NOT NULL, '
                '"updated_at" TEXT NOT NULL, "deleted" INTEGER NOT NULL DEFAULT 0, '
                '"kind" TEXT NOT NULL, "name" TEXT NOT NULL, "category_uuid" TEXT NOT NULL, '
                '"status" TEXT NOT NULL DEFAULT \'in_place\', "quantity" INTEGER NOT NULL DEFAULT 1, '
                '"return_days" INTEGER, "tags" TEXT, "note" TEXT, "acquired_date" TEXT, '
                '"price_cents" INTEGER, "location_room" TEXT, "location_spot" TEXT, '
                '"warranty_until" TEXT, "photo_meta" TEXT, "issuer" TEXT, '
                '"valid_until" TEXT, "auto_renew" INTEGER NOT NULL DEFAULT 0, '
                '"balance_cents" INTEGER, "website" TEXT, "account_ref" TEXT)');
            await customStatement(
                'CREATE TABLE IF NOT EXISTS item_events ("uuid" TEXT NOT NULL PRIMARY KEY, '
                '"owner_id" TEXT NOT NULL DEFAULT \'me\', "created_at" TEXT NOT NULL, '
                '"updated_at" TEXT NOT NULL, "deleted" INTEGER NOT NULL DEFAULT 0, '
                '"item_uuid" TEXT NOT NULL, "event_type" TEXT NOT NULL, "counterparty" TEXT, '
                '"event_date" TEXT NOT NULL, "expected_return_date" TEXT, "note" TEXT)');
            await customStatement(
                'CREATE TABLE IF NOT EXISTS item_categories ("uuid" TEXT NOT NULL PRIMARY KEY, '
                '"owner_id" TEXT NOT NULL DEFAULT \'me\', "created_at" TEXT NOT NULL, '
                '"updated_at" TEXT NOT NULL, "deleted" INTEGER NOT NULL DEFAULT 0, '
                '"kind" TEXT NOT NULL, "parent_uuid" TEXT, "name" TEXT NOT NULL, '
                '"sort_order" INTEGER NOT NULL DEFAULT 0, "icon" TEXT)');
          }
          if (from == 3) {
            await customStatement('ALTER TABLE items ADD COLUMN website TEXT');
            await customStatement('ALTER TABLE items ADD COLUMN account_ref TEXT');
          }
          if (from < 5) {
            await customStatement(
                'CREATE TABLE IF NOT EXISTS accounts ("uuid" TEXT NOT NULL PRIMARY KEY, '
                '"owner_id" TEXT NOT NULL DEFAULT \'me\', "created_at" TEXT NOT NULL, '
                '"updated_at" TEXT NOT NULL, "deleted" INTEGER NOT NULL DEFAULT 0, '
                '"name" TEXT NOT NULL, "kind" TEXT NOT NULL, '
                '"currency" TEXT NOT NULL DEFAULT \'CNY\', "institution" TEXT, '
                '"sort_order" INTEGER NOT NULL DEFAULT 0, "note" TEXT)');
            await customStatement(
                'ALTER TABLE transactions ADD COLUMN account_uuid TEXT');
          }
          if (from == 6) {
            await customStatement('DROP TABLE IF EXISTS exchange_pairs');
          }
          if (from < 7) {
            await customStatement(
                'ALTER TABLE transactions ADD COLUMN transfer_to_account_uuid TEXT');
            await customStatement(
                'ALTER TABLE transactions ADD COLUMN transfer_to_amount INTEGER');
            await customStatement(
                'ALTER TABLE transactions ADD COLUMN transfer_rate_x10000 INTEGER');
          }
          if (from < 8) {
            await m.createTable(exportLogs);
          }
          if (from < 9) {
            // v8 → v9（H2 at-rest 单表化）：
            // ① 强制全量备份（明文 JSON 入 meta，回滚演练用）
            // ② 7 张旧表逐行 → records（payload=明文 JSON；at-rest 加密在密钥事件后
            //    由 RowStore.ensureAtRestEncrypted 统一转换——结构迁移不需要密钥）
            // ③ DROP 旧表 + pending_vacuum 标记（VACUUM 不能在迁移事务里跑）
            await m.createTable(records);
            await customStatement(
                'CREATE INDEX IF NOT EXISTS idx_records_sync ON records ("table", "updated_at")');
            final backup = <String, dynamic>{};
            for (final e in _legacyTables.entries) {
              final t = e.key;
              final exists = await customSelect(
                      'SELECT name FROM sqlite_master WHERE type=\'table\' AND name=?',
                      variables: [Variable.withString(t)])
                  .get();
              if (exists.isEmpty) continue;
              final rows = await customSelect('SELECT * FROM "$t"').get();
              final list = <Map<String, Object?>>[];
              for (final r in rows) {
                final colMap = Map<String, Object?>.from(r.data);
                final wire = <String, Object?>{
                  for (final c in e.value)
                    c: _boolColumns.contains(c)
                        ? ((colMap[c] as int?) == 1 ? true : false)
                        : colMap[c],
                };
                list.add(wire);
                await into(records).insert(RecordsCompanion.insert(
                      table: t,
                      uuid: wire['uuid'] as String,
                      createdAt: wire['created_at'] as String,
                      updatedAt: wire['updated_at'] as String,
                      ownerId: Value(wire['owner_id'] as String? ?? 'me'),
                      deleted: Value(wire['deleted'] as bool? ?? false),
                      payload: jsonEncode(wire),
                    ));
              }
              if (list.isNotEmpty) backup[t] = list;
            }
            if (backup.isNotEmpty) {
              await into(metaEntries).insertOnConflictUpdate(
                  MetaEntriesCompanion.insert(key: 'pre_v9_backup', value: Value(jsonEncode(backup))));
            }
            for (final t in _legacyTables.keys) {
              await customStatement('DROP TABLE IF EXISTS "$t"');
            }
            await customStatement(
                'INSERT OR REPLACE INTO meta_entries ("key","value") VALUES (\'pending_vacuum\',\'1\')');
          }
          if (from == 9) {
            // v9 → v10（家庭共享批4）：records 加 group_id 列（NULL=私有，老行零迁移）。
            // 仅 from==9 需要 ALTER：from<9 时 records 由上面分支新建（表定义已含
            // group_id，再 ALTER 会 duplicate column——2026-09-14 实锚）。
            // 共享行在同步 wire 上用 GDEK 转封；本地 at-rest 链不变（个人 DEK）。
            // 必须显式 NULL：drift 校验比对列约束文本，参考 schema 生成 "TEXT NULL"，
            // 裸 "TEXT" 会被判 schema mismatch（2026-09-14 实锚）。
            await customStatement('ALTER TABLE records ADD COLUMN group_id TEXT NULL');
          }
          if (from < 11) {
            // v10 → v11（Q1 质量债）：冲突快照表——LWW 覆盖前败者留档，30 天
            // 可找回；仅本机不同步（设计拍板 2026-10-02，见 tables.dart 注释）。
            // 纯新表，存量数据零迁移。
            await m.createTable(conflictSnapshots);
            await m.createIndex(idxConflictRow);
            await m.createIndex(idxConflictCaptured);
          }
          if (from < 12) {
            // v11 → v12（审查 CR-A4-006）：records 加 group_id 索引——组行查询
            // （bumpGroupRows 轮换重推等 `group_id IS NOT NULL` 取行）不再全表扫描。
            // 纯新增索引，存量数据零迁移；from<9 时 records 刚由上方分支新建，
            // 同样走此分支（m.createTable 不建声明索引）。
            await m.createIndex(idxRecordsGroup);
          }
          if (from < 13) {
            // v12 → v13（v1.3 N1 健忘事务）：独立物理表——仅本机速记域，刻意
            // 不入 records 路由（结构性隔离：同步/备份/导出通道物理不可达，
            // 见 tables.dart ForgetNotes 注释）。纯新增表，存量数据零迁移。
            await m.createTable(forgetNotes);
          }
        },
        beforeOpen: (details) async {
          // 审查 CR-A4-010：原为无条件 `foreign_keys = OFF`（全局静默禁用约束）；
          // 当前无外键表故零行为差异，改显式 ON 防未来加 FK 表时约束被禁用。
          await customStatement('PRAGMA foreign_keys = ON');
          // v9 迁移后置 VACUUM（事务外；web/wasm 均支持）
          final pending = await customSelect(
              'SELECT value FROM meta_entries WHERE "key" = \'pending_vacuum\'').get();
          if (pending.isNotEmpty) {
            await customStatement('VACUUM');
            await customStatement('DELETE FROM meta_entries WHERE "key" = \'pending_vacuum\'');
          }
          // pre_v9_backup 惰性清理（2026-12-06 深审批：v8→v9 全量明文快照
          // 永驻 meta 无清理策略——桌面/测试明文库下=全库明文常驻）。
          // **回滚窗口保留**（CI 实锚 at_rest_test AC⑤：迁移后首启必须
          // 保留备份供回滚）——首启（迁移+VACUUM 段）只挂标记，**二次
          // 启动**（无 pending_vacuum=迁移已收尾+完整使用周期无异常）才
          // 真删快照与标记。顺序：先查上轮标记（删），本轮再挂新（下轮删）。
          final purgeFlag = await customSelect(
              'SELECT value FROM meta_entries WHERE "key" = \'pending_purge_pre_v9_backup\'').get();
          if (purgeFlag.isNotEmpty) {
            await customStatement('DELETE FROM meta_entries WHERE "key" = \'pre_v9_backup\'');
            await customStatement('DELETE FROM meta_entries WHERE "key" = \'pending_purge_pre_v9_backup\'');
          }
          if (pending.isNotEmpty) {
            await customStatement(
                'INSERT OR REPLACE INTO meta_entries ("key","value") VALUES (\'pending_purge_pre_v9_backup\',\'1\')');
          }
          // 种子播种不在此时做：此刻 meta 里的 ui_locale 可能尚未写入/恢复，
          // 语言相关的种子（账本/分类名）会播错套（2026-09-01 实锤：beforeOpen 播中文、
          // 用户手选英文后无法重播）。播种移至 main() 语言恢复完成后。
        },
      );

  /// 平台库打开经 `platform_db.dart` 条件导出（io/web/stub）：
  /// - Android：DBK + CipherMigrator + PRAGMA key（S3MC 全库加密）；
  /// - 桌面/测试：drift 默认（明文，非发布形态）；
  /// - Web：OPFS/IndexedDB（sqlite3.wasm + drift_worker.js 由 app/web/ 提供）。
  /// 2026-10-04 接线修复：直连默认打开会绕过全库加密（审查 CR-A4-001），
  /// 由 `at_rest_wiring_test.dart` 锁死本接线。
  static QueryExecutor _open() => openLocalDatabase();

  // ---------- 本地 meta KV（同步配置与状态；非业务数据，不参与同步） ----------

  Future<String?> getMeta(String key) async {
    final row = await (select(metaEntries)..where((m) => m.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> setMeta(String key, String? value) async {
    await into(metaEntries)
        .insertOnConflictUpdate(MetaEntriesCompanion.insert(key: key, value: Value(value)));
  }
}

/// 记账域 DAO（H2 单表化：读写经 RowStore，方法签名与 v8 一致——UI 零改动）。
/// SQL 仅过滤白名单列（deleted）；业务过滤/排序在内存做。
@DriftAccessor(tables: [Records])
class LedgerDao extends DatabaseAccessor<AppDb> with _$LedgerDaoMixin {
  LedgerDao(super.attachedDatabase);

  RowStore get _rs => attachedDatabase.rs;

  static const _kinds = {'expense', 'income'};

  // ---------- 交易 ----------

  /// 返回新行 uuid（2026-09-18 一致性批：与 insertItem/insertEntry 等对齐，
  /// 此前返回 void——测试/调用方要 uuid 只能回读，pitfalls §二.6 实锚）
  Future<String> insertTransaction({
    required String bookUuid,
    required String categoryUuid,
    required String kind, // 'expense' | 'income'
    required int amount, // 分，恒为正
    String? note,
    String? tags,
    required DateTime occurredAt,
    String? accountUuid,
    String? currency,
    String? memberUuid,
  }) async {
    // 防御校验：UI 有校验，但 CSV 导入等入口会直接调 DAO
    if (!_kinds.contains(kind)) {
      throw AppException('txn_kind_invalid', field: 'kind');
    }
    if (amount <= 0) {
      throw AppException('txn_amount_positive_int', field: 'amount');
    }
    if (bookUuid.isEmpty || categoryUuid.isEmpty) {
      throw AppException('txn_ref_missing');
    }
    final now = nowUtcIso();
    final e = TransactionEntry(
      uuid: newUuid(),
      createdAt: now,
      updatedAt: now,
      bookUuid: bookUuid,
      categoryUuid: categoryUuid,
      kind: kind,
      amount: amount,
      note: note,
      tags: tags,
      accountUuid: accountUuid,
      currency: currency ?? 'CNY',
      occurredAt: toUtcIso(occurredAt),
      memberUuid: memberUuid,
    );
    await _rs.put('transactions', e.toWire());
    // 家庭共享动态入组：unify U1a 起由 RowStore.put 的 scope 钩子统一处理
    /// （share_scope 配置=唯一事实源；分类/账户连带并入在钩子内）——旧「读账本
    /// 行标记打组」钩子退役。
    return e.uuid;
  }

  /// 软删除：deleted=1 且刷新 updated_at（同步靠它感知删除）
  Future<void> softDeleteTransaction(String uuid) =>
      _rs.touchDeleted('transactions', uuid, true, nowUtcIso());

  /// 撤销软删：deleted=0 并刷新 updated_at
  Future<void> restoreTransaction(String uuid) =>
      _rs.touchDeleted('transactions', uuid, false, nowUtcIso());

  /// 流水行数变更流（审查 CR-B8-004：轻量触发器——旧 tick 为拿长度而全量
  /// 加载并解密全部交易；这里只走 SQL count，不触业务密文解密）。
  /// 语义与原 tick 一致：行数变化（增/删）触发；纯编辑不变更行数。
  Stream<int> watchTxnCount() {
    final cnt = records.uuid.count();
    final q = selectOnly(records)
      ..addColumns([cnt])
      ..where(records.table.equals('transactions') & records.deleted.equals(false));
    return q.watch().map((rows) => rows.isEmpty ? 0 : (rows.first.read(cnt) ?? 0));
  }

  /// 未删除的交易，新→旧；bookUuid 为空 = 不过滤（全部账本）。
  /// 明细显示**全部**流水（会计级对账，2026-09-03 项目决策）。
  Stream<List<TransactionEntry>> watchTransactions({String? bookUuid}) {
    return _rs.watch('transactions').map((rows) {
      final list = [
        for (final j in rows)
          if (bookUuid == null || j['book_uuid'] == bookUuid) TransactionEntry.fromWire(j),
      ]..sort((a, b) {
          final c = b.occurredAt.compareTo(a.occurredAt);
          return c != 0 ? c : b.createdAt.compareTo(a.createdAt);
        });
      return list;
    });
  }

  Future<List<TransactionEntry>> _monthRows(String monthKey, {String? bookUuid}) async {
    final parts = monthKey.split('-');
    final year = int.parse(parts[0]);
    final month = int.parse(parts[1]);
    final startLocal = DateTime(year, month, 1);
    final endLocal = (month == 12) ? DateTime(year + 1, 1, 1) : DateTime(year, month + 1, 1);
    final startUtc = toUtcIso(startLocal.toUtc());
    final endUtc = toUtcIso(endLocal.toUtc());
    final rows = await _rs.scan('transactions');
    return [
      for (final j in rows)
        if (j['deleted'] != true &&
            (bookUuid == null || j['book_uuid'] == bookUuid))
          TransactionEntry.fromWire(j)
    ].where((t) =>
        t.occurredAt.compareTo(startUtc) >= 0 && t.occurredAt.compareTo(endUtc) < 0).toList();
  }

  /// 指定本地月份各 kind 合计（分）
  Future<Map<String, int>> monthTotals(String monthKey, {String? bookUuid}) async {
    final rows = await _monthRows(monthKey, bookUuid: bookUuid);
    final totals = <String, int>{'expense': 0, 'income': 0};
    for (final r in rows) {
      // 审查 CR-A3-009：只计 expense/income——原实现把 adjust/transfer 也列入
      // map（语义随数据漂移；调用方虽只取两键，仍显式收口）
      if (r.kind == 'expense' || r.kind == 'income') {
        totals[r.kind] = (totals[r.kind] ?? 0) + r.amount;
      }
    }
    return totals;
  }

  /// 月内按币种分组的收支合计（多币种不允许混合相加——各行以本币计）
  Future<List<({String currency, int expense, int income})>> monthTotalsByCurrency(
      String monthKey, {String? bookUuid}) async {
    final rows = await _monthRows(monthKey, bookUuid: bookUuid);
    final m = <String, ({int expense, int income})>{};
    for (final r in rows) {
      final cur = r.currency;
      final e = m[cur] ?? (expense: 0, income: 0);
      m[cur] = (
        expense: e.expense + (r.kind == 'expense' ? r.amount : 0),
        income: e.income + (r.kind == 'income' ? r.amount : 0),
      );
    }
    final list = [
      for (final e in m.entries) (currency: e.key, expense: e.value.expense, income: e.value.income)
    ]..sort((a, b) => a.currency.compareTo(b.currency));
    return list;
  }

  /// 月内各分类合计（uuid -> 分），默认统计支出
  Future<Map<String, int>> monthCategoryTotals(String monthKey,
      {String? bookUuid, String kind = 'expense'}) async {
    final rows = await _monthRows(monthKey, bookUuid: bookUuid);
    final m = <String, int>{};
    for (final r in rows) {
      if (r.kind != kind) continue;
      m[r.categoryUuid] = (m[r.categoryUuid] ?? 0) + r.amount;
    }
    return m;
  }

  /// 近 n 月趋势（旧→新）：(monthKey, expense, income)
  /// CR-A3-005：单次全表扫描按 occurred_at 本地月分桶（旧实现逐月 scan——
  /// 6 月趋势=6 轮全表解密+过滤）
  Future<List<(String, int, int)>> monthTrend(String endMonthKey, int n,
      {String? bookUuid}) async {
    final keys = recentMonthKeys(endMonthKey, n);
    final wanted = keys.toSet();
    final agg = <String, ({int expense, int income})>{};
    final rows = await _rs.scan('transactions');
    for (final j in rows) {
      if (j['deleted'] == true) continue;
      if (bookUuid != null && j['book_uuid'] != bookUuid) continue;
      final kind = j['kind'] as String?;
      if (kind != 'expense' && kind != 'income') continue;
      final k = localYm(j['occurred_at'] as String);
      if (!wanted.contains(k)) continue;
      final amount = (j['amount'] as num).toInt();
      final cur = agg[k] ?? (expense: 0, income: 0);
      agg[k] = kind == 'expense'
          ? (expense: cur.expense + amount, income: cur.income)
          : (expense: cur.expense, income: cur.income + amount);
    }
    return [
      for (final k in keys)
        (k, agg[k]?.expense ?? 0, agg[k]?.income ?? 0),
    ];
  }

  // ---------- 账本 / 分类（写） ----------

  Future<String> insertBook({required String name, String currency = 'CNY', String? note}) async {
    if (name.trim().isEmpty) throw AppException('book_name_empty', field: 'name');
    final now = nowUtcIso();
    final uuid = newUuid();
    await _rs.put('books', Book(
          uuid: uuid,
          createdAt: now,
          updatedAt: now,
          name: name,
          currency: currency,
          note: note,
        ).toWire());
    return uuid;
  }

  /// 重命名账本（验收批 2026-10-18：账本直达页此前无改名/删除——
  /// renameCategory 同款 LWW 全行写）
  Future<void> setBookStatus(String uuid, String status) async {
    final j = await _rs.byUuid('books', uuid);
    if (j == null) return;
    await _rs.put('books',
        {...j, 'status': status, 'updated_at': nowUtcIso()});
  }

  Future<void> renameBook(String uuid, String newName) async {
    final j = await _rs.byUuid('books', uuid);
    if (j == null) return;
    await _rs.put('books', {...j, 'name': newName, 'updated_at': nowUtcIso()});
  }

  /// 删除账本（软删行；**流水不删不迁**——会计准则不可无痕篡改：历史
  /// 流水留在「全部」格可见，格位随行消失；选中被删账本自动回落首个）
  Future<void> deleteBook(String uuid) =>
      _rs.touchDeleted('books', uuid, true, nowUtcIso());

  Future<String> insertCategory({
    required String name,
    required String kind,
    String? parentUuid,
    int sortOrder = 0,
  }) async {
    if (name.trim().isEmpty) throw AppException('cat_name_empty', field: 'name');
    if (!_kinds.contains(kind)) {
      throw AppException('cat_kind_invalid', field: 'kind');
    }
    final now = nowUtcIso();
    final uuid = newUuid();
    await _rs.put('categories', Category(
          uuid: uuid,
          createdAt: now,
          updatedAt: now,
          parentUuid: parentUuid,
          name: name,
          kind: kind,
          sortOrder: sortOrder,
        ).toWire());
    return uuid;
  }

  Future<void> renameCategory(String uuid, String newName) async {
    final j = await _rs.byUuid('categories', uuid);
    if (j == null) return;
    await _rs.put('categories', {...j, 'name': newName, 'updated_at': nowUtcIso()});
  }

  /// 停用（软删，不物理删；仅本行，子分类不级联）
  Future<void> disableCategory(String uuid) =>
      _rs.touchDeleted('categories', uuid, true, nowUtcIso());

  // ---------- 账本 / 分类（读） ----------

  Stream<List<Book>> watchBooks() {
    return _rs.watch('books').map((rows) {
      final list = rows.map(Book.fromWire).toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      return list;
    });
  }

  Future<Book?> defaultBook() async {
    final rows = await _rs.scan('books');
    final live = rows.where((b) => b['deleted'] != true).toList()
      ..sort((a, b) =>
          (a['created_at'] as String).compareTo(b['created_at'] as String));
    return live.isEmpty ? null : Book.fromWire(live.first);
  }

  Stream<List<Category>> watchCategories() {
    return _rs.watch('categories').map((rows) {
      final list = rows.map(Category.fromWire).toList()
        ..sort((a, b) {
          final c = a.sortOrder.compareTo(b.sortOrder);
          return c != 0 ? c : a.createdAt.compareTo(b.createdAt);
        });
      return list;
    });
  }
}
