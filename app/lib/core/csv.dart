/// CSV 解析（**唯一实现**，M1-6 去重：导入侧 csv_parser 与导出侧 xlsx 共用）。
/// 支持：引号包裹字段、"" 转义、字段内逗号/换行、\r\n 与裸 \r 行尾。
/// 不支持：自定义分隔符（支付宝/微信导出均为标准逗号）。
library;

/// 解析成功：每行为字段列表；行数与列数不要求一致（由上层校验）。
List<List<String>> parseCsv(String text) {
  final rows = <List<String>>[];
  var field = StringBuffer();
  var row = <String>[];
  var inQuotes = false;
  // 状态机逐字符扫描；i 用于回看转义
  for (var i = 0; i < text.length; i++) {
    final c = text[i];
    if (inQuotes) {
      if (c == '"') {
        if (i + 1 < text.length && text[i + 1] == '"') {
          field.write('"'); // "" 转义为一个引号
          i++;
        } else {
          inQuotes = false;
        }
      } else {
        field.write(c);
      }
    } else {
      switch (c) {
        case '"':
          inQuotes = true;
        case ',':
          row.add(field.toString());
          field = StringBuffer();
        case '\r':
          if (i + 1 < text.length && text[i + 1] == '\n') {
            // \r\n：\r 吞掉，由 \n 统一收行
          } else {
            // 裸 \r 行尾兜底
            row.add(field.toString());
            field = StringBuffer();
            _endRow(rows, row);
            row = <String>[];
          }
        case '\n':
          row.add(field.toString());
          field = StringBuffer();
          _endRow(rows, row);
          row = <String>[];
        default:
          field.write(c);
      }
    }
  }
  // 尾字段/尾行（无换行结尾的最后一行）
  if (field.isNotEmpty || row.isNotEmpty) {
    row.add(field.toString());
    _endRow(rows, row);
  }
  return rows;
}

/// 单行 CSV 字段列表（xlsx 记账 sheet 的行输入形态：无字段内换行）。
/// 空行 → 空列表。
List<String> parseCsvLine(String line) {
  final rows = parseCsv(line);
  return rows.isEmpty ? const [] : rows.first;
}

/// CSV 字段转义（逗号/引号/换行触发引号包裹，内部 `"` 翻倍）。
/// 审查 CR-B9-008：并入唯一实现——原 export/exporter 的 `csvField` 与
/// import/xlsx_importer 的 `csvFieldOf` 逐字相同两份。
String csvField(String v) {
  if (v.contains(',') || v.contains('"') || v.contains('\n') || v.contains('\r')) {
    return '"${v.replaceAll('"', '""')}"';
  }
  return v;
}

void _endRow(List<List<String>> rows, List<String> row) {
  // 全空行丢弃（支付宝尾部空行）
  if (row.every((f) => f.trim().isEmpty)) return;
  rows.add(row);
}
