/// 地点收藏区块（v1.3 N2 重做版，2026-10-06 拍板）：物品页第四形态
/// （实物/虚拟/保险库/地点并列 chip）。地图式收藏——名称+备注+分组；
/// 按分组分段展示；与物品位置建议**不联动**（用户明示）。
library;

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config.dart';
import '../../../core/map_link_parser.dart' show parseMapLink;
import '../../../core/theme.dart';
import '../../../core/ui.dart';
import '../../../data/place_fav_dao.dart' show PlaceFav;
import '../../../l10n/app_localizations.dart';
import '../../ledger/providers.dart' show dbProvider;

/// 地点收藏（物品域固定格之一——格态真源在 itemsSegProvider（'place'）；
/// 本文件只剩数据 provider）

final placeFavsProvider = StreamProvider<List<PlaceFav>>((ref) {
  return ref.watch(dbProvider).placeFavDao.watchAll();
});

/// 已有分组（建议 chips）
final placeFavGroupsProvider = FutureProvider<List<String>>((ref) {
  ref.watch(placeFavsProvider);
  return ref.watch(dbProvider).placeFavDao.groups();
});

class PlaceFavSection extends ConsumerWidget {
  const PlaceFavSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final favs = ref.watch(placeFavsProvider).valueOrNull ?? const <PlaceFav>[];
    final groups = <String?>[
      ...{for (final f in favs) f.group},
    ]..sort((a, b) => (a ?? '\uffff').compareTo(b ?? '\uffff'));

    return ListView(
      padding: EdgeInsets.only(bottom: listBottomPadding()),
      children: [
        // 四轮统一律：常驻添加钮撤——新增=壳层 FAB（地点格）
        SizedBox(height: formGap()),
        if (favs.isEmpty)
          // 四轮统一律：空态不设钮——新增唯一入口=壳层 FAB
          EmptyTaskCard(message: l10n.placeEmpty)
        else
          for (final g in groups) ...[
            Padding(
              padding: EdgeInsets.fromLTRB(
                sectionPadding(),
                formGap(),
                sectionPadding(),
                0,
              ),
              child: Text(
                g ?? l10n.placeGroupUngrouped,
                style: textCaption(context),
              ),
            ),
            for (final f in favs.where((x) => x.group == g))
              _tile(context, ref, f),
          ],
      ],
    );
  }

  Widget _tile(BuildContext context, WidgetRef ref, PlaceFav f) {
    final l10n = AppLocalizations.of(context)!;
    // 四轮：地点条目 RecordCard 统一
    return RecordCard(
      child: ListTile(
        leading: Icon(
          Icons.place_outlined,
          size: fontSizeTitle(),
          color: context.tokens.textTertiary,
        ),
        title: Text(
          f.name,
          style: textBody(context),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle:
            (f.note == null || f.note!.isEmpty) &&
                (f.address == null || f.address!.isEmpty) &&
                f.latE6 == null
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (f.note != null && f.note!.isNotEmpty)
                    Text(
                      f.note!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textCaption(context),
                    ),
                  if (f.latE6 != null &&
                      f.lngE6 != null &&
                      (f.address == null || f.address!.isEmpty))
                    InkWell(
                      onTap: () => _openInMap(
                        context,
                        f.name,
                        latE6: f.latE6,
                        lngE6: f.lngE6,
                      ),
                      child: Padding(
                        padding: EdgeInsets.only(top: 2),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.my_location,
                              size: fontSizeSm(),
                              color: context.tokens.notice,
                            ),
                            SizedBox(width: fineGap()),
                            Text(
                              '${(f.latE6! / 1e6).toStringAsFixed(5)}, ${(f.lngE6! / 1e6).toStringAsFixed(5)}',
                              style: textNotice(context),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (f.address != null && f.address!.isNotEmpty)
                    // 地址行：点击唤起地图选择（像微信收到位置；有坐标=精确导航）
                    InkWell(
                      onTap: () => _openInMap(
                        context,
                        f.address!,
                        latE6: f.latE6,
                        lngE6: f.lngE6,
                      ),
                      child: Padding(
                        padding: EdgeInsets.only(top: 2),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: fontSizeSm(),
                              color: context.tokens.notice,
                            ),
                            SizedBox(width: fineGap()),
                            Flexible(
                              child: Text(
                                f.address!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textNotice(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
        trailing: IconButton(
          tooltip: l10n.deleteItem,
          icon: Icon(
            Icons.delete_outline,
            size: fontSizeTitle(),
            color: context.tokens.dangerBright,
          ),
          onPressed: () => _confirmDelete(context, ref, f),
        ),
        onTap: () => showPlaceFavForm(context, ref, existing: f),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    PlaceFav f,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await confirmDangerous(
      context,
      title: l10n.placeDeleteConfirm(f.name),
      message: l10n.placeDeleteImpact,
      confirmLabel: l10n.deleteItem,
      confirmColor: context.tokens.dangerBright,
    );
    if (!ok) return;
    await ref.read(dbProvider).placeFavDao.softDelete(f.uuid);
    if (!context.mounted) return;
    showAppSnackBar(context, message: l10n.placeDeleted);
  }
}

/// 地图选择弹层（2026-10-06 验收批；2026-10-15 坐标增强）：像微信收到
/// 位置——选高德/百度/Apple/Google 打开；**有坐标（latE6/lngE6）=精确定位
/// 导航**（marker/view URI），无=按地址搜索。
Future<void> _openInMap(
  BuildContext context,
  String address, {
  int? latE6,
  int? lngE6,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final q = Uri.encodeComponent(address);
  final hasCoord = latE6 != null && lngE6 != null;
  final lat = hasCoord ? latE6 / 1e6 : 0.0;
  final lng = hasCoord ? lngE6 / 1e6 : 0.0;
  final ls = hasCoord ? lat.toStringAsFixed(6) : '';
  final ln = hasCoord ? lng.toStringAsFixed(6) : '';
  final apps = <(String, String, Uri)>[
    (
      l10n.mapAmap,
      '高德地图',
      Uri.parse(
        hasCoord
            ? 'https://uri.amap.com/marker?position=$ln,$ls&name=$q'
            : 'https://uri.amap.com/search?keyword=$q',
      ),
    ),
    (
      l10n.mapBaidu,
      '百度地图',
      Uri.parse(
        hasCoord
            ? 'https://api.map.baidu.com/marker?location=$lat,$lng&coordtype=gcj02&output=html'
            : 'https://api.map.baidu.com/geocoder?address=$q&output=html',
      ),
    ),
    (
      l10n.mapApple,
      'Apple 地图',
      Uri.parse(
        hasCoord
            ? 'http://maps.apple.com/?ll=$lat,$lng&q=$q'
            : 'http://maps.apple.com/?q=$q',
      ),
    ),
    (
      l10n.mapGoogle,
      'Google 地图',
      Uri.parse(
        hasCoord
            ? 'https://www.google.com/maps/search/?api=1&query=$lat,$lng'
            : 'https://www.google.com/maps/search/?api=1&query=$q',
      ),
    ),
  ];
  final idx = await showDtSheet<int>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.all(sectionPadding()),
            child: Text(
              l10n.mapOpenIn(address),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: textCaption(context),
            ),
          ),
          for (var i = 0; i < apps.length; i++)
            AppListTile(
              icon: Icons.map_outlined,
              title: apps[i].$1,
              onTap: () => Navigator.pop(ctx, i),
            ),
        ],
      ),
    ),
  );
  if (idx == null) return;
  final uri = apps[idx].$3;
  try {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    if (context.mounted) {
      showAppSnackBar(context, message: l10n.mapOpenFailed, isError: true);
    }
  }
}

/// 添加/编辑弹层：名称必填 + 备注 + 分组（已有分组建议 chips）
Future<void> showPlaceFavForm(
  BuildContext context,
  WidgetRef ref, {
  PlaceFav? existing,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final guard = FormCloseGuard();
  final result =
      await showFormSheet<
        ({String name, String note, String group, String address, String coord})
      >(
        context: context,
        // 验收批 2026-10-19：AlertDialog→FormSheet（iOS 键盘顶起只剩标题+按钮
        // 实锚——与账户/日程等同批根治）；controller 由 State 自持（治理批）。
        //（2026-11-12 全屏铺开批⑦）
        fullscreen: true,
        fullscreenTitle:
            existing == null ? l10n.placeFormAdd : l10n.placeFormEdit,
        onWillClose: guard.intercept,
        builder: (_) => _PlaceFavFormSheet(existing: existing, closeGuard: guard),
      );
  if (result == null) return;
  // 坐标解析（2026-10-15 增强）：①地图分享链接（高德/百度/Google/Apple
  // 粘贴）→parseMapLink 提取坐标+可能带回名称；②裸坐标「lat, lng」→正则；
  // 非法=忽略存 null
  int? lat;
  int? lng;
  String? mapName;
  final coordText = result.coord.trim();
  final parsed = parseMapLink(coordText);
  if (parsed != null && parsed.latE6 != null && parsed.lngE6 != null) {
    lat = parsed.latE6;
    lng = parsed.lngE6;
    mapName = parsed.name;
  } else {
    final m = RegExp(r'^(-?\d+(?:\.\d+)?)\s*[,，]\s*(-?\d+(?:\.\d+)?)$')
        .firstMatch(coordText);
    lat = m != null ? (double.parse(m.group(1)!) * 1e6).round() : null;
    lng = m != null ? (double.parse(m.group(2)!) * 1e6).round() : null;
  }
  final dao = ref.read(dbProvider).placeFavDao;
  // 链接解析带回的地点名：名称字段留空时自动填充（用户可改）
  final finalName = result.name.trim().isNotEmpty
      ? result.name
      : (mapName ?? result.name);
  if (existing == null) {
    await dao.insert(
      name: finalName,
      note: result.note,
      group: result.group,
      address: result.address,
      latE6: lat,
      lngE6: lng,
    );
  } else {
    await dao.updateEntry(
      existing.uuid,
      name: finalName,
      note: result.note,
      group: result.group,
      address: result.address,
      latE6: lat,
      lngE6: lng,
    );
  }
  ref.invalidate(placeFavsProvider);
  ref.invalidate(placeFavGroupsProvider);
  if (context.mounted) {
    showAppSnackBar(
      context,
      message: existing == null ? l10n.placeAdded : l10n.placeUpdated,
    );
  }
}

/// 地点表单弹层（2026-10-19 controller 治理）：State 自持五个 controller，
/// 退出动画播完才 dispose；确认时 pop 字段值，外层做坐标解析与落库。
class _PlaceFavFormSheet extends ConsumerStatefulWidget {
  const _PlaceFavFormSheet({this.existing, this.closeGuard});

  final PlaceFav? existing;

  /// 全屏壳返回守卫（2026-11-12 铺开批⑦）。
  final FormCloseGuard? closeGuard;

  @override
  ConsumerState<_PlaceFavFormSheet> createState() => _PlaceFavFormSheetState();
}

class _PlaceFavFormSheetState extends ConsumerState<_PlaceFavFormSheet> {
  late final TextEditingController _name;
  late final TextEditingController _note;
  late final TextEditingController _group;
  late final TextEditingController _address;
  late final TextEditingController _coord;
  late final Future<List<String>> _groupsFuture;

  bool _touched = false; // 交互即脏（2026-11-12 铺开批⑦）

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
    final e = widget.existing;
    _name = TextEditingController(text: e?.name ?? '');
    _note = TextEditingController(text: e?.note ?? '');
    _group = TextEditingController(text: e?.group ?? '');
    _address = TextEditingController(text: e?.address ?? '');
    // 坐标初值（e6 → 「lat, lng」文本）
    final exLat = e?.latE6;
    final exLng = e?.lngE6;
    _coord = TextEditingController(
      text: exLat != null && exLng != null
          ? '${exLat / 1e6}, ${exLng / 1e6}'
          : '',
    );
    bindTextChangeListeners([_name, _note, _group, _address, _coord], () => _touched = true);
    // FutureBuilder 直读 DB（FutureProvider 首开弹层时可能未就绪）
    _groupsFuture = ref.read(dbProvider).placeFavDao.groups();
  }

  @override
  void dispose() {
    widget.closeGuard?.unbind();
    _name.dispose();
    _note.dispose();
    _group.dispose();
    _address.dispose();
    _coord.dispose();
    super.dispose();
  }

  void _submit() {
    if (_name.text.trim().isEmpty) return; // 必填（留空不关层）
    Navigator.pop(context, (
      name: _name.text,
      note: _note.text,
      group: _group.text,
      address: _address.text,
      coord: _coord.text,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FutureBuilder<List<String>>(
      future: _groupsFuture,
      builder: (context, gs) {
        final groups = gs.data ?? const <String>[];
        final fields = Padding(
          padding: EdgeInsets.symmetric(horizontal: sectionPadding()),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _name,
                autofocus: widget.existing == null,
                decoration: InputDecoration(
                  labelText: reqMark(l10n.placeFieldName),
                  border: const OutlineInputBorder(),
                ),
              ),
              SizedBox(height: formGap()),
              TextField(
                controller: _note,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: l10n.placeFieldNote,
                  border: const OutlineInputBorder(),
                ),
              ),
              SizedBox(height: formGap()),
              TextField(
                controller: _group,
                decoration: InputDecoration(
                  labelText: l10n.placeFieldGroup,
                  border: const OutlineInputBorder(),
                ),
              ),
              SizedBox(height: formGap()),
              TextField(
                controller: _address,
                decoration: InputDecoration(
                  labelText: l10n.placeFieldAddress,
                  hintText: l10n.placeFieldAddressHint,
                  border: const OutlineInputBorder(),
                ),
              ),
              SizedBox(height: formGap()),
              // 坐标（2026-10-15 地图联动批）：可选，格式「纬度, 经度」
              //（如 39.9042, 116.4074）——地图 app 长按复制粘贴进来；
              // 有坐标=精确导航，无=按地址搜索。非法输入=忽略坐标。
              TextField(
                controller: _coord,
                decoration: InputDecoration(
                  labelText: l10n.placeFieldCoord,
                  hintText: l10n.placeFieldCoordHint,
                  border: const OutlineInputBorder(),
                ),
              ),
              if (groups.isNotEmpty) ...[
                SizedBox(height: fineGap()),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    for (final g in groups)
                      InputChip(
                        label: Text(
                          g,
                          style: TextStyle(fontSize: fontSizeXs()),
                        ),
                        visualDensity: VisualDensity.compact,
                        onPressed: () {
                          _group.text = g;
                          setState(() {});
                        },
                      ),
                  ],
                ),
              ],
              SizedBox(height: blockGap()),
            ],
          ),
        );
        return FormSheet(
          // 全屏铺开批⑦：标题已上移壳 AppBar
          title: widget.closeGuard == null
              ? Text(
                  widget.existing == null ? l10n.placeFormAdd : l10n.placeFormEdit,
                )
              : null,
          actions: [
            TextButton(onPressed: _requestClose, child: Text(l10n.cancel)),
            FilledButton(onPressed: _submit, child: Text(l10n.confirm)),
          ],
          child: fields,
        );
      },
    );
  }
}
