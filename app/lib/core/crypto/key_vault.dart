/// 密钥保险库：DEK 明文只存端上安全存储。
///
/// 三实现：原生 Keystore/Keychain（flutter_secure_storage）、web localStorage
/// （web=调试形态，at-rest 保护弱——完整隐私态在移动端
/// 测试内存。平台经条件导入选择，测试注入 MemoryKeyVault。
library;

import 'key_vault_impl.dart' if (dart.library.html) 'key_vault_web.dart' as impl;

abstract interface class KeyVault {
  Future<void> save(String key, String value);
  Future<String?> read(String key);
  Future<void> delete(String key);
}

/// 平台实现（web→localStorage；原生→flutter_secure_storage；VM→io 临时文件）
class PlatformKeyVault implements KeyVault {
  final impl.VaultBackend _backend = impl.VaultBackend();

  @override
  Future<void> save(String key, String value) => _backend.save(key, value);

  @override
  Future<String?> read(String key) => _backend.read(key);

  @override
  Future<void> delete(String key) => _backend.delete(key);
}

/// 测试内存实现
class MemoryKeyVault implements KeyVault {
  final Map<String, String> _store = {};

  @override
  Future<void> save(String key, String value) async => _store[key] = value;

  @override
  Future<String?> read(String key) async => _store[key];

  @override
  Future<void> delete(String key) async => _store.remove(key);
}
