export 'platform_db_stub.dart'
    if (dart.library.io) 'platform_db_io.dart'
    if (dart.library.js_interop) 'platform_db_web.dart';
