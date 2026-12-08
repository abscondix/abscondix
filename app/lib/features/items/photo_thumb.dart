/// 照片缩略图重采样（验收批 2026-10-18 相册滑入性能修复）：
/// `dart:ui instantiateImageCodec(targetWidth)` 硬件友好下采样 → PNG
/// 字节（零新依赖——ui.ImageByteFormat 无 JPEG，480px PNG 体积约为原图
/// 1/10~1/20，解码与内存收益已足；质量权衡见 config kPhotoThumbWidth）。
library;

import 'dart:typed_data';
import 'dart:ui' as ui;

import '../../core/config.dart';
import '../../core/env.dart' show isInTestEnv;

/// 测试注入（生产恒 false）：photo_service_test 直测缩略生成/命中路径时
/// 置 true 绕过 [isInTestEnv] 短路（widget 测试仍走短路防 pending 挂死）。
bool debugForceResize = false;

/// 原图字节 → 缩略图字节；解码失败返回 null（调用方回退原图/占位）。
/// 测试环境短路（返回 null=回退原图）：test VM 对非图像字节的
/// instantiateImageCodec 可能永久 pending——widget 测试 pumpAndSettle
/// 挂死实锚（photo_service_test 直测环境例外：纯 Dart binding 同步抛→回退）。
Future<Uint8List?> resizeToThumb(Uint8List src) async {
  if (isInTestEnv && !debugForceResize) return null;
  try {
    final codec = await ui.instantiateImageCodec(src,
        targetWidth: photoThumbWidth());
    final frame = await codec.getNextFrame();
    try {
      final data =
          await frame.image.toByteData(format: ui.ImageByteFormat.png);
      return data == null ? null : Uint8List.view(data.buffer);
    } finally {
      frame.image.dispose();
      codec.dispose();
    }
  } catch (_) {
    return null; // 非 image 字节（损坏/视频等）——调用方回退
  }
}
