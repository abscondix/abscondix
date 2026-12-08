/// l10n zh/en 一致性护栏（P2，2026-09-27）：gen-l10n 只保语法不保语义——
/// ① 键集等值：en 缺键=运行时回落 zh（英文用户见中文）；zh 缺键=gen 报错
///    （gen 以 zh 为基准），但 en 多出的死键会静默堆积
/// ② 占位符等值：同一键两语言 {param} 集必须一致——参数名拼错=运行时
///    格式化异常（gen 不校验跨语言）
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> _load(String f) =>
    (jsonDecode(File(f).readAsStringSync()) as Map<String, Object?>)
      ..removeWhere((k, _) => k.startsWith('@'));

Set<String> _params(String v) =>
    RegExp(r'\{([a-zA-Z]+)\}').allMatches(v).map((m) => m.group(1)!).toSet();

void main() {
  final zh = _load('lib/l10n/app_zh.arb');
  // 2026-11-30 五语言批（ru/id/it/tr/pl）起：护栏从 zh/en 对扩为
  // **全部 arb 文件对 zh** 的三重校验（键集/占位符/非空）——新增语言
  // 漏键或占位符漂移在测试层即红，不再依赖人眼比对。
  final langs = <String, Map<String, Object?>>{};
  for (final f in Directory('lib/l10n').listSync().whereType<File>()) {
    final m = RegExp(r'app_([a-z]{2})\.arb$').firstMatch(f.path);
    if (m == null || m.group(1) == 'zh') continue;
    langs[m.group(1)!] = _load(f.path);
  }
  test('l10n：五语言批交付（en+ru/id/it/tr/pl 全部在列）', () {
    expect(langs.keys, containsAll(['en', 'ru', 'id', 'it', 'tr', 'pl']),
        reason: '五语言批交付后应至少含 en+ru/id/it/tr/pl');
  });

  test('l10n：全部语言键集与 zh 完全等值（无缺键无死键）', () {
    for (final e in langs.entries) {
      final l = e.key, d = e.value;
      final zhOnly = zh.keys.toSet().difference(d.keys.toSet());
      final lOnly = d.keys.toSet().difference(zh.keys.toSet());
      expect(zhOnly, isEmpty, reason: '$l 缺键（该语用户将回落中文，前 20）：${zhOnly.take(20).toList()}');
      expect(lOnly, isEmpty, reason: '$l 死键（zh 已删 $l 残留）：$lOnly');
    }
  });

  test('l10n：占位符跨语言一致', () {
    final bad = <String>[];
    for (final e in langs.entries) {
      for (final k in zh.keys) {
        final a = _params('${zh[k]}');
        final b = _params('${e.value[k] ?? ''}');
        if (!a.containsAll(b) || !b.containsAll(a)) bad.add('${e.key}.$k: zh$a ${e.key}$b');
      }
    }
    expect(bad, isEmpty, reason: '占位符漂移（运行时格式化将异常）：${bad.take(10).toList()}');
  });

  test('l10n：值非空（空串键=界面裸露）', () {
    final empty = <String>[];
    for (final e in langs.entries) {
      empty.addAll(e.value.entries
          .where((x) => '${x.value}'.trim().isEmpty)
          .map((x) => '${e.key}.${x.key}'));
    }
    expect(empty, isEmpty, reason: '空值键：${empty.take(10).toList()}');
  });
}
