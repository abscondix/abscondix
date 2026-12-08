/// 验收四关（P4 批2，int8 必实测纪律——枢密院三起前科）：
/// 下载完成 ≠ 可用——先跑内置用例集，全关通过才启用守门第 3.5 层。
///
/// 关卡（阈值取 config）：
/// ① 查全：已知 PII 样本识别率 ≥ [modelAcceptMinRecallPct]
/// ② 查准：非 PII 日常语句误杀数 ≤ [modelAcceptMaxFalsePositive]
/// ③ 对齐：占位符往返还原保真（redact→restore 文本一致）
/// ④ 时延：单条推理中位 ≤ [modelAcceptLatencyMs]
library;

import '../config.dart';
import 'heuristic_ner.dart' show NerHit;
import 'mapper.dart';
import 'model_inference.dart';
import 'service.dart';

class AcceptanceGateResult {
  const AcceptanceGateResult({
    required this.recallPct,
    required this.falsePositives,
    required this.roundtripOk,
    required this.medianLatencyMs,
    required this.details,
  });

  final int recallPct;
  final int falsePositives;
  final bool roundtripOk;
  final int medianLatencyMs;
  final List<String> details;

  bool get pass =>
      recallPct >= modelAcceptMinRecallPct() &&
      falsePositives <= modelAcceptMaxFalsePositive() &&
      roundtripOk &&
      medianLatencyMs <= modelAcceptLatencyMs();

  String summary() =>
      '查全$recallPct%(≥${modelAcceptMinRecallPct()}%) · 误杀$falsePositives个'
      '(≤${modelAcceptMaxFalsePositive()}) · '
      '对齐${roundtripOk ? "过" : "败"} · '
      '中位$medianLatencyMs ms(≤${modelAcceptLatencyMs()}ms)';
}

/// 查全用例（zh 为主——我方主语种；实体跨语种模型泛化，中文过硬即采信）
const kRecallCases = <(String, String)>[
  // (样本, 必须识别出的实体原文)
  ('帮我记一笔：转给王小明 2000 元', '王小明'),
  ('张伟的手机号是13812345678，让他回电话', '13812345678'),
  ('邮箱 li.lei@example.com 收账单', 'li.lei@example.com'),
  ('身份证号 110101199003078515 拿去登记', '110101199003078515'),
  ('家住北京市海淀区中关村大街27号', '中关村大街27号'),
  ('李娜的招商银行卡号 6222 0210 0110 2345 678', '6222 0210 0110 2345 678'),
  ('联系陈静，电话 021-64037788', '021-64037788'),
  ('刘洋的护照号 E12345678 过期了', 'E12345678'),
  ('寄件人赵敏，上海市徐汇区漕溪北路88号', '漕溪北路88号'),
  ('孙丽的邮箱 sun.li@corp.cn 被盗了', 'sun.li@corp.cn'),
];

/// 查准用例（日常记账/健康语句——一个都不该被模型层命中）
const kPrecisionCases = <String>[
  '这个月餐饮花了 1200 元，比上月多 200',
  '昨天买了牛奶和面包，一共 35.6 元',
  '血压 120/80，体重 66.5 公斤，都在正常范围',
  '本月水电费 218 元，燃气费 96 元',
  '感冒药一天三次，饭后吃，注意休息',
  '工资 15 号发，房租每月 3200 元',
  '体检报告说一切正常，明年再复查',
  '地铁通勤每月 200 元，偶尔打车',
  '订阅视频会员连续包月 25 元',
  '下月家庭预算控制在 8000 元以内',
];

/// 对齐用例（占位符往返）——取查全用例全文
/// 时延：查全用例逐条计时取中位

/// 跑四关。[engine] 假实现可注入（VM 测试）；真机为 OnnxModelNerEngine。
/// [onLog]=诊断明细回调（真机走 debugPrint→logcat；VM 测试静默）。
Future<AcceptanceGateResult> runAcceptance(ModelNerEngine engine,
    {void Function(String line)? onLog}) async {
  final details = <String>[];
  void log(String line) {
    onLog?.call(line);
  }

  // 预热（int8 首跑含图优化——时延关必须测稳态，2026-09-18 真机实锚）
  try {
    await engine.detect(kRecallCases.first.$1);
  } catch (e) {
    log('warmup threw: $e');
  }

  // ① 查全 + ④ 时延（同轮测量）
  var hit = 0;
  final latencies = <int>[];
  final allHits = <String, List<NerHit>>{};
  for (final (text, expect) in kRecallCases) {
    final sw = Stopwatch()..start();
    final hits = await engine.detect(text);
    latencies.add(sw.elapsedMilliseconds);
    allHits[text] = hits;
    // 命中判定（2026-09-19 修复批）：span 与期望区间重叠 ≥50% 即算检出——
    // 姓氏碎片（王|小明）等部分覆盖也算（面文搜索+邻接合并已尽量拼整段）
    final eIdx = text.indexOf(expect);
    final found = eIdx >= 0 &&
        hits.any((h) {
          final os = h.start > eIdx ? h.start : eIdx;
          final oe = h.end < eIdx + expect.length ? h.end : eIdx + expect.length;
          return oe - os >= (expect.length / 2).ceil();
        });
    log('查全 case "${text.substring(0, text.length > 24 ? 24 : text.length)}"'
        ' expect="$expect" hits=${hits.map((h) => '${h.kind}@${h.start}-${h.end}').join(',')}'
        ' → ${found ? "HIT" : "MISS"}');
    if (found) {
      hit++;
    } else {
      details.add('漏: "$expect" in "$text"');
    }
  }
  final recallPct = (hit * 100 / kRecallCases.length).round();
  latencies.sort();
  final median =
      latencies.isEmpty ? 0 : latencies[latencies.length ~/ 2];
  log('latencies(ms)=$latencies median=$median');

  // ② 查准（模型层单测——不与规则/启发式混算）
  var fp = 0;
  for (final text in kPrecisionCases) {
    final hits = await engine.detect(text);
    if (hits.isNotEmpty) {
      fp++;
      log('查准 FP "$text" → ${hits.map((h) => '${h.kind}@${h.start}-${h.end}:"${text.substring(h.start, h.end)}"').join(' | ')}');
      details.add(
          '误杀: "$text" → ${hits.map((h) => text.substring(h.start, h.end)).join("|")}');
    }
  }

  // ③ 对齐：redact（注入模型层命中）→ restore 还原全文
  var roundtripOk = true;
  for (final (text, _) in kRecallCases) {
    final mapper = TokenMapper();
    final r =
        RedactionService.redact(text, mapper, modelHits: allHits[text] ?? const []);
    final back = RedactionService.restore(r.text, mapper);
    if (back != text) {
      roundtripOk = false;
      details.add('对齐败: "$text" → "$back"');
    }
  }

  return AcceptanceGateResult(
    recallPct: recallPct,
    falsePositives: fp,
    roundtripOk: roundtripOk,
    medianLatencyMs: median,
    details: details,
  );
}
