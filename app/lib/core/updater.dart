/// 应用内自更新核心（2026-09-20）：流式下载 APK → 边下边算 SHA256 →
/// 经平台通道 `abscondix/updater` 拉起系统安装器。
///
/// 纪律：Android 不允许静默自装——最终安装由用户在系统安装器确认；
/// 8+ 需先授予"允许安装未知应用"（canInstall/openInstallSettings）。
/// 网络与原生调用均可注入（widget 测试零网络零通道）。
library;

import 'dart:convert' show ChunkedConversionSink;
import 'dart:io';
import 'dart:isolate' show Isolate;

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import 'config.dart'
    show sha256IsolateThresholdBytes, kUpdaterMaxAttempts, kUpdaterRetryDelayMs;

class UpdaterException implements Exception {
  UpdaterException(this.message);
  final String message;
  @override
  String toString() => message;
}

class Updater {
  Updater({
    http.Client? client,
    bool Function()? canInstallOverride,
    Future<void> Function()? openSettingsOverride,
    Future<void> Function(String path)? installOverride,
  })  : _client = client, // ignore: prefer_initializing_formals
        _canInstall = canInstallOverride,
        _openSettings = openSettingsOverride,
        _install = installOverride;

  final http.Client? _client;
  final bool Function()? _canInstall;
  final Future<void> Function()? _openSettings;
  final Future<void> Function(String path)? _install;

  static const _channel = MethodChannel('abscondix/updater');

  bool _cancelled = false;
  bool get cancelled => _cancelled;
  void cancel() => _cancelled = true;

  /// 流式下载到 [dest]；边下边算 SHA256。返回 (文件, 摘要)。
  /// [onProgress]：(已收字节, 总字节或 null)。
  ///
  /// 2026-10-20 实锚：69MB APK 在手机网络上被 `Connection closed` 打断，
  /// 原实现清空半文件从 0 重下。现在：网络类异常最多重试
  /// [kUpdaterMaxAttempts] 次，并用 HTTP Range 从已落盘字节续传；只有最终
  /// 失败才清理半文件。HTTP 状态错误（404 等）不重试。
  Future<(File, String)> downloadApk(
    String url,
    File dest, {
    void Function(int received, int? total)? onProgress,
  }) async {
    _cancelled = false;
    Object? lastError;
    for (var attempt = 1; attempt <= kUpdaterMaxAttempts; attempt++) {
      final owned = _client == null;
      final c = _client ?? http.Client();
      RandomAccessFile? sink;
      try {
        var existing = dest.existsSync() ? dest.lengthSync() : 0;
        final req = http.Request('GET', Uri.parse(url));
        if (existing > 0) req.headers['Range'] = 'bytes=$existing-';
        final res = await c.send(req);
        if (res.statusCode == 416) {
          // 半文件越界/服务端拒绝续传：丢弃，下一轮从头来
          try { dest.deleteSync(); } catch (_) {}
          throw http.ClientException('range-not-satisfiable', req.url);
        }
        if (res.statusCode != 200 && res.statusCode != 206) {
          throw UpdaterException('HTTP ${res.statusCode}');
        }
        final append = res.statusCode == 206 && existing > 0;
        if (!append) {
          existing = 0;
          dest.parent.createSync(recursive: true);
          dest.writeAsBytesSync(const []);
        } else {
          dest.parent.createSync(recursive: true);
        }
        final total = res.contentLength == null
            ? null
            : existing + res.contentLength!;
        var received = existing;
        sink = dest.openSync(mode: append ? FileMode.append : FileMode.write);
        try {
          await for (final chunk in res.stream) {
            if (_cancelled) {
              throw UpdaterException('cancelled');
            }
            sink.writeFromSync(chunk);
            received += chunk.length;
            onProgress?.call(received, total);
          }
        } finally {
          sink.flushSync();
          sink.closeSync();
          sink = null;
        }
        return (dest, await sha256Of(dest));
      } on UpdaterException {
        try { sink?.closeSync(); } catch (_) {}
        try {
          if (dest.existsSync()) dest.deleteSync();
        } catch (_) {}
        rethrow;
      } catch (e) {
        try { sink?.closeSync(); } catch (_) {}
        lastError = e;
        final retryable = e is http.ClientException ||
            e is SocketException ||
            e is HttpException;
        if (_cancelled || !retryable || attempt >= kUpdaterMaxAttempts) {
          try {
            if (dest.existsSync()) dest.deleteSync();
          } catch (_) {}
          if (_cancelled) throw UpdaterException('cancelled');
          throw UpdaterException('$e');
        }
        await Future<void>.delayed(
            Duration(milliseconds: kUpdaterRetryDelayMs * attempt));
      } finally {
        if (owned) c.close();
      }
    }
    // 理论不可达（循环内已返回/抛出）；保留显式兜底。
    throw UpdaterException('$lastError');
  }

  /// 是否已获"允许安装未知应用"授权（<8.0 恒 true）
  Future<bool> canInstall() async {
    if (_canInstall != null) return _canInstall();
    try {
      return await _channel.invokeMethod<bool>('canInstall') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false; // 测试/非 Android 平台
    }
  }

  /// 直达"允许安装未知应用"设置页
  Future<void> openInstallSettings() async {
    if (_openSettings != null) return _openSettings();
    await _channel.invokeMethod<void>('openInstallSettings');
  }

  /// 拉起系统安装器（最终安装由用户确认）
  Future<void> install(String path) async {
    if (_install != null) return _install(path);
    await _channel.invokeMethod<void>('install', {'path': path});
  }
}

/// 文件 SHA256（分块读 + 分块喂哈希；假异步测试区内异步文件流永不回调
/// ——probe 实锚）。审查 CR-B7-006：≥[sha256IsolateThresholdBytes] 移入
/// Isolate.run——184MB APK 的主 isolate 同步读+哈希会冻结 UI 约 1~2s；
/// 小文件保持同步路径（widget 测试不引入 isolate 完成时序依赖）。
Future<String> sha256Of(File file) {
  if (file.lengthSync() >= sha256IsolateThresholdBytes()) {
    final path = file.path;
    return Isolate.run(() => _sha256OfSync(path));
  }
  return Future.value(_sha256OfSync(file.path));
}

/// 同步分块哈希（1MB 块，184MB 约 184 轮）——隔离/同步两路径共用
String _sha256OfSync(String path) {
  var hex = '';
  final out =
      ChunkedConversionSink<Digest>.withCallback((ds) => hex = ds.last.toString());
  final sink = sha256.startChunkedConversion(out);
  final f = File(path).openSync();
  try {
    while (true) {
      final chunk = f.readSync(1 << 20);
      if (chunk.isEmpty) break;
      sink.add(chunk);
    }
  } finally {
    f.closeSync();
  }
  sink.close();
  return hex;
}
