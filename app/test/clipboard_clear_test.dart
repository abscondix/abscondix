/// CR-B5-001 真机修复回归（2026-10-05 Redmi K30 Pro 实测复现）：
/// Android 10+ 后台读取剪贴板被系统拦截（getData→null），旧「仍是该内容才清」
/// 条件永不成立 → 密码残留。新判据：读回相同或被拦（null）/异常都清。
library;

import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/ui.dart' show shouldClearClipboard;

void main() {
  test('剪贴板自清判定：相同或被拦(null)必清；读到他人新内容才保留', () {
    expect(shouldClearClipboard('secret-123', 'secret-123'), isTrue);
    expect(shouldClearClipboard(null, 'secret-123'), isTrue,
        reason: '真机实锚：后台读取被拦返回 null，必须仍清');
    expect(shouldClearClipboard('user-new-copy', 'secret-123'), isFalse,
        reason: '前台读到用户后来复制的内容：不误清');
    expect(shouldClearClipboard('', 'secret-123'), isFalse);
  });
}
