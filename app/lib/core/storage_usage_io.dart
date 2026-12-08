/// 本机存储占用（2026-10-15 用量展示批；2026-10-24 重设计批扩展文件计数）：
/// 数据库文件 + 附件缓存目录（照片/视频/录音/pdf 统一管线）字节与文件数
/// ——仅原生端可测（web 的 IDB/OPFS 无同步目录枚举 API）。
/// 条件导入（照 platform_db_io.dart 模式）：io=实测 / web=占位。
library;

import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// 本机存储统计（2026-10-24 存储用量重设计：双列对比需文件计数）：
/// dbBytes=库文件字节；fileBytes=附件目录字节；fileCount=附件文件数。
/// 失败=全 0（不阻断展示）。
typedef LocalStorageStats = ({int dbBytes, int fileBytes, int fileCount});

Future<LocalStorageStats> localStorageUsage() async {
  try {
    final docs = await getApplicationDocumentsDirectory();
    final db = File('${docs.path}/abscondix.sqlite');
    final dbBytes = await db.exists() ? await db.length() : 0;
    var fileBytes = 0;
    var fileCount = 0;
    final files = Directory('${docs.path}/item_photos');
    if (await files.exists()) {
      await for (final e in files.list()) {
        if (e is File) {
          fileBytes += await e.length();
          fileCount++;
        }
      }
    }
    return (dbBytes: dbBytes, fileBytes: fileBytes, fileCount: fileCount);
  } catch (_) {
    return (dbBytes: 0, fileBytes: 0, fileCount: 0);
  }
}
