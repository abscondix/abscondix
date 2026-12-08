import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:abscondix/core/crypto/field_cipher.dart';
import 'package:abscondix/core/crypto/key_vault.dart';
import 'package:abscondix/core/crypto/master_key.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/items/photo_fek_migrator.dart';
import 'package:abscondix/features/items/photo_store.dart';
import 'package:abscondix/features/items/photo_store_crypto.dart';

import 'helpers.dart';

/// 旧照片 FEK 迁移器（2026-09-08 待办池清账）：
/// 明文照片→密文+FEK+哈希改名+删明文；幂等 flag；密钥不可用不置 flag；文件缺失保 meta。
void main() {
  late AppDb db;
  late _MemStore store;

  setUp(() {
    final vault = MemoryKeyVault();
    db = AppDb.test(NativeDatabase.memory(),
        masterKey: MasterKeyService(vault,
            argon2Memory: 16 * 1024, argon2Iters: 1, argon2Par: 1));
    store = _MemStore(() => db.rs.cipherOrNull());
  });

  tearDown(() async {
    await db.close();
  });

  test('密钥可用：明文照片迁移为 FEK 密文，明文文件删除，meta 更新，updated_at 不变', () async {
    await db.masterKey.setup('test-pass-1');

    // 造一条带明文照片的物品 + 一条已加密照片（不应被动）
    final plainBytes = Uint8List.fromList([1, 2, 3, 4, 5]);
    store.files['plain-uuid.jpg'] = plainBytes;
    final encSaved = await store.save(Uint8List.fromList([9, 9, 9]), ext: 'jpg');
    final itemUuid = await db.itemDao.insertItem(
        name: '带照片', kind: 'physical', categoryUuid: 'seed-cat-p-01');
    await db.rs.put('items', {
      ...(await db.rs.byUuid('items', itemUuid))!,
      'photo_meta': encodePhotoMeta([
        const ItemPhotoMetaEntry(file: 'plain-uuid.jpg'),
        ItemPhotoMetaEntry(file: encSaved.file, fek: encSaved.fek),
      ]),
    });

    final before = await db.rs.byUuid('items', itemUuid);
    final n = await maybeMigratePhotosToFek(db, store);
    expect(n, 1, reason: '只有一张明文照片被迁移');

    final after = await db.rs.byUuid('items', itemUuid);
    expect(after!['updated_at'], before!['updated_at'],
        reason: 'updated_at 不变——不制造同步 churn');
    final photos = parsePhotoMeta(after['photo_meta'] as String?);
    expect(photos, hasLength(2));
    final migrated = photos.firstWhere((p) => p.fek != null && p.file != encSaved.file);
    expect(store.files.containsKey('plain-uuid.jpg'), isFalse, reason: '明文文件已删');
    // 迁移后文件可解密还原
    final restored = await store.read(migrated.file, fek: migrated.fek);
    expect(restored, plainBytes);
    // 已加密照片原样保留
    expect(photos.any((p) => p.file == encSaved.file && p.fek == encSaved.fek), isTrue);

    expect(await db.getMeta(kMetaPhotosFekMigrated), '1');
    // 幂等：再跑为零
    expect(await maybeMigratePhotosToFek(db, store), 0);
  });

  test('密钥不可用：零迁移且不置 flag（下次密钥事件重试）', () async {
    final itemUuid = await db.itemDao.insertItem(
        name: 'x', kind: 'physical', categoryUuid: 'seed-cat-p-01');
    await db.rs.put('items', {
      ...(await db.rs.byUuid('items', itemUuid))!,
      'photo_meta': '[{"file":"a.jpg"}]',
    });
    expect(await maybeMigratePhotosToFek(db, store), 0);
    expect(await db.getMeta(kMetaPhotosFekMigrated), isNull);
  });

  test('文件缺失：meta 保留原样，其余照迁', () async {
    await db.masterKey.setup('test-pass-2');
    final itemUuid = await db.itemDao.insertItem(
        name: 'x', kind: 'physical', categoryUuid: 'seed-cat-p-01');
    await db.rs.put('items', {
      ...(await db.rs.byUuid('items', itemUuid))!,
      'photo_meta': '[{"file":"missing.jpg"},{"file":"exists.jpg"}]',
    });
    store.files['exists.jpg'] = Uint8List.fromList([7, 7]);

    expect(await maybeMigratePhotosToFek(db, store), 1);
    final photos = parsePhotoMeta(
        (await db.rs.byUuid('items', itemUuid))!['photo_meta'] as String?);
    expect(photos.firstWhere((p) => p.file == 'missing.jpg').fek, isNull,
        reason: '缺失文件的 meta 不臆造');
    expect(photos.any((p) => p.fek != null), isTrue);
  });

  test('检查记录照片（health_exams）同批迁移', () async {
    await db.masterKey.setup('test-pass-3');
    final uuid = await db.healthDao.insertExam(date: '2026-09-08');
    await db.rs.put('health_exams', {
      ...(await db.rs.byUuid('health_exams', uuid))!,
      'photo_meta': '[{"file":"exam.jpg"}]',
    });
    store.files['exam.jpg'] = Uint8List.fromList([1]);

    expect(await maybeMigratePhotosToFek(db, store), 1);
    final photos = parsePhotoMeta(
        (await db.rs.byUuid('health_exams', uuid))!['photo_meta'] as String?);
    expect(photos.single.fek, isNotNull);
  });

  // ---------- 顺序纪律（审查 CR-A1b-001，2026-10-04） ----------

  test('先落 meta 后删明文：保存失败时原明文与 meta 均不动且不置 flag', () async {
    await db.masterKey.setup('test-pass-4');
    store.files['keep-plain.jpg'] = Uint8List.fromList([1, 2]);
    final itemUuid = await db.itemDao.insertItem(
        name: 'x', kind: 'physical', categoryUuid: 'seed-cat-p-01');
    await db.rs.put('items', {
      ...(await db.rs.byUuid('items', itemUuid))!,
      'photo_meta': '[{"file":"keep-plain.jpg"}]',
    });

    store.throwOnSave = true;
    await expectLater(maybeMigratePhotosToFek(db, store), throwsA(anything));
    expect(store.files.containsKey('keep-plain.jpg'), isTrue,
        reason: '保存失败不得先删明文（修复前顺序=先删后落 meta→中断永久丢图）');
    final meta = parsePhotoMeta(
        (await db.rs.byUuid('items', itemUuid))!['photo_meta'] as String?);
    expect(meta.single.fek, isNull, reason: 'meta 未被污染');
    expect(await db.getMeta(kMetaPhotosFekMigrated), isNull, reason: '未置 flag，可重试');

    store.throwOnSave = false;
    expect(await maybeMigratePhotosToFek(db, store), 1, reason: '失败后重试成功');
    expect(store.files.containsKey('keep-plain.jpg'), isFalse, reason: '成功后明文删除');
  });

  test('删除失败不丢数据：残留清单登记并在后续轮次清理', () async {
    await db.masterKey.setup('test-pass-5');
    store.files['stuck.jpg'] = Uint8List.fromList([3, 3]);
    final itemUuid = await db.itemDao.insertItem(
        name: 'x', kind: 'physical', categoryUuid: 'seed-cat-p-01');
    await db.rs.put('items', {
      ...(await db.rs.byUuid('items', itemUuid))!,
      'photo_meta': '[{"file":"stuck.jpg"}]',
    });

    store.skipDeletes.add('stuck.jpg');
    expect(await maybeMigratePhotosToFek(db, store), 1);
    final photos = parsePhotoMeta(
        (await db.rs.byUuid('items', itemUuid))!['photo_meta'] as String?);
    expect(photos.single.fek, isNotNull, reason: 'meta 已迁移（数据不丢）');
    expect(store.files.containsKey('stuck.jpg'), isTrue, reason: '删除失败=明文残留');
    expect(await db.getMeta(kMetaPhotosFekResidue), contains('stuck.jpg'));

    // 下一轮（启动/密钥事件）：残留清理成功，零明文目标达成
    store.skipDeletes.clear();
    expect(await maybeMigratePhotosToFek(db, store), 0, reason: 'flag 幂等：不再重复迁移');
    expect(store.files.containsKey('stuck.jpg'), isFalse, reason: '残留被后续轮次清理');
    expect(await db.getMeta(kMetaPhotosFekResidue), isNull);
  });
}

/// 内存照片存储：忠实模拟 IoItemPhotoStore 的 cipherGetter 双分支
class _MemStore with MemPhotoStoreList implements ItemPhotoStore {
  _MemStore(this.cipherGetter);

  final Future<FieldCipher?> Function()? cipherGetter;
  int _n = 0;

  /// 测试注入：保存抛错 / 指定文件删除失败（模拟磁盘故障）
  bool throwOnSave = false;
  final skipDeletes = <String>{};

  @override
  final files = <String, Uint8List>{};

  @override
  Future<SavedPhoto> save(Uint8List bytes, {required String ext}) async {
    if (throwOnSave) throw StateError('save boom（测试注入）');
    final cipher = await cipherGetter?.call();
    if (cipher != null) {
      final (fileBytes, fileName, fekEnv) =
          await PhotoFekCodec(cipher).encrypt(bytes);
      files[fileName] = fileBytes;
      return SavedPhoto(file: fileName, fek: fekEnv);
    }
    final name = 'plain-${_n++}.$ext';
    files[name] = bytes;
    return SavedPhoto(file: name);
  }

  @override
  Future<Uint8List?> read(String fileName, {String? fek}) async {
    final b = files[fileName];
    if (b == null) return null;
    if (fek == null) return b;
    final cipher = await cipherGetter?.call();
    if (cipher == null) return null;
    return PhotoFekCodec(cipher).decrypt(b, fek);
  }

  @override
  Future<void> delete(String fileName) async {
    if (skipDeletes.contains(fileName)) return; // 模拟删除失败（残留路径）
    files.remove(fileName);
  }

  @override
  Future<void> wipeAll() async => files.clear();

  @override
  Future<void> writeRaw(String fileName, Uint8List bytes) async {
    if (fileName.length != 64 || !RegExp(r'^[a-f0-9]{64}$').hasMatch(fileName)) {
      throw ArgumentError('writeRaw 仅接受 64 位小写十六进制文件名');
    }
    files[fileName] = bytes;
  }
}
