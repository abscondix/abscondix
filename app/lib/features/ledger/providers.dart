import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/time.dart' show appNow, localMonthKey, nowUtcIso;

import '../../data/app_db.dart';
import '../../data/entities.dart';
import '../../data/forecast_dao.dart';

final dbProvider = Provider<AppDb>((ref) {
  final db = AppDb();
  ref.onDispose(db.close);
  return db;
});

final daoProvider = Provider<LedgerDao>((ref) => ref.watch(dbProvider).ledgerDao);

final booksProvider = StreamProvider<List<Book>>(
    (ref) => ref.watch(daoProvider).watchBooks());

final categoriesProvider = StreamProvider<List<Category>>(
    (ref) => ref.watch(daoProvider).watchCategories());

/// 当前选中月份（本地时区 'yyyy-MM'），默认本月
final selectedMonthProvider = StateProvider<String>((ref) {
  final now = appNow();
  return '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}';
});

/// 用户显式选择的账本；null = 未选择（回落到第一个账本）
final selectedBookUuidProvider = StateProvider<String?>((ref) => null);

/// 账本格位（八轮方案 1：记账顶 segmented=全部/各账本；0=全部汇总，
/// i=books[i-1]）——域级共享（FAB 新增归属/概览卡口径联动基础位）
final ledgerBookSegProvider = StateProvider<int>((ref) => 0);

/// 四格位（2026-11-07 记账域重构批；2026-11-07 预算格批扩四格）：
/// 0=概览/1=明细/2=账户/3=预算
final ledgerSegProvider = StateProvider<int>((ref) => 1);

/// 预算格位索引（FAB/筛选条按格感知用）
const kLedgerSegForecast = 3;

/// 预期项数据源（2026-11-07 预算格批）
final forecastProvider = StreamProvider<List<ForecastEntry>>(
    (ref) => ref.watch(dbProvider).forecastDao.watchEntries());

/// 当前生效账本：显式选择 > 最早创建的账本；无账本时为 null
final currentBookProvider = FutureProvider<Book?>((ref) async {
  final books = await ref.watch(booksProvider.future);
  if (books.isEmpty) return null;
  final selected = ref.watch(selectedBookUuidProvider);
  for (final b in books) {
    if (b.uuid == selected) return b;
  }
  return books.first;
});

/// 流水数据源（验收批 2026-10-18 改**全量流**）：记账页账本格（DtSegPager）
/// 自行按格过滤（全部格=不过滤；账本格=滤 bookUuid）——原单账本流跟
/// currentBook，「全部」格实际只显 currentBook 交易+格位切换数据不动
/// 双实锚；FAB 落本=格位优先（见 quick_capture/账本格切换同步
/// selectedBookUuidProvider）。monthTotals 等统计仍跟 currentBook（格位
/// 切换即时联动）。
final transactionsProvider = StreamProvider<List<TransactionEntry>>((ref) {
  return ref.watch(daoProvider).watchTransactions();
});

final monthTotalsProvider = FutureProvider.family<Map<String, int>, String>(
    (ref, month) {
  ref.watch(transactionsProvider);
  final book = ref.watch(currentBookProvider).valueOrNull;
  return ref.watch(daoProvider).monthTotals(month, bookUuid: book?.uuid);
});

/// 本月分类支出合计（统计页融入仪表盘后仍用：记账表现卡分类 TopN）
final monthCategoryTotalsProvider =
    FutureProvider.family<Map<String, int>, String>((ref, month) {
  ref.watch(transactionsProvider);
  final book = ref.watch(currentBookProvider).valueOrNull;
  return ref.watch(daoProvider).monthCategoryTotals(month, bookUuid: book?.uuid);
});

/// 需求层次分布（2026-12-07 负责人拍板「需求层次分析视图」）：当月支出按
/// **一级分类**聚合（二级→父一级；一级行=自身）——预算格「层次分布」卡
/// 数据源。聚合语义=马斯洛骨架的资金分布（生存/健康/成长/社交/品质/意外），
/// 一眼看清「钱花在哪层需求」。
final hierarchySpendProvider =
    FutureProvider<List<({String uuid, String name, int cents})>>((ref) async {
  ref.watch(transactionsProvider); // 流水变更失效（monthTotals 先例同款）
  ref.watch(categoriesProvider);
  final month = localMonthKey(nowUtcIso());
  final catTotals = await ref.watch(daoProvider).monthCategoryTotals(month);
  final cats = await ref.watch(categoriesProvider.future);
  return hierarchyRollup(catTotals, cats);
});

/// 层次聚合（纯函数——provider 薄壳+测试直测）：分类合计（uuid→分）按
/// 一级滚动（二级→父；一级行=自身），金额降序。v2 需求层次目录的一级
/// 即马斯洛骨架六层——「钱花在哪层需求」的唯一计算口径。
List<({String uuid, String name, int cents})> hierarchyRollup(
    Map<String, int> catTotals, List<Category> cats) {
  final parentOf = <String, String>{
    for (final cat in cats) cat.uuid: cat.parentUuid ?? cat.uuid
  };
  final nameOf = <String, String>{
    for (final cat in cats) cat.uuid: cat.name
  };
  final sums = <String, int>{};
  for (final e in catTotals.entries) {
    final top = parentOf[e.key] ?? e.key;
    sums[top] = (sums[top] ?? 0) + e.value;
  }
  return [
    for (final e in sums.entries)
      (uuid: e.key, name: nameOf[e.key] ?? e.key, cents: e.value),
  ]..sort((a, b) => b.cents.compareTo(a.cents));
}
