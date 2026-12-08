/// C2 云加密备份（云备份）：
/// 本地库 JSON **整库**快照（全六域：记账/物品/账户/日程/健康/保险库——
/// 审查 CR-A1b-004）→ E2EE 整体加密（DEK，AES-256-GCM）→ 上传 server
/// 密文 blob；恢复=下载 → 解密 → JsonRestore 合并。
///
/// - server 只见密文；完整性靠 AEAD tag（解密失败=损坏）
/// - 保留策略 server 端执行（新→旧 N 份，env BACKUP_KEEP 默认 3）
/// - 配额联动（S3.1）：上传前 check 已用+新增；超限返回 quota 撞墙结果，
///   由 UI 内联触达——**恢复永不限配额**
///   （隐私本体不进付费墙，red_line_test 精神）
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../crypto/master_key.dart';
import '../crypto/token_store.dart';
import '../entitlement/entitlement.dart';
import '../errors.dart';
import '../time.dart';
import '../../data/app_db.dart';
import '../export/exporter.dart';
import '../export/outlet.dart' show ExportDomain;
import '../../features/import/json_restore.dart';
import 'backup_cipher.dart';
import '../../features/sync/meta_keys.dart';

class BackupVersion {
  const BackupVersion({required this.id, required this.sizeBytes, required this.uploadedAt});

  final String id;
  final int sizeBytes;
  final String uploadedAt;
}

class BackupUploadResult {
  const BackupUploadResult({
    required this.ok,
    this.sizeBytes = 0,
    this.pruned = 0,
    this.quota,
    this.error,
  });

  final bool ok;
  final int sizeBytes;
  final int pruned;

  /// 非空=配额撞墙（升级触达依据）
  final QuotaCheck? quota;
  final String? error;
}

class CloudBackupException extends DomainException {
  const CloudBackupException(super.message, {super.code});
}

/// 云备份服务：编排 加密/上传/配额/恢复；HTTP 细节在 [CloudBackupHttp]。
class CloudBackupService {
  CloudBackupService(
    this.db,
    this.masterKey, {
    CloudBackupHttp? http,
    TokenStore? tokenStore,
  })
      // ignore: prefer_initializing_formals
        : _http = http,
          // ignore: prefer_initializing_formals
          _tokenStore = tokenStore;

  final CloudBackupHttp? _http;
  final TokenStore? _tokenStore;

  final AppDb db;
  final MasterKeyService masterKey;

  Future<CloudBackupHttp> _client() async {
    final injected = _http;
    if (injected != null) return injected;
    final base = await db.getMeta(kMetaBaseUrl) ?? kDefaultSyncBaseUrl;
    final token = await _tokenStore?.read() ?? await db.getMeta(kMetaToken) ?? '';
    return CloudBackupHttp(serverBase: () => base, token: token);
  }

  // ---------- 上传（S4.1） ----------

  /// 自动备份开关（S4.1"用户显式开启"）
  Future<void> setAutoEnabled(bool v) => db.setMeta(kMetaBackupAutoEnabled, v ? '1' : '0');

  Future<bool> autoEnabled() async => await db.getMeta(kMetaBackupAutoEnabled) == '1';

  Future<String?> lastRunAt() => db.getMeta(kMetaBackupLastRun);

  /// 立即备份：全量快照 → 加密 → 配额检查 → 上传。
  Future<BackupUploadResult> backupNow() async {
    if (await masterKey.status() != MasterKeyStatus.unlocked) {
      return const BackupUploadResult(ok: false, error: '密钥不可用（先恢复密钥）');
    }
    try {
      final client = await _client();

      // 快照与加密（本地完成，零网络）：seal 传对象（open 还原为 Map）
      // 整库（CR-A1b-004）：全六域与恢复侧对称，换机不丢日程/健康/保险库。
      final payload = await AppExporter(db).buildJson(domains: {
        ExportDomain.ledger,
        ExportDomain.items,
        ExportDomain.accounts,
        ExportDomain.schedule,
        ExportDomain.health,
        ExportDomain.vault,
      });
      // 客户端加密（2026-10-15 拍板加固）：整体 AES-256-GCM，密钥=HKDK(DEK,
      // 'abscondix-backup-v1') **独立于行密钥**（FieldCipher 同根不同派生——
      // 单一密钥泄露不连坐）；server 只见黑盒（TVBK1 头），自助解密不可能
      // （恢复链：口令→信封→DEK→本密钥——口令必在场）。旧版 v1 信封备份
      // 兼容恢复（restore 嗅探双格式）。
      final dek = masterKey.currentDek;
      if (dek == null) {
        return const BackupUploadResult(ok: false, error: '密钥不可用（先恢复密钥）');
      }
      final bytes = await encryptBackup(payload.bytes, dek);

      // 配额检查（已用 = server 现存版本合计）；先拉 /flags 刷新服务器配额口径
      // （0=不限 / 按有效档 1GB·10GB——server 是权威）
      try {
        final quota = await client.fetchBackupQuota();
        await UsageLimiter(db).applyServerQuota(quota);
      } catch (_) {/* /flags 不可达（旧 server）→ 沿用本地口径 */}
      final listed = await client.list();
      final limiter = UsageLimiter(db);
      final check = await limiter.check(listed.usedBytes, bytes.length);
      if (!check.allowed) {
        return BackupUploadResult(ok: false, quota: check, error: '云备份配额不足');
      }

      final r = await client.upload(bytes);
      await db.setMeta(kMetaBackupLastRun, nowUtcIso());
      await db.setMeta(kMetaBackupLastSize, bytes.length.toString());
      return BackupUploadResult(ok: true, sizeBytes: bytes.length, pruned: r.pruned);
    } on CloudBackupException catch (e) {
      return BackupUploadResult(ok: false, error: e.message);
    } catch (e) {
      return BackupUploadResult(ok: false, error: '备份失败：$e');
    }
  }

  /// 自动备份触发点（启动/回前台调用；S4.1"显式开启的定时"）：
  /// 开关开 + 距上次 > [kBackupAutoIntervalHours] 小时 → 静默备份（失败不弹）。
  Future<void> maybeAutoBackup() async {
    if (await db.getMeta(kMetaBackupAutoEnabled) != '1') return;
    final last = await db.getMeta(kMetaBackupLastRun);
    if (last != null) {
      final t = DateTime.tryParse(last);
      if (t != null &&
          DateTime.now().toUtc().difference(t) <
              const Duration(hours: kBackupAutoIntervalHours)) {
        return;
      }
    }
    await backupNow(); // 静默：结果只进 meta
  }

  // ---------- 恢复（S4.2） ----------

  Future<List<BackupVersion>> listVersions() async {
    final client = await _client();
    final r = await client.list();
    return r.versions;
  }

  /// 下载指定版本 → 解密 → 合并恢复本地库。DEK 不可用属密钥事件（口令），
  /// 由 UI 层编排 `resumeWithPassphrase` 后再进本方法（全程口令必填）。
  Future<JsonRestoreResult> restore(String versionId) async {
    final status = await masterKey.status();
    if (status != MasterKeyStatus.unlocked) {
      throw const CloudBackupException('密钥不可用（需口令恢复密钥后再试）', code: 'cb_key_unavailable');
    }
    try {
      final client = await _client();
      final bytes = await client.download(versionId);
      // 双格式嗅探（2026-10-15 加密批）：TVBK1=新整体加密（HKDF 独立派生）；
      // 旧版 v1 信封（FieldCipher seal）兼容——密钥同根均可解。
      final Object opened;
      if (isEncryptedBackup(bytes)) {
        final dek = masterKey.currentDek;
        if (dek == null) {
          throw const CloudBackupException(
              '密钥不可用（需口令恢复密钥后再试）', code: 'cb_key_unavailable');
        }
        final plain = await decryptBackup(bytes, dek);
        opened = jsonDecode(utf8.decode(plain));
      } else {
        final cipher = await masterKey.requireCipher();
        opened = (await cipher.open(utf8.decode(bytes))) as Object;
      }
      if (opened is! Map<String, dynamic>) {
        throw const CloudBackupException('备份内容格式不符', code: 'cb_format_bad');
      }
      return await JsonRestore(db).restore(opened);
    } on CloudBackupException {
      rethrow;
    } on MasterKeyException catch (e) {
      throw CloudBackupException('解密失败（密钥不符或备份损坏）：${e.message}');
    } on FormatException {
      throw const CloudBackupException('备份文件不兼容（旧版本 App 的加密备份请用同版或更新 App 恢复）',
          code: 'cb_format_bad');
    } catch (e) {
      throw CloudBackupException('恢复失败：$e');
    }
  }
}

/// HTTP 细节（可注入测试假实现）。
class CloudBackupHttp {
  CloudBackupHttp({http.Client? client, String Function()? serverBase, String token = ''})
      : _client = client ?? http.Client(),
        _serverBase = serverBase ?? (() => 'http://127.0.0.1:8787'),
        // ignore: prefer_initializing_formals
        _token = token;

  final http.Client _client;
  final String Function() _serverBase;
  final String _token;

  Map<String, String> get _headers => {
        'x-sync-token': _token,
        'content-type': 'application/json',
      };

  /// GET /flags 完整响应（档位+有效期+配额+开关；旧 server 无路由/异常=null）。
  /// 2026-11-29 档位同步批：管理台改档后 App 侧需即时可见——档位/有效期
  /// 与配额同源此端点，一次拉取三写（快照 meta×2 + 配额 meta）。
  Future<Map<String, dynamic>?> fetchFlags() async {
    try {
      final r = await _client.get(
          Uri.parse(_serverBase()).replace(path: '/flags'), headers: _headers);
      if (r.statusCode != 200) return null;
      return jsonDecode(r.body) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  /// GET /flags → storage_quota_bytes（int?；兼容旧 server 的
  /// backup_quota_bytes——2026-11-22 合并批起新字段；旧 server 无路由=null）
  Future<int?> fetchBackupQuota() async {
    final j = await fetchFlags();
    if (j == null) return null;
    final q = j['storage_quota_bytes'] ?? j['backup_quota_bytes'];
    return q is num ? q.toInt() : null;
  }

  Future<({List<BackupVersion> versions, int usedBytes, int keep})> list() async {
    final res = await _client
        .get(Uri.parse(_serverBase()).replace(path: '/backup/list'), headers: _headers)
        .timeout(Duration(seconds: kCloudBackupListTimeoutSec));
    final body = _decode(res);
    return (
      versions: [
        for (final v in (body['versions'] as List).cast<Map<String, dynamic>>())
          BackupVersion(
            id: v['id'] as String,
            sizeBytes: (v['size'] as num).toInt(),
            uploadedAt: v['uploaded_at'] as String,
          )
      ],
      usedBytes: (body['used_bytes'] as num).toInt(),
      keep: (body['keep'] as num).toInt(),
    );
  }

  Future<({String id, int pruned})> upload(Uint8List bytes) async {
    final res = await _client
        .post(Uri.parse(_serverBase()).replace(path: '/backup/upload'),
            headers: {
              'x-sync-token': _token,
              'content-type': 'application/octet-stream',
            },
            body: bytes)
        .timeout(Duration(seconds: kCloudBackupUploadTimeoutSec));
    final body = _decode(res);
    return (
      id: body['id'] as String,
      pruned: (body['pruned'] as num).toInt(),
    );
  }

  Future<Uint8List> download(String id) async {
    final res = await _client
        .post(Uri.parse(_serverBase()).replace(path: '/backup/download'),
            headers: _headers, body: jsonEncode({'id': id}))
        .timeout(Duration(seconds: kCloudBackupDownloadTimeoutSec));
    if (res.statusCode != 200) {
      throw CloudBackupException('下载失败（HTTP ${res.statusCode}）');
    }
    return res.bodyBytes;
  }

  Future<void> delete(String id) async {
    final res = await _client
        .post(Uri.parse(_serverBase()).replace(path: '/backup/delete'),
            headers: _headers, body: jsonEncode({'id': id}))
        .timeout(Duration(seconds: kCloudBackupListTimeoutSec));
    _decode(res);
  }

  static Map<String, dynamic> _decode(http.Response res) {
    final body = jsonDecode(utf8.decode(res.bodyBytes));
    if (res.statusCode != 200) {
      final msg = body is Map && body['error'] is Map
          ? (body['error'] as Map)['message'] as String? ?? 'HTTP ${res.statusCode}'
          : 'HTTP ${res.statusCode}';
      throw CloudBackupException(msg);
    }
    return body as Map<String, dynamic>;
  }
}
