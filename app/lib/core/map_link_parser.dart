/// 地图分享链接解析（2026-10-15 用户需求：在高德选地点→复制链接→
/// 粘贴到 Abscondix 地点收藏，自动提取坐标+名称——替代手输经纬度）。
///
/// 支持的链接格式（各 app 分享/复制产生的 URL）：
/// - 高德：uri.amap.com/marker?position=lng,lat&name=xxx
///         uri.amap.com/poi/?id=xxx（POI 页——坐标需访问，跳过）
/// - 百度：api.map.baidu.com/marker?location=lat,lng&title=xxx
/// - Google：maps.google.com/?q=lat,lng 或 /place/xxx/@lat,lng
/// - Apple：maps.apple.com/?ll=lat,lng&q=xxx
/// - 裸坐标：39.9042, 116.4074
///
/// 纯函数零依赖（VM 可测）。
library;

class ParsedMapLink {
  final double lat;
  final double lng;
  final String? name;

  const ParsedMapLink({required this.lat, required this.lng, this.name});

  int? get latE6 => (lat * 1e6).round();
  int? get lngE6 => (lng * 1e6).round();
}

final _coordRe = RegExp(r'(-?\d{1,3}\.\d{4,})[,，\s]+(-?\d{1,3}\.\d{4,})');
final _nameRe = RegExp(r'[?&](?:name|title|q)=(?:([^&]+))');

/// 解析地图分享链接/裸坐标文本；无法解析返回 null
ParsedMapLink? parseMapLink(String input) {
  final s = input.trim();

  // ① 裸坐标「39.9042, 116.4074」
  final bare = _coordRe.firstMatch(s);
  if (bare != null && s.replaceAll(RegExp(r'[-\d.,，\s]'), '').isEmpty) {
    return ParsedMapLink(
        lat: double.parse(bare.group(1)!), lng: double.parse(bare.group(2)!));
  }

  // ② URL 中的坐标对（高德 position=lng,lat / 百度 location=lat,lng /
  //    Google @lat,lng / Apple ll=lat,lng——统一取数值对，后判经纬序）
  Uri? uri;
  try {
    uri = Uri.parse(s);
  } catch (_) {
    return null;
  }
  if (!uri.hasScheme && !s.contains('amap.com') && !s.contains('baidu.com')
      && !s.contains('google.') && !s.contains('maps.apple')) {
    return null;
  }

  // 名称
  String? name;
  final nm = _nameRe.firstMatch(s);
  if (nm != null && nm.group(1) != null) {
    name = Uri.decodeComponent(nm.group(1)!);
  }

  // 高德 marker: position=lng,lat（注意经度在前）
  final pos = uri.queryParameters['position'];
  if (pos != null) {
    final m = RegExp(r'^(|-?\d{1,3}\.\d+),(-?\d{1,3}\.\d+)$').firstMatch(pos);
    if (m != null) {
      // 高德 position=经度,纬度
      return ParsedMapLink(
          lat: double.parse(m.group(2)!), lng: double.parse(m.group(1)!),
          name: name ?? uri.queryParameters['name']);
    }
  }

  // 百度 marker: location=lat,lng
  final loc = uri.queryParameters['location'];
  if (loc != null) {
    final m = _coordRe.firstMatch(loc);
    if (m != null) {
      return ParsedMapLink(
          lat: double.parse(m.group(1)!), lng: double.parse(m.group(2)!),
          name: name ?? uri.queryParameters['title']);
    }
  }

  // Apple: ll=lat,lng
  final ll = uri.queryParameters['ll'];
  if (ll != null) {
    final m = _coordRe.firstMatch(ll);
    if (m != null) {
      return ParsedMapLink(
          lat: double.parse(m.group(1)!), lng: double.parse(m.group(2)!),
          name: name ?? uri.queryParameters['q']);
    }
  }

  // Google: @lat,lng 或 q=lat,lng
  final at = _coordRe.firstMatch(uri.toString());
  if (at != null) {
    // 中国大陆经纬度：lat 3~54, lng 73~135——大数在 73~135 的那个是经度
    final a = double.parse(at.group(1)!);
    final b = double.parse(at.group(2)!);
    if (a >= 73 && a <= 136 && b >= 3 && b <= 54) {
      return ParsedMapLink(lat: b, lng: a, name: name);
    }
    if (b >= 73 && b <= 136 && a >= 3 && a <= 54) {
      return ParsedMapLink(lat: a, lng: b, name: name);
    }
  }
  return null;
}
