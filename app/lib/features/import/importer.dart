import '../../data/app_db.dart';
import '../../data/entities.dart';
import 'bill_import.dart';

/// 导入预览项（UI 渲染与确认入库的中间形态）
class ImportPreviewItem {
  ImportPreviewItem({
    required this.row,
    required this.defaultCategoryUuid,
    this.categoryUuid,
    this.duplicate = false,
    this.suspectedDuplicate = false,
  });

  final ParsedBillRow row;

  /// 默认映射结果（null = 未命中映射，需用户指定）
  final String? defaultCategoryUuid;

  /// 用户当前选择（初始 = 默认映射或 null）
  String? categoryUuid;

  /// 已存在同指纹记录（时间+金额+备注全同，导入时自动跳过）
  bool duplicate;

  /// 疑似重复：时间+金额与已有记录相同但备注不同（跨来源导入同一笔账单的典型形态，
  /// 如三家的"6月工资"）。不自动跳过——同日同金额的不同消费客观存在——仅高亮提示用户确认。
  bool suspectedDuplicate;

  bool get importable => row.importable && !duplicate;
}

class ImportResult {
  const ImportResult({required this.added, required this.skippedDuplicate, required this.skippedInvalid});

  final int added;
  final int skippedDuplicate;
  final int skippedInvalid;

  @override
  String toString() => '新增 $added 笔，重复跳过 $skippedDuplicate 笔，无效跳过 $skippedInvalid 笔';
}

/// 账单导入服务：解析 → 预览（含去重标记）→ 确认入库。
/// 去重指纹（spec §5）：occurred_at + amount + 备注（等价于"来源备注哈希"——
/// 指纹仅在运行时比对、从不持久化，直接用备注字符串，无哈希稳定性问题）。
class BillImporter {
  BillImporter(this.db);

  final AppDb db;

  /// 解析并生成预览项：标记重复、附默认分类。
  /// 映射分类必须与行方向同 kind（库内校验），否则降级为 null 待用户选——
  /// 否则预览下拉框按 kind 过滤后取不到值会崩（发红包误映射教训）。
  Future<List<ImportPreviewItem>> preview(BillParseResult parsed) async {
    // 一次全表查询生成两个索引：严格指纹（自动去重）与时间+金额（疑似重复提示）。
    // 审查 CR-A3-001：**含软删行**——已删交易也占指纹（同账单回读不得“复活”，
    // 用户显然已判定该笔不该存在）。
    final rows = (await db.rs.scan('transactions'))
        .map(TransactionEntry.fromWire)
        .toList();
    final existing = rows.map((r) => _fingerprint(r.occurredAt, r.amount, r.note ?? '')).toSet();
    final existingTimeAmount = rows.map((r) => '${r.occurredAt}|${r.amount}').toSet();
    final cats = (await db.rs.scan('categories')).map(Category.fromWire);
    final kindByUuid = <String, String>{
      for (final c in cats) c.uuid: c.kind,
    };

    final batchTimeAmount = <String>{};
    final items = <ImportPreviewItem>[];
    // Abscondix导出回读：分类名 → uuid（按名称+方向精确匹配；未命中回落人工指定）
    final categoryByName = <String, String>{};
    if (parsed.source == BillSource.abscondix) {
      for (final c in cats) {
        if (!c.deleted) categoryByName['${c.kind}|${c.name}'] = c.uuid;
      }
    }
    for (final row in parsed.rows) {
      if (!row.importable) continue;
      final dup = existing.contains(_fingerprint(row.occurredAtIso!, row.amountCents!, row.noteForImport));
      final taKey = '${row.occurredAtIso}|${row.amountCents}';
      final suspected = !dup && (existingTimeAmount.contains(taKey) || batchTimeAmount.contains(taKey));
      batchTimeAmount.add(taKey);
      final expectKind = isIncomeRow(row) ? 'income' : 'expense';
      var mapped = defaultCategoryFor(parsed.source, row);
      if (mapped == null && parsed.source == BillSource.abscondix && row.category.isNotEmpty) {
        mapped = categoryByName['$expectKind|${row.category}'];
      }
      if (mapped != null && kindByUuid[mapped] != expectKind) mapped = null;
      items.add(ImportPreviewItem(
        row: row,
        defaultCategoryUuid: mapped,
        duplicate: dup,
        suspectedDuplicate: suspected,
      )..categoryUuid = mapped);
    }
    return items;
  }

  /// 确认入库：仅写入 importable 且已选分类的项；返回统计。
  /// 二次去重（预览后可能他端又同步进来同指纹行）。
  Future<ImportResult> confirm(
    List<ImportPreviewItem> items, {
    required String bookUuid,
  }) async {
    var added = 0;
    var dup = 0;
    var invalid = 0;
    final existing = await _existingFingerprints();

    // CR-A3-006：整批事务——中途失败不留半批数据（重试靠指纹去重兜底）
    await db.transaction(() async {
      for (final item in items) {
        if (!item.row.importable) {
          invalid++;
          continue;
        }
        if (item.duplicate ||
            existing.contains(_fingerprint(item.row.occurredAtIso!, item.row.amountCents!, item.row.noteForImport))) {
          dup++;
          continue;
        }
        if (item.categoryUuid == null) continue; // 未选分类：既不导入也不算错误，UI 已拦截

        await db.ledgerDao.insertTransaction(
          bookUuid: bookUuid,
          categoryUuid: item.categoryUuid!,
          kind: isIncomeRow(item.row) ? 'income' : 'expense',
          amount: item.row.amountCents!,
          note: item.row.noteForImport,
          occurredAt: DateTime.parse(item.row.occurredAtIso!),
        );
        // CR-A3-007：不再 existing.add 批内指纹——同账单两笔时间到秒/金额/备注
        // 完全相同的真实消费应各入一笔（预览已标「疑似」由用户确认）；旧实现
        // 第二笔被静默当重复吞掉。跨批/他端同步的重复仍由批前快照拦截。
        added++;
      }
    });
    return ImportResult(added: added, skippedDuplicate: dup, skippedInvalid: invalid);
  }

  /// 库内全部交易（含软删）的指纹集——审查 CR-A3-001：软删行占位防复活；
  /// 单用户量级下全量可承受；量级上来后换 hit-查询。
  Future<Set<String>> _existingFingerprints() async {
    final rows = (await db.rs.scan('transactions'))
        .map(TransactionEntry.fromWire);
    return rows.map((r) => _fingerprint(r.occurredAt, r.amount, r.note ?? '')).toSet();
  }

  static String _fingerprint(String occurredAtIso, int amountCents, String note) =>
      '$occurredAtIso|$amountCents|$note';
}
