/// 双源收据验证器（S3.2 骨架）：
/// - App Store Server API：v1 骨架（真实校验需苹果签名密钥/沙盒环境，轨B发布前补）
/// - 官网通道：POST server /entitlement/receipt（服务端骨架同样就绪）
library;

import 'dart:convert';

import 'package:http/http.dart' as http;

import 'entitlement.dart';

/// App Store 源（骨架）：真实实现=App Store Server API v2
/// （signed payload → JWS 验签 → transactions）。v1 抛 UnsupportedError，
/// 不进任何默认调用路径（恢复购买 UI 在 appstore 平台才触达）。
class AppStoreReceiptVerifier implements ReceiptVerifier {
  @override
  String get source => 'appstore';

  @override
  Future<ReceiptVerdict> verify(String receiptPayload) {
    throw UnsupportedError(
        'App Store Server API 校验待轨B发布前接入（需要苹果开发者账号与签名密钥）');
  }
}

/// 官网通道源：收据=官网签发的 JSON 票据（base64），server 验签返回 tier。
class WebReceiptVerifier implements ReceiptVerifier {
  WebReceiptVerifier({http.Client? client, this.timeout = const Duration(seconds: 10)})
      : _client = client ?? http.Client();

  final http.Client _client;
  final Duration timeout;

  @override
  String get source => 'web';

  @override
  Future<ReceiptVerdict> verify(String receiptPayload) async {
    // 官网票据格式：base64(JSON {receipt_id, tier, expires_at, sig})
    // v1 骨架：server 端 /entitlement/receipt 只做格式校验回显（真实签名校验待官网支付）
    final res = await _client
        .post(
          Uri.parse(_serverBase()).replace(path: '/entitlement/receipt'),
          headers: {'content-type': 'application/json'},
          body: jsonEncode({'receipt': receiptPayload}),
        )
        .timeout(timeout);
    final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    if (res.statusCode != 200) {
      throw EntitlementException(
          (body['error'] as Map?)?['message'] as String? ?? '收据验证失败（${res.statusCode}）');
    }
    return ReceiptVerdict(
      tier: switch (body['tier']) {
        'founder' => EntitlementTier.founder,
        'pro' => EntitlementTier.pro,
        _ => EntitlementTier.free,
      },
      source: source,
      expiresAt: body['expires_at'] as String?,
      raw: body,
    );
  }

  /// server 地址来自运行时注入（Providers 层从同步配置读取；骨架默认本地）
  String Function() serverBase = () => 'http://127.0.0.1:8787';

  String _serverBase() => serverBase();
}
