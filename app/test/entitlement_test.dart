import 'package:abscondix/core/config.dart';
import 'package:abscondix/core/entitlement/entitlement.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// P2.5 包3 AC：三态切换单测 + 计量器边界（1GB±）+ 宽限降级。
void main() {
  late AppDb db;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('EntitlementService 三态', () {
    test('云备份配额：服务器 /flags 下发优先（0=不限）', () async {
    final limiter = UsageLimiter(db);
    // 无服务器口径：free 默认 1GB
    expect(await limiter.quotaBytes(), 1 * 1024 * 1024 * 1024);
    // 服务器说 10GB
    await limiter.applyServerQuota(10 * 1024 * 1024 * 1024);
    expect(await limiter.quotaBytes(), 10 * 1024 * 1024 * 1024);
    // 服务器说 0（不限）= 不限——本地 free 默认被覆盖
    await limiter.applyServerQuota(0);
    final c = await limiter.check(5 * 1024 * 1024 * 1024, 2 * 1024 * 1024 * 1024);
    expect(c.allowed, true, reason: '服务器下发 0=不限，7GB 也放行');
    expect(c.quotaBytes, 0);
    // 不可达（null）不动旧值
    await limiter.applyServerQuota(null);
    expect(await limiter.quotaBytes(), 0);
  });

  test('默认 free；activate pro/founder 持久化；revoke 回 free', () async {
      final svc = EntitlementService(db);
      expect((await svc.state()).tier, EntitlementTier.free);

      await svc.activate(ReceiptVerdict(
          tier: EntitlementTier.pro,
          source: 'web',
          expiresAt: '2027-09-06T00:00:00.000Z'));
      final pro = await svc.state();
      expect(pro.tier, EntitlementTier.pro);
      expect(pro.source, 'web');
      expect(pro.isActive, true);

      await svc.activate(const ReceiptVerdict(
          tier: EntitlementTier.founder, source: 'web'));
      final founder = await svc.state();
      expect(founder.tier, EntitlementTier.founder);
      // founder 必须带期（5 年由签发方给）；无期=未激活
      expect(founder.isActive, false, reason: '无 expiresAt 的付费档不再视为永久');
      await svc.activate(ReceiptVerdict(
          tier: EntitlementTier.founder,
          source: 'web',
          expiresAt: DateTime.now()
              .toUtc()
              .add(const Duration(days: 5 * 365))
              .toIso8601String()));
      expect((await svc.state()).isActive, true, reason: '带期 founder 激活');

      await svc.revoke();
      expect((await svc.state()).tier, EntitlementTier.free);
    });

    test('过期即不活跃；宽限期内维持、过宽限期 refresh 降级', () async {
      final svc = EntitlementService(db);
      await svc.activate(ReceiptVerdict(
          tier: EntitlementTier.pro,
          source: 'web',
          expiresAt: '2026-09-01T00:00:00.000Z')); // 5 天前过期（>3 天宽限）
      expect((await svc.state()).isActive, false);
      final after = await svc.refresh();
      expect(after.tier, EntitlementTier.free, reason: '过宽限期 → 降级 free');

      // 宽限期内（昨天过期）
      await svc.activate(ReceiptVerdict(
          tier: EntitlementTier.pro,
          source: 'web',
          expiresAt: DateTime.now()
              .toUtc()
              .subtract(const Duration(days: 1))
              .toIso8601String()));
      final kept = await svc.refresh();
      expect(kept.tier, EntitlementTier.pro, reason: '宽限期内维持（续费窗口）');
    });

    test('free 收据拒绝激活', () async {
      final svc = EntitlementService(db);
      await expectLater(
        svc.activate(const ReceiptVerdict(tier: EntitlementTier.free, source: 'web')),
        throwsA(isA<EntitlementException>()),
      );
    });
  });

  group('UsageLimiter 计量边界（1GB ±）', () {
    test('free 默认 1GB：贴线放行、超 1 字节拦截', () async {
      final limiter = UsageLimiter(db);
      expect(await limiter.quotaBytes(), kFreeCloudBackupBytes);

      final atLine = await limiter.check(0, kFreeCloudBackupBytes);
      expect(atLine.allowed, true, reason: '恰好 1GB 放行（≤）');

      final over = await limiter.check(kFreeCloudBackupBytes, 1);
      expect(over.allowed, false, reason: '1GB+1B 拦截');
      expect(over.remainingBytes, 0);

      final under = await limiter.check(kFreeCloudBackupBytes - 1, 1);
      expect(under.allowed, true);
    });

    test('pro 提升配额；用户覆盖优先于档位', () async {
      final limiter = UsageLimiter(db);
      await EntitlementService(db).activate(const ReceiptVerdict(
          tier: EntitlementTier.pro, source: 'web'));
      expect(await limiter.quotaBytes(), kProCloudBackupBytes);

      // 用户自调（设置页入口）：覆盖一切档位
      await limiter.overrideQuota(5 * 1024 * 1024 * 1024);
      expect(await limiter.quotaBytes(), 5 * 1024 * 1024 * 1024);

      await limiter.overrideQuota(null); // 恢复默认
      expect(await limiter.quotaBytes(), kProCloudBackupBytes);
    });
  });
}
