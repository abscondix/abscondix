/// 键盘守卫测试宿主（2026-10-24：keyboard_full_guard 与 keyboard_screenshot
/// 共用——提取公共件防重复块）。
library;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/ledger/providers.dart' show dbProvider;
import 'package:abscondix/features/sync/account_actions.dart';
import 'package:abscondix/l10n/app_localizations.dart';

/// 创建测试用 AppDb + ProviderContainer（键盘守卫共用）。
(AppDb, ProviderContainer) keyboardTestEnv() {
  final db = AppDb.test(NativeDatabase.memory());
  final container =
      ProviderContainer(overrides: [dbProvider.overrideWithValue(db)]);
  return (db, container);
}

/// 键盘守卫测试宿主：提供注册/换号弹窗按钮。
Widget keyboardTestHost(ProviderContainer container) {
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('zh'),
      home: Scaffold(
        body: Builder(
          builder: (context) => Column(
            children: [
              TextButton(
                onPressed: () => showRegisterAccountDialog(context),
                child: const Text('btn-reg'),
              ),
              TextButton(
                onPressed: () => showSwitchAccountDialog(context),
                child: const Text('btn-switch'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
