/// 订阅识别引擎（2026-09-14）纯函数测试：周期判定/分组/剔除/日历推进。
library;

import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/data/entities.dart';
import 'package:abscondix/features/subscription/subscription_engine.dart';

TransactionEntry txn(String note, int amount, String ymd, {String kind = 'expense'}) =>
    TransactionEntry(
      uuid: 't-$note-$ymd',
      createdAt: '${ymd}T00:00:00.000000Z',
      updatedAt: '${ymd}T00:00:00.000000Z',
      bookUuid: 'bk',
      categoryUuid: 'cat',
      kind: kind,
      amount: amount,
      note: note,
      occurredAt: '${ymd}T00:00:00.000000Z',
    );

void main() {
  test('月度识别：3 笔同备注同金额间隔 ~30 天 → monthly + 月成本=金额', () {
    final subs = detectSubscriptions([
      txn('某视频会员', 2500, '2026-07-05'),
      txn('某视频会员', 2500, '2026-08-04'),
      txn('某视频会员', 2500, '2026-09-03'),
    ]);
    expect(subs, hasLength(1));
    final s = subs.single;
    expect(s.cycle, 'monthly');
    expect(s.count, 3);
    expect(s.monthlyCostCents, 2500);
    expect(s.lastChargeYmd, '2026-09-03');
    expect(s.nextExpectedYmd, '2026-10-03', reason: '日历推进一月');
  });

  test('季/年识别 + 月成本折算 + 按成本降序', () {
    final subs = detectSubscriptions([
      txn('季度服务', 9000, '2026-01-10'),
      txn('季度服务', 9000, '2026-04-10'),
      txn('年度服务', 12000, '2025-06-01'),
      txn('年度服务', 12000, '2026-06-01'),
    ]);
    expect(subs.map((s) => s.cycle), ['quarterly', 'yearly']);
    expect(subs.firstWhere((s) => s.cycle == 'quarterly').monthlyCostCents, 3000);
    expect(subs.firstWhere((s) => s.cycle == 'yearly').monthlyCostCents, 1000);
  });

  test('间隔不稳定 / 仅一笔 / 空备注 / 非支出 / 金额不同 → 不识别', () {
    expect(
        detectSubscriptions([
          txn('随机消费', 1000, '2026-01-01'),
          txn('随机消费', 1000, '2026-01-20'), // 19 天：窗口外
        ]),
        isEmpty);
    expect(detectSubscriptions([txn('只一次', 1000, '2026-01-01')]), isEmpty);
    expect(
        detectSubscriptions([
          txn('', 1000, '2026-01-01'),
          txn('', 1000, '2026-02-01'),
        ]),
        isEmpty,
        reason: '空备注无法定位收款方');
    expect(
        detectSubscriptions([
          txn('工资', 100000, '2026-01-01', kind: 'income'),
          txn('工资', 100000, '2026-02-01', kind: 'income'),
        ]),
        isEmpty,
        reason: '仅支出参与订阅识别');
    expect(
        detectSubscriptions([
          txn('变价服务', 1000, '2026-01-01'),
          txn('变价服务', 1200, '2026-02-01'), // 金额不同=不同组
        ]),
        isEmpty);
  });

  test('忽略列表剔除（dismissed 键=备注|金额）', () {
    final list = [
      txn('会员A', 2500, '2026-07-01'),
      txn('会员A', 2500, '2026-08-01'),
    ];
    expect(detectSubscriptions(list), hasLength(1));
    expect(detectSubscriptions(list, dismissed: {'会员A|2500'}), isEmpty);
  });

  test('nextOccurrenceYmd：月末溢出归一（1-31 月推 → 2 月末）', () {
    expect(nextOccurrenceYmd('2026-01-31', 'monthly'), '2026-02-28',
        reason: '日钳制：目标月无 31 日取月末');
    expect(nextOccurrenceYmd('2026-02-28', 'quarterly'), '2026-05-28');
    expect(nextOccurrenceYmd('2026-06-15', 'yearly'), '2027-06-15');
  });

  test('matchCycle 窗口边界', () {
    expect(matchCycle([26]), 'monthly');
    expect(matchCycle([35]), 'monthly');
    expect(matchCycle([36]), isNull, reason: '超出月度窗口且非季/年');
    expect(matchCycle([30, 31, 29]), 'monthly');
    expect(matchCycle([30, 60]), isNull, reason: '混合间隔不命中');
  });
}
