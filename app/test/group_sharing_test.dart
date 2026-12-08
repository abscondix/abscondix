import 'dart:convert';

import 'package:cryptography/cryptography.dart' show SecretBoxAuthenticationError;
import 'package:abscondix/core/crypto/field_cipher.dart';
import 'package:abscondix/core/crypto/group_key.dart';
import 'package:abscondix/core/crypto/key_vault.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/entities.dart' show TransactionEntry;
import 'package:abscondix/data/row_store.dart' show RowStore;
import 'package:abscondix/data/seed.dart';
import 'package:abscondix/data/share_scope.dart';
import 'package:abscondix/features/groups/group_key_store.dart';
import 'package:abscondix/features/groups/group_service.dart';
import 'package:abscondix/features/groups/group_sharing_service.dart';
import 'package:abscondix/features/sync/meta_keys.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

/// 批4 账本共享：组行 wire 用 GDEK 转封（push/pull）+ 共享/取消共享（墓碑+GC）。
void main() {
  late AppDb db;
  late GroupKeyStore keyStore;
  late GroupSharingService sharing;
  const gid = 'g_test01';
  late String gdek;

  Future<void> setup() async {
    db = AppDb.test(NativeDatabase.memory());
    await db.masterKey.setup('passphrase-123'); // DEK 就绪（at-rest/转封可用）
    await seedIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    keyStore = GroupKeyStore(MemoryKeyVault());
    gdek = GroupKeyService.generateGdekHex();
    await keyStore.put(gid, gdek);
    sharing = GroupSharingService(db, GroupService(db, db.masterKey), keyStore);
  }

  tearDown(() async => db.close());

  test('push 转封：组行 wire payload 用 GDEK 加密（个人 DEK 解不开）', () async {
    await setup();
    final book = (await db.ledgerDao.defaultBook())!;
    await sharing.shareBook(book.uuid, gid);

    final rows = await db.syncDao.dirtyCipherRows(null,
        tables: ['books'], groupCipher: (g) => keyStore.cipherFor(g));
    final row = rows.singleWhere((r) => r['id'] == book.uuid);
    expect(row['group_id'], gid);

    final gdekCipher = await GroupKeyService.cipherForGdekHex(gdek);
    final aad = FieldCipher.rowAad(row['table'] as String, row['id'] as String);
    final plain = await gdekCipher.open(row['payload'] as String, aad: aad) as Map;
    expect(plain['name'], book.name, reason: 'GDEK 可解出原业务字段');

    // 个人 DEK 解不开（证明确实换钥；AAD 一致下失败=密钥不符而非缺参）。
    // CR-C1-007：锚定认证失败类型（anything 会放行无关 TypeError/空指针）
    final personal = await db.rs.cipherOrNull();
    expect(() => personal!.open(row['payload'] as String, aad: aad),
        throwsA(isA<SecretBoxAuthenticationError>()));
  });

  test('pull 合并：GDEK 密文行落本地为个人 DEK 密文 + group_id 标记', () async {
    await setup();
    const t = '2026-09-14T10:00:00.000000Z';
    final gdekCipher = await GroupKeyService.cipherForGdekHex(gdek);
    final wirePlain = {
      'uuid': 'shared-book-1',
      'owner_id': 'u_owner',
      'created_at': t,
      'updated_at': t,
      'deleted': false,
      'name': '家庭账本',
      'currency': 'CNY',
      'note': null,
    };
    final wirePayload = await gdekCipher.seal(wirePlain,
        aad: FieldCipher.rowAad('books', 'shared-book-1'));

    final (merged, bad) = await db.syncDao.mergeCipherRows([
      {
        'table': 'books',
        'id': 'shared-book-1',
        'updated_at': t,
        'deleted': false,
        'payload': wirePayload,
        'group_id': gid,
      }
    ], groupCipher: (g) => keyStore.cipherFor(g));
    expect((merged, bad), (1, 0));

    // 本地读（个人 DEK 解）成功，且带 group_id
    final local = await db.rs.byUuid('books', 'shared-book-1');
    expect(local, isNotNull);
    expect(local!['name'], '家庭账本');
    expect(local['group_id'], gid);
  });

  test('无组密钥的组行：push 跳过（不上行）、pull 计入 bad（不污染）', () async {
    await setup();
    final book = (await db.ledgerDao.defaultBook())!;
    await sharing.shareBook(book.uuid, gid);
    // 解析器返回 null（未缓存）
    final rows = await db.syncDao.dirtyCipherRows(null,
        tables: ['books'], groupCipher: (g) async => null);
    expect(rows.where((r) => r['id'] == book.uuid), isEmpty);

    const t = '2026-09-14T10:00:00.000000Z';
    final (merged, bad) = await db.syncDao.mergeCipherRows([
      {
        'table': 'books',
        'id': 'x',
        'updated_at': t,
        'deleted': false,
        'payload': '{"ct":"cipher"}',
        'group_id': gid,
      }
    ], groupCipher: (g) async => null);
    expect(merged, 0);
    expect(bad, 1);
  });

  test('共享账本：book + 流水 + 引用分类打组标记；取消共享：清标记 + 墓碑 + GC', () async {
    await setup();
    final book = (await db.ledgerDao.defaultBook())!;
    final cat = (await db.ledgerDao.watchCategories().first).first.uuid;
    await db.ledgerDao.insertTransaction(
        bookUuid: book.uuid, categoryUuid: cat, kind: 'expense', amount: 500,
        occurredAt: DateTime.utc(2026, 9, 14));

    final shared = await sharing.shareBook(book.uuid, gid);
    expect(shared, greaterThanOrEqualTo(3), reason: 'book + 流水 + 分类');
    expect(await sharing.groupOfBook(book.uuid), gid);
    final txns = await db.rs.scan('transactions');
    expect(txns.single['group_id'], gid);
    final cats = await db.rs.scan('categories');
    expect(cats.firstWhere((c) => c['uuid'] == cat)['group_id'], gid);

    // 取消共享
    final unshared = await sharing.unshareBook(book.uuid);
    expect(unshared, greaterThanOrEqualTo(3));
    expect(await sharing.groupOfBook(book.uuid), isNull);
    expect((await db.rs.byUuid('books', book.uuid))!['group_id'], isNull);
    final catsAfter = await db.rs.scan('categories');
    expect(catsAfter.firstWhere((c) => c['uuid'] == cat)['group_id'], isNull,
        reason: '不再被共享流水引用的分类已 GC');

    // 墓碑队列：deleted=true + group_id，GDEK 可解
    final raw = await db.getMeta(kMetaGroupTombstones);
    expect(raw, isNotNull);
    final list = (jsonDecode(raw!) as List).cast<Map<String, dynamic>>();
    expect(list, isNotEmpty);
    final gdekCipher = await GroupKeyService.cipherForGdekHex(gdek);
    for (final e in list) {
      expect(e['deleted'], true);
      expect(e['group_id'], gid);
      expect(
          await gdekCipher.open(e['payload'] as String,
              aad: FieldCipher.rowAad(
                  e['table'] as String, e['id'] as String)),
          isNotNull);
    }
  });

  test('新流水动态入组：向已共享账本记账 → 流水自动带组标记', () async {
    await setup();
    final book = (await db.ledgerDao.defaultBook())!;
    final cat = (await db.ledgerDao.watchCategories().first).first.uuid;
    await sharing.shareBook(book.uuid, gid);

    await db.ledgerDao.insertTransaction(
        bookUuid: book.uuid, categoryUuid: cat, kind: 'expense', amount: 777,
        occurredAt: DateTime.utc(2026, 9, 14));
    final txn = (await db.rs.scan('transactions')).single;
    expect(txn['amount'], 777);
    expect(txn['group_id'], gid, reason: '新流水自动入组');
  });

  test('TransactionEntry.fromWire 读 group_id（账本页家庭标识/分组依赖）', () {
    final e = TransactionEntry.fromWire({
      'uuid': 'x',
      'created_at': '2026-09-14T00:00:00.000000Z',
      'updated_at': '2026-09-14T00:00:00.000000Z',
      'deleted': false,
      'book_uuid': 'b',
      'category_uuid': 'c',
      'kind': 'expense',
      'amount': 1,
      'occurred_at': '2026-09-14T00:00:00.000000Z',
      'group_id': 'g1',
    });
    expect(e.groupId, 'g1');
    // 私有行（无 group_id）→ null
    final p = TransactionEntry.fromWire({
      'uuid': 'y',
      'created_at': '2026-09-14T00:00:00.000000Z',
      'updated_at': '2026-09-14T00:00:00.000000Z',
      'deleted': false,
      'book_uuid': 'b',
      'category_uuid': 'c',
      'kind': 'expense',
      'amount': 1,
      'occurred_at': '2026-09-14T00:00:00.000000Z',
    });
    expect(p.groupId, isNull);
  });

  test('整域共享（物品库）：全部物品行打组标记；取消共享清标记+墓碑', () async {
    await setup();
    await seedItemsIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());

    final n = await sharing.shareDomain('items', gid);
    expect(n, greaterThan(0));
    final scopes = await loadScopes(db.rs);
    expect(
        scopes.any((s) =>
            s.domain == 'items' &&
            s.level == kScopeLevelDomain &&
            s.group == gid),
        isTrue,
        reason: 'unify U1a：域共享落 scope 配置行');
    expect((await db.rs.scan('items')).every((r) => r['group_id'] == gid), isTrue);
    expect((await db.rs.scan('item_categories')).every((r) => r['group_id'] == gid), isTrue);

    final un = await sharing.unshareDomain('items');
    expect(un, greaterThan(0));
    expect(
        (await loadScopes(db.rs)).where((s) => s.domain == 'items'), isEmpty,
        reason: '取消共享=scope 墓碑');
    expect((await db.rs.scan('items')).every((r) => r['group_id'] == null), isTrue);
    expect(await db.getMeta(kMetaGroupTombstones), isNotNull);
  });

  test('单条共享（C3）：共享物品连带事件+分类；取消共享清标记+墓碑', () async {
    await setup();
    await seedItemsIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    final catUuid = (await db.rs.scan('item_categories')).first['uuid'] as String;
    final itemUuid = await db.itemDao
        .insertItem(name: '相机', kind: 'physical', categoryUuid: catUuid);
    await db.itemDao.insertItemEvent(
        itemUuid: itemUuid, eventType: 'note', eventDate: '2026-09-14', note: 'n');

    final n = await sharing.shareItem(itemUuid, gid);
    expect(n, greaterThanOrEqualTo(2), reason: '物品 + 事件（+ 分类）');
    expect(await sharing.groupOfItem(itemUuid), gid);
    expect((await db.rs.byUuid('items', itemUuid))!['group_id'], gid);
    final events = (await db.rs.scan('item_events'))
        .where((e) => e['item_uuid'] == itemUuid);
    expect(events.every((e) => e['group_id'] == gid), isTrue, reason: '事件随行入组');

    final un = await sharing.unshareItem(itemUuid);
    expect(un, greaterThanOrEqualTo(1));
    expect(await sharing.groupOfItem(itemUuid), isNull);
    expect(await db.getMeta(kMetaGroupTombstones), isNotNull);
  });

  test('单条共享（C3）：日程共享/取消共享', () async {
    await setup();
    final uuid = await db.scheduleDao.insertEntry(title: '家事', date: '2026-09-14');
    expect(await sharing.shareSchedule(uuid, gid), 1);
    expect(await sharing.groupOfSchedule(uuid), gid);
    expect(await sharing.unshareSchedule(uuid), 1);
    expect(await sharing.groupOfSchedule(uuid), isNull);
  });

  test('C2 按类别子树共享：子树内物品入组；取消共享清标记', () async {
    await setup();
    await seedItemsIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    final cat = (await db.rs.scan('item_categories')).first;
    final catUuid = cat['uuid'] as String;
    final itemUuid = await db.itemDao.insertItem(
        name: '类别物品', kind: cat['kind'] as String, categoryUuid: catUuid);

    final n = await sharing.shareItemCategory(catUuid, gid);
    expect(n, greaterThanOrEqualTo(2), reason: '分类 + 物品');
    expect(await sharing.groupOfItemCategory(catUuid), gid);
    expect((await db.rs.byUuid('items', itemUuid))!['group_id'], gid);

    final un = await sharing.unshareItemCategory(catUuid);
    expect(un, greaterThanOrEqualTo(1));
    expect(await sharing.groupOfItemCategory(catUuid), isNull);
    expect((await db.rs.byUuid('items', itemUuid))!['group_id'], isNull);
  });

  test('多组共享：同一行并入两组 → group_id 双组；push 按组展开两份', () async {
    await setup();
    await keyStore.put('g_second', GroupKeyService.generateGdekHex());
    final book = (await db.ledgerDao.defaultBook())!;
    await sharing.shareBook(book.uuid, gid);
    await sharing.shareBook(book.uuid, 'g_second');

    final row = (await db.rs.byUuid('books', book.uuid))!;
    expect(RowStore.splitGroups(row['group_id'] as String?).toSet(),
        {gid, 'g_second'});

    final rows = await db.syncDao.dirtyCipherRows(null,
        tables: ['books'], groupCipher: (g) => keyStore.cipherFor(g));
    final bookRows = rows.where((r) => r['id'] == book.uuid).toList();
    expect(bookRows.length, 2, reason: '按组展开两份 wire 行');
    expect(bookRows.map((r) => r['group_id']).toSet(), {gid, 'g_second'});
  });

  test('多组共享：pull 并入组归属（union）', () async {
    await setup();
    await keyStore.put('g_second', GroupKeyService.generateGdekHex());
    const t = '2026-09-14T10:00:00.000000Z';
    const plain = {
      'uuid': 'x1',
      'owner_id': 'u',
      'created_at': t,
      'updated_at': t,
      'deleted': false,
      'name': '书',
      'currency': 'CNY',
      'note': null,
    };
    final c1 = await keyStore.cipherFor(gid);
    await db.syncDao.mergeCipherRows([
      {
        'table': 'books',
        'id': 'x1',
        'updated_at': t,
        'deleted': false,
        'payload': await c1!.seal(plain),
        'group_id': gid,
      }
    ], groupCipher: (g) => keyStore.cipherFor(g));
    expect(RowStore.splitGroups((await db.rs.byUuid('books', 'x1'))!['group_id'] as String?),
        [gid]);

    final c2 = await keyStore.cipherFor('g_second');
    await db.syncDao.mergeCipherRows([
      {
        'table': 'books',
        'id': 'x1',
        'updated_at': t,
        'deleted': false,
        'payload': await c2!.seal(plain),
        'group_id': 'g_second',
      }
    ], groupCipher: (g) => keyStore.cipherFor(g));
    expect(
        RowStore.splitGroups(
            (await db.rs.byUuid('books', 'x1'))!['group_id'] as String?).toSet(),
        {gid, 'g_second'},
        reason: '同 id 自另一组到达 → 并入组归属');
  });

  // ---------- 审查 CR-B1-001/003 修复批（2026-10-04）：属主硬边界 + GC 组参数 ----------

  Future<void> putForeign(String table, String id,
      Map<String, Object?> fields) async {
    const t = '2026-09-14T10:00:00.000000Z';
    final c = await keyStore.cipherFor('g_other');
    await db.syncDao.mergeCipherRows([
      {
        'table': table,
        'id': id,
        'updated_at': t,
        'deleted': false,
        'payload': await c!.seal({
          'uuid': id,
          'owner_id': 'u_alice',
          'created_at': t,
          'updated_at': t,
          'deleted': false,
          ...fields,
        }),
        'group_id': 'g_other',
        'owner': 'u_alice',
      }
    ], groupCipher: (g) => keyStore.cipherFor(g));
  }

  test('属主边界（CR-B1-001）：他人共享行不可转共享/取消，自有行不受影响', () async {
    await setup();
    await keyStore.put('g_other', GroupKeyService.generateGdekHex());
    await putForeign('item_categories', 'fc1', {
      'name': '外来分类',
      'parent_uuid': null,
      'kind': 'physical',
      'sort_order': 0,
    });
    await putForeign('items', 'fi1', {
      'name': '外来物品',
      'category_uuid': 'fc1',
      'quantity': 1,
      'kind': 'physical',
    });
    const t = '2026-09-14T10:00:00.000000Z';
    await db.rs.put('items', {
      'uuid': 'mi1',
      'owner_id': 'me',
      'created_at': t,
      'updated_at': t,
      'deleted': false,
      'name': '自有物品',
      'category_uuid': null,
    });

    await sharing.shareDomain('items', gid);

    final foreign = (await db.rs.byUuid('items', 'fi1'))!;
    expect(RowStore.splitGroups(foreign['group_id'] as String?).contains(gid),
        isFalse,
        reason: '他人共享行不得被本机转投新组（跨成员 E2EE 泄漏口）');
    final own = (await db.rs.byUuid('items', 'mi1'))!;
    expect(RowStore.splitGroups(own['group_id'] as String?), contains(gid),
        reason: '自有行正常入组（修复不得误伤）');
    expect(await sharing.shareItem('fi1', gid), 0, reason: '单条共享拒绝他人物品');
    expect(await sharing.shareItemCategory('fc1', gid), 0,
        reason: '容器共享拒绝他人分类');

    await sharing.unshareItem('fi1');
    final foreignAfter = (await db.rs.byUuid('items', 'fi1'))!;
    expect(RowStore.splitGroups(foreignAfter['group_id'] as String?),
        ['g_other'],
        reason: '本机不可取消他人行的组归属（镜像口）');
  });

  test('GC 组参数（CR-B1-003）：取消单组不误清他组归属', () async {
    await setup();
    await keyStore.put('g_other', GroupKeyService.generateGdekHex());
    const t = '2026-09-14T10:00:00.000000Z';
    await db.rs.put('item_categories', {
      'uuid': 'c1',
      'owner_id': 'me',
      'created_at': t,
      'updated_at': t,
      'deleted': false,
      'name': '自有分类',
      'parent_uuid': null,
      'kind': 'physical',
      'sort_order': 0,
    });
    await db.rs.setGroup('item_categories', 'c1', '$gid,g_other', t);
    await db.rs.put('items', {
      'uuid': 'i1',
      'owner_id': 'me',
      'created_at': t,
      'updated_at': t,
      'deleted': false,
      'name': '自有物品',
      'category_uuid': 'c1',
    });
    await db.rs.setGroup('items', 'i1', gid, t);

    await sharing.unshareItem('i1', group: gid);

    final c = (await db.rs.byUuid('item_categories', 'c1'))!;
    expect(RowStore.splitGroups(c['group_id'] as String?), ['g_other'],
        reason: 'GC 只移出目标组；他组归属保留（修复前会被误清+推他组墓碑）');
    final i = (await db.rs.byUuid('items', 'i1'))!;
    expect(RowStore.splitGroups(i['group_id'] as String?), isEmpty);
  });
}
