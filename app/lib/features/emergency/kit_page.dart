/// 应急包配置端（E2c+B5 多包模型）。
///
/// 结构：KitPage=列表（始终有「新增应急包」入口；每包概览卡：等待期/
/// 槽位档位/包大小/更新时间/待处理请求）→ KitDetailPage=单包管理（状态/
/// 包内容/请求否决/领取材料/编辑/重装/删除）→ _KitEditor=表单（新建/编辑）。
/// 上限 3 包（server KITS_PER_USER_MAX 同值）。
library;

import 'dart:async';
import 'dart:ui' show ImageByteFormat;

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/clipboard.dart';
import '../../core/export/package_packer.dart';
import '../items/photo_pack_loader.dart';
import '../items/photo_store.dart'
    show ItemPhotoMetaEntry, encodePhotoMeta;
import '../../core/config.dart';
import '../../core/crypto/kit_cipher.dart';
import '../../core/data_size.dart';
import '../../core/time.dart' show nowUtcIso;
import '../../core/uuid.dart' show newUuid;
import '../../core/theme.dart'
    show DesignTokensX, kTabularNums, textBody, textBodySecondary, textCaption;
import '../../core/design_tokens.dart' show DtPaletteX, DtRadius;
import '../../l10n/app_localizations.dart';
import '../../core/ui.dart';
import '../ledger/providers.dart' show dbProvider;
import '../items/providers.dart'
    show itemPhotoStoreProvider, photoServiceProvider;
import '../sync/sync_providers.dart' show masterKeyProvider, tokenStoreProvider;
import '../vault/vault_page.dart' show vaultEntriesProvider;
import 'kit_service.dart';
import 'kit_text.dart';

final kitServiceProvider = Provider<KitService>((ref) {
  // tokenStore 必接（实锚 2026-10-03 B2 验收：token 已迁平台安全存储，
  // meta 旧值清空——漏接=空 token 401「x-sync-token 缺失或不匹配」）
  return KitService(ref.watch(dbProvider), ref.read(masterKeyProvider),
      tokenStore: ref.read(tokenStoreProvider),
      // 附件采集（P3 统一容器）：选定域全类型附件经照片管线提取，
      // 总量按 kitPhotosMaxBytes 截流（服务端单包上限留余量）
      attachmentsCollector: (domains) => collectPackAttachments(
            db: ref.read(dbProvider),
            photoService: ref.read(photoServiceProvider),
            packageDomains: domains,
            maxTotalBytes: kitPhotosMaxBytes(),
          ));
});

/// server 侧包列表（含每包 contacts/requests）；null=网络失败
final kitsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>?>((ref) async {
  return ref.watch(kitServiceProvider).fetchKits();
});

/// 应急包域显示名（审查 CR-B6-009：原两处 switch 逐字重复，收敛单点）。
String _kitDomainLabel(AppLocalizations l10n, String d) => switch (d) {
      'ledger' => l10n.navLedger,
      'items' => l10n.navItems,
      'schedules' => l10n.navSchedule,
      'health' => l10n.navHealth,
      _ => d,
    };

/// server 时间戳短日期（审查 CR-B6-012：原直接 `substring(0,10)`，字段短于
/// 10 即 RangeError——server 正常 ISO，此处属健壮性防线）。
String _shortDate(Object? v) {
  final s = v?.toString() ?? '';
  if (s.isEmpty) return '-';
  return s.length >= 10 ? s.substring(0, 10) : s;
}

/// 日期+时刻（验收批②实锚：历史行只显日期看不出「这行是什么意思」——
/// 领取/否决/时间戳三要素齐才可读；ISO 前 16 位=YYYY-MM-DD HH:mm）。
String _shortDateTime(Object? v) {
  final s = v?.toString() ?? '';
  if (s.isEmpty) return '-';
  return s.length >= 16 ? '${s.substring(0, 10)} ${s.substring(11, 16)}' : _shortDate(s);
}

// （openKitPage 撤——2026-10-13 三轮：应急包占页化后 KitPage 直嵌
// PageView，推路由入口零调用，dead-public 咬出真死）

/// 列表页：概览 + 始终可见的「新增应急包」。
/// owner 知情（2026-10-06 应急包验收实锚）：家人发起请求后 owner 停在页面
/// 3+ 分钟看不到——原 FutureProvider 打开即拉一次后再无刷新。现页面驻留
/// 期间周期失效重拉 + 下拉手动刷新；管理入口另有待处理角标（privacy_section）。
class KitPage extends ConsumerStatefulWidget {
  const KitPage({super.key, this.embedded = false});

  /// 嵌入形态（四轮：物品域占页）——撤自建 AppBar（全局条唯一顶部）；
  /// 独立推路由形态保留（兼容旧入口，当前无调用方）
  final bool embedded;

  @override
  ConsumerState<KitPage> createState() => _KitPageState();
}

class _KitPageState extends ConsumerState<KitPage> {
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _refreshTimer = Timer.periodic(Duration(seconds: kitPageRefreshSec()),
        (_) => ref.invalidate(kitsProvider));
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(kitsProvider);
    final kits = async.valueOrNull;
    return Scaffold(
      // embedded=物品域占页形态：无 AppBar（全局条唯一顶部，IA §1）
      appBar: widget.embedded
          ? null
          : AppBar(title: Text(l10n.kitTitle)),
      body: kits == null
          ? Center(child: async.hasError
              // CR-B6-012：列表加载失败≠删除失败（旧文案误导）
              ? Text(l10n.kitLoadFail, style: TextStyle(fontSize: fontSizeMd()))
              : const CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => ref.refresh(kitsProvider.future),
              child: ListView(
                // 空列表也要可下拉（RefreshIndicator 需可滚动）
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: sectionPadding()),
                children: [
                  SizedBox(height: formGap()),
                  for (final kit in kits) ...[
                    _KitSummaryCard(kit: kit),
                    SizedBox(height: formGap()),
                  ],
                  if (kits.isEmpty)
                    // 空态引导（四轮统一律：新增=壳层 FAB，文案指路不设钮）
                    Padding(
                      padding: EdgeInsets.all(blockGap()),
                      child: Text(l10n.kitEmptyHint,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: fontSizeSm(),
                              color: Theme.of(context).colorScheme.outline)),
                    ),
                  // 上限提示保留（CR-B6-010：与联系人上限解耦）
                  if (kits.length >= kitsPerUserMax())
                    Text(l10n.kitLimitHint,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: fontSizeSm(),
                            color: Theme.of(context).colorScheme.outline)),
                  SizedBox(height: listBottomPadding()),
                ],
              ),
            ),
    );
  }

// （页内新增钮撤——四轮统一律 FAB 唯一入口；_openEditor 仅剩编辑路径时
// 直接用 KitEditorPage 推路由）
}

/// 概览卡：槽位档位/等待期/包大小/更新时间/待处理请求（点击进详情）
class _KitSummaryCard extends ConsumerWidget {
  const _KitSummaryCard({required this.kit});

  final Map<String, dynamic> kit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final contacts = (kit['contacts'] as List? ?? const []).cast<Map<String, dynamic>>();
    final pending = (kit['requests'] as List? ?? const [])
        .cast<Map<String, dynamic>>()
        .where((r) => r['status'] == 'waiting')
        .toList();
    return Card(
      // 四轮：记录卡统一（surfaceContainerHigh 大圆角——记账/物品同款）
      color: context.dt.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DtRadius.block)),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: sectionPadding(), vertical: tightGap()),
        leading: const Icon(Icons.health_and_safety_outlined),
        title: Text(
          '${l10n.kitWaitDays} ${kit['wait_days']} ${l10n.kitDaysUnit} · '
          '${contacts.length} ${l10n.kitContactsUnit}',
          style: TextStyle(fontSize: fontSizeBase(), fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: fineGap()),
            Wrap(
              spacing: rowGap(),
              runSpacing: fineGap(),
              children: [
                for (final c in contacts)
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(
                      Icons.vpn_key_outlined,
                      size: fontSizeBase(),
                      color: context.tokens.info,
                    ),
                    SizedBox(width: fineGap()),
                    Text('${l10n.kitSlotLabel}${c['slot']}',
                        style: textCaption(context)),
                  ]),
              ],
            ),
            SizedBox(height: fineGap()),
            Text(
              '${kibLabel(kit['blob_size'] as int? ?? 0, decimals: 1)} KB · '
              '${l10n.kitUpdatedAt} ${(kit['updated_at'] as String? ?? '').substring(0, (kit['updated_at'] as String? ?? '').length.clamp(0, 10))}',
              style: textCaption(context),
            ),
            if (pending.isNotEmpty)
              Text(
                l10n.kitPendingN(pending.length, _earliestReady(pending)),
                style: TextStyle(fontSize: fontSizeXs(), color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => KitDetailPage(kitId: kit['kit_id'] as String))),
      ),
    );
  }

  static String _earliestReady(List<Map<String, dynamic>> pending) {
    String? earliest;
    for (final r in pending) {
      final ra = r['ready_at'] as String?;
      if (ra != null && (earliest == null || ra.compareTo(earliest) < 0)) earliest = ra;
    }
    return (earliest ?? '').substring(0, earliest != null && earliest.length >= 10 ? 10 : 0);
  }
}

/// 单包详情页：状态/包内容/请求否决/领取材料/操作
class KitDetailPage extends ConsumerWidget {
  const KitDetailPage({super.key, required this.kitId});

  final String kitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(kitsProvider);
    final kits = async.valueOrNull ?? const <Map<String, dynamic>>[];
    final kit = kits.where((k) => k['kit_id'] == kitId).firstOrNull;
    if (kit == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.kitTitle)),
        body: Center(
            child: async.hasError
                // CR-B6-012：区分「加载失败」与「密钥未解锁」——旧实现一律
                // 显示材料锁定文案，网络/已删场景误导
                ? Text(l10n.kitLoadFail, style: TextStyle(fontSize: fontSizeMd()))
                : Text(l10n.kitMaterialsLocked,
                    style: TextStyle(fontSize: fontSizeMd()))),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(l10n.kitTitle)),
      body: ListView(
        padding: EdgeInsets.symmetric(horizontal: sectionPadding()),
        children: [
          SizedBox(height: formGap()),
          _KitStatusCard(kit: kit),
          SizedBox(height: formGap()),
          _KitContentCard(kitId: kitId),
          SizedBox(height: formGap()),
          _KitRequestsCard(kit: kit),
          SizedBox(height: formGap()),
          _KitMaterialsCard(kitId: kitId),
          SizedBox(height: formGap()),
          _KitActionsCard(kitId: kitId),
          SizedBox(height: listBottomPadding()),
        ],
      ),
    );
  }
}

/// 领取材料视图（B2 反馈①②，2026-10-03）：领取人视角=链接+领取码；
/// 「转发/保存图片」=渲染成 PNG 走系统分享面板（微信/邮件/蓝牙/AirDrop/
/// 存储图像——gal 未批，保存走分享面板项）；「复制文本」=剪贴板兜底。
class _MaterialView extends StatefulWidget {
  const _MaterialView({required this.m, required this.showSlotLabel});

  final KitClaimMaterial m;

  /// 已配置态的材料卡=主人视角（显示槽位标签）；交付弹层同
  final bool showSlotLabel;

  @override
  State<_MaterialView> createState() => _MaterialViewState();
}

class _MaterialViewState extends State<_MaterialView> {
  final _boundaryKey = GlobalKey();

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _share() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final boundary =
          _boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: kMaterialRenderRatio);
      final data = await image.toByteData(format: ImageByteFormat.png);
      if (data == null) return;
      await SharePlus.instance.share(ShareParams(
        files: [
          XFile.fromData(
              // CR-B6-016：按 offset/length 截取（offsetInBytes 非零时旧写法
              // 会带底层缓冲 padding → 损坏 PNG）
              data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
              name: 'abscondix-kit-${widget.m.slot}.png', mimeType: 'image/png'),
        ],
        text: kitMaterialText(l10n, widget.m),
      ));
    } catch (_) {
      // 平台不支持（部分桌面/web 形态）：文本分享兜底
      try {
        await SharePlus.instance.share(
            ShareParams(text: kitMaterialText(l10n, widget.m)));
      } catch (_) {
        if (mounted) {
          showAppSnackBar(context, message: l10n.kitShareUnsupported, isError: true);
        }
      }
    }
  }

  Future<void> _copy() async {
    final l10n = AppLocalizations.of(context)!;
    // 2026-10-22 抽象批：改走剪贴板统一件（CR-B6-004/B5-001 语义收口：
    // 领取码=领取凭据，敏感复制限时自清）
    await copyToClipboard(kitMaterialText(l10n, widget.m),
        sensitive: true,
        toastMessage: l10n.kitCopiedDone,
        context: context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final m = widget.m;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showSlotLabel)
          Padding(
            padding: EdgeInsets.only(bottom: tightGap()),
            child: Text('${l10n.kitSlotLabel} ${m.slot}',
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        RepaintBoundary(
          key: _boundaryKey,
          child: Material(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Padding(
              padding: EdgeInsets.all(sectionPadding()),
              child: Column(
                children: [
                  QrImageView(data: m.claimUrlWithCode, size: kKitQrSize),
                  SizedBox(height: formGap()),
                  SelectableText(kitMaterialText(l10n, m),
                      style: TextStyle(fontSize: fontSizeXs())),
                ],
              ),
            ),
          ),
        ),
        SizedBox(height: tightGap()),
        Row(
          children: [
            FilledButton.tonalIcon(
              onPressed: _share,
              icon: const Icon(Icons.ios_share, size: 18),
              label: Text(l10n.kitShareButton),
            ),
            SizedBox(width: tightGap()),
            OutlinedButton.icon(
              onPressed: _copy,
              icon: const Icon(Icons.copy_outlined, size: 18),
              label: Text(l10n.kitCopyButton),
            ),
          ],
        ),
      ],
    );
  }
}

/// 详情态：状态卡（等待期/包大小/更新时间/联系人档位）
class _KitStatusCard extends ConsumerWidget {
  const _KitStatusCard({required this.kit});

  final Map<String, dynamic> kit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final contacts = (kit['contacts'] as List? ?? const []);
    return Card(
      child: Padding(
        padding: EdgeInsets.all(sectionPadding()),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.kitStatusTitle,
                style: TextStyle(fontSize: fontSizeTitle(), fontWeight: FontWeight.w600)),
            SizedBox(height: formGap()),
            Text('${l10n.kitWaitDays}：${kit['wait_days']} ${l10n.kitDaysUnit}'),
            Text('${l10n.kitBlobSize}：${kibLabel(kit['blob_size'] as int? ?? 0, decimals: 1)} KB'),
            Text('${l10n.kitUpdatedAt}：${kit['updated_at'] as String? ?? '-'}'),
            SizedBox(height: tightGap()),
            for (final c in contacts.cast<Map<String, dynamic>>())
              Row(
                children: [
                  Icon(
                    Icons.vpn_key_outlined,
                    size: 16,
                    color: context.tokens.info,
                  ),
                  SizedBox(width: tightGap()),
                  Text(
                    '${l10n.kitSlotLabel} ${c['slot']}',
                    style: textBodySecondary(context),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// 包内容预览卡（B4 反馈③）：主人侧可见「包里有什么」——域/各表行数/
/// vault 条目（名字）/留言。行数=当前库实时统计（自动重打包会同步到包）。
class _KitContentCard extends ConsumerWidget {
  const _KitContentCard({required this.kitId});

  final String kitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final cfg = ref.watch(_kitContentCfgProvider(kitId)).valueOrNull;
    final vaultEntries = ref.watch(vaultEntriesProvider).valueOrNull ?? const [];
    if (cfg == null) {
      return Card(
        child: Padding(
          padding: EdgeInsets.all(sectionPadding()),
          child: Text(l10n.kitMaterialsLocked,
              style: TextStyle(fontSize: fontSizeBase(), color: context.tokens.textTertiary)),
        ),
      );
    }
    final domains = (cfg['domains'] as List? ?? const []).cast<String>().toList();
    final vaultUuids = ((cfg['vault_uuids'] as List? ?? const []).cast<String>()).toSet();
    final counts = (cfg['counts'] as Map).cast<String, int>();
    final note = cfg['note'] as String?;
    final vaultNames = vaultEntries
        .where((e) => vaultUuids.contains(e.uuid))
        .map((e) => e.site)
        .toList();
    return Card(
      child: Padding(
        padding: EdgeInsets.all(sectionPadding()),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.kitContentTitle,
                style: TextStyle(fontSize: fontSizeTitle(), fontWeight: FontWeight.w600)),
            SizedBox(height: formGap()),
            for (final d in domains) ...[
              Text('${_kitDomainLabel(l10n, d)}：${_domainRowCount(counts, d)} ${l10n.kitRowsUnit}',
                  style: textBody(context)),
            ],
            if (vaultNames.isNotEmpty)
              Text('${l10n.kitVaultPickShort}（${vaultNames.length}）：${vaultNames.join('、')}',
                  style: textBody(context)),
            if (note != null && note.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(top: tightGap()),
                child: Text('${l10n.kitNote}：$note',
                    style: textBodySecondary(context)),
              ),
            SizedBox(height: tightGap()),
            Text(l10n.kitContentHint,
                style: textCaption(context)),
          ],
        ),
      ),
    );
  }

  static int _domainRowCount(Map<String, int> counts, String d) {
    var n = 0;
    for (final t in PackageDomains.tables[d] ?? const <String>[]) {
      n += counts[t] ?? 0;
    }
    return n;
  }
}

final _kitContentCfgProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>?, String>((ref, kitId) async {
  final svc = ref.watch(kitServiceProvider);
  final cfg = await svc.localConfigOf(kitId);
  if (cfg == null) return null;
  final domains = (cfg['domains'] as List? ?? const []).cast<String>();
  final counts = <String, int>{};
  for (final d in domains) {
    for (final t in PackageDomains.tables[d] ?? const <String>[]) {
      // CR-B6-005：SQL COUNT 取行数（旧实现逐表 readRows 全量解密+排序）
      counts[t] = await PackagePacker(ref.watch(dbProvider)).countRows(t);
    }
  }
  return {...cfg, 'counts': counts};
});

/// 请求卡（等待期中的访问请求+否决）
class _KitRequestsCard extends ConsumerWidget {
  const _KitRequestsCard({required this.kit});

  final Map<String, dynamic> kit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final requests = (kit['requests'] as List? ?? const [])
        .cast<Map<String, dynamic>>()
        .where((r) => r['status'] == 'waiting')
        .toList();
    return Card(
      child: Padding(
        padding: EdgeInsets.all(sectionPadding()),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.kitRequests,
                style: TextStyle(fontSize: fontSizeTitle(), fontWeight: FontWeight.w600)),
            SizedBox(height: formGap()),
            if (requests.isEmpty)
              Text(l10n.kitNoRequests,
                  style: TextStyle(fontSize: fontSizeBase(), color: context.tokens.textTertiary))
            else
              for (final r in requests)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text('${l10n.kitSlotLabel} ${r['slot']} · ${l10n.kitRequestedAt} ${_shortDate(r['requested_at'])}'),
                  subtitle: Text('${l10n.kitReadyAt} ${_shortDate(r['ready_at'])}',
                      style: TextStyle(fontSize: fontSizeXs())),
                  trailing: FilledButton.tonal(
                    style: FilledButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.errorContainer),
                    onPressed: () async {
                      final ok = await ref
                          .read(kitServiceProvider)
                          .vetoRequest(r['id'] as int);
                      if (context.mounted) {
                        showAppSnackBar(context,
                            message: ok ? l10n.kitVetoDone : l10n.kitVetoFail,
                            isError: !ok);
                      }
                      ref.invalidate(kitsProvider);
                    },
                    child: Text(l10n.kitVeto),
                  ),
                ),
            // 领取/否决历史（知情提示——封存横幅在全自动前台同步下不驻留，
            // owner 的「已被领取」知情走这里，2026-10-03 B7 e2e 实锚）。
            // 验收批②：最新在前 + 日期时刻 + 动作词（kitClaimedOn/kitVetoedOn）
            for (final r in (kit['requests'] as List? ?? const [])
                .cast<Map<String, dynamic>>()
                .where((r) => r['status'] != 'waiting')
                .toList()
                .reversed)
              Padding(
                padding: EdgeInsets.only(top: fineGap()),
                child: Text(
                  r['status'] == 'claimed'
                      ? '${l10n.kitSlotLabel} ${r['slot']} · ${l10n.kitClaimedOn} ${_shortDateTime(r['claimed_at'])}'
                      : '${l10n.kitSlotLabel} ${r['slot']} · ${l10n.kitVetoedOn} ${_shortDateTime(r['vetoed_at'])}',
                  style: textCaption(context),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 领取材料卡（本地裹 DEK 还原；含 QR）——按包过滤
class _KitMaterialsCard extends ConsumerWidget {
  const _KitMaterialsCard({required this.kitId});

  final String kitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final materials = ref
        .watch(_kitMaterialsProvider)
        .valueOrNull
        ?.where((m) => m.kitId == kitId)
        .toList() ??
        const [];
    return Card(
      child: Padding(
        padding: EdgeInsets.all(sectionPadding()),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.kitClaimMaterialTitle,
                style: TextStyle(fontSize: fontSizeTitle(), fontWeight: FontWeight.w600)),
            SizedBox(height: formGap()),
            Text(l10n.kitClaimMaterialHint,
                style: TextStyle(fontSize: fontSizeXs(), color: Theme.of(context).colorScheme.error)),
            SizedBox(height: formGap()),
            if (materials.isEmpty) ...[
              Text(l10n.kitMaterialsLocked,
                  style: TextStyle(fontSize: fontSizeBase(), color: context.tokens.textTertiary)),
              SizedBox(height: formGap()),
              // B7 验收①：web 端冷启动常见密钥锁态——给解锁入口而非死胡同
              FilledButton.tonalIcon(
                onPressed: () => _unlockFlow(context, ref),
                icon: const Icon(Icons.key_outlined, size: 18),
                label: Text(l10n.kitUnlockToView),
              ),
            ] else
              for (final m in materials) ...[
                _MaterialView(m: m, showSlotLabel: true),
                SizedBox(height: formGap()),
              ],
          ],
        ),
      ),
    );
  }
}

/// 主口令解锁（复用 showPromptForm 统一件；同隐私区 E2EE 解锁语义）
Future<void> _unlockFlow(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;
  final v = await showPromptForm(
    context,
    title: l10n.kitUnlockToView,
    fields: [PromptField(l10n.kitUnlockPassphraseLabel, obscure: true, autofocus: true)],
  );
  final pw = v is List && v.isNotEmpty ? (v.first as String?) : null;
  if (pw == null || pw.isEmpty) return;
  try {
    await ref.read(masterKeyProvider).unlock(pw);
    if (context.mounted) showAppSnackBar(context, message: l10n.kitUnlocked);
  } catch (_) {
    if (context.mounted) {
      showAppSnackBar(context, message: l10n.kitUnlockFail, isError: true);
    }
  }
  ref.invalidate(_kitMaterialsProvider);
  ref.invalidate(kitsProvider);
}

final _kitMaterialsProvider = FutureProvider.autoDispose<List<KitClaimMaterial>>(
    (ref) async => ref.watch(kitServiceProvider).claimMaterials());

/// 操作卡（编辑/重装/删除）
class _KitActionsCard extends ConsumerWidget {
  const _KitActionsCard({required this.kitId});

  final String kitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: EdgeInsets.all(sectionPadding()),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            OutlinedButton.icon(
              //（2026-11-12 全屏铺开批⑦）
              onPressed: () {
                final g = FormCloseGuard();
                showFormSheet<void>(
                    context: context,
                    fullscreen: true,
                    fullscreenTitle: l10n.kitConfigure,
                    onWillClose: g.intercept,
                    builder: (_) => KitEditorPage(kitId: kitId, closeGuard: g));
              },
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: Text(l10n.kitEdit),
            ),
            SizedBox(height: formGap()),
            OutlinedButton.icon(
              onPressed: () async {
                final res = await ref.read(kitServiceProvider).repack(kitId);
                if (context.mounted) {
                  // 审查 B6-007：静态错误码走 l10n，动态原文兜底
                  final msg = kitSaveErrorText(l10n, res);
                  showAppSnackBar(context,
                      message: res.ok
                          ? l10n.kitRepacked
                          : (msg.isEmpty ? l10n.kitDeleteFail : msg),
                      isError: !res.ok);
                }
                ref.invalidate(kitsProvider);
              },
              icon: const Icon(Icons.refresh, size: 18),
              label: Text(l10n.kitRepack),
            ),
            SizedBox(height: formGap()),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error),
              onPressed: () async {
                final ok = await showKeyboardSafeDialog<bool>(
                      context: context,
                      builder: (dctx) => AlertDialog(
                        title: Text(l10n.kitDelete),
                        content: Text(l10n.kitConfirmDelete),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(dctx, false), child: Text(l10n.cancel)),
                          FilledButton(onPressed: () => Navigator.pop(dctx, true), child: Text(l10n.kitDelete)),
                        ],
                      ),
                    ) ??
                    false;
                if (!ok) return;
                try {
                  final done = await ref.read(kitServiceProvider).deleteKit(kitId);
                  if (context.mounted) {
                    showAppSnackBar(context,
                        message: done ? l10n.kitDeleted : l10n.kitDeleteFail, isError: !done);
                  }
                } catch (e) {
                  // B4 反馈①：异常必须浮出（此前未捕获=点了没反应）
                  if (context.mounted) {
                    showAppSnackBar(context, message: '${l10n.kitDeleteFail}：$e', isError: true);
                  }
                }
                ref.invalidate(kitsProvider);
                if (context.mounted) Navigator.of(context).pop(); // 回列表
              },
              icon: const Icon(Icons.delete_outline, size: 18),
              label: Text(l10n.kitDelete),
            ),
          ],
        ),
      ),
    );
  }
}

/// 编辑页（新建 kitId=null / 编辑指定包——表单回填本地配置）
class KitEditorPage extends ConsumerWidget {
  const KitEditorPage({super.key, this.kitId, this.closeGuard});

  final String? kitId;

  /// 全屏壳返回守卫（2026-11-12 铺开批⑦）。
  final FormCloseGuard? closeGuard;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 2026-10-24 统一弹窗模式（项目决策）：Scaffold/AppBar → FormSheet
    final l10n = AppLocalizations.of(context)!;
    return FormSheet(
      // 全屏铺开批⑦：标题已上移壳 AppBar
      title: closeGuard == null ? Text(l10n.kitConfigure) : null,
      child: _KitEditor(kitId: kitId, closeGuard: closeGuard),
    );
  }
}

/// 配置表单（新建与编辑共用；编辑时回填该包本地配置）
class _KitEditor extends ConsumerStatefulWidget {
  const _KitEditor({this.kitId, this.closeGuard});

  /// null=新建；否则编辑该包（回填其本地配置，保存走 PUT /:id）
  final String? kitId;

  /// 全屏壳返回守卫（2026-11-12 铺开批⑦——KitEditorPage 透传）。
  final FormCloseGuard? closeGuard;

  @override
  ConsumerState<_KitEditor> createState() => _KitEditorState();
}

class _KitEditorState extends ConsumerState<_KitEditor> {
  /// 未保存修改判定（2026-11-12 铺开批⑦）：编辑态打开即视为要改
  ///（回填后逐字段基线不可辨）；新建态=任一内容非空。
  bool get _dirty =>
      widget.kitId != null ||
      _customDays.text.isNotEmpty ||
      _note.text.isNotEmpty ||
      _waitDays != 7 ||
      _domains.isNotEmpty ||
      _contacts.isNotEmpty ||
      _vaultUuids.isNotEmpty;

  Future<bool> _confirmClose() async {
    if (!_dirty) return true;
    final l10n = AppLocalizations.of(context)!;
    return confirmDialog(
      context,
      message: l10n.formDiscardChangesHint,
      confirmLabel: l10n.formDiscardChangesConfirm,
      confirmColor: Theme.of(context).colorScheme.error,
    );
  }

  final _customDays = TextEditingController();
  int _waitDays = 7;
  Set<String> _domains = {};
  Set<String> _vaultUuids = {};
  final _note = TextEditingController();
  List<_ContactDraft> _contacts = [];
  // 随包文件全局池（P4 指定文件）：[{uuid, name}]——所有应急包共用
  List<Map<String, Object?>> _kitFiles = [];
  bool _addingFile = false;
  bool _saving = false;
  bool _loaded = false;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    widget.closeGuard?.bind(_confirmClose);
    _loadKitFiles();
  }

  Future<void> _loadKitFiles() async {
    final rows = await ref.read(dbProvider).rs.scan(kKitFilesTable);
    if (!mounted) return;
    setState(() => _kitFiles = rows
        .where((r) => r['deleted'] != true)
        .map((r) => {'uuid': r['uuid'], 'name': r['name']})
        .toList());
  }

  /// 添加随包文件（多选）：文件本体经照片管线入库（FEK 加密/内容寻址），
  /// 行进 kit_files 全局池（kind='file'——同附件通道跨设备同步）。
  Future<void> _addKitFiles() async {
    if (_addingFile) return;
    setState(() => _addingFile = true);
    try {
      final picked = await openFiles();
      final db = ref.read(dbProvider);
      final store = await ref.read(itemPhotoStoreProvider.future);
      final now = nowUtcIso(); // 2026-12-06 深审修复：定长 27 字符（LWW 字典序前提）
      for (final f in picked) {
        final bytes = await f.readAsBytes();
        final ext = f.name.contains('.')
            ? f.name.substring(f.name.lastIndexOf('.') + 1).toLowerCase()
            : 'bin';
        final saved = await store.save(bytes, ext: ext);
        await db.rs.put(kKitFilesTable, {
          'uuid': newUuid(),
          'owner_id': 'me',
          'created_at': now,
          'updated_at': now,
          'deleted': false,
          'name': f.name,
          'photo_meta': encodePhotoMeta([
            ItemPhotoMetaEntry(
                file: saved.file, fek: saved.fek, note: f.name, kind: 'file'),
          ]),
        });
      }
      await _loadKitFiles();
    } finally {
      if (mounted) setState(() => _addingFile = false);
    }
  }

  /// 移除随包文件（软删——包不再包含；文件本体由照片管线孤儿清理收尾）
  Future<void> _removeKitFile(String uuid) async {
    final db = ref.read(dbProvider);
    final row = await db.rs.byUuid(kKitFilesTable, uuid);
    if (row == null) return;
    await db.rs.put(kKitFilesTable, {
      ...row,
      'updated_at': nowUtcIso(), // 2026-12-06 深审修复：定长 27 字符
      'deleted': true,
    });
    await _loadKitFiles();
  }

  @override
  void dispose() {
    _customDays.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _loadExisting() async {
    if (_loaded || _loading) return;
    _loading = true;
    try {
      // 新建（kitId=null）不预填——多包模型下「沿用上包配置」是错误行为
      // （B7 验收③实锚：槽位/档位被上一包污染）；仅编辑时回填该包配置
      if (widget.kitId == null) {
        _loaded = true;
        return;
      }
      final cfg =
          await ref.read(kitServiceProvider).localConfigOf(widget.kitId);
      if (!mounted) return;
      if (cfg == null) {
        // 审查 B6-013：读不到（密钥未解锁/暂不可用）不置 _loaded——下次
        // build 重试；旧实现一次失败永不再回填，空表单可被误保存。
        return;
      }
      setState(() {
        _waitDays = cfg['wait_days'] as int? ?? 7;
        if (!kitWaitDayChoices().contains(_waitDays)) {
          _customDays.text = '$_waitDays';
        }
        _domains = {...?((cfg['domains'] as List?)?.cast<String>())};
        _vaultUuids = {...?((cfg['vault_uuids'] as List?)?.cast<String>())};
        _note.text = cfg['note'] as String? ?? '';
        _contacts = (cfg['contacts'] as List? ?? [])
            .map((c) => _ContactDraft.fromStored(
                c as Map, regenerateCode: false))
            .toList();
      });
      _loaded = true;
    } finally {
      _loading = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    _loadExisting();
    final vaultEntries = ref.watch(vaultEntriesProvider).valueOrNull ?? const [];

    return Card(
      child: Padding(
        padding: EdgeInsets.all(sectionPadding()),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 等待期
            Text(l10n.kitWaitDays, style: _labelStyle(context)),
            Wrap(
              spacing: tightGap(),
              children: [
                for (final d in kitWaitDayChoices())
                  ChoiceChip(
                    label: Text('$d'),
                    selected: _waitDays == d && _customDays.text.isEmpty,
                    onSelected: (_) => setState(() {
                      _waitDays = d;
                      _customDays.clear();
                    }),
                  ),
                SizedBox(
                  width: kKitCustomDaysFieldWidth,
                  child: TextField(
                    controller: _customDays,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(hintText: l10n.kitWaitDaysCustom, isDense: true),
                    onChanged: (v) => setState(() {
                      final n = int.tryParse(v);
                      if (n != null &&
                          n >= kitWaitDaysMin() &&
                          n <= kitWaitDaysMax()) {
                        _waitDays = n;
                      }
                    }),
                  ),
                ),
              ],
            ),
            SizedBox(height: formGap()),
            Text(l10n.kitWaitDaysHint,
                style: textCaption(context)),
            SizedBox(height: formGap()),

            // 域勾选（清单单点：PackageDomains.selectableDomains——CR-B6-009）
            Text(l10n.kitDomains, style: _labelStyle(context)),
            for (final d in PackageDomains.selectableDomains)
              SwitchListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(_domainLabel(l10n, d)),
                value: _domains.contains(d),
                onChanged: (v) => setState(() =>
                    v ? _domains.add(d) : _domains.remove(d)),
              ),
            SizedBox(height: formGap()),

            // vault 条目（默认不含；勾选明示风险）
            Text(l10n.kitVaultPick, style: _labelStyle(context)),
            if (vaultEntries.isEmpty)
              Text(l10n.kitVaultEmpty,
                  style: textCaption(context))
            else
              Wrap(
                spacing: tightGap(),
                runSpacing: tightGap(),
                children: [
                  for (final e in vaultEntries)
                    FilterChip(
                      label: Text(e.site, style: TextStyle(fontSize: fontSizeSm())),
                      selected: _vaultUuids.contains(e.uuid),
                      onSelected: (v) => setState(() =>
                          v ? _vaultUuids.add(e.uuid) : _vaultUuids.remove(e.uuid)),
                    ),
                ],
              ),
            SizedBox(height: formGap()),

            // 随包文件（P4 指定文件：全局池——所有应急包共用；任意类型
            // 文件经照片管线加密入库，随每个包的 files/ 原样字节进包）
            Text(l10n.kitFilesSection, style: _labelStyle(context)),
            if (_kitFiles.isEmpty)
              Text(l10n.kitFilesEmpty, style: textCaption(context))
            else
              for (final f in _kitFiles)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.attach_file, size: 18),
                  title: Text('${f['name']}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, size: 18),
                    onPressed: () => _removeKitFile(f['uuid'] as String),
                  ),
                ),
            OutlinedButton.icon(
              onPressed: _addingFile ? null : _addKitFiles,
              icon: _addingFile
                  ? SizedBox(
                      width: progressSize(),
                      height: progressSize(),
                      child: const CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.upload_file_outlined, size: 18),
              label: Text(l10n.kitFilesAdd),
            ),
            SizedBox(height: formGap()),

            // 留言
            TextField(
              controller: _note,
              maxLines: 3,
              decoration: InputDecoration(
                  labelText: l10n.kitNote, hintText: l10n.kitNoteHint, border: const OutlineInputBorder()),
            ),
            SizedBox(height: formGap()),

            // 联系人（1-3）
            Text(l10n.kitContacts, style: _labelStyle(context)),
            for (final c in _contacts) _contactTile(context, c),
            if (_contacts.length < kitContactsMax())
              OutlinedButton.icon(
                onPressed: () => setState(() => _contacts
                    .add(_ContactDraft.fresh(slot: _nextFreeSlot()))),
                icon: const Icon(Icons.person_add_alt_outlined, size: 18),
                label: Text(l10n.kitAddContact),
              ),
            SizedBox(height: formGap()),

            // 批A3（用户反馈）：无取消=点开输入法后唯一退出是强杀 App——
            // 取消/保存并排（dialogDismissAction 统一件）
            Row(children: [
              Expanded(
                child: TextButton(
                  onPressed: _saving ? null : () => Navigator.pop(context),
                  child: Text(l10n.cancel),
                ),
              ),
              SizedBox(width: formGap()),
              Expanded(
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? SizedBox(
                          width: progressSize(),
                          height: progressSize(),
                          child: const CircularProgressIndicator(strokeWidth: 2))
                      : Text(l10n.kitSave),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  TextStyle _labelStyle(BuildContext context) => TextStyle(
      fontSize: fontSizeBase(), fontWeight: FontWeight.w600, color: context.tokens.textPrimary);

  String _domainLabel(AppLocalizations l10n, String d) => _kitDomainLabel(l10n, d);

  /// 下一个空闲槽位（1..max 最小值）——CR-B6-002：旧「长度+1」在删除中间
  /// 槽位后与既有槽位重复（服务端 400 BAD_SLOTS）
  int _nextFreeSlot() {
    final used = _contacts.map((c) => c.slot).toSet();
    for (var s = 1; s <= kitContactsMax(); s++) {
      if (!used.contains(s)) return s;
    }
    return _contacts.length + 1;
  }

  Widget _contactTile(BuildContext context, _ContactDraft c) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: fineGap()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 20),
                onPressed: () => setState(() => _contacts.remove(c)),
              ),
            ],
          ),
          SizedBox(height: formGap()),
          Row(
            children: [
              Expanded(
                child: SelectableText('${l10n.kitClaimCode}：${c.claimCode}',
                    style: TextStyle(
                        fontSize: fontSizeBase(),
                        fontWeight: FontWeight.w600,
                        fontFeatures: kTabularNums)),
              ),
              TextButton(
                onPressed: () => setState(() => c.regenerate()),
                child: Text(l10n.kitRegenerate),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    if (_contacts.isEmpty) {
      showAppSnackBar(context, message: l10n.kitErrNoContact, isError: true);
      return;
    }
    if (_domains.isEmpty && _vaultUuids.isEmpty) {
      showAppSnackBar(context, message: l10n.kitErrNoContent, isError: true);
      return;
    }
    // 审查 B6-013：自定义等待期非法输入不得静默沿用旧值（旧实现 onChanged
    // 忽略 0/超界值，保存用上一次天数且无提示）——保存前以输入框为准校验。
    final waitDays = resolveWaitDays(_waitDays, _customDays.text);
    if (waitDays == null) {
      showAppSnackBar(
          context,
          message: l10n.kitWaitDaysInvalid(
              kitWaitDaysMin().toString(), kitWaitDaysMax().toString()),
          isError: true);
      return;
    }
    setState(() => _saving = true);
    final res = await ref.read(kitServiceProvider).saveKit(
          kitId: widget.kitId,
          waitDays: waitDays,
          domains: _domains,
          vaultUuids: _vaultUuids.toList(),
          note: _note.text,
          contacts: _contacts
              .map((c) => KitContactConfig(
                  slot: c.slot,
                  claimCode: c.claimCode))
              .toList(),
        );
    if (!mounted) return;
    setState(() => _saving = false);
    if (!res.ok) {
      showAppSnackBar(context, message: kitSaveErrorText(l10n, res), isError: true);
      return;
    }
    await showKeyboardSafeDialog<void>(
      context: context,
      builder: (dctx) => AlertDialog(
        title: Text(l10n.kitSavedTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.kitClaimMaterialHint,
                  style: TextStyle(fontSize: fontSizeXs(), color: Theme.of(dctx).colorScheme.error)),
              SizedBox(height: formGap()),
              // 领取人视角材料（B2 反馈②：链接+领取码，槽位不暴露给领取人；
              // 主人弹层内仍标槽位便于分发管理）
              for (final m in res.materials) _MaterialView(m: m, showSlotLabel: true),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dctx),
            child: Text(l10n.kitMaterialCopied),
          ),
        ],
      ),
    );
    ref.invalidate(kitsProvider);
    if (mounted) Navigator.of(context).pop(); // 保存成功回上级（列表/详情）
  }
}

class _ContactDraft {
  // 2026-11-05 ⑭：takeover/readonly 档位随概念废除——联系人=纯领取码槽
  _ContactDraft(this.slot, this.claimCode);
  _ContactDraft.fresh({required this.slot})
      : claimCode = KitCipher.newClaimCode();
  _ContactDraft.fromStored(Map c, {required bool regenerateCode})
      : slot = c['slot'] as int,
        claimCode = regenerateCode ? KitCipher.newClaimCode() : c['code'] as String;

  int slot;
  String claimCode;

  void regenerate() => claimCode = KitCipher.newClaimCode();
}
