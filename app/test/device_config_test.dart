/// 设备配置二维码（DeviceConfigPayload）：roundtrip + scheme 白名单
/// （审查 CR-A2-012 回归锚）。
library;

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:abscondix/features/sync/device_config.dart';

void main() {
  test('encode/decode roundtrip（https/http 放行）', () {
    for (final base in [
      'https://sync.example-selfhost.com',
      'http://192.0.2.10:8787',
    ]) {
      final raw = DeviceConfigPayload(base: base, token: 'tok-1').encode();
      final back = DeviceConfigPayload.decode(raw);
      expect(back?.base, base, reason: '$base 应可回读');
      expect(back?.token, 'tok-1');
    }
  });

  test('decode 拒绝非 http(s) scheme 与畸形内容（CR-A2-012）', () {
    for (final base in [
      'javascript:alert(1)',
      'file:///etc/passwd',
      'ftp://example.com',
      'not-a-url',
    ]) {
      final raw = DeviceConfigPayload(base: base, token: 't').encode();
      expect(DeviceConfigPayload.decode(raw), isNull, reason: '应拒绝 $base');
    }
    expect(DeviceConfigPayload.decode('abscondix-config:v1:not-base64!!'), isNull);
    expect(DeviceConfigPayload.decode('other-prefix:v1:e30='), isNull);
  });

  test('扫描器前缀族判定：v1/v2 都接受（硬编码 v1 会静默吞 v2 实锚）', () {
    expect(isAbscondixConfig('abscondix-config:v1:abc'), isTrue);
    expect(isAbscondixConfig('abscondix-config:v2:abc'), isTrue);
    expect(isAbscondixConfig('https://evil.example'), isFalse);
    expect(isAbscondixConfig(''), isFalse);
  });

  test('v2 配对码载荷：编解码/仅 http(s)/缺字段拒绝（2026-10-28 token 不进码）', () {
    final payload = DevicePairPayload(base: 'https://unit.test', code: '12345678');
    final raw = payload.encode();
    expect(raw.startsWith('abscondix-config:v2:'), isTrue);
    final back = DevicePairPayload.decode(raw);
    expect(back?.base, 'https://unit.test');
    expect(back?.code, '12345678');
    expect(raw.contains('token'), isFalse, reason: 'token 永不进二维码');
    expect(DevicePairPayload.decode('abscondix-config:v1:xx'), isNull);
    expect(
        DevicePairPayload.decode(
            'abscondix-config:v2:${base64Url.encode(utf8.encode('{"base":"ftp://x","code":"12345678"}'))}'),
        isNull,
        reason: '非 http(s) 拒绝');
    expect(
        DevicePairPayload.decode(
            'abscondix-config:v2:${base64Url.encode(utf8.encode('{"base":"https://x"}'))}'),
        isNull,
        reason: '缺 code 拒绝');
  });
}
