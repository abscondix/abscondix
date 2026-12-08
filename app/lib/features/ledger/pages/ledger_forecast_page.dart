/// 预算格（2026-11-07 预算格批）：预期收支 + 余额推演。
/// spec：docs/spec/spec-ledger-forecast.md §6.2——免责提示条/本期预期卡/
/// 余额推演卡（三档情景+时间轴）/预期清单（过期/即将/本期间/更远分组）。
/// **预期态隔离律**：本格一切数据只读 forecast_entries，永不写流水。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config.dart';
import '../../../core/money.dart';
import '../../../core/theme.dart';
import '../../../core/ui.dart';
import '../../../core/design_tokens.dart';
import '../../../core/time.dart';
import '../../../data/entities.dart';
import '../../../data/forecast_dao.dart';
import '../../../l10n/app_localizations.dart';
import '../account_providers.dart';
import '../forecast_detail_sheet.dart';
import '../forecast_projection.dart';
import '../ledger_filter.dart';
import '../providers.dart';

class LedgerForecastPage extends ConsumerStatefulWidget {
  const LedgerForecastPage({super.key});

  @override
  ConsumerState<LedgerForecastPage> createState() =>
      _LedgerForecastPageState();
}

class _LedgerForecastPageState extends ConsumerState<LedgerForecastPage> {
  ForecastScenario _scenario = ForecastScenario.neutral;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final entries = ref.watch(forecastProvider).valueOrNull ?? const [];
    final accounts = (ref.watch(accountsProvider).valueOrNull ?? const [])
        .where((a) => a.status == 'on')
        .toList();
    final balances = ref.watch(accountBalancesProvider).valueOrNull ?? {};
    final cats = ref.watch(categoriesProvider).valueOrNull ?? const [];
    final filter = ref.watch(ledgerFilterProvider);
    final period = filter.currentPeriod();
    final today = todayYmd();
    final soonLimit = ymdPlusDays(today, forecastSoonDays());

    // 账户筛选：非空=只看这些账户的预期与余额（未指定账户项不含）
    final accSet = filter.accountUuids;
    final visibleEntries = accSet == null
        ? entries
        : entries
            .where((e) =>
                e.accountUuid != null && accSet.contains(e.accountUuid))
            .toList();
    final scopedAccounts =
        accSet == null ? accounts : accounts.where((a) => accSet.contains(a.uuid)).toList();
    int startBalance = 0;
    for (final a in scopedAccounts) {
      startBalance += balances[a.uuid] ?? 0;
    }

    // 本期预期（完整计划视角：含已到期）
    final totals = forecastTotalsInRange(
      entries: visibleEntries,
      fromYmd: localYmd(period.start),
      toYmd: localYmd(period.end.subtract(const Duration(days: 1))),
    );

    // 余额推演（视界=90 天常量；情景分档）
    final projection = projectBalances(
      startBalance: startBalance,
      entries: visibleEntries,
      todayYmd: today,
      horizonDays: kForecastHorizonDays,
      scenario: _scenario,
    );

    // 清单分组：按「下一个未来发生日」归属（无未来发生=已过期）
    final groups = _groupEntries(visibleEntries, today, period, soonLimit);
    final expiredCount =
        groups[_FcGroup.expired]?.length ?? 0;

    return ListView(
      padding: EdgeInsets.only(bottom: listBottomPadding()),
      children: [
        _hintBar(context, l10n),
        _periodCard(context, l10n, totals),
        // 需求层次分布卡（2026-12-07 负责人拍板「需求层次分析视图」）：
        // 本月支出按一级分类（马斯洛骨架）聚合——生存/健康/成长/社交/品质/
        // 意外的资金分布，一眼看清「钱花在哪层需求」
        _hierarchyCard(context, ref, l10n),
        _projectionCard(context, l10n, projection, today),
        if (entries.isEmpty)
          EmptyTaskCard(message: l10n.fcEmpty)
        else ...[
          for (final g in _FcGroup.values)
            if ((groups[g] ?? const []).isNotEmpty) ...[
              _groupHeader(context, l10n, g, expiredCount),
              for (final item in groups[g]!)
                _entryRow(context, l10n, item, cats, today),
            ],
        ],
      ],
    );
  }

  // ---------- 需求层次分布卡（2026-12-07 负责人拍板分析视图） ----------

  Widget _hierarchyCard(
      BuildContext context, WidgetRef ref, AppLocalizations l10n) {
    final rows = ref.watch(hierarchySpendProvider).valueOrNull ?? const [];
    if (rows.isEmpty) return const SizedBox.shrink();
    final total = rows.fold<int>(0, (a, r) => a + r.cents);
    if (total == 0) return const SizedBox.shrink();
    return Container(
      margin: EdgeInsets.symmetric(
          horizontal: sectionPadding(), vertical: tightGap()),
      padding: EdgeInsets.symmetric(horizontal: rowGap(), vertical: rowGap()),
      decoration: BoxDecoration(
        color: context.dt.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(radiusCard()),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: fineGap()),
            child: Text(l10n.hierarchyCardTitle,
                style: textSubtitle(context)),
          ),
          for (final r in rows)
            Padding(
              padding: EdgeInsets.only(bottom: fineGap()),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(
                        child: Text(r.name, style: textBodySecondary(context))),
                    Text(formatCents(r.cents), style: textBodySecondary(context)),
                    SizedBox(width: rowGap()),
                    Text('${(r.cents * 100 / total).round()}%',
                        style: textCaption(context)),
                  ]),
                  SizedBox(height: fineGap()),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(radiusCard()),
                    child: LinearProgressIndicator(
                      value: r.cents / total,
                      minHeight: hierarchyBarHeight(),
                      color: context.dt.primary,
                      backgroundColor: context.dt.surfaceContainer,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ---------- 免责提示条（健康域同款明示纪律） ----------

  Widget _hintBar(BuildContext context, AppLocalizations l10n) {
    return Container(
      margin: EdgeInsets.symmetric(
          horizontal: sectionPadding(), vertical: tightGap()),
      padding: EdgeInsets.symmetric(horizontal: rowGap(), vertical: fineGap()),
      decoration: BoxDecoration(
        color: context.dt.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(radiusCard()),
      ),
      child: Row(children: [
        Icon(Icons.info_outline, size: 16, color: context.dt.tertiary),
        SizedBox(width: fineGap()),
        Expanded(
          child: Text(l10n.fcHint,
              style: TextStyle(
                  fontSize: fontSizeSm(), color: context.dt.onSurfaceVariant)),
        ),
      ]),
    );
  }

  // ---------- 本期预期卡 ----------

  Widget _periodCard(
      BuildContext context, AppLocalizations l10n, ForecastTotals totals) {
    return Container(
      margin: EdgeInsets.symmetric(
          horizontal: sectionPadding(), vertical: tightGap()),
      padding: EdgeInsets.all(blockGap()),
      decoration: BoxDecoration(
        color: context.dt.secondaryContainer,
        borderRadius: BorderRadius.circular(DtRadius.card),
      ),
      child: Column(children: [
        Text(l10n.fcPeriodTitle,
            style: TextStyle(
                fontSize: 12,
                color: context.dt.onSecondaryContainer.withValues(alpha: .72))),
        SizedBox(height: fineGap()),
        Row(children: [
          Expanded(
            child: _cell(context, formatCents(totals.income),
                l10n.ledgerSummaryIncome, context.dt.onSecondaryContainer),
          ),
          Expanded(
            child: _cell(context, formatCents(totals.expense),
                l10n.ledgerSummaryExpense, context.dt.onSecondaryContainer),
          ),
          Expanded(
            child: _cell(context, formatCents(totals.net),
                l10n.fcExpectedNet, totals.net >= 0 ? context.dt.onSecondaryContainer : context.dt.error,
                bold: true),
          ),
        ]),
      ]),
    );
  }

  Widget _cell(BuildContext context, String value, String label, Color color,
      {bool bold = false}) {
    return Column(children: [
      Text(value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
              fontSize: 17,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
              color: color,
              fontFeatures: kTabularNums)),
      SizedBox(height: fineGap()),
      Text(label,
          style: TextStyle(
              fontSize: 11,
              color: context.dt.onSecondaryContainer.withValues(alpha: .72))),
    ]);
  }

  // ---------- 余额推演卡 ----------

  Widget _projectionCard(BuildContext context, AppLocalizations l10n,
      ForecastProjection p, String today) {
    final horizonEnd = ymdPlusDays(today, kForecastHorizonDays);
    return Container(
      margin: EdgeInsets.symmetric(
          horizontal: sectionPadding(), vertical: tightGap()),
      padding: EdgeInsets.all(formGap()),
      decoration: BoxDecoration(
        color: context.dt.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(DtRadius.card),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(l10n.fcProjectionTitle,
                style: TextStyle(
                    fontSize: fontSizeSm(), fontWeight: FontWeight.w600)),
          ),
          Text(l10n.fcHorizonDays(kForecastHorizonDays),
              style: TextStyle(
                  fontSize: fontSizeSm(),
                  color: context.dt.onSurfaceVariant)),
        ]),
        SizedBox(height: formGap()),
        SegmentedButton<ForecastScenario>(
          segments: [
            ButtonSegment(
                value: ForecastScenario.conservative,
                label: Text(l10n.fcScenarioConservative)),
            ButtonSegment(
                value: ForecastScenario.neutral,
                label: Text(l10n.fcScenarioNeutral)),
            ButtonSegment(
                value: ForecastScenario.optimistic,
                label: Text(l10n.fcScenarioOptimistic)),
          ],
          selected: {_scenario},
          onSelectionChanged: (s) => setState(() => _scenario = s.first),
        ),
        SizedBox(height: blockGap()),
        Text(
          '${p.endBalance >= 0 ? '' : '-'}${formatCents(p.endBalance.abs())}',
          style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: p.endBalance >= 0
                  ? context.dt.onSurface
                  : context.dt.error,
              fontFeatures: kTabularNums),
        ),
        if (p.low != null) ...[
          SizedBox(height: fineGap()),
          Text(
            l10n.fcLowestAt(_shortDate(p.low!.date), formatCents(p.low!.balance)),
            style: TextStyle(
                fontSize: fontSizeSm(), color: context.dt.onSurfaceVariant),
          ),
        ],
        if (p.shortfall) ...[
          SizedBox(height: formGap()),
          Container(
            padding: EdgeInsets.symmetric(
                horizontal: rowGap(), vertical: fineGap()),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.errorContainer,
              borderRadius: BorderRadius.circular(radiusCard()),
            ),
            child: Row(children: [
              Icon(Icons.warning_amber_rounded,
                  size: 16, color: Theme.of(context).colorScheme.onErrorContainer),
              SizedBox(width: fineGap()),
              Expanded(
                child: Text(
                  l10n.fcShortfall(
                      _shortDate(p.low!.date), formatCents(p.low!.balance.abs())),
                  style: TextStyle(
                      fontSize: fontSizeSm(),
                      color: Theme.of(context).colorScheme.onErrorContainer),
                ),
              ),
            ]),
          ),
        ],
        if (p.points.isNotEmpty) ...[
          SizedBox(height: formGap()),
          SizedBox(
            height: overviewChartHeight(),
            child: CustomPaint(
              painter: _FcWeeklyPainter(points: p.points, start: p.startBalance, context: context, from: today, to: horizonEnd),
              size: Size.infinite,
            ),
          ),
        ],
      ]),
    );
  }

  String _shortDate(String ymd) {
    final d = DateTime.parse(ymd);
    return '${d.month}/${d.day}';
  }

  // ---------- 分组与清单 ----------

  Map<_FcGroup, List<ForecastEntry>> _groupEntries(List<ForecastEntry> entries,
      String today, LedgerPeriod period, String soonLimit) {
    final out = <_FcGroup, List<ForecastEntry>>{};
    final pStart = localYmd(period.start);
    final pEnd = localYmd(period.end.subtract(const Duration(days: 1)));
    for (final e in entries) {
      final next = _nextOccurrence(e, today);
      _FcGroup g;
      if (next == null) {
        g = _FcGroup.expired;
      } else if (next.compareTo(soonLimit) <= 0) {
        g = _FcGroup.soon;
      } else if (next.compareTo(pStart) >= 0 && next.compareTo(pEnd) <= 0) {
        g = _FcGroup.period;
      } else {
        g = _FcGroup.later;
      }
      out.putIfAbsent(g, () => []).add(e);
    }
    for (final g in _FcGroup.values) {
      out[g]?.sort((a, b) {
        final na = _nextOccurrence(a, today) ?? a.expectedDate;
        final nb = _nextOccurrence(b, today) ?? b.expectedDate;
        return na.compareTo(nb);
      });
    }
    return out;
  }

  /// 下一个未来发生日（含今天）；null=已无未来发生
  String? _nextOccurrence(ForecastEntry e, String today) {
    final occ = ForecastDao.occurrencesInRange(
      expectedDate: e.expectedDate,
      repeat: e.repeat,
      repeatUntil: e.repeatUntil,
      fromYmd: today,
      toYmd: ymdPlusDays(today, 400),
    );
    return occ.isEmpty ? null : occ.first;
  }

  Widget _groupHeader(BuildContext context, AppLocalizations l10n,
      _FcGroup g, int expiredCount) {
    final label = switch (g) {
      _FcGroup.expired => l10n.fcGroupExpired,
      _FcGroup.soon => l10n.fcGroupSoonDays(forecastSoonDays()),
      _FcGroup.period => l10n.fcGroupPeriod,
      _FcGroup.later => l10n.fcGroupLater,
    };
    return Padding(
      padding: EdgeInsets.fromLTRB(
          sectionPadding() + 4, blockGap(), sectionPadding() + 4, tightGap()),
      child: Row(children: [
        Expanded(
          child: Text(label,
              style: TextStyle(
                  fontSize: fontSizeSm(), fontWeight: FontWeight.w600)),
        ),
        if (g == _FcGroup.expired)
          TextButton(
            onPressed: () async {
              final n = await ref
                  .read(dbProvider)
                  .forecastDao
                  .purgeExpired(todayYmd());
              if (!context.mounted) return;
              showAppSnackBar(
                  context,
                  message: n > 0
                      ? l10n.fcPurgeDone(n)
                      : l10n.fcPurgeNone);
            },
            child: Text(l10n.fcPurge),
          ),
      ]),
    );
  }

  Widget _entryRow(BuildContext context, AppLocalizations l10n,
      ForecastEntry e, List<Category> cats, String today) {
    final next = _nextOccurrence(e, today);
    final expired = next == null;
    final cat = cats.where((c) => c.uuid == e.categoryUuid).firstOrNull;
    final title = cat?.name ??
        (e.note ?? (e.isIncome ? l10n.kindIncome : l10n.kindExpense));
    final dateStr = next ?? e.expectedDate;
    final certainty = switch (e.certainty) {
      'committed' => l10n.fcCertaintyCommitted,
      'likely' => l10n.fcCertaintyLikely,
      'possible' => l10n.fcCertaintyPossible,
      _ => e.certainty,
    };
    final repeat = e.repeat == 'none'
        ? null
        : switch (e.repeat) {
            'weekly' => l10n.fcRepeatWeekly,
            'monthly' => l10n.fcRepeatMonthly,
            'quarterly' => l10n.fcRepeatQuarterly,
            'yearly' => l10n.fcRepeatYearly,
            _ => e.repeat,
          };
    final row = RecordCard(
      child: ListTile(
        leading: CircleAvatar(
          child: Icon(
            e.isIncome
                ? Icons.south_west_outlined
                : Icons.north_east_outlined,
            size: iconSizeMd(),
          ),
        ),
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Row(children: [
          Flexible(
            child: Text(
              '$dateStr · $certainty${repeat != null ? ' · $repeat' : ''}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textCaption(context),
            ),
          ),
        ]),
        trailing: Text(
          '${e.isIncome ? '+' : '-'}${formatCents(e.amount)}',
          style: TextStyle(
            fontSize: fontSizeLg(),
            fontWeight: FontWeight.w600,
            color: e.isIncome ? context.dt.primary : context.dt.onSurfaceVariant,
            fontFeatures: kTabularNums,
          ),
        ),
        onTap: () => showForecastDetailSheet(context, e),
      ),
    );
    return expired ? Opacity(opacity: 0.45, child: row) : row;
  }
}

enum _FcGroup { expired, soon, period, later }

/// 周净流柱状（视界内按周聚合；正=primary 负=onSurfaceVariant；
/// 纯 CustomPaint 零图表库——与概览④趋势柱同语言）
class _FcWeeklyPainter extends CustomPainter {
  _FcWeeklyPainter(
      {required this.points,
      required this.start,
      required this.context,
      required this.from,
      required this.to});

  final List<ForecastPoint> points;
  final int start;
  final BuildContext context;
  final String from;
  final String to;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    final fromDate = DateTime.parse(from);
    final totalDays =
        DateTime.parse(to).difference(fromDate).inDays + 1;
    final weeks = (totalDays / 7).ceil();
    final netByWeek = List<int>.filled(weeks, 0);
    var prev = start;
    for (final p in points) {
      final w = (DateTime.parse(p.date).difference(fromDate).inDays) ~/ 7;
      if (w < 0 || w >= weeks) continue;
      netByWeek[w] += p.balance - prev;
      prev = p.balance;
    }
    final maxAbs = netByWeek.map((v) => v.abs()).fold(0, (a, b) => a > b ? a : b);
    if (maxAbs == 0) return;
    final posColor = context.dt.primary;
    final negColor = context.dt.onSurfaceVariant;
    final midY = size.height / 2;
    final barW = size.width / weeks * 0.4;
    for (var i = 0; i < weeks; i++) {
      final v = netByWeek[i];
      if (v == 0) continue;
      final h = v.abs() / maxAbs * (size.height / 2 - 3);
      final cx = size.width / weeks * i + size.width / weeks / 2;
      final rect = v > 0
          ? Rect.fromLTWH(cx - barW / 2, midY - h, barW, h)
          : Rect.fromLTWH(cx - barW / 2, midY, barW, h);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(2)),
        Paint()..color = v > 0 ? posColor : negColor,
      );
    }
    // 零轴
    final axis = Paint()
      ..color = context.dt.onSurfaceVariant.withValues(alpha: .35)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, midY), Offset(size.width, midY), axis);
  }

  @override
  bool shouldRepaint(covariant _FcWeeklyPainter old) =>
      old.points != points || old.start != start;
}
