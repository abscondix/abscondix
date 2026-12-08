import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_id.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('id'),
    Locale('it'),
    Locale('ja'),
    Locale('pl'),
    Locale('pt'),
    Locale('ru'),
    Locale('tr'),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In zh, this message translates to:
  /// **'妥匣'**
  String get appTitle;

  /// No description provided for @navLedger.
  ///
  /// In zh, this message translates to:
  /// **'记账'**
  String get navLedger;

  /// No description provided for @navItems.
  ///
  /// In zh, this message translates to:
  /// **'物品'**
  String get navItems;

  /// No description provided for @vltEmpty.
  ///
  /// In zh, this message translates to:
  /// **'还没有保存任何凭据'**
  String get vltEmpty;

  /// No description provided for @vltSharedBadge.
  ///
  /// In zh, this message translates to:
  /// **'家人共享'**
  String get vltSharedBadge;

  /// No description provided for @vltSharedReadonly.
  ///
  /// In zh, this message translates to:
  /// **'家人共享的条目为只读，可复制；编辑由所有者操作（家庭共享中管理）'**
  String get vltSharedReadonly;

  /// No description provided for @sharedBadgeN.
  ///
  /// In zh, this message translates to:
  /// **'{name} 等{n}组'**
  String sharedBadgeN(Object n, Object name);

  /// No description provided for @sharedBadgeOwner.
  ///
  /// In zh, this message translates to:
  /// **'来自 '**
  String get sharedBadgeOwner;

  /// No description provided for @loadingCategories.
  ///
  /// In zh, this message translates to:
  /// **'分类加载中…'**
  String get loadingCategories;

  /// No description provided for @shareTreeMemberHint.
  ///
  /// In zh, this message translates to:
  /// **'带「已由组主共享」标记的=组主共享范围（全组生效）；你可在下方勾选自己的内容共享'**
  String get shareTreeMemberHint;

  /// No description provided for @shareTreeReadOnlyHint.
  ///
  /// In zh, this message translates to:
  /// **'只读成员：可以查看共享范围，不能调整共享'**
  String get shareTreeReadOnlyHint;

  /// No description provided for @shareScopeBulkOnTitle.
  ///
  /// In zh, this message translates to:
  /// **'共享「{name}」'**
  String shareScopeBulkOnTitle(Object name);

  /// No description provided for @shareScopeBulkOnConfirm.
  ///
  /// In zh, this message translates to:
  /// **'将把该范围的全部现有内容与未来新增共享到该组，家庭成员可见。确定共享？'**
  String get shareScopeBulkOnConfirm;

  /// No description provided for @shareScopeBulkOffTitle.
  ///
  /// In zh, this message translates to:
  /// **'取消共享「{name}」'**
  String shareScopeBulkOffTitle(Object name);

  /// No description provided for @shareScopeBulkOffConfirm.
  ///
  /// In zh, this message translates to:
  /// **'将把该范围的全部内容移出该组，家人将不再看到。确定取消？'**
  String get shareScopeBulkOffConfirm;

  /// No description provided for @vltAdd.
  ///
  /// In zh, this message translates to:
  /// **'新增'**
  String get vltAdd;

  /// No description provided for @vltEdit.
  ///
  /// In zh, this message translates to:
  /// **'编辑凭据'**
  String get vltEdit;

  /// No description provided for @vltSite.
  ///
  /// In zh, this message translates to:
  /// **'站点（如：某购物网）'**
  String get vltSite;

  /// No description provided for @vltUsername.
  ///
  /// In zh, this message translates to:
  /// **'用户名/账号'**
  String get vltUsername;

  /// No description provided for @vltPassword.
  ///
  /// In zh, this message translates to:
  /// **'密码'**
  String get vltPassword;

  /// No description provided for @vltTypePassword.
  ///
  /// In zh, this message translates to:
  /// **'密码'**
  String get vltTypePassword;

  /// No description provided for @vltTypeIdCard.
  ///
  /// In zh, this message translates to:
  /// **'证件'**
  String get vltTypeIdCard;

  /// No description provided for @vltTypeTotp.
  ///
  /// In zh, this message translates to:
  /// **'两步验证'**
  String get vltTypeTotp;

  /// No description provided for @vltTypeBankCard.
  ///
  /// In zh, this message translates to:
  /// **'银行卡'**
  String get vltTypeBankCard;

  /// No description provided for @vltTypeSshKey.
  ///
  /// In zh, this message translates to:
  /// **'SSH 密钥'**
  String get vltTypeSshKey;

  /// No description provided for @vltSiteIdCard.
  ///
  /// In zh, this message translates to:
  /// **'证件名称（如 身份证）'**
  String get vltSiteIdCard;

  /// No description provided for @vltSiteTotp.
  ///
  /// In zh, this message translates to:
  /// **'服务名'**
  String get vltSiteTotp;

  /// No description provided for @vltSiteBankCard.
  ///
  /// In zh, this message translates to:
  /// **'银行'**
  String get vltSiteBankCard;

  /// No description provided for @vltSiteSshKey.
  ///
  /// In zh, this message translates to:
  /// **'用途/主机'**
  String get vltSiteSshKey;

  /// No description provided for @vltUserHolder.
  ///
  /// In zh, this message translates to:
  /// **'姓名/持卡人'**
  String get vltUserHolder;

  /// No description provided for @vltUserSsh.
  ///
  /// In zh, this message translates to:
  /// **'用户名'**
  String get vltUserSsh;

  /// No description provided for @vltFieldNumber.
  ///
  /// In zh, this message translates to:
  /// **'证件号码'**
  String get vltFieldNumber;

  /// No description provided for @vltFieldTotpSecret.
  ///
  /// In zh, this message translates to:
  /// **'TOTP 密钥（Base32）'**
  String get vltFieldTotpSecret;

  /// No description provided for @vltFieldCardNo.
  ///
  /// In zh, this message translates to:
  /// **'卡号'**
  String get vltFieldCardNo;

  /// No description provided for @vltFieldPrivateKey.
  ///
  /// In zh, this message translates to:
  /// **'私钥'**
  String get vltFieldPrivateKey;

  /// No description provided for @vltValidUntil.
  ///
  /// In zh, this message translates to:
  /// **'有效期至'**
  String get vltValidUntil;

  /// No description provided for @vltIssuer.
  ///
  /// In zh, this message translates to:
  /// **'签发机关'**
  String get vltIssuer;

  /// No description provided for @vltCardType.
  ///
  /// In zh, this message translates to:
  /// **'卡类型（借记/信用）'**
  String get vltCardType;

  /// No description provided for @vltUrl.
  ///
  /// In zh, this message translates to:
  /// **'网址（可空）'**
  String get vltUrl;

  /// No description provided for @vltNote.
  ///
  /// In zh, this message translates to:
  /// **'备注（可空）'**
  String get vltNote;

  /// No description provided for @vltGenerate.
  ///
  /// In zh, this message translates to:
  /// **'生成'**
  String get vltGenerate;

  /// No description provided for @vltCheckOne.
  ///
  /// In zh, this message translates to:
  /// **'检查泄露'**
  String get vltCheckOne;

  /// No description provided for @vltCheckAll.
  ///
  /// In zh, this message translates to:
  /// **'批量体检'**
  String get vltCheckAll;

  /// No description provided for @vltCheckNone.
  ///
  /// In zh, this message translates to:
  /// **'没有可体检的密码条目'**
  String get vltCheckNone;

  /// No description provided for @vltSafe.
  ///
  /// In zh, this message translates to:
  /// **'未出现在已知泄露中'**
  String get vltSafe;

  /// No description provided for @vltCopy.
  ///
  /// In zh, this message translates to:
  /// **'复制密码'**
  String get vltCopy;

  /// No description provided for @vltSaved.
  ///
  /// In zh, this message translates to:
  /// **'已保存'**
  String get vltSaved;

  /// No description provided for @vltUpdated.
  ///
  /// In zh, this message translates to:
  /// **'已更新'**
  String get vltUpdated;

  /// No description provided for @vltLockedHint.
  ///
  /// In zh, this message translates to:
  /// **'保险库已锁定——输入主口令解锁'**
  String get vltLockedHint;

  /// No description provided for @vltPlainWarning.
  ///
  /// In zh, this message translates to:
  /// **'未启用端到端加密：密码以明文存于本机。建议在管理页启用 E2EE。'**
  String get vltPlainWarning;

  /// No description provided for @vltPwnedCount.
  ///
  /// In zh, this message translates to:
  /// **'{n} 个密码已出现在泄露中！'**
  String vltPwnedCount(Object n);

  /// No description provided for @vltPwned.
  ///
  /// In zh, this message translates to:
  /// **'已泄露（出现 {n} 次）'**
  String vltPwned(Object n);

  /// No description provided for @vltCopied.
  ///
  /// In zh, this message translates to:
  /// **'已复制，{s} 秒后自动清除剪贴板'**
  String vltCopied(Object s);

  /// No description provided for @vltTotpWaitSecret.
  ///
  /// In zh, this message translates to:
  /// **'填写有效 Secret 后显示动态码'**
  String get vltTotpWaitSecret;

  /// No description provided for @vltTotpCopied.
  ///
  /// In zh, this message translates to:
  /// **'已复制'**
  String get vltTotpCopied;

  /// No description provided for @vltHealthEntry.
  ///
  /// In zh, this message translates to:
  /// **'保险库体检'**
  String get vltHealthEntry;

  /// No description provided for @vltHealthProgress.
  ///
  /// In zh, this message translates to:
  /// **'检查中 {n}/{m} …'**
  String vltHealthProgress(Object n, Object m);

  /// No description provided for @vltCheckNetFail.
  ///
  /// In zh, this message translates to:
  /// **'{n} 项检查失败（网络）'**
  String vltCheckNetFail(Object n);

  /// No description provided for @schEmpty.
  ///
  /// In zh, this message translates to:
  /// **'还没有日程或待办'**
  String get schEmpty;

  /// No description provided for @schAdd.
  ///
  /// In zh, this message translates to:
  /// **'新增'**
  String get schAdd;

  /// No description provided for @schEdit.
  ///
  /// In zh, this message translates to:
  /// **'编辑日程'**
  String get schEdit;

  /// No description provided for @schTitle.
  ///
  /// In zh, this message translates to:
  /// **'标题'**
  String get schTitle;

  /// No description provided for @schTitleRequired.
  ///
  /// In zh, this message translates to:
  /// **'标题不能为空'**
  String get schTitleRequired;

  /// No description provided for @schNote.
  ///
  /// In zh, this message translates to:
  /// **'备注（可空）'**
  String get schNote;

  /// No description provided for @schKind.
  ///
  /// In zh, this message translates to:
  /// **'类型'**
  String get schKind;

  /// No description provided for @schKindTodo.
  ///
  /// In zh, this message translates to:
  /// **'待办'**
  String get schKindTodo;

  /// No description provided for @schKindEvent.
  ///
  /// In zh, this message translates to:
  /// **'事件'**
  String get schKindEvent;

  /// No description provided for @schKindAnniversary.
  ///
  /// In zh, this message translates to:
  /// **'周年'**
  String get schKindAnniversary;

  /// No description provided for @schRepeat.
  ///
  /// In zh, this message translates to:
  /// **'重复'**
  String get schRepeat;

  /// No description provided for @schRepeatLabel.
  ///
  /// In zh, this message translates to:
  /// **'重复'**
  String get schRepeatLabel;

  /// No description provided for @schRepNone.
  ///
  /// In zh, this message translates to:
  /// **'不重复'**
  String get schRepNone;

  /// No description provided for @schRepDaily.
  ///
  /// In zh, this message translates to:
  /// **'每天'**
  String get schRepDaily;

  /// No description provided for @schRepWeekly.
  ///
  /// In zh, this message translates to:
  /// **'每周'**
  String get schRepWeekly;

  /// No description provided for @schRepMonthly.
  ///
  /// In zh, this message translates to:
  /// **'每月'**
  String get schRepMonthly;

  /// No description provided for @schRepYearly.
  ///
  /// In zh, this message translates to:
  /// **'每年'**
  String get schRepYearly;

  /// No description provided for @schRemind.
  ///
  /// In zh, this message translates to:
  /// **'提醒（App 内）'**
  String get schRemind;

  /// No description provided for @schRemindOff.
  ///
  /// In zh, this message translates to:
  /// **'不提醒'**
  String get schRemindOff;

  /// No description provided for @schRemindAt.
  ///
  /// In zh, this message translates to:
  /// **'提前 {m} 分钟'**
  String schRemindAt(Object m);

  /// No description provided for @schOverdue.
  ///
  /// In zh, this message translates to:
  /// **'已逾期'**
  String get schOverdue;

  /// No description provided for @schToday.
  ///
  /// In zh, this message translates to:
  /// **'今天'**
  String get schToday;

  /// No description provided for @schUpcoming.
  ///
  /// In zh, this message translates to:
  /// **'即将到来'**
  String get schUpcoming;

  /// No description provided for @schDone.
  ///
  /// In zh, this message translates to:
  /// **'已完成'**
  String get schDone;

  /// No description provided for @schAllDay.
  ///
  /// In zh, this message translates to:
  /// **'全天'**
  String get schAllDay;

  /// No description provided for @schDatePick.
  ///
  /// In zh, this message translates to:
  /// **'日期 {d}'**
  String schDatePick(Object d);

  /// No description provided for @schCountdown.
  ///
  /// In zh, this message translates to:
  /// **'还剩 {d}天{h}小时{m}分'**
  String schCountdown(Object d, Object h, Object m);

  /// No description provided for @schCountdownHm.
  ///
  /// In zh, this message translates to:
  /// **'还剩 {h}小时{m}分'**
  String schCountdownHm(Object h, Object m);

  /// No description provided for @schCountdownM.
  ///
  /// In zh, this message translates to:
  /// **'还剩 {m}分'**
  String schCountdownM(Object m);

  /// No description provided for @schRemindTooClose.
  ///
  /// In zh, this message translates to:
  /// **'提醒时刻已过或太近（提前 {m} 分钟），本次未设提醒'**
  String schRemindTooClose(Object m);

  /// No description provided for @schNotifyFail.
  ///
  /// In zh, this message translates to:
  /// **'提醒调度失败（请检查系统通知/闹钟权限）'**
  String get schNotifyFail;

  /// No description provided for @monthShort.
  ///
  /// In zh, this message translates to:
  /// **'{m}'**
  String monthShort(Object m);

  /// No description provided for @schStartsAt.
  ///
  /// In zh, this message translates to:
  /// **'{time} 开始'**
  String schStartsAt(Object time);

  /// No description provided for @schStartsAtDay.
  ///
  /// In zh, this message translates to:
  /// **'{date}（全天）'**
  String schStartsAtDay(Object date);

  /// No description provided for @navSchedule.
  ///
  /// In zh, this message translates to:
  /// **'日程'**
  String get navSchedule;

  /// No description provided for @navVault.
  ///
  /// In zh, this message translates to:
  /// **'保险库'**
  String get navVault;

  /// No description provided for @privacyFirstAsk.
  ///
  /// In zh, this message translates to:
  /// **'做个隐私体检吗？一分钟了解自己的数据安全状况（管理页 → 隐私防线）'**
  String get privacyFirstAsk;

  /// No description provided for @privacyFirstAskGo.
  ///
  /// In zh, this message translates to:
  /// **'去做'**
  String get privacyFirstAskGo;

  /// No description provided for @privacyFirstAskLater.
  ///
  /// In zh, this message translates to:
  /// **'暂不'**
  String get privacyFirstAskLater;

  /// No description provided for @navManage.
  ///
  /// In zh, this message translates to:
  /// **'管理'**
  String get navManage;

  /// No description provided for @navHealth.
  ///
  /// In zh, this message translates to:
  /// **'健康'**
  String get navHealth;

  /// No description provided for @navDashboard.
  ///
  /// In zh, this message translates to:
  /// **'仪表盘'**
  String get navDashboard;

  /// No description provided for @navToday.
  ///
  /// In zh, this message translates to:
  /// **'事务'**
  String get navToday;

  /// No description provided for @cmdPaletteHint.
  ///
  /// In zh, this message translates to:
  /// **'搜索记录…（Ctrl+K）'**
  String get cmdPaletteHint;

  /// No description provided for @cmdActionsHeader.
  ///
  /// In zh, this message translates to:
  /// **'命令'**
  String get cmdActionsHeader;

  /// No description provided for @cmdRecordsHeader.
  ///
  /// In zh, this message translates to:
  /// **'记录'**
  String get cmdRecordsHeader;

  /// No description provided for @cmdNoResult.
  ///
  /// In zh, this message translates to:
  /// **'无匹配'**
  String get cmdNoResult;

  /// No description provided for @cmdGoPrivacy.
  ///
  /// In zh, this message translates to:
  /// **'数据与安全'**
  String get cmdGoPrivacy;

  /// No description provided for @cmdGoSovereignty.
  ///
  /// In zh, this message translates to:
  /// **'数据主权（导出/传递/回收站）'**
  String get cmdGoSovereignty;

  /// No description provided for @cmdGoCategory.
  ///
  /// In zh, this message translates to:
  /// **'分类中心'**
  String get cmdGoCategory;

  /// No description provided for @paletteJumpGroup.
  ///
  /// In zh, this message translates to:
  /// **'跳转'**
  String get paletteJumpGroup;

  /// No description provided for @paletteDomainSub.
  ///
  /// In zh, this message translates to:
  /// **'域'**
  String get paletteDomainSub;

  /// No description provided for @paletteSettingsSub.
  ///
  /// In zh, this message translates to:
  /// **'设置'**
  String get paletteSettingsSub;

  /// No description provided for @insightEnable.
  ///
  /// In zh, this message translates to:
  /// **'洞察卡'**
  String get insightEnable;

  /// No description provided for @insightEnableDesc.
  ///
  /// In zh, this message translates to:
  /// **'本地规则引擎（数据不出设备）；默认关闭，开启后在仪表盘显示命中提醒'**
  String get insightEnableDesc;

  /// No description provided for @insightParamDeficit.
  ///
  /// In zh, this message translates to:
  /// **'连续赤字月数'**
  String get insightParamDeficit;

  /// No description provided for @insightParamShare.
  ///
  /// In zh, this message translates to:
  /// **'单类支出占比 %'**
  String get insightParamShare;

  /// No description provided for @insightParamPile.
  ///
  /// In zh, this message translates to:
  /// **'逾期日程堆积数'**
  String get insightParamPile;

  /// No description provided for @insightParamMeds.
  ///
  /// In zh, this message translates to:
  /// **'用药将止天数'**
  String get insightParamMeds;

  /// No description provided for @insightSaved.
  ///
  /// In zh, this message translates to:
  /// **'参数已保存并生效'**
  String get insightSaved;

  /// No description provided for @insightParamsTitle.
  ///
  /// In zh, this message translates to:
  /// **'洞察参数'**
  String get insightParamsTitle;

  /// No description provided for @insRuleDeficit.
  ///
  /// In zh, this message translates to:
  /// **'{cur} 已连续 {n} 个月入不敷出，看看支出结构'**
  String insRuleDeficit(Object n, Object cur);

  /// No description provided for @insRuleShare.
  ///
  /// In zh, this message translates to:
  /// **'本月「{cat}」占支出 {share}%，集中度偏高'**
  String insRuleShare(Object cat, Object share);

  /// No description provided for @insRuleWarranty.
  ///
  /// In zh, this message translates to:
  /// **'{n} 件物品保修即将到期，记得安排'**
  String insRuleWarranty(Object n);

  /// No description provided for @insRuleBorrow.
  ///
  /// In zh, this message translates to:
  /// **'{n} 件借出物品已到/过约定归还日'**
  String insRuleBorrow(Object n);

  /// No description provided for @insRulePile.
  ///
  /// In zh, this message translates to:
  /// **'日程已逾期 {n} 条，建议清理或改期'**
  String insRulePile(Object n);

  /// No description provided for @insRuleMeds.
  ///
  /// In zh, this message translates to:
  /// **'{n} 个用药计划将在 {days} 天内结束'**
  String insRuleMeds(Object n, Object days);

  /// No description provided for @accountsSectionTitle.
  ///
  /// In zh, this message translates to:
  /// **'记账账户'**
  String get accountsSectionTitle;

  /// No description provided for @sectionBooks.
  ///
  /// In zh, this message translates to:
  /// **'账本'**
  String get sectionBooks;

  /// No description provided for @newBook.
  ///
  /// In zh, this message translates to:
  /// **'新建账本'**
  String get newBook;

  /// No description provided for @newBookHint.
  ///
  /// In zh, this message translates to:
  /// **'如：报销、旅行'**
  String get newBookHint;

  /// No description provided for @sectionCategories.
  ///
  /// In zh, this message translates to:
  /// **'分类'**
  String get sectionCategories;

  /// No description provided for @kindExpense.
  ///
  /// In zh, this message translates to:
  /// **'支出'**
  String get kindExpense;

  /// No description provided for @kindIncome.
  ///
  /// In zh, this message translates to:
  /// **'收入'**
  String get kindIncome;

  /// No description provided for @categoryWithKind.
  ///
  /// In zh, this message translates to:
  /// **'{name}（{kind}）'**
  String categoryWithKind(Object name, Object kind);

  /// No description provided for @addSubOf.
  ///
  /// In zh, this message translates to:
  /// **'加“{name}”子分类'**
  String addSubOf(Object name);

  /// No description provided for @newSubUnder.
  ///
  /// In zh, this message translates to:
  /// **'新增“{name}”子分类'**
  String newSubUnder(Object name);

  /// No description provided for @newTopCategory.
  ///
  /// In zh, this message translates to:
  /// **'新建一级分类'**
  String get newTopCategory;

  /// No description provided for @categoryNameHint.
  ///
  /// In zh, this message translates to:
  /// **'分类名称'**
  String get categoryNameHint;

  /// No description provided for @nameHint.
  ///
  /// In zh, this message translates to:
  /// **'名称'**
  String get nameHint;

  /// No description provided for @renameCategory.
  ///
  /// In zh, this message translates to:
  /// **'重命名分类'**
  String get renameCategory;

  /// No description provided for @rename.
  ///
  /// In zh, this message translates to:
  /// **'重命名'**
  String get rename;

  /// No description provided for @bookDeleteEntry.
  ///
  /// In zh, this message translates to:
  /// **'删除账本'**
  String get bookDeleteEntry;

  /// No description provided for @bookDeleteConfirm.
  ///
  /// In zh, this message translates to:
  /// **'删除该账本？账本内历史流水不会被删除（仍在「全部」中可见），此操作可在回收站恢复。'**
  String get bookDeleteConfirm;

  /// No description provided for @disableKeepHistory.
  ///
  /// In zh, this message translates to:
  /// **'停用（历史记录保留）'**
  String get disableKeepHistory;

  /// No description provided for @cancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In zh, this message translates to:
  /// **'确定'**
  String get confirm;

  /// No description provided for @done.
  ///
  /// In zh, this message translates to:
  /// **'完成'**
  String get done;

  /// No description provided for @next.
  ///
  /// In zh, this message translates to:
  /// **'下一步'**
  String get next;

  /// No description provided for @retry.
  ///
  /// In zh, this message translates to:
  /// **'重试'**
  String get retry;

  /// No description provided for @exportTitle.
  ///
  /// In zh, this message translates to:
  /// **'数据导出'**
  String get exportTitle;

  /// No description provided for @exportEntry.
  ///
  /// In zh, this message translates to:
  /// **'数据导出'**
  String get exportEntry;

  /// No description provided for @exportEntrySub.
  ///
  /// In zh, this message translates to:
  /// **'JSON 完整备份 / CSV 记账导出，全程离线'**
  String get exportEntrySub;

  /// No description provided for @exportAuditEntry.
  ///
  /// In zh, this message translates to:
  /// **'导出审计'**
  String get exportAuditEntry;

  /// No description provided for @exportAuditEntrySub.
  ///
  /// In zh, this message translates to:
  /// **'数据出口留痕，可查看可清除'**
  String get exportAuditEntrySub;

  /// No description provided for @exportStepRange.
  ///
  /// In zh, this message translates to:
  /// **'① 选择范围'**
  String get exportStepRange;

  /// No description provided for @exportDomainLedger.
  ///
  /// In zh, this message translates to:
  /// **'记账'**
  String get exportDomainLedger;

  /// No description provided for @exportDomainLedgerSub.
  ///
  /// In zh, this message translates to:
  /// **'账本、分类、账户、全部流水（含转账/调整）'**
  String get exportDomainLedgerSub;

  /// No description provided for @exportDomainItems.
  ///
  /// In zh, this message translates to:
  /// **'物品'**
  String get exportDomainItems;

  /// No description provided for @exportDomainItemsSub.
  ///
  /// In zh, this message translates to:
  /// **'物品、事件、物品分类'**
  String get exportDomainItemsSub;

  /// No description provided for @exportDomainAccounts.
  ///
  /// In zh, this message translates to:
  /// **'账户'**
  String get exportDomainAccounts;

  /// No description provided for @exportDomainSchedule.
  ///
  /// In zh, this message translates to:
  /// **'日程'**
  String get exportDomainSchedule;

  /// No description provided for @exportDomainHealth.
  ///
  /// In zh, this message translates to:
  /// **'健康'**
  String get exportDomainHealth;

  /// No description provided for @exportDomainVault.
  ///
  /// In zh, this message translates to:
  /// **'保险库'**
  String get exportDomainVault;

  /// No description provided for @exportDomainVaultSub.
  ///
  /// In zh, this message translates to:
  /// **'凭据敏感：导出件中为明文，请妥善保管'**
  String get exportDomainVaultSub;

  /// No description provided for @exportDomainChecklists.
  ///
  /// In zh, this message translates to:
  /// **'事务清单'**
  String get exportDomainChecklists;

  /// No description provided for @exportDomainPlaceFavs.
  ///
  /// In zh, this message translates to:
  /// **'地点收藏'**
  String get exportDomainPlaceFavs;

  /// No description provided for @exportDomainNotes.
  ///
  /// In zh, this message translates to:
  /// **'资料速记'**
  String get exportDomainNotes;

  /// No description provided for @exportDomainAlbum.
  ///
  /// In zh, this message translates to:
  /// **'相册'**
  String get exportDomainAlbum;

  /// No description provided for @exportPackModeTitle.
  ///
  /// In zh, this message translates to:
  /// **'包内容'**
  String get exportPackModeTitle;

  /// No description provided for @exportPackModeFull.
  ///
  /// In zh, this message translates to:
  /// **'完整包（推荐）'**
  String get exportPackModeFull;

  /// No description provided for @exportPackModeFullSub.
  ///
  /// In zh, this message translates to:
  /// **'数据 + 照片/附件原文件，zip 内含可离线阅读的报告'**
  String get exportPackModeFullSub;

  /// No description provided for @exportPackModeDataOnly.
  ///
  /// In zh, this message translates to:
  /// **'仅数据'**
  String get exportPackModeDataOnly;

  /// No description provided for @exportPackModeDataOnlySub.
  ///
  /// In zh, this message translates to:
  /// **'只有数据行，不含照片/附件文件（体积小）'**
  String get exportPackModeDataOnlySub;

  /// No description provided for @exportVaultConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'导出保险库？'**
  String get exportVaultConfirmTitle;

  /// No description provided for @exportVaultConfirmBody.
  ///
  /// In zh, this message translates to:
  /// **'导出件中的保险库凭据为明文，拿到文件的人都能查看。确定要包含吗？'**
  String get exportVaultConfirmBody;

  /// No description provided for @exportXlsxDomainNote.
  ///
  /// In zh, this message translates to:
  /// **'Excel 仅支持记账与物品域，其余域勾选将被忽略'**
  String get exportXlsxDomainNote;

  /// No description provided for @exportXlsxNoDomain.
  ///
  /// In zh, this message translates to:
  /// **'Excel 仅支持记账与物品域——请先勾选'**
  String get exportXlsxNoDomain;

  /// No description provided for @exportTimeRange.
  ///
  /// In zh, this message translates to:
  /// **'时间范围'**
  String get exportTimeRange;

  /// No description provided for @exportAllTime.
  ///
  /// In zh, this message translates to:
  /// **'全部时间'**
  String get exportAllTime;

  /// No description provided for @exportCustomRange.
  ///
  /// In zh, this message translates to:
  /// **'自定义范围'**
  String get exportCustomRange;

  /// No description provided for @exportRangeLedgerOnly.
  ///
  /// In zh, this message translates to:
  /// **'时间过滤仅作用于记账流水'**
  String get exportRangeLedgerOnly;

  /// No description provided for @exportRangeRequired.
  ///
  /// In zh, this message translates to:
  /// **'自定义范围请先选择起止日期'**
  String get exportRangeRequired;

  /// No description provided for @exportFrom.
  ///
  /// In zh, this message translates to:
  /// **'开始日期'**
  String get exportFrom;

  /// No description provided for @exportTo.
  ///
  /// In zh, this message translates to:
  /// **'结束日期'**
  String get exportTo;

  /// No description provided for @exportStepFormat.
  ///
  /// In zh, this message translates to:
  /// **'② 选择格式'**
  String get exportStepFormat;

  /// No description provided for @exportFormatJson.
  ///
  /// In zh, this message translates to:
  /// **'数据包（zip 完整备份）'**
  String get exportFormatJson;

  /// No description provided for @exportFormatJsonSub.
  ///
  /// In zh, this message translates to:
  /// **'数据 + 照片/附件原文件与可读报告，可在导入页完整恢复'**
  String get exportFormatJsonSub;

  /// No description provided for @exportFormatCsv.
  ///
  /// In zh, this message translates to:
  /// **'CSV（记账便携）'**
  String get exportFormatCsv;

  /// No description provided for @exportFormatCsvSub.
  ///
  /// In zh, this message translates to:
  /// **'收支流水，可被账单导入直接回读'**
  String get exportFormatCsvSub;

  /// No description provided for @exportCsvLedgerOnly.
  ///
  /// In zh, this message translates to:
  /// **'CSV 仅导出记账域（转账/调整行按不计收支导出）'**
  String get exportCsvLedgerOnly;

  /// No description provided for @exportFormatXlsx.
  ///
  /// In zh, this message translates to:
  /// **'Excel 全量（.xlsx）'**
  String get exportFormatXlsx;

  /// No description provided for @exportFormatXlsxSub.
  ///
  /// In zh, this message translates to:
  /// **'单文件多工作表：记账/账本/分类/账户/物品等，人可读可回导'**
  String get exportFormatXlsxSub;

  /// No description provided for @exportXlsxRangeNote.
  ///
  /// In zh, this message translates to:
  /// **'时间范围仅作用于记账工作表，其余工作表始终全量。'**
  String get exportXlsxRangeNote;

  /// No description provided for @exportRangePrecisionNote.
  ///
  /// In zh, this message translates to:
  /// **'精确到时分秒，按本机时区（{tz}）解释'**
  String exportRangePrecisionNote(Object tz);

  /// No description provided for @exportDeleteOne.
  ///
  /// In zh, this message translates to:
  /// **'删除此条记录'**
  String get exportDeleteOne;

  /// No description provided for @backupFileLabel.
  ///
  /// In zh, this message translates to:
  /// **'妥匣备份文件（json/xlsx）'**
  String get backupFileLabel;

  /// No description provided for @importBackupTab.
  ///
  /// In zh, this message translates to:
  /// **'导入妥匣备份'**
  String get importBackupTab;

  /// No description provided for @importExternalTab.
  ///
  /// In zh, this message translates to:
  /// **'导入外部账单'**
  String get importExternalTab;

  /// No description provided for @importZipTitle.
  ///
  /// In zh, this message translates to:
  /// **'Abscondix 数据包（zip）'**
  String get importZipTitle;

  /// No description provided for @importZipModeFull.
  ///
  /// In zh, this message translates to:
  /// **'完整包'**
  String get importZipModeFull;

  /// No description provided for @importZipModeDataOnly.
  ///
  /// In zh, this message translates to:
  /// **'仅数据'**
  String get importZipModeDataOnly;

  /// No description provided for @importZipDomainsN.
  ///
  /// In zh, this message translates to:
  /// **'{n} 个域'**
  String importZipDomainsN(int n);

  /// No description provided for @importZipFilesN.
  ///
  /// In zh, this message translates to:
  /// **'{n} 个附件'**
  String importZipFilesN(int n);

  /// No description provided for @importZipAllNote.
  ///
  /// In zh, this message translates to:
  /// **'将恢复包内全部域的数据（合并语义：只新增或更新，不删除本机已有数据）。'**
  String get importZipAllNote;

  /// No description provided for @pickBackupFile.
  ///
  /// In zh, this message translates to:
  /// **'选择备份文件（.zip / .json / .xlsx）'**
  String get pickBackupFile;

  /// No description provided for @pickBackupHint.
  ///
  /// In zh, this message translates to:
  /// **'来自「管理 → 数据导出」的数据包（zip）/ JSON / Excel 文件；先选文件，再选要恢复的事项。'**
  String get pickBackupHint;

  /// No description provided for @importPickDomains.
  ///
  /// In zh, this message translates to:
  /// **'选择要导入的事项'**
  String get importPickDomains;

  /// No description provided for @domainLedgerSubJ.
  ///
  /// In zh, this message translates to:
  /// **'账本、分类、全部流水（含转账/调整）'**
  String get domainLedgerSubJ;

  /// No description provided for @domainLedgerSubX.
  ///
  /// In zh, this message translates to:
  /// **'账本、分类 + 记账工作表（流水走预览确认）'**
  String get domainLedgerSubX;

  /// No description provided for @importApply.
  ///
  /// In zh, this message translates to:
  /// **'开始恢复'**
  String get importApply;

  /// No description provided for @importBackupNote.
  ///
  /// In zh, this message translates to:
  /// **'合并语义：同名记录以更新时间新者胜，不删除任何现有数据。'**
  String get importBackupNote;

  /// No description provided for @externalOnlyLedger.
  ///
  /// In zh, this message translates to:
  /// **'外部来源暂仅支持记账账单（物品/账户请用妥匣备份）'**
  String get externalOnlyLedger;

  /// No description provided for @xlsxLedgerSheetBad.
  ///
  /// In zh, this message translates to:
  /// **'记账工作表无法识别（表头不完整）'**
  String get xlsxLedgerSheetBad;

  /// No description provided for @xlsxMergedSummary.
  ///
  /// In zh, this message translates to:
  /// **'物品/账户/账本/分类已合并：写入 {merged} 行，保留旧值 {skipped} 行'**
  String xlsxMergedSummary(Object merged, Object skipped);

  /// No description provided for @fbTitle.
  ///
  /// In zh, this message translates to:
  /// **'反馈 Bug / 建议'**
  String get fbTitle;

  /// No description provided for @helpDocs.
  ///
  /// In zh, this message translates to:
  /// **'使用文档'**
  String get helpDocs;

  /// No description provided for @apkDlTitle.
  ///
  /// In zh, this message translates to:
  /// **'安装包（APK）下载'**
  String get apkDlTitle;

  /// No description provided for @apkDlQrHint.
  ///
  /// In zh, this message translates to:
  /// **'用另一台设备扫码直接下载'**
  String get apkDlQrHint;

  /// No description provided for @helpCheckUpdate.
  ///
  /// In zh, this message translates to:
  /// **'更新 / 下载安装包'**
  String get helpCheckUpdate;

  /// No description provided for @helpFeedback.
  ///
  /// In zh, this message translates to:
  /// **'反馈 Bug / 建议'**
  String get helpFeedback;

  /// No description provided for @helpAbout.
  ///
  /// In zh, this message translates to:
  /// **'关于'**
  String get helpAbout;

  /// No description provided for @helpPrivacy.
  ///
  /// In zh, this message translates to:
  /// **'隐私政策'**
  String get helpPrivacy;

  /// No description provided for @termsTitle.
  ///
  /// In zh, this message translates to:
  /// **'用户协议'**
  String get termsTitle;

  /// No description provided for @termsSec1Title.
  ///
  /// In zh, this message translates to:
  /// **'一、服务性质'**
  String get termsSec1Title;

  /// No description provided for @termsSec1Body.
  ///
  /// In zh, this message translates to:
  /// **'Abscondix 为个人及家庭提供记账、物品、健康等记录工具。数据默认保存在你的设备本地；你主动启用同步后，数据以端到端加密形式上传至你所连接的服务器，服务器无法解密内容。'**
  String get termsSec1Body;

  /// No description provided for @termsSec2Title.
  ///
  /// In zh, this message translates to:
  /// **'二、账号与安全'**
  String get termsSec2Title;

  /// No description provided for @termsSec2Body.
  ///
  /// In zh, this message translates to:
  /// **'账号以邮箱注册。主口令是你数据的唯一钥匙：它不离开设备、我们无法找回。若你遗失主口令且没有可用的恢复码，已加密的数据将无法恢复——这是端到端加密的设计结果，请妥善保管口令与恢复码。'**
  String get termsSec2Body;

  /// No description provided for @termsSec3Title.
  ///
  /// In zh, this message translates to:
  /// **'三、你的行为'**
  String get termsSec3Title;

  /// No description provided for @termsSec3Body.
  ///
  /// In zh, this message translates to:
  /// **'你承诺合法使用本服务，不利用其存储、传播违法信息。你对存入的内容及其合法性负责；本应用仅为记录工具。'**
  String get termsSec3Body;

  /// No description provided for @termsSec4Title.
  ///
  /// In zh, this message translates to:
  /// **'四、知识产权'**
  String get termsSec4Title;

  /// No description provided for @termsSec4Body.
  ///
  /// In zh, this message translates to:
  /// **'本软件及相关知识产权归开发者所有。应用中开源部分遵循其各自的开源许可证。你存入的内容归你所有，我们不主张任何权利。'**
  String get termsSec4Body;

  /// No description provided for @termsSec5Title.
  ///
  /// In zh, this message translates to:
  /// **'五、数据与备份'**
  String get termsSec5Title;

  /// No description provided for @termsSec5Body.
  ///
  /// In zh, this message translates to:
  /// **'你的数据归你所有，可随时在应用内导出。我们建议你定期备份。因设备丢失、系统故障或口令遗失导致的数据损失，在法律允许范围内我们不承担责任。'**
  String get termsSec5Body;

  /// No description provided for @termsSec6Title.
  ///
  /// In zh, this message translates to:
  /// **'六、免责声明'**
  String get termsSec6Title;

  /// No description provided for @termsSec6Body.
  ///
  /// In zh, this message translates to:
  /// **'服务按「现状」提供。健康域的记录与提醒仅为信息整理，不构成任何医疗建议或诊断——健康决策请咨询专业医师。在法律允许的最大范围内，我们不对间接损失承担责任。'**
  String get termsSec6Body;

  /// No description provided for @termsSec7Title.
  ///
  /// In zh, this message translates to:
  /// **'七、服务变更与终止'**
  String get termsSec7Title;

  /// No description provided for @termsSec7Body.
  ///
  /// In zh, this message translates to:
  /// **'服务可能随版本迭代调整或终止。如终止官方托管服务，我们将提前通知并提供数据导出途径；你也可随时迁移至自己部署的服务器。'**
  String get termsSec7Body;

  /// No description provided for @termsSec8Title.
  ///
  /// In zh, this message translates to:
  /// **'八、法律适用与联系'**
  String get termsSec8Title;

  /// No description provided for @termsSec8Body.
  ///
  /// In zh, this message translates to:
  /// **'本协议适用中华人民共和国法律。对本协议或服务有任何疑问，请通过 support@abscondix.com 联系我们。'**
  String get termsSec8Body;

  /// No description provided for @helpLicenses.
  ///
  /// In zh, this message translates to:
  /// **'开源许可证'**
  String get helpLicenses;

  /// No description provided for @helpChecking.
  ///
  /// In zh, this message translates to:
  /// **'正在检查更新…'**
  String get helpChecking;

  /// No description provided for @iosUpdateHint.
  ///
  /// In zh, this message translates to:
  /// **'iOS 版暂不支持应用内更新。开发阶段请连接 Mac 重新安装新版；正式上架 App Store 后，将支持通过商店更新。'**
  String get iosUpdateHint;

  /// No description provided for @iosUpdateGoStore.
  ///
  /// In zh, this message translates to:
  /// **'前往 App Store 更新'**
  String get iosUpdateGoStore;

  /// No description provided for @updStart.
  ///
  /// In zh, this message translates to:
  /// **'开始下载'**
  String get updStart;

  /// No description provided for @updBrowserDownload.
  ///
  /// In zh, this message translates to:
  /// **'用浏览器下载'**
  String get updBrowserDownload;

  /// No description provided for @updLater.
  ///
  /// In zh, this message translates to:
  /// **'以后再说'**
  String get updLater;

  /// No description provided for @updCancelDl.
  ///
  /// In zh, this message translates to:
  /// **'取消下载'**
  String get updCancelDl;

  /// No description provided for @updDownloading.
  ///
  /// In zh, this message translates to:
  /// **'下载中'**
  String get updDownloading;

  /// No description provided for @updVerifying.
  ///
  /// In zh, this message translates to:
  /// **'校验中…（SHA256）'**
  String get updVerifying;

  /// No description provided for @updReady.
  ///
  /// In zh, this message translates to:
  /// **'下载完成、校验通过，可以安装'**
  String get updReady;

  /// No description provided for @updInstall.
  ///
  /// In zh, this message translates to:
  /// **'安装'**
  String get updInstall;

  /// No description provided for @updNeedGrant.
  ///
  /// In zh, this message translates to:
  /// **'需要先允许本应用安装未知应用（系统设置，仅授权一次），开启后回来点「安装」'**
  String get updNeedGrant;

  /// No description provided for @updGoSettings.
  ///
  /// In zh, this message translates to:
  /// **'去开启'**
  String get updGoSettings;

  /// No description provided for @updVerifyFail.
  ///
  /// In zh, this message translates to:
  /// **'安装包校验失败（SHA256 不符），文件已删除，请稍后重试'**
  String get updVerifyFail;

  /// No description provided for @updNoSha.
  ///
  /// In zh, this message translates to:
  /// **'服务器未提供安装包校验值（SHA256），已拒绝安装'**
  String get updNoSha;

  /// No description provided for @updDownloadFail.
  ///
  /// In zh, this message translates to:
  /// **'下载失败：{reason}'**
  String updDownloadFail(Object reason);

  /// No description provided for @updWebHint.
  ///
  /// In zh, this message translates to:
  /// **'已打开浏览器下载，完成后请自行安装'**
  String get updWebHint;

  /// No description provided for @helpUpdateAvailable.
  ///
  /// In zh, this message translates to:
  /// **'发现新版本 {version}'**
  String helpUpdateAvailable(Object version);

  /// No description provided for @helpUpdateUpToDate.
  ///
  /// In zh, this message translates to:
  /// **'已是最新版本（{version}）'**
  String helpUpdateUpToDate(Object version);

  /// No description provided for @helpUpdateNotes.
  ///
  /// In zh, this message translates to:
  /// **'更新说明'**
  String get helpUpdateNotes;

  /// No description provided for @helpUpdateNoInfo.
  ///
  /// In zh, this message translates to:
  /// **'暂时无法获取更新信息，请稍后再试'**
  String get helpUpdateNoInfo;

  /// No description provided for @helpUpdateNoServer.
  ///
  /// In zh, this message translates to:
  /// **'未配置服务器地址，请先在 管理→账号 完成配置'**
  String get helpUpdateNoServer;

  /// No description provided for @helpUpdateFetchFail.
  ///
  /// In zh, this message translates to:
  /// **'无法从 {base} 获取版本信息，请稍后再试'**
  String helpUpdateFetchFail(Object base);

  /// No description provided for @helpCurrentVersion.
  ///
  /// In zh, this message translates to:
  /// **'当前版本：{version}'**
  String helpCurrentVersion(Object version);

  /// No description provided for @helpLatestVersion.
  ///
  /// In zh, this message translates to:
  /// **'最新版本：{version}（安装包）'**
  String helpLatestVersion(Object version);

  /// No description provided for @helpApkVersion.
  ///
  /// In zh, this message translates to:
  /// **'安装包版本：{version}'**
  String helpApkVersion(Object version);

  /// No description provided for @helpLocalNewer.
  ///
  /// In zh, this message translates to:
  /// **'当前版本较安装包更新（本地或内测构建，无需下载）'**
  String get helpLocalNewer;

  /// No description provided for @aboutTitle.
  ///
  /// In zh, this message translates to:
  /// **'关于'**
  String get aboutTitle;

  /// No description provided for @aboutAppName.
  ///
  /// In zh, this message translates to:
  /// **'Abscondix'**
  String get aboutAppName;

  /// No description provided for @aboutVersion.
  ///
  /// In zh, this message translates to:
  /// **'版本'**
  String get aboutVersion;

  /// No description provided for @aboutBuild.
  ///
  /// In zh, this message translates to:
  /// **'构建'**
  String get aboutBuild;

  /// No description provided for @aboutServer.
  ///
  /// In zh, this message translates to:
  /// **'服务器'**
  String get aboutServer;

  /// No description provided for @aboutE2ee.
  ///
  /// In zh, this message translates to:
  /// **'端到端加密'**
  String get aboutE2ee;

  /// No description provided for @aboutE2eeOn.
  ///
  /// In zh, this message translates to:
  /// **'已启用'**
  String get aboutE2eeOn;

  /// No description provided for @aboutE2eeOff.
  ///
  /// In zh, this message translates to:
  /// **'未启用'**
  String get aboutE2eeOff;

  /// No description provided for @helpDocIntroTitle.
  ///
  /// In zh, this message translates to:
  /// **'快速上手'**
  String get helpDocIntroTitle;

  /// No description provided for @helpDocIntroBody.
  ///
  /// In zh, this message translates to:
  /// **'打开即用，数据默认只在本机。底部标签：记账 / 物品 / 健康 / 日程 / 管理；右下「＋」直接记一笔，角标可加物品、记健康、建日程。'**
  String get helpDocIntroBody;

  /// No description provided for @helpDocLedgerTitle.
  ///
  /// In zh, this message translates to:
  /// **'记账'**
  String get helpDocLedgerTitle;

  /// No description provided for @helpDocLedgerBody.
  ///
  /// In zh, this message translates to:
  /// **'多账本、两级分类、收入/支出/转账/期初/调整；可导入支付宝/微信/钱迹/随手记/京东账单 CSV，收据可拍照识别。金额精确到分，历史流水只追加不篡改。'**
  String get helpDocLedgerBody;

  /// No description provided for @helpDocItemsTitle.
  ///
  /// In zh, this message translates to:
  /// **'物品'**
  String get helpDocItemsTitle;

  /// No description provided for @helpDocItemsBody.
  ///
  /// In zh, this message translates to:
  /// **'登记实物与虚拟物品：分类树、位置词典、保修与保单提醒、订阅识别；照片端到端加密后随云同步。'**
  String get helpDocItemsBody;

  /// No description provided for @helpDocHealthTitle.
  ///
  /// In zh, this message translates to:
  /// **'健康档案'**
  String get helpDocHealthTitle;

  /// No description provided for @helpDocHealthBody.
  ///
  /// In zh, this message translates to:
  /// **'记录就诊、体检、用药、指标，支持证件照片与复诊日程联动；首次使用需确认知情同意。'**
  String get helpDocHealthBody;

  /// No description provided for @helpDocScheduleTitle.
  ///
  /// In zh, this message translates to:
  /// **'日程与提醒'**
  String get helpDocScheduleTitle;

  /// No description provided for @helpDocScheduleBody.
  ///
  /// In zh, this message translates to:
  /// **'列表视图（逾期/今日/未来/完成分组）、重复规则、完成打卡；到点推送通知（可选铃声）。'**
  String get helpDocScheduleBody;

  /// No description provided for @helpDocVaultTitle.
  ///
  /// In zh, this message translates to:
  /// **'保险库'**
  String get helpDocVaultTitle;

  /// No description provided for @helpDocVaultBody.
  ///
  /// In zh, this message translates to:
  /// **'保存密码、证件、TOTP 动态码、银行卡、SSH 密钥；TOTP 全程端上计算，密钥不出设备。'**
  String get helpDocVaultBody;

  /// No description provided for @helpDocAccountsTitle.
  ///
  /// In zh, this message translates to:
  /// **'账户与货币'**
  String get helpDocAccountsTitle;

  /// No description provided for @helpDocAccountsBody.
  ///
  /// In zh, this message translates to:
  /// **'管理多账户与币种：转账、余额时点、汇率折算；金额以最小货币单位存储。'**
  String get helpDocAccountsBody;

  /// No description provided for @helpDocSyncTitle.
  ///
  /// In zh, this message translates to:
  /// **'同步与端到端加密'**
  String get helpDocSyncTitle;

  /// No description provided for @helpDocSyncBody.
  ///
  /// In zh, this message translates to:
  /// **'默认离线可用。启用端到端加密后，上传服务器的内容全程密文（服务器看不到明文）；主口令与恢复码请妥善保管，主口令遗忘可用恢复码重设。'**
  String get helpDocSyncBody;

  /// No description provided for @helpDocFamilyTitle.
  ///
  /// In zh, this message translates to:
  /// **'家庭共享与数据主权'**
  String get helpDocFamilyTitle;

  /// No description provided for @helpDocFamilyBody.
  ///
  /// In zh, this message translates to:
  /// **'可创建家庭组，按整域/类别/单条共享账本、物品、日程与照片；导出、导入、回收站、审计在「管理 → 数据管理」。'**
  String get helpDocFamilyBody;

  /// No description provided for @helpPrivIntroTitle.
  ///
  /// In zh, this message translates to:
  /// **'总则'**
  String get helpPrivIntroTitle;

  /// No description provided for @helpPrivIntroBody.
  ///
  /// In zh, this message translates to:
  /// **'Abscondix坚持数据最小化与隐私优先：能不采集就不采集，能在本机处理就不出网。'**
  String get helpPrivIntroBody;

  /// No description provided for @helpPrivCollectTitle.
  ///
  /// In zh, this message translates to:
  /// **'我们收集什么'**
  String get helpPrivCollectTitle;

  /// No description provided for @helpPrivCollectBody.
  ///
  /// In zh, this message translates to:
  /// **'默认仅在你主动注册并启用同步时，向官方托管服务器上传端到端加密后的密文；服务器无法解密内容。本 App 无第三方统计或广告 SDK。'**
  String get helpPrivCollectBody;

  /// No description provided for @helpPrivLocalTitle.
  ///
  /// In zh, this message translates to:
  /// **'本机数据'**
  String get helpPrivLocalTitle;

  /// No description provided for @helpPrivLocalBody.
  ///
  /// In zh, this message translates to:
  /// **'数据保存在本机数据库；开启全库加密后以密文落盘。你可随时在「数据管理」导出或清空。'**
  String get helpPrivLocalBody;

  /// No description provided for @helpPrivCloudTitle.
  ///
  /// In zh, this message translates to:
  /// **'云端与账号'**
  String get helpPrivCloudTitle;

  /// No description provided for @helpPrivCloudBody.
  ///
  /// In zh, this message translates to:
  /// **'账号令牌与主口令用于识别账号、解密数据；主口令不离开设备（仅本地派生密钥）。反馈邮件仅在你主动发送时由客服邮箱接收，不经同步服务器。'**
  String get helpPrivCloudBody;

  /// No description provided for @helpPrivThirdTitle.
  ///
  /// In zh, this message translates to:
  /// **'第三方与共享'**
  String get helpPrivThirdTitle;

  /// No description provided for @helpPrivThirdBody.
  ///
  /// In zh, this message translates to:
  /// **'不向任何第三方出售或共享你的数据；家庭共享仅限你主动加入的组成员可见。'**
  String get helpPrivThirdBody;

  /// No description provided for @helpPrivOcrTitle.
  ///
  /// In zh, this message translates to:
  /// **'识别质量反馈'**
  String get helpPrivOcrTitle;

  /// No description provided for @helpPrivOcrBody.
  ///
  /// In zh, this message translates to:
  /// **'拍照识别在你的设备上完成，识别内容不自动上传。若你主动通过「识别不准？反馈改进」发送反馈邮件，邮件内容（含你附上的单据照片）将由官方读取，仅用于改进识别算法；发送前你可在邮件客户端中查看或删除附件。'**
  String get helpPrivOcrBody;

  /// No description provided for @helpPrivRightsTitle.
  ///
  /// In zh, this message translates to:
  /// **'你的权利'**
  String get helpPrivRightsTitle;

  /// No description provided for @helpPrivRightsBody.
  ///
  /// In zh, this message translates to:
  /// **'你可随时导出、修改、删除数据或注销账号（服务器数据一并清除）。'**
  String get helpPrivRightsBody;

  /// No description provided for @helpPrivContactTitle.
  ///
  /// In zh, this message translates to:
  /// **'联系我们'**
  String get helpPrivContactTitle;

  /// No description provided for @helpPrivContactBody.
  ///
  /// In zh, this message translates to:
  /// **'隐私相关问题请通过「反馈」入口联系我们。'**
  String get helpPrivContactBody;

  /// No description provided for @exportRun.
  ///
  /// In zh, this message translates to:
  /// **'导出'**
  String get exportRun;

  /// No description provided for @exportReadyHint.
  ///
  /// In zh, this message translates to:
  /// **'点击「导出」生成本地文件'**
  String get exportReadyHint;

  /// No description provided for @exportDone.
  ///
  /// In zh, this message translates to:
  /// **'导出完成'**
  String get exportDone;

  /// No description provided for @exportFileName.
  ///
  /// In zh, this message translates to:
  /// **'文件名'**
  String get exportFileName;

  /// No description provided for @exportFileSize.
  ///
  /// In zh, this message translates to:
  /// **'大小'**
  String get exportFileSize;

  /// No description provided for @exportRowCount.
  ///
  /// In zh, this message translates to:
  /// **'行数'**
  String get exportRowCount;

  /// No description provided for @exportSavedTo.
  ///
  /// In zh, this message translates to:
  /// **'保存位置'**
  String get exportSavedTo;

  /// No description provided for @exportJsonNote.
  ///
  /// In zh, this message translates to:
  /// **'数据包为完整备份：保留全部字段与软删记录，可解压查看或随时在导入页恢复。'**
  String get exportJsonNote;

  /// No description provided for @exportCsvNote.
  ///
  /// In zh, this message translates to:
  /// **'CSV 为便携格式：仅收支流水可回读；转账/调整行仅供对账查看。完整备份请用 JSON。'**
  String get exportCsvNote;

  /// No description provided for @exportAuditNote.
  ///
  /// In zh, this message translates to:
  /// **'本次导出已记入本地审计日志（管理页 → 导出审计）。'**
  String get exportAuditNote;

  /// No description provided for @exportAuditTitle.
  ///
  /// In zh, this message translates to:
  /// **'导出审计'**
  String get exportAuditTitle;

  /// No description provided for @exportAuditEmpty.
  ///
  /// In zh, this message translates to:
  /// **'还没有数据出口记录'**
  String get exportAuditEmpty;

  /// No description provided for @exportClearAudit.
  ///
  /// In zh, this message translates to:
  /// **'清除全部记录'**
  String get exportClearAudit;

  /// No description provided for @exportClearConfirm.
  ///
  /// In zh, this message translates to:
  /// **'清除全部导出审计记录？'**
  String get exportClearConfirm;

  /// No description provided for @e2eeOn.
  ///
  /// In zh, this message translates to:
  /// **'已启用'**
  String get e2eeOn;

  /// No description provided for @e2eeEnableBtn.
  ///
  /// In zh, this message translates to:
  /// **'设置主口令并启用'**
  String get e2eeEnableBtn;

  /// No description provided for @e2eeChangePassBtn.
  ///
  /// In zh, this message translates to:
  /// **'修改口令'**
  String get e2eeChangePassBtn;

  /// No description provided for @accRecoveryEntry.
  ///
  /// In zh, this message translates to:
  /// **'恢复码'**
  String get accRecoveryEntry;

  /// No description provided for @accNewDeviceLogin.
  ///
  /// In zh, this message translates to:
  /// **'新设备登录'**
  String get accNewDeviceLogin;

  /// No description provided for @accRecoveryStatus.
  ///
  /// In zh, this message translates to:
  /// **'恢复码'**
  String get accRecoveryStatus;

  /// No description provided for @accRecoveryOn.
  ///
  /// In zh, this message translates to:
  /// **'已生成'**
  String get accRecoveryOn;

  /// No description provided for @accRecoveryOnHint.
  ///
  /// In zh, this message translates to:
  /// **'已生成，无法查看；点按可重新生成'**
  String get accRecoveryOnHint;

  /// No description provided for @accRecoveryCannotView.
  ///
  /// In zh, this message translates to:
  /// **'恢复码只在生成时显示一次；服务器只保存加密信封，任何设备（包括生成它的设备）之后都无法查看。'**
  String get accRecoveryCannotView;

  /// No description provided for @accRecoveryOff.
  ///
  /// In zh, this message translates to:
  /// **'未生成'**
  String get accRecoveryOff;

  /// No description provided for @accRecoveryOffHint.
  ///
  /// In zh, this message translates to:
  /// **'尚未生成恢复码；主口令丢失时将无法找回数据，建议现在生成。'**
  String get accRecoveryOffHint;

  /// No description provided for @accRecoveryGenerate.
  ///
  /// In zh, this message translates to:
  /// **'生成恢复码'**
  String get accRecoveryGenerate;

  /// No description provided for @accRecoveryRegenerate.
  ///
  /// In zh, this message translates to:
  /// **'重新生成恢复码'**
  String get accRecoveryRegenerate;

  /// No description provided for @accRecoveryRegenConfirm.
  ///
  /// In zh, this message translates to:
  /// **'重新生成后旧恢复码立即失效，确定继续？'**
  String get accRecoveryRegenConfirm;

  /// No description provided for @accRecoveryTitle.
  ///
  /// In zh, this message translates to:
  /// **'恢复码（请抄写）'**
  String get accRecoveryTitle;

  /// No description provided for @accRecoveryHint.
  ///
  /// In zh, this message translates to:
  /// **'恢复码只显示一次，请抄写并妥善保管；主口令丢失时可用它找回数据。'**
  String get accRecoveryHint;

  /// No description provided for @accRecoveryCopy.
  ///
  /// In zh, this message translates to:
  /// **'复制'**
  String get accRecoveryCopy;

  /// No description provided for @accRecoveryCopied.
  ///
  /// In zh, this message translates to:
  /// **'已复制'**
  String get accRecoveryCopied;

  /// No description provided for @accRecoveryDone.
  ///
  /// In zh, this message translates to:
  /// **'我已抄录'**
  String get accRecoveryDone;

  /// No description provided for @accRecoveryVerify.
  ///
  /// In zh, this message translates to:
  /// **'验证抄录'**
  String get accRecoveryVerify;

  /// No description provided for @accRecoveryVerifyTitle.
  ///
  /// In zh, this message translates to:
  /// **'验证恢复码'**
  String get accRecoveryVerifyTitle;

  /// No description provided for @accRecoveryVerifyHint.
  ///
  /// In zh, this message translates to:
  /// **'按顺序重新输入 12 个词；可选，仅用于确认抄录无误。'**
  String get accRecoveryVerifyHint;

  /// No description provided for @accRecoveryVerifyOk.
  ///
  /// In zh, this message translates to:
  /// **'恢复码验证通过'**
  String get accRecoveryVerifyOk;

  /// No description provided for @accRecoveryVerifyFail.
  ///
  /// In zh, this message translates to:
  /// **'恢复码不一致，请检查后重试'**
  String get accRecoveryVerifyFail;

  /// No description provided for @accRecoveryUse.
  ///
  /// In zh, this message translates to:
  /// **'用恢复码恢复'**
  String get accRecoveryUse;

  /// No description provided for @accRecoveryUseHint.
  ///
  /// In zh, this message translates to:
  /// **'输入 12 个词，然后设置新主口令。'**
  String get accRecoveryUseHint;

  /// No description provided for @accRecoveryCodeLabel.
  ///
  /// In zh, this message translates to:
  /// **'恢复码（12 词）'**
  String get accRecoveryCodeLabel;

  /// No description provided for @accRecoveryNewPass.
  ///
  /// In zh, this message translates to:
  /// **'新主口令（至少 8 字符）'**
  String get accRecoveryNewPass;

  /// No description provided for @accRecoveryNewPassConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确认新主口令'**
  String get accRecoveryNewPassConfirm;

  /// No description provided for @accRecoveryPassMismatch.
  ///
  /// In zh, this message translates to:
  /// **'两次输入的主口令不一致'**
  String get accRecoveryPassMismatch;

  /// No description provided for @accRecoveryRestored.
  ///
  /// In zh, this message translates to:
  /// **'恢复成功，已设置新主口令'**
  String get accRecoveryRestored;

  /// No description provided for @accRecoveryNeedPass.
  ///
  /// In zh, this message translates to:
  /// **'输入当前主口令以生成恢复码'**
  String get accRecoveryNeedPass;

  /// No description provided for @accRecoveryUploadWarn.
  ///
  /// In zh, this message translates to:
  /// **'恢复码未上传 server，请在账号页重试'**
  String get accRecoveryUploadWarn;

  /// No description provided for @e2eePassLabel.
  ///
  /// In zh, this message translates to:
  /// **'主口令（至少 8 字符）'**
  String get e2eePassLabel;

  /// No description provided for @e2eeNewPassLabel.
  ///
  /// In zh, this message translates to:
  /// **'新口令（至少 8 字符）'**
  String get e2eeNewPassLabel;

  /// No description provided for @e2eeOldPassLabel.
  ///
  /// In zh, this message translates to:
  /// **'当前口令'**
  String get e2eeOldPassLabel;

  /// No description provided for @e2eePassConfirmLabel.
  ///
  /// In zh, this message translates to:
  /// **'再输一遍确认'**
  String get e2eePassConfirmLabel;

  /// No description provided for @e2eeEnableDesc.
  ///
  /// In zh, this message translates to:
  /// **'启用后，服务器只保存密文与同步元数据（时间/软删标记），看不到任何数据内容。启用后自动生成 12 词恢复码，请抄写保存；主口令丢失可用恢复码重设。'**
  String get e2eeEnableDesc;

  /// No description provided for @e2eePassChanged.
  ///
  /// In zh, this message translates to:
  /// **'口令已修改（数据未重加密，信封重包裹）'**
  String get e2eePassChanged;

  /// No description provided for @syncE2eeKeyMissing.
  ///
  /// In zh, this message translates to:
  /// **'加密未就绪，请先恢复主口令'**
  String get syncE2eeKeyMissing;

  /// No description provided for @syncPlaintextDisabled.
  ///
  /// In zh, this message translates to:
  /// **'明文同步已关闭：请先在下方「端到端加密」启用主口令，再同步（数据将端到端加密）'**
  String get syncPlaintextDisabled;

  /// No description provided for @bkNeedKeyTitle.
  ///
  /// In zh, this message translates to:
  /// **'恢复加密'**
  String get bkNeedKeyTitle;

  /// No description provided for @bkNeedKeyBody.
  ///
  /// In zh, this message translates to:
  /// **'解密云备份需要主口令（口令只在本机使用，不会上传）。'**
  String get bkNeedKeyBody;

  /// No description provided for @manageGroupLedger.
  ///
  /// In zh, this message translates to:
  /// **'记账'**
  String get manageGroupLedger;

  /// No description provided for @dataImportTitle.
  ///
  /// In zh, this message translates to:
  /// **'导入'**
  String get dataImportTitle;

  /// No description provided for @dataImportTile.
  ///
  /// In zh, this message translates to:
  /// **'导入数据'**
  String get dataImportTile;

  /// No description provided for @dataImportSub.
  ///
  /// In zh, this message translates to:
  /// **'Abscondix 数据库（JSON/ZIP/XLSX）——备份恢复与迁移'**
  String get dataImportSub;

  /// No description provided for @dataExportTitle.
  ///
  /// In zh, this message translates to:
  /// **'导出'**
  String get dataExportTitle;

  /// No description provided for @accQuotaManage.
  ///
  /// In zh, this message translates to:
  /// **'会员配额'**
  String get accQuotaManage;

  /// No description provided for @accStatusServer.
  ///
  /// In zh, this message translates to:
  /// **'服务器'**
  String get accStatusServer;

  /// No description provided for @accStatusUser.
  ///
  /// In zh, this message translates to:
  /// **'用户'**
  String get accStatusUser;

  /// No description provided for @accStatusSync.
  ///
  /// In zh, this message translates to:
  /// **'同步'**
  String get accStatusSync;

  /// No description provided for @accStatusE2ee.
  ///
  /// In zh, this message translates to:
  /// **'加密'**
  String get accStatusE2ee;

  /// No description provided for @accE2eeMismatch.
  ///
  /// In zh, this message translates to:
  /// **'部分加密数据无法解开'**
  String get accE2eeMismatch;

  /// No description provided for @accE2eeMismatchHint.
  ///
  /// In zh, this message translates to:
  /// **'本机解不开服务器上的 {n} 行数据，两种可能：① 这台设备是新设备、或你在其他设备改过主口令——点下方「输入主口令解锁」即可修复；② 这些是用更早主口令加密的旧数据——任何口令都解不开（数据本身无异常，其余数据不受影响），可点「忽略旧数据」不再提示。'**
  String accE2eeMismatchHint(Object n);

  /// No description provided for @accE2eeRecoverBtn.
  ///
  /// In zh, this message translates to:
  /// **'输入主口令解锁'**
  String get accE2eeRecoverBtn;

  /// No description provided for @accE2eeRecoverTitle.
  ///
  /// In zh, this message translates to:
  /// **'输入主口令'**
  String get accE2eeRecoverTitle;

  /// No description provided for @accE2eeRecoverHint.
  ///
  /// In zh, this message translates to:
  /// **'输入本账号的主口令（首次启用加密时设置的那个）。输入后本机会重新生成解密密钥；本机原有密钥解不开时，自动改用服务器上保存的密钥封包。'**
  String get accE2eeRecoverHint;

  /// No description provided for @accE2eeRecoverDone.
  ///
  /// In zh, this message translates to:
  /// **'已解锁，正在同步…'**
  String get accE2eeRecoverDone;

  /// No description provided for @accStatusTier.
  ///
  /// In zh, this message translates to:
  /// **'档位'**
  String get accStatusTier;

  /// No description provided for @accStatusUsage.
  ///
  /// In zh, this message translates to:
  /// **'总用量'**
  String get accStatusUsage;

  /// No description provided for @accStatusQuota.
  ///
  /// In zh, this message translates to:
  /// **'配额'**
  String get accStatusQuota;

  /// No description provided for @entQuotaUnlimited.
  ///
  /// In zh, this message translates to:
  /// **'不限'**
  String get entQuotaUnlimited;

  /// No description provided for @entQuotaGb.
  ///
  /// In zh, this message translates to:
  /// **'{gb} GB'**
  String entQuotaGb(Object gb);

  /// No description provided for @e2eeEnabledToast.
  ///
  /// In zh, this message translates to:
  /// **'端到端加密已启用'**
  String get e2eeEnabledToast;

  /// No description provided for @entSection.
  ///
  /// In zh, this message translates to:
  /// **'会员与配额'**
  String get entSection;

  /// No description provided for @entTierFree.
  ///
  /// In zh, this message translates to:
  /// **'免费版'**
  String get entTierFree;

  /// No description provided for @entTierPro.
  ///
  /// In zh, this message translates to:
  /// **'Pro'**
  String get entTierPro;

  /// No description provided for @entTierFounder.
  ///
  /// In zh, this message translates to:
  /// **'创始会员'**
  String get entTierFounder;

  /// No description provided for @entQuotaLabel.
  ///
  /// In zh, this message translates to:
  /// **'存储容量：{gb} GB'**
  String entQuotaLabel(Object gb);

  /// No description provided for @entRestore.
  ///
  /// In zh, this message translates to:
  /// **'恢复购买'**
  String get entRestore;

  /// No description provided for @entReceiptLabel.
  ///
  /// In zh, this message translates to:
  /// **'官网收据（base64 票据）'**
  String get entReceiptLabel;

  /// No description provided for @entRestored.
  ///
  /// In zh, this message translates to:
  /// **'已恢复'**
  String get entRestored;

  /// No description provided for @entEditQuota.
  ///
  /// In zh, this message translates to:
  /// **'调整配额'**
  String get entEditQuota;

  /// No description provided for @entEditQuotaHint.
  ///
  /// In zh, this message translates to:
  /// **'设置自己的存储容量上限（整数 GB；留空取消）。密文、照片与云备份合并计量。'**
  String get entEditQuotaHint;

  /// No description provided for @entQuotaGbLabel.
  ///
  /// In zh, this message translates to:
  /// **'配额（GB）'**
  String get entQuotaGbLabel;

  /// No description provided for @entQuotaReset.
  ///
  /// In zh, this message translates to:
  /// **'恢复默认'**
  String get entQuotaReset;

  /// No description provided for @entPrivacyPromise.
  ///
  /// In zh, this message translates to:
  /// **'导出、加密、删除永远免费——隐私本体不进任何付费墙。'**
  String get entPrivacyPromise;

  /// No description provided for @bkSection.
  ///
  /// In zh, this message translates to:
  /// **'云备份（E2EE）'**
  String get bkSection;

  /// No description provided for @bkAuto.
  ///
  /// In zh, this message translates to:
  /// **'自动备份（每天一次，启动时检查）'**
  String get bkAuto;

  /// No description provided for @bkNever.
  ///
  /// In zh, this message translates to:
  /// **'从未备份'**
  String get bkNever;

  /// No description provided for @bkLast.
  ///
  /// In zh, this message translates to:
  /// **'上次备份：{time}'**
  String bkLast(Object time);

  /// No description provided for @bkBackupNow.
  ///
  /// In zh, this message translates to:
  /// **'立即备份'**
  String get bkBackupNow;

  /// No description provided for @bkRestore.
  ///
  /// In zh, this message translates to:
  /// **'从备份恢复…'**
  String get bkRestore;

  /// No description provided for @bkPrivacyNote.
  ///
  /// In zh, this message translates to:
  /// **'备份以端到端加密上传，服务器只见密文；恢复永不限配额。'**
  String get bkPrivacyNote;

  /// No description provided for @bkDone.
  ///
  /// In zh, this message translates to:
  /// **'备份完成：{kb} KB（清理旧版本 {pruned} 份）'**
  String bkDone(Object kb, Object pruned);

  /// No description provided for @bkQuotaTitle.
  ///
  /// In zh, this message translates to:
  /// **'存储容量已满'**
  String get bkQuotaTitle;

  /// No description provided for @bkQuotaBody.
  ///
  /// In zh, this message translates to:
  /// **'配额 {quota} GB，已用 {used} GB（密文/照片/备份合并计量）。升级档位或在会员中调整自设上限。'**
  String bkQuotaBody(Object quota, Object used);

  /// No description provided for @bkQuotaGoEnt.
  ///
  /// In zh, this message translates to:
  /// **'去会员与配额'**
  String get bkQuotaGoEnt;

  /// No description provided for @bkNoVersions.
  ///
  /// In zh, this message translates to:
  /// **'服务器上还没有备份版本'**
  String get bkNoVersions;

  /// No description provided for @bkPickVersion.
  ///
  /// In zh, this message translates to:
  /// **'选择要恢复的版本'**
  String get bkPickVersion;

  /// No description provided for @bkRestoreConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'恢复备份？'**
  String get bkRestoreConfirmTitle;

  /// No description provided for @bkRestoreConfirmBody.
  ///
  /// In zh, this message translates to:
  /// **'备份内容将合并进本地库（不删除现有数据；同名以更新时间新者胜）。'**
  String get bkRestoreConfirmBody;

  /// No description provided for @bkRestored.
  ///
  /// In zh, this message translates to:
  /// **'恢复完成：新增/更新 {n} 行'**
  String bkRestored(Object n);

  /// No description provided for @pvSection.
  ///
  /// In zh, this message translates to:
  /// **'隐私防线'**
  String get pvSection;

  /// No description provided for @pvBreachTitle.
  ///
  /// In zh, this message translates to:
  /// **'邮箱泄露查询（HIBP）'**
  String get pvBreachTitle;

  /// No description provided for @pvBreachDesc.
  ///
  /// In zh, this message translates to:
  /// **'泄露查询直连 haveibeenpwned.com（BYOK：使用你自己的 API key），Abscondix服务器不经手。查询由你手动触发，无后台轮询。'**
  String get pvBreachDesc;

  /// No description provided for @pvKeyOn.
  ///
  /// In zh, this message translates to:
  /// **'已配置 API key（查询直连 HIBP）'**
  String get pvKeyOn;

  /// No description provided for @pvKeyOff.
  ///
  /// In zh, this message translates to:
  /// **'未配置 HIBP API key——泄露查询不可用'**
  String get pvKeyOff;

  /// No description provided for @pvKeyLabel.
  ///
  /// In zh, this message translates to:
  /// **'HIBP API key'**
  String get pvKeyLabel;

  /// No description provided for @pvKeySave.
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get pvKeySave;

  /// No description provided for @pvKeyClear.
  ///
  /// In zh, this message translates to:
  /// **'清除'**
  String get pvKeyClear;

  /// No description provided for @pvKeyHint.
  ///
  /// In zh, this message translates to:
  /// **'key 在 haveibeenpwned.com/API/Key 申请（订阅 \$3.95/月起）；只存本机安全存储，查询从本设备直发 HIBP。'**
  String get pvKeyHint;

  /// No description provided for @pvNoKey.
  ///
  /// In zh, this message translates to:
  /// **'未配置 HIBP API key——请先在上方填入自有 key（申请指引见说明）'**
  String get pvNoKey;

  /// No description provided for @pvBreachMissingNoKey.
  ///
  /// In zh, this message translates to:
  /// **'本分未含泄露面（未配置 HIBP key）——配置后查询即可计入。'**
  String get pvBreachMissingNoKey;

  /// No description provided for @pvNotChecked.
  ///
  /// In zh, this message translates to:
  /// **'未检查——点击行开始'**
  String get pvNotChecked;

  /// No description provided for @pvBreachCount.
  ///
  /// In zh, this message translates to:
  /// **'出现于 {n} 次数据泄露'**
  String pvBreachCount(Object n);

  /// No description provided for @pvAddEmailLabel.
  ///
  /// In zh, this message translates to:
  /// **'添加邮箱'**
  String get pvAddEmailLabel;

  /// No description provided for @pvAdd.
  ///
  /// In zh, this message translates to:
  /// **'添加'**
  String get pvAdd;

  /// No description provided for @pvCheckAll.
  ///
  /// In zh, this message translates to:
  /// **'检查全部邮箱'**
  String get pvCheckAll;

  /// No description provided for @pvCheckFailed.
  ///
  /// In zh, this message translates to:
  /// **'查询失败：{msg}'**
  String pvCheckFailed(Object msg);

  /// No description provided for @pvQuizTitle.
  ///
  /// In zh, this message translates to:
  /// **'防护自评'**
  String get pvQuizTitle;

  /// No description provided for @pvQAuthCount.
  ///
  /// In zh, this message translates to:
  /// **'活跃的第三方授权数量（App/网站/设备）'**
  String get pvQAuthCount;

  /// No description provided for @pvQDeviceLevel.
  ///
  /// In zh, this message translates to:
  /// **'设备权限检查习惯'**
  String get pvQDeviceLevel;

  /// No description provided for @pvDevLevel0.
  ///
  /// In zh, this message translates to:
  /// **'从不检查'**
  String get pvDevLevel0;

  /// No description provided for @pvDevLevel1.
  ///
  /// In zh, this message translates to:
  /// **'偶尔检查'**
  String get pvDevLevel1;

  /// No description provided for @pvDevLevel2.
  ///
  /// In zh, this message translates to:
  /// **'出问题才检查'**
  String get pvDevLevel2;

  /// No description provided for @pvDevLevel3.
  ///
  /// In zh, this message translates to:
  /// **'定期检查权限'**
  String get pvDevLevel3;

  /// No description provided for @pvQEmail2fa.
  ///
  /// In zh, this message translates to:
  /// **'主邮箱已开启两步验证'**
  String get pvQEmail2fa;

  /// No description provided for @pvQPasswordManager.
  ///
  /// In zh, this message translates to:
  /// **'使用密码管理器'**
  String get pvQPasswordManager;

  /// No description provided for @pvQAutolock.
  ///
  /// In zh, this message translates to:
  /// **'设备自动锁屏已开启'**
  String get pvQAutolock;

  /// No description provided for @pvQBackupHabit.
  ///
  /// In zh, this message translates to:
  /// **'有定期备份习惯'**
  String get pvQBackupHabit;

  /// No description provided for @pvQPublicWifi.
  ///
  /// In zh, this message translates to:
  /// **'公共 WiFi 上谨慎处理敏感操作'**
  String get pvQPublicWifi;

  /// No description provided for @pvQBonus.
  ///
  /// In zh, this message translates to:
  /// **'Abscondix之外还有数据备份副本（+5）'**
  String get pvQBonus;

  /// No description provided for @pvCompute.
  ///
  /// In zh, this message translates to:
  /// **'计算隐私评分'**
  String get pvCompute;

  /// No description provided for @pvGradeExcellent.
  ///
  /// In zh, this message translates to:
  /// **'优秀'**
  String get pvGradeExcellent;

  /// No description provided for @pvGradeGood.
  ///
  /// In zh, this message translates to:
  /// **'良好'**
  String get pvGradeGood;

  /// No description provided for @pvGradePass.
  ///
  /// In zh, this message translates to:
  /// **'及格'**
  String get pvGradePass;

  /// No description provided for @pvGradeRisk.
  ///
  /// In zh, this message translates to:
  /// **'风险'**
  String get pvGradeRisk;

  /// No description provided for @pvCompare.
  ///
  /// In zh, this message translates to:
  /// **'上次 {last} 分 → 本次 {now} 分'**
  String pvCompare(Object last, Object now);

  /// No description provided for @pvMissing.
  ///
  /// In zh, this message translates to:
  /// **'本次未含：{dims}（其余维度权重已归一化）'**
  String pvMissing(Object dims);

  /// No description provided for @pvDimBreach.
  ///
  /// In zh, this message translates to:
  /// **'泄露面'**
  String get pvDimBreach;

  /// No description provided for @pvDimAuth.
  ///
  /// In zh, this message translates to:
  /// **'授权面'**
  String get pvDimAuth;

  /// No description provided for @pvDimDevice.
  ///
  /// In zh, this message translates to:
  /// **'设备面'**
  String get pvDimDevice;

  /// No description provided for @pvDimBehavior.
  ///
  /// In zh, this message translates to:
  /// **'行为面'**
  String get pvDimBehavior;

  /// No description provided for @pvRBreaches.
  ///
  /// In zh, this message translates to:
  /// **'邮箱出现在泄露库'**
  String get pvRBreaches;

  /// No description provided for @pvRHighRisk.
  ///
  /// In zh, this message translates to:
  /// **'含高危平台泄露'**
  String get pvRHighRisk;

  /// No description provided for @pvRAuth.
  ///
  /// In zh, this message translates to:
  /// **'活跃授权过多'**
  String get pvRAuth;

  /// No description provided for @pvRDevice.
  ///
  /// In zh, this message translates to:
  /// **'权限检查习惯不足'**
  String get pvRDevice;

  /// No description provided for @pvShareHint.
  ///
  /// In zh, this message translates to:
  /// **'截图分享你的隐私评分'**
  String get pvShareHint;

  /// No description provided for @importBill.
  ///
  /// In zh, this message translates to:
  /// **'导入数据（账单/Abscondix数据库）'**
  String get importBill;

  /// No description provided for @language.
  ///
  /// In zh, this message translates to:
  /// **'语言'**
  String get language;

  /// No description provided for @layoutLockedItem.
  ///
  /// In zh, this message translates to:
  /// **'必选项'**
  String get layoutLockedItem;

  /// No description provided for @bellPreview.
  ///
  /// In zh, this message translates to:
  /// **'试听'**
  String get bellPreview;

  /// No description provided for @signOutTitle.
  ///
  /// In zh, this message translates to:
  /// **'退出登录'**
  String get signOutTitle;

  /// No description provided for @signOutConfirm.
  ///
  /// In zh, this message translates to:
  /// **'退出登录会先与服务器确认同步状态：已同步则删除本机全部数据（服务器副本保留）；未同步可选择先锁定或仍退出（丢失未同步数据）。'**
  String get signOutConfirm;

  /// No description provided for @signOutSyncChecking.
  ///
  /// In zh, this message translates to:
  /// **'正在与服务器确认同步状态…'**
  String get signOutSyncChecking;

  /// No description provided for @signOutWipeConfirm.
  ///
  /// In zh, this message translates to:
  /// **'数据已同步到服务器。退出将删除本机全部数据（服务器副本保留）。在此设备重新使用需登录并同步。确定退出？'**
  String get signOutWipeConfirm;

  /// No description provided for @signOutUnsyncedBody.
  ///
  /// In zh, this message translates to:
  /// **'有数据尚未同步到服务器（同步失败或照片未传完）。现在退出将永久丢失这些数据。可以先锁定，待同步完成后再退出。'**
  String get signOutUnsyncedBody;

  /// No description provided for @signOutNoServerBody.
  ///
  /// In zh, this message translates to:
  /// **'未配置同步服务器，本机数据没有云端副本。现在退出将永久丢失全部数据。可以先锁定，配置同步后再退出。'**
  String get signOutNoServerBody;

  /// No description provided for @signOutLockBtn.
  ///
  /// In zh, this message translates to:
  /// **'先锁定（保留数据）'**
  String get signOutLockBtn;

  /// No description provided for @signOutLockedToast.
  ///
  /// In zh, this message translates to:
  /// **'已锁定，数据保留；下次同步成功后可再退出'**
  String get signOutLockedToast;

  /// No description provided for @signOutExitAnywayBtn.
  ///
  /// In zh, this message translates to:
  /// **'仍要退出（丢失未同步数据）'**
  String get signOutExitAnywayBtn;

  /// No description provided for @signOutLoseConfirm.
  ///
  /// In zh, this message translates to:
  /// **'未同步的数据将永久丢失且无法恢复。确定仍要退出？'**
  String get signOutLoseConfirm;

  /// No description provided for @gateRecoverWithCode.
  ///
  /// In zh, this message translates to:
  /// **'用恢复码解锁（忘记主口令时）'**
  String get gateRecoverWithCode;

  /// No description provided for @accRecoveryVerifyFailRetryTitle.
  ///
  /// In zh, this message translates to:
  /// **'验证未通过'**
  String get accRecoveryVerifyFailRetryTitle;

  /// No description provided for @accRecoveryVerifyFailRetry.
  ///
  /// In zh, this message translates to:
  /// **'恢复码不一致——可能是抄录有误。要再显示一次核对吗？'**
  String get accRecoveryVerifyFailRetry;

  /// No description provided for @accRecoveryVerifyReshow.
  ///
  /// In zh, this message translates to:
  /// **'重新显示'**
  String get accRecoveryVerifyReshow;

  /// No description provided for @screenshotAllowTitle.
  ///
  /// In zh, this message translates to:
  /// **'允许截屏'**
  String get screenshotAllowTitle;

  /// No description provided for @screenshotAllowSub.
  ///
  /// In zh, this message translates to:
  /// **'默认关闭：Android 截屏录屏被屏蔽；iOS 录屏时显示遮罩。开启后内容可被截取/录制（保险库明文期间仍强制屏蔽）。'**
  String get screenshotAllowSub;

  /// No description provided for @accSwitchUseRecovery.
  ///
  /// In zh, this message translates to:
  /// **'忘记主口令？用恢复码恢复'**
  String get accSwitchUseRecovery;

  /// No description provided for @accSwitchNeedUrlToken.
  ///
  /// In zh, this message translates to:
  /// **'恢复码路径需先填写服务器地址与账号令牌'**
  String get accSwitchNeedUrlToken;

  /// No description provided for @accSwitchRecovered.
  ///
  /// In zh, this message translates to:
  /// **'已用恢复码恢复并设置新主口令'**
  String get accSwitchRecovered;

  /// No description provided for @screenCaptureMask.
  ///
  /// In zh, this message translates to:
  /// **'屏幕录制中——内容已隐藏保护，停止录屏后自动恢复'**
  String get screenCaptureMask;

  /// No description provided for @wipeLocalTitle.
  ///
  /// In zh, this message translates to:
  /// **'恢复出厂'**
  String get wipeLocalTitle;

  /// No description provided for @wipeLocalDone.
  ///
  /// In zh, this message translates to:
  /// **'已恢复出厂状态'**
  String get wipeLocalDone;

  /// No description provided for @wipeInProgress.
  ///
  /// In zh, this message translates to:
  /// **'正在清除本机数据，请稍候…'**
  String get wipeInProgress;

  /// No description provided for @wipeFailed.
  ///
  /// In zh, this message translates to:
  /// **'清除失败：{e}\n请重试（不会保留部分状态）'**
  String wipeFailed(Object e);

  /// No description provided for @wipeLocalFailed.
  ///
  /// In zh, this message translates to:
  /// **'恢复出厂失败：{err}'**
  String wipeLocalFailed(Object err);

  /// No description provided for @regPartialTitle.
  ///
  /// In zh, this message translates to:
  /// **'账号已创建，加密未启用'**
  String get regPartialTitle;

  /// No description provided for @regPartialBody.
  ///
  /// In zh, this message translates to:
  /// **'注册未完成：{err}\n\n你的账号已创建（令牌已保存），但端到端加密未启用。请在账号管理中点「设置主口令并启用」完成启用后再使用；在完成前，设备迁移二维码不可用。'**
  String regPartialBody(Object err);

  /// No description provided for @cfgQrNeedE2ee.
  ///
  /// In zh, this message translates to:
  /// **'加密未启用，迁移二维码不可用——请先在「设置主口令并启用」完成启用'**
  String get cfgQrNeedE2ee;

  /// No description provided for @layoutUseDefault.
  ///
  /// In zh, this message translates to:
  /// **'默认布局'**
  String get layoutUseDefault;

  /// No description provided for @catTabExamKinds.
  ///
  /// In zh, this message translates to:
  /// **'检查种类'**
  String get catTabExamKinds;

  /// No description provided for @catTabMetricKinds.
  ///
  /// In zh, this message translates to:
  /// **'指标种类'**
  String get catTabMetricKinds;

  /// No description provided for @kindListAdd.
  ///
  /// In zh, this message translates to:
  /// **'新建种类'**
  String get kindListAdd;

  /// No description provided for @kindRemoveTitle.
  ///
  /// In zh, this message translates to:
  /// **'删除种类'**
  String get kindRemoveTitle;

  /// No description provided for @kindDeleteAction.
  ///
  /// In zh, this message translates to:
  /// **'删除'**
  String get kindDeleteAction;

  /// No description provided for @kindRemoveConfirm.
  ///
  /// In zh, this message translates to:
  /// **'删除后表单下拉不再出现该选项；历史记录仍显示原值。确定删除？'**
  String get kindRemoveConfirm;

  /// No description provided for @kindListHint.
  ///
  /// In zh, this message translates to:
  /// **'种类字典（跨端同步）：新增后即可在对应表单下拉选择。'**
  String get kindListHint;

  /// No description provided for @kindIdSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'标识 {id}（重命名不影响已存记录）'**
  String kindIdSubtitle(Object id);

  /// No description provided for @kindNewNameLabel.
  ///
  /// In zh, this message translates to:
  /// **'新名称'**
  String get kindNewNameLabel;

  /// No description provided for @catTabLocations.
  ///
  /// In zh, this message translates to:
  /// **'位置'**
  String get catTabLocations;

  /// No description provided for @locAddRoom.
  ///
  /// In zh, this message translates to:
  /// **'新建房间'**
  String get locAddRoom;

  /// No description provided for @locAddSpot.
  ///
  /// In zh, this message translates to:
  /// **'新建收纳建议'**
  String get locAddSpot;

  /// No description provided for @locAddSpotOf.
  ///
  /// In zh, this message translates to:
  /// **'在「{room}」下新建收纳'**
  String locAddSpotOf(Object room);

  /// No description provided for @locRemoveRoom.
  ///
  /// In zh, this message translates to:
  /// **'删除房间'**
  String get locRemoveRoom;

  /// No description provided for @locRemoveRoomConfirm.
  ///
  /// In zh, this message translates to:
  /// **'删除房间「{room}」将同时移除其全部收纳建议（不影响已录入物品的位置值）。确定？'**
  String locRemoveRoomConfirm(Object room);

  /// No description provided for @locRemoveSpot.
  ///
  /// In zh, this message translates to:
  /// **'删除收纳建议'**
  String get locRemoveSpot;

  /// No description provided for @locRemoveSpotConfirm.
  ///
  /// In zh, this message translates to:
  /// **'删除收纳建议「{spot}」？（不影响已录入物品的位置值）'**
  String locRemoveSpotConfirm(Object spot);

  /// No description provided for @locDictHint.
  ///
  /// In zh, this message translates to:
  /// **'位置词典（两级建议）：仅用于表单建议与级联，删除不影响已录入物品。'**
  String get locDictHint;

  /// No description provided for @appLockedHint.
  ///
  /// In zh, this message translates to:
  /// **'已锁定——输入主口令解锁全部数据'**
  String get appLockedHint;

  /// No description provided for @appUnlock.
  ///
  /// In zh, this message translates to:
  /// **'解锁'**
  String get appUnlock;

  /// No description provided for @newCategoryInline.
  ///
  /// In zh, this message translates to:
  /// **'新建类别'**
  String get newCategoryInline;

  /// No description provided for @themeTitle.
  ///
  /// In zh, this message translates to:
  /// **'主题'**
  String get themeTitle;

  /// No description provided for @themeAuto.
  ///
  /// In zh, this message translates to:
  /// **'跟随系统'**
  String get themeAuto;

  /// No description provided for @themeClassic.
  ///
  /// In zh, this message translates to:
  /// **'经典暗'**
  String get themeClassic;

  /// No description provided for @themeLight.
  ///
  /// In zh, this message translates to:
  /// **'明亮'**
  String get themeLight;

  /// No description provided for @themeInk.
  ///
  /// In zh, this message translates to:
  /// **'墨韵'**
  String get themeInk;

  /// No description provided for @themeCeladon.
  ///
  /// In zh, this message translates to:
  /// **'青瓷'**
  String get themeCeladon;

  /// No description provided for @bellSwitchTitle.
  ///
  /// In zh, this message translates to:
  /// **'提醒铃声'**
  String get bellSwitchTitle;

  /// No description provided for @bellSwitchSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'到点响铃，点通知或打开应用停止（走系统闹钟声音流）'**
  String get bellSwitchSubtitle;

  /// No description provided for @followSystem.
  ///
  /// In zh, this message translates to:
  /// **'跟随系统'**
  String get followSystem;

  /// No description provided for @notTranslated.
  ///
  /// In zh, this message translates to:
  /// **'暂未翻译'**
  String get notTranslated;

  /// No description provided for @sectionAccounts.
  ///
  /// In zh, this message translates to:
  /// **'账户'**
  String get sectionAccounts;

  /// No description provided for @accountNew.
  ///
  /// In zh, this message translates to:
  /// **'新建账户'**
  String get accountNew;

  /// No description provided for @accountEdit.
  ///
  /// In zh, this message translates to:
  /// **'编辑账户'**
  String get accountEdit;

  /// No description provided for @accountName.
  ///
  /// In zh, this message translates to:
  /// **'账户名称'**
  String get accountName;

  /// No description provided for @kindSavings.
  ///
  /// In zh, this message translates to:
  /// **'储蓄'**
  String get kindSavings;

  /// No description provided for @kindCredit.
  ///
  /// In zh, this message translates to:
  /// **'信用卡'**
  String get kindCredit;

  /// No description provided for @kindVirtualWallet.
  ///
  /// In zh, this message translates to:
  /// **'虚拟钱包'**
  String get kindVirtualWallet;

  /// No description provided for @accountCurrency.
  ///
  /// In zh, this message translates to:
  /// **'币种'**
  String get accountCurrency;

  /// No description provided for @accountInstitution.
  ///
  /// In zh, this message translates to:
  /// **'机构（可选）'**
  String get accountInstitution;

  /// No description provided for @initialBalance.
  ///
  /// In zh, this message translates to:
  /// **'期初余额（元，可为负）'**
  String get initialBalance;

  /// No description provided for @targetBalance.
  ///
  /// In zh, this message translates to:
  /// **'目标余额（差值将记为一条调整明细）'**
  String get targetBalance;

  /// No description provided for @accBalanceInvalid.
  ///
  /// In zh, this message translates to:
  /// **'余额格式不正确（可为负数，最多两位小数）'**
  String get accBalanceInvalid;

  /// No description provided for @accountDeleteTitle.
  ///
  /// In zh, this message translates to:
  /// **'删除账户'**
  String get accountDeleteTitle;

  /// No description provided for @accountDeleteConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定删除「{name}」？\n其历史交易保留（账户字段清空），期初流水一并移除。'**
  String accountDeleteConfirm(Object name);

  /// No description provided for @toastAccountNameRequired.
  ///
  /// In zh, this message translates to:
  /// **'账户名不能为空'**
  String get toastAccountNameRequired;

  /// No description provided for @setInitialBalance.
  ///
  /// In zh, this message translates to:
  /// **'期初余额'**
  String get setInitialBalance;

  /// No description provided for @accountPicker.
  ///
  /// In zh, this message translates to:
  /// **'账户'**
  String get accountPicker;

  /// No description provided for @uncategorizedFunds.
  ///
  /// In zh, this message translates to:
  /// **'未分类资金'**
  String get uncategorizedFunds;

  /// No description provided for @transferTab.
  ///
  /// In zh, this message translates to:
  /// **'转账'**
  String get transferTab;

  /// No description provided for @transferFromAmount.
  ///
  /// In zh, this message translates to:
  /// **'转出金额（{symbol}）*'**
  String transferFromAmount(Object symbol);

  /// No description provided for @initialBalanceRow.
  ///
  /// In zh, this message translates to:
  /// **'期初余额'**
  String get initialBalanceRow;

  /// No description provided for @balanceAdjustRow.
  ///
  /// In zh, this message translates to:
  /// **'余额调整'**
  String get balanceAdjustRow;

  /// No description provided for @balanceInline.
  ///
  /// In zh, this message translates to:
  /// **'余额 {amount}'**
  String balanceInline(Object amount);

  /// No description provided for @transferToLine.
  ///
  /// In zh, this message translates to:
  /// **'转账至 {name}'**
  String transferToLine(Object name);

  /// No description provided for @rateInvalid.
  ///
  /// In zh, this message translates to:
  /// **'汇率无效（需为正数）'**
  String get rateInvalid;

  /// No description provided for @transferRateLabel.
  ///
  /// In zh, this message translates to:
  /// **'汇率（1 {from} = {to}）'**
  String transferRateLabel(Object from, Object to);

  /// No description provided for @transferRateHint.
  ///
  /// In zh, this message translates to:
  /// **'有当日汇率时自动填入，可手动调整'**
  String get transferRateHint;

  /// No description provided for @transferReceiveEstimate.
  ///
  /// In zh, this message translates to:
  /// **'到账约 {symbol}{amount}'**
  String transferReceiveEstimate(Object symbol, Object amount);

  /// No description provided for @transferFrom.
  ///
  /// In zh, this message translates to:
  /// **'转出账户'**
  String get transferFrom;

  /// No description provided for @transferTo.
  ///
  /// In zh, this message translates to:
  /// **'转入账户'**
  String get transferTo;

  /// No description provided for @transferSameAccount.
  ///
  /// In zh, this message translates to:
  /// **'转出与转入不能是同一账户'**
  String get transferSameAccount;

  /// No description provided for @transferDone.
  ///
  /// In zh, this message translates to:
  /// **'已生成密文包：{filename}'**
  String transferDone(Object filename);

  /// No description provided for @emptyMonth.
  ///
  /// In zh, this message translates to:
  /// **'本月还没有记录，点 + 记一笔'**
  String get emptyMonth;

  /// No description provided for @amountInvalid.
  ///
  /// In zh, this message translates to:
  /// **'金额无效（最多两位小数）'**
  String get amountInvalid;

  /// No description provided for @pickCategoryFirst.
  ///
  /// In zh, this message translates to:
  /// **'请选择分类'**
  String get pickCategoryFirst;

  /// No description provided for @amountLabel.
  ///
  /// In zh, this message translates to:
  /// **'金额（元）'**
  String get amountLabel;

  /// No description provided for @noteOptional.
  ///
  /// In zh, this message translates to:
  /// **'备注（可选）'**
  String get noteOptional;

  /// No description provided for @today.
  ///
  /// In zh, this message translates to:
  /// **'今天'**
  String get today;

  /// No description provided for @save.
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get save;

  /// No description provided for @yearLabel.
  ///
  /// In zh, this message translates to:
  /// **'{year} 年'**
  String yearLabel(Object year);

  /// No description provided for @balance.
  ///
  /// In zh, this message translates to:
  /// **'结余'**
  String get balance;

  /// No description provided for @ledgerSummaryIncome.
  ///
  /// In zh, this message translates to:
  /// **'收入'**
  String get ledgerSummaryIncome;

  /// No description provided for @ledgerSummaryExpense.
  ///
  /// In zh, this message translates to:
  /// **'支出'**
  String get ledgerSummaryExpense;

  /// No description provided for @ledgerHeroSub.
  ///
  /// In zh, this message translates to:
  /// **'{month} · {book} · {count} 个账本'**
  String ledgerHeroSub(Object month, Object book, Object count);

  /// No description provided for @ledgerDomainSettings.
  ///
  /// In zh, this message translates to:
  /// **'记账设置'**
  String get ledgerDomainSettings;

  /// No description provided for @ledgerBookAll.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get ledgerBookAll;

  /// No description provided for @ledgerDomainBooks.
  ///
  /// In zh, this message translates to:
  /// **'账本·账户·分类'**
  String get ledgerDomainBooks;

  /// No description provided for @ledgerDomainBooksSub.
  ///
  /// In zh, this message translates to:
  /// **'管理账本、资金账户与分类'**
  String get ledgerDomainBooksSub;

  /// No description provided for @itemsSegVault.
  ///
  /// In zh, this message translates to:
  /// **'保险库 {n}'**
  String itemsSegVault(Object n);

  /// No description provided for @itemsDomainSettings.
  ///
  /// In zh, this message translates to:
  /// **'物品设置'**
  String get itemsDomainSettings;

  /// No description provided for @itemsDomainCats.
  ///
  /// In zh, this message translates to:
  /// **'物品分类与位置'**
  String get itemsDomainCats;

  /// No description provided for @itemsDomainCatsSub.
  ///
  /// In zh, this message translates to:
  /// **'管理物品分类与位置词典'**
  String get itemsDomainCatsSub;

  /// No description provided for @todayHeroTitle.
  ///
  /// In zh, this message translates to:
  /// **'今天'**
  String get todayHeroTitle;

  /// No description provided for @todayHeroSub.
  ///
  /// In zh, this message translates to:
  /// **'{date} · {n} 件要务 · {m} 件待跟进'**
  String todayHeroSub(Object date, Object n, Object m);

  /// No description provided for @todayDigestExpense.
  ///
  /// In zh, this message translates to:
  /// **'本月支出 {amount}'**
  String todayDigestExpense(Object amount);

  /// No description provided for @todayTodoSummary.
  ///
  /// In zh, this message translates to:
  /// **'今日待办 {n} 件（逾期 {m}）'**
  String todayTodoSummary(num n, num m);

  /// No description provided for @todayViewAll.
  ///
  /// In zh, this message translates to:
  /// **'看全部（日程）'**
  String get todayViewAll;

  /// No description provided for @todayDigestRemind.
  ///
  /// In zh, this message translates to:
  /// **'{n} 件物品到期提醒'**
  String todayDigestRemind(Object n);

  /// No description provided for @segChecklist.
  ///
  /// In zh, this message translates to:
  /// **'清单'**
  String get segChecklist;

  /// No description provided for @segForget.
  ///
  /// In zh, this message translates to:
  /// **'健忘'**
  String get segForget;

  /// No description provided for @paletteSearchBtn.
  ///
  /// In zh, this message translates to:
  /// **'搜索'**
  String get paletteSearchBtn;

  /// No description provided for @paletteRecordGroup.
  ///
  /// In zh, this message translates to:
  /// **'数据'**
  String get paletteRecordGroup;

  /// No description provided for @paletteRecordSub.
  ///
  /// In zh, this message translates to:
  /// **'记录'**
  String get paletteRecordSub;

  /// No description provided for @setGroupAccountData.
  ///
  /// In zh, this message translates to:
  /// **'账号与数据'**
  String get setGroupAccountData;

  /// No description provided for @setGroupMe.
  ///
  /// In zh, this message translates to:
  /// **'账户'**
  String get setGroupMe;

  /// No description provided for @setGroupMyData.
  ///
  /// In zh, this message translates to:
  /// **'数据'**
  String get setGroupMyData;

  /// No description provided for @accDangerZone.
  ///
  /// In zh, this message translates to:
  /// **'危险区'**
  String get accDangerZone;

  /// No description provided for @autoLockTitle.
  ///
  /// In zh, this message translates to:
  /// **'自动锁定'**
  String get autoLockTitle;

  /// No description provided for @autoLockEnable.
  ///
  /// In zh, this message translates to:
  /// **'自动锁定'**
  String get autoLockEnable;

  /// No description provided for @autoLockOnPause.
  ///
  /// In zh, this message translates to:
  /// **'退出应用时锁定'**
  String get autoLockOnPause;

  /// No description provided for @autoLockOnSystemLock.
  ///
  /// In zh, this message translates to:
  /// **'系统锁屏时锁定'**
  String get autoLockOnSystemLock;

  /// No description provided for @autoLockIdleLabel.
  ///
  /// In zh, this message translates to:
  /// **'闲置时自动锁定（应用在前台但长时间无操作）'**
  String get autoLockIdleLabel;

  /// No description provided for @autoLockIdleNever.
  ///
  /// In zh, this message translates to:
  /// **'永不'**
  String get autoLockIdleNever;

  /// No description provided for @autoLockIdleMinutes.
  ///
  /// In zh, this message translates to:
  /// **'{n} 分钟'**
  String autoLockIdleMinutes(String n);

  /// No description provided for @autoLockIdleCustom.
  ///
  /// In zh, this message translates to:
  /// **'自定义'**
  String get autoLockIdleCustom;

  /// No description provided for @autoLockIdleMinUnit.
  ///
  /// In zh, this message translates to:
  /// **'分钟'**
  String get autoLockIdleMinUnit;

  /// No description provided for @bioUnlockTitle.
  ///
  /// In zh, this message translates to:
  /// **'生物识别快速解锁'**
  String get bioUnlockTitle;

  /// No description provided for @bioUnlockSub.
  ///
  /// In zh, this message translates to:
  /// **'用指纹/面容代替主口令解锁（仅存解锁密钥，不存主口令）'**
  String get bioUnlockSub;

  /// No description provided for @bioUnlockNoLockHint.
  ///
  /// In zh, this message translates to:
  /// **'当前未启用任何自动锁定（永不锁定），无需快速解锁'**
  String get bioUnlockNoLockHint;

  /// No description provided for @bioUnlockEnableTitle.
  ///
  /// In zh, this message translates to:
  /// **'启用生物识别解锁'**
  String get bioUnlockEnableTitle;

  /// No description provided for @categoryPickerTitle.
  ///
  /// In zh, this message translates to:
  /// **'选择分类'**
  String get categoryPickerTitle;

  /// No description provided for @memberPicker.
  ///
  /// In zh, this message translates to:
  /// **'成员'**
  String get memberPicker;

  /// No description provided for @memberPickerNone.
  ///
  /// In zh, this message translates to:
  /// **'不指定'**
  String get memberPickerNone;

  /// No description provided for @memberNameLabel.
  ///
  /// In zh, this message translates to:
  /// **'成员名'**
  String get memberNameLabel;

  /// No description provided for @bioUnlockEnableBody.
  ///
  /// In zh, this message translates to:
  /// **'启用前请先输入主口令核对——本机安全存储只保存解锁密钥（不是主口令本身），生物识别验证通过后即用它快速解锁。'**
  String get bioUnlockEnableBody;

  /// No description provided for @seedResetTitle.
  ///
  /// In zh, this message translates to:
  /// **'重建预置数据'**
  String get seedResetTitle;

  /// No description provided for @seedResetSub.
  ///
  /// In zh, this message translates to:
  /// **'按当前语言重建预置账本/分类/成员名（自建数据不受影响）'**
  String get seedResetSub;

  /// No description provided for @seedResetConfirm.
  ///
  /// In zh, this message translates to:
  /// **'预置账本/分类/成员将重置为当前语言的名称（改过名的预置项与自建数据不动）。继续？'**
  String get seedResetConfirm;

  /// No description provided for @seedResetDone.
  ///
  /// In zh, this message translates to:
  /// **'已重建 {n} 项预置数据'**
  String seedResetDone(Object n);

  /// No description provided for @bioUnlockAuthReason.
  ///
  /// In zh, this message translates to:
  /// **'验证生物识别以启用快速解锁'**
  String get bioUnlockAuthReason;

  /// No description provided for @bioUnlockOn.
  ///
  /// In zh, this message translates to:
  /// **'生物识别解锁已启用'**
  String get bioUnlockOn;

  /// No description provided for @bioUnlockBtn.
  ///
  /// In zh, this message translates to:
  /// **'用生物识别解锁'**
  String get bioUnlockBtn;

  /// No description provided for @bioUnlockNotAvail.
  ///
  /// In zh, this message translates to:
  /// **'本机不支持生物识别'**
  String get bioUnlockNotAvail;

  /// No description provided for @itemsSegVaultPlain.
  ///
  /// In zh, this message translates to:
  /// **'保险库'**
  String get itemsSegVaultPlain;

  /// No description provided for @setGroupSafety.
  ///
  /// In zh, this message translates to:
  /// **'应急与安全'**
  String get setGroupSafety;

  /// No description provided for @setGroupLook.
  ///
  /// In zh, this message translates to:
  /// **'个性化'**
  String get setGroupLook;

  /// No description provided for @setGroupAbout.
  ///
  /// In zh, this message translates to:
  /// **'帮助中心'**
  String get setGroupAbout;

  /// No description provided for @setGroupSecurity.
  ///
  /// In zh, this message translates to:
  /// **'安全与行为'**
  String get setGroupSecurity;

  /// No description provided for @setGroupSmart.
  ///
  /// In zh, this message translates to:
  /// **'智能'**
  String get setGroupSmart;

  /// No description provided for @setGroupSub.
  ///
  /// In zh, this message translates to:
  /// **'订阅'**
  String get setGroupSub;

  /// No description provided for @setFabPos.
  ///
  /// In zh, this message translates to:
  /// **'新增按钮位置'**
  String get setFabPos;

  /// No description provided for @setFabLeft.
  ///
  /// In zh, this message translates to:
  /// **'左下'**
  String get setFabLeft;

  /// No description provided for @setFabLeftHint.
  ///
  /// In zh, this message translates to:
  /// **'开启后\"新增\"按钮移到左下角（左利手）'**
  String get setFabLeftHint;

  /// No description provided for @privacySectionName.
  ///
  /// In zh, this message translates to:
  /// **'隐私'**
  String get privacySectionName;

  /// No description provided for @healthDomainCats.
  ///
  /// In zh, this message translates to:
  /// **'健康种类'**
  String get healthDomainCats;

  /// No description provided for @itemStatusInPlace.
  ///
  /// In zh, this message translates to:
  /// **'在库'**
  String get itemStatusInPlace;

  /// No description provided for @itemStatusField.
  ///
  /// In zh, this message translates to:
  /// **'状态'**
  String get itemStatusField;

  /// No description provided for @itemStatusLentOut.
  ///
  /// In zh, this message translates to:
  /// **'借出中'**
  String get itemStatusLentOut;

  /// No description provided for @itemStatusTransferred.
  ///
  /// In zh, this message translates to:
  /// **'已转移'**
  String get itemStatusTransferred;

  /// No description provided for @itemStatusConfiscated.
  ///
  /// In zh, this message translates to:
  /// **'被没收'**
  String get itemStatusConfiscated;

  /// No description provided for @itemStatusLost.
  ///
  /// In zh, this message translates to:
  /// **'丢失'**
  String get itemStatusLost;

  /// No description provided for @itemStatusDiscarded.
  ///
  /// In zh, this message translates to:
  /// **'已报废'**
  String get itemStatusDiscarded;

  /// No description provided for @itemStatusConsumed.
  ///
  /// In zh, this message translates to:
  /// **'已消耗'**
  String get itemStatusConsumed;

  /// No description provided for @itemStatusSold.
  ///
  /// In zh, this message translates to:
  /// **'已售出'**
  String get itemStatusSold;

  /// No description provided for @itemEventLend.
  ///
  /// In zh, this message translates to:
  /// **'借出'**
  String get itemEventLend;

  /// No description provided for @itemEventReturn.
  ///
  /// In zh, this message translates to:
  /// **'归还'**
  String get itemEventReturn;

  /// No description provided for @itemEventTransfer.
  ///
  /// In zh, this message translates to:
  /// **'转移'**
  String get itemEventTransfer;

  /// No description provided for @itemEventConfiscate.
  ///
  /// In zh, this message translates to:
  /// **'没收'**
  String get itemEventConfiscate;

  /// No description provided for @itemEventLose.
  ///
  /// In zh, this message translates to:
  /// **'报失'**
  String get itemEventLose;

  /// No description provided for @itemEventDiscard.
  ///
  /// In zh, this message translates to:
  /// **'报废'**
  String get itemEventDiscard;

  /// No description provided for @itemEventConsume.
  ///
  /// In zh, this message translates to:
  /// **'消耗'**
  String get itemEventConsume;

  /// No description provided for @itemEventSell.
  ///
  /// In zh, this message translates to:
  /// **'出售'**
  String get itemEventSell;

  /// No description provided for @itemEventNote.
  ///
  /// In zh, this message translates to:
  /// **'备注'**
  String get itemEventNote;

  /// No description provided for @reminderWarranty.
  ///
  /// In zh, this message translates to:
  /// **'保修到期'**
  String get reminderWarranty;

  /// No description provided for @reminderValid.
  ///
  /// In zh, this message translates to:
  /// **'有效期'**
  String get reminderValid;

  /// No description provided for @reminderReturnDue.
  ///
  /// In zh, this message translates to:
  /// **'约定归还'**
  String get reminderReturnDue;

  /// No description provided for @reminderTrial.
  ///
  /// In zh, this message translates to:
  /// **'退货试用'**
  String get reminderTrial;

  /// No description provided for @reminderPremium.
  ///
  /// In zh, this message translates to:
  /// **'自动续费将至'**
  String get reminderPremium;

  /// No description provided for @reminderGrace.
  ///
  /// In zh, this message translates to:
  /// **'已过期·请确认扣款'**
  String get reminderGrace;

  /// No description provided for @reminderClaim.
  ///
  /// In zh, this message translates to:
  /// **'理赔报案时效'**
  String get reminderClaim;

  /// No description provided for @warrantyFilterLabel.
  ///
  /// In zh, this message translates to:
  /// **'保修'**
  String get warrantyFilterLabel;

  /// No description provided for @warrantyAll.
  ///
  /// In zh, this message translates to:
  /// **'全部物品'**
  String get warrantyAll;

  /// No description provided for @warrantyIn.
  ///
  /// In zh, this message translates to:
  /// **'保修中'**
  String get warrantyIn;

  /// No description provided for @warrantyExpiring.
  ///
  /// In zh, this message translates to:
  /// **'即将过保'**
  String get warrantyExpiring;

  /// No description provided for @warrantyExpired.
  ///
  /// In zh, this message translates to:
  /// **'已过保'**
  String get warrantyExpired;

  /// No description provided for @warrantyLeft.
  ///
  /// In zh, this message translates to:
  /// **'保修剩 {n} 天'**
  String warrantyLeft(Object n);

  /// No description provided for @warrantyExpiredAgo.
  ///
  /// In zh, this message translates to:
  /// **'已过保 {n} 天'**
  String warrantyExpiredAgo(Object n);

  /// No description provided for @subTitle.
  ///
  /// In zh, this message translates to:
  /// **'订阅管理'**
  String get subTitle;

  /// No description provided for @subMonthlyTotal.
  ///
  /// In zh, this message translates to:
  /// **'月均支出'**
  String get subMonthlyTotal;

  /// No description provided for @subYearlyTotal.
  ///
  /// In zh, this message translates to:
  /// **'年均支出'**
  String get subYearlyTotal;

  /// No description provided for @subCycleMonthly.
  ///
  /// In zh, this message translates to:
  /// **'每月'**
  String get subCycleMonthly;

  /// No description provided for @subCycleQuarterly.
  ///
  /// In zh, this message translates to:
  /// **'每季'**
  String get subCycleQuarterly;

  /// No description provided for @subCycleYearly.
  ///
  /// In zh, this message translates to:
  /// **'每年'**
  String get subCycleYearly;

  /// No description provided for @subLastCharge.
  ///
  /// In zh, this message translates to:
  /// **'上次 {date}'**
  String subLastCharge(Object date);

  /// No description provided for @subNextExpected.
  ///
  /// In zh, this message translates to:
  /// **'预计下次 {date}'**
  String subNextExpected(Object date);

  /// No description provided for @subChargeCount.
  ///
  /// In zh, this message translates to:
  /// **'{n} 笔'**
  String subChargeCount(Object n);

  /// No description provided for @subEmpty.
  ///
  /// In zh, this message translates to:
  /// **'未识别到周期扣款'**
  String get subEmpty;

  /// No description provided for @subEmptyHint.
  ///
  /// In zh, this message translates to:
  /// **'识别依据：同一备注+同一金额的支出出现至少 2 次且间隔稳定。记账时在备注写清收款方（如「某视频会员」），识别更准。'**
  String get subEmptyHint;

  /// No description provided for @subToItem.
  ///
  /// In zh, this message translates to:
  /// **'转为订阅物品'**
  String get subToItem;

  /// No description provided for @subIgnore.
  ///
  /// In zh, this message translates to:
  /// **'忽略'**
  String get subIgnore;

  /// No description provided for @subCreated.
  ///
  /// In zh, this message translates to:
  /// **'已创建订阅物品（续费提醒已生效）'**
  String get subCreated;

  /// No description provided for @subEntryTooltip.
  ///
  /// In zh, this message translates to:
  /// **'订阅管理'**
  String get subEntryTooltip;

  /// No description provided for @kindPhysical.
  ///
  /// In zh, this message translates to:
  /// **'实物'**
  String get kindPhysical;

  /// No description provided for @kindVirtual.
  ///
  /// In zh, this message translates to:
  /// **'虚拟'**
  String get kindVirtual;

  /// No description provided for @itemsTitle.
  ///
  /// In zh, this message translates to:
  /// **'物品'**
  String get itemsTitle;

  /// No description provided for @filterAll.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get filterAll;

  /// No description provided for @showTerminal.
  ///
  /// In zh, this message translates to:
  /// **'显示已流转（转移/报废等）'**
  String get showTerminal;

  /// No description provided for @hideTerminal.
  ///
  /// In zh, this message translates to:
  /// **'隐藏已流转'**
  String get hideTerminal;

  /// No description provided for @itemsEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无物品，点 + 新增'**
  String get itemsEmpty;

  /// No description provided for @filterCategory.
  ///
  /// In zh, this message translates to:
  /// **'分类'**
  String get filterCategory;

  /// No description provided for @filterAllCategories.
  ///
  /// In zh, this message translates to:
  /// **'全部分类'**
  String get filterAllCategories;

  /// No description provided for @filterStatus.
  ///
  /// In zh, this message translates to:
  /// **'状态'**
  String get filterStatus;

  /// No description provided for @filterAllStatuses.
  ///
  /// In zh, this message translates to:
  /// **'全部状态'**
  String get filterAllStatuses;

  /// No description provided for @menuReturn.
  ///
  /// In zh, this message translates to:
  /// **'归还'**
  String get menuReturn;

  /// No description provided for @menuGiveAway.
  ///
  /// In zh, this message translates to:
  /// **'转移（送人）'**
  String get menuGiveAway;

  /// No description provided for @menuReportLost.
  ///
  /// In zh, this message translates to:
  /// **'报失'**
  String get menuReportLost;

  /// No description provided for @menuDiscard.
  ///
  /// In zh, this message translates to:
  /// **'报废'**
  String get menuDiscard;

  /// No description provided for @menuRestore.
  ///
  /// In zh, this message translates to:
  /// **'恢复为在库'**
  String get menuRestore;

  /// No description provided for @menuAddNote.
  ///
  /// In zh, this message translates to:
  /// **'记备注'**
  String get menuAddNote;

  /// No description provided for @menuHistory.
  ///
  /// In zh, this message translates to:
  /// **'事件历史'**
  String get menuHistory;

  /// No description provided for @restoreConfirm.
  ///
  /// In zh, this message translates to:
  /// **'「{name}」当前为{status}，恢复后回到主列表，原事件历史保留并自动记一条恢复备注。'**
  String restoreConfirm(Object name, Object status);

  /// No description provided for @restoreDone.
  ///
  /// In zh, this message translates to:
  /// **'已恢复'**
  String get restoreDone;

  /// No description provided for @daysOverdue.
  ///
  /// In zh, this message translates to:
  /// **'已逾期 {n} 天'**
  String daysOverdue(Object n);

  /// No description provided for @dueToday.
  ///
  /// In zh, this message translates to:
  /// **'今天到期'**
  String get dueToday;

  /// No description provided for @daysLeft.
  ///
  /// In zh, this message translates to:
  /// **'剩 {n} 天'**
  String daysLeft(Object n);

  /// No description provided for @itemNew.
  ///
  /// In zh, this message translates to:
  /// **'新增物品'**
  String get itemNew;

  /// No description provided for @itemEdit.
  ///
  /// In zh, this message translates to:
  /// **'编辑物品'**
  String get itemEdit;

  /// No description provided for @kindHint.
  ///
  /// In zh, this message translates to:
  /// **'新种类先到 管理页→物品分类 建树'**
  String get kindHint;

  /// No description provided for @fieldName.
  ///
  /// In zh, this message translates to:
  /// **'名称'**
  String get fieldName;

  /// No description provided for @fieldCategory.
  ///
  /// In zh, this message translates to:
  /// **'分类'**
  String get fieldCategory;

  /// No description provided for @fieldQuantity.
  ///
  /// In zh, this message translates to:
  /// **'数量'**
  String get fieldQuantity;

  /// No description provided for @fieldPrice.
  ///
  /// In zh, this message translates to:
  /// **'价格(元)'**
  String get fieldPrice;

  /// No description provided for @fieldReturnDays.
  ///
  /// In zh, this message translates to:
  /// **'退货/试用(天)'**
  String get fieldReturnDays;

  /// No description provided for @fieldAcquiredDate.
  ///
  /// In zh, this message translates to:
  /// **'购入日期'**
  String get fieldAcquiredDate;

  /// No description provided for @fieldLocationRoom.
  ///
  /// In zh, this message translates to:
  /// **'位置·在哪'**
  String get fieldLocationRoom;

  /// No description provided for @fieldLocationSpot.
  ///
  /// In zh, this message translates to:
  /// **'位置·放哪'**
  String get fieldLocationSpot;

  /// No description provided for @suggestionsHint.
  ///
  /// In zh, this message translates to:
  /// **'点选填入 · 长按删除预置'**
  String get suggestionsHint;

  /// No description provided for @noMatchHint.
  ///
  /// In zh, this message translates to:
  /// **'无匹配预置，直接输入即可（保存后自动记住）'**
  String get noMatchHint;

  /// No description provided for @removeRoomConfirm.
  ///
  /// In zh, this message translates to:
  /// **'删除「{name}」建议？'**
  String removeRoomConfirm(Object name);

  /// No description provided for @removeRoomImpact.
  ///
  /// In zh, this message translates to:
  /// **'其关联的「放哪」建议将一并删除。仅影响输入建议，不动已录入物品。'**
  String get removeRoomImpact;

  /// No description provided for @removeSpotConfirm.
  ///
  /// In zh, this message translates to:
  /// **'删除「{name}」建议？'**
  String removeSpotConfirm(Object name);

  /// No description provided for @removeSpotImpact.
  ///
  /// In zh, this message translates to:
  /// **'仅影响「{room}」下的输入建议，不动已录入物品。'**
  String removeSpotImpact(Object room);

  /// No description provided for @pickRoomFirst.
  ///
  /// In zh, this message translates to:
  /// **'先在左边选/填「在哪」，「放哪」建议按其给出'**
  String get pickRoomFirst;

  /// No description provided for @fieldWarranty.
  ///
  /// In zh, this message translates to:
  /// **'保修到期'**
  String get fieldWarranty;

  /// No description provided for @photoSectionTitle.
  ///
  /// In zh, this message translates to:
  /// **'照片'**
  String get photoSectionTitle;

  /// No description provided for @photoAdd.
  ///
  /// In zh, this message translates to:
  /// **'添加'**
  String get photoAdd;

  /// No description provided for @photoMissing.
  ///
  /// In zh, this message translates to:
  /// **'照片不在本机'**
  String get photoMissing;

  /// No description provided for @photoMissingHint.
  ///
  /// In zh, this message translates to:
  /// **'照片已加密同步；此照片尚未到达本机，可在添加它的设备上同步后再试'**
  String get photoMissingHint;

  /// No description provided for @photoPreviewTitle.
  ///
  /// In zh, this message translates to:
  /// **'照片'**
  String get photoPreviewTitle;

  /// No description provided for @photoDelete.
  ///
  /// In zh, this message translates to:
  /// **'删除照片'**
  String get photoDelete;

  /// No description provided for @photoDeleteTitle.
  ///
  /// In zh, this message translates to:
  /// **'删除照片'**
  String get photoDeleteTitle;

  /// No description provided for @photoDeleteConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定删除这张照片？删除后条目缩略图一并消失。'**
  String get photoDeleteConfirm;

  /// No description provided for @photoFileMissing.
  ///
  /// In zh, this message translates to:
  /// **'照片不在本机，云端也未取到（已在云端密文通道尝试拉取；请在添加它的设备上同步后再试）'**
  String get photoFileMissing;

  /// No description provided for @fieldIssuer.
  ///
  /// In zh, this message translates to:
  /// **'发卡方'**
  String get fieldIssuer;

  /// No description provided for @fieldValidUntil.
  ///
  /// In zh, this message translates to:
  /// **'有效期至'**
  String get fieldValidUntil;

  /// No description provided for @unlimited.
  ///
  /// In zh, this message translates to:
  /// **'无期限'**
  String get unlimited;

  /// No description provided for @unlimitedLabel.
  ///
  /// In zh, this message translates to:
  /// **'无期限（长期）'**
  String get unlimitedLabel;

  /// No description provided for @unset.
  ///
  /// In zh, this message translates to:
  /// **'未设置'**
  String get unset;

  /// No description provided for @fieldWebsite.
  ///
  /// In zh, this message translates to:
  /// **'网址'**
  String get fieldWebsite;

  /// No description provided for @websiteHint.
  ///
  /// In zh, this message translates to:
  /// **'如 www.iqiyi.com'**
  String get websiteHint;

  /// No description provided for @fieldAccountRef.
  ///
  /// In zh, this message translates to:
  /// **'关联账号'**
  String get fieldAccountRef;

  /// No description provided for @accountRefHint.
  ///
  /// In zh, this message translates to:
  /// **'用户名/绑定手机/邮箱（密码一律不存，用密码管理器）'**
  String get accountRefHint;

  /// No description provided for @fieldBalance.
  ///
  /// In zh, this message translates to:
  /// **'面值/余额(元)'**
  String get fieldBalance;

  /// No description provided for @autoRenew.
  ///
  /// In zh, this message translates to:
  /// **'自动续费'**
  String get autoRenew;

  /// No description provided for @toastNameRequired.
  ///
  /// In zh, this message translates to:
  /// **'名称不能为空'**
  String get toastNameRequired;

  /// No description provided for @toastCategoryRequired.
  ///
  /// In zh, this message translates to:
  /// **'请选择分类'**
  String get toastCategoryRequired;

  /// No description provided for @toastPriceInvalid.
  ///
  /// In zh, this message translates to:
  /// **'价格格式无效（最多两位小数）'**
  String get toastPriceInvalid;

  /// No description provided for @toastBalanceInvalid.
  ///
  /// In zh, this message translates to:
  /// **'余额格式无效'**
  String get toastBalanceInvalid;

  /// No description provided for @btnUpdate.
  ///
  /// In zh, this message translates to:
  /// **'更新'**
  String get btnUpdate;

  /// No description provided for @deleteItem.
  ///
  /// In zh, this message translates to:
  /// **'删除'**
  String get deleteItem;

  /// No description provided for @deleteItemTitle.
  ///
  /// In zh, this message translates to:
  /// **'删除物品'**
  String get deleteItemTitle;

  /// No description provided for @deleteItemConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定删除「{name}」？\n删除后从列表消失（历史事件保留在库中）。'**
  String deleteItemConfirm(Object name);

  /// No description provided for @recordEventTitle.
  ///
  /// In zh, this message translates to:
  /// **'{name} · 记事件'**
  String recordEventTitle(Object name);

  /// No description provided for @eventTypeLabel.
  ///
  /// In zh, this message translates to:
  /// **'事件类型'**
  String get eventTypeLabel;

  /// No description provided for @eventOther.
  ///
  /// In zh, this message translates to:
  /// **'其他（自定义）'**
  String get eventOther;

  /// No description provided for @customTypeLabel.
  ///
  /// In zh, this message translates to:
  /// **'自定义类型'**
  String get customTypeLabel;

  /// No description provided for @customTypeHint.
  ///
  /// In zh, this message translates to:
  /// **'如 维修 / 送洗'**
  String get customTypeHint;

  /// No description provided for @eventDateLabel.
  ///
  /// In zh, this message translates to:
  /// **'事件日期'**
  String get eventDateLabel;

  /// No description provided for @counterpartyLabel.
  ///
  /// In zh, this message translates to:
  /// **'相关人'**
  String get counterpartyLabel;

  /// No description provided for @counterpartyRequired.
  ///
  /// In zh, this message translates to:
  /// **'相关人'**
  String get counterpartyRequired;

  /// No description provided for @counterpartyHint.
  ///
  /// In zh, this message translates to:
  /// **'借给谁 / 转给谁 / 被谁没收'**
  String get counterpartyHint;

  /// No description provided for @expectedReturnLabel.
  ///
  /// In zh, this message translates to:
  /// **'约定归还日'**
  String get expectedReturnLabel;

  /// No description provided for @toastTypeRequired.
  ///
  /// In zh, this message translates to:
  /// **'请选择或填写事件类型'**
  String get toastTypeRequired;

  /// No description provided for @toastCounterpartyRequired.
  ///
  /// In zh, this message translates to:
  /// **'请填写相关人（借给谁/转给谁/被谁没收）'**
  String get toastCounterpartyRequired;

  /// No description provided for @toastReturnDateRequired.
  ///
  /// In zh, this message translates to:
  /// **'请选择约定归还日'**
  String get toastReturnDateRequired;

  /// No description provided for @btnRecord.
  ///
  /// In zh, this message translates to:
  /// **'记录'**
  String get btnRecord;

  /// No description provided for @noteLabel.
  ///
  /// In zh, this message translates to:
  /// **'备注'**
  String get noteLabel;

  /// No description provided for @itemCategoriesTitle.
  ///
  /// In zh, this message translates to:
  /// **'物品分类'**
  String get itemCategoriesTitle;

  /// No description provided for @newKind.
  ///
  /// In zh, this message translates to:
  /// **'新种类'**
  String get newKind;

  /// No description provided for @categoryWithCount.
  ///
  /// In zh, this message translates to:
  /// **'{name}（{n}）'**
  String categoryWithCount(Object name, Object n);

  /// No description provided for @newTopCategoryKind.
  ///
  /// In zh, this message translates to:
  /// **'新建一级分类（{kind}）'**
  String newTopCategoryKind(Object kind);

  /// No description provided for @newKindTitle.
  ///
  /// In zh, this message translates to:
  /// **'新种类名称'**
  String get newKindTitle;

  /// No description provided for @disableKeepHistoryItems.
  ///
  /// In zh, this message translates to:
  /// **'停用（历史物品保留）'**
  String get disableKeepHistoryItems;

  /// No description provided for @defaultCategoryName.
  ///
  /// In zh, this message translates to:
  /// **'其他'**
  String get defaultCategoryName;

  /// No description provided for @eventsHistoryTitle.
  ///
  /// In zh, this message translates to:
  /// **'事件历史 · {name}'**
  String eventsHistoryTitle(Object name);

  /// No description provided for @noEvents.
  ///
  /// In zh, this message translates to:
  /// **'暂无事件'**
  String get noEvents;

  /// No description provided for @loadFailed.
  ///
  /// In zh, this message translates to:
  /// **'读取失败：{e}'**
  String loadFailed(Object e);

  /// No description provided for @expectedReturnOn.
  ///
  /// In zh, this message translates to:
  /// **'约定 {date} 归还'**
  String expectedReturnOn(Object date);

  /// No description provided for @cfgShowQr.
  ///
  /// In zh, this message translates to:
  /// **'设备迁移二维码'**
  String get cfgShowQr;

  /// No description provided for @cfgQrNeedSaved.
  ///
  /// In zh, this message translates to:
  /// **'请先填好服务器地址与访问令牌'**
  String get cfgQrNeedSaved;

  /// No description provided for @cfgQrHint.
  ///
  /// In zh, this message translates to:
  /// **'对方扫码（或手输下方 8 位配对码）后输入主口令即可登录；配对码 10 分钟内有效、一次性使用'**
  String get cfgQrHint;

  /// No description provided for @cfgQrInvalid.
  ///
  /// In zh, this message translates to:
  /// **'不是有效的配置码'**
  String get cfgQrInvalid;

  /// No description provided for @cfgQrExpiry.
  ///
  /// In zh, this message translates to:
  /// **'有效期至 {t}（一次性，过期重新生成）'**
  String cfgQrExpiry(Object t);

  /// No description provided for @cfgQrLegacyHint.
  ///
  /// In zh, this message translates to:
  /// **'旧版配置码（携带凭据）已导入——建议改用新配对码迁移（可独立识别设备）'**
  String get cfgQrLegacyHint;

  /// No description provided for @cfgQrImported.
  ///
  /// In zh, this message translates to:
  /// **'已填入，核对无误后点「保存配置」'**
  String get cfgQrImported;

  /// No description provided for @cfgQrScanHint.
  ///
  /// In zh, this message translates to:
  /// **'对准另一台设备上显示的配置二维码'**
  String get cfgQrScanHint;

  /// No description provided for @scanCameraFailed.
  ///
  /// In zh, this message translates to:
  /// **'相机初始化失败：{detail}'**
  String scanCameraFailed(Object detail);

  /// No description provided for @syncSaved.
  ///
  /// In zh, this message translates to:
  /// **'已保存'**
  String get syncSaved;

  /// No description provided for @syncUnsaved.
  ///
  /// In zh, this message translates to:
  /// **'未保存'**
  String get syncUnsaved;

  /// No description provided for @syncNow.
  ///
  /// In zh, this message translates to:
  /// **'立即同步'**
  String get syncNow;

  /// No description provided for @syncNever.
  ///
  /// In zh, this message translates to:
  /// **'未同步'**
  String get syncNever;

  /// No description provided for @syncSyncing.
  ///
  /// In zh, this message translates to:
  /// **'同步中…'**
  String get syncSyncing;

  /// No description provided for @syncNotConfigured.
  ///
  /// In zh, this message translates to:
  /// **'未配置服务器'**
  String get syncNotConfigured;

  /// No description provided for @syncOk.
  ///
  /// In zh, this message translates to:
  /// **'成功：上行 {pushed} / 下行 {pulled}'**
  String syncOk(Object pushed, Object pulled);

  /// No description provided for @syncFailed.
  ///
  /// In zh, this message translates to:
  /// **'失败：{error}'**
  String syncFailed(Object error);

  /// No description provided for @importTitle.
  ///
  /// In zh, this message translates to:
  /// **'导入账单'**
  String get importTitle;

  /// No description provided for @csvFileLabel.
  ///
  /// In zh, this message translates to:
  /// **'CSV 账单'**
  String get csvFileLabel;

  /// No description provided for @pickCsv.
  ///
  /// In zh, this message translates to:
  /// **'选择 CSV 账单文件'**
  String get pickCsv;

  /// No description provided for @repick.
  ///
  /// In zh, this message translates to:
  /// **'重新选择文件'**
  String get repick;

  /// No description provided for @importHint.
  ///
  /// In zh, this message translates to:
  /// **'支持支付宝 / 微信 / 钱迹 / 随手记 / 京东金融导出的 CSV（GBK 与 UTF-8 编码均可）。\n退款、待确认、转账、不计收支等行会自动跳过；重复导入同文件提示 0 新增。'**
  String get importHint;

  /// No description provided for @importUnrecognized.
  ///
  /// In zh, this message translates to:
  /// **'无法识别账单格式：未找到已支持的来源表头特征。\n当前支持：支付宝 / 微信 / 钱迹 / 随手记 / 京东金融。\n请确认导出的是原始 CSV（不要用 Excel 另存）。'**
  String get importUnrecognized;

  /// No description provided for @readFileFailed.
  ///
  /// In zh, this message translates to:
  /// **'读取文件失败：{e}'**
  String readFileFailed(Object e);

  /// No description provided for @noBook.
  ///
  /// In zh, this message translates to:
  /// **'没有可用账本，先在管理页新建账本'**
  String get noBook;

  /// No description provided for @missingCategory.
  ///
  /// In zh, this message translates to:
  /// **'还有 {n} 笔未选分类（未命中默认映射），请逐条选择或改用其他分类。'**
  String missingCategory(Object n);

  /// No description provided for @confirmImport.
  ///
  /// In zh, this message translates to:
  /// **'确认导入'**
  String get confirmImport;

  /// No description provided for @importDone.
  ///
  /// In zh, this message translates to:
  /// **'导入完成：新增 {added} 笔，重复跳过 {dup} 笔，无效跳过 {invalid} 笔'**
  String importDone(Object added, Object dup, Object invalid);

  /// No description provided for @summarySource.
  ///
  /// In zh, this message translates to:
  /// **'来源：{src}'**
  String summarySource(Object src);

  /// No description provided for @summaryImportable.
  ///
  /// In zh, this message translates to:
  /// **'可导入 {n} 笔'**
  String summaryImportable(Object n);

  /// No description provided for @summaryDup.
  ///
  /// In zh, this message translates to:
  /// **'重复 {n} 笔'**
  String summaryDup(Object n);

  /// No description provided for @summaryNoMap.
  ///
  /// In zh, this message translates to:
  /// **'待选分类 {n} 笔'**
  String summaryNoMap(Object n);

  /// No description provided for @summarySkipped.
  ///
  /// In zh, this message translates to:
  /// **'自动跳过 {n} 笔（退款/待确认/不计收支等）'**
  String summarySkipped(Object n);

  /// No description provided for @noCategoryLabel.
  ///
  /// In zh, this message translates to:
  /// **'未选分类'**
  String get noCategoryLabel;

  /// No description provided for @skipPrefix.
  ///
  /// In zh, this message translates to:
  /// **'跳过：{reason}'**
  String skipPrefix(Object reason);

  /// No description provided for @dupRow.
  ///
  /// In zh, this message translates to:
  /// **'重复（已存在同指纹记录）'**
  String get dupRow;

  /// No description provided for @suspectedDup.
  ///
  /// In zh, this message translates to:
  /// **'疑似重复：时间金额与已有记录相同（备注不同）——若为同一笔请取消导入'**
  String get suspectedDup;

  /// No description provided for @txnDetailTitle.
  ///
  /// In zh, this message translates to:
  /// **'流水详情'**
  String get txnDetailTitle;

  /// No description provided for @detailKind.
  ///
  /// In zh, this message translates to:
  /// **'类型'**
  String get detailKind;

  /// No description provided for @detailCategory.
  ///
  /// In zh, this message translates to:
  /// **'分类'**
  String get detailCategory;

  /// No description provided for @detailAmount.
  ///
  /// In zh, this message translates to:
  /// **'金额'**
  String get detailAmount;

  /// No description provided for @detailAccount.
  ///
  /// In zh, this message translates to:
  /// **'账户'**
  String get detailAccount;

  /// No description provided for @detailBalanceAfter.
  ///
  /// In zh, this message translates to:
  /// **'扣后余额'**
  String get detailBalanceAfter;

  /// No description provided for @detailTransferTo.
  ///
  /// In zh, this message translates to:
  /// **'转入账户'**
  String get detailTransferTo;

  /// No description provided for @detailReceived.
  ///
  /// In zh, this message translates to:
  /// **'到账'**
  String get detailReceived;

  /// No description provided for @detailRate.
  ///
  /// In zh, this message translates to:
  /// **'汇率'**
  String get detailRate;

  /// No description provided for @rateOneTo.
  ///
  /// In zh, this message translates to:
  /// **'1 {from} = {rate} {to}'**
  String rateOneTo(Object from, Object rate, Object to);

  /// No description provided for @detailCurrency.
  ///
  /// In zh, this message translates to:
  /// **'币种'**
  String get detailCurrency;

  /// No description provided for @detailNote.
  ///
  /// In zh, this message translates to:
  /// **'备注'**
  String get detailNote;

  /// No description provided for @detailTags.
  ///
  /// In zh, this message translates to:
  /// **'标签'**
  String get detailTags;

  /// No description provided for @detailOccurredAt.
  ///
  /// In zh, this message translates to:
  /// **'发生时间'**
  String get detailOccurredAt;

  /// No description provided for @detailCreatedAt.
  ///
  /// In zh, this message translates to:
  /// **'记录时间'**
  String get detailCreatedAt;

  /// No description provided for @detailUuid.
  ///
  /// In zh, this message translates to:
  /// **'流水号'**
  String get detailUuid;

  /// No description provided for @noNote.
  ///
  /// In zh, this message translates to:
  /// **'无备注'**
  String get noNote;

  /// No description provided for @kindTransferRow.
  ///
  /// In zh, this message translates to:
  /// **'转账'**
  String get kindTransferRow;

  /// No description provided for @detailDelete.
  ///
  /// In zh, this message translates to:
  /// **'删除此笔流水'**
  String get detailDelete;

  /// No description provided for @currentBalanceLabel.
  ///
  /// In zh, this message translates to:
  /// **'当前余额'**
  String get currentBalanceLabel;

  /// No description provided for @accountTxns.
  ///
  /// In zh, this message translates to:
  /// **'逐笔流水'**
  String get accountTxns;

  /// No description provided for @accountTxnsEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无流水'**
  String get accountTxnsEmpty;

  /// No description provided for @fromAccountLine.
  ///
  /// In zh, this message translates to:
  /// **'来自 {name}'**
  String fromAccountLine(Object name);

  /// No description provided for @trashTitle.
  ///
  /// In zh, this message translates to:
  /// **'回收站'**
  String get trashTitle;

  /// No description provided for @trashScopeLedger.
  ///
  /// In zh, this message translates to:
  /// **'记账回收站'**
  String get trashScopeLedger;

  /// No description provided for @trashScopeItems.
  ///
  /// In zh, this message translates to:
  /// **'物品回收站'**
  String get trashScopeItems;

  /// No description provided for @trashScopeHealth.
  ///
  /// In zh, this message translates to:
  /// **'健康回收站'**
  String get trashScopeHealth;

  /// No description provided for @trashScopeToday.
  ///
  /// In zh, this message translates to:
  /// **'事务回收站'**
  String get trashScopeToday;

  /// No description provided for @trashEmpty.
  ///
  /// In zh, this message translates to:
  /// **'回收站是空的'**
  String get trashEmpty;

  /// No description provided for @addFirstTxn.
  ///
  /// In zh, this message translates to:
  /// **'记第一笔'**
  String get addFirstTxn;

  /// No description provided for @trashCount.
  ///
  /// In zh, this message translates to:
  /// **'{n} 条已删记录'**
  String trashCount(Object n);

  /// No description provided for @trashSub.
  ///
  /// In zh, this message translates to:
  /// **'删除的记录都在这里，可随时恢复'**
  String get trashSub;

  /// No description provided for @restore.
  ///
  /// In zh, this message translates to:
  /// **'恢复'**
  String get restore;

  /// No description provided for @movedToTrash.
  ///
  /// In zh, this message translates to:
  /// **'已移入回收站'**
  String get movedToTrash;

  /// No description provided for @selectionCount.
  ///
  /// In zh, this message translates to:
  /// **'已选 {n} 条'**
  String selectionCount(num n);

  /// No description provided for @selectionAll.
  ///
  /// In zh, this message translates to:
  /// **'全选'**
  String get selectionAll;

  /// No description provided for @deletedAtLine.
  ///
  /// In zh, this message translates to:
  /// **'删除于 {time}'**
  String deletedAtLine(Object time);

  /// No description provided for @trashTabDeleted.
  ///
  /// In zh, this message translates to:
  /// **'已删除'**
  String get trashTabDeleted;

  /// No description provided for @trashTabConflicts.
  ///
  /// In zh, this message translates to:
  /// **'冲突历史'**
  String get trashTabConflicts;

  /// No description provided for @conflictEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无冲突记录'**
  String get conflictEmpty;

  /// No description provided for @conflictSub.
  ///
  /// In zh, this message translates to:
  /// **'同步冲突时被覆盖的旧版本在此保留 30 天，可找回'**
  String get conflictSub;

  /// No description provided for @conflictLine.
  ///
  /// In zh, this message translates to:
  /// **'{loser} 的版本 · 覆盖于 {winner}'**
  String conflictLine(Object loser, Object winner);

  /// No description provided for @healthEmpty.
  ///
  /// In zh, this message translates to:
  /// **'还没有就诊记录'**
  String get healthEmpty;

  /// No description provided for @healthAdd.
  ///
  /// In zh, this message translates to:
  /// **'新增就诊'**
  String get healthAdd;

  /// No description provided for @healthEdit.
  ///
  /// In zh, this message translates to:
  /// **'编辑就诊'**
  String get healthEdit;

  /// No description provided for @healthDatePick.
  ///
  /// In zh, this message translates to:
  /// **'就诊日期 {date}'**
  String healthDatePick(Object date);

  /// No description provided for @healthOrg.
  ///
  /// In zh, this message translates to:
  /// **'医疗机构'**
  String get healthOrg;

  /// No description provided for @healthDepartment.
  ///
  /// In zh, this message translates to:
  /// **'科室'**
  String get healthDepartment;

  /// No description provided for @healthDoctor.
  ///
  /// In zh, this message translates to:
  /// **'医生'**
  String get healthDoctor;

  /// No description provided for @healthChiefComplaint.
  ///
  /// In zh, this message translates to:
  /// **'主诉'**
  String get healthChiefComplaint;

  /// No description provided for @healthDiagnosis.
  ///
  /// In zh, this message translates to:
  /// **'诊断（医生原话，手动录入）'**
  String get healthDiagnosis;

  /// No description provided for @healthTreatment.
  ///
  /// In zh, this message translates to:
  /// **'处置/用药摘要'**
  String get healthTreatment;

  /// No description provided for @healthFollowupPick.
  ///
  /// In zh, this message translates to:
  /// **'复诊日期（可选）'**
  String get healthFollowupPick;

  /// No description provided for @healthFollowupOn.
  ///
  /// In zh, this message translates to:
  /// **'复诊 {date}'**
  String healthFollowupOn(Object date);

  /// No description provided for @healthFollowupClear.
  ///
  /// In zh, this message translates to:
  /// **'清除复诊日期'**
  String get healthFollowupClear;

  /// No description provided for @healthNote.
  ///
  /// In zh, this message translates to:
  /// **'备注'**
  String get healthNote;

  /// No description provided for @healthVisitFallback.
  ///
  /// In zh, this message translates to:
  /// **'就诊'**
  String get healthVisitFallback;

  /// No description provided for @healthFollowupGen.
  ///
  /// In zh, this message translates to:
  /// **'生成复诊日程'**
  String get healthFollowupGen;

  /// No description provided for @healthFollowupDone.
  ///
  /// In zh, this message translates to:
  /// **'复诊日程已生成'**
  String get healthFollowupDone;

  /// No description provided for @healthFollowupSchTitle.
  ///
  /// In zh, this message translates to:
  /// **'复诊：{where}'**
  String healthFollowupSchTitle(Object where);

  /// No description provided for @healthYearLabel.
  ///
  /// In zh, this message translates to:
  /// **'{y} 年'**
  String healthYearLabel(Object y);

  /// No description provided for @healthConsentTitle.
  ///
  /// In zh, this message translates to:
  /// **'开启健康档案'**
  String get healthConsentTitle;

  /// No description provided for @healthConsentAgree.
  ///
  /// In zh, this message translates to:
  /// **'同意并开启'**
  String get healthConsentAgree;

  /// No description provided for @healthConsentLater.
  ///
  /// In zh, this message translates to:
  /// **'暂不开启'**
  String get healthConsentLater;

  /// No description provided for @healthConsentP1.
  ///
  /// In zh, this message translates to:
  /// **'记录内容：就诊记录、用药计划、体检指标，均由您手动录入。'**
  String get healthConsentP1;

  /// No description provided for @healthConsentP2.
  ///
  /// In zh, this message translates to:
  /// **'存储位置：仅保存在本机（本地加密）；开启云同步后健康数据强制端到端加密。'**
  String get healthConsentP2;

  /// No description provided for @healthConsentP3.
  ///
  /// In zh, this message translates to:
  /// **'保存期限：由您全权管理，可随时删除单条记录或清空全部健康数据。'**
  String get healthConsentP3;

  /// No description provided for @healthConsentP4.
  ///
  /// In zh, this message translates to:
  /// **'Abscondix不提供医疗建议、诊断或治疗，本功能仅做记录与提醒。'**
  String get healthConsentP4;

  /// No description provided for @healthTabVisits.
  ///
  /// In zh, this message translates to:
  /// **'就诊'**
  String get healthTabVisits;

  /// No description provided for @healthTabMetrics.
  ///
  /// In zh, this message translates to:
  /// **'指标'**
  String get healthTabMetrics;

  /// No description provided for @metricEmpty.
  ///
  /// In zh, this message translates to:
  /// **'还没有体检指标，录入后可按类型筛选'**
  String get metricEmpty;

  /// No description provided for @metricAdd.
  ///
  /// In zh, this message translates to:
  /// **'新增指标'**
  String get metricAdd;

  /// No description provided for @metricTrendTitle.
  ///
  /// In zh, this message translates to:
  /// **'趋势速览'**
  String get metricTrendTitle;

  /// No description provided for @metricEdit.
  ///
  /// In zh, this message translates to:
  /// **'编辑指标'**
  String get metricEdit;

  /// No description provided for @metricDatePick.
  ///
  /// In zh, this message translates to:
  /// **'测量日期 {date}'**
  String metricDatePick(Object date);

  /// No description provided for @metricTypeLabel.
  ///
  /// In zh, this message translates to:
  /// **'指标类型'**
  String get metricTypeLabel;

  /// No description provided for @metricTypeBp.
  ///
  /// In zh, this message translates to:
  /// **'血压'**
  String get metricTypeBp;

  /// No description provided for @metricTypeGlucose.
  ///
  /// In zh, this message translates to:
  /// **'血糖'**
  String get metricTypeGlucose;

  /// No description provided for @metricTypeWeight.
  ///
  /// In zh, this message translates to:
  /// **'体重'**
  String get metricTypeWeight;

  /// No description provided for @metricTypeHeight.
  ///
  /// In zh, this message translates to:
  /// **'身高'**
  String get metricTypeHeight;

  /// No description provided for @metricTypeHr.
  ///
  /// In zh, this message translates to:
  /// **'心率'**
  String get metricTypeHr;

  /// No description provided for @metricTypeTemp.
  ///
  /// In zh, this message translates to:
  /// **'体温'**
  String get metricTypeTemp;

  /// No description provided for @metricUnitBp.
  ///
  /// In zh, this message translates to:
  /// **'mmHg'**
  String get metricUnitBp;

  /// No description provided for @metricUnitGlucose.
  ///
  /// In zh, this message translates to:
  /// **'mmol/L'**
  String get metricUnitGlucose;

  /// No description provided for @metricUnitWeight.
  ///
  /// In zh, this message translates to:
  /// **'kg'**
  String get metricUnitWeight;

  /// No description provided for @metricUnitHeight.
  ///
  /// In zh, this message translates to:
  /// **'cm'**
  String get metricUnitHeight;

  /// No description provided for @metricUnitHr.
  ///
  /// In zh, this message translates to:
  /// **'次/分'**
  String get metricUnitHr;

  /// No description provided for @metricUnitTemp.
  ///
  /// In zh, this message translates to:
  /// **'℃'**
  String get metricUnitTemp;

  /// No description provided for @metricValueLabel.
  ///
  /// In zh, this message translates to:
  /// **'数值'**
  String get metricValueLabel;

  /// No description provided for @metricValueRequired.
  ///
  /// In zh, this message translates to:
  /// **'数值不能为空'**
  String get metricValueRequired;

  /// No description provided for @metricValueHint.
  ///
  /// In zh, this message translates to:
  /// **'如 120/80 或 65.5'**
  String get metricValueHint;

  /// No description provided for @metricAll.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get metricAll;

  /// No description provided for @metricLatest.
  ///
  /// In zh, this message translates to:
  /// **'最新'**
  String get metricLatest;

  /// No description provided for @metricEarliest.
  ///
  /// In zh, this message translates to:
  /// **'最早'**
  String get metricEarliest;

  /// No description provided for @metricCount.
  ///
  /// In zh, this message translates to:
  /// **'条数'**
  String get metricCount;

  /// No description provided for @metricCountN.
  ///
  /// In zh, this message translates to:
  /// **'{n} 条'**
  String metricCountN(Object n);

  /// No description provided for @syncWarnBadCipherSkip.
  ///
  /// In zh, this message translates to:
  /// **'跳过 {n} 行旧数据（服务器上旧口令时期加密的行，本机当前口令不可读，已忽略）'**
  String syncWarnBadCipherSkip(Object n);

  /// No description provided for @syncWarnGatedStalePush.
  ///
  /// In zh, this message translates to:
  /// **'新路由（日程/保险库/健康）推送失败——服务器升级后自动恢复，无需操作'**
  String get syncWarnGatedStalePush;

  /// No description provided for @syncWarnGatedStalePull.
  ///
  /// In zh, this message translates to:
  /// **'新路由（日程/保险库/健康）拉取失败——服务器升级后自动恢复，无需操作'**
  String get syncWarnGatedStalePull;

  /// No description provided for @syncWarnPhotoBlobFailed.
  ///
  /// In zh, this message translates to:
  /// **'照片通道失败：{detail}'**
  String syncWarnPhotoBlobFailed(Object detail);

  /// No description provided for @syncWarnPhotoBlobDropped.
  ///
  /// In zh, this message translates to:
  /// **'照片通道丢弃 {n} 个校验不符的数据块'**
  String syncWarnPhotoBlobDropped(Object n);

  /// No description provided for @healthTabMeds.
  ///
  /// In zh, this message translates to:
  /// **'用药'**
  String get healthTabMeds;

  /// No description provided for @medEmpty.
  ///
  /// In zh, this message translates to:
  /// **'还没有用药计划'**
  String get medEmpty;

  /// No description provided for @medAdd.
  ///
  /// In zh, this message translates to:
  /// **'新增用药'**
  String get medAdd;

  /// No description provided for @medEdit.
  ///
  /// In zh, this message translates to:
  /// **'编辑用药'**
  String get medEdit;

  /// No description provided for @medName.
  ///
  /// In zh, this message translates to:
  /// **'药名'**
  String get medName;

  /// No description provided for @medDosage.
  ///
  /// In zh, this message translates to:
  /// **'剂量（如 1 片 250mg）'**
  String get medDosage;

  /// No description provided for @medTimes.
  ///
  /// In zh, this message translates to:
  /// **'每日时刻'**
  String get medTimes;

  /// No description provided for @medAddTime.
  ///
  /// In zh, this message translates to:
  /// **'加时刻'**
  String get medAddTime;

  /// No description provided for @medStartPick.
  ///
  /// In zh, this message translates to:
  /// **'起始 {date}'**
  String medStartPick(Object date);

  /// No description provided for @medEndPick.
  ///
  /// In zh, this message translates to:
  /// **'结束日期（可空=长期）'**
  String get medEndPick;

  /// No description provided for @medEndsOn.
  ///
  /// In zh, this message translates to:
  /// **'至 {date}'**
  String medEndsOn(Object date);

  /// No description provided for @medEndClear.
  ///
  /// In zh, this message translates to:
  /// **'清除结束日期'**
  String get medEndClear;

  /// No description provided for @medOngoing.
  ///
  /// In zh, this message translates to:
  /// **'长期'**
  String get medOngoing;

  /// No description provided for @medRemind.
  ///
  /// In zh, this message translates to:
  /// **'到点提醒'**
  String get medRemind;

  /// No description provided for @medRemindOn.
  ///
  /// In zh, this message translates to:
  /// **'提醒开'**
  String get medRemindOn;

  /// No description provided for @healthTabExams.
  ///
  /// In zh, this message translates to:
  /// **'检查'**
  String get healthTabExams;

  /// No description provided for @examEmpty.
  ///
  /// In zh, this message translates to:
  /// **'还没有检查记录'**
  String get examEmpty;

  /// No description provided for @examAdd.
  ///
  /// In zh, this message translates to:
  /// **'新增检查'**
  String get examAdd;

  /// No description provided for @examEdit.
  ///
  /// In zh, this message translates to:
  /// **'编辑检查'**
  String get examEdit;

  /// No description provided for @examDatePick.
  ///
  /// In zh, this message translates to:
  /// **'检查日期 {date}'**
  String examDatePick(Object date);

  /// No description provided for @examKind.
  ///
  /// In zh, this message translates to:
  /// **'检查类型'**
  String get examKind;

  /// No description provided for @examKindExam.
  ///
  /// In zh, this message translates to:
  /// **'体检'**
  String get examKindExam;

  /// No description provided for @examKindBlood.
  ///
  /// In zh, this message translates to:
  /// **'血检'**
  String get examKindBlood;

  /// No description provided for @examKindImaging.
  ///
  /// In zh, this message translates to:
  /// **'影像'**
  String get examKindImaging;

  /// No description provided for @examKindOther.
  ///
  /// In zh, this message translates to:
  /// **'其他'**
  String get examKindOther;

  /// No description provided for @examOrg.
  ///
  /// In zh, this message translates to:
  /// **'检查机构'**
  String get examOrg;

  /// No description provided for @examItems.
  ///
  /// In zh, this message translates to:
  /// **'项目与结果（每行一条，如：血常规 正常）'**
  String get examItems;

  /// No description provided for @examConclusion.
  ///
  /// In zh, this message translates to:
  /// **'结论/小结'**
  String get examConclusion;

  /// No description provided for @examPhotoN.
  ///
  /// In zh, this message translates to:
  /// **'{n} 张照片'**
  String examPhotoN(Object n);

  /// No description provided for @exportRowsN.
  ///
  /// In zh, this message translates to:
  /// **'{n} 行'**
  String exportRowsN(Object n);

  /// No description provided for @photoImageFilter.
  ///
  /// In zh, this message translates to:
  /// **'图片'**
  String get photoImageFilter;

  /// No description provided for @photoSourceTakeCamera.
  ///
  /// In zh, this message translates to:
  /// **'拍照'**
  String get photoSourceTakeCamera;

  /// No description provided for @photoSourceFromGallery.
  ///
  /// In zh, this message translates to:
  /// **'从相册选择'**
  String get photoSourceFromGallery;

  /// No description provided for @photoSourceTitle.
  ///
  /// In zh, this message translates to:
  /// **'添加照片'**
  String get photoSourceTitle;

  /// No description provided for @kitTitle.
  ///
  /// In zh, this message translates to:
  /// **'应急包'**
  String get kitTitle;

  /// No description provided for @kitIntro.
  ///
  /// In zh, this message translates to:
  /// **'把重要数据预先打包托付给指定联系人：当你遇到意外、长期无法使用账号时，对方可以领取。对方请求后有等待期，期间你随时可否决，你的正常使用也会自动顺延可领取时间。内容加密上传，服务器无法解密。'**
  String get kitIntro;

  /// No description provided for @kitWaitDays.
  ///
  /// In zh, this message translates to:
  /// **'等待期'**
  String get kitWaitDays;

  /// No description provided for @kitWaitDaysCustom.
  ///
  /// In zh, this message translates to:
  /// **'自定义天数'**
  String get kitWaitDaysCustom;

  /// No description provided for @kitWaitDaysInvalid.
  ///
  /// In zh, this message translates to:
  /// **'自定义等待期须为 {min}-{max} 天'**
  String kitWaitDaysInvalid(Object min, Object max);

  /// No description provided for @kitMaterialBody.
  ///
  /// In zh, this message translates to:
  /// **'Abscondix应急包领取材料\n领取链接：{url}\n领取码：{code}\n打开链接输入领取码即可（等待期后）。'**
  String kitMaterialBody(Object url, Object code);

  /// No description provided for @kitWaitDaysHint.
  ///
  /// In zh, this message translates to:
  /// **'联系人请求后需等待 N 天才能领取；期间你任何一次打开 App 都会自动顺延。'**
  String get kitWaitDaysHint;

  /// No description provided for @kitDaysUnit.
  ///
  /// In zh, this message translates to:
  /// **'天'**
  String get kitDaysUnit;

  /// No description provided for @kitDomains.
  ///
  /// In zh, this message translates to:
  /// **'装包范围'**
  String get kitDomains;

  /// No description provided for @kitVaultPick.
  ///
  /// In zh, this message translates to:
  /// **'保险库条目（默认不含；勾选后联系人将长期持有该凭据明文）'**
  String get kitVaultPick;

  /// No description provided for @kitVaultEmpty.
  ///
  /// In zh, this message translates to:
  /// **'保险库暂无条目'**
  String get kitVaultEmpty;

  /// No description provided for @kitNote.
  ///
  /// In zh, this message translates to:
  /// **'留言'**
  String get kitNote;

  /// No description provided for @kitNoteHint.
  ///
  /// In zh, this message translates to:
  /// **'给联系人的交代事项（可选）'**
  String get kitNoteHint;

  /// No description provided for @kitContacts.
  ///
  /// In zh, this message translates to:
  /// **'联系人（1-3 位，各自独立档位）'**
  String get kitContacts;

  /// No description provided for @kitAddContact.
  ///
  /// In zh, this message translates to:
  /// **'添加联系人'**
  String get kitAddContact;

  /// No description provided for @kitClaimCode.
  ///
  /// In zh, this message translates to:
  /// **'领取码'**
  String get kitClaimCode;

  /// No description provided for @kitRegenerate.
  ///
  /// In zh, this message translates to:
  /// **'重新生成'**
  String get kitRegenerate;

  /// No description provided for @kitSave.
  ///
  /// In zh, this message translates to:
  /// **'装包并保存'**
  String get kitSave;

  /// No description provided for @kitSavedTitle.
  ///
  /// In zh, this message translates to:
  /// **'已装包——请立即交付领取材料'**
  String get kitSavedTitle;

  /// No description provided for @kitClaimMaterialHint.
  ///
  /// In zh, this message translates to:
  /// **'领取材料（领取链接+领取码）请带外交给联系人；打开链接输入领取码即可（等待期后）。领取码可在编辑联系人时重新生成，转交后请妥善保存。'**
  String get kitClaimMaterialHint;

  /// No description provided for @kitSlotLabel.
  ///
  /// In zh, this message translates to:
  /// **'槽位'**
  String get kitSlotLabel;

  /// No description provided for @kitMaterialCopied.
  ///
  /// In zh, this message translates to:
  /// **'已交付，关闭'**
  String get kitMaterialCopied;

  /// No description provided for @kitErrNoContact.
  ///
  /// In zh, this message translates to:
  /// **'请至少添加一位联系人'**
  String get kitErrNoContact;

  /// No description provided for @kitErrNoContent.
  ///
  /// In zh, this message translates to:
  /// **'请至少选择一个装包范围或保险库条目'**
  String get kitErrNoContent;

  /// No description provided for @kitStatusTitle.
  ///
  /// In zh, this message translates to:
  /// **'应急包状态'**
  String get kitStatusTitle;

  /// No description provided for @kitBlobSize.
  ///
  /// In zh, this message translates to:
  /// **'包大小'**
  String get kitBlobSize;

  /// No description provided for @kitUpdatedAt.
  ///
  /// In zh, this message translates to:
  /// **'更新于'**
  String get kitUpdatedAt;

  /// No description provided for @kitRequests.
  ///
  /// In zh, this message translates to:
  /// **'访问请求'**
  String get kitRequests;

  /// No description provided for @kitNoRequests.
  ///
  /// In zh, this message translates to:
  /// **'暂无进行中的请求'**
  String get kitNoRequests;

  /// No description provided for @kitRequestedAt.
  ///
  /// In zh, this message translates to:
  /// **'请求于'**
  String get kitRequestedAt;

  /// No description provided for @kitReadyAt.
  ///
  /// In zh, this message translates to:
  /// **'将于'**
  String get kitReadyAt;

  /// No description provided for @kitVeto.
  ///
  /// In zh, this message translates to:
  /// **'否决'**
  String get kitVeto;

  /// No description provided for @kitVetoDone.
  ///
  /// In zh, this message translates to:
  /// **'已否决该请求'**
  String get kitVetoDone;

  /// No description provided for @kitVetoFail.
  ///
  /// In zh, this message translates to:
  /// **'否决失败，请重试'**
  String get kitVetoFail;

  /// No description provided for @kitClaimMaterialTitle.
  ///
  /// In zh, this message translates to:
  /// **'领取材料'**
  String get kitClaimMaterialTitle;

  /// No description provided for @kitMaterialsLocked.
  ///
  /// In zh, this message translates to:
  /// **'保险库未解锁，无法查看领取材料'**
  String get kitMaterialsLocked;

  /// No description provided for @kitLoadFail.
  ///
  /// In zh, this message translates to:
  /// **'应急包数据加载失败（网络或服务器不可用）'**
  String get kitLoadFail;

  /// No description provided for @kitRepack.
  ///
  /// In zh, this message translates to:
  /// **'重新装包'**
  String get kitRepack;

  /// No description provided for @kitDelete.
  ///
  /// In zh, this message translates to:
  /// **'删除应急包'**
  String get kitDelete;

  /// No description provided for @kitConfirmDelete.
  ///
  /// In zh, this message translates to:
  /// **'删除后联系人将无法领取（已领取的内容无法撤回）。确定删除？'**
  String get kitConfirmDelete;

  /// No description provided for @kitDeleted.
  ///
  /// In zh, this message translates to:
  /// **'已删除应急包'**
  String get kitDeleted;

  /// No description provided for @kitDeleteFail.
  ///
  /// In zh, this message translates to:
  /// **'删除失败，请重试'**
  String get kitDeleteFail;

  /// No description provided for @kitShareButton.
  ///
  /// In zh, this message translates to:
  /// **'转发 / 保存图片'**
  String get kitShareButton;

  /// No description provided for @kitCopyButton.
  ///
  /// In zh, this message translates to:
  /// **'复制文本'**
  String get kitCopyButton;

  /// No description provided for @kitCopiedDone.
  ///
  /// In zh, this message translates to:
  /// **'领取材料已复制'**
  String get kitCopiedDone;

  /// No description provided for @kitShareUnsupported.
  ///
  /// In zh, this message translates to:
  /// **'此平台不支持系统分享——请用「复制文本」'**
  String get kitShareUnsupported;

  /// No description provided for @kitContentTitle.
  ///
  /// In zh, this message translates to:
  /// **'包内容'**
  String get kitContentTitle;

  /// No description provided for @kitRowsUnit.
  ///
  /// In zh, this message translates to:
  /// **'行'**
  String get kitRowsUnit;

  /// No description provided for @kitVaultPickShort.
  ///
  /// In zh, this message translates to:
  /// **'保险库'**
  String get kitVaultPickShort;

  /// No description provided for @kitFilesSection.
  ///
  /// In zh, this message translates to:
  /// **'随包文件（所有应急包共用）'**
  String get kitFilesSection;

  /// No description provided for @kitFilesEmpty.
  ///
  /// In zh, this message translates to:
  /// **'遗嘱扫描件、合同等任意文件可随包交付——文件加密存储，领取人解包后在 files/ 内获得原件'**
  String get kitFilesEmpty;

  /// No description provided for @kitFilesAdd.
  ///
  /// In zh, this message translates to:
  /// **'添加文件'**
  String get kitFilesAdd;

  /// No description provided for @kitContentHint.
  ///
  /// In zh, this message translates to:
  /// **'以上为当前库实时统计；数据变化后自动重打包同步进包（改名/增删/加照片均触发）。'**
  String get kitContentHint;

  /// No description provided for @kitAddNew.
  ///
  /// In zh, this message translates to:
  /// **'新增应急包'**
  String get kitAddNew;

  /// No description provided for @visitEmptyLight.
  ///
  /// In zh, this message translates to:
  /// **'暂无就诊记录（检查记录在下方）'**
  String get visitEmptyLight;

  /// No description provided for @kitEmptyHint.
  ///
  /// In zh, this message translates to:
  /// **'还没有应急包——点右下角 + 创建你的第一份'**
  String get kitEmptyHint;

  /// No description provided for @kitLimitHint.
  ///
  /// In zh, this message translates to:
  /// **'已达应急包数量上限'**
  String get kitLimitHint;

  /// No description provided for @kitContactsUnit.
  ///
  /// In zh, this message translates to:
  /// **'位联系人'**
  String get kitContactsUnit;

  /// No description provided for @kitPendingN.
  ///
  /// In zh, this message translates to:
  /// **'{n} 个进行中的请求（最早可领 {date}）'**
  String kitPendingN(Object n, Object date);

  /// No description provided for @kitConfigure.
  ///
  /// In zh, this message translates to:
  /// **'配置应急包'**
  String get kitConfigure;

  /// No description provided for @kitEdit.
  ///
  /// In zh, this message translates to:
  /// **'编辑配置'**
  String get kitEdit;

  /// No description provided for @kitRepacked.
  ///
  /// In zh, this message translates to:
  /// **'已重新装包'**
  String get kitRepacked;

  /// No description provided for @kitUnlockToView.
  ///
  /// In zh, this message translates to:
  /// **'解锁查看'**
  String get kitUnlockToView;

  /// No description provided for @kitUnlockPassphraseLabel.
  ///
  /// In zh, this message translates to:
  /// **'主口令'**
  String get kitUnlockPassphraseLabel;

  /// No description provided for @kitUnlocked.
  ///
  /// In zh, this message translates to:
  /// **'已解锁'**
  String get kitUnlocked;

  /// No description provided for @kitUnlockFail.
  ///
  /// In zh, this message translates to:
  /// **'口令不正确或解锁失败'**
  String get kitUnlockFail;

  /// No description provided for @kitClaimedOn.
  ///
  /// In zh, this message translates to:
  /// **'已领取'**
  String get kitClaimedOn;

  /// No description provided for @kitVetoedOn.
  ///
  /// In zh, this message translates to:
  /// **'已被否决'**
  String get kitVetoedOn;

  /// No description provided for @receiptScanTooltip.
  ///
  /// In zh, this message translates to:
  /// **'扫描收据自动记账'**
  String get receiptScanTooltip;

  /// No description provided for @receiptScanBtn.
  ///
  /// In zh, this message translates to:
  /// **'扫收据'**
  String get receiptScanBtn;

  /// No description provided for @regNickLabel.
  ///
  /// In zh, this message translates to:
  /// **'昵称'**
  String get regNickLabel;

  /// No description provided for @regAvatarLabel.
  ///
  /// In zh, this message translates to:
  /// **'头像'**
  String get regAvatarLabel;

  /// No description provided for @accProfileEntry.
  ///
  /// In zh, this message translates to:
  /// **'昵称与头像'**
  String get accProfileEntry;

  /// No description provided for @accProfileRefreshServer.
  ///
  /// In zh, this message translates to:
  /// **'从服务器刷新资料'**
  String get accProfileRefreshServer;

  /// No description provided for @accProfileRefreshConfirm.
  ///
  /// In zh, this message translates to:
  /// **'将只删除本机资料缓存，并从服务器重新拉取昵称/头像；不影响账目、物品等其他数据。确定？'**
  String get accProfileRefreshConfirm;

  /// No description provided for @accProfileRefreshDone.
  ///
  /// In zh, this message translates to:
  /// **'已从服务器刷新资料'**
  String get accProfileRefreshDone;

  /// No description provided for @accProfileRefreshMissing.
  ///
  /// In zh, this message translates to:
  /// **'服务器没有可用资料，请先在其他设备保存昵称/头像'**
  String get accProfileRefreshMissing;

  /// No description provided for @accProfileSaved.
  ///
  /// In zh, this message translates to:
  /// **'资料已更新'**
  String get accProfileSaved;

  /// No description provided for @accProfileNeedName.
  ///
  /// In zh, this message translates to:
  /// **'昵称不能为空'**
  String get accProfileNeedName;

  /// No description provided for @layoutEditEntry.
  ///
  /// In zh, this message translates to:
  /// **'编辑布局'**
  String get layoutEditEntry;

  /// No description provided for @avatarNotImage.
  ///
  /// In zh, this message translates to:
  /// **'所选文件不是有效图片，请重选'**
  String get avatarNotImage;

  /// No description provided for @storageUsageTitle.
  ///
  /// In zh, this message translates to:
  /// **'存储用量（本机 / 云端）'**
  String get storageUsageTitle;

  /// No description provided for @storageLabelRecords.
  ///
  /// In zh, this message translates to:
  /// **'密文记录'**
  String get storageLabelRecords;

  /// No description provided for @storageLabelFiles.
  ///
  /// In zh, this message translates to:
  /// **'文件'**
  String get storageLabelFiles;

  /// No description provided for @storageLabelBackup.
  ///
  /// In zh, this message translates to:
  /// **'备份'**
  String get storageLabelBackup;

  /// No description provided for @storageLabelSpace.
  ///
  /// In zh, this message translates to:
  /// **'占用空间'**
  String get storageLabelSpace;

  /// No description provided for @storagePieTitle.
  ///
  /// In zh, this message translates to:
  /// **'云端空间构成'**
  String get storagePieTitle;

  /// No description provided for @storageCountHint.
  ///
  /// In zh, this message translates to:
  /// **'计数含回收站待清行；云端为账号级（多设备合计）'**
  String get storageCountHint;

  /// No description provided for @noteTitle.
  ///
  /// In zh, this message translates to:
  /// **'速记'**
  String get noteTitle;

  /// No description provided for @noteFieldTitle.
  ///
  /// In zh, this message translates to:
  /// **'标题（可选）'**
  String get noteFieldTitle;

  /// No description provided for @noteFieldContent.
  ///
  /// In zh, this message translates to:
  /// **'内容'**
  String get noteFieldContent;

  /// No description provided for @noteEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无速记——点右下角 + 写一条'**
  String get noteEmpty;

  /// No description provided for @dataAddMedia.
  ///
  /// In zh, this message translates to:
  /// **'照片 / 视频 / 录音 / 文件'**
  String get dataAddMedia;

  /// No description provided for @dataAddVault.
  ///
  /// In zh, this message translates to:
  /// **'密码 / 证件 / 银行卡等'**
  String get dataAddVault;

  /// No description provided for @dataAddPlace.
  ///
  /// In zh, this message translates to:
  /// **'地点'**
  String get dataAddPlace;

  /// No description provided for @dataCatPhoto.
  ///
  /// In zh, this message translates to:
  /// **'照片'**
  String get dataCatPhoto;

  /// No description provided for @dataCatVideo.
  ///
  /// In zh, this message translates to:
  /// **'视频'**
  String get dataCatVideo;

  /// No description provided for @dataCatAudio.
  ///
  /// In zh, this message translates to:
  /// **'录音'**
  String get dataCatAudio;

  /// No description provided for @dataCatFile.
  ///
  /// In zh, this message translates to:
  /// **'文件'**
  String get dataCatFile;

  /// No description provided for @dataCatPlace.
  ///
  /// In zh, this message translates to:
  /// **'地点'**
  String get dataCatPlace;

  /// No description provided for @dataCatAdd.
  ///
  /// In zh, this message translates to:
  /// **'添加'**
  String get dataCatAdd;

  /// No description provided for @dataCatOrderEdit.
  ///
  /// In zh, this message translates to:
  /// **'资料分类顺序'**
  String get dataCatOrderEdit;

  /// No description provided for @vaultBoxEmpty.
  ///
  /// In zh, this message translates to:
  /// **'保险箱是空的——从各格挑选条目挪入，想加锁的都在这'**
  String get vaultBoxEmpty;

  /// No description provided for @vaultBoxMoveOut.
  ///
  /// In zh, this message translates to:
  /// **'移出保险箱'**
  String get vaultBoxMoveOut;

  /// No description provided for @vaultBoxPickTitle.
  ///
  /// In zh, this message translates to:
  /// **'挑选条目挪入保险箱'**
  String get vaultBoxPickTitle;

  /// No description provided for @dataEmptyTitle.
  ///
  /// In zh, this message translates to:
  /// **'资料库还是空的'**
  String get dataEmptyTitle;

  /// No description provided for @dataEmptyHint.
  ///
  /// In zh, this message translates to:
  /// **'照片、密码、证件、银行卡、地点、速记……各类资料都存这里；想加锁保护的，挪进保险箱。'**
  String get dataEmptyHint;

  /// No description provided for @singleTabTitle.
  ///
  /// In zh, this message translates to:
  /// **'应用已在其他标签页打开'**
  String get singleTabTitle;

  /// No description provided for @singleTabBody.
  ///
  /// In zh, this message translates to:
  /// **'为保护数据安全，同一浏览器只支持一个标签页。请回到已打开的标签页继续使用；关闭它后刷新本页即可在此打开。'**
  String get singleTabBody;

  /// No description provided for @storageTotalUsed.
  ///
  /// In zh, this message translates to:
  /// **'总用量'**
  String get storageTotalUsed;

  /// No description provided for @storageUnlimited.
  ///
  /// In zh, this message translates to:
  /// **'不限'**
  String get storageUnlimited;

  /// No description provided for @storageCloudUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'云端用量需登录账号（旧服务器暂不支持）'**
  String get storageCloudUnavailable;

  /// No description provided for @receiptScanEmpty.
  ///
  /// In zh, this message translates to:
  /// **'未识别到收据文字'**
  String get receiptScanEmpty;

  /// No description provided for @receiptScanNoAmount.
  ///
  /// In zh, this message translates to:
  /// **'未识别到金额，请手动填写'**
  String get receiptScanNoAmount;

  /// No description provided for @bellStyleTitle.
  ///
  /// In zh, this message translates to:
  /// **'铃声音色'**
  String get bellStyleTitle;

  /// No description provided for @bellStyleMarimba.
  ///
  /// In zh, this message translates to:
  /// **'马林巴（默认）'**
  String get bellStyleMarimba;

  /// No description provided for @bellStyleAlarm.
  ///
  /// In zh, this message translates to:
  /// **'渐强闹钟'**
  String get bellStyleAlarm;

  /// No description provided for @bellStyleAscending.
  ///
  /// In zh, this message translates to:
  /// **'明快上行'**
  String get bellStyleAscending;

  /// No description provided for @bellStyleBouncy.
  ///
  /// In zh, this message translates to:
  /// **'欢快跳音'**
  String get bellStyleBouncy;

  /// No description provided for @bellStyleDuet.
  ///
  /// In zh, this message translates to:
  /// **'马林巴对答'**
  String get bellStyleDuet;

  /// No description provided for @bellStyleLullaby.
  ///
  /// In zh, this message translates to:
  /// **'卡林巴温柔'**
  String get bellStyleLullaby;

  /// No description provided for @ocrTurnToText.
  ///
  /// In zh, this message translates to:
  /// **'转文字'**
  String get ocrTurnToText;

  /// No description provided for @ocrResultTitle.
  ///
  /// In zh, this message translates to:
  /// **'识别结果'**
  String get ocrResultTitle;

  /// No description provided for @ocrWriteIn.
  ///
  /// In zh, this message translates to:
  /// **'写入记录'**
  String get ocrWriteIn;

  /// No description provided for @ocrCopy.
  ///
  /// In zh, this message translates to:
  /// **'复制'**
  String get ocrCopy;

  /// No description provided for @ocrEmpty.
  ///
  /// In zh, this message translates to:
  /// **'未识别到文字'**
  String get ocrEmpty;

  /// No description provided for @ocrFailed.
  ///
  /// In zh, this message translates to:
  /// **'识别失败，重试或手动输入'**
  String get ocrFailed;

  /// No description provided for @ocrNotSupported.
  ///
  /// In zh, this message translates to:
  /// **'当前设备不支持文字识别'**
  String get ocrNotSupported;

  /// No description provided for @ocrFbLink.
  ///
  /// In zh, this message translates to:
  /// **'识别不准？反馈改进'**
  String get ocrFbLink;

  /// No description provided for @ocrFbDialogTitle.
  ///
  /// In zh, this message translates to:
  /// **'反馈改进识别'**
  String get ocrFbDialogTitle;

  /// No description provided for @ocrFbDialogBody.
  ///
  /// In zh, this message translates to:
  /// **'反馈邮件将由官方客服读取，附件单据照片仅用于改进识别算法，不作其他用途。发送前你可以在邮件客户端中查看或删除附件。识别内容不会自动上传——只有你主动发送的邮件才会离开设备。'**
  String get ocrFbDialogBody;

  /// No description provided for @ocrFbGo.
  ///
  /// In zh, this message translates to:
  /// **'继续反馈'**
  String get ocrFbGo;

  /// No description provided for @ocrFbMailSubject.
  ///
  /// In zh, this message translates to:
  /// **'[OCR] 识别质量反馈'**
  String get ocrFbMailSubject;

  /// No description provided for @ocrFbMailBody.
  ///
  /// In zh, this message translates to:
  /// **'请描述识别问题（单据类型、识别错了什么）：\n\n\n请附上原单据照片（在邮件中添加附件）——仅用于改进识别算法。\n\n——\nApp 版本：{version}\n平台：{platform}'**
  String ocrFbMailBody(Object platform, Object version);

  /// No description provided for @groupSectionTitle.
  ///
  /// In zh, this message translates to:
  /// **'家庭共享'**
  String get groupSectionTitle;

  /// No description provided for @groupPageTitle.
  ///
  /// In zh, this message translates to:
  /// **'家庭共享'**
  String get groupPageTitle;

  /// No description provided for @groupEmpty.
  ///
  /// In zh, this message translates to:
  /// **'还没有家庭组'**
  String get groupEmpty;

  /// No description provided for @groupCreate.
  ///
  /// In zh, this message translates to:
  /// **'创建家庭组'**
  String get groupCreate;

  /// No description provided for @groupCreateHint.
  ///
  /// In zh, this message translates to:
  /// **'组名（如：我们的家）'**
  String get groupCreateHint;

  /// No description provided for @groupJoin.
  ///
  /// In zh, this message translates to:
  /// **'加入家庭组'**
  String get groupJoin;

  /// No description provided for @groupJoinHint.
  ///
  /// In zh, this message translates to:
  /// **'输入邀请码'**
  String get groupJoinHint;

  /// No description provided for @groupRoleReadwrite.
  ///
  /// In zh, this message translates to:
  /// **'可读写'**
  String get groupRoleReadwrite;

  /// No description provided for @groupRoleReadonly.
  ///
  /// In zh, this message translates to:
  /// **'只读'**
  String get groupRoleReadonly;

  /// No description provided for @groupMembersTitle.
  ///
  /// In zh, this message translates to:
  /// **'成员'**
  String get groupMembersTitle;

  /// No description provided for @groupInvite.
  ///
  /// In zh, this message translates to:
  /// **'邀请成员'**
  String get groupInvite;

  /// No description provided for @groupInviteTitle.
  ///
  /// In zh, this message translates to:
  /// **'邀请成员'**
  String get groupInviteTitle;

  /// No description provided for @groupInviteHint.
  ///
  /// In zh, this message translates to:
  /// **'把邀请码或二维码发给家人。一次性，默认 7 天有效。'**
  String get groupInviteHint;

  /// No description provided for @groupInviteRoleLabel.
  ///
  /// In zh, this message translates to:
  /// **'新成员权限'**
  String get groupInviteRoleLabel;

  /// No description provided for @groupCopyCode.
  ///
  /// In zh, this message translates to:
  /// **'复制邀请码'**
  String get groupCopyCode;

  /// No description provided for @groupCopied.
  ///
  /// In zh, this message translates to:
  /// **'已复制'**
  String get groupCopied;

  /// No description provided for @groupCreated.
  ///
  /// In zh, this message translates to:
  /// **'已创建家庭组'**
  String get groupCreated;

  /// No description provided for @groupJoined.
  ///
  /// In zh, this message translates to:
  /// **'已加入家庭组'**
  String get groupJoined;

  /// No description provided for @groupLeave.
  ///
  /// In zh, this message translates to:
  /// **'退出家庭组'**
  String get groupLeave;

  /// No description provided for @groupLeaveConfirm.
  ///
  /// In zh, this message translates to:
  /// **'退出后将无法看到该组的共享数据。'**
  String get groupLeaveConfirm;

  /// No description provided for @groupDissolve.
  ///
  /// In zh, this message translates to:
  /// **'解散家庭组'**
  String get groupDissolve;

  /// No description provided for @groupDissolveConfirm.
  ///
  /// In zh, this message translates to:
  /// **'解散后所有成员将失去该组的共享访问，且不可恢复。'**
  String get groupDissolveConfirm;

  /// No description provided for @groupRemoveMember.
  ///
  /// In zh, this message translates to:
  /// **'移除成员'**
  String get groupRemoveMember;

  /// No description provided for @groupRemoveConfirm.
  ///
  /// In zh, this message translates to:
  /// **'移除后该成员将无法再看到共享数据。'**
  String get groupRemoveConfirm;

  /// No description provided for @groupMakeReadwrite.
  ///
  /// In zh, this message translates to:
  /// **'设为可读写'**
  String get groupMakeReadwrite;

  /// No description provided for @groupMakeReadonly.
  ///
  /// In zh, this message translates to:
  /// **'设为只读'**
  String get groupMakeReadonly;

  /// No description provided for @groupMeSuffix.
  ///
  /// In zh, this message translates to:
  /// **'（我）'**
  String get groupMeSuffix;

  /// No description provided for @groupOwnerBadge.
  ///
  /// In zh, this message translates to:
  /// **'创建者'**
  String get groupOwnerBadge;

  /// No description provided for @bookShare.
  ///
  /// In zh, this message translates to:
  /// **'共享到家庭组'**
  String get bookShare;

  /// No description provided for @bookSharedTooltip.
  ///
  /// In zh, this message translates to:
  /// **'家庭共享中'**
  String get bookSharedTooltip;

  /// No description provided for @ledgerPickBook.
  ///
  /// In zh, this message translates to:
  /// **'选择账本'**
  String get ledgerPickBook;

  /// No description provided for @ledgerMyBooks.
  ///
  /// In zh, this message translates to:
  /// **'我的账本'**
  String get ledgerMyBooks;

  /// No description provided for @ledgerFamilyBooks.
  ///
  /// In zh, this message translates to:
  /// **'家庭账本'**
  String get ledgerFamilyBooks;

  /// No description provided for @groupInvitesManage.
  ///
  /// In zh, this message translates to:
  /// **'邀请管理'**
  String get groupInvitesManage;

  /// No description provided for @groupInviteRevoke.
  ///
  /// In zh, this message translates to:
  /// **'吊销'**
  String get groupInviteRevoke;

  /// No description provided for @groupInviteRevokeConfirm.
  ///
  /// In zh, this message translates to:
  /// **'吊销后该邀请码立即失效。'**
  String get groupInviteRevokeConfirm;

  /// No description provided for @groupInviteNone.
  ///
  /// In zh, this message translates to:
  /// **'没有有效邀请'**
  String get groupInviteNone;

  /// No description provided for @groupInviteUsed.
  ///
  /// In zh, this message translates to:
  /// **'已用 {used}/{max}'**
  String groupInviteUsed(Object used, Object max);

  /// No description provided for @groupRotating.
  ///
  /// In zh, this message translates to:
  /// **'正在轮换共享密钥…'**
  String get groupRotating;

  /// No description provided for @groupRotatedDone.
  ///
  /// In zh, this message translates to:
  /// **'已轮换共享密钥'**
  String get groupRotatedDone;

  /// No description provided for @groupRotateFailed.
  ///
  /// In zh, this message translates to:
  /// **'密钥轮换失败：{error}'**
  String groupRotateFailed(Object error);

  /// No description provided for @groupShareScope.
  ///
  /// In zh, this message translates to:
  /// **'共享范围'**
  String get groupShareScope;

  /// No description provided for @shareTreeEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无内容'**
  String get shareTreeEmpty;

  /// No description provided for @shareRowInheritedTooltip.
  ///
  /// In zh, this message translates to:
  /// **'由上级共享范围（域/分类）覆盖——先取消上级才能调整单条'**
  String get shareRowInheritedTooltip;

  /// No description provided for @shareTreeRecentLimit.
  ///
  /// In zh, this message translates to:
  /// **'仅显示最近 50 条，更早内容请先在对应页面查看'**
  String get shareTreeRecentLimit;

  /// No description provided for @groupJoinOpenTitle.
  ///
  /// In zh, this message translates to:
  /// **'允许新成员加入'**
  String get groupJoinOpenTitle;

  /// No description provided for @groupJoinOpenSub.
  ///
  /// In zh, this message translates to:
  /// **'关闭后所有邀请码暂停兑换，已加入成员不受影响'**
  String get groupJoinOpenSub;

  /// No description provided for @inviteStatusActive.
  ///
  /// In zh, this message translates to:
  /// **'有效'**
  String get inviteStatusActive;

  /// No description provided for @inviteStatusUsed.
  ///
  /// In zh, this message translates to:
  /// **'已用完'**
  String get inviteStatusUsed;

  /// No description provided for @inviteStatusExpired.
  ///
  /// In zh, this message translates to:
  /// **'已过期'**
  String get inviteStatusExpired;

  /// No description provided for @inviteStatusRevoked.
  ///
  /// In zh, this message translates to:
  /// **'已吊销'**
  String get inviteStatusRevoked;

  /// No description provided for @groupRoleReadwriteSub.
  ///
  /// In zh, this message translates to:
  /// **'可记账、编辑并共享自己的内容'**
  String get groupRoleReadwriteSub;

  /// No description provided for @groupRoleReadonlySub.
  ///
  /// In zh, this message translates to:
  /// **'仅查看共享内容'**
  String get groupRoleReadonlySub;

  /// No description provided for @groupScanJoin.
  ///
  /// In zh, this message translates to:
  /// **'扫码加入'**
  String get groupScanJoin;

  /// No description provided for @inviteShowQr.
  ///
  /// In zh, this message translates to:
  /// **'显示二维码'**
  String get inviteShowQr;

  /// No description provided for @groupMembersLoadError.
  ///
  /// In zh, this message translates to:
  /// **'成员加载失败——若你已被移出该组，本地旧数据仅作参考（可在数据管理清空）'**
  String get groupMembersLoadError;

  /// No description provided for @regModeInvite.
  ///
  /// In zh, this message translates to:
  /// **'邀请码'**
  String get regModeInvite;

  /// No description provided for @regEmail.
  ///
  /// In zh, this message translates to:
  /// **'邮箱'**
  String get regEmail;

  /// No description provided for @regSendCode.
  ///
  /// In zh, this message translates to:
  /// **'发送验证码'**
  String get regSendCode;

  /// No description provided for @regModeOpen.
  ///
  /// In zh, this message translates to:
  /// **'开放注册'**
  String get regModeOpen;

  /// No description provided for @regVCodeLabel.
  ///
  /// In zh, this message translates to:
  /// **'邮箱验证码'**
  String get regVCodeLabel;

  /// No description provided for @regOpenModeHint.
  ///
  /// In zh, this message translates to:
  /// **'验证码已发送。请在注册页填入收到的验证码；注册失败会显示服务器返回的原因（如窗口未开/名额已满）。'**
  String get regOpenModeHint;

  /// No description provided for @accRegisterBody.
  ///
  /// In zh, this message translates to:
  /// **'三步：服务器地址 + 邀请码（管理员生成的一次性开户码）+ 设置主口令。成功后自动配置同步并启用加密，一步到底。'**
  String get accRegisterBody;

  /// No description provided for @regSubmit.
  ///
  /// In zh, this message translates to:
  /// **'注册'**
  String get regSubmit;

  /// No description provided for @regDoneTitle.
  ///
  /// In zh, this message translates to:
  /// **'注册成功，已自动配置同步'**
  String get regDoneTitle;

  /// No description provided for @regDoneUser.
  ///
  /// In zh, this message translates to:
  /// **'用户 ID：{id}'**
  String regDoneUser(Object id);

  /// No description provided for @regDoneNext.
  ///
  /// In zh, this message translates to:
  /// **'令牌已自动保存（无需手动复制）。加密已自动启用、首次同步已完成——无需其他操作。'**
  String get regDoneNext;

  /// No description provided for @regDoneNextV2.
  ///
  /// In zh, this message translates to:
  /// **'口令已设置、加密已启用、首次同步已完成。\n\n如需在其他设备登录本账号，请在「我的设备」中生成配对码。'**
  String get regDoneNextV2;

  /// No description provided for @regSwitchTitle.
  ///
  /// In zh, this message translates to:
  /// **'切换账号？本机还有旧账号的数据'**
  String get regSwitchTitle;

  /// No description provided for @regSwitchBody.
  ///
  /// In zh, this message translates to:
  /// **'本机保存着当前账号的数据与加密信息。直接切换到新账号，下次同步会把旧数据推给新账号。建议「清空本机并切换」：清掉本机数据（服务器旧账号数据不受影响），然后用新账号重新设置主口令、首次同步。'**
  String get regSwitchBody;

  /// No description provided for @regSwitchWipe.
  ///
  /// In zh, this message translates to:
  /// **'清空本机并切换'**
  String get regSwitchWipe;

  /// No description provided for @accRegister.
  ///
  /// In zh, this message translates to:
  /// **'注册新账号'**
  String get accRegister;

  /// No description provided for @accCodeHint.
  ///
  /// In zh, this message translates to:
  /// **'由管理员在管理控制台生成的一次性邀请码，用于创建新账号（用完即废）'**
  String get accCodeHint;

  /// No description provided for @accNewPassHint.
  ///
  /// In zh, this message translates to:
  /// **'至少 8 位；用于加密你的数据，遗忘可用恢复码重置'**
  String get accNewPassHint;

  /// No description provided for @accFieldUrl.
  ///
  /// In zh, this message translates to:
  /// **'服务器地址'**
  String get accFieldUrl;

  /// No description provided for @accFieldInviteCode.
  ///
  /// In zh, this message translates to:
  /// **'邀请码'**
  String get accFieldInviteCode;

  /// No description provided for @accFieldToken.
  ///
  /// In zh, this message translates to:
  /// **'账号令牌'**
  String get accFieldToken;

  /// No description provided for @accFieldMasterPass.
  ///
  /// In zh, this message translates to:
  /// **'主口令'**
  String get accFieldMasterPass;

  /// No description provided for @accScanLogin.
  ///
  /// In zh, this message translates to:
  /// **'扫码登录'**
  String get accScanLogin;

  /// No description provided for @accPairGenerate.
  ///
  /// In zh, this message translates to:
  /// **'在 Web 登录（配对码）'**
  String get accPairGenerate;

  /// No description provided for @accPairLoginWeb.
  ///
  /// In zh, this message translates to:
  /// **'配对码登录'**
  String get accPairLoginWeb;

  /// No description provided for @accPairCodeLogin.
  ///
  /// In zh, this message translates to:
  /// **'配对码登录'**
  String get accPairCodeLogin;

  /// No description provided for @accPairCodeLabel.
  ///
  /// In zh, this message translates to:
  /// **'配对码'**
  String get accPairCodeLabel;

  /// No description provided for @accPairCodeHint.
  ///
  /// In zh, this message translates to:
  /// **'在已登录的手机上生成 8 位配对码，10 分钟内有效，仅可使用一次。'**
  String get accPairCodeHint;

  /// No description provided for @accPairLoginBody.
  ///
  /// In zh, this message translates to:
  /// **'输入手机生成的配对码和主口令；配对码只换取登录令牌，数据仍需主口令解锁。本机旧账号数据将被清空（服务器不受影响），随后恢复新账号。'**
  String get accPairLoginBody;

  /// No description provided for @accPairCodeTitle.
  ///
  /// In zh, this message translates to:
  /// **'Web 配对码'**
  String get accPairCodeTitle;

  /// No description provided for @accPairCodeExpires.
  ///
  /// In zh, this message translates to:
  /// **'有效至 {time}'**
  String accPairCodeExpires(Object time);

  /// No description provided for @accPairCodeCopy.
  ///
  /// In zh, this message translates to:
  /// **'复制'**
  String get accPairCodeCopy;

  /// No description provided for @accPairCodeCopied.
  ///
  /// In zh, this message translates to:
  /// **'配对码已复制'**
  String get accPairCodeCopied;

  /// No description provided for @accPairCodeRefresh.
  ///
  /// In zh, this message translates to:
  /// **'刷新配对码'**
  String get accPairCodeRefresh;

  /// No description provided for @accPairCodeInvalid.
  ///
  /// In zh, this message translates to:
  /// **'配对码无效，请重新生成'**
  String get accPairCodeInvalid;

  /// No description provided for @accPairCodeExpired.
  ///
  /// In zh, this message translates to:
  /// **'配对码已过期，请刷新后重试'**
  String get accPairCodeExpired;

  /// No description provided for @accPairLocked.
  ///
  /// In zh, this message translates to:
  /// **'尝试次数过多，请 15 分钟后再试'**
  String get accPairLocked;

  /// No description provided for @accNeedFields.
  ///
  /// In zh, this message translates to:
  /// **'请完整填写（口令至少 8 位）'**
  String get accNeedFields;

  /// No description provided for @accLoginTitle.
  ///
  /// In zh, this message translates to:
  /// **'登录'**
  String get accLoginTitle;

  /// No description provided for @accLoginNeedFields.
  ///
  /// In zh, this message translates to:
  /// **'请填写完整'**
  String get accLoginNeedFields;

  /// No description provided for @accLoginBody.
  ///
  /// In zh, this message translates to:
  /// **'输入主口令完成登录（扫码已自动获取凭据）'**
  String get accLoginBody;

  /// No description provided for @accResendIn.
  ///
  /// In zh, this message translates to:
  /// **'{s}秒后可重发'**
  String accResendIn(Object s);

  /// No description provided for @accCodeSent.
  ///
  /// In zh, this message translates to:
  /// **'配对码已发送（{delivery}）'**
  String accCodeSent(Object delivery);

  /// No description provided for @accSwitch.
  ///
  /// In zh, this message translates to:
  /// **'更换账号'**
  String get accSwitch;

  /// No description provided for @devicesPairCodeExpires.
  ///
  /// In zh, this message translates to:
  /// **'有效期至'**
  String get devicesPairCodeExpires;

  /// No description provided for @accAddDevice.
  ///
  /// In zh, this message translates to:
  /// **'添加新设备'**
  String get accAddDevice;

  /// No description provided for @devicesTitle.
  ///
  /// In zh, this message translates to:
  /// **'我的设备'**
  String get devicesTitle;

  /// No description provided for @devicesEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无配对设备（本机尚未通过配对码登录，或服务器版本过旧）'**
  String get devicesEmpty;

  /// No description provided for @devicesLoadFail.
  ///
  /// In zh, this message translates to:
  /// **'加载失败：{e}'**
  String devicesLoadFail(Object e);

  /// No description provided for @devicesUnsupported.
  ///
  /// In zh, this message translates to:
  /// **'服务端版本过旧，不支持设备管理'**
  String get devicesUnsupported;

  /// No description provided for @deviceCurrent.
  ///
  /// In zh, this message translates to:
  /// **'当前设备'**
  String get deviceCurrent;

  /// No description provided for @deviceLastUsed.
  ///
  /// In zh, this message translates to:
  /// **'最后活跃：{t}'**
  String deviceLastUsed(Object t);

  /// No description provided for @deviceRevoke.
  ///
  /// In zh, this message translates to:
  /// **'吊销'**
  String get deviceRevoke;

  /// No description provided for @deviceRevokeTitle.
  ///
  /// In zh, this message translates to:
  /// **'吊销设备会话'**
  String get deviceRevokeTitle;

  /// No description provided for @deviceRevokeBody.
  ///
  /// In zh, this message translates to:
  /// **'吊销后该设备同步立即停止；该设备下次联网同步时会自动清空全部本地数据（含照片与密钥，不可恢复）。设备需联网后才会执行清空。'**
  String get deviceRevokeBody;

  /// No description provided for @deviceRevokeCurrentBody.
  ///
  /// In zh, this message translates to:
  /// **'这是当前设备！吊销后本机同步立即停止，并在下次联网时自动清空本机全部数据（含照片与密钥，不可恢复）。请确认本地已无需要保留的数据。'**
  String get deviceRevokeCurrentBody;

  /// No description provided for @deviceRevoked.
  ///
  /// In zh, this message translates to:
  /// **'设备已吊销'**
  String get deviceRevoked;

  /// No description provided for @deviceRevokeCurrentDone.
  ///
  /// In zh, this message translates to:
  /// **'当前设备已吊销，本地数据将在下次联网时清空——请重新配对以恢复使用'**
  String get deviceRevokeCurrentDone;

  /// No description provided for @syncLocked.
  ///
  /// In zh, this message translates to:
  /// **'已锁定——输入主口令解锁后自动同步'**
  String get syncLocked;

  /// No description provided for @syncSessionRevoked.
  ///
  /// In zh, this message translates to:
  /// **'本设备已被远程吊销——本地数据已清空，请重新配对或登录'**
  String get syncSessionRevoked;

  /// No description provided for @accRecoverTitle.
  ///
  /// In zh, this message translates to:
  /// **'找回同步令牌'**
  String get accRecoverTitle;

  /// No description provided for @accRecoverBody.
  ///
  /// In zh, this message translates to:
  /// **'通过绑定邮箱获取配对码，输入配对码和主口令登录（旧令牌将失效；数据需主口令解锁，不受影响）'**
  String get accRecoverBody;

  /// No description provided for @accRecoverSendCode.
  ///
  /// In zh, this message translates to:
  /// **'发送配对码'**
  String get accRecoverSendCode;

  /// No description provided for @accRecoverCodeHint.
  ///
  /// In zh, this message translates to:
  /// **'请查收绑定邮箱的 6 位验证码'**
  String get accRecoverCodeHint;

  /// No description provided for @accRecoverCodeSent.
  ///
  /// In zh, this message translates to:
  /// **'验证码已发送（若该邮箱绑定过账号）'**
  String get accRecoverCodeSent;

  /// No description provided for @accRecoverSubmit.
  ///
  /// In zh, this message translates to:
  /// **'验证并重发令牌'**
  String get accRecoverSubmit;

  /// No description provided for @accRecoverDone.
  ///
  /// In zh, this message translates to:
  /// **'新令牌已生成——请在下一步补主口令完成重配'**
  String get accRecoverDone;

  /// No description provided for @accEmailLoginWrongPass.
  ///
  /// In zh, this message translates to:
  /// **'口令不正确，请重试'**
  String get accEmailLoginWrongPass;

  /// No description provided for @accEmailLoginTitle.
  ///
  /// In zh, this message translates to:
  /// **'通过邮箱登录'**
  String get accEmailLoginTitle;

  /// No description provided for @accEmailLoginSend.
  ///
  /// In zh, this message translates to:
  /// **'发送配对码'**
  String get accEmailLoginSend;

  /// No description provided for @accEmailLoginBody.
  ///
  /// In zh, this message translates to:
  /// **'输入绑定邮箱，服务器将发送配对码（10 分钟内有效）'**
  String get accEmailLoginBody;

  /// No description provided for @accEmailLoginCodeSent.
  ///
  /// In zh, this message translates to:
  /// **'配对码已发送到邮箱，请查收'**
  String get accEmailLoginCodeSent;

  /// No description provided for @accEmailLoginCodeHint.
  ///
  /// In zh, this message translates to:
  /// **'邮箱中收到的配对码（10 分钟内有效）'**
  String get accEmailLoginCodeHint;

  /// No description provided for @accEmailLoginStep2Body.
  ///
  /// In zh, this message translates to:
  /// **'输入邮箱中收到的配对码和主口令'**
  String get accEmailLoginStep2Body;

  /// No description provided for @accLoginDone.
  ///
  /// In zh, this message translates to:
  /// **'登录成功'**
  String get accLoginDone;

  /// No description provided for @accRecoverEntry.
  ///
  /// In zh, this message translates to:
  /// **'找回令牌'**
  String get accRecoverEntry;

  /// No description provided for @accSwitchBody.
  ///
  /// In zh, this message translates to:
  /// **'本机当前账号的数据将被清空（服务器不受影响），然后配置新账号、用其主口令恢复加密并同步拉回数据。'**
  String get accSwitchBody;

  /// No description provided for @accSwitchTokenHint.
  ///
  /// In zh, this message translates to:
  /// **'该账号的登录凭据（自动保存，无需手动输入）'**
  String get accSwitchTokenHint;

  /// No description provided for @accSwitchPassHint.
  ///
  /// In zh, this message translates to:
  /// **'该账号设置时用的主口令'**
  String get accSwitchPassHint;

  /// No description provided for @accSwitchDone.
  ///
  /// In zh, this message translates to:
  /// **'已切换账号并恢复加密'**
  String get accSwitchDone;

  /// No description provided for @accDelete.
  ///
  /// In zh, this message translates to:
  /// **'注销账号'**
  String get accDelete;

  /// No description provided for @accDeletePassHint.
  ///
  /// In zh, this message translates to:
  /// **'输入当前账号的主口令以验证身份'**
  String get accDeletePassHint;

  /// No description provided for @accDeleteWrongPass.
  ///
  /// In zh, this message translates to:
  /// **'主口令不正确'**
  String get accDeleteWrongPass;

  /// No description provided for @accDeleteWarning.
  ///
  /// In zh, this message translates to:
  /// **'注销后：①服务器上本账号的所有数据（同步数据/照片/备份/共享组）将被永久删除；②已购买的账号权益（档位/有效期等）一并清零且不可恢复；③本机数据与配置同时清空。确定注销？'**
  String get accDeleteWarning;

  /// No description provided for @accDeleteNoConfig.
  ///
  /// In zh, this message translates to:
  /// **'本机未配置账号，无法注销'**
  String get accDeleteNoConfig;

  /// No description provided for @accDeleteDone.
  ///
  /// In zh, this message translates to:
  /// **'账号已注销，本机已恢复初始状态'**
  String get accDeleteDone;

  /// No description provided for @accLock.
  ///
  /// In zh, this message translates to:
  /// **'锁定'**
  String get accLock;

  /// No description provided for @accSignOutDone.
  ///
  /// In zh, this message translates to:
  /// **'已退出登录：本机数据已清除'**
  String get accSignOutDone;

  /// No description provided for @wipeLocalConfirmNew.
  ///
  /// In zh, this message translates to:
  /// **'将清空本机全部数据与配置（记账/物品/健康/审计+服务器地址、令牌、口令），回到刚安装状态。服务器数据不受影响。确定恢复出厂？'**
  String get wipeLocalConfirmNew;

  /// No description provided for @gateSwitchRecover.
  ///
  /// In zh, this message translates to:
  /// **'用账号令牌恢复（更换账号）'**
  String get gateSwitchRecover;

  /// No description provided for @gateSwitchRecoverHint.
  ///
  /// In zh, this message translates to:
  /// **'持有账号令牌与主口令？直接从服务器恢复本机数据（无需重置）。'**
  String get gateSwitchRecoverHint;

  /// No description provided for @gateNoRecoveryHint.
  ///
  /// In zh, this message translates to:
  /// **'本机没有可解密的加密信息（本地与服务器均缺失），输口令无法解锁。'**
  String get gateNoRecoveryHint;

  /// No description provided for @gateResetTitle.
  ///
  /// In zh, this message translates to:
  /// **'重置本机'**
  String get gateResetTitle;

  /// No description provided for @gateResetBody.
  ///
  /// In zh, this message translates to:
  /// **'清除本机全部数据与配置，恢复到刚安装状态（服务器数据不受影响）。这是当前唯一出路。确定重置？'**
  String get gateResetBody;

  /// No description provided for @subCloudBackup.
  ///
  /// In zh, this message translates to:
  /// **'云备份'**
  String get subCloudBackup;

  /// No description provided for @accBadToken.
  ///
  /// In zh, this message translates to:
  /// **'Token 无效或服务器不可达，请核对服务器地址与该账号的 Token'**
  String get accBadToken;

  /// No description provided for @accAdminTokenRejected.
  ///
  /// In zh, this message translates to:
  /// **'这是管理员 Token（SYNC_TOKEN），不能作为账号登录——请使用用户 token（控制台建号/注册时下发）'**
  String get accAdminTokenRejected;

  /// No description provided for @quickCaptureTxn.
  ///
  /// In zh, this message translates to:
  /// **'记一笔'**
  String get quickCaptureTxn;

  /// No description provided for @quickCaptureItem.
  ///
  /// In zh, this message translates to:
  /// **'加物品'**
  String get quickCaptureItem;

  /// No description provided for @quickCaptureVault.
  ///
  /// In zh, this message translates to:
  /// **'加保险库条目'**
  String get quickCaptureVault;

  /// No description provided for @placeFavAdd.
  ///
  /// In zh, this message translates to:
  /// **'新增地点'**
  String get placeFavAdd;

  /// No description provided for @clNew.
  ///
  /// In zh, this message translates to:
  /// **'新建清单'**
  String get clNew;

  /// No description provided for @shareTreeOwnerScoped.
  ///
  /// In zh, this message translates to:
  /// **'已由组主共享'**
  String get shareTreeOwnerScoped;

  /// No description provided for @quickCaptureSchedule.
  ///
  /// In zh, this message translates to:
  /// **'建日程'**
  String get quickCaptureSchedule;

  /// No description provided for @quickCaptureHealthVisit.
  ///
  /// In zh, this message translates to:
  /// **'就诊记录'**
  String get quickCaptureHealthVisit;

  /// No description provided for @quickCaptureHealthMetric.
  ///
  /// In zh, this message translates to:
  /// **'体检指标'**
  String get quickCaptureHealthMetric;

  /// No description provided for @quickCaptureHealthMed.
  ///
  /// In zh, this message translates to:
  /// **'用药计划'**
  String get quickCaptureHealthMed;

  /// No description provided for @quickCaptureHealthExam.
  ///
  /// In zh, this message translates to:
  /// **'检查记录'**
  String get quickCaptureHealthExam;

  /// No description provided for @segBasic.
  ///
  /// In zh, this message translates to:
  /// **'基础信息'**
  String get segBasic;

  /// No description provided for @segDetail.
  ///
  /// In zh, this message translates to:
  /// **'详细信息'**
  String get segDetail;

  /// No description provided for @segExtra.
  ///
  /// In zh, this message translates to:
  /// **'补充信息'**
  String get segExtra;

  /// No description provided for @segLink.
  ///
  /// In zh, this message translates to:
  /// **'关联与提醒'**
  String get segLink;

  /// No description provided for @emptyTasksHint.
  ///
  /// In zh, this message translates to:
  /// **'有了第一条记录，这张任务卡会自动消失'**
  String get emptyTasksHint;

  /// No description provided for @importBillTask.
  ///
  /// In zh, this message translates to:
  /// **'导入账单'**
  String get importBillTask;

  /// No description provided for @accStatusTitle.
  ///
  /// In zh, this message translates to:
  /// **'账号状态'**
  String get accStatusTitle;

  /// No description provided for @accAccountManage.
  ///
  /// In zh, this message translates to:
  /// **'账号管理'**
  String get accAccountManage;

  /// No description provided for @errAccNameEmpty.
  ///
  /// In zh, this message translates to:
  /// **'账户名不能为空'**
  String get errAccNameEmpty;

  /// No description provided for @errAccKindUnknown.
  ///
  /// In zh, this message translates to:
  /// **'未知账户类型'**
  String get errAccKindUnknown;

  /// No description provided for @errAccCurrencyUnknown.
  ///
  /// In zh, this message translates to:
  /// **'未知币种（常用集）'**
  String get errAccCurrencyUnknown;

  /// No description provided for @errAccNotFound.
  ///
  /// In zh, this message translates to:
  /// **'账户不存在或已删除'**
  String get errAccNotFound;

  /// No description provided for @errAccTransferSame.
  ///
  /// In zh, this message translates to:
  /// **'转出转入不能是同一账户'**
  String get errAccTransferSame;

  /// No description provided for @errAccAmountPositive.
  ///
  /// In zh, this message translates to:
  /// **'金额必须为正'**
  String get errAccAmountPositive;

  /// No description provided for @errAccToAmountPositive.
  ///
  /// In zh, this message translates to:
  /// **'到账金额必须为正'**
  String get errAccToAmountPositive;

  /// No description provided for @errTxnKindInvalid.
  ///
  /// In zh, this message translates to:
  /// **'必须为 expense|income'**
  String get errTxnKindInvalid;

  /// No description provided for @errTxnAmountPositiveInt.
  ///
  /// In zh, this message translates to:
  /// **'金额必须为正整数（分）'**
  String get errTxnAmountPositiveInt;

  /// No description provided for @errTxnRefMissing.
  ///
  /// In zh, this message translates to:
  /// **'账本/分类不能为空'**
  String get errTxnRefMissing;

  /// No description provided for @errBookNameEmpty.
  ///
  /// In zh, this message translates to:
  /// **'账本名不能为空'**
  String get errBookNameEmpty;

  /// No description provided for @errCatNameEmpty.
  ///
  /// In zh, this message translates to:
  /// **'分类名不能为空'**
  String get errCatNameEmpty;

  /// No description provided for @errCatKindInvalid.
  ///
  /// In zh, this message translates to:
  /// **'分类类型必须为 expense|income'**
  String get errCatKindInvalid;

  /// No description provided for @errShareConflictAncestor.
  ///
  /// In zh, this message translates to:
  /// **'该内容已由上级共享范围（域/分类）覆盖——请先在共享范围树取消上级，再调整单条'**
  String get errShareConflictAncestor;

  /// No description provided for @errHibpKeyInvalid.
  ///
  /// In zh, this message translates to:
  /// **'HIBP API key 无效（检查订阅与 key）'**
  String get errHibpKeyInvalid;

  /// No description provided for @errHibpRateLimited.
  ///
  /// In zh, this message translates to:
  /// **'HIBP 限流，稍后再试'**
  String get errHibpRateLimited;

  /// No description provided for @errHibpQueryFailed.
  ///
  /// In zh, this message translates to:
  /// **'泄露查询失败（HTTP {status}）'**
  String errHibpQueryFailed(Object status);

  /// No description provided for @errHibpPasswordCheckFailed.
  ///
  /// In zh, this message translates to:
  /// **'密码检查失败（HTTP {status}）'**
  String errHibpPasswordCheckFailed(Object status);

  /// No description provided for @errHibpEmailInvalid.
  ///
  /// In zh, this message translates to:
  /// **'邮箱格式不正确'**
  String get errHibpEmailInvalid;

  /// No description provided for @errKitContactsRange.
  ///
  /// In zh, this message translates to:
  /// **'联系人须为 1-{max} 个'**
  String errKitContactsRange(Object max);

  /// No description provided for @errKitSlotDuplicate.
  ///
  /// In zh, this message translates to:
  /// **'联系人槽位重复，请调整后重试'**
  String get errKitSlotDuplicate;

  /// No description provided for @errKitConfigUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'本地配置不可用（保险库未解锁或未配置）'**
  String get errKitConfigUnavailable;

  /// No description provided for @errFcDirectionUnknown.
  ///
  /// In zh, this message translates to:
  /// **'方向必须为支出|收入'**
  String get errFcDirectionUnknown;

  /// No description provided for @errFcAmountPositive.
  ///
  /// In zh, this message translates to:
  /// **'金额必须为正整数（分）'**
  String get errFcAmountPositive;

  /// No description provided for @errFcDateFormat.
  ///
  /// In zh, this message translates to:
  /// **'日期须为 yyyy-MM-dd'**
  String get errFcDateFormat;

  /// No description provided for @errFcRepeatUnknown.
  ///
  /// In zh, this message translates to:
  /// **'未知重复'**
  String get errFcRepeatUnknown;

  /// No description provided for @errFcUntilFormat.
  ///
  /// In zh, this message translates to:
  /// **'重复截止须为 yyyy-MM-dd'**
  String get errFcUntilFormat;

  /// No description provided for @errFcUntilBeforeDate.
  ///
  /// In zh, this message translates to:
  /// **'重复截止不能早于预期日期'**
  String get errFcUntilBeforeDate;

  /// No description provided for @errFcCertaintyUnknown.
  ///
  /// In zh, this message translates to:
  /// **'未知确定性档位'**
  String get errFcCertaintyUnknown;

  /// No description provided for @trashDomainForecast.
  ///
  /// In zh, this message translates to:
  /// **'预算'**
  String get trashDomainForecast;

  /// No description provided for @ledgerSegBudget.
  ///
  /// In zh, this message translates to:
  /// **'预算'**
  String get ledgerSegBudget;

  /// No description provided for @quickCaptureForecast.
  ///
  /// In zh, this message translates to:
  /// **'加预期'**
  String get quickCaptureForecast;

  /// No description provided for @fcHint.
  ///
  /// In zh, this message translates to:
  /// **'预期仅为计划参考，实际收支可能有所出入；到期后不会自动记入明细。'**
  String get fcHint;

  /// No description provided for @fcPeriodTitle.
  ///
  /// In zh, this message translates to:
  /// **'本期预期'**
  String get fcPeriodTitle;

  /// No description provided for @fcExpectedNet.
  ///
  /// In zh, this message translates to:
  /// **'预期净流'**
  String get fcExpectedNet;

  /// No description provided for @fcProjectionTitle.
  ///
  /// In zh, this message translates to:
  /// **'余额推演'**
  String get fcProjectionTitle;

  /// No description provided for @fcScenarioConservative.
  ///
  /// In zh, this message translates to:
  /// **'保守'**
  String get fcScenarioConservative;

  /// No description provided for @fcScenarioNeutral.
  ///
  /// In zh, this message translates to:
  /// **'中性'**
  String get fcScenarioNeutral;

  /// No description provided for @fcScenarioOptimistic.
  ///
  /// In zh, this message translates to:
  /// **'乐观'**
  String get fcScenarioOptimistic;

  /// No description provided for @fcLowestAt.
  ///
  /// In zh, this message translates to:
  /// **'最低点 {date} · {amount}'**
  String fcLowestAt(Object date, Object amount);

  /// No description provided for @fcShortfall.
  ///
  /// In zh, this message translates to:
  /// **'预计 {date} 出现缺口 {amount}——刚性支出可能击穿余额，请提前安排'**
  String fcShortfall(Object date, Object amount);

  /// No description provided for @fcHorizonDays.
  ///
  /// In zh, this message translates to:
  /// **'未来 {n} 天'**
  String fcHorizonDays(Object n);

  /// No description provided for @fcGroupExpired.
  ///
  /// In zh, this message translates to:
  /// **'已过期'**
  String get fcGroupExpired;

  /// No description provided for @fcGroupSoonDays.
  ///
  /// In zh, this message translates to:
  /// **'{n} 天内'**
  String fcGroupSoonDays(Object n);

  /// No description provided for @fcGroupPeriod.
  ///
  /// In zh, this message translates to:
  /// **'本期间'**
  String get fcGroupPeriod;

  /// No description provided for @fcGroupLater.
  ///
  /// In zh, this message translates to:
  /// **'更远'**
  String get fcGroupLater;

  /// No description provided for @fcCertaintyCommitted.
  ///
  /// In zh, this message translates to:
  /// **'已确定'**
  String get fcCertaintyCommitted;

  /// No description provided for @fcCertaintyLikely.
  ///
  /// In zh, this message translates to:
  /// **'大概率'**
  String get fcCertaintyLikely;

  /// No description provided for @fcCertaintyPossible.
  ///
  /// In zh, this message translates to:
  /// **'不确定'**
  String get fcCertaintyPossible;

  /// No description provided for @fcRepeatNone.
  ///
  /// In zh, this message translates to:
  /// **'不重复'**
  String get fcRepeatNone;

  /// No description provided for @fcRepeatWeekly.
  ///
  /// In zh, this message translates to:
  /// **'每周'**
  String get fcRepeatWeekly;

  /// No description provided for @fcRepeatMonthly.
  ///
  /// In zh, this message translates to:
  /// **'每月'**
  String get fcRepeatMonthly;

  /// No description provided for @fcRepeatQuarterly.
  ///
  /// In zh, this message translates to:
  /// **'每季'**
  String get fcRepeatQuarterly;

  /// No description provided for @fcRepeatYearly.
  ///
  /// In zh, this message translates to:
  /// **'每年'**
  String get fcRepeatYearly;

  /// No description provided for @fcFormNew.
  ///
  /// In zh, this message translates to:
  /// **'新增预期'**
  String get fcFormNew;

  /// No description provided for @fcFormEdit.
  ///
  /// In zh, this message translates to:
  /// **'编辑预期'**
  String get fcFormEdit;

  /// No description provided for @fcFieldAmount.
  ///
  /// In zh, this message translates to:
  /// **'金额（元）'**
  String get fcFieldAmount;

  /// No description provided for @fcFieldCategory.
  ///
  /// In zh, this message translates to:
  /// **'分类'**
  String get fcFieldCategory;

  /// No description provided for @fcCategoryUnset.
  ///
  /// In zh, this message translates to:
  /// **'未分类'**
  String get fcCategoryUnset;

  /// No description provided for @fcFieldExpectedDate.
  ///
  /// In zh, this message translates to:
  /// **'预期日期'**
  String get fcFieldExpectedDate;

  /// No description provided for @fcFieldRepeat.
  ///
  /// In zh, this message translates to:
  /// **'重复'**
  String get fcFieldRepeat;

  /// No description provided for @fcFieldRepeatUntil.
  ///
  /// In zh, this message translates to:
  /// **'重复至'**
  String get fcFieldRepeatUntil;

  /// No description provided for @fcRepeatUntilUnset.
  ///
  /// In zh, this message translates to:
  /// **'无期限'**
  String get fcRepeatUntilUnset;

  /// No description provided for @fcFieldCertainty.
  ///
  /// In zh, this message translates to:
  /// **'确定性'**
  String get fcFieldCertainty;

  /// No description provided for @fcFieldAccount.
  ///
  /// In zh, this message translates to:
  /// **'账户'**
  String get fcFieldAccount;

  /// No description provided for @fcAccountUnset.
  ///
  /// In zh, this message translates to:
  /// **'未指定'**
  String get fcAccountUnset;

  /// No description provided for @fcFieldNote.
  ///
  /// In zh, this message translates to:
  /// **'备注'**
  String get fcFieldNote;

  /// No description provided for @fcAmountInvalid.
  ///
  /// In zh, this message translates to:
  /// **'金额必须为正数'**
  String get fcAmountInvalid;

  /// No description provided for @fcFixedHint.
  ///
  /// In zh, this message translates to:
  /// **'固定支出通常按月发生，建议设为每月重复'**
  String get fcFixedHint;

  /// No description provided for @fcDeleteTitle.
  ///
  /// In zh, this message translates to:
  /// **'删除预期'**
  String get fcDeleteTitle;

  /// No description provided for @fcDeleteConfirm.
  ///
  /// In zh, this message translates to:
  /// **'删除后进入回收站，可随时恢复。'**
  String get fcDeleteConfirm;

  /// No description provided for @fcDetailTitle.
  ///
  /// In zh, this message translates to:
  /// **'预期详情'**
  String get fcDetailTitle;

  /// No description provided for @fcNextOccurrence.
  ///
  /// In zh, this message translates to:
  /// **'下一期'**
  String get fcNextOccurrence;

  /// No description provided for @fcRecordNow.
  ///
  /// In zh, this message translates to:
  /// **'记一笔'**
  String get fcRecordNow;

  /// No description provided for @fcRecordHint.
  ///
  /// In zh, this message translates to:
  /// **'按此预期预填记账表单，确认后才会入账。'**
  String get fcRecordHint;

  /// No description provided for @fcEmpty.
  ///
  /// In zh, this message translates to:
  /// **'还没有预期收支。点 + 添加房租、工资或奖金等预期。'**
  String get fcEmpty;

  /// No description provided for @fcPurge.
  ///
  /// In zh, this message translates to:
  /// **'清理已过期'**
  String get fcPurge;

  /// No description provided for @fcPurgeDone.
  ///
  /// In zh, this message translates to:
  /// **'已清理 {n} 条'**
  String fcPurgeDone(Object n);

  /// No description provided for @fcPurgeNone.
  ///
  /// In zh, this message translates to:
  /// **'没有已过期的预期'**
  String get fcPurgeNone;

  /// No description provided for @fcExpiredTag.
  ///
  /// In zh, this message translates to:
  /// **'已过期（未落账）'**
  String get fcExpiredTag;

  /// No description provided for @errVisitDateFormat.
  ///
  /// In zh, this message translates to:
  /// **'就诊日期须为 yyyy-MM-dd'**
  String get errVisitDateFormat;

  /// No description provided for @errVisitFollowupDateFormat.
  ///
  /// In zh, this message translates to:
  /// **'复诊日期须为 yyyy-MM-dd'**
  String get errVisitFollowupDateFormat;

  /// No description provided for @errMetricDateFormat.
  ///
  /// In zh, this message translates to:
  /// **'测量日期须为 yyyy-MM-dd'**
  String get errMetricDateFormat;

  /// No description provided for @errMetricTypeEmpty.
  ///
  /// In zh, this message translates to:
  /// **'指标类型不能为空'**
  String get errMetricTypeEmpty;

  /// No description provided for @errMetricValueEmpty.
  ///
  /// In zh, this message translates to:
  /// **'数值不能为空'**
  String get errMetricValueEmpty;

  /// No description provided for @errMedTimesCount.
  ///
  /// In zh, this message translates to:
  /// **'每日时刻须 1~{max} 个'**
  String errMedTimesCount(Object max);

  /// No description provided for @errMedTimeFormat.
  ///
  /// In zh, this message translates to:
  /// **'时刻须为 HH:mm'**
  String get errMedTimeFormat;

  /// No description provided for @errMedStartDateFormat.
  ///
  /// In zh, this message translates to:
  /// **'起始日期须为 yyyy-MM-dd'**
  String get errMedStartDateFormat;

  /// No description provided for @errMedEndDateFormat.
  ///
  /// In zh, this message translates to:
  /// **'结束日期须为 yyyy-MM-dd'**
  String get errMedEndDateFormat;

  /// No description provided for @errMedEndBeforeStart.
  ///
  /// In zh, this message translates to:
  /// **'结束日期不能早于起始日期'**
  String get errMedEndBeforeStart;

  /// No description provided for @errExamDateFormat.
  ///
  /// In zh, this message translates to:
  /// **'检查日期须为 yyyy-MM-dd'**
  String get errExamDateFormat;

  /// No description provided for @errExamKindEmpty.
  ///
  /// In zh, this message translates to:
  /// **'检查种类不能为空'**
  String get errExamKindEmpty;

  /// No description provided for @errItemKindEmpty.
  ///
  /// In zh, this message translates to:
  /// **'种类不能为空'**
  String get errItemKindEmpty;

  /// No description provided for @errItemRefEmpty.
  ///
  /// In zh, this message translates to:
  /// **'物品不能为空'**
  String get errItemRefEmpty;

  /// No description provided for @errItemNameEmpty.
  ///
  /// In zh, this message translates to:
  /// **'物品名不能为空'**
  String get errItemNameEmpty;

  /// No description provided for @errItemCategoryEmpty.
  ///
  /// In zh, this message translates to:
  /// **'分类不能为空'**
  String get errItemCategoryEmpty;

  /// No description provided for @errItemQuantityMin.
  ///
  /// In zh, this message translates to:
  /// **'数量必须 ≥ 1'**
  String get errItemQuantityMin;

  /// No description provided for @errItemReturnDaysMin.
  ///
  /// In zh, this message translates to:
  /// **'退货/试用期天数必须 ≥ 1'**
  String get errItemReturnDaysMin;

  /// No description provided for @errItemStatusEmpty.
  ///
  /// In zh, this message translates to:
  /// **'状态不能为空'**
  String get errItemStatusEmpty;

  /// No description provided for @errItemNotFound.
  ///
  /// In zh, this message translates to:
  /// **'物品不存在或已删除'**
  String get errItemNotFound;

  /// No description provided for @errEventTypeEmpty.
  ///
  /// In zh, this message translates to:
  /// **'事件类型不能为空'**
  String get errEventTypeEmpty;

  /// No description provided for @errEventDateFormat.
  ///
  /// In zh, this message translates to:
  /// **'日期须为 yyyy-MM-dd'**
  String get errEventDateFormat;

  /// No description provided for @errEventReturnDateFormat.
  ///
  /// In zh, this message translates to:
  /// **'约定归还日须为 yyyy-MM-dd'**
  String get errEventReturnDateFormat;

  /// No description provided for @errIcatNameEmpty.
  ///
  /// In zh, this message translates to:
  /// **'分类名不能为空'**
  String get errIcatNameEmpty;

  /// No description provided for @errIcatKindEmpty.
  ///
  /// In zh, this message translates to:
  /// **'种类不能为空'**
  String get errIcatKindEmpty;

  /// No description provided for @errSchTitleEmpty.
  ///
  /// In zh, this message translates to:
  /// **'标题不能为空'**
  String get errSchTitleEmpty;

  /// No description provided for @errSchDateFormat.
  ///
  /// In zh, this message translates to:
  /// **'日期须为 yyyy-MM-dd'**
  String get errSchDateFormat;

  /// No description provided for @errSchTimeFormat.
  ///
  /// In zh, this message translates to:
  /// **'时间须为 HH:mm'**
  String get errSchTimeFormat;

  /// No description provided for @errSchKindUnknown.
  ///
  /// In zh, this message translates to:
  /// **'未知类型'**
  String get errSchKindUnknown;

  /// No description provided for @errSchRepeatUnknown.
  ///
  /// In zh, this message translates to:
  /// **'未知重复'**
  String get errSchRepeatUnknown;

  /// No description provided for @errVltSiteEmpty.
  ///
  /// In zh, this message translates to:
  /// **'名称不能为空'**
  String get errVltSiteEmpty;

  /// No description provided for @errVltUserEmpty.
  ///
  /// In zh, this message translates to:
  /// **'账号不能为空'**
  String get errVltUserEmpty;

  /// No description provided for @errVltSecretEmpty.
  ///
  /// In zh, this message translates to:
  /// **'密钥/号码不能为空'**
  String get errVltSecretEmpty;

  /// No description provided for @errVltTypeUnknown.
  ///
  /// In zh, this message translates to:
  /// **'未知条目类型'**
  String get errVltTypeUnknown;

  /// No description provided for @errVltTotpBase32.
  ///
  /// In zh, this message translates to:
  /// **'TOTP 密钥须为 Base32 格式'**
  String get errVltTotpBase32;

  /// No description provided for @errMkPassSet.
  ///
  /// In zh, this message translates to:
  /// **'主口令已设置（改口令请用「修改口令」）'**
  String get errMkPassSet;

  /// No description provided for @errMkPassUnset.
  ///
  /// In zh, this message translates to:
  /// **'尚未设置主口令'**
  String get errMkPassUnset;

  /// No description provided for @errMkUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'密钥不可用，请恢复密钥'**
  String get errMkUnavailable;

  /// No description provided for @errGkInviteBad.
  ///
  /// In zh, this message translates to:
  /// **'邀请码不正确或信封已损坏'**
  String get errGkInviteBad;

  /// No description provided for @errGkEnvelopeBad.
  ///
  /// In zh, this message translates to:
  /// **'组信封解包失败（本机密钥不匹配或非收件人）'**
  String get errGkEnvelopeBad;

  /// No description provided for @errGkContentBad.
  ///
  /// In zh, this message translates to:
  /// **'组信封内容不合法'**
  String get errGkContentBad;

  /// No description provided for @errCbKeyUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'密钥不可用（需口令恢复密钥后再试）'**
  String get errCbKeyUnavailable;

  /// No description provided for @errCbFormatBad.
  ///
  /// In zh, this message translates to:
  /// **'备份内容格式不符'**
  String get errCbFormatBad;

  /// No description provided for @errNetUnreachable.
  ///
  /// In zh, this message translates to:
  /// **'无法连接服务器。请检查网络连接与服务器地址；若刚安装本应用后仍失败，请到系统设置中允许本应用访问网络（无线数据/本地网络）后重试。'**
  String get errNetUnreachable;

  /// No description provided for @errMedNameEmpty.
  ///
  /// In zh, this message translates to:
  /// **'药品名不能为空'**
  String get errMedNameEmpty;

  /// No description provided for @errMemberNameEmpty.
  ///
  /// In zh, this message translates to:
  /// **'成员名不能为空'**
  String get errMemberNameEmpty;

  /// No description provided for @errGkPhotoFekFail.
  ///
  /// In zh, this message translates to:
  /// **'照片密钥解包失败（本机密钥不匹配）——请先恢复密钥再共享该内容'**
  String get errGkPhotoFekFail;

  /// No description provided for @errSyncNotConfigured.
  ///
  /// In zh, this message translates to:
  /// **'请先配置服务器地址与 Token'**
  String get errSyncNotConfigured;

  /// No description provided for @errE2eeAlreadyEnabled.
  ///
  /// In zh, this message translates to:
  /// **'服务器已启用过 E2EE——直接点「输入主口令解锁」输入原口令即可，重新启用会生成新密钥导致旧数据无法解密'**
  String get errE2eeAlreadyEnabled;

  /// No description provided for @errE2eeLocalDataNoEnvelope.
  ///
  /// In zh, this message translates to:
  /// **'本机存在旧密钥加密的数据，而服务器上没有对应的密钥信封：重新启用会让这些数据永久无法解密。请先连接原服务器恢复密钥（更换账号并输入原主口令），或确认放弃后「清空本机数据」'**
  String get errE2eeLocalDataNoEnvelope;

  /// No description provided for @errE2eeOtherDeviceEnabled.
  ///
  /// In zh, this message translates to:
  /// **'另一台设备已先启用 E2EE。请点「输入主口令解锁」并用原主口令恢复，重新启用会导致旧数据无法解密'**
  String get errE2eeOtherDeviceEnabled;

  /// No description provided for @errE2eeEnvelopeMissing.
  ///
  /// In zh, this message translates to:
  /// **'服务器上没有密钥信封（先在原设备启用）'**
  String get errE2eeEnvelopeMissing;

  /// No description provided for @errE2eeEnvelopeIncomplete.
  ///
  /// In zh, this message translates to:
  /// **'服务器密钥信封不完整（缺 wrapped_dek）'**
  String get errE2eeEnvelopeIncomplete;

  /// No description provided for @errE2eeRecoveryUnsupported.
  ///
  /// In zh, this message translates to:
  /// **'服务器版本不支持恢复码，请先升级 server'**
  String get errE2eeRecoveryUnsupported;

  /// No description provided for @errE2eeRecoveryEnvelopeMissing.
  ///
  /// In zh, this message translates to:
  /// **'服务器上没有恢复码信封（先在原设备生成恢复码）'**
  String get errE2eeRecoveryEnvelopeMissing;

  /// No description provided for @errE2eeRecoveryEnvelopeIncomplete.
  ///
  /// In zh, this message translates to:
  /// **'服务器恢复码信封不完整（缺 wrapped_dek）'**
  String get errE2eeRecoveryEnvelopeIncomplete;

  /// No description provided for @errE2eeNoLocalRecoveryEnvelope.
  ///
  /// In zh, this message translates to:
  /// **'本机没有恢复码信封'**
  String get errE2eeNoLocalRecoveryEnvelope;

  /// No description provided for @errE2eeKeyMismatchServer.
  ///
  /// In zh, this message translates to:
  /// **'本机密钥与服务器信封不一致，且该口令无法解开服务器信封。本机旧钥匙已停用；请用服务器当前主口令解锁或走恢复码'**
  String get errE2eeKeyMismatchServer;

  /// No description provided for @errE2eePassWrong.
  ///
  /// In zh, this message translates to:
  /// **'口令不正确（已同时尝试服务器信封）。若最近在其他设备改过口令，请输入最新口令；仍失败请检查网络后重试'**
  String get errE2eePassWrong;

  /// No description provided for @errE2eeLockedHint.
  ///
  /// In zh, this message translates to:
  /// **'已锁定，输入主口令解锁后自动同步'**
  String get errE2eeLockedHint;

  /// No description provided for @errE2eeDecryptMismatch.
  ///
  /// In zh, this message translates to:
  /// **'解密失败：本机密钥与服务器密文不匹配——若在新设备/重装后，请用「输入主口令解锁」恢复密钥'**
  String get errE2eeDecryptMismatch;

  /// No description provided for @errGroupKeyEnvelopeMissing.
  ///
  /// In zh, this message translates to:
  /// **'本机缺少该组密钥信封，请用邀请码重新加入'**
  String get errGroupKeyEnvelopeMissing;

  /// No description provided for @errGroupMemberKeysMissing.
  ///
  /// In zh, this message translates to:
  /// **'成员身份公钥缺失（{count} 人），轮换中止'**
  String errGroupMemberKeysMissing(String count);

  /// No description provided for @errGroupMemberKeysUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'无法获取成员身份公钥，暂不能轮换'**
  String get errGroupMemberKeysUnavailable;

  /// No description provided for @errGroupInviteEnvelopeMissing.
  ///
  /// In zh, this message translates to:
  /// **'邀请缺少密钥信封'**
  String get errGroupInviteEnvelopeMissing;

  /// No description provided for @errGroupKeyNotReady.
  ///
  /// In zh, this message translates to:
  /// **'已加入组，但组密钥未就绪'**
  String get errGroupKeyNotReady;

  /// No description provided for @errGroupKeyUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'组密钥不可用，请重新进入该组'**
  String get errGroupKeyUnavailable;

  /// No description provided for @errSubCategoryCreateFailed.
  ///
  /// In zh, this message translates to:
  /// **'分类创建失败'**
  String get errSubCategoryCreateFailed;

  /// No description provided for @errGkInviteNoEnvelope.
  ///
  /// In zh, this message translates to:
  /// **'邀请缺少密钥信封，请联系组主重新生成邀请码'**
  String get errGkInviteNoEnvelope;

  /// No description provided for @errGkJoinKeysPending.
  ///
  /// In zh, this message translates to:
  /// **'已加入组，但组密钥未就绪：请重试同步，或联系组主轮换后重新邀请'**
  String get errGkJoinKeysPending;

  /// No description provided for @errGkRotateMembersMissing.
  ///
  /// In zh, this message translates to:
  /// **'有成员身份公钥缺失，轮换已中止：请其先完成密钥初始化'**
  String get errGkRotateMembersMissing;

  /// No description provided for @forgetTitle.
  ///
  /// In zh, this message translates to:
  /// **'健忘速记'**
  String get forgetTitle;

  /// No description provided for @forgetLocalOnly.
  ///
  /// In zh, this message translates to:
  /// **'仅本机'**
  String get forgetLocalOnly;

  /// No description provided for @forgetHint.
  ///
  /// In zh, this message translates to:
  /// **'写一句，到期自动焚…'**
  String get forgetHint;

  /// No description provided for @forgetAdd.
  ///
  /// In zh, this message translates to:
  /// **'记下（默认有效期）'**
  String get forgetAdd;

  /// No description provided for @forgetOptions.
  ///
  /// In zh, this message translates to:
  /// **'速记选项'**
  String get forgetOptions;

  /// No description provided for @forgetDirectionLabel.
  ///
  /// In zh, this message translates to:
  /// **'方向'**
  String get forgetDirectionLabel;

  /// No description provided for @forgetDirNone.
  ///
  /// In zh, this message translates to:
  /// **'无'**
  String get forgetDirNone;

  /// No description provided for @forgetDirOut.
  ///
  /// In zh, this message translates to:
  /// **'借出'**
  String get forgetDirOut;

  /// No description provided for @forgetDirIn.
  ///
  /// In zh, this message translates to:
  /// **'借入'**
  String get forgetDirIn;

  /// No description provided for @forgetAmountLabel.
  ///
  /// In zh, this message translates to:
  /// **'金额（可选）'**
  String get forgetAmountLabel;

  /// No description provided for @forgetAmountInvalid.
  ///
  /// In zh, this message translates to:
  /// **'金额格式不对'**
  String get forgetAmountInvalid;

  /// No description provided for @forgetNeedContent.
  ///
  /// In zh, this message translates to:
  /// **'写点什么再保存'**
  String get forgetNeedContent;

  /// No description provided for @forgetSave.
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get forgetSave;

  /// No description provided for @forgetTtlLabel.
  ///
  /// In zh, this message translates to:
  /// **'有效期'**
  String get forgetTtlLabel;

  /// No description provided for @forgetTtlDays.
  ///
  /// In zh, this message translates to:
  /// **'{days} 天'**
  String forgetTtlDays(Object days);

  /// No description provided for @forgetTtlCustom.
  ///
  /// In zh, this message translates to:
  /// **'自定义'**
  String get forgetTtlCustom;

  /// No description provided for @forgetTtlCustomLabel.
  ///
  /// In zh, this message translates to:
  /// **'天数（1-{max}）'**
  String forgetTtlCustomLabel(Object max);

  /// No description provided for @forgetTtlInvalid.
  ///
  /// In zh, this message translates to:
  /// **'天数需在 1-{max} 之间'**
  String forgetTtlInvalid(Object max);

  /// No description provided for @forgetSaveOptions.
  ///
  /// In zh, this message translates to:
  /// **'保存选项'**
  String get forgetSaveOptions;

  /// No description provided for @forgetEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无速记——写一句，到期自动焚毁'**
  String get forgetEmpty;

  /// No description provided for @forgetBurnToday.
  ///
  /// In zh, this message translates to:
  /// **'今天焚'**
  String get forgetBurnToday;

  /// No description provided for @forgetBurnTomorrow.
  ///
  /// In zh, this message translates to:
  /// **'明天焚'**
  String get forgetBurnTomorrow;

  /// No description provided for @forgetBurnInDays.
  ///
  /// In zh, this message translates to:
  /// **'剩 {days} 天'**
  String forgetBurnInDays(Object days);

  /// No description provided for @forgetBurnNow.
  ///
  /// In zh, this message translates to:
  /// **'焚毁中'**
  String get forgetBurnNow;

  /// No description provided for @forgetSettleTooltip.
  ///
  /// In zh, this message translates to:
  /// **'了结（立即焚）'**
  String get forgetSettleTooltip;

  /// No description provided for @forgetBurned.
  ///
  /// In zh, this message translates to:
  /// **'已焚毁'**
  String get forgetBurned;

  /// No description provided for @forgetAdded.
  ///
  /// In zh, this message translates to:
  /// **'已记下，{days} 天后焚'**
  String forgetAdded(Object days);

  /// No description provided for @vltTypePasskey.
  ///
  /// In zh, this message translates to:
  /// **'通行密钥'**
  String get vltTypePasskey;

  /// No description provided for @vltSitePasskey.
  ///
  /// In zh, this message translates to:
  /// **'网站或服务'**
  String get vltSitePasskey;

  /// No description provided for @vltFieldRecovery.
  ///
  /// In zh, this message translates to:
  /// **'恢复代码（可选）'**
  String get vltFieldRecovery;

  /// No description provided for @vltAuthenticator.
  ///
  /// In zh, this message translates to:
  /// **'密钥存于'**
  String get vltAuthenticator;

  /// No description provided for @vltAuthIcloud.
  ///
  /// In zh, this message translates to:
  /// **'iCloud 钥匙串'**
  String get vltAuthIcloud;

  /// No description provided for @vltAuthBrowser.
  ///
  /// In zh, this message translates to:
  /// **'浏览器或手机'**
  String get vltAuthBrowser;

  /// No description provided for @vltAuthHardware.
  ///
  /// In zh, this message translates to:
  /// **'硬件安全钥匙'**
  String get vltAuthHardware;

  /// No description provided for @vltAuthManager.
  ///
  /// In zh, this message translates to:
  /// **'密码管理器'**
  String get vltAuthManager;

  /// No description provided for @vltAuthOther.
  ///
  /// In zh, this message translates to:
  /// **'其他'**
  String get vltAuthOther;

  /// No description provided for @accE2eeIgnoreBtn.
  ///
  /// In zh, this message translates to:
  /// **'忽略旧数据（不再提示）'**
  String get accE2eeIgnoreBtn;

  /// No description provided for @placeKindName.
  ///
  /// In zh, this message translates to:
  /// **'地点'**
  String get placeKindName;

  /// No description provided for @placeAddAction.
  ///
  /// In zh, this message translates to:
  /// **'添加地点'**
  String get placeAddAction;

  /// No description provided for @placeEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无收藏地点——饭馆、秘密去处、常去的地方，收藏起来'**
  String get placeEmpty;

  /// No description provided for @placeGroupUngrouped.
  ///
  /// In zh, this message translates to:
  /// **'未分组'**
  String get placeGroupUngrouped;

  /// No description provided for @placeFormAdd.
  ///
  /// In zh, this message translates to:
  /// **'添加地点'**
  String get placeFormAdd;

  /// No description provided for @placeFormEdit.
  ///
  /// In zh, this message translates to:
  /// **'编辑地点'**
  String get placeFormEdit;

  /// No description provided for @placeFieldName.
  ///
  /// In zh, this message translates to:
  /// **'地点名称'**
  String get placeFieldName;

  /// No description provided for @placeFieldNote.
  ///
  /// In zh, this message translates to:
  /// **'备注（可选）'**
  String get placeFieldNote;

  /// No description provided for @placeFieldGroup.
  ///
  /// In zh, this message translates to:
  /// **'分组（可选）'**
  String get placeFieldGroup;

  /// No description provided for @placeAdded.
  ///
  /// In zh, this message translates to:
  /// **'已收藏'**
  String get placeAdded;

  /// No description provided for @placeUpdated.
  ///
  /// In zh, this message translates to:
  /// **'已更新'**
  String get placeUpdated;

  /// No description provided for @placeDeleted.
  ///
  /// In zh, this message translates to:
  /// **'已删除'**
  String get placeDeleted;

  /// No description provided for @placeDeleteConfirm.
  ///
  /// In zh, this message translates to:
  /// **'删除收藏「{name}」？'**
  String placeDeleteConfirm(Object name);

  /// No description provided for @placeDeleteImpact.
  ///
  /// In zh, this message translates to:
  /// **'仅删除这条收藏，不影响其他数据。'**
  String get placeDeleteImpact;

  /// No description provided for @clPageTitle.
  ///
  /// In zh, this message translates to:
  /// **'事务清单'**
  String get clPageTitle;

  /// No description provided for @clCreate.
  ///
  /// In zh, this message translates to:
  /// **'新建清单'**
  String get clCreate;

  /// No description provided for @clPresetSection.
  ///
  /// In zh, this message translates to:
  /// **'预置清单'**
  String get clPresetSection;

  /// No description provided for @clMySection.
  ///
  /// In zh, this message translates to:
  /// **'我的清单'**
  String get clMySection;

  /// No description provided for @clMyEmpty.
  ///
  /// In zh, this message translates to:
  /// **'还没有自建清单——旅行准备、项目核查…点右下角新建'**
  String get clMyEmpty;

  /// No description provided for @clSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'{n} 项'**
  String clSubtitle(Object n);

  /// No description provided for @clSubtitleRich.
  ///
  /// In zh, this message translates to:
  /// **'{n} 项 · 含操作说明'**
  String clSubtitleRich(Object n);

  /// No description provided for @clCreateTitle.
  ///
  /// In zh, this message translates to:
  /// **'新建清单'**
  String get clCreateTitle;

  /// No description provided for @clEditTitle.
  ///
  /// In zh, this message translates to:
  /// **'编辑「{t}」'**
  String clEditTitle(Object t);

  /// No description provided for @clFieldTitle.
  ///
  /// In zh, this message translates to:
  /// **'清单标题'**
  String get clFieldTitle;

  /// No description provided for @clFieldItem.
  ///
  /// In zh, this message translates to:
  /// **'条目'**
  String get clFieldItem;

  /// No description provided for @clFieldDetail.
  ///
  /// In zh, this message translates to:
  /// **'说明（可选——怎么做/注意什么）'**
  String get clFieldDetail;

  /// No description provided for @clAddItem.
  ///
  /// In zh, this message translates to:
  /// **'添加条目'**
  String get clAddItem;

  /// No description provided for @clEdit.
  ///
  /// In zh, this message translates to:
  /// **'编辑清单'**
  String get clEdit;

  /// No description provided for @clResetChecks.
  ///
  /// In zh, this message translates to:
  /// **'重置勾选'**
  String get clResetChecks;

  /// No description provided for @clResetDone.
  ///
  /// In zh, this message translates to:
  /// **'已重置——可以重新核对'**
  String get clResetDone;

  /// No description provided for @clCreated.
  ///
  /// In zh, this message translates to:
  /// **'清单已创建'**
  String get clCreated;

  /// No description provided for @clSaved.
  ///
  /// In zh, this message translates to:
  /// **'清单已保存'**
  String get clSaved;

  /// No description provided for @clGone.
  ///
  /// In zh, this message translates to:
  /// **'清单不存在（可能已删除）'**
  String get clGone;

  /// No description provided for @clErrTitleEmpty.
  ///
  /// In zh, this message translates to:
  /// **'清单标题不能为空'**
  String get clErrTitleEmpty;

  /// No description provided for @clErrNoItems.
  ///
  /// In zh, this message translates to:
  /// **'至少要有一条条目'**
  String get clErrNoItems;

  /// No description provided for @placeFieldAddress.
  ///
  /// In zh, this message translates to:
  /// **'地址（可选）'**
  String get placeFieldAddress;

  /// No description provided for @placeFieldAddressHint.
  ///
  /// In zh, this message translates to:
  /// **'如：中山路 88 号（点击后可导航）'**
  String get placeFieldAddressHint;

  /// No description provided for @placeFieldCoord.
  ///
  /// In zh, this message translates to:
  /// **'坐标（可选）'**
  String get placeFieldCoord;

  /// No description provided for @placeFieldCoordHint.
  ///
  /// In zh, this message translates to:
  /// **'粘贴地图分享链接或坐标，如 39.9042, 116.4074'**
  String get placeFieldCoordHint;

  /// No description provided for @albumTitle.
  ///
  /// In zh, this message translates to:
  /// **'资料'**
  String get albumTitle;

  /// No description provided for @albumEmpty.
  ///
  /// In zh, this message translates to:
  /// **'还没有内容——点右下角 + 添加（照片/视频/录音/文件，端到端加密）'**
  String get albumEmpty;

  /// No description provided for @albumAddPhoto.
  ///
  /// In zh, this message translates to:
  /// **'添加珍藏'**
  String get albumAddPhoto;

  /// No description provided for @albumRecStart.
  ///
  /// In zh, this message translates to:
  /// **'开始录音'**
  String get albumRecStart;

  /// No description provided for @albumRecRunning.
  ///
  /// In zh, this message translates to:
  /// **'录音中……点「停止」保存到珍藏'**
  String get albumRecRunning;

  /// No description provided for @albumRecHint.
  ///
  /// In zh, this message translates to:
  /// **'录音将加密保存在珍藏库（仅本机与同步设备可见）'**
  String get albumRecHint;

  /// No description provided for @albumFormatsHint.
  ///
  /// In zh, this message translates to:
  /// **'文件支持：PDF/Word/Excel/PPT/TXT/Markdown/CSV/JSON/ZIP，音视频支持 MP3/M4A/WAV/MP4/MOV 等；单件上限 128MB，端到端加密'**
  String get albumFormatsHint;

  /// No description provided for @attachSectionTitle.
  ///
  /// In zh, this message translates to:
  /// **'附件（端到端加密）'**
  String get attachSectionTitle;

  /// No description provided for @attachOcrHint.
  ///
  /// In zh, this message translates to:
  /// **'点按照片可预览，预览中支持「转文字」识别'**
  String get attachOcrHint;

  /// No description provided for @attachAddPhoto.
  ///
  /// In zh, this message translates to:
  /// **'照片'**
  String get attachAddPhoto;

  /// No description provided for @attachAddVideo.
  ///
  /// In zh, this message translates to:
  /// **'视频'**
  String get attachAddVideo;

  /// No description provided for @attachAddRec.
  ///
  /// In zh, this message translates to:
  /// **'录音'**
  String get attachAddRec;

  /// No description provided for @attachAddFile.
  ///
  /// In zh, this message translates to:
  /// **'文件'**
  String get attachAddFile;

  /// No description provided for @attachAdd.
  ///
  /// In zh, this message translates to:
  /// **'添加附件'**
  String get attachAdd;

  /// No description provided for @attachOpen.
  ///
  /// In zh, this message translates to:
  /// **'打开'**
  String get attachOpen;

  /// No description provided for @attachBadType.
  ///
  /// In zh, this message translates to:
  /// **'不支持的类型 .{ext}（支持 PDF/Office/TXT/ZIP 等）'**
  String attachBadType(Object ext);

  /// No description provided for @attachRec.
  ///
  /// In zh, this message translates to:
  /// **'录音'**
  String get attachRec;

  /// No description provided for @attachRecStop.
  ///
  /// In zh, this message translates to:
  /// **'停止'**
  String get attachRecStop;

  /// No description provided for @attachMicDenied.
  ///
  /// In zh, this message translates to:
  /// **'麦克风权限被拒（系统设置里允许后重试）'**
  String get attachMicDenied;

  /// No description provided for @attachVideo.
  ///
  /// In zh, this message translates to:
  /// **'视频'**
  String get attachVideo;

  /// No description provided for @attachTooLarge.
  ///
  /// In zh, this message translates to:
  /// **'文件超过 128MB 上限（选更短的片段或压缩后重试）'**
  String get attachTooLarge;

  /// No description provided for @videoSourceTitle.
  ///
  /// In zh, this message translates to:
  /// **'选择视频来源'**
  String get videoSourceTitle;

  /// No description provided for @videoSourceRecord.
  ///
  /// In zh, this message translates to:
  /// **'录像'**
  String get videoSourceRecord;

  /// No description provided for @videoSourceFromGallery.
  ///
  /// In zh, this message translates to:
  /// **'从相册选择'**
  String get videoSourceFromGallery;

  /// No description provided for @videoSourceFilter.
  ///
  /// In zh, this message translates to:
  /// **'视频文件'**
  String get videoSourceFilter;

  /// No description provided for @mapOpenIn.
  ///
  /// In zh, this message translates to:
  /// **'「{a}」在地图中打开'**
  String mapOpenIn(Object a);

  /// No description provided for @mapOpenFailed.
  ///
  /// In zh, this message translates to:
  /// **'打开地图失败（未安装对应地图 App？）'**
  String get mapOpenFailed;

  /// No description provided for @mapAmap.
  ///
  /// In zh, this message translates to:
  /// **'高德地图'**
  String get mapAmap;

  /// No description provided for @mapBaidu.
  ///
  /// In zh, this message translates to:
  /// **'百度地图'**
  String get mapBaidu;

  /// No description provided for @mapApple.
  ///
  /// In zh, this message translates to:
  /// **'Apple 地图'**
  String get mapApple;

  /// No description provided for @mapGoogle.
  ///
  /// In zh, this message translates to:
  /// **'Google 地图'**
  String get mapGoogle;

  /// No description provided for @notifyTapStopBell.
  ///
  /// In zh, this message translates to:
  /// **'点按本通知可停止铃声'**
  String get notifyTapStopBell;

  /// No description provided for @rebootHintTitle.
  ///
  /// In zh, this message translates to:
  /// **'关于重启后提醒的说明'**
  String get rebootHintTitle;

  /// No description provided for @rebootHintBody.
  ///
  /// In zh, this message translates to:
  /// **'部分手机系统（如小米/红米）默认限制应用开机自动运行，手机重启后，已设置的提醒可能不再有通知或铃声。如果遇到这种情况，在系统设置中允许本应用自启动即可恢复。不开启也不影响日常使用——手机未重启时，提醒一切正常。是否开启由你决定。'**
  String get rebootHintBody;

  /// No description provided for @clCopy.
  ///
  /// In zh, this message translates to:
  /// **'复制清单'**
  String get clCopy;

  /// No description provided for @clCopied.
  ///
  /// In zh, this message translates to:
  /// **'已复制到「我的清单」，可编辑改名'**
  String get clCopied;

  /// No description provided for @clCopySuffix.
  ///
  /// In zh, this message translates to:
  /// **'（副本）'**
  String get clCopySuffix;

  /// No description provided for @clExpandAll.
  ///
  /// In zh, this message translates to:
  /// **'全部展开'**
  String get clExpandAll;

  /// No description provided for @clCollapseAll.
  ///
  /// In zh, this message translates to:
  /// **'全部收起'**
  String get clCollapseAll;

  /// No description provided for @clResetPreset.
  ///
  /// In zh, this message translates to:
  /// **'重置为预置'**
  String get clResetPreset;

  /// No description provided for @clResetPresetConfirm.
  ///
  /// In zh, this message translates to:
  /// **'仅重置这一张清单：标题与条目恢复出厂预置，当前勾选与你的修改将丢弃。'**
  String get clResetPresetConfirm;

  /// No description provided for @overviewIncomeStructure.
  ///
  /// In zh, this message translates to:
  /// **'收入结构'**
  String get overviewIncomeStructure;

  /// No description provided for @overviewExpenseLayers.
  ///
  /// In zh, this message translates to:
  /// **'支出分层'**
  String get overviewExpenseLayers;

  /// No description provided for @overviewFixedExpense.
  ///
  /// In zh, this message translates to:
  /// **'固定支出'**
  String get overviewFixedExpense;

  /// No description provided for @overviewVariableExpense.
  ///
  /// In zh, this message translates to:
  /// **'变动支出'**
  String get overviewVariableExpense;

  /// No description provided for @overviewFixedTag.
  ///
  /// In zh, this message translates to:
  /// **'固定'**
  String get overviewFixedTag;

  /// No description provided for @overviewTrend.
  ///
  /// In zh, this message translates to:
  /// **'趋势'**
  String get overviewTrend;

  /// No description provided for @overviewCashFlow.
  ///
  /// In zh, this message translates to:
  /// **'现金流'**
  String get overviewCashFlow;

  /// No description provided for @overviewNetWorth.
  ///
  /// In zh, this message translates to:
  /// **'净资产'**
  String get overviewNetWorth;

  /// No description provided for @accountsAssets.
  ///
  /// In zh, this message translates to:
  /// **'资产'**
  String get accountsAssets;

  /// No description provided for @accountsLiabilities.
  ///
  /// In zh, this message translates to:
  /// **'负债'**
  String get accountsLiabilities;

  /// No description provided for @kindCounterparty.
  ///
  /// In zh, this message translates to:
  /// **'往来'**
  String get kindCounterparty;

  /// No description provided for @ledgerSegOverview.
  ///
  /// In zh, this message translates to:
  /// **'概览'**
  String get ledgerSegOverview;

  /// No description provided for @ledgerSegDetail.
  ///
  /// In zh, this message translates to:
  /// **'明细'**
  String get ledgerSegDetail;

  /// No description provided for @ledgerSegAccounts.
  ///
  /// In zh, this message translates to:
  /// **'账户'**
  String get ledgerSegAccounts;

  /// No description provided for @filterBooks.
  ///
  /// In zh, this message translates to:
  /// **'账本'**
  String get filterBooks;

  /// No description provided for @filterAccounts.
  ///
  /// In zh, this message translates to:
  /// **'账户'**
  String get filterAccounts;

  /// No description provided for @filterPeriodWeek.
  ///
  /// In zh, this message translates to:
  /// **'周'**
  String get filterPeriodWeek;

  /// No description provided for @filterPeriodMonth.
  ///
  /// In zh, this message translates to:
  /// **'月'**
  String get filterPeriodMonth;

  /// No description provided for @filterPeriodQuarter.
  ///
  /// In zh, this message translates to:
  /// **'季'**
  String get filterPeriodQuarter;

  /// No description provided for @filterPeriodYear.
  ///
  /// In zh, this message translates to:
  /// **'年'**
  String get filterPeriodYear;

  /// No description provided for @bookHidden.
  ///
  /// In zh, this message translates to:
  /// **'已隐藏'**
  String get bookHidden;

  /// No description provided for @bookShow.
  ///
  /// In zh, this message translates to:
  /// **'显示'**
  String get bookShow;

  /// No description provided for @bookHide.
  ///
  /// In zh, this message translates to:
  /// **'隐藏'**
  String get bookHide;

  /// No description provided for @accHidden.
  ///
  /// In zh, this message translates to:
  /// **'已隐藏'**
  String get accHidden;

  /// No description provided for @accShow.
  ///
  /// In zh, this message translates to:
  /// **'显示'**
  String get accShow;

  /// No description provided for @accHide.
  ///
  /// In zh, this message translates to:
  /// **'隐藏'**
  String get accHide;

  /// No description provided for @bookClosed.
  ///
  /// In zh, this message translates to:
  /// **'已关闭'**
  String get bookClosed;

  /// No description provided for @prefWeekStart.
  ///
  /// In zh, this message translates to:
  /// **'周起点'**
  String get prefWeekStart;

  /// No description provided for @prefWeekStartMon.
  ///
  /// In zh, this message translates to:
  /// **'周一'**
  String get prefWeekStartMon;

  /// No description provided for @prefWeekStartSun.
  ///
  /// In zh, this message translates to:
  /// **'周日'**
  String get prefWeekStartSun;

  /// No description provided for @admCancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get admCancel;

  /// No description provided for @admCopy.
  ///
  /// In zh, this message translates to:
  /// **'复制'**
  String get admCopy;

  /// No description provided for @admOk.
  ///
  /// In zh, this message translates to:
  /// **'确定'**
  String get admOk;

  /// No description provided for @admUserEmail.
  ///
  /// In zh, this message translates to:
  /// **'邮箱'**
  String get admUserEmail;

  /// No description provided for @formDiscardChangesHint.
  ///
  /// In zh, this message translates to:
  /// **'当前表单内容尚未保存，关闭后将丢失。确定放弃这些修改吗？'**
  String get formDiscardChangesHint;

  /// No description provided for @formDiscardChangesConfirm.
  ///
  /// In zh, this message translates to:
  /// **'放弃修改'**
  String get formDiscardChangesConfirm;

  /// No description provided for @categoryTier1.
  ///
  /// In zh, this message translates to:
  /// **'分类'**
  String get categoryTier1;

  /// No description provided for @hierarchyCardTitle.
  ///
  /// In zh, this message translates to:
  /// **'需求层次分布'**
  String get hierarchyCardTitle;

  /// No description provided for @categoryTier2.
  ///
  /// In zh, this message translates to:
  /// **'二级分类（可选）'**
  String get categoryTier2;

  /// No description provided for @categoryTier2None.
  ///
  /// In zh, this message translates to:
  /// **'只用一级'**
  String get categoryTier2None;

  /// No description provided for @regConfiguring.
  ///
  /// In zh, this message translates to:
  /// **'正在配置端到端加密…'**
  String get regConfiguring;

  /// No description provided for @accStatusTierExpiry.
  ///
  /// In zh, this message translates to:
  /// **'有效期'**
  String get accStatusTierExpiry;

  /// No description provided for @entTierNoExpiry.
  ///
  /// In zh, this message translates to:
  /// **'长期'**
  String get entTierNoExpiry;

  /// No description provided for @loginProgress.
  ///
  /// In zh, this message translates to:
  /// **'正在登录…'**
  String get loginProgress;

  /// No description provided for @syncProgressBanner.
  ///
  /// In zh, this message translates to:
  /// **'正在同步数据…（已拉取 {count} 行）'**
  String syncProgressBanner(Object count);

  /// No description provided for @helpDataCollectionTitle.
  ///
  /// In zh, this message translates to:
  /// **'个人信息收集清单'**
  String get helpDataCollectionTitle;

  /// No description provided for @helpDataSharingTitle.
  ///
  /// In zh, this message translates to:
  /// **'第三方信息共享清单'**
  String get helpDataSharingTitle;

  /// No description provided for @helpPermissionsTitle.
  ///
  /// In zh, this message translates to:
  /// **'系统权限说明'**
  String get helpPermissionsTitle;

  /// No description provided for @helpDisclaimerTitle.
  ///
  /// In zh, this message translates to:
  /// **'免责声明'**
  String get helpDisclaimerTitle;

  /// No description provided for @helpDcCollectGroup.
  ///
  /// In zh, this message translates to:
  /// **'我们收集的信息'**
  String get helpDcCollectGroup;

  /// No description provided for @helpDcNotCollectGroup.
  ///
  /// In zh, this message translates to:
  /// **'我们不收集的信息'**
  String get helpDcNotCollectGroup;

  /// No description provided for @helpDcLogsGroup.
  ///
  /// In zh, this message translates to:
  /// **'日志（滚动保留 30 天）'**
  String get helpDcLogsGroup;

  /// No description provided for @helpDcRowEmail.
  ///
  /// In zh, this message translates to:
  /// **'邮箱地址'**
  String get helpDcRowEmail;

  /// No description provided for @helpDcRowEmailP.
  ///
  /// In zh, this message translates to:
  /// **'注册、登录验证、账户恢复、服务通知'**
  String get helpDcRowEmailP;

  /// No description provided for @helpDcRowUsage.
  ///
  /// In zh, this message translates to:
  /// **'使用量（存储字节 / 行数）'**
  String get helpDcRowUsage;

  /// No description provided for @helpDcRowUsageP.
  ///
  /// In zh, this message translates to:
  /// **'配额管理与用量展示'**
  String get helpDcRowUsageP;

  /// No description provided for @helpDcRowActive.
  ///
  /// In zh, this message translates to:
  /// **'最后活跃时间'**
  String get helpDcRowActive;

  /// No description provided for @helpDcRowActiveP.
  ///
  /// In zh, this message translates to:
  /// **'服务运行、应急包等待期计算'**
  String get helpDcRowActiveP;

  /// No description provided for @helpDcRowDevice.
  ///
  /// In zh, this message translates to:
  /// **'设备平台与名称'**
  String get helpDcRowDevice;

  /// No description provided for @helpDcRowDeviceP.
  ///
  /// In zh, this message translates to:
  /// **'设备管理（「我的设备」列表显示）'**
  String get helpDcRowDeviceP;

  /// No description provided for @helpDcRowProfile.
  ///
  /// In zh, this message translates to:
  /// **'昵称与头像'**
  String get helpDcRowProfile;

  /// No description provided for @helpDcRowProfileP.
  ///
  /// In zh, this message translates to:
  /// **'家庭共享中成员互认（端到端加密存储）'**
  String get helpDcRowProfileP;

  /// No description provided for @helpDcRowOcr.
  ///
  /// In zh, this message translates to:
  /// **'识别质量反馈'**
  String get helpDcRowOcr;

  /// No description provided for @helpDcRowOcrP.
  ///
  /// In zh, this message translates to:
  /// **'仅在你主动发送反馈邮件时——附件单据仅用于改进识别算法'**
  String get helpDcRowOcrP;

  /// No description provided for @helpDcNoContent.
  ///
  /// In zh, this message translates to:
  /// **'数据内容'**
  String get helpDcNoContent;

  /// No description provided for @helpDcNoContentP.
  ///
  /// In zh, this message translates to:
  /// **'端到端加密——服务器技术上无法读取'**
  String get helpDcNoContentP;

  /// No description provided for @helpDcNoContacts.
  ///
  /// In zh, this message translates to:
  /// **'通讯录 / 定位 / 照片信息'**
  String get helpDcNoContacts;

  /// No description provided for @helpDcNoContactsP.
  ///
  /// In zh, this message translates to:
  /// **'不采集、不上传'**
  String get helpDcNoContactsP;

  /// No description provided for @helpDcNoTrackers.
  ///
  /// In zh, this message translates to:
  /// **'广告标识符 / 设备 ID'**
  String get helpDcNoTrackers;

  /// No description provided for @helpDcNoTrackersP.
  ///
  /// In zh, this message translates to:
  /// **'不采集'**
  String get helpDcNoTrackersP;

  /// No description provided for @helpDcNoBehavior.
  ///
  /// In zh, this message translates to:
  /// **'行为轨迹 / 点击流'**
  String get helpDcNoBehavior;

  /// No description provided for @helpDcNoBehaviorP.
  ///
  /// In zh, this message translates to:
  /// **'不采集、无第三方分析'**
  String get helpDcNoBehaviorP;

  /// No description provided for @helpDcRowLog.
  ///
  /// In zh, this message translates to:
  /// **'IP 地址与请求路径'**
  String get helpDcRowLog;

  /// No description provided for @helpDcRowLogP.
  ///
  /// In zh, this message translates to:
  /// **'仅用于安全排障，30 天后自动删除'**
  String get helpDcRowLogP;

  /// No description provided for @helpDcRequired.
  ///
  /// In zh, this message translates to:
  /// **'必要'**
  String get helpDcRequired;

  /// No description provided for @helpDcOptional.
  ///
  /// In zh, this message translates to:
  /// **'可选'**
  String get helpDcOptional;

  /// No description provided for @helpDcFooter.
  ///
  /// In zh, this message translates to:
  /// **'本清单依据《中华人民共和国个人信息保护法》第十七条编制，详细信息见「隐私政策」。'**
  String get helpDcFooter;

  /// No description provided for @helpDsIntro.
  ///
  /// In zh, this message translates to:
  /// **'除以下情形外，我们不会向任何第三方提供你的个人信息。'**
  String get helpDsIntro;

  /// No description provided for @helpDsMail.
  ///
  /// In zh, this message translates to:
  /// **'邮件推送服务（阿里云）'**
  String get helpDsMail;

  /// No description provided for @helpDsMailP.
  ///
  /// In zh, this message translates to:
  /// **'用途：发送注册验证码、登录配对码与应急包通知；共享内容：收件人邮箱地址。我们选择阿里云 DirectMail 作为邮件发送通道。'**
  String get helpDsMailP;

  /// No description provided for @helpDsPay.
  ///
  /// In zh, this message translates to:
  /// **'支付服务商（Apple / Google / Paddle）'**
  String get helpDsPay;

  /// No description provided for @helpDsPayP.
  ///
  /// In zh, this message translates to:
  /// **'用途：处理订阅付款；共享内容：订单信息（不含数据内容）。付款由支付服务商直接处理，我们不存储支付凭证。'**
  String get helpDsPayP;

  /// No description provided for @helpDsNoSell.
  ///
  /// In zh, this message translates to:
  /// **'不卖给第三方'**
  String get helpDsNoSell;

  /// No description provided for @helpDsNoSellP.
  ///
  /// In zh, this message translates to:
  /// **'我们不将你的个人信息出售或交易给任何第三方。'**
  String get helpDsNoSellP;

  /// No description provided for @helpDsNoAds.
  ///
  /// In zh, this message translates to:
  /// **'不用于广告'**
  String get helpDsNoAds;

  /// No description provided for @helpDsNoAdsP.
  ///
  /// In zh, this message translates to:
  /// **'无广告、无第三方分析 SDK、无行为追踪。'**
  String get helpDsNoAdsP;

  /// No description provided for @helpDsNoTrain.
  ///
  /// In zh, this message translates to:
  /// **'不用于 AI 训练'**
  String get helpDsNoTrain;

  /// No description provided for @helpDsNoTrainP.
  ///
  /// In zh, this message translates to:
  /// **'数据内容端到端加密，我们技术上无法访问，更不可能用于模型训练。'**
  String get helpDsNoTrainP;

  /// No description provided for @helpPermCamera.
  ///
  /// In zh, this message translates to:
  /// **'相机（拍照）'**
  String get helpPermCamera;

  /// No description provided for @helpPermCameraP.
  ///
  /// In zh, this message translates to:
  /// **'添加照片附件时主动拍照使用，不会后台访问。'**
  String get helpPermCameraP;

  /// No description provided for @helpPermPhotos.
  ///
  /// In zh, this message translates to:
  /// **'照片库（选择照片）'**
  String get helpPermPhotos;

  /// No description provided for @helpPermPhotosP.
  ///
  /// In zh, this message translates to:
  /// **'添加照片附件时使用，只访问你选择的照片，不批量扫描。'**
  String get helpPermPhotosP;

  /// No description provided for @helpPermNotif.
  ///
  /// In zh, this message translates to:
  /// **'通知（日程 / 用药提醒）'**
  String get helpPermNotif;

  /// No description provided for @helpPermNotifP.
  ///
  /// In zh, this message translates to:
  /// **'本机触发的本地提醒，不涉及网络通信。'**
  String get helpPermNotifP;

  /// No description provided for @helpPermNetwork.
  ///
  /// In zh, this message translates to:
  /// **'网络（数据同步）'**
  String get helpPermNetwork;

  /// No description provided for @helpPermNetworkP.
  ///
  /// In zh, this message translates to:
  /// **'与云端同步服务器通信，用于端到端加密同步与备份。'**
  String get helpPermNetworkP;

  /// No description provided for @helpPermBiometric.
  ///
  /// In zh, this message translates to:
  /// **'生物识别（Face ID / 指纹）'**
  String get helpPermBiometric;

  /// No description provided for @helpPermBiometricP.
  ///
  /// In zh, this message translates to:
  /// **'仅调用系统生物识别完成验证（应用不采集、不存储任何指纹或面部数据，只收到「通过/未通过」结果）；解锁凭据保存于系统安全存储。'**
  String get helpPermBiometricP;

  /// No description provided for @helpPermFooter.
  ///
  /// In zh, this message translates to:
  /// **'以上为本应用请求的全部系统权限。我们不请求：通讯录、后台定位、后台读取剪贴板。'**
  String get helpPermFooter;

  /// No description provided for @helpDiscHealth.
  ///
  /// In zh, this message translates to:
  /// **'健康记录'**
  String get helpDiscHealth;

  /// No description provided for @helpDiscHealthP.
  ///
  /// In zh, this message translates to:
  /// **'健康记录功能仅用于记录、提醒与归档个人就诊、用药和检查信息，不提供任何医疗建议、诊断或治疗意见。健康问题请咨询执业医师。'**
  String get helpDiscHealthP;

  /// No description provided for @helpDiscSecurity.
  ///
  /// In zh, this message translates to:
  /// **'数据安全'**
  String get helpDiscSecurity;

  /// No description provided for @helpDiscSecurityP.
  ///
  /// In zh, this message translates to:
  /// **'数据采用端到端加密保护。请妥善保管主口令与恢复码——丢失后服务器侧数据将无法恢复。建议定期导出备份到本地安全存储。'**
  String get helpDiscSecurityP;

  /// No description provided for @helpDiscAvail.
  ///
  /// In zh, this message translates to:
  /// **'服务可用性'**
  String get helpDiscAvail;

  /// No description provided for @helpDiscAvailP.
  ///
  /// In zh, this message translates to:
  /// **'数据默认保存在本机，云端服务故障不影响本机数据的记录与查看。因服务不可用造成的损失，赔偿上限为该用户前 12 个月支付的服务费用。'**
  String get helpDiscAvailP;

  /// No description provided for @helpDiscUser.
  ///
  /// In zh, this message translates to:
  /// **'用户责任'**
  String get helpDiscUser;

  /// No description provided for @helpDiscUserP.
  ///
  /// In zh, this message translates to:
  /// **'你对自己录入数据的准确性负责；不得利用本应用存储违法内容。'**
  String get helpDiscUserP;

  /// No description provided for @helpDiscScope.
  ///
  /// In zh, this message translates to:
  /// **'免责范围'**
  String get helpDiscScope;

  /// No description provided for @helpDiscScopeP.
  ///
  /// In zh, this message translates to:
  /// **'在法律允许的最大范围内，本应用对间接损失与利润损失不承担责任；口令丢失导致数据无法恢复属于端到端加密的设计特性，不在赔偿范围。'**
  String get helpDiscScopeP;

  /// No description provided for @helpDocBackupTitle.
  ///
  /// In zh, this message translates to:
  /// **'数据备份与导出'**
  String get helpDocBackupTitle;

  /// No description provided for @helpDocBackupBody.
  ///
  /// In zh, this message translates to:
  /// **'所有数据可随时导出为 JSON / CSV 文件留存本地。云端数据经端到端加密，服务器无法读取；导出文件本身未加密，请存放在安全位置。'**
  String get helpDocBackupBody;

  /// No description provided for @helpDocSubTitle.
  ///
  /// In zh, this message translates to:
  /// **'订阅与配额'**
  String get helpDocSubTitle;

  /// No description provided for @helpDocSubBody.
  ///
  /// In zh, this message translates to:
  /// **'所有数据默认保存在本机，开箱即用；云端同步与备份由托管订阅提供，不同档位对应不同存储容量。可在「管理 → 订阅」查看当前档位与用量。'**
  String get helpDocSubBody;

  /// No description provided for @storageRowsCountN.
  ///
  /// In zh, this message translates to:
  /// **'{n} 条'**
  String storageRowsCountN(Object n);

  /// No description provided for @consentGateTitle.
  ///
  /// In zh, this message translates to:
  /// **'欢迎使用妥匣'**
  String get consentGateTitle;

  /// No description provided for @consentGatePrivacy.
  ///
  /// In zh, this message translates to:
  /// **'隐私政策要点'**
  String get consentGatePrivacy;

  /// No description provided for @consentGateP1.
  ///
  /// In zh, this message translates to:
  /// **'我们只收集邮箱（注册用）和用量元数据——你的数据内容在你的设备上加密，服务器无法读取'**
  String get consentGateP1;

  /// No description provided for @consentGateP2.
  ///
  /// In zh, this message translates to:
  /// **'无广告、无追踪、无第三方分析、不卖数据'**
  String get consentGateP2;

  /// No description provided for @consentGateP3.
  ///
  /// In zh, this message translates to:
  /// **'本应用包含健康记录功能（敏感个人信息，首次使用时需单独同意）'**
  String get consentGateP3;

  /// No description provided for @consentGateWarn.
  ///
  /// In zh, this message translates to:
  /// **'重要提示'**
  String get consentGateWarn;

  /// No description provided for @consentGateWarnBody.
  ///
  /// In zh, this message translates to:
  /// **'主口令与 12 词恢复码只在你手上——丢失后云端数据不可恢复（端到端加密的设计特性）。请务必备份恢复码。'**
  String get consentGateWarnBody;

  /// No description provided for @consentGatePrivacyLink.
  ///
  /// In zh, this message translates to:
  /// **'完整隐私政策'**
  String get consentGatePrivacyLink;

  /// No description provided for @consentGateTermsLink.
  ///
  /// In zh, this message translates to:
  /// **'用户协议'**
  String get consentGateTermsLink;

  /// No description provided for @consentGateAgree.
  ///
  /// In zh, this message translates to:
  /// **'同意并继续'**
  String get consentGateAgree;

  /// No description provided for @consentGateDisagree.
  ///
  /// In zh, this message translates to:
  /// **'不同意'**
  String get consentGateDisagree;

  /// No description provided for @consentGateDisagreeTitle.
  ///
  /// In zh, this message translates to:
  /// **'需要同意才能使用'**
  String get consentGateDisagreeTitle;

  /// No description provided for @consentGateDisagreeBody.
  ///
  /// In zh, this message translates to:
  /// **'妥匣需要你了解并同意隐私政策与用户协议后才能使用。你可以随时在「帮助中心」查看这些文件。'**
  String get consentGateDisagreeBody;

  /// No description provided for @consentGateDisagreeRetry.
  ///
  /// In zh, this message translates to:
  /// **'重新查看'**
  String get consentGateDisagreeRetry;

  /// No description provided for @consentGateExit.
  ///
  /// In zh, this message translates to:
  /// **'退出应用'**
  String get consentGateExit;

  /// No description provided for @regConsentLabel.
  ///
  /// In zh, this message translates to:
  /// **'我已阅读并同意《用户协议》和《隐私政策》，并理解端到端加密意味着丢失主口令后云端数据将无法恢复'**
  String get regConsentLabel;

  /// No description provided for @healthConsentBarHint.
  ///
  /// In zh, this message translates to:
  /// **'健康数据为敏感个人信息，经端到端加密仅存于你的设备与加密云端。你可随时删除全部健康记录。'**
  String get healthConsentBarHint;

  /// No description provided for @healthConsentBarExpand.
  ///
  /// In zh, this message translates to:
  /// **'查看完整说明'**
  String get healthConsentBarExpand;

  /// No description provided for @regConsentRequired.
  ///
  /// In zh, this message translates to:
  /// **'请先勾选同意《用户协议》和《隐私政策》'**
  String get regConsentRequired;

  /// No description provided for @fbEmailIntro.
  ///
  /// In zh, this message translates to:
  /// **'遇到问题或有建议？发邮件告诉我们。邮件不依赖我们的服务器，服务器故障期间也能送达。'**
  String get fbEmailIntro;

  /// No description provided for @fbOpenMail.
  ///
  /// In zh, this message translates to:
  /// **'打开邮件客户端'**
  String get fbOpenMail;

  /// No description provided for @fbCopyAddress.
  ///
  /// In zh, this message translates to:
  /// **'复制邮箱地址'**
  String get fbCopyAddress;

  /// No description provided for @fbCopied.
  ///
  /// In zh, this message translates to:
  /// **'已复制，请粘贴到你的邮件应用'**
  String get fbCopied;

  /// No description provided for @fbEmailNote.
  ///
  /// In zh, this message translates to:
  /// **'邮件内容不经我们的服务器。如需附截图，请在邮件中直接添加。'**
  String get fbEmailNote;

  /// No description provided for @fbMailSubject.
  ///
  /// In zh, this message translates to:
  /// **'Abscondix 反馈'**
  String get fbMailSubject;

  /// No description provided for @diagLogTile.
  ///
  /// In zh, this message translates to:
  /// **'导出诊断日志'**
  String get diagLogTile;

  /// No description provided for @diagLogIntro.
  ///
  /// In zh, this message translates to:
  /// **'诊断日志仅含技术信息（错误、异常堆栈、模块名与时间），不含你的任何数据；本地滚动保留 30 天。导出的文件可随反馈邮件发送，帮助定位问题。'**
  String get diagLogIntro;

  /// No description provided for @diagLogConfirm.
  ///
  /// In zh, this message translates to:
  /// **'导出'**
  String get diagLogConfirm;

  /// No description provided for @diagLogEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无日志可导出'**
  String get diagLogEmpty;

  /// No description provided for @diagLogDone.
  ///
  /// In zh, this message translates to:
  /// **'已导出诊断日志：{where}'**
  String diagLogDone(String where);

  /// No description provided for @diagLogWhereShared.
  ///
  /// In zh, this message translates to:
  /// **'分享面板导出（iOS「存储到文件」时你选择的位置）'**
  String get diagLogWhereShared;

  /// No description provided for @diagLogWhereDownload.
  ///
  /// In zh, this message translates to:
  /// **'浏览器下载（默认下载文件夹）'**
  String get diagLogWhereDownload;

  /// No description provided for @diagLogFailed.
  ///
  /// In zh, this message translates to:
  /// **'导出失败：{error}'**
  String diagLogFailed(String error);

  /// No description provided for @fbMailBody.
  ///
  /// In zh, this message translates to:
  /// **'请描述你遇到的问题或建议：\n\n\n——\nApp 版本：{version}\n平台：{platform}\n语言：{language}'**
  String fbMailBody(String version, String platform, String language);

  /// No description provided for @entValidityLabel.
  ///
  /// In zh, this message translates to:
  /// **'有效期：{value}'**
  String entValidityLabel(String value);

  /// No description provided for @entValidityPermanent.
  ///
  /// In zh, this message translates to:
  /// **'长期'**
  String get entValidityPermanent;

  /// No description provided for @entValidityUntil.
  ///
  /// In zh, this message translates to:
  /// **'至 {date}'**
  String entValidityUntil(String date);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'de',
    'en',
    'es',
    'fr',
    'id',
    'it',
    'ja',
    'pl',
    'pt',
    'ru',
    'tr',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'id':
      return AppLocalizationsId();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'tr':
      return AppLocalizationsTr();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
