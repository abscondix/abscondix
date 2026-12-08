/// 存储用量卡（2026-10-24 重设计·负责人 6 行布局方案）：
/// 双列对比（本机 / 云端）——记录、文件、备份（本机恒 -）、占用空间
/// 四行 + 云端空间构成环形图（记录/文件/备份三分项）+ 云端配额总用量行
/// + 口径注脚（计数含回收站待清行；云端为账号级聚合）。
/// 2026-10-15 原版（本机两行+云端三行顺序罗列）已被本布局替代。
library;

import 'dart:math' show pi;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/data_size.dart';
import '../../core/storage_usage.dart';
import '../../core/theme.dart';
import '../../core/ui.dart' show ManageGroupCard;
import '../../data/app_db.dart';
import '../../l10n/app_localizations.dart';
import '../ledger/providers.dart' show dbProvider;
import '../sync/account_flows.dart' show MyUsage;
import '../sync/sync_providers.dart';

/// 本机存储统计快照（记录行数 + 目录/库实测；web=dir 恒 null→列显示 -）。
typedef _LocalStats = ({int rowCount, LocalStorageStats? dir});

class StorageUsageSection extends ConsumerWidget {
  const StorageUsageSection({super.key});

  /// 本机记录行数（records 单表路由全量——与云端 /e2ee/usage 聚合同口径，
  /// 含软删墓碑：计数口径见卡底注脚）
  Future<int> _localRecordCount(AppDb db) async {
    final r = await db.customSelect('SELECT COUNT(*) AS c FROM records',
        readsFrom: {db.records}).get();
    return r.first.read<int>('c');
  }

  Future<_LocalStats> _stats(AppDb db) async {
    if (kIsWeb) return (rowCount: 0, dir: null);
    final (rows, dir) = await (
      _localRecordCount(db),
      localStorageUsage(),
    ).wait;
    return (rowCount: rows, dir: dir);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final usage = ref.watch(myUsageProvider).valueOrNull;
    final cloud = usage;

    return ManageGroupCard(
      title: l10n.storageUsageTitle,
      children: [
        Padding(
          padding: EdgeInsets.all(tightGap() + 2),
          child: FutureBuilder<_LocalStats>(
            future: _stats(ref.read(dbProvider)),
            builder: (_, snap) {
              final s = snap.data;
              final localRows = kIsWeb ? '-' : '${s?.rowCount ?? 0}';
              final localFiles = kIsWeb ? '-' : '${s?.dir?.fileCount ?? 0}';
              final localSpace = kIsWeb
                  ? '-'
                  : _fmt((s?.dir?.dbBytes ?? 0) + (s?.dir?.fileBytes ?? 0));
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _row(context, l10n.storageLabelRecords, localRows,
                      cloud == null ? '-' : '${cloud.rows}'),
                  _row(context, l10n.storageLabelFiles, localFiles,
                      cloud == null ? '-' : '${cloud.blobs}'),
                  // 备份只在服务端（本机无备份文件语义）——本机列恒 -
                  _row(context, l10n.storageLabelBackup, '-',
                      cloud == null ? '-' : '${cloud.backupFiles}'),
                  _row(context, l10n.storageLabelSpace, localSpace,
                      cloud == null ? '-' : _fmt(_cloudTotal(cloud))),
                  if (cloud != null && _cloudTotal(cloud) > 0) ...[
                    SizedBox(height: blockGap()),
                    _pie(context, l10n, cloud),
                  ],
                  if (cloud != null) ...[
                    SizedBox(height: blockGap()),
                    _quotaBar(context, l10n, cloud),
                  ] else
                    Padding(
                      padding: EdgeInsets.only(top: fineGap()),
                      child: Text(l10n.storageCloudUnavailable,
                          style: textCaption(context)),
                    ),
                  Padding(
                    padding: EdgeInsets.only(top: fineGap()),
                    child: Text(l10n.storageCountHint,
                        style: textCaption(context)),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  static int _cloudTotal(MyUsage u) =>
      u.rowsBytes + u.blobsBytes + u.backupBytes;

  /// 字节人性化（MB 1 位小数 / GB 2 位小数；金额无关，展示层格式化）
  static String _fmt(int bytes) => bytes >= bytesPerGiB()
      ? '${gbLabel(bytes, decimals: 2)} GB'
      : '${(bytes / bytesPerMiB()).toStringAsFixed(1)} MB';

  /// 双列行：label 左，右「本机 / 云端」值（tabular 对齐）
  Widget _row(BuildContext context, String label, String localV,
      String cloudV) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: tightGap()),
      child: Row(children: [
        Expanded(child: Text(label, style: textBodySecondary(context))),
        Text('$localV / $cloudV',
            style: TextStyle(
                fontSize: fontSizeBase(),
                fontFeatures: kTabularNums,
                color: context.tokens.textPrimary)),
      ]),
    );
  }

  /// 云端空间构成环形图（2026-10-24 重设计第五行）：三分项扇环 +
  /// 图例（色点+标签+百分比+分项字节）；中心=云端总占用。
  Widget _pie(BuildContext context, AppLocalizations l10n, MyUsage u) {
    final total = _cloudTotal(u);
    final theme = Theme.of(context);
    final colors = [
      theme.colorScheme.primary, // 记录
      theme.colorScheme.tertiary, // 文件
      Colors.blueGrey, // 备份
    ];
    // 2026-11-22 合并批：密文分项标签带条数（负责人定稿——显示时
    // 密文数量及其大小单列）
    final legends = [
      ('${l10n.storageLabelRecords} · ${l10n.storageRowsCountN(u.rows)}',
          u.rowsBytes),
      (l10n.storageLabelFiles, u.blobsBytes),
      (l10n.storageLabelBackup, u.backupBytes),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.storagePieTitle, style: textCaption(context)),
        SizedBox(height: fineGap()),
        Row(children: [
          SizedBox(
            width: storagePieSize(),
            height: storagePieSize(),
            child: Stack(alignment: Alignment.center, children: [
              CustomPaint(
                key: const ValueKey('storage-pie'),
                size: Size.square(storagePieSize()),
                painter: _DonutPiePainter(
                  segments: [for (final (_, b) in legends) b],
                  colors: colors,
                ),
              ),
              Text(_fmt(total),
                  style: textCaption(context)
                      .copyWith(fontWeight: FontWeight.bold)),
            ]),
          ),
          SizedBox(width: blockGap()),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < legends.length; i++)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: fineGap() / 2),
                    child: Row(children: [
                      Container(
                        width: storagePieLegendDot(),
                        height: storagePieLegendDot(),
                        decoration: BoxDecoration(
                            color: colors[i], shape: BoxShape.circle),
                      ),
                      SizedBox(width: tightGap()),
                      Expanded(
                          child: Text(legends[i].$1,
                              style: textBodySecondary(context))),
                      Text(
                          '${(legends[i].$2 / total * 100).round()}% · ${_fmt(legends[i].$2)}',
                          style: TextStyle(
                              fontSize: fontSizeBase(),
                              fontFeatures: kTabularNums,
                              color: context.tokens.textPrimary)),
                    ]),
                  ),
              ],
            ),
          ),
        ]),
      ],
    );
  }

  /// 云端配额总用量行（2026-10-24 重设计第六行；2026-11-22 合并批改版：
  /// 单一存储容量配额（server 1.11.0 quota.storage_bytes——密文/照片/备份
  /// 合并计量；0=不限）。
  Widget _quotaBar(BuildContext context, AppLocalizations l10n, MyUsage u) {
    final usedBytes = _cloudTotal(u);
    final quotaBytes = u.quotaStorageBytes;

    if (quotaBytes <= 0) {
      return Text('${l10n.storageTotalUsed}: ${_fmt(usedBytes)}（${l10n.storageUnlimited}）',
          style: textCaption(context));
    }

    final pct = (usedBytes / quotaBytes * 100).clamp(0.0, 100.0);
    final theme = Theme.of(context);
    final barColor = pct > 90
        ? theme.colorScheme.error
        : pct > 70
            ? Colors.orange
            : theme.colorScheme.primary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${l10n.storageTotalUsed}: ${_fmt(usedBytes)} / ${_fmt(quotaBytes)}',
                style: textCaption(context)),
            Text('${pct.toStringAsFixed(0)}%',
                style: textCaption(context).copyWith(
                    color: barColor, fontWeight: FontWeight.bold)),
          ],
        ),
        SizedBox(height: fineGap()),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: usedBytes / quotaBytes,
            minHeight: 6,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            color: barColor,
          ),
        ),
      ],
    );
  }
}

/// 占比 → 环形弧段（起始 12 点方向 -π/2 顺时针；末段吸收累计浮点残差
/// 保证整圆闭合）。公开纯函数=可测——2026-10-24 真机实锚：旧实现末段
/// 收尾角误用 π/2（应为 -π/2/差 π），0.5% 的备份段被画成半圈灰弧盖掉
/// 前段，图例与图形不符；widget 测试只断图例文本未断几何，故抽函数钉死。
List<({double start, double sweep, int idx})> donutArcs(List<int> segments) {
  final total = segments.fold<int>(0, (a, b) => a + b);
  if (total <= 0) return const [];
  final arcs = <({double start, double sweep, int idx})>[];
  var start = -pi / 2;
  for (var i = 0; i < segments.length; i++) {
    final sweep = segments[i] / total * 2 * pi;
    if (sweep <= 0) continue;
    arcs.add((start: start, sweep: sweep, idx: i));
    start += sweep;
  }
  if (arcs.isNotEmpty) {
    final last = arcs.removeLast();
    arcs.add(
        (start: last.start, sweep: -pi / 2 + 2 * pi - last.start, idx: last.idx));
  }
  return arcs;
}

/// 环形图 painter（2026-10-24 存储用量重设计）：弧段来自 [donutArcs]
/// （单源——几何正确性由其测试钉死）。
class _DonutPiePainter extends CustomPainter {
  _DonutPiePainter({required this.segments, required this.colors});

  final List<int> segments;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (segments.fold<int>(0, (a, b) => a + b) <= 0) return;
    final rect = Offset.zero & size;
    final stroke = size.width * 0.3;
    final inset = rect.deflate(stroke / 2);
    final arcs = donutArcs(segments);
    for (final a in arcs) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt
        ..color = colors[a.idx % colors.length];
      canvas.drawArc(inset, a.start, a.sweep, false, paint);
    }
  }

  @override
  bool shouldRepaint(_DonutPiePainter old) =>
      old.segments != segments || old.colors != colors;
}
