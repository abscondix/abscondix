/// RFC 4122 v4 uuid，零依赖实现。
/// 用 [Random.secure]（加密安全随机），替换早期时间戳+LCG 方案——
/// 弱随机的 uuid 在多设备同步时会碰撞，secure 是同步正确性的前提。
library;

import 'dart:math';

import 'crypto/hex.dart' show bytesToHex;

final _rng = Random.secure();

String newUuid() {
  final b = List<int>.generate(16, (_) => _rng.nextInt(256));
  b[6] = (b[6] & 0x0f) | 0x40; // version 4
  b[8] = (b[8] & 0x3f) | 0x80; // RFC variant
  final h = bytesToHex(b);
  return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-'
      '${h.substring(16, 20)}-${h.substring(20, 32)}';
}
