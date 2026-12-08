/// 照片墙字段统一件（2026-10-15 附件跨域批·dup 闸执法产物——
/// exam_photo_section 与 item_form 两份内联复制撞闸即提）：
/// 小节标题 + 横向缩略图列表 + 添加格；缩略图构建与添加动作注入
/// （各域的预览/删除细节差异点），结构/间距/加号格单源。
library;

import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../core/config.dart';
import '../../l10n/app_localizations.dart';
import '../../core/theme.dart';
import 'photo_service.dart' show PhotoService;
import 'photo_store.dart' show ItemPhotoMetaEntry;

class PhotoWallField extends StatelessWidget {
  const PhotoWallField({
    super.key,
    required this.photos,
    required this.thumb,
    this.onAdd,
    this.hideTitle = false,
    this.hideAdd = false,
  });

  /// 照片条目（调用方已滤附件——kind 分流职责在字段层）
  final List<ItemPhotoMetaEntry> photos;

  /// 缩略图格构建（含点击预览/删除等域内行为）
  final Widget Function(ItemPhotoMetaEntry p) thumb;

  /// 添加动作；null=不可用（store 未就绪等）
  final VoidCallback? onAdd;

  /// 隐藏小节标题（2026-10-16 附件统一批：AttachmentField 统一区自带
  /// 「附件」标题时墙不再重复「照片」——独立使用场景仍默认显示）
  final bool hideTitle;

  /// 隐藏尾部加号格（2026-10-16 验收批：AttachmentField 四类添加入口
  /// 统一到四格按钮行——墙内加号格撤，避免双入口）
  final bool hideAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // 空照片+隐藏加号格 → 整体 shrink（验收批 2026-10-18：附件区「附件」
    // 标签与四格按钮间空墙占位 ~100px 大间隙实锚）
    if (photos.isEmpty && hideAdd) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!hideTitle) ...[
          Text(l10n.photoSectionTitle,
              style: TextStyle(
                  fontSize: fontSizeXs(), color: context.tokens.textDisabled)),
          SizedBox(height: tightGap()),
        ],
        SizedBox(
          height: thumbSize() + photoRowPad() * 2,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final p in photos)
                Padding(
                    padding: EdgeInsets.only(right: tightGap()), child: thumb(p)),
              if (!hideAdd)
                InkWell(
                  onTap: onAdd,
                borderRadius: BorderRadius.circular(radiusThumb()),
                child: Container(
                  width: thumbSize(),
                  height: thumbSize(),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(radiusThumb()),
                    border: Border.all(color: context.tokens.outlineSubtle),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_a_photo_outlined,
                          size: 22, color: context.tokens.textTertiary),
                      SizedBox(height: fineGap()),
                      Text(l10n.photoAdd, style: textCaption(context)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}


/// 缩略图格构建（照片墙统一件配套——exam/item_form 两份 thumb 近同撞闸即提）：
/// 进程级缓存（key=file；null 不缓存防钉死——CR-B3-013）+按需云端拉取
/// （PhotoService 统一件）+缺图占位（[placeholder] 文案行）。
/// [onPreview]=点击已加载图的预览动作（域内弹层差异点）。
Widget buildPhotoThumb(
  BuildContext context,
  Map<String, Future<Uint8List?>> cache,
  PhotoService photoSvc,
  ItemPhotoMetaEntry p, {
  String? groupId,
  VoidCallback? onPreview,
  required (String, String) placeholder, // (缺图标签, 缺图提示)
}) {
  late final Future<Uint8List?> f;
  // 验收批 2026-10-18：缩略图通道（原图解码 N×MB 卡顿实锚——格视图一律
  // thumbOf：sidecar 命中直返/miss 重采样落盘）
  f = cache.putIfAbsent(
      p.file,
      () => photoSvc.thumbOf(p, groupId: groupId).then((v) {
            // null（离线/密钥未就绪/失败）不缓存——下次重建重试；
            // identical 防误删已顶替的新 entry（CR-B4-011）
            if (v == null && identical(cache[p.file], f)) {
              cache.remove(p.file);
            }
            return v;
          }));
  return FutureBuilder<Uint8List?>(
    future: f,
    builder: (_, snap) {
      if (snap.connectionState != ConnectionState.done) {
        return SizedBox(
          width: thumbSize(),
          height: thumbSize(),
          child: Center(
              child: SizedBox(
                  width: progressSize(),
                  height: progressSize(),
                  child: const CircularProgressIndicator(strokeWidth: 2))),
        );
      }
      final bytes = snap.data;
      return InkWell(
        onTap: bytes == null ? null : onPreview,
        borderRadius: BorderRadius.circular(radiusThumb()),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radiusThumb()),
          // contain 全图缩放不裁剪不变形（留白处浅底，2026-08-31 负责人要求）
          child: Container(
            color: context.tokens.surfaceSunken,
            width: thumbSize(),
            height: thumbSize(),
            alignment: Alignment.center,
            child: bytes == null
                ? Tooltip(
                    message: placeholder.$2,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.image_not_supported_outlined,
                            size: fontSizeTitle(),
                            color: context.tokens.textTertiary),
                        SizedBox(height: fineGap()),
                        Text(placeholder.$1,
                            maxLines: 1,
                            style: TextStyle(
                                fontSize: fontSizeXs(),
                                color: context.tokens.textTertiary)),
                      ],
                    ),
                  )
                : Image.memory(bytes,
                    width: thumbSize(),
                    height: thumbSize(),
                    fit: BoxFit.contain,
                    gaplessPlayback: true),
          ),
        ),
      );
    },
  );
}
