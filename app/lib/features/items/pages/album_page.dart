/// 相册页（2026-10-15 D 件立；2026-10-16 2b 相册语义重定义）：**独立隐私
/// 照片库**——records 路由 `album_photos`（每行一张照片，e2eeOnly 密文
/// 管道）；不再聚合业务照片（物品/检查/证件等照片留在各自记录附件区）。
/// 读取一律走 PhotoService 统一件（本地命中零网络、miss 按需云端拉取）。
library;

import 'dart:typed_data';
import 'dart:io' show File;

import 'package:file_selector/file_selector.dart' show openFile;
import 'package:open_filex/open_filex.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/config.dart';
import '../../../core/file_mime.dart' show mimeForFileName;
import '../../../core/photo_source.dart'
    show pickPhotoSource, pickVideoSource, kVideoExt;
import '../../../core/theme.dart';
import '../../../core/time.dart' show nowUtcIso;
import '../../../core/ui.dart';
import '../../../core/uuid.dart' show newUuid;
import '../../../data/entities.dart' show AlbumPhotoEntry;
import '../../../data/app_db.dart' show AppDb;
import '../../../l10n/app_localizations.dart';
import '../../ledger/providers.dart' show dbProvider;
import '../photo_service.dart' show PhotoService;
import '../photo_store.dart';
import '../providers.dart' show itemPhotoStoreProvider, photoServiceProvider;

/// 相册条目（一张照片/视频/录音/文件——验收批 2026-10-19 四类升级）
class AlbumEntry {
  final String uuid; // 所属 album_photos 行（删除用）
  final ItemPhotoMetaEntry photo;
  final String monthKey; // 'yyyy-MM'（按行 created_at 本地月）
  final String? note; // 可选备注
  final bool isVideo; // 视频条目（图标格+share 播放；照片格默认）
  final bool isFile; // 文件条目（非视频的 kind='file'：录音/文档——图标格+share）

  /// 音频条目（isFile 子集——m4a/mp3 等扩展）
  bool get isAudio {
    if (!isFile || isVideo) return false;
    return const {
      'm4a',
      'mp3',
      'aac',
      'wav',
      'ogg',
    }.contains(_extOf(note ?? photo.file));
  }

  /// 显示名（统一件）：原文件名优先（文件/视频录入时存于 photo_meta
  /// 的 note——**行顶层 note 是预留位，生产恒空**，2026-10-26 验收批
  /// 实锚：三处误读顶层 note 导致文档不显名）。可空：无原始名时调用方
  /// 回退各自语义（照片=分类词·日期；文档行=哈希名）。
  String? get displayName {
    final pn = photo.note;
    if (pn != null && pn.isNotEmpty) return pn;
    if (note != null && note!.isNotEmpty) return note;
    return null;
  }

  const AlbumEntry({
    required this.uuid,
    required this.photo,
    required this.monthKey,
    this.note,
    this.isVideo = false,
    this.isFile = false,
  });

  /// records 行→条目（photoMeta 解析+四类判定；空/损坏行返回 null）。
  /// albumProvider 与保险箱行构造共用（2026-10-26 箱内动作面批提取，
  /// 消除类型判定第二份实现）。
  static AlbumEntry? fromRow(Map<String, Object?> j) {
    final e = AlbumPhotoEntry.fromWire(j);
    final photos = parsePhotoMeta(e.photoMeta);
    if (photos.isEmpty) return null; // 容错：空/损坏行跳过
    final p = photos.first;
    final isFile = p.isFile;
    final isVideo = isFile && kVideoExt.contains(_extOf(p.note ?? p.file));
    return AlbumEntry(
      uuid: e.uuid,
      photo: p,
      monthKey: e.createdAt.substring(0, 7), // yyyy-MM（ISO 截取）
      note: e.note,
      isVideo: isVideo,
      isFile: isFile && !isVideo,
    );
  }
}

/// 相册数据源（album_photos 单表扫描——量级=隐私照片数，本地解密后过滤）
final albumProvider = FutureProvider.autoDispose<List<AlbumEntry>>((ref) async {
  final db = ref.watch(dbProvider);
  final out = <AlbumEntry>[];
  for (final j in await db.rs.scan('album_photos')) {
    if (j['deleted'] == true) continue;
    final e = AlbumEntry.fromRow(j);
    if (e != null) out.add(e);
  }
  out.sort((a, b) => b.monthKey.compareTo(a.monthKey)); // 新月在前
  return out;
});

String _extOf(String name) {
  final dot = name.lastIndexOf('.');
  return dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
}

/// 添加珍藏（验收批 2026-10-19 四类升级：照片/视频/录音/文件——原相册
/// 仅照片）。底部弹层带格式说明（用户验收反馈「支持哪些格式应有说明」）；
/// 录音为弹层内两态（开始→停止落库）。底层与物品附件同链：store.save FEK
/// 加密+album_photos 行（kind 语义同 photo_meta：photo/file）。
/// 添加资料媒体条目（批A3 验收修订：[kind] 必填——外层选择器
/// showDataAddPicker 一级直达；原内置四选弹层撤（无生产调用+复用规范：
/// 类型选择器唯一份）。
Future<void> addAlbumPhoto(BuildContext context, WidgetRef ref,
    {required String kind}) async {
  final l10n = AppLocalizations.of(context)!;
  switch (kind) {
    case 'photo':
      final picked = await pickPhotoSource(context);
      if (picked == null) return;
      await _saveKeepsake(ref, picked.bytes, picked.ext);
    case 'video':
      final picked = await pickVideoSource(context);
      if (picked == null) return;
      if (picked.bytes.length > attachmentMaxBytes()) {
        if (context.mounted) {
          showAppSnackBar(context, message: l10n.attachTooLarge, isError: true);
        }
        return;
      }
      await _saveKeepsake(
        ref,
        picked.bytes,
        picked.ext,
        note: '视频-${_nowLabel()}.${picked.ext}',
        isFile: true,
      );
    case 'file':
      final picked = await openFile();
      if (picked == null) return;
      final ext = (picked.name.split('.').lastOrNull ?? '').toLowerCase();
      if (!attachmentExts().contains(ext)) {
        if (context.mounted) {
          showAppSnackBar(
            context,
            message: l10n.attachBadType(ext),
            isError: true,
          );
        }
        return;
      }
      await _saveKeepsake(
        ref,
        await picked.readAsBytes(),
        ext,
        note: picked.name,
        isFile: true,
      );
    case 'rec':
      await _showAlbumRecorder(context, ref);
  }
}

String _nowLabel() {
  final t = DateTime.now();
  String p2(int v) => v.toString().padLeft(2, '0');
  return '${t.month}-${t.day} ${p2(t.hour)}:${p2(t.minute)}';
}

/// 录音两态弹层：开始 →（录音中）→ 停止并保存（aacLc/m4a——附件同规格）
Future<void> _showAlbumRecorder(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;
  final recorder = AudioRecorder();
  bool recording = false;
  DateTime? start;
  await showKeyboardSafeDialog<void>(
    context: context,
    builder: (dctx) => StatefulBuilder(
      builder: (dctx, setD) {
        Future<void> toggle() async {
          if (recording) {
            final path = await recorder.stop();
            if (!dctx.mounted) return;
            Navigator.pop(dctx);
            if (path == null) return;
            final bytes = await File(path).readAsBytes();
            await _saveKeepsake(
              ref,
              bytes,
              'm4a',
              note: '录音-${_recLabelOf(start)}.m4a',
              isFile: true,
            );
            return;
          }
          if (!await recorder.hasPermission()) {
            if (dctx.mounted) {
              showAppSnackBar(
                dctx,
                message: l10n.attachMicDenied,
                isError: true,
              );
            }
            return;
          }
          final tmp = await getTemporaryDirectory();
          start = DateTime.now();
          await recorder.start(
            const RecordConfig(encoder: AudioEncoder.aacLc),
            path: '${tmp.path}/album-rec-${start!.millisecondsSinceEpoch}.m4a',
          );
          setD(() => recording = true);
        }

        return AlertDialog(
          title: Text(l10n.attachAddRec),
          content: Text(
            recording ? l10n.albumRecRunning : l10n.albumRecHint,
            style: textCaption(dctx),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                if (recording) await recorder.stop(); // 取消=弃音
                if (dctx.mounted) Navigator.pop(dctx);
              },
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: toggle,
              child: Text(recording ? l10n.attachRecStop : l10n.albumRecStart),
            ),
          ],
        );
      },
    ),
  );
  recorder.dispose();
}

String _recLabelOf(DateTime? t) => t == null
    ? ''
    : '${t.month}-${t.day} ${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// 统一落库（四来源共用：FEK 加密+album_photos 行；note=文件/录音原名；
/// [isFile] 视频/录音/文件=true（kind='file'），照片=false（kind='photo'——
/// 珍藏页视频判定按 isFile+扩展名分流）。
Future<void> _saveKeepsake(
  WidgetRef ref,
  Uint8List bytes,
  String ext, {
  String? note,
  bool isFile = false,
}) async {
  final store = await ref.read(itemPhotoStoreProvider.future);
  final saved = await store.save(bytes, ext: ext);
  final now = nowUtcIso();
  await ref
      .read(dbProvider)
      .rs
      .put(
        'album_photos',
        AlbumPhotoEntry(
          uuid: newUuid(),
          createdAt: now,
          updatedAt: now,
          photoMeta:
              encodePhotoMeta([
                ItemPhotoMetaEntry(
                  file: saved.file,
                  fek: saved.fek,
                  kind: isFile ? 'file' : 'photo',
                  note: note,
                ),
              ]) ??
              '[]',
        ).toWire(),
      );
  ref.invalidate(albumProvider);
}

/// 删除相册照片（双重显式=打开全屏+点删除，同照片预览先例不再二次确认）：
/// soft delete 行 + 物理删文件（photoSvc 统一接口）。
/// 核心纯参数（可单测）；UI 薄壳在下（ref 包装）。
Future<void> deleteAlbumPhotoRow(
  AppDb db,
  PhotoService svc,
  AlbumEntry e,
) async {
  await svc.delete(e.photo);
  await db.rs.touchDeleted('album_photos', e.uuid, true, nowUtcIso());
}

Future<void> deleteAlbumPhoto(WidgetRef ref, AlbumEntry e) async {
  await deleteAlbumPhotoRow(
    ref.read(dbProvider),
    ref.read(photoServiceProvider),
    e,
  );
  ref.invalidate(albumProvider);
}

/// 缩略图进程级缓存（照 items_page _leadingThumbs 模式——key=file 唯一）
final _thumbCache = <String, Future<Uint8List?>>{};
Future<Uint8List?> _rememberThumb(String key, Future<Uint8List?> f) {
  if (_thumbCache.length >= kThumbCacheCap && !_thumbCache.containsKey(key)) {
    _thumbCache.remove(_thumbCache.keys.first);
  }
  late final Future<Uint8List?> tracked;
  tracked = f.then((v) {
    if (v == null && identical(_thumbCache[key], tracked)) {
      _thumbCache.remove(key); // null 不缓存（下次重试）
    }
    return v;
  });
  return _thumbCache.putIfAbsent(key, () => tracked);
}

class AlbumPage extends ConsumerWidget {
  const AlbumPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final entries = ref.watch(albumProvider).valueOrNull;

    if (entries == null) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2));
    }
    if (entries.isEmpty) {
      return EmptyState(
        icon: Icons.photo_library_outlined,
        message: l10n.albumEmpty,
      );
    }

    // 按月分组（保序）
    final months = <String, List<AlbumEntry>>{};
    for (final e in entries) {
      months.putIfAbsent(e.monthKey, () => []).add(e);
    }
    final svc = ref.read(photoServiceProvider);

    return ListView.builder(
      padding: EdgeInsets.only(bottom: listBottomPadding()),
      itemCount: months.length,
      itemBuilder: (_, mi) {
        final month = months.keys.elementAt(mi);
        final list = months[month]!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                sectionPadding(),
                rowGap(),
                sectionPadding(),
                fineGap(),
              ),
              child: Text(
                '$month（${list.length}）',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: fontSizeMd(),
                ),
              ),
            ),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: sectionPadding()),
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: albumCellExtent(),
                mainAxisSpacing: fineGap(),
                crossAxisSpacing: fineGap(),
              ),
              itemCount: list.length,
              itemBuilder: (_, i) => _cell(context, ref, svc, list[i]),
            ),
          ],
        );
      },
    );
  }

  Widget _cell(
    BuildContext context,
    WidgetRef ref,
    PhotoService svc,
    AlbumEntry e,
  ) {
    // 视频/录音/文件格：图标+角标（不做缩略图解码——非图像字节）
    if (e.isVideo || e.isFile) {
      final (icon, badge) = e.isVideo
          ? (Icons.play_circle_outline, Icons.videocam_outlined)
          : (e.isAudio
                ? (Icons.graphic_eq, Icons.mic_outlined)
                : (Icons.description_outlined, Icons.attach_file_outlined));
      return InkWell(
        onTap: () => openAlbumEntry(context, ref, e),
        borderRadius: BorderRadius.circular(radiusCard()),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radiusCard()),
          child: Container(
            color: Theme.of(context).colorScheme.surfaceContainerHigh,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  icon,
                  size: albumCellExtent() * 0.42,
                  color: context.tokens.textTertiary,
                ),
                Positioned(
                  right: fineGap(),
                  bottom: fineGap(),
                  child: Icon(
                    badge,
                    size: fontSizeMd(),
                    color: context.tokens.textTertiary,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return InkWell(
      onTap: () => openAlbumEntry(context, ref, e),
      borderRadius: BorderRadius.circular(radiusCard()),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radiusCard()),
        child: FutureBuilder<Uint8List?>(
          // 验收批 2026-10-18：格视图走缩略图（原图解码 N×MB=滑入卡顿
          // 实锚）；sidecar 命中零重采样，首次生成后常驻
          future: _rememberThumb(e.photo.file, svc.thumbOf(e.photo)),
          builder: (_, snap) {
            final bytes = snap.data;
            if (bytes == null) {
              return Container(
                color: Theme.of(context).colorScheme.surfaceContainerHigh,
                child: Icon(
                  Icons.image_not_supported_outlined,
                  size: albumCellExtent() * 0.3,
                  color: context.tokens.textTertiary,
                ),
              );
            }
            return Image.memory(
              bytes,
              fit: BoxFit.cover,
              gaplessPlayback: true, // 网格重排不闪
              errorBuilder: (_, _, _) => Container(
                color: Theme.of(context).colorScheme.surfaceContainerHigh,
              ),
            );
          },
        ),
      ),
    );
  }

  /// 全屏查看与媒体打开已提为公开统一件 openAlbumEntry（2026-10-26
  /// 箱内动作面批：资料格与保险箱行共用，见下方顶层函数区）。
}

/// 统一打开链（2026-10-26 箱内动作面批提取为公开件）：照片=全屏缩放页
/// （删除入口）；视频/录音/文件=系统查看器（open_filex 直开，无查看器
/// 回退 share 面板；web=share 下载面板）。资料格 _cell 与保险箱行共用。
Future<void> openAlbumEntry(
    BuildContext context, WidgetRef ref, AlbumEntry e) async {
  if (e.isVideo || e.isFile) {
    await _openMediaEntry(context, ref, e);
    return;
  }
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) =>
          _PhotoViewPage(entry: e, svc: ref.read(photoServiceProvider)),
    ),
  );
}

/// 打开前置：读字节 + 缺失提示（视频/文件共用，重复块门禁合并 2026-10-20）。
Future<Uint8List?> _readForOpen(
  BuildContext context,
  WidgetRef ref,
  AlbumEntry e,
) async {
  final l10n = AppLocalizations.of(context)!;
  final bytes = await ref.read(photoServiceProvider).read(e.photo);
  if (bytes == null && context.mounted) {
    showAppSnackBar(context, message: l10n.photoFileMissing, isError: true);
  }
  return bytes;
}

/// web：share_plus 走浏览器下载/分享面板（无 open_filex 通道）。
Future<bool> _shareOnWeb(Uint8List bytes, AlbumEntry e) async {
  if (!kIsWeb) return false;
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile.fromData(bytes, name: e.photo.note ?? e.photo.file)],
    ),
  );
  return true;
}

/// 临时文件还原原名（open_filex 直开前置）。
Future<String> _writeTemp(Uint8List bytes, String name, String subdir) async {
  final tmp = await getTemporaryDirectory();
  final f = File('${tmp.path}/$subdir/$name');
  await f.parent.create(recursive: true);
  await f.writeAsBytes(bytes, flush: true);
  return f.path;
}

/// 视频/文件/录音打开（open_filex 直开；无对应 App 回退 share 面板）。
Future<void> _openMediaEntry(
    BuildContext context, WidgetRef ref, AlbumEntry e) async {
  final bytes = await _readForOpen(context, ref, e);
  if (bytes == null) return;
  if (await _shareOnWeb(bytes, e)) return;
  final name = (e.photo.note == null || e.photo.note!.isEmpty)
      ? e.photo.file
      : e.photo.note!;
  final path = await _writeTemp(
    bytes,
    name,
    e.isVideo ? 'album-vid' : 'album-file',
  );
  // 验收批 2026-10-18 A 方案：open_filex 直开（查看器/播放器）
  final r = await OpenFilex.open(path, type: mimeForFileName(name));
  if (r.type != ResultType.done && context.mounted) {
    await SharePlus.instance.share(ShareParams(files: [XFile(path)]));
  }
}

/// 全屏照片页（InteractiveViewer 缩放；删除钮在 AppBar——打开+点删=双重显式）
class _PhotoViewPage extends ConsumerStatefulWidget {
  const _PhotoViewPage({required this.entry, required this.svc});

  final AlbumEntry entry;
  final PhotoService svc;

  @override
  ConsumerState<_PhotoViewPage> createState() => _PhotoViewPageState();
}

class _PhotoViewPageState extends ConsumerState<_PhotoViewPage> {
  Uint8List? _bytes;

  @override
  void initState() {
    super.initState();
    widget.svc.read(widget.entry.photo).then((b) {
      if (mounted) setState(() => _bytes = b);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final e = widget.entry;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          e.note ?? e.monthKey,
          style: const TextStyle(color: Colors.white),
        ),
        actions: [
          IconButton(
            tooltip: l10n.deleteItem,
            icon: const Icon(Icons.delete_outline, color: Colors.white70),
            onPressed: () async {
              final nav = Navigator.of(context); // await 前取（防跨 async gap）
              await deleteAlbumPhoto(ref, e);
              nav.pop(); // 回相册页（数据已失效重建）
            },
          ),
        ],
      ),
      body: _bytes == null
          ? const Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : Center(
              child: InteractiveViewer(
                maxScale: 8,
                child: Image.memory(
                  _bytes!,
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                ),
              ),
            ),
    );
  }
}
