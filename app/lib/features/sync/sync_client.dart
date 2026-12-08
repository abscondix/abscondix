import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/config.dart';

/// 同步结果（UI 展示与测试断言用；v3/v4 管道共用）
class SyncOutcome {
  const SyncOutcome({
    required this.state,
    this.pushed = 0,
    this.pulled = 0,
    this.error,
    this.warning,
    this.warningCodes = const [],
  });

  /// notConfigured / ok / failed / e2eeKeyMissing
  final String state;
  final int pushed;
  final int pulled;
  final String? error;

  /// 非致命提示（如：跳过 N 行旧密钥密文——换 DEK 前 server 数据，已忽略）
  final String? warning;

  /// 结构化提示码（l10n 展示层翻译；格式 `code:param`；未识别回退 [warning] 原文）：
  /// badCipherSkip:n / gatedStaleServerPush / gatedStaleServerPull /
  /// photoBlobFailed:detail / photoBlobDropped:n（2026-09-09 裁决⑤ 双语化）
  final List<String> warningCodes;

  @override
  String toString() =>
      'SyncOutcome($state, pushed=$pushed, pulled=$pulled'
      '${error == null ? '' : ', error=$error'}${warning == null ? '' : ', warning=$warning'})';
}

/// 同步 API 客户端（契约 src/oss/docs/api-sync-v1.md）。
/// dart:io HttpClient 在 web 不可用，统一走 package:http（Android/Web 双端）。
class SyncApiException implements Exception {
  SyncApiException(this.message, {this.status, this.code});

  /// 用户可读的错误信息
  final String message;

  /// HTTP 状态码（网络错误时为 null）
  final int? status;

  /// server 错误体 `{error:{code}}` 的 code（如 SEALED；无 code 体=null）
  final String? code;

  @override
  String toString() => 'SyncApiException($status): $message';
}

/// E2EE 同步契约 v4客户端接口：
/// 密钥信封上传/查询 + 密文行 push/pull。payload 对客户端是 opaque 密文串。
/// pull 的 [tables] 过滤（server 支持按表子集拉取——门控路由集独立游标用）。
/// 附件通道（2026-09-08）：照片密文 blob 按内容哈希存取（/e2ee/blobs/*）。
abstract class E2eeApiClient {
  Future<void> putKeys(Uri base, String token,
      {required String wrappedDek,
      required String salt,
      required String kdfParams,
      String kind = 'passphrase',
      String? keyId});
  Future<Map<String, dynamic>?> getKeys(Uri base, String token,
      {String kind = 'passphrase'});

  /// 服务器是否支持双信封（2026-10-20 恢复码批）。旧 server 无此能力：
  /// 绝不能向其 POST kind=recovery——旧实现忽略未知字段会覆盖口令信封。
  Future<bool> supportsRecoveryKinds(Uri base, String token);
  Future<({int applied, int skipped})> pushCipherRows(
      Uri base, String token, List<Map<String, Object?>> rows,
      {String? keyId});
  Future<List<Map<String, Object?>>> pullCipherRows(Uri base, String token, String? since,
      {List<String>? tables});

  /// pull 无变化快速路径（2026-10-29 B6）：可见行指纹（行数/字节/最大时间）。
  /// 默认实现=旧 server 语义（抛 404 异常，调用方回落全量 pull）——测试
  /// 假客户端无需逐个补；真实客户端与需要模拟的假客户端覆写。
  Future<({int rows, int bytes, String? maxUpdatedAt})> pullDigest(
      Uri base, String token, {List<String>? tables}) {
    throw SyncApiException('旧服务器无 digest 路由', status: 404);
  }

  /// L1 表名迁移（2026-10-15）：本人（groupId=null）或指定组的存量真名行
  /// 批量改名 token。返回改名行数（0=幂等 no-op）。
  Future<int> renameTables(Uri base, String token,
      {String? groupId, required Map<String, String> renames});

  /// 推送照片密文 blob（content-addressed：hash=SHA256(信封字节)）；
  /// [groupId] 非空=组共享照片（成员可见）
  Future<({int applied, int skipped})> blobsPush(Uri base, String token,
      List<({String hash, String payload})> blobs, {String? groupId});

  /// 查询云端持有情况（found/missing 哈希清单）
  Future<({List<String> found, List<String> missing})> blobsQuery(
      Uri base, String token, List<String> hashes, {String? groupId});

  /// 批量取回 blob 密文（≤20/次；缺失的 hash 不出现在结果）
  Future<List<({String hash, String payload})>> blobsGet(
      Uri base, String token, List<String> hashes, {String? groupId});

  /// 删除 blob（审查 CR-A2-013）：删除事件驱动——本地删除照片过宽限期后
  /// 调用；[groupId] 非空=组共享（需 readwrite 成员）；幂等，返回实际删除数
  Future<int> blobsDelete(Uri base, String token, List<String> hashes,
      {String? groupId});
}

/// 家庭共享组 API（批3，契约见 server/src/modules/ledger/groups.ts）。
/// 返回原始 JSON map（解析成领域类型由 GroupService 负责）。
abstract class GroupApiClient {
  /// 当前用户标识（旧 server 无 /whoami 时 null）
  Future<String?> whoami(Uri base, String token);
  /// 上传自己的身份公钥（V2a）
  Future<void> putPublicKey(Uri base, String token, String publicKey);
  /// 本组成员公钥映射（userId→pubkey；轮换用）
  Future<Map<String, String>> memberKeys(Uri base, String token, String groupId);
  /// GDEK 轮换（V2a）：写各成员信封 + 版本递增
  Future<void> rotate(Uri base, String token, String groupId, int version,
      List<({String userId, String wrappedGdek})> envelopes);
  Future<List<Map<String, dynamic>>> listGroups(Uri base, String token);
  Future<Map<String, dynamic>> createGroup(Uri base, String token, String name);
  Future<List<Map<String, dynamic>>> listMembers(Uri base, String token, String groupId);
  /// 组内密文 profile（账号体系批 2026-10-16）：本人行 enc_profile（GDEK
  /// 密文串；server 透传零解密）
  Future<void> putMyGroupProfile(Uri base, String token, String groupId, String encProfile);
  Future<Map<String, dynamic>> createInvite(Uri base, String token, String groupId,
      {required String code, required String role, String? wrappedGdek, int? uses, int? days});
  Future<Map<String, dynamic>> joinGroup(Uri base, String token, String code);
  Future<List<Map<String, dynamic>>> listInvites(Uri base, String token, String groupId);
  Future<void> putGroupEnvelope(Uri base, String token, String groupId, String wrappedGdek);
  Future<Map<String, dynamic>?> getGroupEnvelope(Uri base, String token, String groupId);
  Future<void> updateMemberRole(
      Uri base, String token, String groupId, String userId, String role);
  Future<void> setJoinOpen(Uri base, String token, String groupId, bool open);
  Future<void> removeMember(Uri base, String token, String groupId, String userId);
  Future<void> deleteGroup(Uri base, String token, String groupId);
  Future<void> revokeInvite(Uri base, String token, String groupId, String code);
}

class SyncHttpClient implements E2eeApiClient, GroupApiClient {
  SyncHttpClient([http.Client? client]) : _client = client ?? http.Client();

  final http.Client _client;

  /// 释放底层 HTTP 连接池（审查 CR-A2-011：provider 生命周期结束时关闭，
  /// 防热重载/测试反复建实例泄漏；注入 client 的调用方自行负责）。
  void close() => _client.close();

  static const _timeout = Duration(seconds: 20);

  Future<http.Response> _send(Future<http.Response> Function() f,
      {Duration? timeout}) async {
    try {
      return await f().timeout(timeout ?? _timeout);
    } on SyncApiException {
      rethrow;
    } catch (e) {
      // 2026-12-08 债1：code 化（原裸中文 message——13 语言缺失；UI 按
      // messageCode 映射 errNetUnreachable（12-05 批已有键）
      throw SyncApiException('网络错误（服务器不可达或超时）',
          status: null, code: 'netUnreachable');
    }
  }

  /// 非 200 统一转 SyncApiException；401/301 专门提示；其他错误尽力解出 {error:{message}}
  Future<http.Response> _checked(Future<http.Response> Function() f, String what,
      {Duration? timeout}) async {
    final res = await _send(f, timeout: timeout);
    if (res.statusCode != 200) {
      var detail = '$what（HTTP ${res.statusCode}）';
      String? codeFromBody;
      if (res.statusCode == 401) {
        detail = 'Token 不匹配（401）';
      } else if (res.statusCode == 301 || res.statusCode == 302 || res.statusCode == 308) {
        // 常见根因：地址填了 http://，被服务器永久重定向到 https（POST 不自动跟随）
        final loc = res.headers['location'] ?? '';
        detail = '服务器重定向（HTTP ${res.statusCode}）——请把服务器地址改成 https:// '
            '开头${loc.isEmpty ? '' : '（目标：$loc）'}';
      } else {
        try {
          final j = jsonDecode(utf8.decode(res.bodyBytes));
          if (j is Map && j['error'] is Map) {
            detail = (j['error'] as Map)['message'] as String? ?? detail;
            codeFromBody = (j['error'] as Map)['code'] as String?;
          }
        } catch (_) {}
      }
      throw SyncApiException(detail,
          status: res.statusCode, code: codeFromBody);
    }
    return res;
  }

  /// 非 200 → 解 server `{error:{message,code}}` 抛 SyncApiException（code
  /// 透传——SESSION_REVOKED 等专用分支依赖它；2026-10-27 远程擦除批）。
  /// 直抛点（getKeys/getGroupEnvelope）必须走这里，勿裸拼 message。
  Never _throwApi(http.Response res, String what) {
    var detail = '$what（HTTP ${res.statusCode}）';
    String? code;
    try {
      final j = jsonDecode(utf8.decode(res.bodyBytes));
      if (j is Map && j['error'] is Map) {
        detail = (j['error'] as Map)['message'] as String? ?? detail;
        code = (j['error'] as Map)['code'] as String?;
      }
    } catch (_) {}
    throw SyncApiException(detail, status: res.statusCode, code: code);
  }

  Uri _url(Uri base, String path) => base.replace(path: path);

  Map<String, String> _headers(String token) => {
        'x-sync-token': token,
        'content-type': 'application/json',
        // 应急包 E1 契约（2026-10-03）：前台同步标记——server 侧封存态（接管后）
        // 见此头即解封（拍板⑧活动即解封）。本 App 全部同步均为前台触发
        // （生命周期/切页/驻留定时器皆 _appActive 门控）＝用户在场信号；
        // 未来若接 OS 级后台同步通道，该通道**不得**带此头。
        'x-user-present': '1',
      };

  Map<String, String> _noBodyHeaders(String token) => {
        'x-sync-token': token,
        'x-user-present': '1',
      };

  /// 无 body 请求（DELETE）——不能带 content-type: application/json
  /// （Fastify 对空 JSON body 直接 400，2026-09-14 批1 实锚）
  /// 注：DELETE 同样是前台触发，x-user-present 语义同上。

  List<Map<String, Object?>> _rows(Map<String, dynamic> body, String key) {
    final list = body[key];
    if (list == null) return const [];
    if (list is! List) throw SyncApiException('响应格式错误：$key 不是数组');
    return list.map((e) => Map<String, Object?>.from(e as Map)).toList();
  }

  // ---------- E2EE 契约 v4 ----------

  @override
  Future<void> putKeys(Uri base, String token,
      {required String wrappedDek,
      required String salt,
      required String kdfParams,
      String kind = 'passphrase',
      String? keyId}) async {
    await _checked(
      () => _client.post(
        _url(base, '/e2ee/keys'),
        headers: _headers(token),
        body: jsonEncode({
          'wrapped_dek': wrappedDek,
          'salt': salt,
          'kdf_params': kdfParams,
          // 缺省 passphrase 不发送（旧 server 零变化）；recovery 显式带
          if (kind != 'passphrase') 'kind': kind,
          'key_id': ?keyId,
        }),
      ),
      '密钥信封上传失败',
    );
  }

  @override
  Future<Map<String, dynamic>?> getKeys(Uri base, String token,
      {String kind = 'passphrase'}) async {
    // 2026-10-21 实锚：不能用 base.replace(path: '/e2ee/keys?kind=...')——
    // path 参数会把 ? 编码成 %3F，生产实际请求 /e2ee/keys%3Fkind=recovery
    // 404，恢复码永远补拉不到。query 必须走 queryParameters。
    final uri = _url(base, '/e2ee/keys').replace(
        queryParameters: kind == 'passphrase' ? null : {'kind': kind});
    final res = await _send(() => _client
        .get(uri, headers: _headers(token))
        .timeout(_timeout));
    if (res.statusCode == 404) return null;
    if (res.statusCode != 200) {
      _throwApi(res, '密钥信封查询失败'); // code 透传（SESSION_REVOKED 等）
    }
    return jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
  }

  @override
  Future<bool> supportsRecoveryKinds(Uri base, String token) async {
    try {
      final res = await _send(() => _client
          .get(_url(base, '/e2ee/status'), headers: _headers(token))
          .timeout(_timeout));
      if (res.statusCode != 200) return false;
      final body = jsonDecode(utf8.decode(res.bodyBytes));
      final kinds = (body as Map<String, dynamic>)['key_envelope_kinds'];
      return kinds is List && kinds.contains('recovery');
    } catch (_) {
      return false;
    }
  }

  @override
  Future<({int applied, int skipped})> pushCipherRows(
      Uri base, String token, List<Map<String, Object?>> rows,
      {String? keyId}) async {
    final res = await _checked(
      () => _client.post(
        _url(base, '/e2ee/push'),
        headers: _headers(token),
        body: jsonEncode({
          'rows': rows,
          'key_id': ?keyId,
        }),
      ),
      '密文推送失败',
    );
    final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    return (
      applied: (body['applied'] as num).toInt(),
      skipped: (body['skipped'] as num).toInt()
    );
  }

  @override
  Future<List<Map<String, Object?>>> pullCipherRows(Uri base, String token, String? since,
      {List<String>? tables}) async {
    final res = await _checked(
      () => _client.post(
        _url(base, '/e2ee/pull'),
        headers: _headers(token),
        body: jsonEncode({
          'since': ?since,
          'tables': ?tables,
        }),
      ),
      '密文拉取失败',
    );
    final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    return _rows(body, 'rows');
  }

  @override
  Future<({int rows, int bytes, String? maxUpdatedAt})> pullDigest(
      Uri base, String token, {List<String>? tables}) async {
    final res = await _checked(
      () => _client.post(
        _url(base, '/e2ee/pull/digest'),
        headers: _headers(token),
        body: jsonEncode({'tables': ?tables}),
      ),
      '密文指纹获取失败',
    );
    final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final m = body['max_updated_at'];
    return (
      rows: (body['rows'] as num).toInt(),
      bytes: (body['bytes'] as num).toInt(),
      maxUpdatedAt: m is String ? m : null,
    );
  }

  @override
  Future<int> renameTables(Uri base, String token,
      {String? groupId, required Map<String, String> renames}) async {
    final res = await _checked(
      () => _client.post(
        _url(base, '/e2ee/tables/rename'),
        headers: _headers(token),
        body: jsonEncode({
          'group_id': ?groupId,
          'renames': [
            for (final e in renames.entries) {'from': e.key, 'to': e.value},
          ],
        }),
      ),
      '表名迁移失败',
    );
    final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    return (body['renamed'] as num? ?? 0).toInt();
  }

  // ---------- 附件通道（/e2ee/blobs/*，2026-09-08） ----------

  /// blob 大图传输慢于行同步：专用长超时（config kPhotoBlobHttpTimeoutSec）
  Duration get _blobTimeout =>
      Duration(seconds: photoBlobHttpTimeoutSec());

  @override
  Future<({int applied, int skipped})> blobsPush(Uri base, String token,
      List<({String hash, String payload})> blobs, {String? groupId}) async {
    final res = await _checked(
      () => _client.post(
        _url(base, '/e2ee/blobs/push'),
        headers: _headers(token),
        body: jsonEncode({
          'blobs': [
            for (final b in blobs) {'hash': b.hash, 'payload': b.payload},
          ],
          'group_id': ?groupId,
        }),
      ),
      '照片推送失败',
      timeout: _blobTimeout,
    );
    final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    return (
      applied: (body['applied'] as num).toInt(),
      skipped: (body['skipped'] as num).toInt(),
    );
  }

  @override
  Future<({List<String> found, List<String> missing})> blobsQuery(
      Uri base, String token, List<String> hashes, {String? groupId}) async {
    final res = await _checked(
      () => _client.post(
        _url(base, '/e2ee/blobs/query'),
        headers: _headers(token),
        body: jsonEncode({'hashes': hashes, 'group_id': ?groupId}),
      ),
      '照片查询失败',
      timeout: _blobTimeout,
    );
    final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    List<String> strs(String key) => [
          for (final h in (body[key] as List)) h as String,
        ];
    return (found: strs('found'), missing: strs('missing'));
  }

  @override
  Future<List<({String hash, String payload})>> blobsGet(
      Uri base, String token, List<String> hashes, {String? groupId}) async {
    final res = await _checked(
      () => _client.post(
        _url(base, '/e2ee/blobs/get'),
        headers: _headers(token),
        body: jsonEncode({'hashes': hashes, 'group_id': ?groupId}),
      ),
      '照片拉取失败',
      timeout: _blobTimeout,
    );
    final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    return [
      for (final b in (body['blobs'] as List))
        (
          hash: (b as Map<String, dynamic>)['hash'] as String,
          payload: b['payload'] as String,
        ),
    ];
  }

  @override
  Future<int> blobsDelete(Uri base, String token, List<String> hashes,
      {String? groupId}) async {
    final res = await _checked(
      () => _client.post(
        _url(base, '/e2ee/blobs/delete'),
        headers: _headers(token),
        body: jsonEncode({'hashes': hashes, 'group_id': ?groupId}),
      ),
      '照片删除失败',
      timeout: _blobTimeout,
    );
    final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    return (body['deleted'] as num).toInt();
  }

  // ---------- 家庭共享组（批3，/groups/*） ----------

  Map<String, dynamic> _json(http.Response res) =>
      jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;

  @override
  Future<String?> whoami(Uri base, String token) async {
    final res = await _send(() => _client
        .get(_url(base, '/whoami'), headers: _headers(token))
        .timeout(_timeout));
    if (res.statusCode != 200) return null;
    return _json(res)['user_id'] as String?;
  }

  @override
  Future<void> putPublicKey(Uri base, String token, String publicKey) async {
    await _checked(
        () => _client.put(_url(base, '/keys/public'),
            headers: _headers(token), body: jsonEncode({'public_key': publicKey})),
        '身份公钥上传失败');
  }

  @override
  Future<Map<String, String>> memberKeys(Uri base, String token, String groupId) async {
    final res = await _checked(
        () => _client.get(_url(base, '/groups/${Uri.encodeComponent(groupId)}/member-keys'), headers: _headers(token)),
        '成员公钥获取失败');
    final out = <String, String>{};
    for (final k in (_json(res)['keys'] as List)) {
      final m = k as Map;
      out[m['user_id'] as String] = m['public_key'] as String;
    }
    return out;
  }

  @override
  Future<List<Map<String, dynamic>>> listGroups(Uri base, String token) async {
    final res = await _checked(
        () => _client.get(_url(base, '/groups'), headers: _headers(token)), '组列表获取失败');
    return [
      for (final g in (_json(res)['groups'] as List))
        Map<String, dynamic>.from(g as Map),
    ];
  }

  @override
  Future<void> rotate(Uri base, String token, String groupId, int version,
      List<({String userId, String wrappedGdek})> envelopes) async {
    await _checked(
        () => _client.post(_url(base, '/groups/${Uri.encodeComponent(groupId)}/rotate'),
            headers: _headers(token),
            body: jsonEncode({
              'version': version,
              'envelopes': [
                for (final e in envelopes)
                  {'user_id': e.userId, 'wrapped_gdek': e.wrappedGdek},
              ],
            })),
        '密钥轮换失败');
  }

  @override
  Future<Map<String, dynamic>> createGroup(Uri base, String token, String name) async {
    final res = await _checked(
        () => _client.post(_url(base, '/groups'),
            headers: _headers(token), body: jsonEncode({'name': name})),
        '创建家庭组失败');
    return _json(res);
  }

  @override
  Future<List<Map<String, dynamic>>> listMembers(
      Uri base, String token, String groupId) async {
    final res = await _checked(
        () => _client.get(_url(base, '/groups/${Uri.encodeComponent(groupId)}/members'), headers: _headers(token)),
        '成员列表获取失败');
    return [
      for (final m in (_json(res)['members'] as List))
        Map<String, dynamic>.from(m as Map),
    ];
  }

  @override
  Future<void> putMyGroupProfile(
      Uri base, String token, String groupId, String encProfile) async {
    await _checked(
        () => _client.put(_url(base, '/groups/${Uri.encodeComponent(groupId)}/me/profile'),
            headers: {
              ..._headers(token),
              'content-type': 'application/octet-stream',
            },
            body: encProfile),
        '组内资料更新失败');
  }

  @override
  Future<Map<String, dynamic>> createInvite(Uri base, String token, String groupId,
      {required String code,
      required String role,
      String? wrappedGdek,
      int? uses,
      int? days}) async {
    final res = await _checked(
        () => _client.post(_url(base, '/groups/${Uri.encodeComponent(groupId)}/invites'),
            headers: _headers(token),
            body: jsonEncode({
              'code': code,
              'role': role,
              'wrapped_gdek': ?wrappedGdek,
              'uses': ?uses,
              'days': ?days,
            })),
        '创建邀请失败');
    return _json(res);
  }

  @override
  Future<Map<String, dynamic>> joinGroup(Uri base, String token, String code) async {
    final res = await _checked(
        () => _client.post(_url(base, '/groups/join'),
            headers: _headers(token), body: jsonEncode({'code': code})),
        '加入家庭组失败');
    return _json(res);
  }

  @override
  Future<void> putGroupEnvelope(
      Uri base, String token, String groupId, String wrappedGdek) async {
    await _checked(
        () => _client.put(_url(base, '/groups/${Uri.encodeComponent(groupId)}/envelope'),
            headers: _headers(token), body: jsonEncode({'wrapped_gdek': wrappedGdek})),
        '组密钥信封上传失败');
  }

  @override
  Future<List<Map<String, dynamic>>> listInvites(
      Uri base, String token, String groupId) async {
    final res = await _checked(
        () => _client.get(_url(base, '/groups/${Uri.encodeComponent(groupId)}/invites'), headers: _headers(token)),
        '邀请列表获取失败');
    return [
      for (final e in (_json(res)['invites'] as List))
        Map<String, dynamic>.from(e as Map),
    ];
  }

  @override
  Future<Map<String, dynamic>?> getGroupEnvelope(
      Uri base, String token, String groupId) async {
    final res = await _send(() => _client
        .get(_url(base, '/groups/${Uri.encodeComponent(groupId)}/envelope'), headers: _headers(token))
        .timeout(_timeout));
    if (res.statusCode == 404) return null;
    if (res.statusCode != 200) {
      _throwApi(res, '组密钥信封查询失败'); // code 透传
    }
    return _json(res);
  }

  @override
  Future<void> updateMemberRole(
      Uri base, String token, String groupId, String userId, String role) async {
    await _checked(
        () => _client.patch(_url(base, '/groups/${Uri.encodeComponent(groupId)}/members/${Uri.encodeComponent(userId)}'),
            headers: _headers(token), body: jsonEncode({'role': role})),
        '成员角色更新失败');
  }

  @override
  Future<void> removeMember(
      Uri base, String token, String groupId, String userId) async {
    await _checked(
        () => _client.delete(_url(base, '/groups/${Uri.encodeComponent(groupId)}/members/${Uri.encodeComponent(userId)}'),
            headers: _noBodyHeaders(token)),
        '移除成员失败');
  }

  @override
  Future<void> deleteGroup(Uri base, String token, String groupId) async {
    await _checked(
        () => _client.delete(_url(base, '/groups/$groupId'), headers: _noBodyHeaders(token)),
        '解散家庭组失败');
  }

  @override
  Future<void> setJoinOpen(
      Uri base, String token, String groupId, bool open) async {
    await _checked(
        () => _client.patch(_url(base, '/groups/$groupId/join-open'),
            headers: _headers(token), body: jsonEncode({'open': open})),
        '设置加入开关失败');
  }

  @override
  Future<void> revokeInvite(Uri base, String token, String groupId, String code) async {
    await _checked(
        () => _client.delete(_url(base, '/groups/${Uri.encodeComponent(groupId)}/invites/${Uri.encodeComponent(code)}'),
            headers: _noBodyHeaders(token)),
        '吊销邀请失败');
  }
}
