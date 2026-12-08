import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/crypto/bip39.dart';

const _enZero =
    'abandon abandon abandon abandon abandon abandon abandon abandon '
    'abandon abandon abandon about';
const _en7f =
    'legal winner thank year wave sausage worth useful legal winner thank yellow';
const _en80 =
    'letter advice cage absurd amount doctor acoustic avoid letter advice cage above';
const _zhZero = '的 的 的 的 的 的 的 的 的 的 的 在';
const _zh7f = '枪 疫 霉 尝 俩 闹 饿 贤 枪 疫 霉 卿';
const _zh80 = '壤 对 据 人 三 谈 我 表 壤 对 据 不';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('词表：en / zh-Hans 各 2048 词且无重复', () async {
    for (final lang in Bip39.supportedLanguages) {
      final wl = await Bip39.load(lang);
      expect(wl.words.length, 2048, reason: lang);
      expect(wl.words.toSet().length, 2048, reason: lang);
    }
  });

  test('BIP39 官方向量：en', () async {
    final wl = await Bip39.load('en');
    expect(Bip39.fromEntropy(List.filled(16, 0), wl), _enZero);
    expect(Bip39.fromEntropy(List.filled(16, 0x7f), wl), _en7f);
    expect(Bip39.fromEntropy(List.filled(16, 0x80), wl), _en80);
  });

  test('BIP39 官方向量：zh-Hans（单字空格连接）', () async {
    final wl = await Bip39.load('zh-Hans');
    expect(Bip39.fromEntropy(List.filled(16, 0), wl), _zhZero);
    expect(Bip39.fromEntropy(List.filled(16, 0x7f), wl), _zh7f);
    expect(Bip39.fromEntropy(List.filled(16, 0x80), wl), _zh80);
  });

  test('英文输入归一化：大小写/多余空白/序号标点', () async {
    final input = '  1. ABANDON   2、abandon\t3: abandon '
        '4. abandon 5. abandon 6. abandon 7. abandon 8. abandon '
        '9. abandon 10. abandon 11. abandon 12. about  ';
    expect(await Bip39.normalize(input), _enZero);
  });

  test('中文输入归一化：无空格/带序号均可', () async {
    final noSpace = _zhZero.replaceAll(' ', '');
    expect(await Bip39.normalize(noSpace, lang: 'zh-Hans'), _zhZero);
    final numbered = '1.的 2.的 3.的 4.的 5.的 6.的 7.的 8.的 9.的 10.的 11.的 12.在';
    expect(await Bip39.normalize(numbered, lang: 'zh-Hans'), _zhZero);
  });

  test('校验和：改词/换序/少词/词表外必失败', () async {
    expect(await Bip39.validate(_enZero), isTrue);
    // 末词换成另一个词表内词（校验和必不匹配）
    final badChecksum = _enZero.replaceFirst('about', 'abandon');
    expect(await Bip39.validate(badChecksum), isFalse);
    // 换序（用前两词不同的向量，避免相同词换序=无变化）
    final parts = _en7f.split(' ');
    final swapped = [...parts];
    final tmp = swapped[0];
    swapped[0] = swapped[1];
    swapped[1] = tmp;
    expect(await Bip39.validate(swapped.join(' ')), isFalse);
    // 少词
    expect(await Bip39.validate(parts.take(11).join(' ')), isFalse);
    // 词表外
    expect(
        await Bip39.validate(
            'hello abandon abandon abandon abandon abandon abandon abandon '
            'abandon abandon abandon about'),
        isFalse);
  });

  test('生成：12 词、可校验、语言可检测', () async {
    final en = await Bip39.generate(lang: 'en');
    expect(en.split(' ').length, 12);
    expect(await Bip39.validate(en), isTrue);
    expect(Bip39.detectLanguage(en), 'en');

    final zh = await Bip39.generate(lang: 'zh-Hans');
    expect(zh.split(' ').length, 12);
    expect(await Bip39.validate(zh, lang: 'zh-Hans'), isTrue);
    expect(Bip39.detectLanguage(zh), 'zh-Hans');
  });
}
