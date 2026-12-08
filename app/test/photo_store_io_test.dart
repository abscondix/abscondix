import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';

import 'package:abscondix/core/crypto/key_vault.dart';
import 'package:abscondix/core/crypto/master_key.dart';

import 'package:abscondix/features/items/photo_store_io.dart';
import 'package:abscondix/features/items/photo_store_stub.dart'
    show photoSafeExt, photoSanitizeFileName, photoIsHex64;
import 'package:flutter_test/flutter_test.dart';

/// IO 照片存储（切片4）：文档目录读写删；文件名/扩展名清洗。
/// Web 实现走浏览器 IndexedDB，无法在 VM 测试中覆盖（人工双端验收）。
void main() {
  late Directory tmp;
  late IoItemPhotoStore store;

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('abscondix_photo_test');
    store = IoItemPhotoStore(tmp);
  });

  tearDown(() {
    if (tmp.existsSync()) tmp.deleteSync(recursive: true);
  });

  test('save/read round-trip：uuid.ext 文件名，字节一致（明文态：无 cipher）', () async {
    final bytes = Uint8List.fromList([1, 2, 3, 4, 5]);
    final saved = await store.save(bytes, ext: 'png');
    expect(saved.fek, isNull, reason: '未启用 E2EE=明文态');
    expect(saved.file, matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\.png$')));
    expect(await store.read(saved.file), bytes);
    expect(File('${tmp.path}/${saved.file}').existsSync(), isTrue);
  });

  test('read 不存在 → null（展示层回退占位）', () async {
    expect(await store.read('nonexistent.jpg'), isNull);
  });

  test('H2 FEK：DEK 可用时密文按 SHA256 命名 + photo_meta 带 fek，读回解密一致', () async {
    final vault = MemoryKeyVault();
    final mk = MasterKeyService(vault,
        argon2Memory: 16 * 1024, argon2Iters: 1, argon2Par: 1);
    await mk.setup('photo-fek-pass');
    final cipher = await mk.requireCipher();
    final encStore = IoItemPhotoStore(tmp, cipherGetter: () async => cipher);

    final bytes = Uint8List.fromList(List.generate(256, (i) => i));
    final saved = await encStore.save(bytes, ext: 'png');
    expect(saved.fek, isNotNull, reason: '原始 FEK（V3）随 photo_meta');
    expect(saved.fek, matches(RegExp(r'^[0-9a-f]{64}$')),
        reason: 'V3：FEK 存原始 64hex（不再由 DEK 包裹；由行 payload 加密保护）');
    expect(saved.file, matches(RegExp(r'^[0-9a-f]{64}$')),
        reason: 'H2 AC③：文件名=SHA256(密文)，无扩展名');

    // 落盘字节是密文信封（非原图）
    final raw = await File('${tmp.path}/${saved.file}').readAsBytes();
    expect(raw.length, greaterThan(100));
    expect(utf8.decode(raw).contains('"alg"'), isTrue, reason: '密文自包含信封');

    // 读回解密一致
    final back = await encStore.read(saved.file, fek: saved.fek);
    expect(back, bytes);

    // V3：原始 FEK 无需 store 的 cipher（FEK 由行 payload 保护）——无 cipher 也可解
    final plainStore = IoItemPhotoStore(tmp);
    expect(await plainStore.read(saved.file, fek: saved.fek), bytes);
  });

  test('delete best-effort：不存在不抛；删除后读为 null', () async {
    await store.delete('nonexistent.jpg'); // 不抛即通过
    final saved = await store.save(Uint8List.fromList([9]), ext: 'jpg');
    await store.delete(saved.file);
    expect(await store.read(saved.file), isNull);
  });

  test('扩展名白名单兜底：未知/异常扩展一律 jpg；大小写归一', () async {
    expect((await store.save(Uint8List.fromList([1]), ext: 'exe')).file, endsWith('.jpg'));
    expect((await store.save(Uint8List.fromList([1]), ext: 'PNG')).file, endsWith('.png'));
    expect((await store.save(Uint8List.fromList([1]), ext: 'j*p/g')).file, endsWith('.jpg'));
  });

  test('文件名清洗：路径穿越片段被剥除，不越出 baseDir', () async {
    final bytes = Uint8List.fromList([7, 7]);
    final name = await store.save(bytes, ext: 'jpg');
    // 携带 ../ 的文件名清洗后指向不存在的键 → null，绝不读到 baseDir 之外
    expect(await store.read('../$name'), isNull);
    expect(await store.read('/etc/passwd'), isNull);
  });

  test('共享助手（CR-B3-010 单点件）：扩展名/清洗/内容寻址名判定', () {
    expect(photoSafeExt('PNG'), 'png');
    expect(photoSafeExt('j*p/g'), 'jpg');
    expect(photoSafeExt('exe'), 'jpg');
    // 只剥路径分隔符/空格等非白名单字符（点号保留——无分隔符即无穿越）
    expect(photoSanitizeFileName('../../etc/passwd'), '....etcpasswd');
    expect(photoSanitizeFileName('a b/c.jpg'), 'abc.jpg');
    expect(photoSanitizeFileName('a\\b:c'), 'abc');
    expect(photoIsHex64(List.filled(64, 'a').join()), isTrue);
    expect(photoIsHex64(List.filled(63, 'a').join()), isFalse);
    expect(photoIsHex64(List.filled(64, 'A').join()), isFalse,
        reason: '只认小写十六进制');
    expect(photoIsHex64(List.filled(64, 'g').join()), isFalse);
  });

  test('list()：返回文件名与 mtime（CR-A2-013 本地孤儿 GC 依赖）', () async {
    final a = await store.save(Uint8List.fromList([1]), ext: 'png');
    final b = await store.save(Uint8List.fromList([2]), ext: 'jpg');
    final entries = await store.list();
    final names = entries.map((e) => e.name).toSet();
    expect(names, containsAll([a.file, b.file]));
    final ea = entries.firstWhere((e) => e.name == a.file);
    expect(ea.modified, isNotNull, reason: 'IO 平台有 mtime（GC 宽限判定用）');
    // 目录不存在 → 空列表（不抛）
    final empty = IoItemPhotoStore(Directory('${tmp.path}/nope'));
    expect(await empty.list(), isEmpty);
  });

  test('旧格式照片文件兼容（CR-A1b-007）：int v=1 信封仍可解', () async {
    final vault = MemoryKeyVault();
    final mk = MasterKeyService(vault,
        argon2Memory: 16 * 1024, argon2Iters: 1, argon2Par: 1);
    await mk.setup('compat-pass');
    final cipher = await mk.requireCipher();
    final encStore = IoItemPhotoStore(tmp, cipherGetter: () async => cipher);

    final bytes = Uint8List.fromList(List.generate(64, (i) => i));
    final saved = await encStore.save(bytes, ext: 'png');
    final f = File('${tmp.path}/${saved.file}');
    // 改 v 为 int（旧 photo_store_crypto jsonEncode({'v': 1}) 形态）
    final env = jsonDecode(await f.readAsString()) as Map<String, dynamic>;
    env['v'] = 1;
    await f.writeAsString(jsonEncode(env));

    // read 不校验文件名（仅内容寻址通道校验）——按 fek 解密即可
    expect(await encStore.read(saved.file, fek: saved.fek), bytes);
  });
}
