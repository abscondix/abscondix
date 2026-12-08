/// E2EE 设置区：启用 / 恢复密钥 / 改口令。
///
/// 密钥生命周期（H1，无解锁仪式）：口令只出现在密钥事件——初次配置 /
/// 新设备加入（恢复密钥）/ 备份恢复 / 修改口令；配置完成后同步/备份
/// 零额外点击。DEK 常驻本机安全存储，App 内无锁定 UI。
library;

import 'dart:async';

import '../../core/clipboard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/crypto/bip39.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../l10n/app_localizations.dart';
import 'sync_providers.dart';

/// 启用 E2EE（2026-09-21 兜底入口公开化：仅"配置了账号但未启用"异常态的
/// 最后自救口——正常流程注册/更换自动启用，UI 常规不可见）
Future<void> showE2eeEnable(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;
  final r = await _e2eePassDialog(context, l10n,
      confirm: true, title: l10n.e2eeEnableBtn, hint: l10n.e2eeEnableDesc);
  if (r == null || !context.mounted) return;
  final out = await ref
      .read(e2eeServiceProvider)
      .enable(r.$1, lang: _recoveryLangOf(context));
  if (!context.mounted) return;
  showAppSnackBar(context,
      message: out.ok
          ? l10n.e2eeEnabledToast
          : (out.error == null ? '?' : errorMessageOf(l10n, out.error!)),
      isError: !out.ok);
  if (out.ok) {
    // 启用成功即刷新 E2EE 域缓存（2026-09-24：否则状态卡/二维码门读到启用前
    // 的过期 false——注册流实锚同根）
    ref.invalidate(e2eeOnProvider);
    ref.invalidate(lockAvailableProvider);
    ref.invalidate(e2eeBadCipherProvider);
    ref.invalidate(recoveryEnvelopeStatusProvider);
    if (out.recoveryCode != null) {
      await showRecoveryCodeDialog(context, l10n, out.recoveryCode!,
          lang: out.recoveryLang);
    }
    if (out.recoveryWarning != null && context.mounted) {
      showAppSnackBar(context,
          message: out.recoveryWarning!, isError: true);
    }
  }
}

/// 当前 locale → BIP39 词表语言（首期 zh-Hans / en，架构可扩）。
String _recoveryLangOf(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'zh' ? 'zh-Hans' : 'en';

/// 恢复码展示（只显示一次；复制后 30s 若剪贴板仍是该码则清空）。
Future<void> showRecoveryCodeDialog(
  BuildContext context,
  AppLocalizations l10n,
  String code, {
  String lang = 'en',
}) async {
  final parts = code.split(' ');
  await showKeyboardSafeDialog<void>(
    context: context,
    builder: (dctx) => AlertDialog(
      title: Text(l10n.accRecoveryTitle),
      content: SizedBox(
        width: dialogWidth(),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < parts.length; i++)
                Padding(
                  padding: EdgeInsets.only(bottom: fineGap()),
                  child: Row(
                    children: [
                      SizedBox(
                        width: accountStatusLabelWidth() / 2,
                        child: Text('${i + 1}.',
                            style: textCaption(context)),
                      ),
                      Expanded(
                        child: SelectableText(
                          parts[i],
                          style: TextStyle(fontSize: fontSizeMd()),
                        ),
                      ),
                    ],
                  ),
                ),
              SizedBox(height: formGap()),
              Text(l10n.accRecoveryHint, style: textCaption(context)),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () async {
            // 2026-10-22 抽象批：改走剪贴板统一件（原内联 30s 清空=旧条件式，
            // 后台读取被拦时密码残留——CR-B5-001 语义统一收口）
            await copyToClipboard(code,
                sensitive: true,
                toastMessage: l10n.accRecoveryCopied,
                context: dctx);
          },
          child: Text(l10n.accRecoveryCopy),
        ),
        TextButton(
          onPressed: () {
            // 2026-10-22 用户实锚：验证弹层直接叠在展示层上，遮罩半透明，
            // 底下 12 词「变灰仍可读」——照着原文抄=验证失去意义。先关展示
            // 层再进验证（看与输永不同屏）；输错可经确认重显一次。
            Navigator.pop(dctx);
            _verifyRecoveryTranscription(context, l10n, code, lang);
          },
          child: Text(l10n.accRecoveryVerify),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dctx),
          child: Text(l10n.accRecoveryDone),
        ),
      ],
    ),
  );
}

/// 可选抄录验证：重输 12 词，BIP39 归一化后与展示码逐词比较。
/// （2026-10-22 遮蔽批：验证表单在展示层关闭后才弹出——原文不可见；
/// 输错时询问是否重显一次核对，成功者无需再看。）
Future<void> _verifyRecoveryTranscription(BuildContext context,
    AppLocalizations l10n, String expected, String lang) async {
  final r = await showPromptForm(
    context,
    title: l10n.accRecoveryVerifyTitle,
    body: l10n.accRecoveryVerifyHint,
    fields: [
      PromptField(l10n.accRecoveryCodeLabel,
          multiline: true, autofocus: true),
    ],
  );
  if (r is! List || r.isEmpty || !context.mounted) return;
  var ok = false;
  try {
    final canonical = await Bip39.normalize(r[0].toString(), lang: lang);
    ok = canonical == expected;
  } on Bip39Exception {
    ok = false;
  }
  if (!context.mounted) return;
  showAppSnackBar(context,
      message: ok ? l10n.accRecoveryVerifyOk : l10n.accRecoveryVerifyFail,
      isError: !ok);
  if (ok) return;
  final again = await confirmDialog(
    context,
    title: l10n.accRecoveryVerifyFailRetryTitle,
    message: l10n.accRecoveryVerifyFailRetry,
    confirmLabel: l10n.accRecoveryVerifyReshow,
  );
  if (again && context.mounted) {
    await showRecoveryCodeDialog(context, l10n, expected, lang: lang);
  }
}

/// 修改主口令（2026-09-21 挪账号管理块入口）：当前口令+新口令两框 →
/// changePassphrase（信封重裹+全库重密钥）。任何 ref 来源可调。
Future<void> showE2eeChangePass(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;
  final r = await _e2eePassDialog(context, l10n,
      confirm: false, title: l10n.e2eeChangePassBtn, changeMode: true);
  if (r == null) return;
  final out = await ref
      .read(e2eeServiceProvider)
      .changePassphrase(r.$1, r.$2 ?? r.$1);
  if (!context.mounted) return;
  showAppSnackBar(context,
      message: out.ok
          ? l10n.e2eePassChanged
          : (out.error == null ? '?' : errorMessageOf(l10n, out.error!)),
      isError: !out.ok);
}

/// 恢复密钥（2026-09-24 多设备同步事故入口回归）：主口令解锁 / 恢复码恢复
/// 两条路径。主口令路径沿用 resumeWithPassphrase（本地失败回退 server 信封）；
/// 恢复码路径（2026-10-20）用 12 词解 DEK 后设新主口令。
Future<void> showE2eeResume(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;
  final choice = await showActionSheet<String>(context, actions: [
    ('pass', Icons.password_outlined, l10n.accE2eeRecoverBtn, danger: false),
    ('recovery', Icons.restore_outlined, l10n.accRecoveryUse, danger: false),
  ]);
  if (choice == null || !context.mounted) return;
  if (choice == 'recovery') {
    await recoverWithRecoveryCode(context, ref);
  } else {
    await _resumeWithPass(context, ref);
  }
}

Future<void> _resumeWithPass(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;
  final r = await _e2eePassDialog(context, l10n,
      confirm: false, title: l10n.accE2eeRecoverTitle, hint: l10n.accE2eeRecoverHint);
  if (r == null) return;
  // 2026-10-20 实锚：本机有一把能解本地信封的 DEK（但已与服务器分叉）时，
  // resumeWithPassphrase 会「本地解锁成功」直接返回，永不 adopt 服务器信封
  // ——用户输入正确主口令仍报 badCipher。此恢复入口必须**服务器优先**。
  final out = await ref.read(e2eeServiceProvider).adoptFromServer(r.$1);
  if (!context.mounted) return;
  showAppSnackBar(context,
      message: out.ok
          ? l10n.accE2eeRecoverDone
          : (out.error == null ? '?' : errorMessageOf(l10n, out.error!)),
      isError: !out.ok);
  if (!out.ok) return;
  ref.invalidate(e2eeBadCipherProvider);
  ref.invalidate(e2eeOnProvider);
  ref.invalidate(recoveryEnvelopeStatusProvider);
  // 恢复后立即同步：拉全对端数据 + 补推本机积压脏行
  unawaited(ref.read(syncNotifierProvider.notifier).sync());
}

/// 恢复码输入表单（公开统一件，2026-10-22 换号自救批）：12 词+新口令+确认，
/// 含长度/一致性校验——锁门/账户页/更换账号三入口共用（同表单不再复刻）。
/// 返回 null=取消；否则 (恢复码, 新主口令)。
Future<(String, String)?> promptRecoveryCodeForm(BuildContext context) async {
  final l10n = AppLocalizations.of(context)!;
  final r = await showPromptForm(
    context,
    title: l10n.accRecoveryUse,
    body: l10n.accRecoveryUseHint,
    fields: [
      PromptField(l10n.accRecoveryCodeLabel,
          multiline: true, autofocus: true),
      PromptField(l10n.accRecoveryNewPass, obscure: true),
      PromptField(l10n.accRecoveryNewPassConfirm, obscure: true),
    ],
  );
  if (r is! List || r.length < 3 || !context.mounted) return null;
  final code = r[0].toString().trim();
  final pass = r[1].toString();
  final confirm = r[2].toString();
  if (pass.length < 8) {
    showAppSnackBar(context, message: l10n.e2eePassLabel, isError: true);
    return null;
  }
  if (pass != confirm) {
    showAppSnackBar(context,
        message: l10n.accRecoveryPassMismatch, isError: true);
    return null;
  }
  return (code, pass);
}

/// 用恢复码恢复（2026-10-22 公开：解锁门自救口——口令忘+锁定场景原先
/// 被锁在门外，恢复码承诺落空）。输入 12 词 → 解 DEK → 设新主口令。
Future<void> recoverWithRecoveryCode(
    BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;
  final form = await promptRecoveryCodeForm(context);
  if (form == null || !context.mounted) return;
  final (code, pass) = form;
  final out = await ref
      .read(e2eeServiceProvider)
      .adoptWithRecoveryCode(mnemonic: code, newPassphrase: pass);
  if (!context.mounted) return;
  showAppSnackBar(context,
      message: out.ok
          ? l10n.accRecoveryRestored
          : (out.error == null ? '?' : errorMessageOf(l10n, out.error!)),
      isError: !out.ok);
  if (!out.ok) return;
  ref.invalidate(e2eeBadCipherProvider);
  ref.invalidate(e2eeOnProvider);
  ref.invalidate(recoveryEnvelopeStatusProvider);
  unawaited(ref.read(syncNotifierProvider.notifier).sync());
}

/// 生成/重新生成恢复码（账号页入口；需当前主口令验证）。
Future<void> showE2eeRecoveryCode(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;
  final has = await ref.read(masterKeyProvider).hasRecoveryEnvelope;
  if (!context.mounted) return;
  if (has) {
    // 2026-10-21 用户实锚：入口文案「恢复码」容易被理解为查看已有恢复码。
    // 恢复码明文只在生成成功时展示一次，服务器只有加密信封；这里先讲清
    // “任何设备都无法再次查看”，把重新生成作为显式二次确认。
    final ok = await confirmDialog(
      context,
      title: l10n.accRecoveryEntry,
      message:
          '${l10n.accRecoveryCannotView}\n\n${l10n.accRecoveryRegenConfirm}',
      confirmLabel: l10n.accRecoveryRegenerate,
    );
    if (!ok || !context.mounted) return;
  }
  final r = await _e2eePassDialog(context, l10n,
      confirm: false,
      title: l10n.accRecoveryNeedPass,
      hint: l10n.accRecoveryHint);
  if (r == null || !context.mounted) return;
  final out = await ref
      .read(e2eeServiceProvider)
      .regenerateRecoveryCode(r.$1, lang: _recoveryLangOf(context));
  if (!context.mounted) return;
  if (!out.ok) {
    showAppSnackBar(
        context,
        message: out.error == null ? '?' : errorMessageOf(l10n, out.error!),
        isError: true);
    return;
  }
  ref.invalidate(recoveryEnvelopeStatusProvider);
  if (out.recoveryCode != null) {
    await showRecoveryCodeDialog(context, l10n, out.recoveryCode!,
        lang: out.recoveryLang);
  }
  if (out.recoveryWarning != null && context.mounted) {
    showAppSnackBar(context, message: out.recoveryWarning!, isError: true);
  }
}

/// 口令弹层（顶层共用件）：changeMode=当前+新两框；confirm=新口令两遍确认。
/// 控制器由 [_E2eePassDialog] 的 State 自持，退出动画播完才 dispose
/// （2026-10-19 同模式治理：原函数内建 controller+await 后 dispose=debug 红屏）。
Future<(String, String?)?> _e2eePassDialog(BuildContext context,
    AppLocalizations l10n,
    {required bool confirm,
    required String title,
    String? hint,
    bool changeMode = false}) {
  //（2026-11-12 全屏铺开批⑧：口令表单全屏——敏感输入不落中途态）
  final guard = FormCloseGuard();
  return showFormSheet<(String, String?)?>(
    context: context,
    fullscreen: true,
    fullscreenTitle: title,
    onWillClose: guard.intercept,
    builder: (_) => _E2eePassDialog(
      l10n: l10n,
      confirm: confirm,
      title: title,
      hint: hint,
      changeMode: changeMode,
      closeGuard: guard,
    ),
  );
}

class _E2eePassDialog extends StatefulWidget {
  const _E2eePassDialog({
    required this.l10n,
    required this.confirm,
    required this.title,
    this.hint,
    required this.changeMode,
    this.closeGuard,
  });

  final AppLocalizations l10n;
  final bool confirm;
  final String title;
  final String? hint;
  final bool changeMode;

  /// 全屏壳返回守卫（2026-11-12 铺开批⑧）。口令已输=dirty。
  final FormCloseGuard? closeGuard;

  @override
  State<_E2eePassDialog> createState() => _E2eePassDialogState();
}

class _E2eePassDialogState extends State<_E2eePassDialog> {
  late final TextEditingController _p1 = TextEditingController();
  late final TextEditingController _p2 = TextEditingController();
  late final TextEditingController _p3 = TextEditingController();

  bool get _dirty =>
      _p1.text.isNotEmpty || _p2.text.isNotEmpty || _p3.text.isNotEmpty;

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
    if (await _confirmClose() && mounted) Navigator.pop(context, null);
  }

  @override
  void initState() {
    super.initState();
    widget.closeGuard?.bind(_confirmClose);
  }

  @override
  void dispose() {
    widget.closeGuard?.unbind();
    _p1.dispose();
    _p2.dispose();
    _p3.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    // 2026-10-20 弹层统一批：口令输入属表单——AlertDialog 窄屏/键盘态
    // 易裁切，统一走 FormSheet（滚动 + 键盘避让 + 动作区常驻）。
    return FormSheet(
      // 全屏铺开批⑧：标题已上移壳 AppBar
      title: widget.closeGuard == null ? Text(widget.title) : null,
      actions: [
        TextButton(onPressed: _requestClose, child: Text(l10n.cancel)),
        FilledButton(
          onPressed: () {
            final a = _p1.text;
            final b = _p2.text;
            final c = _p3.text;
            if (a.isEmpty) return;
            if (widget.confirm && !widget.changeMode && a != c) return;
            if (widget.changeMode && (b.isEmpty || a == b)) return;
            Navigator.pop(context, (a, b.isEmpty ? null : b));
          },
          child: Text(l10n.confirm),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.hint != null)
            Text(widget.hint!, style: textCaption(context)),
          if (widget.hint != null) SizedBox(height: formGap()),
          ObscureField(
            controller: _p1,
            label: reqMark(widget.changeMode
                ? l10n.e2eeOldPassLabel
                : l10n.e2eePassLabel),
          ),
          SizedBox(height: formGap()),
          if (widget.changeMode) ...[
            // 修改口令：当前口令 + 新口令（两框）
            ObscureField(
                controller: _p2, label: reqMark(l10n.e2eeNewPassLabel)),
          ],
          if (widget.confirm && !widget.changeMode)
            // 首次启用：主口令 + 再输一遍确认（两框）
            ObscureField(
                controller: _p3,
                label: reqMark(l10n.e2eePassConfirmLabel)),
        ],
      ),
    );
  }
}
