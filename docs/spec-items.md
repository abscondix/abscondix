# spec-items.md — Phase 2 物品域需求规约

> 状态：**已实施（Phase 2，2026-08）**；本文保留为设计规约，实现以代码为准。
> 依据：phase2-draft.md §1 + 2026-08-28 两条需求
> （① kind 不写死、可扩展；② 出借/转移/没收等状态与操作）+ 同类产品调研（HomeBox 无出借概念；
> 企业资产管理的借出/归还/调拨/报废为成熟范式，本域做轻量家庭版即差异化）。

## 1. 目标与场景

家庭资产台账：知道有什么、在哪、值多少、保修到几时；借出去给谁、几时还；何时送人/被没收/报废。
场景优先级：资产台账 > 保修/到期提醒 > 借出追踪 > 搬家/保险清单 > 找东西。

## 2. 数据模型

### items 物品（单表宽列，差异字段可空）

```
items
  uuid PK / owner_id / kind / name / category_uuid
  status                        -- 当前状态（冗余存储，由事件推进；可扩字符串）
  quantity                      -- 数量，默认 1
  -- 通用可选
  tags / note / acquired_date(购入日期) / price_cents(分)
  return_days                   -- 退货/试用期天数（null=无；购入日+天数=截止日；UI 新建默认 7）
  -- 位置（实物向，两级自由文本）
  location_room / location_spot
  -- 实物向差异（kind=physical 使用）
  warranty_until                -- 保修到期
  photo_meta                    -- 照片元数据 JSON（本地留存，附件通道前的过渡）
  -- 虚拟向差异（kind=virtual 使用）
  issuer                        -- 发卡方
  valid_until                   -- 有效期至（会员/卡券）
  auto_renew                    -- 自动续费标记
  balance_cents                 -- 面值/余额(分)
  -- 凭证（卡密等）远期 E2E 落地后才存，本 Phase 不做字段
  created_at / updated_at / deleted
```

- **kind 可扩展（维护者要求，不写死）**：`kind` 为自由字符串，合法值 = 现有分类树用到的 kind 集合。
  预置 `physical` / `virtual` 两棵分类树（seed），将来加新 kind = 建一棵新分类树 + 用新 kind 建物品，
  **无迁表**。UI 新建物品时 kind 下拉来自现有树。
- **status 可扩展**：预置集合（UI 中文文案映射）：
  `in_place(在库)` `lent_out(借出中)` `transferred(已转移)` `confiscated(被没收)`
  `lost(丢失)` `discarded(报废/丢弃)` `consumed(已消耗)` `sold(已售出)`
  非预置值原样显示。status 变更一律经事件（见下），保证历史可追溯。

### item_events 物品事件（状态变更历史）

```
item_events
  uuid PK / owner_id / item_uuid
  event_type      -- lend(借出)/return(归还)/transfer(转移)/confiscate(没收)
                    /lose(报失)/discard(报废)/consume(消耗)/sell(出售)/note(仅备注)
                    -- 可扩展字符串；UI 提供"其他"入口自由填写
  counterparty    -- 相关人（借给谁/转给谁/被谁没收）
  event_date      -- 事件日期
  expected_return_date -- 借出时的约定归还日（仅 lend）
  note / created_at / updated_at / deleted
```

- **事件驱动状态**：`借出→lent_out`、`归还→in_place`、`转移/没收/丢失/报废/消耗/售出→对应终态`。
  终态物品默认从主列表隐藏（筛选可见）；如需恢复（找回/收回），发起对应事件或手动改回并自动记
  `note` 事件，历史不删除。
- 提醒挂钩：`warranty_until` / `valid_until` / `expected_return_date` / `退货试用期截止
  （acquired_date + return_days）` 四类到期在列表头部提示（本 Phase 只做列表内提示，不做系统通知）。

### item_categories 物品分类（按 kind 分树，两级）

```
item_categories
  uuid PK / owner_id / kind / parent_uuid(空=一级) / name
  sort_order / icon / created_at / updated_at / deleted
```

- 与 ledger 的 categories 同构，多一个 `kind` 维度；每 kind 一棵独立的树。
- 预置种子（硬编码 uuid，纪律同 seed.dart）：physical 树（电子设备/家具/衣物/厨房/工具/其他）
  + virtual 树（会员/卡券/礼品卡/积分/其他）。

## 3. 域边界（硬规则）

- 金钱账户余额归 ledger 域；非货币权益（会员/积分/礼品卡）归 items 域。
- 账号身份（哪个网站的账号）归 identity 域（Phase 3）；账号名下的权益归 items。
- 照片本 Phase 本地留存（photo_meta 只记文件名/备注），附件通道独立切片后再打通。

## 4. 同步与契约

- 新增三表进入 push/pull：App schema **v3 迁移** + drift 基线重导 + 迁移测试（纪律照旧）。
- server 侧 DDL + schema 对齐；同步契约 `api-sync-v1.md` 升 **v2**（追加表，向后兼容：旧客户端
  不上行新表键即可；server 对未知表键已忽略）。
- 时间/软删/LWW/信封校验规则全部沿用 v1，无新增语义。

## 5. 切片划分（每片独立验证提交）

| # | 内容 | AC 要点 |
|---|---|---|
| 1 | 三表落库 + 分类树管理 + 物品 CRUD + 列表/按 kind·分类·状态筛选 | schema v3 迁移测试；种子就位；CRUD/筛选测试 |
| 2 | 事件系统（借出/归还/转移/没收等）+ 状态联动 + 终态隐藏/恢复 | 状态机单测（事件→status 映射、终态恢复记 note 事件） |
| 3 | 提醒（保修/有效期/约定归还/退货试用 四类到期列表提示）+ 虚拟物品视图 | 边界日期用例（今天/明天/已过期） |
| 4 | 照片本地留存（选择/展示/删除 + photo_meta） | web 与 Android 双端文件可用性验证 |
| 5 | server 三表接入 + 同步联调 + 契约升 v2 | 双向同步原始数据验证（同 Phase 1 切片 6 模式） |

## 6. 验证标准（AC）

1. 新建 kind=physical 物品（名称/分类/位置/数量/价格/保修/退货期默认7天），列表可见、可筛选。
2. 借出该物品（填借给谁+约定归还日）→ 状态变「借出中」；事件历史可查；到期后列表头部出现提醒。
3. 归还 → 状态回「在库」；转移/没收 → 终态，主列表默认隐藏，筛选可见，历史保留。
4. 新建 kind=virtual 物品（会员，含发卡方/有效期/自动续费/余额）独立于实物树展示与筛选。
5. 扩展性演练：不迁表新建第三种 kind 的分类树并录入物品（测试用例覆盖）。
6. 三表与 server 双向同步（贴 SQL 原始结果）；重装 App 首同步数据完整回归。
7. `flutter test`（App）与 `npm test`（server）全绿；analyze/typecheck 0 issue。

## 7. 风险与备注

- 宽表差异字段随 kind 扩展可能加列——按改表纪律走迁移，禁止 beforeOpen 现场改表。
- 状态集与事件类型均为开放字符串，UI 层维护预置映射；未知值原样透传（与同步"未知列忽略"同理）。
- 同类产品调研记录（2026-08-28）：HomeBox 持续维护（V0.15+，sysadminsmedia 社区版），无借出概念；
  企业 ITAM 的借出/归还/调拨/报废范式成熟，可借鉴其"借用人+预计归还+归还状态"三要素。
