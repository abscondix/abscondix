import 'package:abscondix/core/config.dart';
import 'package:abscondix/core/time.dart';
import 'package:abscondix/core/uuid.dart' show newUuid;
import 'helpers.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/entities.dart';
import 'package:abscondix/data/item_dao.dart';
import 'package:abscondix/features/items/providers.dart'
    show warrantyMatch;
import 'package:abscondix/data/seed.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// 物品域 DAO 测试（spec-items.md 切片1：CRUD/筛选/种子/校验/终态隐藏）。
void main() {
  late AppDb db;
  late ItemDao dao;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
    // 种子语言跟随 ui_locale（测试系统 en，中文断言显式标记中文用户）
    await db.setMeta('ui_locale', 'zh');
    await seedIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    await seedItemsIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    dao = db.itemDao;
  });

  tearDown(() async {
    await db.close();
  });

  test('种子：两棵树 12 个分类（physical 7 / virtual 5），uuid 为硬编码常量', () async {
    final cats = await dao.watchItemCategories().first;
    expect(cats.length, 12);
    expect(cats.firstWhere((c) => c.name == '电子设备').uuid, 'seed-icat-p-01');
    expect(cats.firstWhere((c) => c.name == '会员').uuid, 'seed-icat-v-01');
    expect(await dao.scanKinds(), {'physical', 'virtual'});
  });

  test('种子幂等：二次调用不重复', () async {
    await seedItemsIfEmpty(db);
    expect((await dao.watchItemCategories().first).length, 12);
  });

  group('物品 CRUD 与筛选', () {
    test('新建（默认退货期由 UI 填，DAO 接受任意天数字段）+ 全字段往返', () async {
      final uuid = await dao.insertItem(
        kind: 'physical',
        name: '戴森吸尘器',
        categoryUuid: 'seed-icat-p-01',
        returnDays: 7,
        quantity: 1,
        priceCents: 259900,
        acquiredDate: '2026-08-28',
        warrantyUntil: '2028-08-28',
        locationRoom: '客厅',
        locationSpot: '储物柜',
        note: '京东自营',
      );
      final item = (await dao.itemByUuid(uuid))!;
      expect(item.status, 'in_place');
      expect(item.returnDays, 7);
      expect(item.priceCents, 259900);
      expect(item.locationRoom, '客厅');
      expect(item.warrantyUntil, '2028-08-28');
      expect(item.kind, 'physical');

      await dao.updateItem(uuid, name: '戴森 V12', priceCents: 219900);
      final updated = (await dao.itemByUuid(uuid))!;
      expect(updated.name, '戴森 V12');
      expect(updated.priceCents, 219900);
      expect(updated.updatedAt.compareTo(item.updatedAt) >= 0, isTrue, reason: '更新刷新 updated_at');
    });

    test('M1-7 saveItemForm：新建同 insert 缺省；编辑 null 不改+保留表单外字段', () async {
      final now = nowUtcIso();
      final uuid = newUuid();
      await dao.saveItemForm(ItemEntry(
        uuid: uuid, createdAt: now, updatedAt: now,
        kind: 'physical', name: '表单新建', categoryUuid: 'seed-icat-p-01',
        quantity: 2, priceCents: 12300, returnDays: 7, note: '带备注',
      ));
      final a = (await dao.itemByUuid(uuid))!;
      expect(a.status, 'in_place', reason: '新建缺省状态与 insertItem 一致');
      expect(a.quantity, 2);
      expect(a.note, '带备注');

      // 编辑前塞入表单外字段（tags/组归属——updateItem 语义应保留）
      await db.rs.put(
          'items', {...a.toWire(), 'tags': '贵重', 'group_id': 'g_x'});
      final cur = (await dao.itemByUuid(uuid))!;
      await dao.saveItemForm(ItemEntry(
        uuid: uuid, createdAt: cur.createdAt, updatedAt: nowUtcIso(),
        kind: cur.kind, name: '表单改名', categoryUuid: cur.categoryUuid,
        status: cur.status, quantity: 5,
        // 其余 null = 不改（与 updateItem 的部分语义一致）
      ));
      final b = (await dao.itemByUuid(uuid))!;
      expect(b.name, '表单改名');
      expect(b.quantity, 5);
      expect(b.note, '带备注', reason: 'null 字段沿用旧值');
      expect(b.priceCents, 12300, reason: 'null=不改');
      expect(b.tags, '贵重', reason: '表单外字段保留');
      expect(b.groupId, 'g_x', reason: '组归属保留');
    });

    test('虚拟物品字段', () async {
      final uuid = await dao.insertItem(
        kind: 'virtual',
        name: '爱奇艺年卡',
        categoryUuid: 'seed-icat-v-01',
        issuer: '爱奇艺',
        validUntil: '2027-08-28',
        autoRenew: true,
        balanceCents: 0,
      );
      final item = (await dao.itemByUuid(uuid))!;
      expect(item.issuer, '爱奇艺');
      expect(item.autoRenew, true);
      expect(item.validUntil, '2027-08-28');
    });

    test('筛选：按 kind / 分类 / 状态；终态默认隐藏、显式可选', () async {
      final a = await dao.insertItem(kind: 'physical', name: '物品A', categoryUuid: 'seed-icat-p-01');
      await dao.insertItem(kind: 'virtual', name: '物品B', categoryUuid: 'seed-icat-v-01');
      final c = await dao.insertItem(kind: 'physical', name: '物品C', categoryUuid: 'seed-icat-p-02');

      expect((await dao.watchItems(kind: 'physical').first).length, 2);
      expect((await dao.watchItems(kind: 'virtual').first).length, 1);
      expect((await dao.watchItems(categoryUuid: 'seed-icat-p-01').first).length, 1);

      // 手动把 C 置为终态（SQL 直改模拟事件联动后的结果；联动逻辑切片2）
      final j = await db.rs.byUuid('items', c);
      await db.rs.put('items', {...j!, 'status': 'transferred', 'updated_at': nowUtcIso()});
      final normal = await dao.watchItems(kind: 'physical').first;
      expect(normal.map((e) => e.name), ['物品A'], reason: '终态默认隐藏');
      final all = await dao.watchItems(kind: 'physical', includeTerminal: true).first;
      expect(all.length, 2, reason: 'includeTerminal 全量');
      final transferred =
          await dao.watchItems(status: 'transferred').first;
      expect(transferred.single.name, '物品C');

      // 软删隐藏
      await dao.softDeleteItem(a);
      expect((await dao.watchItems(kind: 'physical').first), isEmpty);
    });

    test('校验：空名/空 kind/空分类/非法数量/非法退货期抛错', () async {
      expect(() => dao.insertItem(kind: '', name: 'x', categoryUuid: 'c'), throwsArgumentError);
      expect(() => dao.insertItem(kind: 'physical', name: ' ', categoryUuid: 'c'), throwsArgumentError);
      expect(() => dao.insertItem(kind: 'physical', name: 'x', categoryUuid: ''), throwsArgumentError);
      expect(
          () => dao.insertItem(kind: 'physical', name: 'x', categoryUuid: 'c', quantity: 0),
          throwsArgumentError);
      expect(
          () => dao.insertItem(kind: 'physical', name: 'x', categoryUuid: 'c', returnDays: 0),
          throwsArgumentError);
    });
  });

  group('事件基础读写（联动 UI 切片2）', () {
    test('事件写入与历史流（新→旧）', () async {
      final item = await dao.insertItem(kind: 'physical', name: '书', categoryUuid: 'seed-icat-p-06');
      final e1 = await dao.insertItemEvent(
          itemUuid: item, eventType: 'lend', eventDate: '2026-08-20',
          counterparty: '张三', expectedReturnDate: '2026-09-20');
      await dao.insertItemEvent(itemUuid: item, eventType: 'note', eventDate: '2026-08-21', note: '催还一次');

      final events = await dao.watchItemEvents(item).first;
      expect(events.length, 2);
      // 同毫秒创建的两个事件顺序不稳定（uuid 次级键），内容断言而非顺序断言
      final lend = events.firstWhere((e) => e.uuid == e1);
      expect(lend.counterparty, '张三');
      expect(lend.expectedReturnDate, '2026-09-20');
      expect(events.where((e) => e.eventType == 'note').single.note, '催还一次');
      expect(() => dao.insertItemEvent(itemUuid: '', eventType: 'lend', eventDate: '2026-08-20'),
          throwsArgumentError);
    });
  });

  group('事件驱动状态联动（切片2，spec §2 / AC-2 AC-3）', () {
    test('lend → lent_out：事件含相关人/约定归还日，物品 updated_at 推进，主列表仍可见', () async {
      final item = await dao.insertItem(kind: 'physical', name: '相机', categoryUuid: 'seed-icat-p-01');
      final before = (await dao.itemByUuid(item))!;
      await dao.applyEvent(
          itemUuid: item, eventType: 'lend', eventDate: '2026-08-30',
          counterparty: '李四', expectedReturnDate: '2026-09-15');
      final after = (await dao.itemByUuid(item))!;
      expect(after.status, 'lent_out');
      expect(after.updatedAt.compareTo(before.updatedAt) >= 0, isTrue, reason: '联动刷新 updated_at（同步依赖）');
      final ev = (await dao.watchItemEvents(item).first).single;
      expect(ev.eventType, 'lend');
      expect(ev.counterparty, '李四');
      expect(ev.expectedReturnDate, '2026-09-15');
      expect((await dao.watchItems().first).single.name, '相机', reason: 'lent_out 非终态，主列表可见');
    });

    test('return → 回到 in_place', () async {
      final item = await dao.insertItem(kind: 'physical', name: '书', categoryUuid: 'seed-icat-p-06');
      await dao.applyEvent(itemUuid: item, eventType: 'lend', eventDate: '2026-08-01',
          counterparty: '王五', expectedReturnDate: '2026-09-01');
      await dao.applyEvent(itemUuid: item, eventType: 'return', eventDate: '2026-08-30');
      expect((await dao.itemByUuid(item))!.status, 'in_place');
      expect((await dao.watchItemEvents(item).first).length, 2, reason: '借出+归还两条历史');
    });

    test('六种终态事件各映射正确；联动后主列表默认隐藏、按状态筛选可见（AC-3）', () async {
      const terminalEvents = {
        'transfer': 'transferred', 'confiscate': 'confiscated', 'lose': 'lost',
        'discard': 'discarded', 'consume': 'consumed', 'sell': 'sold',
      };
      for (final e in terminalEvents.entries) {
        final item = await dao.insertItem(kind: 'physical', name: '物品-${e.key}',
            categoryUuid: 'seed-icat-p-01');
        await dao.applyEvent(itemUuid: item, eventType: e.key, eventDate: '2026-08-30',
            counterparty: e.key == 'transfer' || e.key == 'confiscate' ? '相关人' : null);
        final got = (await dao.itemByUuid(item))!;
        expect(got.status, e.value, reason: '${e.key} → ${e.value}');
      }
      expect((await dao.watchItems().first), isEmpty, reason: '全部终态，默认列表空');
      final all = await dao.watchItems(includeTerminal: true).first;
      expect(all.length, terminalEvents.length);
      final discarded = await dao.watchItems(status: 'discarded').first;
      expect(discarded.single.name, '物品-discard', reason: '按终态筛选可见');
    });

    test('非预置事件（note/自定义类型）只记事件，status 不变', () async {
      final item = await dao.insertItem(kind: 'physical', name: '耳机', categoryUuid: 'seed-icat-p-01');
      await dao.applyEvent(itemUuid: item, eventType: 'note', eventDate: '2026-08-30', note: '左耳接触不良');
      await dao.applyEvent(itemUuid: item, eventType: 'custom_x', eventDate: '2026-08-30');
      expect((await dao.itemByUuid(item))!.status, 'in_place', reason: '映射外事件不联动');
      expect((await dao.watchItemEvents(item).first).length, 2);
    });

    test('终态恢复：restoreItem 改回 in_place 并自动记 note 事件，历史全保留（AC-3）', () async {
      final item = await dao.insertItem(kind: 'physical', name: '身份证', categoryUuid: 'seed-icat-p-05');
      await dao.applyEvent(itemUuid: item, eventType: 'lose', eventDate: '2026-08-01');
      await dao.restoreItem(item, note: '在旧外套内袋找到');
      final after = (await dao.itemByUuid(item))!;
      expect(after.status, 'in_place');
      expect((await dao.watchItems().first).single.name, '身份证', reason: '恢复后回主列表');
      final events = await dao.watchItemEvents(item).first;
      expect(events.length, 2, reason: '报失历史不删除');
      final restoreEv = events.firstWhere((e) => e.eventType == 'note');
      expect(restoreEv.note, contains('lost → in_place'));
      expect(restoreEv.note, contains('在旧外套内袋找到'));
    });

    test('restoreItem 幂等：状态相同则不写事件', () async {
      final item = await dao.insertItem(kind: 'physical', name: '杯子', categoryUuid: 'seed-icat-p-03');
      await dao.restoreItem(item);
      expect((await dao.watchItemEvents(item).first), isEmpty, reason: 'in_place→in_place 无变化不记');
    });

    test('校验：不存在物品/软删物品/坏日期抛错', () async {
      expect(
          () => dao.applyEvent(itemUuid: 'no-such', eventType: 'lend', eventDate: '2026-08-30'),
          throwsArgumentError);
      expect(
          () => dao.applyEvent(
              itemUuid: 'x', eventType: 'lend', eventDate: '2026/08/30'),
          throwsArgumentError, reason: '日期格式');
      final item = await dao.insertItem(kind: 'physical', name: '旧物', categoryUuid: 'seed-icat-p-01');
      await dao.softDeleteItem(item);
      expect(
          () => dao.applyEvent(itemUuid: item, eventType: 'discard', eventDate: '2026-08-30'),
          throwsArgumentError, reason: '软删物品不可发起事件');
    });
  });

  group('到期提醒（切片3，spec §5 边界日期：今天/明天/已过期）', () {
    String today() => localYmd(DateTime.now());
    String plus(int d) => ymdPlusDays(today(), d);

    test('保修：昨天/今天/明天/7天内提示，8天后与哨兵不提示；按截止日升序（逾期在前）', () async {
      Future<String> mk(String name, String? warranty) => dao.insertItem(
          kind: 'physical', name: name, categoryUuid: 'seed-icat-p-01', warrantyUntil: warranty);
      await mk('保修昨天', plus(-1));
      await mk('保修今天', today());
      await mk('保修明天', plus(1));
      await mk('保修七天', plus(7));
      await mk('保修八天', plus(8));
      await mk('无期限会员', null);
      final rs = await dao.watchReminders().first;
      final names = rs.where((r) => r.type == 'warranty').map((r) => r.itemName).toList();
      expect(names, ['保修昨天', '保修今天', '保修明天', '保修七天'], reason: '8天后窗口外不提示');
      expect(rs.where((r) => r.type == 'warranty').first.daysLeft, -1, reason: '昨天=已逾期1天');
    });

    test('有效期：无期限哨兵 9999-12-31 跳过；正常到期提示', () async {
      await dao.insertItem(
          kind: 'virtual', name: '永久卡', categoryUuid: 'seed-icat-v-01',
          validUntil: '9999-12-31');
      await dao.insertItem(
          kind: 'virtual', name: '年卡将到期', categoryUuid: 'seed-icat-v-01', validUntil: plus(3));
      final rs = await dao.watchReminders().first;
      final valid = rs.where((r) => r.type == 'valid').map((r) => r.itemName).toList();
      expect(valid, ['年卡将到期'], reason: '哨兵跳过');
    });

    test('退货试用：购入日+天数=截止日；今天截止提示；未设不提示', () async {
      await dao.insertItem(
          kind: 'physical', name: '昨天买试用1天', categoryUuid: 'seed-icat-p-01',
          acquiredDate: plus(-1), returnDays: 1);
      await dao.insertItem(
          kind: 'physical', name: '上周买无退货期', categoryUuid: 'seed-icat-p-01',
          acquiredDate: plus(-7));
      final rs = await dao.watchReminders().first;
      final trial = rs.where((r) => r.type == 'trial').map((r) => r.itemName).toList();
      expect(trial, ['昨天买试用1天'], reason: '截止=今天；无 returnDays 不提示');
      expect(rs.firstWhere((r) => r.type == 'trial').daysLeft, 0);
    });

    test('记忆化（审查 CR-B3-015）：无关 records 写不重发；物品行变更才重发', () async {
      await dao.insertItem(
          kind: 'physical', name: '相机', categoryUuid: 'seed-icat-p-01',
          warrantyUntil: plus(3));
      final emissions = <List<ItemReminder>>[];
      final sub = dao.watchReminders().listen(emissions.add);
      await pumpEventQueue();
      expect(emissions.length, 1, reason: '首帧一发');

      // 记账流水写（records 物理表任意写）→ 旧实现全量重算并重发
      await db.rs.put('transactions', {
        'uuid': 'txn-x', 'owner_id': 'me',
        'created_at': nowUtcIso(), 'updated_at': nowUtcIso(),
        'deleted': false, 'book_uuid': 'b', 'category_uuid': 'c',
        'kind': 'expense', 'amount': 1, 'occurred_at': nowUtcIso(),
      });
      await pumpEventQueue();
      expect(emissions.length, 1, reason: '签名未变：无关写入不重发（记忆化）');

      // 物品行变更 → 必须重发（否则提醒陈旧）
      await dao.insertItem(
          kind: 'physical', name: '新物品', categoryUuid: 'seed-icat-p-01',
          warrantyUntil: plus(2));
      await pumpEventQueue();
      expect(emissions.length, 2, reason: '行变更重发');
      expect(emissions.last.length, greaterThan(emissions.first.length));
      await sub.cancel();
    });

    test('约定归还：lent_out 提示最新 lend 事件；归还后不再提示', () async {
      final item = await dao.insertItem(
          kind: 'physical', name: '借出的书', categoryUuid: 'seed-icat-p-06');
      await dao.applyEvent(
          itemUuid: item, eventType: 'lend', eventDate: plus(-10),
          counterparty: '张三', expectedReturnDate: plus(-2));
      final rs1 = await dao.watchReminders().first;
      final due = rs1.where((r) => r.type == 'return_due').toList();
      expect(due.single.itemName, '借出的书');
      expect(due.single.daysLeft, -2, reason: '已逾期2天');

      await dao.applyEvent(itemUuid: item, eventType: 'return', eventDate: today());
      final rs2 = await dao.watchReminders().first;
      expect(rs2.where((r) => r.type == 'return_due'), isEmpty, reason: '归还后不再提示');
    });

    test('保单三件①缴费：自动续费且有效期窗口内 → premium（与 valid 并存）', () async {
      await dao.insertItem(
          kind: 'virtual', name: '自动续费会员', categoryUuid: 'seed-icat-v-01',
          validUntil: plus(5), autoRenew: true);
      final rs = await dao.watchReminders().first;
      expect(rs.where((r) => r.type == 'premium').map((r) => r.itemName),
          ['自动续费会员']);
      expect(rs.where((r) => r.type == 'valid').map((r) => r.itemName),
          ['自动续费会员'], reason: 'valid 并存（语义不同：有效期将至 vs 将扣款）');
      expect(rs.firstWhere((r) => r.type == 'premium').daysLeft, 5);
    });

    test('保单三件②宽限：自动续费但已过期 → grace（疑似扣款失败）', () async {
      await dao.insertItem(
          kind: 'virtual', name: '扣款失败会员', categoryUuid: 'seed-icat-v-01',
          validUntil: plus(-3), autoRenew: true);
      await dao.insertItem(
          kind: 'virtual', name: '手动续费过期', categoryUuid: 'seed-icat-v-01',
          validUntil: plus(-3), autoRenew: false);
      final rs = await dao.watchReminders().first;
      final grace = rs.where((r) => r.type == 'grace').map((r) => r.itemName).toList();
      expect(grace, ['扣款失败会员'], reason: '仅 autoRenew=true 的过期项进宽限');
      expect(rs.where((r) => r.type == 'grace').single.daysLeft, -3);
    });

    test('保单三件③理赔时效：claim 事件后提醒；记后续事件自动消解', () async {
      final item = await dao.insertItem(
          kind: 'virtual', name: '车险保单', categoryUuid: 'seed-icat-v-01',
          issuer: '某保险', validUntil: plus(300));
      await dao.applyEvent(itemUuid: item, eventType: 'claim', eventDate: today());
      final rs1 = await dao.watchReminders().first;
      final claim = rs1.where((r) => r.type == 'claim').toList();
      expect(claim.single.itemName, '车险保单');
      expect(claim.single.deadline, ymdPlusDays(today(), claimReportDays()),
          reason: '截止=出险日+N 天');

      // 报案/结案：再记任一事件 → claim 不再是最新事件 → 提醒消解
      await dao.applyEvent(
          itemUuid: item, eventType: 'note', eventDate: today(), note: '已报案');
      final rs2 = await dao.watchReminders().first;
      expect(rs2.where((r) => r.type == 'claim'), isEmpty, reason: '后续事件即消解');
    });

    test('保修档案筛选匹配（纯函数）：in/expiring/expired/无保修', () {
      final t = today();
      final h = ymdPlusDays(t, warrantyExpiringDays());
      expect(warrantyMatch(null, 'in', t, h), isFalse, reason: '无保修信息不入选');
      expect(warrantyMatch('', 'in', t, h), isFalse);
      expect(warrantyMatch(plus(100), 'in', t, h), isTrue, reason: '远期=保修中');
      expect(warrantyMatch(plus(100), 'expiring', t, h), isFalse);
      expect(warrantyMatch(plus(3), 'expiring', t, h), isTrue, reason: '窗口内=即将过保');
      expect(warrantyMatch(plus(3), 'in', t, h), isTrue, reason: 'in 含未过期全体');
      expect(warrantyMatch(plus(-1), 'expired', t, h), isTrue, reason: '已过保');
      expect(warrantyMatch(plus(-1), 'in', t, h), isFalse);
    });

    test('终态与软删物品不提示保修/试用', () async {
      final dead = await dao.insertItem(
          kind: 'physical', name: '已报废但保修未到', categoryUuid: 'seed-icat-p-01',
          warrantyUntil: plus(2), acquiredDate: plus(-1), returnDays: 7);
      await dao.applyEvent(itemUuid: dead, eventType: 'discard', eventDate: today());
      final gone = await dao.insertItem(
          kind: 'physical', name: '软删且保修未到', categoryUuid: 'seed-icat-p-01',
          warrantyUntil: plus(2));
      await dao.softDeleteItem(gone);
      final rs = await dao.watchReminders().first;
      expect(rs.where((r) => r.itemUuid == dead || r.itemUuid == gone), isEmpty);
    });
  });

  group('物品分类管理', () {
    test('新增/重命名/停用 + 扩展性演练：第三种 kind 建树无迁表（AC-5）', () async {
      // 扩展性：新建第三种 kind 的树（spec AC-5）
      await dao.insertItemCategory(kind: 'pet', name: '宠物用品');
      await dao.insertItemCategory(kind: 'pet', name: '猫砂', parentUuid: (await dao
              .watchItemCategories(kind: 'pet')
              .first)
          .firstWhere((c) => c.name == '宠物用品')
          .uuid);
      final kinds = await dao.scanKinds();
      expect(kinds.contains('pet'), isTrue, reason: '新 kind 无迁表即生效');
      final petCats = await dao.watchItemCategories(kind: 'pet').first;
      expect(petCats.length, 2);

      // 用新 kind 建物品
      final uuid = await dao.insertItem(
          kind: 'pet', name: '猫爬架', categoryUuid: petCats.firstWhere((c) => c.parentUuid != null).uuid);
      expect((await dao.itemByUuid(uuid))!.kind, 'pet');

      // 重命名/停用
      final tree = await dao.watchItemCategories(kind: 'pet').first;
      await dao.renameItemCategory(tree.first.uuid, '宠物装备');
      expect((await dao.watchItemCategories(kind: 'pet').first).first.name, '宠物装备');
      await dao.disableItemCategory(tree.first.uuid);
      expect((await dao.watchItemCategories(kind: 'pet').first).length, 1, reason: '停用后从树中消失');
    });
  });
}
