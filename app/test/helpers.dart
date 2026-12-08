import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart'
    show WidgetTester, Finder, expect, fail, find, isFalse, isNull, addTearDown;

import 'package:abscondix/core/ui.dart' show FullscreenFormShell;
import 'package:abscondix/data/seed.dart';
import 'package:abscondix/features/import/bill_import.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/entities.dart';
import 'package:abscondix/features/items/location_dict.dart';
import 'package:abscondix/features/items/photo_store.dart';
import 'package:abscondix/features/items/photo_store_crypto.dart';
import 'package:abscondix/core/crypto/field_cipher.dart';
import 'package:abscondix/features/items/providers.dart'
    show itemPhotoStoreProvider, locationDictProvider, LocationDictNotifier;
import 'package:abscondix/features/sync/sync_client.dart';
import 'package:abscondix/data/schedule_dao.dart' show ScheduleEntry;
import 'package:abscondix/features/schedule/schedule_page.dart'
    show showScheduleFormDialog;
import 'package:abscondix/features/ledger/providers.dart' show dbProvider;
import 'package:abscondix/l10n/app_localizations.dart';
import 'package:abscondix/features/settings/locale_provider.dart'
    show localeProvider, LocaleNotifier;

/// 测试辅助：纯 test() 环境 rootBundle 不可用，业务资产 JSON 直接 File 读。
/// 生产路径走资产加载（core/business_data.dart），此处仅测试注入用。
SeedCatalog loadTestSeedCatalog() {
  final j = jsonDecode(File('assets/config/seed_catalog.json').readAsStringSync())
      as Map<String, dynamic>;
  return SeedCatalog.fromJson(j);
}

LocationSeedCatalog loadTestLocationSeeds() {
  final j = jsonDecode(
          File('assets/config/location_seeds.json').readAsStringSync())
      as Map<String, dynamic>;
  return LocationSeedCatalog.fromJson(j);
}

/// 1x1 透明 PNG（合法图片字节——缩略图/预览 Image.memory 正常解码；
/// ocr_widget_test/item_form_test 共用）。
final Uint8List kTinyPng = Uint8List.fromList(const [
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
  0x0D, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x62, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
  0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]);

/// 弹层表单测试宿主（B3 批去重：form_inline_errors / item_form 共用）：
/// 注入 db + 内存照片存储 + 位置词典，包中文 l10n MaterialApp；
/// [photoStore] 传入可让测试持有存储实例做文件级断言（默认新建 MemPhotoStore）；
/// [fab] 可选挂 FAB（四轮统一律后页内新增钮撤——轻宿主测试走 FAB 打开表单；
/// 回调收到 (context, ref)——ref 由 Consumer 提供）。
/// 返回的 container 由 addTearDown 自动 dispose。
Future<ProviderContainer> pumpFormDialogHost(
    WidgetTester tester, AppDb db, Widget child,
    {ItemPhotoStore? photoStore,
    void Function(BuildContext, WidgetRef)? fab}) async {
  final c = ProviderContainer(overrides: [
    dbProvider.overrideWithValue(db),
    itemPhotoStoreProvider
        .overrideWith((ref) async => photoStore ?? MemPhotoStore()),
    locationDictProvider.overrideWith((ref) => LocationDictNotifier(
        LocationDict(ref.watch(dbProvider), catalog: loadTestLocationSeeds()))),
  ]);
  addTearDown(c.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('zh'),
        home: Scaffold(
          body: child,
          floatingActionButton: fab == null
              ? null
              : Consumer(builder: (ctx, ref, _) =>
                  FloatingActionButton(onPressed: () => fab(ctx, ref))),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle(const Duration(milliseconds: 300));
  return c;
}

BillCatalog loadTestBillCatalog() {
  final j = jsonDecode(File('assets/config/bill_sources.json').readAsStringSync())
      as Map<String, dynamic>;
  return BillCatalog.fromJson(j);
}

// ---------- H2 单表化：records 扫描辅助（替代旧 drift 表直查） ----------

Future<List<Book>> scanBooks(AppDb db) async =>
    [for (final j in await db.rs.scan('books')) Book.fromWire(j)];

Future<List<Category>> scanCategories(AppDb db) async =>
    [for (final j in await db.rs.scan('categories')) Category.fromWire(j)];

Future<List<TransactionEntry>> scanTxns(AppDb db) async =>
    [for (final j in await db.rs.scan('transactions')) TransactionEntry.fromWire(j)];

Future<List<ItemEntry>> scanItems(AppDb db) async =>
    [for (final j in await db.rs.scan('items')) ItemEntry.fromWire(j)];

Future<List<ItemEventEntry>> scanItemEvents(AppDb db) async =>
    [for (final j in await db.rs.scan('item_events')) ItemEventEntry.fromWire(j)];

Future<List<ItemCategory>> scanItemCategories(AppDb db) async =>
    [for (final j in await db.rs.scan('item_categories')) ItemCategory.fromWire(j)];

Future<List<AccountEntry>> scanAccounts(AppDb db) async =>
    [for (final j in await db.rs.scan('accounts')) AccountEntry.fromWire(j)];

// ---------- widget 冒烟照片存储（widget_test 内部件提为共享，2026-09-18） ----------

/// 照片存储测试 fake 公共件（审查 CR-A2-013 去重）：`files` map 的
/// exists/list 实现——收敛各测试 `_MemStore` 的逐字重复（dup 门禁）。
/// 使用类只需提供 [files]（字段或 getter）。
mixin MemPhotoStoreList implements ItemPhotoStore {
  Map<String, Uint8List> get files;

  @override
  Future<bool> exists(String fileName) async => files.containsKey(fileName);

  @override
  Future<List<({String name, DateTime? modified})>> list() async =>
      [for (final k in files.keys) (name: k, modified: null)];

  /// 缩略图 sidecar（验收批 2026-10-18）：与真实 store 同语义——键=
  /// `<file>.thumb.png`；fek 语义不模拟（测试内存态直存直读）
  @override
  Future<Uint8List?> readThumb(String fileName, {String? fek}) async =>
      files[photoThumbName(fileName)];

  @override
  Future<void> writeThumb(String fileName, Uint8List bytes, {String? fek}) async =>
      files[photoThumbName(fileName)] = bytes;
}

/// 内存照片存储（widget 冒烟专用；真实 IO/IndexedDB 实现各有专门测试与人工验收）。
/// **密文语义忠实化（2026-09-08 缩略图回归钉死）**：save 返回伪 FEK，read 对
/// 加密条目必须带 fek 才可读（裸 read 返回 null）——与 IoItemPhotoStore 一致；
/// item_form/exam_photo_section 缩略图漏传 fek 时此冒烟必红。
class MemPhotoStore with MemPhotoStoreList implements ItemPhotoStore {
  final _files = <String, Uint8List>{};
  final _feks = <String, String>{};
  int _n = 0;

  @override
  Map<String, Uint8List> get files => _files;

  @override
  Future<SavedPhoto> save(Uint8List bytes, {required String ext}) async {
    final name = 'test-${_n++}.$ext';
    _files[name] = bytes;
    _feks[name] = 'sim-fek-$name';
    return SavedPhoto(file: name, fek: _feks[name]);
  }

  @override
  Future<Uint8List?> read(String fileName, {String? fek}) async {
    if (!_files.containsKey(fileName)) return null;
    final needsFek = _feks[fileName];
    if (needsFek != null && fek == null) return null; // 加密条目裸读=不可见
    return _files[fileName];
  }

  @override
  Future<void> delete(String fileName) async {
    _files.remove(fileName);
    _files.remove(photoThumbName(fileName)); // sidecar 连带（真实语义）
    _feks.remove(fileName);
  }

  @override
  Future<void> wipeAll() async => _files.clear();

  @override
  Future<void> writeRaw(String fileName, Uint8List bytes) async {
    if (fileName.length != 64 || !RegExp(r'^[a-f0-9]{64}$').hasMatch(fileName)) {
      throw ArgumentError('writeRaw 仅接受 64 位小写十六进制文件名');
    }
    _files[fileName] = bytes;
  }
}

/// 照片按需拉取防御兜底（widget 冒烟共享件：任何网络调用=测试写错——
/// widget_test 内部件提共享，2026-09-18）
/// 旧 server 的 digest 语义（404）——测试假客户端共用（2026-10-29 B6：
/// 各文件复制同段兜底=dup-blocks 违规，抽统一件）。
mixin OldServerPullDigest implements E2eeApiClient {
  @override
  Future<({int rows, int bytes, String? maxUpdatedAt})> pullDigest(
      Uri base, String token, {List<String>? tables}) async {
    throw SyncApiException('旧服务器无 digest 路由', status: 404);
  }
}

class NoopPhotoClient with OldServerPullDigest implements E2eeApiClient {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw StateError('widget 冒烟不应触发照片网络: ${invocation.memberName}');
}


/// 测试用 MaterialApp 壳（zh + l10n 委托；CR-B2 测试补强批公共件——
/// export_ui_test / manage_sections_test 等的宿主样板收敛单点）。
Widget testApp(Widget home) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('zh'),
      home: home,
    );

/// 标准测试环境（2026-09-29 冗余收敛批）：原本 12 行 setUp 样板散在 10+
/// 文件——收敛为唯一入口。行为按参数开闭：
/// - [items]=false：跳过物品种子（纯记账用例）
/// - [privacyAsked]：预设「隐私首问已示」（缺省 true——弹窗会挡住整页）
/// - [healthConsent]：预设健康知情同意（健康域用例）
/// - [locale]：null 则不设 ui_locale（测系统语言回落）；缺省 'zh'
/// - [extraOverrides]：追加 override（照片内存 store 等）
/// 返回 (db, container)；tearDown 需 container.dispose() + db.close()。
Future<(AppDb, ProviderContainer)> bootTestEnv({
  bool items = true,
  bool privacyAsked = true,
  bool healthConsent = false,
  String? locale = 'zh',
  List<Override> extraOverrides = const [],
}) async {
  final db = AppDb.test(NativeDatabase.memory());
  if (locale != null) await db.setMeta('ui_locale', locale);
  if (privacyAsked) await db.setMeta('privacy_first_ask_shown', '1');
  if (healthConsent) await db.setMeta('health_consent', '1');
  final cat = loadTestSeedCatalog();
  await seedIfEmpty(db, lang: locale ?? 'zh', catalog: cat);
  if (items) await seedItemsIfEmpty(db, lang: locale ?? 'zh', catalog: cat);
  final container = ProviderContainer(overrides: [
    dbProvider.overrideWithValue(db),
    if (locale != null)
      localeProvider.overrideWith((ref) =>
          LocaleNotifier(ref.watch(dbProvider), initial: Locale(locale))),
    ...extraOverrides,
  ]);
  return (db, container);
}

// ---------- 窄屏交互导航件（2026-09-29 交互态批：narrow_audit 内部件提共享） ----------

/// 有界 settle（审计专用）：向导/弹层可能含无限动画（indeterminate 进度等），
/// pumpAndSettle 会永不收敛（默认 10min 超时=假死）——固定泵次数终止。
Future<void> settleBounded(WidgetTester tester,
    [int times = 8, Duration step = const Duration(milliseconds: 120)]) async {
  for (var i = 0; i < times; i++) {
    await tester.pump(step);
  }
}

/// 滚动直到目标可见再点（长列表在 320px 需滚动可达）；未找到时转储当前页面
/// 文本自诊断（避免"Bad state: No element"无从排查）。双向搜索：先向下滚，
/// 找不到再向上滚回来（ListView 惰性构建——目标在视口外时 widget 不存在，
/// 单向滚会滚过头永远找不到）。
Future<void> scrollAndTap(WidgetTester tester, Finder f) async {
  // 拖拽目标：优先 ListView，退而 SingleChildScrollView（指标视图根是横滚
  // chips + 竖滚列表混合；无任何滚动容器时转储诊断而非 .first 崩掉）
  Finder scrollOf() {
    if (find.byType(ListView).evaluate().isNotEmpty) {
      return find.byType(ListView).first;
    }
    if (find.byType(SingleChildScrollView).evaluate().isNotEmpty) {
      return find.byType(SingleChildScrollView).first;
    }
      throw StateError('页面无滚动容器（ListView/SingleChildScrollView 均缺）');
  }
  var found = false;
  outer:
  for (final dir in [-260.0, 260.0]) {
    for (var i = 0; i < 12; i++) {
      if (f.evaluate().isNotEmpty) {
        found = true;
        break outer;
      }
      await tester.drag(scrollOf(), Offset(0, dir));
      await tester.pumpAndSettle(const Duration(milliseconds: 250));
    }
  }
  if (f.evaluate().isNotEmpty) found = true;
  if (!found) {
    final texts = find
        .byType(Text)
        .evaluate()
        .map((e) => (e.widget as Text).data)
        .whereType<String>()
        .take(20)
        .join(' | ');
    fail('滚动未找到 $f\n当前页面文本：$texts');
  }
  // f 可能多命中（块头/tile/弹层同名）——ensureVisible/tap 都要单元素
  final target = f.first;
  await tester.ensureVisible(target);
  await tester.pumpAndSettle(const Duration(milliseconds: 250));
  await tester.tap(target);
  await tester.pumpAndSettle(const Duration(milliseconds: 500));
}

/// 溢出断言：RenderFlex overflow 在 widget 测试里表现为 exception——收网判空。
void noOverflow(WidgetTester tester, String where, String tag) {
  expect(tester.takeException(), isNull,
      reason: '$where（$tag）存在布局溢出，见上方输出');
}

/// 点顶部遮罩关闭弹层（Dialog/sheet 吃 barrier tap）。
/// 兜底：FormSheet（isScrollControlled+useSafeArea）实测 barrier tap 偶不弹回
/// （2026-09-29 交互态批实锚）——检测仍有弹层在台面上时走系统返回键语义。
/// 验收批 2026-10-19：检测扩 skipOffstage:false（FormSheet(useSafeArea) 的
/// barrier 不含状态栏区→tapAt(y=12) 落空，且残留 route 常处 offstage 段
/// ——默认 find 探不到导致兜底不触发、残留挡后续 tap 实锚）。
Future<void> closeTop(WidgetTester tester, double w) async {
  await tester.tapAt(Offset(w / 2, 12));
  await settleBounded(tester, 4);
  bool modalOpen() =>
      find.byType(BottomSheet, skipOffstage: false).evaluate().isNotEmpty ||
      find.byType(AlertDialog, skipOffstage: false).evaluate().isNotEmpty ||
      // 2026-11-12 弹窗全屏化：表单族弹层=Scaffold 壳（非 BottomSheet/
      // AlertDialog）——补壳特征（公开类，core/ui.dart）
      find.byType(FullscreenFormShell, skipOffstage: false)
          .evaluate()
          .isNotEmpty;
  if (modalOpen()) {
    await tester.binding.handlePopRoute();
    await settleBounded(tester, 4);
  }
  expect(modalOpen(), isFalse, reason: '弹层应已关闭（barrier+back 双路径）');
}

/// 日程表单测试宿主（2026-10-06 B7-021 批抽公共件——reboot_hint/schedule_ui
/// 共用，dup-blocks 治本）：按钮开新增/编辑弹层（existing 非空=编辑预填）。
Widget scheduleFormHost(ProviderContainer container, {ScheduleEntry? existing}) =>
    UncontrolledProviderScope(
      container: container,
      child: testApp(Scaffold(
        body: Builder(
          builder: (ctx) => Center(
            child: TextButton(
              onPressed: () => showScheduleFormDialog(ctx, existing: existing),
              child: const Text('open'),
            ),
          ),
        ),
      )),
    );

/// 字节序列包含（备份密文明文泄漏断言用——密文二进制不做 String 往返）：
/// hay 中是否含 needle 连续字节段。
bool containsBytes(Uint8List hay, List<int> needle) {
  outer:
  for (var i = 0; i + needle.length <= hay.length; i++) {
    for (var j = 0; j < needle.length; j++) {
      if (hay[i + j] != needle[j]) continue outer;
    }
    return true;
  }
  return false;
}

/// FEK 加密内存 photo store（photo_blob_sync/photo_service 共用——dup 闸执法）
class FakeFekMemStore implements ItemPhotoStore {
  FakeFekMemStore(this.cipherGetter);

  final Future<FieldCipher?> Function()? cipherGetter;
  final files = <String, Uint8List>{};
  int _n = 0;

  @override
  Future<SavedPhoto> save(Uint8List bytes, {required String ext}) async {
    final cipher = await cipherGetter?.call();
    if (cipher != null) {
      final (fileBytes, fileName, fekEnv) =
          await PhotoFekCodec(cipher).encrypt(bytes);
      files[fileName] = fileBytes;
      return SavedPhoto(file: fileName, fek: fekEnv);
    }
    final name = 'plain-${_n++}.$ext';
    files[name] = bytes;
    return SavedPhoto(file: name);
  }

  @override
  Future<Uint8List?> read(String fileName, {String? fek}) async {
    final b = files[fileName];
    if (b == null) return null;
    if (fek == null) return b;
    final cipher = await cipherGetter?.call();
    if (cipher == null) return null;
    return PhotoFekCodec(cipher).decrypt(b, fek);
  }

  @override
  Future<void> delete(String fileName) async {
    files.remove(fileName);
    files.remove(photoThumbName(fileName)); // sidecar 连带（真实语义）
  }

  /// 缩略图 sidecar（验收批 2026-10-18）：与生产同语义——sealWith 同 fek
  /// 加密落 `<file>.thumb.png` 键（thumb_of 回归测试依赖真实加解密路径）
  @override
  Future<Uint8List?> readThumb(String fileName, {String? fek}) async {
    final b = files[photoThumbName(fileName)];
    if (b == null) return null;
    if (fek == null) return b;
    final cipher = await cipherGetter?.call();
    if (cipher == null) return null;
    try {
      return await PhotoFekCodec(cipher).decrypt(b, fek);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> writeThumb(String fileName, Uint8List bytes, {String? fek}) async {
    if (fek == null) {
      files[photoThumbName(fileName)] = bytes;
      return;
    }
    final cipher = await cipherGetter?.call();
    if (cipher == null) return;
    files[photoThumbName(fileName)] =
        await PhotoFekCodec(cipher).sealWith(bytes, fek);
  }

  @override
  Future<bool> exists(String fileName) async => files.containsKey(fileName);

  @override
  Future<void> wipeAll() async => files.clear();

  /// list() 返回的时间（CR-A2-013 GC 测试注入；null=无时间信息）
  DateTime? listModified;

  @override
  Future<List<({String name, DateTime? modified})>> list() async =>
      [for (final k in files.keys) (name: k, modified: listModified)];

  @override
  Future<void> writeRaw(String fileName, Uint8List bytes) async {
    if (fileName.length != 64 || !RegExp(r'^[a-f0-9]{64}$').hasMatch(fileName)) {
      throw ArgumentError('writeRaw 仅接受 64 位小写十六进制文件名');
    }
    files[fileName] = bytes;
  }
}
