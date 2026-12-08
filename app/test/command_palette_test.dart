/// 命令面板（交互 P0）测试：跨域检索命中/空查询/软删排除 + 动作过滤。
library;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/config.dart' show paletteSearchDebounce;
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/ledger/providers.dart' show dbProvider;
import 'package:abscondix/features/search/command_palette.dart';
import 'package:abscondix/l10n/app_localizations.dart';

void main() {
  late AppDb db;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
    await db.setMeta('ui_locale', 'zh');
  });

  tearDown(() => db.close());

  test('跨域检索：备注/名称/标题命中，空查询零请求，软删排除', () async {
    Future<void> put(String t, Map<String, dynamic> row) => db.rs.put(t, row);
    await put('transactions', {
      'uuid': 't1', 'owner_id': 'me', 'created_at': '2026-01-01T00:00:00.000Z',
      'updated_at': '2026-01-01T00:00:00.000Z', 'note': '给王大锤的借款',
    });
    await put('items', {
      'uuid': 'i1', 'owner_id': 'me', 'created_at': '2026-01-01T00:00:00.000Z',
      'updated_at': '2026-01-01T00:00:00.000Z', 'name': '王大锤借走的书',
    });
    await put('schedules', {
      'uuid': 's1', 'owner_id': 'me', 'created_at': '2026-01-01T00:00:00.000Z',
      'updated_at': '2026-01-01T00:00:00.000Z', 'title': '找王大锤拿回',
    });
    await put('items', {
      'uuid': 'i2', 'owner_id': 'me', 'created_at': '2026-01-01T00:00:00.000Z',
      'updated_at': '2026-01-01T00:00:00.000Z', 'name': '已删的无关',
      'deleted': true,
    });

    expect(await searchRecords(db, ''), isEmpty, reason: '空查询零结果');
    final hits = await searchRecords(db, '王大锤');
    expect(hits.length, 3, reason: '三域各命中一条');
    expect(hits.map((h) => h.table).toSet(), {'transactions', 'items', 'schedules'});
    expect(hits.every((h) => h.tab.isNotEmpty), isTrue);
    // P2b：title 链补 note——交易行（无 name/title/org）用备注做标题，
    // 不再落到表名 'transactions'
    expect(hits.where((h) => h.table == 'transactions').first.title, '给王大锤的借款',
        reason: '交易命中标题=备注（P2b title 链补 note）');
  });

  test('CR-B8-002/CR-B4-005：保险库不参与检索；健康未同意不参与、同意后参与', () async {
    await db.rs.put('vault_entries', {
      'uuid': 'v1', 'owner_id': 'me', 'created_at': '2026-01-01T00:00:00.000Z',
      'updated_at': '2026-01-01T00:00:00.000Z', 'site': '老王网银', 'username': 'wang',
    });
    await db.rs.put('health_visits', {
      'uuid': 'h1', 'owner_id': 'me', 'created_at': '2026-01-01T00:00:00.000Z',
      'updated_at': '2026-01-01T00:00:00.000Z', 'org': '协和医院', 'date': '2026-01-01',
    });
    // CR-B8-002：保险库会话锁是页内门——检索面不得旁路（即便健康放行）
    expect(await searchRecords(db, '老王网银'), isEmpty);
    expect(await searchRecords(db, '老王网银', includeHealth: true), isEmpty,
        reason: 'vault_entries 永不参与全局检索');
    // CR-B4-005：健康单独同意门
    expect(await searchRecords(db, '协和医院'), isEmpty);
    final on = await searchRecords(db, '协和医院', includeHealth: true);
    expect(on.single.table, 'health_visits');
  });

  testWidgets('CR-B8-005 检索防抖：键入后经防抖窗口才出记录命中', (tester) async {
    await db.rs.put('items', {
      'uuid': 'i9', 'owner_id': 'me', 'created_at': '2026-01-01T00:00:00.000Z',
      'updated_at': '2026-01-01T00:00:00.000Z', 'name': '王大锤借走的三国演义',
    });
    await _pumpPaletteHost(tester, db, onJumpTab: (_) {});
    await tester.enterText(find.byType(TextField), '三国演义');
    await tester.pump();
    expect(find.text('王大锤借走的三国演义'), findsNothing,
        reason: '防抖窗口内不触发全表扫描');
    await tester.pump(paletteSearchDebounce() + const Duration(milliseconds: 20));
    await tester.pumpAndSettle();
    expect(find.text('王大锤借走的三国演义'), findsOneWidget);
  });

  testWidgets('面板：输入过滤动作命令，点击切 tab 回调', (tester) async {
    var jumped = '';
    await _pumpPaletteHost(tester, db, onJumpTab: (t) => jumped = t);
    expect(find.byType(TextField), findsOneWidget);
    // 默认动作列表在（命令区）
    expect(find.text('命令'), findsOneWidget);
    // 过滤：输入「日程」只剩日程相关动作
    await tester.enterText(find.byType(TextField), '日程');
    await tester.pumpAndSettle();
    expect(find.text('记账'), findsNothing);
    expect(find.text('日程'), findsWidgets);
    // 面板动作行（合成树无导航件——非 tab 导航，锚定 ListTile 防裸文本）
    await tester.tap(find
        .descendant(of: find.byType(ListTile), matching: find.text('日程'))
        .last);
    await tester.pumpAndSettle();
    expect(jumped, 'schedule');
  });

  testWidgets('Ctrl+K 快捷键包裹层触发回调', (tester) async {
    var opened = 0;
    await tester.pumpWidget(MaterialApp(
      home: PaletteShortcut(
        onOpen: () => opened++,
        child: const Scaffold(body: SizedBox()),
      ),
    ));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(opened, 1, reason: 'Ctrl+K 打开命令面板');
  });
}

/// 命令面板宿主（widget 用例共用：pump + 打开）——防测试样板重复（D3 门禁）
Future<void> _pumpPaletteHost(WidgetTester tester, AppDb db,
    {required void Function(String) onJumpTab}) async {
  await tester.pumpWidget(ProviderScope(
    overrides: [dbProvider.overrideWithValue(db)],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('zh'),
      home: Builder(builder: (ctx) => Center(
        child: FilledButton(
          onPressed: () =>
              showCommandPalette(ctx, db: db, onJumpTab: onJumpTab),
          child: const Text('open'),
        ),
      )),
    ),
  ));
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}
