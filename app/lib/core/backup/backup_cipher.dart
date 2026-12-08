/// 云备份客户端加密（2026-10-15 拍板：server 端不能恢复——防管理员零成本
/// 读取用户数据）：
///
/// - 密钥 = HKDF(DEK, info='abscondix-backup-v1')——自动备份零打扰（DEK 解锁
///   态在内存）；恢复必须**口令在场**（解信封→DEK→解备份）——server 只有
///   密文与信封，自助解密不可能（离线爆破口令=与行密文同级的高成本攻击，
///   非日常运营可达）。
/// - 文件头魔数 `TVBK1\n` + JSON 头（alg/nonce）+密文——与旧明文 JSON 备份
///   （'{' 开头）嗅探区分，旧备份兼容恢复。
/// - server 零改动（backup/upload 本就收 octet-stream 字节）。
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

const _magic = 'TVBK1\n';
const _info = 'abscondix-backup-v1';

/// 加密备份（[dek]=主 DEK 32B；HKDF 派生备份密钥→AES-256-GCM）
Future<Uint8List> encryptBackup(Uint8List plain, Uint8List dek) async {
  final hkdf = Hkdf(hmac: Hmac.sha256(), outputLength: 32);
  final keyData = await hkdf.deriveKey(
      secretKey: SecretKey(dek), info: utf8.encode(_info));
  final key = SecretKey(await keyData.extractBytes());
  final nonce = AesGcm.with256bits().newNonce();
  final box = await AesGcm.with256bits()
      .encrypt(plain, secretKey: key, nonce: nonce);
  final head = utf8.encode('$_magic${jsonEncode({
        'alg': 'aes-256-gcm+hkdf-dek',
        'nonce': nonce.toList(),
        'mac': box.mac.bytes.toList(),
      })}\n');
  return Uint8List.fromList([...head, ...box.cipherText]);
}

/// 是否加密备份（魔数嗅探——旧明文 JSON 走 false 分支兼容恢复）
bool isEncryptedBackup(Uint8List bytes) {
  final magicBytes = utf8.encode(_magic);
  if (bytes.length < magicBytes.length) return false;
  for (var i = 0; i < magicBytes.length; i++) {
    if (bytes[i] != magicBytes[i]) return false;
  }
  return true;
}

/// 解密备份（口令在场链路解出的 DEK；认证失败抛——调用方提示口令/密钥不匹配）
Future<Uint8List> decryptBackup(Uint8List blob, Uint8List dek) async {
  // 字节安全解析（密文是任意二进制——不得经 String 往返）：
  // [magic][head JSON]\n[cipher]
  final magicLen = utf8.encode(_magic).length;
  final nl = blob.indexOf(0x0a, magicLen);
  if (nl < 0) throw const FormatException('备份头损坏');
  final head = jsonDecode(utf8.decode(blob.sublist(magicLen, nl)))
      as Map<String, dynamic>;
  final nonce = <int>[for (final e in head['nonce'] as List) e as int];
  final mac = <int>[for (final e in head['mac'] as List) e as int];
  final hkdf = Hkdf(hmac: Hmac.sha256(), outputLength: 32);
  final keyData = await hkdf.deriveKey(
      secretKey: SecretKey(dek), info: utf8.encode(_info));
  final key = SecretKey(await keyData.extractBytes());
  final clear = await AesGcm.with256bits().decrypt(
      SecretBox(blob.sublist(nl + 1), nonce: nonce, mac: Mac(mac)),
      secretKey: key);
  return Uint8List.fromList(clear);
}
