/// 共享/取消共享一致性回归（2026-10-01 验收后批彻查）。
///
/// 真机实锚：A（组主）可取消共享上衣、无法取消共享鞋子——数据层两件
/// 最终都出组（B 端先后消失），A 端树状态与数据不一致。本组钉死
/// 「取消共享」的全链不变量：**要么完整成功，要么完整不动**——
/// T1 用户主路径 / T2 上级覆盖下的单条取消（语义洞）/ T3 容器级 /
/// T4 域级 / T5 分类 GC 边界 / T6 组密钥缺失（fail-fast 探针）/ T7 多组。
library;

import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/crypto/key_vault.dart';
import 'package:abscondix/core/crypto/master_key.dart';
import 'package:abscondix/core/errors.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/share_scope.dart';
import 'package:abscondix/features/groups/group_key_store.dart';
import 'package:abscondix/features/groups/group_service.dart';
import 'package:abscondix/features/groups/group_sharing_service.dart';
import 'package:abscondix/features/groups/share_tree_logic.dart';
import 'package:abscondix/features/sync/meta_keys.dart';

const _gdekHex = 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa'; // 64 hex=32B

void main() {
  late AppDb db;
  late GroupKeyStore ks;
  late GroupSharingService svc;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
    final vault = MemoryKeyVault();
    ks = GroupKeyStore(vault);
    await ks.put('g_1', _gdekHex);
    await ks.put('g_2', _gdekHex);
    final groups = GroupService(
        db, MasterKeyService(vault, argon2Memory: 16 * 1024, argon2Iters: 1, argon2Par: 1),
        keyStore: ks);
    svc = GroupSharingService(db, groups, ks);

    await db.rs.put('item_categories', {
      'uuid': 'cat_clothes', 'owner_id': 'me',
      'created_at': '2026-09-01T00:00:00.000000Z',
      'updated_at': '2026-09-01T00:00:00.000000Z',
      'deleted': false, 'name': '衣物鞋帽', 'parent_uuid': null,
    });
    for (final (u, n) in [('it_shoe', '鞋子'), ('it_top', '上衣')]) {
      await db.rs.put('items', {
        'uuid': u, 'owner_id': 'me',
        'created_at': '2026-09-02T00:00:00.000000Z',
        'updated_at': '2026-09-02T00:00:00.000000Z',
        'deleted': false, 'name': n,
        'category_uuid': 'cat_clothes', 'status': 'owned',
      });
    }
  });

  tearDown(() async {
    await db.close();
  });

  Future<String?> stampOf(String table, String uuid) async =>
      (await db.rs.byUuid(table, uuid))?['group_id'] as String?;

  Future<List<ShareScopeEntry>> scopesOf(String g) async =>
      (await loadScopes(db.rs)).where((s) => s.group == g).toList();

  Future<int> tombstones() async {
    final raw = await db.getMeta(kMetaGroupTombstones);
    if (raw == null || raw.isEmpty) return 0;
    return (jsonDecode(raw) as List).length;
  }

  test('T1 用户主路径：两条单条共享 → 取消一条，全链一致', () async {
    await svc.shareItem('it_shoe', 'g_1');
    await svc.shareItem('it_top', 'g_1');
    expect(await stampOf('items', 'it_shoe'), 'g_1');
    expect((await scopesOf('g_1')).length, 2, reason: '两条行级 scope');
    final base = await tombstones();

    await svc.unshareItem('it_shoe', group: 'g_1');

    expect(await stampOf('items', 'it_shoe'), isNull, reason: '鞋子 stamp 移除');
    expect(await stampOf('items', 'it_top'), 'g_1', reason: '上衣不受影响');
    expect(
        (await scopesOf('g_1'))
            .where((s) => s.level == kScopeLevelRow && s.ref == 'it_shoe'),
        isEmpty,
        reason: '鞋子行级 scope 已删');
    expect(await tombstones(), base + 1, reason: '鞋子墓碑入队（B 端据此移除）');
  });

  test('T2 语义洞：容器共享覆盖中取消单条——必须拒绝（数据出组但意图仍覆盖=闪烁源）',
      () async {
    await svc.shareItemCategory('cat_clothes', 'g_1');
    expect(await stampOf('items', 'it_shoe'), 'g_1');

    // 上级（容器）scope 仍在时取消单条：旧行为=行出组+墓碑，但容器 scope
    // 仍覆盖它（未来编辑按钩子重新入组）→ B 端「消失又复活」、A 端树仍
    // 显示已共享（祖先态）——三处互相矛盾。
    expect(() => svc.unshareItem('it_shoe', group: 'g_1'),
        throwsA(isA<GroupShareConflictException>()),
        reason: '上级覆盖中的单条取消必须 fail-fast（与树禁用规则同源）');
    // 且拒绝时不留半状态
    expect(await stampOf('items', 'it_shoe'), 'g_1', reason: 'stamp 原样保留');
    expect((await scopesOf('g_1')).where((s) => s.level == kScopeLevelRow), isEmpty,
        reason: '未产生孤儿行级 scope');
  });

  test('T3 容器共享→取消容器：子树全部出组+scope 清+墓碑', () async {
    await svc.shareItemCategory('cat_clothes', 'g_1');
    final base = await tombstones();
    await svc.unshareItemCategory('cat_clothes', group: 'g_1');
    expect(await stampOf('items', 'it_shoe'), isNull);
    expect(await stampOf('items', 'it_top'), isNull);
    expect(await stampOf('item_categories', 'cat_clothes'), isNull);
    expect(await scopesOf('g_1'), isEmpty);
    expect(await tombstones(), greaterThan(base));
  });

  test('T4 域共享→取消域：全表出组', () async {
    await svc.shareDomain('items', 'g_1');
    expect(await stampOf('items', 'it_shoe'), 'g_1');
    await svc.unshareDomain('items', group: 'g_1');
    expect(await stampOf('items', 'it_shoe'), isNull);
    expect(await stampOf('item_categories', 'cat_clothes'), isNull);
    expect(await scopesOf('g_1'), isEmpty);
  });

  test('T5 分类 GC 边界：仍有共享物品引用时分类保留，最后一个取消后 GC', () async {
    await svc.shareItem('it_shoe', 'g_1');
    await svc.shareItem('it_top', 'g_1');
    expect(await stampOf('item_categories', 'cat_clothes'), 'g_1',
        reason: '结构随行（shareItem 连带分类）');

    await svc.unshareItem('it_shoe', group: 'g_1');
    expect(await stampOf('item_categories', 'cat_clothes'), 'g_1',
        reason: '上衣仍共享——分类被引用不得 GC');

    await svc.unshareItem('it_top', group: 'g_1');
    expect(await stampOf('item_categories', 'cat_clothes'), isNull,
        reason: '最后一个共享物品取消——分类 GC 出组');
  });

  test('T6 组密钥缺失：取消共享必须整体失败（不得留半状态）', () async {
    await svc.shareItem('it_shoe', 'g_1');
    await svc.shareItem('it_top', 'g_1');
    final base = await tombstones();
    await ks.remove('g_1'); // 模拟密钥丢失（换机/清库/轮换事故）

    // 旧行为：scopeRemove 先执行（scope 没了）→ _unshareRow 墓碑封包抛
    // 异常 → stamp 还在 → 树显示已共享（stamp 态）但 scope 已删——重试也
    // 永远失败在墓碑 → 真机「无法取消共享」实锚形态之一。
    expect(() => svc.unshareItem('it_shoe', group: 'g_1'), throwsA(isA<AppException>()),
        reason: '密钥缺失必然失败（墓碑封包需要组密钥）');
    expect((await scopesOf('g_1')).where((s) => s.ref == 'it_shoe'), isNotEmpty,
        reason: 'fail-fast：scope 必须原样保留（不得先删后炸）');
    expect(await stampOf('items', 'it_shoe'), 'g_1', reason: 'stamp 原样');
    expect(await tombstones(), base, reason: '未产出墓碑');
  });

  test('T7 多组：仅移出目标组，另一组归属与墓碑隔离', () async {
    await svc.shareItem('it_shoe', 'g_1');
    await svc.shareItem('it_shoe', 'g_2');
    expect(await stampOf('items', 'it_shoe'), 'g_1,g_2');

    final base1 = await tombstones();
    await svc.unshareItem('it_shoe', group: 'g_1');
    expect(await stampOf('items', 'it_shoe'), 'g_2', reason: '仅移出 g_1');
    expect(await scopesOf('g_1'), isEmpty, reason: 'g_1 的行级 scope 随之删除');
    expect((await scopesOf('g_2')).length, 1, reason: 'g_2 的 scope 不受影响');
    expect(await tombstones(), base1 + 1);
  });

  test('T8 ShareTreeLogic 视角一致：取消成功后树的行态=未共享', () async {
    await svc.shareItem('it_shoe', 'g_1');
    await svc.unshareItem('it_shoe', group: 'g_1');
    final logic = ShareTreeLogic(
        scopes: await scopesOf('g_1'), isOwner: true, myUid: 'u_a');
    expect(
        logic.rowEffective(
            domain: 'items',
            table: 'items',
            rowUuid: 'it_shoe',
            stampCsv: await stampOf('items', 'it_shoe'),
            group: 'g_1',
            ancestorCovered: logic.ancestorCovered('items', 'g_1',
                containerTable: 'item_categories',
                containerRef: 'cat_clothes')),
        isFalse,
        reason: '取消后树必须显示未勾选（真机实锚：显示仍勾=无法取消观感）');
  });

  test('T9 幽灵 scope：未知域/未知健康表在写 scope 前拒绝（审查 B1 P3）', () async {
    await expectLater(
        svc.shareDomain('bogus', 'g_1'), throwsArgumentError);
    await expectLater(
        svc.shareHealthType('bogus_table', 'g_1'), throwsArgumentError);
    expect(await scopesOf('g_1'), isEmpty,
        reason: '未知节点不得留幽灵 scope（旧实现先写 scope 再抛，树显示已勾但零数据）');
  });

  test('T10 软删行不参与批量共享（shareDomain；审查 B1 P3）', () async {
    await db.rs.put('items', {
      'uuid': 'it_deleted', 'owner_id': 'me',
      'created_at': '2026-09-03T00:00:00.000000Z',
      'updated_at': '2026-09-03T00:00:00.000000Z',
      'deleted': true, 'name': '已删物品',
      'category_uuid': 'cat_clothes', 'status': 'owned',
    });
    await svc.shareDomain('items', 'g_1');
    expect(await stampOf('items', 'it_deleted'), isNull,
        reason: '软删行不打标（成员端不应收到已删内容）');
    expect(await stampOf('items', 'it_shoe'), 'g_1', reason: '未删行照常入组');
  });

  test('T11 冲突异常=AppException 错误码：可走统一 l10n 出口（审查 B1 P3）', () async {
    await svc.shareItemCategory('cat_clothes', 'g_1');
    await expectLater(
        svc.unshareItem('it_shoe', group: 'g_1'),
        throwsA(isA<GroupShareConflictException>()
            .having((e) => e.code, 'code', 'share_conflict_ancestor')
            .having((e) => e, '是 AppException（errorMessageOf 首分支可达）',
                isA<AppException>())
            .having((e) => e.message, '兜底文案',
                kErrorMessagesZh['share_conflict_ancestor'])));
    expect(kErrorMessagesZh.containsKey('share_conflict_ancestor'), isTrue,
        reason: '错误码注册表必须有兜底文案（check_error_codes 护栏同源）');
  });
}
