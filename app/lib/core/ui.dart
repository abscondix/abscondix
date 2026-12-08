/// 共享 UI 件：空态/轻提示等底层组件。
library;

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart'
    show QrEyeStyle, QrEyeShape, QrDataModuleStyle, QrDataModuleShape;

import 'config.dart';
import 'theme.dart';
import 'design_tokens.dart' show DtPaletteX, DtSpacing, DtRadius;
import '../l10n/app_localizations.dart';
import 'errors.dart';

/// 数字滚动动画（2026-09-11 UI P2：金额即视觉锚点——值变化时旧→新平滑滚动；
/// 等宽数字全程不跳动；尊重 reduce motion 无障碍）。
class AnimatedNumber extends StatelessWidget {
  const AnimatedNumber({
    super.key,
    required this.value,
    required this.format,
    this.style,
    this.duration,
  });

  final double value;
  final String Function(double) format;
  final TextStyle? style;

  /// 动画时长（默认 config 取参 countUpDuration）
  final Duration? duration;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    if (reduce) {
      return Text(format(value), style: style);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value),
      duration: duration ?? countUpDuration(),
      curve: Curves.easeOutCubic,
      builder: (_, v, _) => Text(format(v), style: style),
    );
  }
}

/// 交错进入（2026-09-11 UI P3：列表/卡片首帧 staggered fade+上移；
/// 只做首帧一次，长列表克制使用——仪表盘卡/月组头级）。
class StaggeredEntry extends StatefulWidget {
  const StaggeredEntry({super.key, required this.child, this.index = 0});

  final Widget child;

  /// 交错序号（延迟=index×staggerStep；>maxStaggerItems 截断）
  final int index;
  @override
  State<StaggeredEntry> createState() => _StaggeredEntryState();
}

class _StaggeredEntryState extends State<StaggeredEntry>
    with SingleTickerProviderStateMixin {
  AnimationController? _c; // 懒建（const 上下文不可调方法：duration 运行期取）
  @override
  void initState() {
    super.initState();
    final reduce = WidgetsBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .disableAnimations;
    if (!reduce && widget.index < maxStaggerItems()) {
      final c = _c ??= AnimationController(
        vsync: this,
        duration: staggerEntryDuration(),
      );
      Future.delayed(
        Duration(milliseconds: widget.index * staggerStepMs()),
        () {
          if (mounted) c.forward();
        },
      );
    } else {
      _c ??= AnimationController(
        vsync: this,
        duration: staggerEntryDuration(),
        value: 1,
      ); // 已完成态（reduce motion/超上限：直接显示）
    }
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _c;
    if (c == null) return widget.child; // 未初始化（防御）
    final a = CurvedAnimation(parent: c, curve: Curves.easeOut);
    return FadeTransition(
      opacity: a,
      child: SlideTransition(
        position: Tween(
          begin: Offset(0, staggerEntrySlideDy()),
          end: Offset.zero,
        ).animate(a),
        child: widget.child,
      ),
    );
  }
}

/// 列表空态：图形区（简化图形）+ 一句解释 + 可选主行动按钮。
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(kEmptyPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: fontSizeDisplay() * 2, color: tokens.textDisabled),
            const SizedBox(height: kRowGap),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: tokens.textDisabled,
                fontSize: fontSizeBase(),
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: kSectionPadding),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

/// 轻提示：成功 2s / 失败 4s + 可选重试；不用打断式对话框。
void showAppSnackBar(
  BuildContext context, {
  required String message,
  bool isError = false,
  String? retryLabel,
  VoidCallback? onRetry,
}) {
  final tokens = context.tokens;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        message,
        style: TextStyle(color: isError ? tokens.dangerBright : null),
      ),
      duration: Duration(
        milliseconds: isError
            ? snackBarFailDurationMs()
            : snackBarSuccessDurationMs(),
      ),
      width: snackBarWidth(),
      behavior: SnackBarBehavior.floating,
      action: (isError && retryLabel != null && onRetry != null)
          ? SnackBarAction(label: retryLabel, onPressed: onRetry)
          : null,
    ),
  );
}

/// 剪贴板自清判定（审查 CR-B5-001，2026-10-05 真机复现修复）：
/// 当前内容==复制的敏感值，或读取被系统拦截（[current]==null：Android 10+
/// 后台读取被拒）→ 应清空（隐私优先）；读到不同内容=用户后来复制，跳过。
bool shouldClearClipboard(String? current, String copied) =>
    current == null || current == copied;

/// 弹层宽度自适应（审查 CR-B2-014 向导同构段）：宽屏=设计宽 [dialogWidth()]，
/// 窄屏=maxFinite 全宽。
double adaptiveDialogWidth(bool wide) =>
    wide ? dialogWidth() : double.maxFinite;

/// 执行中按钮子件（审查 CR-B2-014）：working=进度圈（progressSize），
/// 否则显示文案——导出/云备份等同构段共用。
Widget progressButtonChild(bool working, String label) => working
    ? SizedBox(
        width: progressSize(),
        height: progressSize(),
        child: const CircularProgressIndicator(strokeWidth: 2),
      )
    : Text(label);

/// 向导步骤标题（审查 CR-B2-014 收口）：步骤首行字体权重单点。
Text wizardStepTitle(String text) =>
    Text(text, style: const TextStyle(fontWeight: FontWeight.w600));

/// 向导弹层壳（审查 CR-B2-014 收口）：AlertDialog 骨架（自适应宽 + 滚动体）
/// + 底部动作（取消/完成 · 下一步 · 执行钮）——导出/云备份向导共用。
/// 各步业务体与按钮显隐/完成态由调用方判定传入；两步业务语义不合并。
class WizardShell extends StatelessWidget {
  const WizardShell({
    super.key,
    required this.title,
    required this.body,
    required this.onNext,
    required this.onRun,
    required this.working,
    required this.runLabel,
    this.showNext = false,
    this.showRun = false,
    this.finished = false,
  });

  final String title;
  final Widget body;
  final VoidCallback onNext;
  final VoidCallback onRun;
  final bool working;
  final String runLabel;

  /// 中间步骤：显示「下一步」钮
  final bool showNext;

  /// 执行步骤：显示执行钮（[working] 时禁用+进度圈）
  final bool showRun;

  /// 完成态：左下按钮文案由「取消」变「完成」
  final bool finished;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final wide = MediaQuery.of(context).size.width >= desktopBreakpoint();
    return AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: adaptiveDialogWidth(wide),
        child: SingleChildScrollView(child: body),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(finished ? l10n.done : l10n.cancel),
        ),
        if (showNext) FilledButton(onPressed: onNext, child: Text(l10n.next)),
        if (showRun)
          FilledButton(
            onPressed: working ? null : onRun,
            child: progressButtonChild(working, runLabel),
          ),
      ],
    );
  }
}

// ---------- 弹层表单校验统一件（2026-09-24 普适化） ----------
//
// 实锚史：三轮修过 vault 表单（SnackBar 挂页面 Scaffold 被弹层盖住→内联红字），
// 但机制未沉淀推广——item_form/记一笔仍用 SnackBar，用户再次踩「报错被挡看不到」。
// 此后**弹层内表单一律用本组三件**，SnackBar 只留给页面级（非弹层）反馈：
// ① reqMark()      必填字段 label 加 * 后缀（选填不加）
// ② InlineFormErrors  逐字段错误（接 TextField.errorText / 自定义控件下方）
// ③ InlineErrorText   非文本控件（chips 行/下拉行）下方的红字

/// 必填标识：必填字段 label 统一加 `*` 后缀（星号为通用符号，不进 l10n）。
/// **存量说明**：fieldName/fieldCategory/transferFrom/transferTo/accountName/
/// eventTypeLabel/counterpartyRequired 等老键的星号直接写在 arb 里（历史做法，
/// 显示正确）；新表单一律 `reqMark(l10n.xxx)`，勿对已带星的老键再包一层
/// （双星）。存量清理=arb 去星+使用处包 reqMark，批量改动留专项。
String reqMark(String label) => '$label *';

/// 弹层表单内联校验错误（State 持有一份，setState 驱动）。
/// 用法：
/// ```dart
/// late final _errs = InlineFormErrors(setState);
/// // _save() 校验失败：_errs.set('name', l10n.toastNameRequired);
/// // TextField(decoration: InputDecoration(errorText: _errs.of('name')))
/// // onChanged: (_) => _errs.clear('name')
/// ```
class InlineFormErrors {
  InlineFormErrors(void Function(VoidCallback fn) setState)
    : _setState = setState;

  final void Function(VoidCallback fn) _setState;
  final Map<String, String> _errors = {};

  /// 该字段的错误文案（无错=null，直接接 errorText）。
  String? of(String key) => _errors[key];

  bool get isNotEmpty => _errors.isNotEmpty;

  void set(String key, String msg) => _setState(() => _errors[key] = msg);

  /// 输入变化即清错（用户改正立刻反馈）。
  void clear(String key) {
    if (_errors.containsKey(key)) _setState(() => _errors.remove(key));
  }
}

/// 非文本控件（chips 行/下拉行/自定义行）下方的内联红字。
class InlineErrorText extends StatelessWidget {
  const InlineErrorText(this.message, {super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    if (message == null) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(top: fineGap()),
      child: Text(
        message!,
        style: TextStyle(
          fontSize: fontSizeXs(),
          color: context.tokens.dangerBright,
        ),
      ),
    );
  }
}

/// 数值迷你趋势条（▁▂▃▄▅▆▇█ 高度映射；2026-09-25 自仪表盘提为共用件，
/// 健康指标趋势速览卡同款）。min-max 归一；全相同/单点→中位块；空→空串。
const _sparkBlockChars = ['▁', '▂', '▃', '▄', '▅', '▆', '▇', '█'];

String sparkBlocks(List<double> values) {
  if (values.isEmpty) return '';
  var lo = values.first, hi = values.first;
  for (final v in values) {
    if (v < lo) lo = v;
    if (v > hi) hi = v;
  }
  final span = hi - lo;
  return [
    for (final v in values)
      span == 0
          ? _sparkBlockChars[3]
          : _sparkBlockChars[(((v - lo) / span) * (_sparkBlockChars.length - 1))
                .round()],
  ].join();
}

/// 口令/密钥输入框：带明文切换眼睛（2026-09-07 用户反馈：长口令手机输入
/// 难核对——切换可见以便检查，减少输错重来的挫败）。
/// **全库统一件**（2026-09-12 项目决策）：一切敏感输入（主口令/token/API key/
/// 密码）一律用它——交互与代码同构，禁再裸写 obscureText:true。
class ObscureField extends StatefulWidget {
  const ObscureField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.helperText,
    this.errorText,
    this.onChanged,
    this.onSubmitted,
    this.isDense = false,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final String? helperText;

  /// 内联校验错误（InlineFormErrors.of 接入——vault 表单 2026-09-26 统一批）
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool isDense;

  @override
  State<ObscureField> createState() => _ObscureFieldState();
}

class _ObscureFieldState extends State<ObscureField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      obscureText: _obscure,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        helperText: widget.helperText,
        errorText: widget.errorText,
        isDense: widget.isDense,
        border: const OutlineInputBorder(),
        suffixIcon: IconButton(
          icon: Icon(
            _obscure
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            size: fontSizeTitle(),
          ),
          onPressed: () => setState(() => _obscure = !_obscure),
        ),
      ),
    );
  }
}

/// 保存状态常显徽章（2026-09-11 统一机制：同步区/AI 配置/洞察参数共用，
/// 替代各处手写 icon+text 对——「已保存」是常显状态而非一次性提示）。
class SavedStateBadge extends StatelessWidget {
  const SavedStateBadge({
    super.key,
    required this.saved,
    required this.savedLabel,
    required this.unsavedLabel,
  });

  /// true=与库中一致已保存；false=有差异未保存
  final bool saved;
  final String savedLabel;
  final String unsavedLabel;

  @override
  Widget build(BuildContext context) {
    final color = saved ? context.tokens.successBright : context.tokens.warning;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          saved ? Icons.check_circle : Icons.edit_note,
          size: 14,
          color: color,
        ),
        SizedBox(width: fineGap()),
        Text(
          saved ? savedLabel : unsavedLabel,
          style: TextStyle(fontSize: fontSizeSm(), color: color),
        ),
      ],
    );
  }
}

/// 弹窗按钮统一获取（2026-10-24 按钮风格律，项目决策）：
/// **有意义操作**（提交/登录/发送/删除/复制/退出登录等）=色底椭圆；
/// **仅退出或关闭弹窗**（取消/关闭/完成）=纯色文字。
/// 全部弹窗动作区一律经以下三件——不自造样式。
FilledButton dialogPrimaryAction(
    {required VoidCallback? onPressed, required Widget child}) {
  return FilledButton(onPressed: onPressed, child: child);
}

/// 危险类有意义操作（删除/清空/退出登录等）——红色椭圆。
FilledButton dialogDangerAction(
    {required VoidCallback? onPressed, required Widget child}) {
  return FilledButton(
    style: FilledButton.styleFrom(
      backgroundColor: const Color(0xFFB3261E),
    ),
    onPressed: onPressed,
    child: child,
  );
}

/// 仅退出/关闭弹窗——纯色文字（无底无边）。
TextButton dialogDismissAction(
    {required VoidCallback? onPressed, required Widget child}) {
  return TextButton(onPressed: onPressed, child: child);
}

/// 危险操作二次确认（2026-09-11 统一机制：退出登录/清空数据/删除等共用，
/// 杜绝各处随写 dialog 漂移——确认钮用危险色，文案由调用方给足后果说明）。
Future<bool> confirmDangerous(
  BuildContext context, {
  String? title,
  required String message,
  required String confirmLabel,
  Color? confirmColor,
}) {
  // 与普通确认同壳，仅确认钮换危险色（重复块门禁合并 2026-10-20）。
  return confirmDialog(
    context,
    title: title,
    message: message,
    confirmLabel: confirmLabel,
    confirmColor: confirmColor ?? Theme.of(context).colorScheme.error,
  );
}

/// 普通确认弹层（M2 公共件）：确认=默认主色（非危险）；危险操作走
/// [confirmDangerous]。[title] 可空（部分旧弹层无标题）。
Future<bool> confirmDialog(
  BuildContext context, {
  String? title,
  required String message,
  required String confirmLabel,
  String? cancelLabel,
  Color? confirmColor,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: title == null ? null : Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(cancelLabel ?? l10n.cancel),
        ),
        FilledButton(
          style: confirmColor == null
              ? null
              : FilledButton.styleFrom(backgroundColor: confirmColor),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return ok == true;
}

/// 表单弹层底部动作区（M2 UI 公共件）：删除（可选·危险色）+ 取消 + 确认。
/// [onDelete] 为 null 不渲染删除键；[onCancel] 默认 `Navigator.pop(context)`；
/// [confirmLabel] 默认 `l10n.confirm`。l10n 键与配色与各调用点原实现逐字一致。
List<Widget> formDialogActions(
  BuildContext context, {
  VoidCallback? onDelete,
  VoidCallback? onCancel,
  required VoidCallback onConfirm,
  String? confirmLabel,
}) {
  final l10n = AppLocalizations.of(context)!;
  return [
    if (onDelete != null)
      TextButton(
        onPressed: onDelete,
        child: Text(
          l10n.deleteItem,
          style: TextStyle(color: context.tokens.dangerBright),
        ),
      ),
    TextButton(
      onPressed: onCancel ?? () => Navigator.pop(context),
      child: Text(l10n.cancel),
    ),
    FilledButton(
      onPressed: onConfirm,
      child: Text(confirmLabel ?? l10n.confirm),
    ),
  ];
}

/// 本地日期选择（M2 UI 公共件，lib-015/028）：showDatePicker 薄封装；
/// 取消返回 null。各调用点的 first/lastDate 差异由参数保留；
/// 需要 'yyyy-MM-dd' 串的调用点用 core/time.dart 的 localYmd 格式化。
Future<DateTime?> pickLocalDate(
  BuildContext context, {
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
}) {
  return showDatePicker(
    context: context,
    initialDate: initialDate,
    firstDate: firstDate,
    lastDate: lastDate,
  );
}

/// 二维码固定样式（M2 去重：更新弹层与密钥二维码同款）
const kQrEyeStyle = QrEyeStyle(
  eyeShape: QrEyeShape.square,
  color: Colors.black,
);
const kQrDataModuleStyle = QrDataModuleStyle(
  dataModuleShape: QrDataModuleShape.square,
  color: Colors.black,
);

/// 主 tab 显示名（M2 去重：home_shell 与 manage_page 各一份 6 路 switch 合一）
String navTabLabel(AppLocalizations l10n, String id) => switch (id) {
  'ledger' => l10n.navLedger,
  'dashboard' => l10n.navDashboard,
  'items' => l10n.navItems,
  'schedule' => l10n.navSchedule,
  'health' => l10n.navHealth,
  'manage' => l10n.navManage,
  'today' => l10n.navToday,
  _ => id,
};

/// 备注输入框（M2 去重：health 多表单同款字段）
TextField noteField(TextEditingController controller, AppLocalizations l10n) =>
    TextField(
      controller: controller,
      maxLines: 2,
      decoration: InputDecoration(
        labelText: l10n.healthNote,
        border: const OutlineInputBorder(),
      ),
    );

/// 表单保存执行与收尾（M2 公共件，health 三域共用）：成功→关闭弹层；
/// ArgumentError→内联 form 底部（SnackBar 会被弹层盖住）。
Future<void> runFormSave(
  BuildContext context,
  InlineFormErrors errs,
  Future<void> Function() body,
) async {
  try {
    await body();
    if (context.mounted) Navigator.pop(context);
  } on ArgumentError catch (err) {
    if (!context.mounted) return;
    // P4：错误码化统一出口（AppException→l10n；存量 ArgumentError→原 message）
    errs.set('form', errorMessageOf(AppLocalizations.of(context)!, err));
  }
}

/// 按年分组的健康样式列表（M2 公共件：检查/就诊共用）——年份倒序标签 +
/// 逐条 tile + 底部留白；[dateOf] 取 yyyy-MM-dd。
List<Widget> yearGroupedSections<T>({
  required List<T> items,
  required String Function(T) dateOf,
  required String Function(String year) yearLabel,
  required Widget Function(T) tileOf,
  required DesignTokens tokens,
}) {
  final years = <String, List<T>>{};
  for (final e in items) {
    years.putIfAbsent(dateOf(e).substring(0, 4), () => []).add(e);
  }
  return [
    for (final y in years.keys)
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              sectionPadding(),
              rowGap(),
              sectionPadding(),
              fineGap(),
            ),
            child: Text(
              yearLabel(y),
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: tokens.textTertiary,
              ),
            ),
          ),
          for (final e in years[y]!) tileOf(e),
        ],
      ),
    SizedBox(height: listBottomPadding()),
  ];
}

/// 表单弹层滚动内容体（M2 公共件）：定宽 + 纵向滚动 + 起始对齐列。
class DialogScrollBody extends StatelessWidget {
  const DialogScrollBody({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: dialogWidth(),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    ),
  );
}

/// 口令解锁提交钮（M2 公共件：保险库锁门与全局锁定门同款）：
/// 内置 busy 禁用+spinner；[onSubmit] 返回错误文案（null=成功），成功后回调
/// [onSuccess]（失败自动 SnackBar 错误）。
class PassphraseSubmitButton extends StatefulWidget {
  const PassphraseSubmitButton({
    super.key,
    required this.label,
    required this.onSubmit,
    required this.onSuccess,
  });

  final String label;
  final Future<String?> Function() onSubmit;
  final VoidCallback onSuccess;

  @override
  State<PassphraseSubmitButton> createState() => _PassphraseSubmitButtonState();
}

class _PassphraseSubmitButtonState extends State<PassphraseSubmitButton> {
  bool _busy = false;

  Future<void> _run() async {
    setState(() => _busy = true);
    final err = await widget.onSubmit();
    if (!mounted) return;
    setState(() => _busy = false);
    if (err == null) {
      widget.onSuccess();
    } else {
      showAppSnackBar(context, message: err, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: _busy ? null : _run,
    child: _busy
        ? SizedBox(
            width: progressSize(),
            height: progressSize(),
            child: const CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(widget.label),
  );
}

/// 口令锁门面板（M2 公共件：保险库会话锁与全局锁定门同款）：
/// 图标+提示+口令输入+提交钮；[extra] 追加尾部组件（如无恢复逃生口）。
class PassphraseUnlockPanel extends StatefulWidget {
  const PassphraseUnlockPanel({
    super.key,
    required this.hint,
    required this.submitLabel,
    required this.onSubmit,
    required this.onSuccess,
    this.extra = const [],
  });

  final String hint;
  final String submitLabel;

  /// 返回错误文案（null=成功）；成功后回调 [onSuccess]
  final Future<String?> Function(String pass) onSubmit;
  final VoidCallback onSuccess;
  final List<Widget> extra;

  @override
  State<PassphraseUnlockPanel> createState() => _PassphraseUnlockPanelState();
}

class _PassphraseUnlockPanelState extends State<PassphraseUnlockPanel> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(sectionPadding()),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.lock_outline,
              size: fontSizeDisplay(),
              color: context.tokens.textTertiary,
            ),
            SizedBox(height: formGap()),
            Text(widget.hint, style: textCaption(context)),
            SizedBox(height: formGap()),
            SizedBox(
              width: dialogWidthNarrow(),
              child: ObscureField(controller: _ctrl, label: l10n.e2eePassLabel),
            ),
            SizedBox(height: formGap()),
            PassphraseSubmitButton(
              label: widget.submitLabel,
              onSubmit: () => widget.onSubmit(_ctrl.text),
              onSuccess: widget.onSuccess,
            ),
            ...widget.extra,
          ],
        ),
      ),
    );
  }
}

/// 日期选择格（M2 公共件）：InkWell+InputDecorator；[onClear] 非空且 value 非空
/// 时显示清除按钮；[display] 自定义展示文案（默认 value ?? l10n.unset）。
Widget datePickTile(
  BuildContext context, {
  required String label,
  required String? value,
  required VoidCallback onTap,
  VoidCallback? onClear,
  String? display,
}) {
  final l10n = AppLocalizations.of(context)!;
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(6),
    child: InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        suffixIcon: onClear != null && value != null
            ? IconButton(
                icon: const Icon(Icons.clear, size: 16),
                onPressed: onClear,
              )
            : const Icon(Icons.calendar_today, size: 16),
      ),
      child: Text(
        display ?? (value ?? l10n.unset),
        style: TextStyle(
          color: value == null ? context.tokens.textDisabled : null,
        ),
      ),
    ),
  );
}

/// 分类树的子行区（M2 去重）：子分类行 + 「新增子类」行——
/// 物品分类树与记账分类树同款样板（实体不同，传 uuid/name 记录即可）。
class CategorySubRows extends StatelessWidget {
  const CategorySubRows({
    super.key,
    required this.subs,
    required this.onTapSub,
    required this.addLabel,
    required this.onAdd,
  });

  final List<({String uuid, String name})> subs;
  final void Function(String uuid) onTapSub;
  final String addLabel;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final s in subs)
        AppListTile(
          dense: true,
          icon: Icons.subdirectory_arrow_right,
          iconSize: 18,
          title: s.name,
          onTap: () => onTapSub(s.uuid),
        ),
      AddRowTile(indent: true, label: addLabel, onTap: onAdd),
    ],
  );
}

/// 「新建 XX」行统一件（2026-10-14 立——kindListAdd 文案自带「＋」+leading
/// 图标=视觉「++新建种类」实锚，同类手写散落 6+ 处）：图标本件单源；
/// **label 文案一律不带「＋/+」前缀**（l10n 键文案＋开头=违规——双显防再犯）。
class AddRowTile extends StatelessWidget {
  const AddRowTile({
    super.key,
    required this.label,
    this.onTap,
    this.indent = false,
  });

  final String label;
  final VoidCallback? onTap;

  /// 缩进行（子级「新建子类」——与 CategorySubRows 层级对齐）
  final bool indent;

  @override
  Widget build(BuildContext context) {
    return AppListTile(
      dense: true,
      contentPadding: indent
          ? EdgeInsets.only(left: emptyPadding(), right: sectionPadding())
          : EdgeInsets.symmetric(horizontal: sectionPadding()),
      icon: Icons.add,
      iconSize: 18,
      title: label,
      onTap: onTap,
    );
  }
}

/// 布局编辑条目（通用：tab 序/仪表盘卡序共用一套，2026-09-11）
class LayoutEditItem {
  final String id;
  final String label;
  const LayoutEditItem(this.id, this.label);
}

/// 布局拖动落点（审查 CR-B7-001，纯函数可测）：[ReorderableListView.onReorderItem]
/// 回调的索引已由框架修正（下移自动 -1）——这里只做移动，禁止再修正；
/// 纯函数供回归直测（widget 拖拽仿真脆弱，index 语义钉死在此）。
List<String> layoutReordered(List<String> items, int oldIndex, int newIndex) =>
    listReordered(items, oldIndex, newIndex);

/// 通用重排（2026-10-06 清单条目排序）：同 onReorderItem 已修正索引契约
/// （勿二次补减——CR-B7-001 实锚语义），供任意元素类型复用。
List<T> listReordered<T>(List<T> items, int oldIndex, int newIndex) {
  final next = List<T>.of(items);
  return next..insert(newIndex, next.removeAt(oldIndex));
}

/// 布局编辑弹层（统一组件：排序 + 显隐 + 「默认布局」开关；lockedIds 恒显不可关）。
/// 单列表**原位**模型（2026-09-12 用户实锚修复：隐藏与移位解耦）：
/// 隐藏=原位翻转 '!' 前缀，拖动=纯移位。「默认布局」开=忽略自定义（列表置灰
/// 不可编辑，自定义序保留——关开关即恢复）；所有布局入口同款模式（项目决策）。
/// 返回 (items, useDefault)；取消返回 null。
Future<({List<String> items, bool useDefault})?> showLayoutEditor(
  BuildContext context, {
  required String title,
  required List<LayoutEditItem> all,
  required List<String> layout,
  required bool useDefault,
  required Set<String> lockedIds,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final items = List<String>.of(layout);
  var isDefault = useDefault;
  // 2026-10-25 批A3 迁统一弹窗（原裸 AlertDialog）：条目多时（资料分类
  // 12 项）无滚动=iPhone 只显 9 项实锚。showAppDialog 统一容器（居中+
  // maxHeight+内容滚动+按钮恒可见）。
  final saved = await showAppDialog<bool>(
    context: context,
    kind: AppDialogKind.form,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDlg) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: Text(title,
                style: Theme.of(ctx).textTheme.titleLarge!
                    .copyWith(fontWeight: FontWeight.w600)),
          ),
          SwitchListTile(
            // 对齐（批A1 修复沿用）：与列表行同 padding——开关列纵向对齐
            contentPadding: EdgeInsets.symmetric(horizontal: 16),
            value: isDefault,
            title: Text(l10n.layoutUseDefault),
            onChanged: (v) => setDlg(() => isDefault = v),
          ),
          Flexible(
            child: IgnorePointer(
              ignoring: isDefault,
              child: Opacity(
                opacity: isDefault ? 0.45 : 1.0,
                // ReorderableListView 自管滚动（viewport=Flexible 分得的高，
                // 拖到边缘自动滚）——**勿再包 SingleChildScrollView/shrinkWrap**
                // （批A3 验收实锚：外包滚动破坏其滚动手势=只能看见部分
                // 条目且不可滚，iPhone 7 项实锚）
                child: ReorderableListView.builder(
                  itemCount: items.length,
                  onReorderItem: (o, n) {
                    setDlg(() {
                      // 审查 CR-B7-001：onReorderItem 的目标索引已由框架修正
                      // （下移自动补减 1；旧的 onReorder 回调才是未修正的）——
                      // 旧实现二次补减即落点少挪一格，切勿在此重复修正
                      final next = layoutReordered(items, o, n);
                      items
                        ..clear()
                        ..addAll(next);
                    });
                  },
                  itemBuilder: (_, i) {
                    final raw = items[i];
                    final id = raw.startsWith('!') ? raw.substring(1) : raw;
                    final isHidden = raw.startsWith('!');
                    final locked = lockedIds.contains(id);
                    final label = all
                        .firstWhere(
                          (a) => a.id == id,
                          orElse: () => LayoutEditItem(id, id),
                        )
                        .label;
                    return SwitchListTile(
                      key: ValueKey('layout-edit-$id'),
                      value: !isHidden,
                      title: Text(label),
                      subtitle: locked ? Text(l10n.layoutLockedItem) : null,
                      secondary: const Icon(Icons.drag_handle),
                      // 原位翻转可见性（位置不动——隐藏≠移位）
                      onChanged: locked
                          ? null
                          : (v) => setDlg(() => items[i] = v ? id : '!$id'),
                    );
                  },
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 24, 10),
            child: OverflowBar(
              alignment: MainAxisAlignment.end,
              spacing: 8,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text(l10n.cancel),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(l10n.confirm),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
  if (saved != true) return null;
  return (items: items, useDefault: isDefault);
}

/// 空态任务卡（交互 P2 引导式 onboarding）：域空态从「图标+按钮」升级为
/// 任务清单卡——每行一个可点任务（动作文案与原 EmptyState 一致=脚本/测试
/// 锚点不变）；有数据即整个消失（空态语义天然满足「完成即消失」）。
class EmptyTaskCard extends StatelessWidget {
  /// 四轮统一律：tasks 可选——空态卡不设动作钮（新增唯一入口=壳层 FAB）；
  /// 留参数兼容存量带任务空态（渐进迁移）
  const EmptyTaskCard({
    super.key,
    required this.message,
    this.tasks = const [],
  });

  /// 原 EmptyState.message（保留——历史文案是 e2e/ui_selftest 的地标锚）
  final String message;

  /// 任务行 (icon, label, onTap)；空=纯文案空态（统一律默认）
  final List<({IconData icon, String label, VoidCallback onTap})> tasks;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(kEmptyPadding),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: contentMaxWidth()),
          child: Card(
            margin: EdgeInsets.all(fineGap()),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    sectionPadding(),
                    sectionPadding(),
                    sectionPadding(),
                    fineGap(),
                  ),
                  child: Text(
                    message,
                    textAlign: TextAlign.center,
                    style: textBodySecondary(context),
                  ),
                ),
                if (tasks.isNotEmpty) ...[
                  groupDivider(),
                  for (final t in tasks)
                    AppListTile(
                      icon: t.icon,
                      iconColor: Theme.of(context).colorScheme.primary,
                      title: t.label,
                      titleMaxLines: 1,
                      titleOverflow: TextOverflow.ellipsis,
                      trailing: const Icon(Icons.chevron_right),
                      onTap: t.onTap,
                    ),
                  groupDivider(),
                ],
                Padding(
                  padding: EdgeInsets.all(fineGap()),
                  child: Text(
                    l10n.emptyTasksHint,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: tokens.textDisabled,
                      fontSize: fontSizeXs(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 组内分隔线（2026-09-12 用户统一要求：凡组内横线一律此函数——样式只改一处）
Divider groupDivider() => const Divider(height: 1);

/// 分段表单小节标题（交互 P2：长表单分段 基础/详情/关联——视觉锚点降认知负担）
/// [first]=首段（顶部少留白）
class FormSegmentHeader extends StatelessWidget {
  const FormSegmentHeader(
    this.label, {
    super.key,
    this.icon,
    this.first = false,
  });

  final String label;
  final IconData? icon;
  final bool first;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        0,
        first ? fineGap() : blockGap(),
        0,
        formGap(),
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: fontSizeTitle(),
              color: context.tokens.textTertiary,
            ),
            SizedBox(width: rowGap()),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: fontSizeSm(),
              fontWeight: FontWeight.w600,
              color: context.tokens.textTertiary,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}


/// 弹层形式（2026-10-22 项目决策：弹窗怎么弹，全由单点决定）。
enum AppDialogForm { center, bottomSheet, fullscreen }

/// 弹层语义类型（[showAppDialog] 调用必填——将来按类型差异化形态/统计
/// 的依据；旧语义件各归其类）。
enum AppDialogKind {
  form, // 表单输入（showFormSheet/FormSheet）
  quickForm, // 少字段快捷表单（showPromptForm）
  actionMenu, // 动作选择菜单（showActionSheet）
  container, // 容器原语（showDtSheet 直开：域齿轮/交易表单/QuickCapture）
  dangerConfirm, // 危险确认（confirmDangerous）
  confirm, // 普通确认（confirmDialog）
  info, // 信息展示（showDialog 族）
  keyboardSafeInfo, // 键盘安全信息弹窗（showKeyboardSafeDialog）
}

/// **全局弹层形式配置——改这一处，全体弹层跟着变。**
/// 负责人「先统一中心看效果，不合适再换」的载体：第一步恒 center
/// （2026-10-22）；观察后可改 bottomSheet 恢复底部族或逐类差异化。
AppDialogForm appDialogForm = AppDialogForm.center;

/// 弹层统一入口（2026-10-22 立）：**新弹窗一律走本函数**，不再直开
/// showModalBottomSheet/showDialog。
/// - [kind] 语义类型（必填）；
/// - [caller] 调用者域 id（如 'ledger'/'items.photo'——元信息：日志与
///   将来按域差异化的钩子）；
/// - [form] 形式覆盖（null=跟全局 [appDialogForm]）；
/// - [builder] 内容（壳内自带滚动/键盘避让）。
/// 旧语义件（showFormSheet/showActionSheet/showDtSheet/confirmXxx）保留
/// 为本入口的薄封装（调用方零改动跟进），容器分派单点在 [showDtSheet]。
///
/// 全屏态（2026-11-12 试点批）：[fullscreen]=true 走 App 全屏壳（Scaffold
/// + AppBar × + 底部内容自然布局），键盘避让由壳统一；**返回管线统一**
/// ——× / 系统返回 / 侧滑均经 [onWillClose] 守卫（表单自报 dirty；null=
/// 直接可关），守卫确认弹窗复用居中 confirmDangerous。试点=交易表单；
/// 铺开后 form/quickForm/container 全族自动全屏（kind 分派），本参数留
/// 作个别豁免开关。
Future<T?> showAppDialog<T>({
  required BuildContext context,
  required AppDialogKind kind,
  String? caller,
  AppDialogForm? form,
  required WidgetBuilder builder,
  bool cancelButton = true,
  bool fullscreen = false,
  String? fullscreenTitle,
  Future<bool> Function()? onWillClose,
}) {
  // ================================================================
  // 2026-10-24 终极统一：唯一弹窗函数。
  // 行为：居中弹窗 + 内容区可上下滚动 + 键盘弹出时弹窗适当收缩上移。
  // 所有弹窗（含/不含 TextField）一律经本函数——不允许第二个接口。
  // 如果出错，所有弹窗以同一种方式出错（负责人最高要求）。
  // ================================================================
  if (fullscreen) {
    return showDialog<T>(
      context: context,
      // 全屏=表单态：误触空白关闭等于丢数据——一律走返回管线（×/守卫）
      barrierDismissible: false,
      builder: (ctx) => FullscreenFormShell(
        title: fullscreenTitle ?? '',
        onWillClose: onWillClose,
        child: builder(ctx),
      ),
    );
  }
  return showDialog<T>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) {
      final bottom = MediaQuery.viewInsetsOf(ctx).bottom;
      final screenH = MediaQuery.sizeOf(ctx).height;
      final available = screenH - bottom;
      final maxH = (available * 0.8).clamp(180.0, 560.0);

      return Padding(
        padding: EdgeInsets.only(bottom: bottom),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxH, maxWidth: 440),
            child: Material(
              elevation: 6,
              color: Theme.of(ctx).colorScheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(28),
              clipBehavior: Clip.antiAlias,
              // 容器类弹层（showDtSheet：交易表单/QuickCapture 等无标题
              // 表单）统一底部取消钮（2026-11-06 负责人定档：× 悬浮钮在
              // 手机形态不易点，弃用；取消=基础共通件由壳统一供——各表单
              // 自带取消行时可传 cancelButton:false 防重复）
              child: kind == AppDialogKind.container && cancelButton
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Flexible(child: builder(ctx)),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                          child: TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: Text(MaterialLocalizations.of(ctx)
                                .cancelButtonLabel),
                          ),
                        ),
                      ],
                    )
                  : builder(ctx),
            ),
          ),
        ),
      );
    },
  );
}

/// 挂「文本真变化」监听（2026-11-12 铺开批·聚焦误判修复）：裸
/// addListener 会把**聚焦时框架的 selection=**（autofocus/点入）误报为
/// 用户输入（metrics 编辑态实锚：开层即 dirty）——本件挂监听时记录各
/// controller 的初始 text，回调中 text 真变化才触发 [markDirty]。
void bindTextChangeListeners(
    Iterable<TextEditingController> ctrls, VoidCallback markDirty) {
  final baseline = {for (final c in ctrls) c: c.text};
  for (final c in ctrls) {
    c.addListener(() {
      if (c.text != baseline[c]) markDirty();
    });
  }
}

/// 表单关闭守卫槽（2026-11-12 全屏试点批）：壳（[FullscreenFormShell]）
/// 的返回管线需要一个「问表单能否关闭」的钩子，而表单 State 在 builder
/// 内部才存在——本槽实现晚绑定：打开方建槽 → 传给壳（onWillClose 读槽）
/// 与表单（initState 注册守卫 / dispose 注销）。
///
/// 铺开期统一用法（交易表单为样板）：
/// ```dart
/// final guard = FormCloseGuard();
/// showDtSheet(..., fullscreen: true, fullscreenTitle: l10n.xxx,
///     onWillClose: guard.intercept, builder: (_) => MyForm(guard: guard));
/// ```
class FormCloseGuard {
  Future<bool> Function()? _fn;

  /// 注册守卫（表单 initState）。
  void bind(Future<bool> Function() fn) => _fn = fn;

  /// 注销（表单 dispose——弹层关闭时表单先于壳 unmount）。
  void unbind() => _fn = null;

  /// 壳侧入口：无守卫=可关（非表单内容或未及绑定）。
  Future<bool> intercept() async => await _fn?.call() ?? true;
}

/// App 全屏表单壳（2026-11-12 弹窗全屏化试点批）。
///
/// 形态：Scaffold 撑满 App 可用区——顶部 AppBar（× 关闭 + 标题）、
/// 中部内容（[child] 自带滚动）、resizeToAvoidBottomInset 键盘避让。
///
/// **返回管线统一**（负责人试点验收点）：×、系统返回键、iOS 侧滑
/// 全部汇入 [_FullscreenFormShellState._requestClose]：
/// ① [onWillClose]==null 或返回 true → 直接关闭；
/// ② 返回 false → 阻止（守卫弹窗由表单侧自管，如「放弃未保存的修改？」）。
class FullscreenFormShell extends StatefulWidget {
  const FullscreenFormShell(
      {super.key, required this.title, required this.child, this.onWillClose});

  final String title;
  final Widget child;
  final Future<bool> Function()? onWillClose;

  @override
  State<FullscreenFormShell> createState() => _FullscreenFormShellState();
}

class _FullscreenFormShellState extends State<FullscreenFormShell> {
  bool _closing = false; // 异步守卫期间防重入（连点 ×/返回键）

  Future<void> _requestClose() async {
    if (_closing) return;
    _closing = true;
    try {
      final ok = await widget.onWillClose?.call() ?? true;
      if (!mounted || !ok) return;
      Navigator.of(context).pop();
    } finally {
      _closing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // 去 Scaffold 化（2026-11-12 铺开批·SnackBar 双显修复）：壳自带
    // Scaffold 会与宿主页壳形成双层 SnackBar 宿主（ocr 实锚：轻提示
    // 双份）——改 Material+AppBar+Expanded；键盘避让由 viewInsets 手动
    // Padding（等效 resizeToAvoidBottomInset），安全区包 SafeArea。
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return PopScope(
      canPop: false, // 系统返回/侧滑 → 守卫管线（与 × 同一条路）
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _requestClose();
      },
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        child: Padding(
          padding: EdgeInsets.only(bottom: bottom),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppBar(
                  leading: IconButton(
                    tooltip: l10n.cancel,
                    icon: const Icon(Icons.close),
                    onPressed: _requestClose,
                  ),
                  title: Text(widget.title),
                ),
                Expanded(child: widget.child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 域弹层容器统一件（UI 重构二期批2 · 2026-10-17）：原型 proto_capture_sheet
/// 容器参数正式化——surfaceContainerLow 背景+顶角 28+拖把。**弹层家族
/// （表单/域菜单/QuickCapture）一律经本函数打开**，容器参数单源（改一处
/// 全体愈）；键盘避让/安全区/限宽由各调用形态自管（showFormSheet 全含、
/// 域菜单 SafeArea 自包、交易表单 viewInsets 内部自算）。
/// 2026-10-22 弹层统一批：本函数升级为**全弹层容器分派单点**——按全局
/// [appDialogForm] 分派中心/底部（第一步恒 center：showDialog+同规格
/// 圆角卡；底部参数 isScrollControlled/useSafeArea/constraints 仅底部态生效）。
Future<T?> showDtSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
  bool useSafeArea = false,
  BoxConstraints? constraints,
  bool cancelButton = true,
  bool fullscreen = false,
  String? fullscreenTitle,
  Future<bool> Function()? onWillClose,
}) {
  // 2026-10-24 终极统一：一律走 showAppDialog（居中+键盘安全+滚动）。
  // [cancelButton]=false：表单自带行内取消（保存旁）时关壳级底部取消防双取
  //（2026-11-12 试点：fullscreen 族壳供 AppBar+返回管线，行内取消钮走
  //  表单侧守卫后 pop——壳级取消不再适用）
  return showAppDialog<T>(
      context: context, kind: AppDialogKind.container, builder: builder,
      cancelButton: cancelButton,
      fullscreen: fullscreen, fullscreenTitle: fullscreenTitle,
      onWillClose: onWillClose);
}

/// 打开表单弹窗（2026-10-24 定稿：FormSheet 已 AlertDialog 化——经
/// showKeyboardSafeDialog（键盘避让统一件，iOS 真机长期实锚）直连；
/// 不再经 showDtSheet 的 Dialog 容器（防双层弹窗嵌套）。
Future<T?> showFormSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool fullscreen = false,
  String? fullscreenTitle,
  Future<bool> Function()? onWillClose,
}) {
  // 统一到 showAppDialog（2026-10-24 终极统一）；2026-11-12 全屏铺开批：
  // 大表单族 opt-in（fullscreen+title+guard 三参，标题上移 AppBar——
  // 内容内 FormSheet 自带 title 时应置 null 防重复）
  return showAppDialog<T>(
      context: context, kind: AppDialogKind.form, builder: builder,
      fullscreen: fullscreen, fullscreenTitle: fullscreenTitle,
      onWillClose: onWillClose);
}

/// 表单弹窗内容布局（2026-10-24 终极统一版）：纯 Column——标题固定
/// + Flexible 滚动内容 + 按钮固定。容器（Material/居中/键盘安全/
/// maxHeight）由 showAppDialog 统一提供，本类只负责内容排版。
class FormSheet extends StatelessWidget {
  const FormSheet(
      {super.key, this.title, required this.child, this.actions,
      this.footerAction});

  final Widget? title;
  final Widget child;
  final List<Widget>? actions;
  final Widget? footerAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: DefaultTextStyle(
              style: theme.textTheme.titleLarge!
                  .copyWith(fontWeight: FontWeight.w600),
              child: title!,
            ),
          ),
        Flexible(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  child,
                  if (footerAction != null) ...[
                    const SizedBox(height: 12),
                    Align(
                        alignment: Alignment.centerLeft,
                        child: footerAction!),
                  ],
                ],
              ),
            ),
          ),
        ),
        if (actions != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 24, 10),
            child: OverflowBar(
              alignment: MainAxisAlignment.end,
              spacing: 8,
              children: actions!,
            ),
          ),
      ],
    );
  }
}

/// 含滚动件弹层的容器布局（2026-10-24 双轨分流：原 FormSheet 布局——
/// AlertDialog 的 intrinsic 测量与内部 viewport（照片条等）结构性冲突，
/// 此类弹层经 [showFormSheetViewport] 打开并用本容器（自控滚动+Dialog 壳）。
class FormSheetViewportLayout extends StatelessWidget {
  const FormSheetViewportLayout(
      {super.key, this.title, required this.child, this.actions,
      this.footerAction});

  final Widget? title;
  final Widget child;
  final List<Widget>? actions;

  /// 动作区上方常驻左对齐动作（2026-10-23 换号恢复码实锚：extraAction 原放
  /// 字段滚动区内——真机点击无反应（滚动区裁剪/hit 被抢，web 恰好布局
  /// 不同而幸免）。滚动区外常驻=始终可见可点）。
  final Widget? footerAction;

  @override
  Widget build(BuildContext context) {
    // Material 承载（验收批 2026-10-19）：AlertDialog 自带 Material 而
    // FormSheet 无——AppDropdown/DropdownButton 菜单构建需要 Material 祖先
    // （「No Material widget found」指标编辑弹层实锚）；透明底不改观感
    return Material(
      type: MaterialType.transparency,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight:
              MediaQuery.sizeOf(context).height * formSheetHeightFactor(),
        ),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (title != null)
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    sectionPadding(),
                    blockGap(),
                    sectionPadding(),
                    fineGap(),
                  ),
                  child: DefaultTextStyle(
                    style: Theme.of(context).textTheme.titleLarge!
                        .copyWith(fontWeight: FontWeight.w600),
                    child: title!,
                  ),
                ),
              groupDivider(),
              // 横向留白单源（2026-10-23 用户实锚：注册弹窗裸 Column 贴边；
              // 调用方（如 _FormDialog）不得再自带横向 padding——防双重）
              Flexible(
                child: SingleChildScrollView(
                  padding:
                      EdgeInsets.symmetric(horizontal: sectionPadding()),
                  child: child,
                ),
              ),
              groupDivider(),
              if (footerAction != null) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                        sectionPadding(), fineGap(), 0, 0),
                    child: footerAction!,
                  ),
                ),
              ],
              if (actions != null)
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    sectionPadding(),
                    fineGap(),
                    sectionPadding(),
                    blockGap(),
                  ),
                  child: OverflowBar(
                    alignment: MainAxisAlignment.end,
                    spacing: rowGap(),
                    children: actions!,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 打开**含滚动件**的表单弹层（2026-10-24 双轨分流：AlertDialog 的
/// IntrinsicWidth 测量与弹层内部任何 viewport（横向照片条/列表）结构性
/// 冲突（检查记录弹层实锚）——此类弹层走 Dialog 容器自控布局（原
/// FormSheet 链），键盘避让由 showDtSheet 分派层承担。纯表单一律
/// [showFormSheet]（AlertDialog 原生风）。
Future<T?> showFormSheetViewport<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool fullscreen = false,
  String? fullscreenTitle,
  Future<bool> Function()? onWillClose,
}) {
  // 2026-11-06 改道 form 族（原 showDtSheet 容器壳）：内容是 FormSheet+
  // formDialogActions（自带取消行，onCancel 挂照片回收等清理钩子）——
  // 容器族壳的统一底部取消会与之双取（widget_test 实锚）。form 族壳
  // 不加壳级取消，取消失配归位。
  //（2026-11-12 全屏铺开批③：三参透传给 showFormSheet）
  return showFormSheet<T>(context: context, builder: builder,
      fullscreen: fullscreen, fullscreenTitle: fullscreenTitle,
      onWillClose: onWillClose);
}

/// 行操作菜单（2026-09-12 统一件：行尾「⋯」的动作菜单一律走本函数——
/// 底部弹层大目标、danger 项红字；替代各处手写 showModalBottomSheet 与
/// PopupMenuButton 并存的两种形态）。
/// [actions] 每项 (value, icon, label, danger)。
Future<T?> showActionSheet<T>(
  BuildContext context, {
  required List<(T, IconData, String, {bool danger})> actions,

  /// 顶部说明文字（2026-10-22 退出登录 C 批：状态说明+动作选择场景；
  /// 可空兼容纯菜单用法）。
  String? body,
}) async {
  final l10n = AppLocalizations.of(context)!;
  // 2026-10-20 弹层统一批：行操作菜单原为居中 AlertDialog，与域齿轮/
  // QuickCapture 的底部 sheet 两套形态并存（用户实锚：有的居中、有的
  // 贴边）。统一走 showDtSheet——同一拖把/顶角/背景，动作列表可滚动。
  return showDtSheet<T>(
    context: context,
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (body != null) ...[
              Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: sectionPadding(), vertical: blockGap()),
                child: Text(body,
                    style: textBodySecondary(ctx)),
              ),
              Divider(height: 1, color: ctx.dt.outlineVariant),
            ],
            for (final (v, icon, label, danger: danger) in actions)
              AppListTile(
                dense: true,
                icon: icon,
                iconSize: fontSizeTitle(),
                iconColor: danger ? Theme.of(ctx).colorScheme.error : null,
                title: label,
                titleStyle: danger
                    ? TextStyle(color: Theme.of(ctx).colorScheme.error)
                    : null,
                onTap: () => Navigator.pop(ctx, v),
              ),
            Divider(height: 1, color: ctx.dt.outlineVariant),
            AppListTile(
              dense: true,
              icon: Icons.close,
              iconSize: fontSizeTitle(),
              iconColor: ctx.dt.onSurfaceVariant,
              title: l10n.cancel,
              onTap: () => Navigator.pop(ctx),
            ),
            SizedBox(height: blockGap()),
          ],
        ),
      ),
    ),
  );
}

/// 统一下拉选择器（2026-09-12 用户统一要求：账户/分类/种类/状态等一切
/// DropdownButtonFormField 一律走本组件——[onNew] 非空即尾部出现「＋ 新建」
/// 行内项（创建随手可得）；固定域（状态等枚举）不传 onNew 即无新建。
/// options=(value,label) 列表；当前值不在 options 自动兜底置顶（开放字符串）。
class AppDropdown<T> extends StatefulWidget {
  const AppDropdown({
    super.key,
    required this.value,
    required this.label,
    required this.options,
    this.onNew,
    this.onChanged,
    this.newLabel,
    this.leadingNullOption,
    this.isDense = false,
  });

  final T? value;
  final String label;
  final List<(T, String)> options;
  final Future<T?> Function()? onNew; // 返回新建值（null=取消）；null=无行内新建
  final ValueChanged<T?>? onChanged;
  final String? newLabel;
  final String? leadingNullOption; // 首位「全部/未分类」空值项文案
  final bool isDense;

  @override
  State<AppDropdown<T>> createState() => _AppDropdownState<T>();
}

class _AppDropdownState<T> extends State<AppDropdown<T>> {
  static const _newSentinel = '\u0000new';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final opts = List<(T, String)>.of(widget.options);
    final hasValue = widget.value != null;
    final known = opts.any((o) => o.$1 == widget.value);
    final items = <DropdownMenuItem<T>>[
      if (widget.leadingNullOption != null)
        DropdownMenuItem<T>(
          value: null,
          child: Text(widget.leadingNullOption!, style: textSubtitle(context)),
        ),
      if (hasValue && !known)
        // 当前值不在字典（历史/已删/自定义）——原样置顶防失配
        DropdownMenuItem<T>(
          value: widget.value,
          child: Text('${widget.value}'),
        ),
      for (final (v, label) in opts)
        DropdownMenuItem<T>(
          value: v,
          child: Text(label, style: textSubtitle(context)),
        ),
      if (widget.onNew != null)
        DropdownMenuItem(
          value: _newSentinel as T,
          child: Row(
            children: [
              Icon(Icons.add, size: fontSizeMd(), color: context.tokens.info),
              SizedBox(width: formGap()),
              Text(widget.newLabel ?? l10n.newCategoryInline),
            ],
          ),
        ),
    ];
    return DropdownButtonFormField<T>(
      initialValue: widget.value,
      isDense: widget.isDense,
      // 窄屏自适应（2026-09-16）：内部 Row 默认按「最宽菜单项」自然宽度布局，
      // 窄屏/大字体下必然溢出（实锚 320px 物品页溢出 34px）——isExpanded 让
      // 选中项走 Expanded 收缩+省略号，从根上消除该类溢出。
      isExpanded: true,
      decoration: InputDecoration(
        labelText: widget.label,
        border: const OutlineInputBorder(),
      ),
      items: items,
      onChanged: (v) async {
        if (v == (_newSentinel as T)) {
          final created = await widget.onNew!();
          if (created != null) widget.onChanged?.call(created);
          return;
        }
        widget.onChanged?.call(v);
      },
    );
  }
}

/// 行内新建询问弹层（2026-09-12 统一件：分类/种类等「输名即建」场景共用，
/// 替代各表单私有实现——取消/空名返回 null，调用方自决后续）
Future<String?> promptNewName(
  BuildContext context, {
  required String title,
  required String label,
  String? initial,
}) async {
  final v = await showPromptForm(
    context,
    title: title,
    fields: [
      PromptField(reqMark(label), autofocus: true, initial: initial ?? ''),
    ],
  );
  final name = v is List && v.isNotEmpty ? v.first.trim() : null;
  return (name != null && name.isNotEmpty) ? name : null;
}

/// 少字段询问弹层的字段描述（[showPromptForm] 统一件入参）。
class PromptField {
  const PromptField(
    this.label, {
    this.initial = '',
    this.obscure = false,
    this.multiline = false,
    this.keyboard,
    this.helper,
    this.autofocus = false,
    this.capitalization,
  });

  final String label;
  final String initial;
  final bool obscure; // 口令类：走 ObscureField 统一件（眼睛可看）
  final bool multiline;
  final TextInputType? keyboard;
  final String? helper;
  final bool autofocus;
  final TextCapitalization? capitalization;
}

/// 少字段询问弹层统一件（2026-09-29 治理批，坑档 §二.12）：
/// StatefulWidget **自持 controller**，`State.dispose` 由框架在弹层退出
/// 动画播完、组件真正卸载后才执行——根治「函数内建 controller + await
/// showDialog + await 后 dispose 撞退出动画重建」的 debug 红屏
/// （先例：account_actions.dart `_FormDialog`）。
/// 返回值约定：null=取消；`List<String>`=确认（各字段 trim 后按序）；
/// String=extraAction 的 returnValue（第三按钮，如配额「恢复默认」）。
/// 空值校验留给调用方后滤（与既有 promptNewName 语义一致）。
class PromptFormDialog extends StatefulWidget {
  const PromptFormDialog({
    super.key,
    required this.title,
    required this.fields,
    this.body,
    this.okLabel,
    this.cancelLabel,
    this.extraAction,
    this.narrow = false,
    this.closeGuard,
  });

  /// 全屏壳返回守卫（2026-11-12 全屏铺开批——showPromptForm 统一注入；
  /// dirty=任一字段偏离 initial）。null=非全屏宿主（兼容旧测试直构）。
  final FormCloseGuard? closeGuard;

  final String title;
  final List<PromptField> fields;
  final String? body;
  final String? okLabel;
  final String? cancelLabel;

  /// 第三按钮（如「恢复默认」）：(按钮文案, pop 返回值)
  final (String, String)? extraAction;

  /// 内容限窄宽（对齐既有 dialogWidthNarrow 弹层：ent/backup 系）
  final bool narrow;

  @override
  State<PromptFormDialog> createState() => _PromptFormDialogState();
}

/// 金额行（2026-10-02 行结构治本批）：ListTile 内部**非 Flex 布局**——
/// leading/标题/副标题/trailing 按各自内容宽顺序占位、无收缩者；窄屏×字体
/// 缩放下，不可断行的副标题最小宽会把 trailing 金额**静默顶出屏**（生产实锚
/// 2026-10-02：购物 2225 行 web 见金额/手机不见——320x1.3 金额右缘 327.7px
/// 出屏 7.7px；ListTile 不抛 RenderFlex 异常，noOverflow 类锚测不到）。
///
/// 本组件=显式 `Row + Expanded`：标题列吸收全部收缩，trailing 永不出屏；
/// 限宽 clamp 内置（tileTrailingMaxWidth）。**带动态文本 trailing 的列表行
/// 一律走本组件**，禁止再手写 ListTile + 金额/数值。
class AmountListRow extends StatelessWidget {
  const AmountListRow({
    super.key,
    this.leading,
    required this.title,
    this.subtitle,
    required this.trailingText,
    this.trailingStyle,
    this.trailingWrap = false,
    this.trailingMaxLines = 2,
    this.dense = false,
    this.onTap,
    this.onLongPress,
  });

  final Widget? leading;
  final Widget title;
  final Widget? subtitle;

  /// 行尾金额/数值文本（自动限宽收缩）
  final String trailingText;
  final TextStyle? trailingStyle;

  /// false=FittedBox scaleDown（金额语义：字号随宽收缩不换行）；
  /// true=自然字号+换行截断（数值语义：系统字体缩放真实跟随，2026-09-29
  /// 动态字号批定稿——scaleDown 会把字体放大全吃掉，无障碍语义反转）。
  final bool trailingWrap;
  final int trailingMaxLines;

  /// 紧行（更紧的垂直内边距）
  final bool dense;
  final VoidCallback? onTap;
  final GestureLongPressCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final clamp = BoxConstraints(
      maxWidth: tileTrailingMaxWidth(MediaQuery.sizeOf(context).width),
    );
    final Widget trailing = trailingWrap
        ? ConstrainedBox(
            constraints: clamp,
            child: Text(
              trailingText,
              maxLines: trailingMaxLines,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: trailingStyle,
            ),
          )
        : ConstrainedBox(
            constraints: clamp,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(trailingText, style: trailingStyle),
            ),
          );
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        title,
        if (subtitle != null) ...[SizedBox(height: fineGap() * 0.5), subtitle!],
      ],
    );
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: sectionPadding(),
          vertical: dense ? tightGap() : formGap(),
        ),
        child: Row(
          children: [
            if (leading != null) ...[leading!, SizedBox(width: rowGap())],
            Expanded(child: content),
            SizedBox(width: tightGap()),
            trailing,
          ],
        ),
      ),
    );
  }
}

class _PromptFormDialogState extends State<PromptFormDialog> {
  late final List<TextEditingController> _ctrls = [
    for (final f in widget.fields) TextEditingController(text: f.initial),
  ];

  bool get _dirty {
    for (final (i, f) in widget.fields.indexed) {
      if (_ctrls[i].text != f.initial) return true;
    }
    return false;
  }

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

  Future<void> _requestClose() async {
    if (await _confirmClose() && mounted) Navigator.pop(context);
  }

  @override
  void initState() {
    super.initState();
    widget.closeGuard?.bind(_confirmClose);
  }

  @override
  void dispose() {
    widget.closeGuard?.unbind();
    for (final c in _ctrls) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget content = SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.body != null) ...[
            Text(widget.body!, style: textCaption(context)),
            SizedBox(height: formGap()),
          ],
          for (final (i, f) in widget.fields.indexed) ...[
            if (i > 0) SizedBox(height: formGap()),
            if (f.obscure)
              ObscureField(
                controller: _ctrls[i],
                label: f.label,
                helperText: f.helper,
              )
            else
              TextField(
                controller: _ctrls[i],
                autofocus: f.autofocus,
                maxLines: f.multiline ? 4 : 1,
                keyboardType: f.keyboard,
                textCapitalization: f.capitalization ?? TextCapitalization.none,
                decoration: InputDecoration(
                  labelText: f.label,
                  helperText: f.helper,
                  helperMaxLines: 2,
                  border: const OutlineInputBorder(),
                ),
              ),
          ],
        ],
      ),
    );
    // 2026-10-24：AlertDialog→FormSheet（Flexible 滚动+按钮固定——
    // 键盘弹出时内容区自动缩小，取消/确定按钮永远可见）
    //（2026-11-12 全屏铺开：标题已上移壳 AppBar——内容内不再重复）
    return FormSheet(
      title: widget.closeGuard == null ? Text(widget.title) : null,
      actions: [
        dialogDismissAction(
          onPressed: _requestClose,
          child: Text(widget.cancelLabel ?? l10n.cancel),
        ),
        if (widget.extraAction != null)
          dialogDismissAction(
            onPressed: () => Navigator.pop(context, widget.extraAction!.$2),
            child: Text(widget.extraAction!.$1),
          ),
        dialogPrimaryAction(
          onPressed: () =>
              Navigator.pop(context, [for (final c in _ctrls) c.text.trim()]),
          child: Text(widget.okLabel ?? l10n.confirm),
        ),
      ],
      child: widget.narrow
          ? SizedBox(width: dialogWidthNarrow(), child: content)
          : content,
    );
  }
}

/// [PromptFormDialog] 的函数式入口（各「少字段询问」场景统一走这里，
/// 不再各自函数内建 controller——存量治理见 2026-09-29 批 commit）。
Future<Object?> showPromptForm(
  BuildContext context, {
  required String title,
  required List<PromptField> fields,
  String? body,
  String? okLabel,
  String? cancelLabel,
  (String, String)? extraAction,
  bool narrow = false,
}) {
  // 2026-10-24：showDialog 直连→showKeyboardSafeDialog 统一件（键盘避让单源）
  // 2026-10-24 统一键盘安全：改 bottomSheet（之前 showDialog+Padding
  // 在表单高度>剩余空间时按钮被键盘遮挡——真机实锚）；去 useSafeArea
  // 防 widget test 挂起
  // 统一到 showAppDialog（showAppDialog 自带键盘安全+居中+滚动容器）
  //（2026-11-12 全屏铺开批①：quickForm 族单点全屏——title 上移 AppBar、
  //  guard 注入 dirty=任一字段偏离 initial，9 处调用自动跟进）
  final guard = FormCloseGuard();
  return showAppDialog<Object?>(
    context: context,
    kind: AppDialogKind.quickForm,
    fullscreen: true,
    fullscreenTitle: title,
    onWillClose: guard.intercept,
    builder: (_) => PromptFormDialog(
      title: title,
      fields: fields,
      body: body,
      okLabel: okLabel,
      cancelLabel: cancelLabel,
      extraAction: extraAction,
      narrow: narrow,
      closeGuard: guard,
    ),
  );
}

/// 领域错误 → 当前语言文案（P4 错误码化统一出口）。
/// 三级：AppException(code)→arb 映射；ArgumentError（存量）→原 message
/// （迁移期兜底）；其他→通用文案+原文。表单逐字段内联用 err.name 判定
/// 字段、errorMessageOf 出文案。
String errorMessageOf(AppLocalizations l10n, Object e) {
  // 2026-12-06 深审批：String 直传=错误码（E2eeEnableResult.errorCode 等
  // 非异常形态的 code 通道——注册表兜底同 AppException 路径）
  if (e is String && kErrorMessagesZh.containsKey(e)) {
    return _codeMessage(l10n, e, const {});
  }
  if (e is AppException) {
    return _codeMessage(l10n, e.code, e.params);
  }
  // P4.5 类型化异常（crypto/backup/transfer/网络）：code 命中走 _codeMessage
  //（mk_/gk_/net 等 code 统一分发——2026-12-06 重组后 DomainException 的
  // case 已平铺进 _codeMessage，此处只保留路由入口）
  if (e is DomainException) {
    final code = (e as dynamic).code as String?;
    if (code != null) return _codeMessage(l10n, code, const {});
    return e.message;
  }
  if (e is ArgumentError) return '${e.message ?? e}';
  return '$e';
}

String _codeMessage(AppLocalizations l10n, String code, Map<String, String> params) {
  switch (code) {
      case 'sch_title_empty':
        return l10n.errSchTitleEmpty;
      case 'sch_date_format':
        return l10n.errSchDateFormat;
      case 'sch_time_format':
        return l10n.errSchTimeFormat;
      case 'sch_kind_unknown':
        return l10n.errSchKindUnknown;
      case 'sch_repeat_unknown':
        return l10n.errSchRepeatUnknown;
      case 'vlt_site_empty':
        return l10n.errVltSiteEmpty;
      case 'vlt_user_empty':
        return l10n.errVltUserEmpty;
      case 'vlt_secret_empty':
        return l10n.errVltSecretEmpty;
      case 'vlt_type_unknown':
        return l10n.errVltTypeUnknown;
      case 'vlt_totp_base32':
        return l10n.errVltTotpBase32;
      case 'item_kind_empty':
        return l10n.errItemKindEmpty;
      case 'item_ref_empty':
        return l10n.errItemRefEmpty;
      case 'item_name_empty':
        return l10n.errItemNameEmpty;
      case 'item_category_empty':
        return l10n.errItemCategoryEmpty;
      case 'item_quantity_min':
        return l10n.errItemQuantityMin;
      case 'item_return_days_min':
        return l10n.errItemReturnDaysMin;
      case 'item_status_empty':
        return l10n.errItemStatusEmpty;
      case 'item_not_found':
        return l10n.errItemNotFound;
      case 'event_type_empty':
        return l10n.errEventTypeEmpty;
      case 'event_date_format':
        return l10n.errEventDateFormat;
      case 'event_return_date_format':
        return l10n.errEventReturnDateFormat;
      case 'icat_name_empty':
        return l10n.errIcatNameEmpty;
      case 'icat_kind_empty':
        return l10n.errIcatKindEmpty;
      case 'visit_date_format':
        return l10n.errVisitDateFormat;
      case 'visit_followup_date_format':
        return l10n.errVisitFollowupDateFormat;
      case 'metric_date_format':
        return l10n.errMetricDateFormat;
      case 'metric_type_empty':
        return l10n.errMetricTypeEmpty;
      case 'metric_value_empty':
        return l10n.errMetricValueEmpty;
      case 'med_name_empty':
        return l10n.errMedNameEmpty;
      case 'med_times_count':
        return l10n.errMedTimesCount(params['max'] ?? '?');
      case 'med_time_format':
        return l10n.errMedTimeFormat;
      case 'med_start_date_format':
        return l10n.errMedStartDateFormat;
      case 'med_end_date_format':
        return l10n.errMedEndDateFormat;
      case 'med_end_before_start':
        return l10n.errMedEndBeforeStart;
      case 'exam_date_format':
        return l10n.errExamDateFormat;
      case 'exam_kind_empty':
        return l10n.errExamKindEmpty;
      case 'acc_name_empty':
        return l10n.errAccNameEmpty;
      case 'acc_kind_unknown':
        return l10n.errAccKindUnknown;
      case 'acc_currency_unknown':
        return l10n.errAccCurrencyUnknown;
      case 'acc_not_found':
        return l10n.errAccNotFound;
      case 'acc_transfer_same':
        return l10n.errAccTransferSame;
      case 'acc_amount_positive':
        return l10n.errAccAmountPositive;
      case 'acc_to_amount_positive':
        return l10n.errAccToAmountPositive;
      case 'txn_kind_invalid':
        return l10n.errTxnKindInvalid;
      case 'txn_amount_positive_int':
        return l10n.errTxnAmountPositiveInt;
      case 'txn_ref_missing':
        return l10n.errTxnRefMissing;
      case 'book_name_empty':
        return l10n.errBookNameEmpty;
      case 'cat_name_empty':
        return l10n.errCatNameEmpty;
      case 'cat_kind_invalid':
        return l10n.errCatKindInvalid;
      case 'share_conflict_ancestor':
        return l10n.errShareConflictAncestor;
      case 'hibp_key_invalid':
        return l10n.errHibpKeyInvalid;
      case 'hibp_rate_limited':
        return l10n.errHibpRateLimited;
      case 'hibp_query_failed':
        return l10n.errHibpQueryFailed(params['status'] ?? '?');
      case 'hibp_password_check_failed':
        return l10n.errHibpPasswordCheckFailed(params['status'] ?? '?');
      case 'hibp_email_invalid':
        return l10n.errHibpEmailInvalid;
      case 'kit_contacts_range':
        return l10n.errKitContactsRange(params['max'] ?? '?');
      case 'kit_slot_duplicate':
        return l10n.errKitSlotDuplicate;
      case 'kit_config_unavailable':
        return l10n.errKitConfigUnavailable;
      case 'fc_direction_unknown':
        return l10n.errFcDirectionUnknown;
      case 'fc_amount_positive':
        return l10n.errFcAmountPositive;
      case 'fc_date_format':
        return l10n.errFcDateFormat;
      case 'fc_repeat_unknown':
        return l10n.errFcRepeatUnknown;
      case 'fc_until_format':
        return l10n.errFcUntilFormat;
      case 'fc_until_before_date':
        return l10n.errFcUntilBeforeDate;
      case 'fc_certainty_unknown':
        return l10n.errFcCertaintyUnknown;
      // P4.5 类型化异常（crypto/backup/transfer）——code 命中走 l10n（与
      // AppException 的 code 统一平铺分发：2026-12-06 重组 _codeMessage，
      // DomainException 的 code 走同参数同 switch，语义无损）
      case 'mk_pass_set':
        return l10n.errMkPassSet;
      case 'mk_pass_unset':
        return l10n.errMkPassUnset;
      case 'mk_unavailable':
          return l10n.errMkUnavailable;
        case 'gk_photo_fek_fail':
          return l10n.errGkPhotoFekFail;
        case 'gk_invite_bad':
          return l10n.errGkInviteBad;
        case 'gk_invite_no_envelope':
          return l10n.errGkInviteNoEnvelope;
        case 'gk_join_keys_pending':
          return l10n.errGkJoinKeysPending;
        case 'gk_rotate_members_missing':
          return l10n.errGkRotateMembersMissing;
        case 'gk_envelope_bad':
          return l10n.errGkEnvelopeBad;
        case 'gk_content_bad':
          return l10n.errGkContentBad;
        case 'cb_key_unavailable':
          return l10n.errCbKeyUnavailable;
        case 'cb_format_bad':
          return l10n.errCbFormatBad;
        // 2026-12-05 扫码登录实锚（iOS 网络权限未授予静默失败）：文案带
        // 系统设置自查指引——用户首装的第一个网络请求就可能撞权限墙
        case 'net_unreachable':
          return l10n.errNetUnreachable;
        // 2026-12-08 CI 护栏补注册（成员批引入抛点漏进注册表——错误码
        // 覆盖闸拦截）
        case 'member_name_empty':
          return l10n.errMemberNameEmpty;
      // 2026-12-06 深审批 20 码（sync/e2ee/group 域中文串 code 化）
      case 'sync_not_configured':
        return l10n.errSyncNotConfigured;
      case 'e2ee_already_enabled':
        return l10n.errE2eeAlreadyEnabled;
      case 'e2ee_local_data_no_envelope':
        return l10n.errE2eeLocalDataNoEnvelope;
      case 'e2ee_other_device_enabled':
        return l10n.errE2eeOtherDeviceEnabled;
      case 'e2ee_envelope_missing':
        return l10n.errE2eeEnvelopeMissing;
      case 'e2ee_envelope_incomplete':
        return l10n.errE2eeEnvelopeIncomplete;
      case 'e2ee_recovery_unsupported':
        return l10n.errE2eeRecoveryUnsupported;
      case 'e2ee_recovery_envelope_missing':
        return l10n.errE2eeRecoveryEnvelopeMissing;
      case 'e2ee_recovery_envelope_incomplete':
        return l10n.errE2eeRecoveryEnvelopeIncomplete;
      case 'e2ee_no_local_recovery_envelope':
        return l10n.errE2eeNoLocalRecoveryEnvelope;
      case 'e2ee_key_mismatch_server':
        return l10n.errE2eeKeyMismatchServer;
      case 'e2ee_pass_wrong':
        return l10n.errE2eePassWrong;
      case 'e2ee_locked_hint':
        return l10n.errE2eeLockedHint;
      case 'e2ee_decrypt_mismatch':
        return l10n.errE2eeDecryptMismatch;
      case 'group_key_envelope_missing':
        return l10n.errGroupKeyEnvelopeMissing;
      case 'group_member_keys_missing':
        return l10n.errGroupMemberKeysMissing(params['count'] ?? '');
      case 'group_member_keys_unavailable':
        return l10n.errGroupMemberKeysUnavailable;
      case 'group_invite_envelope_missing':
        return l10n.errGroupInviteEnvelopeMissing;
      case 'group_key_not_ready':
        return l10n.errGroupKeyNotReady;
      case 'group_key_unavailable':
        return l10n.errGroupKeyUnavailable;
      case 'sub_category_create_failed':
        return l10n.errSubCategoryCreateFailed;
    }
    // 未知码兜底：注册表中文（与 AppException.message 同源）
    return kErrorMessagesZh[code] ?? code;
  }

/// 记录条目统一卡（2026-10-13 三轮修订：记录级条目容器全库统一——
/// surfaceContainerHigh 大圆角卡，记账/物品现款推广到健康/清单/指标；
/// 此前各域裸 ListTile / 白 Card 混杂实锚。用法：包住条目行（ListTile
/// 须 Material 承载 ink——本卡即承载层）。
class RecordCard extends StatelessWidget {
  const RecordCard({super.key, required this.child, this.padding});

  final Widget child;

  /// 外边距（默认记录卡规格：横向卡槽距+行间距 8）。
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          padding ??
          const EdgeInsets.fromLTRB(
            DtSpacing.cardH + 8,
            0,
            DtSpacing.cardH + 8,
            DtSpacing.row,
          ),
      child: Material(
        color: context.dt.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DtRadius.block),
        ),
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
  }
}

/// 域齿轮菜单项（件⑤菜单数组化）：icon+label+动作——四域菜单统一数据化，
/// 顺序由调用方按「管理→功能→数据（回收站恒尾）」规则排。
class DomainMenuItem {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const DomainMenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });
}

/// 域齿轮菜单弹层统一件（件⑤）：分项序由 items 数组序决定（九轮规则：
/// 管理→功能→数据，回收站恒尾）。UI 重构二期批2（2026-10-17）：容器规格
/// 走 showDtSheet（原型正式化）+行图标 tonal 圆容器（全圆图标容器——
/// 形状语言律，与组卡视觉同语言）。
Future<void> showDomainMenuSheet(
  BuildContext context,
  List<DomainMenuItem> items,
) {
  return showDtSheet<void>(
    context: context,
    builder: (sctx) => SafeArea(
      // 菜单项可能超高（记账 6 项实锚）——小屏滚动兜底
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final it in items)
              ListTile(
                leading: Container(
                  width: menuIconToneSize(),
                  height: menuIconToneSize(),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: sctx.dt.surfaceContainerHigh,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    it.icon,
                    size: menuIconSize(),
                    color: sctx.dt.onSurfaceVariant,
                  ),
                ),
                title: Text(it.label),
                onTap: () {
                  Navigator.pop(sctx);
                  it.onTap();
                },
              ),
            SizedBox(height: blockGap()),
          ],
        ),
      ),
    ),
  );
}

/// 域级「更多操作」按钮（十轮治本统一件——四域各自手写 IconButton 导致
/// 图标/尺寸/色值漂移实锚：全局换 ⋯ 时 sed 猜形态漏一处=不统一的根因）。
/// 一律 Icons.more_vert + 域头规格；域设置入口禁止再手写。
class DomainMenuButton extends StatelessWidget {
  const DomainMenuButton({
    super.key,
    required this.tooltip,
    required this.onPressed,
  });

  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      icon: Icon(Icons.more_vert, size: 20, color: context.dt.onSurfaceVariant),
      onPressed: onPressed,
    );
  }
}

/// 键盘安全弹层（2026-10-15 label 遮挡根治批·统一件）：showDialog 包装
/// ——键盘弹出时自动上推（viewInsets padding），防止 AlertDialog 内容被
/// 压缩/首字段 label 上浮被裁（地点新增表单实锚）。**所有含 TextField
/// 的弹层一律走本函数**（showDialog 直连=keyboard_overlay_guard_test 红）。
Future<T?> showKeyboardSafeDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  Color? barrierColor,
  String? barrierLabel,
  bool useRootNavigator = true,
}) {
  // 统一到 showAppDialog（2026-10-24 终极统一）
  return showAppDialog<T>(
      context: context, kind: AppDialogKind.form, builder: builder);
}

/// 图标 + 文本操作行统一件（2026-10-21 账户图标缺失实锚）：
/// 所有“左侧图标 + 标题（可选副标题）+ 点击”的行**一律走本件**，
/// `icon` 必填，避免手写 ListTile 漏 leading 或各页面图标规格漂移。
/// 说明/纯文本行、纯开关行不适用（不是操作行）。
class AppListTile extends StatelessWidget {
  const AppListTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.enabled = true,
    this.trailing,
    this.iconColor,
    this.titleStyle,
    this.contentPadding,
    this.dense = false,
    this.iconSize,
    this.titleMaxLines,
    this.titleOverflow,
    this.selected = false,
    this.onLongPress,
  });

  final IconData icon;
  final String title;
  final Widget? subtitle;
  final VoidCallback? onTap;
  final bool enabled;
  final Widget? trailing;
  final Color? iconColor;
  final TextStyle? titleStyle;
  final EdgeInsetsGeometry? contentPadding;
  final bool dense;
  final double? iconSize;
  final int? titleMaxLines;
  final TextOverflow? titleOverflow;
  final bool selected;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: dense,
      selected: selected,
      leading: Icon(icon, size: iconSize, color: iconColor),
      title: Text(
        title,
        style: titleStyle,
        maxLines: titleMaxLines,
        overflow: titleOverflow,
      ),
      subtitle: subtitle,
      trailing: trailing,
      enabled: enabled,
      onTap: enabled ? onTap : null,
      onLongPress: enabled ? onLongPress : null,
      contentPadding: contentPadding,
    );
  }
}

/// 管理域组卡统一件（UI 重构二期批1 · 2026-10-17）：原型 proto_settings
/// `_group` 正式版——大圆角卡（DtRadius.block）+可选组头+行间分隔线
/// （indent 64）+token 色单源。管理根列表六组与六区子页块**一律用本件**
/// （禁止页面自建 Container/Material 组容器——同类统一律）。
class ManageGroupCard extends StatelessWidget {
  const ManageGroupCard({
    super.key,
    this.title,
    required this.children,
    this.showHeader = true,
    this.padding,
  });

  /// 组头（null/空=无头单块卡——根列表单行组用）
  final String? title;

  /// 行集（调用方传 ListTile 族行；分隔线由本件自动插入）
  final List<Widget> children;

  /// 是否显示组头（多行组默认显；单行组可关）
  final bool showHeader;

  /// 外缘水平留白（默认 sectionPadding——根列表/区页同款）
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final body = Material(
      color: context.dt.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DtRadius.block),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                indent: 64,
                color: context.dt.outlineVariant.withValues(alpha: 0.4),
              ),
            children[i],
          ],
        ],
      ),
    );
    return Padding(
      padding: padding ?? EdgeInsets.symmetric(horizontal: sectionPadding()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showHeader && (title ?? '').isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
              child: Text(
                title!,
                style: TextStyle(
                  fontSize: fontSizeXs(),
                  fontWeight: FontWeight.w600,
                  color: context.dt.onSurfaceVariant,
                ),
              ),
            ),
          body,
        ],
      ),
    );
  }
}
