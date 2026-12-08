/// 批3b 家庭共享页冒烟：组列表渲染（组名/角色/入口）与空态。
/// 只覆盖渲染层（groupsProvider 注入假值）；网络与加密逻辑在 group_service_test 覆盖。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:abscondix/features/groups/group_service.dart';
import 'package:abscondix/features/groups/groups_page.dart';
import 'package:abscondix/features/groups/providers.dart';
import 'package:abscondix/l10n/app_localizations.dart';

Widget _host(List<GroupInfo> groups) => ProviderScope(
      overrides: [groupsProvider.overrideWith((ref) async => groups)],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('zh'),
        home: const GroupsPage(),
      ),
    );

void main() {
  testWidgets('组列表渲染：组名 + 角色 + 创建/加入入口', (tester) async {
    await tester.pumpWidget(_host(const [
      GroupInfo(groupId: 'g1', name: '我们的家', role: 'readwrite', createdBy: 'u_A'),
      GroupInfo(groupId: 'g2', name: '老家', role: 'readonly', createdBy: 'u_B'),
    ]));
    await tester.pumpAndSettle();

    expect(find.text('创建家庭组'), findsOneWidget);
    expect(find.text('加入家庭组'), findsOneWidget);
    expect(find.text('我们的家'), findsOneWidget);
    expect(find.text('老家'), findsOneWidget);
    expect(find.text('可读写'), findsOneWidget);
    expect(find.text('只读'), findsOneWidget);
  });

  testWidgets('空态提示', (tester) async {
    await tester.pumpWidget(_host(const []));
    await tester.pumpAndSettle();
    expect(find.text('还没有家庭组'), findsOneWidget);
  });
}
