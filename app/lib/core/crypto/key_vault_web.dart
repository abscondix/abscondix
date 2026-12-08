/// web 实现：localStorage（web=调试主阵地；DEK 不出浏览器，at-rest 保护为已知
/// 边界——完整隐私态在移动端 Keystore/Keychain，见 key_vault.dart 头注）。
// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
library;

import 'dart:html' show window;

class VaultBackend {
  static const _prefix = 'abscondix.vault.';

  Future<void> save(String key, String value) async {
    window.localStorage['$_prefix$key'] = value;
  }

  Future<String?> read(String key) async => window.localStorage['$_prefix$key'];

  Future<void> delete(String key) async {
    window.localStorage.remove('$_prefix$key');
  }
}
