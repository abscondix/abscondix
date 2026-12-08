import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/place_fav_dao.dart';
import 'package:abscondix/data/sync_dao.dart' show RowStoreTables;


/// 地点收藏 DAO（v1.3 N2 重做版）：CRUD/软删/分组列举/排序。
void main() {
  late AppDb db;

  setUp(() {
    db = AppDb.test(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('新增：名称必填非空；空白备注/分组归一 null', () async {
    final dao = db.placeFavDao;
    await dao.insert(
        name: '老王火锅', note: '  周三半价  ', group: '  美食  ');
    final rows = await dao.watchAll().first;
    expect(rows.single.name, '老王火锅');
    expect(rows.single.note, '周三半价', reason: '备注去空白');
    expect(rows.single.group, '美食');

    expect(() => dao.insert(name: '   '), throwsArgumentError,
        reason: '名称空白=拒绝');

    final bare = await dao.insert(name: '秘密据点');
    final all = await dao.watchAll().first;
    expect(all.firstWhere((x) => x.uuid == bare).note, isNull);
    expect(all.firstWhere((x) => x.uuid == bare).group, isNull);
  });

  test('排序：分组升序（null=未分组最后）→组内名称字典序', () async {
    final dao = db.placeFavDao;
    await dao.insert(name: 'Beta 咖啡', group: '咖啡');
    await dao.insert(name: 'Alpha 咖啡', group: '咖啡');
    await dao.insert(name: '未分组点');
    await dao.insert(name: ' A 饭馆 ', group: '美食');
    final rows = await dao.watchAll().first;
    expect(rows.map((r) => r.name).toList(),
        ['Alpha 咖啡', 'Beta 咖啡', 'A 饭馆', '未分组点'],
        reason: '咖啡 < 美食（Unicode 字典序）< 未分组（最后）');
  });

  test('编辑（重命名/换组/清组）+ 软删（列表不现）', () async {
    final dao = db.placeFavDao;
    final id = await dao.insert(name: '老地方', group: '周末');
    await dao.updateEntry(id, name: '老地方（新）', note: '翻新了', group: '');
    final rows = await dao.watchAll().first;
    expect(rows.single.name, '老地方（新）');
    expect(rows.single.note, '翻新了');
    expect(rows.single.group, isNull, reason: '空分组串=清组');

    expect(() => dao.updateEntry(id, name: '  '), throwsArgumentError);
    await dao.softDelete(id);
    expect(await dao.watchAll().first, isEmpty);
    // 软删行仍在 records（同步墓碑语义），只是不现于有效列表
    final raw = await db.rs.byUuid(PlaceFavDao.table, id);
    expect(raw?['deleted'], true);
  });

  test('分组列举：去重升序、跳过未分组与软删行', () async {
    final dao = db.placeFavDao;
    await dao.insert(name: 'a', group: '美食');
    await dao.insert(name: 'b', group: '咖啡');
    await dao.insert(name: 'c', group: '美食');
    await dao.insert(name: 'd'); // 未分组
    final gone = await dao.insert(name: 'e', group: '将删');
    await dao.softDelete(gone);
    expect(await dao.groups(), ['咖啡', '美食']);
  });

  test('records 路由落位 + 同步集合注册', () async {
    final dao = db.placeFavDao;
    await dao.insert(name: 'x');
    expect(await db.rs.allTableNames(), contains(PlaceFavDao.table));
    expect(RowStoreTables.e2eeOnly, contains(PlaceFavDao.table),
        reason: '地点收藏走 E2EE 密文管道（同 vault/健康口径）');
  });
}
