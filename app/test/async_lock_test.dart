/// 进程内串行锁（CR-B1-006 组墓碑队列竞态修复原语）：
/// 同一实例临界区严格 FIFO、不交错；异常不阻塞后续。
library;

import 'dart:async';
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/async_lock.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/groups/tombstone_queue.dart';

void main() {
  test('FIFO 串行：临界区不交错', () async {
    final lock = AsyncLock();
    final order = <String>[];
    final gate = Completer<void>();
    final t1 = lock.run(() async {
      order.add('a-in');
      await gate.future;
      order.add('a-out');
    });
    final t2 = lock.run(() async {
      order.add('b-in');
      order.add('b-out');
    });
    await Future<void>.delayed(Duration.zero);
    expect(order, ['a-in'], reason: 'b 必须等待 a 完成（无锁则 b-in 已插入）');
    gate.complete();
    await Future.wait([t1, t2]);
    expect(order, ['a-in', 'a-out', 'b-in', 'b-out']);
  });

  test('异常不阻塞后续任务', () async {
    final lock = AsyncLock();
    await expectLater(
        lock.run<void>(() async => throw StateError('boom')), throwsStateError);
    expect(await lock.run(() async => 42), 42);
  });

  test('CR-B1-006 队列竞态：flush 推送期间 append 的墓碑不丢', () async {
    final db = AppDb.test(NativeDatabase.memory());
    addTearDown(db.close);
    await db.setMeta('q', jsonEncode([1]));
    final gate = Completer<void>();
    // flush：读队列 → 推送（阻塞）→ 清空（旧实现"推送成功整队列 setMeta(null)"）
    final flush = groupTombstoneLock.run(() async {
      final raw = (await db.getMeta('q'))!;
      expect(jsonDecode(raw), [1]);
      await gate.future; // 推送中
      await db.setMeta('q', null);
    });
    // append：读-改-写追加（生产侧 _appendTombstones 同款临界区）
    final append = groupTombstoneLock.run(() async {
      final cur = await db.getMeta('q');
      final list =
          cur == null || cur.isEmpty ? <Object?>[] : jsonDecode(cur) as List;
      list.add(2);
      await db.setMeta('q', jsonEncode(list));
    });
    await Future<void>.delayed(Duration.zero);
    gate.complete();
    await Future.wait([flush, append]);
    expect(jsonDecode((await db.getMeta('q'))!), [2],
        reason: 'append 在 flush 清空后执行——新墓碑保留（读改写交错则丢）');
  });
}
