import 'dart:convert';

import 'package:abscondix/core/crypto/key_vault.dart';
import 'package:abscondix/core/errors.dart';
import 'package:abscondix/core/privacy/hibp.dart';
import 'package:abscondix/core/privacy/score_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// S5.1 AC：k-anonymity——网络请求只含 SHA1 前 5 位（抓包等价测试化）。
/// H3 AC：BYOK 邮箱级端直发（haveibeenpwned.com 直连、key 头、零Abscondix痕迹）+
/// key 存 secure storage + 无 key 评分缺维降权。
void main() {
  test('HibpException 契约：code + 缺省 params 继承超类 const {}（审查 B5-013）', () {
    final e = HibpException('hibp_query_failed');
    expect(e.code, 'hibp_query_failed');
    expect(e.params, isEmpty, reason: 'super 形参默认继承超类，不得为 null');
    expect(e, isA<AppException>(), reason: '走 errorMessageOf 首分支');
  });

  test('sha1OfEmail：小写归一 + 十六进制大写', () {
    final h = sha1OfEmail('User@Example.com');
    expect(h, h.toUpperCase());
    expect(h.length, 40);
    expect(h, sha1OfEmail('user@example.com'));
  });

  test('查询请求 URL 只暴露前 5 位；命中后缀返回次数', () async {
    final full = sha1OfEmail('victim@example.com');
    String? requestedUrl;
    Map<String, String>? reqHeaders;
    final client = MockClient((req) async {
      requestedUrl = req.url.toString();
      reqHeaders = req.headers;
      // 后 35 位与次数
      return http.Response('${full.substring(5)}:7\nAAAA:1', 200);
    });
    final hibp = HibpRangeClient(client: client, baseUrl: () => 'https://unit.test');
    final r = await hibp.queryAccount('victim@example.com');

    expect(requestedUrl, 'https://unit.test/range/${full.substring(0, 5)}');
    expect(requestedUrl!.contains(full.substring(5)), isFalse,
        reason: '完整 SHA1 后缀不得出现在请求中（k-anonymity 泄漏）');
    expect(reqHeaders!['add-padding'], 'true',
        reason: 'CR-B5-016：范围查询需带 Add-Padding 抗响应长度分析');
    expect(r.email, 'victim@example.com');
    expect(r.breachCount, 7);
  });

  test('未命中后缀 → 0 次', () async {
    final client = MockClient((req) async => http.Response('ZZZZZ:3', 200));
    final hibp = HibpRangeClient(client: client, baseUrl: () => 'https://unit.test');
    final r = await hibp.queryAccount('clean@example.com');
    expect(r.breachCount, 0);
  });

  test('非 200 → 明确异常（错误码化；审查 B5-013）', () async {
    final client = MockClient((req) async => http.Response('rate limited', 429));
    final hibp = HibpRangeClient(client: client, baseUrl: () => 'https://unit.test');
    await expectLater(
        hibp.queryAccount('a@b.c'),
        throwsA(isA<HibpException>()
            .having((e) => e.code, 'code', 'hibp_query_failed')
            .having((e) => e.params['status'], 'status', '429')));
  });

  test('邮箱清单：增删持久化（meta JSON）与格式校验', () async {
    String? store;
    final list = EmailWatchlist(() async => store, (v) async => store = v);
    expect(await list.load(), isEmpty);

    final afterAdd = await list.add('me@example.com');
    expect(afterAdd, ['me@example.com']);
    expect(jsonDecode(store!), ['me@example.com']);

    await expectLater(
        list.add('bad-email'),
        throwsA(isA<HibpException>()
            .having((e) => e.code, 'code', 'hibp_email_invalid')));

    final afterRemove = await list.remove('me@example.com');
    expect(afterRemove, isEmpty);
    expect(store, isNull, reason: '空清单清空存储');
  });

  group('H3 BYOK 邮箱级', () {
    test('AC① 端直发：默认直连 haveibeenpwned.com + key 头 + 零Abscondix痕迹', () async {
      String? requestedUrl;
      Map<String, String>? headers;
      final client = MockClient((req) async {
        requestedUrl = req.url.toString();
        headers = req.headers;
        return http.Response(
            '[{"Name":"Collection1"},{"Name":"LinkedIn"}]', 200);
      });
      final hibp = HibpAccountClient('unit-test-key', client: client);
      final r = await hibp.queryAccount('victim@example.com');

      expect(requestedUrl,
          'https://haveibeenpwned.com/api/v3/breachedaccount/victim%40example.com?truncateResponse=true',
          reason: '必须直连 HIBP（端直发，不经过Abscondix server）');
      expect(headers!['hibp-api-key'], 'unit-test-key');
      expect(headers!.containsKey('x-sync-token'), isFalse,
          reason: '零Abscondix server 痕迹：不得携带同步 token');
      expect(r.breachCount, 2);
    });

    test('AC① 语义：404=未泄露 0 次；401/429 明确异常', () async {
      final ok404 = MockClient((req) async => http.Response('', 404));
      final r = await HibpAccountClient('k', client: ok404)
          .queryAccount('clean@example.com');
      expect(r.breachCount, 0);

      final bad401 = MockClient((req) async => http.Response('', 401));
      await expectLater(
          HibpAccountClient('k', client: bad401).queryAccount('a@b.c'),
          throwsA(isA<HibpException>()
              .having((e) => e.code, '401 code', 'hibp_key_invalid')));
      expect(kErrorMessagesZh.containsKey('hibp_key_invalid'), isTrue);

      final limited = MockClient((req) async => http.Response('', 429));
      await expectLater(
          HibpAccountClient('k', client: limited).queryAccount('a@b.c'),
          throwsA(isA<HibpException>()
              .having((e) => e.code, '429 code', 'hibp_rate_limited')));
    });

    test('AC② key 存 secure storage（vault 非明文 config）', () async {
      final vault = MemoryKeyVault();
      final store = HibpKeyStore(vault);
      expect(await store.read(), isNull);
      await store.save('my-secret-key');
      expect(await store.read(), 'my-secret-key');
      expect(await vault.read('hibp_api_key'), 'my-secret-key');
      await store.clear();
      expect(await store.read(), isNull);
    });

    test('AC③ 无 key 缺维降权：泄露维不计入、权重归一化重算', () async {
      // 规则包与 score_engine_test 同源（assets/config/score_rules.json 手工等价）
      final rules = ScoreRules.fromJson({
        'rulesVersion': 1,
        'weights': {'breach': 30, 'authorization': 30, 'device': 20, 'behavior': 20},
        'breach': {'perBreach': 15, 'perHighRisk': 10},
        'authorization': {'perActive': 10, 'perZombie': 8},
        'device': {'selfCheckLevels': [25, 18, 10, 0]},
        'behavior': {
          'items': [
            {'id': 'email2fa', 'deduct': 25},
          ],
          'bonusBackupCopy': 5,
        },
        'grades': [
          {'min': 80, 'grade': 'excellent'},
          {'min': 65, 'grade': 'good'},
          {'min': 50, 'grade': 'pass'},
        ],
        'gradeRiskBelow': 50,
      });
      // 无 key：泄露维缺省（null），其余三维输入
      final r = computeScore(rules, const ScoreInput(
        activeAuthCount: 0,
        deviceSelfLevel: 3,
        behaviorPassed: {'email2fa': true},
      ));
      expect(r.missingDimensions, contains('breach'));
      // 归一化：30+20+20=70 权重下满分 100（无扣分）
      expect(r.total, 100);
      // 对照：有 key 且查得 0 泄露 → 四维满分同样 100，但缺维标注消失
      final r2 = computeScore(rules, const ScoreInput(
        breachCount: 0,
        activeAuthCount: 0,
        deviceSelfLevel: 3,
        behaviorPassed: {'email2fa': true},
      ));
      expect(r2.missingDimensions, isNot(contains('breach')));
    });
  });
}
