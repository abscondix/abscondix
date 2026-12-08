import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:abscondix/core/crypto/key_vault.dart';
import 'package:abscondix/core/crypto/master_key.dart';
import 'package:abscondix/data/app_db.dart';

import 'generated/schema_v8.dart' as v8;

/// H2 AC 钉死：本地 at-rest 列加密。
/// ①文件检视=零明文 **payload** 业务数据（启用 E2EE 后；行级明文列 table/uuid/
///   时间戳由 Android S3MC 整库加密承担——CR-A4-012 口径对齐，真机验收）
/// ②VACUUM 后文件内容扫描无明文残留
/// ④千行迁移 <3s（单行 <5ms 见 crypto_bench_test）
/// ⑤迁移可回滚（pre_v9_backup 存在且完整）
void main() {
  late Directory tmp;
  late File dbFile;
  late MemoryKeyVault vault;
  late MasterKeyService mk;
  late AppDb db;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('atrest');
    dbFile = File('${tmp.path}/a.db');
    vault = MemoryKeyVault();
    mk = MasterKeyService(vault,
        argon2Memory: 16 * 1024, argon2Iters: 1, argon2Par: 1);
    db = AppDb.test(NativeDatabase.createInBackground(dbFile), masterKey: mk);
  });

  tearDown(() async {
    await db.close();
    // ignore: avoid_slow_async_io
    await tmp.delete(recursive: true);
  });

  test('AC①② 启用 E2EE 后 DB 文件零明文业务数据（VACUUM 覆盖明文页）', () async {
    // 明文态写入业务数据（含中文备注——明文页的探测词）
    final now = DateTime.now().toUtc().toIso8601String();
    for (var i = 0; i < 20; i++) {
      await db.rs.put('transactions', {
        'uuid': 't-$i', 'owner_id': 'me', 'created_at': now, 'updated_at': now,
        'deleted': false, 'book_uuid': 'b', 'category_uuid': 'c',
        'kind': 'expense', 'amount': 1000 + i, 'currency': 'CNY',
        'note': '机密备注$i', 'occurred_at': now,
      });
    }
    // 对照：未启用 E2EE 前文件可读出明文
    await db.customSelect('SELECT 1').get();
    final plainBefore = await dbFile.readAsBytes();
    expect(utf8.decode(plainBefore, allowMalformed: true).contains('机密备注'),
        isTrue, reason: '前置对照：明文库文件可读出业务词');

    // 密钥事件：setup → DEK 可用 → at-rest 全量转密文 + VACUUM
    await mk.setup('at-rest-pass');
    final converted = await db.rs.ensureAtRestEncrypted();
    expect(converted, 20, reason: '20 行全部转换');
    expect(await db.rs.plainRowCount(), 0);

    // AC①②：文件字节扫描零明文（utf8 扫描——SQLite 文本以 UTF-8 存储；
    // 审查 CR-A1a-014：原注释误称「utf8/utf16 双探测」）
    await db.customSelect('SELECT 1').get();
    final bytes = await dbFile.readAsBytes();
    final utf8Text = utf8.decode(bytes, allowMalformed: true);
    expect(utf8Text.contains('机密备注'), isFalse,
        reason: 'AC① 文件零明文 payload（行级列由 S3MC 真机承担，见头注）');
    expect(utf8Text.contains('expense'), isFalse,
        reason: 'AC① 业务枚举值不在文件字节');
    // payload 全部是密文 envelope
    final rows = await db.customSelect(
        'SELECT payload FROM records',
        variables: const [],
    ).get();
    for (final r in rows) {
      expect((r.data['payload'] as String).contains('"alg"'), isTrue,
          reason: 'AC① payload 全为密文 envelope');
    }

    // 读取功能不回归：解密后业务值完整
    final j = await db.rs.byUuid('transactions', 't-0');
    expect(j?['note'], '机密备注0');
    expect(j?['amount'], 1000);
  });

  test('CR-A1b-003 锁定态 fail-closed：密文行不得按明文解析、写入不得落明文', () async {
    final now = DateTime.now().toUtc().toIso8601String();
    await mk.setup('locked-pass');
    await db.rs.put('transactions', {
      'uuid': 'lk-1', 'owner_id': 'me', 'created_at': now, 'updated_at': now,
      'deleted': false, 'book_uuid': 'b', 'category_uuid': 'c',
      'kind': 'expense', 'amount': 100, 'currency': 'CNY',
      'note': '锁定验证行', 'occurred_at': now,
    });
    expect((await db.rs.byUuid('transactions', 'lk-1'))?['note'], '锁定验证行',
        reason: '前置：解锁态可读');

    // 模拟退出登录：DEK 清空 + 行存明文缓存/解密器一并失效（生产 onLocked 路径）
    await mk.lock();
    await db.rs.onLocked();

    // 读：密文行不可见（修复前返回 {v,alg,iv,ct} 垃圾行、业务字段全缺）
    expect(await db.rs.byUuid('transactions', 'lk-1'), isNull);
    expect(await db.rs.scan('transactions'), isEmpty);

    // 写：拒绝落明文（修复前静默写明文 JSON）
    await expectLater(
      db.rs.put('transactions', {
        'uuid': 'lk-2', 'owner_id': 'me', 'created_at': now, 'updated_at': now,
        'deleted': false, 'book_uuid': 'b', 'category_uuid': 'c',
        'kind': 'expense', 'amount': 200, 'currency': 'CNY',
        'note': '锁定新写入', 'occurred_at': now,
      }),
      throwsA(isA<MasterKeyException>()),
    );
    final rawRows = await db.customSelect(
        "SELECT payload FROM records WHERE uuid = 'lk-2'",
        variables: const []).get();
    expect(rawRows, isEmpty, reason: '无钥写入被拒后磁盘不得出现明文行');
  });

  test('CR-A1a-005 行身份 AAD：库内跨行搬运密文不可读（不炸、不串数据）', () async {
    final now = DateTime.now().toUtc().toIso8601String();
    await mk.setup('aad-pass');
    for (final (u, note) in [('aad-a', 'A 的机密'), ('aad-b', 'B 的机密')]) {
      await db.rs.put('transactions', {
        'uuid': u, 'owner_id': 'me', 'created_at': now, 'updated_at': now,
        'deleted': false, 'book_uuid': 'b', 'category_uuid': 'c',
        'kind': 'expense', 'amount': 1, 'currency': 'CNY',
        'note': note, 'occurred_at': now,
      });
    }
    expect((await db.rs.byUuid('transactions', 'aad-b'))?['note'], 'B 的机密');

    // 同表同 DEK 跨行搬运 A 的密文到 B（模拟不可信 server/存储篡改）
    await db.customStatement(
        "UPDATE records SET payload = (SELECT payload FROM records WHERE uuid = 'aad-a') WHERE uuid = 'aad-b'");
    await db.rs.onLocked(); // 清明文缓存，强制重读

    expect((await db.rs.byUuid('transactions', 'aad-a'))?['note'], 'A 的机密',
        reason: '正确行身份仍可读');
    expect(await db.rs.byUuid('transactions', 'aad-b'), isNull,
        reason: 'AAD 不符→认证失败→按不可见（不得把 A 的数据串给 B）');
    final all = await db.rs.scan('transactions');
    expect(all.map((e) => e['uuid']), contains('aad-a'));
    expect(all.map((e) => e['uuid']), isNot(contains('aad-b')));
  });

  test('CR-A1a-005 存量 v1 密文在 ensureAtRestEncrypted 升级为 v2（数据不丢、幂等）', () async {
    final now = DateTime.now().toUtc().toIso8601String();
    await mk.setup('upgrade-pass');
    final cipher = await mk.requireCipher();
    // 手工造 v1 行（模拟修复前写入：无 AAD 密文）
    await db.rs.putCipher('transactions', 'v1-row', now, now,
        payload: await cipher.seal({
          'uuid': 'v1-row', 'owner_id': 'me', 'created_at': now,
          'updated_at': now, 'deleted': false, 'book_uuid': 'b',
          'category_uuid': 'c', 'kind': 'expense', 'amount': 42,
          'currency': 'CNY', 'note': '存量 v1', 'occurred_at': now,
        }));
    final before = (await db.customSelect(
            "SELECT payload FROM records WHERE uuid = 'v1-row'",
            variables: const []).get())
        .single
        .data['payload'] as String;
    expect((jsonDecode(before) as Map)['v'], '1', reason: '前置：v1 存量密文');

    final n = await db.rs.ensureAtRestEncrypted();
    expect(n, greaterThanOrEqualTo(1), reason: 'v1 行计入升级');

    final after = (await db.customSelect(
            "SELECT payload FROM records WHERE uuid = 'v1-row'",
            variables: const []).get())
        .single
        .data['payload'] as String;
    expect((jsonDecode(after) as Map)['v'], '2', reason: '升级为 v2（行身份 AAD）');
    expect((await db.rs.byUuid('transactions', 'v1-row'))?['note'], '存量 v1',
        reason: '升级不丢数据');
    expect(await db.rs.ensureAtRestEncrypted(), 0, reason: '幂等：无待升级行');
  });

  test('CR-A2-003 严格过期行短路：不解密直接跳过（bad 不增、本地不回归）', () async {
    final now = DateTime.now().toUtc();
    final newer = now.toIso8601String();
    final older = now.subtract(const Duration(hours: 1)).toIso8601String();
    await mk.setup('short-circuit');
    await db.rs.put('items', {
      'uuid': 'sc-1', 'owner_id': 'me', 'created_at': newer, 'updated_at': newer,
      'deleted': false, 'name': '本地新', 'kind': 'physical',
    });
    final (n, bad) = await db.syncDao.mergeCipherRows([
      {
        'table': 'items', 'id': 'sc-1', 'updated_at': older, 'deleted': false,
        // 畸形密文：旧实现先解密验证 → bad++；短路后不应触碰（CR-A2-003）
        'payload': '{"alg":"aes-256-gcm","v":"1","iv":"00"}',
      }
    ]);
    expect((n, bad), (0, 0), reason: '过期行不触发解密验证');
    expect((await db.rs.byUuid('items', 'sc-1'))?['name'], '本地新');
  });

  test('AC④ 千行 at-rest 转换 <3s', () async {
    final now = DateTime.now().toUtc().toIso8601String();
    for (var i = 0; i < 1000; i++) {
      await db.rs.put('transactions', {
        'uuid': 't-$i', 'owner_id': 'me', 'created_at': now, 'updated_at': now,
        'deleted': false, 'book_uuid': 'b', 'category_uuid': 'c',
        'kind': 'expense', 'amount': i, 'currency': 'CNY',
        'note': '行$i', 'occurred_at': now,
      });
    }
    await mk.setup('bench-pass');
    final sw = Stopwatch()..start();
    final converted = await db.rs.ensureAtRestEncrypted();
    sw.stop();
    expect(converted, 1000);
    expect(sw.elapsed.inSeconds, lessThan(3),
        reason: 'AC④ 千行迁移 <3s（实际 ${sw.elapsed}）');
  }, timeout: const Timeout(Duration(minutes: 2)));

  test('AC⑤ v8→v9 迁移备份可回滚（pre_v9_backup 完整保留明文）', () async {
    // 用 v8 库（drift 基线）造数据 → v9 打开迁移 → 备份 meta 存在且含原数据
    final v8File = File('${tmp.path}/v8.db');
    final v8db = v8.DatabaseAtV8(NativeDatabase.createInBackground(v8File));
    final t = '2026-09-07T10:00:00.000000Z';
    await v8db.customStatement(
      "INSERT INTO transactions "
      "(uuid, owner_id, created_at, updated_at, deleted, book_uuid, category_uuid, kind, amount, occurred_at, note) VALUES "
      "('rb-1','me','$t','$t',0,'b','c','expense',4321,'$t','回滚验证行')",
    );
    await v8db.close();

    final db2 = AppDb.test(NativeDatabase.createInBackground(v8File));
    final backup = await db2.getMeta('pre_v9_backup');
    expect(backup, isNotNull, reason: 'AC⑤ 迁移自动全量备份存在');
    final map = jsonDecode(backup!) as Map<String, dynamic>;
    final txns = (map['transactions'] as List).cast<Map<String, dynamic>>();
    expect(txns.firstWhere((x) => x['uuid'] == 'rb-1')['note'], '回滚验证行',
        reason: 'AC⑤ 备份内容完整（可 JsonRestore 恢复演练）');
    // 迁移后数据在 records（与备份双轨）
    final j = await db2.rs.byUuid('transactions', 'rb-1');
    expect(j?['note'], '回滚验证行');
    await db2.close();
  });
}
