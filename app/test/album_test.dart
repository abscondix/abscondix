/// 相册语义重定义（2026-10-16 2b）回归：album_photos 独立隐私照片库——
/// 每行一张照片（photo_meta 单元素数组）；软删行过滤；删除=软删行+删文件；
/// 业务表照片不进相册（数据源=album_photos 单表）。
library;

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/entities.dart';
import 'package:abscondix/features/items/pages/album_page.dart';
import 'package:abscondix/features/items/photo_service.dart';
import 'package:abscondix/features/items/photo_store.dart';
import 'package:abscondix/features/ledger/providers.dart' show dbProvider;
import 'package:abscondix/features/sync/sync_client.dart';

class _CapturingPhotoService extends PhotoService {
  _CapturingPhotoService(AppDb db)
      : super(db, () async => throw UnimplementedError(), SyncHttpClient());

  final deleted = <String>[];

  @override
  Future<void> delete(ItemPhotoMetaEntry p, {String? groupId}) async =>
      deleted.add(p.file);
}

void main() {
  late AppDb db;
  late ProviderContainer container;

  setUp(() {
    db = AppDb.test(NativeDatabase.memory());
    container = ProviderContainer(overrides: [dbProvider.overrideWithValue(db)]);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<void> putRow(String uuid, String file,
      {bool deleted = false, String createdAt = '2026-10-16T08:00:00Z'}) async {
    await db.rs.put('album_photos', AlbumPhotoEntry(
          uuid: uuid,
          createdAt: createdAt,
          updatedAt: createdAt,
          deleted: deleted,
          photoMeta: encodePhotoMeta([ItemPhotoMetaEntry(file: file)]) ?? '[]',
        ).toWire());
  }

  test('相册数据源=album_photos 单表：活行入册、软删行过滤、业务表不进册',
      () async {
    await putRow('ap1', 'a.png');
    await putRow('ap2', 'b.png', deleted: true); // 软删=不出册
    // 业务照片（items）——即使有 photo_meta 也不进相册（聚合已撤）
    await db.rs.put('items', <String, Object?>{
      'uuid': 'i1',
      'created_at': '2026-10-16T08:00:00Z',
      'updated_at': '2026-10-16T08:00:00Z',
      'deleted': false,
      'kind': 'physical',
      'name': '相机',
      'category_uuid': 'c',
      'photo_meta': encodePhotoMeta(
          [const ItemPhotoMetaEntry(file: 'biz.png')]),
    });

    final entries = await container.read(albumProvider.future);
    expect(entries.length, 1, reason: '活行 1 条；软删行与业务表照片都不进册');
    expect(entries.first.uuid, 'ap1');
    expect(entries.first.photo.file, 'a.png');
    expect(entries.first.monthKey, '2026-10');
  });

  test('删除相册照片=物理删文件+软删行（回收站语义，行可追溯）', () async {
    await putRow('ap1', 'a.png');
    final svc = _CapturingPhotoService(db);

    final entry = (await container.read(albumProvider.future)).first;
    await deleteAlbumPhotoRow(db, svc, entry);

    expect(svc.deleted, ['a.png'], reason: '文件经 PhotoService 统一接口删');
    final row = await db.rs.byUuid('album_photos', 'ap1');
    expect(row?['deleted'], true, reason: '行软删（不物理删——可审计可恢复）');
  });
}
