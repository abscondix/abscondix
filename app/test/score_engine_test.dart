import 'dart:convert';

import 'package:abscondix/core/privacy/score_engine.dart';
import 'package:flutter_test/flutter_test.dart';

/// 计分公式 v1 的边界值全覆盖（P2.5 S5.2 AC：给定输入→期望分）。
ScoreRules rules() => ScoreRules.fromJson(
    jsonDecode(_rulesJson) as Map<String, dynamic>);

const _rulesJson = '''
{
  "rulesVersion": 1,
  "weights": { "breach": 30, "authorization": 25, "device": 20, "behavior": 25 },
  "breach": { "perBreach": 15, "perHighRisk": 10 },
  "authorization": { "perActive": 8, "perZombie": 5 },
  "device": { "selfCheckLevels": [25, 18, 10, 0] },
  "behavior": {
    "items": [
      { "id": "email2fa", "deduct": 25 },
      { "id": "passwordManager", "deduct": 25 },
      { "id": "autolock", "deduct": 20 },
      { "id": "backupHabit", "deduct": 15 },
      { "id": "publicWifi", "deduct": 15 }
    ],
    "bonusBackupCopy": 5
  },
  "grades": [
    { "min": 80, "grade": "excellent" },
    { "min": 65, "grade": "good" },
    { "min": 50, "grade": "pass" }
  ],
  "gradeRiskBelow": 50,
  "missing": "normalize"
}
''';

void main() {
  test('满分：零泄露+零授权+自评3级+行为全达标+奖励 → 100/excellent', () {
    final r = computeScore(
        rules(),
        const ScoreInput(
          breachCount: 0,
          highRiskCount: 0,
          activeAuthCount: 0,
          deviceSelfLevel: 3,
          behaviorPassed: {
            'email2fa': true,
            'passwordManager': true,
            'autolock': true,
            'backupHabit': true,
            'publicWifi': true
          },
          hasBackupCopy: true,
        ));
    expect(r.total, 100);
    expect(r.grade, 'excellent');
    expect(r.topDeductions, isEmpty);
    expect(r.missingDimensions, isEmpty);
  });

  test('D1 公式：100 - min(100, 15×泄露 + 10×高危)——封顶与线性段', () {
    // 线性段：2 泄露+1 高危 = 40 罚 → D1=60
    var r = computeScore(rules(), const ScoreInput(breachCount: 2, highRiskCount: 1));
    expect(r.dimensions.firstWhere((d) => d.key == 'breach').score, 60);
    // 封顶：10 泄露+5 高危 = 200 → 封 100 → D1=0
    r = computeScore(rules(), const ScoreInput(breachCount: 10, highRiskCount: 5));
    expect(r.dimensions.firstWhere((d) => d.key == 'breach').score, 0);
  });

  test('D3 自评映射：0级=25扣 / 1级=18 / 2级=10 / 3级=0', () {
    final expectPenalty = [25, 18, 10, 0];
    for (var lv = 0; lv <= 3; lv++) {
      final r = computeScore(rules(), ScoreInput(deviceSelfLevel: lv));
      expect(r.dimensions.firstWhere((d) => d.key == 'device').score, 100 - expectPenalty[lv],
          reason: 'level $lv');
    }
  });

  test('D4 行为：未达标逐项扣（25+20+15+15=75 罚 → 25）', () {
    final r = computeScore(rules(), const ScoreInput(behaviorPassed: {
      'email2fa': true,
    }));
    expect(r.dimensions.firstWhere((d) => d.key == 'behavior').score, 25);
  });

  test('等级阈值：80/65/50 边界（含权重精确算）', () {
    // D1=100 D2=100 D3=75（自评0级25扣）D4=100 → (30+25+15+25)=95
    final d3Zero = computeScore(
        rules(),
        const ScoreInput(
          breachCount: 0,
          activeAuthCount: 0,
          deviceSelfLevel: 0,
          behaviorPassed: {
            'email2fa': true,
            'passwordManager': true,
            'autolock': true,
            'backupHabit': true,
            'publicWifi': true
          },
        ));
    expect(d3Zero.total, 95);
    expect(d3Zero.grade, 'excellent');

    // 全部最差（无奖励）：D1=0 D2=0 D3=75 D4=0 → 15
    final worst = computeScore(rules(),
        const ScoreInput(breachCount: 10, highRiskCount: 5, activeAuthCount: 20, deviceSelfLevel: 0));
    expect(worst.total, 15);
    expect(worst.grade, 'risk');

    // 65/50 边界由 grade 表驱动：
    // D1=100 D2=20 D3=100 D4=100 → 30+5+20+25 = 80 → 恰在 excellent 门槛
    final boundary80 = computeScore(
        rules(),
        const ScoreInput(
          breachCount: 0,
          activeAuthCount: 10,
          deviceSelfLevel: 3,
          behaviorPassed: {
            'email2fa': true,
            'passwordManager': true,
            'autolock': true,
            'backupHabit': true,
            'publicWifi': true
          },
        ));
    expect(boundary80.total, 80);
    expect(boundary80.grade, 'excellent');

    // D3=90（2级）同上其余 → 30+5+18+25 = 78 → good
    final good = computeScore(
        rules(),
        const ScoreInput(
          breachCount: 0,
          activeAuthCount: 10,
          deviceSelfLevel: 2,
          behaviorPassed: {
            'email2fa': true,
            'passwordManager': true,
            'autolock': true,
            'backupHabit': true,
            'publicWifi': true
          },
        ));
    expect(good.total, 78);
    expect(good.grade, 'good');
  });

  test('缺维归一化：只测行为面 → 权重重算，总分可比且注明缺维', () {
    final r = computeScore(
        rules(),
        const ScoreInput(behaviorPassed: {
          'email2fa': true,
          'passwordManager': true,
          'autolock': true,
          'backupHabit': true,
          'publicWifi': true
        }));
    expect(r.missingDimensions, containsAll(['breach', 'authorization', 'device']));
    // 仅行为=满分 → 100
    expect(r.total, 100);
  });

  test('三大扣分项：按扣分额降序取三', () {
    final r = computeScore(rules(), const ScoreInput(
      breachCount: 2,
      highRiskCount: 1,
      activeAuthCount: 5,
      deviceSelfLevel: 0,
    ));
    expect(r.topDeductions.length, 3);
    // 期望降序：D2授权40 > D1泄露30 > D3设备25（高危10 落榜）
    expect(r.topDeductions.first.amount, 40);
    expect(r.topDeductions.first.reasonCode, 'authorization/active');
    expect(r.topDeductions[1].amount, 30);
    expect(r.topDeductions[2].amount, 25);
  });
}
