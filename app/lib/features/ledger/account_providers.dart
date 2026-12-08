import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/account_dao.dart';
import '../../data/entities.dart';
import '../../data/member_dao.dart' show kLegacyMemberSeeds;
import '../ledger/providers.dart' show dbProvider;

final accountDaoProvider = Provider<AccountDao>((ref) => ref.watch(dbProvider).accountDao);

/// 账户列表（未软删，按 sort/创建序）
final accountsProvider = StreamProvider<List<AccountEntry>>(
    (ref) => ref.watch(accountDaoProvider).watchAccounts());

/// 单账户余额（流水推导，最小单位整数）——单账户详情页用（N=1）。
final accountBalanceProvider = StreamProvider.family<int, String>(
    (ref, uuid) => ref.watch(accountDaoProvider).watchBalance(uuid));

/// 全量账户余额 map（一次全表重放；审查 CR-A3-004：账户列表若逐行用
/// family 订阅即 M×全表遍历/解密——复用 watchBalances 聚合，UI 从 map 取）
final accountBalancesProvider = StreamProvider<Map<String, int>>(
    (ref) => ref.watch(accountDaoProvider).watchBalances());

/// 账户逐笔流水（含转入侧，待办池 #2b），发生时间新→旧
final accountTxnsProvider =
    StreamProvider.family<List<TransactionEntry>, String>(
        (ref, uuid) => ref.watch(accountDaoProvider).watchAccountTransactions(uuid));

/// 批量时点余额（待办池 #4）：全表每行各账户侧的"含本笔余额"一张 map，
/// 键 = (流水 uuid, 账户 uuid)。列表/详情页从 map 查，替代每行一次 N+1 watch。
final accountBalancesAtProvider =
    StreamProvider<Map<({String uuid, String accountUuid}), int>>(
        (ref) => ref.watch(accountDaoProvider).watchBalancesAtAll());

int? balanceAtOf(
    Map<({String uuid, String accountUuid}), int>? map, String uuid, String accountUuid) {
  if (map == null) return null;
  return map[(uuid: uuid, accountUuid: accountUuid)];
}

/// 记账成员列表（2026-12-06 负责人需求：流水标记为谁而花）——表单下拉源。
/// 2026-12-07 显示层兜底（iPhone 成员清退未生效实锚·治本三律之三）：
/// 旧六分法 uuid 恒过滤——数据层收敛（解锁钩子）滞后也不「货不对板」。
final membersProvider = StreamProvider<List<MemberEntry>>((ref) => ref
    .watch(dbProvider)
    .memberDao
    .watchMembers()
    .map((list) =>
        list.where((m) => !kLegacyMemberSeeds.contains(m.uuid)).toList()));
