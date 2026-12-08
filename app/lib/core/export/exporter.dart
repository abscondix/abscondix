/// 导出核心（P2.5 S1.1；H2 单表化改造）：记账/物品/账户全量 JSON + 记账 CSV。
///
/// - JSON=完整备份（含软删行、全部字段、schema 版本），可被 restoreFromJson
///   完整回读（roundtrip 测试钉死）；行格式 camelCase（与既有备份文件兼容）
/// - CSV=便携互换（Abscondix自有格式，列定义在 bill_sources.json 的 'abscondix' source，
///   自家导入器可直接识别回读；转账/调整行以"不计收支"导出，导入时按规则跳过；
///   **软删行不入 CSV**——无 deleted 列，回读会被当新交易"复活"（审查 CR-A3-001）；
///   含软删行的完整保真备份请用 JSON）。
/// - **零网络**：本文件与其依赖链路不含任何 http 代码（宪法：导出不进付费墙、
///   不联网；S3.2 red_line_test 架构测试钉死调用路径）。
library;

import 'dart:convert';
import 'dart:typed_data';

import '../csv.dart';
import '../money.dart';
import '../../data/app_db.dart';
import '../../data/entities.dart';
import 'outlet.dart';

/// 当前导出文件结构版本（结构变更时 +1，restore 按版本兼容）
const int kExportVersion = 1;

class AppExporter {
  AppExporter(this.db);

  final AppDb db;

  /// 全量 JSON：域选择 + 记账流水时间范围（软删行含——恢复保真）。
  Future<OutletPayload> buildJson({
    required Set<ExportDomain> domains,
    DateTime? rangeFrom,
    DateTime? rangeTo,
  }) async {
    final req = OutletRequest(
        domains: domains,
        format: ExportFormat.json,
        rangeFrom: rangeFrom,
        rangeTo: rangeTo);
    final rs = db.rs;
    final data = <String, dynamic>{
      'app': 'abscondix',
      'exportVersion': kExportVersion,
      'schemaVersion': db.schemaVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
    };
    final counts = <ExportDomain, int>{};

    if (domains.contains(ExportDomain.ledger)) {
      final books = await rs.scan('books');
      final categories = await rs.scan('categories');
      final txns = (await rs.scan('transactions'))
          .where((t) => req.txnInRange(t['occurred_at'] as String))
          .toList();
      // 预算预期项（2026-11-07 预算格批）：随 ledger 域进出 JSON——整库
      // 口径对称（CR-A1b-004 同款；云备份经 buildJson 自动搭载）
      final forecasts = await rs.scan('forecast_entries');
      data['books'] = [for (final b in books) snakeToCamelKeys(b)];
      data['categories'] = [for (final c in categories) snakeToCamelKeys(c)];
      data['transactions'] = [for (final t in txns) snakeToCamelKeys(t)];
      data['forecastEntries'] = [for (final f in forecasts) snakeToCamelKeys(f)];
      counts[ExportDomain.ledger] = txns.length + forecasts.length;
    }
    if (domains.contains(ExportDomain.items)) {
      final items = await rs.scan('items');
      final events = await rs.scan('item_events');
      final cats = await rs.scan('item_categories');
      data['items'] = [for (final i in items) snakeToCamelKeys(i)];
      data['itemEvents'] = [for (final e in events) snakeToCamelKeys(e)];
      data['itemCategories'] = [for (final c in cats) snakeToCamelKeys(c)];
      counts[ExportDomain.items] = items.length;
    }
    if (domains.contains(ExportDomain.accounts)) {
      final accounts = await rs.scan('accounts');
      data['accounts'] = [for (final a in accounts) snakeToCamelKeys(a)];
      counts[ExportDomain.accounts] = accounts.length;
    }
    // 审查 CR-A1b-004（整库口径，2026-10-05）：日程/健康/保险库补齐——
    // 云备份与 JSON 恢复对全六域对称；文件导出 UI 仍只列原三域（传参决定）。
    if (domains.contains(ExportDomain.schedule)) {
      final rows = await rs.scan('schedules');
      data['schedules'] = [for (final s in rows) snakeToCamelKeys(s)];
      counts[ExportDomain.schedule] = rows.length;
    }
    if (domains.contains(ExportDomain.health)) {
      final visits = await rs.scan('health_visits');
      final metrics = await rs.scan('health_metrics');
      final meds = await rs.scan('health_medications');
      final exams = await rs.scan('health_exams');
      data['healthVisits'] = [for (final v in visits) snakeToCamelKeys(v)];
      data['healthMetrics'] = [for (final m in metrics) snakeToCamelKeys(m)];
      data['healthMedications'] = [for (final m in meds) snakeToCamelKeys(m)];
      data['healthExams'] = [for (final e in exams) snakeToCamelKeys(e)];
      counts[ExportDomain.health] =
          visits.length + metrics.length + meds.length + exams.length;
    }
    if (domains.contains(ExportDomain.vault)) {
      final rows = await rs.scan('vault_entries');
      data['vaultEntries'] = [for (final v in rows) snakeToCamelKeys(v)];
      counts[ExportDomain.vault] = rows.length;
    }

    final stamp = _fileStamp();
    final bytes = const JsonEncoder.withIndent('  ').convert(data);
    return OutletPayload(
      bytes: utf8Encode(bytes),
      filename: 'abscondix-export-$stamp.json',
      mime: 'application/json',
      counts: counts,
    );
  }

  /// 记账 CSV（Abscondix自有格式；含**未删除**流水——收支行可回读，转账/调整行为
  /// "不计收支"跳过行，保文件完整可对账；软删行见审查 CR-A3-001 不入 CSV）。
  Future<OutletPayload> buildCsv({DateTime? rangeFrom, DateTime? rangeTo}) async {
    final rows = await ledgerCsvLines(rangeFrom: rangeFrom, rangeTo: rangeTo);
    final stamp = _fileStamp();
    return OutletPayload(
      bytes: utf8Encode('\uFEFF${rows.join('\n')}'), // BOM：Excel 中文兼容（与导入解码对称）
      filename: 'abscondix-transactions-$stamp.csv',
      mime: 'text/csv',
      counts: {ExportDomain.ledger: rows.length - 1},
    );
  }

  /// 记账 CSV 行（表头+数据行，旧→新）。供 CSV 与 XLSX 记账 sheet 共用。
  Future<List<String>> ledgerCsvLines({DateTime? rangeFrom, DateTime? rangeTo}) async {
    final req = OutletRequest(
        domains: {ExportDomain.ledger},
        format: ExportFormat.csv,
        rangeFrom: rangeFrom,
        rangeTo: rangeTo);
    final rs = db.rs;
    // 审查 CR-A3-001：软删行不入 CSV（便携互换件无 deleted 列；全量保真走 JSON）
    final txns = (await rs.scan('transactions'))
        .where((t) => t['deleted'] != true)
        .where((t) => req.txnInRange(t['occurred_at'] as String))
        .map(TransactionEntry.fromWire)
        .toList()
      ..sort((a, b) => a.occurredAt.compareTo(b.occurredAt)); // 旧→新（账单时序）

    final catName = {
      for (final c in await rs.scan('categories')) c['uuid'] as String: c['name'] as String,
    };
    final accName = {
      for (final a in await rs.scan('accounts')) a['uuid'] as String: a['name'] as String,
    };

    final buf = <String>['交易时间,收/支,金额,交易分类,交易状态,备注,数据来源'];
    for (final t in txns) {
      final local = DateTime.parse(t.occurredAt).toLocal();
      final time =
          '${local.year.toString().padLeft(4, '0')}-${_p2(local.month)}-${_p2(local.day)} '
          '${_p2(local.hour)}:${_p2(local.minute)}:${_p2(local.second)}';
      final (dir, statusHint) = switch (t.kind) {
        'expense' => ('支出', '已入账'),
        'income' => ('收入', '已入账'),
        // 转账/期初/调整：CSV 无对应列语义，导出为不计收支行（导入按规则跳过）
        _ => ('不计收支', switch (t.kind) {
              'transfer_out' => '转账',
              'adjust_in' => '调整',
              'adjust_out' => '调整',
              _ => '调整',
            }),
      };
      var note = t.note ?? '';
      if (t.kind == 'transfer_out') {
        final to = t.transferToAccountUuid == null
            ? '?'
            : (accName[t.transferToAccountUuid] ?? '?');
        note = '转账至 $to${note.isEmpty ? '' : '；$note'}';
      }
      final cat = catName[t.categoryUuid] ?? '';
      buf.add([
        time,
        dir,
        formatCents(t.amount),
        cat,
        statusHint,
        note,
        'Abscondix',
      ].map(csvField).join(','));
    }
    return buf;
  }

  static String _p2(int v) => v.toString().padLeft(2, '0');

  static String _fileStamp() {
    final n = DateTime.now();
    return '${n.year.toString().padLeft(4, '0')}${_p2(n.month)}${_p2(n.day)}-'
        '${_p2(n.hour)}${_p2(n.minute)}';
  }

  /// 文件名时间戳（xlsx 等复用）
  static String get fileStampPublic => _fileStamp();
}

/// utf8 编码（独立小函数便于测试直接复用）
Uint8List utf8Encode(String s) => Uint8List.fromList(utf8.encode(s));
