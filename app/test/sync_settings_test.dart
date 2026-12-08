/// 账号区 whoami 刷新回归（原 SyncSettingsSection；2026-09-21 IA 整顿迁 AccountSection）：
/// 旧代码 `_loaded` 一次性守卫导致账号动作（注册/更换）invalidate
/// syncConfigProvider 后，新配置永不生效——whoami/URL 停留旧账号。
/// 修复=按键值（url+token）变化刷新。本测试钉：换配置 → whoami 行跟随新账号。
library;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:abscondix/core/crypto/key_vault.dart';
import 'package:abscondix/core/crypto/token_store.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/sync/meta_keys.dart';
import 'package:abscondix/features/sync/sync_providers.dart';
import 'package:abscondix/features/manage/account_section.dart';
import 'package:abscondix/l10n/app_localizations.dart';
import 'package:abscondix/features/ledger/providers.dart' show dbProvider;

void main() {
  late AppDb db;
  late TokenStore tokens;
  late ProviderContainer container;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
    await db.setMeta('ui_locale', 'zh');
    tokens = TokenStore(MemoryKeyVault());
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Widget host(http.Client client) => UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('zh'),
          home: Scaffold(body: ListView(children: [AccountSection(httpClient: client)])),
        ),
      );

  testWidgets('CR-B2-017 未配置态首建：build 期无 setState/无异常', (tester) async {
    // 空 url/token 是旧实现唯一同步走 setState 的分支（build 内 whenData →
    // _fetchWhoami 空分支）——首建即此态，钉死不抛框架断言。
    container = ProviderContainer(overrides: [
      dbProvider.overrideWithValue(db),
      tokenStoreProvider.overrideWithValue(tokens),
    ]);
    await tester.pumpWidget(
        host(MockClient((_) async => http.Response('{}', 200))));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull,
        reason: '未配置首建不得 build 期 setState（markNeedsBuild during build）');
    // 2026-12-08 正式域名定稿：服务器行回落官方默认（原生端非 web 环境
    // → kOfficialServerUrl）——「未配置服务器」态退役（同步行仍保留
    // 账号未配语义，见 statusLineOf 的 notConfigured 分支）
    expect(find.text('https://abscondix.com'), findsOneWidget);
  });

  testWidgets('配置变化（账号动作 invalidate）→ whoami 跟随新账号', (tester) async {
    // 注意 charset=utf-8：http.Response 无 content-type 时按 latin1 编码 body，
    // 中文名会直接抛错走 catch 路径（本测试调试实锚）
    final mock = MockClient((req) async {
      final t = req.headers['x-sync-token'];
      if (t == 'tok-b') {
        return http.Response('{"user_id":"u_bbb","display_name":"B名"}', 200,
            headers: {'content-type': 'application/json; charset=utf-8'});
      }
      if (t == 'tok-c') {
        return http.Response('{"user_id":"u_ccc","display_name":"C名"}', 200,
            headers: {'content-type': 'application/json; charset=utf-8'});
      }
      return http.Response('{"error":{}}', 401);
    });

    container = ProviderContainer(overrides: [
      dbProvider.overrideWithValue(db),
      tokenStoreProvider.overrideWithValue(tokens),
    ]);

    // 账号 B 配置
    await db.setMeta(kMetaBaseUrl, 'http://srv');
    await tokens.save('tok-b');
    await tester.pumpWidget(host(mock));
    // 真实微任务链（mock 响应→setState）可能晚于 pumpAndSettle 的最后一帧——
    // 显式多 pump 几拍把帧落地（e2e/widget 时序实锚）
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    expect(find.textContaining('u_bbb'), findsOneWidget,
        reason: '初始配置 → whoami 显示 B');

    // 账号动作后：token 换 C + invalidate（showSwitchAccountDialog/_invalidateAccountScoped 链）
    await tokens.save('tok-c');
    container.invalidate(syncConfigProvider);
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }

    expect(find.textContaining('u_ccc'), findsOneWidget,
        reason: '修复后：配置变化 → whoami 刷新为 C');
    expect(find.textContaining('u_bbb'), findsNothing,
        reason: '旧账号 B 的 whoami 不得残留（旧代码 _loaded 一次性守卫的 bug 表现）');
  });

  // 2026-09-19 用户要求：无账号登录时「退出登录/注销当前账号」冻结不可点
  testWidgets('无账号（token 为空）→ 仅注册/登录可见，退出/设备不渲染', (tester) async {
    final mock = MockClient((req) async => http.Response('{}', 401));
    container = ProviderContainer(overrides: [
      dbProvider.overrideWithValue(db),
      tokenStoreProvider.overrideWithValue(tokens),
    ]);
    await tester.pumpWidget(host(mock));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    // 四组重划批 C：按钮墙拆 ListTile 行——冻结断言从 onPressed 改 enabled
    expect(find.text('注册新账号'), findsOneWidget, reason: '未登录 → 注册可见');
    expect(find.text('退出登录'), findsNothing, reason: '未登录 → 退出不渲染');
    expect(find.text('注销当前账号'), findsNothing, reason: '未登录 → 注销不渲染');
    expect(find.text('我的设备'), findsNothing, reason: '未登录 → 设备不渲染');
  });

  testWidgets('有账号（token 非空）→ 退出登录/注销/我的设备 可点', (tester) async {
    final mock = MockClient((req) async {
      if (req.headers['x-sync-token'] == 'tok-b') {
        return http.Response('{"user_id":"u_bbb","display_name":"B名"}', 200,
            headers: {'content-type': 'application/json; charset=utf-8'});
      }
      return http.Response('{"error":{}}', 401);
    });
    container = ProviderContainer(overrides: [
      dbProvider.overrideWithValue(db),
      tokenStoreProvider.overrideWithValue(tokens),
    ]);
    await db.setMeta(kMetaBaseUrl, 'http://srv');
    await tokens.save('tok-b');
    await tester.pumpWidget(host(mock));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    expect(
        tester.widget<ListTile>(find.widgetWithText(ListTile, '退出登录')).enabled,
        isNot(isFalse));
    expect(
        tester
            .widget<ListTile>(find.widgetWithText(ListTile, '注销账号'))
            .enabled,
        isNot(isFalse));
    expect(
        tester
            .widget<ListTile>(find.widgetWithText(ListTile, '我的设备'))
            .enabled,
        isNot(isFalse));
  });

  // 2026-09-24 多设备同步事故：密钥不匹配检测与恢复入口回归
  testWidgets('密钥不匹配（badCipher>0）→ E2EE 行红显「部分加密数据无法解开」+ 警示卡恢复入口', (tester) async {
    final mock = MockClient((req) async => http.Response(
        '{"user_id":"u_bbb","display_name":"B名"}', 200,
        headers: {'content-type': 'application/json; charset=utf-8'}));
    container = ProviderContainer(overrides: [
      dbProvider.overrideWithValue(db),
      tokenStoreProvider.overrideWithValue(tokens),
    ]);
    await db.setMeta(kMetaBaseUrl, 'http://srv');
    await tokens.save('tok-b');
    await db.setMeta(kMetaE2eeEnabled, '1');
    await db.setMeta(kMetaE2eeBadCipher, '2');
    await tester.pumpWidget(host(mock));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    expect(find.text('部分加密数据无法解开'), findsWidgets,
        reason: '状态卡 E2EE 行 + 警示卡标题均红显不匹配态');
    expect(find.text('输入主口令解锁'), findsOneWidget,
        reason: '警示卡必须给出恢复动作（事故实锚：入口在 IA 重构中丢失）');
  });

  testWidgets('半残态（有账号未启用）→ 兜底区双入口：启用 + 输入主口令解锁', (tester) async {
    final mock = MockClient((req) async => http.Response(
        '{"user_id":"u_bbb","display_name":"B名"}', 200,
        headers: {'content-type': 'application/json; charset=utf-8'}));
    container = ProviderContainer(overrides: [
      dbProvider.overrideWithValue(db),
      tokenStoreProvider.overrideWithValue(tokens),
    ]);
    await db.setMeta(kMetaBaseUrl, 'http://srv');
    await tokens.save('tok-b');
    // kMetaE2eeEnabled 不设（半残态：账号在、密钥未启用）
    await tester.pumpWidget(host(mock));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    expect(find.text('设置主口令并启用'), findsOneWidget);
    expect(find.text('输入主口令解锁'), findsOneWidget,
        reason: '服务器已有信封时 enable 必被拒——必须并存恢复入口，否则死循环');
    expect(find.text('部分加密数据无法解开'), findsNothing,
        reason: '未启用态不显示不匹配警示卡');
  });

  // 2026-09-24 拍板：应用市场合规——App 端购买入口总开关关闭
  testWidgets('购买入口关闭（kAppPurchaseUiEnabled=false）→ 恢复购买/调整配额/会员配额区全不可见，档位配额只读行保留', (tester) async {
    final mock = MockClient((req) async => http.Response(
        '{"user_id":"u_bbb","display_name":"B名"}', 200,
        headers: {'content-type': 'application/json; charset=utf-8'}));
    container = ProviderContainer(overrides: [
      dbProvider.overrideWithValue(db),
      tokenStoreProvider.overrideWithValue(tokens),
    ]);
    await db.setMeta(kMetaBaseUrl, 'http://srv');
    await tokens.save('tok-b');
    await tester.pumpWidget(host(mock));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    expect(find.text('会员配额'), findsNothing, reason: '整块交互区隐藏');
    expect(find.text('恢复购买'), findsNothing, reason: '购买相关入口不得出现');
    expect(find.text('调整配额'), findsNothing);
    // 2026-12-07 负责人验收批：账号状态卡（本 host 只渲染 AccountSection）
    // 的档位/有效期/用量三行已删——与会员配额区重复+数据源分裂（实锚：
    // 管理台改体验档后本卡仍「免费版」）；档位信息归 EntitlementSection
    //（会员与配额区，服务端快照单一事实源——不在本 host 渲染范围）
    expect(find.textContaining('档位'), findsNothing,
        reason: '账号状态卡不再显示档位（归会员配额区单一源）');
    expect(find.textContaining('有效期'), findsNothing,
        reason: '账号状态卡不再显示档位有效期');
  });

  // 2026-09-24 注册流实锚：E2EE 真源已启用，但 e2eeOnProvider 缓存了启用前的
  // false（注册流失效时序 bug）——新设备登录（配对码）门必须直读 db meta，不得被过期缓存骗

  // 2026-10-21 用户实锚：账号页「恢复码」被误认为“查看已有恢复码”。恢复码
  // 明文只在生成时显示一次，任何设备（含生成设备）之后都不可查看；本测试
  // 钉死入口先解释，再让用户显式选择重新生成，不得直接弹口令框。
  testWidgets('恢复码入口：已生成时先说明不可查看，不直接进入重生成口令框', (tester) async {
    final mock = MockClient((req) async => http.Response(
        '{"user_id":"u_bbb","display_name":"B名"}', 200,
        headers: {'content-type': 'application/json; charset=utf-8'}));
    container = ProviderContainer(overrides: [
      dbProvider.overrideWithValue(db),
      tokenStoreProvider.overrideWithValue(tokens),
    ]);
    await db.setMeta(kMetaBaseUrl, 'http://srv');
    await tokens.save('tok-b');
    await db.setMeta(kMetaE2eeEnabled, '1');
    // testWidgets 的 fake-async 区内 Argon2/Isolate 真异步不会推进；用
    // runAsync 把密钥初始化放回真实事件循环（否则测试在 setup 处挂起）。
    await tester.runAsync(() async {
      await db.masterKey.setup('test-pass-123');
      await db.masterKey.regenerateRecoveryCode('test-pass-123', lang: 'en');
    });
    await tester.pumpWidget(host(mock));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }

    final row = find.widgetWithText(ListTile, '恢复码');
    await tester.ensureVisible(row);
    await tester.pump(const Duration(milliseconds: 120));
    await tester.tap(row);
    // AccountSection 有持续生命周期/状态刷新，pumpAndSettle 会等不到静止；
    // 与同文件其余用例一致，用固定拍数把弹层动画落地。
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }

    expect(find.textContaining('任何设备'), findsOneWidget,
        reason: '必须先说明恢复码之后无法查看');
    expect(find.widgetWithText(FilledButton, '重新生成恢复码'), findsOneWidget,
        reason: '重新生成是显式动作，不得直接进入口令框');
    expect(find.text('输入当前主口令以生成恢复码'), findsNothing,
        reason: '用户还没确认重新生成，不得直接弹出口令输入');
  });
}
