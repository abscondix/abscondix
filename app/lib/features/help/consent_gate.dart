/// 首次启动同意门（2026-11-22 合规批）。
///
/// 三层防线之首：首次启动（总括同意）→ 注册（明确勾选）→ 健康域（单独同意）。
/// 本组件在 home_shell 首帧渲染前拦截：
/// - meta `consent_version` 存在 → 已同意，直通
/// - 不存在 → 显示同意门（不可跳过）
///   · 同意 → 记录版本+时间戳到 meta → 进入 App
///   · 不同意 → 二次确认 → 仍不同意 → 退出应用
///
/// 健康域单独同意（PIPL §29）不在此处捆绑——健康域首次进入时
/// 独立弹窗（health_page.dart _ConsentGate 已有，本批增强记录时间戳）。
library;

import 'package:flutter/material.dart';

import '../../core/exit_app.dart' show exitApp;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/time.dart' show nowUtcIso;
import '../../core/design_tokens.dart' show DtRadius;
import '../../core/env.dart' show isInTestEnv, kScreenshotMode;
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../ledger/providers.dart' show dbProvider;
import 'help_pages.dart' show PrivacyPolicyPage, TermsPage;

/// 当前同意版本（隐私政策更新时递增 → 老用户重新弹同意门）
const String kConsentVersion = '2026-12-01';

/// 同意门状态 Provider（测试环境旁路——不拦测试；同意门专项测试直测 Widget）
final consentGateProvider = FutureProvider<bool>((ref) async {
  // 测试/截图模式旁路（2026-11-22 合规批：不阻断既有测试链）
  if (isInTestEnv || kScreenshotMode) return true;
  final db = ref.watch(dbProvider);
  final v = await db.getMeta('consent_version');
  return v == kConsentVersion;
});

/// 同意门组件（不可跳过——build 返回 null 表示已同意）
class ConsentGate extends ConsumerStatefulWidget {
  const ConsentGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ConsentGate> createState() => _ConsentGateState();
}

class _ConsentGateState extends ConsumerState<ConsentGate> {
  bool _showDisagreeConfirm = false;

  @override
  Widget build(BuildContext context) {
    // 三态：null=加载中 / true=已同意 / false=未同意（拦——显示同意门）。
    // 加载中渲染轻量等待页而非 child（2026-11-24 e2e 实锚：提前挂载
    // HomeShell，解析出未同意时整树拔除——子树 await 后的 ref 使用撞
    // dispose，console 报 "Cannot use ref after the widget was disposed"；
    // 且同意前挂全 shell 也有合规观感问题——数据层不应先于同意启动）
    final agreed = ref.watch(consentGateProvider).valueOrNull;
    if (agreed == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (agreed == false) return _gate(context);
    return widget.child;
  }

  Widget _gate(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = context.tokens;

    if (_showDisagreeConfirm) {
      return Scaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: contentMaxWidth()),
            child: Padding(
              padding: EdgeInsets.all(sectionPadding()),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.privacy_tip_outlined,
                      size: iconSizeHero(), color: tokens.textTertiary),
                  SizedBox(height: blockGap()),
                  Text(l10n.consentGateDisagreeTitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: fontSizeTitle(),
                          fontWeight: FontWeight.w600)),
                  SizedBox(height: rowGap()),
                  Text(l10n.consentGateDisagreeBody,
                      textAlign: TextAlign.center,
                      style: textBodySecondary(context)),
                  SizedBox(height: blockGap()),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    TextButton(
                      onPressed: () =>
                          setState(() => _showDisagreeConfirm = false),
                      child: Text(l10n.consentGateDisagreeRetry),
                    ),
                    SizedBox(width: formGap()),
                    FilledButton.tonalIcon(
                      icon: const Icon(Icons.exit_to_app, size: 18),
                      label: Text(l10n.consentGateExit),
                      onPressed: () => exitApp(),
                    ),
                  ]),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: contentMaxWidth()),
          child: ListView(
            shrinkWrap: true,
            padding: EdgeInsets.all(sectionPadding()),
            children: [
              // 图标 + 标题
              Icon(Icons.lock_outline,
                  size: iconSizeHero(), color: Theme.of(context).colorScheme.primary),
              SizedBox(height: fineGap()),
              Text(l10n.consentGateTitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: fontSizeTitle(), fontWeight: FontWeight.w600)),
              SizedBox(height: blockGap()),

              // 隐私要点
              _section(context, l10n.consentGatePrivacy, tokens),
              _point(context, l10n.consentGateP1, Icons.check_circle_outline),
              _point(context, l10n.consentGateP2, Icons.block_outlined),
              _point(context, l10n.consentGateP3, Icons.medical_services_outlined),
              SizedBox(height: rowGap()),

              // E2EE 警告
              _section(context, l10n.consentGateWarn, tokens),
              Container(
                padding: EdgeInsets.all(formGap()),
                decoration: BoxDecoration(
                  color: context.tokens.warningSoft,
                  borderRadius: BorderRadius.circular(DtRadius.card),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.warning_amber_rounded,
                        size: fontSizeTitle(), color: context.tokens.warning),
                    SizedBox(width: formGap()),
                    Expanded(
                        child: Text(l10n.consentGateWarnBody,
                            style: textBody(context))),
                  ],
                ),
              ),
              SizedBox(height: rowGap()),

              // 链接
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                TextButton.icon(
                  icon: const Icon(Icons.privacy_tip_outlined, size: 16),
                  label: Text(l10n.consentGatePrivacyLink),
                  onPressed: () => _push(context, const PrivacyPolicyPage()),
                ),
                SizedBox(width: tightGap()),
                TextButton.icon(
                  icon: const Icon(Icons.article_outlined, size: 16),
                  label: Text(l10n.consentGateTermsLink),
                  // 用户协议独立全文页（2026-12-06 批：原错指向收集清单——
                  // 同意门链接的文档缺位，上线前补齐）
                  onPressed: () => _push(context, const TermsPage()),
                ),
              ]),
              SizedBox(height: blockGap()),

              // 按钮
              FilledButton(
                style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48)),
                onPressed: () => _agree(context),
                child: Text(l10n.consentGateAgree),
              ),
              SizedBox(height: fineGap()),
              TextButton(
                onPressed: () =>
                    setState(() => _showDisagreeConfirm = true),
                child: Text(l10n.consentGateDisagree),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _section(BuildContext context, String title, dynamic tokens) {
    return Padding(
      padding: EdgeInsets.only(bottom: fineGap()),
      child: Text(title,
          style: TextStyle(
              fontSize: fontSizeBase(),
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.primary)),
    );
  }

  Widget _point(BuildContext context, String text, IconData icon) {
    return Padding(
      padding: EdgeInsets.only(bottom: fineGap(), left: formGap()),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: fontSizeBase(), color: context.tokens.successBright),
          SizedBox(width: fineGap()),
          Expanded(child: Text(text, style: textBodySecondary(context))),
        ],
      ),
    );
  }

  Future<void> _push(BuildContext context, Widget page) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => page),
    );
  }

  Future<void> _agree(BuildContext context) async {
    final db = ref.read(dbProvider);
    await db.setMeta('consent_version', kConsentVersion);
    await db.setMeta('consent_at', nowUtcIso()); // 2026-12-06 深审修复：UTC 定长（原本地时间）
    ref.invalidate(consentGateProvider);
  }
}
