import 'package:abscondix/core/errors.dart' show AppException;
import 'package:abscondix/core/crypto/group_key.dart';
import 'package:abscondix/core/crypto/key_vault.dart';
import 'package:abscondix/core/crypto/master_key.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/groups/group_key_store.dart';
import 'package:abscondix/features/groups/group_service.dart';
import 'package:abscondix/features/sync/meta_keys.dart';
import 'package:abscondix/features/sync/sync_client.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'group_fakes.dart';

/// 批3 家庭共享组服务：组 CRUD + 邀请（GDEK 随码）+ 加入（解出重裹）。
/// 用假 GroupApiClient + 共享状态，验证两端 GDEK 信封交换闭合（同 GDEK）。

/// 本地信封上传必失败的假客户端（CR-B1-007 半成功路径）
class _EnvelopeFailApi extends FakeGroupApi {
  _EnvelopeFailApi(super.state, super.userId);

  @override
  Future<void> putGroupEnvelope(
      Uri base, String token, String groupId, String wrappedGdek) async {
    throw SyncApiException('网络中断');
  }
}

MasterKeyService _svc() => MasterKeyService(
      MemoryKeyVault(),
      argon2Memory: 16 * 1024,
      argon2Iters: 1,
      argon2Par: 1,
    );

void main() {
  late AppDb db;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
    await db.setMeta(kMetaBaseUrl, 'http://127.0.0.1:8787');
    await db.setMeta(kMetaToken, 'tok');
  });

  tearDown(() async => db.close());

  test('创建组：生成并上传自己的组信封；gdekFor 可解出 64hex', () async {
    final state = GroupApiState();
    final mk = _svc();
    await mk.setup('passphrase-123');
    final svc = GroupService(db, mk, client: FakeGroupApi(state, 'u_A'));

    final g = await svc.createGroup('家庭');
    expect(g.groupId, 'g_test01');
    expect(g.canWrite, isTrue);
    // 信封已上传且可解出合法 GDEK
    expect(state.envelopes['g_test01']!['u_A'], isNotNull);
    final gdek = await svc.gdekFor('g_test01');
    expect(RegExp(r'^[0-9a-f]{64}$').hasMatch(gdek), isTrue);
  });

  test('邀请→加入：两端 GDEK 一致（邀请码信封闭合）', () async {
    final state = GroupApiState();
    final mkA = _svc();
    await mkA.setup('passphrase-AAA');
    final svcA = GroupService(db, mkA, client: FakeGroupApi(state, 'u_A'));
    await svcA.createGroup('家庭');
    final gdekA = await svcA.gdekFor('g_test01');

    final inv = await svcA.createInvite('g_test01', role: 'readwrite');
    expect(inv.code.length, 12);
    // 有效邀请列表可见（邀请管理用）
    final listed = await svcA.listInvites('g_test01');
    expect(listed.single.code, inv.code);
    expect(listed.single.maxUses, 1);
    // 服务端存的是邀请码裹的密文（不含明文 GDEK）
    final wrapped = state.invites[inv.code]!['wrapped_gdek'] as String;
    expect(wrapped.contains(gdekA), isFalse);

    // 被邀请人：加入 → 解出 GDEK → 用自己 DEK 重裹上传
    final mkB = _svc();
    await mkB.setup('passphrase-BBB');
    final svcB = GroupService(db, mkB, client: FakeGroupApi(state, 'u_B'));
    final joined = await svcB.joinGroup(inv.code);
    expect(joined.groupId, 'g_test01');
    final gdekB = await svcB.gdekFor('g_test01');
    expect(gdekB, gdekA, reason: '两端解出同一 GDEK');
    expect(state.envelopes['g_test01']!['u_B'], isNotNull);

    // 成员列表：B 视角 isMe
    final members = await svcB.listMembers('g_test01');
    expect(members.length, 2);
    expect(members.firstWhere((m) => m.userId == 'u_B').isMe, isTrue);
  });

  test('GDEK 轮换：为成员裹新 GDEK → 版本递增 + 本机密钥切换', () async {
    final state = GroupApiState();
    final mk = _svc();
    await mk.setup('passphrase-123');
    final ks = GroupKeyStore(MemoryKeyVault());
    final svc =
        GroupService(db, mk, client: FakeGroupApi(state, 'u_A'), keyStore: ks);
    final g = await svc.createGroup('家庭');
    expect(await ks.versionOf(g.groupId), 1);
    final gdek1 = await svc.gdekFor(g.groupId);

    // 另一成员公钥（合法 64 hex）
    state.publicKeys['u_B'] = List.generate(32, (_) => 'ab').join();

    await svc.rotateGroup(g.groupId);
    expect(state.keyVersions[g.groupId], 2, reason: '服务端版本递增');
    expect(await ks.versionOf(g.groupId), 2, reason: '本机缓存版本跟随');
    final gdek2 = await svc.gdekFor(g.groupId, version: 2);
    expect(gdek2, isNot(gdek1), reason: '轮换后为本机信封写入新 GDEK');
    // 新信封仍是合法 ECIES（可再解）
    expect(gdek2.length, 64);
  });

  test('join 以服务端 key_version 落库（CR-B1-002：轮换后加入不再标记旧版）', () async {
    final state = GroupApiState();
    final mkA = _svc();
    await mkA.setup('passphrase-AAA');
    final svcA = GroupService(db, mkA, client: FakeGroupApi(state, 'u_A'));
    await svcA.createGroup('家庭');
    final inv = await svcA.createInvite('g_test01', role: 'readwrite');

    // 服务端已轮换到 v2（邀请码为轮换前创建、尚未吊销的旧码——竞态兜底语义）
    state.keyVersions['g_test01'] = 2;

    final mkB = _svc();
    await mkB.setup('passphrase-BBB');
    final ksB = GroupKeyStore(MemoryKeyVault());
    final svcB =
        GroupService(db, mkB, client: FakeGroupApi(state, 'u_B'), keyStore: ksB);
    await svcB.joinGroup(inv.code);
    expect(await ksB.versionOf('g_test01'), 2,
        reason: '硬编码 version:1 会把旧钥标记为最新版 → 新版重封行全部解不开');
  });

  test('CR-B1-004/009 轮换覆盖校验 + 成员可解出同一新 GDEK', () async {
    final state = GroupApiState();
    final mkA = _svc();
    await mkA.setup('passphrase-AAA');
    final svcA = GroupService(db, mkA, client: FakeGroupApi(state, 'u_A'));
    await svcA.createGroup('家庭');
    // 真实第二成员：真身份公钥 + 成员行
    final mkB = _svc();
    await mkB.setup('passphrase-BBB');
    final idB = await mkB.requireIdentity();
    state.publicKeys['u_B'] = await idB.publicKeyHex();
    state.members['g_test01']!
        .add({'user_id': 'u_B', 'display_name': 'B', 'role': 'readwrite'});

    // 缺公钥成员 → 轮换中止（CR-B1-004）
    state.members['g_test01']!
        .add({'user_id': 'u_C', 'display_name': 'C', 'role': 'readwrite'});
    await expectLater(
        svcA.rotateGroup('g_test01'),
        throwsA(isA<GroupKeyException>()
            .having((e) => e.code, 'code', 'gk_rotate_members_missing')));
    state.members['g_test01']!.removeWhere((m) => m['user_id'] == 'u_C');

    // 全覆盖 → 轮换成功；B 用自身私钥可解出同一新 GDEK（CR-B1-009 证伪力）
    await svcA.rotateGroup('g_test01');
    final gdek2 = await svcA.gdekFor('g_test01', version: 2);
    final wrappedB = state.envelopes['g_test01']!['u_B']!;
    expect(await idB.unwrapGdek(wrappedB), gdek2,
        reason: '成员私钥解出新 GDEK 必须与轮换者一致（旧测试只断言长度=不可证伪）');
  });

  test('CR-B1-007 加入半成功显式报错：缺信封 / 本地失败', () async {
    final mk = _svc();
    await mk.setup('passphrase-123');
    // ① 邀请缺密钥信封：入组已发生也不得静默 return
    final state = GroupApiState();
    state.invites['NOENVABCD23'] = {
      'group_id': 'g_x',
      'role': 'readwrite',
      'wrapped_gdek': null,
    };
    final svc = GroupService(db, mk, client: FakeGroupApi(state, 'u_A'));
    await expectLater(
        svc.joinGroup('NOENVABCD23'),
        throwsA(isA<GroupKeyException>()
            .having((e) => e.code, 'code', 'gk_invite_no_envelope')));

    // ② 本地信封上传失败 → 明确「已入组但密钥未就绪」
    final state2 = GroupApiState();
    final svcA = GroupService(db, mk, client: FakeGroupApi(state2, 'u_A'));
    await svcA.createGroup('家庭');
    final inv = await svcA.createInvite('g_test01');
    final svcB = GroupService(db, mk, client: _EnvelopeFailApi(state2, 'u_B'));
    await expectLater(
        svcB.joinGroup(inv.code),
        throwsA(isA<GroupKeyException>()
            .having((e) => e.code, 'code', 'gk_join_keys_pending')));
  });

  test('listGroups 解析；未配置服务器 → 明确报错', () async {
    final state = GroupApiState();
    final mk = _svc();
    await mk.setup('passphrase-123');
    final svc = GroupService(db, mk, client: FakeGroupApi(state, 'u_A'));
    await svc.createGroup('家庭');
    final groups = await svc.listGroups();
    expect(groups.single.name, '家庭');

    final db2 = AppDb.test(NativeDatabase.memory());
    final svc2 = GroupService(db2, mk, client: FakeGroupApi(state, 'u_A'));
    expect(() => svc2.listGroups(), throwsA(isA<AppException>()));
    await db2.close();
  });
}
