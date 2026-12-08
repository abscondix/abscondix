import 'package:abscondix/features/items/photo_store.dart';
import 'package:flutter_test/flutter_test.dart';

/// photo_meta 编解码（切片4）：spec §3 只记文件名/备注，容错历史/损坏数据。
void main() {
  test('encode/parse round-trip：含备注与无备注', () {
    final list = [
      const ItemPhotoMetaEntry(file: 'a.jpg', note: '正面'),
      const ItemPhotoMetaEntry(file: 'b.png'),
    ];
    final json = encodePhotoMeta(list)!;
    final back = parsePhotoMeta(json);
    expect(back.length, 2);
    expect(back[0].file, 'a.jpg');
    expect(back[0].note, '正面');
    expect(back[1].file, 'b.png');
    expect(back[1].note, isNull);
  });

  test('空列表 encode → null（与无照片字段语义一致）', () {
    expect(encodePhotoMeta(const []), isNull);
  });

  test('空备注不序列化（省同步体积）', () {
    final json = encodePhotoMeta([const ItemPhotoMetaEntry(file: 'a.jpg', note: '')])!;
    expect(json, '[{"file":"a.jpg"}]');
  });

  test('parse 容错：null/空白/损坏/非数组/缺 file 一律空列表', () {
    expect(parsePhotoMeta(null), isEmpty);
    expect(parsePhotoMeta(''), isEmpty);
    expect(parsePhotoMeta('   '), isEmpty);
    expect(parsePhotoMeta('not json'), isEmpty);
    expect(parsePhotoMeta('{"file":"x.jpg"}'), isEmpty, reason: '非数组');
    expect(parsePhotoMeta('[{"note":"缺file"}]'), isEmpty, reason: '元素缺 file');
    expect(parsePhotoMeta('[{"file":""}]'), isEmpty, reason: 'file 空串');
    expect(parsePhotoMeta('[1,2]'), isEmpty, reason: '元素非对象');
    expect(parsePhotoMeta('[]'), isEmpty, reason: '空数组');
  });

  test('parse 容错：note/fek 类型畸形降级 null 不抛（CR-B3-003）', () {
    final list = parsePhotoMeta(
        '[{"file":"a.jpg","note":123,"fek":{"x":1}},{"file":"b.jpg","fek":"ok"}]');
    expect(list.length, 2, reason: '畸形字段不丢整条');
    expect(list[0].file, 'a.jpg');
    expect(list[0].note, isNull, reason: '数字 note 降级 null');
    expect(list[0].fek, isNull, reason: '对象 fek 降级 null');
    expect(list[1].fek, 'ok', reason: '合法字段保留');
  });

  test('表单显式清空值 "[]" 与 null 解析等价', () {
    expect(parsePhotoMeta('[]'), parsePhotoMeta(null));
  });
}
