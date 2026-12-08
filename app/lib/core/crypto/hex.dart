/// 字节 ↔ hex 小件（P3b 重复合并，2026-09-27）：原 field_cipher/
/// group_identity/group_key/master_key 四份同体 `_hex` 私有副本收敛于此。
/// M3（2026-10-05）：补齐 `hexToBytes` 并收编全仓 8+ 份 `_unhex`/`_hexToBytes`/
/// 内联正向 hex 副本（kit_cipher/package/kit_service/photo_store_crypto/dbk_store/uuid）。
library;

import 'dart:typed_data';

String bytesToHex(List<int> bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

/// hex → 字节；奇数长度/非法字符抛 [FormatException]（int.parse 语义，
/// 与各调用点原私有实现一致——校验/归一在上层信封解析处做）。
Uint8List hexToBytes(String hex) {
  // 2026-12-06 深审修复：奇数长度原为静默截断（与注释「抛异常」声明不符
  // ——上游信封解析有奇偶校验兜底，此处 fail-closed 对齐声明）
  if (hex.length.isOdd) {
    throw const FormatException('hex 长度必须为偶数');
  }
  final out = Uint8List(hex.length ~/ 2);
  for (var i = 0; i < out.length; i++) {
    out[i] = int.parse(hex.substring(i * 2, i * 2 + 2), radix: 16);
  }
  return out;
}
