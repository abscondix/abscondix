/// 字段加密引擎：AES-256-GCM，密文形态 `{v,alg,iv,ct}` JSON→TEXT。
/// v1=无 AAD（存量行/独立信封：云备份、传输包、组密钥、应急包等）；
/// v2=GCM AAD 绑定行身份（table|uuid，审查 CR-A1a-005：同表同 DEK 下
/// server/存储把行 A 的合法密文搬到行 B 不再能通过认证）。同步 payload 与
/// 未来本地字段加密（P1）共用同一引擎。
library;

import 'dart:convert';
import 'hex.dart';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import '../config.dart';

/// 密文 envelope 判据（单一口径，审查 CR-A2-009）：JSON 对象且含 "alg"。
/// 原判据散落两处（row_store `_isEnvelope` 带 `{` 前缀检查、sync_dao `_isCipher`
/// 仅子串）——统一为严格版：畸形 `x"alg"x` 不再误判为密文。
bool isCipherEnvelope(String payload) =>
    payload.length > 2 && payload[0] == '{' && payload.contains('"alg"');

class FieldCipher {
  FieldCipher._(this._key);

  static const _alg = 'aes-256-gcm';

  final SecretKey _key;
  final AesGcm _aes = AesGcm.with256bits();

  /// 由 DEK 字节构造
  static Future<FieldCipher> fromDekBytes(Uint8List dek) async {
    if (dek.length != kDekBytes) {
      throw ArgumentError.value(dek.length, 'dek', 'DEK 必须 $kDekBytes 字节');
    }
    return FieldCipher._(SecretKey(dek));
  }

  /// 由任意 32 字节密钥构造（家庭共享：GDEK / 邀请码派生密钥复用同一引擎）
  static Future<FieldCipher> fromKeyBytes(Uint8List key) async {
    if (key.length != kDekBytes) {
      throw ArgumentError.value(key.length, 'key', '密钥必须 $kDekBytes 字节');
    }
    return FieldCipher._(SecretKey(key));
  }

  /// 行身份 AAD（审查 CR-A1a-005）：密文绑定「表名+行 uuid」——同一 DEK 下
  /// 跨行搬运密文时 GCM 认证失败。不含 owner_id/updated_at：二者存在「只改列
  /// 不重封 payload」的合法路径（软删/加组/认领/轮换时间戳刷新），全绑会使
  /// 存量行解不开；同行重放（伪造 updated_at）由 LWW 与后续协议批处理。
  static String rowAad(String table, String uuid) => '$table|$uuid';

  /// 加密任意可 JSON 化对象（Map/List/String/num/bool/null）→ 密文 JSON 字符串。
  /// [aad] 非空 = v2 信封（AAD 参与 GCM 认证）；null = v1（兼容存量/独立信封）。
  Future<String> seal(Object? plaintext, {String? aad}) async {
    final nonce = _aes.newNonce();
    final box = await _aes.encrypt(
      utf8.encode(jsonEncode(plaintext)),
      secretKey: _key,
      nonce: nonce,
      aad: aad == null ? const <int>[] : utf8.encode(aad),
    );
    final envelope = {
      'v': aad == null ? kCipherEnvelopeV1 : kCipherEnvelopeV2,
      'alg': _alg,
      'iv': bytesToHex(nonce),
      'ct': bytesToHex(box.cipherText + box.mac.bytes),
    };
    return jsonEncode(envelope);
  }

  /// 解密 seal 产物 → 原对象。[aad] 须与 seal 侧一致：v2 信封必须给 aad
  /// （缺=FormatException，不降级为无 AAD 解密）；v1（存量）忽略 aad 兼容。
  Future<Object?> open(String sealed, {String? aad}) async =>
      jsonDecode(utf8.decode(await _openRaw(sealed, aad: aad)));

  /// 原始字节封包（审查 CR-A1b-007：照片内容等大 blob 复用本审计引擎）——
  /// 与 [seal] 同信封格式（v1、无 AAD），明文不做 JSON 化。
  Future<String> sealBytes(Uint8List bytes) async {
    final nonce = _aes.newNonce();
    final box = await _aes.encrypt(bytes, secretKey: _key, nonce: nonce);
    return jsonEncode({
      'v': kCipherEnvelopeV1,
      'alg': _alg,
      'iv': bytesToHex(nonce),
      'ct': bytesToHex(box.cipherText + box.mac.bytes),
    });
  }

  /// 原始字节解包（与 [sealBytes] 配对；认证失败抛 SecretBoxAuthenticationError，
  /// 畸形/截断归一 FormatException）。
  Future<Uint8List> openBytes(String sealed, {String? aad}) =>
      _openRaw(sealed, aad: aad);

  /// 信封解析 + 解密公共路径（open/openBytes 共用）：返回明文原始字节。
  Future<Uint8List> _openRaw(String sealed, {String? aad}) async {
    final env = jsonDecode(sealed) as Map<String, dynamic>;
    if (env['alg'] != _alg) {
      throw FormatException('未知加密算法：${env['alg']}');
    }
    // 审查 CR-A1a-012：版本显式校验——未知版本 fail-closed。已知集：v2（AAD）、
    // v1（存量）；历史照片文件曾以 **int 1** 写 v（photo_store_crypto 旧实现），
    // 一并接受（语义同 v1，无 AAD）。
    final v = env['v'];
    final isV2 = v == kCipherEnvelopeV2;
    if (!isV2 && v != kCipherEnvelopeV1 && v != 1) {
      throw FormatException('未知密文版本：$v');
    }
    if (isV2 && aad == null) {
      throw FormatException('v2 密文缺少行身份 AAD');
    }
    final raw = hexToBytes(env['ct'] as String);
    const macLen = 16; // GCM 128bit tag
    // 审查 CR-A1a-003 同族：截断 ct 归一为 FormatException，不裸抛 RangeError
    if (raw.length < macLen) {
      throw FormatException('密文载荷截断（ct 长度 ${raw.length} < $macLen）');
    }
    final ct = raw.sublist(0, raw.length - macLen);
    final mac = Mac(raw.sublist(raw.length - macLen));
    final clear = await _aes.decrypt(
      SecretBox(ct, nonce: hexToBytes(env['iv'] as String), mac: mac),
      secretKey: _key,
      aad: isV2 ? utf8.encode(aad!) : const <int>[],
    );
    return Uint8List.fromList(clear);
  }
}
