/// 出网脱敏 v2（三层编排）。
///
/// redact(text, mapper, level) → 占位符文本；restore(reply, mapper) 端上还原。
/// 档位：min（规则核心强规则）/ standard（规则全开+启发式 NER）/ max（+行政区）。
/// 守门层自身不出网；映射只存本地；替换数返回审计用。
library;

import 'heuristic_ner.dart';
import 'mapper.dart';
import 'rules.dart';

class RedactResult {
  const RedactResult(this.text, this.counts);

  /// 脱敏后文本（出网）
  final String text;

  /// 替换数（按类别；审计展示「脱敏：标准 · 替换 N 处」）
  final Map<String, int> counts;

  int get total => counts.values.fold(0, (a, b) => a + b);
}

class RedactionService {
  static const kLevelMin = 'min';
  static const kLevelStandard = 'standard';
  static const kLevelMax = 'max';

  /// 出网守门（默认标准档）。[extraTerms]=隐私档案词条（二期，现为空）。
  /// [modelHits]=端侧模型层命中（P4 批2 守门第 3.5 层——下载+验收四关通过
  /// 后由 ask() 管线异步算好传入；与启发式并集，合并策略同全局：长跨度优先）。
  static RedactResult redact(
    String text,
    TokenMapper mapper, {
    String level = kLevelStandard,
    Iterable<String> extraTerms = const [],
    List<NerHit> modelHits = const [],
  }) {
    if (text.isEmpty) return const RedactResult('', {});
    final lenient = level == kLevelMin;

    // 第 0 层：隐私档案词条（二期）+ 本会话已登记词（复现遮蔽——第二次出现
    // 即使无线索也持续遮蔽，mapper.originals()）
    final terms = {...extraTerms, ...mapper.originals};
    final spans = <({int start, int end, String kind, String canonical})>[];
    for (final term in terms) {
      if (term.isEmpty) continue;
      var idx = text.indexOf(term);
      while (idx >= 0) {
        spans.add((start: idx, end: idx + term.length, kind: 'PROFILE', canonical: term));
        idx = text.indexOf(term, idx + term.length);
      }
    }

    // 第 1 层：规则引擎（宽松档跳 minOff）
    for (final h in RedactionRules.apply(text, lenient: lenient)) {
      spans.add((start: h.start, end: h.end, kind: h.kind, canonical: h.canonical));
    }

    // 第 2 层：启发式 NER（宽松档关闭；严格档加行政区）
    if (!lenient) {
      for (final h in HeuristicNer.apply(text, strict: level == kLevelMax)) {
        spans.add((start: h.start, end: h.end, kind: h.kind, canonical: ''));
      }
    }

    // 第 3.5 层：端侧模型（P4 批2；宽容档同关——免打搅模式只留强规则）
    if (!lenient) {
      for (final h in modelHits) {
        spans.add((start: h.start, end: h.end, kind: h.kind, canonical: ''));
      }
    }

    // 合并去重：长跨度优先，重叠即弃短；同起点取先注册（规则优先于 NER）
    final sorted = spans.toList()
      ..sort((a, b) => b.end - b.start != a.end - a.start
          ? (b.end - b.start).compareTo(a.end - a.start)
          : a.start.compareTo(b.start));
    final taken = <({int start, int end, String kind, String canonical})>[];
    for (final s in sorted) {
      final overlap = taken.any((k) => s.start < k.end && k.start < s.end);
      if (!overlap) taken.add(s);
    }
    taken.sort((a, b) => a.start.compareTo(b.start));

    // 换占位符（从后往前替换保 span 稳定）
    var out = text;
    final counts = <String, int>{};
    for (final s in taken.reversed) {
      final token = mapper.tokenFor(s.kind, s.canonical.isNotEmpty
          ? s.canonical
          : text.substring(s.start, s.end));
      out = out.replaceRange(s.start, s.end, token);
      counts[s.kind] = (counts[s.kind] ?? 0) + 1;
    }
    return RedactResult(out, counts);
  }

  /// 端上还原（展示/落库；未命中的占位符原样保留）
  static String restore(String text, TokenMapper mapper) => mapper.restore(text);

  /// 匿名单发（v2 P3 脱敏 L2 用）：无映射状态——占位符为 [KIND]（不带
  /// 编号，导入端无需还原也不可还原）；纪律同全局（宁可误杀）。
  /// [extraTerms]=隐私档案词条（审查 CR-B8-014：L2 与 AI 出网共用词条源）。
  static String redactAnonymous(String text,
      {String level = kLevelStandard, Iterable<String> extraTerms = const []}) {
    if (text.isEmpty) return text;
    final r = redact(text, TokenMapper(), level: level, extraTerms: extraTerms);
    return r.text.replaceAllMapped(
        RegExp(r'\[([A-Z_]+)_\d+\]'), (m) => '[${m.group(1)}]');
  }
}
