/// 保险箱收纳（批B）：挪入登记/原位置隐藏/移出还原——vault_members
/// 闭环 + 资料页/速记页过滤。
library;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/entities.dart' show AlbumPhotoEntry;
import 'package:abscondix/features/items/pages/album_page.dart' show AlbumEntry;
import 'package:abscondix/features/items/pages/data_page.dart' show DataPage;
import 'package:abscondix/features/items/photo_store.dart'
    show ItemPhotoMetaEntry, encodePhotoMeta;
import 'package:abscondix/features/items/providers.dart';
import 'package:abscondix/features/ledger/providers.dart' show dbProvider;
import 'package:abscondix/features/notes/notes_page.dart' show NotesPage;
import 'package:abscondix/features/settings/locale_provider.dart';
import 'package:abscondix/features/vault/vault_box.dart'
    show VaultBoxBody, inVaultProvider;
import 'package:abscondix/l10n/app_localizations.dart';

import 'helpers.dart';

void main() {
  late AppDb db;
  late ProviderContainer c;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
    await db.setMeta('ui_locale', 'zh');
    c = ProviderContainer(overrides: [
      dbProvider.overrideWithValue(db),
      localeProvider.overrideWith(
          (ref) => LocaleNotifier(db, initial: const Locale('zh'))),
      itemPhotoStoreProvider.overrideWith((ref) async => MemPhotoStore()),
    ]);
  });

  tearDown(() async {
    c.dispose();
    await db.close();
  });

  Future<void> pump(WidgetTester tester, Widget body) async {
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('zh'),
        home: Scaffold(body: body),
      ),
    ));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
  }

  test('DAO 闭环：moveIn 幂等 + isInVault + moveOut 软删', () async {
    await db.vaultMemberDao.moveIn(table: 'items', targetUuid: 'i1');
    await db.vaultMemberDao.moveIn(table: 'items', targetUuid: 'i1'); // 幂等
    final all = await db.vaultMemberDao.watchAll().first;
    expect(all.length, 1, reason: '幂等不重复登记');
    expect(await db.vaultMemberDao.isInVault('items', 'i1'), isTrue);

    final set = await db.vaultMemberDao.watchInVault().first;
    expect(set.contains(('items', 'i1')), isTrue);

    await db.vaultMemberDao.moveOut(all.single.uuid);
    expect(await db.vaultMemberDao.isInVault('items', 'i1'), isFalse);
  });

  testWidgets('资料页过滤：地点挪入后段消失，移出恢复', (tester) async {
    await db.placeFavDao.insert(name: '秘密基地');
    await pump(tester, const DataPage());
    expect(find.text('秘密基地'), findsOneWidget);

    // 挪入
    final places = await db.placeFavDao.watchAll().first;
    await db.vaultMemberDao.moveIn(table: 'place_favs', targetUuid: places.single.uuid);
    c.invalidate(inVaultProvider);
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('秘密基地'), findsNothing, reason: '在箱=原位置隐藏');

    // 保险箱内可见 + 移出恢复
    await pump(tester, const VaultBoxBody());
    expect(find.text('秘密基地'), findsOneWidget, reason: '箱内列表显示');
    await tester.tap(find.byTooltip('移出保险箱'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('秘密基地'), findsNothing, reason: '移出后箱内消失');

    await pump(tester, const DataPage());
    expect(find.text('秘密基地'), findsOneWidget, reason: '移出=原位置恢复');
  });

  testWidgets('速记挪入后速记页隐藏', (tester) async {
    await db.noteDao.insert(text: '秘密速记');
    await pump(tester, const NotesPage());
    expect(find.text('秘密速记'), findsOneWidget);

    final notes = await db.noteDao.watchAll().first;
    await db.vaultMemberDao.moveIn(table: 'notes', targetUuid: notes.single.uuid);
    c.invalidate(inVaultProvider);
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.textContaining('暂无速记'), findsOneWidget, reason: '空态恢复');
  });

  testWidgets('冷启动（重启模拟）：新容器首订阅在箱集合即过滤——双显回归钉死',
      (tester) async {
    // 预置：地点+登记行（=上一 session 挪入后落库的状态）
    await db.placeFavDao.insert(name: '冷启动测试点');
    final places = await db.placeFavDao.watchAll().first;
    await db.vaultMemberDao.moveIn(
        table: 'place_favs', targetUuid: places.single.uuid);

    // 新容器=冷启动（provider 全新订阅，流首次发射即数据在）
    final c2 = ProviderContainer(overrides: [
      dbProvider.overrideWithValue(db),
      localeProvider.overrideWith(
          (ref) => LocaleNotifier(db, initial: const Locale('zh'))),
      itemPhotoStoreProvider.overrideWith((ref) async => MemPhotoStore()),
    ]);
    addTearDown(c2.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c2,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('zh'),
        home: const Scaffold(body: DataPage()),
      ),
    ));
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    expect(find.text('冷启动测试点'), findsNothing,
        reason: '重启后原格不得重现（双显 bug 回归）');

    // 保险箱内仍在
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c2,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('zh'),
        home: const Scaffold(body: VaultBoxBody()),
      ),
    ));
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    expect(find.text('冷启动测试点'), findsOneWidget, reason: '箱内持续在');
  });

  test('AlbumEntry.fromRow 容错与类型判定（#1 箱内动作面批共用件）', () {
    const base = <String, Object?>{
      'uuid': 'a1',
      'created_at': '2026-10-26T08:00:00.000000Z',
      'updated_at': '2026-10-26T08:00:00.000000Z',
      'photo_meta': '[]', // 损坏/空
    };
    expect(AlbumEntry.fromRow(base), isNull, reason: '空 photoMeta=null');

    final photo = AlbumEntry.fromRow({
      ...base,
      'photo_meta':
          '[{"file":"a.png","fek":"k1","kind":"photo"}]',
    })!;
    expect(photo.isVideo, isFalse);
    expect(photo.isFile, isFalse);
    expect(photo.monthKey, '2026-10');

    final video = AlbumEntry.fromRow({
      ...base,
      'photo_meta':
          '[{"file":"v.mp4","fek":"k2","kind":"file","note":"视频-x.mp4"}]',
    })!;
    expect(video.isVideo, isTrue, reason: 'kind=file+视频扩展名=视频');
    expect(video.isFile, isFalse, reason: '视频不计入文件（互斥）');

    final file = AlbumEntry.fromRow({
      ...base,
      'photo_meta': '[{"file":"d.pdf","fek":"k3","kind":"file"}]',
    })!;
    expect(file.isFile, isTrue);
    expect(file.isVideo, isFalse);
  });

  testWidgets('箱内 album 行点击=打开全屏查看页（#1 箱内动作面）',
      (tester) async {
    final store = await c.read(itemPhotoStoreProvider.future);
    final saved = await store.save(kTinyPng, ext: 'png'); // 合法 1x1 PNG（全屏页可解码）
    final now = '2026-10-26T08:00:00.000000Z';
    await db.rs.put(
      'album_photos',
      AlbumPhotoEntry(
        uuid: 'ap9',
        createdAt: now,
        updatedAt: now,
        photoMeta: encodePhotoMeta(
                [ItemPhotoMetaEntry(file: saved.file, fek: saved.fek)]) ??
            '[]',
      ).toWire(),
    );
    await db.vaultMemberDao.moveIn(table: 'album_photos', targetUuid: 'ap9');
    await pump(tester, const VaultBoxBody());

    // 行在（分类词=照片——kind 判定走 fromRow 统一件）
    final row = find.textContaining('照片');
    expect(row, findsWidgets, reason: '箱内 album 行可见');

    // 照片行=本体缩略图（2026-10-26 验收批：不再只有类型图标）
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(Image), findsOneWidget, reason: '箱内照片行显示缩略图');

    // 点击=照片全屏查看页（push 路由：黑底+InteractiveViewer 缩放）
    await tester.tap(row.first);
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.byType(InteractiveViewer), findsOneWidget,
        reason: '箱内行点击打开全屏缩放页');
  });

  testWidgets('箱内文档行显示原文件名（验收批：曾误读顶层 note 恒空）',
      (tester) async {
    final now = '2026-10-26T08:00:00.000000Z';
    await db.rs.put(
      'album_photos',
      AlbumPhotoEntry(
        uuid: 'ap-doc',
        createdAt: now,
        updatedAt: now,
        photoMeta: encodePhotoMeta(const [
          ItemPhotoMetaEntry(
              file: 'h1', fek: 'k1', kind: 'file', note: '合同.pdf'),
        ]) ??
            '[]',
      ).toWire(),
    );
    await db.vaultMemberDao.moveIn(table: 'album_photos', targetUuid: 'ap-doc');
    await pump(tester, const VaultBoxBody());
    expect(find.text('合同.pdf'), findsOneWidget,
        reason: '箱内文档行=原文件名（分类词兜底仅无名时）');
  });
}
