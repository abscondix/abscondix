/// 弹层取消清理（审查 CR-B4-013，自 ExamPhotoSection 抽出——2026-10-16
/// 附件统一模型批：ExamPhotoSection 并入 AttachmentField 统一件后本文件
/// 仅保留跨域共用的取消回收工具）。
library;

import '../items/photo_service.dart';
import '../items/photo_store.dart';

/// 删除 current 中不在 initial（持久化基线）的新增照片文件
/// （best-effort；已持久化照片不动，由保存/删除路径管理）。
Future<void> discardAddedPhotos(PhotoService svc,
    List<ItemPhotoMetaEntry> initial, List<ItemPhotoMetaEntry> current) async {
  final kept = {for (final p in initial) p.file};
  for (final p in current) {
    if (kept.contains(p.file)) continue;
    await svc.delete(p);
  }
}
