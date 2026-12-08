import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' show sha256;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart' show FakeFekMemStore, OldServerPullDigest;
import 'package:abscondix/core/crypto/key_vault.dart';
import 'package:abscondix/core/crypto/master_key.dart';
import 'package:abscondix/core/crypto/token_store.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/items/photo_store.dart';
import 'package:abscondix/features/sync/meta_keys.dart';
import 'package:abscondix/features/sync/photo_blob_sync.dart';
import 'package:abscondix/features/sync/sync_client.dart';

/// 照片 blob 附件通道同步器（2026-09-08 附件通道）：
/// 端到端（A 加密→假 server→B 落盘→FEK 解出原图）、明文态旁路、
/// 未启用零网络、hash 校验丢弃、稳态零传输。

/// 内存照片存储：忠实模拟 IoItemPhotoStore（cipherGetter 双分支 + hex64 门禁）
/// 假 server：blob 内存 map + 调用计数（零调用断言用）
class _FakeBlobClient with OldServerPullDigest implements E2eeApiClient {
  @override
  Future<int> renameTables(Uri base, String token,
      {String? groupId, required Map<String, String> renames}) async => 0;

  final blobs = <String, String>{};
  final seenGroupIds = <String?>{}; // V3：记录各调用携带的 group 作用域
  int pushCalls = 0;
  int queryCalls = 0;
  int getCalls = 0;

  @override
  Future<({int applied, int skipped})> blobsPush(Uri base, String token,
      List<({String hash, String payload})> blobList, {String? groupId}) async {
    pushCalls++;
    seenGroupIds.add(groupId);
    var applied = 0;
    var skipped = 0;
    for (final b in blobList) {
      if (blobs.containsKey(b.hash)) {
        skipped++;
      } else {
        blobs[b.hash] = b.payload;
        applied++;
      }
    }
    return (applied: applied, skipped: skipped);
  }

  @override
  Future<({List<String> found, List<String> missing})> blobsQuery(
      Uri base, String token, List<String> hashes, {String? groupId}) async {
    queryCalls++;
    seenGroupIds.add(groupId);
    return (
      found: hashes.where(blobs.containsKey).toList(),
      missing: hashes.where((h) => !blobs.containsKey(h)).toList(),
    );
  }

  @override
  Future<List<({String hash, String payload})>> blobsGet(
      Uri base, String token, List<String> hashes, {String? groupId}) async {
    getCalls++;
    seenGroupIds.add(groupId);
    return [
      for (final h in hashes)
        if (blobs.containsKey(h)) (hash: h, payload: blobs[h]!),
    ];
  }

  /// CR-A2-013：删除调用记录（GC 测试用）
  final List<String> deletedHashes = [];

  /// CR-A2-013：删除失败注入（-1=正常；0=抛无状态网络类错误；>0=抛对应 HTTP 状态）
  int deleteFailStatus = -1;

  @override
  Future<int> blobsDelete(Uri base, String token, List<String> hashes,
      {String? groupId}) async {
    if (deleteFailStatus >= 0) {
      throw SyncApiException('模拟删除失败',
          status: deleteFailStatus == 0 ? null : deleteFailStatus);
    }
    seenGroupIds.add(groupId);
    deletedHashes.addAll(hashes);
    var n = 0;
    for (final h in hashes) {
      if (blobs.remove(h) != null) n++;
    }
    return n;
  }

  // 行同步信封路由：本测试不触达
  @override
  Future<Map<String, dynamic>?> getKeys(Uri base, String token,
          {String kind = 'passphrase'}) async =>
      throw UnimplementedError();

  @override
  Future<bool> supportsRecoveryKinds(Uri base, String token) async => false;

  @override
  Future<void> putKeys(Uri base, String token,
      {required String wrappedDek,
      required String salt,
      required String kdfParams,
      String kind = 'passphrase',
      String? keyId}) async =>
      throw UnimplementedError();

  @override
  Future<({int applied, int skipped})> pushCipherRows(
      Uri base, String token, List<Map<String, Object?>> rows,
      {String? keyId}) async =>
      throw UnimplementedError();

  @override
  Future<List<Map<String, Object?>>> pullCipherRows(
          Uri base, String token, String? since, {List<String>? tables}) async =>
      throw UnimplementedError();
}

MasterKeyService _mk() => MasterKeyService(MemoryKeyVault(),
    argon2Memory: 16 * 1024, argon2Iters: 1, argon2Par: 1);

void main() {
  late AppDb db;
  late FakeFekMemStore store;
  late _FakeBlobClient client;
  late PhotoBlobSyncer syncer;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory(), masterKey: _mk());
    store = FakeFekMemStore(() => db.rs.cipherOrNull());
    client = _FakeBlobClient();
    syncer = PhotoBlobSyncer(db, store, client);
  });

  tearDown(() async {
    await db.close();
  });

  /// 启用 E2EE（setup 返回信封——B 设备用同一信封 adopt 成同 DEK 体系）
  Future<String> enableE2ee() async {
    final envelope = await db.masterKey.setup('blob-pass-1');
    await db.setMeta(kMetaE2eeEnabled, '1');
    await db.setMeta(kMetaBaseUrl, 'http://127.0.0.1:8787');
    await db.setMeta(kMetaToken, 'tok');
    return envelope;
  }

  /// 把删除队列条目的 at 改为 31 天前（越过宽限期；CR-A2-013 测试）
  Future<void> expireQueue() async {
    final raw = await db.getMeta(kMetaPhotoBlobTombstones);
    final list = jsonDecode(raw!) as List;
    for (final e in list) {
      (e as Map)['at'] = DateTime.now()
          .toUtc()
          .subtract(const Duration(days: 31))
          .toIso8601String();
    }
    await db.setMeta(kMetaPhotoBlobTombstones, jsonEncode(list));
  }

  test('端到端：A 加密推送 → 假 server 持有 → B（同 DEK 体系）仅有 meta 拉取后解出原图', () async {
    // 设备 A：加密照片 + meta 落库
    final envelope = await enableE2ee();
    final photo = Uint8List.fromList(List.generate(256, (i) => i % 251));
    final saved = await store.save(photo, ext: 'jpg');
    final itemUuid = await db.itemDao.insertItem(
        name: '带照片', kind: 'physical', categoryUuid: 'seed-cat-p-01');
    final itemRow = (await db.rs.byUuid('items', itemUuid))!;
    await db.rs.put('items', {
      ...itemRow,
      'photo_meta': encodePhotoMeta(
          [ItemPhotoMetaEntry(file: saved.file, fek: saved.fek)]),
    });

    final outA = await syncer.syncPhotoBlobs();
    expect(outA.state, 'ok', reason: outA.error ?? '');
    expect(outA.pushed, 1);
    expect(outA.pulled, 0);
    expect(client.blobs.containsKey(saved.file), isTrue, reason: 'blob 已到 server');
    // 传输的是密文信封：payload 是 hex JSON 信封，非原图字节
    expect(client.blobs[saved.file], isNot(contains(photo.toString())));

    // 设备 B：新 vault 新 DEK 体系成员（server 信封 adopt——同真实新设备流程）
    final mkB = _mk();
    await mkB.adoptEnvelope(envelope, 'blob-pass-1');
    final dbB = AppDb.test(NativeDatabase.memory(), masterKey: mkB);
    await dbB.setMeta(kMetaE2eeEnabled, '1');
    await dbB.setMeta(kMetaBaseUrl, 'http://127.0.0.1:8787');
    await dbB.setMeta(kMetaToken, 'tok');
    final storeB = FakeFekMemStore(() => dbB.rs.cipherOrNull());
    // B 收到记录同步后的同款 photo_meta（file=hash, fek=信封）
    final uuidB = await dbB.itemDao.insertItem(
        name: 'B 带照片', kind: 'physical', categoryUuid: 'seed-cat-p-01');
    final rowB = (await dbB.rs.byUuid('items', uuidB))!;
    await dbB.rs.put('items', {
      ...rowB,
      'photo_meta': encodePhotoMeta(
          [ItemPhotoMetaEntry(file: saved.file, fek: saved.fek)]),
    });
    expect(await storeB.exists(saved.file), isFalse, reason: 'B 本地无文件');

    final clientB = _FakeBlobClient()..blobs.addAll(client.blobs);
    final syncerB = PhotoBlobSyncer(dbB, storeB, clientB);
    final outB = await syncerB.syncPhotoBlobs();
    expect(outB.state, 'ok', reason: outB.error ?? '');
    expect(outB.pulled, 1);
    expect(outB.pushed, 0);

    // B 端照片可读且解出原图字节
    final restored = await storeB.read(saved.file, fek: saved.fek);
    expect(restored, photo, reason: 'FEK 解密还原原图');
    await dbB.close();
  });

  test('组共享照片：行带 group_id → blob 按组作用域推/查（V3 组维度通道）', () async {
    await enableE2ee();
    final photo = Uint8List.fromList(List.generate(64, (i) => i));
    final saved = await store.save(photo, ext: 'jpg');
    final itemUuid = await db.itemDao.insertItem(
        name: '共享物品', kind: 'physical', categoryUuid: 'seed-cat-p-01');
    final itemRow = (await db.rs.byUuid('items', itemUuid))!;
    await db.rs.put('items', {
      ...itemRow,
      'photo_meta': encodePhotoMeta(
          [ItemPhotoMetaEntry(file: saved.file, fek: saved.fek)]),
    });
    // 打组标记（模拟家庭共享物品库）
    await db.rs.setGroup(
        'items', itemUuid, 'g_test', '2026-09-14T01:00:00.000000Z');

    final out = await syncer.syncPhotoBlobs();
    expect(out.state, 'ok', reason: out.error ?? '');
    expect(out.pushed, 1);
    expect(client.seenGroupIds, contains('g_test'),
        reason: '共享物品照片按组作用域推送');
    expect(client.seenGroupIds, isNot(contains(null)),
        reason: '该行已共享，不应走私有作用域');
  });

  test('明文态照片（fek null）不进通道：假 client 零调用', () async {
    await enableE2ee();
    final itemUuid = await db.itemDao.insertItem(
        name: '明文照片', kind: 'physical', categoryUuid: 'seed-cat-p-01');
    final row = (await db.rs.byUuid('items', itemUuid))!;
    await db.rs.put('items', {
      ...row,
      'photo_meta': encodePhotoMeta([const ItemPhotoMetaEntry(file: 'old-uuid.jpg')]),
    });

    final out = await syncer.syncPhotoBlobs();
    expect(out.state, 'ok');
    expect(client.pushCalls + client.queryCalls + client.getCalls, 0,
        reason: '明文态照片永不上传');
  });

  test('E2EE 未启用 → notActive 零网络调用', () async {
    await db.setMeta(kMetaBaseUrl, 'http://127.0.0.1:8787');
    await db.setMeta(kMetaToken, 'tok');
    final out = await syncer.syncPhotoBlobs();
    expect(out.state, 'notActive');
    expect(client.pushCalls + client.queryCalls + client.getCalls, 0);
  });

  test('token 在安全存储而非 meta（2026-09-09 实锚回归）：TokenStore 注入后通道激活', () async {
    // 生产态：meta 里 token 已清（H1 迁移后），真身在 TokenStore/安全存储
    await enableE2ee();
    await db.setMeta(kMetaToken, null);
    final photo = Uint8List.fromList(List.generate(64, (i) => i));
    final saved = await store.save(photo, ext: 'jpg');
    final uuid = await db.itemDao.insertItem(
        name: '回归', kind: 'physical', categoryUuid: 'seed-cat-p-01');
    await db.rs.put('items', {
      ...(await db.rs.byUuid('items', uuid))!,
      'photo_meta': encodePhotoMeta(
          [ItemPhotoMetaEntry(file: saved.file, fek: saved.fek)]),
    });

    final vault = MemoryKeyVault();
    await vault.save(TokenStore.vaultKey, 'real-token');
    final withStore =
        PhotoBlobSyncer(db, store, client, tokenStore: TokenStore(vault));
    final out = await withStore.syncPhotoBlobs();
    expect(out.state, 'ok', reason: '缺 TokenStore 注入时此处曾静默 notActive');
    expect(out.pushed, 1, reason: '照片 blob 已上云');
    expect(client.queryCalls + client.pushCalls, greaterThan(0));
  });

  test('DEK 不可用（密钥待恢复）→ notActive 零网络调用', () async {
    await db.setMeta(kMetaE2eeEnabled, '1');
    await db.setMeta(kMetaBaseUrl, 'http://127.0.0.1:8787');
    await db.setMeta(kMetaToken, 'tok');
    // 未 setup：cipherOrNull == null
    final out = await syncer.syncPhotoBlobs();
    expect(out.state, 'notActive');
    expect(client.pushCalls + client.queryCalls + client.getCalls, 0);
  });

  test('hash 校验不符 → 丢弃且计数，不落盘', () async {
    await enableE2ee();
    final forged = 'a' * 64; // 与 payload 哈希不符的伪 hash
    final itemUuid = await db.itemDao.insertItem(
        name: '坏 blob', kind: 'physical', categoryUuid: 'seed-cat-p-01');
    final row = (await db.rs.byUuid('items', itemUuid))!;
    await db.rs.put('items', {
      ...row,
      'photo_meta': encodePhotoMeta([
        ItemPhotoMetaEntry(file: forged, fek: 'fake-envelope'),
      ]),
    });
    client.blobs[forged] = 'tampered-payload-not-matching-hash';

    final out = await syncer.syncPhotoBlobs();
    expect(out.state, 'ok');
    expect(out.dropped, 1);
    expect(out.pulled, 0);
    expect(await store.exists(forged), isFalse, reason: '不符 blob 不落盘');
  });

  test('稳态：全齐后第二次调用零 push 零 get（query 探测 found 即跳过）', () async {
    await enableE2ee();
    final saved = await store.save(Uint8List.fromList([1, 2, 3, 4]), ext: 'png');
    final itemUuid = await db.itemDao.insertItem(
        name: '稳态', kind: 'physical', categoryUuid: 'seed-cat-p-01');
    final row = (await db.rs.byUuid('items', itemUuid))!;
    await db.rs.put('items', {
      ...row,
      'photo_meta': encodePhotoMeta(
          [ItemPhotoMetaEntry(file: saved.file, fek: saved.fek)]),
    });

    final out1 = await syncer.syncPhotoBlobs();
    expect(out1.state, 'ok');
    expect(out1.pushed, 1);

    client.pushCalls = 0;
    client.getCalls = 0;
    final out2 = await syncer.syncPhotoBlobs();
    expect(out2.state, 'ok');
    expect(out2.pushed, 0);
    expect(out2.pulled, 0);
    expect(out2.dropped, 0);
    expect(client.pushCalls, 0, reason: '稳态零 push');
    expect(client.getCalls, 0, reason: '稳态零 get');
  });

  test('health_exams 的照片同样进通道；文件名=SHA256(密文信封字节)', () async {
    await enableE2ee();
    final saved = await store.save(Uint8List.fromList([9, 9, 9]), ext: 'jpg');
    final uuid = await db.healthDao.insertExam(date: '2026-09-08');
    final row = (await db.rs.byUuid('health_exams', uuid))!;
    await db.rs.put('health_exams', {
      ...row,
      'photo_meta': encodePhotoMeta(
          [ItemPhotoMetaEntry(file: saved.file, fek: saved.fek)]),
    });

    final out = await syncer.syncPhotoBlobs();
    expect(out.state, 'ok');
    expect(out.pushed, 1);
    expect(sha256.convert(store.files[saved.file]!).toString(), saved.file,
        reason: '文件名即密文信封字节的 SHA256（内容寻址契约）');
  });

  test('云端删除队列（CR-A2-013）：宽限期内不删；过期后同步尾部删除并清队列', () async {
    await enableE2ee();
    final hash = sha256.convert(utf8.encode('{"v":1,"ct":"aa"}')).toString();
    client.blobs[hash] = '{"v":1,"ct":"aa"}';

    await enqueuePhotoBlobTombstone(db, hash);
    final out1 = await syncer.syncPhotoBlobs();
    expect(out1.deleted, 0);
    expect(client.blobs.containsKey(hash), isTrue,
        reason: '宽限期内保留（长期离线设备同步前仍可拉取）');

    await expireQueue();
    final out2 = await syncer.syncPhotoBlobs();
    expect(out2.deleted, 1);
    expect(client.deletedHashes, contains(hash));
    expect(client.blobs.containsKey(hash), isFalse, reason: '云端已删');
    expect(await db.getMeta(kMetaPhotoBlobTombstones), isNull, reason: '队列清空');

    final out3 = await syncer.syncPhotoBlobs();
    expect(out3.deleted, 0, reason: '幂等：无队列零调用');
  });

  test('删除队列入队规则：非内容寻址名不入队；同 (hash,组) 去重', () async {
    await enqueuePhotoBlobTombstone(db, 'plain-0.jpg');
    expect(await db.getMeta(kMetaPhotoBlobTombstones), isNull,
        reason: '明文态文件名（uuid.ext）永不在通道内');

    final h = List.filled(64, 'a').join();
    await enqueuePhotoBlobTombstone(db, h);
    await enqueuePhotoBlobTombstone(db, h);
    await enqueuePhotoBlobTombstone(db, h, groupId: 'g_1');
    final list =
        jsonDecode((await db.getMeta(kMetaPhotoBlobTombstones))!) as List;
    expect(list, hasLength(2), reason: '同 hash 同组去重；不同作用域各一条');
  });

  test('删除失败语义：403 终止性丢弃；网络类失败保留重试（CR-A2-013）', () async {
    await enableE2ee();
    final h = List.filled(64, 'b').join();
    client.blobs[h] = 'x';
    await enqueuePhotoBlobTombstone(db, h);
    await expireQueue();

    // 网络类失败（status=null）→ 保留重试
    client.deleteFailStatus = 0;
    final out1 = await syncer.syncPhotoBlobs();
    expect(out1.deleted, 0);
    expect(await db.getMeta(kMetaPhotoBlobTombstones), isNotNull,
        reason: '可重试失败必须保留');

    // 403（权限丧失）→ 终止性丢弃
    client.deleteFailStatus = 403;
    final out2 = await syncer.syncPhotoBlobs();
    expect(out2.deleted, 0);
    expect(await db.getMeta(kMetaPhotoBlobTombstones), isNull,
        reason: '终止性失败丢弃该批（不再无限重试）');

    // 恢复后重入队可正常删除
    client.deleteFailStatus = -1;
    await enqueuePhotoBlobTombstone(db, h);
    await expireQueue();
    final out3 = await syncer.syncPhotoBlobs();
    expect(out3.deleted, 1);
    expect(client.blobs.containsKey(h), isFalse);
  });

  test('本地孤儿清理（CR-A2-013 第二步）：引用中的不删；无引用过宽限删除；新文件/无时间跳过', () async {
    await enableE2ee();
    // 被引用的照片（正常入库）
    final savedRef = await store.save(Uint8List.fromList([1, 2, 3]), ext: 'jpg');
    final itemUuid = await db.itemDao.insertItem(
        name: '带照片', kind: 'physical', categoryUuid: 'seed-cat-p-01');
    final itemRow = (await db.rs.byUuid('items', itemUuid))!;
    await db.rs.put('items', {
      ...itemRow,
      'photo_meta': encodePhotoMeta(
          [ItemPhotoMetaEntry(file: savedRef.file, fek: savedRef.fek)]),
    });

    // 孤儿：store 有文件但无任何引用（模拟对端删除后的本地残留）
    final orphan = await store.save(Uint8List.fromList([9, 9, 9]), ext: 'jpg');

    // 无时间信息（Web IndexedDB 语义）→ 保守跳过
    store.listModified = null;
    expect(await collectLocalPhotoOrphans(db, store), 0);
    expect(store.files.containsKey(orphan.file), isTrue);

    // 新文件（宽限内）→ 跳过
    store.listModified = DateTime.now();
    expect(await collectLocalPhotoOrphans(db, store), 0);

    // 过宽限 → 仅孤儿被清，引用中的保留
    store.listModified = DateTime.now().subtract(const Duration(days: 2));
    expect(await collectLocalPhotoOrphans(db, store), 1);
    expect(store.files.containsKey(orphan.file), isFalse);
    expect(store.files.containsKey(savedRef.file), isTrue,
        reason: '引用中的不动');
  });

  test('校验失败黑名单（CR-A2-013）：坏块首轮 drop；TTL 内不重试；云端修复+过期后拉取成功并清除', () async {
    await enableE2ee();
    final good = '{"v":1,"alg":"aes-256-gcm","iv":"aa","ct":"bb"}';
    final h = sha256.convert(utf8.encode(good)).toString();
    client.blobs[h] = 'tampered'; // server 内容与 hash 不符

    final itemUuid = await db.itemDao.insertItem(
        name: '坏块', kind: 'physical', categoryUuid: 'seed-cat-p-01');
    final itemRow = (await db.rs.byUuid('items', itemUuid))!;
    await db.rs.put('items', {
      ...itemRow,
      'photo_meta': encodePhotoMeta(
          [ItemPhotoMetaEntry(file: h, fek: List.filled(64, 'f').join())]),
    });

    final out1 = await syncer.syncPhotoBlobs();
    expect(out1.dropped, 1);
    final gets1 = client.getCalls;
    expect(gets1, greaterThan(0));

    // TTL 内：不再 query/get 该 hash（防每轮固定往返）
    final out2 = await syncer.syncPhotoBlobs();
    expect(out2.dropped, 0);
    expect(client.getCalls, gets1, reason: '黑名单 TTL 内不重试');

    // 云端修复 + 黑名单过期 → 成功拉取并清除
    client.blobs[h] = good;
    final rawDrop = await db.getMeta(kMetaPhotoBlobDropped);
    final expired = {
      for (final e in (jsonDecode(rawDrop!) as Map).entries)
        e.key as String: DateTime.now()
            .toUtc()
            .subtract(const Duration(days: 31))
            .toIso8601String(),
    };
    await db.setMeta(kMetaPhotoBlobDropped, jsonEncode(expired));

    final out3 = await syncer.syncPhotoBlobs();
    expect(out3.pulled, 1);
    expect(store.files.containsKey(h), isTrue);
    expect(await db.getMeta(kMetaPhotoBlobDropped), isNull,
        reason: '成功后清除黑名单');
  });
}
