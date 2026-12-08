/// 设计令牌单一来源。
///
/// 规则：
/// - 组件一律经 `context.tokens.xxx` 取色，**禁止硬编码色值**（S0.1 AC）。
/// - 值策略：暗色 = 现网既有字面值（值不变，不推翻已定稿视觉基调）；
///   亮色 = 建议值（映射就绪，切换功能不启用——未来切换=换一组值）。
/// - 命名法 `{category}.{role}`：text.* 文字层级 / surface.* 面 / outline.* 线 /
///   status（success/danger/warning/notice/info，Bright=暗底高亮变体，Soft=淡底基色）。
library;

import 'package:flutter/material.dart';

import 'config.dart';
import 'design_tokens.dart' show DtColors, DtPalette, DtRadius, DtSpacing;

@immutable
class DesignTokens extends ThemeExtension<DesignTokens> {
  const DesignTokens({
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textDisabled,
    required this.textOnAccent,
    required this.surfaceSunken,
    required this.outlineSubtle,
    required this.success,
    required this.successBright,
    required this.danger,
    required this.dangerBright,
    required this.warning,
    required this.warningSoft,
    required this.warningBright,
    required this.notice,
    required this.noticeSoft,
    required this.info,
    required this.infoSoft,
  });

  /// 主文字（正文/标题默认色之上显式使用处）
  final Color textPrimary;

  /// 次级文字（弱说明、副标题强调）
  final Color textSecondary;

  /// 三级文字（元信息、图标默认弱色）
  final Color textTertiary;

  /// 禁用/占位/空态提示
  final Color textDisabled;

  /// 彩色底上的反白文字与图标（按钮/芯片/删除底）
  final Color textOnAccent;

  /// 凹陷底面（照片占位等）
  final Color surfaceSunken;

  /// 细描边（虚线框/发丝线）
  final Color outlineSubtle;

  /// 正向金额/成功
  final Color success;

  /// 正向高亮（选中态图标/强调文字，暗底更亮）
  final Color successBright;

  /// 危险实底（删除滑块背景）
  final Color danger;

  /// 危险文字/按钮（删除动作、失败提示）
  final Color dangerBright;

  /// 警示文字/图标（未保存、临期天数）
  final Color warning;

  /// 警示淡底基色（提示卡片背景 tint）
  final Color warningSoft;

  /// 警示强提示（导入页需注意项）
  final Color warningBright;

  /// 特别流金额（转账/换汇、无快照注记）
  final Color notice;

  /// 特别流弱强调（今日描边、小图标）
  final Color noticeSoft;

  /// 提示/转入标记（信息蓝）
  final Color info;

  /// 图标兜底色（无专属色的角标底）
  final Color infoSoft;

  static const DesignTokens dark = DesignTokens(
    // 暗色=现网值（2026-09-06 快照，值不变原则）
    textPrimary: Colors.white,
    textSecondary: Colors.white70,
    textTertiary: Colors.white54,
    textDisabled: Colors.white38,
    textOnAccent: Colors.white,
    surfaceSunken: Colors.white10,
    outlineSubtle: Colors.white24,
    success: Color(0xFF4CAF50), // Colors.green：正向金额
    successBright: Colors.greenAccent,
    danger: Colors.red,
    dangerBright: Colors.redAccent,
    warning: Colors.orangeAccent,
    warningSoft: Colors.orange,
    warningBright: Colors.yellowAccent,
    notice: Colors.amberAccent,
    noticeSoft: Colors.amber,
    info: Colors.lightBlueAccent,
    infoSoft: Colors.blueGrey,
  );

  static const DesignTokens light = DesignTokens(
    // 亮色=设计建议值（2026-09-11 主题系统启用）
    textPrimary: Color(0xFF212529),
    textSecondary: Color(0xFF495057),
    textTertiary: Color(0xFF868E96),
    textDisabled: Color(0xFFADB5BD),
    textOnAccent: Colors.white,
    surfaceSunken: Color(0xFFE9ECEF),
    outlineSubtle: Color(0xFFDEE2E6),
    success: Color(0xFF2F9E44),
    successBright: Color(0xFF2F9E44),
    danger: Color(0xFFE03131),
    dangerBright: Color(0xFFE03131),
    warning: Color(0xFFE8590C),
    warningSoft: Color(0xFFE8590C),
    warningBright: Color(0xFFE8590C),
    notice: Color(0xFFE8590C),
    noticeSoft: Color(0xFFE8590C),
    info: Color(0xFF1971C2),
    infoSoft: Color(0xFF495057),
  );

  /// 墨韵主题（2026-09-11 UI 重设计自创，纸墨感）：暖黑基底、暖白文字、
  /// 语义色降饱和（暗色工程规范：深灰非纯黑/降饱和/层级靠色阶）。
  static const DesignTokens ink = DesignTokens(
    textPrimary: Color(0xFFF7F2E9), // 暖白（宣纸色；2026-09-11 反馈提亮）
    textSecondary: Color(0xFFDDD5C8),
    textTertiary: Color(0xFFB5AD9A),
    textDisabled: Color(0xFF807A6C),
    textOnAccent: Color(0xFF17130E),
    surfaceSunken: Color(0xFF231E17),
    outlineSubtle: Color(0xFF3A342A),
    success: Color(0xFF8FAE8B), // 墨绿
    successBright: Color(0xFFA9C7A4),
    danger: Color(0xFFB5654A), // 赭红
    dangerBright: Color(0xFFD98C6E),
    warning: Color(0xFFC9A26B), // 茶金
    warningSoft: Color(0xFF9A7B4F),
    warningBright: Color(0xFFE2C08D),
    notice: Color(0xFFC9A26B),
    noticeSoft: Color(0xFF9A7B4F),
    info: Color(0xFF7F9BB3), // 黛蓝
    infoSoft: Color(0xFF6B7A8A),
  );

  /// 青瓷主题（2026-09-11 用户点单：青花瓷/江南水乡意象）：淡青底、墨青文字、
  /// 青花蓝强调、竹绿/釉里红/赭金语义——亮色系。
  static const DesignTokens celadon = DesignTokens(
    textPrimary: Color(0xFF2C3E44), // 墨青
    textSecondary: Color(0xFF51666B),
    textTertiary: Color(0xFF83979B),
    textDisabled: Color(0xFFA9BABC),
    textOnAccent: Colors.white,
    surfaceSunken: Color(0xFFE8F0ED), // 淡青
    outlineSubtle: Color(0xFFD2E0DB),
    success: Color(0xFF3F8A68), // 竹绿
    successBright: Color(0xFF2F7357),
    danger: Color(0xFFB5544B), // 釉里红
    dangerBright: Color(0xFF9E443C),
    warning: Color(0xFF9C7A33), // 赭金
    warningSoft: Color(0xFFB5904A),
    warningBright: Color(0xFF8A6C2C),
    notice: Color(0xFF52708F), // 黛蓝
    noticeSoft: Color(0xFF6E88A3),
    info: Color(0xFF4A7FA5), // 青花蓝
    infoSoft: Color(0xFF5E7C8A),
  );

  @override
  DesignTokens copyWith({
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? textDisabled,
    Color? textOnAccent,
    Color? surfaceSunken,
    Color? outlineSubtle,
    Color? success,
    Color? successBright,
    Color? danger,
    Color? dangerBright,
    Color? warning,
    Color? warningSoft,
    Color? warningBright,
    Color? notice,
    Color? noticeSoft,
    Color? info,
    Color? infoSoft,
  }) {
    return DesignTokens(
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      textDisabled: textDisabled ?? this.textDisabled,
      textOnAccent: textOnAccent ?? this.textOnAccent,
      surfaceSunken: surfaceSunken ?? this.surfaceSunken,
      outlineSubtle: outlineSubtle ?? this.outlineSubtle,
      success: success ?? this.success,
      successBright: successBright ?? this.successBright,
      danger: danger ?? this.danger,
      dangerBright: dangerBright ?? this.dangerBright,
      warning: warning ?? this.warning,
      warningSoft: warningSoft ?? this.warningSoft,
      warningBright: warningBright ?? this.warningBright,
      notice: notice ?? this.notice,
      noticeSoft: noticeSoft ?? this.noticeSoft,
      info: info ?? this.info,
      infoSoft: infoSoft ?? this.infoSoft,
    );
  }

  @override
  DesignTokens lerp(DesignTokens? other, double t) {
    if (other is! DesignTokens) return this;
    return DesignTokens(
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      textDisabled: Color.lerp(textDisabled, other.textDisabled, t)!,
      textOnAccent: Color.lerp(textOnAccent, other.textOnAccent, t)!,
      surfaceSunken: Color.lerp(surfaceSunken, other.surfaceSunken, t)!,
      outlineSubtle: Color.lerp(outlineSubtle, other.outlineSubtle, t)!,
      success: Color.lerp(success, other.success, t)!,
      successBright: Color.lerp(successBright, other.successBright, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerBright: Color.lerp(dangerBright, other.dangerBright, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningSoft: Color.lerp(warningSoft, other.warningSoft, t)!,
      warningBright: Color.lerp(warningBright, other.warningBright, t)!,
      notice: Color.lerp(notice, other.notice, t)!,
      noticeSoft: Color.lerp(noticeSoft, other.noticeSoft, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoSoft: Color.lerp(infoSoft, other.infoSoft, t)!,
    );
  }
}

extension DesignTokensX on BuildContext {
  /// 语义色取用入口：`context.tokens.success`
  /// （无扩展环境回退暗色组——对话框单测/预览场景兜底，产品 App 恒有扩展）
  DesignTokens get tokens =>
      Theme.of(this).extension<DesignTokens>() ?? DesignTokens.dark;
}

/// 语义文字样式统一出口（2026-10-06 UI/UX 统一批，项目决策五档）：
/// 字号（config 档位）+ 行高（config 档位）+ 色（DesignTokens 语义）一体。
/// **新代码一律走本组函数，禁止再手拼 TextStyle(fontSize:…, color:…)**
/// （AGENTS 编码约定「统一模式」）；存量 302 处 fontSize 调用渐进迁移，
/// 纯字号取值仍走 fontSize*()。问题修一处=全体愈。
TextStyle textTitle(BuildContext ctx) => TextStyle(
    fontSize: fontSizeTitle(),
    height: lineHeightTight(),
    color: ctx.tokens.textPrimary);

TextStyle textSubtitle(BuildContext ctx) => TextStyle(
    fontSize: fontSizeMd(),
    height: lineHeightNormal(),
    color: ctx.tokens.textSecondary);

TextStyle textBody(BuildContext ctx) => TextStyle(
    fontSize: fontSizeBase(),
    height: lineHeightRelaxed(),
    color: ctx.tokens.textPrimary);

TextStyle textBodySecondary(BuildContext ctx) => TextStyle(
    fontSize: fontSizeBase(),
    height: lineHeightRelaxed(),
    color: ctx.tokens.textSecondary);

TextStyle textCaption(BuildContext ctx) => TextStyle(
    fontSize: fontSizeSm(),
    height: lineHeightNormal(),
    color: ctx.tokens.textTertiary);

/// 提示/位置类小字（notice 色）——语义档内统一入口（2026-10-20 重复块合并）。
TextStyle textNotice(BuildContext ctx) =>
    TextStyle(fontSize: fontSizeXs(), color: ctx.tokens.notice);

/// 数字排版：金额/余额/统计一律等宽数字变体，余额列不跳动。
const List<FontFeature> kTabularNums = [FontFeature.tabularFigures()];

/// 主种子色（现网靛蓝
const Color kSeedColor = Color(0xFF3F51B5);

/// 青瓷种子色（青花蓝）
const Color kCeladonSeedColor = Color(0xFF4A7FA5);

/// 墨韵种子色（2026-09-11 UI 重设计：暖褐——纸墨基调）
const Color kInkSeedColor = Color(0xFF9E8073); // 2026-09-11 提亮一档（偏暗反馈）

/// 主题模式（2026-09-11 UI 重设计 P1）：
/// - auto：跟随系统亮度（暗=classic / 亮=light）
/// - classic：经典暗（现网基调，值不动——已验收视觉零风险）
/// - light：明亮
/// - ink：墨韵（自创纸墨感：暖褐 seed+降饱和语义色）
enum AppThemeMode { auto, classic, light, ink, celadon }

/// 主题模式 → MaterialApp.theme（单 theme 实例全量替换，切换即时生效）
ThemeData buildAppTheme(AppThemeMode mode, Brightness systemBrightness) {
  final Brightness brightness;
  final Color seed;
  final DesignTokens tokens;
  switch (mode) {
    case AppThemeMode.auto:
      brightness = systemBrightness;
      seed = kSeedColor;
      tokens =
          systemBrightness == Brightness.dark ? DesignTokens.dark : DesignTokens.light;
    case AppThemeMode.classic:
      brightness = Brightness.dark;
      seed = kSeedColor;
      tokens = DesignTokens.dark;
    case AppThemeMode.light:
      brightness = Brightness.light;
      seed = kSeedColor;
      tokens = DesignTokens.light;
    case AppThemeMode.ink:
      brightness = Brightness.dark;
      seed = kInkSeedColor;
      tokens = DesignTokens.ink;
    case AppThemeMode.celadon:
      brightness = Brightness.light;
      seed = kCeladonSeedColor;
      tokens = DesignTokens.celadon;
  }
  // 夜间模式双亮度（2026-10-18 iOS 实锚）：DtColors 色板随主题切换
  DtColors.applyBrightness(brightness);
  final palette = DtPalette.capture(brightness);
  return ThemeData(
    colorSchemeSeed: seed,
    brightness: brightness,
    useMaterial3: true,
    // 2026-10-20 弹层统一批：普通 AlertDialog 统一圆角/背景/四边留白；
    // 表单/菜单仍走 FormSheet/showDtSheet（底部 sheet 族）——二者视觉同源，
    // 不再出现“有的居中窄块、有的贴边全宽”的漂移。
    dialogTheme: DialogThemeData(
      backgroundColor: palette.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DtRadius.card),
      ),
      insetPadding: const EdgeInsets.symmetric(
        horizontal: DtSpacing.screenH,
        vertical: DtSpacing.screenH,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: palette.surfaceContainerLow,
      modalBackgroundColor: palette.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(DtRadius.card)),
      ),
    ),
    // 中文字体本地化：web 端不从 gstatic 拉子集（离线优先，ui_selftest 钉死）。
    fontFamily: 'NotoSansSC',
    fontFamilyFallback: const ['NotoSansSC'],
    extensions: [tokens, palette],
  );
}
