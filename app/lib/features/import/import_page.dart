import 'dart:convert';
import 'dart:typed_data';

import 'package:excel/excel.dart' as x;
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/design_tokens.dart' show DtRadius;
import '../../core/export/outlet.dart' show ExportDomain;
import '../../core/money.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../l10n/app_localizations.dart';
import '../items/photo_pack_loader.dart';
import '../items/providers.dart' show itemPhotoStoreProvider;
import '../ledger/providers.dart';
import 'bill_import.dart';
import 'csv_parser.dart';
import 'importer.dart';
import 'json_restore.dart';
import 'xlsx_importer.dart';

enum ImportMode { backup, external }

/// 导入页（用户需求 2026-09-06 双入口）：
/// - Abscondix备份：先选文件（.json/.xlsx）→ 再选事项（记账/物品/账户，默认全选）→
///   json=域过滤恢复；xlsx=非流水 sheet 直接 LWW 合并 + 记账 sheet 走预览确认
/// - 外部账单：先选事项（暂仅记账）→ 再选 CSV（支付宝/微信/钱迹/随手记/京东）
class ImportPage extends ConsumerStatefulWidget {
  const ImportPage({super.key, this.initialMode});

  /// 初始模式（2026-12-07 IA 批：入口分域直达——external=记账域账单导入）
  final ImportMode? initialMode;

  @override
  ConsumerState<ImportPage> createState() => _ImportPageState();
}

class _ImportPageState extends ConsumerState<ImportPage> {
  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode ?? ImportMode.backup;
  }

  late ImportMode _mode;

  // Abscondix备份状态
  String? _backupName;
  Map<String, dynamic>? _backupJson;
  x.Excel? _backupXlsx;
  Uint8List? _backupZip; // 统一容器（zip 数据包，P2b）
  Map<String, dynamic>? _zipManifest;
  final _domains = <ExportDomain>{
    ExportDomain.ledger,
    ExportDomain.items,
    ExportDomain.accounts,
  };
  String? _mergeSummary;

  // 账单预览状态（外部 CSV 与Abscondix xlsx 记账 sheet 共用）
  BillParseResult? _parsed;
  List<ImportPreviewItem>? _items;
  String? _error;
  ImportResult? _result;
  bool _working = false;

  Future<void> _pickBackup() async {
    
    setState(() {
      _error = null;
      _result = null;
      _working = true;
      _mergeSummary = null;
      _items = null;
      _parsed = null;
    });
    try {
      final file = await openFile();
      if (file == null) {
        setState(() => _working = false);
        return;
      }
      final bytes = await file.readAsBytes();
      // 统一容器（zip）优先分派（PK 魔数嗅探——扩展名不可靠）
      if (looksLikePackageZip(bytes)) {
        final m = JsonRestore.decodePackageManifest(bytes);
        setState(() {
          _backupZip = bytes;
          _zipManifest = m;
          _backupJson = null;
          _backupXlsx = null;
          _backupName = file.name;
          _working = false;
        });
      } else if (file.name.toLowerCase().endsWith('.json')) {
        final raw = jsonDecode(utf8.decode(bytes));
        if (raw is! Map<String, dynamic>) {
          throw const FormatException('不是Abscondix导出的 JSON 文件');
        }
        // 入口校验与恢复侧同源（CR-A3-010：app 标识 + 版本上界单点）
        final data = validateBackupJson(raw);
        setState(() {
          _backupJson = data;
          _backupXlsx = null;
          _backupName = file.name;
          _working = false;
        });
      } else {
        final excel = XlsxImporter(ref.read(dbProvider)).decode(bytes);
        setState(() {
          _backupXlsx = excel;
          _backupJson = null;
          _backupName = file.name;
          _working = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _working = false;
      });
    }
  }

  Future<void> _applyBackup() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _working = true);
    try {
      final domains = Set<ExportDomain>.from(_domains);
      final zip = _backupZip;
      final json = _backupJson;
      final xlsx = _backupXlsx;
      if (zip != null) {
        // 数据包=完整备份恢复语义：恢复包内全部域（合并不删既有行——安全）
        final restore = JsonRestore(ref.read(dbProvider));
        final r = await restore.restoreFromZipBytes(zip);
        // 附件回写（P2c）：files/ 明文经照片管线落库+photo_meta 重指向
        await restorePackAttachments(
          db: ref.read(dbProvider),
          storeGetter: () => ref.read(itemPhotoStoreProvider.future),
          zipBytes: zip,
        );
        setState(() {
          _result = ImportResult(
            added: r.inserted + r.updated,
            skippedDuplicate: r.skipped,
            skippedInvalid: 0,
          );
          _mergeSummary = null;
          _working = false;
        });
      } else if (json != null) {
        final r = await JsonRestore(ref.read(dbProvider))
            .restore(json, domains: domains);
        setState(() {
          _result = ImportResult(
            added: r.inserted + r.updated,
            skippedDuplicate: r.skipped,
            skippedInvalid: 0,
          );
          _mergeSummary = null;
          _working = false;
        });
      } else if (xlsx != null) {
        // 非流水 sheet：LWW 合并直入
        final merged = await XlsxImporter(ref.read(dbProvider))
            .mergeDomains(xlsx, domains);
        // 记账 sheet：走预览确认管线（分类映射/去重体验与外部账单一致）
        BillParseResult? parsed;
        if (domains.contains(ExportDomain.ledger)) {
          final csv = XlsxImporter(ref.read(dbProvider)).ledgerSheetAsCsv(xlsx);
          parsed = parseBillCsv(csv);
          if (parsed == null) {
            throw FormatException(l10n.xlsxLedgerSheetBad);
          }
          final importer = BillImporter(ref.read(dbProvider));
          final items = await importer.preview(parsed);
          setState(() {
            _parsed = parsed;
            _items = items;
          });
        }
        if (!mounted) return;
        setState(() {
          _mergeSummary = l10n.xlsxMergedSummary(
            merged.merged.toString(),
            merged.skipped.toString(),
          );
          _working = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _working = false;
      });
    }
  }

  Future<void> _pickExternal() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _error = null;
      _result = null;
      _working = true;
    });
    try {
      final file = await openFile();
      if (file == null) {
        setState(() => _working = false);
        return;
      }
      final text = decodeCsvBytes(await file.readAsBytes());
      final parsed = parseBillCsv(text);
      if (parsed == null) {
        setState(() {
          _error = l10n.importUnrecognized;
          _working = false;
        });
        return;
      }
      final importer = BillImporter(ref.read(dbProvider));
      final items = await importer.preview(parsed);
      setState(() {
        _parsed = parsed;
        _items = items;
        _working = false;
      });
    } catch (e) {
      setState(() {
        _error = l10n.readFileFailed(e.toString());
        _working = false;
      });
    }
  }

  Future<void> _confirm() async {
    final l10n = AppLocalizations.of(context)!;
    final items = _items;
    if (items == null) return;
    // CR-A3-003：与手工记账同口径——优先当前选中账本（旧实现固定默认账本，
    // 用户切到家庭账本后导入静默落错账本）
    final book =
        ref.read(currentBookProvider).valueOrNull ??
        await ref.read(daoProvider).defaultBook();
    if (book == null) {
      setState(() => _error = l10n.noBook);
      return;
    }
    final missing = items
        .where((i) => i.importable && i.categoryUuid == null)
        .length;
    if (missing > 0) {
      setState(() => _error = l10n.missingCategory(missing.toString()));
      return;
    }
    setState(() => _working = true);
    try {
      final importer = BillImporter(ref.read(dbProvider));
      final result = await importer.confirm(items, bookUuid: book.uuid);
      if (!mounted) return;
      setState(() {
        _result = result;
        _items = null;
        _parsed = null;
      });
    } catch (e) {
      // CR-A3-002：异常落错误位不永转圈（同类处理器均有 try/catch；
      // 旧实现 confirm 抛错 → _working 永 true 页面无法恢复）
      if (mounted) setState(() => _error = errorMessageOf(l10n, e));
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  // 数据包预览行：「完整包 · N 域 · N 附件」
  String _zipInfoLabel(AppLocalizations l10n) {
    final m = _zipManifest;
    if (m == null) return '';
    final mode = m['mode'] == 'data_only'
        ? l10n.importZipModeDataOnly
        : l10n.importZipModeFull;
    final domains = (m['domains'] as List?)?.length ?? 0;
    final files = (m['files'] as List?)?.length ?? 0;
    final b = StringBuffer('$mode · ${l10n.importZipDomainsN(domains)}');
    if (files > 0) b.write(' · ${l10n.importZipFilesN(files)}');
    return b.toString();
  }

  void _toggleDomain(ExportDomain d, bool? v) {
    setState(() {
      if (v == true) {
        _domains.add(d);
      } else if (_domains.length > 1) {
        _domains.remove(d);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cats = ref.watch(categoriesProvider).valueOrNull ?? const [];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.importTitle)),
      body: _working
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: EdgeInsets.all(sectionPadding()),
              children: [
                // 2026-12-07 负责人 IA 批②修订：双 tab 撤——入口分域后
                // 每个入口只渲染自己的模式（管理-数据=备份；记账域=外部
                // 账单），用户不再能跨域切换（原双 tab 使两域入口都可见
                // 双方功能=冗余困惑实锚：管理下仍见「导入外部账单」）
                if (widget.initialMode == null || widget.initialMode == ImportMode.backup) ...[
                  if (widget.initialMode == null) Text(l10n.importBackupTab,
                      style: textSubtitle(context)),
                  SizedBox(height: formGap()),
                ],
                SizedBox(height: blockGap()),
                // 批3（2026-10-17）：状态提示卡圆角对齐组卡语言
                if (_error != null)
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(DtRadius.block),
                    ),
                    color: context.tokens.dangerBright.withValues(alpha: 0.15),
                    child: Padding(
                      padding: EdgeInsets.all(rowGap()),
                      child: Text(
                        _error!,
                        style: TextStyle(color: context.tokens.dangerBright),
                      ),
                    ),
                  ),
                if (_result != null)
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(DtRadius.block),
                    ),
                    color: context.tokens.successBright.withValues(alpha: 0.12),
                    child: Padding(
                      padding: EdgeInsets.all(rowGap()),
                      child: Text(
                        l10n.importDone(
                          _result!.added.toString(),
                          _result!.skippedDuplicate.toString(),
                          _result!.skippedInvalid.toString(),
                        ),
                        style: TextStyle(color: context.tokens.successBright),
                      ),
                    ),
                  ),
                if (_mergeSummary != null)
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(DtRadius.block),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(rowGap()),
                      child: Text(
                        _mergeSummary!,
                        style: TextStyle(fontSize: fontSizeSm()),
                      ),
                    ),
                  ),
                if (_mode == ImportMode.backup) ..._backupPanel(context, l10n),
                if (_mode == ImportMode.external)
                  ..._externalPanel(context, l10n),
                if (_items != null) ...[
                  _summary(context),
                  SizedBox(height: formGap()),
                  for (final item in _items!) _row(context, item, cats),
                  SizedBox(height: rowGap()),
                  Row(
                    children: [
                      FilledButton(
                        onPressed: _items!.any((i) => i.importable)
                            ? _confirm
                            : null,
                        child: Text(l10n.confirmImport),
                      ),
                      SizedBox(width: formGap()),
                      OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(l10n.cancel),
                      ),
                    ],
                  ),
                ],
              ],
            ),
    );
  }


  // ---- 模式A：Abscondix备份 ----
  List<Widget> _backupPanel(BuildContext context, AppLocalizations l10n) {
    return [
      FilledButton.tonalIcon(
        onPressed: _pickBackup,
        icon: const Icon(Icons.upload_file_outlined),
        label: Text(_backupName ?? l10n.pickBackupFile),
      ),
      SizedBox(height: fineGap()),
      Text(l10n.pickBackupHint, style: textCaption(context)),
      if (_backupZip != null) ...[
        // 数据包预览（P2b）：包信息卡——完整备份恢复语义（全部域，合并不删）
        SizedBox(height: formGap()),
        ManageGroupCard(
          showHeader: false,
          children: [
            ListTile(
              leading: const Icon(Icons.folder_zip_outlined),
              title: Text(l10n.importZipTitle),
              subtitle: Text(_zipInfoLabel(l10n)),
            ),
          ],
        ),
        SizedBox(height: formGap()),
        FilledButton.icon(
          onPressed: _applyBackup,
          icon: const Icon(Icons.restore_outlined),
          label: Text(l10n.importApply),
        ),
        SizedBox(height: fineGap()),
        Text(l10n.importZipAllNote, style: textCaption(context)),
      ] else if (_backupName != null) ...[
        SizedBox(height: formGap()),
        Text(
          l10n.importPickDomains,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        // 批3（2026-10-17）：域选择区入无头组卡（行去 contentPadding 由卡统一）
        ManageGroupCard(
          showHeader: false,
          children: [
            CheckboxListTile(
              value: _domains.contains(ExportDomain.ledger),
              onChanged: (v) => _toggleDomain(ExportDomain.ledger, v),
              title: Text(l10n.exportDomainLedger),
              subtitle: _backupJson != null
                  ? Text(l10n.domainLedgerSubJ)
                  : Text(l10n.domainLedgerSubX),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            CheckboxListTile(
              value: _domains.contains(ExportDomain.items),
              onChanged: (v) => _toggleDomain(ExportDomain.items, v),
              title: Text(l10n.exportDomainItems),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            CheckboxListTile(
              value: _domains.contains(ExportDomain.accounts),
              onChanged: (v) => _toggleDomain(ExportDomain.accounts, v),
              title: Text(l10n.exportDomainAccounts),
              controlAffinity: ListTileControlAffinity.leading,
            ),
          ],
        ),
        SizedBox(height: formGap()),
        FilledButton.icon(
          onPressed: _applyBackup,
          icon: const Icon(Icons.restore_outlined),
          label: Text(l10n.importApply),
        ),
        SizedBox(height: fineGap()),
        Text(l10n.importBackupNote, style: textCaption(context)),
      ],
    ];
  }

  // ---- 模式B：外部账单 ----
  List<Widget> _externalPanel(BuildContext context, AppLocalizations l10n) {
    return [
      Text(
        l10n.importPickDomains,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      // 批3（2026-10-17）：域选择区入无头组卡
      ManageGroupCard(
        showHeader: false,
        children: [
          CheckboxListTile(
            value: true,
            onChanged: null, // 外部来源暂仅支持记账
            title: Text(l10n.exportDomainLedger),
            subtitle: Text(l10n.externalOnlyLedger),
            controlAffinity: ListTileControlAffinity.leading,
          ),
        ],
      ),
      SizedBox(height: formGap()),
      FilledButton.tonalIcon(
        onPressed: _pickExternal,
        icon: const Icon(Icons.upload_file_outlined),
        label: Text(_items == null ? l10n.pickCsv : l10n.repick),
      ),
      SizedBox(height: fineGap()),
      Text(l10n.importHint, style: textCaption(context)),
    ];
  }

  Widget _summary(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final items = _items!;
    final importable = items.where((i) => i.importable).length;
    final dup = items.where((i) => i.duplicate).length;
    final noMap = items
        .where((i) => i.importable && i.categoryUuid == null)
        .length;
    final skipped = _parsed!.rows.where((r) => !r.importable).length;
    final src = sourceName(_parsed!.source);

    // 批3（2026-10-17）：摘要卡入无头组卡（组卡语言统一）
    return ManageGroupCard(
      showHeader: false,
      children: [
        Padding(
          padding: EdgeInsets.all(rowGap()),
          child: Text(
            [
              l10n.summarySource(src),
              l10n.summaryImportable(importable.toString()),
              if (dup > 0) l10n.summaryDup(dup.toString()),
              if (noMap > 0) l10n.summaryNoMap(noMap.toString()),
              if (skipped > 0) l10n.summarySkipped(skipped.toString()),
            ].join('　'),
            style: TextStyle(fontSize: fontSizeMd()),
          ),
        ),
      ],
    );
  }

  Widget _row(
    BuildContext context,
    ImportPreviewItem item,
    List<dynamic> cats,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final row = item.row;
    // 方向判定统一走词表口径（CR-A3-010）；账单文本匹配不随界面语言变
    final isIncome = isIncomeRow(row);
    final kindCats = cats
        .where((c) => c.kind == (isIncome ? 'income' : 'expense'))
        .toList();

    final titleText = StringBuffer(row.time);
    if (row.noteForImport.isNotEmpty) titleText.write('　${row.noteForImport}');
    final skip = row.skipReason;
    final needCat = item.importable && item.categoryUuid == null;
    final suspected =
        item.importable && !item.duplicate && item.suspectedDuplicate;

    return Opacity(
      opacity: item.duplicate ? 0.45 : 1,
      // 批3（2026-10-17）：预览行入 RecordCard（记录级条目统一卡；
      // 未选分类整行橙色高亮语义保留——warningSoft 叠卡内）
      child: RecordCard(
        child: Container(
          color: needCat
              ? context.tokens.warningSoft.withValues(alpha: 0.18)
              : null,
          child: ListTile(
            dense: true,
            leading: SizedBox(
              width: importAmountColWidth(),
              child: Text(
                '${isIncome ? '+' : '-'}¥${formatCents(row.amountCents ?? 0)}',
                textAlign: TextAlign.end,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: isIncome ? context.tokens.successBright : null,
                ),
              ),
            ),
            title: Text.rich(
              TextSpan(
                text: titleText.toString(),
                children: [
                  if (needCat)
                    TextSpan(
                      text: '　[${l10n.noCategoryLabel}]',
                      style: TextStyle(
                        color: context.tokens.warning,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: skip != null
                // skipReason 由识别层生成（中文，与 CSV 源数据绑定的领域常量，豁免）
                ? Text(
                    l10n.skipPrefix(skip),
                    style: TextStyle(
                      fontSize: fontSizeSm(),
                      color: context.tokens.warning,
                    ),
                  )
                : item.duplicate
                ? Text(
                    l10n.dupRow,
                    style: TextStyle(
                      fontSize: fontSizeSm(),
                      color: context.tokens.textDisabled,
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _catPicker(context, item, kindCats),
                      if (suspected)
                        Text(
                          l10n.suspectedDup,
                          style: TextStyle(
                            fontSize: fontSizeXs(),
                            color: context.tokens.warningBright,
                          ),
                        ),
                    ],
                  ),
            trailing: skip != null
                ? Icon(
                    Icons.block_outlined,
                    size: iconSizeMd(),
                    color: context.tokens.textDisabled,
                  )
                : suspected
                ? Icon(
                    Icons.help_outline,
                    size: iconSizeMd(),
                    color: context.tokens.warningBright,
                  )
                : null,
          ),
        ),
      ),
    );
  }

  Widget _catPicker(
    BuildContext context,
    ImportPreviewItem item,
    List<dynamic> kindCats,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final mappedName = item.categoryUuid == null
        ? null
        : kindCats
              .where((c) => c.uuid == item.categoryUuid)
              .map((c) => c.name)
              .join();
    final needCat = item.categoryUuid == null;
    return DropdownButtonHideUnderline(
      child: DropdownButton<String?>(
        isDense: true,
        value: item.categoryUuid,
        hint: Text(
          mappedName ?? l10n.noCategoryLabel,
          style: TextStyle(
            fontSize: fontSizeSm(),
            color: needCat ? context.tokens.warning : null,
            fontWeight: needCat ? FontWeight.w600 : null,
          ),
        ),
        items: [
          for (final c in kindCats)
            DropdownMenuItem(
              value: c.uuid as String,
              child: Text(
                c.name as String,
                style: TextStyle(fontSize: fontSizeMd()),
              ),
            ),
        ],
        onChanged: (v) => setState(() => item.categoryUuid = v),
      ),
    );
  }
}

Future<void> openImportPage(BuildContext context,
    {bool externalFirst = false}) {
  // 2026-12-07 负责人 IA 批②：入口分域——记账域齿轮=external（账单 CSV
  // 直达）；管理-数据=backup（App 备份直达）——同一页双 tab 保留切换
  return Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ImportPage(
          initialMode: externalFirst ? ImportMode.external : ImportMode.backup)));
}
