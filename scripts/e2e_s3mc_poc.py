#!/usr/bin/env python3
"""e2e_s3mc_poc.py — S3MC wasm 加密 VFS PoC 复验（2026-10-23，CI/runner 专用）。

背景（docs/design-web-atrest.md「PoC 突破记录」）：
- 已实锤：multipleciphers- VFS + PRAGMA key 加密链路工作+密文落盘；
- 疑点：跨 page 冷启动重载读回空库——本机 Playwright 环境不可信
  （serve 差异白屏史），需在 runner 稳定环境复验真假。

场景三步（同一 browser 同一 context，模拟「写入页关闭→新页读回」）：
  P1 写入页：dart PoC（加密 VFS 开库+key+写）→ 独立 JS 连接 dump 须见 blocks；
  BLANK 空白页：**不加载任何 dart 代码**，纯 JS 直连 IndexedDB dump——
       判定数据对「无 PoC 代码的新 page」是否可见（隔离疑点的关键探针）；
  P2 重载页：dart PoC phase2（对钥读取）——判定 SQLite 层能否读回。

结论矩阵（尾行 S3MC_POC_VERDICT_*）：
  ENV_FALSE_POSITIVE（环境假阳性）：BLANK 可见+P2 读回 → 加密可安全接线
  VFS_OR_S3MC_BUG（真阳）：BLANK 可见但 P2 空 → dart VFS/S3MC 互操作 bug
  STORAGE_ISOLATION（真阳-隔离）：BLANK 就不可见 → 存储分区/环境问题
用法：.e2e-venv/bin/python scripts/e2e_s3mc_poc.py
"""
import os
import shutil
import subprocess
import sys
import tempfile
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from e2e_web_proxy import serve as web_serve  # noqa: E402

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PORT_WEB = 8697
PASS, FAIL = [], []


def check(name, cond, detail=''):
    (PASS if cond else FAIL).append(name)
    print(f"  {'PASS' if cond else 'FAIL'}  {name}" + (f'  [{detail}]' if detail and not cond else ''))


INDEX_HTML = """<!DOCTYPE html><html><head><meta charset="utf-8"></head>
<body><script src="main.js"></script></body></html>"""

DUMP_JS = """async () => {
  return await new Promise(res => {
    const req = indexedDB.open('poc');
    req.onsuccess = () => {
      const db = req.result;
      const stores = [...db.objectStoreNames].join(',');
      if (!stores.includes('files')) { res('stores=' + stores); return; }
      const tx = db.transaction(['files', 'blocks'], 'readonly');
      const f = tx.objectStore('files').getAll();
      f.onsuccess = () => {
        const bcur = tx.objectStore('blocks').count();
        bcur.onsuccess = () => res('files=' + JSON.stringify(f.result) + ' blocks=' + bcur.result);
      };
      f.onerror = () => res('readERR');
    };
    req.onerror = () => res('openERR ' + req.error);
  });
}"""


def build_poc(workdir):
    """dart compile PoC + 拷 wasm + 页面壳。"""
    # pub get 自含（CI 独立 job 无先前 job 的 .dart_tool 副作用——2026-10-23
    # job 816 实锚：Undefined name IndexedDbFileSystem=package_config 缺失）
    r = subprocess.run(['flutter', 'pub', 'get'],
                       cwd=os.path.join(REPO, 'app'),
                       capture_output=True, text=True, timeout=300)
    if r.returncode != 0:
        print(r.stdout[-400:], r.stderr[-400:])
        raise SystemExit('[poc] FAIL: flutter pub get 失败')
    out = os.path.join(workdir, 'main.js')
    r = subprocess.run(
        ['dart', 'compile', 'js', 'tool/s3mc_poc.dart', '-o', out],
        cwd=os.path.join(REPO, 'app'), capture_output=True, text=True, timeout=300)
    if r.returncode != 0:
        print(r.stdout[-500:], r.stderr[-500:])
        raise SystemExit('[poc] FAIL: dart compile js 失败')
    shutil.copyfile(os.path.join(REPO, 'app', 'web', 'sqlite3mc.wasm'),
                    os.path.join(workdir, 'sqlite3mc.wasm'))
    with open(os.path.join(workdir, 'index.html'), 'w') as f:
        f.write(INDEX_HTML)
    with open(os.path.join(workdir, 'blank.html'), 'w') as f:
        f.write('<!DOCTYPE html><html><body></body></html>')


def console_poc_lines(page):
    out = []
    page.on('console', lambda m: out.append(m.text) if m.text.startswith('POC_') else None)
    return out


def main() -> int:
    from playwright.sync_api import sync_playwright

    with tempfile.TemporaryDirectory(prefix='s3mc_poc_') as td:
        build_poc(td)
        srv = web_serve(PORT_WEB, td, api_port=8791)
        base = f'http://127.0.0.1:{PORT_WEB}'
        try:
            with sync_playwright() as p:
                browser = p.chromium.launch()
                # ---- P1 写入页
                pg1 = browser.new_page()
                o1 = console_poc_lines(pg1)
                pg1.goto(f'{base}/index.html', timeout=30000)
                pg1.wait_for_timeout(8000)
                c1 = dict.fromkeys(o1)
                check('P1.1 加密 VFS 打开', any('OPEN_MC_OK' in t for t in c1))
                check('P1.2 写入', any('WRITE_OK' in t for t in c1))
                dump1 = pg1.evaluate(DUMP_JS)
                print(f'  [P1 dump] {dump1[:160]}')
                check('P1.3 独立连接见密文块',
                      'blocks=4' in dump1 or 'blocks=3' in dump1 or 'blocks=2' in dump1, dump1[:120])
                # ---- BLANK 探针+P2 重载：**同一 page 导航**（模拟真实刷新——
                # 跨 page 是 Playwright 存储分区特性，非真实场景；2026-10-23
                # job 819 实锚：跨 page 恒隔离，同 page 才是有效形态）
                pg1.goto(f'{base}/blank.html', timeout=30000)
                pg1.wait_for_timeout(1500)
                try:
                    dumpb = pg1.evaluate(DUMP_JS)
                except Exception as e:  # noqa: BLE001
                    dumpb = f'EVAL_ERR {str(e)[:80]}'
                print(f'  [BLANK dump] {dumpb[:160]}')
                blank_visible = 'blocks=' in dumpb and not dumpb.startswith(('EVAL_ERR', 'openERR', 'stores=')) \
                    and int(dumpb.rsplit('blocks=', 1)[1]) > 0
                check('BLANK 数据刷新后可见（同 page 探针）', blank_visible, dumpb[:120])

                # ---- P2 重载（同 page 再载 PoC：新 wasm 实例+VFS 重读）
                o2 = console_poc_lines(pg1)
                pg1.goto(f'{base}/index.html?phase=2', timeout=30000)
                pg1.wait_for_timeout(8000)
                c2 = dict.fromkeys(o2)
                for t in c2:
                    if 'PAGECOUNT' in t or 'GOOD_KEY' in t:
                        print(' ', t[:120])
                p2_read = any('GOOD_KEY_READ:MATCH' in t for t in c2)
                check('P2 对钥读回（刷新重载）', p2_read)
                browser.close()
        finally:
            srv.shutdown()

    # ---- 结论矩阵
    p1_ok = 'P1.3 独立连接见密文块' in PASS
    blank_ok = 'BLANK 数据刷新后可见（同 page 探针）' in PASS
    p2_ok = 'P2 对钥读回（刷新重载）' in PASS
    if p1_ok and blank_ok and p2_ok:
        print('\nS3MC_POC_VERDICT_OK（加密+持久化+刷新重载全链通过——可安全接线）')
        return 0
    if p1_ok and blank_ok and not p2_ok:
        print('\nS3MC_POC_VERDICT_VFS_OR_S3MC_BUG（真阳：dart VFS/S3MC 互操作 bug）')
        return 1
    print('\nS3MC_POC_VERDICT_STORAGE_ISOLATION（真阳-存储隔离/环境问题）')
    return 1


if __name__ == '__main__':
    raise SystemExit(main())
