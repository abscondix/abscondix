/// 体检指标视图 + 指标表单（MetricDialog）。
// （2026-09-18 质量清洗批：自 health_page.dart 拆出，纯移动零行为变化）
library;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/time.dart' show appNow;
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../data/health_dao.dart';
import '../../l10n/app_localizations.dart';
import '../groups/shared_badge.dart';
import '../ledger/providers.dart' show dbProvider;
import 'kind_prefs.dart';
import '../settings/layout_prefs.dart' show prefsDaoProvider;
import 'health_providers.dart';

/// 体检指标 Tab：类型筛选 + 摘要 + 列表（无图表依赖——趋势分析属 P4 AI 管道）
class HealthMetricsView extends ConsumerStatefulWidget {
  const HealthMetricsView({super.key});

  @override
  ConsumerState<HealthMetricsView> createState() => HealthMetricsViewState();
}

class HealthMetricsViewState extends ConsumerState<HealthMetricsView> {
  /// null=全部
  String? _type;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = context.tokens;
    final all =
        ref.watch(healthMetricsProvider).valueOrNull ?? const <HealthMetricEntry>[];

    // 筛选候选：种类字典（可编辑可同步）+ 数据中出现的自定义类型（字典序）
    final presets = (ref.watch(metricTypesProvider).valueOrNull ?? kDefaultMetricKinds)
        .map((e) => e.id).toList();
    final customs = all.map((m) => m.type).where((t) => !presets.contains(t)).toSet().toList()..sort();

    final rows = _type == null ? all : all.where((m) => m.type == _type).toList();

    if (all.isEmpty) {
      // 四轮统一律：空态不设钮——新增唯一入口=壳层 FAB
      return EmptyState(
        icon: Icons.monitor_heart_outlined,
        message: l10n.metricEmpty,
      );
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(height: fineGap()),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: sectionPadding()),
        child: Row(children: [
          for (final t in [null, ...presets, ...customs])
            Padding(
              padding: EdgeInsets.only(right: fineGap()),
              child: ChoiceChip(
                label: Text(metricTypeLabel(t, l10n,
                    ref.watch(metricKindNamesProvider).valueOrNull),
                    maxLines: 1),
                selected: _type == t,
                onSelected: (_) => setState(() => _type = t),
              ),
            ),
        ]),
      ),
      // 趋势速览卡（2026-09-25）：全部视图时按类型汇总最近 8 次可数值化指标
      // （血压"120/80"等文本值类型不参与——value 为开放文本，仅数值可解者成条）
      ?_trendCard(context, all, tokens, l10n),
      if (_type != null && rows.isNotEmpty) _summary(context, rows, tokens, l10n),
      Expanded(
        child: rows.isEmpty
            ? Center(
                child: Text(l10n.metricEmpty,
                    style: TextStyle(color: tokens.textTertiary)))
            : ListView.builder(
                padding: EdgeInsets.only(bottom: listBottomPadding()),
                itemCount: rows.length,
                itemBuilder: (_, i) => RecordCard(child: _tile(context, rows[i], tokens, l10n)),
              ),
      ),
    ]);
  }

  /// 趋势速览卡（2026-09-25）：每类型一行（类型名 · 最近值+单位 · 最近 8 次
  /// 迷你趋势条 ▁▂▃…旧→新）；最近 8 条中含不可数值化记录的类型整行不参与；
  /// 不足 2 个点的类型不参与；最多 4 行（最近录入的类型优先）。
  Widget? _trendCard(BuildContext context, List<HealthMetricEntry> all,
      DesignTokens tokens, AppLocalizations l10n) {
    const maxPoints = 8, maxRows = 4;
    final names = ref.watch(metricKindNamesProvider).valueOrNull;
    final groups = <String, List<HealthMetricEntry>>{};
    for (final m in all) {
      groups.putIfAbsent(m.type, () => []).add(m);
    }
    final rows = <({String label, String latest, String? unit, String spark, String date})>[];
    for (final e in groups.entries) {
      final recent = e.value.take(maxPoints).toList().reversed.toList(); // 旧→新
      if (recent.length < 2) continue;
      final nums = [for (final m in recent) double.tryParse(m.value.trim())];
      if (nums.any((v) => v == null)) continue;
      rows.add((
        label: metricTypeLabel(e.key, l10n, names),
        latest: recent.last.value,
        unit: metricUnitLabel(e.key, l10n),
        spark: sparkBlocks(nums.cast<double>()),
        date: recent.last.date,
      ));
    }
    if (rows.isEmpty) return null;
    rows.sort((a, b) => b.date.compareTo(a.date));
    return Padding(
      padding: EdgeInsets.fromLTRB(
          sectionPadding(), rowGap(), sectionPadding(), fineGap()),
      child: Card(
        child: Padding(
          padding: EdgeInsets.all(sectionPadding()),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.metricTrendTitle,
                  style: TextStyle(
                      fontSize: fontSizeSm(),
                      fontWeight: FontWeight.w600,
                      color: tokens.textTertiary)),
              SizedBox(height: fineGap()),
              for (final r in rows.take(maxRows))
                Padding(
                  padding: EdgeInsets.only(bottom: fineGap()),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(r.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: fontSizeSm(),
                                color: tokens.textSecondary)),
                      ),
              // 长自由数值窄屏收缩（2026-09-29 交互态批实锚：value 是自由文本，
              // 320px x1.3 下 latest+spark 双裸 Text 顶爆行——Flexible 收缩+截断）
                      Flexible(
                        child: Text(
                            // CR-B4-14：单位拼接与 valueWithUnit 同款留空格
                            r.unit == null || r.unit!.isEmpty
                                ? r.latest
                                : '${r.latest} ${r.unit}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: fontSizeSm(),
                                fontWeight: FontWeight.w600,
                                fontFeatures: kTabularNums)),
                      ),
                      SizedBox(width: formGap()),
                      Flexible(
                        child: Text(r.spark,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: fontSizeSm(),
                                fontFeatures: kTabularNums,
                                color: tokens.textTertiary)),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// 选中类型时：最新/最早/条数摘要（记录展示，不评价不建议）
  Widget _summary(
      BuildContext context, List<HealthMetricEntry> rows, DesignTokens tokens, AppLocalizations l10n) {
    final latest = rows.first;
    final earliest = rows.last;
    Widget cell(String label, String value, String sub) => Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label,
                  style: textCaption(context)),
              Text(value,
                  style: TextStyle(
                      fontSize: fontSizeLg(),
                      fontWeight: FontWeight.w600,
                      fontFeatures: kTabularNums),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              Text(sub,
                  style: textCaption(context),
                  maxLines: 1),
            ],
          ),
        );
    return RecordCard(
      padding: EdgeInsets.fromLTRB(sectionPadding(), rowGap(), sectionPadding(), fineGap()),
      child: Padding(
        padding: EdgeInsets.all(sectionPadding()),
        child: Row(
          children: [
            cell(l10n.metricLatest, valueWithUnit(latest.value, _type, l10n), latest.date),
            cell(l10n.metricEarliest, valueWithUnit(earliest.value, _type, l10n), earliest.date),
            cell(l10n.metricCount, l10n.metricCountN('${rows.length}'), ''),
          ],
        ),
      ),
    );
  }

  Widget _tile(
      BuildContext context, HealthMetricEntry m, DesignTokens tokens, AppLocalizations l10n) {
    return AmountListRow(
      leading: DateChip(m.date, tokens: tokens),
      title: Text(
        metricTypeLabel(m.type, l10n, ref.watch(metricKindNamesProvider).valueOrNull),
        style:  textBody(context),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      // 长自由数值窄屏两行换行（2026-09-29 动态字号批定稿：原 scaleDown 会把
      // 长数值钉死在限宽上——系统字体放大被全部吃掉（复现实锚：195px->195px），
      // 无障碍语义反转；wrap 保留全部信息且字号真实跟随，超两行才截断）
      // 行结构治本（2026-10-02）：ListTile→显式 Row+Expanded（窄屏×字体缩放
      // trailing 出屏风险同族，trailingWrap=true 保留 wrap 语义）
      trailingText: valueWithUnit(m.value, m.type, l10n),
      trailingWrap: true,
      trailingStyle: TextStyle(
          fontSize: fontSizeLg(),
          fontWeight: FontWeight.w600,
          fontFeatures: kTabularNums),
      // 统一行副标题（2026-10-01 验收批）：徽章独立行永不截断
      subtitle: (m.note ?? '').isEmpty && m.groupId == null
          ? null
          : SharedRowSubtitle(
              text: m.note ?? '',
              style: textCaption(context),
              groupId: m.groupId,
              ownerId: m.ownerId,
            ),
      //（2026-11-12 全屏铺开批⑤）
      onTap: () {
        final g = FormCloseGuard();
        showFormSheetViewport<void>(
            context: context,
            fullscreen: true,
            fullscreenTitle: l10n.metricEdit,
            onWillClose: g.intercept,
            builder: (dctx) => MetricDialog(existing: m, closeGuard: g));
      },
    );
  }
}

/// 新增/编辑指标弹层（类型=预置下拉+自定义输入；数值=自由文本）
class MetricDialog extends ConsumerStatefulWidget {
  const MetricDialog({super.key, this.existing, this.closeGuard});

  final HealthMetricEntry? existing;

  /// 全屏壳返回守卫（2026-11-12 铺开批⑤）。
  final FormCloseGuard? closeGuard;

  @override
  ConsumerState<MetricDialog> createState() => MetricDialogState();
}

class MetricDialogState extends ConsumerState<MetricDialog> {
  late final _value = TextEditingController(text: widget.existing?.value ?? '');
  late final _note = TextEditingController(text: widget.existing?.note ?? '');
  DateTime _date = appNow();
  late String _type;

  /// 弹层内联校验错误（2026-09-24 统一件，见 core/ui.dart 组注释）
  late final _errs = InlineFormErrors(setState);

  bool _touched = false; // 交互即脏（2026-11-12 铺开批⑤）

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
    bindTextChangeListeners([_value, _note], () => _touched = true);
    // 未知/已删种类原样保留（items 兜底项显示——开放字符串语义）
    _type = widget.existing?.type ?? 'bp';
  }

  @override
  void dispose() {
    widget.closeGuard?.unbind();
    _value.dispose();
    _note.dispose();
    super.dispose();
  }

  String _fmt(DateTime d) => d.toIso8601String().substring(0, 10);

  Future<void> _save() async {
    final dao = ref.read(dbProvider).healthDao;
    final type = _type;
    // 弹层内联校验（2026-09-24 统一件）：数值必填——原为 DAO 抛错 SnackBar
    // （弹层开着=被盖住看不见）
    if (_value.text.trim().isEmpty) {
      _errs.set('value', AppLocalizations.of(context)!.metricValueRequired);
      return;
    }
    await runFormSave(context, _errs, () async {
      if (widget.existing == null) {
        await dao.insertMetric(
            date: _fmt(_date), type: type, value: _value.text, note: _note.text);
      } else {
        await dao.updateMetric(widget.existing!.uuid,
            date: _fmt(_date), type: type, value: _value.text, note: _note.text);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // 种类字典（分类中心可编辑、可同步；当前值不在字典中兜底置顶）+ 行内新建
    final presets =
        ref.watch(metricTypesProvider).valueOrNull ?? kDefaultMetricKinds;
    final options = presets.any((e) => e.id == _type)
        ? presets
        : [KindEntry(id: _type, name: _type), ...presets];

    final fields = Padding(
      padding: EdgeInsets.symmetric(horizontal: sectionPadding()),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
              OutlinedButton(
                onPressed: () async {
                  final d = await pickLocalDate(context,
                      initialDate: _date,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100));
                  if (d != null && mounted) setState(() => _date = d);
                },
                child: Text(l10n.metricDatePick(_fmt(_date))),
              ),
              SizedBox(height: formGap()),
              // 指标类型（统一件：字典可编辑可同步 + 行内新建）
              AppDropdown<String>(
                value: _type,
                label: l10n.metricTypeLabel,
                options: [
                  for (final t in options)
                    (t.id,
                        metricTypeLabel(t.id, l10n,
                            ref.watch(metricKindNamesProvider).valueOrNull)),
                ],
                onNew: () async {
                  final name = await promptNewName(context,
                      title: l10n.kindListAdd, label: l10n.metricTypeLabel);
                  if (name == null) return null;
                  final kinds =
                      ref.read(metricTypesProvider).valueOrNull ?? kDefaultMetricKinds;
                  if (!kinds.any((e) => e.id == name)) {
                    await saveKindList(ref.read(prefsDaoProvider), kPrefMetricKinds,
                        [...kinds, KindEntry(id: name, name: name)]);
                    ref.invalidate(metricTypesProvider);
                  }
                  return name;
                },
                onChanged: (v) => setState(() => _type = v ?? 'bp'),
              ),
              SizedBox(height: formGap()),
              TextField(
                controller: _value,
                autofocus: true,
                onChanged: (_) => _errs.clear('value'),
                decoration: InputDecoration(
                    labelText: reqMark(l10n.metricValueLabel),
                    errorText: _errs.of('value'),
                    hintText: l10n.metricValueHint,
                    suffixText: metricUnitLabel(_type, l10n),
                    border: const OutlineInputBorder()),
              ),
              InlineErrorText(_errs.of('form')),
              SizedBox(height: formGap()),
              noteField(_note, l10n),
              SizedBox(height: blockGap()),
            ],
        ),
      );
    return FormSheetViewportLayout(
      // 全屏铺开批⑤：标题已上移壳 AppBar
      title: widget.closeGuard == null
          ? Text(widget.existing == null ? l10n.metricAdd : l10n.metricEdit)
          : null,
      actions: formDialogActions(context,
          onCancel: _requestClose,
          onDelete: widget.existing == null
              ? null
              : () async {
                  await ref.read(dbProvider).healthDao.softDeleteMetric(widget.existing!.uuid);
                  if (context.mounted) Navigator.pop(context);
                },
          onConfirm: _save),
      child: fields,
    );
  }
}


/// 指标表单直开（空态/快捷录入共用）
/// 新增指标弹层公开入口（2026-10-12 批：面板跨域直开需 existing 入口——
/// 原入口无参，编辑态走行内 tap）
Future<void> showMetricFormDialogEx(BuildContext context,
    [HealthMetricEntry? existing]) {
  final l10n = AppLocalizations.of(context)!;
  final guard = FormCloseGuard();
  return showFormSheetViewport<void>(
      context: context,
      fullscreen: true,
      fullscreenTitle: existing == null ? l10n.metricAdd : l10n.metricEdit,
      onWillClose: guard.intercept,
      builder: (dctx) => MetricDialog(existing: existing, closeGuard: guard));
}

void showMetricFormDialog(BuildContext context) {
  showMetricFormDialogEx(context);
}
