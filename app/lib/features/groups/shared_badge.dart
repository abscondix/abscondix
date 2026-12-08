/// 共享行徽章（unify 反馈修6，2026-09-22）：业务列表行上标示「来自哪个共享组、
/// 哪个用户」——组=色点+组名（gid 哈希取色，多组显示首个+N）；owner 非本人时
/// 附短标识（uid 前 8 位=注册即有的稳定标识，满足「注册自动生成」诉求）。
///
/// 显示规则：无组标**且** owner 是自己（me/myUid）→ 零渲染（自己的私有行
/// 不加噪音）；其余组合按需显示组徽章/owner 标识。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/theme.dart';
import '../../data/row_store.dart' show RowStore;
import '../../l10n/app_localizations.dart';
import 'group_service.dart';
import 'providers.dart';

class SharedRowBadge extends ConsumerWidget {
  const SharedRowBadge({super.key, this.groupId, this.ownerId});

  /// 行 group_id 列（CSV 多组；null=私有）
  final String? groupId;
  final String? ownerId;

  /// FNV-1a 32 位（审查 B1 P3）：替代 `String.hashCode`——后者跨平台/跨
  /// 版本不保证稳定（同一组在不同端/升级后可能换色）。仅外观，稳定即满足。
  static int _stableHash(String s) {
    var h = 0x811c9dc5;
    for (final c in s.codeUnits) {
      h ^= c;
      h = (h * 0x01000193) & 0xFFFFFFFF;
    }
    return h;
  }

  static Color _colorOf(String key) {
    final h = _stableHash(key);
    final rgb = kSharedBadgePaletteSeeds[h % kSharedBadgePaletteSeeds.length];
    return Color(rgb);
  }

  static String _shortUid(String uid) =>
      uid.length <= 8 ? uid : uid.substring(0, 8);

  /// 徽章是否有可见内容（副标题组件据此决定是否为徽章占独立行）——
  /// 判定口径与 [build] 渲染逻辑完全一致（统一函数，勿在调用侧复写）。
  static bool badgeVisible(String? groupId, String? ownerId, String? myUid) {
    final groups = RowStore.splitGroups(groupId);
    final owner = ownerId ?? 'me';
    final ownRow = owner == 'me' || owner == myUid;
    return groups.isNotEmpty || !ownRow;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = RowStore.splitGroups(groupId);
    final myUid = ref.watch(myUserIdProvider).valueOrNull;
    final owner = ownerId ?? 'me';
    final ownRow = owner == 'me' || owner == myUid;
    if (groups.isEmpty && ownRow) return const SizedBox.shrink();

    // 组名解析（groupsProvider 网络缓存；离线/未拉到=回落短 gid）
    final known = ref.watch(groupsProvider).valueOrNull ?? const <GroupInfo>[];
    final l10n = AppLocalizations.of(context)!;

    final spans = <Widget>[];
    if (groups.isNotEmpty) {
      final first = groups.first;
      final name = known
          .where((g) => g.groupId == first)
          .firstOrNull
          ?.name;
      final label = name ?? _shortUid(first);
      final color = _colorOf(first);
      spans.add(Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: kSharedBadgeDot,
          height: kSharedBadgeDot,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: fineGap()),
        Text(
          groups.length > 1 ? l10n.sharedBadgeN('${groups.length}', label) : label,
          style: TextStyle(
              fontSize: fontSizeXs(),
              color: color,
              fontWeight: FontWeight.w600),
        ),
      ]));
    }
    if (!ownRow) {
      if (spans.isNotEmpty) spans.add(SizedBox(width: rowGap() * 2 / 3));
      spans.add(Text('${l10n.sharedBadgeOwner}${_shortUid(owner)}',
          style: textCaption(context)));
    }
    return Row(mainAxisSize: MainAxisSize.min, children: spans);
  }
}

/// 统一「行副标题 + 共享徽章」组件（2026-10-01 真机验收批根治件）。
///
/// 旧模式：徽章作为 WidgetSpan 排在 `Text.rich` 尾部且 `maxLines:1 +
/// ellipsis`——正文一长徽章即被省略号吃掉（真机实锚：物品副标题
/// `分类　状态　价格` 与未来日程 `日期 · 时刻 · 还有N天 · 重复` 场景下
/// 徽章不可见，用户无从得知共享状态）。
///
/// 本组件：正文可截断（保住行高），徽章**独立成行、永不截断**；徽章
/// 无内容时零占位（与旧版单行渲染完全一致）。八域列表行统一走本件，
/// 禁止再手写 Text.rich+WidgetSpan 徽章模式。
class SharedRowSubtitle extends ConsumerWidget {
  const SharedRowSubtitle({
    super.key,
    required this.text,
    this.style,
    this.maxLines = 1,
    this.groupId,
    this.ownerId,
  });

  /// 副标题正文（可截断）
  final String text;
  final TextStyle? style;
  final int maxLines;

  /// 行 group_id / owner_id（CSV 多组；null=私有）——透传 [SharedRowBadge]
  final String? groupId;
  final String? ownerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final myUid = ref.watch(myUserIdProvider).valueOrNull;
    final body = Text(text,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        style: style);
    if (!SharedRowBadge.badgeVisible(groupId, ownerId, myUid)) {
      return body;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        body,
        SizedBox(height: fineGap() * 0.5),
        SharedRowBadge(groupId: groupId, ownerId: ownerId),
      ],
    );
  }
}
