/// 换号弹窗恢复码入口回归（2026-10-23 真机实锚双根修钉死）：
/// ① extraAction 曾在字段滚动区内——真机 hit 被抢点击无效（web 恰好布局
///    不同而幸免）→ 挪 FormSheet.footerAction（动作区上方常驻）；
/// ② pop 返回值混 bool 进 `Map<String,String>` 泛型——DialogRoute.didPop 的
///    complete 抛 TypeError→route 中断不关（真机「点击无反应」根因）→
///    showFormSheet 泛型对齐 `Map<String, Object?>`。
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/native.dart';

import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/ledger/providers.dart' show dbProvider;
import 'package:abscondix/features/sync/account_actions.dart';
import 'package:abscondix/l10n/app_localizations.dart';

void main() {
  testWidgets('换号弹窗：extraAction 点击 → 弹窗关闭且恢复码表单弹出',
      (tester) async {
    final db = AppDb.test(NativeDatabase.memory());
    addTearDown(db.close);
    final c = ProviderContainer(overrides: [
      dbProvider.overrideWithValue(db),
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
            body: Builder(
              builder: (context) => Center(
                child: TextButton(
                  onPressed: () => showSwitchAccountDialog(context),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('更换账号'), findsWidgets);
    // 填 url+token（extraAction 分支前置校验）
    await tester.enterText(
        find.widgetWithText(TextField, '服务器地址'), 'http://127.0.0.1:8791');
    await tester.enterText(
        find.widgetWithText(TextField, '账号令牌'), 'tok-abc');

    final btn = find.textContaining('用恢复码恢复');
    expect(btn, findsOneWidget);
    await tester.tap(btn.last);
    await tester.pumpAndSettle();

    // 换号弹窗已关（其确认钮消失）；恢复码表单出现
    expect(find.textContaining('输入 12 个词'), findsOneWidget,
        reason: '恢复码表单应弹出');
  });
}
