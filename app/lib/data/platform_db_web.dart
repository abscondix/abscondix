// ignore: avoid_web_libraries_in_flutter
library;

import 'package:drift/drift.dart' show QueryExecutor, LazyDatabase;
import 'package:drift/wasm.dart' show WasmDatabase;
import 'package:sqlite3/wasm.dart';
// ignore: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' show Blob, Url;
import 'package:http/http.dart' as http;

import '../../core/crypto/web_dbk.dart';

/// Web 端库打开（批次4 at-rest 加固；2026-10-23 PoC 通过后正式接线）：
/// - **S3MC 主线程直连**：`sqlite3mc.wasm` + `IndexedDbFileSystem`（VFS 名
///   'indexeddb'）+ **`vfs: 'multipleciphers-indexeddb'`** 打开（S3MC 加密
///   VFS 包装——drift worker 无注入点的死结由此绕开；PoC CI job 822 实证：
///   加密+密文落盘+刷新重载对钥读回全链通过）；
/// - drift 经 `WasmDatabase.opened` 接自开连接；`PRAGMA key` 由 AppDb 的
///   beforeOpen 首条执行（DBK 经 gate=HMAC(DEK)，见 web_dbk.dart）；
/// - 存量兼容：drift worker 的 IndexedDB 路径与本方案同 `IndexedDbFileSystem`
///   同 dbName('abscondix') 同文件('/database')——存储格式一致，明文库数据
///   无缝延续；明文库不执行 key 即普通库（S3MC 兼容）；
/// - 已知限制（记档 design-web-atrest.md）：多标签并发无 SharedWorker 串行
///   化（双镜像交错回写风险——v1 接受，服务器 LWW 兜底；Web Locks 单标签
///   锁列 backlog）；主线程查询（账本 ms 级可接受）。旧 drift_worker.js
///   保留不再被引用。
/// wasm 预取+重试（2026-12-08 上线实锚）：慢路由上单发 fetch 中途 abort
///（WebAssembly streaming compile 报 "Response body loading was aborted"）
/// =白屏。这里指数退避重试（最多 4 次）完整落 Blob 再交给加载器——网络面
/// 失败全部在预取层消化；blob URL 的加载器读取=本地恒成功。重试吞错期间
/// 不再让首个网络抖动直接杀死启动链。
Future<String> _prefetchWasmBlobUrl() async {
  final url = Uri.base.resolve('sqlite3mc.wasm');
  Object? last;
  for (var attempt = 1; attempt <= 4; attempt++) {
    try {
      final bytes = await http.readBytes(url);
      return Url.createObjectUrlFromBlob(
          Blob(<dynamic>[bytes], 'application/wasm'));
    } catch (e) {
      last = e;
      await Future<void>.delayed(Duration(seconds: attempt));
    }
  }
  throw last!;
}

QueryExecutor openLocalDatabase() => LazyDatabase(() async {
      await webDbkAwait(); // 密文库：等 DBK（明文库立即 null）
      final dbkHex =
          await webDbkHexAfterGate(); // gate 已放行（上一行），此处即时返回
      final sqlite3 = await WasmSqlite3.loadFromUrlString(
          await _prefetchWasmBlobUrl());
      if (_vfs == null) {
        _vfs = await IndexedDbFileSystem.open(dbName: 'abscondix');
        sqlite3.registerVirtualFileSystem(_vfs!);
      }
      return WasmDatabase.opened(
        sqlite3.open('/database', vfs: 'multipleciphers-indexeddb'),
        setup: (db) {
          // PRAGMA key 必须是连接的**第一条语句**（2026-10-23 family 实锚：
          // 放 AppDb.beforeOpen 太晚——drift 打开序先查 user_version（读库），
          // 密文库先读后 key="file is not a database" 启动崩）。setup 在任何
          // drift 查询前执行。
          if (dbkHex != null) {
            db.execute("PRAGMA key = \"x'$dbkHex'\"");
          }
        },
      );
    });

IndexedDbFileSystem? _vfs;
