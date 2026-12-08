/// 账号动作回归测试（2026-09-17 验收批三 bug 钉死）：
/// ① 误用 SYNC_TOKEN（admin 虚拟身份）更换账号 → 必须拒绝
/// ② 空/无效 token / 服务器不可达 → 必须拒绝
/// ③ 旧流程注册的无预置账号 → 更换后本地自动补预置分类
/// 纯 test()（无 widget/无真实 socket——全量并发下 testWidgets+HttpServer 不稳实锚）
library;

import 'dart:convert';
import 'dart:io' show SocketException;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:abscondix/core/crypto/key_vault.dart';
import 'package:abscondix/core/crypto/master_key.dart';
import 'package:abscondix/core/time.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/entities.dart';
import 'package:abscondix/data/seed.dart';
import 'package:abscondix/features/sync/account_actions.dart';
import 'package:abscondix/features/sync/sync_providers.dart' show SyncUiState;
import 'package:abscondix/features/sync/meta_keys.dart';
import 'package:abscondix/features/ledger/providers.dart' show dbProvider;
import 'package:abscondix/l10n/app_localizations.dart';
import 'package:abscondix/l10n/app_localizations_zh.dart';

import 'helpers.dart';

MasterKeyService _mk({MemoryKeyVault? vault}) => MasterKeyService(
      vault ?? MemoryKeyVault(),
      argon2Memory: 16 * 1024,
      argon2Iters: 1,
      argon2Par: 1,
    );

void main() {
  late AppDb db;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
    await db.setMeta('ui_locale', 'zh');
  });

  tearDown(() async {
    await db.close();
  });

  group('更换账号预检（switchPreflight）', () {
    final l10n = AppLocalizationsZh('zh');

    test('admin 虚拟身份（SYNC_TOKEN）→ 拒绝（bug1）', () async {
      final c = MockClient((req) async => http.Response(
          jsonEncode({'user_id': 'admin', 'display_name': 'admin'}),
          200));
      final err =
          await switchPreflight('https://x', 'admin-token', l10n, client: c);
      expect(err, isNotNull);
      expect(err, contains('管理员'));
    });

    test('普通用户 → 放行（null）', () async {
      final c = MockClient(
          (req) async => http.Response(jsonEncode({'user_id': 'u_123'}), 200));
      expect(await switchPreflight('https://x', 'good', l10n, client: c), isNull);
    });

    test('401 / 网络异常 → 拒绝', () async {
      final c401 = MockClient(
          (req) async => http.Response(jsonEncode({'error': {}}), 401));
      expect(await switchPreflight('https://x', 'bad', l10n, client: c401),
          isNotNull);
      final cErr =
          MockClient((req) async => throw const SocketException('x'));
      expect(
          await switchPreflight('https://x', 'x', l10n, client: cErr), isNotNull);
    });
  });

  group('更换账号前置链（preflightAndWipe，2026-09-25 bug1 接线补完）', () {
    final l10n = AppLocalizationsZh('zh');

    Future<void> seedSomeData() async {
      await seedIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
      expect(await db.rs.scan('books'), isNotEmpty, reason: '前置：本机有旧账号数据');
    }

    test('admin token → 拒绝且本机数据完好（原缺陷=先清数据后验 token）', () async {
      await seedSomeData();
      final c = MockClient((req) async =>
          http.Response(jsonEncode({'user_id': 'admin'}), 200));
      final err = await preflightAndWipe(
          ProviderContainer(overrides: [dbProvider.overrideWithValue(db)]),
          db, 'https://x', 'admin-token', l10n,
          client: c);
      expect(err, contains('管理员'));
      expect(await db.rs.scan('books'), isNotEmpty,
          reason: '拒绝路径绝不允许清数据——误贴 token 先清空本机=事故面');
    });

    test('401 → 拒绝且数据完好', () async {
      await seedSomeData();
      final c = MockClient(
          (req) async => http.Response(jsonEncode({'error': {}}), 401));
      final err = await preflightAndWipe(
          ProviderContainer(overrides: [dbProvider.overrideWithValue(db)]),
          db, 'https://x', 'bad', l10n,
          client: c);
      expect(err, isNotNull);
      expect(await db.rs.scan('books'), isNotEmpty);
    });

    test('普通用户 → 放行且数据已清空', () async {
      await seedSomeData();
      final c = MockClient((req) async =>
          http.Response(jsonEncode({'user_id': 'u_1'}), 200));
      final err = await preflightAndWipe(
          ProviderContainer(overrides: [dbProvider.overrideWithValue(db)]),
          db, 'https://x', 'good', l10n,
          client: c);
      expect(err, isNull);
      expect(await db.rs.scan('books'), isEmpty, reason: '放行路径清空本机旧数据');
    });
  });

  group('跨账号 E2EE 态重置（resetE2eeState，2026-09-24 多设备同步事故根修）', () {
    test('旧账号 e2ee_enabled+信封+DEK 必须同批清空（只清数据行=旧 DEK 跨账号残留投毒）', () async {
      final mk = _mk();
      await mk.setup('old-account-pass');
      await db.setMeta(kMetaE2eeEnabled, '1');
      await db.setMeta(kMetaE2eeBadCipher, '3');
      expect(await mk.status(), MasterKeyStatus.unlocked);

      await resetE2eeState(db, mk);

      expect(await db.getMeta(kMetaE2eeEnabled), isNull,
          reason: '标志残留=旧账号密文推送开关继续生效');
      expect(await db.getMeta(kMetaE2eeBadCipher), isNull);
      expect(await mk.status(), MasterKeyStatus.notSet,
          reason: '信封+DEK 必须全忘（forget），否则新账号 enable 被防呆拦成半残态');
      expect(await mk.isConfigured, false);
    });

    test('幂等：空态调用零副作用', () async {
      await resetE2eeState(db, _mk());
      expect(await db.getMeta(kMetaE2eeEnabled), isNull);
      expect(await db.getMeta(kMetaE2eeBadCipher), isNull);
    });

    test('旧密文行残留 → 拒止丢钥（A1b 收口：fail-closed 保数据可救）', () async {
      final mk = db.masterKey;
      final now = nowUtcIso();
      await db.rs.put('transactions', TransactionEntry(
          uuid: 't-orphan', createdAt: now, updatedAt: now, bookUuid: 'b',
          categoryUuid: 'c', kind: 'expense', amount: 100,
          occurredAt: now).toWire());
      await mk.setup('residual-pass'); // 密钥事件后存量行被密文化
      expect(await db.rs.ensureAtRestEncrypted(), 1);
      await expectLater(
        resetE2eeState(db, mk),
        throwsA(predicate((e) => e is Exception && '$e'.contains('旧密钥'))),
      );
      expect(await mk.status(), MasterKeyStatus.unlocked,
          reason: '密钥不丢（守卫先于 forget）');
      expect(await db.rs.scan('transactions'), isNotEmpty,
          reason: '行仍在且可读');
    });
  });

  group('注册双轨 API（2026-09-25 拍板：邀请码可选，开放注册走邮箱验证）', () {

    test('registerViaEmail → POST /register/email/verify {email,code}（窗口失败透出 server 消息）', () async {
      Uri? seen; var body = '';
      final c = MockClient((req) async {
        seen = req.url; body = req.body;
        return http.Response(
            '{"error":{"code":"REGISTRATION_FULL","message":"注册名额已满"}}', 400,
            headers: {'content-type': 'application/json; charset=utf-8'});
      });
      await expectLater(registerViaEmail('https://srv', 'a@b.c', '123456', client: c),
          throwsA(isA<Exception>()));
      expect(seen.toString(), 'https://srv/register/email/verify');
      expect(body, contains('a@b.c'));
    });

    test('requestEmailCode → POST /register/email/request {email}', () async {
      Uri? seen;
      final c = MockClient((req) async {
        seen = req.url;
        return http.Response('{"ok":true,"delivery":"console"}', 200,
            headers: {'content-type': 'application/json; charset=utf-8'});
      });
      final j = await requestEmailCode('https://srv', 'a@b.c', client: c);
      expect(j['delivery'], 'console');
      expect(seen.toString(), 'https://srv/register/email/request');
    });
  });

  group('空账号预置（ensureLocalPresets）', () {
    test('清空后的空库 → 自动补记账分类与物品种类（bug3）', () async {
      await seedIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
      await seedItemsIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
      final catsBefore = (await db.rs.scan('categories')).length;
      expect(catsBefore, greaterThan(0));

      // 模拟「更换账号」的 _wipeData（业务表全清）
      for (final t in await db.rs.allTableNames()) {
        await db.rs.deleteAll(t);
      }
      expect((await db.rs.scan('categories')), isEmpty);
      expect((await db.rs.scan('item_categories')), isEmpty);

      // 预置补齐（注入文件 catalog——纯 test 环境 rootBundle 不可用）
      final cat = loadTestSeedCatalog();
      await ensureLocalPresets(db, catalog: cat);
      expect(await db.rs.scan('books'), isNotEmpty, reason: '默认账本回归');
      expect((await db.rs.scan('categories')).length, catsBefore,
          reason: '记账分类整套回归');
      expect((await db.rs.scan('item_categories')), isNotEmpty,
          reason: '物品分类种子回归');

      // 已有数据时幂等（不重复播种；catalog 必注入——纯 test 环境 rootBundle
      // 不可用，逐 uuid 补缺不再被表级守卫提前绕开）
      final once = (await db.rs.scan('categories')).length;
      await ensureLocalPresets(db, catalog: cat);
      expect((await db.rs.scan('categories')).length, once);
    });
  });

  group('预置逐 uuid 补缺（2026-09-25 物品分类三犯根修）', () {
    test('部分缺失态：books/categories 在而 item_categories 空 → 必须补齐（本 bug 精确态）', () async {
      // 复现注册流只调 seedIfEmpty 的残缺态：记账分类在、物品分类全无
      await seedIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
      expect((await db.rs.scan('item_categories')), isEmpty,
          reason: '前置：残缺态成立');
      final catsBefore = (await db.rs.scan('categories')).length;

      await ensureLocalPresets(db, catalog: loadTestSeedCatalog());

      expect((await db.rs.scan('item_categories')), isNotEmpty,
          reason: '物品分类种子必须补齐——旧版 books 非空整表跳过在此态失效');
      expect((await db.rs.scan('categories')).length, catsBefore,
          reason: '已有记账分类不重复播');
      expect(await db.rs.scan('books'), isNotEmpty);
    });

    test('用户自建行占表不挡补种，且自身保留', () async {
      await seedIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
      final now = nowUtcIso();
      await db.rs.put('item_categories', ItemCategory(
        uuid: 'user-made-1', createdAt: now, updatedAt: now,
        kind: 'physical', name: '我的分类', sortOrder: 0).toWire());
      expect((await db.rs.scan('item_categories')).length, 1,
          reason: '前置：仅用户自建一行（表级守卫失效态）');

      await ensureLocalPresets(db, catalog: loadTestSeedCatalog());

      final rows = await db.rs.scan('item_categories');
      expect(rows.any((r) => r['uuid'] == 'user-made-1'), isTrue,
          reason: '用户自建行保留');
      expect(rows.where((r) => r['uuid'] != 'user-made-1'), isNotEmpty,
          reason: '种子行照常补齐');
    });

    test('软删的种子不复活、改名的种子不覆盖（尊重用户改动）', () async {
      final cat = loadTestSeedCatalog();
      await seedIfEmpty(db, lang: 'zh', catalog: cat);
      await seedItemsIfEmpty(db, lang: 'zh', catalog: cat);
      final t0 = nowUtcIso();
      final victim = cat.itemCategories.first;
      final renamed = cat.itemCategories.length > 1 ? cat.itemCategories[1] : victim;
      // 软删一颗种子（保留行、deleted=true）
      await db.rs.put('item_categories', ItemCategory(
        uuid: victim.uuid, createdAt: t0, updatedAt: t0, deleted: true,
        kind: victim.kind, name: victim.zh, sortOrder: victim.sort).toWire());
      // 另一颗改名
      await db.rs.put('item_categories', ItemCategory(
        uuid: renamed.uuid, createdAt: t0, updatedAt: t0,
        kind: renamed.kind, name: '自定义名', sortOrder: renamed.sort).toWire());

      await ensureLocalPresets(db, catalog: cat);

      final v = await db.rs.byUuid('item_categories', victim.uuid);
      expect(v!['deleted'], isTrue, reason: '软删种子不得复活');
      final r = await db.rs.byUuid('item_categories', renamed.uuid);
      expect(r!['name'], '自定义名', reason: '用户改名不得被种子覆盖');
    });
  });

  // 2026-09-29 扫码登录崩溃回归锚（Mac iOS 首建批发现）：_showForm 旧实现
  // 在 await showDialog 返回后立刻 dispose controller，而弹层退出动画仍在
  // 播放——ObscureField 内 TextField 每帧重建对已销毁 controller addListener
  // → debug 断言红屏。本组 testWidgets 不起 HttpServer（头部注释的并发不稳
  // 实锚仅针对 testWidgets+HttpServer 组合），取消路径提交前即 return，
  // 不触 provider，故最小壳即可稳定复现。
  group('表单弹层生命周期（controller 不得先于弹层销毁）', () {
    testWidgets('关闭动画逐帧泵完，无 used-after-disposed 断言', (tester) async {
      final l10n = AppLocalizationsZh('zh');
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showSwitchAccountDialog(context),
              child: const Text('open-dialog'),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('open-dialog'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(TextField), findsNWidgets(3),
          reason: '更换账号表单=url/token/pass 三字段');
      // 取消关弹层 → 退出动画进行中（旧实现在 pop 返回后立刻 dispose
      // controller——此刻弹层子树还活着）。设备现场由键盘收起动画触发重建
      // 踩中断言；测试环境无键盘，故主动 pumpWidget 强制整树重建一次以等价
      // 模拟：旧实现的 TextField didUpdateWidget 对已销毁 controller
      // addListener，断言必炸 → 测试 fail；修复后无异常通过
      await tester.tap(find.text(l10n.admCancel));
      await tester.pump();
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showSwitchAccountDialog(context),
              child: const Text('open-dialog'),
            ),
          ),
        ),
      ));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(milliseconds: 100));
    });
  });

  /// 退出登录 C 方案（2026-10-22）：同步确认分类——分支判定单点单源，
  /// 钉死「ok 但照片通道失败≠已同步」「photoBlobDropped 丢弃≠失败」等边界。
  group('classifySignOutSync', () {
    test('ok 无警告 = synced（服务器副本确认在手）', () {
      expect(classifySignOutSync(const SyncUiState(messageCode: 'ok')),
          SignOutSyncClass.synced);
    });

    test('ok + photoBlobFailed = uncertain（照片未传完）', () {
      expect(
          classifySignOutSync(const SyncUiState(
              messageCode: 'ok', warningCodes: ['photoBlobFailed:timeout'])),
          SignOutSyncClass.uncertain);
    });

    test('ok + photoBlobDropped = synced（丢弃校验不符块≠传输失败）', () {
      expect(
          classifySignOutSync(const SyncUiState(
              messageCode: 'ok', warningCodes: ['photoBlobDropped:2'])),
          SignOutSyncClass.synced);
    });

    test('notConfigured = notConfigured（无云端副本，最强警告档）', () {
      expect(classifySignOutSync(const SyncUiState(messageCode: 'notConfigured')),
          SignOutSyncClass.notConfigured);
    });

    test('fail / syncing / e2eeKeyMissing / sealed = uncertain（保守不给放行）', () {
      for (final code in ['fail', 'syncing', 'e2eeKeyMissing', 'sealed']) {
        expect(classifySignOutSync(SyncUiState(messageCode: code)),
            SignOutSyncClass.uncertain,
            reason: '$code 应保守判 uncertain');
      }
    });
  });
}
