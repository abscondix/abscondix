/// 平台安全存储选项统一来源（审查 CR-A1a-007，2026-10-05）。
///
/// 实锚：DBK（本地库密钥）走 `encryptedSharedPreferences: true`（ESP），而
/// DEK/信封/token（VaultBackend）走插件默认 legacy 实现——同端两套后端，
/// 插件 README 明确警告 mixed usage；且任一 ESP 实例初始化会触发插件
/// `checkAndMigrateToEncrypted`（实读 flutter_secure_storage 9.2.4 Android
/// 源码），把同存储名下的 legacy 值迁移为 ESP——`legacy 读口`随后读不到值。
/// 统一显式 ESP：算法更强（Keystore MasterKey + AES256-GCM），且迁移由插件
/// 在本选项首次启用时自动完成（既有 DEK/DBK/token 不丢）。
///
/// 本文件是该选项的**唯一来源**：所有安全存储构造必须引用
/// [kAndroidSecureStorageOptions]（护栏见 `test/at_rest_wiring_test.dart`）。
library;

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Android 选项（非 Android 平台忽略；API < 23 时插件自动回退 legacy）。
const AndroidOptions kAndroidSecureStorageOptions =
    AndroidOptions(encryptedSharedPreferences: true);

/// iOS/macOS 选项（2026-12-06 密码学深审补）：Keychain accessibility 显式
/// 钉死 unlocked_this_device——DEK 的设计边界是设备本地，插件默认 unlocked
/// （插件历史默认）会随加密备份/设备迁移带出设备。即便插件当前默认已
/// 符合，显式声明防未来改默认值（「选项唯一来源」纪律同源）。
const IOSOptions kIosSecureStorageOptions =
    IOSOptions(accessibility: KeychainAccessibility.unlocked_this_device);
