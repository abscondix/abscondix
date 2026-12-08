// H4 测量工具：Argon2id 生产参数（m=64MiB, t=3, p=1）KEK 派生耗时。
// 用法：dart run tool/argon2_bench.dart [内存MiB] [迭代次数] [并行度]
// 真机数据（实测）作基准；VM 数据作开发参考。
import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/helpers.dart' show randomBytes;

Future<void> main(List<String> args) async {
  final mKiB = (args.isNotEmpty ? int.parse(args[0]) : 64) * 1024;
  final t = args.length > 1 ? int.parse(args[1]) : 3;
  final p = args.length > 2 ? int.parse(args[2]) : 1;
  final argon2 = Argon2id(memory: mKiB, iterations: t, parallelism: p, hashLength: 32);
  final secret = SecretKey(utf8.encode('benchmark-passphrase'));
  // 预热（JIT 编译与页分配）
  await argon2.deriveKey(secretKey: secret, nonce: randomBytes(16));
  final times = <int>[];
  const rounds = 3;
  for (var i = 0; i < rounds; i++) {
    final sw = Stopwatch()..start();
    await argon2.deriveKey(secretKey: secret, nonce: randomBytes(16));
    sw.stop();
    times.add(sw.elapsedMilliseconds);
  }
  // ignore: avoid_print
  print('Argon2id(m=${mKiB ~/ 1024}MiB,t=$t,p=$p) KEK 派生耗时: ${times}ms'
      '（平均 ${times.reduce((a, b) => a + b) / rounds}ms，目标 <1000ms）');
}
