#!/usr/bin/env python3
"""build_android.py — Android APK 构建（产物 → dist/android/）。

用法：python3 src/app/build_android.py [--dart-define KEY=VAL ...]
产物：dist/android/abscondix-latest.apk
"""
import os
import re as _re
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
OUT = os.path.join(REPO, 'dist', 'android')
FLUTTER = '/opt/homebrew/bin/flutter'


def _apkBuildInfo(apk: str) -> 'tuple[str, str] | None':
    """APK 实际 (versionName, versionCode)（aapt2 dump badging）。

    2026-12-04 版本闸（实锚：服务器 flag 1.12.1+253 而实际 APK 1.11.1，
    用户装完反而降级）：dist 产物可能与 pubspec 脱钩（ensure 跳过旧产物），
    构建与部署两端都必须以 APK 实际内容为准。
    2026-12-05 追修：比对**完整版本**（含 build id）——versionName 同而
    build id 旧的产物同样是旧包（Android 覆盖安装按 versionCode 严格
    递增判定）。versionCode 带 split-per-abi 偏移（arm64-v8a +2000）。
    """
    import glob as _glob
    cands = sorted(_glob.glob(os.path.expanduser(
        '~/Library/Android/sdk/build-tools/*/aapt2')))
    if not cands:
        return None
    try:
        r = subprocess.run([cands[-1], 'dump', 'badging', apk],
                           capture_output=True, text=True, timeout=60)
    except Exception:
        return None
    if r.returncode != 0:
        return None
    m = _re.search(r"package:.*?versionCode='(\d+)' versionName='([^']+)'",
                   r.stdout)
    return (m.group(2), m.group(1)) if m else None


def _buildIdMatches(apk_code: str, pub_ver: str) -> bool:
    """split-per-abi 偏移族匹配：versionCode ∈ {buildId, +1000, +2000, +3000}。"""
    if '+' not in pub_ver:
        return True
    build = pub_ver.split('+')[1]
    return apk_code.isdigit() and build.isdigit() and int(apk_code) in {
        int(build) + off for off in (0, 1000, 2000, 3000)}


def main() -> int:
    os.makedirs(OUT, exist_ok=True)
    ver = ''
    with open(os.path.join(APP, 'pubspec.yaml')) as f:
        for line in f:
            if line.startswith('version:'):
                ver = line.split(':')[1].strip()
                break
    print(f'[build-android] {ver} 构建中（约 3-5 分钟）...')
    r = subprocess.run(
        # --split-per-abi 出 arm64-v8a 分包（旧 build_apk.py 同款；重整批
        # 误写 --arm64 非法旗标实锚 2026-11-05——flutter 无此选项）
        [FLUTTER, 'build', 'apk', '--release', '--split-per-abi',
         '--dart-define', f'APP_VERSION={ver.split("+")[0]}',
         '--dart-define', f'APP_BUILD_ID={ver}'],
        cwd=APP, timeout=900)
    if r.returncode != 0:
        print('[build-android] FAIL')
        return 1
    src_apk = os.path.join(APP, 'build', 'app', 'outputs', 'apk', 'release',
                           'app-arm64-v8a-release.apk')
    dst = os.path.join(OUT, 'abscondix-latest.apk')
    shutil.copy2(src_apk, dst)
    # 版本一致性自检（2026-12-04 立闸；2026-12-05 补 build id 完整比对）：
    # 产物实际 (versionName, versionCode) 必须==pubspec 完整版本——
    # 不符=构建链路本身出错，FAIL 拒绝交付（deploy 端另有同款闸）。
    bi = _apkBuildInfo(dst)
    if bi is None:
        print('[build-android] WARN: aapt2 不可用或解析失败，跳过版本自检')
    else:
        actual_name, actual_code = bi
        if actual_name != ver.split('+')[0] or not _buildIdMatches(actual_code, ver):
            print(f'[build-android] FAIL: 产物 {actual_name}+{actual_code} ≠ pubspec {ver}')
            return 1
        print(f'[build-android] 版本自检通过：{actual_name}+{actual_code}')
    print(f'[build-android] 产物：{dst}（{os.path.getsize(dst) // 1024 // 1024}MB）')
    return 0


if __name__ == '__main__':
    sys.exit(main())
