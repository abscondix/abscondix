#!/usr/bin/env python3
"""hash_web_fonts.py — 字体文件名内容哈希化（缓存击穿，2026-09-16）。

背景：nginx 对 /assets/ 用 `immutable` 永久缓存，而字体文件名无内容哈希 →
字体子集/图标集变化后老客户端永不更新（实锚：六 tab 图标空白 + Noto 缺字回退警告）。
本步骤在 flutter build web 之后，把 FontManifest.json 引用的字体文件改名为
`<stem>.<sha256前8><ext>` 并回写 manifest —— 内容变则 URL 变，自动击穿缓存，
无需用户清浏览器缓存。

安全性：字体路径只出现在 FontManifest.json（已核实 main.dart.js / bootstrap /
index.html 均不硬编码），AssetManifest.bin 不含字体项，故改名+回写 manifest 足够。

用法：python scripts/hash_web_fonts.py app/build/web
"""
import hashlib
import io
import json
import os
import re
import shutil
import sys

_HASHED = re.compile(r'\.[0-9a-f]{8}\.(otf|ttf|woff2?)$', re.I)


def main() -> int:
    if len(sys.argv) < 2:
        print('[hash-fonts] FAIL: 需要 <web_out_dir>')
        return 1
    out = sys.argv[1]
    man = os.path.join(out, 'assets', 'FontManifest.json')
    if not os.path.isfile(man):
        print(f'[hash-fonts] FAIL: {man} missing')
        return 1

    entries = json.load(io.open(man, encoding='utf-8'))
    changed = 0
    for fam in entries:
        for f in fam.get('fonts', []):
            rel = f['asset']
            if _HASHED.search(rel):
                continue  # 已处理（幂等）
            src = os.path.join(out, 'assets', rel)
            if not os.path.isfile(src):
                print(f'[hash-fonts] WARN: missing {rel}')
                continue
            with open(src, 'rb') as fh:
                h = hashlib.sha256(fh.read()).hexdigest()[:8]
            stem, ext = os.path.splitext(rel)
            new_rel = f'{stem}.{h}{ext}'
            dst = os.path.join(out, 'assets', new_rel)
            if not os.path.exists(dst):
                # **保留原名副本**（copy 非 rename）：FontManifest.json 自身也被
                # nginx immutable 缓存 → 老客户端拿着旧 manifest 请求旧 URL——
                # 原名在、内容新（同一构建产物），不再 404（2026-09-16 实锚回归修复）
                shutil.copyfile(src, dst)
            f['asset'] = new_rel
            changed += 1
            print(f'[hash-fonts] {rel} -> {new_rel}（原名保留）')

    with io.open(man, 'w', encoding='utf-8') as fh:
        fh.write(json.dumps(entries, ensure_ascii=False))
    print(f'[hash-fonts] done: {changed} font assets hashed')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
