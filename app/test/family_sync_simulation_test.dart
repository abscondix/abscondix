/// 家庭共享取消·三设备同步仿真（2026-10-01 数据消失事故彻查批核心件）。
///
/// 真机事故：A（作者）取消共享裤子上衣后，A 端物品列表消失、共享树仍在
/// ——根因=墓碑回声无属主判定（作者其他设备/落后副本被删）。本测试用
/// **三库 + 假服务器**跑完整 push/pull 循环，钉死不变量：
/// - **A（作者）**：行存活、deleted=false、组归属摘除
/// - **A2（同账号他机）**：同 A——**旧代码此处必 FAIL（被自己墓碑删除）**
/// - **B（成员）**：行 deleted=true（组语义正确——取消共享=成员失去数据）
/// 外加：树加载过滤 deleted（树与列表同一真相）。
library;

import 'dart:convert';
import 'package:abscondix/core/time.dart' show toUtcIso;

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/crypto/field_cipher.dart';
import 'package:abscondix/core/crypto/group_key.dart';
import 'package:abscondix/core/crypto/key_vault.dart';
import 'package:abscondix/core/crypto/master_key.dart' show MasterKeyService, MasterKeyStatus;
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/groups/group_key_store.dart';
import 'package:abscondix/features/groups/group_service.dart';
import 'package:abscondix/features/groups/group_sharing_service.dart';
import 'package:abscondix/features/groups/share_tree.dart' show loadTreeRows;
import 'package:abscondix/features/groups/share_tree_logic.dart';
import 'package:abscondix/features/sync/meta_keys.dart';

const _gdekHex =
    'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';
const _g1 = 'g_1';

/// 假服务器：按通道（个人 uid / 组 gid）存行，push LWW by updated_at，
/// pull=本人通道+所属组通道拼接（镜像 server 语义：组行 user_id=组 ID）。
class FakeServer {
  final channels = <String, Map<String, Map<String, Object?>>>{};

  void push(String channel, List<Map<String, Object?>> rows) {
    final ch = channels.putIfAbsent(channel, () => {});
    for (final r in rows) {
      final k = '${r['table']}/${r['id']}';
      final old = ch[k];
      if (old == null ||
          (r['updated_at'] as String).compareTo(old['updated_at'] as String) >=
              0) {
        ch[k] = r;
      }
    }
  }

  List<Map<String, Object?>> pull(String uid, List<String> groups) {
    final out = <Map<String, Object?>>[];
    for (final c in [uid, ...groups]) {
      out.addAll(channels[c]?.values.toList() ?? const []);
    }
    return out;
  }
}

/// 仿真设备：库 + 组密钥 + 同步例程（墓碑 flush → 组行 push → pull 合并）
class Dev {
  Dev(this.db, this.uid, this.gCipher, {this.presetUuids});
  final AppDb db;
  final String uid;
  final FieldCipher gCipher;

  /// 预置 uuid 名单（墓碑预置保护用；null=关闭——对齐生产 e2ee_service
  /// 资产不可读时的优雅降级）
  Set<String>? presetUuids;

  Future<void> sync(FakeServer srv) async {
    // 1. 墓碑 flush（真实链=e2ee_service._flushGroupTombstones 同款语义）
    final q = await db.getMeta(kMetaGroupTombstones);
    if (q != null && q.isNotEmpty) {
      final rows = [
        for (final e in jsonDecode(q) as List)
          Map<String, Object?>.from(e as Map)
      ];
      for (final r in rows) {
        srv.push(r['group_id'] as String, [r]);
      }
      await db.setMeta(kMetaGroupTombstones, null);
    }
    // 2. 组行 push（明文行现场 GDEK 封——dirtyCipherRows 同款）
    final dirty = await db.syncDao.dirtyCipherRows(null,
        groupCipher: (gid) async => gCipher);
    for (final r in dirty) {
      final gid = r['group_id'] as String?;
      if (gid != null) srv.push(gid, [r]);
    }
    // 3. pull + 合并（回声包含自己推的行——真实链如此）
    final pulled = srv.pull(uid, const [_g1]);
    await db.syncDao.mergeCipherRows(pulled,
        groupCipher: (gid) async => gCipher, presetUuids: presetUuids);
  }

  Future<Map<String, Object?>?> row(String table, String uuid) =>
      db.rs.byUuid(table, uuid);
}

Future<Dev> mkDev(String uid, {MemoryKeyVault? sharedVault}) async {
  final vault = sharedVault ?? MemoryKeyVault();
  final mk = MasterKeyService(vault,
      argon2Memory: 16 * 1024, argon2Iters: 1, argon2Par: 1);
  // 同账号他机：vault 已有信封 → unlock 加载同一 DEK；首机 → setup
  if (await mk.status() == MasterKeyStatus.notSet) {
    await mk.setup('sim-pass-$uid');
  } else {
    await mk.unlock('sim-pass-$uid');
  }
  final db = AppDb.test(NativeDatabase.memory(), masterKey: mk);
  final ks = GroupKeyStore(MemoryKeyVault());
  await ks.put(_g1, _gdekHex);
  await db.setMeta(kMetaUserId, uid);
  final cipher = await GroupKeyService.cipherForGdekHex(_gdekHex);
  return Dev(db, uid, cipher);
}

void main() {
  late Dev a, a2, b;
  late GroupSharingService svcA;
  late FakeServer srv;

  setUp(() async {
    // 同账号 A/A2 共享 vault（同一 DEK=同一身份；MasterKeyService 多实例
    // 状态分裂坑——vault 共享即同源）
    final vaultA = MemoryKeyVault();
    a = await mkDev('u_a', sharedVault: vaultA);
    a2 = await mkDev('u_a', sharedVault: vaultA);
    b = await mkDev('u_b');
    srv = FakeServer();
    final groups = GroupService(a.db, a.db.masterKey,
        keyStore: await _mkKeyStoreWithGdek());
    // 组服务仅供共享服务内部用（whoAmI 兜底走 meta；密钥已预置不走网络）
    svcA = GroupSharingService(a.db, groups, await _mkKeyStoreWithGdek());
    // 种子：衣物鞋帽 + 裤子/上衣（owner 真实化=u_a）
    await a.db.rs.put('item_categories', {
      'uuid': 'cat1', 'owner_id': 'u_a',
      'created_at': '2026-09-01T00:00:00.000000Z',
      'updated_at': '2026-09-01T00:00:00.000000Z',
      'deleted': false, 'name': '衣物鞋帽',
      'parent_uuid': null, 'kind': 'physical', 'sort_order': 1,
    });
    for (final (u, n) in [('it_kuzi', '裤子'), ('it_shangyi', '上衣')]) {
      await a.db.rs.put('items', {
        'uuid': u, 'owner_id': 'u_a',
        'created_at': '2026-09-02T00:00:00.000000Z',
        'updated_at': '2026-09-02T00:00:00.000000Z',
        'deleted': false, 'name': n,
        'category_uuid': 'cat1', 'kind': 'physical', 'status': 'owned',
      });
    }
  });

  tearDown(() async {
    await a.db.close();
    await a2.db.close();
    await b.db.close();
  });

  Future<void> syncAll() async {
    await a.sync(srv);
    await a2.sync(srv);
    await b.sync(srv);
    await a.sync(srv); // 二轮：回声/重推收敛
    await a2.sync(srv);
    await b.sync(srv);
  }

  test('Q1 冲突快照（2026-10-02 设计拍板）：LWW 覆盖败者留档+找回', () async {
    // A 建「冲突物」并入组 → 全员同步（A2 经组通道获得该行）
    await a.db.rs.put('items', {
      'uuid': 'it_conf', 'owner_id': 'u_a',
      'created_at': '2026-10-01T10:00:00.000000Z',
      'updated_at': '2026-10-01T10:00:00.000000Z',
      'deleted': false, 'name': '冲突物A版',
      'category_uuid': 'cat1', 'kind': 'physical', 'status': 'owned',
    });
    await svcA.shareItem('it_conf', _g1);
    await syncAll();
    expect((await a2.row('items', 'it_conf'))?['name'], '冲突物A版',
        reason: '前置：A2 已有 A 版');

    // 两端并发编辑：A2 先改（t2），A 后改（t3）但**先推送**——
    // A2 pull 时本地 t2 败于 A 的 t3 → 覆盖前快照（编辑保留组归属）。
    // 时间戳必须取 now 之后：shareItem 的 scope stamp 用真实时钟，静态
    // 假时间戳（写死的过去时刻）会被 LWW 判旧拒收（调试实锚——与坑档
    // §二.15 测试时间与 now 交叉同族坑）。
    final base = DateTime.now().toUtc();
    final t2 = toUtcIso(base.add(const Duration(minutes: 10)));
    final t3 = toUtcIso(base.add(const Duration(minutes: 20)));
    await a2.db.rs.putCipher('items', 'it_conf', '2026-10-01T10:00:00.000000Z',
        t2,
        groupId: _g1,
        payload: '{"name":"冲突物A2版","kind":"physical"}');
    await a.db.rs.putCipher('items', 'it_conf', '2026-10-01T10:00:00.000000Z',
        t3,
        groupId: _g1,
        payload: '{"name":"冲突物A新版","kind":"physical"}');
    await a.sync(srv); // A 先推：t3 上 server
    await a2.sync(srv); // A2 推 t2 被 server LWW 拒 → pull 拉 t3 → 本地覆盖前快照

    // 现行值收敛（全端一致性——快照不干扰 LWW）
    expect((await a2.row('items', 'it_conf'))?['name'], '冲突物A新版',
        reason: '败者现场：A2 现行值=胜者');

    // 败者在 A2 端冲突历史可找回（Q1 验收场景）
    final snaps = await a2.db.trashDao.listConflicts();
    expect(snaps.length, 1, reason: 'A2 端恰好一条败者快照');
    expect(snaps.first.uuid, 'it_conf');
    expect((snaps.first.displayName), '冲突物A2版',
        reason: '快照内容=A2 的败者版（含展示名）');

    // 找回：A2 行恢复旧内容 + updated_at 刷新（将随下次同步作为新版本传播）
    await a2.db.trashDao.restoreConflict(snaps.first.id);
    expect((await a2.row('items', 'it_conf'))?['name'], '冲突物A2版',
        reason: '找回=恢复败者内容');
    expect((await a2.db.trashDao.listConflicts()).isEmpty, true,
        reason: '找回即消费快照');
  });

  test('事故重放：A 取消共享单条——A/A2 数据存活、B 失去（组语义）', () async {
    // 共享两条 → 全员同步
    await svcA.shareItem('it_kuzi', _g1);
    await svcA.shareItem('it_shangyi', _g1);
    await syncAll();
    expect((await a2.row('items', 'it_kuzi'))?['group_id'], _g1,
        reason: 'A2 经组通道获得共享行');
    expect((await b.row('items', 'it_kuzi'))?['group_id'], _g1,
        reason: 'B 经组通道获得共享行');

    // 事故动作：A 取消共享裤子
    await svcA.unshareItem('it_kuzi', group: _g1);
    await syncAll();

    // A（作者）：行存活、未删、组已摘
    final ra = await a.row('items', 'it_kuzi');
    expect(ra, isNotNull, reason: '作者行存活');
    expect(ra!['deleted'], isFalse, reason: '#3 核心：取消共享≠删除作者数据');
    expect(ra['group_id'], isNull, reason: '组归属已摘');

    // A2（同账号他机）：**旧代码此处被自己的墓碑删除**（真机事故形态）
    final ra2 = await a2.row('items', 'it_kuzi');
    expect(ra2, isNotNull, reason: '同账号他机行存活（事故修复锚）');
    expect(ra2!['deleted'], isFalse, reason: '旧代码必 FAIL：墓碑回声删除作者他机数据');
    expect(ra2['group_id'], isNull);

    // B（成员）：行被软删（组语义正确——取消共享=成员失去该数据）
    final rb = await b.row('items', 'it_kuzi');
    expect(rb?['deleted'], isTrue, reason: '成员侧墓碑生效');

    // 上衣不受影响
    expect((await a.row('items', 'it_shangyi'))?['group_id'], _g1);
    expect((await b.row('items', 'it_shangyi'))?['deleted'], isFalse);
  });

  test('分类 GC 墓碑同理：全部物品取消后分类出组——A/A2 存活、B 删除', () async {
    await svcA.shareItem('it_kuzi', _g1);
    await svcA.shareItem('it_shangyi', _g1);
    await syncAll();
    await svcA.unshareItem('it_kuzi', group: _g1);
    await svcA.unshareItem('it_shangyi', group: _g1);
    await syncAll();

    for (final d in [a, a2]) {
      final cat = await d.row('item_categories', 'cat1');
      expect(cat?['deleted'], isFalse,
          reason: '${d == a ? '作者' : '作者他机'}的分类存活（#2 复发根因之一）');
      expect(cat?['group_id'], isNull, reason: '分类组归属随 GC 摘除');
    }
    expect((await b.row('item_categories', 'cat1'))?['deleted'], isTrue,
        reason: '成员侧分类墓碑生效');
  });

  test('域共享×空分类（2026-10-01 三问锚）：无物品的分类同样入组/墓碑/回声不删作者',
      () async {
    // 空分类（从未有过物品）——域共享的结构随行语义让它同样入组
    await a.db.rs.put('item_categories', {
      'uuid': 'cat_empty', 'owner_id': 'u_a',
      'created_at': '2026-09-01T00:00:00.000000Z',
      'updated_at': '2026-09-01T00:00:00.000000Z',
      'deleted': false, 'name': '电子设备（空）',
      'parent_uuid': null, 'kind': 'physical', 'sort_order': 2,
    });

    // 域共享：结构随行——空分类一并入组（设计语义：成员端解析分类名必需）
    await svcA.shareDomain('items', _g1);
    await syncAll();
    expect((await a.row('item_categories', 'cat_empty'))?['group_id'], _g1,
        reason: '空分类随域入组（结构随行 §11.3）');
    expect((await b.row('item_categories', 'cat_empty'))?['group_id'], _g1,
        reason: '成员侧获得结构行');

    // 取消域共享：空分类同样墓碑（它确实入过组）——回声不删作者侧
    await svcA.unshareDomain('items', group: _g1);
    await syncAll();

    for (final d in [a, a2]) {
      final cat = await d.row('item_categories', 'cat_empty');
      expect(cat?['deleted'], isFalse,
          reason: '${d == a ? "作者" : "作者他机"}的空分类存活'
              '（真机三问：从无物品的分类也被删=回声事故爆炸半径，+71 属主判定防复发）');
      expect(cat?['group_id'], isNull, reason: '组归属摘除');
    }
    // 成员侧删除=组语义正确（结构行随域撤出）
    expect((await b.row('item_categories', 'cat_empty'))?['deleted'], isTrue);
    // 物品行同理（域取消全表撤出）
    expect((await a.row('items', 'it_kuzi'))?['deleted'], isFalse);
    expect((await b.row('items', 'it_kuzi'))?['deleted'], isTrue);
  });

  test('墓碑预置保护（拍板A）：他人墓碑击中预置行——B 不删行、摘组+属主认领',
      () async {
    // B 预置自己的同 uuid 分类（两端种子目录确定性 uuid 一致——真机形态）
    await b.db.rs.put('item_categories', {
      'uuid': 'seed-icat-p-02', 'owner_id': 'u_b',
      'created_at': '2026-08-30T00:00:00.000000Z',
      'updated_at': '2026-08-30T00:00:00.000000Z',
      'deleted': false, 'name': '家具家电',
      'parent_uuid': null, 'kind': 'physical', 'sort_order': 2,
    });
    // A 的同 uuid 分类（真机形态：A 端预置）
    await a.db.rs.put('item_categories', {
      'uuid': 'seed-icat-p-02', 'owner_id': 'u_a',
      'created_at': '2026-08-30T00:00:00.000000Z',
      'updated_at': '2026-08-31T00:00:00.000000Z',
      'deleted': false, 'name': '家具家电',
      'parent_uuid': null, 'kind': 'physical', 'sort_order': 2,
    });
    const presets = {'seed-icat-p-02'};
    a.presetUuids = presets;
    a2.presetUuids = presets;
    b.presetUuids = presets;

    // A 域共享 → B 收到 A 的同 uuid 副本（LWW 覆盖 B 的预置，owner=u_a）
    await svcA.shareDomain('items', _g1);
    await syncAll();
    expect((await b.row('item_categories', 'seed-icat-p-02'))?['group_id'],
        _g1, reason: 'B 端被 A 副本覆盖并入组（uuid 碰撞形态）');

    // A 取消域共享 → 墓碑到 B
    await svcA.unshareDomain('items', group: _g1);
    await syncAll();

    // **拍板A 语义**：B 的预置行不删——摘组 + 属主认领为本机
    final rb = await b.row('item_categories', 'seed-icat-p-02');
    expect(rb?['deleted'], isFalse,
        reason: '预置保护：成员的预置行不得被他人墓碑删除（真机实锚：B 端预置全灭）');
    expect(rb?['group_id'], isNull, reason: '组归属摘除（不复活到组）');
    expect(rb?['owner_id'], 'u_b',
        reason: '属主认领为本机——own-过滤下拉可见、播种判缺按本机行');
    // 非预置行的组语义照常删除（反例锚在本文件其他用例：cat1/cat_empty）
  });

  test('树加载过滤 deleted：软删行不进共享树（树与列表同一真相）', () async {
    // 直接种一条软删物品（模拟事故现场：被旧墓碑删除的行）
    await a.db.rs.put('items', {
      'uuid': 'it_dead', 'owner_id': 'u_a',
      'created_at': '2026-09-03T00:00:00.000000Z',
      'updated_at': '2026-09-03T00:00:00.000000Z',
      'deleted': true, 'name': '已删行', 'category_uuid': 'cat1',
      'kind': 'physical', 'status': 'owned',
    });
    final logic = ShareTreeLogic(scopes: const [], isOwner: true, myUid: 'u_a');
    final data = await _loadItems(a.db, logic);
    expect(data.views.any((v) => v.uuid == 'it_dead'), isFalse,
        reason: '软删行不得出现在共享树（真机实锚：列表已空树仍显示）');
    expect(data.views.any((v) => v.uuid == 'it_kuzi'), isTrue,
        reason: '存活行正常列出');
  });
}

// ---- 测试脚手架 ----

Future<GroupKeyStore> _mkKeyStoreWithGdek() async {
  final ks = GroupKeyStore(MemoryKeyVault());
  await ks.put(_g1, _gdekHex);
  return ks;
}

/// 复用**生产**树装载器（CR-C1-001：杜绝测试自证软删过滤——过滤逻辑由
/// `loadTreeRows` 执行，此函数只做视图装配）
Future<_Data> _loadItems(AppDb db, ShareTreeLogic logic) async {
  final rows = await loadTreeRows(db, 'items');
  final views = [
    for (final r in rows)
      _View(
        uuid: r['uuid'] as String,
        effective: logic.rowEffective(
            domain: 'items',
            table: 'items',
            rowUuid: r['uuid'] as String,
            stampCsv: r['group_id'] as String?,
            group: _g1,
            ancestorCovered: false),
      )
  ];
  return _Data(views);
}

class _View {
  _View({required this.uuid, required this.effective});
  final String uuid;
  final bool effective;
}

class _Data {
  _Data(this.views);
  final List<_View> views;
}
