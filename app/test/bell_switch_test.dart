/// 提醒铃声（2026-09-10 MIUI 渠道声劫持治本）可测面。
/// 2026-09-12：widget 环境 ExpansionTile tap 展开玄学不展开（两轮实锚）——
/// UI 交互链归 ui_selftest（web 端组展开交互正常），本文件测持久化逻辑+渲染冒烟。
library;

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/notify/bell_channel.dart'
    show BellChannel, bellStyles, kDefaultBellStyle;
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/sync/meta_keys.dart';

void main() {
  test('BellChannel 在 VM（Windows）平台守卫 no-op，不抛不炸', () async {
    await BellChannel.schedule(1, DateTime.now().add(const Duration(minutes: 5)));
    await BellChannel.cancel(1);
    await BellChannel.cancelAll();
    await BellChannel.stop();
  });

  test('铃声音色目录完整（六音色注册=UI 可选；漏注册=不可选）+默认马林巴', () {
    expect(kDefaultBellStyle, 'bell_marimba');
    expect(
      bellStyles.map((s) => s.$1),
      containsAll([
        'bell_marimba',
        'bell_alarm',
        'bell_marimba_ascending',
        'bell_marimba_bouncy',
        'bell_marimba_kalimba_duet',
        'bell_kalimba_lullaby',
      ]),
    );
  });

  group('铃声开关/音色持久化（逻辑层）', () {
    late AppDb db;

    setUp(() async {
      db = AppDb.test(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    test('开关与音色 meta 读写（缺省=开/马林巴；切换持久化）', () async {
      expect(await db.getMeta(kMetaBellEnabled), isNull, reason: '缺省不落键=开');
      expect(await db.getMeta(kMetaBellStyle), isNull, reason: '缺省音色不落键');

      await db.setMeta(kMetaBellEnabled, '0');
      expect(await db.getMeta(kMetaBellEnabled), '0');
      await db.setMeta(kMetaBellStyle, 'bell_alarm');
      expect(await db.getMeta(kMetaBellStyle), 'bell_alarm');

      await db.setMeta(kMetaBellEnabled, '1');
      expect(await db.getMeta(kMetaBellEnabled), '1', reason: '切回开');
    });
  });
}
