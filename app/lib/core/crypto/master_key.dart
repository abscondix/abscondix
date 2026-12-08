/// 主密钥体系：DEK/KEK 分离，口令只用于解包。
///
/// - DEK（256bit 随机）加密业务字段；明文形态永不出端、永不上传。
/// - KEK = Argon2id(主口令, salt, 参数)，唯一职责解包 DEK。
/// - 信封 `{v, alg, salt, kdf:{m,t,p}, nonce, ct}` 存端上 vault；wrapped_DEK
///   同构上传 server key_envelopes（新设备口令解包用）。
/// - 改口令=新 KEK 重包裹 DEK（O(1)，不重加密任何业务数据）。
///
/// 密钥生命周期（H1 重构 2026-09-06，无解锁仪式）：口令只出现在密钥事件
/// （初次配置 E2EE / 新设备加入 / 备份恢复 / 修改口令）；解包出的 DEK 常驻
/// 本机 secure storage，App 启动自动载入——此后同步/备份零额外点击。
/// App 内无锁定 UI；进程结束时内存副本自然消亡，不做手动清理仪式。
library;

import 'dart:convert';
import 'web_dbk.dart' show webDbkOnUnlocked;
import 'hex.dart';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' show sha256;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:cryptography/cryptography.dart';
import 'package:cryptography/helpers.dart' show randomBytes;

import '../config.dart';
import '../errors.dart';
import 'bip39.dart';
import 'field_cipher.dart';
import 'group_identity.dart';
import 'kdf.dart';
import 'kdf_bounds.dart';
import 'kdf_native.dart' if (dart.library.js_interop) 'kdf_web.dart'
    as kdfimpl;
import 'key_vault.dart';
import '../../core/diag_log.dart' show diagLog;

class MasterKeyException extends DomainException {
  MasterKeyException(super.message, {super.code});
}

/// 主密钥状态：未设置 / 密钥可用（DEK 在内存或本机缓存）/ 密钥待恢复（信封在但 DEK 不可用——需密钥事件）
enum MasterKeyStatus { notSet, unlocked, locked }

class MasterKeyService {
  /// [argon2Memory]/[argon2Iters]/[argon2Par] 生产用 config 默认（64MiB/3/1），
  /// 测试可注入轻参数提速；信封内记录实际参数，解包按信封参数重放。
  MasterKeyService(
    this._vault, {
    int? argon2Memory,
    int? argon2Iters,
    int? argon2Par,
  })  : _m = argon2Memory ?? kArgon2MemoryKiB,
        _t = argon2Iters ?? kArgon2Iterations,
        _p = argon2Par ?? kArgon2Parallelism;

  static const _dekVaultKey = 'dek_envelope';

  /// 恢复码信封（第二信封；2026-10-20）：用 12 词 BIP39 恢复码独立包裹 DEK。
  /// 与口令信封同存本机 vault；server 侧按 kind='recovery' 另存一份。
  static const _recoveryVaultKey = 'dek_recovery_envelope';

  /// DEK 常驻缓存键（密钥事件解包后落盘，此后同步/备份零额外点击）。
  static const _dekCacheKey = 'dek_cache';

  final KeyVault _vault;
  final int _m;
  final int _t;
  final int _p;
  final AesGcm _aes = AesGcm.with256bits();

  Uint8List? _dek;
  String? _envelopeJson;
  FieldCipher? _cipherCache;

  Future<String?> _storedEnvelope() => _vault.read(_dekVaultKey);

  Future<void> _writeCache() async {
    final dek = _dek;
    if (dek == null) return;
    // 2026-12-06 密码学深审修复（高危）：web 端 vault=localStorage（明文、
    // XSS/同源脚本/本地取证可读）——DEK 持久化其中使 at-rest gate 形同
    // 虚设（自动恢复路径在用户输口令前放行 gate）。改为 web 端不持久化
    // dek_cache：DEK 会话内存态，冷启动走口令/恢复码解锁——gate 真正生效。
    // 原生端（Keystore/Keychain 硬件级）不受影响，照常缓存。
    if (kIsWeb) return;
    await _vault.save(_dekCacheKey, bytesToHex(dek));
  }

  /// 启动/取用时自动载入：vault 缓存存在 → DEK 进内存（无口令，非密钥事件）
  /// （web 端不落缓存——见 _writeCache 批注，冷启动恒走口令解锁）
  Future<void> _loadCachedDek() async {
    if (_dek != null) return;
    if (kIsWeb) return;
    final cached = await _vault.read(_dekCacheKey);
    if (cached == null || cached.length != kDekBytes * 2) return;
    try {
      _dek = hexToBytes(cached);
    } on FormatException {
      // 审查 CR-A1a-018：缓存损坏（长度对但非法 hex）忽略之，走口令解锁路径
      return;
    }
    _envelopeJson ??= await _storedEnvelope();
    _cipherCache = null;
    // Web at-rest gate（2026-10-23 family F3.1 根修）：DEK 自动恢复路径原先
    // 无钩子——刷新后 gate 永挂（连接打不开=密文域空+锁门又不出现（status
    // =unlocked））；所有 DEK 就绪点统一放行（io/明文库 no-op，幂等）。
    await webDbkOnUnlocked(_dek!);
  }

  /// 上锁（2026-09-11 退出登录）：清内存 DEK+vault 缓存——密文域完全锁死
  /// （便捷模式缓存失效；下次访问需再输主口令 unlock）
  Future<void> lock() async {
    _dek = null;
    _cipherCache = null;
    await _vault.delete(_dekCacheKey);
    await _notifyKeyStateChanged();
  }

  /// 密钥状态变化钩子（2026-12-05 屏幕冻结根修）：unlock/unlockWithDek/
  /// adopt/forget/lock 后逐个回调。背景：锁定/解锁改变密文行**可见性**
  /// （RowStore._parse 的 null 分支），但**不写任何表**——drift watch 只在
  /// 表写入时重发，导致解锁后 UI 数据流冻结在锁定态快照（真机实锚：
  /// 解锁后只显示部分数据、立即同步无反应、杀进程重启才全量——库里
  /// 行始终完整）。RowStore 挂接本钩子，状态变化即手动触发 records 表
  /// 失效通知，全部数据流立即重查重发。
  final _onKeyStateChanged = <Future<void> Function()>[];

  /// 注册状态变化回调（幂等追加；RowStore 构造时自动挂接）
  void addOnKeyStateChanged(Future<void> Function() cb) =>
      _onKeyStateChanged.add(cb);

  Future<void> _notifyKeyStateChanged() async {
    if (_onKeyStateChanged.isEmpty) return;
    for (final cb in List.of(_onKeyStateChanged)) {
      try {
        await cb();
      } catch (e) {
        diagLog.w('master-key', '状态钩子回调失败（不阻断）: $e');
      }
    }
  }

  /// 当前会话 DEK（只读暴露——生物识别启用时装入 vault 用；null=未解锁）。
  /// DEK 永不出端（vault 即其家，与 _writeCache 同边界）。
  Uint8List? get currentDek => _dek;

  /// 当前信封原文（非秘密；服务器登记/比对 key_id 时需要）。
  String? get envelopeJson => _envelopeJson;

  /// 密钥指纹（SHA-256(DEK) hex，公开非秘密）：用于确认“本机与服务器同一把
  /// DEK”。2026-10-20 多 DEK 事故根修——单账号只允许一个 key_id。
  String get keyId {
    final dek = _dek;
    if (dek == null) {
      throw MasterKeyException('密钥未解锁', code: 'mk_locked');
    }
    return bytesToHex(sha256.convert(dek).bytes);
  }

  /// DEK 直接解锁（生物识别 v2 路径，2026-10-14）：vault 取回的 DEK 跳过
  /// Argon2id——本地 vault 快捷路径不承担离线暴力破解防御成本（那是口令
  /// 路径的职责，KDF 参数不变）。信任级与 [_loadCachedDek] 同（vault 完整性
  /// +长度校验）；信封必须在（状态完整——hasLocalEnvelope 逃生口判定依赖）。
  /// 附带收益：DEK 不随改口令变化 → 生物识别凭据永不因改口令失效。
  Future<bool> unlockWithDek(Uint8List dek) async {
    if (dek.length != kDekBytes) return false;
    final envelope = _envelopeJson ?? await _storedEnvelope();
    if (envelope == null) return false;
    await _adopt(dek, envelope);
    await webDbkOnUnlocked(dek); // gate 放行（同 _loadCachedDek 批注）
    return true;
  }

  /// 全忘（清空本机数据/注销后出厂态）：DEK+信封+缓存全清——旧账号 E2EE
  /// 状态彻底抹除。lock() 保留信封（退出登录语义：本地密文仍可经口令恢复），
  /// 两者不可混用——wipe 后若只 lock，新账号 enable() 会被 isConfigured
  /// 防呆拦截（e2e S5 实锚：wipe→注册新号 enable 静默失败、无成功弹层）。
  Future<void> forget() async {
    _dek = null;
    _envelopeJson = null;
    _cipherCache = null;
    await _vault.delete(_dekCacheKey);
    await _vault.delete(_dekVaultKey);
    await _vault.delete(_recoveryVaultKey);
    await _notifyKeyStateChanged();
  }

  Future<MasterKeyStatus> status() async {
    final env = _envelopeJson ?? await _storedEnvelope();
    if (env == null) return MasterKeyStatus.notSet;
    if (_dek == null) await _loadCachedDek();
    return _dek == null ? MasterKeyStatus.locked : MasterKeyStatus.unlocked;
  }

  /// 本地信封是否存在（锁定门逃生口判定：在=口令本地可解；不在须服务器信封）
  Future<bool> get hasLocalEnvelope async =>
      (await _storedEnvelope()) != null || _dek != null;

  /// 是否已设置主口令（信封在 vault 或内存）
  Future<bool> get isConfigured async =>
      _envelopeJson != null || await _storedEnvelope() != null;

  /// 设置主口令（首次）：生成 DEK → 信封存 vault → 解锁。
  /// 返回信封 JSON（供上传 server key_envelopes）。
  Future<String> setup(String passphrase) async {
    if (await isConfigured) {
      throw MasterKeyException('主口令已设置（改口令请用 changePassphrase）', code: 'mk_pass_set');
    }
    _checkPassphrase(passphrase);
    // 旧账号残留的恢复信封不得带入新账号（forget 已清；此处防御）
    await _vault.delete(_recoveryVaultKey);
    final dek = randomBytes(kDekBytes);
    final envelope = await _wrap(dek, passphrase);
    await _vault.save(_dekVaultKey, envelope);
    await _adopt(dek, envelope);
    return envelope;
  }

  /// 新启用 E2EE（2026-10-20 恢复码批）：同一 DEK 生成口令信封 + 恢复信封。
  /// 返回恢复码明文**一次**（UI 展示）；调用方负责上传两个信封。
  /// [mnemonic] 仅测试注入；正常走 BIP39 生成。
  Future<({String passphraseEnvelope, String recoveryEnvelope, String mnemonic, String lang})>
      setupWithRecovery(String passphrase,
          {String lang = 'en', String? mnemonic}) async {
    if (await isConfigured) {
      throw MasterKeyException('主口令已设置（改口令请用 changePassphrase）',
          code: 'mk_pass_set');
    }
    _checkPassphrase(passphrase);
    final code = mnemonic ?? await Bip39.generate(lang: lang);
    final canonical = await Bip39.normalize(code, lang: lang);
    final dek = randomBytes(kDekBytes);
    final passphraseEnvelope = await _wrap(dek, passphrase);
    final recoveryEnvelope = await _wrap(dek, canonical, lang: lang);
    await _vault.save(_dekVaultKey, passphraseEnvelope);
    await _vault.save(_recoveryVaultKey, recoveryEnvelope);
    await _adopt(dek, passphraseEnvelope);
    return (
      passphraseEnvelope: passphraseEnvelope,
      recoveryEnvelope: recoveryEnvelope,
      mnemonic: canonical,
      lang: lang,
    );
  }

  /// 口令解包本地信封（密钥事件：备份恢复 / 密钥待恢复时的口令验证）。
  /// 返回信封（供上传校验）。非日常仪式——配置完成后不再需要。
  Future<String> unlock(String passphrase) async {
    final envelope = _envelopeJson ?? await _storedEnvelope();
    if (envelope == null) {
      throw MasterKeyException('尚未设置主口令', code: 'mk_pass_unset');
    }
    final dek = await _unwrap(envelope, passphrase);
    _adopt(dek, envelope);
    return envelope;
  }

  /// 新设备/重装恢复：用 server 上的信封 + 口令解包，成功后存本机 vault。
  /// [expectedKeyId] 非空时必须与解出的 DEK 指纹一致——服务器登记了密钥身份，
  /// 但信封内容仍可能被错误覆盖；客户端解包后二次校验（2026-10-20 根修）。
  Future<String> adoptEnvelope(String envelopeJson, String passphrase,
      {String? expectedKeyId}) async {
    final dek = await _unwrap(envelopeJson, passphrase); // 口令错即抛
    if (expectedKeyId != null && expectedKeyId.isNotEmpty) {
      final actual = bytesToHex(sha256.convert(dek).bytes);
      if (actual != expectedKeyId) {
        throw MasterKeyException(
          '服务器密钥指纹与信封内容不一致（信封可能被错误覆盖），已拒绝采用',
          code: 'mk_key_mismatch',
        );
      }
    }
    await _vault.save(_dekVaultKey, envelopeJson);
    await _adopt(dek, envelopeJson);
    return envelopeJson;
  }

  /// 改口令：验证旧口令 → 新 KEK 重包裹（O(1)，不重加密业务数据）→ 更新 vault。
  /// 返回新信封（供上传 server）。
  Future<String> changePassphrase(String oldPassphrase, String newPassphrase) async {
    final envelope = _envelopeJson ?? await _storedEnvelope();
    if (envelope == null) {
      throw MasterKeyException('尚未设置主口令', code: 'mk_pass_unset');
    }
    _checkPassphrase(newPassphrase);
    final dek = await _unwrap(envelope, oldPassphrase);
    final newEnvelope = await _wrap(dek, newPassphrase);
    await _vault.save(_dekVaultKey, newEnvelope);
    _envelopeJson = newEnvelope;
    return newEnvelope;
  }

  /// 本地恢复信封（未生成返回 null）。
  Future<String?> get recoveryEnvelope => _vault.read(_recoveryVaultKey);

  Future<bool> get hasRecoveryEnvelope async =>
      (await _vault.read(_recoveryVaultKey)) != null;

  /// 保存 server 下发的恢复信封（新设备登录/口令恢复后状态展示用）。
  /// 只做结构校验；解包仍由 [recoverWithCode] 负责。
  Future<void> storeRecoveryEnvelope(String envelopeJson) async {
    final env = jsonDecode(envelopeJson);
    if (env is! Map ||
        env['salt'] is! String ||
        env['nonce'] is! String ||
        env['ct'] is! String) {
      throw MasterKeyException('恢复信封结构不符');
    }
    await _vault.save(_recoveryVaultKey, envelopeJson);
  }

  /// 用恢复码恢复（2026-10-20）：校验 12 词 → 解 DEK → 新口令重包裹。
  /// [recoveryEnvelope] 通常来自 server（kind='recovery'）；返回新口令信封。
  Future<String> recoverWithCode({
    required String recoveryEnvelope,
    required String mnemonic,
    required String newPassphrase,
    String? lang,
  }) async {
    _checkPassphrase(newPassphrase);
    final env = jsonDecode(recoveryEnvelope) as Map<String, dynamic>;
    final codeLang =
        lang ?? (env['lang'] as String?) ?? Bip39.detectLanguage(mnemonic);
    // 错误来源区分（2026-10-22 用户验收批）：词表外/数量错（Bip39Exception）
    // 与信封解包失败（词合法但与生成时不一致）统一提示「恢复码不正确」——
    // 此处调用者输入的只有恢复码，混淆成「口令不正确」会误导用户去检查
    // 一个不存在的输入项。区分提示无安全损失（攻击者自知输入的是什么）。
    final String canonical;
    final Uint8List dek;
    try {
      canonical = await Bip39.normalize(mnemonic, lang: codeLang);
      dek = await _unwrap(recoveryEnvelope, canonical);
    } on Bip39Exception {
      throw MasterKeyException('恢复码不正确（应为生成时展示的 12 个词）');
    } on MasterKeyException {
      throw MasterKeyException('恢复码不正确（与生成时不一致，请核对抄录）');
    }
    final passphraseEnvelope = await _wrap(dek, newPassphrase);
    await _vault.save(_recoveryVaultKey, recoveryEnvelope);
    await _vault.save(_dekVaultKey, passphraseEnvelope);
    await _adopt(dek, passphraseEnvelope);
    return passphraseEnvelope;
  }

  /// 验主口令后重生成恢复码；旧恢复信封被覆盖（旧码立即失效）。
  /// [mnemonic] 仅测试注入；正常走 BIP39 生成。
  Future<({String recoveryEnvelope, String mnemonic, String lang})>
      regenerateRecoveryCode(String passphrase,
          {String lang = 'en', String? mnemonic}) async {
    await unlock(passphrase);
    final dek = _dek;
    if (dek == null) {
      throw MasterKeyException('密钥不可用，请恢复密钥', code: 'mk_unavailable');
    }
    final code = mnemonic ?? await Bip39.generate(lang: lang);
    final canonical = await Bip39.normalize(code, lang: lang);
    final recoveryEnvelope = await _wrap(dek, canonical, lang: lang);
    await _vault.save(_recoveryVaultKey, recoveryEnvelope);
    return (
      recoveryEnvelope: recoveryEnvelope,
      mnemonic: canonical,
      lang: lang,
    );
  }

  /// 当前会话加密器（DEK 不可用时先尝试 vault 缓存自动载入）
  Future<FieldCipher> requireCipher() async {
    if (_dek == null) await _loadCachedDek();
    final dek = _dek;
    if (dek == null) {
      throw MasterKeyException('密钥不可用，请恢复密钥', code: 'mk_unavailable');
    }
    return _cipherCache ??= await FieldCipher.fromDekBytes(dek);
  }

  /// 家庭共享 V2：由 DEK 派生成员身份密钥对（X25519；私钥不落盘）。
  /// 同一用户各设备 DEK 一致 → 同一身份；换 DEK=身份重置（与旧密文不可读同边界）。
  Future<GroupIdentity> requireIdentity() async {
    if (_dek == null) await _loadCachedDek();
    final dek = _dek;
    if (dek == null) {
      throw MasterKeyException('密钥不可用，请恢复密钥', code: 'mk_unavailable');
    }
    return GroupIdentity.fromDek(dek);
  }

  Future<void> _adopt(Uint8List dek, String envelope) async {
    _dek = dek;
    _envelopeJson = envelope;
    _cipherCache = null;
    await _writeCache(); // DEK 落盘 vault（此后同步/备份零额外点击）
    await _notifyKeyStateChanged();
  }

  // ---------- 信封编解码 ----------

  Future<String> _wrap(Uint8List dek, String passphrase, {String? lang}) async {
    final salt = randomBytes(16);
    final kek = SecretKey(await _kdf.deriveKeyBytes(
        utf8.encode(passphrase), salt,
        m: _m, t: _t, p: _p));
    final nonce = _aes.newNonce();
    final box = await _aes.encrypt(dek, secretKey: kek, nonce: nonce);
    return jsonEncode({
      'v': kKeyEnvelopeV1,
      'alg': 'argon2id+aes-256-gcm',
      'salt': bytesToHex(salt),
      'kdf': {'m': _m, 't': _t, 'p': _p},
      'nonce': bytesToHex(nonce),
      'ct': bytesToHex(box.cipherText + box.mac.bytes),
      'lang': ?lang,
    });
  }

  Future<Uint8List> _unwrap(String envelopeJson, String passphrase) async {
    try {
      final env = jsonDecode(envelopeJson) as Map<String, dynamic>;
      // 审查 CR-A1a-012：信封版本显式校验——未知版本 fail-closed（防降级误解析）
      if (env['v'] != kKeyEnvelopeV1) {
        throw MasterKeyException('密钥信封版本不支持');
      }
      final kdf = env['kdf'] as Map<String, dynamic>;
      // 审查 CR-A1a-004：KDF 参数越界 fail-closed（恶意信封致巨型分配）
      final m = kdf['m'];
      final t = kdf['t'];
      final p = kdf['p'];
      final saltHex = env['salt'];
      final nonceHex = env['nonce'];
      final ctHex = env['ct'];
      // 审查 CR-A1a-003：字段定长与十六进制校验——截断/畸形不得抛裸 RangeError
      if (m is! int || t is! int || p is! int || !kdfBoundsOk(m, t, p)) {
        throw MasterKeyException('密钥信封 KDF 参数越界');
      }
      if (saltHex is! String ||
          saltHex.length != 32 ||
          nonceHex is! String ||
          nonceHex.length != 24 ||
          ctHex is! String ||
          ctHex.length != kDekBytes * 2 + 32) { // 2026-12-06 深审收紧：恒 48B（32 数据+16 tag）；原 <32 过松
        throw MasterKeyException('密钥信封字段长度不符');
      }
      final kek = SecretKey(await _kdf.deriveKeyBytes(
          utf8.encode(passphrase),
          hexToBytes(saltHex),
          m: m,
          t: t,
          p: p));
      final raw = hexToBytes(ctHex);
      const macLen = 16;
      final clear = await _aes.decrypt(
        SecretBox(
          raw.sublist(0, raw.length - macLen),
          nonce: hexToBytes(nonceHex),
          mac: Mac(raw.sublist(raw.length - macLen)),
        ),
        secretKey: kek,
      );
      return Uint8List.fromList(clear);
    } on MasterKeyException {
      rethrow;
    } on SecretBoxAuthenticationError {
      throw MasterKeyException('口令不正确');
    } on FormatException catch (e) {
      throw MasterKeyException('密钥信封损坏：${e.message}');
    } on TypeError catch (e) {
      throw MasterKeyException('密钥信封结构不符：$e');
    } on RangeError catch (e) {
      // 兜底：任何越界都归一为信封损坏（不再裸抛 Error）
      throw MasterKeyException('密钥信封损坏：$e');
    }
  }

  /// KDF 引擎（三端条件实现：web=WASM 加速+纯Dart兜底，原生=纯Dart AOT；字节级一致）
  final KdfEngine _kdf = kdfimpl.createKdfEngine();

  void _checkPassphrase(String p) {
    if (p.length < 8) {
      throw MasterKeyException('口令至少 8 个字符');
    }
  }

}
