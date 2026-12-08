/// 隐私评分引擎（P2.5 S5.2
/// 规则常数全部来自 `assets/config/score_rules.json`（B1 网页与 App 共用同一规则包，
/// 改分不重编译）；缺维归一化。
library;

import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../business_data.dart' show kBusinessDataDir;

/// 规则包（score_rules.json 的结构化视图）
class ScoreRules {
  const ScoreRules({
    required this.rulesVersion,
    required this.weights,
    required this.perBreach,
    required this.perHighRisk,
    required this.perActiveAuth,
    required this.perZombieAuth,
    required this.deviceSelfCheckLevels,
    required this.behaviorItems,
    required this.bonusBackupCopy,
    required this.grades,
    required this.gradeRiskBelow,
  });

  final int rulesVersion;
  final Map<String, int> weights; // breach/authorization/device/behavior
  final int perBreach;
  final int perHighRisk;
  final int perActiveAuth;
  final int perZombieAuth;

  /// 自评 0-3 级 → 扣分（0=从不检查最重）
  final List<int> deviceSelfCheckLevels;

  /// 行为问卷项（id → 未达标扣分）
  final Map<String, int> behaviorItems;
  final int bonusBackupCopy;

  /// [(min 分, 等级码)] 降序
  final List<(int, String)> grades;
  final int gradeRiskBelow;

  factory ScoreRules.fromJson(Map<String, dynamic> j) {
    final grades = (j['grades'] as List)
        .map((g) => ((g as Map)['min'] as int, g['grade'] as String))
        .toList()
      ..sort((a, b) => b.$1.compareTo(a.$1));
    return ScoreRules(
      rulesVersion: j['rulesVersion'] as int,
      weights: (j['weights'] as Map<String, dynamic>)
          .map((k, v) => MapEntry(k, v as int)),
      perBreach: (j['breach'] as Map<String, dynamic>)['perBreach'] as int,
      perHighRisk: (j['breach'] as Map<String, dynamic>)['perHighRisk'] as int,
      perActiveAuth:
          (j['authorization'] as Map<String, dynamic>)['perActive'] as int,
      perZombieAuth:
          (j['authorization'] as Map<String, dynamic>)['perZombie'] as int,
      deviceSelfCheckLevels:
          ((j['device'] as Map<String, dynamic>)['selfCheckLevels'] as List)
              .cast<int>(),
      behaviorItems: {
        for (final it in ((j['behavior'] as Map<String, dynamic>)['items']
            as List))
          (it as Map<String, dynamic>)['id'] as String:
              it['deduct'] as int,
      },
      bonusBackupCopy:
          (j['behavior'] as Map<String, dynamic>)['bonusBackupCopy'] as int,
      grades: grades,
      gradeRiskBelow: j['gradeRiskBelow'] as int,
    );
  }
}

/// 评分输入（四维；null=该维未测——归一化重算，评分卡注明）
class ScoreInput {
  const ScoreInput({
    this.breachCount,
    this.highRiskCount,
    this.activeAuthCount,
    this.deviceSelfLevel,
    this.behaviorPassed = const {},
    this.hasBackupCopy = false,
  });

  final int? breachCount;
  final int? highRiskCount;

  /// 活跃授权数（全按活跃计）
  final int? activeAuthCount;

  /// 设备自评 0-3（0=从不检查 … 3=定期检查）
  final int? deviceSelfLevel;

  /// 行为项 id → 是否达标
  final Map<String, bool> behaviorPassed;

  /// 「Abscondix外有数据备份副本」奖励分
  final bool hasBackupCopy;
}

class DimensionScore {
  const DimensionScore(
      {required this.key, required this.score, required this.weight, this.missing = false});

  final String key; // breach/authorization/device/behavior
  final int score;
  final int weight;
  final bool missing;
}

class Deduction {
  const Deduction({required this.dimensionKey, required this.amount, required this.reasonCode});

  final String dimensionKey;
  final int amount;

  /// 结构化码（UI 翻译）：如 breach/breaches、device/level、behavior/email2fa
  final String reasonCode;
}

class ScoreResult {
  const ScoreResult({
    required this.total,
    required this.grade,
    required this.dimensions,
    required this.topDeductions,
    required this.rulesVersion,
    required this.missingDimensions,
  });

  final int total;
  final String grade; // excellent/good/pass/risk
  final List<DimensionScore> dimensions;
  final List<Deduction> topDeductions;
  final int rulesVersion;
  final List<String> missingDimensions;
}

/// 纯函数引擎：给定规则包与输入 → 总分/等级/四维/三大扣分项。
/// 缺维=权重归一化重算，不静默按 0 分惩罚。
ScoreResult computeScore(ScoreRules r, ScoreInput input) {
  final dims = <DimensionScore>[];
  final deductions = <Deduction>[];

  if (input.breachCount != null) {
    final breachPenalty = (input.breachCount! * r.perBreach +
            (input.highRiskCount ?? 0) * r.perHighRisk)
        .clamp(0, 100);
    dims.add(DimensionScore(
        key: 'breach', score: 100 - breachPenalty, weight: r.weights['breach']!));
    if (input.breachCount! > 0) {
      deductions.add(Deduction(
          dimensionKey: 'breach',
          amount: input.breachCount!.clamp(0, 100 ~/ r.perBreach) * r.perBreach,
          reasonCode: 'breach/breaches'));
    }
    if ((input.highRiskCount ?? 0) > 0) {
      deductions.add(Deduction(
          dimensionKey: 'breach',
          amount: input.highRiskCount!.clamp(0, 100 ~/ r.perHighRisk) * r.perHighRisk,
          reasonCode: 'breach/high_risk'));
    }
  }

  if (input.activeAuthCount != null) {
    final authPenalty = (input.activeAuthCount! * r.perActiveAuth).clamp(0, 100);
    dims.add(DimensionScore(
        key: 'authorization',
        score: 100 - authPenalty,
        weight: r.weights['authorization']!));
    if (input.activeAuthCount! > 0) {
      deductions.add(Deduction(
          dimensionKey: 'authorization',
          amount: authPenalty,
          reasonCode: 'authorization/active'));
    }
  }

  if (input.deviceSelfLevel != null) {
    final level =
        input.deviceSelfLevel!.clamp(0, r.deviceSelfCheckLevels.length - 1);
    final penalty = r.deviceSelfCheckLevels[level];
    dims.add(DimensionScore(
        key: 'device', score: 100 - penalty, weight: r.weights['device']!));
    if (penalty > 0) {
      deductions.add(Deduction(
          dimensionKey: 'device', amount: penalty, reasonCode: 'device/level'));
    }
  }

  // 行为面恒可测（问卷默认全 false 也有输入）——不缺维
  var behaviorPenalty = 0;
  for (final e in r.behaviorItems.entries) {
    if (input.behaviorPassed[e.key] != true) {
      behaviorPenalty += e.value;
      deductions.add(Deduction(
          dimensionKey: 'behavior', amount: e.value, reasonCode: 'behavior/${e.key}'));
    }
  }
  var behaviorScore = (100 - behaviorPenalty).clamp(0, 100);
  if (input.hasBackupCopy) {
    behaviorScore = (behaviorScore + r.bonusBackupCopy).clamp(0, 100);
  }
  dims.add(DimensionScore(
      key: 'behavior', score: behaviorScore, weight: r.weights['behavior']!));

  // 归一化：总权重按可用维度重算
  final totalWeight = dims.fold<int>(0, (a, d) => a + d.weight);
  final raw = dims.fold<double>(
      0, (a, d) => a + d.score * d.weight / totalWeight);
  final total = raw.round().clamp(0, 100);

  final grade = r.grades.firstWhere(
    (g) => total >= g.$1,
    orElse: () => (0, 'risk'),
  ).$2;

  final top = (deductions..sort((a, b) => b.amount.compareTo(a.amount)))
      .take(3)
      .toList();

  const allDims = ['breach', 'authorization', 'device', 'behavior'];
  final missing = allDims
      .where((k) => !dims.any((d) => d.key == k))
      .toList();

  return ScoreResult(
    total: total,
    grade: grade,
    dimensions: dims,
    topDeductions: top,
    rulesVersion: r.rulesVersion,
    missingDimensions: missing,
  );
}

/// ---- 规则包加载（生产 rootBundle；测试注入构造） ----

const kScoreRulesAsset = 'score_rules.json';

Future<ScoreRules> loadScoreRules() async {
  final raw = await rootBundle.loadString('$kBusinessDataDir/$kScoreRulesAsset');
  return ScoreRules.fromJson(jsonDecode(raw) as Map<String, dynamic>);
}
