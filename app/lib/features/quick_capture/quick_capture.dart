/// 域 + 号（Quick Capture 单主钮·2026-10-09 统一验收批⑧项目决策：
/// 每域一个 + 即可——太多角标是累赘）。**主钮=当前域·当前形态的新增动作**：
///
/// - ledger → 记一笔
/// - items → 实物/虚拟格=新增物品；地点格=新增地点；保险库格=新增保险库条目
/// - health → 按格直开对应表单（就诊/指标/用药/检查——知情同意门控）
/// - today → 今日/日程格=新日程；清单格=新建清单；健忘格=页内自带输入无 FAB
///
/// Tooltip 即语义标签：web 自动化/无障碍可定位（ui_selftest 实锚通道）。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ui.dart' show showFormSheet, FormCloseGuard;
import '../../l10n/app_localizations.dart';
import '../checklist/checklists_page.dart' show showChecklistEditor;
import '../health/health_providers.dart'
    show healthConsentProvider, healthSegProvider;
import '../health/visits_view.dart' show showVisitFormDialog;
import '../health/exams_view.dart' show showExamFormDialog;
import '../health/metrics_view.dart' show showMetricFormDialog;
import '../health/meds_view.dart' show showMedFormDialog;
import '../items/item_form.dart' show showItemFormDialog;
import '../items/pages/data_page.dart' show showDataAddPicker;
import '../notes/note_form.dart' show showNoteFormDialog;
import '../items/providers.dart' show itemsSegProvider;
import '../emergency/kit_page.dart' show KitEditorPage;
import '../forget/forget_card.dart' show showForgetFormDialog;
import '../sync/sync_providers.dart' show e2eeOnProvider;
import '../ledger/add_transaction_sheet.dart' show showAddTransactionSheet;
import '../ledger/account_dialog.dart' show showAccountDialog;
import '../ledger/forecast_form.dart' show showForecastFormDialog;
import '../ledger/pages/ledger_home_page.dart' show scanReceiptForResult;
import '../ledger/providers.dart'
    show booksProvider, ledgerBookSegProvider, ledgerSegProvider, kLedgerSegForecast;
import '../health/ocr/text_recognizer.dart' show ocrRecognizerProvider;
import '../schedule/schedule_page.dart'
    show showScheduleFormDialog, todaySegProvider;
import '../vault/vault_box.dart' show showVaultPickSheet;
import '../vault/vault_page.dart' show vaultUnlockedThisSession;

/// 域 + 号：壳层唯一挂载（Scaffold FAB 位）。
/// [tabId]=当前域 id（home_shell：ledger/items/health/today）。
class QuickCaptureFab extends ConsumerWidget {
  const QuickCaptureFab({super.key, this.tabId = 'ledger'});

  final String tabId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    // 健康知情同意门（PIPL 单独同意）：未同意不出现健康录入入口
    final consented = tabId != 'health' ||
        (ref.watch(healthConsentProvider).valueOrNull ?? false);

    String? tooltip;
    VoidCallback? onTap;

    switch (tabId) {
      case 'items':
        // 四轮验收统一律：FAB=唯一新增入口，逐格感知（含应急包格）；
        // 件⑤扩批：格态真源 itemsSegProvider（id 语义）
        final seg = ref.watch(itemsSegProvider);
        if (seg == 'kit') {
          tooltip = l10n.kitAddNew;
          //（2026-11-12 全屏铺开批⑦）
          onTap = () {
            final g = FormCloseGuard();
            showFormSheet<void>(
                context: context,
                fullscreen: true,
                fullscreenTitle: l10n.kitConfigure,
                onWillClose: g.intercept,
                builder: (_) => KitEditorPage(kitId: null, closeGuard: g));
          };
        } else if (seg == 'vault') {
          // 批B 收纳化：保险箱 + =从各格挑选已存条目挪入（不再新增条目）
          tooltip = l10n.quickCaptureVault;
          final locked = (ref.watch(e2eeOnProvider).valueOrNull ?? false) &&
              !vaultUnlockedThisSession();
          onTap = locked ? null : () => showVaultPickSheet(context, ref);
        } else if (seg == 'notes') {
          // 速记格（批A3 拆独立格）：FAB 直派速记弹窗
          tooltip = l10n.noteTitle;
          onTap = () => showNoteFormDialog(context, ref);
        } else if (seg == 'album') {
          // 资料格（批A2 升级聚合+批A3 统一入口）：FAB=类型二次选择
          // （媒体四类/密码类/地点——选择弹窗内再走各自表单）
          tooltip = l10n.albumTitle;
          onTap = () => showDataAddPicker(context, ref);
        } else {
          // kind 格（批A4 直派）：实物格+→直接实物表单（initialKind 预选，
          // 表单内 kind 切换 chips 隐去）；'kind:xxx' 中的 xxx 即 kind
          tooltip = l10n.quickCaptureItem;
          final kind =
              seg.startsWith('kind:') ? seg.substring(5) : null;
          onTap = () => showItemFormDialog(context, initialKind: kind);
        }
      case 'health':
        if (!consented) {
          tooltip = null; // 未同意门接管（域页同意门引导）
        } else {
          // 2026-10-16 2c 就医拆 tab：care 混排格拆 'visits'/'exams' 两格
          // ——FAB 按格直派（原弹层类型选择撤）
          switch (ref.watch(healthSegProvider)) {
            case 'meds':
              tooltip = l10n.quickCaptureHealthMed;
              onTap = () => showMedFormDialog(context);
            case 'metrics':
              tooltip = l10n.quickCaptureHealthMetric;
              onTap = () => showMetricFormDialog(context);
            case 'visits':
              tooltip = l10n.healthAdd;
              onTap = () => showVisitFormDialog(context);
            default:
              tooltip = l10n.examAdd;
              onTap = () => showExamFormDialog(context);
          }
        }
      case 'today':
        // 件⑤ id 语义：'today'/'schedule'/'checklist'/'forget'（布局重排
        // 后 index 漂移；FAB 上下文按格 id 分派）
        // 拍板 2026-10-18：「今天」格=聚合统计页无新增语义——FAB 由壳层
        // 直接不挂（本分支兜底空；「日程」格恢复新增日程入口）
        switch (ref.watch(todaySegProvider)) {
          case 'checklist':
            tooltip = l10n.clNew;
            onTap = () => showChecklistEditor(context, ref, null);
          case 'forget':
            // 健忘格（五轮重设计：页内输入卡撤——FAB=新增健忘走弹层表单）
            tooltip = l10n.forgetAdd;
            onTap = () => showForgetFormDialog(context, ref);
          default:
            tooltip = l10n.quickCaptureSchedule;
            onTap = () => showScheduleFormDialog(context);
        }
      default:
        // 记账域按格分派（2026-11-13 负责人三定则：每个域每个格的 + 只
        // 新增该格的内容）：概览=统计视图无新增语义（同事务「今天」格
        // 先例）；明细=记一笔；账户=新建账户（表单含初始余额——会计
        // 准则期初口径在表单内）；预算=新增预期项（原批不动）
        final segL = ref.watch(ledgerSegProvider);
        if (segL == 0) {
          // 概览格：无 FAB（tooltip=null → shrink）
        } else if (segL == 2) {
          tooltip = l10n.accountNew;
          onTap = () => showAccountDialog(context, ref);
        } else if (segL == kLedgerSegForecast) {
          tooltip = l10n.quickCaptureForecast;
          onTap = () => showForecastFormDialog(context);
        } else {
        tooltip = l10n.quickCaptureTxn;
        // 十三轮方案 B：+ 号直开表单（零增步），扫收据按钮在表单顶部
        // （Android 且 OCR 可用时挂链；web/桌面无入口同 OCR 纪律）
        // 验收批 2026-10-18：落本=账本格位优先（全部格=不传，表单回落
        // 当前账本并可改选）——格位与 FAB 落本脱节实锚修复
        final seg = ref.watch(ledgerBookSegProvider);
        final books = ref.watch(booksProvider).valueOrNull ?? const [];
        final bookUuid =
            (seg > 0 && seg - 1 < books.length) ? books[seg - 1].uuid : null;
        onTap = () => showAddTransactionSheet(
              context,
              bookUuid: bookUuid,
              scanReceipt: ref.read(ocrRecognizerProvider).supported
                  ? scanReceiptForResult
                  : null,
            );
        }
    }

    if (tooltip == null) {
      return const SizedBox.shrink();
    }
    // 四轮：锁定态=置灰常驻（onPressed null——FloatingActionButton 灰态），
    // 不是隐藏（用户需要看到入口存在但被锁）
    return FloatingActionButton(
      heroTag: 'quick-capture',
      tooltip: tooltip,
      onPressed: onTap,
      child: const Icon(Icons.add),
    );
  }
}
