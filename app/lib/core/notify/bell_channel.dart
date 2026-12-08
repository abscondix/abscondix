/// 提醒铃声通道（2026-09-10 MIUI 渠道声劫持治本）：
/// 自有 alarmClock 闹钟到点 → 原生前台服务 USAGE_ALARM 流直接播放打包铃声
/// （走闹钟流，绕开 MIUI 对第三方 app 渠道声的路由/静默——渠道声全方案实锚不响）。
///
/// 与 flutter_local_notifications 平行：通知（视觉+振动）归插件，铃声归本通道；
/// [SystemNotifyService.schedule/cancel] 内透明同步（同 id 同时刻），各域零改动。
/// 开关自管（meta `bell_enabled`，默认开）——渠道声不可变做不了开关，自有闹钟可以。
/// VM/web 平台守卫 no-op；任何失败静默降级（通知视觉/振动不受影响）。
library;

import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show MethodChannel;

import '../../l10n/app_localizations.dart';

class BellChannel {
  static const _ch = MethodChannel('abscondix/bell');

  static bool get _usable => !kIsWeb && Platform.isAndroid;

  /// 挂铃声闹钟（与通知同 id 同时刻；at=本地墙上时刻，epoch 承载绝对时刻）。
  static Future<void> schedule(int id, DateTime localWhen) async {
    if (!_usable) return;
    try {
      await _ch.invokeMethod('schedule', {
        'id': id,
        'at': localWhen.toUtc().millisecondsSinceEpoch,
      });
    } catch (_) {/* 降级：通知视觉/振动仍有效 */}
  }

  static Future<void> cancel(int id) async {
    if (!_usable) return;
    try {
      await _ch.invokeMethod('cancel', {'id': id});
    } catch (_) {}
  }

  /// 全清（开关切关时调用——已挂闹钟立即失效）。
  static Future<void> cancelAll() async {
    if (!_usable) return;
    try {
      await _ch.invokeMethod('cancelAll');
    } catch (_) {}
  }

  /// 停止当前响铃（点通知/打开应用时调用）。
  static Future<void> stop() async {
    if (!_usable) return;
    try {
      await _ch.invokeMethod('stop');
    } catch (_) {}
  }

  /// 设置铃声音色（2026-09-11）：写原生 prefs（真源——触发时 Flutter 可不在场）。
  static Future<void> setStyle(String rawName) async {
    if (!_usable) return;
    try {
      await _ch.invokeMethod('setStyle', {'name': rawName});
    } catch (_) {}
  }

  /// 试听（前台播 2.5s 自停）。VM/web no-op。
  static Future<void> preview(String rawName) async {
    if (!_usable) return;
    try {
      await _ch.invokeMethod('preview', {'name': rawName});
    } catch (_) {}
  }
}

/// 铃声音色目录（raw 资源名 → l10n 键；顺序=选择列表顺序）。
/// 新增音色：res/raw 放 wav + 此处注册 + l10n 加显示名。
///（l10n getter 非常量——final 列表，顶层单例语义等价）
final bellStyles = <(String, String Function(AppLocalizations))>[
  ('bell_marimba', (l) => l.bellStyleMarimba),
  ('bell_alarm', (l) => l.bellStyleAlarm),
  ('bell_marimba_ascending', (l) => l.bellStyleAscending),
  ('bell_marimba_bouncy', (l) => l.bellStyleBouncy),
  ('bell_marimba_kalimba_duet', (l) => l.bellStyleDuet),
  ('bell_kalimba_lullaby', (l) => l.bellStyleLullaby),
];

/// 默认音色（项目决策 2026-09-11：马林巴）。
const kDefaultBellStyle = 'bell_marimba';
