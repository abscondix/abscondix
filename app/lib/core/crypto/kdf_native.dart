/// 原生端 KDF（Android/iOS/桌面）：cryptography 纯 Dart Argon2id（AOT 机器码）。
/// 与 v1.1 起的既有路径完全一致——零行为变化。
library;

import 'package:cryptography/cryptography.dart';

import 'kdf_stub.dart';
export 'kdf_stub.dart';

class NativeKdfEngine implements KdfEngine {
  @override
  Future<List<int>> deriveKeyBytes(List<int> password, List<int> salt,
      {required int m, required int t, required int p, int hashLength = 32}) async {
    final key = await Argon2id(
      memory: m,
      iterations: t,
      parallelism: p,
      hashLength: hashLength,
    ).deriveKey(secretKey: SecretKey(password), nonce: salt);
    return await key.extractBytes();
  }
}

KdfEngine createKdfEngine() => NativeKdfEngine();
