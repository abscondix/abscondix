#!/usr/bin/env python3
"""install_ios.py — iPhone 装机（从 install_devices.py 拆分，2026-11-13）。

用法：python3 src/app/install_ios.py
行为：检测已连接 iPhone（xcrun devicectl）→ 安装 Runner.app；
     产物缺失时提示先构建（或直接用 run.py install ios 自动串构建）。
注意：免费个人签名 7 天过期——过期后重跑 build_ios.py 重签再装。
"""
import os
import subprocess
import sys


def _find_repo(here):
    for cand in (os.path.dirname(here),
                 os.path.dirname(os.path.dirname(here))):
        if os.path.isfile(os.path.join(cand, 'pubspec.yaml')) or \
           os.path.isfile(os.path.join(cand, 'package.json')):
            return cand
    return os.path.dirname(os.path.dirname(here))


REPO = _find_repo(os.path.dirname(os.path.abspath(__file__)))
APP_PATH = os.path.join(REPO, 'dist', 'ios', 'Runner.app')


def _distVersion() -> str:
    """dist 产物实际版本（Info.plist）——读取失败返回 '?'。"""
    try:
        import plistlib
        with open(os.path.join(APP_PATH, 'Info.plist'), 'rb') as pf:
            pl = plistlib.load(pf)
        return f"{pl.get('CFBundleShortVersionString', '')}+{pl.get('CFBundleVersion', '')}"
    except Exception:
        return '?'


def _pubVersion() -> str:
    with open(os.path.join(REPO, 'src', 'app', 'pubspec.yaml')) as f:
        for line in f:
            if line.startswith('version:'):
                return line.split(':')[1].strip()
    return ''


def ios_connected() -> list[str]:
    """已连接 iPhone UDID（connected/available 两态都算——2026-11-06 实锚）。"""
    try:
        out = subprocess.run(['xcrun', 'devicectl', 'list', 'devices'],
                             capture_output=True, text=True, timeout=30).stdout
        udid_list = []
        for line in out.splitlines():
            if 'physical' in line and ('connected' in line or 'available' in line):
                for p in line.split():
                    if len(p) == 25 and p[0].isdigit() and '-' in p:
                        udid_list.append(p)
        return udid_list
    except Exception:
        return []


def install_ios(udid: str, app_path: str) -> bool:
    print(f'[install-ios] iPhone {udid[:16]}... ← Runner.app...')
    r = subprocess.run(
        ['xcrun', 'devicectl', 'device', 'install', 'app',
         '--device', udid, app_path],
        capture_output=True, text=True, timeout=300)
    ok = r.returncode == 0
    print(f'[install-ios] iPhone: '
          f'{"✓" if ok else "✗ " + (r.stderr or r.stdout)[-200:]}')
    return ok


def main() -> int:
    udids = ios_connected()
    if not udids:
        print('[install-ios] 无 iPhone 连接（数据线已插、本机已信任？）')
        return 1
    if not os.path.isdir(APP_PATH):
        print(f'[install-ios] 产物缺失：{APP_PATH}——先跑 '
              f'python3 src/app/build_ios.py（或 run.py install ios）')
        return 1
    # 版本闸（2026-12-05 实锚立闸）：dist 产物必须==pubspec 版本——防旧
    # Runner.app 冒充新构建装进手机（build 产物定位坑静默传旧包三天实锚）
    pub, actual = _pubVersion(), _distVersion()
    if pub and actual != pub:
        print(f'[install-ios] FAIL: dist 产物 {actual} ≠ pubspec {pub}'
              '——旧包冒充新构建，拒绝装机；先重跑 build_ios.py')
        return 1
    print(f'[install-ios] 版本闸通过：{actual}')
    installed = sum(1 for u in udids if install_ios(u, APP_PATH))
    if installed:
        print(f'INSTALL_IOS_DONE {installed} 台')
        return 0
    return 1


if __name__ == '__main__':
    sys.exit(main())
