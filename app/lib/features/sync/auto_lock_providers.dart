/// 自动锁定（七轮：管理-账户组页设置；引擎挂 home_shell）。
/// 配置 meta KV 五键；默认=总开关开/切后台锁/锁屏锁/闲置 5 分钟。
/// 技术边界：Android 锁屏与切后台生命周期不可靠区分（inactive→pause 同序），
/// onSystemLock 挂 inactive（iOS 锁屏语义）——Android 上近似「离开即锁」，
/// 方向安全（多锁不漏锁）。
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/crypto/biometric_unlock.dart';
import '../../core/crypto/master_key.dart';
import '../ledger/providers.dart' show dbProvider;

Future<String?> _meta(Ref ref, String key) async {
  // meta 变更反应：读写均经 AppDb（drift tableInfo 流）——简化：不订阅
  // 变更流（写入方手动 invalidate），读取一次。
  return ref.watch(dbProvider).getMeta(key);
}

/// 总开关（默认开）
final autoLockEnabledProvider = FutureProvider<bool>(
    (ref) async => await _meta(ref, 'auto_lock_enabled') != '0');

/// 切后台/退出时锁定（默认开）
final autoLockOnPauseProvider = FutureProvider<bool>(
    (ref) async => await _meta(ref, 'auto_lock_on_pause') != '0');

/// 系统锁屏时锁定（默认开；inactive 事件——见文件头技术边界注）
final autoLockOnSystemLockProvider = FutureProvider<bool>(
    (ref) async => await _meta(ref, 'auto_lock_on_system_lock') != '0');

/// 前台闲置锁定分钟数（0=永不；默认 5）
final autoLockIdleMinutesProvider = FutureProvider<int>(
    (ref) async => int.tryParse(await _meta(ref, 'auto_lock_idle_minutes') ?? '') ?? 5);

/// 闲置超时判定（纯函数——引擎与测试共用）
bool idleExceeded(DateTime lastActivity, DateTime now, int minutes) =>
    minutes > 0 && now.difference(lastActivity).inMinutes >= minutes;

/// 写配置（meta+invalidate 全组）
Future<void> setAutoLockConfig(WidgetRef ref, String key, String value) async {
  await ref.read(dbProvider).setMeta(key, value);
  ref.invalidate(autoLockEnabledProvider);
  ref.invalidate(autoLockOnPauseProvider);
  ref.invalidate(autoLockOnSystemLockProvider);
  ref.invalidate(autoLockIdleMinutesProvider);
}

/// 生物识别解锁开关（meta biometric_unlock；默认关——十一轮）
/// 2026-10-21 恢复出厂实锚：旧版本 wipe 未清平台凭据，masterKey 已 notSet
/// 但 meta 仍为 1；此处启动时自愈清理，避免新装/恢复出厂后仍显示指纹开启。
final biometricUnlockOnProvider = FutureProvider.autoDispose<bool>((ref) async {
  final db = ref.watch(dbProvider);
  final on = await db.getMeta('biometric_unlock') == '1';
  if (!on) return false;
  if (await db.masterKey.status() == MasterKeyStatus.notSet) {
    try {
      await BiometricUnlock.disable();
    } catch (_) {}
    await db.setMeta('biometric_unlock', null);
    return false;
  }
  return true;
});

/// 允许截屏开关（meta allow_screenshot；2026-10-22 批次3，默认 false=
/// FLAG_SECURE 全程挂——项目决策「默认不可截屏，用户可手动放开」）。
/// 仅 Android 原生有意义；设置项显隐由 secureScreenSupported 控制。
final allowScreenshotProvider = FutureProvider.autoDispose<bool>((ref) async {
  return await ref.watch(dbProvider).getMeta('allow_screenshot') == '1';
});

/// 擦除完成事件（2026-10-28）：任何本地擦除路径（远程吊销/恢复出厂/
/// 退出登录/注销）在 wipeToFresh 末尾自增——壳层监听后复位锁门等
/// 跨模块 UI 状态（appLockStateProvider 在 home_shell，sync 层不可直接
/// import=循环依赖；事件总线绕开）。
final wipeTickProvider = StateProvider<int>((ref) => 0);
