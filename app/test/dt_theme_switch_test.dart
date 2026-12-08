import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/segmented.dart';
import 'package:abscondix/core/theme.dart';

/// 主题切换回归（2026-10-19 DtSegmented 半更新实锚）：
/// MaterialApp.theme 变化时，不依赖 Theme 的纯静态 DtColors 不会触发重绘，
/// 分段控件保持旧亮度色板。修复后本测必须跟随到暗色值。
class _Probe extends StatelessWidget {
  const _Probe();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: DtSegmented(index: 0, onChanged: (_) {}, labels: const ['A', 'B']),
      ),
    );
  }
}

Color? _outerColor(WidgetTester tester) {
  for (final c in tester.widgetList<Container>(find.byType(Container))) {
    final d = c.decoration;
    if (d is BoxDecoration && d.borderRadius == BorderRadius.circular(22)) {
      return d.color;
    }
  }
  return null;
}

void main() {
  testWidgets('主题切换后 DtSegmented 跟随重绘（半更新回归）', (tester) async {
    Widget app(ThemeData theme) => MaterialApp(theme: theme, home: const _Probe());
    await tester.pumpWidget(app(buildAppTheme(AppThemeMode.light, Brightness.light)));
    final light = _outerColor(tester);
    expect(light, const Color(0xFFEBF1ED)); // light surfaceContainer

    await tester.pumpWidget(app(buildAppTheme(AppThemeMode.classic, Brightness.dark)));
    await tester.pump(const Duration(milliseconds: 300)); // 等 Theme 过渡完成
    final dark = _outerColor(tester);
    expect(dark, const Color(0xFF1A201E)); // dark surfaceContainer
  });
}
