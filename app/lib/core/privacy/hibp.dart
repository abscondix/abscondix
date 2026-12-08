/// HIBP 泄露查询（P2.5 S5.1 → H3 BYOK 改造 2026-09-06）：
///
/// - **邮箱级（D1）= BYOK 端直发**：用户自己的 HIBP API key（secure storage
///   保管），请求直连 haveibeenpwned.com——**Abscondix服务器不经手**（架构承诺：
///   server 永远看不到用户邮箱）。
/// - 密码级（Pwned Passwords range k-anonymity）：P3 保险库启用，接口位
///   预留（HibpRangeClient 保留）。
/// - 无 key：泄露维缺省不查询，评分按缺维规则降权重算并注明。
library;

import 'dart:convert';

import 'package:crypto/crypto.dart' show sha1;
import 'package:http/http.dart' as http;

import '../config.dart';
import '../crypto/key_vault.dart';
import '../errors.dart';

class BreachCheckResult {
  const BreachCheckResult({required this.email, required this.breachCount, required this.checkedAt});

  final String email;
  final int breachCount;
  final String checkedAt; // UTC ISO
}

/// 审查 CR-B5-013：收编 `AppException`——错误码走统一 l10n 出口
/// （原硬编码中文消息在英文界面原样透出）。
class HibpException extends AppException {
  // 注：params 缺省继承超类 `const {}`（super 形参不带默认值声明）。
  HibpException(super.code, {super.params});
}

/// SHA1(小写邮箱) 十六进制大写（与 HIBP 规范一致；P3 密码级复用）
String sha1OfEmail(String email) =>
    sha1.convert(utf8.encode(email.trim().toLowerCase())).toString().toUpperCase();

abstract class HibpClient {
  Future<BreachCheckResult> queryAccount(String email);

  /// 释放底层连接（CR-B5-005：一次性客户端不 close 会累积 keep-alive 连接）。
  /// 注入的 http.Client 由调用方负责关闭（实现内 no-op）。
  void close();
}

/// 邮箱级 BYOK 客户端（H3）：GET /breachedaccount/{email} + hibp-api-key 头。
/// 404=未泄露（0 次）；401=key 无效；429=限流。truncate 响应为泄露名数组。
class HibpAccountClient implements HibpClient {
  HibpAccountClient(this._apiKey, {http.Client? client, String Function()? baseUrl})
      : _client = client ?? http.Client(),
        _ownsClient = client == null,
        // ignore: prefer_initializing_formals
        _baseUrl = baseUrl;

  final String _apiKey;
  final http.Client _client;
  final bool _ownsClient;
  final String Function()? _baseUrl;

  @override
  void close() {
    if (_ownsClient) _client.close();
  }

  Future<String> _base() async => _baseUrl?.call() ?? kHibpApiBase;

  @override
  Future<BreachCheckResult> queryAccount(String email) async {
    final e = email.trim();
    final base = await _base();
    final res = await _client
        .get(
          Uri.parse('$base/breachedaccount/${Uri.encodeComponent(e)}')
              .replace(queryParameters: {'truncateResponse': 'true'}),
          headers: {
            'hibp-api-key': _apiKey,
            'user-agent': kHibpUserAgent,
          },
        )
        .timeout(Duration(seconds: kHibpTimeoutSec));
    switch (res.statusCode) {
      case 200:
        final list = jsonDecode(utf8.decode(res.bodyBytes));
        final count = list is List ? list.length : 0;
        return BreachCheckResult(
            email: e, breachCount: count, checkedAt: _nowIso());
      case 404: // 未出现在任何泄露
        return BreachCheckResult(email: e, breachCount: 0, checkedAt: _nowIso());
      case 401:
        throw HibpException('hibp_key_invalid');
      case 429:
        throw HibpException('hibp_rate_limited');
      default:
        throw HibpException('hibp_query_failed',
            params: {'status': '${res.statusCode}'});
    }
  }

  static String _nowIso() => DateTime.now().toUtc().toIso8601String();
}

/// HIBP API key 安全存储（H3：secure storage，非明文 config）
class HibpKeyStore {
  HibpKeyStore(this._vault);

  static const vaultKey = 'hibp_api_key';

  final KeyVault _vault;

  Future<String?> read() async {
    final v = await _vault.read(vaultKey);
    return (v == null || v.isEmpty) ? null : v;
  }

  Future<void> save(String key) => _vault.save(vaultKey, key);

  Future<void> clear() => _vault.delete(vaultKey);
}

/// Pwned Passwords range 客户端（k-anonymity）：**邮箱查询不再使用**（占位
/// 已废弃，H3 起邮箱级走 BYOK 账号 API）；v1.2 起用于**密码级检查**（免费无 key，
/// 只发送 SHA1(密码) 前 5 位）。
class HibpRangeClient implements HibpClient {
  HibpRangeClient({http.Client? client, String Function()? baseUrl})
      : _client = client ?? http.Client(),
        _ownsClient = client == null,
        // ignore: prefer_initializing_formals
        _baseUrl = baseUrl;

  final http.Client _client;
  final bool _ownsClient;
  final String Function()? _baseUrl;

  @override
  void close() {
    if (_ownsClient) _client.close();
  }

  Future<String> _base() async => _baseUrl?.call() ?? kHibpRangeBase;

  /// 密码级检查（v1.2 保险库）：返回该密码出现在泄露中的次数（0=安全）。
  /// 只发送 SHA1 前 5 位（k-anonymity，密码本体永不出设备）。
  Future<int> queryPassword(String password) async {
    final full = sha1
        .convert(utf8.encode(password))
        .toString()
        .toUpperCase();
    return _rangeSuffixCount(
        full.substring(0, 5), full.substring(5), 'hibp_password_check_failed');
  }

  @override
  Future<BreachCheckResult> queryAccount(String email) async {
    final full = sha1OfEmail(email);
    final count = await _rangeSuffixCount(
        full.substring(0, 5), full.substring(5), 'hibp_query_failed');
    return BreachCheckResult(
        email: email.trim(), breachCount: count, checkedAt: _nowIso());
  }

  /// k-匿名范围查询公共件（审查 B5-D01 去重：原 queryPassword/queryAccount
  /// 两段同构逐行比对）：只上传前缀；响应体只含各后缀与次数，本地比对完整
  /// SHA1 的后 35 位。带 `Add-Padding` 抗响应长度分析（CR-B5-016）。
  Future<int> _rangeSuffixCount(
      String prefix, String suffix, String failCode) async {
    final base = await _base();
    final res = await _client
        .get(Uri.parse('$base/range/$prefix'),
            headers: const {'Add-Padding': 'true'})
        .timeout(Duration(seconds: kHibpTimeoutSec));
    if (res.statusCode != 200) {
      throw HibpException(failCode, params: {'status': '${res.statusCode}'});
    }
    for (final line in const LineSplitter().convert(utf8.decode(res.bodyBytes))) {
      final parts = line.split(':');
      if (parts.length == 2 && parts[0].toUpperCase() == suffix) {
        return int.tryParse(parts[1]) ?? 0;
      }
    }
    return 0;
  }

  static String _nowIso() => DateTime.now().toUtc().toIso8601String();
}

/// 多邮箱管理（S5.1）：meta JSON 数组存管（少量数据，无独立表必要）
class EmailWatchlist {
  EmailWatchlist(this._read, this._write);

  final Future<String?> Function() _read;
  final Future<void> Function(String?) _write;

  Future<List<String>> load() async {
    final raw = await _read();
    if (raw == null || raw.isEmpty) return <String>[];
    final list = jsonDecode(raw);
    return list is List ? List<String>.from(list) : <String>[];
  }

  Future<void> save(List<String> emails) => _write(emails.isEmpty ? null : jsonEncode(emails));

  Future<List<String>> add(String email) async {
    final e = email.trim();
    if (e.isEmpty || !e.contains('@')) {
      throw HibpException('hibp_email_invalid');
    }
    final list = await load();
    if (list.contains(e)) return list;
    list.add(e);
    await save(list);
    return list;
  }

  Future<List<String>> remove(String email) async {
    final list = await load()..remove(email);
    await save(list);
    return list;
  }
}
