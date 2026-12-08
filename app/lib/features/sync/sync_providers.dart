import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_info.dart' show effectiveServerBase;
import '../../core/crypto/key_vault.dart';
import '../../core/crypto/master_key.dart';
import '../../core/crypto/token_store.dart';
import '../../data/app_db.dart';
import '../groups/providers.dart' show groupKeyStoreProvider, groupServiceProvider;
import '../items/providers.dart' show itemPhotoStoreProvider;
import '../ledger/providers.dart' show dbProvider;
import 'account_flows.dart' show MyUsage, fetchMyUsage;
import 'e2ee_service.dart';
import 'meta_keys.dart';
import 'photo_blob_sync.dart';
import 'sync_client.dart';
import 'account_flows.dart' show invalidateAccountScoped, wipeToFresh;
import 'sync_service.dart';

/// 同步 UI 状态
/// lastMessage 为**结构化代码**（显示层翻译，2026-09-01 i18n）：
/// null=从未同步；`syncing` / `notConfigured` / `ok` / `fail`（错误见 error 字段）
class SyncUiState {
  const SyncUiState({
    this.running = false,
    this.messageCode,
    this.pushed = 0,
    this.pulled = 0,
    this.error,
    this.warning,
    this.warningCodes = const [],
    this.lastAttemptIso,
  });

  final bool running;
  final String? messageCode;
  final int pushed;
  final int pulled;
  final String? error;

  /// 非致命提示（旧密钥密文跳过等）——原始中文串（日志/兜底显示）
  final String? warning;

  /// 结构化提示码（展示层 l10n 翻译；见 SyncOutcome.warningCodes）
  final List<String> warningCodes;
  final String? lastAttemptIso;

  bool get isFail => messageCode != null && messageCode!.startsWith('fail');
}

class SyncNotifier extends StateNotifier<SyncUiState> {
  SyncNotifier(this._service, this._db,
      {Future<PhotoBlobSyncer> Function()? blobSyncer,
      Future<void> Function()? onSessionRevoked})
      // ignore: prefer_initializing_formals
      : _blobSyncer = blobSyncer,
        // ignore: prefer_initializing_formals
        _onSessionRevoked = onSessionRevoked,
        super(const SyncUiState()) {
    _restore();
  }

  final SyncService _service;
  final AppDb _db;

  /// 照片 blob 附件通道同步器（惰性取用——失败只降级 warning，不污染本 Provider）
  final Future<PhotoBlobSyncer> Function()? _blobSyncer;

  /// 远程擦除回调（2026-10-27）：同步收到 SESSION_REVOKED 时执行本地清空
  /// （wipeToFresh——数据/密钥/照片文件/token 全清）
  final Future<void> Function()? _onSessionRevoked;

  /// 启动时从 meta 恢复上次状态（不发起网络）
  Future<void> _restore() async {
    final attempt = await _db.getMeta(kMetaLastAttempt);
    final error = await _db.getMeta(kMetaLastError);
    if (attempt == null) return;
    state = SyncUiState(
      messageCode: error != null ? 'fail' : 'ok',
      error: error,
      lastAttemptIso: attempt,
    );
  }

  /// [silent]=true：启动/回前台自动触发（失败仅记录，不弹提示）
  Future<void> sync({bool silent = false}) async {
    if (state.running) return;
    state = SyncUiState(
        running: true, messageCode: 'syncing', lastAttemptIso: state.lastAttemptIso);
    final outcome = await _service.syncNow();
    switch (outcome.state) {
      case 'notConfigured':
        state = SyncUiState(
            messageCode: 'notConfigured', lastAttemptIso: state.lastAttemptIso);
        break;
      case 'locked':
        // 锁定态（自动锁/冷启动）：正常状态，不触发任何擦除
        state = SyncUiState(
          messageCode: 'locked',
          error: outcome.error,
          lastAttemptIso: await _db.getMeta(kMetaLastAttempt),
        );
        break;
      case 'e2eeKeyMissing':
        state = SyncUiState(
          messageCode: 'e2eeKeyMissing',
          error: outcome.error,
          lastAttemptIso: await _db.getMeta(kMetaLastAttempt),
        );
        break;
      // 2026-12-08 债1：网络不可达（服务器不可达/超时）——13 语言键
      // errNetUnreachable（12-05 网络错误指引批已有）
      case 'netUnreachable':
        state = SyncUiState(
          messageCode: 'netUnreachable',
          error: outcome.error,
          lastAttemptIso: await _db.getMeta(kMetaLastAttempt),
        );
        break;
      case 'ok':
        var warning = outcome.warning;        final codes = [...outcome.warningCodes];
        // 照片 blob 附件通道（ok 分支尾部触发）：失败不改变 sync outcome，
        // 仅附加 warning；E2EE 未启用时同步器自身零网络（notActive 直返）
        final getter = _blobSyncer;
        if (getter != null) {
          String? blobWarning;
          try {
            final r = await (await getter()).syncPhotoBlobs();
            if (r.state == 'failed') {
              blobWarning = '照片通道失败：${r.error ?? '未知错误'}';
              codes.add('photoBlobFailed:${r.error ?? ''}');
            } else if (r.dropped > 0) {
              blobWarning = '照片通道丢弃 ${r.dropped} 个校验不符的数据块';
              codes.add('photoBlobDropped:${r.dropped}');
            }
          } catch (e) {
            blobWarning = '照片通道失败：$e';
            codes.add('photoBlobFailed:$e');
          }
          if (blobWarning != null) {
            warning = warning == null ? blobWarning : '$warning；$blobWarning';
          }
        }
        state = SyncUiState(
          messageCode: 'ok',
          pushed: outcome.pushed,
          pulled: outcome.pulled,
          warning: warning,
          warningCodes: codes,
          lastAttemptIso: await _db.getMeta(kMetaLastAttempt),
        );
        break;
      case 'sessionRevoked':
        // 远程擦除：本设备已被吊销 → 清空本地全部数据并提示重新配对
        // （项目决策：吊销=设备不可用，非仅断同步）
        try {
          await _onSessionRevoked?.call();
        } catch (_) {/* 清空失败：保持 revoke 态（下次同步继续尝试） */}
        state = SyncUiState(
          messageCode: 'sessionRevoked',
          error: outcome.error,
          lastAttemptIso: await _db.getMeta(kMetaLastAttempt),
        );
        break;
      case 'sealed':
        // 应急包 E1（2026-10-03）：接管封存态——server 拒写。前台同步自带
        // x-user-present，本轮之后的首次同步即自动解封（活动即解封）；
        // 此状态面向用户的意义=知情提示（应急包已被接管），非故障
        state = SyncUiState(
          messageCode: 'sealed',
          error: outcome.error,
          lastAttemptIso: await _db.getMeta(kMetaLastAttempt),
        );
        break;
      default:
        state = SyncUiState(
          messageCode: 'fail',
          error: outcome.error,
          lastAttemptIso: state.lastAttemptIso,
        );
    }
  }
}

/// 主密钥服务（单例随 db——MasterKeyService 持内存态 DEK，必须全库唯一实例）
final masterKeyProvider = Provider<MasterKeyService>((ref) {
  return ref.watch(dbProvider).masterKey;
});

/// sync-token 安全存储（H1：token 出 SQLite meta 入平台安全存储；
/// 首读时自动迁移旧 meta 值并清除明文残留）
final tokenStoreProvider = Provider<TokenStore>((ref) {
  final db = ref.watch(dbProvider);
  return TokenStore(
    PlatformKeyVault(),
    readLegacy: () => db.getMeta(kMetaToken),
    clearLegacy: () => db.setMeta(kMetaToken, null),
  );
});

// 我的资料 provider（件⑥）——账号体系批（2026-10-16）已撤：昵称头像走
// 本地密文 profile（profile_service.myUserProfileProvider）；whoami 拉取
// 仅剩 userId 用途（调用方直连 fetchMyProfile）

/// 我的云端用量（2026-10-15 用量展示批：行/blob/备份+配额——/e2ee/usage
/// 本人聚合；null=未登录/旧 server）。数据组页「存储用量」卡数据源。
final myUsageProvider = FutureProvider.autoDispose<MyUsage?>((ref) async {
  final db = ref.watch(dbProvider);
  final base = effectiveServerBase(await db.getMeta(kMetaBaseUrl));
  final token = await ref.watch(tokenStoreProvider).read() ?? '';
  if (base.isEmpty || token.isEmpty) return null;
  return fetchMyUsage(base, token);
});

/// E2EE 同步服务（信封操作 + 密文管道）
final e2eeServiceProvider = Provider<E2eeSyncService>((ref) {
  final svc = E2eeSyncService(ref.watch(dbProvider), ref.watch(masterKeyProvider),
      tokenStore: ref.watch(tokenStoreProvider),
      // 家庭共享（批4）：组行 wire 用 GDEK 转封；同步前预热组密钥（缓存 GDEK）
      groupCipher: ref.watch(groupKeyStoreProvider).cipherFor,
      warmGroupKeys: () => ref.read(groupServiceProvider).ensureGroupKeys(),
      // L1 表名 token 化（2026-10-15）：组行 token 用 GDEK 派生（组内一致）；
      // 迁移范围=我所属组
      gdekHexOf: (gid) => ref.read(groupKeyStoreProvider).gdekHexOf(gid),
      myGroupIds: () async => [
            for (final g in await ref.read(groupServiceProvider).listGroups())
              g.groupId,
          ]);
  // CR-A2-011：provider 释放时关闭内部自建 HTTP 连接池
  ref.onDispose(svc.close);
  return svc;
});

final syncServiceProvider = Provider<SyncService>((ref) {
  return SyncService(e2ee: ref.watch(e2eeServiceProvider));
});

/// 照片 blob 附件通道同步器（2026-09-08 附件通道）：
/// db + 照片本地存储 + e2ee client。构造零网络——E2EE 未启用时
/// syncPhotoBlobs 直接 notActive（门控在同步器内部）。
final photoBlobSyncProvider = FutureProvider<PhotoBlobSyncer>((ref) async {
  final db = ref.watch(dbProvider);
  final store = await ref.watch(itemPhotoStoreProvider.future);
  // tokenStore 必传（H1：token 真身在安全存储，漏传=通道静默 notActive——2026-09-09 实锚）
  final client = SyncHttpClient();
  // CR-A2-011：provider 释放时关闭内部自建 HTTP 连接池
  ref.onDispose(client.close);
  return PhotoBlobSyncer(db, store, client,
      tokenStore: ref.watch(tokenStoreProvider));
});

/// App 级 ProviderContainer（2026-10-27 远程擦除批）：notifier 层执行
/// wipeToFresh 需要 container（tokenStore/itemPhotoStore/invalidate）——
/// main() 注入；仅吊销擦除路径读取（测试不触发即无需 override）。
final appContainerProvider = Provider<ProviderContainer>(
    (ref) => throw UnimplementedError('appContainerProvider 需 main 注入'));

final syncNotifierProvider = StateNotifierProvider<SyncNotifier, SyncUiState>((ref) {
  final db = ref.watch(dbProvider);
  return SyncNotifier(ref.watch(syncServiceProvider), db,
      // 惰性取用（ref.read 非 watch）：存储不可用（如测试环境无 path_provider）
      // 只降级 warning，不在构建期污染本 Provider
      blobSyncer: () => ref.read(photoBlobSyncProvider.future),
      onSessionRevoked: () async {
        final c = ref.read(appContainerProvider);
        await wipeToFresh(c, c.read(dbProvider));
        invalidateAccountScoped(c);
      });
});

/// 同步配置（设置表单初始值）
class SyncConfig {
  const SyncConfig(this.baseUrl, this.token);

  final String baseUrl;
  final String token;
}

final syncConfigProvider = FutureProvider<SyncConfig>((ref) async {
  final db = ref.watch(dbProvider);
  return SyncConfig(
    effectiveServerBase(await db.getMeta(kMetaBaseUrl)),
    await ref.watch(tokenStoreProvider).read() ?? '',
  );
});

/// 密钥不匹配计数（2026-09-24 多设备同步事故）：>0 = 本机密钥读不了服务器
/// 部分数据（跨账号残留旧 DEK / 服务器换钥）——账号状态卡 E2EE 行红显 +
/// 「从服务器恢复密钥」入口。watch 同步 notifier：每轮同步结束自动重算；
/// enable/adopt 成功清计数（e2ee_service 密钥事件）→ 此处随之归零。
final e2eeBadCipherProvider = FutureProvider<int>((ref) async {
  ref.watch(syncNotifierProvider);
  final v = await ref.watch(dbProvider).getMeta(kMetaE2eeBadCipher);
  return v == null ? 0 : (int.tryParse(v) ?? 0);
});

/// 已忽略阈值（红幅隐藏判定：bad <= ignored 即藏；计数上涨自动重现）
final e2eeBadCipherIgnoredProvider = FutureProvider<int>((ref) async {
  ref.watch(syncNotifierProvider);
  final v = await ref.watch(dbProvider).getMeta(kMetaE2eeBadCipherIgnored);
  return v == null ? 0 : (int.tryParse(v) ?? 0);
});

/// E2EE 启用状态（账号状态卡行/兜底入口用，2026-09-21 自 account_section 迁入
/// ——e2ee_section 恢复入口需失效它，原位置会造成循环引用）。**账号域失效清单
/// 必含**（account_actions._invalidateAccountScoped）：注册/换号/恢复出厂后
/// 必须刷新——六轮实锚：登录后仍显示「未启用」假状态、兜底入口假性出现。
final e2eeOnProvider = FutureProvider<bool>((ref) async {
  return await ref.watch(dbProvider).getMeta(kMetaE2eeEnabled) == '1';
});

/// 本机恢复码信封状态（2026-10-20 恢复码批）：E2EE 已启用且本地有
/// dek_recovery_envelope → true。账号域失效清单必含（生成/恢复后刷新）。
final recoveryEnvelopeStatusProvider = FutureProvider<bool>((ref) async {
  final enabled =
      await ref.watch(dbProvider).getMeta(kMetaE2eeEnabled) == '1';
  if (!enabled) return false;
  final mk = ref.watch(masterKeyProvider);
  if (await mk.hasRecoveryEnvelope) return true;
  // 2026-10-21 实锚：扫码/配对登录可能只完成同步、本地恢复信封未落地；
  // 服务器是恢复码信封的真源，状态卡不能只信本地缓存。
  try {
    if (await ref.read(e2eeServiceProvider).refreshRecoveryEnvelopeFromServer()) {
      return true;
    }
  } catch (_) {}
  return false;
});

/// 锁定可用性：E2EE 启用（有账号且已加密）才有可锁的门（未启用态锁定无效
/// ——否则门内无法恢复成死锁；2026-09-17 用户裁决）。同自 account_section 迁入。
final lockAvailableProvider = FutureProvider<bool>((ref) async {
  return await ref.watch(dbProvider).getMeta(kMetaE2eeEnabled) == '1';
});
