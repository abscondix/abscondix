import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/crypto/key_vault.dart';
import '../../data/share_scope.dart';
import '../ledger/providers.dart' show dbProvider;
import '../sync/sync_client.dart';
import '../sync/sync_providers.dart' show masterKeyProvider, tokenStoreProvider;
import '../sync/meta_keys.dart' show kMetaUserId;
import 'group_key_store.dart';
import 'group_service.dart';
import 'group_sharing_service.dart';

/// 家庭共享组 API 客户端（生产=SyncHttpClient；测试可覆盖）
final groupApiProvider = Provider<GroupApiClient>((ref) => SyncHttpClient());

/// 组密钥缓存（批4）：GDEK 缓存安全存储，供同步离线转封
final groupKeyStoreProvider =
    Provider<GroupKeyStore>((ref) => GroupKeyStore(PlatformKeyVault()));

/// 家庭共享组服务
final groupServiceProvider = Provider<GroupService>((ref) => GroupService(
      ref.watch(dbProvider),
      ref.watch(masterKeyProvider),
      client: ref.watch(groupApiProvider),
      tokenStore: ref.watch(tokenStoreProvider),
      keyStore: ref.watch(groupKeyStoreProvider),
    ));

/// 我所属的家庭组列表（网络；操作后 invalidate 刷新）
final groupsProvider = FutureProvider<List<GroupInfo>>(
    (ref) => ref.watch(groupServiceProvider).listGroups());

/// 某组成员列表
final groupMembersProvider =
    FutureProvider.family<List<GroupMemberInfo>, String>((ref, groupId) =>
        ref.watch(groupServiceProvider).listMembers(groupId));

/// 账本共享服务（共享/取消共享）
final groupSharingServiceProvider = Provider<GroupSharingService>((ref) =>
    GroupSharingService(ref.watch(dbProvider), ref.watch(groupServiceProvider),
        ref.watch(groupKeyStoreProvider)));

/// 某组的共享范围配置（unify U1a：scope 行=唯一事实源，树勾选状态源；
/// 操作后 invalidate 刷新——与 groupsProvider 同款生命周期）
final groupScopesProvider =
    FutureProvider.family<List<ShareScopeEntry>, String>((ref, groupId) {
  return loadScopes(ref.watch(dbProvider).rs);
});

/// 当前账号 user id（树勾选操作权判定：组主任意/成员仅自有）。
/// **本地优先**（2026-10-01 类别消失二犯治本）：uid 持久在 kMetaUserId
/// （whoAmI/注册流写入）——先读本地 meta，网络 whoAmI 仅在 meta 缺失时回源。
/// 旧实现纯网络：冷启动/弱网窗口 valueOrNull=null → 分类选择器 own-过滤
/// 只剩 'me' → 已真实化的分类全部隐藏（真机二犯实锚「只剩新建类别」；
/// 0925 修的是播种根因，此为 own-过滤依赖网络根因——同症状不同病）。
final myUserIdProvider = FutureProvider<String?>((ref) async {
  final local = await ref.watch(dbProvider).getMeta(kMetaUserId);
  if (local != null && local.isNotEmpty) return local;
  return ref.watch(groupServiceProvider).whoAmI();
});
