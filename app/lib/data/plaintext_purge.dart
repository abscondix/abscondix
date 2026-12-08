/// 明文迁移备份清理（条件导出）：IO 平台执行真实清理，Web no-op。
library;

export 'plaintext_purge_stub.dart'
    if (dart.library.io) 'plaintext_purge_io.dart';
