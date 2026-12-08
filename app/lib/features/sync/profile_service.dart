/// 用户密文 profile（账号体系批 2026-10-16）：昵称+头像——用户隐私，
/// **管理员不可见**（server 明文链路已 410）。
///
/// 双通道存储：
/// - **个人（跨端随行）**：`user_prefs['profile']` KV 行（E2EE 路由随行
///   加密——本地明文 JSON 即可，同步层自动密文化；参考 layout_prefs 先例）
/// - **组内（他端可见）**：`group_members.enc_profile`（**GDEK seal** 密文串
///   ——server 透传零解密；组成员解密显示昵称头像）
///
/// 头像值语义：'1'..'12'（内置矢量）| 'data:image/...;base64,'（自定义内嵌
/// ——256px jpeg≈10-40KB，base64 后远小于 server 300KB 上限）| null=未设。
/// 历史 'custom:ts'（公开 URL 链路已撤）→ 渲染回落盾标，用户重设即迁移。
library;

import 'dart:convert';
import 'dart:typed_data' show Uint8List;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/avatar.dart' show processAvatarImage;
import '../../core/crypto/group_key.dart' show GroupKeyService;
import '../groups/providers.dart' show groupServiceProvider;
import '../settings/layout_prefs.dart' show prefsDaoProvider, prefsChangesProvider;

const kProfilePrefKey = 'profile';

/// 用户 profile（不可变值对象）
class UserProfile {
  const UserProfile({this.name = '', this.avatar});

  /// 昵称（''=未设）
  final String name;

  /// 头像（'1'-'12' | data URL | null）
  final String? avatar;

  bool get isEmpty => name.isEmpty && (avatar == null || avatar!.isEmpty);

  Map<String, Object?> toJson() => {'n': name, 'a': avatar};

  static UserProfile fromJson(Map<String, dynamic> j) => UserProfile(
        name: (j['n'] as String?) ?? '',
        avatar: j['a'] as String?,
      );
}

/// 我的 profile（本地密文 KV——个人跨端；变更流驱动 UI 跟随）。
/// 命名区分 sync_providers.myProfileProvider（whoami 拉取——账号体系批
/// 后仅剩 userId 用途，本 provider 承接昵称头像展示）。
final myUserProfileProvider = FutureProvider.autoDispose<UserProfile>((ref) async {
  // 跨端 pull 合并后必须重读（2026-10-20 实锚：登录/升级后资料已同步到
  // user_prefs，但 provider 只读一次，界面一直空到重启）。prefsChanges
  // 是本地写+pull 合并共同触发的根驱动。
  ref.watch(prefsChangesProvider);
  final prefs = ref.watch(prefsDaoProvider);
  final raw = await prefs.get(kProfilePrefKey);
  if (raw == null || raw.trim().isEmpty) return const UserProfile();
  try {
    return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  } catch (_) {
    return const UserProfile();
  }
});

/// 原始字节 → 头像 data URL（256px jpeg base64；null=解码失败）
String? avatarDataUrlOf(Uint8List bytes) {
  final jpg = processAvatarImage(bytes);
  if (jpg == null) return null;
  return 'data:image/jpeg;base64,${base64Encode(jpg)}';
}

/// 保存我的 profile：①本地 user_prefs（个人跨端）②全部组 enc_profile
/// （GDEK seal——组内他端可见）。组上传失败不阻断本地保存（best-effort：
/// 无组/离线场景本地即真相；下次保存重试组同步）。
Future<void> saveMyProfile(WidgetRef ref, UserProfile p) async {
  await ref.read(prefsDaoProvider).set(kProfilePrefKey, jsonEncode(p.toJson()));
  ref.invalidate(myUserProfileProvider);
  // 组内同步（best-effort）
  try {
    final gs = ref.read(groupServiceProvider);
    final groups = await gs.listGroups();
    for (final g in groups) {
      try {
        final gdek = await gs.gdekFor(g.groupId);
        final cipher = await GroupKeyService.cipherForGdekHex(gdek);
        await gs.putMyGroupProfile(g.groupId, await cipher.seal(p.toJson()));
      } catch (_) {/* 单组失败不阻断其余组 */}
    }
  } catch (_) {/* 无账号/离线：本地已保存 */}
}

/// 组成员密文 profile → 昵称头像（GDEK 解密；null=无资料/解密失败——
/// 调用方回落 user_id 短显）
Future<UserProfile?> openGroupProfile(String? encProfile, String gdekHex) async {
  if (encProfile == null || encProfile.isEmpty) return null;
  try {
    final cipher = await GroupKeyService.cipherForGdekHex(gdekHex);
    final obj = await cipher.open(encProfile);
    if (obj is! Map) return null;
    return UserProfile.fromJson(Map<String, dynamic>.from(obj));
  } catch (_) {
    return null; // 密钥不匹配/损坏——回落
  }
}
