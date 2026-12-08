import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/checklist/checklists_page.dart';

import 'helpers.dart';

/// 事务清单 UI（v1.3 N3）：预置/自建分段、核对勾选、一键重置、新建编辑。
void main() {
  late AppDb db;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
    await db.setMeta('ui_locale', 'zh');
    // 测试直接注入种子（绕过 rootBundle——生产路径在 main 播种）
    final seeds =
        jsonDecode(File('assets/config/checklist_seeds.json').readAsStringSync())
            as Map<String, dynamic>;
    await db.checklistDao.seedIfEmpty(lang: 'zh', seeds: seeds);
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> pumpPage(WidgetTester tester) async {
    await pumpFormDialogHost(tester, db, const ChecklistsPage());
  }

  testWidgets('列表：预置 6 张分段展示；点开旅行清单核对勾选', (tester) async {
    await pumpPage(tester);
    expect(find.text('预置清单'), findsOneWidget);
    expect(find.text('我的清单'), findsOneWidget);
    expect(find.text('旅行清单'), findsOneWidget);
    expect(find.text('医疗急救清单'), findsOneWidget, reason: '知识型急救清单在');
    // 三轮记录卡统一后预置段变高——「我的清单」段空态需滚到（懒加载）
    await tester.scrollUntilVisible(
        find.textContaining('还没有自建清单'), 120,
        scrollable: find.byType(Scrollable).first);
    expect(find.textContaining('还没有自建清单'), findsOneWidget);
    // 滚回顶（预置段回视口）再进旅行清单
    await tester.scrollUntilVisible(find.text('旅行清单'), -120,
        scrollable: find.byType(Scrollable).first);

    await tester.tap(find.text('旅行清单'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.text('身份证/护照/签证（有效期检查）'), findsOneWidget);
    expect(find.text('出境游护照有效期建议 6 个月以上'), findsNothing,
        reason: '2026-10-06 验收改版：说明默认收起（chevron 展开）');
    // 2026-10-06 UI/UX 统一批交互重设计：点行=勾选（主操作）；说明展开只走
    // chevron 独立按钮——点标题不应展开而是勾选（0/8→1/8）
    await tester.tap(find.text('身份证/护照/签证（有效期检查）'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.text('1 / 8'), findsOneWidget, reason: '点行=勾选（飞行员清单语义）');
    expect(find.text('出境游护照有效期建议 6 个月以上'), findsNothing,
        reason: '点行不展开说明（展开只走 chevron）');
    // chevron（首个 expand_more 按钮）展开 → 说明可见（caption 样式+引导线）
    await tester.tap(find.byIcon(Icons.expand_more).first);
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    expect(find.text('出境游护照有效期建议 6 个月以上'), findsOneWidget);
    expect(find.byIcon(Icons.expand_less), findsOneWidget,
        reason: '展开态图标翻转');
    expect(find.text('1 / 8'), findsOneWidget, reason: '进度不因展开变化');

    // 再点第二条的 checkbox → 进度 2/8（行点击与 checkbox 双通道勾选；
    // 条目 0 已被行点击勾选，Checkbox.first=同一条会反勾——取第二条）
    final box = find.byType(Checkbox).at(1);
    await tester.ensureVisible(box);
    await tester.tap(box);
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.text('2 / 8'), findsOneWidget);
  });

  testWidgets('一键重置：勾两条→重置→全清零+提示', (tester) async {
    await pumpPage(tester);
    await tester.tap(find.text('考试清单'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    for (var i = 0; i < 2; i++) {
      final box = find.byType(Checkbox).at(i);
      await tester.ensureVisible(box);
      await tester.tap(box);
      await tester.pumpAndSettle(const Duration(milliseconds: 200));
    }
    expect(find.text('2 / 6'), findsOneWidget);

    await tester.tap(find.text('重置勾选'));
    await tester.pump();
    expect(find.text('已重置——可以重新核对'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    expect(find.text('0 / 6'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
  });

  testWidgets('新建：标题+两条条目→保存→「我的清单」段出现', (tester) async {
    await pumpPage(tester);
    await tester.tap(find.byIcon(Icons.playlist_add_check_outlined).last);
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    // 按序输入（弹层压缩后 label 浮动文本匹配不稳——字段序：标题/条1标题/条1说明）
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '发射前检查');
    await tester.enterText(fields.at(1), '油压表');
    await tester.enterText(fields.at(2), '绿色区间');
    await tester.tap(find.text('添加条目'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    // 添加后新条目在列表尾：条1标题/说明/条2标题（at(3)）
    await tester.enterText(fields.at(3), '襟翼');
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    final rows = await db.checklistDao.watchAll().first;
    final mine = rows.where((c) => !c.preset).single;
    expect(mine.title, '发射前检查');
    expect(mine.items.first.title, '油压表');
    expect(mine.items.first.detail, '绿色区间');
    expect(mine.items[1].title, '襟翼');
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
  });

  testWidgets('复制（2026-10-06 用户需求）：预置行复制按钮→副本入我的清单+勾选清零',
      (tester) async {
    await pumpPage(tester);
    // 旅行清单=首个预置行；复制按钮按行尾 content_copy（.first）
    await tester.tap(find.byIcon(Icons.content_copy).first);
    await tester.pump();
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.textContaining('已复制'), findsOneWidget, reason: '轻提示');
    // SnackBar（2s）盖住列表底部——先烧掉再滚到副本行打开：勾选全清
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    // 包卡后段落变高——副本行需滚到（懒加载）；断言一并后置
    await tester.scrollUntilVisible(find.text('旅行清单（副本）'), 120,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('旅行清单（副本）'), findsOneWidget,
        reason: '副本落入「我的清单」段（标题带后缀）');
    await tester.ensureVisible(find.text('旅行清单（副本）'));
    await tester.tap(find.text('旅行清单（副本）'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.text('0 / 8'), findsOneWidget);
  });

  testWidgets('一键展开/收起（2026-10-06 用户需求）：AppBar 按钮全展开→全收起',
      (tester) async {
    await pumpPage(tester);
    await tester.tap(find.text('旅行清单'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    // 资产版种子：首两条带说明（出境游…/截图离线…）默认全收起
    expect(find.byIcon(Icons.unfold_more), findsOneWidget);
    await tester.tap(find.byIcon(Icons.unfold_more));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    expect(find.text('出境游护照有效期建议 6 个月以上'), findsOneWidget,
        reason: '全部展开=首条说明可见');
    expect(find.text('截图离线保存一份'), findsOneWidget,
        reason: '全部展开=次条说明可见（无需逐条点 chevron）');
    expect(find.byIcon(Icons.unfold_less), findsOneWidget, reason: '图标翻转');
    await tester.tap(find.byIcon(Icons.unfold_less));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    expect(find.text('出境游护照有效期建议 6 个月以上'), findsNothing);
    expect(find.byIcon(Icons.unfold_more), findsOneWidget);
  });

  testWidgets('重置为预置（2026-10-06 用户需求）：编辑预置搞坏→重置→出厂恢复',
      (tester) async {
    await pumpPage(tester);
    await tester.tap(find.text('旅行清单'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    // 搞坏标题（弹层标题输入框=第一个 TextField）
    await tester.enterText(find.byType(TextField).first, '搞坏的清单');
    // 重置为预置：触发钮（OutlinedButton）→ 确认弹层（FilledButton 同文案）
    // 验收批 2026-10-19：清单编辑器迁 FormSheet 后条目多时重置钮在滚动区
    // 深处（dy 1301 出屏实锚）——dragUntilVisible 滚 FormSheet 内容至可见
    await tester.dragUntilVisible(
      find.widgetWithText(OutlinedButton, '重置为预置'),
      find.byType(SingleChildScrollView).first,
      const Offset(0, -300),
      maxIteration: 20,
    );
    // 内层列表滚后按钮 dy≈549 仍在 FormSheet 视口边缘被 sheet 顶挡——
    // 外层 SSV 直接 jumpTo 底（手势 drag 在嵌套滚动里不达，位置操作精准；
    // SingleChildScrollView 是 StatelessWidget——state 在内嵌 Scrollable 上）
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    // 嵌套滚动重排后 pointer hit 与 render 位置错位（tapAt 真中心仍不达
    // onPressed——Reorderable 内层滚动的 semantics 滞后实锚）：直接调
    // 按钮回调（测试等效用户点击）
    final btnW = find
        .widgetWithText(OutlinedButton, '重置为预置')
        .evaluate()
        .first
        .widget as OutlinedButton;
    btnW.onPressed!();
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    await tester.tap(find.widgetWithText(FilledButton, '重置为预置'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    // 弹层内即恢复出厂（输入框回出厂标题——未保存可取消；背景 AppBar 同名
    // 标题并存=2 命中，故锚 TextField 本体）
    expect(find.widgetWithText(TextField, '旅行清单'), findsOneWidget,
        reason: '重置后输入框恢复出厂标题');
    await tester.tap(find.text('确定'));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    // 详情页标题恢复出厂（弹层已关，仅 AppBar 一处）
    expect(find.text('旅行清单'), findsOneWidget);
    // 再次打开编辑：预置清单重置入口仍在（自建无出厂内容不出入口——
    // 非预置拒绝逻辑由 DAO 测试钉死）
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.widgetWithText(OutlinedButton, '重置为预置'), findsOneWidget);
  });

  testWidgets('条目拖拽排序（2026-10-06 用户需求）：拖次条上移一格，保存序正确',
      (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android; // 真机拖动语义
    try {
      await pumpPage(tester);
      await tester.tap(find.text('旅行清单'));
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
      // bottom sheet 不满屏——背景详情页同文案并存，锚弹层内 TextField 本体
      expect(find.widgetWithText(TextField, '身份证/护照/签证（有效期检查）'),
          findsOneWidget,
          reason: '编辑弹层预填（首条）');

      // 拖第二条的行首把手上移一格（把手=DragStartListener 即按即拖；
      // 行高≈两输入框+间距，分步 -22×8 越一格——同 layout_editor 手法）
      final handle = find.byIcon(Icons.drag_handle).at(1);
      final g = await tester.startGesture(tester.getCenter(handle));
      await tester.pump(const Duration(milliseconds: 100));
      for (var i = 0; i < 8; i++) {
        await g.moveBy(const Offset(0, -22));
        await tester.pump(const Duration(milliseconds: 60));
      }
      await g.up();
      await tester.pumpAndSettle(const Duration(milliseconds: 300));

      await tester.tap(find.text('确定'));
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle(const Duration(milliseconds: 300));

      final c = (await db.checklistDao.watchAll().first)
          .firstWhere((x) => x.title == '旅行清单');
      expect(c.items.first.title, '机票/车票/酒店订单',
          reason: '次条拖到首位（listReordered 已修正索引契约）');
      expect(c.items[1].title, '身份证/护照/签证（有效期检查）');
    } finally {
      debugDefaultTargetPlatformOverride = null; // 坑档 §二.29：平台变量必复位
    }
  });
}
