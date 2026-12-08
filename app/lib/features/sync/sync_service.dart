import 'e2ee_service.dart';
import 'sync_client.dart';

/// 同步编排（契约 src/oss/docs/api-sync-v1.md §3）。
///
/// **2026-09-14 明文通道清理**：v3 明文同步（/sync 路由 + legacy 七表）已移除。
/// 同步一律走 E2EE 密文管道（e2ee_service，契约 v4）；未启用 E2EE = 同步不可用
/// （返回 `plaintextDisabled`，服务端同口径 403）。生产装配必带 e2ee 服务。
class SyncService {
  SyncService({E2eeSyncService? e2ee})
      // ignore: prefer_initializing_formals
      : _e2ee = e2ee;

  final E2eeSyncService? _e2ee;

  Future<SyncOutcome> syncNow() async {
    final e2ee = _e2ee;
    if (e2ee != null) {
      final outcome = await e2ee.syncNowE2ee();
      if (outcome != null) return outcome;
    }
    return const SyncOutcome(state: 'plaintextDisabled');
  }
}
