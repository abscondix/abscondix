/// 家庭共享组服务（建组 / 邀请 / 加入 / 轮换 / 密钥预热）：
/// 组 CRUD + 邀请（GDEK 用邀请码裹随码上传）+ 加入（解出 GDEK 再用自己 DEK 重裹）。
///
/// 红线：GDEK 明文只在内存；server 只存两种信封密文（个人 DEK 裹 / 邀请码裹），零解密。
library;

import '../../core/errors.dart' show AppException;
import '../../core/crypto/group_identity.dart';
import '../../core/crypto/group_key.dart';
import '../../core/crypto/master_key.dart';
import '../../core/crypto/token_store.dart';
import '../../core/time.dart';
import '../../data/app_db.dart';
import '../sync/meta_keys.dart';
import '../sync/sync_client.dart';
import 'group_key_store.dart';

class GroupInfo {
  const GroupInfo({
    required this.groupId,
    required this.name,
    required this.role,
    this.createdBy = '',
    this.keyVersion = 1,
    this.joinOpen = true,
  });

  final String groupId;
  final String name;
  final String role; // readonly | readwrite
  final String createdBy;

  /// GDEK 版本（V2a 轮换）：客户端据此感知需重取信封
  final int keyVersion;

  /// 加入开关（unify U2 拍板③）：false=组主已关闭新成员加入
  final bool joinOpen;

  bool get canWrite => role == 'readwrite';

  factory GroupInfo.fromJson(Map<String, dynamic> j) => GroupInfo(
        groupId: j['group_id'] as String,
        name: (j['name'] ?? '') as String,
        role: (j['role'] ?? 'readonly') as String,
        createdBy: (j['created_by'] ?? '') as String,
        keyVersion: (j['key_version'] as num?)?.toInt() ?? 1,
        joinOpen: j['join_open'] is bool ? j['join_open'] as bool : true,
      );
}

class GroupMemberInfo {
  const GroupMemberInfo({
    required this.userId,
    required this.role,
    this.encProfile,
    this.isMe = false,
  });

  final String userId;
  final String role;

  /// 组内密文 profile（账号体系批 2026-10-16）：GDEK 加密 JSON——调用方
  /// 用 openGroupProfile(encProfile, gdek) 解出昵称头像（明文列已停发）
  final String? encProfile;
  final bool isMe;

  bool get canWrite => role == 'readwrite';

  factory GroupMemberInfo.fromJson(Map<String, dynamic> j, {String? me}) => GroupMemberInfo(
        userId: j['user_id'] as String,
        role: (j['role'] ?? 'readonly') as String,
        encProfile: j['enc_profile'] as String?,
        isMe: me != null && j['user_id'] == me,
      );
}

/// 邀请结果：码 + 组 + 角色（码即一次性口令，需带外传给被邀请人）
class GroupInvite {
  const GroupInvite({required this.code, required this.groupId, required this.role});

  final String code;
  final String groupId;
  final String role;
}

/// 邀请码全生命周期条目（unify U2：有效/已用/过期/已吊销 + 兑换日志）
class InviteUsedRecord {
  const InviteUsedRecord({required this.userId, required this.at});

  final String userId;
  final String at;
}

class GroupInviteInfo {
  const GroupInviteInfo({
    required this.code,
    required this.role,
    required this.expiresAt,
    required this.maxUses,
    required this.usedCount,
    this.status = 'active',
    this.usedLog = const [],
  });

  final String code;
  final String role;
  final String expiresAt;
  final int maxUses;
  final int usedCount;

  /// active | used | expired | revoked（server U2 判定）
  final String status;
  final List<InviteUsedRecord> usedLog;

  factory GroupInviteInfo.fromJson(Map<String, dynamic> j) => GroupInviteInfo(
        code: j['code'] as String,
        role: (j['role'] ?? 'readwrite') as String,
        expiresAt: (j['expires_at'] ?? '') as String,
        maxUses: (j['max_uses'] as num?)?.toInt() ?? 1,
        usedCount: (j['used_count'] as num?)?.toInt() ?? 0,
        status: (j['status'] ?? 'active') as String,
        usedLog: [
          for (final e in (j['used_log'] as List? ?? const []))
            InviteUsedRecord(
                userId: ((e as Map)['user_id'] ?? '') as String,
                at: (e['at'] ?? '') as String),
        ],
      );
}

class GroupService {
  GroupService(this.db, this._masterKey,
      {GroupApiClient? client, TokenStore? tokenStore, GroupKeyStore? keyStore})
      : _client = client ?? SyncHttpClient(),
        // ignore: prefer_initializing_formals
        _tokenStore = tokenStore,
        // ignore: prefer_initializing_formals
        _keyStore = keyStore;

  final AppDb db;
  final MasterKeyService _masterKey;
  final GroupApiClient _client;
  final TokenStore? _tokenStore;

  /// 组密钥缓存（批4）：GDEK 明文缓存安全存储，供同步离线转封
  final GroupKeyStore? _keyStore;

  late final GroupKeyService _keys = GroupKeyService(_masterKey);
  String? _me;

  Future<Uri> _requireBase() async {
    final raw = await db.getMeta(kMetaBaseUrl) ?? '';
    final uri = Uri.tryParse(raw);
    if (raw.isEmpty || uri == null) {
      throw AppException('sync_not_configured');
    }
    return uri;
  }

  Future<String> _requireToken() async {
    final t = await _tokenStore?.read() ?? await db.getMeta(kMetaToken);
    if (t == null || t.isEmpty) throw AppException('sync_not_configured');
    return t;
  }

  /// 当前用户标识（缓存；旧 server 无 /whoami 时 null）
  Future<String?> whoAmI() async {
    if (_me != null) return _me;
    final base = await _requireBase();
    final token = await _requireToken();
    _me = await _client.whoami(base, token);
    // U0：回写 meta（组行 owner 真实化取值源——换账号流无 user_id 可直接落）
    if (_me != null) {
      try {
        await db.setMeta(kMetaUserId, _me);
      } catch (_) {/* 谁在调用谁兜底；meta 写失败不阻断 */}
    }
    return _me;
  }

  Future<List<GroupInfo>> listGroups() async {
    final base = await _requireBase();
    final token = await _requireToken();
    final rows = await _client.listGroups(base, token);
    return rows.map(GroupInfo.fromJson).toList();
  }

  Future<List<GroupMemberInfo>> listMembers(String groupId) async {
    final base = await _requireBase();
    final token = await _requireToken();
    final me = await whoAmI();
    final rows = await _client.listMembers(base, token, groupId);
    return rows.map((j) => GroupMemberInfo.fromJson(j, me: me)).toList();
  }

  /// 创建家庭组：生成 GDEK → 建组 → 上传自己的组信封（个人 DEK 裹）
  Future<GroupInfo> createGroup(String name) async {
    final base = await _requireBase();
    final token = await _requireToken();
    final created = await _client.createGroup(base, token, name);
    final groupId = created['group_id'] as String;
    final gdek = GroupKeyService.generateGdekHex();
    // V2a：身份公钥上传 + 组信封用身份公钥裹（ECIES）——轮换时管理员可为他人裹
    final identity = await _masterKey.requireIdentity();
    final pub = await identity.publicKeyHex();
    await _client.putPublicKey(base, token, pub);
    final envelope = await GroupIdentity.wrapGdekForPubkey(pub, gdek);
    await _client.putGroupEnvelope(base, token, groupId, envelope);
    await _keyStore?.put(groupId, gdek, version: 1);
    return GroupInfo(
      groupId: groupId,
      name: name,
      role: 'readwrite',
      createdBy: await whoAmI() ?? '',
    );
  }

  /// 上传自己的组内密文 profile（账号体系批 2026-10-16：GDEK 密文串，
  /// server 透传——组内他端可见昵称头像，管理员不可见）
  Future<void> putMyGroupProfile(String groupId, String encProfile) async {
    final base = await _requireBase();
    final token = await _requireToken();
    await _client.putMyGroupProfile(base, token, groupId, encProfile);
  }

  /// 取本机组信封并解出 GDEK（组内成员；新设备靠个人 DEK 恢复即可解）
  Future<String> gdekFor(String groupId, {int? version}) async {    final base = await _requireBase();
    final token = await _requireToken();
    final env = await _client.getGroupEnvelope(base, token, groupId);
    if (env == null) {
      throw AppException('group_key_envelope_missing');
    }
    final wrapped = env['wrapped_gdek'] as String;
    final identity = await _masterKey.requireIdentity();
    String gdek;
    try {
      gdek = await identity.unwrapGdek(wrapped); // V2a ECIES 信封
    } on GroupKeyException {
      gdek = await _keys.unwrapGdekUnderDek(wrapped); // 兼容批2 DEK 裹信封
    }
    await _keyStore?.put(groupId, gdek, version: version);
    return gdek;
  }

  /// 预热本机全部组密钥（同步前调用；失败静默——无密钥的组行本轮跳过）。
  /// 新设备恢复 DEK 后从未打开过组详情时，靠这里拉信封解出 GDEK 并缓存。
  /// V2a：感知 key_version 变更（轮换）→ 重取信封 + 本组行重推（新 GDEK 重封）。
  Future<void> ensureGroupKeys() async {
    final store = _keyStore;
    if (store == null) return;
    List<GroupInfo> groups;
    try {
      groups = await listGroups();
    } catch (_) {
      return;
    }
    for (final g in groups) {
      final has = await store.has(g.groupId);
      final localVer = await store.versionOf(g.groupId);
      if (has && localVer == g.keyVersion) continue;
      try {
        await gdekFor(g.groupId, version: g.keyVersion);
        // 轮换导致版本变更：本组全部行重推（新 GDEK 重封，收敛并发写）
        if (has && localVer != null && localVer != g.keyVersion) {
          await db.rs.bumpGroupRows(g.groupId, nowUtcIso());
        }
      } catch (_) {/* 无信封/网络失败：本轮跳过该组行 */}
    }
  }

  /// 轮换该组 GDEK（V2a，A2）：为各剩余成员用其身份公钥裹新 GDEK → 一次性提交 +
  /// 本机切新密钥 + 本组全部行重推（新 GDEK 重封）。
  /// CR-B1-004：轮换必须覆盖全部当前成员——任一成员缺身份公钥即中止（缺信封
  /// 成员会静默失联/继续持旧钥，前向安全不成立）；服务端同规则二次校验。
  Future<void> rotateGroup(String groupId) async {
    final base = await _requireBase();
    final token = await _requireToken();
    final groups = await listGroups();
    final g = groups.firstWhere((x) => x.groupId == groupId);
    final newVersion = g.keyVersion + 1;
    final members = await listMembers(groupId);
    final keys = await _client.memberKeys(base, token, groupId);
    final missing = [
      for (final m in members)
        if (!keys.containsKey(m.userId)) m.userId
    ];
    if (missing.isNotEmpty) {
      throw GroupKeyException('成员身份公钥缺失（${missing.length} 人），轮换中止',
          code: 'gk_rotate_members_missing');
    }
    if (keys.isEmpty) {
      throw GroupKeyException('无法获取成员身份公钥，暂不能轮换',
          code: 'gk_rotate_members_missing');
    }
    final newGdek = GroupKeyService.generateGdekHex();
    final envelopes = <({String userId, String wrappedGdek})>[];
    for (final e in keys.entries) {
      envelopes.add(
          (userId: e.key, wrappedGdek: await GroupIdentity.wrapGdekForPubkey(e.value, newGdek)));
    }
    await _client.rotate(base, token, groupId, newVersion, envelopes);
    await _keyStore?.put(groupId, newGdek, version: newVersion);
    await db.rs.bumpGroupRows(groupId, nowUtcIso());
  }

  /// 创建邀请：客户端生成 code → GDEK 用 code 裹随码上传（server 零解密）
  Future<GroupInvite> createInvite(String groupId,
      {String role = 'readwrite', int? uses, int? days}) async {
    final base = await _requireBase();
    final token = await _requireToken();
    final gdek = await gdekFor(groupId);
    final code = GroupKeyService.newInviteCode();
    final wrapped = await _keys.wrapGdekUnderCode(gdek, code);
    await _client.createInvite(base, token, groupId,
        code: code, role: role, wrappedGdek: wrapped, uses: uses, days: days);
    return GroupInvite(code: code, groupId: groupId, role: role);
  }

  /// 加入：兑换码 → 解出 GDEK → 用自己 DEK 重裹上传自己的组信封
  Future<GroupInfo> joinGroup(String rawCode) async {
    final base = await _requireBase();
    final token = await _requireToken();
    final code = rawCode.trim().toUpperCase();
    final joined = await _client.joinGroup(base, token, code);
    final groupId = joined['group_id'] as String;
    final wrapped = joined['wrapped_gdek'] as String?;
    if (wrapped == null) {
      // CR-B1-007：server 已入组但无密钥信封——不得静默 return（用户已是成员
      // 却无任何 GDEK，且重兑旧码可能仍返回空信封，永远不可读）
      throw GroupKeyException('邀请缺少密钥信封',
          code: 'gk_invite_no_envelope');
    }
    try {
      final gdek = await _keys.unwrapGdekUnderCode(wrapped, code);
      final identity = await _masterKey.requireIdentity();
      final pub = await identity.publicKeyHex();
      await _client.putPublicKey(base, token, pub);
      final envelope = await GroupIdentity.wrapGdekForPubkey(pub, gdek);
      await _client.putGroupEnvelope(base, token, groupId, envelope);
      // 以服务端当前 key_version 落库（审查 CR-B1-002：硬编码 1 会在轮换后
      // 把旧钥标记为“最新版”→ 按新版重封的组行全部解不开；旧 server 无此
      // 字段时回落 1，行为与修复前一致）。
      final ver = (joined['key_version'] as num?)?.toInt() ?? 1;
      await _keyStore?.put(groupId, gdek, version: ver);
    } on GroupKeyException {
      rethrow; // 邀请码/信封问题：原文已指向可行动作
    } on MasterKeyException {
      rethrow; // 本机密钥锁定：走统一解锁文案
    } catch (_) {
      // CR-B1-007：入组已生效、本地密钥链半失败——显式告知可重试路径
      throw GroupKeyException('已加入组，但组密钥未就绪',
          code: 'gk_join_keys_pending');
    }
    return GroupInfo.fromJson(joined);
  }

  Future<void> removeMember(String groupId, String userId) async {
    final base = await _requireBase();
    final token = await _requireToken();
    await _client.removeMember(base, token, groupId, userId);
    // 移除的是自己（退出）→ 清本机组密钥缓存（不再持有）
    if (userId == await whoAmI()) {
      await _keyStore?.remove(groupId);
    }
  }

  Future<void> updateMemberRole(String groupId, String userId, String role) async {
    final base = await _requireBase();
    final token = await _requireToken();
    await _client.updateMemberRole(base, token, groupId, userId, role);
  }

  Future<void> deleteGroup(String groupId) async {
    final base = await _requireBase();
    final token = await _requireToken();
    await _client.deleteGroup(base, token, groupId);
    await _keyStore?.remove(groupId);
  }

  Future<void> revokeInvite(String groupId, String code) async {
    final base = await _requireBase();
    final token = await _requireToken();
    await _client.revokeInvite(base, token, groupId, code);
  }

  /// 该组当前有效邀请（未过期未用尽）
  Future<List<GroupInviteInfo>> listInvites(String groupId) async {
    final base = await _requireBase();
    final token = await _requireToken();
    final rows = await _client.listInvites(base, token, groupId);
    return rows.map(GroupInviteInfo.fromJson).toList();
  }

  /// 组主设置加入开关（unify U2 拍板③：关闭=一切码兑换被拒）
  Future<void> setJoinOpen(String groupId, bool open) async {
    final base = await _requireBase();
    final token = await _requireToken();
    await _client.setJoinOpen(base, token, groupId, open);
  }
}
