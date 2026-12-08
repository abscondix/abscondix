/// 会员与配额区（P2.5 包3）：entitlement 状态展示 + 恢复购买（占位）+
/// 云备份配额自调（用户可调）。
///
/// 宪法红线（red_line_test 钉死）：本区与 entitlement 模块**永不**涉足
/// 导出/加密/删除路径；触达原则=只在撞墙时出现，本区不弹任何主动推销。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/data_size.dart';
import '../../core/entitlement/entitlement.dart';
import '../../core/backup/cloud_backup.dart' show CloudBackupHttp;
import '../../features/sync/sync_providers.dart' show tokenStoreProvider;
import '../../features/sync/meta_keys.dart' show kMetaBaseUrl;
import '../../core/entitlement/receipt.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../l10n/app_localizations.dart';
import '../ledger/providers.dart' show dbProvider;

final entitlementProvider = FutureProvider<EntitlementState>((ref) async {
  return EntitlementService(ref.watch(dbProvider)).refresh();
});

final quotaProvider = FutureProvider<int>((ref) async {
  return UsageLimiter(ref.watch(dbProvider)).quotaBytes();
});

/// 服务端档位刷新（2026-11-29 档位同步批）：管理台改档 → App 打开
/// 管理-账户即拉 /flags → 写快照 meta（tier+有效期）与配额 meta → 返回
/// 快照。autoDispose=每次进页重拉（改档即时可见）；无账号/服务端不可达
/// → null（回落本地 entitlement 展示）。
final serverTierProvider = FutureProvider.autoDispose<ServerTierSnapshot?>((
  ref,
) async {
  final db = ref.watch(dbProvider);
  final base = await db.getMeta(kMetaBaseUrl) ?? kDefaultSyncBaseUrl;
  final token = await ref.watch(tokenStoreProvider).read() ?? '';
  if (base.isEmpty || token.isEmpty) return null;
  final j = await CloudBackupHttp(serverBase: () => base, token: token)
      .fetchFlags();
  if (j == null) return await readServerTierSnapshot(db);
  final tier = j['tier'] as String?;
  final exp = j['tier_expires_at'] as String?;
  await writeServerTierSnapshot(db, tier, exp);
  // 同一条 /flags 顺带刷新配额缓存（与备份链同一语义）
  final q = j['storage_quota_bytes'] ?? j['backup_quota_bytes'];
  if (q is num) await UsageLimiter(db).applyServerQuota(q.toInt());
  return await readServerTierSnapshot(db);
});

class EntitlementSection extends ConsumerStatefulWidget {
  const EntitlementSection({super.key, this.compact = false, this.tail});

  /// compact：档位/配额只读展示已在「账号」状态卡——true 时只保留交互
  /// （恢复购买/自设配额/承诺文案），2026-09-21 IA 整顿批
  final bool compact;

  /// 卡内尾行（批1 收尾 2026-10-17）：调用方并入同卡的行（订阅管理入口）；
  /// null=无尾行。行自带分隔线（ManageGroupCard children 机制）。
  final Widget? tail;

  @override
  ConsumerState<EntitlementSection> createState() => _EntitlementSectionState();
}

class _EntitlementSectionState extends ConsumerState<EntitlementSection> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(entitlementProvider);
    final quota = ref.watch(quotaProvider);
    final serverTier = ref.watch(serverTierProvider).valueOrNull;

    // UI 重构二期批1 收尾（2026-10-17）：ManageSectionHeader 收敛为
    // ManageGroupCard 卡头；外层水平 padding 由卡统一
    return ManageGroupCard(
      title: l10n.entSection,
      children: [
        Padding(
          padding: EdgeInsets.all(tightGap() + 2),
          child: state.when(
            data: (s) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      (serverTier?.tier ?? s.tier.name) == 'free'
                          ? Icons.person_outline
                          : Icons.workspace_premium_outlined,
                      size: fontSizeTitle(),
                      color: (serverTier?.tier ?? s.tier.name) == 'free'
                          ? context.tokens.textTertiary
                          : context.tokens.notice,
                    ),
                    SizedBox(width: tightGap()),
                    Expanded(
                      child: Text(
                        // 服务端快照优先（管理台改档/自定义档名即时可见）；
                        // 无账号或不可达 → 本地收据链档位
                        serverTier?.tier ?? _tierLabel(l10n, s),
                        style: TextStyle(
                          fontSize: fontSizeBase(),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: fineGap()),
                Text(
                  l10n.entQuotaLabel(
                    gbLabel(quota.value ?? kFreeCloudBackupBytes),
                  ),
                  style: textCaption(context),
                ),
                // 有效期（2026-11-29 档位同步批）：服务端快照优先，回落本地
                // 收据链；两者皆无期（free/长期）→ 显示「长期」
                Text(
                  l10n.entValidityLabel(_validityText(l10n, serverTier, s)),
                  style: textCaption(context),
                ),
                SizedBox(height: formGap()),
                // 购买相关入口（2026-09-24 拍板）：应用市场合规总开关收口——
                // false 时不渲染任何购买/配额自调入口（双保险：外层区块也整体隐藏）
                if (kAppPurchaseUiEnabled)
                  Wrap(
                    spacing: formGap(),
                    runSpacing: formGap(),
                    children: [
                      // 恢复购买（S3.2 双源骨架入口：官网通道可走通；App Store 待轨B）
                      OutlinedButton(
                        onPressed: () => _restore(l10n),
                        child: Text(l10n.entRestore),
                      ),
                      OutlinedButton(
                        onPressed: () => _editQuota(l10n),
                        child: Text(l10n.entEditQuota),
                      ),
                    ],
                  ),
                SizedBox(height: fineGap()),
                Text(l10n.entPrivacyPromise, style: textCaption(context)),
              ],
            ),
            loading: () => const SizedBox(height: kRowGap),
            error: (e, _) => Text(
              errorMessageOf(AppLocalizations.of(context)!, e),
              style: TextStyle(color: context.tokens.dangerBright),
            ),
          ),
        ),
        if (widget.tail != null) widget.tail!,
      ],
    );
  }

  /// 有效期文案：服务端快照 → 本地收据 → 均无 → 长期
  String _validityText(
      AppLocalizations l10n, ServerTierSnapshot? server, EntitlementState s) {
    final exp = server?.expiresAt ?? s.expiresAt;
    if (exp == null || exp.isEmpty) return l10n.entValidityPermanent;
    final d = DateTime.tryParse(exp)?.toLocal();
    if (d == null) return l10n.entValidityPermanent;
    String p(int n) => n.toString().padLeft(2, '0');
    return l10n.entValidityUntil('${d.year}-${p(d.month)}-${p(d.day)}');
  }

  String _tierLabel(AppLocalizations l10n, EntitlementState s) =>
      switch (s.tier) {
        EntitlementTier.free => l10n.entTierFree,
        EntitlementTier.pro => l10n.entTierPro,
        EntitlementTier.founder => l10n.entTierFounder,
      };

  /// 恢复购买：官网收据粘贴验签（骨架通道；App Store 源待轨B接入）
  Future<void> _restore(AppLocalizations l10n) async {
    // 2026-09-29 治理批：showPromptForm 统一件（坑档 §二.12）
    final v = await showPromptForm(
      context,
      title: l10n.entRestore,
      narrow: true,
      fields: [PromptField(l10n.entReceiptLabel, multiline: true)],
    );
    final receipt = v is List && v.isNotEmpty ? v.first.trim() : '';
    if (receipt.isEmpty) return;

    final db = ref.read(dbProvider);
    final syncBase = await db.getMeta('sync_base_url') ?? kDefaultSyncBaseUrl;
    final verifier = WebReceiptVerifier()..serverBase = () => syncBase;
    try {
      final verdict = await verifier.verify(receipt);
      await EntitlementService(db).activate(verdict);
      if (mounted) showAppSnackBar(context, message: l10n.entRestored);
      ref.invalidate(entitlementProvider);
      ref.invalidate(quotaProvider);
    } catch (e) {
      if (mounted) {
        showAppSnackBar(
          context,
          message: errorMessageOf(l10n, e),
          isError: true,
        );
      }
    }
  }

  /// 配额自调：GB 数输入 → 覆盖/恢复默认
  Future<void> _editQuota(AppLocalizations l10n) async {
    // 2026-09-29 治理批：showPromptForm 统一件（坑档 §二.12）；
    /// extraAction 第三按钮=「恢复默认」
    final input = await showPromptForm(
      context,
      title: l10n.entEditQuota,
      narrow: true,
      body: l10n.entEditQuotaHint,
      fields: [
        PromptField(l10n.entQuotaGbLabel, keyboard: TextInputType.number),
      ],
      extraAction: (l10n.entQuotaReset, 'reset'),
    );
    if (input == null) return;
    final limiter = UsageLimiter(ref.read(dbProvider));
    if (input is String) {
      await limiter.overrideQuota(null);
    } else {
      final gb = int.tryParse((input as List).first);
      if (gb == null || gb <= 0) return;
      await limiter.overrideQuota(gb * bytesPerGiB());
    }
    ref.invalidate(quotaProvider);
  }
}
