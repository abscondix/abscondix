/// 照片来源统一选取模块（2026-10-02 问题②批：全库唯一照片入口）。
///
/// 背景：此前 4 处照片选取全用 file_selector.openFile（桌面式文件选择器），
/// 移动端只能选已有图片、无拍照通道（用户实锚：物品照片想拍不能拍）。
/// 本模块=唯一来源选取器：
/// - 移动端（Android/iOS）：底部弹层「拍照 / 从相册选择」（image_picker；
///   拍照走系统相机 intent，Android 免 CAMERA 权限；iOS Info.plist 两键已备）
/// - 桌面/Web：系统文件选择（沿用 file_selector，行为与旧版一致）
/// 返回 `(bytes, ext)`——下游统一走 ItemPhotoStore.save（FEK 管线不动）。
///
/// 纪律（AGENTS「照片统一管线」节）：新增照片入口**一律走本模块**，禁止
/// 直连 openFile / image_picker；文件选择类需求（CSV 导入等非照片）仍用
/// file_selector。
library;

import 'package:file_selector/file_selector.dart' show XTypeGroup, openFile;
import 'package:flutter/foundation.dart' show Uint8List, visibleForTesting;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../l10n/app_localizations.dart';
import 'config.dart';
import 'ui.dart' show AppListTile, showDtSheet;
import 'photo_source_platform_stub.dart'
    if (dart.library.io) 'photo_source_platform_io.dart'
    if (dart.library.html) 'photo_source_platform_web.dart';

/// 选取结果：图片字节 + 扩展名（小写；无扩展名回落 jpg）
class PickedPhoto {
  const PickedPhoto(this.bytes, this.ext);

  final Uint8List bytes;
  final String ext;
}

const List<String> kPhotoImageExt = [
  'jpg',
  'jpeg',
  'png',
  'webp',
  'gif',
  'bmp',
  'heic',
];

/// 桌面/Web 判定（条件导入三档：io=真平台判定/web+stub=桌面式；测试可覆写）
@visibleForTesting
bool Function() photoSourceDesktopLike = () => photoSourceDesktopLikeDefault;

/// image_picker 委托（测试可覆写——method channel 不进单测）
@visibleForTesting
Future<XFile?> Function(ImageSource source) imagePickerDelegate = (source) =>
    ImagePicker().pickImage(source: source);

/// 来源选择弹层（photo/video 共用——dup 闸执法参数化）：两来源（相机类/
/// 相册类）图标文案由调用方给
Future<ImageSource?> _pickSourceSheet(
  BuildContext context, {
  required String title,
  required (IconData, String) camera,
  required (IconData, String) gallery,
}) async {
  return showDtSheet<ImageSource>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              sectionPadding(),
              formGap(),
              sectionPadding(),
              fineGap(),
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                title,
                style: TextStyle(
                  fontSize: fontSizeBase(),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          AppListTile(
            icon: camera.$1,
            title: camera.$2,
            onTap: () => Navigator.pop(ctx, ImageSource.camera),
          ),
          AppListTile(
            icon: gallery.$1,
            title: gallery.$2,
            onTap: () => Navigator.pop(ctx, ImageSource.gallery),
          ),
          SizedBox(height: formGap()),
        ],
      ),
    ),
  );
}

/// 统一照片来源选取。用户取消返回 null。
Future<PickedPhoto?> pickPhotoSource(BuildContext context) async {
  final l10n = AppLocalizations.of(context)!;
  if (photoSourceDesktopLike()) return _fromFilePicker(l10n);

  final source = await _pickSourceSheet(
    context,
    title: l10n.photoSourceTitle,
    camera: (Icons.photo_camera_outlined, l10n.photoSourceTakeCamera),
    gallery: (Icons.photo_library_outlined, l10n.photoSourceFromGallery),
  );
  if (source == null) return null;
  final xfile = await imagePickerDelegate(source);
  if (xfile == null) return null;
  return PickedPhoto(await xfile.readAsBytes(), _extOf(xfile.name));
}

Future<PickedPhoto?> _fromFilePicker(AppLocalizations l10n) async {
  final file = await openFile();
  if (file == null) return null;
  return PickedPhoto(await file.readAsBytes(), _extOf(file.name));
}

String _extOf(String name) {
  final dot = name.lastIndexOf('.');
  if (dot < 0 || dot == name.length - 1) return 'jpg';
  return name.substring(dot + 1).toLowerCase();
}

/// 扩展名提取（测试可见——纯函数，无 IO）
@visibleForTesting
String photoExtOf(String name) => _extOf(name);

// ---------- 视频来源统一件（C 件 2026-10-15） ----------

const List<String> kVideoExt = ['mp4', 'mov', 'm4v', 'webm', 'avi', 'mkv'];

/// pickVideo 委托（测试可覆写——method channel 不进单测）
@visibleForTesting
Future<XFile?> Function(ImageSource source) videoPickerDelegate = (source) =>
    ImagePicker().pickVideo(source: source);

/// 统一视频来源选取（与 pickPhotoSource 同构：移动端弹层「录像/从相册选」，
/// 桌面/Web 文件选择限视频类型组）。用户取消返回 null。
/// 大小上限检查在调用方（附件管线前置 128MB 检查）。
Future<PickedPhoto?> pickVideoSource(BuildContext context) async {
  final l10n = AppLocalizations.of(context)!;
  if (photoSourceDesktopLike()) {
    final file = await openFile(
      acceptedTypeGroups: [
        XTypeGroup(
          label: l10n.videoSourceFilter,
          extensions: kVideoExt,
          mimeTypes: const ['video/*'],
        ),
      ],
    );
    if (file == null) return null;
    return PickedPhoto(await file.readAsBytes(), _extOf(file.name));
  }

  final source = await _pickSourceSheet(
    context,
    title: l10n.videoSourceTitle,
    camera: (Icons.videocam_outlined, l10n.videoSourceRecord),
    gallery: (Icons.video_library_outlined, l10n.videoSourceFromGallery),
  );
  if (source == null) return null;
  final xfile = await videoPickerDelegate(source);
  if (xfile == null) return null;
  return PickedPhoto(await xfile.readAsBytes(), _extOf(xfile.name));
}
