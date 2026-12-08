import 'dart:convert';
import 'dart:typed_data';

import 'package:abscondix/core/crypto/field_cipher.dart';
import 'package:abscondix/core/crypto/key_vault.dart';
import 'package:abscondix/core/crypto/master_key.dart';
import 'package:flutter_test/flutter_test.dart';

/// P2.5 S2.1 密钥体系：信封三流程 + 字段加密引擎。
/// Argon2 用轻参数（16MiB/1/1）提速；信封自记录参数，解包按信封重放。
MasterKeyService _svc({MemoryKeyVault? vault}) => MasterKeyService(
      vault ?? MemoryKeyVault(),
      argon2Memory: 16 * 1024,
      argon2Iters: 1,
      argon2Par: 1,
    );

void main() {
  group('FieldCipher（AES-256-GCM）', () {
    test('roundtrip：Map/中文/数字/null 加解密一致', () async {
      final key = MasterKeyService(MemoryKeyVault());
      final envelope = await key.setup('test-passphrase');
      await key.unlock('test-passphrase'); // setup 已解锁，此处幂等路径
      final cipher = await key.requireCipher();
      expect(envelope, isNotEmpty);

      for (final v in [
        {'kind': 'expense', 'note': '午饭 🍜', 'amount': 1234},
        ['a', 'b', 3.5, true, null],
        '纯字符串',
        42,
        null,
      ]) {
        final sealed = await cipher.seal(v);
        final env = jsonDecode(sealed) as Map<String, dynamic>;
        expect(env['alg'], 'aes-256-gcm');
        expect(env['v'], '1');
        expect(await cipher.open(sealed), v);
      }
    });

    test('密文随 nonce 变化（同明文两次加密不同密文）', () async {
      final svc = _svc();
      await svc.setup('test-passphrase');
      final cipher = await svc.requireCipher();
      final a = await cipher.seal('同一段明文');
      final b = await cipher.seal('同一段明文');
      expect(a, isNot(b));
    });

    test('篡改检测：改一个密文字节 → 解密抛认证失败', () async {
      final svc = _svc();
      await svc.setup('test-passphrase');
      final cipher = await svc.requireCipher();
      final sealed = jsonDecode(await cipher.seal('机密')) as Map<String, dynamic>;
      final ct = sealed['ct'] as String;
      final tampered = (ct.substring(0, 2) == 'ff' ? '00' : 'ff') + ct.substring(2);
      sealed['ct'] = tampered;
      await expectLater(cipher.open(jsonEncode(sealed)), throwsA(isA<Exception>()));
    });

    group('unlockWithDek（生物识别 v2 直解——2026-10-14 性能批）', () {
      test('秒解：lock 后 DEK 直解回 unlocked + currentDek 可取', () async {
        final svc = _svc();
        await svc.setup('test-passphrase');
        final dek = svc.currentDek;
        expect(dek, isNotNull, reason: 'setup 解锁后 DEK 应可取');
        expect(dek!.length, 32);
        await svc.lock();
        expect(await svc.status(), MasterKeyStatus.locked);
        expect(await svc.unlockWithDek(dek), isTrue);
        expect(await svc.status(), MasterKeyStatus.unlocked);
        expect(svc.currentDek, dek, reason: '直解后同 DEK（信封不换）');
        // 解锁后加密器可用（DEK 正确性——与 dek_cache 同信任级）
        final cipher = await svc.requireCipher();
        expect(await cipher.open(await cipher.seal('roundtrip')), 'roundtrip');
      });

      test('拒错长度 / 信封不在', () async {
        final svc = _svc();
        await svc.setup('test-passphrase');
        expect(await svc.unlockWithDek(Uint8List(31)), isFalse,
            reason: '长度不符拒解');
        final dek = svc.currentDek!;
        await svc.forget(); // 信封+缓存全清（退出登录态）
        expect(await svc.unlockWithDek(dek), isFalse,
            reason: '信封不在=状态不完整，拒解（逃生口判定依赖信封在）');
      });
    });

    test('CR-A1a-005 AAD：v2 绑行身份——跨行解不开、缺 aad 拒绝、v1 兼容', () async {
      final svc = _svc();
      await svc.setup('aad-passphrase');
      final cipher = await svc.requireCipher();
      final a = FieldCipher.rowAad('transactions', 'row-a');
      final sealed = await cipher.seal({'note': 'A'}, aad: a);
      expect((jsonDecode(sealed) as Map)['v'], '2', reason: '带 AAD 走 v2 信封');

      // 正确行身份可解
      expect(await cipher.open(sealed, aad: a), {'note': 'A'});
      // 跨行搬运（同表）：AAD 不符 → GCM 认证失败
      await expectLater(
          cipher.open(sealed, aad: FieldCipher.rowAad('transactions', 'row-b')),
          throwsA(isA<Exception>()));
      // 同 uuid 不同表同样不通过（AAD 含表名）
      await expectLater(
          cipher.open(sealed, aad: FieldCipher.rowAad('items', 'row-a')),
          throwsA(isA<Exception>()));
      // v2 缺 aad：显式拒绝（不降级为无 AAD 解密）
      await expectLater(cipher.open(sealed), throwsA(isA<FormatException>()));

      // v1（无 AAD）存量兼容：open 带 aad 参数亦按 v1 解
      final legacy = await cipher.seal({'note': 'old'});
      expect((jsonDecode(legacy) as Map)['v'], '1');
      expect(
          await cipher.open(legacy,
              aad: FieldCipher.rowAad('transactions', 'row-x')),
          {'note': 'old'});
    });

    test('错 DEK 解不开（密文与密钥绑定）', () async {
      final svcA = _svc();
      await svcA.setup('password-one');
      final cipherA = await svcA.requireCipher();
      final sealed = await cipherA.seal('hello');

      final svcB = _svc();
      await svcB.setup('password-two');
      final cipherB = await svcB.requireCipher();
      await expectLater(cipherB.open(sealed), throwsA(isA<Exception>()));
    });
  });

  group('MasterKeyService（信封三流程 + 密钥生命周期 H1）', () {
    test('setup → 密钥可用；缓存被清 → 待恢复 → 口令恢复（密钥事件）', () async {
      final vault = MemoryKeyVault();
      final svc = _svc(vault: vault);
      expect(await svc.status(), MasterKeyStatus.notSet);
      await svc.setup('correct-horse');
      expect(await svc.status(), MasterKeyStatus.unlocked);

      // 安全存储被系统清理（缓存丢失）→ 密钥待恢复（原 lock 仪式的等价模拟）
      final fresh = _svc(vault: vault);
      await vault.delete('dek_cache');
      expect(await fresh.status(), MasterKeyStatus.locked);

      await expectLater(fresh.unlock('wrong-pass'), throwsA(isA<MasterKeyException>()));
      expect(await fresh.status(), MasterKeyStatus.locked);

      await fresh.unlock('correct-horse');
      expect(await fresh.status(), MasterKeyStatus.unlocked);
    });

    test('setup 幂等保护：已设置再 setup 抛异常', () async {
      final svc = _svc();
      await svc.setup('first-passphrase');
      await expectLater(svc.setup('second-passphrase'), throwsA(isA<MasterKeyException>()));
    });

    test('口令强度：少于 8 字符拒绝', () async {
      final svc = _svc();
      await expectLater(svc.setup('short'), throwsA(isA<MasterKeyException>()));
    });

    test('changePassphrase：旧数据可解（DEK 不变，重包裹 O(1)），旧口令失效', () async {
      final svc = _svc();
      await svc.setup('old-passphrase');
      final cipherBefore = await svc.requireCipher();
      final sealed = await cipherBefore.seal({'data': '改口令前的数据'});

      await svc.changePassphrase('old-passphrase', 'new-passphrase');
      expect(await svc.status(), MasterKeyStatus.unlocked);

      // DEK 未变：旧密文照常可解
      final cipherAfter = await svc.requireCipher();
      expect(await cipherAfter.open(sealed), {'data': '改口令前的数据'});

      // 新口令可解，旧口令不行（缓存被清后走口令恢复路径）
      final vault2 = MemoryKeyVault();
      final fresh = _svc(vault: vault2);
      await fresh.setup('old-passphrase');
      await fresh.changePassphrase('old-passphrase', 'new-passphrase');
      await vault2.delete('dek_cache');
      final fresh2 = _svc(vault: vault2);
      expect(await fresh2.status(), MasterKeyStatus.locked);
      await expectLater(fresh2.unlock('old-passphrase'), throwsA(isA<MasterKeyException>()));
      await fresh2.unlock('new-passphrase');
      expect(await fresh2.status(), MasterKeyStatus.unlocked);
    });

    test('adoptEnvelope：新设备场景——server 信封+口令解包，存本机', () async {
      final vaultA = MemoryKeyVault();
      final svcA = _svc(vault: vaultA);
      final envelope = await svcA.setup('device-a-pass');

      // 设备 B：空 vault，拿到 server 信封 + 口令
      final vaultB = MemoryKeyVault();
      final svcB = _svc(vault: vaultB);
      expect(await svcB.status(), MasterKeyStatus.notSet);
      await expectLater(
          svcB.adoptEnvelope(envelope, 'wrong'), throwsA(isA<MasterKeyException>()));
      await svcB.adoptEnvelope(envelope, 'device-a-pass');
      expect(await svcB.status(), MasterKeyStatus.unlocked);
      expect(await vaultB.read('dek_envelope'), envelope);
    });

    test('DEK 常驻缓存（H1）：进程重启自动载入零口令；缓存丢失→口令恢复→缓存重写', () async {
      final vault = MemoryKeyVault();
      final svc1 = _svc(vault: vault);
      await svc1.setup('persistent-pass');

      // 新实例（进程重启模拟）：vault 缓存自动载入，无需口令（AC：零额外点击）
      final svc2 = _svc(vault: vault);
      expect(await svc2.status(), MasterKeyStatus.unlocked);

      // 安全存储被清（换机/系统清理）：新实例密钥待恢复
      await vault.delete('dek_cache');
      await vault.delete('dek_envelope'); // 换设备=信封也不在
      final svc3 = _svc(vault: vault);
      expect(await svc3.status(), MasterKeyStatus.notSet);

      // 缓存在、信封在但内存空：自动载入（requireCipher 零点击路径）
      final vaultX = MemoryKeyVault();
      final svcX = _svc(vault: vaultX);
      await svcX.setup('another-pass');
      final svcY = _svc(vault: vaultX);
      final cipher = await svcY.requireCipher();
      expect(cipher, isNotNull);
    });
  });

  group('isCipherEnvelope（CR-A2-009 单一口径）', () {
    test('严格判据：JSON 对象 + "alg"；畸形串不误判', () {
      expect(
          isCipherEnvelope(
              '{"v":"2","alg":"aes-256-gcm","iv":"x","ct":"y"}'),
          isTrue);
      expect(isCipherEnvelope('{"note":"plain"}'), isFalse);
      expect(isCipherEnvelope('x"alg"x'), isFalse, reason: '旧 sync_dao 口径会误判');
      expect(isCipherEnvelope('{}'), isFalse);
      expect(isCipherEnvelope(''), isFalse);
    });
  });
}
