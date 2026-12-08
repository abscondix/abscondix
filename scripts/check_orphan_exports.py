#!/usr/bin/env python3
"""check_orphan_exports.py — 孤儿公开函数护栏（2026-09-25 物品分类三犯根修配套）。

背景（坑档 §二.8）：71c33b9 修复只新增函数+测试、零调用接线——测试全绿但
生产行为未变，同一 bug 三犯。本脚本做机械兜底：扫描关键流程文件的**顶层
公开函数**，若在 app/lib 生产代码中（除定义处）零调用即报错退出。

边界（有意为之，勿教条化）：
- 只扫「流程接线类」文件（allowlist）——工具函数/只被测试用的纯函数不在此
  列（那类孤儿由人工 review/l10n 死键批类工具管）；
- 测试调用**不算**接线（正是三犯教训：测试测孤儿函数=绿但无效）；
- 误报用 ignore 名单显式豁免（带原因）。
用法：python scripts/check_orphan_exports.py  （verify_app.py 已挂，exit 1=失败）
"""
import re
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
LIB = REPO / 'app' / 'lib'

# 流程接线类文件（修复落点=必须有人调用才生效）
TARGET_FILES = [
    'features/sync/account_actions.dart',
    'features/sync/account_flows.dart',  # P3a 拆出：流程核心=接线事故高发区
]

# 显式豁免（函数名: 原因）
IGNORE = {
    'main': '入口',
    'localHasData': '公开包装（_localHasData 同义）——wipeDataForSwitch/测试共用',
}

# 顶层公开函数声明（行首无缩进、非 class 成员）：粗匹配返回类型+名+参数括号
DECL_RE = re.compile(
    r'^(?:Future<[^>]*?>|Stream<[^>]*?>|void|bool|int|double|num|String|'
    r'Map<[^>]*?>|List<[^>]*?>|Set<[^>]*?>|[A-Z]\w*(?:<[^>]*?>)?)\s+'
    r'([a-z]\w*)\s*\(')


def top_level_funcs(path: Path):
    """产出 (name, line_no)；只认顶层（缩进 0）且非注释行的函数声明。"""
    out = []
    for i, line in enumerate(path.read_text(encoding='utf-8').splitlines(), 1):
        if not line or line[0].isspace():
            continue
        if line.lstrip().startswith(('///', '//', '*', '@', '}', 'import', 'part', 'library')):
            continue
        m = DECL_RE.match(line)
        if m:
            out.append((m.group(1), i))
    return out


def prod_call_count(name: str, decl_file: Path) -> int:
    """app/lib 全树中该函数的调用次数（排除定义文件里的声明行本身）。"""
    cnt = 0
    for f in LIB.rglob('*.dart'):
        text = f.read_text(encoding='utf-8')
        if f == decl_file:
            # 定义文件内：剔除声明行，剩余出现（含文件内互调）仍算接线
            lines = text.splitlines()
            hits = [
                l for l in lines
                if re.search(rf'\b{re.escape(name)}\s*\(', l)
                and not DECL_RE.match(l)
            ]
            cnt += len(hits)
        else:
            cnt += len(re.findall(rf'\b{re.escape(name)}\s*\(', text))
    return cnt


def main() -> int:
    for s in (sys.stdout, sys.stderr):
        if hasattr(s, 'reconfigure'):
            s.reconfigure(encoding='utf-8', errors='replace')
    orphans = []
    for rel in TARGET_FILES:
        f = LIB / rel
        if not f.exists():
            print(f'[orphan] 文件缺失: {rel}')
            return 1
        for name, line in top_level_funcs(f):
            if name in IGNORE:
                continue
            calls = prod_call_count(name, f)
            if calls == 0:
                orphans.append(f'{rel}:{line} {name}()')
    if orphans:
        print('[orphan] 孤儿公开函数（零生产调用——修复接线类函数必须有调用方）：')
        for o in orphans:
            print('  -', o)
        print('  若确为「定义待将来用」，加 IGNORE 名单并注明原因。')
        return 1
    print('[orphan] OK — TARGET_FILES 公开函数全部有生产调用')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
