/// 家庭共享组密钥（GDEK）：
/// GDEK（组数据密钥，256bit）的生成 / 包裹 / 解包。
///
/// - **组信封**：GDEK 用**成员个人 DEK** 裹 → 存 server group_envelopes（server 零解密）。
/// - **邀请信封**：GDEK 用**邀请码派生密钥**裹 → 随邀请码存 server；加入者用邀请码
///   解出 GDEK，再用自己 DEK 重裹上传（避免公钥体系，决策⑤）。
/// - 邀请码为高熵随机串（≥8 位防混淆字母表，实际客户端生成 12 位 ≈ 2^60）——
///   派生用 SHA-256 域分离即可（免慢 KDF；KDF 留给低熵口令场景）。
/// - 共享行 payload 用 GDEK 加密（批4），复用 FieldCipher 引擎（AES-256-GCM）。
library;

import 'dart:convert';
import 'hex.dart';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as c;
import 'package:cryptography/cryptography.dart' show SecretBoxAuthenticationError;
import 'package:cryptography/helpers.dart' show randomBytes;

import '../config.dart';
import '../errors.dart';
import 'field_cipher.dart';
import 'master_key.dart';

class GroupKeyException extends DomainException {
  GroupKeyException(super.message, {super.code});
}

class GroupKeyService {
  GroupKeyService(this._masterKey);

  final MasterKeyService _masterKey;

  /// 防混淆字母表（无 0/O/1/I/L），与 server/注册邀请码同风格
  static const inviteAlphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

  /// 生成 GDEK（32 字节 → 64 字符 hex）
  static String generateGdekHex() => bytesToHex(randomBytes(kDekBytes));

  /// 生成客户端自选邀请码（12 位，≈2^60 熵）。
  /// 拒绝采样消除取模偏差（审查 CR-B1-P3）：31 字符表，256 % 31 = 8——
  /// 直取模会让前 8 个字符多约 3% 概率；剔除 ≥248 的字节后重抽。
  static String newInviteCode([int length = 12]) {
    final n = inviteAlphabet.length;
    final limit = 256 - (256 % n);
    final out = StringBuffer();
    while (out.length < length) {
      for (final b in randomBytes(length * 2)) {
        if (b >= limit) continue;
        out.write(inviteAlphabet[b % n]);
        if (out.length == length) break;
      }
    }
    return out.toString();
  }

  /// 邀请码派生密钥：SHA-256(域分离前缀 + code) → 32 字节
  static Uint8List deriveInviteKey(String code) =>
      Uint8List.fromList(c.sha256.convert(utf8.encode('abscondix.group.invite.v1:$code')).bytes);

  /// 用个人 DEK 裹 GDEK → 组信封密文串
  Future<String> wrapGdekUnderDek(String gdekHex) async {
    final cipher = await _masterKey.requireCipher();
    return cipher.seal({'gdek': gdekHex});
  }

  /// 解个人 DEK 裹的组信封 → GDEK hex
  Future<String> unwrapGdekUnderDek(String sealed) async {
    final cipher = await _masterKey.requireCipher();
    try {
      final obj = await cipher.open(sealed);
      return _gdekOf(obj, '组信封');
    } on SecretBoxAuthenticationError {
      throw GroupKeyException('组信封解包失败（本机密钥不匹配）', code: 'gk_envelope_bad');
    }
  }

  /// 用邀请码裹 GDEK → 邀请信封密文串
  Future<String> wrapGdekUnderCode(String gdekHex, String code) async {
    final cipher = await FieldCipher.fromKeyBytes(deriveInviteKey(code));
    return cipher.seal({'gdek': gdekHex});
  }

  /// 用邀请码解出 GDEK hex（加入流程）
  Future<String> unwrapGdekUnderCode(String sealed, String code) async {
    final cipher = await FieldCipher.fromKeyBytes(deriveInviteKey(code));
    try {
      final obj = await cipher.open(sealed);
      return _gdekOf(obj, '邀请信封');
    } on SecretBoxAuthenticationError {
      throw GroupKeyException('邀请码不正确或信封已损坏', code: 'gk_invite_bad');
    }
  }

  /// GDEK 对应的字段加密器（批4：共享行 payload 用 GDEK 加密）
  Future<FieldCipher> cipherForGdek(String gdekHex) => cipherForGdekHex(gdekHex);

  /// 静态版（无需 MasterKeyService 实例；GroupKeyStore 复用）
  static Future<FieldCipher> cipherForGdekHex(String gdekHex) =>
      FieldCipher.fromKeyBytes(hexToBytes(gdekHex));

  static String _gdekOf(Object? obj, String what) {
    final gdek = obj is Map ? obj['gdek'] : null;
    if (gdek is! String || gdek.length != kDekBytes * 2) {
      throw GroupKeyException('$what内容不合法');
    }
    return gdek;
  }

}
