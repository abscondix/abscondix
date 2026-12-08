/// 数据导出向导 + 导出审计（P2.5 包1。
///
/// 向导三步：范围（域/时间）→ 格式（JSON 完整 / CSV 便携）→ 执行+完成页
/// （文件名/大小/条数/格式说明/审计已记录）。全程零网络。
library;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/data_size.dart';
import '../../core/export/outlet.dart';
import '../../core/export/saver_impl.dart' show cleanLegacyExportTemp;
import '../../core/export/saver.dart';
import '../../core/theme.dart';
import '../../core/time.dart';
import '../../core/ui.dart';
import '../../data/app_db.dart';
import '../../l10n/app_localizations.dart';
import '../items/photo_pack_loader.dart';
import '../items/providers.dart' show photoServiceProvider;
import '../ledger/providers.dart';

final exportAuditDaoProvider = Provider<ExportAuditLogDao>(
    (ref) => ExportAuditLogDao(ref.watch(dbProvider)));

/// 入口：数据导出向导
Future<void> showExportWizard(BuildContext context) async {
  await showDialog<void>(
    context: context,
    builder: (dctx) => const _ExportWizardDialog(),
  );
}

class _ExportWizardDialog extends ConsumerStatefulWidget {
  const _ExportWizardDialog();

  @override
  ConsumerState<_ExportWizardDialog> createState() => _ExportWizardDialogState();
}

class _ExportWizardDialogState extends ConsumerState<_ExportWizardDialog> {
  int _step = 1;

  /// 统一容器域选择（package domains，spec-unified-package §2——2026-11-05
  /// P2b 全域化；vault 默认不含：凭据敏感同 kit 先例，勾选时二次确认）。
  final _pkgDomains = <String>{
    'ledger',
    'items',
    'schedules',
    'health',
    'checklists',
    'place_favs',
    'notes',
    'album_photos',
  };
  ExportFormat _format = ExportFormat.json;
  bool _fullPack = true; // 档位：完整包（默认，spec ③）
  bool _customRange = false;
  DateTime? _from; // 完整时刻（本地时区，含时分秒）
  DateTime? _to;
  bool _working = false;
  OutletPayload? _payload;
  String? _savedPath;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return WizardShell(
      title: l10n.exportTitle,
      body: _body(context, l10n),
      onNext: _next,
      onRun: _run,
      working: _working,
      runLabel: l10n.exportRun,
      showNext: _step < 3,
      showRun: _step == 3 && _payload == null,
      finished: _step == 3 && _payload != null,
    );
  }

  Widget _body(BuildContext context, AppLocalizations l10n) {
    if (_step == 1) return _rangeStep(context, l10n);
    if (_step == 2) return _formatStep(context, l10n);
    return _runStep(context, l10n);
  }

  // ---- Step 1 范围 ----
  Widget _rangeStep(BuildContext context, AppLocalizations l10n) {
    final options = <(String, String, String?)>[
      ('ledger', l10n.exportDomainLedger, l10n.exportDomainLedgerSub),
      ('items', l10n.exportDomainItems, l10n.exportDomainItemsSub),
      ('schedules', l10n.exportDomainSchedule, null),
      ('health', l10n.exportDomainHealth, null),
      ('checklists', l10n.exportDomainChecklists, null),
      ('place_favs', l10n.exportDomainPlaceFavs, null),
      ('notes', l10n.exportDomainNotes, null),
      ('album_photos', l10n.exportDomainAlbum, null),
      ('vault', l10n.exportDomainVault, l10n.exportDomainVaultSub),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        wizardStepTitle(l10n.exportStepRange),
        SizedBox(height: formGap()),
        for (final (d, title, sub) in options)
          CheckboxListTile(
            value: _pkgDomains.contains(d),
            onChanged: (v) => _toggle(d, v),
            title: Text(title),
            subtitle: sub == null ? null : Text(sub),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
          ),
        SizedBox(height: formGap()),
        Text(l10n.exportTimeRange, style: TextStyle(fontWeight: FontWeight.w600)),
        RadioGroup<bool>(
          groupValue: _customRange,
          onChanged: (v) => setState(() => _customRange = v ?? false),
          child: Column(children: [
            RadioListTile(
              value: false,
              title: Text(l10n.exportAllTime),
              contentPadding: EdgeInsets.zero,
              dense: true,
            ),
            RadioListTile(
              value: true,
              title: Text(l10n.exportCustomRange),
              subtitle: _customRange
                  ? Text(l10n.exportRangeLedgerOnly,
                      style: textCaption(context))
                  : null,
              contentPadding: EdgeInsets.zero,
              dense: true,
            ),
          ]),
        ),
        if (_customRange)
          Column(children: [
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _pickDateTime(true),
                  child: Text(_from == null
                      ? l10n.exportFrom
                      : localDateTimeLabel(_from!)),
                ),
              ),
              SizedBox(width: formGap()),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _pickDateTime(false),
                  child: Text(_to == null ? l10n.exportTo : localDateTimeLabel(_to!)),
                ),
              ),
            ]),
            SizedBox(height: fineGap()),
            Text(l10n.exportRangePrecisionNote(_tzLabel()),
                style:
                    textCaption(context)),
          ]),
      ],
    );
  }

  /// 本机时区标签（如 UTC+08:00——与记账月界同原则：默认本机时区）
  static String _tzLabel() {
    final off = DateTime.now().timeZoneOffset;
    final sign = off.isNegative ? '-' : '+';
    final h = off.inHours.abs().toString().padLeft(2, '0');
    final m = (off.inMinutes.abs() % 60).toString().padLeft(2, '0');
    return 'UTC$sign$h:$m';
  }

  /// 日期+时间两级选择（精确到时分秒；先日期后时间，均可取消）
  Future<void> _pickDateTime(bool isFrom) async {
    final now = DateTime.now();
    final base = (isFrom ? _from : _to) ?? now;
    final d = await showDatePicker(
      context: context,
      initialDate: base,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 10),
    );
    if (d == null || !mounted) return;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: base.hour, minute: base.minute),
    );
    if (t == null) {
      if (mounted) setState(() => isFrom ? _from = d : _to = d);
      return;
    }
    if (mounted) {
      setState(() {
        final full = DateTime(d.year, d.month, d.day, t.hour, t.minute,
            isFrom ? 0 : 59, isFrom ? 0 : 999);
        isFrom ? _from = full : _to = full;
      });
    }
  }

  // ---- Step 2 格式 ----
  Widget _formatStep(BuildContext context, AppLocalizations l10n) {
    final tokens = context.tokens;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        wizardStepTitle(l10n.exportStepFormat),
        SizedBox(height: formGap()),
        RadioGroup<ExportFormat>(
          groupValue: _format,
          onChanged: (v) => setState(() => _format = v ?? ExportFormat.json),
          child: Column(children: [
            RadioListTile(
              value: ExportFormat.json,
              title: Text(l10n.exportFormatJson),
              subtitle: Text(l10n.exportFormatJsonSub),
              contentPadding: EdgeInsets.zero,
            ),
            RadioListTile(
              value: ExportFormat.xlsx,
              title: Text(l10n.exportFormatXlsx),
              subtitle: Text(l10n.exportFormatXlsxSub),
              contentPadding: EdgeInsets.zero,
            ),
            RadioListTile(
              value: ExportFormat.csv,
              title: Text(l10n.exportFormatCsv),
              subtitle: Text(l10n.exportFormatCsvSub),
              contentPadding: EdgeInsets.zero,
            ),
          ]),
        ),
        if (_format == ExportFormat.csv)
          Padding(
            padding: EdgeInsets.only(top: formGap()),
            child: Text(l10n.exportCsvLedgerOnly,
                style: TextStyle(fontSize: fontSizeXs(), color: tokens.warning)),
          ),
        if (_format == ExportFormat.xlsx)
          Padding(
            padding: EdgeInsets.only(top: formGap()),
            child: Text(l10n.exportXlsxDomainNote,
                style: TextStyle(fontSize: fontSizeXs(), color: tokens.warning)),
          ),
        if (_format == ExportFormat.xlsx && _customRange)
          Padding(
            padding: EdgeInsets.only(top: formGap()),
            child: Text(l10n.exportXlsxRangeNote,
                style: textCaption(context)),
          ),
        // 档位（P2b spec ③）：默认完整包——告知体积差异，用户自选
        if (_format == ExportFormat.json) ...[
          SizedBox(height: formGap()),
          Text(l10n.exportPackModeTitle,
              style: const TextStyle(fontWeight: FontWeight.w600)),
          RadioGroup<bool>(
            groupValue: _fullPack,
            onChanged: (v) => setState(() => _fullPack = v ?? true),
            child: Column(children: [
              RadioListTile(
                value: true,
                title: Text(l10n.exportPackModeFull),
                subtitle: Text(l10n.exportPackModeFullSub),
                contentPadding: EdgeInsets.zero,
                dense: true,
              ),
              RadioListTile(
                value: false,
                title: Text(l10n.exportPackModeDataOnly),
                subtitle: Text(l10n.exportPackModeDataOnlySub),
                contentPadding: EdgeInsets.zero,
                dense: true,
              ),
            ]),
          ),
        ],
      ],
    );
  }

  // ---- Step 3 执行 + 完成页 ----
  Widget _runStep(BuildContext context, AppLocalizations l10n) {
    final tokens = context.tokens;
    if (_error != null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, color: tokens.dangerBright, size: fontSizeDisplay()),
          SizedBox(height: formGap()),
          Text(_error!, style: TextStyle(color: tokens.dangerBright)),
          SizedBox(height: formGap()),
          FilledButton(onPressed: _run, child: Text(l10n.retry)),
        ],
      );
    }
    final p = _payload;
    if (p == null) {
      return Padding(
        padding: EdgeInsets.all(emptyPadding()),
        child: Center(child: Text(l10n.exportReadyHint)),
      );
    }
    final kb = kibLabel(p.bytes.length, decimals: 1);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Icon(Icons.check_circle, color: tokens.success),
          SizedBox(width: tightGap()),
          Text(l10n.exportDone, style: const TextStyle(fontWeight: FontWeight.w600)),
        ]),
        SizedBox(height: formGap()),
        _kv(l10n.exportFileName, p.filename),
        _kv(l10n.exportFileSize, '$kb KB'),
        _kv(l10n.exportRowCount, '${p.itemCount}'),
        if (_savedPath != null) _kv(l10n.exportSavedTo, _savedPath!),
        SizedBox(height: formGap()),
        Text(
          _format == ExportFormat.json
              ? l10n.exportJsonNote
              : l10n.exportCsvNote,
          style: textCaption(context),
        ),
        SizedBox(height: formGap()),
        Text(l10n.exportAuditNote,
            style: textCaption(context)),
      ],
    );
  }

  Widget _kv(String k, String v) {
    final tokens = context.tokens;
    return Padding(
      padding: EdgeInsets.only(bottom: fineGap()),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: detailLabelWidth() + sectionPadding(),
            child: Text(k, style: TextStyle(color: tokens.textTertiary)),
          ),
          Expanded(
              child: Text(v,
                  style: const TextStyle(fontFeatures: kTabularNums))),
        ],
      ),
    );
  }

  Future<void> _toggle(String d, bool? v) async {
    if (v != true) {
      setState(() {
        if (_pkgDomains.length > 1) _pkgDomains.remove(d); // 至少一个域
      });
      return;
    }
    // 保险库：勾选时二次确认（凭据明文将随包——kit 先例同款警示）
    if (d == 'vault') {
      final l10n = AppLocalizations.of(context)!;
      final ok = await showDialog<bool>(
        context: context,
        builder: (cctx) => AlertDialog(
          title: Text(l10n.exportVaultConfirmTitle),
          content: Text(l10n.exportVaultConfirmBody),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(cctx, false),
                child: Text(l10n.cancel)),
            FilledButton(
                onPressed: () => Navigator.pop(cctx, true),
                child: Text(l10n.confirm)),
          ],
        ),
      );
      if (ok != true) return;
    }
    setState(() => _pkgDomains.add(d));
  }

  void _next() {
    if (_step == 1 && _customRange && _from == null && _to == null) {
      // 审查 CR-B2-009：原静默 return（点击无反应无提示）
      showAppSnackBar(context,
          message: AppLocalizations.of(context)!.exportRangeRequired);
      return;
    }
    setState(() => _step++);
  }

  Future<void> _run() async {
    setState(() {
      _working = true;
      _error = null;
    });
    try {
      final isPackage = _format == ExportFormat.json; // 数据包（统一容器 zip）
      // 审计/旧链路域映射：csv=记账；xlsx=记账(+账户)/物品；数据包=包域 1:1
      final Set<ExportDomain> auditDomains;
      if (_format == ExportFormat.csv) {
        auditDomains = {ExportDomain.ledger};
      } else if (isPackage) {
        auditDomains = _pkgDomains
            .map((d) => kPackageDomainToExport[d])
            .whereType<ExportDomain>()
            .toSet();
      } else {
        auditDomains = {
          if (_pkgDomains.contains('ledger')) ...[
            ExportDomain.ledger,
            ExportDomain.accounts,
          ],
          if (_pkgDomains.contains('items')) ExportDomain.items,
        };
        if (auditDomains.isEmpty) {
          showAppSnackBar(context,
              message: AppLocalizations.of(context)!.exportXlsxNoDomain);
          return;
        }
      }
      await cleanLegacyExportTemp(); // 清旧版私有目录废文件（幂等）
      final db = ref.read(dbProvider);
      final outlet = FileExportOutlet(db,
          // 附件装载（完整包档）：照片管线明文提取——core 无 IO，UI 注入
          attachmentsLoader: (isPackage && _fullPack)
              ? () async =>
                  (await collectPackAttachments(
                    db: db,
                    photoService: ref.read(photoServiceProvider),
                    packageDomains: _pkgDomains,
                  ))
                      .files
              : null);
      final payload = await outlet.deliver(OutletRequest(
        domains: auditDomains,
        format: _format,
        packageDomains: isPackage ? Set<String>.from(_pkgDomains) : null,
        includeAttachments: _fullPack,
        // 完整时刻（本地时区，含时分秒）；出界判定在 OutletRequest 内统一转 UTC
        rangeFrom: _customRange ? _from : null,
        rangeTo: _customRange ? _to : null,
        // 审查 CR-B9-009：审计去向按平台如实记录（桌面/移动落临时/文档目录，
        // 旧实现沿用默认 'browser_download' 记错）
        destination: kIsWeb ? 'browser_download' : 'file',
      ));
      final saved = await PlatformFileSaver()
          .saveBytes(payload.filename, payload.bytes, mime: payload.mime);
      if (!mounted) return;
      if (saved.method == 'cancelled' || saved.method == 'shared') {
        setState(() => _working = false); // 用户取消=静默返回
        return;
      }
      setState(() {
        _payload = payload;
        _savedPath = saved.path;
        _working = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = errorMessageOf(AppLocalizations.of(context)!, e);
        _working = false;
      });
    }
  }
}

/// 入口：导出审计（查看/清除）
Future<void> showExportAudit(BuildContext context) async {
  await showDialog<void>(
    context: context,
    builder: (dctx) => const _ExportAuditDialog(),
  );
}

class _ExportAuditDialog extends ConsumerWidget {
  const _ExportAuditDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final wide = MediaQuery.of(context).size.width >= desktopBreakpoint();
    return AlertDialog(
      title: Text(l10n.exportAuditTitle),
      content: SizedBox(
        width: adaptiveDialogWidth(wide),
        child: StreamBuilder<List<ExportLogEntry>>(
          stream: ref.watch(exportAuditDaoProvider).watchLogs(),
          builder: (context, snap) {
            // 审查 CR-B2-008：流错误原未处理（watchLogs 出错=永久转圈）
            if (snap.hasError) {
              return EmptyState(
                  icon: Icons.error_outline,
                  message: errorMessageOf(
                      AppLocalizations.of(context)!, snap.error!));
            }
            final logs = snap.data;
            if (logs == null) {
              return Padding(
                padding: EdgeInsets.all(emptyPadding()),
                child: const Center(child: CircularProgressIndicator()),
              );
            }
            if (logs.isEmpty) {
              return EmptyState(icon: Icons.receipt_long, message: l10n.exportAuditEmpty);
            }
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [for (final l in logs) _logTile(context, ref, l10n, l)],
                    ),
                  ),
                ),
                SizedBox(height: formGap()),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => _confirmClear(context, ref, l10n),
                    child: Text(l10n.exportClearAudit, style: TextStyle(color: context.tokens.dangerBright)),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.done)),
      ],
    );
  }

  Widget _logTile(
      BuildContext context, WidgetRef ref, AppLocalizations l10n, ExportLogEntry l) {
    final tokens = context.tokens;
    final local = DateTime.parse(l.createdAt).toLocal();
    final time = localDateTimeLabel(local, seconds: false);
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: Icon(
          l.format.startsWith('transfer')
              ? Icons.lock_outline
              : l.format == 'json'
                  ? Icons.data_object
                  : Icons.table_chart,
          size: fontSizeTitle(), color: tokens.info),
      title: Text('${l.format.toUpperCase()} · ${l10n.exportRowsN(l.itemCount)} · ${l.domains}',
          style:  TextStyle(fontSize: fontSizeBase(), fontFeatures: kTabularNums)),
      subtitle: Text('$time · ${l.destination}',
          style: textCaption(context)),
      trailing: IconButton(
        icon:  Icon(Icons.delete_outline, size: fontSizeTitle()),
        tooltip: l10n.exportDeleteOne,
        onPressed: () async {
          await ref.read(exportAuditDaoProvider).deleteById(l.uuid);
        },
      ),
    );
  }

  Future<void> _confirmClear(
      BuildContext context, WidgetRef ref, AppLocalizations l10n) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (cctx) => AlertDialog(
        title: Text(l10n.exportClearConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(cctx, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(cctx, true), child: Text(l10n.confirm)),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(exportAuditDaoProvider).clearAll();
    }
  }
}
