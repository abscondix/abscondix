/// 需求层次批测试（2026-12-07）：
/// ①hierarchySpendProvider（一级聚合：二级→父；一级行=自身；金额序）
/// ②ensurePresetData 统一件（v2 播种+旧预置清退+版本幂等——iPhone 成员
/// 清退未生效实锚的治本载体）
library;

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/time.dart' show nowUtcIso, localMonthKey;
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/seed.dart'
    show ensurePresetData, kPresetDataVersion;
import 'package:abscondix/features/ledger/providers.dart'
    show hierarchyRollup;

import 'helpers.dart' show loadTestSeedCatalog;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('hierarchySpendProvider（需求层次分布）', () {
    test('二级聚合到父一级；一级行计自身；金额降序', () async {
      final db = AppDb.test(NativeDatabase.memory());
      addTearDown(db.close);
      await db.setMeta('ui_locale', 'zh'); // 测试 VM 系统语言=en——钉中文种子
      await ensurePresetData(db, catalog: loadTestSeedCatalog());
      final book = (await db.ledgerDao.defaultBook())!;
      final cats = await db.ledgerDao.watchCategories().first;
      final food = cats.where((c) => c.name == '餐饮食品').single;
      final housing = cats.where((c) => c.name == '住房物业').single;
      final survival = cats.where((c) => c.name == '生存刚需').single;
      // 同一一级（生存刚需）下两个二级：餐饮 30.00 + 住房 20.00 = 50.00
      // 另一个一级：健康保障（门诊 10.00）
      final clinic = cats.where((c) => c.name == '医疗门诊').single;
      for (final (cat, cents) in [
        (food, 3000),
        (housing, 2000),
        (clinic, 1000),
        (survival, 500), // 一级行自身（用户直接挂一级——可选路径）
      ]) {
        await db.ledgerDao.insertTransaction(
            bookUuid: book.uuid,
            categoryUuid: cat.uuid,
            kind: 'expense',
            amount: cents,
            occurredAt: DateTime.now());
      }
      // 直测纯函数（provider 薄壳——容器 stream 环境的挂起不影响语义验证）
      final catTotals = await db.ledgerDao
          .monthCategoryTotals(localMonthKey(nowUtcIso()));
      final rows = hierarchyRollup(catTotals, cats);
      // 生存刚需 = 3000+2000+500 = 5500；健康保障 = 1000
      final map = {for (final r in rows) r.uuid: r.cents};
      expect(map[food.parentUuid], 5500,
          reason: '同父二级聚合（含一级行自身）');
      expect(map[clinic.parentUuid], 1000, reason: '跨一级独立聚合');
      expect(rows.first.cents, 5500, reason: '金额降序');
      final names = {for (final r in rows) r.uuid: r.name};
      expect(names[food.parentUuid], '生存刚需', reason: '名称映射');
    });
  });

  group('ensurePresetData 统一件（治本·收敛幂等）', () {
    test('v2 播种+旧 seed-cat-* 清退+版本标记+二跑零收敛', () async {
      final db = AppDb.test(NativeDatabase.memory());
      addTearDown(db.close);
      // 预置一段旧目录残留（模拟 1.13.0 升级端：旧 uuid 行 + 旧六分法成员）
      await db.rs.put('categories', {
        'uuid': 'seed-cat-e-shopping',
        'created_at': nowUtcIso(),
        'updated_at': nowUtcIso(),
        'deleted': false,
        'name': '购物',
        'kind': 'expense',
      });
      await db.memberDao.seedMembersIfEmpty('zh'); // 四分法播种（含清退旧）
      final converged =
          await ensurePresetData(db, catalog: loadTestSeedCatalog());
      expect(converged, true, reason: '首收敛');
      expect(await db.getMeta('preset_data_version'), kPresetDataVersion);
      // v2 目录就位
      final cats = await db.ledgerDao.watchCategories().first;
      expect(cats.where((c) => c.uuid == 'sc2-e-survival-food'), isNotEmpty,
          reason: 'v2 目录播种');
      // 旧 uuid 已软删（watch 不可见）
      expect(cats.where((c) => c.uuid == 'seed-cat-e-shopping'), isEmpty,
          reason: '旧预置清退（软删墓碑）');
      // 二跑=已收敛（零写跳过）
      expect(await ensurePresetData(db, catalog: loadTestSeedCatalog()), false,
          reason: '版本幂等');
    });

    test('v2→v3 升级收敛：+9 二级补播+fixed 对齐（债2 恢复）', () async {
      final db = AppDb.test(NativeDatabase.memory());
      addTearDown(db.close);
      await db.setMeta('ui_locale', 'zh');
      // 模拟 v2 时代已收敛（meta 旧版本）+旧 fixed=false 的住房物业
      await ensurePresetData(db, catalog: loadTestSeedCatalog());
      await db.setMeta('preset_data_version', 'sc2-v2');
      final housingRow = await db.rs.byUuid('categories', 'sc2-e-survival-housing');
      await db.rs.put('categories', {
        ...housingRow!,
        'fixed_flag': false,
        'updated_at': nowUtcIso(),
      });
      // v3 收敛：版本不同→补播 9 条新二级+fixed 刷对齐
      final converged =
          await ensurePresetData(db, catalog: loadTestSeedCatalog());
      expect(converged, true, reason: 'v2→v3 升级触发收敛');
      final cats = await db.ledgerDao.watchCategories().first;
      expect(cats.length, 59, reason: 'v3 目录 59 条（+9 二级补播）');
      expect(cats.firstWhere((c) => c.uuid == 'sc2-e-survival-mortgage').name,
          '房贷房租', reason: '新二级补播');
      expect(
          cats.firstWhere((c) => c.uuid == 'sc2-e-survival-housing').fixedFlag,
          true, reason: 'fixed 对齐（v2 库 false→v3 目录 true）');
    });
  });
}
