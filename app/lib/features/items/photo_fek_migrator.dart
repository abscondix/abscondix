/// 旧照片 FEK 迁移器（待办池清账，2026-09-08；顺序纪律修订 2026-10-04）：
/// E2EE 启用前拍的明文照片（photo_meta.fek=null、文件明文落盘）→
/// 密钥可用后统一转密文（FEK 包裹 + 内容信封 + 哈希改名 + 删明文文件）。
///
/// 幂等与触发：
/// - meta `photo_fek_migrated`='1' 跳过（每设备一次——此后新照片落盘即密文）；
/// - DEK 不可用=不置 flag（下次密钥事件/启动重试）；
/// - 触发点：E2EE enable/adopt/resume 成功后 + App 启动（HomeShell，覆盖便捷模式冷启动）。
/// 同语义：行 updated_at 保持不变（照片文件本就不同步，不制造同步 churn）。
/// 文件缺失的 meta 保留原样（photo_meta 是唯一事实源，不臆造）。
///
/// 顺序纪律（审查 CR-A1b-001，2026-10-04）：
/// - **先落新 meta（含新 FEK），后删明文**——任一步中断都不得出现
///   “meta 指向已删文件”的不可逆丢图；保存/写 meta 失败时清理新密文副本、
///   保持原状可重试；
/// - 明文删除失败（best-effort）登记 `photo_fek_residue` 清单，后续轮次
///   （启动/密钥事件）持续重试，直至零明文达成；
/// - 崩溃窗口：删除前先把待删文件写入残留清单（先记后删），崩溃后下轮清理。
library;

import 'dart:convert';


import '../../data/app_db.dart';
import 'photo_store.dart';
import '../../core/diag_log.dart' show diagLog;

const kMetaPhotosFekMigrated = 'photo_fek_migrated';
const kMetaPhotosFekResidue = 'photo_fek_residue';

/// 照片 meta 所在路由
const _photoTables = photoMetaTables;

/// 返回本次迁移的文件数（0=无需迁移/密钥不可用/已迁移过）
Future<int> maybeMigratePhotosToFek(AppDb db, ItemPhotoStore store) async {
  final cipher = await db.rs.cipherOrNull();
  if (cipher == null) return 0; // 密钥不可用：不置 flag，下次再试

  // 残留清理（上次删除失败的明文文件；无残留时零成本）
  await _cleanupResidues(db, store);

  if (await db.getMeta(kMetaPhotosFekMigrated) == '1') return 0;

  var migrated = 0;
  for (final table in _photoTables) {
    final rows = await db.rs.scan(table);
    for (final j in rows) {
      final photos = parsePhotoMeta(j['photo_meta'] as String?);
      if (photos.isEmpty || photos.every((p) => p.fek != null)) continue;
      final out = <ItemPhotoMetaEntry>[];
      final oldFiles = <String>[];
      final savedFiles = <String>[];
      var changed = false;
      try {
        for (final p in photos) {
          if (p.fek != null) {
            out.add(p);
            continue;
          }
          final bytes = await store.read(p.file); // 明文读（无 fek）
          if (bytes == null) {
            out.add(p); // 文件缺失：meta 保留
            continue;
          }
          // DEK 可用 → save 走 FEK 密文分支（哈希命名+信封）
          final saved = await store.save(bytes, ext: 'jpg');
          savedFiles.add(saved.file);
          oldFiles.add(p.file);
          out.add(ItemPhotoMetaEntry(file: saved.file, fek: saved.fek, note: p.note));
          changed = true;
          migrated++;
        }
        if (changed) {
          // ① 先落 meta：此后旧明文已无 meta 引用（删除只是回收空间/去明文）
          await db.rs.put(table, {...j, 'photo_meta': encodePhotoMeta(out)});
        }
      } catch (_) {
        // meta 未落 → 清掉本轮新存的密文副本，保持原状可重试（不丢照片）
        for (final f in savedFiles) {
          await store.delete(f);
        }
        rethrow;
      }
      // ② 后删明文：先登记残留清单（防崩溃窗口），再逐个删并收缩
      if (changed) {
        await _deleteTracked(db, store, oldFiles);
      }
    }
  }
  await db.setMeta(kMetaPhotosFekMigrated, '1');
  return migrated;
}

/// 先登记后删除：删除失败的文件留在清单里，后续轮次继续清。
Future<void> _deleteTracked(
    AppDb db, ItemPhotoStore store, List<String> files) async {
  final pending = {...await _loadResidue(db), ...files}.toList();
  await _saveResidue(db, pending);
  final remain = <String>[];
  for (final f in pending) {
    await store.delete(f);
    if (await store.exists(f)) remain.add(f);
  }
  await _saveResidue(db, remain);
  if (remain.isNotEmpty) {
    diagLog.w('photo', 'FEK 迁移明文残留待清理：${remain.length} 个（下轮重试）');
  }
}

Future<void> _cleanupResidues(AppDb db, ItemPhotoStore store) async {
  final files = await _loadResidue(db);
  if (files.isEmpty) return;
  final remain = <String>[];
  for (final f in files) {
    await store.delete(f);
    if (await store.exists(f)) remain.add(f);
  }
  await _saveResidue(db, remain);
}

Future<List<String>> _loadResidue(AppDb db) async {
  final raw = await db.getMeta(kMetaPhotosFekResidue);
  if (raw == null || raw.isEmpty) return const [];
  try {
    return (jsonDecode(raw) as List).cast<String>();
  } catch (_) {
    return const [];
  }
}

Future<void> _saveResidue(AppDb db, List<String> files) =>
    db.setMeta(kMetaPhotosFekResidue, files.isEmpty ? null : jsonEncode(files));
