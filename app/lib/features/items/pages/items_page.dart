import '../../../data/entities.dart';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config.dart';
import '../../../core/seg_pager.dart';
import '../../trash/trash_page.dart' show TrashScope, TrashPage;
import '../../../core/time.dart';
import '../../../core/money.dart';
import '../../../data/item_dao.dart';
import '../../../home_shell.dart' show SettingsCenterPage;
import '../../emergency/kit_page.dart' show KitPage;
import '../../manage/domain_layout_editor.dart'
    show showDomainLayoutEditor, LayoutTabSpec, domainLayoutProvider;
import '../../vault/vault_page.dart'
    show VaultSection, showVaultHealthSheet;
import 'data_page.dart' show DataPage, kDataCatIds, dataCatLabelOf;
import '../../notes/notes_page.dart' show NotesPage;
import '../item_event_dialog.dart';
import '../item_form.dart';
import '../photo_store.dart';
import '../providers.dart';
import '../../ledger/providers.dart' show dbProvider;
import '../../vault/vault_box.dart' show inVaultProvider;
import 'item_events_sheet.dart';
import '../../../core/theme.dart';
import '../../../core/domain_layout.dart';
import '../../../core/ui.dart';
import '../../groups/shared_badge.dart';

/// 列表缩略图读取缓存（进程级；key=文件名，uuid 唯一不会 stale）。
/// 有界（P3d 2026-09-27：原无界 Map 每张照片留一个 entry=慢性内存泄漏；
/// 超 kThumbCacheCap 淘汰最早 key——LinkedHashMap 保持插入序即 FIFO）
final _leadingThumbs = <String, Future<Uint8List?>>{};

Future<Uint8List?> _rememberThumb(String key, Future<Uint8List?> f) {
  if (_leadingThumbs.length >= kThumbCacheCap && !_leadingThumbs.containsKey(key)) {
    _leadingThumbs.remove(_leadingThumbs.keys.first);
  }
  late final Future<Uint8List?> tracked;
  tracked = f.then((v) {
    // 审查 CR-B3-013：null（离线/缺钥/失败）不缓存——下次重建重试；期间若已被
    // 新 entry 顶替则不动（identical 防误删）
    if (v == null && identical(_leadingThumbs[key], tracked)) {
      _leadingThumbs.remove(key);
    }
    return v;
  });
  _leadingThumbs[key] = tracked;
  return tracked;
}

/// 物品域页（P3 逐域批·IA 定稿：**保险库一级化**——物品｜地点｜保险库
/// 三态一级 segmented（旧 kind chips 第三项升一级；地点收藏同升）。
/// 物品形态=kind chips（开放集合）+分类/状态/保修筛选+**卡片化**列表
/// （surfaceContainerHigh 大圆角卡）；行级功能全保留（事件菜单/提醒行/
/// 共享徽章/照片缩略）。
/// 终态（转移/没收等）默认隐藏，「显示已流转」开关在域内设置菜单（spec-items §2）。
class ItemsPage extends ConsumerStatefulWidget {
  const ItemsPage({super.key});

  @override
  ConsumerState<ItemsPage> createState() => _ItemsPageState();
}

class _ItemsPageState extends ConsumerState<ItemsPage> {
  @override
  void initState() {
    super.initState();
    // 十一轮：显示已流转开关持久化恢复（meta → 内存态）
    ref.read(dbProvider).getMeta('item_show_terminal').then((v) {
      if (v != null && mounted) {
        ref.read(itemShowTerminalProvider.notifier).state = v == '1';
      }
    });
    _restoreLastTab();
  }

  /// 件⑤扩批（项目决策：物品域也要布局）：最近格恢复（last 优先回落
  /// 默认=第一可见格——布局驱动）。id 语义：'kind:某值'/'place'/'vault'/'kit'。
  Future<void> _restoreLastTab() async {
    final db = ref.read(dbProvider);
    final layout = await readDomainLayout(db, 'items');
    final kinds =
        ref.read(itemKindsProvider).valueOrNull ?? const {'physical', 'virtual'};
    final tabIds = [
      for (final k in (kinds.toList()..sort())) 'kind:$k',
      'notes', 'album', 'kit', 'vault',
    ];
    final visible = applyTabs(tabIds, layout);
    final last = await readLastTab(db, 'items');
    if (!mounted) return;
    final target =
        (last != null && visible.contains(last)) ? last : resolveDefaultTab(visible, layout);
    _setSegId(target);
  }

  /// 格 id 单点写（真源 itemsSegProvider + kind 过滤派生 + last_tab 持久化）
  void _setSegId(String id) {
    ref.read(itemsSegProvider.notifier).state = id;
    ref.read(itemKindFilterProvider.notifier).state =
        id.startsWith('kind:') ? id.substring(5) : null;
    ref.read(itemCategoryFilterProvider.notifier).state = null;
    saveLastTab(ref.read(dbProvider), 'items', id);
  }

  /// 格间滑动统一件句柄（2026-10-13 二轮验收⑦：DtSegPager 单源收口——
  /// 三域复制的联动代码是物品域漏做/不循环的根源，实锚见 seg_pager.dart 头注）。
  final _pagerCtrl = DtSegPagerController();

  @override
  void dispose() {
    _pagerCtrl.page.dispose();
    super.dispose();
  }

  /// 域内设置菜单（IA §2：物品分类·位置词典从旧管理迁入域内；
  /// 订阅管理/显示已流转从旧管理收进菜单——右上角规范）
  /// 域内设置菜单（件⑤菜单数组化；分项序规则：管理→功能→数据（回收站恒尾））
  Future<void> _showDomainMenu(BuildContext context) async {
    final ref = this.ref;
    final l10n = AppLocalizations.of(context)!;
    final showTerminal = ref.read(itemShowTerminalProvider);
    // 编辑布局入参：全量格（动态 kinds + 固定三格）——照 build 同款构造
    String kindLabelOf(String id) => id.startsWith('kind:')
        ? kindDisplayName(id.substring(5), l10n)
        : switch (id) {
            'notes' => l10n.noteTitle,
            'album' => l10n.albumTitle,
            'vault' => l10n.itemsSegVaultPlain,
            _ => l10n.kitTitle,
          };
    final kinds = ref.read(itemKindsProvider).valueOrNull ?? const {'physical', 'virtual'};
    final kindList = kinds.toList()..sort();
    final tabIds = [
      for (final k in kindList) 'kind:$k',
      'notes', 'album', 'kit', 'vault',
    ];
    await showDomainMenuSheet(context, [
      DomainMenuItem(
        icon: Icons.category_outlined,
        label: l10n.itemsDomainCats,
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) =>
                const SettingsCenterPage(fixedSection: 'items_cats'))),
      ),
      // 件⑤扩批（项目决策）：物品域也开放布局编辑（kind 动态格+固定三格
      // 全量可显隐排序——新 kind 未记录自动补尾见 applyTabs）
      DomainMenuItem(
        icon: Icons.dashboard_outlined,
        label: l10n.layoutEditEntry,
        onTap: () async {
          final saved = await showDomainLayoutEditor(context, ref,
              domain: 'items',
              tabs: [for (final id in tabIds) LayoutTabSpec(id, kindLabelOf(id))]);
          if (saved) ref.invalidate(domainLayoutProvider('items'));
        },
      ),
      // 资料分类顺序编辑（2026-10-25 批A2：资料页分类显隐+排序——
        // 复用同一布局编辑器（title 参数区分语义，零新代码）
        DomainMenuItem(
          icon: Icons.category_outlined,
          label: l10n.dataCatOrderEdit,
          onTap: () async {
            final saved = await showDomainLayoutEditor(context, ref,
              domain: 'data_cats',
              title: l10n.dataCatOrderEdit,
              tabs: [
                for (final id in kDataCatIds)
                  LayoutTabSpec(id, dataCatLabelOf(id, l10n))
              ]);
            if (saved) ref.invalidate(domainLayoutProvider('data_cats'));
          },
        ),
      // 订阅管理归设置中心·账号与数据组（2026-10-09 统一验收批
      // 用户判定：订阅=账号服务类，非物品域设置）——开关类菜单项直接
      // 复用菜单弹层内的 SwitchListTile（菜单统一件的子级特例）
      DomainMenuItem(
        icon: Icons.visibility_outlined,
        label: showTerminal ? l10n.hideTerminal : l10n.showTerminal,
        onTap: () async {
          final v = !showTerminal;
          ref.read(itemShowTerminalProvider.notifier).state = v;
          await ref.read(dbProvider).setMeta('item_show_terminal', v ? '1' : '0');
        },
      ),
      // 保险库体检（2026-10-26 恢复件：原列表头批量体检随批B 退役——
      // 功能类分项；全量密码条目 HIBP 检查，结果弹层清单点击行改密）
      DomainMenuItem(
        icon: Icons.health_and_safety_outlined,
        label: l10n.vltHealthEntry,
        onTap: () => showVaultHealthSheet(context, ref),
      ),
      // 六轮：回收站入口进域齿轮（就近找回）
      DomainMenuItem(
        icon: Icons.delete_outline,
        label: l10n.trashTitle,
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => const TrashPage(scope: TrashScope.items))),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(itemsProvider).valueOrNull ?? const [];
    // 批B：在箱物品隐藏（挪入保险箱——vault_members 登记）
    final inVault =
        ref.watch(inVaultProvider).valueOrNull ?? const <(String, String)>{};
    final visibleItems = [
      for (final it in items)
        if (!inVault.contains(('items', it.uuid))) it,
    ];
    final cats = ref.watch(itemCategoriesProvider).valueOrNull ?? const [];
    final kinds = ref.watch(itemKindsProvider).valueOrNull ?? const {'physical', 'virtual'};
    final catFilter = ref.watch(itemCategoryFilterProvider);
    final statusFilter = ref.watch(itemStatusFilterProvider);
    final warrantyFilter = ref.watch(itemWarrantyFilterProvider);
    final showTerminal = ref.watch(itemShowTerminalProvider);
    // 到期提醒按物品分组（DAO 已按截止日升序 → 组内首条=最紧急）
    final remindersByItem = <String, List<ItemReminder>>{};
    for (final r in ref.watch(itemRemindersProvider).valueOrNull ?? const []) {
      remindersByItem.putIfAbsent(r.itemUuid, () => []).add(r);
    }
    // （保险库计数撤——二轮验收⑥：进入前输密码的安全区不泄露条数）

    final catName = {for (final c in cats) c.uuid: c.name};
    final catByKind = <String, List<ItemCategory>>{};
    for (final c in cats) {
      catByKind.putIfAbsent(c.kind, () => []).add(c);
    }

    final l10n = AppLocalizations.of(context)!;
    final kindList = kinds.toList()..sort();
    // 件⑤扩批：全量格 id（动态 kinds+固定三格）→ 布局 apply（显隐+排序；
    // 未知补尾、全隐回退防锁死）；真源 itemsSegProvider（id 语义）
    final tabIds = [
      for (final k in kindList) 'kind:$k',
      'notes', 'album', 'kit', 'vault',
    ];
    final layout = ref.watch(domainLayoutProvider('items')).valueOrNull;
    final visible = applyTabs(tabIds, layout);
    final segRaw = ref.watch(itemsSegProvider);
    // 未初始化（''）或被布局隐藏 → 回落 0
    final seg = (segRaw.isNotEmpty && visible.contains(segRaw)) ? segRaw : visible.first;
    final vaultMode = seg == 'vault';
    // place 格撤（2026-10-25 资料域批A2：地点并入资料页分类）
    final kitMode = seg == 'kit';
    final segIndex = visible.indexOf(seg).clamp(0, visible.length - 1);

    // 格 id 单点写（真源+kind 过滤派生+last_tab 持久化）
    void setSeg(int i) => _setSegId(visible[i]);

    // 应急包占页（三轮修订：不再特殊化——KitPage 嵌入滑动可达）；
    // 返回键拦截含固定三格页（先切回首个 kind 格）
    return PopScope(
      canPop: !vaultMode && !kitMode,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _setSegId(visible.firstWhere((id) => id.startsWith('kind:'),
            orElse: () => visible.first));
        _pagerCtrl.jumpToSegment(0);
        setState(() {});
      },
      child: Scaffold(
        // 无 AppBar（IA §1：全局条唯一顶部；一级 segmented 即域头）
        // DtSegPager 统一件（二轮验收⑦：三域滑动单源收口+循环滑动）
        body: DtSegPager(
          controller: _pagerCtrl,
          selectedIndex: segIndex,
          onChanged: setSeg,
          labels: [
            for (final id in visible)
              id.startsWith('kind:')
                  ? kindDisplayName(id.substring(5), l10n)
                  : switch (id) {
                      'notes' => l10n.noteTitle,
                      'album' => l10n.albumTitle,
                      // 保险库计数撤（二轮验收⑥：未解锁不泄露条数）
                      'vault' => l10n.itemsSegVaultPlain,
                      _ => l10n.kitTitle,
                    },
          ],
          trailing: DomainMenuButton(
            tooltip: l10n.itemsDomainSettings,
            onPressed: () => _showDomainMenu(context),
          ),
          pages: [
            for (final id in visible)
              id.startsWith('kind:')
                  ? _itemsBody(context, ref, l10n,
                      items: visibleItems,
                      cats: cats,
                      catByKind: catByKind,
                      kinds: kinds,
                      kindFilter: id.substring(5),
                      catFilter: catFilter,
                      statusFilter: statusFilter,
                      warrantyFilter: warrantyFilter,
                      showTerminal: showTerminal,
                      remindersByItem: remindersByItem,
                      catName: catName)
                  : switch (id) {
                      'notes' => const NotesPage(),
                      'album' => const DataPage(),
                      'vault' => const VaultSection(),
                      // 应急包占页（KitPage 自含三态管理直接嵌入；
                      // embedded=撤自建 AppBar）
                      _ => const KitPage(embedded: true),
                    },
          ],
        ),
      ),
    );
  }

  /// 物品形态：kind chips + 分类/状态/保修筛选 + 卡片列表
  ListView _itemsBody(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n, {
    required List<ItemEntry> items,
    required List<ItemCategory> cats,
    required Map<String, List<ItemCategory>> catByKind,
    required Set<String> kinds,
    required String? kindFilter,
    required String? catFilter,
    required String? statusFilter,
    required String? warrantyFilter,
    required bool showTerminal,
    required Map<String, List<ItemReminder>> remindersByItem,
    required Map<String, String> catName,
  }) {
    return ListView(
      padding: EdgeInsets.only(bottom: listBottomPadding()),
      children: [
        // kind chips 行已撤（2026-10-09 统一验收批⑤：实物/虚拟升一级
        // segmented 平级——二级菜单不再）；分类/状态/保修筛选保留
        Padding(
          padding: EdgeInsets.symmetric(
              horizontal: sectionPadding(), vertical: formGap()),
          child: Row(
            children: [
              Expanded(
                child: AppDropdown<String?>(
                  value: catFilter,
                  label: l10n.filterCategory,
                  isDense: true,
                  leadingNullOption: l10n.filterAllCategories,
                  options: [
                    for (final c
                        in (kindFilter == null ? cats : catByKind[kindFilter] ?? const []))
                      (c.uuid, c.parentUuid == null ? c.name : '　${c.name}'),
                  ],
                  onNew: () async {
                    final l10n = AppLocalizations.of(context)!;
                    final name = await promptNewName(context,
                        title: l10n.newCategoryInline,
                        label: l10n.fieldCategory);
                    if (name == null) return null;
                    await ref.read(itemDaoProvider).insertItemCategory(
                        kind: kindFilter ?? 'physical', name: name);
                    ref.invalidate(itemCategoriesProvider);
                    return null; // 筛选不自动选中（新建即入字典，用户再选）
                  },
                  onChanged: (v) => ref
                      .read(itemCategoryFilterProvider.notifier)
                      .state = v,
                ),
              ),
              SizedBox(width: formGap()),
              Expanded(
                // 状态=固定域（8 枚举）——统一下拉组件、无行内新建
                child: AppDropdown<String?>(
                  value: statusFilter,
                  label: l10n.filterStatus,
                  isDense: true,
                  leadingNullOption: l10n.filterAllStatuses,
                  options: [
                    for (final s in _statusCodes) (s, itemStatusName(s, l10n)),
                  ],
                  onChanged: (v) => ref
                      .read(itemStatusFilterProvider.notifier)
                      .state = v,
                ),
              ),
            ],
          ),
        ),
        // 保修档案筛选（2026-09-14）：独立一行（窄屏不挤）+ 统一下拉件
        Padding(
          padding: EdgeInsets.fromLTRB(
              sectionPadding(), 0, sectionPadding(), formGap()),
          child: AppDropdown<String?>(
            value: warrantyFilter,
            label: l10n.warrantyFilterLabel,
            isDense: true,
            leadingNullOption: l10n.warrantyAll,
            options: [
              ('in', l10n.warrantyIn),
              ('expiring', l10n.warrantyExpiring),
              ('expired', l10n.warrantyExpired),
            ],
            onChanged: (v) =>
                ref.read(itemWarrantyFilterProvider.notifier).state = v,
          ),
        ),
        if (items.isEmpty)
          // 四轮统一律：空态不设钮——新增唯一入口=壳层 FAB
          EmptyTaskCard(message: l10n.itemsEmpty)
        else
          for (final item in items)
            _card(context, ref, item,
                catName[item.categoryUuid] ?? l10n.noCategoryLabel,
                remindersByItem[item.uuid] ?? const []),
      ],
    );
  }

  /// 预置状态码（筛选下拉数据源；显示名走 itemStatusName）
  static const _statusCodes = [
    'in_place', 'lent_out', 'transferred', 'confiscated',
    'lost', 'discarded', 'consumed', 'sold',
  ];

  /// 条目内提醒行（合二为一，2026-08-31 负责人反馈：撤头部提醒区）：
  /// 闹钟 + 类型 + 倒计时，取最紧急一条；逾期红 / 临期橙。
  Widget _reminderLine(BuildContext context, ItemReminder r) {
    final l10n = AppLocalizations.of(context)!;
    final d = r.daysLeft;
    final label = d < 0
        ? l10n.daysOverdue((-d).toString())
        : d == 0
            ? l10n.dueToday
            : l10n.daysLeft(d.toString());
    final color = d < 0 ? context.tokens.dangerBright : context.tokens.warning;
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.alarm, size: 12, color: color),
          SizedBox(width: fineGap()),
          Text('${itemReminderTypeName(r.type, l10n)} · $label',
              style: TextStyle(fontSize: fontSizeXs(), color: color)),
        ],
      ),
    );
  }

  /// 物品卡（P3 卡片化：surfaceContainerHigh 大圆角卡容器——原型形态；
  /// Material 承载（ListTile ink 可见性）；行级功能全保留）
  Widget _card(BuildContext context, WidgetRef ref, ItemEntry item,
      String categoryName, List<ItemReminder> reminders) {
    return RecordCard(
      child: _tile(context, ref, item, categoryName, reminders),
    );
  }

  Widget _tile(BuildContext context, WidgetRef ref, ItemEntry item, String categoryName,
      List<ItemReminder> reminders) {
    final l10n = AppLocalizations.of(context)!;
    final statusColor = item.status == 'in_place'
        ? context.tokens.successBright
        : ItemDao.terminalStatuses.contains(item.status)
            ? context.tokens.textDisabled
            : context.tokens.warning;
    final subtitle = StringBuffer();
    if (item.kind == 'physical') {
      final loc = [item.locationRoom, item.locationSpot].whereType<String>().where((s) => s.isNotEmpty).join(' · ');
      if (loc.isNotEmpty) subtitle.write(loc);
    } else {
      if ((item.issuer ?? '').isNotEmpty) subtitle.write(item.issuer!);
      if ((item.validUntil ?? '').isNotEmpty) {
        if (subtitle.isNotEmpty) subtitle.write(' · ');
        subtitle.write(item.validUntil == kItemUnlimitedDate
            ? l10n.unlimitedLabel
            : '${l10n.fieldValidUntil} ${item.validUntil}');
      }
    }
    if (item.quantity > 1) {
      if (subtitle.isNotEmpty) subtitle.write(' · ');
      subtitle.write('×${item.quantity}');
    }
    // 保修剩余（2026-09-14 保修档案：有保修信息即显剩余/过期天数）
    final w = item.warrantyUntil;
    if (w != null && w.isNotEmpty) {
      if (subtitle.isNotEmpty) subtitle.write(' · ');
      final today = localYmd(DateTime.now());
      final days = DateTime.parse(w).difference(DateTime.parse(today)).inDays;
      subtitle.write(days < 0
          ? l10n.warrantyExpiredAgo((-days).toString())
          : l10n.warrantyLeft(days.toString()));
    }

    return ListTile(
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      leading: _leadingThumb(ref, item),
      title: Row(children: [
        Flexible(child: Text(item.name, overflow: TextOverflow.ellipsis)),
        SizedBox(width: tightGap()),
        _statusChip(context, item.status, statusColor),
      ]),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 统一行副标题（2026-10-01 验收批）：分类+状态+价格长文案不再吃掉徽章
          SharedRowSubtitle(
            text: [
              categoryName,
              if (subtitle.isNotEmpty) subtitle.toString(),
              // 审查 CR-B3-014：币种符号走 currencySymbol（物品无币种列=默认口径）
              if (item.priceCents != null)
                '${currencySymbol(defaultCurrency())}${formatCents(item.priceCents!)}',
            ].join('　'),
            style: TextStyle(fontSize: fontSizeSm()),
            groupId: item.groupId,
            ownerId: item.ownerId,
          ),
          if (reminders.isNotEmpty) _reminderLine(context, reminders.first),
        ],
      ),
      trailing: _menuButton(context, ref, item),
      onTap: () => showItemFormDialog(context, existing: item),
    );
  }

  /// 条目 leading：有照片显示第一张缩略图，缺失/无照片回退物品图标（切片4）
  Widget _leadingThumb(WidgetRef ref, ItemEntry item) {
    final photos = parsePhotoMeta(item.photoMeta);
    final fallback = const Icon(Icons.inventory_2_outlined);
    if (photos.isEmpty) return fallback;
    final photoSvc = ref.watch(photoServiceProvider);
    final first = photos.first;
    final f = _leadingThumbs[first.file] ??
        _rememberThumb(
            first.file, photoSvc.read(first, groupId: item.groupId));
    return FutureBuilder<Uint8List?>(
      future: f,
      builder: (bctx, snap) {
        final bytes = snap.data;
        if (bytes == null) return fallback;
        return ClipRRect(
          borderRadius: BorderRadius.circular(6),
          // contain 全图缩放不裁剪不变形（留白处浅底）
          child: Container(
            color: bctx.tokens.surfaceSunken,
            width: thumbSizeList(), height: thumbSizeList(),
            alignment: Alignment.center,
            child: Image.memory(bytes,
                width: thumbSizeList(), height: thumbSizeList(), fit: BoxFit.contain, gaplessPlayback: true),
          ),
        );
      },
    );
  }

  /// 条目操作菜单：事件发起（状态联动）+ 终态恢复 + 事件历史（切片2）。
  /// 2026-10-20 弹层统一批：原 PopupMenuButton 锚定菜单与全局
  /// showActionSheet 两套形态并存——改为统一底部动作 sheet。
  Widget _menuButton(BuildContext context, WidgetRef ref, ItemEntry item) {
    final l10n = AppLocalizations.of(context)!;
    return DomainMenuButton(
      tooltip: l10n.itemsTitle,
      onPressed: () async {
        final action = await showActionSheet<String>(
          context,
          actions: _menuActions(context, item),
        );
        if (action == null || !context.mounted) return;
        await _onMenuSelected(context, ref, item, action);
      },
    );
  }

  List<(String, IconData, String, {bool danger})> _menuActions(
      BuildContext context, ItemEntry item) {
    final l10n = AppLocalizations.of(context)!;
    final isTerminal = ItemDao.terminalStatuses.contains(item.status);
    final isLent = item.status == 'lent_out';
    return [
      if (isLent)
        ('return', Icons.inbox_outlined, l10n.menuReturn, danger: false),
      if (!isTerminal) ...[
        if (!isLent)
          ('lend', Icons.outbox_outlined, l10n.itemEventLend, danger: false),
        ('transfer', Icons.swap_horiz, l10n.menuGiveAway, danger: false),
        ('confiscate', Icons.gavel_outlined, l10n.itemStatusConfiscated,
            danger: false),
        ('lose', Icons.search_off, l10n.menuReportLost, danger: false),
        ('discard', Icons.delete_outline, l10n.menuDiscard, danger: false),
        ('consume', Icons.local_fire_department_outlined,
            l10n.itemStatusConsumed, danger: false),
        ('sell', Icons.currency_yen_outlined, l10n.itemStatusSold,
            danger: false),
      ] else
        ('restore', Icons.restart_alt, l10n.menuRestore, danger: false),
      ('note', Icons.sticky_note_2_outlined, l10n.menuAddNote, danger: false),
      ('history', Icons.history, l10n.menuHistory, danger: false),
    ];
  }

  Future<void> _onMenuSelected(BuildContext context, WidgetRef ref, ItemEntry item, String v) async {
    final l10n = AppLocalizations.of(context)!;
    switch (v) {
      case 'history':
        await showItemEventsSheet(context, itemUuid: item.uuid, itemName: item.name);
      case 'restore':
        final ok = await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: Text(l10n.menuRestore),
            content: Text(l10n.restoreConfirm(item.name, itemStatusName(item.status, l10n))),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
              FilledButton(
                  onPressed: () => Navigator.pop(context, true), child: Text(l10n.menuRestore)),
            ],
          ),
        );
        if (ok == true) {
          await ref.read(itemDaoProvider).restoreItem(item.uuid);
          if (context.mounted) {
            showAppSnackBar(context, message: l10n.restoreDone);
          }
        }
      default:
        await showItemEventDialog(context, item: item, presetType: v);
    }
  }

  Widget _statusChip(BuildContext context, String status, Color color) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: tightGap(), vertical: 1),
      decoration: BoxDecoration(
        border: Border.all(color: color, width: 0.8),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(itemStatusName(status, l10n), style: TextStyle(fontSize: fontSizeTiny(), color: color)),
    );
  }
}
