/// L1 表名 token 化（2026-10-15 拍板·方案见 server-metadata-privacy.md §二）：
/// sync_rows.table 的值从语义域名（health_exams 等）改为**每密钥派生的
/// 无语义 token**——服务器/管理员看不出用户在用什么功能域。
///
/// - token = HKDF(密钥, info='abscondix.table.v1:'+真名) 前 8 字节 hex 小写
/// - 个人行密钥=DEK；组行密钥=GDEK（组内各成员派生一致——同组同 token）
/// - **确定性**：同密钥恒定——多端零协商零存储
/// - miss 直通：锁定态（密钥不可用）不映射按原样传输；pull 收到旧真名行
///   （迁移漏网/旧版端写入）反查 miss=按真名直通兼容读
library;

import 'dart:convert';

import 'package:cryptography/cryptography.dart';

import 'hex.dart';

const _infoPrefix = 'abscondix.table.v1:';
final _hkdf = Hkdf(hmac: Hmac.sha256(), outputLength: 8);

Future<String> _derive(String table, String keyHex) async {
  final ok = await _hkdf.deriveKey(
      secretKey: SecretKey(hexToBytes(keyHex)),
      info: utf8.encode('$_infoPrefix$table'));
  return bytesToHex(await ok.extractBytes()).toLowerCase();
}

/// wire 边界编解码器（同步开始前用密钥构建一次；行转换全程同步查表）
class TableTokenCodec {
  TableTokenCodec._(this._fwd, this._rev);

  final Map<String, String> _fwd; // '真名'→token（个人；组行键 'gid:真名'）
  final Map<String, String> _rev; // token→'真名'（同键空间）

  /// 构建：[dekHex]=个人 DEK（null=锁定态→全部直通）；[groupGdeks]=
  /// 各组 GDEK hex（组行 token 用 GDEK 派生——组内一致）
  static Future<TableTokenCodec> build(
      String? dekHex, List<String> tables, Map<String, String> groupGdeks) async {
    final fwd = <String, String>{};
    for (final t in tables) {
      if (dekHex != null) fwd[t] = await _derive(t, dekHex);
    }
    for (final e in groupGdeks.entries) {
      for (final t in tables) {
        fwd['${e.key}:$t'] = await _derive(t, e.value);
      }
    }
    final rev = {for (final e in fwd.entries) e.value: e.key};
    return TableTokenCodec._(fwd, rev);
  }

  /// 真名 → wire 表名（push/迁移用）。组行传 [groupId]；miss=原样直通
  /// （密钥不可用/未知组——保守可读，不阻断同步）。
  String toWire(String table, {String? groupId}) =>
      groupId == null ? (_fwd[table] ?? table) : (_fwd['$groupId:$table'] ?? table);

  /// wire 表名 → 真名（pull 入库/迁移探测用）。token miss=原样直通
  /// （旧真名行兼容读——迁移漏网/旧版端写入）。
  String fromWire(String wireTable, {String? groupId}) {
    final hit = _rev[wireTable];
    if (hit == null) return wireTable;
    // 命中键可能是 'gid:真名' 或 '真名'
    if (hit.contains(':') && groupId != null && hit.startsWith('$groupId:')) {
      return hit.substring(groupId.length + 1);
    }
    if (!hit.contains(':')) return hit;
    return wireTable; // 组键不匹配（跨组 token 撞库理论可能）——保守直通
  }

  /// pull tables 参数（个人行集合 → wire 名）
  List<String> wireTables(List<String> tables) =>
      [for (final t in tables) toWire(t)];

  /// 个人 token 全集（迁移 rename 用：真名→token 映射）
  Map<String, String> get personalMap => {
        for (final e in _fwd.entries)
          if (!e.key.contains(':')) e.key: e.value,
      };

  /// 组 token 映射（迁移用：gid → 真名→token）
  Map<String, Map<String, String>> groupMaps() {
    final out = <String, Map<String, String>>{};
    for (final e in _fwd.entries) {
      final i = e.key.indexOf(':');
      if (i <= 0) continue;
      out.putIfAbsent(e.key.substring(0, i), () => {})[e.key.substring(i + 1)] =
          e.value;
    }
    return out;
  }
}
