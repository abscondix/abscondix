import 'package:drift/drift.dart';
import '../core/errors.dart';

import '../../core/config.dart';
import '../../core/time.dart';
import '../../core/uuid.dart';
import 'app_db.dart';
import 'row_store.dart';
import 'tables.dart';

part 'health_dao.g.dart';

/// 就诊记录实体（v1.2 P3；records 路由 `health_visits`——零迁表）。
/// 合规红线（src/oss/docs/spec-health-records.md §一）：
/// - diagnosis = **用户录入的医生原话**（记录行为，非 App 产出诊断）；
/// - health_* 四表 ∈ 密文同步管道（`RowStoreTables.e2eeOnly`；未解锁 DEK
///   不上行，`health_dao_test` 钉死）——注释随 CR-B4-015 更新；
/// - 文案只做"记录/提醒/归档"，禁诊断/治疗/健康建议（医疗器械定性法）。
class HealthVisitEntry {
  HealthVisitEntry({
    required this.uuid,
    this.ownerId = 'me',
    this.groupId,
    required this.createdAt,
    required this.updatedAt,
    this.deleted = false,
    required this.date,
    this.org,
    this.department,
    this.doctor,
    this.chiefComplaint,
    this.diagnosis,
    this.treatment,
    this.followupDate,
    this.followupScheduleUuid,
    this.note,
    this.photoMeta,
  });

  final String uuid;
  final String ownerId;

  /// 家庭共享（unify 反馈修6）：组归属（CSV；null=私有）
  final String? groupId;
  final String createdAt;
  final String updatedAt;
  final bool deleted;
  final String date; // yyyy-MM-dd 就诊日
  final String? org; // 医疗机构
  final String? department; // 科室
  final String? doctor; // 医生
  final String? chiefComplaint; // 主诉
  final String? diagnosis; // 诊断（医生原话，用户录入）
  final String? treatment; // 处置/处方摘要
  final String? followupDate; // 复诊日期 yyyy-MM-dd
  final String? followupScheduleUuid; // 已生成的复诊日程条目
  final String? note;

  /// 照片元数据 JSON（同 health_exams/items 契约；附件统一模型批 2026-10-16
  /// 就诊补挂——文件本体走 ItemPhotoStore，records 路由零迁表）
  final String? photoMeta;

  /// 列表标题（机构空=兜底词，UI 层 l10n）
  String get listTitle => (org == null || org!.trim().isEmpty) ? '' : org!.trim();

  static HealthVisitEntry fromWire(Map<String, Object?> j) => HealthVisitEntry(
        uuid: j['uuid'] as String,
        ownerId: j['owner_id'] as String? ?? 'me',
        groupId: j['group_id'] as String?,
        createdAt: j['created_at'] as String,
        updatedAt: j['updated_at'] as String,
        deleted: j['deleted'] as bool? ?? false,
        date: j['date'] as String,
        org: j['org'] as String?,
        department: j['department'] as String?,
        doctor: j['doctor'] as String?,
        chiefComplaint: j['chief_complaint'] as String?,
        diagnosis: j['diagnosis'] as String?,
        treatment: j['treatment'] as String?,
        followupDate: j['followup_date'] as String?,
        followupScheduleUuid: j['followup_schedule_uuid'] as String?,
        note: j['note'] as String?,
        photoMeta: j['photo_meta'] as String?,
      );

  Map<String, Object?> toWire() => {
        'uuid': uuid,
        'owner_id': ownerId,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'deleted': deleted,
        'date': date,
        'org': org,
        'department': department,
        'doctor': doctor,
        'chief_complaint': chiefComplaint,
        'diagnosis': diagnosis,
        'treatment': treatment,
        'followup_date': followupDate,
        'followup_schedule_uuid': followupScheduleUuid,
        'note': note,
        'photo_meta': photoMeta, // 同 exam 契约（null 键直带）
      };
}

/// 体检指标实体（v1.2 P3 切片2；records 路由 `health_metrics`）。
/// value=文本（血压"120/80"、体重"65.5"——非单一数字，不解析不建议）；
/// type=预置键（bp/glucose/weight/hr/temp）或自定义标签原样存储。
class HealthMetricEntry {
  HealthMetricEntry({
    required this.uuid,
    this.ownerId = 'me',
    this.groupId,
    required this.createdAt,
    required this.updatedAt,
    this.deleted = false,
    required this.date,
    required this.type,
    required this.value,
    this.note,
  });

  final String uuid;
  final String ownerId;

  /// 家庭共享（unify 反馈修6）：组归属（CSV；null=私有）
  final String? groupId;
  final String createdAt;
  final String updatedAt;
  final bool deleted;
  final String date; // yyyy-MM-dd 测量日
  final String type;
  final String value;
  final String? note;

  static HealthMetricEntry fromWire(Map<String, Object?> j) => HealthMetricEntry(
        uuid: j['uuid'] as String,
        ownerId: j['owner_id'] as String? ?? 'me',
        groupId: j['group_id'] as String?,
        createdAt: j['created_at'] as String,
        updatedAt: j['updated_at'] as String,
        deleted: j['deleted'] as bool? ?? false,
        date: j['date'] as String,
        type: j['type'] as String,
        value: j['value'] as String,
        note: j['note'] as String?,
      );

  Map<String, Object?> toWire() => {
        'uuid': uuid,
        'owner_id': ownerId,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'deleted': deleted,
        'date': date,
        'type': type,
        'value': value,
        'note': note,
      };
}

/// 用药计划实体（v1.2 P3 切片3；records 路由 `health_medications`）。
/// times=每日固定时刻表（最多 6 个，wire 逗号连接 "08:00,20:00"）；
/// endDate 空=长期；remind=true 时系统通知多日预订（features/health/med_booking.dart）。
class HealthMedicationEntry {
  HealthMedicationEntry({
    required this.uuid,
    this.ownerId = 'me',
    this.groupId,
    required this.createdAt,
    required this.updatedAt,
    this.deleted = false,
    required this.name,
    this.dosage,
    required this.times,
    required this.startDate,
    this.endDate,
    this.remind = false,
    this.note,
  });

  final String uuid;
  final String ownerId;

  /// 家庭共享（unify 反馈修6）：组归属（CSV；null=私有）
  final String? groupId;
  final String createdAt;
  final String updatedAt;
  final bool deleted;
  final String name; // 药名
  final String? dosage; // 剂量
  final List<String> times; // HH:mm 列表
  final String startDate; // yyyy-MM-dd
  final String? endDate; // yyyy-MM-dd，null=长期
  final bool remind;
  final String? note;

  /// today（yyyy-MM-dd）时是否仍在用药期内
  bool isActiveOn(String today) =>
      startDate.compareTo(today) <= 0 && (endDate == null || endDate!.compareTo(today) >= 0);

  static HealthMedicationEntry fromWire(Map<String, Object?> j) => HealthMedicationEntry(
        uuid: j['uuid'] as String,
        ownerId: j['owner_id'] as String? ?? 'me',
        groupId: j['group_id'] as String?,
        createdAt: j['created_at'] as String,
        updatedAt: j['updated_at'] as String,
        deleted: j['deleted'] as bool? ?? false,
        name: j['name'] as String,
        dosage: j['dosage'] as String?,
        times: ((j['times'] as String?) ?? '').split(',').where((t) => t.isNotEmpty).toList(),
        startDate: j['start_date'] as String,
        endDate: j['end_date'] as String?,
        remind: j['remind'] as bool? ?? false,
        note: j['note'] as String?,
      );

  Map<String, Object?> toWire() => {
        'uuid': uuid,
        'owner_id': ownerId,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'deleted': deleted,
        'name': name,
        'dosage': dosage,
        'times': times.join(','),
        'start_date': startDate,
        'end_date': endDate,
        'remind': remind,
        'note': note,
      };
}

/// 检查记录实体（v1.2 P3 切片5；records 路由 `health_exams`）。
/// kind=exam(体检)|blood(血检)|imaging(影像)|other；
/// photoMeta=JSON 数组（同 items.photo_meta 格式，文件本体走 ItemPhotoStore）。
class HealthExamEntry {
  HealthExamEntry({
    required this.uuid,
    this.ownerId = 'me',
    this.groupId,
    required this.createdAt,
    required this.updatedAt,
    this.deleted = false,
    required this.date,
    this.kind = 'exam',
    this.org,
    this.items,
    this.conclusion,
    this.photoMeta,
    this.note,
  });

  final String uuid;
  final String ownerId;

  /// 家庭共享（unify 反馈修6）：组归属（CSV；null=私有）
  final String? groupId;
  final String createdAt;
  final String updatedAt;
  final bool deleted;
  final String date; // yyyy-MM-dd
  final String kind;
  final String? org; // 检查机构
  final String? items; // 项目与结果（自由文本，如"血常规：正常"）
  final String? conclusion; // 结论/小结
  final String? photoMeta; // 照片元数据 JSON（同 items 契约）
  final String? note;

  static HealthExamEntry fromWire(Map<String, Object?> j) => HealthExamEntry(
        uuid: j['uuid'] as String,
        ownerId: j['owner_id'] as String? ?? 'me',
        groupId: j['group_id'] as String?,
        createdAt: j['created_at'] as String,
        updatedAt: j['updated_at'] as String,
        deleted: j['deleted'] as bool? ?? false,
        date: j['date'] as String,
        kind: j['kind'] as String? ?? 'exam',
        org: j['org'] as String?,
        items: j['items'] as String?,
        conclusion: j['conclusion'] as String?,
        photoMeta: j['photo_meta'] as String?,
        note: j['note'] as String?,
      );

  Map<String, Object?> toWire() => {
        'uuid': uuid,
        'owner_id': ownerId,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'deleted': deleted,
        'date': date,
        'kind': kind,
        'org': org,
        'items': items,
        'conclusion': conclusion,
        'photo_meta': photoMeta,
        'note': note,
      };
}

/// 健康域 DAO（v1.2 P3 三件之三）。切片1：就诊记录；切片2：体检指标；切片3：用药计划；切片5：检查记录。
@DriftAccessor(tables: [Records])
class HealthDao extends DatabaseAccessor<AppDb> with _$HealthDaoMixin {
  HealthDao(super.attachedDatabase);

  static const table = 'health_visits';
  static const metricTable = 'health_metrics';
  static const medTable = 'health_medications';
  static const examTable = 'health_exams';


  RowStore get _rs => attachedDatabase.rs;

  Future<String> insertEntry({
    required String date,
    String? org,
    String? department,
    String? doctor,
    String? chiefComplaint,
    String? diagnosis,
    String? treatment,
    String? followupDate,
    String? note,
    String? photoMeta,
  }) async {
    _validate(date: date, followupDate: followupDate);
    final now = nowUtcIso();
    final uuid = newUuid();
    await _rs.put(table, HealthVisitEntry(
          uuid: uuid,
          createdAt: now,
          updatedAt: now,
          date: date,
          org: _clean(org),
          department: _clean(department),
          doctor: _clean(doctor),
          chiefComplaint: _clean(chiefComplaint),
          diagnosis: _clean(diagnosis),
          treatment: _clean(treatment),
          followupDate: followupDate,
          note: _clean(note),
          photoMeta: _clean(photoMeta),
        ).toWire());
    return uuid;
  }

  /// 部分更新（null=不改；文本字段传值即写入，空串=清空——
  /// 审查 CR-B4-003：旧 `?_clean(x)` 把空串变 null 后键被省略，用户无法清空旧值）。
  Future<void> updateEntry(String uuid,
      {String? date,
      String? org,
      String? department,
      String? doctor,
      String? chiefComplaint,
      String? diagnosis,
      String? treatment,
      String? followupDate,
      String? note,
      String? photoMeta}) async {
    final j = await _rs.byUuid(table, uuid);
    if (j == null) return;
    final nextFollowup = (followupDate == null || followupDate.isEmpty)
        ? null
        : followupDate;
    _validate(
        date: date ?? (j['date'] as String),
        followupDate: nextFollowup ?? (j['followup_date'] as String?));
    final merged = {
      ...j,
      'date': ?date,
      'updated_at': nowUtcIso(),
      if (photoMeta != null) 'photo_meta': _clean(photoMeta),
    };
    // 可选文本：非 null 即写（_clean 空串→null=清空键值）
    if (org != null) merged['org'] = _clean(org);
    if (department != null) merged['department'] = _clean(department);
    if (doctor != null) merged['doctor'] = _clean(doctor);
    if (chiefComplaint != null) merged['chief_complaint'] = _clean(chiefComplaint);
    if (diagnosis != null) merged['diagnosis'] = _clean(diagnosis);
    if (treatment != null) merged['treatment'] = _clean(treatment);
    if (note != null) merged['note'] = _clean(note);
    if (followupDate != null) merged['followup_date'] = nextFollowup;
    await _rs.put(table, merged);
  }

  /// 复诊日程已生成——落关联（按钮去重依据）
  Future<void> setFollowupSchedule(String uuid, String scheduleUuid) async {
    final j = await _rs.byUuid(table, uuid);
    if (j == null) return;
    await _rs.put(table, {...j, 'followup_schedule_uuid': scheduleUuid, 'updated_at': nowUtcIso()});
  }

  Future<void> softDeleteEntry(String uuid) =>
      _rs.touchDeleted(table, uuid, true, nowUtcIso());

  Future<HealthVisitEntry?> entryByUuid(String uuid) async {
    final j = await _rs.byUuid(table, uuid);
    return j == null ? null : HealthVisitEntry.fromWire(j);
  }

  /// 指标行按 uuid 取（面板跨域直开用——2026-10-12 批）
  Future<HealthMetricEntry?> metricByUuid(String uuid) async {
    final j = await _rs.byUuid(metricTable, uuid);
    return j == null ? null : HealthMetricEntry.fromWire(j);
  }

  /// 全部未删，就诊日倒序（同年按录入先后）
  Stream<List<HealthVisitEntry>> watchEntries() {
    return _rs.watch(table).map((rows) {
      final list = rows.map(HealthVisitEntry.fromWire).toList()
        ..sort((a, b) {
          final c = b.date.compareTo(a.date);
          return c != 0 ? c : b.createdAt.compareTo(a.createdAt);
        });
      return list;
    });
  }

  static String? _clean(String? s) =>
      (s == null || s.trim().isEmpty) ? null : s.trim();

  static void _validate({required String date, String? followupDate}) {
    if (!isValidYmd(date)) {
      throw AppException('visit_date_format', field: 'date');
    }
    if (followupDate != null && !isValidYmd(followupDate)) {
      throw AppException('visit_followup_date_format', field: 'followupDate');
    }
  }

  // ---------- 切片2：体检指标（health_metrics） ----------

  /// 预置指标类型键（UI 层 l10n 显示+默认单位；自定义类型原样存储、无默认单位）
  static const metricTypes = ['bp', 'glucose', 'weight', 'height', 'hr', 'temp'];

  Future<String> insertMetric({
    required String date,
    required String type,
    required String value,
    String? note,
  }) async {
    _validateMetric(date: date, type: type, value: value);
    final now = nowUtcIso();
    final uuid = newUuid();
    await _rs.put(metricTable, HealthMetricEntry(
          uuid: uuid,
          createdAt: now,
          updatedAt: now,
          date: date,
          type: type.trim(),
          value: value.trim(),
          note: _clean(note),
        ).toWire());
    return uuid;
  }

  Future<void> updateMetric(String uuid,
      {String? date, String? type, String? value, String? note}) async {
    final j = await _rs.byUuid(metricTable, uuid);
    if (j == null) return;
    _validateMetric(
        date: date ?? (j['date'] as String),
        type: type ?? (j['type'] as String),
        value: value ?? (j['value'] as String));
    final merged = {
      ...j,
      'date': ?date,
      'type': ?type?.trim(),
      'value': ?value?.trim(),
      'updated_at': nowUtcIso(),
    };
    if (note != null) merged['note'] = _clean(note); // CR-B4-003：可清空
    await _rs.put(metricTable, merged);
  }

  Future<void> softDeleteMetric(String uuid) =>
      _rs.touchDeleted(metricTable, uuid, true, nowUtcIso());

  /// 全部未删，测量日倒序（同日内新录入在前）
  Stream<List<HealthMetricEntry>> watchMetrics() {
    return _rs.watch(metricTable).map((rows) {
      final list = rows.map(HealthMetricEntry.fromWire).toList()
        ..sort((a, b) {
          final c = b.date.compareTo(a.date);
          return c != 0 ? c : b.createdAt.compareTo(a.createdAt);
        });
      return list;
    });
  }

  static void _validateMetric(
      {required String date, required String type, required String value}) {
    if (!isValidYmd(date)) {
      throw AppException('metric_date_format', field: 'date');
    }
    if (type.trim().isEmpty) throw AppException('metric_type_empty', field: 'type');
    if (value.trim().isEmpty) throw AppException('metric_value_empty', field: 'value');
  }

  // ---------- 切片3：用药计划（health_medications） ----------


  Future<String> insertMedication({
    required String name,
    String? dosage,
    required List<String> times,
    required String startDate,
    String? endDate,
    bool remind = false,
    String? note,
  }) async {
    _validateMed(
        name: name, times: times, startDate: startDate, endDate: endDate);
    final now = nowUtcIso();
    final uuid = newUuid();
    await _rs.put(medTable, HealthMedicationEntry(
          uuid: uuid,
          createdAt: now,
          updatedAt: now,
          name: name.trim(),
          dosage: _clean(dosage),
          times: times,
          startDate: startDate,
          endDate: endDate,
          remind: remind,
          note: _clean(note),
        ).toWire());
    return uuid;
  }

  /// 部分更新（null=不改；endDate 空串=清除=长期；times 空列表=不改）。
  Future<void> updateMedication(String uuid,
      {String? name,
      String? dosage,
      List<String>? times,
      String? startDate,
      String? endDate,
      bool? remind,
      String? note}) async {
    final j = await _rs.byUuid(medTable, uuid);
    if (j == null) return;
    final nextEnd = (endDate == null || endDate.isEmpty) ? null : endDate;
    _validateMed(
        name: name ?? (j['name'] as String? ?? ''),
        times: times ??
            (((j['times'] as String?) ?? '').split(',').where((t) => t.isNotEmpty).toList()),
        startDate: startDate ?? (j['start_date'] as String),
        endDate: nextEnd ?? (j['end_date'] as String?));
    final merged = {
      ...j,
      'name': ?name?.trim(),
      'times': ?times?.join(','),
      'start_date': ?startDate,
      'remind': ?remind,
      'updated_at': nowUtcIso(),
    };
    // CR-B4-003：可清空文本（空串→null 写入）
    if (dosage != null) merged['dosage'] = _clean(dosage);
    if (note != null) merged['note'] = _clean(note);
    if (endDate != null) merged['end_date'] = nextEnd;
    await _rs.put(medTable, merged);
  }

  Future<void> softDeleteMedication(String uuid) =>
      _rs.touchDeleted(medTable, uuid, true, nowUtcIso());

  Future<HealthMedicationEntry?> medicationByUuid(String uuid) async {
    final j = await _rs.byUuid(medTable, uuid);
    return j == null ? null : HealthMedicationEntry.fromWire(j);
  }

  /// 全部未删：用药中在前（按药名），已结束在后
  Stream<List<HealthMedicationEntry>> watchMedications(String todayYmd) {
    return _rs.watch(medTable).map((rows) {
      final list = rows.map(HealthMedicationEntry.fromWire).toList()
        ..sort((a, b) {
          final active = (a.isActiveOn(todayYmd) ? 0 : 1).compareTo(b.isActiveOn(todayYmd) ? 0 : 1);
          if (active != 0) return active;
          return a.name.compareTo(b.name);
        });
      return list;
    });
  }

  /// 窗口内通知撤销用（审查 CR-B4-002）：全部用药行（含软删/关提醒/区间外）——
  /// scan 含软删；只取 uuid/times，字段解析由调用方防御性处理。
  Future<List<Map<String, Object?>>> allMedicationRows() => _rs.scan(medTable);

  /// 提醒预订数据源：remind 开、未删、用药期与 [todayYmd, windowEndYmd] 有交集
  Future<List<HealthMedicationEntry>> medicationsToBook(
      String todayYmd, String windowEndYmd) async {
    final rows = await _rs.scan(medTable);
    return [
      for (final j in rows)
        if (j['deleted'] != true && j['remind'] == true)
          HealthMedicationEntry.fromWire(j)
    ].where((m) =>
        m.startDate.compareTo(windowEndYmd) <= 0 &&
        (m.endDate == null || m.endDate!.compareTo(todayYmd) >= 0)).toList();
  }

  static void _validateMed(
      {required String name,
      required List<String> times,
      required String startDate,
      String? endDate}) {
    if (name.trim().isEmpty) {
      throw AppException('med_name_empty', field: 'name');
    }
    if (times.isEmpty || times.length > kMedMaxTimesPerDay) {
      throw AppException('med_times_count', field: 'times', params: {'max': '$kMedMaxTimesPerDay'});
    }
    for (final t in times) {
      if (!isValidHhmm(t)) {
        throw AppException('med_time_format', field: 'times');
      }
    }
    if (!isValidYmd(startDate)) {
      throw AppException('med_start_date_format', field: 'startDate');
    }
    if (endDate != null && !isValidYmd(endDate)) {
      throw AppException('med_end_date_format', field: 'endDate');
    }
    if (endDate != null && endDate.compareTo(startDate) < 0) {
      throw AppException('med_end_before_start', field: 'endDate');
    }
  }

  // ---------- 切片5：检查记录（health_exams） ----------

  static const examKinds = {'exam', 'blood', 'imaging', 'other'};

  Future<String> insertExam({
    required String date,
    String kind = 'exam',
    String? org,
    String? items,
    String? conclusion,
    String? photoMeta,
    String? note,
  }) async {
    _validateExam(date: date, kind: kind);
    final now = nowUtcIso();
    final uuid = newUuid();
    await _rs.put(examTable, HealthExamEntry(
          uuid: uuid,
          createdAt: now,
          updatedAt: now,
          date: date,
          kind: kind,
          org: _clean(org),
          items: _clean(items),
          conclusion: _clean(conclusion),
          photoMeta: _clean(photoMeta),
          note: _clean(note),
        ).toWire());
    return uuid;
  }

  /// 部分更新（null=不改；photoMeta 空串=清除照片关联）
  Future<void> updateExam(String uuid,
      {String? date,
      String? kind,
      String? org,
      String? items,
      String? conclusion,
      String? photoMeta,
      String? note}) async {
    final j = await _rs.byUuid(examTable, uuid);
    if (j == null) return;
    _validateExam(
        date: date ?? (j['date'] as String), kind: kind ?? (j['kind'] as String? ?? 'exam'));
    final merged = {
      ...j,
      'date': ?date,
      'kind': ?kind,
      'updated_at': nowUtcIso(),
      if (photoMeta != null) 'photo_meta': _clean(photoMeta),
    };
    // CR-B4-003：可清空文本（非 null 即写；空串→null）
    if (org != null) merged['org'] = _clean(org);
    if (items != null) merged['items'] = _clean(items);
    if (conclusion != null) merged['conclusion'] = _clean(conclusion);
    if (note != null) merged['note'] = _clean(note);
    await _rs.put(examTable, merged);
  }

  Future<void> softDeleteExam(String uuid) =>
      _rs.touchDeleted(examTable, uuid, true, nowUtcIso());

  Future<HealthExamEntry?> examByUuid(String uuid) async {
    final j = await _rs.byUuid(examTable, uuid);
    return j == null ? null : HealthExamEntry.fromWire(j);
  }

  /// 全部未删，检查日倒序
  Stream<List<HealthExamEntry>> watchExams() {
    return _rs.watch(examTable).map((rows) {
      final list = rows.map(HealthExamEntry.fromWire).toList()
        ..sort((a, b) {
          final c = b.date.compareTo(a.date);
          return c != 0 ? c : b.createdAt.compareTo(a.createdAt);
        });
      return list;
    });
  }

  static void _validateExam({required String date, required String kind}) {
    if (!isValidYmd(date)) {
      throw AppException('exam_date_format', field: 'date');
    }
    // 种类开放字符串（2026-09-12 分类中心统一化：预置集之外可自定义，
    // 与物品 kind 同款透传——examKinds 常量仅作 UI 预置默认）
    if (kind.trim().isEmpty) {
      throw AppException('exam_kind_empty', field: 'kind');
    }
  }
}
