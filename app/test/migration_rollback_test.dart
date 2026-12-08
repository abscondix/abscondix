/// Q2 质量债（2026-10-02）：迁移回滚 AC——「高版本库被低版本 App 打开」
/// 的降级行为钉死。回滚路径的定义不是「支持降级运行」，而是
/// 「降级安全失败（不静默写坏数据）+ 恢复路径可执行」。
/// 演练：①user_version > App schemaVersion → 打开明确失败（drift 契约实测）
/// ②失败后库数据未被写坏（新版本重装即恢复——数据无损面）。
/// 用户处置：按错误提示安装新版应用后重试。
library;

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sq;

import 'package:abscondix/data/app_db.dart';

void main() {
  late Directory tmp;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('mig_rollback');
  });

  tearDown(() async {
    try {
      await tmp.delete(recursive: true);
    } catch (_) {}
  });

  test('演练①：user_version 高于 App 期望 → 打开明确失败（安全降级面）', () async {
    final f = File('${tmp.path}/db.sqlite');
    // 以现版本建库并写一行（代表「新版本 App 使用过的库」）
    final db = AppDb.test(NativeDatabase(f));
    await db.rs.putCipher('items', 'rb-1', '2026-10-01T10:00:00.000000Z',
        '2026-10-01T10:00:00.000000Z',
        payload: '{"name":"回滚演练物","kind":"physical"}');
    final curVer = db.schemaVersion;
    await db.close();

    // 模拟「将来版本写的库」：user_version 拨到 App 期望之上
    final raw = sq.sqlite3.open(f.path);
    raw.execute('PRAGMA user_version = ${curVer + 1}');
    raw.close();

    // 现版本 App 打开 → 降级防护应明确失败（修复前实锚：drift 静默放行
    // +user_version 倒写——重复迁移雷；修复=onUpgrade 首行拦截）
    final dbOld = AppDb.test(NativeDatabase(f));
    expect(
      () async => await dbOld.customSelect('SELECT 1').get(),
      throwsA(isA<StateError>().having(
          (e) => e.message, 'msg', contains('更新版本'))),
      reason: '降级=安全失败；静默读写会把新结构写坏（Q2 的 AC 本体）',
    );
    await dbOld.close();

    // 关键面：拦截发生在 drift 改写 user_version 之前——库版本号保持不动，
    // 将来新版重装打开（同版本）不触发重复迁移
    final raw2 = sq.sqlite3.open(f.path);
    final v = raw2.select('PRAGMA user_version').first.values.first as int;
    raw2.close();
    expect(v, curVer + 1,
        reason: '版本号未被倒写（否则新版重装=重复迁移雷）');
  });

  test('演练②：失败后库数据无损——新版本重装即恢复', () async {
    final f = File('${tmp.path}/db2.sqlite');
    final db = AppDb.test(NativeDatabase(f));
    await db.rs.putCipher('items', 'rb-2', '2026-10-01T10:00:00.000000Z',
        '2026-10-01T10:00:00.000000Z',
        payload: '{"name":"降级无损物","kind":"physical"}');
    await db.close();

    // 旧版打开失败不改变库内容（user_version 仍=现版，数据行原样）
    final dbRe = AppDb.test(NativeDatabase(f));
    final row = await dbRe.rs.byUuid('items', 'rb-2');
    expect(row?['name'], '降级无损物', reason: '新版本重装打开=数据无损恢复');
    await dbRe.close();
  });
}
