/// ItemPhotoStore 接口与平台工厂（由 photo_store.dart 条件导入替换为 io/web 实现）。
///
/// H2 FEK 机制：DEK 可用时每文件随机 FEK（AES-256-GCM 加密字节），
/// 文件按 SHA256(密文) 命名，FEK 经 DEK 包裹存 photo_meta；未启用 E2EE 时
/// 明文存储（与本地 payload 双态一致）。读取按 entry.fek 有无走密文/明文路径。
library;

import 'dart:typed_data';

import '../../core/crypto/field_cipher.dart';

/// 保存结果（photo_meta 所需字段）
class SavedPhoto {
  const SavedPhoto({required this.file, this.fek});

  /// 文件名：密文态=SHA256(密文).hex（64 位十六进制，无扩展名）；明文态=uuid.ext
  final String file;

  /// FEK 包裹 envelope（null=明文态保存）
  final String? fek;
}

/// 照片本地持久层：文件名为 key，双端统一读写删。
abstract class ItemPhotoStore {
  /// 存入字节（DEK 可用时 FEK 加密），返回 photo_meta 字段（file/fek）
  Future<SavedPhoto> save(Uint8List bytes, {required String ext});

  /// 读出字节；[fek] 非空=解密密文文件；不存在返回 null（展示层回退占位图标）
  Future<Uint8List?> read(String fileName, {String? fek});

  /// 删除（best-effort：不存在/失败不抛错——photo_meta 是唯一事实源）
  Future<void> delete(String fileName);

  /// 文件是否已存在（附件通道稳态检查：本地已有且云端 found=零传输跳过）
  Future<bool> exists(String fileName);

  /// 清空全部照片文件（2026-09-11 清空本机数据；meta 由各域 DAO 清）
  Future<void> wipeAll();

  /// 列出全部存储文件名（CR-A2-013 本地孤儿清理用）。
  /// [modified] 可空=平台无时间信息（Web IndexedDB），调用方对无时间信息
  /// 保守跳过（不乱删）。
  Future<List<({String name, DateTime? modified})>> list();

  /// 裸写字节（附件通道拉取落盘）。仅接受 64 位小写十六进制文件名
  /// （密文 blob 内容寻址名）——文件名可能来自网络数据，白名单加固防路径注入。
  Future<void> writeRaw(String fileName, Uint8List bytes);

  /// 读缩略图 sidecar（验收批 2026-10-18：`<file>.thumb.png` 固定名，
  /// 密文态用原条目 fek 同钥加密——格视图免解码原图；miss 返回 null，
  /// 生成职责在 PhotoService.thumbOf）。
  Future<Uint8List?> readThumb(String fileName, {String? fek});

  /// 写缩略图 sidecar（best-effort：失败不抛——缩略图是可再生缓存）。
  Future<void> writeThumb(String fileName, Uint8List bytes, {String? fek});

  /// FEK 加密器（DEK 可用；null=明文态）。由实现层经 [createItemPhotoStore]
  /// 的 [cipherGetter] 注入（见 photo_store_crypto.dart）。
}

/// 缩略图 sidecar 文件名（`<原名>.thumb.png`——sanitize 白名单字符；
/// 非 hex64 → PhotoBlobSyncer 不上传、writeRaw 不接受，天然隔离云通道）
String photoThumbName(String fileName) => '${photoSanitizeFileName(fileName)}.thumb.png';

/// 平台工厂（io/web 实现覆盖此符号）。IO: 应用文档目录下 `item_photos/`；Web: IndexedDB。
/// [cipherGetter] DEK 加密器（null=明文态；生产侧注入 db.rs.cipherOrNull）。
Future<ItemPhotoStore> createItemPhotoStore(
    {Future<FieldCipher?> Function()? cipherGetter}) async {
  throw UnsupportedError('当前平台无照片存储实现');
}

// ---------- 平台存储共享助手（审查 CR-B3-010：IO/Web 两份逐字复制，收敛单点） ----------

/// 扩展名白名单（选择器已过滤，此处兜底防路径注入/怪扩展）
const Set<String> kPhotoAllowedExt = {
  'jpg', 'jpeg', 'png', 'webp', 'gif', 'bmp', 'heic',
};

/// 安全扩展名：清洗后不在白名单即回落 jpg
String photoSafeExt(String ext) {
  final e = ext.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
  return kPhotoAllowedExt.contains(e) ? e : 'jpg';
}

/// 文件名清洗：只留 [A-Za-z0-9._-]，禁止路径分隔符（photo_meta 可能来自同步对端）
String photoSanitizeFileName(String fileName) =>
    fileName.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '');

/// 密文 blob 内容寻址名（附件通道）：SHA256 小写十六进制定长 64
bool photoIsHex64(String s) =>
    s.length == 64 && RegExp(r'^[a-f0-9]{64}$').hasMatch(s);
