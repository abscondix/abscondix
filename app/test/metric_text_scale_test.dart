/// 动态字号变更复现（2026-09-29 验收批线索）：用户手机实测——先录的指标行
/// 不跟随系统字体变大，后录的行正常，编辑旧行后恢复。两种假说：
/// A）trailing FittedBox 限宽钳制（长数值已顶满 maxWidth，字体放大被 scaleDown
///     吃掉——只影响数值文本，title 应正常变大）；
/// B）整行陈旧渲染（title 也不变——平台配置变更未触发重建）。
/// 本测试中途切 textScale 并量测渲染尺寸，用事实判别。
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/main.dart';
import 'helpers.dart';
import 'narrow_smoke_test.dart' show narrowViewport;
import 'widget_test.dart' show navTab;

void main() {
  late AppDb db;
  late ProviderContainer container;

  setUp(() async {
    (db, container) = await bootTestEnv(healthConsent: true);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  testWidgets('指标行中途改字号：title/长数值/短数值各自渲染尺寸跟踪', (tester) async {
    const t = '2026-09-01T00:00:00.000Z';
    await db.rs.put('health_metrics', {
      'uuid': 'ts-long-1',
      'owner_id': 'me',
      'date': '2026-09-01',
      'type': '血压',
      'value': '120/80 mmHg 偏高注意复查（长数值测试）',
      'deleted': false,
      'created_at': t,
      'updated_at': t,
    });
    await db.rs.put('health_metrics', {
      'uuid': 'ts-short-1',
      'owner_id': 'me',
      'date': '2026-09-02',
      'type': '体重',
      'value': '65.5',
      'deleted': false,
      'created_at': t,
      'updated_at': t,
    });

    narrowViewport(tester, width: 390, scale: 1.0);
    await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const AbscondixApp()));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    await tester.tap(navTab('健康'));
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    // P3 域批：TabBar→DtSegmented 统一件（四格零文案同 label）
    await tester.tap(find.text('指标'));
    await tester.pumpAndSettle(const Duration(milliseconds: 500));

    // 渲染尺寸采集：数值 Text（限宽 wrap 后以高度测跟随性）与 title Text
    double longValH() => tester.getSize(find.textContaining('120/80').first).height;
    double shortValH() => tester.getSize(find.text('65.5').first).height;
    double titleLong() => tester.getSize(find.text('血压').first).height;

    final before = (longValH(), shortValH(), titleLong());
    expect(before.$3, greaterThan(0), reason: '基线：title 已渲染');

    // 中途切系统字号（模拟用户从系统设置调大后回到 App）
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    await tester.pumpAndSettle(const Duration(milliseconds: 500));

    final after = (longValH(), shortValH(), titleLong());
    // 事实输出（验收纪律：原始数据先行，判读见断言）
    // ignore: avoid_print
    print('尺寸跟踪[390px]：长数值高 ${before.$1}->${after.$1}，'
        '短数值高 ${before.$2}->${after.$2}，title高 ${before.$3}->${after.$3}');

    // 判别：title 必须跟随（排除整行陈旧渲染=假说B）
    expect(after.$3, greaterThan(before.$3 * 1.15),
        reason: 'title 应随字号放大（若不变=整行陈旧渲染，另查平台链路）');
    // 短数值（未触顶）应放大
    expect(after.$2, greaterThan(before.$2 * 1.15),
        reason: '短数值未触 maxWidth，应完整放大');
    // 长数值（两行 wrap）：字号真实跟随——高度显著放大（钉死回归锚）
    expect(after.$1, greaterThan(before.$1 * 1.15),
        reason: '长数值改 wrap 后应随字号放大（scaleDown 钉死回归）');
  });
}
