/// 管理页「洞察」组（P4.2）：总开关 + 参数表单（数字四项，meta JSON 持久化）。
/// 默认关闭不骚扰（2026-09-09 拍板）；参数改动即存，下轮引擎运行生效。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../data/app_db.dart';
import '../../l10n/app_localizations.dart';
import '../ledger/providers.dart' show dbProvider;
import 'insight_engine.dart' show InsightEngine, kMetaInsightEnabled;
import 'insight_rules.dart';
import '../../core/diag_log.dart' show diagLog;

/// 洞察总开关态（管理页与仪表盘共用）
final insightEnabledProvider = FutureProvider<bool>(
  (ref) async =>
      await ref.watch(dbProvider).getMeta(kMetaInsightEnabled) == '1',
);

class InsightSection extends ConsumerStatefulWidget {
  const InsightSection({super.key});

  @override
  ConsumerState<InsightSection> createState() => _InsightSectionState();
}

class _InsightSectionState extends ConsumerState<InsightSection> {
  final _deficit = TextEditingController();
  final _share = TextEditingController();
  final _pile = TextEditingController();
  final _meds = TextEditingController();
  bool _loaded = false;
  InsightParams? _savedParams; // 保存快照（保存状态常显的比较基准，2026-09-11 统一机制）

  @override
  void dispose() {
    _deficit.dispose();
    _share.dispose();
    _pile.dispose();
    _meds.dispose();
    super.dispose();
  }

  Future<void> _load(AppDb db) async {
    if (_loaded) return;
    _loaded = true;
    final p = await _engineProviderFrom(db).readParams();
    if (!mounted) return;
    setState(() {
      _deficit.text = '${p.deficitMonths}';
      _share.text = '${p.categorySharePercent}';
      _pile.text = '${p.schedulePileCount}';
      _meds.text = '${p.medsEndingDays}';
      _savedParams = p;
    });
  }

  InsightEngine _engineProviderFrom(AppDb db) => InsightEngine(db);

  Future<void> _save(AppDb db, AppLocalizations l10n) async {
    final engine = _engineProviderFrom(db);
    final p = InsightParams(
      deficitMonths: int.tryParse(_deficit.text) ?? kInsightDeficitMonths,
      categorySharePercent:
          int.tryParse(_share.text) ?? kInsightCategorySharePercent,
      schedulePileCount: int.tryParse(_pile.text) ?? kInsightSchedulePileCount,
      medsEndingDays: int.tryParse(_meds.text) ?? kInsightMedsEndingDays,
    );
    await engine.writeParams(p);
    if (mounted) setState(() => _savedParams = p);
    // 保存即重跑（与开开关同语义——即时生效，无"下轮"模糊概念）
    try {
      await engine.run();
    } catch (e) {
      diagLog.w('insight', '保存后即时重跑失败（不影响参数保存）: $e');
    }
    if (mounted) showAppSnackBar(context, message: l10n.insightSaved);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final db = ref.watch(dbProvider);
    _load(db);
    final enabled = ref.watch(insightEnabledProvider).valueOrNull ?? false;

    final cur = InsightParams(
      deficitMonths: int.tryParse(_deficit.text) ?? kInsightDeficitMonths,
      categorySharePercent:
          int.tryParse(_share.text) ?? kInsightCategorySharePercent,
      schedulePileCount: int.tryParse(_pile.text) ?? kInsightSchedulePileCount,
      medsEndingDays: int.tryParse(_meds.text) ?? kInsightMedsEndingDays,
    );
    final dirty = _savedParams == null || cur != _savedParams;

    Widget field(TextEditingController c, String label) => TextField(
      controller: c,
      keyboardType: TextInputType.number,
      onChanged: (_) => setState(() {}), // 保存状态即时刷新（统一常显语义）
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        isDense: true,
      ),
    );

    // UI 重构二期批1 收尾（2026-10-17）：块卡化——无头 ManageGroupCard
    // （开关行为卡内首行=行级标题自明；参数表单 Pad 内块）。原外层
    // horizontal sectionPadding 由卡统一（section_padding_test 语义仍守）
    return ManageGroupCard(
      showHeader: false,
      children: [
        SwitchListTile(
          title: Text(l10n.insightEnable),
          subtitle: Text(l10n.insightEnableDesc, style: textCaption(context)),
          value: enabled,
          onChanged: (v) async {
            await db.setMeta(kMetaInsightEnabled, v ? '1' : '0');
            ref.invalidate(insightEnabledProvider);
            if (v) {
              // 开启即跑一轮（不等下次回前台——即时反馈）
              try {
                await _engineProviderFrom(db).run();
              } catch (e) {
                diagLog.w('insight', '开启即跑失败: $e');
              }
            }
          },
        ),
        if (enabled)
          Padding(
            padding: EdgeInsets.all(tightGap() + 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(l10n.insightParamsTitle, style: textCaption(context)),
                    SizedBox(width: formGap()),
                    SavedStateBadge(
                      saved: !dirty,
                      savedLabel: l10n.syncSaved,
                      unsavedLabel: l10n.syncUnsaved,
                    ),
                  ],
                ),
                SizedBox(height: formGap()),
                Wrap(
                  spacing: formGap(),
                  runSpacing: formGap(),
                  children: [
                    SizedBox(
                      width: kInsightParamFieldWidth,
                      child: field(_deficit, l10n.insightParamDeficit),
                    ),
                    SizedBox(
                      width: kInsightParamFieldWidth,
                      child: field(_share, l10n.insightParamShare),
                    ),
                    SizedBox(
                      width: kInsightParamFieldWidth,
                      child: field(_pile, l10n.insightParamPile),
                    ),
                    SizedBox(
                      width: kInsightParamFieldWidth,
                      child: field(_meds, l10n.insightParamMeds),
                    ),
                  ],
                ),
                SizedBox(height: formGap()),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton.tonal(
                    onPressed: () => _save(db, l10n),
                    child: Text(l10n.save),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
