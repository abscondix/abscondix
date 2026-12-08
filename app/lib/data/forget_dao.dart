import 'package:drift/drift.dart';

import '../core/time.dart';
import '../core/uuid.dart';
import 'app_db.dart';
import 'tables.dart';

part 'forget_dao.g.dart';

/// 健忘事务 DAO（v1.3 N1，2026-10-05）：仅本机速记域——无软删/无同步/
/// 无共享，到期与了结一律**物理删**（即焚语义，spec-forget-notes.md）。
/// 时间串统一 [toUtcIso] 同源生成（毫秒精度 UTC ISO，字典序=时间序）。
@DriftAccessor(tables: [ForgetNotes])
class ForgetDao extends DatabaseAccessor<AppDb> with _$ForgetDaoMixin {
  ForgetDao(super.attachedDatabase);

  /// 有效速记（到期升序——最先焚的排最前）。
  /// 入口先做一次到期清扫（调用方免记；即焚语义下过期行不该可见）。
  Future<List<ForgetNoteRow>> listActive() async {
    await purgeExpired();
    final q = select(forgetNotes)
      ..orderBy([(t) => OrderingTerm.asc(t.expiresAt)]);
    return q.get();
  }

  Future<ForgetNoteRow?> byUuid(String uuid) =>
      (select(forgetNotes)..where((t) => t.uuid.equals(uuid)))
          .getSingleOrNull();

  /// 新增速记（返回 uuid）；direction ∈ none/out/in（UI 层选项约束）。
  Future<String> add({
    required String content,
    int? amount,
    String direction = 'none',
    required DateTime expiresAt,
  }) async {
    final id = newUuid();
    final now = nowUtcIso();
    await into(forgetNotes).insert(ForgetNotesCompanion.insert(
      uuid: id,
      content: content,
      amount: Value(amount),
      direction: Value(direction),
      expiresAt: toUtcIso(expiresAt),
      createdAt: now,
      updatedAt: now,
    ));
    return id;
  }

  /// 了结/删除单条（物理删，立即生效）。
  Future<void> remove(String uuid) async {
    await (delete(forgetNotes)..where((t) => t.uuid.equals(uuid))).go();
  }

  /// 到期清扫：物理删 `expiresAt <= now` 的行（边界=到期即删），返回删除数。
  Future<int> purgeExpired([String? nowIso]) async {
    final now = nowIso ?? nowUtcIso();
    return (delete(forgetNotes)
          ..where((t) => t.expiresAt.isSmallerOrEqualValue(now)))
        .go();
  }

  /// 清空（「清空本机数据」流用——本域是用户数据，必须随清空走）。
  Future<void> wipeAll() async {
    await delete(forgetNotes).go();
  }
}
