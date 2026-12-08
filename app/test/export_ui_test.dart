/// 导出向导 UI 渲染测试（B2-014 向导壳抽象护栏；此前 export 向导无 widget 测试）。
///
/// 与 transfer_ui_test 分工一致：widget 层确定性钉死壳行为
/// （步骤导航 / 取消与执行钮显隐），不触发出包落盘。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/export/outlet.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/manage/export_section.dart';

import 'helpers.dart';

void main() {
  late AppDb db;
  late ProviderContainer container;

  setUp(() async {
    (db, container) = await bootTestEnv(healthConsent: true);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  testWidgets('导出向导：三步壳（范围 9 域 → 格式 3 选+档位 → 执行页）', (tester) async {
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: testApp(Scaffold(
        body: Builder(
          builder: (ctx) => Center(
            child: TextButton(
              onPressed: () => showExportWizard(ctx),
              child: const Text('open'),
            ),
          ),
        ),
      )),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    // 步骤①：范围（P2b 全域 9 勾选：8 内容域默认选+保险库默认不选）
    expect(find.text('数据导出'), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsNWidgets(9));
    expect(find.text('取消'), findsOneWidget);
    expect(find.text('下一步'), findsOneWidget);
    expect(find.text('导出'), findsNothing);

    // 步骤②：格式（数据包/Excel/CSV）+ 数据包档位（完整包默认/仅数据）
    await tester.tap(find.text('下一步'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.byType(RadioListTile<ExportFormat>), findsNWidgets(3));
    expect(find.text('数据包（zip 完整备份）'), findsOneWidget);
    expect(find.byType(RadioListTile<bool>), findsNWidgets(2));
    expect(find.text('完整包（推荐）'), findsOneWidget);
    expect(find.text('下一步'), findsOneWidget);

    // 步骤③：就绪提示 + 执行钮（下一步消失）
    await tester.tap(find.text('下一步'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.text('点击「导出」生成本地文件'), findsOneWidget);
    expect(find.text('下一步'), findsNothing);
    expect(find.text('导出'), findsOneWidget);
  });
}
