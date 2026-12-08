/// 全局配置参数表（2026-09-03 负责人参数化思想落地）。
///
/// 规则：一切魔法数（UI 尺寸/间距/超时/精度等）**集中在本文件**；
/// 使用处一律经取参函数取值——改参数只改本文件，改规则只改取参函数。
/// 豁免（勿教条化）：纯局部一次性变量（循环索引/数学推导）、测试字面量、
/// 业务数据种子（词典/分类名）。
library;

// ---- UI 布局 ----

const double kFormGap = 8.0; // 表单/弹层相邻控件间距（垂直与水平并排通用）
const double kRowGap = 12.0; // 区块内行组间距
const double kSectionPadding = 16.0; // 页面与卡片内容边距
const double kPageBottomPad = 24.0; // 页面尾部留白（滚动到底的呼吸感）
const double kTightGap = 6.0; // 紧密间距（图标与文字间/小块内）
const double kFineGap = 4.0; // 微距（标签下小间距）
const double kMicroGap = 2.0; // 极微距
const double kDialogWidth = 480.0; // 物品表单弹层宽度
const double kDialogWidthNarrow = 440.0; // 事件弹层宽度
const double kCheckboxSize = 24.0; // 树/列表内联 Checkbox 视觉尺寸（含点按余量）
const double kSharedBadgeDot = 6.0; // 共享行徽章色点直径（反馈修6）
const List<int> kSharedBadgePaletteSeeds = [
  0xFF1565C0,
  0xFF6A1B9A,
  0xFF2E7D32,
  0xFFC62828,
  0xFFEF6C00,
  0xFF00838F,
  0xFF4E342E,
  0xFF4527A0,
]; // 共享组徽章调色板（gid 哈希取色——稳定区分不同组）
const double kThumbSize = 72.0; // 照片缩略图（表单）
/// 列表缩略图读取缓存上限（条；FIFO 淘汰——P3d 有界化）
const int kThumbCacheCap = 200;

const double kThumbSizeList = 48.0; // 照片缩略图（列表）
const double kBlockGap = 16.0; // 区块之间的大间距
const double kEmptyPadding = 32.0; // 空态/居中大留白
const double kListBottomPadding = 96.0; // 列表底部留白（防 FAB 遮挡最后一行）
const double kProgressSize = 18.0; // 行内进度圈直径
const double kMenuIconGap = 10.0; // 菜单图标与文字间距

// ---- 预算（预期收支/余额推演，2026-11-07 预算格批）----

/// 余额推演视界（天）：推演卡与缺口检测的滚动窗口。
/// 取值理由：覆盖月薪+常见账单周期（月付/季付首期），90 天≈企业现金预算
/// 的「13 周滚动窗口」同款口径（一个季度的现金可见性）。
const int kForecastHorizonDays = 90;

/// 「即将到期」分组阈值（天）：N 天内到期的预期项在预算格清单单列分组。
const int kForecastSoonDays = 7;
int forecastSoonDays() => kForecastSoonDays;


const double kSnackBarWidth = 360.0; // 撤销提示限宽（不遮挡 FAB/底部内容）
const int kSnackBarDurationMs = 2500; // 撤销提示时长
double snackBarWidth() => kSnackBarWidth;
const int kSnackBarSuccessDurationMs = 2000;
const int kSnackBarFailDurationMs = 4000;
int snackBarSuccessDurationMs() => kSnackBarSuccessDurationMs;
int snackBarFailDurationMs() => kSnackBarFailDurationMs;

// ---- 交互 ----

const int kTabAutoSyncThrottleSec = 60; // 切 tab 自动增量同步节流（unify U3 拍板②：进页即见共享内容）
const int kForegroundSyncTickSec = 15; // 前台驻留周期同步打点（2026-09-24：只驻留不切页也要同步——tick 只查节流表，真实同步频率仍由 kTabAutoSyncThrottleSec 封顶=最坏 ~75s 见新）；测试环境跳过（env.dart）
const int kSyncBatchLimit = 500; // 同步 push/pull 每批行数（全局总限；审查 CR-A2-008 参数化——原散落魔法数 500。取值理由：批量与请求体/事务大小平衡，500 行约数百 KB 级；调大省往返、调小省内存与失败重传成本）

/// 未配置同步服务器时的默认地址（本机回环——开发/单机形态；使用者在
/// 管理→同步填入真实地址）。审查 CR-B2-006：原 entitlement/cloud_backup 两处
/// 散落硬编码，收敛单点。
/// 官方服务器基址（2026-12-08 上线定稿，负责人拍板「写死默认」）：
/// 原生端服务器地址的默认值与未配置回落——正式域 abscondix.com。字段
/// 保留可编辑（未来 .cn 国内线/应急切换通道；锁死反而砖）。web 端不受
/// 此常量影响（恒用页面 origin，任意域名部署）。
const String kOfficialServerUrl = 'https://abscondix.com';

const String kDefaultSyncBaseUrl = 'http://127.0.0.1:8787';
const double kDetailLabelWidth = 92.0; // 流水详情弹层标签列宽（label/value 两栏对齐）
double detailLabelWidth() => kDetailLabelWidth;
/// ListTile trailing（行尾金额等）宽度上限占屏宽比例。源码实锚（2026-09-29
/// 交互态批）：trailing 在 ListTile 布局里只受 maxHeight 约束、maxWidth=tile
/// 宽——长金额配 FittedBox scaleDown 会恰好缩到与 tile 等宽，触发框架
/// 「Trailing widget consumes the entire tile width」断言；必须显式限宽。
const double kTileTrailingWidthFactor = 0.5;
// ---- 业务规则常量（2026-09-03 负责人：业务默认/窗口/哨兵也集中于此） ----

/// App 端应用内购买入口总开关（当前 false）：本版本不提供任何 App 内购买
/// 入口（恢复购买/配额自调一并收）；档位/配额**只读展示**保留（信息性，非交易）。
const bool kAppPurchaseUiEnabled = false;

const int kReminderAheadDays = 7; // 到期提醒默认窗口（天）
const int kDefaultQuantity = 1; // 物品数量默认
const int kDefaultReturnDays = 7; // 退货/试用期默认（天）
const int kDefaultLendDays = 14; // 借出默认约定归还期（天）
const int kTrendMonths = 6; // 统计趋势窗口（月）
const double kPhotoMaxScale = 6.0; // 照片预览最大缩放
const double kEventsSheetMaxHeight = 560.0; // 事件抽屉最大高度
const double kDesktopBreakpoint = 900.0; // 宽屏断点（px）
const double kContentMaxWidth = 1100.0; // 宽屏内容限宽（px）
const String kUnlimitedDate = '9999-12-31'; // 有效期"无期限"哨兵

/// 理赔报案时效（天，2026-09-14 保单三提醒）：出险日起 N 天内需报案——
/// 险种相关（车险常见 48h、医疗险常见 3-10 天），取保守默认 2 天提醒卡
/// 展示截止日；用户可在事件流记录更精确的险种时效（备注）
const int kClaimReportDays = 2;

/// 应急包（E2，2026-10-03）：联系人槽上限（设计稿拍板⑤：1-3 各自独立档位）
const int kKitContactsMax = 3;

/// 应急包等待期档位（拍板④：7 天默认，可配 7/14/30/自定义）
const List<int> kKitWaitDayChoices = [7, 14, 30];

/// 应急包自动重打包兜底周期（天；变更检测触发之外的最大陈旧度）
const int kKitRepackIntervalDays = 7;

/// 应急包 UI 常量（2026-10-03 E2c）
const double kKitCustomDaysFieldWidth = 96; // 自定义天数输入框宽
const double kKitQrSize = 176; // 领取材料 QR 尺寸
/// 领取材料分享图渲染像素比（3x——QR 扫码清晰度）
const double kMaterialRenderRatio = 3.0;

/// 保修档案"即将到期"窗口（天，2026-09-14）：剩余 ≤ 此值视为即将过保
const int kWarrantyExpiringDays = 30;

// 订阅识别（2026-09-14）：同备注+同金额的周期扣款判定——间隔窗口即容差
const int kSubMinCount = 2; // 至少几笔才判定周期
const int kSubMonthlyMinDays = 26; // 月度间隔窗口
const int kSubMonthlyMaxDays = 35;
const int kSubQuarterlyMinDays = 80;
const int kSubQuarterlyMaxDays = 100;
const int kSubYearlyMinDays = 350;
const int kSubYearlyMaxDays = 380;

// ---- 字体层级令牌（theme 层级第一步，2026-09-03 项目决策） ----

const double kFontTiny = 10.0;
const double kFontXs = 11.0;
const double kFontSm = 12.0;
const double kFontMd = 13.0;
const double kFontBase = 14.0;
const double kFontLg = 16.0;
const double kFontTitle = 20.0;
const double kFontDisplay = 28.0; // 余额大字

// ---- 行高档位（2026-10-06 UI/UX 统一批：与字号档位配套，语义样式函数消费） ----

const double kLineHeightTight = 1.3; // 标题类
const double kLineHeightNormal = 1.4; // 副标题/说明
const double kLineHeightRelaxed = 1.5; // 正文

// ---- 展开块引导线（清单说明等「缩进+竖线」层级样式，2026-10-06 拍板） ----

const double kIndentGuideWidth = 2.0;

// ---- 圆角令牌 ----

const double kRadiusCard = 8.0;

// ---- 轻提示时长 ----


// ---- 应急包页刷新（owner 知情，2026-10-06 验收实锚：家人发起请求后
// owner 停在页面 3+ 分钟不可见——FutureProvider 打开即拉一次后再无刷新） ----

const int kKitPageRefreshSec = 30;

// ---- 应急包 v2 照片随包（2026-10-06 用户验收拍板）：物品照片 base64 进包；
// 上限防炸 11MB 服务端包上限（b64 膨胀 4/3 + 数据行 + JSON 包装留余量），
// 超限照片跳过并在导出件标记 ----

const int kKitPhotosMaxBytes = 6 * 1024 * 1024;

// ---- 网络与数据精度 ----

const int kFxTimeoutSec = 6; // 当日汇率请求超时（离线静默回退）
const int kFxRateScale = 10000; // 汇率万分精度（1 from = rate/10000 to）

// ---- E2EE 密钥参数 ----

const int kArgon2MemoryKiB = 65536; // m=64MiB（暴力破解成本）
const int kArgon2Iterations = 3; // t=3
const int kArgon2Parallelism = 1; // p=1

/// KDF 参数安全上界（恶意信封/传输包 DoS 防护——审查 CR-A1a-004/A1b-002）：
/// 解包只接受该区间内的参数，越界 fail-closed（不进入派生、不分配）。
const int kKdfMemoryMinKiB = 8; // 8 KiB（测试极低参数下界）
const int kKdfMemoryMaxKiB = 512 * 1024; // 512 MiB
const int kKdfItersMax = 64;
const int kKdfParMax = 16;
const int kDekBytes = 32; // DEK 256bit
const String kKeyEnvelopeV1 = '1'; // 信封格式版本
const String kCipherEnvelopeV1 = '1'; // 字段密文格式版本（无 AAD，存量）
const String kCipherEnvelopeV2 = '2'; // 字段密文格式版本（AAD 绑行身份，CR-A1a-005）

// ---- entitlement（P2.5 包3，S3.1）----

const int kFreeCloudBackupBytes = 1 * 1024 * 1024 * 1024; // 免费云备份 1GB
const int kProCloudBackupBytes =
    10 * 1024 * 1024 * 1024; // Pro/Founder 云备份 10GB（可加购）

const int kEntitlementGraceDays = 3; // 收据失效宽限（天）——续费窗口不瞬间降级

// ---- 云备份（P2.5 包4，S4.1）----

const int kBackupAutoIntervalHours = 24; // 自动备份最小间隔（显式开启后：启动/回前台触发）
const int kBackupKeepDefault = 3; // 保留版本份数（server 端执行；env BACKUP_KEEP 可覆盖）

/// 自动锁定自定义分钟输入宽（七轮）
const double kAutoLockCustomFieldWidth = 160.0;
double autoLockCustomFieldWidth() => kAutoLockCustomFieldWidth;

/// （30h 与 CI backup-check 护栏同阈——scripts/backup_freshness.py）

// ---- HIBP 泄露查询（P2.5 包5，S5.1）----

/// k-anonymity range 端点（默认 Pwned Passwords 形态，协议=GET /range/{SHA1前5}
/// → "后缀:次数" 行）。邮箱级泄露语义需 HIBP v3 付费 key 或自建索引——
/// 部署代理/B1 网页可替换此端点（改这里不重编译）。
const String kHibpRangeBase = 'https://api.pwnedpasswords.com';

/// HIBP 账号 API（H3 邮箱级 BYOK 端直发）：base + /breachedaccount/{email}。
/// Abscondix服务器不经手（架构承诺：server 永远看不到用户邮箱）。
const String kHibpApiBase = 'https://haveibeenpwned.com/api/v3';

/// HIBP API 要求请求带 User-Agent（缺失返回 403）
const String kHibpUserAgent = 'AbscondixApp/1.1 (privacy self-check; BYOK)';
const int kHibpTimeoutSec = 15;

/// whoami 探测超时（M1 多租户：管理页显示当前用户标识；失败/超时=旧 server 降级 '—'）
const int kWhoamiTimeoutSec = 8;

/// 账号流程 HTTP 超时（审查 CR-A2-010：注册/换号/注销此前无超时——服务器
/// 挂起时 UI 无限转圈；留足链路耗时但不等死）
const int kAccountHttpTimeoutSec = 12;

/// 自更新包 SHA256 的 isolate 阈值（审查 CR-B7-006）：≥8MiB（如 184MB APK）
/// 分块哈希移入 Isolate.run 防主 isolate 冻结；小文件（测试 mock 2KB）保持
/// 同步路径——widget 测试假异步区内不引入 isolate 完成时序依赖。
const int kSha256IsolateThresholdBytes = 8 * 1024 * 1024;

// ---- 应用信息 / 帮助中心（2026-09-19）----

/// 应用语义版本（构建脚本 `--dart-define=APP_VERSION=<pubspec version>` 注入；
/// 'dev'=本地未注入）
const String kAppVersion = String.fromEnvironment(
  'APP_VERSION',
  defaultValue: 'dev',
);

/// 构建标识（`--dart-define=APP_BUILD_ID=<ver>-g<hash>-<date>` 注入；'dev'=未注入）
const String kAppBuildId = String.fromEnvironment(
  'APP_BUILD_ID',
  defaultValue: 'dev',
);

/// GET /app/info 超时（检查更新 / 反馈邮箱实时拉取）
const int kAppInfoTimeoutSec = 8;

/// 应用内 APK 下载：网络中断重试次数 / 退避基数（2026-10-20 实锚：
/// 69MB 包在手机上被 Connection closed 打断；支持 Range 断点续传）
const int kUpdaterMaxAttempts = 3;
const int kUpdaterRetryDelayMs = 900;

/// 悬浮钮滚动隐藏动画时长（2026-09-20 遮挡批：下滚滑出/上滚回弹）
const int kFabHideAnimMs = 220;

// ---- 用户反馈（2026-09-20 站内化：文字+截图 → POST /feedback）----
const int kFeedbackMaxImages = 9; // + 正文 1 项 = 一次反馈 ≤10 项内容（拍板）
const int kFeedbackImageQuality = 78; // JPEG 重编码质量（截图 ~200-400KB）
const int kFeedbackBodyMaxChars = 4000; // 与服务端校验对齐
const int kFeedbackBodyMinLines = 5;
const double kFeedbackThumbSize = 88.0; // 表单内截图缩略图
const double kFeedbackThumbRemoveIcon = 16.0; // 缩略图删除钮
const int kFeedbackSubmitTimeoutSec = 60; // 含截图上传，放宽
const double kUpdateQrSize = 168.0; // 更新弹层二维码（更新流程批）

/// 冲突快照保留天数（Q1 质量债，2026-10-02 设计拍板）：LWW 败者留档 30 天
/// 可找回，到期自动清理。取值依据=v1.3 规划复用回收站 30 天惯例——足够
/// 覆盖「发现异常→翻冲突历史」的响应窗口，又不至于无限堆积本地考古数据。
const int kConflictSnapshotKeepDays = 30;

/// iOS 更新的 App Store 产品页地址（上架后填写；null=未上架期）。
/// 非空时 iOS「检查更新」弹层出「前往 App Store 更新」按钮（launchUrl 外跳），
/// 为 null 时显示开发期提示文案（连 Mac 重装）。取值=https://apps.apple.com/...
/// 或 itms-apps:// 形态的产品页 URL（2026-09-30 iOS 更新批，按上架形态设计）。
const String? kIOSAppStoreUrl = null;

/// 更新检查的默认服务器回落地址（仅「检查更新/下载安装包」两个入口用，
/// 不影响同步/注册/登录——2026-10-02 项目决策「仅检查更新」档位）。
/// 编译期注入：开源构建（abscondix）不传 → 空串 = 不回落（中立性，
/// 代码零官方地址硬编码）；官方发行 APK 构建时
/// --dart-define=DEFAULT_SERVER_BASE=https://<官方托管地址> → 未配置服务器
/// 的新装机开箱即可检查更新（2026-10-02「未配置服务器点更新无源」实锚）。
/// 行为：用户已配置同步服务器 → 永远优先用户配置；未配置且本值为空 →
/// 现状提示「先配置服务器」。
const String kDefaultUpdateServerBase = String.fromEnvironment(
  'DEFAULT_SERVER_BASE',
  defaultValue: '',
);

/// 分类中心子 tab 内容区高度（2026-09-12：TabBarView 在组内需有界高度；
/// 云备份 HTTP 超时（2026-10-22 抽象批：4 处硬编码收口——列表/删除 30s、
/// 上传 120s（大包）、下载 60s）。
const kCloudBackupListTimeoutSec = 30;
const kCloudBackupUploadTimeoutSec = 120;
const kCloudBackupDownloadTimeoutSec = 60;

Duration accountHttpTimeout() =>
    const Duration(seconds: kAccountHttpTimeoutSec);
int sha256IsolateThresholdBytes() => kSha256IsolateThresholdBytes;

// ---- 应用信息 / 帮助中心（2026-09-19）----
Duration appInfoTimeout() => const Duration(seconds: kAppInfoTimeoutSec);
Duration fabHideAnim() => const Duration(milliseconds: kFabHideAnimMs);
int feedbackMaxImages() => kFeedbackMaxImages;
int feedbackImageQuality() => kFeedbackImageQuality;
int feedbackBodyMaxChars() => kFeedbackBodyMaxChars;
int feedbackBodyMinLines() => kFeedbackBodyMinLines;
double feedbackThumbSize() => kFeedbackThumbSize;
double feedbackThumbRemoveIcon() => kFeedbackThumbRemoveIcon;
Duration feedbackSubmitTimeout() =>
    const Duration(seconds: kFeedbackSubmitTimeoutSec);
double updateQrSize() => kUpdateQrSize;
String appVersion() => kAppVersion;
String appBuildId() => kAppBuildId;

double formGap() => kFormGap;
double rowGap() => kRowGap;

/// 树/列表内联 Checkbox 视觉尺寸（unify U1b 共享目录树用）
double checkboxSize() => kCheckboxSize;

double pageBottomPad() => kPageBottomPad;
double tightGap() => kTightGap;
double fineGap() => kFineGap;

/// 含滚动件弹层的最大高度因子（FormSheetViewportLayout 用——屏高×此值
/// 为内容滚动区上限；2026-10-24 双轨分流后恢复（dead-guard 曾判死删除）。
double formSheetHeightFactor() => 0.85;

double sectionPadding() => kSectionPadding;
double dialogWidth() => kDialogWidth;
double dialogWidthNarrow() => kDialogWidthNarrow;

/// 分类选择弹层二级缩进（2026-12-06 单栏展开批：一级下的二级子行视觉层级）
const double kCategoryIndent = 24.0;
double categoryIndent() => kCategoryIndent;

/// 需求层次分布卡横条高度（2026-12-07 层次分析视图批）
const double kHierarchyBarHeight = 6.0;
double hierarchyBarHeight() => kHierarchyBarHeight;

/// 图标小号（分类选择弹层行尾箭头/勾选——复用 FAB 区同尺寸档）
const double kIconSizeSm = 20.0;
double iconSizeSm() => kIconSizeSm;

/// 弹层两侧留白合计（自适应弹层宽=屏宽-此值，2026-09-07 反馈批规范）
const double kDialogSideMargin = 48.0;
double thumbSize() => kThumbSize;
double thumbSizeList() => kThumbSizeList;
double blockGap() => kBlockGap;

/// 附件四类添加格高（2026-10-16 验收批：照片/视频/录音/文件统一外形格——
/// 图标上/文字下两行，高度=图标+文字+呼吸）
const double kAttachmentTileHeight = 64.0;
double attachmentTileHeight() => kAttachmentTileHeight;

/// 配置二维码弹层尺寸（2026-09-07 扫码配置）
const double kDialogQrSize = 240.0;
double dialogQrSize() => kDialogQrSize;

/// 存储用量饼图（2026-10-24 重设计）：云端三分项构成环形图——环外径与
/// 图例色点尺寸（环宽=外径×0.3，中心放总量文本）
const double kStoragePieSize = 112.0;
double storagePieSize() => kStoragePieSize;
const double kStoragePieLegendDot = 10.0;
double storagePieLegendDot() => kStoragePieLegendDot;

/// 保险库（v1.2 P3）：剪贴板自动清除秒数 / 生成器长度界
const int kClipboardClearSec = 30;
int clipboardClearSec() => kClipboardClearSec;
const int kVaultGenDefaultLen = 16;
const int kVaultGenMinLen = 12;
const int kVaultGenMaxLen = 32;

/// 健康域（v1.2 P3 三件之三）：就诊条目日期列宽 / 知情门页图标 / 复诊日程提前提醒（分钟，前一天 09:00 档）
const double kVisitDateChipWidth = 44.0;
const double kConsentIconSize = 48.0;
const int kFollowupRemindMinutes = 1440;
double visitDateChipWidth() => kVisitDateChipWidth;
double consentIconSize() => kConsentIconSize;
int followupRemindMinutes() => kFollowupRemindMinutes;

/// 用药提醒（切片3）：每日时刻上限 / 预订视野（天）/ 调度前导（秒，太近不订）
const int kMedMaxTimesPerDay = 6;
const int kMedBookingHorizonDays = 7;
const int kMedNotifyLeadSec = 30;
int medMaxTimesPerDay() => kMedMaxTimesPerDay;
int medBookingHorizonDays() => kMedBookingHorizonDays;
int medNotifyLeadSec() => kMedNotifyLeadSec;

/// 照片 blob 附件通道（2026-09-08 附件通道；与 server blobs.ts 集中常量对齐）
const int kPhotoBlobPushBatch = 20; // 单次 push blob 数上限（契约 /e2ee/blobs/push）
const int kPhotoBlobGetBatch = 20; // 单次 get blob 数上限（契约 /e2ee/blobs/get）
const int kPhotoBlobQueryBatch = 200; // 单次 query 哈希数上限（契约 /e2ee/blobs/query）
/// 单次 push 请求体字节预算：server 路由级 bodyLimit 140MB（单 blob 128MB，2026-09-09
/// 裁决）——大图单独成批、小图仍按 ≤20 个打包；预算 132MB 留 JSON 开销余量防 413
const int kPhotoBlobPushBatchBytes = 132 * 1024 * 1024;

/// blob 通道 HTTP 超时（2026-09-09 裁决 900s：百兆 blob 慢上行余量；行同步仍 20s）
const int kPhotoBlobHttpTimeoutSec = 120;// 2026-12-06 深审修复：900→120（单请求 15 分钟阻塞同步链+UI 卡死面——批次 20 个/256MB 上限下 120s 足够批完成；慢网络失败下批重试自愈）

/// 云端 blob 删除宽限期（CR-A2-013 收口）：本地删照片后队列先保留 N 天再删
/// 云端密文——覆盖长期离线设备在「删除同步到达前仍持旧 meta 可拉取」的窗口。
const int kPhotoBlobDeleteGraceDays = 30;

/// 本地孤儿照片清理宽限（CR-A2-013 第二步）：对端删除同步后本地残留文件
/// 超过此龄才物理删除——防「刚保存尚未落 meta」的竞态误删。
const int kLocalPhotoOrphanGraceHours = 24;

/// 校验失败 blob 黑名单 TTL（CR-A2-013）：内容寻址不符的块到期后自动重试一次。
const int kPhotoBlobDroppedTtlDays = 30;

/// 黑名单容量上限（FIFO 淘汰，防异常场景无限增长）
const int kPhotoBlobDroppedMax = 500;
int photoBlobPushBatch() => kPhotoBlobPushBatch;
int photoBlobGetBatch() => kPhotoBlobGetBatch;
int photoBlobQueryBatch() => kPhotoBlobQueryBatch;
int photoBlobPushBatchBytes() => kPhotoBlobPushBatchBytes;
int photoBlobHttpTimeoutSec() => kPhotoBlobHttpTimeoutSec;
Duration photoBlobDeleteGrace() =>
    const Duration(days: kPhotoBlobDeleteGraceDays);
Duration localPhotoOrphanGrace() =>
    const Duration(hours: kLocalPhotoOrphanGraceHours);
Duration photoBlobDroppedTtl() =>
    const Duration(days: kPhotoBlobDroppedTtlDays);
int photoBlobDroppedMax() => kPhotoBlobDroppedMax;

/// 检查记录照片区（切片5）：缩略图圆角 / 图标尺寸 / 行高余量
const double kRadiusThumb = 8.0;
const double kPhotoRowPad = 4.0;
double radiusThumb() => kRadiusThumb;
double photoRowPad() => kPhotoRowPad;

/// 转文字 OCR（2026-09-10）：确认层编辑框可视行数上限（等宽多行，弹层内不越屏）
const int kOcrEditorMaxLines = 10;
int ocrEditorMaxLines() => kOcrEditorMaxLines;

/// 转文字 OCR 条带识别（2026-09-10 真机反馈：整页 4000px 级原图被 ML Kit
/// 内部降采样 ~3 倍 → 小字列丢失）。原图长边超过阈值 → 切横条带识别：
/// 全宽竖切、相邻条带重叠 12%（边界行不丢），条带坐标系长边压到 1800px
/// （模型内部再缩的倍数最小化，小字可读）。失败回退整图直喂。
const int kOcrStripThresholdPx = 2200;
const int kOcrStripMaxEdgePx = 1800;
const double kOcrStripOverlapRatio = 0.12;
int ocrStripThresholdPx() => kOcrStripThresholdPx;
int ocrStripMaxEdgePx() => kOcrStripMaxEdgePx;
double ocrStripOverlapRatio() => kOcrStripOverlapRatio;

/// 收据识别（2026-09-11）：商家名在收据头部几行内扫描（太深会捞到商品名）
const int kReceiptMerchantScanLines = 5;
int receiptMerchantScanLines() => kReceiptMerchantScanLines;

/// 统计页进度条（2026-09-11 窄屏批顺手取参化）

/// 仪表盘记账表现卡：支出分类 Top N（统计页融入 2026-09-11；全量分类看记账页）
const int kDashCategoryTopN = 3;
int dashCategoryTopN() => kDashCategoryTopN;

/// 动效参数（2026-09-11 UI P2/P3；全部尊重 reduce motion 无障碍）
const Duration kCountUpDuration = Duration(milliseconds: 600);
Duration countUpDuration() => kCountUpDuration;
const int kStaggerStepMs = 24; // 交错步进（每项延迟）
int staggerStepMs() => kStaggerStepMs;
const int kMaxStaggerItems = 8; // 交错上限（长列表不播，克制）
int maxStaggerItems() => kMaxStaggerItems;
const Duration kStaggerEntryDuration = Duration(milliseconds: 220);
Duration staggerEntryDuration() => kStaggerEntryDuration;
const double kStaggerEntrySlideDy = 0.04; // 上移起始偏移（4% 高度）
double staggerEntrySlideDy() => kStaggerEntrySlideDy;

/// 仪表盘（P4.1）：趋势窗口（月）/ 本周待办天数窗 / 隐私分危险线（低于红显）
const int kDashTrendMonths = 6;
const int kDashWeekDays = 7;
const int kDashPrivacyRiskBelow = 60;

/// 洞察（P4.2）：管理页参数输入框宽度（Wrap 流式四项）
const double kInsightParamFieldWidth = 168.0;

/// 管理控制台（2026-09-16）：键值行标签列宽

/// 管理控制台统计表（2026-10-29）：密文域表的行数/占用列宽

/// 管理控制台：时分秒滚轮（Material 时间选择器不含秒 → 自建三滚轮）

// 命令面板（交互重设计 P0）
const double kDialogPaletteMaxHeight = 480; // 面板内容最大高（动作+结果滚动区）
const double kDialogPaletteSideMargin = 120; // 宽屏两侧留白（防满宽）
const double kDialogPaletteTopMargin = 64; // 顶部对齐留白（顶部弹层形态）
// 窄屏留白收缩（2026-09-18 窄屏适配批，弹层宽度自适应立法）：屏宽低于参照宽
// 后按 (屏宽-参照)/2 收，下限 16——390px 屏内容宽 358 而非原固定 120 留白
// 挤成 150。
const double kDialogPaletteSideMarginNarrow = 16;
const double kDialogPaletteRefWidth = 480;
double dialogPaletteMaxHeight() => kDialogPaletteMaxHeight;
double dialogPaletteTopMargin() => kDialogPaletteTopMargin;

/// 面板两侧留白（随屏宽自适应：宽屏 120 不变，窄屏收缩到 16 下限）
double paletteSideMarginOf(double screenWidth) =>
    ((screenWidth - kDialogPaletteRefWidth) / 2).clamp(
      kDialogPaletteSideMarginNarrow,
      kDialogPaletteSideMargin,
    );

// 窄屏命令面板浮钮尺寸（小号 FAB 定制，避开 NavigationBar 与页面 FAB）
const double kPaletteFabSize = 44;
double paletteFabSize() => kPaletteFabSize;

/// 命令面板检索防抖（审查 CR-B8-005：每次键入对全表 scan，数据量增长后卡顿）
const int kPaletteSearchDebounceMs = 250;
Duration paletteSearchDebounce() =>
    const Duration(milliseconds: kPaletteSearchDebounceMs);

// Quick Capture 统一录入钮（交互重设计 P1，拍板④：主钮=直接记一笔，角标切域）
const double kQuickCaptureBadgeSize = 40; // 分域角标直径（小于主钮，视觉从属）
const double kQuickCaptureBadgeGap = 10; // 角标间/角标与主钮间距
const double kQuickCaptureBadgeIconSize = 20; // 角标图标尺寸
const double kQuickCaptureBadgeElevation = 2; // 角标投影（低于主钮 FAB 的 6）
double quickCaptureBadgeSize() => kQuickCaptureBadgeSize;
double quickCaptureBadgeGap() => kQuickCaptureBadgeGap;
double quickCaptureBadgeIconSize() => kQuickCaptureBadgeIconSize;
double quickCaptureBadgeElevation() => kQuickCaptureBadgeElevation;

// 分段表单弹层（交互 P2，M3 bottom sheet 形态替代长 AlertDialog）
const double kFormSheetMaxWidth = 640; // 宽屏限宽（窄屏自然全宽）
const double kFormSheetHeightFactor = 0.88; // 最大高度=屏高比例（留出把手与状态栏）

// 增强脱敏模型下载策略（P4 批1b 拍板：镜像免费流量优先，服务器兜底超时）
// P4 批2：推理分块上限（token 数近似——手机 CPU int8 长序列不现实，AI 出网
// 文本多为短段；换行优先切分见 model_inference._splitChunks）
const int kModelMaxTokens = 384;
int modelMaxTokens() => kModelMaxTokens;
// 验收四关阈值（int8 必实测纪律——下载后过四关才启用）
const int kModelAcceptMinRecallPct = 80; // 查全关：已知 PII 样本识别率下限
const int kModelAcceptMaxFalsePositive = 0; // 查准关：非 PII 样本误杀数上限
const int kModelAcceptLatencyMs = 8000; // 时延关：单条推理中位时延上限
int modelAcceptMinRecallPct() => kModelAcceptMinRecallPct;
int modelAcceptMaxFalsePositive() => kModelAcceptMaxFalsePositive;
int modelAcceptLatencyMs() => kModelAcceptLatencyMs;

double emptyPadding() => kEmptyPadding;
double listBottomPadding() => kListBottomPadding;
double progressSize() => kProgressSize;


const double kAlbumCellExtent = 120.0;
double albumCellExtent() => kAlbumCellExtent;

// 附件白名单（A 件 2026-10-15）：合同 PDF 等——扩展名小写集合；存储走照片
// 通道（blob 上限 128MB 同款）；图片不在此列（走照片区——避免双通道混淆）；
// 音频为 B 件录音（m4a=record 默认输出）；视频为 C 件（pickVideo 录/选）
const kAttachmentExts = {
  'pdf',
  'txt',
  'csv',
  'md',
  'json',
  'zip',
  'doc',
  'docx',
  'xls',
  'xlsx',
  'ppt',
  'pptx',
  'm4a',
  'mp3',
  'aac',
  'wav',
  'ogg',
  'mp4',
  'mov',
  'm4v',
  'webm',
  'avi',
  'mkv',
};
Set<String> attachmentExts() => kAttachmentExts;

// 附件单文件上限（C 件 2026-10-15）：与 server blob 上限对齐（128MB）——
// App 端前置检查免传整个文件才被 413 拒
const int kAttachmentMaxBytes = 128 * 1024 * 1024;
int attachmentMaxBytes() => kAttachmentMaxBytes;

// 头像选择器（件⑥）：单项直径/行高——描边圈后视觉直径约 52，行高留余量
const double kAvatarPickerItem = 44.0;
const double kAvatarPickerExtent = 52.0;
double avatarPickerItem() => kAvatarPickerItem;
double avatarPickerExtent() => kAvatarPickerExtent;

// 自定义头像（验收批）：输出边长（方形，256=身份小图够用+控传输体积）
const int kAvatarImageSize = 256;
int avatarImageSize() => kAvatarImageSize;
double tileTrailingMaxWidth(double screenWidth) =>
    screenWidth * kTileTrailingWidthFactor;
int fxTimeoutSec() => kFxTimeoutSec;
int fxRateScale() => kFxRateScale;
int reminderAheadDays() => kReminderAheadDays;

int claimReportDays() => kClaimReportDays;

int kitContactsMax() => kKitContactsMax;
List<int> kitWaitDayChoices() => kKitWaitDayChoices;

/// 应急包领取页路径（审查 CR-B6-007：原 kit_service 内联字面量）：
/// 短路径=server 下发 `claim_base` 的 go 入口域；长路径=sync 域回落。
String kitClaimPathShort() => '/claim';
String kitClaimPathFallback() => '/emergency/claim';

/// 默认币种（物品价格等无币种列场景的展示口径；与台账新建账户默认一致）。
/// 审查 CR-B3-014：原 items 页/表单两处硬编码 '¥'。
String defaultCurrency() => 'CNY';

/// 自定义等待期允许范围（审查 CR-B6-013：输入校验与提示共用同一口径）。
int kitWaitDaysMin() => 1;
int kitWaitDaysMax() => 365;

/// 字节换算基（KiB/MiB/GiB 显示用；CR-B7-012 参数化——原裸 1048576；
/// CR-B2-012 补 KiB/GiB：manage 域容量换算统一走 core/data_size.dart）。
int bytesPerKiB() => 1024;
int bytesPerMiB() => 1024 * 1024;
int bytesPerGiB() => 1024 * 1024 * 1024;

/// 反馈截图最长边（超过缩到该尺寸——清晰度够且控上传体积；原 feedback_page 局部常量）
int feedbackImageMaxDim() => 1600;

/// 管理台注册窗口默认开放天数（CR-B2b-012 参数化：原 admin_users_page 裸 7）

/// 每用户应急包数量上限（server `KITS_PER_USER_MAX` 同值）。审查 CR-B6-010：
/// 与联系人上限 [kitContactsMax] 语义不同，不得互借——调整联系人上限不应
/// 悄悄改变建包上限。
int kitsPerUserMax() => 3;

int warrantyExpiringDays() => kWarrantyExpiringDays;

double photoMaxScale() => kPhotoMaxScale;
double eventsSheetMaxHeight() => kEventsSheetMaxHeight;
double desktopBreakpoint() => kDesktopBreakpoint;
double contentMaxWidth() => kContentMaxWidth;
double fontSizeTiny() => kFontTiny;
double fontSizeXs() => kFontXs;
double fontSizeSm() => kFontSm;
double fontSizeMd() => kFontMd;
double fontSizeBase() => kFontBase;
double fontSizeLg() => kFontLg;
double fontSizeTitle() => kFontTitle;
double fontSizeDisplay() => kFontDisplay;
double lineHeightTight() => kLineHeightTight;
double lineHeightNormal() => kLineHeightNormal;
double lineHeightRelaxed() => kLineHeightRelaxed;
double indentGuideWidth() => kIndentGuideWidth;
int kitPageRefreshSec() => kKitPageRefreshSec;
int kitPhotosMaxBytes() => kKitPhotosMaxBytes;

/// 倒计时大数字字号（审查 CR-B7-012：原 `fontSizeTitle() + 2` 就地运算）
double fontSizeCountdown() => kFontTitle + 2;
double radiusCard() => kRadiusCard;

/// 概览趋势图高度（2026-11-07 记账域重构批）
double overviewChartHeight() => 120;

// ---- 管理页 / 帮助 / 导入（B2 批 2026-10-05：lint 规则2 跨行化后存量参数化）----

const double kImportAmountColWidth = 92.0; // 导入预览行金额列宽（右对齐）
const double kMonthCellHeight = 52.0; // 月份选择器单格高度（格点按钮）
const double kAccountStatusLabelWidth = 76.0; // 账号状态卡标签列宽
const double kLangBadgeWidth = 40.0; // 语言徽章宽（与"跟随系统"行占位同宽）
const double kLangBadgeHeight = 28.0; // 语言徽章高
const double kLangBadgeRadius = 6.0; // 语言徽章圆角
// （helpKvLabelWidth 撤——AboutPage _kv 专用，随五轮关于页撤真死）
double importAmountColWidth() => kImportAmountColWidth;
double monthCellHeight() => kMonthCellHeight;
double accountStatusLabelWidth() => kAccountStatusLabelWidth;
double langBadgeWidth() => kLangBadgeWidth;
double langBadgeHeight() => kLangBadgeHeight;
double langBadgeRadius() => kLangBadgeRadius;

// ---- 账务 UI（A3 批 2026-10-05：CR-A3-013 存量魔法数参数化）----

const double kMonthPickerMinWidth = 220.0; // 月份选择器宽度夹取下限
const double kMonthPickerMaxWidth = 360.0; // 上限（屏宽推导后 clamp）
const int kMonthPickerPerRow = 3; // 优先列数（12 月=3×4；窄屏 Wrap 兜底换行）
const double kLedgerTotalsBarHeight = 36.0; // 账本页汇总条高度
const double kTxnAvatarRadius = 18.0; // 流水行圆头像半径（图标同值）
const double kIconSizeMd = 18.0; // 行内中号图标（账务/导入列表）
const double kIconSizeHero = 54.0; // 空态/拦截页大图标（md×3 视觉层级）

/// 单标签锁探测超时（2026-10-25 Web Locks 批）：锁 API 正常毫秒级完成，
/// 超过此值=环境异常→fail-open 放行（app 可用性优先于锁防护——真机
/// 白屏实锚：启动链上的挂死会断整个 main）。
const int kSingleTabLockTimeoutMs = 3000;
const double kRadiusSm = 8.0; // 小圆角（账户详情等）
// ---- 域弹层容器（UI 重构二期批2 2026-10-17：原型 proto_capture_sheet 容器正式化）----
const double kMenuIconToneSize =
    36.0; // 域菜单行 tonal 圆图标容器边长（≥44 可点区由 ListTile 行高保证）
const double kMenuIconSize = 20.0; // 域菜单行图标尺寸
// ---- 照片缩略图（验收批 2026-10-18：相册滑入慢=格视图解码原图实锚）----
const int kPhotoThumbWidth = 480; // 缩略图宽（px，等比高；480=格视图 3x dpr 覆盖）
// ---- 清单条目列表（验收批 2026-10-19：ReorderableListView shrinkWrap 无界
// 高度=FormSheet 滚动嵌套失效——上限内滚）----
const double kClItemsMaxHeight = 360.0; // 条目列表最大高（超出内滚）
double monthPickerMinWidth() => kMonthPickerMinWidth;
double monthPickerMaxWidth() => kMonthPickerMaxWidth;
int monthPickerPerRow() => kMonthPickerPerRow;
double ledgerTotalsBarHeight() => kLedgerTotalsBarHeight;
double txnAvatarRadius() => kTxnAvatarRadius;
double iconSizeMd() => kIconSizeMd;
double iconSizeHero() => kIconSizeHero;
double radiusSm() => kRadiusSm;
double menuIconToneSize() => kMenuIconToneSize;
double menuIconSize() => kMenuIconSize;
int photoThumbWidth() => kPhotoThumbWidth;
double clItemsMaxHeight() => kClItemsMaxHeight;

// ---- 管理控制台（B2b 批 2026-10-05：CR-B2b-006 请求超时；CR-B2b-001 虚拟身份）----


// ---- 家庭共享（B1 批 2026-10-05：CR-B1-008 存量魔法数参数化）----

const int kShareTreeRowCap = 50; // 共享树单条列表展示上限（防大账本全量渲染）
const double kInviteQrSize = 180.0; // 邀请二维码尺寸
const double kInviteCodeLetterSpacing = 1.5; // 邀请码列表字距（等宽码易读）
const double kInviteCodeDigestSpacing = 2.0; // 邀请码大号展示字距（扫码/手抄）
int shareTreeRowCap() => kShareTreeRowCap;
double inviteQrSize() => kInviteQrSize;
double inviteCodeLetterSpacing() => kInviteCodeLetterSpacing;
double inviteCodeDigestSpacing() => kInviteCodeDigestSpacing;

// ---- 健忘事务（v1.3 N1 批 2026-10-05：仅本机速记域，spec-forget-notes.md）----

const int kForgetTtlDefaultDays = 7; // 默认有效期（天）——常见默认档
const List<int> kForgetTtlChoicesDays = [1, 3, 7, 30]; // 快捷档位
const int kForgetTtlMaxDays = 365; // 自定义有效期上限（天）
const int kForgetContentMaxChars = 140; // 一句话上限（防长文退化成笔记）
const int kForgetExpiryRedHours = 24; // 临焚标红阈值（小时）
int forgetTtlDefaultDays() => kForgetTtlDefaultDays;
List<int> forgetTtlChoicesDays() => kForgetTtlChoicesDays;
int forgetTtlMaxDays() => kForgetTtlMaxDays;
int forgetContentMaxChars() => kForgetContentMaxChars;
int forgetExpiryRedHours() => kForgetExpiryRedHours;
// ---- 地点收藏（v1.3 N2 批 2026-10-06：位置速选，spec-location-favorites）----

const int kLocFavMax = 12; // 收藏地点容量上限（超限淘汰最旧——速选队列不是台账）
int locFavMax() => kLocFavMax;

// ---- 诊断日志（2026-12-06 上线前置批：app 端排障盲区闭环，core/diag_log.dart）----

const int kDiagLogKeepDays = 30; // 本地滚动保留天数——与隐私政策「日志 30 天」口径对齐
const int kDiagLogMemCap = 500; // 内存环形缓冲条数（导出兜底+debug 级全量）
const int kDiagLogMaxFileBytes = 1024 * 1024; // 单日文件上限（1MB——异常风暴防炸盘）
const int kDiagLogExportRecentDays = 3; // 导出汇总窗口（天）——排障时效内的上下文
int diagLogKeepDays() => kDiagLogKeepDays;
int diagLogMemCap() => kDiagLogMemCap;
int diagLogMaxFileBytes() => kDiagLogMaxFileBytes;
int diagLogExportRecentDays() => kDiagLogExportRecentDays;
