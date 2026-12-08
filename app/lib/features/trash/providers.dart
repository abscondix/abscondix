import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/app_db.dart';
import '../../data/trash_dao.dart';
import '../ledger/providers.dart' show dbProvider;
import '../../core/diag_log.dart' show diagLog;

final trashDaoProvider =
    Provider<TrashDao>((ref) => ref.watch(dbProvider).trashDao);

/// 回收站全量软删记录（十一域聚合，按删除时间新→旧）。
/// autoDispose（CR-B2-004）：离开回收站页即退订，不再后台常驻全表扫描。
final trashProvider = StreamProvider.autoDispose<List<TrashEntry>>(
    (ref) => ref.watch(trashDaoProvider).watchTrash());

/// 回收站条数（管理页入口专用，CR-B2-004）：轻量 COUNT 流（不读 payload、
/// 不解密）；autoDispose——离开管理页即退订。
final trashCountProvider = StreamProvider.autoDispose<int>(
    (ref) => ref.watch(trashDaoProvider).watchDeletedCount());

/// 冲突历史（Q1 质量债，schema v11）：LWW 覆盖前败者留档，新→旧。
/// watch 驱动：找回/清理后列表自动刷新。
final conflictsProvider = StreamProvider<List<ConflictSnapshotRow>>((ref) {
  final dao = ref.watch(trashDaoProvider);
  // 打开即惰性清理（30 天过期件随订阅清走，无需全局定时器）
  // 审查 CR-B9-010：fire-and-forget 补 catch——DB 异常不得成未处理异步错误
  dao.purgeExpiredConflicts().catchError((Object e) {
    diagLog.w('trash', '冲突快照清理失败: $e');
    return 0; // purge 返回清理条数；异常路径补位值
  });
  return dao.watchConflicts();
});

/// 冲突快照条数（十三轮收敛批，数据组页入口专用）：轻量 COUNT 流
/// （照 trashCountProvider 纪律）；autoDispose——离开管理页即退订。
final conflictsCountProvider = StreamProvider.autoDispose<int>(
    (ref) => ref.watch(trashDaoProvider).watchConflictsCount());
