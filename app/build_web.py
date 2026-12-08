#!/usr/bin/env python3
"""build_web.py — Web 端构建（产物 → dist/web/）。

用法：python3 src/app/build_web.py [--base-href /路径/]
产物：dist/web/（静态文件，可直接部署到任意 web 服务器）
"""
import argparse
import os
import shutil
import subprocess
import sys

# 双布局自适应（2026-11-06 实锚：src 布局 src/app|x → 上三级=仓根；根挂
# app|x → 上三级=仓外——按标志文件探测仓根，产物统一落 <仓根>/dist/）
def _find_repo(here):
    import os as _os
    for cand in (_os.path.dirname(here),                # 根挂：app|x 的上级
                 _os.path.dirname(_os.path.dirname(here))):  # 上一级（源码根）
        if _os.path.isfile(_os.path.join(cand, 'pubspec.yaml')) or \
           _os.path.isfile(_os.path.join(cand, 'package.json')):
            return cand
    return _os.path.dirname(_os.path.dirname(here))

REPO = _find_repo(os.path.dirname(os.path.abspath(__file__)))
APP = os.path.join(REPO, 'src', 'app')
OUT = os.path.join(REPO, 'dist', 'web')
FLUTTER = '/opt/homebrew/bin/flutter'


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument('--base-href', default='/',
                    help='部署子路径（根部署=/，子路径=/app/ 等）')
    a = ap.parse_args()

    if os.path.exists(OUT):
        shutil.rmtree(OUT)
    os.makedirs(OUT)

    print(f'[build-web] base-href={a.base_href} 构建中（约 2-4 分钟）...')
    # 版本 dart-defines（2026-11-06 实锚：不传=管理页版本显示 dev）
    import re as _re
    ver = '0.0.0'
    with open(os.path.join(APP, 'pubspec.yaml'), encoding='utf-8') as f:
        m = _re.search(r'^version:\s*(\S+)', f.read(), _re.M)
        if m:
            ver = m.group(1)
    r = subprocess.run(
        [FLUTTER, 'build', 'web', '--release',
         f'--base-href={a.base_href}',
         '--dart-define', f'APP_VERSION={ver.split("+")[0]}',
         '--dart-define', f'APP_BUILD_ID={ver}'],
        cwd=APP, timeout=900)
    if r.returncode != 0:
        print('[build-web] FAIL')
        return 1

    # 复制全部产物（含 flutter 自定义静态件）；dirs_exist_ok=True
    # （2026-11-24 实锚：与 run.py deploy 内建 build_web 并发时 icons
    # 撞 FileExistsError——rmtree 起点防不了并发，copytree 幂等才防得住）
    src = os.path.join(APP, 'build', 'web')
    for item in os.listdir(src):
        s = os.path.join(src, item)
        d = os.path.join(OUT, item)
        if os.path.isdir(s):
            shutil.copytree(s, d, dirs_exist_ok=True)
        else:
            shutil.copy2(s, d)
    # SW 缓存幽灵防护（2026-11-22 PWA 增强批改版）：
    # 删 Flutter 自动生成的 service worker（用自定义 sw.js 替代——
    # NetworkFirst 策略解决旧版缓存问题）；manifest.json 保留（PWA 必需）
    for f in ('flutter_service_worker.js',):
        p = os.path.join(OUT, f)
        if os.path.exists(p):
            os.remove(p)
    n = len(os.listdir(OUT))
    print(f'[build-web] 产物：{OUT}（{n} 项）')
    return 0


if __name__ == '__main__':
    sys.exit(main())
