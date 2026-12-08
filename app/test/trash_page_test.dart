/// 回收站页（Q1 冲突快照批，2026-10-02）：分段切换（已删除/冲突历史）+
/// 冲突列表渲染（展示名/时间线/找回）。
library;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/time.dart' show nowUtcIso;
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/ledger/providers.dart' show dbProvider;
import 'package:abscondix/features/trash/trash_page.dart';
import 'package:abscondix/l10n/app_localizations.dart';

void main() {
  late AppDb db;
  late ProviderContainer container;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
    container = ProviderContainer(overrides: [dbProvider.overrideWithValue(db)]);
    addTearDown(container.dispose);
    addTearDown(db.close);
  });

  Widget app(Widget home) => UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('zh'),
          home: home,
        ),
      );

  testWidgets('全域形态（十三轮收敛）：直达冲突历史、无「已删除」分段', (tester) async {
    // 造一条冲突快照（明文库直插 DAO 层）
    await db.rs.putCipher('items', 'ui-c1', '2026-10-01T10:00:00.000000Z',
        '2026-10-01T10:00:00.000000Z',
        payload: '{"name":"UI快照物","kind":"physical"}');
    await db.trashDao.snapshotLoser(
        (await (db.select(db.records)
              ..where((r) => r.uuid.equals('ui-c1')))
            .getSingle()),
        '2026-10-02T10:00:00.000000Z');

    await tester.pumpWidget(app(const TrashPage()));
    await tester.pumpAndSettle();

    // 全域=冲突专属：无分段切换，直接见快照（全量「已删除」撤冗余——
    // 就近找回走四域齿轮分域回收站）
    expect(find.byType(SegmentedButton<int>), findsNothing,
        reason: '全域形态无分段（冲突专属页）');
    expect(find.text('UI快照物'), findsOneWidget, reason: '直达冲突列表');
    expect(find.byType(IconButton), findsOneWidget, reason: '找回按钮');

    // 找回 → 快照消费 → 列表空态
    await tester.tap(find.byType(IconButton));
    await tester.pumpAndSettle();
    expect(find.text('暂无冲突记录'), findsOneWidget, reason: '找回即消费');
    final row = await db.rs.byUuid('items', 'ui-c1');
    expect(row?['name'], 'UI快照物', reason: '行恢复为快照内容');
  });

  testWidgets('分域形态（四域齿轮）：双 tab 保留——默认已删除/切冲突历史', (tester) async {
    await db.rs.putCipher('items', 'ui-c2', '2026-10-01T10:00:00.000000Z',
        '2026-10-01T10:00:00.000000Z',
        payload: '{"name":"分域快照物","kind":"physical"}');
    await db.trashDao.snapshotLoser(
        (await (db.select(db.records)
              ..where((r) => r.uuid.equals('ui-c2')))
            .getSingle()),
        '2026-10-02T10:00:00.000000Z');

    await tester.pumpWidget(app(const TrashPage(scope: TrashScope.items)));
    await tester.pump();

    // 分域保持就近找回语义：默认分段=已删除
    expect(find.text('已删除'), findsOneWidget);
    expect(find.text('冲突历史'), findsOneWidget);
    expect(find.text('分域快照物'), findsNothing, reason: '默认分段不显示冲突');

    await tester.tap(find.text('冲突历史'));
    await tester.pumpAndSettle();
    expect(find.text('分域快照物'), findsOneWidget, reason: '切分段见冲突快照');
  });

  test('CR-B2-004 轻量计数与全量回收站一致：跨域软删计入、活动行与非回收站域不计', () async {
    final del = await db.itemDao.insertItem(
        kind: 'physical', name: '待删物品', categoryUuid: 'seed-icat-p-01');
    await db.itemDao.softDeleteItem(del);
    final del2 = await db.itemDao.insertItem(
        kind: 'physical', name: '待删物品二', categoryUuid: 'seed-icat-p-01');
    await db.itemDao.softDeleteItem(del2);
    await db.itemDao.insertItem(
        kind: 'physical', name: '活动物品', categoryUuid: 'seed-icat-p-01');
    // 非回收站域（books）软删：与 watchTrash 口径一致，不计
    final now = nowUtcIso();
    await db.rs.put('books', {
      'uuid': 'book-del',
      'owner_id': 'me',
      'created_at': now,
      'updated_at': now,
      'deleted': true,
      'name': '删掉账本',
      'currency': 'CNY',
    });

    final count = await db.trashDao.watchDeletedCount().first;
    final full = await db.trashDao.watchTrash().first;
    expect(count, 2, reason: '只计回收站域软删行（活动行/books 不计）');
    expect(count, full.length, reason: '入口计数与回收站页条目数一致');
  });
}
