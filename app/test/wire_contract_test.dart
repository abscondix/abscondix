/// wire 契约测试（P2 护栏，2026-09-27）：全部 16 实体的同步序列化契约锁。
///
/// 背景：toWire/fromWire 手写两侧（records 路由+同步 v3/v4+JSON 导入导出+
/// seed 同源），drift schema 改动最易漏字段——roundtrip 探不到"两侧同时改名"
/// （旧 wire 行静默丢字段），故双保险：
/// ① **键集锁**：每实体 wire 键集显式锁定（增删改键=本测试红，迫使有意识
///    地同步更新 server 端与迁移逻辑）
/// ② **roundtrip**：满字段实例 toWire→fromWire→toWire 逐键等值
/// ③ **列字段不入 wire 锁**：group_id 是列字段（不入 payload），锁死该语义
///    （Book/Transaction/Item/Schedule 等；health/vault 实体同）
library;

import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/data/entities.dart';
import 'package:abscondix/data/checklist_dao.dart' show Checklist, ChecklistItem;
import 'package:abscondix/data/place_fav_dao.dart' show PlaceFav;
import 'package:abscondix/data/health_dao.dart'
    show
        HealthVisitEntry,
        HealthMetricEntry,
        HealthMedicationEntry,
        HealthExamEntry;
import 'package:abscondix/data/schedule_dao.dart' show ScheduleEntry;
import 'package:abscondix/data/vault_dao.dart' show VaultEntry;

void main() {
  const t = '2026-09-27T10:00:00.000000Z';

  /// (实体名, 满字段实例, 期望 wire 键集, group_id 是否列字段[不入 wire])
  final cases = <(String, dynamic, List<String>, bool)>[
    (
      'Book',
      Book(uuid: 'b1', createdAt: t, updatedAt: t, name: '账本', note: 'n'),
      const ['uuid', 'owner_id', 'created_at', 'updated_at', 'deleted', 'name',
          'currency', 'note', 'status'],
      true,
    ),
    (
      'Category',
      Category(uuid: 'c1', createdAt: t, updatedAt: t, name: '餐饮',
          kind: 'expense', parentUuid: 'p1', sortOrder: 3, icon: 'i'),
      const ['uuid', 'owner_id', 'created_at', 'updated_at', 'deleted',
          'parent_uuid', 'name', 'kind', 'sort_order', 'icon', 'fixed_flag'],
      false,
    ),
    (
      'TransactionEntry',
      TransactionEntry(
          uuid: 't1', createdAt: t, updatedAt: t, bookUuid: 'b', categoryUuid: 'c',
          kind: 'transfer_out', amount: 12345, note: 'n', tags: '["x"]',
          occurredAt: t, accountUuid: 'a1', transferToAccountUuid: 'a2',
          transferToAmount: 999, transferRateX10000: 70000),
      const ['uuid', 'owner_id', 'created_at', 'updated_at', 'deleted',
          'book_uuid', 'category_uuid', 'kind', 'amount', 'currency', 'note',
          'tags', 'occurred_at', 'account_uuid', 'transfer_to_account_uuid',
          'transfer_to_amount', 'transfer_rate_x10000'],
      true,
    ),
    (
      'AccountEntry',
      AccountEntry(uuid: 'a1', createdAt: t, updatedAt: t, name: '现金',
          kind: 'virtual', institution: '银行', sortOrder: 2, note: 'n'),
      const ['uuid', 'owner_id', 'created_at', 'updated_at', 'deleted', 'name',
          'kind', 'currency', 'institution', 'sort_order', 'note', 'status'],
      false,
    ),
    (
      'ItemEntry',
      ItemEntry(
          uuid: 'i1', createdAt: t, updatedAt: t, kind: 'physical', name: '相机',
          categoryUuid: 'ic', status: 'lent_out', quantity: 2, returnDays: 7,
          tags: '["贵重"]', note: 'n', acquiredDate: '2026-01-01',
          priceCents: 250000, locationRoom: '客厅', locationSpot: '柜子',
          warrantyUntil: '2027-01-01', photoMeta: '[]', issuer: ' issuer',
          validUntil: '2027-12-31', autoRenew: true, balanceCents: 100,
          website: 'https://x', accountRef: 'ref'),
      const ['uuid', 'owner_id', 'created_at', 'updated_at', 'deleted', 'kind',
          'name', 'category_uuid', 'status', 'quantity', 'return_days', 'tags',
          'note', 'acquired_date', 'price_cents', 'location_room',
          'location_spot', 'warranty_until', 'photo_meta', 'issuer',
          'valid_until', 'auto_renew', 'balance_cents', 'website',
          'account_ref'],
      true,
    ),
    (
      'ItemEventEntry',
      ItemEventEntry(uuid: 'ie1', createdAt: t, updatedAt: t, itemUuid: 'i1',
          eventType: 'lend', counterparty: '老王', eventDate: '2026-09-27',
          expectedReturnDate: '2026-10-04', note: 'n'),
      const ['uuid', 'owner_id', 'created_at', 'updated_at', 'deleted',
          'item_uuid', 'event_type', 'counterparty', 'event_date',
          'expected_return_date', 'note'],
      false,
    ),
    (
      // 2026-10-16 2b 相册语义重定义：独立隐私照片库行（每行一张照片）
      'AlbumPhotoEntry',
      AlbumPhotoEntry(uuid: 'ap1', createdAt: t, updatedAt: t,
          photoMeta: '[{"file":"a.png"}]', note: 'n'),
      const ['uuid', 'owner_id', 'created_at', 'updated_at', 'deleted',
          'photo_meta', 'note'],
      false,
    ),
    (
      'ItemCategory',
      ItemCategory(uuid: 'ic1', createdAt: t, updatedAt: t, kind: 'physical',
          parentUuid: 'p', name: '数码', sortOrder: 1, icon: 'i'),
      const ['uuid', 'owner_id', 'created_at', 'updated_at', 'deleted', 'kind',
          'parent_uuid', 'name', 'sort_order', 'icon'],
      false,
    ),
    (
      'ScheduleEntry',
      ScheduleEntry(uuid: 's1', createdAt: t, updatedAt: t, title: '复诊',
          date: '2026-10-01', time: '09:30', kind: 'appointment',
          repeat: 'weekly', remindMinutes: 30, doneAt: t, note: 'n'),
      const ['uuid', 'owner_id', 'created_at', 'updated_at', 'deleted', 'title',
          'date', 'time', 'kind', 'repeat', 'remind_minutes', 'done_at',
          'note'],
      true,
    ),
    (
      'VaultEntry',
      VaultEntry(uuid: 'v1', createdAt: t, updatedAt: t, site: '站点',
          username: 'u', password: 'p', entryType: 'totp', validUntil: '2030-01-01',
          issuer: '发卡行', cardType: '借记卡', photoMeta: '[]',
          url: 'https://y', note: 'n', tags: '["t"]',
          passwordUpdatedAt: DateTime.parse('2026-09-01T00:00:00.000Z')),
      const ['uuid', 'owner_id', 'created_at', 'updated_at', 'deleted', 'site',
          'username', 'password', 'entry_type', 'authenticator', 'valid_until',
          'issuer', 'card_type', 'photo_meta', 'url', 'note', 'tags',
          'password_updated_at'],
      true,
    ),
    (
      'Checklist',
      Checklist(uuid: 'cl1', createdAt: t, updatedAt: t, title: '旅行清单',
          items: const [ChecklistItem(title: '身份证', detail: '有效期检查', done: true)],
          preset: true),
      const ['uuid', 'owner_id', 'created_at', 'updated_at', 'deleted',
          'title', 'items', 'preset'],
      true,
    ),
    (
      'PlaceFav',
      PlaceFav(uuid: 'pf1', createdAt: t, updatedAt: t, name: '老王火锅',
          note: '周三半价', group: '美食', address: '中山路88号',
          latE6: 39904200, lngE6: 116407400),
      // 2026-10-15 地图联动批：+lat_e6/lng_e6（可空，旧行缺省 null 兼容）
      const ['uuid', 'owner_id', 'created_at', 'updated_at', 'deleted', 'name',
          'note', 'group', 'addr', 'lat_e6', 'lng_e6'],
      true,
    ),
    (
      'HealthVisitEntry',
      HealthVisitEntry(uuid: 'hv1', createdAt: t, updatedAt: t, date: '2026-09-27',
          org: '医院', department: '内科', doctor: '张医生',
          chiefComplaint: '咳嗽', diagnosis: '上感', treatment: '开药',
          followupDate: '2026-10-05', followupScheduleUuid: 's1', note: 'n'),
      // 2026-10-16 附件统一批：+photo_meta（可空，旧行缺省 null 兼容）
      const ['uuid', 'owner_id', 'created_at', 'updated_at', 'deleted', 'date',
          'org', 'department', 'doctor', 'chief_complaint', 'diagnosis',
          'treatment', 'followup_date', 'followup_schedule_uuid', 'note',
          'photo_meta'],
      true,
    ),
    (
      'HealthMetricEntry',
      HealthMetricEntry(uuid: 'hm1', createdAt: t, updatedAt: t,
          date: '2026-09-27', type: 'weight', value: '70.5', note: 'n'),
      const ['uuid', 'owner_id', 'created_at', 'updated_at', 'deleted', 'date',
          'type', 'value', 'note'],
      true,
    ),
    (
      'HealthMedicationEntry',
      HealthMedicationEntry(uuid: 'hmed1', createdAt: t, updatedAt: t,
          name: '感冒药', dosage: '1 片', times: const ['08:00', '20:00'],
          startDate: '2026-09-27', endDate: '2026-09-30', remind: true,
          note: 'n'),
      const ['uuid', 'owner_id', 'created_at', 'updated_at', 'deleted', 'name',
          'dosage', 'times', 'start_date', 'end_date', 'remind', 'note'],
      true,
    ),
    (
      'HealthExamEntry',
      HealthExamEntry(uuid: 'he1', createdAt: t, updatedAt: t,
          date: '2026-09-27', kind: 'blood', org: '体检中心',
          items: '血常规', conclusion: '正常', photoMeta: '[]', note: 'n'),
      const ['uuid', 'owner_id', 'created_at', 'updated_at', 'deleted', 'date',
          'kind', 'org', 'items', 'conclusion', 'photo_meta', 'note'],
      true,
    ),
  ];

  test('wire 契约：键集锁（16 实体）', () {
    for (final (name, e, keys, _) in cases) {
      final w = (e as dynamic).toWire() as Map<String, Object?>;
      expect(w.keys.toSet(), keys.toSet(),
          reason: '$name wire 键集漂移——增删改键须同步 server/迁移/本测试三方');
    }
  });

  test('wire 契约：满字段 roundtrip 逐键等值', () {
    for (final (name, e, _, _) in cases) {
      final w1 = (e as dynamic).toWire() as Map<String, Object?>;
      final e2 = _fromWireByName(e.runtimeType.toString(), w1);
      final w2 = (e2 as dynamic).toWire() as Map<String, Object?>;
      expect(w2, equals(w1), reason: '$name roundtrip 不等值');
    }
  });

  test('wire 契约：group_id 为列字段不入 payload（锁定语义）', () {
    for (final (name, e, _, isColumn) in cases) {
      final w = (e as dynamic).toWire() as Map<String, Object?>;
      if (isColumn) {
        expect(w.containsKey('group_id'), isFalse,
            reason: '$name group_id 应为列字段不入 wire（unify U1a）');
      }
    }
  });
}

/// 按类型名分派 fromWire（13 类显式列出——extension 不支持 dynamic 派发）
dynamic _fromWireByName(String t, Map<String, Object?> w) {
  switch (t) {
    case 'Book': return Book.fromWire(w);
    case 'Category': return Category.fromWire(w);
    case 'TransactionEntry': return TransactionEntry.fromWire(w);
    case 'AccountEntry': return AccountEntry.fromWire(w);
    case 'ItemEntry': return ItemEntry.fromWire(w);
    case 'ItemEventEntry': return ItemEventEntry.fromWire(w);
    case 'AlbumPhotoEntry': return AlbumPhotoEntry.fromWire(w);
    case 'ItemCategory': return ItemCategory.fromWire(w);
    case 'ScheduleEntry': return ScheduleEntry.fromWire(w);
    case 'VaultEntry': return VaultEntry.fromWire(w);
    case 'PlaceFav': return PlaceFav.fromWire(w);
    case 'Checklist': return Checklist.fromWire(w.cast<String, dynamic>());
    case 'HealthVisitEntry': return HealthVisitEntry.fromWire(w);
    case 'HealthMetricEntry': return HealthMetricEntry.fromWire(w);
    case 'HealthMedicationEntry': return HealthMedicationEntry.fromWire(w);
    case 'HealthExamEntry': return HealthExamEntry.fromWire(w);
  }
  throw StateError('未知实体: $t');
}
