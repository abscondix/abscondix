/// 全局检索/命令面板（交互重设计 P0：
/// 检索 + 十个动作命令先行，AI 入口后置）。
///
/// - 入口：桌面 Ctrl+K / rail 顶部搜索钮；窄屏 shell 浮动搜索钮
/// - 动作命令：六 tab 直跳 + 管理四个高频子区（v1 全导航型，零副作用）
/// - 记录检索：跨域 records 单表 scan，候选文本子串匹配（本地明文检索，
///   结果不出设备）。审查 CR-B8-002：**保险库不参与检索**——其会话锁是页内
///   门（进页输主口令），检索面包含 vault_entries 会在未解锁时读出站点/账号/
///   备注，绕过该门；健康四表按单独同意门（CR-B4-005）由 [includeHealth] 过滤。
library;

import 'dart:async' show Timer;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/config.dart';
import '../../data/app_db.dart';
import '../../l10n/app_localizations.dart';

import '../../core/ui.dart' show AppListTile, showKeyboardSafeDialog;

/// 域路由表（检索命中的记录 → 所属 tab）
const _kTableTabs = {
  'transactions': 'ledger',
  'books': 'ledger',
  'categories': 'ledger',
  'accounts': 'accounts',
  'items': 'items',
  'item_events': 'items',
  'item_categories': 'items',
  'schedules': 'schedule',
  'health_visits': 'health',
  'health_metrics': 'health',
  'health_medications': 'health',
  'health_exams': 'health',
};

/// 健康四表（单独同意域；未同意不参与检索——CR-B4-005）
const _kHealthTables = {
  'health_visits',
  'health_metrics',
  'health_medications',
  'health_exams',
};

class CmdRecordHit {
  const CmdRecordHit(
    this.table,
    this.tab,
    this.title,
    this.subtitle,
    this.uuid,
  );
  final String table;
  final String tab;
  final String title;
  final String subtitle;
  final String uuid;
}

/// 跨域记录检索（大小写不敏感子串；每表限 [perTable] 条命中）。
/// [includeHealth]：健康单独同意门（CR-B4-005）——未同意跳过四表。
Future<List<CmdRecordHit>> searchRecords(
  AppDb db,
  String query, {
  int perTable = 5,
  bool includeHealth = false,
}) async {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return const [];
  final out = <CmdRecordHit>[];
  outer:
  for (final e in _kTableTabs.entries) {
    if (!includeHealth && _kHealthTables.contains(e.key)) continue;
    var n = 0;
    for (final j in await db.rs.scan(e.key)) {
      if (j['deleted'] == true) continue;
      final blob = [
        j['note'],
        j['name'],
        j['title'],
        j['org'],
        j['diagnosis'],
        j['site'],
        j['username'],
        j['value'],
        j['type'],
        j['kind'],
        j['location_room'],
        j['location_spot'],
        j['model'],
        j['brand'],
      ].whereType<String>().join(' ').toLowerCase();
      if (!blob.contains(q)) continue;
      // title 链（P2b：交易无 name/title/org——note 进 title 链，避免落到表名）
      final title =
          (j['name'] ??
                  j['title'] ??
                  j['org'] ??
                  j['site'] ??
                  j['type'] ??
                  j['username'] ??
                  j['note'] ??
                  e.key)
              as String;
      final sub = (j['note'] ?? j['diagnosis'] ?? j['model'] ?? '') as String;
      out.add(
        CmdRecordHit(e.key, e.value, title, sub, (j['uuid'] ?? '') as String),
      );
      if (out.length >= 30) break outer; // CR-B8-017：全局恰好封顶 30
      if (++n >= perTable) break;
    }
  }
  return out;
}

/// 支持直开详情的表（P2b 跨域 UI 级跳转，拍板⑤：不动数据模型，仅呈现层直达）
const kOpenableTables = {'transactions', 'items', 'schedules', 'health_visits'};

/// 动作命令（v1 全导航型；[onJumpTab] 传 tab id）
List<(String, String, IconData)> paletteActions(
  AppLocalizations l10n,
  String query,
) {
  final all = <(String, String, IconData)>[
    (l10n.navLedger, 'ledger', Icons.receipt_long_outlined),
    (l10n.navDashboard, 'dashboard', Icons.dashboard_outlined),
    (l10n.navItems, 'items', Icons.inventory_2_outlined),
    (l10n.navSchedule, 'schedule', Icons.event_outlined),
    (l10n.navHealth, 'health', Icons.favorite_border),
    (l10n.navManage, 'manage', Icons.settings_outlined),
    (l10n.cmdGoPrivacy, 'privacy', Icons.shield_outlined),
    (l10n.cmdGoSovereignty, 'sovereignty', Icons.swap_horiz),
    (l10n.cmdGoCategory, 'category', Icons.category_outlined),
  ];
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return all;
  return all.where((a) => a.$1.toLowerCase().contains(q)).toList();
}

/// 打开命令面板（shell 层调用；[onJumpTab] 切 tab / 管理子区；
/// [onOpenRecord] 非空时四主域记录命中直开详情——P2b 跨域 UI 级跳转）。
/// [healthAllowed]：健康单独同意态（CR-B4-005）——由 shell 解析后传入。
Future<void> showCommandPalette(
  BuildContext context, {
  required AppDb db,
  required void Function(String tab) onJumpTab,
  void Function(String table, String uuid)? onOpenRecord,
  bool healthAllowed = false,
}) async {
  await showKeyboardSafeDialog<void>(
    context: context,
    barrierColor: Colors.black54,
    builder: (dctx) => Dialog(
      alignment: Alignment.topCenter,
      // 两侧留白随屏宽自适应（2026-09-18 窄屏适配：宽屏 120 不变，窄屏收缩）
      insetPadding: EdgeInsets.symmetric(
        horizontal: paletteSideMarginOf(MediaQuery.sizeOf(dctx).width),
        vertical: dialogPaletteTopMargin(),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: dialogPaletteMaxHeight()),
        child: _PaletteBody(
          db: db,
          onJumpTab: onJumpTab,
          onOpenRecord: onOpenRecord,
          healthAllowed: healthAllowed,
        ),
      ),
    ),
  );
}

class _PaletteBody extends StatefulWidget {
  const _PaletteBody({
    required this.db,
    required this.onJumpTab,
    this.onOpenRecord,
    this.healthAllowed = false,
  });

  final AppDb db;
  final void Function(String tab) onJumpTab;
  final void Function(String table, String uuid)? onOpenRecord;
  final bool healthAllowed;

  @override
  State<_PaletteBody> createState() => _PaletteBodyState();
}

class _PaletteBodyState extends State<_PaletteBody> {
  final _ctrl = TextEditingController();
  List<CmdRecordHit> _records = const [];
  List<(String, String, IconData)> _actions = const [];
  bool _searching = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(_onQuery);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _actions = paletteActions(AppLocalizations.of(context)!, _ctrl.text);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _onQuery() async {
    final l10n = AppLocalizations.of(context)!;
    final text = _ctrl.text;
    setState(() {
      _actions = paletteActions(l10n, text);
      _searching = text.trim().isNotEmpty;
    });
    // 审查 CR-B8-005：防抖——旧实现每次键入对全表 scan（数据增长后卡顿）；
    // 结果仍为本地内存子串匹配，只是合并连续键入为一次扫描
    _debounce?.cancel();
    _debounce = Timer(paletteSearchDebounce(), () async {
      final hits = await searchRecords(
        widget.db,
        text,
        includeHealth: widget.healthAllowed,
      );
      if (mounted && _ctrl.text == text) {
        setState(() => _records = hits);
      }
    });
  }

  void _go(String tab) {
    Navigator.of(context).pop();
    widget.onJumpTab(tab);
  }

  void _openRecord(CmdRecordHit r) {
    Navigator.of(context).pop();
    final opener = widget.onOpenRecord;
    if (opener != null && kOpenableTables.contains(r.table)) {
      opener(r.table, r.uuid);
    } else {
      widget.onJumpTab(r.tab);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.all(fineGap()),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            key: const ValueKey('cmd-palette-input'),
            controller: _ctrl,
            autofocus: true,
            decoration: InputDecoration(
              hintText: l10n.cmdPaletteHint,
              prefixIcon: const Icon(Icons.search),
              isDense: true,
              border: const OutlineInputBorder(),
            ),
            onSubmitted: (_) {
              if (_actions.isNotEmpty) {
                _go(_actions.first.$2);
              } else if (_records.isNotEmpty) {
                _go(_records.first.tab);
              }
            },
          ),
          SizedBox(height: fineGap()),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                if (_actions.isNotEmpty) ...[
                  Padding(
                    padding: EdgeInsets.all(fineGap()),
                    child: Text(
                      l10n.cmdActionsHeader,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ),
                  for (final a in _actions.take(6))
                    AppListTile(
                      icon: a.$3,
                      title: a.$1,
                      iconSize: fontSizeTitle(),
                      titleMaxLines: 1,
                      dense: true,
                      onTap: () => _go(a.$2),
                    ),
                ],
                if (_records.isNotEmpty) ...[
                  Padding(
                    padding: EdgeInsets.all(fineGap()),
                    child: Text(
                      l10n.cmdRecordsHeader,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ),
                  for (final r in _records.take(12))
                    AppListTile(
                      icon: Icons.data_object_outlined,
                      title: r.title,
                      iconSize: fontSizeTitle(),
                      titleMaxLines: 1,
                      titleOverflow: TextOverflow.ellipsis,
                      dense: true,
                      subtitle: r.subtitle.isEmpty
                          ? null
                          : Text(
                              r.subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                      trailing: Text(
                        r.table,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      onTap: () => _openRecord(r),
                    ),
                ],
                if (!_searching && _actions.isEmpty)
                  Padding(
                    padding: EdgeInsets.all(sectionPadding()),
                    child: Text(
                      l10n.cmdNoResult,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Ctrl+K 快捷键挂载（shell 顶层包一层）
class PaletteShortcut extends StatelessWidget {
  const PaletteShortcut({super.key, required this.onOpen, required this.child});

  final VoidCallback onOpen;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Shortcuts(
      shortcuts: {
        SingleActivator(LogicalKeyboardKey.keyK, control: true):
            const _OpenPaletteIntent(),
        SingleActivator(LogicalKeyboardKey.keyK, meta: true):
            const _OpenPaletteIntent(),
      },
      child: Actions(
        actions: {
          _OpenPaletteIntent: CallbackAction<_OpenPaletteIntent>(
            onInvoke: (_) {
              onOpen();
              return null;
            },
          ),
        },
        child: Focus(autofocus: true, child: child),
      ),
    );
  }
}

class _OpenPaletteIntent extends Intent {
  const _OpenPaletteIntent();
}
