import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../../core/business_data.dart';
import '../../core/time.dart';
import 'csv_parser.dart';

/// 账单导入核心：来源识别 → 列定位 → 行解析过滤 → 默认分类映射。
/// 纯函数核心（可测），数据库去重在 Importer 中做。
/// 依据 plan 切片7 与 spec §5；跳过非普通收支行（退款/待确认/不计收支/转账等）。
///
/// 词表数据与代码分离（2026-09-03 负责人参数化要求）：
/// 来源名/表头特征/状态词/分类映射全部来自 `assets/config/bill_sources.json`
/// （改数据不重编译）；解析算法保留在代码。生产经 [loadAndSetBillCatalog]
/// 加载资产；测试经 [setBillCatalog] 注入内存构造。

/// 账单词表目录（bill_sources.json 的结构化视图）
class BillCatalog {
  final Map<String, String> sourceNames;
  final Map<String, dynamic> skip;
  final Map<String, Map<String, dynamic>> sources;
  final Map<String, Map<String, String>> categoryMaps;

  const BillCatalog({
    required this.sourceNames,
    required this.skip,
    required this.sources,
    required this.categoryMaps,
  });

  factory BillCatalog.fromJson(Map<String, dynamic> j) => BillCatalog(
        sourceNames: (j['sourceNames'] as Map<String, dynamic>)
            .map((k, v) => MapEntry(k, v as String)),
        skip: j['skip'] as Map<String, dynamic>,
        sources: {
          for (final e in (j['sources'] as Map<String, dynamic>).entries)
            e.key: e.value as Map<String, dynamic>,
        },
        categoryMaps: {
          for (final e in (j['categoryMaps'] as Map<String, dynamic>).entries)
            e.key: (e.value as Map<String, dynamic>)
                .map((k, v) => MapEntry(k, v as String)),
        },
      );
}

/// 全局目录（生产由 main 加载资产注入；测试注入内存构造）。
BillCatalog? _activeCatalog;

void setBillCatalog(BillCatalog catalog) => _activeCatalog = catalog;

Future<void> loadAndSetBillCatalog() async {
  final raw = await rootBundle.loadString('$kBusinessDataDir/bill_sources.json');
  _activeCatalog = BillCatalog.fromJson(jsonDecode(raw) as Map<String, dynamic>);
}

BillCatalog _catalog([BillCatalog? catalog]) =>
    catalog ??
    _activeCatalog ??
    (throw StateError('BillCatalog 未初始化：生产走 loadAndSetBillCatalog，测试走 setBillCatalog'));

enum BillSource { alipay, wechat, qianji, feidee, jdcom, abscondix }

String _sourceId(BillSource s) => switch (s) {
      BillSource.alipay => 'alipay',
      BillSource.wechat => 'wechat',
      BillSource.qianji => 'qianji',
      BillSource.feidee => 'feidee',
      BillSource.jdcom => 'jdcom',
      BillSource.abscondix => 'abscondix',
    };

String sourceName(BillSource s, [BillCatalog? catalog]) =>
    _catalog(catalog).sourceNames[_sourceId(s)] ?? _sourceId(s);

class BillColumns {
  final int time, direction, amount, status, note;
  final int? category, topCategory, counterparty, description;

  const BillColumns({
    required this.time,
    required this.direction,
    required this.amount,
    required this.status,
    required this.note,
    this.category,
    this.topCategory,
    this.counterparty,
    this.description,
  });
}

class BillParseResult {
  const BillParseResult({
    required this.source,
    required this.headerIndex,
    required this.columns,
    required this.rows,
  });

  final BillSource source;
  final int headerIndex;
  final BillColumns columns;
  final List<ParsedBillRow> rows;
}

class ParsedBillRow {
  ParsedBillRow({
    required this.source,
    required this.raw,
    required this.time,
    required this.category,
    required this.topCategory,
    required this.counterparty,
    required this.description,
    required this.direction,
    required this.amount,
    required this.status,
    required this.note,
    required this.catalog,
  });

  final BillSource source;
  final List<String> raw;
  final BillCatalog catalog;

  /// 原始本地时间字符串，各家格式不一（见 occurredAtIso）
  final String time;

  /// 详情分类：支付宝交易分类 / 微信交易类型 / 钱迹二级分类 / 随手记子类别 / 京东交易分类
  final String category;

  /// 一级分类：钱迹"分类"列 / 随手记"类别"列；其余来源为空（映射优先用它）
  final String topCategory;

  final String counterparty;
  final String description;

  /// 原文方向：支付宝 支出|收入|不计收支；微信 支出|收入|/；
  /// 钱迹 支出|收入|报销|转账|还款；随手记 支出|收入|转入|转出|余额变更|负债变更；
  /// 京东 支出|收入|不计收支
  final String direction;

  /// 原文金额，如 '35.00' / '¥35.00' / '-12.34(已全额退款)'
  final String amount;
  final String status;
  final String note;

  bool get importable => skipReason == null;

  /// 非空 = 本行不导入的原因（方向不支持/退款/待确认/不计收支/金额时间非法）
  String? get skipReason {
    final skip = catalog.skip;
    final none = (skip['directionNone'] as List).cast<String>();
    final expense = skip['directionExpense'] as String;
    final income = skip['directionIncome'] as String;
    if (none.contains(direction)) return none.first;
    if (direction != expense && direction != income) return '类型「$direction」暂不支持';
    if (source == BillSource.jdcom) {
      // 京东状态白名单（对齐 ezbookkeeping）：仅交易成功/退款成功为有效行；
      // "退款成功"多为退款到账的收入行，属合法数据
      final whitelist = (skip['jdWhitelist'] as List).cast<String>();
      if (!whitelist.contains(status)) return '状态「$status」';
    } else {
      final refund = (skip['statusRefund'] as List).cast<String>();
      final pending = (skip['statusPending'] as List).cast<String>();
      final closed = (skip['statusClosed'] as List).cast<String>();
      if (refund.any(status.contains)) return refund.first;
      if (pending.any(status.contains)) return pending.first;
      if (closed.any(status.contains)) return closed.first;
    }
    // 金额括号后缀（京东 "-99.00(已全额退款)"）：退款金额语义复杂，跳过手记
    if (amount.contains('(')) return '退款';
    // 钱迹账单标记：不计收支(nc)/不计收支&预算(nc&nb)；不计预算(nb)照常导入
    final noCount = (skip['qianjiNoCount'] as List).cast<String>();
    if (noCount.any((w) => status == w || status.contains(w))) return noCount.first;
    if (amountCents == null) return '金额无法解析';
    if (occurredAtIso == null) return '时间无法解析';
    return null;
  }

  /// '¥35.00' / '35.00' / '-12.34(已全额退款)' / '+8.88' → 分。
  /// 括号后缀（京东退款标注）截断；符号忽略——方向由 direction 列决定。
  int? get amountCents {
    var s = amount.trim().replaceAll('¥', '').replaceAll('￥', '');
    final paren = s.indexOf('(');
    if (paren > 0) s = s.substring(0, paren);
    s = s.trim().replaceFirst(RegExp('^[+-]'), '');
    final m = RegExp(r'^(\d+)(?:\.(\d{1,2}))?$').firstMatch(s);
    if (m == null) return null;
    final frac = (m.group(2) ?? '').padRight(2, '0');
    return int.tryParse('${m.group(1)}$frac');
  }

  /// 本地时间原文 → UTC ISO8601（27字符定长，core/time 规约）。
  /// 宽松格式：'2024-09-01 12:34:56'（支付宝/微信/随手记/京东）；
  /// '2018/4/8 22:15'、'2018-4-8'（钱迹，可不补零、可无时分秒）
  String? get occurredAtIso {
    final t = RegExp(
      r'^(\d{4})[-/](\d{1,2})[-/](\d{1,2})(?:[ T](\d{1,2}):(\d{1,2})(?::(\d{1,2}))?)?$',
    ).firstMatch(time.trim());
    if (t == null) return null;
    final y = int.parse(t.group(1)!);
    final mo = int.parse(t.group(2)!);
    final d = int.parse(t.group(3)!);
    final h = t.group(4) == null ? 0 : int.parse(t.group(4)!);
    final mi = t.group(5) == null ? 0 : int.parse(t.group(5)!);
    final s = t.group(6) == null ? 0 : int.parse(t.group(6)!);
    final local = DateTime(y, mo, d, h, mi, s);
    // 审查 CR-A3-015：历法/时刻校验——DateTime 对 2026-02-30、25:99 静默
    // 进位；回格式化不一致=非法（按无法解析处理，行标不可导入，不静默改日入账）
    if (local.year != y ||
        local.month != mo ||
        local.day != d ||
        local.hour != h ||
        local.minute != mi ||
        local.second != s) {
      return null;
    }
    return toUtcIso(local);
  }

  /// 入库备注：备注列（用户自填）优先，空则商品说明/交易说明，再空则交易对方。
  /// spec §5：备注参与去重。京东语义对齐 ezbookkeeping（备注 > 交易说明）；
  /// 支付宝/微信备注通常为空，自然回落到商品说明/商品。
  String get noteForImport {
    final n = note.trim();
    if (n.isNotEmpty) return n;
    final d = description.trim();
    if (d.isNotEmpty) return d;
    return counterparty.trim();
  }
}

/// 识别来源与表头：返回 null = 无来源可识别（表头特征不符，spec §8 要求明确报错）
BillParseResult? parseBillCsv(String text, {BillCatalog? catalog}) {
  final cat = _catalog(catalog);
  final rows = parseCsv(text);

  // 随手记：首行魔数（官方导出文件第一行），先于表头特征判断
  if (rows.isNotEmpty && rows.first.isNotEmpty && rows.first.first.contains('随手记导出文件')) {
    for (var i = 0; i < rows.length; i++) {
      final cols = _locateFeidee(cat, rows[i].map((h) => h.trim()).toList());
      if (cols != null) {
        return BillParseResult(
          source: BillSource.feidee,
          headerIndex: i,
          columns: cols,
          rows: _parseRows(cat, BillSource.feidee, rows.sublist(i + 1), cols),
        );
      }
    }
  }

  for (var i = 0; i < rows.length; i++) {
    final header = rows[i].map((h) => h.trim()).toList();
    // abscondix 放最后：其 required 最小集可能被别家文件包含，靠"数据来源"列甄别
    for (final source in [
      BillSource.qianji,
      BillSource.alipay,
      BillSource.wechat,
      BillSource.jdcom,
      BillSource.abscondix
    ]) {
      final cols = _locate(cat, source, header);
      if (cols != null) {
        return BillParseResult(
          source: source,
          headerIndex: i,
          columns: cols,
          rows: _parseRows(cat, source, rows.sublist(i + 1), cols),
        );
      }
    }
  }
  return null;
}

BillColumns? _locate(BillCatalog cat, BillSource source, List<String> header) {
  int idx(String name) => header.indexWhere((h) => h == name);
  final spec = cat.sources[_sourceId(source)]!;
  final required = (spec['required'] as List).cast<String>();
  if (required.any((n) => idx(n) < 0)) return null;

  String? col(String key) {
    final v = spec[key];
    if (v == null) return null;
    if (v is List) {
      // 候选列名（微信金额）：依次尝试
      for (final name in v.cast<String>()) {
        final i = idx(name);
        if (i >= 0) return name;
      }
      return null;
    }
    return v as String;
  }

  int? optIdx(String key) {
    final name = col(key);
    return name == null ? null : idx(name);
  }

  if (source == BillSource.wechat) {
    final amountIdx = header.indexOf((spec['amountCandidates'] as List).cast<String>().firstWhere(
        (n) => idx(n) >= 0,
        orElse: () => ''));
    if (amountIdx < 0) return null;
    return BillColumns(
      time: idx('交易时间'),
      direction: idx('收/支'),
      amount: amountIdx,
      status: idx('当前状态'),
      note: idx('备注'),
      category: idx('交易类型'), // 参与默认映射（红包），不作消费分类语义
      topCategory: null,
      counterparty: optIdx('counterparty') == null ? null : idx('交易对方'),
      description: idx('商品') < 0 ? null : idx('商品'),
    );
  }

  return BillColumns(
    time: idx(col('time')!),
    direction: idx(col('direction')!),
    amount: idx(col('amount')!),
    status: optIdx('status') == null ? -1 : idx(col('status')!),
    note: optIdx('note') == null ? -1 : idx(col('note')!),
    category: optIdx('category') == null ? null : idx(col('category')!),
    topCategory: optIdx('topCategory') == null ? null : idx(col('topCategory')!),
    counterparty: optIdx('counterparty') == null ? null : idx(col('counterparty')!),
    description: optIdx('description') == null ? null : idx(col('description')!),
  );
}

BillColumns? _locateFeidee(BillCatalog cat, List<String> header) {
  int idx(String name) => header.indexWhere((h) => h == name);
  // ezbookkeeping 校验的必备列（关联Id 必备是为了转账配对，我们跳过转账但仍要求列存在以防误识别）
  const need = ['交易类型', '日期', '子类别', '账户', '金额', '关联Id'];
  if (need.any((n) => idx(n) < 0)) return null;
  return BillColumns(
    time: idx('日期'),
    direction: idx('交易类型'),
    amount: idx('金额'),
    status: -1,
    note: idx('备注') < 0 ? -1 : idx('备注'),
    category: idx('子类别'),
    topCategory: idx('类别') < 0 ? null : idx('类别'),
    counterparty: idx('商家') < 0 ? null : idx('商家'),
    description: null,
  );
}

List<ParsedBillRow> _parseRows(
    BillCatalog cat, BillSource source, List<List<String>> rows, BillColumns c) {
  String cell(List<String> row, int idx) =>
      (idx >= 0 && idx < row.length) ? row[idx].trim() : '';

  return rows.map((r) {
    return ParsedBillRow(
      source: source,
      raw: r,
      catalog: cat,
      time: cell(r, c.time),
      category: c.category == null ? '' : cell(r, c.category!),
      topCategory: c.topCategory == null ? '' : cell(r, c.topCategory!),
      counterparty: c.counterparty == null ? '' : cell(r, c.counterparty!),
      description: c.description == null ? '' : cell(r, c.description!),
      direction: cell(r, c.direction),
      amount: cell(r, c.amount),
      status: cell(r, c.status),
      note: cell(r, c.note),
    );
  }).where((row) {
    // 结构不全的行（分隔线、空行残片、汇总行）直接丢弃，不算 skip
    return row.time.isNotEmpty && row.direction.isNotEmpty;
  }).toList();
}

/// 默认分类映射：来源分类原文 → 种子分类 uuid（seed.dart 硬编码常量）。
/// 映射词表来自 bill_sources.json（categoryMaps），算法保留在代码。
/// 未命中返回 null（预览时由用户逐条/批量指定）。
/// 铁律：映射结果必须与行方向同 kind——收入行绝不能映射支出分类，
/// 反之亦然（否则预览下拉框按 kind 过滤后取不到值，断言崩溃）。
/// 行方向是否收入（词表口径唯一来源；审查 CR-A3-010：'收入' 字面量收敛于此——
/// 账单文本匹配是业务识别逻辑，不随界面语言变，l10n 豁免）。
bool isIncomeRow(ParsedBillRow row) =>
    row.direction == (_catalog(row.catalog).skip['directionIncome'] as String);

String? defaultCategoryFor(BillSource source, ParsedBillRow row) {
  final cat = _catalog(row.catalog);
  final isIncome = isIncomeRow(row);

  if (source == BillSource.wechat) {
    // 微信交易类型：仅"收到红包"（收入）→红包礼金；发红包（支出）不猜
    // （2026-11-07 种子重做批：i-02 其他收入→新种子 i-gift 红包礼金）
    if (isIncome && row.category.contains('红包')) return 'sc2-i-rebate-gift';
    return null;
  }

  if (source == BillSource.alipay || source == BillSource.jdcom) {
    if (isIncome) return null; // 平台分类表全是支出类目
    return cat.categoryMaps['platform']![row.category];
  }

  if (source == BillSource.qianji) {
    // 官方模板语义：二级分类覆盖分类列，故先试二级值再试一级值；
    // 表内混含支出/收入类目，方向不符由 preview 层 kind 校验兜底降级
    final map = cat.categoryMaps['qianji']!;
    return map[row.category] ?? map[row.topCategory];
  }

  if (source == BillSource.abscondix) {
    // Abscondix导出回读：分类列是自家分类名——映射不在此做（需查库），
    // 由 BillImporter.preview 按名称+方向解析为 uuid
    return null;
  }

  // 随手记：一级"类别"列做映射 key；子类别是用户自定义不吃映射
  return cat.categoryMaps['feidee']![row.topCategory];
}
