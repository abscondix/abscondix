import 'package:abscondix/data/app_db.dart';
import 'helpers.dart';
import 'package:abscondix/data/seed.dart';
// drift import 已移除（新 schema 风格无 Companion，SQL 插入代替）
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';
import 'generated/schema_v2.dart' as v2;
import 'generated/schema_v3.dart' as v3;

/// 改表纪律：物品域迁移测试（v2→v4 直升 / v3→v4 加列）。
void main() {
  late SchemaVerifier verifier;

  setUp(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  Future<void> seedV2Db(v2.DatabaseAtV2 oldDb) async {
    const t = '2026-08-20T10:00:00.000000Z';
    await oldDb.customStatement(
      "INSERT INTO transactions (uuid, owner_id, created_at, updated_at, deleted, "
      "book_uuid, category_uuid, kind, amount, occurred_at) VALUES "
      "('mig2-tx-1','me','$t','$t',0,'seed-book-daily-0001','sc2-e-survival-food','expense',1234,'$t')"
    );
    // 新版 drift_dev schema 生成物不再提供 Companion，用 SQL 插入
    await oldDb.customStatement(
        "INSERT INTO meta_entries (key, value) VALUES ('probe', 'ok')");
    await oldDb.close();
  }

  test('v2 → v4 直升：既有数据保留，物品三表（含新列）可用且种子就位', () async {
    final schema = await verifier.schemaAt(2);
    await seedV2Db(v2.DatabaseAtV2(schema.newConnection()));

    final db = AppDb.test(schema.newConnection());
    await seedIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    await seedItemsIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    await verifier.migrateAndValidate(db, db.schemaVersion);

    expect((await scanTxns(db)).length, 1);
    expect(await db.getMeta('probe'), 'ok');
    expect((await db.itemDao.watchItemCategories().first).length, 12);
    // 新列（website/account_ref）直建即有
    final uuid = await db.itemDao.insertItem(
      kind: 'virtual',
      name: '爱奇艺年卡',
      categoryUuid: 'seed-icat-v-01',
      website: 'www.iqiyi.com',
      accountRef: '用户名xxx',
    );
    final item = (await db.itemDao.itemByUuid(uuid))!;
    expect(item.website, 'www.iqiyi.com');
    expect(item.accountRef, '用户名xxx');
    await db.close();
  });

  test('v3 → v4 加列：既有物品数据保留，新列默认 null', () async {
    final schema = await verifier.schemaAt(3);

    // v3 库：插一件物品（无 website 列）
    final oldDb = v3.DatabaseAtV3(schema.newConnection());
    const t = '2026-08-29T10:00:00.000000Z';
    await oldDb.customStatement(
      "INSERT INTO items (uuid, owner_id, created_at, updated_at, deleted, kind, name, category_uuid, status, quantity) VALUES "
      "('mig3-item-1','me','$t','$t',0,'physical','旧物品','seed-icat-p-01','in_place',1)"
    );
    await oldDb.close();

    final db = AppDb.test(schema.newConnection());
    await seedIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    await seedItemsIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    await verifier.migrateAndValidate(db, db.schemaVersion);

    final item = await db.itemDao.itemByUuid('mig3-item-1');
    expect(item, isNotNull, reason: 'v3 物品保留');
    expect(item!.name, '旧物品');
    expect(item.website, isNull, reason: '新列默认 null');
    expect(item.accountRef, isNull);
    await db.close();
  });
}
