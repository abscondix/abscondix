import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:abscondix/core/crypto/hex.dart';
import 'package:abscondix/core/crypto/kdf_native.dart';

/// KDF 固定向量（跨端一致性基准；审查 A1a 未覆盖项：「hash-wasm 与纯
/// Dart Argon2id 字节级一致性」）。
///
/// 向量：pwd=32×0x01，salt=16×0x02，Argon2id v=0x13，hashLength=32；
/// - V1 = 生产参数形状（m=64MiB, t=3, p=1）
/// - V2 = 多 lane 形状（m=64KiB, t=3, p=4）
///
/// 期望值经三方独立核对（2026-10-05）：
///   argon2-cffi 25.1.0（libargon2 C 实现）
///   == Chrome 154 + hash-wasm UMD（app/web/hash-wasm.umd.js，生产同一份）
///   == 本实现（cryptography 纯 Dart）。
/// 本测试锁定纯 Dart 输出的字节值：cryptography 升级若致漂移此处转红。
void main() {
  test('Argon2id 固定向量：纯 Dart == hash-wasm == libargon2', () async {
    final engine = NativeKdfEngine();
    final pwd = Uint8List(32)..fillRange(0, 32, 1);
    final salt = Uint8List(16)..fillRange(0, 16, 2);

    final v1 = await engine.deriveKeyBytes(pwd, salt, m: 65536, t: 3, p: 1);
    expect(bytesToHex(v1),
        '577a81cb3dc2546446cda5871efa74c3393a40b1708589be07bd4c95afd1223e');

    final v2 = await engine.deriveKeyBytes(pwd, salt, m: 64, t: 3, p: 4);
    expect(bytesToHex(v2),
        'd38f3b81e30cd2bb524616fdc13fae1eb6110bc0c2ec0f8f6fd3f40f053c72c1');
  });
}
