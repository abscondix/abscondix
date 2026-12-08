/// web 占位（IDB/OPFS 无同步目录枚举 API——本机列恒占位 0）。
library;

import 'storage_usage_io.dart' show LocalStorageStats;

Future<LocalStorageStats> localStorageUsage() async =>
    (dbBytes: 0, fileBytes: 0, fileCount: 0);
