/// 生物识别快速解锁（十一轮：指纹/FaceID——用户可选开关，默认关；
/// 十三轮性能批重构为 v2 DEK 凭据）。
///
/// 设计边界（设置页副文案告知）：主口令派生 KEK 只用于解包 DEK，生物识别
/// 不能"凭空解锁"——启用时把 **DEK** 存入平台安全存储（iOS Keychain /
/// Android Keystore 经 flutter_secure_storage），解锁时经 local_auth 验证
/// 在场后取回 DEK 直接解锁（零 Argon2id——本地 vault 快捷路径不承担离线
/// 暴力破解防御成本，KDF 只在口令路径全强度执行）。
/// v1（存主口令明文）→ v2（存 DEK）收益：①解锁从 KDF 秒级降到毫秒级；
/// ②vault 泄漏面收缩（DEK 只解本地库，主口令不驻留、不撞库、不随口令
/// 跨端复用）；③改口令不改 DEK → 凭据永不失效。
/// 安全性=设备级安全存储（root/备份提取可绕过生物识别）——弱于纯口令
/// 记忆，换取便利；选择权在用户（默认关）。
library;

import 'dart:typed_data';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:local_auth_darwin/local_auth_darwin.dart';

import '../config.dart' show kDekBytes;
import 'hex.dart';
import 'key_vault.dart';

/// 解锁凭据：[BioCredential.dek]=v2 秒解路径；[BioCredential.legacyPass]=
/// v1 存量主口令（迁移源——解锁成功后应调 [BiometricUnlock.migrateToDek]）。
typedef BioCredential = ({Uint8List? dek, String? legacyPass});

class BiometricUnlock {
  BiometricUnlock._();
  static final _auth = LocalAuthentication();

  static const _dekVaultKey = 'biometric_dek'; // v2：DEK（hex）
  static const _legacyPassKey = 'biometric_master_pass'; // v1：主口令（清退中）

  /// vault 注入点（生产=平台实现；测试换 MemoryKeyVault）
  static KeyVault Function() vaultFactory = () => PlatformKeyVault();

  /// 设备是否具备生物识别能力
  static Future<bool> supported() async {
    try {
      final ok = await _auth.canCheckBiometrics;
      final types = await _auth.getAvailableBiometrics();
      return ok && types.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  /// 启用（v2）：验证生物识别 → 存 DEK；顺手清 v1 口令残留（如有）
  static Future<bool> enableDek(Uint8List dek, {String reason = ''}) async {
    final ok = await _authenticate(reason);
    if (!ok) return false;
    await migrateToDek(dek);
    return true;
  }

  /// v1→v2 迁移 / 启用写入：DEK 落 vault、清旧口令——此后秒解
  static Future<void> migrateToDek(Uint8List dek) async {
    final v = vaultFactory();
    await v.save(_dekVaultKey, bytesToHex(dek));
    await v.delete(_legacyPassKey);
  }

  /// 关闭：清存（v2+v1 全清）
  static Future<void> disable() async {
    final v = vaultFactory();
    await v.delete(_dekVaultKey);
    await v.delete(_legacyPassKey);
  }

  /// 读取凭据（不弹验证——供 [unlock] 与测试用）：
  /// v2 DEK 优先；不在则回 v1 口令；都没有=null（未启用）。
  @visibleForTesting
  static Future<BioCredential?> readCredential() async {
    final v = vaultFactory();
    final dekHex = await v.read(_dekVaultKey);
    if (dekHex != null && dekHex.length == kDekBytes * 2) {
      try {
        return (dek: hexToBytes(dekHex), legacyPass: null);
      } on FormatException {
        // hex 损坏——回落 v1（若有）
      }
    }
    final legacy = await v.read(_legacyPassKey);
    if (legacy == null || legacy.isEmpty) return null;
    return (dek: null, legacyPass: legacy);
  }

  /// 解锁：读凭据 → 验证生物识别 → 返回凭据（null=未启用/验证失败/凭据损坏）
  static Future<BioCredential?> unlock({String reason = ''}) async {
    final cred = await readCredential();
    if (cred == null) return null;
    final ok = await _authenticate(reason);
    return ok ? cred : null;
  }

  static Future<bool> _authenticate(String reason) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false, // 允许系统回退（PIN/图案）——厂商兼容
        ),
        authMessages: const <AuthMessages>[
          AndroidAuthMessages(
            signInTitle: '验证以解锁',
            biometricHint: '',
          ),
          IOSAuthMessages(
            cancelButton: '取消',
            lockOut: '请先在系统设置中启用生物识别',
          ),
        ],
      );
    } catch (_) {
      return false;
    }
  }
}
