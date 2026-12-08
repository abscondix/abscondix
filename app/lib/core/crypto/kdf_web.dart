/// Web 端 KDF（方案 C，2026-09-09 拍板）：hash-wasm 的 WASM Argon2id
/// （index.html defer 挂载，wasm 内嵌于 JS）——同算法同参数与原生一致。
/// 任何异常（全局未就绪/运行时错误）回退 cryptography 纯 Dart 慢路径——
/// 慢但永不阻断解锁。
library;

import 'dart:js_interop';
import 'dart:typed_data';

import 'kdf_native.dart' show NativeKdfEngine;
import 'kdf_stub.dart';
export 'kdf_stub.dart';

@JS('hashwasm.argon2id')
external JSPromise<JSUint8Array> _hashwasmArgon2id(JSObject opts);

@JS()
@anonymous
extension type _Argon2Opts._(JSObject o) implements JSObject {
  external factory _Argon2Opts({
    JSAny password,
    JSAny salt,
    int parallelism,
    int iterations,
    int memorySize,
    int hashLength,
    String outputType,
  });
}

class WasmKdfEngine implements KdfEngine {
  final KdfEngine _fallback = NativeKdfEngine();

  @override
  Future<List<int>> deriveKeyBytes(List<int> password, List<int> salt,
      {required int m, required int t, required int p, int hashLength = 32}) async {
    try {
      final opts = _Argon2Opts(
        password: Uint8List.fromList(password).toJS,
        salt: Uint8List.fromList(salt).toJS,
        parallelism: p,
        iterations: t,
        memorySize: m,
        hashLength: hashLength,
        outputType: 'binary',
      );
      final res = await _hashwasmArgon2id(opts).toDart;
      return res.toDart;
    } catch (_) {
      // WASM 不可用（脚本被拦/运行时错）——纯 Dart 慢路径兜底，解锁不中断
      return _fallback.deriveKeyBytes(password, salt,
          m: m, t: t, p: p, hashLength: hashLength);
    }
  }
}

KdfEngine createKdfEngine() => WasmKdfEngine();
