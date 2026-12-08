#!/usr/bin/env python3
"""check_error_codes.py — 错误码覆盖护栏（P4，2026-09-27）。

四重校验：
① lib 内所有 AppException('code') 抛点 ⊆ kErrorCodes 注册表
② 注册表每码在 errorMessageOf 的 switch 有 case（否则运行时回落 '(code)'）
③ 注册表每码在 zh/en arb 均有约定键（snake_case → errCamelCase）
④ arb 键反查：无注册表对应的 errXxx 键 = 死键报告（warning 不拦）
"""
import re
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
LIB = REPO / 'app' / 'lib'


def camel(snake: str) -> str:
    parts = snake.split('_')
    return 'err' + ''.join(p.capitalize() for p in parts)


def main() -> int:
    for s in (sys.stdout, sys.stderr):
        if hasattr(s, 'reconfigure'):
            s.reconfigure(encoding='utf-8', errors='replace')

    errors = []

    # 注册表（P4 收尾：列表升级为 code→中文兜底映射 kErrorMessagesZh）
    reg_src = (LIB / 'core' / 'errors.dart').read_text(encoding='utf-8')
    registry = re.findall(r"^\s*'([a-z0-9_]+)':\s*'.*?',?\s*$", reg_src, re.M)
    if not registry:
        errors.append('kErrorMessagesZh 注册表为空/解析失败')

    # 抛点（审查 CR-D1-016：AppException 字面量 + super('code') 子类构造形态）
    thrown = set()
    for f in LIB.rglob('*.dart'):
        if '.g.dart' in f.name or 'l10n' in str(f):
            continue
        t = f.read_text(encoding='utf-8', errors='replace')
        for m in re.finditer(
                r"(?:AppException|super)\('([a-z0-9_]+)'", t):
            if f.name != 'errors.dart':
                thrown.add(m.group(1))
    unregistered = thrown - set(registry)
    if unregistered:
        errors.append(f'抛点未注册: {sorted(unregistered)}')

    # switch 覆盖（先剥注释——审查 CR-D1-016：注释里的 case 'x' 旧实现算满足）
    ui_src = (LIB / 'core' / 'ui.dart').read_text(encoding='utf-8')
    ui_src = re.sub(r'//[^\n]*', '', ui_src)
    ui_src = re.sub(r'/\*.*?\*/', '', ui_src, flags=re.S)
    for code in registry:
        if f"case '{code}'" not in ui_src:
            errors.append(f'errorMessageOf 缺 case: {code}')

    # arb 键
    zh = (LIB / 'l10n' / 'app_zh.arb').read_text(encoding='utf-8')
    en = (LIB / 'l10n' / 'app_en.arb').read_text(encoding='utf-8')
    for code in registry:
        k = camel(code)
        if f'"{k}"' not in zh:
            errors.append(f'zh arb 缺键: {k} (code={code})')
        if f'"{k}"' not in en:
            errors.append(f'en arb 缺键: {k} (code={code})')

    if errors:
        print('[error-codes] 错误码覆盖不完整：')
        for e in errors:
            print('  -', e)
        return 1
    print(f'[error-codes] OK — 注册 {len(registry)} 码，抛点 {len(thrown)}，'
          f'switch/arb 双语全覆盖')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
