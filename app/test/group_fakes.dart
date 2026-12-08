/// 假 GroupApiClient + 共享状态（B1 批测试共享件 2026-10-05：
/// group_service_test 与 group_e2e_test 共用，避免两份假件漂移——
/// CR-B1-009：e2e 也必须走真实「邀请→解包→重裹」信封链，禁止直接注入 GDEK）。
library;

import 'package:abscondix/features/sync/sync_client.dart';

class GroupApiState {
  final groups = <Map<String, dynamic>>[];
  final members = <String, List<Map<String, dynamic>>>{};
  final envelopes = <String, Map<String, String>>{}; // gid -> userId -> wrapped
  final invites = <String, Map<String, dynamic>>{}; // code -> {group_id, role, wrapped_gdek}
  final publicKeys = <String, String>{}; // userId -> pubkey
  final keyVersions = <String, int>{}; // gid -> key_version
}

class FakeGroupApi implements GroupApiClient {
  FakeGroupApi(this.state, this.userId);

  final GroupApiState state;
  final String userId;

  @override
  Future<String?> whoami(Uri base, String token) async => userId;

  @override
  Future<void> putMyGroupProfile(
      Uri base, String token, String groupId, String encProfile) async {
    state.members.putIfAbsent(groupId, () => []);
    final rows = state.members[groupId]!;
    final i = rows.indexWhere((m) => m['user_id'] == userId);
    final enc = {'user_id': userId, 'enc_profile': encProfile};
    if (i >= 0) {
      rows[i] = {...rows[i], ...enc};
    } else {
      rows.add(enc);
    }
  }

  @override
  Future<void> putPublicKey(Uri base, String token, String publicKey) async {
    state.publicKeys[userId] = publicKey;
  }

  @override
  Future<void> setJoinOpen(
      Uri base, String token, String groupId, bool open) async {}

  @override
  Future<Map<String, String>> memberKeys(
          Uri base, String token, String groupId) async =>
      Map.of(state.publicKeys);

  @override
  Future<List<Map<String, dynamic>>> listGroups(Uri base, String token) async =>
      [
        for (final g in state.groups)
          {...g, 'key_version': state.keyVersions[g['group_id']] ?? 1}
      ];

  @override
  Future<Map<String, dynamic>> createGroup(
      Uri base, String token, String name) async {
    const gid = 'g_test01';
    state.groups.add(
        {'group_id': gid, 'name': name, 'role': 'readwrite', 'created_by': userId});
    state.members[gid] = [
      {'user_id': userId, 'display_name': userId, 'role': 'readwrite'}
    ];
    return {'group_id': gid, 'name': name, 'role': 'readwrite'};
  }

  @override
  Future<List<Map<String, dynamic>>> listMembers(
          Uri base, String token, String groupId) async =>
      List.of(state.members[groupId] ?? const []);

  @override
  Future<Map<String, dynamic>> createInvite(Uri base, String token, String groupId,
      {required String code,
      required String role,
      String? wrappedGdek,
      int? uses,
      int? days}) async {
    state.invites[code] = {
      'group_id': groupId,
      'role': role,
      'wrapped_gdek': wrappedGdek,
    };
    return {'code': code, 'has_envelope': wrappedGdek != null};
  }

  @override
  Future<List<Map<String, dynamic>>> listInvites(
      Uri base, String token, String groupId) async {
    return [
      for (final e in state.invites.entries)
        if (e.value['group_id'] == groupId)
          {
            'code': e.key,
            'role': e.value['role'],
            'max_uses': 1,
            'used_count': 0,
            'expires_at': '2099-01-01T00:00:00.000Z',
          },
    ];
  }

  @override
  Future<Map<String, dynamic>> joinGroup(
      Uri base, String token, String code) async {
    final inv = state.invites[code];
    if (inv == null) throw SyncApiException('邀请码不存在');
    final gid = inv['group_id'] as String;
    (state.members[gid] ??= []).add(
        {'user_id': userId, 'display_name': userId, 'role': inv['role']});
    return {
      'group_id': gid,
      'name': '家庭',
      'role': inv['role'],
      'wrapped_gdek': inv['wrapped_gdek'],
      'key_version': state.keyVersions[gid] ?? 1,
    };
  }

  @override
  Future<void> putGroupEnvelope(
      Uri base, String token, String groupId, String wrappedGdek) async {
    (state.envelopes[groupId] ??= {})[userId] = wrappedGdek;
  }

  @override
  Future<Map<String, dynamic>?> getGroupEnvelope(
      Uri base, String token, String groupId) async {
    final w = state.envelopes[groupId]?[userId];
    return w == null ? null : {'wrapped_gdek': w};
  }

  @override
  Future<void> updateMemberRole(
      Uri base, String token, String groupId, String userId, String role) async {}

  @override
  Future<void> removeMember(
      Uri base, String token, String groupId, String userId) async {}

  @override
  Future<void> rotate(Uri base, String token, String groupId, int version,
      List<({String userId, String wrappedGdek})> envelopes) async {
    state.keyVersions[groupId] = version;
    for (final e in envelopes) {
      (state.envelopes[groupId] ??= {})[e.userId] = e.wrappedGdek;
    }
  }

  @override
  Future<void> deleteGroup(Uri base, String token, String groupId) async {}

  @override
  Future<void> revokeInvite(
      Uri base, String token, String groupId, String code) async {}
}
