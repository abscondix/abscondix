/// 管理页「偏好」入口 → 「语言」行出现（2026-09-18 交互 P1 后语义：根列表
/// tap 进偏好子区页——原 ExpansionTile 展开探针已随折叠分组退役，断言保留
/// 为子壳导航冒烟）。
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/main.dart';
import 'helpers.dart';
import 'widget_test.dart' show wideViewport, settingsBadge;

void main() {
  late AppDb db;
  late ProviderContainer container;

  setUp(() async {
    (db, container) = await bootTestEnv();
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  testWidgets('探针：tap 管理页「偏好」组头 → 组内「语言」行出现（展开）',
      (tester) async {
    wideViewport(tester);
    await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const AbscondixApp()));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));

    // 盾标进设置中心（P2 壳切换批：旧管理 tab 下线）
    await tester.tap(settingsBadge());
    await tester.pumpAndSettle(const Duration(milliseconds: 600));

    // P4b（2026-10-12）：根列表=五组行（组卡直达组页）——外观组页直达断言
    // （原 ExpansionTile 展开探针随组头折叠形态退役）
    expect(find.text('语言'), findsNothing, reason: '根列表无语言行（组页内）');

    await tester.tap(find.text('个性化').last); // .last=组行（外观组页内 tile 同名在前）
    await tester.pumpAndSettle(const Duration(milliseconds: 800));

    expect(find.text('语言'), findsOneWidget,
        reason: '外观组页直达（语言行在）');
  });
}
