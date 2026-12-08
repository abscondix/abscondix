import 'package:flutter_test/flutter_test.dart';
import 'package:abscondix/core/brand.dart';

void main() {
  group('brandName 形态规则（brand.md §一·五）', () {
    test('display=首字母大写', () {
      expect(brandName(BrandUse.display), 'Abscondix');
    });
    test('identifier=全小写', () {
      expect(brandName(BrandUse.identifier), 'abscondix');
    });
    test('wordmark=全大写', () {
      expect(brandName(BrandUse.wordmark), 'ABSCONDIX');
    });
    test('三种形态同源（只改 _kBrand 一处即可整体换名）', () {
      final d = brandName(BrandUse.display);
      expect(d.toLowerCase(), brandName(BrandUse.identifier));
      expect(d.toUpperCase(), brandName(BrandUse.wordmark));
    });
  });
}
