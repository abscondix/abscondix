/// 照片统一读取服务（PhotoService，2026-09-10 统一接口定稿）测试：
/// 本地命中零网络 / miss 按需拉取落地 / 云端无 miss / sha256 不符丢弃 /
/// 明文态零网络 / E2EE 未启用零网络。
library;

import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart' show Canvas, Paint, Color, Rect;
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/crypto/key_vault.dart';
import 'package:abscondix/core/crypto/master_key.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/items/photo_service.dart';
import 'package:abscondix/features/items/photo_store.dart';
import 'package:abscondix/features/items/photo_thumb.dart' show debugForceResize;
import 'package:abscondix/features/sync/meta_keys.dart';
import 'package:abscondix/features/sync/sync_client.dart';

import 'helpers.dart';

/// 内存照片存储（照 photo_blob_sync_test 的 FakeFekMemStore 忠实语义）
/// 假云端：blob 内存 map + 调用计数（零网络断言用）
class _FakeBlobClient with OldServerPullDigest implements E2eeApiClient {
  @override
  Future<int> renameTables(Uri base, String token,
      {String? groupId, required Map<String, String> renames}) async => 0;

  final blobs = <String, String>{};
  int queryCalls = 0;
  int getCalls = 0;

  @override
  Future<({List<String> found, List<String> missing})> blobsQuery(
      Uri base, String token, List<String> hashes, {String? groupId}) async {
    queryCalls++;
    return (
      found: hashes.where(blobs.containsKey).toList(),
      missing: hashes.where((h) => !blobs.containsKey(h)).toList(),
    );
  }

  @override
  Future<List<({String hash, String payload})>> blobsGet(
      Uri base, String token, List<String> hashes, {String? groupId}) async {
    getCalls++;
    return [
      for (final h in hashes)
        if (blobs.containsKey(h)) (hash: h, payload: blobs[h]!),
    ];
  }

  @override
  Future<int> blobsDelete(Uri base, String token, List<String> hashes,
      {String? groupId}) async {
    var n = 0;
    for (final h in hashes) {
      if (blobs.remove(h) != null) n++;
    }
    return n;
  }

  @override
  Future<({int applied, int skipped})> blobsPush(Uri base, String token,
      List<({String hash, String payload})> blobs, {String? groupId}) async {
    throw UnimplementedError('PhotoService 不做 push（批量侧归 PhotoBlobSyncer）');
  }

  @override
  Future<void> putKeys(Uri base, String token,
      {required String wrappedDek,
      required String salt,
      required String kdfParams,
      String kind = 'passphrase',
      String? keyId}) async {
    throw UnimplementedError();
  }

  @override
  Future<Map<String, dynamic>?> getKeys(Uri base, String token,
      {String kind = 'passphrase'}) async {
    throw UnimplementedError();
  }

  @override
  Future<bool> supportsRecoveryKinds(Uri base, String token) async => false;

  @override
  Future<({int applied, int skipped})> pushCipherRows(Uri base, String token,
      List<Map<String, Object?>> rows, {String? keyId}) async {
    throw UnimplementedError();
  }

  @override
  Future<List<Map<String, Object?>>> pullCipherRows(
      Uri base, String token, String? since,
      {List<String>? tables}) async {
    throw UnimplementedError();
  }
}

MasterKeyService _mk() => MasterKeyService(MemoryKeyVault(),
    argon2Memory: 16 * 1024, argon2Iters: 1, argon2Par: 1);

void main() {
  // 缩略图层直测（验收批 2026-10-18）：开真解码（绕过 test VM 短路）
  setUpAll(() => debugForceResize = true);
  late AppDb db;
  late FakeFekMemStore store;
  late _FakeBlobClient client;
  late PhotoService svc;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory(), masterKey: _mk());
    store = FakeFekMemStore(() => db.rs.cipherOrNull());
    client = _FakeBlobClient();
    svc = PhotoService(db, () async => store, client);
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> enableE2ee() async {
    await db.masterKey.setup('svc-pass-1');
    await db.setMeta(kMetaE2eeEnabled, '1');
    await db.setMeta(kMetaBaseUrl, 'http://127.0.0.1:8787');
    await db.setMeta(kMetaToken, 'tok');
  }

  test('本地命中：直接返回，零网络（query/get 均 0 次）', () async {
    await enableE2ee();
    final photo = Uint8List.fromList([1, 2, 3, 4]);
    final saved = await store.save(photo, ext: 'jpg');
    final p = ItemPhotoMetaEntry(file: saved.file, fek: saved.fek);

    final out = await svc.read(p);
    expect(out, photo);
    expect(client.queryCalls, 0, reason: '本地命中不得发网络');
    expect(client.getCalls, 0);
  });

  test('本地 miss + 云端有：按需拉取落地并解密返回（跨端照片可达）', () async {
    await enableE2ee();
    final photo = Uint8List.fromList(List.generate(64, (i) => 7 * i % 251));
    final saved = await store.save(photo, ext: 'jpg');
    client.blobs[saved.file] = utf8.decode(store.files[saved.file]!);
    store.files.remove(saved.file);
    final p = ItemPhotoMetaEntry(file: saved.file, fek: saved.fek);

    final out = await svc.read(p);
    expect(out, photo, reason: '拉取落地后解密应得原图');
    expect(store.files.containsKey(saved.file), isTrue, reason: '信封应已落地本地');
    expect(client.queryCalls, 1);
    expect(client.getCalls, 1);
  });

  test('云端也没有（他端未 sync）：miss 且零 get', () async {
    await enableE2ee();
    final photo = Uint8List.fromList([9, 9, 9]);
    final saved = await store.save(photo, ext: 'jpg');
    store.files.remove(saved.file); // 本地无、云端也无
    final p = ItemPhotoMetaEntry(file: saved.file, fek: saved.fek);

    expect(await svc.read(p), isNull);
    expect(client.queryCalls, 1);
    expect(client.getCalls, 0, reason: 'query 未 found 不得 get');
  });

  test('sha256 不符（传输损坏）：丢弃不落地，返回 null', () async {
    await enableE2ee();
    final photo = Uint8List.fromList(List.generate(32, (i) => i));
    final saved = await store.save(photo, ext: 'jpg');
    // 云端放一个「挂着正确哈希名但内容不符」的 blob
    client.blobs[saved.file] = utf8.decode(Uint8List.fromList(List.filled(64, 1)));
    store.files.remove(saved.file);
    final p = ItemPhotoMetaEntry(file: saved.file, fek: saved.fek);

    expect(await svc.read(p), isNull);
    expect(store.files.containsKey(saved.file), isFalse, reason: '校验不符不得落地');
  });

  test('明文态照片（fek==null）miss：零网络（无云端通道）', () async {
    await enableE2ee();
    const p = ItemPhotoMetaEntry(file: 'plain-photo.jpg', fek: null);

    expect(await svc.read(p), isNull);
    expect(client.queryCalls, 0, reason: '明文态不进密文通道');
  });

  test('E2EE 未启用：miss 零网络（门控与 PhotoBlobSyncer 一致）', () async {
    await db.setMeta(kMetaBaseUrl, 'http://127.0.0.1:8787');
    await db.setMeta(kMetaToken, 'tok');
    // 密文态 meta（含 fek）但本机未启用 E2EE（如记录同步到达而 E2EE 未开）
    final p = ItemPhotoMetaEntry(
        file: 'a' * 64, fek: 'sim-fek-envelope');

    expect(await svc.read(p), isNull);
    expect(client.queryCalls, 0, reason: '未启用 E2EE 零网络');
  });

  test('CR-B3-002 本地读/解密抛异常：视同 miss 返回 null 不抛出', () async {
    await enableE2ee();
    final photo = Uint8List.fromList([1, 2, 3]);
    final saved = await store.save(photo, ext: 'jpg');
    // 畸形 FEK（非 hex）→ PhotoFekCodec.decrypt 抛 FormatException
    final p = ItemPhotoMetaEntry(file: saved.file, fek: 'zz-not-hex');

    expect(await svc.read(p), isNull, reason: '契约：任何失败返回 null（不抛不阻断）');
  });

  test('CR-B3-002 本地文件损坏：云端正本自愈（本地失败不阻断按需拉取）', () async {
    await enableE2ee();
    final photo = Uint8List.fromList(List.generate(48, (i) => i * 3 % 251));
    final saved = await store.save(photo, ext: 'jpg');
    client.blobs[saved.file] = utf8.decode(store.files[saved.file]!);
    store.files[saved.file] =
        Uint8List.fromList(utf8.encode('not-json')); // 本地信封损坏
    final p = ItemPhotoMetaEntry(file: saved.file, fek: saved.fek);

    final out = await svc.read(p);
    expect(out, photo, reason: '云端正本落地后解密应得原图');
    expect(client.getCalls, 1, reason: '本地失败应继续云端按需路径');
  });

  test('CR-B3-002 store 获取失败：兜底返回 null 不抛出', () async {
    final broken = PhotoService(
        db, () async => throw StateError('store 不可用'), client);
    expect(
        await broken.read(const ItemPhotoMetaEntry(file: 'x.jpg', fek: 'ff')),
        isNull);
  });

  // ---- 缩略图层（验收批 2026-10-18 相册滑入性能修复）----

  /// 造一张合法小图（8×8 PNG——thumbOf 正路径需要可解码字节）
  Future<Uint8List> tinyPng() async {
    final rec = ui.PictureRecorder();
    final canvas = Canvas(rec);
    canvas.drawRect(const Rect.fromLTWH(0, 0, 8, 8), Paint()..color = const Color(0xFF33691E));
    final img = await rec.endRecording().toImage(8, 8);
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    img.dispose();
    return Uint8List.view(data!.buffer);
  }

  test('thumbOf：非图像字节回退原图且不落伪 sidecar', () async {
    final photo = Uint8List.fromList(List.generate(48, (i) => i * 5 % 251));
    final saved = await store.save(photo, ext: 'jpg'); // 明文态（无 cipher）
    final p = ItemPhotoMetaEntry(file: saved.file);

    final t1 = await svc.thumbOf(p);
    expect(t1, photo, reason: '解码失败回退原图（不产生黑图）');
    expect(store.files.containsKey(photoThumbName(saved.file)), isFalse,
        reason: 'sidecar 恒=真缩略图（回退路径不缓存原字节伪 thumb）');
  });

  test('thumbOf：合法图像 → 缩略落盘 → 二次调用命中 sidecar（零原图读）',
      () async {
    final png = await tinyPng();
    final saved = await store.save(png, ext: 'png');
    final p = ItemPhotoMetaEntry(file: saved.file);

    // ① 首次：生成缩略图（PNG 重采样，字节≠原图但可解码）并落 sidecar
    final t1 = await svc.thumbOf(p);
    expect(t1, isNotNull);
    final thumbKey = photoThumbName(saved.file);
    expect(store.files.containsKey(thumbKey), isTrue,
        reason: '缩略图 sidecar 应落盘（下次免重采样）');

    // ② 二次调用命中 sidecar：改写 sidecar 内容作标记，返回值应=标记
    final marker = Uint8List.fromList([9, 9, 9]);
    store.files[thumbKey] = marker;
    final t2 = await svc.thumbOf(p);
    expect(t2, marker, reason: 'sidecar 命中直返（不再读原图/重采样）');
  });

  test('thumbOf：任何失败返回 null 不抛（损坏 sidecar 自愈为 miss 重生成）',
      () async {
    final photo = Uint8List.fromList(List.generate(32, (i) => i));
    final saved = await store.save(photo, ext: 'jpg');
    final p = ItemPhotoMetaEntry(file: saved.file);
    // 预埋损坏 sidecar：readThumb 解密失败 → null → 走原图重生成路径
    store.files[photoThumbName(saved.file)] =
        Uint8List.fromList(utf8.encode('corrupt-envelope'));
    final out = await svc.thumbOf(p);
    expect(out, isNotNull, reason: '损坏 sidecar 自愈（重生成不阻断）');
  });
}
