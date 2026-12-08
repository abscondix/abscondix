/// 语言「跟随系统」回归（2026-09-20 用户实锚）：手选 zh/en 后再选
/// 「跟随系统」必须生效——旧代码把 picked=='system' 当取消吞掉。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/main.dart';
import 'package:abscondix/features/settings/locale_provider.dart';
import 'helpers.dart';
import 'widget_test.dart' show settingsBadge;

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

  testWidgets('zh → English → 跟随系统：meta 落 system，UI 回平台语言',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const AbscondixApp()));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    // 语言在「偏好」区页内（2026-09-18 子壳）：盾标 → 偏好 → 语言；
    // 锚点随当前界面语言变（切英文后 '个性化'→'Personalize'、'语言'→'Language'）
    Future<void> openLangDialog(String prefs, String lang) async {
      // P2 壳切换批：旧管理 tab 下线——盾标进设置中心
      await tester.tap(settingsBadge());
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
      await tester.tap(find.text(prefs).first);
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
      await tester.tap(find.text(lang).first);
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
    }

    // ① 切 English（可能出现"重置预置数据"询问——中/英各试一次）
    // 四组重划：外观组名='个性化与 AI'（英文='Personalize & AI'）
    await openLangDialog('个性化', '语言');
    await tester.tap(find.text('English').last);
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    for (final laterLabel in ['暂后', 'Later']) {
      final later = find.text(laterLabel);
      if (tester.any(later)) {
        await tester.tap(later);
        await tester.pumpAndSettle(const Duration(milliseconds: 300));
      }
    }
    // P2 壳切换批：设置中心是 push 路由（压住壳层底栏）——退回壳再断言导航
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('Records'), findsWidgets, reason: '已切英文（navLedger=Records）');

    // ② 再切「跟随系统」——旧 bug 在此吞掉选择（界面已是英文）。
    // 四组重划：语言行在外观与 AI 组页——重新进设置（盾标）→Appearance & AI 组行
    await openLangDialog('Personalize', 'Language');
    await tester.tap(find.text('Follow System').last);
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(await db.getMeta(LocaleNotifier.kMetaUiLocale), 'system',
        reason: 'meta 必须落 system（跟随系统被持久化）');
    // 同上：退回壳再断言（设置页压栈）
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    // 测试环境平台语言=en → 回随系统后界面应为英文
    expect(find.text('Records'), findsWidgets, reason: '跟随系统生效（平台=en → Records）');
  });
}
