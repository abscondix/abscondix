import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../../core/business_data.dart';
import '../../core/config.dart' show locFavMax;
import '../../core/seed_locale.dart';
import '../../data/app_db.dart';

/// 收藏的地点（v1.3 N2 地点收藏）：房间+可选收纳的组合——一键回填两格的
/// 速选单元。相等性按 (room, spot?) 归一比较（空 spot 与 null 同义）。
class LocationFav {
  final String room;
  final String? spot;

  const LocationFav(this.room, this.spot);

  LocationFav.fromJson(Map<String, dynamic> j)
      : room = j['room'] as String,
        spot = j['spot'] as String?;

  Map<String, dynamic> toJson() =>
      {'room': room, if (spot != null && spot!.isNotEmpty) 'spot': spot};

  @override
  bool operator ==(Object other) =>
      other is LocationFav &&
      other.room == room &&
      (other.spot ?? '') == (spot ?? '');

  @override
  int get hashCode => Object.hash(room, spot ?? '');

  @override
  String toString() => 'LocationFav($room${spot == null ? '' : '·$spot'})';
}

/// 位置词典数据（不可变快照）。
class LocationDictData {
  final List<String> rooms;
  final Map<String, List<String>> spots;

  /// 收藏地点（仅本设备：词典本身是本地偏好，不同步）。
  final List<LocationFav> favs;

  const LocationDictData(
      {this.rooms = const [], this.spots = const {}, this.favs = const []});

  List<String> spotsOf(String room) => spots[room] ?? const [];

  /// 当前(房间+收纳)组合是否已收藏（收藏判定单一口径：LocationFav 相等）。
  bool isFavorite(String room, String? spot) =>
      favs.contains(LocationFav(room, spot));
}

/// 单语种种子集（rooms + spots）。
class LocationSeeds {
  final List<String> rooms;
  final Map<String, List<String>> spots;

  const LocationSeeds({required this.rooms, required this.spots});

  factory LocationSeeds.fromJson(Map<String, dynamic> j) => LocationSeeds(
        rooms: (j['rooms'] as List).cast<String>().toList(),
        spots: {
          for (final e in (j['spots'] as Map<String, dynamic>).entries)
            e.key: (e.value as List).cast<String>().toList(),
        },
      );
}

/// 业务种子目录（zh/en 两套；来源 assets/config/location_seeds.json 或测试注入）。
class LocationSeedCatalog {
  final LocationSeeds zh;
  final LocationSeeds en;

  const LocationSeedCatalog({required this.zh, required this.en});

  factory LocationSeedCatalog.fromJson(Map<String, dynamic> j) =>
      LocationSeedCatalog(
        zh: LocationSeeds.fromJson(j['zh'] as Map<String, dynamic>),
        en: LocationSeeds.fromJson(j['en'] as Map<String, dynamic>),
      );
}

/// 位置词典：房间↔收纳级联预置 + 用户输入记忆。
/// 存本地 meta KV（非业务数据，不参与同步）；删除仅影响"建议"，不动已录入物品。
///
/// 种子数据与代码分离（2026-09-03）：首次播种/迁移/重置所需种子来自
/// [catalog]（注入或资产加载），改数据文件无需改代码重编译。
class LocationDict {
  static const _metaKey = 'item_location_dict';

  /// 词典 schema 版本：v2 = 增「随身」房间及其收纳（增量合并升级）；
  /// v3 = 增「收藏地点」favs（v1.3 N2，缺省空表零迁移）。
  static const _version = 3;

  /// v2 增量房间的 **zh 锚名**（CR-B3-005：其他语言按种子索引对齐取目标
  /// 语言名与收纳，禁止把中文房间名写死进英文用户词典）。
  static const _v2AddRooms = {'随身'};

  final AppDb db;
  final Future<LocationSeedCatalog> Function() _catalogLoader;
  LocationSeedCatalog? _catalog;
  LocationDictData _data = const LocationDictData();

  /// [catalog] 为测试注入用；默认从业务资产文件加载。
  LocationDict(this.db, {LocationSeedCatalog? catalog})
      : _catalogLoader = catalog == null
            ? _loadAssetCatalog
            : (() async => catalog);

  static Future<LocationSeedCatalog> _loadAssetCatalog() async {
    final j = await rootBundle.loadString('$kBusinessDataDir/$kLocationSeedsAsset');
    return LocationSeedCatalog.fromJson(jsonDecode(j) as Map<String, dynamic>);
  }

  Future<LocationSeedCatalog> _ensureCatalog() async =>
      _catalog ??= await _catalogLoader();

  LocationDictData get data => _data;

  Future<void> load() async {
    final catalog = await _ensureCatalog();
    final raw = await db.getMeta(_metaKey);
    if (raw == null) {
      await _seedFromCatalog(catalog);
      return;
    }
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      final ver = (j['v'] as num?)?.toInt() ?? 1;
      var rooms = (j['rooms'] as List).cast<String>().toList();
      var spots = {
        for (final e in (j['spots'] as Map<String, dynamic>).entries)
          e.key: (e.value as List).cast<String>().toList(),
      };
      // v3 增量（N2 地点收藏）：缺 favs 键=旧版本→空表（零迁移）。
      // 解析失败走外层 catch（meta 损坏→种子重建，CR-B3-012 口径）。
      var favs = [
        for (final e in ((j['favs'] as List?) ?? const []))
          LocationFav.fromJson((e as Map).cast<String, dynamic>())
      ];
      if (ver < 2) {
        // v1→v2：合并增量房间（用户此前没见过它，不存在"删了又复活"问题）。
        // 门控 ver<2 而非 ver<当前版本：v3 后若用宽门，v2 老数据会把
        // 「随身」重放合并（重复迁移雷——同 drift 迁移分支纪律，N2 实锚）。
        // CR-B3-005：按 zh 锚名定位种子索引、按当前语言取房间名与收纳——
        // 英文用户得到 'On Me' + 英文收纳，不再混入中文「随身」。
        final useEn = await seedLang(db) != 'zh';
        final seeds = useEn ? catalog.en : catalog.zh;
        final addRooms = <String>{};
        for (final z in _v2AddRooms) {
          final i = catalog.zh.rooms.indexOf(z);
          if (i < 0) continue; // 锚名已不在种子表：无增量可合并
          addRooms.add(
              useEn && i < catalog.en.rooms.length ? catalog.en.rooms[i] : z);
        }
        rooms = rooms.toSet().union(addRooms).toList();
        for (final r in addRooms) {
          spots.putIfAbsent(r, () => List.of(seeds.spots[r] ?? const []));
        }
      }
      _data = LocationDictData(rooms: rooms, spots: spots, favs: favs);
      if (ver < _version) await _save(_version);
    } catch (_) {
      // 审查 CR-B3-012：meta 损坏（JSON/结构畸形）→ 回退种子重建；旧行为
      // 异常逃逸为未捕获异步错误，位置建议永久加载不出且无任何提示。
      await _seedFromCatalog(catalog);
    }
  }

  /// 按当前 UI 语言播种词典（首次安装 / meta 损坏回退共用）。
  Future<void> _seedFromCatalog(LocationSeedCatalog catalog) async {
    final useEn = await seedLang(db) != 'zh';
    final seeds = useEn ? catalog.en : catalog.zh;
    _data = LocationDictData(
      rooms: List.of(seeds.rooms),
      spots: {for (final e in seeds.spots.entries) e.key: List.of(e.value)},
    );
    await _save(_version);
  }

  Future<void> _save([int version = _version]) async {
    await db.setMeta(_metaKey, jsonEncode({
      'v': version,
      'rooms': _data.rooms,
      'spots': _data.spots,
      'favs': [for (final f in _data.favs) f.toJson()],
    }));
  }

  Future<void> rememberRoom(String room) async {
    final r = room.trim();
    if (r.isEmpty || _data.rooms.contains(r)) return;
    _data = LocationDictData(
        rooms: [..._data.rooms, r], spots: _data.spots, favs: _data.favs);
    await _save();
  }

  Future<void> rememberSpot(String room, String spot) async {
    final r = room.trim();
    final s = spot.trim();
    if (r.isEmpty || s.isEmpty || _data.spotsOf(r).contains(s)) return;
    _data = LocationDictData(
        rooms: _data.rooms, spots: {..._data.spots, r: [..._data.spotsOf(r), s]}, favs: _data.favs);
    await _save();
  }

  /// 删房间预置：其关联收纳建议一并删除（仅影响建议，不动已录入物品）。
  Future<void> removeRoom(String room) async {
    final spots = <String, List<String>>{};
    _data.spots.forEach((k, v) {
      if (k != room) spots[k] = List.of(v);
    });
    _data = LocationDictData(
        rooms: _data.rooms.where((r) => r != room).toList(), spots: spots, favs: _data.favs);
    await _save();
  }

  Future<void> removeSpot(String room, String spot) async {
    if (!_data.spots.containsKey(room)) return;
    final remained = _data.spotsOf(room).where((s) => s != spot).toList();
    final spots = <String, List<String>>{}..addAll(_data.spots);
    if (remained.isEmpty) {
      spots.remove(room);
    } else {
      spots[room] = remained;
    }
    _data = LocationDictData(rooms: _data.rooms, spots: spots, favs: _data.favs);
    await _save();
  }

  // ---------- 地点收藏（v1.3 N2：房间+收纳组合速选置顶，spec-location-favorites） ----------

  /// 收藏当前地点（room 必填；spot 空=房间级）；重复幂等；
  /// 超容量淘汰最旧——收藏是速选队列不是资产台账。
  Future<void> favorite(String room, [String? spot]) async {
    final s = (spot ?? '').trim();
    final f = LocationFav(room.trim(), s.isEmpty ? null : s);
    if (f.room.isEmpty || _data.favs.contains(f)) return;
    final favs = [..._data.favs, f];
    if (favs.length > locFavMax()) {
      favs.removeRange(0, favs.length - locFavMax());
    }
    _data = LocationDictData(
        rooms: _data.rooms, spots: _data.spots, favs: favs);
    await _save();
  }

  Future<void> unfavorite(LocationFav f) async {
    if (!_data.favs.contains(f)) return;
    _data = LocationDictData(
        rooms: _data.rooms,
        spots: _data.spots,
        favs: _data.favs.where((x) => x != f).toList());
    await _save();
  }

  /// 按目标语言重置预置种子（2026-09-01 负责人需求，规则同 seed.dart resetSeedLang）：
  /// - 现存房间/收纳名**仍是任一语言版本的种子名** → 重写为目标语言名（房间改名时
  ///   该房间下全部收纳——含用户自加的——随房间迁移）
  /// - 用户改过名/自建/删除过的 → 不动
  /// - 种子表里已不存在的（用户删光某房间）→ 不复活
  /// 返回重置条数（供 UI 反馈）。
  Future<int> resetSeeds(String lang) async {
    final catalog = await _ensureCatalog();
    final zh = lang == 'zh';
    final seeds = zh ? catalog.zh : catalog.en;
    final roomMap = <String, String>{}; // 现名 → 目标名
    for (var i = 0; i < seeds.rooms.length; i++) {
      final z = catalog.zh.rooms[i];
      final e = catalog.en.rooms[i];
      roomMap[z] = zh ? z : e;
      roomMap[e] = zh ? z : e;
    }
    final spotMap = <String, String>{};
    // 按索引对齐两套种子（zh 字典按中文房间键、en 字典按英文房间键，不能互查）
    for (var i = 0; i < catalog.zh.rooms.length; i++) {
      final zs = catalog.zh.spots[catalog.zh.rooms[i]] ?? const [];
      final es = catalog.en.spots[catalog.en.rooms[i]] ?? const [];
      for (var j = 0; j < zs.length; j++) {
        final z = zs[j];
        final e = j < es.length ? es[j] : z;
        spotMap[z] = zh ? z : e;
        spotMap[e] = zh ? z : e;
      }
    }

    var n = 0;
    String mapRoom(String r) {
      final t = roomMap[r];
      if (t != null && t != r) n++;
      return t ?? r;
    }

    final newRooms = _data.rooms.map(mapRoom).toList();
    final newSpots = <String, List<String>>{};
    _data.spots.forEach((room, spots) {
      final mappedRoom = roomMap[room] ?? room;
      final mappedSpots = spots.map((s) {
        final t = spotMap[s];
        if (t != null && t != s) n++;
        return t ?? s;
      }).toList();
      newSpots[mappedRoom] = mappedSpots;
    });
    // 收藏跟随种子改名迁移（非计数重置项——收藏指向的是同一地点）
    final newFavs = [
      for (final f in _data.favs)
        LocationFav(roomMap[f.room] ?? f.room,
            f.spot == null ? null : (spotMap[f.spot!] ?? f.spot))
    ];

    _data = LocationDictData(rooms: newRooms, spots: newSpots, favs: newFavs);
    await _save();
    return n;
  }
}
