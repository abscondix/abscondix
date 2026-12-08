/// 退出应用统一件（条件导入分发）：web→stub，io→iOS exit(0)/其余 pop。
library;

export 'exit_app_io.dart' if (dart.library.html) 'exit_app_stub.dart';
