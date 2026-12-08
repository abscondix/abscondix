import 'dart:typed_data';

import 'package:abscondix/core/crypto/field_cipher.dart';
import 'package:abscondix/core/crypto/group_key.dart';
import 'package:abscondix/core/crypto/key_vault.dart';
import 'package:abscondix/core/crypto/master_key.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/share_scope.dart';
import 'package:abscondix/features/groups/group_key_store.dart';
import 'package:abscondix/features/groups/group_service.dart';
import 'package:abscondix/features/groups/group_sharing_service.dart';
import 'package:abscondix/features/items/photo_store.dart';
import 'package:abscondix/features/items/photo_store_crypto.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// V3 共享照片：FEK 原始化（可被家人经 GDEK 解 payload 后使用）+ 共享时转换。
void main() {
  MasterKeyService mkService() => MasterKeyService(MemoryKeyVault(),
      argon2Memory: 16 * 1024, argon2Iters: 1, argon2Par: 1);

  test('PhotoFekCodec V3：encrypt 返回原始 64hex；原始/旧信封皆可解', () async {
    final mk = mkService();
    await mk.setup('photo-pass-123');
    final cipher = await mk.requireCipher();
    final codec = PhotoFekCodec(cipher);
    final bytes = Uint8List.fromList(List.generate(128, (i) => i));
    final (fileBytes, name, fek) = await codec.encrypt(bytes);
    expect(fek, matches(RegExp(r'^[0-9a-f]{64}$')), reason: '原始 FEK');
    expect(name, matches(RegExp(r'^[0-9a-f]{64}$')), reason: 'SHA256 命名');

    expect(await codec.decrypt(fileBytes, fek), bytes, reason: '原始 FEK 可解');
    // 无 cipher 也可解原始 FEK（FEK 由行 payload 保护，不由 store 的 cipher）
    expect(await PhotoFekCodec().decrypt(fileBytes, fek), bytes);
    // 旧格式（DEK 包裹信封）兼容
    final legacy = await cipher.seal({'v': 1, 'fek': fek});
    expect(await codec.decrypt(fileBytes, legacy), bytes, reason: '旧信封兼容');
  });

  test('共享物品：shareDomain 把旧格式 FEK 信封转原始（家人可用 GDEK 解）', () async {
    final db = AppDb.test(NativeDatabase.memory());
    await db.masterKey.setup('share-pass-123');
    final cipher = await db.masterKey.requireCipher();
    const t = '2026-09-14T00:00:00.000000Z';
    final fekHex = List.filled(64, 'a').join();
    final legacyEnv = await cipher.seal({'v': 1, 'fek': fekHex});
    final photoMeta = encodePhotoMeta(
        [ItemPhotoMetaEntry(file: List.filled(64, 'b').join(), fek: legacyEnv)]);
    await db.rs.put('items', {
      'uuid': 'it-1',
      'owner_id': 'me',
      'created_at': t,
      'updated_at': t,
      'deleted': false,
      'kind': 'physical',
      'name': '相机',
      'category_uuid': 'c1',
      'status': 'in_place',
      'quantity': 1,
      'photo_meta': photoMeta,
    });

    final ks = GroupKeyStore(MemoryKeyVault());
    await ks.put('g_ph', List.filled(64, 'f').join());
    final svc = GroupSharingService(db, GroupService(db, db.masterKey), ks);
    await svc.shareDomain('items', 'g_ph');

    final row = await db.rs.byUuid('items', 'it-1');
    expect(row!['group_id'], 'g_ph');
    final photos = parsePhotoMeta(row['photo_meta'] as String?);
    expect(photos.single.fek, fekHex, reason: '旧信封已转原始 FEK');
    await db.close();
  });

  test('容器共享：他人遗留旧 FEK 不拖垮共享（只处理自有行；审查 B1 P3）', () async {
    final db = AppDb.test(NativeDatabase.memory());
    await db.masterKey.setup('share-pass-123');
    final cipher = await db.masterKey.requireCipher();
    const t = '2026-09-14T00:00:00.000000Z';
    final fekHex = List.filled(64, 'a').join();
    final ownEnv = await cipher.seal({'v': 1, 'fek': fekHex});
    // 他人旧信封=另一把 DEK 封（模拟成员本机 pull 来的 A 的行，本机解不开）
    final otherCipher =
        await FieldCipher.fromKeyBytes(Uint8List.fromList(List.filled(32, 7)));
    final otherEnv = await otherCipher.seal({'v': 1, 'fek': fekHex});

    await db.rs.put('item_categories', {
      'uuid': 'cat1', 'owner_id': 'me', 'created_at': t, 'updated_at': t,
      'deleted': false, 'name': '相机', 'parent_uuid': null,
      'kind': 'physical', 'sort_order': 0,
    });
    await db.rs.put('items', {
      'uuid': 'own1', 'owner_id': 'me', 'created_at': t, 'updated_at': t,
      'deleted': false, 'kind': 'physical', 'name': '自有相机',
      'category_uuid': 'cat1', 'status': 'in_place', 'quantity': 1,
      'photo_meta': encodePhotoMeta([
        ItemPhotoMetaEntry(file: List.filled(64, 'b').join(), fek: ownEnv)
      ]),
    });
    await db.rs.put('items', {
      'uuid': 'other1', 'owner_id': 'u_alice', 'created_at': t, 'updated_at': t,
      'deleted': false, 'kind': 'physical', 'name': '他人相机',
      'category_uuid': 'cat1', 'status': 'in_place', 'quantity': 1,
      'photo_meta': encodePhotoMeta([
        ItemPhotoMetaEntry(file: List.filled(64, 'c').join(), fek: otherEnv)
      ]),
    });

    final ks = GroupKeyStore(MemoryKeyVault());
    await ks.put('g_ph', List.filled(64, 'f').join());
    final svc = GroupSharingService(db, GroupService(db, db.masterKey), ks);
    // 旧实现：对他人行的旧信封同样 rawify → 本机解不开 → 整个容器共享抛错
    await svc.shareItemCategory('cat1', 'g_ph');

    final own = (await db.rs.byUuid('items', 'own1'))!;
    expect(own['group_id'], 'g_ph');
    expect(parsePhotoMeta(own['photo_meta'] as String?).single.fek, fekHex,
        reason: '自有行旧信封已转原始（成员可解）');
    final other = (await db.rs.byUuid('items', 'other1'))!;
    expect(other['group_id'], isNull, reason: '他人行不参与本机共享');
    await db.close();
  });

  test('域共享：自有行 FEK 解包失败 → 写 scope 前中止（不留幽灵 scope）', () async {
    final db = AppDb.test(NativeDatabase.memory());
    await db.masterKey.setup('share-pass-123');
    const t = '2026-09-14T00:00:00.000000Z';
    final wrongCipher =
        await FieldCipher.fromKeyBytes(Uint8List.fromList(List.filled(32, 9)));
    final badEnv =
        await wrongCipher.seal({'v': 1, 'fek': List.filled(64, 'a').join()});
    await db.rs.put('items', {
      'uuid': 'it-1', 'owner_id': 'me', 'created_at': t, 'updated_at': t,
      'deleted': false, 'kind': 'physical', 'name': '相机',
      'category_uuid': 'c1', 'status': 'in_place', 'quantity': 1,
      'photo_meta': encodePhotoMeta([
        ItemPhotoMetaEntry(file: List.filled(64, 'b').join(), fek: badEnv)
      ]),
    });
    final ks = GroupKeyStore(MemoryKeyVault());
    await ks.put('g_ph', List.filled(64, 'f').join());
    final svc = GroupSharingService(db, GroupService(db, db.masterKey), ks);

    await expectLater(
        svc.shareDomain('items', 'g_ph'),
        throwsA(isA<GroupKeyException>()
            .having((e) => e.code, 'code', 'gk_photo_fek_fail')));
    expect((await loadScopes(db.rs)).where((s) => s.group == 'g_ph'), isEmpty,
        reason: '失败不得留下幽灵 scope（旧实现先写 scope 再 rawify）');
    expect((await db.rs.byUuid('items', 'it-1'))!['group_id'], isNull,
        reason: '失败不得打组标');
    await db.close();
  });
}
