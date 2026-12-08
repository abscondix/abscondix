#!/usr/bin/env python3
"""build_font_subset.py — 中文字体子集重建（2026-09-10 治本：子集外字符回退
gstatic=离线破口，实锚字符 ¥ · — ⚠ ✓）。

字符集 = GB2312 全量 + ASCII + **全 arb 字符** + 防御性排版符号集
（箭头/数学/引号/勾叉等——新文案引入符号不再回退外网）。

源：fonts.googleapis.com css2 老 UA 返回完整 TTF（本机 google 域可达，
woff2 切片拼合难题绕开）。输出 woff2 x2 字重 → app/assets/fonts/。

用法：python scripts/build_font_subset.py [--keep-ttf]
判终态：输出 SUBSET_OK <regular字形数> <bold字形数>（缺字符即 exit 1）。
"""
import argparse
import glob
import os
import re
import subprocess
import sys
import tempfile
import urllib.request

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FONT_DIR = os.path.join(REPO, 'app', 'assets', 'fonts')
CSS_URL = ('https://fonts.googleapis.com/css2?'
           'family=Noto+Sans+SC:wght@400;700')
OLD_UA = 'Mozilla/4.0'  # 老 UA 拿完整 TTF（新 UA 是 woff2 切片）

# 输出文件名带版本后缀（FONT_VER）——缓存击穿：nginx 对 /assets/ 用 immutable
# 永久缓存且字体名无内容哈希，子集重建后老客户端永不更新（2026-09-16 实锚：
# Noto 缺字回退警告）。重建子集时把 FONT_VER +1，并同步改 pubspec 引用。
FONT_VER = '-v2'

# 防御性符号集：常用排版/数学/勾叉/单位（NotoSansSC 覆盖范围内的都进）。
# 区段补全 U+2651-279C（杂项符号）——2026-09-11 实锚：gstatic .88 分片回退
# 一次（当时区间起点差一位未根治）。
# 区段补全 U+2550-2595（制表符+方块）——2026-09-12 根因定位实锚：仪表盘净额
# 迷你条块字符 ▁▂▃▄▅▆▇█（U+2581-2588，dashboard_page._blocks）触发 .88 分片
# 回退（探针反查 css2 分区表：.88=U+2550-2650）；区间全量并入根治，无字形
# 码点由 pyftsubset 自动过滤，零体积代价。
DEFENSE_SYMBOLS = (
    '→←↑↓↔⇄·•×÷±≤≥≠≈∞…—――“”‘’„‟«»‹›「」『』（）《》〈〉【】'
    '✓✔✗✘✕○●◎□■△▲▽▼※§¶†‡°′″℃℉№㎡㎞㎏¥€£¢'
    + ''.join(chr(c) for c in range(0x2651, 0x279D))
    + ''.join(chr(c) for c in range(0x2550, 0x2596))
)


def build_charset():
    chars = set()
    # GB2312 全量（01-09 符号区 + 16-87 汉字区）
    for hi in range(0xA1, 0xF8):
        for lo in range(0xA1, 0xFF):
            try:
                chars.add(bytes([hi, lo]).decode('gb2312'))
            except UnicodeDecodeError:
                pass
    # ASCII 可见区
    chars.update(chr(c) for c in range(0x20, 0x7F))
    # 全 arb 字符（l10n 文案实际用到的任何字符——新文案守卫根基）
    for arb in glob.glob(os.path.join(REPO, 'app', 'lib', 'l10n', '*.arb')):
        with open(arb, encoding='utf-8') as f:
            chars.update(f.read())
    # 防御符号
    chars.update(DEFENSE_SYMBOLS)
    # 过滤：控制字符与占位垃圾（保留半角/全角空格——排版需要）
    return {c for c in chars
            if ord(c) >= 0x20 and (not c.isspace() or c in (' ', '\u3000'))}


def download_ttfs(cache_dir):
    # 缓存优先（2026-09-12 实锚：googleapis python TLS 握手超时网络波动——
    # TTF 为静态资产，双缓存齐即跳过 css2 解析与下载，离线可重建）
    cached = {}
    for w in ('400', '700'):
        dst = os.path.join(cache_dir, f'NotoSansSC-{w}.ttf')
        if os.path.isfile(dst):
            cached[w] = dst
    if len(cached) == 2:
        print('[font] TTF 缓存命中（跳过 css2/下载）')
        return cached
    req = urllib.request.Request(CSS_URL, headers={'User-Agent': OLD_UA})
    css = urllib.request.urlopen(req, timeout=60).read().decode('utf-8')
    urls = re.findall(r'url\((\S+?)\.ttf\)', css)
    weights = re.findall(r'font-weight:\s*(\d+)', css)
    if len(urls) != 2 or len(weights) != 2:
        print(f'[font] FAIL: css2 解析异常 urls={urls}')
        sys.exit(1)
    out = {}
    for w, u in zip(weights, urls):
        dst = os.path.join(cache_dir, f'NotoSansSC-{w}.ttf')
        if not os.path.isfile(dst):  # 缓存复用（幂等重跑）
            urllib.request.urlretrieve(u + '.ttf', dst)
            print(f'[font] downloaded {w}: {os.path.getsize(dst)} bytes')
        out[w] = dst
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--keep-ttf', action='store_true', help='保留源 TTF 缓存')
    a = ap.parse_args()

    charset = build_charset()
    text_file = os.path.join(tempfile.gettempdir(), 'abscondix-tools',
                             'subset_charset.txt')
    os.makedirs(os.path.dirname(text_file), exist_ok=True)
    with open(text_file, 'w', encoding='utf-8') as f:
        f.write(''.join(sorted(charset)))
    print(f'[font] charset: {len(charset)} chars')

    ttfs = download_ttfs(os.path.dirname(text_file))
    counts = {}
    for w, src in ttfs.items():
        dst = os.path.join(FONT_DIR, f'NotoSansSC-{"Regular" if w == "400" else "Bold"}{FONT_VER}.woff2')
        subprocess.run([
            sys.executable, '-m', 'fontTools.subset', src,
            f'--text-file={text_file}',
            '--flavor=woff2', '--layout-features=*', '--no-hinting',
            f'--output-file={dst}',
        ], check=True)
        from fontTools.ttLib import TTFont
        cmap = TTFont(dst).getBestCmap()
        counts[w] = len(cmap)
        print(f'[font] {dst}: {len(cmap)} glyphs, {os.path.getsize(dst)} bytes')
        if not a.keep_ttf:
            pass  # TTF 留缓存目录（temp/abscondix-tools，幂等复用）

    # 验证：arb 全字符必须全部命中（子集外字符回退 gstatic=离线破口）
    from fontTools.ttLib import TTFont
    merged = set()
    for p in glob.glob(os.path.join(FONT_DIR, 'NotoSansSC-*.woff2')):
        merged.update(TTFont(p).getBestCmap().keys())
    # dump 字表清单入库：font_guard_test 据此静态守卫（arb 新字符 ⊄ 子集 = FAIL）
    import json
    with open(os.path.join(FONT_DIR, 'subset_cmap.json'), 'w',
              encoding='utf-8') as f:
        json.dump(sorted(merged), f)
    arb_chars = set()
    for arb in glob.glob(os.path.join(REPO, 'app', 'lib', 'l10n', '*.arb')):
        with open(arb, encoding='utf-8') as f:
            arb_chars.update(f.read())
    miss = [hex(ord(c)) for c in sorted(arb_chars)
            if ord(c) >= 0x20 and ord(c) not in merged]
    if miss:
        print(f'[font] FAIL: arb 字符仍未命中: {miss}')
        sys.exit(1)
    print(f'SUBSET_OK {counts.get("400")} {counts.get("700")}')


if __name__ == '__main__':
    main()
