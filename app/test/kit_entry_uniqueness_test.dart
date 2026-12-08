/// 入口唯一性护栏（2026-10-13 回归修复批建立）：
/// 核心功能的「唯一入口」拍板后，用源码级+UI 级双锁防组页/区页装配时复活。
///
/// 实锚：应急包归物品域是 adf2971 批③拍板（已删干净管理入口+撤 import），
/// 同日更晚的 944a6df（P4b 六组页）装配 safety 组页内容时**未对照同日更早
/// 的拍板**，把管理入口整行复活——双入口发到三端才被用户肉眼发现。
/// 教训：拍板决策散在 commit message 里，后续批次无法机械对照——
/// 本文件就是「归属拍板」的可执行账本（新增归属拍板=加一条断言）。
library;

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/home_shell.dart' show SettingsCenterPage;

import 'helpers.dart';

void main() {
  late AppDb db;
  late ProviderContainer container;

  setUp(() async {
    (db, container) = await bootTestEnv();
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  test('源码锁：设置中心（manage_page.dart）不得引用 openKitPage', () {
    final src = File('lib/features/manage/pages/manage_page.dart')
        .readAsStringSync();
    expect(
      src.contains('openKitPage'),
      isFalse,
      reason: '应急包唯一入口=物品域 segmented 应急包格（adf2971 批③拍板'
          '「数据传承语义归物品域」）。P4b 建组页曾误复活管理一级行（944a6df，'
          '与同日更早拍板冲突的双入口实锚）——要改归属先改拍板，再改本测试。',
    );
  });

  testWidgets('UI 锁：safety 组页不含应急包入口（zh 文案直断言）', (tester) async {
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: testApp(const SettingsCenterPage(fixedSection: 'safety')),
    ));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    // safety 组页内容短（隐私+迁移），无懒加载裁切风险
    expect(find.text('应急包'), findsNothing,
        reason: '应急包入口若回归管理组页即红（唯一入口=物品域格）');
  });
}
