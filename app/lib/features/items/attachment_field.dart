/// 附件统一件（2026-10-15 A 件立；2026-10-16 附件统一模型批重构）：
/// **四类附件单区管理**——照片（拍照/相册）/文本文件（PDF/word 等）/录音/视频。
/// 数据层零改动：photo_meta 条目 kind='photo'（照片）/'file'（其余三类，
/// ext 推断类型）——与 items 照片同管线（ItemPhotoStore.save=FEK 加密+
/// 内容寻址；云同步/按需拉取/FEK 迁移全部继承照片通道，零新通道）。
/// 打开（非照片）=PhotoService 读字节 → 临时目录还原原文件名 →
/// share_plus 系统面板（用户选查看器——零新依赖）。
///
/// 域差异点参数化（从各表单私有照片段收敛——重构只改 UI 层）：
/// - [groupId]：组作用域读/删（共享行照片按组上传，读路径必带）
/// - [onOcrWrite]：OCR「写入记录」回调（null=不显示 OCR 入口）
/// - [onPhotoRemove]：照片删除策略（null=立即物理删；item 表单传
///   延迟删——CR-B3-006 取消表单不落库，提前删文件留悬空引用）
library;

import 'dart:io' show File;
import 'dart:typed_data' show Uint8List;

import 'package:file_selector/file_selector.dart' show openFile;
import '../../core/clipboard.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:open_filex/open_filex.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/config.dart';
import '../../core/env.dart' show isInTestEnv;
import '../../core/file_mime.dart' show mimeForFileName;
import '../../core/photo_source.dart' show pickPhotoSource, pickVideoSource;
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../l10n/app_localizations.dart';
import '../help/ocr_feedback.dart' show sendOcrFeedback;
import '../health/ocr/text_recognizer.dart' show ocrRecognizerProvider;
import 'photo_preview.dart' show showPhotoPreviewDialog;
import 'photo_store.dart';
import 'photo_wall_field.dart';
import 'providers.dart' show itemPhotoStoreProvider, photoServiceProvider;

class AttachmentField extends ConsumerStatefulWidget {
  /// 混合形态（表单唯一挂载形态——2026-10-16 统一批：分段构造退役）：
  /// 直接传父级的 photo_meta 全量列表，内部按 kind 分流照片/文件，
  /// 变更回传全量（合并单点在统一件内）。
  const AttachmentField({
    super.key,
    required this.all,
    required this.onAllChanged,
    this.groupId,
    this.onOcrWrite,
    this.onPhotoRemove,
  });

  final List<ItemPhotoMetaEntry> all;
  final ValueChanged<List<ItemPhotoMetaEntry>> onAllChanged;

  /// 行归属组（共享行照片组作用域——CR-B4-004 同款）
  final String? groupId;

  /// OCR 写入记录回调（S2 同款门控：recognizer.supported 且非 null 才显示）
  final Future<void> Function(String ocrText)? onOcrWrite;

  /// 照片移除策略：统一件总是先移除列表条目；物理删除时机由宿主决定
  /// （null=立即删；item 表单传「新增未入库立即删/已入库延迟到保存成功」）
  final Future<void> Function(ItemPhotoMetaEntry p)? onPhotoRemove;

  @override
  ConsumerState<AttachmentField> createState() => _AttachmentFieldState();
}

class _AttachmentFieldState extends ConsumerState<AttachmentField> {
  bool _busy = false;
  // 平台 OCR 能力（一次读取——纯平台门控不随运行时变化）
  late final bool _ocrSupported =
      ref.read(ocrRecognizerProvider).supported;

  // 照片缩略图进程级缓存（key=file；null 不缓存防钉死——CR-B3-013 同款）
  final _thumbFutures = <String, Future<Uint8List?>>{};

  List<ItemPhotoMetaEntry> get _photos =>
      widget.all.where((x) => !x.isFile).toList();

  List<ItemPhotoMetaEntry> get _files =>
      widget.all.where((x) => x.isFile).toList();

  void _emitPhotos(List<ItemPhotoMetaEntry> photos) =>
      widget.onAllChanged([...photos, ..._files]);

  void _emitFiles(List<ItemPhotoMetaEntry> files) =>
      widget.onAllChanged([..._photos, ...files]);

  // ---- 照片（拍照/相册——来源统一选取，AGENTS 照片管线纪律）----

  Future<void> _addPhoto() async {
    if (_busy) return;
    // 先用 context（来源弹层在 await 前——免跨 async gap 用 context）
    final picked = await pickPhotoSource(context);
    if (picked == null) return;
    final store = await ref.read(itemPhotoStoreProvider.future);
    final saved = await store.save(picked.bytes, ext: picked.ext);
    if (!mounted) return;
    _thumbFutures[saved.file] = Future.value(picked.bytes); // 刚写入直接复用免重读
    _emitPhotos([
      ..._photos,
      ItemPhotoMetaEntry(file: saved.file, fek: saved.fek),
    ]);
  }

  Future<void> _previewPhoto(ItemPhotoMetaEntry p) async {
    final l10n = AppLocalizations.of(context)!;
    final photoSvc = ref.read(photoServiceProvider);
    // 统一接口：本地 miss→按需云端拉取（组行带 groupId，CR-B4-004）
    final bytes = await photoSvc.read(p, groupId: widget.groupId);
    if (!mounted) return;
    if (bytes == null) {
      showAppSnackBar(context, message: l10n.photoFileMissing, isError: true);
      return;
    }
    final recognizer = ref.read(ocrRecognizerProvider);
    final ocrEnabled = recognizer.supported && widget.onOcrWrite != null;
    await showPhotoPreviewDialog(
      context,
      bytes: bytes,
      note: p.note,
      recognize: ocrEnabled ? () => _recognize(bytes) : null,
      onOcrText: ocrEnabled ? (text) => _showOcrConfirm(text) : null,
      onDelete: () async {
        // 物理删除策略注入：null=立即删（exam/vault 语义）；item 表单
        // 传延迟删（CR-B3-006：取消表单不落库，提前删文件留悬空引用）
        await (widget.onPhotoRemove ?? _defaultPhotoRemove)(p);
        if (!mounted) return;
        _thumbFutures.remove(p.file);
        _emitPhotos(_photos.where((x) => x.file != p.file).toList());
      },
    );
  }

  Future<void> _defaultPhotoRemove(ItemPhotoMetaEntry p) async {
    await ref.read(photoServiceProvider).delete(p, groupId: widget.groupId);
  }

  // ---- OCR（S2 阶段一二：从 ExamPhotoSection 平移——纯 UI 链无域差异）----

  Future<String?> _recognize(Uint8List bytes) async {
    final l10n = AppLocalizations.of(context)!;
    final recognizer = ref.read(ocrRecognizerProvider);
    if (!recognizer.supported) {
      showAppSnackBar(context, message: l10n.ocrNotSupported);
      return null;
    }
    String? text;
    try {
      text = await recognizer.recognize(bytes);
    } catch (_) {
      text = null; // 契约：不抛；防御兜底
    }
    if (!mounted) return null;
    if (text == null) {
      showAppSnackBar(context, message: l10n.ocrFailed, isError: true);
      return null;
    }
    if (text.trim().isEmpty) {
      showAppSnackBar(context, message: l10n.ocrEmpty);
      return null;
    }
    return text;
  }

  Future<void> _showOcrConfirm(String initialText) async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(text: initialText);
    await showKeyboardSafeDialog<void>(
      context: context,
      builder: (octx) => AlertDialog(
        title: Text(l10n.ocrResultTitle),
        content: SizedBox(
          width: dialogWidth(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                maxLines: ocrEditorMaxLines(),
                style: TextStyle(fontFamily: 'monospace', fontSize: fontSizeSm()),
                decoration: const InputDecoration(border: OutlineInputBorder()),
              ),
              // OCR 质量反馈入口（2026-12-06 批：识别不准→mailto 主动反馈，
              // 官方仅用于改进算法——隐私政策「识别质量反馈」节）
              SizedBox(height: formGap()),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: InkWell(
                  borderRadius: BorderRadius.circular(4),
                  onTap: () {
                    Navigator.pop(octx);
                    sendOcrFeedback(context, ref);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      l10n.ocrFbLink,
                      style: Theme.of(octx).textTheme.bodySmall?.copyWith(
                            color: Theme.of(octx).colorScheme.primary,
                            decoration: TextDecoration.underline,
                          ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(octx),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              copyToClipboard(controller.text); // 二选一：复制（普通文本非敏感）
              Navigator.pop(octx);
            },
            child: Text(l10n.ocrCopy),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(octx);
              await widget.onOcrWrite?.call(controller.text); // 二选一：写入
            },
            child: Text(l10n.ocrWriteIn),
          ),
        ],
      ),
    );
    controller.dispose();
  }

  // ---- 录音（B 件 2026-10-15）----

  final _recorder = AudioRecorder();
  bool _recording = false;
  DateTime? _recStart;

  @override
  void dispose() {
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _toggleRecord() async {
    final l10n = AppLocalizations.of(context)!;
    if (_recording) {
      final path = await _recorder.stop();
      if (!mounted) return;
      setState(() => _recording = false);
      if (path == null) return;
      final bytes = await File(path).readAsBytes();
      await _saveBytes(bytes, 'm4a', '录音-${_recLabel(_recStart)}.m4a');
      return;
    }
    if (!await _recorder.hasPermission()) {
      if (mounted) {
        showAppSnackBar(context, message: l10n.attachMicDenied, isError: true);
      }
      return;
    }
    final tmp = await getTemporaryDirectory();
    final start = DateTime.now();
    await _recorder.start(
      const RecordConfig(encoder: AudioEncoder.aacLc),
      path: '${tmp.path}/attach-rec-${start.millisecondsSinceEpoch}.m4a',
    );
    setState(() {
      _recording = true;
      _recStart = start;
    });
  }

  String _recLabel(DateTime? t) => t == null
      ? ''
      : '${t.month}-${t.day} ${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  /// 字节落库共用（录音/文件选取两路同链：FEK 加密+photo_meta kind='file'）
  Future<void> _saveBytes(Uint8List bytes, String ext, String name) async {
    final store = await ref.read(itemPhotoStoreProvider.future);
    final saved = await store.save(bytes, ext: ext);
    if (!mounted) return;
    _emitFiles([
      ..._files,
      ItemPhotoMetaEntry(
        file: saved.file,
        fek: saved.fek,
        kind: 'file',
        note: name,
      ),
    ]);
  }

  /// 视频附件（C 件 2026-10-15）：统一视频来源（录像/相册）→ 大小前置
  /// 检查（128MB 对齐 server blob 上限——免整个上传后才 413）→ 落库
  Future<void> _addVideo() async {
    if (_busy || _recording) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    try {
      final picked = await pickVideoSource(context);
      if (picked == null) return;
      if (picked.bytes.length > attachmentMaxBytes()) {
        if (mounted) {
          showAppSnackBar(context, message: l10n.attachTooLarge, isError: true);
        }
        return;
      }
      await _saveBytes(
        picked.bytes,
        picked.ext,
        '视频-${_recLabel(DateTime.now())}.${picked.ext}',
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _add() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    try {
      final picked = await openFile();
      if (picked == null) return;
      final ext = (picked.name.split('.').lastOrNull ?? '').toLowerCase();
      if (!attachmentExts().contains(ext)) {
        if (mounted) {
          showAppSnackBar(
            context,
            message: l10n.attachBadType(ext),
            isError: true,
          );
        }
        return;
      }
      final bytes = await picked.readAsBytes();
      await _saveBytes(bytes, ext, picked.name);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// 打开（系统查看器/播放器直开——验收批 2026-10-18 A 方案 open_filex：
  /// 用户反馈「录音没有播放器」——share 面板绕一步；写临时文件还原原名后
  /// 系统打开。web 无 open_filex 通道保持 share）
  Future<void> _open(ItemPhotoMetaEntry a) async {
    final l10n = AppLocalizations.of(context)!;
    final bytes = await ref
        .read(photoServiceProvider)
        .read(a, groupId: widget.groupId);
    if (bytes == null) {
      if (mounted) {
        showAppSnackBar(context, message: l10n.photoFileMissing, isError: true);
      }
      return;
    }
    if (kIsWeb) {
      // web：share_plus 走下载/分享（浏览器能力面板）
      await SharePlus.instance.share(
        ShareParams(files: [XFile.fromData(bytes, name: a.note ?? a.file)]),
      );
      return;
    }
    final tmp = await getTemporaryDirectory();
    final name = (a.note == null || a.note!.isEmpty) ? a.file : a.note!;
    final f = File('${tmp.path}/attachments/$name');
    await f.parent.create(recursive: true);
    await f.writeAsBytes(bytes, flush: true);
    // mimeType 按扩展名推断（Android 打开无 MIME=「无法打开」实锚 2026-10-15）
    final mime = mimeForFileName(name);
    // 验收批 2026-10-18：share→open_filex 直开（系统查看器/播放器）
    final r = await OpenFilex.open(f.path, type: mime);
    if (r.type != ResultType.done && mounted) {
      // 无可打开 App 时回退 share 面板（用户仍可自选应用）
      await SharePlus.instance.share(
        ShareParams(files: [XFile(f.path, mimeType: mime)]),
      );
    }
  }

  /// 非照片条目图标（按扩展名推断：音频/视频/文本——统一区四类可辨）
  IconData _fileIcon(String name) {
    final ext = name.contains('.') ? name.split('.').last.toLowerCase() : '';
    if (const {'m4a', 'mp3', 'aac', 'wav', 'ogg'}.contains(ext)) {
      return Icons.mic_outlined;
    }
    if (const {'mp4', 'mov', 'm4v', 'webm'}.contains(ext)) {
      return Icons.videocam_outlined;
    }
    return Icons.description_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final photoSvc = ref.watch(photoServiceProvider);
    Widget thumb(ItemPhotoMetaEntry p) => buildPhotoThumb(
      context,
      _thumbFutures,
      photoSvc,
      p,
      groupId: widget.groupId,
      onPreview: () => _previewPhoto(p),
      placeholder: (l10n.photoMissing, l10n.photoMissingHint),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.attachSectionTitle,
          // 2026-12-06 UX 修复批（用户实锚「灰字误以为功能不可用」）：
          // 原 textDisabled=「禁用」视觉语言——功能区标题误用；改
          // textTertiary（辅助信息层级，非禁用语义）
          style: TextStyle(
            fontSize: fontSizeXs(),
            color: context.tokens.textTertiary,
          ),
        ),
        SizedBox(height: tightGap()),
        // 照片墙（2026-10-16 验收批：加号格撤——四类添加入口统一到下方
        // 四格按钮行，避免双入口）
        PhotoWallField(
          photos: _photos,
          thumb: thumb,
          hideAdd: true,
          hideTitle: true,
        ),
        // OCR 转文字引导（2026-12-06 UX 修复批·用户实锚「入口藏得深发现
        // 不了」：入口在 点缩略图→预览→右下 三级交互——有照片且平台
        // 支持时显示一行引导，可发现性直达）
        if (_photos.isNotEmpty && _ocrSupported)
          Padding(
            padding: EdgeInsets.only(top: fineGap()),
            child: Text(
              l10n.attachOcrHint,
              style: textCaption(context),
            ),
          ),
        SizedBox(height: formGap()),
        for (final a in _files)
          Padding(
            padding: EdgeInsets.only(bottom: fineGap()),
            child: Row(
              children: [
                Icon(
                  _fileIcon(a.note ?? a.file),
                  size: fontSizeMd(),
                  color: context.tokens.textTertiary,
                ),
                SizedBox(width: fineGap()),
                Expanded(
                  child: Text(
                    a.note ?? a.file,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textBodySecondary(context),
                  ),
                ),
                IconButton(
                  tooltip: l10n.attachOpen,
                  icon: const Icon(Icons.open_in_new, size: 18),
                  onPressed: () => _open(a),
                ),
                IconButton(
                  tooltip: l10n.deleteItem,
                  icon: Icon(
                    Icons.delete_outline,
                    size: 18,
                    color: context.tokens.dangerBright,
                  ),
                  onPressed: () => _emitFiles([..._files]..remove(a)),
                ),
              ],
            ),
          ),
        // 四类添加入口（2026-10-16 验收批：外形统一的四格——照片/视频/
        // 录音/文件各一格；录音/视频测试环境不渲染（插件通道限制同前）
        Row(
          children: [
            Expanded(
              child: _addTile(
                Icons.add_a_photo_outlined,
                l10n.attachAddPhoto,
                _busy ? null : _addPhoto,
              ),
            ),
            SizedBox(width: fineGap()),
            if (!isInTestEnv) ...[
              Expanded(
                child: _addTile(
                  Icons.videocam_outlined,
                  l10n.attachAddVideo,
                  _busy ? null : _addVideo,
                ),
              ),
              SizedBox(width: fineGap()),
              Expanded(
                child: _recording
                    ? _addTile(
                        Icons.stop_circle_outlined,
                        l10n.attachRecStop,
                        _toggleRecord,
                        color: Theme.of(context).colorScheme.error,
                      )
                    : _addTile(
                        Icons.mic_none_outlined,
                        l10n.attachAddRec,
                        _toggleRecord,
                      ),
              ),
              SizedBox(width: fineGap()),
            ],
            Expanded(
              child: _addTile(
                Icons.note_add_outlined,
                l10n.attachAddFile,
                _busy ? null : _add,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// 添加格（四类统一外形：图标上/文字下，圆角描边格——照片墙加号格同源）
  Widget _addTile(
    IconData icon,
    String label,
    VoidCallback? onTap, {
    Color? color,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(radiusThumb()),
      child: Container(
        height: attachmentTileHeight(),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radiusThumb()),
          border: Border.all(color: context.tokens.outlineSubtle),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: fontSizeTitle(),
              color: color ?? context.tokens.textTertiary,
            ),
            SizedBox(height: fineGap()),
            // 2026-12-06 UX 修复批：caption→bodySecondary——按钮格文字是
            // 可操作入口（淡 caption 参与「不可用」误读的组合观感）
            Text(label, maxLines: 1, style: textBodySecondary(context)),
          ],
        ),
      ),
    );
  }
}
