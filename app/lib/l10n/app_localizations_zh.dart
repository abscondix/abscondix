// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => '妥匣';

  @override
  String get navLedger => '记账';

  @override
  String get navItems => '物品';

  @override
  String get vltEmpty => '还没有保存任何凭据';

  @override
  String get vltSharedBadge => '家人共享';

  @override
  String get vltSharedReadonly => '家人共享的条目为只读，可复制；编辑由所有者操作（家庭共享中管理）';

  @override
  String sharedBadgeN(Object n, Object name) {
    return '$name 等$n组';
  }

  @override
  String get sharedBadgeOwner => '来自 ';

  @override
  String get loadingCategories => '分类加载中…';

  @override
  String get shareTreeMemberHint => '带「已由组主共享」标记的=组主共享范围（全组生效）；你可在下方勾选自己的内容共享';

  @override
  String get shareTreeReadOnlyHint => '只读成员：可以查看共享范围，不能调整共享';

  @override
  String shareScopeBulkOnTitle(Object name) {
    return '共享「$name」';
  }

  @override
  String get shareScopeBulkOnConfirm => '将把该范围的全部现有内容与未来新增共享到该组，家庭成员可见。确定共享？';

  @override
  String shareScopeBulkOffTitle(Object name) {
    return '取消共享「$name」';
  }

  @override
  String get shareScopeBulkOffConfirm => '将把该范围的全部内容移出该组，家人将不再看到。确定取消？';

  @override
  String get vltAdd => '新增';

  @override
  String get vltEdit => '编辑凭据';

  @override
  String get vltSite => '站点（如：某购物网）';

  @override
  String get vltUsername => '用户名/账号';

  @override
  String get vltPassword => '密码';

  @override
  String get vltTypePassword => '密码';

  @override
  String get vltTypeIdCard => '证件';

  @override
  String get vltTypeTotp => '两步验证';

  @override
  String get vltTypeBankCard => '银行卡';

  @override
  String get vltTypeSshKey => 'SSH 密钥';

  @override
  String get vltSiteIdCard => '证件名称（如 身份证）';

  @override
  String get vltSiteTotp => '服务名';

  @override
  String get vltSiteBankCard => '银行';

  @override
  String get vltSiteSshKey => '用途/主机';

  @override
  String get vltUserHolder => '姓名/持卡人';

  @override
  String get vltUserSsh => '用户名';

  @override
  String get vltFieldNumber => '证件号码';

  @override
  String get vltFieldTotpSecret => 'TOTP 密钥（Base32）';

  @override
  String get vltFieldCardNo => '卡号';

  @override
  String get vltFieldPrivateKey => '私钥';

  @override
  String get vltValidUntil => '有效期至';

  @override
  String get vltIssuer => '签发机关';

  @override
  String get vltCardType => '卡类型（借记/信用）';

  @override
  String get vltUrl => '网址（可空）';

  @override
  String get vltNote => '备注（可空）';

  @override
  String get vltGenerate => '生成';

  @override
  String get vltCheckOne => '检查泄露';

  @override
  String get vltCheckAll => '批量体检';

  @override
  String get vltCheckNone => '没有可体检的密码条目';

  @override
  String get vltSafe => '未出现在已知泄露中';

  @override
  String get vltCopy => '复制密码';

  @override
  String get vltSaved => '已保存';

  @override
  String get vltUpdated => '已更新';

  @override
  String get vltLockedHint => '保险库已锁定——输入主口令解锁';

  @override
  String get vltPlainWarning => '未启用端到端加密：密码以明文存于本机。建议在管理页启用 E2EE。';

  @override
  String vltPwnedCount(Object n) {
    return '$n 个密码已出现在泄露中！';
  }

  @override
  String vltPwned(Object n) {
    return '已泄露（出现 $n 次）';
  }

  @override
  String vltCopied(Object s) {
    return '已复制，$s 秒后自动清除剪贴板';
  }

  @override
  String get vltTotpWaitSecret => '填写有效 Secret 后显示动态码';

  @override
  String get vltTotpCopied => '已复制';

  @override
  String get vltHealthEntry => '保险库体检';

  @override
  String vltHealthProgress(Object n, Object m) {
    return '检查中 $n/$m …';
  }

  @override
  String vltCheckNetFail(Object n) {
    return '$n 项检查失败（网络）';
  }

  @override
  String get schEmpty => '还没有日程或待办';

  @override
  String get schAdd => '新增';

  @override
  String get schEdit => '编辑日程';

  @override
  String get schTitle => '标题';

  @override
  String get schTitleRequired => '标题不能为空';

  @override
  String get schNote => '备注（可空）';

  @override
  String get schKind => '类型';

  @override
  String get schKindTodo => '待办';

  @override
  String get schKindEvent => '事件';

  @override
  String get schKindAnniversary => '周年';

  @override
  String get schRepeat => '重复';

  @override
  String get schRepeatLabel => '重复';

  @override
  String get schRepNone => '不重复';

  @override
  String get schRepDaily => '每天';

  @override
  String get schRepWeekly => '每周';

  @override
  String get schRepMonthly => '每月';

  @override
  String get schRepYearly => '每年';

  @override
  String get schRemind => '提醒（App 内）';

  @override
  String get schRemindOff => '不提醒';

  @override
  String schRemindAt(Object m) {
    return '提前 $m 分钟';
  }

  @override
  String get schOverdue => '已逾期';

  @override
  String get schToday => '今天';

  @override
  String get schUpcoming => '即将到来';

  @override
  String get schDone => '已完成';

  @override
  String get schAllDay => '全天';

  @override
  String schDatePick(Object d) {
    return '日期 $d';
  }

  @override
  String schCountdown(Object d, Object h, Object m) {
    return '还剩 $d天$h小时$m分';
  }

  @override
  String schCountdownHm(Object h, Object m) {
    return '还剩 $h小时$m分';
  }

  @override
  String schCountdownM(Object m) {
    return '还剩 $m分';
  }

  @override
  String schRemindTooClose(Object m) {
    return '提醒时刻已过或太近（提前 $m 分钟），本次未设提醒';
  }

  @override
  String get schNotifyFail => '提醒调度失败（请检查系统通知/闹钟权限）';

  @override
  String monthShort(Object m) {
    return '$m';
  }

  @override
  String schStartsAt(Object time) {
    return '$time 开始';
  }

  @override
  String schStartsAtDay(Object date) {
    return '$date（全天）';
  }

  @override
  String get navSchedule => '日程';

  @override
  String get navVault => '保险库';

  @override
  String get privacyFirstAsk => '做个隐私体检吗？一分钟了解自己的数据安全状况（管理页 → 隐私防线）';

  @override
  String get privacyFirstAskGo => '去做';

  @override
  String get privacyFirstAskLater => '暂不';

  @override
  String get navManage => '管理';

  @override
  String get navHealth => '健康';

  @override
  String get navDashboard => '仪表盘';

  @override
  String get navToday => '事务';

  @override
  String get cmdPaletteHint => '搜索记录…（Ctrl+K）';

  @override
  String get cmdActionsHeader => '命令';

  @override
  String get cmdRecordsHeader => '记录';

  @override
  String get cmdNoResult => '无匹配';

  @override
  String get cmdGoPrivacy => '数据与安全';

  @override
  String get cmdGoSovereignty => '数据主权（导出/传递/回收站）';

  @override
  String get cmdGoCategory => '分类中心';

  @override
  String get paletteJumpGroup => '跳转';

  @override
  String get paletteDomainSub => '域';

  @override
  String get paletteSettingsSub => '设置';

  @override
  String get insightEnable => '洞察卡';

  @override
  String get insightEnableDesc => '本地规则引擎（数据不出设备）；默认关闭，开启后在仪表盘显示命中提醒';

  @override
  String get insightParamDeficit => '连续赤字月数';

  @override
  String get insightParamShare => '单类支出占比 %';

  @override
  String get insightParamPile => '逾期日程堆积数';

  @override
  String get insightParamMeds => '用药将止天数';

  @override
  String get insightSaved => '参数已保存并生效';

  @override
  String get insightParamsTitle => '洞察参数';

  @override
  String insRuleDeficit(Object n, Object cur) {
    return '$cur 已连续 $n 个月入不敷出，看看支出结构';
  }

  @override
  String insRuleShare(Object cat, Object share) {
    return '本月「$cat」占支出 $share%，集中度偏高';
  }

  @override
  String insRuleWarranty(Object n) {
    return '$n 件物品保修即将到期，记得安排';
  }

  @override
  String insRuleBorrow(Object n) {
    return '$n 件借出物品已到/过约定归还日';
  }

  @override
  String insRulePile(Object n) {
    return '日程已逾期 $n 条，建议清理或改期';
  }

  @override
  String insRuleMeds(Object n, Object days) {
    return '$n 个用药计划将在 $days 天内结束';
  }

  @override
  String get accountsSectionTitle => '记账账户';

  @override
  String get sectionBooks => '账本';

  @override
  String get newBook => '新建账本';

  @override
  String get newBookHint => '如：报销、旅行';

  @override
  String get sectionCategories => '分类';

  @override
  String get kindExpense => '支出';

  @override
  String get kindIncome => '收入';

  @override
  String categoryWithKind(Object name, Object kind) {
    return '$name（$kind）';
  }

  @override
  String addSubOf(Object name) {
    return '加“$name”子分类';
  }

  @override
  String newSubUnder(Object name) {
    return '新增“$name”子分类';
  }

  @override
  String get newTopCategory => '新建一级分类';

  @override
  String get categoryNameHint => '分类名称';

  @override
  String get nameHint => '名称';

  @override
  String get renameCategory => '重命名分类';

  @override
  String get rename => '重命名';

  @override
  String get bookDeleteEntry => '删除账本';

  @override
  String get bookDeleteConfirm => '删除该账本？账本内历史流水不会被删除（仍在「全部」中可见），此操作可在回收站恢复。';

  @override
  String get disableKeepHistory => '停用（历史记录保留）';

  @override
  String get cancel => '取消';

  @override
  String get confirm => '确定';

  @override
  String get done => '完成';

  @override
  String get next => '下一步';

  @override
  String get retry => '重试';

  @override
  String get exportTitle => '数据导出';

  @override
  String get exportEntry => '数据导出';

  @override
  String get exportEntrySub => 'JSON 完整备份 / CSV 记账导出，全程离线';

  @override
  String get exportAuditEntry => '导出审计';

  @override
  String get exportAuditEntrySub => '数据出口留痕，可查看可清除';

  @override
  String get exportStepRange => '① 选择范围';

  @override
  String get exportDomainLedger => '记账';

  @override
  String get exportDomainLedgerSub => '账本、分类、账户、全部流水（含转账/调整）';

  @override
  String get exportDomainItems => '物品';

  @override
  String get exportDomainItemsSub => '物品、事件、物品分类';

  @override
  String get exportDomainAccounts => '账户';

  @override
  String get exportDomainSchedule => '日程';

  @override
  String get exportDomainHealth => '健康';

  @override
  String get exportDomainVault => '保险库';

  @override
  String get exportDomainVaultSub => '凭据敏感：导出件中为明文，请妥善保管';

  @override
  String get exportDomainChecklists => '事务清单';

  @override
  String get exportDomainPlaceFavs => '地点收藏';

  @override
  String get exportDomainNotes => '资料速记';

  @override
  String get exportDomainAlbum => '相册';

  @override
  String get exportPackModeTitle => '包内容';

  @override
  String get exportPackModeFull => '完整包（推荐）';

  @override
  String get exportPackModeFullSub => '数据 + 照片/附件原文件，zip 内含可离线阅读的报告';

  @override
  String get exportPackModeDataOnly => '仅数据';

  @override
  String get exportPackModeDataOnlySub => '只有数据行，不含照片/附件文件（体积小）';

  @override
  String get exportVaultConfirmTitle => '导出保险库？';

  @override
  String get exportVaultConfirmBody => '导出件中的保险库凭据为明文，拿到文件的人都能查看。确定要包含吗？';

  @override
  String get exportXlsxDomainNote => 'Excel 仅支持记账与物品域，其余域勾选将被忽略';

  @override
  String get exportXlsxNoDomain => 'Excel 仅支持记账与物品域——请先勾选';

  @override
  String get exportTimeRange => '时间范围';

  @override
  String get exportAllTime => '全部时间';

  @override
  String get exportCustomRange => '自定义范围';

  @override
  String get exportRangeLedgerOnly => '时间过滤仅作用于记账流水';

  @override
  String get exportRangeRequired => '自定义范围请先选择起止日期';

  @override
  String get exportFrom => '开始日期';

  @override
  String get exportTo => '结束日期';

  @override
  String get exportStepFormat => '② 选择格式';

  @override
  String get exportFormatJson => '数据包（zip 完整备份）';

  @override
  String get exportFormatJsonSub => '数据 + 照片/附件原文件与可读报告，可在导入页完整恢复';

  @override
  String get exportFormatCsv => 'CSV（记账便携）';

  @override
  String get exportFormatCsvSub => '收支流水，可被账单导入直接回读';

  @override
  String get exportCsvLedgerOnly => 'CSV 仅导出记账域（转账/调整行按不计收支导出）';

  @override
  String get exportFormatXlsx => 'Excel 全量（.xlsx）';

  @override
  String get exportFormatXlsxSub => '单文件多工作表：记账/账本/分类/账户/物品等，人可读可回导';

  @override
  String get exportXlsxRangeNote => '时间范围仅作用于记账工作表，其余工作表始终全量。';

  @override
  String exportRangePrecisionNote(Object tz) {
    return '精确到时分秒，按本机时区（$tz）解释';
  }

  @override
  String get exportDeleteOne => '删除此条记录';

  @override
  String get backupFileLabel => '妥匣备份文件（json/xlsx）';

  @override
  String get importBackupTab => '导入妥匣备份';

  @override
  String get importExternalTab => '导入外部账单';

  @override
  String get importZipTitle => 'Abscondix 数据包（zip）';

  @override
  String get importZipModeFull => '完整包';

  @override
  String get importZipModeDataOnly => '仅数据';

  @override
  String importZipDomainsN(int n) {
    return '$n 个域';
  }

  @override
  String importZipFilesN(int n) {
    return '$n 个附件';
  }

  @override
  String get importZipAllNote => '将恢复包内全部域的数据（合并语义：只新增或更新，不删除本机已有数据）。';

  @override
  String get pickBackupFile => '选择备份文件（.zip / .json / .xlsx）';

  @override
  String get pickBackupHint =>
      '来自「管理 → 数据导出」的数据包（zip）/ JSON / Excel 文件；先选文件，再选要恢复的事项。';

  @override
  String get importPickDomains => '选择要导入的事项';

  @override
  String get domainLedgerSubJ => '账本、分类、全部流水（含转账/调整）';

  @override
  String get domainLedgerSubX => '账本、分类 + 记账工作表（流水走预览确认）';

  @override
  String get importApply => '开始恢复';

  @override
  String get importBackupNote => '合并语义：同名记录以更新时间新者胜，不删除任何现有数据。';

  @override
  String get externalOnlyLedger => '外部来源暂仅支持记账账单（物品/账户请用妥匣备份）';

  @override
  String get xlsxLedgerSheetBad => '记账工作表无法识别（表头不完整）';

  @override
  String xlsxMergedSummary(Object merged, Object skipped) {
    return '物品/账户/账本/分类已合并：写入 $merged 行，保留旧值 $skipped 行';
  }

  @override
  String get fbTitle => '反馈 Bug / 建议';

  @override
  String get helpDocs => '使用文档';

  @override
  String get apkDlTitle => '安装包（APK）下载';

  @override
  String get apkDlQrHint => '用另一台设备扫码直接下载';

  @override
  String get helpCheckUpdate => '更新 / 下载安装包';

  @override
  String get helpFeedback => '反馈 Bug / 建议';

  @override
  String get helpAbout => '关于';

  @override
  String get helpPrivacy => '隐私政策';

  @override
  String get termsTitle => '用户协议';

  @override
  String get termsSec1Title => '一、服务性质';

  @override
  String get termsSec1Body =>
      'Abscondix 为个人及家庭提供记账、物品、健康等记录工具。数据默认保存在你的设备本地；你主动启用同步后，数据以端到端加密形式上传至你所连接的服务器，服务器无法解密内容。';

  @override
  String get termsSec2Title => '二、账号与安全';

  @override
  String get termsSec2Body =>
      '账号以邮箱注册。主口令是你数据的唯一钥匙：它不离开设备、我们无法找回。若你遗失主口令且没有可用的恢复码，已加密的数据将无法恢复——这是端到端加密的设计结果，请妥善保管口令与恢复码。';

  @override
  String get termsSec3Title => '三、你的行为';

  @override
  String get termsSec3Body =>
      '你承诺合法使用本服务，不利用其存储、传播违法信息。你对存入的内容及其合法性负责；本应用仅为记录工具。';

  @override
  String get termsSec4Title => '四、知识产权';

  @override
  String get termsSec4Body =>
      '本软件及相关知识产权归开发者所有。应用中开源部分遵循其各自的开源许可证。你存入的内容归你所有，我们不主张任何权利。';

  @override
  String get termsSec5Title => '五、数据与备份';

  @override
  String get termsSec5Body =>
      '你的数据归你所有，可随时在应用内导出。我们建议你定期备份。因设备丢失、系统故障或口令遗失导致的数据损失，在法律允许范围内我们不承担责任。';

  @override
  String get termsSec6Title => '六、免责声明';

  @override
  String get termsSec6Body =>
      '服务按「现状」提供。健康域的记录与提醒仅为信息整理，不构成任何医疗建议或诊断——健康决策请咨询专业医师。在法律允许的最大范围内，我们不对间接损失承担责任。';

  @override
  String get termsSec7Title => '七、服务变更与终止';

  @override
  String get termsSec7Body =>
      '服务可能随版本迭代调整或终止。如终止官方托管服务，我们将提前通知并提供数据导出途径；你也可随时迁移至自己部署的服务器。';

  @override
  String get termsSec8Title => '八、法律适用与联系';

  @override
  String get termsSec8Body =>
      '本协议适用中华人民共和国法律。对本协议或服务有任何疑问，请通过 support@abscondix.com 联系我们。';

  @override
  String get helpLicenses => '开源许可证';

  @override
  String get helpChecking => '正在检查更新…';

  @override
  String get iosUpdateHint =>
      'iOS 版暂不支持应用内更新。开发阶段请连接 Mac 重新安装新版；正式上架 App Store 后，将支持通过商店更新。';

  @override
  String get iosUpdateGoStore => '前往 App Store 更新';

  @override
  String get updStart => '开始下载';

  @override
  String get updBrowserDownload => '用浏览器下载';

  @override
  String get updLater => '以后再说';

  @override
  String get updCancelDl => '取消下载';

  @override
  String get updDownloading => '下载中';

  @override
  String get updVerifying => '校验中…（SHA256）';

  @override
  String get updReady => '下载完成、校验通过，可以安装';

  @override
  String get updInstall => '安装';

  @override
  String get updNeedGrant => '需要先允许本应用安装未知应用（系统设置，仅授权一次），开启后回来点「安装」';

  @override
  String get updGoSettings => '去开启';

  @override
  String get updVerifyFail => '安装包校验失败（SHA256 不符），文件已删除，请稍后重试';

  @override
  String get updNoSha => '服务器未提供安装包校验值（SHA256），已拒绝安装';

  @override
  String updDownloadFail(Object reason) {
    return '下载失败：$reason';
  }

  @override
  String get updWebHint => '已打开浏览器下载，完成后请自行安装';

  @override
  String helpUpdateAvailable(Object version) {
    return '发现新版本 $version';
  }

  @override
  String helpUpdateUpToDate(Object version) {
    return '已是最新版本（$version）';
  }

  @override
  String get helpUpdateNotes => '更新说明';

  @override
  String get helpUpdateNoInfo => '暂时无法获取更新信息，请稍后再试';

  @override
  String get helpUpdateNoServer => '未配置服务器地址，请先在 管理→账号 完成配置';

  @override
  String helpUpdateFetchFail(Object base) {
    return '无法从 $base 获取版本信息，请稍后再试';
  }

  @override
  String helpCurrentVersion(Object version) {
    return '当前版本：$version';
  }

  @override
  String helpLatestVersion(Object version) {
    return '最新版本：$version（安装包）';
  }

  @override
  String helpApkVersion(Object version) {
    return '安装包版本：$version';
  }

  @override
  String get helpLocalNewer => '当前版本较安装包更新（本地或内测构建，无需下载）';

  @override
  String get aboutTitle => '关于';

  @override
  String get aboutAppName => 'Abscondix';

  @override
  String get aboutVersion => '版本';

  @override
  String get aboutBuild => '构建';

  @override
  String get aboutServer => '服务器';

  @override
  String get aboutE2ee => '端到端加密';

  @override
  String get aboutE2eeOn => '已启用';

  @override
  String get aboutE2eeOff => '未启用';

  @override
  String get helpDocIntroTitle => '快速上手';

  @override
  String get helpDocIntroBody =>
      '打开即用，数据默认只在本机。底部标签：记账 / 物品 / 健康 / 日程 / 管理；右下「＋」直接记一笔，角标可加物品、记健康、建日程。';

  @override
  String get helpDocLedgerTitle => '记账';

  @override
  String get helpDocLedgerBody =>
      '多账本、两级分类、收入/支出/转账/期初/调整；可导入支付宝/微信/钱迹/随手记/京东账单 CSV，收据可拍照识别。金额精确到分，历史流水只追加不篡改。';

  @override
  String get helpDocItemsTitle => '物品';

  @override
  String get helpDocItemsBody =>
      '登记实物与虚拟物品：分类树、位置词典、保修与保单提醒、订阅识别；照片端到端加密后随云同步。';

  @override
  String get helpDocHealthTitle => '健康档案';

  @override
  String get helpDocHealthBody => '记录就诊、体检、用药、指标，支持证件照片与复诊日程联动；首次使用需确认知情同意。';

  @override
  String get helpDocScheduleTitle => '日程与提醒';

  @override
  String get helpDocScheduleBody =>
      '列表视图（逾期/今日/未来/完成分组）、重复规则、完成打卡；到点推送通知（可选铃声）。';

  @override
  String get helpDocVaultTitle => '保险库';

  @override
  String get helpDocVaultBody =>
      '保存密码、证件、TOTP 动态码、银行卡、SSH 密钥；TOTP 全程端上计算，密钥不出设备。';

  @override
  String get helpDocAccountsTitle => '账户与货币';

  @override
  String get helpDocAccountsBody => '管理多账户与币种：转账、余额时点、汇率折算；金额以最小货币单位存储。';

  @override
  String get helpDocSyncTitle => '同步与端到端加密';

  @override
  String get helpDocSyncBody =>
      '默认离线可用。启用端到端加密后，上传服务器的内容全程密文（服务器看不到明文）；主口令与恢复码请妥善保管，主口令遗忘可用恢复码重设。';

  @override
  String get helpDocFamilyTitle => '家庭共享与数据主权';

  @override
  String get helpDocFamilyBody =>
      '可创建家庭组，按整域/类别/单条共享账本、物品、日程与照片；导出、导入、回收站、审计在「管理 → 数据管理」。';

  @override
  String get helpPrivIntroTitle => '总则';

  @override
  String get helpPrivIntroBody => 'Abscondix坚持数据最小化与隐私优先：能不采集就不采集，能在本机处理就不出网。';

  @override
  String get helpPrivCollectTitle => '我们收集什么';

  @override
  String get helpPrivCollectBody =>
      '默认仅在你主动注册并启用同步时，向官方托管服务器上传端到端加密后的密文；服务器无法解密内容。本 App 无第三方统计或广告 SDK。';

  @override
  String get helpPrivLocalTitle => '本机数据';

  @override
  String get helpPrivLocalBody => '数据保存在本机数据库；开启全库加密后以密文落盘。你可随时在「数据管理」导出或清空。';

  @override
  String get helpPrivCloudTitle => '云端与账号';

  @override
  String get helpPrivCloudBody =>
      '账号令牌与主口令用于识别账号、解密数据；主口令不离开设备（仅本地派生密钥）。反馈邮件仅在你主动发送时由客服邮箱接收，不经同步服务器。';

  @override
  String get helpPrivThirdTitle => '第三方与共享';

  @override
  String get helpPrivThirdBody => '不向任何第三方出售或共享你的数据；家庭共享仅限你主动加入的组成员可见。';

  @override
  String get helpPrivOcrTitle => '识别质量反馈';

  @override
  String get helpPrivOcrBody =>
      '拍照识别在你的设备上完成，识别内容不自动上传。若你主动通过「识别不准？反馈改进」发送反馈邮件，邮件内容（含你附上的单据照片）将由官方读取，仅用于改进识别算法；发送前你可在邮件客户端中查看或删除附件。';

  @override
  String get helpPrivRightsTitle => '你的权利';

  @override
  String get helpPrivRightsBody => '你可随时导出、修改、删除数据或注销账号（服务器数据一并清除）。';

  @override
  String get helpPrivContactTitle => '联系我们';

  @override
  String get helpPrivContactBody => '隐私相关问题请通过「反馈」入口联系我们。';

  @override
  String get exportRun => '导出';

  @override
  String get exportReadyHint => '点击「导出」生成本地文件';

  @override
  String get exportDone => '导出完成';

  @override
  String get exportFileName => '文件名';

  @override
  String get exportFileSize => '大小';

  @override
  String get exportRowCount => '行数';

  @override
  String get exportSavedTo => '保存位置';

  @override
  String get exportJsonNote => '数据包为完整备份：保留全部字段与软删记录，可解压查看或随时在导入页恢复。';

  @override
  String get exportCsvNote => 'CSV 为便携格式：仅收支流水可回读；转账/调整行仅供对账查看。完整备份请用 JSON。';

  @override
  String get exportAuditNote => '本次导出已记入本地审计日志（管理页 → 导出审计）。';

  @override
  String get exportAuditTitle => '导出审计';

  @override
  String get exportAuditEmpty => '还没有数据出口记录';

  @override
  String get exportClearAudit => '清除全部记录';

  @override
  String get exportClearConfirm => '清除全部导出审计记录？';

  @override
  String get e2eeOn => '已启用';

  @override
  String get e2eeEnableBtn => '设置主口令并启用';

  @override
  String get e2eeChangePassBtn => '修改口令';

  @override
  String get accRecoveryEntry => '恢复码';

  @override
  String get accNewDeviceLogin => '新设备登录';

  @override
  String get accRecoveryStatus => '恢复码';

  @override
  String get accRecoveryOn => '已生成';

  @override
  String get accRecoveryOnHint => '已生成，无法查看；点按可重新生成';

  @override
  String get accRecoveryCannotView =>
      '恢复码只在生成时显示一次；服务器只保存加密信封，任何设备（包括生成它的设备）之后都无法查看。';

  @override
  String get accRecoveryOff => '未生成';

  @override
  String get accRecoveryOffHint => '尚未生成恢复码；主口令丢失时将无法找回数据，建议现在生成。';

  @override
  String get accRecoveryGenerate => '生成恢复码';

  @override
  String get accRecoveryRegenerate => '重新生成恢复码';

  @override
  String get accRecoveryRegenConfirm => '重新生成后旧恢复码立即失效，确定继续？';

  @override
  String get accRecoveryTitle => '恢复码（请抄写）';

  @override
  String get accRecoveryHint => '恢复码只显示一次，请抄写并妥善保管；主口令丢失时可用它找回数据。';

  @override
  String get accRecoveryCopy => '复制';

  @override
  String get accRecoveryCopied => '已复制';

  @override
  String get accRecoveryDone => '我已抄录';

  @override
  String get accRecoveryVerify => '验证抄录';

  @override
  String get accRecoveryVerifyTitle => '验证恢复码';

  @override
  String get accRecoveryVerifyHint => '按顺序重新输入 12 个词；可选，仅用于确认抄录无误。';

  @override
  String get accRecoveryVerifyOk => '恢复码验证通过';

  @override
  String get accRecoveryVerifyFail => '恢复码不一致，请检查后重试';

  @override
  String get accRecoveryUse => '用恢复码恢复';

  @override
  String get accRecoveryUseHint => '输入 12 个词，然后设置新主口令。';

  @override
  String get accRecoveryCodeLabel => '恢复码（12 词）';

  @override
  String get accRecoveryNewPass => '新主口令（至少 8 字符）';

  @override
  String get accRecoveryNewPassConfirm => '确认新主口令';

  @override
  String get accRecoveryPassMismatch => '两次输入的主口令不一致';

  @override
  String get accRecoveryRestored => '恢复成功，已设置新主口令';

  @override
  String get accRecoveryNeedPass => '输入当前主口令以生成恢复码';

  @override
  String get accRecoveryUploadWarn => '恢复码未上传 server，请在账号页重试';

  @override
  String get e2eePassLabel => '主口令（至少 8 字符）';

  @override
  String get e2eeNewPassLabel => '新口令（至少 8 字符）';

  @override
  String get e2eeOldPassLabel => '当前口令';

  @override
  String get e2eePassConfirmLabel => '再输一遍确认';

  @override
  String get e2eeEnableDesc =>
      '启用后，服务器只保存密文与同步元数据（时间/软删标记），看不到任何数据内容。启用后自动生成 12 词恢复码，请抄写保存；主口令丢失可用恢复码重设。';

  @override
  String get e2eePassChanged => '口令已修改（数据未重加密，信封重包裹）';

  @override
  String get syncE2eeKeyMissing => '加密未就绪，请先恢复主口令';

  @override
  String get syncPlaintextDisabled => '明文同步已关闭：请先在下方「端到端加密」启用主口令，再同步（数据将端到端加密）';

  @override
  String get bkNeedKeyTitle => '恢复加密';

  @override
  String get bkNeedKeyBody => '解密云备份需要主口令（口令只在本机使用，不会上传）。';

  @override
  String get manageGroupLedger => '记账';

  @override
  String get dataImportTitle => '导入';

  @override
  String get dataImportTile => '导入数据';

  @override
  String get dataImportSub => 'Abscondix 数据库（JSON/ZIP/XLSX）——备份恢复与迁移';

  @override
  String get dataExportTitle => '导出';

  @override
  String get accQuotaManage => '会员配额';

  @override
  String get accStatusServer => '服务器';

  @override
  String get accStatusUser => '用户';

  @override
  String get accStatusSync => '同步';

  @override
  String get accStatusE2ee => '加密';

  @override
  String get accE2eeMismatch => '部分加密数据无法解开';

  @override
  String accE2eeMismatchHint(Object n) {
    return '本机解不开服务器上的 $n 行数据，两种可能：① 这台设备是新设备、或你在其他设备改过主口令——点下方「输入主口令解锁」即可修复；② 这些是用更早主口令加密的旧数据——任何口令都解不开（数据本身无异常，其余数据不受影响），可点「忽略旧数据」不再提示。';
  }

  @override
  String get accE2eeRecoverBtn => '输入主口令解锁';

  @override
  String get accE2eeRecoverTitle => '输入主口令';

  @override
  String get accE2eeRecoverHint =>
      '输入本账号的主口令（首次启用加密时设置的那个）。输入后本机会重新生成解密密钥；本机原有密钥解不开时，自动改用服务器上保存的密钥封包。';

  @override
  String get accE2eeRecoverDone => '已解锁，正在同步…';

  @override
  String get accStatusTier => '档位';

  @override
  String get accStatusUsage => '总用量';

  @override
  String get accStatusQuota => '配额';

  @override
  String get entQuotaUnlimited => '不限';

  @override
  String entQuotaGb(Object gb) {
    return '$gb GB';
  }

  @override
  String get e2eeEnabledToast => '端到端加密已启用';

  @override
  String get entSection => '会员与配额';

  @override
  String get entTierFree => '免费版';

  @override
  String get entTierPro => 'Pro';

  @override
  String get entTierFounder => '创始会员';

  @override
  String entQuotaLabel(Object gb) {
    return '存储容量：$gb GB';
  }

  @override
  String get entRestore => '恢复购买';

  @override
  String get entReceiptLabel => '官网收据（base64 票据）';

  @override
  String get entRestored => '已恢复';

  @override
  String get entEditQuota => '调整配额';

  @override
  String get entEditQuotaHint => '设置自己的存储容量上限（整数 GB；留空取消）。密文、照片与云备份合并计量。';

  @override
  String get entQuotaGbLabel => '配额（GB）';

  @override
  String get entQuotaReset => '恢复默认';

  @override
  String get entPrivacyPromise => '导出、加密、删除永远免费——隐私本体不进任何付费墙。';

  @override
  String get bkSection => '云备份（E2EE）';

  @override
  String get bkAuto => '自动备份（每天一次，启动时检查）';

  @override
  String get bkNever => '从未备份';

  @override
  String bkLast(Object time) {
    return '上次备份：$time';
  }

  @override
  String get bkBackupNow => '立即备份';

  @override
  String get bkRestore => '从备份恢复…';

  @override
  String get bkPrivacyNote => '备份以端到端加密上传，服务器只见密文；恢复永不限配额。';

  @override
  String bkDone(Object kb, Object pruned) {
    return '备份完成：$kb KB（清理旧版本 $pruned 份）';
  }

  @override
  String get bkQuotaTitle => '存储容量已满';

  @override
  String bkQuotaBody(Object quota, Object used) {
    return '配额 $quota GB，已用 $used GB（密文/照片/备份合并计量）。升级档位或在会员中调整自设上限。';
  }

  @override
  String get bkQuotaGoEnt => '去会员与配额';

  @override
  String get bkNoVersions => '服务器上还没有备份版本';

  @override
  String get bkPickVersion => '选择要恢复的版本';

  @override
  String get bkRestoreConfirmTitle => '恢复备份？';

  @override
  String get bkRestoreConfirmBody => '备份内容将合并进本地库（不删除现有数据；同名以更新时间新者胜）。';

  @override
  String bkRestored(Object n) {
    return '恢复完成：新增/更新 $n 行';
  }

  @override
  String get pvSection => '隐私防线';

  @override
  String get pvBreachTitle => '邮箱泄露查询（HIBP）';

  @override
  String get pvBreachDesc =>
      '泄露查询直连 haveibeenpwned.com（BYOK：使用你自己的 API key），Abscondix服务器不经手。查询由你手动触发，无后台轮询。';

  @override
  String get pvKeyOn => '已配置 API key（查询直连 HIBP）';

  @override
  String get pvKeyOff => '未配置 HIBP API key——泄露查询不可用';

  @override
  String get pvKeyLabel => 'HIBP API key';

  @override
  String get pvKeySave => '保存';

  @override
  String get pvKeyClear => '清除';

  @override
  String get pvKeyHint =>
      'key 在 haveibeenpwned.com/API/Key 申请（订阅 \$3.95/月起）；只存本机安全存储，查询从本设备直发 HIBP。';

  @override
  String get pvNoKey => '未配置 HIBP API key——请先在上方填入自有 key（申请指引见说明）';

  @override
  String get pvBreachMissingNoKey => '本分未含泄露面（未配置 HIBP key）——配置后查询即可计入。';

  @override
  String get pvNotChecked => '未检查——点击行开始';

  @override
  String pvBreachCount(Object n) {
    return '出现于 $n 次数据泄露';
  }

  @override
  String get pvAddEmailLabel => '添加邮箱';

  @override
  String get pvAdd => '添加';

  @override
  String get pvCheckAll => '检查全部邮箱';

  @override
  String pvCheckFailed(Object msg) {
    return '查询失败：$msg';
  }

  @override
  String get pvQuizTitle => '防护自评';

  @override
  String get pvQAuthCount => '活跃的第三方授权数量（App/网站/设备）';

  @override
  String get pvQDeviceLevel => '设备权限检查习惯';

  @override
  String get pvDevLevel0 => '从不检查';

  @override
  String get pvDevLevel1 => '偶尔检查';

  @override
  String get pvDevLevel2 => '出问题才检查';

  @override
  String get pvDevLevel3 => '定期检查权限';

  @override
  String get pvQEmail2fa => '主邮箱已开启两步验证';

  @override
  String get pvQPasswordManager => '使用密码管理器';

  @override
  String get pvQAutolock => '设备自动锁屏已开启';

  @override
  String get pvQBackupHabit => '有定期备份习惯';

  @override
  String get pvQPublicWifi => '公共 WiFi 上谨慎处理敏感操作';

  @override
  String get pvQBonus => 'Abscondix之外还有数据备份副本（+5）';

  @override
  String get pvCompute => '计算隐私评分';

  @override
  String get pvGradeExcellent => '优秀';

  @override
  String get pvGradeGood => '良好';

  @override
  String get pvGradePass => '及格';

  @override
  String get pvGradeRisk => '风险';

  @override
  String pvCompare(Object last, Object now) {
    return '上次 $last 分 → 本次 $now 分';
  }

  @override
  String pvMissing(Object dims) {
    return '本次未含：$dims（其余维度权重已归一化）';
  }

  @override
  String get pvDimBreach => '泄露面';

  @override
  String get pvDimAuth => '授权面';

  @override
  String get pvDimDevice => '设备面';

  @override
  String get pvDimBehavior => '行为面';

  @override
  String get pvRBreaches => '邮箱出现在泄露库';

  @override
  String get pvRHighRisk => '含高危平台泄露';

  @override
  String get pvRAuth => '活跃授权过多';

  @override
  String get pvRDevice => '权限检查习惯不足';

  @override
  String get pvShareHint => '截图分享你的隐私评分';

  @override
  String get importBill => '导入数据（账单/Abscondix数据库）';

  @override
  String get language => '语言';

  @override
  String get layoutLockedItem => '必选项';

  @override
  String get bellPreview => '试听';

  @override
  String get signOutTitle => '退出登录';

  @override
  String get signOutConfirm =>
      '退出登录会先与服务器确认同步状态：已同步则删除本机全部数据（服务器副本保留）；未同步可选择先锁定或仍退出（丢失未同步数据）。';

  @override
  String get signOutSyncChecking => '正在与服务器确认同步状态…';

  @override
  String get signOutWipeConfirm =>
      '数据已同步到服务器。退出将删除本机全部数据（服务器副本保留）。在此设备重新使用需登录并同步。确定退出？';

  @override
  String get signOutUnsyncedBody =>
      '有数据尚未同步到服务器（同步失败或照片未传完）。现在退出将永久丢失这些数据。可以先锁定，待同步完成后再退出。';

  @override
  String get signOutNoServerBody =>
      '未配置同步服务器，本机数据没有云端副本。现在退出将永久丢失全部数据。可以先锁定，配置同步后再退出。';

  @override
  String get signOutLockBtn => '先锁定（保留数据）';

  @override
  String get signOutLockedToast => '已锁定，数据保留；下次同步成功后可再退出';

  @override
  String get signOutExitAnywayBtn => '仍要退出（丢失未同步数据）';

  @override
  String get signOutLoseConfirm => '未同步的数据将永久丢失且无法恢复。确定仍要退出？';

  @override
  String get gateRecoverWithCode => '用恢复码解锁（忘记主口令时）';

  @override
  String get accRecoveryVerifyFailRetryTitle => '验证未通过';

  @override
  String get accRecoveryVerifyFailRetry => '恢复码不一致——可能是抄录有误。要再显示一次核对吗？';

  @override
  String get accRecoveryVerifyReshow => '重新显示';

  @override
  String get screenshotAllowTitle => '允许截屏';

  @override
  String get screenshotAllowSub =>
      '默认关闭：Android 截屏录屏被屏蔽；iOS 录屏时显示遮罩。开启后内容可被截取/录制（保险库明文期间仍强制屏蔽）。';

  @override
  String get accSwitchUseRecovery => '忘记主口令？用恢复码恢复';

  @override
  String get accSwitchNeedUrlToken => '恢复码路径需先填写服务器地址与账号令牌';

  @override
  String get accSwitchRecovered => '已用恢复码恢复并设置新主口令';

  @override
  String get screenCaptureMask => '屏幕录制中——内容已隐藏保护，停止录屏后自动恢复';

  @override
  String get wipeLocalTitle => '恢复出厂';

  @override
  String get wipeLocalDone => '已恢复出厂状态';

  @override
  String get wipeInProgress => '正在清除本机数据，请稍候…';

  @override
  String wipeFailed(Object e) {
    return '清除失败：$e\n请重试（不会保留部分状态）';
  }

  @override
  String wipeLocalFailed(Object err) {
    return '恢复出厂失败：$err';
  }

  @override
  String get regPartialTitle => '账号已创建，加密未启用';

  @override
  String regPartialBody(Object err) {
    return '注册未完成：$err\n\n你的账号已创建（令牌已保存），但端到端加密未启用。请在账号管理中点「设置主口令并启用」完成启用后再使用；在完成前，设备迁移二维码不可用。';
  }

  @override
  String get cfgQrNeedE2ee => '加密未启用，迁移二维码不可用——请先在「设置主口令并启用」完成启用';

  @override
  String get layoutUseDefault => '默认布局';

  @override
  String get catTabExamKinds => '检查种类';

  @override
  String get catTabMetricKinds => '指标种类';

  @override
  String get kindListAdd => '新建种类';

  @override
  String get kindRemoveTitle => '删除种类';

  @override
  String get kindDeleteAction => '删除';

  @override
  String get kindRemoveConfirm => '删除后表单下拉不再出现该选项；历史记录仍显示原值。确定删除？';

  @override
  String get kindListHint => '种类字典（跨端同步）：新增后即可在对应表单下拉选择。';

  @override
  String kindIdSubtitle(Object id) {
    return '标识 $id（重命名不影响已存记录）';
  }

  @override
  String get kindNewNameLabel => '新名称';

  @override
  String get catTabLocations => '位置';

  @override
  String get locAddRoom => '新建房间';

  @override
  String get locAddSpot => '新建收纳建议';

  @override
  String locAddSpotOf(Object room) {
    return '在「$room」下新建收纳';
  }

  @override
  String get locRemoveRoom => '删除房间';

  @override
  String locRemoveRoomConfirm(Object room) {
    return '删除房间「$room」将同时移除其全部收纳建议（不影响已录入物品的位置值）。确定？';
  }

  @override
  String get locRemoveSpot => '删除收纳建议';

  @override
  String locRemoveSpotConfirm(Object spot) {
    return '删除收纳建议「$spot」？（不影响已录入物品的位置值）';
  }

  @override
  String get locDictHint => '位置词典（两级建议）：仅用于表单建议与级联，删除不影响已录入物品。';

  @override
  String get appLockedHint => '已锁定——输入主口令解锁全部数据';

  @override
  String get appUnlock => '解锁';

  @override
  String get newCategoryInline => '新建类别';

  @override
  String get themeTitle => '主题';

  @override
  String get themeAuto => '跟随系统';

  @override
  String get themeClassic => '经典暗';

  @override
  String get themeLight => '明亮';

  @override
  String get themeInk => '墨韵';

  @override
  String get themeCeladon => '青瓷';

  @override
  String get bellSwitchTitle => '提醒铃声';

  @override
  String get bellSwitchSubtitle => '到点响铃，点通知或打开应用停止（走系统闹钟声音流）';

  @override
  String get followSystem => '跟随系统';

  @override
  String get notTranslated => '暂未翻译';

  @override
  String get sectionAccounts => '账户';

  @override
  String get accountNew => '新建账户';

  @override
  String get accountEdit => '编辑账户';

  @override
  String get accountName => '账户名称';

  @override
  String get kindSavings => '储蓄';

  @override
  String get kindCredit => '信用卡';

  @override
  String get kindVirtualWallet => '虚拟钱包';

  @override
  String get accountCurrency => '币种';

  @override
  String get accountInstitution => '机构（可选）';

  @override
  String get initialBalance => '期初余额（元，可为负）';

  @override
  String get targetBalance => '目标余额（差值将记为一条调整明细）';

  @override
  String get accBalanceInvalid => '余额格式不正确（可为负数，最多两位小数）';

  @override
  String get accountDeleteTitle => '删除账户';

  @override
  String accountDeleteConfirm(Object name) {
    return '确定删除「$name」？\n其历史交易保留（账户字段清空），期初流水一并移除。';
  }

  @override
  String get toastAccountNameRequired => '账户名不能为空';

  @override
  String get setInitialBalance => '期初余额';

  @override
  String get accountPicker => '账户';

  @override
  String get uncategorizedFunds => '未分类资金';

  @override
  String get transferTab => '转账';

  @override
  String transferFromAmount(Object symbol) {
    return '转出金额（$symbol）*';
  }

  @override
  String get initialBalanceRow => '期初余额';

  @override
  String get balanceAdjustRow => '余额调整';

  @override
  String balanceInline(Object amount) {
    return '余额 $amount';
  }

  @override
  String transferToLine(Object name) {
    return '转账至 $name';
  }

  @override
  String get rateInvalid => '汇率无效（需为正数）';

  @override
  String transferRateLabel(Object from, Object to) {
    return '汇率（1 $from = $to）';
  }

  @override
  String get transferRateHint => '有当日汇率时自动填入，可手动调整';

  @override
  String transferReceiveEstimate(Object symbol, Object amount) {
    return '到账约 $symbol$amount';
  }

  @override
  String get transferFrom => '转出账户';

  @override
  String get transferTo => '转入账户';

  @override
  String get transferSameAccount => '转出与转入不能是同一账户';

  @override
  String transferDone(Object filename) {
    return '已生成密文包：$filename';
  }

  @override
  String get emptyMonth => '本月还没有记录，点 + 记一笔';

  @override
  String get amountInvalid => '金额无效（最多两位小数）';

  @override
  String get pickCategoryFirst => '请选择分类';

  @override
  String get amountLabel => '金额（元）';

  @override
  String get noteOptional => '备注（可选）';

  @override
  String get today => '今天';

  @override
  String get save => '保存';

  @override
  String yearLabel(Object year) {
    return '$year 年';
  }

  @override
  String get balance => '结余';

  @override
  String get ledgerSummaryIncome => '收入';

  @override
  String get ledgerSummaryExpense => '支出';

  @override
  String ledgerHeroSub(Object month, Object book, Object count) {
    return '$month · $book · $count 个账本';
  }

  @override
  String get ledgerDomainSettings => '记账设置';

  @override
  String get ledgerBookAll => '全部';

  @override
  String get ledgerDomainBooks => '账本·账户·分类';

  @override
  String get ledgerDomainBooksSub => '管理账本、资金账户与分类';

  @override
  String itemsSegVault(Object n) {
    return '保险库 $n';
  }

  @override
  String get itemsDomainSettings => '物品设置';

  @override
  String get itemsDomainCats => '物品分类与位置';

  @override
  String get itemsDomainCatsSub => '管理物品分类与位置词典';

  @override
  String get todayHeroTitle => '今天';

  @override
  String todayHeroSub(Object date, Object n, Object m) {
    return '$date · $n 件要务 · $m 件待跟进';
  }

  @override
  String todayDigestExpense(Object amount) {
    return '本月支出 $amount';
  }

  @override
  String todayTodoSummary(num n, num m) {
    return '今日待办 $n 件（逾期 $m）';
  }

  @override
  String get todayViewAll => '看全部（日程）';

  @override
  String todayDigestRemind(Object n) {
    return '$n 件物品到期提醒';
  }

  @override
  String get segChecklist => '清单';

  @override
  String get segForget => '健忘';

  @override
  String get paletteSearchBtn => '搜索';

  @override
  String get paletteRecordGroup => '数据';

  @override
  String get paletteRecordSub => '记录';

  @override
  String get setGroupAccountData => '账号与数据';

  @override
  String get setGroupMe => '账户';

  @override
  String get setGroupMyData => '数据';

  @override
  String get accDangerZone => '危险区';

  @override
  String get autoLockTitle => '自动锁定';

  @override
  String get autoLockEnable => '自动锁定';

  @override
  String get autoLockOnPause => '退出应用时锁定';

  @override
  String get autoLockOnSystemLock => '系统锁屏时锁定';

  @override
  String get autoLockIdleLabel => '闲置时自动锁定（应用在前台但长时间无操作）';

  @override
  String get autoLockIdleNever => '永不';

  @override
  String autoLockIdleMinutes(String n) {
    return '$n 分钟';
  }

  @override
  String get autoLockIdleCustom => '自定义';

  @override
  String get autoLockIdleMinUnit => '分钟';

  @override
  String get bioUnlockTitle => '生物识别快速解锁';

  @override
  String get bioUnlockSub => '用指纹/面容代替主口令解锁（仅存解锁密钥，不存主口令）';

  @override
  String get bioUnlockNoLockHint => '当前未启用任何自动锁定（永不锁定），无需快速解锁';

  @override
  String get bioUnlockEnableTitle => '启用生物识别解锁';

  @override
  String get categoryPickerTitle => '选择分类';

  @override
  String get memberPicker => '成员';

  @override
  String get memberPickerNone => '不指定';

  @override
  String get memberNameLabel => '成员名';

  @override
  String get bioUnlockEnableBody =>
      '启用前请先输入主口令核对——本机安全存储只保存解锁密钥（不是主口令本身），生物识别验证通过后即用它快速解锁。';

  @override
  String get seedResetTitle => '重建预置数据';

  @override
  String get seedResetSub => '按当前语言重建预置账本/分类/成员名（自建数据不受影响）';

  @override
  String get seedResetConfirm => '预置账本/分类/成员将重置为当前语言的名称（改过名的预置项与自建数据不动）。继续？';

  @override
  String seedResetDone(Object n) {
    return '已重建 $n 项预置数据';
  }

  @override
  String get bioUnlockAuthReason => '验证生物识别以启用快速解锁';

  @override
  String get bioUnlockOn => '生物识别解锁已启用';

  @override
  String get bioUnlockBtn => '用生物识别解锁';

  @override
  String get bioUnlockNotAvail => '本机不支持生物识别';

  @override
  String get itemsSegVaultPlain => '保险库';

  @override
  String get setGroupSafety => '应急与安全';

  @override
  String get setGroupLook => '个性化';

  @override
  String get setGroupAbout => '帮助中心';

  @override
  String get setGroupSecurity => '安全与行为';

  @override
  String get setGroupSmart => '智能';

  @override
  String get setGroupSub => '订阅';

  @override
  String get setFabPos => '新增按钮位置';

  @override
  String get setFabLeft => '左下';

  @override
  String get setFabLeftHint => '开启后\"新增\"按钮移到左下角（左利手）';

  @override
  String get privacySectionName => '隐私';

  @override
  String get healthDomainCats => '健康种类';

  @override
  String get itemStatusInPlace => '在库';

  @override
  String get itemStatusField => '状态';

  @override
  String get itemStatusLentOut => '借出中';

  @override
  String get itemStatusTransferred => '已转移';

  @override
  String get itemStatusConfiscated => '被没收';

  @override
  String get itemStatusLost => '丢失';

  @override
  String get itemStatusDiscarded => '已报废';

  @override
  String get itemStatusConsumed => '已消耗';

  @override
  String get itemStatusSold => '已售出';

  @override
  String get itemEventLend => '借出';

  @override
  String get itemEventReturn => '归还';

  @override
  String get itemEventTransfer => '转移';

  @override
  String get itemEventConfiscate => '没收';

  @override
  String get itemEventLose => '报失';

  @override
  String get itemEventDiscard => '报废';

  @override
  String get itemEventConsume => '消耗';

  @override
  String get itemEventSell => '出售';

  @override
  String get itemEventNote => '备注';

  @override
  String get reminderWarranty => '保修到期';

  @override
  String get reminderValid => '有效期';

  @override
  String get reminderReturnDue => '约定归还';

  @override
  String get reminderTrial => '退货试用';

  @override
  String get reminderPremium => '自动续费将至';

  @override
  String get reminderGrace => '已过期·请确认扣款';

  @override
  String get reminderClaim => '理赔报案时效';

  @override
  String get warrantyFilterLabel => '保修';

  @override
  String get warrantyAll => '全部物品';

  @override
  String get warrantyIn => '保修中';

  @override
  String get warrantyExpiring => '即将过保';

  @override
  String get warrantyExpired => '已过保';

  @override
  String warrantyLeft(Object n) {
    return '保修剩 $n 天';
  }

  @override
  String warrantyExpiredAgo(Object n) {
    return '已过保 $n 天';
  }

  @override
  String get subTitle => '订阅管理';

  @override
  String get subMonthlyTotal => '月均支出';

  @override
  String get subYearlyTotal => '年均支出';

  @override
  String get subCycleMonthly => '每月';

  @override
  String get subCycleQuarterly => '每季';

  @override
  String get subCycleYearly => '每年';

  @override
  String subLastCharge(Object date) {
    return '上次 $date';
  }

  @override
  String subNextExpected(Object date) {
    return '预计下次 $date';
  }

  @override
  String subChargeCount(Object n) {
    return '$n 笔';
  }

  @override
  String get subEmpty => '未识别到周期扣款';

  @override
  String get subEmptyHint =>
      '识别依据：同一备注+同一金额的支出出现至少 2 次且间隔稳定。记账时在备注写清收款方（如「某视频会员」），识别更准。';

  @override
  String get subToItem => '转为订阅物品';

  @override
  String get subIgnore => '忽略';

  @override
  String get subCreated => '已创建订阅物品（续费提醒已生效）';

  @override
  String get subEntryTooltip => '订阅管理';

  @override
  String get kindPhysical => '实物';

  @override
  String get kindVirtual => '虚拟';

  @override
  String get itemsTitle => '物品';

  @override
  String get filterAll => '全部';

  @override
  String get showTerminal => '显示已流转（转移/报废等）';

  @override
  String get hideTerminal => '隐藏已流转';

  @override
  String get itemsEmpty => '暂无物品，点 + 新增';

  @override
  String get filterCategory => '分类';

  @override
  String get filterAllCategories => '全部分类';

  @override
  String get filterStatus => '状态';

  @override
  String get filterAllStatuses => '全部状态';

  @override
  String get menuReturn => '归还';

  @override
  String get menuGiveAway => '转移（送人）';

  @override
  String get menuReportLost => '报失';

  @override
  String get menuDiscard => '报废';

  @override
  String get menuRestore => '恢复为在库';

  @override
  String get menuAddNote => '记备注';

  @override
  String get menuHistory => '事件历史';

  @override
  String restoreConfirm(Object name, Object status) {
    return '「$name」当前为$status，恢复后回到主列表，原事件历史保留并自动记一条恢复备注。';
  }

  @override
  String get restoreDone => '已恢复';

  @override
  String daysOverdue(Object n) {
    return '已逾期 $n 天';
  }

  @override
  String get dueToday => '今天到期';

  @override
  String daysLeft(Object n) {
    return '剩 $n 天';
  }

  @override
  String get itemNew => '新增物品';

  @override
  String get itemEdit => '编辑物品';

  @override
  String get kindHint => '新种类先到 管理页→物品分类 建树';

  @override
  String get fieldName => '名称';

  @override
  String get fieldCategory => '分类';

  @override
  String get fieldQuantity => '数量';

  @override
  String get fieldPrice => '价格(元)';

  @override
  String get fieldReturnDays => '退货/试用(天)';

  @override
  String get fieldAcquiredDate => '购入日期';

  @override
  String get fieldLocationRoom => '位置·在哪';

  @override
  String get fieldLocationSpot => '位置·放哪';

  @override
  String get suggestionsHint => '点选填入 · 长按删除预置';

  @override
  String get noMatchHint => '无匹配预置，直接输入即可（保存后自动记住）';

  @override
  String removeRoomConfirm(Object name) {
    return '删除「$name」建议？';
  }

  @override
  String get removeRoomImpact => '其关联的「放哪」建议将一并删除。仅影响输入建议，不动已录入物品。';

  @override
  String removeSpotConfirm(Object name) {
    return '删除「$name」建议？';
  }

  @override
  String removeSpotImpact(Object room) {
    return '仅影响「$room」下的输入建议，不动已录入物品。';
  }

  @override
  String get pickRoomFirst => '先在左边选/填「在哪」，「放哪」建议按其给出';

  @override
  String get fieldWarranty => '保修到期';

  @override
  String get photoSectionTitle => '照片';

  @override
  String get photoAdd => '添加';

  @override
  String get photoMissing => '照片不在本机';

  @override
  String get photoMissingHint => '照片已加密同步；此照片尚未到达本机，可在添加它的设备上同步后再试';

  @override
  String get photoPreviewTitle => '照片';

  @override
  String get photoDelete => '删除照片';

  @override
  String get photoDeleteTitle => '删除照片';

  @override
  String get photoDeleteConfirm => '确定删除这张照片？删除后条目缩略图一并消失。';

  @override
  String get photoFileMissing => '照片不在本机，云端也未取到（已在云端密文通道尝试拉取；请在添加它的设备上同步后再试）';

  @override
  String get fieldIssuer => '发卡方';

  @override
  String get fieldValidUntil => '有效期至';

  @override
  String get unlimited => '无期限';

  @override
  String get unlimitedLabel => '无期限（长期）';

  @override
  String get unset => '未设置';

  @override
  String get fieldWebsite => '网址';

  @override
  String get websiteHint => '如 www.iqiyi.com';

  @override
  String get fieldAccountRef => '关联账号';

  @override
  String get accountRefHint => '用户名/绑定手机/邮箱（密码一律不存，用密码管理器）';

  @override
  String get fieldBalance => '面值/余额(元)';

  @override
  String get autoRenew => '自动续费';

  @override
  String get toastNameRequired => '名称不能为空';

  @override
  String get toastCategoryRequired => '请选择分类';

  @override
  String get toastPriceInvalid => '价格格式无效（最多两位小数）';

  @override
  String get toastBalanceInvalid => '余额格式无效';

  @override
  String get btnUpdate => '更新';

  @override
  String get deleteItem => '删除';

  @override
  String get deleteItemTitle => '删除物品';

  @override
  String deleteItemConfirm(Object name) {
    return '确定删除「$name」？\n删除后从列表消失（历史事件保留在库中）。';
  }

  @override
  String recordEventTitle(Object name) {
    return '$name · 记事件';
  }

  @override
  String get eventTypeLabel => '事件类型';

  @override
  String get eventOther => '其他（自定义）';

  @override
  String get customTypeLabel => '自定义类型';

  @override
  String get customTypeHint => '如 维修 / 送洗';

  @override
  String get eventDateLabel => '事件日期';

  @override
  String get counterpartyLabel => '相关人';

  @override
  String get counterpartyRequired => '相关人';

  @override
  String get counterpartyHint => '借给谁 / 转给谁 / 被谁没收';

  @override
  String get expectedReturnLabel => '约定归还日';

  @override
  String get toastTypeRequired => '请选择或填写事件类型';

  @override
  String get toastCounterpartyRequired => '请填写相关人（借给谁/转给谁/被谁没收）';

  @override
  String get toastReturnDateRequired => '请选择约定归还日';

  @override
  String get btnRecord => '记录';

  @override
  String get noteLabel => '备注';

  @override
  String get itemCategoriesTitle => '物品分类';

  @override
  String get newKind => '新种类';

  @override
  String categoryWithCount(Object name, Object n) {
    return '$name（$n）';
  }

  @override
  String newTopCategoryKind(Object kind) {
    return '新建一级分类（$kind）';
  }

  @override
  String get newKindTitle => '新种类名称';

  @override
  String get disableKeepHistoryItems => '停用（历史物品保留）';

  @override
  String get defaultCategoryName => '其他';

  @override
  String eventsHistoryTitle(Object name) {
    return '事件历史 · $name';
  }

  @override
  String get noEvents => '暂无事件';

  @override
  String loadFailed(Object e) {
    return '读取失败：$e';
  }

  @override
  String expectedReturnOn(Object date) {
    return '约定 $date 归还';
  }

  @override
  String get cfgShowQr => '设备迁移二维码';

  @override
  String get cfgQrNeedSaved => '请先填好服务器地址与访问令牌';

  @override
  String get cfgQrHint => '对方扫码（或手输下方 8 位配对码）后输入主口令即可登录；配对码 10 分钟内有效、一次性使用';

  @override
  String get cfgQrInvalid => '不是有效的配置码';

  @override
  String cfgQrExpiry(Object t) {
    return '有效期至 $t（一次性，过期重新生成）';
  }

  @override
  String get cfgQrLegacyHint => '旧版配置码（携带凭据）已导入——建议改用新配对码迁移（可独立识别设备）';

  @override
  String get cfgQrImported => '已填入，核对无误后点「保存配置」';

  @override
  String get cfgQrScanHint => '对准另一台设备上显示的配置二维码';

  @override
  String scanCameraFailed(Object detail) {
    return '相机初始化失败：$detail';
  }

  @override
  String get syncSaved => '已保存';

  @override
  String get syncUnsaved => '未保存';

  @override
  String get syncNow => '立即同步';

  @override
  String get syncNever => '未同步';

  @override
  String get syncSyncing => '同步中…';

  @override
  String get syncNotConfigured => '未配置服务器';

  @override
  String syncOk(Object pushed, Object pulled) {
    return '成功：上行 $pushed / 下行 $pulled';
  }

  @override
  String syncFailed(Object error) {
    return '失败：$error';
  }

  @override
  String get importTitle => '导入账单';

  @override
  String get csvFileLabel => 'CSV 账单';

  @override
  String get pickCsv => '选择 CSV 账单文件';

  @override
  String get repick => '重新选择文件';

  @override
  String get importHint =>
      '支持支付宝 / 微信 / 钱迹 / 随手记 / 京东金融导出的 CSV（GBK 与 UTF-8 编码均可）。\n退款、待确认、转账、不计收支等行会自动跳过；重复导入同文件提示 0 新增。';

  @override
  String get importUnrecognized =>
      '无法识别账单格式：未找到已支持的来源表头特征。\n当前支持：支付宝 / 微信 / 钱迹 / 随手记 / 京东金融。\n请确认导出的是原始 CSV（不要用 Excel 另存）。';

  @override
  String readFileFailed(Object e) {
    return '读取文件失败：$e';
  }

  @override
  String get noBook => '没有可用账本，先在管理页新建账本';

  @override
  String missingCategory(Object n) {
    return '还有 $n 笔未选分类（未命中默认映射），请逐条选择或改用其他分类。';
  }

  @override
  String get confirmImport => '确认导入';

  @override
  String importDone(Object added, Object dup, Object invalid) {
    return '导入完成：新增 $added 笔，重复跳过 $dup 笔，无效跳过 $invalid 笔';
  }

  @override
  String summarySource(Object src) {
    return '来源：$src';
  }

  @override
  String summaryImportable(Object n) {
    return '可导入 $n 笔';
  }

  @override
  String summaryDup(Object n) {
    return '重复 $n 笔';
  }

  @override
  String summaryNoMap(Object n) {
    return '待选分类 $n 笔';
  }

  @override
  String summarySkipped(Object n) {
    return '自动跳过 $n 笔（退款/待确认/不计收支等）';
  }

  @override
  String get noCategoryLabel => '未选分类';

  @override
  String skipPrefix(Object reason) {
    return '跳过：$reason';
  }

  @override
  String get dupRow => '重复（已存在同指纹记录）';

  @override
  String get suspectedDup => '疑似重复：时间金额与已有记录相同（备注不同）——若为同一笔请取消导入';

  @override
  String get txnDetailTitle => '流水详情';

  @override
  String get detailKind => '类型';

  @override
  String get detailCategory => '分类';

  @override
  String get detailAmount => '金额';

  @override
  String get detailAccount => '账户';

  @override
  String get detailBalanceAfter => '扣后余额';

  @override
  String get detailTransferTo => '转入账户';

  @override
  String get detailReceived => '到账';

  @override
  String get detailRate => '汇率';

  @override
  String rateOneTo(Object from, Object rate, Object to) {
    return '1 $from = $rate $to';
  }

  @override
  String get detailCurrency => '币种';

  @override
  String get detailNote => '备注';

  @override
  String get detailTags => '标签';

  @override
  String get detailOccurredAt => '发生时间';

  @override
  String get detailCreatedAt => '记录时间';

  @override
  String get detailUuid => '流水号';

  @override
  String get noNote => '无备注';

  @override
  String get kindTransferRow => '转账';

  @override
  String get detailDelete => '删除此笔流水';

  @override
  String get currentBalanceLabel => '当前余额';

  @override
  String get accountTxns => '逐笔流水';

  @override
  String get accountTxnsEmpty => '暂无流水';

  @override
  String fromAccountLine(Object name) {
    return '来自 $name';
  }

  @override
  String get trashTitle => '回收站';

  @override
  String get trashScopeLedger => '记账回收站';

  @override
  String get trashScopeItems => '物品回收站';

  @override
  String get trashScopeHealth => '健康回收站';

  @override
  String get trashScopeToday => '事务回收站';

  @override
  String get trashEmpty => '回收站是空的';

  @override
  String get addFirstTxn => '记第一笔';

  @override
  String trashCount(Object n) {
    return '$n 条已删记录';
  }

  @override
  String get trashSub => '删除的记录都在这里，可随时恢复';

  @override
  String get restore => '恢复';

  @override
  String get movedToTrash => '已移入回收站';

  @override
  String selectionCount(num n) {
    return '已选 $n 条';
  }

  @override
  String get selectionAll => '全选';

  @override
  String deletedAtLine(Object time) {
    return '删除于 $time';
  }

  @override
  String get trashTabDeleted => '已删除';

  @override
  String get trashTabConflicts => '冲突历史';

  @override
  String get conflictEmpty => '暂无冲突记录';

  @override
  String get conflictSub => '同步冲突时被覆盖的旧版本在此保留 30 天，可找回';

  @override
  String conflictLine(Object loser, Object winner) {
    return '$loser 的版本 · 覆盖于 $winner';
  }

  @override
  String get healthEmpty => '还没有就诊记录';

  @override
  String get healthAdd => '新增就诊';

  @override
  String get healthEdit => '编辑就诊';

  @override
  String healthDatePick(Object date) {
    return '就诊日期 $date';
  }

  @override
  String get healthOrg => '医疗机构';

  @override
  String get healthDepartment => '科室';

  @override
  String get healthDoctor => '医生';

  @override
  String get healthChiefComplaint => '主诉';

  @override
  String get healthDiagnosis => '诊断（医生原话，手动录入）';

  @override
  String get healthTreatment => '处置/用药摘要';

  @override
  String get healthFollowupPick => '复诊日期（可选）';

  @override
  String healthFollowupOn(Object date) {
    return '复诊 $date';
  }

  @override
  String get healthFollowupClear => '清除复诊日期';

  @override
  String get healthNote => '备注';

  @override
  String get healthVisitFallback => '就诊';

  @override
  String get healthFollowupGen => '生成复诊日程';

  @override
  String get healthFollowupDone => '复诊日程已生成';

  @override
  String healthFollowupSchTitle(Object where) {
    return '复诊：$where';
  }

  @override
  String healthYearLabel(Object y) {
    return '$y 年';
  }

  @override
  String get healthConsentTitle => '开启健康档案';

  @override
  String get healthConsentAgree => '同意并开启';

  @override
  String get healthConsentLater => '暂不开启';

  @override
  String get healthConsentP1 => '记录内容：就诊记录、用药计划、体检指标，均由您手动录入。';

  @override
  String get healthConsentP2 => '存储位置：仅保存在本机（本地加密）；开启云同步后健康数据强制端到端加密。';

  @override
  String get healthConsentP3 => '保存期限：由您全权管理，可随时删除单条记录或清空全部健康数据。';

  @override
  String get healthConsentP4 => 'Abscondix不提供医疗建议、诊断或治疗，本功能仅做记录与提醒。';

  @override
  String get healthTabVisits => '就诊';

  @override
  String get healthTabMetrics => '指标';

  @override
  String get metricEmpty => '还没有体检指标，录入后可按类型筛选';

  @override
  String get metricAdd => '新增指标';

  @override
  String get metricTrendTitle => '趋势速览';

  @override
  String get metricEdit => '编辑指标';

  @override
  String metricDatePick(Object date) {
    return '测量日期 $date';
  }

  @override
  String get metricTypeLabel => '指标类型';

  @override
  String get metricTypeBp => '血压';

  @override
  String get metricTypeGlucose => '血糖';

  @override
  String get metricTypeWeight => '体重';

  @override
  String get metricTypeHeight => '身高';

  @override
  String get metricTypeHr => '心率';

  @override
  String get metricTypeTemp => '体温';

  @override
  String get metricUnitBp => 'mmHg';

  @override
  String get metricUnitGlucose => 'mmol/L';

  @override
  String get metricUnitWeight => 'kg';

  @override
  String get metricUnitHeight => 'cm';

  @override
  String get metricUnitHr => '次/分';

  @override
  String get metricUnitTemp => '℃';

  @override
  String get metricValueLabel => '数值';

  @override
  String get metricValueRequired => '数值不能为空';

  @override
  String get metricValueHint => '如 120/80 或 65.5';

  @override
  String get metricAll => '全部';

  @override
  String get metricLatest => '最新';

  @override
  String get metricEarliest => '最早';

  @override
  String get metricCount => '条数';

  @override
  String metricCountN(Object n) {
    return '$n 条';
  }

  @override
  String syncWarnBadCipherSkip(Object n) {
    return '跳过 $n 行旧数据（服务器上旧口令时期加密的行，本机当前口令不可读，已忽略）';
  }

  @override
  String get syncWarnGatedStalePush => '新路由（日程/保险库/健康）推送失败——服务器升级后自动恢复，无需操作';

  @override
  String get syncWarnGatedStalePull => '新路由（日程/保险库/健康）拉取失败——服务器升级后自动恢复，无需操作';

  @override
  String syncWarnPhotoBlobFailed(Object detail) {
    return '照片通道失败：$detail';
  }

  @override
  String syncWarnPhotoBlobDropped(Object n) {
    return '照片通道丢弃 $n 个校验不符的数据块';
  }

  @override
  String get healthTabMeds => '用药';

  @override
  String get medEmpty => '还没有用药计划';

  @override
  String get medAdd => '新增用药';

  @override
  String get medEdit => '编辑用药';

  @override
  String get medName => '药名';

  @override
  String get medDosage => '剂量（如 1 片 250mg）';

  @override
  String get medTimes => '每日时刻';

  @override
  String get medAddTime => '加时刻';

  @override
  String medStartPick(Object date) {
    return '起始 $date';
  }

  @override
  String get medEndPick => '结束日期（可空=长期）';

  @override
  String medEndsOn(Object date) {
    return '至 $date';
  }

  @override
  String get medEndClear => '清除结束日期';

  @override
  String get medOngoing => '长期';

  @override
  String get medRemind => '到点提醒';

  @override
  String get medRemindOn => '提醒开';

  @override
  String get healthTabExams => '检查';

  @override
  String get examEmpty => '还没有检查记录';

  @override
  String get examAdd => '新增检查';

  @override
  String get examEdit => '编辑检查';

  @override
  String examDatePick(Object date) {
    return '检查日期 $date';
  }

  @override
  String get examKind => '检查类型';

  @override
  String get examKindExam => '体检';

  @override
  String get examKindBlood => '血检';

  @override
  String get examKindImaging => '影像';

  @override
  String get examKindOther => '其他';

  @override
  String get examOrg => '检查机构';

  @override
  String get examItems => '项目与结果（每行一条，如：血常规 正常）';

  @override
  String get examConclusion => '结论/小结';

  @override
  String examPhotoN(Object n) {
    return '$n 张照片';
  }

  @override
  String exportRowsN(Object n) {
    return '$n 行';
  }

  @override
  String get photoImageFilter => '图片';

  @override
  String get photoSourceTakeCamera => '拍照';

  @override
  String get photoSourceFromGallery => '从相册选择';

  @override
  String get photoSourceTitle => '添加照片';

  @override
  String get kitTitle => '应急包';

  @override
  String get kitIntro =>
      '把重要数据预先打包托付给指定联系人：当你遇到意外、长期无法使用账号时，对方可以领取。对方请求后有等待期，期间你随时可否决，你的正常使用也会自动顺延可领取时间。内容加密上传，服务器无法解密。';

  @override
  String get kitWaitDays => '等待期';

  @override
  String get kitWaitDaysCustom => '自定义天数';

  @override
  String kitWaitDaysInvalid(Object min, Object max) {
    return '自定义等待期须为 $min-$max 天';
  }

  @override
  String kitMaterialBody(Object url, Object code) {
    return 'Abscondix应急包领取材料\n领取链接：$url\n领取码：$code\n打开链接输入领取码即可（等待期后）。';
  }

  @override
  String get kitWaitDaysHint => '联系人请求后需等待 N 天才能领取；期间你任何一次打开 App 都会自动顺延。';

  @override
  String get kitDaysUnit => '天';

  @override
  String get kitDomains => '装包范围';

  @override
  String get kitVaultPick => '保险库条目（默认不含；勾选后联系人将长期持有该凭据明文）';

  @override
  String get kitVaultEmpty => '保险库暂无条目';

  @override
  String get kitNote => '留言';

  @override
  String get kitNoteHint => '给联系人的交代事项（可选）';

  @override
  String get kitContacts => '联系人（1-3 位，各自独立档位）';

  @override
  String get kitAddContact => '添加联系人';

  @override
  String get kitClaimCode => '领取码';

  @override
  String get kitRegenerate => '重新生成';

  @override
  String get kitSave => '装包并保存';

  @override
  String get kitSavedTitle => '已装包——请立即交付领取材料';

  @override
  String get kitClaimMaterialHint =>
      '领取材料（领取链接+领取码）请带外交给联系人；打开链接输入领取码即可（等待期后）。领取码可在编辑联系人时重新生成，转交后请妥善保存。';

  @override
  String get kitSlotLabel => '槽位';

  @override
  String get kitMaterialCopied => '已交付，关闭';

  @override
  String get kitErrNoContact => '请至少添加一位联系人';

  @override
  String get kitErrNoContent => '请至少选择一个装包范围或保险库条目';

  @override
  String get kitStatusTitle => '应急包状态';

  @override
  String get kitBlobSize => '包大小';

  @override
  String get kitUpdatedAt => '更新于';

  @override
  String get kitRequests => '访问请求';

  @override
  String get kitNoRequests => '暂无进行中的请求';

  @override
  String get kitRequestedAt => '请求于';

  @override
  String get kitReadyAt => '将于';

  @override
  String get kitVeto => '否决';

  @override
  String get kitVetoDone => '已否决该请求';

  @override
  String get kitVetoFail => '否决失败，请重试';

  @override
  String get kitClaimMaterialTitle => '领取材料';

  @override
  String get kitMaterialsLocked => '保险库未解锁，无法查看领取材料';

  @override
  String get kitLoadFail => '应急包数据加载失败（网络或服务器不可用）';

  @override
  String get kitRepack => '重新装包';

  @override
  String get kitDelete => '删除应急包';

  @override
  String get kitConfirmDelete => '删除后联系人将无法领取（已领取的内容无法撤回）。确定删除？';

  @override
  String get kitDeleted => '已删除应急包';

  @override
  String get kitDeleteFail => '删除失败，请重试';

  @override
  String get kitShareButton => '转发 / 保存图片';

  @override
  String get kitCopyButton => '复制文本';

  @override
  String get kitCopiedDone => '领取材料已复制';

  @override
  String get kitShareUnsupported => '此平台不支持系统分享——请用「复制文本」';

  @override
  String get kitContentTitle => '包内容';

  @override
  String get kitRowsUnit => '行';

  @override
  String get kitVaultPickShort => '保险库';

  @override
  String get kitFilesSection => '随包文件（所有应急包共用）';

  @override
  String get kitFilesEmpty => '遗嘱扫描件、合同等任意文件可随包交付——文件加密存储，领取人解包后在 files/ 内获得原件';

  @override
  String get kitFilesAdd => '添加文件';

  @override
  String get kitContentHint => '以上为当前库实时统计；数据变化后自动重打包同步进包（改名/增删/加照片均触发）。';

  @override
  String get kitAddNew => '新增应急包';

  @override
  String get visitEmptyLight => '暂无就诊记录（检查记录在下方）';

  @override
  String get kitEmptyHint => '还没有应急包——点右下角 + 创建你的第一份';

  @override
  String get kitLimitHint => '已达应急包数量上限';

  @override
  String get kitContactsUnit => '位联系人';

  @override
  String kitPendingN(Object n, Object date) {
    return '$n 个进行中的请求（最早可领 $date）';
  }

  @override
  String get kitConfigure => '配置应急包';

  @override
  String get kitEdit => '编辑配置';

  @override
  String get kitRepacked => '已重新装包';

  @override
  String get kitUnlockToView => '解锁查看';

  @override
  String get kitUnlockPassphraseLabel => '主口令';

  @override
  String get kitUnlocked => '已解锁';

  @override
  String get kitUnlockFail => '口令不正确或解锁失败';

  @override
  String get kitClaimedOn => '已领取';

  @override
  String get kitVetoedOn => '已被否决';

  @override
  String get receiptScanTooltip => '扫描收据自动记账';

  @override
  String get receiptScanBtn => '扫收据';

  @override
  String get regNickLabel => '昵称';

  @override
  String get regAvatarLabel => '头像';

  @override
  String get accProfileEntry => '昵称与头像';

  @override
  String get accProfileRefreshServer => '从服务器刷新资料';

  @override
  String get accProfileRefreshConfirm =>
      '将只删除本机资料缓存，并从服务器重新拉取昵称/头像；不影响账目、物品等其他数据。确定？';

  @override
  String get accProfileRefreshDone => '已从服务器刷新资料';

  @override
  String get accProfileRefreshMissing => '服务器没有可用资料，请先在其他设备保存昵称/头像';

  @override
  String get accProfileSaved => '资料已更新';

  @override
  String get accProfileNeedName => '昵称不能为空';

  @override
  String get layoutEditEntry => '编辑布局';

  @override
  String get avatarNotImage => '所选文件不是有效图片，请重选';

  @override
  String get storageUsageTitle => '存储用量（本机 / 云端）';

  @override
  String get storageLabelRecords => '密文记录';

  @override
  String get storageLabelFiles => '文件';

  @override
  String get storageLabelBackup => '备份';

  @override
  String get storageLabelSpace => '占用空间';

  @override
  String get storagePieTitle => '云端空间构成';

  @override
  String get storageCountHint => '计数含回收站待清行；云端为账号级（多设备合计）';

  @override
  String get noteTitle => '速记';

  @override
  String get noteFieldTitle => '标题（可选）';

  @override
  String get noteFieldContent => '内容';

  @override
  String get noteEmpty => '暂无速记——点右下角 + 写一条';

  @override
  String get dataAddMedia => '照片 / 视频 / 录音 / 文件';

  @override
  String get dataAddVault => '密码 / 证件 / 银行卡等';

  @override
  String get dataAddPlace => '地点';

  @override
  String get dataCatPhoto => '照片';

  @override
  String get dataCatVideo => '视频';

  @override
  String get dataCatAudio => '录音';

  @override
  String get dataCatFile => '文件';

  @override
  String get dataCatPlace => '地点';

  @override
  String get dataCatAdd => '添加';

  @override
  String get dataCatOrderEdit => '资料分类顺序';

  @override
  String get vaultBoxEmpty => '保险箱是空的——从各格挑选条目挪入，想加锁的都在这';

  @override
  String get vaultBoxMoveOut => '移出保险箱';

  @override
  String get vaultBoxPickTitle => '挑选条目挪入保险箱';

  @override
  String get dataEmptyTitle => '资料库还是空的';

  @override
  String get dataEmptyHint => '照片、密码、证件、银行卡、地点、速记……各类资料都存这里；想加锁保护的，挪进保险箱。';

  @override
  String get singleTabTitle => '应用已在其他标签页打开';

  @override
  String get singleTabBody =>
      '为保护数据安全，同一浏览器只支持一个标签页。请回到已打开的标签页继续使用；关闭它后刷新本页即可在此打开。';

  @override
  String get storageTotalUsed => '总用量';

  @override
  String get storageUnlimited => '不限';

  @override
  String get storageCloudUnavailable => '云端用量需登录账号（旧服务器暂不支持）';

  @override
  String get receiptScanEmpty => '未识别到收据文字';

  @override
  String get receiptScanNoAmount => '未识别到金额，请手动填写';

  @override
  String get bellStyleTitle => '铃声音色';

  @override
  String get bellStyleMarimba => '马林巴（默认）';

  @override
  String get bellStyleAlarm => '渐强闹钟';

  @override
  String get bellStyleAscending => '明快上行';

  @override
  String get bellStyleBouncy => '欢快跳音';

  @override
  String get bellStyleDuet => '马林巴对答';

  @override
  String get bellStyleLullaby => '卡林巴温柔';

  @override
  String get ocrTurnToText => '转文字';

  @override
  String get ocrResultTitle => '识别结果';

  @override
  String get ocrWriteIn => '写入记录';

  @override
  String get ocrCopy => '复制';

  @override
  String get ocrEmpty => '未识别到文字';

  @override
  String get ocrFailed => '识别失败，重试或手动输入';

  @override
  String get ocrNotSupported => '当前设备不支持文字识别';

  @override
  String get ocrFbLink => '识别不准？反馈改进';

  @override
  String get ocrFbDialogTitle => '反馈改进识别';

  @override
  String get ocrFbDialogBody =>
      '反馈邮件将由官方客服读取，附件单据照片仅用于改进识别算法，不作其他用途。发送前你可以在邮件客户端中查看或删除附件。识别内容不会自动上传——只有你主动发送的邮件才会离开设备。';

  @override
  String get ocrFbGo => '继续反馈';

  @override
  String get ocrFbMailSubject => '[OCR] 识别质量反馈';

  @override
  String ocrFbMailBody(Object platform, Object version) {
    return '请描述识别问题（单据类型、识别错了什么）：\n\n\n请附上原单据照片（在邮件中添加附件）——仅用于改进识别算法。\n\n——\nApp 版本：$version\n平台：$platform';
  }

  @override
  String get groupSectionTitle => '家庭共享';

  @override
  String get groupPageTitle => '家庭共享';

  @override
  String get groupEmpty => '还没有家庭组';

  @override
  String get groupCreate => '创建家庭组';

  @override
  String get groupCreateHint => '组名（如：我们的家）';

  @override
  String get groupJoin => '加入家庭组';

  @override
  String get groupJoinHint => '输入邀请码';

  @override
  String get groupRoleReadwrite => '可读写';

  @override
  String get groupRoleReadonly => '只读';

  @override
  String get groupMembersTitle => '成员';

  @override
  String get groupInvite => '邀请成员';

  @override
  String get groupInviteTitle => '邀请成员';

  @override
  String get groupInviteHint => '把邀请码或二维码发给家人。一次性，默认 7 天有效。';

  @override
  String get groupInviteRoleLabel => '新成员权限';

  @override
  String get groupCopyCode => '复制邀请码';

  @override
  String get groupCopied => '已复制';

  @override
  String get groupCreated => '已创建家庭组';

  @override
  String get groupJoined => '已加入家庭组';

  @override
  String get groupLeave => '退出家庭组';

  @override
  String get groupLeaveConfirm => '退出后将无法看到该组的共享数据。';

  @override
  String get groupDissolve => '解散家庭组';

  @override
  String get groupDissolveConfirm => '解散后所有成员将失去该组的共享访问，且不可恢复。';

  @override
  String get groupRemoveMember => '移除成员';

  @override
  String get groupRemoveConfirm => '移除后该成员将无法再看到共享数据。';

  @override
  String get groupMakeReadwrite => '设为可读写';

  @override
  String get groupMakeReadonly => '设为只读';

  @override
  String get groupMeSuffix => '（我）';

  @override
  String get groupOwnerBadge => '创建者';

  @override
  String get bookShare => '共享到家庭组';

  @override
  String get bookSharedTooltip => '家庭共享中';

  @override
  String get ledgerPickBook => '选择账本';

  @override
  String get ledgerMyBooks => '我的账本';

  @override
  String get ledgerFamilyBooks => '家庭账本';

  @override
  String get groupInvitesManage => '邀请管理';

  @override
  String get groupInviteRevoke => '吊销';

  @override
  String get groupInviteRevokeConfirm => '吊销后该邀请码立即失效。';

  @override
  String get groupInviteNone => '没有有效邀请';

  @override
  String groupInviteUsed(Object used, Object max) {
    return '已用 $used/$max';
  }

  @override
  String get groupRotating => '正在轮换共享密钥…';

  @override
  String get groupRotatedDone => '已轮换共享密钥';

  @override
  String groupRotateFailed(Object error) {
    return '密钥轮换失败：$error';
  }

  @override
  String get groupShareScope => '共享范围';

  @override
  String get shareTreeEmpty => '暂无内容';

  @override
  String get shareRowInheritedTooltip => '由上级共享范围（域/分类）覆盖——先取消上级才能调整单条';

  @override
  String get shareTreeRecentLimit => '仅显示最近 50 条，更早内容请先在对应页面查看';

  @override
  String get groupJoinOpenTitle => '允许新成员加入';

  @override
  String get groupJoinOpenSub => '关闭后所有邀请码暂停兑换，已加入成员不受影响';

  @override
  String get inviteStatusActive => '有效';

  @override
  String get inviteStatusUsed => '已用完';

  @override
  String get inviteStatusExpired => '已过期';

  @override
  String get inviteStatusRevoked => '已吊销';

  @override
  String get groupRoleReadwriteSub => '可记账、编辑并共享自己的内容';

  @override
  String get groupRoleReadonlySub => '仅查看共享内容';

  @override
  String get groupScanJoin => '扫码加入';

  @override
  String get inviteShowQr => '显示二维码';

  @override
  String get groupMembersLoadError => '成员加载失败——若你已被移出该组，本地旧数据仅作参考（可在数据管理清空）';

  @override
  String get regModeInvite => '邀请码';

  @override
  String get regEmail => '邮箱';

  @override
  String get regSendCode => '发送验证码';

  @override
  String get regModeOpen => '开放注册';

  @override
  String get regVCodeLabel => '邮箱验证码';

  @override
  String get regOpenModeHint =>
      '验证码已发送。请在注册页填入收到的验证码；注册失败会显示服务器返回的原因（如窗口未开/名额已满）。';

  @override
  String get accRegisterBody =>
      '三步：服务器地址 + 邀请码（管理员生成的一次性开户码）+ 设置主口令。成功后自动配置同步并启用加密，一步到底。';

  @override
  String get regSubmit => '注册';

  @override
  String get regDoneTitle => '注册成功，已自动配置同步';

  @override
  String regDoneUser(Object id) {
    return '用户 ID：$id';
  }

  @override
  String get regDoneNext => '令牌已自动保存（无需手动复制）。加密已自动启用、首次同步已完成——无需其他操作。';

  @override
  String get regDoneNextV2 =>
      '口令已设置、加密已启用、首次同步已完成。\n\n如需在其他设备登录本账号，请在「我的设备」中生成配对码。';

  @override
  String get regSwitchTitle => '切换账号？本机还有旧账号的数据';

  @override
  String get regSwitchBody =>
      '本机保存着当前账号的数据与加密信息。直接切换到新账号，下次同步会把旧数据推给新账号。建议「清空本机并切换」：清掉本机数据（服务器旧账号数据不受影响），然后用新账号重新设置主口令、首次同步。';

  @override
  String get regSwitchWipe => '清空本机并切换';

  @override
  String get accRegister => '注册新账号';

  @override
  String get accCodeHint => '由管理员在管理控制台生成的一次性邀请码，用于创建新账号（用完即废）';

  @override
  String get accNewPassHint => '至少 8 位；用于加密你的数据，遗忘可用恢复码重置';

  @override
  String get accFieldUrl => '服务器地址';

  @override
  String get accFieldInviteCode => '邀请码';

  @override
  String get accFieldToken => '账号令牌';

  @override
  String get accFieldMasterPass => '主口令';

  @override
  String get accScanLogin => '扫码登录';

  @override
  String get accPairGenerate => '在 Web 登录（配对码）';

  @override
  String get accPairLoginWeb => '配对码登录';

  @override
  String get accPairCodeLogin => '配对码登录';

  @override
  String get accPairCodeLabel => '配对码';

  @override
  String get accPairCodeHint => '在已登录的手机上生成 8 位配对码，10 分钟内有效，仅可使用一次。';

  @override
  String get accPairLoginBody =>
      '输入手机生成的配对码和主口令；配对码只换取登录令牌，数据仍需主口令解锁。本机旧账号数据将被清空（服务器不受影响），随后恢复新账号。';

  @override
  String get accPairCodeTitle => 'Web 配对码';

  @override
  String accPairCodeExpires(Object time) {
    return '有效至 $time';
  }

  @override
  String get accPairCodeCopy => '复制';

  @override
  String get accPairCodeCopied => '配对码已复制';

  @override
  String get accPairCodeRefresh => '刷新配对码';

  @override
  String get accPairCodeInvalid => '配对码无效，请重新生成';

  @override
  String get accPairCodeExpired => '配对码已过期，请刷新后重试';

  @override
  String get accPairLocked => '尝试次数过多，请 15 分钟后再试';

  @override
  String get accNeedFields => '请完整填写（口令至少 8 位）';

  @override
  String get accLoginTitle => '登录';

  @override
  String get accLoginNeedFields => '请填写完整';

  @override
  String get accLoginBody => '输入主口令完成登录（扫码已自动获取凭据）';

  @override
  String accResendIn(Object s) {
    return '$s秒后可重发';
  }

  @override
  String accCodeSent(Object delivery) {
    return '配对码已发送（$delivery）';
  }

  @override
  String get accSwitch => '更换账号';

  @override
  String get devicesPairCodeExpires => '有效期至';

  @override
  String get accAddDevice => '添加新设备';

  @override
  String get devicesTitle => '我的设备';

  @override
  String get devicesEmpty => '暂无配对设备（本机尚未通过配对码登录，或服务器版本过旧）';

  @override
  String devicesLoadFail(Object e) {
    return '加载失败：$e';
  }

  @override
  String get devicesUnsupported => '服务端版本过旧，不支持设备管理';

  @override
  String get deviceCurrent => '当前设备';

  @override
  String deviceLastUsed(Object t) {
    return '最后活跃：$t';
  }

  @override
  String get deviceRevoke => '吊销';

  @override
  String get deviceRevokeTitle => '吊销设备会话';

  @override
  String get deviceRevokeBody =>
      '吊销后该设备同步立即停止；该设备下次联网同步时会自动清空全部本地数据（含照片与密钥，不可恢复）。设备需联网后才会执行清空。';

  @override
  String get deviceRevokeCurrentBody =>
      '这是当前设备！吊销后本机同步立即停止，并在下次联网时自动清空本机全部数据（含照片与密钥，不可恢复）。请确认本地已无需要保留的数据。';

  @override
  String get deviceRevoked => '设备已吊销';

  @override
  String get deviceRevokeCurrentDone => '当前设备已吊销，本地数据将在下次联网时清空——请重新配对以恢复使用';

  @override
  String get syncLocked => '已锁定——输入主口令解锁后自动同步';

  @override
  String get syncSessionRevoked => '本设备已被远程吊销——本地数据已清空，请重新配对或登录';

  @override
  String get accRecoverTitle => '找回同步令牌';

  @override
  String get accRecoverBody => '通过绑定邮箱获取配对码，输入配对码和主口令登录（旧令牌将失效；数据需主口令解锁，不受影响）';

  @override
  String get accRecoverSendCode => '发送配对码';

  @override
  String get accRecoverCodeHint => '请查收绑定邮箱的 6 位验证码';

  @override
  String get accRecoverCodeSent => '验证码已发送（若该邮箱绑定过账号）';

  @override
  String get accRecoverSubmit => '验证并重发令牌';

  @override
  String get accRecoverDone => '新令牌已生成——请在下一步补主口令完成重配';

  @override
  String get accEmailLoginWrongPass => '口令不正确，请重试';

  @override
  String get accEmailLoginTitle => '通过邮箱登录';

  @override
  String get accEmailLoginSend => '发送配对码';

  @override
  String get accEmailLoginBody => '输入绑定邮箱，服务器将发送配对码（10 分钟内有效）';

  @override
  String get accEmailLoginCodeSent => '配对码已发送到邮箱，请查收';

  @override
  String get accEmailLoginCodeHint => '邮箱中收到的配对码（10 分钟内有效）';

  @override
  String get accEmailLoginStep2Body => '输入邮箱中收到的配对码和主口令';

  @override
  String get accLoginDone => '登录成功';

  @override
  String get accRecoverEntry => '找回令牌';

  @override
  String get accSwitchBody =>
      '本机当前账号的数据将被清空（服务器不受影响），然后配置新账号、用其主口令恢复加密并同步拉回数据。';

  @override
  String get accSwitchTokenHint => '该账号的登录凭据（自动保存，无需手动输入）';

  @override
  String get accSwitchPassHint => '该账号设置时用的主口令';

  @override
  String get accSwitchDone => '已切换账号并恢复加密';

  @override
  String get accDelete => '注销账号';

  @override
  String get accDeletePassHint => '输入当前账号的主口令以验证身份';

  @override
  String get accDeleteWrongPass => '主口令不正确';

  @override
  String get accDeleteWarning =>
      '注销后：①服务器上本账号的所有数据（同步数据/照片/备份/共享组）将被永久删除；②已购买的账号权益（档位/有效期等）一并清零且不可恢复；③本机数据与配置同时清空。确定注销？';

  @override
  String get accDeleteNoConfig => '本机未配置账号，无法注销';

  @override
  String get accDeleteDone => '账号已注销，本机已恢复初始状态';

  @override
  String get accLock => '锁定';

  @override
  String get accSignOutDone => '已退出登录：本机数据已清除';

  @override
  String get wipeLocalConfirmNew =>
      '将清空本机全部数据与配置（记账/物品/健康/审计+服务器地址、令牌、口令），回到刚安装状态。服务器数据不受影响。确定恢复出厂？';

  @override
  String get gateSwitchRecover => '用账号令牌恢复（更换账号）';

  @override
  String get gateSwitchRecoverHint => '持有账号令牌与主口令？直接从服务器恢复本机数据（无需重置）。';

  @override
  String get gateNoRecoveryHint => '本机没有可解密的加密信息（本地与服务器均缺失），输口令无法解锁。';

  @override
  String get gateResetTitle => '重置本机';

  @override
  String get gateResetBody => '清除本机全部数据与配置，恢复到刚安装状态（服务器数据不受影响）。这是当前唯一出路。确定重置？';

  @override
  String get subCloudBackup => '云备份';

  @override
  String get accBadToken => 'Token 无效或服务器不可达，请核对服务器地址与该账号的 Token';

  @override
  String get accAdminTokenRejected =>
      '这是管理员 Token（SYNC_TOKEN），不能作为账号登录——请使用用户 token（控制台建号/注册时下发）';

  @override
  String get quickCaptureTxn => '记一笔';

  @override
  String get quickCaptureItem => '加物品';

  @override
  String get quickCaptureVault => '加保险库条目';

  @override
  String get placeFavAdd => '新增地点';

  @override
  String get clNew => '新建清单';

  @override
  String get shareTreeOwnerScoped => '已由组主共享';

  @override
  String get quickCaptureSchedule => '建日程';

  @override
  String get quickCaptureHealthVisit => '就诊记录';

  @override
  String get quickCaptureHealthMetric => '体检指标';

  @override
  String get quickCaptureHealthMed => '用药计划';

  @override
  String get quickCaptureHealthExam => '检查记录';

  @override
  String get segBasic => '基础信息';

  @override
  String get segDetail => '详细信息';

  @override
  String get segExtra => '补充信息';

  @override
  String get segLink => '关联与提醒';

  @override
  String get emptyTasksHint => '有了第一条记录，这张任务卡会自动消失';

  @override
  String get importBillTask => '导入账单';

  @override
  String get accStatusTitle => '账号状态';

  @override
  String get accAccountManage => '账号管理';

  @override
  String get errAccNameEmpty => '账户名不能为空';

  @override
  String get errAccKindUnknown => '未知账户类型';

  @override
  String get errAccCurrencyUnknown => '未知币种（常用集）';

  @override
  String get errAccNotFound => '账户不存在或已删除';

  @override
  String get errAccTransferSame => '转出转入不能是同一账户';

  @override
  String get errAccAmountPositive => '金额必须为正';

  @override
  String get errAccToAmountPositive => '到账金额必须为正';

  @override
  String get errTxnKindInvalid => '必须为 expense|income';

  @override
  String get errTxnAmountPositiveInt => '金额必须为正整数（分）';

  @override
  String get errTxnRefMissing => '账本/分类不能为空';

  @override
  String get errBookNameEmpty => '账本名不能为空';

  @override
  String get errCatNameEmpty => '分类名不能为空';

  @override
  String get errCatKindInvalid => '分类类型必须为 expense|income';

  @override
  String get errShareConflictAncestor =>
      '该内容已由上级共享范围（域/分类）覆盖——请先在共享范围树取消上级，再调整单条';

  @override
  String get errHibpKeyInvalid => 'HIBP API key 无效（检查订阅与 key）';

  @override
  String get errHibpRateLimited => 'HIBP 限流，稍后再试';

  @override
  String errHibpQueryFailed(Object status) {
    return '泄露查询失败（HTTP $status）';
  }

  @override
  String errHibpPasswordCheckFailed(Object status) {
    return '密码检查失败（HTTP $status）';
  }

  @override
  String get errHibpEmailInvalid => '邮箱格式不正确';

  @override
  String errKitContactsRange(Object max) {
    return '联系人须为 1-$max 个';
  }

  @override
  String get errKitSlotDuplicate => '联系人槽位重复，请调整后重试';

  @override
  String get errKitConfigUnavailable => '本地配置不可用（保险库未解锁或未配置）';

  @override
  String get errFcDirectionUnknown => '方向必须为支出|收入';

  @override
  String get errFcAmountPositive => '金额必须为正整数（分）';

  @override
  String get errFcDateFormat => '日期须为 yyyy-MM-dd';

  @override
  String get errFcRepeatUnknown => '未知重复';

  @override
  String get errFcUntilFormat => '重复截止须为 yyyy-MM-dd';

  @override
  String get errFcUntilBeforeDate => '重复截止不能早于预期日期';

  @override
  String get errFcCertaintyUnknown => '未知确定性档位';

  @override
  String get trashDomainForecast => '预算';

  @override
  String get ledgerSegBudget => '预算';

  @override
  String get quickCaptureForecast => '加预期';

  @override
  String get fcHint => '预期仅为计划参考，实际收支可能有所出入；到期后不会自动记入明细。';

  @override
  String get fcPeriodTitle => '本期预期';

  @override
  String get fcExpectedNet => '预期净流';

  @override
  String get fcProjectionTitle => '余额推演';

  @override
  String get fcScenarioConservative => '保守';

  @override
  String get fcScenarioNeutral => '中性';

  @override
  String get fcScenarioOptimistic => '乐观';

  @override
  String fcLowestAt(Object date, Object amount) {
    return '最低点 $date · $amount';
  }

  @override
  String fcShortfall(Object date, Object amount) {
    return '预计 $date 出现缺口 $amount——刚性支出可能击穿余额，请提前安排';
  }

  @override
  String fcHorizonDays(Object n) {
    return '未来 $n 天';
  }

  @override
  String get fcGroupExpired => '已过期';

  @override
  String fcGroupSoonDays(Object n) {
    return '$n 天内';
  }

  @override
  String get fcGroupPeriod => '本期间';

  @override
  String get fcGroupLater => '更远';

  @override
  String get fcCertaintyCommitted => '已确定';

  @override
  String get fcCertaintyLikely => '大概率';

  @override
  String get fcCertaintyPossible => '不确定';

  @override
  String get fcRepeatNone => '不重复';

  @override
  String get fcRepeatWeekly => '每周';

  @override
  String get fcRepeatMonthly => '每月';

  @override
  String get fcRepeatQuarterly => '每季';

  @override
  String get fcRepeatYearly => '每年';

  @override
  String get fcFormNew => '新增预期';

  @override
  String get fcFormEdit => '编辑预期';

  @override
  String get fcFieldAmount => '金额（元）';

  @override
  String get fcFieldCategory => '分类';

  @override
  String get fcCategoryUnset => '未分类';

  @override
  String get fcFieldExpectedDate => '预期日期';

  @override
  String get fcFieldRepeat => '重复';

  @override
  String get fcFieldRepeatUntil => '重复至';

  @override
  String get fcRepeatUntilUnset => '无期限';

  @override
  String get fcFieldCertainty => '确定性';

  @override
  String get fcFieldAccount => '账户';

  @override
  String get fcAccountUnset => '未指定';

  @override
  String get fcFieldNote => '备注';

  @override
  String get fcAmountInvalid => '金额必须为正数';

  @override
  String get fcFixedHint => '固定支出通常按月发生，建议设为每月重复';

  @override
  String get fcDeleteTitle => '删除预期';

  @override
  String get fcDeleteConfirm => '删除后进入回收站，可随时恢复。';

  @override
  String get fcDetailTitle => '预期详情';

  @override
  String get fcNextOccurrence => '下一期';

  @override
  String get fcRecordNow => '记一笔';

  @override
  String get fcRecordHint => '按此预期预填记账表单，确认后才会入账。';

  @override
  String get fcEmpty => '还没有预期收支。点 + 添加房租、工资或奖金等预期。';

  @override
  String get fcPurge => '清理已过期';

  @override
  String fcPurgeDone(Object n) {
    return '已清理 $n 条';
  }

  @override
  String get fcPurgeNone => '没有已过期的预期';

  @override
  String get fcExpiredTag => '已过期（未落账）';

  @override
  String get errVisitDateFormat => '就诊日期须为 yyyy-MM-dd';

  @override
  String get errVisitFollowupDateFormat => '复诊日期须为 yyyy-MM-dd';

  @override
  String get errMetricDateFormat => '测量日期须为 yyyy-MM-dd';

  @override
  String get errMetricTypeEmpty => '指标类型不能为空';

  @override
  String get errMetricValueEmpty => '数值不能为空';

  @override
  String errMedTimesCount(Object max) {
    return '每日时刻须 1~$max 个';
  }

  @override
  String get errMedTimeFormat => '时刻须为 HH:mm';

  @override
  String get errMedStartDateFormat => '起始日期须为 yyyy-MM-dd';

  @override
  String get errMedEndDateFormat => '结束日期须为 yyyy-MM-dd';

  @override
  String get errMedEndBeforeStart => '结束日期不能早于起始日期';

  @override
  String get errExamDateFormat => '检查日期须为 yyyy-MM-dd';

  @override
  String get errExamKindEmpty => '检查种类不能为空';

  @override
  String get errItemKindEmpty => '种类不能为空';

  @override
  String get errItemRefEmpty => '物品不能为空';

  @override
  String get errItemNameEmpty => '物品名不能为空';

  @override
  String get errItemCategoryEmpty => '分类不能为空';

  @override
  String get errItemQuantityMin => '数量必须 ≥ 1';

  @override
  String get errItemReturnDaysMin => '退货/试用期天数必须 ≥ 1';

  @override
  String get errItemStatusEmpty => '状态不能为空';

  @override
  String get errItemNotFound => '物品不存在或已删除';

  @override
  String get errEventTypeEmpty => '事件类型不能为空';

  @override
  String get errEventDateFormat => '日期须为 yyyy-MM-dd';

  @override
  String get errEventReturnDateFormat => '约定归还日须为 yyyy-MM-dd';

  @override
  String get errIcatNameEmpty => '分类名不能为空';

  @override
  String get errIcatKindEmpty => '种类不能为空';

  @override
  String get errSchTitleEmpty => '标题不能为空';

  @override
  String get errSchDateFormat => '日期须为 yyyy-MM-dd';

  @override
  String get errSchTimeFormat => '时间须为 HH:mm';

  @override
  String get errSchKindUnknown => '未知类型';

  @override
  String get errSchRepeatUnknown => '未知重复';

  @override
  String get errVltSiteEmpty => '名称不能为空';

  @override
  String get errVltUserEmpty => '账号不能为空';

  @override
  String get errVltSecretEmpty => '密钥/号码不能为空';

  @override
  String get errVltTypeUnknown => '未知条目类型';

  @override
  String get errVltTotpBase32 => 'TOTP 密钥须为 Base32 格式';

  @override
  String get errMkPassSet => '主口令已设置（改口令请用「修改口令」）';

  @override
  String get errMkPassUnset => '尚未设置主口令';

  @override
  String get errMkUnavailable => '密钥不可用，请恢复密钥';

  @override
  String get errGkInviteBad => '邀请码不正确或信封已损坏';

  @override
  String get errGkEnvelopeBad => '组信封解包失败（本机密钥不匹配或非收件人）';

  @override
  String get errGkContentBad => '组信封内容不合法';

  @override
  String get errCbKeyUnavailable => '密钥不可用（需口令恢复密钥后再试）';

  @override
  String get errCbFormatBad => '备份内容格式不符';

  @override
  String get errNetUnreachable =>
      '无法连接服务器。请检查网络连接与服务器地址；若刚安装本应用后仍失败，请到系统设置中允许本应用访问网络（无线数据/本地网络）后重试。';

  @override
  String get errMedNameEmpty => '药品名不能为空';

  @override
  String get errMemberNameEmpty => '成员名不能为空';

  @override
  String get errGkPhotoFekFail => '照片密钥解包失败（本机密钥不匹配）——请先恢复密钥再共享该内容';

  @override
  String get errSyncNotConfigured => '请先配置服务器地址与 Token';

  @override
  String get errE2eeAlreadyEnabled =>
      '服务器已启用过 E2EE——直接点「输入主口令解锁」输入原口令即可，重新启用会生成新密钥导致旧数据无法解密';

  @override
  String get errE2eeLocalDataNoEnvelope =>
      '本机存在旧密钥加密的数据，而服务器上没有对应的密钥信封：重新启用会让这些数据永久无法解密。请先连接原服务器恢复密钥（更换账号并输入原主口令），或确认放弃后「清空本机数据」';

  @override
  String get errE2eeOtherDeviceEnabled =>
      '另一台设备已先启用 E2EE。请点「输入主口令解锁」并用原主口令恢复，重新启用会导致旧数据无法解密';

  @override
  String get errE2eeEnvelopeMissing => '服务器上没有密钥信封（先在原设备启用）';

  @override
  String get errE2eeEnvelopeIncomplete => '服务器密钥信封不完整（缺 wrapped_dek）';

  @override
  String get errE2eeRecoveryUnsupported => '服务器版本不支持恢复码，请先升级 server';

  @override
  String get errE2eeRecoveryEnvelopeMissing => '服务器上没有恢复码信封（先在原设备生成恢复码）';

  @override
  String get errE2eeRecoveryEnvelopeIncomplete => '服务器恢复码信封不完整（缺 wrapped_dek）';

  @override
  String get errE2eeNoLocalRecoveryEnvelope => '本机没有恢复码信封';

  @override
  String get errE2eeKeyMismatchServer =>
      '本机密钥与服务器信封不一致，且该口令无法解开服务器信封。本机旧钥匙已停用；请用服务器当前主口令解锁或走恢复码';

  @override
  String get errE2eePassWrong =>
      '口令不正确（已同时尝试服务器信封）。若最近在其他设备改过口令，请输入最新口令；仍失败请检查网络后重试';

  @override
  String get errE2eeLockedHint => '已锁定，输入主口令解锁后自动同步';

  @override
  String get errE2eeDecryptMismatch =>
      '解密失败：本机密钥与服务器密文不匹配——若在新设备/重装后，请用「输入主口令解锁」恢复密钥';

  @override
  String get errGroupKeyEnvelopeMissing => '本机缺少该组密钥信封，请用邀请码重新加入';

  @override
  String errGroupMemberKeysMissing(String count) {
    return '成员身份公钥缺失（$count 人），轮换中止';
  }

  @override
  String get errGroupMemberKeysUnavailable => '无法获取成员身份公钥，暂不能轮换';

  @override
  String get errGroupInviteEnvelopeMissing => '邀请缺少密钥信封';

  @override
  String get errGroupKeyNotReady => '已加入组，但组密钥未就绪';

  @override
  String get errGroupKeyUnavailable => '组密钥不可用，请重新进入该组';

  @override
  String get errSubCategoryCreateFailed => '分类创建失败';

  @override
  String get errGkInviteNoEnvelope => '邀请缺少密钥信封，请联系组主重新生成邀请码';

  @override
  String get errGkJoinKeysPending => '已加入组，但组密钥未就绪：请重试同步，或联系组主轮换后重新邀请';

  @override
  String get errGkRotateMembersMissing => '有成员身份公钥缺失，轮换已中止：请其先完成密钥初始化';

  @override
  String get forgetTitle => '健忘速记';

  @override
  String get forgetLocalOnly => '仅本机';

  @override
  String get forgetHint => '写一句，到期自动焚…';

  @override
  String get forgetAdd => '记下（默认有效期）';

  @override
  String get forgetOptions => '速记选项';

  @override
  String get forgetDirectionLabel => '方向';

  @override
  String get forgetDirNone => '无';

  @override
  String get forgetDirOut => '借出';

  @override
  String get forgetDirIn => '借入';

  @override
  String get forgetAmountLabel => '金额（可选）';

  @override
  String get forgetAmountInvalid => '金额格式不对';

  @override
  String get forgetNeedContent => '写点什么再保存';

  @override
  String get forgetSave => '保存';

  @override
  String get forgetTtlLabel => '有效期';

  @override
  String forgetTtlDays(Object days) {
    return '$days 天';
  }

  @override
  String get forgetTtlCustom => '自定义';

  @override
  String forgetTtlCustomLabel(Object max) {
    return '天数（1-$max）';
  }

  @override
  String forgetTtlInvalid(Object max) {
    return '天数需在 1-$max 之间';
  }

  @override
  String get forgetSaveOptions => '保存选项';

  @override
  String get forgetEmpty => '暂无速记——写一句，到期自动焚毁';

  @override
  String get forgetBurnToday => '今天焚';

  @override
  String get forgetBurnTomorrow => '明天焚';

  @override
  String forgetBurnInDays(Object days) {
    return '剩 $days 天';
  }

  @override
  String get forgetBurnNow => '焚毁中';

  @override
  String get forgetSettleTooltip => '了结（立即焚）';

  @override
  String get forgetBurned => '已焚毁';

  @override
  String forgetAdded(Object days) {
    return '已记下，$days 天后焚';
  }

  @override
  String get vltTypePasskey => '通行密钥';

  @override
  String get vltSitePasskey => '网站或服务';

  @override
  String get vltFieldRecovery => '恢复代码（可选）';

  @override
  String get vltAuthenticator => '密钥存于';

  @override
  String get vltAuthIcloud => 'iCloud 钥匙串';

  @override
  String get vltAuthBrowser => '浏览器或手机';

  @override
  String get vltAuthHardware => '硬件安全钥匙';

  @override
  String get vltAuthManager => '密码管理器';

  @override
  String get vltAuthOther => '其他';

  @override
  String get accE2eeIgnoreBtn => '忽略旧数据（不再提示）';

  @override
  String get placeKindName => '地点';

  @override
  String get placeAddAction => '添加地点';

  @override
  String get placeEmpty => '暂无收藏地点——饭馆、秘密去处、常去的地方，收藏起来';

  @override
  String get placeGroupUngrouped => '未分组';

  @override
  String get placeFormAdd => '添加地点';

  @override
  String get placeFormEdit => '编辑地点';

  @override
  String get placeFieldName => '地点名称';

  @override
  String get placeFieldNote => '备注（可选）';

  @override
  String get placeFieldGroup => '分组（可选）';

  @override
  String get placeAdded => '已收藏';

  @override
  String get placeUpdated => '已更新';

  @override
  String get placeDeleted => '已删除';

  @override
  String placeDeleteConfirm(Object name) {
    return '删除收藏「$name」？';
  }

  @override
  String get placeDeleteImpact => '仅删除这条收藏，不影响其他数据。';

  @override
  String get clPageTitle => '事务清单';

  @override
  String get clCreate => '新建清单';

  @override
  String get clPresetSection => '预置清单';

  @override
  String get clMySection => '我的清单';

  @override
  String get clMyEmpty => '还没有自建清单——旅行准备、项目核查…点右下角新建';

  @override
  String clSubtitle(Object n) {
    return '$n 项';
  }

  @override
  String clSubtitleRich(Object n) {
    return '$n 项 · 含操作说明';
  }

  @override
  String get clCreateTitle => '新建清单';

  @override
  String clEditTitle(Object t) {
    return '编辑「$t」';
  }

  @override
  String get clFieldTitle => '清单标题';

  @override
  String get clFieldItem => '条目';

  @override
  String get clFieldDetail => '说明（可选——怎么做/注意什么）';

  @override
  String get clAddItem => '添加条目';

  @override
  String get clEdit => '编辑清单';

  @override
  String get clResetChecks => '重置勾选';

  @override
  String get clResetDone => '已重置——可以重新核对';

  @override
  String get clCreated => '清单已创建';

  @override
  String get clSaved => '清单已保存';

  @override
  String get clGone => '清单不存在（可能已删除）';

  @override
  String get clErrTitleEmpty => '清单标题不能为空';

  @override
  String get clErrNoItems => '至少要有一条条目';

  @override
  String get placeFieldAddress => '地址（可选）';

  @override
  String get placeFieldAddressHint => '如：中山路 88 号（点击后可导航）';

  @override
  String get placeFieldCoord => '坐标（可选）';

  @override
  String get placeFieldCoordHint => '粘贴地图分享链接或坐标，如 39.9042, 116.4074';

  @override
  String get albumTitle => '资料';

  @override
  String get albumEmpty => '还没有内容——点右下角 + 添加（照片/视频/录音/文件，端到端加密）';

  @override
  String get albumAddPhoto => '添加珍藏';

  @override
  String get albumRecStart => '开始录音';

  @override
  String get albumRecRunning => '录音中……点「停止」保存到珍藏';

  @override
  String get albumRecHint => '录音将加密保存在珍藏库（仅本机与同步设备可见）';

  @override
  String get albumFormatsHint =>
      '文件支持：PDF/Word/Excel/PPT/TXT/Markdown/CSV/JSON/ZIP，音视频支持 MP3/M4A/WAV/MP4/MOV 等；单件上限 128MB，端到端加密';

  @override
  String get attachSectionTitle => '附件（端到端加密）';

  @override
  String get attachOcrHint => '点按照片可预览，预览中支持「转文字」识别';

  @override
  String get attachAddPhoto => '照片';

  @override
  String get attachAddVideo => '视频';

  @override
  String get attachAddRec => '录音';

  @override
  String get attachAddFile => '文件';

  @override
  String get attachAdd => '添加附件';

  @override
  String get attachOpen => '打开';

  @override
  String attachBadType(Object ext) {
    return '不支持的类型 .$ext（支持 PDF/Office/TXT/ZIP 等）';
  }

  @override
  String get attachRec => '录音';

  @override
  String get attachRecStop => '停止';

  @override
  String get attachMicDenied => '麦克风权限被拒（系统设置里允许后重试）';

  @override
  String get attachVideo => '视频';

  @override
  String get attachTooLarge => '文件超过 128MB 上限（选更短的片段或压缩后重试）';

  @override
  String get videoSourceTitle => '选择视频来源';

  @override
  String get videoSourceRecord => '录像';

  @override
  String get videoSourceFromGallery => '从相册选择';

  @override
  String get videoSourceFilter => '视频文件';

  @override
  String mapOpenIn(Object a) {
    return '「$a」在地图中打开';
  }

  @override
  String get mapOpenFailed => '打开地图失败（未安装对应地图 App？）';

  @override
  String get mapAmap => '高德地图';

  @override
  String get mapBaidu => '百度地图';

  @override
  String get mapApple => 'Apple 地图';

  @override
  String get mapGoogle => 'Google 地图';

  @override
  String get notifyTapStopBell => '点按本通知可停止铃声';

  @override
  String get rebootHintTitle => '关于重启后提醒的说明';

  @override
  String get rebootHintBody =>
      '部分手机系统（如小米/红米）默认限制应用开机自动运行，手机重启后，已设置的提醒可能不再有通知或铃声。如果遇到这种情况，在系统设置中允许本应用自启动即可恢复。不开启也不影响日常使用——手机未重启时，提醒一切正常。是否开启由你决定。';

  @override
  String get clCopy => '复制清单';

  @override
  String get clCopied => '已复制到「我的清单」，可编辑改名';

  @override
  String get clCopySuffix => '（副本）';

  @override
  String get clExpandAll => '全部展开';

  @override
  String get clCollapseAll => '全部收起';

  @override
  String get clResetPreset => '重置为预置';

  @override
  String get clResetPresetConfirm => '仅重置这一张清单：标题与条目恢复出厂预置，当前勾选与你的修改将丢弃。';

  @override
  String get overviewIncomeStructure => '收入结构';

  @override
  String get overviewExpenseLayers => '支出分层';

  @override
  String get overviewFixedExpense => '固定支出';

  @override
  String get overviewVariableExpense => '变动支出';

  @override
  String get overviewFixedTag => '固定';

  @override
  String get overviewTrend => '趋势';

  @override
  String get overviewCashFlow => '现金流';

  @override
  String get overviewNetWorth => '净资产';

  @override
  String get accountsAssets => '资产';

  @override
  String get accountsLiabilities => '负债';

  @override
  String get kindCounterparty => '往来';

  @override
  String get ledgerSegOverview => '概览';

  @override
  String get ledgerSegDetail => '明细';

  @override
  String get ledgerSegAccounts => '账户';

  @override
  String get filterBooks => '账本';

  @override
  String get filterAccounts => '账户';

  @override
  String get filterPeriodWeek => '周';

  @override
  String get filterPeriodMonth => '月';

  @override
  String get filterPeriodQuarter => '季';

  @override
  String get filterPeriodYear => '年';

  @override
  String get bookHidden => '已隐藏';

  @override
  String get bookShow => '显示';

  @override
  String get bookHide => '隐藏';

  @override
  String get accHidden => '已隐藏';

  @override
  String get accShow => '显示';

  @override
  String get accHide => '隐藏';

  @override
  String get bookClosed => '已关闭';

  @override
  String get prefWeekStart => '周起点';

  @override
  String get prefWeekStartMon => '周一';

  @override
  String get prefWeekStartSun => '周日';

  @override
  String get admCancel => '取消';

  @override
  String get admCopy => '复制';

  @override
  String get admOk => '确定';

  @override
  String get admUserEmail => '邮箱';

  @override
  String get formDiscardChangesHint => '当前表单内容尚未保存，关闭后将丢失。确定放弃这些修改吗？';

  @override
  String get formDiscardChangesConfirm => '放弃修改';

  @override
  String get categoryTier1 => '分类';

  @override
  String get hierarchyCardTitle => '需求层次分布';

  @override
  String get categoryTier2 => '二级分类（可选）';

  @override
  String get categoryTier2None => '只用一级';

  @override
  String get regConfiguring => '正在配置端到端加密…';

  @override
  String get accStatusTierExpiry => '有效期';

  @override
  String get entTierNoExpiry => '长期';

  @override
  String get loginProgress => '正在登录…';

  @override
  String syncProgressBanner(Object count) {
    return '正在同步数据…（已拉取 $count 行）';
  }

  @override
  String get helpDataCollectionTitle => '个人信息收集清单';

  @override
  String get helpDataSharingTitle => '第三方信息共享清单';

  @override
  String get helpPermissionsTitle => '系统权限说明';

  @override
  String get helpDisclaimerTitle => '免责声明';

  @override
  String get helpDcCollectGroup => '我们收集的信息';

  @override
  String get helpDcNotCollectGroup => '我们不收集的信息';

  @override
  String get helpDcLogsGroup => '日志（滚动保留 30 天）';

  @override
  String get helpDcRowEmail => '邮箱地址';

  @override
  String get helpDcRowEmailP => '注册、登录验证、账户恢复、服务通知';

  @override
  String get helpDcRowUsage => '使用量（存储字节 / 行数）';

  @override
  String get helpDcRowUsageP => '配额管理与用量展示';

  @override
  String get helpDcRowActive => '最后活跃时间';

  @override
  String get helpDcRowActiveP => '服务运行、应急包等待期计算';

  @override
  String get helpDcRowDevice => '设备平台与名称';

  @override
  String get helpDcRowDeviceP => '设备管理（「我的设备」列表显示）';

  @override
  String get helpDcRowProfile => '昵称与头像';

  @override
  String get helpDcRowProfileP => '家庭共享中成员互认（端到端加密存储）';

  @override
  String get helpDcRowOcr => '识别质量反馈';

  @override
  String get helpDcRowOcrP => '仅在你主动发送反馈邮件时——附件单据仅用于改进识别算法';

  @override
  String get helpDcNoContent => '数据内容';

  @override
  String get helpDcNoContentP => '端到端加密——服务器技术上无法读取';

  @override
  String get helpDcNoContacts => '通讯录 / 定位 / 照片信息';

  @override
  String get helpDcNoContactsP => '不采集、不上传';

  @override
  String get helpDcNoTrackers => '广告标识符 / 设备 ID';

  @override
  String get helpDcNoTrackersP => '不采集';

  @override
  String get helpDcNoBehavior => '行为轨迹 / 点击流';

  @override
  String get helpDcNoBehaviorP => '不采集、无第三方分析';

  @override
  String get helpDcRowLog => 'IP 地址与请求路径';

  @override
  String get helpDcRowLogP => '仅用于安全排障，30 天后自动删除';

  @override
  String get helpDcRequired => '必要';

  @override
  String get helpDcOptional => '可选';

  @override
  String get helpDcFooter => '本清单依据《中华人民共和国个人信息保护法》第十七条编制，详细信息见「隐私政策」。';

  @override
  String get helpDsIntro => '除以下情形外，我们不会向任何第三方提供你的个人信息。';

  @override
  String get helpDsMail => '邮件推送服务（阿里云）';

  @override
  String get helpDsMailP =>
      '用途：发送注册验证码、登录配对码与应急包通知；共享内容：收件人邮箱地址。我们选择阿里云 DirectMail 作为邮件发送通道。';

  @override
  String get helpDsPay => '支付服务商（Apple / Google / Paddle）';

  @override
  String get helpDsPayP =>
      '用途：处理订阅付款；共享内容：订单信息（不含数据内容）。付款由支付服务商直接处理，我们不存储支付凭证。';

  @override
  String get helpDsNoSell => '不卖给第三方';

  @override
  String get helpDsNoSellP => '我们不将你的个人信息出售或交易给任何第三方。';

  @override
  String get helpDsNoAds => '不用于广告';

  @override
  String get helpDsNoAdsP => '无广告、无第三方分析 SDK、无行为追踪。';

  @override
  String get helpDsNoTrain => '不用于 AI 训练';

  @override
  String get helpDsNoTrainP => '数据内容端到端加密，我们技术上无法访问，更不可能用于模型训练。';

  @override
  String get helpPermCamera => '相机（拍照）';

  @override
  String get helpPermCameraP => '添加照片附件时主动拍照使用，不会后台访问。';

  @override
  String get helpPermPhotos => '照片库（选择照片）';

  @override
  String get helpPermPhotosP => '添加照片附件时使用，只访问你选择的照片，不批量扫描。';

  @override
  String get helpPermNotif => '通知（日程 / 用药提醒）';

  @override
  String get helpPermNotifP => '本机触发的本地提醒，不涉及网络通信。';

  @override
  String get helpPermNetwork => '网络（数据同步）';

  @override
  String get helpPermNetworkP => '与云端同步服务器通信，用于端到端加密同步与备份。';

  @override
  String get helpPermBiometric => '生物识别（Face ID / 指纹）';

  @override
  String get helpPermBiometricP =>
      '仅调用系统生物识别完成验证（应用不采集、不存储任何指纹或面部数据，只收到「通过/未通过」结果）；解锁凭据保存于系统安全存储。';

  @override
  String get helpPermFooter => '以上为本应用请求的全部系统权限。我们不请求：通讯录、后台定位、后台读取剪贴板。';

  @override
  String get helpDiscHealth => '健康记录';

  @override
  String get helpDiscHealthP =>
      '健康记录功能仅用于记录、提醒与归档个人就诊、用药和检查信息，不提供任何医疗建议、诊断或治疗意见。健康问题请咨询执业医师。';

  @override
  String get helpDiscSecurity => '数据安全';

  @override
  String get helpDiscSecurityP =>
      '数据采用端到端加密保护。请妥善保管主口令与恢复码——丢失后服务器侧数据将无法恢复。建议定期导出备份到本地安全存储。';

  @override
  String get helpDiscAvail => '服务可用性';

  @override
  String get helpDiscAvailP =>
      '数据默认保存在本机，云端服务故障不影响本机数据的记录与查看。因服务不可用造成的损失，赔偿上限为该用户前 12 个月支付的服务费用。';

  @override
  String get helpDiscUser => '用户责任';

  @override
  String get helpDiscUserP => '你对自己录入数据的准确性负责；不得利用本应用存储违法内容。';

  @override
  String get helpDiscScope => '免责范围';

  @override
  String get helpDiscScopeP =>
      '在法律允许的最大范围内，本应用对间接损失与利润损失不承担责任；口令丢失导致数据无法恢复属于端到端加密的设计特性，不在赔偿范围。';

  @override
  String get helpDocBackupTitle => '数据备份与导出';

  @override
  String get helpDocBackupBody =>
      '所有数据可随时导出为 JSON / CSV 文件留存本地。云端数据经端到端加密，服务器无法读取；导出文件本身未加密，请存放在安全位置。';

  @override
  String get helpDocSubTitle => '订阅与配额';

  @override
  String get helpDocSubBody =>
      '所有数据默认保存在本机，开箱即用；云端同步与备份由托管订阅提供，不同档位对应不同存储容量。可在「管理 → 订阅」查看当前档位与用量。';

  @override
  String storageRowsCountN(Object n) {
    return '$n 条';
  }

  @override
  String get consentGateTitle => '欢迎使用妥匣';

  @override
  String get consentGatePrivacy => '隐私政策要点';

  @override
  String get consentGateP1 => '我们只收集邮箱（注册用）和用量元数据——你的数据内容在你的设备上加密，服务器无法读取';

  @override
  String get consentGateP2 => '无广告、无追踪、无第三方分析、不卖数据';

  @override
  String get consentGateP3 => '本应用包含健康记录功能（敏感个人信息，首次使用时需单独同意）';

  @override
  String get consentGateWarn => '重要提示';

  @override
  String get consentGateWarnBody =>
      '主口令与 12 词恢复码只在你手上——丢失后云端数据不可恢复（端到端加密的设计特性）。请务必备份恢复码。';

  @override
  String get consentGatePrivacyLink => '完整隐私政策';

  @override
  String get consentGateTermsLink => '用户协议';

  @override
  String get consentGateAgree => '同意并继续';

  @override
  String get consentGateDisagree => '不同意';

  @override
  String get consentGateDisagreeTitle => '需要同意才能使用';

  @override
  String get consentGateDisagreeBody =>
      '妥匣需要你了解并同意隐私政策与用户协议后才能使用。你可以随时在「帮助中心」查看这些文件。';

  @override
  String get consentGateDisagreeRetry => '重新查看';

  @override
  String get consentGateExit => '退出应用';

  @override
  String get regConsentLabel =>
      '我已阅读并同意《用户协议》和《隐私政策》，并理解端到端加密意味着丢失主口令后云端数据将无法恢复';

  @override
  String get healthConsentBarHint =>
      '健康数据为敏感个人信息，经端到端加密仅存于你的设备与加密云端。你可随时删除全部健康记录。';

  @override
  String get healthConsentBarExpand => '查看完整说明';

  @override
  String get regConsentRequired => '请先勾选同意《用户协议》和《隐私政策》';

  @override
  String get fbEmailIntro => '遇到问题或有建议？发邮件告诉我们。邮件不依赖我们的服务器，服务器故障期间也能送达。';

  @override
  String get fbOpenMail => '打开邮件客户端';

  @override
  String get fbCopyAddress => '复制邮箱地址';

  @override
  String get fbCopied => '已复制，请粘贴到你的邮件应用';

  @override
  String get fbEmailNote => '邮件内容不经我们的服务器。如需附截图，请在邮件中直接添加。';

  @override
  String get fbMailSubject => 'Abscondix 反馈';

  @override
  String get diagLogTile => '导出诊断日志';

  @override
  String get diagLogIntro =>
      '诊断日志仅含技术信息（错误、异常堆栈、模块名与时间），不含你的任何数据；本地滚动保留 30 天。导出的文件可随反馈邮件发送，帮助定位问题。';

  @override
  String get diagLogConfirm => '导出';

  @override
  String get diagLogEmpty => '暂无日志可导出';

  @override
  String diagLogDone(String where) {
    return '已导出诊断日志：$where';
  }

  @override
  String get diagLogWhereShared => '分享面板导出（iOS「存储到文件」时你选择的位置）';

  @override
  String get diagLogWhereDownload => '浏览器下载（默认下载文件夹）';

  @override
  String diagLogFailed(String error) {
    return '导出失败：$error';
  }

  @override
  String fbMailBody(String version, String platform, String language) {
    return '请描述你遇到的问题或建议：\n\n\n——\nApp 版本：$version\n平台：$platform\n语言：$language';
  }

  @override
  String entValidityLabel(String value) {
    return '有效期：$value';
  }

  @override
  String get entValidityPermanent => '长期';

  @override
  String entValidityUntil(String date) {
    return '至 $date';
  }
}
