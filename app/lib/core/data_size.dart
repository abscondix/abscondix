/// 数据量展示格式化（审查 B2-012/014：manage 域容量换算四处收敛——
/// 账号配额 / 会员额度 / 云备份版本 / 模型下载进度）。换算基见 config。
library;

import 'config.dart';

/// 字节 → GB 标签（[decimals] 小数位；1024 进制）。
String gbLabel(int bytes, {int decimals = 0}) =>
    (bytes / bytesPerGiB()).toStringAsFixed(decimals);

/// 字节 → MB 标签（整数四舍五入）。
String mibLabel(int bytes) => (bytes / bytesPerMiB()).round().toString();

/// 字节 → KB 标签（[decimals] 小数位；0=整数四舍五入）。
String kibLabel(int bytes, {int decimals = 0}) =>
    (bytes / bytesPerKiB()).toStringAsFixed(decimals);
