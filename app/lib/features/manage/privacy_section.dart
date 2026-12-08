/// 隐私防线区（P2.5 包5 + H3 BYOK）：HIBP 邮箱泄露查询（BYOK 端直发，
/// Abscondix服务器不经手）+ 隐私评分+ 评分卡（分/三大扣分/复测对比/缺维标注，截图友好布局）。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/crypto/key_vault.dart';
import '../../core/privacy/hibp.dart';
import '../../core/privacy/score_engine.dart';
import '../../core/theme.dart';
import '../../core/time.dart';
import '../../core/ui.dart';
import '../../l10n/app_localizations.dart';
import '../ledger/providers.dart' show dbProvider;

class PrivacySection extends ConsumerStatefulWidget {
  const PrivacySection({
    super.key,
    this.hibpClientFactory,
    this.hibpKeyOverride,
  });

  /// 测试注入：HIBP 客户端工厂（null=生产 HTTP 实现）
  final HibpClient Function(String apiKey)? hibpClientFactory;

  /// 测试注入：HIBP key 覆盖（null=从安全存储读）
  final String? hibpKeyOverride;

  @override
  ConsumerState<PrivacySection> createState() => _PrivacySectionState();
}

class _PrivacySectionState extends ConsumerState<PrivacySection> {
  List<String> _emails = [];
  final Map<String, BreachCheckResult> _breaches = {};
  final _emailCtrl = TextEditingController();
  final _authCtrl = TextEditingController();
  final _keyCtrl = TextEditingController();
  String? _hibpKey; // BYOK：null=未配置（泄露维缺省）

  int? _deviceLevel;
  final Map<String, bool> _behavior = {};
  bool _bonus = false;
  ScoreResult? _score;
  int? _lastTotal;
  bool _checking = false;

  final HibpKeyStore _keyStore = HibpKeyStore(PlatformKeyVault());

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final db = ref.read(dbProvider);
    final watchlist = EmailWatchlist(
      () => db.getMeta('hibp_emails'),
      (v) => db.setMeta('hibp_emails', v),
    );
    _emails = await watchlist.load();
    final last = await db.getMeta('privacy_last_score');
    _hibpKey = widget.hibpKeyOverride ?? await _keyStore.read();
    if (mounted) {
      setState(() {
        _lastTotal = last == null ? null : int.tryParse(last);
      });
    }
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _authCtrl.dispose();
    _keyCtrl.dispose();
    super.dispose();
  }

  EmailWatchlist _watchlist() {
    final db = ref.read(dbProvider);
    return EmailWatchlist(
      () => db.getMeta('hibp_emails'),
      (v) => db.setMeta('hibp_emails', v),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // UI 重构二期批1（2026-10-17）：块卡化——ManageGroupCard（卡头=块头）
    return ManageGroupCard(
      title: l10n.pvSection,
      children: [
        Padding(
          padding: EdgeInsets.all(tightGap() + 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 应急包入口已升设置中心「应急与安全」组一级行
              // （2026-10-09 统一验收批——原埋隐私防线下两层，IA §4 本意）
              _emailBlock(context, l10n),
              SizedBox(height: blockGap()),
              if (_score != null) ...[
                _scoreCard(context, l10n, _score!),
                SizedBox(height: blockGap()),
              ],
              _questionnaire(context, l10n),
            ],
          ),
        ),
      ],
    );
  }


  // ---- 邮箱泄露查询（S5.1） ----
  Widget _emailBlock(BuildContext context, AppLocalizations l10n) {
    final tokens = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.pvBreachTitle,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        SizedBox(height: fineGap()),
        Text(l10n.pvBreachDesc, style: textCaption(context)),
        SizedBox(height: formGap()),
        _keyBlock(context, l10n),
        SizedBox(height: formGap()),
        for (final e in _emails)
          AppListTile(
            icon: _breaches[e] == null
                ? Icons.mail_outline
                : (_breaches[e]!.breachCount > 0
                      ? Icons.warning_amber_outlined
                      : Icons.verified_outlined),
            title: e,
            titleStyle: textBody(context),
            iconColor:
                _breaches[e]?.breachCount != null &&
                    _breaches[e]!.breachCount > 0
                ? tokens.dangerBright
                : tokens.success,
            dense: true,
            contentPadding: EdgeInsets.zero,
            subtitle: Text(
              _breaches[e] == null
                  ? l10n.pvNotChecked
                  : l10n.pvBreachCount(_breaches[e]!.breachCount),
              style: TextStyle(
                fontSize: fontSizeXs(),
                color: tokens.textTertiary,
                fontFeatures: kTabularNums,
              ),
            ),
            trailing: IconButton(
              icon: Icon(Icons.close, size: fontSizeTitle()),
              onPressed: () async {
                _emails = await _watchlist().remove(e);
                setState(() {});
              },
            ),
            onTap: () => _checkOne(e),
          ),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _emailCtrl,
                decoration: InputDecoration(
                  labelText: l10n.pvAddEmailLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            SizedBox(width: formGap()),
            OutlinedButton(onPressed: _addEmail, child: Text(l10n.pvAdd)),
          ],
        ),
        if (_emails.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(top: formGap()),
            child: FilledButton.tonal(
              onPressed: _checking ? null : _checkAll,
              child: _checking
                  ? SizedBox(
                      width: progressSize(),
                      height: progressSize(),
                      child: const CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.pvCheckAll),
            ),
          ),
      ],
    );
  }

  /// BYOK key 配置块（H3）：key 存本机安全存储；查询直连 HIBP，Abscondix服务器不经手。
  Widget _keyBlock(BuildContext context, AppLocalizations l10n) {
    final tokens = context.tokens;
    final configured = _hibpKey != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              configured ? Icons.vpn_key_outlined : Icons.vpn_key_off_outlined,
              size: fontSizeTitle(),
              color: configured ? tokens.success : tokens.warning,
            ),
            SizedBox(width: fineGap()),
            Expanded(
              child: Text(
                configured ? l10n.pvKeyOn : l10n.pvKeyOff,
                style: TextStyle(
                  fontSize: fontSizeSm(),
                  color: configured ? tokens.success : tokens.warning,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: fineGap()),
        Text(l10n.pvKeyHint, style: textCaption(context)),
        SizedBox(height: fineGap()),
        Row(
          children: [
            Expanded(
              child: ObscureField(controller: _keyCtrl, label: l10n.pvKeyLabel),
            ),
            SizedBox(width: formGap()),
            OutlinedButton(
              onPressed: () async {
                final k = _keyCtrl.text.trim();
                if (k.isEmpty) return;
                await _keyStore.save(k);
                _keyCtrl.clear();
                if (mounted) setState(() => _hibpKey = k);
              },
              child: Text(l10n.pvKeySave),
            ),
            if (configured) SizedBox(width: formGap()),
            if (configured)
              OutlinedButton(
                onPressed: () async {
                  await _keyStore.clear();
                  if (mounted) {
                    setState(() {
                      _hibpKey = null;
                      _breaches.clear();
                    });
                  }
                },
                child: Text(l10n.pvKeyClear),
              ),
          ],
        ),
      ],
    );
  }

  Future<void> _addEmail() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final updated = await _watchlist().add(_emailCtrl.text);
      if (!mounted) return; // CR-B2-011：await 后守卫
      _emails = updated;
      _emailCtrl.clear();
      setState(() {});
    } on HibpException catch (e) {
      if (!mounted) return;
      // 审查 B5-013：错误码统一出口（不再直接透出硬编码中文）
      showAppSnackBar(context, message: errorMessageOf(l10n, e), isError: true);
    }
  }

  Future<void> _checkOne(String email) async {
    final l10n = AppLocalizations.of(context)!;
    if (_hibpKey == null) {
      // 无 key 降级（H3 AC）：不发起查询，引导申请；评分泄露维缺省
      showAppSnackBar(context, message: l10n.pvNoKey);
      return;
    }
    if (!mounted) return;
    setState(() => _checking = true);
    final client =
        widget.hibpClientFactory?.call(_hibpKey!) ??
        HibpAccountClient(_hibpKey!);
    try {
      final r = await client.queryAccount(email);
      if (mounted) setState(() => _breaches[email] = r);
    } on HibpException catch (e) {
      if (mounted) {
        // 审查 B5-013：HibpException 收编 AppException 后走统一错误码出口
        showAppSnackBar(
          context,
          message: l10n.pvCheckFailed(errorMessageOf(l10n, e)),
          isError: true,
        );
      }
    } catch (e) {
      // CR-B2-001：网络层异常（ClientException/SocketException/Timeout 等）
      // 不得静默逃逸——旧实现只捕 HibpException，异常穿透未 await 的 future，
      // 用户「点击无反应」且后续邮箱不再查询
      if (mounted) {
        showAppSnackBar(
          context,
          message: l10n.pvCheckFailed(errorMessageOf(l10n, e)),
          isError: true,
        );
      }
    } finally {
      client.close(); // CR-B5-005：一次性客户端释放 keep-alive 连接
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _checkAll() async {
    for (final e in _emails) {
      if (!mounted) return; // CR-B2-011：循环 await 期间可 dispose
      await _checkOne(e);
    }
  }

  // ---- 问卷（S5.2 输入面） ----
  Widget _questionnaire(BuildContext context, AppLocalizations l10n) {
    final behaviorIds = [
      ('email2fa', l10n.pvQEmail2fa),
      ('passwordManager', l10n.pvQPasswordManager),
      ('autolock', l10n.pvQAutolock),
      ('backupHabit', l10n.pvQBackupHabit),
      ('publicWifi', l10n.pvQPublicWifi),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.pvQuizTitle,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        SizedBox(height: formGap()),
        TextField(
          controller: _authCtrl,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: l10n.pvQAuthCount,
            border: const OutlineInputBorder(),
          ),
        ),
        SizedBox(height: formGap()),
        Text(l10n.pvQDeviceLevel, style: textCaption(context)),
        SizedBox(height: fineGap()),
        RadioGroup<int>(
          groupValue: _deviceLevel ?? -1,
          onChanged: (v) => setState(() => _deviceLevel = v),
          child: Column(
            children: [
              for (var lv = 0; lv <= 3; lv++)
                RadioListTile(
                  value: lv,
                  title: Text(switch (lv) {
                    0 => l10n.pvDevLevel0,
                    1 => l10n.pvDevLevel1,
                    2 => l10n.pvDevLevel2,
                    _ => l10n.pvDevLevel3,
                  }, style: textBody(context)),
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                ),
            ],
          ),
        ),
        for (final (id, label) in behaviorIds)
          SwitchListTile(
            value: _behavior[id] ?? false,
            onChanged: (v) => setState(() => _behavior[id] = v),
            title: Text(label, style: textBody(context)),
            contentPadding: EdgeInsets.zero,
            dense: true,
          ),
        SwitchListTile(
          value: _bonus,
          onChanged: (v) => setState(() => _bonus = v),
          title: Text(l10n.pvQBonus, style: textBody(context)),
          contentPadding: EdgeInsets.zero,
          dense: true,
        ),
        SizedBox(height: formGap()),
        FilledButton(onPressed: _compute, child: Text(l10n.pvCompute)),
      ],
    );
  }

  Future<void> _compute() async {
    final db = ref.read(dbProvider);
    final rules = await loadScoreRules();
    final breachTotal = _breaches.values.fold<int>(
      0,
      (a, b) => a + b.breachCount,
    );
    final input = ScoreInput(
      breachCount: _breaches.isEmpty ? null : breachTotal,
      activeAuthCount: _authCtrl.text.isEmpty
          ? null
          : int.tryParse(_authCtrl.text),
      deviceSelfLevel: _deviceLevel,
      behaviorPassed: Map<String, bool>.from(_behavior),
      hasBackupCopy: _bonus,
    );
    final score = computeScore(rules, input);
    await db.setMeta('privacy_last_score', score.total.toString());
    await db.setMeta('privacy_last_at', nowUtcIso());
    if (mounted) setState(() => _score = score);
  }

  // ---- 评分卡 ----
  Widget _scoreCard(
    BuildContext context,
    AppLocalizations l10n,
    ScoreResult s,
  ) {
    final tokens = context.tokens;
    final gradeColor = switch (s.grade) {
      'excellent' => tokens.success,
      'good' => tokens.info,
      'pass' => tokens.warning,
      _ => tokens.dangerBright,
    };
    return Container(
      padding: EdgeInsets.all(sectionPadding()),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(radiusCard()),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${s.total}',
                style: TextStyle(
                  fontSize: fontSizeDisplay(),
                  fontWeight: FontWeight.w700,
                  color: gradeColor,
                  fontFeatures: kTabularNums,
                ),
              ),
              SizedBox(width: tightGap()),
              Padding(
                padding: EdgeInsets.only(bottom: fineGap()),
                child: Text(
                  '/100 · ${_gradeLabel(l10n, s.grade)}',
                  style: TextStyle(
                    fontSize: fontSizeBase(),
                    color: tokens.textTertiary,
                  ),
                ),
              ),
            ],
          ),
          if (_lastTotal != null && _lastTotal != s.total)
            Padding(
              padding: EdgeInsets.only(top: fineGap()),
              child: Text(
                l10n.pvCompare(_lastTotal.toString(), s.total.toString()),
                style: TextStyle(
                  fontSize: fontSizeSm(),
                  color: s.total >= _lastTotal!
                      ? tokens.success
                      : tokens.dangerBright,
                  fontFeatures: kTabularNums,
                ),
              ),
            ),
          SizedBox(height: formGap()),
          for (final d in s.topDeductions)
            Padding(
              padding: EdgeInsets.only(bottom: fineGap()),
              child: Row(
                children: [
                  SizedBox(
                    width: detailLabelWidth() + sectionPadding(),
                    child: Text(
                      _dimLabel(l10n, d.dimensionKey),
                      style: textCaption(context),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '-${d.amount} · ${_reasonLabel(l10n, d.reasonCode)}',
                      style: TextStyle(
                        fontSize: fontSizeSm(),
                        fontFeatures: kTabularNums,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (s.missingDimensions.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(top: fineGap()),
              child: Text(
                l10n.pvMissing(
                  s.missingDimensions.map((k) => _dimLabel(l10n, k)).join('、'),
                ),
                style: textCaption(context),
              ),
            ),
          if (s.missingDimensions.contains('breach') && _hibpKey == null)
            Padding(
              padding: EdgeInsets.only(top: fineGap()),
              child: Text(
                l10n.pvBreachMissingNoKey,
                style: textCaption(context),
              ),
            ),
          SizedBox(height: fineGap()),
          Text(
            'rules v${s.rulesVersion} · ${l10n.pvShareHint}',
            style: textCaption(context),
          ),
        ],
      ),
    );
  }

  String _gradeLabel(AppLocalizations l10n, String grade) => switch (grade) {
    'excellent' => l10n.pvGradeExcellent,
    'good' => l10n.pvGradeGood,
    'pass' => l10n.pvGradePass,
    _ => l10n.pvGradeRisk,
  };

  String _dimLabel(AppLocalizations l10n, String key) => switch (key) {
    'breach' => l10n.pvDimBreach,
    'authorization' => l10n.pvDimAuth,
    'device' => l10n.pvDimDevice,
    _ => l10n.pvDimBehavior,
  };

  String _reasonLabel(AppLocalizations l10n, String code) {
    final parts = code.split('/');
    final dim = parts[0];
    final rest = parts.length > 1 ? parts[1] : '';
    return switch ((dim, rest)) {
      ('breach', 'breaches') => l10n.pvRBreaches,
      ('breach', 'high_risk') => l10n.pvRHighRisk,
      ('authorization', _) => l10n.pvRAuth,
      ('device', _) => l10n.pvRDevice,
      ('behavior', 'email2fa') => l10n.pvQEmail2fa,
      ('behavior', 'passwordManager') => l10n.pvQPasswordManager,
      ('behavior', 'autolock') => l10n.pvQAutolock,
      ('behavior', 'backupHabit') => l10n.pvQBackupHabit,
      ('behavior', 'publicWifi') => l10n.pvQPublicWifi,
      _ => rest,
    };
  }
}
