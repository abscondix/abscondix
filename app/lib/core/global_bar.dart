/// 全局条 core 件（IA 定稿：每页常驻——⌘K 搜索·AI / 通知 / 盾标）
///
/// 从原型 proto_global_bar 提升；**零文案**（律 8：提示语由调用方 l10n
/// 传入）；右上角规范（律 4）的唯一合法内容。
library;

import 'package:flutter/material.dart';

import 'avatar.dart' show AvatarBadge;
import 'brand_mark.dart' show BrandMark, kBrandInk, kBrandOnInk;
import 'design_tokens.dart';

class DtGlobalBar extends StatelessWidget implements PreferredSizeWidget {
  /// 搜索条提示文案（调用方 l10n）
  final String searchHint;

  /// 搜索条点击（=打开命令面板）；AI sparkle 尾标随条展示（v10 统一框）
  final VoidCallback onSearchTap;

  /// 通知点击；hasAlerts=红点
  final VoidCallback? onNotificationsTap;
  final bool hasAlerts;

  /// 盾标/头像点击（=设置中心）
  final VoidCallback onBadgeTap;

  /// 用户头像 id（件⑥；账号体系批 2026-10-16：矢量 id 或内嵌 data URL
  /// ——非 null 时右上身份位渲染用户头像；null/未知值=盾标回落，导航
  /// 语义不变；公开 URL 链路已撤）
  final String? avatarId;

  const DtGlobalBar({
    super.key,
    required this.searchHint,
    required this.onSearchTap,
    this.onLockTap,
    this.onNotificationsTap,
    this.hasAlerts = false,
    required this.onBadgeTap,
    this.avatarId,
  });

  /// 六轮：锁定（全局动作一级——原藏管理根顶行两层深）
  final VoidCallback? onLockTap;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
        child: Row(children: [
          Expanded(child: _searchBar(context)),
          const SizedBox(width: 6),
          _iconBtn(context, Icons.notifications_outlined, onNotificationsTap,
              alert: hasAlerts),
          // 六轮：锁定钮（铃与盾标间——安全动作组相邻）
          if (onLockTap != null) ...[
            const SizedBox(width: 6),
            _iconBtn(context, Icons.lock_outline, onLockTap),
          ],
          const SizedBox(width: 6),
          _badge(),
        ]),
      ),
    );
  }

  Widget _searchBar(BuildContext context) {
    return GestureDetector(
      onTap: onSearchTap,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: context.dt.surfaceContainer,
          borderRadius: BorderRadius.circular(DtRadius.card),
        ),
        child: Row(children: [
          Icon(Icons.search, size: 20, color: context.dt.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(
            child: Text(searchHint,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 15, color: context.dt.onSurfaceVariant)),
          ),
        ]),
      ),
    );
  }

  Widget _iconBtn(BuildContext context, IconData icon, VoidCallback? onTap,
      {bool alert = false}) {
    return Stack(children: [
      Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(icon, size: 22, color: context.dt.onSurfaceVariant),
          ),
        ),
      ),
      if (alert)
        const Positioned(
          top: 10, right: 11,
          child: _Dot(),
        ),
    ]);
  }

  /// 身份位（件⑥）：有头像=用户头像（身份位替换品牌位）；无=品牌标
  /// （未登录/未设置/未知 id 回落——AvatarBadge 内建品牌标回落）。
  /// 语义标签恒「设置」（2026-10-17 nightly 实锚：头像/盾标两态下 e2e
  /// 锚漂移——Semantics 恒定=导航锚稳定，与视觉态解耦）
  Widget _badge() {
    return Semantics(
      label: '设置',
      button: true,
      child: GestureDetector(
        onTap: onBadgeTap,
        child: avatarId != null
            ? AvatarBadge(avatarId: avatarId, size: 38)
            : _brandFallback(),
      ),
    );
  }

  /// 品牌标回落（2026-11-08 终稿批：圆底=品牌墨青 kBrandInk——徽标是品牌位
  /// 不随主题绿漂移；标形=商标同几何，见 core/brand_mark.dart）
  Widget _brandFallback() {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
          color: kBrandInk, shape: BoxShape.circle),
      child: Center(
        child: BrandMark(size: 22, color: kBrandOnInk),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot();
  @override
  Widget build(BuildContext context) => Container(
        width: 8, height: 8,
        decoration: BoxDecoration(
            color: context.dt.error, shape: BoxShape.circle),
      );
}
// _ShieldClipper 已随 2026-11-07 图标批退役（盾形→双凹夹菱品牌标，
// 见 core/brand_mark.dart BrandMark）
