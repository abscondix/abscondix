/// 域注册表（IA 定稿 C 内核：导航数据驱动——新数据品类=注册一行）
///
/// P1 基建件：定义域规格与断点策略；P2 壳切换接入渲染。
/// 断点（律 12）：390-420 底栏四域（本批实现）；600-700 Rail / 800+ 多栏
/// ——架构预留（分枝空位），有折叠屏设备再开批（2026-10-08 拍板）。
library;

import 'package:flutter/material.dart';

/// 域规格：id 稳定（存 tab 偏好用）；label 走调用方 l10n（本件零文案——律 8）
class DomainSpec {
  final String id;
  final IconData icon;
  final IconData selectedIcon;
  final WidgetBuilder builder;
  const DomainSpec({
    required this.id,
    required this.icon,
    required this.selectedIcon,
    required this.builder,
  });
}

/// 域注册表（新 UI 导航唯一数据源）
class DomainRegistry {
  const DomainRegistry._();
  static const List<DomainSpec> domains = [];

  /// 注册新域（编译期常量表由壳文件维护；此 API 供测试构造用）
  static List<DomainSpec> withDomain(List<DomainSpec> base, DomainSpec extra) =>
      [...base, extra];
}

/// 断点策略（律 12：窄=底栏 / 中=Rail / 宽=多栏——中宽仅预留）
enum DtBreakpoint { compact, medium, expanded }

DtBreakpoint dtBreakpointOf(double width) {
  if (width < 600) return DtBreakpoint.compact; // 390-420 基线带
  if (width < 800) return DtBreakpoint.medium; // 预留（Rail，未实现）
  return DtBreakpoint.expanded; // 预留（多栏，未实现）
}

/// 底栏导航容量（compact 断点）：四域直显；注册数超出时前 3+「更多」
/// （当前四域正好满员；未来新增第五域自动生效本策略）
const int dtCompactTabMax = 4;
