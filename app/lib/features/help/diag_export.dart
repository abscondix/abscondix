/// 诊断日志导出（2026-12-06 上线前置批，负责人五问之四收口）：
/// 确认弹层 → [DiagLogger.collectText] 汇总 → saver 平台统一件
/// （桌面保存框 / Android Downloads / iOS 分享面板 / web 浏览器下载，
/// 复用 core/export/saver.dart，不另起出口）→ ExportLogs 审计留痕
/// （数据出口纪律：一切数据离开本地库的行为留痕）。
///
/// 交付语义：文件由用户主动附加到反馈邮件（support@abscondix.com，
/// feedback_page.dart 同通道）——零自动上传，隐私红线（无第三方统计
/// SDK / 数据不出设备除非用户主动导出）。
library;

import 'dart:typed_data' show Uint8List;
import 'dart:convert' show utf8;

import 'package:flutter/material.dart';

import '../../core/diag_log.dart' show diagLog;
import '../../core/export/saver.dart' show PlatformFileSaver;
import '../../core/ui.dart' show showAppSnackBar;
import '../../l10n/app_localizations.dart';
import '../manage/export_section.dart' show exportAuditDaoProvider;
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> exportDiagLogs(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;
  // 确认弹层：导出前告知内容性质（隐私透明——用户知道给了什么）
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.diagLogTile),
      content: Text(l10n.diagLogIntro),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l10n.diagLogConfirm),
        ),
      ],
    ),
  );
  if (confirmed != true) return;
  final text = await diagLog.collectText();
  if (!context.mounted) return;
  if (text == null) {
    showAppSnackBar(context, message: l10n.diagLogEmpty, isError: true);
    return;
  }
  final stamp = DateTime.now()
      .toUtc()
      .toIso8601String()
      .replaceAll(RegExp(r'[-:T]'), '')
      .substring(0, 14);
  final filename = 'abscondix-diag-$stamp.log';
  final lineCount = '\n'.allMatches(text).length + 1;
  try {
    final result = await PlatformFileSaver()
        .saveBytes(filename, Uint8List.fromList(utf8.encode(text)),
            mime: 'text/plain');
    // 审计留痕（数据出口纪律）：诊断日志虽非用户业务数据，导出行为仍留痕
    try {
      await ref.read(exportAuditDaoProvider).log(
            outletId: 'diag_export',
            domains: const {},
            format: 'log',
            itemCount: lineCount,
            destination: result.method,
          );
    } catch (_) {/* 审计失败不阻断导出交付 */}
    if (!context.mounted) return;
    if (result.method == 'cancelled') return; // 用户取消保存——静默
    // 导出位置反馈（2026-12-06 UX 修复批·用户实锚「导出后不知道文件在哪」）：
    // 按平台保存方式给出可寻址的位置描述
    final where = switch (result.method) {
      'file' => result.path ?? '',
      'shared' => l10n.diagLogWhereShared,
      'browser_download' => l10n.diagLogWhereDownload,
      _ => '',
    };
    showAppSnackBar(context, message: l10n.diagLogDone(where));
  } catch (e) {
    if (!context.mounted) return;
    showAppSnackBar(context, message: l10n.diagLogFailed('$e'), isError: true);
  }
}
