/// 「账号」区（2026-09-21 管理 IA 大整顿批，项目决策结构）：
/// 状态卡（服务器/用户/同步/E2EE/档位/配额 六行只读）→ 账号管理（8 动作+
/// E2EE 启用兜底）→ 会员配额（恢复购买/自设配额）。
/// 立即同步/锁定为管理页顶部常驻按钮（manage_page 根，不在本区）。
library;

import 'dart:async' show unawaited;
import 'package:qr_flutter/qr_flutter.dart';
import 'dart:typed_data' show Uint8List;

import '../sync/meta_keys.dart' show kMetaDeviceSessionized;
import 'devices_sheet.dart' show showDevicesSheet;
import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config.dart';
import '../../core/clipboard.dart';
import '../../core/app_info.dart';
import '../../core/avatar.dart' show AvatarPicker;
import '../../core/theme.dart';
import '../../core/time.dart';
import '../../core/ui.dart';
import '../../l10n/app_localizations.dart';
import '../ledger/providers.dart' show dbProvider;
import '../sync/account_actions.dart';
import '../sync/meta_keys.dart'
    show kMetaE2eeBadCipherIgnored, kMetaUserId;
import '../sync/profile_service.dart'
    show UserProfile, avatarDataUrlOf, myUserProfileProvider, saveMyProfile;
import '../sync/sync_providers.dart';
import '../sync/e2ee_section.dart'
    show
        showE2eeChangePass,
        showE2eeEnable,
        showE2eeRecoveryCode,
        showE2eeResume;
import '../sync/device_config.dart'
    show DeviceConfigPayload, DevicePairPayload, isAbscondixConfig;

class AccountSection extends ConsumerStatefulWidget {
  const AccountSection({super.key, this.httpClient});

  /// whoami 探测客户端（测试注入；生产 null → 平台默认）
  final http.Client? httpClient;

  @override
  ConsumerState<AccountSection> createState() => _AccountSectionState();
}

class _AccountSectionState extends ConsumerState<AccountSection> {
  String? _loadedKey; // 已应用的配置键（url+token）——变化才刷新展示/whoami
  String? _savedUrl;
  String? _savedToken;
  String? _whoami;

  /// 当前用户标识（M1：/whoami 展示 token 归属；旧 server 404 → '—' 容错降级）
  /// 账号体系批（2026-10-16）：whoami 只回 user_id；昵称显示拼本地密文 profile
  Future<void> _fetchWhoami(String url, String token) async {
    if (url.isEmpty || token.isEmpty) {
      // CR-B2-017：build 期可能同步走到这里——仅在实际有旧值时才 setState
      // （首建 _whoami 已为 null，空转返回；不再触发 build 内 markNeedsBuild）
      if (mounted && _whoami != null) setState(() => _whoami = null);
      return;
    }
    final owned = widget.httpClient == null;
    final c = widget.httpClient ?? http.Client();
    final db = ref.read(dbProvider);
    try {
      // 2026-10-20：本机账号标识先兜底显示（web 曾出现「昵称(-)」——
      // whoami 失败时不要把已知 user_id 也吞成 -）。
      final cached = await db.getMeta(kMetaUserId);
      if (cached != null && cached.isNotEmpty && mounted && _whoami == null) {
        setState(() => _whoami = cached);
      }
      // 账号体系批：whoami 只回 user_id（fetchMyUserId 统一件）
      final rawId = await fetchMyUserId(url, token, client: c);
      if (rawId != null) await db.setMeta(kMetaUserId, rawId);
      final id = rawId ?? (cached?.isNotEmpty == true ? cached! : '—');
      if (!mounted) return;
      // 昵称来自本地密文 profile（管理员不可见——账号体系批）
      final p = await ref.read(myUserProfileProvider.future);
      if (!mounted) return;
      final name = p.name.trim();
      setState(() => _whoami = name.isEmpty || name == id ? id : '$name ($id)');
    } catch (_) {
      final cached = await db.getMeta(kMetaUserId);
      if (mounted) {
        setState(() => _whoami = (cached?.isNotEmpty == true) ? cached : '—');
      }
    } finally {
      if (owned) c.close();
    }
  }

  /// 应用新配置（按键值幂等）：[notify] 用 setState（listen 回调/build 后调用）；
  /// false=build 内首帧直接赋值（不触碰 markNeedsBuild；审查 CR-B2-017）。
  void _applyConfig(String url, String token, {required bool notify}) {
    final key = '$url\n$token';
    if (_loadedKey == key) return;
    _loadedKey = key;
    if (notify && mounted) {
      setState(() {
        _savedUrl = url;
        _savedToken = token;
      });
    } else {
      _savedUrl = url;
      _savedToken = token;
    }
    _fetchWhoami(url, token);
    // 设备会话化迁移（2026-10-27）：旧主 token 设备首次打开账号页时
    // 静默换取本设备独立会话 token（失败静默——主 token 路径继续）
    unawaited(_maybeAdoptDeviceSession(url, token));
  }

  Future<void> _maybeAdoptDeviceSession(String url, String token) async {
    try {
      final db = ref.read(dbProvider);
      // 标记=当前 token 指纹才跳过（2026-10-28：旧值 '1'/旧 token 指纹
      // 一律重试 adopt——备份恢复/换 token 后不得误判已设备化）
      if (await db.getMeta(kMetaDeviceSessionized) == tokenFingerprint(token)) {
        return;
      }
      if (!mounted) return; // await 后 context 使用守卫
      final c = ProviderScope.containerOf(context, listen: false);
      await adoptDeviceSession(c, client: widget.httpClient);
    } catch (_) {/* 静默：网络/旧 server */}
  }

  /// 件⑥→账号体系批（2026-10-16 验收修订）：资料编辑——本地密文 profile
  /// 数据源（昵称+头像；保存=本地 user_prefs+全部组 enc_profile 同步）。
  /// 形态=FormSheet 底部弹层（键盘避让+字段滚动+动作区常驻——键盘遮挡
  /// 交互实锚修订：AlertDialog 上推形态对含头像选择器的高弹层不可用）
  Future<void> _showProfileEditor(BuildContext context) async {
    final url = _savedUrl ?? '';
    final token = _savedToken ?? '';
    if (url.isEmpty || token.isEmpty) return;
    final p = await ref.read(myUserProfileProvider.future);
    if (!context.mounted) return;
    //（2026-11-12 全屏铺开批⑧：资料编辑表单全屏）
    final l10n = AppLocalizations.of(context)!;
    final guard = FormCloseGuard();
    await showFormSheet<void>(
      context: context,
      fullscreen: true,
      fullscreenTitle: l10n.accProfileEntry,
      onWillClose: guard.intercept,
      builder: (_) => _ProfileEditSheet(initial: p, closeGuard: guard),
    );
    // 保存后即时刷新身份显示（验收实锚：曾需退出管理重进才见新昵称）
    if (mounted) {
      _fetchWhoami(_savedUrl ?? '', _savedToken ?? '');
    }
  }

  /// 资料修复（2026-10-20 实锚）：Web/C 显示旧资料、下行 0——只删本机
  /// profile 行（不生成墓碑），下一次全量 pull 用服务器新资料覆盖。

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final config = ref.watch(syncConfigProvider);
    final syncState = ref.watch(syncNotifierProvider);
    // 审查 CR-B2-017：配置变更反应改用 ref.listen（回调在 build 后触发）——
    // 旧实现在 build 内 [whenData] 直调 `_fetchWhoami`（空配置分支同步
    // setState=build 期副作用，脆弱依赖框架容错）。首帧初始值仍走幂等应用
    // （只赋值字段、不 setState）。
    ref.listen(syncConfigProvider, (prev, next) {
      final c = next.valueOrNull;
      if (c != null) _applyConfig(c.baseUrl, c.token, notify: true);
    });
    final cfg0 = config.valueOrNull;
    if (cfg0 != null) _applyConfig(cfg0.baseUrl, cfg0.token, notify: false);
    final hasAccount = (_savedToken ?? '').isNotEmpty;
    final e2eeOn = ref.watch(e2eeOnProvider).valueOrNull;
    final hasRecovery =
        ref.watch(recoveryEnvelopeStatusProvider).valueOrNull ?? false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // UI 重构二期批1 收尾（2026-10-17）：三块卡化——状态/管理块头
        // 收敛为 ManageGroupCard 卡头（ManageSectionHeader 退役）；危险区
        // 无头单卡保持隔离语义
        Padding(
          padding: EdgeInsets.only(top: rowGap()),
          child: ManageGroupCard(
            title: l10n.accStatusTitle,
            children: [
              Padding(
                padding: EdgeInsets.all(tightGap() + 2),
                child: _statusRows(context, l10n, syncState),
              ),
            ],
          ),
        ),
        _e2eeMismatchCard(context),
        _recoveryPromptCard(context),
        Padding(
          padding: EdgeInsets.only(top: tightGap()),
          child: ManageGroupCard(
            title: l10n.accAccountManage,
            children: [
              if (!hasAccount) ...[
                // ---- 未登录：只有两个入口 ----
                AppListTile(
                  icon: Icons.person_add_alt,
                  title: l10n.accRegister,
                  onTap: () => showRegisterAccountDialog(
                    context,
                    prefillUrl: _savedUrl ?? webDefaultServerUrl(),
                  ),
                ),
                if (!kIsWeb)
                  AppListTile(
                    icon: Icons.qr_code_scanner,
                    title: l10n.accScanLogin,
                    onTap: _scanConfigQr,
                  ),
                AppListTile(
                  icon: Icons.phonelink,
                  title: l10n.accPairLoginWeb,
                  onTap: () => showPairLoginDialog(context),
                ),
                AppListTile(
                  icon: Icons.mark_email_read_outlined,
                  title: l10n.accEmailLoginTitle,
                  onTap: () => showRecoverTokenDialog(
                    context,
                    prefillUrl: _savedUrl ?? webDefaultServerUrl(),
                  ),
                ),
              ] else ...[
                // ---- 已登录：资料 + 安全 + 设备 + 退出 ----
                AppListTile(
                  icon: Icons.badge_outlined,
                  title: l10n.accProfileEntry,
                  onTap: () => _showProfileEditor(context),
                ),
                // 添加新设备（2026-10-30 拍板：从设备页拎出——生成配对码
                // 给其他设备登录，是账号级操作而非设备管理子功能）
                AppListTile(
                  icon: Icons.phonelink_setup,
                  title: l10n.accAddDevice,
                  onTap: () => _showPairCodeDialog(context),
                ),
                // 我的设备（2026-10-30 拍板：纯列表+吊销其他设备——
                // 配对码生成已独立为「添加新设备」按钮）
                AppListTile(
                  icon: Icons.devices_other,
                  title: l10n.devicesTitle,
                  onTap: () => showDevicesSheet(context),
                ),
                AppListTile(
                  icon: Icons.password_outlined,
                  title: l10n.e2eeChangePassBtn,
                  onTap: () => showE2eeChangePass(context, ref),
                ),
                if (e2eeOn == true)
                  AppListTile(
                    icon: Icons.restore_outlined,
                    title: l10n.accRecoveryEntry,
                    subtitle: Text(
                      hasRecovery
                          ? l10n.accRecoveryOnHint
                          : l10n.accRecoveryOff,
                    ),
                    onTap: () => showE2eeRecoveryCode(context, ref),
                  ),
                // 退出登录（2026-10-30 拍板：清本机数据=危险操作，红色+二次确认
                // 在 signOutDevice 流程内已有——此处只加红色视觉）
                AppListTile(
                  icon: Icons.logout,
                  iconColor: context.tokens.dangerBright,
                  title: l10n.signOutTitle,
                  titleStyle:
                      TextStyle(color: context.tokens.dangerBright),
                  onTap: () => signOutDevice(context),
                ),
                AppListTile(
                  icon: Icons.person_off_outlined,
                  iconColor: context.tokens.dangerBright,
                  title: l10n.accDelete,
                  titleStyle:
                      TextStyle(color: context.tokens.dangerBright),
                  onTap: () => showDeleteAccountDialog(context),
                ),
              ],
            ],
          ),
        ),
        // 注销（2026-10-30 拍板：并入同一卡内——独立无头卡看着像多余的绿框）
        _e2eeEnableFallback(context, hasAccount),
        // 2026-12-07 IA 批②修订：自动锁定已移「安全与行为」组
        //（负责人实锚「账户下冗余」——首次替换锚格式差漏改）
      ],
    );
  }

  /// 添加新设备（2026-10-30：从设备页拎出——展示配对码+二维码+有效期）
  ///
  /// ignore: use_build_context_synchronously
  Future<void> _showPairCodeDialog(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final c = ProviderScope.containerOf(context, listen: false);
    final db = c.read(dbProvider);
    final url = (await db.getMeta('sync_base_url') ?? '').trim();
    final token = await c.read(tokenStoreProvider).read() ?? '';
    if (url.isEmpty || token.isEmpty) {
      // ignore: use_build_context_synchronously
      if (mounted) showAppSnackBar(context, message: l10n.cfgQrNeedSaved, isError: true);
      return;
    }
    try {
      final j = await requestPairCode(url, token);
      if (!mounted) return;
      // ignore: use_build_context_synchronously
      final code = '${j['code'] ?? ''}';
      final expiresAt = '${j['expires_at'] ?? ''}';
      if (code.isEmpty || !mounted) return;
      final exp = DateTime.tryParse(expiresAt);
      final payload = DevicePairPayload(base: url, code: code).encode();
      if (!mounted) return;
      // ignore: use_build_context_synchronously
      await showKeyboardSafeDialog<void>(
        // ignore: use_build_context_synchronously
        context: context,
        builder: (dctx) => AlertDialog(
          title: Text(AppLocalizations.of(dctx)!.accAddDevice),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 二维码
                QrImageView(
                  data: payload,
                  size: dialogQrSize(),
                  // 2026-11-21 修复：暗色主题下二维码背景变暗→手机扫不到。
                  // 强制白底黑码（QR 码需要高对比度才能被扫描）。
                  backgroundColor: Colors.white,
                  eyeStyle: kQrEyeStyle,
                  dataModuleStyle: kQrDataModuleStyle,
                ),
                SizedBox(height: formGap()),
                // 配对码（大号等宽）
                SelectableText(
                  code,
                  style: Theme.of(dctx).textTheme.headlineLarge?.copyWith(
                      fontFamily: 'monospace', letterSpacing: 4),
                ),
                if (exp != null) ...[
                  SizedBox(height: fineGap()),
                  Text(
                    '${l10n.devicesPairCodeExpires} ${_fmtTime(exp)}',
                    style: textCaption(dctx),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton.icon(
              onPressed: () async {
                await copyToClipboard(code, sensitive: true);
                if (dctx.mounted) {
                  showAppSnackBar(dctx, message: l10n.admCopy);
                }
              },
              icon: const Icon(Icons.copy),
              label: Text(l10n.admCopy),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dctx),
              child: Text(l10n.admOk),
            ),
          ],
        ),
      );
    } catch (e) {
      if (context.mounted) {
        showAppSnackBar(context,
            message: errorMessageOf(AppLocalizations.of(context)!, e),
            isError: true);
      }
    }
  }

  String _fmtTime(DateTime t) {
    // 统一时区函数（2026-10-30）：传入 UTC → 转设备本地时区显示
    return fmtLocalTime(t.toUtc().toIso8601String(), withTz: true);
  }

  /// 六行只读状态（2026-09-21 项目决策：状态一处看全；批1 收尾改卡内
  /// 内容——外层间距由 ManageGroupCard 统一，方法名 _statusCard→_statusRows）
  Widget _statusRows(
    BuildContext context,
    AppLocalizations l10n,
    SyncUiState syncState,
  ) {
    final e2eeOn = ref.watch(e2eeOnProvider).valueOrNull;
    final badCipher = ref.watch(e2eeBadCipherProvider).valueOrNull ?? 0;
    final hasRecovery =
        ref.watch(recoveryEnvelopeStatusProvider).valueOrNull ?? false;
    Widget row(
      String label,
      String value, {
      IconData? icon,
      Color? valueColor,
    }) {
      return Padding(
        padding: EdgeInsets.only(bottom: formGap()),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: accountStatusLabelWidth(),
              child: Text(label, style: textCaption(context)),
            ),
            Expanded(
              child: Text(
                value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: fontSizeSm(),
                  color: valueColor ?? context.tokens.textTertiary,
                  fontWeight: valueColor == null ? null : FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        row(
          l10n.accStatusServer,
          // 2026-12-08 正式域名定稿：服务器行显示解析后的目标（原生=官方
          // 默认/web=origin）——「未配置」语义退役到同步行（账号未配=
          // syncNotConfigured，见 statusLineOf）
          (_savedUrl ?? '').isEmpty ? webDefaultServerUrl() : _savedUrl!,
        ),
        row(l10n.accStatusUser, _whoami ?? '—'),
        row(l10n.accStatusSync, statusLineOf(l10n, syncState)),
        row(
          l10n.accStatusE2ee,
          e2eeOn == null
              ? '—'
              : (e2eeOn
                    ? (badCipher > 0 ? l10n.accE2eeMismatch : l10n.aboutE2eeOn)
                    : l10n.aboutE2eeOff),
          valueColor: e2eeOn == true && badCipher > 0
              ? context.tokens.dangerBright
              : null,
        ),
        row(
          l10n.accRecoveryStatus,
          e2eeOn != true
              ? '—'
              : (hasRecovery ? l10n.accRecoveryOn : l10n.accRecoveryOff),
          valueColor: e2eeOn == true && !hasRecovery
              ? context.tokens.warning
              : null,
        ),
        // 2026-12-07 负责人验收批：档位/有效期/用量三行删除——与
        // 「会员与配额」重复显示（实锚「同样内容显示两遍」）+ 本卡读
        // 本地快照与会员配额的服务端快照不一致（实锚：改体验档+50GB
        // 后本卡仍「免费版」）。档位信息归会员与配额单一事实源。
      ],
    );
  }

  /// 恢复码未生成提示（2026-10-20 恢复码批）：E2EE 已启用但无本机恢复信封
  /// 时显示；可跳过（不弹强制模态，不阻断同步）。
  Widget _recoveryPromptCard(BuildContext context) {
    final e2eeOn = ref.watch(e2eeOnProvider).valueOrNull;
    final hasRecovery =
        ref.watch(recoveryEnvelopeStatusProvider).valueOrNull ?? false;
    if (e2eeOn != true || hasRecovery) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.only(top: tightGap()),
      child: ManageGroupCard(
        children: [
          AppListTile(
            icon: Icons.restore_outlined,
            title: l10n.accRecoveryGenerate,
            subtitle: Text(l10n.accRecoveryOffHint),
            onTap: () => showE2eeRecoveryCode(context, ref),
          ),
        ],
      ),
    );
  }

  /// 密钥不匹配警示卡（2026-09-24 多设备同步事故）：badCipher>0 时红显——
  /// 本机密钥读不了服务器部分数据。两动作（2026-10-06 验收批改版）：
  /// ① 输入主口令解锁（新设备/他机改口令的标准修复）；
  /// ② 忽略旧数据（换钥前残留——任何口令都解不开，隐藏红幅；计数再涨重现）。
  Widget _e2eeMismatchCard(BuildContext context) {
    final bad = ref.watch(e2eeBadCipherProvider).valueOrNull ?? 0;
    final ignored = ref.watch(e2eeBadCipherIgnoredProvider).valueOrNull ?? 0;
    if (bad <= 0 || bad <= ignored) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        sectionPadding(),
        formGap(),
        sectionPadding(),
        0,
      ),
      child: Container(
        padding: EdgeInsets.all(sectionPadding()),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(radiusCard()),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.key_off_outlined,
                  size: fontSizeTitle(),
                  color: scheme.onErrorContainer,
                ),
                SizedBox(width: fineGap()),
                Text(
                  l10n.accE2eeMismatch,
                  style: TextStyle(
                    fontSize: fontSizeSm(),
                    fontWeight: FontWeight.w600,
                    color: scheme.onErrorContainer,
                  ),
                ),
              ],
            ),
            SizedBox(height: fineGap()),
            Text(
              l10n.accE2eeMismatchHint(bad.toString()),
              style: TextStyle(
                fontSize: fontSizeSm(),
                color: scheme.onErrorContainer,
              ),
            ),
            SizedBox(height: formGap()),
            Wrap(
              spacing: formGap(),
              runSpacing: fineGap(),
              children: [
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: scheme.error,
                    foregroundColor: scheme.onError,
                  ),
                  onPressed: () => showE2eeResume(context, ref),
                  icon: const Icon(Icons.enhanced_encryption_outlined),
                  label: Text(l10n.accE2eeRecoverBtn),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: scheme.onErrorContainer,
                  ),
                  onPressed: () async {
                    await ref
                        .read(dbProvider)
                        .setMeta(kMetaE2eeBadCipherIgnored, bad.toString());
                    ref.invalidate(e2eeBadCipherIgnoredProvider);
                  },
                  icon: const Icon(Icons.visibility_off_outlined),
                  label: Text(l10n.accE2eeIgnoreBtn),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// E2EE 启用兜底（仅异常态可见；正常流程注册/更换自动启用）
  Widget _e2eeEnableFallback(BuildContext context, bool hasAccount) {
    if (!hasAccount) return const SizedBox.shrink();
    final enabled = ref.watch(e2eeOnProvider).valueOrNull;
    if (enabled == null || enabled) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        sectionPadding(),
        formGap(),
        sectionPadding(),
        0,
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Wrap(
          spacing: formGap(),
          runSpacing: fineGap(),
          children: [
            OutlinedButton.icon(
              onPressed: () => showE2eeEnable(context, ref),
              icon: const Icon(Icons.enhanced_encryption_outlined),
              label: Text(l10n.e2eeEnableBtn),
            ),
            // 恢复密钥（2026-09-24）：账号在服务器已有信封（如换新设备/他机
            // 已启用）时 enable 必被拒——必须走口令解锁恢复，否则半残态死循环
            OutlinedButton.icon(
              onPressed: () => showE2eeResume(context, ref),
              icon: const Icon(Icons.vpn_key_outlined),
              label: Text(l10n.accE2eeRecoverBtn),
            ),
          ],
        ),
      ),
    );
  }


  /// 生成配置二维码（地址+令牌近场迁移；登录态才有意义）。
  /// 七轮守门：E2EE 未启用=信封未上服务器 → 新设备扫码必然报「无密钥信封」
  /// ——半残态不给码。**判定直读 db meta 真源**（2026-09-24 实锚：读缓存的
  /// e2eeOnProvider 会被注册流的过期 false 骗过——真源启用却假性拦截）

  /// 直达本 App 的系统设置页（iOS app-settings: scheme）——网络权限
  /// （无线数据/本地网络）入口在此页。2026-12-05 用户实锚：iOS 首装后
  /// 网络权限弹窗可能在扫码场景不展示而请求被直接拒绝，错误提示里给
  /// 此快捷入口让用户一步自查。
  static Future<void> _openAppSettingsForNetwork() async {
    final uri = Uri.parse('app-settings:');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      }
    } catch (_) {
      // 打不开（模拟器/极少数系统态）——静默：错误文案已含设置路径指引
    }
  }

  /// 扫码登录（原「扫码导入配置」已并：任何 abscondix-config 码=URL+令牌，
  /// 预填更换账号弹窗补主口令即入——2026-09-21 项目决策去重）
  Future<void> _scanConfigQr() async {    final l10n = AppLocalizations.of(context)!;
    final raw = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const _ConfigScannerPage()),
    );
    if (raw == null) return;
    // v2（2026-10-28 起）：配对码——先 claim 换本设备独立会话 token
    final pair = DevicePairPayload.decode(raw);
    if (pair != null) {
      String token;
      try {
        final j = await claimPairCode(pair.base, pair.code,
            label: deviceLabel());
        token = '${j['token'] ?? ''}';
        if (token.isEmpty) {
          if (mounted) {
            showAppSnackBar(context, message: l10n.cfgQrInvalid, isError: true);
          }
          return;
        }
      } catch (e) {
        // 2026-12-04 扫码登录批：原文直显 '$e'（Exception: 网络错误（服务器
        // 不可达）……实锚）→ 统一错误映射（CR-B7-019 同款收口）
        if (mounted) {
          // 2026-12-05 用户实锚（iOS 网络权限墙）：扫码路径触发首个网络请求
          // 时系统「无线数据/本地网络」权限弹窗不展示、请求被直接拒绝（换
          // 入口触发才弹窗）——弹窗时机是系统行为无法控制，但网络不可达时
          // 给「去开启」直达本 App 设置页（无线数据/本地网络在此），用户
          // 自查一步到位（app-settings: 仅 iOS 有效）
          final l10n = AppLocalizations.of(context)!;
          final goSettings = e is NetworkUnreachableException &&
              !kIsWeb &&
              defaultTargetPlatform == TargetPlatform.iOS;
          // ignore: use_build_context_synchronously
          showAppSnackBar(context,
              message: errorMessageOf(l10n, e),
              isError: true,
              retryLabel: goSettings ? l10n.updGoSettings : null,
              onRetry: goSettings
                  ? () => _openAppSettingsForNetwork()
                  : null);
        }
        return;
      }
      if (!mounted) return;
      showAppSnackBar(context, message: l10n.cfgQrImported);
      await showScanLoginDialog(context, url: pair.base, token: token);
      return;
    }
    // v1 兼容（旧码携带 token——不复用为长期凭据：提示升级用法）
    final payload = DeviceConfigPayload.decode(raw);
    if (payload == null) {
      if (mounted) {
        showAppSnackBar(context, message: l10n.cfgQrInvalid, isError: true);
      }
      return;
    }
    if (mounted) {
      showAppSnackBar(context, message: l10n.cfgQrLegacyHint);
      await showSwitchAccountDialog(
        context,
        prefillUrl: payload.base,
        prefillToken: payload.token,
      );
    }
  }
}

/// E2EE 启用状态已迁 sync_providers（e2eeOnProvider/lockAvailableProvider
/// ——2026-09-24：e2ee_section 恢复入口需失效，原位置循环引用）。

/// 配置扫码页（移动端）：识别到配置码即返回内容（abscondix-config:v1:...）。
class _ConfigScannerPage extends StatefulWidget {
  const _ConfigScannerPage();

  @override
  State<_ConfigScannerPage> createState() => _ConfigScannerPageState();
}

class _ConfigScannerPageState extends State<_ConfigScannerPage> {
  final MobileScannerController _controller = MobileScannerController();
  bool _done = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.accScanLogin)),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            errorBuilder: (ctx, err) => Center(
              child: Padding(
                padding: EdgeInsets.all(sectionPadding()),
                child: Text(
                  l10n.scanCameraFailed(
                    '${err.errorCode.name} ${err.errorDetails ?? ''}'.trim(),
                  ),
                  style: TextStyle(
                    fontSize: fontSizeSm(),
                    color: Theme.of(ctx).colorScheme.error,
                  ),
                ),
              ),
            ),
            onDetect: (capture) {
              if (_done) return;
              for (final bar in capture.barcodes) {
                final raw = bar.rawValue;
                // v1/v2 均接受（2026-10-28：原来只认 v1 → v2 配对码
                // 扫到被忽略=「像没二维码」实锚；前缀分流交给 decode）
                if (raw != null && isAbscondixConfig(raw)) {
                  _done = true;
                  Navigator.of(context).pop(raw);
                  return;
                }
              }
            },
          ),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.all(sectionPadding()),
              child: Text(
                l10n.cfgQrScanHint,
                style: TextStyle(
                  fontSize: fontSizeSm(),
                  color: Theme.of(context).colorScheme.onInverseSurface,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 同步状态行（公开共用：状态卡与管理页顶部按钮共用）
String statusLineOf(AppLocalizations l10n, SyncUiState s) {
  final t = s.lastAttemptIso == null
      ? ''
      : '（${localDateTimeLabelOf(s.lastAttemptIso!, year: false)}）';
  final msg = switch (s.messageCode) {
    null => l10n.syncNever,
    'syncing' => l10n.syncSyncing,
    'notConfigured' => l10n.syncNotConfigured,
    'ok' => l10n.syncOk(s.pushed.toString(), s.pulled.toString()),
    'e2eeKeyMissing' => l10n.syncE2eeKeyMissing,
    // 锁定态（自动锁/冷启动）：正常，解锁即恢复同步（2026-10-28 实锚）
    'locked' => l10n.syncLocked,
    'plaintextDisabled' => l10n.syncPlaintextDisabled,
    // （'sealed' 封存态已随 2026-11-05 ⑭ 档位废除退役——server 不再返回）
    // 网络不可达（2026-12-08 债1）：13 语言键（12-05 批）——检查网络连接/
    // 服务器地址/系统网络权限指引
    'netUnreachable' => l10n.errNetUnreachable,
    // 远程擦除（2026-10-27）：本设备已被吊销，本地数据已清空
    'sessionRevoked' => l10n.syncSessionRevoked,
    _ => l10n.syncFailed(s.error ?? '?'),
  };
  return '$msg$t';
}

/// 同步 warning 展示文案：结构化码优先 l10n 翻译（`code:param`），未识别回退原文
String warningTextOf(AppLocalizations l10n, SyncUiState s) {
  if (s.warningCodes.isEmpty) return s.warning ?? '';
  final parts = <String>[];
  for (final c in s.warningCodes) {
    final i = c.indexOf(':');
    final code = i < 0 ? c : c.substring(0, i);
    final param = i < 0 ? '' : c.substring(i + 1);
    switch (code) {
      case 'badCipherSkip':
        parts.add(l10n.syncWarnBadCipherSkip(param));
      case 'gatedStaleServerPush':
        parts.add(l10n.syncWarnGatedStalePush);
      case 'gatedStaleServerPull':
        parts.add(l10n.syncWarnGatedStalePull);
      case 'photoBlobFailed':
        parts.add(
          param.isEmpty
              ? l10n.syncWarnPhotoBlobFailed('')
              : l10n.syncWarnPhotoBlobFailed(param),
        );
      case 'photoBlobDropped':
        parts.add(l10n.syncWarnPhotoBlobDropped(param));
      default:
        if (s.warning != null) return s.warning!;
    }
  }
  return parts.join('；');
}

// ---------- 件⑥→账号体系批（2026-10-16 验收修订）：我的资料编辑 ----------
// FormSheet 底部弹层（键盘避让+字段滚动+动作区常驻底部——AlertDialog
// 上推形态对高弹层不可用实锚）；数据源/保存=本地密文 profile（user_prefs
// +组 enc_profile 双通道）——旧 PATCH /users/me 链路 server 已 410。

class _ProfileEditSheet extends ConsumerStatefulWidget {
  const _ProfileEditSheet({required this.initial, this.closeGuard});

  final UserProfile initial;

  /// 全屏壳返回守卫（2026-11-12 铺开批⑧）。dirty=昵称/头像偏离初值。
  final FormCloseGuard? closeGuard;

  @override
  ConsumerState<_ProfileEditSheet> createState() => _ProfileEditSheetState();
}

class _ProfileEditSheetState extends ConsumerState<_ProfileEditSheet> {
  late final _name = TextEditingController(text: widget.initial.name);
  late String? _avatar = widget.initial.avatar;
  bool _busy = false;
  bool _processing = false;
  String? _error;

  bool get _dirty =>
      _name.text != widget.initial.name || _avatar != widget.initial.avatar;

  Future<bool> _confirmClose() async {
    if (!_dirty) return true;
    final l10n = AppLocalizations.of(context)!;
    return confirmDialog(
      context,
      message: l10n.formDiscardChangesHint,
      confirmLabel: l10n.formDiscardChangesConfirm,
      confirmColor: Theme.of(context).colorScheme.error,
    );
  }

  Future<void> _requestClose() async {
    if (await _confirmClose() && mounted) Navigator.pop(context);
  }

  @override
  void initState() {
    super.initState();
    widget.closeGuard?.bind(_confirmClose);
  }

  @override
  void dispose() {
    widget.closeGuard?.unbind();
    _name.dispose();
    super.dispose();
  }

  /// 自定义头像处理链：拍照/相册→centerCrop/256/Jpeg→data URL 内嵌
  /// （不再上传 server）；返回头像值或 null=失败（错误已提示）
  Future<String?> _processCustomAvatar(Uint8List bytes) async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _processing = true);
    try {
      final v = avatarDataUrlOf(bytes);
      if (v == null) {
        if (mounted) {
          showAppSnackBar(context, message: l10n.avatarNotImage, isError: true);
        }
        return null;
      }
      return v;
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = l10n.accProfileNeedName);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      // 本地 user_prefs（个人跨端）+全部组 enc_profile（GDEK 密文——
      // 组内他端可见）；server 明文链路零参与
      await saveMyProfile(ref, UserProfile(name: name, avatar: _avatar));
      // 保存后立即尝试上行（user_prefs 行；失败不阻断本地保存——下次同步重试）
      unawaited(ref.read(syncNotifierProvider.notifier).sync(silent: true));
      if (mounted) {
        Navigator.pop(context);
        showAppSnackBar(context, message: l10n.accProfileSaved);
      }
    } catch (e) {
      if (mounted) {
        // ignore: use_build_context_synchronously
        setState(
            () => _error = errorMessageOf(AppLocalizations.of(context)!, e));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FormSheet(
      // 全屏铺开批⑧：标题已上移壳 AppBar
      title: widget.closeGuard == null ? Text(l10n.accProfileEntry) : null,
      actions: formDialogActions(
        context,
        onCancel: _requestClose,
        onConfirm: _busy ? () {} : _save,
        confirmLabel: l10n.save,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: sectionPadding()),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _name,
              decoration: InputDecoration(
                labelText: reqMark(l10n.regNickLabel),
                border: const OutlineInputBorder(),
              ),
            ),
            SizedBox(height: formGap()),
            Text(l10n.regAvatarLabel, style: textCaption(context)),
            SizedBox(height: fineGap()),
            AvatarPicker(
              selectedId: _avatar ?? '',
              onChanged: (id) => setState(() => _avatar = id),
              onCustomPick: _processCustomAvatar,
              busy: _processing,
            ),
            if (_error != null) ...[
              SizedBox(height: formGap()),
              Text(
                _error!,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: fontSizeXs(),
                  color: context.tokens.dangerBright,
                ),
              ),
            ],
            SizedBox(height: blockGap()),
          ],
        ),
      ),
    );
  }


}
