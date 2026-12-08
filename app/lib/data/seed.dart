import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:drift/drift.dart';

import '../core/business_data.dart';
import '../core/seed_locale.dart';
import '../core/time.dart';
import 'app_db.dart';
import 'entities.dart';
import 'member_dao.dart' show kMemberSeeds;
import '../core/diag_log.dart' show diagLog;

/// 种子目录条目（uuid 双语言同名；kind/sort/parent 为结构信息）。
/// 数据来源：`assets/config/seed_catalog.json`（业务文件，改数据不重编译）。
class SeedCatalog {
  final String bookUuid;
  final String bookNameZh;
  final String bookNameEn;

  /// 一级分类 + 二级（parent 挂一级 uuid；kind/sort 供结构）
  final List<({String uuid, String parent, String zh, String en, String kind, int sort, bool fixed})> categories;

  /// 物品分类树
  final List<({String uuid, String zh, String en, String kind, int sort})> itemCategories;

  const SeedCatalog({
    required this.bookUuid,
    required this.bookNameZh,
    required this.bookNameEn,
    required this.categories,
    required this.itemCategories,
  });

  factory SeedCatalog.fromJson(Map<String, dynamic> j) {
    final book = j['book'] as Map<String, dynamic>;
    return SeedCatalog(
      bookUuid: book['uuid'] as String,
      bookNameZh: book['zh'] as String,
      bookNameEn: book['en'] as String,
      // 2026-11-07 记账域重构批：统一分类数组（parent 空串=一级；含
      // fixed 标记——固定支出分层）。旧双数组（categories+subCategories）
      // 形态退役（无历史包袱，负责人定档）。
      categories: [
        for (final c in j['categories'] as List)
          (uuid: c['uuid'] as String, parent: c['parent'] as String? ?? '',
           zh: c['zh'] as String, en: c['en'] as String,
           kind: c['kind'] as String, sort: (c['sort'] as num).toInt(),
           fixed: c['fixed'] as bool? ?? false),
      ],
      itemCategories: [
        for (final c in j['itemCategories'] as List)
          (uuid: c['uuid'] as String, zh: c['zh'] as String, en: c['en'] as String,
           kind: c['kind'] as String, sort: (c['sort'] as num).toInt()),
      ],
    );
  }
}

/// 默认目录加载（资产文件；测试注入 catalog 参数）
Future<SeedCatalog> loadSeedCatalog() async {
  final raw = await rootBundle.loadString('$kBusinessDataDir/$kSeedCatalogAsset');
  return SeedCatalog.fromJson(jsonDecode(raw) as Map<String, dynamic>);
}

/// 预置数据：默认账本 + 常用两级分类 + 物品分类树。库为空时写入一次。
/// uuid 一律硬编码常量：`String.hashCode` 跨 Dart 版本/平台不稳定，
/// 双端各自种子化会产生不同 uuid → 同步后分类重复（切片3 前必须钉死）。
///
/// 数据与代码分离（2026-09-03）：名称/结构来自 [catalog]（注入或资产文件），
/// 播种语言（方案 B）见 [seedLang]；**uuid 两套语言完全一致**（同步契约锚点）；
/// 已播种数据不随界面语言变化。
Future<void> seedIfEmpty(AppDb db, {String? lang, SeedCatalog? catalog}) async {
  if ((await db.rs.scan('books')).isNotEmpty) return;

  final cat = catalog ?? await loadSeedCatalog();
  final now = nowUtcIso();
  final zh = (lang ?? await seedLang(db)) == 'zh';

  await db.rs.put('books', Book(
    uuid: cat.bookUuid,
    createdAt: now,
    updatedAt: now,
    name: zh ? cat.bookNameZh : cat.bookNameEn,
  ).toWire());

  for (final c in cat.categories) {
    // fixed 标记透传（json → seed 目录 → Category.fixedFlag）
    await db.rs.put('categories', Category(
      uuid: c.uuid,
      createdAt: now,
      updatedAt: now,
      name: zh ? c.zh : c.en,
      kind: c.kind,
      parentUuid: c.parent.isEmpty ? null : c.parent,
      sortOrder: c.sort,
      fixedFlag: c.fixed,
    ).toWire());
  }
}

/// 物品分类种子（schema v3）：按 kind 两棵树，uuid 硬编码常量（两套语言同 uuid）。
/// 独立于账本种子判断——老用户升级也能获得物品种子。[lang]/[catalog] 仅测试注入。
Future<void> seedItemsIfEmpty(AppDb db, {String? lang, SeedCatalog? catalog}) async {
  if ((await db.rs.scan('item_categories')).isNotEmpty) return;

  final cat = catalog ?? await loadSeedCatalog();
  final now = nowUtcIso();
  final zh = (lang ?? await seedLang(db)) == 'zh';

  for (final c in cat.itemCategories) {
    await db.rs.put('item_categories', ItemCategory(
      uuid: c.uuid,
      createdAt: now,
      updatedAt: now,
      kind: c.kind,
      name: zh ? c.zh : c.en,
      sortOrder: c.sort,
    ).toWire());
  }
}

/// 重置预置数据语言结果（供 UI 反馈）
class SeedResetResult {
  const SeedResetResult(
      {this.books = 0,
      this.categories = 0,
      this.itemCategories = 0,
      this.members = 0});
  final int books;
  final int categories;
  final int itemCategories;
  final int members;
  int get total => books + categories + itemCategories + members;
}

/// 预置行逐 uuid 补缺（2026-09-25 物品分类三犯根修）。
///
/// 与 [seedIfEmpty]/[seedItemsIfEmpty] 的「表非空即整表跳过」不同：本函数
/// **按种子 uuid 逐行判缺**——「books 在而 item_categories 缺」的部分缺失态
/// 也能补齐（实锚：注册流补种只调 seedIfEmpty 漏物品分类，残缺态推上服务器；
/// 用户自建行占表同样令表级守卫失效）。
///
/// 规则（与 [resetSeedLang] 一致，尊重用户改动）：
/// - 种子 uuid 不存在 → 按当前语言补播
/// - 已存在（含**改名**与**软删**）→ 一律不动——改名不覆盖、软删不复活
/// - 用户自建的非种子行 → 与本函数无关
Future<SeedResetResult> ensurePresetRows(AppDb db,
    {String? lang, SeedCatalog? catalog}) async {
  final cat = catalog ?? await loadSeedCatalog();
  final zh = (lang ?? await seedLang(db)) == 'zh';
  final now = nowUtcIso();
  var nBooks = 0, nCats = 0, nItemCats = 0;

  // 首启提速（2026-11-13 负责人「杀死重开 5 秒」批·实锚 1.3s 大头）：
  // 逐条 byUuid（100+ 次串行 SELECT）→ 三表各一次 uuid 预取（内存判缺，
  // 仅缺才 put——存量装通常零缺=零写入；存在性判定只看 uuid 明文列，
  // 密文态同样适用）
  Future<Set<String>> uuidsOf(String table) async {
    final rows = await (db.select(db.records)
          ..where((r) => r.table.equals(table)))
        .get();
    return rows.map((r) => r.uuid).toSet();
  }

  final bookUuids = await uuidsOf('books');
  if (!bookUuids.contains(cat.bookUuid)) {
    await db.rs.put('books', Book(
      uuid: cat.bookUuid,
      createdAt: now,
      updatedAt: now,
      name: zh ? cat.bookNameZh : cat.bookNameEn,
    ).toWire());
    nBooks++;
  }

  final catUuids = await uuidsOf('categories');
  for (final c in cat.categories) {
    if (catUuids.contains(c.uuid)) continue;
    await db.rs.put('categories', Category(
      uuid: c.uuid,
      createdAt: now,
      updatedAt: now,
      name: zh ? c.zh : c.en,
      kind: c.kind,
      parentUuid: c.parent.isEmpty ? null : c.parent,
      sortOrder: c.sort,
      fixedFlag: c.fixed,
    ).toWire());
    nCats++;
  }

  final itemCatUuids = await uuidsOf('item_categories');
  for (final c in cat.itemCategories) {
    if (itemCatUuids.contains(c.uuid)) continue;
    await db.rs.put('item_categories', ItemCategory(
      uuid: c.uuid,
      createdAt: now,
      updatedAt: now,
      kind: c.kind,
      name: zh ? c.zh : c.en,
      sortOrder: c.sort,
    ).toWire());
    nItemCats++;
  }

  return SeedResetResult(
      books: nBooks, categories: nCats, itemCategories: nItemCats);
}

/// 按当前语言重置预置数据（2026-09-01 负责人需求）。
/// 规则（保守，尊重用户改动）：
/// - 种子项**名字仍是任一语言版本的种子名**（未被改名）→ 重写为目标语言名
/// - 用户改过名的种子 → 跳过不动；软删的种子 → 不复活
/// - 从未播过的种子 uuid → 补播
/// - 用户自建的非种子数据 → 与本函数无关，永不触碰
/// 位置词典不在此处（见 LocationDict.resetSeeds，同样规则）。
Future<SeedResetResult> resetSeedLang(AppDb db, String lang,
    {SeedCatalog? catalog}) async {
  final cat = catalog ?? await loadSeedCatalog();
  final zh = lang == 'zh';
  final now = nowUtcIso();
  var nBooks = 0, nCats = 0, nItemCats = 0;

  // ---- 默认账本 ----
  final bookJ = await db.rs.byUuid('books', cat.bookUuid);
  final book = bookJ == null ? null : Book.fromWire(bookJ);
  final bookNames = {cat.bookNameZh, cat.bookNameEn};
  if (book == null) {
    await db.rs.put('books', Book(
      uuid: cat.bookUuid,
      createdAt: now,
      updatedAt: now,
      name: zh ? cat.bookNameZh : cat.bookNameEn,
    ).toWire());
    nBooks++;
  } else if (!book.deleted && bookNames.contains(book.name)) {
    final target = zh ? cat.bookNameZh : cat.bookNameEn;
    if (book.name != target) {
      await db.rs.put('books', {...book.toWire(), 'name': target, 'updated_at': now});
      nBooks++;
    }
  }

  // ---- 账本分类 ----
  for (final c in cat.categories) {
    final rowJ = await db.rs.byUuid('categories', c.uuid);
    final row = rowJ == null ? null : Category.fromWire(rowJ);
    if (row == null) {
      await db.rs.put('categories', Category(
        uuid: c.uuid,
        createdAt: now,
        updatedAt: now,
        name: zh ? c.zh : c.en,
        kind: c.kind,
        parentUuid: c.parent.isEmpty ? null : c.parent,
        sortOrder: c.sort,
      ).toWire());
      nCats++;
    } else if (!row.deleted && (row.name == c.zh || row.name == c.en)) {
      final target = zh ? c.zh : c.en;
      if (row.name != target) {
        await db.rs.put('categories', {...row.toWire(), 'name': target, 'updated_at': now});
        nCats++;
      }
    }
  }

  // ---- 物品分类 ----
  for (final c in cat.itemCategories) {
    final rowJ = await db.rs.byUuid('item_categories', c.uuid);
    final row = rowJ == null ? null : ItemCategory.fromWire(rowJ);
    if (row == null) {
      await db.rs.put('item_categories', ItemCategory(
        uuid: c.uuid,
        createdAt: now,
        updatedAt: now,
        kind: c.kind,
        name: zh ? c.zh : c.en,
        sortOrder: c.sort,
      ).toWire());
      nItemCats++;
    } else if (!row.deleted && (row.name == c.zh || row.name == c.en)) {
      final target = zh ? c.zh : c.en;
      if (row.name != target) {
        await db.rs.put('item_categories', {...row.toWire(), 'name': target, 'updated_at': now});
        nItemCats++;
      }
    }
  }

  // ---- 记账成员（2026-12-06 成员批）：预置六条同款规则 ----
  var nMembers = 0;
  for (final m in kMemberSeeds) {
    final j = await db.rs.byUuid('members', m.uuid);
    final row = j == null ? null : MemberEntry.fromWire(j);
    if (row == null) {
      await db.rs.put('members', MemberEntry(
        uuid: m.uuid,
        createdAt: now,
        updatedAt: now,
        name: zh ? m.zh : m.en,
        sortOrder: m.sortOrder,
      ).toWire());
      nMembers++;
    } else if (!row.deleted && (row.name == m.zh || row.name == m.en)) {
      final target = zh ? m.zh : m.en;
      if (row.name != target) {
        await db.rs.put(
            'members', {...row.toWire(), 'name': target, 'updated_at': now});
        nMembers++;
      }
    }
  }

  return SeedResetResult(
      books: nBooks, categories: nCats, itemCategories: nItemCats, members: nMembers);
}

// ---------- 预置收敛统一件（2026-12-07 治本：iPhone 成员清退未生效实锚） ----------
//
// 实锚（货不对板第二次）：1.13.0 播六分法成员，1.13.1 清退——但播种链只在
// main 的「新库分支」（!e2eeOn）跑——**E2EE 已启用设备（真实账号全部如此）
// 冷启动完全跳过种子链**，清退永远没机会执行（用户 iPhone 1.13.1 实锚）。
// 治本三律：
// ①**版本化幂等收敛**（本函数）：预置播种+旧预置清退+meta 版本标记——
//   已收敛（版本相同）零成本跳过；未收敛时一次做全；
// ②**挂 MasterKey 解锁钩子**（main 装配）：E2EE 设备每次解锁后收敛
//   （锁定态 put 会被 fail-closed 拒——解锁态必可写）；
// ③**显示层兜底**（provider 过滤旧 uuid）：数据层收敛滞后也不「货不对板」。
// 本件同时是分类体系 v2（sc2-* 全新目录）的收敛载体。

/// 预置目录版本（收敛标记）：v3=2026-12-08 二级扩充+固定支出标记
/// （v2=2026-12-07 需求层次六分法初版——50 条）
const String kPresetDataVersion = 'sc2-v3';

/// 预置收敛（幂等）：分类/成员播种 + 旧预置清退（旧 seed-cat-* 分类、
/// 旧六分法成员 uuid）+ 版本落 meta。已收敛（版本相同）=零写跳过。
/// [catalog] 测试注入（生产 rootBundle 加载——ensurePresetRows 同款口径）。
/// 返回 true=本次实际收敛（首装/升级）；false=已收敛。
Future<bool> ensurePresetData(AppDb db, {SeedCatalog? catalog}) async {
  final done = await db.getMeta('preset_data_version');
  if (done == kPresetDataVersion) return false;
  final lang = await seedLang(db);
  final now = nowUtcIso();

  // ① v2 目录播种（逐 uuid 判缺——ensurePresetRows 同款快路径）
  await ensurePresetRows(db, lang: lang, catalog: catalog);
  await db.memberDao.seedMembersIfEmpty(lang);

  // ② 旧分类清退：旧目录前缀 seed-cat-* 且不在 v2 集合 → 软删（墓碑同步
  //    两端一致；用户自建分类无该前缀，永不触碰）
  final cat = catalog ?? await loadSeedCatalog();
  final v2Uuids = cat.categories.map((c) => c.uuid).toSet();
  final oldCats = await (db.select(db.records)
        ..where((r) =>
            r.table.equals('categories') & r.deleted.equals(false)))
      .get();
  var retired = 0;
  for (final row in oldCats) {
    if (!row.uuid.startsWith('seed-cat-') || v2Uuids.contains(row.uuid)) {
      continue;
    }
    await db.rs.touchDeleted('categories', row.uuid, true, now);
    retired++;
  }
  // ③ fixed 对齐（2026-12-08 债2：固定支出标记体系随 v3 目录恢复——概览
  //    「固定/变动」分层数据源）：预置行 fixed_flag 与目录不一致 → 按
  //    目录刷（fixed=结构属性非用户数据；仅预置 uuid 行，自建分类不触碰）
  var fixedAligned = 0;
  final fixedMap = <String, bool>{
    for (final c in cat.categories) c.uuid: c.fixed
  };
  for (final row in oldCats) {
    if (!v2Uuids.contains(row.uuid)) continue;
    final j = await db.rs.byUuid('categories', row.uuid);
    if (j == null) continue;
    final curFixed = j['fixed_flag'] as bool? ?? false;
    final want = fixedMap[row.uuid] ?? false;
    if (curFixed != want) {
      await db.rs.put('categories', {...j, 'fixed_flag': want, 'updated_at': now});
      fixedAligned++;
    }
  }
  await db.setMeta('preset_data_version', kPresetDataVersion);
  if (retired > 0) {
    diagLog.i('seed', '预置收敛：清退旧分类 $retired 条（v2 目录上线）');
  }
  if (fixedAligned > 0) {
    diagLog.i('seed', '预置收敛：fixed 对齐 $fixedAligned 条');
  }
  return true;
}
