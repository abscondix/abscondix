import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:abscondix/core/privacy/hibp.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/sync_dao.dart' show RowStoreTables;


/// 密码保险库（v1.2 P3）：DAO CRUD/软删 + records 单表落位 + HIBP 密码级。
void main() {
  late AppDb db;

  setUp(() {
    db = AppDb.test(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('CRUD：新增/查询/改密刷新时间戳/软删（payload 落 records 单表）', () async {
    final dao = db.vaultDao;
    final uuid = await dao.insertEntry(
        site: '购物网', username: 'me@a.com', password: 'p@ss1', url: 'https://x');
    final e = await dao.entryByUuid(uuid);
    expect(e?.site, '购物网');
    expect(e?.password, 'p@ss1');
    expect(e?.passwordUpdatedAt, isNotNull);

    // 落位：records 单表 vault_entries 路由（H2 零迁表红利）
    final rows = await db.customSelect(
        "SELECT COUNT(*) c FROM records WHERE \"table\" = 'vault_entries'")
        .get();
    expect(rows.first.data['c'], 1);

    // 改密：password_updated_at 刷新
    final oldPwAt = e!.passwordUpdatedAt;
    await Future.delayed(const Duration(milliseconds: 10));
    await dao.updateEntry(uuid, password: 'new-p@ss');
    final e2 = await dao.entryByUuid(uuid);
    expect(e2?.password, 'new-p@ss');
    expect(e2!.passwordUpdatedAt.isAfter(oldPwAt), isTrue,
        reason: '改密必须刷新时间戳（HIBP 体检跟踪）');

    // 不改密时 password_updated_at 不动
    await dao.updateEntry(uuid, note: '备注');
    final e3 = await dao.entryByUuid(uuid);
    expect(e3!.passwordUpdatedAt, e2.passwordUpdatedAt);

    // 软删：watch 过滤，物理行在
    await dao.softDeleteEntry(uuid);
    expect(await dao.watchEntries().first, isEmpty);
    expect(await dao.entryByUuid(uuid), isNotNull);
  });

  test('校验：空站点/空用户名/空密码抛错', () async {
    final dao = db.vaultDao;
    expect(() => dao.insertEntry(site: '', username: 'u', password: 'p'),
        throwsArgumentError);
    expect(() => dao.insertEntry(site: 's', username: '', password: 'p'),
        throwsArgumentError);
    expect(() => dao.insertEntry(site: 's', username: 'u', password: ''),
        throwsArgumentError);
  });

  test('CR-B5-003/006 TOTP 校验：insert 拒弱密钥；update 以既有类型校验', () async {
    final dao = db.vaultDao;
    // insert：非法 Base32（含误抄 0）拒绝
    expect(
        () => dao.insertEntry(
            site: 's', username: 'u', password: 'GEZDGNBVGY3TQOJ0',
            entryType: 'totp'),
        throwsArgumentError);
    // insert：合法 32 位通过
    final uuid = await dao.insertEntry(
        site: 's', username: 'u',
        password: 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ',
        entryType: 'totp');

    // update 不传 entryType：既有类型=totp，同样拒绝非法密钥（CR-B5-006）
    expect(() => dao.updateEntry(uuid, password: '!!!'),
        throwsArgumentError, reason: '旧实现只看参数 entryType，可绕过校验');
    // update 传合法密钥通过
    await dao.updateEntry(uuid, password: 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ');

    // 账号类条目改账号不得改成空（insert 同口径）
    final pw = await dao.insertEntry(site: 'p', username: 'u', password: 'x');
    expect(() => dao.updateEntry(pw, username: '  '), throwsArgumentError);
  });

  test('列表排序：site 字典序 + 同站按用户名', () async {
    final dao = db.vaultDao;
    await dao.insertEntry(site: 'b站', username: 'x', password: 'p');
    await dao.insertEntry(site: 'a站', username: 'z', password: 'p');
    await dao.insertEntry(site: 'a站', username: 'a', password: 'p');
    final list = await dao.watchEntries().first;
    expect(list.map((e) => '${e.site}/${e.username}').toList(),
        ['a站/a', 'a站/z', 'b站/x']);
  });

  test('HIBP 密码级（k-anonymity）：只发 SHA1 前 5 位，命中返回次数', () async {
    final full = sha1OfEmail('pwned-password-test'); // 借用同款 SHA1 工具
    String? requestedUrl;
    final client = MockClient((req) async {
      requestedUrl = req.url.toString();
      return http.Response('${full.substring(5)}:42\nAAAA:1', 200);
    });
    final hibp = HibpRangeClient(client: client, baseUrl: () => 'https://unit.test');
    final n = await hibp.queryPassword('pwned-password-test');
    expect(requestedUrl, 'https://unit.test/range/${full.substring(0, 5)}',
        reason: '请求只含 SHA1 前 5 位（密码本体不出设备）');
    expect(n, 42);

    final clean = MockClient((req) async => http.Response('ZZZZZ:3', 200));
    expect(await HibpRangeClient(client: clean, baseUrl: () => 'https://unit.test')
        .queryPassword('whatever'), 0);
  });

  test('同步路由（2026-09-08 多端同步落地）：vault_entries 只走 v4 密文管道，明文永不上行', () async {
    await db.vaultDao.insertEntry(site: 's', username: 'u', password: 'secret');
    final plain = await db.syncDao.plainRowsByTable(null);
    expect(plain.containsKey('vault_entries'), isFalse,
        reason: 'v3 明文管道永不携带密码域');
    expect(RowStoreTables.e2eeOnly, contains('vault_entries'),
        reason: 'v4 门控集包含保险库（E2EE 启用后密文同步）');
    // 未解锁 DEK 时密文管道防御性跳过明文行（不允许明文上行）
    final cipherRows = await db.syncDao.dirtyCipherRows(null);
    expect(cipherRows.where((r) => r['table'] == 'vault_entries'), isEmpty);
  });
}
