import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import '../core/crypto/cipher_migrator.dart';
import '../core/crypto/dbk_store.dart';

/// 原生端库打开：
/// - **Android + iOS = 全库加密（SQLite3MultipleCiphers）**：
///   DBK 存平台安全存储（KeyStore/Keychain）；明文旧库首启自动迁移
///   （.plaintext.bak 保留可回滚）。
///   - Android：jniLibs sqlite3mc so（官方预编译 + SHA 校验）；
///   - iOS（2026-10-28 at-rest 补齐）：sqlite3 包 hooks user_defines
///     source=sqlite3mc 的预编译二进制（pubspec hooks 节）——此前 iOS
///     走系统 libsqlite3（无 cipher）本地明文，项目决策补齐。
/// - 其他原生平台（桌面/测试）= driftDatabase 默认（明文——非发布形态）。
///
/// 2026-10-04 接线修复（审查 CR-A4-001）：此前 `openLocalDatabase` 全仓无调用，
/// Android 生产按明文打开（DBK/迁移器成死代码）。本次接线，且加密库路径对齐
/// drift 既有默认（Documents/abscondix.sqlite）——**不换路径=不换库**：既有数据
/// 原地走 CipherMigrator 明文→密文迁移（.plaintext.bak 留底），新装直接建密文库。
/// 接线回归由 `app/test/at_rest_wiring_test.dart` 静态护栏锁死。
QueryExecutor openLocalDatabase() => LazyDatabase(() async {
      // at-rest 平台集 = Android + iOS（发布形态；2026-10-28 iOS 补齐批）
      final atRest = Platform.isAndroid || Platform.isIOS;
      if (!atRest) {
        return driftDatabase(name: 'abscondix');
      }
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}${Platform.pathSeparator}abscondix.sqlite');
      final dbk = await DbkStore.readOrCreate();
      await CipherMigrator.ensureEncrypted(file, dbk);
      // 明文迁移备份立即清理（2026-10-28 实锚：CR-A4-015 的 purge 从未接线——
      // .plaintext.bak（明文整库！）永久残留：恢复出厂后 77MB 存储不降 +
      // at-rest 名义失效（明文副本在盘）。密文头自检已在 ensureEncrypted 内
      // 完成（仍明文即抛错），此处安全删除；云备份为最终回滚兜底。
      await CipherMigrator.purgePlaintextBackup(file);
      return NativeDatabase.createBackgroundConnection(
        file,
        // passphrase 形态（DBK=64hex 随机串直接作口令；x'hex' 字面量在
        // sqlcipher/sqlite3mc 语义不一致，弃用——见 cipher_migrator 注释）
        setup: (raw) => raw.execute("PRAGMA key = '$dbk'"),
      );
    });
