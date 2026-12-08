/// 品牌标（2026-11-07 图标批）：双「凹」钳口夹持竖菱（钻石）——
/// 与商标申请图/应用图标同几何（docs/brand/logo-candidates）。
///
/// 用途：全局条右上身份位回落（global_bar）、头像回落（avatar）。
/// 单色矢量绘制（颜色随主题注入）——彩色完整版只在启动图标/通知源图
/// 里出现，UI 内徽标保持主题单色（亮度切换/重绘纪律）。
library;

import 'package:flutter/material.dart';

/// 品牌标几何（源：商标 SVG 150 空间；bbox 归一化在 painter 内做）
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 24, this.color});

  /// 边长（标志为竖长形：宽≈0.688×高——按高对齐 [size]，宽自适应）
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.onSurface;
    return CustomPaint(
      size: Size(size * 0.688, size),
      painter: _BrandMarkPainter(color: c),
    );
  }
}

/// 品牌色常量（2026-11-08 图标终稿口径：墨青底+白线双色）——徽标等品牌位
/// 统一取此处（主题色是 UI 概念，品牌位不随主题漂移）
const Color kBrandInk = Color(0xFF16333C);
const Color kBrandOnInk = Color(0xFFFFFFFF);

class _BrandMarkPainter extends CustomPainter {
  _BrandMarkPainter({required this.color});

  final Color color;

  // 商标几何锚点（150 空间）
  static const _top = [
    (62.36076, 45.28228), (137.63924, 45.28228), (137.63924, 90.00076),
    (117.64076, 90.00076), (117.64076, 65.28076), (82.35924, 65.28076),
    (82.35924, 90.00076), (62.36076, 90.00076),
  ];
  static const _bot = [
    (62.36076, 154.71772), (62.36076, 109.99924), (82.35924, 109.99924),
    (82.35924, 134.71924), (117.64076, 134.71924), (117.64076, 109.99924),
    (137.63924, 109.99924), (137.63924, 154.71772),
  ];
  // 窄双菱（2026-11-08 定稿几何：宽 21.8/颗高 6.74，与原竖菱同宽）
  static const _dias = [
    [
      (100.0, 93.26257), (110.90199, 96.631285), (100.0, 100.0),
      (89.09801, 96.631285),
    ],
    [
      (100.0, 100.0), (110.90199, 103.368715), (100.0, 106.73743),
      (89.09801, 103.368715),
    ],
  ];

  static double _x(double v, double w) => (v - 62.36076) / 75.27848 * w;
  static double _y(double v, double h) => (v - 45.28228) / 109.43544 * h;

  Path _poly(List<(double, double)> pts, Size s) {
    final p = Path()..moveTo(_x(pts[0].$1, s.width), _y(pts[0].$2, s.height));
    for (final (x, y) in pts.skip(1)) {
      p.lineTo(_x(x, s.width), _y(y, s.height));
    }
    return p..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    // 小尺寸下描边线会糊成灰——UI 徽标用实形剪影（凹+双菱全填充）
    canvas.drawPath(_poly(_top, size), paint);
    canvas.drawPath(_poly(_bot, size), paint);
    for (final d in _dias) {
      canvas.drawPath(_poly(d, size), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BrandMarkPainter old) => old.color != color;
}
