/// CR-B4-004 回归：共享检查记录的照片读取必须带行 groupId（组作用域）——
/// 旧实现 read(p) 无 groupId → 他端照片云端查询 miss「照片不在本机」。
library;

import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/health/exam_photo_section.dart'
    show discardAddedPhotos;
import 'package:abscondix/features/items/attachment_field.dart';
import 'package:abscondix/features/items/photo_service.dart';
import 'package:abscondix/features/items/photo_store.dart';
import 'package:abscondix/features/items/providers.dart'
    show photoServiceProvider;
import 'package:abscondix/features/sync/sync_client.dart';
import 'package:abscondix/l10n/app_localizations.dart';

class _CapturingPhotoService extends PhotoService {
  // storeGetter 永不被调用（read 被覆写）、client 仅为满足基类构造
  _CapturingPhotoService(AppDb db)
      : super(db, () async => throw UnimplementedError(), SyncHttpClient());

  String? lastGroupId;
  final deleted = <String>[];

  @override
  Future<Uint8List?> read(ItemPhotoMetaEntry p, {String? groupId}) async {
    lastGroupId = groupId;
    return null;
  }

  // 验收批 2026-10-18：格视图走缩略图通道（buildPhotoThumb→thumbOf）——
  // 组作用域断言跟新链路（read 保留给全屏预览路径）
  @override
  Future<Uint8List?> thumbOf(ItemPhotoMetaEntry p, {String? groupId}) async {
    lastGroupId = groupId;
    return null;
  }

  @override
  Future<void> delete(ItemPhotoMetaEntry p, {String? groupId}) async =>
      deleted.add(p.file);
}

void main() {
  testWidgets('CR-B4-004：附件统一区读照片把行 groupId 传给 PhotoService',
      (tester) async {
    final db = AppDb.test(NativeDatabase.memory());
    addTearDown(db.close);
    final svc = _CapturingPhotoService(db);

    await tester.pumpWidget(ProviderScope(
      overrides: [photoServiceProvider.overrideWithValue(svc)],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('zh'),
        home: Scaffold(
          // 2026-10-16 附件统一批：ExamPhotoSection 并入 AttachmentField
          // 统一件——组作用域读路径经 buildPhotoThumb → PhotoService.read
          body: AttachmentField(
            all: const [ItemPhotoMetaEntry(file: 'x.jpg', fek: 'aabb')],
            onAllChanged: (_) {},
            groupId: 'g_shared_1',
          ),
        ),
      ),
    ));
    await tester.pump(); // FutureBuilder 微任务

    expect(svc.lastGroupId, 'g_shared_1',
        reason: '组行照片必须按组作用域读取（否则他端云端 miss）');
  });

  test('CR-B4-013：弹层取消清理只删本次新增照片（持久化基线不动）', () async {
    final db = AppDb.test(NativeDatabase.memory());
    addTearDown(db.close);
    final svc = _CapturingPhotoService(db);

    await discardAddedPhotos(
      svc,
      const [ItemPhotoMetaEntry(file: 'kept.jpg', fek: 'aa')],
      const [
        ItemPhotoMetaEntry(file: 'kept.jpg', fek: 'aa'),
        ItemPhotoMetaEntry(file: 'new1.jpg', fek: 'bb'),
        ItemPhotoMetaEntry(file: 'new2.jpg', fek: 'cc'),
      ],
    );
    expect(svc.deleted, ['new1.jpg', 'new2.jpg'],
        reason: '只回收未持久化的新增照片，基线照不误删');
  });
}
