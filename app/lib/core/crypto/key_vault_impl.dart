/// io/VM 实现：flutter_secure_storage（Android Keystore / iOS Keychain / 桌面）。
/// VM 测试环境不直接用（测试注入 MemoryKeyVault）。
library;

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'secure_storage_options.dart';

class VaultBackend {
  // 审查 CR-A1a-007：与 DbkStore 统一 EncryptedSharedPreferences（唯一选项
  // 来源见 secure_storage_options.dart；禁默认 legacy 后端，防两套并存）。
  final _storage =
      const FlutterSecureStorage(aOptions: kAndroidSecureStorageOptions, iOptions: kIosSecureStorageOptions);

  Future<void> save(String key, String value) => _storage.write(key: key, value: value);

  Future<String?> read(String key) => _storage.read(key: key);

  Future<void> delete(String key) => _storage.delete(key: key);
}
