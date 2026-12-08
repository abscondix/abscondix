/// 速记（资料域批A1，2026-10-25）：DAO records 路由三操作 + 弹窗落库链。
/// 与「健忘速记」语义区分锚（forget=到期焚毁独立物理表；note=永久同步）。
library;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/notes/note_form.dart';
import 'package:abscondix/core/ui.dart' show PromptFormDialog;
import 'package:abscondix/features/ledger/providers.dart' show dbProvider;
import 'package:abscondix/l10n/app_localizations.dart';

void main() {
  late AppDb db;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
    await db.setMeta('ui_locale', 'zh');
  });

  tearDown(() async {
    await db.close();
  });

  test('DAO：insert → watchAll 新→旧；updateText 改文；softDelete 传播墓碑',
      () async {
    final u1 = await db.noteDao.insert(text: '第一条速记');
    await Future<void>.delayed(const Duration(milliseconds: 5));
    final u2 = await db.noteDao.insert(text: '第二条速记', title: '有标题');

    var all = await db.noteDao.watchAll().first;
    expect(all.map((n) => n.text).toList(), ['第二条速记', '第一条速记'],
        reason: '新→旧序');
    expect(all.first.displayTitle, '有标题', reason: '有标题用标题');
    expect(all.last.displayTitle, '第一条速记', reason: '无标题=正文首行');

    await db.noteDao.updateText(u1, text: '第一条（改）');
    all = await db.noteDao.watchAll().first;
    expect(all.firstWhere((n) => n.uuid == u1).text, '第一条（改）');

    await db.noteDao.softDelete(u2);
    all = await db.noteDao.watchAll().first;
    expect(all.map((n) => n.uuid), [u1], reason: '软删后消失');
    final raw = await db.rs.scan('notes');
    expect(raw.firstWhere((j) => j['uuid'] == u2)['deleted'], true,
        reason: 'records 行墓碑在（同步传播删意）');
  });

  test('无标题默认显示：正文首行超 20 字截断', () async {
    await db.noteDao.insert(
        text: '这一行特别长特别长特别长特别长特别长特别长\n第二行');
    final all = await db.noteDao.watchAll().first;
    expect(all.single.displayTitle.endsWith('…'), isTrue);
    expect(all.single.displayTitle.length, 21, reason: '20 字+省略号');
  });

  test('空文本拒绝（insert/update 双路径）', () async {
    expect(() => db.noteDao.insert(text: '  '), throwsArgumentError);
    final u = await db.noteDao.insert(text: 'x');
    expect(() => db.noteDao.updateText(u, text: ''), throwsArgumentError);
  });

  testWidgets('弹窗：输入 → 确定 → 落库一条', (tester) async {
    final c = ProviderContainer(overrides: [
      dbProvider.overrideWithValue(db),
    ]);
    addTearDown(c.dispose);
    WidgetRef? capturedRef;
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('zh'),
        home: Consumer(builder: (_, ref, _) {
          capturedRef = ref;
          return const Scaffold();
        }),
      ),
    ));
    await tester.pump();

    // 学 place_fav 模式：不 await 弹窗函数（fire-and-forget），交互后
    // pumpAndSettle 再查库（pop 的微任务链里 insert 已完成）
    // ignore: unawaited_futures
    showNoteFormDialog(tester.element(find.byType(Scaffold)), capturedRef!);
    await tester.pumpAndSettle(const Duration(milliseconds: 200));

    final fields = find.descendant(
        of: find.byType(PromptFormDialog), matching: find.byType(TextField));
    // 批A3 两字段：标题（可选）+内容（必填多行）
    await tester.enterText(fields.at(0), '购物灵感');
    await tester.enterText(fields.at(1), '浏览器里想到的待办');
    // 带焦点 pop 触发框架 composing-rect 断言级联（坑档：add_txn 测试
    // closeDialog 注释）——先失焦再关弹窗
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));

    // DB 断言走 runAsync 真实异步域：FakeAsync 里 drift watch 与
    // fire-and-forget put 交错=挂死（坑档「prefs_and_kinds 30s」同模式）
    final all = await tester.runAsync(() => db.noteDao.watchAll().first);
    expect(all?.single.text, '浏览器里想到的待办');
    expect(all?.single.title, '购物灵感');
    expect(all?.single.displayTitle, '购物灵感');
  });
}
