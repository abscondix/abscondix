import 'dart:async' show Timer, unawaited;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:abscondix/data/entities.dart' show TransactionEntry;

import 'core/config.dart';
import 'core/design_tokens.dart' show DtPaletteX, DtRadius;
import 'core/redaction/model_gate.dart' show ModelGate;
import 'core/app_info.dart' show webDefaultServerUrl;
import 'core/command_palette.dart' show DtPaletteItem, showDtPalette;
import 'core/domain_registry.dart' show DomainSpec, dtCompactTabMax;
import 'core/env.dart' show isInTestEnv, kScreenshotMode;
import 'core/global_bar.dart';
import 'core/notify/bell_channel.dart';
import 'core/theme.dart';
import 'core/ui.dart';
import 'l10n/app_localizations.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/health/health_page.dart';
import 'features/health/health_providers.dart' show healthConsentProvider;
import 'features/health/med_booking.dart';
import 'features/health/visits_view.dart' show showVisitFormDialog;
import 'features/health/metrics_view.dart' show showMetricFormDialogEx;
import 'features/insight/insight_engine.dart';
import 'features/items/item_form.dart' show showItemFormDialog;
import 'features/items/photo_fek_migrator.dart';
import 'features/items/providers.dart' show itemPhotoStoreProvider;
import 'features/items/pages/items_page.dart';
import 'features/ledger/pages/ledger_home_page.dart';
import 'features/ledger/providers.dart' show dbProvider;
import 'features/ledger/txn_detail_sheet.dart' show showTxnDetailSheet;
import 'features/manage/pages/manage_page.dart'
    show ManagePage, manageSectionProvider, fabLeftProvider;
import 'features/quick_capture/quick_capture.dart' show QuickCaptureFab;
import 'features/schedule/schedule_page.dart'
    show SchedulePage, showScheduleFormDialog, notifyProvider, todaySegProvider;
import 'features/search/command_palette.dart' show PaletteShortcut;
import 'features/sync/account_actions.dart'
    show wipeToFreshOf, showSwitchAccountDialog, lockNow;
import 'features/sync/meta_keys.dart';
import 'features/sync/auto_lock_providers.dart';
import 'core/crypto/biometric_unlock.dart';
import 'features/sync/profile_service.dart' show myUserProfileProvider;
import 'features/sync/e2ee_section.dart' show recoverWithRecoveryCode;
import 'features/sync/sync_providers.dart';
import 'core/crypto/master_key.dart' show MasterKeyStatus;
import 'core/crypto/web_dbk.dart'
    show webDbkStartupPending, webMirrorRead;

import 'package:abscondix/core/backup/cloud_backup.dart';
import 'package:abscondix/features/emergency/kit_service.dart';
import 'core/diag_log.dart' show diagLog;

Widget _ledgerPage(BuildContext _) => const LedgerHomePage();
Widget _itemsPage(BuildContext _) => const ItemsPage();
Widget _healthPage(BuildContext _) => const HealthPage();

/// 事务域过渡页（P2）：暂由旧日程页承接；P3 事务域批重写为
/// 今日视图（今日日程+逾期清单+速记入口+各域要务摘要卡——IA 定稿）。
Widget _todayPage(BuildContext _) => const SchedulePage();

/// 四域注册表（P2 壳切换批；IA 定稿 B 骨架+C 内核——壳层唯一导航数据源）：
/// 新增数据品类=在此注册一行；注册数超过 [dtCompactTabMax] 时 assert 提醒
/// 实装「前 3+更多」折叠策略（domain_registry 律 12 容量策略）。
const List<DomainSpec> kDomains = [
  DomainSpec(
    id: 'ledger',
    icon: Icons.receipt_long_outlined,
    selectedIcon: Icons.receipt_long,
    builder: _ledgerPage,
  ),
  DomainSpec(
    id: 'items',
    icon: Icons.inventory_2_outlined,
    selectedIcon: Icons.inventory_2,
    builder: _itemsPage,
  ),
  DomainSpec(
    id: 'health',
    icon: Icons.favorite_outline,
    selectedIcon: Icons.favorite,
    builder: _healthPage,
  ),
  DomainSpec(
    id: 'today',
    icon: Icons.event_note_outlined,
    selectedIcon: Icons.event_note,
    builder: _todayPage,
  ),
];

/// 落地页=事务域（IA 定稿：今日要务驱动）
const int kLandingDomainIndex = 3;

/// 域记忆 meta 键（2026-12-06）：值=域 id（kDomains[i].id）——杀进程/
/// 重启后恢复上次所在域；格级记忆见 domain_layout.saveLastTab。
const _kMetaLastDomain = 'domain_last';

/// 全局锁定态（2026-09-11 退出登录全锁）
final appLockStateProvider = FutureProvider<({bool e2eeOn, bool locked})>((
  ref,
) async {
  // Web at-rest（批次4）：密文库冷启动 gate 未放行时 db 读会挂起——锁门
  // 判定必须不依赖连接。e2ee_on 走影子快照（enable 时与 meta 同步写）；
  // masterKey.status 读 vault（localStorage/secure storage）不碰 db。
  final String? e2eeRaw;
  if (await webDbkStartupPending()) {
    // dbk 标志在而 mirror 缺失（enable 中途崩溃的理论态）→ 强制锁：
    // 输口令解锁后自愈；防「不锁门+查询挂起」白屏。
    e2eeRaw = webMirrorRead('e2ee_on') ?? '1';
  } else {
    e2eeRaw = await ref.watch(dbProvider).getMeta(kMetaE2eeEnabled);
  }
  final e2eeOn = e2eeRaw == '1';
  if (!e2eeOn) return (e2eeOn: false, locked: false);
  final st = await ref.watch(masterKeyProvider).status();
  // 锁定门覆盖**一切非 unlocked 态**（2026-09-12 真机实锚：本地信封丢失/
  // 半配置态（status=notSet）时门不接管——管理页可进但同步报"密钥不可用"
  // 且无恢复入口；门内输口令=unlock 或从 server 信封恢复，全路径覆盖）
  return (e2eeOn: true, locked: st != MasterKeyStatus.unlocked);
});

/// 四域壳（P2 壳切换批）：全局条（DtGlobalBar）+ 域注册表驱动底栏 +
/// 按域快捷录入 FAB。宽窄统一 compact 形态（Rail 为后续断点批）；内容
/// 限宽居中防拉伸。
/// spec §4：App 启动/回前台时静默自动尝试同步一次（失败不弹窗）。
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell>
    with WidgetsBindingObserver {
  int _index = kLandingDomainIndex;

  /// 悬浮钮可见性（2026-09-20 FAB 遮挡批）：竖向滚动向下=滑出隐藏、
  /// 向上=回弹出现（Material 常规模式）；切域复位显示
  final _fabsVisible = ValueNotifier<bool>(true);

  @override
  void initState() {
    super.initState();
    assert(kDomains.length <= dtCompactTabMax, '域注册数超过底栏容量——需实装「前3+更多」折叠策略');
    WidgetsBinding.instance.addObserver(this);
    // 冷启动不触发 lifecycle 回调，这里主动静默一次
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // B7-021 补位（2026-10-06 +88 真机实锚）：冷启动不派发 resumed 变更
      // ——桌面图标进 App 停铃必须在此补刀（通知路径已在 schedule_notify 通）
      BellChannel.stop();
      // 域记忆恢复（2026-12-06 负责人实锚：杀进程重进恒落「事务域今天格」
      // ——原 kLandingDomainIndex 写死从未恢复；格记忆（domain_layout/
      // saveLastTab）已有，域级缺失）。写入点=切域回调（导航栏+goDomain）。
      _restoreLastDomain();
      ref.read(syncNotifierProvider.notifier).sync(silent: true);
      _maybeAutoBackup();
      _maybeKitRepack();
      _maybeAskPrivacyOnce();
      _maybeRebookMeds();
      _maybeMigratePhotos();
      _maybeRunInsight();
      _maybePurgeConflicts();
    });
    // 前台驻留周期同步（2026-09-24 用户实锚「两端各停一页几分钟互相看不见」：
    // 原触发点只有切页(60s节流)/回前台/手动——驻留不切页=永不同步。tick 每
    // 15s 打点查节流表，真实频率仍被 kTabAutoSyncThrottleSec 封顶；测试环境
    // 跳过——periodic Timer 在 testWidgets 收尾必炸 pending timer 断言）
    if (!isInTestEnv) {
      _appActive = true;
      _foregroundSyncTimer = Timer.periodic(
        Duration(seconds: kForegroundSyncTickSec),
        (_) {
          if (_appActive) _syncOnTabSwitch();
        },
      );
    }
  }

  /// 冲突快照惰性清理（审查 CR-A2-007）：启动触发、DAO 内 24h 节流；
  /// 失败静默（回收站页打开仍会清理，最坏仅延迟到下次启动）
  Future<void> _maybePurgeConflicts() async {
    try {
      await ref.read(dbProvider).trashDao.maybePurgeExpiredConflicts();
    } catch (e) {
      diagLog.w('trash', '冲突快照惰性清理失败: $e');
    }
  }

  /// 洞察引擎（P4.2）：开关开才跑（启动/回前台；失败静默——下轮重试）
  Future<void> _maybeRunInsight() async {
    try {
      if (await ref.read(dbProvider).getMeta(kMetaInsightEnabled) != '1') {
        return;
      }
      await InsightEngine(ref.read(dbProvider)).run();
    } catch (_) {}
  }

  /// 旧照片 FEK 迁移（幂等，meta flag 每设备一次；DEK 不可用静默跳过）：
  /// 覆盖便捷模式冷启动（缓存 DEK 无密钥事件）路径。
  Future<void> _maybeMigratePhotos() async {
    try {
      final store = await ref.read(itemPhotoStoreProvider.future);
      await maybeMigratePhotosToFek(ref.read(dbProvider), store);
    } catch (_) {}
  }

  /// 用药提醒全簿重排（v1.2 P3 切片3）：启动/回前台刷新 7 天预订窗口。
  /// 平台不支持通知（web）时静默跳过。
  Future<void> _maybeRebookMeds() async {
    try {
      await rebookMedications(ref.read(dbProvider), ref.read(notifyProvider));
    } catch (_) {}
  }

  /// 隐私评分首开引导（2026-09-07 项目决策：评分留管理页，只做一次性提醒——
  /// 下载Abscondix的用户已有隐私意识，不强推）。meta 标记只问一次。
  Future<void> _maybeAskPrivacyOnce() async {
    // 截图模式（模拟器/真机 drive 采集）不弹首问——新装数据必弹会盖场景
    if (kScreenshotMode) return;
    final db = ref.read(dbProvider);
    if (await db.getMeta('privacy_first_ask_shown') == '1') return;
    await db.setMeta('privacy_first_ask_shown', '1');
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final go = await showDialog<bool>(
      context: context,
      builder: (dctx) => AlertDialog(
        title: Text(l10n.privacyFirstAskGo),
        content: Text(l10n.privacyFirstAsk),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dctx, false),
            child: Text(l10n.privacyFirstAskLater),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dctx, true),
            child: Text(l10n.privacyFirstAskGo),
          ),
        ],
      ),
    );
    if (go == true && mounted) {
      // 深链直达主权区（隐私防线所在子区——2026-10-09 拆分后独立 'privacy'）
      ref.read(manageSectionProvider.notifier).state = 'privacy';
      await Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const SettingsCenterPage()));
    }
  }

  /// 自动备份触发点（S4.1：显式开启后启动/回前台检查间隔）。
  /// 直接 async 调用（不用 Future() 包装——零毫秒 Timer 会挂起 widget 测试）
  Future<void> _maybeAutoBackup() async {
    final svc = CloudBackupService(
      ref.read(dbProvider),
      ref.read(masterKeyProvider),
      tokenStore: ref.read(tokenStoreProvider),
    );
    await svc.maybeAutoBackup();
  }

  /// 应急包自动重打包（E2d，2026-10-03）：数据变更或 7 天兜底——静默失败
  /// （重打包是新鲜度优化不是承诺；失败下次再试）。tokenStore 必接
  /// （同 kitServiceProvider 实锚：漏接=空 token 401 静默吞）
  Future<void> _maybeKitRepack() async {
    final svc = KitService(
      ref.read(dbProvider),
      ref.read(masterKeyProvider),
      tokenStore: ref.read(tokenStoreProvider),
    );
    await svc.maybeRepack();
  }

  @override
  void dispose() {
    _foregroundSyncTimer?.cancel();
    _fabsVisible.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _appActive = true;
      // B7-021（2026-10-06 真机批）：打开应用即停止响铃——兑现
      // bellSwitchSubtitle「点通知或打开应用停止」承诺（此前漏接线，
      // 响铃只能等 60s 自停）。未响铃时 stopService 为 no-op，安全。
      BellChannel.stop();
      ref.read(syncNotifierProvider.notifier).sync(silent: true);
      _maybeAutoBackup();
      _maybeKitRepack();
      _maybeRebookMeds();
      _maybeRunInsight();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      _appActive = false;
    }
  }

  /// 前台驻留周期同步（见 initState 注释）
  Timer? _foregroundSyncTimer;
  bool _appActive = true;

  /// unify U3 拍板②：进业务域自动增量同步（60s 节流+静默失败——
  /// 家人共享的新内容进页即见，不依赖手点「立即同步」）。
  DateTime _lastTabSync = DateTime.fromMillisecondsSinceEpoch(0);

  void _syncOnTabSwitch() {
    final now = DateTime.now();
    if (now.difference(_lastTabSync).inSeconds < kTabAutoSyncThrottleSec) {
      return;
    }
    _lastTabSync = now;
    ref.read(syncNotifierProvider.notifier).sync(silent: true);
  }

  /// 悬浮钮滚动感应（2026-09-20 遮挡批）：reverse=内容上移（往下看）→ 滑出
  /// 隐藏；forward=往上回看 → 回弹出现。仅竖向滚动参与（横向 chips 行不动作）。
  bool _onUserScroll(UserScrollNotification n) {
    if (n.metrics.axis != Axis.vertical) return false;
    if (n.direction == ScrollDirection.reverse) {
      if (_fabsVisible.value) _fabsVisible.value = false;
    } else if (n.direction == ScrollDirection.forward) {
      if (!_fabsVisible.value) _fabsVisible.value = true;
    }
    return false;
  }

  /// 悬浮钮滑出/回弹包装（Offset(0,2)=完全滑出屏；隐藏时不拦截点击）
  Widget fabHideWrap(Widget child) => ValueListenableBuilder<bool>(
    valueListenable: _fabsVisible,
    builder: (_, v, c) => IgnorePointer(
      ignoring: !v,
      child: AnimatedSlide(
        offset: v ? Offset.zero : const Offset(0, 2),
        duration: fabHideAnim(),
        curve: Curves.easeOutCubic,
        child: c,
      ),
    ),
    child: child,
  );

  /// 域记忆恢复（一次性，启动 postFrame）：meta 有记录且合法 → 跳上次域。
  Future<void> _restoreLastDomain() async {
    try {
      final id = await ref.read(dbProvider).getMeta(_kMetaLastDomain);
      if (id == null || id.isEmpty) return;
      final i = kDomains.indexWhere((d) => d.id == id);
      if (i >= 0 && i != _index && mounted) {
        setState(() => _index = i);
      }
    } catch (_) {/* 恢复失败=默认落地域（today） */}
  }

  @override
  Widget build(BuildContext context) {
    // 全局锁定门（2026-09-11）：E2EE 启用+锁定 → 只出解锁门（数据全不可见）
    // 截图模式跳过（kScreenshotMode——drive 采集专用构建，发布恒 false）
    final lock = kScreenshotMode
        ? null
        : ref.watch(appLockStateProvider).valueOrNull;
    if (lock != null && lock.e2eeOn && lock.locked) {
      return const _AppLockGate();
    }
    final l10n = AppLocalizations.of(context)!;

    /// 域切换统一收口（2026-12-06 域记忆）：setState+持久化域 id——
    /// 杀进程重进恢复上次域（负责人实锚：原恒落事务域今天格）。
    void switchDomain(int i) {
      if (i < 0 || i >= kDomains.length) return;
      setState(() => _index = i);
      unawaited(ref
          .read(dbProvider)
          .setMeta(_kMetaLastDomain, kDomains[i].id));
    }

    void goDomain(String id) {
      final i = kDomains.indexWhere((d) => d.id == id);
      if (i >= 0) switchDomain(i);
    }

    /// 跨域记录直开（P2b 恢复·10-09 批⑦）：交易=明细 sheet / 物品·日程·
    /// 就诊=编辑表单；健康指标仅跳域（表单无 existing 公开入口——P5 补）；
    /// 取行失败静默降级为已切域
    Future<void> openRecord(String table, String uuid, String domain) async {
      goDomain(domain);
      final db = ref.read(dbProvider);
      try {
        switch (table) {
          case 'transactions':
            final j = await db.rs.byUuid('transactions', uuid);
            if (j == null || !mounted) return;
            await showTxnDetailSheet(
              this.context,
              TransactionEntry.fromWire(j),
            );
          case 'items':
            final it = await db.itemDao.itemByUuid(uuid);
            if (it == null || !mounted) return;
            await showItemFormDialog(this.context, existing: it);
          case 'schedules':
            final e = await db.scheduleDao.entryByUuid(uuid);
            if (e == null || !mounted) return;
            await showScheduleFormDialog(this.context, existing: e);
          case 'health_visits':
            final v = await db.healthDao.entryByUuid(uuid);
            if (v == null || !mounted) return;
            await showVisitFormDialog(this.context, v);
          case 'health_metrics':
            final m = await db.healthDao.metricByUuid(uuid);
            if (m == null || !mounted) return;
            await showMetricFormDialogEx(this.context, m);
        }
      } catch (_) {
        // 行不存在等——已切域，详情降级不弹错
      }
    }

    /// 管理子区深链（null=根列表；设置中心临时页承接——P4 前内容可达）
    Future<void> goSection(String? section) async {
      ref.read(manageSectionProvider.notifier).state = section;
      await Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const SettingsCenterPage()));
    }

    /// 盾标→设置中心根列表（P4 拆解为六组正式页）
    Future<void> openSettings() => goSection(null);

    /// 命令面板（P2 过渡态：跳转型命令集——四域+设置中心+管理子区深链；
    /// 实时数据搜索与记录直开在 P3 数据接入批接回旧 palette 能力）
    Future<void> openPalette() async {
      // 数据记录预载（2026-10-09 统一验收批⑦：搜索钮灰=无数据源根因——
      // 各表最近记录注入面板（本地过滤命中即真数据）；健康单独同意门
      // 过滤四表）。P2b 跨域直开随本批恢复。
      final recordEntries = <({DtPaletteItem item, VoidCallback go})>[];
      try {
        final db = ref.read(dbProvider);
        final healthOk = (await ref.read(healthConsentProvider.future));
        final tables = <(String, IconData, String)>[
          ('transactions', Icons.receipt_long_outlined, 'ledger'),
          ('items', Icons.inventory_2_outlined, 'items'),
          ('schedules', Icons.event_note_outlined, 'today'),
          if (healthOk) ...[
            ('health_visits', Icons.favorite_outline, 'health'),
            ('health_metrics', Icons.monitor_heart_outlined, 'health'),
          ],
        ];
        for (final (table, icon, domain) in tables) {
          final rows = await db.rs.scan(table);
          var n = 0;
          for (final j in rows) {
            if (j['deleted'] == true || n >= 8) continue;
            final title =
                (j['name'] ??
                        j['title'] ??
                        j['org'] ??
                        j['site'] ??
                        j['type'] ??
                        j['note'] ??
                        table)
                    as String;
            final uuid = (j['uuid'] ?? '') as String;
            if (uuid.isEmpty) continue;
            n++;
            recordEntries.add((
              item: DtPaletteItem(
                title,
                table == 'transactions'
                    ? (j['note'] ?? '') as String
                    : l10n.paletteRecordSub,
                l10n.paletteRecordGroup,
                icon,
              ),
              go: () => openRecord(table, uuid, domain),
            ));
          }
        }
      } catch (_) {
        // 预载失败=面板回退纯跳转型（不阻断打开）
      }
      if (!mounted) return;
      // 跳转命令项整体撤（2026-10-27 项目决策：面板多余——纯搜索
      // 记录；域/设置跳转靠底部导航与管理入口）
      await showDtPalette(
        this.context,
        items: [for (final e in recordEntries) e.item],
        onSelect: (sel) =>
            recordEntries.firstWhere((e) => e.item.title == sel.title).go(),
        searchHint: l10n.cmdPaletteHint,
        searchLabel: l10n.paletteSearchBtn,
      );
    }

    /// 内容区（带滚动感应）：竖向向下滚=悬浮钮滑出、向上滚=回弹
    /// （横向滚动如 chips 行不参与；切域复位显示）
    Widget contentWithScrollSense(Widget child) =>
        NotificationListener<UserScrollNotification>(
          onNotification: _onUserScroll,
          child: child,
        );

    Widget withShortcut(Widget child) =>
        PaletteShortcut(onOpen: openPalette, child: child);

    final index = _index.clamp(0, kDomains.length - 1);
    return withShortcut(
      Scaffold(
        // 全局条（IA 定稿：每页常驻——⌘K 搜索·AI / 通知 / 盾标=设置中心；
        // 通知中心 P4 接线，暂不挂回调）
        appBar: DtGlobalBar(
          searchHint: l10n.cmdPaletteHint,
          onSearchTap: () => openPalette(),
          // 六轮：锁定提一级（全局条顶栏——搜索/铃/锁/盾四全局动作）
          onLockTap: () => lockNow(context),
          onBadgeTap: () => openSettings(),
          // 件⑥→账号体系批（2026-10-16）：身份位=本地密文 profile 头像
          // （矢量 id/内嵌 data URL；未设回落盾标）
          avatarId: ref.watch(myUserProfileProvider).valueOrNull?.avatar,
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: contentMaxWidth()),
            child: _AutoLockEngine(
              child: Column(
                children: [
                  // 首次同步进度横幅（2026-11-21：新设备登录后大数据量
                  // 渐进式同步时，用户可见进度，防「数据丢了」误判）
                  const _SyncProgressBanner(),
                  Expanded(
                    child: contentWithScrollSense(
                      IndexedStack(
                        index: index,
                        children: [for (final d in kDomains) d.builder(context)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        // 域 + 号（2026-10-09 批⑧：单主钮上下文感知——域+形态决定动作；
        // 滚动自动隐藏保留）。拍板 2026-10-18：「事务」域默认「今天」格=聚合
        // 统计页无新增语义——壳层直接不挂 FAB（Scaffold FAB 槽动画稳定）；
        // 其余格由 QuickCaptureFab 按格分派
        floatingActionButton:
            (kDomains[index].id == 'today' &&
                (ref.watch(todaySegProvider) == 'today'))
            ? null
            : fabHideWrap(QuickCaptureFab(tabId: kDomains[index].id)),
        floatingActionButtonLocation:
            (ref.watch(fabLeftProvider).valueOrNull ?? false)
            ? FloatingActionButtonLocation.startFloat
            : FloatingActionButtonLocation.endFloat,
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (i) {
            _fabsVisible.value = true; // 切域悬浮钮复位
            switchDomain(i);
            _syncOnTabSwitch();
          },
          destinations: [
            for (final d in kDomains)
              NavigationDestination(
                icon: Icon(d.icon),
                selectedIcon: Icon(d.selectedIcon),
                label: navTabLabel(l10n, d.id),
              ),
          ],
        ),
      ),
    );
  }
}

/// 设置中心临时完整页（P2 承接旧 manage tab——P4 前管理内容保持可达；
/// P4 拆解批落六组正式页后由 proto_settings 版替换）。
/// 2026-10-09 统一验收批：统一顶栏（根态=「管理」+返回=pop 整页；区态=
/// 区名+返回=回根列表——原双层 AppBar 双返回箭头重复累赘实锚）。
/// [fixedSection]=域直达模式（域 gear 进来：固定区、返回=pop 回域页——
/// 不经设置中心根）。
class SettingsCenterPage extends ConsumerWidget {
  const SettingsCenterPage({super.key, this.fixedSection});

  final String? fixedSection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final section = fixedSection ?? ref.watch(manageSectionProvider);
    return Scaffold(
      // 验收批 2026-10-18 顶栏设计感：页面同色融合（去默认浅灰条感）+
      // 标题 w600 提层级 + 返回钮圆角 tonal 容器（与域菜单图标容器同
      // 形状语言——律 1/2 token 单源）
      backgroundColor: context.dt.surface,
      appBar: AppBar(
        backgroundColor: context.dt.surface,
        scrolledUnderElevation: 0,
        // 顶栏（2026-10-16 验收批统一）：**子区页标题=当前子区名**（域直达
        // 与设置中心子壳同规则——项目决策「顶部文字显示当前页面的文字」；
        // 根列表（section==null 且无 fixedSection）显「管理」）
        title: Text(
          (fixedSection ?? section) == null
              ? l10n.navManage
              : ManagePage.sectionTitle((fixedSection ?? section)!, l10n),
          style: Theme.of(context).textTheme.titleLarge!
              .copyWith(fontWeight: FontWeight.w600, color: context.dt.onSurface),
        ),
        leading: Padding(
          padding: EdgeInsets.only(left: fineGap()),
          child: Center(
            child: _RoundedBackButton(
              onPressed: () {
                if (fixedSection != null || section == null) {
                  Navigator.of(context).pop();
                } else {
                  ref.read(manageSectionProvider.notifier).state = null;
                }
              },
            ),
          ),
        ),
      ),
      body: ManagePage(initialSection: fixedSection),
    );
  }
}

/// 圆角 tonal 返回钮（验收批 2026-10-18：形状语言律——交互反馈态禁直角；
/// 与域菜单 tonal 图标容器同语言）
class _RoundedBackButton extends StatelessWidget {
  const _RoundedBackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    // Semantics 标签（a11y+e2e 锚：web 访问语义树按「返回」定位——浏览器
    // go_back 在 SPA 上是历史后退（空树实锚）不可用）
    return Semantics(
      button: true,
      label: MaterialLocalizations.of(context).backButtonTooltip,
      child: Material(
        color: context.dt.surfaceContainer,
        borderRadius: BorderRadius.circular(DtRadius.control),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox(
            width: menuIconToneSize() + 8,
            height: menuIconToneSize() + 8,
            child: Icon(
              Icons.arrow_back,
              size: menuIconSize() + 2,
              color: context.dt.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

/// 全局解锁门（2026-09-11）：输主口令解锁全域（退出登录/冷启动锁定的再入口）
class _AppLockGate extends ConsumerWidget {
  const _AppLockGate();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    // 恢复可能性探测（2026-09-17 死锁实锚：清空配置后点锁定 → 门内输口令报
    // 「请先配置服务器」且无出口）。本地信封在则口令可解；否则需服务器信封，
    // 无配置=恢复不可能 → 必须给「重置本机」逃生口。
    final canUnlockLocal =
        ref.watch(_gateCanUnlockProvider).valueOrNull ?? true;
    // 十三批：手动兜底钮——自动链错过后（后台锁定等场景）用户可主动唤起
    // 生物识别。开关开启才显示；watch 等 future（十二批实锚：read 首读
    // valueOrNull 恒 null，autoDispose provider 必须 watch）。
    final bioOn = ref.watch(biometricUnlockOnProvider).valueOrNull ?? false;
    return Scaffold(
      // 十一轮：生物识别快速解锁——开关开启时自动请求（指纹/FaceID 验证
      // 通过→取存口令→resumeWithPassphrase 同款链路解锁）
      body: _BioAutoUnlock(
        child: PassphraseUnlockPanel(
          hint: l10n.appLockedHint,
          submitLabel: l10n.appUnlock,
          onSubmit: (pass) async {
            final r = await ref
                .read(e2eeServiceProvider)
                .resumeWithPassphrase(pass);
            return r.ok ? null : (r.error ?? '解锁失败');
          },
          onSuccess: () => ref.invalidate(appLockStateProvider),
          extra: [
            // 手动生物识别钮（十三批，常规路径位）：自动弹错过后主动唤起——
            // 与自动链共用 attemptBiometricUnlock，不自建第二套
            if (bioOn) ...[
              SizedBox(height: formGap()),
              OutlinedButton.icon(
                onPressed: () =>
                    attemptBiometricUnlock(ref, l10n.bioUnlockAuthReason),
                icon: const Icon(Icons.fingerprint),
                label: Text(l10n.bioUnlockBtn),
              ),
            ],
            // 恢复码自救口（2026-10-22 用户实锚）：恢复码承诺「可重置丢失的
            // 主口令」，但入口原先只在登录后的账户页——口令忘+锁定/冷启动
            // =被锁在门外，承诺落空。本地有恢复码信封记录即显示；成功后
            // invalidate 锁态评估让门消失（恢复失败门保留）。
            if (ref.watch(_gateHasRecoveryProvider).valueOrNull ?? false) ...[
              SizedBox(height: formGap()),
              OutlinedButton.icon(
                onPressed: () async {
                  await recoverWithRecoveryCode(context, ref);
                  ref.invalidate(appLockStateProvider);
                },
                icon: const Icon(Icons.restore_outlined),
                label: Text(l10n.gateRecoverWithCode),
              ),
            ],
            if (!canUnlockLocal) ...[
              SizedBox(height: blockGap()),
              Text(
                l10n.gateNoRecoveryHint,
                style: TextStyle(
                  fontSize: fontSizeXs(),
                  color: context.tokens.dangerBright,
                ),
              ),
              SizedBox(height: fineGap()),
              // 非破坏恢复口（2026-09-20 实锚：退出登录后清 localStorage——
              // 本地信封随 secure storage 没了、token 也没了，旧门只剩破坏性
              // 重置。持账号令牌者应能直接走更换账号：wipe+服务器信封恢复+同步，
              // 一步回家）
              Text(l10n.gateSwitchRecoverHint, style: textCaption(context)),
              SizedBox(height: formGap()),
              FilledButton.tonalIcon(
                onPressed: () => showSwitchAccountDialog(
                  context,
                  prefillUrl: webDefaultServerUrl(),
                ),
                icon: const Icon(Icons.switch_account_outlined),
                label: Text(l10n.gateSwitchRecover),
              ),
              SizedBox(height: fineGap()),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: context.tokens.dangerBright,
                ),
                onPressed: () async {
                  final ok = await confirmDangerous(
                    context,
                    title: l10n.gateResetTitle,
                    message: l10n.gateResetBody,
                    confirmLabel: l10n.gateResetTitle,
                  );
                  if (!ok || !context.mounted) return;
                  final messenger = ScaffoldMessenger.of(context);
                  await wipeToFreshOf(context);
                  ref.invalidate(appLockStateProvider);
                  messenger.showSnackBar(
                    SnackBar(content: Text(l10n.wipeLocalDone)),
                  );
                },
                icon: const Icon(Icons.restart_alt),
                label: Text(l10n.gateResetTitle),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 门内恢复可能性：本地信封存在（vault 有信封）= 口令可解；否则看服务器配置。
final _gateCanUnlockProvider = FutureProvider<bool>((ref) async {
  final db = ref.watch(dbProvider);
  final mk = ref.watch(masterKeyProvider);
  if (await mk.hasLocalEnvelope) return true;
  final base = await db.getMeta(kMetaBaseUrl) ?? '';
  final token = await ref.watch(tokenStoreProvider).read() ?? '';
  return base.isNotEmpty && token.isNotEmpty;
});

/// 门内恢复码可用性（2026-10-22 自救口批）：本地留有恢复码信封记录才显
/// 示「用恢复码解锁」。生成过恢复码的信封在 vault 有痕；从未生成=不显示
/// （点了也是死路）。token 缺失时 adopt 会给明确报错，这里不做服务器探测。
final _gateHasRecoveryProvider = FutureProvider<bool>((ref) async {
  final mk = ref.watch(masterKeyProvider);
  return await mk.recoveryEnvelope != null;
});

/// 自动锁定引擎（七轮）：挂壳层最外——生命周期（切后台/锁屏）+前台闲置
/// 计时（任意指针交互重置）。执行=lockNow 同款（lock+rs.onLocked+ModelGate
/// +invalidate 锁态）。Android 锁屏/切后台生命周期不可靠区分（技术边界
/// 注见 auto_lock_providers.dart）——inactive 兜底锁，方向安全。
class _AutoLockEngine extends ConsumerStatefulWidget {
  const _AutoLockEngine({required this.child});

  final Widget child;

  @override
  ConsumerState<_AutoLockEngine> createState() => _AutoLockEngineState();
}

class _AutoLockEngineState extends ConsumerState<_AutoLockEngine>
    with WidgetsBindingObserver {
  DateTime _lastActivity = DateTime.now();
  Timer? _idleTimer;
  bool _lockedByUs = false;
  bool _resumedOnce = false; // 八轮白屏实锚：冷启动序列 inactive→resumed——
  // 未见过 resumed 前的任何生命周期事件不得锁（杀后重进白屏根因）

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _idleTimer = Timer.periodic(const Duration(seconds: 30), (_) => _check());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _idleTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed) {
      _resumedOnce = true;
      _lockedByUs = false;
      _lastActivity = DateTime.now();
      return;
    }
    if (!_resumedOnce) return; // 冷启动途中的 inactive/pause=系统序，不是离开
    final enabled = ref.read(autoLockEnabledProvider).valueOrNull ?? true;
    if (!enabled || _lockedByUs) return;
    // web 端跳过生命周期锁（七轮实锚：e2e 双页/多 tab 场景 inactive 常态化
    // →误锁死链；web 的「离开」语义弱——闲置锁保留兜底）
    if (kIsWeb) return;
    final onPause = ref.read(autoLockOnPauseProvider).valueOrNull ?? true;
    final onSystemLock =
        ref.read(autoLockOnSystemLockProvider).valueOrNull ?? true;
    // pause=切后台/退出；inactive=失焦（iOS 锁屏语义；Android 先于 pause）
    final should =
        (state == AppLifecycleState.paused && onPause) ||
        (state == AppLifecycleState.inactive && onSystemLock);
    if (!should) return;
    _lockedByUs = true;
    await ref.read(masterKeyProvider).lock();
    await ref.read(dbProvider).rs.onLocked();
    ModelGate.reset();
    ref.invalidate(appLockStateProvider);
  }

  void _check() {
    final enabled = ref.read(autoLockEnabledProvider).valueOrNull ?? true;
    if (!enabled) return;
    final minutes = ref.read(autoLockIdleMinutesProvider).valueOrNull ?? 5;
    if (!idleExceeded(_lastActivity, DateTime.now(), minutes)) return;
    _lastActivity = DateTime.now(); // 防重复触发（锁定后引擎仍在）
    _lockedByUs = true;
    ref.read(masterKeyProvider).lock().then((_) async {
      await ref.read(dbProvider).rs.onLocked();
      ModelGate.reset();
      ref.invalidate(appLockStateProvider);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      // 任意指针交互=活跃（重置闲置计时）
      onPointerDown: (_) => _lastActivity = DateTime.now(),
      child: widget.child,
    );
  }
}

/// 生物识别解锁一次尝试（十三批提取共用——门内自动链与手动钮同款）：
/// - v2 主路径：指纹验证 → vault 取 DEK → unlockWithDek **秒解**（零
///   Argon2id——本地 vault 快捷路径不承担离线暴力破解防御成本，KDF 只在
///   口令路径全强度执行；真机实锚：v1 每次解锁跑 64MiB×3 纯 Dart Argon2id
///   =安卓 1~3s 感知延迟）
/// - v1 迁移：存量 vault 存主口令 → 指纹通过后 KDF 解一次 → 成功即迁 DEK
///   （此后秒解）+ 清旧口令（泄漏面收缩：主口令不再驻留 vault）
/// 返回是否解锁成功（false=取消/验证失败/未启用/插件异常，回落口令门）。
Future<bool> attemptBiometricUnlock(WidgetRef ref, String reason) async {
  try {
    final mk = ref.read(masterKeyProvider);
    final cred = await BiometricUnlock.unlock(reason: reason);
    if (cred == null) return false;
    if (cred.dek != null) {
      if (!await mk.unlockWithDek(cred.dek!)) return false;
      // 与 resumeWithPassphrase 同款幂等收尾（无明文行时零转换）
      await ref.read(dbProvider).rs.ensureAtRestEncrypted();
    } else {
      final r = await ref
          .read(e2eeServiceProvider)
          .resumeWithPassphrase(cred.legacyPass!);
      if (!r.ok) return false;
      final dek = mk.currentDek;
      if (dek != null) await BiometricUnlock.migrateToDek(dek);
    }
    ref.invalidate(appLockStateProvider);
    return true;
  } catch (_) {
    return false; // 插件/平台异常不崩——回落口令门
  }
}

/// 生物识别自动解锁壳（十一轮）：挂在解锁门外——开关开启时自动请求一次
/// 生物识别；通过→取存口令→resumeWithPassphrase→解锁；取消/失败=静默回落
/// 手动输口令（不阻塞）。
///
/// 十三批真机实锚（用户反馈）：切后台/锁屏触发的锁定使门挂载于后台——
/// local_auth 后台调用必失败（iOS LAContext 要求前台），唯一一次尝试被
/// 浪费，回前台后不再弹，只剩口令门（「杀后台重进才自动弹」的根因）。
/// 修复=**机会转移**语义：尝试只在前台消耗（后台挂载不消耗），每次回前台
/// 时若机会仍在则补试。验证 UI 自身的 inactive→resumed 循环不触发重复弹
/// （届时 _tried 已消耗）——无死循环；用户主动取消后不再骚扰（手动钮兜底）。
class _BioAutoUnlock extends ConsumerStatefulWidget {
  const _BioAutoUnlock({required this.child});

  final Widget child;

  @override
  ConsumerState<_BioAutoUnlock> createState() => _BioAutoUnlockState();
}

class _BioAutoUnlockState extends ConsumerState<_BioAutoUnlock>
    with WidgetsBindingObserver {
  bool _tried = false; // 是否已在前台尝试过（后台挂载不消耗）
  bool _unlocked = false; // 解锁成功后不再试（invalidate 竞态窗口防重弹）

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _tryBio());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // 回前台补试（仅当机会未被消耗——见类注释「机会转移」语义）
    if (state == AppLifecycleState.resumed) _tryBio();
  }

  Future<void> _tryBio() async {
    if (_tried || _unlocked || !mounted) return;
    // 后台不消耗机会：lifecycleState 明确非 resumed 即返回
    // （null=冷启动未派发事件——B7-021 实锚，此时即前台，放行）
    final st = WidgetsBinding.instance.lifecycleState;
    if (st != null && st != AppLifecycleState.resumed) return;
    _tried = true;
    // 十二批根因修复：autoDispose provider 首次 read 时 valueOrNull 必为
    // null（future 刚启动）→ 原判定恒 false=生物识别从不触发实锚——
    // 直读 meta 真源
    final on = await ref.read(dbProvider).getMeta('biometric_unlock') == '1';
    if (!on || !mounted) return;
    final l10n = AppLocalizations.of(context)!;
    if (await attemptBiometricUnlock(ref, l10n.bioUnlockAuthReason)) {
      _unlocked = true;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// 首次/大量同步进度横幅：同步进行中且拉取行数>0 时显示（非阻塞）
class _SyncProgressBanner extends ConsumerWidget {
  const _SyncProgressBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sync = ref.watch(syncNotifierProvider);
    if (!sync.running || sync.pulled <= 0) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    return Material(
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(
          children: [
            const SizedBox(
              width: 14, height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.syncProgressBanner(sync.pulled.toString()),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSecondaryContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
