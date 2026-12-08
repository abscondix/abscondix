# 健忘事务（Forget Notes）技术规格 — v1.3 N1

> 2026-10-05 定稿四项：**仅本机** / 仪表盘速记卡 / 文字+可选金额方向 /
> 默认 7 天。一句话定位：**写一句，到期自动焚**——速记域，不留痕迹。

## 1. 产品语义

- 一条速记 = 一句话（必填，≤140 字）+ 可选金额（分）与方向
  （`none` / `out` 借出 / `in` 借入）+ 有效期（快捷档 1/3/7/30 天或
  自定义 1–365 天；默认 7 天）。
- **到期即焚**：`expiresAt <= now` 的行在清扫点被**物理删除**——不进
  回收站、不生成冲突快照、不产生墓碑。错过不补救、不提醒（静默焚）。
- **了结**：到期前可手动立即焚（列表行尾图标）——同样物理删。
- **仅本机**：多设备各自独立，UI 标注"仅本机"；这是特性不是缺陷
  （敏感即记即焚的内容不应在端间复制）。
- 临焚提示：剩余 <24h 的行倒计时标红（无弹窗打扰）。
- V1 范围外（未来候选）：条目编辑、到期前提醒通知、多端同步
  （若将来要做：records 路由 + 清空载荷墓碑方案，见 §6）。

## 2. 数据模型（schema v13）

独立物理表 `forget_notes`（**刻意不入 records 单表化路由**）：

| 列 | 类型 | 语义 |
|---|---|---|
| uuid | TEXT PK | 行标识 |
| content | TEXT | 一句话内容 |
| amount | INTEGER? | 金额（分；null=纯速记） |
| direction | TEXT DEFAULT 'none' | none/out/in |
| expires_at | TEXT | 到期焚毁时刻（UTC ISO8601） |
| created_at / updated_at | TEXT | 时间戳（本机审计用，无同步语义） |

设计理由：

1. **结构性隔离优于过滤排除**——同步（push/pull）、云备份、文件导出、
   应急包装包全部只认 records 路由名；独立表让这些通道**物理不可达**，
   不存在"忘了加 WHERE 排除"的维护面。已由测试锚定
   （`forget_dao_test.dart` 第 4 例：records 零行 + 路由枚举不含）。
2. **无需字段级 E2EE**——本域从不出本机，静止保护由全库 at-rest
   加密（SQLite3MultipleCiphers，PRAGMA key）覆盖。
3. **软删四件套不适用**——无同步传播诉求；项目会计准则的「历史
   流水不可无痕篡改」约束记账域，本域产品语义即"即焚"，属维护者
   定案的明示豁免。
4. 防御位：`kNoSnapshotTables` 注册 `'forget_notes'`——若未来误经
   records 路由写入同名，LWW 覆盖仍不生成冲突快照；
   `KitExport.excludedDomains` 含 `'forget'`（装包选择器永不出现）。

## 3. 到期与清扫

- 清扫点（三处，覆盖常驻与重挂载两形态）：
  1. `ForgetDao.listActive()` 入口先 `purgeExpired()`（provider 每次执行）；
  2. 速记卡分钟级 tick：发现过期行 → `purgeExpired()` + invalidate
     （页面常开自愈；无过期行仅刷新倒计时文案）；
  3. 了结/新增后 invalidate 触发 provider 重跑（回到 1）。
- 边界语义：`expiresAt <= now` 删（等于也删）——`purgeExpired` 测试锚定。
- 时间串统一 `toUtcIso` 同源生成，字典序=时间序（字符串比较成立）。

## 4. UI（仪表盘速记卡）

- 位置：仪表盘卡序 `kDashDefaultOrder` 第二位（insight 之后）；老用户
  已存布局自动补尾（布局系统既有语义），可拖动调序/隐藏。
- 结构：标题行（"健忘速记" + "仅本机"标注）→ 输入行（一句话输入 +
  选项按钮 + 快捷发送）→ 非默认选项摘要行 → 列表/空态。
- 选项弹层（底部）：方向 ChoiceChip / 金额（元输入 → `parseYuanToCents`）/
  有效期快捷档 + 自定义天数；校验在弹层内就地呈现（不通过不关层）；
  宽度=屏宽−双边距再 clamp（项目弹层纪律）。
- 倒计时文案：负值=焚毁中（待清扫）；≥48h=`剩 N 天`；≥24h=明天焚；
  <24h=今天焚（红色，阈值 `kForgetExpiryRedHours`）。
- 空态/操作反馈均 SnackBar（4s；测试按坑档 §二.29 pump(5s) 烧掉）。

## 5. 参数（core/config.dart，改值只改一处）

`kForgetTtlDefaultDays=7`、`kForgetTtlChoicesDays=[1,3,7,30]`、
`kForgetTtlMaxDays=365`、`kForgetContentMaxChars=140`、
`kForgetExpiryRedHours=24`、弹层宽上下限 280/480。

## 6. 边界与未来

- 清空本机数据：`_wipeData` 显式 `forgetDao.wipeAll()`（独立表不在
  records 路由枚举内，必须显式带——已接线）。
- 与 E2EE 生命周期正交：清钥/换钥**不清**速记（无 DEK 依赖）。
- 多端同步备忘记（若将来定案改多端）：迁 records 路由 + 到期发
  **清空载荷墓碑**（服务器只余 uuid），并补 `kNoSnapshotTables` 语义。
