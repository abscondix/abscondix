#!/usr/bin/env python3
"""build_ios.py — iOS 构建（产物 → dist/ios/）。

用法：python3 src/app/build_ios.py
产物：dist/ios/Runner.app（Xcode 签名构建，可直装真机）
注意：iOS 无法远程下载安装（App Store/TestFlight 除外）——部署脚本不含 iOS。
"""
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
OUT = os.path.join(REPO, 'dist', 'ios')
FLUTTER = '/opt/homebrew/bin/flutter'


def main() -> int:
    os.makedirs(OUT, exist_ok=True)
    ver = ''
    with open(os.path.join(APP, 'pubspec.yaml')) as f:
        for line in f:
            if line.startswith('version:'):
                ver = line.split(':')[1].strip()
                break
    print(f'[build-ios] {ver} 构建中（约 3-5 分钟）...')
    # 两段式（2026-11-06 装机实锚）：flutter 无 provisioning 旗标——bundle id
    # 随品牌批变更后需 xcodebuild -allowProvisioningUpdates 现注册新描述文件
    # （免费个人签名同款路径；Team=Q23V23FUXX 已在工程内）
    r1 = subprocess.run(
        [FLUTTER, 'build', 'ios', '--config-only', '--release', '--codesign',
         '--dart-define', f'APP_VERSION={ver.split("+")[0]}',
         '--dart-define', f'APP_BUILD_ID={ver}'],
        cwd=APP, timeout=600)
    if r1.returncode != 0:
        print('[build-ios] FAIL(config-only)')
        return 1
    r = subprocess.run(
        ['xcrun', 'xcodebuild', '-workspace', 'Runner.xcworkspace',
         '-scheme', 'Runner', '-configuration', 'Release',
         '-sdk', 'iphoneos', '-allowProvisioningUpdates', '-quiet', 'build',
         # 固定 derivedDataPath（2026-12-05 实锚立闸）：xcodebuild 默认写
         # ~/Library DerivedData；固定到工程内使产物位置确定可控
         '-derivedDataPath', os.path.join(APP, 'build', 'ios-dd')],
        cwd=os.path.join(APP, 'ios'), timeout=1200,
        capture_output=True, text=True)
    if r.returncode != 0:
        out = (r.stdout or '') + (r.stderr or '')
        print(out[-1500:])
        if 'No Accounts' in out or 'No profiles' in out:
            print('\n[build-ios] 签名前置缺失（需人工操作，一次性）：\n'
                  '  ① 打开 Xcode → Settings → Accounts → 登录 Apple ID\n'
                  '     （免费个人账号即可——本工程 Team=Q23V23FUXX）\n'
                  '  ② 首次还需在 Xcode 打开 ios/Runner.xcworkspace，选中\n'
                  '     Runner target → Signing & Capabilities 确认\n'
                  '     "Automatically manage signing" 已勾选\n'
                  '  ③ 之后重跑本脚本（免费签名 7 天过期，过期同样重跑即可）')
        print('[build-ios] FAIL')
        return 1
    # 产物定位：固定 derivedDataPath（2026-12-05 实锚：原「flutter 路径
    # 优先」拿 build/ios/iphoneos 的**旧 Runner.app 冒充新构建**——那目录
    # 只有完整 flutter build 才更新，config-only+xcodebuild 组合下永远是
    # 旧物（11-29 的 1.12.1+253 连装三天）；产物存在性≠新鲜度，一律从
    # 本次 xcodebuild 的固定输出取）
    src_app = os.path.join(APP, 'build', 'ios-dd', 'Build', 'Products',
                           'Release-iphoneos', 'Runner.app')
    if not os.path.isdir(src_app):
        print('[build-ios] FAIL: xcodebuild 产物缺失（构建异常）')
        return 1
    # 版本自检（2026-12-05 立闸，同 Android 版闸语义）：产物 plist 实际
    # 版本必须==pubspec——不符=FAIL 拒绝交付（产物即所标版本）
    import plistlib
    with open(os.path.join(src_app, 'Info.plist'), 'rb') as pf:
        pl = plistlib.load(pf)
    actual = f"{pl.get('CFBundleShortVersionString', '')}+{pl.get('CFBundleVersion', '')}"
    if actual != ver:
        print(f'[build-ios] FAIL: 产物 {actual} ≠ pubspec {ver}——旧物冒充新构建')
        return 1
    print(f'[build-ios] 版本自检通过：{actual}')
    dst = os.path.join(OUT, 'Runner.app')
    if os.path.exists(dst):
        shutil.rmtree(dst)
    shutil.copytree(src_app, dst)
    print(f'[build-ios] 产物：{dst}')
    return 0


if __name__ == '__main__':
    sys.exit(main())
