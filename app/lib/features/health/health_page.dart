/// 健康档案域页（v1.2 P3 三件之三；2026-10-12 B 批三格；2026-10-16 2c
/// 就医拆 tab：**用药/指标/就诊/检查**四格——care 混排档案拆两格，
/// FAB 按格直派（弹层选择撤）。
/// 合规（src/oss/docs/spec-health-records.md §一）：
/// - 首开知情弹窗 = PIPL 敏感个人信息单独同意（meta `health_consent`，拒绝不建数据）；
/// - 文案只做"记录/提醒"，不做诊断/治疗，不做诊断/治疗/健康建议（医疗器械定性法）。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/time.dart' show nowUtcIso;
import '../../core/theme.dart';
import '../../features/help/consent_gate.dart' show kConsentVersion;
import '../../features/sync/account_flows.dart' show reportConsent;
import '../../features/sync/sync_providers.dart' show syncConfigProvider;
import '../../core/ui.dart'
    show DomainMenuButton, DomainMenuItem, showDomainMenuSheet;
import '../trash/trash_page.dart' show TrashScope, TrashPage;
import '../../l10n/app_localizations.dart';
import '../../home_shell.dart' show SettingsCenterPage;
import '../manage/domain_layout_editor.dart'
    show
        showDomainLayoutEditor,
        LayoutTabSpec,
        DomainTabsHost,
        domainLayoutProvider;
import '../ledger/providers.dart' show dbProvider;
import 'health_providers.dart';
import 'visits_view.dart';
import 'metrics_view.dart';
import 'meds_view.dart';
import 'exams_view.dart';

class HealthPage extends ConsumerStatefulWidget {
  const HealthPage({super.key});

  @override
  ConsumerState<HealthPage> createState() => _HealthPageState();
}

class _HealthPageState extends ConsumerState<HealthPage> {
  @override
  Widget build(BuildContext context) {
    final consent = ref.watch(healthConsentProvider).valueOrNull ?? false;
    if (!consent) return const _ConsentGate();

    final l10n = AppLocalizations.of(context)!;
    // 件⑤：布局应用/恢复/持久化全走 DomainTabsHost 统一件（禁止页面手写
    // 样板——dup 闸执法实锚）
    String labelOf(String id) => switch (id) {
          'meds' => l10n.healthTabMeds,
          'metrics' => l10n.healthTabMetrics,
          'visits' => l10n.healthTabVisits,
          _ => l10n.healthTabExams,
        };
    Widget pageOf(String id) => switch (id) {
          'meds' => const HealthMedsView(),
          'metrics' => const HealthMetricsView(),
          'visits' => const HealthVisitsView(),
          _ => const HealthExamsView(),
        };
    return Scaffold(
      // 无 AppBar（IA §1：全局条唯一顶部；一级 segmented 即域头）
      body: DomainTabsHost(
        domain: 'health',
        tabIds: kHealthTabIds,
        labelOf: labelOf,
        pageOf: pageOf,
        segProvider: healthSegProvider,
        // 域内设置 gear（八轮统一：菜单弹层形态；件⑤菜单数组化——
        // 分项序=规则：管理→功能→数据（回收站恒尾））
        trailing: DomainMenuButton(
          tooltip: l10n.healthDomainCats,
          onPressed: () => showDomainMenuSheet(context, [
            DomainMenuItem(
              icon: Icons.category_outlined,
              label: l10n.healthDomainCats,
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const SettingsCenterPage(
                      fixedSection: 'health_cats'))),
            ),
            // 件⑤：编辑布局（功能类——固定格域开放显隐/排序/默认）
            DomainMenuItem(
              icon: Icons.dashboard_outlined,
              label: l10n.layoutEditEntry,
              onTap: () async {
                final saved = await showDomainLayoutEditor(context, ref,
                    domain: 'health',
                    tabs: [
                      for (final id in kHealthTabIds)
                        LayoutTabSpec(id, labelOf(id)),
                    ]);
                if (saved) ref.invalidate(domainLayoutProvider('health'));
              },
            ),
            DomainMenuItem(
              icon: Icons.delete_outline,
              label: l10n.trashTitle,
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) =>
                      const TrashPage(scope: TrashScope.health))),
            ),
          ]),
        ),
        // 页面级 FAB 移除（交互 P1 Quick Capture 统一入口；各格空态按钮
        // 保留类型内直开）
      ),
    );
  }
}

/// 知情门页：未同意前只见本页（拒绝=不进域、不建数据；同页可再同意）
class _ConsentGate extends ConsumerWidget {
  const _ConsentGate();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = context.tokens;
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: contentMaxWidth()),
          child: ListView(
            shrinkWrap: true,
            padding: EdgeInsets.all(sectionPadding()),
            children: [
              Icon(Icons.favorite_outline, size: consentIconSize(), color: tokens.textTertiary),
              SizedBox(height: blockGap()),
              Text(l10n.healthConsentTitle,
                  textAlign: TextAlign.center,
                  style:  TextStyle(fontSize: fontSizeTitle(), fontWeight: FontWeight.w600)),
              SizedBox(height: blockGap()),
              for (final p in [
                l10n.healthConsentP1,
                l10n.healthConsentP2,
                l10n.healthConsentP3,
                l10n.healthConsentP4,
              ])
                Padding(
                  padding: EdgeInsets.only(bottom: rowGap()),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(right: fineGap()),
                        child: Icon(Icons.check_circle_outline,
                            size: fontSizeTitle(), color: tokens.successBright),
                      ),
                      Expanded(
                          child: Text(p, style:  textBody(context))),
                    ],
                  ),
                ),
              SizedBox(height: rowGap()),
              FilledButton(
                onPressed: () async {
              // 2026-11-22 合规批：记录健康同意时间戳（本地 meta + 服务端上报）
              final now = nowUtcIso(); // 2026-12-06 深审修复：原本地时间无 Z——PIPL 同意时点凭证系统性偏移 8 小时
              await ref.read(dbProvider).setMeta('health_consent', '1');
              await ref.read(dbProvider).setMeta('health_consent_at', now);
                  // 已有同步账号时上报服务端（fire-and-forget 不阻断本地）
                  _reportHealthConsent(ref, now);
                  ref.invalidate(healthConsentProvider);
                },
                child: Text(l10n.healthConsentAgree),
              ),
              SizedBox(height: formGap()),
              TextButton(
                onPressed: () {}, // 留在门页即"暂不开启"；不写任何数据
                child: Text(l10n.healthConsentLater),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 健康同意上报（fire-and-forget）：已有同步配置时上报服务端 consent_records
/// 表存证（无账号=本地-only 用户不上报——没有服务端数据处理需同意）。
Future<void> _reportHealthConsent(WidgetRef ref, String at) async {
  try {
    final cfg = await ref.read(syncConfigProvider.future);
    final base = cfg.baseUrl;
    if (base.isEmpty) return; // 未配置同步=不上报
    final token = cfg.token;
    if (token.isEmpty) return;
    reportConsent(
      base,
      token,
      kind: 'health',
      version: kConsentVersion,
      at: at,
    );
  } catch (_) {/* best-effort */}
}
