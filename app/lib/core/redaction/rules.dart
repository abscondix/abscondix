/// 出网脱敏 v2（规则引擎：正则 + 校验算法）。
///
/// 移植自 privy_council rules.py 思想（纯 Dart 重写）。语言无关部分（邮箱/IP/
/// 数字类）对任何语言生效。纪律：**宁可误杀不可漏杀**；高误杀规则标 minOff
/// （宽松档跳过）；防误杀精华继承：护照仅键值式、银行卡 Luhn+双条件、
/// 口语密码值限非 CJK（防"密码是什么"）。
library;

class RuleHit {
  const RuleHit(this.start, this.end, this.kind, this.canonical);

  final int start;
  final int end;
  final String kind;
  final String canonical;

  int get length => end - start;
}

class RedactionRules {
  /// [lenient]=true 跳过 minOff 高误杀规则（宽松档）
  static List<RuleHit> apply(String text, {bool lenient = false}) {
    final hits = <RuleHit>[];
    void add(int s, int e, String kind, [String? canonical]) =>
        hits.add(RuleHit(s, e, kind, canonical ?? text.substring(s, e)));

    _secretsAndAccounts(text, add);
    _idCards(text, add);
    _passports(text, add);
    _phones(text, add, lenient);
    _bankCards(text, add);
    _emails(text, add);
    _ips(text, add);
    _plates(text, add);
    _doors(text, add);
    return hits;
  }

  // ---------- 边界工具（不用 lookbehind——兼容面最大） ----------

  static bool _nonDigitAt(String t, int i) => i < 0 || i >= t.length || !_isDigit(t[i]);

  static bool _isDigit(String c) =>
      c.codeUnitAt(0) >= 0x30 && c.codeUnitAt(0) <= 0x39;

  /// 数字串边界完整（前后非数字——防长数字内截段误配）
  static bool _digitBounded(String t, RegExpMatch m) =>
      _nonDigitAt(t, m.start - 1) && _nonDigitAt(t, m.end);

  // ---------- 密码/密钥/验证码/账号（键值式，优先级最高） ----------

  static const _secretLabels = [
    '密码', '口令', '验证码', '秘钥', '密钥', 'secret', 'token', 'apikey', 'pass',
    'password', 'key',
  ];
  static const _accountLabels = [
    '微信号', '加微信', '微信', 'wx', 'vx', 'v信', '威信', 'QQ', 'qq', '扣扣', '企鹅',
    '支付宝', '淘宝', '京东', '抖音', '微博', '网名', '昵称', '用户名', '登录名',
  ];
  static final _valueRe = RegExp(r'[A-Za-z0-9!@#\$%^&*_\-+=.?/]{3,40}');

  static void _secretsAndAccounts(String t, void Function(int, int, String, [String?]) add) {
    for (final m in RegExp('(?:${_secretLabels.map(RegExp.escape).join('|')})'
            r'[号号码码]?\s*[/:：=是]\s*')
        .allMatches(t)) {
      final v = _valueRe.matchAsPrefix(t, m.end);
      if (v != null) {
        add(m.start, v.end, 'SECRET');
      }
    }
    for (final m in RegExp('(?:${_accountLabels.map(RegExp.escape).join('|')})'
            r'[号号码码]?\s*[/:：=是]\s*')
        .allMatches(t)) {
      // 账号值放宽：允许下划线点横杠邮箱式
      final v = RegExp(r'[A-Za-z0-9_\-.@]{3,40}').matchAsPrefix(t, m.end);
      if (v != null) {
        add(m.start, v.end, 'ACCOUNT');
      }
    }
    // 零分隔纯数字验证码：(?<!\d)验证码\d{4,8}(?!\d)
    for (final m in RegExp('验证码\\d{4,8}').allMatches(t)) {
      if (_digitBounded(t, m)) {
        add(m.start, m.end, 'SECRET');
      }
    }
  }

  // ---------- 身份证（GB11643 加权 checksum） ----------

  static const _idWeights = [7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2];
  static const _idCheckDigits = '10X98765432';

  static void _idCards(String t, void Function(int, int, String, [String?]) add) {
    for (final m in RegExp(r'\d{17}[\dXx]').allMatches(t)) {
      if (!_digitBounded(t, m)) continue;
      if (!_idValid(m.group(0)!)) continue;
      add(m.start, m.end, 'ID_CARD');
    }
  }

  static bool _idValid(String s) {
    var sum = 0;
    for (var i = 0; i < 17; i++) {
      sum += (s.codeUnitAt(i) - 0x30) * _idWeights[i];
    }
    final expect = _idCheckDigits[sum % 11];
    if (s[17].toUpperCase() != expect) return false;
    // 出生段结构校验
    final y = int.parse(s.substring(6, 10));
    final mo = int.parse(s.substring(10, 12));
    final d = int.parse(s.substring(12, 14));
    if (y < 1900 || y > 2100 || mo < 1 || mo > 12 || d < 1 || d > 31) return false;
    return true;
  }

  // ---------- 护照（仅键值式——防产品序列号误杀） ----------

  static void _passports(String t, void Function(int, int, String, [String?]) add) {
    for (final m in RegExp(r'(?:护照|passport)[号号码码]?\s*[/:：=]?\s*[A-Z]{1,2}\d{7,8}',
            caseSensitive: false)
        .allMatches(t)) {
      add(m.start, m.end, 'ID_CARD');
    }
  }

  // ---------- 手机（变体归一：+86/3-4-4 分隔 → 同一占位符） ----------

  static final _phoneCanonicalRe = RegExp(r'[\s\-+]');

  static void _phones(String t, void Function(int, int, String, [String?]) add,
      bool lenient) {
    // +86 前缀（含 86- 分隔/连续形态）：86 后 1[3-9]+10 位共 11 位
    for (final m in RegExp(r'\+?86[\s\-]?1[3-9]\d[\s\-]?\d{4}[\s\-]?\d{4}')
        .allMatches(t)) {
      final digits = m.group(0)!.replaceAll(_phoneCanonicalRe, '');
      if (digits.length == 13 && _cnMobile(digits.substring(2))) {
        add(m.start, m.end, 'PHONE', digits.substring(2));
      }
    }
    // 3-4-4 分隔写法
    for (final m in RegExp(r'\d{3}[\-\s]\d{4}[\-\s]\d{4}').allMatches(t)) {
      final digits = m.group(0)!.replaceAll(_phoneCanonicalRe, '');
      if (_cnMobile(digits)) {
        add(m.start, m.end, 'PHONE', digits);
      }
    }
    // 裸 11 位
    for (final m in RegExp(r'1[3-9]\d{9}').allMatches(t)) {
      if (!_digitBounded(t, m)) continue;
      if (_cnMobile(m.group(0)!)) {
        add(m.start, m.end, 'PHONE');
      }
    }
    // 座机：连字符式常开；无连字符连续 0+10~11 位 = minOff（高误杀）
    for (final m in RegExp(r'0\d{2,3}-\d{7,8}').allMatches(t)) {
      add(m.start, m.end, 'PHONE');
    }
    if (!lenient) {
      for (final m in RegExp(r'0\d{10,11}').allMatches(t)) {
        if (_digitBounded(t, m)) add(m.start, m.end, 'PHONE');
      }
    }
  }

  static bool _cnMobile(String s) {
    if (s.length != 11 || s[0] != '1') return false;
    final c = s.codeUnitAt(1);
    return c >= 0x33 && c <= 0x39; // 1[3-9]
  }

  // ---------- 银行卡/长数字（Luhn；≥17 位保守遮） ----------

  static void _bankCards(String t, void Function(int, int, String, [String?]) add) {
    // 4 位分组书写（尾部可续组）——先于连续串（手机 3-4-4 已在上面优先命中）
    for (final m in RegExp(r'\d{4}(?:[ ]\d{4}){2,3}\d?').allMatches(t)) {
      final digits = m.group(0)!.replaceAll(' ', '');
      if (digits.length < 13 || digits.length > 19) continue;
      add(m.start, m.end, _luhn(digits) ? 'BANK_CARD' : 'NUMBER');
    }
    // 连续 13-19 位
    for (final m in RegExp(r'\d{13,19}').allMatches(t)) {
      if (!_digitBounded(t, m)) continue;
      final digits = m.group(0)!;
      if (digits.length >= 17) {
        add(m.start, m.end, _luhn(digits) ? 'BANK_CARD' : 'NUMBER');
      } else if (_luhn(digits)) {
        add(m.start, m.end, 'BANK_CARD');
      }
      // 13-16 非 Luhn（订单号常见）放行——双条件防误杀
    }
  }

  static bool _luhn(String s) {
    var sum = 0;
    var dbl = false;
    for (var i = s.length - 1; i >= 0; i--) {
      var d = s.codeUnitAt(i) - 0x30;
      if (dbl) {
        d *= 2;
        if (d > 9) d -= 9;
      }
      sum += d;
      dbl = !dbl;
    }
    return sum % 10 == 0;
  }

  // ---------- 邮箱 / IPv4 ----------

  static void _emails(String t, void Function(int, int, String, [String?]) add) {
    for (final m in RegExp(r'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}')
        .allMatches(t)) {
      add(m.start, m.end, 'ACCOUNT');
    }
  }

  static void _ips(String t, void Function(int, int, String, [String?]) add) {
    for (final m in RegExp(r'\b\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}\b').allMatches(t)) {
      if (m.group(0)!.split('.').every((p) => int.parse(p) <= 255)) {
        add(m.start, m.end, 'IP');
      }
    }
  }

  // ---------- 车牌（省简称+字母+4-6 位，不含 I/O） ----------

  static void _plates(String t, void Function(int, int, String, [String?]) add) {
    const provinces = '京津沪渝冀豫云辽黑湘皖鲁新苏浙赣鄂桂甘晋蒙陕吉闽贵粤青藏川宁琼';
    final re = RegExp('[$provinces][A-HJ-NP-Z][A-HJ-NP-Z0-9]{4,6}[挂学警港]?');
    for (final m in re.allMatches(t)) {
      // 尾部不能再是字母数字（防长串内截段）
      final next = m.end < t.length ? t[m.end] : '';
      if (RegExp(r'[A-Za-z0-9]').hasMatch(next)) continue;
      final body = m.group(0)!;
      if (body.length >= 7 && body.length <= 9) add(m.start, m.end, 'PLATE');
    }
  }

  // ---------- 门牌（X栋X单元X室 家族） ----------

  static void _doors(String t, void Function(int, int, String, [String?]) add) {
    for (final m in RegExp(r'\d{1,4}[栋幢](?:\d{1,4}单元)?\d{1,4}室').allMatches(t)) {
      add(m.start, m.end, 'ADDRESS');
    }
  }
}
