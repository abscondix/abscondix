import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/helpers.dart' show randomBytes;
import 'package:abscondix/core/crypto/field_cipher.dart';
import 'package:abscondix/core/crypto/group_identity.dart';
import 'package:abscondix/core/crypto/group_key.dart';
import 'package:flutter_test/flutter_test.dart';

/// V2a-1 成员身份密钥（X25519）+ ECIES 组信封。
void main() {
  Uint8List dek() => Uint8List.fromList(randomBytes(32));

  test('同 DEK 派生同一身份公钥（确定性；跨设备一致）', () async {
    final d = dek();
    final a = await GroupIdentity.fromDek(d);
    final b = await GroupIdentity.fromDek(d);
    expect(await a.publicKeyHex(), await b.publicKeyHex());
    expect((await a.publicKeyHex()).length, 64);
  });

  test('不同 DEK → 不同身份公钥', () async {
    final a = await GroupIdentity.fromDek(dek());
    final b = await GroupIdentity.fromDek(dek());
    expect(await a.publicKeyHex(), isNot(await b.publicKeyHex()));
  });

  test('ECIES：A 为 B 公钥裹 GDEK → B 解出；C 解不开', () async {
    final gdek = GroupKeyService.generateGdekHex();
    final idB = await GroupIdentity.fromDek(dek());
    final idC = await GroupIdentity.fromDek(dek());
    final pubB = await idB.publicKeyHex();

    final envelope = await GroupIdentity.wrapGdekForPubkey(pubB, gdek);
    expect(envelope.contains(gdek), isFalse, reason: '信封不含明文 GDEK');

    expect(await idB.unwrapGdek(envelope), gdek, reason: 'B 解出同一 GDEK');
    expect(() => idC.unwrapGdek(envelope), throwsA(isA<GroupKeyException>()));
  });

  test('ECIES 信封结构（alg/epk/box）', () async {
    final gdek = GroupKeyService.generateGdekHex();
    final id = await GroupIdentity.fromDek(dek());
    final env = await GroupIdentity.wrapGdekForPubkey(await id.publicKeyHex(), gdek);
    expect(env.contains('"alg":"${GroupIdentity.eciesAlg}"'), isTrue);
    expect(env.contains('"epk"'), isTrue);
    expect(env.contains('"box"'), isTrue);
  });

  test('低阶点防护（CR-A1a-001）：全零 epk 的伪造信封被拒绝', () async {
    // 攻击者视角：X25519 对全零 u 的共享密钥=全零（RFC 7748 低阶点），
    // 据此可自行派生派生密钥、封装任选 GDEK 的“合法”信封。
    final zeros = Uint8List(32);
    final hkdf = Hkdf(hmac: Hmac.sha256(), outputLength: 32);
    final key = await hkdf.deriveKey(
        secretKey: SecretKey(zeros), info: utf8.encode('abscondix.group.ecies.v1'));
    final cipher =
        await FieldCipher.fromKeyBytes(Uint8List.fromList(await key.extractBytes()));
    final forged = jsonEncode({
      'v': 1,
      'alg': GroupIdentity.eciesAlg,
      'epk': '00' * 32,
      'box': await cipher.seal({'gdek': 'f' * 64}),
    });
    final victim = await GroupIdentity.fromDek(dek());
    await expectLater(victim.unwrapGdek(forged), throwsA(isA<GroupKeyException>()),
        reason: '修复前此信封会被成功解出（攻击者 GDEK 被采纳）');
  });

  test('低阶点防护：为低阶收件人公钥裹 GDEK 被拒绝（send 侧同口）', () async {
    expect(() => GroupIdentity.wrapGdekForPubkey('00' * 32, 'f' * 64),
        throwsA(isA<GroupKeyException>()));
  });

  test('信封输入归一（CR-A1a-001 Web 面 / CR-A1a-017）：畸形 epk/box 不裸抛', () async {
    final victim = await GroupIdentity.fromDek(dek());
    Future<void> bad(Map<String, Object?> env) => expectLater(
        victim.unwrapGdek(jsonEncode(env)), throwsA(isA<GroupKeyException>()));

    // epk 非 hex / 非字符串 / 长度错误（31 字节；库内校验抛 ArgumentError 的旧路径）
    await bad({'v': 1, 'alg': GroupIdentity.eciesAlg, 'epk': 'zz', 'box': '{}'});
    await bad({'v': 1, 'alg': GroupIdentity.eciesAlg, 'epk': 42, 'box': '{}'});
    await bad({'v': 1, 'alg': GroupIdentity.eciesAlg, 'epk': 'ab' * 31, 'box': '{}'});

    // 合法 epk（正常点）但 box 畸形：截断 ct（旧 RangeError）/ 非字符串
    final id = await GroupIdentity.fromDek(dek());
    final okEnv = jsonDecode(await GroupIdentity.wrapGdekForPubkey(
        await id.publicKeyHex(), GroupKeyService.generateGdekHex())) as Map<String, dynamic>;
    final epk = okEnv['epk'] as String;
    await bad({
      'v': 1,
      'alg': GroupIdentity.eciesAlg,
      'epk': epk,
      'box': jsonEncode({'v': 1, 'alg': 'aes-256-gcm', 'iv': '00' * 12, 'ct': '00'}),
    });
    await bad({'v': 1, 'alg': GroupIdentity.eciesAlg, 'epk': epk, 'box': 7});

    // 顶层非 JSON 对象
    await expectLater(
        victim.unwrapGdek('not-json'), throwsA(isA<GroupKeyException>()));
  });
}
