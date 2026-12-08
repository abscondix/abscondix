/// IO 平台（Android/Windows/桌面）照片存储：`<应用文档目录>/item_photos/`。
/// H2 FEK：DEK 可用时密文按内容哈希命名；明文态保留 uuid.ext（向后兼容）。
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import '../../core/crypto/field_cipher.dart';
import '../../core/uuid.dart';
import 'photo_store_crypto.dart';
import 'photo_store_stub.dart';

export 'photo_store_stub.dart'
    show
        ItemPhotoStore,
        SavedPhoto,
        createItemPhotoStore,
        photoIsHex64,
        photoThumbName;

class IoItemPhotoStore implements ItemPhotoStore {
  IoItemPhotoStore(this.baseDir, {Future<FieldCipher?> Function()? cipherGetter})
      // ignore: prefer_initializing_formals
      : _cipherGetter = cipherGetter;

  final Directory baseDir;

  /// DEK 加密器（null=明文态）。生产侧注入 `db.rs.cipherOrNull`。
  final Future<FieldCipher?> Function()? _cipherGetter;

  @override
  Future<SavedPhoto> save(Uint8List bytes, {required String ext}) async {
    await baseDir.create(recursive: true);
    final cipher = await _cipherGetter?.call();
    if (cipher != null) {
      final (fileBytes, fileName, fek) =
          await PhotoFekCodec(cipher).encrypt(bytes);
      await File('${baseDir.path}/$fileName')
          .writeAsBytes(fileBytes, flush: true);
      return SavedPhoto(file: fileName, fek: fek);
    }
    final name = '${newUuid()}.${photoSafeExt(ext)}';
    await File('${baseDir.path}/$name').writeAsBytes(bytes, flush: true);
    return SavedPhoto(file: name);
  }

  @override
  Future<Uint8List?> read(String fileName, {String? fek}) async {
    final f = File('${baseDir.path}/${photoSanitizeFileName(fileName)}');
    if (!await f.exists()) return null;
    final bytes = await f.readAsBytes();
    if (fek == null) return bytes;
    // 原始 FEK 无需 DEK；旧格式信封才需要（cipher 可能为 null → 由 codec 抛/回退）
    final cipher = await _cipherGetter?.call();
    return PhotoFekCodec(cipher).decrypt(bytes, fek);
  }

  @override
  Future<Uint8List?> readThumb(String fileName, {String? fek}) async {
    final f = File('${baseDir.path}/${photoThumbName(fileName)}');
    if (!await f.exists()) return null;
    final bytes = await f.readAsBytes();
    if (fek == null) return bytes;
    try {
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
      await baseDir.create(recursive: true);
      final data = fek == null
          ? bytes
          : await PhotoFekCodec(await _cipherGetter?.call())
              .sealWith(bytes, fek);
      await File('${baseDir.path}/${photoThumbName(fileName)}')
          .writeAsBytes(data, flush: true);
    } catch (_) {/* best-effort：可再生缓存 */}
  }

  @override
  Future<void> wipeAll() async {
    await for (final f in baseDir.list()) {
      if (f is File) {
        try {
          await f.delete();
        } catch (_) {/* best-effort */}
      }
    }
  }

  @override
  Future<void> delete(String fileName) async {
    try {
      final f = File('${baseDir.path}/${photoSanitizeFileName(fileName)}');
      if (await f.exists()) await f.delete();
      // 缩略图 sidecar 连带删（验收批 2026-10-18——原图删而 thumb 残留=孤儿）
      final t = File('${baseDir.path}/${photoThumbName(fileName)}');
      if (await t.exists()) await t.delete();
    } catch (_) {/* best-effort：photo_meta 是唯一事实源 */}
  }

  @override
  Future<bool> exists(String fileName) =>
      File('${baseDir.path}/${photoSanitizeFileName(fileName)}').exists();

  @override
  Future<List<({String name, DateTime? modified})>> list() async {
    if (!await baseDir.exists()) return const [];
    final out = <({String name, DateTime? modified})>[];
    await for (final f in baseDir.list()) {
      if (f is! File) continue;
      final st = await f.stat();
      out.add((name: f.uri.pathSegments.last, modified: st.modified));
    }
    return out;
  }

  @override
  Future<void> writeRaw(String fileName, Uint8List bytes) async {
    if (!photoIsHex64(fileName)) {
      throw ArgumentError('writeRaw 仅接受 64 位小写十六进制文件名');
    }
    await baseDir.create(recursive: true);
    await File('${baseDir.path}/$fileName').writeAsBytes(bytes, flush: true);
  }

}

/// 顶层工厂同名覆盖（photo_store.dart 条件导入选中本文件时生效）。
/// [cipherGetter] 由调用侧注入（db.rs.cipherOrNull）；不传=明文态。
Future<ItemPhotoStore> createItemPhotoStore(
    {Future<FieldCipher?> Function()? cipherGetter}) async {
  final docs = await getApplicationDocumentsDirectory();
  return IoItemPhotoStore(Directory('${docs.path}/item_photos'),
      cipherGetter: cipherGetter);
}
