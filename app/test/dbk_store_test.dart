/// DBK 密钥物化（审查 CR-A1a-008）：损坏值必须拒绝覆盖（否则旧加密库永久
/// 打不开且无副本）；合法值原样返回；缺失才生成。
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:abscondix/core/crypto/dbk_store.dart';

void main() {
  final valid = List.filled(32, 'ab').join(); // 64 hex

  test('CR-A1a-008 损坏值拒绝覆盖：长度异常/非 hex → StateError（不再静默重建）', () {
    expect(() => DbkStore.materialize('abcd', () => fail('不得生成')),
        throwsA(isA<StateError>()));
    expect(
        () => DbkStore.materialize(List.filled(32, 'zz').join(), () => fail('不得生成')),
        throwsA(isA<StateError>()));
    expect(() => DbkStore.materialize('', () => fail('不得生成')),
        throwsA(isA<StateError>()));
  });

  test('合法值原样返回；缺失才生成并落库', () {
    expect(DbkStore.materialize(valid, () => fail('不得生成')), valid);
    expect(DbkStore.materialize(null, () => valid), valid);
  });
}
