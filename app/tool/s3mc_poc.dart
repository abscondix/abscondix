// S3MC wasm PoC（2026-10-23 web at-rest 解锁验证）：
// 验证 sqlite3mc.wasm + IndexedDbFileSystem + `multipleciphers-` VFS 前缀 +
// PRAGMA key/rekey 全链。运行方式见 s3mc_poc.html；结果走 console.log
// （POC_ 前缀），Playwright 断言。
// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
// （纯 web 工具页，同 key_vault_web/saver_web 先例：为零新增依赖暂用 dart:html）
import 'dart:html' as html;

import 'package:sqlite3/wasm.dart';

const kHexKey =
    "x'0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef'";

void log(String m) {
  // ignore: avoid_print
  print('POC_$m');
  html.window.console.log('POC_$m');
}

Future<void> main() async {
  final query = html.window.location.search ?? '';
  final phase = query.contains('phase=2') ? 2 : 1;
  final plain = query.contains('plain=1');
  final sqlite3 = await WasmSqlite3.loadFromUrlString('sqlite3mc.wasm');
  final vfs = await IndexedDbFileSystem.open(dbName: 'poc');
  sqlite3.registerVirtualFileSystem(vfs);
  log('VFS_NAME=${vfs.name}');
  if (phase == 2) {
    try {
      final names = await IndexedDbFileSystem.databases();
      log('P2_IDB_NAMES=$names');
      final probe = sqlite3.open('/poc-db', vfs: 'multipleciphers-indexeddb');
      probe.execute("PRAGMA key = \"$kHexKey\";");
      final pc = probe.select('PRAGMA page_count').first.values.first;
      final sm = probe
          .select('SELECT name FROM sqlite_master')
          .map((r) => r['name'])
          .join(',');
      log('P2_PAGECOUNT=$pc MASTER=$sm');
      probe.close();
    } catch (e) {
      log('P2_PROBE_ERR:${('$e').substring(0, 140)}');
    }
  }

  if (phase == 1) {
    // ---- 阶段一：加密 VFS 打开 + rekey 明文库 + 写入 ----
    final CommonDatabase db;
    try {
      db = sqlite3.open('/poc-db',
          // ignore: avoid_redundant_argument_values
          vfs: plain ? null : 'multipleciphers-indexeddb');
      log('OPEN_MC_OK');
    } catch (e) {
      log('OPEN_MC_FAIL:$e');
      return;
    }
    try {
      if (!plain) {
        // 先试直接 key（新库=空文件，PRAGMA key 即设密钥）
        db.execute("PRAGMA key = \"$kHexKey\";");
      }
      db.execute('CREATE TABLE IF NOT EXISTS t(x TEXT)');
      db.execute("INSERT INTO t VALUES ('secret-data-123')");
      final n = db.select('SELECT COUNT(*) c FROM t').first['c'];
      log('WRITE_OK rows=$n');
      // 2026-10-23 竞态定位：**不 close**——保持连接与 page 存活，观察
      // 数据是否稳定落盘（close 链路疑似 S3MC xDelete 抹库，另行处理）
      await vfs.flush(); // IndexedDB 后台落盘——显式冲刷再进阶段二
      log('PHASE1_DONE');
    } catch (e) {
      log('KEY_WRITE_FAIL:$e');
    }
  } else {
    // ---- 阶段二（新进程/新 wasm 实例）：错钥应拒/对钥可读 ----
    try {
      final bad = sqlite3.open('/poc-db', vfs: 'multipleciphers-indexeddb');
      bad.execute(
          "PRAGMA key = \"x'ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff'\";");
      final r = bad.select('SELECT x FROM t LIMIT 1');
      log('BAD_KEY_UNEXPECTEDLY_READ:${r.isEmpty ? '<empty>' : r.first['x']}');
      bad.close();
    } catch (e) {
      log('BAD_KEY_REJECTED:$e'.substring(0, 120));
    }
    try {
      final good = sqlite3.open('/poc-db', vfs: 'multipleciphers-indexeddb');
      good.execute("PRAGMA key = \"$kHexKey\";");
      final r = good.select('SELECT x FROM t LIMIT 1');
      final v = r.isEmpty ? '<empty>' : r.first['x'] as String?;
      log('GOOD_KEY_READ:${v == 'secret-data-123' ? 'MATCH' : 'MISMATCH:$v'}');
      good.close();
    } catch (e) {
      log('GOOD_KEY_FAIL:$e'.substring(0, 120));
    }
    log('PHASE2_DONE');
  }
}
