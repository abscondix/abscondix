/// 转文字 OCR（2026-09-10 通宵批 S3）：写入路径单测。
/// - fake recognizer 三态（文本/空/异常）在 ocr_widget_test.dart 走 UI 层；
///   本文件钉死纯逻辑与 DAO 写入契约（追加/updated_at 推进/软删不可写）。
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';

import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/health/ocr/exam_items_writer.dart';
import 'package:abscondix/features/health/ocr/ocr_io.dart'
    show OcrRowLine, OcrStrip, layoutRowsForTable, ocrStripPlan;

void main() {
  late AppDb db;

  setUp(() {
    db = AppDb.test(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('mergeExamItems（纯函数）', () {
    test('空 items 直接落文本（无前导空行）', () {
      expect(mergeExamItems('', '血红蛋白 135'), '血红蛋白 135');
    });

    test('非空 items 以空行分隔追加', () {
      expect(mergeExamItems('血常规：正常', '血糖 5.6'),
          '血常规：正常\n\n血糖 5.6');
    });
  });

  group('layoutRowsForTable（表格行重组，2026-09-10 真机反馈修复）', () {
    test('多列串行块 → 按水平线聚成行、簇内按 x 序拼接', () {
      // 模拟检验单一行被拆成三个块（顺序打乱）：
      // 27 | 碳酸氢盐 | HCO3 24.2 mmol/L（y≈100 同一水平线）
      final out = layoutRowsForTable([
        OcrRowLine('HCO3  24.2', 101, 300, 20),
        OcrRowLine('27', 100, 20, 20),
        OcrRowLine('碳酸氢盐', 100, 80, 22),
      ]);
      expect(out, '27  碳酸氢盐  HCO3  24.2');
    });

    test('相邻表格行分行（y 差 > 行高×0.6）', () {
      final out = layoutRowsForTable([
        OcrRowLine('27 碳酸氢盐', 100, 20, 20),
        OcrRowLine('HCO3 24.2', 160, 20, 20), // y 差 60 > 12 → 另一行
      ]);
      expect(out, '27 碳酸氢盐\nHCO3 24.2');
    });

    test('空文本行剔除；空列表返回空串', () {
      expect(layoutRowsForTable([OcrRowLine('  ', 100, 20, 20)]), '');
      expect(layoutRowsForTable([]), '');
    });

    test('块顺序无关：乱序输入重组结果稳定', () {
      final lines = [
        OcrRowLine('28 钾', 160, 20, 20),
        OcrRowLine('K 4.31', 161, 200, 20),
        OcrRowLine('27 碳酸氢盐', 100, 20, 20),
        OcrRowLine('HCO3 24.2', 99, 200, 20),
      ];
      expect(layoutRowsForTable(lines), '27 碳酸氢盐  HCO3 24.2\n28 钾  K 4.31');
    });

    test('零高框兜底：y 完全相等才同簇', () {
      final out = layoutRowsForTable([
        OcrRowLine('A', 50, 10, 0),
        OcrRowLine('B', 50, 100, 0),
        OcrRowLine('C', 50.5, 200, 0), // tol 兜底 1.0 → 0.5 差仍同簇
      ]);
      expect(out, 'A  B  C');
    });
  });

  group('ocrStripPlan（条带切分，2026-09-10 真机反馈修复②）', () {
    test('矮图单条带：负责区=全高', () {
      expect(ocrStripPlan(1200, stripH: 1800, step: 1584),
          const [OcrStrip(0, 1200, 0, 1200)]);
    });

    test('三段切分：全覆盖、相邻段负责区半分重叠不重叠', () {
      // stripH=100 step=80 overlap=20 → 段[0,100)[80,180)[160,240→H=220]
      final plan = ocrStripPlan(220, stripH: 100, step: 80);
      expect(plan.length, 3);
      expect(plan[0], const OcrStrip(0, 100, 0, 90));
      expect(plan[1], const OcrStrip(80, 180, 90, 170));
      expect(plan[2], const OcrStrip(160, 220, 170, 220));
      // 不变式：段间负责区无缝衔接且不重叠（去重的根基）
      for (var i = 1; i < plan.length; i++) {
        expect(plan[i].ownTop, plan[i - 1].ownBottom,
            reason: '段 $i 负责区应与上一段无缝衔接');
      }
      expect(plan.first.top, 0);
      expect(plan.last.bottom, 220);
    });

    test('极端长图步进推进不死循环（H 非 step 整数倍）', () {
      final plan = ocrStripPlan(1000, stripH: 100, step: 90);
      expect(plan.last.bottom, 1000);
      expect(plan.length, greaterThanOrEqualTo(10));
    });
  });

  group('appendExamItemsOcr（DAO 写入契约）', () {
    test('已落库记录：items 追加 + updated_at 推进（DAO 常规路径）', () async {
      final uuid = await db.healthDao.insertExam(
          date: '2026-09-10', kind: 'blood', org: '市一医院', items: '血常规：正常');
      final before = (await db.healthDao.examByUuid(uuid))!;
      expect(before.updatedAt, before.createdAt); // insert 同刻写入

      final ok = await appendExamItemsOcr(
          db.healthDao, uuid, before.items ?? '', '血糖 5.6');
      expect(ok, isTrue, reason: '未删记录应落库');

      final after = (await db.healthDao.examByUuid(uuid))!;
      expect(after.items, '血常规：正常\n\n血糖 5.6');
      expect(after.updatedAt.compareTo(before.updatedAt) > 0, isTrue,
          reason: 'updated_at 必须推进（nowUtcIso 微秒精度）');
    });

    test('软删记录不可写：items 与 updated_at 均不变', () async {
      final uuid = await db.healthDao
          .insertExam(date: '2026-09-10', kind: 'exam', items: '旧文本');
      await db.healthDao.softDeleteExam(uuid);
      final deleted = (await db.healthDao.examByUuid(uuid))!; // 软删时刻基线

      final ok = await appendExamItemsOcr(
          db.healthDao, uuid, deleted.items ?? '', 'OCR 文本');
      expect(ok, isFalse, reason: '软删记录拒绝写入');

      final after = (await db.healthDao.examByUuid(uuid))!;
      expect(after.items, '旧文本', reason: 'items 不被追加');
      expect(after.updatedAt, deleted.updatedAt, reason: 'updated_at 不被推进');
      expect(after.deleted, isTrue, reason: '软删态不被复活');
    });

    test('新记录（uuid null）：不落库，返回 false', () async {
      final ok = await appendExamItemsOcr(db.healthDao, null, '', '文本');
      expect(ok, isFalse);
      expect(await db.rs.scan('health_exams'), isEmpty,
          reason: '不得因 OCR 创建任何行');
    });

    test('丢失记录（uuid 不存在）：不落库不抛', () async {
      final ok = await appendExamItemsOcr(
          db.healthDao, 'no-such-uuid', '', '文本');
      expect(ok, isFalse);
    });
  });
}
