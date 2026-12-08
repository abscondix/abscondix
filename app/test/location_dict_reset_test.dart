import 'package:abscondix/data/app_db.dart';
import 'helpers.dart';
import 'package:abscondix/features/items/location_dict.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// 位置词典语言重置：种子名（任一语言版本）重写、用户自建/改名保留。
void main() {
  late AppDb db;
  late LocationDict dict;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
    await db.setMeta('ui_locale', 'zh');
    dict = LocationDict(db, catalog: loadTestLocationSeeds());
    await dict.load(); // 中文种子
  });

  tearDown(() async {
    await db.close();
  });

  test('zh→en：种子房间/收纳重写；自建的保留', () async {
    await dict.rememberRoom('阁楼');
    await dict.rememberSpot('厨房', '我的秘密角落');

    final n = await dict.resetSeeds('en');
    expect(dict.data.rooms, containsAll(['Kitchen', 'On Me', '阁楼']));
    expect(dict.data.rooms, isNot(contains('厨房')));
    expect(dict.data.spotsOf('Kitchen'), containsAll(['Fridge', '我的秘密角落']),
        reason: '用户在种子房间下自加的收纳随房间迁移');
    expect(dict.data.spotsOf('阁楼'), isNotNull, reason: '自建房间不动');
    expect(n, greaterThan(0));
  });

  test('zh→en→zh 往返：种子恢复中文', () async {
    await dict.resetSeeds('en');
    await dict.resetSeeds('zh');
    expect(dict.data.rooms, containsAll(['厨房', '随身']));
    expect(dict.data.spotsOf('厨房'), contains('洗碗机'));
  });
}
