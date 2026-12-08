/// 家庭共享 V2（A2）：成员身份密钥对（X25519）+ ECIES 组信封。
///
/// 目的：轮换 GDEK 时由管理员**为每个剩余成员**分别裹新 GDEK——无需对方在场、
/// 无需旧 GDEK 传输，前向安全不依赖 server 保密性。
///
/// - **私钥不落盘**：由个人 DEK 经 HKDF-SHA256 域分离**确定性派生**（同一用户各
///   设备 DEK 一致 → 同一身份密钥对；换 DEK=身份重置，与旧密文不可读同边界）。
/// - **公钥上传 server**（公开信息）；轮换时管理员取各成员公钥。
/// - **ECIES**：临时 X25519 密钥对 + ECDH → HKDF-SHA256 → AES-256-GCM 封 GDEK；
///   信封 `{v,alg:'x25519+aes-256-gcm',epk,box}`（epk=临时公钥，box=字段密文）。
library;

import 'dart:convert';
import 'hex.dart';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import '../config.dart';
import 'field_cipher.dart';
import 'group_key.dart';

class GroupIdentity {
  GroupIdentity._(this._keyPair);

  final SimpleKeyPair _keyPair;

  static final X25519 _x = X25519();
  static final Hkdf _hkdf = Hkdf(hmac: Hmac.sha256(), outputLength: 32);

  static const _identityInfo = 'abscondix.group.identity.v1';
  static const _eciesInfo = 'abscondix.group.ecies.v1';
  static const eciesAlg = 'x25519+aes-256-gcm';

  /// 由个人 DEK 派生身份密钥对（确定性；不落盘）
  static Future<GroupIdentity> fromDek(Uint8List dek) async {
    final seedKey =
        await _hkdf.deriveKey(secretKey: SecretKey(dek), info: utf8.encode(_identityInfo));
    final seed = await seedKey.extractBytes();
    return GroupIdentity._(await _x.newKeyPairFromSeed(seed));
  }

  /// 公钥 hex（上传 server / 供他人裹 GDEK）
  Future<String> publicKeyHex() async {
    final pub = await _keyPair.extractPublicKey();
    return bytesToHex(pub.bytes);
  }

  /// 解 ECIES 信封 → GDEK hex（本机为该信封收件人）。
  /// 信封整体来自不可信 server：结构/epk/box 任何畸形一律归一
  /// GroupKeyException（fail-closed），不裸抛库异常。
  Future<String> unwrapGdek(String envelopeJson) async {
    final Map<String, dynamic> env;
    try {
      env = jsonDecode(envelopeJson) as Map<String, dynamic>;
    } catch (_) {
      throw GroupKeyException('组信封格式不合法', code: 'gk_envelope_bad');
    }
    if (env['alg'] != eciesAlg) {
      throw GroupKeyException('未知组信封算法：${env['alg']}');
    }
    final epk = _parsePubkey(env['epk'], '组信封 epk');
    final shared =
        await _ecdh(keyPair: _keyPair, remote: epk, what: '对端临时公钥非法（低阶点）');
    final cipher = await FieldCipher.fromKeyBytes(await _deriveAesKey(shared));
    final boxRaw = env['box'];
    if (boxRaw is! String) {
      throw GroupKeyException('组信封内容不合法', code: 'gk_content_bad');
    }
    final Object? obj;
    try {
      obj = await cipher.open(boxRaw);
    } on SecretBoxAuthenticationError {
      throw GroupKeyException('组信封解包失败（本机非收件人）', code: 'gk_envelope_bad');
    } catch (_) {
      // 畸形 box（截断 ct 的 RangeError、非法 hex 的 FormatException 等）归一
      throw GroupKeyException('组信封内容不合法', code: 'gk_content_bad');
    }
    final gdek = obj is Map ? obj['gdek'] : null;
    if (gdek is! String || gdek.length != kDekBytes * 2) {
      throw GroupKeyException('组信封内容不合法', code: 'gk_content_bad');
    }
    return gdek;
  }

  static Future<Uint8List> _deriveAesKey(SecretKey shared) async {
    final k = await _hkdf.deriveKey(secretKey: shared, info: utf8.encode(_eciesInfo));
    return Uint8List.fromList(await k.extractBytes());
  }

  /// 公钥 hex → 公钥对象；类型/hex/长度非法一律归一 GroupKeyException
  /// （审查 CR-A1a-017：库对长度错误抛裸 ArgumentError；长度格式在
  /// [X25519.sharedSecretKey] 内校验，由 [_ecdh] 的 catch 一并兜住）。
  static SimplePublicKey _parsePubkey(Object? hex, String what) {
    try {
      return SimplePublicKey(hexToBytes(hex as String), type: KeyPairType.x25519);
    } catch (_) {
      throw GroupKeyException('$what非法（格式）', code: 'gk_envelope_bad');
    }
  }

  /// ECDH 统一口（审查 CR-A1a-001，含 Web 面收口）：X25519 低阶点防护 +
  /// 后端差异归一。纯 Dart 后端（VM）对低阶点返回**全零共享密钥**（下方
  /// 检查拒绝）；Chrome WebCrypto 后端在 deriveBits 直接 reject，库抛裸
  /// StateError（`flutter test --platform chrome` 实测）——两平台异构失败
  /// 一律归一 GroupKeyException 同码 fail-closed，收发两侧共用。
  static Future<SecretKey> _ecdh({
    required KeyPair keyPair,
    required SimplePublicKey remote,
    required String what,
  }) async {
    final SecretKey shared;
    try {
      shared = await _x.sharedSecretKey(keyPair: keyPair, remotePublicKey: remote);
    } catch (_) {
      throw GroupKeyException('组信封密钥协商失败：$what', code: 'gk_envelope_bad');
    }
    final b = await shared.extractBytes();
    var acc = 0;
    for (final x in b) {
      acc |= x;
    }
    if (acc == 0) {
      throw GroupKeyException('组信封密钥协商失败：$what', code: 'gk_envelope_bad');
    }
    return shared;
  }

  /// 为收件人公钥裹 GDEK（ECIES；发送方只需收件人公钥，无需自身身份私钥）
  static Future<String> wrapGdekForPubkey(String pubHex, String gdekHex) async {
    final recipient = _parsePubkey(pubHex, '收件人公钥');
    final eph = await _x.newKeyPair();
    final shared = await _ecdh(
        keyPair: eph, remote: recipient, what: '收件人公钥非法（低阶点）');
    final cipher = await FieldCipher.fromKeyBytes(await _deriveAesKey(shared));
    final box = await cipher.seal({'gdek': gdekHex});
    final ephPub = await eph.extractPublicKey();
    return jsonEncode({
      'v': 1,
      'alg': eciesAlg,
      'epk': bytesToHex(ephPub.bytes),
      'box': box,
    });
  }

}
