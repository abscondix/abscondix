/// 规范守卫（2026-09-10）：仓库规范「禁止硬编码」「一切魔法数参数化」
/// 纪律静态化。跑在 VM 的纯文本扫描（不起 UI、不依赖生成物、零新依赖）。
///
/// 规则 1（硬编码 UI 文案）：lib/features/** 内 Text('…')/label:/hintText: 等
///   构造参数位置的字符串字面量含 CJK = 违规——UI 文案一律走 l10n
///   （app_zh.arb 模板 + gen-l10n）。
/// 规则 2（魔法数尺寸，保守档）：SizedBox(height:/width: 数字字面量，0/1 除外)
///   = 违规——间距尺寸一律走 core/config.dart 取参函数（formGap()/rowGap()/…）。
///
/// 两规则均配「存量固化」清单——现状冻结、
/// 新增违规立即红；修复存量涉及布局/文案变更，逐项裁决（见清单内注释）。
/// 豁免机制：①文件级白名单；
/// ②行内 `// lint-ignore: <理由>` 标记（理由不可为空，空理由按违规计）。
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final RegExp _cjk = RegExp(r'[\u3400-\u4dbf\u4e00-\u9fff\uf900-\ufaff]');
final RegExp _uiContext = RegExp(
    r'Text\s*\(|(label|labelText|hintText|helperText|tooltip|semanticLabel)\s*:');
final RegExp _quoted = RegExp("'([^']*)'|\"([^\"]*)\"");
final RegExp _sizedBoxNum =
    RegExp(r'SizedBox\s*\(\s*(height|width)\s*:\s*(\d+(?:\.\d+)?)');
final RegExp _ignoreMark = RegExp(r'lint-ignore:\s*\S');
final RegExp _openParen = RegExp(r'\(');
final RegExp _closeParen = RegExp(r'\)');

/// 逻辑单元（CR-B2-005：跨行构件防漏）：从 [i] 行起，若本行括号未配平则
/// 继续拼接到配平为止（最多 8 行）——`Text(` 与字符串分行书写时，逐行正则
/// 匹配会漏检（多行 `Text(\n '硬编码',\n)` 入库实锚）。
String _logicalUnit(List<String> lines, int i) {
  final sb = StringBuffer();
  var depth = 0;
  var sawOpen = false;
  for (var j = i; j < lines.length && j < i + 8; j++) {
    final code = _stripLineComment(lines[j]);
    sb.writeln(code);
    depth += _openParen.allMatches(code).length;
    depth -= _closeParen.allMatches(code).length;
    if (depth > 0) sawOpen = true;
    if (!sawOpen && depth <= 0) break; // 本行无未配平括号：只查本行
    if (sawOpen && depth <= 0) break;
  }
  return sb.toString();
}

/// 规则 1 文件级豁免（key=仓库内相对路径，value=豁免理由/依据）。
const Map<String, String> _rule1FileExempt = <String, String>{
  // 规范「禁止硬编码→豁免」：中文账单表头匹配模式是业务识别逻辑（切语言不变）
  'lib/features/import/bill_import.dart': '规范豁免：中文账单表头识别模式',
};

/// 规则 1 存量固化（2026-09-11 全库扫描实锚清零——原 2 处已修：export_section
/// 「行」/item_form「图片」已 l10n 化；新键 exportRowsN/photoImageFilter）。
const Map<String, String> _rule1Known = <String, String>{};

/// 规则 2 存量固化（2026-09-11 清零——原 2 处已修：manage_page 24→pageBottomPad()、
/// sync_settings 12→rowGap()）。
const Map<String, String> _rule2Known = <String, String>{};

List<File> _featureDarts() => (Directory('lib/features')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart') && !f.path.endsWith('.g.dart'))
      .toList()
    )..sort((a, b) => a.path.compareTo(b.path));

/// 去掉行尾 // 注释（引号内的 // 不动，如 url 字符串）。
String _stripLineComment(String line) {
  final sb = StringBuffer();
  var inSingle = false, inDouble = false;
  for (var i = 0; i < line.length; i++) {
    final c = line[i];
    if (c == "'" && !inDouble) inSingle = !inSingle;
    if (c == '"' && !inSingle) inDouble = !inDouble;
    if (!inSingle && !inDouble &&
        c == '/' && i + 1 < line.length && line[i + 1] == '/') {
      break;
    }
    sb.write(c);
  }
  return sb.toString();
}

void main() {
  test('规则1：features 内硬编码 CJK UI 文案 = 违规（存量固化外新增即红）', () {
    final fresh = <String>[];
    for (final f in _featureDarts()) {
      final rel = f.path.replaceAll('\\', '/');
      if (_rule1FileExempt.containsKey(rel)) continue;
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final raw = lines[i];
        if (raw.contains('lint-ignore:')) {
          // 行内豁免必须带理由
          if (!_ignoreMark.hasMatch(raw)) {
            fresh.add('$rel:${i + 1} [lint-ignore 缺理由] ${raw.trim()}');
          }
          continue;
        }
        final code = _logicalUnit(lines, i);
        if (!_uiContext.hasMatch(code)) continue;
        for (final m in _quoted.allMatches(code)) {
          final s = m.group(1) ?? m.group(2) ?? '';
          if (!_cjk.hasMatch(s)) continue;
          final cjk = _cjk.allMatches(s).map((x) => x[0]).join();
          final key = '$rel|$cjk';
          if (!_rule1Known.containsKey(key)) {
            fresh.add('$rel:${i + 1} [$key]');
          }
        }
      }
    }
    expect(fresh, isEmpty,
        reason: '新增硬编码 CJK UI 文案（必须走 l10n：app_zh.arb + gen-l10n；\n'
            '确需豁免用行内 // lint-ignore: <理由> 或申报文件级白名单）：\n'
            '${fresh.join('\n')}');
  });

  test('CR-C1-003 守卫自检：已知坏输入必须被扫出（防正则整体失效仍绿）', () {
    // 规则1 原语：UI 上下文 + 含 CJK 字面量 → 必须命中；注释内 → 必须不命中
    const badUi = "Text('测试')";
    expect(_uiContext.hasMatch(_stripLineComment(badUi)), isTrue);
    expect(
        _quoted
            .allMatches(_stripLineComment(badUi))
            .any((m) => _cjk.hasMatch(m.group(1) ?? m.group(2) ?? '')),
        isTrue,
        reason: '扫描器必须能红：已知违规样例未被识别即守卫失效');
    expect(_uiContext.hasMatch(_stripLineComment("// Text('测试')")), isFalse,
        reason: '行注释内样例属文档性提及，不得误报');

    // CR-B2-005：跨行 Text( 必须拼成逻辑单元扫描（逐行匹配=漏检实锚）
    const multiLine = ["Text(", "  '跨行测试',", ")"];
    expect(_logicalUnit(multiLine, 0).contains('跨行测试'), isTrue,
        reason: '跨行构件字符串必须进入扫描单元');
    expect(_uiContext.hasMatch(_logicalUnit(multiLine, 0)), isTrue);
    const commentedMulti = ["// Text(", "// '跨行测试',", "// )"];
    expect(_uiContext.hasMatch(_logicalUnit(commentedMulti, 0)), isFalse,
        reason: '注释内的跨行样例不得误报');
    // 单行构件不吞并下一行（防扫描面无序扩大）
    const oneLine = ["SizedBox(height: 8),", "Text('下一行')"];
    expect(_logicalUnit(oneLine, 0).trim(), 'SizedBox(height: 8),');

    // 规则2 原语：SizedBox 尺寸字面量命中 + 0/1 白名单分支可见
    final m = _sizedBoxNum.firstMatch('SizedBox(height: 12)');
    expect(m, isNotNull);
    expect(m!.group(2), '12');
    expect(_sizedBoxNum.hasMatch('SizedBox(height: 0)'), isTrue,
        reason: '0 亦应匹配（随后走白名单跳过，证明匹配层未失效）');

    // CR-B2-005：跨行 SizedBox 尺寸必须被扫出（逐行匹配=漏检实锚）
    const multiBox = ["SizedBox(", "  width: 44,", ")"];
    final mm = _sizedBoxNum.firstMatch(_logicalUnit(multiBox, 0));
    expect(mm, isNotNull, reason: '跨行尺寸必须进入扫描单元');
    expect(mm!.group(2), '44');
    const commentedBox = ["// SizedBox(", "//   width: 44,", "// )"];
    expect(_sizedBoxNum.hasMatch(_logicalUnit(commentedBox, 0)), isFalse,
        reason: '注释内的跨行样例不得误报');
  });

  test('规则2：SizedBox 尺寸字面量（0/1 白名单外，存量固化外新增即红）', () {
    final fresh = <String>[];
    for (final f in _featureDarts()) {
      final rel = f.path.replaceAll('\\', '/');
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final raw = lines[i];
        if (raw.contains('lint-ignore:')) {
          if (!_ignoreMark.hasMatch(raw)) {
            fresh.add('$rel:${i + 1} [lint-ignore 缺理由] ${raw.trim()}');
          }
          continue;
        }
        final code = _logicalUnit(lines, i);
        for (final m in _sizedBoxNum.allMatches(code)) {
          final dim = m.group(1)!;
          final v = m.group(2)!;
          if (v == '0' || v == '1') continue; // 白名单：占位/发丝缝
          final key = '$rel|$dim|$v';
          if (!_rule2Known.containsKey(key)) {
            fresh.add('$rel:${i + 1} [$key]');
          }
        }
      }
    }
    expect(fresh, isEmpty,
        reason: '新增魔法数尺寸（一律 config.dart 取参函数 formGap()/rowGap()/…；\n'
            '确需豁免用行内 // lint-ignore: <理由>）：\n'
            '${fresh.join('\n')}');
  });
}
