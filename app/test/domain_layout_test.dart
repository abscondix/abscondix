/// 域格布局服务（件⑤）纯逻辑验收：apply 重排/滤隐/未知补尾/全隐回退，
/// 默认格解析，meta 单键 roundtrip（他域不动），损坏 JSON 容错。
library;

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/domain_layout.dart';
import 'package:abscondix/data/app_db.dart';

void main() {
  late AppDb db;
  setUp(() {
    db = AppDb.test(NativeDatabase.memory());
    addTearDown(db.close);
  });

  group('applyTabs', () {
    test('null 布局=默认全量序', () {
      expect(applyTabs(['a', 'b', 'c'], null), ['a', 'b', 'c']);
    });

    test('order 重排 + off 滤隐', () {
      const layout = DomainLayout(order: ['c', 'a', 'b'], off: {'b'});
      expect(applyTabs(['a', 'b', 'c'], layout), ['c', 'a']);
    });

    test('未知 id 补尾（版本演进：布局记录缺新格）', () {
      const layout = DomainLayout(order: ['a'], off: {'b'});
      expect(applyTabs(['a', 'b', 'c', 'd'], layout), ['a', 'c', 'd'],
          reason: 'd 是新格未记录=补尾；b 显式隐藏');
    });

    test('全隐回退全量（防把域锁死）', () {
      const layout = DomainLayout(order: ['a', 'b', 'c'], off: {'a', 'b', 'c'});
      expect(applyTabs(['a', 'b', 'c'], layout), ['a', 'b', 'c']);
    });
  });

  group('resolveDefaultTab', () {
    test('合法且可见=布局默认；被隐藏/非法=回落首个可见', () {
      const l1 = DomainLayout(order: ['a', 'b'], off: {}, defaultTab: 'b');
      expect(resolveDefaultTab(['a', 'b'], l1), 'b');
      const l2 = DomainLayout(order: ['a', 'b'], off: {'b'}, defaultTab: 'b');
      expect(resolveDefaultTab(['a'], l2), 'a',
          reason: '默认格被隐藏=回落首个可见');
      expect(resolveDefaultTab(['x'], null), 'x', reason: '无布局=首格');
    });
  });

  group('meta 持久化', () {
    test('布局 roundtrip：单键整存，他域不动', () async {
      await saveDomainLayout(db, 'health',
          const DomainLayout(order: ['meds', 'care', 'metrics'], off: {'metrics'}, defaultTab: 'care'));
      final r = await readDomainLayout(db, 'health');
      expect(r?.order, ['meds', 'care', 'metrics']);
      expect(r?.off, {'metrics'});
      expect(r?.defaultTab, 'care');
      // 他域
      expect(await readDomainLayout(db, 'today'), isNull);
      await saveDomainLayout(db, 'today',
          const DomainLayout(order: ['a', 'b'], off: {}));
      expect((await readDomainLayout(db, 'health'))?.defaultTab, 'care',
          reason: '他域写入不动本域');
    });

    test('最近格 roundtrip + last 不在可见格（调用方判 contains 回落默认）',
        () async {
      await saveLastTab(db, 'health', 'care');
      expect(await readLastTab(db, 'health'), 'care');
      expect(await readLastTab(db, 'today'), isNull);
      await saveLastTab(db, 'today', 'forget');
      expect(await readLastTab(db, 'health'), 'care');
    });

    test('损坏 JSON 容错=默认（null）', () async {
      await db.setMeta('domain_layout', '{broken');
      expect(await readDomainLayout(db, 'health'), isNull);
      await db.setMeta('domain_last_tab', 'not-json');
      expect(await readLastTab(db, 'health'), isNull);
    });
  });
}
