/// 表单弹层键盘遮挡守卫（2026-10-15 用户实锚根治批）：
/// AlertDialog 含 TextField 而缺少 viewInsets padding → 弹层在键盘弹出时
/// 压缩内容、首字段 label 上浮被裁（「地点名称上半部分看不见」实锚）。
/// 修复模式=AlertDialog 外包
/// `Padding(padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom))`。
/// 本守卫扫描 lib/ 源码级检测（AST 级太重——文本模式已够精确）。
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('规则：含 TextField 的 showDialog 弹层必须有 viewInsets 防键盘遮挡', () {
    final violations = <String>[];
    final dir = Directory('lib');
    for (final f in dir.listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart')) continue;
      if (f.path.contains('prototype') || f.path.contains('admin')) continue;
      final s = f.readAsStringSync();
      if (!s.contains('showDialog') || !s.contains('TextField')) continue;
      if (s.contains('viewInsets')) continue; // 已有防护
      // 确认 showDialog 块内确有 TextField（粗略同文件检查已足够——
      // 一个文件有 TextField 且有 showDialog 而完全没有 viewInsets 即违规）
      violations.add(f.path);
    }
    expect(violations, isEmpty,
        reason: '以下弹层含 TextField 但无 viewInsets 防护（键盘弹出时内容被'
            '压缩/遮挡——包 Padding(viewInsets.bottom) 或用统一弹层件）：\n'
            '  ${violations.join('\n  ')}');
  });
}
