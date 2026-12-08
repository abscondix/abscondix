import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// **宪法级架构测试（宪法级）——本测试永不许删。**
///
/// 断言：隐私本体（导出 / 加密 / 删除）三条代码调用路径上不存在任何
/// entitlement gate——
/// 1. `core/export/`（导出+受控出口抽象）与 `core/crypto/`（E2EE 加密）
///    的源码与 import 图中，不出现 entitlement 符号；
/// 2. 软删/恢复路径（data/*dao 的 softDelete*/restore*）所在文件不引用 entitlement；
/// 3. 反向也禁止：entitlement 模块不 import export/crypto（防耦合反转）。
///
/// 宪法原文：「隐私本体永不进付费墙：导出/加密/删除不进 entitlement 检查路径
/// （代码结构锁死）」——本文件就是那把锁。
void main() {
  /// 隐私本体核心目录（gate 禁入区）。
  const protectedDirs = [
    'lib/core/export',
    'lib/core/crypto',
  ];

  /// 删除/恢复路径所在文件（软删是数据权利，不是增值功能）。
  const protectedFiles = [
    'lib/data/account_dao.dart',
    'lib/data/item_dao.dart',
    'lib/data/sync_dao.dart',
    'lib/data/trash_dao.dart',
    'lib/features/import/json_restore.dart',
  ];

  bool mentionsEntitlement(String line) =>
      line.contains('entitlement') || line.contains('Entitlement');

  /// 剥掉行注释后的代码行（文档性提及不算 gate；只锁真实代码引用）
  String codeOnly(String line) {
    final i = line.indexOf('//');
    return i >= 0 ? line.substring(0, i) : line;
  }

  test('导出/加密模块零 entitlement 引用（import 与调用面）', () {
    final offenders = <String>[];
    for (final dir in protectedDirs) {
      final d = Directory(dir);
      expect(d.existsSync(), isTrue, reason: '$dir 应存在（被保护目录缺失=结构漂移）');
      for (final f in d.listSync(recursive: true)) {
        if (f is! File || !f.path.endsWith('.dart')) continue;
        final rel = f.path.replaceAll('\\', '/');
        final lines = f.readAsLinesSync();
        for (var i = 0; i < lines.length; i++) {
          final code = codeOnly(lines[i]);
          if (mentionsEntitlement(code)) {
            offenders.add('$rel:${i + 1}: ${lines[i].trim()}');
          }
        }
      }
    }
    expect(offenders, isEmpty,
        reason: '宪法红线：导出/加密路径出现 entitlement 引用：\n${offenders.join('\n')}');
  });

  test('删除/恢复路径零 entitlement 引用', () {
    final offenders = <String>[];
    for (final rel in protectedFiles) {
      final f = File(rel);
      // CR-C1-008：受保护路径缺失=宪法守卫漂移，必须 FAIL（旧实现 continue 静默放行）
      expect(f.existsSync(), isTrue, reason: '受保护路径缺失=守卫漂移: $rel');
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final code = codeOnly(lines[i]);
        if (mentionsEntitlement(code)) {
          offenders.add('$rel:${i + 1}: ${lines[i].trim()}');
        }
      }
    }
    expect(offenders, isEmpty,
        reason: '宪法红线：删除/恢复路径出现 entitlement 引用：\n${offenders.join('\n')}');
  });

  test('entitlement 模块不反向依赖 export/crypto（防耦合反转）', () {
    final d = Directory('lib/core/entitlement');
    expect(d.existsSync(), isTrue);
    for (final f in d.listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final rel = f.path.replaceAll('\\', '/');
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final code = codeOnly(lines[i]);
        expect(
            code.trim().startsWith('import') &&
                (code.contains('core/export') || code.contains('core/crypto')),
            isFalse,
            reason: '$rel:${i + 1} entitlement 不得依赖隐私本体模块');
      }
    }
  });

  test('守卫自检：受保护目录清单与真实结构同步（防漂移后静默通过）', () {
    // export 模块必须仍含 DataOutlet 抽象（S1.2 的接口若被搬走，本测试提醒更新路径）
    expect(File('lib/core/export/outlet.dart').existsSync(), isTrue);
    expect(File('lib/core/crypto/master_key.dart').existsSync(), isTrue);
    // CR-B9-003：新增保护区必须真实存在，否则"零命中"是假绿
    expect(File('lib/data/trash_dao.dart').existsSync(), isTrue);
  });

  test('守卫自检：合成违例必须被检出、注释提及不得误报（CR-B9-003 正例锚）', () {
    expect(mentionsEntitlement(codeOnly('import "../entitlement/gate.dart";')),
        isTrue);
    expect(mentionsEntitlement(codeOnly('final g = Entitlement.of();')), isTrue);
    expect(mentionsEntitlement(codeOnly('// entitlement 文档性提及不算')),
        isFalse,
        reason: '行注释剥离后不得误报');
  });
}
