import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:abscondix/core/crypto/biometric_unlock.dart';
import 'package:abscondix/core/crypto/master_key.dart';
import 'package:abscondix/core/crypto/key_vault.dart';
import 'package:abscondix/core/crypto/token_store.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/seed.dart';
import 'package:abscondix/features/items/providers.dart' show itemPhotoStoreProvider;
import 'package:abscondix/features/ledger/providers.dart' show dbProvider;
import 'package:abscondix/features/sync/sync_providers.dart' as sp;
import 'package:abscondix/features/sync/auto_lock_providers.dart' show biometricUnlockOnProvider;
import 'package:abscondix/features/sync/account_actions.dart';
import 'package:abscondix/features/sync/meta_keys.dart';

import 'helpers.dart';

/// 恢复出厂链（2026-09-23 四轮实锚批）：数据+配置全清+重新播种+VACUUM。
/// UI 入口的 provider 失效由 e2e/ui 层覆盖；此处钉数据面。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDb db;
  late ProviderContainer container;

  final bioVault = MemoryKeyVault();

  setUp(() async {
    BiometricUnlock.vaultFactory = () => bioVault;
    db = AppDb.test(NativeDatabase.memory());
    await db.masterKey.setup('pass-old-123');
    await seedIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatalog());
    container = ProviderContainer(overrides: [
      dbProvider.overrideWithValue(db),
      itemPhotoStoreProvider.overrideWith((ref) async => MemPhotoStore()),
      sp.tokenStoreProvider
          .overrideWithValue(TokenStore(MemoryKeyVault())),
    ]);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
    BiometricUnlock.vaultFactory = () => PlatformKeyVault();
  });

  test('恢复出厂：数据+账号配置全清 → 回到刚装态（种子重建）', () async {
    // 造数据：一笔交易 + 账号配置
    final book = (await db.ledgerDao.defaultBook())!;
    await db.ledgerDao.insertTransaction(
      bookUuid: book.uuid,
      categoryUuid: 'sc2-e-survival-food',
      kind: 'expense',
      amount: 9900,
      occurredAt: DateTime.now(),
    );
    await db.setMeta(kMetaBaseUrl, 'https://example.com');
    await db.setMeta(kMetaE2eeEnabled, '1');
    await db.setMeta(kMetaUserId, 'u_test01');

    expect(await db.rs.scan('transactions'), isNotEmpty, reason: '前置：有数据');

    await wipeToFresh(container, db);

    // 数据：业务行清空（重新播种后只有种子）
    final txns = await db.rs.scan('transactions');
    expect(txns, isEmpty, reason: '交易清空（种子不含交易）');
    final books = await db.rs.scan('books');
    expect(books, isNotEmpty, reason: '种子账本重建');
    // 配置：全清
    expect(await db.getMeta(kMetaBaseUrl), isNull);
    expect(await db.getMeta(kMetaE2eeEnabled), isNull);
    expect(await db.getMeta(kMetaUserId), isNull);
    // 主口令：forget（刚装态=notSet——比 locked 更彻底：信封一并抹除）
    expect(await db.masterKey.status(), MasterKeyStatus.notSet);
  });

  test('验收批 2026-10-18：badCipher 计数随出厂清除——红卡不复活', () async {
    // 前置：模拟同步链写入的解不开计数（换钥残留场景）+忽略计数+组墓碑
    await db.setMeta(kMetaBaseUrl, 'https://example.com');
    await db.setMeta(kMetaE2eeEnabled, '1');
    await db.setMeta(kMetaE2eeBadCipher, '3');
    await db.setMeta(kMetaE2eeBadCipherIgnored, '1');
    await db.setMeta(kMetaGroupTombstones, '["g1"]');

    await wipeToFresh(container, db);

    // 加密态派生 meta 全清——「部分加密数据无法解开」红卡数据源归零
    expect(await db.getMeta(kMetaE2eeBadCipher), isNull,
        reason: '计数残留=恢复出厂后红卡+「输入主口令解锁」假性复活实锚');
    expect(await db.getMeta(kMetaE2eeBadCipherIgnored), isNull);
    expect(await db.getMeta(kMetaGroupTombstones), isNull);
    // provider 失效链重读=0
    expect(
        await container.read(sp.e2eeBadCipherProvider.future), 0,
        reason: 'invalidateAccountScoped 已含 badCipher 双 provider（验收批）');
  });

  test('恢复出厂必须关闭生物识别：meta 与平台 DEK 凭据同批清除', () async {
    await db.setMeta('biometric_unlock', '1');
    await BiometricUnlock.migrateToDek(Uint8List.fromList(List.filled(32, 7)));
    expect((await BiometricUnlock.readCredential())?.dek, isNotNull);

    await wipeToFresh(container, db);

    expect(await db.getMeta('biometric_unlock'), isNull);
    expect(await BiometricUnlock.readCredential(), isNull,
        reason: '旧 DEK 留在 secure storage 会让新账号指纹自动解锁旧钥');
    expect(await container.read(biometricUnlockOnProvider.future), isFalse);
  });

  test('恢复出厂先吊销服务端会话（DELELE self）；离线失败不阻塞本地清理', () async {
    await db.setMeta(kMetaBaseUrl, 'https://unit.test');
    await container.read(sp.tokenStoreProvider).save('sess-token');
    var called = 0;
    final mock = MockClient((req) async {
      expect(req.method, 'DELETE');
      expect(req.url.path, '/account/sessions/self');
      called++;
      return http.Response('{"ok":true}', 200,
          headers: {'content-type': 'application/json; charset=utf-8'});
    });
    await wipeToFresh(container, db, client: mock);
    expect(called, 1, reason: '恢复出厂必须尽力吊销当前会话（防幽灵）');
    expect(await db.getMeta(kMetaBaseUrl), isNull);
    expect(await container.read(sp.tokenStoreProvider).read(), isNull,
        reason: 'token 已清空（read 空态返回 null）');

    // 离线：吊销失败 → 本地清理照常完成（不抛）
    await db.setMeta(kMetaBaseUrl, 'https://unit.test');
    await container.read(sp.tokenStoreProvider).save('sess-token-2');
    final offline = MockClient((req) async => throw Exception('network down'));
    await wipeToFresh(container, db, client: offline);
    expect(await db.getMeta(kMetaBaseUrl), isNull, reason: '离线仍完成本地清理');
  });
}
