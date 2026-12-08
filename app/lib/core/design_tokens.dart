/// 设计 token 正式版（新 UI 体系单源 · 十二律律 1）
///
/// 依据：docs/design/ui-code-standards.md + 原型 v13 定稿值。
/// 本文件=新 UI 一切视觉常量的唯一来源；正式页面禁止裸值（律 10）。
/// 与旧 core/theme.dart（现有 UI 的语义五档文字体系）并存——P3 逐域
/// 迁移时旧体系逐步并入，P5 收尾后旧文件退役。
library;

import 'package:flutter/material.dart';

/// 色彩 token（律 3：色彩语义——不漂移，调整须项目决策）。
/// **双亮度色板**（2026-10-18 iOS 夜间模式实锚修复：浅色常量在 dark 主题
/// 下与 Material 白字叠加=「文字颜色混在一起看不清」）：每 token 提供亮/
/// 暗两值，[applyBrightness] 由 buildAppTheme 随主题设定——调用点零改动。
/// 暗=surface 系深灰绿+容器系暗底；primary/onPrimary/error 全亮度共用。
///
/// 2026-10-19：新增 [DtPalette] ThemeExtension——UI 一律走 `context.dt`
/// （依赖 Theme，切换亮度自动重绘；静态 [DtColors] 仅留给静态上下文/
/// 测试/原型，新增 UI 代码禁用）。
abstract final class DtColors {
  /// 当前亮度档（buildAppTheme 设定；默认 light=测试与静态引用安全）
  static Brightness _brightness = Brightness.light;

  /// 主题构建入口设定（buildAppTheme 每次构建调用——MaterialApp 重建即刷新）
  static void applyBrightness(Brightness b) => _brightness = b;

  static bool get _dark => _brightness == Brightness.dark;

  // primary 系（品牌锚：主操作/品牌强调/正向金额）
  // 2026-10-09 统一验收拍板：1E6B5C 偏暗沉（"青色加土色"）→轻快绿青
  static const primary = Color(0xFF0FA68A);
  static const onPrimary = Color(0xFFFFFFFF);
  static const primaryContainer = Color(0xFFA8F2E2);
  static const onPrimaryContainer = Color(0xFF00201A);

  // secondary 系（2026-10-09 同批：去土提亮）
  static Color get secondaryContainer =>
      _dark ? const Color(0xFF253B34) : const Color(0xFFDFF1EC);
  // 2026-10-19 夜间对比度审计实锚：暗色容器下的 on* 必须反转浅色
  // （原 2F4941 叠 253B34=1.23:1，文字与底同深不可读）
  static Color get onSecondaryContainer =>
      _dark ? const Color(0xFFDFF1EC) : const Color(0xFF2F4941);

  // tertiary 系（强调=雾青蓝：选中/活跃/AI 点缀；警示禁用此色）
  static const tertiary = Color(0xFF446E88);
  static const onTertiary = Color(0xFFFFFFFF);
  static Color get tertiaryContainer =>
      _dark ? const Color(0xFF273640) : const Color(0xFFD3E3EC);
  static Color get onTertiaryContainer =>
      _dark ? const Color(0xFFD3E3EC) : const Color(0xFF0E1F2B);

  // 紧急/警示专用容器（不随强调色走——2026-10-08 拍板）
  static Color get coralContainer => _dark
      ? const Color(0xFF5C2A22)
      : const Color(0xFFFFDAD4);

  // 分类 tonal 四对（图标底色等柔彩场景；禁止生彩色直出）
  static Color get coralContainerAlt => coralContainer;
  static Color get blueContainer =>
      _dark ? const Color(0xFF24405B) : const Color(0xFFD7E7FF);
  static Color get slateContainer =>
      _dark ? const Color(0xFF2C363E) : const Color(0xFFDDE3EA);

  // surface 五档灰绿阶（背景/卡片层级）
  static Color get surface =>
      _dark ? const Color(0xFF101413) : const Color(0xFFF6FAF8);
  static Color get surfaceContainer =>
      _dark ? const Color(0xFF1A201E) : const Color(0xFFEBF1ED);
  static Color get surfaceContainerHigh =>
      _dark ? const Color(0xFF202725) : const Color(0xFFE0EAE4);
  static Color get surfaceContainerLow =>
      _dark ? const Color(0xFF151A18) : const Color(0xFFF1F5F2);
  static Color get onSurface =>
      _dark ? const Color(0xFFE1E3E0) : const Color(0xFF171D1B);
  static Color get onSurfaceVariant =>
      _dark ? const Color(0xFFB3BCB7) : const Color(0xFF404A47);
  static Color get outlineVariant =>
      _dark ? const Color(0xFF414B47) : const Color(0xFFBEC9C3);

  // 错误（M3 标准；dark 提亮一档保可读）
  static Color get error =>
      _dark ? const Color(0xFFF2B8B5) : const Color(0xFFB3261E);
}

/// DtColors 的主题快照（ThemeExtension）——UI 唯一取色入口 `context.dt`。
///
/// 背景（2026-10-19 半更新实锚）：静态 DtColors 不依赖 Theme，亮度切换时
/// 不触发重绘（测试复现：切暗色后 DtSegmented 外壳仍亮色）。ThemeExtension
/// 随 ThemeData 变化，依赖它的 widget 自动重建；[lerp] 让主题过渡平滑。
@immutable
class DtPalette extends ThemeExtension<DtPalette> {
  const DtPalette({
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.tertiary,
    required this.onTertiary,
    required this.tertiaryContainer,
    required this.onTertiaryContainer,
    required this.coralContainer,
    required this.coralContainerAlt,
    required this.blueContainer,
    required this.slateContainer,
    required this.surface,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.surfaceContainerLow,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.outlineVariant,
    required this.error,
  });

  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color secondaryContainer;
  final Color onSecondaryContainer;
  final Color tertiary;
  final Color onTertiary;
  final Color tertiaryContainer;
  final Color onTertiaryContainer;
  final Color coralContainer;
  final Color coralContainerAlt;
  final Color blueContainer;
  final Color slateContainer;
  final Color surface;
  final Color surfaceContainer;
  final Color surfaceContainerHigh;
  final Color surfaceContainerLow;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color outlineVariant;
  final Color error;

  /// 从静态色板抓取当前亮度快照（DtColors 仍是值的唯一来源）。
  factory DtPalette.capture(Brightness brightness) {
    DtColors.applyBrightness(brightness);
    return DtPalette(
      primary: DtColors.primary,
      onPrimary: DtColors.onPrimary,
      primaryContainer: DtColors.primaryContainer,
      onPrimaryContainer: DtColors.onPrimaryContainer,
      secondaryContainer: DtColors.secondaryContainer,
      onSecondaryContainer: DtColors.onSecondaryContainer,
      tertiary: DtColors.tertiary,
      onTertiary: DtColors.onTertiary,
      tertiaryContainer: DtColors.tertiaryContainer,
      onTertiaryContainer: DtColors.onTertiaryContainer,
      coralContainer: DtColors.coralContainer,
      coralContainerAlt: DtColors.coralContainerAlt,
      blueContainer: DtColors.blueContainer,
      slateContainer: DtColors.slateContainer,
      surface: DtColors.surface,
      surfaceContainer: DtColors.surfaceContainer,
      surfaceContainerHigh: DtColors.surfaceContainerHigh,
      surfaceContainerLow: DtColors.surfaceContainerLow,
      onSurface: DtColors.onSurface,
      onSurfaceVariant: DtColors.onSurfaceVariant,
      outlineVariant: DtColors.outlineVariant,
      error: DtColors.error,
    );
  }

  @override
  DtPalette copyWith({
    Color? primary,
    Color? onPrimary,
    Color? primaryContainer,
    Color? onPrimaryContainer,
    Color? secondaryContainer,
    Color? onSecondaryContainer,
    Color? tertiary,
    Color? onTertiary,
    Color? tertiaryContainer,
    Color? onTertiaryContainer,
    Color? coralContainer,
    Color? coralContainerAlt,
    Color? blueContainer,
    Color? slateContainer,
    Color? surface,
    Color? surfaceContainer,
    Color? surfaceContainerHigh,
    Color? surfaceContainerLow,
    Color? onSurface,
    Color? onSurfaceVariant,
    Color? outlineVariant,
    Color? error,
  }) {
    return DtPalette(
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      onPrimaryContainer: onPrimaryContainer ?? this.onPrimaryContainer,
      secondaryContainer: secondaryContainer ?? this.secondaryContainer,
      onSecondaryContainer: onSecondaryContainer ?? this.onSecondaryContainer,
      tertiary: tertiary ?? this.tertiary,
      onTertiary: onTertiary ?? this.onTertiary,
      tertiaryContainer: tertiaryContainer ?? this.tertiaryContainer,
      onTertiaryContainer: onTertiaryContainer ?? this.onTertiaryContainer,
      coralContainer: coralContainer ?? this.coralContainer,
      coralContainerAlt: coralContainerAlt ?? this.coralContainerAlt,
      blueContainer: blueContainer ?? this.blueContainer,
      slateContainer: slateContainer ?? this.slateContainer,
      surface: surface ?? this.surface,
      surfaceContainer: surfaceContainer ?? this.surfaceContainer,
      surfaceContainerHigh: surfaceContainerHigh ?? this.surfaceContainerHigh,
      surfaceContainerLow: surfaceContainerLow ?? this.surfaceContainerLow,
      onSurface: onSurface ?? this.onSurface,
      onSurfaceVariant: onSurfaceVariant ?? this.onSurfaceVariant,
      outlineVariant: outlineVariant ?? this.outlineVariant,
      error: error ?? this.error,
    );
  }

  @override
  DtPalette lerp(DtPalette? other, double t) {
    if (other is! DtPalette) return this;
    return DtPalette(
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primaryContainer:
          Color.lerp(primaryContainer, other.primaryContainer, t)!,
      onPrimaryContainer:
          Color.lerp(onPrimaryContainer, other.onPrimaryContainer, t)!,
      secondaryContainer:
          Color.lerp(secondaryContainer, other.secondaryContainer, t)!,
      onSecondaryContainer:
          Color.lerp(onSecondaryContainer, other.onSecondaryContainer, t)!,
      tertiary: Color.lerp(tertiary, other.tertiary, t)!,
      onTertiary: Color.lerp(onTertiary, other.onTertiary, t)!,
      tertiaryContainer:
          Color.lerp(tertiaryContainer, other.tertiaryContainer, t)!,
      onTertiaryContainer:
          Color.lerp(onTertiaryContainer, other.onTertiaryContainer, t)!,
      coralContainer: Color.lerp(coralContainer, other.coralContainer, t)!,
      coralContainerAlt:
          Color.lerp(coralContainerAlt, other.coralContainerAlt, t)!,
      blueContainer: Color.lerp(blueContainer, other.blueContainer, t)!,
      slateContainer: Color.lerp(slateContainer, other.slateContainer, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceContainer:
          Color.lerp(surfaceContainer, other.surfaceContainer, t)!,
      surfaceContainerHigh:
          Color.lerp(surfaceContainerHigh, other.surfaceContainerHigh, t)!,
      surfaceContainerLow:
          Color.lerp(surfaceContainerLow, other.surfaceContainerLow, t)!,
      onSurface: Color.lerp(onSurface, other.onSurface, t)!,
      onSurfaceVariant:
          Color.lerp(onSurfaceVariant, other.onSurfaceVariant, t)!,
      outlineVariant: Color.lerp(outlineVariant, other.outlineVariant, t)!,
      error: Color.lerp(error, other.error, t)!,
    );
  }
}

/// UI 取色入口：`context.dt.surface`。依赖 Theme——亮度切换自动重绘。
extension DtPaletteX on BuildContext {
  DtPalette get dt => Theme.of(this).extension<DtPalette>() ??
      DtPalette.capture(Theme.of(this).brightness);
}

/// 圆角族（律 1：卡片 28 / 区块 20 / 控件 16 / chip 12 / 小件 8）
abstract final class DtRadius {
  static const card = 28.0;
  static const block = 20.0;
  static const control = 16.0;
  static const chip = 12.0;
  static const small = 8.0;
}

/// 字号（新体系五档；与旧语义五档并存过渡，值不冲突）
abstract final class DtFontSize {
  static const domainTitle = 30.0;
  static const numberEmphasis = 22.0;
  static const body = 16.0;
  static const bodySecondary = 13.5;
  static const caption = 11.5;
}

/// 间距节奏（沿原型实测：呼吸感优先——Apple 留白拍板）
abstract final class DtSpacing {
  static const screenH = 24.0; // 页缘水平
  static const cardH = 16.0; // 卡缘水平
  static const group = 14.0; // 组间距
  static const row = 12.0; // 行内元件
}

/// 新体系 ThemeData 工厂（P2 壳切换时启用；M3 组件默认全按 token 对齐）
class DtTheme {
  static ColorScheme get colorScheme => ColorScheme(
        primary: DtColors.primary,
        onPrimary: DtColors.onPrimary,
        primaryContainer: DtColors.primaryContainer,
        onPrimaryContainer: DtColors.onPrimaryContainer,
        secondary: DtColors.primary,
        onSecondary: DtColors.onPrimary,
        secondaryContainer: DtColors.secondaryContainer,
        onSecondaryContainer: DtColors.onSecondaryContainer,
        tertiary: DtColors.tertiary,
        onTertiary: DtColors.onTertiary,
        tertiaryContainer: DtColors.tertiaryContainer,
        onTertiaryContainer: DtColors.onTertiaryContainer,
        surface: DtColors.surface,
        onSurface: DtColors.onSurface,
        surfaceContainer: DtColors.surfaceContainer,
        surfaceContainerHigh: DtColors.surfaceContainerHigh,
        surfaceContainerLow: DtColors.surfaceContainerLow,
        onSurfaceVariant: DtColors.onSurfaceVariant,
        outlineVariant: DtColors.outlineVariant,
        error: DtColors.error,
        onError: Colors.white,
        brightness: Brightness.light,
      );

  static ThemeData theme() {
    final palette = DtPalette.capture(Brightness.light);
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: DtColors.surface,
      cardTheme: CardThemeData(
        color: DtColors.surfaceContainerHigh,
        elevation: 0,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(DtRadius.card)),
        margin: EdgeInsets.zero,
      ),
      chipTheme: ChipThemeData(
        side: BorderSide(color: DtColors.outlineVariant),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(DtRadius.small)),
        backgroundColor: Colors.transparent,
        selectedColor: DtColors.tertiary,
        labelStyle: TextStyle(color: DtColors.onSurfaceVariant, fontSize: 13),
        checkmarkColor: DtColors.onTertiary,
        showCheckmark: false,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: DtColors.primary,
        foregroundColor: DtColors.onPrimary,
        elevation: 2,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(DtRadius.control)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: DtColors.surfaceContainer,
        indicatorColor: DtColors.secondaryContainer,
        labelTextStyle: WidgetStatePropertyAll(
            TextStyle(fontSize: 12, color: DtColors.onSurfaceVariant)),
      ),
      extensions: [palette],
    );
  }
}
