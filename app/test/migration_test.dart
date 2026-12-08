import 'package:abscondix/data/app_db.dart';
import 'helpers.dart';
import 'package:abscondix/data/seed.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v4.dart' as v4;
import 'generated/schema_v6.dart' as v6;
import 'generated/schema_v7.dart' as v7;
import 'generated/schema_v9.dart' as v9;
import 'generated/schema_v11.dart' as v11;
import 'generated/schema_v12.dart' as v12;

/// 改表纪律：迁移必须配测试（v1→v2 数据不丢）。
/// v1→v2 仅新增本地 meta 表，业务三表不动——重点验证业务数据原样保留。
void main() {
  late SchemaVerifier verifier;

  setUp(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  test('v1 → v2：业务数据完整保留，meta 表可用', () async {
    final schema = await verifier.schemaAt(1);

    // 用 v1 视角插一笔交易（含被软删的），代表真实用户库
    // 注意：drift 物理列名为 snake_case（ownerId → owner_id）
    final oldDb = v1.DatabaseAtV1(schema.newConnection());
    const t = '2026-08-21T12:00:00.000000Z';
    await oldDb.customStatement(
      "INSERT INTO transactions "
      "(uuid, owner_id, created_at, updated_at, deleted, book_uuid, category_uuid, kind, amount, occurred_at) VALUES "
      "('mig-tx-1','me','$t','$t',0,'seed-book-daily-0001','sc2-e-survival-food','expense',1234,'$t'),"
      "('mig-tx-2','me','$t','$t',1,'seed-book-daily-0001','sc2-e-survival-food','expense',5678,'$t')",
    );
    await oldDb.close();

    // 真实 AppDb（v2）打开同一底层数据库 → 触发迁移
    final db = AppDb.test(schema.newConnection());
    await seedIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    await seedItemsIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    await verifier.migrateAndValidate(db, db.schemaVersion);

    // 业务数据仍在（含软删行）
    final txns = await scanTxns(db);
    expect(txns.length, 2, reason: '两笔交易都还在');
    expect(txns.firstWhere((t) => t.uuid == 'mig-tx-2').deleted, true);
    expect(txns.firstWhere((t) => t.uuid == 'mig-tx-1').amount, 1234);

    // meta 表已存在且可用（当前 AppDb 侧 Companion 正常——app_db.g.dart 生成）
    await db
        .into(db.metaEntries)
        .insert(MetaEntriesCompanion.insert(key: 'probe', value: const Value('ok')));
    final meta =
        await (db.select(db.metaEntries)..where((m) => m.key.equals('probe'))).getSingle();
    expect(meta.value, 'ok');
    await db.close();
  });

  test('v2 全新库：直接建表 + seed 正常（不走迁移分支）', () async {
    final db = AppDb.test(NativeDatabase.memory());
    await seedIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    await seedItemsIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    final book = await db.ledgerDao.defaultBook();
    expect(book, isNotNull, reason: 'seed 正常执行');
    final cats = await db.ledgerDao.watchCategories().first;
    expect(cats.length, 59); // 2026-12-08 v3 目录（+9 二级）
    await db.close();
  });

  test('v4 → v5：交易数据保留 + accounts 表可用 + account_uuid 列就位', () async {
    final schema = await verifier.schemaAt(4);
    // v4 视角插一笔交易（schemaAt 建的是空库；用 v4 生成类——当前 AppDb 是 v9
    // 会立刻单表化迁移掉旧表）
    final oldDb = v4.DatabaseAtV4(schema.newConnection());
    const t = '2026-09-02T12:00:00.000000Z';
    await oldDb.customStatement(
      "INSERT INTO transactions "
      "(uuid, owner_id, created_at, updated_at, deleted, book_uuid, category_uuid, kind, amount, occurred_at) VALUES "
      "('mig5-tx-1','me','$t','$t',0,'seed-book-daily-0001','sc2-e-survival-food','expense',2345,'$t')",
    );
    await oldDb.close();
    const firstUuid = 'mig5-tx-1';

    final db = AppDb.test(schema.newConnection());
    await verifier.migrateAndValidate(db, db.schemaVersion);

    // 既有交易仍在
    final txns = await scanTxns(db);
    expect(txns, isNotEmpty, reason: 'v4 交易保留');

    // 新列可用：把首笔交易挂到新账户
    final accUuid = await db.accountDao
        .insertAccount(name: '迁移验证账户', kind: 'savings', currency: 'CNY');
    {
      final j = await db.rs.byUuid('transactions', firstUuid);
      await db.rs.put('transactions', {...j!, 'account_uuid': accUuid, 'updated_at': j['updated_at'] as String});
    }
    final balance = await db.accountDao.watchBalance(accUuid).first;
    expect(balance, -txns.first.amount, reason: '挂账后余额=该笔支出为负');

    // accounts CRUD 可用
    expect((await db.accountDao.watchAccounts().first).length, 1);
    await db.close();
  });

  test('v6 → v7：exchange_pairs 表移除 + 数据保留（CR-A4-011）', () async {
    final schema = await verifier.schemaAt(6);
    final oldDb = v6.DatabaseAtV6(schema.newConnection());
    const t = '2026-09-10T12:00:00.000000Z';
    // v6 库应存在 exchange_pairs（v6→v7 的 DROP 分支从未被测试覆盖）
    final before = await oldDb
        .customSelect("SELECT name FROM sqlite_master WHERE type='table' AND name='exchange_pairs'")
        .get();
    expect(before, isNotEmpty, reason: 'v6 快照应含 exchange_pairs');
    await oldDb.customStatement(
      "INSERT INTO transactions "
      "(uuid, owner_id, created_at, updated_at, deleted, book_uuid, category_uuid, kind, amount, occurred_at) VALUES "
      "('mig7-tx-1','me','$t','$t',0,'seed-book-daily-0001','sc2-e-survival-food','expense',4321,'$t')",
    );
    await oldDb.close();

    final db = AppDb.test(schema.newConnection());
    await verifier.migrateAndValidate(db, db.schemaVersion);

    // 旧表已 DROP（from==6 分支）
    final gone = await db
        .customSelect("SELECT name FROM sqlite_master WHERE type='table' AND name='exchange_pairs'")
        .get();
    expect(gone, isEmpty, reason: 'v6→v7 应删除 exchange_pairs');
    // 业务数据保留（v9 单表化后仍在 records 内）
    final txns = await scanTxns(db);
    expect(txns.length, 1, reason: 'v6 交易保留');
    expect(txns.first.amount, 4321);
    await db.close();
  });

  test('v7 → v8：业务数据保留 + export_logs 表可用（P2.5 S1.2 审计）', () async {
    final schema = await verifier.schemaAt(7);
    final oldDb = v7.DatabaseAtV7(schema.newConnection());
    const t = '2026-09-06T12:00:00.000000Z';
    await oldDb.customStatement(
      "INSERT INTO transactions "
      "(uuid, owner_id, created_at, updated_at, deleted, book_uuid, category_uuid, kind, amount, occurred_at) VALUES "
      "('mig8-tx-1','me','$t','$t',0,'seed-book-daily-0001','sc2-e-survival-food','expense',1234,'$t')",
    );
    await oldDb.close();

    final db = AppDb.test(schema.newConnection());
    await verifier.migrateAndValidate(db, db.schemaVersion);

    // 既有数据保留
    final txns = await scanTxns(db);
    expect(txns, isNotEmpty, reason: 'v7 交易保留');

    // 新表可用：审计写入→读取→清除
    await db.customStatement(
      "INSERT INTO export_logs (uuid, outlet_id, domains, format, item_count, destination, created_at) VALUES "
      "('mig8-log-1','file_export','ledger','json',3,'browser_download','$t')",
    );
    final logs = await db.select(db.exportLogs).get();
    expect(logs.length, 1);
    expect(logs.single.format, 'json');
    await db.delete(db.exportLogs).go();
    expect(await db.select(db.exportLogs).get(), isEmpty);
    await db.close();
  });

  test('v9 → v10：records 数据保留 + group_id 列就位（NULL=私有，老行零迁移）', () async {
    final schema = await verifier.schemaAt(9);
    final oldDb = v9.DatabaseAtV9(schema.newConnection());
    const t = '2026-09-14T12:00:00.000000Z';
    await oldDb.customStatement(
      'INSERT INTO records ("table", uuid, owner_id, created_at, updated_at, deleted, payload) VALUES '
      "('transactions','mig10-tx-1','me','$t','$t',0,'{\"amount\":100}')",
    );
    await oldDb.close();

    final db = AppDb.test(schema.newConnection());
    await verifier.migrateAndValidate(db, db.schemaVersion);

    // 数据保留
    final row = await db.rs.byUuid('transactions', 'mig10-tx-1');
    expect(row, isNotNull, reason: 'v9 records 行保留');

    // group_id 列就位且老行为 NULL（私有）
    final cols = await db.customSelect('PRAGMA table_info(records)').get();
    expect(cols.map((r) => r.data['name']), contains('group_id'));
    final g = await db
        .customSelect("SELECT group_id FROM records WHERE uuid='mig10-tx-1'")
        .getSingle();
    expect(g.data['group_id'], isNull, reason: '老行 group_id 默认 NULL');
    await db.close();
  });

  test('v10 → v11：records 数据保留 + 冲突快照表就位（Q1 质量债）', () async {
    final schema = await verifier.schemaAt(10);
    // 用 v10 视角插一行 records（代表真实用户库）
    final oldDb = AppDb.test(schema.newConnection());
    const t = '2026-10-01T12:00:00.000000Z';
    await oldDb.rs.putCipher('items', 'mig11-it-1', t, t,
        payload: '{"name":"迁移验物","kind":"physical"}');
    await oldDb.close();

    final db = AppDb.test(schema.newConnection());
    await verifier.migrateAndValidate(db, db.schemaVersion);

    // 存量数据保留
    final row = await db.rs.byUuid('items', 'mig11-it-1');
    expect(row?['name'], '迁移验物', reason: 'v10 records 行保留');

    // 冲突快照表就位且为空
    expect(
        await db.customSelect('SELECT COUNT(*) c FROM conflict_snapshots')
            .getSingle()
            .then((r) => r.data['c']),
        0,
        reason: '新表空表');
    await db.close();
  });

  test('v11 → v12：records 数据保留 + group_id 索引就位（审查 CR-A4-006）', () async {
    final schema = await verifier.schemaAt(11);
    // 用 v11 视角插两行（组行 + 私有行），代表真实用户库
    final oldDb = v11.DatabaseAtV11(schema.newConnection());
    const t = '2026-10-04T12:00:00.000000Z';
    await oldDb.customStatement(
      'INSERT INTO records ("table", uuid, owner_id, created_at, updated_at, deleted, payload, group_id) VALUES '
      "('transactions','mig12-tx-1','me','$t','$t',0,'{\"amount\":100}','g-1'),"
      "('items','mig12-it-1','me','$t','$t',0,'{\"name\":\"私有物\"}',NULL)",
    );
    await oldDb.close();

    final db = AppDb.test(schema.newConnection());
    await verifier.migrateAndValidate(db, db.schemaVersion);

    // 存量数据保留（组行与私有行都在，语义不变）
    expect(await db.rs.byUuid('transactions', 'mig12-tx-1'), isNotNull,
        reason: '组行保留');
    expect((await db.rs.byUuid('items', 'mig12-it-1'))?['name'], '私有物',
        reason: '私有行保留');

    // 新索引就位（迁移路径）且列正确
    final idx = await db
        .customSelect(
            "SELECT name FROM sqlite_master WHERE type='index' AND name='idx_records_group'")
        .get();
    expect(idx.length, 1, reason: '迁移建 group 索引');
    final info = await db.customSelect('PRAGMA index_info(idx_records_group)').get();
    expect(info.map((r) => r.data['name']), contains('group_id'),
        reason: '索引列为 group_id');

    // 索引真实可用：覆盖型组行枚举（localGroupIds 形态）走索引。
    // 注：`SELECT * ... WHERE group_id IS NOT NULL`（bumpGroupRows 形态）在
    // SQLite 开区间估算下即便 ANALYZE 后也偏全表扫——故断言取覆盖形态
    // （2026-10-05 实测，见批报告）。
    final plan = await db
        .customSelect(
            'EXPLAIN QUERY PLAN SELECT group_id FROM records WHERE group_id IS NOT NULL')
        .get();
    final details = plan.map((r) => r.data['detail']).join(' ');
    expect(details, contains('idx_records_group'), reason: '组行枚举走索引：$details');

    // 组行查询结果正确（索引不改变语义）
    final groupRows = await db
        .customSelect('SELECT uuid FROM records WHERE group_id IS NOT NULL')
        .get();
    expect(groupRows.map((r) => r.data['uuid']), contains('mig12-tx-1'));
    await db.close();

    // 全新库路径：createAll 同样建索引（非迁移分支）
    final fresh = AppDb.test(NativeDatabase.memory());
    final freshIdx = await fresh
        .customSelect(
            "SELECT name FROM sqlite_master WHERE type='index' AND name='idx_records_group'")
        .get();
    expect(freshIdx.length, 1, reason: '全新库建索引');
    await fresh.close();
  });

  test('v12 → v13：存量数据保留 + forget_notes 表就位（v1.3 N1 健忘事务）', () async {
    final schema = await verifier.schemaAt(12);
    // v12 视角插一行代表真实用户库
    final oldDb = v12.DatabaseAtV12(schema.newConnection());
    const t = '2026-10-05T12:00:00.000000Z';
    await oldDb.customStatement(
      'INSERT INTO records ("table", uuid, owner_id, created_at, updated_at, deleted, payload, group_id) VALUES '
      "('transactions','mig13-tx-1','me','$t','$t',0,'{\"amount\":100}',NULL)",
    );
    await oldDb.close();

    final db = AppDb.test(schema.newConnection());
    // 漏建 forget_notes = migrateAndValidate 直接红（Schema does not match）
    await verifier.migrateAndValidate(db, db.schemaVersion);

    expect(await db.rs.byUuid('transactions', 'mig13-tx-1'), isNotNull,
        reason: '存量数据保留');
    // 行为级验证：新表可写可读
    final id = await db.forgetDao.add(
        content: '迁移后新记',
        expiresAt: DateTime.now().toUtc().add(const Duration(days: 1)));
    expect((await db.forgetDao.byUuid(id))?.content, '迁移后新记');
    await db.close();
  });
}
