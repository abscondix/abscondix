#!/usr/bin/env python3
"""device_shot_ci.py — Android 模拟器截图回归（nightly CI，2026-10-19）。

流程：detect/启动 AVD（test36）→ flutter drive 采集 7 场景截图 →
device_visual_check 像素比对。模拟器在 CI runner 本机跑，
不依赖真机连接（真机 MIUI 安装限制/iOS 开发者模式两坑均绕开；iOS 模拟器
因 MLKit OCR 插件无模拟器 slice 不可用）。

用法：python3 scripts/device_shot_ci.py [--no-launch]
  （--no-launch=模拟器已在线时跳过自启——本地开发用）
基线更新：python3 scripts/device_visual_check.py --update-baselines
终态：DEVICE_CI_OK / FAIL。
"""
import os
import shutil
import subprocess
import sys
import tempfile
import time

# ADB mDNS 关闭（2026-11-09 pipeline 489 三连败实锚）：adb 37.0.1（已是
# 官网 latest，无可升级）的 Rust mDNS 后端（zero_config.rs）处理局域网
# 无线调试设备的 _adb._tcp 记录时走异常路径，抛出撞上二进制坏 unwind
# 编码 → SIGABRT（nodaemon 实拍 "libunwind: stepWithCompactEncoding -
# invalid compact unwind encoding"；崩溃报告与 job 三次尝试逐一吻合）。
# 模拟器在线时 server 活不过 15s，flutter devices 恒 offline。本机只用
# USB/模拟器调试，禁 mDNS 零损失。设 env 而非命令行参数：server 由
# 任一 client 拉起（含 flutter 内嵌 adb），env 经所有子进程继承全覆盖。
os.environ['ADB_MDNS'] = '0'

_HERE = os.path.dirname(os.path.abspath(__file__))
# 双布局自适应（2026-11-07：src/oss/scripts→根 或 scripts→根）
_CAND = [os.path.dirname(_HERE), os.path.dirname(os.path.dirname(_HERE))]
REPO = next((r for r in _CAND
             if os.path.isdir(os.path.join(r, 'app'))
             or os.path.isdir(os.path.join(r, 'src', 'app'))), _CAND[0])
APP = os.path.join(REPO, 'src', 'app') if os.path.isdir(os.path.join(REPO, 'src', 'app')) else os.path.join(REPO, 'app')
SHOTS = os.path.join(APP, 'build', 'device_shots')
AVD = 'test36'
# Android 四个 ABI 的 sqlite3mc 产物（.gitignore 排除，不入库）；
# sqlite3 加密库经 third_party/sqlite3mc/ vendor 入仓（native assets 链）。
ABIS = ('arm64-v8a', 'armeabi-v7a', 'x86_64', 'x86')
JNI = os.path.join(APP, 'android', 'app', 'src', 'main', 'jniLibs')
# iOS 模拟器（iPhone 15 Pro——CI 同机固定 UDID；MLKit 移除后模拟器可构建）
IOS_SIM = 'E136EC6B-2583-43C7-8F15-305CD7CF7899'
EMU = os.path.expanduser('~/Library/Android/sdk/emulator/emulator')
ADB = os.path.expanduser('~/Library/Android/sdk/platform-tools/adb')
if not os.path.exists(ADB):
    ADB = 'adb'
if not os.path.exists(EMU):
    EMU = 'emulator'


# flutter 可执行（CI runner 的 shell PATH 未必含 brew 前缀——显式兜底）
FLUTTER = '/opt/homebrew/bin/flutter'
if not os.path.exists(FLUTTER):
    FLUTTER = 'flutter'


def emulator_serials(include_offline=False):
    """Android 模拟器 serial 列表（默认只在线；清理时含 offline）。"""
    try:
        out = subprocess.run([ADB, 'devices'], capture_output=True,
                             text=True, timeout=15).stdout
    except Exception:
        return []
    result = []
    for line in out.splitlines():
        if not line.startswith('emulator-'):
            continue
        if '\tdevice' in line or (include_offline and '\toffline' in line):
            result.append(line.split('\t')[0])
    return result


def emulator_serial():
    """首个在线 Android 模拟器 serial（无则 None）。"""
    serials = emulator_serials()
    return serials[0] if serials else None


def emulator_ready(serial, timeout=20):
    """模拟器就绪探针：boot_completed=1 + abi 可读 + package manager 可用。

    Flutter 的 targetPlatform 依赖 `adb shell getprop ro.product.cpu.abi`；
    该调用瞬时失败会把设备判为 unsupported 且 future 缓存不可逆
    （2026-10-19 pipeline 228/job 563 实锚：模拟器在列却匹配不上）。
    """
    try:
        boot = subprocess.run(
            [ADB, '-s', serial, 'shell', 'getprop', 'sys.boot_completed'],
            capture_output=True, text=True, timeout=timeout).stdout.strip()
        abi = subprocess.run(
            [ADB, '-s', serial, 'shell', 'getprop', 'ro.product.cpu.abi'],
            capture_output=True, text=True, timeout=timeout).stdout.strip()
        pm = subprocess.run(
            [ADB, '-s', serial, 'shell', 'pm', 'path', 'android'],
            capture_output=True, text=True, timeout=timeout).stdout.strip()
        return boot == '1' and bool(abi) and pm.startswith('package:')
    except Exception:
        return False


def stop_emulators():
    """关闭所有模拟器（含 offline 残骸——上一轮失败留下的 AVD 锁）。"""
    serials = emulator_serials(include_offline=True)
    if not serials:
        return True
    for serial in serials:
        print(f'[device-ci] 关闭旧模拟器 {serial} ...')
        try:
            subprocess.run([ADB, '-s', serial, 'emu', 'kill'],
                           capture_output=True, text=True, timeout=20)
        except Exception:
            pass
    deadline = time.time() + 60
    while time.time() < deadline:
        if not [s for s in emulator_serials(include_offline=True)
                if s in serials]:
            return True
        time.sleep(2)
    print('[device-ci] FAIL: 旧模拟器未退出（adb devices 仍在线/offline）')
    return False


def teardown_android():
    """收尾关停模拟器（2026-10-31 项目决策：qemu 常驻 3-5GB——只有需要时
    才启动，跑完立即关停释放内存，不常驻）。

    优雅路径 stop_emulators（adb emu kill，userdata 干净落盘）→ 仍有残留
    （adb server 已死时 emu kill 不可达/优雅退出超时）则 pkill 兜底 →
    pgrep 验证 qemu 进程清零，残留打 WARN（不判 FAIL——截图结果已出）。
    """
    stop_emulators()
    if subprocess.run(['pgrep', '-f', 'qemu-system'],
                      capture_output=True).returncode == 0:
        print('[device-ci] 优雅关停未清零——pkill qemu 兜底...')
        subprocess.run(['pkill', '-f', 'qemu-system'], capture_output=True)
        deadline = time.time() + 30
        while time.time() < deadline:
            if subprocess.run(['pgrep', '-f', 'qemu-system'],
                              capture_output=True).returncode != 0:
                break
            time.sleep(2)
    left = subprocess.run(['pgrep', '-f', 'qemu-system'],
                          capture_output=True).returncode == 0
    print('[device-ci] WARN: qemu 进程仍残留（需人工核查）' if left
          else '[device-ci] 模拟器已关停，qemu 进程清零（内存已释放）')


def boot_emulator():
    print(f'[device-ci] 启动 AVD {AVD}（冷启动）...')
    subprocess.Popen(
        [EMU, '-avd', AVD,
         # 冷启动：不加载可能损坏/脏的 quickboot 快照
         '-no-snapshot-load', '-no-snapshot-save', '-no-boot-anim',
         # 无头（CI/本机后台同款；窗口模式崩溃授权弹窗会阻塞启动实锚）
         '-no-window', '-gpu', 'swiftshader_indirect'],
        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
        start_new_session=True)
    deadline = time.time() + 300
    while time.time() < deadline:
        serial = emulator_serial()
        if serial and emulator_ready(serial):
            # 就绪后再稳 5s（首次 getprop/pm 偶发抖动实锚）
            time.sleep(5)
            print(f'[device-ci] {serial} boot 完成（boot_completed/abi/pm 就绪）')
            return serial
        time.sleep(5)
    return None


def reset_adb(one_device=None) -> bool:
    """重启 adb server，清掉跨会话 stale socket。

    2026-10-19 pipeline 231/job 576 实锚：iOS job 也会枚举 Android 设备，
    旧 adb server 占着 5037 但不应答 → `Address already in use`。
    CI 另传 one_device（模拟器 serial）：server 只连该 USB 目标，物理设备
    的独占冲突（e00002c5）不再能崩 server（adb 37 --one-device 实锚）。
    2026-10-25：adb daemon 启动间歇崩（macOS 27 + platform-tools 37：
    usb_osx 枚举 → libunwind crash → failed to start daemon；nightly
    327 三连败+本机复现实锚）——kill+start 整组 3 次退避重试（崩窗口
    秒级，退避绕过即恢复）。
    """
    for attempt in range(3):
        try:
            subprocess.run([ADB, 'kill-server'], capture_output=True,
                           text=True, timeout=20)
        except Exception:
            pass
        time.sleep(1)
        cmd = [ADB]
        if one_device:
            cmd += ['--one-device', one_device]
        cmd += ['start-server']
        try:
            rr = subprocess.run(cmd, capture_output=True, text=True,
                                timeout=60)
            if rr.returncode == 0:
                return True
            print(f'[device-ci] adb start-server 失败（第 {attempt + 1} 次）')
            print((rr.stderr or rr.stdout or '')[-1000:])
        except Exception as e:
            print(f'[device-ci] adb start-server 异常（第 {attempt + 1} 次）{e}')
        time.sleep(3)
    print('[device-ci] FAIL: adb daemon 连续 3 次起动失败')
    return False


def flutter_sees_android(serial: str) -> bool:
    """预检：Flutter 是否把该模拟器识别为 android-*（supported）。"""
    r = subprocess.run([FLUTTER, 'devices', '--device-timeout=120'],
                       cwd=APP, capture_output=True, text=True, timeout=180)
    out = (r.stdout or '') + (r.stderr or '')
    print((out or '').strip()[-2000:])
    return f'• {serial}' in out and '• android-' in out


def drive_android(serial: str, one_device=None) -> bool:
    """预检 + --no-pub drive；三层自愈：重置 adb 重探 → 再重探 → 杀模拟器
    重冷启动（2026-10-24 nightly 327 实锚：boot 完成后 adbd 掉线，
    flutter devices 恒 offline——重探无效，必须重 boot 才能恢复）。"""
    for attempt in range(3):
        if attempt == 2:
            print('[device-ci] 预检持续 offline——杀模拟器重冷启动...')
            if not stop_emulators():
                return False
            serial2 = boot_emulator()
            if serial2 is None:
                print('[device-ci] FAIL: 重冷启动失败')
                return False
            serial = serial2
        if not reset_adb(one_device=one_device):
            return False
        deadline = time.time() + 60
        while time.time() < deadline and not emulator_ready(serial):
            time.sleep(2)
        if not emulator_ready(serial):
            print(f'[device-ci] adb/模拟器未就绪（第 {attempt + 1} 次）')
            if attempt == 2:
                return False
            time.sleep(3)
            continue
        if not flutter_sees_android(serial):
            print(f'[device-ci] 预检未见 {serial}（第 {attempt + 1} 次）')
            if attempt == 2:
                print(f'[device-ci] FAIL: flutter devices 看不到 '
                      f'{serial}（android-*）')
                return False
            time.sleep(3)
            continue
        print(f'[device-ci] flutter drive -d {serial} ...'
              f'{"（重试）" if attempt else ""}')
        r = subprocess.run(
            [FLUTTER, 'drive', '--no-pub',
             '--driver=test_driver/integration_driver.dart',
             '--target=integration_test/screenshot_test.dart',
             '-d', serial,
             '--device-timeout=120',
             '--dart-define=SCREENSHOT_MODE=1'],
            cwd=APP, capture_output=True, text=True, timeout=900)
        if r.returncode == 0:
            print('\n'.join((r.stdout or '').splitlines()[-4:]))
            return True
        out = (r.stdout or '') + (r.stderr or '')
        print('== flutter drive STDOUT ==')
        print(r.stdout or '(空)')
        print('== flutter drive STDERR ==')
        print(r.stderr or '(空)')
        transient = ('No supported devices' in out or 'device offline' in out
                     or 'daemon not running' in out)
        if attempt == 1 or not transient:
            print(f'[device-ci] FAIL: flutter drive exit={r.returncode}')
            return False
        print('[device-ci] 设备发现瞬时失败——重置 adb 后重试 ...')
        time.sleep(3)
    return False


def ensure_jni_libs() -> bool:
    """2026-12-06 深审清理：原实现引用已退役的 fetch-android-sqlite.sh
    （jniLibs 方案已被 native assets/third_party vendor 替代，脚本已归档）
    ——sqlite3 加密库经 third_party/sqlite3mc/ 入仓，checkout 自带，
    此函数恒真；保留空壳防既有调用点（:352）NameError。"""
    return True


def run_android(serial: str, adb_one) -> int:
    """boot 后主体：截图采集+比对（任何退出路径由调用方 finally 关停模拟器）。"""
    # 反代/截图目录干净化（避免上次残留混入比对）
    subprocess.run(['rm', '-rf', SHOTS], timeout=15)
    # CI checkout 无生成物（*.g.dart/l10n 不入库）——drive 编译前置补齐
    #（app-test job 有同款三步；device 段独立跑必须自带——CI 实锚：
    # syncDao 未定义=build_runner 未跑）
    for step in ([FLUTTER, 'pub', 'get'],
                 [FLUTTER, 'gen-l10n'],
                 ['dart', 'run', 'build_runner', 'build',
                  '--delete-conflicting-outputs']):
        rr = subprocess.run(step, cwd=APP, capture_output=True, text=True,
                            timeout=600)
        if rr.returncode != 0:
            print(f'[device-ci] FAIL: {step[1]} exit={rr.returncode}')
            print((rr.stdout or '')[-2000:])
            print((rr.stderr or '')[-2000:])
            return 1
    # adb server 可能在 build 阶段被残留 transport 拖死——drive 前预检 +
    # --no-pub drive + 瞬时失败重试（2026-10-19 job 622 实锚：二次 pub get
    # 窗口内 emulator 掉线 → No supported devices）
    if not drive_android(serial, adb_one):
        return 1

    # 比对脚本=同目录兄弟件（2026-11-07 实锚：src 布局 REPO 解析到 src/，
    # src/scripts/ 不存在→比对静默跳败（stderr 被吞）——兄弟定位两种布局皆准）
    r2 = subprocess.run([sys.executable,
                         os.path.join(_HERE, 'device_visual_check.py')],
                        cwd=REPO, capture_output=True, text=True, timeout=180)
    print(r2.stdout.strip())
    if r2.stderr.strip():
        print('== device_visual_check STDERR ==')
        print(r2.stderr.strip())
    if r2.returncode != 0:
        return 1
    print('DEVICE_CI_OK')
    return 0


def main() -> int:
    no_launch = '--no-launch' in sys.argv
    ios = '--ios' in sys.argv
    if ios:
        return run_ios(no_launch)
    # CI：adb server 只连模拟器（--one-device），物理设备 USB 独占冲突不再
    # 崩 server（2026-10-19 pipeline 235/job 589 实锚 e00002c5）
    adb_one = None if no_launch else 'emulator-5554'
    # 先补原生库再启动模拟器：网络失败可快速报错，不浪费 boot 时间
    if not ensure_jni_libs():
        return 1
    # adb server 跨会话残留会同时毒化 Android/iOS 的设备枚举
    if not reset_adb(one_device=adb_one):
        return 1
    if no_launch:
        serial = emulator_serial()
        if serial is None:
            print('[device-ci] FAIL: 无在线 Android 模拟器（--no-launch 需先启动）')
            return 1
        if not emulator_ready(serial):
            print(f'[device-ci] FAIL: {serial} 在线但未就绪（boot/abi/pm 探针失败）'
                  '——去掉 --no-launch 可冷启动新模拟器')
            return 1
        return run_android(serial, adb_one)
    # CI：每轮冷启动，杜绝上一轮残留 app/脏快照把设备拖成 transient
    # unsupported（pipeline 228/job 563 实锚）
    if not stop_emulators():
        return 1
    serial = boot_emulator()
    if serial is None:
        print('[device-ci] FAIL: 模拟器冷启动失败')
        return 1
    # 内存纪律（2026-10-31 拍板）：CI 路径自启的模拟器跑完必须关停释放内存
    #（--no-launch 本地开发路径不动用户的模拟器）
    try:
        return run_android(serial, adb_one)
    finally:
        teardown_android()


def _run_steps(step):
    """跑生成物前置三步（pub get/gen-l10n/build_runner）。"""
    rr = subprocess.run(step, cwd=APP, capture_output=True, text=True,
                        timeout=600)
    if rr.returncode != 0:
        print(f'[device-ci] FAIL: {step[1]} exit={rr.returncode}')
        print((rr.stdout or '')[-2000:])
        print((rr.stderr or '')[-2000:])
        return False
    return True


def ios_drive_env():
    """iOS drive 专用环境：隐藏 Android SDK/adb，避免 Flutter 枚举 Android。

    Flutter 对 iOS 设备也会枚举 Android；CI launchd 环境打不开物理设备
    USB 接口（e00002c5），会拖崩 adb server 并让 iOS drive 误失败
    （2026-10-19 job 583 实锚：两个 adb server 同时抢 5037）。
    返回 (env, 临时目录)，用完删除。
    """
    sdk = tempfile.mkdtemp(prefix='no-android-sdk-')
    env = os.environ.copy()
    env['ANDROID_HOME'] = sdk
    env['ANDROID_SDK_ROOT'] = sdk
    # 兜底：PATH 里的 adb 也会被 whichAll 找到（ANDROID_HOME 无效时回退）
    env['PATH'] = os.pathsep.join(
        p for p in env.get('PATH', '').split(os.pathsep)
        if 'platform-tools' not in p
        and 'Android/sdk' not in p and 'Android/Sdk' not in p)
    return env, sdk


def run_ios(no_launch: bool) -> int:
    """iOS 模拟器截图（A 方案启用后：MLKit 已移除→模拟器可构建）。

    内存纪律（2026-10-31 拍板）：CI 自启的模拟器跑完必须 shutdown 释放
    内存（--no-launch 本地开发路径不动用户的模拟器）。
    """
    try:
        return _run_ios_body(no_launch)
    finally:
        if not no_launch:
            subprocess.run(['xcrun', 'simctl', 'shutdown', IOS_SIM],
                           capture_output=True, text=True, timeout=60)
            print('[device-ci] iOS 模拟器已 shutdown（内存已释放）')


def _run_ios_body(no_launch: bool) -> int:
    if not no_launch:
        subprocess.run(['xcrun', 'simctl', 'boot', IOS_SIM],
                       capture_output=True, text=True, timeout=120)
        # boot 命令异步返回——不等就绪即 drive 会 No supported devices
        # （2026-10-31 实锚：本机高负载时 boot 未完成，夜间红）。bootstatus
        # 阻塞至 Booted；-b 只报终态。
        rr = subprocess.run(['xcrun', 'simctl', 'bootstatus', IOS_SIM, '-b'],
                            capture_output=True, text=True, timeout=300)
        print(f'[device-ci] iOS sim bootstatus exit={rr.returncode}')
    subprocess.run(['rm', '-rf', SHOTS], timeout=15)
    for step in ([FLUTTER, 'pub', 'get'], [FLUTTER, 'gen-l10n'],
                 ['dart', 'run', 'build_runner', 'build',
                  '--delete-conflicting-outputs']):
        if not _run_steps(step):
            return 1
    print(f'[device-ci] flutter drive (iOS sim) ...')
    env, empty_sdk = ios_drive_env()
    try:
        r = subprocess.run(
            [FLUTTER, 'drive',
             '--no-pub',
             '--driver=test_driver/integration_driver.dart',
             '--target=integration_test/screenshot_test.dart',
             '-d', IOS_SIM,
             '--device-timeout=120',
             '--dart-define=SCREENSHOT_MODE=1'],
            cwd=APP, capture_output=True, text=True, timeout=900, env=env)
    finally:
        shutil.rmtree(empty_sdk, ignore_errors=True)
    if r.returncode != 0:
        print('== flutter drive STDOUT ==')
        print(r.stdout or '(空)')
        print('== flutter drive STDERR ==')
        print(r.stderr or '(空)')
        return 1
    print('\n'.join((r.stdout or '').splitlines()[-4:]))
    r2 = subprocess.run([sys.executable,
                         os.path.join(_HERE, 'device_visual_check.py'),
                         '--ios'],
                        cwd=REPO, capture_output=True, text=True, timeout=180)
    print(r2.stdout.strip())
    if r2.stderr.strip():
        print('== device_visual_check STDERR ==')
        print(r2.stderr.strip())
    print('DEVICE_CI_OK' if r2.returncode == 0 else 'DEVICE_VISUAL_FAIL')
    return r2.returncode


if __name__ == '__main__':
    sys.exit(main())
