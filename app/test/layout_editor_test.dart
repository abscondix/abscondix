/// 布局编辑弹层原位语义（2026-09-12 真机实锚修复）：隐藏='!' 原位前缀，与
/// 拖动移位彻底解耦——关闭某项不移位（重开回原位）；「默认布局」开关=开时
/// 忽略自定义（列表置灰只读，自定义序保留）。所有布局入口同款模式。
library;

import 'dart:io';

import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart' show kLongPressTimeout;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/ui.dart';
import 'package:abscondix/l10n/app_localizations.dart';

typedef Result = ({List<String> items, bool useDefault})?;

Widget _host(void Function(Result) capture, {required List<String> layout, required bool useDefault}) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('zh'),
    home: Scaffold(
      body: Builder(
        builder: (ctx) => TextButton(
          onPressed: () async {
            capture(await showLayoutEditor(
              ctx,
              title: '布局',
              all: const [
                LayoutEditItem('a', '甲'),
                LayoutEditItem('b', '乙'),
                LayoutEditItem('c', '丙'),
                LayoutEditItem('d', '丁'),
              ],
              layout: layout,
              useDefault: useDefault,
              lockedIds: const {'a'},
            ));
          },
          child: const Text('open'),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('关闭第三项：位置原处保留（! 前缀），不挪尾；重开原位恢复', (tester) async {
    Result captured;
    await tester.pumpWidget(_host((r) => captured = r,
        layout: const ['a', 'b', 'c', 'd'], useDefault: false));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    // 关闭第三项（丙）
    await tester.tap(find.byKey(const ValueKey('layout-edit-c')));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    expect(captured!.items, ['a', 'b', '!c', 'd'],
        reason: '隐藏=原位 ! 前缀（旧实现此处是 a,b,d,!c——关闭即挪尾）');

    // 重开：以首段产物为入口（真往返），原位恢复
    Result captured2;
    await tester.pumpWidget(_host((r) => captured2 = r,
        layout: const ['a', 'b', '!c', 'd'], useDefault: false));
    await tester.tap(find.text('open').last);
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const ValueKey('layout-edit-c')));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    expect(captured2!.items, ['a', 'b', 'c', 'd'], reason: '重开=去前缀，位置不动');
  });

  testWidgets('「默认布局」开关：开→列表置灰不可编辑且保存保留自定义序', (tester) async {
    Result captured;
    await tester.pumpWidget(_host((r) => captured = r,
        layout: const ['a', 'b', 'c', 'd'], useDefault: false));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    // 打开默认布局开关
    await tester.tap(find.text('默认布局'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    // 置灰态下点第三项开关——IgnorePointer 应吃掉点击（值不变）
    await tester.tap(find.byKey(const ValueKey('layout-edit-c')),
        warnIfMissed: false);
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    expect(captured!.useDefault, isTrue, reason: '开关状态随保存返回');
    expect(captured!.items, ['a', 'b', 'c', 'd'],
        reason: '默认布局开启时自定义序原样保留（关开关即恢复）');
  });

  test('CR-B7-001 拖动落点：onReorderItem 索引已由框架修正——下移不得二次扣减', () {
    expect(layoutReordered(['a', 'b', 'c', 'd'], 0, 3), ['b', 'c', 'd', 'a'],
        reason: 'a 拖到末尾（框架已传修正后 3；旧实现再 -1 → [b, c, a, d]）');
    expect(layoutReordered(['a', 'b', 'c', 'd'], 3, 1), ['a', 'd', 'b', 'c'],
        reason: '上移（n<o 不修正）不受影响');
    expect(layoutReordered(['a', 'b', 'c', 'd'], 1, 1), ['a', 'b', 'c', 'd'],
        reason: '原位不动');
  });

  test('CR-B7-001 防回归：调用点不得再二次修正索引（框架已修正）', () {
    final src = File('lib/core/ui.dart').readAsStringSync();
    final start = src.indexOf('onReorderItem:');
    final block = src.substring(start, src.indexOf('itemBuilder:', start));
    expect(block.contains('n -= 1'), isFalse,
        reason: 'onReorderItem 的 newIndex 已由框架修正，再减即落点偏移一格');
    expect(block.contains('layoutReordered('), isTrue,
        reason: '落点必须走纯函数（layoutReordered 语义已钉死）');
  });

  testWidgets('真实拖动排序（B7-020 补强）：长按拖「丙」上移，保存序正确', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android; // 真机语义（长按拖动）
    try {
      Result captured;
      await tester.pumpWidget(_host((r) => captured = r,
          layout: const ['a', 'b', 'c', 'd'], useDefault: false));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle(const Duration(milliseconds: 300));

      final g = await tester.startGesture(
          tester.getCenter(find.byKey(const ValueKey('layout-edit-c'))));
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      // 分步移动：ReorderableListView 的交换判定按拖拽步进逐个触发，
      // 单次大步会跳过目标（实锚：-60/-90 单步不动、-110 单步越两格）
      for (var i = 0; i < 4; i++) {
        await g.moveBy(const Offset(0, -22));
        await tester.pump(const Duration(milliseconds: 60));
      }
      await g.up();
      await tester.pumpAndSettle(const Duration(milliseconds: 300));

      await tester.tap(find.text('确定'));
      await tester.pumpAndSettle(const Duration(milliseconds: 200));
      expect(captured!.items, ['a', 'c', 'b', 'd'], reason: '丙上移一格');
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('锁定项开关不可点（a 锁定）', (tester) async {
    await tester.pumpWidget(_host((_) {}, layout: const ['a', 'b'], useDefault: false));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    final tile = tester.widget<SwitchListTile>(
        find.byKey(const ValueKey('layout-edit-a')));
    expect(tile.onChanged, isNull, reason: '锁定项不可关闭');
  });
}
