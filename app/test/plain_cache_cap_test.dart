/// CR-A4-008 回归：RowStore 明文 payload 缓存分表上限（FIFO 淘汰）——
/// 淘汰只是重新解析，读取语义不得受影响。
library;

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/row_store.dart';

void main() {
  test('分表上限：超限 FIFO 淘汰最旧；被淘汰行读取仍正确（重新解析）', () async {
    final db = AppDb.test(NativeDatabase.memory());
    addTearDown(db.close);
    final cap = RowStore.kPlainCacheMaxPerTable;
    final now = DateTime.now().toUtc().toIso8601String();
    for (var i = 0; i < cap + 10; i++) {
      await db.rs.put('items', {
        'uuid': 'i-$i', 'owner_id': 'me', 'created_at': now,
        'updated_at': now, 'deleted': false, 'name': 'n$i', 'kind': 'physical',
      });
      await db.rs.byUuid('items', 'i-$i'); // 填充缓存
    }
    expect(db.rs.plainCacheRowsIn('items'), cap, reason: '缓存有条数上限');
    // 最旧条目已被淘汰：读取必须仍正确（缓存淘汰 ≠ 数据丢失）
    expect((await db.rs.byUuid('items', 'i-0'))?['name'], 'n0');
    // 最新条目在缓存内
    expect((await db.rs.byUuid('items', 'i-${cap + 9}'))?['name'], 'n${cap + 9}');
  });
}
