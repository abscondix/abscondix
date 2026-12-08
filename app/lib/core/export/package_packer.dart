/// 统一数据包组装器（P2 批，`docs/spec/spec-unified-package.md`）。
///
/// 一切皆 zip：`manifest.json`（文本总账，snake_case 原生行含软删行）+
/// `files/`（二进制原样字节，sha256 内容寻址）+ `report.html`（装包时可读
/// 报告）。应急包（P3 切换）与数据导出共用本件——消灭 KitExport/
/// AppExporter 两份平行实现（复用优先律执法）。
///
/// 分层契约：本件**无 IO 依赖**（不读照片文件/不落盘）——行数据从 `db.rs`
/// 读（rs 读取即解密），二进制件由调用方提取后经 [PackFileInput] 透传
/// （KitExport 先例；限额/截流也在调用方）。
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../brand.dart';
import 'package:drift/drift.dart' show Variable;

import '../../data/app_db.dart';

/// 域级附件采集器（应急包场景注入——PhotoService 组装+限额在 features 层；
/// 返回 files+truncated，truncated=超限截流标记供 UI 明示）。
typedef DomainAttachmentsCollector
    = Future<({List<PackFileInput> files, bool truncated})> Function(
        Set<String> domains);

/// 装包档位（spec ③）：完整包（默认）=数据+附件；数据 only=仅 manifest。
enum PackMode {
  full('full'),
  dataOnly('data_only');

  const PackMode(this.wire);
  final String wire;
}

/// 进包二进制件（照片/视频/录音/文档统一形态——photo_meta kind 同款）。
class PackFileInput {
  const PackFileInput({
    required this.sha256,
    required this.ext,
    required this.bytes,
    required this.table,
    required this.uuid,
    required this.kind,
    required this.name,
    this.note,
    this.srcFile,
  });

  /// 内容哈希（与照片管线 sha256 内容寻址同构——天然去重）
  final String sha256;
  final String ext;
  final Uint8List bytes;
  final String table;
  final String uuid;

  /// photo_meta 同款：'photo' | 'file'（file=视频/录音/文档等）
  final String kind;
  final String name;
  final String? note;

  /// 源端 photo_meta.file（恢复侧据此定位行内条目重指向新文件——
  /// 密文内容寻址名跨设备不同，明文 sha256 才是稳定锚）
  final String? srcFile;

  /// manifest.files 索引项（不含字节）。
  Map<String, dynamic> toIndex() => {
        'sha256': sha256,
        'ext': ext,
        'size': bytes.length,
        'table': table,
        'uuid': uuid,
        'kind': kind,
        'name': name,
        if (note != null && note!.trim().isNotEmpty) 'note': note!.trim(),
        if (srcFile != null) 'src': srcFile,
      };

  /// files/ 内文件名。
  String get fileName => '$sha256.$ext';
}

/// 域→表映射（**唯一来源**，spec §2；与 `RowStoreTables` 对齐——新增业务
/// 域=改此处一处，应急包选择器/导出 UI/恢复器全部跟随）。
class PackageDomains {
  PackageDomains._();

  /// 内容域（选择器可选）。
  static const Map<String, List<String>> tables = {
    'ledger': ['books', 'categories', 'transactions', 'accounts'],
    'items': ['items', 'item_events', 'item_categories'],
    'schedules': ['schedules'],
    'health': [
      'health_visits',
      'health_metrics',
      'health_medications',
      'health_exams',
    ],
    'vault': ['vault_entries'],
    'checklists': ['checklists'],
    'place_favs': ['place_favs'],
    'notes': ['notes'],
    'album_photos': ['album_photos'],
  };

  /// 结构数据（完整备份语义：随任意内容域进包，不可选）。
  /// kit_files=应急包随包文件全局池（2026-11-05 P4：文件本体在照片管线，
  /// 行随结构域进 manifest——导入/接管可完整回流）。
  static const List<String> structureTables = [
    'user_prefs',
    'vault_members',
    'kit_files',
  ];

  /// 永不进包（spec §2 排除清单；forget=TTL 即焚与传承相斥、ai=功能暂停
  /// 2026-11-05、privacy/share=工具数据与组配置非用户内容）。
  static const Set<String> excludedTables = {
    'forget_notes',
    'ai_messages',
    'ai_sessions',
    'ai_redaction_map',
    'privacy_profile',
    'share_scope',
  };

  /// 编辑器常规勾选域（vault 单独走条目勾选；应包选择器/导出 UI 共用——
  /// CR-B6-009 单点纪律承接自 KitExport.selectableDomains）。
  static const List<String> selectableDomains = [
    'ledger',
    'items',
    'schedules',
    'health',
    'checklists',
    'place_favs',
    'notes',
    'album_photos',
  ];
}

/// manifest v2 中文表名（report.html 用；与应急包领取页 tableLabels 同款口径）。
const kTableLabels = {
  'books': '账本', 'categories': '分类', 'transactions': '交易流水',
  'accounts': '账户', 'items': '物品', 'item_events': '物品事件',
  'item_categories': '物品分类', 'schedules': '日程',
  'health_visits': '就诊记录', 'health_metrics': '健康指标',
  'health_medications': '用药记录', 'health_exams': '检查报告',
  'vault_entries': '保险库条目', 'checklists': '事务清单',
  'place_favs': '地点收藏', 'notes': '资料速记', 'album_photos': '相册',
  'user_prefs': '用户偏好', 'vault_members': '保险箱收纳',
  'kit_files': '随包文件',
};

const _kDomainLabels = {
  'ledger': '记账', 'items': '物品', 'schedules': '日程', 'health': '健康',
  'vault': '保险库', 'checklists': '事务清单', 'place_favs': '地点收藏',
  'notes': '资料速记', 'album_photos': '相册', 'structure': '结构与偏好',
};

/// 报告行隐藏字段（系统列与密文元数据——领取页 skipFields 同款）。
const _kReportSkipFields = {
  'uuid', 'owner_id', 'created_at', 'updated_at', 'deleted', 'photo_meta',
  'group_id',
};

class PackagePacker {
  PackagePacker(this.db);

  final AppDb db;

  /// 组 manifest（snake_case 原生行，**含软删行**——恢复保真，回收站哲学）。
  ///
  /// [domains] 勾选内容域；[vaultUuids] null=保险库随域全量（导出语义），
  /// 非 null=按条目过滤（应急包语义：显式勾选才进包，空表=不进）；
  /// [files] 二进制件（完整包档；数据 only 档忽略之）。
  Future<Map<String, dynamic>> composeManifest({
    required Set<String> domains,
    List<String>? vaultUuids,
    String? note,
    PackMode mode = PackMode.full,
    List<PackFileInput> files = const [],
  }) async {
    final out = <String, dynamic>{
      'kind': 'abscondix.package',
      'v': 2,
      'exported_at': DateTime.now().toUtc().toIso8601String(),
      'mode': mode.wire,
      'domains': [...domains]..sort(),
    };
    if (note != null && note.trim().isNotEmpty) out['note'] = note.trim();

    // 应急包语义：vaultUuids 非空=条目显式勾选，隐含 vault 域进包
    // （选择优先于域勾选——KitExport 先例）
    final effective = <String>{
      ...domains,
      if (vaultUuids != null && vaultUuids.isNotEmpty) 'vault',
    };

    final data = <String, dynamic>{};
    for (final d in effective) {
      final tables = PackageDomains.tables[d];
      if (tables == null) continue;
      final domainData = <String, dynamic>{};
      for (final t in tables) {
        if (t == 'vault_entries' && vaultUuids != null) {
          final wanted = vaultUuids.toSet();
          final rows = (await _readRows(db, t))
              .where((r) => wanted.contains(r['uuid'] as String?))
              .toList();
          if (rows.isNotEmpty) domainData[t] = rows;
          continue;
        }
        final rows = await _readRows(db, t);
        if (rows.isNotEmpty) domainData[t] = rows;
      }
      if (domainData.isNotEmpty) data[d] = domainData;
    }

    // 结构数据始终随包（完整备份语义，spec §2）
    final structure = <String, dynamic>{};
    for (final t in PackageDomains.structureTables) {
      final rows = await _readRows(db, t);
      if (rows.isNotEmpty) structure[t] = rows;
    }
    if (structure.isNotEmpty) data['structure'] = structure;
    out['data'] = data;

    if (mode == PackMode.full && files.isNotEmpty) {
      out['files'] = [for (final f in files) f.toIndex()];
    }
    return out;
  }

  /// 打 zip（manifest.json + files/ + report.html）。
  Uint8List packZip(Map<String, dynamic> manifest, List<PackFileInput> files) {
    final archive = Archive();
    final manifestBytes = Uint8List.fromList(
        utf8.encode(const JsonEncoder.withIndent('  ').convert(manifest)));
    archive.addFile(
        ArchiveFile('manifest.json', manifestBytes.length, manifestBytes));
    for (final f in files) {
      archive.addFile(ArchiveFile(
          'files/${f.fileName}', f.bytes.length, f.bytes));
    }
    final report =
        Uint8List.fromList(utf8.encode(buildReport(manifest, files)));
    archive.addFile(ArchiveFile('report.html', report.length, report));
    final bytes = ZipEncoder().encode(archive) ?? const <int>[];
    return Uint8List.fromList(bytes);
  }

  /// 读单表全量行（含软删行；按 created_at 稳定排序——导出件可 diff/可审计）。
  static Future<List<Map<String, Object?>>> _readRows(AppDb db, String table) async {
    final rows = await db.rs.scan(table);
    return rows
      ..sort((a, b) => ((a['created_at'] ?? '') as String)
          .compareTo((b['created_at'] ?? '') as String));
  }

  Future<List<Map<String, Object?>>> readRows(String table) => _readRows(db, table);

  /// 非删除行计数（SQL COUNT——不逐行解密；包内容卡展示用，
  /// 承接自 KitExport.countRows 同款 CR-B6-005 优化）。
  Future<int> countRows(String table) async {
    final rows = await db.customSelect(
      'SELECT COUNT(*) AS c FROM records WHERE "table" = ? AND deleted = 0',
      variables: [Variable<String>(table)],
      readsFrom: {db.records},
    ).get();
    return rows.single.read<int>('c');
  }

  /// 可读报告（装包时生成；软删行不展示——数据保真与阅读性分层）。
  static String buildReport(
      Map<String, dynamic> manifest, List<PackFileInput> files) {
    final b = StringBuffer();
    void esc_(Object? s) {
      final t = s?.toString() ?? '';
      for (final ch in t.runes) {
        if (ch == 0x26) {
          b.write('&amp;');
        } else if (ch == 0x3C) {
          b.write('&lt;');
        } else if (ch == 0x3E) {
          b.write('&gt;');
        } else if (ch == 0x22) {
          b.write('&quot;');
        } else if (ch == 0x27) {
          b.write('&#39;');
        } else {
          b.writeCharCode(ch);
        }
      }
    }

    b.write('<!doctype html><html lang="zh"><head><meta charset="utf-8">'
        '<title>${brandName(BrandUse.display)} 数据包内容</title>'
        '<style>body{font-family:system-ui,sans-serif;max-width:760px;'
        'margin:24px auto;padding:0 16px;color:#222}'
        'h1{font-size:20px}h2{font-size:16px;margin:24px 0 8px;'
        'border-bottom:1px solid #ddd;padding-bottom:4px}'
        'table{border-collapse:collapse;width:100%;font-size:13px;margin:8px 0}'
        'td{border:1px solid #e5e5e5;padding:4px 8px;vertical-align:top}'
        'td:nth-child(odd){color:#666;white-space:nowrap;width:1%}'
        '.note{background:#f6f8fa;padding:12px 16px;border-radius:6px;'
        'white-space:pre-wrap}img{max-width:260px;border-radius:6px;'
        'margin:6px 6px 0 0}.meta{color:#888;font-size:12px}</style></head>'
        '<body><h1>${brandName(BrandUse.display)} 数据包内容</h1>');
    b.write('<p class="meta">导出于 ');
    esc_(manifest['exported_at']);
    b.write(' · 档位 ');
    esc_(manifest['mode']);
    b.write('</p>');

    final note = manifest['note'] as String?;
    if (note != null && note.isNotEmpty) {
      b.write('<h2>留言</h2><p class="note">');
      esc_(note);
      b.write('</p>');
    }

    final data = (manifest['data'] as Map<String, dynamic>?) ?? const {};
    for (final d in data.keys) {
      final domainLabel = _kDomainLabels[d] ?? d;
      final tables = (data[d] as Map<String, dynamic>?) ?? const {};
      final hasVisible = tables.values.any((rows) =>
          (rows as List).any((r) => (r as Map)['deleted'] != true));
      if (!hasVisible) continue;
      b.write('<h2>');
      esc_(domainLabel);
      b.write('</h2>');
      for (final t in tables.keys) {
        final rows = (tables[t] as List)
            .where((r) => (r as Map)['deleted'] != true)
            .toList();
        if (rows.isEmpty) continue;
        b.write('<h3>');
        esc_(kTableLabels[t] ?? t);
        b.write('（${rows.length}）</h3><table>');
        for (final r in rows.cast<Map>()) {
          b.write('<tr>');
          for (final e in r.entries) {
            if (_kReportSkipFields.contains(e.key)) continue;
            final v = e.value;
            if (v == null || v == '' || v == false) continue;
            b.write('<td>');
            esc_(e.key);
            b.write('</td><td>');
            esc_(v is Map || v is List ? jsonEncode(v) : v);
            b.write('</td>');
          }
          b.write('</tr>');
        }
        b.write('</table>');
      }
    }

    // 附件（完整包档）：照片内嵌预览，其余列下载项（files/ 相对路径）
    final fileIndex = (manifest['files'] as List?) ?? const [];
    final photos = files.where((f) => f.kind == 'photo').toList();
    if (fileIndex.isNotEmpty) {
      b.write('<h2>附件（${fileIndex.length}）</h2>');
      if (photos.isNotEmpty) {
        b.write('<div>');
        for (final f in photos) {
          b.write('<img src="files/${f.fileName}" alt="');
          esc_(f.name);
          b.write('" loading="lazy">');
        }
        b.write('</div>');
      }
      b.write('<table>');
      for (final e in fileIndex.cast<Map>()) {
        b.write('<tr><td>');
        esc_(e['name']);
        b.write('</td><td>');
        esc_(e['kind'] == 'photo' ? '照片' : '文件');
        b.write('</td><td>');
        esc_(e['table'] != null ? (kTableLabels[e['table']] ?? e['table']) : '');
        b.write('</td><td>');
        esc_(e['size']);
        b.write(' bytes</td></tr>');
      }
      b.write('</table>');
    }
    b.write('</body></html>');
    return b.toString();
  }
}
