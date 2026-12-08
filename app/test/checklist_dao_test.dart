import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/checklist_dao.dart';
import 'package:abscondix/data/sync_dao.dart' show RowStoreTables;

/// 事务清单 DAO（v1.3 N3）：CRUD/勾选/重置/种子播种/排序/records 落位。
void main() {
  late AppDb db;

  setUp(() {
    db = AppDb.test(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  const travel = {
    'zh': [
      {
        'title': '旅行清单',
        'items': [
          {'t': '身份证', 'd': '有效期检查', 'c': false},
          {'t': '充电器'},
        ],
      },
    ],
    'en': [
      {
        'title': 'Travel checklist',
        'items': [
          {'t': 'Passport', 'd': '6+ months validity', 'c': false},
          {'t': 'Chargers'},
        ],
      },
    ],
  };

  test('种子播种：表空播种 zh（含说明/无说明两形态）；幂等不重播', () async {
    final dao = db.checklistDao;
    await dao.seedIfEmpty(lang: 'zh', seeds: travel);
    var lists = await dao.watchAll().first;
    expect(lists, hasLength(1));
    final c = lists.single;
    expect(c.preset, isTrue);
    expect(c.title, '旅行清单');
    expect(c.items, hasLength(2));
    expect(c.items.first.title, '身份证');
    expect(c.items.first.detail, '有效期检查');
    expect(c.items[1].detail, isNull, reason: '无 d 键=说明 null');

    await dao.seedIfEmpty(lang: 'zh', seeds: travel);
    expect(await dao.watchAll().first, hasLength(1), reason: '表非空跳过');
  });

  test('种子语言按 ui_locale：en 用户得英文', () async {
    await db.checklistDao.seedIfEmpty(lang: 'en', seeds: travel);
    final lists = await db.checklistDao.watchAll().first;
    expect(lists.single.title, 'Travel checklist');
    expect(lists.single.items.first.title, 'Passport');
  });

  test('新建：标题必填、至少一条非空条目；空标题条目被过滤', () async {
    final dao = db.checklistDao;
    expect(() => dao.insert(title: '  ', items: const [ChecklistItem(title: 'a')]),
        throwsArgumentError);
    expect(
        () => dao.insert(
            title: 't',
            items: const [ChecklistItem(title: '  ')]),
        throwsArgumentError);

    final id = await dao.insert(title: '核对面板', items: const [
      ChecklistItem(title: '油压'),
      ChecklistItem(title: '  '), // 过滤
      ChecklistItem(title: '液压', detail: '绿色区间'),
    ]);
    final c = await dao.byUuid(id);
    expect(c!.items, hasLength(2), reason: '空白条目被过滤');
    expect(c.preset, isFalse);
  });

  test('勾选切换 + 一键重置（检查清单核心动作）', () async {
    final dao = db.checklistDao;
    final id = await dao.insert(title: '考试', items: const [
      ChecklistItem(title: '准考证'),
      ChecklistItem(title: '身份证', detail: '过期前3个月换证'),
    ]);
    await dao.toggleItem(id, 0);
    var c = await dao.byUuid(id);
    expect(c!.items[0].done, isTrue);
    expect(c.items[1].done, isFalse);
    await dao.toggleItem(id, 1);
    c = await dao.byUuid(id);
    expect(c!.items.every((i) => i.done), isTrue);

    await dao.resetChecks(id);
    c = await dao.byUuid(id);
    expect(c!.items.every((i) => !i.done), isTrue, reason: '全清零');
    expect(c.items[1].detail, '过期前3个月换证', reason: '重置保留说明');

    // 越界静默忽略
    await dao.toggleItem(id, 99);
    await dao.toggleItem(id, -1);
  });

  test('排序：预置在前自建在后；save 保留标题匹配条目的勾选', () async {
    final dao = db.checklistDao;
    await dao.seedIfEmpty(lang: 'zh', seeds: travel);
    final id = await dao.insert(title: '我的清单', items: const [
      ChecklistItem(title: '甲'),
      ChecklistItem(title: '乙'),
    ]);
    await dao.toggleItem(id, 1); // 乙勾选
    // save=整体替换（勾选沿用是编辑器层职责——showChecklistEditor 按
    // 标题匹配沿用）；此处验证替换语义忠实
    await dao.save(id, title: '我的清单2', items: const [
      ChecklistItem(title: '乙', done: true),
      ChecklistItem(title: '丙'),
    ]);
    final lists = await dao.watchAll().first;
    expect(lists.first.preset, isTrue, reason: '预置在前');
    expect(lists.last.title, '我的清单2');
    expect(lists.last.items.first.title, '乙');
    expect(lists.last.items.first.done, isTrue, reason: 'done 忠实保存');
  });

  test('软删 + records 落位 + 同步集合注册', () async {
    final dao = db.checklistDao;
    final id = await dao.insert(title: 'x', items: const [ChecklistItem(title: 'a')]);
    await dao.softDelete(id);
    expect(await dao.watchAll().first, isEmpty);
    final raw = await db.rs.byUuid(ChecklistDao.table, id);
    expect(raw?['deleted'], true, reason: '软删墓碑（同步语义）');
    expect(await db.rs.allTableNames(), contains(ChecklistDao.table));
    expect(RowStoreTables.e2eeOnly, contains(ChecklistDao.table),
        reason: 'E2EE 密文管道（同 vault 口径）');
  });
  test('复制（2026-10-06 用户需求）：新 uuid/勾选清零/非预置/原件不动',
      () async {
    final dao = db.checklistDao;
    await dao.seedIfEmpty(lang: 'zh', seeds: travel);
    final src = (await dao.watchAll().first).single;
    await dao.toggleItem(src.uuid, 0); // 勾一条再复制

    final nu = await dao.copy(src.uuid, newTitle: '旅行清单（副本）');

    expect(nu, isNot(src.uuid));
    final copy = await dao.byUuid(nu);
    expect(copy!.title, '旅行清单（副本）');
    expect(copy.preset, isFalse, reason: '副本是用户数据');
    expect(copy.items.map((i) => i.title), ['身份证', '充电器']);
    expect(copy.items.every((i) => !i.done), isTrue, reason: '副本从零核对');

    final orig = await dao.byUuid(src.uuid);
    expect(orig!.items.first.done, isTrue, reason: '原件勾选不动');
    expect((await dao.watchAll().first), hasLength(2));
  });

  test('重置为预置（2026-10-06 用户需求）：预置恢复出厂+勾选清零；非预置拒绝',
      () async {
    final dao = db.checklistDao;
    await dao.seedIfEmpty(lang: 'zh', seeds: travel);
    final src = (await dao.watchAll().first).single;
    // 用户搞坏：改名+删条+勾选
    await dao.save(src.uuid, title: '我的出国准备', items: const [
      ChecklistItem(title: '只剩一条'),
    ]);
    await dao.toggleItem(src.uuid, 0);

    await dao.resetToPreset(src.uuid,
        title: '旅行清单',
        items: [
          {'t': '身份证', 'd': '有效期检查'},
          {'t': '充电器'},
        ]);

    final c = await dao.byUuid(src.uuid);
    expect(c!.title, '旅行清单', reason: '标题恢复出厂');
    expect(c.items.map((i) => i.title), ['身份证', '充电器']);
    expect(c.items.every((i) => !i.done), isTrue, reason: '勾选清零');
    expect(c.uuid, src.uuid, reason: '同一条数据的更新而非新建');
    expect((await dao.watchAll().first), hasLength(1), reason: '只影响这一张');

    // 非预置（自建）拒绝：静默不变
    final mineUuid = await dao.insert(
        title: '自建',
        items: const [ChecklistItem(title: 'A'), ChecklistItem(title: 'B')]);
    await dao.resetToPreset(mineUuid,
        title: '旅行清单',
        items: [
          {'t': '身份证'},
        ]);
    final mine = await dao.byUuid(mineUuid);
    expect(mine!.title, '自建', reason: '非预置无出厂内容，重置拒绝');
    expect(mine.items.map((i) => i.title), ['A', 'B']);
  });
}
