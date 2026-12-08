/// 照片 blob 附件通道同步器（2026-09-08 附件通道）：
/// photo_meta（哈希名+FEK 信封）已随记录同步，本模块补齐**密文文件本体**的
/// 跨端通道——按内容哈希存取（hash = SHA256(FEK 加密信封字节)）。
///
/// 通道原则：
/// - 仅 E2EE 门控：未启用 E2EE 或 DEK 不可用（cipherOrNull==null）→ notActive
///   零网络；明文态照片（fek==null，未启用 E2EE 时期）永不进通道。
/// - 稳态零传输：本地已有且云端 query=found → 跳过（query 只发哈希不发内容）。
/// - 拉取必校验：sha256(payload)==hash，不符丢弃计数（内容寻址自证完整性）。
/// - server 只存密文（零明文红线）；本模块不解密任何 blob（落盘即密文信封，
///   解密走既有 store.read(file, fek) 路径）。
library;

import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:crypto/crypto.dart' show sha256;

import '../../core/config.dart';
import '../../core/crypto/token_store.dart';
import '../../core/time.dart';
import '../../data/app_db.dart';
import '../../data/row_store.dart';
import '../items/photo_store.dart';
import 'meta_keys.dart';
import 'sync_client.dart';

/// blob 通道一轮结果（state: notActive / ok / failed）
class PhotoBlobSyncOutcome {
  const PhotoBlobSyncOutcome({
    required this.state,
    this.pushed = 0,
    this.pulled = 0,
    this.dropped = 0,
    this.deleted = 0,
    this.error,
  });

  final String state;

  /// 推送到云端的 blob 数
  final int pushed;

  /// 从云端拉回落盘的 blob 数
  final int pulled;

  /// 哈希校验不符被丢弃的 blob 数（数据完整性信号，warning 上报）
  final int dropped;

  /// 过宽限期删除的云端 blob 数（CR-A2-013）
  final int deleted;

  final String? error;

  @override
  String toString() => 'PhotoBlobSyncOutcome($state, pushed=$pushed, '
      'pulled=$pulled, dropped=$dropped, deleted=$deleted'
      '${error == null ? '' : ', error=$error'})';
}

/// 照片删除入队（审查 CR-A2-013）：仅 64 位十六进制内容寻址名（密文 blob
/// 才上过云；明文态 uuid.ext 永不在通道内）。按 (hash, group) 去重；
/// 队列损坏容错重建（最坏=少一次云端清理，不误删）。
Future<void> enqueuePhotoBlobTombstone(AppDb db, String file,
    {String? groupId}) async {
  if (!photoIsHex64(file)) return;
  final raw = await db.getMeta(kMetaPhotoBlobTombstones);
  List<dynamic> list;
  try {
    list = raw == null || raw.isEmpty ? <dynamic>[] : (jsonDecode(raw) as List);
  } catch (_) {
    list = <dynamic>[];
  }
  final dup = list.any((e) =>
      e is Map && e['h'] == file && (e['g'] as String?) == groupId);
  if (dup) return;
  list.add({'h': file, 'g': groupId, 'at': nowUtcIso()});
  await db.setMeta(kMetaPhotoBlobTombstones, jsonEncode(list));
}

/// 本地孤儿照片清理（审查 CR-A2-013，第二步）：store 中存在但不在任何
/// photo_meta 引用中的文件（对端删除同步到本机后的残留）——超宽限期后物理
/// 删除。纯本地零网络；[modified] 为空的平台（Web IndexedDB 无时间信息）
/// 保守跳过；调用方 best-effort 包裹（清理失败不阻断同步）。
Future<int> collectLocalPhotoOrphans(AppDb db, ItemPhotoStore store) async {
  final refs = <String>{};
  for (final table in photoMetaTables) {
    for (final row in await db.rs.scan(table)) {
      for (final p in parsePhotoMeta(row['photo_meta'] as String?)) {
        refs.add(p.file);
      }
    }
  }
  final cutoff = DateTime.now().subtract(localPhotoOrphanGrace());
  var removed = 0;
  for (final f in await store.list()) {
    // 缩略图 sidecar 豁免（验收批 2026-10-18）：不在 photo_meta refs 里但
    // 不是孤儿——按 `<file>.thumb.png` 后缀关联原条目，删了=下次全量重生成
    if (f.name.endsWith('.thumb.png')) continue;
    if (refs.contains(f.name)) continue;
    final m = f.modified;
    if (m == null || m.isAfter(cutoff)) continue; // 无时间/新文件：保守跳过
    await store.delete(f.name);
    removed++;
  }
  return removed;
}

class PhotoBlobSyncer {
  /// [tokenStore]：H1 后 sync-token 真身在平台安全存储（SQLite meta 只是
  /// 迁移期 legacy 残留，已清空）——漏注入=通道静默 notActive（2026-09-09 实锚）。
  PhotoBlobSyncer(this.db, this.store, this.client, {TokenStore? tokenStore})
      // ignore: prefer_initializing_formals
      : _tokenStore = tokenStore;

  final AppDb db;
  final ItemPhotoStore store;
  final E2eeApiClient client;
  final TokenStore? _tokenStore;

  /// 照片 meta 所在路由
  static const _photoTables = photoMetaTables;

  Future<PhotoBlobSyncOutcome> syncPhotoBlobs() async {
    // 本地孤儿清理（CR-A2-013 第二步，纯本地零网络）：先于一切门控执行，
    // best-effort——清理失败不阻断照片通道/同步。
    try {
      await collectLocalPhotoOrphans(db, store);
    } catch (_) {/* best-effort */}
    // 门控一：E2EE 未启用 → 零网络（附件通道仅密文态照片）
    if (await db.getMeta(kMetaE2eeEnabled) != '1') {
      return const PhotoBlobSyncOutcome(state: 'notActive');
    }
    // 门控二：DEK 不可用（密钥待恢复）→ 零网络
    if (await db.rs.cipherOrNull() == null) {
      return const PhotoBlobSyncOutcome(state: 'notActive');
    }
    final baseRaw = await db.getMeta(kMetaBaseUrl) ?? '';
    final token = await _tokenStore?.read() ?? await db.getMeta(kMetaToken) ?? '';
    if (baseRaw.isEmpty || token.isEmpty) {
      return const PhotoBlobSyncOutcome(state: 'notActive');
    }
    final Uri base;
    try {
      base = Uri.parse(baseRaw);
    } on FormatException {
      return const PhotoBlobSyncOutcome(state: 'notActive');
    }

    // 收集：按**作用域**分组（null=私有；g_*=家庭共享——一行可属多组，V3）。
    // 仅密文态照片（fek!=null）进通道；明文态永不进。
    final byScope = <String?, Set<String>>{};
    for (final table in _photoTables) {
      for (final row in await db.rs.scan(table)) {
        final groups = RowStore.splitGroups(row['group_id'] as String?);
        final scopes = groups.isEmpty ? const <String?>[null] : groups;
        for (final p in parsePhotoMeta(row['photo_meta'] as String?)) {
          if (p.fek == null) continue;
          for (final gid in scopes) {
            (byScope[gid] ??= <String>{}).add(p.file);
          }
        }
      }
    }
    if (byScope.isEmpty) {
      // 无照片也要排水（CR-A2-013）：过期删除队列独立于 push/pull
      final deleted = await _flushBlobDeletes(base, token);
      return PhotoBlobSyncOutcome(state: 'ok', deleted: deleted);
    }

    var pushed = 0;
    var pulled = 0;
    var dropped = 0;
    try {
      for (final scope in byScope.entries) {
        final gid = scope.key;
        final localHas = <String>[];
        final localMissing = <String>[];
        for (final h in scope.value) {
          if (await store.exists(h)) {
            localHas.add(h);
          } else {
            localMissing.add(h);
          }
        }

        // 拉取：本地无 & 云端有 → get → sha256 校验 → writeRaw
        // （CR-A2-013：校验失败的块进黑名单，TTL 内不再 query/get——防每轮固定往返）
        if (localMissing.isNotEmpty) {
          final droppedSet = await _droppedMap();
          final candidates = [
            for (final h in localMissing)
              if (!droppedSet.containsKey(h)) h,
          ];
          for (final qBatch in _batches(candidates, photoBlobQueryBatch())) {
            final q = await client.blobsQuery(base, token, qBatch, groupId: gid);
            for (final gBatch in _batches(q.found, photoBlobGetBatch())) {
              final blobs = await client.blobsGet(base, token, gBatch, groupId: gid);
              for (final b in blobs) {
                final bytes = Uint8List.fromList(utf8.encode(b.payload));
                if (sha256.convert(bytes).toString() != b.hash) {
                  dropped++; // 内容寻址不符：丢弃（可能传输损坏/恶意投喂）
                  await _markDropped(b.hash);
                  continue;
                }
                await store.writeRaw(b.hash, bytes);
                await _clearDropped(b.hash); // 成功拉取=云端已修复，移出黑名单
                pulled++;
              }
            }
          }
        }

        // 推送：本地有 & 云端 missing → 读密文信封字节 → 分批 push
        if (localHas.isNotEmpty) {
          final cloudMissing = <String>[];
          for (final qBatch in _batches(localHas, photoBlobQueryBatch())) {
            final q = await client.blobsQuery(base, token, qBatch, groupId: gid);
            cloudMissing.addAll(q.missing);
          }
          var batch = <({String hash, String payload})>[];
          var batchBytes = 0;
          Future<void> flush() async {
            if (batch.isEmpty) return;
            final r = await client.blobsPush(base, token, batch, groupId: gid);
            pushed += r.applied + r.skipped; // server 接受即完成职责
            batch = [];
            batchBytes = 0;
          }

          for (final h in cloudMissing) {
            final bytes = await store.read(h); // 密文信封裸读（fek=null 不解密）
            if (bytes == null) continue; // 竞态删除：photo_meta 是事实源，下轮再看
            final payload = utf8.decode(bytes);
            // 计数与字节双上限分批（字节上限防大图批量触 server bodyLimit 413）
            if (batch.isNotEmpty &&
                (batch.length >= photoBlobPushBatch() ||
                    batchBytes + bytes.length > photoBlobPushBatchBytes())) {
              await flush();
            }
            batch.add((hash: h, payload: payload));
            batchBytes += bytes.length;
          }
          await flush();
        }
      }

      // 云端删除排水（CR-A2-013）：过宽限期条目批量删除（失败保留下轮重试）
      final deleted = await _flushBlobDeletes(base, token);

      return PhotoBlobSyncOutcome(
          state: 'ok', pushed: pushed, pulled: pulled, dropped: dropped,
          deleted: deleted);
    } on SyncApiException catch (e) {
      // 失败保留已完成计数（幂等重试安全）；不抛——调用方降级 warning
      return PhotoBlobSyncOutcome(
          state: 'failed',
          pushed: pushed,
          pulled: pulled,
          dropped: dropped,
          error: e.message);
    }
  }

  /// 云端删除排水（审查 CR-A2-013）：取过宽限期的队列条目批量 delete，
  /// 成功从队列移除；403/404（权限丧失/旧 server 无路由）视为终止性丢弃该批；
  /// 其余失败保留、下轮重试（队列损坏容错=清空重建，最坏少一次清理）。
  Future<int> _flushBlobDeletes(Uri base, String token) async {
    final raw = await db.getMeta(kMetaPhotoBlobTombstones);
    if (raw == null || raw.isEmpty) return 0;
    List<Map<String, dynamic>> entries;
    try {
      entries = [
        for (final e in jsonDecode(raw) as List)
          Map<String, dynamic>.from(e as Map),
      ];
    } catch (_) {
      await db.setMeta(kMetaPhotoBlobTombstones, null); // 损坏容错：清空
      return 0;
    }
    final cutoff = DateTime.now().toUtc().subtract(photoBlobDeleteGrace());
    final byScope = <String?, List<Map<String, dynamic>>>{};
    final keep = <Map<String, dynamic>>[];
    for (final e in entries) {
      final at = DateTime.tryParse(e['at'] as String? ?? '');
      if (at != null && at.toUtc().isBefore(cutoff)) {
        (byScope[e['g'] as String?] ??= []).add(e);
      } else {
        keep.add(e);
      }
    }
    if (byScope.isEmpty) return 0;

    var deleted = 0;
    for (final scope in byScope.entries) {
      final hashes = [for (final e in scope.value) e['h'] as String];
      for (final batch in _batches(hashes, photoBlobGetBatch())) {
        try {
          deleted +=
              await client.blobsDelete(base, token, batch, groupId: scope.key);
        } on SyncApiException catch (e) {
          if (e.status == 403 || e.status == 404) {
            continue; // 终止性：权限丧失/旧 server 无路由——丢弃该批
          }
          for (final h in batch) {
            keep.add(scope.value.firstWhere((x) => x['h'] == h));
          }
        }
      }
    }
    await db.setMeta(
        kMetaPhotoBlobTombstones, keep.isEmpty ? null : jsonEncode(keep));
    return deleted;
  }

  /// 校验失败黑名单读取（含 TTL 过期清理，CR-A2-013）
  Future<Map<String, String>> _droppedMap() async {
    final raw = await db.getMeta(kMetaPhotoBlobDropped);
    if (raw == null || raw.isEmpty) return {};
    try {
      final m = Map<String, String>.from(jsonDecode(raw) as Map);
      final cutoff = DateTime.now().toUtc().subtract(photoBlobDroppedTtl());
      final kept = <String, String>{};
      for (final e in m.entries) {
        final at = DateTime.tryParse(e.value);
        if (at != null && at.toUtc().isAfter(cutoff)) kept[e.key] = e.value;
      }
      if (kept.length != m.length) {
        await db.setMeta(
            kMetaPhotoBlobDropped, kept.isEmpty ? null : jsonEncode(kept));
      }
      return kept;
    } catch (_) {
      await db.setMeta(kMetaPhotoBlobDropped, null); // 损坏容错
      return {};
    }
  }

  /// 记录校验失败的块（FIFO 容量上限防无限增长）
  Future<void> _markDropped(String hash) async {
    final m = await _droppedMap();
    m[hash] = nowUtcIso();
    final cap = photoBlobDroppedMax();
    final out = m.length > cap ? Map.fromEntries(m.entries.take(cap)) : m;
    await db.setMeta(kMetaPhotoBlobDropped, jsonEncode(out));
  }

  /// 成功拉取后清除黑名单条目（云端已修复）
  Future<void> _clearDropped(String hash) async {
    final m = await _droppedMap();
    if (m.remove(hash) != null) {
      await db.setMeta(kMetaPhotoBlobDropped, m.isEmpty ? null : jsonEncode(m));
    }
  }

  static Iterable<List<String>> _batches(List<String> items, int size) sync* {
    for (var i = 0; i < items.length; i += size) {
      yield items.sublist(i, math.min(i + size, items.length));
    }
  }
}
