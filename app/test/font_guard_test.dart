/// 字体子集守卫（2026-09-10 治本防再犯）：
/// arb 文案字符 ⊄ NotoSansSC 子集字表 = FAIL——子集外字符 web 端会回退
/// fonts.gstatic.com 拉全集字体（离线优先红线破口）。
/// 字表清单由 `scripts/build_font_subset.py` 生成（subset_cmap.json，随字体入库）；
/// **新文案引入新字符导致本测试红时**：跑 `python scripts/build_font_subset.py`
/// 重建子集（源 TTF 自动缓存，幂等），commit 新 woff2 + json。
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('arb 全字符 ⊆ NotoSansSC 子集字表（离线红线：不回退 gstatic）', () {
    final cmapJson = File('assets/fonts/subset_cmap.json').readAsStringSync();
    final subset = (jsonDecode(cmapJson) as List).toSet();

    final arbChars = <String>{};
    for (final loc in ['app_zh.arb', 'app_en.arb']) {
      final text = File('lib/l10n/$loc').readAsStringSync();
      arbChars.addAll(text.runes.map(String.fromCharCode));
    }

    final missing = arbChars
        .where((c) => c.codeUnitAt(0) >= 0x20 && !subset.contains(c.codeUnitAt(0)))
        .toList();
    expect(missing, isEmpty,
        reason: '以下 arb 字符不在字体子集内（web 端将回退 gstatic，离线破口）：'
            '${missing.map((c) => 'U+${c.codeUnitAt(0).toRadixString(16)} $c').join(', ')}'
            '\n修复：python scripts/build_font_subset.py 重建子集后提交');
  });
}
