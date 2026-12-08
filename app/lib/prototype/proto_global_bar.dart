/// 全局条（IA 定稿）：⌘K 搜索·跳转 / 通知中心 / abscondix 盾标。
/// 右上角规范：页面右上角只允许本条的全局动作；域动作进各域。
library;

import 'package:flutter/material.dart';

import 'proto_command_palette.dart';
import 'proto_settings.dart';
import 'proto_theme.dart';

class ProtoGlobalBar extends StatelessWidget implements PreferredSizeWidget {
  const ProtoGlobalBar({super.key, this.preferredHeight = 104});

  final double preferredHeight;

  @override
  Size get preferredSize => Size.fromHeight(preferredHeight);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
        child: Row(children: [
          Expanded(child: _kBar(context)),
          const SizedBox(width: 6),
          Stack(children: [
            _iconBtn(context, Icons.notifications_outlined, () {}),
            const Positioned(
              top: 10, right: 11,
              child: _RedDot(),
            ),
          ]),
          const SizedBox(width: 6),
          const _AbscondixBadge(),
        ]),
      ),
    );
  }
}

class _RedDot extends StatelessWidget {
  const _RedDot();
  @override
  Widget build(BuildContext context) => Container(
        width: 8, height: 8,
        decoration: const BoxDecoration(
            color: Color(0xFFB3261E), shape: BoxShape.circle),
      );
}

/// abscondix 盾标（品牌位；旧品牌字已全库清除——2026-10-08 拍板）
class _AbscondixBadge extends StatelessWidget {
  const _AbscondixBadge();
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ProtoSettingsPage())),
      child: Container(
      width: 38, height: 38,
      decoration: const BoxDecoration(
          color: ProtoTokens.primary, shape: BoxShape.circle),
      child: Center(
        child: ClipPath(
          clipper: _ShieldClipper(),
          child: Container(
            width: 20, height: 24,
            color: ProtoTokens.onPrimary,
            alignment: Alignment.center,
            child: const Text('t',
                style: TextStyle(
                    color: ProtoTokens.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    height: 1.0)),
          ),
        ),
      ),
    ),
    );
  }
}

class _ShieldClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height * .12)
      ..lineTo(size.width, size.height * .55)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(0, size.height * .55)
      ..lineTo(0, size.height * .12)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

Widget _kBar(BuildContext context) {
  return GestureDetector(
    onTap: () => showProtoPalette(context), // v7：三模式命令面板
    child: Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: ProtoTokens.surfaceContainer,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(children: [
        Icon(Icons.search, size: 20, color: ProtoTokens.onSurfaceVariant),
        const SizedBox(width: 8),
        Text('⌘K · 搜索、跳转',
            style: TextStyle(fontSize: 15, color: ProtoTokens.onSurfaceVariant)),
        const Spacer(),
      ]),
    ),
  );
}

Widget _iconBtn(BuildContext context, IconData icon, VoidCallback onTap) {
  return Material(
    color: Colors.transparent,
    shape: const CircleBorder(),
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: SizedBox(
        width: 44, height: 44,
        child: Icon(icon, size: 22, color: ProtoTokens.onSurfaceVariant),
      ),
    ),
  );
}

