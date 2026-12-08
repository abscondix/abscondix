import 'package:abscondix/core/crypto/group_key.dart';
import 'package:abscondix/core/crypto/key_vault.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/seed.dart';
import 'package:abscondix/data/sync_dao.dart' show RowStoreTables;
import 'package:abscondix/features/groups/group_key_store.dart';
import 'package:abscondix/features/groups/group_service.dart';
import 'package:abscondix/features/groups/group_sharing_service.dart';
import 'package:abscondix/features/sync/meta_keys.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'group_fakes.dart';
import 'helpers.dart';

/// 批4 端到端：A（DEK-A）共享账本 → wire 密文（GDEK 封）→ B（DEK-B）拉取解出。
/// 两端个人 DEK 不同、仅共享 GDEK——证明组行端到端加密闭合。
/// CR-B1-009：GDEK 获取必须走完整「邀请→解包→重裹」信封链（禁止直接注入）。
void main() {
  const gid = 'g_e2e';
  late String gdek;

  Future<AppDb> device(String pass) async {
    final db = AppDb.test(NativeDatabase.memory());
    await db.masterKey.setup(pass);
    await seedIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    return db;
  }

  Future<void> netCfg(AppDb db) async {
    await db.setMeta(kMetaBaseUrl, 'http://127.0.0.1:8787');
    await db.setMeta(kMetaToken, 'tok');
  }

  setUp(() => gdek = GroupKeyService.generateGdekHex());

  test('A 共享并推送 → B 拉取合并：B 看到共享账本与其流水（GDEK 转封闭合）', () async {
    // ---- A：建组（真实信封链）→ 建新账本 + 一笔流水 + 共享 ----
    final a = await device('pass-A-123');
    await netCfg(a);
    final state = GroupApiState();
    final ksA = GroupKeyStore(MemoryKeyVault());
    final svcA = GroupService(a, a.masterKey,
        client: FakeGroupApi(state, 'u_A'), keyStore: ksA);
    final g = await svcA.createGroup('家庭');
    final gid = g.groupId;
    final gdekA = await svcA.gdekFor(gid);
    final shareA = GroupSharingService(a, svcA, ksA);

    await a.ledgerDao.insertBook(name: '家庭账本');
    final bookA = (await a.rs.scan('books')).firstWhere((b) => b['name'] == '家庭账本');
    final bookUuid = bookA['uuid'] as String;
    final catA = (await a.ledgerDao.watchCategories().first).first.uuid;
    await a.ledgerDao.insertTransaction(
        bookUuid: bookUuid, categoryUuid: catA, kind: 'expense', amount: 100,
        occurredAt: DateTime.utc(2026, 9, 14));
    await shareA.shareBook(bookUuid, gid);

    final wire = (await a.syncDao.dirtyCipherRows(null,
            tables: RowStoreTables.legacy, groupCipher: (g) => ksA.cipherFor(g)))
        .where((r) => r['group_id'] != null)
        .toList();
    expect(wire.any((r) => r['id'] == bookUuid && r['group_id'] == gid), isTrue);

    // ---- B：另一台设备（不同 DEK）——走真实「邀请→解包→重裹」链获取 GDEK ----
    final b = await device('pass-B-123');
    await netCfg(b);
    final ksB = GroupKeyStore(MemoryKeyVault());
    final svcB = GroupService(b, b.masterKey,
        client: FakeGroupApi(state, 'u_B'), keyStore: ksB);
    final inv = await svcA.createInvite(gid, role: 'readwrite');
    await svcB.joinGroup(inv.code);
    expect(await svcB.gdekFor(gid), gdekA,
        reason: 'CR-B1-009：B 的 GDEK 必须经邀请信封链解出（同 GDEK）');

    final (merged, bad) = await b.syncDao
        .mergeCipherRows(wire, groupCipher: (g) => ksB.cipherFor(g));
    expect(bad, 0, reason: 'GDEK 一致，全部可解');
    expect(merged, greaterThan(0));

    // B 看到共享账本（个人 DEK 解出、带组标记）
    final bookB = (await b.rs.scan('books')).firstWhere((x) => x['uuid'] == bookUuid);
    expect(bookB['name'], '家庭账本');
    expect(bookB['group_id'], gid);

    // B 看到该账本的流水
    final txnB = (await b.rs.scan('transactions'))
        .firstWhere((t) => t['book_uuid'] == bookUuid);
    expect(txnB['amount'], 100);
    expect(txnB['group_id'], gid);

    await a.close();
    await b.close();
  });

  test('B 无该组 GDEK：组行全部跳过（bad>0），不污染本地库', () async {
    final a = await device('pass-A-123');
    final ksA = GroupKeyStore(MemoryKeyVault());
    await ksA.put(gid, gdek);
    final shareA = GroupSharingService(a, GroupService(a, a.masterKey), ksA);
    await a.ledgerDao.insertBook(name: '家庭账本');
    final bookUuid =
        (await a.rs.scan('books')).firstWhere((b) => b['name'] == '家庭账本')['uuid'] as String;
    await shareA.shareBook(bookUuid, gid);
    final wire = (await a.syncDao.dirtyCipherRows(null,
            tables: RowStoreTables.legacy, groupCipher: (g) => ksA.cipherFor(g)))
        .where((r) => r['group_id'] != null)
        .toList();

    final b = await device('pass-B-123');
    final (merged, bad) = await b.syncDao.mergeCipherRows(wire,
        groupCipher: (g) async => null); // B 没有组密钥
    expect(merged, 0);
    expect(bad, greaterThan(0));
    expect((await b.rs.scan('books')).any((x) => x['uuid'] == bookUuid), isFalse);

    await a.close();
    await b.close();
  });
}
