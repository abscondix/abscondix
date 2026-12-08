/// 事务域页（P3 逐域批·IA 定稿：今日视图[落地页]+日程+清单+健忘 三源
/// 合一——四段一级 segmented，v11 原型成型）。
/// 日程=今日/逾期/未来分组 + 新增/编辑/完成（重复推进）；清单=检查清单
/// （v1.3 N3，原 AppBar 入口升一级）；健忘=即焚速记（N1，原仪表盘挂载
/// 迁入）；今日=合流要务+各域摘要卡。
library;

import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/money.dart';
import '../../core/config.dart';
import '../../core/design_tokens.dart';
import '../../core/domain_layout.dart';
import '../../core/seg_pager.dart';
import '../../core/theme.dart';
import '../../core/time.dart';
import '../../core/ui.dart';
import '../trash/trash_page.dart' show TrashScope, TrashPage;
import '../../data/schedule_dao.dart';
import '../../l10n/app_localizations.dart';
import '../checklist/checklists_page.dart';
import '../forget/forget_card.dart' show ForgetListView;
import '../groups/shared_badge.dart';
import '../insight/insight_digest.dart';
import '../manage/domain_layout_editor.dart'
    show
        showDomainLayoutEditor,
        LayoutTabSpec,
        DomainTabsHost,
        domainLayoutProvider;
import '../../core/notify/schedule_notify.dart';
import '../items/providers.dart' show itemRemindersProvider;
import '../ledger/providers.dart' show dbProvider, monthTotalsProvider;
import '../sync/meta_keys.dart' show kMetaBellEnabled, kMetaRebootHintShown;
import '../../core/diag_log.dart' show diagLog;

/// 条目流（Riverpod 管理订阅——裸订阅在 widget 测试环境挂死，vault 切片实锚）
final scheduleEntriesProvider = StreamProvider<List<ScheduleEntry>>(
  (ref) => ref.watch(dbProvider).scheduleDao.watchEntries(),
);

/// 事务域当前 segmented 格（2026-10-09 统一验收批⑧：域 FAB 上下文感知
/// 需读当前格——状态提升全局；0=今日 1=日程 2=清单 3=健忘）
/// 事务域格 id（件⑤·id 语义——布局显隐/排序后 index 不稳定）
const kTodayTabIds = ['today', 'schedule', 'checklist', 'forget'];

/// 事务域当前格（件⑤ 改 id 语义：'today'/'schedule'/'checklist'/'forget'）
final todaySegProvider = StateProvider<String>((ref) => 'today');

/// 系统通知服务（测试可注入假实现）。铃声门（2026-09-10）：meta `bell_enabled`
/// 默认开——挂通知时同步挂原生 USAGE_ALARM 铃声闹钟（MIUI 渠道声劫持治本）。
final notifyProvider = Provider<NotifyService>((ref) {
  return SystemNotifyService(
    bellGate: () async {
      final db = ref.read(dbProvider);
      return await db.getMeta(kMetaBellEnabled) != '0';
    },
  );
});

/// 保存/变更后重排该条目的系统通知（编辑/完成推进/删除时也走这里取消）。
/// 返回 null=成功；非 null=失败原因（保存流程弹给用户，辅助排障——MIUI 省电/通知权限）。
Future<String?> rescheduleNotify(
  WidgetRef ref,
  ScheduleEntry? e, {
  String Function(String timeOrDate)? bodyOf,
  String? bellHint,
}) async {
  final notify = ref.read(notifyProvider);
  if (e == null) return null;
  try {
    await notify.cancel(notifyIdOf(e.uuid));
    if (e.deleted || e.isDone) return null;
    if (e.remindMinutes <= 0) return null;
    final when = triggerAt(
      date: e.date,
      time: e.time,
      remindMinutes: e.remindMinutes,
    );
    if (when == null) {
      return 'TOO_CLOSE:${e.remindMinutes}'; // 调用方翻译展示
    }
    // 正文=开始时刻（2026-09-08 用户需求：13:00 的事务提前 1h，通知应说
    // "13:00 开始"而非提醒时刻）；全天=日期。文案结构 TOO_CLOSE 同款由调用方翻译。
    final timeOrDate = e.time ?? e.date;
    final body = bodyOf?.call(timeOrDate) ?? timeOrDate;
    await notify.schedule(
      notifyIdOf(e.uuid),
      e.title,
      body,
      when,
      bellHint: bellHint,
    );
    return null;
  } catch (err) {
    // 审查 CR-B7-007：内部异常串只留诊断痕，不出用户文案（显示层走 l10n）
    diagLog.w('schedule', '提醒调度失败: $err');
    return 'NOTIFY_FAIL';
  }
}

/// 重排错误码 → 用户文案（审查 CR-B7-007，纯函数可测）：
/// null=成功；TOO_CLOSE:<分钟> → 太近文案；其余（含内部异常）→ 通用失败文案，
/// 不把 `$err` 内部串直出给用户。
String? notifyErrorText(AppLocalizations l10n, String? err) {
  if (err == null) return null;
  if (err.startsWith('TOO_CLOSE:')) {
    return l10n.schRemindTooClose(err.substring('TOO_CLOSE:'.length));
  }
  return l10n.schNotifyFail;
}

/// 一次性「重启后提醒」告知（2026-10-06 B7-015 真机复查沉淀，项目决策）：
/// 部分系统（如 MIUI）在广播队列层拦截开机自启动，重启后通知/铃声可能失效
/// ——只说明事实与解法（系统设置开自启动），是否开启由用户决定；首次成功
/// 设置提醒后出示一次（meta 记忆，kMetaRebootHintShown）。帮助文档同名条目
/// 常驻可查。
Future<void> maybeShowRebootHint(BuildContext context, dynamic db) async {
  if (await db.getMeta(kMetaRebootHintShown) == '1') return;
  await db.setMeta(kMetaRebootHintShown, '1');
  if (!context.mounted) return;
  final l10n = AppLocalizations.of(context)!;
  await showKeyboardSafeDialog<void>(
    context: context,
    builder: (hctx) => AlertDialog(
      title: Text(l10n.rebootHintTitle),
      content: Text(l10n.rebootHintBody),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(hctx),
          child: Text(l10n.confirm),
        ),
      ],
    ),
  );
}

/// 新增/编辑日程弹层（Quick Capture 抽提 2026-09-18：公开入口——全局快捷
/// 录入与页面内空态/行编辑共用同一表单）
Future<void> showScheduleFormDialog(
  BuildContext context, {
  ScheduleEntry? existing,
}) {
  // 验收批 2026-10-19：AlertDialog→FormSheet（键盘上推对高表单不可用——
  // 与账户弹层同批根治，项目决策全部表单 sheet 化）
  //（2026-11-12 全屏铺开批⑥：日程表单全屏）
  final l10n = AppLocalizations.of(context)!;
  final guard = FormCloseGuard();
  return showFormSheet<void>(
    context: context,
    fullscreen: true,
    fullscreenTitle: existing == null ? l10n.schAdd : l10n.schEdit,
    onWillClose: guard.intercept,
    builder: (dctx) => _ScheduleDialog(existing: existing, closeGuard: guard),
  );
}

class SchedulePage extends ConsumerStatefulWidget {
  const SchedulePage({super.key});

  @override
  ConsumerState<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends ConsumerState<SchedulePage> {
  final _pager = DtSegPagerController();

  @override
  void dispose() {
    _pager.page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final entries =
        ref.watch(scheduleEntriesProvider).valueOrNull ??
        const <ScheduleEntry>[];
    final today = _today();
    // 件⑤：布局应用/恢复/持久化全走 DomainTabsHost 统一件
    String labelOf(String id) => switch (id) {
      'today' => l10n.schToday,
      'schedule' => l10n.navSchedule,
      'checklist' => l10n.segChecklist,
      _ => l10n.segForget,
    };
    // 「今日-看全部」跳日程格：布局后 index 动态解析（host 重排跟随）
    final layout = ref.watch(domainLayoutProvider('today')).valueOrNull;
    final visible = applyTabs(kTodayTabIds, layout);
    final scheduleIdx = visible
        .indexOf('schedule')
        .clamp(0, visible.length - 1);
    Widget pageOf(String id) => switch (id) {
      'today' => _todayView(
        context,
        ref,
        l10n,
        entries,
        today,
        onViewAll: () {
          ref.read(todaySegProvider.notifier).state = 'schedule';
          _pager.jumpToSegment(scheduleIdx, animate: true);
        },
      ),
      'schedule' =>
        entries.isEmpty
            // 四轮统一律：空态不设钮——新增唯一入口=壳层 FAB
            ? EmptyTaskCard(message: l10n.schEmpty)
            : ListView(children: _grouped(context, ref, entries, today, l10n)),
      // 清单（v1.3 N3）：原日程页 AppBar 入口升一级
      'checklist' => const ChecklistsPage(),
      // 健忘（五轮重设计：对齐清单形态——FAB 新增+条目列表）
      _ => const ForgetListView(),
    };

    return Scaffold(
      // 无 AppBar（IA §1：全局条唯一顶部；一级 segmented 即域头）
      // DtSegPager 统一件（二轮验收⑦：三域滑动单源收口+循环滑动）
      body: DomainTabsHost(
        domain: 'today',
        tabIds: kTodayTabIds,
        labelOf: labelOf,
        pageOf: pageOf,
        segProvider: todaySegProvider,
        controller: _pager,
        // 事务域 gear（件⑤菜单数组化——分项序规则：功能→数据（回收站恒尾）；
        // 本域无管理类分项）
        trailing: DomainMenuButton(
          tooltip: l10n.navSchedule,
          onPressed: () => showDomainMenuSheet(context, [
            DomainMenuItem(
              icon: Icons.dashboard_outlined,
              label: l10n.layoutEditEntry,
              onTap: () async {
                final saved = await showDomainLayoutEditor(
                  context,
                  ref,
                  domain: 'today',
                  tabs: [
                    for (final id in kTodayTabIds)
                      LayoutTabSpec(id, labelOf(id)),
                  ],
                );
                if (saved) ref.invalidate(domainLayoutProvider('today'));
              },
            ),
            DomainMenuItem(
              icon: Icons.delete_outline,
              label: l10n.trashTitle,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const TrashPage(scope: TrashScope.today),
                ),
              ),
            ),
          ]),
        ),
        // 页面级 FAB 移除（交互 P1 Quick Capture 统一入口：壳层角标=建日程；
        // P3 落地批后 today 主钮=速记见壳映射）
      ),
    );
  }

  /// 今日视图（IA 定稿落地页）：hero+**瘦身后**待办区（三轮修订 A 方案：
  /// 计数+前 3 条+看全部跳日程格——待办全列表与日程格重复观感是用户困惑
  /// 源，今日的定位=跨域聚合仪表盘）+各域摘要卡（读各域公开 provider，不查表）
  ListView _todayView(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    List<ScheduleEntry> entries,
    String today, {
    required VoidCallback onViewAll,
  }) {
    final tokens = context.tokens;
    final overdue = <ScheduleEntry>[];
    final todayList = <ScheduleEntry>[];
    for (final e in entries) {
      if (e.isDone) continue;
      if (e.date.compareTo(today) < 0) {
        overdue.add(e);
      } else if (e.date == today) {
        todayList.add(e);
      }
    }
    final todos = [...overdue, ...todayList];

    // 各域摘要卡（今日一眼全貌——原型 domainDigests 正式化）
    final monthKey = localMonthKey(appNow().toIso8601String());
    final monthExpense =
        ref.watch(monthTotalsProvider(monthKey)).valueOrNull?['expense'] ?? 0;
    final remindCount =
        ref.watch(itemRemindersProvider).valueOrNull?.length ?? 0;

    final now = appNow();
    final locale = Localizations.localeOf(context).toString();

    return ListView(
      padding: EdgeInsets.only(bottom: listBottomPadding()),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            DtSpacing.screenH,
            10,
            DtSpacing.screenH,
            6,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.todayHeroTitle,
                style: TextStyle(
                  fontSize: DtFontSize.domainTitle,
                  fontWeight: FontWeight.w700,
                  color: context.dt.onSurface,
                ),
              ),
              SizedBox(height: fineGap()),
              Text(
                l10n.todayHeroSub(
                  DateFormat('M/d E', locale).format(now),
                  todos.length,
                  overdue.length,
                ),
                style: TextStyle(
                  fontSize: DtFontSize.bodySecondary,
                  color: context.dt.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (todos.isEmpty)
          // 四轮统一律：空态不设钮——新增唯一入口=壳层 FAB（日程格）
          EmptyTaskCard(message: l10n.schEmpty)
        else
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: DtSpacing.cardH + 8,
            ),
            child: Material(
              color: context.dt.surfaceContainerHigh,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(DtRadius.card),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  // 瘦身（三轮 A 方案）：计数行+前 3 条——全列表在日程格
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.todayTodoSummary(todos.length, overdue.length),
                            style: TextStyle(
                              fontSize: DtFontSize.bodySecondary,
                              fontWeight: FontWeight.w600,
                              color: context.dt.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  for (final e in todos.take(3))
                    _tile(context, ref, e, tokens, today),
                  ListTile(
                    dense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    title: Text(
                      l10n.todayViewAll,
                      style: TextStyle(
                        fontSize: DtFontSize.bodySecondary,
                        color: context.dt.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    trailing: Icon(
                      Icons.chevron_right,
                      size: 18,
                      color: context.dt.primary,
                    ),
                    onTap: onViewAll,
                  ),
                ],
              ),
            ),
          ),
        SizedBox(height: DtSpacing.group),
        // 各域摘要卡（secondaryContainer——原型形态）+洞察摘要（10-12 批：
        // DashboardPage 撤销，洞察命中卡迁今日视图）。
        // 2026-10-19 polish：零值摘要不占位（新月份 0 支出/无提醒=噪声卡）；
        // 洞察卡自管空态（无卡时 shrink）。
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: DtSpacing.cardH + 8),
          child: Column(
            children: [
              if (monthExpense != 0)
                _digestCard(
                  context,
                  Icons.payments_outlined,
                  l10n.todayDigestExpense(
                    formatCents(monthExpense),
                  ),
                ),
              if (monthExpense != 0 && remindCount != 0)
                SizedBox(height: DtSpacing.row),
              if (remindCount != 0)
                _digestCard(
                  context,
                  Icons.alarm_outlined,
                  l10n.todayDigestRemind(remindCount),
                ),
              if (monthExpense != 0 || remindCount != 0)
                SizedBox(height: DtSpacing.row),
              const InsightDigest(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _digestCard(BuildContext context, IconData icon, String main) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: context.dt.secondaryContainer,
        borderRadius: BorderRadius.circular(DtRadius.block),
      ),
      child: Row(
        children: [
          Icon(icon, size: 22, color: context.dt.onSecondaryContainer),
          SizedBox(width: DtSpacing.row + 2),
          Expanded(
            child: Text(
              main,
              style: TextStyle(
                fontSize: DtFontSize.body,
                fontWeight: FontWeight.w500,
                color: context.dt.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _today() => localYmd(appNow()); // CR-B7-010：收敛 core/time

  List<Widget> _grouped(
    BuildContext context,
    WidgetRef ref,
    List<ScheduleEntry> entries,
    String today,
    AppLocalizations l10n,
  ) {
    final overdue = <ScheduleEntry>[]; // 逾期未完成
    final todayList = <ScheduleEntry>[];
    final upcoming = <ScheduleEntry>[]; // 未来 + 已完成（历史折叠）
    final done = <ScheduleEntry>[];
    for (final e in entries) {
      if (e.isDone) {
        done.add(e);
      } else if (e.date.compareTo(today) < 0) {
        overdue.add(e);
      } else if (e.date == today) {
        todayList.add(e);
      } else {
        upcoming.add(e);
      }
    }
    final tokens = context.tokens;
    Widget section(String title, Color color, List<ScheduleEntry> list) {
      if (list.isEmpty) return const SizedBox.shrink();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              sectionPadding(),
              rowGap(),
              sectionPadding(),
              fineGap(),
            ),
            child: Text(
              '$title（${list.length}）',
              style: TextStyle(fontWeight: FontWeight.w600, color: color),
            ),
          ),
          // 四轮：日程行统一 RecordCard（与记账流水/物品同款）
          for (final e in list)
            RecordCard(child: _tile(context, ref, e, tokens, today)),
        ],
      );
    }

    return [
      section(l10n.schOverdue, tokens.dangerBright, overdue),
      section(l10n.schToday, tokens.successBright, todayList),
      section(l10n.schUpcoming, tokens.textTertiary, upcoming),
      section(l10n.schDone, tokens.textTertiary, done),
      SizedBox(height: blockGap()),
    ];
  }

  Widget _tile(
    BuildContext context,
    WidgetRef ref,
    ScheduleEntry e,
    DesignTokens tokens,
    String today,
  ) {
    String countdown() {
      final l10n = AppLocalizations.of(context)!;
      final due = e.dueAt ?? DateTime.parse('${e.date}T00:00');
      final diff = due.difference(appNow());
      if (diff.isNegative) return '';
      final d = diff.inDays;
      final h = diff.inHours % 24;
      final m = diff.inMinutes % 60;
      String p2(int v) => v.toString().padLeft(2, '0');
      if (d > 0) return l10n.schCountdown('$d', '$h', p2(m));
      if (h > 0) return l10n.schCountdownHm('$h', p2(m));
      return l10n.schCountdownM('$m');
    }

    final l10n = AppLocalizations.of(context)!;
    final overdue = !e.isDone && e.date.compareTo(today) < 0;
    return ListTile(
      leading: IconButton(
        icon: Icon(
          e.isDone ? Icons.check_circle : Icons.radio_button_unchecked,
          color: e.isDone
              ? tokens.successBright
              : (overdue ? tokens.dangerBright : tokens.textTertiary),
          size: fontSizeCountdown(),
        ),
        onPressed: () async {
          final l10n = AppLocalizations.of(context)!; // 先取（async gap 前）
          await ref.read(dbProvider).scheduleDao.toggleDone(e.uuid);
          final after = await ref
              .read(dbProvider)
              .scheduleDao
              .entryByUuid(e.uuid);
          final err = await rescheduleNotify(
            ref,
            after,
            bodyOf: (t) =>
                t.contains('-') ? l10n.schStartsAtDay(t) : l10n.schStartsAt(t),
          );
          // 审查 CR-B7-005 附带：完成推进后调度失败不再静默（此前忽略返回）
          final msg = notifyErrorText(l10n, err);
          if (msg != null && context.mounted) {
            showAppSnackBar(context, message: msg, isError: true);
          }
        },
      ),
      title: Text(
        e.title,
        style: TextStyle(
          fontSize: fontSizeBase(),
          decoration: e.isDone ? TextDecoration.lineThrough : null,
        ),
      ),
      subtitle: SharedRowSubtitle(
        // 统一行副标题（2026-10-01 验收批）：未来日程倒计时长文案不再吃掉徽章
        text: [
          e.date == today ? l10n.schToday : e.date,
          if (e.time != null) e.time!,
          if (!e.isDone) countdown(),
          if (e.repeat != 'none') l10n.schRepeatLabel,
          if (e.kind == 'anniversary') l10n.schKindAnniversary,
        ].join(' · '),
        style: TextStyle(
          fontSize: fontSizeXs(),
          color: overdue ? tokens.dangerBright : tokens.textTertiary,
          fontFeatures: kTabularNums,
        ),
        groupId: e.groupId,
        ownerId: e.ownerId,
      ),
      onTap: () => showScheduleFormDialog(context, existing: e),
      // unify U3 拍板④：行尾共享菜单撤除——集中在组详情共享范围树；
      // 共享徽标（trailing family 图标，下方 tile 内）保留展示
      trailing: e.groupId != null
          ? Icon(
              Icons.family_restroom,
              size: fontSizeTitle(),
              color: context.tokens.textTertiary,
            )
          : null,
    );
  }
}

/// 新增/编辑弹层
class _ScheduleDialog extends ConsumerStatefulWidget {
  const _ScheduleDialog({this.existing, this.closeGuard});

  final ScheduleEntry? existing;

  /// 全屏壳返回守卫（2026-11-12 铺开批⑥）。
  final FormCloseGuard? closeGuard;

  @override
  ConsumerState<_ScheduleDialog> createState() => _ScheduleDialogState();
}

class _ScheduleDialogState extends ConsumerState<_ScheduleDialog> {
  late final _title = TextEditingController(text: widget.existing?.title ?? '');
  // 验收批 2026-10-19：显式 FocusNode+首帧后 requestFocus——bottom sheet 里
  // TextField.autofocus 在 iOS 上不唤起输入法（焦点有键盘不显实锚），
  // 弹层完全打开后再聚焦=键盘同步弹出（与其他表单一致）
  final _titleFocus = FocusNode();

  /// 弹层内联校验错误（2026-09-24 统一件，见 core/ui.dart 组注释）
  late final _errs = InlineFormErrors(setState);
  late final _note = TextEditingController(text: widget.existing?.note ?? '');
  DateTime _date = appNow();
  String? _time;
  String _kind = 'todo';
  String _repeat = 'none';
  int _remind = 0;

  bool _touched = false; // 交互即脏（2026-11-12 铺开批⑥）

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
    bindTextChangeListeners([_title, _note], () => _touched = true);
    final e = widget.existing;
    if (e != null) {
      // CR-B7-018：同步来的坏值不得抛异常——解析失败回今天（弹层可用）
      _date = DateTime.tryParse(e.date) ?? appNow();
      _time = e.time;
      _kind = e.kind;
      _repeat = e.repeat;
      _remind = e.remindMinutes;
    }
    if (e == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _titleFocus.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    widget.closeGuard?.unbind();
    _title.dispose();
    _titleFocus.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final dao = ref.read(dbProvider).scheduleDao;
    // 弹层内联校验（2026-09-24 统一件）：标题必填——原为 DAO 抛错 SnackBar
    // （弹层开着=被盖住看不见）
    if (_title.text.trim().isEmpty) {
      _errs.set('title', l10n.schTitleRequired);
      return;
    }
    final ymd = localYmd(_date); // CR-B7-010：收敛 core/time
    try {
      final e = widget.existing;
      String uuid;
      if (e == null) {
        uuid = await dao.insertEntry(
          title: _title.text,
          date: ymd,
          time: _time,
          kind: _kind,
          repeat: _repeat,
          remindMinutes: _remind,
          note: _note.text.isEmpty ? null : _note.text,
        );
      } else {
        uuid = e.uuid;
        await dao.updateEntry(
          uuid,
          title: _title.text,
          date: ymd,
          time: _time,
          kind: _kind,
          repeat: _repeat,
          remindMinutes: _remind,
          note: _note.text.isEmpty ? null : _note.text,
        );
      }
      if (_remind > 0) {
        try {
          await ref.read(notifyProvider).requestPermission();
        } catch (e) {
          diagLog.w('schedule-notify', '提醒权限请求失败（记录已存，提醒不生效）: $e');
        }
      }
      final saved = await ref.read(dbProvider).scheduleDao.entryByUuid(uuid);
      final err = await rescheduleNotify(
        ref,
        saved,
        bodyOf: (t) =>
            t.contains('-') ? l10n.schStartsAtDay(t) : l10n.schStartsAt(t),
        bellHint: l10n.notifyTapStopBell,
      );
      if (mounted) {
        // CR-B7-017：SnackBar 先出示再 pop（pop 后 route context 失活）；
        // 后续对话框类出示则须捕获 NavigatorState.context（弹层 route 外）
        final msg = notifyErrorText(l10n, err);
        final nav = Navigator.of(context);
        if (msg != null) {
          showAppSnackBar(context, message: msg, isError: true);
        }
        Navigator.pop(context);
        // 首次成功设置提醒（err==null 且有提醒分钟）→ 一次性重启告知
        if (err == null && _remind > 0) {
          await maybeShowRebootHint(nav.context, ref.read(dbProvider));
        }
      }
    } on ArgumentError catch (err) {
      // DAO 兜底校验（日期/时间格式等）：内联显示在弹层底部（SnackBar 被盖住）
      if (mounted) {
        _errs.set('form', errorMessageOf(AppLocalizations.of(context)!, err));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // 验收批 2026-10-19：FormSheet 形态（键盘避让+内部滚动+动作区常驻）
    final fields = Padding(
      padding: EdgeInsets.symmetric(horizontal: sectionPadding()),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _title,
            focusNode: _titleFocus,
            onChanged: (_) => _errs.clear('title'),
            decoration: InputDecoration(
              labelText: reqMark(l10n.schTitle),
              errorText: _errs.of('title'),
              border: const OutlineInputBorder(),
            ),
          ),
          InlineErrorText(_errs.of('form')),
          SizedBox(height: formGap()),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    final d = await pickLocalDate(
                      context,
                      initialDate: _date,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (d != null) setState(() => _date = d);
                  },
                  child: Text(l10n.schDatePick(_fmtDate())),
                ),
              ),
              SizedBox(width: formGap()),
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    final t = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.now(),
                    );
                    if (t != null && mounted) {
                      setState(
                        () => _time =
                            '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}',
                      );
                    }
                  },
                  child: Text(_time ?? l10n.schAllDay),
                ),
              ),
              // 审查 CR-B7-002：改回全天（清空时间）入口——此前选过时间
              // 后无法清除，updateEntry 的 null-aware 也会把清空吞掉
              if (_time != null) ...[
                SizedBox(width: formGap()),
                IconButton(
                  tooltip: l10n.schAllDay,
                  icon: const Icon(Icons.clear),
                  onPressed: () => setState(() => _time = null),
                ),
              ],
            ],
          ),
          SizedBox(height: formGap()),
          DropdownButtonFormField<String>(
            initialValue: _kind,
            // 窄屏适配（2026-09-20 审计）：isExpanded 防选中长文案内溢
            isExpanded: true,
            decoration: InputDecoration(
              labelText: l10n.schKind,
              border: const OutlineInputBorder(),
            ),
            items: [
              DropdownMenuItem(value: 'todo', child: Text(l10n.schKindTodo)),
              DropdownMenuItem(value: 'event', child: Text(l10n.schKindEvent)),
              DropdownMenuItem(
                value: 'anniversary',
                child: Text(l10n.schKindAnniversary),
              ),
            ],
            onChanged: (v) => setState(() => _kind = v ?? 'todo'),
          ),
          SizedBox(height: formGap()),
          DropdownButtonFormField<String>(
            initialValue: _repeat,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: l10n.schRepeat,
              border: const OutlineInputBorder(),
            ),
            items: [
              DropdownMenuItem(value: 'none', child: Text(l10n.schRepNone)),
              DropdownMenuItem(value: 'daily', child: Text(l10n.schRepDaily)),
              DropdownMenuItem(value: 'weekly', child: Text(l10n.schRepWeekly)),
              DropdownMenuItem(
                value: 'monthly',
                child: Text(l10n.schRepMonthly),
              ),
              DropdownMenuItem(value: 'yearly', child: Text(l10n.schRepYearly)),
            ],
            onChanged: (v) => setState(() => _repeat = v ?? 'none'),
          ),
          SizedBox(height: formGap()),
          DropdownButtonFormField<int>(
            initialValue: _remind,
            // 窄屏适配（2026-09-20 审计实锚：320×1.3 选中值溢 22px）
            isExpanded: true,
            decoration: InputDecoration(
              labelText: l10n.schRemind,
              border: const OutlineInputBorder(),
            ),
            items: [
              DropdownMenuItem(
                value: 0,
                child: Text(
                  l10n.schRemindOff,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              DropdownMenuItem(value: 5, child: Text(l10n.schRemindAt('5'))),
              DropdownMenuItem(value: 15, child: Text(l10n.schRemindAt('15'))),
              DropdownMenuItem(value: 30, child: Text(l10n.schRemindAt('30'))),
              DropdownMenuItem(value: 60, child: Text(l10n.schRemindAt('60'))),
            ],
            onChanged: (v) => setState(() => _remind = v ?? 0),
          ),
          SizedBox(height: formGap()),
          TextField(
            controller: _note,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: l10n.schNote,
              border: const OutlineInputBorder(),
            ),
          ),
          SizedBox(height: blockGap()),
        ],
      ),
    );
    return FormSheet(
      // 全屏铺开批⑥：标题已上移壳 AppBar
      title: widget.closeGuard == null
          ? Text(widget.existing == null ? l10n.schAdd : l10n.schEdit)
          : null,
      actions: formDialogActions(
        context,
        onCancel: _requestClose,
        onDelete: widget.existing == null
            ? null
            : () async {
                await ref
                    .read(dbProvider)
                    .scheduleDao
                    .softDeleteEntry(widget.existing!.uuid);
                final after = await ref
                    .read(dbProvider)
                    .scheduleDao
                    .entryByUuid(widget.existing!.uuid);
                await rescheduleNotify(ref, after);
                if (context.mounted) Navigator.pop(context);
              },
        onConfirm: _save,
      ),
      child: fields,
    );
  }

  String _fmtDate() => localYmd(_date); // CR-B7-010：收敛 core/time
}
