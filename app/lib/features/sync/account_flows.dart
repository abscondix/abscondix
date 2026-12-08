/// 账号流程核心（P3a 拆分，2026-09-27）：注册/更换/注销的**流程逻辑**从
/// account_actions.dart（弹层 UI）分离——死胎事故（switchPreflight/
/// ensureLocalPresets 只加函数零接线、三犯复发）的温床正是"流程藏在 UI
/// 文件里"，流程级测试够不到。本文件=纯流程（ProviderContainer 注入即可
/// 测试）；弹层/toast 等 UI 留在 account_actions.dart，经 re-export 兼容。
library;

import 'dart:async' show TimeoutException;
import 'dart:convert';

import 'package:crypto/crypto.dart' show sha256;

import 'package:flutter/foundation.dart'    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../core/diag_log.dart' show diagLog;
import '../../core/config.dart' show accountHttpTimeout;
import '../../core/crypto/biometric_unlock.dart';
import '../../core/errors.dart' show AppException, DomainException;
import '../../core/crypto/master_key.dart';
import '../../core/crypto/web_dbk.dart' show webDbkOnWipe;
import '../../core/seed_locale.dart' show seedLang;
import '../../core/business_data.dart' show kBusinessDataDir;
import '../../core/redaction/model_gate.dart';
import '../../data/app_db.dart';
import '../../data/plaintext_purge.dart' show purgePlaintextBackupForApp;
import '../../data/seed.dart';
import '../../l10n/app_localizations.dart';
import '../groups/providers.dart' show groupServiceProvider;
import '../items/providers.dart';
import '../ledger/providers.dart';
import 'meta_keys.dart';
import 'e2ee_service.dart' show E2eeEnableResult;
import 'sync_providers.dart';
import 'profile_service.dart' as ps show myUserProfileProvider;
import 'auto_lock_providers.dart'
    show biometricUnlockOnProvider, wipeTickProvider;

/// 本设备会话已被远程吊销（server 403 SESSION_REVOKED）——调用方必须执行
/// 本地擦除（2026-10-28 实锚：iPhone 锁定态同步短路→收不到吊销，用户打开
/// 设备页能看到该错误却不擦除=数据仍在）。
class SessionRevokedException implements Exception {
  SessionRevokedException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// 网络不可达（2026-12-05 扫码登录实锚）：iOS 首装/重装后系统网络权限
/// （国行「无线数据」/「本地网络」）未授予时，首个网络请求即 ClientException
/// ——且权限弹窗在相机扫码等场景不展示、请求被直接拒绝（系统行为，App
/// 无法控制弹窗时机）。文案必须带自查指引（走 errorMessageOf→
/// errNetUnreachable，13 语言）。
class NetworkUnreachableException extends DomainException {
  NetworkUnreachableException()
      : super('网络错误（服务器不可达）', code: 'net_unreachable');
}

// ---------- HTTP 小件 ----------

/// 账号流程 HTTP 统一小件（审查 CR-A2-010 + dup 闸执法 2026-10-14）：
/// 带超时 + **先判状态码后 decode**——反代 502 HTML 不再抛裸 FormatException，
/// 服务器挂起不再无限转圈。GET/POST 共用一份错误处理（body 可含
/// null 值=显式清除字段）。
Future<Map<String, dynamic>> _send(String method, String base, String path,
    String token, Map<String, dynamic>? body,
    {http.Client? client, Duration? timeout}) async {
  final owned = client == null;
  final c = client ?? http.Client();
  try {
    final req = http.Request(method, Uri.parse('$base$path'))
      ..headers['x-sync-token'] = token
      ..headers['content-type'] = 'application/json';
    // GET/HEAD 不得带 body（2026-10-27 实锚：浏览器 fetch 对 GET+body 抛
    // TypeError→Web 端「网络错误」；原生 HTTP 容忍故 App 端无症状）
    if (method != 'GET' && method != 'HEAD') {
      req.body = jsonEncode(body ?? {});
    }
    final r = await c.send(req).then(http.Response.fromStream).timeout(
        timeout ?? accountHttpTimeout());
    if (r.statusCode < 200 || r.statusCode >= 300) {
      var detail = 'HTTP ${r.statusCode}';
      String? code;
      try {
        final e = (jsonDecode(r.body) as Map)['error'];
        if (e is Map) {
          detail = '${e['message'] ?? e['code'] ?? detail}';
          code = e['code'] as String?;
        }
      } catch (_) {/* 非 JSON（反代 HTML 等）：保留状态码 */}
      if (code == 'SESSION_REVOKED') {
        throw SessionRevokedException(detail); // 专用类：调用方擦除
      }
      throw Exception(detail);
    }
    try {
      return jsonDecode(r.body) as Map<String, dynamic>;
    } catch (_) {
      throw Exception('服务器响应格式异常（HTTP ${r.statusCode}）');
    }
  } on TimeoutException {
    throw Exception('网络超时（服务器不可达或响应过慢）');
  } on http.ClientException {
    // 2026-12-05：类型化（原裸 Exception 中文直显无指引）——iOS 网络权限
    // 未授予的典型表现，errorMessageOf 映射带系统设置自查指引
    throw NetworkUnreachableException();
  } finally {
    if (owned) c.close();
  }
}

Future<Map<String, dynamic>> _post(
        String base, String path, String token, Map<String, dynamic> body,
        {http.Client? client, Duration? timeout}) =>
    _send('POST', base, path, token, body, client: client, timeout: timeout);

Future<Map<String, dynamic>> _get(String base, String path, String token,
        {http.Client? client, Duration? timeout}) =>
    _send('GET', base, path, token, null, client: client, timeout: timeout);


/// 开放注册轨（邮箱验证码）：verify → {user_id, token}；失败抛带 server 消息异常
/// （窗口关闭/名额满/验证码错等结构化反馈即此路径）；资料参数同上
Future<Map<String, dynamic>> registerViaEmail(
        String url, String email, String code,
        {String? displayName, String? avatarId,
        String? consentVersion, String? consentAt,
        http.Client? client, Duration? timeout}) =>
    _post(url, '/register/email/verify', '', {
      'email': email,
      'code': code,
      'display_name': ?displayName?.trim(),
      'avatar_id': ?avatarId,
      // 2026-11-22 合规批：同意记录随注册请求上传（服务端 consent_records 表存储）
      'consent': ?(consentVersion != null && consentAt != null
          ? {'version': consentVersion, 'at': consentAt}
          : null),
    }, client: client, timeout: timeout);

/// 同意记录上报（2026-11-22 合规批）：已登录用户上报同意事件到服务端
/// consent_records 表（健康域等后补同意走此端点；fire-and-forget 不阻断）。
Future<void> reportConsent(String url, String token,
    {required String kind, required String version, required String at}) async {
  try {
    await _post(url, '/account/consent', token, {
      'kind': kind,
      'version': version,
      'at': at,
    });
  } catch (_) {
    // best-effort：上报失败不阻断本地流程（下次注册/登录时可补）
  }
}

/// 找回令牌（账号体系批 2026-10-16，未登录）：①向绑定邮箱发 OTP
/// （防枚举：无论有无账号均 ok）②OTP 验证 → 响应直返新 token（旧 token
/// 硬失效——E2EE 下仅授存储权，口令仍只在用户记忆）。
Future<Map<String, dynamic>> recoverTokenRequest(String url, String email,
        {http.Client? client, Duration? timeout}) =>
    _post(url, '/account/recover/request', '', {
      'email': email,
      // 设备时区偏移（分钟，如北京时间=+480）——server 邮件按此时区
      // 显示配对码有效期（2026-10-30）
      'tz_offset_minutes': DateTime.now().timeZoneOffset.inMinutes,
    }, client: client, timeout: timeout);



/// 开放注册轨：请求邮箱验证码
Future<Map<String, dynamic>> requestEmailCode(String url, String email,
        {http.Client? client, Duration? timeout}) =>
    _post(url, '/register/email/request', '', {'email': email},
        client: client, timeout: timeout);

/// 配对登录（2026-10-21）：已登录设备生成 8 位一次性码（10 分钟）。
Future<Map<String, dynamic>> requestPairCode(String url, String token,
        {http.Client? client, Duration? timeout}) =>
    _post(url, '/account/pair/start', token, {}, client: client, timeout: timeout);

/// 配对登录：新设备/Web 用一次性码换取独立 session token。
/// [label] 设备名上报（平台标签——2026-10-28 实锚：不上报则服务端默认
/// 'web-pair'，两台设备在列表中无法区分）。
Future<Map<String, dynamic>> claimPairCode(String url, String code,
        {String? label, http.Client? client, Duration? timeout}) =>
    _post(url, '/account/pair/claim', '',
        {'code': code, 'label': ?label}, client: client, timeout: timeout);

// ---------- 用户资料（件⑥→账号体系批 2026-10-16 收束） ----------
// MyProfile record 已撤：whoami 只回 user_id（fetchMyUserId）；昵称头像
// 走本地密文 profile（profile_service.UserProfile）。

/// 云端用量（/e2ee/usage 本人聚合：行/blob/备份 count+bytes + 单一存储
/// 容量配额（2026-11-22 合并批——server 1.11.0 起密文/照片/备份合并计量）；
/// 旧 server 无端点=null——UI 容错隐藏云端段）
typedef MyUsage = ({
  int rows,
  int rowsBytes,
  int blobs,
  int blobsBytes,
  int backupFiles,
  int backupBytes,
  int quotaStorageBytes,
});

/// 拉取本人云端用量（旧 server 无端点=null）
Future<MyUsage?> fetchMyUsage(String url, String token,
    {http.Client? client, Duration? timeout}) async {
  try {
    final j =
        await _get(url, '/e2ee/usage', token, client: client, timeout: timeout);
    int i(String k, Map b) => ((b[k] ?? 0) as num).toInt();
    final rows = (j['rows'] ?? {}) as Map;
    final blobs = (j['blobs'] ?? {}) as Map;
    final backup = (j['backup'] ?? {}) as Map;
    final quota = (j['quota'] ?? {}) as Map;
    return (
      rows: i('count', rows),
      rowsBytes: i('bytes', rows),
      blobs: i('count', blobs),
      blobsBytes: i('bytes', blobs),
      backupFiles: i('files', backup),
      backupBytes: i('bytes', backup),
      quotaStorageBytes: i('storage_bytes', quota),
    );
  } catch (_) {
    return null;
  }
}

/// whoami：拉当前用户 id（账号体系批：只回 user_id——昵称头像入密文域）
Future<String?> fetchMyUserId(String url, String token,
    {http.Client? client, Duration? timeout}) async {
  try {
    final j = await _get(url, '/whoami', token, client: client, timeout: timeout);
    final id = '${j['user_id'] ?? ''}';
    return id.isEmpty ? null : id;
  } catch (_) {
    return null;
  }
}

// 改资料/头像上传链路（件⑥）——账号体系批（2026-10-16）已撤：
// server 410；昵称头像走本地密文 profile（profile_service.dart）

// ---------- 本机数据守卫 ----------

/// **白名单**：只有这些表有行才算"有用户数据"（e2e 实锚——预置种子与
/// user_prefs 等本地偏好混进 records 单表，黑名单思路防不住）
const _userTables = {
  'transactions', 'items', 'item_events', 'schedules',
  'vault_entries', 'health_visits', 'health_metrics',
  'health_medications', 'health_exams', 'export_logs',
};

Future<bool> _localHasData(AppDb db) async {
  if (await db.getMeta(kMetaE2eeEnabled) == '1') return true;
  // 审查 A1b 收口：密文行同样算「有数据」——无密钥时 scan 不可见，旧实现
  // 会漏判（清库半途失败残留密文行 + 标志已清 → 注册跳过清空确认）
  if (await db.rs.hasCipherPayloadRows()) return true;
  for (final t in _userTables) {
    if ((await db.rs.scan(t)).isNotEmpty) return true;
  }
  return false;
}

/// 本机是否已有用户数据（注册换号守卫用；P3a 提为公开——弹层确认与
/// 测试共用同一判定）
Future<bool> localHasData(AppDb db) => _localHasData(db);

// ---------- E2EE 态 / 清数据 ----------

/// 旧密文行残留的 fail-closed 错误（审查 A1b 收口，三处守卫共用）：
/// 本机有依赖旧 DEK 的密文行时，任何丢钥/换钥动作都必须先中止。
Exception _orphanCipherRowsError() => Exception('本机遗留旧密钥加密的数据（清空未完成）：'
    '为避免数据永久无法恢复，已中止当前操作。请重试；或确认放弃后在「清空本机数据」中彻底清除');

/// 跨账号 E2EE 态重置（2026-09-24 多设备同步事故根修）：
/// 注册流守卫旧版只清数据行（_wipeData），旧账号的 `e2ee_enabled` 标志 +
/// 信封/DEK 完整残留 → 新账号沿用旧 DEK 推密文，对端永久不可读
/// （「跳过 N 行旧密文」红色警告、双向互看不见）。**注册（换号语义）与
/// 更换账号都必须在 enable/adopt 之前调用本函数**——forget 与标志清除
/// 必须同批（只清标志不清密钥=半残态；只 forget 不清标志=旧标志继续驱动
/// 密文推送）。幂等：空态调用零副作用。
Future<void> resetE2eeState(AppDb db, MasterKeyService masterKey) async {
  // 总闸（审查 A1b 收口）：丢密钥前确认本机没有仍依赖 DEK 的密文行。正常
  // 调用链（wipeDataForSwitch/注册/更换）都先清了行；若清库半途失败留下
  // 密文行，forget 会令其永久不可解——fail-closed 中止而非静默丢数据。
  if (await db.rs.hasCipherPayloadRows()) {
    throw _orphanCipherRowsError();
  }
  await db.setMeta(kMetaE2eeEnabled, null);
  await db.setMeta(kMetaE2eeBadCipher, null);
  // Web at-rest（批次4）：清 DBK 标志+影子配置——否则新账号冷启动 gate 按
  // 旧标志等解锁（新库实为明文）→ 查询全挂=白屏死锁。e2ee mirror 同批清。
  await webDbkOnWipe();
  // 2026-10-21 实锚：恢复出厂/换号必须同时清生物识别凭据——否则旧 DEK
  // 留在平台 secure storage，新账号启动时指纹自动解锁会把旧钥装回来，
  // 触发 key_id 不一致；旧开关也会显示为开启。
  await db.setMeta('biometric_unlock', null);
  await db.setMeta('allow_screenshot', null); // 批次3：清库=回默认禁止截屏
  try {
    await BiometricUnlock.disable();
  } catch (_) {/* 平台 vault 不可用时仍清 meta，下次启动不会再自动解锁 */}
  // 审查 CR-A2-004：组墓碑队列随账号态一并清——旧账号墓碑（旧 GDEK/旧组）
  // 残留会在新账号同步首步被推送（NOT_MEMBER 被吞、队列永久每轮重试）。
  await db.setMeta(kMetaGroupTombstones, null);
  try {
    await masterKey.forget();
  } catch (e) {
    // 2026-12-08 iPhone 装机白屏实锚：forget 失败被完全吞掉=Keychain 残留
    // locked 密钥，后续 seedIfEmpty 撞「拒绝明文写入」红线断链 main（白屏）
    // ——至少留痕（main 启动段另有密钥态复核+种子跳过兜底）
    diagLog.w('e2ee', 'masterKey.forget 失败（Keychain 残留风险）: $e');
  }
  await db.rs.onLocked(); // 清 RowStore 解密缓存（防旧账号明文残留内存）
  ModelGate.reset(); // 审查 CR-B8-015：登出链释放 ONNX 会话/tokenizer
}

/// 清空本机数据（旧语义：仅数据，配置保留）——更换/注册切换前用
Future<void> _wipeData(ProviderContainer ref, AppDb db) async {
  for (final table in await db.rs.allTableNames()) {
    try {
      await db.rs.deleteAll(table);
    } catch (e) {
      diagLog.w('wipe', '清库 $table 失败（其余表继续）: $e');
    }
  }
  // N1 健忘事务：独立物理表（不在 records 路由，上面的路由枚举扫不到）——
  // 即焚域也是用户数据，清空流显式带上
  await db.forgetDao.wipeAll();
  try {
    final store = await ref.read(itemPhotoStoreProvider.future);
    await store.wipeAll();
  } catch (e) {
    diagLog.w('wipe', '照片库清空失败: $e');
  }
  await db.setMeta(kMetaLastPoint, null);
  await db.setMeta(kMetaE2eePoint, null);
  await db.setMeta(kMetaE2eePointV2, null);
  await db.setMeta(kMetaUserId, null); // U0：清除旧账号标识（调用方=注册/更换，皆换号场景）
  // 审查 CR-A2-004：组墓碑队列属旧账号残留——换号后不得向新账号重放
  await db.setMeta(kMetaGroupTombstones, null);
}

/// 尽力吊销当前设备会话（2026-10-28 实锚：恢复出厂只清本地 → 服务端
/// 留幽灵会话，重登后「我的设备」出现重复设备）。离线/旧 server 静默
/// 失败（本地清理不受影响）；一次请求（DELETE /account/sessions/self）。
Future<void> _revokeSelfBestEffort(ProviderContainer ref, AppDb db,
    {http.Client? client}) async {
  try {
    final base = await db.getMeta(kMetaBaseUrl) ?? '';
    final token = await ref.read(tokenStoreProvider).read() ?? '';
    if (base.isEmpty || token.isEmpty) return;
    await _send('DELETE', base, '/account/sessions/self', token, null,
        client: client, timeout: const Duration(seconds: 5));
  } catch (_) {/* 离线/主 token/旧 server：忽略 */}
}

/// 恢复出厂态（新「清空本机数据」/注销后）：数据 + 配置（服务器/token/口令）全清
/// + 重新播种预置分类 = 刚装 App 状态
Future<void> wipeToFresh(ProviderContainer ref, AppDb db,
    {http.Client? client}) async {
  // 先吊销服务端会话（此时 token 尚在；静默失败不阻塞本地清理）
  await _revokeSelfBestEffort(ref, db, client: client);
  await _wipeData(ref, db);
  // 明文迁移备份清理（2026-10-28 实锚：.plaintext.bak 永久残留——恢复出厂
  // /远程擦除后明文整库仍在盘=存储不降且 at-rest 失效）；条件导出，Web no-op
  await purgePlaintextBackupForApp();
  await db.setMeta(kMetaBaseUrl, null);
  await db.setMeta(kMetaE2eeEnabled, null);
  await db.setMeta(kMetaToken, null);
  await db.setMeta(kMetaUserId, null); // U0：账号标识随出厂态清除
  // 验收批 2026-10-18：加密态派生 meta 一并清（对齐 resetE2eeState 清单）
  // ——badCipher 计数残留=恢复出厂后仍显「部分加密数据无法解开+输入主
  // 口令解锁」实锚（计数是同步链写入的 meta，清数据行不清它=红卡复活）；
  // 组墓碑同批（CR-A2-004 同款语义）。
  await db.setMeta(kMetaE2eeBadCipher, null);
  await db.setMeta(kMetaE2eeBadCipherIgnored, null);
  await db.setMeta('biometric_unlock', null);
  try {
    await BiometricUnlock.disable();
  } catch (_) {/* best-effort：平台 vault 不可用不阻断出厂清库 */}
  await db.setMeta(kMetaGroupTombstones, null);
  await ref.read(tokenStoreProvider).save('');
  try {
    // forget 非 lock：出厂态须连旧账号 E2EE 信封一并抹除（lock 保留信封，
    // 会让新账号 enable 被 isConfigured 防呆拦截——e2e S5 实锚）
    await ref.read(masterKeyProvider).forget();
  } catch (e) {
    diagLog.w('wipe', '密钥 forget 失败: $e');
  }
  await db.rs.onLocked();
  ModelGate.reset(); // 审查 CR-B8-015：清库链释放端侧模型资源
  // 重新播种（刚装 App 首启会做的事；语言沿用本机选择——2026-12-06 修复：
  // 原裸 getMeta('ui_locale') 在「跟随系统」（meta 空）时得 null → 种子全
  // 英文（真机实锚：系统中文、UI 中文、账本/分类全英文）；统一走 seedLang
  // （手选优先→跟随系统兜底））
  final lang = await seedLang(db);
  try {
    await seedIfEmpty(db, lang: lang);
    await seedItemsIfEmpty(db, lang: lang);
    // 2026-12-08 红米实锚：重播种漏 checklists——注销/出厂后预置清单
    // （旅行/急救/考试/搬家/采购/居家）全丢永不回补（首启 _seedChecklists
    // 是唯一播种点）。uuid 级保守补种（改名/软删不动）。
    final clRaw =
        await rootBundle.loadString('$kBusinessDataDir/checklist_seeds.json');
    await db.checklistDao
        .ensurePresets(lang: lang, seeds: jsonDecode(clRaw) as Map<String, dynamic>);
  } catch (e) {
    diagLog.w('wipe', '重播种失败: $e');
  }
  // 真实缩文件（2026-09-23 四轮实锚：DELETE 不减 SQLite 文件尺寸，用户在
  // 系统应用管理看不到存储下降——VACUUM 落盘回收）
  try {
    await db.customStatement('VACUUM');
  } catch (_) {/* WAL/锁态下失败不阻断 */}
  // 擦除完成事件（壳层据此复位锁门——2026-10-28 实锚：吊销后锁门缓存残留）
  ref.read(wipeTickProvider.notifier).state++;
  // 2026-10-30 实锚：口令错误后 wipeToFresh→UI 仍显已登录按钮（昵称/设备/
  // 修改口令/退出登录）——provider 缓存未随 wipe 失效
  invalidateAccountScoped(ref);
}

/// 注册换号守卫清空（无预检——注册场景尚无新账号可验）：数据清空 + E2EE
/// 态同批重置（只清数据不清 E2EE 态=旧 DEK 残留，2026-09-24 事故根因）。
Future<void> wipeDataForSwitch(ProviderContainer ref, AppDb db) async {
  await _wipeData(ref, db);
  // 明文迁移备份清理（2026-10-28 实锚：.plaintext.bak 永久残留——恢复出厂
  // /远程擦除后明文整库仍在盘=存储不降且 at-rest 失效）；条件导出，Web no-op
  await purgePlaintextBackupForApp();
  await resetE2eeState(db, ref.read(masterKeyProvider));
}

// ---------- 预检 / 预置 ----------

/// 更换账号预检（bug1 实锚：误用 SYNC_TOKEN → 落到 admin 虚拟身份）：
/// whoami 必须是普通用户；admin 拒绝；不可达/401 拒绝。返回 null=通过。
Future<String?> switchPreflight(
  String url,
  String token,
  AppLocalizations l10n, {
  http.Client? client,
}) async {
  final owned = client == null;
  final c = client ?? http.Client();
  try {
    // 2026-12-06 深审修复：补超时（原裸 get 挂起=换号流无限转圈）
    final r = await c
        .get(
          Uri.parse('$url/whoami'),
          headers: {'x-sync-token': token},
        )
        .timeout(accountHttpTimeout());
    if (r.statusCode != 200) return l10n.accBadToken;
    final j = jsonDecode(r.body) as Map<String, dynamic>;
    if (j['user_id'] == 'admin') return l10n.accAdminTokenRejected;
    return null;
  } catch (_) {
    return l10n.accBadToken;
  } finally {
    if (owned) c.close();
  }
}

/// 更换账号前置链（2026-09-25 接线，71c33b9 原意补完）：预检通过才清本机——
/// admin/无效 token/服务器不可达一律**拒于清数据之前**（原顺序先 _wipeData
/// 再连服务器，误贴 token = 本机数据先被清空、切换还失败）。
/// 返回 null=已清空、可继续 adopt。
Future<String?> preflightAndWipe(ProviderContainer ref, AppDb db, String url,
    String token, AppLocalizations l10n,
    {http.Client? client}) async {
  final err = await switchPreflight(url, token, l10n, client: client);
  if (err != null) return err;
  await _wipeData(ref, db);
  // 明文迁移备份清理（2026-10-28 实锚：.plaintext.bak 永久残留——恢复出厂
  // /远程擦除后明文整库仍在盘=存储不降且 at-rest 失效）；条件导出，Web no-op
  await purgePlaintextBackupForApp();
  return null;
}

/// 空账号预置（bug2 实锚 + 2026-09-25 三犯根修）：**逐 uuid 补缺**
/// （ensurePresetRows）——「books 在而 item_categories 缺」的部分缺失态也补
/// （旧版 books 非空即整表跳过的守卫探不到部分缺失；71c33b9 只加了本函数
/// 未接进任何流程，注册流自行调 seedIfEmpty 又漏物品分类——三犯同源）。
/// 注册流（enable 后）与更换流（sync 后）都经此补种。
Future<void> ensureLocalPresets(AppDb db, {SeedCatalog? catalog}) async {
  // seedLang（2026-12-06 修复）：注册链种子语言——跟随系统时 meta 为空，
  // 原裸 getMeta 得 null=英文种子（真机实锚）；与 wipeToFresh/main 同源。
  // 2026-12-07 统一件：注册链=解锁态，ensurePresetData（播种+清退+版本
  // 一体——含成员四分法）
  await ensurePresetData(db);
}

// ---------- 账号域缓存 ----------

/// 账号域 provider 全量失效（token/配置/组/密钥/物品 kinds/whoami……
/// 凡读 meta/tokenStore 的 FutureProvider/Provider 都在此列）
void invalidateAccountScoped(ProviderContainer ref) {
  // syncConfigProvider 是根：失效它连带所有 watch 它的下游
  // 但 Provider（非 autoDispose）不会自动重建——逐个失效
  ref.invalidate(syncConfigProvider);
  // 组服务不依赖 syncConfig（直接读 db meta/tokenStore）——不失效则
  // groupsProvider 缓存跨账号泄漏（B 的组列表出现在 C 上，e2e S5.2 实锚）；
  // 失效 groupServiceProvider 连带 groupsProvider/groupMembers/domainGroup 全下游
  ref.invalidate(groupServiceProvider);
  // E2EE 状态行/兜底入口/锁定钮可用性（六轮实锚：登录后仍显示「加密：未启用」
  // 假状态——读 meta 的 FutureProvider 缓存不随登录刷新）
  ref.invalidate(e2eeOnProvider);
  ref.invalidate(lockAvailableProvider);
  // 验收批 2026-10-18：badCipher 计数双 provider 一并失效——恢复出厂后
  // 计数 meta 已清但 provider 缓存旧值=红卡假性复活实锚
  ref.invalidate(e2eeBadCipherProvider);
  ref.invalidate(e2eeBadCipherIgnoredProvider);
  ref.invalidate(recoveryEnvelopeStatusProvider);
  // 恢复出厂/换号后指纹开关必须回到默认关（meta 已清）
  ref.invalidate(biometricUnlockOnProvider);
  // 登录/换号后账号页用户名刷新（2026-10-30 实锚：profile 缓存旧值
  // → 账号页只显 user_id 不显昵称，需返回重进才刷）
  ref.invalidate(ps.myUserProfileProvider);
}

// ---------- 三大账号流程核心（P3a：弹层只管收输入/放结果，流程在此） ----------

/// 注册账号核心（enable 前置：换号守卫清空 + E2EE 态重置由调用方完成）：
/// 配置落库 → 防残重置 → 设主口令启用 E2EE → 补预置 → 首次同步。
/// 抛异常=半残态（调用方负责持久指引弹层）。
Future<E2eeEnableResult> registerAccountCore(ProviderContainer container,
    {required String url,
    required String userId,
    required String token,
    required String pass,
    String lang = 'en'}) async {
  final db = container.read(dbProvider);
  // fail-fast（审查 A1b 收口）：残留旧密文行时拒于配置改动之前；
  // resetE2eeState 内另有总闸兜底（wipeDataForSwitch 等调用链）
  if (await db.rs.hasCipherPayloadRows()) {
    throw _orphanCipherRowsError();
  }
  await db.setMeta(kMetaBaseUrl, url);
  await db.setMeta(kMetaUserId, userId); // U0：owner 真实化取值源
  await container.read(tokenStoreProvider).save(token);
  // 设备会话化（失败静默回退主 token——注册不因它失败）
  await adoptDeviceSession(container);
  invalidateAccountScoped(container);
  // 防御性重置（幂等）：无旧数据的设备也可能残留孤立信封（如中途失败的
  // 旧注册）——enable 的 isConfigured 防呆会因此拒绝，落入半残态循环
  await resetE2eeState(db, container.read(masterKeyProvider));
  // 设主口令并启用 E2EE（一步到底）
  final e = await container.read(e2eeServiceProvider).enable(pass, lang: lang);
  if (!e.ok) throw AppException(e.error ?? 'e2ee_failed'); // 2026-12-06：error 语义=码
  // 成功后必须再失效一次账号域缓存（2026-09-24 实锚：上面的失效发生在
  // enable 之前，e2eeOnProvider 缓存了启用前的 false——状态卡假显「未启用」、
  // 迁移二维码门假性拦截；与六轮登录流同根，注册流漏了成功后刷新）
  invalidateAccountScoped(container);
  // 补齐预置（逐 uuid 判缺：被确认清空的本机/全新装都补全三套；老库
  // 已有种子则零写入。只调 seedIfEmpty 会漏物品分类——2026-09-25 三犯实锚）
  try {
    await ensureLocalPresets(db);
  } catch (e) {
    diagLog.w('wipe', '预置补齐失败: $e');
  }
  await container.read(syncNotifierProvider.notifier).sync();
  return e;
}

/// 更换账号核心（前置：preflightAndWipe 已通过）：E2EE 态重置 → 配置落库 →
/// 从服务器信封恢复密钥 → 同步拉回 → 残缺预置自愈。抛异常=失败（调用方 toast）。
Future<void> switchAccountCore(ProviderContainer container,
    {required String url, required String token, required String pass}) async {
  final db = container.read(dbProvider);
  await _switchAccountPrepare(container, url, token);
  // 从服务器信封恢复密钥（口令解信封，DEK 连续）
  final e = await container.read(e2eeServiceProvider).adoptFromServer(pass);
  if (!e.ok) throw AppException(e.error ?? 'e2ee_failed'); // 2026-12-06：error 语义=码
  await _switchAccountAfterAdopt(container, db);
}

/// 换号恢复码版（2026-10-22 自救批）：**忘主口令+旧设备全丢**的新设备
/// 唯一路径（更换账号弹窗「用恢复码恢复」入口）——表单收集 12 词+新口令后
/// 走本核心（配置落地后直接调 adoptWithRecoveryCode，绕过口令信封）。
Future<void> switchAccountCoreRecovery(ProviderContainer container,
    {required String url,
    required String token,
    required String mnemonic,
    required String newPassphrase}) async {
  final db = container.read(dbProvider);
  await _switchAccountPrepare(container, url, token);
  final e = await container.read(e2eeServiceProvider).adoptWithRecoveryCode(
      mnemonic: mnemonic, newPassphrase: newPassphrase);
  if (!e.ok) throw AppException(e.error ?? 'e2ee_failed'); // 2026-12-06：error 语义=码
  await _switchAccountAfterAdopt(container, db);
}

/// 换号公共前置（cipher 行兜底检查+E2EE 态重置+配置落库+缓存失效）。
Future<void> _switchAccountPrepare(
    ProviderContainer container, String url, String token) async {
  final db = container.read(dbProvider);
  // fail-fast（审查 A1b 收口）：残留旧密文行时拒于配置改动之前
  // （preflightAndWipe 清行半途失败时在此兜住；resetE2eeState 内亦有总闸）
  if (await db.rs.hasCipherPayloadRows()) {
    throw _orphanCipherRowsError();
  }
  // 换号语义：旧账号 E2EE 态同批抹除（与注册流同款——2026-09-24 事故根修；
  // adopt 会从服务器信封重建新账号密钥，本地旧信封/DEK 不得存活）
  await resetE2eeState(db, container.read(masterKeyProvider));
  await db.setMeta(kMetaBaseUrl, url);
  await container.read(tokenStoreProvider).save(token);
  // 设备会话化（换号后换取本设备独立会话；失败静默回退主 token）
  await adoptDeviceSession(container);
  // 失效账号域缓存（whoami/组列表跟随新账号——与注册流同款；漏 invalidate
  // = 切换后仍显示旧账号，e2e S5.4 实锚）
  invalidateAccountScoped(container);
}

/// 换号公共收尾（同步拉回+残缺预置自愈+缓存再失效）。
Future<void> _switchAccountAfterAdopt(
    ProviderContainer container, AppDb db) async {
  await container.read(syncNotifierProvider.notifier).sync();
  // 残缺预置自愈（2026-09-25 三犯根修）：pull 后逐 uuid 补缺——服务器侧
  // 曾被推上「无物品分类」残缺态的账号（注册流漏播所致）在更换登录时
  // 本机补齐，下次同步上行回填服务器。改名/软删行不受影响。
  try {
    await ensureLocalPresets(db);
  } catch (e) {
    diagLog.w('wipe', '预置补齐失败: $e');
  }
  // adopt 置了 e2ee_enabled——失效账号域缓存（同注册流：切换前的那次失效
  // 已被启用前状态污染，2026-09-24 注册流实锚同根）
  invalidateAccountScoped(container);
}

/// 注销账号核心：服务器该账号全部数据清空 + 本机恢复出厂态。
/// 抛异常=失败（调用方 toast）。
Future<void> deleteAccountCore(ProviderContainer container) async {
  final db = container.read(dbProvider);
  final base = await db.getMeta(kMetaBaseUrl) ?? '';
  final token = await container.read(tokenStoreProvider).read() ?? '';
  await _post(base, '/account/delete', token, {});
  await wipeToFresh(container, db);
  // 注销后必须失效账号域 provider：旧实现只清库不失效，账号页会继续显示
  // 注销前的 badCipher 红卡/E2EE 状态（2026-10-21 真机实锚）。
  invalidateAccountScoped(container);
}

// ---------- 设备会话管理（P1-A UI 2026-10-27） ----------

/// 设备会话列表：GET /account/sessions → [{id,label,created_at,
/// last_used_at,current}]——本人配对设备（不含账户主 token）。
Future<List<Map<String, dynamic>>> fetchSessions(String base, String token,
    {http.Client? client}) async {
  final r = await _get(base, '/account/sessions', token, client: client);
  final list = (r['sessions'] as List?) ?? const [];
  return [for (final e in list) (e as Map).cast<String, dynamic>()];
}

/// 吊销设备会话：DELETE /account/sessions/:id——该设备同步 token 立即失效
/// （设备本地数据不受影响；当前设备吊销后本机需重新配对）。
Future<void> revokeSession(String base, String token, String id,
        {http.Client? client}) =>
    _send('DELETE', base, '/account/sessions/$id', token, null, client: client);

/// 设备会话化（2026-10-27 拍板：统一设备管理）：当前账户 token 换取
/// **本设备独立会话 token**（server /account/devices/adopt）——设备名走
/// 平台标签。成功后替换本地 token 并打标记；失败静默（旧主 token 继续
/// 可用，下次登录/打开账号页再试）。幂等：已是会话 token 时服务端回
/// token=null 不覆盖。
Future<void> adoptDeviceSession(ProviderContainer container,
    {http.Client? client}) async {
  final db = container.read(dbProvider);
  final base = await db.getMeta(kMetaBaseUrl) ?? '';
  final token = await container.read(tokenStoreProvider).read() ?? '';
  if (base.isEmpty || token.isEmpty) return;
  try {
    final r = await _post(base, '/account/devices/adopt', token,
        {'label': deviceLabel()}, client: client);
    final newToken = r['token'] as String?;
    final effective = (newToken != null && newToken.isNotEmpty) ? newToken : token;
    if (newToken != null && newToken.isNotEmpty) {
      await container.read(tokenStoreProvider).save(newToken);
    }
    // 标记与 token 绑定（2026-10-28 实锚：备份恢复带入旧标记 '1' 致
    // adopt 被跳过——标记必须是「当前 token 指纹」，token 变即重试）
    await db.setMeta(kMetaDeviceSessionized, tokenFingerprint(effective));
  } catch (_) {
    // 静默：网络不可达/旧 server（404）——主 token 路径继续工作
  }
}

/// 设备名（服务端会话 label）：平台标签，跨语言中性；无需 device_info 依赖。
String deviceLabel() {
  if (kIsWeb) return 'Web';
  switch (defaultTargetPlatform) {
    case TargetPlatform.iOS:
      return 'iOS';
    case TargetPlatform.android:
      return 'Android';
    case TargetPlatform.macOS:
      return 'macOS';
    case TargetPlatform.windows:
      return 'Windows';
    case TargetPlatform.linux:
      return 'Linux';
    default:
      return 'device';
  }
}

/// 设备会话化标记值：当前 token 的 sha256 前 16 hex（与 token 绑定——
/// 备份恢复/换号/扫码后 token 变化即指纹不匹配，adopt 重试）。
String tokenFingerprint(String token) =>
    sha256.convert(utf8.encode(token)).toString().substring(0, 16);
