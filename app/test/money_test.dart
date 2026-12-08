import 'package:abscondix/core/money.dart';
import 'package:flutter_test/flutter_test.dart';

/// AC-1 关键链路：录入 '0.10'+'0.20' → 10分+20分 → 合计 30 分 → 展示 '0.30'
/// 解析（parseYuanToCents）与展示（formatCents）必须无浮点参与。
void main() {
  group('formatCents 分→元展示', () {
    test('常规', () {
      expect(formatCents(1234), '12.34');
      expect(formatCents(5), '0.05');
      expect(formatCents(100), '1.00');
      expect(formatCents(0), '0.00');
    });

    test('负数（结余用）', () {
      expect(formatCents(-45), '-0.45');
      expect(formatCents(-1234), '-12.34');
    });

    test('大金额不失真（整数运算，无浮点）', () {
      expect(formatCents(900719925474), '9007199254.74');
    });
  });

  group('parseYuanToCents 元→分解析', () {
    test('AC-1 直测：0.10 + 0.20 = 30 分', () {
      final a = parseYuanToCents('0.10');
      final b = parseYuanToCents('0.20');
      expect(a, 10);
      expect(b, 20);
      expect(a! + b!, 30, reason: '绝无 0.30000000001');
    });

    test('合法输入', () {
      expect(parseYuanToCents('12.34'), 1234);
      expect(parseYuanToCents('12.3'), 1230);
      expect(parseYuanToCents('12'), 1200);
      expect(parseYuanToCents('12.'), 1200);
      expect(parseYuanToCents('.5'), 50);
      expect(parseYuanToCents(' 9.99 '), 999, reason: '首尾空白容忍');
      expect(parseYuanToCents('0'), 0);
    });

    test('非法输入返回 null', () {
      expect(parseYuanToCents(''), isNull);
      expect(parseYuanToCents('   '), isNull);
      expect(parseYuanToCents('.'), isNull, reason: '无整数也无小数');
      expect(parseYuanToCents('abc'), isNull);
      expect(parseYuanToCents('12.345'), isNull, reason: '超过两位小数');
      expect(parseYuanToCents('-5'), isNull, reason: '金额恒正，方向由 kind 决定');
      expect(parseYuanToCents('+5'), isNull);
      expect(parseYuanToCents('1,234'), isNull);
      expect(parseYuanToCents('１２'), isNull, reason: '全角数字拒绝');
      expect(parseYuanToCents('1e3'), isNull);
    });
  });

  group('往返一致', () {
    test('parse → format 回到原字符串（两位小数场景）', () {
      for (final s in ['0.10', '12.34', '999.99', '0.00']) {
        expect(formatCents(parseYuanToCents(s)!), s);
      }
    });
  });

  test('parseYuanToCents 负数（allowNegative，期初/负债场景）', () {
    expect(parseYuanToCents('-100', allowNegative: true), -10000);
    expect(parseYuanToCents('-0.5', allowNegative: true), -50);
    expect(parseYuanToCents('100', allowNegative: true), 10000);
    expect(parseYuanToCents('-', allowNegative: true), isNull);
    expect(parseYuanToCents('-100'), isNull, reason: '默认金额恒正，负号非法');
  });
}
