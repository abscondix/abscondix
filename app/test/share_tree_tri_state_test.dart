/// 共享范围树·三态/继承/排序/防截断回归（2026-10-01 真机验收批根治件 B）。
///
/// 真机实锚三缺陷的 widget 级钉死：
/// - **#5** 域级共享后，子行（含共享后才新增的）显示已勾且禁用（继承）
/// - **#6** 部分后代共享时，域/容器勾选框=三态 null（横线），区别全选
/// - **#7** 已共享行排在未共享行前面（各自保持默认序）
/// - **#1** 成员视角说明文案全量换行可见（RenderParagraph 未超行）
library;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/share_scope.dart';
import 'package:abscondix/features/groups/group_service.dart';
import 'package:abscondix/features/groups/providers.dart';
import 'package:abscondix/features/groups/share_tree.dart';
import 'package:abscondix/features/ledger/providers.dart' show dbProvider;
import 'package:abscondix/l10n/app_localizations.dart';

void main() {
  late AppDb db;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> seedSchedule(String uuid,
      {String? groupIdCsv, String owner = 'u_a', String title = ''}) async {
    await db.rs.put('schedules', {
      'uuid': uuid,
      'owner_id': owner,
      'created_at': '2026-09-0${uuid.codeUnitAt(0) % 9}T00:00:00.000000Z',
      'updated_at': '2026-09-0${uuid.codeUnitAt(0) % 9}T00:00:00.000000Z',
      'deleted': false,
      'title': title.isEmpty ? '日程$uuid' : title,
      'date': '2026-10-05',
      'time': '09:00',
      'kind': 'todo',
      'repeat': 'none',
      'done': false,
      'group_id': groupIdCsv,
    });
  }

  ProviderContainer boot({
    required List<ShareScopeEntry> scopes,
    required String myUid,
  }) {
    final c = ProviderContainer(overrides: [
      dbProvider.overrideWithValue(db),
      myUserIdProvider.overrideWith((ref) async => myUid),
      groupScopesProvider('g_1').overrideWith((ref) async => scopes),
    ]);
    return c;
  }

  Future<void> pump(WidgetTester tester, ProviderContainer c) async {
    final group = GroupInfo(
        groupId: 'g_1', name: '测试组', role: 'readwrite', createdBy: 'u_a');
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: ListView(children: [ShareTreeSection(group: group)])),
      ),
    ));
    await tester.pumpAndSettle();
    // 展开日程域（子行才渲染）——byKey 锚域 tile（裸文本 tap('日程') 会撞
    // 导航锚护栏 check_test_anchors：tab 名禁止裸文本 tap，2026-10-01 被
    // 新护栏当场咬中即改）
    await tester.tap(find.byKey(const PageStorageKey('share-tree-schedules-g_1')));
    await tester.pumpAndSettle();
  }

  /// 域级勾选框（按域 tile 的 PageStorageKey 精确定位——展开后行级勾选框
  /// 也是域 tile 后代，取子树**首个**=leading 位（header 先于 children））
  Checkbox domainBox(WidgetTester tester, String domain) =>
      tester.widget<Checkbox>(find
          .descendant(
              of: find.byKey(PageStorageKey('share-tree-$domain-g_1')),
              matching: find.byType(Checkbox))
          .first);

  /// 行级勾选框（按行标题定位其 ListTile）
  Checkbox rowBox(WidgetTester tester, String title) {
    final tile = find
        .ancestor(of: find.text(title), matching: find.byType(ListTile))
        .first;
    return tester.widget<Checkbox>(
        find.descendant(of: tile, matching: find.byType(Checkbox)));
  }

  testWidgets('#5 域级共享中：子行（含新增行）显示已勾且禁用（继承语义）',
      (tester) async {
    await seedSchedule('s1', groupIdCsv: 'g_1'); // 共享时已盖章
    await seedSchedule('s2'); // 域共享后新增（钩子漏盖章兜底场景）
    final scopes = [
      ShareScopeEntry(
          uuid: 'ss_d',
          domain: 'schedules',
          level: kScopeLevelDomain,
          group: 'g_1',
          ownerId: 'u_a'),
    ];
    final c = boot(scopes: scopes, myUid: 'u_a');
    addTearDown(c.dispose);
    await pump(tester, c);

    expect(domainBox(tester, 'schedules').value, isTrue, reason: '域级全选');
    for (final t in ['日程s1', '日程s2']) {
      final b = rowBox(tester, t);
      expect(b.value, isTrue, reason: '$t 继承显示已勾（#5）');
      expect(b.onChanged, isNull, reason: '$t 祖先覆盖中禁用（行级越不过域级）');
    }
  });

  testWidgets('#6 部分行共享：域勾选框=三态 null（区别全选）', (tester) async {
    await seedSchedule('s1', groupIdCsv: 'g_1'); // 单条共享（真实路径=scope+stamp 双写）
    await seedSchedule('s2');
    final scopes = [
      ShareScopeEntry(
          uuid: 'ss_r1',
          domain: 'schedules',
          level: kScopeLevelRow,
          table: 'schedules',
          ref: 's1',
          group: 'g_1',
          ownerId: 'u_a'),
    ];
    final c = boot(scopes: scopes, myUid: 'u_a');
    addTearDown(c.dispose);
    await pump(tester, c);

    final d = domainBox(tester, 'schedules');
    expect(d.value, isNull,
        reason: '部分后代有效共享 → null 横线（#6：一眼区分全选/部分）');
    expect(d.tristate, isTrue);
    // 未被祖先覆盖的行可操作
    expect(rowBox(tester, '日程s1').onChanged, isNotNull);
  });

  testWidgets('#6 全无共享：域勾选框=false；全部行可勾', (tester) async {
    await seedSchedule('s1');
    await seedSchedule('s2');
    final c = boot(scopes: const [], myUid: 'u_a');
    addTearDown(c.dispose);
    await pump(tester, c);

    expect(domainBox(tester, 'schedules').value, isFalse);
    expect(rowBox(tester, '日程s1').onChanged, isNotNull);
    expect(rowBox(tester, '日程s2').onChanged, isNotNull);
  });

  testWidgets('#7 已共享行排在未共享前（组内保持默认序）', (tester) async {
    await seedSchedule('a1', groupIdCsv: 'g_1'); // updated 09-0a 较早
    await seedSchedule('b2'); // 较新但未共享
    final c = boot(scopes: const [], myUid: 'u_a');
    addTearDown(c.dispose);
    await pump(tester, c);

    final titles = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data)
        .whereType<String>()
        .toList();
    final i1 = titles.indexOf('日程a1');
    final i2 = titles.indexOf('日程b2');
    expect(i1, greaterThanOrEqualTo(0));
    expect(i2, greaterThanOrEqualTo(0));
    expect(i1, lessThan(i2), reason: '共享行(a1)必须排在未共享行(b2)前（#7）');
  });

  testWidgets('同名跨kind消歧（2026-10-02 验收批）：实物/虚拟各有「其他」——碰撞名加kind后缀，唯一名零噪音',
      (tester) async {
    // 实物树：其他 + 电子设备；虚拟树：其他 —— 两个「其他」同名不同 kind
    for (final (uuid, name, kind) in [
      ('cat_oth_p', '其他', 'physical'),
      ('cat_elec', '电子设备', 'physical'),
      ('cat_oth_v', '其他', 'virtual'),
    ]) {
      await db.rs.put('item_categories', {
        'uuid': uuid, 'owner_id': 'me',
        'created_at': '2026-09-01T00:00:00.000000Z',
        'updated_at': '2026-09-01T00:00:00.000000Z',
        'deleted': false, 'name': name,
        'parent_uuid': null, 'kind': kind, 'sort_order': 1,
      });
    }
    final c = boot(scopes: const [], myUid: 'u_a');
    addTearDown(c.dispose);
    await pump(tester, c);

    // 展开物品域（byKey 锚——tab 名禁裸文本 tap，护栏规矩）
    await tester.tap(find.byKey(const PageStorageKey('share-tree-items-g_1')));
    await tester.pumpAndSettle();

    expect(find.text('其他（实物）'), findsOneWidget, reason: '碰撞名+kind 后缀');
    expect(find.text('其他（虚拟）'), findsOneWidget, reason: '碰撞名+kind 后缀');
    expect(find.text('电子设备'), findsOneWidget, reason: '唯一名零噪音（不加后缀）');
    expect(find.text('其他'), findsNothing, reason: '裸「其他」不得再出现（歧义源）');
  });

  testWidgets('#1 成员视角说明文案全量换行（不得截断）', (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final c = boot(scopes: const [], myUid: 'u_b'); // 非组主 → 显示 hint
    addTearDown(c.dispose);
    await pump(tester, c);

    final hint = find.text(
        '带「已由组主共享」标记的=组主共享范围（全组生效）；你可在下方勾选自己的内容共享');
    expect(hint, findsWidgets, reason: '五个域 tile 各一条');

    // 布局级防截断（真机实锚：旧 maxLines:1 把后半句吃掉）
    final rp = tester.renderObject<RenderParagraph>(hint.first);
    final tp = TextPainter(
      text: rp.text,
      textDirection: TextDirection.ltr,
      maxLines: rp.maxLines,
    )..layout(maxWidth: rp.constraints.maxWidth);
    expect(tp.didExceedMaxLines, isFalse, reason: '说明文案不得超行截断（#1）');
  });
}
