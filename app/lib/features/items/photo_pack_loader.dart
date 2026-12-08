/// 统一数据包附件装载器（P2b，spec-unified-package §3）。
///
/// 从选定域的行内 photo_meta 提取照片/附件**明文字节**（PhotoService 统一
/// 读取：本地命中零网络、miss 按需云端拉取+解密），组装为
/// [PackFileInput]（sha256=明文内容哈希——files/ 内容寻址与照片管线同构）。
///
/// 契约：任何单件读取失败=跳过不阻断（PhotoService.read null 契约）；
/// 按 sha256 去重（同一张照片挂多行=files/ 单份+索引多条由 packer 记）。
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart' as c;

import '../../core/export/package_packer.dart';
import '../../data/app_db.dart';
import '../import/json_restore.dart' show JsonRestore;
import 'photo_service.dart';
import 'photo_store.dart'
    show ItemPhotoMetaEntry, ItemPhotoStore, encodePhotoMeta, parsePhotoMeta;

/// 域 → 含 photo_meta 的表（与 photoMetaTables 注册表同源口径；album_photos
/// 每行一照片）。
const kPackAttachmentTables = <String, List<String>>{
  'items': ['items'],
  'health': ['health_exams', 'health_visits'],
  'vault': ['vault_entries'],
  'album_photos': ['album_photos'],
};

/// 随包文件全局池表名（P4 指定文件——脱离记录的任意文件；不属任何内容
/// 域，**无条件采集**：应急包与导出完整包都带）。
const kKitFilesTable = 'kit_files';

/// 提取选定域的全部附件（明文字节）。
///
/// [maxTotalBytes] 总量截流（可选——应急包场景服务端单包上限需留余量；
/// 超限停收且 truncated=true，调用方 UI 明示「部分附件未随包」）。
Future<({List<PackFileInput> files, bool truncated})> collectPackAttachments({
  required AppDb db,
  required PhotoService photoService,
  required Set<String> packageDomains,
  int? maxTotalBytes,
}) async {
  final out = <PackFileInput>[];
  final seen = <String>{};
  var total = 0;
  var truncated = false;
  // 随包文件全局池：无条件采集（P4 指定文件——不属任何内容域）
  final tablesToScan = <String, List<String>>{
    for (final d in packageDomains)
      if (kPackAttachmentTables[d] != null) d: kPackAttachmentTables[d]!,
    kKitFilesTable: const [kKitFilesTable],
  };
  for (final t in tablesToScan.values.expand((x) => x)) {
    final rows = await db.rs.scan(t);
    for (final row in rows) {
      if (row['deleted'] == true) continue;
      final metas = parsePhotoMeta(row['photo_meta'] as String?);
      final uuid = row['uuid'] as String?;
      if (uuid == null) continue;
      for (final meta in metas) {
        final bytes =
            await photoService.read(meta, groupId: row['group_id'] as String?);
        if (bytes == null) continue; // miss/失败：跳过不阻断
        final sha = c.sha256.convert(bytes).toString();
        if (seen.contains(sha)) continue; // 内容寻址去重
        if (maxTotalBytes != null && total + bytes.length > maxTotalBytes) {
          truncated = true;
          break;
        }
        seen.add(sha);
        total += bytes.length;
        final ext = sniffExt(bytes, meta.isFile ? meta.note : null);
        out.add(PackFileInput(
          sha256: sha,
          ext: ext,
          bytes: bytes,
          table: t,
          uuid: uuid,
          kind: meta.isFile ? 'file' : 'photo',
          name: meta.note?.trim().isNotEmpty == true
              ? meta.note!.trim()
              : (meta.isFile ? '附件' : '照片'),
          note: meta.note,
          srcFile: meta.file,
        ));
      }
      if (truncated) break;
    }
    if (truncated) break;
  }
  return (files: out, truncated: truncated);
}

/// 恢复侧附件回写（P2c）：files/ 明文字节经照片管线落库（FEK 重加密），
/// 并把行内 photo_meta 条目重指向新文件（src=源端 file 名定位）。
///
/// 返回回写件数；任何单件失败=跳过不阻断（数据行已恢复——附件是增强）。
/// [storeGetter] 懒取（与 photoServiceProvider 同款注入模式）。
Future<int> restorePackAttachments({
  required AppDb db,
  required Future<ItemPhotoStore> Function() storeGetter,
  required Uint8List zipBytes,
}) async {
  final manifest = JsonRestore.decodePackageManifest(zipBytes);
  final index = (manifest['files'] as List? ?? const [])
      .cast<Map>()
      .where((e) => e['src'] != null)
      .toList();
  if (index.isEmpty) return 0;
  final archive = ZipDecoder().decodeBytes(zipBytes);
  final store = await storeGetter();
  var n = 0;
  for (final e in index) {
    final af = archive.findFile('files/${e['sha256']}.${e['ext']}');
    if (af == null) continue;
    final bytes = Uint8List.fromList(af.content as List<int>);
    try {
      final saved = await store.save(bytes, ext: e['ext'] as String);
      final row = await db.rs.byUuid(e['table'] as String, e['uuid'] as String);
      if (row == null) continue;
      final metas = parsePhotoMeta(row['photo_meta'] as String?);
      var hit = false;
      final updated = <ItemPhotoMetaEntry>[];
      for (final m in metas) {
        if (m.file == e['src']) {
          hit = true;
          updated.add(ItemPhotoMetaEntry(
            file: saved.file,
            fek: saved.fek,
            note: m.note,
            kind: m.kind,
          ));
        } else {
          updated.add(m);
        }
      }
      if (!hit) continue; // 行内无匹配条目（源数据形态变化）——跳过不阻断
      final newRow = Map<String, Object?>.from(row)
        ..['photo_meta'] = encodePhotoMeta(updated);
      await db.rs.put(e['table'] as String, newRow);
      n++;
    } catch (_) {
      continue; // 单件失败不阻断
    }
  }
  return n;
}

/// 魔数嗅探扩展名（照片管线文件名无扩展名；附件 note 存原始文件名兜底）。
String sniffExt(Uint8List b, String? originalName) {
  if (b.length >= 12) {
    if (b[0] == 0xFF && b[1] == 0xD8) return 'jpg';
    if (b[0] == 0x89 && b[1] == 0x50 && b[2] == 0x4E && b[3] == 0x47) {
      return 'png';
    }
    if (b[0] == 0x47 && b[1] == 0x49 && b[2] == 0x46) return 'gif';
    if (b[0] == 0x25 && b[1] == 0x50 && b[2] == 0x44 && b[3] == 0x46) {
      return 'pdf';
    }
    final head = latin1.decode(b.sublist(0, 12), allowInvalid: true);
    if (head.startsWith('RIFF') && head.contains('WEBP')) return 'webp';
    if (head.substring(4).startsWith('ftyp')) {
      final brand = head.substring(8, 12);
      if (brand.contains('heic') || brand.contains('heix')) return 'heic';
      return 'mp4';
    }
    if (head.startsWith('ID3') ||
        (b[0] == 0xFF && (b[1] & 0xE0) == 0xE0)) {
      return 'mp3';
    }
  }
  final dot = originalName?.lastIndexOf('.');
  if (dot != null && dot >= 0 && dot + 1 < originalName!.length) {
    final e = originalName.substring(dot + 1).toLowerCase();
    if (RegExp(r'^[a-z0-9]{1,5}$').hasMatch(e)) return e;
  }
  return 'bin';
}
