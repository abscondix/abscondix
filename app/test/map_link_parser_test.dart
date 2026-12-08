/// 地图分享链接解析（2026-10-15）：高德/百度/Google/Apple URL→坐标+名称；
/// 裸坐标直接解析。纯函数直测。
library;

import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/map_link_parser.dart';

void main() {
  test('裸坐标「39.9042, 116.4074」', () {
    final r = parseMapLink('39.9042, 116.4074');
    expect(r, isNotNull);
    expect(r!.latE6, 39904200);
    expect(r.lngE6, 116407400);
  });

  test('高德 marker 链接（position=经度,纬度）', () {
    final r = parseMapLink(
        'https://uri.amap.com/marker?position=116.4074,39.9042&name=%E5%A4%A9%E5%AE%89%E9%97%A8');
    expect(r, isNotNull);
    expect(r!.latE6, 39904200, reason: '高德 position 经度在前');
    expect(r.lngE6, 116407400);
    expect(r.name, '天安门');
  });

  test('百度 marker 链接（location=纬度,经度）', () {
    final r = parseMapLink(
        'https://api.map.baidu.com/marker?location=39.9042,116.4074&title=%E5%8C%97%E4%BA%AC');
    expect(r, isNotNull);
    expect(r!.latE6, 39904200);
    expect(r.lngE6, 116407400);
    expect(r.name, '北京');
  });

  test('Apple Maps ll=', () {
    final r = parseMapLink('https://maps.apple.com/?ll=39.9042,116.4074&q=Coffee');
    expect(r, isNotNull);
    expect(r!.latE6, 39904200);
    expect(r.name, 'Coffee');
  });

  test('非地图链接/纯文本 → null', () {
    expect(parseMapLink('hello world'), isNull);
    expect(parseMapLink('https://example.com/foo?bar=1'), isNull);
    expect(parseMapLink(''), isNull);
  });
}
