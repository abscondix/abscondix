/// Abscondix XLSX 导入（用户需求 2026-09-06）：
/// - 记账 sheet → CSV 文本 → parseBillCsv → 既有预览/确认管线（分类名自动映射）
/// - 其余 sheet（账本/分类/账户/物品/物品分类/物品事件）→ wire map（snake_case）
///   → 复用 sync_dao 的 LWW 合并器（uuid upsert，updated_at 新者胜，不重复）
library;

import 'package:excel/excel.dart' as x;

import '../../core/csv.dart';
import '../../core/export/outlet.dart' show ExportDomain;
import '../../core/time.dart' show nowUtcIso;
import '../../data/app_db.dart';
import '../../data/entities.dart';

class XlsxImportException implements Exception {
  XlsxImportException(this.message);
  final String message;
  @override
  String toString() => message;
}

class XlsxDomainResult {
  const XlsxDomainResult({required this.merged, required this.skipped});

  final int merged;
  final int skipped;
}

class XlsxImporter {
  XlsxImporter(this.db);

  final AppDb db;

  List<Category>? _categoriesCache;
  List<ItemCategory>? _itemCatCache;
  List<ItemEntry>? _itemsCache;

  /// 解析 workbook（校验记账 sheet 存在——Abscondix导出文件的身份特征）
  x.Excel decode(List<int> bytes) {
    final excel = x.Excel.decodeBytes(bytes);
    if (!excel.tables.containsKey('记账')) {
      throw XlsxImportException('不是Abscondix导出的 Excel 文件（缺少「记账」sheet）');
    }
    return excel;
  }

  /// 记账 sheet → CSV 文本（喂 parseBillCsv，走既有预览管线）
  String ledgerSheetAsCsv(x.Excel excel) {
    final sheet = excel.tables['记账']!;
    final buf = StringBuffer();
    for (final row in sheet.rows) {
      final cells = [for (final c in row) _str(c?.value)];
      if (cells.every((c) => c.isEmpty)) continue;
      buf.writeln(cells.map(csvField).join(','));
    }
    return buf.toString();
  }

  /// 非记账流水域合并（LWW upsert）。记账域的账本/分类总是随合并（分类名映射依赖）。
  Future<XlsxDomainResult> mergeDomains(
      x.Excel excel, Set<ExportDomain> domains) async {
    await _warm();
    var merged = 0;
    var skipped = 0;

    if (domains.contains(ExportDomain.accounts)) {
      final r = await _mergeSheet(excel, '账户', _accountRow);
      merged += r.$1;
      skipped += r.$2;
    }
    if (domains.contains(ExportDomain.items)) {
      var r = await _mergeSheet(excel, '物品分类', _itemCategoryRow);
      merged += r.$1;
      skipped += r.$2;
      // 物品按分类名解析：分类刚写入，刷新缓存
      _itemCatCache = [
        for (final j in await db.rs.scan('item_categories')) ItemCategory.fromWire(j)
      ];
      r = await _mergeSheet(excel, '物品', _itemRow);
      merged += r.$1;
      skipped += r.$2;
      // 事件按物品名找宿主：物品刚写入，刷新缓存再合并事件
      _itemsCache = [for (final j in await db.rs.scan('items')) ItemEntry.fromWire(j)];
      r = await _mergeSheet(excel, '物品事件', _itemEventRow);
      merged += r.$1;
      skipped += r.$2;
    }
    if (domains.contains(ExportDomain.ledger)) {
      var r = await _mergeSheet(excel, '账本', _bookRow);
      merged += r.$1;
      skipped += r.$2;
      r = await _mergeSheet(excel, '分类', _categoryRow);
      merged += r.$1;
      skipped += r.$2;
    }
    return XlsxDomainResult(merged: merged, skipped: skipped);
  }

  Future<void> _warm() async {
    _categoriesCache ??= [
      for (final j in await db.rs.scan('categories')) Category.fromWire(j)
    ];
    _itemCatCache ??= [
      for (final j in await db.rs.scan('item_categories')) ItemCategory.fromWire(j)
    ];
    _itemsCache ??= [for (final j in await db.rs.scan('items')) ItemEntry.fromWire(j)];
  }

  Future<(int, int)> _mergeSheet(x.Excel excel, String name,
      Map<String, Object?>? Function(Map<String, String>) toWire) async {
    final sheet = excel.tables[name];
    if (sheet == null) return (0, 0);
    final rows = sheet.rows;
    if (rows.isEmpty) return (0, 0);
    final header = [for (final c in rows.first) _str(c?.value)];
    if (!header.contains('uuid')) return (0, 0);

    var merged = 0;
    var skipped = 0;
    for (final row in rows.sublist(1)) {
      final cells = [for (final c in row) _str(c?.value)];
      if (cells.every((c) => c.isEmpty)) continue;
      final wire = toWire(_zip(header, cells));
      if (wire == null) {
        skipped++;
        continue;
      }
      final applied = switch (name) {
        '账本' => await db.syncDao.mergeWire('books', [wire]),
        '分类' => await db.syncDao.mergeWire('categories', [wire]),
        '账户' => await db.syncDao.mergeWire('accounts', [wire]),
        '物品' => await db.syncDao.mergeWire('items', [wire]),
        '物品分类' => await db.syncDao.mergeWire('item_categories', [wire]),
        _ => await db.syncDao.mergeWire('item_events', [wire]),
      };
      if (applied > 0) {
        merged++;
      } else {
        skipped++;
      }
    }
    return (merged, skipped);
  }

  Map<String, String> _zip(List<String> header, List<String> cells) {
    final m = <String, String>{};
    for (var i = 0; i < header.length && i < cells.length; i++) {
      m[header[i]] = cells[i];
    }
    return m;
  }

  // ---- 各 sheet 中文列 → wire（snake_case 物理列名） ----

  static String? _nz(String? v) {
    if (v == null) return null;
    final s = v.trim();
    return s.isEmpty ? null : s;
  }

  String? _findCategoryUuidByName(String name, String kind) {
    for (final c in _categoriesCache ?? const <Category>[]) {
      if (c.name == name && c.kind == kind) return c.uuid;
    }
    return null;
  }

  String? _findItemCategoryUuidByName(String name, String kind) {
    for (final c in _itemCatCache ?? const <ItemCategory>[]) {
      if (c.name == name && (kind.isEmpty || c.kind == kind)) return c.uuid;
    }
    return null;
  }

  Map<String, Object?>? _bookRow(Map<String, String> m) {
    final uuid = _nz(m['uuid']);
    if (uuid == null) return null;
    final updated = _nz(m['updated_at']) ?? _nowIso();
    return {
      'uuid': uuid,
      'owner_id': 'me',
      'created_at': updated,
      'updated_at': updated,
      'deleted': false,
      'name': _nz(m['名称']) ?? '未命名账本',
      'currency': _nz(m['币种']) ?? 'CNY',
      'note': _nz(m['备注']),
    };
  }

  Map<String, Object?>? _categoryRow(Map<String, String> m) {
    final uuid = _nz(m['uuid']);
    if (uuid == null) return null;
    final kind = _nz(m['类型']) == '收入' ? 'income' : 'expense';
    final parentName = _nz(m['父分类']);
    final updated = _nz(m['updated_at']) ?? _nowIso();
    return {
      'uuid': uuid,
      'owner_id': 'me',
      'created_at': updated,
      'updated_at': updated,
      'deleted': false,
      'parent_uuid':
          parentName == null ? null : _findCategoryUuidByName(parentName, kind),
      'name': _nz(m['名称']) ?? '未命名分类',
      'kind': kind,
      'sort_order': int.tryParse(_nz(m['排序']) ?? '0') ?? 0,
    };
  }

  Map<String, Object?>? _accountRow(Map<String, String> m) {
    final uuid = _nz(m['uuid']);
    if (uuid == null) return null;
    final updated = _nz(m['updated_at']) ?? _nowIso();
    return {
      'uuid': uuid,
      'owner_id': 'me',
      'created_at': updated,
      'updated_at': updated,
      'deleted': false,
      'name': _nz(m['名称']) ?? '未命名账户',
      'kind': _nz(m['类型']) ?? 'savings',
      'currency': _nz(m['币种']) ?? 'CNY',
      'institution': _nz(m['机构']),
      'sort_order': int.tryParse(_nz(m['排序']) ?? '0') ?? 0,
      'note': _nz(m['备注']),
    };
  }

  Map<String, Object?>? _itemCategoryRow(Map<String, String> m) {
    final uuid = _nz(m['uuid']);
    if (uuid == null) return null;
    final kind = _nz(m['种类']) ?? 'physical';
    final parentName = _nz(m['父分类']);
    final updated = _nz(m['updated_at']) ?? _nowIso();
    return {
      'uuid': uuid,
      'owner_id': 'me',
      'created_at': updated,
      'updated_at': updated,
      'deleted': false,
      'kind': kind,
      'parent_uuid': parentName == null
          ? null
          : _findItemCategoryUuidByName(parentName, kind),
      'name': _nz(m['名称']) ?? '未命名分类',
      'sort_order': int.tryParse(_nz(m['排序']) ?? '0') ?? 0,
    };
  }

  Map<String, Object?>? _itemRow(Map<String, String> m) {
    final uuid = _nz(m['uuid']);
    if (uuid == null) return null;
    final catName = _nz(m['分类']);
    final kind = _nz(m['种类']) ?? 'physical';
    final catUuid = catName == null
        ? null
        : _findItemCategoryUuidByName(catName, kind);
    if (catUuid == null) {
      // 分类缺失：找不到映射则整行跳过（保持导入严格，不猜分类）
      return null;
    }
    final updated = _nz(m['updated_at']) ?? _nowIso();
    return {
      'uuid': uuid,
      'owner_id': 'me',
      'created_at': updated,
      'updated_at': updated,
      'deleted': false,
      'kind': kind,
      'name': _nz(m['名称']) ?? '未命名物品',
      'category_uuid': catUuid,
      'status': _nz(m['状态']) ?? 'in_place',
      'quantity': int.tryParse(_nz(m['数量']) ?? '1') ?? 1,
      'return_days': null,
      'tags': _nz(m['标签']),
      'note': _nz(m['备注']),
      'acquired_date': _nz(m['购入日期']),
      'price_cents': _yuanToCents(_nz(m['价格(元)'])),
      'location_room': _nz(m['位置-房间']),
      'location_spot': _nz(m['位置-收纳']),
      'warranty_until': _nz(m['质保至']),
      'issuer': _nz(m['发证方']),
      'valid_until': _nz(m['有效期至']),
      'auto_renew': _nz(m['自动续费']) == '是',
      'balance_cents': _yuanToCents(_nz(m['余额(元)'])),
      'website': _nz(m['网址']),
      'account_ref': _nz(m['关联账号']),
    };
  }

  Map<String, Object?>? _itemEventRow(Map<String, String> m) {
    final uuid = _nz(m['uuid']);
    if (uuid == null) return null;
    final itemName = _nz(m['物品']);
    if (itemName == null) return null;
    String? itemUuid;
    for (final it in _itemsCache ?? const <ItemEntry>[]) {
      if (it.name == itemName) itemUuid = it.uuid;
    }
    if (itemUuid == null) return null; // 宿主物品缺失：跳过
    final updated = _nz(m['updated_at']) ?? _nowIso();
    return {
      'uuid': uuid,
      'owner_id': 'me',
      'created_at': updated,
      'updated_at': updated,
      'deleted': false,
      'item_uuid': itemUuid,
      'event_type': _nz(m['事件类型']) ?? 'note',
      'counterparty': _nz(m['交易对方']),
      'event_date': _nz(m['日期']) ?? _todayDate(),
      'expected_return_date': _nz(m['约定归还']),
      'note': _nz(m['备注']),
    };
  }


  static int? _yuanToCents(String? yuan) {
    if (yuan == null) return null;
    final s = yuan.trim();
    final m = RegExp(r'^-?\d+(?:\.\d{1,2})?$').firstMatch(s);
    if (m == null) return null;
    final neg = s.startsWith('-');
    final parts = s.replaceFirst('-', '').split('.');
    final cents = int.tryParse(
        '${parts[0]}${(parts.length > 1 ? parts[1] : '').padRight(2, '0')}');
    if (cents == null) return null;
    return neg ? -cents : cents;
  }

  // 2026-12-06 数据层深审修复：原 DateTime.now().toUtc().toIso8601String()
  // 位数不定（20/24/27 混排）——破坏同步 LWW 的 updated_at 字典序前提
  //（core/time.dart 定长 27 字符规约）；六处调用点自动收敛。
  static String _nowIso() => nowUtcIso();

  static String _todayDate() {
    final n = DateTime.now();
    String p2(int v) => v.toString().padLeft(2, '0');
    return '${n.year}-${p2(n.month)}-${p2(n.day)}';
  }

  static String _str(x.CellValue? v) {
    if (v == null) return '';
    return switch (v) {
      x.TextCellValue t => t.value.toString(), // excel 的 TextSpan.toString 拼接 text+children
      x.IntCellValue i => '${i.value}',
      x.DoubleCellValue d => _fmtDouble(d.value),
      x.BoolCellValue b => b.value ? '是' : '否',
      _ => v.toString(),
    };
  }

  static String _fmtDouble(double d) =>
      d == d.roundToDouble() ? '${d.toInt()}' : d.toString();
}
