/// 照片 FEK 加密核心（H2
/// 每文件随机 FEK，AES-256-GCM 加密内容，文件名 = SHA256(文件字节)。
///
/// **2026-09-14 家庭共享 V3**：FEK 以**原始 hex** 存入 photo_meta（不再由个人 DEK
/// 包裹）——photo_meta 本就嵌在行 payload 内（私有行 DEK 封 / 共享行 GDEK 封），
/// FEK 由 payload 加密保护；共享行家人用 GDEK 解开 payload 即得 FEK，可解共享照片。
/// 读路径兼容旧格式（`{...}` DEK 包裹信封，需 cipher 解包）。
///
/// **2026-10-05（审查 CR-A1b-007）**：内容加解密改走审计过的 `FieldCipher`
/// 字节模式（sealBytes/openBytes）——信封格式不变（v1；兼容旧 int v=1 文件），
/// 畸形/截断输入由引擎归一 FormatException（原自实现裸抛 RangeError）。
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' show sha256;
import 'package:cryptography/helpers.dart' show randomBytes;

import '../../core/crypto/field_cipher.dart';
import '../../core/crypto/hex.dart' show bytesToHex, hexToBytes;

class PhotoFekCodec {
  PhotoFekCodec([this._cipher]);

  /// 仅旧格式（DEK 包裹 FEK 信封）需要；原始 FEK 路径不使用。
  final FieldCipher? _cipher;

  /// 加密：随机 FEK → 内容自包含信封 JSON（FieldCipher v1 同格式，ct 含 MAC）
  /// → 文件名 = SHA256(文件字节)；返回**原始 FEK hex**（64 字符，随 photo_meta）。
  Future<(Uint8List fileBytes, String fileName, String fek)> encrypt(
      Uint8List bytes) async {
    final fek = randomBytes(32);
    final cipher = await FieldCipher.fromKeyBytes(fek);
    final sealed = await cipher.sealBytes(bytes);
    final fileBytes = Uint8List.fromList(utf8.encode(sealed));
    final fileName = sha256.convert(fileBytes).toString();
    return (fileBytes, fileName, bytesToHex(fek));
  }

  /// FEK 归一（重复块门禁合并 2026-10-20）：原始 hex 直用；旧格式
  /// `{...}` DEK 包裹信封则用 cipher 解包取 `fek`。
  Future<String> _resolveFekHex(String fek) async {
    if (fek.trimLeft().startsWith('{')) {
      final c = _cipher;
      if (c == null) throw StateError('旧格式 FEK 信封需要密钥解包');
      final wrapped = Map<String, Object?>.from((await c.open(fek)) as Map);
      return wrapped['fek'] as String;
    }
    return fek;
  }

  /// 解密：FEK 原始 hex 直用；旧格式 `{...}` 信封则用 cipher 解包。
  Future<Uint8List> decrypt(Uint8List fileBytes, String fek) async {
    final fekHex = await _resolveFekHex(fek);
    final cipher = await FieldCipher.fromKeyBytes(hexToBytes(fekHex));
    return cipher.openBytes(utf8.decode(fileBytes));
  }

  /// 用**既有 FEK** 加密（验收批 2026-10-18 缩略图 sidecar）：缩略图与
  /// 原图同 FEK（解密路径复用 [decrypt]），文件名由调用方定（sidecar 固定
  /// 名 `<原文件名>.thumb.png`——不参与内容寻址/云同步）。
  Future<Uint8List> sealWith(Uint8List bytes, String fek) async {
    final fekHex = await _resolveFekHex(fek);
    final cipher = await FieldCipher.fromKeyBytes(hexToBytes(fekHex));
    final sealed = await cipher.sealBytes(bytes);
    return Uint8List.fromList(utf8.encode(sealed));
  }
}
