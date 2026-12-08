/// 受控数据出口抽象（受控出口抽象）。
///
/// 一切"数据离开本地库"的管道共用此接口——本地文件导出（本切片）、
/// 未来新增出口实现同一契约（新增出口=新增 Outlet 实现），
/// 不新造管道。宪法级原则：**隐私本体（导出/加密/删除）永不进付费墙**——
/// 此接口及其文件导出实现不得掺入任何 entitlement 检查（S3.2 red_line_test 钉死）。
///
/// 管道四段：源选择（domains）→ 范围（range）→ 变换（format/transformParams）→
/// 审计日志（audit 由 Outlet 实现负责写入 export_logs 表）。
library;


import 'package:drift/drift.dart';

import '../time.dart';
import '../uuid.dart';
import '../../data/app_db.dart';
import 'exporter.dart';
import 'package_packer.dart';
import 'xlsx_exporter.dart';

enum ExportDomain {
  ledger,
  items,
  accounts,
  health,
  schedule,
  vault,
  // 统一容器新域（2026-11-05 P2b：数据包格式全域导出——spec-unified-package §2）
  checklists,
  placeFavs,
  notes,
  albumPhotos,
}

/// 包域名（统一容器 manifest.domains）→ 审计域枚举（1:1；ledger 含账户）。
const kPackageDomainToExport = {
  'ledger': ExportDomain.ledger,
  'items': ExportDomain.items,
  'schedules': ExportDomain.schedule,
  'health': ExportDomain.health,
  'vault': ExportDomain.vault,
  'checklists': ExportDomain.checklists,
  'place_favs': ExportDomain.placeFavs,
  'notes': ExportDomain.notes,
  'album_photos': ExportDomain.albumPhotos,
};

enum ExportFormat { json, csv, xlsx }

/// 出口请求：源选择 + 范围 + 变换参数（P4 脱敏档位等经 transformParams 预留）。
class OutletRequest {
  const OutletRequest({
    required this.domains,
    required this.format,
    this.rangeFrom,
    this.rangeTo,
    this.transformParams = const {},
    this.destination = 'browser_download',
    this.packageDomains,
    this.includeAttachments = true,
  });

  final Set<ExportDomain> domains;

  /// 导出格式；CSV 仅支持记账域（构造方负责约束）
  final ExportFormat format;

  /// 时间范围（UTC，仅作用于记账域流水 occurredAt；null=不限）
  final DateTime? rangeFrom;
  final DateTime? rangeTo;

  /// 变换参数（P4 预留：脱敏档位 L1/L2/L3、模型选择等；文件导出不用）
  final Map<String, dynamic> transformParams;

  /// 统一容器（zip 数据包）域选择——非 null 时 json 格式走 PackagePacker
  /// （spec-unified-package；null=旧 JSON 链路，云备份恢复用）。
  final Set<String>? packageDomains;

  /// 完整包档（含 files/ 附件；false=数据 only——spec ③ 默认完整包）。
  final bool includeAttachments;

  /// 去向标识（写入审计日志）
  final String destination;

  bool txnInRange(String occurredAtIso) {
    final t = DateTime.tryParse(occurredAtIso);
    if (t == null) return true; // 无法解析不误删
    final utc = t.toUtc();
    if (rangeFrom != null && utc.isBefore(rangeFrom!.toUtc())) return false;
    if (rangeTo != null && utc.isAfter(rangeTo!.toUtc())) return false;
    return true;
  }
}

/// 出口产物：字节 + 文件名 + 条数统计（审计与完成页共用）。
class OutletPayload {
  const OutletPayload({
    required this.bytes,
    required this.filename,
    required this.mime,
    required this.counts,
  });

  final Uint8List bytes;
  final String filename;
  final String mime;
  final Map<ExportDomain, int> counts;

  int get itemCount => counts.values.fold(0, (a, b) => a + b);
}

/// 数据出口接口（单一契约，多实现）。
abstract interface class DataOutlet {
  /// 出口标识（审计日志 outletId）
  String get id;

  /// 执行导出：组装数据 → 变换 → 写审计日志。纯本地，零网络。
  Future<OutletPayload> deliver(OutletRequest req);
}

// ignore_for_file: prefer_initializing_formals
/// 附件装载器（core 层无 IO/无 features 依赖——照片管线在 features 层，
/// 由 UI 注入实现；spec-unified-package §3 分层契约）。
typedef PackAttachmentsLoader = Future<List<PackFileInput>> Function();

/// 本地文件导出（S1.1 核心；字节交付 UI 层的 FileSaver 落盘/下载）。
class FileExportOutlet implements DataOutlet {
  FileExportOutlet(this.db,
      {ExportAuditLogDao? auditDao, PackAttachmentsLoader? attachmentsLoader})
      : _auditDao = auditDao,
        _attachmentsLoader = attachmentsLoader;

  final AppDb db;
  final ExportAuditLogDao? _auditDao;
  final PackAttachmentsLoader? _attachmentsLoader;

  @override
  String get id => 'file_export';

  @override
  Future<OutletPayload> deliver(OutletRequest req) async {
    final exporter = AppExporter(db);
    final payload = switch (req.format) {
      ExportFormat.json => req.packageDomains != null
          ? await _buildPackageZip(req)
          : await exporter.buildJson(
              domains: req.domains,
              rangeFrom: req.rangeFrom,
              rangeTo: req.rangeTo),
      ExportFormat.csv => await exporter.buildCsv(
          rangeFrom: req.rangeFrom, rangeTo: req.rangeTo),
      ExportFormat.xlsx => await AppXlsxExporter(exporter).buildXlsx(
          rangeFrom: req.rangeFrom,
          rangeTo: req.rangeTo,
          domains: req.domains), // CR-B9-002：域选择生效（审计同源）
    };
    final audit = _auditDao ?? ExportAuditLogDao(db);
    await audit.log(
      outletId: id,
      // zip 数据包：审计域=实际装包域（枚举 1:1）；其余路径维持请求域
      domains: (req.format == ExportFormat.json && req.packageDomains != null)
          ? payload.counts.keys.toSet()
          : req.domains,
      rangeFrom: req.rangeFrom,
      rangeTo: req.rangeTo,
      format: req.format.name,
      itemCount: payload.itemCount,
      destination: req.destination,
      detail: req.transformParams.isEmpty ? null : '${req.transformParams}',
    );
    return payload;
  }

  /// 统一容器（zip 数据包，P2b）：manifest v2 + files/（完整包档）+ report。
  Future<OutletPayload> _buildPackageZip(OutletRequest req) async {
    final packer = PackagePacker(db);
    final files = (req.includeAttachments && _attachmentsLoader != null)
        ? await _attachmentsLoader()
        : const <PackFileInput>[];
    final mode =
        req.includeAttachments ? PackMode.full : PackMode.dataOnly;
    final manifest = await packer.composeManifest(
      domains: req.packageDomains!,
      mode: mode,
      files: files,
    );
    final bytes = packer.packZip(manifest, files);

    // 审计计数：包域行数（1:1 枚举映射；ledger 含账户）
    final counts = <ExportDomain, int>{};
    final data = (manifest['data'] as Map<String, dynamic>?) ?? {};
    for (final d in data.keys) {
      final e = kPackageDomainToExport[d];
      if (e == null) continue;
      final tables = (data[d] as Map<String, dynamic>?) ?? {};
      var n = 0;
      for (final t in tables.keys) {
        n += (tables[t] as List).length;
      }
      counts[e] = (counts[e] ?? 0) + n;
    }
    final stamp = DateTime.now().toUtc()
        .toIso8601String()
        .replaceAll(RegExp(r'[-:T]'), '')
        .substring(0, 14);
    return OutletPayload(
      bytes: bytes,
      filename: 'abscondix-package-$stamp.zip',
      mime: 'application/zip',
      counts: counts,
    );
  }
}

/// 审计日志 DAO：写入 / 查看（新→旧）/ 清除（物理删——审计可清除是用户权利）。
class ExportAuditLogDao extends DatabaseAccessor<AppDb> {
  ExportAuditLogDao(super.attachedDatabase);

  Future<void> log({
    required String outletId,
    required Set<ExportDomain> domains,
    DateTime? rangeFrom,
    DateTime? rangeTo,
    required String format,
    required int itemCount,
    required String destination,
    String? detail,
  }) async {
    await into(db.exportLogs).insert(ExportLogsCompanion.insert(
      uuid: newUuid(),
      outletId: outletId,
      domains: domains.map((d) => d.name).join(','),
      rangeFrom: Value(rangeFrom?.toUtc().toIso8601String()),
      rangeTo: Value(rangeTo?.toUtc().toIso8601String()),
      format: format,
      itemCount: Value(itemCount),
      destination: destination,
      detail: Value(detail),
      createdAt: nowUtcIso(),
    ));
  }

  Stream<List<ExportLogEntry>> watchLogs() {
    final q = db.select(db.exportLogs)
      ..orderBy([(l) => OrderingTerm(expression: l.createdAt, mode: OrderingMode.desc)]);
    return q.watch();
  }

  /// 删除单条审计记录（物理删——审计非业务数据）
  Future<void> deleteById(String uuid) async {
    await (db.delete(db.exportLogs)..where((l) => l.uuid.equals(uuid))).go();
  }

  Future<void> clearAll() async {
    await db.delete(db.exportLogs).go();
  }
}
