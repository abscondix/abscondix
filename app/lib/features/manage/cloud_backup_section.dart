/// 云备份区（P2.5 包4）：自动备份开关 + 立即备份（进度/配额触达/重试）+
/// 版本列表（恢复/删除）。恢复全程配额无关（隐私本体）。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/backup/cloud_backup.dart';
import '../../core/config.dart';
import '../../core/crypto/master_key.dart';
import '../../core/data_size.dart';
import '../../core/entitlement/entitlement.dart';
import '../../core/theme.dart';
import '../../core/time.dart';
import '../../core/ui.dart';
import '../../l10n/app_localizations.dart';
import '../ledger/providers.dart' show dbProvider;
import '../sync/sync_providers.dart'
    show e2eeServiceProvider, masterKeyProvider, tokenStoreProvider;

class CloudBackupSection extends ConsumerStatefulWidget {
  const CloudBackupSection({super.key});

  @override
  ConsumerState<CloudBackupSection> createState() => _CloudBackupSectionState();
}

class _CloudBackupSectionState extends ConsumerState<CloudBackupSection> {
  bool _working = false;
  bool? _autoOn;
  String? _lastRun;

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  Future<void> _loadState() async {
    final db = ref.read(dbProvider);
    final on = await db.getMeta('backup_auto_enabled') == '1';
    final last = await db.getMeta('backup_last_run');
    if (mounted) {
      setState(() {
        _autoOn = on;
        _lastRun = last;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final svc = CloudBackupService(ref.watch(dbProvider), ref.watch(masterKeyProvider),
        tokenStore: ref.watch(tokenStoreProvider));
    // UI 重构二期批1（2026-10-17）：块卡化——ManageGroupCard（卡头=块头，
    // 原双层头收敛；内容 padding 由卡内统一）
    return ManageGroupCard(
      title: l10n.bkSection,
      children: [
        Padding(
          padding: EdgeInsets.all(tightGap() + 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SwitchListTile(
                value: _autoOn ?? false,
                onChanged: (v) async {
                  await svc.setAutoEnabled(v);
                  if (!mounted) return; // CR-B2-010：await 后守卫
                  setState(() => _autoOn = v);
                },
                title: Text(l10n.bkAuto, style:  textBody(context)),
                subtitle: Text(
                    _lastRun == null
                        ? l10n.bkNever
                        : l10n.bkLast(localDateTimeLabelOf(_lastRun!)),
                    style: textCaption(context)),
                contentPadding: EdgeInsets.zero,
              ),
              SizedBox(height: formGap()),
              Wrap(
                spacing: formGap(),
                runSpacing: formGap(),
                children: [
                  FilledButton(
                    onPressed: _working ? null : () => _backup(l10n),
                    child: _working
                        ? SizedBox(
                            width: progressSize(),
                            height: progressSize(),
                            child: const CircularProgressIndicator(strokeWidth: 2))
                        : Text(l10n.bkBackupNow),
                  ),
                  OutlinedButton(
                    onPressed: _working ? null : () => _restore(l10n),
                    child: Text(l10n.bkRestore),
                  ),
                ],
              ),
              SizedBox(height: fineGap()),
              Text(l10n.bkPrivacyNote,
                  style: textCaption(context)),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _backup(AppLocalizations l10n) async {
    setState(() => _working = true);
    final svc = CloudBackupService(ref.read(dbProvider), ref.read(masterKeyProvider),
        tokenStore: ref.read(tokenStoreProvider));
    final r = await svc.backupNow();
    if (!mounted) return;
    setState(() => _working = false);
    if (r.ok) {
      await _loadState();
      if (mounted) {
        showAppSnackBar(context,
            message: l10n.bkDone(kibLabel(r.sizeBytes), r.pruned));
      }
    } else if (r.quota != null) {
      // 撞墙触达：内联提示，不弹窗不打断
      _quotaDialog(l10n, r.quota!);
    } else {
      showAppSnackBar(context,
          message: r.error ?? '?',
          isError: true,
          retryLabel: l10n.retry,
          onRetry: () => _backup(l10n));
    }
  }

  void _quotaDialog(AppLocalizations l10n, QuotaCheck q) {
    showDialog<void>(
      context: context,
      builder: (dctx) => AlertDialog(
        title: Text(l10n.bkQuotaTitle),
        content: Text(l10n.bkQuotaBody(
            gbLabel(q.quotaBytes, decimals: 1),
            gbLabel(q.usedBytes, decimals: 1))),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dctx), child: Text(l10n.cancel)),
          FilledButton(
              onPressed: () {
                Navigator.pop(dctx);
                // 触达去会员区（本页同屏滚动区，用户自行操作——不自动滚/弹）
              },
              child: Text(l10n.bkQuotaGoEnt)),
        ],
      ),
    );
  }

  Future<void> _restore(AppLocalizations l10n) async {
    final svc = CloudBackupService(ref.read(dbProvider), ref.read(masterKeyProvider),
        tokenStore: ref.read(tokenStoreProvider));
    setState(() => _working = true);
    List<BackupVersion> versions;
    try {
      versions = await svc.listVersions();
    } catch (e) {
      if (mounted) {
        setState(() => _working = false);
        showAppSnackBar(context, message: errorMessageOf(l10n, e), isError: true);
      }
      return;
    }
    if (!mounted) return;
    setState(() => _working = false);
    if (versions.isEmpty) {
      showAppSnackBar(context, message: l10n.bkNoVersions);
      return;
    }
    final selected = await showDialog<BackupVersion>(
      context: context,
      builder: (dctx) => SimpleDialog(
        title: Text(l10n.bkPickVersion),
        children: [
          for (final v in versions)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dctx, v),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(localDateTimeLabelOf(v.uploadedAt),
                      style:  textBody(context)),
                  Text('${kibLabel(v.sizeBytes)} KB',
                      style: TextStyle(
                          fontSize: fontSizeXs(),
                          color: context.tokens.textTertiary,
                          fontFeatures: kTabularNums)),
                ],
              ),
            ),
        ],
      ),
    );
    if (selected == null) return;
    if (!mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dctx) => AlertDialog(
        title: Text(l10n.bkRestoreConfirmTitle),
        content: Text(l10n.bkRestoreConfirmBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dctx, false),
              child: Text(l10n.cancel)),
          FilledButton(
              onPressed: () => Navigator.pop(dctx, true),
              child: Text(l10n.confirm)),
        ],
      ),
    );
    if (ok != true) return;

    // 密钥事件（口令必填）：DEK 不可用时先恢复密钥（本地信封或 server 信封）
    if (await ref.read(masterKeyProvider).status() != MasterKeyStatus.unlocked) {
      final pass = await _askPassphrase(l10n);
      if (pass == null || !mounted) return;
      final r = await ref.read(e2eeServiceProvider).resumeWithPassphrase(pass);
      if (!r.ok) {
        if (mounted) {
          showAppSnackBar(context,
              message: r.error ?? '?', isError: true, retryLabel: l10n.retry, onRetry: () => _restore(l10n));
        }
        return;
      }
    }

    setState(() => _working = true);
    try {
      final r = await svc.restore(selected.id);
      if (mounted) {
        showAppSnackBar(context, message: l10n.bkRestored(r.inserted + r.updated));
      }
    } catch (e) {
      if (mounted) {
        showAppSnackBar(context,
            message: errorMessageOf(l10n, e), isError: true, retryLabel: l10n.retry, onRetry: () => _restore(l10n));
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  /// 密钥事件口令弹层（备份恢复）。返回 null=取消。
  Future<String?> _askPassphrase(AppLocalizations l10n) async {
    // 2026-09-29 治理批：showPromptForm 统一件（坑档 §二.12）。
    /// 语义微调：空口令点确认=关闭弹层按取消处理（原为按钮无响应不动弹层）
    final v = await showPromptForm(
      context,
      title: l10n.bkNeedKeyTitle,
      narrow: true,
      body: l10n.bkNeedKeyBody,
      fields: [PromptField(reqMark(l10n.e2eePassLabel), obscure: true)],
    );
    final pass = v is List && v.isNotEmpty ? v.first : null;
    return (pass != null && pass.isNotEmpty) ? pass : null;
  }

}
