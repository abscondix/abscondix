/// 种子语言兜底回归（2026-12-06 负责人实锚：系统中文+UI 中文，但记账
/// 弹层的账本/分类全英文——「Personal/Food & Dining/…」）。
///
/// 根因：注册/换号/启动三条播种链里两处直接 `getMeta('ui_locale')`——
/// 「跟随系统」时该 meta 为**空**（只有手选才写）→ lang=null → 种子按
/// 英文选套。`seedLang()`（方案 B 2026-09-01 就有）三处漏用。
/// 本测试钉死：任何 meta 状态下 seedLang 永不返回 null/空。
library;

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/seed_locale.dart';
import 'package:abscondix/data/app_db.dart';

void main() {
  late AppDb db;
  setUp(() async {
    db = AppDb.test(NativeDatabase.memory());
  });
  tearDown(() async {
    await db.close();
  });

  test('跟随系统（ui_locale 空）→ 系统语言兜底（非 null——英文种子根因）',
      () async {
    final lang = await seedLang(db);
    // 测试 VM 的 PlatformDispatcher.locale 是 en_US——断言走系统兜底路径
    // 且有确定输出（修复前：裸 getMeta 得 null 直接透传给种子选套=英文）
    expect(lang, isNotEmpty);
    expect(lang, anyOf('zh', 'en'), reason: '系统语言映射到 zh/en 种子套');
  });

  test('显式跟随系统（meta=system）→ 同兜底路径', () async {
    await db.setMeta('ui_locale', 'system');
    final lang = await seedLang(db);
    expect(lang, anyOf('zh', 'en'));
    expect(lang, isNot('system'), reason: 'system 占位不得透传给种子');
  });

  test('手选语言 → 直通（不被兜底覆盖）', () async {
    await db.setMeta('ui_locale', 'zh');
    expect(await seedLang(db), 'zh');
    await db.setMeta('ui_locale', 'en');
    expect(await seedLang(db), 'en');
  });

  test('ensureLocalPresets 注册链播种语言走 seedLang（修复断言）', () async {
    // 直接钉播种链的核心保证：跟随系统时 lang 非 null。
    // （ensureLocalPresets 本身走 ensurePresetRows——此处钉 seedLang 契约，
    // 流程级由 e2e S1 注册流覆盖中文系统的实际种子语言）
    await db.setMeta('ui_locale', null);
    final lang = await seedLang(db);
    expect(lang, isNotNull,
        reason: '注册链 lang=null → 种子英文名（2026-12-06 真机实锚）');
  });
}
