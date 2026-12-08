/// 保险库并入物品域（2026-09-11）widget 冒烟：kind 行「保险库」chip 进入保险库形态，
/// 锁语义原样——E2EE 未启用（内存库默认）不出锁门：空库=空态 vltEmpty，有条目=
/// 明文警告 vltPlainWarning notice；保险库形态区块内新增（全局 Quick Capture
/// 角标常驻），「全部」chip 点回物品列表；窄视口 390x844 无溢出。
/// （照 widget_test.dart 的容器/种子模式；视口助手复用 wideViewport/narrowViewport）
library;

import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/seed.dart';
import 'package:abscondix/features/items/photo_service.dart';
import 'package:abscondix/features/items/photo_store.dart'
    show ItemPhotoMetaEntry, ItemPhotoStore;
import 'package:abscondix/features/items/providers.dart' show photoServiceProvider;
import 'package:abscondix/features/ledger/providers.dart';
import 'package:abscondix/features/settings/locale_provider.dart';
import 'package:abscondix/features/sync/sync_client.dart' show SyncHttpClient;
import 'package:abscondix/main.dart';
import 'helpers.dart';
import 'narrow_smoke_test.dart' show narrowViewport;
import 'widget_test.dart' show wideViewport;

/// 记录删除调用的照片服务（B5-017 回归——不触达真实存储/网络）。
class _RecordingPhotoService extends PhotoService {
  _RecordingPhotoService(AppDb db) : super(db, _noStore, SyncHttpClient());

  static Future<ItemPhotoStore> _noStore() async =>
      throw UnimplementedError('测试不应触达照片存储');

  final deleted = <String>[];

  @override
  Future<void> delete(ItemPhotoMetaEntry p, {String? groupId}) async =>
      deleted.add(p.file);
}

void main() {
  late AppDb db;
  late ProviderContainer container;
  late _RecordingPhotoService photoFake;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
    // 词典播种语言跟随 ui_locale（测试系统 en，显式中文用户）
    await db.setMeta('ui_locale', 'zh');
    // 跳过隐私首开引导（新库必弹对话框会挡住导航点击）
    await db.setMeta('privacy_first_ask_shown', '1');
    await seedIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    await seedItemsIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    photoFake = _RecordingPhotoService(db);
    container = ProviderContainer(overrides: [
      dbProvider.overrideWithValue(db),
      localeProvider.overrideWith((ref) =>
          LocaleNotifier(ref.watch(dbProvider), initial: const Locale('zh'))),
      photoServiceProvider.overrideWithValue(photoFake),
    ]);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container, child: const AbscondixApp()));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
  }

  /// 经导航（宽屏 Rail / 窄屏 Bar）进物品页——descendant 定位防撞页内同名
  /// 文本（仪表盘物品卡 / AppBar 标题与导航项同名）
  Future<void> gotoItems(WidgetTester tester) async {
    final nav = find.byType(NavigationRail).evaluate().isNotEmpty
        ? find.byType(NavigationRail)
        : find.byType(NavigationBar);
    await tester.tap(find.descendant(of: nav, matching: find.text('物品')).first);
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
  }

  /// 物品页 → segmented 点「保险库」格 → 保险库形态（P3 一级化：
  /// label 带计数「保险库 N」——containing 匹配）
  Future<void> enterVaultMode(WidgetTester tester) async {
    await gotoItems(tester);
    await tester.tap(find.textContaining('保险库'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
  }

  /// Quick Capture 加物品角标（2026-09-18 交互 P1：页面 FAB 已撤，全局角标承载）
  Finder itemBadge() => find.byTooltip('加物品');

  testWidgets('物品页 kind 行含「保险库」chip；点击进入保险库形态（E2EE 关闭→空态而非锁门）',
      (tester) async {
    wideViewport(tester);
    await pumpApp(tester);
    await gotoItems(tester); // IndexedStack 非活动页 offstage——find 默认跳过

    expect(find.textContaining('保险库'), findsOneWidget,
        reason: 'P3 一级 segmented 格（带计数）');
    expect(itemBadge(), findsOneWidget, reason: 'Quick Capture 加物品角标在');

    await tester.tap(find.textContaining('保险库'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));

    // E2EE 未启用：不出锁门，直接空态（vltEmpty）
    expect(find.textContaining('保险箱是空的'), findsOneWidget, reason: '批B 收纳空态');
    expect(find.text('保险库已锁定——输入主口令解锁'), findsNothing,
        reason: 'E2EE 关闭不锁门（锁门只属 E2EE 启用态）');
    // 批B 收纳化：FAB 主钮=挑选拌入（原「新增条目」语义退役——空态无
    // 动作按钮，四轮律指路 FAB）
    expect(find.byTooltip('加保险库条目'), findsOneWidget,
        reason: 'FAB 主钮=挑选拌入（上下文感知）');
    expect(itemBadge(), findsNothing, reason: '保险箱形态无加物品角标（让位语义）');
  });

  testWidgets('保险库形态：segmented 切回「物品」格回物品列表（P3 一级化——原「返回物品」动作行退役）',
      (tester) async {
    wideViewport(tester);
    await pumpApp(tester);
    await enterVaultMode(tester);
    expect(find.textContaining('保险箱是空的'), findsOneWidget, reason: '批B 收纳空态');
    // 批B：固定新增入口随收纳化退役（挑选拌入走 FAB）

    // 空态物品数=0：segmented「物品 0」格精确匹配切回
    // 空态实物格（kind 升一级后无「物品 N」总格——第一 kind 格切回）
    await tester.tap(find.text('实物'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));

    // 回物品列表：kind chips 与空态文案恢复
    expect(find.text('实物'), findsOneWidget);
    expect(find.text('虚拟'), findsOneWidget);
    expect(find.text('暂无物品，点 + 新增'), findsOneWidget);
    expect(find.textContaining('保险箱是空的'), findsNothing);
  });

  testWidgets('保险箱收纳化（批B）：FAB 挑选拌入 → 箱内显示 → 资料页隐藏',
      (tester) async {
    wideViewport(tester);
    await pumpApp(tester);
    // 造一条资料条目（地点）+ 一条 vault 条目
    await db.placeFavDao.insert(name: '挪入测试点');
    await db.vaultDao.insertEntry(
        site: '挪入测试站', username: 'u', password: 'p');
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    await enterVaultMode(tester);
    expect(find.textContaining('保险箱是空的'), findsOneWidget,
        reason: '批B 收纳空态（原凭据列表撤）');

    // FAB（挑选拌入）→ 选择器 → 点「挪入测试点」
    await tester.tap(find.byTooltip('加保险库条目'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.textContaining('挑选条目挪入保险箱'), findsOneWidget);
    await tester.tap(find.text('挪入测试点'));
    await tester.pumpAndSettle(const Duration(milliseconds: 500));

    // 箱内显示（来源+挪入日期）
    expect(find.text('挪入测试点'), findsOneWidget, reason: '箱内列表显示');
    final members = await db.vaultMemberDao.watchAll().first;
    expect(members, hasLength(1));
    expect(members.single.table, 'place_favs');
    expect(tester.takeException(), isNull);
  });

  testWidgets('窄视口 390x844：物品页切保险箱（收纳空态）无布局溢出', (tester) async {
    narrowViewport(tester);
    await pumpApp(tester);
    await enterVaultMode(tester);

    expect(find.textContaining('保险箱是空的'), findsOneWidget, reason: '批B 收纳空态');
    expect(tester.takeException(), isNull,
        reason: '390px 窄屏保险箱形态存在布局溢出，见上方输出');
  });

  testWidgets('B5-017：删除条目回收证件照 blob（批B 改道资料页编辑弹窗）',
      (tester) async {
    final uuid = await db.vaultDao.insertEntry(
        site: '证件',
        username: '张三',
        password: '110101199001011234',
        entryType: 'id_card',
        photoMeta: jsonEncode([
          {'file': 'pf_id.jpg', 'fek': 'aa'}
        ]));
    wideViewport(tester);
    await pumpApp(tester);

    // 批B：vault 条目管理在资料页（保险箱=收纳容器）——资料格行点击=编辑
    await gotoItems(tester);
    await tester.tap(find.textContaining('资料'));
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    expect(find.text('证件'), findsOneWidget, reason: '资料页证件段');
    await tester.tap(find.text('证件'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    await tester.tap(find.widgetWithText(TextButton, '删除'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));

    expect(photoFake.deleted, ['pf_id.jpg'], reason: 'blob 随条目删除回收');
    expect(await db.vaultDao.entryByUuid(uuid), isNotNull,
        reason: '软删保留物理行（不物理删）');
    expect(await db.vaultDao.watchEntries().first, isEmpty,
        reason: '条目已软删（资料页不再显示）');
    expect(tester.takeException(), isNull);
  });
}
