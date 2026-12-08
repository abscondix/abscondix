/// 记账格记忆恢复（2026-12-06 负责人实锚：切到记账明细格→杀进程→重进
/// 恒落「事务域今天格」）。域级记忆在 home_shell（_kMetaLastDomain——
/// 集成验收=真机重启）；本文件钉**格级**：LedgerHomePage 冷启动按
/// domain_layout 的 last_tab 恢复记账格（原 saveLastTab 有写无读）。
library;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/ledger/pages/ledger_home_page.dart';
import 'package:abscondix/features/ledger/providers.dart';
import 'package:abscondix/l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('冷启动恢复上次记账格（last_tab=2 → 账户格）',
      (tester) async {
    final db = AppDb.test(NativeDatabase.memory());
    addTearDown(db.close);
    // saveLastTab 的存储格式（domain_layout）：JSON map {"ledger":"<id>"}
    await db.setMeta('domain_last_tab', '{"ledger":"2"}');
    final c = ProviderContainer(overrides: [dbProvider.overrideWithValue(db)]);
    addTearDown(c.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('zh'),
        home: const LedgerHomePage(),
      ),
    ));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(c.read(ledgerSegProvider), 2,
        reason: '冷启动应恢复上次格（2=账户格），而非默认明细格');
  });

  testWidgets('无记忆记录 → 默认格（不炸不越界）', (tester) async {
    final db = AppDb.test(NativeDatabase.memory());
    addTearDown(db.close);
    final c = ProviderContainer(overrides: [dbProvider.overrideWithValue(db)]);
    addTearDown(c.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('zh'),
        home: const LedgerHomePage(),
      ),
    ));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(c.read(ledgerSegProvider), 1, reason: '默认=明细格');
  });

  testWidgets('脏记录（非数字）→ 静默回落默认格', (tester) async {
    final db = AppDb.test(NativeDatabase.memory());
    addTearDown(db.close);
    await db.setMeta('domain_last_tab', '{"ledger":"garbage"}');
    final c = ProviderContainer(overrides: [dbProvider.overrideWithValue(db)]);
    addTearDown(c.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('zh'),
        home: const LedgerHomePage(),
      ),
    ));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(c.read(ledgerSegProvider), 1,
        reason: 'int.tryParse 失败=null=不恢复（静默默认）');
  });
}
