import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/money.dart';
import '../../core/seg_pager.dart' show DtSegPager;
import '../../data/account_dao.dart';
import '../../data/trash_dao.dart';
import '../../l10n/app_localizations.dart';
import 'providers.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';

/// 回收站页（2026-09-04 用户需求）：所有软删记录按域分组展示，可恢复。
/// 只恢复不物理删（会计原则+同步 LWW 依赖软删传播）。
/// 2026-10-02 Q1 质量债：新增「冲突历史」分段——LWW 覆盖前败者留档
/// 30 天可找回（仅本机不同步，设计拍板见 trash_dao.dart 注释链）。
/// 回收站域过滤（七轮：四域齿轮就近找回——只显示本域条目；管理-数据入口
/// 仍全域）。domain key 见 trash_dao._domainTables。
/// 十三轮全域收敛（项目决策）：全量「已删除」与四域分域回收站 90% 冗余
/// （在哪删的去哪找）——**全域形态只留冲突历史**（LWW 败者留档=全域版
/// 独有功能，入口名实相符）；分域形态（四域齿轮）保持双 tab 就近找回。
enum TrashScope {
  all(null),
  ledger({'txn', 'account', 'category', 'forecast'}),
  items({'item', 'item_category', 'vault'}),
  health({'health_visit', 'health_metric', 'health_medication', 'health_exam'}),
  today({'schedule'});

  const TrashScope(this.domainKeys);
  final Set<String>? domainKeys;
}

class TrashPage extends ConsumerStatefulWidget {
  const TrashPage({super.key, this.scope = TrashScope.all});

  final TrashScope scope;

  @override
  ConsumerState<TrashPage> createState() => _TrashPageState();
}

class _TrashPageState extends ConsumerState<TrashPage> {
  int _tab = 0; // 0=已删除（默认） 1=冲突历史

  static const _domainOrder = [
    'txn', 'item', 'account', 'category', 'item_category',
    // 审查 CR-B9-001 扩域
    'schedule', 'vault',
    'health_visit', 'health_metric', 'health_medication', 'health_exam',
    // 预算预期项（2026-11-07 预算格批）
    'forecast',
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final all = ref.watch(trashProvider).valueOrNull ?? const [];
    final keys = widget.scope.domainKeys;
    final entries = keys == null
        ? all
        : all.where((e) => keys.contains(e.domain)).toList();
    // 全域形态=冲突历史专属页（十三轮收敛：无分段切换，直达 _ConflictList）
    final conflictOnly = widget.scope == TrashScope.all;

    return Scaffold(
      appBar: AppBar(
        title: Text(switch (widget.scope) {
          TrashScope.ledger => l10n.trashScopeLedger,
          TrashScope.items => l10n.trashScopeItems,
          TrashScope.health => l10n.trashScopeHealth,
          TrashScope.today => l10n.trashScopeToday,
          TrashScope.all => l10n.trashTabConflicts,
        }),
      ),
      // 验收批 2026-10-18：已删除/冲突历史改 DtSegPager（点/滑同源——
      // 用户要求左右滑切换；原 SegmentedButton 只能点）
      body: conflictOnly
          ? const _ConflictList()
          : DtSegPager(
              selectedIndex: _tab,
              onChanged: (i) => setState(() => _tab = i),
              labels: [l10n.trashTabDeleted, l10n.trashTabConflicts],
              pages: [_deletedList(context, entries), const _ConflictList()],
            ),
    );
  }

  Widget _deletedList(BuildContext context, List<TrashEntry> entries) {
    final l10n = AppLocalizations.of(context)!;
    return entries.isEmpty
        ? EmptyState(icon: Icons.delete_outline, message: l10n.trashEmpty)
        : ListView(
            padding: EdgeInsets.only(bottom: listBottomPadding()),
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  sectionPadding(),
                  rowGap(),
                  sectionPadding(),
                  fineGap(),
                ),
                child: Text(l10n.trashSub, style: textCaption(context)),
              ),
              // UI 重构二期批3（2026-10-17）：域分组横幅头收敛为
              // ManageGroupCard 组卡头（与设置中心组卡同语言）
              for (final domain in _domainOrder)
                if (entries.any((e) => e.domain == domain))
                  Padding(
                    padding: EdgeInsets.only(top: tightGap()),
                    child: ManageGroupCard(
                      title: _domainLabel(context, domain),
                      children: [
                        for (final e in entries.where(
                          (x) => x.domain == domain,
                        ))
                          _trashRow(context, e),
                      ],
                    ),
                  ),
            ],
          );
  }

  /// 域分组标题（批3：原横幅 Container 色条头——文案语义不变）
  String _domainLabel(BuildContext context, String domain) {
    final l10n = AppLocalizations.of(context)!;
    return switch (domain) {
      'txn' => l10n.navLedger,
      'item' => l10n.navItems,
      'account' => l10n.sectionAccounts,
      'category' => l10n.sectionCategories,
      'item_category' => l10n.itemCategoriesTitle,
      'schedule' => l10n.navSchedule,
      'vault' => l10n.navVault,
      'forecast' => l10n.trashDomainForecast,
      // 健康四类共用“健康”分组标题（条目副标题区分类型）
      'health_visit' ||
      'health_metric' ||
      'health_medication' ||
      'health_exam' => l10n.navHealth,
      _ => domain,
    };
  }

  Widget _trashRow(BuildContext context, TrashEntry e) {
    final l10n = AppLocalizations.of(context)!;
    final (icon, title, subtitle) = _render(context, e);
    final local = DateTime.parse(e.deletedAt).toLocal();
    String p2(int v) => v.toString().padLeft(2, '0');
    final deletedLine = l10n.deletedAtLine(
      '${local.month}/${local.day} ${p2(local.hour)}:${p2(local.minute)}',
    );

    return ListTile(
      dense: true,
      leading: Icon(icon, size: 20, color: context.tokens.textTertiary),
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '$subtitle${subtitle.isEmpty ? '' : '　'}$deletedLine',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: textCaption(context),
      ),
      trailing: IconButton(
        icon: const Icon(Icons.settings_backup_restore, size: 20),
        tooltip: l10n.restore,
        onPressed: () async {
          await ref.read(trashDaoProvider).restore(e.domain, e.uuid);
          if (context.mounted) {
            showAppSnackBar(context, message: l10n.restoreDone);
          }
        },
      ),
    );
  }

  (IconData, String, String) _render(BuildContext context, TrashEntry e) {
    final l10n = AppLocalizations.of(context)!;
    final name = e.name == null || e.name!.isEmpty ? '?' : e.name!;
    switch (e.domain) {
      case 'txn':
        final kindLabel = switch (e.kind) {
          'expense' => l10n.kindExpense,
          'income' => l10n.kindIncome,
          'transfer_out' => l10n.kindTransferRow,
          'adjust_in' || 'adjust_out' =>
            e.detail == AccountDao.kInitialNote
                ? l10n.initialBalanceRow
                : l10n.balanceAdjustRow,
          _ => e.kind ?? '?',
        };
        final sym = currencySymbol(e.currency ?? 'CNY');
        var sub = name == '?' ? '' : name;
        // 期初/调整的 note 是哨兵值（__initial__）不展示；收支行才拼备注
        if ((e.kind == 'expense' || e.kind == 'income') &&
            e.detail != null &&
            e.detail!.isNotEmpty) {
          sub = '$name · ${e.detail}';
        }
        return (
          Icons.receipt_long_outlined,
          '$kindLabel　$sym${formatCents(e.amount)}',
          sub,
        );
      case 'item':
        return (
          Icons.inventory_2_outlined,
          name,
          e.detail == null || e.detail!.isEmpty ? '' : e.detail!,
        );
      case 'account':
        return (
          Icons.account_balance_wallet_outlined,
          name,
          e.detail == null || e.detail!.isEmpty ? '' : e.detail!,
        );
      case 'category':
        return (
          Icons.category_outlined,
          name,
          e.kind == 'expense' ? l10n.kindExpense : l10n.kindIncome,
        );
      case 'item_category':
        return (Icons.category_outlined, name, '');
      // 审查 CR-B9-001 扩域：日程/保险库/健康四类（可找回）
      case 'schedule':
        return (Icons.event_outlined, name, e.detail ?? '');
      case 'forecast':
        // 预算预期项（方向+金额同 txn 行风格；副题=预期日期）
        final dirLabel = e.kind == 'income' ? l10n.kindIncome : l10n.kindExpense;
        return (
          Icons.event_repeat_outlined,
          '$dirLabel　${formatCents(e.amount)}',
          e.detail ?? '',
        );
      case 'vault':
        return (Icons.lock_outline, name, e.detail ?? '');
      case 'health_visit':
        return (Icons.medical_services_outlined, name, e.detail ?? '');
      case 'health_metric':
        return (Icons.monitor_heart_outlined, name, e.detail ?? '');
      case 'health_medication':
        return (Icons.medication_outlined, name, e.detail ?? '');
      case 'health_exam':
        return (Icons.science_outlined, name, e.detail ?? '');
      default:
        return (Icons.help_outline, name, '');
    }
  }
}

/// 冲突历史分段（Q1 质量债，2026-10-02）：LWW 覆盖前败者留档列表。
/// 找回=以快照内容+新 updated_at 正常写回（参与后续 LWW，不强制覆盖）。
class _ConflictList extends ConsumerWidget {
  const _ConflictList();

  /// records 路由名 → 展示域（与 TrashDao._domainTables 反向；未知表兜底图标）
  static const _tableIcon = {
    'transactions': Icons.receipt_long_outlined,
    'items': Icons.inventory_2_outlined,
    'accounts': Icons.account_balance_wallet_outlined,
    'categories': Icons.category_outlined,
    'item_categories': Icons.category_outlined,
    'item_events': Icons.event_outlined,
    'books': Icons.menu_book_outlined,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final snaps = ref.watch(conflictsProvider).valueOrNull ?? const [];

    if (snaps.isEmpty) {
      return EmptyState(
        icon: Icons.history_toggle_off,
        message: l10n.conflictEmpty,
      );
    }
    String p2(int v) => v.toString().padLeft(2, '0');
    String fmtLocal(String iso) {
      final t = DateTime.parse(iso).toLocal();
      return '${t.month}/${t.day} ${p2(t.hour)}:${p2(t.minute)}';
    }

    return ListView(
      padding: EdgeInsets.only(bottom: listBottomPadding()),
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            sectionPadding(),
            rowGap(),
            sectionPadding(),
            fineGap(),
          ),
          child: Text(l10n.conflictSub, style: textCaption(context)),
        ),
        // UI 重构二期批3（2026-10-17）：平铺行入无头 ManageGroupCard
        // （与数据区「冲突历史」入口同语言——行间自动分隔线）
        ManageGroupCard(
          showHeader: false,
          children: [
            for (final s in snaps)
              AppListTile(
                dense: true,
                icon: _tableIcon[s.table] ?? Icons.help_outline,
                iconSize: 20,
                iconColor: context.tokens.textTertiary,
                title: (s.displayName == null || s.displayName!.isEmpty)
                    ? s.uuid.substring(0, 8) // 无名兜底：uuid 前缀（无隐私面——本机库）
                    : s.displayName!,
                titleMaxLines: 1,
                titleOverflow: TextOverflow.ellipsis,
                subtitle: Text(
                  l10n.conflictLine(
                    fmtLocal(s.loserUpdatedAt),
                    fmtLocal(s.winnerUpdatedAt),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textCaption(context),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.settings_backup_restore, size: 20),
                  tooltip: l10n.restore,
                  onPressed: () async {
                    await ref.read(trashDaoProvider).restoreConflict(s.id);
                    if (context.mounted) {
                      showAppSnackBar(context, message: l10n.restoreDone);
                    }
                  },
                ),
              ),
          ],
        ),
      ],
    );
  }
}
