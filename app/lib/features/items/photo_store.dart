/// 物品照片本地留存（spec-items.md 切片4）。
///
/// 文件本体存平台持久层（IO: 应用文档目录；Web: IndexedDB），
/// photo_meta 只记文件名/备注（随 items 表同步）；密文态文件本体（fek!=null）
/// 经 `PhotoBlobSyncer` 附件通道端到端同步，明文态仅存原设备（审查 CR-B3-016）。
///
/// UI 统一 Image.memory(bytes) 展示，双端一套代码。
library;

import 'dart:convert';

export 'photo_store_stub.dart'
    if (dart.library.io) 'photo_store_io.dart'
    if (dart.library.html) 'photo_store_web.dart';

/// photo_meta 单条记录（items.photo_meta JSON 数组元素）
class ItemPhotoMetaEntry {
  final String file;

  /// FEK 包裹 envelope（H2；null=明文态照片——未启用 E2EE 时期）
  final String? fek;
  final String? note;

  /// 条目类型（2026-10-15 附件批）：'photo'=照片（默认，旧行兼容）/
  /// 'file'=附件（合同 PDF 等——同通道存储，note=原始文件名）
  final String kind;

  const ItemPhotoMetaEntry(
      {required this.file, this.fek, this.note, this.kind = 'photo'});

  bool get isFile => kind == 'file';

  Map<String, dynamic> toJson() => {
        'file': file,
        'fek': ?fek,
        if ((note ?? '').isNotEmpty) 'note': note,
        if (kind != 'photo') 'kind': kind,
      };

  factory ItemPhotoMetaEntry.fromJson(Map<String, dynamic> j) =>
      ItemPhotoMetaEntry(
          file: j['file'] as String,
          // 宽松取值（CR-B3-003）：note/fek 类型畸形（同步对端数据）降级 null，
          // 不得抛 TypeError —— parsePhotoMeta 承诺"损坏一律容错"
          fek: j['fek'] is String ? j['fek'] as String : null,
          note: j['note'] is String ? j['note'] as String : null,
          kind: j['kind'] is String ? j['kind'] as String : 'photo');
}

/// **照片统一管线注册表**（2026-09-10 用户裁决定稿）：
/// 含 photo_meta 列的业务表全集——PhotoBlobSyncer（云同步扫描）与
/// photo_fek_migrator（FEK 迁移）共用。**新域接入照片必须注册此处**
/// （漏注册=该域照片不上云不迁移），并经 PhotoService 读写。
/// 照片元数据表注册表（FEK 迁移/密文同步/清空共用——新域接入只需加表名）
/// 2026-09-14：vault_entries 接入（证件/银行卡照片；E2EE 门控集，照片继承密文）
/// 2026-10-16：health_visits 接入（附件统一模型批·就诊补挂）
/// 2026-10-16：album_photos 接入（相册语义重定义批——独立隐私照片库，
/// 每行 photo_meta 单元素数组；blob 上云/FEK 迁移/孤儿清理三链自动继承）
const photoMetaTables = ['items', 'health_exams', 'vault_entries', 'health_visits', 'album_photos', 'kit_files'];

/// 解码 photo_meta（null/空串/损坏 JSON/非数组一律回退空列表——历史数据容错）
List<ItemPhotoMetaEntry> parsePhotoMeta(String? json) {
  if (json == null || json.trim().isEmpty) return const [];
  dynamic decoded;
  try {
    decoded = jsonDecode(json);
  } catch (_) {
    return const [];
  }
  if (decoded is! List) return const [];
  final out = <ItemPhotoMetaEntry>[];
  for (final e in decoded) {
    if (e is Map<String, dynamic> && (e['file'] is String) && (e['file'] as String).isNotEmpty) {
      out.add(ItemPhotoMetaEntry.fromJson(e));
    }
  }
  return out;
}

/// 编码 photo_meta（空列表 → null：与"无照片"字段语义一致，省同步体积）
String? encodePhotoMeta(List<ItemPhotoMetaEntry> photos) {
  if (photos.isEmpty) return null;
  return jsonEncode(photos.map((p) => p.toJson()).toList());
}
