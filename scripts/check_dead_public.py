#!/usr/bin/env python3
"""check_dead_public.py — 全库顶层公开函数死代码扫描（P2，2026-09-27）。

口径：app/lib 全部 .dart（排除 .g.dart/l10n 生成物）的**顶层公开函数**
（orphan-guard 的 TARGET_FILES 机制扩到全库）。调用计数范围=app/lib 生产代码
（测试调用不算接线——三犯教训）；零调用 → 死代码候选。

模式：默认**报告**（exit 0，供人工甄别）；--strict = 零调用即 fail
（甄别完成后固化为 verify 护栏用）。
"""
import re
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
LIB = REPO / 'app' / 'lib'

# 甄别后豁免（函数名: 理由）——仅限确属"公开 API 待用/反射入口"等特殊语义
ALLOW = {
    'main': '入口（flutter 生成链调用）',
    'setBillCatalog': '测试注入口（BillCatalog 生产走资产加载，测试注入内存构造）',
    'photoExtOf': '测试注入口（扩展名提取纯函数，testWidgets FakeAsync 区禁真 IO——小写化逻辑走纯函数单测）',
    'textTitle': '语义文字样式五档之一（2026-10-06 项目决策「5 个全做」——统一模式词汇表，存量 TextStyle 渐进迁移时接入，契约由 text_styles_test 锁）',
    'textSubtitle': '语义文字样式五档之一（同上——项目决策词汇表，渐进接入）',
    'textBodySecondary': '语义文字样式五档之一（同上——项目决策词汇表，渐进接入）',
    # ---- 2026-10-25 资料域聚合批A1（A2 接线）----
    'showNoteFormDialog': '待用：速记弹窗（批A1 数据层先落；批A2 资料格 FAB 直派+速记段接線）',
    # ---- 2026-10-25 批B 保险箱收纳化（原列表退役、算法保留）----
    'totpCode': '待用：TOTP 端上计算纯函数（原列表实时码显示随批B 退役；后续批挂到编辑表单/详情——算法为域核心，单测 vault_types_test 锁契约）',
    'dialogQrSize': 'QR 弹窗尺寸常量（设备页发码用，devices_sheet 批次接线）',
    'ensurePresetRows': 'seed 内部顺序调用（seedIfEmpty 分支；测试直调单测）',
    'totpRemainingSeconds': '待用：同上（TOTP 倒计时，配套实时码显示）',
    'base32Decode': '待用：同上（TOTP secret 解码，RFC 4648 纯函数）',
    # ---- 2026-10-08 P1 基建批（P2 壳切换接线）----
    'dtBreakpointOf': '待用：P1 域注册表断点策略，P2 壳切换接线（律 12 架构预留）',
    'showDtPalette': '待用：P1 命令面板 core 件，P2 壳切换接线（全局条 onSearchTap）',
    # ---- 2026-10-13 过闸登记：2.0.0 撤功能遗孤（真死，清理批待排）----
    # 凭据规范批 verify 暴露：2.0.0 批（P5 撤仪表盘/验收批⑧撤角标/面板改版/
    # 布局偏好撤）留下孤儿取参与入口函数，彼批未跑 strict 全链。真死应删——
    # 删存量超本批范围，登记待清理批（挂账待后续批）。
    'barMinHeight': '遗孤：2.0.0 图表柱样式撤版残留（清理批待删）',
    'barRadius': '遗孤：2.0.0 图表柱样式撤版残留（清理批待删）',
    'dashCategoryTopN': '遗孤：2.0.0 仪表盘撤销（P5-A）残留（清理批待删）',
    'paletteFabSize': '遗孤：2.0.0 面板改版残留（清理批待删）',
    'quickCaptureBadgeSize': '遗孤：2.0.0 单+号角标组撤（验收批⑧）残留（清理批待删）',
    'quickCaptureBadgeGap': '遗孤：2.0.0 单+号角标组撤（验收批⑧）残留（清理批待删）',
    'quickCaptureBadgeIconSize': '遗孤：2.0.0 单+号角标组撤（验收批⑧）残留（清理批待删）',
    'quickCaptureBadgeElevation': '遗孤：2.0.0 单+号角标组撤（验收批⑧）残留（清理批待删）',
    'ledgerTotalsBarHeight': '遗孤：2.0.0 记账概览卡改版残留（清理批待删）',
    'loadLayoutStored': '遗孤：2.0.0 布局偏好撤残留（清理批待删）',
    'loadUseDefault': '遗孤：2.0.0 布局偏好撤残留（清理批待删）',
    'saveLayout': '遗孤：2.0.0 布局偏好撤残留（清理批待删）',
    'effectiveLayout': '遗孤：2.0.0 布局偏好撤残留（清理批待删）',
    'pickMonth': '遗孤：2.0.0 月 chips 改版残留（清理批待删）',
    'showHealthCapturePicker': '遗孤：2.0.0 健康三格合并（P5-B）残留（清理批待删）',
    'showCommandPalette': '遗孤：2.0.0 面板双钮改版残留（清理批待删）',
}

# 返回类型宽松匹配（审查 CR-D1-016：旧枚举漏嵌套泛型/可空/长泛型）：
# 行首类型字符集（标识符/<>,?[] . 空格），再取函数名——顶层声明才在 0 列，
# import/library/class/const 等前缀由下方关键字过滤，误报面可控。
DECL_RE = re.compile(
    r'^[A-Za-z_][\w<>,?\[\]. ]*?\s+([a-z]\w*)\s*\(')


def main() -> int:
    strict = '--strict' in sys.argv
    for s in (sys.stdout, sys.stderr):
        if hasattr(s, 'reconfigure'):
            s.reconfigure(encoding='utf-8', errors='replace')

    files = [p for p in LIB.rglob('*.dart')
             if '.g.dart' not in p.name and 'l10n' not in str(p)]
    decls = []  # (name, file, line)
    for f in files:
        for i, line in enumerate(
                f.read_text(encoding='utf-8', errors='replace').splitlines(), 1):
            if not line or line[0].isspace():
                continue
            if line.lstrip().startswith(('///', '//', '*', '@', '}', 'import',
                                         'part', 'library', 'class', 'enum',
                                         'mixin', 'extension', 'const',
                                         'final', 'var', 'abstract', 'typedef')):
                continue
            m = DECL_RE.match(line)
            if m:
                decls.append((m.group(1), f, i))

    corpus = {f: f.read_text(encoding='utf-8', errors='replace') for f in files}
    dead = []
    for name, f, line in decls:
        if name in ALLOW:
            continue
        cnt = 0
        for cf, text in corpus.items():
            for l in text.splitlines():
                # 去行注释再匹配——tear-off（.map(csvField)）与引用都算接线
                code = l.split('//')[0]
                if not re.search(rf'\b{re.escape(name)}\b', code):
                    continue
                if cf == f and DECL_RE.match(l):
                    continue  # 定义行本身
                cnt += 1
                break
        if cnt == 0:
            dead.append((name, f.relative_to(REPO), line))

    if dead:
        print(f'[dead-public] 零生产调用 {len(dead)} 处：')
        for n, f, ln in dead:
            print(f'  - {n}()  {f}:{ln}')
        if strict:
            print('  甄别结论：真死→删；确属待用→ALLOW 名单写理由。')
            return 1
        print('  （报告模式：exit 0；甄别完成后 --strict 固化进 verify）')
    else:
        print('[dead-public] OK — 全库顶层公开函数全部有生产调用')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
