import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:abscondix/data/app_db.dart';

/// H2 行存回归：白名单列是权威源——touchDeleted（只改列不改 payload）后，
/// 读取（含缓存路径）必须看到列上的 deleted/updated_at 真值。
void main() {
  test('touchDeleted 后 byUuid/scan 均以列为准（payload 不回写）', () async {
    final db = AppDb.test(NativeDatabase.memory());
    final now = DateTime.now().toUtc().toIso8601String();
    await db.rs.put('items', {
      'uuid': 'u1', 'owner_id': 'me', 'created_at': now, 'updated_at': now,
      'deleted': false, 'kind': 'physical', 'name': 'x', 'category_uuid': 'c',
    });
    // 预热缓存（首次读 → 缓存 payload 的 deleted=false）
    expect((await db.rs.byUuid('items', 'u1'))?['deleted'], false);
    await db.rs.touchDeleted('items', 'u1', true, now);
    expect((await db.rs.byUuid('items', 'u1'))?['deleted'], true, reason: '缓存路径以列为准');
    expect((await db.rs.scan('items')).single['deleted'], true, reason: 'scan 以列为准');
    // touchDeleted 手动同步缓存 + put 失效缓存，混合序列后再读
    await db.rs.touchDeleted('items', 'u1', false, now);
    await db.rs.put('items', {
      'uuid': 'u1', 'owner_id': 'me', 'created_at': now, 'updated_at': now,
      'deleted': true, 'kind': 'physical', 'name': 'x2', 'category_uuid': 'c',
    });
    final j = await db.rs.byUuid('items', 'u1');
    expect(j?['name'], 'x2', reason: 'put 后缓存失效重读');
    expect(j?['deleted'], true);
    await db.close();
  });
}
