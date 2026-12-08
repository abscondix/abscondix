/// 原生占位（App 单实例无多标签问题）：恒放行。
library;

/// true=本「标签」持锁（原生恒 true——单实例进程）。
Future<bool> acquireSingleTabLock() async => true;

/// 失锁监听（原生永不触发——API 对齐占位）。
void Function()? onSingleTabLost;
