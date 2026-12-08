import 'package:abscondix/core/crypto/group_key.dart';
import 'package:abscondix/core/crypto/key_vault.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/seed.dart';
import 'package:abscondix/features/groups/group_key_store.dart';
import 'package:abscondix/features/groups/group_service.dart';
import 'package:abscondix/features/groups/group_sharing_service.dart';
import 'package:abscondix/features/sync/meta_keys.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

/// unify U0（2026-09-22）：组行 owner 真实化——setGroup 首次打组标时写入
/// 当前账号 user id；push wire 携带 owner；pull 透传落列。
/// 设计：组行 owner 真实化与 push/pull 透传。
void main() {
  late AppDb db;
  late GroupKeyStore keyStore;
  late GroupSharingService sharing;
  const gid = 'g_u0test';
  const uid = 'u_alice_42';
  late String gdek;

  Future<void> setup({String? metaUser}) async {
    db = AppDb.test(NativeDatabase.memory());
    await db.masterKey.setup('passphrase-123');
    await seedIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    keyStore = GroupKeyStore(MemoryKeyVault());
    gdek = GroupKeyService.generateGdekHex();
    await keyStore.put(gid, gdek);
    sharing = GroupSharingService(db, GroupService(db, db.masterKey), keyStore);
    if (metaUser != null) await db.setMeta(kMetaUserId, metaUser);
  }

  tearDown(() async => db.close());

  test('setGroup 真实化：meta 有 user id 时，首次打组标写入真实 owner', () async {
    await setup(metaUser: uid);
    const t = '2026-09-22T12:00:00.000000Z';
    await db.rs.put('books', {
      'uuid': 'bk-1',
      'owner_id': 'me',
      'created_at': t,
      'updated_at': t,
      'deleted': false,
      'name': '我的账本',
      'currency': 'CNY',
      'note': null,
    });
    await db.rs.setGroup('books', 'bk-1', gid, t);

    final row = await db.rs.byUuid('books', 'bk-1');
    expect(row!['owner_id'], uid, reason: '首次成为组行 → owner 真实化');
  });

  test('setGroup 不覆盖：owner 已真实（他人行/已真实化）保持原值', () async {
    await setup(metaUser: uid);
    const t = '2026-09-22T12:00:00.000000Z';
    await db.rs.putCipher('books', 'bk-o', t, t,
        ownerId: 'u_bob_99', groupId: gid, payload: '{"ct":"x"}');
    await db.rs.setGroup('books', 'bk-o', '$gid,g_other', t);

    final row = await db.rs.byUuid('books', 'bk-o');
    expect(row!['owner_id'], 'u_bob_99', reason: '他人行追加组不篡改 owner');
  });

  test('setGroup 缺省不动：meta 无 user id 时保持 me', () async {
    await setup(); // 不设 meta
    const t = '2026-09-22T12:00:00.000000Z';
    await db.rs.put('books', {
      'uuid': 'bk-2',
      'owner_id': 'me',
      'created_at': t,
      'updated_at': t,
      'deleted': false,
      'name': '离线账本',
      'currency': 'CNY',
      'note': null,
    });
    await db.rs.setGroup('books', 'bk-2', gid, t);

    final row = await db.rs.byUuid('books', 'bk-2');
    expect(row!['owner_id'], 'me', reason: '无账号标识不阻断共享，按未提供 owner 处理');
  });

  test('push wire：真实化后的组行携带 owner；pull 透传落列', () async {
    await setup(metaUser: uid);
    final book = (await db.ledgerDao.defaultBook())!;
    await sharing.shareBook(book.uuid, gid);

    // push：wire 顶层带 owner
    final rows = await db.syncDao.dirtyCipherRows(null,
        tables: ['books'], groupCipher: (g) => keyStore.cipherFor(g));
    final wire = rows.singleWhere((r) => r['id'] == book.uuid);
    expect(wire['owner'], uid, reason: '组行 wire 携带原始 owner');

    // pull：wire owner 透传落本地列（模拟对端收到）
    final gdekCipher = await GroupKeyService.cipherForGdekHex(gdek);
    const t = '2026-09-22T12:30:00.000000Z';
    final plain = {
      'uuid': 'book-from-peer',
      'owner_id': 'u_owner',
      'created_at': t,
      'updated_at': t,
      'deleted': false,
      'name': '家人的账本',
      'currency': 'CNY',
      'note': null,
    };
    final (merged, bad) = await db.syncDao.mergeCipherRows([
      {
        'table': 'books',
        'id': 'book-from-peer',
        'updated_at': t,
        'deleted': false,
        'payload': await gdekCipher.seal(plain),
        'group_id': gid,
        'owner': 'u_owner',
      }
    ], groupCipher: (g) => keyStore.cipherFor(g));
    expect((merged, bad), (1, 0));

    final local = await db.rs.byUuid('books', 'book-from-peer');
    expect(local!['owner_id'], 'u_owner', reason: 'wire owner 落本地列（谁的行谁做主判定源）');
  });

  test('push wire：owner 仍为 me（未真实化）时不携带 owner 字段', () async {
    await setup(); // 无 meta → shareBook 后行 owner 仍 'me'
    final book = (await db.ledgerDao.defaultBook())!;
    await sharing.shareBook(book.uuid, gid);

    final rows = await db.syncDao.dirtyCipherRows(null,
        tables: ['books'], groupCipher: (g) => keyStore.cipherFor(g));
    final wire = rows.singleWhere((r) => r['id'] == book.uuid);
    expect(wire.containsKey('owner'), isFalse,
        reason: '缺省 owner 不上行（server 落 NULL=未提供语义）');
  });
}
