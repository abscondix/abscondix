import 'package:abscondix/core/time.dart';
import 'helpers.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/entities.dart';
import 'package:abscondix/data/seed.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// SyncDao 是同步正确性的心脏：wire 格式（snake_case）、增量边界、LWW 合并。
/// 契约依据 src/oss/docs/api-sync-v1.md。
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

  Map<String, Object?> txWire(String uuid, String updatedAt,
          {bool deleted = false,
          int amount = 100,
          String? note,
          String? accountUuid,
          String? transferToAccountUuid,
          int? transferToAmount,
          int? transferRateX10000}) =>
      {
        'uuid': uuid,
        'owner_id': 'me',
        'created_at': updatedAt,
        'updated_at': updatedAt,
        'deleted': deleted,
        'book_uuid': 'seed-book-daily-0001',
        'category_uuid': 'sc2-e-survival-food',
        'kind': 'expense',
        'amount': amount,
        'currency': 'CNY',
        'note': note,
        'tags': null,
        'occurred_at': updatedAt,
        // 契约 v3：账户与转账三列（可空）
        'account_uuid': accountUuid,
        'transfer_to_account_uuid': transferToAccountUuid,
        'transfer_to_amount': transferToAmount,
        'transfer_rate_x10000': transferRateX10000,
      };

  // 账户表全列 wire 工厂（契约 v3，与 server/test/accounts_sync.test.ts 列清单对齐）
  Map<String, Object?> accountWire(String uuid, String updatedAt,
          {bool deleted = false, String currency = 'CNY', String? institution}) =>
      {
        'uuid': uuid,
        'owner_id': 'me',
        'created_at': updatedAt,
        'updated_at': updatedAt,
        'deleted': deleted,
        'name': '远端账户',
        'kind': 'savings',
        'currency': currency,
        'institution': institution,
        'sort_order': 0,
        'note': null,
      };

  // 物品三表全列 wire 工厂（与 server/test/items_sync.test.ts 的行工厂列清单一一对齐）
  Map<String, Object?> itemWire(String uuid, String updatedAt,
      {bool deleted = false,
      String kind = 'physical',
      String name = '电钻',
      int quantity = 1,
      int? returnDays = 7,
      String status = 'in_place'}) =>
      {
        'uuid': uuid,
        'owner_id': 'me',
        'created_at': updatedAt,
        'updated_at': updatedAt,
        'deleted': deleted,
        'kind': kind,
        'name': name,
        'category_uuid': 'seed-icat-p-05',
        'status': status,
        'quantity': quantity,
        'return_days': returnDays,
        'tags': '["工具"]',
        'note': null,
        'acquired_date': '2026-08-01',
        'price_cents': 19900,
        'location_room': '客厅',
        'location_spot': '工具箱',
        'warranty_until': '2027-08-01',
        'photo_meta': null,
        'issuer': null,
        'valid_until': null,
        'auto_renew': false,
        'balance_cents': null,
        'website': null,
        'account_ref': null,
      };

  Map<String, Object?> itemEventWire(String uuid, String updatedAt,
          {bool deleted = false, String eventType = 'lend', String? counterparty = '老王'}) =>
      {
        'uuid': uuid,
        'owner_id': 'me',
        'created_at': updatedAt,
        'updated_at': updatedAt,
        'deleted': deleted,
        'item_uuid': 'it-1',
        'event_type': eventType,
        'counterparty': counterparty,
        'event_date': '2026-08-20',
        'expected_return_date': '2026-09-20',
        'note': null,
      };

  Map<String, Object?> itemCategoryWire(String uuid, String updatedAt,
          {bool deleted = false,
          String kind = 'physical',
          String? parentUuid,
          String name = '工具',
          int sortOrder = 0}) =>
      {
        'uuid': uuid,
        'owner_id': 'me',
        'created_at': updatedAt,
        'updated_at': updatedAt,
        'deleted': deleted,
        'kind': kind,
        'parent_uuid': parentUuid,
        'name': name,
        'sort_order': sortOrder,
        'icon': null,
      };

  group('dirtySince', () {
    test('全量（since=null）含软删行，且 wire 键为 snake_case', () async {
      final dao = db.ledgerDao;
      final book = (await dao.defaultBook())!;
      final cats = await dao.watchCategories().first;
      final food = cats.firstWhere((c) => c.name == '餐饮食品');

      await dao.insertTransaction(
          bookUuid: book.uuid, categoryUuid: food.uuid, kind: 'expense', amount: 100, occurredAt: DateTime.now());
      final uuid = 'del-0001';
      await db.rs.put('transactions', TransactionEntry(
            uuid: uuid,
            bookUuid: book.uuid,
            categoryUuid: food.uuid,
            kind: 'expense',
            amount: 999,
            occurredAt: nowUtcIso(),
            createdAt: nowUtcIso(),
            updatedAt: nowUtcIso(),
          ).toWire());
      await dao.softDeleteTransaction(uuid);

      final dirty = await db.syncDao.plainRowsByTable(null);
      expect(dirty['books']!.length, 1, reason: '种子账本也要上行');
      expect(dirty['categories']!.length, 59); // v3 目录
      expect(dirty['transactions']!.length, 2, reason: '软删行必须带出（server 靠它感知删除）');
      expect(dirty['transactions']!.last['deleted'], true);

      final tx = dirty['transactions']!.first;
      expect(tx.keys, containsAll(['book_uuid', 'category_uuid', 'occurred_at', 'owner_id', 'updated_at']),
          reason: 'wire 键必须是 snake_case 列名');

      // 物品域（v2）：种子 item_categories 12 行（7 physical + 5 virtual）随首同步上行
      expect(dirty['items'], isEmpty);
      expect(dirty['item_events'], isEmpty);
      expect(dirty['item_categories']!.length, 12, reason: '物品分类种子也要上行');
      final icat = dirty['item_categories']!.first;
      expect(icat.keys, containsAll(['kind', 'parent_uuid', 'sort_order', 'owner_id', 'updated_at']),
          reason: '物品分类 wire 键必须是 snake_case 列名');
    });

    test('增量：updated_at 严格大于 since 才带出', () async {
      final t1 = '2026-08-21T10:00:00.000000Z';
      final t2 = '2026-08-21T11:00:00.000000Z';
      await db.syncDao.mergeWire('transactions', [txWire('a', t1), txWire('b', t2)]);

      final afterT1 = await db.syncDao.plainRowsByTable(t1);
      expect(afterT1['transactions']!.map((r) => r['uuid']).toList(), ['b']);

      final afterT2 = await db.syncDao.plainRowsByTable(t2);
      expect(afterT2['transactions']!, isEmpty);
    });

    test('物品三表：脏行上行（含软删）与增量边界（严格大于 since）', () async {
      final t0 = '2026-08-21T10:00:00.000000Z';
      final t1 = '2026-08-21T10:00:00.000001Z';
      await db.syncDao.mergeWire('items', [itemWire('it-a', t0), itemWire('it-b', t1)]);
      await db.syncDao.mergeWire('item_events', [itemEventWire('ev-a', t0)]);
      await db.syncDao.mergeWire('item_categories', [itemCategoryWire('icat-a', t1, deleted: true)]);

      final all = await db.syncDao.plainRowsByTable(null);
      expect(all['items']!.map((r) => r['uuid']).toList(), ['it-a', 'it-b']);
      expect(all['item_events']!.map((r) => r['uuid']).toList(), ['ev-a']);
      // item_categories = 12 条种子 + 软删的 icat-a（软删行必须带出，server 靠它感知删除）
      expect(all['item_categories']!.length, 13);
      expect(all['item_categories']!.firstWhere((r) => r['uuid'] == 'icat-a')['deleted'], true);

      // 增量：updated_at 严格大于 t0 → items 只剩 it-b；种子行（种子时刻 > t0）自然在列
      final afterT0 = await db.syncDao.plainRowsByTable(t0);
      expect(afterT0['items']!.map((r) => r['uuid']).toList(), ['it-b']);
      expect(afterT0['item_events'], isEmpty);
      expect(afterT0['item_categories']!.map((r) => r['uuid']).toList(), contains('icat-a'));

      // 严格大于 t1：it-b 与 icat-a（均为 t1）都被排除
      final afterT1 = await db.syncDao.plainRowsByTable(t1);
      expect(afterT1['items'], isEmpty);
      expect(afterT1['item_categories']!.map((r) => r['uuid']).toList(), isNot(contains('icat-a')));
    });
  });

  group('merge LWW', () {
    test('新行入库、旧行跳过、相等跳过（幂等）', () async {
      final dao = db.syncDao;
      final t0 = '2026-08-21T10:00:00.000000Z';
      final t1 = '2026-08-21T10:00:00.000001Z';
      final t2 = '2026-08-21T10:00:00.000002Z';

      expect(await dao.mergeWire('transactions', [txWire('x', t0)]), 1, reason: '新行写入');

      expect(await dao.mergeWire('transactions', [txWire('x', t0)]), 0, reason: '相等 updated_at 跳过（重复推送幂等）');

      expect(await dao.mergeWire('transactions', [
        txWire('x', t1, amount: 200),
      ]), 1, reason: '更新行覆盖');

      // 乱序迟到：更旧的版本不得覆盖
      expect(await dao.mergeWire('transactions', [
        txWire('x', t0, amount: 999),
      ]), 0);

      final rows = await scanTxns(db);
      expect(rows.firstWhere((r) => r.uuid == 'x').amount, 200);
      expect(rows.firstWhere((r) => r.uuid == 'x').updatedAt, t1);

      expect(t2.compareTo(t1) > 0, isTrue); // 保序性自检
    });

    test('软删行合并：deleted=true 落库且物理存在', () async {
      final dao = db.syncDao;
      final t0 = '2026-08-21T10:00:00.000000Z';
      final t1 = '2026-08-21T10:00:00.000009Z';
      await dao.mergeWire('transactions', [txWire('d', t0)]);
      await dao.mergeWire('transactions', [txWire('d', t1, deleted: true)]);

      final rows = await scanTxns(db);
      expect(rows.length, 1, reason: '同 uuid 覆盖，物理一行');
      expect(rows.first.deleted, true);
      expect(rows.first.updatedAt, t1);
    });

    test('books/categories 合并 + 字段完整往返', () async {
      final t0 = '2026-08-21T10:00:00.000000Z';
      expect(
          await db.syncDao.mergeWire('books', [
            {
              'uuid': 'bk-remote',
              'owner_id': 'me',
              'created_at': t0,
              'updated_at': t0,
              'deleted': false,
              'name': '服务器账本',
              'currency': 'CNY',
              'note': '远端新建',
            }
          ]),
          1);
      expect(
          await db.syncDao.mergeWire('categories', [
            {
              'uuid': 'cat-remote',
              'owner_id': 'me',
              'created_at': t0,
              'updated_at': t0,
              'deleted': false,
              'parent_uuid': null,
              'name': '远端分类',
              'kind': 'expense',
              'sort_order': 5,
              'icon': null,
            }
          ]),
          1);

      final book = (await scanBooks(db)).firstWhere((b) => b.uuid == 'bk-remote');
      expect(book.name, '服务器账本');
      expect(book.note, '远端新建');

      // merge 回来的行再经 dirtySince 吐出，wire 保持一致（闭环）
      final dirty = await db.syncDao.plainRowsByTable(null);
      final outBook = dirty['books']!.firstWhere((r) => r['uuid'] == 'bk-remote');
      expect(outBook['name'], '服务器账本');
      expect(outBook.keys, containsAll(['owner_id', 'created_at', 'updated_at', 'deleted']));
    });
  });

  group('物品三表 merge LWW（与账本三表同构）', () {
    test('新行入库、相等跳过（幂等）、更新覆盖、乱序迟到不覆盖', () async {
      final dao = db.syncDao;
      final t0 = '2026-08-21T10:00:00.000000Z';
      final t1 = '2026-08-21T10:00:00.000001Z';

      // items
      expect(await dao.mergeWire('items', [itemWire('it-x', t0)]), 1, reason: '新行写入');
      expect(await dao.mergeWire('items', [itemWire('it-x', t0)]), 0, reason: '相等 updated_at 跳过（重复推送幂等）');
      expect(await dao.mergeWire('items', [itemWire('it-x', t1, quantity: 3)]), 1, reason: '更新行覆盖');
      expect(await dao.mergeWire('items', [itemWire('it-x', t0, quantity: 99)]), 0, reason: '乱序迟到：更旧版本不得覆盖');

      final item = (await scanItems(db)).firstWhere((t) => t.uuid == 'it-x');
      expect(item.quantity, 3);
      expect(item.updatedAt, t1);
      // 全列落库（日期粒度列就是普通 TEXT 透传）
      expect(item.acquiredDate, '2026-08-01');
      expect(item.returnDays, 7);
      expect(item.locationRoom, '客厅');
      expect(item.warrantyUntil, '2027-08-01');

      // item_events / item_categories 同语义
      expect(await dao.mergeWire('item_events', [itemEventWire('ev-x', t0)]), 1);
      expect(await dao.mergeWire('item_events', [itemEventWire('ev-x', t0)]), 0);
      expect(await dao.mergeWire('item_categories', [itemCategoryWire('icat-x', t0)]), 1);
      expect(await dao.mergeWire('item_categories', [itemCategoryWire('icat-x', t0)]), 0);

      final ev = (await scanItemEvents(db)).firstWhere((t) => t.uuid == 'ev-x');
      expect(ev.eventDate, '2026-08-20');
      expect(ev.expectedReturnDate, '2026-09-20');
      final icat = (await scanItemCategories(db)).firstWhere((t) => t.uuid == 'icat-x');
      expect(icat.kind, 'physical');
    });

    test('软删行合并：deleted=true 落库且物理存在', () async {
      final dao = db.syncDao;
      final t0 = '2026-08-21T10:00:00.000000Z';
      final t1 = '2026-08-21T10:00:00.000009Z';
      await dao.mergeWire('items', [itemWire('it-d', t0)]);
      await dao.mergeWire('items', [itemWire('it-d', t1, deleted: true, status: 'discarded')]);

      final rows = await scanItems(db);
      expect(rows.length, 1, reason: '同 uuid 覆盖，物理一行');
      expect(rows.first.deleted, true);
      expect(rows.first.status, 'discarded');
      expect(rows.first.updatedAt, t1);
    });

    test('全列 wire 往返闭环：merge 回来再 dirtySince 吐出，snake_case 键齐全', () async {
      final dao = db.syncDao;
      final t0 = '2026-08-21T10:00:00.000000Z';
      await dao.mergeWire('items', [itemWire('it-r', t0)]);
      await dao.mergeWire('item_events', [itemEventWire('ev-r', t0)]);
      await dao.mergeWire('item_categories', [itemCategoryWire('icat-r', t0)]);

      final dirty = await db.syncDao.plainRowsByTable(null);
      final outItem = dirty['items']!.firstWhere((r) => r['uuid'] == 'it-r');
      expect(outItem.keys,
          containsAll(['category_uuid', 'status', 'quantity', 'return_days', 'acquired_date', 'price_cents', 'location_room', 'location_spot', 'warranty_until', 'photo_meta', 'issuer', 'valid_until', 'auto_renew', 'balance_cents', 'website', 'account_ref']),
          reason: 'items wire 键必须是全列 snake_case 列名');
      expect(outItem['location_room'], '客厅');

      final outEv = dirty['item_events']!.firstWhere((r) => r['uuid'] == 'ev-r');
      expect(outEv.keys, containsAll(['item_uuid', 'event_type', 'counterparty', 'event_date', 'expected_return_date']),
          reason: 'item_events wire 键必须是 snake_case 列名');
      expect(outEv['event_date'], '2026-08-20');

      final outIcat = dirty['item_categories']!.firstWhere((r) => r['uuid'] == 'icat-r');
      expect(outIcat.keys, containsAll(['kind', 'parent_uuid', 'sort_order']));
      expect(outIcat['parent_uuid'], isNull);
    });
  });

  group('账户表 + transactions 四列（契约 v3）', () {
    test('accounts 合并 LWW 三态 + 全列 wire 往返闭环', () async {
      final dao = db.syncDao;
      final t0 = '2026-08-21T10:00:00.000000Z';
      final t1 = '2026-08-21T10:00:00.000001Z';

      expect(await dao.mergeWire('accounts', [accountWire('acc-x', t0, institution: '招行')]), 1,
          reason: '新行写入');
      expect(await dao.mergeWire('accounts', [accountWire('acc-x', t0)]), 0, reason: '相等跳过（幂等）');
      expect(await dao.mergeWire('accounts', [accountWire('acc-x', t1, currency: 'USD')]), 1,
          reason: '更新覆盖');
      expect(await dao.mergeWire('accounts', [accountWire('acc-x', t0, currency: 'GBP')]), 0,
          reason: '乱序迟到不覆盖');

      final acc = (await scanAccounts(db)).firstWhere((a) => a.uuid == 'acc-x');
      expect(acc.currency, 'USD');
      expect(acc.updatedAt, t1);

      // merge 回来再 dirtySince 吐出，snake_case 全列闭环
      final dirty = await db.syncDao.plainRowsByTable(null);
      final out = dirty['accounts']!.firstWhere((r) => r['uuid'] == 'acc-x');
      expect(out.keys,
          containsAll(['name', 'kind', 'currency', 'institution', 'sort_order', 'note']),
          reason: 'accounts wire 键必须是全列 snake_case 列名');
      expect(out['currency'], 'USD');
    });

    test('transactions 四列 wire 往返 + 软删账户同步不物理删', () async {
      final dao = db.syncDao;
      final t0 = '2026-08-21T10:00:00.000000Z';
      final t1 = '2026-08-21T10:00:00.000009Z';

      await dao.mergeWire('transactions', [
        txWire('tx-v3', t0,
            accountUuid: 'acc-1',
            transferToAccountUuid: 'acc-2',
            transferToAmount: 10000,
            transferRateX10000: 1429)
      ]);
      final t = (await scanTxns(db)).firstWhere((r) => r.uuid == 'tx-v3');
      expect(t.accountUuid, 'acc-1');
      expect(t.transferToAccountUuid, 'acc-2');
      expect(t.transferToAmount, 10000);
      expect(t.transferRateX10000, 1429);

      final dirty = await db.syncDao.plainRowsByTable(null);
      final out = dirty['transactions']!.firstWhere((r) => r['uuid'] == 'tx-v3');
      expect(out.keys,
          containsAll(['account_uuid', 'transfer_to_account_uuid', 'transfer_to_amount', 'transfer_rate_x10000']),
          reason: '四列按 snake_case 上行');

      await dao.mergeWire('accounts', [accountWire('acc-d', t0)]);
      await dao.mergeWire('accounts', [accountWire('acc-d', t1, deleted: true)]);
      final rows = await scanAccounts(db);
      expect(rows.where((r) => r.uuid == 'acc-d').length, 1, reason: '同 uuid 覆盖，物理一行');
      expect(rows.firstWhere((r) => r.uuid == 'acc-d').deleted, true);
    });
  });

  group('meta KV', () {
    test('set/get/覆盖/null 值', () async {
      expect(await db.getMeta('sync_point'), isNull);
      await db.setMeta('sync_point', '2026-08-21T10:00:00.000000Z');
      expect(await db.getMeta('sync_point'), '2026-08-21T10:00:00.000000Z');
      await db.setMeta('sync_point', '2026-08-21T11:00:00.000000Z');
      expect(await db.getMeta('sync_point'), '2026-08-21T11:00:00.000000Z');
      await db.setMeta('sync_point', null);
      expect(await db.getMeta('sync_point'), isNull);
    });
  });
}
