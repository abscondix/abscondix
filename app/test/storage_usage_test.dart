/// 存储用量卡（2026-10-24 重设计·6 行布局）回归：双列对比（本机/云端）
/// 三行计数+占用空间、云端构成环形图三分项占比、配额总用量行（含不限
/// 分支）、未登录态云端列 '-' + 不可用注脚。
/// 本机列 VM 环境=实测占位（path_provider 缺 plugin→0；records 空库=0）。
library;

import 'dart:math' show pi;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/manage/storage_usage_section.dart'
    show StorageUsageSection, donutArcs;
import 'package:abscondix/features/sync/account_flows.dart' show MyUsage;
import 'package:abscondix/features/sync/sync_providers.dart';
import 'package:abscondix/features/ledger/providers.dart' show dbProvider;
import 'package:abscondix/l10n/app_localizations.dart';

MyUsage _usage({
  int rows = 1200,
  int rowsBytes = 10 << 20,
  int blobs = 34,
  int blobsBytes = 20 << 20,
  int backupFiles = 2,
  int backupBytes = 10 << 20,
  int quotaStorageBytes = 80 << 20,
}) =>
    (
      rows: rows,
      rowsBytes: rowsBytes,
      blobs: blobs,
      blobsBytes: blobsBytes,
      backupFiles: backupFiles,
      backupBytes: backupBytes,
      quotaStorageBytes: quotaStorageBytes,
    );

Future<void> pumpSection(WidgetTester tester, {MyUsage? usage}) async {
  final db = AppDb.test(NativeDatabase.memory());
  addTearDown(db.close);
  final c = ProviderContainer(overrides: [
    dbProvider.overrideWithValue(db),
    myUsageProvider.overrideWith((ref) async => usage),
  ]);
  addTearDown(c.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('zh'),
        home: Scaffold(
            body: ListView(children: [const StorageUsageSection()])),
      ),
    ),
  );
  await tester.pumpAndSettle(const Duration(milliseconds: 300));
}

void main() {
  group('donutArcs 弧段几何（2026-10-24 真机实锚：末段收尾差 π 画成半圈）', () {
    test('均匀三分项：start 依次衔接、sweep=占比×2π、末段收满整圆', () {
      // 25/50/25%（与 widget 用例同数据）
      final arcs = donutArcs([10, 20, 10]);
      expect(arcs.length, 3);
      expect(arcs[0].start, closeTo(-pi / 2, 1e-9));
      expect(arcs[0].sweep, closeTo(pi / 2, 1e-9), reason: '25%');
      expect(arcs[1].sweep, closeTo(pi, 1e-9), reason: '50%');
      // 衔接：前段终点=后段起点；末段终点=整圆收尾角 3π/2
      for (var i = 0; i + 1 < arcs.length; i++) {
        expect(arcs[i].start + arcs[i].sweep, closeTo(arcs[i + 1].start, 1e-9));
      }
      expect(arcs.last.start + arcs.last.sweep, closeTo(-pi / 2 + 2 * pi, 1e-9));
      // 颜色对位：idx 保留原分项索引
      expect([for (final a in arcs) a.idx], [0, 1, 2]);
    });

    test('真机实锚数据：0.5% 末段不得画成半圈', () {
      // 用户 2026-10-24 实测：rows 1% / blobs 99% / backup 0.5%
      // 旧 bug：末段 sweep≈3.2rad（51%）盖掉文件弧——必须 <5%弧
      final arcs = donutArcs([90000, 8500000, 40000]);
      expect(arcs.length, 3);
      expect(arcs.last.sweep, lessThan(0.05), reason: '备份 0.5% 弧长');
      expect(arcs.last.sweep, greaterThan(0.02), reason: '且不可为 0');
      expect(arcs[1].sweep, greaterThan(2 * pi * 0.9), reason: '文件≈99%');
    });

    test('零分项跳过且颜色索引不错位；全零=空', () {
      final arcs = donutArcs([0, 100, 0]);
      expect(arcs.length, 1);
      expect(arcs.single.idx, 1, reason: '唯一非零段保留原索引（文件色）');
      expect(arcs.single.sweep, closeTo(2 * pi, 1e-9));
      expect(donutArcs([0, 0, 0]), isEmpty);
    });
  });

  testWidgets('登录态：四行双列值+环形图三分项占比+配额百分比', (tester) async {
    await pumpSection(tester, usage: _usage());

    expect(find.text('存储用量（本机 / 云端）'), findsOneWidget);
    // 四行：本机实测占位 0 / 云端 mock 值；备份本机恒 -
    expect(find.text('0 / 1200'), findsOneWidget, reason: '记录行');
    expect(find.text('0 / 34'), findsOneWidget, reason: '文件行');
    expect(find.text('- / 2'), findsOneWidget, reason: '备份行（本机无语义）');
    expect(find.text('0.0 MB / 40.0 MB'), findsOneWidget,
        reason: '占用空间：本机占位 / 云端三分项合计');
    // 环形图 + 图例占比（10/20/10 MB → 25/50/25%）
    expect(find.byKey(const ValueKey('storage-pie')), findsOneWidget);
    expect(find.text('40.0 MB'), findsWidgets,
        reason: '环心总量与占用空间行均含');
    // 2026-11-22 合并批：密文图例标签带条数（标签与占比字节分列两个
    // Text——断各自实体）
    expect(find.text('密文记录 · 1200 条'), findsOneWidget,
        reason: '密文图例标签（名称+条数）');
    expect(find.textContaining('25% · 10.0 MB'), findsNWidgets(2),
        reason: '密文与备份同占比（右侧占比+字节列）');
    expect(find.textContaining('50% · 20.0 MB'), findsOneWidget,
        reason: '文件图例');
    // 配额行：40/80 MB → 50%
    expect(find.textContaining('40.0 MB / 80.0 MB'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    // 口径注脚
    expect(find.textContaining('回收站待清行'), findsOneWidget);
  });

  testWidgets('未登录态：云端列 - + 不可用注脚；无环形图/配额行', (tester) async {
    await pumpSection(tester, usage: null);

    expect(find.text('0 / -'), findsNWidgets(2), reason: '记录/文件云端 -');
    expect(find.text('- / -'), findsOneWidget, reason: '备份双 -');
    expect(find.textContaining('云端用量需登录账号'), findsOneWidget);
    expect(find.byKey(const ValueKey('storage-pie')), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('不限配额：总用量行显示（不限）无进度条', (tester) async {
    await pumpSection(tester, usage: _usage(quotaStorageBytes: 0));

    expect(find.textContaining('40.0 MB（不限）'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });
}
