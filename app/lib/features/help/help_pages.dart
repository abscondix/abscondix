/// 帮助中心静态页（2026-09-19）：使用文档 / 隐私政策 / 服务器部署指南 / 关于。
/// 文案一律走 l10n（含正文——无硬编码自然语言）。
library;

import 'package:flutter/material.dart';

import '../../core/config.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';

/// 通用文档页：标题 + 若干「小标题 + 正文」段（[note]=页首提示，如草稿声明）。
class DocPage extends StatelessWidget {
  const DocPage({
    super.key,
    required this.title,
    required this.sections,
    this.note,
  });

  final String title;
  final List<(String, String)> sections;
  final String? note;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: EdgeInsets.all(sectionPadding()),
        children: [
          if (note != null) ...[
            Text(note!,
                style: textCaption(context)),
            SizedBox(height: blockGap()),
          ],
          for (final (t, b) in sections) ...[
            Text(t,
                style: TextStyle(
                    fontWeight: FontWeight.w600, fontSize: fontSizeBase())),
            SizedBox(height: fineGap()),
            Text(b, style: TextStyle(fontSize: fontSizeSm(), height: 1.5)),
            SizedBox(height: blockGap()),
          ],
          SizedBox(height: pageBottomPad()),
        ],
      ),
    );
  }
}

class HelpDocsPage extends StatelessWidget {
  const HelpDocsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DocPage(
      title: l10n.helpDocs,
      sections: [
        (l10n.helpDocIntroTitle, l10n.helpDocIntroBody),
        (l10n.helpDocLedgerTitle, l10n.helpDocLedgerBody),
        (l10n.helpDocItemsTitle, l10n.helpDocItemsBody),
        (l10n.helpDocHealthTitle, l10n.helpDocHealthBody),
        (l10n.helpDocScheduleTitle, l10n.helpDocScheduleBody),
        // 重启后提醒说明（2026-10-06 B7-015 真机复查沉淀）：MIUI 等系统拦截
        // 开机自启动→重启后通知/铃声失效——告知事实与解法，是否开由用户定
        (l10n.rebootHintTitle, l10n.rebootHintBody),
        (l10n.helpDocVaultTitle, l10n.helpDocVaultBody),
        (l10n.helpDocAccountsTitle, l10n.helpDocAccountsBody),
        (l10n.helpDocSyncTitle, l10n.helpDocSyncBody),
        // 应急包说明（2026-10-06 验收批迁入）：原空态卡说明文字——页面
        // 双入口合并为单一「新增」后常驻可查于此
        (l10n.kitTitle, l10n.kitIntro),
        (l10n.helpDocFamilyTitle, l10n.helpDocFamilyBody),
        // 2026-11-21 帮助中心补齐批：备份导出 + 订阅配额两节（用户可见
        // 文档域全覆盖——内容与功能现状对齐）
        (l10n.helpDocBackupTitle, l10n.helpDocBackupBody),
        (l10n.helpDocSubTitle, l10n.helpDocSubBody),
      ],
    );
  }
}

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DocPage(
      title: l10n.helpPrivacy,
      // 2026-11-22：草稿标注已移除（隐私政策定稿生效 2026-12-01）
      sections: [
        (l10n.helpPrivIntroTitle, l10n.helpPrivIntroBody),
        (l10n.helpPrivCollectTitle, l10n.helpPrivCollectBody),
        (l10n.helpPrivLocalTitle, l10n.helpPrivLocalBody),
        (l10n.helpPrivCloudTitle, l10n.helpPrivCloudBody),
        (l10n.helpPrivThirdTitle, l10n.helpPrivThirdBody),
        // 识别质量反馈节（2026-12-06 OCR 反馈批）：用户主动邮件反馈场景
        (l10n.helpPrivOcrTitle, l10n.helpPrivOcrBody),
        (l10n.helpPrivRightsTitle, l10n.helpPrivRightsBody),
        (l10n.helpPrivContactTitle, l10n.helpPrivContactBody),
      ],
    );
  }
}

/// 《用户协议》独立全文页（2026-12-06 批）：同意门「用户协议」链接原
/// 错指向个人信息收集清单——文档缺位，上线前补齐。正文为 v1 框架版，
/// 正式商业化前经法律专业审（launch-checklist §5 预算项）。
class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DocPage(
      title: l10n.termsTitle,
      sections: [
        (l10n.termsSec1Title, l10n.termsSec1Body),
        (l10n.termsSec2Title, l10n.termsSec2Body),
        (l10n.termsSec3Title, l10n.termsSec3Body),
        (l10n.termsSec4Title, l10n.termsSec4Body),
        (l10n.termsSec5Title, l10n.termsSec5Body),
        (l10n.termsSec6Title, l10n.termsSec6Body),
        (l10n.termsSec7Title, l10n.termsSec7Body),
        (l10n.termsSec8Title, l10n.termsSec8Body),
      ],
    );
  }
}
