/// 版本比较纯函数（2026-09-19 检查更新）。
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:abscondix/core/version.dart';

void main() {
  group('AppVersion.parse', () {
    test('合法形式：带/不带构建号', () {
      expect(AppVersion.parse('1.9.5+27')!.toString(), '1.9.5+27');
      expect(AppVersion.parse('1.9.6')!.build, 0);
      expect(AppVersion.parse(' 2.0.0+1 '), isNotNull);
    });

    test('非法/空 → null', () {
      expect(AppVersion.parse(''), isNull);
      expect(AppVersion.parse('dev'), isNull);
      expect(AppVersion.parse('1.9'), isNull);
      expect(AppVersion.parse('1.9.5+'), isNull);
      expect(AppVersion.parse('1.9.5+x'), isNull);
      expect(AppVersion.parse('a.b.c'), isNull);
    });
  });

  group('isNewerVersion', () {
    test('主/次/补丁/build 逐级比较', () {
      expect(isNewerVersion('1.9.5+27', '1.9.5+28'), isTrue);
      expect(isNewerVersion('1.9.5+27', '1.9.6'), isTrue);
      expect(isNewerVersion('1.9.5+27', '1.10.0'), isTrue);
      expect(isNewerVersion('1.9.5+27', '2.0.0'), isTrue);
      expect(isNewerVersion('1.9.5+27', '1.9.5+27'), isFalse);
      expect(isNewerVersion('1.9.5+27', '1.9.4+99'), isFalse);
    });

    test('dev/非法不误报', () {
      expect(isNewerVersion('dev', '1.9.6'), isFalse);
      expect(isNewerVersion('1.9.5+27', ''), isFalse);
    });
  });
}
