/// JSON 备份恢复（P2.5 S1.1；H2 单表化改造）：自家导出的 JSON 完整回读。
///
/// upsert 语义（同步 LWW 同款仲裁）：uuid 已存在 → updated_at 新者胜；
/// 不存在 → 插入。**不删既有行**（恢复是合并不是镜像——导出后新产生的数据保留）。
/// 软删行照常恢复（deleted 字段原样写入——回收站哲学：软删是数据不是垃圾）。
/// 行格式 camelCase（drift toJson 传统，与既有备份文件兼容）。
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../../core/export/outlet.dart' show ExportDomain;
import '../../data/app_db.dart';
import '../../data/entities.dart';
import '../../core/export/exporter.dart' show kExportVersion;

/// 统一容器版本上界（spec-unified-package；升版时同步评审恢复器兼容面）。
const int kPackageVersion = 2;

/// zip 嗅探（PK 魔数）——导入入口据此分派容器/旧 JSON 双格式
/// （旧 JSON 保留给云备份恢复链路；spec ②「不留旧格式兼容」指文件导出件）。
bool looksLikePackageZip(Uint8List bytes) =>
    bytes.length > 4 && bytes[0] == 0x50 && bytes[1] == 0x4B;

class JsonRestoreResult {
  const JsonRestoreResult({
    required this.inserted,
    required this.updated,
    required this.skipped,
  });

  final int inserted;
  final int updated;
  final int skipped;

  @override
  String toString() => '新增 $inserted，更新 $updated，保留旧值 $skipped';
}

/// 备份 JSON 入口校验（app 标识 + 版本上界）——预览（import_page）与恢复
/// （JsonRestore）两处导入口共用同一口径（审查 CR-A3-010：错误消息与规则单点）。
Map<String, dynamic> validateBackupJson(Map<String, dynamic> data) {
  if (data['app'] != 'abscondix') {
    throw const FormatException('不是Abscondix导出的 JSON 文件');
  }
  final ver = data['exportVersion'] as int?;
  if (ver == null || ver > kExportVersion) {
    throw FormatException('导出文件版本不支持：$ver（本机支持 ≤$kExportVersion）');
  }
  return data;
}

class JsonRestore {
  JsonRestore(this.db);

  final AppDb db;

  Future<JsonRestoreResult> restoreFromString(String text,
      {Set<ExportDomain>? domains}) async {
    return restore(jsonDecode(text) as Map<String, dynamic>, domains: domains);
  }

  /// 解码并校验数据包 manifest（预览与恢复共用——错误口径单点）。
  static Map<String, dynamic> decodePackageManifest(Uint8List bytes) {
    final archive = ZipDecoder().decodeBytes(bytes);
    final mf = archive.findFile('manifest.json');
    if (mf == null) {
      throw const FormatException('压缩包内无 manifest.json（不是数据包？）');
    }
    final manifest =
        jsonDecode(utf8.decode(mf.content as List<int>)) as Map<String, dynamic>;
    if (manifest['kind'] != 'abscondix.package') {
      throw const FormatException('不是 Abscondix 数据包（kind 不符）');
    }
    final v = manifest['v'] as int?;
    if (v == null || v > kPackageVersion) {
      throw FormatException('数据包版本不支持：$v（本机支持 ≤$kPackageVersion）');
    }
    return manifest;
  }

  /// 统一容器（zip）恢复：manifest.data{域}{表} snake_case 原生行逐表 upsert。
  ///
  /// [domains] 过滤按**包域名**（ledger/items/schedules/health/vault/
  /// checklists/place_favs/notes/album_photos；null=全恢复；structure
  /// 结构数据始终恢复——完整备份语义）。files/ 附件回写（照片管线落库）
  /// 为 P2c 批，当前静默跳过。
  Future<JsonRestoreResult> restoreFromZipBytes(Uint8List bytes,
      {Set<String>? domains}) async {
    final manifest = decodePackageManifest(bytes);
    final data = (manifest['data'] as Map<String, dynamic>?) ?? {};
    var ins = 0;
    var upd = 0;
    var skip = 0;
    for (final d in data.keys) {
      final isStructure = d == 'structure';
      if (!isStructure && domains != null && !domains.contains(d)) continue;
      final tables = (data[d] as Map<String, dynamic>?) ?? {};
      for (final t in tables.keys) {
        final r = await _upsertTable(
            t, (tables[t] as List).cast<Map<String, dynamic>>());
        ins += r.$1;
        upd += r.$2;
        skip += r.$3;
      }
    }
    return JsonRestoreResult(inserted: ins, updated: upd, skipped: skip);
  }

  /// 逐表 upsert（LWW 仲裁：uuid 已存在→updated_at 新者胜；软删行原样写入）。
  Future<(int, int, int)> _upsertTable(
      String table, List<Map<String, dynamic>> list) async {
    var i = 0;
    var u = 0;
    var s = 0;
    for (final j in list) {
      final wire = camelToSnakeKeys(j);
      final uuid = wire['uuid'] as String?;
      if (uuid == null || (wire['updated_at'] as String?) == null) continue;
      final old = await db.rs.byUuid(table, uuid);
      if (old == null) {
        await db.rs.put(table, wire);
        i++;
      } else if ((wire['updated_at'] as String)
              .compareTo(old['updated_at'] as String) >
          0) {
        await db.rs.put(table, wire);
        u++;
      } else {
        s++;
      }
    }
    return (i, u, s);
  }

  /// [domains]=null 恢复全部；否则只恢复所选域（记账=账本+分类+流水；
  /// 物品=物品+事件+物品分类；账户=账户；日程/健康/保险库见同域各表）。
  Future<JsonRestoreResult> restore(Map<String, dynamic> data,
      {Set<ExportDomain>? domains}) async {
    validateBackupJson(data);
    final wantLedger =
        domains == null || domains.contains(ExportDomain.ledger);
    final wantItems = domains == null || domains.contains(ExportDomain.items);
    final wantAccounts =
        domains == null || domains.contains(ExportDomain.accounts);
    // 审查 CR-A1b-004：整库口径——日程/健康/保险库对称恢复（缺键=空列表，
    // 旧文件/旧版本导出零迁移）。
    final wantSchedule =
        domains == null || domains.contains(ExportDomain.schedule);
    final wantHealth = domains == null || domains.contains(ExportDomain.health);
    final wantVault = domains == null || domains.contains(ExportDomain.vault);

    var ins = 0;
    var upd = 0;
    var skip = 0;

    Future<(int, int, int)> restoreTable(String table, List list) =>
        _upsertTable(table, list.cast<Map<String, dynamic>>());

    // 顺序：先父（账本/分类/账户/物品分类）后子（流水/物品/事件）——
    // 无外键约束（逻辑关联），顺序只为可读性
    if (wantLedger) {
      final b = await restoreTable('books', (data['books'] as List?) ?? []);
      ins += b.$1; upd += b.$2; skip += b.$3;
      final c = await restoreTable('categories', (data['categories'] as List?) ?? []);
      ins += c.$1; upd += c.$2; skip += c.$3;
      final t = await restoreTable('transactions', (data['transactions'] as List?) ?? []);
      ins += t.$1; upd += t.$2; skip += t.$3;
      // 预算预期项（2026-11-07 预算格批）：随 ledger 域恢复（缺键=空列表，
      // 旧导出文件零迁移）
      final f = await restoreTable('forecast_entries', (data['forecastEntries'] as List?) ?? []);
      ins += f.$1; upd += f.$2; skip += f.$3;
    }
    if (wantAccounts) {
      final a = await restoreTable('accounts', (data['accounts'] as List?) ?? []);
      ins += a.$1; upd += a.$2; skip += a.$3;
    }
    if (wantItems) {
      final ic = await restoreTable('item_categories', (data['itemCategories'] as List?) ?? []);
      ins += ic.$1; upd += ic.$2; skip += ic.$3;
      final i = await restoreTable('items', (data['items'] as List?) ?? []);
      ins += i.$1; upd += i.$2; skip += i.$3;
      final e = await restoreTable('item_events', (data['itemEvents'] as List?) ?? []);
      ins += e.$1; upd += e.$2; skip += e.$3;
    }
    if (wantSchedule) {
      final s = await restoreTable('schedules', (data['schedules'] as List?) ?? []);
      ins += s.$1; upd += s.$2; skip += s.$3;
    }
    if (wantHealth) {
      for (final (table, key) in const [
        ('health_visits', 'healthVisits'),
        ('health_metrics', 'healthMetrics'),
        ('health_medications', 'healthMedications'),
        ('health_exams', 'healthExams'),
      ]) {
        final r = await restoreTable(table, (data[key] as List?) ?? []);
        ins += r.$1; upd += r.$2; skip += r.$3;
      }
    }
    if (wantVault) {
      final v = await restoreTable('vault_entries', (data['vaultEntries'] as List?) ?? []);
      ins += v.$1; upd += v.$2; skip += v.$3;
    }

    return JsonRestoreResult(inserted: ins, updated: upd, skipped: skip);
  }
}
