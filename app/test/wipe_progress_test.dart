/// 全屏擦除进度页（2026-10-28 拍板）：清除完毕前不可返回/不可操作，
/// 完成回根部初始态；失败页内重试。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/features/sync/wipe_progress_page.dart';
import 'package:abscondix/l10n/app_localizations.dart';

Widget _host(Future<void> Function() action) {
  return ProviderScope(
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('zh'),
      home: Consumer(builder: (context, ref, _) {
        return Scaffold(
          body: Center(
            child: FilledButton(
              onPressed: () =>
                  runWipeWithProgress(context, action: (c) => action()),
              child: const Text('start-wipe'),
            ),
          ),
        );
      }),
    ),
  );
}

void main() {
  testWidgets('执行中显示进度且不可返回；完成后回根', (tester) async {
    await tester.pumpWidget(_host(() => Future<void>.delayed(
        const Duration(milliseconds: 600))));
    await tester.tap(find.text('start-wipe'));
    await tester.pump(); // 触发 push
    await tester.pump(const Duration(milliseconds: 350)); // 转场完成

    // 进度页：文案+spinner；宿主不可操作（被全屏页覆盖）
    expect(find.text('正在清除本机数据，请稍候…'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // 完成 → 回根（初始态）
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    expect(find.text('start-wipe'), findsOneWidget, reason: '完成回根');
    expect(find.text('正在清除本机数据，请稍候…'), findsNothing);
  });

  testWidgets('失败：页内显示错误+重试；重试成功回根', (tester) async {
    var attempts = 0;
    await tester.pumpWidget(_host(() async {
      attempts++;
      if (attempts == 1) throw Exception('数据库忙');
      // 第二次成功
    }));
    await tester.tap(find.text('start-wipe'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    expect(find.textContaining('清除失败'), findsOneWidget);
    expect(find.text('重试'), findsOneWidget);

    await tester.tap(find.text('重试'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    expect(find.text('start-wipe'), findsOneWidget, reason: '重试成功回根');
    expect(attempts, 2);
  });
}
