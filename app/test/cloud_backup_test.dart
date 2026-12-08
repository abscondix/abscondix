import 'dart:convert';
import 'dart:typed_data';

import 'package:abscondix/core/backup/backup_cipher.dart';
import 'package:abscondix/core/backup/cloud_backup.dart';
import 'package:abscondix/core/crypto/key_vault.dart';
import 'package:abscondix/core/crypto/master_key.dart';
import 'package:abscondix/core/entitlement/entitlement.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/seed.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

/// P2.5 包4 AC：备份密文 roundtrip（行数+抽样一致）、配额联动、损坏报错、
/// server 只见密文（假 HTTP 捕获上传体断言零明文）。

class FakeBackupHttp implements CloudBackupHttp {
  final List<Uint8List> uploads = [];
  final Map<String, Uint8List> store = {};
  var _seq = 0;
  int usedBytes = 0;

  @override
  Future<({String id, int pruned})> upload(Uint8List bytes) async {
    uploads.add(bytes);
    final id = 'v${_seq++}';
    store[id] = bytes;
    usedBytes += bytes.length;
    return (id: id, pruned: 0);
  }

  @override
  Future<int?> fetchBackupQuota() async => null; // 假客户端：无 /flags（走本地口径）

  @override
  Future<Map<String, dynamic>?> fetchFlags() async => null; // 同上（档位快照回落本地）

  @override
  Future<({List<BackupVersion> versions, int usedBytes, int keep})> list() async {
    return (
      versions: [
        for (final e in store.entries)
          BackupVersion(
              id: e.key, sizeBytes: e.value.length, uploadedAt: '2026-09-06T00:00:00.000000Z')
      ],
      usedBytes: usedBytes,
      keep: 3,
    );
  }

  @override
  Future<Uint8List> download(String id) async {
    final b = store[id];
    if (b == null) throw const CloudBackupException('版本不存在');
    return b;
  }

  @override
  Future<void> delete(String id) async {
    usedBytes -= store[id]?.length ?? 0;
    store.remove(id);
  }
}


void main() {

  late AppDb db;
  late MemoryKeyVault vault;
  late MasterKeyService mk;
  late FakeBackupHttp http;

  setUp(() async {
    vault = MemoryKeyVault();
    db = AppDb.test(NativeDatabase.memory(), masterKey: MasterKeyService(vault,
        argon2Memory: 16 * 1024, argon2Iters: 1, argon2Par: 1));
    await seedIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    await seedItemsIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    http = FakeBackupHttp();
    mk = db.masterKey;
    await mk.setup('backup-pass'); // setup 后即解锁（同一实例贯穿用例）
  });

  tearDown(() async {
    await db.close();
  });

  CloudBackupService makeSvc() => CloudBackupService(db, mk, http: http);

  test('备份→恢复 roundtrip：行数与抽样字段一致（AC）', () async {
    await db.ledgerDao.insertTransaction(
        bookUuid: (await db.ledgerDao.defaultBook())!.uuid,
        categoryUuid: 'sc2-e-survival-food',
        kind: 'expense',
        amount: 8800,
        note: '备份往返验证',
        occurredAt: DateTime(2026, 9, 6, 15));
    final txnsBefore = await scanTxns(db);

    final up = await makeSvc().backupNow();
    expect(up.ok, true, reason: up.error ?? '');
    expect(up.sizeBytes, greaterThan(0));

    // server 只见密文（AC：dump 检视的等价测试化）——2026-10-15 加密批：
    // 上传体=TVBK1 二进制密文（头 JSON 含 alg；明文/域名结构字节级不可见）
    final uploaded = http.uploads.single;
    expect(isEncryptedBackup(uploaded), isTrue, reason: 'TVBK1 魔数');
    final headEnd = uploaded.indexOf(0x0a, 6); // 跳过 'TVBK1\n' 魔数自身的换行
    expect(utf8.decode(uploaded.sublist(0, headEnd)), contains('aes-256-gcm'));
    final plainNeedle = utf8.encode('备份往返验证');
    final txnNeedle = utf8.encode('"transactions"');
    expect(containsBytes(uploaded, plainNeedle), isFalse, reason: '明文泄漏进备份上传体！');
    expect(containsBytes(uploaded, txnNeedle), isFalse, reason: '结构明文可见');

    // 恢复到全新空库（新设备：新 vault 但同 DEK 信封→adopt 模拟）
    final db2 = AppDb.test(NativeDatabase.memory());
    await seedIfEmpty(db2, lang: 'zh', catalog: loadTestSeedCatalog());
    await seedItemsIfEmpty(db2, lang: 'zh', catalog: loadTestSeedCatalog());
    final svc2 = CloudBackupService(db2, mk, http: http);
    final r = await svc2.restore(http.store.keys.first);
    expect(r.inserted, greaterThan(0));

    final txnsAfter = await scanTxns(db2);
    expect(txnsAfter.length, txnsBefore.length, reason: '流水行数一致');
    final target = txnsAfter.firstWhere((t) => t.amount == 8800);
    expect(target.note, '备份往返验证');
    await db2.close();
  });

  test('整库覆盖（CR-A1b-004）：日程/健康/保险库随云备份恢复', () async {
    const t = '2026-10-04T00:00:00.000000Z';
    await db.rs.put('schedules', {
      'uuid': 'bk-sched-1', 'owner_id': 'me', 'created_at': t,
      'updated_at': t, 'deleted': false, 'title': '备份日程', 'at': t,
    });
    await db.rs.put('health_metrics', {
      'uuid': 'bk-metric-1', 'owner_id': 'me', 'created_at': t,
      'updated_at': t, 'deleted': false, 'kind': 'weight', 'value': 61,
    });
    await db.rs.put('vault_entries', {
      'uuid': 'bk-vault-1', 'owner_id': 'me', 'created_at': t,
      'updated_at': t, 'deleted': false, 'entryType': 'password',
      'site': 'example', 'username': 'u', 'password': 'p',
    });

    final up = await makeSvc().backupNow();
    expect(up.ok, isTrue, reason: up.error ?? '');

    final db2 = AppDb.test(NativeDatabase.memory());
    addTearDown(() async => db2.close());
    final r = await CloudBackupService(db2, mk, http: http)
        .restore(http.store.keys.first);
    expect(r.inserted, greaterThan(0));
    for (final e in const [
      ('schedules', 'bk-sched-1'),
      ('health_metrics', 'bk-metric-1'),
      ('vault_entries', 'bk-vault-1'),
    ]) {
      expect(await db2.rs.byUuid(e.$1, e.$2), isNotNull,
          reason: '${e.$1} 应随整库备份恢复');
    }
    expect((await db2.rs.byUuid('vault_entries', 'bk-vault-1'))?['site'],
        'example');
  });

  test('配额联动：free 1GB 内放行；模拟撞墙返回 quota（升级触达依据）', () async {
    // 造一条用户数据：空快照恢复 0 行无法证明"恢复真发生"（CR-C1-005 配套）
    final book = await db.ledgerDao.defaultBook();
    await db.ledgerDao.insertTransaction(
        bookUuid: book!.uuid, categoryUuid: 'sc2-e-survival-food', kind: 'expense',
        amount: 123, occurredAt: DateTime.now());

    // 正常：远小于 1GB
    final ok = await makeSvc().backupNow();
    expect(ok.ok, true);

    // 撞墙：把配额覆盖调小到 1 字节以下（用户自设 1GB→改 config 不行，用 override 1B 语义：
    // override 需 >0，用 1 字节 → 任何备份都超）
    await UsageLimiter(db).overrideQuota(1);
    final blocked = await makeSvc().backupNow();
    expect(blocked.ok, false);
    expect(blocked.quota, isNotNull);
    expect(blocked.quota!.allowed, false);
    // 恢复不受配额影响（隐私本体）：恢复到**空库**应真写入行
    // （同库恢复会被 LWW 全跳过 inserted=0——旧 `>=0` 断言因此恒真，CR-C1-005）
    final db2 = AppDb.test(NativeDatabase.memory());
    await seedIfEmpty(db2, lang: 'zh', catalog: loadTestSeedCatalog());
    await seedItemsIfEmpty(db2, lang: 'zh', catalog: loadTestSeedCatalog());
    final r =
        await CloudBackupService(db2, mk, http: http).restore(http.store.keys.first);
    expect(r.inserted, greaterThan(0),
        reason: 'CR-C1-005：恢复必须真写入行（空库口径）');
    await db2.close();
  });

  test('密钥不可用：备份与恢复都明确报错（不静默）；口令恢复后可用（密钥事件）', () async {
    // 模拟安全存储被清（H1：无锁定仪式，密钥不可用=需口令恢复）
    final mkLost = MasterKeyService(vault,
        argon2Memory: 16 * 1024, argon2Iters: 1, argon2Par: 1);
    await vault.delete('dek_cache');
    db.rs.resetCipherCache();
    final up = await CloudBackupService(db, mkLost, http: http).backupNow();
    expect(up.ok, false);
    expect(up.error, contains('密钥'));
    await expectLater(
        CloudBackupService(db, mkLost, http: http).restore('v0'),
        throwsA(isA<CloudBackupException>()));

    // 密钥事件：口令恢复（本地信封在）→ 备份立即恢复可用（AC：口令只在密钥事件）
    await mkLost.unlock('backup-pass');
    final up2 = await CloudBackupService(db, mkLost, http: http).backupNow();
    expect(up2.ok, true, reason: up2.error ?? '');
  });

  test('损坏的备份体：解密失败明确报错（AEAD tag 完整性）', () async {
    await makeSvc().backupNow();
    http.store[http.store.keys.first] = Uint8List.fromList(
        utf8.encode('{"v":"1","alg":"aes-256-gcm","iv":"00","ct":"00"}'));
    await expectLater(makeSvc().restore(http.store.keys.first),
        throwsA(isA<CloudBackupException>()));
  });

  test('自动备份：开关关闭不动作；开启且过期才跑', () async {
    final svc = makeSvc();
    await svc.maybeAutoBackup(); // 开关关
    expect(http.uploads, isEmpty);

    await svc.setAutoEnabled(true);
    await svc.maybeAutoBackup(); // 首次（无上次记录）
    expect(http.uploads, hasLength(1));

    await svc.maybeAutoBackup(); // 距上次 < 24h
    expect(http.uploads, hasLength(1), reason: '间隔内不重复备份');

    await db.setMeta('backup_last_run',
        DateTime.now().toUtc().subtract(const Duration(hours: 25)).toIso8601String());
    await svc.maybeAutoBackup();
    expect(http.uploads, hasLength(2));
  });
}
