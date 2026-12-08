/// 本机存储占用门面（条件导入分派）：dart:io 平台实测 / web 占位。
library;

export 'storage_usage_io.dart' show LocalStorageStats;
export 'storage_usage_stub.dart'
    if (dart.library.io) 'storage_usage_io.dart'
    show localStorageUsage;
