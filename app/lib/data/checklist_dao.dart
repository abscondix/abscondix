import 'package:drift/drift.dart';

import '../core/time.dart';
import '../core/uuid.dart';
import 'app_db.dart';
import 'row_store.dart';
import 'tables.dart';

part 'checklist_dao.g.dart';

/// 清单条目（v1.3 N3 事务清单，2026-10-05 定稿：飞行员检查清单模式）。
/// [title]=核对项（如「身份证」）；[detail]=可选说明（急救步骤/注意事项，
/// 如「烫伤：流动冷水持续冲 15 分钟以上」——知识型清单的核心字段）。
class ChecklistItem {
  final String title;
  final String? detail;
  final bool done;

  const ChecklistItem({required this.title, this.detail, this.done = false});

  Map<String, Object?> toJson() => {
        't': title,
        if (detail != null && detail!.trim().isNotEmpty) 'd': detail,
        'c': done,
      };

  static ChecklistItem fromJson(Map<String, dynamic> j) => ChecklistItem(
        title: j['t'] as String,
        detail: (j['d'] as String?)?.trim().isEmpty == true ? null : j['d'] as String?,
        done: j['c'] as bool? ?? false,
      );
}

/// 事务清单（v1.3 N3）：可复用的检查清单模板——照单核对、勾选、
/// 一键重置（与日程 todo 的本质区别：日程=单件有日期的事；清单=一件事的
/// 多个核对步骤，可反复使用）。E2EE 多端同步（同保险库口径）。
class Checklist {
  final String uuid;
  final String ownerId;
  final String createdAt;
  final String updatedAt;
  final bool deleted;
  final String title;

  /// 条目（嵌在 payload——清单通常 <50 条，整行读写无压力，避免两表结构）
  final List<ChecklistItem> items;

  /// 预置清单=true（种子来源标记：列表分段「预置/我的」用；可编辑可删）
  final bool preset;

  const Checklist({
    required this.uuid,
    this.ownerId = 'me',
    required this.createdAt,
    required this.updatedAt,
    this.deleted = false,
    required this.title,
    this.items = const [],
    this.preset = false,
  });

  static Checklist fromWire(Map<String, Object?> j) => Checklist(
        uuid: j['uuid'] as String,
        ownerId: j['owner_id'] as String? ?? 'me',
        createdAt: j['created_at'] as String,
        updatedAt: j['updated_at'] as String,
        deleted: j['deleted'] as bool? ?? false,
        title: j['title'] as String,
        items: [
          for (final e in ((j['items'] as List?) ?? const []))
            ChecklistItem.fromJson((e as Map).cast<String, dynamic>()),
        ],
        preset: j['preset'] as bool? ?? false,
      );

  Map<String, Object?> toWire() => {
        'uuid': uuid,
        'owner_id': ownerId,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'deleted': deleted,
        'title': title,
        'items': [for (final i in items) i.toJson()],
        'preset': preset,
      };
}

/// 事务清单 DAO（v1.3 N3）。
@DriftAccessor(tables: [Records])
class ChecklistDao extends DatabaseAccessor<AppDb> with _$ChecklistDaoMixin {
  ChecklistDao(super.attachedDatabase);

  static const table = 'checklists';

  RowStore get _rs => attachedDatabase.rs;

  /// 新建清单（返回 uuid）；至少一条非空条目（空清单没有核对意义）。
  Future<String> insert({
    required String title,
    required List<ChecklistItem> items,
  }) async {
    final t = title.trim();
    if (t.isEmpty) throw ArgumentError('清单标题不能为空');
    final valid = [
      for (final i in items)
        if (i.title.trim().isNotEmpty)
          ChecklistItem(title: i.title.trim(), detail: i.detail, done: i.done),
    ];
    if (valid.isEmpty) throw ArgumentError('清单至少要有一条条目');
    final now = nowUtcIso();
    final uuid = newUuid();
    await _rs.put(table, {
      'uuid': uuid,
      'owner_id': 'me',
      'created_at': now,
      'updated_at': now,
      'deleted': false,
      'title': t,
      'items': [for (final i in valid) i.toJson()],
      'preset': false,
    });
    return uuid;
  }

  /// 全部清单（未删）：预置在前、自建在后（各组内按创建序）。
  Stream<List<Checklist>> watchAll() {
    return _rs.watch(table).map((rows) {
      final list = rows.map(Checklist.fromWire).where((c) => !c.deleted).toList()
        ..sort((a, b) {
          final p = (a.preset ? 0 : 1).compareTo(b.preset ? 0 : 1);
          return p != 0 ? p : a.createdAt.compareTo(b.createdAt);
        });
      return list;
    });
  }

  Future<Checklist?> byUuid(String uuid) async {
    final j = await _rs.byUuid(table, uuid);
    return j == null ? null : Checklist.fromWire(j);
  }

  /// 整体保存（编辑标题+条目后）。
  Future<void> save(String uuid,
      {required String title, required List<ChecklistItem> items}) async {
    final j = await _rs.byUuid(table, uuid);
    if (j == null) return;
    final t = title.trim();
    if (t.isEmpty) throw ArgumentError('清单标题不能为空');
    final valid = [
      for (final i in items)
        if (i.title.trim().isNotEmpty)
          ChecklistItem(title: i.title.trim(), detail: i.detail, done: i.done),
    ];
    if (valid.isEmpty) throw ArgumentError('清单至少要有一条条目');
    await _rs.put(table, {
      ...j,
      'title': t,
      'items': [for (final i in valid) i.toJson()],
      'updated_at': nowUtcIso(),
    });
  }

  /// 勾选/取消单个条目（[index] 越界静默忽略——并发编辑容错）。
  Future<void> toggleItem(String uuid, int index) async {
    final c = await byUuid(uuid);
    if (c == null || index < 0 || index >= c.items.length) return;
    final items = [...c.items];
    final it = items[index];
    items[index] =
        ChecklistItem(title: it.title, detail: it.detail, done: !it.done);
    await _rs.put(table, {
      ...c.toWire(),
      'items': [for (final i in items) i.toJson()],
      'updated_at': nowUtcIso(),
    });
  }

  /// 一键重置勾选（检查清单的核心动作：下次检查前清零）。
  Future<void> resetChecks(String uuid) async {
    final c = await byUuid(uuid);
    if (c == null) return;
    await _rs.put(table, {
      ...c.toWire(),
      'items': [
        for (final i in c.items)
          {'t': i.title, if (i.detail != null) 'd': i.detail, 'c': false},
      ],
      'updated_at': nowUtcIso(),
    });
  }

  /// 复制清单（2026-10-06 用户需求：复制预置改一改=快速自建，如复制
  /// 旅行清单改成回老家清单）：新 uuid/时间戳，条目照搬但**勾选清零**
  /// （副本=从零核对），preset=false（副本是用户数据，非预置）。
  /// 标题由调用方传入（UI 层拼副本后缀——l10n 归 UI）。返回新 uuid。
  Future<String> copy(String uuid, {required String newTitle}) async {
    final c = await byUuid(uuid);
    if (c == null) throw ArgumentError('清单不存在');
    final now = nowUtcIso();
    final nu = newUuid();
    await _rs.put(table, {
      'uuid': nu,
      'owner_id': 'me',
      'created_at': now,
      'updated_at': now,
      'deleted': false,
      'title': newTitle.trim(),
      'items': [
        for (final i in c.items)
          {'t': i.title, if (i.detail != null) 'd': i.detail, 'c': false},
      ],
      'preset': false,
    });
    return nu;
  }

  /// 重置为出厂预置（2026-10-06 用户需求：用户编辑预置清单搞错/搞漏后
  /// 可恢复默认——**只重置当前这一张清单**，不动其他清单/勾选以外的任何
  /// 设置）。标题+条目恢复预置、勾选清零；uuid/创建时间/属主不动（同一条
  /// 数据的更新，同步层视为变更）。**仅预置清单可重置**——自建/副本无
  /// 出厂内容（调用方不显示入口，此处双保险拒绝）。
  Future<void> resetToPreset(String uuid,
      {required String title,
      required List<Map<String, dynamic>> items}) async {
    final j = await _rs.byUuid(table, uuid);
    if (j == null || j['preset'] != true) return;
    await _rs.put(table, {
      ...j,
      'title': title,
      'items': [
        for (final e in items)
          {'t': e['t'] as String, if (e['d'] != null) 'd': e['d']},
      ],
      'updated_at': nowUtcIso(),
    });
  }

  Future<void> softDelete(String uuid) =>
      _rs.touchDeleted(table, uuid, true, nowUtcIso());

  // ---------- 预置种子（照 seedItemsIfEmpty 模式：表空播种，uuid 硬编码
  // 常量、两语言同 uuid——同步契约锚点；老用户升级也获得） ----------

  /// 预置清单种子 uuid（两语言一致；改内容=改 JSON 重新播种仅对新用户生效，
  /// 已播种数据不覆盖——用户编辑过的预置清单是用户数据）。
  static const presetUuids = [
    'cl-preset-travel-0000000001',
    'cl-preset-firstaid-0000002',
    'cl-preset-exam-000000003',
    'cl-preset-moving-000004',
    'cl-preset-shopping-00005',
    'cl-preset-home-00000006',
  ];

  Future<void> seedIfEmpty({String? lang, Map<String, dynamic>? seeds}) async {
    if ((await _rs.scan(table)).isNotEmpty) return;
    final zh = (lang ?? 'zh') == 'zh';
    final data = seeds ??
        const {}; // 生产路径由调用方传入解析好的资产；此处仅测试注入兜底
    final langKey = zh ? 'zh' : 'en';
    final lists = (data[langKey] as List?) ?? const [];
    final now = nowUtcIso();
    for (var i = 0; i < lists.length && i < presetUuids.length; i++) {
      final cl = lists[i] as Map<String, dynamic>;
      await _rs.put(table, {
        'uuid': presetUuids[i],
        'owner_id': 'me',
        'created_at': now,
        'updated_at': now,
        'deleted': false,
        'title': cl['title'] as String,
        'items': [
          for (final e in (cl['items'] as List))
            (e as Map<String, dynamic>),
        ],
        'preset': true,
      });
    }
  }

  /// 预置清单补种（uuid 级保守——2026-12-08 红米实锚：wipeToFresh/
  /// ensurePresetRows/resetSeedLang 三条补种路径全漏 checklists，注销/出厂
  /// 后预置清单（旅行/急救/考试/搬家/采购/居家）全丢且永不回补；首启
  /// `_seedChecklists` 是唯一播种点）。语义与 ensurePresetRows 家族一致：
  /// 种子 uuid 缺失→补播；已存在（含改名/软删）→一律不动——用户数据。
  Future<int> ensurePresets({String? lang, Map<String, dynamic>? seeds}) async {
    final zh = (lang ?? 'zh') == 'zh';
    final data = seeds ?? const {};
    final langKey = zh ? 'zh' : 'en';
    final lists = (data[langKey] as List?) ?? const [];
    final existing = (await _rs.scan(table))
        .map((r) => r['uuid'] as String?)
        .toSet();
    var added = 0;
    final now = nowUtcIso();
    for (var i = 0; i < lists.length && i < presetUuids.length; i++) {
      if (existing.contains(presetUuids[i])) continue;
      final cl = lists[i] as Map<String, dynamic>;
      await _rs.put(table, {
        'uuid': presetUuids[i],
        'owner_id': 'me',
        'created_at': now,
        'updated_at': now,
        'deleted': false,
        'title': cl['title'] as String,
        'items': [
          for (final e in (cl['items'] as List))
            (e as Map<String, dynamic>),
        ],
        'preset': true,
      });
      added++;
    }
    return added;
  }
}
