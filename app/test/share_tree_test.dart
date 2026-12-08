/// 共享范围树·成员视角回归（2026-09-26 三犯误读治本）：
/// 用户实锚——B 勾记账单条后，日程域显示「被自动勾选」；实为 A 的域级
/// scope 经同步到达。灰显+提示文案两次仍被误读 → 改「已由组主共享」徽章，
/// 成员视角不再渲染域级勾选框（假可供性）。
///
/// 覆盖：①成员视角域级=徽章非勾选框 ②组主视角勾选框与勾选态不变
/// ③ownTo 成员口径（他人 scope 不算自己的勾）
library;

import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/crypto/key_vault.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/share_scope.dart';
import 'package:abscondix/features/groups/group_key_store.dart';
import 'package:abscondix/features/groups/group_service.dart';
import 'package:abscondix/features/groups/group_sharing_service.dart';
import 'package:abscondix/features/groups/providers.dart';
import 'package:abscondix/features/groups/share_tree.dart';
import 'package:abscondix/features/ledger/providers.dart' show dbProvider;
import 'package:abscondix/l10n/app_localizations.dart';

/// 挂起写路径：shareNode 在 gate 完成前不返回（模拟在途）。
class _GatedSharing extends GroupSharingService {
  // 超类参数 _groups/_keyStore 跨库私有，无法写 super 形参（lint 误报）。
  // ignore: use_super_parameters
  _GatedSharing(AppDb db, GroupService groups, GroupKeyStore keyStore)
      : super(db, groups, keyStore);
  final gate = Completer<void>();
  int shareCalls = 0;

  @override
  Future<void> shareNode({
    required String domain,
    required String level,
    String? table,
    String? ref,
    required String group,
  }) async {
    shareCalls++;
    await gate.future;
  }
}

void main() {
  late AppDb db;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Future<ProviderContainer> boot({
    required List<ShareScopeEntry> scopes,
    required String myUid,
  }) async {
    final c = ProviderContainer(overrides: [
      dbProvider.overrideWithValue(db),
      myUserIdProvider.overrideWith((ref) async => myUid),
      groupScopesProvider('g_1').overrideWith((ref) async => scopes),
    ]);
    return c;
  }

  Future<void> pump(WidgetTester tester, ProviderContainer c, GroupInfo g,
      {bool readOnly = false}) {
    return tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
            body: ListView(
                children: [ShareTreeSection(group: g, readOnly: readOnly)])),
      ),
    ));
  }

  testWidgets('成员视角：域级=徽章非勾选框（A 的日程域 scope 到达 B）',
      (tester) async {
    final group = GroupInfo(
        groupId: 'g_1', name: '测试组', role: 'readwrite', createdBy: 'u_a');
    final scopes = <ShareScopeEntry>[
      ShareScopeEntry(
        uuid: 'ss_1',
        domain: 'schedules',
        level: kScopeLevelDomain,
        group: 'g_1',
        ownerId: 'u_a', // 组主创建——非本人 scope
      ),
    ];
    final c = await boot(scopes: scopes, myUid: 'u_b');
    addTearDown(c.dispose);
    await pump(tester, c, group);
    await tester.pumpAndSettle();

    // 成员视角：五个域 tile 均不渲染 Checkbox（域级勾选权在组主）
    expect(find.byType(Checkbox), findsNothing,
        reason: '成员视角域级勾选框=假可供性+「被自动勾选」误读源（三犯）');
    // A 的日程域 scope → 徽章可见
    expect(find.text('已由组主共享'), findsOneWidget);
  });

  testWidgets('组主视角：域级勾选框正常（checked 状态源不变）', (tester) async {
    final group = GroupInfo(
        groupId: 'g_1', name: '测试组', role: 'readwrite', createdBy: 'u_a');
    final scopes = <ShareScopeEntry>[
      ShareScopeEntry(
        uuid: 'ss_1',
        domain: 'schedules',
        level: kScopeLevelDomain,
        group: 'g_1',
        ownerId: 'u_a',
      ),
    ];
    // 健康域需单独同意（CR-B4-005）——同意后才渲染四域
    await db.setMeta('health_consent', '1');
    final c = await boot(scopes: scopes, myUid: 'u_a'); // 组主本人
    addTearDown(c.dispose);
    await pump(tester, c, group);
    await tester.pumpAndSettle();

    final boxes = tester.widgetList<Checkbox>(find.byType(Checkbox)).toList();
    expect(boxes.length, 4, reason: '四域（vault 无域级）各一个勾选框');
    expect(boxes.any((b) => b.value == true), isTrue,
        reason: '日程域已勾（组主自己的 scope）');
    // 组主视角无徽章
    expect(find.text('已由组主共享'), findsNothing);
  });

  testWidgets('CR-B4-005 未同意健康单独门：共享树不渲染健康域（不扩散未同意数据）',
      (tester) async {
    final group = GroupInfo(
        groupId: 'g_1', name: '测试组', role: 'readwrite', createdBy: 'u_a');
    final c = await boot(scopes: const [], myUid: 'u_a');
    addTearDown(c.dispose);
    await pump(tester, c, group);
    await tester.pumpAndSettle();
    // 四域勾选变三域（健康域整块隐藏）
    expect(tester.widgetList<Checkbox>(find.byType(Checkbox)).length, 3,
        reason: '未同意：健康域不渲染');
    expect(find.text('健康'), findsNothing);
  });

  test('纯逻辑：ownTo 成员口径（他人 scope 不算自己的勾）', () {
    final mine = ShareScopeEntry(
        uuid: 'ss_m',
        domain: 'ledger',
        level: kScopeLevelRow,
        group: 'g_1',
        table: 'transactions',
        ref: 't1',
        ownerId: 'u_b');
    final theirs = ShareScopeEntry(
        uuid: 'ss_t',
        domain: 'schedules',
        level: kScopeLevelDomain,
        group: 'g_1',
        ownerId: 'u_a');
    expect(mine.ownTo('u_b'), isTrue);
    expect(theirs.ownTo('u_b'), isFalse);
  });

  testWidgets('只读成员：共享树可见（含容器）、所有勾选禁用 + 只读提示',
      (tester) async {
    final group = GroupInfo(
        groupId: 'g_1', name: '测试组', role: 'readonly', createdBy: 'u_a');
    const t = '2026-10-01T00:00:00.000000Z';
    await db.rs.put('books', {
      'uuid': 'b1', 'owner_id': 'me', 'created_at': t, 'updated_at': t,
      'deleted': false, 'name': '我的账本', 'currency': 'CNY',
    });
    await db.rs.put('transactions', {
      'uuid': 't1', 'owner_id': 'me', 'created_at': t, 'updated_at': t,
      'deleted': false, 'book_uuid': 'b1', 'category_uuid': 'c1',
      'kind': 'expense', 'amount': 100, 'occurred_at': t,
    });
    final c = await boot(scopes: const [], myUid: 'u_b'); // 非组主、只读
    addTearDown(c.dispose);
    await pump(tester, c, group, readOnly: true);
    await tester.pumpAndSettle();

    expect(find.textContaining('只读成员'), findsOneWidget, reason: '只读提示可见');
    // 展开记账域 → 容器可见（内容可查看）；再展开容器 → 单条行可见。
    // 注意：'记账' 与底部导航同名——必须限定在树内（test-anchors 护栏要求）
    await tester.tap(find.descendant(
        of: find.byType(ExpansionTile), matching: find.text('记账')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('我的账本'));
    await tester.pumpAndSettle();
    final boxes = tester.widgetList<Checkbox>(find.byType(Checkbox)).toList();
    expect(boxes, isNotEmpty, reason: '容器/行勾选框仍渲染（展示共享状态）');
    expect(boxes.every((b) => b.onChanged == null), isTrue,
        reason: '只读成员所有勾选禁用（旧实现整块隐藏，成员无从了解共享范围）');
  });

  testWidgets('勾选在途防抖：写路径未完成前的重复触发被忽略（审查 B1 P3）',
      (tester) async {
    final group = GroupInfo(
        groupId: 'g_1', name: '测试组', role: 'readwrite', createdBy: 'u_a');
    await db.setMeta('health_consent', '1');
    final gated = _GatedSharing(
        db, GroupService(db, db.masterKey), GroupKeyStore(MemoryKeyVault()));
    final c = ProviderContainer(overrides: [
      dbProvider.overrideWithValue(db),
      myUserIdProvider.overrideWith((ref) async => 'u_a'),
      groupScopesProvider('g_1')
          .overrideWith((ref) async => const <ShareScopeEntry>[]),
      groupSharingServiceProvider.overrideWithValue(gated),
    ]);
    addTearDown(c.dispose);
    await pump(tester, c, group);
    await tester.pumpAndSettle();

    final tile =
        find.ancestor(of: find.text('日程'), matching: find.byType(ExpansionTile));
    final box = find.descendant(of: tile, matching: find.byType(Checkbox));
    await tester.tap(box);
    await tester.pumpAndSettle(); // 批量共享确认弹层
    await tester.tap(find.widgetWithText(FilledButton, '共享「日程」'));
    await tester.pump(); // shareNode 挂起（gate 未完成）——写路径在途行为旧缺口

    await tester.tap(box); // 在途期间再次触发
    await tester.pumpAndSettle();
    expect(gated.shareCalls, 1, reason: '在途期间重复触发不得再次发起写路径');
    expect(find.byType(AlertDialog), findsNothing,
        reason: '在途守卫应吞掉重复触发（旧实现会再弹确认层）');

    gated.gate.complete();
    await tester.pumpAndSettle();
    expect(gated.shareCalls, 1);
  });
}
