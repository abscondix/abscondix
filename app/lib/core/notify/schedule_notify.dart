/// 系统级日程提醒（v1.2 P3 小切片）：flutter_local_notifications 全链路。
///
/// - Android 13+ POST_NOTIFICATIONS 运行时请求（保存带提醒的日程时）
/// - Android 12+ 精确调度需 SCHEDULE_EXACT_ALARM（14 起默认拒绝）：保存现场
///   主动申请；不可用降级不精确（审查 CR-B7-005）
/// - zonedSchedule（本地时区）；id=uuid 稳定映射（编辑/删除时取消重排）
/// - 平台 channel 不可 VM 测试——[NotifyService] 抽象接口，UI 联动层注入，
///   DAO/计算层可测（触发时刻推导独立函数）
library;

import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'bell_channel.dart';
import '../brand.dart';

abstract class NotifyService {
  Future<void> initialize();
  Future<bool> requestPermission();
  Future<void> schedule(int id, String title, String body, DateTime localWhen,
      {String? bellHint});
  Future<void> cancel(int id);
  Future<void> showNow(int id, String title, String body);
}

class SystemNotifyService implements NotifyService {
  /// 铃声门（2026-09-10）：true=同时挂原生 USAGE_ALARM 铃声闹钟（MIUI 渠道声
  /// 劫持治本）。null/False=只挂通知。开关持久化在 meta `bell_enabled`，
  /// 装配处注入（UI 切换即生效于后续调度）。
  final Future<bool> Function()? bellGate;
  SystemNotifyService({this.bellGate});
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _tzReady = false;

  // v5（2026-09-08 收兵）：铃声记待办（MIUI 上渠道声全方案不响——settings URI/
  // 自带资源/alarm usage 均试过；振动+视觉正常）。渠道不带 sound 引用（v4 渠道
  // sound 指向已删除的资源文件=悬空，必须换 id 重建）。
  static const _legacyChannels = [
    'abscondix_schedule',
    'abscondix_schedule_v2',
    'abscondix_schedule_v3',
    'abscondix_schedule_v4',
  ];
  // static final（非 const）：channelDescription 经品牌形态函数拼接
  // （brand.dart 单点——品牌形态规则 brand.md §一·五）
  static final _channel = AndroidNotificationDetails(
    'abscondix_schedule_v5',
    '日程提醒',
    channelDescription: '${brandName(BrandUse.display)}日程/待办的到期提醒',
    importance: Importance.high,
    priority: Priority.max,
    audioAttributesUsage: AudioAttributesUsage.alarm,
    enableVibration: true,
  );

  /// 立即测试通知（排障入口：区分"渠道被压"与"调度路径丢声"）
  @override
  Future<void> showNow(int id, String title, String body) async {
    await _plugin.show(id, title, body, NotificationDetails(android: _channel));
  }

  @override
  Future<void> initialize() async {
    if (!_tzReady) {
      tzdata.initializeTimeZones();
      _tzReady = true;
    }
    await _plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@drawable/ic_notification'),
        // 2026-12-08 iOS 修复（白屏日实锚）：缺 iOS 设置=插件初始化直接抛
        // 「iOS settings must be set」→ 日程通知在 iOS 全灭。request/
        // schedule 同批补 iOS 分支（铃声/精确调度链仍 Android 专属）。
        iOS: DarwinInitializationSettings(),
      ),
      // 点通知=停止响铃（2026-09-10 铃声通道联动；打开应用由系统默认行为完成）
      onDidReceiveNotificationResponse: (_) => BellChannel.stop(),
    );
    // 旧渠道清理（渠道不可变——历史版本渠道删除防混淆）
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    for (final id in _legacyChannels) {
      await android?.deleteNotificationChannel(id);
    }
  }

  @override
  Future<bool> requestPermission() async {
    final impl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (impl == null) {
      // 2026-12-08 iOS 修复：Android impl 为 null=非 Android 平台——补
      // iOS 权限请求（旧实现直接 return false=iOS 永不弹权限框）。
      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      if (ios == null) return false;
      return await ios.requestPermissions(
              alert: true, badge: true, sound: true) ??
          false;
    }
    final granted = await impl.requestNotificationsPermission() ?? false;
    // 审查 CR-B7-005：alarmClock（精确）在 Android 12+ 需 SCHEDULE_EXACT_ALARM，
    // Android 14 对 target≥33 默认拒绝（旧注释「免权限」不成立——旧实现直接抛
    // exact_alarms_not_permitted，提醒静默丢失）。保存提醒的交互现场主动申请
    // （跳系统设置页，API<31 插件自动 no-op）；申请失败不阻断保存，由 schedule
    // 降级兜底。
    try {
      if (!(await impl.canScheduleExactNotifications() ?? false)) {
        await impl.requestExactAlarmsPermission();
      }
    } catch (_) {/* 通道异常：忽略，调度时按不可用降级 */}
    return granted;
  }

  @override
  Future<void> schedule(int id, String title, String body, DateTime localWhen,
      {String? bellHint}) async {
    // 时区坑（2026-09-07 MIUI 实锚）：DateTime.timeZoneOffset 在部分国产 ROM
    // 探测失败回退 UTC → tz.local 错 → 闹钟差 8 小时。绕开时区名：把本地墙上
    // 时间经系统 tz 换算成绝对时刻，用 UTC 位置承载（物理时刻正确，与 tz.local 无关）。
    final u = localWhen.toUtc();
    final when = tz.TZDateTime.utc(u.year, u.month, u.day, u.hour, u.minute);
    final impl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    var canExact = false;
    try {
      canExact = await impl?.canScheduleExactNotifications() ?? false;
    } catch (_) {/* 非 Android/通道异常：按不精确处理 */}
    // 审查 CR-B7-005：精确（alarmClock，不受 Doze 压制）优先；权限不可用降级
    // inexactAllowWhileIdle——仍会响（时刻可能偏移），避免旧实现直接抛错丢失提醒。
    final mode = scheduleModeFor(canExact);
    // B7-021 尾巴（2026-10-06）：铃声开启时提醒通知展开态带「点按停铃」提示
    // ——MIUI 折叠一切通知 action 按钮（FGS 停止钮同病），正文文字是唯一
    // 稳定可见通道；折叠态仍显示原 body（信息不污染）。
    final bellOn = await bellGate?.call() ?? false; // 上移：通知样式与平行挂铃同源判定
    // 展开态样式变体：插件类不暴露字段 getter——字段与 [_channel] 逐项同值
    // （渠道 id/名/描述/重要性/优先级/闹钟流/振动——两处同改；MIUI 折叠
    // action 按钮实锚见上注，正文文字是唯一稳定可见通道）
    final details = (bellOn && bellHint != null)
        ? NotificationDetails(
            android: AndroidNotificationDetails(
              'abscondix_schedule_v5',
              '日程提醒',
              channelDescription:
                  '${brandName(BrandUse.display)}日程/待办的到期提醒',
              importance: Importance.high,
              priority: Priority.max,
              audioAttributesUsage: AudioAttributesUsage.alarm,
              enableVibration: true,
              styleInformation: BigTextStyleInformation('$body\n$bellHint'),
            ),
          )
        : NotificationDetails(android: _channel);
    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        when,
        details,
        androidScheduleMode: mode,
      );
    } on PlatformException catch (e) {
      // 检查通过后被系统回收的竞态：按插件错误码再降级一次；其余照抛（调用方提示）
      if (e.code == 'exact_alarms_not_permitted' &&
          mode != AndroidScheduleMode.inexactAllowWhileIdle) {
        await _plugin.zonedSchedule(
          id,
          title,
          body,
          when,
          NotificationDetails(android: _channel),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      } else {
        rethrow;
      }
    }
    // 铃声平行挂载（2026-09-10）：同 id 同时刻原生 USAGE_ALARM 直播
    if (bellOn) {
      await BellChannel.schedule(id, localWhen);
    }
  }

  @override
  Future<void> cancel(int id) async {
    await _plugin.cancel(id);
    await BellChannel.cancel(id); // 铃声闹钟随通知同撤（幂等，无条件清）
  }
}

/// 调度模式（审查 CR-B7-005，纯函数可测）：精确权限可用 → alarmClock（系统
/// 闹钟级、不受 Doze 压制）；否则降级 inexactAllowWhileIdle（仍会响，时刻可能
/// 偏移——Android 14 对 target≥33 默认拒绝 SCHEDULE_EXACT_ALARM）。
AndroidScheduleMode scheduleModeFor(bool canExact) => canExact
    ? AndroidScheduleMode.alarmClock
    : AndroidScheduleMode.inexactAllowWhileIdle;

/// uuid → 稳定通知 id（同 uuid 同 id——编辑/删除可取消；碰撞概率 2^-31 忽略）
int notifyIdOf(String uuid) {
  var h = 0;
  for (var i = 0; i < uuid.length; i++) {
    h = (h * 31 + uuid.codeUnitAt(i)) & 0x7fffffff;
  }
  return h;
}

/// 触发时刻推导（可测）：date+time 本地时刻 − remind 分钟；
/// time 空=当天 09:00；距现在不足 30 秒（含已过去）返回 null=不调度
/// （2026-09-07 实锚：1 分钟缓冲把用户"几分钟内测试"场景全拦了且无提示）。
DateTime? triggerAt({required String date, String? time, required int remindMinutes}) {
  final hhmm = time ?? '09:00';
  final when = DateTime.parse('$date $hhmm'.replaceAll(' ', 'T'));
  final t = when.subtract(Duration(minutes: remindMinutes));
  return t.isAfter(DateTime.now().add(const Duration(seconds: 30))) ? t : null;
}
