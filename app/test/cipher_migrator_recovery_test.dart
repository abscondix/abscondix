/// 顶替中断恢复（审查 CR-A1a-006）：改名序列非原子——窗口内崩溃后主库
/// 路径不存在，旧实现按全新安装静默建空加密库。本测试为纯文件操作
/// （不打开 SQLite），锁死各崩溃现场的正确恢复去向。
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:abscondix/core/crypto/cipher_migrator.dart';

void main() {
  late Directory tmp;
  late File db;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('cmig-recover-');
    db = File('${tmp.path}/abscondix.sqlite');
  });

  tearDown(() async {
    // ignore: avoid_slow_async_io
    await tmp.delete(recursive: true);
  });

  File side(String suffix) => File('${db.path}$suffix');

  test('主库在=零操作（含迁移完成留底 .plaintext.bak）', () async {
    db.writeAsStringSync('encrypted-db');
    side('.plaintext.bak').writeAsStringSync('old-plain');
    await CipherMigrator.recoverInterruptedSwap(db);
    expect(db.readAsStringSync(), 'encrypted-db');
    expect(side('.plaintext.bak').readAsStringSync(), 'old-plain');
  });

  test('顶替窗口崩溃：主库缺 + .enc 在 → .enc 顶回；残留明文 wal/shm 挪开防污染', () async {
    side('.enc').writeAsStringSync('migrated-enc');
    side('.plaintext.bak').writeAsStringSync('old-plain');
    side('-wal').writeAsStringSync('stale-plain-wal'); // 改名 wal 前崩溃
    await CipherMigrator.recoverInterruptedSwap(db);
    expect(db.existsSync(), isTrue);
    expect(db.readAsStringSync(), 'migrated-enc', reason: '完整迁移产物顶回主库');
    expect(side('-wal').existsSync(), isFalse, reason: '明文 wal 不得留在加密库旁');
    expect(side('.plaintext.bak-wal').readAsStringSync(), 'stale-plain-wal');
    expect(side('.enc').existsSync(), isFalse);
  });

  test('无 .enc 可顶替：回滚明文库（下次启动重迁），绝不建空库', () async {
    side('.plaintext.bak').writeAsStringSync('old-plain');
    await CipherMigrator.recoverInterruptedSwap(db);
    expect(db.readAsStringSync(), 'old-plain', reason: '数据回滚保留，绝不静默清空');
  });

  test('全空=全新安装：零操作（后续按新装建加密库）', () async {
    await CipherMigrator.recoverInterruptedSwap(db);
    expect(db.existsSync(), isFalse);
  });

  test('明文头判定（CR-A4-001 真机修复）：标准头=明文；随机盐/短文件=非明文', () async {
    db.writeAsBytesSync(
        [...'SQLite format 3\u0000'.codeUnits, ...List.filled(48, 0)]);
    expect(await CipherMigrator.hasPlaintextHeader(db), isTrue);

    // 加密库首 16 字节=随机盐（sqlite3mc 默认）
    db.writeAsBytesSync(List.generate(64, (i) => (i * 7 + 3) & 0xFF));
    expect(await CipherMigrator.hasPlaintextHeader(db), isFalse);

    db.writeAsBytesSync([0, 1, 2]); // 短文件
    expect(await CipherMigrator.hasPlaintextHeader(db), isFalse);
  });

  test('索引重建 DDL：目标库内直接重建（反向 ATTACH；Redmi 实锚回归）', () {
    final con = sqlite3.openInMemory();
    con.execute('CREATE TABLE "records"("table" TEXT, updated_at TEXT)');
    // 历史实现 `CREATE INDEX enc.ix ON enc."records"` 非法（near "."）——反向
    // ATTACH 后目标=主库，不带任何 schema 限定（Redmi 迁移首跑实锚）。
    con.execute(CipherMigrator.buildIndexDdl(
        'UNIQUE ', 'idx_records_sync', 'records', ' ("table", updated_at)'));
    final ix =
        con.select("SELECT name FROM sqlite_master WHERE type = 'index'");
    expect(ix.single['name'], 'idx_records_sync');
    con.close();
  });

  test('全链迁移（VM 明文库模拟）：表/索引/user_version/application_id 保真拷贝', () async {
    // 源明文库：两张表 + 一条索引 + user_version=12 + application_id 非零
    final src = sqlite3.open(db.path);
    src.execute('PRAGMA user_version = 12');
    src.execute('PRAGMA application_id = 1196444482');
    src.execute('CREATE TABLE "records"(uuid TEXT PRIMARY KEY, "table" TEXT, '
        'updated_at TEXT, payload TEXT)');
    src.execute('CREATE TABLE "meta"(k TEXT PRIMARY KEY, v TEXT)');
    src.execute('INSERT INTO records VALUES(\'r1\',\'items\',\'t1\',\'p\')');
    src.execute('INSERT INTO meta VALUES(\'k\',\'v\')');
    src.execute('CREATE INDEX idx_records_sync ON records("table", updated_at)');
    src.close();

    // 2026-10-28 native assets 批后 VM 测试环境也有 cipher（sqlite3mc）：
    // 迁移产出密文库 → 后续读取须带 key（无 cipher 环境则明文读取兼容）
    await CipherMigrator.ensureEncrypted(db, 'vm-test-dbk', requireCipher: false);

    final out = sqlite3.open(db.path);
    try {
      out.execute("PRAGMA key = 'vm-test-dbk'"); // 密文环境；明文环境该 pragma 被忽略
      expect(out.select('PRAGMA user_version').first['user_version'], 12,
          reason: 'user_version 不丢——drift 不再误判全新库走 createAll');
      expect(out.select('PRAGMA application_id').first['application_id'],
          1196444482, reason: 'application_id 非零保留');
      expect(
          out.select("SELECT name FROM sqlite_master WHERE type='index'")
              .map((r) => r['name']),
          contains('idx_records_sync'));
      expect(out.select('SELECT count(*) c FROM records').first['c'], 1);
      expect(out.select('SELECT count(*) c FROM meta').first['c'], 1);
    } finally {
      out.close();
    }
    // 顶替留底仍在（稳定态下次启动才清）
    expect(File('${db.path}.plaintext.bak').existsSync(), isTrue);
  });

  test('密文自检：无 cipher 环境中止迁移 / 有 cipher 环境正向迁移（自适应）',
      () async {
    final src = sqlite3.open(db.path);
    src.execute('CREATE TABLE t(a)');
    src.execute('INSERT INTO t VALUES(1)');
    src.close();

    // 环境探测（2026-10-28）：native assets 后 VM 也有 cipher——用
    // 「带 key 建临时库→裸读必须失败」探明能力，双环境分别断言。
    final probe = File('${db.path}.probe');
    if (probe.existsSync()) probe.deleteSync();
    final pw = sqlite3.open(probe.path);
    pw.execute("PRAGMA key = 'probe-key'");
    pw.execute('CREATE TABLE x(a)');
    pw.close();
    var hasCipher = false;
    try {
      final pr = sqlite3.open(probe.path);
      pr.select('SELECT * FROM x');
      pr.close();
    } catch (_) {
      hasCipher = true;
    }
    probe.deleteSync();

    if (!hasCipher) {
      // 无 cipher：默认 requireCipher=true 必须拒绝产出明文
      await expectLater(
          CipherMigrator.ensureEncrypted(db, 'vm-test-dbk'),
          throwsA(isA<StateError>()));
      expect(File('${db.path}.enc').existsSync(), isFalse, reason: '半成品清理');
      expect(db.existsSync(), isTrue, reason: '原库保持不动');
      final out = sqlite3.open(db.path);
      try {
        expect(out.select('SELECT count(*) c FROM t').first['c'], 1);
      } finally {
        out.close();
      }
    } else {
      // 有 cipher：迁移成功 → 密文+可读
      await CipherMigrator.ensureEncrypted(db, 'vm-test-dbk');
      expect(db.existsSync(), isTrue);
      final out = sqlite3.open(db.path);
      try {
        out.execute("PRAGMA key = 'vm-test-dbk'");
        expect(out.select('SELECT count(*) c FROM t').first['c'], 1);
      } finally {
        out.close();
      }
    }
  });

  test('稳定态清理留底（CR-A4-015）：.plaintext.bak* 三件删除，主库不动', () async {
    db.writeAsStringSync('encrypted-db');
    side('.plaintext.bak').writeAsStringSync('old-plain');
    side('.plaintext.bak-wal').writeAsStringSync('old-wal');
    side('.plaintext.bak-shm').writeAsStringSync('old-shm');

    await CipherMigrator.purgePlaintextBackup(db);

    expect(db.readAsStringSync(), 'encrypted-db', reason: '主库不得误删');
    expect(side('.plaintext.bak').existsSync(), isFalse);
    expect(side('.plaintext.bak-wal').existsSync(), isFalse);
    expect(side('.plaintext.bak-shm').existsSync(), isFalse);
  });
}
