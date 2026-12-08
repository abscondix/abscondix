/// myUserIdProvider 本地优先回归（2026-10-01 类别消失二犯治本锚）。
///
/// 旧实现纯网络（whoAmI）：冷启动/弱网窗口 valueOrNull=null → 分类选择器
/// own-过滤只剩 'me' → 已真实化的分类全部隐藏（真机二犯实锚「只剩新建
/// 类别」）。修复=先读本地 kMetaUserId。本组钉死：**网络不可用时不许影响
/// uid 解析**（groupService.whoAmI 抛异常也必须拿到 uid）。
library;

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/crypto/key_vault.dart';
import 'package:abscondix/core/crypto/master_key.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/groups/group_service.dart';
import 'package:abscondix/features/groups/providers.dart';
import 'package:abscondix/features/ledger/providers.dart' show dbProvider;
import 'package:abscondix/features/sync/meta_keys.dart';

/// whoAmI 永远抛错的服务（模拟断网/服务器不可达）——uid 解析不得依赖它成功
class _DeadNetGroupService extends GroupService {
  _DeadNetGroupService(super.db, super.masterKey);
  @override
  Future<String?> whoAmI() async {
    throw Exception('network unreachable (test)');
  }
}

void main() {
  late AppDb db;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory(),
        masterKey: MasterKeyService(MemoryKeyVault(),
            argon2Memory: 16 * 1024, argon2Iters: 1, argon2Par: 1));
    await db.setMeta(kMetaUserId, 'u_a_12345678');
  });

  tearDown(() async {
    await db.close();
  });

  test('meta 有 uid：whoAmI 不可用也立即解析（不碰网络）', () async {
    final c = ProviderContainer(overrides: [
      dbProvider.overrideWithValue(db),
      groupServiceProvider.overrideWith((ref) =>
          _DeadNetGroupService(db, db.masterKey)),
    ]);
    addTearDown(c.dispose);
    final uid = await c.read(myUserIdProvider.future);
    expect(uid, 'u_a_12345678',
        reason: '本地 meta 命中——旧实现此场景 valueOrNull=null（网络型）');
  });

  test('meta 缺失：回源网络（whoAmI 成功路径仍可用）', () async {
    await db.setMeta(kMetaUserId, null);
    final c = ProviderContainer(overrides: [
      dbProvider.overrideWithValue(db),
      groupServiceProvider.overrideWith((ref) => _OkNetGroupService(db, db.masterKey)),
    ]);
    addTearDown(c.dispose);
    final uid = await c.read(myUserIdProvider.future);
    expect(uid, 'u_from_net');
  });
}

class _OkNetGroupService extends GroupService {
  _OkNetGroupService(super.db, super.masterKey);
  @override
  Future<String?> whoAmI() async => 'u_from_net';
}
