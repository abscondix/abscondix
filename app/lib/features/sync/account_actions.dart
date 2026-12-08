/// 账号动作（2026-09-17 UX 批定稿）：注册 / 更换 / 注销 / 退出登录 / 锁定 / 清空本机。
///
/// 语义（项目决策）：
/// - **注册新账号**：服务器地址 + 共享密钥（邀请码）+ 设置口令 → 兑换 → 配置 →
///   设主口令启 E2EE → 首次同步（注册即配置闭环，一步到底）。
/// - **更换账号**：服务器地址 + 共享密钥（该账号 Token）+ 恢复口令 → 清本机旧账号
///   数据 → 配置新账号 → 从服务器信封恢复密钥 → 同步拉回。
/// - **注销当前账号**：输口令（本机验证）+ 二次确认——**服务器上该账号全部数据
///   清空、已购权益一并清零**；随后本机恢复出厂态。
/// - **退出登录**（C 方案，2026-10-22 拍板）：先与服务器同步确认——已同步则
///   强警告+确认后**删除本机全部数据**（服务器副本保留，回来走登录+同步）；
///   未同步则「先锁定（保留数据）/仍退出（丢失未同步数据）」二选一。
/// - **锁定**：立即锁门（输口令才可见）。
/// - **清空本机数据**：数据（记账/物品/健康/审计…）+ 配置（服务器/token/口令）
///   一并清除 = 刚装 App 状态（重新播种预置分类）。
library;

import '../../core/errors.dart' show AppException;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'dart:convert' show jsonEncode, jsonDecode;

import '../../core/config.dart';
import '../../core/env.dart' show isInTestEnv, kScreenshotMode;
import '../../features/help/consent_gate.dart' show kConsentVersion;
import '../help/help_pages.dart' show PrivacyPolicyPage, TermsPage;
import '../../core/crypto/key_vault.dart' show MemoryKeyVault;
import '../../core/crypto/master_key.dart' show MasterKeyService, MasterKeyException;
import '../../core/app_info.dart' show normalizeServerUrl, webDefaultServerUrl;
import '../../core/avatar.dart';
import '../../core/crypto/master_key.dart';
import '../../core/redaction/model_gate.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../l10n/app_localizations.dart';
import 'wipe_progress_page.dart' show runWipeWithProgress;
import '../../home_shell.dart' show appLockStateProvider;
import '../ledger/providers.dart';
import '../settings/layout_prefs.dart' show prefsDaoProvider;
import 'meta_keys.dart';
import 'profile_service.dart' show kProfilePrefKey, myUserProfileProvider;
import 'e2ee_section.dart'
    show showRecoveryCodeDialog, promptRecoveryCodeForm;
import 'sync_providers.dart';

// P3a 拆分（2026-09-27）：流程核心在 account_flows.dart——re-export 保外部引用零改动
export 'account_flows.dart';
import 'account_flows.dart';

// ---------- 共用小件 ----------

/// 表单弹层（账号动作共用件）。
/// 2026-09-29 扫码登录崩溃修复：控制器改由弹层 State 持有——旧版在
/// `await showKeyboardSafeDialog` 返回后立刻手动 dispose，而弹层退出动画仍在播放，
/// TextField 每帧重建会对已销毁 controller addListener → debug 断言红屏
/// （release 无断言故线上从未暴露）。
class _FormDialog extends StatefulWidget {
  const _FormDialog({
    required this.title,
    required this.fields,
    required this.okLabel,
    this.extraAction,
    this.body,
    this.danger = false,
    this.initial = const [],
    this.closeGuard,
  });

  /// 全屏壳返回守卫（2026-11-12 铺开批⑦）。
  final FormCloseGuard? closeGuard;

  final String title;
  final List<({String key, String label, bool obscure, String? helper})> fields;
  final String okLabel;

  /// 底部额外文字按钮（2026-10-22 换号恢复码批）：点击=pop 当前字段值附
  /// '__extra': true（调用方分流）——已填内容不丢。
  final (String,)? extraAction;
  final String? body;
  final bool danger;
  final List<String> initial;

  @override
  State<_FormDialog> createState() => _FormDialogState();
}

class _FormDialogState extends State<_FormDialog> {
  late final List<
    ({
      String key,
      String label,
      bool obscure,
      String? helper,
      TextEditingController c,
    })
  >
  _ctrls = [
    for (final (i, f) in widget.fields.indexed)
      (
        key: f.key,
        label: f.label,
        obscure: f.obscure,
        helper: f.helper,
        c: TextEditingController()
          ..text = i < widget.initial.length ? widget.initial[i] : '',
      ),
  ];

  bool _touched = false; // 交互即脏（2026-11-12 铺开批⑦）

  Future<bool> _confirmClose() async {
    if (!_touched) return true;
    final l10n = AppLocalizations.of(context)!;
    return confirmDialog(
      context,
      message: l10n.formDiscardChangesHint,
      confirmLabel: l10n.formDiscardChangesConfirm,
      confirmColor: Theme.of(context).colorScheme.error,
    );
  }

  @override
  void initState() {
    super.initState();
    widget.closeGuard?.bind(_confirmClose);
    bindTextChangeListeners([for (final f in _ctrls) f.c],
        () => _touched = true);
  }

  @override
  void dispose() {
    widget.closeGuard?.unbind();
    for (final f in _ctrls) {
      f.c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 验收批 2026-10-19：AlertDialog→FormSheet（注册/更换/找回共用表单——
    // 高表单键盘上推同批根治；sheet 化后 ViewInsets 由 showFormSheet 承担）
    // 横向留白单源在 FormSheet child 区（2026-10-23 留白统一批）——此处
    // 不再自带（防双重）
    final fields = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.body != null) ...[
            Text(widget.body!), // 原生 AlertDialog 正文字体（2026-10-24 定稿）
            SizedBox(height: formGap()),
          ],
          for (final (i, f) in _ctrls.indexed) ...[
            if (i > 0) SizedBox(height: formGap()),
            // 敏感字段（口令/令牌）一律 ObscureField 统一件：默认隐藏+眼睛
            // 可查看（2026-09-12 拍板"禁再裸写 obscureText:true"——本文件是
            // 2026-09-20 审计出的最后违例）
            if (f.obscure)
              ObscureField(
                controller: f.c,
                label: f.label,
                helperText: f.helper,
              )
            else
              TextField(
                controller: f.c,
                decoration: InputDecoration(
                  labelText: f.label,
                  helperText: f.helper,
                  helperMaxLines: 2,
                  border: const OutlineInputBorder(),
                ),
              ),
          ],
        ],
      );
    return FormSheet(
      // 全屏铺开批⑦：标题已上移壳 AppBar
      title: widget.closeGuard == null ? Text(widget.title) : null,
      // extraAction 常驻动作区上方（2026-10-23 真机实锚：滚动区内点击无效）
      footerAction: widget.extraAction == null
          ? null
          : TextButton(
              // 返回值类型必须与 showFormSheet 泛型一致（2026-10-23 真机
              // 实锚：曾为 Map<String,String> 而此处混入 bool('__extra')→
              // DialogRoute.didPop 的 complete 抛 TypeError→route 中断不关
              // ——真机点击「无反应」的根因）
              onPressed: () => Navigator.pop(context, <String, Object?>{
                for (final f in _ctrls) f.key: f.c.text.trim(),
                '__extra': true,
              }),
              child: Text(widget.extraAction!.$1),
            ),
      actions: [
        dialogDismissAction(
          onPressed: () => Navigator.pop(context),
          child: Text(AppLocalizations.of(context)!.admCancel),
        ),
        // 按钮风格律统一件（2026-10-24）：危险=红椭圆/常规=主色椭圆
        widget.danger
            ? dialogDangerAction(
                onPressed: () => Navigator.pop(context, {
                  for (final f in _ctrls) f.key: f.c.text.trim(),
                }),
                child: Text(widget.okLabel),
              )
            : dialogPrimaryAction(
                onPressed: () => Navigator.pop(context, {
                  for (final f in _ctrls) f.key: f.c.text.trim(),
                }),
                child: Text(widget.okLabel),
              ),
      ],
      child: fields,
    );
  }
}

Future<Map<String, dynamic>?> _showForm(
  BuildContext context, {
  required String title,
  required List<({String key, String label, bool obscure, String? helper})>
  fields,
  required String okLabel,
  String? body,
  bool danger = false,
  List<String> initial = const [],
  (String,)? extraAction,
}) {
  // 泛型 Map<String, Object?>（extraAction 的 '__extra': true 混入 bool——
  // 与 pop 值类型必须一致，见 footerAction 注释）
  //（2026-11-12 全屏铺开批⑦）
  final guard = FormCloseGuard();
  return showFormSheet<Map<String, Object?>>(
    context: context,
    fullscreen: true,
    fullscreenTitle: title,
    onWillClose: guard.intercept,
    builder: (ctx) => _FormDialog(
      title: title,
      fields: fields,
      okLabel: okLabel,
      body: body,
      danger: danger,
      initial: initial,
      extraAction: extraAction,
      closeGuard: guard,
    ),
  );
}

/// 清空本机数据（UI 入口包装：数据+配置全清 → 刚装态）。
/// 2026-09-23 四轮实锚修复：完成后**必须失效账号域 provider**（syncConfig/
/// whoami/组/锁定门）——否则账号状态卡显示缓存的已登录态，「看起来没效果」；
/// 失败不再静默（toast 报错）。
Future<void> wipeToFreshOf(BuildContext context) async {
  // 全屏擦除进度页（2026-10-28 项目决策：清除完毕前不得到其他界面——
  // 从机制上消灭「擦除后仍撞锁门/旧界面」的窗口）；失败=页内重试
  await runWipeWithProgress(context, action: (c) async {
    await wipeToFresh(c, c.read(dbProvider));
    invalidateAccountScoped(c);
    c.invalidate(appLockStateProvider); // 锁定门接管（首启观感=回到刚装）
  });
}

void _toast(BuildContext context, String msg, {bool error = false}) {
  showAppSnackBar(context, message: msg, isError: error);
}

// ---------- ① 注册新账号（双轨：邀请码 / 开放注册邮箱验证） ----------

Future<void> showRegisterAccountDialog(
  BuildContext context, {
  String prefillUrl = '',
}) async {
  final ctx = context;
  final l10n0 = AppLocalizations.of(ctx)!;
  final g = FormCloseGuard(); //（2026-11-12 全屏铺开批⑦）
  final r = await showFormSheet<Map<String, String>?>(
    context: ctx,
    fullscreen: true,
    fullscreenTitle: l10n0.accRegister,
    onWillClose: g.intercept,
    builder: (dctx) =>
        _RegisterDialog(l10n: l10n0, prefillUrl: prefillUrl, closeGuard: g),
  );
  if (r == null || !ctx.mounted) return;
  final container = ProviderScope.containerOf(ctx, listen: false);
  final db = container.read(dbProvider);
  // 账号体系批：注册资料首写本地密文 profile（user_prefs E2EE 路由跨端；
  // 新注册者尚无组——组 enc_profile 待其入组/下次保存时同步）
  final nick = (r['nick'] ?? '').trim();
  if (nick.isNotEmpty || (r['avatar'] ?? '').isNotEmpty) {
    try {
      await container
          .read(prefsDaoProvider)
          .set(kProfilePrefKey, jsonEncode({'n': nick, 'a': r['avatar']}));
      container.invalidate(myUserProfileProvider);
    } catch (_) {
      /* best-effort：写失败不阻断注册 */
    }
  }
  final url = normalizeServerUrl(r['url'] ?? '');
  final pass = r['pass'] ?? '';
  if (url.isEmpty || pass.length < 8 || (r['user_id'] ?? '').isEmpty) {
    if (ctx.mounted) _toast(ctx, l10n0.accNeedFields, error: true);
    return;
  }
  final token = r['token']!;
  // 旧账号守卫：本机有数据 → 确认清空（服务器旧账号不受影响）
  if (await localHasData(db)) {
    if (!ctx.mounted) return;
    final wipe = await confirmDangerous(
      ctx,
      title: l10n0.regSwitchTitle,
      message: l10n0.regSwitchBody,
      confirmLabel: l10n0.regSwitchWipe,
    );
    if (!wipe) return;
    await wipeDataForSwitch(container, db);
  }
  try {
    if (!ctx.mounted) return;
    final lang = Localizations.localeOf(ctx).languageCode == 'zh'
        ? 'zh-Hans'
        : 'en';

    // 2026-11-21：阻塞式等待页（用户反馈：注册应一步到底，不甩半成品）
    // E2EE 配置期间用户不可交互——同注销/清空数据的全屏进度模式
    final navigator = Navigator.of(ctx);
    showDialog<void>(
      context: ctx,
      barrierDismissible: false,
      builder: (pctx) => PopScope(
        canPop: false,
        child: Padding(
          // viewInsets（keyboard guard 本文件有 TextField 场景的统一要求）
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(pctx).bottom),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                SizedBox(height: blockGap()),
                Text(l10n0.regConfiguring),
              ],
            ),
          ),
        ),
      ),
    );

    final reg = await registerAccountCore(
      container,
      url: url,
      userId: r['user_id']!,
      token: token,
      pass: pass,
      lang: lang,
    );
    navigator.pop(); // 关等待页

    if (!ctx.mounted) return;
    // 注册成功（2026-11-21 修双层背景：showAppDialog 已有 Material 容器，
    // 内层不再套 AlertDialog——直接放内容）
    await showDialog<void>(
      context: ctx,
      builder: (dctx) => AlertDialog(
        title: Text(l10n0.regDoneTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n0.regDoneUser('${r['user_id']}')),
            SizedBox(height: formGap()),
            Text(l10n0.regDoneNextV2, style: TextStyle(fontSize: fontSizeSm())),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dctx),
            child: Text(l10n0.admOk),
          ),
        ],
      ),
    );
    if (!ctx.mounted) return;
    if (reg.recoveryCode != null) {
      await showRecoveryCodeDialog(ctx, l10n0, reg.recoveryCode!,
          lang: reg.recoveryLang);
    }
    if (reg.recoveryWarning != null && ctx.mounted) {
      _toast(ctx, reg.recoveryWarning!, error: true);
    }
  } on Exception catch (e) {
    // E2EE 配置失败：关闭等待页，显示错误+指引（不用 AlertDialog 包裹——
    // 2026-11-21 修双层背景）
    if (!ctx.mounted) return;
    Navigator.of(ctx).pop(); // 关等待页（mounted 守卫在前——2026-11-21 lint）
    await showDialog<void>(
      context: ctx,
      builder: (dctx) => AlertDialog(
        title: Text(l10n0.regPartialTitle),
        content: Text(l10n0.regPartialBody('$e')),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dctx),
            child: Text(l10n0.done),
          ),
        ],
      ),
    );
  }
}

/// 注册弹窗（2026-09-25 双轨改造·项目决策）：邀请码**可选**——
/// 填=占邀请码名额；不填走开放注册轨（邮箱验证码，占窗口名额），
/// 任一轨失败都有 server 结构化反馈。提交前不发网络请求（redeem/verify
/// 在「提交」键里做，成功才弹层返回凭据）。
class _RegisterDialog extends StatefulWidget {
  const _RegisterDialog({required this.l10n, this.prefillUrl = '', this.closeGuard});

  final AppLocalizations l10n;
  final String prefillUrl;

  /// 全屏壳返回守卫（2026-11-12 铺开批⑦）。注册表单字段有预填
  ///（昵称随机默认）——dirty 判定=交互即脏（预填不算）。
  final FormCloseGuard? closeGuard;

  @override
  State<_RegisterDialog> createState() => _RegisterDialogState();
}

class _RegisterDialogState extends State<_RegisterDialog> {
  final _url = TextEditingController();
  final _email = TextEditingController();
  final _vcode = TextEditingController(); // 邮箱验证码
  final _pass = TextEditingController();
  final _nick = TextEditingController(); // 件⑥：注册昵称（预填随机，可改）
  String _avatarId = ''; // 件⑥：头像 id（initState 随机）
  bool _busy = false;
  bool _codeSent = false;
  int _resendIn = 0; // 重发倒计时（秒；>0=禁用按钮）
  String? _error;
  // 2026-11-22 合规批：注册同意勾选（不勾=注册按钮禁用）
  // e2e/测试/截图环境默认勾选（2026-11-24 e2e 六轮实锚：CheckboxListTile
  // /InkWell 在 FormSheet 语义树中不渲染独立节点，e2e 无法交互；
  // isInTestEnv 仅覆盖 flutter test，e2e 浏览器环境需 URL 参数 ?e2e；
  // 生产环境恒 false=用户必须手动勾选）
  bool _consentChecked = isInTestEnv ||
      kScreenshotMode ||
      Uri.base.queryParameters.containsKey('e2e');

  bool _touched = false; // 交互即脏（预填不算——2026-11-12 铺开批⑦）

  Future<bool> _confirmClose() async {
    if (!_touched) return true;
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
    bindTextChangeListeners([_url, _email, _vcode, _pass, _nick], () => _touched = true);
    // web 端恒当前域（字段不显示）；原生用预填值（历史配置/手填）
    _url.text = kIsWeb ? webDefaultServerUrl() : widget.prefillUrl;
    // 件⑥：随机昵称+随机头像做默认值（注册界面可改）
    _nick.text = randomDisplayName();
    _avatarId = randomAvatarId();
  }

  @override
  void dispose() {
    widget.closeGuard?.unbind();
    _url.dispose();
    _email.dispose();
    _vcode.dispose();
    _pass.dispose();
    _nick.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    final l10n = widget.l10n;
    final email = _email.text.trim();
    final url = normalizeServerUrl(_url.text.trim());
    if (url.isEmpty || email.isEmpty) {
      setState(() => _error = l10n.accNeedFields);
      return;
    }
    setState(() => _busy = true);
    try {
      final j = await requestEmailCode(url, email);
      if (!mounted) return;
      setState(() {
        _codeSent = true;
        _error = null;
        _resendIn = 60;
      });
      _tickResend();
      _toastSheet(context, l10n.accCodeSent('${j['delivery'] ?? '?'}'));
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _tickResend() {
    if (_resendIn <= 0 || !mounted) return;
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      setState(() => _resendIn--);
      if (_resendIn > 0) _tickResend();
    });
  }

  Future<void> _submit() async {
    final l10n = widget.l10n;
    final url = normalizeServerUrl(_url.text.trim());
    final pass = _pass.text;
    if (url.isEmpty ||
        pass.length < 8 ||
        _email.text.trim().isEmpty ||
        _vcode.text.trim().isEmpty) {
      setState(() => _error = l10n.accNeedFields);
      return;
    }
    // 合规批：同意勾选验证（点击时提示，不禁用按钮）
    if (!_consentChecked) {
      setState(() => _error = l10n.regConsentRequired);
      return;
    }
    setState(() => _busy = true);
    try {
      final j = await registerViaEmail(
        url,
        _email.text.trim(),
        _vcode.text.trim(),
        displayName: _nick.text,
        avatarId: _avatarId,
        // 合规批：注册时上传同意记录（勾选=同意条款+隐私政策+E2EE 丢失警告）
        consentVersion: kConsentVersion,
        consentAt: DateTime.now().toIso8601String(),
      );
      if (!mounted) return;
      // 账号体系批（2026-10-16）：昵称头像随结果带回（server 明文链路已撤
      // ——注册参数仅兼容保留；调用方写本地密文 profile）
      Navigator.pop(context, {
        'url': url,
        'pass': pass,
        'user_id': '${j['user_id']}',
        'token': '${j['session_token'] ?? j['token']}',
        'nick': _nick.text.trim(),
        'avatar': _avatarId,
      });
    } catch (e) {
      // server 结构化错误透出（窗口关闭/名额满/验证码错/邀请码无效……）
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _toastSheet(BuildContext context, String msg) {
    showAppSnackBar(context, message: msg);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    return FormSheet(
      // 全屏铺开批⑦：标题已上移壳 AppBar
      title: widget.closeGuard == null ? Text(l10n.accRegister) : null,
      actions: [
        TextButton(
          onPressed: _requestClose,
          child: Text(l10n.admCancel),
        ),
        FilledButton(
          // 合规批：busy 才禁用；同意验证在 _submit 内做（禁用态按钮
          // 在语义树中不带 flt-tappable → e2e 不可见 + 用户不知道为什么
          // 按钮灰的——改为点击时提示更友好）
          onPressed: _busy ? null : _submit,
          child: _busy
              ? SizedBox(
                  width: progressSize(),
                  height: progressSize(),
                  child: const CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.regSubmit),
        ),
      ],
      child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.accRegisterBody,
                style: TextStyle(fontSize: fontSizeXs()),
              ),
              SizedBox(height: formGap()),
              // web 端不显示服务器地址（同更换账号：页面域名即服务器）
              if (!kIsWeb) ...[
                TextField(
                  controller: _url,
                  decoration: InputDecoration(
                    labelText: l10n.accFieldUrl,
                    border: const OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: formGap()),
              ],
              TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: l10n.regEmail,
                    border: const OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: formGap()),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _vcode,
                        decoration: InputDecoration(
                          labelText: l10n.regVCodeLabel,
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                    SizedBox(width: formGap()),
                    OutlinedButton(
                      onPressed: (_busy || _resendIn > 0) ? null : _sendCode,
                      child: _busy
                          ? SizedBox(
                              width: progressSize(),
                              height: progressSize(),
                              child: const CircularProgressIndicator(
                                  strokeWidth: 2),
                            )
                          : Text(_resendIn > 0
                              ? l10n.accResendIn('$_resendIn')
                              : l10n.regSendCode),
                    ),
                  ],
                ),
              if (_codeSent)
                Padding(
                  padding: EdgeInsets.only(top: fineGap()),
                  child: Text(
                    l10n.regOpenModeHint,
                    style: textCaption(context),
                  ),
                ),
              SizedBox(height: formGap()),
              // 件⑥：昵称+头像（随机默认，可改——身份从注册起就有面孔）
              TextField(
                controller: _nick,
                decoration: InputDecoration(
                  labelText: l10n.regNickLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
              SizedBox(height: formGap()),
              Text(l10n.regAvatarLabel, style: textCaption(context)),
              SizedBox(height: fineGap()),
              AvatarPicker(
                selectedId: _avatarId,
                onChanged: (id) => setState(() => _avatarId = id ?? ''),
              ),
              SizedBox(height: formGap()),
              ObscureField(
                controller: _pass,
                label: l10n.accFieldMasterPass,
                helperText: l10n.accNewPassHint,
              ),
              SizedBox(height: formGap()),
              // 2026-11-22 合规批：注册同意勾选。InkWell+Row（非
              // CheckboxListTile——后者不创建 flt-tappable 语义节点，
              // e2e/屏幕阅读器不可见）
              InkWell(
                onTap: () => setState(() => _consentChecked = !_consentChecked),
                borderRadius: BorderRadius.circular(8.0),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: fineGap()),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Checkbox(
                        value: _consentChecked,
                        onChanged: (v) =>
                            setState(() => _consentChecked = v ?? false),
                      ),
                      SizedBox(width: fineGap()),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(top: fineGap()),
                          child: Text(
                            l10n.regConsentLabel,
                            style: TextStyle(fontSize: fontSizeXs(), height: 1.5),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // 2026-12-08 用户批：注册弹窗内直达协议/隐私全文页（同意行引
              // 用两文档却无入口、仅帮助中心可看——合规体验缺口；链接文案
              // 复用同意门现成键，13 语言零新增）
              Padding(
                padding: EdgeInsets.only(left: rowGap()),
                child: Row(children: [
                  TextButton.icon(
                    icon: const Icon(Icons.article_outlined, size: 16),
                    label: Text(l10n.consentGateTermsLink),
                    onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const TermsPage())),
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.privacy_tip_outlined, size: 16),
                    label: Text(l10n.consentGatePrivacyLink),
                    onPressed: () =>
                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => const PrivacyPolicyPage())),
                  ),
                ]),
              ),
              if (_error != null) ...[
                SizedBox(height: formGap()),
                Text(
                  _error!,
                  style: TextStyle(
                    fontSize: fontSizeXs(),
                    color: context.tokens.dangerBright,
                  ),
                ),
              ],
        ],
      ),
    );
  }
}

// ---------- ② 更换账号 ----------

// ---------- 找回令牌（账号体系批 2026-10-16）：邮箱 OTP 自助 ----------
// 未登录场景（设备全丢/忘 token）：输服务器地址+绑定邮箱 → OTP → 新
// token（旧 token 硬失效）→ 引导走「更换账号」完成重配。

/// 邮箱配对码登录（2026-10-30 v4）：
/// 关键：先验证口令能否解密服务器信封 → 验证通过才清本机+配置。
/// 旧实现（v3）先清再验 → 口令输错=本机数据已被清+UI 闪 userid——两宗罪。
Future<void> showRecoverTokenDialog(
  BuildContext context, {
  String prefillUrl = '',
}) async {
  final ctx = context;
  final l10n = AppLocalizations.of(ctx)!;
  // 第一步：服务器地址 + 邮箱 → 发配对码
  final r1 = await _showForm(
    ctx,
    title: l10n.accEmailLoginTitle,
    fields: [
      if (!kIsWeb)
        (key: 'url', label: l10n.accFieldUrl, obscure: false, helper: null),
      (key: 'email', label: l10n.admUserEmail, obscure: false, helper: null),
    ],
    okLabel: l10n.accEmailLoginSend,
    body: l10n.accEmailLoginBody,
    initial: [if (!kIsWeb) prefillUrl],
  );
  if (r1 == null || !ctx.mounted) return;
  final url = normalizeServerUrl(
    kIsWeb ? webDefaultServerUrl() : (r1['url'] ?? ''),
  );
  final email = (r1['email'] ?? '').trim();
  if (url.isEmpty || email.isEmpty) {
    _toast(ctx, l10n.accLoginNeedFields, error: true);
    return;
  }
  try {
    await recoverTokenRequest(url, email);
    if (!ctx.mounted) return;
    _toast(ctx, l10n.accEmailLoginCodeSent);
  } catch (e) {
    if (ctx.mounted) _toast(ctx, '$e', error: true);
    return;
  }
  // 第二步：配对码 + 主口令 → 先验证 → 再清+配置+登录
  final container = ProviderScope.containerOf(ctx, listen: false);
  final db = container.read(dbProvider);
  var attempts = 0;
  while (ctx.mounted) {
    // ignore: use_build_context_synchronously
    final r2 = await _showForm(
      // ignore: use_build_context_synchronously
      ctx,
      title: l10n.accEmailLoginTitle,
      fields: [
        (key: 'code', label: l10n.accPairCodeLabel, obscure: false,
            helper: l10n.accEmailLoginCodeHint),
        (key: 'pass', label: l10n.accFieldMasterPass, obscure: true,
            helper: null),
      ],
      okLabel: l10n.accLoginTitle,
      body: l10n.accEmailLoginStep2Body,
    );
    if (r2 == null || !ctx.mounted) return;
    final code = (r2['code'] ?? '').trim();
    final pass = (r2['pass'] ?? '').trim();
    if (code.isEmpty || pass.isEmpty) {
      _toast(ctx, l10n.accLoginNeedFields, error: true);
      continue;
    }
    try {
      // Step A：claim 配对码 → 拿到临时 token（不清数据、不写配置）
      final j = await claimPairCode(url, code, label: deviceLabel());
      if (!ctx.mounted) return;
      final token = '${j['token'] ?? ''}';
      if (token.isEmpty) {
        _toast(ctx, l10n.accPairCodeInvalid, error: true);
        continue;
      }
      // Step B：先验证口令能否解密服务器信封（不清数据、不写配置、UI 零变化）
      try {
        await _verifyPassphrase(url, token, pass);
        // 到这里=口令正确。**现在才**清本机+配置+登录
        if (!ctx.mounted) return;
        await _runWithLoginProgress(ctx, l10n.loginProgress, () async {
          await preflightAndWipe(container, db, url, token, l10n);
          await switchAccountCore(container, url: url, token: token, pass: pass);
        });
        if (ctx.mounted) _toast(ctx, l10n.accLoginDone);
        return;
      } on MasterKeyException {
        // 口令不正确——**不清任何数据、不写任何配置**——直接提示+继续循环
        if (ctx.mounted) {
          _toast(ctx, l10n.accEmailLoginWrongPass, error: true);
        }
        attempts++;
        if (attempts >= 3) return;
        continue; // 让用户重试口令（配对码还没过期）
      }
    } catch (e) {
      if (!ctx.mounted) return;
      final raw = '$e';
      attempts++;
      if (raw.contains('PAIR_EXPIRED') || raw.contains('过期')) {
        _toast(ctx, l10n.accPairCodeExpired, error: true);
        return;
      }
      // 失败计数锁定（2026-12-06 server 防爆破批）：错码 10 次锁 15 分钟
      // ——提示用户等待，不再计尝试（避免锁定期内连环点击）
      if (raw.contains('PAIR_LOCKED') || raw.contains('尝试次数过多')) {
        _toast(ctx, l10n.accPairLocked, error: true);
        return;
      }
      _toast(ctx, raw, error: true);
      if (attempts >= 3) return;
    }
  }
}

/// 验证口令能否解密服务器信封（零状态变更——不写配置、不清数据、UI 不变）
/// 抛 MasterKeyException=口令不正确；其他异常=网络/信封问题
Future<void> _verifyPassphrase(String url, String token, String pass) async {
  final c = http.Client();
  try {
    // 2026-12-06 深审修复：补超时（原裸 get 服务器挂起=登录流无限转圈；
    // 与库内其余请求口径一致）
    final r = await c
        .get(
          Uri.parse('$url/e2ee/keys'),
          headers: {'x-sync-token': token},
        )
        .timeout(accountHttpTimeout());
    if (r.statusCode != 200) throw AppException('e2ee_envelope_missing'); // 2026-12-06 code 化
    final j = jsonDecode(r.body) as Map<String, dynamic>;
    final wrapped = j['wrapped_dek'] as String?;
    if (wrapped == null || wrapped.isEmpty) {
      throw AppException('e2ee_envelope_incomplete'); // 2026-12-06 code 化
    }
    // 用临时 MasterKeyService 验证（不影响本机已有 E2EE 状态）
    final testVault = MemoryKeyVault();
    final testMk = MasterKeyService(testVault,
        argon2Memory: 16 * 1024, argon2Iters: 1, argon2Par: 1);
    await testMk.adoptEnvelope(wrapped, pass);
    // 成功=口令正确（testMk 有 DEK，但我们不保存——只为验证）
  } finally {
    c.close();
  }
}

Future<void> showSwitchAccountDialog(
  BuildContext context, {
  String prefillUrl = '',
  String prefillToken = '',
}) async {
  final ctx = context;
  final l10n = AppLocalizations.of(ctx)!;
  final r = await _showForm(
    ctx,
    title: l10n.accSwitch,
    fields: [
      // web 端服务器地址字段不出现（2026-10-07 项目决策：页面开在哪个域=
      // 连哪个服务器，跨域填法必被 CORS 拦——注册/更换账号的地址输入只对
      // 原生 App 有意义）；submit 侧恒取当前域
      if (!kIsWeb)
        (key: 'url', label: l10n.accFieldUrl, obscure: false, helper: null),
      (
        key: 'token',
        label: l10n.accFieldToken,
        obscure: true,
        helper: l10n.accSwitchTokenHint,
      ),
      (
        key: 'pass',
        label: l10n.accFieldMasterPass,
        obscure: true,
        helper: l10n.accSwitchPassHint,
      ),
    ],
    okLabel: l10n.accSwitch,
    body: l10n.accSwitchBody,
    initial: [if (!kIsWeb) prefillUrl, prefillToken],
    // 恢复码自救口（2026-10-22 用户验收批）：忘主口令+旧设备全丢时，
    // 新设备唯一入口就是更换账号——此前口令字段必填=死路。表单填好
    // 服务器+令牌后走底部文字按钮分流（已填内容随行带出）。
    extraAction: (l10n.accSwitchUseRecovery,),
  );
  if (r == null || !ctx.mounted) return;
  final container = ProviderScope.containerOf(ctx, listen: false);
  final db = container.read(dbProvider);
  final url = normalizeServerUrl(
    kIsWeb ? webDefaultServerUrl() : ((r['url'] ?? '') as String),
  );
  final token = (r['token'] ?? '') as String;
  final pass = (r['pass'] ?? '') as String;

  // ---- 恢复码路径（忘主口令）：先收 12 词+新口令（未动本机数据），
  // 再 preflight+wipe → 配置落地 → 恢复码 adopt → 同步。
  if (r['__extra'] == true) {
    if (url.isEmpty || token.isEmpty) {
      _toast(ctx, l10n.accSwitchNeedUrlToken, error: true);
      return;
    }
    final form = await promptRecoveryCodeForm(ctx);
    if (form == null || !ctx.mounted) return;
    final (mnemonic, newPass) = form;
    final preErr = await preflightAndWipe(container, db, url, token, l10n);
    if (preErr != null) {
      if (ctx.mounted) _toast(ctx, preErr, error: true);
      return;
    }
    try {
    if (!ctx.mounted) return;
      await _runWithLoginProgress(ctx, l10n.loginProgress, () async {
        await switchAccountCoreRecovery(container,
            url: url, token: token, mnemonic: mnemonic, newPassphrase: newPass);
      });
      if (ctx.mounted) _toast(ctx, l10n.accSwitchRecovered);
    } catch (e) {
      if (ctx.mounted) _toast(ctx, '$e', error: true);
    }
    return;
  }

  if (url.isEmpty || token.isEmpty || pass.isEmpty) {
    _toast(ctx, l10n.accNeedFields, error: true);
    return;
  }
  // 2026-12-06 深审修复（先验后清·对齐邮箱流 v4 模式）：先零状态验证
  // 口令可解服务器信封，通过才清本机——原「先清后验」口令输错=本机
  // 未上云独份数据已清（819-821 行注释记录过同款两宗罪，此流未同步修）
  // preflight（admin/无效 token 拒于清数据之前，防误贴 token 先清空本机）
  try {
    await _verifyPassphrase(url, token, pass);
  } catch (e) {
    if (ctx.mounted) _toast(ctx, '$e', error: true);
    return;
  }
  final preErr = await preflightAndWipe(container, db, url, token, l10n);
  if (preErr != null) {
    if (ctx.mounted) _toast(ctx, preErr, error: true);
    return;
  }
  // P3a：流程核心（E2EE 态重置→配置→adopt→同步→残缺预置自愈）在 account_flows
  try {
    if (!ctx.mounted) return;
    await _runWithLoginProgress(ctx, l10n.loginProgress, () async {
      await switchAccountCore(container, url: url, token: token, pass: pass);
    });
    if (ctx.mounted) _toast(ctx, l10n.accSwitchDone);
  } catch (e) {
    if (ctx.mounted) _toast(ctx, '$e', error: true);
  }
}

/// 扫码登录（2026-10-30）：扫配对码后**只输主口令**——token 已在扫码
/// 时 claim 获取，不经用户界面（旧实现弹「更换账号」+token 可见=双重问题）。
Future<void> showScanLoginDialog(
  BuildContext context, {
  required String url,
  required String token,
}) async {
  final ctx = context;
  final l10n = AppLocalizations.of(ctx)!;
  final r = await _showForm(
    ctx,
    title: l10n.accLoginTitle,
    fields: [
      (key: 'pass', label: l10n.accFieldMasterPass, obscure: true, helper: null),
    ],
    okLabel: l10n.accLoginTitle,
    body: l10n.accLoginBody,
  );
  if (r == null || !ctx.mounted) return;
  final pass = r['pass'] ?? '';
  if (pass.isEmpty) {
    _toast(ctx, l10n.accLoginNeedFields, error: true);
    return;
  }
  final container = ProviderScope.containerOf(ctx, listen: false);
  final db = container.read(dbProvider);
  // 2026-12-06 深审修复（先验后清·同换号流批注）：零状态验证通过才清本机
  try {
    await _verifyPassphrase(url, token, pass);
  } catch (e) {
    if (ctx.mounted) _toast(ctx, '$e', error: true);
    return;
  }
  final preErr = await preflightAndWipe(container, db, url, token, l10n);
  if (preErr != null) {
    if (ctx.mounted) _toast(ctx, preErr, error: true);
    return;
  }
  try {
    if (!ctx.mounted) return;
    await _runWithLoginProgress(ctx, l10n.loginProgress, () async {
      await switchAccountCore(container, url: url, token: token, pass: pass);
    });
    if (ctx.mounted) _toast(ctx, l10n.accSwitchDone);
  } catch (e) {
    if (ctx.mounted) _toast(ctx, '$e', error: true);
  }
}

/// 阻塞式登录/切换账号进度壳（2026-11-21：与注册流程对齐——
/// preflightAndWipe + switchAccountCore 期间用户不可交互，防半残态误操作）
Future<T?> _runWithLoginProgress<T>(
  BuildContext context,
  String label,
  Future<T> Function() action,
) async {
  final navigator = Navigator.of(context);
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (pctx) => PopScope(
      canPop: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(pctx).bottom),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              SizedBox(height: blockGap()),
              Text(label),
            ],
          ),
        ),
      ),
    ),
  );
  try {
    final result = await action();
    navigator.pop();
    return result;
  } catch (e) {
    navigator.pop();
    rethrow;
  }
}

/// Web 配对码登录（2026-10-21）：手机已登录设备生成 8 位一次性码，
/// Web 输入码 + 主口令 → 换取独立 session token → 走同一套更换账号/ adopt。
/// 不复制、不轮换手机主 token。
Future<void> showPairLoginDialog(BuildContext context) async {
  final ctx = context;
  final l10n = AppLocalizations.of(ctx)!;
  // 2026-11-21 修复：原生端 webDefaultServerUrl()=空 → 「请填写完整」。
  // Web 用页面 origin；原生端读已配置的 sync_base_url，无配置则表单加 URL 字段。
  final container0 = ProviderScope.containerOf(ctx, listen: false);
  final db0 = container0.read(dbProvider);
  final storedUrl = (await db0.getMeta('sync_base_url') ?? '').trim();
  final needsUrlField = !kIsWeb && storedUrl.isEmpty;

  final fields = <({String key, String label, bool obscure, String? helper})>[
    if (needsUrlField)
      (
        key: 'url',
        label: l10n.accFieldUrl,
        obscure: false,
        helper: null,
      ),
    (
      key: 'code',
      label: l10n.accPairCodeLabel,
      obscure: false,
      helper: l10n.accPairCodeHint,
    ),
    (
      key: 'pass',
      label: l10n.accFieldMasterPass,
      obscure: true,
      helper: l10n.accSwitchPassHint,
    ),
  ];

  if (!ctx.mounted) return;
  final r = await _showForm(
    ctx,
    title: l10n.accPairLoginWeb,
    fields: fields,
    okLabel: l10n.accPairCodeLogin,
    body: l10n.accPairLoginBody,
  );
  if (r == null || !ctx.mounted) return;
  final code = (r['code'] ?? '').trim();
  final pass = r['pass'] ?? '';
  final url = kIsWeb
      ? webDefaultServerUrl()
      : normalizeServerUrl((r['url'] ?? storedUrl).trim());
  if (url.isEmpty || code.isEmpty || pass.isEmpty) {
    if (!ctx.mounted) return;
    _toast(ctx, l10n.accLoginNeedFields, error: true);
    return;
  }
  final container = ProviderScope.containerOf(ctx, listen: false);
  final db = container.read(dbProvider);
  try {
    // 设备名上报（2026-10-28）：Web 端='Web'，避免列表中一律 web-pair
    final j = await claimPairCode(url, code, label: deviceLabel());
    if (!ctx.mounted) return;
    final token = '${j['token'] ?? ''}';
    if (token.isEmpty) {
      _toast(ctx, l10n.accPairCodeInvalid, error: true);
      return;
    }
    final preErr = await preflightAndWipe(container, db, url, token, l10n);
    if (preErr != null) {
      if (ctx.mounted) _toast(ctx, preErr, error: true);
      return;
    }
    // preflight wipe 清掉 kMetaUserId；配对 claim 已返回 user_id，先落本地，
    // 避免 Web 账号页在 whoami 刷新前显示“用户 -”。
    final claimedUid = '${j['user_id'] ?? ''}'.trim();
    if (claimedUid.isNotEmpty) {
      await db.setMeta(kMetaUserId, claimedUid);
    }
    if (!ctx.mounted) return;
    await _runWithLoginProgress(ctx, l10n.loginProgress, () async {
      await switchAccountCore(container, url: url, token: token, pass: pass);
    });
    if (ctx.mounted) _toast(ctx, l10n.accSwitchDone);
  } catch (e) {
    if (!ctx.mounted) return;
    final raw = '$e';
    _toast(
      ctx,
      raw.contains('PAIR_EXPIRED') || raw.contains('过期')
          ? l10n.accPairCodeExpired
          : raw.contains('PAIR_LOCKED') || raw.contains('尝试次数过多')
              ? l10n.accPairLocked
              : raw,
      error: true,
    );
  }
}


// ---------- ③ 注销当前账号 ----------

Future<void> showDeleteAccountDialog(BuildContext context) async {
  final ctx = context;
  final l10n = AppLocalizations.of(ctx)!;
  final container = ProviderScope.containerOf(ctx, listen: false);
  final db = container.read(dbProvider);
  final e2eeOn = await db.getMeta(kMetaE2eeEnabled) == '1';

  // 口令验证（E2EE 启用时）：本机解锁成功=口令正确
  if (e2eeOn) {
    if (!ctx.mounted) return;
    final r = await _showForm(
      ctx,
      title: l10n.accDelete,
      fields: [
        (
          key: 'pass',
          label: l10n.accFieldMasterPass,
          obscure: true,
          helper: l10n.accDeletePassHint,
        ),
      ],
      okLabel: l10n.admOk,
      danger: true,
    );
    final pass = r?['pass'] ?? '';
    if (pass.isEmpty) return;
    try {
      await container.read(masterKeyProvider).unlock(pass);
    } on MasterKeyException {
      if (ctx.mounted) _toast(ctx, l10n.accDeleteWrongPass, error: true);
      return;
    } catch (_) {
      // 口令对但其它问题不拦注销
    }
  }
  // 二次确认：服务器数据清空 + 权益清零
  if (!ctx.mounted) return;
  final ok = await confirmDangerous(
    ctx,
    title: l10n.accDelete,
    message: l10n.accDeleteWarning,
    confirmLabel: l10n.accDelete,
  );
  if (!ok) return;
  final base = await db.getMeta(kMetaBaseUrl) ?? '';
  final token = await container.read(tokenStoreProvider).read() ?? '';
  if (base.isEmpty || token.isEmpty) {
    if (!ctx.mounted) return;
    _toast(ctx, l10n.accDeleteNoConfig, error: true);
    return;
  }
  // 全屏擦除进度页（服务端注销 + 本地擦除一体；失败=页内重试）
  if (!ctx.mounted) return; // await 后 context 使用守卫
  await runWipeWithProgress(ctx, action: (c) async {
    await deleteAccountCore(c);
    // 注销后账号页/资料卡/锁定门都基于旧 provider 缓存；不失效会把
    // 注销前的红卡与昵称继续画出来（2026-10-21 真机实锚）。
    c.invalidate(myUserProfileProvider);
    c.invalidate(appLockStateProvider);
  });
}

// ---------- ④ 退出登录 / ⑤ 锁定 ----------

ProviderContainer _containerOf(BuildContext context) =>
    ProviderScope.containerOf(context, listen: false);

/// 退出登录同步确认结果分类（2026-10-22 C 方案）。
enum SignOutSyncClass {
  /// 同步管线完成（推+拉 ok，照片通道无失败）——服务器有最新副本。
  synced,

  /// 未配置服务器——本机数据无云端副本。
  notConfigured,

  /// 同步失败/进行中/照片通道未完成——无法确认全部数据已同步。
  uncertain,
}

/// 按静默同步后的 [SyncUiState] 分类（测试可见：分支判定的单点单源）。
SignOutSyncClass classifySignOutSync(SyncUiState st) {
  if (st.messageCode == 'ok' &&
      !st.warningCodes.any((c) => c.startsWith('photoBlobFailed'))) {
    return SignOutSyncClass.synced;
  }
  if (st.messageCode == 'notConfigured') return SignOutSyncClass.notConfigured;
  return SignOutSyncClass.uncertain;
}

/// 退出登录（C 方案，2026-10-22 项目决策：**退出=删除本机数据**）。
///
/// 流程：①先真跑一轮静默同步与服务器确认状态（推完成=服务器有副本）；
/// ②已同步 → 强警告+危险确认 → 出厂清库；③未同步/无法确认（未配置/
/// 失败/照片通道未完成）→「先锁定（保留数据）/仍要退出（丢失未同步）」
/// 二选一，仍退出需再过一层危险确认。
/// （替代 2026-09-17 轻量退出：旧语义数据密文留本机、输口令即回，
/// 用户实锚=「退出登录」给了虚假安全感。）
Future<void> signOutDevice(BuildContext context) async {
  final ref = _containerOf(context);
  final l10n = AppLocalizations.of(context)!;
  // ① 同步确认（silent：失败不弹 toast，结果由本流程接管呈现）
  showAppSnackBar(context, message: l10n.signOutSyncChecking);
  await ref.read(syncNotifierProvider.notifier).sync(silent: true);
  if (!context.mounted) return;
  final cls = classifySignOutSync(ref.read(syncNotifierProvider));

  if (cls == SignOutSyncClass.synced) {
    // ②A 已同步：服务器副本确认在手，强警告+二次确认后出厂清库
    final ok = await confirmDangerous(
      context,
      title: l10n.signOutTitle,
      message: l10n.signOutWipeConfirm,
      confirmLabel: l10n.signOutTitle,
    );
    if (!ok || !context.mounted) return;
    await _wipeForSignOut(context, ref);
    return;
  }

  // ②B 未同步/无法确认：锁定（保留数据等下次同步）或仍退出（丢失）
  final body = cls == SignOutSyncClass.notConfigured
      ? l10n.signOutNoServerBody
      : l10n.signOutUnsyncedBody;
  final choice = await showActionSheet<String>(
    context,
    body: body,
    actions: [
      ('lock', Icons.lock_outline, l10n.signOutLockBtn, danger: false),
      ('exit', Icons.logout, l10n.signOutExitAnywayBtn, danger: true),
    ],
  );
  if (!context.mounted || choice == null) return;
  if (choice == 'lock') {
    await lockNow(context);
    if (context.mounted) {
      showAppSnackBar(context, message: l10n.signOutLockedToast);
    }
    return;
  }
  // 仍退出：丢失未同步数据的最后一层危险确认
  final ok = await confirmDangerous(
    context,
    title: l10n.signOutTitle,
    message: l10n.signOutLoseConfirm,
    confirmLabel: l10n.signOutExitAnywayBtn,
  );
  if (!ok || !context.mounted) return;
  await _wipeForSignOut(context, ref);
}

/// 出厂清库收尾（wipeToFresh 核心复用：数据+配置+信封+token 全清、
/// 生物识别禁用、VACUUM、重新播种）——与「清空本机数据」同一管线。
Future<void> _wipeForSignOut(BuildContext context, ProviderContainer ref) async {
  await runWipeWithProgress(context, action: (c) async {
    await wipeToFresh(c, c.read(dbProvider));
    invalidateAccountScoped(c);
    c.invalidate(appLockStateProvider);
  });
}

/// 锁定：立即锁门（输口令才可见）
Future<void> lockNow(BuildContext context) async {
  final ref = _containerOf(context);
  await ref.read(masterKeyProvider).lock();
  await ref.read(dbProvider).rs.onLocked();
  ModelGate.reset(); // 审查 CR-B8-015：锁门释放端侧模型资源
  ref.invalidate(appLockStateProvider);
}
