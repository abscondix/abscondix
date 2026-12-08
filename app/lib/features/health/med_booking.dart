/// 用药提醒多日预订（v1.2 P3 切片3）。
///
/// 模型：每个（药 × 日 × 时刻）一个独立系统通知，id=hash(uuid|ymd|hhmm)——
/// 重排=先全撤窗口内历史预订，再按当前活动集预订（zonedSchedule 同 id 覆盖，幂等）。
/// 触发点：App 启动/回前台（HomeShell）+ 用药保存/编辑/删除（弹层）。
/// 平台 channel 不可用（web/桌面）时静默失败——记录不受影响。
library;

import '../../core/config.dart';
import '../../core/notify/schedule_notify.dart' show NotifyService;
import '../../core/time.dart';
import '../../data/app_db.dart';

/// uuid|ymd|hhmm → 稳定通知 id（同键同 id——重排可覆盖；算法同 notifyIdOf）。
/// 审查 CR-B4-001：旧键缺时刻——同药同日多时刻折叠成同一 id，后一时刻会先
/// cancel 覆盖前一时刻，一天只剩最后一个时刻响；时刻必须入键。
int medNotifyIdOf(String uuid, String ymd, String hhmm) {
  final s = '$uuid|$ymd|$hhmm';
  var h = 0;
  for (var i = 0; i < s.length; i++) {
    h = (h * 31 + s.codeUnitAt(i)) & 0x7fffffff;
  }
  return h;
}

/// 预订窗口：today 起含当天共 [medBookingHorizonDays] 天的 ymd 列表。
/// 审查 CR-B4-016：逐日按历法字段推进（ymdPlusDays）——DST 切换日
/// Duration(days:i) 会跳日/重日。
List<String> medWindowDays(String todayYmd) => [
      for (var i = 0; i < medBookingHorizonDays(); i++)
        ymdPlusDays(todayYmd, i),
    ];

/// 窗口内待撤销的通知 id（审查 CR-B4-002，纯函数可测）：取消集合必须覆盖
/// 窗口内**全部用药行**（含已软删/已关提醒/已缩短区间）——旧实现只取消
/// 「当前活动集」，停用/删除/缩短后旧通知最长 7 天照响（锁屏泄露用药信息）。
List<int> medNotifyIdsToCancel(List<Map<String, Object?>> allRows, List<String> days) {
  final out = <int>[];
  for (final j in allRows) {
    final uuid = j['uuid'];
    final raw = j['times'];
    // wire 形态为逗号串（times.join(',')）；兼容已是 List 的调用形态
    final List<String> times = raw is List
        ? raw.whereType<String>().toList()
        : raw is String
            ? raw.split(',').where((t) => t.isNotEmpty).toList()
            : const [];
    if (uuid is! String) continue;
    for (final ymd in days) {
      for (final t in times) {
        out.add(medNotifyIdOf(uuid, ymd, t));
      }
    }
  }
  return out;
}

/// 预订触发时刻（可测）：ymd+HH:mm 本地时刻；距现在不足 [medNotifyLeadSec] 秒
/// （含已过去）返回 null=不订（该时刻已无意义；已订的由取消分支清掉）
DateTime? medTriggerAt(String ymd, String hhmm, DateTime now) {
  // 审查 CR-B4-006：畸形历史行（越界日期/时刻）显式跳过——实测 DateTime.parse
  // 对 2026-02-30/25:99 **静默归一**到错误日期（不抛错），放任即错误时间响铃。
  if (!isValidYmd(ymd) || !isValidHhmm(hhmm)) return null;
  final t = DateTime.parse('${ymd}T$hhmm:00');
  return t.isAfter(now.add(Duration(seconds: medNotifyLeadSec()))) ? t : null;
}

/// 全量重排（App 启动/回前台/用药变更后调用）。
/// 通知正文=用户数据（剂量 · 时刻），无 l10n 前缀——跨语言不变。
Future<void> rebookMedications(AppDb db, NotifyService notify) async {
  try {
    await notify.initialize();
  } catch (_) {
    return; // 平台不支持（web 等）——整簿跳过
  }
  final now = DateTime.now();
  final today = localYmd(now);
  final days = medWindowDays(today);
  // CR-B4-002：先无条件全撤窗口内历史 id（含已删/关提醒/缩短区间的行；
  // cancel 对不存在 id 幂等无害），再按活动集重排——根除旧通知残留。
  for (final id in medNotifyIdsToCancel(
      await db.healthDao.allMedicationRows(), days)) {
    try {
      await notify.cancel(id);
    } catch (_) {/* 单条失败不拖垮整簿 */}
  }
  final meds = await db.healthDao.medicationsToBook(today, days.last);
  for (final m in meds) {
    for (final ymd in days) {
      if (ymd.compareTo(m.startDate) < 0) continue;
      if (m.endDate != null && ymd.compareTo(m.endDate!) > 0) continue;
      for (final t in m.times) {
        final id = medNotifyIdOf(m.uuid, ymd, t);
        try {
          await notify.cancel(id); // 先清旧（时刻已过/已变更的预订）
          final when = medTriggerAt(ymd, t, now);
          if (when != null) {
            final body = [
              if ((m.dosage ?? '').isNotEmpty) m.dosage!,
              t,
            ].join(' · ');
            await notify.schedule(id, m.name, body, when);
          }
        } catch (_) {
          continue; // 单条失败不拖垮整簿
        }
      }
    }
  }
}
