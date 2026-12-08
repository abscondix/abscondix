/// 设备会话化 adopt（2026-10-27 拍板：统一设备管理）：
/// 主 token → 本设备独立会话 token 的换取流程测试（零真网络）。
library;

import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:abscondix/core/crypto/key_vault.dart';
import 'package:abscondix/core/crypto/token_store.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/ledger/providers.dart' show dbProvider;
import 'package:abscondix/features/sync/account_flows.dart'
    show adoptDeviceSession, fetchSessions, SessionRevokedException,
        tokenFingerprint;
import 'package:abscondix/features/sync/meta_keys.dart'
    show kMetaBaseUrl, kMetaDeviceSessionized;
import 'package:abscondix/features/sync/sync_providers.dart' show tokenStoreProvider;

http.Response jsonRes(Object body, int code) => http.Response(
      jsonEncode(body),
      code,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

void main() {
  late AppDb db;
  late TokenStore store;
  late ProviderContainer container;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
    await db.setMeta(kMetaBaseUrl, 'https://unit.test');
    store = TokenStore(MemoryKeyVault());
    await store.save('main-token');
    container = ProviderContainer(overrides: [
      dbProvider.overrideWithValue(db),
      tokenStoreProvider.overrideWithValue(store),
    ]);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  test('主 token → 换取会话 token 并替换存储+打标记', () async {
    String? sentLabel;
    String? sentAuth;
    final mock = MockClient((req) async {
      expect(req.method, 'POST');
      expect(req.url.path, '/account/devices/adopt');
      sentAuth = req.headers['x-sync-token'];
      sentLabel = (jsonDecode(req.body) as Map)['label'] as String?;
      return jsonRes({'token': 'session-token-abc', 'label': sentLabel}, 200);
    });
    await adoptDeviceSession(container, client: mock);
    expect(sentAuth, 'main-token', reason: '用当前 token 鉴权换取');
    expect(sentLabel, isNotNull);
    expect(await store.read(), 'session-token-abc', reason: '本地 token 已替换');
    expect(await db.getMeta(kMetaDeviceSessionized),
        tokenFingerprint('session-token-abc'),
        reason: '标记=当前 token 指纹（与 token 绑定）');
  });

  test('已是会话 token（server 回 token=null）→ 不覆盖，标记仍置位', () async {
    final mock = MockClient((req) async =>
        jsonRes({'token': null, 'already': true}, 200));
    await adoptDeviceSession(container, client: mock);
    expect(await store.read(), 'main-token', reason: '不覆盖现有 token');
    expect(await db.getMeta(kMetaDeviceSessionized),
        tokenFingerprint('main-token'), reason: '标记=当前 token 指纹');
  });

  test('旧 server（404）/网络失败 → 静默，token 不动、不打标记', () async {
    final mock = MockClient((req) async => jsonRes({'error': {}}, 404));
    await adoptDeviceSession(container, client: mock);
    expect(await store.read(), 'main-token');
    expect(await db.getMeta(kMetaDeviceSessionized), isNull);
  });

  test('备份恢复带入旧标记（\'1\'）→ 指纹不匹配视为未设备化（2026-10-28 实锚）', () async {
    // 恢复数据把旧标记 '1' 带回来了——但 token 是新的（扫码登录后）
    await db.setMeta(kMetaDeviceSessionized, '1');
    expect(await db.getMeta(kMetaDeviceSessionized) == tokenFingerprint('main-token'),
        isFalse, reason: '旧标记不得被误判为当前 token 已设备化');
    var called = 0;
    final mock = MockClient((req) async {
      called++;
      return jsonRes({'token': 'fresh-session', 'label': 'Android'}, 200);
    });
    await adoptDeviceSession(container, client: mock);
    expect(called, 1, reason: '旧标记下必须重试 adopt');
    expect(await db.getMeta(kMetaDeviceSessionized),
        tokenFingerprint('fresh-session'));
  });

  test('fetchSessions：403 SESSION_REVOKED → 专用异常（调用方据此擦除）', () async {
    final mock = MockClient((req) async => jsonRes({
          'error': {'code': 'SESSION_REVOKED', 'message': '该设备已被吊销'}
        }, 403));
    await expectLater(
        fetchSessions('https://unit.test', 'sess-token', client: mock),
        throwsA(isA<SessionRevokedException>()));
    // 普通 401 不走专用异常（不得触发擦除）
    final plain = MockClient((req) async => jsonRes({'error': {}}, 401));
    await expectLater(
        fetchSessions('https://unit.test', 'bad-token', client: plain),
        throwsA(isA<Exception>().having(
            (e) => e is SessionRevokedException, 'isSessionRevoked', false)));
  });
}
