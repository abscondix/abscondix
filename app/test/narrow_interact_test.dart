/// 窄屏深度适配 · 交互态 + 二级页极端数据深扫（2026-09-29 批①）。
///
/// narrow_audit 只断言「打开无溢出」——本文件补两个缺口：
/// ①页内操作后状态（编辑弹层回填/明细 sheet 展开数据/账户编辑长机构名）；
/// ②二级页吃极端长数据（账户详情复合行、健康四视图列表+编辑态、事件历史）。
/// 每面在 390×1.0 与 320×1.3 过 RenderFlex 溢出断言；审计后常驻防回归。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/items/photo_service.dart';
import 'package:abscondix/features/items/providers.dart';
import 'package:abscondix/core/ui.dart';
import 'package:abscondix/main.dart';
import 'helpers.dart';
import 'narrow_smoke_test.dart' show narrowViewport;
import 'widget_test.dart' show navTab;

void main() {
  late AppDb db;
  late ProviderContainer container;

  setUp(() async {
    (db, container) = await bootTestEnv(healthConsent: true, extraOverrides: [
      itemPhotoStoreProvider.overrideWith((ref) => MemPhotoStore()),
      photoServiceProvider.overrideWith((ref) => PhotoService(
          db, () async => MemPhotoStore(), NoopPhotoClient())),
    ]);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const AbscondixApp()));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
  }

  for (final (w, s) in [(390.0, 1.0), (320.0, 1.3)]) {
    final tag = '${w.toInt()}px x$s';
    group('窄屏交互态[$tag]', () {
      testWidgets('账户详情：长机构名 + 转账复合行 + 汇率明细 sheet + 编辑回填',
          (tester) async {
        final accA = await db.accountDao.insertAccount(
            name: '长测账户',
            kind: 'savings',
            currency: 'CNY',
            institution: '中国工商银行股份有限公司上海市浦东新区张江高科技园区支行营业部（长机构名测试）');
        final accB = await db.accountDao
            .insertAccount(name: '円財布', kind: 'virtual', currency: 'JPY');
        final book = (await db.ledgerDao.defaultBook())!;
        // 本月相对日期（2026-10-01 月界实锚：硬编码 9 月 → 10 月当前月
        // 视图空 → 账户详情行假失败；取本地 10 日避两端月界）
        final nw = DateTime.now();
        final t = DateTime(nw.year, nw.month, 10, 10).toIso8601String();
        Future<void> putTxn(Map<String, Object?> m) =>
            db.rs.put('transactions', {
              'owner_id': 'me',
              'book_uuid': book.uuid,
              'category_uuid': 'sc2-e-survival-food',
              'deleted': false,
              'created_at': t,
              'updated_at': t,
              'occurred_at': t,
              ...m,
            });
        // 大金额支出（长备注）
        await putTxn({
          'uuid': 'ia-txn-1',
          'kind': 'expense',
          'amount': 123456789,
          'currency': 'CNY',
          'account_uuid': accA,
          'note': '窄屏交互态：网购大家电冰箱洗衣机烘干机三件套（含安装费与十年延保）分期第一期',
        });
        // 跨币种转账（带汇率快照——明细 sheet 出汇率行；到账金额大数）
        await putTxn({
          'uuid': 'ia-txn-2',
          'kind': 'transfer_out',
          'amount': 123456789,
          'currency': 'CNY',
          'account_uuid': accA,
          'transfer_to_account_uuid': accB,
          'transfer_to_amount': 2345678901,
          'transfer_rate_x10000': 482,
          'note': null,
        });

        narrowViewport(tester, width: w, scale: s);
        await pumpApp(tester);
        // 2026-10-09 统一验收批：记账区走记账域 gear（根列表行已撤）
        await tester.tap(find.descendant(
            of: find.byType(NavigationBar), matching: find.text('记账')));
        await tester.pumpAndSettle(const Duration(milliseconds: 500));
        await tester.tap(find.byTooltip('记账设置'));
        await tester.pumpAndSettle(const Duration(milliseconds: 500));
        await tester.tap(find.text('记账账户')); // 九轮拆分：账户独立直达
        await tester.pumpAndSettle(const Duration(milliseconds: 500));
        // 「记账账户」区：长测账户卡直进
        await scrollAndTap(tester, find.text('长测账户'));
        noOverflow(tester, '账户详情页（长机构名元信息行）', tag);
        // 交易明细 sheet（汇率快照行 + 大金额）
        await scrollAndTap(tester, find.textContaining('转账至'));
        expect(find.text('流水详情'), findsOneWidget, reason: '明细 sheet 已打开');
        noOverflow(tester, '交易明细 sheet（汇率行）', tag);
        await closeTop(tester, w);
        // 账户编辑弹层（长机构名回填态）——bottomSheet 化后需 ensureVisible
        // （2026-10-24 showFormSheet 改 bottomSheet，编辑钮位置变化）
        await tester.ensureVisible(find.byIcon(Icons.edit_outlined).first);
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(find.byIcon(Icons.edit_outlined).first,
            warnIfMissed: false);
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text('编辑账户'), findsOneWidget, reason: '编辑弹层已打开');
        noOverflow(tester, '账户编辑弹层（长机构名回填）', tag);
        await closeTop(tester, w);
        // 账户详情是推入路由（无底部导航）——先返回区页再切 tab
        await tester.tap(find.byType(BackButton).last);
        await tester.pumpAndSettle(const Duration(milliseconds: 500));
        // P2 壳：设置中心也是 push 页——再 pop 一次回壳（底栏才可达）
        tester
            .state<NavigatorState>(find.byType(Navigator).first)
            .pop();
        await tester.pumpAndSettle(const Duration(milliseconds: 500));
        // 记账流水列表（种子带 book_uuid 真实入列——补长文案变体历史空转缺口：
        // 旧种子裸 rs.put 缺 book_uuid 不入列，列表行从没吃过极端数据）
        await tester.tap(navTab('记账'));
        await tester.pumpAndSettle(const Duration(milliseconds: 500));
        expect(find.textContaining('窄屏交互态'), findsOneWidget, reason: '长备注行已入列');
        noOverflow(tester, '记账流水列表（长备注+大金额 trailing）', tag);
      });

      testWidgets('健康四视图：长数据列表 + 编辑态回填（用药满 6 时刻）',
          (tester) async {
        const t = '2026-09-01T00:00:00.000Z';
        // 指标：同类型 3 条（趋势 spark）+ 长自定义类型名 + 长自由数值文本
        for (var i = 0; i < 3; i++) {
          await db.rs.put('health_metrics', {
            'uuid': 'ia-metric-$i',
            'owner_id': 'me',
            'date': '2026-09-0${i + 1}',
            'type': '餐后两小时血糖（长指标名测试）',
            'value': i == 0 ? '120/80 mmHg 偏高注意（长数值文本测试）' : '7.${i + 2} mmol/L',
            'note': i == 0 ? '晨起测量，前夜加班晚睡（长备注测试）' : null,
            'deleted': false,
            'created_at': t,
            'updated_at': t,
          });
        }
        // 就诊：长机构/科室/医生/主诉/诊断 + 复诊日
        await db.rs.put('health_visits', {
          'uuid': 'ia-visit-1',
          'owner_id': 'me',
          'date': '2026-09-08',
          'org': '市第一人民医院国际医学部健康管理中心（长机构名测试）',
          'department': '心血管内科中西医结合专家门诊（长科室测试）',
          'doctor': '欧阳靖雯（主任医师，长名字测试）',
          'chief_complaint': '反复胸闷气短三周，活动后加重（长主诉测试）',
          'diagnosis': '轻度脂肪肝伴血脂代谢异常，建议生活方式干预并三个月复查（长诊断测试）',
          'followup_date': '2026-10-15',
          'deleted': false,
          'created_at': t,
          'updated_at': t,
        });
        // 用药：满 6 时刻（medMaxTimesPerDay 上限）+ 长药名/剂量/备注
        await db.rs.put('health_medications', {
          'uuid': 'ia-med-1',
          'owner_id': 'me',
          'name': '琥珀酸美托洛尔缓释片（长药名测试含规格说明）',
          'dosage': '每次 47.5mg 餐后温水送服（长剂量测试）',
          'times': '08:00,10:30,12:00,14:30,18:00,22:00',
          'start_date': '2026-09-01',
          'end_date': null,
          'remind': true,
          'note': '不可掰开咀嚼，整片吞服（长备注测试）',
          'deleted': false,
          'created_at': t,
          'updated_at': t,
        });
        // 检查：长机构 + 多行长项目文本
        await db.rs.put('health_exams', {
          'uuid': 'ia-exam-1',
          'owner_id': 'me',
          'date': '2026-09-05',
          'kind': 'blood',
          'org': '市第一人民医院国际医学部健康管理中心（长机构名测试）',
          'items':
              '血常规五分类：各项指标均在参考区间内；血脂四项：低密度脂蛋白胆固醇轻度偏高\n尿常规：正常',
          'conclusion': '总体无明显异常，建议低脂饮食并三个月后复查血脂',
          'photo_meta': null,
          'deleted': false,
          'created_at': t,
          'updated_at': t,
        });

        narrowViewport(tester, width: w, scale: s);
        await pumpApp(tester);
        await tester.tap(navTab('健康'));
        await tester.pumpAndSettle(const Duration(milliseconds: 500));

        // 2c 四格：用药/指标/就诊/检查（FAB 按格直派）
        // 就诊：列表 + 编辑 FormSheet 长文本回填（就诊格）
        await tester.tap(find.text('就诊'));
        await tester.pumpAndSettle(const Duration(milliseconds: 500));
        noOverflow(tester, '健康·档案格（就诊联合滚动）', tag);
        await scrollAndTap(tester, find.textContaining('长机构名测试'));
        expect(find.text('基础信息'), findsOneWidget, reason: '就诊编辑 sheet 已打开');
        noOverflow(tester, '就诊编辑 FormSheet（长文本回填）', tag);
        await closeTop(tester, w);

        // 指标：趋势行 + 摘要三格 + 长数值 tile + 编辑弹层
        // P3 域批：TabBar→DtSegmented（四格零文案同 label，直接 text 锚）
        await tester.tap(find.text('指标'));
        await tester.pumpAndSettle(const Duration(milliseconds: 500));
        noOverflow(tester, '健康·指标视图（长类型名+长数值+趋势行）', tag);
        // 锚定 AmountListRow（趋势卡同行文本非 tappable，防点空；2026-10-02
        // 指标行 ListTile→AmountListRow 治本批同步改锚）
        await scrollAndTap(tester, find.descendant(
            of: find.byType(AmountListRow),
            matching: find.text('餐后两小时血糖（长指标名测试）')));
        expect(find.text('编辑指标'), findsOneWidget, reason: '指标编辑弹层已打开');
        noOverflow(tester, '指标编辑弹层（长类型名回填）', tag);
        // 验收批 2026-10-19：FormSheet 类编辑弹层点表单「取消」精确关闭
        //（barrier 盲区 tapAt 关不净，残留 route 挡下一格切换实锚）
        await tester.tap(find.text('取消').last);
        await tester.pumpAndSettle(const Duration(milliseconds: 400));
        await closeTop(tester, w);

        // 用药：满 6 时刻 chips + 编辑弹层
        await tester.tap(find.text('用药'));
        await tester.pumpAndSettle(const Duration(milliseconds: 500));
        noOverflow(tester, '健康·用药列表（满时刻副标题）', tag);
        await scrollAndTap(tester, find.textContaining('长药名测试'));
        expect(find.text('编辑用药'), findsOneWidget, reason: '用药编辑弹层已打开');
        noOverflow(tester, '用药编辑弹层（满 6 时刻 chips）', tag);
        await tester.tap(find.text('取消').last);
        await tester.pumpAndSettle(const Duration(milliseconds: 400));
        await closeTop(tester, w);

        // 检查：长机构行 + 编辑弹层长文本回填（2c 拆格：检查独立格；
        // 就诊与检查 org 同含长机构名——锚定检查行特有副题'血常规'）
        await tester.tap(find.text('检查'));
        await tester.pumpAndSettle(const Duration(milliseconds: 500));
        noOverflow(tester, '健康·档案格（检查联合滚动）', tag);
        await scrollAndTap(tester, find.textContaining('血常规'));
        expect(find.text('编辑检查'), findsOneWidget, reason: '检查编辑弹层已打开');
        noOverflow(tester, '检查编辑弹层（多行长文本回填）', tag);
        await tester.tap(find.text('取消').last);
        await tester.pumpAndSettle(const Duration(milliseconds: 400));
        await closeTop(tester, w);
      });

      testWidgets('物品事件历史：长对手方 + 归还约定 + 长备注', (tester) async {
        const t = '2026-09-01T00:00:00.000Z';
        final itemUuid = await db.itemDao.insertItem(
            kind: 'physical', name: '审计相机（长名称测试）', categoryUuid: 'seed-icat-p-01');
        // 外借：长对手方 + 归还约定 + 长备注（title 三段拼接行）
        await db.rs.put('item_events', {
          'uuid': 'ia-ev-1',
          'owner_id': 'me',
          'item_uuid': itemUuid,
          'event_type': 'lend',
          'counterparty': '隔壁老王家的二小子（长对手方名测试含绰号）',
          'event_date': '2026-09-10',
          'expected_return_date': '2026-10-10',
          'note': '借去新房开荒保洁使用，随箱三个吸头与两根延长杆，约定完好归还（长备注测试）',
          'deleted': false,
          'created_at': t,
          'updated_at': t,
        });
        // 纯备注：超长单行（subtitle 两行截断面）
        await db.rs.put('item_events', {
          'uuid': 'ia-ev-2',
          'owner_id': 'me',
          'item_uuid': itemUuid,
          'event_type': 'note',
          'event_date': '2026-09-11',
          'note': '超长备注：购买于官方旗舰店大促期间，含延保与上门服务，发票与保修卡存放在书房保险柜第二层（长备注测试）',
          'deleted': false,
          'created_at': t,
          'updated_at': t,
        });

        narrowViewport(tester, width: w, scale: s);
        await pumpApp(tester);
        await tester.tap(navTab('物品'));
        await tester.pumpAndSettle(const Duration(milliseconds: 500));
        await tester.tap(find.byIcon(Icons.more_vert).last); // 十一轮：域头 also more_vert——行内钮取 last
        await tester.pumpAndSettle(const Duration(milliseconds: 400));
        await tester.tap(find.text('事件历史'));
        await tester.pumpAndSettle(const Duration(milliseconds: 500));
        expect(find.textContaining('长对手方名测试'), findsOneWidget,
            reason: '事件历史 sheet 已打开');
        noOverflow(tester, '事件历史 sheet（长对手方+长备注行）', tag);
        await closeTop(tester, w);
      });
    });
  }
}
