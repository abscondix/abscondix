/// 流水行金额可见性锚（2026-10-02 生产报告调查批）。
///
/// 用户实锚：记账「购物 2225 元」，web 端行内见金额、Android 端行内不见
/// （点进明细两端都见）。narrow_interact 只断言「无溢出异常」不断言「实际
/// 可见」——本文件补可见性锚：窄屏×字体缩放三档下，trailing 金额 Text
/// 必须真实渲染（非零尺寸、paint 范围在屏内）。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/items/photo_service.dart';
import 'package:abscondix/features/items/providers.dart';
import 'package:abscondix/core/theme.dart' show DesignTokensX;
import 'package:abscondix/main.dart';
import 'helpers.dart';
import 'narrow_smoke_test.dart' show narrowViewport;
import 'widget_test.dart' show navTab;

/// 变换感知的全局绘制矩形：FittedBox scaleDown 下的 RenderParagraph.size 是
/// **变换前**自然尺寸（调试实锚 2026-10-02：自然宽 189.5 vs 实绘 160）——
/// 可见性断言必须经 getTransformTo 变换，否则测量虚高、误报出屏。
Rect paintedRect(WidgetTester tester, Finder f) {
  final rb = tester.renderObject<RenderBox>(f);
  return MatrixUtils.transformRect(
      rb.getTransformTo(null), Offset.zero & rb.size);
}

void main() {
  late AppDb db;
  late ProviderContainer container;

  setUp(() async {
    (db, container) = await bootTestEnv(healthConsent: true, extraOverrides: [
      itemPhotoStoreProvider.overrideWith((ref) => MemPhotoStore()),
      photoServiceProvider.overrideWith((ref) => PhotoService(
          db, () async => MemPhotoStore(), NoopPhotoClient())),
    ]);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  for (final (w, s) in [(390.0, 1.0), (320.0, 1.3), (393.0, 2.0)]) {
    final tag = '${w.toInt()}px x$s';
    testWidgets('流水行金额可见[$tag]——购物2225支出 trailing 必须真实渲染',
        (tester) async {
      final book = (await db.ledgerDao.defaultBook())!;
      final nw = DateTime.now();
      final t = DateTime(nw.year, nw.month, 10, 10).toIso8601String();
      await db.rs.put('transactions', {
        'uuid': 'amt-vis-1',
        'owner_id': 'me',
        'book_uuid': book.uuid,
        'category_uuid': 'sc2-e-survival-food',
        'kind': 'expense',
        'amount': 222500,
        'currency': 'CNY',
        'note': null,
        'deleted': false,
        'created_at': t,
        'updated_at': t,
        'occurred_at': t,
      });

      narrowViewport(tester, width: w, scale: s);
      await tester.pumpWidget(
          UncontrolledProviderScope(container: container, child: const AbscondixApp()));
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
      await tester.tap(navTab('记账'));
      await tester.pumpAndSettle(const Duration(milliseconds: 500));

      // trailing 金额整串（expense 前缀 '-' + ¥ 符号 + 两位小数）
      final finder = find.text('-¥2225.00');
      expect(finder, findsOneWidget,
          reason: '[$tag] 行尾金额文本未入树——行组件未渲染金额');

      final rect0 = paintedRect(tester, finder);
      expect(rect0.width, greaterThan(20),
          reason: '[$tag] 金额实绘宽 ${rect0.width}px——被压没');
      expect(rect0.height, greaterThan(4),
          reason: '[$tag] 金额实绘高 ${rect0.height}px——被压没');

      // 颜色可见性锚（2026-10-02 真机实锚：light 主题 textOnAccent=white 画在
      // surface 上→白字白底不可见——find.text 永远测不到颜色，此断言补盲区）：
      // ①支出金额色必须=danger（禁回退 textOnAccent 类「色块上文字色」）
      // ②文字色与 surface 亮度距离必须 > 0.25（主题无关的对比度底线）
      final textWidget = finder.evaluate().single.widget as Text;
      final tctx = tester.element(finder);
      final tokens = tctx.tokens;
      expect(textWidget.style?.color, equals(tokens.danger),
          reason: '[$tag] 支出金额颜色应为 danger（textOnAccent 误用回归）');
      final surface =
          Theme.of(tctx).colorScheme.surface.computeLuminance();
      final textLum = textWidget.style!.color!.computeLuminance();
      // WCAG 对比率（≥3:1 大文本底线；白字白底=1.0 必炸——正是本实锚缺陷）
      final ratio = (surface > textLum
              ? (surface + 0.05) / (textLum + 0.05)
              : (textLum + 0.05) / (surface + 0.05));
      expect(ratio, greaterThan(3.0),
          reason:
              '[$tag] 金额/背景对比率 ${ratio.toStringAsFixed(2)}:1 < 3:1——低对比不可见');

      // paint 范围必须在屏内（变换感知矩形：右缘不越屏、左缘不为负）
      final overlay =
          tester.renderObject<RenderBox>(find.byType(Overlay).first);
      final screen = overlay.size;
      final rect = paintedRect(tester, finder);
      expect(rect.left, greaterThan(0), reason: '[$tag] 金额左缘出屏（负）');
      expect(rect.right, lessThanOrEqualTo(screen.width + 0.5),
          reason: '[$tag] 金额右缘 ${rect.right}px 出屏 ${screen.width}px');
      // 关键：实绘宽度非零（scaleDown 只缩不隐）
      expect(rect.width, greaterThan(20),
          reason: '[$tag] 金额实绘宽 ${rect.width}px——被压没');
    });
  }

  // 账户详情行 + 健康指标行：同族行组件（AmountListRow）在最强失败档的
  // 可见性锚（2026-10-02 治本批；ledger 行已由上面三档覆盖）
  group('行结构治本[320px x1.3]', () {
    testWidgets('账户详情行金额可见——余额副标题+大金额 trailing 不出屏',
        (tester) async {
      final acc = await db.accountDao.insertAccount(
          name: '可见锚账户', kind: 'savings', currency: 'CNY');
      final book = (await db.ledgerDao.defaultBook())!;
      final nw = DateTime.now();
      final t = DateTime(nw.year, nw.month, 10, 10).toIso8601String();
      await db.rs.put('transactions', {
        'uuid': 'amt-vis-acc-1',
        'owner_id': 'me',
        'book_uuid': book.uuid,
        'category_uuid': 'sc2-e-survival-food',
        'kind': 'expense',
        'amount': 222500,
        'currency': 'CNY',
        'account_uuid': acc,
        'note': null,
        'deleted': false,
        'created_at': t,
        'updated_at': t,
        'occurred_at': t,
      });

      narrowViewport(tester, width: 320, scale: 1.3);
      await tester.pumpWidget(
          UncontrolledProviderScope(container: container, child: const AbscondixApp()));
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
      // 2026-10-09 统一验收批：记账区走记账域 gear（根列表行已撤）
      await tester.tap(navTab('记账'));
      await tester.pumpAndSettle(const Duration(milliseconds: 500));
      await tester.tap(find.byTooltip('记账设置'));
      await tester.pumpAndSettle(const Duration(milliseconds: 500));
      await tester.tap(find.text('记账账户')); // 九轮拆分：账户独立直达
      await tester.pumpAndSettle(const Duration(milliseconds: 500));
      await scrollAndTap(tester, find.text('可见锚账户'));
      await tester.pumpAndSettle(const Duration(milliseconds: 500));

      final finder = find.text('-¥2225.00');
      expect(finder, findsOneWidget, reason: '账户详情行金额未入树');
      final overlay =
          tester.renderObject<RenderBox>(find.byType(Overlay).first);
      final rect = paintedRect(tester, finder);
      expect(rect.right, lessThanOrEqualTo(overlay.size.width + 0.5),
          reason:
              '账户详情行金额右缘 ${rect.right}px 出屏 ${overlay.size.width}px');
    });

    testWidgets('指标行数值可见——wrap 语义保留且不出屏', (tester) async {
      final nw = DateTime.now();
      final t = DateTime(nw.year, nw.month, 10).toIso8601String();
      await db.rs.put('health_metrics', {
        'uuid': 'amt-vis-metric-1',
        'owner_id': 'me',
        'date': t.substring(0, 10),
        'type': '血糖',
        'value': '2225.00',
        'note': null,
        'deleted': false,
        'created_at': t,
        'updated_at': t,
      });

      narrowViewport(tester, width: 320, scale: 1.3);
      await tester.pumpWidget(
          UncontrolledProviderScope(container: container, child: const AbscondixApp()));
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
      await tester.tap(navTab('健康'));
      await tester.pumpAndSettle(const Duration(milliseconds: 500));
      // P3 域批：TabBar→DtSegmented（text 直接锚）
      await tester.tap(find.text('指标'));
      await tester.pumpAndSettle(const Duration(milliseconds: 500));

      final finder = find.text('2225.00');
      expect(finder, findsWidgets, reason: '指标数值未入树');
      final overlay =
          tester.renderObject<RenderBox>(find.byType(Overlay).first);
      final rect = paintedRect(tester, finder.first);
      expect(rect.right, lessThanOrEqualTo(overlay.size.width + 0.5),
          reason:
              '指标数值右缘 ${rect.right}px 出屏 ${overlay.size.width}px');
    });
  });
}
