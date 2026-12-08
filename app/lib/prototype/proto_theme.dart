/// 设计系统 token（v3 定稿 → Flutter ColorScheme）
///
/// v14（P1 批）：**转发 core/design_tokens.dart**——原型沙盒与正式体系
/// 单源（律 10 复用优先，dup-blocks 护栏实锚：两份同值=33 组重复的源头）。
/// 本文件保留 ProtoTokens 名字以最小化原型改动；P2 后原型退役随之删除。
library;

import 'package:flutter/material.dart';

import '../core/design_tokens.dart';

/// 原型用别名（正式代码请直接用 DtColors/DtRadius/DtTheme）
abstract final class ProtoTokens {
  static const primary = DtColors.primary;
  static const onPrimary = DtColors.onPrimary;
  static const primaryContainer = DtColors.primaryContainer;
  static const onPrimaryContainer = DtColors.onPrimaryContainer;
  static const secondaryContainer = Color(0xFFDFF1EC);
  static const onSecondaryContainer = Color(0xFF2F4941);
  static const tertiary = Color(0xFF446E88);
  static const onTertiary = Color(0xFFFFFFFF);
  static const tertiaryContainer = Color(0xFFD3E3EC);
  static const onTertiaryContainer = Color(0xFF0E1F2B);
  static const coralContainer = Color(0xFFFFDAD4);
  static const blueContainer = Color(0xFFD7E7FF);
  static const slateContainer = Color(0xFFDDE3EA);
  static const surface = Color(0xFFF6FAF8); // 原型沙盒：固定亮色（豁免双亮度——沙盒仅亮色走查）
  static const surfaceContainer = Color(0xFFEBF1ED); // 原型沙盒：固定亮色（豁免双亮度——沙盒仅亮色走查）
  static const surfaceContainerHigh = Color(0xFFE0EAE4); // 原型沙盒：固定亮色（豁免双亮度——沙盒仅亮色走查）
  static const surfaceContainerLow = Color(0xFFF1F5F2); // 原型沙盒：固定亮色（豁免双亮度——沙盒仅亮色走查）
  static const onSurface = Color(0xFF171D1B); // 原型沙盒：固定亮色（豁免双亮度——沙盒仅亮色走查）
  static const onSurfaceVariant = Color(0xFF404A47); // 原型沙盒：固定亮色（豁免双亮度——沙盒仅亮色走查）
  static const outlineVariant = Color(0xFFBEC9C3); // 原型沙盒：固定亮色（豁免双亮度——沙盒仅亮色走查）

  static ThemeData theme() => DtTheme.theme();
}
