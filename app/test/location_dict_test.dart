import 'dart:convert';

import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/core/config.dart' show locFavMax;
import 'helpers.dart';
import 'package:abscondix/data/seed.dart';
import 'package:abscondix/features/items/location_dict.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// 位置词典测试（2026-08-31 负责人需求：预置+输入记忆+级联+防误删的数据层）。
void main() {
  late AppDb db;
  late LocationDict dict;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
    // 播种语言跟随 ui_locale（测试环境系统是 en，显式标记中文用户）
    await db.setMeta('ui_locale', 'zh');
    await seedIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    await seedItemsIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    dict = LocationDict(db, catalog: loadTestLocationSeeds());
  });

  tearDown(() async {
    await db.close();
  });

  test('首次加载播种：17 房间（含随身）+ 级联收纳（厨房含洗碗机/米缸/筷子笼；主卧细粒度）', () async {
    await dict.load();
    expect(dict.data.rooms.length, 17);
    expect(dict.data.rooms, contains('随身'), reason: '随身预置（2026-08-31 负责人要求）');
    expect(dict.data.rooms.contains('主卧'), isTrue);
    expect(dict.data.spotsOf('随身'), containsAll(['手腕', '随身包', '口袋']));
    expect(dict.data.spotsOf('厨房'), containsAll(['洗碗机', '米缸', '筷子笼', '岛台']));
    expect(dict.data.spotsOf('主卧'), containsAll(['大衣柜上层', '床头柜第一层抽屉', '梳妆台']));
    expect(dict.data.spotsOf('客厅'), contains('摆件柜'));
  });

  test('英文用户首次播种英文种子（方案 B：语言分套，非 zh 一律英文）', () async {
    await db.setMeta('ui_locale', 'en');
    final dictEn = LocationDict(db, catalog: loadTestLocationSeeds());
    await dictEn.load();
    expect(dictEn.data.rooms, containsAll(['On Me', 'Kitchen', 'Living Room']));
    expect(dictEn.data.spotsOf('On Me'), contains('Wrist'));
    expect(dictEn.data.rooms, isNot(contains('厨房')), reason: '英文环境不播中文种子');
    // 同一用户记住的中文输入（手动输入）仍可入册——词典是用户数据
    await dictEn.rememberRoom('阁楼');
    expect(dictEn.data.rooms, contains('阁楼'));
  });

  test('v1 老数据升级 v2：合并「随身」增量，用户记忆与删除保留', () async {
    // 手工构造 v1 存量（无 v 字段：17 房间之前的 16 房间 + 用户自建'阁楼'）
    await db.setMeta('item_location_dict',
        '{"rooms":["厨房","客厅","阁楼"],"spots":{"厨房":["冰箱"],"阁楼":["天窗边柜"]}}');
    await dict.load();
    expect(dict.data.rooms, containsAll(['厨房', '客厅', '阁楼', '随身']));
    expect(dict.data.spotsOf('阁楼'), ['天窗边柜'], reason: '用户记忆不动');
    expect(dict.data.spotsOf('厨房'), ['冰箱'], reason: '既有收纳不动');
    expect(dict.data.spotsOf('随身'), contains('手腕'), reason: '增量收纳入库');
    // 升级已持久化：新实例重读不再重复合并
    final dict2 = LocationDict(db, catalog: loadTestLocationSeeds());
    await dict2.load();
    expect(dict2.data.rooms.where((r) => r == '随身').length, 1);
    // v2 下删除「随身」后保存 → 不复活
    await dict2.removeRoom('随身');
    final dict3 = LocationDict(db, catalog: loadTestLocationSeeds());
    await dict3.load();
    expect(dict3.data.rooms, isNot(contains('随身')), reason: '用户删除优先于种子，不复活');
  });

  test('英文用户 v1→v2：增量为英文房间名（On Me）+ 英文收纳，不混入中文', () async {
    await db.setMeta('ui_locale', 'en');
    // 手工构造英文 v1 存量（无 v 字段）
    await db.setMeta('item_location_dict',
        '{"rooms":["Kitchen","Living Room"],"spots":{"Kitchen":["Fridge"]}}');
    final dictEn = LocationDict(db, catalog: loadTestLocationSeeds());
    await dictEn.load();
    expect(dictEn.data.rooms, contains('On Me'), reason: 'CR-B3-005：增量取英文名');
    expect(dictEn.data.rooms, isNot(contains('随身')), reason: '不得混入中文锚名');
    expect(dictEn.data.spotsOf('On Me'), contains('Wrist'), reason: '英文收纳随房间');
    expect(dictEn.data.spotsOf('Kitchen'), ['Fridge'], reason: '既有收纳不动');
    // 升级已持久化：新实例重读不重复合并
    final dict2 = LocationDict(db, catalog: loadTestLocationSeeds());
    await dict2.load();
    expect(dict2.data.rooms.where((r) => r == 'On Me').length, 1);
  });

  test('输入记忆：房间与收纳入册、去重；meta 持久化往返', () async {
    await dict.load();
    await dict.rememberRoom('阁楼');
    await dict.rememberSpot('阁楼', '天窗边柜');
    await dict.rememberSpot('阁楼', '天窗边柜'); // 幂等
    expect(dict.data.rooms.where((r) => r == '阁楼').length, 1);
    expect(dict.data.spotsOf('阁楼'), ['天窗边柜']);

    // 新实例重读（模拟重启）
    final dict2 = LocationDict(db, catalog: loadTestLocationSeeds());
    await dict2.load();
    expect(dict2.data.rooms, contains('阁楼'));
    expect(dict2.data.spotsOf('阁楼'), ['天窗边柜']);
  });

  test('收纳级联：输入过的收纳归属其房间，不串房间', () async {
    await dict.load();
    await dict.rememberSpot('厨房', '消毒柜');
    expect(dict.data.spotsOf('客厅'), isNot(contains('消毒柜')), reason: '收纳只挂在厨房下');
  });

  test('删除房间预置：其收纳建议级联清理，不影响其他房间', () async {
    await dict.load();
    await dict.removeRoom('厨房');
    expect(dict.data.rooms, isNot(contains('厨房')));
    expect(dict.data.spots.containsKey('厨房'), isFalse, reason: '厨房下收纳一并删');
    expect(dict.data.spotsOf('客厅'), contains('电视柜'));
  });

  test('删除收纳预置：同房间其他收纳保留；清空后房间键移除', () async {
    await dict.load();
    await dict.removeSpot('厨房', '米缸');
    expect(dict.data.spotsOf('厨房'), isNot(contains('米缸')));
    expect(dict.data.spotsOf('厨房'), contains('冰箱'));
    for (final s in List.of(dict.data.spotsOf('厨房'))) {
      await dict.removeSpot('厨房', s);
    }
    expect(dict.data.spots.containsKey('厨房'), isFalse, reason: '收纳清空则房间键移除（房间名仍在 rooms）');
  });

  test('删除仅影响建议：已录入物品的位置字段不受动（词典与 items 解耦）', () async {
    await dict.load();
    final uuid = await db.itemDao.insertItem(
        kind: 'physical', name: '米桶', categoryUuid: 'seed-icat-p-01',
        locationRoom: '厨房', locationSpot: '米缸');
    await dict.removeRoom('厨房');
    final item = (await db.itemDao.itemByUuid(uuid))!;
    expect(item.locationRoom, '厨房');
    expect(item.locationSpot, '米缸');
  });

  test('地点收藏（N2）：组合去重/空白归一/容量淘汰最旧/unfavorite', () async {
    await dict.load();
    await dict.favorite('厨房', '冰箱');
    await dict.favorite('书房');
    await dict.favorite('厨房', '冰箱'); // 重复收藏幂等
    expect(dict.data.favs.length, 2);
    expect(dict.data.isFavorite('厨房', '冰箱'), isTrue);
    expect(dict.data.isFavorite('厨房', null), isFalse);
    await dict.favorite('阳台', '   '); // 空白 spot 归一为房间级
    expect(dict.data.isFavorite('阳台', null), isTrue);
    expect(dict.data.favs.length, 3);

    for (var i = 0; i < locFavMax() + 3; i++) {
      await dict.favorite('房间$i');
    }
    expect(dict.data.favs.length, locFavMax());
    expect(dict.data.favs.first.room, '房间3', reason: '超限淘汰最旧（速选队列不是台账）');
    expect(dict.data.isFavorite('厨房', '冰箱'), isFalse);

    await dict.unfavorite(dict.data.favs.first);
    expect(dict.data.favs.length, locFavMax() - 1);
  });

  test('地点收藏持久化与 v2→v3 迁移：favs 落 meta；旧 v2 读到空收藏并升级写 v3', () async {
    await dict.load();
    await dict.favorite('厨房', '洗碗机');
    final d2 = LocationDict(db, catalog: loadTestLocationSeeds());
    await d2.load();
    expect(d2.data.favs, [const LocationFav('厨房', '洗碗机')],
        reason: '新实例同库读回——持久化');

    await db.setMeta('item_location_dict',
        jsonEncode({'v': 2, 'rooms': ['厨房'], 'spots': {'厨房': ['冰箱']}}));
    await d2.load();
    expect(d2.data.favs, isEmpty, reason: 'v2 无 favs 键→空表零迁移');
    expect(d2.data.rooms, ['厨房']);
    expect(await db.getMeta('item_location_dict'), contains('"v":3'),
        reason: '读旧版本后升级落 v3');
  });

  test('resetSeeds：收藏随种子改名迁移（同一地点不因换语言失效）', () async {
    await dict.load();
    await dict.favorite('厨房', '冰箱');
    await dict.resetSeeds('en');
    // 收纳映射按种子索引对齐（resetSeeds 既有近似语义）：zh「冰箱」的索引位
    // 对应 en 'Cupboard'——收藏跟随该既有映射，不另行发明对照表
    expect(dict.data.favs, [const LocationFav('Kitchen', 'Cupboard')]);
  });
}
