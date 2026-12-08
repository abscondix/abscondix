// 汇率（spec-currency 切片3）：当日汇率查询 + 当日缓存（meta KV） + 回退链。
// 原则：离线优先——网络失败/无结果静默回退，绝不影响记账流程；
// 用户始终可手动调整（UI 层传入 rateX10000 覆盖一切默认值）。
library;

import 'dart:convert';

import 'package:http/http.dart' as http;

import 'config.dart';

/// 汇率快照（万分精度：1 单位 from = rateX10000/10000 单位 to）
class FxRate {
  final String from;
  final String to;
  final int rateX10000;
  final bool fromCache;

  const FxRate(this.from, this.to, this.rateX10000, {this.fromCache = false});
}

/// 获取当日汇率（含当日缓存）。返回 null = 无当日汇率（调用方按
/// 最近历史快照→1:1 链回退，或由用户手动填写）。
/// 数据源 open.er-api.com（免费无 key）；超时见 config；任何失败返回 null。
Future<FxRate?> fetchDailyRate(
  String from,
  String to, {
  required Future<String?> Function(String key) readCache,
  required Future<void> Function(String key, String value) writeCache,
}) async {
  if (from == to) return FxRate(from, to, fxRateScale());
  final today = DateTime.now().toIso8601String().substring(0, 10);
  final cacheKey = 'fx_rate_${from}_$to';
  final cached = await readCache(cacheKey);
  if (cached != null) {
    final parts = cached.split('|');
    // 审查 CR-A3-012：缓存三态校验 date|rate|ok 全对才采信（原漏 parts[2]）
    if (parts.length == 3 && parts[0] == today && parts[2] == 'ok') {
      final v = int.tryParse(parts[1]);
      if (v != null && v > 0) return FxRate(from, to, v, fromCache: true);
    }
  }
  try {
    final resp = await http
        .get(Uri.parse('https://open.er-api.com/v6/latest/$from'))
        .timeout(Duration(seconds: fxTimeoutSec()));
    if (resp.statusCode != 200) return null;
    final body = jsonDecode(resp.body) as Map<String, dynamic>;
    final rates = body['rates'] as Map<String, dynamic>?;
    final v = rates?[to] as num?;
    if (v == null || v <= 0) return null;
    final rate = (v.toDouble() * fxRateScale()).round();
    await writeCache(cacheKey, '$today|$rate|ok');
    return FxRate(from, to, rate);
  } catch (_) {
    return null; // 离线/超时/解析失败：静默回退
  }
}
