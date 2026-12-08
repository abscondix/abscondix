/// 远程擦除链路（2026-10-27）：同步收到 SESSION_REVOKED → onSessionRevoked
/// 回调（本地清空）执行 + 状态提示。普通失败绝不清数据（401 等语义隔离）。
library;

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/sync/sync_client.dart' show SyncOutcome;
import 'package:abscondix/features/sync/sync_service.dart' show SyncService;
import 'package:abscondix/features/sync/sync_providers.dart' show SyncNotifier;

class _FakeSyncService implements SyncService {
  _FakeSyncService(this._outcome);

  final SyncOutcome _outcome;

  @override
  Future<SyncOutcome> syncNow() async => _outcome;
}

void main() {
  test('sessionRevoked → 清空回调执行，状态=sessionRevoked', () async {
    final db = AppDb.test(NativeDatabase.memory());
    addTearDown(db.close);
    var wiped = 0;
    final n = SyncNotifier(
      _FakeSyncService(
          const SyncOutcome(state: 'sessionRevoked', error: '设备已被吊销')),
      db,
      onSessionRevoked: () async => wiped++,
    );
    await Future<void>.delayed(const Duration(milliseconds: 10)); // _restore
    await n.sync(silent: true);
    expect(wiped, 1, reason: '吊销=本地清空必须执行');
    expect(n.state.messageCode, 'sessionRevoked');
    n.dispose();
  });

  test('普通失败（failed）→ 不清空（用户数据只有吊销才动）', () async {
    final db = AppDb.test(NativeDatabase.memory());
    addTearDown(db.close);
    var wiped = 0;
    final n = SyncNotifier(
      _FakeSyncService(
          const SyncOutcome(state: 'failed', error: '网络错误')),
      db,
      onSessionRevoked: () async => wiped++,
    );
    await Future<void>.delayed(const Duration(milliseconds: 10)); // _restore
    await n.sync(silent: true);
    expect(wiped, 0, reason: '普通失败绝不清数据');
    expect(n.state.messageCode, 'fail');
    n.dispose();
  });

  test('locked（自动锁/冷启动）→ 正常状态，不擦除', () async {
    final db = AppDb.test(NativeDatabase.memory());
    addTearDown(db.close);
    var wiped = 0;
    final n = SyncNotifier(
      _FakeSyncService(
          const SyncOutcome(state: 'locked', error: '已锁定')),
      db,
      onSessionRevoked: () async => wiped++,
    );
    await Future<void>.delayed(const Duration(milliseconds: 10));
    await n.sync(silent: true);
    expect(wiped, 0, reason: '锁定态绝不擦除');
    expect(n.state.messageCode, 'locked');
    n.dispose();
  });
}
