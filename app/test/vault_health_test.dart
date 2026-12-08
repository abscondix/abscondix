/// 保险库批量体检弹层（2026-10-26 恢复件：原列表头按钮随批B 退役，挂
/// 物品域齿轮菜单）。HIBP 检查经 clientFactory 注入 fake——零真网络。
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:abscondix/core/privacy/hibp.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/ledger/providers.dart' show dbProvider;
import 'package:abscondix/features/vault/vault_page.dart'
    show showVaultHealthSheet;
import 'package:abscondix/l10n/app_localizations.dart';

void main() {
  late AppDb db;

  setUp(() {
    db = AppDb.test(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  /// fake range 端点：[leaked] 中列出的密码按其次数命中，其余 0。
  HibpRangeClient fakeClient(Map<String, int> leaked) {
    return HibpRangeClient(
      client: MockClient((req) async {
        final body = [
          for (final e in leaked.entries)
            '${sha1.convert(utf8.encode(e.key)).toString().toUpperCase().substring(5)}:${e.value}',
          'ZZZZZ:0', // padding（不命中任意真实后缀）
        ].join('\n');
        return http.Response(body, 200);
      }),
      baseUrl: () => 'https://unit.test',
    );
  }

  Future<void> pumpHost(WidgetTester tester, HibpRangeClient Function()? factory) async {
    await tester.pumpWidget(UncontrolledProviderScope(
      container: ProviderContainer(overrides: [
        dbProvider.overrideWithValue(db),
      ]),
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('zh'),
        home: Scaffold(
          body: Consumer(builder: (context, ref, _) {
            return Center(
              child: FilledButton(
                onPressed: () =>
                    showVaultHealthSheet(context, ref, clientFactory: factory),
                child: const Text('open-health'),
              ),
            );
          }),
        ),
      ),
    ));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
  }

  testWidgets('空库（无密码条目）=提示无可体检，不开弹层', (tester) async {
    await pumpHost(tester, () => fakeClient({}));
    await tester.tap(find.text('open-health'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.text('没有可体检的密码条目'), findsOneWidget);
    expect(find.text('批量体检'), findsNothing, reason: '弹层未开');
  });

  testWidgets('泄露清单：汇总+行（次数）+非密码类不参与', (tester) async {
    await db.vaultDao.insertEntry(
        site: '中招站', username: 'me@a.com', password: 'pwned-pw');
    await db.vaultDao.insertEntry(
        site: '干净站', username: 'me@b.com', password: 'clean-pw-9');
    await db.vaultDao.insertEntry(
        site: '证件条目', username: 'me@c.com', password: 'ID-1234', entryType: 'id_card');

    await pumpHost(tester, () => fakeClient({'pwned-pw': 3}));
    await tester.tap(find.text('open-health'));
    await tester.pumpAndSettle(const Duration(seconds: 2));

    // 汇总：1 个泄露（证件条目不参与——CR-B5-002）
    expect(find.text('1 个密码已出现在泄露中！'), findsOneWidget);
    // 清单行：中招站（带次数），干净站不列
    expect(find.text('中招站'), findsOneWidget);
    expect(find.text('干净站'), findsNothing, reason: '未泄露不列（清单=可执行）');
    expect(find.text('已泄露（出现 3 次）'), findsOneWidget);
  });

  testWidgets('全部干净=安全汇总，无清单行', (tester) async {
    await db.vaultDao.insertEntry(
        site: '安全站', username: 'me@a.com', password: 'strong-pw-77');
    await pumpHost(tester, () => fakeClient({}));
    await tester.tap(find.text('open-health'));
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.text('未出现在已知泄露中'), findsOneWidget);
    expect(find.text('安全站'), findsNothing, reason: '无泄露=无清单行');
  });
}
