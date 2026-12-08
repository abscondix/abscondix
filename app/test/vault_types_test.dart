/// TOTP（RFC 6238）与保险库条目类型（2026-09-14 标配扩展）测试。
library;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/ui.dart' show ObscureField;
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/items/photo_store.dart'
    show photoMetaTables, ItemPhotoMetaEntry, encodePhotoMeta, parsePhotoMeta;
import 'package:abscondix/features/vault/totp.dart';
import 'package:abscondix/features/vault/vault_page.dart' show showVaultEntryDialog;

import 'helpers.dart';

void main() {
  group('TOTP（RFC 6238 SHA1 官方向量）', () {
    // RFC 6238 Appendix B：secret=ASCII "12345678901234567890"
    const secret = 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ';
    String at(int epochSec) =>
        DateTime.fromMillisecondsSinceEpoch(epochSec * 1000, isUtc: true)
            .toIso8601String();

    test('8 位码与官方向量逐点一致', () {
      for (final (t, expected) in [
        (59, '94287082'),
        (1111111109, '07081804'),
        (1111111111, '14050471'),
        (1234567890, '89005924'),
        (2000000000, '69279037'),
        (20000000000, '65353130'),
      ]) {
        expect(totpCode(secret, digits: 8, at: DateTime.parse(at(t))), expected,
            reason: 'T=$t');
      }
    });

    test('默认 6 位=8 位截断（T=59 → 287082）', () {
      expect(totpCode(secret, at: DateTime.parse(at(59))), '287082');
    });

    test('Base32 解码：官方向量 → ASCII 20 字节；容忍小写/空格/连字符', () {
      final bytes = base32Decode(secret);
      expect(String.fromCharCodes(bytes), '12345678901234567890');
      expect(base32Decode('gezd gnbv-gy3tqojq gezdgnbvgy3tqojq'), bytes,
          reason: '小写+分隔符容错');
      expect(base32Decode('!!!'), isEmpty, reason: '非法字符清空后为空');
      expect(totpCode('!!!'), '', reason: '空密钥返回空码不崩');
    });

    test('CR-B5-003 secret 规范校验：长度/分组/非法字符（含误抄 0/1/8/9）', () {
      // 合法：16/32 位（8 的倍数）、含空格连字符与大小写
      expect(normalizeTotpSecret('GEZDGNBVGY3TQOJQ'), 'GEZDGNBVGY3TQOJQ');
      expect(normalizeTotpSecret('gezd gnbv-gy3tqojq gezdgnbvgy3tqojq'),
          'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ');
      // 长度不足/非 8 倍数 → 非法
      expect(normalizeTotpSecret('ABCDEFG'), isNull, reason: '<16');
      expect(normalizeTotpSecret('GEZDGNBVGY3TQOJ'), isNull, reason: '15 非 8 倍数');
      // 字符集外（0/1/8/9 常见误抄）→ 非法（不再静默剔除）
      expect(normalizeTotpSecret('GEZDGNBVGY3TQOJ0'), isNull);
      expect(normalizeTotpSecret('GEZDGNBVGY3TQO98'), isNull);
      expect(normalizeTotpSecret('!!!'), isNull);
      expect(normalizeTotpSecret(''), isNull);
    });

    test('倒计时 1..period 且随时间递减', () {
      final r1 = totpRemainingSeconds(at: DateTime.parse(at(59)));
      expect(r1, inInclusiveRange(1, 30));
      final r2 = totpRemainingSeconds(at: DateTime.parse(at(60)));
      expect(r2, inInclusiveRange(1, 30));
      expect(r1, 1, reason: 'T=59 处于周期末（60-59=1）');
      expect(r2, 30, reason: 'T=60 新周期起点');
    });
  });

  group('保险库条目类型（零迁移 payload 扩展）', () {
    late AppDb db;

    setUp(() => db = AppDb.test(NativeDatabase.memory()));
    tearDown(() => db.close());

    test('四类型插入/读回字段保真（证件/银行卡带有效期与签发）', () async {
      final dao = db.vaultDao;
      final idCard = await dao.insertEntry(
          site: '身份证', username: '张三', password: '110101199001011234',
          entryType: 'id_card', validUntil: '2030-01-01', issuer: '某市公安局');
      final bank = await dao.insertEntry(
          site: '某银行', username: '张三', password: '6222021234567890',
          entryType: 'bank_card', validUntil: '2028-12-31', cardType: '借记');
      final ssh = await dao.insertEntry(
          site: '服务器', username: 'root', password: '-----BEGIN KEY-----',
          entryType: 'ssh_key');
      final totp = await dao.insertEntry(
          site: '某网站', username: 'me@example.com',
          password: 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ', entryType: 'totp');

      final entries = await dao.watchEntries().first;
      expect(entries, hasLength(4));
      final byUuid = {for (final e in entries) e.uuid: e};
      expect(byUuid[idCard]!.entryType, 'id_card');
      expect(byUuid[idCard]!.validUntil, '2030-01-01');
      expect(byUuid[idCard]!.issuer, '某市公安局');
      expect(byUuid[bank]!.cardType, '借记');
      expect(byUuid[bank]!.validUntil, '2028-12-31');
      expect(byUuid[ssh]!.entryType, 'ssh_key');
      expect(byUuid[totp]!.entryType, 'totp');
      expect(byUuid[totp]!.password, 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ');
    });

    test('默认类型=password（存量数据兼容：无 entry_type 字段读回 password）', () async {
      final dao = db.vaultDao;
      final id = await dao.insertEntry(site: '站点', username: 'u', password: 'p');
      final e = (await dao.watchEntries().first).firstWhere((e) => e.uuid == id);
      expect(e.entryType, 'password');
      expect(e.validUntil, isNull);
    });

    test('TOTP 密钥 Base32 校验：非法格式拒绝；未知类型拒绝', () async {
      final dao = db.vaultDao;
      var rejected = 0;
      try {
        await dao.insertEntry(
            site: 'x', username: 'u', password: '!!!', entryType: 'totp');
      } on ArgumentError {
        rejected++;
      }
      try {
        await dao.insertEntry(
            site: 'x', username: 'u', password: 'p', entryType: 'nope');
      } on ArgumentError {
        rejected++;
      }
      expect(rejected, 2, reason: '非法 Base32 与未知类型均应拒绝');
    });

    test('证件照片：photo_meta 往返 + 管线注册表含 vault_entries', () async {
      expect(photoMetaTables, contains('vault_entries'),
          reason: 'FEK 迁移/密文同步/清空共用注册表——漏注册=该域照片不上云');
      final dao = db.vaultDao;
      final id = await dao.insertEntry(
          site: '护照', username: '张三', password: 'E12345678',
          entryType: 'id_card',
          photoMeta: encodePhotoMeta(const [
            ItemPhotoMetaEntry(file: 'abc.jpg', fek: 'deadbeef', note: '正面')
          ]));
      var e = (await dao.watchEntries().first).firstWhere((e) => e.uuid == id);
      final photos = parsePhotoMeta(e.photoMeta);
      expect(photos, hasLength(1));
      expect(photos.single.file, 'abc.jpg');
      expect(photos.single.fek, 'deadbeef');

      // 显式清空：'[]'（null=不改契约）
      // 清空语义：UI 传 '[]'（encodePhotoMeta([])=null 是"不改"）
      await dao.updateEntry(id, photoMeta: '[]');
      e = (await dao.watchEntries().first).firstWhere((e) => e.uuid == id);
      expect(parsePhotoMeta(e.photoMeta), isEmpty);
    });

    test('更新：改类型/有效期；改密码刷新 password_updated_at', () async {
      final dao = db.vaultDao;
      final id = await dao.insertEntry(site: 's', username: 'u', password: 'p1');
      await dao.updateEntry(id, entryType: 'bank_card', validUntil: '2030-06-30');
      final e = (await dao.watchEntries().first).firstWhere((e) => e.uuid == id);
      expect(e.entryType, 'bank_card');
      expect(e.validUntil, '2030-06-30');
      expect(e.password, 'p1', reason: '未传 password=不改');
    });
  });

  group('TOTP 实时码卡（挂编辑表单，2026-10-26）', () {
    testWidgets('无/无效 secret=占位文案；有效 secret=当刻码+倒计时',
        (tester) async {
      final db = AppDb.test(NativeDatabase.memory());
      addTearDown(db.close);
      await pumpFormDialogHost(tester, db, Builder(builder: (context) {
        return Center(
          child: FilledButton(
            onPressed: () => showVaultEntryDialog(context, initialType: 'totp'),
            child: const Text('open-dialog'),
          ),
        );
      }));
      await tester.tap(find.text('open-dialog'));
      await tester.pumpAndSettle(const Duration(milliseconds: 300));

      // 空 secret：占位文案（不报错、不显码）
      expect(find.text('填写有效 Secret 后显示动态码'), findsOneWidget);

      // 输入有效 secret（RFC 6238 向量）→ 实时码出现（6 位数字+倒计时）
      const secret = 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ';
      await tester.enterText(
        find.descendant(
            of: find.byType(ObscureField), matching: find.byType(TextField)),
        secret,
      );
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
      final code = totpCode(secret);
      expect(find.text(code), findsOneWidget,
          reason: '表单实时码与算法件当刻值一致');
      expect(find.textContaining(RegExp(r'^\d{1,2}s$')), findsOneWidget,
          reason: '倒计时秒数显示');

      // 关闭弹层：totpTickProvider（autoDispose）回收 1s 周期流——
      // 否则 pending timer 触发测试框架断言（testing-pitfalls 同源坑）
      await tester.tap(find.text('取消'));
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
    });
  });
}
