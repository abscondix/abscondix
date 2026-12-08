import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'hex.dart' show bytesToHex;
import 'secure_storage_options.dart';

/// 本地库加密密钥（DBK，2026-09-12 SQLCipher 全库加密）：
/// 随机 32 字节 hex，生成一次存平台安全存储（KeyStore/Keychain）——
/// 防「设备被物理拿到直读库文件」；不防恶意进程读安全存储（平台边界）。
/// 与 E2EE 主口令独立（未启用 E2EE 的用户同样获得 at-rest 加密）。
class DbkStore {
  static const _kDbk = 'local_dbk';

  static const _storage =
      FlutterSecureStorage(aOptions: kAndroidSecureStorageOptions);

  static final RegExp _hex64 = RegExp(r'^[0-9a-f]{64}$');

  /// 已有值校验与生成（纯函数，可测）：
  /// - null=首次安装 → [generate]
  /// - 完整 64 位小写 hex → 原样返回
  /// - 其余（部分写入/存储损坏）→ **抛错拒绝覆盖**：审查 CR-A1a-008——
  ///   静默覆盖会让旧加密库永久无法打开且无副本（不可逆数据丢失）。
  static String materialize(String? existing, String Function() generate) {
    if (existing == null) return generate();
    if (!_hex64.hasMatch(existing)) {
      throw StateError(
          '本地库密钥损坏（长度 ${existing.length}，应 64 位 hex）——拒绝覆盖；'
          '请从备份恢复安全存储，勿清除应用数据');
    }
    return existing;
  }

  static String _newHex() {
    final rng = Random.secure();
    final bytes = List<int>.generate(32, (_) => rng.nextInt(256));
    return bytesToHex(bytes);
  }

  /// 读或建（首次安装生成）；失败抛错——密钥拿不到宁可不开库
  static Future<String> readOrCreate() async {
    final existing = await _storage.read(key: _kDbk);
    final value = materialize(existing, _newHex);
    if (existing == null) {
      await _storage.write(key: _kDbk, value: value);
    }
    return value;
  }
}
