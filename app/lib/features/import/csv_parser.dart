/// 导入侧 CSV 件：解析状态机已下沉 `core/csv.dart`（M1-6 单一来源，
/// 导出侧 xlsx 复用同一实现）；本文件保留**导入域的解码**（GBK/UTF-8 智能回退）。
/// 兼容出口：转出 parseCsv/parseCsvLine（既有 import 方零改动）。
library;

import 'dart:convert';

import 'package:fast_gbk/fast_gbk.dart' show gbk;

export '../../core/csv.dart' show parseCsv, parseCsvLine;

/// 智能解码：优先 UTF-8（含 BOM 剥离），失败或得到大量替换符则回退 GBK。
/// 支付宝导出为 GBK，微信新版为 UTF-8——两者都不可假设。
String decodeCsvBytes(List<int> bytes) {
  // BOM
  var start = 0;
  if (bytes.length >= 3 && bytes[0] == 0xEF && bytes[1] == 0xBB && bytes[2] == 0xBF) {
    start = 3;
  }
  final body = bytes.sublist(start);
  try {
    return utf8.decode(body, allowMalformed: false);
  } catch (_) {
    return gbk.decode(body);
  }
}
