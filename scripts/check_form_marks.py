#!/usr/bin/env python3
"""check_form_marks.py — 表单必填星号护栏（2026-09-26 统一批配套）。

背景（用户实锚三犯类）：reqMark 统一件 0924 已建，但批量接入时「四健康表单」
实覆盖 1/4、vault 全漏——人工逐表单改必漏。本脚本机械兜底：

规则：features/ 下含「文本输入控件（TextField/TextFormField/ObscureField）
且含弹层表单特征（AlertDialog/FormSheet/showDialog）」的文件 = 表单文件；
表单文件必须引用 reqMark（必填星号统一件），除非在 ALLOWLIST 显式豁免
（带理由：arb 星号存量 / 无必填字段等）。

用法：python scripts/check_form_marks.py（verify_app.py 已挂；exit 1=失败）
"""
import re
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
FEATURES = REPO / 'app' / 'lib' / 'features'

INPUT_RE = re.compile(
    r'\b(TextField|TextFormField|ObscureField|AppDropdown|DropdownButtonFormField)\s*\(')
FORM_RE = re.compile(r'\b(AlertDialog|FormSheet|showDialog|showPromptForm)\b')

# 显式豁免（相对 features/ 路径: 理由）——新增豁免必须写清依据
ALLOWLIST = {
    'health/visits_view.dart': '无必填文本字段（日期全选择器，dao 仅校验格式）',
    'emergency/kit_page.dart': '应急包表单（唯一 TextField=留言，明确可选；必填性走保存前 '
                               '校验：联系人≥1/范围≥1 由 SnackBar 提示，无字段级必填语义）',
    'health/exams_view.dart': '无必填文本字段（种类必填但走选择器，dao 校验兜底）',
    'sync/account_actions.dart': '账号流程弹层（url/token/口令走 helper 提示，'
                                 '星号语义不适用；服务器地址已在入口归一化）',
    'help/feedback_page.dart': '反馈表单（提交按钮校验+字数计数，无字段级必填语义）',
    'search/command_palette.dart': '搜索框（无表单语义）',
    # 2026-10-16 附件统一批：ExamPhotoSection 并入统一件（本文件仅剩取消
    # 回收工具，无 UI）；豁免随迁——附件区全可选，OCR 确认层文本为预填结果
    'items/attachment_field.dart': '附件统一区（添加全可选，无必填字段语义）',
    'manage/entitlement_section.dart': '会员配额区（应用内购买入口已关闭未启用，无必填输入）',
}


def main() -> int:
    for s in (sys.stdout, sys.stderr):
        if hasattr(s, 'reconfigure'):
            s.reconfigure(encoding='utf-8', errors='replace')
    missing = []
    files = sorted(FEATURES.rglob('*.dart'))
    for f in files:
        text = f.read_text(encoding='utf-8')
        if not INPUT_RE.search(text) or not FORM_RE.search(text):
            continue
        rel = f.relative_to(FEATURES).as_posix()
        if 'reqMark(' in text:
            continue
        if rel in ALLOWLIST:
            continue
        missing.append(rel)
    if missing:
        print('[form-marks] 表单文件缺 reqMark（必填星号统一件）：')
        for m in missing:
            print('  -', m)
        print('  接入方式：必填字段 label 包 reqMark(l10n.xxx)；'
              '确无必填字段则进 ALLOWLIST 并写理由。')
        return 1
    print('[form-marks] OK — 表单文件星号覆盖完整')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
