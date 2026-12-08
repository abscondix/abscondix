import 'package:drift/drift.dart';

import '../core/time.dart';
import '../core/uuid.dart';
import 'app_db.dart';
import 'row_store.dart';
import 'tables.dart';

part 'place_fav_dao.g.dart';

/// 地点收藏条目（v1.3 N2 重做版，2026-10-06 拍板：地图式收藏——收藏饭馆、
/// 秘密地点等"地点本身"；名称+备注+分组。与物品位置词典**无关**（先不联动
/// 物品位置建议——用户明示"太杂乱"）。records 路由 'place_favs'，E2EE 密文
/// 管道同步（有价值个人数据，多端一致）。
class PlaceFav {
  final String uuid;
  final String ownerId;
  final String createdAt;
  final String updatedAt;
  final bool deleted;

  /// 地点名称（必填，如「老王火锅」）
  final String name;

  /// 备注（可选，如「周三半价」）
  final String? note;

  /// 分组名（可选，null=未分组；自由文本——分组=行上的标签，非独立实体）
  final String? group;

  /// 地址（可选，2026-10-06 验收批：地图式收藏的本体——文字地址，
  /// 点击可唤起系统地图 app 导航（高德/百度/Apple/Google））
  final String? address;

  /// 经纬度（2026-10-15 地图联动批：微度整数 e6；有坐标=精确导航，
  /// 无=按地址搜索。来源：地图 app 长按复制/粘贴）
  final int? latE6;
  final int? lngE6;

  const PlaceFav({
    required this.uuid,
    this.ownerId = 'me',
    required this.createdAt,
    required this.updatedAt,
    this.deleted = false,
    required this.name,
    this.note,
    this.group,
    this.address,
    this.latE6,
    this.lngE6,
  });

  static PlaceFav fromWire(Map<String, Object?> j) => PlaceFav(
        uuid: j['uuid'] as String,
        ownerId: j['owner_id'] as String? ?? 'me',
        createdAt: j['created_at'] as String,
        updatedAt: j['updated_at'] as String,
        deleted: j['deleted'] as bool? ?? false,
        name: j['name'] as String,
        note: (j['note'] as String?)?.trim().isEmpty == true ? null : j['note'] as String?,
        group: (j['group'] as String?)?.trim().isEmpty == true ? null : j['group'] as String?,
        address: (j['addr'] as String?)?.trim().isEmpty == true
            ? null
            : j['addr'] as String?,
        // 经纬度（2026-10-15 地图联动批：微度整数 e6——避免浮点；旧行无字段=null
        latE6: (j['lat_e6'] as num?)?.toInt(),
        lngE6: (j['lng_e6'] as num?)?.toInt(),
      );

  Map<String, Object?> toWire() => {
        'uuid': uuid,
        'owner_id': ownerId,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'deleted': deleted,
        'name': name,
        'note': note,
        'group': group,
        'addr': address,
        'lat_e6': latE6,
        'lng_e6': lngE6,
      };
}

/// 地点收藏 DAO（v1.3 N2）：CRUD/软删/分组列举。
@DriftAccessor(tables: [Records])
class PlaceFavDao extends DatabaseAccessor<AppDb> with _$PlaceFavDaoMixin {
  PlaceFavDao(super.attachedDatabase);

  static const table = 'place_favs';

  RowStore get _rs => attachedDatabase.rs;

  /// 新增（返回 uuid）；name 必填非空。
  Future<String> insert(
      {required String name, String? note, String? group, String? address,
      int? latE6, int? lngE6}) async {
    final n = name.trim();
    if (n.isEmpty) {
      throw ArgumentError('地点名称不能为空');
    }
    final now = nowUtcIso();
    final uuid = newUuid();
    await _rs.put(table, {
      'uuid': uuid,
      'owner_id': 'me',
      'created_at': now,
      'updated_at': now,
      'deleted': false,
      'name': n,
      'note': (note ?? '').trim().isEmpty ? null : note!.trim(),
      'group': (group ?? '').trim().isEmpty ? null : group!.trim(),
      'addr': (address ?? '').trim().isEmpty ? null : address!.trim(),
      'lat_e6': latE6,
      'lng_e6': lngE6,
    });
    return uuid;
  }

  /// 全部收藏（未删）：分组升序（null=未分组排最后）→ 组内名称字典序。
  /// payload 密文不可 SQL 排序——本地排序。
  Stream<List<PlaceFav>> watchAll() {
    return _rs.watch(table).map((rows) {
      final list = rows.map(PlaceFav.fromWire).where((p) => !p.deleted).toList()
        ..sort((a, b) {
          final ga = a.group ?? '\uffff';
          final gb = b.group ?? '\uffff';
          final c = ga.compareTo(gb);
          return c != 0 ? c : a.name.compareTo(b.name);
        });
      return list;
    });
  }

  /// 已有分组名集合（去重升序；分组建议 chips 用）
  Future<List<String>> groups() async {
    final rows = await _rs.scan(table);
    return {
      for (final j in rows)
        if (j['deleted'] != true)
          if (((j['group'] as String?) ?? '').trim().isNotEmpty)
            (j['group'] as String).trim(),
    }.toList()
      ..sort();
  }

  Future<void> updateEntry(String uuid,
      {required String name, String? note, String? group, String? address,
      int? latE6, int? lngE6}) async {
    final j = await _rs.byUuid(table, uuid);
    if (j == null) return;
    final n = name.trim();
    if (n.isEmpty) {
      throw ArgumentError('地点名称不能为空');
    }
    await _rs.put(table, {
      ...j,
      'name': n,
      'note': (note ?? '').trim().isEmpty ? null : note!.trim(),
      'group': (group ?? '').trim().isEmpty ? null : group!.trim(),
      'addr': (address ?? '').trim().isEmpty ? null : address!.trim(),
      'lat_e6': latE6,
      'lng_e6': lngE6,
      'updated_at': nowUtcIso(),
    });
  }

  Future<void> softDelete(String uuid) =>
      _rs.touchDeleted(table, uuid, true, nowUtcIso());
}
