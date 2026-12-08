/// io/VM 实现：平台分支保存（2026-11-02 三修）。
///
/// - **桌面**（macOS/Win/Linux）：file_selector 系统保存框（原生体验）
/// - **iOS**：share_plus 分享面板（file_selector 的 iOS 实现无 save——
///   UnimplementedError 实锚；分享面板「存储到文件」可用，保存后需手动
///   关闭面板=系统行为）
/// - **Android**：Downloads 直存（已验证可用）；不可写时分享兜底
library;

import 'dart:io' as io;
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:share_plus/share_plus.dart';

import 'saver.dart';

bool get _isDesktop =>
    io.Platform.isMacOS || io.Platform.isWindows || io.Platform.isLinux;
bool get _isAndroid => io.Platform.isAndroid;

Future<SaveResult> platformSaveBytes(String filename, Uint8List bytes,
    {String? mime}) async {
  if (_isDesktop) {
    return _saveDialog(filename, bytes, mime: mime);
  }
  if (_isAndroid) {
    return _saveAndroidDownloads(filename, bytes, mime: mime);
  }
  return _saveViaShare(filename, bytes, mime: mime); // iOS 及其他
}

/// 桌面：系统保存框
Future<SaveResult> _saveDialog(String filename, Uint8List bytes,
    {String? mime}) async {
  final loc = await getSaveLocation(suggestedName: filename);
  if (loc == null) {
    return const SaveResult(method: 'cancelled');
  }
  await io.File(loc.path).writeAsBytes(bytes, flush: true);
  return SaveResult(method: 'file', path: loc.path);
}

/// Android：优先 Downloads 直存；不可写时分享兜底
Future<SaveResult> _saveAndroidDownloads(String filename, Uint8List bytes,
    {String? mime}) async {
  try {
    final dl = io.Directory('/storage/emulated/0/Download');
    if (await dl.exists()) {
      final path = '${dl.path}/$filename';
      await io.File(path).writeAsBytes(bytes, flush: true);
      return SaveResult(method: 'file', path: path);
    }
  } catch (_) {/* 走分享 */}
  return _saveViaShare(filename, bytes, mime: mime);
}

/// 分享面板（iOS 及 Android 兜底）：用户经「存储到文件 / 转存」保存
Future<SaveResult> _saveViaShare(String filename, Uint8List bytes,
    {String? mime}) async {
  final tmp = io.File(
      '${io.Directory.systemTemp.path}${io.Platform.pathSeparator}$filename');
  await tmp.writeAsBytes(bytes, flush: true);
  await SharePlus.instance.share(ShareParams(
    files: [XFile(tmp.path, mimeType: mime ?? 'application/octet-stream')],
  ));
  return const SaveResult(method: 'shared');
}

/// 清理旧版废文件（code_cache 遗留；导出入口顺手清，幂等）
Future<void> cleanLegacyExportTemp() async {
  try {
    final dir = io.Directory.systemTemp;
    if (!await dir.exists()) return;
    await for (final e in dir.list()) {
      final name = e.uri.pathSegments.last;
      if (e is io.File &&
          (name.startsWith('abscondix-export-') || name.endsWith('.e2ee'))) {
        try { await e.delete(); } catch (_) {}
      }
    }
  } catch (_) {}
}
