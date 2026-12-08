import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../core/crypto/cipher_migrator.dart';

/// IO 平台：清理迁移明文备份（.plaintext.bak*）——恢复出厂/远程擦除后
/// 明文整库不得残留（2026-10-28 实锚：purge 从未接线，77MB 存储不降）。
Future<void> purgePlaintextBackupForApp() async {
  try {
    final dir = await getApplicationDocumentsDirectory();
    await CipherMigrator.purgePlaintextBackup(
        File('${dir.path}${Platform.pathSeparator}abscondix.sqlite'));
  } catch (_) {/* 路径不可用（沙盒/测试）：best-effort */}
}
