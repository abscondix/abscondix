/// 布局编辑器滚动（批A3 验收实锚：iPhone 只显 7 项且不可滚——条目数
/// 超弹窗高时必须可上下滑动看到全部）。
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/ui.dart' show LayoutEditItem, showLayoutEditor;
import 'package:abscondix/l10n/app_localizations.dart';

void main() {
  testWidgets('小视口 12 项：可滚动看到尾项（滚动回归钉死）', (tester) async {
    // 模拟 iPhone 级视口（逻辑 390×700）
    tester.view.physicalSize = const Size(390, 700);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('zh'),
      home: const Scaffold(body: SizedBox()),
    ));

    final items = [for (var i = 0; i < 12; i++) 'cat$i'];
    // ignore: unawaited_futures
    showLayoutEditor(
      tester.element(find.byType(Scaffold)),
      title: '资料分类顺序',
      all: [for (final id in items) LayoutEditItem(id, '条目$id')],
      layout: items,
      useDefault: false,
      lockedIds: const {},
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    // 视口内只有部分条目（390×700 实测 8 项——用户 iPhone 7 项同源）
    // 首屏看不到尾项
    expect(find.text('条目cat11'), findsNothing, reason: '尾项初始在视口外');
    // 滚动到尾——ReorderableListView 自管滚动
    await tester.drag(find.text('条目cat0'), const Offset(0, -600));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.text('条目cat11'), findsOneWidget, reason: '滚后尾项可见');

    // 确定按钮恒可见（统一弹窗容器保证）
    expect(find.text('确定'), findsOneWidget);
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.text('条目cat11'), findsNothing, reason: '弹窗已关');
  });
}
