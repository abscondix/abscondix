/// 指标编辑全屏壳·取消路径回归钉（2026-11-12 铺开批·聚焦误判实锚：
/// autofocus 触发框架 selection= 曾被裸 listener 误报 dirty，导致取消
/// 弹「放弃修改」——bindTextChangeListeners 过滤 selection-only 变化）。
library;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/ui.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/health/metrics_view.dart';
import 'package:abscondix/l10n/app_localizations.dart';

void main() {
  testWidgets('指标编辑全屏壳：回填态 tap 取消直接关（无放弃确认）',
      (tester) async {
    final db = AppDb.test(NativeDatabase.memory());
    addTearDown(() => db.close());
    final c = ProviderContainer();
    addTearDown(c.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('zh'),
        home: const Scaffold(),
      ),
    ));
    final id = await db.healthDao.insertMetric(
        date: '2026-11-12', type: '餐后两小时血糖', value: '7.8 mmol/L');
    final all = await db.healthDao.watchMetrics().first;
    final entry = all.firstWhere((m) => m.uuid == id);
    final ctx = tester.element(find.byType(Scaffold));
    showMetricFormDialogEx(ctx, entry);
    await tester.pumpAndSettle();
    expect(find.byType(FullscreenFormShell), findsOneWidget);
    await tester.tap(find.text('取消').last);
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(
        find.byType(FullscreenFormShell, skipOffstage: false).evaluate(),
        isEmpty,
        reason: '取消应直接关壳（回填未动=非 dirty）');
    expect(find.text('放弃修改'), findsNothing);
  });
}
