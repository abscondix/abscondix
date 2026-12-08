/// 诊断日志目录解析（io 平台）：Application Support/diag——iOS 不进用户
/// 可见区、不进 iCloud 备份；Android 进应用私有目录。
/// 条件导入实现在 diag_log_dir_io.dart（本 stub 为 web 缺省）。
library;

import 'dart:io' show Directory;

import 'package:path_provider/path_provider.dart'
    show getApplicationSupportDirectory;

/// 返回日志目录（不存在则创建）；失败抛异常（调用方降级纯内存）。
Future<Directory?> diagLogDirectory() async {
  final base = await getApplicationSupportDirectory();
  final dir = Directory('${base.path}/diag');
  if (!await dir.exists()) {
    await dir.create(recursive: true);
  }
  return dir;
}
