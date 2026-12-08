#!/usr/bin/env python3
"""device_visual_check.py — Android 真机截图视觉回归（2026-10-18 验收批：
App 截图测试机制——L1 golden（test VM）测不到真键盘/真弹层形态，本脚本
对 flutter drive 产出的真机截图做像素级比对（Pillow 阈值，口径同 e2e）。

用法：
  python scripts/device_visual_check.py            # 比对（基线在 test/device_goldens/）
  python scripts/device_visual_check.py --update-baselines   # 重出基线

前置：flutter drive 已跑完，截图在 app/build/device_shots/。
终态：DEVICE_VISUAL_OK / FAIL。
"""
import argparse
import shutil
import sys
from pathlib import Path

_HERE = Path(__file__).resolve().parent
# 双布局自适应（与 device_shot_ci 同款）
_CAND = [_HERE.parent, _HERE.parent.parent]
REPO = next((r for r in _CAND
             if (r / 'app').is_dir() or (r / 'src' / 'app').is_dir()), _CAND[0])
SHOTS = REPO / 'app' / 'build' / 'device_shots'
# 分平台基线（iOS 模拟器渲染分辨率与 Android 模拟器不同——2026-10-19）
_IS_IOS = '--ios' in sys.argv
BASELINES = REPO / 'app' / 'test' / ('device_goldens_ios' if _IS_IOS
                                     else 'device_goldens')
THRESHOLD_PCT = 1.5  # 与 e2e 口径一致（动态区少，阈值从严）

try:
    from PIL import Image, ImageChops
except ImportError:
    print('[device-visual] FAIL: 需要 Pillow（pip3 install pillow）')
    sys.exit(1)


def diff_pct(a: Path, b: Path) -> float:
    ia, ib = Image.open(a).convert('RGB'), Image.open(b).convert('RGB')
    if ia.size != ib.size:
        # 尺寸漂移（系统栏/分辨率变化）——整体视为差异，交人工判断
        return 100.0
    diff = ImageChops.difference(ia, ib)
    hist = diff.convert('L').histogram()
    changed = sum(hist[8:])  # 忽略 ≤8 灰阶噪声
    return changed * 100.0 / (ia.size[0] * ia.size[1])


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument('--update-baselines', action='store_true')
    ap.add_argument('--ios', action='store_true', help='iOS 模拟器基线集')
    args = ap.parse_args()

    if not SHOTS.exists() or not any(SHOTS.iterdir()):
        print('[device-visual] FAIL: 无截图——先跑 flutter drive（见 '
              'integration_test/screenshot_test.dart 头注释）')
        return 1

    if args.update_baselines:
        BASELINES.mkdir(parents=True, exist_ok=True)
        n = 0
        for f in sorted(SHOTS.glob('*.png')):
            shutil.copyfile(f, BASELINES / f.name)
            n += 1
            print(f'[device-visual] 基线 ← {f.name}')
        print(f'DEVICE_BASELINES_UPDATED {n}')
        return 0

    if not BASELINES.exists():
        print('[device-visual] FAIL: 无基线（--update-baselines 生成）')
        return 1

    fails = 0
    for f in sorted(SHOTS.glob('*.png')):
        base = BASELINES / f.name
        if not base.exists():
            print(f'[device-visual] FAIL {f.name}: 无基线')
            fails += 1
            continue
        pct = diff_pct(f, base)
        ok = pct <= THRESHOLD_PCT
        print(f'[device-visual] {"PASS" if ok else "FAIL"} {f.name} '
              f'{pct:.2f}%（阈值 {THRESHOLD_PCT}%）')
        if not ok:
            fails += 1
    # 基线有而本轮没截到的场景（场景被删/崩）——报缺
    for f in sorted(BASELINES.glob('*.png')):
        if not (SHOTS / f.name).exists():
            print(f'[device-visual] FAIL {f.name}: 本轮缺失（场景被删/崩溃）')
            fails += 1

    if fails:
        print(f'DEVICE_VISUAL_FAIL {fails}')
        return 1
    print('DEVICE_VISUAL_OK')
    return 0


if __name__ == '__main__':
    sys.exit(main())
