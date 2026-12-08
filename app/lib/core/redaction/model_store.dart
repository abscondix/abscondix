/// 增强脱敏模型下载与存储（P4 批1）。
///
/// - 下载：http 流式写盘 + Range 断点续传 + 完成后整文件 SHA256 校验
///   （模型清单硬编码——hf-mirror 第三方反代不可免校验，设计稿纪律）
/// - 存储：Android app 私有目录 models/（Web/桌面不支持端侧推理——
///   ORT-WASM 复杂度后置，UI 层门控）
/// - 进度：ValueNotifier 全局单例（UI 进度条 + 已下载字节）
library;

import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import 'model_manifest.dart';

/// 单文件下载进度（已收字节 / 总字节；文件级——UI 汇总展示）
class ModelDownloadProgress {
  const ModelDownloadProgress(
      {required this.file, required this.received, required this.total});

  final String file;
  final int received;
  final int total;

  double get fraction => total <= 0 ? 0 : received / total;
}

class ModelStore {
  ModelStore(this._dir);

  final Directory _dir;

  /// models/ 目录（懒建）
  static Future<ModelStore> create() async {
    final base = await getApplicationSupportDirectory();
    final dir = Directory('${base.path}${Platform.pathSeparator}models');
    if (!dir.existsSync()) dir.createSync(recursive: true);
    return ModelStore(dir);
  }

  File fileOf(String name) =>
      File('${_dir.path}${Platform.pathSeparator}$name');

  /// 四件套齐且长度匹配 → 就绪（SHA 在下载时流式校验并落盘；此处不做全量
  /// 哈希——375MB 每次启动读一遍代价过大。落盘后被损坏/替换的同长文件不会
  /// 被本方法识破，详见审查 CR-B8-007）。
  Future<bool> isReady() async {
    for (final a in kModelAssets) {
      final f = fileOf(a.file);
      if (!f.existsSync() || f.lengthSync() != a.sizeBytes) return false;
    }
    return true;
  }

  /// 流式 SHA256（校验专用；返回小写 hex）
  static Future<String> sha256OfFile(File f) async {
    final out = _DigestSink();
    final input = sha256.startChunkedConversion(out);
    await for (final chunk in f.openRead()) {
      input.add(chunk);
    }
    input.close();
    return out.value.toString();
  }

  /// 删除全部模型文件（开关关闭=删文件回落启发式，设计稿语义）
  Future<void> deleteAll() async {
    for (final a in kModelAssets) {
      final f = fileOf(a.file);
      if (f.existsSync()) await f.delete();
    }
  }

  /// 下载单文件。断点续传：`.part` 从 offset 续（源需支持 Range，206 才真续，
  /// 200=重下）。完成后 SHA256 硬校验，失败删终名文件抛错（.part 留存续传）。
  ///
  /// [headers]：兜底源传 x-sync-token（镜像源 null）。
  /// [firstByteTimeout]：首块到达限时（镜像源的「3 分钟还没开始下载」；
  /// 超时=弃源换下一源）。[completeTimeout]：整文件完成限时（「6 分钟还没
  /// 下载完毕」）。服务器兜底源两者传 null（最后一环不设弃）。
  /// 流内逐块检查 + 独占客户端时补硬定时器（stall 无块也能掐断）。
  Future<void> download({
    required ModelAsset asset,
    required Uri uri,
    Map<String, String>? headers,
    Duration? firstByteTimeout,
    Duration? completeTimeout,
    void Function(int received, int total)? onProgress,
    http.Client? client,
  }) async {
    final c = client ?? http.Client();
    final own = client == null;
    final f = fileOf(asset.file);
    final part = File('${f.path}.part');
    Timer? hardKill;
    try {
      var offset = 0;
      if (part.existsSync()) offset = part.lengthSync();
      final req = http.Request('GET', uri)
        ..headers.addAll(headers ?? const <String, String>{});
      if (offset > 0) {
        req.headers[HttpHeaders.rangeHeader] = 'bytes=$offset-';
      }
      final res = await c.send(req).timeout(
          firstByteTimeout ?? const Duration(minutes: 5));
      if (res.statusCode != 200 && res.statusCode != 206) {
        throw HttpException('download ${res.statusCode}: $uri');
      }
      // 206 带 Content-Range 才是真续传；200=源不支持 Range → 重下
      final resumed =
          res.statusCode == 206 && res.contentLength != null && offset > 0;
      final sink =
          part.openWrite(mode: resumed ? FileMode.append : FileMode.write);
      // 硬看门狗（独占客户端才可close掐流）：无块 stall 也能触发弃源。
      // complete 从**开始下载（首块）**起算（2026-09-18 用户语义澄清——
      // 「6 分钟还没下载完毕」=开始后 6 分钟；首字节前的等待只算首字节关）
      if (own && completeTimeout != null) {
        hardKill = Timer(
            (firstByteTimeout ?? Duration.zero) + completeTimeout, c.close);
      }
      var received = resumed ? offset : 0;
      var firstByteSeen = false;
      var firstByteAt = 0;
      final total = asset.sizeBytes;
      final sw = Stopwatch()..start();
      try {
        await for (final chunk in res.stream) {
          if (!firstByteSeen) {
            firstByteSeen = true;
            firstByteAt = sw.elapsedMilliseconds;
            if (firstByteTimeout != null &&
                firstByteAt > firstByteTimeout.inMilliseconds) {
              throw TimeoutException('first byte too late: $uri');
            }
          }
          if (completeTimeout != null &&
              sw.elapsedMilliseconds - firstByteAt >
                  completeTimeout.inMilliseconds) {
            throw TimeoutException('download not finished in time: $uri');
          }
          sink.add(chunk);
          received += chunk.length;
          onProgress?.call(received, total);
        }
      } finally {
        await sink.flush();
        await sink.close();
      }
      if (await part.length() != asset.sizeBytes) {
        throw HttpException('size mismatch: ${await part.length()}');
      }
      final digest = await sha256OfFile(part);
      if (digest != asset.sha256) {
        // 校验失败：.part 不可信 → 删（下次整下）
        await part.delete();
        throw HttpException('sha256 mismatch ($digest)');
      }
      if (f.existsSync()) await f.delete();
      await part.rename(f.path);
    } finally {
      hardKill?.cancel();
      if (own) c.close();
    }
  }
}

/// 下载进度通知（UI 监听；null=空闲）
final modelDownloadProgressProvider =
    ChangeNotifierProvider<ValueNotifier<ModelDownloadProgress?>>(
        (ref) => ValueNotifier<ModelDownloadProgress?>(null));

final modelStoreProvider = FutureProvider<ModelStore>((ref) async {
  return ModelStore.create();
});

/// 单值收集 Sink（chunked SHA256 用——免引 convert 包的 AccumulatorSink）
class _DigestSink implements Sink<Digest> {
  Digest? value;

  @override
  void add(Digest data) => value = data;

  @override
  void close() {}
}
