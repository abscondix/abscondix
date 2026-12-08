/// 收据识别解析器（2026-09-11）：OCR 重组文本 → 商家/总额/日期。
/// 样本覆盖：便利店小票/超市（多行明细）/餐馆/药店/微信支付截图/空与噪声。
library;

import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/features/ledger/receipt_scan.dart';

void main() {
  test('便利店小票：合计行命中总额，头部店名，尾部日期', () {
    const text = '全家便利店\n'
        '收银员 03\n'
        '饭团  8.50\n'
        '咖啡  12.00\n'
        '合计 20.50\n'
        '2026-09-10 18:32:05\n'
        '单号 A20260910123';
    final r = parseReceipt(text);
    expect(r.merchant, '全家便利店');
    expect(r.totalCents, 2050);
    expect(r.occurredAt, DateTime(2026, 9, 10));
  });

  test('超市多行明细：无合计关键词时取最大含小数金额（找零/单号排除）', () {
    const text = '永辉超市\n'
        '蔬菜  15.80\n'
        '牛奶  68.00\n'
        '鸡蛋  23.90\n'
        '找零  0.20\n'
        '应付金额 107.70\n'
        '2026年09月08日';
    final r = parseReceipt(text);
    expect(r.merchant, '永辉超市');
    expect(r.totalCents, 10770, reason: '「应付」关键词行优先于最大值');
    expect(r.occurredAt, DateTime(2026, 9, 8));
  });

  test('餐馆：TOTAL 英文关键词', () {
    const text = '老王餐馆\n'
        'Noodle  15.00\n'
        'Tea      6.00\n'
        'TOTAL 21.00\n'
        '2026/09/09 12:30';
    final r = parseReceipt(text);
    expect(r.merchant, '老王餐馆');
    expect(r.totalCents, 2100);
    expect(r.occurredAt, DateTime(2026, 9, 9));
  });

  test('药店：小数点被 OCR 成逗号仍能取金额', () {
    const text = '健康大药房\n'
        '感冒灵颗粒  18，50\n'
        '维生素C     32，00\n'
        '合计 50，50\n'
        '20260907';
    final r = parseReceipt(text);
    expect(r.merchant, '健康大药房');
    expect(r.totalCents, 5050, reason: '全角逗号小数点容错');
    expect(r.occurredAt, DateTime(2026, 9, 7));
  });

  test('微信支付截图：商家与实付金额（排除收款单号行日期噪声）', () {
    const text = '微信支付\n'
        '实惠便利店（科技园店）\n'
        '实付金额 ¥25.00\n'
        '付款时间 2026-09-10 12:03:44\n'
        '转账单号 10001026091012345678';
    final r = parseReceipt(text);
    // 头部「微信支付」非业态后缀且含 CJK 无金额——首取；店名带后缀行优先级
    expect(r.merchant, '实惠便利店（科技园店）', reason: '业态后缀行优先于头部泛词');
    expect(r.totalCents, 2500);
    expect(r.occurredAt, DateTime(2026, 9, 10));
  });

  test('纯噪声（全是数字编号）：三字段全空不臆造', () {
    const text = '123456\n78 90\n20269999';
    final r = parseReceipt(text);
    expect(r.merchant, isNull);
    expect(r.totalCents, isNull, reason: '无小数无货币符的纯整数不认金额');
    expect(r.occurredAt, isNull, reason: '20269999 非法日期被范围校验拒');
  });

  test('空文本：全空', () {
    final r = parseReceipt('');
    expect(r.merchant, isNull);
    expect(r.totalCents, isNull);
    expect(r.occurredAt, isNull);
  });
}
