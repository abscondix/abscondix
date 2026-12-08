/// meta 表键常量（同步配置与状态，存 AppDb.metaEntries）。
library;

const kMetaBaseUrl = 'sync_base_url'; // 形如 http://192.0.2.10:8787，无路径
const kMetaToken = 'sync_token';

/// unify U0（2026-09-22）：当前账号 user id——组行 owner 真实化的取值源
/// （注册成功/whoAmI 回写；清空本机时清除）。
const kMetaUserId = 'sync_user_id';
/// 设备会话化标记（2026-10-27）：已用 /account/devices/adopt 换取本设备
/// 独立会话 token=1；缺失=旧主 token 设备（打开账号页/登录时自动迁移）
const kMetaDeviceSessionized = 'device_sessionized';
const kMetaLastPoint = 'sync_last_point'; // 上次同步点（27字符 UTC ISO8601 或 null=全量）
const kMetaLastAttempt = 'sync_last_attempt'; // 上次尝试时刻（展示用，无论成败）
const kMetaLastError = 'sync_last_error'; // 上次错误信息（成功时清空）

/// 云备份状态键（审查 CR-A1b-010：云备份/应急包/壳层统一引用，消字面量双轨）
const kMetaBackupAutoEnabled = 'backup_auto_enabled';
const kMetaBackupLastRun = 'backup_last_run';
const kMetaBackupLastSize = 'backup_last_size';

/// 提醒铃声开关（2026-09-10 MIUI 渠道声劫持治本）：'0'=关，缺省/其他=开。
/// 控制 NotifyService 是否平行挂原生 USAGE_ALARM 铃声闹钟。
const kMetaBellEnabled = 'bell_enabled';

/// 铃声音色（2026-09-11）：raw 资源名（原生 prefs 为播放真源，此为 UI 镜像）。
const kMetaBellStyle = 'bell_style';

/// 重启后提醒一次性告知已出示（2026-10-06 B7-015 真机复查沉淀，项目决策）：
/// 部分系统（如 MIUI）默认拦截应用开机自启动，重启后通知/铃声可能失效——
/// 首次成功设置提醒时一次性告知事实与解法（开自启动），是否开启由用户决定。
const kMetaRebootHintShown = 'reboot_hint_shown';

// E2EE（契约 v4
const kMetaE2eeEnabled = 'e2ee_enabled'; // '1'=启用（后续同步走密文管道）
const kMetaE2eePoint = 'e2ee_last_point'; // v4 独立同步点（启用时从 v3 点继承）
const kMetaE2eePointV2 =
    'e2ee_last_point_v2'; // E2EE 门控路由集（日程/保险库/健康）独立同步点——初值 null=全量推拉，防旧游标吞新表行

/// 照片 blob 云端删除队列（CR-A2-013 收口）：JSON 数组
/// `[{h: <64hex>, g: <组id|null>, at: <ISO>}]`——本地删照片入队，
/// 过宽限期（config photoBlobDeleteGrace）同步尾部批量删云端密文。
const kMetaPhotoBlobTombstones = 'photo_blob_tombstones';

/// 校验失败 blob 黑名单（CR-A2-013）：JSON `{hash: iso}`——内容寻址不符的块
/// TTL 内不再重试（防每轮固定网络往返）；到期自动重试一次；成功拉取即清除。
const kMetaPhotoBlobDropped = 'photo_blob_dropped';

/// 密钥不匹配跳行累计（2026-09-24 多设备同步事故）：pull 解不开的密文行数
/// 累计；>0 = 本机密钥与服务器数据不一致（典型=换账号后残留旧 DEK）——
/// 账号状态卡红显 + 「从服务器恢复密钥」入口。enable/adopt 成功（密钥事件）
/// 时清零自愈。
const kMetaE2eeBadCipher = 'e2ee_bad_cipher_rows';

/// 已忽略的旧密文行数（2026-10-06 用户验收批）：换钥前旧数据任何口令都解
/// 不开——项目决策「忽略旧数据（不再提示）」时记当前计数；计数再涨（新的
/// 不可读行出现）红幅自动重现。
const kMetaE2eeBadCipherIgnored = 'e2ee_bad_cipher_ignored';

/// 家庭共享（批4）：待推送的组行墓碑队列（取消共享用）——JSON 数组，元素为
/// 已用 GDEK 封好的 wire 行 {table,id,updated_at,deleted:true,payload,group_id}。
/// 同步轮开始时推送并清空（幂等：失败保留下轮重试）。
const kMetaGroupTombstones = 'group_tombstones';

/// 冲突快照上次惰性清理时间（审查 CR-A2-007）：同步/启动触发的 24h 节流戳——
/// 旧实现仅回收站页打开时才清 30 天过期件，长期不开页=快照只增不减。
const kMetaConflictsPurgedAt = 'conflicts_purged_at';

/// L1 表名 token 化（2026-10-15）：迁移完成标记（'1'=本人+各组服务器行
/// 已 rename 为 token；不设=每轮重试 rename——幂等安全）
const kMetaTableTokenMigrated = 'table_token_migrated';

/// L1 表名 token 映射持久化（2026-12-05 锁定态 pull 批）：解锁态每次构建
/// codec 后存真名→token 全集——锁定态 pull 无 DEK 派生不出 token，用此
/// 缓存作 tables 过滤参数与 token→真名反查（数据通道与门禁解耦的前提）。
const kMetaTableTokens = 'table_tokens_v1';

/// 一次性回填（2026-10-29）：notes/vault_members 历史行在注册同步前
/// 不满足「updated_at > 游标」，升级后首次同步全量推一次；成功后置 1。
const kMetaRouteBackfillV1 = 'route_backfill_v1';

/// pull 指纹（2026-10-29 B6）：上次同步成功收尾时服务端可见行指纹
/// `rows|bytes|max_updated_at`——下次一致则跳过整轮全量 pull。
const kMetaE2eePullFp = 'e2ee_pull_fp';
