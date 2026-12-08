/// 诊断日志目录解析（web stub）：web 无本地文件系统——返回 null，
/// DiagLogger 降级纯内存环形缓冲（导出时由 UI 层走文本下载）。
/// 条件导入：dart.library.io 为真时由 diag_log_dir_io.dart 接管。
library;

import 'dart:io' show Directory;

Future<Directory?> diagLogDirectory() async => null;
