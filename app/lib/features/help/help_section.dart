/// 帮助中心区（2026-09-19）：使用文档 / 检查更新 / 反馈 / 诊断日志 /
/// 隐私政策 / 用户协议 / PIPL 合规页 / 开源许可证。检查更新走公开
/// `GET /app/info`；反馈=mailto 邮件（2026-11-29 改版：服务器故障期间
/// 仍可达——原站内 POST /feedback 已撤）；诊断日志导出（2026-12-06 批：
/// 用户主动导出技术日志随反馈邮件发送）。
library;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import 'dart:io' show Platform;

import '../../core/app_info.dart';
import '../../core/config.dart';
import '../../core/ui.dart';
import '../../core/version.dart';
import '../../l10n/app_localizations.dart';
import '../sync/sync_providers.dart' show syncConfigProvider;
import 'feedback_page.dart';
import 'diag_export.dart' show exportDiagLogs;
import 'help_content_pages.dart';
import 'help_pages.dart';
import 'update_flow.dart';

class HelpSection extends ConsumerWidget {
  const HelpSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    // UI 重构二期批1 收尾（2026-10-17）：散 tile → 一张无头 ManageGroupCard
    // （行间自动分隔线；tile 去 contentPadding 由卡统一）
    return ManageGroupCard(
      showHeader: false,
      children: [
        _tile(
          context,
          Icons.menu_book_outlined,
          l10n.helpDocs,
          () => _push(context, const HelpDocsPage()),
        ),
        _tile(
          context,
          Icons.system_update_alt,
          l10n.helpCheckUpdate,
          // web 端（2026-09-25 拍板）：无 APK 自更新语义，直达最新版下载卡
          () => kIsWeb
              ? downloadLatestApk(context, ref)
              : checkForUpdate(context, ref),
        ),
        // 三轮 D 合并（2026-09-23 项目决策）：安装包直下入口并入「检查更新」
        // ——checkForUpdate 的弹层本就含下载/安装/二维码全链；原直下入口
        // （apkDlTitle tile）删除，downloadLatestApk 保留给深链复用。
        // 2026-09-25 项目决策：web 端不装 APK 无「检查更新」语义——点击直达
        // 最新版下载卡（版本比对/自更新流仅 Android 有意义）
        _tile(
          context,
          Icons.mail_outline,
          l10n.helpFeedback,
          () => _push(context, const FeedbackPage()),
        ),
        // 诊断日志导出（2026-12-06 上线前置批）：反馈邮件的配套排障通道
        // ——用户主动导出技术日志附加到反馈邮件（零自动上报）
        _tile(
          context,
          Icons.bug_report_outlined,
          l10n.diagLogTile,
          () => exportDiagLogs(context, ref),
        ),
        _tile(
          context,
          Icons.privacy_tip_outlined,
          l10n.helpPrivacy,
          () => _push(context, const PrivacyPolicyPage()),
        ),
        // 用户协议独立页（2026-12-06 批）：隐私政策姊妹篇——同意门同款
        _tile(
          context,
          Icons.article_outlined,
          l10n.termsTitle,
          () => _push(context, const TermsPage()),
        ),
        // 2026-11-21 帮助中心补齐：PIPL 合规三页 + 免责声明（顺序 =
        // 隐私政策延伸阅读：收集 → 共享 → 权限 → 免责）
        _tile(
          context,
          Icons.list_alt_outlined,
          l10n.helpDataCollectionTitle,
          () => _push(context, const DataCollectionPage()),
        ),
        _tile(
          context,
          Icons.share_outlined,
          l10n.helpDataSharingTitle,
          () => _push(context, const DataSharingPage()),
        ),
        _tile(
          context,
          Icons.lock_outline,
          l10n.helpPermissionsTitle,
          () => _push(context, const PermissionsPage()),
        ),
        _tile(
          context,
          Icons.gavel_outlined,
          l10n.helpDisclaimerTitle,
          () => _push(context, const DisclaimerPage()),
        ),
        _tile(context, Icons.article_outlined, l10n.helpLicenses, () {
          showLicensePage(
            context: context,
            applicationName: l10n.aboutAppName,
            applicationVersion: appVersion(),
          );
        }),
        // 五轮：关于页撤——版本/服务器信息上提组页尾（HelpFooterInfo）
      ],
    );
  }

  Widget _tile(
    BuildContext context,
    IconData icon,
    String title,
    VoidCallback onTap,
  ) {
    // 批1 收尾：tile 去 contentPadding（帮助中心统一卡内行）
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }
}

/// 安装包直下：跳过版本比对，直接进入下载流程（帮助中心常驻入口；
/// 2026-09-25 起 web 端帮助中心即走本路径——无「检查更新」语义）。
/// 更新检查/下载安装包两入口的服务器地址解析（2026-10-02）。
/// 优先级：用户已配置的同步服务器 > 编译期默认回落（kDefaultUpdateServerBase，
/// 官方发行 APK 构建注入；开源构建恒空=不回落，保持中立）。
/// 双空返回 ''（调用方提示先配置服务器——现状行为）。
String resolveUpdateBase(String configuredBase) {
  final t = configuredBase.trim();
  if (t.isNotEmpty) return configuredBase;
  return kDefaultUpdateServerBase;
}

Future<void> downloadLatestApk(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;
  // iOS 守卫（2026-09-30）：APK 直下通道 iOS 无意义（安全模型禁自装）——
  // 本入口保留给 web 深链与 Android；iOS 误入只提示
  if (!kIsWeb && Platform.isIOS) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.apkDlTitle),
        content: Text(l10n.iosUpdateHint),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.done),
          ),
        ],
      ),
    );
    return;
  }
  // web 端（2026-09-25 二次修正·项目决策）：下载 APK 与账号无关——App 本就
  // 从本站加载，/app/info 与 APK 同源部署，直接用当前站点地址。原生端无
  // 「自身来源」概念，仍读同步配置。
  // 原生端 await future：read-orNull 在 provider 加载窗口内误判「未配置」
  // （web 端 2026-09-25 实锚：已配置账号仍报未配置——竞态非配置缺失）
  final base = kIsWeb
      ? Uri.base.origin
      : resolveUpdateBase((await ref.read(syncConfigProvider.future)).baseUrl);
  if (!context.mounted) return; // await 跨帧后使用 context 前置守卫
  if (base.isEmpty) {
    showAppSnackBar(context, message: l10n.helpUpdateNoServer, isError: true);
    return;
  }
  final info = await fetchAppInfo(base);
  if (!context.mounted) return;
  if (info?.apkUrl == null) {
    showAppSnackBar(
      context,
      message: l10n.helpUpdateFetchFail(base),
      isError: true,
    );
    return;
  }
  if (!context.mounted) return;
  await showUpdateDialog(
    context,
    info: info!,
    currentVersion: appVersion(),
    titleOverride: l10n.apkDlTitle,
  );
}

/// 检查更新：拉 `/app/info` → 与本机版本比对 → 提示（有新版给下载按钮）。
Future<void> checkForUpdate(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;
  final base = resolveUpdateBase(
    (await ref.read(syncConfigProvider.future)).baseUrl,
  );
  if (!context.mounted) return;
  // 未配置守卫（2026-09-26：原直落 fetchAppInfo('') → null → 误报「暂时无法
  // 获取更新信息」——真因是未配置，文案指错方向）
  if (base.trim().isEmpty) {
    showAppSnackBar(context, message: l10n.helpUpdateNoServer, isError: true);
    return;
  }
  showAppSnackBar(context, message: l10n.helpChecking);
  final info = await fetchAppInfo(base);
  if (!context.mounted) return;
  final current = appVersion();
  final latest = info?.appVersion;
  if (info == null) {
    // 拉取失败带 base（2026-09-26：手机实锚「暂时无法获取信息」吞因——
    // 桌面与手机 curl 同站均 200，失败原因应可见可诊断）
    showAppSnackBar(
      context,
      message: l10n.helpUpdateFetchFail(base),
      isError: true,
    );
    return;
  }
  // iOS（2026-09-30 批，按上架形态设计）：iOS 安全模型禁应用内自装——
  // 不进 APK 下载流。有新版→提示（kIOSAppStoreUrl 非空=上架后出「前往
  // App Store 更新」按钮；null=开发期提示连 Mac 重装）；已最新→常规提示
  if (!kIsWeb && Platform.isIOS) {
    final hasNew = latest != null && isNewerVersion(current, latest);
    final storeUrl = kIOSAppStoreUrl;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          hasNew ? l10n.helpUpdateAvailable(latest) : l10n.helpCheckUpdate,
        ),
        content: Text(
          hasNew
              ? l10n.iosUpdateHint
              : l10n.helpUpdateUpToDate(latest ?? current),
        ),
        actions: [
          if (hasNew && storeUrl != null)
            FilledButton(
              onPressed: () {
                launchUrl(
                  Uri.parse(storeUrl),
                  mode: LaunchMode.externalApplication,
                );
                Navigator.pop(ctx);
              },
              child: Text(l10n.iosUpdateGoStore),
            ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.done),
          ),
        ],
      ),
    );
    return;
  }
  if (latest == null) {
    showAppSnackBar(context, message: l10n.helpUpdateNoInfo, isError: true);
    return;
  }
  if (!isNewerVersion(current, latest)) {
    // 四轮项目决策：任何时候都可下载安装包——已最新也进下载弹层
    // （含二维码；换机/修复安装场景不需要第二个入口）
    if (info.apkUrl != null) {
      await showUpdateDialog(
        context,
        info: info,
        currentVersion: current,
        titleOverride: l10n.helpUpdateUpToDate(latest),
      );
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.helpCheckUpdate),
        content: Text(l10n.helpUpdateUpToDate(latest)),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.done),
          ),
        ],
      ),
    );
    return;
  }
  final apk = info.apkUrl;
  if (apk == null) {
    // 有版本号但没配下载地址：只提示
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.helpUpdateAvailable(latest)),
        content: Text(l10n.helpCurrentVersion(current)),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.done),
          ),
        ],
      ),
    );
    return;
  }
  // 应用内自更新（2026-09-20）：下载/校验/安装全流程弹层
  await showUpdateDialog(context, info: info, currentVersion: current);
}
