#!/usr/bin/env python3
"""check_incident_anchors.py — 事故-测试锚护栏（2026-10-01 建立，项目决策：
"今天所有问题都做成测试用例形成机制，确保以后不再犯"）。

机制：每起事故/缺陷的回归锚（测试文件+用例名锚串）登记在下方登记表——
护栏校验「锚仍在」：测试文件被删/用例改名即 fail。**流程纪律**（坑档§四）：
修复任何事故时同步登记本表（坑档条目 ↔ 本表行 一一对应）。

用法：python3 scripts/check_incident_anchors.py
退出码：0=全部锚在位；1=有锚缺失（列出明细）。
"""
import os
import sys

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TESTS = os.path.join(REPO, 'app', 'test')

# ---- 事故-测试锚登记表（新事故修复时同步登记；完整映射见 docs/incident-test-map.md） ----
# (事故一句话, 测试文件, [锚串...])
INCIDENTS = [
    ("徽章随正文截断（物品/未来日程共享标识不可见）",
     'shared_row_subtitle_test.dart',
     ['徽章完整渲染且独立成行', '零徽章零占位']),
    ("共享树勾选态字面量化（三态/继承/排序评估器）",
     'share_tree_logic_test.dart',
     ['rowEffective（#5 有效共享）', 'nodeCheckValue（#6 三态矩阵）',
      'sharedFirst（#7 稳定排序）']),
    ("共享树widget态（域继承禁用/部分横线/已共享排前/说明文案不截断）",
     'share_tree_tri_state_test.dart',
     ['#5 域级共享中', '#6 部分行共享', '#1 成员视角说明文案']),
    ("取消共享两机制洞（上级覆盖拒绝/密钥缺失fail-fast无半状态）",
     'share_unshare_consistency_test.dart',
     ['T2 语义洞', 'T6 组密钥缺失']),
    ("数据消失事故（墓碑回声属主判定/三库仿真）",
     'family_sync_simulation_test.dart',
     ['事故重放', '墓碑预置保护', '域共享×空分类']),
    ("分类下拉own-过滤依赖网络（类别消失二犯）",
     'my_uid_local_first_test.dart',
     ['whoAmI 不可用也立即解析']),
    ("更新弹层双版本行（web直下不显最新版）",
     'update_flow_test.dart',
     ['titleOverride 覆盖标题后仍可见']),
    ("行内新建双加号（l10n串烤死图标字符）",
     'add_txn_inline_category_test.dart',
     ['新建类别']),
    ("月界日期债（夹具绝对日期×当前月交叉假红，2026-10-01 修5处）",
     'narrow_interact_test.dart',
     ['320×1.3']),  # 代表锚：窄屏批含月界相对日期夹具
    ("共享树同名跨kind歧义（实物/虚拟「其他」分不清）",
     'share_tree_tri_state_test.dart',
     ['同名跨kind消歧', '其他（实物）']),
    ("支出金额 light 主题不可见（textOnAccent 白字画 surface，web 深色碰巧可见=多端表象分裂）",
     'txn_row_amount_visibility_test.dart',
     ['支出金额颜色应为 danger', '金额/背景对比率', '账户详情行金额右缘']),
    ("应急包 B2 装包 401（tokenStore 接线漏传——token 已迁安全存储，meta 空，兜底读空串）",
     'kit_service_test.dart',
     ['token 通道锚（B2 实锚回归）', '漏接形态复现']),
    ("同账号多 DEK / 异钥密文污染（首次启用竞态 + 无 key_id 校验；A 38 行重复副本实锚）",
     'e2ee_sync_test.dart',
     ['密钥身份硬闸', 'enable 并发败者', 'push 必须携带本机 key_id']),
    ("恢复出厂后生物识别仍开启（旧 DEK 凭据未清 → 新账号指纹自动解锁旧钥）",
     'wipe_fresh_test.dart',
     ['恢复出厂必须关闭生物识别']),
]


def main() -> int:
    missing = []
    for (desc, fname, anchors) in INCIDENTS:
        path = os.path.join(TESTS, fname)
        if not os.path.isfile(path):
            missing.append(f'  ✗ {desc}\n    文件缺失: app/test/{fname}')
            continue
        src = open(path, encoding='utf-8').read()
        for a in anchors:
            if a not in src:
                missing.append(
                    f'  ✗ {desc}\n    app/test/{fname} 缺锚: 「{a}」'
                    f'（用例改名/删除？事故回归锚不得移除——登记表见'
                    f' scripts/check_incident_anchors.py）')
    if missing:
        print('[incident-anchors] FAIL：事故回归锚缺失（防复发机制被削弱）：')
        print('\n'.join(missing))
        return 1
    print(f'[incident-anchors] OK：{len(INCIDENTS)} 起事故锚全部在位')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
