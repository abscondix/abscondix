/// 弹层 controller 生命周期回归锚（2026-09-29 治理批，坑档 §二.12/13）：
/// 少字段询问弹层统一件 showPromptForm/PromptFormDialog 与 promptNewName
/// 包装——弹层关闭动画期间 controller 不得被销毁；设备现场由键盘收起动画
/// 触发重建踩中断言，测试环境用 pumpWidget 强制整树重建等价模拟。
/// 双向实证：旧「函数内建 controller+await 后 dispose」实现在本组必 FAIL。
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/ui.dart';
import 'package:abscondix/l10n/app_localizations.dart';

void main() {
  Future<void> boot(WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('zh'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(body: SizedBox()),
    ));
  }

  group('showPromptForm 统一件生命周期', () {
    testWidgets('取消路径：退出动画+强制重建无 used-after-disposed 断言',
        (tester) async {
      await boot(tester);
      final ctx = tester.element(find.byType(Scaffold));
      final future = showPromptForm(ctx,
          title: 't',
          narrow: true,
          body: 'b',
          fields: const [PromptField('用户名 *'), PromptField('口令', obscure: true)]);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(TextField), findsNWidgets(2));
      expect(find.byType(TextButton), findsOneWidget, reason: '取消按钮');
      expect(find.byType(FilledButton), findsOneWidget, reason: '确认按钮');

      // 取消 → pop 生效（旧实现此刻已 dispose controller）→ 强制整树重建
      // （等价设备键盘收起）→ 旧实现 TextField didUpdateWidget 对已销毁
      // controller addListener 断言炸 → 测试 fail；统一件无异常通过
      await tester.tap(find.text('取消'));
      await tester.pump();
      await boot(tester); // 全新 widget 实例=强制 didUpdateWidget 重建
      await tester.pump(const Duration(seconds: 1));
      expect(await future, isNull, reason: '取消返回 null');
    });

    testWidgets('确认路径：各字段 trim 后按序返回；extraAction 返回其值',
        (tester) async {
      await boot(tester);
      final ctx = tester.element(find.byType(Scaffold));
      final future = showPromptForm(ctx,
          title: 't',
          fields: const [PromptField('名'), PromptField('备注', initial: '  x  ')]);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.enterText(find.byType(TextField).first, '  新分类  ');
      await tester.tap(find.text('确定'));
      await tester.pump();
      final r = await future;
      expect(r, isA<List<String>>());
      expect(r as List<String>, ['新分类', 'x'],
          reason: 'trim 语义与字段序保持');

      // extraAction 第三按钮
      //（2026-11-12 全屏铺开：先等上一弹层退场动画净——否则新旧 route
      //  并存期「确定/取消」多份，find 单元素断言误炸）
      await tester.pumpAndSettle(const Duration(milliseconds: 400));
      final future2 = showPromptForm(tester.element(find.byType(Scaffold)),
          title: 't',
          fields: const [PromptField('GB')],
          extraAction: ('恢复默认', 'reset'));
      await tester.pump();
      await tester.tap(find.text('恢复默认'));
      await tester.pump();
      expect(await future2, 'reset');
    });
  });

  group('promptNewName 包装语义（存量调用方契约不变）', () {
    testWidgets('空名/取消 → null；有名 → trim 后返回', (tester) async {
      await boot(tester);
      final ctx = tester.element(find.byType(Scaffold));
      final future = promptNewName(ctx, title: '新建', label: '名称');
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      // 空名确认 → null（调用方后滤语义）
      await tester.tap(find.text('确定'));
      await tester.pump();
      expect(await future, isNull);

      final future2 = promptNewName(ctx, title: '新建', label: '名称');
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.enterText(find.byType(TextField), '  衣物  ');
      await tester.tap(find.text('确定'));
      await tester.pump();
      expect(await future2, '衣物');
    });
  });
}
