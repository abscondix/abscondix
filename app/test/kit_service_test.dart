/// 应急包服务编排锚（E2c+B5 多包）——saveKit(建/改)/重装同钥/领取材料/
/// 删除清理/多包列表/软删触发重打包/token 通道。
library;

import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/config.dart' show kKitContactsMax;
import 'package:abscondix/core/crypto/kit_cipher.dart';
import 'package:abscondix/core/crypto/key_vault.dart';
import 'package:abscondix/core/crypto/master_key.dart';
import 'package:abscondix/core/crypto/token_store.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/emergency/kit_service.dart';
import 'package:abscondix/features/emergency/kit_text.dart';
import 'package:abscondix/l10n/app_localizations.dart' show lookupAppLocalizations;

class _FakeHttp extends KitHttp {
  _FakeHttp() : super(serverBase: () => '', token: '');
  final calls = <Map<String, Object?>>[];
  String claimBase = ''; // GET /emergency/kit 下发的 claim_base（空=回落 sync 域）
  String? throwPath; // 命中路径即抛（网络异常注入，CR-B6-003）
  int? postStatus; // POST /emergency/kit 状态码覆盖（失败路径注入，CR-B6-015）
  final Map<String, int> statusOverride = {}; // 路径前缀 → 状态码
  final List<Map<String, Object?>> scripted = []; // 依次优先返回（部分失败编排）
  int _kitSeq = 0;

  @override
  Future<Map<String, Object?>> send(
      String method, String path, Map<String, Object?>? body) async {
    calls.add({'method': method, 'path': path, 'body': body});
    if (throwPath != null && path == throwPath) {
      throw Exception('network down');
    }
    if (scripted.isNotEmpty) return scripted.removeAt(0);
    for (final e in statusOverride.entries) {
      if (path.startsWith(e.key)) {
        return {'status': e.value, 'body': {'error': {'message': 'INJECTED'}}};
      }
    }
    if (method == 'POST' && path == '/emergency/kit') {
      if (postStatus != null && postStatus != 200) {
        return {'status': postStatus, 'body': {'error': 'INJECTED'}};
      }
      final kitId = 'ffffffffffffffffffffffffffffff${(++_kitSeq).toString().padLeft(12, '0')}';
      return {'status': 200, 'body': {'kit_id': kitId, 'updated_at': '2026-10-03T00:00:00Z'}};
    }
    if (method == 'PUT' && path.startsWith('/emergency/kit/')) {
      final kitId = path.substring('/emergency/kit/'.length);
      return {'status': 200, 'body': {'kit_id': kitId, 'updated_at': '2026-10-03T00:00:00Z'}};
    }
    if (method == 'DELETE' && path.startsWith('/emergency/kit/')) {
      return {'status': 200, 'body': {'deleted': true}};
    }
    if (method == 'GET' && path == '/emergency/kit') {
      return {
        'status': 200,
        'body': {
          'kits': const [],
          if (claimBase.isNotEmpty) 'claim_base': claimBase,
        },
      };
    }
    return {'status': 200, 'body': {}};
  }
}

void main() {
  late AppDb db;
  late MasterKeyService mk;
  late _FakeHttp http;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory(), masterKey: MasterKeyService(
        MemoryKeyVault(),
        argon2Memory: 16 * 1024,
        argon2Iters: 1,
        argon2Par: 1));
    mk = db.masterKey;
    await mk.setup('test-pass');
    http = _FakeHttp();
    await db.setMeta('sync_base_url', 'https://sync.example-selfhost.com');
    await db.rs.put('transactions', {
      'uuid': 't1',
      'owner_id': 'me',
      'created_at': '2026-10-01T00:00:00Z',
      'updated_at': '2026-10-01T00:00:00Z',
      'deleted': false,
      'book_uuid': 'b',
      'category_uuid': 'c',
      'kind': 'expense',
      'amount': 100,
      'currency': 'CNY',
      'occurred_at': '2026-10-01T00:00:00Z',
    });
  });

  tearDown(() async {
    await db.close();
  });

  KitService svc() => KitService(db, mk, http: http);

  test('saveKit 新建（POST）：载荷结构（信封/verifier/密文 blob）+ 领取材料', () async {
    final res = await svc().saveKit(
      waitDays: 7,
      domains: const {'ledger'},
      note: '交代',
      contacts: [
        KitContactConfig(slot: 1, claimCode: 'ABCDEFGHJKMNPQRS'),
      ],
    );
    expect(res.ok, isTrue, reason: res.error);
    final post = http.calls.firstWhere((c) => c['method'] == 'POST');
    final body = post['body'] as Map<String, dynamic>;
    expect(body['wait_days'], 7);
    final contacts = body['contacts'] as List;
    final c0 = contacts[0] as Map<String, dynamic>;
    expect(c0['envelope'], isA<String>().having((e) => e.length, 'len',
        allOf(greaterThan(50), lessThan(64 * 1024))));
    // verifier = 领取码 sha256 hex（KitCipher 语义；与 server createHash 同义）
    expect(c0['code_verifier'],
        equals(KitCipher.claimVerifier('ABCDEFGHJKMNPQRS')));
    // blob 密文零明文
    final blobText = utf8.decode(base64Decode(body['blob_b64'] as String), allowMalformed: true);
    expect(blobText.contains('expense'), isFalse);
    expect(blobText.contains('交代'), isFalse);

    expect(res.materials, hasLength(1));
    final m = res.materials.first;
    // 回落形态：fake GET 未下发 claim_base → 链接走 sync 域
    expect(m.claimUrl,
        'https://sync.example-selfhost.com/emergency/claim#k=${m.kitId}&s=1');
    // 材料模板走 l10n（审查 CR-B6-007）：zh 材料含码、不暴露主人侧概念；
    // en 材料同源可换语（领取人语言随 App locale）
    final text = kitMaterialText(lookupAppLocalizations(const Locale('zh')), m);
    expect(text.contains('ABCDEFGHJKMNPQRS'), isTrue);
    expect(text.contains('槽位'), isFalse, reason: '槽位是主人侧概念');
    expect(text.contains('应急包ID'), isFalse, reason: '裸 ID 不暴露');
    final enText = kitMaterialText(lookupAppLocalizations(const Locale('en')), m);
    expect(enText.contains('Claim link'), isTrue);
    expect(enText.contains(m.claimCode), isTrue);
  });

  test('失败路径（CR-B6-015 部分）：联系人范围/槽位重复/网络异常/非 200', () async {
    final s = svc();
    // 联系人数量越界 → 错误码（UI 经 l10n 出口；上限参数随常量化）
    final r1 = await s.saveKit(
        waitDays: 7, domains: const {'ledger'}, contacts: const []);
    expect(r1.ok, isFalse);
    expect(r1.errorCode, 'kit_contacts_range');
    expect(r1.errorParams['max'], '$kKitContactsMax');
    expect(kitSaveErrorText(lookupAppLocalizations(const Locale('zh')), r1),
        contains('1-$kKitContactsMax'));

    // 槽位重复 → 客户端先验拒绝（CR-B6-002）
    final r2 = await s.saveKit(
      waitDays: 7,
      domains: const {'ledger'},
      contacts: [
        KitContactConfig(slot: 1, claimCode: 'AAAAAAAAAAAAAAAA'),
        KitContactConfig(slot: 1, claimCode: 'BBBBBBBBBBBBBBBB'),
      ],
    );
    expect(r2.ok, isFalse);
    expect(r2.errorCode, 'kit_slot_duplicate');

    // 网络异常（POST 抛出）→ 动态原文兜底
    http.throwPath = '/emergency/kit';
    final r3 = await s.saveKit(
      waitDays: 7,
      domains: const {'ledger'},
      contacts: [
        KitContactConfig(slot: 1, claimCode: 'CCCCCCCCCCCCCCCC'),
      ],
    );
    expect(r3.ok, isFalse);
    expect(r3.error, contains('网络或服务不可用'));
    http.throwPath = null;

    // 非 200 → 失败且不产出材料
    http.postStatus = 500;
    final r4 = await s.saveKit(
      waitDays: 7,
      domains: const {'ledger'},
      contacts: [
        KitContactConfig(slot: 1, claimCode: 'DDDDDDDDDDDDDDDD'),
      ],
    );
    expect(r4.ok, isFalse);
    expect(r4.error, isNotNull);
    expect(r4.materials, isEmpty);
    http.postStatus = null;
  });

  test('失败路径②（B6-015 续）：veto 4xx / deleteKit 失败 / repack 部分失败', () async {
    final s = svc();

    // veto 非 200 → false（不抛）
    http.statusOverride['/emergency/request/'] = 500;
    expect(await s.vetoRequest(7), isFalse);
    http.statusOverride.clear();

    // deleteKit 失败 → false 且本地配置保留
    final r1 = await s.saveKit(
      waitDays: 7,
      domains: const {'ledger'},
      contacts: [KitContactConfig(slot: 1, claimCode: 'EEEEEEEEEEEEEEEE')],
    );
    expect(r1.ok, isTrue, reason: r1.error);
    final kit1 = r1.materials.first.kitId;
    http.statusOverride['/emergency/kit/'] = 500;
    expect(await s.deleteKit(kit1), isFalse);
    expect(await s.localConfigOf(kit1), isNotNull, reason: '失败不动本地配置');
    http.statusOverride.clear();

    // repack 部分失败：两包，第一 PUT 500、第二 200 → 整体报失败（不静默）
    final r2 = await s.saveKit(
      waitDays: 3,
      domains: const {'items'},
      contacts: [KitContactConfig(slot: 2, claimCode: 'FFFFFFFFFFFFFFFF')],
    );
    expect(r2.ok, isTrue, reason: r2.error);
    final kit2 = r2.materials.first.kitId;
    http.scripted.addAll([
      {'status': 500, 'body': {'error': {'message': 'boom'}}},
      {'status': 200, 'body': {'kit_id': kit2, 'updated_at': '2026-10-05T00:00:00Z'}},
    ]);
    final rp = await s.repack();
    expect(rp.ok, isFalse, reason: '部分失败必须报失败（第一包失败）');
    expect(http.scripted, isEmpty, reason: '两包均执行（不中断）');
  });

  test('等待期解析（CR-B6-013）：空串=chip 值；非法输入 null 不静默沿用', () {
    expect(resolveWaitDays(7, ''), 7);
    expect(resolveWaitDays(7, '3'), 3);
    expect(resolveWaitDays(7, '0'), isNull, reason: '下界外');
    expect(resolveWaitDays(7, '366'), isNull, reason: '上界外');
    expect(resolveWaitDays(7, 'abc'), isNull, reason: '非数字');
  });

  test('claim_base 通道（入口架构）：server 下发 go 入口域 → 材料链接走 '
      'go/claim；未下发=回落 sync/emergency/claim', () async {
    final s = svc();
    http.claimBase = 'https://go.example-selfhost.com';
    final res = await s.saveKit(
      waitDays: 7,
      domains: const {'ledger'},
      contacts: [KitContactConfig(slot: 1, claimCode: 'ABCDEFGHJKMNPQRS')],
    );
    expect(res.ok, isTrue, reason: res.error);
    final m = res.materials.first;
    expect(m.claimUrl, 'https://go.example-selfhost.com/claim#k=${m.kitId}&s=1',
        reason: '下发 claim_base → 唯一入口域短路径');

    // 未下发（flag 空）→ 回落 sync 域长路径
    http.claimBase = '';
    final ms = await s.claimMaterials();
    expect(ms.first.claimUrl,
        'https://sync.example-selfhost.com/emergency/claim#k=${m.kitId}&s=1');
  });

  test('本地配置缺失/损坏：保存既有包一律 fail-fast，不生成新 K_kit（CR-A1b-006）', () async {
    final s = svc();
    final r = await s.saveKit(
      waitDays: 7,
      domains: const {'ledger'},
      contacts: [
        KitContactConfig(slot: 1, claimCode: 'ABCDEFGHJKMNPQRS'),
      ],
    );
    expect(r.ok, isTrue, reason: r.error);
    final kitId = r.materials.first.kitId;

    // ① 配置可读但不含该 kitId → 拒绝，不得新建密钥
    http.calls.clear();
    final missing = await s.saveKit(
      kitId: 'ffffffffffffffffffffffffffffffff',
      waitDays: 7,
      domains: const {'ledger'},
      contacts: [
        KitContactConfig(slot: 1, claimCode: 'ABCDEFGHJKMNPQRS'),
      ],
    );
    expect(missing.ok, isFalse);
    expect(missing.error, contains('缺少该包'));
    expect(http.calls, isEmpty, reason: '缺配置不得发起 PUT 覆盖服务器包');

    // ② 配置损坏（读失败）→ 拒绝，不得静默换新 K_kit 覆盖已发包
    await db.setMeta('kit_configs_wrapped', 'tampered-not-an-envelope');
    http.calls.clear();
    final broken = await s.saveKit(
      kitId: kitId,
      waitDays: 7,
      domains: const {'ledger'},
      contacts: [
        KitContactConfig(slot: 1, claimCode: 'ABCDEFGHJKMNPQRS'),
      ],
    );
    expect(broken.ok, isFalse);
    expect(broken.error, contains('本地'));
    expect(http.calls, isEmpty, reason: '读失败不得发起 PUT 覆盖服务器包');
  });

  test('repack（PUT /:id）：同 K_kit 同领取码（verifier 不变），blob 重密封', () async {
    final s = svc();
    await s.saveKit(
      waitDays: 7,
      domains: const {'ledger'},
      contacts: [KitContactConfig(slot: 1, claimCode: 'ABCDEFGHJKMNPQRS')],
    );
    final res = await s.repack();
    expect(res.ok, isTrue, reason: res.error);
    final puts = http.calls.where((c) => c['method'] == 'PUT').toList();
    expect(puts, hasLength(1), reason: '重装=PUT /:id（不再是新建 POST）');
    final v1 = ((http.calls.firstWhere((c) => c['method'] == 'POST')['body']
        as Map)['contacts'] as List)[0];
    final v2 = ((puts[0]['body'] as Map)['contacts'] as List)[0];
    expect((v2 as Map)['code_verifier'], equals((v1 as Map)['code_verifier']),
        reason: '同码 verifier 稳定');
    expect(v2['envelope'], isNot(equals(v1['envelope'])), reason: '信封 IV 每次不同');
  });

  test('多包（B5）：两包各自 kit_id/kkit；重装全部=各一次 PUT；删一包余一', () async {
    final s = svc();
    final r1 = await s.saveKit(
      waitDays: 7,
      domains: const {'ledger'},
      contacts: [KitContactConfig(slot: 1, claimCode: 'AAAAAAAAAAAAAAAA')],
    );
    final r2 = await s.saveKit(
      waitDays: 30,
      domains: const {'items'},
      contacts: [KitContactConfig(slot: 1, claimCode: 'BBBBBBBBBBBBBBBB')],
    );
    expect(r1.ok && r2.ok, isTrue);
    expect(r1.materials.first.kitId, isNot(equals(r2.materials.first.kitId)));
    expect((await s.localConfigs()).length, 2);

    http.calls.clear();
    await s.repack(); // 重装全部
    expect(http.calls.where((c) => c['method'] == 'PUT'), hasLength(2),
        reason: '每包各一次 PUT');

    expect(await s.deleteKit(r1.materials.first.kitId), isTrue);
    expect((await s.localConfigs()).length, 1);
    expect((await s.claimMaterials()).length, 1);
  });

  test('编辑（PUT）：指定 kitId 保存走更新路径，本地配置就地 upsert', () async {
    final s = svc();
    final r = await s.saveKit(
      waitDays: 7,
      domains: const {'ledger'},
      contacts: [KitContactConfig(slot: 1, claimCode: 'AAAAAAAAAAAAAAAA')],
    );
    final kitId = r.materials.first.kitId;
    final upd = await s.saveKit(
      kitId: kitId,
      waitDays: 14,
      domains: const {'health'},
      contacts: [KitContactConfig(slot: 1, claimCode: 'CCCCCCCCCCCCCCCC')],
    );
    expect(upd.ok, isTrue, reason: upd.error);
    expect(upd.materials.first.kitId, kitId);
    expect((await s.localConfigs()).length, 1, reason: '同 kit_id upsert 不增条目');
    final cfg = await s.localConfigOf(kitId);
    expect(cfg!['wait_days'], 14);
  });

  test('领取材料：密钥未 setup 的库=空（锁定态兜底）', () async {
    final locked = AppDb.test(NativeDatabase.memory());
    final s = KitService(locked, locked.masterKey, http: http);
    expect(await s.claimMaterials(), isEmpty);
    final res = await s.repack();
    expect(res.ok, isFalse);
    await locked.close();
  });

  test('token 通道锚（B2 实锚回归）：token 在安全存储、meta 为空——必经 '
      'TokenStore 读出并随请求上行，漏接=空 token 401', () async {
    final vault = MemoryKeyVault();
    await vault.save(TokenStore.vaultKey, 'real-sync-token-xyz');
    final store = TokenStore(vault);
    expect(await db.getMeta('sync_token'), isNull,
        reason: '前置：meta 无 token（迁移后形态）');
    final s = KitService(db, mk, http: http, tokenStore: store);
    final res = await s.saveKit(
      waitDays: 7,
      domains: const {'ledger'},
      contacts: [KitContactConfig(slot: 1, claimCode: 'ABCDEFGHJKMNPQRS')],
    );
    expect(res.ok, isTrue, reason: res.error);
    expect(await s.resolveToken(), 'real-sync-token-xyz',
        reason: 'TokenStore 优先——生产形态 token 只在安全存储');
    final bare = KitService(db, mk, http: http);
    expect(await bare.resolveToken(), '',
        reason: '漏接形态复现（B2 旧 bug 的根因面）');
  });

  test('maybeRepack：未配置=零网络；无变更且新鲜=零 PUT；数据变更触发重装', () async {
    final s = svc();
    await s.maybeRepack();
    expect(http.calls, isEmpty);

    await s.saveKit(
      waitDays: 7,
      domains: const {'ledger'},
      contacts: [KitContactConfig(slot: 1, claimCode: 'ABCDEFGHJKMNPQRS')],
    );
    http.calls.clear();
    await s.maybeRepack();
    expect(http.calls.where((c) => c['method'] == 'PUT'), isEmpty);

    // 相对时间防跨天时间弹（2026-10-04 实锚：写死"未来"字面量隔天即失效——
    // 变更判定=行 updated_at 晚于包 packed_at，跨天后再跑就不晚于了）
    final newer = DateTime.now().toUtc().add(const Duration(minutes: 5)).toIso8601String();
    await db.rs.put('transactions', {
      'uuid': 't2',
      'owner_id': 'me',
      'created_at': '2026-10-03T12:00:00.000Z',
      'updated_at': newer,
      'deleted': false,
      'book_uuid': 'b',
      'category_uuid': 'c',
      'kind': 'expense',
      'amount': 200,
      'currency': 'CNY',
      'occurred_at': '2026-10-03T00:00:00Z',
    });
    await s.maybeRepack();
    expect(http.calls.where((c) => c['method'] == 'PUT'), hasLength(1),
        reason: '数据变更应触发重装');
  });

  test('软删也触发重打包（B4 反馈④实锚：物品删除后包必须更新）', () async {
    final s = svc();
    await s.saveKit(
      waitDays: 7,
      domains: const {'items'},
      contacts: [KitContactConfig(slot: 1, claimCode: 'ABCDEFGHJKMNPQRS')],
    );
    await db.rs.put('items', {
      'uuid': 'i1',
      'owner_id': 'me',
      'created_at': '2026-10-03T00:00:00.000Z',
      'updated_at': '2026-10-03T12:00:00.000Z',
      'deleted': false,
      'name': '手机',
    });
    http.calls.clear();
    final newer = DateTime.now().toUtc().add(const Duration(minutes: 5)).toIso8601String();
    await db.rs.put('items', {
      'uuid': 'i1',
      'owner_id': 'me',
      'created_at': '2026-10-03T00:00:00.000Z',
      'updated_at': newer,
      'deleted': true,
      'name': '手机',
    });
    await s.maybeRepack();
    expect(http.calls.where((c) => c['method'] == 'PUT'), hasLength(1),
        reason: '软删行的 updated_at 变化必须触发重打包');
  });

  test('legacy 单包 meta 迁移：E2c 形态首读转列表，旧键清除', () async {
    final cipher = await mk.requireCipher();
    final kitId = 'legacy00000000000000000000000000000000000000000000';
    await db.setMeta('kit_config_wrapped', await cipher.seal({
      'kit_id': kitId,
      'wait_days': 7,
      'domains': ['ledger'],
      'vault_uuids': <String>[],
      'note': null,
      'contacts': [
        {'slot': 1, 'code': 'AAAAAAAAAAAAAAAA'}
      ],
    }));
    await db.setMeta('kit_kkit_wrapped',
        await cipher.seal({'kkit': 'ab'.repeat(32)}));

    final cfgs = await svc().localConfigs();
    expect(cfgs.length, 1);
    expect(cfgs.first['kit_id'], kitId);
    expect(cfgs.first['kkit'], 'ab'.repeat(32), reason: '旧 K_kit 迁入条目');
    expect(await db.getMeta('kit_config_wrapped'), isNull);
    expect(await db.getMeta('kit_kkit_wrapped'), isNull);
  });

  test('CR-B6-002 槽位先验：重复槽位拒绝且不发请求', () async {
    http.calls.clear();
    final res = await svc().saveKit(
      waitDays: 7,
      domains: const {'ledger'},
      contacts: [
        KitContactConfig(slot: 1, claimCode: 'AAAAAAAAAAAAAAAA'),
        KitContactConfig(slot: 1, claimCode: 'BBBBBBBBBBBBBBBB'),
      ],
    );
    expect(res.ok, isFalse);
    expect(http.calls, isEmpty, reason: '客户端先验拒绝，不发 POST');
  });

  test('CR-B6-003 veto 网络异常：归一 false 不抛出', () async {
    final s = svc();
    http.throwPath = '/emergency/request/7/veto';
    expect(await s.vetoRequest(7), isFalse);
  });
}

extension _Repeat on String {
  String repeat(int n) => List.filled(n, this).join();
}
