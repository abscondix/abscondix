/// E2EE 同步编排（契约 v4。
///
/// 管道：读脏行（wire 明文）→ 逐行 seal 为 payload（业务字段全密文）→
/// server 只见 {table,id,updated_at,deleted,payload} → pull 反向 open →
/// 既有 LWW 合并（sync_dao，语义与 v3 完全一致——S2.0 回报：v3 即行级，零变化）。
///
/// 红线：解密失败**不静默丢行**（会计准则完整性），整轮失败可重试；
/// server 侧不存在解密能力（e2ee.ts 架构保证）。
library;

import 'dart:convert';

import 'package:cryptography/cryptography.dart' show SecretBoxAuthenticationError;

import '../../core/crypto/master_key.dart';
import '../../core/crypto/token_store.dart';
import '../../core/crypto/web_dbk.dart'
    show webDbkOnUnlocked, webDbkOnEnable, webMirrorWrite;
import '../../core/time.dart';
import '../../data/app_db.dart';
import '../../data/seed.dart' show loadSeedCatalog;
import '../../core/crypto/table_token.dart' show TableTokenCodec;
import '../../core/crypto/hex.dart' show bytesToHex;
import '../../data/sync_dao.dart' show RowStoreTables, GroupCipherResolver;
import '../groups/tombstone_queue.dart';
import 'meta_keys.dart';
import 'sync_client.dart';
import '../../core/diag_log.dart' show diagLog;

class E2eeEnableResult {
  const E2eeEnableResult(
      {required this.ok,
      this.pushed = 0,
      this.error,
      this.recoveryCode,
      this.recoveryLang = 'en',
      this.recoveryWarning});

  final bool ok;
  final int pushed;
  final String? error;

  /// 新启用时生成的 12 词恢复码（仅内存回传给 UI 展示一次；不落日志）。
  final String? recoveryCode;
  final String recoveryLang;

  /// 恢复信封上传失败等非致命提示（启用仍成功，UI 提示重试）。
  final String? recoveryWarning;
}

class E2eeSyncService {
  E2eeSyncService(this.db, this.masterKey,
      {E2eeApiClient? client,
      TokenStore? tokenStore,
      GroupCipherResolver? groupCipher,
      Future<void> Function()? warmGroupKeys,
      Future<String?> Function(String groupId)? gdekHexOf,
      Future<List<String>> Function()? myGroupIds})
      : _client = client ?? SyncHttpClient(),
        _ownsClient = client == null,
        // ignore: prefer_initializing_formals
        _tokenStore = tokenStore,
        // ignore: prefer_initializing_formals
        _groupCipher = groupCipher,
        // ignore: prefer_initializing_formals
        _warmGroupKeys = warmGroupKeys,
        // ignore: prefer_initializing_formals
        _gdekHexOf = gdekHexOf,
        // ignore: prefer_initializing_formals
        _myGroupIds = myGroupIds;

  final AppDb db;
  final MasterKeyService masterKey;
  final E2eeApiClient _client;

  /// 自建 client 才由本服务关闭（审查 CR-A2-011；注入的由调用方负责）。
  final bool _ownsClient;

  /// 释放内部自建 HTTP 连接池（provider onDispose 调用）。
  void close() {
    final c = _client;
    if (_ownsClient && c is SyncHttpClient) c.close();
  }
  final TokenStore? _tokenStore;

  /// 家庭共享（批4）：组行 wire 转封的 GDEK 解析器（未缓存返回 null）
  final GroupCipherResolver? _groupCipher;

  /// 同步前预热组密钥（拉自己组信封→解 GDEK→缓存，离线转封用）
  final Future<void> Function()? _warmGroupKeys;

  /// L1 表名 token 化（2026-10-15）：组 GDEK hex 取数（组行 token 派生）/
  /// 我所属组 id 列表（迁移范围）
  final Future<String?> Function(String groupId)? _gdekHexOf;
  final Future<List<String>> Function()? _myGroupIds;

  /// pull 校验白名单 = v4 全量集合（legacy 七表 + E2EE 门控六路由）
  static const tableKeys = RowStoreTables.syncable;

  /// B6 指纹快速路径可用性（进程级缓存）：旧 server 404 一次即关闭。
  bool _digestOk = true;

  static String _fpEncode(int rows, int bytes, String? max) =>
      '$rows|$bytes|$max';

  Future<bool> get isEnabled async => await db.getMeta(kMetaE2eeEnabled) == '1';

  Future<Uri?> _base() async {
    final raw = await db.getMeta(kMetaBaseUrl) ?? '';
    if (raw.isEmpty) return null;
    try {
      return Uri.parse(raw);
    } on FormatException {
      return null;
    }
  }

  Future<String?> _token() async =>
      await _tokenStore?.read() ?? await db.getMeta(kMetaToken);

  // ---------- 启用 / 恢复 / 改口令（信封操作） ----------

  /// Web at-rest gate 放行（批次4，2026-10-22）：DEK 就绪即放行数据库连接。
  /// **必须在任何 db 操作之前调用**——密文库冷启动的解锁链里，ensureAtRest-
  /// Encrypted/_markEnabled 都会触发连接打开，而连接正等着本钩子的 DBK
  /// （否则死锁：解锁链等连接、连接等解锁链）。io/明文库 no-op 幂等。
  Future<void> _webDbkOnKeyAvailable() async {
    final dek = masterKey.currentDek;
    if (dek == null) return;
    await webDbkOnUnlocked(dek);
  }

  /// 启用 E2EE：设口令 → 信封上传 server → 全量密文重推（原 updated_at 不变，
  /// 游标连续）→ 置启用标志。前置：同步已配置（baseUrl+token）。
  ///
  /// 防呆（2026-09-07 实锚事故）：server 已有信封时**禁止再次启用**——新口令会
  /// 生成新 DEK 且新信封覆盖旧信封，旧密文将无法解密（MAC 失败）。此场景必须
  /// 走 adoptFromServer（输入主口令解锁，口令解旧信封，DEK 连续）。
  Future<E2eeEnableResult> enable(String passphrase, {String lang = 'en'}) async {
    final base = await _base();
    final token = await _token();
    if (base == null || token == null || token.isEmpty) {
      return const E2eeEnableResult(ok: false, error: 'sync_not_configured');
    }
    try {
      // 服务器信封=账号密钥的权威真源，先查（2026-09-24 顺序根修）：
      // ① 服务器已有 → 必须 adopt（新 DEK 会毁旧密文可读性）
      final existing = await _client.getKeys(base, token);
      if (existing != null) {
        return const E2eeEnableResult(
            ok: false,
            error: 'e2ee_already_enabled');
      }
      // ② 服务器没有而本机有残留信封（enable 上传失败的中途残留 / 旧账号
      // forget 漏调）＝半残态：旧顺序在此直接拒绝会把用户关进死循环
      // （重试 enable 恒被拒、adopt 又无服务器信封）——清残留后继续全新启用。
      // 例外（审查 A1b 收口）：本机存在密文行（异常残留的旧 DEK 数据）时
      // forget+setup 会令其永久不可解并推给服务器——fail-closed 拒绝。
      if (await db.rs.hasCipherPayloadRows()) {
        return const E2eeEnableResult(
            ok: false,
            error: 'e2ee_local_data_no_envelope');
      }
      if (await masterKey.isConfigured) {
        await masterKey.forget();
      }
      // 能力探测：旧 server 不认识 kind=recovery，POST 会覆盖口令信封——
      // 必须在生成/上传恢复信封前确认（2026-10-20 兼容性守门）。
      final supportsRecovery =
          await _client.supportsRecoveryKinds(base, token);
      final String passphraseEnvelope;
      String? recoveryEnvelope;
      String? recoveryCode;
      String? recoveryWarning;
      if (supportsRecovery) {
        final setup =
            await masterKey.setupWithRecovery(passphrase, lang: lang);
        passphraseEnvelope = setup.passphraseEnvelope;
        recoveryEnvelope = setup.recoveryEnvelope;
        recoveryCode = setup.mnemonic;
      } else {
        passphraseEnvelope = await masterKey.setup(passphrase);
        recoveryWarning = '服务器版本不支持恢复码；升级 server 后可在此生成';
      }
      // 新 DEK 的指纹：随信封与每一次推送上行；服务器据此拒绝异钥。
      final keyId = masterKey.keyId;
      try {
        await _uploadEnvelope(base, token, passphraseEnvelope, keyId: keyId);
      } on SyncApiException catch (e) {
        // 并发首次启用：另一台设备已先写入信封。必须丢弃本机刚生成的 DEK，
        // 否则本机会继续用一把服务器不认的钥匙推数据（2026-10-20 实锚）。
        if (e.status == 409 || e.code == 'KEY_MISMATCH') {
          await masterKey.forget();
          return const E2eeEnableResult(
            ok: false,
            error: 'e2ee_other_device_enabled',
          );
        }
        rethrow;
      }
      // 恢复信封上传失败不阻断启用（口令主链已生效）；UI 展示 warning +
      // 状态卡重试（任务书 §10.3）。恢复码已在本地信封 + 回传 UI。
      if (recoveryEnvelope != null) {
        try {
          await _uploadEnvelope(base, token, recoveryEnvelope,
              kind: 'recovery', keyId: keyId);
        } on SyncApiException catch (e) {
          recoveryWarning = '恢复码未上传 server：${e.message}';
        }
      }

      // 全量密文重推（payload 与本地存储同形态——H2 单表化后直推 payload 列）
      final dirty = await db.syncDao.dirtyCipherRows(null);
      if (dirty.isNotEmpty) {
        // 2026-10-21 实锚：首启必须按表名 token 推送；直接推真名会与另一
        // 设备已迁移的 token 行同 id 并存，后续 L1 rename 唯一键 500。
        final codec = await _buildTableCodec();
        await _client.pushCipherRows(
            base, token, _toWireRows(dirty, codec), keyId: keyId);
      }

      // 游标继承 v3 同步点（行 updated_at 未变，连续增量成立），置启用标志
      final v3Point = await db.getMeta(kMetaLastPoint);
      if (await db.getMeta(kMetaE2eePoint) == null && v3Point != null) {
        await db.setMeta(kMetaE2eePoint, v3Point);
      }
      await db.setMeta(kMetaLastError, null);
      // Web at-rest（批次4）：DEK 体系确立 → 明文库 rekey 为密文库 + 写标志
      // （须在 _markEnabled 前放行——虽然 enable 场景 gate 通常已明文放行）
      final dek = masterKey.currentDek;
      if (dek != null) await webDbkOnEnable(db, dek);
      // 密钥事件：新 DEK 体系确立——启用标志/不匹配计数清零/at-rest 转换
      final converted = await _markEnabled();
      assert(converted >= 0, 'at-rest 转换计数');
      return E2eeEnableResult(
        ok: true,
        pushed: dirty.length,
        recoveryCode: recoveryCode,
        recoveryLang: lang,
        recoveryWarning: recoveryWarning,
      );
    } on MasterKeyException catch (e) {
      return E2eeEnableResult(ok: false, error: e.message);
    } on SyncApiException catch (e) {
      return E2eeEnableResult(ok: false, error: e.message);
    }
  }

  /// 新设备/重装恢复：从 server 取信封 + 口令解包存本机，置启用标志。
  Future<E2eeEnableResult> adoptFromServer(String passphrase) async {
    final base = await _base();
    final token = await _token();
    if (base == null || token == null || token.isEmpty) {
      return const E2eeEnableResult(ok: false, error: 'sync_not_configured');
    }
    try {
      final keys = await _client.getKeys(base, token);
      if (keys == null) {
        return const E2eeEnableResult(ok: false, error: 'e2ee_envelope_missing');
      }
      // 审查 CR-A1b-014：server 信封字段缺失/畸形归一为业务错误，不裸抛 TypeError
      final wrapped = keys['wrapped_dek'];
      if (wrapped is! String || wrapped.isEmpty) {
        return const E2eeEnableResult(ok: false, error: 'e2ee_envelope_incomplete');
      }
      final serverKeyId = keys['key_id'];
      await masterKey.adoptEnvelope(
        wrapped,
        passphrase,
        expectedKeyId: serverKeyId is String && serverKeyId.isNotEmpty
            ? serverKeyId
            : null,
      );
      // 新设备登录后同步恢复信封状态（旧 server 无能力=跳过，不阻断主链）
      if (await _client.supportsRecoveryKinds(base, token)) {
        try {
          final rec = await _client.getKeys(base, token, kind: 'recovery');
          final recWrapped = rec?['wrapped_dek'];
          if (recWrapped is String && recWrapped.isNotEmpty &&
              rec?['kind'] == 'recovery') {
            await masterKey.storeRecoveryEnvelope(recWrapped);
          }
        } on SyncApiException {
          // 网络异常不阻断口令恢复主链
        }
      }
      // 密钥事件：已对齐服务器信封——不匹配计数清零（2026-09-24 事故恢复路径）
      await _markEnabled();
      return const E2eeEnableResult(ok: true);
    } on MasterKeyException catch (e) {
      return E2eeEnableResult(ok: false, error: e.message);
    } on SyncApiException catch (e) {
      return E2eeEnableResult(ok: false, error: e.message);
    }
  }

  /// 用恢复码恢复（2026-10-20）：server 取 kind='recovery' 信封 → 12 词解 DEK
  /// → 新主口令重包裹 → 上传新口令信封。恢复码本身不变。
  Future<E2eeEnableResult> adoptWithRecoveryCode({
    required String mnemonic,
    required String newPassphrase,
    String? lang,
  }) async {
    final base = await _base();
    final token = await _token();
    if (base == null || token == null || token.isEmpty) {
      return const E2eeEnableResult(ok: false, error: 'sync_not_configured');
    }
    try {
      if (!await _client.supportsRecoveryKinds(base, token)) {
        return const E2eeEnableResult(
            ok: false, error: 'e2ee_recovery_unsupported');
      }
      final rec = await _client.getKeys(base, token, kind: 'recovery');
      if (rec == null || rec['kind'] != 'recovery') {
        return const E2eeEnableResult(
            ok: false, error: 'e2ee_recovery_envelope_missing');
      }
      final wrapped = rec['wrapped_dek'];
      if (wrapped is! String || wrapped.isEmpty) {
        return const E2eeEnableResult(
            ok: false, error: 'e2ee_recovery_envelope_incomplete');
      }
      final envelope = await masterKey.recoverWithCode(
        recoveryEnvelope: wrapped,
        mnemonic: mnemonic,
        newPassphrase: newPassphrase,
        lang: lang,
      );
      final keyId = masterKey.keyId;
      final recKeyId = rec['key_id'];
      if (recKeyId is String && recKeyId.isNotEmpty && recKeyId != keyId) {
        throw MasterKeyException(
          '恢复码信封与服务器登记密钥指纹不一致，已拒绝采用',
          code: 'mk_key_mismatch',
        );
      }
      await _uploadEnvelope(base, token, envelope, keyId: keyId);
      await _markEnabled();
      return const E2eeEnableResult(ok: true);
    } on MasterKeyException catch (e) {
      return E2eeEnableResult(ok: false, error: e.message);
    } on SyncApiException catch (e) {
      return E2eeEnableResult(ok: false, error: e.message);
    }
  }

  /// 验主口令后重生成恢复码（旧码立即失效）；上传 kind='recovery'。
  Future<E2eeEnableResult> regenerateRecoveryCode(String passphrase,
      {String lang = 'en'}) async {
    final base = await _base();
    final token = await _token();
    if (base == null || token == null || token.isEmpty) {
      return const E2eeEnableResult(ok: false, error: 'sync_not_configured');
    }
    if (!await _client.supportsRecoveryKinds(base, token)) {
      return const E2eeEnableResult(
          ok: false, error: 'e2ee_recovery_unsupported');
    }
    // 本地信封可能落后于 server（他机改口令）——先走恢复校验/回退 server
    final resume = await resumeWithPassphrase(passphrase);
    if (!resume.ok) return resume;
    late final ({String recoveryEnvelope, String mnemonic, String lang}) r;
    try {
      r = await masterKey.regenerateRecoveryCode(passphrase, lang: lang);
    } on MasterKeyException catch (e) {
      return E2eeEnableResult(ok: false, error: e.message);
    }
    try {
      await _uploadEnvelope(base, token, r.recoveryEnvelope,
          kind: 'recovery', keyId: masterKey.keyId);
      return E2eeEnableResult(
        ok: true,
        recoveryCode: r.mnemonic,
        recoveryLang: r.lang,
      );
    } on SyncApiException catch (e) {
      // 本地已生成并保存；展示新码 + warning，状态卡可重试上传。
      return E2eeEnableResult(
        ok: true,
        recoveryCode: r.mnemonic,
        recoveryLang: r.lang,
        recoveryWarning: '恢复码未上传 server：${e.message}',
      );
    }
  }

  /// 恢复信封上传失败后的重试（本地已保存，幂等）。
  Future<E2eeEnableResult> retryUploadRecovery() async {
    final base = await _base();
    final token = await _token();
    if (base == null || token == null || token.isEmpty) {
      return const E2eeEnableResult(ok: false, error: 'sync_not_configured');
    }
    if (!await _client.supportsRecoveryKinds(base, token)) {
      return const E2eeEnableResult(
          ok: false, error: 'e2ee_recovery_unsupported');
    }
    final env = await masterKey.recoveryEnvelope;
    if (env == null) {
      return const E2eeEnableResult(ok: false, error: 'e2ee_no_local_recovery_envelope');
    }
    try {
      await _uploadEnvelope(base, token, env,
          kind: 'recovery', keyId: masterKey.keyId);
      return const E2eeEnableResult(ok: true);
    } on SyncApiException catch (e) {
      return E2eeEnableResult(ok: false, error: e.message);
    }
  }

  /// 密钥事件（口令必填）：恢复密钥可用性——本地信封在则口令解包（unlock），
  /// 不在则从 server 信封恢复（新设备加入）。用于密钥待恢复 / 备份恢复前置。
  /// 本地信封解包失败时**回退 server 信封**（2026-09-08 实锚缺口：他机改口令后
  /// 本机本地信封仍是旧口令裹的——输入新口令会被旧信封拒绝，不回退=用户困死；
  /// 回退成功同时把本地信封刷新为 server 新信封）。
  Future<E2eeEnableResult> resumeWithPassphrase(String passphrase) async {
    if (await masterKey.isConfigured) {
      try {
        await masterKey.unlock(passphrase);
        // Web at-rest gate（批次4）：DEK 已就绪——立即放行数据库连接，
        // 必须先于下方 ensureAtRestEncrypted 的 db 触碰（死锁防线）。
        await _webDbkOnKeyAvailable();
        // 本地解锁成功 ≠ 与账号同一把 DEK（2026-10-20 根修）：先与服务器
        // 信封指纹对账；不一致必须 adopt 服务器信封，不能继续用本机旧钥。
        Map<String, dynamic>? keys;
        final base = await _base();
        final token = await _token();
        if (base != null && token != null && token.isNotEmpty) {
          try {
            keys = await _client.getKeys(base, token);
          } on SyncApiException {
            keys = null; // 离线：允许本地解锁；在线同步前还有硬闸
          }
        }
        if (keys != null) {
          final serverKeyId = keys['key_id'];
          final localKeyId = masterKey.keyId;
          final serverWrapped = keys['wrapped_dek'];
          final localWrapped = masterKey.envelopeJson;
          final legacyMismatch = (serverKeyId is! String || serverKeyId.isEmpty) &&
              serverWrapped is String &&
              serverWrapped.isNotEmpty &&
              localWrapped != null &&
              serverWrapped != localWrapped;
          if ((serverKeyId is String &&
                  serverKeyId.isNotEmpty &&
                  serverKeyId != localKeyId) ||
              legacyMismatch) {
            final adopted = await adoptFromServer(passphrase);
            if (adopted.ok) return adopted;
            await masterKey.lock();
            return E2eeEnableResult(
              ok: false,
              error: 'e2ee_key_mismatch_server',
            );
          }
        }
        // H2 密钥事件：at-rest 转换（幂等——无明文行时零转换）
        await db.rs.ensureAtRestEncrypted();
        return const E2eeEnableResult(ok: true);
      } on MasterKeyException {
        // 本地旧信封口令不匹配（他机已改口令）→ server 新信封恢复
        final adopted = await adoptFromServer(passphrase);
        if (adopted.ok) return adopted;
        // server 也没有/也解不开：区分提示（新口令+旧信封场景给出定向指引）
        return E2eeEnableResult(
            ok: false,
            error: 'e2ee_pass_wrong');
      }
    }
    return adoptFromServer(passphrase);
  }

  /// 改口令：本地重包裹（O(1)）→ 新信封上传 server。
  Future<E2eeEnableResult> changePassphrase(String oldP, String newP) async {
    final base = await _base();
    final token = await _token();
    if (base == null || token == null || token.isEmpty) {
      return const E2eeEnableResult(ok: false, error: 'sync_not_configured');
    }
    try {
      final envelope = await masterKey.changePassphrase(oldP, newP);
      await _uploadEnvelope(base, token, envelope, keyId: masterKey.keyId);
      return const E2eeEnableResult(ok: true);
    } on MasterKeyException catch (e) {
      return E2eeEnableResult(ok: false, error: e.message);
    } on SyncApiException catch (e) {
      // 审查 CR-A1a-016：上传失败回滚本地口令（changePassphrase 为 O(1) 重包裹，
      // DEK 不变）——否则本机新口令 / server 旧信封双轨。超时不确定态下反向不一致
      // 仍可由「恢复密钥」兜底（resumeWithPassphrase 回退 server 信封），不阻断。
      try {
        await masterKey.changePassphrase(newP, oldP);
      } catch (_) {/* best-effort：回滚失败保留新口令，错误照常上报 */}
      return E2eeEnableResult(ok: false, error: e.message);
    }
  }

  /// 从服务器补拉恢复信封（2026-10-21 实锚：B/Web 经扫码/配对登录后
  /// sync 正常，但本地 dek_recovery_envelope 未落地，界面误报“未生成”）。
  /// 只读取 server 的 kind=recovery 信封并保存本地；不改密钥、不要求解锁。
  Future<bool> refreshRecoveryEnvelopeFromServer() async {
    final base = await _base();
    final token = await _token();
    if (base == null || token == null || token.isEmpty) return false;
    try {
      final rec = await _client.getKeys(base, token, kind: 'recovery');
      final wrapped = rec?['wrapped_dek'];
      if (wrapped is String && wrapped.isNotEmpty && rec?['kind'] == 'recovery') {
        await masterKey.storeRecoveryEnvelope(wrapped);
        return true;
      }
    } catch (_) {
      // 网络/旧 server/结构异常都不阻断状态卡；保持“未生成”
    }
    return false;
  }

  /// 启用/恢复成功后的统一收尾（2026-10-20 恢复码批抽公共件）。
  Future<int> _markEnabled() async {
    // Web at-rest gate 放行（批次4）：DEK 就绪即放行连接——**必须先于本
    // 方法内的 db 写入**（密文库冷启动解锁链：连接等 DBK、db 操作等连接，
    // 不先放行=互等死锁）。io/明文库 no-op 幂等。
    await _webDbkOnKeyAvailable();
    await db.setMeta(kMetaE2eeEnabled, '1');
    // 影子配置（批次4）：锁门期（gate 未放行）的 appLockStateProvider 读
    // 不了 db——e2ee_on 快照与 meta 同步写，冷启动锁门判定走 mirror。
    webMirrorWrite('e2ee_on', '1');
    await db.setMeta(kMetaE2eeBadCipher, null);
    return db.rs.ensureAtRestEncrypted();
  }

  Future<void> _uploadEnvelope(Uri base, String token, String envelopeJson,
      {String kind = 'passphrase', String? keyId}) async {
    final env = jsonDecode(envelopeJson) as Map<String, dynamic>;
    await _client.putKeys(
      base,
      token,
      wrappedDek: envelopeJson,
      salt: env['salt'] as String,
      kdfParams: jsonEncode(env['kdf']),
      kind: kind,
      keyId: keyId ?? masterKey.keyId,
    );
  }

  // ---------- 密文同步（供 SyncService 分派） ----------

  /// 锁定态静默拉取（2026-12-05 架构修复·负责人拍板「数据完整性≠门禁」）：
  /// 锁定/解锁只是查看数据的门禁，**pull 照常执行**——密文行原样落库
  /// 不解密（merge 锁定态 personal==null 走直通分支），解锁瞬间全量数据
  /// 已在本地（离线解锁也完整，不再等网络）。
  /// - tables 过滤：用 [kMetaTableTokens] 缓存的 token 全集（锁定态无 DEK
  ///   派生不出 token）；从未解锁过的设备无缓存=静默跳过（等解锁）。
  /// - token→真名反查：同缓存（wire 表名转真名再入 merge——保证 v2 密文
  ///   AAD 与表名语义一致）；缓存 miss 的表（旧真名行兼容）直通。
  /// - merge 锁定态：私有行不解密原样落库（AAD 不变，解锁后可读）；组行
  ///   缺 GDEK → bad 跳过（解锁后正式同步全量补拉——pull 一律全量）。
  /// - 未知表：跳过+log（锁定态不 throw 防重试风暴；解锁态严格校验不变）。
  /// - 全程失败静默：下轮同步重试（锁定态不给用户报故障——门禁语义）。
  Future<void> _lockedPull(Uri base, String token) async {
    try {
      final cached = await db.getMeta(kMetaTableTokens);
      if (cached == null || cached.isEmpty) return;
      final Map<String, String> personal;
      final Map<String, Map<String, String>> groups;
      try {
        final j = jsonDecode(cached) as Map<String, dynamic>;
        personal = (j['personal'] as Map).cast<String, String>();
        final g = (j['groups'] as Map).cast<String, dynamic>();
        groups = {
          for (final e in g.entries)
            e.key: (e.value as Map).cast<String, String>(),
        };
      } catch (_) {
        return; // 缓存损坏：等解锁态重建
      }
      final rev = <String, String>{};
      for (final e in personal.entries) {
        rev[e.value] = e.key;
      }
      for (final gm in groups.values) {
        for (final e in gm.entries) {
          rev[e.value] = e.key;
        }
      }
      final tables = {
        ...personal.values,
        for (final gm in groups.values) ...gm.values,
      };
      final pulled = await _client.pullCipherRows(base, token, null,
          tables: tables.toList());
      if (pulled.isEmpty) return;
      final tableKeys = RowStoreTables.syncable;
      final rows = <Map<String, Object?>>[];
      for (final r in pulled) {
        final wireTable = r['table'] as String;
        final real = rev[wireTable] ?? wireTable;
        if (!tableKeys.contains(real)) {
          diagLog.w('sync', '锁定态 pull 跳过未知表: $wireTable');
          continue;
        }
        rows.add({...r, 'table': real});
      }
      if (rows.isEmpty) return;
      await db.syncDao.mergeCipherRows(rows);
    } catch (e) {
      diagLog.w('sync', '锁定态拉取失败（静默，下轮重试）: $e');
    }
  }

  /// 密文同步一轮：与 v3 同算法（push 脏行 → pull 增量 → LWW 合并 → 推进游标），
  /// 但分**两相**（2026-09-08 records 域多端同步）：
  /// - 相A legacy 七表：push 用游标 kMetaE2eePoint 增量；**pull 一律全量**
  ///   （2026-10-20 实锚：设备时钟/继承游标跑到前面会让旧账目/物品永久漏拉，
  ///   Android A 同账号少数据；全量拉+LWW 幂等，可靠性优先）
  /// - 相B E2EE 门控六路由（日程/保险库/健康）：push 按独立游标 kMetaE2eePointV2 增量；
  ///   **pull 一律全量**（tables 过滤）——各设备都有"单机时代"的旧数据（updated_at
  ///   早于对端游标），按游标增量拉会永久漏行；门控集数据量小，全量拉+LWW 幂等代价可忽略
  /// - 相B 对旧 server（白名单无新表）的 400 降级为 warning 不阻断相A——
  ///   server 升级后自动恢复（游标不动，重试即补）
  /// 返回 null = 未启用（上层走 v3）；'e2eeKeyMissing' = 密钥待恢复（密钥事件）。
  Future<SyncOutcome?> syncNowE2ee() async {
    if (!await isEnabled) return null;
    final base = await _base();
    final token = await _token();
    if (base == null || token == null || token.isEmpty) {
      return const SyncOutcome(state: 'notConfigured');
    }
    if (await masterKey.status() != MasterKeyStatus.unlocked) {
      // 锁定态也探测吊销（2026-10-28 实锚：原实现直接返回不联网→被吊销
      // 设备收不到 SESSION_REVOKED、数据不擦除）。getKeys 不涉密钥，仅
      // HTTP；解锁态无需探测（正式同步的 getKeys 已覆盖，避免双请求）。
      try {
        await _client.getKeys(base, token);
      } on SyncApiException catch (e) {
        if (e.code == 'SESSION_REVOKED') {
          await db.setMeta(kMetaLastError, 'SESSION_REVOKED: ${e.message}');
          return SyncOutcome(state: 'sessionRevoked', error: e.message);
        }
        // 其余错误不阻断（锁定态照常回落；解锁后正式同步再报）
      }
      // 锁定态静默拉取（2026-12-05 架构修复·负责人拍板「数据完整性≠门禁」）：
      // 锁定/解锁只是查看数据的门禁，**pull 照常**——密文行原样落库不解密
      // （merge 锁定态走 personal==null 直通分支），解锁瞬间全量数据已在
      // 本地（离线解锁也完整，不再等网络）。失败静默（下轮重试）。
      await _lockedPull(base, token);
      // 锁定态（自动锁/冷启动）是正常状态，区别于「密钥真缺失」——
      // 独立 state 让 UI 文案准确（2026-10-28 用户实锚：自动锁后显示
      // 「加密未就绪，请先恢复主口令」被误认为故障）
      return const SyncOutcome(state: 'locked', error: 'e2ee_locked_hint');
    }
    String? gatedWarning;
    final warnCodes = <String>[];
    try {
      await masterKey.requireCipher(); // 前置：DEK 可用（状态分支已保证，取 cipher 兜底校验）
      // 密钥身份硬闸（2026-10-20 多 DEK 事故根修）：同步前先与服务器信封对账。
      // 本机 key_id 与服务器不一致时，**禁止任何 push/pull**——否则一把服务器
      // 不认的钥匙会继续把密文写进账号，事后只能靠 badCipher 发现。
      final serverKeys = await _client.getKeys(base, token);
      if (serverKeys != null) {
        final serverKeyId = serverKeys['key_id'];
        final localKeyId = masterKey.keyId;
        if (serverKeyId is String && serverKeyId.isNotEmpty) {
          if (serverKeyId != localKeyId) {
            // 2026-12-06 code 化（同步硬闸文案——消费端 errorMessageOf 映射
            // 13 语言；meta 留痕走码+日志双通道）
            await db.setMeta(kMetaLastError, 'E2EE_KEY_MISMATCH');
            diagLog.w('e2ee', '同步硬闸：本机 key_id 与服务器信封不符，零推送');
            return const SyncOutcome(state: 'failed', error: 'e2ee_key_mismatch_server');
          }
        } else {
          // 兼容旧信封：本机信封与服务器信封逐字一致才可补登记 key_id；
          // 不一致=服务器信封属于另一把 DEK，必须走口令/恢复码 adopt。
          final serverWrapped = serverKeys['wrapped_dek'];
          final localWrapped = masterKey.envelopeJson;
          if (serverWrapped is String &&
              serverWrapped.isNotEmpty &&
              localWrapped != null) {
            if (serverWrapped == localWrapped) {
              await _uploadEnvelope(base, token, localWrapped,
                  keyId: localKeyId);
            } else {
              const msg = '本机密钥与服务器旧信封不一致，已阻止同步写入。'
                  '请用服务器当前主口令解锁或走恢复码';
              await db.setMeta(kMetaLastError, 'E2EE_KEY_MISMATCH: $msg');
              return const SyncOutcome(state: 'failed', error: msg);
            }
          }
        }
      }
      // 家庭共享（批4）：预热组密钥（缓存 GDEK 供离线转封）+ 推送待发组墓碑
      final warm = _warmGroupKeys;
      if (warm != null) {
        try {
          await warm();
        } catch (_) {/* 预热失败不阻断；无组密钥的组行本轮跳过 */}
      }
      await _flushGroupTombstones(base, token);
      // L1 表名 token 化（2026-10-15）：构建 codec（DEK+各组 GDEK）→
      // 首次迁移（服务器真名行 rename 为 token，幂等）→ 本轮 wire 全 token
      final codec = await _buildTableCodec();
      await _migrateTableNames(base, token, codec);
      // L1 token 集持久化（2026-12-05 锁定态 pull 批）：锁定态派生不出
      // token（无 DEK）——解锁时缓存映射，锁定态 pull 用它做 tables 过滤
      // 与 token→真名反查。幂等覆写（token 确定性：同 DEK 恒同值）。
      final gmaps = codec.groupMaps();
      await db.setMeta(kMetaTableTokens, jsonEncode({
        'personal': codec.personalMap,
        'groups': {
          for (final e in gmaps.entries) e.key: e.value,
        },
      }));
      var sinceLegacy = await db.getMeta(kMetaE2eePoint);
      var sinceV2 = await db.getMeta(kMetaE2eePointV2);
      // 清空自愈（2026-09-12 真机实锚：同 sync_service——wipe 后游标残留则增量
      // 拉取零回传；本地全空+游标存在 → 归零全量拉回，幂等无害）
      if (sinceLegacy != null && (await db.rs.allTableNames()).isEmpty) {
        await db.setMeta(kMetaE2eePoint, null);
        await db.setMeta(kMetaE2eePointV2, null);
        sinceLegacy = null;
        sinceV2 = null;
      }

      // B6 pull 指纹快速路径（2026-10-29）：无变化跳过整轮全量 pull。
      // 指纹=服务端可见行(数量+字节+max 时间)——内容变化必伴随 updated_at
      // 前进（LWW 语义）。旧 server 404 → 本进程回落全量。
      var skipPull = false;
      if (_digestOk) {
        try {
          final d = await _client.pullDigest(base, token);
          final stored = await db.getMeta(kMetaE2eePullFp);
          if (stored != null &&
              stored == _fpEncode(d.rows, d.bytes, d.maxUpdatedAt)) {
            skipPull = true;
          }
        } on SyncApiException {
          _digestOk = false;
        } catch (_) {/* 网络抖动等：按有变化处理 */}
      }

      // push 相A（legacy）：失败=整轮失败（既有语义不变）。
      // 审查 CR-A2-001：循环排水（推到空）；同刻行超单批上限时先把该时刻
      // 全部推完再推进游标——旧实现“全局 LIMIT + 严格大于游标”会把同刻
      // 第 501 行起永久跳过。
      final (pushedLegacyCount, pushedLegacyMax) =
          await _drainPush(base, token, sinceLegacy, RowStoreTables.legacy, codec);

      // push 相B（门控集）：旧 server 拒识新表 → warning，游标不动（下轮重试）
      var pushedV2Count = 0;
      String? pushedV2Max;
      var v2PushedOk = true;
      try {
        (pushedV2Count, pushedV2Max) =
            await _drainPush(base, token, sinceV2, RowStoreTables.e2eeOnly, codec);
      } on SyncApiException catch (e) {
        v2PushedOk = false;
        gatedWarning = '新路由（日程/保险库/健康）推送失败：${e.message}';
        warnCodes.add('gatedStaleServerPush');
      }

      // 资料/配置行**每次全量推**（2026-10-20 实锚：Android A 的 profile
      // 新昵称/头像没上行，Web/iPhone 一直显示旧资料——v2 push 游标被
      // 时钟/其他行推进后，profile 的 updated_at 不满足 `> since` 就被跳过）。
      // user_prefs 行很少，服务端 LWW 幂等；不做游标优化换确定性。
      var prefsPushed = 0;
      try {
        (prefsPushed, _) = await _drainPush(
            base, token, null, const ['user_prefs'], codec);
        pushedV2Count += prefsPushed;
      } on SyncApiException catch (e) {
        v2PushedOk = false;
        gatedWarning ??= '资料/配置行推送失败：${e.message}';
        warnCodes.add('gatedStaleServerPush');
      }

      // 一次性回填（2026-10-29）：notes / vault_members 在 2026-10-25 加入
      // records，但当时漏注册同步集合——历史行的 updated_at 已早于游标，
      // 仅加白名单不会补推。升级后首次同步对这两个域做全量推（服务端 LWW
      // 幂等：远端较新则跳过，不会覆盖新行）；成功才置标记，失败下轮重试。
      if (await db.getMeta(kMetaRouteBackfillV1) != '1') {
        try {
          String? backfillSince;
          var done = false;
          for (var i = 0; i < 50; i++) {
            final (n, maxTs) = await _drainPush(
                base, token, backfillSince,
                const ['notes', 'vault_members'], codec);
            pushedV2Count += n;
            if (maxTs == null) {
              done = true;
              break;
            }
            backfillSince = maxTs;
          }
          if (done) await db.setMeta(kMetaRouteBackfillV1, '1');
        } on SyncApiException catch (e) {
          v2PushedOk = false;
          gatedWarning ??= '资料速记/保险箱登记回填失败：${e.message}';
          warnCodes.add('gatedStaleServerPush');
        }
      }

      // pull 相A：legacy 也全量（同相B 理由——游标只服务 push；各设备
      // 单机时代/时钟偏差/继承游标都可能让 since 越过旧行，增量拉会永久漏账）。
      // L1 后显式带 token 集，避免 server「不带 tables=只回 legacy 真名」空回。
      final pulledA = skipPull
          ? const <Map<String, Object?>>[]
          : await _client.pullCipherRows(base, token, null,
              tables: codec.wireTables(RowStoreTables.legacy));

      // pull 相B：门控集全量（tables 过滤；旧 server 过滤后空集 400 → warning 跳过）
      var pulledB = const <Map<String, Object?>>[];
      var pullGatedFail = false;
      if (!skipPull) {
        try {
          pulledB = await _client.pullCipherRows(base, token, null,
              tables: codec.wireTables(RowStoreTables.e2eeOnly));
        } on SyncApiException catch (e) {
          pullGatedFail = true;
          gatedWarning ??= '新路由（日程/保险库/健康）拉取失败：${e.message}';
          warnCodes.add('gatedStaleServerPull');
        }
      }

      // L1：wire 表名→真名（token 反查；miss=旧真名行兼容直通）
      final pulled = [
        for (final r in [...pulledA, ...pulledB])
          {
            ...r,
            'table': codec.fromWire(r['table'] as String,
                groupId: r['group_id'] as String?),
          },
      ];
      // 审查 CR-A2-002：未知表白名单校验**前移**——先验后写（旧实现先落库再抛错，
      // 污染本地 records 且整轮失败反复重写；server 可控 table 名不可入本地）。
      for (final r in pulled) {
        if (!tableKeys.contains(r['table'] as String)) {
          throw SyncApiException('server 返回未知表：${r['table']}');
        }
      }
      // 审查 CR-A1a-002：记录“密钥缺失未解”行中最早的一条（仅 phase A 表——
      // phase B 全量拉取不受游标影响），游标不得越过它。
      String? blockBefore;
      final (merged, badCipher) = await db.syncDao.mergeCipherRows(pulled,
          groupCipher: _groupCipher,
          presetUuids: await _presetUuids(),
          onMissingKey: (row) {
            if (!RowStoreTables.legacy.contains(row['table'] as String)) return;
            final u = row['updated_at'] as String;
            if (blockBefore == null || u.compareTo(blockBefore!) < 0) {
              blockBefore = u;
            }
          });
      if (badCipher > 0) {
        // 本轮 pull 已全量；badCipher 是当前不可解行数，不是累计值。
        // 旧实现 prev+badCipher 会让红卡数字每同步一次翻涨（542 行实锚）。
        await db.setMeta(kMetaE2eeBadCipher, badCipher.toString());
      } else {
        await db.setMeta(kMetaE2eeBadCipher, null);
      }

      // 游标推进（同 v3 算法：两侧 server 均已确认持有；两相各推各的）
      var pointL = pushedLegacyMax;
      final pullMaxA = _maxUpdatedAt(pulledA);
      if (pullMaxA != null && (pointL == null || pullMaxA.compareTo(pointL) > 0)) {
        pointL = pullMaxA;
      }
      // 审查 CR-A1a-002：本轮存在“密钥缺失未解”的行时，游标不得越过最早那条
      // ——保持旧游标（本轮不推进），下一轮重拉；否则瞬时缺钥（预热失败）
      // 会变成永久漏行（文件头“解密失败不静默丢行”红线）。
      if (blockBefore != null &&
          pointL != null &&
          pointL.compareTo(blockBefore!) >= 0) {
        pointL = null;
      }
      if (pointL != null &&
          (sinceLegacy == null || pointL.compareTo(sinceLegacy) > 0)) {
        await db.setMeta(kMetaE2eePoint, pointL);
      }

      // v2 游标只服务 push 增量：push 成功才推进（pull 全量与游标无关）
      if (v2PushedOk) {
        final pointV2 = pushedV2Max;
        if (pointV2 != null && (sinceV2 == null || pointV2.compareTo(sinceV2) > 0)) {
          await db.setMeta(kMetaE2eePointV2, pointV2);
        }
      }

      // B6 收尾：本轮 pull 完整成功（无门控失败/无坏密文跳过）才存指纹——
      // 有任何"拉了但没吃进去"的行绝不存，否则下轮会被指纹骗过（永久漏拉）。
      if (_digestOk && !skipPull && !pullGatedFail && badCipher == 0) {
        try {
          final d = await _client.pullDigest(base, token);
          await db.setMeta(
              kMetaE2eePullFp, _fpEncode(d.rows, d.bytes, d.maxUpdatedAt));
        } catch (_) {/* 存失败=下轮多拉一次，无害 */}
      }
      await db.setMeta(kMetaLastError, null);
      if (badCipher > 0) {
        return SyncOutcome(
            state: 'ok',
            pushed: pushedLegacyCount + pushedV2Count,
            pulled: merged,
            warning: '跳过 $badCipher 行旧密文（服务器上换密钥前的数据，本机密钥不可读，已忽略）'
                '${gatedWarning == null ? '' : '；$gatedWarning'}',
            warningCodes: ['badCipherSkip:$badCipher', ...warnCodes]);
      }
      if (gatedWarning != null) {
        return SyncOutcome(
            state: 'ok',
            pushed: pushedLegacyCount,
            pulled: merged,
            warning: '$gatedWarning——服务器升级后自动恢复，无需操作',
            warningCodes: warnCodes);
      }
      return SyncOutcome(
          state: 'ok',
          pushed: pushedLegacyCount + pushedV2Count,
          pulled: merged);
    } on SyncApiException catch (e) {
      // 远程擦除（2026-10-27 项目决策：吊销=设备数据清空）：本设备会话
      // 被吊销 → 专用状态，由上层执行本地清空（不得归入普通失败——
      // 普通 401 等原因绝不清用户数据）
      if (e.code == 'SESSION_REVOKED') {
        await db.setMeta(kMetaLastError, 'SESSION_REVOKED: ${e.message}');
        return SyncOutcome(state: 'sessionRevoked', error: e.message);
      }
      // 应急包 E1（2026-10-03）：封存态（接管领取后 server 拒写）专类——
      // 前台同步自带 x-user-present，下一轮即自动解封（拍板⑧活动即解封）
      if (e.code == 'SEALED') {
        await db.setMeta(kMetaLastError, 'SEALED: ${e.message}');
        return SyncOutcome(state: 'sealed', error: e.message);
      }
      await db.setMeta(kMetaLastError, 'E2EE: ${e.message}');
      // 2026-12-08 债1：网络不可达细分 state（code 进 messageCode——UI 层
      // 映射 errNetUnreachable 13 语言；其余 failed 走 default 原文兜底）
      if (e.code == 'netUnreachable') {
        return SyncOutcome(state: 'netUnreachable', error: e.message);
      }
      return SyncOutcome(state: 'failed', error: e.message);
    } on SecretBoxAuthenticationError {
      // 密钥与密文不匹配（如换库后误启用新口令）：给出定向指引而非裸报错
      await db.setMeta(kMetaLastError, 'E2EE: 解密失败（本机密钥与服务器密文不匹配）');
      return const SyncOutcome(
          state: 'failed',
          error: 'e2ee_decrypt_mismatch');
    } catch (e) {
      // 解密失败等：不静默丢行——整轮失败，游标不动，下次重试
      await db.setMeta(kMetaLastError, 'E2EE 同步异常：$e');
      return SyncOutcome(state: 'failed', error: 'E2EE 同步异常：$e');
    } finally {
      await db.setMeta(kMetaLastAttempt, nowUtcIso());
    }
  }

  /// 推送排水（审查 CR-A2-001）：反复取脏行推到空；单批达上限时把该批次内
  /// **最大时间戳的全部同刻行**分批推完（按 uuid 排除已推），再推进本相游标
  /// ——旧实现“全局 LIMIT + 严格大于游标”会把同刻超限行永久跳过。
  /// 返回（本轮推送行数, 完整推完的最大时间戳）；异常向上抛（相位语义由调用方定）。
  Future<(int, String?)> _drainPush(Uri base, String token, String? since,
      List<String> tables, TableTokenCodec codec) async {
    var count = 0;
    var cursor = since;
    String? fullMax;
    for (var outer = 0; outer < 20; outer++) {
      final batch = await db.syncDao.dirtyCipherRows(cursor,
          tables: tables, groupCipher: _groupCipher);
      if (batch.isEmpty) return (count, fullMax);
      await _client.pushCipherRows(base, token, _toWireRows(batch, codec),
          keyId: masterKey.keyId);
      count += batch.length;
      final maxTs = _maxUpdatedAt(batch);
      if (maxTs == null) return (count, fullMax);
      // 排水：把 maxTs 的全部同刻行推完（同刻可超单批上限）
      final atMax = <String>{
        for (final r in batch)
          if (r['updated_at'] == maxTs) r['id'] as String,
      };
      var drained = false;
      for (var inner = 0; inner < 20; inner++) {
        final more = await db.syncDao.dirtyCipherRows(cursor,
            tables: tables,
            groupCipher: _groupCipher,
            atTs: maxTs,
            excludeUuids: atMax);
        if (more.isEmpty) {
          drained = true;
          break;
        }
        await _client.pushCipherRows(base, token, _toWireRows(more, codec),
            keyId: masterKey.keyId);
        count += more.length;
        atMax.addAll({for (final r in more) r['id'] as String});
      }
      if (!drained) return (count, fullMax); // 极端积压：游标停在上一个完整点
      fullMax = maxTs;
      cursor = maxTs;
    }
    return (count, fullMax);
  }

  static String? _maxUpdatedAt(List<Map<String, Object?>> rows) {
    String? max;
    for (final r in rows) {
      final u = r['updated_at'] as String;
      if (max == null || u.compareTo(max) > 0) max = u;
    }
    return max;
  }

  /// 预置行 uuid 全集（墓碑预置保护用，2026-10-01 三问批拍板A）：
  /// 默认账本 + 记账两级分类 + 物品分类——种子目录确定性 uuid，两端一致。
  /// 资产不可读（异常环境）返回 null=保护关闭（优雅降级，不阻断同步）。
  Set<String>? _presetUuidsCache;
  Future<Set<String>?> _presetUuids() async {
    final cached = _presetUuidsCache;
    if (cached != null) return cached;
    try {
      final cat = await loadSeedCatalog();
      return _presetUuidsCache = {
        cat.bookUuid,
        // categories 含一级+二级（fromJson 合并；二级 parent 非空）
        for (final c in cat.categories) c.uuid,
        for (final c in cat.itemCategories) c.uuid,
      };
    } catch (_) {
      return null;
    }
  }

  // ---------- L1 表名 token 化（2026-10-15 拍板·方案 privacy 文档 §二） ----------

  /// 构建编解码器：个人 DEK 派生 + 各所属组 GDEK 派生（组行 token 组内
  /// 一致）。DEK 必在（syncNowE2ee 前置 unlocked）；组未解锁（无 GDEK）
  /// 该组行 miss=真名直通（旧语义保守可读）。
  Future<TableTokenCodec> _buildTableCodec() async {
    final dek = masterKey.currentDek;
    final gdeks = <String, String>{};
    final ids = await (_myGroupIds?.call() ?? Future.value(const <String>[]));
    for (final gid in ids) {
      final hex = await _gdekHexOf?.call(gid);
      if (hex != null) gdeks[gid] = hex;
    }
    return TableTokenCodec.build(
        dek == null ? null : bytesToHex(dek), RowStoreTables.syncable, gdeks);
  }

  /// 首次迁移：本人+各组在服务器上的真名行 rename 为 token（幂等：from
  /// 无行=no-op；失败整轮失败下轮重试——不写标记防半态）。旧 server 无
  /// 此 API=整轮失败提示升级（多端同批升级为 L1 既定约束）。
  Future<void> _migrateTableNames(
      Uri base, String token, TableTokenCodec codec) async {
    if (await db.getMeta(kMetaTableTokenMigrated) == '1') return;
    await _client.renameTables(base, token, renames: codec.personalMap);
    for (final e in codec.groupMaps().entries) {
      await _client.renameTables(base, token,
          groupId: e.key, renames: e.value);
    }
    await db.setMeta(kMetaTableTokenMigrated, '1');
  }

  /// push 行集 wire 化（table→token；组行按 group_id 用组 token）
  List<Map<String, Object?>> _toWireRows(
      List<Map<String, Object?>> rows, TableTokenCodec codec) {
    return [
      for (final r in rows)
        {
          ...r,
          'table': codec.toWire(r['table'] as String,
              groupId: r['group_id'] as String?),
        },
    ];
  }

  /// 家庭共享（批4）：推送待发组墓碑（取消共享时产生，payload 已用 GDEK 封好）。
  /// 幂等：推送成功清空队列；失败保留，下轮重试（不阻断主同步）。
  /// CR-B1-006：与取消共享的 append 共用 `groupTombstoneLock`——推送期间
  /// 新入队墓碑不得被本方法的"整队列清空"吞掉。
  Future<void> _flushGroupTombstones(Uri base, String token) =>
      groupTombstoneLock.run(() => _flushGroupTombstonesLocked(base, token));

  Future<void> _flushGroupTombstonesLocked(Uri base, String token) async {
    final raw = await db.getMeta(kMetaGroupTombstones);
    if (raw == null || raw.isEmpty) return;
    List<Map<String, Object?>> rows;
    try {
      rows = [
        for (final e in jsonDecode(raw) as List) Map<String, Object?>.from(e as Map)
      ];
    } catch (_) {
      await db.setMeta(kMetaGroupTombstones, null); // 坏数据清除，避免永久卡住
      return;
    }
    if (rows.isEmpty) return;
    try {
      await _client.pushCipherRows(base, token, rows, keyId: masterKey.keyId);
      await db.setMeta(kMetaGroupTombstones, null);
    } on SyncApiException {
      // 保留队列下轮重试
    }
  }
}
