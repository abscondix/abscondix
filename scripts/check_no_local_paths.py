#!/usr/bin/env python3
"""check_no_local_paths.py — 公开仓本地绝对路径护栏（2026-10-20 文档清查批）。

背景：用户翻 abscondix 工作区时看到 `.dart_tool/**/build_hooks.d`、
`flutter_asserts.d` 里有本机用户主目录下的绝对路径。这些是 Flutter
构建生成的**未跟踪文件**（`.gitignore` 已覆盖），不在 Git 历史里；但公开
仓若误把生成物/本机配置 `git add -f` 进去，会泄漏个人目录结构。

本脚本只扫 Git **跟踪文件**（源仓侧扫导出集），命中以下形态即 red：
  - macOS/Linux 用户主目录下的绝对路径；
  - macOS 临时目录；
  - Windows 用户目录下的绝对路径。

用法：python3 scripts/check_no_local_paths.py
退出码：0=净；1=命中/无法读取 Git。
"""
import re
import subprocess
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
SELF = 'scripts/check_no_local_paths.py'

_USERS = 'Users'
_HOME = 'home'
_TMP = 'private/var/folders/'
PATTERNS = [
    ('本地绝对路径-Users', re.compile('/' + _USERS + '/[A-Za-z0-9._-]+/')),
    ('本地绝对路径-home', re.compile('/' + _HOME + '/[A-Za-z0-9._-]+/')),
    ('本地绝对路径-macOS临时区', re.compile('/' + _TMP)),
    ('本地绝对路径-Windows用户', re.compile(r'[A-Za-z]:\\Users\\[^\\\s]+')),
]


def tracked_files():
    # 本仓只扫公开文件集。
    sync_py = REPO / 'scripts' / 'sync_clean_repo.py'
    if sync_py.exists():
        try:
            sys.path.insert(0, str(REPO / 'scripts'))
            import sync_clean_repo as scr  # type: ignore
            return scr.export_set(), 'export-set'
        except Exception:
            pass
    r = subprocess.run(['git', 'ls-files'], cwd=REPO,
                       capture_output=True, text=True)
    if r.returncode != 0:
        print(f'LOCAL_PATHS_FAIL git ls-files rc={r.returncode}: '
              f'{(r.stderr or "").strip()[:200]}')
        return None, 'git'
    return [line for line in r.stdout.splitlines() if line], 'tracked'


def main() -> int:
    files, mode = tracked_files()
    if files is None:
        return 1
    hits = []
    for rel in files:
        if rel == SELF:
            continue
        p = REPO / rel
        if not p.is_file():
            continue
        try:
            data = p.read_bytes()
        except OSError:
            continue
        if b'\x00' in data:  # 二进制资产不按文本模式扫
            continue
        text = data.decode('utf-8', errors='replace')
        for i, line in enumerate(text.splitlines(), 1):
            for cat, pat in PATTERNS:
                if pat.search(line):
                    hits.append(f'{rel}:{i}: [{cat}] {line.strip()[:100]}')
    if hits:
        print(f'LOCAL_PATHS_FOUND {len(hits)}（{mode}）')
        for h in hits[:50]:
            print('  ' + h)
        if len(hits) > 50:
            print(f'  ... 还有 {len(hits) - 50} 条')
        return 1
    print(f'LOCAL_PATHS_OK {len(files)} files（{mode}）')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
