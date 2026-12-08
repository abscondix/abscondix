/// 搜索面板键盘态回归（2026-10-27 用户实锚）：输入法弹出后面板内容
/// 被折叠不可见且无法滑动——修复=外层 SingleChildScrollView 整体可滚。
/// 本测试钉死：键盘态下面板存在可滚动容器且拖动不炸。
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/command_palette.dart' show DtPaletteItem, showDtPalette;

void main() {
  testWidgets('键盘态：搜索面板内容整体可滚（实锚回归）', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: FilledButton(
              onPressed: () => showDtPalette(
                context,
                items: [
                  for (var i = 0; i < 12; i++)
                    DtPaletteItem(
                      '记录 $i',
                      '副标题 $i',
                      '记录',
                      Icons.receipt_long_outlined,
                    ),
                ],
                onSelect: (_) {},
                searchLabel: '搜索',
                searchHint: '搜索记录…',
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    // 模拟键盘弹出（viewInsets 300 —— 原实现此态下内容被裁且不可滚）
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    // 外层滚动容器在（整体可滑），拖动不炸
    final scrollable = find.byType(SingleChildScrollView);
    expect(scrollable, findsOneWidget, reason: '键盘态外层滚动容器');
    await tester.drag(scrollable, const Offset(0, -120));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    expect(find.text('记录 0'), findsWidgets, reason: '内容仍在（可滑动查看）');
  });
}
