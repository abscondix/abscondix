/// 金额展示格式化（分 → 元）。规约：库与传输层整数分，仅展示层转换。
library;

/// 常用币种符号（spec-currency-accounts：开放字符串，未知码返回码本身）
String currencySymbol(String code) => switch (code) {
      'CNY' => '¥',
      'USD' => r'$',
      'EUR' => '€',
      'GBP' => '£',
      'JPY' => 'JP¥',
      'HKD' => 'HK\$',
      _ => code,
    };

/// 1234 -> '12.34'; 5 -> '0.05'; -45 -> '-0.45'
String formatCents(int cents) {
  final sign = cents < 0 ? '-' : '';
  final abs = cents.abs();
  return '$sign${abs ~/ 100}.${(abs % 100).toString().padLeft(2, '0')}';
}

/// 用户输入的元字符串 -> 分。非法输入返回 null。
/// '12.34' -> 1234; '12.3' -> 1230; '12' -> 1200; '.5' -> 50
/// [allowNegative]=true 时支持负号（期初余额/负债场景）：
/// '-100' -> -10000; '-0.5' -> -50；正数输入不受影响
int? parseYuanToCents(String input, {bool allowNegative = false}) {
  var s = input.trim();
  if (s.isEmpty) return null;
  var neg = false;
  if (s.startsWith('-')) {
    if (!allowNegative) return null;
    neg = true;
    s = s.substring(1);
    if (s.isEmpty) return null;
  }
  final re = RegExp(r'^(\d*)(?:\.(\d{0,2}))?$');
  final m = re.firstMatch(s);
  if (m == null) return null;
  final yuan = m.group(1) ?? '';
  final frac = (m.group(2) ?? '').padRight(2, '0');
  if (yuan.isEmpty && (m.group(2) ?? '').isEmpty) return null;
  final cents = int.tryParse('$yuan$frac');
  if (cents == null) return null;
  return neg ? -cents : cents;
}
