import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:abscondix/core/time.dart';
import 'package:abscondix/data/app_db.dart';

/// 健忘事务 DAO（v1.3 N1）：CRUD/到期清扫边界/物理删/独立表结构性隔离。
void main() {
  late AppDb db;

  setUp(() {
    db = AppDb.test(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('新增/列表（到期升序）/金额方向往返/默认值', () async {
    final dao = db.forgetDao;
    final now = DateTime.now().toUtc();
    final a = await dao.add(
        content: '先焚',
        amount: 1234,
        direction: 'out',
        expiresAt: now.add(const Duration(days: 1)));
    final b = await dao.add(
        content: '后焚', expiresAt: now.add(const Duration(days: 7)));
    final list = await dao.listActive();
    expect(list.map((n) => n.uuid).toList(), [a, b], reason: '先到期在前');
    expect(list.first.amount, 1234);
    expect(list.first.direction, 'out');
    expect(list.last.amount, isNull);
    expect(list.last.direction, 'none', reason: 'direction 缺省 none');
    expect((await dao.byUuid(b))?.content, '后焚');
  });

  test('到期清扫边界：=now 删、>now 留；删除=物理删（不留软删行）', () async {
    final dao = db.forgetDao;
    // 等值界：expiresAt 与 purge 时刻完全相等（同一 toUtcIso 串）
    final nowIso = toUtcIso(DateTime.now().toUtc());
    await dao.add(content: '恰等于界（=now，删）', expiresAt: DateTime.parse(nowIso));
    await dao.add(
        content: '未到期', expiresAt: DateTime.now().toUtc().add(const Duration(days: 2)));
    final n = await dao.purgeExpired(nowIso);
    expect(n, 1, reason: '等于界也删（<= 语义）');
    final left = await dao.listActive();
    expect(left.map((e) => e.content).toList(), ['未到期']);
    final all = await db.customSelect('SELECT COUNT(*) c FROM forget_notes').get();
    expect(all.first.data['c'], 1, reason: '物理删——表里只剩未到期行');
  });

  test('了结=物理删单条；wipeAll 清空（清空本机数据流用）', () async {
    final dao = db.forgetDao;
    final a = await dao.add(
        content: 'a', expiresAt: DateTime.now().toUtc().add(const Duration(days: 1)));
    await dao.add(
        content: 'b', expiresAt: DateTime.now().toUtc().add(const Duration(days: 2)));
    await dao.remove(a);
    expect(await dao.byUuid(a), isNull);
    expect((await dao.listActive()).length, 1);
    await dao.wipeAll();
    expect(await dao.listActive(), isEmpty);
  });

  test('结构性隔离锚：不落 records——同步/备份/导出通道物理不可达', () async {
    await db.forgetDao.add(
        content: 'x', expiresAt: DateTime.now().toUtc().add(const Duration(days: 1)));
    expect(await db.rs.allTableNames(), isNot(contains('forget_notes')),
        reason: '路由名枚举（清空流/同步按表遍历的基础）不含 forget_notes');
    final c = await db.customSelect('SELECT COUNT(*) c FROM records').get();
    expect(c.first.data['c'], 0, reason: 'records 零行——单表化通道无此数据');
  });
}
