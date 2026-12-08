/// 全弹窗键盘防遮挡守卫（Rect 断言 + 截图守卫双保险）。
/// - Rect 断言：标题存在且在屏幕内（粗粒度——测试环境 viewInsets 传播
///   与真机有差异，精确定位靠截图）
/// - 截图守卫（keyboard_screenshot_test.dart）：golden 对比=像素级验证
///   弹窗在键盘弹出时是否正常可见——**主防线**
/// 新增含 TextField 弹窗必须加入两个测试的弹窗清单。
library;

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

  Future<void> assertKeyboardSafe(WidgetTester tester, String openBtn,
      String titleText, String submitText) async {
    await tester.pumpWidget(keyboardTestHost(container));
    await tester.tap(find.text(openBtn));
    await tester.pumpAndSettle();
    expect(find.text(titleText), findsWidgets,
        reason: '$titleText 弹窗应打开');

    tester.view.viewInsets =
        FakeViewPadding(left: 0, top: 0, right: 0, bottom: 336);
    await tester.pumpAndSettle();

    // 核心断言：标题仍存在且在屏幕范围内（弹窗没消失）
    final titleRect = tester.getRect(find.text(titleText).first);
    expect(titleRect.top, greaterThanOrEqualTo(0),
        reason: '标题顶部不出屏 top=${titleRect.top}');
    expect(titleRect.bottom, lessThanOrEqualTo(600),
        reason: '标题底部不出屏 bottom=${titleRect.bottom}');

    // 提交按钮仍存在（弹窗没消失）
    if (submitText.isNotEmpty) {
      expect(find.text(submitText), findsWidgets,
          reason: '$submitText 按钮应仍存在（不因键盘消失）');
    }

    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pumpAndSettle();
  }

  testWidgets('键盘防遮挡：注册新账号', (tester) async {
    await assertKeyboardSafe(tester, 'btn-reg', '注册', '注册新账号');
  });

  testWidgets('键盘防遮挡：更换账号', (tester) async {
    await assertKeyboardSafe(tester, 'btn-switch', '更换账号', '更换账号');
  });
}
