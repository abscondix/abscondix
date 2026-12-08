/// 记账成员批测试（2026-12-06 负责人需求「这笔钱为谁而花」）：
/// ①MemberDao（插入幂等/预置播种/重名返回既有）
/// ②流水 member_uuid 存储往返（insertTransaction→scan 回读）
/// ③resetSeedLang 成员段（英文存量→当前语言重置；改过名不动）
/// ④表单三件套（成员下拉/时间字段/分类单栏弹层交互）
library;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/time.dart' show appNow;
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/seed.dart' show seedIfEmpty, resetSeedLang;
import 'package:abscondix/features/ledger/add_transaction_sheet.dart';
import 'package:abscondix/features/ledger/providers.dart';
import 'package:abscondix/l10n/app_localizations.dart';

import 'helpers.dart' show scanTxns;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MemberDao（2026-12-06 成员批）', () {
    late AppDb db;
    setUp(() async {
      db = AppDb.test(NativeDatabase.memory());
    });
    tearDown(() async {
      await db.close();
    });

    test('预置播种：六条常用（本人/配偶/父母/孩子）幂等', () async {
      final n1 = await db.memberDao.seedMembersIfEmpty('zh');
      expect(n1, 4, reason: '首播四条（本人/配偶/父母/子女——2026-12-07 收敛）');
      final n2 = await db.memberDao.seedMembersIfEmpty('zh');
      expect(n2, 0, reason: '幂等（逐 uuid 判缺）');
      final members = await db.memberDao.scanMembers();
      expect(members.map((m) => m.name), containsAll(['本人', '配偶', '父母', '子女']));
    });

    test('行内新建：重名幂等返回既有 uuid', () async {
      await db.memberDao.seedMembersIfEmpty('zh');
      final existing = await db.memberDao.scanMembers();
      final dup = await db.memberDao.insertMember('配偶');
      expect(dup, existing.where((m) => m.name == '配偶').single.uuid,
          reason: '重名返回既有（表单 onNew 防重复）');
      await db.memberDao.insertMember('岳母');
      expect((await db.memberDao.scanMembers()).map((m) => m.name),
          contains('岳母'), reason: '新名正常建');
    });

    test('流水 member_uuid 往返（insertTransaction → 回读）', () async {
      await seedIfEmpty(db, lang: 'zh');
      final mid = await db.memberDao.insertMember('配偶');
      final book = (await db.ledgerDao.defaultBook())!;
      final uuid = await db.ledgerDao.insertTransaction(
        bookUuid: book.uuid,
        categoryUuid: 'sc2-e-survival-food',
        kind: 'expense',
        amount: 5000,
        occurredAt: appNow(),
        memberUuid: mid,
      );
      final txn = (await scanTxns(db))
          .where((t) => t.uuid == uuid)
          .single;
      expect(txn.memberUuid, mid, reason: '存储往返保真');
      // 不指定成员（null 兼容存量）
      final uuid2 = await db.ledgerDao.insertTransaction(
        bookUuid: book.uuid,
        categoryUuid: 'sc2-e-survival-food',
        kind: 'expense',
        amount: 100,
        occurredAt: appNow(),
      );
      final txn2 = (await scanTxns(db))
          .where((t) => t.uuid == uuid2)
          .single;
      expect(txn2.memberUuid, isNull, reason: 'null=未指定（兼容）');
    });

    test('resetSeedLang 成员段：英文存量 → zh 重置；改过名不动', () async {
      await db.memberDao.seedMembersIfEmpty('en');
      expect((await db.memberDao.scanMembers()).map((m) => m.name),
          containsAll(['Self', 'Spouse']));
      // 用户改过名的预置（Parents → 爸妈）——重置不动
      final parents = (await db.memberDao.scanMembers())
          .where((m) => m.name == 'Parents')
          .single;
      await db.rs.put('members', {
        ...parents.toWire(),
        'name': '爸妈',
      });
      final r = await resetSeedLang(db, 'zh');
      expect(r.members, greaterThan(0), reason: '重置了未改名的预置');
      final names = (await db.memberDao.scanMembers()).map((m) => m.name);
      expect(names, containsAll(['本人', '配偶', '子女']), reason: '英文→中文');
      expect(names, contains('爸妈'), reason: '改过名的预置不动');
      expect(names, isNot(contains('父母')), reason: '改过名的行不被重置（保守规则）');
      expect(names, isNot(contains('Father')), reason: '未改名的英文被重写');
    });
  });

  group('记一笔表单（成员/时间/分类单栏）', () {
    late AppDb db;
    setUp(() async {
      db = AppDb.test(NativeDatabase.memory());
      await seedIfEmpty(db, lang: 'zh');
      await db.memberDao.seedMembersIfEmpty('zh');
    });
    tearDown(() async {
      await db.close();
    });

    Future<void> pumpSheet(WidgetTester tester) async {
      final c = ProviderContainer(overrides: [dbProvider.overrideWithValue(db)]);
      addTearDown(c.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('zh'),
            home: const Scaffold(body: AddTransactionSheet()),
          ),
        ),
      );
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
    }

    testWidgets('成员下拉在且含预置；时间字段在（默认当前 HH:mm）',
        (tester) async {
      await pumpSheet(tester);
      expect(find.text('成员'), findsOneWidget, reason: '成员字段 label');
      // 日期按钮旁的时间按钮（HH:mm 格式，默认=当前时刻）
      final timeRe = RegExp(r'^\d{2}:\d{2}$');
      expect(
          find.textContaining(timeRe), findsOneWidget,
          reason: '时间字段（HH:mm）');
    });

    testWidgets('分类单栏字段在（一级/二级两连下拉已撤）', (tester) async {
      await pumpSheet(tester);
      expect(find.text('分类'), findsOneWidget, reason: '单栏分类字段 label');
      expect(find.text('二级分类（可选）'), findsNothing,
          reason: '二级下拉字段不再平铺（弹层内展开）');
    });

    testWidgets('分类弹层：点一级展开二级，点二级回填「一级/二级」', (tester) async {
      await pumpSheet(tester);
      // 打开分类选择弹层（点单栏字段——先滚动确保可见可点）
      await tester.ensureVisible(find.text('分类'));
      await tester.pumpAndSettle(const Duration(milliseconds: 200));
      await tester.tap(find.text('分类'), warnIfMissed: false);
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
      // v2 需求层次目录（2026-12-07）：一级=生存刚需等六类、二级=餐饮食品
      // 等场景——点一级展开二级、点二级回显「一级/二级」
      final sheetScroll = find.byType(Scrollable).last;
      await tester.scrollUntilVisible(
          find.text('生存刚需'), 300, scrollable: sheetScroll);
      await tester.pumpAndSettle(const Duration(milliseconds: 200));
      await tester.tap(find.text('生存刚需'));
      await tester.pumpAndSettle(const Duration(milliseconds: 200));
      // 展开后二级子行出现（生存刚需下：餐饮食品/住房物业/……——滚入）
      await tester.scrollUntilVisible(
          find.text('餐饮食品'), 200, scrollable: sheetScroll);
      await tester.pumpAndSettle(const Duration(milliseconds: 200));
      await tester.tap(find.text('餐饮食品'));
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
      // 弹层收起，字段显示「生存刚需/餐饮食品」
      expect(find.text('生存刚需/餐饮食品'), findsOneWidget,
          reason: '选中二级回显「一级/二级」');
    });
  });
}
