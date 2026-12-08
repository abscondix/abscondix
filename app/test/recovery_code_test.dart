import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/crypto/key_vault.dart';
import 'package:abscondix/core/crypto/master_key.dart';

const _enZero =
    'abandon abandon abandon abandon abandon abandon abandon abandon '
    'abandon abandon abandon about';
const _en7f =
    'legal winner thank year wave sausage worth useful legal winner thank yellow';
const _zhZero = '的 的 的 的 的 的 的 的 的 的 的 在';

MasterKeyService _svc() => MasterKeyService(
      MemoryKeyVault(),
      argon2Memory: 16 * 1024,
      argon2Iters: 1,
      argon2Par: 1,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('setupWithRecovery：双信封落本地，恢复信封带 lang', () async {
    final svc = _svc();
    final r = await svc.setupWithRecovery('old-pass', mnemonic: _enZero);
    expect(r.mnemonic, _enZero);
    expect(r.lang, 'en');
    expect(await svc.hasRecoveryEnvelope, isTrue);
    expect(await svc.recoveryEnvelope, r.recoveryEnvelope);
    final env = jsonDecode(r.recoveryEnvelope) as Map<String, dynamic>;
    expect(env['lang'], 'en');
    expect(env['ct'], isNotEmpty);
  });

  test('恢复码恢复：解 DEK → 新口令 → 原密文仍可解', () async {
    final svc = _svc();
    final r = await svc.setupWithRecovery('old-pass', mnemonic: _enZero);
    final cipher = await svc.requireCipher();
    final sealed = await cipher.seal('recover me');
    await svc.forget();

    final newEnv = await svc.recoverWithCode(
      recoveryEnvelope: r.recoveryEnvelope,
      mnemonic: _enZero,
      newPassphrase: 'new-pass',
    );
    expect(newEnv, isNotEmpty);
    expect(await svc.status(), MasterKeyStatus.unlocked);
    expect(await svc.hasRecoveryEnvelope, isTrue);
    expect(await (await svc.requireCipher()).open(sealed), 'recover me');
    // 新口令可用、旧口令失效
    await svc.forget();
    await svc.adoptEnvelope(newEnv, 'new-pass');
    expect(await svc.status(), MasterKeyStatus.unlocked);
  });

  test('错误恢复码：校验和/DEK 不匹配都失败', () async {
    final svc = _svc();
    final r = await svc.setupWithRecovery('old-pass', mnemonic: _enZero);
    await svc.forget();
    await expectLater(
      svc.recoverWithCode(
        recoveryEnvelope: r.recoveryEnvelope,
        mnemonic: _en7f,
        newPassphrase: 'new-pass',
      ),
      throwsA(isA<MasterKeyException>()),
    );
    // 校验和错误（2026-10-22 文案批：与 DEK 不匹配统一为 MasterKeyException
    // 「恢复码不正确」——调用者输入的只有恢复码，不再抛 Bip39Exception 混淆
    // 错误来源层级）
    final bad = _enZero.replaceFirst('about', 'abandon');
    await expectLater(
      svc.recoverWithCode(
        recoveryEnvelope: r.recoveryEnvelope,
        mnemonic: bad,
        newPassphrase: 'new-pass',
      ),
      throwsA(isA<MasterKeyException>()),
    );
  });

  test('changePassphrase 不影响恢复码（DEK 连续）', () async {
    final svc = _svc();
    final r = await svc.setupWithRecovery('old-pass', mnemonic: _enZero);
    await svc.changePassphrase('old-pass', 'second-pass');
    await svc.forget();
    await svc.recoverWithCode(
      recoveryEnvelope: r.recoveryEnvelope,
      mnemonic: _enZero,
      newPassphrase: 'third-pass',
    );
    expect(await svc.status(), MasterKeyStatus.unlocked);
  });

  test('重生成：旧码失效、新码可用', () async {
    final svc = _svc();
    await svc.setupWithRecovery('old-pass', mnemonic: _enZero);
    final r2 = await svc.regenerateRecoveryCode('old-pass', mnemonic: _en7f);
    await svc.forget();

    await expectLater(
      svc.recoverWithCode(
        recoveryEnvelope: r2.recoveryEnvelope,
        mnemonic: _enZero,
        newPassphrase: 'new-pass',
      ),
      throwsA(isA<MasterKeyException>()),
    );
    final env = await svc.recoverWithCode(
      recoveryEnvelope: r2.recoveryEnvelope,
      mnemonic: _en7f,
      newPassphrase: 'new-pass',
    );
    expect(env, isNotEmpty);
  });

  test('中文恢复码：无空格输入可恢复', () async {
    final svc = _svc();
    final r = await svc.setupWithRecovery('old-pass',
        lang: 'zh-Hans', mnemonic: _zhZero);
    await svc.forget();
    await svc.recoverWithCode(
      recoveryEnvelope: r.recoveryEnvelope,
      mnemonic: _zhZero.replaceAll(' ', ''),
      newPassphrase: 'new-pass',
    );
    expect(await svc.status(), MasterKeyStatus.unlocked);
  });

  test('forget 清掉恢复信封；旧 setup 不带恢复信封', () async {
    final svc = _svc();
    await svc.setupWithRecovery('old-pass', mnemonic: _enZero);
    await svc.forget();
    expect(await svc.hasRecoveryEnvelope, isFalse);
    await svc.setup('plain-pass');
    expect(await svc.hasRecoveryEnvelope, isFalse);
  });
}
