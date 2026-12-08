/// 应急包密码层锚（E2a）——K_kit/领取码/信封/verifier 全链路。
/// 双向实证锚：错码解信封必炸（wrap/unwrap 对称性）。
library;

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/crypto/kit_cipher.dart';

void main() {
  test('领取码：16 位防混淆字母表（无 0/O/1/I/L）', () {
    for (var i = 0; i < 20; i++) {
      final code = KitCipher.newClaimCode();
      expect(code.length, KitCipher.kClaimCodeLength);
      for (final ch in code.split('')) {
        expect('0O1IL'.contains(ch), isFalse, reason: '防混淆字母表违例: $code');
      }
    }
  });

  test('K_kit 生成：32 字节且不重复', () {
    final a = KitCipher.newKitKey();
    final b = KitCipher.newKitKey();
    expect(a.length, 32);
    expect(a, isNot(equals(b)));
  });

  test('信封往返：wrap→unwrap 还原 K_kit；verifier=sha256(code)', () async {
    final kKit = KitCipher.newKitKey();
    final code = KitCipher.newClaimCode();
    final envelope = await KitCipher.wrapKitKey(kKit, code);
    expect(envelope.length, lessThan(64 * 1024), reason: 'server envelope 上限 64KB');
    expect(envelope.contains('kkit'), isFalse, reason: '密文不泄露载荷键名');

    final unwrapped = await KitCipher.unwrapKitKey(envelope, code);
    expect(unwrapped, equals(kKit));

    final verifier = KitCipher.claimVerifier(code);
    expect(verifier, matches(RegExp('^[0-9a-f]{64}\$')));
    // verifier 与 K_kit/信封无碰撞关系（同码同 verifier 确定性）
    expect(KitCipher.claimVerifier(code), equals(verifier));
  });

  test('双向实证：错码解信封必炸（kit_claim_bad）', () async {
    final kKit = KitCipher.newKitKey();
    final envelope = await KitCipher.wrapKitKey(kKit, KitCipher.newClaimCode());
    expect(
      () => KitCipher.unwrapKitKey(envelope, KitCipher.newClaimCode()),
      throwsA(isA<KitCipherException>()
          .having((e) => e.code, 'code', 'kit_claim_bad')),
    );
  });

  test('blob 往返：K_kit 加解导出件；错钥必炸', () async {
    final kKit = KitCipher.newKitKey();
    final export = {
      'v': 1,
      'domains': ['ledger'],
      'transactions': [
        {'note': '机密备注', 'amount': 222500},
      ],
    };
    final blob = await KitCipher.sealBlob(export, kKit);
    // 零明文断言（server 侧只存这个）
    expect(utf8.decode(blob, allowMalformed: true).contains('机密备注'), isFalse);
    expect(utf8.decode(blob, allowMalformed: true).contains('transactions'), isFalse);

    final opened = await KitCipher.openBlob(blob, kKit);
    expect(opened, equals(export));

    final wrongKey = KitCipher.newKitKey();
    expect(
      () => KitCipher.openBlob(blob, wrongKey),
      throwsA(isA<KitCipherException>().having((e) => e.code, 'code', 'kit_blob_bad')),
    );
  });
}
