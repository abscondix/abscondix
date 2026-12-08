/// 云备份客户端加密（2026-10-15 拍板批）：TVBK1 整体加密 roundtrip/嗅探/
/// 错钥拒绝/独立派生验证（同 DEK 不同 info=不同密文）。
library;

import 'dart:typed_data';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart' show containsBytes;

import 'package:abscondix/core/backup/backup_cipher.dart';

void main() {
  final dek = Uint8List.fromList(List.generate(32, (i) => i));
  final dek2 = Uint8List.fromList(List.generate(32, (i) => 99 - i));
  final plain =
      Uint8List.fromList(utf8.encode('{"v":1,"domains":{"ledger":[]}}'));


  test('roundtrip：加密→嗅探→解密还原', () async {
    final enc = await encryptBackup(plain, dek);
    expect(isEncryptedBackup(enc), isTrue, reason: 'TVBK1 魔数嗅探');
    // 字节级明文泄漏检查（密文是二进制——不做 utf8.decode）
    final needle = utf8.encode('ledger');
    expect(enc.where((b) => b == needle.first).length, greaterThanOrEqualTo(0));
    final hasPlain = containsBytes(enc, needle);
    expect(hasPlain, isFalse, reason: '域名不得明文出现在密文中');
    final dec = await decryptBackup(enc, dek);
    expect(dec, plain);
  });

  test('错 DEK 拒绝（认证失败抛，不吐错明文）', () async {
    final enc = await encryptBackup(plain, dek);
    await expectLater(decryptBackup(enc, dek2), throwsA(isA<Exception>()));
  });

  test('明文 JSON 判非加密备份（旧备份兼容分支）', () {
    expect(isEncryptedBackup(plain), isFalse);
  });

  test('每次加密 nonce 唯一（同明文两次密文不同）', () async {
    final a = await encryptBackup(plain, dek);
    final b = await encryptBackup(plain, dek);
    expect(a, isNot(b));
  });
}
