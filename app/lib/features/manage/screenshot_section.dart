/// 允许截屏独立卡（2026-12-07 负责人 IA 批②修订：原埋「自动锁定」栏
/// →移「隐私防线」区→**独立卡**——负责人实锚「埋防线里太易被忽视」）。
///
/// 默认关=FLAG_SECURE 全程挂（防偷拍泄露）；开启后本应用内容可被截取
/// （保险库明文期间仍强制屏蔽——vault 峰值保护不随本开关放开）；
/// 仅 Android 原生显示——iOS 无系统级截屏禁止 API。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/secure_screen.dart'
    show allowScreenCaptureNotifier, secureScreenSupported, setSecureScreen;
import '../../core/config.dart' show tightGap;
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../l10n/app_localizations.dart';
import '../ledger/providers.dart' show dbProvider;
import '../sync/auto_lock_providers.dart' show allowScreenshotProvider;

/// 允许截屏卡（安全与行为组内独立卡——AutoLockSection 与 PrivacySection 之间）
class ScreenshotSection extends ConsumerWidget {
  const ScreenshotSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!secureScreenSupported) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final allow = ref.watch(allowScreenshotProvider).valueOrNull ?? false;
    return Padding(
      padding: EdgeInsets.only(top: tightGap()),
      child: ManageGroupCard(
        showHeader: false,
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.screenshotAllowTitle, style: textBody(context)),
            subtitle: Text(l10n.screenshotAllowSub, style: textCaption(context)),
            value: allow,
            onChanged: (v) async {
              await ref.read(dbProvider).setMeta('allow_screenshot', v ? '1' : '0');
              allowScreenCaptureNotifier.value = v; // iOS 录屏遮蔽同开关联动
              await setSecureScreen(!v);
              ref.invalidate(allowScreenshotProvider);
            },
          ),
        ],
      ),
    );
  }
}
