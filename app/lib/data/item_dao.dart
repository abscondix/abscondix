import 'package:drift/drift.dart';
import '../core/errors.dart';

import '../core/config.dart';
import '../core/time.dart';
import '../core/uuid.dart';
import 'app_db.dart';
import 'entities.dart';
import 'row_store.dart';
import 'tables.dart';

part 'item_dao.g.dart';

/// 物品域 DAO（H2 单表化重写：读写经 RowStore，方法签名与 v8 一致）。
/// 日期字段为 yyyy-MM-dd 字符串；created_at/updated_at 为 27 字符时刻戳（同步规约）。
/// 终态（transferred/confiscated/lost/discarded/consumed/sold）默认从常规列表隐藏。
@DriftAccessor(tables: [Records])
class ItemDao extends DatabaseAccessor<AppDb> with _$ItemDaoMixin {
  ItemDao(super.attachedDatabase);

  RowStore get _rs => attachedDatabase.rs;

  /// 终态集合（spec §2；status 值开放，此处仅用于列表默认过滤）
  static const terminalStatuses = {
    'transferred', 'confiscated', 'lost', 'discarded', 'consumed', 'sold',
  };

  // ---------- 物品 ----------

  Future<String> insertItem({
    required String kind,
    required String name,
    required String categoryUuid,
    int? returnDays,
    String? tags,
    String? note,
    String? acquiredDate,
    int? priceCents,
    String? locationRoom,
    String? locationSpot,
    String? warrantyUntil,
    String? photoMeta,
    String? issuer,
    String? validUntil,
    bool autoRenew = false,
    int? balanceCents,
    int quantity = kDefaultQuantity,
    String? website,
    String? accountRef,
  }) async {
    if (kind.trim().isEmpty) throw AppException('item_kind_empty', field: 'kind');
    if (name.trim().isEmpty) throw AppException('item_name_empty', field: 'name');
    if (categoryUuid.isEmpty) throw AppException('item_category_empty', field: 'categoryUuid');
    if (quantity < 1) throw AppException('item_quantity_min', field: 'quantity');
    if (returnDays != null && returnDays < 1) {
      throw AppException('item_return_days_min', field: 'returnDays');
    }
    final now = nowUtcIso();
    final uuid = newUuid();
    await _rs.put('items', ItemEntry(
          uuid: uuid,
          createdAt: now,
          updatedAt: now,
          kind: kind,
          name: name,
          categoryUuid: categoryUuid,
          returnDays: returnDays,
          tags: tags,
          note: note,
          acquiredDate: acquiredDate,
          priceCents: priceCents,
          locationRoom: locationRoom,
          locationSpot: locationSpot,
          warrantyUntil: warrantyUntil,
          photoMeta: photoMeta,
          issuer: issuer,
          validUntil: validUntil,
          autoRenew: autoRenew,
          balanceCents: balanceCents,
          quantity: quantity,
          website: website,
          accountRef: accountRef,
        ).toWire());
    return uuid;
  }

  /// 部分更新：仅传非 null 字段；null 表示"不修改"（区别于置空——本域暂不支持清空字段）
  Future<void> updateItem(String uuid,
      {String? name,
      String? note,
      int? priceCents,
      String? locationRoom,
      String? locationSpot,
      String? warrantyUntil,
      int? returnDays,
      String? tags,
      String? acquiredDate,
      String? validUntil,
      bool? autoRenew,
      int? balanceCents,
      String? issuer,
      int? quantity,
      String? photoMeta,
      String? website,
      String? accountRef,
      String? status}) async {
    if (name != null && name.trim().isEmpty) throw AppException('item_name_empty', field: 'name');
    if (status != null && status.trim().isEmpty) {
      throw AppException('item_status_empty', field: 'status');
    }
    if (quantity != null && quantity < 1) throw AppException('item_quantity_min', field: 'quantity');
    final j = await _rs.byUuid('items', uuid);
    if (j == null) return;
    final merged = {
      ...j,
      'name': ?name,
      'note': ?note,
      'location_room': ?locationRoom,
      'location_spot': ?locationSpot,
      'warranty_until': ?warrantyUntil,
      'tags': ?tags,
      'acquired_date': ?acquiredDate,
      'valid_until': ?validUntil,
      'issuer': ?issuer,
      'photo_meta': ?photoMeta,
      'price_cents': ?priceCents,
      'return_days': ?returnDays,
      'balance_cents': ?balanceCents,
      'quantity': ?quantity,
      'status': ?status,
      'auto_renew': ?autoRenew,
      'website': ?website,
      'account_ref': ?accountRef,
      'updated_at': nowUtcIso(),
    };
    await _rs.put('items', merged);
  }

  Future<void> softDeleteItem(String uuid) =>
      _rs.touchDeleted('items', uuid, true, nowUtcIso());

  /// 常规列表：默认隐藏终态与软删；[includeTerminal]=true 全量（历史/筛选场景）
  Stream<List<ItemEntry>> watchItems(
      {String? kind, String? categoryUuid, String? status, bool includeTerminal = false}) {
    return _rs.watch('items').map((rows) {
      final list = [
        for (final j in rows)
          if ((kind == null || j['kind'] == kind) &&
              (categoryUuid == null || j['category_uuid'] == categoryUuid) &&
              (status == null
                  ? (includeTerminal ||
                      !terminalStatuses.contains(j['status'] as String? ?? ''))
                  : j['status'] == status))
            ItemEntry.fromWire(j),
      ]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return list;
    });
  }

  Future<ItemEntry?> itemByUuid(String uuid) async {
    final j = await _rs.byUuid('items', uuid);
    return j == null ? null : ItemEntry.fromWire(j);
  }

  // ---------- 事件（事件驱动状态联动） ----------

  /// 可选状态全集（2026-09-12 手动编辑入口：in_place + 事件映射值域；
  /// 开放字符串——未知值表单兜底置顶显示）
  static const itemDaoStatuses = [
    'in_place', 'lent_out', 'transferred', 'confiscated',
    'lost', 'discarded', 'consumed', 'sold',
  ];

  /// 预置事件 → status 联动映射（spec-items.md §2）。
  /// 映射外的事件类型（note / 自定义）只记事件，不改 status。
  static const eventStatusMap = {
    'lend': 'lent_out',
    'return': 'in_place',
    'transfer': 'transferred',
    'confiscate': 'confiscated',
    'lose': 'lost',
    'discard': 'discarded',
    'consume': 'consumed',
    'sell': 'sold',
  };

  static final _dateRe = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  /// 事件驱动状态联动：写 item_events + 预置映射内事件推进 items.status。
  ///（2026-12-06 深审批注：原「单事务」宣称失实——两次独立 put 非原子，
  /// 中途崩溃=事件已记而 status 未推进（LWW 下以不一致版本上行自愈）；
  /// 事务化排独立批——勿在本注释下误信原子性）
  /// status 变更一律经此入口（spec §2），保证历史可追溯。
  Future<String> applyEvent({
    required String itemUuid,
    required String eventType,
    required String eventDate,
    String? counterparty,
    String? expectedReturnDate,
    String? note,
  }) async {
    if (itemUuid.isEmpty) throw AppException('item_ref_empty', field: 'itemUuid');
    if (eventType.trim().isEmpty) throw AppException('event_type_empty', field: 'eventType');
    if (!_dateRe.hasMatch(eventDate)) {
      throw AppException('event_date_format', field: 'eventDate');
    }
    if (expectedReturnDate != null && !_dateRe.hasMatch(expectedReturnDate)) {
      throw AppException('event_return_date_format', field: 'expectedReturnDate');
    }
    final now = nowUtcIso();
    final item = await itemByUuid(itemUuid);
    if (item == null || item.deleted) {
      throw AppException('item_not_found', field: 'itemUuid');
    }
    final uuid = newUuid();
    await _rs.put('item_events', ItemEventEntry(
          uuid: uuid,
          createdAt: now,
          updatedAt: now,
          itemUuid: itemUuid,
          eventType: eventType,
          eventDate: eventDate,
          counterparty: counterparty,
          expectedReturnDate: expectedReturnDate,
          note: note,
        ).toWire());
    final statusTo = eventStatusMap[eventType];
    if (statusTo != null) {
      final j = await _rs.byUuid('items', itemUuid);
      if (j != null) {
        await _rs.put('items', {...j, 'status': statusTo, 'updated_at': now});
      }
    }
    return uuid;
  }

  /// 终态恢复（找回/收回等）：手动改回状态并自动记 note 事件，历史不删除（spec §2）。
  /// 默认恢复为在库；亦可指定其他非终态。
  Future<String> restoreItem(String itemUuid, {String status = 'in_place', String? note}) async {
    if (itemUuid.isEmpty) throw AppException('item_ref_empty', field: 'itemUuid');
    if (status.trim().isEmpty) throw AppException('item_status_empty', field: 'status');
    final now = nowUtcIso();
    final item = await itemByUuid(itemUuid);
    if (item == null || item.deleted) {
      throw AppException('item_not_found', field: 'itemUuid');
    }
    final uuid = newUuid();
    if (item.status != status) {
      await _rs.put('items', {
        ...item.toWire(),
        'status': status,
        'updated_at': now,
      });
      final restoreNote = [
        '恢复：${item.status} → $status',
        if (note != null && note.trim().isNotEmpty) note.trim(),
      ].join('；');
      await _rs.put('item_events', ItemEventEntry(
            uuid: uuid,
            createdAt: now,
            updatedAt: now,
            itemUuid: itemUuid,
            eventType: 'note',
            // 审查 CR-B3-011：事件日期=本地日（原 substring(0,10) 取 UTC 日——
            // UTC+8 凌晨 0-8 点恢复会记成前一天）
            eventDate: localYmd(DateTime.now()),
            note: restoreNote,
          ).toWire());
    }
    return uuid;
  }

  /// 直接写事件（不联动状态）。业务入口一律走 [applyEvent]；此方法供测试与同步合并用。
  /// 表单整行保存（M1-7 去重：新建/编辑在 UI 侧唯一装配点，语义与
  /// insertItem/updateItem 对表单调用的行为等价）：
  /// - uuid 不存在=新建（校验后整行落库；状态缺省 in_place，由 form 保证）
  /// - 已存在=编辑：非 null 字段写入、null 沿用旧值（tags/kind/owner/组归属
  ///   等表单外字段保留），updated_at 刷新——与 updateItem 的 `?arg` 同语义。
  Future<String> saveItemForm(ItemEntry form) async {
    if (form.kind.trim().isEmpty) throw AppException('item_kind_empty', field: 'kind');
    if (form.name.trim().isEmpty) throw AppException('item_name_empty', field: 'name');
    if (form.categoryUuid.isEmpty) {
      throw AppException('item_category_empty', field: 'categoryUuid');
    }
    if (form.quantity < 1) throw AppException('item_quantity_min', field: 'quantity');
    if (form.returnDays != null && form.returnDays! < 1) {
      throw AppException('item_return_days_min', field: 'returnDays');
    }
    if (form.status.trim().isEmpty) {
      throw AppException('item_status_empty', field: 'status');
    }
    final existing = await _rs.byUuid('items', form.uuid);
    if (existing == null) {
      await _rs.put('items', form.toWire());
      return form.uuid;
    }
    final merged = {
      ...existing,
      'name': form.name,
      'quantity': form.quantity,
      'auto_renew': form.autoRenew,
      'photo_meta': form.photoMeta,
      'status': form.status,
      if (form.returnDays != null) 'return_days': form.returnDays,
      if (form.note != null) 'note': form.note,
      if (form.acquiredDate != null) 'acquired_date': form.acquiredDate,
      if (form.priceCents != null) 'price_cents': form.priceCents,
      if (form.locationRoom != null) 'location_room': form.locationRoom,
      if (form.locationSpot != null) 'location_spot': form.locationSpot,
      if (form.warrantyUntil != null) 'warranty_until': form.warrantyUntil,
      if (form.issuer != null) 'issuer': form.issuer,
      if (form.validUntil != null) 'valid_until': form.validUntil,
      if (form.balanceCents != null) 'balance_cents': form.balanceCents,
      if (form.website != null) 'website': form.website,
      if (form.accountRef != null) 'account_ref': form.accountRef,
      'updated_at': nowUtcIso(),
    };
    await _rs.put('items', merged);
    return form.uuid;
  }

  Future<String> insertItemEvent({
    required String itemUuid,
    required String eventType,
    required String eventDate,
    String? counterparty,
    String? expectedReturnDate,
    String? note,
  }) async {
    if (itemUuid.isEmpty) throw AppException('item_ref_empty', field: 'itemUuid');
    if (eventType.trim().isEmpty) throw AppException('event_type_empty', field: 'eventType');
    final now = nowUtcIso();
    final uuid = newUuid();
    await _rs.put('item_events', ItemEventEntry(
          uuid: uuid,
          createdAt: now,
          updatedAt: now,
          itemUuid: itemUuid,
          eventType: eventType,
          eventDate: eventDate,
          counterparty: counterparty,
          expectedReturnDate: expectedReturnDate,
          note: note,
        ).toWire());
    return uuid;
  }

  /// 事件历史（新→旧；同 created_at 时按 uuid 次级排序保证稳定——同步乱序到达时常见）
  Stream<List<ItemEventEntry>> watchItemEvents(String itemUuid) {
    return _rs.watch('item_events').map((rows) {
      final list = [
        for (final j in rows)
          if (j['item_uuid'] == itemUuid) ItemEventEntry.fromWire(j),
      ]..sort((a, b) {
          final c = b.createdAt.compareTo(a.createdAt);
          return c != 0 ? c : b.uuid.compareTo(a.uuid);
        });
      return list;
    });
  }

  // ---------- 到期提醒（四类截止日列表头部提示；内存计算） ----------

  static const _unlimitedDate = kUnlimitedDate;

  /// 提醒：截止日 ≤ 今天+[aheadDays]（含已逾期）。七类：
  /// warranty(保修到期) / valid(有效期至，跳过无期限哨兵) /
  /// return_due(约定归还，仅 lent_out 且取最新 lend 事件) / trial(退货试用=购入日+天数)
  /// ——保单/订阅三件（2026-09-14 批，零迁移=现有字段+开放事件组合）：
  /// premium(自动续费将至=auto_renew 且 valid 窗口内) / grace(已过期仍开自动续
  /// =疑似扣款失败进宽限) / claim(理赔报案时效=最新 claim 出险事件+N 天)。
  Stream<List<ItemReminder>> watchReminders({int aheadDays = kReminderAheadDays}) {
    final events = _rs.watch('item_events');
    String? lastSig;
    List<ItemReminder>? lastOut;
    return _rs.watch('items').asyncMap((iRows) async {
      final eRows = await events.first;
      // 审查 CR-B3-015：records 物理表任意写（含记账流水）都会让本流重发——
      // 行签名（uuid+updated_at ∪ 本地日）未变时复用上次结果（同实例经
      // distinct 抑制重发），避免无关写入触发全量解密/排序/映射重算；
      // 跨日/行变更强制重算（提醒随日期推进）。
      final sig = _reminderSignature(iRows, eRows);
      if (sig == lastSig && lastOut != null) return lastOut!;
      lastSig = sig;
      final out = _computeReminders(
        [for (final j in iRows) ItemEntry.fromWire(j)],
        [for (final j in eRows) ItemEventEntry.fromWire(j)],
        aheadDays,
      );
      lastOut = out;
      return out;
    }).distinct();
  }

  /// 提醒重算签名（审查 CR-B3-015）：行集 uuid+updated_at ∪ 本地日。
  String _reminderSignature(
      List<Map<String, Object?>> iRows, List<Map<String, Object?>> eRows) {
    final b = StringBuffer(localYmd(DateTime.now()));
    for (final r in iRows) {
      b.write('|i:${r['uuid']}:${r['updated_at']}');
    }
    for (final r in eRows) {
      b.write('|e:${r['uuid']}:${r['updated_at']}');
    }
    return b.toString();
  }

  List<ItemReminder> _computeReminders(
      List<ItemEntry> items, List<ItemEventEntry> events, int aheadDays) {
    final today = DateTime.now();
    final horizon = localYmd(today.add(Duration(days: aheadDays)));
    // 每物品最新 lend 事件的约定归还日
    final lastLendReturn = <String, String?>{};
    final lendsByItem = <String, List<ItemEventEntry>>{};
    for (final e in events.where((e) => e.eventType == 'lend')) {
      lendsByItem.putIfAbsent(e.itemUuid, () => []).add(e);
    }
    for (final e in lendsByItem.entries) {
      final sorted = e.value..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      lastLendReturn[e.key] = sorted.last.expectedReturnDate;
    }
    // 保单/订阅：claim（出险）事件（理赔报案时效锚点；开放事件类型）。
    // 规则=claim 为该物品**最新事件**才提醒（用户报案/结案后再记任何事件即
    // 自动消解——事件驱动，无需额外状态字段）
    final lastClaim = <String, ItemEventEntry>{};
    final lastEventAt = <String, String>{};
    for (final e in events) {
      final prev = lastEventAt[e.itemUuid];
      if (prev == null || e.createdAt.compareTo(prev) > 0) {
        lastEventAt[e.itemUuid] = e.createdAt;
      }
    }
    for (final e in events.where((e) => e.eventType == 'claim')) {
      if (lastEventAt[e.itemUuid] == e.createdAt) {
        lastClaim[e.itemUuid] = e; // claim 即最后事件
      }
    }
    final todayYmd = localYmd(today);

    ItemReminder? mk(String uuid, String name, String type, String? deadline) {
      if (deadline == null || deadline.isEmpty || deadline == _unlimitedDate) return null;
      if (deadline.compareTo(horizon) > 0) return null; // 窗口外
      return ItemReminder(itemUuid: uuid, itemName: name, type: type, deadline: deadline);
    }

    final out = <ItemReminder>[];
    for (final item in items) {
      final isTerminal = terminalStatuses.contains(item.status);
      if (!isTerminal) {
        final trialDeadline = (item.acquiredDate == null || item.returnDays == null)
            ? null
            : ymdPlusDays(item.acquiredDate!, item.returnDays!);
        for (final rem in [
          mk(item.uuid, item.name, 'warranty', item.warrantyUntil),
          mk(item.uuid, item.name, 'valid', item.validUntil),
          mk(item.uuid, item.name, 'trial', trialDeadline),
        ]) {
          if (rem != null) out.add(rem);
        }
      }
      if (item.status == 'lent_out') {
        final rem = mk(item.uuid, item.name, 'return_due', lastLendReturn[item.uuid]);
        if (rem != null) out.add(rem);
      }
      // 保单/订阅三件（2026-09-14）：
      if (item.autoRenew && item.validUntil != null && item.validUntil!.isNotEmpty
          && item.validUntil != _unlimitedDate) {
        final v = item.validUntil!;
        if (v.compareTo(horizon) <= 0 && v.compareTo(todayYmd) >= 0) {
          // ① 缴费：自动续费窗口内将扣款（与 valid 并存——语义不同：一个是
          // 有效期将至，一个是"将自动扣款请确认余额"）
          out.add(ItemReminder(
              itemUuid: item.uuid, itemName: item.name, type: 'premium', deadline: v));
        } else if (v.compareTo(todayYmd) < 0) {
          // ② 宽限：已过期但自动续费仍开——疑似扣款失败，请确认（宽限期语义）
          out.add(ItemReminder(
              itemUuid: item.uuid, itemName: item.name, type: 'grace', deadline: v));
        }
      }
      final claim = lastClaim[item.uuid];
      if (claim != null) {
        // ③ 理赔报案时效：出险日起 N 天内报案（N=config 参数，险种相关取保守
        // 默认）；claim 为最后事件期间持续提醒（逾期也显示=时效已过需尽快）
        final deadline = ymdPlusDays(claim.eventDate, claimReportDays());
        out.add(ItemReminder(
            itemUuid: item.uuid, itemName: item.name, type: 'claim', deadline: deadline));
      }
    }
    out.sort((a, b) => a.deadline.compareTo(b.deadline)); // 逾期最多在前
    return out;
  }

  // ---------- 分类 ----------

  /// 分类树（按 kind 过滤；一级+二级排序：sortOrder, name）
  Stream<List<ItemCategory>> watchItemCategories({String? kind}) {
    return _rs.watch('item_categories').map((rows) {
      final list = [
        for (final j in rows)
          if (kind == null || j['kind'] == kind) ItemCategory.fromWire(j),
      ]..sort((a, b) {
          final c = a.kind.compareTo(b.kind);
          if (c != 0) return c;
          final s = a.sortOrder.compareTo(b.sortOrder);
          return s != 0 ? s : a.name.compareTo(b.name);
        });
      return list;
    });
  }

  /// 现存 kind 集合（新建物品下拉/建新树校验用）
  Future<Set<String>> scanKinds() async {
    final rows = await _rs.scan('item_categories');
    return rows
        .where((c) => c['deleted'] != true)
        .map((c) => c['kind'] as String)
        .toSet();
  }

  Future<String> insertItemCategory({
    required String kind,
    required String name,
    String? parentUuid,
    int sortOrder = 0,
  }) async {
    if (name.trim().isEmpty) throw AppException('icat_name_empty', field: 'name');
    if (kind.trim().isEmpty) throw AppException('item_kind_empty', field: 'kind');
    final now = nowUtcIso();
    final uuid = newUuid();
    await _rs.put('item_categories', ItemCategory(
          uuid: uuid,
          createdAt: now,
          updatedAt: now,
          kind: kind,
          parentUuid: parentUuid,
          name: name,
          sortOrder: sortOrder,
        ).toWire());
    return uuid;
  }

  Future<void> renameItemCategory(String uuid, String newName) async {
    final j = await _rs.byUuid('item_categories', uuid);
    if (j == null) return;
    await _rs.put('item_categories', {...j, 'name': newName, 'updated_at': nowUtcIso()});
  }

  Future<void> disableItemCategory(String uuid) =>
      _rs.touchDeleted('item_categories', uuid, true, nowUtcIso());
}

/// 到期提醒条目。type: warranty/valid/return_due/trial；deadline 为 yyyy-MM-dd。
class ItemReminder {
  final String itemUuid;
  final String itemName;
  final String type;
  final String deadline;

  const ItemReminder(
      {required this.itemUuid, required this.itemName, required this.type, required this.deadline});

  /// 相对今天：负=已逾期 N 天；0=今天；正=剩 N 天
  int get daysLeft =>
      DateTime.parse(deadline).difference(DateTime.parse(localYmd(DateTime.now()))).inDays;
}
