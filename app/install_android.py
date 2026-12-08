#!/usr/bin/env python3
"""install_android.py — Android 装机（从 install_devices.py 拆分，2026-11-13）。

用法：python3 src/app/install_android.py [--apk 路径]
行为：检测已连接 Android 设备（adb devices）→ 覆盖安装（-r，数据保留）；
     产物缺失时提示先构建（或直接用 run.py install android 自动串构建）。
"""
import argparse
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
DIST = os.path.join(REPO, 'dist')
ADB = os.path.expanduser('~/Library/Android/sdk/platform-tools/adb')


def android_connected() -> list[str]:
    """已连接 serial（排除 offline/unauthorized；行形态 `<serial>\\tdevice`）。"""
    try:
        out = subprocess.run([ADB, 'devices'], capture_output=True, text=True,
                             timeout=15).stdout
        return [l.split('\t')[0] for l in out.splitlines()
                if '\tdevice' in l or '\temulator' in l]
    except Exception:
        return []


def install_android(serial: str, apk: str) -> bool:
    print(f'[install-android] {serial} ← {os.path.basename(apk)}...')
    r = subprocess.run([ADB, '-s', serial, 'install', '-r', apk],
                       capture_output=True, text=True, timeout=120)
    ok = 'Success' in r.stdout
    print(f'[install-android] {serial}: '
          f'{"✓" if ok else "✗ " + r.stdout[-120:]}')
    return ok


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument('--apk', default=os.path.join(
        DIST, 'android', 'abscondix-latest.apk'))
    a = ap.parse_args()
    serials = android_connected()
    if not serials:
        print('[install-android] 无 Android 设备连接（USB 调试已开？）')
        return 1
    if not os.path.exists(a.apk):
        print(f'[install-android] 产物缺失：{a.apk}——先跑 '
              f'python3 src/app/build_android.py（或 run.py install android）')
        return 1
    installed = sum(1 for s in serials if install_android(s, a.apk))
    if installed:
        print(f'INSTALL_ANDROID_DONE {installed} 台')
        return 0
    return 1


if __name__ == '__main__':
    sys.exit(main())
