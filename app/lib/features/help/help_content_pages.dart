/// 帮助中心合规内容页（2026-11-21 批）：
/// - 个人信息收集清单（PIPL §17：分组 + 「名称/用途/必要性」三列行）
/// - 第三方信息共享清单 / 免责声明（复用 DocPage 节式）
/// - 系统权限说明（权限 + 用途行式 + 页脚「不请求」声明）
/// 文案一律走 l10n（无硬编码自然语言）。
library;

import 'package:flutter/material.dart';

import '../../core/config.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import 'help_pages.dart' show DocPage;

/// 个人信息收集清单：三组（收集 / 不收集 / 日志），行 = 名称 + 用途 + 必要性。
class DataCollectionPage extends StatelessWidget {
  const DataCollectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.helpDataCollectionTitle)),
      body: ListView(
        padding: EdgeInsets.all(sectionPadding()),
        children: [
          _groupTitle(context, l10n.helpDcCollectGroup),
          _row(context, l10n.helpDcRowEmail, l10n.helpDcRowEmailP,
              l10n.helpDcRequired),
          _row(context, l10n.helpDcRowUsage, l10n.helpDcRowUsageP,
              l10n.helpDcRequired),
          _row(context, l10n.helpDcRowActive, l10n.helpDcRowActiveP,
              l10n.helpDcRequired),
          _row(context, l10n.helpDcRowDevice, l10n.helpDcRowDeviceP,
              l10n.helpDcRequired),
          _row(context, l10n.helpDcRowProfile, l10n.helpDcRowProfileP,
              l10n.helpDcOptional),
          // OCR 质量反馈（2026-12-06 批）：用户主动邮件反馈——附件单据仅用于
          // 改进识别算法（隐私政策「识别质量反馈」节同源）
          _row(context, l10n.helpDcRowOcr, l10n.helpDcRowOcrP,
              l10n.helpDcOptional),
          _groupTitle(context, l10n.helpDcNotCollectGroup),
          _row(context, l10n.helpDcNoContent, l10n.helpDcNoContentP, null),
          _row(context, l10n.helpDcNoContacts, l10n.helpDcNoContactsP, null),
          _row(context, l10n.helpDcNoTrackers, l10n.helpDcNoTrackersP, null),
          _row(context, l10n.helpDcNoBehavior, l10n.helpDcNoBehaviorP, null),
          _groupTitle(context, l10n.helpDcLogsGroup),
          _row(context, l10n.helpDcRowLog, l10n.helpDcRowLogP,
              l10n.helpDcRequired),
          SizedBox(height: blockGap()),
          Text(l10n.helpDcFooter, style: textCaption(context)),
          SizedBox(height: pageBottomPad()),
        ],
      ),
    );
  }

  Widget _groupTitle(BuildContext context, String title) {
    return Padding(
      padding: EdgeInsets.only(top: blockGap(), bottom: fineGap()),
      child: Text(title, style: textSubtitle(context)),
    );
  }

  Widget _row(
    BuildContext context,
    String name,
    String purpose,
    String? status, // null = 「不收集」组（不适用必要性列）
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: fineGap()),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 3, child: Text(name, style: textBody(context))),
          Expanded(
              flex: 5,
              child: Text(purpose, style: textBodySecondary(context))),
          if (status != null) ...[
            SizedBox(width: formGap()),
            Text(status, style: textCaption(context)),
          ],
        ],
      ),
    );
  }
}

/// 第三方信息共享清单：共享两项（邮件通道/支付商）+ 三条「不做」承诺。
class DataSharingPage extends StatelessWidget {
  const DataSharingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DocPage(
      title: l10n.helpDataSharingTitle,
      note: l10n.helpDsIntro,
      sections: [
        (l10n.helpDsMail, l10n.helpDsMailP),
        (l10n.helpDsPay, l10n.helpDsPayP),
        (l10n.helpDsNoSell, l10n.helpDsNoSellP),
        (l10n.helpDsNoAds, l10n.helpDsNoAdsP),
        (l10n.helpDsNoTrain, l10n.helpDsNoTrainP),
      ],
    );
  }
}

/// 系统权限说明：五项权限（名称 + 场景 + 理由）+ 页脚「不请求」声明。
class PermissionsPage extends StatelessWidget {
  const PermissionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.helpPermissionsTitle)),
      body: ListView(
        padding: EdgeInsets.all(sectionPadding()),
        children: [
          _perm(context, l10n.helpPermCamera, l10n.helpPermCameraP),
          _perm(context, l10n.helpPermPhotos, l10n.helpPermPhotosP),
          _perm(context, l10n.helpPermNotif, l10n.helpPermNotifP),
          _perm(context, l10n.helpPermNetwork, l10n.helpPermNetworkP),
          _perm(context, l10n.helpPermBiometric, l10n.helpPermBiometricP),
          SizedBox(height: blockGap()),
          Text(l10n.helpPermFooter, style: textCaption(context)),
          SizedBox(height: pageBottomPad()),
        ],
      ),
    );
  }

  Widget _perm(BuildContext context, String name, String why) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: fineGap()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: textSubtitle(context)),
          SizedBox(height: fineGap()),
          Text(why, style: textBodySecondary(context)),
        ],
      ),
    );
  }
}

/// 免责声明：健康/安全/可用性/用户责任/免责范围 五节。
class DisclaimerPage extends StatelessWidget {
  const DisclaimerPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DocPage(
      title: l10n.helpDisclaimerTitle,
      sections: [
        (l10n.helpDiscHealth, l10n.helpDiscHealthP),
        (l10n.helpDiscSecurity, l10n.helpDiscSecurityP),
        (l10n.helpDiscAvail, l10n.helpDiscAvailP),
        (l10n.helpDiscUser, l10n.helpDiscUserP),
        (l10n.helpDiscScope, l10n.helpDiscScopeP),
      ],
    );
  }
}
