/// 文件扩展名 → MIME 推断（open_filex 直开/分享面板共用，2026-10-20
/// 重复块门禁合并：附件区与珍藏文件打开原各持一份 switch，漏改风险）。
///
/// 未知扩展名回退 `application/octet-stream`（Android 打开无 MIME=
/// 「无法打开」实锚 2026-10-15）；扩展名大小写不敏感。
String mimeForFileName(String name) {
  final ext = name.contains('.') ? name.split('.').last.toLowerCase() : '';
  return switch (ext) {
    'pdf' => 'application/pdf',
    'm4a' || 'mp3' || 'aac' => 'audio/$ext',
    'wav' => 'audio/wav',
    'ogg' => 'audio/ogg',
    'mp4' || 'm4v' => 'video/mp4',
    'mov' => 'video/quicktime',
    'webm' => 'video/webm',
    'txt' || 'md' || 'csv' || 'json' => 'text/plain',
    'doc' => 'application/msword',
    'docx' =>
      'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'xls' => 'application/vnd.ms-excel',
    'xlsx' =>
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    'zip' => 'application/zip',
    _ => 'application/octet-stream',
  };
}
