/// 业务实体 PODO（H2，schema v9）：records 单表化后，业务字段进 payload、
/// 白名单字段在行上；本文件实体=两者合一，**字段名与原 drift 数据类完全一致**
/// （下游 UI/统计代码零改动）。wire 序列化 = snake_case（同步契约 v3/v4、
/// JSON 导入导出、seed 同源格式）。
library;

/// camelCase（drift toJson / JSON 导出格式，与既有备份文件兼容）↔ snake_case
/// （wire 同步契约 / payload 存储格式）键名转换。
final _upperRe = RegExp('[A-Z]');
final _snakeRe = RegExp('_([a-z])');

Map<String, Object?> camelToSnakeKeys(Map<String, dynamic> j) => {
      for (final e in j.entries)
        e.key.replaceAllMapped(_upperRe, (m) => '_${m.group(0)!.toLowerCase()}'): e.value,
    };

Map<String, Object?> snakeToCamelKeys(Map<String, Object?> j) => {
      for (final e in j.entries)
        e.key.replaceAllMapped(_snakeRe, (m) => m.group(1)!.toUpperCase()): e.value,
    };

class Book {
  Book({
    required this.uuid,
    this.ownerId = 'me',
    required this.createdAt,
    required this.updatedAt,
    this.deleted = false,
    required this.name,
    this.currency = 'CNY',
    this.note,
    this.groupId,
    this.status = 'on',
  });

  final String uuid;
  final String ownerId;
  final String createdAt;
  final String updatedAt;
  final bool deleted;
  final String name;
  final String currency;
  final String? note;

  /// 家庭共享组归属（批4）：非空=已共享到该组（列字段，不入 payload）
  final String? groupId;

  /// 可用性三态（2026-11-07 记账域重构批）：on=显示（默认）/hidden=隐藏
  /// （浏览统计不进，记账仍可选）/off=关闭（彻底不可用必隐藏；数据保留）
  final String status;

  static Book fromWire(Map<String, Object?> j) => Book(
        uuid: j['uuid'] as String,
        ownerId: j['owner_id'] as String? ?? 'me',
        createdAt: j['created_at'] as String,
        updatedAt: j['updated_at'] as String,
        deleted: j['deleted'] as bool? ?? false,
        name: j['name'] as String,
        currency: j['currency'] as String? ?? 'CNY',
        note: j['note'] as String?,
        groupId: j['group_id'] as String?,
        status: j['status'] as String? ?? 'on',
      );

  Map<String, Object?> toWire() => {
        'uuid': uuid,
        'owner_id': ownerId,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'deleted': deleted,
        'name': name,
        'currency': currency,
        'note': note,
        'status': status,
      };
}

class Category {
  Category({
    required this.uuid,
    this.ownerId = 'me',
    required this.createdAt,
    required this.updatedAt,
    this.deleted = false,
    this.parentUuid,
    required this.name,
    required this.kind,
    this.sortOrder = 0,
    this.icon,
    this.fixedFlag = false,
  });

  final String uuid;
  final String ownerId;
  final String createdAt;
  final String updatedAt;
  final bool deleted;
  final String? parentUuid;
  final String name;
  final String kind; // 'expense' | 'income'
  final int sortOrder;
  final String? icon;

  /// 固定支出标记（2026-11-07 记账域重构批）：支出分层用——房租水电保险
  /// 订阅等周期性刚性支出=true；概览「成本结构」按此分固定/变动两层。
  final bool fixedFlag;

  static Category fromWire(Map<String, Object?> j) => Category(
        uuid: j['uuid'] as String,
        ownerId: j['owner_id'] as String? ?? 'me',
        createdAt: j['created_at'] as String,
        updatedAt: j['updated_at'] as String,
        deleted: j['deleted'] as bool? ?? false,
        parentUuid: j['parent_uuid'] as String?,
        name: j['name'] as String,
        kind: j['kind'] as String,
        sortOrder: (j['sort_order'] as num?)?.toInt() ?? 0,
        icon: j['icon'] as String?,
      
        fixedFlag: j['fixed_flag'] as bool? ?? false,
      );

  Map<String, Object?> toWire() => {
        'uuid': uuid,
        'owner_id': ownerId,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'deleted': deleted,
        'parent_uuid': parentUuid,
        'name': name,
        'kind': kind,
        'sort_order': sortOrder,
        'icon': icon,
        'fixed_flag': fixedFlag,
      };
}

class TransactionEntry {
  TransactionEntry({
    required this.uuid,
    this.ownerId = 'me',
    required this.createdAt,
    required this.updatedAt,
    this.deleted = false,
    required this.bookUuid,
    required this.categoryUuid,
    required this.kind,
    required this.amount,
    this.currency = 'CNY',
    this.note,
    this.tags,
    required this.occurredAt,
    this.accountUuid,
    this.transferToAccountUuid,
    this.transferToAmount,
    this.transferRateX10000,
    this.groupId,
    this.memberUuid,
  });

  final String uuid;
  final String ownerId;
  final String createdAt;
  final String updatedAt;
  final bool deleted;
  final String bookUuid;
  final String categoryUuid;

  /// 'expense' | 'income' | 'adjust_in' | 'adjust_out' | 'transfer_out'
  final String kind;

  /// 金额，整数分，恒为正数，方向由 kind 决定；
  /// adjust_in/out 为期初/对账调整（不进收支统计，只影响账户余额）
  final int amount;
  final String currency;
  final String? note;

  /// JSON 数组字符串，如 '["午餐","加班"]'
  final String? tags;

  /// 业务时间：交易发生时刻（UTC ISO8601），与 createdAt 严格区分
  final String occurredAt;
  final String? accountUuid;

  // 转账/换汇（单条流水承载一次转账）：kind='transfer_out' 时为转出视角
  final String? transferToAccountUuid;
  final int? transferToAmount;
  final int? transferRateX10000;

  /// 家庭共享组归属（批4）：非空=家庭共享流水（列字段，不入 payload）
  final String? groupId;

  /// 记账成员（2026-12-06 负责人需求「这笔钱是我本人还是父母/配偶/孩子
  /// 用的」）：members 表行 uuid；null=未指定（兼容存量+不选即本人语义）
  final String? memberUuid;

  static TransactionEntry fromWire(Map<String, Object?> j) => TransactionEntry(
        uuid: j['uuid'] as String,
        ownerId: j['owner_id'] as String? ?? 'me',
        createdAt: j['created_at'] as String,
        updatedAt: j['updated_at'] as String,
        deleted: j['deleted'] as bool? ?? false,
        bookUuid: j['book_uuid'] as String,
        categoryUuid: j['category_uuid'] as String,
        kind: j['kind'] as String,
        amount: (j['amount'] as num).toInt(),
        currency: j['currency'] as String? ?? 'CNY',
        note: j['note'] as String?,
        tags: j['tags'] as String?,
        occurredAt: j['occurred_at'] as String,
        accountUuid: j['account_uuid'] as String?,
        transferToAccountUuid: j['transfer_to_account_uuid'] as String?,
        transferToAmount: (j['transfer_to_amount'] as num?)?.toInt(),
        transferRateX10000: (j['transfer_rate_x10000'] as num?)?.toInt(),
        groupId: j['group_id'] as String?,
        memberUuid: j['member_uuid'] as String?,
      );

  Map<String, Object?> toWire() => {
        'uuid': uuid,
        'owner_id': ownerId,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'deleted': deleted,
        'book_uuid': bookUuid,
        'category_uuid': categoryUuid,
        'kind': kind,
        'amount': amount,
        'currency': currency,
        'note': note,
        'tags': tags,
        'occurred_at': occurredAt,
        'account_uuid': accountUuid,
        'transfer_to_account_uuid': transferToAccountUuid,
        'transfer_to_amount': transferToAmount,
        'transfer_rate_x10000': transferRateX10000,
        if (memberUuid != null) 'member_uuid': memberUuid,
      };
}

class AccountEntry {
  AccountEntry({
    required this.uuid,
    this.ownerId = 'me',
    required this.createdAt,
    required this.updatedAt,
    this.deleted = false,
    required this.name,
    required this.kind,
    this.currency = 'CNY',
    this.institution,
    this.sortOrder = 0,
    this.note,
    this.status = 'on',
  });

  final String uuid;
  final String ownerId;
  final String createdAt;
  final String updatedAt;
  final bool deleted;
  final String name;
  final String kind; // savings / credit / virtual / counterparty（往来——
  /// 公司垫付/借出借入的对手方虚拟账户：转账进出，余额=净应收(+)净应付(-)）

  /// 可用性三态（同 Book.status）
  final String status;
  final String currency;
  final String? institution;
  final int sortOrder;
  final String? note;

  static AccountEntry fromWire(Map<String, Object?> j) => AccountEntry(
        uuid: j['uuid'] as String,
        ownerId: j['owner_id'] as String? ?? 'me',
        createdAt: j['created_at'] as String,
        updatedAt: j['updated_at'] as String,
        deleted: j['deleted'] as bool? ?? false,
        name: j['name'] as String,
        kind: j['kind'] as String,
        currency: j['currency'] as String? ?? 'CNY',
        institution: j['institution'] as String?,
        sortOrder: (j['sort_order'] as num?)?.toInt() ?? 0,
        note: j['note'] as String?,
        status: j['status'] as String? ?? 'on',
      );

  Map<String, Object?> toWire() => {
        'uuid': uuid,
        'owner_id': ownerId,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'deleted': deleted,
        'name': name,
        'kind': kind,
        'currency': currency,
        'institution': institution,
        'sort_order': sortOrder,
        'note': note,
        'status': status,
      };
}

class ItemEntry {
  ItemEntry({
    required this.uuid,
    this.ownerId = 'me',
    required this.createdAt,
    required this.updatedAt,
    this.deleted = false,
    required this.kind,
    required this.name,
    required this.categoryUuid,
    this.status = 'in_place',
    this.quantity = 1,
    this.returnDays,
    this.tags,
    this.note,
    this.acquiredDate,
    this.priceCents,
    this.locationRoom,
    this.locationSpot,
    this.warrantyUntil,
    this.photoMeta,
    this.issuer,
    this.validUntil,
    this.autoRenew = false,
    this.balanceCents,
    this.website,
    this.accountRef,
    this.groupId,
  });

  final String uuid;
  final String ownerId;
  final String createdAt;
  final String updatedAt;
  final bool deleted;
  final String kind; // 'physical' | 'virtual' | ...（开放）
  final String name;
  final String categoryUuid;
  final String status;
  final int quantity;
  final int? returnDays;
  final String? tags;
  final String? note;
  final String? acquiredDate; // yyyy-MM-dd
  final int? priceCents;
  final String? locationRoom;
  final String? locationSpot;
  final String? warrantyUntil; // yyyy-MM-dd
  final String? photoMeta; // 照片元数据 JSON（H2 后含密文 FEK）
  final String? issuer;
  final String? validUntil; // yyyy-MM-dd；9999-12-31=长期哨兵
  final bool autoRenew;
  final int? balanceCents;
  final String? website;
  final String? accountRef;

  /// 家庭共享组归属（V2b）：非空=共享物品（列字段，不入 payload）
  final String? groupId;

  static ItemEntry fromWire(Map<String, Object?> j) => ItemEntry(
        uuid: j['uuid'] as String,
        ownerId: j['owner_id'] as String? ?? 'me',
        createdAt: j['created_at'] as String,
        updatedAt: j['updated_at'] as String,
        deleted: j['deleted'] as bool? ?? false,
        kind: j['kind'] as String,
        name: j['name'] as String,
        categoryUuid: j['category_uuid'] as String,
        status: j['status'] as String? ?? 'in_place',
        quantity: (j['quantity'] as num?)?.toInt() ?? 1,
        returnDays: (j['return_days'] as num?)?.toInt(),
        tags: j['tags'] as String?,
        note: j['note'] as String?,
        acquiredDate: j['acquired_date'] as String?,
        priceCents: (j['price_cents'] as num?)?.toInt(),
        locationRoom: j['location_room'] as String?,
        locationSpot: j['location_spot'] as String?,
        warrantyUntil: j['warranty_until'] as String?,
        photoMeta: j['photo_meta'] as String?,
        issuer: j['issuer'] as String?,
        validUntil: j['valid_until'] as String?,
        autoRenew: j['auto_renew'] as bool? ?? false,
        balanceCents: (j['balance_cents'] as num?)?.toInt(),
        website: j['website'] as String?,
        accountRef: j['account_ref'] as String?,
        groupId: j['group_id'] as String?,
      );

  Map<String, Object?> toWire() => {
        'uuid': uuid,
        'owner_id': ownerId,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'deleted': deleted,
        'kind': kind,
        'name': name,
        'category_uuid': categoryUuid,
        'status': status,
        'quantity': quantity,
        'return_days': returnDays,
        'tags': tags,
        'note': note,
        'acquired_date': acquiredDate,
        'price_cents': priceCents,
        'location_room': locationRoom,
        'location_spot': locationSpot,
        'warranty_until': warrantyUntil,
        'photo_meta': photoMeta,
        'issuer': issuer,
        'valid_until': validUntil,
        'auto_renew': autoRenew,
        'balance_cents': balanceCents,
        'website': website,
        'account_ref': accountRef,
      };
}

class ItemEventEntry {
  ItemEventEntry({
    required this.uuid,
    this.ownerId = 'me',
    required this.createdAt,
    required this.updatedAt,
    this.deleted = false,
    required this.itemUuid,
    required this.eventType,
    this.counterparty,
    required this.eventDate,
    this.expectedReturnDate,
    this.note,
  });

  final String uuid;
  final String ownerId;
  final String createdAt;
  final String updatedAt;
  final bool deleted;
  final String itemUuid;
  final String eventType;
  final String? counterparty;
  final String eventDate; // yyyy-MM-dd
  final String? expectedReturnDate;
  final String? note;

  static ItemEventEntry fromWire(Map<String, Object?> j) => ItemEventEntry(
        uuid: j['uuid'] as String,
        ownerId: j['owner_id'] as String? ?? 'me',
        createdAt: j['created_at'] as String,
        updatedAt: j['updated_at'] as String,
        deleted: j['deleted'] as bool? ?? false,
        itemUuid: j['item_uuid'] as String,
        eventType: j['event_type'] as String,
        counterparty: j['counterparty'] as String?,
        eventDate: j['event_date'] as String,
        expectedReturnDate: j['expected_return_date'] as String?,
        note: j['note'] as String?,
      );

  Map<String, Object?> toWire() => {
        'uuid': uuid,
        'owner_id': ownerId,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'deleted': deleted,
        'item_uuid': itemUuid,
        'event_type': eventType,
        'counterparty': counterparty,
        'event_date': eventDate,
        'expected_return_date': expectedReturnDate,
        'note': note,
      };
}

class ItemCategory {
  ItemCategory({
    required this.uuid,
    this.ownerId = 'me',
    required this.createdAt,
    required this.updatedAt,
    this.deleted = false,
    required this.kind,
    this.parentUuid,
    required this.name,
    this.sortOrder = 0,
    this.icon,
  });

  final String uuid;
  final String ownerId;
  final String createdAt;
  final String updatedAt;
  final bool deleted;
  final String kind;
  final String? parentUuid;
  final String name;
  final int sortOrder;
  final String? icon;

  static ItemCategory fromWire(Map<String, Object?> j) => ItemCategory(
        uuid: j['uuid'] as String,
        ownerId: j['owner_id'] as String? ?? 'me',
        createdAt: j['created_at'] as String,
        updatedAt: j['updated_at'] as String,
        deleted: j['deleted'] as bool? ?? false,
        kind: j['kind'] as String,
        parentUuid: j['parent_uuid'] as String?,
        name: j['name'] as String,
        sortOrder: (j['sort_order'] as num?)?.toInt() ?? 0,
        icon: j['icon'] as String?,
      );

  Map<String, Object?> toWire() => {
        'uuid': uuid,
        'owner_id': ownerId,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'deleted': deleted,
        'kind': kind,
        'parent_uuid': parentUuid,
        'name': name,
        'sort_order': sortOrder,
        'icon': icon,
      };
}

/// 相册照片实体（2026-10-16 附件统一批·2b 相册语义重定义）：独立隐私照片
/// 库——每行一张照片（photo_meta 单元素数组，ItemPhotoMetaEntry JSON）；
/// records 路由 `album_photos`（e2eeOnly 密文管道；E2EE 未启用=纯本地）。
/// 业务照片（物品/检查/证件等）不进相册——留在各自记录的附件区。
class AlbumPhotoEntry {
  AlbumPhotoEntry({
    required this.uuid,
    this.ownerId = 'me',
    required this.createdAt,
    required this.updatedAt,
    this.deleted = false,
    required this.photoMeta,
    this.note,
  });

  final String uuid;
  final String ownerId;
  final String createdAt;
  final String updatedAt;
  final bool deleted;

  /// '[{"file":"...","fek":"..."}]'（单元素数组——与 photoMetaTables 管线
  /// 的解析契约一致：PhotoBlobSyncer/FEK 迁移/孤儿清理均按数组解析）
  final String photoMeta;
  final String? note; // 可选备注（全屏查看页显示）

  static AlbumPhotoEntry fromWire(Map<String, Object?> j) => AlbumPhotoEntry(
        uuid: j['uuid'] as String,
        ownerId: j['owner_id'] as String? ?? 'me',
        createdAt: j['created_at'] as String,
        updatedAt: j['updated_at'] as String,
        deleted: j['deleted'] as bool? ?? false,
        photoMeta: j['photo_meta'] as String? ?? '[]',
        note: j['note'] as String?,
      );

  Map<String, Object?> toWire() => {
        'uuid': uuid,
        'owner_id': ownerId,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'deleted': deleted,
        'photo_meta': photoMeta,
        'note': note,
      };
}

/// 记账成员（2026-12-06 负责人需求：记一笔时可标记「本人/父母/配偶/孩子」
/// 等成员——这笔钱为谁而花）。members 表行（RowStore 密文管道，e2eeOnly
/// 集）；预置常用成员+行内自建；流水经 member_uuid 引用（null=未指定）。
class MemberEntry {
  MemberEntry({
    required this.uuid,
    this.ownerId = 'me',
    required this.createdAt,
    required this.updatedAt,
    this.deleted = false,
    required this.name,
    this.sortOrder = 0,
  });

  final String uuid;
  final String ownerId;
  final String createdAt;
  final String updatedAt;
  final bool deleted;
  final String name;
  final int sortOrder;

  static MemberEntry fromWire(Map<String, Object?> j) => MemberEntry(
        uuid: j['uuid'] as String,
        ownerId: j['owner_id'] as String? ?? 'me',
        createdAt: j['created_at'] as String,
        updatedAt: j['updated_at'] as String,
        deleted: j['deleted'] as bool? ?? false,
        name: j['name'] as String,
        sortOrder: (j['sort_order'] as num?)?.toInt() ?? 0,
      );

  Map<String, Object?> toWire() => {
        'uuid': uuid,
        'owner_id': ownerId,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'deleted': deleted,
        'name': name,
        'sort_order': sortOrder,
      };
}
