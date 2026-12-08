import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:abscondix/core/ui.dart';

void main() {
  testWidgets('AppListTile 渲染图标+文案，点击触发 onTap', (tester) async {
    var tapped = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppListTile(
            icon: Icons.add,
            title: '行标题',
            onTap: () => tapped++,
          ),
        ),
      ),
    );
    expect(find.byIcon(Icons.add), findsOneWidget);
    expect(find.text('行标题'), findsOneWidget);
    await tester.tap(find.text('行标题'));
    await tester.pumpAndSettle();
    expect(tapped, 1, reason: '启用态点击必须回调');
  });

  testWidgets('AppListTile enabled=false 冻结点击', (tester) async {
    var tapped = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppListTile(
            icon: Icons.delete_outline,
            title: '危险行',
            enabled: false,
            onTap: () => tapped++,
          ),
        ),
      ),
    );
    await tester.tap(find.text('危险行'));
    await tester.pumpAndSettle();
    expect(tapped, 0, reason: '禁用态不得触发 onTap');
  });

  testWidgets('AppListTile 长按触发 onLongPress', (tester) async {
    var longPressed = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppListTile(
            icon: Icons.book,
            title: '长按行',
            onLongPress: () => longPressed++,
          ),
        ),
      ),
    );
    await tester.longPress(find.text('长按行'));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(longPressed, 1, reason: '长按手势必须透传');
  });
}
