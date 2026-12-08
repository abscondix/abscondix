/// 账号流程核心契约测试（P5，2026-09-27）：P3a 拆出的流程核心之可观测语义锁。
///
/// 成功全链路=平台 vault+网络，由 e2e_selftest S1/S5 真链路覆盖；此处锁
/// 纯 Dart 可断言的契约：
/// ① wipeDataForSwitch 清空语义（数据全清+账号标识清+E2EE 态重置）
/// ② localHasData 白名单口径（4515e0e 首装注册误弹守卫的回归锚）
/// ③ registerAccountCore 失败路径的**顺序契约**：配置先落库再 enable——
///    失败=可诊断半残态（meta 已写），而非静默无痕
/// ④ switchAccountCore 失败路径同款：adopt 前已 resetE2ee+写 url
library;

import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/entities.dart';
import 'package:abscondix/data/seed.dart';
import 'helpers.dart';
import 'package:abscondix/features/ledger/providers.dart' show dbProvider;
import 'package:abscondix/features/sync/account_flows.dart';
import 'package:abscondix/features/sync/meta_keys.dart';
import 'package:abscondix/core/time.dart';

void main() {
  late AppDb db;

  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  ProviderContainer boot() {
    final c = ProviderContainer(overrides: [dbProvider.overrideWithValue(db)]);
    addTearDown(c.dispose);
    return c;
  }

  Future<void> seedAll() async {
    final cat = loadTestSeedCatalog();
    await seedIfEmpty(db, lang: 'zh', catalog: cat);
    await seedItemsIfEmpty(db, lang: 'zh', catalog: cat);
    final now = nowUtcIso();
    await db.rs.put('transactions', TransactionEntry(
        uuid: 't-user', createdAt: now, updatedAt: now, bookUuid: 'b',
        categoryUuid: 'c', kind: 'expense', amount: 100, occurredAt: now).toWire());
  }

  /// 构造「旧密文行残留」异常态（A1b 守卫批共用）：明文写入 → setup（密钥
  /// 事件）→ 存量行密文化。
  Future<void> seedOrphanCipherRow() async {
    final now = nowUtcIso();
    await db.rs.put('transactions', TransactionEntry(
        uuid: 't-old', createdAt: now, updatedAt: now, bookUuid: 'b',
        categoryUuid: 'c', kind: 'expense', amount: 100,
        occurredAt: now).toWire());
    await db.masterKey.setup('old-pass'); // 密钥事件后存量行被密文化
    await db.rs.ensureAtRestEncrypted();
  }

  group('wipeDataForSwitch（注册换号守卫清空）', () {
    test('数据全清 + 账号标识清 + E2EE 标志清 + 组墓碑队列清（vault 不可用不阻断）', () async {
      await seedAll();
      await db.setMeta(kMetaUserId, 'u_old');
      await db.setMeta(kMetaE2eeEnabled, '1');
      // CR-A2-004：旧账号组墓碑残留会被新账号同步重放
      await db.setMeta(
          kMetaGroupTombstones, '[{"table":"items","id":"x","group_id":"g_old"}]');
      final c = boot();

      await wipeDataForSwitch(c, db);

      expect(await db.rs.scan('books'), isEmpty, reason: '种子数据全清');
      expect(await db.rs.scan('transactions'), isEmpty, reason: '用户数据全清');
      expect(await db.getMeta(kMetaUserId), isNull, reason: 'U0 旧账号标识清除');
      expect(await db.getMeta(kMetaE2eeEnabled), isNull,
          reason: 'E2EE 态同批重置（0924 事故根修语义）');
      expect(await db.getMeta(kMetaGroupTombstones), isNull,
          reason: 'CR-A2-004：组墓碑队列不得跨账号残留');
    });
  });

  group('localHasData（4515e0e 首装误弹守卫口径）', () {
    test('纯预置种子=false（首装注册不弹清空确认）', () async {
      final cat = loadTestSeedCatalog();
      await seedIfEmpty(db, lang: 'zh', catalog: cat);
      await seedItemsIfEmpty(db, lang: 'zh', catalog: cat);
      expect(await localHasData(db), isFalse,
          reason: 'books/categories/item_categories 种子不在 _userTables 白名单');
    });

    test('任一用户表有行=true', () async {
      await seedAll();
      expect(await localHasData(db), isTrue);
    });

    test('e2ee_enabled=1 恒 true（密文态必有数据）', () async {
      await db.setMeta(kMetaE2eeEnabled, '1');
      expect(await localHasData(db), isTrue);
    });

    test('密文行=true（A1b 收口：无密钥 scan 不可见，旧口径漏判）', () async {
      final now = nowUtcIso();
      await db.rs.put('transactions', TransactionEntry(
          uuid: 't-cipher', createdAt: now, updatedAt: now, bookUuid: 'b',
          categoryUuid: 'c', kind: 'expense', amount: 100,
          occurredAt: now).toWire());
      await db.masterKey.setup('guard-pass'); // 密钥事件后存量行被密文化
      expect(await db.rs.ensureAtRestEncrypted(), 1);
      await db.masterKey.lock();
      await db.rs.onLocked();
      expect(await db.rs.scan('transactions'), isEmpty,
          reason: '前置：锁态下密文行不可见（旧口径据此漏判）');
      expect(await db.getMeta(kMetaE2eeEnabled), isNull,
          reason: '异常残留态：启用标志非 1');
      expect(await localHasData(db), isTrue,
          reason: '密文行不可见也必须算有数据（否则注册会跳过清空确认）');
    });
  });

  group('流程核心失败路径的顺序契约（可诊断半残态）', () {
    test('registerAccountCore：enable 失败（测试环境无 vault）→ 抛出且 meta 已落库',
        () async {
      final c = boot();
      await expectLater(
        registerAccountCore(c,
            url: 'https://x', userId: 'u_new', token: 'tk', pass: 'password8'),
        throwsA(anything),
        reason: '测试环境 PlatformKeyVault 不可用 → enable 必失败（契约载体）');
      // 顺序契约：配置先于 enable 落库——失败后现场可诊断（半残态守门的前提）
      expect(await db.getMeta(kMetaBaseUrl), 'https://x');
      expect(await db.getMeta(kMetaUserId), 'u_new');
    });

    test('switchAccountCore：adopt 失败（无服务器）→ 抛出且 resetE2ee+url 先行',
        () async {
      await db.setMeta(kMetaE2eeEnabled, '1'); // 旧账号态
      final c = boot();
      await expectLater(
        switchAccountCore(c, url: 'https://y', token: 'tk', pass: 'password8'),
        throwsA(anything),
        reason: 'adoptFromServer 无服务器可达 → 必失败（契约载体）');
      expect(await db.getMeta(kMetaE2eeEnabled), isNull,
          reason: 'resetE2eeState 先于 adopt（旧 DEK 不存活——0924 根修顺序）');
      expect(await db.getMeta(kMetaBaseUrl), 'https://y');
    });

    test('registerAccountCore：本机残留密文行 → 拒于配置改动之前（fail-fast）', () async {
      await seedOrphanCipherRow();
      final c = boot();
      await expectLater(
        registerAccountCore(c,
            url: 'https://x', userId: 'u_new', token: 'tk', pass: 'password8'),
        throwsA(predicate((e) => e is Exception && '$e'.contains('旧密钥'))),
      );
      expect(await db.getMeta(kMetaBaseUrl), isNull, reason: 'fail-fast：配置未动');
      expect(await db.rs.scan('transactions'), isNotEmpty,
          reason: '旧 DEK 未丢，行仍可读');
    });

    test('switchAccountCore：本机残留密文行 → 拒于 reset/配置改动之前', () async {
      await seedOrphanCipherRow();
      final c = boot();
      await expectLater(
        switchAccountCore(c, url: 'https://y', token: 'tk', pass: 'password8'),
        throwsA(predicate((e) => e is Exception && '$e'.contains('旧密钥'))),
      );
      expect(await db.getMeta(kMetaBaseUrl), isNull, reason: '未写新配置');
      expect(await db.rs.scan('transactions'), isNotEmpty,
          reason: '旧 DEK 未丢（reset 未执行）');
    });
  });

  group('CR-A2-010 账号 HTTP 容错（超时 + 先判状态后 decode）', () {
    Matcher throwsMsg(String needle) =>
        throwsA(predicate((e) => e is Exception && '$e'.contains(needle)));




    test('结构化错误保留 server message', () async {
      final client = MockClient((_) async => http.Response(
          jsonEncode({
            'error': {'code': 'BAD_CODE', 'message': '验证码错误'}
          }),
          400,
          headers: {'content-type': 'application/json; charset=utf-8'}));
      await expectLater(
          registerViaEmail('http://x', 'a@b.com', '000000', client: client),
          throwsMsg('验证码错误'));
    });

  });
}
