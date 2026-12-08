/// OCR 结果写入检查记录 items 字段（S2 契约，2026-09-10 转文字）。
///
/// - 追加到 items 末尾（空 items 直接落文本，非空以空行分隔）；
/// - 走 DAO 常规路径（updateExam）→ updated_at 推进、审计语义不变；
/// - 软删/丢失记录不可写（byUuid 含软删行——显式拦截，不复活不重写）；
/// - 新记录（uuid null，编辑弹层未保存）不落库——回填表单，随保存路径 insertExam。
library;

import '../../../data/health_dao.dart';

/// 合并 OCR 文本到既有 items（纯函数，单测锚点）。
String mergeExamItems(String base, String ocrText) =>
    base.isEmpty ? ocrText : '$base\n\n$ocrText';

/// 追加写入；返回是否已落库（false=未落库：新记录/软删/丢失——调用方回填表单即可）。
Future<bool> appendExamItemsOcr(
    HealthDao dao, String? examUuid, String currentItems, String ocrText) async {
  final merged = mergeExamItems(currentItems, ocrText);
  if (examUuid == null) return false;
  final cur = await dao.examByUuid(examUuid);
  if (cur == null || cur.deleted) return false; // 软删记录不可写
  await dao.updateExam(examUuid, items: merged); // DAO 常规路径推 updated_at
  return true;
}
