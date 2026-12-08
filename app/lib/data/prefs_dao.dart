import '../core/time.dart';
import 'row_store.dart';

/// 可同步用户偏好 DAO（2026-09-12 跨端布局同步）：
/// records 路由 `user_prefs`——uuid=key 的 KV 行（owner_id/created_at/updated_at/
/// deleted 信封 + value 业务列），E2EE 门控集（启用=密文随行同步；未启用=纯本地）。
/// 存量同键旧值在 meta（tab_layout 等）——由 PrefsStore 门面首读搬迁（一次性）。
class PrefsDao {
  final RowStore _rs;
  PrefsDao(this._rs);

  static const table = 'user_prefs';

  Future<String?> get(String key) async {
    final j = await _rs.byUuid(table, key);
    return j == null || j['deleted'] == true ? null : j['value'] as String?;
  }

  Future<void> set(String key, String? value) async {
    if (value == null) {
      // 置空=软删（同步语义：删除随行传播）
      final j = await _rs.byUuid(table, key);
      if (j != null) {
        await _rs.put(table, {...j, 'deleted': true, 'updated_at': nowUtcIso()});
      }
      return;
    }
    final now = nowUtcIso();
    final existing = await _rs.byUuid(table, key);
    await _rs.put(table, {
      'uuid': key,
      'owner_id': existing?['owner_id'] ?? 'me',
      'created_at': existing?['created_at'] ?? now,
      'updated_at': now,
      'deleted': false,
      'value': value,
    });
  }

  /// 全量键值（分类中心种类字典等列表场景；deleted 行剔除）
  Future<Map<String, String>> getAll() async {
    final rows = await _rs.scan(table);
    return {
      for (final j in rows)
        if (j['deleted'] != true && j['value'] is String)
          j['uuid'] as String: j['value'] as String,
    };
  }

  /// 偏好域变更流（本地写 + **跨端 pull 合并**都触发 records upsert → watch 事件；
  /// 布局/种类 providers 依赖此流即可实现「手机改布局 web 同步后自动跟随」）
  Stream<void> watchChanges() =>
      _rs.watch(table).map((rows) => rows);
}
