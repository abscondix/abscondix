/// 原型假数据（设计验证件——与方向稿同一数据集，不含真实信息）。
library;

import 'package:flutter/material.dart';

import 'proto_theme.dart';

class Txn {
  final String title, sub, emoji;
  final Color bg;
  final String amt; // 已格式化（含符号）
  final bool positive;
  const Txn(this.title, this.sub, this.emoji, this.bg, this.amt, this.positive);
}

class DayGroup {
  final String head, sum;
  final Color? sumColor;
  final List<Txn> rows;
  const DayGroup(this.head, this.sum, this.rows, {this.sumColor});
}

/// 今日要务（落地页数据）
class Todo {
  final String title, sub, emoji;
  final String tag; // 日程/清单/健忘
  final bool urgent;
  const Todo(this.title, this.sub, this.emoji, this.tag, {this.urgent = false});
}

// 分类 tonal 色由 token 提供
final txns = <DayGroup>[
  DayGroup('今天 · 10月8日', '−92.50', [
    Txn('盒马 · 生鲜', '餐饮 · 微信支付', '🛒', ProtoTokens.coralContainer, '−86.50', false),
    Txn('地铁 14 号线', '交通 · 交通卡', '🚇', ProtoTokens.blueContainer, '−6.00', false),
  ]),
  DayGroup('昨天 · 10月7日', '+9,500.00', [
    Txn('工资 · 10 月', '工资 · 招商银行', '💰', ProtoTokens.primaryContainer, '+12,000.00', true),
    Txn('房租', '住房 · 招商银行', '🏠', ProtoTokens.slateContainer, '−2,500.00', false),
  ], sumColor: ProtoTokens.primary),
  DayGroup('10月5日', '−32.80', [
    Txn('外卖 · 兰州拉面', '餐饮 · 微信支付', '🍜', ProtoTokens.coralContainer, '−32.80', false),
  ]),
];

final todos = <Todo>[
  Todo('09:30 牙医复诊', '日程 · 提前 30 分钟出发', '🦷', '日程'),
  Todo('给妈妈买生日礼物', '清单 · 本周五前', '🎁', '清单', urgent: true),
  Todo('确认健身卡续费', '健忘事务 · 3 天未见行动', '🏋️', '健忘', urgent: true),
  Todo('缴物业费', '日程 · 10月10日到期', '🏢', '日程'),
];

const domainDigests = [
  ('💰', '本月支出 ¥3,486', '餐饮占比 38%'),
  ('📦', '物品 128 件', '3 件保修将到期'),
  ('❤️', '今晚 21:00 服药', '血压记录连续 7 天'),
];
