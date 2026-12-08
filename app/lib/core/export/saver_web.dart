// web 实现：Blob + AnchorElement 下载（零第三方依赖）。
// dart:html 已标记弃用（推荐 package:web），但为零新增依赖暂用官方仍在维护的
// dart:html 路径；迁移 package:web 需报备新依赖。
// ignore_for_file: deprecated_member_use, avoid_web_libraries_in_flutter
library;

import 'dart:html' show AnchorElement, Blob, Url;
import 'dart:typed_data';

import 'saver.dart';

Future<SaveResult> platformSaveBytes(String filename, Uint8List bytes,
    {String? mime}) async {
  final blob = Blob([bytes], mime ?? 'application/octet-stream');
  final url = Url.createObjectUrlFromBlob(blob);
  final anchor = AnchorElement(href: url)
    ..download = filename
    ..style.display = 'none';
  // ignore: unsafe_html
  anchor.click();
  Url.revokeObjectUrl(url);
  return const SaveResult(method: 'browser_download');
}
