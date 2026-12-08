/// 诊断日志（2026-12-06 上线前置批：app 端排障盲区闭环）。
///
/// 背景：全库无统一日志——33 处 `debugPrint`（release 不可见）+ `catch(_){}`
/// 吞错，大规模上线后用户报障无从查起（负责人五问之四）。
///
/// 设计四律：
/// ① **零第三方上报**（隐私政策明文承诺「无第三方统计或广告 SDK」——
///    Sentry/Firebase 类不进方案；数据永不出设备，除非用户主动导出）；
/// ② **只记技术信息**：时间戳/级别/模块标签/错误码/异常类型与堆栈。
///    **禁止记录用户数据**（金额/账户名/健康内容/凭据/单据文本）——调用
///    纪律，review 时等同硬编码文案对待；
/// ③ **本地滚动 30 天**：与隐私政策「日志 30 天后自动删除」口径对齐
///    （helpDcRowLogP——原口径只有 server 兑现，app 侧补齐）；
/// ④ **不依赖数据库**：drift 初始化失败也要能记日志（纯文件，独立于
///    AppDb——避免循环依赖与锁定态不可写问题）。
///
/// 平台行为：io 平台（Android/iOS/桌面）落本地滚动文件；web 无文件系统
/// 仅内存环形缓冲（导出时生成临时文件下载）。debug 构建下所有级别同时
/// debugPrint（开发可见性不退化）。
///
/// 消费端：帮助中心「导出诊断日志」（share_sheet→邮件附件，随反馈通道
/// support@abscondix.com 发送）；导出行为写 ExportLogs 审计留痕（数据
/// 出口纪律——见 core/export/outlet.dart）。
library;

import 'dart:async' show unawaited;
import 'dart:collection' show ListQueue;
import 'dart:io' show Directory, File, FileMode, Platform;
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/foundation.dart' show FlutterError, debugPrint, kDebugMode, kIsWeb;

import 'config.dart'
    show kDiagLogExportRecentDays, kDiagLogKeepDays, kDiagLogMaxFileBytes, kDiagLogMemCap;
import 'diag_log_dir_stub.dart'
    if (dart.library.io) 'diag_log_dir_io.dart' show diagLogDirectory;

/// 诊断日志级别（语义对齐常见 logger 惯例）。
enum DiagLevel { error, warn, info, debug }

/// 一条诊断日志（不可变记录；内存缓冲与导出共用）。
class DiagRecord {
  const DiagRecord(this.time, this.level, this.tag, this.message, [this.stack]);

  final DateTime time;
  final DiagLevel level;
  final String tag;
  final String message;

  /// 可选堆栈（error 级别未捕获异常时携带；多行原样附在消息后）。
  final String? stack;

  String get _levelChar => switch (level) {
        DiagLevel.error => 'E',
        DiagLevel.warn => 'W',
        DiagLevel.info => 'I',
        DiagLevel.debug => 'D',
      };

  /// 单行形态（文件行格式）：`2026-12-06T08:30:12.345Z E [sync] 消息`。
  String render() {
    final t = time.toUtc().toIso8601String();
    final head = '$t $_levelChar [$tag] $message';
    final st = stack;
    return st == null || st.isEmpty ? head : '$head\n$st';
  }
}

/// 诊断日志器：全局单例 [diagLog]（无依赖注入——main 最早阶段即需可用）。
class DiagLogger {
  /// 生产目录解析（io 平台）：Application Support/diag——iOS 不进用户
  /// 可见区/不进 iCloud 备份；Android 进应用私有目录。
  /// 测试可经 [overrideForTest] 注入临时目录。
  Future<Directory?> Function() _dirResolver = _defaultDirResolver;

  Directory? _dir;
  bool _dirResolved = false;
  final ListQueue<DiagRecord> _mem = ListQueue();
  Future<void> _ioQueue = Future.value();
  DateTime? _lastCleanup;

  static Future<Directory?> _defaultDirResolver() async {
    if (kIsWeb) return null;
    // path_provider 延迟 import 代价小，但保持核心零 Flutter 插件依赖更稳：
    // 通过独立小桥（_diag_log_dir_io.dart 条件导入）取目录。
    return diagLogDirectory();
  }

  /// 测试注入：固定日志目录（传 null=模拟 web 无文件）。
  void overrideForTest(Directory? Function() resolver) {
    _dirResolver = () async => resolver();
    _dir = null;
    _dirResolved = false;
    _lastCleanup = null; // 清理节流状态一并复位（测试隔离）
    _mem.clear();
  }

  Future<void> _ensureDir() async {
    if (_dirResolved) return;
    _dirResolved = true;
    try {
      _dir = await _dirResolver();
    } catch (_) {
      _dir = null; // 目录不可用=降级纯内存（日志永不阻断业务）
    }
  }

  // ---- 写入面 ----

  void e(String tag, String message, {String? stack}) =>
      _log(DiagLevel.error, tag, message, stack);

  void w(String tag, String message) => _log(DiagLevel.warn, tag, message);

  void i(String tag, String message) => _log(DiagLevel.info, tag, message);

  void d(String tag, String message) => _log(DiagLevel.debug, tag, message);

  void _log(DiagLevel level, String tag, String message, [String? stack]) {
    final rec = DiagRecord(DateTime.now(), level, tag, message, stack);
    _mem.addLast(rec);
    while (_mem.length > kDiagLogMemCap) {
      _mem.removeFirst();
    }
    if (kDebugMode) {
      debugPrint('[diag] ${rec.render()}');
    }
    if (level != DiagLevel.debug) {
      // debug 级不落盘（噪音保护——文件只收 warn 以上）
      unawaited(_enqueueWrite(rec));
    }
  }

  /// 串行化文件写入（防多 isolate 同写交错——单 isolate 内 Future 链排队）。
  Future<void> _enqueueWrite(DiagRecord rec) {
    _ioQueue = _ioQueue.then((_) => _writeRecord(rec));
    return _ioQueue;
  }

  Future<void> _writeRecord(DiagRecord rec) async {
    await _ensureDir();
    final dir = _dir;
    if (dir == null) return;
    try {
      final day = _dayKey(rec.time);
      final f = File('${dir.path}/diag-$day.log');
      final exists = await f.exists();
      // 单日文件上限：超出即丢弃（异常风暴保护——宁可丢日志不炸盘）
      if (exists && await f.length() >= kDiagLogMaxFileBytes) return;
      await f.writeAsString('${rec.render()}\n',
          mode: FileMode.append, flush: true);
    } catch (_) {
      // 文件系统失败=降级内存（日志永不抛出——防递归崩溃）
    }
    unawaited(_maybeCleanup());
  }

  String _dayKey(DateTime t) =>
      t.toUtc().toIso8601String().substring(0, 10).replaceAll('-', '');

  /// 30 天滚动清理：每天最多一次（启动后首条日志触发，幂等）。
  Future<void> _maybeCleanup() async {
    final now = DateTime.now();
    final last = _lastCleanup;
    if (last != null && now.difference(last).inDays < 1) return;
    _lastCleanup = now;
    final dir = _dir;
    if (dir == null) return;
    try {
      await for (final e in dir.list()) {
        if (e is! File) continue;
        final m = RegExp(r'diag-(\d{8})\.log$').firstMatch(e.path);
        if (m == null) continue;
        final d = DateTime.tryParse(
            '${m.group(1)!.substring(0, 4)}-${m.group(1)!.substring(4, 6)}-${m.group(1)!.substring(6, 8)}');
        if (d == null) continue;
        if (now.difference(d).inDays >= kDiagLogKeepDays) {
          await e.delete();
        }
      }
    } catch (_) {/* 清理失败不阻断（次日再试） */}
  }

  // ---- 读取面 ----

  /// 内存缓冲快照（新→旧）。
  List<DiagRecord> snapshot() => _mem.toList(growable: false).reversed.toList();

  /// 汇总导出文本：文件日志（近 [days] 天）+ 内存缓冲，附排障上下文头。
  ///
  /// 返回 null=无任何可导出内容。字节落盘/分享/下载由调用方经
  /// core/export/saver.dart 平台统一件完成（复用出口，不在本模块重复）。
  Future<String?> collectText({int days = kDiagLogExportRecentDays}) async {
    await _ensureDir();
    final dir = _dir;
    final lines = <String>[
      '# Abscondix 诊断日志',
      '# 导出时间: ${DateTime.now().toUtc().toIso8601String()}',
      '# 平台: ${kIsWeb ? 'Web' : Platform.operatingSystem}'
          '${kIsWeb ? '' : '(${Platform.operatingSystemVersion})'}',
      '# 说明: 仅含技术信息（错误/异常堆栈/模块名/时间），不含用户数据；'
          '本地滚动保留 $kDiagLogKeepDays 天。',
      '',
    ];
    var found = false;
    if (dir != null) {
      final cutoff = _dayKey(DateTime.now().subtract(Duration(days: days)));
      final files = <File>[];
      try {
        await for (final e in dir.list()) {
          if (e is! File) continue;
          if (RegExp(r'diag-\d{8}\.log$').hasMatch(e.path)) files.add(e);
        }
      } catch (_) {/* 目录读取失败=只用内存缓冲 */}
      files.sort((a, b) => a.path.compareTo(b.path));
      for (final f in files) {
        final day = RegExp(r'diag-(\d{8})\.log$').firstMatch(f.path)!.group(1)!;
        if (day.compareTo(cutoff) < 0) continue;
        try {
          final text = await f.readAsString();
          if (text.trim().isEmpty) continue;
          found = true;
          lines.add('---- ${f.uri.pathSegments.last} ----');
          lines.add(text.trimRight());
          lines.add('');
        } catch (_) {/* 单文件失败跳过 */}
      }
    }
    // 内存缓冲兜底（含 debug 级——文件只收 warn 以上，导出给全量上下文）
    if (_mem.isNotEmpty) {
      found = true;
      lines.add('---- memory-buffer (latest first) ----');
      for (final r in snapshot()) {
        lines.add(r.render());
      }
    }
    if (!found) return null;
    return lines.join('\n');
  }
}

/// 全局单例（main 最早阶段即挂全局兜底，不依赖 Provider 体系）。
final diagLog = DiagLogger();

// ---- 全局异常兜底（main.dart 安装；独立函数便于单测） ----

/// 注册 Flutter/Dart 双层未捕获异常兜底：全部落入诊断日志（error 级+堆栈）。
///
/// - `FlutterError.onError`：Framework 层异常（Widget 构建/布局错误——
///   release 下默认静默吞掉，这里留痕）；
/// - `PlatformDispatcher.instance.onError`：Dart 层未捕获异步异常
///   （返回 true 防进程退出，替代 runZonedGuarded 官方推荐位）。
///
/// debug 构建保留原始行为（红屏/控制台打印）——开发可见性不退化。
void installGlobalErrorHandlers() {
  final previous = FlutterError.onError;
  FlutterError.onError = (details) {
    diagLog.e('flutter', details.exceptionAsString(),
        stack: details.stack?.toString());
    previous?.call(details); // debug 红屏等原始行为
  };
  PlatformDispatcher.instance.onError = (e, st) {
    diagLog.e('unhandled', '$e', stack: st.toString());
    return true; // 已记录，不再让平台崩溃
  };
}
