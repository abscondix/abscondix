/// 数据量格式化公共件回归（审查 B2-012/014：manage 域容量换算四处收敛）。
library;

import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/data_size.dart';

void main() {
  test('gbLabel/mibLabel/kibLabel：1024 进制与小数位', () {
    expect(gbLabel(1024 * 1024 * 1024), '1');
    expect(gbLabel(1536 * 1024 * 1024, decimals: 1), '1.5');
    expect(mibLabel(375 * 1024 * 1024), '375');
    expect(mibLabel(1024 * 1024 + 400 * 1024), '1', reason: '整数四舍五入');
    expect(kibLabel(2048), '2');
    expect(kibLabel(1536), '2', reason: '1.5KB 四舍五入为 2');
  });
}
