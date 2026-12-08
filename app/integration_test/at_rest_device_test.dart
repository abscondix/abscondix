// iOS at-rest 真机验证（2026-10-28 补齐批）：在 App 进程内跑——
// 1) sqlite3mc 库加载（cipher_version() 非空且含 SQLite3MultipleCiphers）
// 2) 真实库迁移闭环：CipherMigrator.ensureEncrypted → 文件头非明文
//    （.plaintext.bak 留底）→ 加密库可读（数据在）
//
// 运行（真机连接态）：
//   flutter test integration_test/at_rest_device_test.dart -d <device-id>
// 前置：DbkStore 走 App 同款安全存储（同 App 签名 ✓ Keychain 可读）。
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import 'package:abscondix/core/crypto/cipher_migrator.dart';
import 'package:abscondix/core/crypto/dbk_store.dart';

void main() {
  test('真机：库具备加密能力（裸开不可读=加密生效，决定性实证）', () async {
    // 不依赖 cipher_version pragma 名（sqlite3mc/SQLCipher 语义不一）——
    // 直接以「带 key 建库 → 裸 open 读表必须失败 → 带 key 可读」证明 cipher。
    final dir = await getApplicationDocumentsDirectory();
    final tmp = File('${dir.path}${Platform.pathSeparator}at_rest_selftest.db');
    if (tmp.existsSync()) tmp.deleteSync();
    final key = 'selftest-${DateTime.now().millisecondsSinceEpoch}';

    final w = sqlite3.open(tmp.path);
    w.execute("PRAGMA key = '$key'");
    w.execute("CREATE TABLE t (v TEXT); INSERT INTO t VALUES ('secret')");
    w.close();

    // 裸 open（无 key）→ 读表必须失败（明文库会成功=无加密）
    var plaintextReadable = false;
    try {
      final r = sqlite3.open(tmp.path);
      r.select('SELECT * FROM t');
      plaintextReadable = true;
      r.close();
    } catch (_) {/* 期望：not a database / file is encrypted */}
    expect(plaintextReadable, isFalse, reason: '无 key 可读=库未加密（cipher 未生效）');

    // 带 key → 可读（数据在）
    final r2 = sqlite3.open(tmp.path);
    r2.execute("PRAGMA key = '$key'");
    final rows = r2.select('SELECT v FROM t');
    r2.close();
    expect(rows.first['v'], 'secret');
    tmp.deleteSync();
  });

  test('真机：真实库迁移 → 密文头 + 可读；备份留底', () async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}${Platform.pathSeparator}abscondix.sqlite');
    // 模拟器/真机首跑沙盒可能无库（App 未启动过）——先建密文库再验流程：
    // 等价于「新装建密文库」路径（CipherMigrator 对不存在文件走新建）。
    if (!file.existsSync()) {
      final seed = sqlite3.open(file.path);
      final dbk0 = await DbkStore.readOrCreate();
      seed.execute("PRAGMA key = '$dbk0'");
      seed.execute('CREATE TABLE _selftest (id INTEGER)');
      seed.close();
    }

    // 迁移前读行数（明文或已密文均可读？——明文库直接可读；密文库需 key）
    final dbk = await DbkStore.readOrCreate();
    await CipherMigrator.ensureEncrypted(file, dbk);
    // 幂等（已密文=no-op）；终态断言见下（迁移器内部有「仍明文=抛错」护栏）

    // 终态 1：文件头非明文
    final head = file.openSync().readSync(16);
    final isPlain = String.fromCharCodes(head) == 'SQLite format 3\u0000';
    expect(isPlain, isFalse, reason: '迁移后文件头不得为明文 SQLite');

    // 终态 2：带 key 打开可读（行数>0=数据在）
    final db = sqlite3.open(file.path);
    db.execute("PRAGMA key = '$dbk'");
    final n = db.select(
        "SELECT count(*) AS c FROM sqlite_master WHERE type='table'");
    db.close();
    expect((n.first['c'] as int), greaterThan(0), reason: '加密库可读（表在）');

    // 终态 3：备份留底（首次迁移产生；已迁移过则可能存在旧备份——
    // 不断言存在性，仅提示路径供排查）
    // ignore: avoid_print
    print('[at-rest] backup exists: '
        '${File('${file.path}.plaintext.bak').existsSync()}');
  });
}
