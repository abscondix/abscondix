import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/config.dart';
import '../../core/time.dart';

import '../../data/entities.dart';
import '../../data/item_dao.dart';
import '../ledger/providers.dart' show dbProvider;
import '../../l10n/app_localizations.dart';
import 'location_dict.dart';
import 'photo_service.dart';
import 'photo_store.dart';
import '../sync/sync_client.dart' show SyncHttpClient;
import '../sync/sync_providers.dart' show tokenStoreProvider;
import '../../core/diag_log.dart' show diagLog;

final itemDaoProvider = Provider<ItemDao>((ref) => ref.watch(dbProvider).itemDao);

/// 照片本地存储（切片4：IO=应用文档目录 / Web=IndexedDB；测试 override 注入临时目录）。
/// H2：cipherGetter= db.rs.cipherOrNull（DEK 可用时 FEK 加密+内容哈希命名）
final itemPhotoStoreProvider = FutureProvider<ItemPhotoStore>((ref) {
  final db = ref.watch(dbProvider);
  return createItemPhotoStore(cipherGetter: db.rs.cipherOrNull);
});

/// 照片统一读取服务（2026-09-10 统一接口定稿）：本地优先，miss 时按需从
/// 云端密文通道拉取。**所有域照片 UI 一律经此读**，
/// 禁止直连 ItemPhotoStore.read。同步 Provider（store 懒取）——FutureProvider
/// 版有首帧 null 竞态实锚（UI putIfAbsent 缓存 null future 后不失效）。
final photoServiceProvider = Provider<PhotoService>((ref) {
  final db = ref.watch(dbProvider);
  return PhotoService(
      db, () => ref.watch(itemPhotoStoreProvider.future), SyncHttpClient(),
      tokenStore: ref.watch(tokenStoreProvider));
});

/// 列表筛选状态（null = 不过滤；kind 过滤由 itemsSegProvider 派生写）
final itemKindFilterProvider = StateProvider<String?>((ref) => null);

/// 物品域当前格 id（件⑤扩批单真源，id 语义：'kind:某值'/'place'/'vault'/
/// 'kit'——三布尔 mode provider 收拢；quick_capture/布局/last_tab 同读）
final itemsSegProvider = StateProvider<String>((ref) => '');
final itemCategoryFilterProvider = StateProvider<String?>((ref) => null);
final itemStatusFilterProvider = StateProvider<String?>((ref) => null);
/// 保修档案筛选（2026-09-14）：null=全部 / 'in'保修中 / 'expiring'即将过保
/// / 'expired'已过保（仅看有保修信息=warranty_until 非空非哨兵的行）
final itemWarrantyFilterProvider = StateProvider<String?>((ref) => null);
final itemShowTerminalProvider = StateProvider<bool>((ref) => false);

final itemCategoriesProvider = StreamProvider<List<ItemCategory>>(
    (ref) => ref.watch(itemDaoProvider).watchItemCategories());

/// 现存 kind 集合（驱动 kind 切换与新建物品下拉；新 kind=建新分类树即生效）。
/// 预置 physical/virtual **恒显**（2026-09-17 实锚：空库/缺虚拟分类时 chip 消失
/// ——预置 kind 是产品概念，不该随数据有无而变）
final itemKindsProvider = FutureProvider<Set<String>>((ref) async {
  final kinds = await ref.watch(itemDaoProvider).scanKinds();
  return {'physical', 'virtual', ...kinds};
});

/// 单物品事件历史流（新→旧）
final itemEventsProvider = StreamProvider.family<List<ItemEventEntry>, String>(
    (ref, itemUuid) => ref.watch(itemDaoProvider).watchItemEvents(itemUuid));

/// 到期提醒流（四类截止日，窗口 7 天含已逾期；切片3）
final itemRemindersProvider = StreamProvider<List<ItemReminder>>(
    (ref) => ref.watch(itemDaoProvider).watchReminders());

/// 提醒类型显示名（未知值原样显示——spec-items.md §2）
String itemReminderTypeName(String type, AppLocalizations l10n) => switch (type) {
      'warranty' => l10n.reminderWarranty,
      'valid' => l10n.reminderValid,
      'return_due' => l10n.reminderReturnDue,
      'trial' => l10n.reminderTrial,
      // 保单/订阅三件（2026-09-14）
      'premium' => l10n.reminderPremium,
      'grace' => l10n.reminderGrace,
      'claim' => l10n.reminderClaim,
      _ => type,
    };

/// 位置词典（房间↔收纳级联建议 + 用户输入记忆；meta KV 持久化）
final locationDictProvider =
    StateNotifierProvider<LocationDictNotifier, LocationDictData>((ref) {
  return LocationDictNotifier(LocationDict(ref.watch(dbProvider)));
});

class LocationDictNotifier extends StateNotifier<LocationDictData> {
  final LocationDict _dict;

  LocationDictNotifier(this._dict) : super(const LocationDictData()) {
    _dict.load().then((_) {
      if (mounted) state = _dict.data;
    }).catchError((Object e) {
      // 审查 CR-B3-012：load 已内部容错；此处兜底异步错误（种子资产加载失败等），
      // 不让未捕获异步异常炸穿 UI（词典保持空态可重建）
      diagLog.w('location', '词典加载失败: $e');
    });
  }

  Future<void> rememberRoom(String room) async {
    await _dict.rememberRoom(room);
    if (mounted) state = _dict.data;
  }

  Future<void> rememberSpot(String room, String spot) async {
    await _dict.rememberSpot(room, spot);
    if (mounted) state = _dict.data;
  }

  Future<void> removeRoom(String room) async {
    await _dict.removeRoom(room);
    if (mounted) state = _dict.data;
  }

  Future<void> removeSpot(String room, String spot) async {
    await _dict.removeSpot(room, spot);
    if (mounted) state = _dict.data;
  }

  /// 地点收藏（v1.3 N2）：组合速选置顶——表单星钮收藏 / 收藏条长按取消。
  Future<void> favorite(String room, [String? spot]) async {
    await _dict.favorite(room, spot);
    if (mounted) state = _dict.data;
  }

  Future<void> unfavorite(LocationFav f) async {
    await _dict.unfavorite(f);
    if (mounted) state = _dict.data;
  }

  /// 按目标语言重置预置种子（规则见 LocationDict.resetSeeds），返回重置条数
  Future<int> resetTo(String lang) async {
    final n = await _dict.resetSeeds(lang);
    if (mounted) state = _dict.data;
    return n;
  }
}

final itemsProvider = StreamProvider<List<ItemEntry>>((ref) {
  final kind = ref.watch(itemKindFilterProvider);
  final category = ref.watch(itemCategoryFilterProvider);
  final status = ref.watch(itemStatusFilterProvider);
  final showTerminal = ref.watch(itemShowTerminalProvider);
  final warranty = ref.watch(itemWarrantyFilterProvider);
  final stream = ref.watch(itemDaoProvider).watchItems(
        kind: kind,
        categoryUuid: category,
        status: status,
        includeTerminal: showTerminal,
      );
  if (warranty == null) return stream;
  // 保修档案筛选（2026-09-14）：仅看有保修信息行 + 按剩余期分档
  final today = localYmd(DateTime.now());
  final horizon = ymdPlusDays(today, warrantyExpiringDays());
  return stream.map((list) => [
        for (final it in list)
          if (warrantyMatch(it.warrantyUntil, warranty, today, horizon)) it,
      ]);
});

/// 保修筛选匹配（纯函数，可测）：in=未过期 / expiring=30 天内到期 / expired=已过保
bool warrantyMatch(String? warrantyUntil, String filter, String today, String horizon) {
  if (warrantyUntil == null || warrantyUntil.isEmpty) return false;
  final cmpToday = warrantyUntil.compareTo(today);
  return switch (filter) {
    'in' => cmpToday >= 0,
    'expiring' => cmpToday >= 0 && warrantyUntil.compareTo(horizon) <= 0,
    'expired' => cmpToday < 0,
    _ => true,
  };
}

/// kind 显示名（开放字符串，未知值原样显示）
String kindDisplayName(String kind, AppLocalizations l10n) => switch (kind) {
      'physical' => l10n.kindPhysical,
      'virtual' => l10n.kindVirtual,
      _ => kind,
    };

/// 状态显示名（status 开放字符串，未知值原样显示——spec-items.md §2）
String itemStatusName(String status, AppLocalizations l10n) => switch (status) {
      'in_place' => l10n.itemStatusInPlace,
      'lent_out' => l10n.itemStatusLentOut,
      'transferred' => l10n.itemStatusTransferred,
      'confiscated' => l10n.itemStatusConfiscated,
      'lost' => l10n.itemStatusLost,
      'discarded' => l10n.itemStatusDiscarded,
      'consumed' => l10n.itemStatusConsumed,
      'sold' => l10n.itemStatusSold,
      _ => status,
    };

/// 有效期"无期限"哨兵值（UI 显示"长期"；提醒逻辑跳过该值）
const kItemUnlimitedDate = kUnlimitedDate;

/// 事件类型显示名（开放字符串，未知值原样显示——spec-items.md §2）
String itemEventTypeName(String type, AppLocalizations l10n) => switch (type) {
      'lend' => l10n.itemEventLend,
      'return' => l10n.itemEventReturn,
      'transfer' => l10n.itemEventTransfer,
      'confiscate' => l10n.itemEventConfiscate,
      'lose' => l10n.itemEventLose,
      'discard' => l10n.itemEventDiscard,
      'consume' => l10n.itemEventConsume,
      'sell' => l10n.itemEventSell,
      'note' => l10n.itemEventNote,
      _ => type,
    };

/// 预置事件类型码（下拉与菜单数据源；文案走 itemEventTypeName）
const itemEventTypeCodes = [
  'lend', 'return', 'transfer', 'confiscate',
  'lose', 'discard', 'consume', 'sell', 'note',
];

/// 操作菜单动作项（终态物品菜单只保留 恢复/备注/历史）；等价于
/// [itemEventTypeCodes] 去掉 note（菜单内单列）
const itemEventMenuActions = ['lend', 'return', 'transfer', 'confiscate', 'lose', 'discard', 'consume', 'sell'];
