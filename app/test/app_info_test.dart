/// GET /app/info 客户端（2026-09-19）：字段解析 / 空 base 无官方回落 / 失败静默。
/// 2026-09-24 品牌批：移除官方域名回落（公开仓不绑定任何域名）——空 base 直接 null。
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:abscondix/core/app_info.dart';
import 'package:abscondix/core/config.dart' show kOfficialServerUrl;

void main() {
  test('空 base → 无官方回落直接 null（不绑定域名）；字段解析', () async {
    var called = false;
    final mock = MockClient((req) async {
      called = true;
      return http.Response('{}', 200,
          headers: {'content-type': 'application/json'});
    });
    final info = await fetchAppInfo('', client: mock);
    expect(info, isNull, reason: '未配置服务器：不回落任何官方地址');
    expect(called, false, reason: '零网络请求');
  });

  test('已配置 base 去掉尾斜杠；缺字段 → null', () async {
    Uri? seen;
    final mock = MockClient((req) async {
      seen = req.url;
      return http.Response('{"app_version":"1.9.6"}', 200,
          headers: {'content-type': 'application/json'});
    });
    final info = await fetchAppInfo('https://sync.example.com/', client: mock);
    expect(seen.toString(), 'https://sync.example.com/app/info');
    expect(info!.appVersion, '1.9.6');
    expect(info.apkUrl, isNull);
  });

  test('非 200 / 异常 → null（离线静默）', () async {
    final notFound = MockClient((req) async => http.Response('nope', 404));
    expect(await fetchAppInfo('http://srv', client: notFound), isNull);

    final boom = MockClient((req) async => throw Exception('offline'));
    expect(await fetchAppInfo('http://srv', client: boom), isNull);
  });

  test('webDefaultServerUrl：非 web 平台返回官方域（2026-12-08 定稿默认）',
      () {
    // web 分支（kIsWeb=true）由部署后人工验收：go/app 打开登录弹层应
    // 预填当前域（同管理台 adminLoginDefaultBase 契约，2026-10-07 批）；
    // 原生分支=正式域名定稿后注入官方默认（kOfficialServerUrl——原
    // 「防误注入」的域名未定前提已退役；字段仍可编辑）。
    expect(webDefaultServerUrl(), kOfficialServerUrl);
  });
}
