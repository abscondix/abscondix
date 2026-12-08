import 'package:abscondix/core/crypto/group_key.dart';
import 'package:abscondix/core/crypto/key_vault.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/row_store.dart' show RowStore;
import 'package:abscondix/data/seed.dart';
import 'package:abscondix/data/share_scope.dart';
import 'package:abscondix/features/groups/group_key_store.dart';
import 'package:abscondix/features/groups/group_service.dart';
import 'package:abscondix/features/groups/group_sharing_service.dart';
import 'package:abscondix/features/sync/meta_keys.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

/// unify U1a：share_scope 显式配置（树形粒度）+ RowStore.put 写入钩子。
/// 设计：域/容器/行三级显式共享范围。
void main() {
  late AppDb db;
  late GroupKeyStore keyStore;
  late GroupSharingService sharing;
  const gid = 'g_u1a';
  const gid2 = 'g_u1a2';
  const uid = 'u_alice_42';

  Future<void> setup({String? metaUser}) async {
    db = AppDb.test(NativeDatabase.memory());
    await db.masterKey.setup('passphrase-123');
    await seedIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    keyStore = GroupKeyStore(MemoryKeyVault());
    await keyStore.put(gid, GroupKeyService.generateGdekHex());
    await keyStore.put(gid2, GroupKeyService.generateGdekHex());
    sharing = GroupSharingService(db, GroupService(db, db.masterKey), keyStore);
    if (metaUser != null) await db.setMeta(kMetaUserId, metaUser);
  }

  tearDown(() async => db.close());

  test('uuid 确定性：同 key 同 uuid；组不同则不同', () async {
    await setup(); // tearDown 需 db 就绪（纯函数测试不依赖其内容）
    final a1 = ShareScopeEntry.uuidOf('ledger', 'container', 'books', 'b1', gid);
    final a2 = ShareScopeEntry.uuidOf('ledger', 'container', 'books', 'b1', gid);
    final b = ShareScopeEntry.uuidOf('ledger', 'container', 'books', 'b1', gid2);
    expect(a1, a2);
    expect(a1, isNot(b));
    expect(a1.startsWith('ss_'), isTrue);
  });

  test('shareBook 写 scope 配置行（组行+owner 真实化）', () async {
    await setup(metaUser: uid);
    final book = (await db.ledgerDao.defaultBook())!;
    await sharing.shareBook(book.uuid, gid);

    final scopes = await loadScopes(db.rs);
    expect(scopes, hasLength(1));
    expect(scopes.single.domain, 'ledger');
    expect(scopes.single.level, kScopeLevelContainer);
    expect(scopes.single.table, 'books');
    expect(scopes.single.ref, book.uuid);
    expect(scopes.single.group, gid);

    final row = await db.rs.byUuid('share_scope', scopes.single.uuid);
    expect(row!['group_id'], gid, reason: '配置行本身进组（随 GDEK 同步给成员）');
    expect(row['owner_id'], uid, reason: 'owner 真实化（U0 规则在配置行上生效）');
  });

  test('钩子：账本 container scope → 新流水自动入组 + 分类/账户连带', () async {
    await setup(metaUser: uid);
    final book = (await db.ledgerDao.defaultBook())!;
    await sharing.shareBook(book.uuid, gid);
    final cat = (await db.rs.scan('categories')).first;

    final txnId = await db.ledgerDao.insertTransaction(
      bookUuid: book.uuid,
      categoryUuid: cat['uuid'] as String,
      kind: 'expense',
      amount: 9900,
      note: '钩子测试',
      occurredAt: DateTime.parse('2026-09-22T08:00:00Z'),
    );

    final txn = await db.rs.byUuid('transactions', txnId);
    expect(txn!['group_id'], gid, reason: '新流水按配置自动入组');
    final catRow = await db.rs.byUuid('categories', cat['uuid'] as String);
    expect(catRow!['group_id'], gid, reason: '分类随行入组（结构随行）');
  });

  test('钩子：编辑已有组行不抖动（已含组则跳过）', () async {
    await setup(metaUser: uid);
    final book = (await db.ledgerDao.defaultBook())!;
    await sharing.shareBook(book.uuid, gid);
    final cat = (await db.rs.scan('categories')).first;
    final txnId = await db.ledgerDao.insertTransaction(
      bookUuid: book.uuid,
      categoryUuid: cat['uuid'] as String,
      kind: 'expense',
      amount: 100,
      occurredAt: DateTime.parse('2026-09-22T08:00:00Z'),
    );
    final before = await db.rs.byUuid('transactions', txnId);
    final stampedAt = before!['updated_at'] as String;

    // 编辑（备注变更，updated_at 人工固定不动）——钩子应跳过 setGroup
    await db.rs.put('transactions', {
      ...before..remove('group_id'),
      'note': '编辑后',
    });
    final after = await db.rs.byUuid('transactions', txnId);
    expect(after!['group_id'], gid);
    expect(after['updated_at'], stampedAt,
        reason: '钩子未重打组标 → updated_at 未被覆盖');
  });

  test('钩子：items 域 scope → 新物品自动入组；子树 container 同理', () async {
    await setup(metaUser: uid);
    const t = '2026-09-22T09:00:00.000000Z';

    // 域级
    await sharing.shareDomain('items', gid);
    await db.rs.put('items', {
      'uuid': 'it-1',
      'owner_id': 'me',
      'created_at': t,
      'updated_at': t,
      'deleted': false,
      'name': '电饭锅',
      'category_uuid': null,
    });
    expect((await db.rs.byUuid('items', 'it-1'))!['group_id'], gid);

    // 类别子树：父类 scope → 子类下新物品入组
    await db.rs.put('item_categories', {
      'uuid': 'ic-parent',
      'owner_id': 'me',
      'created_at': t,
      'updated_at': t,
      'deleted': false,
      'name': '家电',
      'parent_uuid': null,
    });
    await db.rs.put('item_categories', {
      'uuid': 'ic-child',
      'owner_id': 'me',
      'created_at': t,
      'updated_at': t,
      'deleted': false,
      'name': '厨房家电',
      'parent_uuid': 'ic-parent',
    });
    await sharing.shareItemCategory('ic-parent', gid2);
    await db.rs.put('items', {
      'uuid': 'it-2',
      'owner_id': 'me',
      'created_at': t,
      'updated_at': t,
      'deleted': false,
      'name': '空气炸锅',
      'category_uuid': 'ic-child',
    });
    final it2 = await db.rs.byUuid('items', 'it-2');
    expect(RowStore.splitGroups(it2!['group_id'] as String?),
        containsAll([gid, gid2]),
        reason: '域 scope + 子树 scope 并集');
  });

  test('钩子：health 类型 scope → 新就诊入组；vault 无自动入组', () async {
    await setup(metaUser: uid);
    const t = '2026-09-22T10:00:00.000000Z';
    final scopeUuid =
        ShareScopeEntry.uuidOf('health', kScopeLevelContainer, 'health_visits', null, gid);
    await db.rs.put('share_scope', {
      'uuid': scopeUuid,
      'owner_id': 'me',
      'created_at': t,
      'updated_at': t,
      'deleted': false,
      'domain': 'health',
      'level': kScopeLevelContainer,
      'table': 'health_visits',
      'ref': null,
      'group': gid,
    });
    await db.rs.setGroup('share_scope', scopeUuid, gid, t);

    await db.rs.put('health_visits', {
      'uuid': 'hv-1',
      'owner_id': 'me',
      'created_at': t,
      'updated_at': t,
      'deleted': false,
      'date': '2026-09-22',
    });
    expect((await db.rs.byUuid('health_visits', 'hv-1'))!['group_id'], gid,
        reason: '类型级 scope：该表新行入组');

    await db.rs.put('vault_entries', {
      'uuid': 've-1',
      'owner_id': 'me',
      'created_at': t,
      'updated_at': t,
      'deleted': false,
      'title': '某密码',
      'entry_type': 'password',
    });
    expect((await db.rs.byUuid('vault_entries', 've-1'))!['group_id'], isNull,
        reason: '拍板⑨：保险库无 domain/container 级，新行绝不自动入组');
  });

  test('unshare 软删 scope 行 + 钩子随之失效', () async {
    await setup(metaUser: uid);
    final book = (await db.ledgerDao.defaultBook())!;
    await sharing.shareBook(book.uuid, gid);
    await sharing.unshareBook(book.uuid);

    expect(await loadScopes(db.rs), isEmpty,
        reason: '取消共享=scope 墓碑（行保留 deleted=true 随组同步）');
    final cat = (await db.rs.scan('categories')).first;
    final txnId = await db.ledgerDao.insertTransaction(
      bookUuid: book.uuid,
      categoryUuid: cat['uuid'] as String,
      kind: 'expense',
      amount: 100,
      occurredAt: DateTime.parse('2026-09-22T08:00:00Z'),
    );
    expect((await db.rs.byUuid('transactions', txnId))!['group_id'], isNull,
        reason: 'scope 已删 → 新流水不再入组');
  });

  test('零 scope：put 快速路径不写任何组', () async {
    await setup();
    const t = '2026-09-22T11:00:00.000000Z';
    await db.rs.put('items', {
      'uuid': 'it-solo',
      'owner_id': 'me',
      'created_at': t,
      'updated_at': t,
      'deleted': false,
      'name': '私人物品',
      'category_uuid': null,
    });
    expect((await db.rs.byUuid('items', 'it-solo'))!['group_id'], isNull);
  });

  group('U1b 新粒度', () {
    test('单条流水：结构随行（账本/分类/账户并入）；按组移出保留他组', () async {
      await setup(metaUser: uid);
      final book = (await db.ledgerDao.defaultBook())!;
      final cat = (await db.rs.scan('categories')).first;
      final txnId = await db.ledgerDao.insertTransaction(
        bookUuid: book.uuid,
        categoryUuid: cat['uuid'] as String,
        kind: 'expense',
        amount: 4200,
        note: '单条共享',
        occurredAt: DateTime.parse('2026-09-22T08:00:00Z'),
      );

      // 共享到两组
      await sharing.shareNode(
          domain: 'ledger',
          level: kScopeLevelRow,
          table: 'transactions',
          ref: txnId,
          group: gid);
      await sharing.shareNode(
          domain: 'ledger',
          level: kScopeLevelRow,
          table: 'transactions',
          ref: txnId,
          group: gid2);
      final txn = await db.rs.byUuid('transactions', txnId);
      expect(RowStore.splitGroups(txn!['group_id'] as String?),
          containsAll([gid, gid2]));
      expect((await db.rs.byUuid('books', book.uuid))!['group_id'], isNotNull,
          reason: '账本结构随行');

      // 按组移出（P7）：仅移出 gid，保留 gid2
      await sharing.unshareNode(
          domain: 'ledger',
          level: kScopeLevelRow,
          table: 'transactions',
          ref: txnId,
          group: gid);
      final after = await db.rs.byUuid('transactions', txnId);
      expect(RowStore.splitGroups(after!['group_id'] as String?), [gid2]);
      final scopes = await loadScopes(db.rs);
      expect(
          scopes.where((s) =>
              s.domain == 'ledger' &&
              s.level == kScopeLevelRow &&
              s.ref == txnId),
          hasLength(1),
          reason: '仅剩 gid2 的 scope 行');
      expect(scopes.singleWhere((s) => s.group == gid2), isNotNull);
    });

    test('健康类型共享：该表现有行入组 + 新行钩子入组', () async {
      await setup(metaUser: uid);
      const t = '2026-09-22T12:00:00.000000Z';
      await db.rs.put('health_metrics', {
        'uuid': 'hm-0',
        'owner_id': 'me',
        'created_at': t,
        'updated_at': t,
        'deleted': false,
        'date': '2026-09-21',
      });
      await sharing.shareNode(
          domain: 'health',
          level: kScopeLevelContainer,
          table: 'health_metrics',
          group: gid);
      expect((await db.rs.byUuid('health_metrics', 'hm-0'))!['group_id'], gid,
          reason: '存量行入组');
      await db.rs.put('health_metrics', {
        'uuid': 'hm-1',
        'owner_id': 'me',
        'created_at': t,
        'updated_at': t,
        'deleted': false,
        'date': '2026-09-22',
      });
      expect((await db.rs.byUuid('health_metrics', 'hm-1'))!['group_id'], gid,
          reason: '新行由 put 钩子自动入组');
    });

    test('保险库单条共享：行入组+scope；域级被门面拒绝', () async {
      await setup(metaUser: uid);
      const t = '2026-09-22T12:00:00.000000Z';
      await db.rs.put('vault_entries', {
        'uuid': 've-1',
        'owner_id': 'me',
        'created_at': t,
        'updated_at': t,
        'deleted': false,
        'title': '家门钥匙密码',
        'entry_type': 'password',
      });
      await sharing.shareNode(
          domain: 'vault',
          level: kScopeLevelRow,
          table: 'vault_entries',
          ref: 've-1',
          group: gid);
      expect((await db.rs.byUuid('vault_entries', 've-1'))!['group_id'], gid);
      expect(
          () => sharing.shareNode(
              domain: 'vault',
              level: kScopeLevelDomain,
              group: gid),
          throwsArgumentError,
          reason: '拍板⑨：保险库无域级');
    });

    test('记账全域：books/txns/cats/accs 全部入组', () async {
      await setup(metaUser: uid);
      final book = (await db.ledgerDao.defaultBook())!;
      final cat = (await db.rs.scan('categories')).first;
      await db.ledgerDao.insertTransaction(
        bookUuid: book.uuid,
        categoryUuid: cat['uuid'] as String,
        kind: 'expense',
        amount: 100,
        occurredAt: DateTime.parse('2026-09-22T08:00:00Z'),
      );
      await sharing.shareNode(domain: 'ledger', level: kScopeLevelDomain, group: gid);
      for (final t in ['books', 'transactions', 'categories']) {
        final rows = await db.rs.scan(t);
        expect(rows, isNotEmpty, reason: '$t 有种子数据');
        expect(rows.every((r) => r['group_id'] == gid), isTrue,
            reason: '$t 全部入组');
      }
      // accounts 种子可为空；有行则须全入组
      for (final a in await db.rs.scan('accounts')) {
        expect(a['group_id'], gid, reason: 'accounts 有行则全入组');
      }
    });
  });

  group('二轮验收反馈（2026-09-23）', () {
    test('Bug2：他人的域 scope 不驱动本机新行入组（谁的行谁做主）', () async {
      await setup();
      const t = '2026-09-23T09:00:00.000000Z';

      // A 创建的「日程全域」scope 同步到 B（owner=A）
      final aScope = ShareScopeEntry.uuidOf(
          'schedules', kScopeLevelDomain, null, null, gid);
      await db.rs.put('share_scope', {
        'uuid': aScope,
        'owner_id': 'u_alice_owner',
        'created_at': t,
        'updated_at': t,
        'deleted': false,
        'domain': 'schedules',
        'level': kScopeLevelDomain,
        'table': null,
        'ref': null,
        'group': gid,
      });
      await db.rs.setGroup('share_scope', aScope, gid, t);

      // B（u_bob）新增日程：不自动入组
      await db.setMeta(kMetaUserId, 'u_bob');
      await db.rs.put('schedules', {
        'uuid': 'sch-bob-1',
        'owner_id': 'me',
        'created_at': t,
        'updated_at': t,
        'deleted': false,
        'title': 'B 的私事',
        'date': '2026-09-23',
      });
      expect((await db.rs.byUuid('schedules', 'sch-bob-1'))!['group_id'], isNull,
          reason: 'Bug2 修复：A 的域 scope 不驱动 B 新行入组');

      // 对照：A（u_alice_owner）新增日程 → 自动入组（scope 对创建者生效）
      await db.setMeta(kMetaUserId, 'u_alice_owner');
      await db.rs.put('schedules', {
        'uuid': 'sch-alice-1',
        'owner_id': 'me',
        'created_at': t,
        'updated_at': t,
        'deleted': false,
        'title': 'A 的家事',
        'date': '2026-09-23',
      });
      expect((await db.rs.byUuid('schedules', 'sch-alice-1'))!['group_id'], gid,
          reason: 'A 自己的域 scope 对 A 新行生效');
    });

    test('CR-B1-005 属主分行：两成员对同一域节点共享互不顶替', () async {
      await setup(metaUser: 'u_bob');
      const t = '2026-10-05T09:00:00.000000Z';
      // A 的「日程全域」scope 已随组同步到本机（legacy uuid，owner=A）
      final legacyUuid = ShareScopeEntry.uuidOf(
          'schedules', kScopeLevelDomain, null, null, gid);
      await db.rs.put('share_scope', {
        'uuid': legacyUuid,
        'owner_id': 'u_alice_owner',
        'created_at': t,
        'updated_at': t,
        'deleted': false,
        'domain': 'schedules',
        'level': kScopeLevelDomain,
        'table': null,
        'ref': null,
        'group': gid,
      });
      await db.rs.setGroup('share_scope', legacyUuid, gid, t);

      // B 也勾「日程全域」：必须新建自有行；A 行不得被复用/顶替
      await sharing.shareNode(
          domain: 'schedules', level: kScopeLevelDomain, group: gid);

      final scopes = await loadScopes(db.rs);
      final bScopes = scopes.where((s) => s.ownTo('u_bob')).toList();
      expect(bScopes, hasLength(1), reason: 'B 获自有 scope 行');
      expect(bScopes.single.ownerId, 'u_bob');
      expect(bScopes.single.uuid, isNot(legacyUuid), reason: '不得与 A 同行');
      final aRow = await db.rs.byUuid('share_scope', legacyUuid);
      expect(aRow!['deleted'], false, reason: 'A 的行未被顶替');
      expect(aRow['owner_id'], 'u_alice_owner');

      // B 新增日程自动入组（旧实现 owner 被顶替 → 勾了不生效）
      await db.rs.put('schedules', {
        'uuid': 'sch-bob-9',
        'owner_id': 'me',
        'created_at': t,
        'updated_at': t,
        'deleted': false,
        'title': 'B 的事',
        'date': '2026-10-05',
      });
      expect((await db.rs.byUuid('schedules', 'sch-bob-9'))!['group_id'], gid);

      // B 取消「日程全域」：自有行软删，A 的行不动
      await sharing.unshareDomain('schedules', group: gid);
      expect((await loadScopes(db.rs)).where((s) => s.ownTo('u_bob')), isEmpty);
      expect((await db.rs.byUuid('share_scope', legacyUuid))!['deleted'], false,
          reason: 'A 的 scope 不得被 B 取消波及');
    });

  
    test('三轮 BugA2：B 勾自己的账本（容器级）不产生任何域级 scope', () async {
      await setup(metaUser: uid);
      const t = '2026-09-23T20:00:00.000000Z';
      // B 自己的账本「日常」（owner=me）
      await db.rs.put('books', {
        'uuid': 'bk-daily',
        'owner_id': 'me',
        'created_at': t,
        'updated_at': t,
        'deleted': false,
        'name': '个人',
        'currency': 'CNY',
        'note': null,
      });

      await sharing.shareNode(
          domain: 'ledger',
          level: kScopeLevelContainer,
          table: 'books',
          ref: 'bk-daily',
          group: gid);

      final scopes = await loadScopes(db.rs);
      // 唯一 scope=容器级 ledger；不得出现任何域级（items/schedules 等）
      expect(scopes.where((s) => s.level == kScopeLevelDomain), isEmpty,
          reason: 'BugA2：勾账本绝不该产生域级 scope');
      expect(
          scopes.where((s) =>
              s.domain == 'ledger' &&
              s.level == kScopeLevelContainer &&
              s.table == 'books' &&
              s.ref == 'bk-daily'),
          hasLength(1));
      bool domainOn(String d) => scopes.any(
          (s) => s.domain == d && s.level == kScopeLevelDomain && s.group == gid);
      for (final d in ['ledger', 'items', 'schedules', 'health']) {
        expect(domainOn(d), isFalse, reason: 'BugA2：$d 域不该亮');
      }
    });

  test('Bug3 数据面：B 勾单条日程后，其余域的域级判定必须为假', () async {      await setup(metaUser: uid);
      const t = '2026-09-23T09:30:00.000000Z';

      // 场景前置：A 勾了「日程全域」（B 本地收到 owner=A 的 scope）
      final domainScope = ShareScopeEntry.uuidOf(
          'schedules', kScopeLevelDomain, null, null, gid);
      await db.rs.put('share_scope', {
        'uuid': domainScope,
        'owner_id': 'u_alice_owner',
        'created_at': t,
        'updated_at': t,
        'deleted': false,
        'domain': 'schedules',
        'level': kScopeLevelDomain,
        'table': null,
        'ref': null,
        'group': gid,
      });
      await db.rs.setGroup('share_scope', domainScope, gid, t);
      // B 的日程行
      await db.rs.put('schedules', {
        'uuid': 'sch-bob-2',
        'owner_id': 'me',
        'created_at': t,
        'updated_at': t,
        'deleted': false,
        'title': 'B 勾这条',
        'date': '2026-09-23',
      });

      // B 在树里勾选自己的这条日程（unify 门面路径）
      await sharing.shareNode(
          domain: 'schedules',
          level: kScopeLevelRow,
          table: 'schedules',
          ref: 'sch-bob-2',
          group: gid);

      final scopes = await loadScopes(db.rs);
      // 域级判定（share_tree._domainOn 同式）：仅 schedules 为真，其余域必须为假
      bool domainOn(String d) => scopes.any(
          (s) => s.domain == d && s.level == kScopeLevelDomain && s.group == gid);
      expect(domainOn('schedules'), isTrue, reason: 'A 勾的日程全域在');
      expect(domainOn('ledger'), isFalse, reason: 'Bug3：记账域不该亮');
      expect(domainOn('items'), isFalse, reason: 'Bug3：物品域不该亮');
      expect(domainOn('health'), isFalse, reason: 'Bug3：健康域不该亮');
      // 行 scope 恰一条
      expect(
          scopes.where((s) =>
              s.level == kScopeLevelRow &&
              s.table == 'schedules' &&
              s.ref == 'sch-bob-2'),
          hasLength(1));

      // 取消勾选（仅移出本组）→ row scope 软删，域判定不变
      await sharing.unshareNode(
          domain: 'schedules',
          level: kScopeLevelRow,
          table: 'schedules',
          ref: 'sch-bob-2',
          group: gid);
      final after = await loadScopes(db.rs);
      expect(after.where((s) => s.level == kScopeLevelRow), isEmpty);
      expect(
          after.any(
              (s) => s.domain == 'schedules' && s.level == kScopeLevelDomain),
          isTrue);
    });
  });
}
