/// 家庭组详情·共享范围目录树（unify U1b，拍板②/④）：
/// 五域树形勾选——全域 → 容器（账本/物品分类子树/健康类型）→ 单条；
/// 操作权=组主可勾任意节点，普通成员仅自有（owner=me）内容（§9）。
/// 勾选状态源=share_scope 配置行（groupScopesProvider），写路径=GroupSharingService
/// 统一门面 shareNode/unshareNode（仅移出本组，P7）。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../data/app_db.dart';
import '../../data/share_scope.dart';
import '../../l10n/app_localizations.dart';
import '../health/health_providers.dart' show healthConsentProvider;
import '../ledger/providers.dart' show dbProvider;
import 'group_service.dart';
import 'providers.dart';
import 'share_tree_logic.dart';

/// 单条列表展示上限（防大账本全量渲染；超限提示）。参数化：CR-B1-008
int get _kRowCap => shareTreeRowCap();

/// 共享树行装载（审查 CR-C1-001）：软删过滤在**生产代码**里执行——
/// 抽为公开可测件后，测试直接调用本函数并断言视图结果，不再由测试自建
/// 同款过滤自证（生产去掉过滤此函数即红）。
Future<List<Map<String, Object?>>> loadTreeRows(AppDb db, String table) async =>
    [for (final r in await db.rs.scan(table)) if (r['deleted'] != true) r];

/// 行是否「本人所有」（unify 反馈修3：成员视角树只看自己的内容——
/// 本机新建行 owner_id='me'（U0 真实化发生在首次入组时），故两值都算）
bool _ownRow(Map<String, Object?> row, String? myUid) {
  final o = row['owner_id'] as String?;
  return o == 'me' || o == null || (myUid != null && o == myUid);
}

/// 域内存在更细粒度的共享决定（容器/行级 scope）——域 tile「部分」态信号
/// （#6：零表扫推断，够用且不引入大表扫描）
bool _hasFinerScope(List<ShareScopeEntry> scopes, bool isOwner, String? myUid,
    String domain, String group) {
  return scopes.any((s) =>
      s.domain == domain &&
      s.level != kScopeLevelDomain &&
      s.group == group &&
      (isOwner || s.ownTo(myUid)));
}

/// 「已由组主共享」徽章（成员视角：他人 scope 的可视化——替代灰显勾选；
/// 用户三犯实锚 2026-09-26：B 勾记账单条后看到日程域「被自动勾选」，实为
/// A 的域级 scope 经同步到达，灰显+提示两次仍被误读，改徽章显式归属）
class _OwnerSharedChip extends StatelessWidget {
  const _OwnerSharedChip();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      label: l10n.shareTreeOwnerScoped,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: tightGap(), vertical: 1),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: context.tokens.textTertiary, width: 0.8),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.group_outlined,
              size: fontSizeTiny(), color: context.tokens.textTertiary),
          SizedBox(width: fineGap()),
          Text(l10n.shareTreeOwnerScoped,
              style: TextStyle(
                  fontSize: fontSizeTiny(),
                  color: context.tokens.textTertiary)),
        ]),
      ),
    );
  }
}

/// 只读信号（审查 B1 P3 余项）：区块根部提供、树内勾选点读取——免逐层
/// 传参（并避免构造/调用样板重复）；组主与读写成员 readOnly=false。
class _ShareReadOnly extends InheritedWidget {
  const _ShareReadOnly({required this.readOnly, required super.child});

  final bool readOnly;

  static bool of(BuildContext c) =>
      c.dependOnInheritedWidgetOfExactType<_ShareReadOnly>()?.readOnly ??
      false;

  @override
  bool updateShouldNotify(_ShareReadOnly old) => old.readOnly != readOnly;
}

class ShareTreeSection extends ConsumerWidget {
  const ShareTreeSection({super.key, required this.group, this.readOnly = false});

  final GroupInfo group;

  /// 只读成员（role=readonly）：整树可**查看**（谁共享了什么一目了然），
  /// 所有勾选/操作禁用；组主与读写成员不受影响。
  final bool readOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final scopes = ref
            .watch(groupScopesProvider(group.groupId))
            .valueOrNull ??
        const <ShareScopeEntry>[];
    final myUid = ref.watch(myUserIdProvider).valueOrNull;
    final isOwner = myUid != null && myUid == group.createdBy;
    // 审查 CR-B4-005：未同意健康单独门不显示健康共享域（不扩散未同意数据）
    final healthAllowed =
        ref.watch(healthConsentProvider).valueOrNull ?? false;

    return _ShareReadOnly(
      readOnly: readOnly,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: EdgeInsets.fromLTRB(sectionPadding(), blockGap(),
            sectionPadding(), fineGap()),
        child: Text(l10n.groupShareScope,
            style: TextStyle(
                fontWeight: FontWeight.w600,
                color: context.tokens.textTertiary)),
      ),
      if (readOnly)
        Padding(
          padding: EdgeInsets.fromLTRB(
              sectionPadding(), 0, sectionPadding(), fineGap()),
          child: Text(l10n.shareTreeReadOnlyHint,
              style: textCaption(context)),
        ),
      for (final d in const ['ledger', 'items', 'schedules', 'health', 'vault'])
        if (d != 'health' || healthAllowed)
          _DomainTile(
              domain: d,
              group: group,
              scopes: scopes,
              isOwner: isOwner,
              myUid: myUid),
      ]),
    );
  }
}

class _DomainTile extends ConsumerWidget {
  const _DomainTile({
    required this.domain,
    required this.group,
    required this.scopes,
    required this.isOwner,
    required this.myUid,
  });

  final String domain;
  final GroupInfo group;
  final List<ShareScopeEntry> scopes;
  final bool isOwner;
  final String? myUid;

  ShareTreeLogic get _logic =>
      ShareTreeLogic(scopes: scopes, isOwner: isOwner, myUid: myUid);

  /// 域级三态（2026-10-01 验收批 #6）：true=全域 scope；null=存在更细粒度
  /// 共享决定；false=无。「部分」态用 scope 推断（零表扫——域聚合全量
  /// 行扫描代价高，scope 存在性已足够表达「有更细共享」）。
  bool? get _domainValue => _logic.nodeCheckValue(
      scopeExists: _logic.domainScope(domain, group.groupId),
      ancestorCovered: false,
      anyDescendantEffective: _hasFinerScope(
          scopes, isOwner, myUid, domain, group.groupId));

  /// 成员视角：组主的域级 scope 已覆盖（徽章而非勾选）
  bool get _ownerShared =>
      _logic.othersCovered(domain, kScopeLevelDomain, group: group.groupId);

  /// vault 拍板⑨：无域级/容器级——顶层即单条列表，不渲染域勾选
  bool get _hasDomainLevel => domain != 'vault';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final label = switch (domain) {
      'ledger' => l10n.navLedger,
      'items' => l10n.navItems,
      'schedules' => l10n.navSchedule,
      'health' => l10n.navHealth,
      _ => l10n.navVault,
    };
    final icon = switch (domain) {
      'ledger' => Icons.menu_book_outlined,
      'items' => Icons.inventory_2_outlined,
      'schedules' => Icons.event_note_outlined,
      'health' => Icons.favorite_outline,
      _ => Icons.shield_outlined,
    };
      // Semantics(label)：域行独立语义锚——title 文本会并入页面合并 blob，
      // 自动化与屏幕阅读器都无法单独定位（2026-09-23 e2e-family 实锚）
      return Semantics(
        label: label,
        child: ExpansionTile(
        key: PageStorageKey('share-tree-$domain-${group.groupId}'),
        // Checkbox 走 leading、title=纯 Text——Row 包裹的文本不进语义树
        // （2026-09-23 e2e-family 实锚：前四域文本不可见/不可读，保险库 tile 正常）。
        // 成员视角（2026-09-26 三犯治本）：域级勾选权在组主——成员不渲染
        // 禁用勾选框（假可供性+「被自动勾选」误读源），组主已共享改显徽章
        leading: (_hasDomainLevel && isOwner)
            ? SizedBox(
                width: checkboxSize(),
                height: checkboxSize(),
                child: Checkbox(
                  tristate: true,
                  value: _domainValue,
                  // 三态点击意图：当前非全选（false/部分null）→共享全域；
                  // 已全选 → 取消。忽略 Material 三态循环值（意图派生）
                  onChanged: (_) => _toggleNode(context, ref, domain, group,
                      kScopeLevelDomain, null, null, _domainValue != true,
                      nodeLabel: label),
                ),
              )
            : Icon(icon, size: fontSizeTitle()),
        title: Row(children: [
          Flexible(
              child: Text(label,
                  maxLines: 1, overflow: TextOverflow.ellipsis)),
          if (_ownerShared) ...[
            SizedBox(width: fineGap()),
            _OwnerSharedChip(),
          ],
        ]),
      // 三轮 BugA2 澄清：成员视角的灰显已勾=组主共享（设计展示，防误读为
      //「自动勾选」）；仅非组主显示。
      // 2026-10-01 验收批 #1：说明文案放开 maxLines 全量换行——旧 maxLines:1
      // 把后半句截掉（真机实锚「…（全组」后面看不到），说明文字不许截断。
      subtitle: isOwner
          ? null
          : Text(l10n.shareTreeMemberHint,
              style: textCaption(context)),
      controlAffinity: ListTileControlAffinity.trailing,
      childrenPadding:
          EdgeInsets.only(left: sectionPadding(), right: fineGap()),
      children: [
        if (domain == 'ledger')
          _LedgerChildren(
              group: group, scopes: scopes, isOwner: isOwner, myUid: myUid)
        else if (domain == 'items')
          _ItemsChildren(
              group: group, scopes: scopes, isOwner: isOwner, myUid: myUid)
        else if (domain == 'health')
          _HealthChildren(
              group: group, scopes: scopes, isOwner: isOwner, myUid: myUid)
        else
          _FlatRows(
              table: domain == 'schedules' ? 'schedules' : 'vault_entries',
              domain: domain,
              group: group,
              scopes: scopes,
              isOwner: isOwner,
              myUid: myUid),
      ],
      ),
    );
  }
}

/// 记账：账本容器列表 → 展开单条流水
/// 2026-10-01 验收批重构：流水**一次扫描**按账本分组（喂容器三态+行列表，
/// 免每账本重复扫）；容器三态（#6）+ 已共享容器排前（#7，稳定保默认序）
class _LedgerChildren extends ConsumerWidget {
  const _LedgerChildren(
      {required this.group,
      required this.scopes,
      required this.isOwner,
      required this.myUid});

  final GroupInfo group;
  final List<ShareScopeEntry> scopes;
  final bool isOwner;
  final String? myUid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.watch(dbProvider);
    final logic =
        ShareTreeLogic(scopes: scopes, isOwner: isOwner, myUid: myUid);
    return FutureBuilder<List<({Map<String, Object?> book, bool? value, FlatRowsData data})>>(
      future: () async {
        final books = [
          for (final b in await db.rs.scan('books'))
            if (b['deleted'] != true) b  // 树与列表同一真相（#④）
        ];
        books.sort(((a, b) =>
            (a['created_at'] as String).compareTo(b['created_at'] as String)));
        final txns = [
          for (final t in await db.rs.scan('transactions'))
            if (t['deleted'] != true) t
        ];
        final domainOn = logic.domainScope('ledger', group.groupId);
        final entries = <({Map<String, Object?> book, bool? value, FlatRowsData data})>[];
        for (final b in books) {
          final bu = b['uuid'] as String;
          // 成员视角只列自己 owner 的账本（组主看全部）——但三态计算照做
          // （组主视角需要全部账本的数据）
          final rows = [
            for (final t in txns)
              if (t['book_uuid'] == bu) t
          ];
          final data = await _FlatRows.loadViews(db,
              logic: logic,
              table: 'transactions',
              domain: 'ledger',
              group: group.groupId,
              isOwner: isOwner,
              myUid: myUid,
              preScanned: rows,
              containerTable: 'books',
              containerRef: bu);
          final value = logic.nodeCheckValue(
              scopeExists:
                  logic.containerScope('ledger', 'books', bu, group.groupId),
              ancestorCovered: domainOn,
              anyDescendantEffective: data.anyEffective);
          entries.add((book: b, value: value, data: data));
        }
        // #7：已共享（全选或部分）容器在前，组内保持 created_at 默认序
        return ShareTreeLogic.sharedFirst(entries, (e) => e.value != false);
      }(),
      builder: (ctx, snap) {
        if (!snap.hasData) return const SizedBox.shrink();
        return Column(children: [
          for (final e in snap.data!)
            if (isOwner || _ownRow(e.book, myUid))
              _ContainerNode(
                nodeKey: 'book-${e.book['uuid']}',
                label: e.book['name'] as String? ?? '?',
                icon: Icons.book_outlined,
                // 域级覆盖中的容器禁用（越不过上级——先取消域级）
                enabled: (isOwner || _ownRow(e.book, myUid)) &&
                    !logic.domainScope('ledger', group.groupId),
                checkValue: e.value,
                othersCovered: logic.othersCovered('ledger',
                    kScopeLevelContainer,
                    table: 'books',
                    ref: e.book['uuid'] as String,
                    group: group.groupId),
                onToggle: (v) => _toggleNode(context, ref, 'ledger', group,
                    kScopeLevelContainer, 'books', e.book['uuid'] as String, v,
                    nodeLabel: e.book['name'] as String? ?? '?'),
                rows: _FlatRows(
                    table: 'transactions',
                    domain: 'ledger',
                    group: group,
                    scopes: scopes,
                    isOwner: isOwner,
                    myUid: myUid,
                    data: e.data),
              ),
        ]);
      },
    );
  }
}

/// 物品：分类子树容器列表 → 展开子树物品
/// 2026-10-01 验收批重构：物品**一次扫描**按子树分组（免每分类重复扫）；
/// 容器三态（#6）+ 已共享容器排前（#7）
class _ItemsChildren extends ConsumerWidget {
  const _ItemsChildren(
      {required this.group,
      required this.scopes,
      required this.isOwner,
      required this.myUid});

  final GroupInfo group;
  final List<ShareScopeEntry> scopes;
  final bool isOwner;
  final String? myUid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final db = ref.watch(dbProvider);
    final logic =
        ShareTreeLogic(scopes: scopes, isOwner: isOwner, myUid: myUid);
    return FutureBuilder<
        ({List<({Map<String, Object?> cat, bool? value, FlatRowsData data})> entries, String Function(Map<String, Object?>, String Function(String)) labelOf})>(
      future: () async {
        final cats = [
          for (final c in await db.rs.scan('item_categories'))
            if (c['deleted'] != true) c  // 树与列表同一真相（#④）
        ];
        cats.sort(((a, b) =>
            (a['created_at'] as String).compareTo(b['created_at'] as String)));
        // 同名跨 kind 消歧（2026-10-02 验收批）：实物/虚拟各有「其他」——
        // 平铺同名无法一眼区分；仅碰撞名加 kind 后缀，唯一名零噪音
        final nameKinds = <String, Set<String>>{};
        for (final c in cats) {
          final n = (c['name'] as String?) ?? '';
          final k = (c['kind'] as String?) ?? '';
          if (n.isNotEmpty && k.isNotEmpty) {
            nameKinds.putIfAbsent(n, () => {}).add(k);
          }
        }
        String labelOf(Map<String, Object?> c, String Function(String) kindLabel) {
          final n = (c['name'] as String?) ?? '?';
          final kinds = nameKinds[n];
          if (kinds == null || kinds.length <= 1) return n;
          final k = (c['kind'] as String?) ?? '';
          return '$n（${kindLabel(k)}）';
        }

        final items = await loadTreeRows(db, 'items');
        // 分类祖先链（子树归属判定——与行过滤同口径；M1-2：公共构造器）
        final chainOf = buildCategoryChain(cats);

        final domainOn = logic.domainScope('items', group.groupId);
        final entries =
            <({Map<String, Object?> cat, bool? value, FlatRowsData data})>[];
        for (final c in cats) {
          final cu = c['uuid'] as String;
          final rows = [
            for (final it in items)
              if (chainOf(it['category_uuid'] as String?).contains(cu)) it
          ];
          final data = await _FlatRows.loadViews(db,
              logic: logic,
              table: 'items',
              domain: 'items',
              group: group.groupId,
              isOwner: isOwner,
              myUid: myUid,
              preScanned: rows,
              containerTable: 'item_categories',
              containerRef: cu);
          final value = logic.nodeCheckValue(
              scopeExists: logic.containerScope(
                  'items', 'item_categories', cu, group.groupId),
              ancestorCovered: domainOn,
              anyDescendantEffective: data.anyEffective);
          entries.add((cat: c, value: value, data: data));
        }
        final sorted =
            ShareTreeLogic.sharedFirst(entries, (e) => e.value != false);
        return (entries: sorted, labelOf: labelOf);
      }(),
      builder: (ctx, snap) {
        if (!snap.hasData) return const SizedBox.shrink();
        String kindLabel(String k) => switch (k) {
              'physical' => l10n.kindPhysical,
              'virtual' => l10n.kindVirtual,
              _ => k, // 自定义 kind：kind 值即显示名
            };
        return Column(children: [
          // 反馈修3：成员视角只列自己 owner 的分类（组主看全部）
          for (final e in snap.data!.entries)
            if (isOwner || _ownRow(e.cat, myUid))
              _ContainerNode(
                nodeKey: 'cat-${e.cat['uuid']}',
                label: snap.data!.labelOf(e.cat, kindLabel),
                icon: Icons.category_outlined,
                enabled: (isOwner || _ownRow(e.cat, myUid)) &&
                    !logic.domainScope('items', group.groupId),
                checkValue: e.value,
                othersCovered: logic.othersCovered('items',
                    kScopeLevelContainer,
                    table: 'item_categories',
                    ref: e.cat['uuid'] as String,
                    group: group.groupId),
                onToggle: (v) => _toggleNode(context, ref, 'items', group,
                    kScopeLevelContainer, 'item_categories',
                    e.cat['uuid'] as String,
                    v, nodeLabel: e.cat['name'] as String? ?? '?'),
                rows: _FlatRows(
                    table: 'items',
                    domain: 'items',
                    group: group,
                    scopes: scopes,
                    isOwner: isOwner,
                    myUid: myUid,
                    data: e.data),
              ),
        ]);
      },
    );
  }
}

/// 健康：四类型容器 → 展开单条
/// 2026-10-01 验收批重构：容器三态（#6）+ 已共享类型排前（#7）
class _HealthChildren extends ConsumerWidget {
  const _HealthChildren(
      {required this.group,
      required this.scopes,
      required this.isOwner,
      required this.myUid});

  final GroupInfo group;
  final List<ShareScopeEntry> scopes;
  final bool isOwner;
  final String? myUid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final db = ref.watch(dbProvider);
    final logic =
        ShareTreeLogic(scopes: scopes, isOwner: isOwner, myUid: myUid);
    final types = [
      ('health_visits', l10n.healthTabVisits, Icons.local_hospital_outlined),
      ('health_metrics', l10n.healthTabMetrics, Icons.show_chart_outlined),
      ('health_medications', l10n.healthTabMeds, Icons.medication_outlined),
      ('health_exams', l10n.healthTabExams, Icons.assignment_outlined),
    ];
    return FutureBuilder<
        List<
          ({
            String table,
            String label,
            IconData icon,
            bool? value,
            FlatRowsData data
          })>>(
      future: () async {
        final domainOn = logic.domainScope('health', group.groupId);
        final entries = <({String table, String label, IconData icon, bool? value, FlatRowsData data})>[];
        for (final (table, label, icon) in types) {
          final data = await _FlatRows.loadViews(db,
              logic: logic,
              table: table,
              domain: 'health',
              group: group.groupId,
              isOwner: isOwner,
              myUid: myUid,
              containerTable: table);
          final value = logic.nodeCheckValue(
              scopeExists:
                  logic.containerScope('health', table, null, group.groupId),
              ancestorCovered: domainOn,
              anyDescendantEffective: data.anyEffective);
          entries.add((table: table, label: label, icon: icon, value: value, data: data));
        }
        return ShareTreeLogic.sharedFirst(entries, (e) => e.value != false);
      }(),
      builder: (ctx, snap) {
        if (!snap.hasData) return const SizedBox.shrink();
        return Column(children: [
          for (final e in snap.data!)
            _ContainerNode(
              nodeKey: 'htype-${e.table}',
              label: e.label,
              icon: e.icon,
              enabled: isOwner && !logic.domainScope('health', group.groupId),
              checkValue: e.value,
              othersCovered: logic.othersCovered('health',
                  kScopeLevelContainer,
                  table: e.table,
                  group: group.groupId),
              onToggle: (v) => _toggleNode(context, ref, 'health', group,
                  kScopeLevelContainer, e.table, null, v),
              rows: _FlatRows(
                  table: e.table,
                  domain: 'health',
                  group: group,
                  scopes: scopes,
                  isOwner: isOwner,
                  myUid: myUid,
                  data: e.data),
            ),
        ]);
      },
    );
  }
}

/// 容器节点：勾选行 + 可展开的单条列表
class _ContainerNode extends StatelessWidget {
  const _ContainerNode({
    required this.nodeKey,
    required this.label,
    required this.icon,
    required this.enabled,
    required this.checkValue,
    required this.othersCovered,
    required this.onToggle,
    required this.rows,
  });

  final String nodeKey;
  final String label;
  final IconData icon;
  final bool enabled;

  /// 三态勾选值（2026-10-01 验收批 #6）：true=全选（本级 scope 或域级
  /// 覆盖）｜null=部分后代有效共享｜false=无。由父级按「scope + 后代
  /// 实际共享态」统一评估（ShareTreeLogic.nodeCheckValue）。
  final bool? checkValue;

  /// 他人（组主）scope 已覆盖此容器（成员视角徽章；own 勾选之外的信息）
  final bool othersCovered;
  final ValueChanged<bool> onToggle;
  final Widget rows;

  @override
  Widget build(BuildContext context) {
    // Semantics(label)：容器行独立语义锚（同域 tile——合并 blob 实锚）
    return Semantics(
      label: label,
      child: Theme(
      // 去掉子层 ExpansionTile 分割线
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        key: PageStorageKey('node-$nodeKey'),
        dense: true,
        leading: SizedBox(
          width: checkboxSize(),
          height: checkboxSize(),
          child: Checkbox(
              tristate: true,
              value: checkValue,
              // 三态点击意图同域级：非全选→共享本级；全选→取消；
              // 只读成员（区块级信号）禁用
              onChanged: (enabled && !_ShareReadOnly.of(context))
                  ? (_) => onToggle(checkValue != true)
                  : null),
        ),
        title: Row(children: [
          Flexible(
              child: Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: fontSizeSm(),
                    fontWeight: FontWeight.w600, // 反馈修2：容器行加粗与单条行分层
                    color: enabled ? null : context.tokens.textTertiary))),
          if (othersCovered) ...[
            SizedBox(width: fineGap()),
            _OwnerSharedChip(),
          ],
        ]),
        controlAffinity: ListTileControlAffinity.trailing,
        childrenPadding: EdgeInsets.only(left: sectionPadding()),
        children: [rows],
      ),
      ),
    );
  }
}

/// 平表装载结果：行视图 + 「是否有有效共享行」（容器三态的部分态信号）
class FlatRowsData {
  const FlatRowsData({required this.views, required this.anyEffective});
  final List<ShareTreeRowView> views;
  final bool anyEffective;
}

/// 平表单条列表（流水/物品/日程/健康/保险库通用；上限 _kRowCap）。
/// 2026-10-01 验收批重构：
/// - 行勾选态=**有效共享**（stamp∨行scope∨祖先覆盖，#5）——域级共享后
///   新增行不再显示「未勾」；
/// - 祖先覆盖中的行**禁用**勾选（行级取消越不过域级——put 钩子会重新
///   入组；要缩小范围先取消上级）；
/// - 排序=已共享在前（#7，稳定排序保默认序），**截断在上限之前**——
///   共享行不会被 50 条上限挤出视野；
/// - 装载提为静态件（loadViews）：容器父级一次扫描同时喂「容器三态 +
///   行列表」，避免双扫描。
class _FlatRows extends ConsumerWidget {
  const _FlatRows({
    required this.table,
    required this.domain,
    required this.group,
    required this.scopes,
    required this.isOwner,
    required this.myUid,
    this.data,
  });

  final String table;
  final String domain;
  final GroupInfo group;
  final List<ShareScopeEntry> scopes;
  final bool isOwner;
  final String? myUid;

  /// 预载数据（容器父级已算好）；null=自载（平表域：日程/保险库）
  final FlatRowsData? data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final db = ref.watch(dbProvider);
    return FutureBuilder<FlatRowsData>(
      future: data == null
          ? _FlatRows.loadViews(db,
              logic: ShareTreeLogic(
                  scopes: scopes, isOwner: isOwner, myUid: myUid),
              table: table,
              domain: domain,
              group: group.groupId,
              isOwner: isOwner,
              myUid: myUid)
          : null,
      builder: (ctx, snap) {
        final rows = data?.views ?? snap.data?.views;
        if (rows == null) return const SizedBox.shrink();
        if (rows.isEmpty) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: fineGap()),
            child: Text(l10n.shareTreeEmpty,
                style: TextStyle(
                    fontSize: fontSizeXs(), color: ctx.tokens.textTertiary)),
          );
        }
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final r in rows)
            // 反馈修2+语义：ListTile（leading=Checkbox 与 title 分离——Checkbox
            // 与 Text 同 Row 时文本不进语义树，无障碍不可读；子级用
            // contentPadding 左缩进表达层级，容器行加粗对照）；
            // 外层 Semantics(label)=行独立语义锚（合并 blob 实锚）
            Semantics(
              label: r.title,
              child: ListTile(
              dense: true,
              visualDensity: VisualDensity.compact,
              contentPadding:
                  EdgeInsets.only(left: sectionPadding(), right: fineGap()),
              minLeadingWidth: checkboxSize(),
              leading: SizedBox(
                width: checkboxSize(),
                height: checkboxSize(),
                // 祖先覆盖中禁用（r.enabled 含该判定）——Tooltip 说明为何灰
                // （2026-10-01 验收后批：真机「为什么这个勾不动」实锚）
                child: Tooltip(
                  message: l10n.shareRowInheritedTooltip,
                  waitDuration: const Duration(milliseconds: 500),
                  child: Checkbox(
                    // 有效共享态（#5）：祖先覆盖（域/容器共享中）也显示已勾；
                    // 只读成员（区块级信号）禁用
                    value: r.effective,
                    onChanged: (r.enabled && !_ShareReadOnly.of(context))
                        ? (v) => _toggleNode(context, ref, domain, group,
                            kScopeLevelRow, table, r.uuid, v ?? false)
                        : null,
                  ),
                ),
              ),
              title: Text(r.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: fontSizeSm(),
                      color: (isOwner || r.mine)
                          ? context.tokens.textSecondary
                          : ctx.tokens.textTertiary)),
              ),
            ),
          if (rows.length >= _kRowCap)
            Padding(
              padding: EdgeInsets.only(top: fineGap()),
              child: Text(l10n.shareTreeRecentLimit,
                  style: TextStyle(
                      fontSize: fontSizeXs(), color: ctx.tokens.textTertiary)),
            ),
        ]);
      },
    );
  }

  /// 装载行视图（静态件：容器父级与自载共用）。
  /// [containerTable]/[containerRef]：行所属容器（ledger=账本、items=分类
  /// 子树根、health=表）——祖先覆盖判定用；平表域（日程=域级、保险库=无）传 null。
  /// [preScanned]：调用侧已扫描的行集（省重复扫描；null=内部扫描+过滤）。
  static Future<FlatRowsData> loadViews(AppDb db,
      {required ShareTreeLogic logic,
      required String table,
      required String domain,
      required String group,
      required bool isOwner,
      required String? myUid,
      String? filterBookUuid,
      String? filterCategoryUuid,
      String? containerTable,
      String? containerRef,
      List<Map<String, Object?>>? preScanned}) async {
    final rows = preScanned ?? await db.rs.scan(table);
    // 树与列表同一真相（2026-10-01 事故治本④）：已软删行不进树——旧版
    // 裸 scan 把删除行照常列出，掩盖了数据消失事故（真机实锚：物品列表
    // 已空、共享树仍显示裤子上衣）
    final filtered0 = [
      for (final r in rows)
        if (r['deleted'] != true) r
    ];
    final rowsIn = filtered0;
    final filtered = <Map<String, Object?>>[];
    if (table == 'transactions' && filterBookUuid != null) {
      for (final r in rowsIn) {
        if (r['book_uuid'] == filterBookUuid) filtered.add(r);
      }
    } else if (table == 'items' && filterCategoryUuid != null) {
      // 子树语义：分类祖先链含该容器分类即属于子树（M1-2：公共构造器）
      final cats = await db.rs.scan('item_categories');
      final chainOf = buildCategoryChain(cats);

      for (final r in rowsIn) {
        if (chainOf(r['category_uuid'] as String?)
            .contains(filterCategoryUuid)) {
          filtered.add(r);
        }
      }
    } else {
      filtered.addAll(rowsIn);
    }
    // 反馈修3：成员视角单条列表同样只看自己 owner 的行（组主看全部）
    final visible = isOwner
        ? filtered
        : filtered.where((r) => _ownRow(r, myUid)).toList();
    final anc = logic.ancestorCovered(domain, group,
        containerTable: containerTable, containerRef: containerRef);
    final views = <ShareTreeRowView>[];
    for (final r in visible) {
      final uuid = r['uuid'] as String;
      final mine = _ownRow(r, myUid);
      final effective = logic.rowEffective(
          domain: domain,
          table: table,
          rowUuid: uuid,
          stampCsv: r['group_id'] as String?,
          group: group,
          ancestorCovered: anc);
      views.add(ShareTreeRowView(
        uuid: uuid,
        title: _titleOf(r, table),
        mine: mine,
        effective: effective,
        // 祖先覆盖中禁用（越不过上级）；操作权=组主任意/成员仅自有（§9）
        enabled: (isOwner || mine) && !anc,
        updated: r['updated_at'] as String? ?? '',
      ));
    }
    // 默认序：updated_at 倒序（近变更在前）
    views.sort(
        (a, b) => b.updated.compareTo(a.updated));
    // #7：已共享在前（稳定排序）——在截断前排序，共享行不被上限挤出
    final ordered = ShareTreeLogic.sharedFirst(views, (v) => v.effective);
    final top = ordered.take(_kRowCap).toList();
    return FlatRowsData(views: top, anyEffective: views.any((v) => v.effective));
  }

  static String _titleOf(Map<String, Object?> r, String table) {
    switch (table) {
      case 'transactions':
        final date = (r['occurred_at'] as String? ?? '');
        final note = r['note'] as String?;
        final d = date.length >= 10 ? date.substring(0, 10) : date;
        return note == null || note.isEmpty ? d : '$d $note';
      case 'items':
        return r['name'] as String? ?? '?';
      case 'schedules':
        return r['title'] as String? ?? '?';
      case 'health_visits':
        return '${r['date'] ?? ''} ${r['hospital'] ?? ''}'.trim();
      case 'health_metrics':
        return '${r['date'] ?? ''} ${r['kind'] ?? ''}'.trim();
      case 'health_medications':
        return r['name'] as String? ?? '?';
      case 'health_exams':
        return '${r['date'] ?? ''} ${r['kind'] ?? ''}'.trim();
      case 'vault_entries':
        return r['title'] as String? ?? '?';
      default:
        return r['uuid'] as String;
    }
  }
}

class ShareTreeRowView {
  const ShareTreeRowView({
    required this.uuid,
    required this.title,
    required this.mine,
    required this.effective,
    required this.enabled,
    required this.updated,
  });

  final String uuid;
  final String title;
  final bool mine;

  /// 有效共享（#5）：stamp ∨ 行级 scope ∨ 祖先覆盖
  final bool effective;

  /// 可操作（组主/自有）且**未被祖先覆盖**（#5 交互规则）
  final bool enabled;

  /// 默认排序键（updated_at）
  final String updated;
}

/// 勾选写在途守卫（审查 B1 P3）：确认弹层/写路径在途期间忽略重复触发——
/// 旧实现无防抖，快速连点可对同一节点交错发起 share/unshare（后发为准，
/// UI 态与服务态可能翻覆）。写操作毫秒级，忽略重叠触发即可。
bool _toggleNodeBusy = false;

/// 统一勾选动作：true=shareNode / false=unshareNode（仅移出本组）；
/// 完成后 invalidate groupScopes；失败 toast。
/// 二轮 Bug3 治本：**域级/容器级（批量操作）先确认**——checkbox 无确认一勾
/// 即全表打标，展开域时极易误触（用户实锚「四域全被勾选」）。
Future<void> _toggleNode(BuildContext context, WidgetRef ref, String domain,
    GroupInfo group, String level, String? table, String? nodeRef, bool on,
    {String? nodeLabel}) async {
  if (_toggleNodeBusy) return;
  _toggleNodeBusy = true;
  try {
    final l10n = AppLocalizations.of(context)!;
    if (level != kScopeLevelRow) {
      final name = nodeLabel ?? domain;
      final ok = await confirmDangerous(context,
          title: on ? l10n.shareScopeBulkOnTitle(name) : l10n.shareScopeBulkOffTitle(name),
          message: on
              ? l10n.shareScopeBulkOnConfirm
              : l10n.shareScopeBulkOffConfirm,
          confirmLabel: on
              ? l10n.shareScopeBulkOnTitle(name)
              : l10n.shareScopeBulkOffTitle(name));
      if (!ok || !context.mounted) return;
    }
    try {
      final svc = ref.read(groupSharingServiceProvider);
      if (on) {
        await svc.shareNode(
            domain: domain, level: level, table: table, ref: nodeRef, group: group.groupId);
      } else {
        await svc.unshareNode(
            domain: domain, level: level, table: table, ref: nodeRef, group: group.groupId);
      }
      ref.invalidate(groupScopesProvider(group.groupId));
    } catch (e) {
      // 审查 B1 P3：统一 l10n 出口（组共享冲突码等不再裸中文）
      if (context.mounted) {
        showAppSnackBar(context, message: errorMessageOf(l10n, e), isError: true);
      }
    }
  } finally {
    _toggleNodeBusy = false;
  }
}
