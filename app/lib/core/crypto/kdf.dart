/// KDF 引擎（2026-09-09 方案 C 拍板）：Argon2id 三端同算法同参数。
/// - 原生（Android/iOS/桌面）：cryptography 纯 Dart（AOT 机器码，实测 ~2.3s@64MiB）
/// - Web：hash-wasm（WASM 编译的 C 实现，~1-2s@64MiB；失败回退纯 Dart 慢路径）
/// 三端输出字节级一致（标准 Argon2id raw hash）——信封跨端互通零迁移。
library;

export 'kdf_stub.dart'
    if (dart.library.io) 'kdf_native.dart'
    if (dart.library.js_interop) 'kdf_web.dart';
