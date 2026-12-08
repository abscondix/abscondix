import 'dart:convert';

import 'helpers.dart';
import 'package:abscondix/features/import/bill_import.dart';
import 'package:abscondix/features/import/csv_parser.dart';
import 'package:flutter_test/flutter_test.dart';

/// 切片7 单测：CSV 解析器 + 来源识别 + 边界行（退款/待确认/红包/不计收支）+ 时间/金额解析。
/// 样本依据支付宝/微信导出的真实表头结构（列名可变版本由 spec §8 报错兜底）。
void main() {
  setUpAll(() => setBillCatalog(loadTestBillCatalog()));
  group('parseCsv 状态机', () {
    test('基础逗号分隔', () {
      expect(parseCsv('a,b,c'), [
        ['a', 'b', 'c']
      ]);
    });

    test('引号字段：内嵌逗号/引号转义', () {
      final rows = parseCsv('1,"会员充值(自动续费,含优惠)",ok\n2,"说""好的""",x');
      expect(rows[0], ['1', '会员充值(自动续费,含优惠)', 'ok']);
      expect(rows[1], ['2', '说"好的"', 'x']);
    });

    test('字段内换行不拆行', () {
      final rows = parseCsv('"line1\nline2",b');
      expect(rows.length, 1);
      expect(rows[0][0], 'line1\nline2');
    });

    test('\\r\\n 行尾与全空行丢弃', () {
      final rows = parseCsv('a,b\r\nc,d\r\n\r\n\r\ne,f');
      expect(rows, [
        ['a', 'b'],
        ['c', 'd'],
        ['e', 'f'],
      ]);
    });

    test('无尾换行的最后一行不丢', () {
      expect(parseCsv('a,b\nc,d').length, 2);
      expect(parseCsv('x').length, 1);
    });
  });

  group('decodeCsvBytes 智能解码', () {
    test('UTF-8（剥 BOM）', () {
      final bytes = [0xEF, 0xBB, 0xBF, ...utf8.encode('交易时间,金额')];
      expect(decodeCsvBytes(bytes), '交易时间,金额');
    });

    test('GBK 回退（支付宝典型编码，真实字节流）', () {
      // 手写真实 GBK 字节（不是 encoder 的自洽往返——gbk_codec 的教训）：
      // 微=CE A2 信=D0 C5 支=D6 A7 付=B8 B6 账=D5 CB 单=B5 A5
      // 其中 0xD5 后跟 0xCB（非续字节）必使严格 UTF-8 解码失败 → 触发回退
      final gbkBytes = <int>[
        0xCE, 0xA2, 0xD0, 0xC5, 0xD6, 0xA7, 0xB8, 0xB6, // 微信支付
        0xD5, 0xCB, 0xB5, 0xA5, // 账单
        0x2C, 0x33, 0x35, 0x2E, 0x30, 0x30, // ,35.00
      ];
      expect(decodeCsvBytes(gbkBytes), '微信支付账单,35.00');
    });
  });

  group('parseBillCsv 支付宝', () {
    final alipayCsv = '''
支付宝交易记录明细查询
账号:[someone@example.com]
起始日期:[2026-07-01 00:00:00]	终止日期:[2026-07-31 00:00:00]
---------------------------------交易记录明细列表------------------------------------
交易时间,交易分类,交易对方,对方账号,商品说明,收/支,金额,收/付款方式,交易状态,备注,订单号
2026-07-15 12:33:45,餐饮美食,肯德基,kfc@x,"肯德基宅急送(套餐,含配送费)",支出,35.00,余额宝,交易成功,,A1
2026-07-15 18:20:11,交通出行,滴滴出行,di@x,快车,支出,23.50,花呗,退款成功,,A2
2026-07-16 09:00:00,其他,某公司,corp@x,7月工资,收入,10000.00,银行卡余额,交易成功,,A3
2026-07-16 10:00:00,转账,朋友,fr@x,转账给朋友,不计收支,500.00,余额,转账成功,,A4
2026-07-16 11:00:00,餐饮美食,美团,mt@x,外卖订单,支出,18.00,余额,等待确认收货,,A5
2026-07-17 22:10:00,娱乐休闲,爱奇艺,iq@x,"会员充值(自动续费,含优惠)",支出,15.00,余额,交易成功,,A6
---------------------------------交易记录明细列表------------------------------------
''';

    test('来源识别为支付宝，表头前导行被跳过', () {
      final r = parseBillCsv(alipayCsv);
      expect(r, isNotNull);
      expect(r!.source, BillSource.alipay);
      expect(r.rows.length, 6, reason: '6 条数据行；分隔线行因时间列为空被丢弃');
    });

    test('普通支出行：金额/方向/分类/备注（商品说明）齐全', () {
      final row = parseBillCsv(alipayCsv)!.rows[0];
      expect(row.importable, isTrue);
      expect(row.amountCents, 3500);
      expect(row.direction, '支出');
      expect(row.category, '餐饮美食');
      expect(row.noteForImport, '肯德基宅急送(套餐,含配送费)');
      expect(defaultCategoryFor(BillSource.alipay, row), 'sc2-e-survival-food');
    });

    test('边界行跳过原因：退款 / 不计收支 / 待确认', () {
      final rows = parseBillCsv(alipayCsv)!.rows;
      expect(rows[1].skipReason, '退款');
      expect(rows[3].skipReason, '不计收支');
      expect(rows[4].skipReason, contains('待确认'));
      expect(rows[1].importable, isFalse);
    });

    test('收入行 kind 判定 + 金额大数不失真', () {
      final rows = parseBillCsv(alipayCsv)!.rows;
      expect(rows[2].direction, '收入');
      expect(rows[2].amountCents, 1000000);
    });

    test('CR-A3-015 历法/时刻非法不静默进位：2026-02-30 / 25:99 不可导入', () {
      ParsedBillRow make(String time) => ParsedBillRow(
            source: BillSource.alipay,
            raw: const [],
            catalog: loadTestBillCatalog(),
            time: time,
            category: '餐饮美食',
            topCategory: '',
            counterparty: '',
            description: '',
            direction: '支出',
            amount: '10.00',
            status: '交易成功',
            note: '',
          );
      final badDay = make('2026-02-30 12:00:00');
      expect(badDay.occurredAtIso, isNull, reason: 'DateTime 会静默进位到 3-02');
      expect(badDay.skipReason, '时间无法解析');
      expect(make('2026-07-15 25:99').occurredAtIso, isNull, reason: '时刻越界');
      expect(make('2026-02-28 23:59').occurredAtIso, isNotNull, reason: '合法边界');
    });

    test('时间为本地原文 → UTC 定长 27 字符，往返等于本地原时刻', () {
      final iso = parseBillCsv(alipayCsv)!.rows[0].occurredAtIso!;
      expect(RegExp(r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}\.\d{6}Z$').hasMatch(iso), isTrue);
      final back = DateTime.parse(iso).toLocal();
      expect(back, DateTime(2026, 7, 15, 12, 33, 45));
    });

    test('收入行不套支出分类映射（工资行 + 构造餐饮收入行）', () {
      final rows = parseBillCsv(alipayCsv)!.rows;
      final income = rows.firstWhere((r) => r.direction == '收入');
      expect(income.category, '其他', reason: '工资行');
      expect(defaultCategoryFor(BillSource.alipay, income), isNull);

      // 构造：收入方向 + 餐饮美食分类（AA收款挂在餐饮下）→ 必须为 null
      final fake = ParsedBillRow(
        source: BillSource.alipay,
        raw: const [],
        catalog: loadTestBillCatalog(),
        time: '2026-07-30 22:10:40',
        category: '餐饮美食',
        topCategory: '',
        counterparty: '朋友',
        description: '聚餐AA收款',
        direction: '收入',
        amount: '60.00',
        status: '交易成功',
        note: '',
      );
      expect(defaultCategoryFor(BillSource.alipay, fake), isNull);
    });

    test('引号内逗号不破坏列对齐（第 6 行商品说明含逗号）', () {
      final rows = parseBillCsv(alipayCsv)!.rows;
      expect(rows[5].noteForImport, '会员充值(自动续费,含优惠)');
      expect(rows[5].amountCents, 1500);
    });
  });

  group('parseBillCsv 微信', () {
    final wechatCsv = '''
微信支付账单明细
----------------------
交易时间,交易类型,交易对方,商品,收/支,金额(元),支付方式,当前状态,交易单号,商户单号,备注
2026-07-15 12:33:45,商户消费,肯德基,肯德基宅急送,支出,¥35.00,零钱,支付成功,10001,20001,
2026-07-16 08:05:00,微信红包,张三,收到的红包,收入,¥8.88,零钱,已存入零钱,10002,,
2026-07-16 09:05:00,微信红包,李四,发红包,支出,¥20.00,零钱,支付成功,10005,,
2026-07-16 23:00:00,转账,李四,转账,/,¥100.00,零钱,已收款,10003,,
2026-07-17 10:30:00,商户消费,超市,日用品（满39减5）,支出,¥42.30,零钱,已全额退款,10004,,
''';

    test('来源识别为微信', () {
      expect(parseBillCsv(wechatCsv)!.source, BillSource.wechat);
    });

    test('¥前缀金额与方向', () {
      final rows = parseBillCsv(wechatCsv)!.rows;
      expect(rows[0].amountCents, 3500);
      expect(rows[0].direction, '支出');
    });

    test('红包：收到（收入）→其他收入；发出（支出）不映射', () {
      final rows = parseBillCsv(wechatCsv)!.rows;
      final recv = rows.firstWhere((r) => r.description == '收到的红包');
      expect(recv.direction, '收入');
      expect(defaultCategoryFor(BillSource.wechat, recv), 'sc2-i-rebate-gift');
      // 发红包：支出方向，不得映射到收入分类（否则预览下拉框按kind过滤后无此值→崩）
      final send = rows.firstWhere((r) => r.description == '发红包');
      expect(send.direction, '支出');
      expect(defaultCategoryFor(BillSource.wechat, send), isNull);
    });

    test('方向"/"=不计收支跳过；全额退款跳过', () {
      final rows = parseBillCsv(wechatCsv)!.rows;
      final transfer = rows.firstWhere((r) => r.description == '转账');
      final refunded = rows.firstWhere((r) => r.status == '已全额退款');
      expect(transfer.skipReason, '不计收支');
      expect(refunded.skipReason, '退款');
    });
  });

  group('未知格式报错（spec §8）', () {
    test('所有来源表头特征都不符 → null', () {
      expect(parseBillCsv('foo,bar\n1,2'), isNull);
      expect(parseBillCsv('交易时间,金额\n2026-01-01 00:00:00,1.00'), isNull,
          reason: '列不全（缺收/支与状态列）不算支付宝');
    });
  });

  group('parseBillCsv 钱迹（模板 V10）', () {
    final qianjiCsv = '''
时间,分类,二级分类,类型,金额,账户1,账户2,备注,账单图片,账单标记,手续费,优惠券,标签
2026/7/1 8:23,三餐,早餐,支出,12.5,现金,,豆浆油条,,,,,
2026-7-2 19:45,,肯德基,支出,45,余额宝,,,,
2026-07-08 10:00,工资,,收入,18000,银行卡,,,,,,,
2026-07-10 21:18,人情,,转账,500,现金,余额宝,给朋友,,,,,
2026-07-12 16:40,购物,衣服,报销,99,支付宝,,,,,,,
2026-07-15 11:05,医疗,,支出,16.8,现金,,感冒药,,不计收支,,,
2026-07-16 9:00,三餐,午餐,支出,22,现金,,,,nb,,,
''';

    test('识别为钱迹；宽松时间格式（不补零/无时分秒）全部可解析', () {
      final r = parseBillCsv(qianjiCsv);
      expect(r, isNotNull);
      expect(r!.source, BillSource.qianji);
      expect(r.rows.length, 7);
      // 三种时间写法（往返断言，时区安全）
      expect(r.rows[0].occurredAtIso, isNotNull, reason: '2026/7/1 8:23');
      expect(r.rows[1].occurredAtIso, isNotNull, reason: '2026-7-2 19:45（无秒）');
      final back = DateTime.parse(r.rows[1].occurredAtIso!).toLocal();
      expect(back, DateTime(2026, 7, 2, 19, 45));
      expect(back.second, 0, reason: '无秒补零');
      expect(r.rows[2].occurredAtIso, isNotNull, reason: '2026-07-08 10:00');
    });

    test('方向与跳过：报销/转账跳过；账单标记不计收支跳过、不计预算(nb)导入', () {
      final rows = parseBillCsv(qianjiCsv)!.rows;
      expect(rows[3].skipReason, '类型「转账」暂不支持');
      expect(rows[4].skipReason, '类型「报销」暂不支持');
      expect(rows[5].skipReason, '不计收支', reason: '账单标记列');
      expect(rows[6].skipReason, isNull, reason: 'nb=不计预算，照常导入');
      expect(rows.where((r) => r.importable).length, 4);
    });

    test('分类映射：二级优先于一级；收入工资→i-01；生活服务→居住（水电费）', () {
      final rows = parseBillCsv(qianjiCsv)!.rows;
      expect(defaultCategoryFor(BillSource.qianji, rows[0]), 'sc2-e-survival-food', reason: '三餐(一级)映射餐饮');
      expect(rows[1].topCategory, '', reason: '分类列空，仅二级');
      expect(rows[1].category, '肯德基', reason: '二级分类列值');
      expect(defaultCategoryFor(BillSource.qianji, rows[2]), 'sc2-i-labor-salary', reason: '工资→i-01');

      // 用户验收发现：'生活服务'类目漏映射导致水电费行误标未选分类（橙色）
      final util = ParsedBillRow(
        source: BillSource.qianji,
        raw: const [],
        catalog: loadTestBillCatalog(),
        time: '2026-07-28 17:44',
        category: '',
        topCategory: '生活服务',
        counterparty: '',
        description: '',
        direction: '支出',
        amount: '66.6',
        status: '',
        note: '新的一笔水电费',
      );
      expect(defaultCategoryFor(BillSource.qianji, util), 'sc2-e-survival-housing', reason: '生活服务→居住');
    });

    test('备注取备注列', () {
      final rows = parseBillCsv(qianjiCsv)!.rows;
      expect(rows[0].noteForImport, '豆浆油条');
      expect(rows[1].noteForImport, '', reason: '钱迹无商品说明/交易对方列，备注空即空');
    });
  });

  group('parseBillCsv 随手记（App 导出）', () {
    final feideeCsv = '''
随手记导出文件(headers:v5;xxxxx)
"交易类型","日期","类别","子类别","账户","金额","备注","关联Id"
"支出","2026-07-01 08:23:00","食品酒水","早餐","现金","12.50","豆浆油条",""
"收入","2026-07-08 10:00:00","职业收入","工资","银行卡","18000.00","6月工资",""
"转出","2026-07-10 21:18:00","一般转账","","现金","500.00","","00000000-0000-0000-0000-000000000001"
"转入","2026-07-10 21:18:00","一般转账","","余额宝","500.00","","00000000-0000-0000-0000-000000000001"
"余额变更","2026-07-15 11:05:00","","","现金","-100.00","盘点调整",""
"负债变更","2026-07-16 9:00:00","","","信用卡","2000.00","",""
''';

    test('首行魔数识别为随手记', () {
      final r = parseBillCsv(feideeCsv);
      expect(r, isNotNull);
      expect(r!.source, BillSource.feidee);
      expect(r.rows.length, 6);
    });

    test('转账对/余额变更/负债变更跳过；负金额行不可导入', () {
      final rows = parseBillCsv(feideeCsv)!.rows;
      expect(rows[2].skipReason, '类型「转出」暂不支持');
      expect(rows[3].skipReason, '类型「转入」暂不支持');
      expect(rows[4].skipReason, '类型「余额变更」暂不支持');
      expect(rows.where((r) => r.importable).length, 2);
    });

    test('按一级类别列映射：食品酒水→餐饮、职业收入→工资', () {
      final rows = parseBillCsv(feideeCsv)!.rows;
      expect(defaultCategoryFor(BillSource.feidee, rows[0]), 'sc2-e-survival-food');
      expect(defaultCategoryFor(BillSource.feidee, rows[1]), 'sc2-i-labor-salary');
      expect(rows[0].noteForImport, '豆浆油条', reason: '备注列优先');
    });
  });

  group('parseBillCsv 京东金融', () {
    final jdCsv = '''
导出信息：您可以在京东金融App中查询或导出更多账单
交易时间,交易分类,商户名称,交易说明,金额,收/付款方式,交易状态,收/支,备注
2026-07-01 08:23:00,餐饮美食,肯德基,肯德基宅急送,-45.00,小金库,交易成功,支出,
2026-07-08 10:00:00,退款,某商城,订单退款,88.00,小金库,退款成功,收入,退款单
2026-07-10 21:18:00,转账,京东小金库,充值到小金库,-500.00,银行卡,交易成功,不计收支,
2026-07-12 16:40:00,服饰装扮,优衣库,AIRism体恤,-99.00(已全额退款),小金库,交易成功,支出,
2026-07-15 11:05:00,生活服务,国家电网,7月电费,-86.30,小金库,交易失败,支出,
''';

    test('识别为京东金融（交易说明+商户名称特征），不被误判为支付宝', () {
      final r = parseBillCsv(jdCsv);
      expect(r, isNotNull);
      expect(r!.source, BillSource.jdcom);
    });

    test('金额：负号剥离；括号退款后缀截断', () {
      final rows = parseBillCsv(jdCsv)!.rows;
      expect(rows[0].amountCents, 4500);
      expect(rows[3].amountCents, 9900, reason: '-99.00(已全额退款) → 9900');
    });

    test('状态白名单与退款语义：退款成功收入=退款到账可导；括号金额行跳过', () {
      final rows = parseBillCsv(jdCsv)!.rows;
      expect(rows[0].importable, isTrue);
      expect(rows[1].importable, isTrue, reason: '退款成功+收入=退款到账，合法行');
      expect(rows[2].skipReason, '不计收支');
      expect(rows[3].skipReason, '退款', reason: '金额含(已全额退款)后缀，退款语义跳过');
      expect(rows[4].skipReason, '状态「交易失败」');
    });

    test('备注：备注列优先，空则交易说明', () {
      final rows = parseBillCsv(jdCsv)!.rows;
      expect(rows[0].noteForImport, '肯德基宅急送');
      expect(rows[1].noteForImport, '退款单');
    });
  });

  group('支付宝/京东识别边界', () {
    test('无商品说明但列齐全的文件不误判为支付宝', () {
      // 京东样例去掉交易说明/商户名称两列的独特组合后不应匹配支付宝
      const csv = '交易时间,交易分类,金额,收/付款方式,交易状态,收/支\n'
          '2026-07-01 08:23:00,餐饮美食,45.00,小金库,交易成功,支出';
      expect(parseBillCsv(csv), isNull, reason: '缺商品说明（支付宝）也缺交易说明+商户名称（京东）');
    });
  });
}
