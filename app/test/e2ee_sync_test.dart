import 'dart:typed_data';

import 'package:abscondix/core/crypto/field_cipher.dart';
import 'package:abscondix/core/crypto/group_key.dart';
import 'package:abscondix/core/crypto/key_vault.dart';
import 'package:abscondix/core/export/exporter.dart';
import 'package:abscondix/core/export/outlet.dart';
import 'package:abscondix/core/crypto/master_key.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/seed.dart';
import 'package:abscondix/features/items/photo_store.dart';
import 'package:abscondix/features/items/photo_store_crypto.dart';
import 'package:abscondix/features/sync/e2ee_service.dart';
import 'package:abscondix/features/sync/meta_keys.dart';
import 'package:abscondix/features/sync/photo_blob_sync.dart';
import 'package:abscondix/core/crypto/table_token.dart' show TableTokenCodec;
import 'package:abscondix/core/time.dart' show nowUtcIso;
import 'package:abscondix/core/crypto/hex.dart' show bytesToHex;
import 'package:abscondix/data/sync_dao.dart' show RowStoreTables;
import 'package:abscondix/features/sync/sync_client.dart';
import 'package:abscondix/features/sync/sync_providers.dart';
import 'package:abscondix/features/sync/sync_service.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

/// E2EE 同步管道测试（契约 v4
/// 启用流（信封上传+全量密文重推+游标继承）、密文 push/pull roundtrip、
/// 锁定态、新设备恢复、传输只见密文（AC：抓包零明文的等价测试化——
/// 假客户端捕获的请求体不含任何业务明文字段值）。

class FakeE2eeClient implements E2eeApiClient {
  /// blob "server"侧存储（可在多设备假客户端间共享同一 map 模拟同一服务器）
  final Map<String, String> blobStore;

  /// B6 指纹模拟：'off'=旧 server（默认，抛 404 保持既有用例语义）；
  /// 'dynamic'=按 pullResponse/forcePull 现算（快速路径用例用）。
  String digestMode = 'off';
  int digestCalls = 0;
  int pullCalls = 0;

  FakeE2eeClient({Map<String, String>? blobStore})
      : blobStore = blobStore ?? {};

  final List<Map<String, dynamic>> keyUploads = [];
  final List<Map<String, dynamic>> recoveryUploads = [];
  final Map<String, Map<String, dynamic>> _keysByKind = {};

  Map<String, dynamic>? get keysOnServer => _keysByKind['passphrase'];
  set keysOnServer(Map<String, dynamic>? v) {
    if (v == null) {
      _keysByKind.remove('passphrase');
    } else {
      _keysByKind['passphrase'] = v;
    }
  }
  /// 上传失败注入（CR-A1a-016 回滚测试）
  bool putKeysFail = false;
  /// 网络不可达注入（2026-12-08 债1：pull 抛 netUnreachable code）
  bool pullNetFail = false;
  /// 并发首次启用注入：服务器已有不同 key_id 的信封 → 409 KEY_MISMATCH
  bool putKeysConflict = false;
  /// 仅恢复信封上传失败（任务书 §10.3 warning/重试测试）
  bool putRecoveryKeysFail = false;
  /// 服务器能力探测（旧 server 兼容测试可置 false）
  bool supportsRecovery = true;
  final List<Map<String, Object?>> pushedRows = [];
  final List<String?> pushedKeyIds = [];
  List<Map<String, Object?>> pullResponse = [];

  /// 纵深防御注入（L1 后 tables 过滤已挡常规注入）：模拟 server 无视
  /// tables 过滤直接回行——「未知表先验后写」校验的目标场景。
  List<Map<String, Object?>> forcePull = [];
  String? lastPullSince;
  List<String>? lastPullTables;
  int blobPushCalls = 0;
  int blobGetCalls = 0;

  @override
  Future<Map<String, dynamic>?> getKeys(Uri base, String token,
          {String kind = 'passphrase'}) async =>
      _keysByKind[kind];

  @override
  Future<bool> supportsRecoveryKinds(Uri base, String token) async =>
      supportsRecovery;

  @override
  Future<void> putKeys(Uri base, String token,
      {required String wrappedDek,
      required String salt,
      required String kdfParams,
      String kind = 'passphrase',
      String? keyId}) async {
    if (putKeysFail || (kind == 'recovery' && putRecoveryKeysFail)) {
      throw SyncApiException('模拟上传失败', status: 500);
    }
    if (putKeysConflict && kind == 'passphrase') {
      throw SyncApiException('模拟另一把 DEK 已先登记', status: 409,
          code: 'KEY_MISMATCH');
    }
    final entry = {
      'wrapped_dek': wrappedDek,
      'salt': salt,
      'kdf_params': kdfParams,
      'kind': kind,
      'key_id': ?keyId,
    };
    (kind == 'passphrase' ? keyUploads : recoveryUploads).add(entry);
    _keysByKind[kind] = entry;
  }

  /// L1 rename（fake server 语义）：对已推/待拉行按映射改名
  final List<Map<String, String>> renameCalls = [];
  @override
  Future<int> renameTables(Uri base, String token,
      {String? groupId, required Map<String, String> renames}) async {
    renameCalls.add({'gid': ?groupId, ...renames});
    void ren(List<Map<String, Object?>> rows) {
      for (final r in rows) {
        final t = r['table'] as String?;
        if (t != null && renames.containsKey(t)) r['table'] = renames[t];
      }
    }
    ren(pushedRows);
    ren(pullResponse);
    return 0;
  }

  @override
  Future<List<Map<String, Object?>>> pullCipherRows(Uri base, String token, String? since,
      {List<String>? tables}) async {
    if (pullNetFail) {
      throw SyncApiException('网络错误（服务器不可达或超时）',
          status: null, code: 'netUnreachable');
    }
    pullCalls++;
    lastPullSince = since;
    lastPullTables = tables;
    // forcePull=server 无视 tables 过滤的注入（纵深防御场景）——不参与过滤
    var rows = tables != null
        ? pullResponse.where((r) => tables.contains(r['table'] as String)).toList()
        : pullResponse;
    rows = [...rows, ...forcePull];
    if (since == null) return rows;
    return rows
        .where((r) => (r['updated_at'] as String).compareTo(since) > 0)
        .toList();
  }

  @override
  Future<({int rows, int bytes, String? maxUpdatedAt})> pullDigest(
      Uri base, String token, {List<String>? tables}) async {
    digestCalls++;
    if (digestMode == 'off') {
      throw SyncApiException('旧服务器无 digest 路由', status: 404);
    }
    final rows = [...pullResponse, ...forcePull];
    var bytesSum = 0;
    String? max;
    for (final r in rows) {
      bytesSum += '${r['payload']}'.length;
      final u = '${r['updated_at']}';
      if (max == null || u.compareTo(max) > 0) max = u;
    }
    return (rows: rows.length, bytes: bytesSum, maxUpdatedAt: max);
  }

  @override
  Future<({int applied, int skipped})> pushCipherRows(
      Uri base, String token, List<Map<String, Object?>> rows,
      {String? keyId}) async {
    pushedRows.addAll(rows);
    pushedKeyIds.add(keyId);
    return (applied: rows.length, skipped: 0);
  }

  @override
  Future<({int applied, int skipped})> blobsPush(Uri base, String token,
      List<({String hash, String payload})> blobs, {String? groupId}) async {
    blobPushCalls++;
    var applied = 0;
    var skipped = 0;
    for (final b in blobs) {
      if (blobStore.containsKey(b.hash)) {
        skipped++;
      } else {
        blobStore[b.hash] = b.payload;
        applied++;
      }
    }
    return (applied: applied, skipped: skipped);
  }

  @override
  Future<({List<String> found, List<String> missing})> blobsQuery(
      Uri base, String token, List<String> hashes, {String? groupId}) async {
    return (
      found: hashes.where(blobStore.containsKey).toList(),
      missing: hashes.where((h) => !blobStore.containsKey(h)).toList(),
    );
  }

  @override
  Future<List<({String hash, String payload})>> blobsGet(
      Uri base, String token, List<String> hashes, {String? groupId}) async {
    blobGetCalls++;
    return [
      for (final h in hashes)
        if (blobStore.containsKey(h)) (hash: h, payload: blobStore[h]!),
    ];
  }

  /// CR-A2-013：删除调用记录
  final List<String> deletedBlobs = [];

  @override
  Future<int> blobsDelete(Uri base, String token, List<String> hashes,
      {String? groupId}) async {
    deletedBlobs.addAll(hashes);
    var n = 0;
    for (final h in hashes) {
      if (blobStore.remove(h) != null) n++;
    }
    return n;
  }
}

MasterKeyService _mk({MemoryKeyVault? vault}) => MasterKeyService(
      vault ?? MemoryKeyVault(),
      argon2Memory: 16 * 1024,
      argon2Iters: 1,
      argon2Par: 1,
    );


/// L1 表名 token 化（2026-10-15）：测试断言适配——push/pull wire 行的
/// table 已是 token（HKDK(DEK) 派生 16hex），真名断言经此换算。
Future<Map<String, String>> tokenMapOf(E2eeSyncService svc) async {
  final dek = svc.masterKey.currentDek!;
  return (await TableTokenCodec.build(
          bytesToHex(dek), RowStoreTables.syncable, {}))
      .personalMap;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDb db;
  late FakeE2eeClient client;
  late MemoryKeyVault vault;
  late E2eeSyncService e2ee;

  setUp(() async {
    vault = MemoryKeyVault();
    db = AppDb.test(NativeDatabase.memory(), masterKey: _mk(vault: vault));
    await seedIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    await seedItemsIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    await db.setMeta(kMetaBaseUrl, 'http://127.0.0.1:8787');
    await db.setMeta(kMetaToken, 'tok');
    client = FakeE2eeClient();
    e2ee = E2eeSyncService(db, db.masterKey, client: client);
  });

  tearDown(() async {
    await db.close();
  });

  test('旧密钥密文防混库（2026-09-07 事故续）：pull 旧行 MAC 失败跳过并提示，本地零污染', () async {
    // 设备 A：DEK-A 体系
    final r = await e2ee.enable('dek-a-pass');
    expect(r.ok, true, reason: r.error ?? '');

    // server 上混入 DEK-old 加密的旧行（uuid 不同——换密钥前的历史数据）
    final otherVault = MemoryKeyVault();
    final otherMk = MasterKeyService(otherVault,
        argon2Memory: 16 * 1024, argon2Iters: 1, argon2Par: 1);
    await otherMk.setup('old-pass');
    final oldCipher = await otherMk.requireCipher();
    client.pullResponse = [
      {
        'table': 'transactions',
        'id': 'old-dek-row-1',
        'updated_at': '2099-01-01T00:00:00.000000Z', // 最新也必须被跳过
        'deleted': false,
        'payload': await oldCipher.seal({
          'uuid': 'old-dek-row-1',
          'note': '旧密钥加密的垃圾行',
        }),
      }
    ];

    final outcome = await e2ee.syncNowE2ee();
    expect(outcome, isNotNull);
    expect(outcome!.state, 'ok', reason: outcome.error ?? '');
    expect(outcome.warning, contains('旧密文'), reason: '用户可见提示');

    // 本地零污染：旧 uuid 不入库（否则导出/读取 MAC 崩——事故实锚）
    expect(await db.rs.byUuid('transactions', 'old-dek-row-1'), isNull);
    // 导出全链正常（事故现场复现验证）
    final payload = await AppExporter(db).buildJson(domains: {
      ExportDomain.ledger,
    });
    expect(payload.bytes, isNotEmpty);
  });

  test('密钥不匹配计数与自愈（2026-09-24 多设备事故）：当前不可解行数 → adopt 密钥事件清零', () async {
    final r = await e2ee.enable('good-pass');
    expect(r.ok, true, reason: r.error ?? '');

    // server 混入他 DEK 密文行（=残留旧密钥设备推的毒行：本机密钥解不开）
    final otherMk = MasterKeyService(MemoryKeyVault(),
        argon2Memory: 16 * 1024, argon2Iters: 1, argon2Par: 1);
    await otherMk.setup('stale-pass');
    final otherCipher = await otherMk.requireCipher();
    client.pullResponse = [
      {
        'table': 'health_metrics',
        'id': 'stale-dek-row-1',
        'updated_at': '2099-01-01T00:00:00.000000Z',
        'deleted': false,
        'payload': await otherCipher.seal({'uuid': 'stale-dek-row-1', 'value': '77'}),
      }
    ];

    final o1 = await e2ee.syncNowE2ee();
    expect(o1, isNotNull);
    expect(o1!.state, 'ok');
    expect(o1.warning, contains('旧密文'));
    // L1 后（2026-10-15）：相A 显式 legacy token 集（旧 fake「不带 tables 全回」
    // 比真实 server 宽松的形态已亡）——毒行（门控表）只在相B 到 → 每轮 +1
    expect(int.parse((await db.getMeta(kMetaE2eeBadCipher))!), 1,
        reason: '当前不可解行数（账号卡红显依据）');

    // 第二轮：全量拉取仍是同一行——不得累加成 2（旧实现实锚 542）
    await e2ee.syncNowE2ee();
    expect(int.parse((await db.getMeta(kMetaE2eeBadCipher))!), 1);

    // 密钥事件（adopt 服务器信封，DEK 对齐）→ 计数清零（红显自愈）
    final adopt = await e2ee.adoptFromServer('good-pass');
    expect(adopt.ok, true, reason: adopt.error ?? '');
    expect(await db.getMeta(kMetaE2eeBadCipher), isNull);
  });

  test('组密钥缺失不吞行（CR-A1a-002）：游标不越过未解行，补钥后下轮补拉', () async {
    final r = await e2ee.enable('good-pass');
    expect(r.ok, true, reason: r.error ?? '');

    const gid = 'g_late';
    const badAt = '2099-01-01T00:00:00.000000Z';
    final gdekHex = GroupKeyService.generateGdekHex();
    final gCipher = await GroupKeyService.cipherForGdekHex(gdekHex);
    client.pullResponse = [
      {
        'table': 'items',
        'id': 'g-late-1',
        'updated_at': badAt,
        'deleted': false,
        'group_id': gid,
        'payload': await gCipher.seal({'uuid': 'g-late-1', 'name': '晚到物品'}),
      }
    ];

    // 第一轮：组密钥不可用（模拟预热失败）→ 行跳过，但游标不得越过它
    final svc1 = E2eeSyncService(db, db.masterKey,
        client: client, groupCipher: (g) async => null);
    final o1 = await svc1.syncNowE2ee();
    expect(o1!.state, 'ok', reason: o1.error ?? '');
    expect(o1.warning, contains('旧密文'));
    final pointAfter1 = await db.getMeta(kMetaE2eePoint);
    expect(pointAfter1 == null || pointAfter1.compareTo(badAt) < 0, isTrue,
        reason: '密钥缺失=可能瞬时——游标越过即永久丢行（修复前行被永久漏拉）');

    // 第二轮：密钥预热成功 → 同一行被重拉并落库，游标恢复推进
    final svc2 = E2eeSyncService(db, db.masterKey,
        client: client, groupCipher: (g) async => g == gid ? gCipher : null);
    final o2 = await svc2.syncNowE2ee();
    expect(o2!.state, 'ok', reason: o2.error ?? '');
    final got = await db.rs.byUuid('items', 'g-late-1');
    expect(got?['name'], '晚到物品', reason: '补钥后必须补拉落库（不静默丢行）');
    expect(await db.getMeta(kMetaE2eePoint), badAt, reason: '解通后游标恢复推进');
  });

  test('未知表白名单先验后写（CR-A2-002）：恶意 server 行不入本地库', () async {
    final r = await e2ee.enable('good-pass');
    expect(r.ok, true, reason: r.error ?? '');
    final cipher = await db.masterKey.requireCipher();
    client.forcePull = [
      {
        'table': 'evil_table',
        'id': 'evil-1',
        'updated_at': '2099-01-01T00:00:00.000000Z',
        'deleted': false,
        // 合法密文（可入库形态）——旧实现会先落库、后抛未知表错误
        'payload': await cipher.seal({'uuid': 'evil-1', 'x': 1}),
      }
    ];
    final o = await e2ee.syncNowE2ee();
    expect(o!.state, 'failed', reason: '未知表必须整轮失败');
    expect(await db.rs.byUuid('evil_table', 'evil-1'), isNull,
        reason: '先验后写：不得先落库再抛错（污染 records）');
  });

  test('同刻批量不漏推（CR-A2-001）：超单批上限的同时间戳行全部上行且游标到位', () async {
    final r = await e2ee.enable('good-pass');
    expect(r.ok, true, reason: r.error ?? '');
    client.pushedRows.clear();

    const ts = '2099-06-01T00:00:00.000000Z';
    const n = 505;
    for (var i = 0; i < n; i++) {
      await db.rs.put('transactions', {
        'uuid': 'bulk-$i',
        'owner_id': 'me',
        'created_at': ts,
        'updated_at': ts,
        'deleted': false,
        'book_uuid': 'b',
        'category_uuid': 'c',
        'kind': 'expense',
        'amount': 100 + i,
        'currency': 'CNY',
        'occurred_at': ts,
        'note': 'n$i',
      });
    }

    final o = await e2ee.syncNowE2ee();
    expect(o!.state, 'ok', reason: o.error ?? '');
    final tm3 = await tokenMapOf(e2ee);
    final pushedIds = {
      for (final row in client.pushedRows)
        if (row['table'] == tm3['transactions']) row['id'] as String,
    };
    var missing = 0;
    for (var i = 0; i < n; i++) {
      if (!pushedIds.contains('bulk-$i')) missing++;
    }
    expect(missing, 0, reason: '同刻 505 行必须全部上行（修复前第 501 行起永久漏推）');
    expect(await db.getMeta(kMetaE2eePoint), ts, reason: '排空后可安全推进游标');
  });

  test('半残残留自愈（2026-09-24 顺序根修）：本地残留信封+服务器无信封 → enable 清残留全新启用（旧顺序在此死循环）', () async {
    // 场景：enable 曾在上传步失败（本地 setup 已存信封，服务器什么都没有），
    // 或旧账号 forget 漏调——旧顺序 isConfigured 先拒绝 → 重试恒败、adopt 无信封
    final mk = _mk();
    await mk.setup('half-broken-pass'); // 本地残留
    final e2eeLocal = E2eeSyncService(db, mk, client: client);
    final r = await e2eeLocal.enable('fresh-pass');
    expect(r.ok, true, reason: '半残残留必须可自愈：${r.error ?? ''}');
    expect(client.keyUploads, hasLength(1), reason: '新信封上传');
    // 换了新 DEK：新口令可解、旧口令作废
    expect((await e2eeLocal.resumeWithPassphrase('fresh-pass')).ok, true);
    // 服务器已有信封时仍然拒绝（防呆语义不回归）
    final r2 = await E2eeSyncService(db, _mk(), client: client)
        .enable('another-pass');
    expect(r2.ok, false);
    expect(r2.error, contains('e2ee_already_enabled')); // 2026-12-06：error 语义=码
  });

  test('防呆（2026-09-07 事故）：server 已有信封时 enable 拒绝并引导 adopt，不生成新 DEK', () async {
    // server 上已有信封（他机启用过）
    client.keysOnServer = {
      'wrapped_dek': 'x',
      'salt': '00',
      'kdf_params': '{}',
    };
    final r = await e2ee.enable('new-device-pass');
    expect(r.ok, false, reason: 'server 有信封时必须拒绝 enable');
    expect(r.error, contains('e2ee_already_enabled'));
    expect(client.keyUploads, isEmpty, reason: '不得覆盖 server 旧信封');
    expect(await e2ee.masterKey.status(), MasterKeyStatus.notSet,
        reason: '本地不得生成新 DEK');
    // 本机已配置（信封在 vault）同样拒绝
    final vault2 = MemoryKeyVault();
    final e2ee2 = E2eeSyncService(db, _mk(vault: vault2), client: client);
    await e2ee2.masterKey.setup('already-set-pass');
    final r2 = await e2ee2.enable('another-pass');
    expect(r2.ok, false);
    expect(client.keyUploads, isEmpty);
  });

  test('A1b 收口：本机残留旧密文行 → enable 拒止（forget 前 fail-closed，行保留可读）', () async {
    // 异常残留态：曾启用 E2EE（行已密文化）后清库半途失败/标志被清——
    // server 无信封时 enable 会 forget 旧 DEK，令旧密文行永久不可解
    final mk = db.masterKey;
    final now = DateTime.now().toUtc().toIso8601String();
    await db.rs.put('transactions', {
      'uuid': 't-orphan', 'owner_id': 'me', 'created_at': now,
      'updated_at': now, 'deleted': false, 'book_uuid': 'b',
      'category_uuid': 'c', 'kind': 'expense', 'amount': 100,
      'currency': 'CNY', 'occurred_at': now,
    });
    await mk.setup('orphan-pass'); // 密钥事件后存量行被密文化
    await db.rs.ensureAtRestEncrypted(); // 预置种子 + 本行全部密文化
    expect(await db.rs.hasCipherPayloadRows(), isTrue);

    final r = await e2ee.enable('new-pass');

    expect(r.ok, isFalse, reason: '密文行残留必须拒止');
    expect(r.error, contains('e2ee_local_data_no_envelope'));
    expect(client.keyUploads, isEmpty, reason: '拒止于信封上传之前');
    expect(await db.rs.hasCipherPayloadRows(), isTrue, reason: '行保留');
    expect(await db.rs.scan('transactions'), isNotEmpty,
        reason: '旧 DEK 未 forget——行仍可读（守卫先于 forget）');
  });

  test('启用流：信封上传 + 全量密文重推 + 游标继承 + 置标志', () async {    await db.ledgerDao.insertTransaction(
        bookUuid: (await db.ledgerDao.defaultBook())!.uuid,
        categoryUuid: 'sc2-e-survival-food',
        kind: 'expense',
        amount: 2500,
        note: '机密备注',
        occurredAt: DateTime(2026, 9, 6, 10));
    await db.setMeta(kMetaLastPoint, '2026-09-06T10:00:00.000000Z');

    final r = await e2ee.enable('strong-pass-1');
    expect(r.ok, true, reason: r.error ?? '');
    expect(r.pushed, greaterThan(0), reason: '种子+新流水全部重推');
    expect(client.keyUploads, hasLength(1));
    expect(client.keysOnServer, isNotNull);

    // AC：server 只见密文——推送行是 {table,id,updated_at,deleted,payload}，
    // payload 为密文 envelope；任何业务明文值不得出现在推送体
    final dumped = client.pushedRows.toString();
    expect(dumped, contains('aes-256-gcm'));
    expect(dumped, isNot(contains('机密备注')), reason: '备注明文泄漏到同步管道！');
    expect(dumped, isNot(contains('"note"')), reason: '字段名明文出现（payload 应为整行密文）');
    for (final row in client.pushedRows) {
      expect(row.keys.toSet(), {'table', 'id', 'updated_at', 'deleted', 'payload'});
    }

    // 标志与游标继承
    expect(await db.getMeta(kMetaE2eeEnabled), '1');
    expect(await db.getMeta(kMetaE2eePoint), '2026-09-06T10:00:00.000000Z');
  });

  test('密文同步 roundtrip：A 启用推密文 → B（新库）恢复密钥后拉取合并', () async {
    // 设备 A：启用 + 写数据 + 密文同步
    final r = await e2ee.enable('device-a-pass');
    expect(r.ok, true);
    await db.ledgerDao.insertTransaction(
        bookUuid: (await db.ledgerDao.defaultBook())!.uuid,
        categoryUuid: 'sc2-e-survival-food',
        kind: 'income',
        amount: 9900,
        note: '跨设备工资',
        occurredAt: DateTime(2026, 9, 6, 11));
    final outcome = await e2ee.syncNowE2ee();
    expect(outcome, isNotNull);
    expect(outcome!.state, 'ok', reason: outcome.error ?? '');
    expect(outcome.pushed, greaterThan(0));

    // server 侧状态 = 假客户端（pull 返回全部密文行）
    final serverRows = [
      ...client.pushedRows,
    ];

    // 设备 B：全新库 + 同一 vault？不——新设备新 vault，从 server 信封恢复
    final vaultB = MemoryKeyVault();
    final dbB = AppDb.test(NativeDatabase.memory(), masterKey: _mk(vault: vaultB));
    await seedIfEmpty(dbB, lang: 'zh', catalog: loadTestSeedCatalog());
    await seedItemsIfEmpty(dbB, lang: 'zh', catalog: loadTestSeedCatalog());
    await dbB.setMeta(kMetaBaseUrl, 'http://127.0.0.1:8787');
    await dbB.setMeta(kMetaToken, 'tok');
    final clientB = FakeE2eeClient();
    clientB.keysOnServer = client.keysOnServer; // server 信封
    clientB.pullResponse = serverRows; // server 密文行
    final e2eeB = E2eeSyncService(dbB, dbB.masterKey, client: clientB);

    final adopt = await e2eeB.adoptFromServer('device-a-pass');
    expect(adopt.ok, true, reason: adopt.error ?? '');
    final pulled = await e2eeB.syncNowE2ee();
    expect(pulled, isNotNull);
    expect(pulled!.state, 'ok', reason: pulled.error ?? '');
    expect(pulled.pulled, greaterThan(0));

    // 数据到达：跨设备工资可见且金额一致
    final txnsB = await scanTxns(dbB);
    final income = txnsB.firstWhere((t) => t.amount == 9900);
    expect(income.note, '跨设备工资');
    await dbB.close();
  });

  test('锁定态：缓存丢失时 syncNowE2ee 返回 locked（探测吊销但不推业务行）', () async {
    final r = await e2ee.enable('resume-me-pass');
    expect(r.ok, true, reason: r.error ?? '');
    // 进程重启模拟（H1：无锁定仪式——此态=密钥事件需口令恢复）：
    // 缓存被清 + 全新实例（db/masterKey/RowStore 均为新进程态），meta 同步配置搬过去
    await vault.delete('dek_cache');
    final mkFresh = _mk(vault: vault);
    final dbFresh = AppDb.test(NativeDatabase.memory(), masterKey: mkFresh);
    for (final k in [kMetaBaseUrl, 'sync_token', kMetaE2eeEnabled, kMetaE2eePoint]) {
      await dbFresh.setMeta(k, await db.getMeta(k));
    }
    final e2eeFresh = E2eeSyncService(dbFresh, mkFresh, client: client);
    final pushedBefore = client.pushedRows.length;
    final outcome = await e2eeFresh.syncNowE2ee();
    expect(outcome, isNotNull);
    // 2026-10-28：锁定态改为 'locked'（区别于密钥真缺失），且先做一次
    // 吊销探测（getKeys，不涉密钥）——但绝不推业务行
    expect(outcome!.state, 'locked');
    expect(client.pushedRows.length, pushedBefore, reason: '锁定态零业务数据上行');
    await dbFresh.close();

    // 密钥事件：口令恢复（本地信封在 → unlock 路径）后同步恢复可用（AC①②）
    final resume = await e2ee.resumeWithPassphrase('resume-me-pass');
    expect(resume.ok, true, reason: resume.error ?? '');
    final outcome2 = await e2ee.syncNowE2ee();
    expect(outcome2!.state, 'ok', reason: outcome2.error ?? '');
  });

  test('配置完成后零额外点击：enable 后连续两轮 syncNowE2ee 全程无口令（AC①）', () async {
    final r = await e2ee.enable('zero-click-pass');
    expect(r.ok, true);
    // 新"进程"（新服务实例，内存 DEK 消亡）→ vault 缓存自动载入，零口令零点击
    final e2eeFresh = E2eeSyncService(db, db.masterKey, client: client);
    final o1 = await e2eeFresh.syncNowE2ee();
    expect(o1!.state, 'ok', reason: o1.error ?? '');
    final o2 = await e2eeFresh.syncNowE2ee();
    expect(o2!.state, 'ok', reason: o2.error ?? '');
  });

  test('未启用时 syncNowE2ee 返回 null（上层走 v3）', () async {
    final outcome = await e2ee.syncNowE2ee();
    expect(outcome, isNull);
  });

  test('LWW：pull 回来的旧数据不覆盖本地新数据（行级仲裁语义不变）', () async {
    await e2ee.enable('lww-pass');
    // 本地写入一笔（updated_at=now）
    await db.ledgerDao.insertTransaction(
        bookUuid: (await db.ledgerDao.defaultBook())!.uuid,
        categoryUuid: 'sc2-e-survival-food',
        kind: 'expense',
        amount: 7700,
        note: '本地新版本',
        occurredAt: DateTime(2026, 9, 6, 12));

    // server 侧同名行（旧）——手工构造：先推再取 uuid，改小 updated_at 重新封装
    final outcome1 = await e2ee.syncNowE2ee();
    expect(outcome1!.state, 'ok');
    final tm = await tokenMapOf(e2ee);
    final pushed = client.pushedRows
        .where((r) => r['table'] == tm['transactions'])
        .last; // 最后推的就是本地新行
    final cipher = await e2ee.masterKey.requireCipher();
    final pushedAad = FieldCipher.rowAad(
        'transactions', pushed['id'] as String);
    final opened = Map<String, Object?>.from(
        (await cipher.open(pushed['payload'] as String, aad: pushedAad)) as Map);
    opened['note'] = '服务器旧版本';
    opened['updated_at'] = '2026-01-01T00:00:00.000000Z';
    client.pullResponse = [
      {
        'table': 'transactions',
        'id': opened['uuid'],
        'updated_at': opened['updated_at'],
        'deleted': false,
        'payload': await cipher.seal(opened, aad: pushedAad),
      }
    ];

    final outcome2 = await e2ee.syncNowE2ee();
    expect(outcome2!.state, 'ok');
    final row = (await scanTxns(db))
        .firstWhere((t) => t.uuid == opened['uuid'] as String);
    expect(row.note, '本地新版本', reason: 'LWW 行级：本地新者胜');
  });

  test('SyncService 分派：一律走 E2EE 密文管道（明文通道已清理）', () async {
    await e2ee.enable('dispatch-pass');
    final svc = SyncService(e2ee: e2ee);
    final outcome = await svc.syncNow();
    expect(outcome.state, 'ok', reason: outcome.error ?? '');
  });

  test('records 域多端同步（2026-09-08）：门控六路由走密文管道 + v2 独立游标 + 跨设备到达', () async {
    // 设备 A：启用（legacy 全量重推）
    final r = await e2ee.enable('routes-pass');
    expect(r.ok, true, reason: r.error ?? '');
    // legacy 游标推到远未来——门控行 updated_at 早于它也必须照推（v2 游标独立，
    // 否则旧游标吞新表行=跨设备漏行）
    await db.setMeta(kMetaE2eePoint, '2099-01-01T00:00:00.000000Z');
    final suuid = await db.scheduleDao.insertEntry(title: '复诊提醒', date: '2026-09-20');
    final vuuid = await db.vaultDao.insertEntry(
        site: '站点A', username: 'user1', password: 'P@ss机密99');
    final huuid = await db.healthDao.insertEntry(date: '2026-09-08', org: '市一医院');

    final outcome = await e2ee.syncNowE2ee();
    expect(outcome, isNotNull);
    expect(outcome!.state, 'ok', reason: outcome.error ?? '');

    final tm4 = await tokenMapOf(e2ee);
    final pushedTables = client.pushedRows.map((x) => x['table']).toSet();
    expect(pushedTables,
        containsAll([tm4['schedules'], tm4['vault_entries'], tm4['health_visits']]));
    expect(client.lastPullTables, isNotNull, reason: '相B 带 tables 过滤拉取');
    final dumped = client.pushedRows.toString();
    expect(dumped, isNot(contains('P@ss机密99')), reason: '密码明文不得进同步管道');
    expect(dumped, isNot(contains('复诊提醒')), reason: '业务明文不得进同步管道');

    // 游标分轨：legacy 保持 2099；v2 已推进
    expect(await db.getMeta(kMetaE2eePoint), '2099-01-01T00:00:00.000000Z',
        reason: '门控集不推进 legacy 游标');
    expect(await db.getMeta(kMetaE2eePointV2), isNotNull);

    // 设备 B：新库 + adoptFromServer + 全量拉取 → 三域数据到达
    final vaultB = MemoryKeyVault();
    final dbB = AppDb.test(NativeDatabase.memory(), masterKey: _mk(vault: vaultB));
    await dbB.setMeta(kMetaBaseUrl, 'http://127.0.0.1:8787');
    await dbB.setMeta(kMetaToken, 'tok');
    final clientB = FakeE2eeClient();
    clientB.keysOnServer = client.keysOnServer;
    clientB.pullResponse = [...client.pushedRows];
    final e2eeB = E2eeSyncService(dbB, dbB.masterKey, client: clientB);
    final adopt = await e2eeB.adoptFromServer('routes-pass');
    expect(adopt.ok, true, reason: adopt.error ?? '');
    final pulled = await e2eeB.syncNowE2ee();
    expect(pulled, isNotNull);
    expect(pulled!.state, 'ok', reason: pulled.error ?? '');

    expect((await dbB.scheduleDao.entryByUuid(suuid))!.title, '复诊提醒');
    expect((await dbB.vaultDao.entryByUuid(vuuid))!.password, 'P@ss机密99');
    expect((await dbB.healthDao.entryByUuid(huuid))!.org, '市一医院');
    await dbB.close();
  });

  test('旧 server 拒 L1 迁移=整轮失败（2026-10-15 部署纪律：server 先行升级）', () async {
    final r = await e2ee.enable('good-pass');
    expect(r.ok, true, reason: r.error ?? '');

    // 旧 server（<1.44.0）：无 /e2ee/tables/rename → 迁移 404 → 整轮失败
    //（旧语义「门控 400 降级 warning」已亡——token 行旧 server 全拒，升级
    // 窗口从「warning 降级」变为「硬失败逼升级」；生产部署序=server 先升）
    final oldClient = _OldServerClient();
    final svc = E2eeSyncService(db, db.masterKey,
        client: oldClient, groupCipher: (g) async => null);
    final o = await svc.syncNowE2ee();
    expect(o!.state, 'failed', reason: '旧 server 必须整轮失败（不产半态）');
    expect(await db.getMeta(kMetaTableTokenMigrated), isNull,
        reason: '迁移标记不写（失败重试幂等）');
  });

  test('照片 blob 附件通道（2026-09-08）：A enable+拍照+sync → B adopt+sync → B 端照片可读', () async {
    // 设备 A：启用 E2EE + 拍照落库（密文+FEK+哈希名）
    final r = await e2ee.enable('photo-pass-1');
    expect(r.ok, true, reason: r.error ?? '');
    final storeA = _MemStore(() => db.rs.cipherOrNull());
    final photoBytes = Uint8List.fromList([7, 7, 7, 7, 7]);
    final saved = await storeA.save(photoBytes, ext: 'jpg');
    final itemUuid = await db.itemDao.insertItem(
        name: '照片物品', kind: 'physical', categoryUuid: 'seed-cat-p-01');
    final row = (await db.rs.byUuid('items', itemUuid))!;
    await db.rs.put('items', {
      ...row,
      'photo_meta': encodePhotoMeta(
          [ItemPhotoMetaEntry(file: saved.file, fek: saved.fek)]),
    });

    // A 全量 sync：SyncNotifier ok 分支尾部触发 blob 通道
    final notifierA = SyncNotifier(SyncService(e2ee: e2ee), db,
        blobSyncer: () async => PhotoBlobSyncer(db, storeA, client));
    await notifierA.sync();
    expect(notifierA.state.messageCode, 'ok', reason: notifierA.state.error ?? '');
    expect(notifierA.state.warning, isNull, reason: '照片通道成功不产生 warning');
    expect(client.blobStore.containsKey(saved.file), isTrue, reason: '照片 blob 已上 server');

    // 设备 B：新库 + adopt（同 DEK 体系）+ sync → 记录与照片本体均到达
    final vaultB = MemoryKeyVault();
    final dbB = AppDb.test(NativeDatabase.memory(), masterKey: _mk(vault: vaultB));
    await dbB.setMeta(kMetaBaseUrl, 'http://127.0.0.1:8787');
    await dbB.setMeta(kMetaToken, 'tok');
    final clientB = FakeE2eeClient(blobStore: client.blobStore); // 共享同一"server"
    clientB.keysOnServer = client.keysOnServer;
    clientB.pullResponse = [...client.pushedRows];
    final e2eeB = E2eeSyncService(dbB, dbB.masterKey, client: clientB);
    final adopt = await e2eeB.adoptFromServer('photo-pass-1');
    expect(adopt.ok, true, reason: adopt.error ?? '');

    final storeB = _MemStore(() => dbB.rs.cipherOrNull());
    final notifierB = SyncNotifier(SyncService(e2ee: e2eeB), dbB,
        blobSyncer: () async => PhotoBlobSyncer(dbB, storeB, clientB));
    await notifierB.sync();
    expect(notifierB.state.messageCode, 'ok', reason: notifierB.state.error ?? '');

    // B 端照片可读（FEK 解出原图字节）
    expect(await storeB.exists(saved.file), isTrue);
    expect(await storeB.read(saved.file, fek: saved.fek), photoBytes,
        reason: 'B 端解密还原原图');
    await dbB.close();
  });

  test('照片通道升级窗口兼容：旧 server 无 blob 路由 → 同步仍 ok + warning', () async {
    final r = await e2ee.enable('old-srv-photo');
    expect(r.ok, true, reason: r.error ?? '');
    final storeA = _MemStore(() => db.rs.cipherOrNull());
    final saved = await storeA.save(Uint8List.fromList([1, 2, 3]), ext: 'png');
    final itemUuid = await db.itemDao.insertItem(
        name: '升级窗口照片', kind: 'physical', categoryUuid: 'seed-cat-p-01');
    final row = (await db.rs.byUuid('items', itemUuid))!;
    await db.rs.put('items', {
      ...row,
      'photo_meta': encodePhotoMeta(
          [ItemPhotoMetaEntry(file: saved.file, fek: saved.fek)]),
    });

    final old = _OldServerClient();
    final notifier = SyncNotifier(SyncService(e2ee: e2ee), db,
        blobSyncer: () async => PhotoBlobSyncer(db, storeA, old));
    await notifier.sync();
    expect(notifier.state.messageCode, 'ok', reason: 'legacy 同步不受照片通道失败影响');
    expect(notifier.state.warning, contains('照片通道失败'),
        reason: '照片通道失败降级为用户可见 warning');
  });

  test('改口令后新信封上传，旧口令失效新口令可解（口令密钥事件）', () async {
    await e2ee.enable('original-pass');
    final r = await e2ee.changePassphrase('original-pass', 'renewed-pass');
    expect(r.ok, true, reason: r.error ?? '');
    expect(client.keyUploads, hasLength(2), reason: '新信封已上传 server');

    // 缓存被清后：旧口令失效，新口令恢复
    await vault.delete('dek_cache');
    final mk = _mk(vault: vault);
    await vault.delete('dek_cache');
    await expectLater(
        mk.unlock('original-pass'), throwsA(isA<MasterKeyException>()));
    await mk.unlock('renewed-pass');
    expect(await mk.status(), MasterKeyStatus.unlocked);
  });

  test('改口令上传失败回滚（CR-A1a-016）：本机口令恢复旧值、server 未改', () async {
    final r0 = await e2ee.enable('old-pass-1');
    expect(r0.ok, true, reason: r0.error ?? '');

    client.putKeysFail = true;
    final r = await e2ee.changePassphrase('old-pass-1', 'new-pass-1');
    expect(r.ok, isFalse, reason: '上传失败必须报错');
    client.putKeysFail = false;

    // 回滚生效：旧口令可解锁、新口令不可（本机/server 不再双轨）
    expect((await e2ee.resumeWithPassphrase('old-pass-1')).ok, isTrue);
    expect((await e2ee.resumeWithPassphrase('new-pass-1')).ok, isFalse);
  });

  test('adoptFromServer 信封字段缺失归一（CR-A1b-014）：不裸抛 TypeError', () async {
    client.keysOnServer = {'salt': '00', 'kdf_params': '{}'}; // 缺 wrapped_dek
    final r = await e2ee.adoptFromServer('any-pass');
    expect(r.ok, isFalse);
    expect(r.error, contains('e2ee_envelope_incomplete'));
  });

  test('他机改口令缺口（2026-09-08 实锚）：本机旧信封拒绝新口令→回退 server 信封恢复', () async {
    // 设备 A 启用（本地+server 信封=old-pass）
    final r = await e2ee.enable('old-pass-x');
    expect(r.ok, true, reason: r.error ?? '');

    // 设备 B：恢复密钥后改口令为 new-pass（server 信封刷新）
    final vaultB = MemoryKeyVault();
    final dbB = AppDb.test(NativeDatabase.memory(), masterKey: _mk(vault: vaultB));
    await dbB.setMeta(kMetaBaseUrl, 'http://127.0.0.1:8787');
    await dbB.setMeta(kMetaToken, 'tok');
    final e2eeB = E2eeSyncService(dbB, dbB.masterKey, client: client);
    final adopt = await e2eeB.adoptFromServer('old-pass-x');
    expect(adopt.ok, true, reason: adopt.error ?? '');
    final ch = await e2eeB.changePassphrase('old-pass-x', 'new-pass-y');
    expect(ch.ok, true, reason: ch.error ?? '');
    await dbB.close();

    // 设备 A：DEK 缓存丢失 + 全新 masterKey 实例（本地信封=旧口令裹），
    // 输入**新口令**应回退 server 信封恢复成功（旧逻辑此处直接"口令不正确"困死）
    await vault.delete('dek_cache');
    final mkFresh = _mk(vault: vault);
    final e2eeFresh = E2eeSyncService(db, mkFresh, client: client);
    final resume = await e2eeFresh.resumeWithPassphrase('new-pass-y');
    expect(resume.ok, true, reason: resume.error ?? '');
    expect(await mkFresh.status(), MasterKeyStatus.unlocked);

    // 反向兜底：两头都解不开 → 定向指引（非裸"口令不正确"）
    await vault.delete('dek_cache');
    final mkStale = _mk(vault: vault);
    await vault.delete('dek_cache');
    final e2eeStale = E2eeSyncService(db, mkStale, client: client);
    final bad = await e2eeStale.resumeWithPassphrase('totally-wrong');
    expect(bad.ok, false);
    expect(bad.error, contains('e2ee_pass_wrong'));
  });

  test('恢复码：enable 生成并上传 recovery；新设备用码恢复', () async {
    final r = await e2ee.enable('recover-pass');
    expect(r.ok, true, reason: r.error ?? '');
    expect(r.recoveryCode, isNotNull);
    expect(r.recoveryCode!.split(' ').length, 12);
    expect(client.recoveryUploads, hasLength(1));
    expect(client.recoveryUploads.single['kind'], 'recovery');
    expect(r.recoveryWarning, isNull);

    // 新设备：同一 fake server（只有 recovery 信封 + passphrase 信封）
    final vaultB = MemoryKeyVault();
    final dbB = AppDb.test(NativeDatabase.memory(), masterKey: _mk(vault: vaultB));
    await dbB.setMeta(kMetaBaseUrl, 'http://127.0.0.1:8787');
    await dbB.setMeta(kMetaToken, 'tok');
    final e2eeB = E2eeSyncService(dbB, dbB.masterKey, client: client);
    final rec = await e2eeB.adoptWithRecoveryCode(
      mnemonic: r.recoveryCode!,
      newPassphrase: 'new-recover-pass',
    );
    expect(rec.ok, true, reason: rec.error ?? '');
    expect(await dbB.masterKey.status(), MasterKeyStatus.unlocked);
    // 新口令信封已刷新；恢复信封仍只有一份
    expect(client.keyUploads, hasLength(2));
    expect(client.recoveryUploads, hasLength(1));
    await dbB.close();
  });

  test('旧 server 能力探测：不上传 recovery，启用成功 + warning', () async {
    client.supportsRecovery = false;
    final r = await e2ee.enable('old-server-pass');
    expect(r.ok, true, reason: r.error ?? '');
    expect(r.recoveryCode, isNull);
    expect(r.recoveryWarning, contains('不支持'));
    expect(client.recoveryUploads, isEmpty);
    expect(client.keyUploads, hasLength(1));
  });

  test('恢复信封上传失败：启用成功 + warning，可重试', () async {
    client.putRecoveryKeysFail = true;
    final r = await e2ee.enable('warn-pass');
    expect(r.ok, true, reason: r.error ?? '');
    expect(r.recoveryCode, isNotNull);
    expect(r.recoveryWarning, contains('恢复码'));
    expect(client.recoveryUploads, isEmpty);

    client.putRecoveryKeysFail = false;
    final retry = await e2ee.retryUploadRecovery();
    expect(retry.ok, true, reason: retry.error ?? '');
    expect(client.recoveryUploads, hasLength(1));
  });

  test('重生成恢复码：旧码失效、新码可用', () async {
    final r = await e2ee.enable('regen-pass');
    final oldCode = r.recoveryCode!;
    final regen = await e2ee.regenerateRecoveryCode('regen-pass');
    expect(regen.ok, true, reason: regen.error ?? '');
    final newCode = regen.recoveryCode!;
    expect(newCode, isNot(oldCode));
    expect(client.recoveryUploads, hasLength(2));

    final vaultB = MemoryKeyVault();
    final dbB = AppDb.test(NativeDatabase.memory(), masterKey: _mk(vault: vaultB));
    await dbB.setMeta(kMetaBaseUrl, 'http://127.0.0.1:8787');
    await dbB.setMeta(kMetaToken, 'tok');
    final e2eeB = E2eeSyncService(dbB, dbB.masterKey, client: client);
    final oldTry = await e2eeB.adoptWithRecoveryCode(
        mnemonic: oldCode, newPassphrase: 'new-pass');
    expect(oldTry.ok, isFalse);
    final newTry = await e2eeB.adoptWithRecoveryCode(
        mnemonic: newCode, newPassphrase: 'new-pass');
    expect(newTry.ok, true, reason: newTry.error ?? '');
    await dbB.close();
  });

  test('密钥身份硬闸（2026-10-20 多 DEK 事故根修）：本机 key_id 与服务器不符时零推送', () async {
    final r = await e2ee.enable('local-key-pass');
    expect(r.ok, true, reason: r.error ?? '');
    client.pushedRows.clear();
    client.pushedKeyIds.clear();

    // 服务器信封换成另一把 DEK（模拟历史分叉/另一设备先启用）
    final otherMk = _mk();
    final otherEnvelope = await otherMk.setup('other-key-pass');
    client.keysOnServer = {
      'wrapped_dek': otherEnvelope,
      'salt': '00',
      'kdf_params': '{}',
      'key_id': otherMk.keyId,
    };

    final out = await e2ee.syncNowE2ee();
    expect(out, isNotNull);
    expect(out!.state, 'failed');
    expect(out.error, contains('e2ee_key_mismatch_server'));
    expect(client.pushedRows, isEmpty, reason: '异钥同步必须在 push 前阻断');
  });

  test('resumeWithPassphrase 不再“本地能解就算成功”：服务器异钥必须报错/adopt', () async {
    final r = await e2ee.enable('local-only-pass');
    expect(r.ok, true, reason: r.error ?? '');

    final otherMk = _mk();
    final otherEnvelope = await otherMk.setup('server-only-pass');
    client.keysOnServer = {
      'wrapped_dek': otherEnvelope,
      'salt': '00',
      'kdf_params': '{}',
      'key_id': otherMk.keyId,
    };

    final resumed = await e2ee.resumeWithPassphrase('local-only-pass');
    expect(resumed.ok, false,
        reason: '本机口令只能解本机旧信封，不能冒充服务器信封');
    expect(resumed.error, contains('e2ee_key_mismatch_server'));
  });

  test('enable 并发败者（409 KEY_MISMATCH）必须丢弃本机新 DEK，不能留下异钥', () async {
    client.putKeysConflict = true;
    final r = await e2ee.enable('race-loser-pass');
    expect(r.ok, false);
    expect(r.error, contains('e2ee_other_device_enabled'));
    expect(await db.masterKey.isConfigured, isFalse,
        reason: '败者本机不能保留刚生成的 DEK');
  });

  test('push 必须携带本机 key_id（服务器据此拒收异钥密文）', () async {
    final r = await e2ee.enable('push-key-id-pass');
    expect(r.ok, true, reason: r.error ?? '');
    expect(client.pushedKeyIds, isNotEmpty);
    expect(client.pushedKeyIds.every((k) => k == e2ee.masterKey.keyId), isTrue);
  });

  test('同步注册补全（2026-10-29）：notes/vault_members 历史行回填并置标记', () async {
    final r = await e2ee.enable('backfill-pass');
    expect(r.ok, true, reason: r.error ?? '');
    final now = nowUtcIso();
    await db.rs.put('notes', {
      'uuid': 'note-backfill-1',
      'owner_id': 'me',
      'created_at': now,
      'updated_at': now,
      'deleted': false,
      'title': '回填',
      'text': '这条历史速记必须补推',
    });
    await db.rs.put('vault_members', {
      'uuid': 'vm-backfill-1',
      'owner_id': 'me',
      'created_at': now,
      'updated_at': now,
      'deleted': false,
      'table': 'notes',
      'target_uuid': 'note-backfill-1',
    });
    // 模拟「漏注册时代」：push 游标已越过这两行 → 仅靠增量永远不会推
    await db.setMeta(kMetaE2eePointV2, '2099-01-01T00:00:00.000000Z');
    client.pushedRows.clear();

    final out = await e2ee.syncNowE2ee();
    expect(out, isNotNull);
    expect(out!.state, 'ok', reason: out.error ?? '');
    final tokens = await tokenMapOf(e2ee);
    final noteToken = tokens['notes'];
    final vaultToken = tokens['vault_members'];
    expect(noteToken, isNotNull);
    expect(vaultToken, isNotNull);
    expect(
      client.pushedRows.any((row) => row['table'] == noteToken),
      isTrue,
      reason: 'notes 历史行必须被一次性回填推送',
    );
    expect(
      client.pushedRows.any((row) => row['table'] == vaultToken),
      isTrue,
      reason: 'vault_members 历史行必须被一次性回填推送',
    );
    expect(await db.getMeta(kMetaRouteBackfillV1), '1');
  });

  test('B6 指纹快速路径（2026-10-29）：无变化跳过 pull；有变化全量；404 回落', () async {
    final r = await e2ee.enable('fp-pass-2026');
    expect(r.ok, true, reason: r.error ?? '');
    client.digestMode = 'dynamic';
    client.pullResponse = [];
    client.forcePull = [];
    // enable 阶段的内部同步在 digestMode=off 时已把实例级 _digestOk 关闭
    // ——用新实例承载快速路径（真实世界=升级后的新进程）。
    final svc = E2eeSyncService(db, db.masterKey, client: client);

    // 第一轮：全量 pull（尚无指纹），收尾存指纹
    final o1 = await svc.syncNowE2ee();
    expect(o1!.state, 'ok', reason: o1.error ?? '');
    expect(client.pullCalls, greaterThan(0));
    expect(await db.getMeta(kMetaE2eePullFp), isNotNull);

    // 第二轮：服务端无变化 → 跳过全量 pull（digest 仍被调用）
    final pullsBefore = client.pullCalls;
    final o2 = await svc.syncNowE2ee();
    expect(o2!.state, 'ok');
    expect(client.pullCalls, pullsBefore, reason: '指纹一致=零 pull');
    expect(client.digestCalls, greaterThanOrEqualTo(2));

    // 第三轮：他端写入新行 → 指纹变化 → 全量 pull 吃进
    final cipher = await db.masterKey.requireCipher();
    // forcePull=Fake 的"无视 tables 过滤"注入（pullResponse 按 wire token 过滤，
    // 真名行需走此通道——同 g-late 用例先例）
    client.forcePull = [
      {
        'table': 'transactions',
        'id': 'fp-row-1',
        'updated_at': '2026-10-29T00:00:00.000000Z',
        'deleted': false,
        'payload': await cipher.seal({'uuid': 'fp-row-1', 'note': '指纹新行'}),
      }
    ];
    final o3 = await svc.syncNowE2ee();
    expect(o3!.state, 'ok');
    expect(client.pullCalls, greaterThan(pullsBefore), reason: '指纹变化必拉');
    expect(await db.rs.byUuid('transactions', 'fp-row-1'), isNotNull);

    // 第四轮：模拟旧 server（404）→ 回落全量 pull，不炸
    client.digestMode = 'off';
    final e2eeOld = E2eeSyncService(db, db.masterKey, client: client);
    final pullsBefore4 = client.pullCalls;
    final o4 = await e2eeOld.syncNowE2ee();
    expect(o4!.state, 'ok', reason: o4.error ?? '');
    expect(client.pullCalls, greaterThan(pullsBefore4));
  });

  // 2026-12-08 债1：同步网络错误 code 化链路（原裸中文 message 零 l10n）
  // ——SyncApiException(code:netUnreachable) → outcome.state='netUnreachable'
  // → UI statusLineOf 映射 errNetUnreachable（12-05 批 13 语言键）
  test('同步网络错误 state=netUnreachable（UI 13 语言映射链守护）', () async {
    final r = await e2ee.enable('net-pass-2026');
    expect(r.ok, true, reason: r.error ?? '');
    client.pullNetFail = true;
    final o = await e2ee.syncNowE2ee();
    expect(o!.state, 'netUnreachable',
        reason: '网络不可达必须细分 state（UI 层才能映射 l10n 键），'
            '实际：${o.state}/${o.error}');
    client.pullNetFail = false;
  });


  // 2026-12-05 真机四端实锚（红米）：登录后长期锁定（锁定态不 pull），
  // 解锁后首轮只显示部分数据（4 期初+3 账户 / 服务器 7+7）——「立即同步」
  // 拉不回剩余行，杀进程重启后才全量可见。本用例完整复刻该时序，钉死
  // 「数据完整性必须与锁定门禁解耦 + 端上行数==服务器行数」的守护断言。
  test('红米实锚（2026-12-05）：早同步→锁定→他端加行→解锁轮1→立即同步→新实例（重启）全量', () async {
    // ---- 设备 A（华为角色）：启用 + 早期 2 账户 ----
    final vaultA = MemoryKeyVault();
    final dbA =
        AppDb.test(NativeDatabase.memory(), masterKey: _mk(vault: vaultA));
    await seedIfEmpty(dbA, lang: 'zh', catalog: loadTestSeedCatalog());
    await dbA.setMeta(kMetaBaseUrl, 'http://127.0.0.1:8787');
    await dbA.setMeta(kMetaToken, 'tok');
    final client = FakeE2eeClient();
    final e2eeA = E2eeSyncService(dbA, dbA.masterKey, client: client);
    final rA = await e2eeA.enable('huawei-pass');
    expect(rA.ok, true, reason: rA.error ?? '');
    Future<void> addAccounts(int n, int base) async {
      for (var i = 0; i < n; i++) {
        await dbA.accountDao.insertAccount(
            name: 'acc-$base$i',
            kind: i % 2 == 0 ? 'savings' : 'credit',
            initialBalanceCents: 10000 + i);
      }
    }

    await addAccounts(2, 0);
    final oA1 = await e2eeA.syncNowE2ee();
    expect(oA1!.state, 'ok', reason: oA1.error ?? '');
    // server 落盘（pushedRows → pullResponse：Fake 的 server 语义）
    client.pullResponse = [...client.pushedRows];

    // ---- 设备 B（红米角色）：早期 adopt + 同步 → 锁定 ----
    final vaultB = MemoryKeyVault();
    final dbB =
        AppDb.test(NativeDatabase.memory(), masterKey: _mk(vault: vaultB));
    await seedIfEmpty(dbB, lang: 'zh', catalog: loadTestSeedCatalog());
    await dbB.setMeta(kMetaBaseUrl, 'http://127.0.0.1:8787');
    await dbB.setMeta(kMetaToken, 'tok');
    final e2eeB = E2eeSyncService(dbB, dbB.masterKey, client: client);
    final adoptB = await e2eeB.adoptFromServer('huawei-pass');
    expect(adoptB.ok, true, reason: adoptB.error ?? '');
    final oB0 = await e2eeB.syncNowE2ee();
    expect(oB0!.state, 'ok', reason: oB0.error ?? '');
    // B 锁定（真实=自动锁定/冷启动；锁定态至今不 pull）
    await dbB.masterKey.lock();
    expect(await dbB.masterKey.status(), MasterKeyStatus.locked);

    // ---- A：新增 5 账户（服务器累计 7）+同步 ----
    await addAccounts(5, 2);
    final oA2 = await e2eeA.syncNowE2ee();
    expect(oA2!.state, 'ok', reason: oA2.error ?? '');
    client.pullResponse = [...client.pushedRows];
    // L1：wire 行 table=token——真名断言经 tokenMap 换算（同 tokenMapOf 先例）
    final tokenMap =
        await tokenMapOf(e2eeA);
    final accountsToken = tokenMap['accounts'];
    final serverAccounts = client.pullResponse
        .where((r) => r['table'] == accountsToken)
        .length;
    expect(serverAccounts, greaterThanOrEqualTo(7), reason: '服务器至少 7 账户行');

    // ---- B：解锁 → 轮 1（红米生物识别解锁那轮）----
    await dbB.masterKey.unlock('huawei-pass');
    final oB1 = await e2eeB.syncNowE2ee();
    expect(oB1!.state, 'ok', reason: oB1.error ?? '');
    final bad1 = await dbB.getMeta(kMetaE2eeBadCipher);
    // 守护断言①：解锁后首轮全量拉回——解密失败计数必须为 0/无
    // （实锚现场：badCipher>0 → 3+4 行被静默跳过 → 「部分同步」）
    final visibleAccounts = (await dbB.rs.scan('accounts')).length;
    expect(bad1, isNull, reason: '轮1 解密验证失败计数：$bad1（>0=部分行被跳过）');
    // 守护断言②：端上行数==服务器行数（数据完整性，与门禁无关）
    expect(visibleAccounts, serverAccounts,
        reason: '端上可见账户行数($visibleAccounts)必须==服务器($serverAccounts)');

    // ---- B：轮 2（「立即同步」——现场实锚拉不回）----
    final oB2 = await e2eeB.syncNowE2ee();
    expect(oB2!.state, 'ok', reason: oB2.error ?? '');
    expect((await dbB.rs.scan('accounts')).length, serverAccounts,
        reason: '立即同步后行数不回退/不缺');

    // ---- B：新实例（杀进程重启）→ 轮 3 ----
    final e2eeB3 = E2eeSyncService(dbB, dbB.masterKey, client: client);
    final oB3 = await e2eeB3.syncNowE2ee();
    expect(oB3!.state, 'ok', reason: oB3.error ?? '');
    expect((await dbB.rs.scan('accounts')).length, serverAccounts,
        reason: '重启后行数必须仍全量');
    await dbB.close();
    await dbA.close();
  });

  // 2026-12-05 红米屏幕冻结实锚·第二层（UI 数据流）：库层全绿但真机屏幕
  // 只显示部分行（数字每次不同），杀进程重启才全量——病灶在「库→UI 流」。
  // 本用例订阅真实 DAO watch 流（与页面同一条链路），断言**流最终发射值
  // ==库内值**：同步落库后流必须收敛到全量，立即同步（零写入）不回退。
  test('UI 流守护（12-05 屏幕冻结实锚）：同步落库后 watch 流最终发射==库值', () async {
    // ---- 设备 A：启用+7 账户+上行（复用红米实锚结构）----
    final vaultA = MemoryKeyVault();
    final dbA =
        AppDb.test(NativeDatabase.memory(), masterKey: _mk(vault: vaultA));
    await seedIfEmpty(dbA, lang: 'zh', catalog: loadTestSeedCatalog());
    await dbA.setMeta(kMetaBaseUrl, 'http://127.0.0.1:8787');
    await dbA.setMeta(kMetaToken, 'tok');
    final client = FakeE2eeClient();
    final e2eeA = E2eeSyncService(dbA, dbA.masterKey, client: client);
    final rA = await e2eeA.enable('huawei-pass');
    expect(rA.ok, true, reason: rA.error ?? '');
    for (var i = 0; i < 7; i++) {
      await dbA.accountDao.insertAccount(
          name: 'acc-$i', kind: i % 2 == 0 ? 'savings' : 'credit');
    }
    final oA = await e2eeA.syncNowE2ee();
    expect(oA!.state, 'ok', reason: oA.error ?? '');
    client.pullResponse = [...client.pushedRows];
    final accountsToken = (await tokenMapOf(e2eeA))['accounts'];
    final serverAccounts =
        client.pullResponse.where((r) => r['table'] == accountsToken).length;
    expect(serverAccounts, greaterThanOrEqualTo(7));

    // ---- 设备 B：锁定态历史 + **订阅 watch 流**（页面同款链路）----
    final vaultB = MemoryKeyVault();
    final dbB =
        AppDb.test(NativeDatabase.memory(), masterKey: _mk(vault: vaultB));
    await seedIfEmpty(dbB, lang: 'zh', catalog: loadTestSeedCatalog());
    await dbB.setMeta(kMetaBaseUrl, 'http://127.0.0.1:8787');
    await dbB.setMeta(kMetaToken, 'tok');
    final e2eeB = E2eeSyncService(dbB, dbB.masterKey, client: client);
    final adoptB = await e2eeB.adoptFromServer('huawei-pass');
    expect(adoptB.ok, true, reason: adoptB.error ?? '');
    await e2eeB.syncNowE2ee();
    await dbB.masterKey.lock(); // 红米长期锁定

    // 订阅（页面数据流同款）：收集每次发射
    final emissions = <int>[];
    final sub = dbB.accountDao.watchAccounts().listen((list) {
      emissions.add(list.where((a) => a.deleted != true).length);
    });
    addTearDown(sub.cancel);

    // ---- B 解锁 → 同步（=红米生物识别解锁那轮）----
    await dbB.masterKey.unlock('huawei-pass');
    final oB1 = await e2eeB.syncNowE2ee();
    expect(oB1!.state, 'ok', reason: oB1.error ?? '');

    // 等流收敛（密钥状态钩子触发重发+drift watch）
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final inDb = (await dbB.rs.scan('accounts')).length;
    expect(emissions, isNotEmpty, reason: '流必须有过发射');
    // 核心守护断言（2026-12-05 屏幕冻结实锚）：解锁即触发数据流重发——
    // 流最终发射==库值（修复前：emissions=[0] 流冻结在锁定态快照，
    // 库 7 行、屏幕 0 行——「解锁后数据不见、重启才出」的根因）
    expect(emissions.last, inDb,
        reason: '流最终发射(${emissions.last})必须==库值($inDb)——'
            '解锁/锁定必须触发数据流重发（密钥状态变化不写表，'
            'drift watch 不自发重发）');

    // ---- 立即同步（零写入）→ 流不回退、仍==库值 ----
    final oB2 = await e2eeB.syncNowE2ee();
    expect(oB2!.state, 'ok', reason: oB2.error ?? '');
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(emissions.last, (await dbB.rs.scan('accounts')).length,
        reason: '立即同步后流最终值必须仍==库值（不回退）');
    await dbB.close();
    await dbA.close();
  });

  // 2026-12-05 架构修复守护（负责人拍板「数据完整性≠门禁」）：锁定态照常
  // pull——密文行原样落库不解密；解锁瞬间全量已在本地（离线解锁也完整）。
  // 修复前：锁定态直接 return（不 pull）——长期锁定设备（红米实锚）解锁
  // 后才首次拉数据，用户感知=「数据没了/同步坏了」。
  test('锁定态 pull（2026-12-05 门禁解耦）：锁定期间拉取落库，解锁即全量', () async {
    // ---- A：启用 + 早期 2 账户 + 上行 ----
    final vaultA = MemoryKeyVault();
    final dbA =
        AppDb.test(NativeDatabase.memory(), masterKey: _mk(vault: vaultA));
    await seedIfEmpty(dbA, lang: 'zh', catalog: loadTestSeedCatalog());
    await dbA.setMeta(kMetaBaseUrl, 'http://127.0.0.1:8787');
    await dbA.setMeta(kMetaToken, 'tok');
    final client = FakeE2eeClient();
    final e2eeA = E2eeSyncService(dbA, dbA.masterKey, client: client);
    final rA = await e2eeA.enable('gate-pass');
    expect(rA.ok, true, reason: rA.error ?? '');
    for (var i = 0; i < 2; i++) {
      await dbA.accountDao.insertAccount(name: 'early-$i', kind: 'savings');
    }
    expect((await e2eeA.syncNowE2ee())!.state, 'ok');
    client.pullResponse = [...client.pushedRows];

    // ---- B：adopt+早同步（token 集缓存写入）→ 锁定 ----
    final vaultB = MemoryKeyVault();
    final dbB =
        AppDb.test(NativeDatabase.memory(), masterKey: _mk(vault: vaultB));
    await seedIfEmpty(dbB, lang: 'zh', catalog: loadTestSeedCatalog());
    await dbB.setMeta(kMetaBaseUrl, 'http://127.0.0.1:8787');
    await dbB.setMeta(kMetaToken, 'tok');
    final e2eeB = E2eeSyncService(dbB, dbB.masterKey, client: client);
    final adoptB = await e2eeB.adoptFromServer('gate-pass');
    expect(adoptB.ok, true, reason: adoptB.error ?? '');
    expect((await e2eeB.syncNowE2ee())!.state, 'ok');
    // token 集缓存必须已持久化（锁定态 pull 的前提）
    expect(await dbB.getMeta(kMetaTableTokens), isNotNull,
        reason: '解锁态同步后应持久化 token 集');
    await dbB.masterKey.lock();

    // ---- A：加 5 行（服务器累计 7）——B 处于锁定 ----
    for (var i = 0; i < 5; i++) {
      await dbA.accountDao.insertAccount(name: 'late-$i', kind: 'credit');
    }
    expect((await e2eeA.syncNowE2ee())!.state, 'ok');
    client.pullResponse = [...client.pushedRows];

    // ---- B 锁定态同步：state=locked 但**执行了 pull 落库** ----
    final pullsBefore = client.pullCalls;
    final oLock = await e2eeB.syncNowE2ee();
    expect(oLock!.state, 'locked', reason: '门禁状态语义保留');
    expect(client.pullCalls, greaterThan(pullsBefore),
        reason: '锁定态必须执行 pull（数据通道与门禁解耦）');
    // 原始 SQL 层断言（绕过 _parse——锁定态密文行不可见是正确门禁语义）：
    // 7 账户行**已在库**（锁定期间拉取落库，不解密原样存）
    final rawRows = await (dbB.select(dbB.records)
          ..where((r) => r.table.equals('accounts')))
        .get();
    expect(rawRows.length, greaterThanOrEqualTo(7),
        reason: '锁定期间 pull 的行必须已落库（解锁即全量、离线也完整）');

    // ---- B 解锁：无需网络（pullCalls 不增）即全量可见 ----
    final pullsAtUnlock = client.pullCalls;
    await dbB.masterKey.unlock('gate-pass');
    final visible = (await dbB.rs.scan('accounts')).length;
    expect(visible, rawRows.length,
        reason: '解锁瞬间全量可见（数据已在本地，不必等网络拉取）');
    expect(client.pullCalls, pullsAtUnlock,
        reason: '可见性恢复来自本地库（本断言点前无新 pull）');
    await dbB.close();
    await dbA.close();
  });
}

/// 内存照片存储：忠实模拟 IoItemPhotoStore（cipherGetter 双分支 + hex64 门禁）
class _MemStore with MemPhotoStoreList implements ItemPhotoStore {
  _MemStore(this.cipherGetter);

  final Future<FieldCipher?> Function()? cipherGetter;
  @override
  final files = <String, Uint8List>{};
  int _n = 0;

  @override
  Future<SavedPhoto> save(Uint8List bytes, {required String ext}) async {
    final cipher = await cipherGetter?.call();
    if (cipher != null) {
      final (fileBytes, fileName, fekEnv) =
          await PhotoFekCodec(cipher).encrypt(bytes);
      files[fileName] = fileBytes;
      return SavedPhoto(file: fileName, fek: fekEnv);
    }
    final name = 'plain-${_n++}.$ext';
    files[name] = bytes;
    return SavedPhoto(file: name);
  }

  @override
  Future<Uint8List?> read(String fileName, {String? fek}) async {
    final b = files[fileName];
    if (b == null) return null;
    if (fek == null) return b;
    final cipher = await cipherGetter?.call();
    if (cipher == null) return null;
    return PhotoFekCodec(cipher).decrypt(b, fek);
  }

  @override
  Future<void> delete(String fileName) async => files.remove(fileName);

  @override
  Future<void> wipeAll() async => files.clear();

  @override
  Future<void> writeRaw(String fileName, Uint8List bytes) async {
    if (fileName.length != 64 || !RegExp(r'^[a-f0-9]{64}$').hasMatch(fileName)) {
      throw ArgumentError('writeRaw 仅接受 64 位小写十六进制文件名');
    }
    files[fileName] = bytes;
  }
}

/// 模拟旧版 server（白名单无门控六表）：
/// push 含门控表 → 400 语义异常；pull 带 tables → 400；legacy 行为正常。
class _OldServerClient with OldServerPullDigest implements E2eeApiClient {
  @override
  Future<int> renameTables(Uri base, String token,
      {String? groupId, required Map<String, String> renames}) async {
    throw SyncApiException('Not Found', status: 404);
  }

  static const _gated = {
    'schedules',
    'vault_entries',
    'health_visits',
    'health_metrics',
    'health_medications',
    'health_exams',
  };

  int legacyPushCount = 0;

  @override
  Future<void> putKeys(Uri base, String token,
      {required String wrappedDek,
      required String salt,
      required String kdfParams,
      String kind = 'passphrase',
      String? keyId}) async {}

  @override
  Future<Map<String, dynamic>?> getKeys(Uri base, String token,
          {String kind = 'passphrase'}) async =>
      null;

  @override
  Future<bool> supportsRecoveryKinds(Uri base, String token) async => false;

  @override
  Future<({int applied, int skipped})> pushCipherRows(
      Uri base, String token, List<Map<String, Object?>> rows,
      {String? keyId}) async {
    if (rows.any((r) => _gated.contains(r['table']))) {
      throw SyncApiException('rows[0].table 必须为已知业务表');
    }
    legacyPushCount += rows.length;
    return (applied: rows.length, skipped: 0);
  }

  @override
  Future<List<Map<String, Object?>>> pullCipherRows(Uri base, String token,
      String? since, {List<String>? tables}) async {
    if (tables != null) {
      throw SyncApiException('tables 无已知业务表');
    }
    return const [];
  }

  // 旧 server 无附件通道路由（/e2ee/blobs/* → 404 语义）
  @override
  Future<({int applied, int skipped})> blobsPush(Uri base, String token,
      List<({String hash, String payload})> blobs, {String? groupId}) async {
    throw SyncApiException('旧服务器无照片通道路由');
  }

  @override
  Future<({List<String> found, List<String> missing})> blobsQuery(
      Uri base, String token, List<String> hashes, {String? groupId}) async {
    throw SyncApiException('旧服务器无照片通道路由');
  }

  @override
  Future<List<({String hash, String payload})>> blobsGet(
      Uri base, String token, List<String> hashes, {String? groupId}) async {
    throw SyncApiException('旧服务器无照片通道路由');
  }

  @override
  Future<int> blobsDelete(Uri base, String token, List<String> hashes,
      {String? groupId}) async {
    throw SyncApiException('旧服务器无照片通道路由');
  }
}
