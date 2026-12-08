#!/usr/bin/env python3
"""check_test_anchors.py — 测试导航锚护栏（2026-09-29 改 tab 序事故沉淀）。

规则：app/test 内禁止用裸文本 finder 对六个导航 tab 标签做 tap/longPress
——必须经 navTab()（NavigationBar/Rail 双态+排除页面同名标题）。
裸锚的隐患：隐式依赖默认落地页/页面无同名文案（巧合性通过），tab 序或
落地页一变即连环爆（28 处事故实锚）。
"""
import re
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
TEST = REPO / 'app' / 'test'

TABS = ['记账', '仪表盘', '物品', '日程', '健康', '管理']

# 已豁免（path:line: 理由）——存量非导航用途（如断言/滚动内文案命中）
ALLOW = {
    # （当前零豁免——出现新豁免必须写明为何不是导航）
}


def main() -> int:
    for s in (sys.stdout, sys.stderr):
        if hasattr(s, 'reconfigure'):
            s.reconfigure(encoding='utf-8', errors='replace')
    bad = []
    pat = re.compile(
        r"\.(tap|longPress)\(\s*"
        r"(?:find\.text|find\.textContaining)\(\s*'"
        r"([^']*)'")
    for f in sorted(TEST.rglob('*.dart')):
        if not f.name.endswith('_test.dart'):
            continue
        rel = f.relative_to(REPO).as_posix()
        for i, line in enumerate(
                f.read_text(encoding='utf-8', errors='replace').splitlines(), 1):
            if f'{rel}:{i}' in ALLOW:
                continue
            m = pat.search(line)
            if not m:
                continue
            label = m.group(2)
            # 仅「恰好等于 tab 名」算导航锚——含 tab 词的按钮/子区入口
            # （'新增物品'/'数据管理'）是页面内动作，非导航（首版误报实锚）
            if label in TABS:
                bad.append(f'{rel}:{i} {m.group(1)}({label!r})')
    if bad:
        print('[test-anchors] 裸文本导航锚（必须 navTab()）：')
        for b in bad:
            print('  -', b)
        return 1
    print('[test-anchors] OK — 导航锚全部经 navTab()')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
