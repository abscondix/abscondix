/// 单标签拦截页（2026-10-25 Web Locks 批）：第二标签锁被占时的引导页——
/// 独立 MaterialApp（不建 container/不开库，l10n 仍可用）。
library;

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import 'config.dart';
import 'theme.dart';

class AnotherTabPage extends StatelessWidget {
  const AnotherTabPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(builder: (ctx) {
        final l10n = AppLocalizations.of(ctx)!;
        return Scaffold(
          body: Center(
            child: Padding(
              padding: EdgeInsets.all(sectionPadding()),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.tab_outlined,
                      size: iconSizeHero(),
                      color: ctx.tokens.textSecondary),
                  SizedBox(height: blockGap()),
                  Text(l10n.singleTabTitle, style: textTitle(ctx)),
                  SizedBox(height: tightGap()),
                  Text(
                    l10n.singleTabBody,
                    style: textBodySecondary(ctx),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}
