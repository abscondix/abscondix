import 'package:abscondix/data/app_db.dart';
import 'helpers.dart';
import 'package:abscondix/data/seed.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// 预置数据语言重置（2026-09-01 负责人需求）：保守规则——未改名的种子重写、
/// 改名跳过、软删不复活、缺失补播、用户自建不碰。
void main() {
  late AppDb db;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
    await seedIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    await seedItemsIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
  });

  tearDown(() async {
    await db.close();
  });

  test('zh→en：未改名的种子全部重写为英文', () async {
    final res = await resetSeedLang(db, 'en', catalog: loadTestSeedCatalog());
    expect(res.itemCategories, 12, reason: '全部种子未改名');
    expect(res.categories, 59); // v3 目录
    expect(res.books, 1);
    final cats = await db.itemDao.watchItemCategories().first;
    expect(cats.map((c) => c.name), containsAll(['Electronics', 'Membership']));
    final book = await db.ledgerDao.defaultBook();
    expect(book!.name, 'Personal');
  });

  test('用户改过名的种子跳过；软删的不复活；缺失的补播', () async {
    // 改名一个种子
    await db.itemDao.renameItemCategory('seed-icat-p-01', '我的数码');
    // 软删一个种子
    await db.itemDao.disableItemCategory('seed-icat-p-02');
    // 物理删除一个种子行（模拟从未播过）
    await db.customStatement(
        "DELETE FROM records WHERE \"table\" = 'item_categories' AND uuid = 'seed-icat-v-01'");

    final res = await resetSeedLang(db, 'en', catalog: loadTestSeedCatalog());
    final cats = await db.itemDao.watchItemCategories().first;
    final byUuid = {for (final c in cats) c.uuid: c};
    expect(byUuid['seed-icat-p-01']!.name, '我的数码', reason: '改名的不动');
    expect(byUuid.containsKey('seed-icat-p-02'), isFalse, reason: '软删不复活');
    expect(byUuid['seed-icat-v-01']!.name, 'Membership', reason: '缺失补播英文');
    expect(res.itemCategories, 10,
        reason: '在库未改名 9 重写 + 补播 1（改名1与软删1不计，物理删的不在库）');
  });

  test('用户自建的分类不受影响', () async {
    await db.itemDao.insertItemCategory(kind: 'physical', name: '游戏机');
    await resetSeedLang(db, 'en', catalog: loadTestSeedCatalog());
    final cats = await db.itemDao.watchItemCategories().first;
    expect(cats.where((c) => c.name == '游戏机').length, 1);
    expect(cats.length, 13, reason: '12 种子 + 1 自建');
  });

  test('en→zh 反向重置（往返一致）', () async {
    await resetSeedLang(db, 'en', catalog: loadTestSeedCatalog());
    final res = await resetSeedLang(db, 'zh', catalog: loadTestSeedCatalog());
    expect(res.itemCategories, 12);
    final cats = await db.itemDao.watchItemCategories().first;
    expect(cats.map((c) => c.name), containsAll(['电子设备', '会员']));
  });
}
