import 'dart:convert';
import 'dart:typed_data';

import 'package:abscondix/core/export/exporter.dart';
import 'package:abscondix/core/export/package_packer.dart';
import 'package:abscondix/core/export/outlet.dart';
import 'package:abscondix/features/items/photo_pack_loader.dart';
import 'package:abscondix/features/items/photo_service.dart';
import 'package:abscondix/features/items/photo_store.dart'
    show ItemPhotoMetaEntry, ItemPhotoStore, SavedPhoto, parsePhotoMeta;
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/seed.dart';
import 'package:abscondix/features/import/json_restore.dart';
import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

/// 内存照片存储（P2c 测试）：只实现 save——其余接口测试不触（noSuchMethod 兜底）。
class _MemStore implements ItemPhotoStore {
  _MemStore(this.saved, this.nameGen);
  final Map<String, Uint8List> saved;
  final String Function() nameGen;

  @override
  Future<SavedPhoto> save(Uint8List bytes, {required String ext}) async {
    final name = '${nameGen()}.$ext';
    saved[name] = bytes;
    return SavedPhoto(file: name);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// 假照片服务（P4 测试）：按 meta.file 返回预置字节。
class _FakePhotoService implements PhotoService {
  _FakePhotoService(this.byFile);
  final Map<String, Uint8List> byFile;

  @override
  Future<Uint8List?> read(ItemPhotoMetaEntry p, {String? groupId}) async =>
      byFile[p.file];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// 统一数据包 P2a：manifest schema / zip 三件套 / pack→restore roundtrip /
/// 旧 JSON 恢复不回归（云备份链路）。（spec-unified-package.md）
void main() {
  late AppDb db;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
    await seedIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    await seedItemsIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
  });

  tearDown(() => db.close());

  Map<String, Object?> row(String table, String uuid,
          {bool deleted = false, String name = 'x'}) =>
      {
        'uuid': uuid,
        'owner_id': 'me',
        'created_at': '2026-11-05T10:00:00.000000Z',
        'updated_at': '2026-11-05T10:00:00.000000Z',
        'deleted': deleted,
        'name': name,
      };

  test('manifest：snake_case 原生行 + 软删行保真 + 结构域随包 + vault 过滤', () async {
    await db.rs.put('checklists', row('checklists', 'cl-1', name: '急救清单'));
    await db.rs.put('checklists',
        row('checklists', 'cl-del', deleted: true, name: '已删清单'));
    await db.rs.put('vault_entries', row('vault_entries', 'v-1', name: '银行卡'));
    await db.rs.put('vault_entries', row('vault_entries', 'v-2', name: '护照'));
    await db.rs.put('user_prefs',
        {...row('user_prefs', 'pref-1'), 'key': 'layout', 'value': 'grid'});

    final m = await PackagePacker(db).composeManifest(
      domains: {'checklists'},
      vaultUuids: ['v-1'],
      note: '  留言测试  ',
      files: const [],
    );

    expect(m['kind'], 'abscondix.package');
    expect(m['v'], 2);
    expect(m['mode'], 'full');
    expect(m['note'], '留言测试'); // trim
    expect((m['domains'] as List), ['checklists']); // 排序
    final data = m['data'] as Map<String, dynamic>;
    // 新域接入 + 软删行保真（回收站哲学：软删是数据不是垃圾）
    final cls = (data['checklists'] as Map)['checklists'] as List;
    expect(cls.length, 2, reason: '软删行必须进包（恢复保真）');
    // vault 过滤：显式勾选 v-1，v-2 不进
    final vault = (data['vault'] as Map)['vault_entries'] as List;
    expect(vault.length, 1);
    expect(vault.first['uuid'], 'v-1');
    // 结构域始终随包（完整备份语义）
    expect(data.containsKey('structure'), isTrue);
  });

  test('packZip：三件套结构 manifest.json + files/<sha256>.<ext> + report.html',
      () async {
    await db.rs.put('checklists', row('checklists', 'cl-1', name: '急救清单'));
    final packer = PackagePacker(db);
    const photoBytes = [1, 2, 3, 4];
    final f = PackFileInput(
      sha256: 'abc123',
      ext: 'jpg',
      bytes: Uint8List.fromList(photoBytes),
      table: 'checklists',
      uuid: 'cl-1',
      kind: 'photo',
      name: '急救包照片.jpg',
    );
    final m = await packer.composeManifest(domains: {'checklists'}, files: [f]);
    final zip = packer.packZip(m, [f]);

    // 自嗅探：PK 魔数
    expect(looksLikePackageZip(zip), isTrue);
    final m2 = await PackagePacker(db).composeManifest(
        domains: {'checklists'}, mode: PackMode.dataOnly);
    expect(m2['mode'], 'data_only');
    expect(m2.containsKey('files'), isFalse, reason: '数据 only 档无附件索引');

    final archive = ZipDecoder().decodeBytes(zip);
    expect(archive.findFile('manifest.json'), isNotNull);
    expect(archive.findFile('files/abc123.jpg'), isNotNull);
    expect(archive.findFile('report.html'), isNotNull);
    final manifestBack = jsonDecode(
        utf8.decode(archive.findFile('manifest.json')!.content as List<int>))
        as Map<String, dynamic>;
    expect(manifestBack['kind'], 'abscondix.package');
    // 报告：中文域表名 + 照片预览引用 + 软删行不展示
    final report = utf8.decode(archive.findFile('report.html')!.content as List<int>);
    expect(report.contains('事务清单'), isTrue);
    expect(report.contains('files/abc123.jpg'), isTrue);
    expect(report.contains('急救清单'), isTrue);
  });

  test('roundtrip：pack → 新库 restoreFromZipBytes → 行完整回流（LWW upsert）',
      () async {
    await db.rs.put('checklists', row('checklists', 'cl-1', name: '急救清单'));
    await db.rs.put('checklists',
        row('checklists', 'cl-del', deleted: true, name: '已删'));
    await db.rs.put('place_favs', row('place_favs', 'pf-1', name: '老地方'));

    final packer = PackagePacker(db);
    final zip = packer.packZip(
        await packer.composeManifest(domains: {'checklists', 'place_favs'}),
        const []);

    final db2 = AppDb.test(NativeDatabase.memory());
    await seedIfEmpty(db2, lang: 'zh', catalog: loadTestSeedCatalog());
    await seedItemsIfEmpty(db2, lang: 'zh', catalog: loadTestSeedCatalog());
    addTearDown(db2.close);

    final r = await JsonRestore(db2).restoreFromZipBytes(zip);
    expect(r.inserted, greaterThanOrEqualTo(3), reason: '业务行至少 3 条新增');
    // 软删行照常恢复（deleted 原样）
    final clDel = await db2.rs.byUuid('checklists', 'cl-del');
    expect(clDel?['deleted'], true);
    // 域过滤：只恢复 checklists
    final db3 = AppDb.test(NativeDatabase.memory());
    await seedIfEmpty(db3, lang: 'zh', catalog: loadTestSeedCatalog());
    addTearDown(db3.close);
    await JsonRestore(db3).restoreFromZipBytes(zip, domains: {'checklists'});
    expect(await db3.rs.byUuid('place_favs', 'pf-1'), isNull,
        reason: '未选域不恢复');
    expect(await db3.rs.byUuid('checklists', 'cl-1'), isNotNull);
  });

  test('FileExportOutlet：packageDomains 走 zip 数据包（审计+计数+档位）', () async {
    await db.rs.put('checklists', row('checklists', 'cl-1', name: '急救清单'));
    const photoBytes = [9, 9, 9];
    final outlet = FileExportOutlet(db,
        attachmentsLoader: () async => [
              PackFileInput(
                sha256: 'fff000',
                ext: 'png',
                bytes: Uint8List.fromList(photoBytes),
                table: 'checklists',
                uuid: 'cl-1',
                kind: 'photo',
                name: 'p.png',
              )
            ]);
    final payload = await outlet.deliver(OutletRequest(
      domains: {ExportDomain.checklists},
      format: ExportFormat.json,
      packageDomains: const {'checklists'},
      includeAttachments: true,
    ));
    expect(looksLikePackageZip(payload.bytes), isTrue);
    expect(payload.mime, 'application/zip');
    expect(payload.filename.endsWith('.zip'), isTrue);
    final m = JsonRestore.decodePackageManifest(payload.bytes);
    expect(m['mode'], 'full');
    expect((m['files'] as List).length, 1);
    expect(payload.counts[ExportDomain.checklists], greaterThanOrEqualTo(1));
    // 审计已记（域=checklists 枚举）
    final logs = await (db.select(db.exportLogs)..limit(1)).get();
    expect(logs, isNotEmpty);

    // 数据 only 档：loader 不调用、无 files 索引
    final p2 = await outlet.deliver(OutletRequest(
      domains: {ExportDomain.checklists},
      format: ExportFormat.json,
      packageDomains: const {'checklists'},
      includeAttachments: false,
    ));
    final m2 = JsonRestore.decodePackageManifest(p2.bytes);
    expect(m2['mode'], 'data_only');
    expect(m2.containsKey('files'), isFalse);
  });

  test('P2c 附件回写：files/ 经照片管线落库 + photo_meta 重指向（src 定位）',
      () async {
    // 源库：checklists 行挂一条 photo_meta（源端 file=hex 名）
    final srcMeta = [
      {'file': 'aabbccdd源端名', 'fek': null, 'note': '照片备注', 'kind': 'photo'}
    ];
    await db.rs.put('checklists', {
      ...row('checklists', 'cl-1', name: '急救清单'),
      'photo_meta': jsonEncode(srcMeta),
    });
    final packer = PackagePacker(db);
    const photoBytes = [7, 7, 7, 7];
    final f = PackFileInput(
      sha256: 'dddd0000',
      ext: 'jpg',
      bytes: Uint8List.fromList(photoBytes),
      table: 'checklists',
      uuid: 'cl-1',
      kind: 'photo',
      name: '照片.jpg',
      srcFile: 'aabbccdd源端名',
    );
    final zip = packer.packZip(
        await packer.composeManifest(domains: {'checklists'}, files: [f]),
        [f]);

    // 目标库恢复（行 + 附件回写）
    final db2 = AppDb.test(NativeDatabase.memory());
    addTearDown(db2.close);
    await JsonRestore(db2).restoreFromZipBytes(zip);
    final saved = <String, Uint8List>{};
    var seq = 0;
    final store = _MemStore(saved, () => 'newfile-${seq++}');
    final n = await restorePackAttachments(
      db: db2,
      storeGetter: () async => store,
      zipBytes: zip,
    );
    expect(n, 1);
    // 新文件已落库（明文字节进 store.save）
    expect(saved.values.single, Uint8List.fromList(photoBytes));
    // 行内 photo_meta 已重指向新文件名（note/kind 保留——kind 默认 photo
    // 序列化省略，parsePhotoMeta 读回补默认）
    final restored = await db2.rs.byUuid('checklists', 'cl-1');
    final metas =
        parsePhotoMeta(restored!['photo_meta'] as String?);
    expect(metas.single.file, 'newfile-0.jpg');
    expect(metas.single.note, '照片备注');
    expect(metas.single.kind, 'photo');
  });

  test('P4 随包文件：kit_files 全局池无条件采集 + 结构域进 manifest', () async {
    // 随包文件行（任意类型文件：kind='file'，name=原始文件名）
    await db.rs.put('kit_files', {
      ...row('kit_files', 'kf-1'),
      'name': '遗嘱扫描件.pdf',
      'photo_meta':
          '[{"file":"hexname1","note":"遗嘱扫描件.pdf","kind":"file"}]',
    });
    final packer = PackagePacker(db);
    // 即使只选 ledger 域（无任何附件域），kit_files 仍被采集
    final m = await packer.composeManifest(domains: {'ledger'});
    final structure = m['data']['structure'] as Map;
    expect((structure['kit_files'] as List).length, 1);
    // 采集器：无附件域选择仍拾取随包文件
    final fakeSvc = _FakePhotoService({
      'hexname1': Uint8List.fromList([1, 2, 3]),
    });
    final r = await collectPackAttachments(
      db: db,
      photoService: fakeSvc,
      packageDomains: {'ledger'},
    );
    expect(r.files.length, 1);
    expect(r.files.single.kind, 'file');
    expect(r.files.single.name, '遗嘱扫描件.pdf');
    expect(r.files.single.srcFile, 'hexname1');
  });

  test('非数据包 zip / 旧 JSON 双格式分派不回归', () async {    // 旧 JSON（云备份链路）仍走 restore() 不受影响
    final legacy = {
      'app': 'abscondix',
      'exportVersion': 1,
      'books': [
        {
          'uuid': 'b-1',
          'ownerId': 'me',
          'createdAt': '2026-11-05T10:00:00.000000Z',
          'updatedAt': '2026-11-05T10:00:00.000000Z',
          'deleted': false,
          'name': '个人',
        }
      ],
    };
    final r = await JsonRestore(db).restoreFromString(jsonEncode(legacy));
    expect(r.inserted, 1);
    // 缺 manifest 的 zip 被拒
    final fake = ZipEncoder().encode(Archive()
          ..addFile(ArchiveFile(
              'x.txt', 2, Uint8List.fromList(utf8.encode('hi'))))) ??
        const <int>[];
    expect(
      () => JsonRestore(db)
          .restoreFromZipBytes(Uint8List.fromList(fake)),
      throwsFormatException,
    );
    expect(looksLikePackageZip(Uint8List.fromList(utf8.encode('{"a":1}'))),
        isFalse);
  });

  test('预算预期项随 ledger 域导出/恢复往返（2026-11-07 预算格批）', () async {
    final uuid = await db.forecastDao.insertEntry(
      direction: 'expense',
      amount: 350000,
      expectedDate: '2026-12-31',
      repeat: 'monthly',
      certainty: 'committed',
      note: '房贷',
    );
    final data = jsonDecode(utf8.decode((await AppExporter(db)
            .buildJson(domains: {ExportDomain.ledger})).bytes))
        as Map<String, dynamic>;
    expect((data['forecastEntries'] as List).length, 1,
        reason: 'ledger 域 JSON 含预期项（整库口径对称）');

    // 恢复到新库：字段逐项保真（LWW upsert 走 records 路由）
    final db2 = AppDb.test(NativeDatabase.memory());
    try {
      final r = await JsonRestore(db2)
          .restore(data, domains: {ExportDomain.ledger});
      expect(r.inserted, greaterThanOrEqualTo(1));
      final e = await db2.forecastDao.entryByUuid(uuid);
      expect(e?.direction, 'expense');
      expect(e?.amount, 350000);
      expect(e?.expectedDate, '2026-12-31');
      expect(e?.repeat, 'monthly');
      expect(e?.certainty, 'committed');
      expect(e?.note, '房贷');
    } finally {
      await db2.close();
    }
  });
}
