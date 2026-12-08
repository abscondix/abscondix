/// sync-token 安全存储（H1 2026-09-06）：token 从 SQLite meta（明文）迁入
/// 平台安全存储（KeyVault 同一载体）。
///
/// 威胁模型补行（写入安全说明）：sync-token 泄露 = server 侧密文可被推拉/
/// 覆盖（存储权泄露）；E2EE 之下无口令不可读，端上本地库 + 云备份可恢复
/// ——属可接受条目。token=能不能拿箱子，口令=能不能开箱子。
library;

import 'key_vault.dart';

class TokenStore {
  TokenStore(this._vault,
      {Future<String?> Function()? readLegacy, Future<void> Function()? clearLegacy})
      // ignore: prefer_initializing_formals
        : _readLegacy = readLegacy,
          // ignore: prefer_initializing_formals
          _clearLegacy = clearLegacy;

  static const vaultKey = 'sync_token';

  final KeyVault _vault;

  /// 旧版迁移源（SQLite meta）；生产侧组装时注入，测试可省略。
  final Future<String?> Function()? _readLegacy;
  final Future<void> Function()? _clearLegacy;

  /// 读取（vault 优先；旧 meta 存在时一次性迁移并清除）
  Future<String?> read() async {
    final v = await _vault.read(vaultKey);
    if (v != null && v.isNotEmpty) return v;
    final legacy = await _readLegacy?.call();
    if (legacy == null || legacy.isEmpty) return null;
    await _vault.save(vaultKey, legacy);
    await _clearLegacy?.call();
    return legacy;
  }

  Future<void> save(String token) => _vault.save(vaultKey, token);
}
