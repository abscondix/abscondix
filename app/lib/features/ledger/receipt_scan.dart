/// 收据识别解析器（2026-09-11 白天批）：OCR 行重组文本 → 结构化（商家/总额/日期）。
///
/// 纯函数零依赖（VM 可测）。输入=OCR recognize 的重组文本（每行一条，列间
/// 双空格——条带+行重组管线输出）；设计取向**保守高置信**：
/// - 总额：关键词行（合计/实付/TOTAL…）优先 > 行尾金额最大者（排除找零/单号行）
/// - 日期：多格式正则，取合法范围内（2020-2030）**最后一次出现**（收据尾部
///   时间戳比商品编号更像交易时刻；OCR 把商品条码识别成日期的防误）
/// - 商家：头部 3 行内挑非数字非日期行，常见业态后缀（店/超市/中心…）优先
/// 任一字段可空——调用方按空态降级（仍打开表单人工填），不猜不臆造。
library;

import '../../../core/config.dart';

class ReceiptScanResult {
  final String? merchant;
  final int? totalCents;
  final DateTime? occurredAt;

  /// 原文回填备注（用户校对底稿）
  final String rawText;
  const ReceiptScanResult(
      {this.merchant, this.totalCents, this.occurredAt, required this.rawText});
}

final _amountRe = RegExp(r'(?:¥|￥|RMB[:：]?)?\s*(\d{1,7})(?:[.,，]\s*(\d{1,2}))?');
final _cjk = RegExp(r'[\u3400-\u4dbf\u4e00-\u9fff]');

/// 总额关键词（行内含其一且行内存在金额 → 该行金额候选优先级最高）
final _totalKeywords = [
  '合计', '总计', '实付', '应付', '实收', '总额', '小计',
  'TOTAL', 'Total', 'total', 'AMOUNT', 'Amount', 'PAID',
];

/// 排除行（金额出现在这些行不参与总额竞争：找零/会员/单号/时间）
final _excludeKeywords = [
  '找零', '会员', '积分', '单号', '流水', '工单', '收银', '电话',
  '微信', '支付宝', '收款码', 'CHANGE', 'NO.', 'ID',
];

/// 日期模式（按特异性排序）：ISO/年月日/斜杠/紧凑
final _datePatterns = [
  RegExp(r'(\d{4})[-/.年](\d{1,2})[-/.月](\d{1,2})日?'),
  RegExp(r'(\d{4})(\d{2})(\d{2})'),
];

/// 商家业态后缀（命中优先）
const _merchantSuffixes = ['店', '超市', '中心', '药房', '药店', '餐厅', '便利店',
  '商场', '百货', '书城', '药房', '门诊', '医院', '银行', '加油站'];

ReceiptScanResult parseReceipt(String ocrText) {
  final lines =
      ocrText.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
  if (lines.isEmpty) return ReceiptScanResult(rawText: ocrText);

  return ReceiptScanResult(
    merchant: _merchant(lines),
    totalCents: _totalCents(lines),
    occurredAt: _occurredAt(lines),
    rawText: ocrText,
  );
}

/// 行内所有金额（cents；无小数部分按元整数处理）
List<int> _amountsIn(String line) {
  final out = <int>[];
  for (final m in _amountRe.allMatches(line)) {
    final yuan = int.tryParse(m.group(1)!) ?? -1;
    if (yuan < 0) continue;
    final frac = m.group(2);
    final cents = frac == null ? yuan * 100 : yuan * 100 + (int.tryParse(frac) ?? 0);
    out.add(cents);
  }
  return out;
}

int? _totalCents(List<String> lines) {
  // ①关键词行（含排除词的跳过——如「应收金额」出现在单号行附近）
  int? keywordHit;
  for (final l in lines) {
    if (_excludeKeywords.any(l.contains)) continue;
    if (_totalKeywords.any(l.contains)) {
      final amounts = _amountsIn(l).where((c) => c > 0).toList();
      if (amounts.isNotEmpty) {
        keywordHit = amounts.last; // 「合计: 25.00」行尾为总额
        break;
      }
    }
  }
  if (keywordHit != null) return keywordHit;
  // ②全文最大行尾金额（收据总额通常是最大数；无小数部分的纯整数编号
  //  噪声大——只认带小数位或带货币符的）
  int? maxCents;
  for (final l in lines) {
    if (_excludeKeywords.any(l.contains)) continue;
    if (!_amountRe.hasMatch(l)) continue;
    final hasFracOrSymbol = RegExp(r'[.,，]\s*\d{1,2}\b|[¥￥]').hasMatch(l);
    if (!hasFracOrSymbol) continue;
    for (final c in _amountsIn(l)) {
      if (c > 0 && (maxCents == null || c > maxCents)) maxCents = c;
    }
  }
  return maxCents;
}

DateTime? _occurredAt(List<String> lines) {
  DateTime? last;
  for (final l in lines) {
    if (_excludeKeywords.any(l.contains)) continue;
    for (final re in _datePatterns) {
      for (final m in re.allMatches(l)) {
        final y = int.tryParse(m.group(1)!) ?? 0;
        final mo = int.tryParse(m.group(2)!) ?? 0;
        final d = int.tryParse(m.group(3)!) ?? 0;
        if (y < 2020 || y > 2030 || mo < 1 || mo > 12 || d < 1 || d > 31) continue;
        final dt = DateTime(y, mo, d);
        if (dt.year == y && dt.month == mo && dt.day == d) last = dt;
      }
    }
  }
  return last;
}

String? _merchant(List<String> lines) {
  // 后缀匹配前剥尾部括号/标点（「实惠便利店（科技园店）」以「店）」结尾）
  bool endsWithMerchant(String l) {
    final bare = l.replaceAll(RegExp(r'[）)\]】」]+$'), '');
    return _merchantSuffixes.any(bare.endsWith);
  }

  for (final l in lines.take(receiptMerchantScanLines())) {
    if (l.length < 2) continue;
    if (_amountRe.hasMatch(l) && l.replaceAll(RegExp(r'[¥￥\d.,，\s]'), '').isEmpty) {
      continue; // 纯数字/金额行
    }
    if (_datePatterns.any((re) => re.hasMatch(l)) && !_cjk.hasMatch(l)) continue;
    if (endsWithMerchant(l)) return l; // 业态后缀立即命中
  }
  // 无后缀命中：回头取头部第一行「文字为主」的行（含 CJK 且无金额）
  for (final l in lines.take(receiptMerchantScanLines())) {
    if (_cjk.hasMatch(l) && _amountsIn(l).isEmpty) return l;
  }
  return null;
}
