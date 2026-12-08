/// 保险库门判定回归（审查 B5-011）：keyReady 从死参数改兜底门——
/// 会话内 E2EE 密钥被锁（自动锁/事件链重置）而 `_unlockedThisSession`
/// 仍为真时，必须回锁门；E2EE 关闭时不锁（与全库明文边界一致）。
library;

import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/features/vault/vault_page.dart';

void main() {
  test('保险库门判定真值表：session 标志 ∨ keyReady 兜底（审查 B5-011）', () {
    expect(
        vaultGateLocked(
            e2eeOn: false, keyReady: true, unlockedThisSession: false),
        isFalse,
        reason: 'E2EE 未启用不锁（明文库边界）');
    expect(
        vaultGateLocked(
            e2eeOn: true, keyReady: true, unlockedThisSession: false),
        isTrue,
        reason: '本 session 尚未解锁');
    expect(
        vaultGateLocked(
            e2eeOn: true, keyReady: true, unlockedThisSession: true),
        isFalse,
        reason: '已解锁且密钥在手放行');
    expect(
        vaultGateLocked(
            e2eeOn: true, keyReady: false, unlockedThisSession: true),
        isTrue,
        reason: '旧实现漏此兜底：会话内密钥被锁必须回锁门（无钥可读=假明文风险）');
  });
}
