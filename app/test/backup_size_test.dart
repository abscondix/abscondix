import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/crypto/key_vault.dart';
import 'package:abscondix/core/crypto/master_key.dart';
import 'package:abscondix/core/export/exporter.dart';
import 'package:abscondix/core/export/outlet.dart';
import 'package:abscondix/data/app_db.dart';

/// A5-021 复核：整库密文快照体积基准。
///
/// 云备份链：buildJson（六域 wire 行）→ seal（整包密文信封）→ 上传；
/// 路由级上限 64MB（`backupBodyLimit()`，48dd2d4）。本测试给出
/// 「密文态每行字节量」，用于外推 64MB 能容纳的数据量级与 413 触发点。
void main() {
  test('快照体积基准：3000 笔交易（E2EE 密文态）', () async {
    final vault = MemoryKeyVault();
    final mk = MasterKeyService(vault,
        argon2Memory: 16 * 1024, argon2Iters: 1, argon2Par: 1);
    final db = AppDb.test(NativeDatabase.memory(), masterKey: mk);
    addTearDown(db.close);

    final now = DateTime.now().toUtc().toIso8601String();
    for (var i = 0; i < 3000; i++) {
      await db.rs.put('transactions', {
        'uuid': 't-$i', 'owner_id': 'me', 'created_at': now,
        'updated_at': now, 'deleted': false, 'book_uuid': 'b',
        'category_uuid': 'c', 'kind': i.isEven ? 'expense' : 'income',
        'amount': 1234 + i, 'currency': 'CNY',
        'note': '中文备注样本$i', 'occurred_at': now,
      });
    }
    await mk.setup('probe-pass');
    await db.rs.ensureAtRestEncrypted();

    final payload = await AppExporter(db).buildJson(domains: const {
      ExportDomain.ledger,
      ExportDomain.items,
      ExportDomain.accounts,
      ExportDomain.schedule,
      ExportDomain.health,
      ExportDomain.vault,
    });
    final plainBytes = payload.bytes.length;
    final snapshot = jsonDecode(utf8.decode(payload.bytes)) as Map<String, dynamic>;
    final sealed = await (await mk.requireCipher()).seal(snapshot);
    final sealedBytes = utf8.encode(sealed).length;

    final perRow = sealedBytes / 3000;
    // ignore: avoid_print
    print('PROBE rows=3000 plain=$plainBytes sealed=$sealedBytes '
        'perRow=${perRow.toStringAsFixed(1)}B '
        '64MB≈${(64 * 1024 * 1024 / perRow / 10000).toStringAsFixed(1)}万行');
    expect(sealedBytes, greaterThan(plainBytes),
        reason: '整包密文（hex）应大于明文快照');
    expect(perRow, lessThan(16 * 1024),
        reason: '单笔 <16KB 量级（套娃膨胀异常即红）');
  });
}
