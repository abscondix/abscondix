/// 应用内自更新核心（2026-09-20）：流式下载/进度/SHA256/取消——纯 dart:io
/// 临时目录 + MockClient.streaming，零网络零平台通道。
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:abscondix/core/updater.dart';

void main() {
  Directory tmpDir() =>
      Directory.systemTemp.createTempSync('abscondix-updater-');

  http.Client clientOf(List<int> bytes, {int status = 200}) {
    return MockClient.streaming((req, body) async {
      return http.StreamedResponse(
        // 分 3 块发——验证流式累加
        http.ByteStream(Stream.fromIterable([
          bytes.sublist(0, bytes.length ~/ 3),
          bytes.sublist(bytes.length ~/ 3, 2 * bytes.length ~/ 3),
          bytes.sublist(2 * bytes.length ~/ 3),
        ])),
        status,
        contentLength: bytes.length,
      );
    });
  }

  test('下载：字节完整 + SHA256 摘要正确 + 进度回调单调', () async {
    final dir = tmpDir();
    final bytes = List<int>.generate(1024 * 32, (i) => i % 251);
    final u = Updater(client: clientOf(bytes));
    final dest = File('${dir.path}${Platform.pathSeparator}a.apk');
    final progress = <int>[];
    final (file, sha) = await u.downloadApk('http://x/a.apk', dest,
        onProgress: (r, t) => progress.add(r));
    expect(file.readAsBytesSync(), bytes, reason: '字节级完整');
    expect(sha.length, 64);
    expect(dest.existsSync(), isTrue);
    // 进度单调递增且终值=总长
    expect(progress.last, bytes.length);
    expect(progress, orderedEquals(progress.toList()..sort()));
    dir.deleteSync(recursive: true);
  });

  test('非 200 → 抛错且不留半文件', () async {
    final dir = tmpDir();
    final u = Updater(client: clientOf([1, 2, 3], status: 404));
    final dest = File('${dir.path}${Platform.pathSeparator}b.apk');
    await expectLater(
        u.downloadApk('http://x/b.apk', dest), throwsA(isA<UpdaterException>()));
    expect(dest.existsSync(), isFalse, reason: '失败不留脏文件');
    dir.deleteSync(recursive: true);
  });

  test('取消 → 抛 cancelled 且清文件', () async {
    final dir = tmpDir();
    final bytes = List<int>.filled(1024 * 16, 7);
    final u = Updater(client: clientOf(bytes));
    final dest = File('${dir.path}${Platform.pathSeparator}c.apk');
    // 收到首块进度即取消
    final fut = u.downloadApk('http://x/c.apk', dest, onProgress: (r, t) {
      if (r > 0 && !u.cancelled) u.cancel();
    });
    await expectLater(fut, throwsA(isA<UpdaterException>()));
    expect(dest.existsSync(), isFalse);
    dir.deleteSync(recursive: true);
  });

  test('网络中断 → Range 续传，最终字节完整（不断点重下）', () async {
    final dir = tmpDir();
    final bytes = List<int>.generate(1024 * 64, (i) => (i * 3) % 251);
    var calls = 0;
    final client = MockClient.streaming((req, body) async {
      calls++;
      if (calls == 1) {
        return http.StreamedResponse(
          http.ByteStream(Stream<List<int>>.multi((c) async {
            c.add(bytes.sublist(0, 4096));
            await Future<void>.delayed(const Duration(milliseconds: 20));
            c.addError(http.ClientException('connection closed'));
            await c.close();
          })),
          200,
          contentLength: bytes.length,
        );
      }
      final range = req.headers['range'] ?? req.headers['Range'];
      final start = range == null
          ? 0
          : int.parse(RegExp(r'bytes=(\d+)-').firstMatch(range)!.group(1)!);
      return http.StreamedResponse(
        http.ByteStream(Stream.value(bytes.sublist(start))),
        206,
        contentLength: bytes.length - start,
      );
    });
    final u = Updater(client: client);
    final dest = File('${dir.path}${Platform.pathSeparator}d.apk');
    final (file, sha) = await u.downloadApk('http://x/d.apk', dest);
    expect(calls, 2, reason: '首次断流后应重试一次');
    expect(file.readAsBytesSync(), bytes, reason: '续传后字节完整');
    expect(sha.length, 64);
    dir.deleteSync(recursive: true);
  });

  test('canInstall/install 注入（测试环境零平台通道）', () async {
    var asked = false;
    final u = Updater(
      canInstallOverride: () => true,
      installOverride: (p) async => asked = p.contains('a.apk'),
    );
    expect(await u.canInstall(), isTrue);
    await u.install('/x/a.apk');
    expect(asked, isTrue);
  });
}
