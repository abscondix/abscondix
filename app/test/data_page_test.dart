/// 资料页聚合（2026-10-25 批A2）：四数据源分桶段渲染 + 类序自定义 +
/// 空类不渲染 + 空态引导。
library;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/domain_layout.dart' show DomainLayout, saveDomainLayout;
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/entities.dart' show AlbumPhotoEntry;
import 'package:abscondix/features/items/pages/data_page.dart';
import 'package:abscondix/features/items/photo_store.dart'
    show ItemPhotoMetaEntry, encodePhotoMeta;
import 'package:abscondix/features/items/providers.dart';
import 'package:abscondix/features/ledger/providers.dart' show dbProvider;
import 'package:abscondix/features/settings/locale_provider.dart';
import 'package:abscondix/l10n/app_localizations.dart';

import 'helpers.dart';

void main() {
  late AppDb db;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
    await db.setMeta('ui_locale', 'zh');
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> pumpPage(WidgetTester tester) async {
    final c = ProviderContainer(overrides: [
      dbProvider.overrideWithValue(db),
      localeProvider.overrideWith((ref) =>
          LocaleNotifier(ref.watch(dbProvider), initial: const Locale('zh'))),
      itemPhotoStoreProvider.overrideWith((ref) async => MemPhotoStore()),
    ]);
    addTearDown(c.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('zh'),
        home: const Scaffold(body: DataPage()),
      ),
    ));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
  }

  testWidgets('四源分桶：vault/place 段出现；空类不渲染；速记独立格不在资料',
      (tester) async {
    await db.vaultDao.insertEntry(
        site: 'GitHub', username: 'me@example.com', password: 'x');
    await db.placeFavDao.insert(name: '老王火锅');
    await db.noteDao.insert(text: '第一条速记');

    await pumpPage(tester);

    expect(find.text('密码（1）'), findsOneWidget, reason: 'vault 段头');
    expect(find.text('GitHub'), findsOneWidget);
    expect(find.text('地点（1）'), findsOneWidget, reason: 'place 并入资料');
    expect(find.text('老王火锅'), findsOneWidget);
    // 批A3：速记拆独立格——资料页不再渲染速记段
    expect(find.textContaining('速记（'), findsNothing);
    expect(find.text('第一条速记'), findsNothing);
    // 空类不渲染（照片/视频等无数据——段头不出现）
    expect(find.textContaining('照片（'), findsNothing);
    expect(find.textContaining('视频（'), findsNothing);
    expect(find.textContaining('证件（'), findsNothing);
  });

  testWidgets('类序自定义：place 段提到最前', (tester) async {
    await db.placeFavDao.insert(name: '地点B');
    await db.vaultDao.insertEntry(
        site: '密码A', username: 'user', password: 'x');
    await saveDomainLayout(db, 'data_cats',
        DomainLayout(order: ['place', 'password'], off: {}));

    await pumpPage(tester);

    final noteIdx = find.text('地点（1）').evaluate().first.findRenderObject()!;
    final placeIdx = find.text('密码（1）').evaluate().first.findRenderObject()!;

    Offset posOf(RenderObject ro) => (ro as RenderBox).localToGlobal(Offset.zero);
    expect(posOf(noteIdx).dy < posOf(placeIdx).dy, isTrue,
        reason: 'place 段按自定义序在 password 前');
  });

  testWidgets('全空=引导文案（FAB 直派速记的说明）', (tester) async {
    await pumpPage(tester);
    expect(find.text('资料库还是空的'), findsOneWidget);
  });

  testWidgets('文档类行式：文件名（含后缀）可见，一条目一行（2026-10-26 验收批）',
      (tester) async {
    // 造一个 pdf 文档条目（kind=file——note=原文件名）
    await db.rs.put(
      'album_photos',
      AlbumPhotoEntry(
        uuid: 'doc1',
        createdAt: '2026-10-26T08:00:00.000000Z',
        updatedAt: '2026-10-26T08:00:00.000000Z',
        photoMeta: encodePhotoMeta(const [
          ItemPhotoMetaEntry(file: 'hash-abc', fek: 'k1', kind: 'file',
              note: '年度总结.pdf'),
        ]) ?? '[]',
      ).toWire(),
    );
    await pumpPage(tester);

    // 行式：文件名整串可见（含后缀——图标格时代用户无法区分文档）
    expect(find.text('年度总结.pdf'), findsOneWidget,
        reason: '文档行显示完整文件名');
    expect(find.text('PDF'), findsOneWidget, reason: '后缀标签可见');
    expect(find.byType(GridView), findsNothing,
        reason: '文档类不走网格（一条目一行）');
  });
}
