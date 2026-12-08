/// 照片统一读取服务（2026-09-10 用户裁决定稿：照片同步与显示统一接口）。
///
/// 事故根因（实锚）：此前 blob 拉取只发生在 sync 批量尾部——他端新增照片，
/// 本端记录行已到而文件未到时，UI `store.read` 直接 miss →「照片不在本机」。
///
/// 统一契约：
/// 1. 本地优先：`store.read(file, fek)` 命中即返回（零网络零 meta 读）；
/// 2. miss 且密文态（fek!=null）且 E2EE 可用：**按需单张拉取**——
///    query → get → sha256 校验 → writeRaw 落地 → 再 read 解密返回；
/// 3. 明文态（fek==null，未启用 E2EE 时期照片）无云端通道：直接 miss；
/// 4. 任何失败返回 null（UI 统一 miss 文案，不抛不阻断）。
///
/// 门控与 [PhotoBlobSyncer] 完全一致（未启用 E2EE / DEK 不可用 / 无 base 或
/// token → 零网络）。上传侧仍由 PhotoBlobSyncer 批量负责，本服务只补读取路径。
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' show sha256;

import '../../core/crypto/token_store.dart';
import '../../data/app_db.dart';
import '../../data/row_store.dart';
import '../sync/meta_keys.dart';
import '../sync/photo_blob_sync.dart';
import '../sync/sync_client.dart';
import 'photo_store.dart';
import 'photo_thumb.dart' show resizeToThumb;

class PhotoService {
  /// [storeGetter] 懒取本地存储（provider 链保持**同步**就绪——FutureProvider
  /// 版有首帧 null 竞态实锚：UI 缓存 map putIfAbsent 在首帧缓存了 null future，
  /// provider 解析后也不会失效）。
  PhotoService(this._db, this._storeGetter, this._client, {TokenStore? tokenStore})
      // ignore: prefer_initializing_formals
      : _tokenStore = tokenStore;

  final AppDb _db;
  final Future<ItemPhotoStore> Function() _storeGetter;
  final E2eeApiClient _client;
  final TokenStore? _tokenStore;

  /// 统一照片读取（本地 → 按需云端拉取 → 解密）。
  /// [groupId] 可为**逗号分隔多组**（V3 多组）：逐个组作用域尝试查/取。
  /// 契约（CR-B3-002）：任何失败返回 null（含本地读/解密异常），不抛不阻断。
  Future<Uint8List?> read(ItemPhotoMetaEntry p, {String? groupId}) async {
    try {
      return await _read(p, groupId: groupId);
    } catch (_) {
      return null; // 兜底契约：任何失败返回 null（UI 统一 miss 文案，不抛不阻断）
    }
  }

  /// 缩略图读取（验收批 2026-10-18 相册滑入性能修复）：
  /// sidecar 命中直返 → miss 读原图（含按需云端拉取）→ 内存重采样 →
  /// sidecar 落盘（同 fek 加密）→ 返回。解码失败/明文 miss 回退原图字节。
  /// **格视图一律走本方法**（原图解码 3-8MB×N 张=滑入卡顿实锚）。
  Future<Uint8List?> thumbOf(ItemPhotoMetaEntry p, {String? groupId}) async {
    try {
      final store = await _storeGetter();
      final cached = await store.readThumb(p.file, fek: p.fek);
      if (cached != null) return cached;
      final full = await _read(p, groupId: groupId);
      if (full == null) return null;
      final thumb = await resizeToThumb(full);
      if (thumb == null) return full; // 解码失败（非 image 字节）回退原图
      await store.writeThumb(p.file, thumb, fek: p.fek);
      return thumb;
    } catch (_) {
      return null;
    }
  }

  Future<Uint8List?> _read(ItemPhotoMetaEntry p, {String? groupId}) async {
    final store = await _storeGetter();
    Uint8List? local;
    try {
      local = await store.read(p.file, fek: p.fek);
    } catch (_) {
      // 损坏 fek/本地文件 IO 异常视同 miss——继续云端按需路径（本地文件
      // 损坏时云端正本可自愈；畸形 fek 则远端同样解不开，最终仍 null）
      local = null;
    }
    if (local != null) return local;
    if (p.fek == null) return null; // 明文态无云端通道（仅存原设备）
    final conn = await _gated();
    if (conn == null) return null;
    final groups = RowStore.splitGroups(groupId);
    final scopes = groups.isEmpty ? const <String?>[null] : groups;
    for (final gid in scopes) {
      try {
        final q = await _client.blobsQuery(
            conn.base, conn.token, [p.file], groupId: gid); // query 只发哈希不发内容
        if (!q.found.contains(p.file)) continue; // 该作用域没有，试下一个
        final blobs =
            await _client.blobsGet(conn.base, conn.token, [p.file], groupId: gid);
        for (final b in blobs) {
          final bytes = Uint8List.fromList(utf8.encode(b.payload));
          if (sha256.convert(bytes).toString() != b.hash) {
            continue; // 内容寻址不符：丢弃（传输损坏/投喂防御）
          }
          await store.writeRaw(b.hash, bytes); // 落地密文信封（不在此解密）
        }
        final got = await store.read(p.file, fek: p.fek);
        if (got != null) return got;
      } catch (_) {/* 该作用域失败：试下一个 */}
    }
    return null;
  }

  /// 删除照片文件（本地写路径统一入口；photo_meta 归各域 DAO 管理）。
  Future<void> delete(ItemPhotoMetaEntry p, {String? groupId}) async {
    await (await _storeGetter()).delete(p.file);
    // CR-A2-013：密文 blob 登记云端删除队列（过宽限期后同步尾部批量删）；
    // 明文态/非内容寻址名不入队；对未上云文件登记无害（服务端 deleted:0）。
    final groups = RowStore.splitGroups(groupId);
    if (groups.isEmpty) {
      await enqueuePhotoBlobTombstone(_db, p.file);
    } else {
      for (final g in groups) {
        await enqueuePhotoBlobTombstone(_db, p.file, groupId: g);
      }
    }
  }

  /// 门控（懒判定——本地命中时零开销；审查 CR-A1b-009：返回局部连接值，
  /// 不用实例字段缓存 base/token——并发读取/配置变更会互相覆盖）。
  Future<({Uri base, String token})?> _gated() async {
    if (await _db.getMeta(kMetaE2eeEnabled) != '1') return null;
    if (await _db.rs.cipherOrNull() == null) return null; // 密钥待恢复
    final baseRaw = await _db.getMeta(kMetaBaseUrl) ?? '';
    final token =
        await _tokenStore?.read() ?? await _db.getMeta(kMetaToken) ?? '';
    if (baseRaw.isEmpty || token.isEmpty) return null;
    final Uri base;
    try {
      base = Uri.parse(baseRaw);
    } on FormatException {
      return null;
    }
    return (base: base, token: token);
  }
}
