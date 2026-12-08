/// 自动锁定设置区（七轮：账户组页内——安全语义归账户）。总开关（关=收起
/// 子项）/切后台锁/锁屏锁/闲置单选（永不/3/5/10/自定义分钟）。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import 'auto_lock_providers.dart';
import '../ledger/providers.dart' show dbProvider;
import '../../core/ui.dart'
    show ManageGroupCard, ObscureField, showAppSnackBar, reqMark,
    showFormSheet, FormSheet, FormCloseGuard, confirmDialog;
import 'sync_providers.dart';
import '../../core/crypto/biometric_unlock.dart';

class AutoLockSection extends ConsumerWidget {
  const AutoLockSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final enabled = ref.watch(autoLockEnabledProvider).valueOrNull ?? true;
    final onPause = ref.watch(autoLockOnPauseProvider).valueOrNull ?? true;
    final onSystemLock =
        ref.watch(autoLockOnSystemLockProvider).valueOrNull ?? true;
    final idleMin = ref.watch(autoLockIdleMinutesProvider).valueOrNull ?? 5;
    final custom = ![0, 3, 5, 10].contains(idleMin);

    // UI 重构二期批1 收尾（2026-10-17）：ManageSectionHeader 收敛为
    // ManageGroupCard 卡头；块间距 top tightGap 由本区自带
    return Padding(
      padding: EdgeInsets.only(top: tightGap()),
      child: ManageGroupCard(
        title: l10n.autoLockTitle,
        children: [
          Padding(
            padding: EdgeInsets.all(tightGap() + 2),
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.autoLockEnable, style: textBody(context)),
                  value: enabled,
                  onChanged: (v) => setAutoLockConfig(
                    ref,
                    'auto_lock_enabled',
                    v ? '1' : '0',
                  ),
                ),
                if (enabled) ...[
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.autoLockOnPause, style: textBody(context)),
                    value: onPause,
                    onChanged: (v) => setAutoLockConfig(
                      ref,
                      'auto_lock_on_pause',
                      v ? '1' : '0',
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      l10n.autoLockOnSystemLock,
                      style: textBody(context),
                    ),
                    value: onSystemLock,
                    onChanged: (v) => setAutoLockConfig(
                      ref,
                      'auto_lock_on_system_lock',
                      v ? '1' : '0',
                    ),
                  ),
                  SizedBox(height: formGap()),
                  Text(l10n.autoLockIdleLabel, style: textCaption(context)),
                  SizedBox(height: fineGap()),
                  Wrap(
                    spacing: formGap(),
                    runSpacing: fineGap(),
                    children: [
                      for (final m in const [0, 3, 5, 10])
                        ChoiceChip(
                          label: Text(
                            m == 0
                                ? l10n.autoLockIdleNever
                                : l10n.autoLockIdleMinutes('$m'),
                          ),
                          selected: !custom && idleMin == m,
                          onSelected: (_) => setAutoLockConfig(
                            ref,
                            'auto_lock_idle_minutes',
                            '$m',
                          ),
                        ),
                      ChoiceChip(
                        label: Text(l10n.autoLockIdleCustom),
                        selected: custom,
                        onSelected: (_) => setAutoLockConfig(
                          ref,
                          'auto_lock_idle_minutes',
                          '15',
                        ),
                      ),
                    ],
                  ),
                  if (custom)
                    Padding(
                      padding: EdgeInsets.only(top: fineGap()),
                      child: SizedBox(
                        width: autoLockCustomFieldWidth(),
                        child: TextField(
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            isDense: true,
                            suffixText: l10n.autoLockIdleMinUnit,
                            border: const OutlineInputBorder(),
                          ),
                          onSubmitted: (v) {
                            final n = int.tryParse(v.trim());
                            if (n != null && n > 0 && n <= 24 * 60) {
                              setAutoLockConfig(
                                ref,
                                'auto_lock_idle_minutes',
                                '$n',
                              );
                            }
                          },
                        ),
                      ),
                    ),
                  SizedBox(height: formGap()),
                ],
                // 十一轮：生物识别快速解锁（指纹/FaceID——默认关，选择权在用户）
                _biometric(context, ref),
                // 2026-12-07 负责人 IA 批：允许截屏移「隐私防线」区
                //（自动锁定=锁时行为；截屏=隐私防线语义——分组错位实锚）
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _biometric(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final enabled = ref.watch(biometricUnlockOnProvider).valueOrNull ?? false;
    // 2026-12-05 负责人拍板联动：自动锁定总开关关=永不锁定（DEK 缓存常在、
    // 冷启动自动恢复）→ 解锁永远不会出现 → 生物识别快速解锁无意义——
    // 置灰不可设（副文案说明原因，防用户困惑「设置了怎么没反应」）
    final lockPossible =
        ref.watch(autoLockEnabledProvider).valueOrNull ?? true;
    return FutureBuilder<bool>(
      future: BiometricUnlock.supported(),
      builder: (context, snap) {
        if (snap.data != true) return const SizedBox.shrink();
        return SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.bioUnlockTitle, style: textBody(context)),
          subtitle: Text(
              lockPossible ? l10n.bioUnlockSub : l10n.bioUnlockNoLockHint,
              style: textCaption(context)),
          value: enabled,
          onChanged: lockPossible ? (v) => _toggleBio(context, ref, v) : null,
        );
      },
    );
  }

  Future<void> _toggleBio(BuildContext context, WidgetRef ref, bool v) async {
    final l10n = AppLocalizations.of(context)!;
    if (!v) {
      await BiometricUnlock.disable();
      await ref.read(dbProvider).setMeta('biometric_unlock', '0');
      ref.invalidate(biometricUnlockOnProvider);
      return;
    }
    final passCtl = TextEditingController();
    // 2026-10-20 实锚：AlertDialog 在窄屏+键盘态下把口令框/动作钮裁掉
    // （用户看到空弹窗+半截按钮）——表单统一走 FormSheet（滚动+键盘避让+
    // 动作区常驻）；取消/确定不再贴边裁切。
    //（2026-11-12 全屏铺开批⑧：生物解锁确认表单全屏——单口令框，
    //  dirty=口令非空）
    final guard = FormCloseGuard();
    guard.bind(() async => passCtl.text.isEmpty
        ? true
        : await _confirmDiscard(context));
    final ok = await showFormSheet<bool>(
      context: context,
      fullscreen: true,
      fullscreenTitle: l10n.bioUnlockEnableTitle,
      onWillClose: guard.intercept,
      builder: (dctx) => FormSheet(
        title: null,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dctx, true),
            child: Text(l10n.confirm),
          ),
        ],
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.bioUnlockEnableBody, style: textCaption(dctx)),
            SizedBox(height: formGap()),
            ObscureField(
              controller: passCtl,
              label: reqMark(l10n.accFieldMasterPass),
            ),
          ],
        ),
      ),
    );
    passCtl.dispose();
    if (ok != true || !context.mounted) return;
    try {
      await ref.read(masterKeyProvider).unlock(passCtl.text);
    } catch (_) {
      if (context.mounted) {
        showAppSnackBar(
          context,
          message: l10n.accDeleteWrongPass,
          isError: true,
        );
      }
      return;
    }
    // v2（十三轮性能批）：存 DEK 而非主口令——解锁零 KDF（vault 快捷路径
    // 不承担离线暴力破解防御成本）+ 泄漏面收缩（主口令不驻留 vault）+
    // 改口令不失效（DEK 不随口令变化）。unlock 刚成功，currentDek 必在。
    final dek = ref.read(masterKeyProvider).currentDek;
    if (dek == null) return;
    final bioOk = await BiometricUnlock.enableDek(
      dek,
      reason: l10n.bioUnlockAuthReason,
    );
    if (!bioOk) return;
    await ref.read(dbProvider).setMeta('biometric_unlock', '1');
    ref.invalidate(biometricUnlockOnProvider);
    if (!context.mounted) return;
    showAppSnackBar(context, message: l10n.bioUnlockOn);
  }
}

/// 全屏壳弃改确认（2026-11-12 铺开批⑧——auto_lock 局部用）。
Future<bool> _confirmDiscard(BuildContext context) async {
  final l10n = AppLocalizations.of(context)!;
  return confirmDialog(
    context,
    message: l10n.formDiscardChangesHint,
    confirmLabel: l10n.formDiscardChangesConfirm,
    confirmColor: Theme.of(context).colorScheme.error,
  );
}
