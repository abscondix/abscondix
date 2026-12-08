import 'dart:convert';

import 'package:abscondix/core/crypto/key_vault.dart';
import 'package:abscondix/core/crypto/master_key.dart';
import 'package:flutter_test/flutter_test.dart';

/// 性能基准：单行加解密 < 5ms、千行 < 3s。
/// AES-GCM 纯 Dart 实现远低于阈值；本测试同时打印实测值供记录。
/// Argon2 解锁基准用轻参数跑（信封参数自记录，生产参数见 config 注释）。
void main() {
  test('基准：单行 seal/open < 5ms，千行全流程 < 3s', () async {
    final mk = MasterKeyService(MemoryKeyVault(),
        argon2Memory: 16 * 1024, argon2Iters: 1, argon2Par: 1);
    await mk.setup('bench-passphrase');
    final cipher = await mk.requireCipher();

    final row = <String, Object?>{
      'uuid': 'bench-row-0001',
      'owner_id': 'me',
      'created_at': '2026-09-06T10:00:00.000000Z',
      'updated_at': '2026-09-06T10:00:00.000000Z',
      'deleted': false,
      'book_uuid': 'seed-book-daily-0001',
      'category_uuid': 'sc2-e-survival-food',
      'kind': 'expense',
      'amount': 12345,
      'currency': 'CNY',
      'note': '基准测试备注-午餐-地铁-咖啡',
      'occurred_at': '2026-09-06T10:00:00.000000Z',
    };

    // 预热（JIT/AOT 首次开销不计）
    await cipher.open(await cipher.seal(row));

    // 单行 seal
    final sw1 = Stopwatch()..start();
    const n = 200;
    final sealed = <String>[];
    for (var i = 0; i < n; i++) {
      sealed.add(await cipher.seal(row));
    }
    sw1.stop();
    final sealMs = sw1.elapsedMicroseconds / 1000 / n;

    // 单行 open
    final sw2 = Stopwatch()..start();
    for (var i = 0; i < n; i++) {
      await cipher.open(sealed[i]);
    }
    sw2.stop();
    final openMs = sw2.elapsedMicroseconds / 1000 / n;

    // 千行全流程（seal 1000 + open 1000）
    final sw3 = Stopwatch()..start();
    final thousand = <String>[];
    for (var i = 0; i < 1000; i++) {
      thousand.add(await cipher.seal(row));
    }
    for (final s in thousand) {
      await cipher.open(s);
    }
    sw3.stop();

    // ignore: avoid_print
    print('基准实测：seal ${sealMs.toStringAsFixed(3)}ms/行, '
        'open ${openMs.toStringAsFixed(3)}ms/行, '
        '千行往返 ${sw3.elapsedMilliseconds}ms');

    expect(sealMs, lessThan(5), reason: '单行加密必须 <5ms（AC）');
    expect(openMs, lessThan(5), reason: '单行解密必须 <5ms（AC）');
    expect(sw3.elapsed, lessThan(const Duration(seconds: 3)), reason: '千行迁移 <3s（AC）');
  });

  test('基准：信封 JSON 结构完整（salt/kdf/nonce/ct 全就位）', () async {
    final mk = MasterKeyService(MemoryKeyVault(),
        argon2Memory: 16 * 1024, argon2Iters: 1, argon2Par: 1);
    final envelope = await mk.setup('structure-pass');
    final env = jsonDecode(envelope) as Map<String, dynamic>;
    expect(env['v'], '1');
    expect(env['alg'], 'argon2id+aes-256-gcm');
    expect((env['salt'] as String).length, 32, reason: '16字节 salt hex');
    expect(env['kdf'], containsPair('m', 16 * 1024));
    expect((env['nonce'] as String).length, 24, reason: '12字节 nonce hex');
    expect((env['ct'] as String).length, greaterThan(0));
  });
}
