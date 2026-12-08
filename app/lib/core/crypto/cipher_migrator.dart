import 'dart:io';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:sqlite3/sqlite3.dart';

/// 明文库 → 加密库迁移（2026-09-13 at-rest 批 v2）：
/// - **纯 SQL 通用方案**（不依赖 sqlcipher_export——sqlite3mc/sqlcipher 兼容面
///   不齐）：明文连接 ATTACH 加密新库（KEY passphrase），逐对象重建——
///   TABLE：截取原 DDL 的列定义段、以 enc."原名" 重建（约束/主键/默认值保真）
///   + INSERT SELECT 搬数据；INDEX：重建到 enc（含 ON 表限定）。
/// - 密钥形态=passphrase（DBK 本身 64 hex 随机串，直接作口令；**不用 x'hex'**
///   ——sqlcipher 与 sqlite3mc 对该字面量语义不一致的实锚风险）。
/// - 顶替：原库+wal/shm 保留 .plaintext.bak*（人工可回滚一个启动周期）；
///   任一步失败保持原库不动（上层带 key 打开失败=显式暴露，绝不静默丢数据）。
///   稳定态（密文库带 key 可读）下次启动清理留底（审查 CR-A4-015：明文整库
///   不得永久留底）。
/// - **明文判定以文件头为准**（审查 CR-A4-001 真机复验）：sqlite3mc 对明文头
///   忽略 key，旧「带 key 能读=已加密」探测假阳性 → 存量明文库永不迁移（真机实锚）。
/// - **顶替窗口崩溃恢复（审查 CR-A1a-006）**：改名序列（主库→bak、wal/shm→bak、
///   .enc→主库）非原子——窗口内崩溃后下次启动主库路径不存在，旧实现按全新
///   安装静默建空加密库（用户见「数据全没」）。入口先 `recoverInterruptedSwap`
///   恢复，绝不静默丢数据。
class CipherMigrator {
  static final _id = r'(?:"[^"]+"|\[[^\]]+\]|`[^`]+`|\w+)';

  /// 顶替中断恢复（纯文件操作，可测）：
  /// - 主库在=正常（含迁移完成留底 .plaintext.bak 的场景）→ 零操作；
  /// - 主库缺 + `.enc` 在 → 崩溃于顶替窗口：`.enc` 为构建完成产物（构建期间
  ///   主库仍在，只有顶替开始后主库才消失），先挪开可能残留的明文 wal/shm
  ///   （重命名前崩溃——防明文 wal 污染加密库），再把 `.enc` 顶回主库；
  /// - 主库缺 + 无 `.enc` + `.plaintext.bak` 在 → 回滚明文库（下次启动重迁），
  ///   绝不建空库。
  static Future<void> recoverInterruptedSwap(File dbFile) async {
    if (await dbFile.exists()) return;
    final enc = File('${dbFile.path}.enc');
    final bak = File('${dbFile.path}.plaintext.bak');
    if (await enc.exists()) {
      for (final suffix in ['-wal', '-shm']) {
        final f = File('${dbFile.path}$suffix');
        if (await f.exists()) {
          await f.rename('${dbFile.path}.plaintext.bak$suffix');
        }
      }
      await enc.rename(dbFile.path);
      return;
    }
    if (await bak.exists()) {
      await bak.rename(dbFile.path);
    }
  }

  /// 标准 SQLite 明文文件头（16 字节）。
  static const _plaintextMagic = 'SQLite format 3\u0000';

  /// 文件头是否明文 SQLite（16 字节签名）——审查 CR-A4-001 真机复验实锚：
  /// SQLite3MultipleCiphers 对**明文头**会忽略 `PRAGMA key` 正常读取，旧探测
  /// 「带 key 能读=已加密」因此假阳性，存量明文库永不迁移（Redmi K30 Pro
  /// 2026-10-05 实测：库文件明文头 + 带 key 打开正常）。加密库首 16 字节为
  /// 随机盐（无 plaintext-header 配置）。
  @visibleForTesting
  static Future<bool> hasPlaintextHeader(File dbFile) async {
    final raf = await dbFile.open();
    try {
      final head = await raf.read(16);
      return head.length == 16 &&
          String.fromCharCodes(head) == _plaintextMagic;
    } finally {
      await raf.close();
    }
  }

  /// 清理迁移留底的明文整库（`.plaintext.bak*`）——审查 CR-A4-015（设备联调
  /// 新发现）：密文库带 key 可读即稳定态，明文回滚件已无必要，永久保留等于
  /// at-rest 失效。生产接线（2026-10-28）：启动迁移后立即清理 + 恢复出厂/
  /// 远程擦除随擦除清理（此前从未接线=77MB 存储不降+明文残留实锚）。
  static Future<void> purgePlaintextBackup(File dbFile) async {
    for (final suffix in ['', '-wal', '-shm']) {
      final f = File('${dbFile.path}.plaintext.bak$suffix');
      if (await f.exists()) {
        try {
          await f.delete();
        } catch (_) {/* best-effort：残留不阻断启动 */}
      }
    }
  }

  static Future<void> ensureEncrypted(File dbFile, String dbk,
      {bool requireCipher = true}) async {
    // 审查 CR-A1a-006：先处理上次顶替中断的孤儿文件（崩溃恢复）
    await recoverInterruptedSwap(dbFile);
    if (!await dbFile.exists()) return; // 全新安装：drift 带 key 建库即为加密态

    // ① 文件头判定（真机实锚修复）：标准明文头 = 明文库 → 必须迁移，不再依赖
    // key 探测（sqlite3mc 对明文头忽略 key，旧探测假阳性导致永不迁移）。
    if (!await hasPlaintextHeader(dbFile)) {
      // 非明文头：带 key 探测确认可读（正常路径，零成本）
      final probe = sqlite3.open(dbFile.path);
      var readable = false;
      try {
        probe.execute("PRAGMA key = '$dbk'");
        probe.select('SELECT count(*) AS c FROM sqlite_master');
        readable = true;
      } catch (_) {
        // 加密头但 key 不匹配/损坏：继续走 ②（明文可读性兜底将显式抛错）
      } finally {
        probe.close();
      }
      if (readable) {
        // 稳定态：清理迁移留底的明文整库（审查 CR-A4-015）
        await purgePlaintextBackup(dbFile);
        return; // 已加密且 key 匹配
      }
    }

    // ② 明文迁移（纯 SQL：DDL 保真重建 + INSERT SELECT + 索引重建）
    //
    // 审查 CR-A4-001 真机复验重构（2026-10-05）：**反向 ATTACH**——enc 作主库
    // 带 key（`PRAGMA key` 标准姿势，加密库/明文库行为一致），明文旧库挂为
    // src 普通 ATTACH。旧实现「明文主库 ATTACH enc KEY」依赖驱动对 ATTACH
    // 尾缀 KEY 的处理（Dart sqlite3/Apple 运行时行为不一，真机上被明文库静默
    // 忽略）且 PRAGMA 不支持 schema 限定（user_version 无法拷贝 → 迁移后
    // drift 误判全新库走 createAll 崩溃）。反向 ATTACH 一并解决三件事。
    final encPath = '${dbFile.path}.enc';
    final encFile = File(encPath);
    if (await encFile.exists()) await encFile.delete();

    // 源库元数据（独立只读连接，先读后用；PRAGMA 无 schema 限定）
    final srcMeta = sqlite3.open(dbFile.path);
    final int srcUserVersion;
    final int srcAppId;
    try {
      srcMeta.select('SELECT count(*) AS c FROM sqlite_master'); // 明文可读性兜底
      srcUserVersion =
          srcMeta.select('PRAGMA user_version').first['user_version'] as int;
      srcAppId =
          srcMeta.select('PRAGMA application_id').first['application_id'] as int;
    } finally {
      srcMeta.close();
    }

    final enc = sqlite3.open(encPath);
    try {
      enc.execute("PRAGMA key = '$dbk'"); // 加密主库：首语句前设 key
      // 明文源库必须显式 KEY ''（无钥挂载）——keyed 连接默认把 key 继承给
      // 被挂载库，明文源会被当密文解密 → file is not a database（真机实锚）。
      enc.execute("ATTACH DATABASE '${dbFile.path}' AS src KEY ''");
      final tables = enc.select(
          "SELECT name, sql FROM src.sqlite_master "
          "WHERE type = 'table' AND sql IS NOT NULL AND name NOT LIKE 'sqlite_%'");
      for (final t in tables) {
        final name = t['name'] as String;
        final sql = t['sql'] as String;
        final rest = _ddlTail(sql, RegExp(
            'CREATE\\s+TABLE\\s+(?:IF\\s+NOT\\s+EXISTS\\s+)?$_id\\s*',
            caseSensitive: false));
        enc.execute('CREATE TABLE "$name" $rest');
        enc.execute('INSERT INTO "$name" SELECT * FROM src."$name"');
      }
      final indexes = enc.select(
          "SELECT name, sql FROM src.sqlite_master "
          "WHERE type = 'index' AND sql IS NOT NULL");
      for (final ix in indexes) {
        final name = ix['name'] as String;
        final sql = ix['sql'] as String;
        // CREATE [UNIQUE] INDEX <名> ON <表>(...) → 目标（enc）侧同名索引
        final m = RegExp(
                'CREATE\\s+((?:UNIQUE\\s+)?)INDEX\\s+(?:IF\\s+NOT\\s+EXISTS\\s+)?'
                '$_id\\s+ON\\s+($_id)(.*)',
                caseSensitive: false, dotAll: true)
            .firstMatch(sql);
        if (m == null) continue; // 非常规索引（表达式等）——主键索引由表 DDL 重建
        final unique = m.group(1) ?? '';
        final table = _unquote(m.group(2)!);
        final tail = m.group(3)!;
        enc.execute(buildIndexDdl(unique, name, table, tail));
      }
      // 元数据保真（审查 CR-A4-001 真机实锚：user_version 不丢，drift 不再误判）
      if (srcUserVersion != 0) {
        enc.execute('PRAGMA user_version = $srcUserVersion');
      }
      if (srcAppId != 0) {
        enc.execute('PRAGMA application_id = $srcAppId');
      }
      enc.execute('DETACH DATABASE src');
    } finally {
      enc.close();
    }

    // ②c 密文自检（防「明文 sqlite 静默忽略 key」复发）：enc 文件头必须是
    // 非明文（随机盐）；若仍是 SQLite 明文体 → native 库无 cipher 能力 →
    // 删除半成品并显式报错（绝不把明文库当加密库上线）。
    // [requireCipher]=false 仅供 VM 测试（测试环境无 cipher，走同一条迁移
    // SQL 链验证 DDL/user_version 拷贝；生产恒 true）。
    if (requireCipher && await hasPlaintextHeader(encFile)) {
      await encFile.delete();
      throw StateError(
          'SQLite 加密库不可用：迁移产物仍为明文，native sqlite 缺少 cipher '
          '支持（检查 jniLibs sqlite3mc，勿用 sqlite.org 明文 aar 覆盖）');
    }

    // ③ 顶替：主库 + wal/shm 一并保留 .plaintext.bak*（防残留 wal 污染新库）
    await dbFile.rename('${dbFile.path}.plaintext.bak');
    for (final suffix in ['-wal', '-shm']) {
      final f = File('$dbFile$suffix');
      if (await f.exists()) {
        await f.rename('${dbFile.path}.plaintext.bak$suffix');
      }
    }
    await encFile.rename(dbFile.path);
  }



  /// 索引重建 DDL（反向 ATTACH 后目标=主库，无需 schema 限定）。
  /// 历史：schema 限定写法在 SQLite 语法上非法（Redmi 迁移首跑实锚回归）。
  @visibleForTesting
  static String buildIndexDdl(
          String uniqueSql, String name, String table, String tail) =>
      'CREATE $uniqueSql INDEX "$name" ON "$table"$tail';

  /// 截取 DDL 中对象名之后的尾段（列定义/索引体——保真沿用，含全部约束）
  static String _ddlTail(String sql, RegExp head) {
    final m = head.firstMatch(sql);
    if (m == null) {
      throw StateError('无法解析 DDL 头: ${sql.substring(0, sql.length > 60 ? 60 : sql.length)}');
    }
    return sql.substring(m.end);
  }

  static String _unquote(String ident) =>
      ident.startsWith('"') || ident.startsWith('[') || ident.startsWith('`')
          ? ident.substring(1, ident.length - 1)
          : ident;
}
