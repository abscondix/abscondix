/// 应急包编排服务（E2c）——配置端（原主侧）。
///
/// 编排链（拍板①⑥；2026-11-05 P3 切统一容器）：K_kit（裹 DEK 持久化，
/// 重打包复用同钥）→ PackagePacker（zip 三件套）→ KitCipher.sealBlobBytes
/// → 每联系人 wrapKitKey(领取码) → PUT /emergency/kit。
/// 本地状态（裹 DEK 存 meta，同云备份先例）：K_kit、联系人配置（含领取码
/// 明文——重装包重裹信封与领取材料展示都要它；DEK 不可用=无法重打包）。
// ignore_for_file: prefer_initializing_formals
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as c;
import 'package:drift/drift.dart' show Variable;
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:http/http.dart' as http;

import '../../core/config.dart';
import '../../core/crypto/hex.dart' show bytesToHex, hexToBytes;
import '../../core/crypto/kit_cipher.dart';
import '../../core/crypto/master_key.dart';
import '../../core/crypto/token_store.dart';
import '../../core/export/package_packer.dart';
import '../../data/app_db.dart';
import '../sync/meta_keys.dart';

/// HTTP 薄层（可注入测试）
class KitHttp {
  KitHttp({http.Client? client, this.serverBase, this.token = ''})
      : _client = client ?? http.Client();

  final http.Client _client;
  final String Function()? serverBase;
  final String token;

  Future<Map<String, Object?>> send(
      String method, String path, Map<String, Object?>? body) async {
    final base = (serverBase?.call() ?? '').replaceAll(RegExp(r'/+$'), '');
    final uri = Uri.parse('$base$path');
    final req = http.Request(method, uri)
      ..headers['x-sync-token'] = token;
    // content-type 只在有 body 时带——Fastify 对空 JSON body 的 DELETE 直接
    // 400（sync_client 同款坑实锚 2026-09-14；B7 验收②复发：删除失败根源）
    if (body != null) {
      req.headers['content-type'] = 'application/json';
      req.body = jsonEncode(body);
    }
    final res = await _client.send(req);
    final text = await res.stream.bytesToString();
    Object? decoded;
    try {
      decoded = jsonDecode(text);
    } catch (_) {
      decoded = null;
    }
    return {'status': res.statusCode, 'body': decoded};
  }
}

class KitContactConfig {
  // 2026-11-05 ⑭：tier（readonly|takeover）随档位概念废除——联系人=纯领取码槽
  KitContactConfig({required this.slot, required this.claimCode});
  final int slot;
  final String claimCode;

  Map<String, Object?> toJson() => {'slot': slot, 'code': claimCode};
  static KitContactConfig fromJson(Map<String, dynamic> j) => KitContactConfig(
      slot: j['slot'] as int, claimCode: j['code'] as String);
}

/// 保存后的领取材料（带外交付给联系人）。领取人视角只有两样：**领取链接**
/// （自动携带 kit_id+槽位，点开免输入）+ **领取码**（手输/粘贴）——
/// 槽位与应急包 ID 是主人侧概念，不从材料暴露（2026-10-03 B2 验收反馈②）。
/// [linkBase]=链接基地址（server 下发的 kit_claim_base→go 入口域；空回落
/// 客户端所配 sync 域——入口架构 2026-10-03，平移 abscondix.com 只换 flag）。
class KitClaimMaterial {
  KitClaimMaterial(
      {required this.claimPageUrl, required this.kitId, required this.slot, required this.claimCode});

  /// 领取页地址前缀（含路径——go 短路径或 sync 回落长路径）
  final String claimPageUrl;
  final String kitId;
  final int slot;
  final String claimCode;

  /// 领取链接（URL fragment 携带 k/s——fragment 不进 server 日志，隐私面更小）
  String get claimUrl => '$claimPageUrl#k=$kitId&s=$slot';

  /// 完整领取链接（含领取码 c=）——**仅用于主人当面出示的 QR**：
  /// 扫码=免一切输入直达领取（等待期与否决权仍在，安全性不降）；
  /// 复制/转发的文本走 [claimUrl]+独立码行（链接泄露单独不构成领取凭据）
  String get claimUrlWithCode => '$claimUrl&c=$claimCode';

  /// 领取材料文本已迁 l10n（审查 CR-B6-007）：service 不再硬编码模板——
  /// UI 侧经 `kit_text.dart` 的 [kitMaterialText] 生成（领取人语言随 App locale）。
}

/// 等待期解析（审查 CR-B6-013）：自定义输入框为空=用 chip 选择值；
/// 非数字/越界返回 null（调用方提示，不静默沿用旧值）。
int? resolveWaitDays(int chipDays, String customText) {
  final t = customText.trim();
  if (t.isEmpty) return chipDays;
  final n = int.tryParse(t);
  if (n == null || n < kitWaitDaysMin() || n > kitWaitDaysMax()) return null;
  return n;
}

class KitSaveResult {
  KitSaveResult({
    required this.ok,
    this.error,
    this.errorCode,
    this.errorParams = const {},
    this.materials = const [],
  });
  final bool ok;

  /// 动态异常原文（含底层错误详情）——无 [errorCode] 时兜底展示。
  final String? error;

  /// 静态校验错误码（AppException 注册表；UI 经 errorMessageOf 映射 l10n）。
  final String? errorCode;
  final Map<String, String> errorParams;
  final List<KitClaimMaterial> materials;
}

class KitService {
  KitService(this.db, this.masterKey,
      {KitHttp? http,
      TokenStore? tokenStore,
      DomainAttachmentsCollector? attachmentsCollector})
      : _http = http,
        _tokenStore = tokenStore,
        _attachmentsCollector = attachmentsCollector;

  final AppDb db;
  final MasterKeyService masterKey;
  final KitHttp? _http;
  final TokenStore? _tokenStore;

  /// 附件采集器（P3 统一容器）：provider 层注入（PhotoService 组装+限额）；
  /// null=纯数据包（测试/无照片场景）。
  final DomainAttachmentsCollector? _attachmentsCollector;

  static const _metaConfigs = 'kit_configs_wrapped'; // 多包列表（B5：含 kkit/含码联系人/覆盖域）
  // legacy 单包键（E2c 形态）——首读迁移进列表后清除
  static const _metaKKitLegacy = 'kit_kkit_wrapped';
  static const _metaConfigLegacy = 'kit_config_wrapped';

  Future<KitHttp> _client() async {
    final injected = _http;
    if (injected != null) return injected;
    final base = await db.getMeta(kMetaBaseUrl) ?? 'http://127.0.0.1:8787';
    return KitHttp(serverBase: () => base, token: await resolveToken());
  }

  /// 本地多包配置（宽松读：任何失败→空列表，供展示/重装入口判空）。
  /// 兼容：E2c 单包 meta 首读迁移为列表。
  /// 保存既有包必须走 [_loadConfigsOrThrow]（审查 CR-A1b-006）。
  Future<List<Map<String, dynamic>>> _loadConfigs() async {
    try {
      return await _loadConfigsOrThrow();
    } catch (_) {
      return const [];
    }
  }

  /// 严格读：密钥未锁定但读取/解密/解析失败一律**抛错**（归一 KitCipherException）。
  /// 审查 CR-A1b-006：保存既有包时必须能区分「无此包」与「读失败」——读失败
  /// 静默生成新 K_kit 会用新密钥覆盖已发出的包（联系人领取材料全部失效）。
  Future<List<Map<String, dynamic>>> _loadConfigsOrThrow() async {
    if (await masterKey.status() != MasterKeyStatus.unlocked) {
      throw KitCipherException('密钥未解锁，无法读取本地包配置');
    }
    try {
      final cipher = await masterKey.requireCipher();
      final stored = await db.getMeta(_metaConfigs);
      if (stored != null) {
        return ((await cipher.open(stored)) as List).cast<Map<String, dynamic>>();
      }
      // legacy 单包迁移
      final oldCfg = await db.getMeta(_metaConfigLegacy);
      if (oldCfg != null) {
        final cfg = (await cipher.open(oldCfg)) as Map<String, dynamic>;
        var kkitHex = '';
        final oldKKit = await db.getMeta(_metaKKitLegacy);
        if (oldKKit != null) {
          kkitHex = ((await cipher.open(oldKKit)) as Map)['kkit'] as String? ?? '';
        }
        final list = <Map<String, dynamic>>[
          {...cfg, 'kkit': kkitHex}
        ];
        await _storeConfigs(list);
        await db.setMeta(_metaConfigLegacy, null);
        await db.setMeta(_metaKKitLegacy, null);
        return list;
      }
      return const [];
    } catch (e) {
      if (e is KitCipherException) rethrow;
      throw KitCipherException('本地包配置读取失败，已拒绝覆盖（$e）');
    }
  }

  Future<void> _storeConfigs(List<Map<String, dynamic>> list) async {
    final cipher = await masterKey.requireCipher();
    await db.setMeta(_metaConfigs, await cipher.seal(list));
  }

  /// 取/生成指定包的 K_kit：
  /// - [kitId]==null → 新建包，生成新密钥；
  /// - [kitId]!=null → 必须命中本地配置；读取失败或配置缺失一律**抛错**，
  ///   绝不生成新密钥覆盖已发出的包（审查 CR-A1b-006：旧实现读失败=当作新包，
  ///   会用新 K_kit 覆盖 blob 与联系人信封，已交付的领取材料全部失效）。
  Future<Uint8List> _kitKeyOf(String? kitId) async {
    if (kitId == null) return KitCipher.newKitKey();
    final configs = await _loadConfigsOrThrow();
    for (final c in configs) {
      if (c['kit_id'] == kitId) {
        final hex = c['kkit'] as String?;
        if (hex != null && hex.isNotEmpty) return hexToBytes(hex);
      }
    }
    throw KitCipherException('本地配置缺少该包（kit=$kitId），已拒绝以新密钥覆盖已发包');
  }

  /// token 解析：TokenStore（平台安全存储——生产形态，meta 旧值已迁空）
  /// → meta 兜底（legacy/测试形态）→ 空串。**接线必传 tokenStore**
  /// （B2 验收实锚 2026-10-03：漏传=空 token 401「x-sync-token 缺失或不匹配」）
  @visibleForTesting
  Future<String> resolveToken() async =>
      await _tokenStore?.read() ?? await db.getMeta(kMetaToken) ?? '';

  Future<String> _requireBase() async =>
      (await db.getMeta(kMetaBaseUrl) ?? '').replaceAll(RegExp(r'/+$'), '');

  Future<void> _storeLocalConfig(Map<String, dynamic> cfg) async {
    // 多包列表按 kit_id upsert（B5）
    final list = [...await _loadConfigs()];
    final kitId = cfg['kit_id'] as String;
    list.removeWhere((c) => c['kit_id'] == kitId);
    list.add(cfg);
    await _storeConfigs(list);
  }

  // ---------- 配置/装包 ----------

  /// 装包保存（多包模型 B5：[kitId]=null 新建（POST），否则更新该包（PUT /:id））。
  Future<KitSaveResult> saveKit({
    String? kitId,
    required int waitDays,
    required Set<String> domains,
    List<String> vaultUuids = const [],
    String? note,
    required List<KitContactConfig> contacts,
  }) async {
    if (contacts.isEmpty || contacts.length > kKitContactsMax) {
      return KitSaveResult(ok: false,
          errorCode: 'kit_contacts_range',
          errorParams: {'max': '$kKitContactsMax'});
    }
    // CR-B6-002：槽位唯一性客户端先验——服务端 BAD_SLOTS 400 文案生硬且
    // 到场才发现（旧 UI「长度+1」在删中间槽后必然复用重复）
    if (contacts.map((c) => c.slot).toSet().length != contacts.length) {
      return KitSaveResult(ok: false, errorCode: 'kit_slot_duplicate');
    }
    try {
      final kKit = await _kitKeyOf(kitId);
      // 统一容器（P3）：附件经注入的采集器提取（照片/视频/录音/文档同管线，
      /// 限额在采集器侧）——repack 同链路自动保留附件（旧 v2 页级采集会丢）
      final packer = PackagePacker(db);
      final collected = _attachmentsCollector == null
          ? (files: const <PackFileInput>[], truncated: false)
          : await _attachmentsCollector(domains);
      final manifest = await packer.composeManifest(
          domains: domains,
          vaultUuids: vaultUuids,
          note: note,
          mode: PackMode.full,
          files: collected.files);
      final blob =
          await KitCipher.sealBlobBytes(packer.packZip(manifest, collected.files), kKit);
      final blobB64 = base64Encode(blob);

      final contactsPayload = <Map<String, Object?>>[];
      for (final c in contacts) {
        contactsPayload.add({
          'slot': c.slot,
          'envelope': await KitCipher.wrapKitKey(kKit, c.claimCode),
          'code_verifier': KitCipher.claimVerifier(c.claimCode),
        });
      }
      final client = await _client();
      // 多包模型（B5）：无 kitId=新建 POST，有=更新该包 PUT /:id
      final res = await client.send(
          kitId == null ? 'POST' : 'PUT',
          kitId == null ? '/emergency/kit' : '/emergency/kit/$kitId',
          {
            'wait_days': waitDays,
            'blob_b64': blobB64,
            'blob_sha256': KitSha256.of(blobB64),
            'contacts': contactsPayload,
          });
      final status = res['status'] as int;
      final body = res['body'];
      if (status != 200) {
        final msg = (body as Map?)?['error']?['message'] ?? 'HTTP $status';
        return KitSaveResult(ok: false, error: msg as String);
      }
      final savedKitId = (body as Map)['kit_id'] as String;

      // 本地配置（列表 upsert；含 kkit 与领取码——重装包与材料展示用）
      try {
        await _storeLocalConfig({
          'kit_id': savedKitId,
          'wait_days': waitDays,
          'domains': domains.toList(),
          'vault_uuids': vaultUuids,
          'note': note,
          'contacts': contacts.map((c) => c.toJson()).toList(),
          'kkit': bytesToHex(kKit),
          'packed_at': DateTime.now().toUtc().toIso8601String(),
        });
      } catch (e) {
        // CR-B6-006：本地材料写失败≠网络失败——新建路径补偿删除服务器包
        // （避免用户重试再 POST 生成重复包/重复材料），错误文案指向真实原因
        var cleaned = false;
        if (kitId == null) {
          try {
            await client.send('DELETE', '/emergency/kit/$savedKitId', null);
            cleaned = true;
          } catch (_) {/* 补偿失败：文案中说明需人工检查 */}
        }
        return KitSaveResult(
            ok: false,
            error: kitId == null
                ? (cleaned
                    ? '本地材料保存失败（已撤销本次创建，请重试）：$e'
                    : '本地材料保存失败，且服务器包未撤销（请检查管理页）：$e')
                : '本地材料保存失败（服务器已更新，请重新保存本地材料）：$e');
      }

      final linkBase = await claimUrlBase();
      return KitSaveResult(
          ok: true,
          materials: contacts
              .map((c) => KitClaimMaterial(
                  claimPageUrl: linkBase, kitId: savedKitId, slot: c.slot, claimCode: c.claimCode))
              .toList());
    } on KitCipherException catch (e) {
      return KitSaveResult(ok: false, error: e.message);
    } catch (e) {
      return KitSaveResult(ok: false, error: '网络或服务不可用：$e');
    }
  }

  /// 重新装包（[kitId]=null 重装**所有**本地已配置包；指定=重装该包）
  Future<KitSaveResult> repack([String? kitId]) async {
    final configs = await _loadConfigs();
    if (configs.isEmpty) {
      return KitSaveResult(ok: false, errorCode: 'kit_config_unavailable');
    }
    KitSaveResult lastErr = KitSaveResult(ok: true);
    for (final cfg in configs) {
      if (kitId != null && cfg['kit_id'] != kitId) continue;
      final contacts = (cfg['contacts'] as List)
          .map((c) => KitContactConfig.fromJson(c as Map<String, dynamic>))
          .toList();
      final r = await saveKit(
        kitId: cfg['kit_id'] as String?,
        waitDays: cfg['wait_days'] as int,
        domains: {...(cfg['domains'] as List).cast<String>()},
        vaultUuids: (cfg['vault_uuids'] as List?)?.cast<String>() ?? const [],
        note: cfg['note'] as String?,
        contacts: contacts,
      );
      if (!r.ok) lastErr = r;
    }
    return lastErr;
  }

  /// 材料链接的**领取页地址前缀**（含路径）：server 下发 console flag
  /// `kit_claim_base`（go 入口域→`.../claim` 短路径，apk_url 同构先例）；
  /// 未配置/不可达=回落客户端所配 sync 域长路径 `/emergency/claim`。
  /// 【域名平移】abscondix.com 迁移只改这一个 flag → 材料链接全体切 www.abscondix.com
  Future<String> claimUrlBase() async {
    try {
      final res = await (await _client()).send('GET', '/emergency/kit', null);
      if ((res['status'] as int) == 200) {
        final claimBase = (res['body'] as Map?)?['claim_base'] as String?;
        if (claimBase != null && claimBase.isNotEmpty) {
          return '${claimBase.replaceAll(RegExp(r'/+$'), '')}${kitClaimPathShort()}';
        }
      }
    } catch (_) {/* 回落 */}
    return '${await _requireBase()}${kitClaimPathFallback()}';
  }

  // ---------- 查询/请求管理 ----------

  /// server 侧包列表（多包模型 B5）：[{kit_id, wait_days, blob_size, updated_at,
  /// contacts:[{slot}], requests:[...]}]；null=网络失败
  Future<List<Map<String, dynamic>>?> fetchKits() async {
    final res = await (await _client()).send('GET', '/emergency/kit', null);
    if ((res['status'] as int) != 200) return null;
    final body = res['body'] as Map<String, dynamic>;
    return (body['kits'] as List).cast<Map<String, dynamic>>();
  }

  Future<bool> vetoRequest(int requestId) async {
    try {
      final res = await (await _client())
          .send('POST', '/emergency/request/$requestId/veto', {});
      return (res['status'] as int) == 200;
    } catch (_) {
      // CR-B6-003：网络异常归一为 false（UI 已按 ok=false 出失败提示，
      // 旧实现异常逃逸=点击无反应且列表不刷新）
      return false;
    }
  }

  /// 删除指定包（server 连带清理 + 本地配置列表移除该条）
  Future<bool> deleteKit(String kitId) async {
    final res = await (await _client()).send('DELETE', '/emergency/kit/$kitId', null);
    if ((res['status'] as int) != 200) return false;
    final list = [...await _loadConfigs()];
    list.removeWhere((c) => c['kit_id'] == kitId);
    await _storeConfigs(list);
    return true;
  }

  // ---------- 自动重打包（E2d：变更检测 + 7 天兜底） ----------

  /// 自动重打包入口（home_shell 钩子；静默失败——新鲜度优化不是承诺）。
  /// 多包模型：逐包检查（每包自己的 packed_at 与覆盖面）。
  Future<void> maybeRepack() async {
    try {
      final configs = await _loadConfigs();
      if (configs.isEmpty) return;
      final now = DateTime.now().toUtc();
      for (final cfg in configs) {
        final packedAt = cfg['packed_at'] as String?;
        if (packedAt != null) {
          final p = DateTime.tryParse(packedAt);
          if (p != null) {
            final withinPeriod = now.difference(p).inDays < kKitRepackIntervalDays;
            final changed = await _coveredDataNewerThan(p, cfg);
            if (withinPeriod && !changed) continue;
          }
        }
        await repack(cfg['kit_id'] as String?);
      }
    } catch (_) {
      // 网络不可用/密钥锁定等：下次钩子再试
    }
  }

  /// 覆盖表的数据是否有晚于 [t] 的更新（SQL MAX，不整表扫解密）
  Future<bool> _coveredDataNewerThan(DateTime t, Map<String, dynamic> cfg) async {
    final tables = <String>{};
    for (final d in (cfg['domains'] as List? ?? []).cast<String>()) {
      tables.addAll(PackageDomains.tables[d] ?? const <String>[]);
    }
    // 结构数据随包（P4：kit_files 随包文件也在内）——变更同样触发重打包
    tables.addAll(PackageDomains.structureTables);
    if ((cfg['vault_uuids'] as List? ?? const []).isNotEmpty) {
      tables.add('vault_entries');
    }
    for (final tbl in tables) {
      // 单表化：业务表是 records 的路由名（table 列），物理表唯 records
      // （表名来自 PackageDomains 常量表，非用户输入——无注入面）。
      // 不滤 deleted：软删也是内容变化（B4 实锚 2026-10-03——物品删除后
      // 包不更新：deleted=0 过滤把软删行的 updated_at 变化排除了）
      final rows = await db.customSelect(
        'SELECT MAX(updated_at) AS m FROM records WHERE "table" = ?',
        variables: [Variable.withString(tbl)],
      ).get();
      final m = rows.first.data['m'] as String?;
      final parsed = m == null ? null : DateTime.tryParse(m);
      if (parsed != null && parsed.isAfter(t)) {
        return true;
      }
    }
    return false;
  }

  /// 领取材料（多包：所有本地配置包×联系人；密钥锁定=空）
  Future<List<KitClaimMaterial>> claimMaterials() async {
    final configs = await _loadConfigs();
    if (configs.isEmpty) return const [];
    final linkBase = await claimUrlBase();
    return configs
        .expand((cfg) => (cfg['contacts'] as List)
            .map((c) => KitContactConfig.fromJson(c as Map<String, dynamic>))
            .map((c) => KitClaimMaterial(
                claimPageUrl: linkBase,
                kitId: cfg['kit_id'] as String,
                slot: c.slot,
                claimCode: c.claimCode)))
        .toList();
  }

  /// 本地配置（[kitId]=null 取第一个；UI 回填用；密钥锁定=null）
  Future<Map<String, dynamic>?> localConfigOf(String? kitId) async {
    final configs = await _loadConfigs();
    if (configs.isEmpty) return null;
    if (kitId == null) return configs.first;
    for (final c in configs) {
      if (c['kit_id'] == kitId) return c;
    }
    return null;
  }

  /// 本地全部配置（列表 UI/自动重打包用）
  Future<List<Map<String, dynamic>>> localConfigs() => _loadConfigs();

}

class KitSha256 {
  /// 与 server `createHash('sha256').update(s,'utf8')` 严格同义
  static String of(String s) =>
      c.sha256.convert(utf8.encode(s)).toString();
}
