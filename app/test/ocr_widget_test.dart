/// 转文字 OCR（2026-09-10 通宵批 S3）：widget 冒烟——fake recognizer 三态
/// （文本/空/异常）× UI 入口门控（supported=false 无入口；VM 走真实平台工厂
/// =io/Windows→false，同时钉死"VM 测试不可触 ML Kit"红线）。
library;

import 'dart:convert';
import 'dart:typed_data';

import 'helpers.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/seed.dart';
import 'package:abscondix/features/items/attachment_field.dart';
import 'package:abscondix/features/health/ocr/text_recognizer.dart';
import 'package:abscondix/features/items/photo_service.dart';
import 'package:abscondix/features/items/photo_store.dart';
import 'package:abscondix/features/items/providers.dart';
import 'package:abscondix/features/ledger/providers.dart';
import 'package:abscondix/features/settings/locale_provider.dart';
import 'package:abscondix/features/sync/sync_client.dart';
import 'package:abscondix/main.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'widget_test.dart' show wideViewport, navTab;

/// fake 识别器：行为注入（文本/空串/null=异常三态）
class _FakeRecognizer extends TextRecognizer {
  _FakeRecognizer(this._behavior);
  final Future<String?> Function(Uint8List) _behavior;

  @override
  bool get supported => true;

  @override
  Future<String?> recognize(Uint8List imageBytes) => _behavior(imageBytes);
}

/// 照片按需拉取防御兜底：测试照片全部本地命中，任何网络调用=测试写错
class _NoopClient with OldServerPullDigest implements E2eeApiClient {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw StateError('测试照片应本地命中，不应触发网络: ${invocation.memberName}');
}

/// 内存照片存储（密文语义忠实：加密条目须带 fek 才可读；同 widget_test._MemPhotoStore）
class _MemPhotoStore with MemPhotoStoreList implements ItemPhotoStore {
  final _files = <String, Uint8List>{};
  final _feks = <String, String>{};
  int _n = 0;

  @override
  Map<String, Uint8List> get files => _files;

  @override
  Future<SavedPhoto> save(Uint8List bytes, {required String ext}) async {
    final name = 'ocr-${_n++}.$ext';
    _files[name] = bytes;
    _feks[name] = 'sim-fek-$name';
    return SavedPhoto(file: name, fek: _feks[name]);
  }

  @override
  Future<Uint8List?> read(String fileName, {String? fek}) async {
    if (!_files.containsKey(fileName)) return null;
    if (_feks[fileName] != null && fek == null) return null;
    return _files[fileName];
  }

  @override
  Future<void> delete(String fileName) async {
    _files.remove(fileName);
    _feks.remove(fileName);
  }

  @override
  Future<void> wipeAll() async => _files.clear();

  @override
  Future<void> writeRaw(String fileName, Uint8List bytes) async {
    _files[fileName] = bytes;
  }
}

void main() {
  late AppDb db;
  late _MemPhotoStore store;
  late ProviderContainer container;
  late String examUuid;
  _FakeRecognizer? ocrFake; // 每用例注入；null=用真实平台工厂（VM→false）

  setUp(() async {
    ocrFake = null;
    db = AppDb.test(NativeDatabase.memory());
    await db.setMeta('ui_locale', 'zh');
    await db.setMeta('privacy_first_ask_shown', '1');
    await db.setMeta('health_consent', '1'); // 越过健康域知情门页
    await seedIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    await seedItemsIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    store = _MemPhotoStore();
    // 预置一条带密文照片的检查记录
    final saved = await store.save(kTinyPng, ext: 'png');
    final photoMeta = jsonEncode([
      {'file': saved.file, 'fek': saved.fek}
    ]);
    examUuid = await db.healthDao.insertExam(
        date: '2026-09-10',
        kind: 'blood',
        org: '体检中心',
        items: '血常规：正常',
        photoMeta: photoMeta);
    container = ProviderContainer(overrides: [
      dbProvider.overrideWithValue(db),
      localeProvider.overrideWith((ref) =>
          LocaleNotifier(ref.watch(dbProvider), initial: const Locale('zh'))),
      itemPhotoStoreProvider.overrideWith((ref) async => store),
      // 统一照片读取（2026-09-10）：本地命中零网络——fake client 仅防御性兜底
      photoServiceProvider.overrideWith(
          (ref) => PhotoService(db, () async => store, _NoopClient())),
      // 惰性：ocrFake 赋值→fake；null→真实条件导出链（VM=io/Windows→supported=false）
      ocrRecognizerProvider
          .overrideWith((ref) => ocrFake ?? createPlatformTextRecognizer()),
    ]);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<void> openExamDialog(WidgetTester tester) async {
    wideViewport(tester);
    await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const AbscondixApp()));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    await tester.tap(navTab('健康'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    // 2c 四格：检查独立格
    await tester.tap(find.text('检查'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    await tester.tap(find.text('体检中心'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    // 2026-10-16 附件统一批：ExamPhotoSection 并入 AttachmentField 统一件
    expect(find.byType(AttachmentField), findsOneWidget);
  }

  /// 点缩略图打开预览大图（照片区第一个 InkWell=照片缩略图，其后是加号占位）
  Future<void> openPreview(WidgetTester tester) async {
    final thumbs = find.descendant(
        of: find.byType(AttachmentField), matching: find.byType(InkWell));
    // 2026-10-24 弹窗统一：详情弹窗限高+内容滚动——缩略图在滚动区
    // 裁剪外时须先滚入再点（y=1271 实锚，视口仅 600）
    await tester.ensureVisible(thumbs.first);
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    await tester.tap(thumbs.first);
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
  }

  testWidgets('supported=true：预览含「转文字」→ 识别 → 确认层 → 写入记录（items 追加+updated_at 推进）', (tester) async {
    const recognized = '血红蛋白 135 g/L';
    ocrFake = _FakeRecognizer((_) async => recognized); // 三态①：文本
    await openExamDialog(tester);
    await openPreview(tester);

    expect(find.text('转文字'), findsOneWidget, reason: 'supported 时入口可见');
    await tester.tap(find.text('转文字'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    // 确认层：标题+可编辑文本（等宽多行 TextField 预填识别结果）
    expect(find.text('识别结果'), findsOneWidget);
    expect(find.text(recognized), findsOneWidget);

    final before = (await db.healthDao.examByUuid(examUuid))!;
    await tester.tap(find.text('写入记录'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    // DB 契约：items 追加 + updated_at 推进（DAO 常规路径）
    final after = (await db.healthDao.examByUuid(examUuid))!;
    expect(after.items, '血常规：正常\n\n$recognized');
    expect(after.updatedAt.compareTo(before.updatedAt) > 0, isTrue);
    // 弹层所见即所得：items 编辑框已含合并文本（确认层关闭后仍可继续编辑）
    expect(find.text('血常规：正常\n\n$recognized'), findsWidgets);
  });

  testWidgets('空识别：轻提示「未识别到文字」，不弹确认层', (tester) async {
    ocrFake = _FakeRecognizer((_) async => ''); // 三态②：空
    await openExamDialog(tester);
    await openPreview(tester);

    await tester.tap(find.text('转文字'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 250)); // SnackBar 迁移帧（2026-11-12 全屏壳）

    expect(find.text('未识别到文字'), findsOneWidget);
    expect(find.text('识别结果'), findsNothing, reason: '不弹确认层');
  });

  testWidgets('识别异常（null）：错误轻提示，不阻断', (tester) async {
    ocrFake = _FakeRecognizer((_) async => null); // 三态③：异常
    await openExamDialog(tester);
    await openPreview(tester);

    await tester.tap(find.text('转文字'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 250)); // SnackBar 迁移帧（2026-11-12 全屏壳）

    expect(find.text('识别失败，重试或手动输入'), findsOneWidget);
    expect(find.text('识别结果'), findsNothing);
  });

  testWidgets('supported=false（VM=io/Windows 平台工厂）：预览无「转文字」入口', (tester) async {
    // 不 override——真实条件导出链：VM 走 ocr_io.dart，Platform.isAndroid=false
    await openExamDialog(tester);
    await openPreview(tester);

    expect(find.text('取消'), findsWidgets, reason: '预览正常打开（取消按钮可见）');
    expect(find.text('转文字'), findsNothing, reason: 'web/desktop 无入口');
    // 且确认全程零平台通道异常（VM 不触 ML Kit 红线）
  });

  // ---- 识别质量反馈（2026-12-06 OCR 反馈批·mailto 方案）----
  // 契约：确认层含「识别不准？反馈改进」链接；首次点击弹知情说明层
  // （确认后记 meta ocr_feedback_ack=1）；二次点击不再弹说明。mailto 的
  // launchUrl 在 VM 测试环境不可用——catch 兜底不抛（断言止于弹层交互）。
  group('识别质量反馈', () {
    Future<void> openOcrConfirm(WidgetTester tester) async {
      ocrFake = _FakeRecognizer((_) async => '血红蛋白 135 g/L');
      await openExamDialog(tester);
      await openPreview(tester);
      await tester.tap(find.text('转文字'));
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
      expect(find.text('识别结果'), findsOneWidget);
    }
  
    testWidgets('确认层含反馈链接（识别结果的直觉位置）', (tester) async {
      await openOcrConfirm(tester);
      expect(find.text('识别不准？反馈改进'), findsOneWidget);
    });
  
    testWidgets('首次点击弹知情说明层；确认后记忆（meta）', (tester) async {
      await openOcrConfirm(tester);
      await tester.tap(find.text('识别不准？反馈改进'));
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
      expect(find.text('反馈改进识别'), findsOneWidget); // 知情说明层出现
      await tester.tap(find.text('继续反馈'));
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
      expect(await db.getMeta('ocr_feedback_ack'), '1'); // 记忆落库
    });
  
    testWidgets('首次取消不记忆；二次进入仍弹说明', (tester) async {
      await openOcrConfirm(tester);
      await tester.tap(find.text('识别不准？反馈改进'));
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
      await tester.tap(find.text('取消').last);
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
      expect(await db.getMeta('ocr_feedback_ack'), isNull); // 取消=不记忆
    });
  
    testWidgets('已记忆后点击不再弹说明层（直达邮件）', (tester) async {
      await db.setMeta('ocr_feedback_ack', '1');
      await openOcrConfirm(tester);
      await tester.tap(find.text('识别不准？反馈改进'));
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
      expect(find.text('反馈改进识别'), findsNothing, reason: '已知情=不再弹说明');
    });
  });
}
