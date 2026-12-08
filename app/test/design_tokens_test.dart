import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/design_tokens.dart';
import 'package:abscondix/core/domain_registry.dart';
import 'package:abscondix/core/segmented.dart';

double _lum(Color c) {
  double ch(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
}

double _contrast(Color fg, Color bg) {
  final a = _lum(fg), b = _lum(bg);
  final hi = math.max(a, b), lo = math.min(a, b);
  return (hi + 0.05) / (lo + 0.05);
}

/// P1 基建件护栏（迁移规划 P1.1-1.3）：
/// ①token 值锁定（律 3「不漂移」——改值必须项目决策，拍板即改测试）
/// ②域注册表断点策略（律 12 架构预留）
/// ③segmented 统一件交互锚（律 6：即时切换/无动画/全圆角）
void main() {
  group('DtColors 色彩值锁定（律 3）', () {
    test('强调色=雾青蓝（三轮拍板定稿值，漂移即红）', () {
      expect(DtColors.tertiary, const Color(0xFF446E88));
    });
    test('primary=品牌锚（2026-10-09 统一验收拍板：轻快绿青——原深绿 1E6B5C 偏暗沉）', () {
      expect(DtColors.primary, const Color(0xFF0FA68A));
    });
    test('警示容器不随强调色（独立 token）', () {
      expect(DtColors.coralContainer, isNot(DtColors.tertiaryContainer));
    });
  });

  group('夜间对比度（2026-10-19 审计，暗色 on* 反转浅色）', () {
    tearDown(() => DtColors.applyBrightness(Brightness.light));

    test('暗色关键文字/容器配对 ≥ WCAG AA 4.5:1', () {
      DtColors.applyBrightness(Brightness.dark);
      expect(_contrast(DtColors.onSecondaryContainer,
              DtColors.secondaryContainer),
          greaterThanOrEqualTo(4.5),
          reason: '选中分段/账本汇总文字不可读');
      expect(_contrast(DtColors.onTertiaryContainer, DtColors.tertiaryContainer),
          greaterThanOrEqualTo(4.5),
          reason: 'AI 按钮文字不可读');
      expect(_contrast(DtColors.onSurface, DtColors.surface),
          greaterThanOrEqualTo(4.5));
      expect(_contrast(DtColors.onSurfaceVariant, DtColors.surfaceContainer),
          greaterThanOrEqualTo(4.5));
    });
  });

  group('DtRadius/DtSpacing 形状与节奏', () {
    test('圆角族五档单调有序', () {
      const r = [DtRadius.small, DtRadius.chip, DtRadius.control, DtRadius.block, DtRadius.card];
      for (var i = 1; i < r.length; i++) {
        expect(r[i] > r[i - 1], isTrue, reason: '圆角族应递增: $r');
      }
    });
  });

  group('断点策略（律 12）', () {
    test('390-420 基线带=compact', () {
      expect(dtBreakpointOf(390), DtBreakpoint.compact);
      expect(dtBreakpointOf(412), DtBreakpoint.compact);
      expect(dtBreakpointOf(420), DtBreakpoint.compact);
    });
    test('600-800=medium（预留未实现）', () {
      expect(dtBreakpointOf(600), DtBreakpoint.medium);
      expect(dtBreakpointOf(799), DtBreakpoint.medium);
    });
    test('800+=expanded（预留未实现）', () {
      expect(dtBreakpointOf(800), DtBreakpoint.expanded);
    });
  });

  group('DomainRegistry 注册表', () {
    test('withDomain 追加注册（新域=一行注册的架构验证）', () {
      const base = <DomainSpec>[];
      final withOne = DomainRegistry.withDomain(base,
          DomainSpec(id: 'x', icon: Icons.apps, selectedIcon: Icons.apps, builder: (_) => const SizedBox()));
      expect(withOne.length, 1);
      expect(withOne.first.id, 'x');
    });
  });

  group('DtSegmented 统一件（律 6 交互锚）', () {
    testWidgets('点击即切换选中（无渐变中间态——v6 实锚锁）', (tester) async {
      var sel = 0;
      await tester.pumpWidget(MaterialApp(
        theme: DtTheme.theme(),
        home: Scaffold(body: Center(child: DtSegmented(
          index: sel, onChanged: (i) => sel = i, labels: const ['A', 'B']))),
      ));
      // 初始 A 选中
      expect(find.widgetWithText(GestureDetector, 'B'), findsOneWidget);
      await tester.tap(find.text('B'));
      await tester.pump(const Duration(milliseconds: 50)); // 短泵：不应有动画期
      expect(sel, 1);
    });

    testWidgets('选中态容器色即时到位（无 AnimatedContainer）', (tester) async {
      await tester.pumpWidget(MaterialApp(
        theme: DtTheme.theme(),
        home: Scaffold(body: Center(child: DtSegmented(
          index: 0, onChanged: (_) {}, labels: const ['A', 'B']))),
      ));
      // 结构断言：无 AnimatedContainer（律 6 禁渐变中间态）
      expect(find.byType(AnimatedContainer), findsNothing);
      expect(find.byType(Container), findsNWidgets(3)); // 外壳+两段
    });
  });
}
