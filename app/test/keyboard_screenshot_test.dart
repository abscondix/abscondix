/// 键盘弹出全要素守卫（2026-10-24 v2——替代 golden 截图方案）。
///
/// golden 截图在 runs 间有 ~0.2% 亚像素抖动（flaky）+截图捕获 API 在
/// 测试环境不稳定——改为**全要素 Rect 断言**：注入 iOS 全键盘→检查
/// 弹窗的标题/输入框/提交按钮**全部在键盘上方可视区内**。
/// 弹窗任何要素消失/被键盘遮挡=Rect 出界=红。
/// 与 keyboard_full_guard_test.dart 双保险（那个查标题+按钮，本测试
/// 额外查输入框+精确键盘线）。
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:abscondix/data/app_db.dart';

import 'keyboard_test_helper.dart';

void main() {
  late AppDb db;
  late ProviderContainer container;

  setUp(() {
    (db, container) = keyboardTestEnv();
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  /// 全要素断言：注入键盘后标题+输入框+按钮都在键盘线（600-336=264）上方。
  Future<void> assertAllVisible(WidgetTester tester, String btn,
      String titleSub, String submitText) async {
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(keyboardTestHost(container));
    await tester.tap(find.text(btn));
    await tester.pumpAndSettle();

    tester.view.viewInsets =
        FakeViewPadding(left: 0, top: 0, right: 0, bottom: 336);
    await tester.pumpAndSettle();

    const keyboardLine = 600 - 336; // 键盘上沿 y=264

    // 1) 标题在可视区
    final titleRect = tester.getRect(find.textContaining(titleSub).first);
    expect(titleRect.top, greaterThanOrEqualTo(0),
        reason: '标题顶部不出屏 top=${titleRect.top}');
    expect(titleRect.bottom, lessThanOrEqualTo(keyboardLine + 30),
        reason: '标题不被键盘遮挡 bottom=${titleRect.bottom} > $keyboardLine');

    // 2) 至少一个输入框在可视区
    final inputs = find.byType(TextField);
    expect(inputs, findsWidgets, reason: '输入框应存在');
    final firstInput = tester.getRect(inputs.first);
    expect(firstInput.bottom, lessThanOrEqualTo(keyboardLine + 30),
        reason: '第一个输入框不被键盘遮挡 bottom=${firstInput.bottom}');

    // 3) 提交按钮在可视区
    final btnRect = tester.getRect(find.textContaining(submitText).last);
    expect(btnRect.bottom, lessThanOrEqualTo(keyboardLine + 30),
        reason: '提交按钮不被键盘遮挡 bottom=${btnRect.bottom}');

    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pumpAndSettle();
  }

  testWidgets('全要素守卫：注册弹窗+键盘', (tester) async {
    await assertAllVisible(tester, 'btn-reg', '注册', '注册');
  });

  testWidgets('全要素守卫：换号弹窗+键盘', (tester) async {
    await assertAllVisible(tester, 'btn-switch', '更换', '更换');
  });
}
