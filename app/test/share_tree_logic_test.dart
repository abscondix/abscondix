/// ShareTreeLogic 纯逻辑回归（2026-10-01 验收批根治件 B）：
/// #5 有效共享（stamp∨行scope∨祖先覆盖）/#6 三态矩阵/#7 稳定排序/
/// 视角口径（组主全量、成员仅自己的 scope 参与继承）。
library;

import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/data/share_scope.dart';
import 'package:abscondix/features/groups/share_tree_logic.dart';

ShareScopeEntry _scope(String uuid,
    {required String domain,
    required String level,
    String? table,
    String? ref,
    String owner = 'u_a'}) {
  return ShareScopeEntry(
      uuid: uuid,
      domain: domain,
      level: level,
      group: 'g_1',
      table: table,
      ref: ref,
      ownerId: owner);
}

void main() {
  group('rowEffective（#5 有效共享）', () {
    test('行 stamp 含本组 → 有效（哪怕无任何 scope）', () {
      final logic =
          ShareTreeLogic(scopes: const [], isOwner: true, myUid: 'u_a');
      expect(
          logic.rowEffective(
              domain: 'schedules',
              table: 'schedules',
              rowUuid: 's1',
              stampCsv: 'g_1',
              group: 'g_1',
              ancestorCovered: false),
          isTrue);
    });

    test('行级 scope 存在 → 有效（stamp 可缺）', () {
      final logic = ShareTreeLogic(scopes: [
        _scope('ss1',
            domain: 'schedules', level: kScopeLevelRow, table: 'schedules', ref: 's1'),
      ], isOwner: true, myUid: 'u_a');
      expect(
          logic.rowEffective(
              domain: 'schedules',
              table: 'schedules',
              rowUuid: 's1',
              stampCsv: null,
              group: 'g_1',
              ancestorCovered: false),
          isTrue);
    });

    test('祖先覆盖（域级 scope）→ 有效（#5：域开+新增行=已共享）', () {
      final logic = ShareTreeLogic(scopes: [
        _scope('ssd', domain: 'schedules', level: kScopeLevelDomain),
      ], isOwner: true, myUid: 'u_a');
      expect(
          logic.rowEffective(
              domain: 'schedules',
              table: 'schedules',
              rowUuid: 's_new',
              stampCsv: null, // put 钩子漏盖章的兜底
              group: 'g_1',
              ancestorCovered: true),
          isTrue);
    });

    test('三者皆无 → 无效', () {
      final logic =
          ShareTreeLogic(scopes: const [], isOwner: true, myUid: 'u_a');
      expect(
          logic.rowEffective(
              domain: 'schedules',
              table: 'schedules',
              rowUuid: 's1',
              stampCsv: null,
              group: 'g_1',
              ancestorCovered: false),
          isFalse);
    });

    test('成员视角：他人的域级 scope 不给自己行做继承（谁的行谁做主）', () {
      final scopes = [
        _scope('ssd', domain: 'schedules', level: kScopeLevelDomain, owner: 'u_a'),
      ];
      final member =
          ShareTreeLogic(scopes: scopes, isOwner: false, myUid: 'u_b');
      // B 自己行的祖先覆盖判定：B 无自己的域级 scope → 不覆盖
      final anc = member.ancestorCovered('schedules', 'g_1');
      expect(anc, isFalse, reason: 'A 的域 scope 不覆盖 B 的行（U1a owner 语义）');
      // 组主视角：全部 scope 参与
      final owner = ShareTreeLogic(scopes: scopes, isOwner: true, myUid: 'u_a');
      expect(owner.ancestorCovered('schedules', 'g_1'), isTrue);
    });
  });

  group('nodeCheckValue（#6 三态矩阵）', () {
    final logic = ShareTreeLogic(scopes: const [], isOwner: true, myUid: null);
    test('本级 scope → true（全选）', () {
      expect(
          logic.nodeCheckValue(
              scopeExists: true,
              ancestorCovered: false,
              anyDescendantEffective: false),
          isTrue);
    });
    test('祖先覆盖 → true（继承全选显示）', () {
      expect(
          logic.nodeCheckValue(
              scopeExists: false,
              ancestorCovered: true,
              anyDescendantEffective: false),
          isTrue);
    });
    test('仅部分后代有效 → null（部分勾选，区别于全选）', () {
      expect(
          logic.nodeCheckValue(
              scopeExists: false,
              ancestorCovered: false,
              anyDescendantEffective: true),
          isNull);
    });
    test('全无 → false', () {
      expect(
          logic.nodeCheckValue(
              scopeExists: false,
              ancestorCovered: false,
              anyDescendantEffective: false),
          isFalse);
    });
  });

  group('sharedFirst（#7 稳定排序）', () {
    test('已共享在前，组内保持默认序（稳定）', () {
      final items = ['a', 'b', 'c', 'd'];
      final shared = {'b', 'd'};
      final out = ShareTreeLogic.sharedFirst(items, shared.contains);
      expect(out, ['b', 'd', 'a', 'c']);
    });
    test('稳定性：等键保持原序（Dart sort 不稳定，此实现带原序 tiebreak）', () {
      final items = List.generate(20, (i) => i);
      final out = ShareTreeLogic.sharedFirst(items, (_) => false);
      expect(out, items, reason: '全未共享=原序不动');
    });
    test('全共享=原序', () {
      final items = [3, 1, 2];
      expect(ShareTreeLogic.sharedFirst(items, (_) => true), items);
    });
  });

  group('buildCategoryChain（M1-2 祖先链构造器）', () {
    test('自身+祖先、null/未知、环安全、缓存同引用', () {
      final chainOf = buildCategoryChain([
        {'uuid': 'root', 'parent_uuid': null},
        {'uuid': 'mid', 'parent_uuid': 'root'},
        {'uuid': 'leaf', 'parent_uuid': 'mid'},
        {'uuid': 'cyc-a', 'parent_uuid': 'cyc-b'},
        {'uuid': 'cyc-b', 'parent_uuid': 'cyc-a'},
      ]);
      expect(chainOf('leaf'), {'leaf', 'mid', 'root'});
      expect(chainOf(null), isEmpty);
      expect(chainOf('ghost'), {'ghost'}, reason: '未知分类=自身单点，不炸');
      expect(chainOf('cyc-a'), {'cyc-a', 'cyc-b'}, reason: '环安全（seen 集）');
      expect(identical(chainOf('leaf'), chainOf('leaf')), isTrue,
          reason: '缓存命中（同引用）');
    });
  });
}
