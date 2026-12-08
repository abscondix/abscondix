/// entitlement 五件套核心（P2.5 包3，S3.1/S3.2）。
///
/// **宪法红线**：隐私本体（导出/加密/删除）永不进付费墙——
/// 本模块**不得被** core/export 与 core/crypto 引用（red_line_test.dart 钉死，
/// 该测试永不许删）。entitlement 只作用于增值面（如云备份容量），
/// 未来新增付费轴同理。
///
/// 三态：free（默认）/ pro（订阅或买断）/ founder（创始会员，永不过期）。
/// 持久化：meta KV（单机单用户，同步它表暂无必要——entitlement 与设备绑定，
/// 恢复购买走收据重验）。
library;

import '../config.dart';
import '../../data/app_db.dart';

enum EntitlementTier { free, pro, founder }

class EntitlementState {
  const EntitlementState({
    required this.tier,
    this.source,
    this.expiresAt,
    this.verifiedAt,
  });

  final EntitlementTier tier;

  /// 收据来源：'appstore' | 'web' | null（free）
  final String? source;

  /// UTC ISO 到期时刻。**所有付费档都必须有期**：
  /// founder=5 年可续，不承诺永久；null 视为未激活——保守失败而非永久放行
  final String? expiresAt;

  /// 最近一次收据验证时刻
  final String? verifiedAt;

  bool get isActive =>
      tier != EntitlementTier.free &&
      expiresAt != null &&
      DateTime.parse(expiresAt!).isAfter(DateTime.now().toUtc());
}

/// 收据验证结果（双源收敛的统一形态，S3.2）
class ReceiptVerdict {
  const ReceiptVerdict({
    required this.tier,
    required this.source,
    this.expiresAt,
    this.raw,
  });

  final EntitlementTier tier;
  final String source;
  final String? expiresAt;
  final Map<String, dynamic>? raw;
}

/// 收据验证器接口（S3.2 双源骨架）：
/// - AppStoreReceiptVerifier：App Store Server API（骨架——真实校验需签名密钥与沙盒，
///   v1 留接口，实现抛 UnsupportedError 不进生产路径）
/// - WebReceiptVerifier：官网通道（server /entitlement/receipt，骨架已就绪）
abstract interface class ReceiptVerifier {
  String get source;
  Future<ReceiptVerdict> verify(String receiptPayload);
}

class EntitlementException implements Exception {
  EntitlementException(this.message);
  final String message;
  @override
  String toString() => message;
}

class EntitlementService {
  EntitlementService(this._db);

  static const _metaTier = 'entitlement_tier';
  static const _metaSource = 'entitlement_source';
  static const _metaExpires = 'entitlement_expires_at';
  static const _metaVerifiedAt = 'entitlement_verified_at';

  final AppDb _db;

  /// 当前状态（每次读库——计量/触达共用；有缓存需求时再加失效策略）
  Future<EntitlementState> state() async {
    final tierName = await _db.getMeta(_metaTier);
    final tier = switch (tierName) {
      'pro' => EntitlementTier.pro,
      'founder' => EntitlementTier.founder,
      _ => EntitlementTier.free,
    };
    if (tier == EntitlementTier.free) {
      return const EntitlementState(tier: EntitlementTier.free);
    }
    return EntitlementState(
      tier: tier,
      source: await _db.getMeta(_metaSource),
      expiresAt: await _db.getMeta(_metaExpires),
      verifiedAt: await _db.getMeta(_metaVerifiedAt),
    );
  }

  /// 经收据验证后激活（S3.2：双源统一收敛到此处）
  Future<void> activate(ReceiptVerdict verdict, {String? nowIso}) async {
    if (verdict.tier == EntitlementTier.free) {
      throw EntitlementException('收据无效：free 无需激活');
    }
    final now = nowIso ?? DateTime.now().toUtc().toIso8601String();
    await _db.setMeta(_metaTier, verdict.tier.name);
    await _db.setMeta(_metaSource, verdict.source);
    await _db.setMeta(_metaExpires, verdict.expiresAt);
    await _db.setMeta(_metaVerifiedAt, now);
  }

  /// 到期降级检查（启动/回前台调）：过期且过宽限期 → free
  Future<EntitlementState> refresh() async {
    final s = await state();
    if (s.tier == EntitlementTier.free || s.isActive) return s;
    final expiredAt = DateTime.parse(s.expiresAt!).toUtc();
    final grace = expiredAt.add(const Duration(days: kEntitlementGraceDays));
    if (DateTime.now().toUtc().isAfter(grace)) {
      await _db.setMeta(_metaTier, EntitlementTier.free.name);
      await _db.setMeta(_metaSource, null);
      await _db.setMeta(_metaExpires, null);
      return const EntitlementState(tier: EntitlementTier.free);
    }
    return s; // 宽限期内维持
  }

  /// 本机降级（收据被明确撤销/退款时）
  Future<void> revoke() async {
    await _db.setMeta(_metaTier, EntitlementTier.free.name);
    await _db.setMeta(_metaSource, null);
    await _db.setMeta(_metaExpires, null);
  }
}

/// 容量计量限流器（S3.1）：免费档 2GB（config，用户可在设置覆盖 meta），
/// 服务端档位快照（2026-11-29 档位同步批）：/flags 下发的 tier +
/// tier_expires_at 落 meta——管理台改档后 App 侧的权威视图（本地收据链
/// 的 entitlement_tier 是商店内购轨的设备侧状态，二者并存：展示取服务端
/// 快照优先，收据激活仍走原链）。tier 为字符串——支持管理台自定义档名。
class ServerTierSnapshot {
  const ServerTierSnapshot({required this.tier, this.expiresAt});

  /// 档位名（server 权威；自定义档名原样展示）
  final String tier;

  /// UTC ISO 到期时刻；null=长期（free/长期档）
  final String? expiresAt;
}

const kMetaServerTier = 'flags_server_tier';
const kMetaServerTierExpiresAt = 'flags_server_tier_expires_at';

/// 读快照（未拉取过=null——调用方回落本地 entitlement）
Future<ServerTierSnapshot?> readServerTierSnapshot(AppDb db) async {
  final tier = await db.getMeta(kMetaServerTier);
  if (tier == null || tier.isEmpty) return null;
  return ServerTierSnapshot(
      tier: tier, expiresAt: await db.getMeta(kMetaServerTierExpiresAt));
}

/// 写快照（/flags 拉到时调用；null tier=服务端异常不动旧值）
Future<void> writeServerTierSnapshot(
    AppDb db, String? tier, String? expiresAt) async {
  if (tier == null || tier.isEmpty) return;
  await db.setMeta(kMetaServerTier, tier);
  await db.setMeta(kMetaServerTierExpiresAt, expiresAt);
}

/// 超限 = 撞墙 → 升级触达。
class UsageLimiter {
  UsageLimiter(this._db);

  static const _metaQuotaOverride = 'cloud_backup_quota_override_bytes';

  final AppDb _db;

  /// 当前配额（字节）。优先级：
  /// ① 服务器 /flags 下发的 backup_quota_bytes（0=不限 / 按档）——
  ///    写入 meta `flags_backup_quota_bytes`，同步/备份时刷新；
  /// ② 本机用户自调覆盖；③ 本机档位默认（free 1GB / 付费 10GB）。
  static const _metaServerQuota = 'flags_backup_quota_bytes';

  Future<int> quotaBytes() async {
    final fromServer = await _db.getMeta(_metaServerQuota);
    final sv = fromServer == null ? null : int.tryParse(fromServer);
    if (sv != null) return sv; // 0=服务器明示不限
    final override = await _db.getMeta(_metaQuotaOverride);
    final parsed = override == null ? null : int.tryParse(override);
    if (parsed != null && parsed > 0) return parsed;
    final tier = (await EntitlementService(_db).state()).tier;
    return tier == EntitlementTier.free
        ? kFreeCloudBackupBytes
        : kProCloudBackupBytes;
  }

  /// 服务器下发的配额写入（/flags 拉到时调用；null=服务器不可达不动旧值）
  Future<void> applyServerQuota(int? bytes) async {
    if (bytes == null) return;
    await _db.setMeta(_metaServerQuota, bytes.toString());
  }

  /// 用户自设配额覆盖（设置页入口；null=恢复默认）
  Future<void> overrideQuota(int? bytes) async {
    await _db.setMeta(_metaQuotaOverride,
        bytes == null || bytes <= 0 ? null : bytes.toString());
  }

  /// 撞墙判定：新增 bytes 是否放行（quota=0 → 不限，与 server 口径一致）
  Future<QuotaCheck> check(int usedBytes, int newBytes) async {
    final quota = await quotaBytes();
    final projected = usedBytes + newBytes;
    return QuotaCheck(
      allowed: quota == 0 || projected <= quota,
      usedBytes: usedBytes,
      quotaBytes: quota,
      // 审查 CR-B9-005：quota==0=不限——remaining 置 -1（哨兵），
      // 旧实现恒为负数（-used），展示层易误读为欠费
      remainingBytes: quota == 0 ? -1 : quota - usedBytes,
    );
  }
}

class QuotaCheck {
  const QuotaCheck({
    required this.allowed,
    required this.usedBytes,
    required this.quotaBytes,
    required this.remainingBytes,
  });

  final bool allowed;
  final int usedBytes;
  final int quotaBytes;
  final int remainingBytes;
}
