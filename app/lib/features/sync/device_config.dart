/// 设备间配置迁移（2026-09-07 用户需求：长密钥手机手输地狱）：
/// 电脑端（web）生成配置二维码，手机端扫码一键填入——近场光学通道，
/// 密钥不经过任何第三方。
///
/// 码内容：`abscondix-config:v1:<base64url(json{base,token})>`
/// v 前缀留扩展位（将来可加口令提示等字段）。
///
/// 已知取舍（审查 CR-A2-012）：token **仅编码不加密**——二维码可视范围即
/// 凭据范围（勿投屏/录屏/公开截图）；decode 侧限制 scheme 仅 http(s)，
/// 防恶意二维码把 App 指向任意协议/本地路径。
library;

import 'dart:convert';

/// 是否本项目签发码（v1/v2 均真）——扫描器**只认前缀族**，具体版本由
/// decode 分流（2026-10-28 实锚：硬编码 v1 前缀会静默吞掉 v2 配对码，
/// 表现为「扫了像没扫」）。
bool isAbscondixConfig(String raw) => raw.startsWith('abscondix-config:');

class DeviceConfigPayload {
  const DeviceConfigPayload({required this.base, required this.token});

  final String base;
  final String token;

  String encode() {
    final json = jsonEncode({'base': base, 'token': token});
    final b64 = base64Url.encode(utf8.encode(json));
    return 'abscondix-config:v1:$b64';
  }

  static DeviceConfigPayload? decode(String raw) {
    const prefix = 'abscondix-config:v1:';
    if (!raw.startsWith(prefix)) return null;
    try {
      final json = utf8.decode(base64Url.decode(raw.substring(prefix.length)));
      final m = jsonDecode(json) as Map<String, dynamic>;
      final base = m['base'] as String?;
      final token = m['token'] as String?;
      if (base == null || token == null || base.isEmpty) return null;
      // 审查 CR-A2-012：仅接受 http(s)——防恶意二维码指向任意 scheme。
      if (!base.startsWith('http://') && !base.startsWith('https://')) {
        return null;
      }
      return DeviceConfigPayload(base: base, token: token);
    } catch (_) {
      return null;
    }
  }
}

/// 设备迁移码 v2（2026-10-28 拍板：token 永不进二维码）：
/// 内容=`abscondix-config:v2:<b64url(json{base,code})>`——code=8 位一次性
/// 配对码（10 分钟）。扫端 claim 换取**新设备独立会话 token**，从根上
/// 避免旧行为（v1 携带 token → 新机复用同 token、无法独立吊销/识别）。
///
/// v1 保留 decode 兼容（旧码仍可扫，提示建议改用新码）。
class DevicePairPayload {
  const DevicePairPayload({required this.base, required this.code});

  final String base;
  final String code;

  String encode() {
    final json = jsonEncode({'base': base, 'code': code});
    final b64 = base64Url.encode(utf8.encode(json));
    return 'abscondix-config:v2:$b64';
  }

  static DevicePairPayload? decode(String raw) {
    const prefix = 'abscondix-config:v2:';
    if (!raw.startsWith(prefix)) return null;
    try {
      final json = utf8.decode(base64Url.decode(raw.substring(prefix.length)));
      final m = jsonDecode(json) as Map<String, dynamic>;
      final base = m['base'] as String?;
      final code = m['code'] as String?;
      if (base == null || code == null || base.isEmpty || code.isEmpty) {
        return null;
      }
      if (!base.startsWith('http://') && !base.startsWith('https://')) {
        return null; // 同 v1：仅 http(s)（防恶意二维码指任意 scheme）
      }
      return DevicePairPayload(base: base, code: code);
    } catch (_) {
      return null;
    }
  }
}
