/// OCR 识别质量反馈（2026-12-06 批·负责人五问之三，mailto 方案已拍板）：
/// 识别全端上（隐私红线「健康数据不出设备」不动）——反馈为**用户主动
/// 行为**：邮件附原单据照片发送至 support@abscondix.com，官方读取仅用于
/// 改进识别算法。远期服务端 AI 识别管道已记 backlog（上线后视情况）。
///
/// 设计：
/// - **首次说明弹层**（meta `ocr_feedback_ack` 记忆）：内容透明——告知
///   邮件与附件将由官方读取、用途限定、发送前可在邮件客户端删除附件
///   （邮件客户端的发送确认本身即最终同意步骤——本层只做知情）；
/// - **不预填识别文本**（隐私最小化：单据文本可能含金额/商家等——是否
///   粘贴由用户决定，正文只带版本/平台排障上下文）；
/// - 与 feedback_page 同通道（mailto），零服务端开发、零自动上传。
library;

import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config.dart' show appVersion;
import '../../l10n/app_localizations.dart';
import '../ledger/providers.dart' show dbProvider;
import 'feedback_page.dart' show kSupportEmail;

/// 发送 OCR 识别质量反馈邮件（入口：OCR 确认层「识别不准？」链接）。
Future<void> sendOcrFeedback(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;
  final db = ref.read(dbProvider);
  // 首次说明弹层（知情——最终发送由邮件客户端确认，附件用户自查自删）
  if (await db.getMeta('ocr_feedback_ack') != '1') {
    if (!context.mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.ocrFbDialogTitle),
        content: Text(l10n.ocrFbDialogBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.ocrFbGo),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await db.setMeta('ocr_feedback_ack', '1');
    } catch (_) {/* meta 写失败不阻断——下次再弹一次说明而已 */}
  }
  final platform = kIsWeb ? 'Web' : defaultTargetPlatform.name;
  final uri = Uri(
    scheme: 'mailto',
    path: kSupportEmail,
    query: {
      'subject': l10n.ocrFbMailSubject,
      'body': l10n.ocrFbMailBody(appVersion(), platform),
    }.entries
        .map((e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
        .join('&'),
  );
  try {
    await launchUrl(uri);
  } catch (_) {
    // canLaunchUrl 对 mailto 误报 false 的已知行为：直接尝试，失败静默
    // （用户可从反馈页复制地址兜底——同 feedback_page 模式）
  }
}
