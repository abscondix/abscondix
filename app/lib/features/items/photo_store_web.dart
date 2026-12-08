// ignore_for_file: deprecated_member_use, avoid_web_libraries_in_flutter
/// Web 平台照片存储：IndexedDB（浏览器持久层，drift web 同款方案）。
/// db `abscondix_item_photos` / objectStore `photos`，key=文件名，value=字节。
library;

import 'dart:html' as html;
// dart:indexed_db 在 web 编译目标真实存在，但 flutter analyze 的默认上下文
// （sky_engine embedder）未映射该库 → uri_does_not_exist，仅压此一行
// ignore: uri_does_not_exist
import 'dart:indexed_db' as idb;
import 'dart:typed_data';

import '../../core/crypto/field_cipher.dart';
import '../../core/uuid.dart';
import 'photo_store_crypto.dart';
import 'photo_store_stub.dart';

export 'photo_store_stub.dart'
    show
        ItemPhotoStore,
        SavedPhoto,
        photoIsHex64,
        photoThumbName;

class WebItemPhotoStore implements ItemPhotoStore {
  final idb.Database _db;

  /// DEK 加密器（null=明文态）。生产侧注入 `db.rs.cipherOrNull`。
  final Future<FieldCipher?> Function()? _cipherGetter;

  WebItemPhotoStore(this._db, {Future<FieldCipher?> Function()? cipherGetter})
      // ignore: prefer_initializing_formals
      : _cipherGetter = cipherGetter;

  static const _dbName = 'abscondix_item_photos';
  static const _storeName = 'photos';

  /// 打开（或创建）数据库；version 1，upgrade 时建 store。
  static Future<WebItemPhotoStore> open(
      {Future<FieldCipher?> Function()? cipherGetter}) async {
    final idbApi = html.window.indexedDB;
    if (idbApi == null) {
      throw UnsupportedError('浏览器不支持 IndexedDB（隐私模式可能禁用）');
    }
    final db = await idbApi.open(_dbName, version: 1, onUpgradeNeeded: (e) {
      // upgrade 事件 target = 打开请求本身，其 result 即 Database（W3C 语义）
      final db = (e.target as idb.OpenDBRequest).result as idb.Database;
      if (!db.objectStoreNames!.contains(_storeName)) {
        db.createObjectStore(_storeName);
      }
    });
    return WebItemPhotoStore(db, cipherGetter: cipherGetter);
  }

  @override
  Future<SavedPhoto> save(Uint8List bytes, {required String ext}) async {
    final cipher = await _cipherGetter?.call();
    if (cipher != null) {
      final (fileBytes, fileName, fek) =
          await PhotoFekCodec(cipher).encrypt(bytes);
      final tx = _db.transaction(_storeName, 'readwrite');
      await tx.objectStore(_storeName).put(fileBytes, fileName);
      await tx.completed;
      return SavedPhoto(file: fileName, fek: fek);
    }
    final name = '${newUuid()}.${photoSafeExt(ext)}';
    final tx = _db.transaction(_storeName, 'readwrite');
    await tx.objectStore(_storeName).put(bytes, name);
    await tx.completed;
    return SavedPhoto(file: name);
  }

  @override
  Future<Uint8List?> read(String fileName, {String? fek}) async {
    final tx = _db.transaction(_storeName, 'readonly');
    // dart2js 语义：put(Uint8List) 读回即 Uint8List（analyzer 亦如此推断）；
    // null（键不存在）回退上层"缺失"占位
    final v = await tx.objectStore(_storeName).getObject(photoSanitizeFileName(fileName));
    final bytes = v as Uint8List?;
    if (bytes == null || fek == null) return bytes;
    // 原始 FEK 无需 DEK；旧格式信封才需要（cipher 可能为 null）
    final cipher = await _cipherGetter?.call();
    return PhotoFekCodec(cipher).decrypt(bytes, fek);
  }

  @override
  Future<void> wipeAll() async {
    final tx = _db.transaction(_storeName, 'readwrite');
    await tx.objectStore(_storeName).clear();
    await tx.completed;
  }

  @override
  Future<void> delete(String fileName) async {
    try {
      final tx = _db.transaction(_storeName, 'readwrite');
      await tx.objectStore(_storeName).delete(photoSanitizeFileName(fileName));
      // 缩略图 sidecar 连带删（验收批 2026-10-18——原图删而 thumb 残留=孤儿）
      await tx.objectStore(_storeName).delete(photoThumbName(fileName));
      await tx.completed;
    } catch (_) {/* best-effort：photo_meta 是唯一事实源 */}
  }

  @override
  Future<Uint8List?> readThumb(String fileName, {String? fek}) async {
    try {
      final tx = _db.transaction(_storeName, 'readonly');
      final v = await tx.objectStore(_storeName).getObject(photoThumbName(fileName));
      final bytes = v as Uint8List?;
      if (bytes == null || fek == null) return bytes;
      final cipher = await _cipherGetter?.call();
      return await PhotoFekCodec(cipher).decrypt(bytes, fek);
    } catch (_) {
      return null; // 缩略图是缓存：损坏即 miss 重生成，不阻断
    }
  }

  @override
  Future<void> writeThumb(String fileName, Uint8List bytes,
      {String? fek}) async {
    try {
      final data = fek == null
          ? bytes
          : await PhotoFekCodec(await _cipherGetter?.call())
              .sealWith(bytes, fek);
      final tx = _db.transaction(_storeName, 'readwrite');
      await tx.objectStore(_storeName).put(data, photoThumbName(fileName));
      await tx.completed;
    } catch (_) {/* best-effort：可再生缓存 */}
  }

  @override
  Future<bool> exists(String fileName) async {
    final tx = _db.transaction(_storeName, 'readonly');
    final n = await tx.objectStore(_storeName).count(photoSanitizeFileName(fileName));
    return n > 0;
  }

  @override
  Future<List<({String name, DateTime? modified})>> list() async {
    // IndexedDB 无 per-entry 时间信息 → modified 一律 null（GC 保守跳过）
    final tx = _db.transaction(_storeName, 'readonly');
    // getAllKeys 在此 SDK 为裸 native（Request 异步出结果；旧版签名不同——
    // 平台差异实锚 2026-10-06：Mac dart2js 编译红/Windows 旧 SDK 通过）。
    // onSuccess 一跳取 result，同 SDK `_completeRequest` 官方模式。
    final req = tx.objectStore(_storeName).getAllKeys(null);
    final keys =
        (await req.onSuccess.map((_) => req.result).first) as List? ?? const [];
    return [for (final k in keys) (name: k! as String, modified: null)];
  }

  @override
  Future<void> writeRaw(String fileName, Uint8List bytes) async {
    if (!photoIsHex64(fileName)) {
      throw ArgumentError('writeRaw 仅接受 64 位小写十六进制文件名');
    }
    final tx = _db.transaction(_storeName, 'readwrite');
    await tx.objectStore(_storeName).put(bytes, fileName);
    await tx.completed;
  }

}

/// 顶层工厂同名覆盖（photo_store.dart 条件导入选中本文件时生效）
Future<ItemPhotoStore> createItemPhotoStore(
        {Future<FieldCipher?> Function()? cipherGetter}) =>
    WebItemPhotoStore.open(cipherGetter: cipherGetter);
