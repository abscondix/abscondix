#!/usr/bin/env python3
"""check_brand_case.py — 品牌形态一致性护栏（2026-11-05 P1 批；规则源
docs/brand.md §一·五——公开仓侧本脚本即规则执法面）。

形态规则（三层）：
  display    = 首字母大写（一切用户可见名称）
  identifier = 全小写（技术标识符）
  wordmark   = 全大写（仅文档标题/宣传——代码内禁用）

权威源：本仓 Android `app_name`（display 面）——推导品牌 token 后
横向校验其余面一致；不依赖仓外文件（brand.json 不随仓分发）。

执法面：
  1. display 面一致：Android app_name（默认 locale）/ iOS CFBundleDisplayName /
     web manifest name+short_name / web <title> / l10n appTitle（zh+en）
  2. identifier 面：iOS CFBundleName == 小写形态
  3. wordmark 禁入代码：src/app/lib + src/server/src 不得出现全大写品牌串
     （测试文件豁免——brand_test 断言三形态属合法字面量）

用法：python3 scripts/check_brand_case.py  （仓根执行；双布局自适应）
退出码：0=净；1=有命中（逐条列出）。
"""
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))


def find_app_root():
    """双布局：根挂 <root>/app 或 src 前缀 <root>/src/app。返回 app 目录。"""
    for cand in (os.path.join(os.path.dirname(HERE), 'app'),
                 os.path.join(os.path.dirname(os.path.dirname(HERE)), 'app')):
        if os.path.isfile(os.path.join(cand, 'pubspec.yaml')):
            return cand
    return None


def read(path):
    try:
        with open(path, encoding='utf-8') as f:
            return f.read()
    except OSError:
        return None


def main() -> int:
    app = find_app_root()
    if not app:
        print('[brand-case] FAIL: 未找到 app 目录（pubspec.yaml）')
        return 1
    repo = os.path.dirname(app)
    hits = []

    def check(label, actual, expected):
        if actual is None:
            hits.append(f'{label}: 文件缺失或未解析出值')
        elif actual != expected:
            hits.append(f'{label}: "{actual}" ≠ 形态值 "{expected}"')

    # 权威源：Android 默认 locale app_name（display 面）
    m = re.search(r'<string name="app_name">([^<]+)</string>',
                  read(os.path.join(app, 'android/app/src/main/res/values/strings.xml')) or '')
    if not m:
        print('[brand-case] FAIL: 权威源 app_name 未解析（values/strings.xml）')
        return 1
    display = m.group(1).strip()
    identifier = display.lower()
    wordmark = display.upper()

    # 1. display 面横向一致
    zh = read(os.path.join(app, 'android/app/src/main/res/values-zh/strings.xml'))
    mzh = re.search(r'<string name="app_name">([^<]+)</string>', zh or '')
    if mzh and mzh.group(1).strip().isascii():  # 中文品牌名落地后（非 ASCII）豁免
        check('Android zh app_name', mzh.group(1).strip(), display)

    plist = read(os.path.join(app, 'ios/Runner/Info.plist')) or ''
    mdn = re.search(r'CFBundleDisplayName</key>\s*<string>([^<]+)</string>', plist)
    _dn = mdn.group(1).strip() if mdn else None
    if _dn is not None and _dn != display and not _dn.isascii():
        pass  # 中文品牌名（非 ASCII）=合法 display 面
    else:
        check('iOS CFBundleDisplayName', _dn, display)
    mname = re.search(r'CFBundleName</key>\s*<string>([^<]+)</string>', plist)
    check('iOS CFBundleName（identifier 面）', mname.group(1).strip() if mname else None, identifier)

    manifest = read(os.path.join(app, 'web/manifest.json')) or ''
    for key in ('name', 'short_name'):
        mm = re.search(rf'"{key}"\s*:\s*"([^"]+)"', manifest)
        _v = mm.group(1).strip() if mm else None
        if key == 'name' and _v is not None and not _v.isascii():
            pass  # 含中文品牌名=合法
        else:
            check(f'web manifest {key}', _v, display)

    title = re.search(r'<title>([^<]*)</title>',
                      read(os.path.join(app, 'web/index.html')) or '')
    _t = title.group(1).strip() if title else None
    if _t is not None and not _t.isascii():
        pass  # 中文品牌（2026-11-08 web 面 zh-first）=合法 display 面
    else:
        check('web <title>', _t, display)

    for arb in ('app_zh.arb', 'app_en.arb'):
        mm = re.search(r'"appTitle"\s*:\s*"([^"]+)"',
                       read(os.path.join(app, 'lib/l10n', arb)) or '')
        _t = mm.group(1).strip() if mm else None
        if arb == 'app_zh.arb' and _t is not None and not _t.isascii():
            pass  # 中文品牌名=合法
        else:
            check(f'l10n {arb} appTitle', _t, display)

    # 2. wordmark 禁入代码（测试目录豁免——三形态断言属合法字面量）
    code_roots = [os.path.join(app, 'lib'),
                  os.path.join(repo, 'server/src')]
    for root in code_roots:
        if not os.path.isdir(root):
            continue
        for dirpath, _dirs, files in os.walk(root):
            if '/test' in dirpath.replace(os.sep, '/'):
                continue
            for fn in files:
                if not fn.endswith(('.dart', '.ts')) or fn.endswith('.g.dart'):
                    continue
                p = os.path.join(dirpath, fn)
                for i, line in enumerate((read(p) or '').splitlines(), 1):
                    if wordmark in line:
                        hits.append(f'wordmark 入代码: {os.path.relpath(p, repo)}:{i}')

    # 3. 内部落地页（2026-11-08 实锚：go-landing 小写 abscondix 漏网——
    #    src 形态下的 ops/ 才扫）：品牌 token 一律 display 形态
    landing = os.path.join(repo, 'ops', 'deploy', 'go-landing', 'index.html')
    if os.path.isfile(landing):
        for i, line in enumerate((read(landing) or '').splitlines(), 1):
            for tok in re.findall(r'(?i)abscondix', line):
                if tok != display:
                    hits.append(
                        f'落地页非 display 形态 "{tok}": '
                        f'ops/deploy/go-landing/index.html:{i}')

    if hits:
        print(f'[brand-case] FAIL：{len(hits)} 处命中')
        for h in hits:
            print('  ' + h)
        return 1
    print(f'[brand-case] OK（display={display} / identifier={identifier} / '
          f'wordmark 仅文档）')
    return 0


if __name__ == '__main__':
    sys.exit(main())
