/// Web 端数据库密钥（DBK，批次4 web at-rest 加固，2026-10-22）。
///
/// 设计（项目决策：web 端对齐 app 端防窃取能力；直接重建不做迁移）：
/// - **DBK = HMAC-SHA256(DEK, 域前缀)**——确定性派生自 DEK，不落盘、无 salt：
///   改口令不动 DEK（信封重裹）→ 无需 rekey；恢复码/服务器 adopt 恢复 DEK
///   → 忘口令场景 DBK 依然可得（口令直派生方案在此死结，故弃）。
/// - wasm：sqlite3mc.wasm（同 jniLibs 同源同版本 3.5.1，fetch-web-sqlite.sh）。
/// - 冷启动：库标志在（'abscondix.dbk.on'）→ 连接 gate 等待解锁（输口令/恢复码
///   → DEK → DBK → PRAGMA key）；无标志=明文库（S3MC 兼容）立即放行。
/// - enable（首设口令）：DEK 生成 → PRAGMA rekey 一次 + 写标志。
/// - wipe：清标志+mirror（出厂=明文库态）。
/// - 升级切换：既有 e2ee 用户的明文库**不做转换**（拍板②：直接重建）。
///
/// **⚠️ 当前整体停用（kWebAtRestEnabled=false，2026-10-22 nightly 实锚回退）**：
/// S3MC 加密要求以 `multipleciphers-<vfs>` 前缀 VFS 打开库（官方 FAQ「enable
/// encryption for a non-default SQLite VFS」）；drift worker 的 open 无 VFS 注入
/// 点（shared.dart 硬编码 path，workerMainForOpen 仅支持 setup 回调）——
/// PRAGMA key/rekey 被拒（"Encryption is not supported by the VFS"）。
/// 解锁路径=自定义 drift worker 编译链（dart compile js + open 指定 VFS 名），
/// 立项前保持明文库+行级 E2EE（=批次4前 nightly 绿基线）。基建全保留。
library;

import 'web_dbk_stub.dart' if (dart.library.html) 'web_dbk_web.dart' as impl;

/// **web at-rest 开关（2026-10-23 PoC CI 复验通过后正式启用）**：
/// S3MC 主线程直连（multipleciphers- VFS，见 platform_db_web.dart）。
/// 历史停用原因（drift worker 无 VFS 注入点）已由 PoC 方案绕开。
const bool kWebAtRestEnabled = true;

/// 启动快照判定（main 一次性调用）：true=密文库待解锁（启动链跳过 db 依赖段）。
Future<bool> webDbkStartupPending() =>
    kWebAtRestEnabled ? impl.webDbkStartupPending() : Future.value(false);

/// gate：drift 连接打开前等待 DBK（null=明文模式立即返回）。
Future<List<int>?> webDbkAwait() =>
    kWebAtRestEnabled ? impl.webDbkAwait() : Future.value(null);

/// gate 完成后的 DBK hex（beforeOpen 组 PRAGMA key 用；null=明文）。
Future<String?> webDbkHexAfterGate() =>
    kWebAtRestEnabled ? impl.webDbkHexAfterGate() : Future.value(null);

/// 解锁链钩子（resumeWithPassphrase / adoptFromServer / adoptWithRecoveryCode
/// 成功后调用）——以内存中 DEK 派生 DBK 并放行 gate（若 pending）。
Future<void> webDbkOnUnlocked(List<int> dek) =>
    kWebAtRestEnabled ? impl.webDbkOnUnlocked(dek) : Future.value();

/// enable 钩子（enable 首设口令成功后；明文库 → rekey 为密文库 + 写标志）。
/// [db]：AppDb（customStatement 执行 rekey；鸭子类型避免循环导入）。
Future<void> webDbkOnEnable(dynamic db, List<int> dek) =>
    kWebAtRestEnabled ? impl.webDbkOnEnable(db, dek) : Future.value();

/// wipe 钩子（恢复出厂/换号/注销清库链）：清标志+mirror（回明文库态）。
/// **不受开关 gate**（清残留幂等无害——停用期写入的标志也一并清）。
Future<void> webDbkOnWipe() => impl.webDbkOnWipe();

/// gate 完成回调（main 注册延迟任务：播种/at-rest/secure-default）。
void webDbkOnGateOpen(void Function() cb) => impl.webDbkOnGateOpen(cb);

/// 锁门期影子配置读（'e2ee_on'/'ui_locale'/'ui_theme'；非 web 恒 null）。
String? webMirrorRead(String key) => impl.webMirrorRead(key);

/// 影子配置写（值变更时与 meta 同步写；value=null 删除）。
void webMirrorWrite(String key, String? value) => impl.webMirrorWrite(key, value);
