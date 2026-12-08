/// 「我的设备」弹层测试（设备会话管理 UI 2026-10-27）：
/// 列表渲染（label/当前徽标）、吊销流程（确认→DELETE→刷新）、
/// 空态/旧服务端（404）文案。HTTP 全部 MockClient——零真网络。
library;

import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:abscondix/core/crypto/key_vault.dart';
import 'package:abscondix/core/crypto/token_store.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/ledger/providers.dart' show dbProvider;
import 'package:abscondix/features/manage/devices_sheet.dart'
    show showDevicesSheet, formatLastUsed;
import 'package:abscondix/features/sync/meta_keys.dart' show kMetaBaseUrl;
import 'package:abscondix/features/sync/sync_providers.dart' show tokenStoreProvider;
import 'package:abscondix/l10n/app_localizations.dart';

http.Response jsonRes(Object body, int code) => http.Response(
      jsonEncode(body),
      code,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

/// 会话行 fixture（列表用例与窄屏用例共用——测试数据单一来源）
Map<String, Object?> sessionRow(String id, String label, String at,
        {bool current = false}) =>
    {
      'id': id,
      'label': label,
      'last_used_at': at,
      'current': current,
    };

void main() {
  late AppDb db;
  late TokenStore store;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
    await db.setMeta(kMetaBaseUrl, 'https://unit.test');
    store = TokenStore(MemoryKeyVault());
    await store.save('session-token');
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> pumpHost(WidgetTester tester, http.Client mock) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        dbProvider.overrideWithValue(db),
        tokenStoreProvider.overrideWithValue(store),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('zh'),
        home: Scaffold(
          body: Consumer(builder: (context, ref, _) {
            return Center(
              child: FilledButton(
                onPressed: () => showDevicesSheet(context, client: mock),
                child: const Text('open-devices'),
              ),
            );
          }),
        ),
      ),
    ));
    await tester.tap(find.text('open-devices'));
    await tester.pump(const Duration(milliseconds: 100)); await tester.pump(const Duration(milliseconds: 100)); await tester.pump(const Duration(milliseconds: 100)); await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('列表：label/最后活跃/当前徽标；吊销后刷新列表', (tester) async {
    var deleted = 0;
    var listCalls = 0;
    final mock = MockClient((req) async {
      if (req.method == 'GET' && req.url.path == '/account/sessions') {
        listCalls++;
        // 2026-10-27 实锚钉死：GET 不得带 body（浏览器 fetch 拒绝→Web 端
        // 「网络错误」；原生 HTTP 容忍故 App 端无症状）
        expect(req.body, isEmpty, reason: 'GET 请求不得携带 body');
        final sessions = deleted > 0
            ? [
                sessionRow('bbbbbbbbbbbb', 'Web 浏览器',
                    '2026-10-27T09:00:00.000000Z', current: true),
              ]
            : [
                sessionRow('aaaaaaaaaaaa', '手机 A',
                    '2026-10-27T10:00:00.000000Z'),
                sessionRow('bbbbbbbbbbbb', 'Web 浏览器',
                    '2026-10-27T09:00:00.000000Z', current: true),
              ];
        return jsonRes({'sessions': sessions}, 200);
      }
      if (req.method == 'DELETE' &&
          req.url.path == '/account/sessions/aaaaaaaaaaaa') {
        deleted++;
        return jsonRes({'ok': true}, 200);
      }
      return http.Response('{}', 404);
    });

    await pumpHost(tester, mock);
    expect(find.text('手机 A'), findsOneWidget);
    expect(find.text('Web 浏览器'), findsOneWidget);
    expect(find.text('当前设备'), findsOneWidget, reason: '当前会话徽标');
    expect(find.textContaining('最后活跃'), findsWidgets);

    // 吊销非当前设备：行尾按钮 → 确认弹窗 → DELETE → 列表刷新
    await tester.tap(find.byTooltip('吊销').first);
    await tester.pump(const Duration(milliseconds: 100)); await tester.pump(const Duration(milliseconds: 100)); await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.descendant(
        of: find.byType(AlertDialog), matching: find.text('吊销')));
    await tester.pump(const Duration(milliseconds: 500));
    expect(deleted, 1);
    expect(find.text('手机 A'), findsNothing, reason: '刷新后已吊销行消失');
    expect(find.text('Web 浏览器'), findsOneWidget);
    expect(listCalls, greaterThanOrEqualTo(2), reason: '吊销后重新拉取');
  });

  testWidgets('空态与旧服务端（404）文案', (tester) async {
    final empty = MockClient((req) async =>
        jsonRes({'sessions': []}, 200));
    await pumpHost(tester, empty);
    expect(find.textContaining('暂无配对设备'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10)); // 关弹层
    await tester.pump(const Duration(milliseconds: 100)); await tester.pump(const Duration(milliseconds: 100)); await tester.pump(const Duration(milliseconds: 100));

    final old = MockClient((req) async => http.Response('{}', 404));
    await pumpHost(tester, old);
    expect(find.textContaining('服务端版本过旧'), findsOneWidget);
  });

  testWidgets('窄屏 320px：两行+当前徽标无溢出', (tester) async {
    tester.view.physicalSize = const Size(320 * 3, 700 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final mock = MockClient((req) async => jsonRes({
          'sessions': [
            sessionRow('aaaaaaaaaaaa', '很长的设备名字示例手机 A 一二三四五六七八九十',
                '2026-10-27T10:00:00.000000Z'),
            sessionRow('bbbbbbbbbbbb', 'Web 浏览器',
                '2026-10-27T09:00:00.000000Z', current: true),
          ]
        }, 200));
    await pumpHost(tester, mock);
    expect(find.textContaining('很长的设备名字'), findsOneWidget);
    expect(find.text('当前设备'), findsOneWidget);
    // 溢出=Flutter 测试自动报错（RenderFlex overflowed 会 fail 用例）
  });

  test('最后活跃时间：UTC→本地（时区无关断言，用户实锚晚 8 小时回归）', () {
    final iso = '2026-10-27T12:25:00.000000Z';
    final local = DateTime.parse(iso).toLocal();
    String two(int v) => v.toString().padLeft(2, '0');
    expect(
        formatLastUsed(iso),
        '${local.year}-${two(local.month)}-${two(local.day)} '
        '${two(local.hour)}:${two(local.minute)}');
    expect(formatLastUsed(null), '—');
    expect(formatLastUsed('bad'), '—');
  });

  test('UA 简述已撤（2026-10-31 隐私批：会话不留存 UA/IP）', () {
    // 保留一个语义锚：本模块不再导出 uaSummary（编译期即保证）
  });

}
