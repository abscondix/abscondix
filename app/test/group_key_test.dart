import 'package:abscondix/core/crypto/group_key.dart';
import 'package:abscondix/core/crypto/key_vault.dart';
import 'package:abscondix/core/crypto/master_key.dart';
import 'package:flutter_test/flutter_test.dart';

/// 批3 家庭共享组密钥：GDEK 生成 + 两种信封（个人 DEK 裹 / 邀请码裹）+ 字段引擎。
/// Argon2 轻参数提速（信封自记录参数，解包按信封重放）。
MasterKeyService _svc() => MasterKeyService(
      MemoryKeyVault(),
      argon2Memory: 16 * 1024,
      argon2Iters: 1,
      argon2Par: 1,
    );

void main() {
  group('GroupKeyService', () {
    test('生成 GDEK：64 字符 hex，两次随机不重复', () {
      final a = GroupKeyService.generateGdekHex();
      final b = GroupKeyService.generateGdekHex();
      expect(a.length, 64);
      expect(a, isNot(b));
      expect(RegExp(r'^[0-9a-f]{64}$').hasMatch(a), isTrue);
    });

    test('邀请码：12 位防混淆字母表', () {
      final code = GroupKeyService.newInviteCode();
      expect(code.length, 12);
      expect(RegExp(r'^[ABCDEFGHJKMNPQRSTUVWXYZ23456789]{12}$').hasMatch(code), isTrue);
    });

    test('个人 DEK 裹/解 GDEK roundtrip；密文不含明文', () async {
      final mk = _svc();
      await mk.setup('passphrase-123');
      final keys = GroupKeyService(mk);
      final gdek = GroupKeyService.generateGdekHex();
      final sealed = await keys.wrapGdekUnderDek(gdek);
      expect(sealed.contains(gdek), isFalse);
      expect(await keys.unwrapGdekUnderDek(sealed), gdek);
    });

    test('邀请码裹/解 roundtrip；错码解包抛异常', () async {
      final mk = _svc();
      await mk.setup('passphrase-123');
      final keys = GroupKeyService(mk);
      final gdek = GroupKeyService.generateGdekHex();
      final code = GroupKeyService.newInviteCode();
      final sealed = await keys.wrapGdekUnderCode(gdek, code);
      expect(sealed.contains(gdek), isFalse);
      expect(await keys.unwrapGdekUnderCode(sealed, code), gdek);
      expect(() => keys.unwrapGdekUnderCode(sealed, 'WRONGCODE22'),
          throwsA(isA<GroupKeyException>()));
    });

    test('cipherForGdek：共享行字段加解密 roundtrip', () async {
      final mk = _svc();
      await mk.setup('passphrase-123');
      final keys = GroupKeyService(mk);
      final gdek = GroupKeyService.generateGdekHex();
      final cipher = await keys.cipherForGdek(gdek);
      final sealed = await cipher.seal({'amount': 1234, 'note': '家庭午饭'});
      expect(await cipher.open(sealed), {'amount': 1234, 'note': '家庭午饭'});
    });

    test('他人 DEK 无法解本机组信封（跨密钥隔离）', () async {
      final mk1 = _svc();
      await mk1.setup('passphrase-123');
      final mk2 = _svc();
      await mk2.setup('passphrase-456');
      final gdek = GroupKeyService.generateGdekHex();
      final sealed = await GroupKeyService(mk1).wrapGdekUnderDek(gdek);
      expect(() => GroupKeyService(mk2).unwrapGdekUnderDek(sealed),
          throwsA(isA<GroupKeyException>()));
    });
  });
}
