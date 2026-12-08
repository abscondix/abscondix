/// 概览格（2026-11-07 记账域重构批）：审计式六模块。
///
/// ①结余卡（收/支/净+环比）②收入结构（分类占比）③支出分层（固定/变动）
/// ④趋势（近 6 期收支柱状）⑤现金流（各账户净流）⑥净资产（总额+趋势线）。
/// 按筛选（账本/账户/期间）过滤；多币种主币折算（CNY 基准）。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config.dart';
import '../../../core/money.dart';
import '../../../core/theme.dart';
import '../../../core/design_tokens.dart';
import '../../../data/entities.dart';
import '../../../l10n/app_localizations.dart';
import '../account_providers.dart';
import '../ledger_filter.dart';
import '../providers.dart';

/// 过滤后的期间流水（供概览/明细共用）
List<TransactionEntry> filterTxnsFor(List<TransactionEntry> txns,
    LedgerFilter filter, List<Book> visibleBooks) {
  final p = filter.currentPeriod();
  return txns.where((t) {
    if (!p.contains(t.occurredAt)) return false;
    if (filter.bookUuids != null && !filter.bookUuids!.contains(t.bookUuid)) {
      return false;
    }
    if (filter.accountUuids != null) {
      final mine = t.accountUuid != null &&
              filter.accountUuids!.contains(t.accountUuid) ||
          t.transferToAccountUuid != null &&
              filter.accountUuids!.contains(t.transferToAccountUuid);
      if (!mine) return false;
    }
    return true;
  }).toList();
}

class LedgerOverviewPage extends ConsumerWidget {
  const LedgerOverviewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final txns = ref.watch(transactionsProvider).valueOrNull ?? const [];
    final cats = ref.watch(categoriesProvider).valueOrNull ?? const [];
    final books = ref.watch(booksProvider).valueOrNull ?? const [];
    final accounts = ref.watch(accountsProvider).valueOrNull ?? const [];
    final filter = ref.watch(ledgerFilterProvider);

    final visible =
        books.where((b) => b.status != 'off' && b.status != 'hidden');
    final filtered =
        filterTxnsFor(txns, filter, visible.toList());

    final period = filter.currentPeriod();
    final prevPeriod = period.prev();
    final prevTxns = txns.where((t) {
      if (!prevPeriod.contains(t.occurredAt)) return false;
      if (filter.bookUuids != null && !filter.bookUuids!.contains(t.bookUuid)) {
        return false;
      }
      return true;
    }).toList();

    return ListView(
      padding: EdgeInsets.only(bottom: listBottomPadding()),
      children: [
        _balanceCard(context, l10n, filtered, prevTxns),
        _incomeStructure(context, l10n, filtered, cats),
        _expenseLayers(context, l10n, filtered, cats),
        _trendChart(context, l10n, txns, filter, visible.toList()),
        _cashFlow(context, l10n, filtered, accounts),
        _netWorth(context, l10n, accounts),
      ],
    );
  }

  // ---------- ① 结余卡 ----------

  Widget _balanceCard(BuildContext context, AppLocalizations l10n,
      List<TransactionEntry> cur, List<TransactionEntry> prev) {
    int income = 0, expense = 0, pIncome = 0, pExpense = 0;
    for (final t in cur) {
      if (t.kind == 'income') income += t.amount;
      if (t.kind == 'expense') expense += t.amount;
    }
    for (final t in prev) {
      if (t.kind == 'income') pIncome += t.amount;
      if (t.kind == 'expense') pExpense += t.amount;
    }
    final net = income - expense;
    String delta(int cur, int prev) {
      if (prev == 0) return '';
      final pct = ((cur - prev) / prev * 100).round();
      return '${pct >= 0 ? '+' : ''}$pct%';
    }

    return Container(
      margin: EdgeInsets.symmetric(
          horizontal: sectionPadding(), vertical: tightGap()),
      padding: EdgeInsets.all(blockGap()),
      decoration: BoxDecoration(
        color: context.dt.secondaryContainer,
        borderRadius: BorderRadius.circular(DtRadius.card),
      ),
      child: Column(children: [
        Row(children: [
          Expanded(
            child: _balCell(context, formatCents(income),
                l10n.ledgerSummaryIncome, context.dt.onSecondaryContainer,
                sub: delta(income, pIncome)),
          ),
          Expanded(
            child: _balCell(context, formatCents(expense),
                l10n.ledgerSummaryExpense, context.dt.onSecondaryContainer,
                sub: delta(expense, pExpense)),
          ),
          Expanded(
            child: _balCell(
                context,
                '${net >= 0 ? '+' : ''}${formatCents(net)}',
                l10n.balance,
                net >= 0
                    ? context.dt.primary
                    : context.dt.onSecondaryContainer,
                big: true),
          ),
        ]),
      ]),
    );
  }

  Widget _balCell(BuildContext context, String num, String lab, Color color,
      {bool big = false, String sub = ''}) {
    return Column(children: [
      Text(num,
          style: TextStyle(
            fontSize: big ? 22 : 18,
            fontWeight: FontWeight.w600,
            color: color,
            fontFeatures: kTabularNums,
          )),
      if (sub.isNotEmpty)
        Text(sub, style: TextStyle(fontSize: 11, color: color.withValues(alpha: .7))),
      SizedBox(height: fineGap()),
      Text(lab,
          style: TextStyle(
              fontSize: 12,
              color: color.withValues(alpha: .72))),
    ]);
  }

  // ---------- ② 收入结构 ----------

  Widget _incomeStructure(BuildContext context, AppLocalizations l10n,
      List<TransactionEntry> txns, List<Category> cats) {
    final catName = {for (final c in cats) c.uuid: c.name};
    final topCat = <String, int>{};
    for (final t in txns) {
      if (t.kind != 'income') continue;
      final top = _topCategoryOf(t.categoryUuid, cats);
      if (top != null) topCat[top] = (topCat[top] ?? 0) + t.amount;
    }
    final total = topCat.values.fold(0, (a, b) => a + b);
    if (total == 0) return const SizedBox.shrink();
    final sorted = topCat.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return _sectionCard(
      context,
      l10n.overviewIncomeStructure,
      Column(children: [
        for (final e in sorted.take(5))
          _barRow(context, catName[e.key] ?? '?', e.value, total,
              context.dt.primary),
      ]),
    );
  }

  // ---------- ③ 支出分层 ----------

  Widget _expenseLayers(BuildContext context, AppLocalizations l10n,
      List<TransactionEntry> txns, List<Category> cats) {
    final byCat = <String, int>{};
    final catName = {for (final c in cats) c.uuid: c.name};
    var fx = 0, vr = 0;
    for (final t in txns) {
      if (t.kind != 'expense') continue;
      final top = _topCategoryOf(t.categoryUuid, cats);
      if (top == null) continue;
      // 2026-12-08 债2：fixed 判定改**直接分类**（v2 目录 fixed 标在具象
      // 二级——房贷/水电/话费/保险/学费；旧语义按一级整体判定已随目录
      // 重整废弃）：用户挂一级=变动（一级不标 fixed）
      final direct = cats.where((c) => c.uuid == t.categoryUuid).firstOrNull;
      final isFixed = direct?.fixedFlag ?? false;
      if (isFixed) {
        fx += t.amount;
      } else {
        vr += t.amount;
      }
      byCat[top] = (byCat[top] ?? 0) + t.amount;
    }
    final total = fx + vr;
    if (total == 0) return const SizedBox.shrink();
    final sorted = byCat.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return _sectionCard(
      context,
      l10n.overviewExpenseLayers,
      Column(children: [
        _barRow(context, l10n.overviewFixedExpense, fx, total,
            context.dt.tertiary),
        _barRow(context, l10n.overviewVariableExpense, vr, total,
            context.dt.onSurfaceVariant),
        SizedBox(height: formGap()),
        for (final e in sorted.take(5))
          _barRow(context, catName[e.key] ?? '?', e.value, total,
              context.dt.primary.withValues(alpha: .6)),
      ]),
    );
  }

  // ---------- ④ 趋势 ----------

  Widget _trendChart(BuildContext context, AppLocalizations l10n,
      List<TransactionEntry> allTxns, LedgerFilter filter,
      List<Book> books) {
    // 近 6 期收支柱状（纯 CustomPaint——无图表库依赖）
    final periods = <LedgerPeriod>[];
    var p = filter.currentPeriod();
    for (var i = 0; i < 6; i++) {
      periods.insert(0, p);
      p = p.prev();
    }
    final data = <({int income, int expense})>[];
    for (final per in periods) {
      int income = 0, expense = 0;
      for (final t in allTxns) {
        if (!per.contains(t.occurredAt)) {
          continue;
        }
        if (filter.bookUuids != null &&
            !filter.bookUuids!.contains(t.bookUuid)) {
          continue;
        }
        if (t.kind == 'income') {
          income += t.amount;
        }
        if (t.kind == 'expense') {
          expense += t.amount;
        }
      }
      data.add((income: income, expense: expense));
    }
    return _sectionCard(
      context,
      l10n.overviewTrend,
      SizedBox(
        height: overviewChartHeight(),
        child: CustomPaint(
          painter: _TrendBarPainter(data: data, context: context),
          size: Size.infinite,
        ),
      ),
    );
  }

  // ---------- ⑤ 现金流 ----------

  Widget _cashFlow(BuildContext context, AppLocalizations l10n,
      List<TransactionEntry> txns, List<AccountEntry> accounts) {
    final flow = <String, int>{};
    for (final t in txns) {
      if (t.kind == 'income' && t.accountUuid != null) {
        flow[t.accountUuid!] = (flow[t.accountUuid!] ?? 0) + t.amount;
      }
      if (t.kind == 'expense' && t.accountUuid != null) {
        flow[t.accountUuid!] = (flow[t.accountUuid!] ?? 0) - t.amount;
      }
      if (t.kind == 'transfer_out') {
        if (t.accountUuid != null) {
          flow[t.accountUuid!] = (flow[t.accountUuid!] ?? 0) - t.amount;
        }
        if (t.transferToAccountUuid != null) {
          flow[t.transferToAccountUuid!] =
              (flow[t.transferToAccountUuid!] ?? 0) + t.amount;
        }
      }
    }
    final entries = flow.entries.where((e) => e.value != 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    if (entries.isEmpty) return const SizedBox.shrink();
    final accName = {for (final a in accounts) a.uuid: a.name};
    final maxAbs =
        entries.map((e) => e.value.abs()).reduce((a, b) => a > b ? a : b);
    return _sectionCard(
      context,
      l10n.overviewCashFlow,
      Column(children: [
        for (final e in entries.take(6))
          _flowRow(context, accName[e.key] ?? '?', e.value, maxAbs),
      ]),
    );
  }

  Widget _flowRow(BuildContext context, String name, int amount, int maxAbs) {
    final positive = amount > 0;
    final w = (amount.abs() / maxAbs * 100).clamp(2.0, 100.0);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2),
      child: Row(children: [
        Expanded(
            flex: 2,
            child: Text(name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13))),
        Expanded(
          flex: 3,
          child: Stack(children: [
            LinearProgressIndicator(
              value: w / 100,
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
              color: positive
                  ? context.dt.primary
                  : context.dt.onSurfaceVariant,
            ),
          ]),
        ),
        SizedBox(width: rowGap()),
        Text('${positive ? '+' : ''}${formatCents(amount)}',
            style: TextStyle(
                fontSize: 12,
                color: positive ? context.dt.primary : null,
                fontFeatures: kTabularNums)),
      ]),
    );
  }

  // ---------- ⑥ 净资产 ----------

  Widget _netWorth(
      BuildContext context, AppLocalizations l10n, List<AccountEntry> accounts) {
    // 简化：资产=正余额账户，负债=负余额（信用卡/往来应付）；概览页仅总额
    final balances =
        context.dependOnInheritedWidgetOfExactType<_BalancesScope>()?.balances;
    int net = 0;
    for (final a in accounts) {
      if (a.status == 'off' || a.status == 'hidden') continue;
      net += balances?[a.uuid] ?? 0;
    }
    return _sectionCard(
      context,
      l10n.overviewNetWorth,
      Text(
        formatCents(net),
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: context.dt.primary,
          fontFeatures: kTabularNums,
        ),
      ),
    );
  }

  // ---------- 共用 ----------

  Widget _sectionCard(BuildContext context, String title, Widget child) {
    return Container(
      margin: EdgeInsets.symmetric(
          horizontal: sectionPadding(), vertical: tightGap()),
      padding: EdgeInsets.all(formGap()),
      decoration: BoxDecoration(
        color: context.dt.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(DtRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: TextStyle(
                  fontSize: fontSizeSm(), fontWeight: FontWeight.w600)),
          SizedBox(height: formGap()),
          child,
        ],
      ),
    );
  }

  Widget _barRow(BuildContext context, String label, int amount, int total,
      Color color,
      {String? sub}) {
    final pct = total == 0 ? 0.0 : amount / total * 100;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
              child: Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13))),
          if (sub != null)
            Text(sub,
                style: TextStyle(
                    fontSize: 10, color: context.dt.tertiary)),
          SizedBox(width: rowGap()),
          Text('${formatCents(amount)} · ${pct.toStringAsFixed(0)}%',
              style: TextStyle(fontSize: 12, fontFeatures: kTabularNums)),
        ]),
        SizedBox(height: fineGap()),
        LinearProgressIndicator(
          value: total == 0 ? 0 : amount / total,
          minHeight: 4,
          borderRadius: BorderRadius.circular(2),
          color: color,
        ),
      ]),
    );
  }

  String? _topCategoryOf(String? uuid, List<Category> cats) {
    if (uuid == null) return null;
    final c = cats.where((x) => x.uuid == uuid).firstOrNull;
    if (c == null) return null;
    if (c.parentUuid != null) return c.parentUuid;
    return c.uuid;
  }

  /// 已废弃（2026-12-08 债2：旧语义=按一级判定 fixed；v2 目录 fixed 标在
  /// 具象二级，分层判定移至循环内直接分类）——保留方法待下轮清理引用归零
  // ignore: unused_element
  bool _catFixed(String topUuid, List<Category> cats) {
    final c = cats.where((x) => x.uuid == topUuid).firstOrNull;
    return c?.fixedFlag ?? false;
  }
}

/// InheritedWidget 桥——账户余额经上层注入（避免概览直接 watch 流产生抖动）
class _BalancesScope extends InheritedWidget {
  const _BalancesScope({required this.balances, required super.child});
  final Map<String, int>? balances;

  @override
  bool updateShouldNotify(_BalancesScope old) =>
      old.balances != balances;
}

/// 趋势柱状 Painter（纯 CustomPaint——零图表库依赖；6 组双柱）
class _TrendBarPainter extends CustomPainter {
  _TrendBarPainter({required this.data, required this.context});

  final List<({int income, int expense})> data;
  final BuildContext context;

  @override
  void paint(Canvas canvas, Size size) {
    final maxVal = data
        .map((d) => d.income > d.expense ? d.income : d.expense)
        .fold(0, (a, b) => a > b ? a : b);
    if (maxVal == 0) return;
    final incomeColor = context.dt.primary;
    final expenseColor = context.dt.onSurfaceVariant;
    final barW = size.width / data.length * 0.28;
    final groupW = size.width / data.length;
    for (var i = 0; i < data.length; i++) {
      final cx = groupW * i + groupW / 2;
      final inH = data[i].income / maxVal * (size.height - 4);
      final exH = data[i].expense / maxVal * (size.height - 4);
      // 收入柱（左）
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(cx - barW - 2, size.height - inH, barW, inH),
          const Radius.circular(2),
        ),
        Paint()..color = incomeColor,
      );
      // 支出柱（右）
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(cx + 2, size.height - exH, barW, exH),
          const Radius.circular(2),
        ),
        Paint()..color = expenseColor,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TrendBarPainter old) =>
      old.data != data;
}
