import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:abscondix/core/crypto/biometric_unlock.dart';
import 'package:abscondix/core/crypto/hex.dart';
import 'package:abscondix/core/crypto/key_vault.dart';

/// 生物识别凭据 vault 逻辑（十三轮 v2 性能批）：readCredential 的版本
/// 优先级/损坏回退、migrateToDek 迁移清旧、disable 全清。
/// local_auth 验证链不在单测范围（平台插件）——readCredential 从 unlock
/// 拆分出来即为此（凭据逻辑可离线测，验证留给真机）。
void main() {
  final dek = Uint8List.fromList(List.generate(32, (i) => i));

  MemoryKeyVault useMemVault() {
    final v = MemoryKeyVault();
    BiometricUnlock.vaultFactory = () => v;
    addTearDown(
        () => BiometricUnlock.vaultFactory = () => PlatformKeyVault());
    return v;
  }

  test('未配置：readCredential=null', () async {
    useMemVault();
    expect(await BiometricUnlock.readCredential(), isNull);
  });

  test('v2 优先：DEK 在（旧口令也在）→ 返回 dek 不返回口令', () async {
    final v = useMemVault();
    await v.save('biometric_dek', bytesToHex(dek));
    await v.save('biometric_master_pass', 'legacy-pass');
    final cred = await BiometricUnlock.readCredential();
    expect(cred?.dek, dek);
    expect(cred?.legacyPass, isNull);
  });

  test('v1 回退：只有旧口令 → 返回 legacyPass', () async {
    final v = useMemVault();
    await v.save('biometric_master_pass', 'legacy-pass');
    final cred = await BiometricUnlock.readCredential();
    expect(cred?.dek, isNull);
    expect(cred?.legacyPass, 'legacy-pass');
  });

  test('v2 损坏回退：DEK 长度错/hex 非法 → 回 v1 口令', () async {
    final v = useMemVault();
    await v.save('biometric_dek', 'z' * 64); // 长度对但非法 hex
    await v.save('biometric_master_pass', 'legacy-pass');
    final cred = await BiometricUnlock.readCredential();
    expect(cred?.dek, isNull);
    expect(cred?.legacyPass, 'legacy-pass');

    final v2 = useMemVault();
    await v2.save('biometric_dek', 'abcd'); // 长度错（非 64 字符）
    expect(await BiometricUnlock.readCredential(), isNull,
        reason: '长度错且无 v1=未配置');
  });

  test('migrateToDek：写 DEK + 清旧口令（此后秒解）', () async {
    final v = useMemVault();
    await v.save('biometric_master_pass', 'legacy-pass');
    await BiometricUnlock.migrateToDek(dek);
    expect(await v.read('biometric_master_pass'), isNull);
    final cred = await BiometricUnlock.readCredential();
    expect(cred?.dek, dek);
  });

  test('disable：v2+v1 全清', () async {
    final v = useMemVault();
    await v.save('biometric_dek', bytesToHex(dek));
    await v.save('biometric_master_pass', 'legacy-pass');
    await BiometricUnlock.disable();
    expect(await v.read('biometric_dek'), isNull);
    expect(await v.read('biometric_master_pass'), isNull);
    expect(await BiometricUnlock.readCredential(), isNull);
  });
}
