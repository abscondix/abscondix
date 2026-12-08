/// 反馈页（2026-11-29 mailto 改版，负责人拍板）：反馈走邮件——服务器
/// 故障期间用户依然可反馈（原 POST /feedback 站内通道连同 console 反馈页
/// 一并撤除）。mailto 预填主题与版本/平台信息（供排查），另给「复制
/// 邮箱」兜底（无邮件客户端的设备/受限场景）。
library;

import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/clipboard.dart' show copyToClipboard;
import '../../core/config.dart' show appVersion, blockGap, formGap;
import '../../l10n/app_localizations.dart';

/// 反馈收件地址（服务条款已引用的客服通道）
const kSupportEmail = 'support@abscondix.com';

class FeedbackPage extends StatelessWidget {
  const FeedbackPage({super.key});

  String _platformLabel() => kIsWeb ? 'Web' : defaultTargetPlatform.name;

  Uri _mailto(AppLocalizations l10n, String locale) {
    final body = l10n.fbMailBody(appVersion(), _platformLabel(), locale);
    return Uri(
      scheme: 'mailto',
      path: kSupportEmail,
      query: {
        'subject': l10n.fbMailSubject,
        'body': body,
      }.entries
          .map((e) =>
              '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
          .join('&'),
    );
  }

  Future<void> _openMail(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final uri = _mailto(l10n, Localizations.localeOf(context).languageCode);
    // canLaunchUrl 在 iOS 等平台对 mailto 会误报 false——先直接尝试
    // launch，失败落「复制地址」兜底（url_launcher 已知行为）
    try {
      if (await launchUrl(uri)) return;
    } catch (_) {/* fallthrough */}
    // 无邮件客户端：复制地址兜底（snackbar 由调用方上下文提示）
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.fbTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SizedBox(height: blockGap()),
          const Icon(Icons.mail_outline, size: 48),
          SizedBox(height: formGap()),
          Text(l10n.fbEmailIntro,
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center),
          SizedBox(height: blockGap()),
          Card(
            child: ListTile(
              leading: const Icon(Icons.alternate_email),
              title: const SelectableText(kSupportEmail),
              trailing: IconButton(
                icon: const Icon(Icons.copy),
                tooltip: l10n.fbCopyAddress,
                onPressed: () => copyToClipboard(kSupportEmail,
                    toastMessage: l10n.fbCopied, context: context),
              ),
            ),
          ),
          SizedBox(height: blockGap()),
          FilledButton.icon(
            onPressed: () => _openMail(context),
            icon: const Icon(Icons.open_in_new),
            label: Text(l10n.fbOpenMail),
          ),
          SizedBox(height: formGap()),
          Text(l10n.fbEmailNote,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
