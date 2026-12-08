/// 应用信息（GET /app/info，公开只读，2026-09-19）：帮助中心用。
///
/// - 「检查更新」：最新版本号 + APK 下载地址，与本机版本比对
/// - 反馈已站内化（2026-09-20）：POST /feedback 表单提交，不走本接口
///
/// base 为空 → 返回 null（无官方回落——不绑定任何域名）；请求失败返回 null（离线静默，不阻断 UI）。
library;

import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' show kIsWeb;

import 'config.dart';
import '../core/diag_log.dart' show diagLog;

class AppInfo {
  const AppInfo({
    this.appVersion,
    this.apkUrl,
    this.apkSha256,
    this.notes,
  });

  final String? appVersion;
  final String? apkUrl;
  final String? apkSha256;
  final String? notes;
}

/// 服务器地址归一化（2026-09-26 手机实锚：裸域名存库 → 同步/更新各消费方
/// 行为分裂——裸域名 Uri 无 scheme，部分请求路径直接抛错且错误被吞）。
/// 规则：去首尾空白/去尾部斜杠/无 scheme 默认补 https://。
///
/// 2026-12-06 网络层深审修复：**剥离路径段**（origin 化）。原实现保留
/// `https://host/sub` 形态——库内三处 URL 派生行为分裂（拼接派生含
/// 路径前缀、`Uri.replace(path:)` 派生丢路径打到主机根），子路径配置
/// 下注册链通而同步链 404+token 错向投递（`/sub` 反代场景 token 发给
/// 根上另一应用）。origin 化=三派生统一打根（服务器须部署在域名根；
/// web 端 origin 本就无路径不受影响）。
String normalizeServerUrl(String raw) {
  var s = raw.trim().replaceAll(RegExp(r'/+$'), '');
  if (s.isEmpty) return s;
  if (!s.startsWith('http://') && !s.startsWith('https://')) {
    s = 'https://$s';
  }
  final u = Uri.tryParse(s);
  if (u != null && u.path.isNotEmpty && u.path != '/') {
    s = u.replace(path: '', query: null, fragment: null).toString();
  }
  return s;
}

/// 服务器地址表单预填默认值（2026-10-07 Phase 3，路径挂载批；2026-12-08
/// 正式域名定稿批更新）：
/// web 平台=当前页 origin——web 版 App 部署在哪个域，API 同源反代就在
/// 哪个域（go/app 或 sync 根都成立）；跨域手填会被 CORS 拦（Web
/// Failed to fetch 同族事故）。非 web（原生端）：预填官方服务器
/// kOfficialServerUrl（「写死默认」=登录/注册/找回表单一打开即就位，
/// 字段仍可编辑——见 config.dart 注释）。
String webDefaultServerUrl() =>
    kIsWeb ? Uri.base.origin : kOfficialServerUrl;

/// 统一服务器解析（2026-10-21 默认服务器批；2026-12-08 正式域名定稿）：
/// - Web：永远当前页面 origin（同一份 Web 产物，任意域名部署）；
/// - 原生：已配置值优先；未配置=官方服务器（kOfficialServerUrl——
///   正式域定稿后注入，当年预留的「域名确定后再加」钩子今日落位）。
String effectiveServerBase(String? stored) {
  if (kIsWeb) return webDefaultServerUrl();
  return normalizeServerUrl(stored ?? kOfficialServerUrl);
}

String _normalizeBase(String base) => normalizeServerUrl(base);

Future<AppInfo?> fetchAppInfo(String base, {http.Client? client}) async {
  final root = _normalizeBase(base);
  if (root.isEmpty) return null; // 未配置服务器：无官方回落（不绑定任何域名）
  final owned = client == null;
  final c = client ?? http.Client();
  try {
    final r = await c.get(Uri.parse('$root/app/info')).timeout(appInfoTimeout());
    if (r.statusCode != 200) return null;
    final j = jsonDecode(r.body) as Map<String, dynamic>;
    String? s(String k) {
      final v = j[k];
      return v is String && v.trim().isNotEmpty ? v.trim() : null;
    }

    return AppInfo(
      appVersion: s('app_version'),
      apkUrl: s('apk_url'),
      apkSha256: s('apk_sha256'),
      notes: s('notes'),
    );
  } catch (e) {
    // 静默回退 null（离线不阻断 UI）但留诊断痕（P3c：失败原因无处可看=
    // 排障盲区，2026-09-26 手机实锚）
    diagLog.w('app-info', '/app/info 拉取失败: $e');
    return null;
  } finally {
    if (owned) c.close();
  }
}
