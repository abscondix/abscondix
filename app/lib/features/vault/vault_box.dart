/// 保险箱收纳（批B 2026-10-25：保险箱=收纳容器——+ 号从物品域各格选
/// **已存条目**挪入（vault_members 登记表），原位置隐藏；移出还原。
/// 解锁门沿用 VaultSection（E2EE 态）；本文件=箱内列表 + 挪入选择器
/// + 在箱集合 provider（各列表过滤共用）。
/// 应急包为 server 侧数据（共享语义）——v1 不纳入，联动方案 backlog。
library;

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/ui.dart'
    show EmptyState, RecordCard, showDtSheet, FormCloseGuard;
import '../../data/entities.dart' show ItemEntry;
import '../../data/note_dao.dart' show NoteEntry;
import '../../data/place_fav_dao.dart' show PlaceFav;
import '../../data/vault_dao.dart' show VaultEntry;
import '../../data/vault_member_dao.dart' show VaultMember;
import '../../l10n/app_localizations.dart';
import '../items/item_form.dart' show showItemFormDialog;
import '../items/photo_service.dart' show PhotoService;
import '../items/photo_store.dart' show parsePhotoMeta;
import '../notes/note_form.dart' show showNoteFormDialog;
import '../items/pages/album_page.dart'
    show AlbumEntry, albumProvider, openAlbumEntry;
import '../items/pages/data_page.dart' show notesProvider;
import '../items/pages/place_fav_section.dart' show placeFavsProvider, showPlaceFavForm;
import '../items/providers.dart' show itemsProvider, photoServiceProvider;
import '../ledger/providers.dart' show dbProvider;
import '../vault/vault_page.dart' show vaultEntriesProvider, vaultTypeIcon, showVaultEntryDialog;

/// 解锁状态 provider 化（批B2：冷启动锁定态密文行 fail-closed→
/// inVaultProvider 发空集→原格不过滤=重启后双显实锚；解锁需可通知
/// 集合流重订阅——锁门回调解锁时置 true）
final vaultUnlockedProvider = StateProvider<bool>((ref) => false);

/// 在箱集合（各列表过滤共用：命中 (table, uuid) 即隐藏）。
/// watch 解锁标志——解锁→重订阅→密文可读→集合正确（双显修复）。
final inVaultProvider = StreamProvider<Set<(String, String)>>((ref) {
  ref.watch(vaultUnlockedProvider);
  return ref.watch(dbProvider).vaultMemberDao.watchInVault();
});

/// 箱内登记全量（保险箱列表）
final vaultBoxMembersProvider = StreamProvider<List<VaultMember>>(
    (ref) => ref.watch(dbProvider).vaultMemberDao.watchAll());

/// 表→显示名（保险箱行副文与选择器分组头共用）
String vaultBoxTableLabel(AppLocalizations l10n, String table) =>
    switch (table) {
      'items' => l10n.navItems,
      'vault_entries' => l10n.itemsSegVaultPlain,
      'place_favs' => l10n.dataCatPlace,
      'notes' => l10n.noteTitle,
      _ => l10n.albumTitle,
    };

/// 来源表名（登记口径）
const kVaultBoxTables = [
  'items', 'album_photos', 'vault_entries', 'place_favs', 'notes',
];

/// 表→行标题（保险箱行与选择器共用；读源行按字段映射）
(String, IconData) vaultBoxRowLabel(
    BuildContext context, String table, Map<String, Object?> row) {
  final l10n = AppLocalizations.of(context)!;
  switch (table) {
    case 'items':
      return (row['name'] as String? ?? '—', Icons.inventory_2_outlined);
    case 'vault_entries':
      return (row['site'] as String? ?? '—', vaultTypeIcon(row['entry_type'] as String? ?? 'password'));
    case 'place_favs':
      return (row['name'] as String? ?? '—', Icons.place_outlined);
    case 'notes':
      final n = NoteEntry.fromWire(row);
      return (n.displayTitle, Icons.sticky_note_2_outlined);
    case 'album_photos':
    default:
      // 类型判定走 fromRow 统一件（2026-10-26 修 bug：原读行顶层 kind
      // 恒 null——kind 实存 photo_meta JSON 内，视频/文件条目分类词恒显
      // 「照片」）；损坏行回退「照片」。
      final a = AlbumEntry.fromRow(row);
      final kind = a == null
          ? 'photo'
          : (a.isVideo ? 'video' : (a.isFile ? 'file' : 'photo'));
      final cat = switch (kind) {
        'video' => l10n.dataCatVideo,
        'file' => l10n.dataCatFile,
        _ => l10n.dataCatPhoto,
      };
      final note = a?.displayName ?? '';
      final d = (row['created_at'] as String? ?? '').substring(0, 10);
      return (note.isEmpty ? '$cat · $d' : note, _albumKindIcon(kind));
  }
}

IconData _albumKindIcon(String kind) => switch (kind) {
      'video' => Icons.videocam_outlined,
      'file' => Icons.attach_file,
      _ => Icons.photo_outlined,
    };

/// 保险箱列表体（VaultSection 解锁后的 body——批B 收纳化改造；
/// 批B2：行点击=按来源打开对应编辑弹窗（编辑/查看/删除动作全保留——
/// 移出按钮保留在尾部；items 带图显示首图缩略图）
class VaultBoxBody extends ConsumerWidget {
  const VaultBoxBody({super.key});

  /// 行点击→来源编辑弹窗（原格动作面：编辑/删除都在表单内）
  void _openEditor(BuildContext context, WidgetRef ref, String table,
      Map<String, Object?> row) {
    switch (table) {
      case 'items':
        showItemFormDialog(context, existing: ItemEntry.fromWire(row));
      case 'vault_entries':
        showVaultEntryDialog(context, existing: VaultEntry.fromWire(row));
      case 'place_favs':
        showPlaceFavForm(context, ref, existing: PlaceFav.fromWire(row));
      case 'notes':
        showNoteFormDialog(context, ref, entry: NoteEntry.fromWire(row));
      case 'album_photos':
        // 媒体统一打开链（2026-10-26 批：照片=全屏缩放页、视频/文件=
        // 系统查看器——与资料格同款）；photoMeta 损坏行（fromRow=null）
        // 不动作。
        final a = AlbumEntry.fromRow(row);
        if (a != null) openAlbumEntry(context, ref, a);
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final members = ref.watch(vaultBoxMembersProvider).valueOrNull;
    final db = ref.read(dbProvider);

    if (members == null) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2));
    }
    if (members.isEmpty) {
      return EmptyState(
        icon: Icons.lock_clock_outlined,
        message: l10n.vaultBoxEmpty,
      );
    }
    final photoSvc = ref.read(photoServiceProvider);
    return ListView.builder(
      padding: EdgeInsets.only(bottom: listBottomPadding()),
      itemCount: members.length,
      itemBuilder: (_, i) {
        final m = members[i];
        return FutureBuilder<Map<String, Object?>?>(
          future: db.rs.byUuid(m.table, m.targetUuid),
          builder: (_, snap) {
            final row = snap.data;
            final (title, icon) = row != null
                ? vaultBoxRowLabel(context, m.table, row)
                : ('…', Icons.help_outline);
            return Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: sectionPadding(), vertical: tightGap() / 2),
              child: RecordCard(
                child: ListTile(
                  leading: _leading(
                      context, photoSvc, m.table, row, icon),
                  title: Text(title,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(
                      '${vaultBoxTableLabel(l10n, m.table)} · ${m.createdAt.substring(0, 10)}'),
                  onTap: row == null
                      ? null
                      : () => _openEditor(context, ref, m.table, row),
                  trailing: IconButton(
                    tooltip: l10n.vaultBoxMoveOut,
                    icon: const Icon(Icons.move_up_outlined),
                    onPressed: () =>
                        ref.read(dbProvider).vaultMemberDao.moveOut(m.uuid),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// leading：items 带图=首图缩略图；album 照片（非视频/文件）=本体缩略
  /// 图（2026-10-26 验收批：收纳后仅剩类型图标，与 items 观感不一致）；
  /// 其他=类型图标
  Widget _leading(BuildContext context, PhotoService svc, String table,
      Map<String, Object?>? row, IconData fallbackIcon) {
    final photos = row?['photo_meta'] as String?;
    if (table == 'items' && photos != null && photos.isNotEmpty) {
      final metas = parsePhotoMeta(photos);
      if (metas.isNotEmpty) {
        return _thumb(svc.read(metas.first), fallbackIcon);
      }
    }
    if (table == 'album_photos') {
      final a = row == null ? null : AlbumEntry.fromRow(row);
      if (a != null && !a.isVideo && !a.isFile) {
        return _thumb(svc.read(a.photo), fallbackIcon);
      }
    }
    return Icon(fallbackIcon);
  }

  /// 缩略格统一件（items/album 共用——消两份同构 FutureBuilder）
  Widget _thumb(Future<Uint8List?> future, IconData fallbackIcon) {
    return FutureBuilder<Uint8List?>(
      future: future,
      builder: (_, s) => s.data != null
          ? ClipRRect(
              borderRadius: BorderRadius.circular(radiusCard()),
              child: Image.memory(s.data!,
                  width: thumbSizeList(),
                  height: thumbSizeList(),
                  fit: BoxFit.cover))
          : Icon(fallbackIcon),
    );
  }
}

/// 挪入选择器（保险箱格 FAB/空态入口）：物品域各格已存条目分组列表，
/// 点选即挪入（原位置隐藏）；已在箱的不列。
Future<void> showVaultPickSheet(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;
  final db = ref.read(dbProvider);
  final inVault = ref.read(inVaultProvider).valueOrNull ?? const <(String, String)>{};

  // 各源并行读（未在箱的）——provider 直读（items 走 itemsProvider 同源）
  final items = await ref.read(itemsProvider.future);
  final albums = await ref.read(albumProvider.future);
  final vault = await ref.read(vaultEntriesProvider.future);
  final places = await ref.read(placeFavsProvider.future);
  final notes = await ref.read(notesProvider.future);
  if (!context.mounted) return;

  // 分组（沿用资料分类序同源——kDataCatIds 驱动的资料观感一致）
  final groups = <(String, String, List<({String uuid, String title, IconData icon})>)>[
    for (final t in kVaultBoxTables)
      (
        t,
        vaultBoxTableLabel(l10n, t),
        [
          for (final e in _entriesOf(t,
              l10n: l10n,
              items: items, albums: albums, vault: vault, places: places, notes: notes))
            if (!inVault.contains((t, e.uuid)))
              (uuid: e.uuid, title: e.title, icon: e.icon),
        ],
      ),
  ];

  //（2026-11-12 全屏铺开批⑦：挑选列表全屏——无保存钮即选即存，
  // guard 空挂=直关；标题用壳 AppBar，内容首行标题去掉）
  await showDtSheet<void>(
    context: context,
    fullscreen: true,
    fullscreenTitle: l10n.vaultBoxPickTitle,
    onWillClose: FormCloseGuard().intercept,
    builder: (sctx) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (t, label, list) in groups) ...[
              if (list.isNotEmpty)
                Padding(
                  padding: EdgeInsets.fromLTRB(sectionPadding(), rowGap(),
                      fineGap(), fineGap()),
                  child: Text('$label（${list.length}）',
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: fontSizeMd())),
                ),
              for (final e in list)
                ListTile(
                  leading: Icon(e.icon),
                  title: Text(e.title,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  onTap: () async {
                    await db.vaultMemberDao
                        .moveIn(table: t, targetUuid: e.uuid);
                    if (sctx.mounted) Navigator.pop(sctx);
                  },
                ),
            ],
            SizedBox(height: blockGap()),
          ],
        ),
      ),
    ),
  );
}

/// 各源条目统一视图（title/icon）
List<({String uuid, String title, IconData icon})> _entriesOf(
  String table, {
  required AppLocalizations l10n,
  required List<dynamic> items,
  required List<AlbumEntry> albums,
  required List<VaultEntry> vault,
  required List<dynamic> places,
  required List<NoteEntry> notes,
}) {
  switch (table) {
    case 'items':
      return [
        for (final e in items)
          (uuid: e.uuid as String,
           title: e.name as String,
           icon: Icons.inventory_2_outlined),
      ];
    case 'vault_entries':
      return [
        for (final e in vault)
          (uuid: e.uuid, title: e.site, icon: vaultTypeIcon(e.entryType)),
      ];
    case 'place_favs':
      return [
        for (final e in places)
          (uuid: e.uuid as String,
           title: e.name as String,
           icon: Icons.place_outlined),
      ];
    case 'notes':
      return [
        for (final n in notes)
          (uuid: n.uuid, title: n.displayTitle, icon: Icons.sticky_note_2_outlined),
      ];
    case 'album_photos':
    default:
      return [
        for (final a in albums)
          (uuid: a.uuid,
           title: a.displayName != null
               ? a.displayName!
               : '${a.isVideo ? l10n.dataCatVideo : (a.isFile ? l10n.dataCatFile : l10n.dataCatPhoto)} · ${a.monthKey}',
           icon: _albumKindIcon(a.isVideo
               ? 'video'
               : (a.isFile ? 'file' : 'photo'))),
      ];
  }
}
