/// KDF 接口（平台实现见 kdf_native / kdf_web）
library;

abstract class KdfEngine {
  /// Argon2id 派生：m KiB 内存 / t 轮 / p 并行 → hashLength 字节
  /// （标准 raw 输出，三端字节级一致）
  Future<List<int>> deriveKeyBytes(List<int> password, List<int> salt,
      {required int m, required int t, required int p, int hashLength = 32});
}
