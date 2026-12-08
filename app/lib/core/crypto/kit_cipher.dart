/// 应急包密码层（E2a，server 零知识保管人的客户端半边）。
///
/// 密钥架构（同 group_key 邀请码先例，2026-10-03 校正：高熵码+SHA-256 域
/// 分离，非 Argon2id——Argon2id 留给低熵人脑口令场景；设计稿原文按此更新）：
/// - K_kit：32 字节随机包密钥（一次性生成；blob 与信封共用）
/// - 领取码：16 位防混淆字母表（≈2^80 熵）——KEK=SHA-256(域前缀+code)
/// - 信封 envelope：KEK 裹 K_kit hex（FieldCipher AES-256-GCM `{v,alg,iv,ct}`
///   串）——**server 只存不解**
/// - verifier：领取码 sha256 hex（server 领取时 timing-safe 验证）
/// - blob：K_kit 裹导出件 JSON（seal 串的 utf8 字节）——server 只见密文
///
/// 领取端（E3 web 页）用同一 wrap/unwrap 语义（dart2js 与 JS 实现共享本
/// 域分离约定与 FieldCipher envelope 形态）。
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as c;

import 'field_cipher.dart';
import 'group_key.dart' show GroupKeyService;
import 'hex.dart';
import '../errors.dart';

class KitCipherException extends DomainException {
  KitCipherException(super.message, {super.code});
}

class KitCipher {
  KitCipher._();

  /// 域分离前缀（与 group_key.deriveInviteKey 同风格；升版换前缀=换密钥族）
  static const _claimDomain = 'abscondix.kit.claim.v1:';

  /// 领取码长度（16 位防混淆字母表 ≈ 2^80 熵——暴力破解不可行，SHA-256 派生足够）
  static const kClaimCodeLength = 16;

  /// 生成领取码（防混淆字母表，同 GroupKeyService.inviteAlphabet）
  static String newClaimCode() => GroupKeyService.newInviteCode(kClaimCodeLength);

  /// 生成包密钥 K_kit（32 字节）
  static Uint8List newKitKey() {
    final hex = GroupKeyService.generateGdekHex();
    return hexToBytes(hex);
  }


  /// 领取码派生 KEK：SHA-256(域前缀 + code)
  static Uint8List deriveClaimKey(String code) => Uint8List.fromList(
      c.sha256.convert(utf8.encode('$_claimDomain$code')).bytes);

  /// 领取码 verifier（server 侧 timing-safe 比对的 sha256 hex）
  static String claimVerifier(String code) =>
      c.sha256.convert(utf8.encode(code)).toString();

  /// 用领取码裹 K_kit → 信封串（server emergency_contacts.envelope 原样存转）
  static Future<String> wrapKitKey(Uint8List kKit, String claimCode) async {
    final cipher = await FieldCipher.fromKeyBytes(deriveClaimKey(claimCode));
    return cipher.seal({'kkit': bytesToHex(kKit)});
  }

  /// 用领取码解信封 → K_kit（领取端；码错=信封损坏异常）
  static Future<Uint8List> unwrapKitKey(String envelope, String claimCode) async {
    final cipher = await FieldCipher.fromKeyBytes(deriveClaimKey(claimCode));
    try {
      final obj = await cipher.open(envelope);
      final hex = (obj as Map<String, dynamic>)['kkit'] as String?;
      if (hex == null) {
        throw KitCipherException('信封载荷形态不符', code: 'kit_envelope_bad');
      }
      return hexToBytes(hex);
    } on KitCipherException {
      rethrow;
    } catch (_) {
      throw KitCipherException('领取码不正确或信封已损坏', code: 'kit_claim_bad');
    }
  }

  /// 用 K_kit 加密导出件 → blob 字节（上传 server 的密文体）
  static Future<Uint8List> sealBlob(Object? exportData, Uint8List kKit) async {
    final cipher = await FieldCipher.fromKeyBytes(kKit);
    return Uint8List.fromList(utf8.encode(await cipher.seal(exportData)));
  }

  /// 用 K_kit 加密**原始字节**（统一容器 zip——2026-11-05 P3：blob 内层
  /// 从 JSON 换 zip 字节，信封/密钥架构不变）
  static Future<Uint8List> sealBlobBytes(Uint8List plain, Uint8List kKit) async {
    final cipher = await FieldCipher.fromKeyBytes(kKit);
    return Uint8List.fromList(utf8.encode(await cipher.sealBytes(plain)));
  }

  /// 解 blob → 导出件（领取端）
  static Future<Object?> openBlob(Uint8List blob, Uint8List kKit) async {
    final cipher = await FieldCipher.fromKeyBytes(kKit);
    try {
      return await cipher.open(utf8.decode(blob));
    } catch (_) {
      throw KitCipherException('包密钥不正确或包体已损坏', code: 'kit_blob_bad');
    }
  }
}
