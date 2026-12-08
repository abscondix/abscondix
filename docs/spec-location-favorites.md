# 地点收藏（Place Favorites）技术规格 — v1.3 N2（重做版）

> 2026-10-06 二次定稿（用户验证反馈重做）：**地图软件式地点收藏**——
> 收藏饭馆、秘密去处等"地点本身"。与首版（物品位置组合速选）是**不同
> 产品**——首版已按用户定案**完全回退**（物品表单恢复原样；词典收藏
> API 保留在数据层无 UI 入口）。

## 1. 产品语义

- 一条收藏 = **地点名称**（必填，如「老王火锅」）+ **备注**（可选，
  如「周三半价」）+ **分组**（可选，如「美食」；自由文本，null=未分组）。
- 入口：物品页第四形态（实物 / 虚拟 / 保险库 / **地点** 并列 chip）。
- 展示：按分组分段（分组名升序、未分组最后；组内名称字典序）。
- 分组不是独立实体——是行上的标签；弹层内给已有分组建议 chips。
- **与物品位置建议不联动**（用户明示"先不要，太杂乱"；将来可选联动）。
- 多端同步：走 E2EE 密文管道（`place_favs` 注册进 `RowStoreTables.e2eeOnly`
  ——同 vault/健康口径：有价值个人数据，密文上行）。

## 2. 数据模型

records 单表路由 `'place_favs'`，payload 键：`name / note / group`
（note/group 空白归一 null）。无 schema 变更、无新表。

## 3. 实现落点

| 层 | 文件 | 内容 |
|---|---|---|
| 数据 | `data/place_fav_dao.dart` | `PlaceFav` 实体 + DAO（insert/updateEntry/softDelete/watchAll/groups） |
| 同步 | `data/sync_dao.dart` | `e2eeOnly` 注册 `'place_favs'` |
| UI | `features/items/pages/place_fav_section.dart` | `PlaceFavSection`（分组分段列表）+ `showPlaceFavForm`（名称/备注/分组+建议 chips 弹层）+ `placeFavModeProvider` |
| 接线 | `features/items/pages/items_page.dart` | 第四 chip + 形态切换 + PopScope 拦截 |
| 契约 | `test/wire_contract_test.dart` | 第 14 实体键集锁（8 键） |

## 4. 边界

- 软删（同步墓碑语义）——不用物理删（同步数据）。
- 应急包 / 云备份 / 文件导出：**暂不纳入**（保守——与用户确认后再扩面；
  导出域表集合不含 place_favs）。
- 物品位置词典的收藏 API（首版遗留数据层）保留无 UI——不删数据。

## 5. 测试

- `place_fav_dao_test.dart` ×5：名称必填/空白归一；分组排序（null 最后）；
  编辑清组/软删；分组列举去重跳软删；records 落位+同步集合注册。
- `place_fav_section_test.dart` ×4：空态→添加（分组分段展示）；建议
  chips 填组+编辑清组移未分组；删除确认；**回退验证**（表单源码无
  `_favActionRow/_favQuickRow`）。
