/// 全屏擦除进度页（2026-10-28 项目决策）：
/// 吊销自身/恢复出厂/注销账号 → **立即进入本页执行擦除**，期间不可返回、
/// 不可操作，完成后自动回到初始态——从机制上消灭「擦除后仍撞锁门/旧界面」
/// 的窗口（此前锁门复位依赖事件时序，iPhone 快、Android 慢实锚）。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';

/// 执行 [action]（擦除/注销等），全程显示全屏进度；完成后直接回到根部
/// 初始态（不经过旧页面——旧页面在数据清空后无意义）。
/// [action] 抛错：显示失败+重试（不半途退回旧界面）。
Future<void> runWipeWithProgress(
  BuildContext context, {
  required Future<void> Function(ProviderContainer c) action,
}) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => WipeProgressPage(action: action),
    ),
  );
}

class WipeProgressPage extends ConsumerStatefulWidget {
  const WipeProgressPage({super.key, required this.action});

  final Future<void> Function(ProviderContainer c) action;

  @override
  ConsumerState<WipeProgressPage> createState() => _WipeProgressPageState();
}

class _WipeProgressPageState extends ConsumerState<WipeProgressPage> {
  String? _error;
  var _running = true;

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    setState(() {
      _running = true;
      _error = null;
    });
    try {
      final c = ProviderScope.containerOf(context, listen: false);
      await widget.action(c);
      if (!mounted) return;
      // 回到根：擦除完成=全新未登录态（旧路由栈不再有意义）
      Navigator.of(context).popUntil((r) => r.isFirst);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _running = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PopScope(
      canPop: false, // 擦除期间禁止返回
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(sectionPadding()),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_running) ...[
                  const CircularProgressIndicator(strokeWidth: 3),
                  SizedBox(height: blockGap()),
                  Text(l10n.wipeInProgress, style: textBody(context)),
                ] else ...[
                  Icon(Icons.error_outline,
                      size: 40, color: context.tokens.dangerBright),
                  SizedBox(height: blockGap()),
                  Text(l10n.wipeFailed(_error ?? '?'),
                      style: textBody(context),
                      textAlign: TextAlign.center),
                  SizedBox(height: blockGap()),
                  FilledButton(
                    onPressed: _run,
                    child: Text(l10n.retry),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
