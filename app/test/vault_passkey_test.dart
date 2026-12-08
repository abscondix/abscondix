import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:abscondix/core/errors.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/vault/vault_page.dart' show showVaultEntryDialog;

import 'helpers.dart';

/// passkey 保管（v1.3）：登记型条目——验证器（密钥存于）+ 恢复代码（可空）。
/// 定位锚：v1.2 规划「不做验证器/自动填充，守一=主权备份位」——本域只登记
/// 与备份，不存私钥（passkey 本体不可导出是 WebAuthn 的安全属性）。
void main() {
  late AppDb db;

  setUp(() {
    db = AppDb.test(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('DAO：恢复代码可空 + 验证器往返/更新 + 账号必填同口径', () async {
    final dao = db.vaultDao;
    final id = await dao.insertEntry(
        site: '示例站',
        username: 'me@example.com',
        password: '',
        entryType: 'passkey',
        authenticator: 'icloud');
    final e = await dao.entryByUuid(id);
    expect(e?.entryType, 'passkey');
    expect(e?.authenticator, 'icloud');
    expect(e?.password, '', reason: '登记型条目：恢复代码可空（站点不发即无）');

    // 验证器可更新；恢复代码可清空（passkey 专属——其余类型空串=不改）
    await dao.updateEntry(id, authenticator: 'hardware', password: 'R-9F2');
    final e2 = await dao.entryByUuid(id);
    expect(e2?.authenticator, 'hardware');
    expect(e2?.password, 'R-9F2');
    await dao.updateEntry(id, password: '');
    expect((await dao.entryByUuid(id))?.password, '',
        reason: 'passkey 清空恢复代码=真清空');

    expect(
        () => dao.insertEntry(
            site: 's', username: '  ', password: '', entryType: 'passkey'),
        throwsA(isA<AppException>()
            .having((x) => x.code, 'code', 'vlt_user_empty')));
  });

  test('DAO：未知验证器不拒（自由扩展位）；password 类空密钥仍拒（无回归）', () async {
    final dao = db.vaultDao;
    final id = await dao.insertEntry(
        site: 's',
        username: 'u',
        password: '',
        entryType: 'passkey',
        authenticator: 'weird-future-auth');
    expect((await dao.entryByUuid(id))?.authenticator, 'weird-future-auth',
        reason: '验证器是登记位不是枚举闭集');

    expect(() => dao.insertEntry(site: 's', username: 'u', password: ''),
        throwsA(isA<AppException>()
            .having((x) => x.code, 'code', 'vlt_secret_empty')),
        reason: 'password 类型密钥必填的既有口径不受 passkey 影响');
  });

  testWidgets('表单：通行密钥直开→选验证器→保存（恢复代码留空）', (tester) async {
    await pumpFormDialogHost(tester, db, Builder(builder: (context) {
      return Center(
        child: FilledButton(
          // 批A4：类型 chips 撤——表单经 initialType 直开（生产链=
          // showVaultTypePicker 一级选择）
          onPressed: () => showVaultEntryDialog(context,
              initialType: 'passkey'),
          child: const Text('open-dialog'),
        ),
      );
    }));
    await tester.tap(find.text('open-dialog'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    await tester.tap(find.text('iCloud 钥匙串'));
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    await tester.enterText(find.byType(TextField).at(0), '示例站');
    await tester.enterText(find.byType(TextField).at(1), 'me@example.com');
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));

    final rows = await db.vaultDao.watchEntries().first;
    expect(rows, hasLength(1));
    expect(rows.first.entryType, 'passkey');
    expect(rows.first.authenticator, 'icloud');
    expect(rows.first.username, 'me@example.com');
    expect(rows.first.password, '', reason: '恢复代码留空可保存');
    // SnackBar 计时器烧掉再收尾（坑档 §二.29）
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
  });
}
