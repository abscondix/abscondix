/// 时间工具：全项目唯一的时间字符串出口。
/// 规约：存 UTC ISO8601，固定 27 字符 `YYYY-MM-DDTHH:MM:SS.ffffffZ`。
/// 必须定长：同步按 updated_at 字符串字典序比较，位数不定会破坏顺序。
library;

String toUtcIso(DateTime t) {
  final u = t.toUtc();
  String p2(int v) => v.toString().padLeft(2, '0');
  String p4(int v) => v.toString().padLeft(4, '0');
  // 秒内总微秒（毫秒+微秒合成），6 位补零
  final micros = u.millisecond * 1000 + u.microsecond;
  return '${p4(u.year)}-${p2(u.month)}-${p2(u.day)}'
      'T${p2(u.hour)}:${p2(u.minute)}:${p2(u.second)}.${micros.toString().padLeft(6, '0')}Z';
}

String nowUtcIso() => toUtcIso(DateTime.now());

/// golden 固定时钟（测试注入——AGENTS 测试纪律：动态日期/时间不进基线）。
/// 生产恒 null。golden_smoke_test 设 [debugNowOverride] 后所有「今天」类
/// 展示（日期标题/表单日期预填）取固定值——跨天不再误红（2026-10-19 实锚：
/// 今天域 golden 跨日 diff 0.08% bbox=日期行；表单日期格同病）。
DateTime? debugNowOverride;

/// 展示层「当前时间」（golden 可注入）：取日期/默认值处一律走本函数。
DateTime appNow() => debugNowOverride ?? DateTime.now();

DateTime fromUtcIso(String s) => DateTime.parse(s);

/// 本地今天的日期键（'yyyy-MM-dd'）——B8-012 收敛出口（原多份 p2 拼接）。
String todayYmd() => localYmd(appNow());

/// 业务月份键（本地时区视角）：'2026-08'。列表按月分组、月度统计都用它。
/// occurred_at 存 UTC，展示/统计按本地年月归组。
String localMonthKey(String utcIso) {
  final local = DateTime.parse(utcIso).toLocal();
  return '${local.year.toString().padLeft(4, '0')}-${local.month.toString().padLeft(2, '0')}';
}

/// 以 endMonthKey 为终点往前 n 个月（含终点）的键列表，旧→新。跨年正确。
List<String> recentMonthKeys(String endMonthKey, int n) {
  final parts = endMonthKey.split('-');
  var y = int.parse(parts[0]);
  var m = int.parse(parts[1]);
  final list = <String>[];
  for (var i = n - 1; i >= 0; i--) {
    var ty = y;
    var tm = m - i;
    while (tm <= 0) {
      tm += 12;
      ty -= 1;
    }
    list.add('${ty.toString().padLeft(4, '0')}-${tm.toString().padLeft(2, '0')}');
  }
  return list;
}

/// 本地时区日期键：'2026-08-31'（物品域日期字段粒度）。
String localYmd(DateTime t) =>
    '${t.year.toString().padLeft(4, '0')}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';

/// UTC ISO 串 → 本地月键 'YYYY-MM'（审查 CR-B8-001：账本聚合口径=本地月转
/// UTC 边界；AI/洞察此前裸 `substring(0,7)` 取 UTC 月——UTC+8 下本地月初
/// 凌晨发生的流水被算进上月，同一「本月」两处数字不一致）。
String localYm(String utcIso) {
  try {
    final t = DateTime.parse(utcIso).toLocal();
    return '${t.year.toString().padLeft(4, '0')}-${t.month.toString().padLeft(2, '0')}';
  } catch (_) {
    // 畸形行兜底：保留旧行为（前缀串），不炸聚合
    return utcIso.length >= 7 ? utcIso.substring(0, 7) : '';
  }
}

/// 日期键 + N 天（跨月/跨年正确；返回日期键）。
/// 审查 CR-B4-016：按**历法字段**加减（DateTime(y,m,d+days)）而非
/// Duration(days:*24h)——DST 切换日（25 小时）会回退到前一日。
String ymdPlusDays(String ymd, int days) {
  final d = DateTime.parse(ymd);
  return localYmd(DateTime(d.year, d.month, d.day + days));
}

/// 历法校验（yyyy-MM-dd；拒 2026-02-30 这类解析后溢出滚动的值）。
/// 审查 CR-B4-006：形状正则之外补取值校验（原 schedule/health 各自私有）。
bool isValidYmd(String s) {
  if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(s)) return false;
  final d = DateTime.tryParse(s);
  return d != null && localYmd(d) == s;
}

/// 日收口到某年某月实际天数（day 超过当月天数取月末；2026-11-07 收敛：
/// 原 ScheduleDao._clampDay 私有——预算域锚点展开同源复用，CR-B4-006
/// 「抽出 core/time 公共件」同款纪律）。
int clampDayToMonth(int day, int month, {required int year}) {
  final last = (month == 12)
      ? DateTime(year + 1, 1, 0).day
      : DateTime(year, month + 1, 0).day;
  return day > last ? last : day;
}

/// 时刻范围校验（HH:mm；0≤h≤23、0≤m≤59）。审查 CR-B4-006。
bool isValidHhmm(String s) {
  if (!RegExp(r'^\d{2}:\d{2}$').hasMatch(s)) return false;
  final h = int.parse(s.substring(0, 2));
  final m = int.parse(s.substring(3, 5));
  return h <= 23 && m <= 59;
}

/// 本机时间展示标签（审查 B2-012/014：收敛 manage 域四处 `padLeft` 拼接）。
/// 默认 `yyyy-MM-dd HH:mm:ss`；[year]=false → `MM-dd HH:mm:ss`（同步状态行）；
/// [seconds]=false → `yyyy-MM-dd HH:mm`（导出审计行）。
String localDateTimeLabel(DateTime t, {bool year = true, bool seconds = true}) {
  String p2(int v) => v.toString().padLeft(2, '0');
  final date = year
      ? '${t.year.toString().padLeft(4, '0')}-${p2(t.month)}-${p2(t.day)}'
      : '${p2(t.month)}-${p2(t.day)}';
  final time =
      '${p2(t.hour)}:${p2(t.minute)}${seconds ? ':${p2(t.second)}' : ''}';
  return '$date $time';
}

/// UTC ISO → 本机展示标签（[localDateTimeLabel]）；解析失败回退原文不炸展示。
String localDateTimeLabelOf(String utcIso,
    {bool year = true, bool seconds = true}) {
  try {
    return localDateTimeLabel(fromUtcIso(utcIso).toLocal(),
        year: year, seconds: seconds);
  } catch (_) {
    return utcIso;
  }
}


/// 统一时间显示（2026-10-30 负责人立规）：
/// 内部存储恒 UTC ISO8601；**所有显示**一律转设备本地时区——App/Web
/// 每个涉及时间的地方必须走本函数，禁止手写 DateTime.parse().toString()
/// 或 utcToLocal 各自为政。
///
/// [utcIso] UTC ISO8601 字符串（27 字符定长或标准 ISO）
/// [withDate] true=含日期（默认）；false=仅时间 HH:mm
/// [withSecond] true=含秒（默认 false）
/// [withTz] true=标注时区偏移（如 UTC+8）
String fmtLocalTime(String? utcIso,
    {bool withDate = true, bool withSecond = false, bool withTz = false}) {
  if (utcIso == null || utcIso.isEmpty) return '—';
  final t = DateTime.tryParse(utcIso)?.toLocal();
  if (t == null) return '—';
  String two(int v) => v.toString().padLeft(2, '0');
  final date = '${t.year}-${two(t.month)}-${two(t.day)}';
  final time = '${two(t.hour)}:${two(t.minute)}${withSecond ? ':${two(t.second)}' : ''}';
  var result = withDate ? '$date $time' : time;
  if (withTz) {
    final off = t.timeZoneOffset;
    final sign = off.isNegative ? '-' : '+';
    final mins = off.inMinutes.abs();
    result += ' UTC$sign${mins ~/ 60}${mins % 60 != 0 ? ':${two(mins % 60)}' : ''}';
  }
  return result;
}
