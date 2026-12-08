/// 语义文字样式五档（2026-10-06 UI/UX 统一批，项目决策）钉死测试：
/// 字号档位 × 行高档位 × 色调 token 的组合契约——任何人改组合体感
/// （全局字号/行高/对比度）只需改 theme.dart 一处，本测试锁住映射不漂。
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/config.dart';
import 'package:abscondix/core/theme.dart';

void main() {
  testWidgets('五档语义样式：字号×行高×色 token 契约', (tester) async {
    late BuildContext ctx;
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: [DesignTokens.dark]),
      builder: (_, child) => Builder(
        builder: (c) {
          ctx = c;
          return child ?? const SizedBox.shrink();
        },
      ),
      home: const SizedBox.shrink(),
    ));

    expect(textTitle(ctx).fontSize, fontSizeTitle());
    expect(textTitle(ctx).height, lineHeightTight());
    expect(textTitle(ctx).color, ctx.tokens.textPrimary);

    expect(textSubtitle(ctx).fontSize, fontSizeMd());
    expect(textSubtitle(ctx).height, lineHeightNormal());
    expect(textSubtitle(ctx).color, ctx.tokens.textSecondary);

    expect(textBody(ctx).fontSize, fontSizeBase());
    expect(textBody(ctx).height, lineHeightRelaxed());
    expect(textBody(ctx).color, ctx.tokens.textPrimary);

    expect(textBodySecondary(ctx).fontSize, fontSizeBase());
    expect(textBodySecondary(ctx).height, lineHeightRelaxed());
    expect(textBodySecondary(ctx).color, ctx.tokens.textSecondary);

    expect(textCaption(ctx).fontSize, fontSizeSm());
    expect(textCaption(ctx).height, lineHeightNormal());
    expect(textCaption(ctx).color, ctx.tokens.textTertiary);
  });
}
