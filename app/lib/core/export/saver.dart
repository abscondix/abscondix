/// 文件保存抽象（P2.5 S1.1）：web=浏览器下载，io=写文件，测试=内存捕获。
library;

import 'dart:typed_data';

import 'saver_impl.dart'
    if (dart.library.html) 'saver_web.dart' as impl;

/// 保存结果：web=浏览器下载（无路径）；io=落盘绝对路径。
class SaveResult {
  const SaveResult({required this.method, this.path});

  /// 'browser_download' | 'file' | 'shared'（移动端分享面板） | 'cancelled'（用户取消）
  final String method;
  final String? path;
}

abstract interface class FileSaver {
  Future<SaveResult> saveBytes(String filename, Uint8List bytes, {String? mime});
}

/// 平台实现：web→saver_web.dart（Anchor 下载）；其余→saver_impl.dart
/// （系统保存位置选择器——SAF/原生保存框，2026-11-01 修复私有目录实锚）。
class PlatformFileSaver implements FileSaver {
  @override
  Future<SaveResult> saveBytes(String filename, Uint8List bytes, {String? mime}) =>
      impl.platformSaveBytes(filename, bytes, mime: mime);
}
