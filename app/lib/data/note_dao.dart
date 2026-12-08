/// 资料速记（2026-10-25 资料域聚合批A1）：**永久备忘**——纯文字条目，
/// records 路由 `notes`（单表红利零迁移；同步/备份随 records 管道自动）。
/// 与「健忘速记」（forget_notes，刻意物理隔离+到期焚毁）语义区分：
/// 本表=想长期保存的备忘录。
library;

import 'package:drift/drift.dart' show DatabaseAccessor, DriftAccessor;

import '../core/time.dart' show nowUtcIso;
import '../core/uuid.dart' show newUuid;
import 'app_db.dart';
import 'row_store.dart';
import 'tables.dart' show Records;

part 'note_dao.g.dart';
/// 速记实体（wire 字段集=同步契约）
class NoteEntry {
  NoteEntry({
    required this.uuid,
    this.ownerId = 'me',
    this.title,
    required this.text,
    required this.createdAt,
    required this.updatedAt,
    this.deleted = false,
  });

  final String uuid;
  final String ownerId;

  /// 可选标题（批A3：备忘录惯例——空=默认标题取正文首行截断）
  final String? title;
  final String text;
  final String createdAt;
  final String updatedAt;
  final bool deleted;

  /// 显示标题（标题空=正文首行截 20 字；正文也空不可能——DAO 校验非空）
  String get displayTitle {
    final t = (title ?? '').trim();
    if (t.isNotEmpty) return t;
    final firstLine = text.trim().split('\n').first;
    return firstLine.length > 20 ? '${firstLine.substring(0, 20)}…' : firstLine;
  }

  static NoteEntry fromWire(Map<String, Object?> j) => NoteEntry(
        uuid: j['uuid'] as String,
        ownerId: j['owner_id'] as String? ?? 'me',
        title: j['title'] as String?,
        text: j['text'] as String? ?? '',
        createdAt: j['created_at'] as String,
        updatedAt: j['updated_at'] as String,
        deleted: j['deleted'] as bool? ?? false,
      );

  Map<String, Object?> toWire() => {
        'uuid': uuid,
        'owner_id': ownerId,
        'title': title,
        'text': text,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'deleted': deleted,
      };
}

/// 速记 DAO（records 路由；软删四件套齐——同步传播删意）
@DriftAccessor(tables: [Records])
class NoteDao extends DatabaseAccessor<AppDb> with _$NoteDaoMixin {
  NoteDao(super.attachedDatabase);

  static const table = 'notes';

  RowStore get _rs => attachedDatabase.rs;

  /// 新增（返回 uuid）；text 必填非空（去首尾空白），title 可选。
  Future<String> insert({required String text, String? title}) async {
    final t = text.trim();
    if (t.isEmpty) {
      throw ArgumentError('速记内容不能为空');
    }
    final now = nowUtcIso();
    final uuid = newUuid();
    await _rs.put(table, {
      'uuid': uuid,
      'owner_id': 'me',
      'title': (title ?? '').trim().isEmpty ? null : title!.trim(),
      'text': t,
      'created_at': now,
      'updated_at': now,
      'deleted': false,
    });
    return uuid;
  }

  /// 全部速记（未删）：新→旧（资料域速记段=最新在上）。
  Stream<List<NoteEntry>> watchAll() {
    return _rs.watch(table).map((rows) {
      final list = rows.map(NoteEntry.fromWire).where((n) => !n.deleted).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  /// 改文（方法名避 DatabaseAccessor.update 基类签名冲突）
  Future<void> updateText(String uuid,
      {required String text, String? title}) async {
    final j = await _rs.byUuid(table, uuid);
    if (j == null) return;
    final t = text.trim();
    if (t.isEmpty) {
      throw ArgumentError('速记内容不能为空');
    }
    await _rs.put(table, {
      ...j,
      'title': (title ?? '').trim().isEmpty ? null : title!.trim(),
      'text': t,
      'updated_at': nowUtcIso(),
    });
  }

  /// 软删（同步传播墓碑）
  Future<void> softDelete(String uuid) async {
    final j = await _rs.byUuid(table, uuid);
    if (j == null) return;
    await _rs.put(table, {
      ...j,
      'deleted': true,
      'updated_at': nowUtcIso(),
    });
  }
}
