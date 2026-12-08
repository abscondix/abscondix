import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// TOTP（RFC 6238，HMAC-SHA1）——**纯端上计算**：secret 只存在于内存/payload
/// 密文，永不离开设备、永不上行（保险库红线）。默认 6 位/30 秒（RFC 默认参数）。
String totpCode(String base32Secret,
    {int digits = 6, int period = 30, DateTime? at}) {
  final key = base32Decode(base32Secret);
  if (key.isEmpty) return '';
  final t = at ?? DateTime.now();
  final counter = t.toUtc().millisecondsSinceEpoch ~/ 1000 ~/ period;
  final msg = Uint8List(8);
  ByteData.view(msg.buffer).setUint64(0, counter, Endian.big);
  final h = Hmac(sha1, key).convert(msg).bytes;
  final off = h[19] & 0x0f; // 动态截断（RFC 4226 §5.3）
  final bin = ((h[off] & 0x7f) << 24) |
      ((h[off + 1] & 0xff) << 16) |
      ((h[off + 2] & 0xff) << 8) |
      (h[off + 3] & 0xff);
  return (bin % _pow10(digits)).toString().padLeft(digits, '0');
}

/// 当前码剩余有效秒数（1..period——倒计时展示用）
int totpRemainingSeconds({int period = 30, DateTime? at}) {
  final s = (at ?? DateTime.now()).toUtc().millisecondsSinceEpoch ~/ 1000;
  return period - (s % period);
}

/// RFC 4648 Base32 解码（忽略空格/连字符、大小写不敏感——用户从二维码/
/// 后台复制常带分隔符）
Uint8List base32Decode(String input) {
  final clean = input.toUpperCase().replaceAll(RegExp(r'[^A-Z2-7]'), '');
  if (clean.isEmpty) return Uint8List(0);
  final out = <int>[];
  var buffer = 0;
  var bits = 0;
  for (final code in clean.codeUnits) {
    final v = _alphabet.indexOf(String.fromCharCode(code));
    // 正则已剔除 [A-Z2-7] 之外字符，_alphabet 同集——v 恒 ≥0（CR-B5-015 死分支已删）
    buffer = (buffer << 5) | v;
    bits += 5;
    if (bits >= 8) {
      bits -= 8;
      out.add((buffer >> bits) & 0xff);
    }
  }
  return Uint8List.fromList(out);
}

/// TOTP secret 规范校验与归一（CR-B5-003）：仅允许字母表字符 + 空格/连字符
/// （大小写不敏感），去分隔后长度 ≥16 且为 8 的整数倍（RFC 4648 分组；
/// HMAC 密钥 ≥10 字节的安全下限）。
/// 返回归一化大写串（无分隔）；非法返回 null——**不再静默剔除** `0/1/8/9`
/// 等误抄字符产出悄然改动的密钥（生成的验证码永远错误且无提示）。
String? normalizeTotpSecret(String input) {
  final upper = input.toUpperCase().trim();
  final stripped = upper.replaceAll(RegExp(r'[\s-]'), '');
  if (stripped.isEmpty) return null;
  // 只允许字母表 + 空格/连字符分隔；含常误抄的 0/1/8/9/其它符号即非法
  if (!RegExp(r'^[A-Z2-7]+$').hasMatch(stripped)) return null;
  if (stripped.length < 16 || stripped.length % 8 != 0) return null;
  return stripped;
}

const _alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';

int _pow10(int n) {
  var r = 1;
  for (var i = 0; i < n; i++) {
    r *= 10;
  }
  return r;
}
