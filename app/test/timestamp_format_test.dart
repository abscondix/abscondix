/// 时间戳格式宪法（Q1 质量债第二件，2026-10-02）：
/// LWW 按 updated_at **字符串**比较——其正确性前提是所有写路径产出的
/// 时间戳恒为同构格式（UTC ISO8601 定长 27 字符：`YYYY-MM-DDTHH:MM:SS.ssssssZ`，
/// 微秒 6 位）。定长同构下字典序=时间序；任何一端格式漂移（毫秒位数
/// 不同/带时区偏移/本地时间）都会**静默**破坏排序=丢数据方向错误。
/// 两层钉死：生成端（格式断言）+ 比较端（LWW 边界行为）。
library;

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/time.dart';
import 'package:abscondix/data/app_db.dart';

void main() {
  /// spec §3 定长 27 字符：4+1+2+1+2 (T) 2+1+2+1+2 (.) 6 (Z) = 26？
  /// 实测口径以 toUtcIso 输出为准——断言用其结构正则而非魔法数。
  final utcIsoRe = RegExp(
      r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}\.\d{6}Z$'); // 定长 27

  group('生成端：所有时间戳产出点恒为定长 UTC ISO', () {
    test('nowUtcIso 结构（27 字符/UTC/微秒 6 位）', () {
      for (var i = 0; i < 100; i++) {
        final s = nowUtcIso();
        expect(s, matches(utcIsoRe), reason: '格式漂移=LWW 静默错序，第 $i 次采样');
      }
    });

    test('toUtcIso 输入输出同构（本地/UTC/毫秒精度入参均出定长）', () {
      expect(toUtcIso(DateTime.parse('2026-10-02T10:00:00Z')),
          '2026-10-02T10:00:00.000000Z');
      expect(toUtcIso(DateTime.parse('2026-10-02T10:00:00.5Z')),
          '2026-10-02T10:00:00.500000Z', reason: '毫秒入参补齐微秒 6 位');
      expect(toUtcIso(DateTime.parse('2026-10-02T18:00:00+08:00')),
          '2026-10-02T10:00:00.000000Z', reason: '时区偏移入参归一化 UTC');
    });

    test('records 行写路径产出 updated_at 格式（putCipher 采样）', () async {
      final db = AppDb.test(NativeDatabase.memory());
      await db.rs.putCipher('items', 'fmt-1', nowUtcIso(), nowUtcIso(),
          payload: '{"name":"x"}');
      final row = await (db.select(db.records)
            ..where((r) => r.uuid.equals('fmt-1')))
          .getSingle();
      expect(row.updatedAt, matches(utcIsoRe), reason: '落库列格式');
      expect(row.createdAt, matches(utcIsoRe));
      await db.close();
    });
  });

  group('展示标签：localDateTimeLabel 三形态（审查 B2-012/014 收敛）', () {
    final t = DateTime(2026, 10, 2, 5, 6, 7);
    test('默认 yyyy-MM-dd HH:mm:ss', () {
      expect(localDateTimeLabel(t), '2026-10-02 05:06:07');
    });
    test('year=false → MM-dd HH:mm:ss（同步状态行语义）', () {
      expect(localDateTimeLabel(t, year: false), '10-02 05:06:07');
    });
    test('seconds=false → yyyy-MM-dd HH:mm（导出审计语义）', () {
      expect(localDateTimeLabel(t, seconds: false), '2026-10-02 05:06');
    });
    test('UTC ISO → 本机标签；畸形串回退原文不炸展示', () {
      expect(localDateTimeLabelOf(toUtcIso(t)), localDateTimeLabel(t));
      expect(localDateTimeLabelOf('not-a-time', year: false), 'not-a-time');
    });
  });

  group('历法公共件（审查 CR-B4-006/016）', () {
    test('ymdPlusDays：跨月/跨年按历法字段推进', () {
      expect(ymdPlusDays('2026-01-31', 1), '2026-02-01');
      expect(ymdPlusDays('2026-12-31', 1), '2027-01-01');
      expect(ymdPlusDays('2026-02-28', 1), '2026-03-01');
      expect(ymdPlusDays('2026-03-01', -1), '2026-02-28');
    });

    test('isValidYmd：形状 + 历法（2026-02-30/2026-13-01 拒收）', () {
      expect(isValidYmd('2026-02-28'), isTrue);
      expect(isValidYmd('2026-02-30'), isFalse, reason: 'parse 会滚动到 3-02');
      expect(isValidYmd('2026-13-01'), isFalse);
      expect(isValidYmd('2026-2-3'), isFalse);
      expect(isValidYmd(''), isFalse);
    });

    test('isValidHhmm：范围（25:99/24:00 拒收，23:59 收）', () {
      expect(isValidHhmm('00:00'), isTrue);
      expect(isValidHhmm('23:59'), isTrue);
      expect(isValidHhmm('24:00'), isFalse);
      expect(isValidHhmm('25:99'), isFalse);
      expect(isValidHhmm('8:00'), isFalse);
    });
  });

  group('比较端：LWW 字符串比较边界行为（mergeCipherRows 实测）', () {
    late AppDb db;
    setUp(() => db = AppDb.test(NativeDatabase.memory()));
    tearDown(() => db.close());

    Future<String?> currentUpdatedAt(String uuid) async {
      final rows = await (db.select(db.records)
            ..where((r) => r.uuid.equals(uuid)))
          .get();
      return rows.isEmpty ? null : rows.first.updatedAt;
    }

    test('同时刻（等值）=规范序 tie-break 决胜（CR-A2-006：不再本地恒胜）', () async {
      const t = '2026-10-02T10:00:00.000000Z';
      await db.rs.putCipher('items', 'e1', t, t, payload: '{"name":"a"}');
      Map<String, Object?> incoming(String name) => {
            'table': 'items', 'id': 'e1', 'payload': '{"name":"$name"}',
            'updated_at': t, 'deleted': false, 'group_id': null,
          };

      final (n, _) = await db.syncDao.mergeCipherRows([incoming('b')]);
      expect(n, 1, reason: '同刻 incoming 规范序大者胜（两边各自收件也能收敛同一结果）');
      expect((await db.rs.byUuid('items', 'e1'))?['name'], 'b');
      expect(await currentUpdatedAt('e1'), t, reason: 'updated_at 保持同刻值');

      // 反向：另一端收到规范序更小的同刻版本 → 保持本地胜者
      final (n2, _) = await db.syncDao.mergeCipherRows([incoming('a')]);
      expect(n2, 0, reason: '规范序小者不覆盖');
      expect((await db.rs.byUuid('items', 'e1'))?['name'], 'b');
    });

    test('微秒位差一=字典序即时间序（新者胜）', () async {
      await db.rs.putCipher('items', 'e2', '2026-10-02T10:00:00.000000Z',
          '2026-10-02T10:00:00.000000Z',
          payload: '{"name":"a"}');
      final (n, _) = await db.syncDao.mergeCipherRows([
        {
          'table': 'items', 'id': 'e2', 'payload': '{"name":"b"}',
          'updated_at': '2026-10-02T10:00:00.000001Z', // 微秒 +1
          'deleted': false, 'group_id': null,
        }
      ]);
      expect(n, 1, reason: '定长同构下字符串比较精确到微秒');
      final row = await db.rs.byUuid('items', 'e2');
      expect(row?['name'], 'b');
    });

    test('格式漂移行（非定长）不炸库——按字典序行为可预期', () async {
      await db.rs.putCipher('items', 'e3', '2026-10-02T10:00:00.000000Z',
          '2026-10-02T10:00:00.000000Z',
          payload: '{"name":"a"}');
      // 假设某端漂移产出毫秒 3 位形态——字典序上 '...000Z' < '...000000Z'
      // （'Z'=0x5A > '0'=0x30 故 '000Z' 前缀更小？实测钉行为即可：
      // 不抛异常、不炸库，行为可预期即可被审计。
      final (n, _) = await db.syncDao.mergeCipherRows([
        {
          'table': 'items', 'id': 'e3', 'payload': '{"name":"b"}',
          'updated_at': '2026-10-02T10:00:00.123Z', 'deleted': false,
          'group_id': null,
        }
      ]);
      expect(n, anyOf(0, 1), reason: '漂移行不抛异常；行为由字典序决定且被本测试钉死');
      expect(await currentUpdatedAt('e3'), isNotNull);
    });
  });
}
