/// 物品表单回归（B3 批，2026-10-05）：
/// CR-B3-001 分类兜底属主过滤——他人共享分类即使排序最前也不得被私有物品
/// 兜底引用（§11.5 跨边界引用禁令），保存落库的 category_uuid 必须是本人分类。
/// CR-B3-006 照片删除延迟——预览删除只改内存，文件在保存成功后才清；
/// 取消表单不得丢文件（DB meta 仍引用）。
library;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/time.dart' show nowUtcIso;
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/entities.dart';
import 'package:abscondix/data/seed.dart';
import 'package:abscondix/features/items/item_form.dart';
import 'package:abscondix/features/items/photo_store.dart';

import 'helpers.dart';

/// 编辑表单里走一遍「缩略图 → 预览 → 删除 → 二次确认」。
Future<void> _deletePhotoInPreview(WidgetTester tester) async {
  final thumb = find.byType(Image).first;
  await tester.ensureVisible(thumb);
  await tester.pumpAndSettle(const Duration(milliseconds: 200));
  await tester.tap(thumb);
  await tester.pumpAndSettle(const Duration(milliseconds: 300));
  await tester.tap(find.text('删除照片')); // 预览弹层删除入口
  await tester.pumpAndSettle(const Duration(milliseconds: 300));
  await tester.tap(find.text('删除照片').last); // 二次确认按钮
  await tester.pumpAndSettle(const Duration(milliseconds: 300));
}

void main() {
  late AppDb db;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
    await db.setMeta('ui_locale', 'zh');
    await seedIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    await seedItemsIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets('CR-B3-001 分类兜底：他人共享分类排序最前也不中标', (tester) async {
    final now = nowUtcIso();
    // 构造他人共享一级分类，sort_order=-1 保证排在全部本人分类之前——
    // 旧实现（仅按 kind+parentUuid 取 firstOrNull）必然兜底选中它
    await db.rs.put('item_categories', {
      'uuid': 'foreign-icat',
      'owner_id': 'user-b',
      'created_at': now,
      'updated_at': now,
      'deleted': false,
      'kind': 'physical',
      'parent_uuid': null,
      'name': '他人共享分类',
      'sort_order': -1,
      'icon': null,
    });

    final all = await db.itemDao.watchItemCategories().first;
    expect(all.first.uuid, 'foreign-icat', reason: '前提：他人分类排序最前');
    final expectedOwn = all
        .where((c) =>
            c.ownerId == 'me' && c.kind == 'physical' && c.parentUuid == null)
        .first
        .uuid;

    await pumpFormDialogHost(tester, db, const ItemFormDialog());
    await tester.enterText(find.widgetWithText(TextField, '名称 *'), '边界测试物品');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    final saved = (await scanItems(db)).firstWhere((i) => i.name == '边界测试物品');
    expect(saved.categoryUuid, expectedOwn, reason: '兜底必须选本人一级分类');
    expect(saved.categoryUuid, isNot('foreign-icat'),
        reason: '不得引用他人共享分类（取消共享即引用断裂）');
  });

  test('CR-B3-006 待删文件 = 原 meta 有、当前不引用（重引用不误删）', () {
    expect(
        photoFilesToDelete({'a.jpg', 'b.jpg', 'c.jpg'}, [
          const ItemPhotoMetaEntry(file: 'c.jpg'),
          const ItemPhotoMetaEntry(file: 'd.jpg'),
        ]),
        unorderedEquals(['a.jpg', 'b.jpg']));
    expect(
        photoFilesToDelete(
            {'a.jpg'}, [const ItemPhotoMetaEntry(file: 'a.jpg')]),
        isEmpty);
    expect(photoFilesToDelete({}, [const ItemPhotoMetaEntry(file: 'x.jpg')]),
        isEmpty);
  });

  testWidgets('CR-B3-006 编辑删照片后取消：文件保留（DB meta 仍引用）', (tester) async {
    final store = MemPhotoStore();
    final saved = await store.save(kTinyPng, ext: 'png');
    final (uuid, item) = await _insertItemWithPhoto(db, saved);

    await pumpFormDialogHost(tester, db, ItemFormDialog(existing: item),
        photoStore: store);
    await _deletePhotoInPreview(tester);
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    expect(await store.exists(saved.file), isTrue,
        reason: '取消表单不落库——文件不得被提前删除（原实现永久丢照片）');
    final after = (await db.itemDao.itemByUuid(uuid))!;
    expect(parsePhotoMeta(after.photoMeta).map((p) => p.file),
        contains(saved.file),
        reason: 'DB photo_meta 未变（取消）');
  });

  testWidgets('CR-B3-006 编辑删照片后保存：保存成功后才清文件', (tester) async {
    final store = MemPhotoStore();
    final saved = await store.save(kTinyPng, ext: 'png');
    final (uuid, item) = await _insertItemWithPhoto(db, saved);

    await pumpFormDialogHost(tester, db, ItemFormDialog(existing: item),
        photoStore: store);
    await _deletePhotoInPreview(tester);
    await tester.tap(find.text('更新'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    expect(await store.exists(saved.file), isFalse,
        reason: '保存成功 → 物理清理已移除照片');
    final after = (await db.itemDao.itemByUuid(uuid))!;
    expect(parsePhotoMeta(after.photoMeta), isEmpty, reason: 'meta 已清空');
  });

}

/// 建一个带一张已持久化照片的物品（返回 uuid 与解码后的实体）。
Future<(String, ItemEntry)> _insertItemWithPhoto(
    AppDb db, SavedPhoto saved) async {
  final cat = (await db.itemDao.watchItemCategories().first).firstWhere((c) =>
      c.ownerId == 'me' && c.kind == 'physical' && c.parentUuid == null);
  final uuid = await db.itemDao.insertItem(
      kind: 'physical',
      name: '旧物品',
      categoryUuid: cat.uuid,
      photoMeta: encodePhotoMeta(
          [ItemPhotoMetaEntry(file: saved.file, fek: saved.fek)]));
  final item = (await db.itemDao.itemByUuid(uuid))!;
  return (uuid, item);
}
