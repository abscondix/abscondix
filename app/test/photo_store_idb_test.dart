import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/crypto/field_cipher.dart';
import 'package:abscondix/features/items/photo_store.dart';

/// Web IndexedDB 照片存储浏览器实测（审查 A1b「未覆盖」项：`photo_store_web.dart`
/// 断言 `getObject` 读回即 `Uint8List`——dart2js 结构化克隆的实际类型待复核，
/// 需真实浏览器 PNG/大字节）。
///
/// 仅 Chrome 平台执行（VM/io 路径已有 photo_store_io_test 覆盖）：
/// `flutter test --platform chrome test/photo_store_idb_test.dart`
void main() {
  /// 确定性伪随机字节（固定 seed，跨次运行可复现）。
  Uint8List rand(int n) {
    final r = Random(42);
    return Uint8List.fromList(List.generate(n, (_) => r.nextInt(256)));
  }

  test('IndexedDB 明文往返：读回类型 Uint8List、字节一致（含 3MiB 大件）', () async {
    final store = await createItemPhotoStore();

    final small = rand(4096);
    final saved = await store.save(small, ext: 'png');
    final back = await store.read(saved.file);
    expect(back, isA<Uint8List>(),
        reason: '读回类型必须是 Uint8List（dart2js 结构化克隆语义）');
    expect(back, equals(small));
    await store.delete(saved.file);
    expect(await store.read(saved.file), isNull);

    final big = rand(3 * 1024 * 1024);
    final savedBig = await store.save(big, ext: 'jpg');
    final backBig = await store.read(savedBig.file);
    expect(backBig, isA<Uint8List>());
    expect(backBig, equals(big));
    await store.delete(savedBig.file);
  }, skip: !kIsWeb);

  test('IndexedDB 密文（FEK）往返：落盘为密文、读回解密一致', () async {
    final key = rand(32);
    final cipher = await FieldCipher.fromKeyBytes(key);
    final store = await createItemPhotoStore(cipherGetter: () async => cipher);

    final bytes = rand(64 * 1024);
    final saved = await store.save(bytes, ext: 'png');
    expect(saved.fek, isNotNull, reason: '密文态保存必须带 FEK');
    final back = await store.read(saved.file, fek: saved.fek);
    expect(back, isA<Uint8List>());
    expect(back, equals(bytes));
    await store.delete(saved.file);
  }, skip: !kIsWeb);

  test('IndexedDB writeRaw/exists 路径（附件通道落盘）', () async {
    final store = await createItemPhotoStore();
    // 64 位小写十六进制名（内容寻址名格式）
    final name = List.generate(32, (i) => (i * 7 + 3) % 256)
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();
    final bytes = rand(2048);
    await store.writeRaw(name, bytes);
    expect(await store.exists(name), isTrue);
    expect(await store.read(name), equals(bytes));
    await store.delete(name);
    expect(await store.exists(name), isFalse);
  }, skip: !kIsWeb);
}
