import '../../subscription/subscription_page.dart' show SubscriptionPage;
import '../../../data/entities.dart';
import 'package:flutter/material.dart';
import '../../../core/photo_source.dart' show pickPhotoSource;

import '../../import/import_page.dart' show openImportPage;
import '../../health/ocr/text_recognizer.dart';
import '../account_ui.dart';
import '../receipt_scan.dart';
import '../../../core/config.dart';
import '../../../core/domain_layout.dart';
import '../../../core/seg_pager.dart';
import '../../../core/design_tokens.dart';
import '../../../l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/money.dart';
import '../../../core/time.dart';
import '../../../data/account_dao.dart';
import '../account_providers.dart';
import '../../groups/shared_badge.dart';
import '../../../home_shell.dart' show SettingsCenterPage;
import '../../trash/trash_page.dart' show TrashScope, TrashPage;
import '../providers.dart';
import '../txn_detail_sheet.dart';
import '../ledger_filter.dart';
import 'ledger_overview_page.dart';
import 'ledger_accounts_page.dart';
import 'ledger_forecast_page.dart';
import '../../../core/theme.dart';
import '../../../core/ui.dart';

/// 记账域页（P3 逐域批·原型 proto_ledger 正式化——2026-10-09）：
/// hero（标题+账本行+域内设置 gear）→ 概览卡（收入/支出/结余）→ 月份
/// chips（近四月）→ 日卡流水（TxnVisual 会计级分派全保留：收支/转账/
/// 期初调整、左滑软删、时点余额副题）。
/// 记账选择模式态（六轮：长按进入——邮件式多选删除；左滑删撤）
final ledgerSelectionProvider = StateProvider<Set<String>>((_) => {});

/// 扫收据链（2026-09-11 建；十三轮方案 B 改造为表单内回填语义）：
/// 选图（拍照/相册统一入口）→ 端上 OCR → 解析结构化（商家/总额/日期）。
/// 返回 null=用户取消/识别异常（静默不阻断手工记账）；空壳（全字段
/// null、rawText 空）=未识别到内容——由表单内联提示。任何失败都不弹
/// 系统级错误，回落人工填写（保守高置信解析见 receipt_scan.dart）。
Future<ReceiptScanResult?> scanReceiptForResult(
    BuildContext context, WidgetRef ref) async {
  final picked = await pickPhotoSource(context);
  if (picked == null) return null;
  final bytes = picked.bytes;
  if (!context.mounted) return null;
  final text = await ref.read(ocrRecognizerProvider).recognize(bytes);
  if (!context.mounted) return null;
  if (text == null) return null;
  if (text.trim().isEmpty) return const ReceiptScanResult(rawText: '');
  return parseReceipt(text);
}

class LedgerHomePage extends ConsumerStatefulWidget {
  const LedgerHomePage({super.key});

  @override
  ConsumerState<LedgerHomePage> createState() => _LedgerHomePageState();
}

class _LedgerHomePageState extends ConsumerState<LedgerHomePage> {
  @override
  void initState() {
    super.initState();
    // 记账格恢复（2026-12-06 负责人实锚：杀进程重进恒落「今天格」——
    // 域内其它格走 DomainTabsHost 自带恢复，记账域是裸 DtSegPager 特例：
    // saveLastTab 有写无读。此读回 int 格（ledger 的 last_tab 存 '$i'）。
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final last = await readLastTab(ref.read(dbProvider), 'ledger');
        final i = int.tryParse(last ?? '');
        if (i != null && i >= 0 && i != ref.read(ledgerSegProvider)) {
          ref.read(ledgerSegProvider.notifier).state = i;
        }
      } catch (_) {/* 恢复失败=默认明细格 */}
    });
  }

  /// 域内设置菜单（IA §2：账本·账户·分类设置从旧管理迁入域内；账单
  /// 导入按映射表同属记账域）。账本/账户/分类三块仍在设置中心记账区
  /// （P4 拆解批迁完），此处深链直达。件⑤菜单数组化（showDomainMenuSheet
  /// 统一件——分项序规则：管理→功能→数据（回收站恒尾））。
  Future<void> _showDomainMenu(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    await showDomainMenuSheet(context, [
      // 九轮拆分：账本/资金账户/记账分类各自直达（意图单一直达少滚）
      DomainMenuItem(
        icon: Icons.menu_book_outlined,
        label: l10n.sectionBooks,
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => const SettingsCenterPage(fixedSection: 'ledger'))),
      ),
      DomainMenuItem(
        icon: Icons.account_balance_wallet_outlined,
        label: l10n.accountsSectionTitle,
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) =>
                const SettingsCenterPage(fixedSection: 'ledger_accounts'))),
      ),
      DomainMenuItem(
        icon: Icons.category_outlined,
        label: l10n.sectionCategories,
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) =>
                const SettingsCenterPage(fixedSection: 'ledger_cats'))),
      ),
      DomainMenuItem(
        icon: Icons.upload_file_outlined,
        label: l10n.importBillTask,
        onTap: () => openImportPage(context, externalFirst: true), // 2026-12-07 IA 批：账单 CSV 直达（App 备份归管理-数据）
      ),
      // 订阅管理（2026-12-07 负责人 IA 批：个人订阅追踪=事务域功能——
      // 原挂在管理-账户-会员与配额卡尾语义错位（管理区=App 自身管理，
      // 个人数据管理不属此）；与账单导入同族（流水分析功能类）
      DomainMenuItem(
        icon: Icons.subscriptions_outlined,
        label: l10n.subEntryTooltip,
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => const SubscriptionPage())),
      ),
      // 扫收据撤菜单项归一（十三轮方案 B）：入口=记账表单顶部「扫收据」
      // 按钮——+ 号直开表单后就地扫（高频零增步），不再走菜单绕行
      // 八轮规则：管理→功能→数据（回收站恒尾）
      DomainMenuItem(
        icon: Icons.delete_outline,
        label: l10n.trashTitle,
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => const TrashPage(scope: TrashScope.ledger))),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    final l10n = AppLocalizations.of(context)!;
    final seg = ref.watch(ledgerSegProvider);

    return Scaffold(
      // 无 AppBar（IA §1：全局条唯一顶部；一级 segmented 即域头）
      body: DtSegPager(
        selectedIndex: seg,
        onChanged: (i) {
          ref.read(ledgerSegProvider.notifier).state = i;
          saveLastTab(ref.read(dbProvider), 'ledger', '$i');
        },
        // 四格（2026-11-07 预算格批）：概览/明细/账户/预算
        labels: [
          l10n.ledgerSegOverview,
          l10n.ledgerSegDetail,
          l10n.ledgerSegAccounts,
          l10n.ledgerSegBudget,
        ],
        trailing: DomainMenuButton(
            tooltip: l10n.ledgerDomainSettings, onPressed: () => _showDomainMenu(context)),
        header: Padding(
          padding: EdgeInsets.only(top: fineGap()),
          child: _filterBar(context, ref, l10n, seg),
        ),
        pages: [
          const LedgerOverviewPage(),
          _detailView(context, ref, l10n),
          const LedgerAccountsPage(),
          const LedgerForecastPage(),
        ],
      ),
    );
  }

  /// 筛选条（2026-11-07 负责人定档：账本/账户=筛选项，非格）：
  /// 账本▾ + 账户▾ + 期间▾（周/月/季/年）+ ‹ ›（前后期间）
  /// 预算格（2026-11-07 预算格批）：账本▾隐藏——预算不挂账本（全局现金流
  /// 视角，spec §3.1）；账户▾与期间▾照常生效。
  Widget _filterBar(
      BuildContext context, WidgetRef ref, AppLocalizations l10n, int seg) {
    final showBook = seg != kLedgerSegForecast;
    final filter = ref.watch(ledgerFilterProvider);
    final books = (ref.watch(booksProvider).valueOrNull ?? const [])
        .where((b) => b.status != 'off' && b.status != 'hidden');
    final accounts = (ref.watch(accountsProvider).valueOrNull ?? const [])
        .where((a) => a.status != 'off' && a.status != 'hidden');
    final period = filter.currentPeriod();

    String bookLabel = l10n.filterAll;
    if (filter.bookUuids != null) {
      final sel = books.where((b) => filter.bookUuids!.contains(b.uuid));
      bookLabel = sel.length == 1 ? sel.first.name : '${sel.length}';
    }
    String accLabel = l10n.filterAll;
    if (filter.accountUuids != null) {
      final sel = accounts.where((a) => filter.accountUuids!.contains(a.uuid));
      accLabel = sel.length == 1 ? sel.first.name : '${sel.length}';
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: sectionPadding(), vertical: fineGap()),
      child: Row(children: [
        // 账本筛选（预算格隐藏）
        if (showBook) ...[
          Expanded(
            child: PopupMenuButton<String>(
              tooltip: l10n.filterBooks,
              onSelected: (v) {
                if (v == '__all__') {
                  ref.read(ledgerFilterProvider.notifier).setBooks(null);
                } else {
                  ref.read(ledgerFilterProvider.notifier).toggleBook(v);
                }
              },
              itemBuilder: (_) => [
                CheckedPopupMenuItem(
                  value: '__all__',
                  checked: filter.bookUuids == null,
                  child: Text(l10n.filterAll),
                ),
                for (final b in books)
                  CheckedPopupMenuItem(
                    value: b.uuid,
                    checked: filter.bookUuids?.contains(b.uuid) ?? false,
                    child: Text(b.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
              ],
              child: _filterChip(context, l10n.filterBooks, bookLabel),
            ),
          ),
          SizedBox(width: fineGap()),
        ],
        // 账户筛选
        Expanded(
          child: PopupMenuButton<String>(
            tooltip: l10n.filterAccounts,
            onSelected: (v) {
              if (v == '__all__') {
                ref.read(ledgerFilterProvider.notifier).setAccounts(null);
              } else {
                ref.read(ledgerFilterProvider.notifier).toggleAccount(v);
              }
            },
            itemBuilder: (_) => [
              CheckedPopupMenuItem(
                value: '__all__',
                checked: filter.accountUuids == null,
                child: Text(l10n.filterAll),
              ),
              for (final a in accounts)
                CheckedPopupMenuItem(
                  value: a.uuid,
                  checked: filter.accountUuids?.contains(a.uuid) ?? false,
                  child: Text(a.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
            ],
            child: _filterChip(context, l10n.filterAccounts, accLabel),
          ),
        ),
        SizedBox(width: fineGap()),
        // 期间
        Expanded(
          child: PopupMenuButton<LedgerPeriodType>(
            tooltip: period.label,
            onSelected: (t) =>
                ref.read(ledgerFilterProvider.notifier).setPeriodType(t),
            itemBuilder: (_) => [
              CheckedPopupMenuItem(
                value: LedgerPeriodType.week,
                checked: filter.periodType == LedgerPeriodType.week,
                child: Text(l10n.filterPeriodWeek),
              ),
              CheckedPopupMenuItem(
                value: LedgerPeriodType.month,
                checked: filter.periodType == LedgerPeriodType.month,
                child: Text(l10n.filterPeriodMonth),
              ),
              CheckedPopupMenuItem(
                value: LedgerPeriodType.quarter,
                checked: filter.periodType == LedgerPeriodType.quarter,
                child: Text(l10n.filterPeriodQuarter),
              ),
              CheckedPopupMenuItem(
                value: LedgerPeriodType.year,
                checked: filter.periodType == LedgerPeriodType.year,
                child: Text(l10n.filterPeriodYear),
              ),
            ],
            child: _filterChip(context, _periodLabelOf(l10n, filter.periodType), period.label),
          ),
        ),
        // 前后期间
        IconButton(
          icon: const Icon(Icons.chevron_left, size: 18),
          visualDensity: VisualDensity.compact,
          onPressed: () => ref.read(ledgerFilterProvider.notifier).shiftPeriod(-1),
        ),
        IconButton(
          icon: const Icon(Icons.chevron_right, size: 18),
          visualDensity: VisualDensity.compact,
          onPressed: () => ref.read(ledgerFilterProvider.notifier).shiftPeriod(1),
        ),
      ]),
    );
  }

  Widget _filterChip(BuildContext context, String top, String value) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: rowGap(), vertical: 2),
      decoration: BoxDecoration(
        color: context.dt.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(radiusCard()),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(top, style: TextStyle(fontSize: 9, color: context.dt.onSurfaceVariant)),
        Text(value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      ]),
    );
  }

  String _periodLabelOf(AppLocalizations l10n, LedgerPeriodType t) =>
      switch (t) {
        LedgerPeriodType.week => l10n.filterPeriodWeek,
        LedgerPeriodType.month => l10n.filterPeriodMonth,
        LedgerPeriodType.quarter => l10n.filterPeriodQuarter,
        LedgerPeriodType.year => l10n.filterPeriodYear,
      };

  /// 明细格（保留月流水日卡+选择模式；按筛选过滤）
  Widget _detailView(BuildContext context, WidgetRef ref, AppLocalizations l10n) {
    final txns = ref.watch(transactionsProvider).valueOrNull ?? const [];
    final cats = ref.watch(categoriesProvider).valueOrNull ?? const [];
    final books = (ref.watch(booksProvider).valueOrNull ?? const [])
        .where((b) => b.status != 'off' && b.status != 'hidden')
        .toList();
    final filter = ref.watch(ledgerFilterProvider);
    final filtered = filterTxnsFor(txns, filter, books);
    final catName = {for (final c in cats) c.uuid: c.name};

    return ListView(
      padding: EdgeInsets.only(bottom: listBottomPadding()),
      children: [
        if (ref.watch(ledgerSelectionProvider).isNotEmpty)
          _selectionBar(context, ref, l10n, filtered),
        if (filtered.isEmpty)
          EmptyTaskCard(message: l10n.emptyMonth)
        else
          ..._dayCards(context, ref, l10n, filtered, catName),
      ],
    );
  }

  /// 概览口径自算（八轮：账本格过滤后全域 provider 口径不适用）

  /// 账本格视图（八轮方案 1）：选择条+月流水日卡（bookUuid=null=全部；
  /// 空态不设钮——新增唯一入口=壳层 FAB）

  /// 概览卡：收入 / 支出 / 结余（secondaryContainer 大圆角——原型形态）

  /// 月份 chips：近四月（含当月；label 按当前 locale 月短名）

  /// 日卡：按日分组（新→旧），日头=日期+周短名+当日净额（色即语义）
  List<Widget> _dayCards(BuildContext context, WidgetRef ref,
      AppLocalizations l10n, List<TransactionEntry> monthTxns,
      Map<String, String> catName) {
    final locale = Localizations.localeOf(context).toString();
    final byDay = <String, List<TransactionEntry>>{};
    for (final t in monthTxns) {
      final d = DateTime.parse(t.occurredAt).toLocal();
      final key =
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      byDay.putIfAbsent(key, () => []).add(t);
    }
    final out = <Widget>[];
    for (final e in byDay.entries) {
      final d = DateTime.parse(e.key);
      final dayNet = e.value.fold<int>(
          0,
          (acc, t) => t.kind == 'expense'
              ? acc - t.amount
              : t.kind == 'income'
                  ? acc + t.amount
                  : acc);
      out.add(const SizedBox(height: DtSpacing.group));
      out.add(Container(
        margin: const EdgeInsets.symmetric(horizontal: DtSpacing.cardH + 8),
        padding: const EdgeInsets.only(top: 8, bottom: 8),
        decoration: BoxDecoration(
          color: context.dt.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(DtRadius.card),
        ),
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 6),
            child: Row(children: [
              // Expanded 吸收收缩：超大字号（×2.0）下日期+周几+净额不溢出
              Expanded(
                child: Text(
                    '${d.month}/${d.day} ${DateFormat('E', locale).format(d)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: context.dt.onSurfaceVariant)),
              ),
              SizedBox(width: rowGap()),
              Text(
                '${dayNet >= 0 ? '+' : ''}${formatCents(dayNet)}',
                style: TextStyle(
                    fontSize: 13,
                    color: dayNet > 0
                        ? context.dt.primary
                        : dayNet < 0
                            ? context.dt.onSurfaceVariant
                            : context.dt.onSurfaceVariant,
                    fontFeatures: kTabularNums),
              ),
            ]),
          ),
          for (final t in e.value)
            _txnTile(context, ref, t, catName[t.categoryUuid] ?? '?'),
        ]),
      ));
    }
    return out;
  }
}

extension _LedgerTxnTile on _LedgerHomePageState {
  /// 选择模式操作条（六轮：长按进入——N 已选/全选/删除/退出）
  Widget _selectionBar(BuildContext context, WidgetRef ref,
      AppLocalizations l10n, List<TransactionEntry> monthTxns) {
    final sel = ref.watch(ledgerSelectionProvider);
    final monthIds = monthTxns.map((t) => t.uuid).toSet();
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: sectionPadding(), vertical: fineGap()),
      child: Material(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(radiusCard()),
        child: Row(children: [
          Padding(
            padding: EdgeInsets.only(left: sectionPadding()),
            child: Text(l10n.selectionCount(sel.length),
                style: TextStyle(
                    fontSize: fontSizeSm(),
                    fontWeight: FontWeight.w600)),
          ),
          TextButton(
            onPressed: () => ref.read(ledgerSelectionProvider.notifier).state =
                sel.length >= monthIds.length ? <String>{} : monthIds,
            child: Text(l10n.selectionAll),
          ),
          const Spacer(),
          TextButton(
            style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error),
            onPressed: () async {
              final dao = ref.read(daoProvider);
              for (final u in sel) {
                await dao.softDeleteTransaction(u);
              }
              ref.read(ledgerSelectionProvider.notifier).state = <String>{};
              if (context.mounted) {
                showAppSnackBar(context, message: l10n.movedToTrash);
              }
            },
            child: Text(l10n.deleteItem),
          ),
          TextButton(
            onPressed: () =>
                ref.read(ledgerSelectionProvider.notifier).state = <String>{},
            child: Text(l10n.cancel),
          ),
        ]),
      ),
    );
  }

  Widget _txnTile(
      BuildContext context, WidgetRef ref, TransactionEntry t, String catName) {
    final l10n = AppLocalizations.of(context)!;
    final isTransfer = t.kind == 'transfer_out';
    final isAdjust = t.kind == 'adjust_in' || t.kind == 'adjust_out';
    final isInitial = isAdjust && t.note == AccountDao.kInitialNote;
    final local = DateTime.parse(t.occurredAt).toLocal();
    final accounts = ref.watch(accountsProvider).valueOrNull ?? const [];
    // 账户信息：该笔从哪个账户扣 + 时点余额（切片4→批量 #4：该笔发生
    // （含本笔）后的账户余额——会计级"扣完后余额"，非账户当前余额）
    final accountName = t.accountUuid == null
        ? null
        : accounts.where((a) => a.uuid == t.accountUuid).firstOrNull?.name;
    final balances = ref.watch(accountBalancesAtProvider).valueOrNull;
    final balanceAfter = t.accountUuid == null
        ? null
        : balanceAtOf(balances, t.uuid, t.accountUuid!);
    final accountLine = accountName == null
        ? null
        : '$accountName · ${l10n.balanceInline(
            '${currencySymbol(t.currency)}${formatCents(balanceAfter ?? 0)}')}';
    final toAccountName = t.transferToAccountUuid == null
        ? null
        : accounts
            .where((a) => a.uuid == t.transferToAccountUuid)
            .firstOrNull
            ?.name;

    // 会计级分派（2026-09-03 项目决策：一切流水可见可对账）：
    // 收支=分类+红绿；转账=转账至 X；期初/调整=专用标签
    final TxnVisual v;
    if (isTransfer) {
      v = transferTxnVisual(context, t, l10n.transferToLine(toAccountName ?? '?'));
    } else if (isAdjust) {
      v = adjustTxnVisual(context, l10n, t, isInitial: isInitial);
    } else {
      v = incomeExpenseTxnVisual(
          context, t, t.note == null || t.note!.isEmpty ? catName : '$catName · ${t.note}');
    }
    final title = v.title;
    final trailingText = v.trailingText;
    final trailingColor = v.trailingColor;
    final leadingIcon = v.leadingIcon;
    // 六轮：左滑删除撤（项目决策——其他域左滑=切格，此处滑删误触率高）；
    // 改长按进入选择模式（邮件式多选删除），恢复=各域齿轮回收站
    final selected = ref.read(ledgerSelectionProvider).contains(t.uuid);
    final row = AmountListRow(
        leading: CircleAvatar(
          radius: txnAvatarRadius(),
          child: Icon(leadingIcon, size: iconSizeMd()),
        ),
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        // 统一行副标题（2026-10-01 验收批）：正文可截断、徽章独立行永不截断
        subtitle: SharedRowSubtitle(
          text:
              '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}'
              '${accountLine != null ? '　$accountLine' : ''}',
          style: textCaption(context),
          groupId: t.groupId,
          ownerId: t.ownerId,
        ),
        // 行结构治本（2026-10-02）：ListTile 非 Flex，窄屏×字体缩放下 trailing
        // 金额被副标题最小宽顶出屏——显式 Row+Expanded，金额永不出屏
        trailingText: trailingText,
        trailingStyle: TextStyle(
          fontSize: fontSizeLg(),
          fontWeight: FontWeight.w600,
          color: trailingColor,
          fontFeatures: kTabularNums,
        ),
        // 选择模式：点击=勾选/取消；正常态：明细 sheet（六轮：长按进选择）
        onTap: ref.read(ledgerSelectionProvider).isNotEmpty
            ? () {
                final cur = {...ref.read(ledgerSelectionProvider)};
                if (!cur.remove(t.uuid)) cur.add(t.uuid);
                ref.read(ledgerSelectionProvider.notifier).state = cur;
              }
            : () => showTxnDetailSheet(context, t),
        onLongPress: () => ref.read(ledgerSelectionProvider.notifier).state = {
              ...ref.read(ledgerSelectionProvider), t.uuid
            },
      );
    return selected
        ? ColoredBox(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: row,
          )
        : row;
  }
}

/// 近 n 个月的 monthKey（含当月，新→旧）
List<String> recentMonthKeys(int n) {
  final now = appNow();
  return [
    for (var i = 0; i < n; i++)
      DateTime(now.year, now.month - i).toIso8601String().substring(0, 7),
  ];
}
