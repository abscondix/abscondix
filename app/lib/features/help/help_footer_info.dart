/// 帮助中心尾行信息（五轮验收：关于页撤——版本/服务器上提此处直接显示，
/// 正常色可读（原灰 build 行看不清实锚+两层关于页冗余）；E2EE 状态不重复
/// 展示（账户组页状态卡已有））。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


import '../../core/config.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../sync/sync_providers.dart' show syncConfigProvider;

class HelpFooterInfo extends ConsumerWidget {
  const HelpFooterInfo({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final server = ref.watch(syncConfigProvider).valueOrNull?.baseUrl ?? '';
    return Padding(
      padding: EdgeInsets.fromLTRB(
          sectionPadding(), formGap(), sectionPadding(), fineGap()),
      child: Column(children: [
        const Divider(),
        SizedBox(height: fineGap()),
        // 七轮：一行一条（原单行折行凌乱实锚）
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${l10n.aboutVersion} ${appVersion()}',
                style: TextStyle(
                    fontSize: fontSizeSm(),
                    color: context.tokens.textSecondary)),
            Text('${l10n.aboutBuild} ${appBuildId()}',
                style: TextStyle(
                    fontSize: fontSizeSm(),
                    color: context.tokens.textSecondary)),
            if (server.isNotEmpty)
              Text('${l10n.aboutServer} $server',
                  style: TextStyle(
                      fontSize: fontSizeSm(),
                      color: context.tokens.textSecondary)),
          ],
        ),
      ]),
    );
  }
}
