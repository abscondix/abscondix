/// 统一行副标题+共享徽章回归锚（2026-10-01 真机验收批根治件）。
///
/// 旧模式：徽章 = `Text.rich` 尾部 WidgetSpan + `maxLines:1 + ellipsis`——
/// 正文一长徽章被省略号吃掉（真机实锚：物品副标题「分类　状态　价格」与
/// 未来日程「日期 · 时刻 · 还有N天 · 重复」场景下共享标识不可见）。
///
/// 本组钉死三件事（布局级断言，非仅 find.text）：
/// ①徽章永远完整渲染：独立行 + RenderParagraph 未超行（didExceedMaxLines）
/// ②长正文仍在截断（压力前提成立——证明①不是因为没有触发截断条件）
/// ③私有自有行零占位（无徽章时与旧版单行渲染一致）
library;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/features/groups/providers.dart';
import 'package:abscondix/features/groups/shared_badge.dart';
import 'package:abscondix/l10n/app_localizations.dart';

void main() {
  // 物品类长副标题（真机实锚场景：分类+状态+价格全满）
  const longText =
      '电子设备　全新未拆封 iPhone 17 Pro Max 256GB 深空黑 国行双卡全网通　¥9,999';
  const myUid = 'u_me_12345678';
  const otherOwner = 'u_owner_aa';

  Future<void> boot(WidgetTester tester,
      {required String? groupId, required String? ownerId}) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [myUserIdProvider.overrideWith((ref) async => myUid)],
      child: MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ListView(children: [
            ListTile(
              title: const Text('行标题'),
              subtitle: SharedRowSubtitle(
                  text: longText, groupId: groupId, ownerId: ownerId),
            ),
          ]),
        ),
      ),
    ));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
  }

  /// RenderParagraph 是否发生行截断（ellipsize）——布局级「文字被截」判定。
  /// Flutter 3.47 无公开 textPainter：用同参 TextPainter 复算布局等价判定。
  bool exceededLines(WidgetTester tester, Finder f) {
    final rp = tester.renderObject<RenderParagraph>(f);
    final tp = TextPainter(
      text: rp.text,
      textDirection: TextDirection.ltr,
      maxLines: rp.maxLines,
    )..layout(maxWidth: rp.constraints.maxWidth);
    return tp.didExceedMaxLines;
  }

  testWidgets('共享行·窄屏长正文：徽章完整渲染且独立成行（旧模式必FAIL锚）',
      (tester) async {
    await boot(tester, groupId: 'g_testgroup', ownerId: otherOwner);

    // 压力前提：长正文确实被截断（若此断言失败说明测试没触发旧缺陷条件）
    final body = find.text(longText);
    expect(body, findsOneWidget);
    expect(exceededLines(tester, body), isTrue,
        reason: '压力前提失效：320px 下该长文本应被 ellipsis（否则测试无效）');

    // 徽章完整渲染：组短标识（groupsProvider 离线回落=gid 前 8 位）+ owner 标识
    final badge = find.text('g_testgr');
    expect(badge, findsOneWidget);
    expect(exceededLines(tester, badge), isFalse, reason: '徽章不得被截断');

    // 独立成行（判别性断言）：徽章顶必须 ≥ 正文**盒底**（旧模式徽章与正文
    // 同行=徽章顶==正文顶<正文底，此断言必 FAIL——测试对旧缺陷有牙）
    final bodyRect = tester.getRect(body);
    final badgeRect = tester.getRect(badge);
    expect(badgeRect.top, greaterThanOrEqualTo(bodyRect.bottom));
    // 横向完整：徽章右缘不得越出视口（旧模式行溢出时徽章被画到裁剪区外）
    expect(badgeRect.right, lessThanOrEqualTo(320));

    // 无布局溢出异常
    expect(tester.takeException(), isNull);
  });

  testWidgets('他人行无组：owner 标识仍完整渲染', (tester) async {
    await boot(tester, groupId: null, ownerId: otherOwner);
    final owner = find.textContaining('来自 ');
    expect(owner, findsOneWidget);
    expect(exceededLines(tester, owner), isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('组色稳定哈希：同一 gid 固定取色（FNV-1a，审查 B1 P3）',
      (tester) async {
    await boot(tester, groupId: 'g_testgroup', ownerId: otherOwner);
    final dot = tester.widget<Container>(find.byWidgetPredicate((w) =>
        w is Container &&
        w.decoration is BoxDecoration &&
        (w.decoration as BoxDecoration).shape == BoxShape.circle));
    final color = (dot.decoration as BoxDecoration).color;
    // FNV-1a('g_testgroup')=0xce9639b6 → 调色板[6]=0xFF4E342E——钉死跨端/
    // 跨版本稳定（旧实现 String.hashCode 会漂移，此断言即证伪）。
    expect(color, const Color(0xFF4E342E));
  });

  testWidgets('私有自有行：零徽章零占位（单行渲染与旧版一致）', (tester) async {
    await boot(tester, groupId: null, ownerId: null);
    expect(find.byType(SharedRowBadge), findsNothing);
    expect(find.text(longText), findsOneWidget);
    expect(exceededLines(tester, find.text(longText)), isTrue); // 仍单行截断
    expect(tester.takeException(), isNull);
  });
}
