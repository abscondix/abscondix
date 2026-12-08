/// 更新流程弹层（2026-09-20 应用内自更新批）：
/// 确认下载 → App 内流式下载（进度+SHA256 边下边算）→ 校验 →
/// （需要时引导"允许安装未知应用"）→ 拉起系统安装器。
/// 全程不出 App；Web 端回落浏览器下载（桌面天然如此）。
library;

import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_info.dart';
import '../../core/config.dart';
import '../../core/theme.dart' show DesignTokensX;
import '../../core/version.dart' show isNewerVersion;
import '../../core/ui.dart' show kQrEyeStyle, kQrDataModuleStyle, errorMessageOf;
import '../../core/updater.dart';
import '../../l10n/app_localizations.dart';

Future<void> showUpdateDialog(
  BuildContext context, {
  required AppInfo info,
  required String currentVersion,
  Updater? updater,
  Future<Directory?> Function()? destDirOverride,
  String? titleOverride,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _UpdateDialog(
      info: info,
      currentVersion: currentVersion,
      updater: updater,
      destDirOverride: destDirOverride,
      titleOverride: titleOverride,
    ),
  );
}

enum _Phase { confirm, downloading, verifying, needGrant, ready, error }

class _UpdateDialog extends StatefulWidget {
  const _UpdateDialog({
    required this.info,
    required this.currentVersion,
    this.updater,
    this.destDirOverride,
    this.titleOverride,
  });

  final AppInfo info;
  final String currentVersion;
  final Updater? updater;
  final Future<Directory?> Function()? destDirOverride;

  /// 直下入口（帮助中心→安装包下载）传业务标题——同版直下弹"发现新版本"误导
  final String? titleOverride;

  @override
  State<_UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends State<_UpdateDialog> {
  late final Updater _updater =
      widget.updater ?? Updater();
  _Phase _phase = _Phase.confirm;
  int _received = 0;
  int? _total;
  String? _error;
  File? _apk;
  bool _webLaunched = false;

  AppInfo get _info => widget.info;

  Future<File> _dest() async {
    final dir = await (widget.destDirOverride?.call() ??
        (kIsWeb ? null : getExternalStorageDirectory()));
    if (dir == null) throw UpdaterException('no-storage');
    // 2026-12-06 竞态根治（用户实锚「校验不符反复出现」的根因）：文件名
    // 嵌期望 sha——跨版本绝不复用旧半文件（原固定名 abscondix-latest.apk
    // 残留上版本半包，Range 续传拼接出损坏文件→sha 永不符→报错删临时
    // 文件→用户重开重试「恰好」全新下载才好——二次校验自愈逻辑救不了
    // 拼接损坏 sha）。同 sha 断网续传语义保留（同名续传）。
    final sha = _info.apkSha256;
    final tag = sha == null || sha.length < 8 ? 'noid' : sha.substring(0, 8);
    return File(
        '${dir.path}${Platform.pathSeparator}updates${Platform.pathSeparator}abscondix-$tag.apk');
  }

  Future<void> _openBrowser() async {
    final url = _info.apkUrl;
    if (url == null) return;
    try {
      // 2026-12-06 深审修复：apk_url 来自服务器，出口统一只放行 http/https
      //（防 intent:// 等任意 scheme 经浏览器打开/二维码带出）
      final uri = Uri.parse(url);
      if (uri.scheme != 'http' && uri.scheme != 'https') {
        throw UpdaterException('unsupported scheme: \${uri.scheme}');
      }
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        setState(() {
          _error = l10n.updDownloadFail('$e');
          _phase = _Phase.error;
        });
      }
    }
  }

  Future<void> _startDownload() async {
    final l10n = AppLocalizations.of(context)!;
    final url = _info.apkUrl;
    if (url == null) return;
    // Web：浏览器原生下载即最佳体验（桌面无"安装器"概念）
    if (kIsWeb) {
      setState(() => _webLaunched = true);
      // 2026-12-06 深审修复：apk_url 来自服务器，出口统一只放行 http/https
      //（防 intent:// 等任意 scheme 经浏览器打开/二维码带出）
      final uri = Uri.parse(url);
      if (uri.scheme != 'http' && uri.scheme != 'https') {
        throw UpdaterException(l10n.updDownloadFail(url));
      }
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (mounted) Navigator.pop(context);
      return;
    }
    setState(() => _phase = _Phase.downloading);
    try {
      final dest = await _dest();
      final (file, sha) = await _updater.downloadApk(
        url, dest,
        onProgress: (r, t) {
          if (mounted) setState(() { _received = r; _total = t; });
        },
      );
      setState(() => _phase = _Phase.verifying);
      // SHA256 校验（审查 CR-B7-004：服务器未登记校验值=fail-closed 拒装——
      // 旧行为静默跳过校验，自更新链（可指向任意服务器/明文 http）可被替换安装包）
      var expect = _info.apkSha256;
      if (expect == null) {
        try { file.deleteSync(); } catch (_) {}
        throw UpdaterException(l10n.updNoSha);
      }
      if (expect.toLowerCase() != sha.toLowerCase()) {
        // 2026-12-06 负责人实锚（部署窗口竞态）：弹窗打开时缓存的旧 sha
        // vs 部署刚换的新 APK——首跑「秒完+校验失败」，重开弹窗即正常。
        // 修复：sha 不符先重拉 /app/info——服务器 sha 已换新（与本文件
        // 一致）则放行；仍不符才是真校验失败（走原删除报错路径）。
        // 2026-12-06 网络层深审收口：自愈重拉仅 https 启用——http 场景
        // 重拉可被同源 MITM 投毒自证（假 APK+假 info 同源返回匹配 sha），
        // 削弱 fail-closed；http 部署 sha 不符一律走原失败路径（用户重开
        // 弹窗即重新 fetch，效果等同自愈且不引入可自证的信任降级）。
        if (Uri.parse(url).scheme == 'https') {
          try {
            final fresh = await fetchAppInfo(
                Uri.parse(url).replace(path: '').toString());
            final freshSha = fresh?.apkSha256;
            if (freshSha != null &&
                freshSha.toLowerCase() == sha.toLowerCase()) {
              expect = freshSha; // 部署竞态自愈：文件是新的，缓存是旧的
            }
          } catch (_) {/* 重拉失败=按缓存 sha 走原失败路径 */}
        }
      }
      if (expect!.toLowerCase() != sha.toLowerCase()) {
        try { file.deleteSync(); } catch (_) {}
        throw UpdaterException(l10n.updVerifyFail);
      }
      _apk = file;
      final can = await _updater.canInstall();
      if (!mounted) return;
      setState(() => _phase = can ? _Phase.ready : _Phase.needGrant);
    } on UpdaterException catch (e) {
      if (e.message == 'cancelled') {
        if (mounted) Navigator.pop(context);
        return;
      }
      if (mounted) setState(() { _error = e.message; _phase = _Phase.error; });
    } catch (e) {
      if (mounted) {
        setState(() { _error = l10n.updDownloadFail('$e'); _phase = _Phase.error; });
      }
    }
  }

  Future<void> _install() async {
    final apk = _apk;
    if (apk == null) return;
    try {
      await _updater.install(apk.path);
      // 安装器接管（用户确认后系统会重启 App）——先留在弹层，返回后可重试
    } catch (e) {
      if (mounted) {
        // CR-B7-019：不再 '$e' 原文直显，走统一错误映射
        setState(() {
          _error = errorMessageOf(AppLocalizations.of(context)!, e);
          _phase = _Phase.error;
        });
      }
    }
  }

  Future<void> _openSettings() async {
    await _updater.openInstallSettings();
    if (!mounted) return;
    // 用户从设置返回后重查授权
    final can = await _updater.canInstall();
    if (mounted) setState(() => _phase = can ? _Phase.ready : _Phase.needGrant);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(widget.titleOverride ?? l10n.helpUpdateAvailable(_info.appVersion ?? '')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 2026-10-01 验收后批：恒显「最新版本」——web 直下入口 titleOverride
          // 覆盖标题后，最新版号（原只在标题里）彻底不可见，用户只看到
          // 「当前版本 1.9.44」无从得知安装包是新版还是旧版。
          // 2026-10-07 批②补位：本地（验证构建）≥服务器安装包时改口径为
          // 「安装包版本」+显式说明——原「最新 87 vs 当前 96」并排语义打架
          if (_info.appVersion != null) ...[
            Text(
                isNewerVersion(widget.currentVersion, _info.appVersion!)
                    ? l10n.helpLatestVersion(_info.appVersion!)
                    : l10n.helpApkVersion(_info.appVersion!),
                style: TextStyle(
                    fontSize: fontSizeSm(),
                    fontWeight: FontWeight.w600)),
            if (!isNewerVersion(widget.currentVersion, _info.appVersion!)) ...[
              SizedBox(height: fineGap()),
              Text(l10n.helpLocalNewer,
                  style: TextStyle(
                      fontSize: fontSizeSm(),
                      color: context.tokens.textTertiary)),
            ],
            SizedBox(height: fineGap()),
          ],
          Text(l10n.helpCurrentVersion(widget.currentVersion),
              style: TextStyle(fontSize: fontSizeSm())),
          if (_info.notes != null && _phase == _Phase.confirm) ...[
            SizedBox(height: formGap()),
            Text(l10n.helpUpdateNotes,
                style: const TextStyle(fontWeight: FontWeight.w600)),
            SizedBox(height: fineGap()),
            Text(_info.notes!, style: TextStyle(fontSize: fontSizeSm())),
          ],
          // 二维码（2026-09-20 下载口批，显隐反转修复）：**桌面出示→手机扫码**
          // 是主用途，web 端必须显示（原 !kIsWeb 写反实锚）；手机端扫不了自己
          // 屏幕，但显示无害且预期一致——「开始下载」走应用内自更新全链
          if (_phase == _Phase.confirm) ...[
            SizedBox(height: formGap()),
            Center(
              child: Column(children: [
                // 固定尺寸盒断 intrinsic 链（AlertDialog 内容走 intrinsic 测量，
                // QrImageView 内部 LayoutBuilder 不支持——widget 测试实锚）
                SizedBox(
                  width: updateQrSize(),
                  height: updateQrSize(),
                  child: QrImageView(
                    data: () {
                      final u = _info.apkUrl ?? '';
                      final parsed = Uri.tryParse(u);
                      return (parsed != null &&
                              (parsed.scheme == 'http' ||
                                  parsed.scheme == 'https'))
                          ? u
                          : '';
                    }(),
                    backgroundColor: Colors.white,
                    eyeStyle: kQrEyeStyle,
                    dataModuleStyle: kQrDataModuleStyle,
                  ),
                ),
                SizedBox(height: fineGap()),
                Text(l10n.apkDlQrHint,
                    style: TextStyle(
                        fontSize: fontSizeXs(),
                        color: Theme.of(context).colorScheme.onSurfaceVariant)),
              ]),
            ),
          ],
          if (_phase == _Phase.downloading) ...[
            SizedBox(height: formGap()),
            LinearProgressIndicator(
              value: (_total ?? 0) > 0 ? _received / _total! : null,
            ),
            SizedBox(height: fineGap()),
            Text(
              '${l10n.updDownloading}  '
              '${(_received / bytesPerMiB()).toStringAsFixed(1)}'
              '${_total != null && _total! > 0 ? ' / ${(_total! / bytesPerMiB()).toStringAsFixed(1)}' : ''} MB',
              style: TextStyle(fontSize: fontSizeXs()),
            ),
          ],
          if (_phase == _Phase.verifying)
            Padding(
              padding: EdgeInsets.only(top: formGap()),
              child: Text(l10n.updVerifying,
                  style: TextStyle(fontSize: fontSizeSm())),
            ),
          if (_phase == _Phase.needGrant) ...[
            SizedBox(height: formGap()),
            Text(l10n.updNeedGrant,
                style: TextStyle(
                    fontSize: fontSizeSm(),
                    color: Theme.of(context).colorScheme.error)),
          ],
          if (_phase == _Phase.ready)
            Padding(
              padding: EdgeInsets.only(top: formGap()),
              child: Text(l10n.updReady,
                  style: TextStyle(fontSize: fontSizeSm())),
            ),
          if (_phase == _Phase.error && _error != null) ...[
            SizedBox(height: formGap()),
            Text(_error!,
                style: TextStyle(
                    fontSize: fontSizeSm(),
                    color: Theme.of(context).colorScheme.error)),
          ],
          if (_webLaunched)
            Padding(
              padding: EdgeInsets.only(top: formGap()),
              child: Text(l10n.updWebHint,
                  style: TextStyle(fontSize: fontSizeSm())),
            ),
        ],
      ),
      actions: [
        if (_phase == _Phase.confirm)
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.updLater),
          ),
        if (_phase == _Phase.confirm)
          FilledButton.icon(
            onPressed: _startDownload,
            icon: const Icon(Icons.download),
            label: Text(l10n.updStart),
          ),
        if (_phase == _Phase.downloading)
          TextButton(
            onPressed: () {
              _updater.cancel();
              Navigator.pop(context);
            },
            child: Text(l10n.updCancelDl),
          ),
        if (_phase == _Phase.needGrant)
          FilledButton.icon(
            onPressed: _openSettings,
            icon: const Icon(Icons.settings_outlined),
            label: Text(l10n.updGoSettings),
          ),
        if (_phase == _Phase.ready)
          FilledButton.icon(
            onPressed: _install,
            icon: const Icon(Icons.install_mobile),
            label: Text(l10n.updInstall),
          ),
        if (_phase == _Phase.error && _info.apkUrl != null)
          TextButton.icon(
            onPressed: _openBrowser,
            icon: const Icon(Icons.open_in_browser),
            label: Text(l10n.updBrowserDownload),
          ),
        if (_phase == _Phase.error)
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.admOk),
          ),
      ],
    );
  }
}
