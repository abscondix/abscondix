/// at-rest 接线静态护栏（2026-10-04 修复批，审查 CR-A4-001 回归锚）。
///
/// 实锚：`openLocalDatabase()`（DBK + CipherMigrator + PRAGMA key 全链）曾因
/// `app_db.dart` 未接线而全仓无调用 —— Android 生产库按明文打开、DBK 从未生成。
/// 修复后以本测试扫描源码锁死两件事（纯静态，桌面/CI 均可跑）：
/// 1) AppDb 必须经 `platform_db.dart` 条件导出走 `openLocalDatabase()`；
/// 2) Android 分支的 S3MC 三件套与库路径必须与既有生产库一致
///    （Documents/abscondix.sqlite —— 接线不得换路径，换路径=换库）；
/// 3) 安全存储后端统一 EncryptedSharedPreferences（审查 CR-A1a-007 回归锚：
///    DEK/信封 与 DBK 必须是同一套 ESP 选项，禁默认 legacy 后端再分叉）。
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  String read(String rel) => File(rel).readAsStringSync();

  test('at-rest 接线：AppDb 必须走 openLocalDatabase（禁止直连默认打开）', () {
    final src = read('lib/data/app_db.dart');
    expect(src.contains('openLocalDatabase()'), isTrue,
        reason: 'AppDb._open 必须调用 openLocalDatabase()（at-rest 加密接线）');
    expect(src.contains('driftDatabase('), isFalse,
        reason: 'AppDb 不得直连 driftDatabase（会绕过 DBK/PRAGMA key）');
    expect(src.contains("import 'platform_db.dart'"), isTrue,
        reason: '必须从 platform_db.dart 条件导出取口');
  });

  test('Android 分支：S3MC 三件套在位且库路径=既有生产库', () {
    final src = read('lib/data/platform_db_io.dart');
    for (final needle in <String>[
      'DbkStore.readOrCreate()',
      'CipherMigrator.ensureEncrypted(',
      'PRAGMA key',
      'getApplicationDocumentsDirectory()',
      'abscondix.sqlite',
    ]) {
      expect(src.contains(needle), isTrue, reason: 'platform_db_io 缺失：$needle');
    }
  });

  test('密钥存储后端统一：DEK/DBK 同用 EncryptedSharedPreferences（CR-A1a-007）', () {
    final opt = read('lib/core/crypto/secure_storage_options.dart');
    expect(opt.contains('encryptedSharedPreferences: true'), isTrue,
        reason: '统一选项必须显式 ESP');

    for (final f in const [
      'lib/core/crypto/key_vault_impl.dart',
      'lib/core/crypto/dbk_store.dart',
    ]) {
      final src = read(f);
      expect(src.contains('kAndroidSecureStorageOptions'), isTrue,
          reason: '$f 必须引用统一 ESP 选项（禁默认 legacy 后端）');
      expect(RegExp(r'FlutterSecureStorage\(\s*\)').hasMatch(src), isFalse,
          reason: '$f 不得使用无参默认 FlutterSecureStorage');
    }

    // 单点收敛：lib 内除上述两文件外不得再自建 FlutterSecureStorage
    for (final e in Directory('lib').listSync(recursive: true)) {
      if (e is! File || !e.path.endsWith('.dart') || e.path.endsWith('.g.dart')) {
        continue;
      }
      final p = e.path.replaceAll('\\', '/');
      if (p.endsWith('key_vault_impl.dart') || p.endsWith('dbk_store.dart')) {
        continue;
      }
      expect(e.readAsStringSync().contains('FlutterSecureStorage('), isFalse,
          reason: '$p 意外自建 FlutterSecureStorage（安全存储须单点维护）');
    }
  });
}
