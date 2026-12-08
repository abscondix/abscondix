/// 指标趋势速览卡（2026-09-25 全流程检验批）：
/// ① sparkBlocks 纯函数（min-max 归一块字符）
/// ② HealthMetricsView 趋势卡：可数值化类型成条（旧→新）、
///    血压等文本值类型整行不参与、不足 2 点不参与。
library;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/ui.dart' show sparkBlocks;
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/health/metrics_view.dart';
import 'package:abscondix/features/ledger/providers.dart' show dbProvider;
import 'package:abscondix/l10n/app_localizations.dart';

void main() {
  group('sparkBlocks 纯函数', () {
    test('空/单点/全相同', () {
      expect(sparkBlocks(const []), '');
      expect(sparkBlocks(const [5]), '▄');
      expect(sparkBlocks(const [3, 3, 3]), '▄▄▄');
    });

    test('单调上升 → 左低右高全幅', () {
      final s = sparkBlocks([0, 1, 2, 3, 4, 5, 6, 7]);
      expect(s, startsWith('▁'));
      expect(s, endsWith('█'));
      expect(s, hasLength(8));
    });

    test('下降与回升', () {
      // 7,0,7 → 高-低-高
      expect(sparkBlocks([7, 0, 7]), '█▁█');
      expect(sparkBlocks([0, 7, 0]), '▁█▁');
    });
  });

  group('趋势速览卡（widget）', () {
    late AppDb db;

    setUp(() async {
      db = AppDb.test(NativeDatabase.memory());
      await db.setMeta('ui_locale', 'zh');
    });

    tearDown(() async {
      await db.close();
    });

    Future<void> pump(WidgetTester tester) async {
      final c = ProviderContainer(overrides: [dbProvider.overrideWithValue(db)]);
      addTearDown(c.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('zh'),
            home: const Scaffold(body: HealthMetricsView()),
          ),
        ),
      );
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
    }

    testWidgets('体重 4 点成条 + 最近值展示；血压文本值整行不参与', (tester) async {
      // 旧→新写入（DAO 按日期倒序返回）
      for (final (i, v) in ['60.0', '61.0', '60.5', '62.0'].indexed) {
        await db.healthDao.insertMetric(
            date: '2026-09-2${i + 1}', type: 'weight', value: v);
      }
      await db.healthDao.insertMetric(
          date: '2026-09-24', type: 'bp', value: '120/80');
      await db.healthDao.insertMetric(
          date: '2026-09-25', type: 'bp', value: '118/76');

      await pump(tester);

      expect(find.text('趋势速览'), findsOneWidget, reason: '卡片标题');
      expect(find.text('62.0 kg'), findsWidgets,
          reason: '最近值+单位（趋势卡与记录行同款格式；CR-B4-014 空格统一）');
      expect(find.textContaining('▁'), findsOneWidget, reason: '趋势条渲染');
      // 血压行不参与（value 非数值）——趋势卡内不得出现血压标签与“120/80”
      expect(find.text('120/80'), findsNothing);
      // 血压不成条：卡片行数=1（只有体重）——以“118/76”最近值也不出现佐证
      expect(find.text('118/76'), findsNothing, reason: '文本值类型不成条');
    });

    testWidgets('单点类型不参与（不足 2 点）', (tester) async {
      await db.healthDao
          .insertMetric(date: '2026-09-25', type: 'hr', value: '72');
      await pump(tester);
      expect(find.text('趋势速览'), findsNothing, reason: '无可成条类型时整卡不渲染');
    });
  });
}
