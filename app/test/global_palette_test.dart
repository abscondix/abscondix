import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/brand_mark.dart' show BrandMark;
import 'package:abscondix/core/command_palette.dart';
import 'package:abscondix/core/global_bar.dart';

/// P1 基建件护栏（P1.4 全局条+命令面板）：
/// 零文案参数化契约/统一框结构/盾标点击。
/// 2026-11-21：AI 对话态用例随 AI 模块下线移除（面板回归纯搜索）。
void main() {
  group('DtGlobalBar（律 4 右上角唯一合法内容）', () {
    testWidgets('三件套：搜索条+通知+盾标；文案由外部注入', (tester) async {
      var searched = false, notified = false, badged = false;
      await tester.pumpWidget(MaterialApp(home: Scaffold(
        appBar: DtGlobalBar(
          searchHint: '搜索提示词',
          onSearchTap: () => searched = true,
          onNotificationsTap: () => notified = true,
          hasAlerts: true,
          onBadgeTap: () => badged = true,
        ),
      )));
      expect(find.text('搜索提示词'), findsOneWidget);
      expect(find.byIcon(Icons.notifications_outlined), findsOneWidget);
      // 2026-11-07 图标批：盾形退役 → BrandMark（双凹夹菱品牌标）
      await tester.tap(find.byIcon(Icons.search));
      expect(searched, isTrue);
      await tester.tap(find.byIcon(Icons.notifications_outlined));
      expect(notified, isTrue);
      await tester.tap(find.byType(BrandMark).first);
      expect(badged, isTrue);
    });
  });

  group('DtCommandPalette（律 6 统一框）', () {
    const items = [
      DtPaletteItem('去记账', '域', '跳转', Icons.receipt),
      DtPaletteItem('盒马', '餐饮', '数据', Icons.shopping_cart),
    ];

    testWidgets('空查询展示注入项；动作钮不出现（空输入搜不了）', (tester) async {
      await tester.pumpWidget(MaterialApp(home: Builder(builder: (ctx) {
        return Scaffold(body: TextButton(
          onPressed: () => showDtPalette(ctx,
              items: items,
              onSelect: (_) {},
              searchLabel: '搜索',
              searchHint: 'hint'),
          child: const Text('open'),
        ));
      })));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('去记账'), findsOneWidget);
      expect(find.text('搜索'), findsNothing); // 动作钮=空查询不出现
    });

    testWidgets('输入后搜索钮现：搜索=跳首个过滤命中（回车语义）',
        (tester) async {
      DtPaletteItem? picked;
      await tester.pumpWidget(MaterialApp(home: Builder(builder: (ctx) {
        return Scaffold(body: TextButton(
          onPressed: () => showDtPalette(ctx,
              items: items,
              onSelect: (it) {
                picked = it;
              },
              searchLabel: '搜索',
              searchHint: 'hint'),
          child: const Text('open'),
        ));
      })));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '盒马');
      await tester.pumpAndSettle();
      expect(find.text('搜索'), findsOneWidget);
      await tester.tap(find.text('搜索'));
      await tester.pumpAndSettle();
      expect(picked?.title, '盒马');
    });
  });
}
