/// 诊断日志核心测试（2026-12-06 上线前置批）：
/// 内存环形缓冲/分级格式/文件落盘（warn 以上）/30 天滚动清理/
/// 单文件上限保护/全局异常兜底留痕/汇总导出。
library;

import 'dart:io' show Directory, File;

import 'package:flutter/foundation.dart' show FlutterError, FlutterErrorDetails;
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/config.dart'
    show kDiagLogKeepDays, kDiagLogMemCap;
import 'package:abscondix/core/diag_log.dart';

void main() {
  late Directory tmp;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('diag-test');
    diagLog.overrideForTest(() => tmp);
  });

  tearDown(() async {
    diagLog.overrideForTest(() => null); // 复位：后续测试/全局态不受污染
    try {
      await tmp.delete(recursive: true);
    } catch (_) {}
  });

  group('内存环形缓冲', () {
    test('超上限逐出最旧，snapshot 新→旧', () {
      for (var i = 0; i < kDiagLogMemCap + 50; i++) {
        diagLog.i('t', 'msg-$i');
      }
      final snap = diagLog.snapshot();
      expect(snap.length, kDiagLogMemCap);
      expect(snap.first.message, 'msg-${kDiagLogMemCap + 49}'); // 最新在前
      expect(snap.last.message, 'msg-50'); // 最旧被逐出到 50
    });
  });

  group('分级渲染格式', () {
    test('error/warn/info/debug 单行渲染含级别字符与 tag', () {
      final now = DateTime.now();
      final r = DiagRecord(now, DiagLevel.error, 'sync', 'boom');
      expect(r.render(), contains(' E [sync] boom'));
      final w = DiagRecord(now, DiagLevel.warn, 'sync', 'retry');
      expect(w.render(), contains(' W [sync] retry'));
      final i = DiagRecord(now, DiagLevel.info, 'boot', 'ok');
      expect(i.render(), contains(' I [boot] ok'));
      final d = DiagRecord(now, DiagLevel.debug, 'ui', 'tap');
      expect(d.render(), contains(' D [ui] tap'));
      // 时间戳为 UTC ISO 形态（排障对齐 server 日志口径）
      expect(r.render(), startsWith(now.toUtc().toIso8601String()));
    });

    test('error 级堆栈附加在消息后（多行）', () {
      final r = DiagRecord(
          DateTime.now(), DiagLevel.error, 'unhandled', 'bad', '#0 main');
      expect(r.render(), contains('bad\n#0 main'));
    });
  });

  group('文件落盘', () {
    test('warn 以上落盘、debug 级不落盘', () async {
      diagLog.w('t', 'w-line');
      diagLog.e('t', 'e-line');
      diagLog.d('t', 'd-line');
      // 异步写队列落盘：轮询至文件出现（上限 2s）
      final day = DateTime.now()
          .toUtc()
          .toIso8601String()
          .substring(0, 10)
          .replaceAll('-', '');
      final f = File('${tmp.path}/diag-$day.log');
      for (var i = 0; i < 40 && !await f.exists(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
      final text = await f.readAsString();
      expect(text, contains(' W [t] w-line'));
      expect(text, contains(' E [t] e-line'));
      expect(text, isNot(contains(' D [t] d-line')));
    });
  });

  group('30 天滚动清理', () {
    test('过期日志文件被删除、未过期保留', () async {
      // 造一个 40 天前的旧文件
      final old = File(
          '${tmp.path}/diag-${DateTime.now().subtract(const Duration(days: 40)).toUtc().toIso8601String().substring(0, 10).replaceAll('-', '')}.log');
      await old.writeAsString('OLD\n');
      // 触发一条写（内部 _maybeCleanup 每日一次）
      diagLog.w('t', 'trigger-cleanup');
      // 轮询删除生效
      for (var i = 0; i < 40 && await old.exists(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
      expect(await old.exists(), isFalse, reason: '过期文件应被滚动清理');
      expect(kDiagLogKeepDays, 30); // 与隐私政策口径钉死
    });
  });

  group('全局异常兜底', () {
    test('FlutterError 异常落入内存缓冲（error 级+flutter tag）', () {
      final previous = FlutterError.onError;
      installGlobalErrorHandlers();
      FlutterError.reportError(FlutterErrorDetails(
        exception: StateError('widget-boom'),
        library: 'test',
        stack: StackTrace.current,
      ));
      final snap = diagLog.snapshot();
      final hit = snap.where((r) => r.tag == 'flutter').toList();
      expect(hit, isNotEmpty);
      expect(hit.first.message, contains('widget-boom'));
      expect(hit.first.level, DiagLevel.error);
      expect(hit.first.stack, isNotNull);
      FlutterError.onError = previous; // 恢复：防污染测试环境全局态
    });
  });

  group('汇总导出', () {
    test('文件日志+内存缓冲合并、含上下文头', () async {
      diagLog.e('sync', 'net-fail');
      final day = DateTime.now()
          .toUtc()
          .toIso8601String()
          .substring(0, 10)
          .replaceAll('-', '');
      final f = File('${tmp.path}/diag-$day.log');
      for (var i = 0; i < 40 && !await f.exists(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
      final text = await diagLog.collectText();
      expect(text, isNotNull);
      expect(text!, contains('# Abscondix 诊断日志')); // 上下文头
      expect(text, contains('E [sync] net-fail')); // 文件面
      expect(text, contains('memory-buffer')); // 内存兜底段
    });

    test('无任何内容时返回 null（空态）', () async {
      expect(await diagLog.collectText(), isNull);
    });
  });
}
