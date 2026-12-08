/// 主题与布局自定义（2026-09-11 UI 重设计 P1）持久化测试：
/// 主题四模式 meta ui_theme（仪表盘布局用例随 DashboardPage 撤销退役）。
library;


import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/theme.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/settings/theme_provider.dart';
import 'package:abscondix/main.dart';
import 'helpers.dart';
import 'widget_test.dart' show wideViewport;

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

  testWidgets('主题选择（2026-09-12 改道：widget 层测 notifier 持久化+ThemeData 切换，'
      '管理页展开交互归 ui_selftest——ExpansionTile tap 玄学实锚）', (tester) async {
    wideViewport(tester);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container, child: const AbscondixApp()));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(container.read(themeModeProvider), AppThemeMode.auto,
        reason: '缺省=跟随系统');
    expect(await db.getMeta(kMetaUiTheme), isNull, reason: '未动过不落键');

    // 直调 notifier（=UI 选择层保存路径）
    await container.read(themeModeProvider.notifier).set(AppThemeMode.ink);
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    expect(await db.getMeta(kMetaUiTheme), 'ink', reason: '主题选择持久化');
    final ctx = tester.element(find.byType(Navigator).first);
    expect(Theme.of(ctx).extension<DesignTokens>(), same(DesignTokens.ink));
  });
}
