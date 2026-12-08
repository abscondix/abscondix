import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/data/health_dao.dart';
import 'package:abscondix/data/sync_dao.dart' show RowStoreTables;

/// 健康域 DAO（v1.2 P3 三件之三，切片1 就诊记录）：
/// CRUD/校验/复诊日期清除/复诊日程关联/同步红线。
void main() {
  late AppDb db;

  setUp(() {
    db = AppDb.test(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('CRUD：新增/改/软删（records 单表 health_visits 路由）', () async {
    final dao = db.healthDao;
    final uuid = await dao.insertEntry(
        date: '2026-09-08',
        org: '市一医院',
        department: '心内科',
        diagnosis: '高血压',
        followupDate: '2026-12-08');
    final e = (await dao.watchEntries().first).single;
    expect(e.org, '市一医院');
    expect(e.diagnosis, '高血压');
    expect(e.followupDate, '2026-12-08');

    await dao.updateEntry(uuid, org: '省人民医院');
    expect((await dao.watchEntries().first).single.org, '省人民医院');

    await dao.softDeleteEntry(uuid);
    expect(await dao.watchEntries().first, isEmpty);
  });

  test('校验：坏就诊日期/坏复诊日期抛错；空字段清洗为 null', () async {
    final dao = db.healthDao;
    expect(() => dao.insertEntry(date: '2026/09/08'), throwsArgumentError);
    expect(() => dao.insertEntry(date: '2026-09-08', followupDate: '12/08'),
        throwsArgumentError);
    // CR-B4-006：形状合法但历法非法（解析溢出滚动）同样拒收
    expect(() => dao.insertEntry(date: '2026-02-30'), throwsArgumentError);
    expect(
        () => dao.insertEntry(date: '2026-09-08', followupDate: '2026-13-01'),
        throwsArgumentError);

    final uuid = await dao.insertEntry(date: '2026-09-08', org: '  ', doctor: '');
    final e = await dao.entryByUuid(uuid);
    expect(e!.org, isNull, reason: '空白机构清洗为 null（UI 兜底显示）');
    expect(e.doctor, isNull);
    expect(e.listTitle, '', reason: '列表标题兜底=空串，UI 层用 l10n 兜底词');
  });

  test('复诊日期清除：update 传空串=置空（null-aware 元素默认只增不改）', () async {
    final dao = db.healthDao;
    final uuid =
        await dao.insertEntry(date: '2026-09-08', followupDate: '2026-12-08');
    await dao.updateEntry(uuid, followupDate: '');
    expect((await dao.entryByUuid(uuid))!.followupDate, isNull);
  });

  test('CR-B4-003 可选文本可清空：四域 update 传空串=置空（旧实现键被省略，清不掉）', () async {
    final dao = db.healthDao;
    // 就诊：7 个可选文本
    final v = await dao.insertEntry(
        date: '2026-09-08',
        org: '市一医院',
        department: '心内科',
        doctor: '张三',
        chiefComplaint: '胸痛',
        diagnosis: '高血压',
        treatment: '用药',
        note: '备注');
    await dao.updateEntry(v,
        org: '', department: '', doctor: '', chiefComplaint: '',
        diagnosis: '', treatment: '', note: '');
    final ve = (await dao.entryByUuid(v))!;
    expect(
        [ve.org, ve.department, ve.doctor, ve.chiefComplaint,
                ve.diagnosis, ve.treatment, ve.note]
            .every((x) => x == null),
        isTrue,
        reason: '全部清空');

    // 指标 note
    final m = await dao.insertMetric(
        date: '2026-09-08', type: 'bp', value: '120/80', note: '晨起');
    await dao.updateMetric(m, note: '');
    expect((await dao.watchMetrics().first).single.note, isNull);

    // 用药 dosage/note
    final med = await dao.insertMedication(
        name: '药', dosage: '1 片', times: ['08:00'],
        startDate: '2026-09-01', note: '饭后');
    await dao.updateMedication(med, dosage: '', note: '');
    final me = (await dao.medicationByUuid(med))!;
    expect(me.dosage, isNull);
    expect(me.note, isNull);

    // 检查 org/items/conclusion/note
    final ex = await dao.insertExam(
        date: '2026-09-08',
        org: '市一医院',
        items: '血常规',
        conclusion: '正常',
        note: '备注');
    await dao.updateExam(ex, org: '', items: '', conclusion: '', note: '');
    final ee = (await dao.examByUuid(ex))!;
    expect([ee.org, ee.items, ee.conclusion, ee.note].every((x) => x == null),
        isTrue);
  });

  test('复诊日程关联：setFollowupSchedule 落 uuid（按钮去重依据）', () async {
    final dao = db.healthDao;
    final uuid = await dao.insertEntry(date: '2026-09-08');
    await dao.setFollowupSchedule(uuid, 'sch-1');
    expect((await dao.entryByUuid(uuid))!.followupScheduleUuid, 'sch-1');
  });

  test('排序：就诊日倒序（同年内新录入在前）', () async {
    final dao = db.healthDao;
    await dao.insertEntry(date: '2026-01-01', org: 'A');
    await dao.insertEntry(date: '2026-09-08', org: 'B');
    await dao.insertEntry(date: '2025-06-01', org: 'C');
    final list = await dao.watchEntries().first;
    expect(list.map((e) => e.org).toList(), ['B', 'A', 'C']);
  });

  test('同步路由（2026-09-08 多端同步落地）：health_visits 只走 v4 密文管道，v3 明文永不携带', () async {
    await db.healthDao.insertEntry(date: '2026-09-08');
    final plain = await db.syncDao.plainRowsByTable(null);
    expect(plain.keys, isNot(contains('health_visits')));
    expect(RowStoreTables.e2eeOnly, contains('health_visits'));
    final cipherRows = await db.syncDao.dirtyCipherRows(null);
    expect(cipherRows.where((r) => r['table'] == 'health_visits'), isEmpty,
        reason: '未解锁 DEK 时防御性跳过（不允许明文上行）');
  });

  test('知情同意 flag：未写 meta=未同意', () async {
    expect(await db.getMeta('health_consent'), isNull);
    await db.setMeta('health_consent', '1');
    expect(await db.getMeta('health_consent'), '1');
  });

  test('指标 CRUD：新增/改/软删（records 单表 health_metrics 路由）', () async {
    final dao = db.healthDao;
    final uuid = await dao.insertMetric(
        date: '2026-09-08', type: 'bp', value: '120/80', note: '晨起');
    final m = (await dao.watchMetrics().first).single;
    expect(m.type, 'bp');
    expect(m.value, '120/80');

    await dao.updateMetric(uuid, value: '118/76');
    expect((await dao.watchMetrics().first).single.value, '118/76');

    await dao.softDeleteMetric(uuid);
    expect(await dao.watchMetrics().first, isEmpty);
  });

  test('指标校验：坏日期/空类型/空数值抛错；自定义类型原样存储', () async {
    final dao = db.healthDao;
    expect(() => dao.insertMetric(date: '2026-9-8', type: 'bp', value: '1'),
        throwsArgumentError);
    expect(() => dao.insertMetric(date: '2026-09-08', type: ' ', value: '1'),
        throwsArgumentError);
    expect(() => dao.insertMetric(date: '2026-09-08', type: 'bp', value: ' '),
        throwsArgumentError);

    await dao.insertMetric(date: '2026-09-08', type: '尿酸', value: '380');
    expect((await dao.watchMetrics().first).single.type, '尿酸');
  });

  test('身高预置类型：往返存储（单位仅展示层拼接，存量数据零迁移）', () async {
    expect(HealthDao.metricTypes, contains('height'));
    final dao = db.healthDao;
    await dao.insertMetric(date: '2026-09-08', type: 'height', value: '172');
    expect((await dao.watchMetrics().first).single.value, '172');
  });

  test('指标排序：测量日倒序（同日内新录入在前）', () async {
    final dao = db.healthDao;
    await dao.insertMetric(date: '2026-01-01', type: 'weight', value: '70');
    await dao.insertMetric(date: '2026-09-08', type: 'weight', value: '66');
    await dao.insertMetric(date: '2025-12-31', type: 'bp', value: '120/80');
    final list = await dao.watchMetrics().first;
    expect(list.map((m) => m.date).toList(), ['2026-09-08', '2026-01-01', '2025-12-31']);
  });

  test('同步路由（2026-09-08 多端同步落地）：health_metrics 只走 v4 密文管道，v3 明文永不携带', () async {
    await db.healthDao.insertMetric(date: '2026-09-08', type: 'bp', value: '120/80');
    final plain = await db.syncDao.plainRowsByTable(null);
    expect(plain.keys, isNot(contains('health_metrics')));
    expect(RowStoreTables.e2eeOnly, contains('health_metrics'));
    final cipherRows = await db.syncDao.dirtyCipherRows(null);
    expect(cipherRows.where((r) => r['table'] == 'health_metrics'), isEmpty,
        reason: '未解锁 DEK 时防御性跳过（不允许明文上行）');
  });

  test('用药 CRUD：新增/改(endDate 空串=长期)/软删（health_medications 路由）', () async {
    final dao = db.healthDao;
    final uuid = await dao.insertMedication(
        name: '阿司匹林',
        dosage: '1 片 100mg',
        times: ['08:00', '20:00'],
        startDate: '2026-09-01',
        endDate: '2026-12-01',
        remind: true);
    final m = await dao.medicationByUuid(uuid);
    expect(m!.times, ['08:00', '20:00'], reason: 'wire 逗号连接往返');
    expect(m.remind, true);

    await dao.updateMedication(uuid, endDate: ''); // 清除=长期
    expect((await dao.medicationByUuid(uuid))!.endDate, isNull);

    await dao.softDeleteMedication(uuid);
    expect(await dao.watchMedications('2026-09-08').first, isEmpty);
  });

  test('用药校验：时刻数/格式/日期格式/起止倒置抛错', () async {
    final dao = db.healthDao;
    expect(
        () => dao.insertMedication(name: 'x', times: [], startDate: '2026-09-01'),
        throwsArgumentError);
    expect(
        () => dao.insertMedication(
            name: 'x', times: List.filled(7, '08:00'), startDate: '2026-09-01'),
        throwsArgumentError);
    expect(
        () => dao.insertMedication(
            name: 'x', times: ['8:00'], startDate: '2026-09-01'),
        throwsArgumentError);
    expect(
        () => dao.insertMedication(
            name: 'x', times: ['08:00'], startDate: '2026/09/01'),
        throwsArgumentError);
    expect(
        () => dao.insertMedication(
            name: 'x', times: ['08:00'], startDate: '2026-09-10', endDate: '2026-09-01'),
        throwsArgumentError, reason: '结束早于起始');
    // CR-B4-006：时刻越界 / 历法溢出值拒收（旧实现形状正则放行 25:99）
    expect(
        () => dao.insertMedication(
            name: 'x', times: ['25:99'], startDate: '2026-09-01'),
        throwsArgumentError);
    expect(
        () => dao.insertMedication(
            name: 'x', times: ['08:00'], startDate: '2026-02-30'),
        throwsArgumentError);
  });

  test('medicationsToBook：remind 开且窗口有交集才入选', () async {
    final dao = db.healthDao;
    final a = await dao.insertMedication(
        name: '在用', times: ['08:00'], startDate: '2026-09-01', remind: true);
    await dao.insertMedication(
        name: '提醒关', times: ['08:00'], startDate: '2026-09-01', remind: false);
    await dao.insertMedication(
        name: '已结束',
        times: ['08:00'],
        startDate: '2026-08-01',
        endDate: '2026-08-31',
        remind: true);
    final f = await dao.insertMedication(
        name: '未来开始',
        times: ['08:00'],
        startDate: '2026-10-01',
        remind: true);
    final picked = await dao.medicationsToBook('2026-09-08', '2026-09-14');
    expect(picked.map((m) => m.name).toSet(), {'在用'}, reason: '未来开始不在本窗口');
    expect(picked.single.uuid, a);

    final nextWindow = await dao.medicationsToBook('2026-09-29', '2026-10-05');
    expect(nextWindow.map((m) => m.name).toSet(), {'在用', '未来开始'});
    expect(nextWindow.map((m) => m.uuid), contains(f));
  });

  test('同步路由（2026-09-08 多端同步落地）：health_medications 只走 v4 密文管道，v3 明文永不携带', () async {
    await db.healthDao.insertMedication(
        name: 'x', times: ['08:00'], startDate: '2026-09-01');
    final plain = await db.syncDao.plainRowsByTable(null);
    expect(plain.keys, isNot(contains('health_medications')));
    expect(RowStoreTables.e2eeOnly, contains('health_medications'));
    final cipherRows = await db.syncDao.dirtyCipherRows(null);
    expect(cipherRows.where((r) => r['table'] == 'health_medications'), isEmpty,
        reason: '未解锁 DEK 时防御性跳过（不允许明文上行）');
  });

  test('检查记录 CRUD：photo_meta 契约往返（同 items 格式）', () async {
    const photoJson =
        '[{"file":"a.jpg","fek":"env1"},{"file":"b.jpg","note":"报告页"}]';
    final dao = db.healthDao;
    final uuid = await dao.insertExam(
        date: '2026-09-08',
        kind: 'blood',
        org: '市一医院',
        items: '血常规：正常\n血糖 5.6',
        conclusion: '无明显异常',
        photoMeta: photoJson);
    final e = await dao.examByUuid(uuid);
    expect(e!.kind, 'blood');
    expect(e.photoMeta, photoJson, reason: 'photo_meta 原样透传（UI 层解析）');

    await dao.updateExam(uuid, photoMeta: ''); // 清除照片关联
    expect((await dao.examByUuid(uuid))!.photoMeta, isNull);

    await dao.softDeleteExam(uuid);
    expect(await dao.watchExams().first, isEmpty);
  });

  test('检查记录校验：坏日期/空种类抛错；自定义种类开放可入库；默认 kind=exam', () async {
    final dao = db.healthDao;
    expect(() => dao.insertExam(date: '2026/09/08'), throwsArgumentError);
    // 种类开放字符串（2026-09-12 分类中心统一化：预置集外自定义种类透传入库）
    final custom = await dao.insertExam(date: '2026-09-08', kind: 'ct');
    expect((await dao.examByUuid(custom))!.kind, 'ct');
    expect(() => dao.insertExam(date: '2026-09-08', kind: ' '), throwsArgumentError);
    final uuid = await dao.insertExam(date: '2026-09-08');
    expect((await dao.examByUuid(uuid))!.kind, 'exam');
  });

  test('检查记录排序：检查日倒序', () async {
    final dao = db.healthDao;
    await dao.insertExam(date: '2026-01-01', org: 'A');
    await dao.insertExam(date: '2026-09-08', org: 'B');
    final list = await dao.watchExams().first;
    expect(list.map((e) => e.org).toList(), ['B', 'A']);
  });

  test('同步路由（2026-09-08 多端同步落地）：health_exams 只走 v4 密文管道，v3 明文永不携带', () async {
    await db.healthDao.insertExam(date: '2026-09-08');
    final plain = await db.syncDao.plainRowsByTable(null);
    expect(plain.keys, isNot(contains('health_exams')));
    expect(RowStoreTables.e2eeOnly, contains('health_exams'));
    final cipherRows = await db.syncDao.dirtyCipherRows(null);
    expect(cipherRows.where((r) => r['table'] == 'health_exams'), isEmpty,
        reason: '未解锁 DEK 时防御性跳过（不允许明文上行）');
  });
}
