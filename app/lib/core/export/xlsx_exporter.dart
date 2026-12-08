/// XLSX 全量导出（用户需求 2026-09-06：单文件多 sheet 承载全部域）。
///
/// sheet 结构（中文表头+末尾系统列 uuid/updated_at——系统列让回导可按
/// uuid upsert（LWW），避免重复导入；记账 sheet 与Abscondix CSV 同构（多两列系统列，
/// 解析按列名定位不受影响），可走既有账单导入预览管线。
///
/// sheet 与域的映射（导入侧同构）：
/// - 记账域：记账（流水）、账本、分类
/// - 物品域：物品、物品分类、物品事件
/// - 账户域：账户
///
/// 审查 CR-B9-002：**域选择生效**——旧实现忽略 `req.domains` 无条件导出三域，
/// 与审计「按所选域记账」失实；现在只写所选域的 sheet（null/空=全集兼容旧调用）。
library;

import 'dart:typed_data';

import 'package:excel/excel.dart' as x;

import '../csv.dart' show parseCsvLine;
import '../money.dart';
import '../../data/app_db.dart';
import '../../data/entities.dart';
import 'exporter.dart';
import 'outlet.dart';

class AppXlsxExporter {
  AppXlsxExporter(this._exporter);

  final AppExporter _exporter;
  AppDb get _db => _exporter.db;

  Future<OutletPayload> buildXlsx({
    DateTime? rangeFrom,
    DateTime? rangeTo,
    Set<ExportDomain>? domains,
  }) async {
    final want = (domains == null || domains.isEmpty)
        ? const {ExportDomain.ledger, ExportDomain.accounts, ExportDomain.items}
        : domains;
    final excel = x.Excel.createExcel();
    // 默认模板自带 'Sheet1'：改名为首个被选域的首 sheet
    excel.rename(
        'Sheet1',
        want.contains(ExportDomain.ledger)
            ? '记账'
            : want.contains(ExportDomain.accounts)
                ? '账户'
                : '物品');
    final counts = <ExportDomain, int>{};

    if (want.contains(ExportDomain.ledger)) {
      // ---- 记账（流水；时间范围仅作用于本 sheet）----
      final csvLines =
          await _exporter.ledgerCsvLines(rangeFrom: rangeFrom, rangeTo: rangeTo);
      final txnSheet = excel['记账'];
      var txnCount = 0;
      for (final line in csvLines) {
        txnSheet.appendRow([
          for (final cell in parseCsvLine(line)) x.TextCellValue(cell)
        ]);
        txnCount++;
      }
      counts[ExportDomain.ledger] = txnCount - 1; // 去表头

      // ---- 账本 ----
      final books = [for (final j in await _db.rs.scan('books')) Book.fromWire(j)];
      final bookSheet = excel['账本'];
      bookSheet.appendRow(_text(['名称', '币种', '备注', 'uuid', 'updated_at']));
      for (final b in books) {
        bookSheet.appendRow(
            _text([b.name, b.currency, b.note ?? '', b.uuid, b.updatedAt]));
      }

      // ---- 分类 ----
      final cats = [
        for (final j in await _db.rs.scan('categories')) Category.fromWire(j)
      ];
      final catName = {for (final c in cats) c.uuid: c.name};
      final catSheet = excel['分类'];
      catSheet.appendRow(
          _text(['名称', '类型', '父分类', '排序', 'uuid', 'updated_at']));
      for (final c in cats) {
        catSheet.appendRow(_text([
          c.name,
          c.kind == 'income' ? '收入' : '支出',
          c.parentUuid == null ? '' : (catName[c.parentUuid] ?? ''),
          '${c.sortOrder}',
          c.uuid,
          c.updatedAt,
        ]));
      }
    }

    if (want.contains(ExportDomain.accounts)) {
      // ---- 账户 ----
      final accounts = [
        for (final j in await _db.rs.scan('accounts')) AccountEntry.fromWire(j)
      ];
      final accSheet = excel['账户'];
      accSheet.appendRow(_text(
          ['名称', '类型', '币种', '机构', '排序', '备注', 'uuid', 'updated_at']));
      for (final a in accounts) {
        accSheet.appendRow(_text([
          a.name,
          a.kind,
          a.currency,
          a.institution ?? '',
          '${a.sortOrder}',
          a.note ?? '',
          a.uuid,
          a.updatedAt,
        ]));
      }
      counts[ExportDomain.accounts] = accounts.length;
    }

    if (want.contains(ExportDomain.items)) {
      // ---- 物品 ----
      final items = [
        for (final j in await _db.rs.scan('items')) ItemEntry.fromWire(j)
      ];
      final itemSheet = excel['物品'];
      itemSheet.appendRow(_text([
        '名称', '种类', '分类', '状态', '数量', '购入日期', '价格(元)', '位置-房间', '位置-收纳',
        '标签', '备注', '质保至', '发证方', '有效期至', '自动续费', '余额(元)', '网址',
        '关联账号', 'uuid', 'updated_at'
      ]));
      final itemCats = [
        for (final j in await _db.rs.scan('item_categories'))
          ItemCategory.fromWire(j)
      ];
      final itemCatName = {for (final c in itemCats) c.uuid: c.name};
      for (final it in items) {
        itemSheet.appendRow(_text([
          it.name,
          it.kind,
          itemCatName[it.categoryUuid] ?? '',
          it.status,
          '${it.quantity}',
          it.acquiredDate ?? '',
          it.priceCents == null ? '' : formatCents(it.priceCents!),
          it.locationRoom ?? '',
          it.locationSpot ?? '',
          it.tags ?? '',
          it.note ?? '',
          it.warrantyUntil ?? '',
          it.issuer ?? '',
          it.validUntil ?? '',
          it.autoRenew ? '是' : '否',
          it.balanceCents == null ? '' : formatCents(it.balanceCents!),
          it.website ?? '',
          it.accountRef ?? '',
          it.uuid,
          it.updatedAt,
        ]));
      }
      counts[ExportDomain.items] = items.length;

      // ---- 物品分类 ----
      final itemCatSheet = excel['物品分类'];
      itemCatSheet.appendRow(
          _text(['种类', '名称', '父分类', '排序', 'uuid', 'updated_at']));
      final itemCatNames = {for (final c in itemCats) c.uuid: c.name};
      for (final c in itemCats) {
        itemCatSheet.appendRow(_text([
          c.kind,
          c.name,
          c.parentUuid == null ? '' : (itemCatNames[c.parentUuid] ?? ''),
          '${c.sortOrder}',
          c.uuid,
          c.updatedAt,
        ]));
      }

      // ---- 物品事件 ----
      final events = [
        for (final j in await _db.rs.scan('item_events')) ItemEventEntry.fromWire(j)
      ];
      final evSheet = excel['物品事件'];
      evSheet.appendRow(_text(
          ['物品', '事件类型', '日期', '交易对方', '约定归还', '备注', 'uuid', 'updated_at']));
      final itemName = {for (final i in items) i.uuid: i.name};
      for (final e in events) {
        evSheet.appendRow(_text([
          itemName[e.itemUuid] ?? '',
          e.eventType,
          e.eventDate,
          e.counterparty ?? '',
          e.expectedReturnDate ?? '',
          e.note ?? '',
          e.uuid,
          e.updatedAt,
        ]));
      }
    }

    final bytes = excel.encode();
    if (bytes == null) {
      throw StateError('xlsx 编码失败');
    }
    final stamp = AppExporter.fileStampPublic;
    return OutletPayload(
      bytes: Uint8List.fromList(bytes),
      filename: 'abscondix-export-$stamp.xlsx',
      mime: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      counts: counts,
    );
  }

  static List<x.TextCellValue> _text(List<String> cells) =>
      [for (final c in cells) x.TextCellValue(c)];
}
