/// 单标签锁回归（2026-10-25 Web Locks 批）：
/// - 拦截页渲染（标题/正文/图标——锁被占时用户所见）
/// - 原生（VM）分支恒放行（io stub 语义钉死）
/// Web 锁竞争逻辑（js_interop）VM 不可跑，浏览器端走 e2e/手动验收。
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/another_tab_page.dart';
import 'package:abscondix/core/single_tab_guard_stub.dart'
    show acquireSingleTabLock;

void main() {
  testWidgets('拦截页：标题+正文+图标（锁被占时止步所见）', (tester) async {
    await tester.pumpWidget(const AnotherTabPage());
    await tester.pumpAndSettle();

    // 独立壳跟随系统 locale（测试环境=en；生产中文浏览器显中文）
    expect(find.text('Already open in another tab'), findsOneWidget);
    expect(find.textContaining('only one tab per browser'), findsOneWidget,
        reason: '引导文案');
    expect(find.byIcon(Icons.tab_outlined), findsOneWidget);
    expect(find.byType(MaterialApp), findsOneWidget, reason: '独立壳不依赖主 app');
  });

  test('原生分支（io stub）恒放行', () async {
    expect(await acquireSingleTabLock(), isTrue,
        reason: 'App 单实例无多标签问题——原生永远拿得到锁');
  });
}
