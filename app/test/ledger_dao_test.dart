import 'package:abscondix/core/time.dart';
import 'helpers.dart';
import 'package:abscondix/core/uuid.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/entities.dart';
import 'package:abscondix/data/seed.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDb db;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
    // 种子语言跟随 ui_locale（测试系统 en，中文断言显式标记中文用户）；
    // beforeOpen 已不再自动播种（main 恢复语言后才播），测试显式调用
    await db.setMeta('ui_locale', 'zh');
    await seedIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    await seedItemsIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
  });

  tearDown(() async {
    await db.close();
  });

  group('time 工具', () {
    test('toUtcIso 定长 27 字符，字典序=时间序', () {
      final a = toUtcIso(DateTime.utc(2026, 8, 17, 12, 0, 0, 0, 1));
      final b = toUtcIso(DateTime.utc(2026, 8, 17, 12, 0, 0, 0, 2));
      final c = toUtcIso(DateTime.utc(2026, 9, 1));
      expect(a.length, 27);
      expect(b.length, 27);
      expect(a.compareTo(b) < 0, isTrue, reason: 'a 应小于 b');
      expect(a.compareTo(c) < 0, isTrue, reason: '跨月也应保序');
      expect(a.endsWith('Z'), isTrue);
    });

    test('本地时间转 UTC 后再解析往返一致', () {
      final local = DateTime(2026, 8, 17, 23, 59, 59, 999, 999);
      final iso = toUtcIso(local);
      final back = fromUtcIso(iso);
      expect(back.toLocal(), local);
    });
  });

  group('uuid v4（同步主键，安全性必须有测试钉住）', () {
    final re = RegExp(
        r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$');

    test('格式符合 RFC4122 v4（版本位与变体位）', () {
      for (var i = 0; i < 200; i++) {
        expect(re.hasMatch(newUuid()), isTrue, reason: '第 $i 个: ${newUuid()}');
      }
    });

    test('唯一性：2000 个无碰撞（LCG 弱随机会在此翻车）', () {
      final seen = <String>{};
      for (var i = 0; i < 2000; i++) {
        seen.add(newUuid());
      }
      expect(seen.length, 2000);
    });
  });

  group('seed 预置', () {
    test('默认账本与预置分类就位', () async {
      final book = await db.ledgerDao.defaultBook();
      expect(book, isNotNull);
      expect(book!.name, '个人');
      expect(book.currency, 'CNY');

      final cats = await db.ledgerDao.watchCategories().first;
      // 2026-12-07 需求层次批：v2 目录 50 条（6 支出一级+28 二级+4 收入一级+12 二级）
      expect(cats.length, 59, reason: 'v3 目录全量（两级+收入）');
      expect(cats.where((c) => c.kind == 'income').length, 16); // v3：4 一级+12 二级
      expect(cats.where((c) => c.parentUuid != null).length, 49); // v3：37 支出二级+12 收入二级
      // uuid 为硬编码常量（hashCode 不稳定，双端种子化必须同 uuid）
      expect(book.uuid, 'seed-book-daily-0001');
      expect(cats.firstWhere((c) => c.name == '餐饮食品').uuid, 'sc2-e-survival-food');
      expect(cats.firstWhere((c) => c.name == '餐饮食品').parentUuid, 'sc2-e-survival');
      // 2026-12-08 债2 恢复：fixed 标记（固定支出二级——概览「固定/变动」
      // 分层数据源）：住房物业/水电燃气/通讯网络/商业保险/学历教育=固定；
      // 餐饮食品（变动消费）=false
      expect(cats.firstWhere((c) => c.uuid == 'sc2-e-survival-housing').fixedFlag, true);
      expect(cats.firstWhere((c) => c.uuid == 'sc2-e-survival-utility').fixedFlag, true);
      expect(cats.firstWhere((c) => c.uuid == 'sc2-e-survival-telecom').fixedFlag, true);
      expect(cats.firstWhere((c) => c.uuid == 'sc2-e-health-insurance').fixedFlag, true);
      expect(cats.firstWhere((c) => c.uuid == 'sc2-e-growth-degree').fixedFlag, true);
      expect(cats.firstWhere((c) => c.uuid == 'sc2-e-survival-food').fixedFlag, false);
    });

    test('seed 幂等：二次打开不重复', () async {
      final cats1 = await db.ledgerDao.watchCategories().first;
      // beforeOpen 只触发一次；同库再查不应翻倍（内存库场景下由 seedIfEmpty 的
      // 空库检查保证，这里模拟再次调用）
      await seedIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    await seedItemsIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
      final cats2 = await db.ledgerDao.watchCategories().first;
      expect(cats2.length, cats1.length);
    });
  });

  group('AC-1 整数分记账', () {
    test('0.10 + 0.20 支出 → 月合计 0.30 元（30 分）', () async {
      final dao = db.ledgerDao;
      final book = await dao.defaultBook();
      final cats = await dao.watchCategories().first;
      final food = cats.firstWhere((c) => c.name == '餐饮食品');

      final monthKey = localMonthKey(nowUtcIso());
      await dao.insertTransaction(
        bookUuid: book!.uuid,
        categoryUuid: food.uuid,
        kind: 'expense',
        amount: 10, // 0.10 元
        occurredAt: DateTime.now(),
      );
      await dao.insertTransaction(
        bookUuid: book.uuid,
        categoryUuid: food.uuid,
        kind: 'expense',
        amount: 20, // 0.20 元
        occurredAt: DateTime.now(),
      );

      final totals = await dao.monthTotals(monthKey);
      expect(totals['expense'], 30, reason: '10分+20分=30分，绝无浮点');
      expect(totals['income'], 0);
    });

    test('收支双向各自累计', () async {
      final dao = db.ledgerDao;
      final book = await dao.defaultBook();
      final cats = await dao.watchCategories().first;
      final food = cats.firstWhere((c) => c.name == '餐饮食品');
      final salary = cats.firstWhere((c) => c.name == '工资薪金');

      await dao.insertTransaction(
          bookUuid: book!.uuid, categoryUuid: food.uuid, kind: 'expense', amount: 4550, occurredAt: DateTime.now());
      await dao.insertTransaction(
          bookUuid: book.uuid, categoryUuid: salary.uuid, kind: 'income', amount: 1000000, occurredAt: DateTime.now());

      final totals = await dao.monthTotals(localMonthKey(nowUtcIso()));
      expect(totals['expense'], 4550);
      expect(totals['income'], 1000000);
    });
  });

  group('切片2: 分类/账本管理', () {
    test('分类新增/重命名/停用', () async {
      final dao = db.ledgerDao;
      await dao.insertCategory(name: '宠物', kind: 'expense');
      var cats = await dao.watchCategories().first;
      final pet = cats.firstWhere((c) => c.name == '宠物');
      expect(pet.parentUuid, isNull);

      await dao.renameCategory(pet.uuid, '宠物用品');
      cats = await dao.watchCategories().first;
      expect(cats.firstWhere((c) => c.uuid == pet.uuid).name, '宠物用品');

      await dao.disableCategory(pet.uuid);
      cats = await dao.watchCategories().first;
      expect(cats.where((c) => c.uuid == pet.uuid), isEmpty, reason: '停用后不再出现在可用列表');
    });

    test('二级分类挂在一级下', () async {
      final dao = db.ledgerDao;
      var cats = await dao.watchCategories().first;
      // v2 需求层次目录：餐饮食品=生存刚需下的二级（parentUuid 非空）
      final food = cats.firstWhere((c) => c.name == '餐饮食品');
      await dao.insertCategory(name: '夜宵', kind: 'expense', parentUuid: food.uuid);
      cats = await dao.watchCategories().first;
      final sub = cats.firstWhere((c) => c.name == '夜宵');
      expect(sub.parentUuid, food.uuid);
    });

    test('新建账本 + 按账本过滤交易与合计', () async {
      final dao = db.ledgerDao;
      // 先触发 beforeOpen/seed：否则 insertBook 抢先执行，seed 账本 createdAt 反而更晚
      expect((await dao.watchBooks().first).length, 1);
      await dao.insertBook(name: '报销');
      final books = await dao.watchBooks().first;
      expect(books.length, 2);
      final re = books.firstWhere((b) => b.name == '报销');
      final daily = await dao.defaultBook();

      final cats = await dao.watchCategories().first;
      final food = cats.firstWhere((c) => c.name == '餐饮食品');
      await dao.insertTransaction(
          bookUuid: re.uuid, categoryUuid: food.uuid, kind: 'expense', amount: 500, occurredAt: DateTime.now());

      expect((await dao.watchTransactions().first).length, 1, reason: '不过滤=全部');
      expect((await dao.watchTransactions(bookUuid: re.uuid).first).length, 1);
      expect((await dao.watchTransactions(bookUuid: daily!.uuid).first).length, 0);

      final tRe = await dao.monthTotals(localMonthKey(nowUtcIso()), bookUuid: re.uuid);
      final tDaily = await dao.monthTotals(localMonthKey(nowUtcIso()), bookUuid: daily.uuid);
      expect(tRe['expense'], 500);
      expect(tDaily['expense'], 0);
    });

    test('monthCategoryTotals 只按指定 kind 归类', () async {
      final dao = db.ledgerDao;
      final book = await dao.defaultBook();
      final cats = await dao.watchCategories().first;
      final food = cats.firstWhere((c) => c.name == '餐饮食品');
      final traffic = cats.firstWhere((c) => c.name == '交通通勤'); // v2 目录名
      final salary = cats.firstWhere((c) => c.name == '工资薪金');

      await dao.insertTransaction(
          bookUuid: book!.uuid, categoryUuid: food.uuid, kind: 'expense', amount: 3000, occurredAt: DateTime.now());
      await dao.insertTransaction(
          bookUuid: book.uuid, categoryUuid: traffic.uuid, kind: 'expense', amount: 1000, occurredAt: DateTime.now());
      await dao.insertTransaction(
          bookUuid: book.uuid, categoryUuid: salary.uuid, kind: 'income', amount: 500000, occurredAt: DateTime.now());

      final exp = await dao.monthCategoryTotals(localMonthKey(nowUtcIso()));
      final inc = await dao.monthCategoryTotals(localMonthKey(nowUtcIso()), kind: 'income');
      expect(exp[food.uuid], 3000);
      expect(exp[traffic.uuid], 1000);
      expect(exp.containsKey(salary.uuid), isFalse);
      expect(inc[salary.uuid], 500000);
    });

    test('recentMonthKeys 跨年正确', () {
      expect(recentMonthKeys('2026-03', 6),
          ['2025-10', '2025-11', '2025-12', '2026-01', '2026-02', '2026-03']);
      expect(recentMonthKeys('2026-01', 2), ['2025-12', '2026-01']);
    });

    test('monthTrend 返回 n 个月且金额归位', () async {
      final dao = db.ledgerDao;
      final book = await dao.defaultBook();
      final cats = await dao.watchCategories().first;
      final food = cats.firstWhere((c) => c.name == '餐饮食品');

      final now = DateTime.now();
      final twoMonthsAgo = DateTime(now.year, now.month - 2, 15);
      await dao.insertTransaction(
          bookUuid: book!.uuid, categoryUuid: food.uuid, kind: 'expense', amount: 700, occurredAt: twoMonthsAgo);
      await dao.insertTransaction(
          bookUuid: book.uuid, categoryUuid: food.uuid, kind: 'expense', amount: 100, occurredAt: now);

      final trend = await dao.monthTrend(localMonthKey(nowUtcIso()), 6, bookUuid: book.uuid);
      expect(trend.length, 6);
      expect(trend.last.$1, localMonthKey(nowUtcIso()));
      expect(trend.last.$2, 100, reason: '本月支出 100 分');
      final twoAgoKey = localMonthKey(toUtcIso(twoMonthsAgo));
      final twoAgoRow = trend.firstWhere((r) => r.$1 == twoAgoKey);
      expect(twoAgoRow.$2, 700);
    });
  });

  group('软删除与月度边界', () {
    test('软删除后列表与合计都不再计入', () async {
      final dao = db.ledgerDao;
      final book = await dao.defaultBook();
      final cats = await dao.watchCategories().first;
      final food = cats.firstWhere((c) => c.name == '餐饮食品');

      // 直接插入拿到 uuid 再删
      final now = nowUtcIso();
      final uuid = 'test-uuid-softdel-0001';
      await db.rs.put('transactions', TransactionEntry(
            uuid: uuid,
            bookUuid: book!.uuid,
            categoryUuid: food.uuid,
            kind: 'expense',
            amount: 9999,
            occurredAt: now,
            createdAt: now,
            updatedAt: now,
          ).toWire());
      final before = await dao.watchTransactions().first;
      expect(before.length, 1);

      await dao.softDeleteTransaction(uuid);

      final after = await dao.watchTransactions().first;
      expect(after.length, 0, reason: 'watch 已过滤 deleted');
      final raw = await scanTxns(db);
      expect(raw.length, 1, reason: '物理上还在（软删）');
      expect(raw.first.deleted, true);
      expect(raw.first.updatedAt.compareTo(now) >= 0, isTrue, reason: '删除必须刷新 updated_at');

      final totals = await dao.monthTotals(localMonthKey(now));
      expect(totals['expense'], 0, reason: '软删后合计不计入');
    });

    test('撤销软删：deleted=0 且 updated_at 再刷新', () async {
      final dao = db.ledgerDao;
      final book = await dao.defaultBook();
      final cats = await dao.watchCategories().first;
      final food = cats.firstWhere((c) => c.name == '餐饮食品');

      final now = nowUtcIso();
      const uuid = 'test-uuid-restore-0001';
      await db.rs.put('transactions', TransactionEntry(
            uuid: uuid,
            bookUuid: book!.uuid,
            categoryUuid: food.uuid,
            kind: 'expense',
            amount: 888,
            occurredAt: now,
            createdAt: now,
            updatedAt: now,
          ).toWire());
      await dao.softDeleteTransaction(uuid);
      expect((await dao.watchTransactions().first).length, 0);

      await dao.restoreTransaction(uuid);
      final after = await dao.watchTransactions().first;
      expect(after.length, 1, reason: '撤销后回到列表');
      expect(after.first.deleted, false);
      expect(after.first.updatedAt.compareTo(now) >= 0, isTrue,
          reason: '恢复也必须刷新 updated_at（同步感知）');
      final raw = await scanTxns(db);
      expect(raw.length, 1, reason: '全程物理上只有一行');
    });

    test('monthTotals 按本地月归组：本月末 vs 下月初', () async {
      final dao = db.ledgerDao;
      final book = await dao.defaultBook();
      final cats = await dao.watchCategories().first;
      final food = cats.firstWhere((c) => c.name == '餐饮食品');

      // 本地 8 月 31 日 23:30 与 9 月 1 日 00:30（本地时区视角）
      final augEnd = DateTime(DateTime.now().year, 8, 31, 23, 30);
      final sepStart = DateTime(DateTime.now().year, 9, 1, 0, 30);

      await dao.insertTransaction(
          bookUuid: book!.uuid, categoryUuid: food.uuid, kind: 'expense', amount: 100, occurredAt: augEnd);
      await dao.insertTransaction(
          bookUuid: book.uuid, categoryUuid: food.uuid, kind: 'expense', amount: 200, occurredAt: sepStart);

      final aug = await dao.monthTotals(localMonthKey(toUtcIso(augEnd)));
      final sep = await dao.monthTotals(localMonthKey(toUtcIso(sepStart)));
      expect(aug['expense'], 100, reason: '8月末那笔归 8 月');
      expect(sep['expense'], 200, reason: '9月初那笔归 9 月');
    });
  });

  group('DAO 防御校验（切片4 CSV 导入直接调 DAO，不能只靠 UI 把关）', () {
    test('insertTransaction 拒绝非正金额与非法 kind', () async {
      final dao = db.ledgerDao;
      final book = (await dao.defaultBook())!;
      final cats = await dao.watchCategories().first;
      final food = cats.firstWhere((c) => c.name == '餐饮食品');

      expect(
        () => dao.insertTransaction(
            bookUuid: book.uuid, categoryUuid: food.uuid, kind: 'expense', amount: 0, occurredAt: DateTime.now()),
        throwsArgumentError,
      );
      expect(
        () => dao.insertTransaction(
            bookUuid: book.uuid, categoryUuid: food.uuid, kind: 'expense', amount: -5, occurredAt: DateTime.now()),
        throwsArgumentError,
      );
      expect(
        () => dao.insertTransaction(
            bookUuid: book.uuid, categoryUuid: food.uuid, kind: 'transfer', amount: 100, occurredAt: DateTime.now()),
        throwsArgumentError,
      );
      expect(
        () => dao.insertTransaction(
            bookUuid: '', categoryUuid: food.uuid, kind: 'expense', amount: 100, occurredAt: DateTime.now()),
        throwsArgumentError,
      );
      // 库中不应留下任何一行
      expect((await dao.watchTransactions().first).length, 0);
    });

    test('insertBook / insertCategory 拒绝空名与非法 kind', () async {
      final dao = db.ledgerDao;
      await expectLater(dao.insertBook(name: '  '), throwsArgumentError);
      await expectLater(dao.insertCategory(name: '', kind: 'expense'), throwsArgumentError);
      await expectLater(dao.insertCategory(name: '测试', kind: 'other'), throwsArgumentError);
      expect((await dao.watchBooks().first).length, 1, reason: '仅种子账本，未新增');
    });
  });
}
