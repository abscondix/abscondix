/// 资料页（2026-10-25 资料域聚合批A2）：原「珍藏」格升级为**资料域聚合
/// 视图**——照片/视频/录音/文件（album_photos）+ 保险库六类（vault_entries，
/// 明示默认无锁、加锁=挪入保险箱）+ 地点（place_favs，原地点格并入）+
/// 速记（notes）。
/// - 分类段显示（空类不渲染）；类序默认值+「编辑分类顺序」
///   （复用 showDomainLayoutEditor，domain='data_cats'——显隐+排序）
/// - 各类型详情/编辑复用现有件（vault 编辑弹层/地点表单/速记弹窗）
/// - 添加入口：段头「+」（多类型域 FAB 只派速记——四轮律单类型语义在
///   多类型域的现实例外，项目决策 2026-10-25）
library;

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config.dart';
import '../../../core/theme.dart';
import '../../../core/ui.dart' show RecordCard, showDtSheet;
import '../../../core/domain_layout.dart' show applyTabs, readDomainLayout;
import '../../../data/note_dao.dart' show NoteEntry;
import '../../../data/vault_dao.dart' show VaultEntry;
import '../../../data/place_fav_dao.dart' show PlaceFav;
import '../../../l10n/app_localizations.dart';
import '../../ledger/providers.dart' show dbProvider;
import '../../vault/vault_box.dart' show inVaultProvider;
import '../../vault/vault_page.dart'
    show vaultEntriesProvider, vaultTypeIcon, showVaultEntryDialog;
import '../providers.dart' show photoServiceProvider;
import '../pages/album_page.dart'
    show AlbumEntry, albumProvider, addAlbumPhoto, openAlbumEntry;
import '../pages/place_fav_section.dart'
    show placeFavsProvider, showPlaceFavForm;
import '../../manage/domain_layout_editor.dart'
    show domainLayoutProvider;

/// 速记流（资料域四数据源之一）
final notesProvider = StreamProvider<List<NoteEntry>>(
    (ref) => ref.watch(dbProvider).noteDao.watchAll());

/// 分类 id 与默认序（类序编辑器 domain='data_cats'；空类不渲染段）。
/// 批A4 项目决策：**地点默认第一**；速记批A3 拆独立格（不在分类内）；
/// 批B 保险箱收纳化后 vault 六类默认改「挪入保险箱才隐藏」语义。
const kDataCatIds = [
  'place',
  'photo', 'video', 'audio', 'file',
  'password', 'id_card', 'totp', 'bank_card', 'ssh_key', 'passkey',
];

/// 分类显示名（资料页段头+分类顺序编辑器共用）
String dataCatLabelOf(String id, AppLocalizations l10n) => switch (id) {
      'photo' => l10n.dataCatPhoto,
      'video' => l10n.dataCatVideo,
      'audio' => l10n.dataCatAudio,
      'file' => l10n.dataCatFile,
      'password' => l10n.vltTypePassword,
      'id_card' => l10n.vltTypeIdCard,
      'totp' => l10n.vltTypeTotp,
      'bank_card' => l10n.vltTypeBankCard,
      'ssh_key' => l10n.vltTypeSshKey,
      'passkey' => l10n.vltTypePasskey,
      'place' => l10n.dataCatPlace,
      _ => id,
    };

/// 资料格 FAB 的一级类型选择（批A4：vault 六型展开一级直选——二级菜单
/// 项目决策撤；11 项**顺序跟「资料分类顺序」设置走**（domain='data_cats'
/// 布局复用——默认序=类序默认）。
Future<void> showDataAddPicker(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;
  final db = ref.read(dbProvider);
  final layout = await readDomainLayout(db, 'data_cats');
  if (!context.mounted) return;
  final catOrder = applyTabs(kDataCatIds, layout); // 类序设置（含显隐）

  final kind = await showDtSheet<String>(
    context: context,
    builder: (sctx) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final id in catOrder)
              ListTile(
                leading: Icon(_catIconOf(id)),
                title: Text(dataCatLabelOf(id, l10n)),
                onTap: () => Navigator.pop(sctx, id),
              ),
          ],
        ),
      ),
    ),
  );
  if (kind == null || !context.mounted) return;
  switch (kind) {
    case 'photo':
    case 'video':
    case 'audio': // 类序 id 音频=录入链 rec
    case 'file':
      await addAlbumPhoto(context, ref,
          kind: kind == 'audio' ? 'rec' : kind);
    case 'place':
      await showPlaceFavForm(context, ref);
    default:
      // vault 六型：一级直开对应类型表单
      await showVaultEntryDialog(context, initialType: kind);
  }
}

IconData _catIconOf(String id) => switch (id) {
      'photo' => Icons.add_a_photo_outlined,
      'video' => Icons.videocam_outlined,
      'audio' => Icons.mic_none_outlined,
      'file' => Icons.note_add_outlined,
      'place' => Icons.place_outlined,
      _ => vaultTypeIcon(id),
    };

class DataPage extends ConsumerWidget {
  const DataPage({super.key});

  IconData _catIcon(String id) => switch (id) {
        'photo' => Icons.photo_outlined,
        'video' => Icons.videocam_outlined,
        'audio' => Icons.mic_outlined,
        'file' => Icons.attach_file,
        'place' => Icons.place_outlined,
        'note' => Icons.sticky_note_2_outlined,
        _ => vaultTypeIcon(id),
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final album = ref.watch(albumProvider).valueOrNull;
    final vault = ref.watch(vaultEntriesProvider).valueOrNull;
    final places = ref.watch(placeFavsProvider).valueOrNull;
    final layout = ref.watch(domainLayoutProvider('data_cats')).valueOrNull;
    final cats = applyTabs(kDataCatIds, layout);
    // 批B：在箱条目隐藏（vault_members 登记=挪入保险箱）
    final inVault = ref.watch(inVaultProvider).valueOrNull ?? const <(String, String)>{};
    bool boxed(String table, String uuid) => inVault.contains((table, uuid));

    // 分类 → 条目分桶（在箱过滤）
    List<AlbumEntry> mediaOf(bool Function(AlbumEntry) f) =>
        (album ?? const []).where((e) => f(e) && !boxed('album_photos', e.uuid)).toList();
    final buckets = <String, List<Object>>{
      'photo': mediaOf((e) => !e.isVideo && !e.isFile),
      'video': mediaOf((e) => e.isVideo),
      'audio': mediaOf((e) => e.isAudio),
      'file': mediaOf((e) => e.isFile && !e.isAudio),
      for (final t in VaultEntry.entryTypes)
        t: (vault ?? const [])
            .where((v) => v.entryType == t && !boxed('vault_entries', v.uuid))
            .toList(),
      'place': (places ?? const [])
          .where((p) => !boxed('place_favs', p.uuid))
          .toList(),
    };

    final visible = [for (final c in cats) if (buckets[c]?.isNotEmpty == true) c];
    if (visible.isEmpty) {
      return ListView(padding: EdgeInsets.all(sectionPadding()), children: [
        Text(l10n.dataEmptyTitle, style: textTitle(context)),
        SizedBox(height: blockGap()),
        Text(l10n.dataEmptyHint, style: textBodySecondary(context)),
      ]);
    }

    return ListView.builder(
      padding: EdgeInsets.only(bottom: listBottomPadding()),
      itemCount: visible.length,
      itemBuilder: (_, i) => _section(context, ref, visible[i],
          buckets[visible[i]]!, dataCatLabelOf(visible[i], l10n)),
    );
  }

  Widget _section(BuildContext context, WidgetRef ref, String id,
      List<Object> items, String label) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: EdgeInsets.fromLTRB(
            sectionPadding(), rowGap(), fineGap(), fineGap()),
        child: Row(children: [
          Icon(_catIcon(id),
              size: fontSizeMd(), color: context.tokens.textSecondary),
          SizedBox(width: tightGap()),
          Text('$label（${items.length}）',
              style: TextStyle(
                  fontWeight: FontWeight.w600, fontSize: fontSizeMd())),
        ]),
      ),
      // 添加统一走右下角 FAB（批A3 项目决策撤段头「+」——资料格 FAB=
      // 类型二次选择弹窗）
      // 文档类行式（2026-10-26 验收批：图标格无文件名不可区分——文档靠
      // 名字识别，一条目一行，与其他段观感一致）
      if (id == 'file')
        for (final e in items.cast<AlbumEntry>()) _fileRow(context, ref, e)
      else if (id == 'photo' || id == 'video' || id == 'audio')
        _mediaGrid(context, ref, items.cast<AlbumEntry>())
      else
        for (final item in items) _row(context, ref, id, item),
    ]);
  }

  /// 文档行（pdf/word 等）：图标+文件名（含后缀）+月份，点击=统一打开链
  Widget _fileRow(BuildContext context, WidgetRef ref, AlbumEntry e) {
    final name = e.displayName ?? e.photo.file; // 无原始名兜底哈希名
    final dot = name.lastIndexOf('.');
    final ext = dot < 0 ? '' : name.substring(dot + 1).toUpperCase();
    return Padding(
      padding: EdgeInsets.symmetric(
          horizontal: sectionPadding(), vertical: tightGap() / 2),
      child: RecordCard(
        child: ListTile(
          leading: const Icon(Icons.description_outlined),
          title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(e.monthKey),
          trailing: ext.isEmpty ? null : Text(ext, style: textCaption(context)),
          onTap: () => openAlbumEntry(context, ref, e),
        ),
      ),
    );
  }

  /// 媒体三类网格（照片=缩略图；视频/录音=图标格——形态同 album）。
  /// 打开一律走 openAlbumEntry 统一件（2026-10-26 验收批：原 data_page
  /// 自持第二份打开链且 web 短路无反应——统一后 web=share 下载面板）
  Widget _mediaGrid(
      BuildContext context, WidgetRef ref, List<AlbumEntry> list) {
    final svc = ref.read(photoServiceProvider);
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: sectionPadding()),
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: albumCellExtent(),
        mainAxisSpacing: fineGap(),
        crossAxisSpacing: fineGap(),
      ),
      itemCount: list.length,
      itemBuilder: (_, i) {
        final e = list[i];
        if (e.isVideo || e.isFile) {
          final icon = e.isVideo
              ? Icons.play_circle_outline
              : (e.isAudio ? Icons.graphic_eq : Icons.description_outlined);
          return InkWell(
            onTap: () => openAlbumEntry(context, ref, e),
            borderRadius: BorderRadius.circular(radiusCard()),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(radiusCard()),
              child: Container(
                color: Theme.of(context).colorScheme.surfaceContainerHigh,
                alignment: Alignment.center,
                child: Icon(icon,
                    size: albumCellExtent() * .42,
                    color: context.tokens.textTertiary),
              ),
            ),
          );
        }
        return InkWell(
          onTap: () => openAlbumEntry(context, ref, e),
          borderRadius: BorderRadius.circular(radiusCard()),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radiusCard()),
            child: FutureBuilder<Uint8List?>(
              future: svc.read(e.photo),
              builder: (_, snap) => snap.data != null
                  ? Image.memory(snap.data!, fit: BoxFit.cover)
                  : Container(color: Theme.of(context).colorScheme.surfaceContainerHigh),
            ),
          ),
        );
      },
    );
  }

  // 各类型行（vault/place/note——RecordCard 统一件）
  Widget _row(BuildContext context, WidgetRef ref, String id, Object item) {
    final l10n = AppLocalizations.of(context)!;
    if (item is VaultEntry) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: sectionPadding()),
        child: RecordCard(
          child: ListTile(
            leading: Icon(vaultTypeIcon(item.entryType)),
            title: Text(item.site, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: item.username.isEmpty
                ? null
                : Text(item.username,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
            onTap: () => showVaultEntryDialog(context, existing: item),
          ),
        ),
      );
    }
    if (item is PlaceFav) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: sectionPadding()),
        child: RecordCard(
          child: ListTile(
            leading: const Icon(Icons.place_outlined),
            title: Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: item.group == null ? null : Text(item.group!),
            trailing: Text(l10n.dataCatPlace,
                style: textCaption(context)), // 分类标识（地点并入资料后）
            onTap: () => showPlaceFavForm(context, ref, existing: item),
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }
}

// （docs 目录辅助已随第二份打开链移除——媒体打开统一走 album_page
// 的 openAlbumEntry，2026-10-26 验收批消重）
