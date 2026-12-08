// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'Abscondix';

  @override
  String get navLedger => 'الحسابات';

  @override
  String get navItems => 'الأشياء';

  @override
  String get vltEmpty => 'لا توجد بيانات دخول';

  @override
  String get vltSharedBadge => 'مشاركة عائلية';

  @override
  String get vltSharedReadonly =>
      'المدخلات المشتركة عائليًا للقراءة فقط؛ النسخ يعمل. التعديلات من صاحبها (أدِرها في المشاركة العائلية)';

  @override
  String sharedBadgeN(Object n, Object name) {
    return '$name +$n';
  }

  @override
  String get sharedBadgeOwner => 'بواسطة ';

  @override
  String get loadingCategories => 'يجري تحميل الفئات…';

  @override
  String get shareTreeMemberHint =>
      'العناصر المعلّمة بـ«مشاركة المالك» هي نطاق مشاركة مالك المجموعة (للمجموعة كلها)؛ يمكنك أدناه تحديد محتواك الخاص لمشاركته';

  @override
  String get shareTreeReadOnlyHint =>
      'عضو للقراءة فقط: يمكنك عرض نطاقات المشاركة دون تغييرها';

  @override
  String shareScopeBulkOnTitle(Object name) {
    return 'مشاركة «$name»';
  }

  @override
  String get shareScopeBulkOnConfirm =>
      'سيُشارك كل المحتوى الحالي والإضافات المستقبلية في هذا النطاق مع المجموعة. المتابعة؟';

  @override
  String shareScopeBulkOffTitle(Object name) {
    return 'إيقاف مشاركة «$name»';
  }

  @override
  String get shareScopeBulkOffConfirm =>
      'سيُزال كل محتوى هذا النطاق من المجموعة. المتابعة؟';

  @override
  String get vltAdd => 'إضافة بيانات دخول';

  @override
  String get vltEdit => 'تعديل بيانات الدخول';

  @override
  String get vltSite => 'الموقع (مثل متجر ما)';

  @override
  String get vltUsername => 'اسم المستخدم';

  @override
  String get vltPassword => 'كلمة المرور';

  @override
  String get vltTypePassword => 'كلمة مرور';

  @override
  String get vltTypeIdCard => 'وثيقة هوية';

  @override
  String get vltTypeTotp => '2FA';

  @override
  String get vltTypeBankCard => 'بطاقة بنكية';

  @override
  String get vltTypeSshKey => 'مفتاح SSH';

  @override
  String get vltSiteIdCard => 'اسم الوثيقة (مثل جواز السفر)';

  @override
  String get vltSiteTotp => 'الخدمة';

  @override
  String get vltSiteBankCard => 'البنك';

  @override
  String get vltSiteSshKey => 'الغرض/المضيف';

  @override
  String get vltUserHolder => 'الاسم/حامل البطاقة';

  @override
  String get vltUserSsh => 'اسم المستخدم';

  @override
  String get vltFieldNumber => 'رقم الوثيقة';

  @override
  String get vltFieldTotpSecret => 'سر TOTP ‏(Base32)';

  @override
  String get vltFieldCardNo => 'رقم البطاقة';

  @override
  String get vltFieldPrivateKey => 'المفتاح الخاص';

  @override
  String get vltValidUntil => 'صالح حتى';

  @override
  String get vltIssuer => 'الجهة المصدرة';

  @override
  String get vltCardType => 'نوع البطاقة (مدين/ائتمان)';

  @override
  String get vltUrl => 'الرابط';

  @override
  String get vltNote => 'ملاحظة (اختياري)';

  @override
  String get vltGenerate => 'توليد';

  @override
  String get vltCheckOne => 'فحص التسريب';

  @override
  String get vltCheckAll => 'فحص الكل';

  @override
  String get vltCheckNone => 'لا كلمات مرور للفحص';

  @override
  String get vltSafe => 'غير موجودة في التسريبات المعروفة';

  @override
  String get vltCopy => 'نسخ كلمة المرور';

  @override
  String get vltSaved => 'تم الحفظ';

  @override
  String get vltUpdated => 'محدثة';

  @override
  String get vltLockedHint => 'الخزنة مقفلة — أدخل عبارة المرور الرئيسية';

  @override
  String get vltPlainWarning =>
      'E2EE مغلق: كلمات المرور محفوظة نصًا صريحًا على هذا الجهاز. فعّل E2EE في الإدارة.';

  @override
  String vltPwnedCount(Object n) {
    return 'عُثر على $n كلمة مرور في التسريبات!';
  }

  @override
  String vltPwned(Object n) {
    return 'مسرّبة ($n ظهورًا)';
  }

  @override
  String vltCopied(Object s) {
    return 'نُسخت — تُمسح الحافظة بعد $s ثانية';
  }

  @override
  String get vltTotpWaitSecret => 'أدخل سرًا صالحًا لعرض الرمز الحي';

  @override
  String get vltTotpCopied => 'نُسخ';

  @override
  String get vltHealthEntry => 'فحص صحة الخزنة';

  @override
  String vltHealthProgress(Object n, Object m) {
    return 'يجري الفحص $n/$m…';
  }

  @override
  String vltCheckNetFail(Object n) {
    return 'فشل $n فحصًا (الشبكة)';
  }

  @override
  String get schEmpty => 'لا توجد أحداث';

  @override
  String get schAdd => 'إضافة';

  @override
  String get schEdit => 'تعديل الموعد';

  @override
  String get schTitle => 'العنوان';

  @override
  String get schTitleRequired => 'العنوان لا يمكن أن يكون فارغًا';

  @override
  String get schNote => 'ملاحظة (اختياري)';

  @override
  String get schKind => 'النوع';

  @override
  String get schKindTodo => 'مهمة';

  @override
  String get schKindEvent => 'حدث';

  @override
  String get schKindAnniversary => 'مناسبة سنوية';

  @override
  String get schRepeat => 'تكرار';

  @override
  String get schRepeatLabel => 'التكرار';

  @override
  String get schRepNone => 'أبدًا';

  @override
  String get schRepDaily => 'يومي';

  @override
  String get schRepWeekly => 'أسبوعي';

  @override
  String get schRepMonthly => 'شهري';

  @override
  String get schRepYearly => 'سنوي';

  @override
  String get schRemind => 'تذكير (داخل التطبيق)';

  @override
  String get schRemindOff => 'مغلق';

  @override
  String schRemindAt(Object m) {
    return 'قبل $m دقيقة';
  }

  @override
  String get schOverdue => 'متأخر';

  @override
  String get schToday => 'اليوم';

  @override
  String get schUpcoming => 'القادم';

  @override
  String get schDone => 'تم';

  @override
  String get schAllDay => 'طوال اليوم';

  @override
  String schDatePick(Object d) {
    return 'التاريخ $d';
  }

  @override
  String schCountdown(Object d, Object h, Object m) {
    return 'بعد $d يوم $h ساعة $m دقيقة';
  }

  @override
  String schCountdownHm(Object h, Object m) {
    return 'بعد $h ساعة $m دقيقة';
  }

  @override
  String schCountdownM(Object m) {
    return 'بعد $m دقيقة';
  }

  @override
  String schRemindTooClose(Object m) {
    return 'وقت التذكير فات أو قريب جدًا (هامش $m دقيقة) — لن يُضبط تذكير';
  }

  @override
  String get schNotifyFail =>
      'فشل جدولة التذكير (تحقق من أذونات الإشعار/المنبه)';

  @override
  String monthShort(Object m) {
    return '$m';
  }

  @override
  String schStartsAt(Object time) {
    return 'يبدأ الساعة $time';
  }

  @override
  String schStartsAtDay(Object date) {
    return 'يوم $date (طوال اليوم)';
  }

  @override
  String get navSchedule => 'المواعيد';

  @override
  String get navVault => 'الخزنة';

  @override
  String get privacyFirstAsk =>
      'إجراء فحص ذاتي للخصوصية لدقيقة واحدة؟ (إدارة → دفاع الخصوصية)';

  @override
  String get privacyFirstAskGo => 'افعلها';

  @override
  String get privacyFirstAskLater => 'لاحقًا';

  @override
  String get navManage => 'الإعدادات';

  @override
  String get navHealth => 'الصحة';

  @override
  String get navDashboard => 'النظرة العامة';

  @override
  String get navToday => 'اليوم';

  @override
  String get cmdPaletteHint => 'البحث في السجلات… (Ctrl+K)';

  @override
  String get cmdActionsHeader => 'أوامر';

  @override
  String get cmdRecordsHeader => 'السجلات';

  @override
  String get cmdNoResult => 'لا مطابقة';

  @override
  String get cmdGoPrivacy => 'البيانات والأمان';

  @override
  String get cmdGoSovereignty => 'سيادة البيانات (تصدير/نقل/سلة)';

  @override
  String get cmdGoCategory => 'مركز الفئات';

  @override
  String get paletteJumpGroup => 'الانتقال إلى';

  @override
  String get paletteDomainSub => 'نطاق';

  @override
  String get paletteSettingsSub => 'الإعدادات';

  @override
  String get insightEnable => 'بطاقات الرؤى';

  @override
  String get insightEnableDesc =>
      'محرك قواعد محلي (البيانات لا تغادر هذا الجهاز أبدًا)؛ معطل افتراضيًا — عند تفعيله تظهر النتائج في صفحة النظرة العامة';

  @override
  String get insightParamDeficit => 'أشهر العجز المتتالية';

  @override
  String get insightParamShare => 'نسبة الفئة الواحدة %';

  @override
  String get insightParamPile => 'تراكم المواعيد المتأخرة';

  @override
  String get insightParamMeds => 'انتهاء الأدوية خلال أيام';

  @override
  String get insightSaved => 'حُفظ وطُبّق';

  @override
  String get insightParamsTitle => 'معلمات الرؤى';

  @override
  String insRuleDeficit(Object n, Object cur) {
    return '$cur في عجز $n شهرًا متتاليًا — راجع توزيع مصروفاتك';
  }

  @override
  String insRuleShare(Object cat, Object share) {
    return '«$cat» يستحوذ على $share% من مصروف هذا الشهر — تركز ملحوظ';
  }

  @override
  String insRuleWarranty(Object n) {
    return '$n شيءًا يقترب انتهاء ضمانه — خطّط مسبقًا';
  }

  @override
  String insRuleBorrow(Object n) {
    return '$n شيءًا معارًا حان أو تأخر إرجاعه';
  }

  @override
  String insRulePile(Object n) {
    return '$n موعدًا متأخرًا — نظّف أو أعِد الجدولة';
  }

  @override
  String insRuleMeds(Object n, Object days) {
    return '$n خطة أدوية تنتهي خلال $days يومًا';
  }

  @override
  String get accountsSectionTitle => 'الحسابات';

  @override
  String get sectionBooks => 'الدفاتر';

  @override
  String get newBook => 'دفتر جديد';

  @override
  String get newBookHint => 'مثل المستردات، السفر';

  @override
  String get sectionCategories => 'الفئات';

  @override
  String get kindExpense => 'مصروف';

  @override
  String get kindIncome => 'إيراد';

  @override
  String categoryWithKind(Object name, Object kind) {
    return '$name ($kind)';
  }

  @override
  String addSubOf(Object name) {
    return 'إضافة فئة فرعية من «$name»';
  }

  @override
  String newSubUnder(Object name) {
    return 'إضافة فئة فرعية تحت «$name»';
  }

  @override
  String get newTopCategory => 'فئة رئيسية جديدة';

  @override
  String get categoryNameHint => 'اسم الفئة';

  @override
  String get nameHint => 'الاسم';

  @override
  String get renameCategory => 'إعادة تسمية الفئة';

  @override
  String get rename => 'إعادة تسمية';

  @override
  String get bookDeleteEntry => 'حذف الدفتر';

  @override
  String get bookDeleteConfirm =>
      'حذف هذا الدفتر؟ تبقى معاملاته (مرئية تحت «الكل»)؛ ويمكن استعادة الدفتر من السلة.';

  @override
  String get disableKeepHistory => 'تعطيل (يبقى السجل)';

  @override
  String get cancel => 'إلغاء';

  @override
  String get confirm => 'موافق';

  @override
  String get done => 'تم';

  @override
  String get next => 'التالي';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get exportTitle => 'تصدير البيانات';

  @override
  String get exportEntry => 'تصدير البيانات';

  @override
  String get exportEntrySub =>
      'نسخة JSON كاملة / CSV للدفاتر، دون اتصال بالكامل';

  @override
  String get exportAuditEntry => 'تدقيق التصدير';

  @override
  String get exportAuditEntrySub => 'سجل محلي للبيانات المغادرة لهذا الجهاز';

  @override
  String get exportStepRange => '1. النطاق';

  @override
  String get exportDomainLedger => 'الدفاتر';

  @override
  String get exportDomainLedgerSub =>
      'الدفاتر والفئات وجميع المعاملات (بما فيها التحويلات/التسويات)';

  @override
  String get exportDomainItems => 'الأشياء';

  @override
  String get exportDomainItemsSub => 'الأشياء والأحداث وفئات الأشياء';

  @override
  String get exportDomainAccounts => 'الحسابات';

  @override
  String get exportDomainSchedule => 'المواعيد';

  @override
  String get exportDomainHealth => 'الصحة';

  @override
  String get exportDomainVault => 'الخزنة';

  @override
  String get exportDomainVaultSub =>
      'بيانات الدخول حساسة: تُصدَّر نصًا صريحًا، فاحفظ الملف بأمان';

  @override
  String get exportDomainChecklists => 'القوائم';

  @override
  String get exportDomainPlaceFavs => 'الأماكن المفضلة';

  @override
  String get exportDomainNotes => 'ملاحظات سريعة';

  @override
  String get exportDomainAlbum => 'الألبوم';

  @override
  String get exportPackModeTitle => 'محتوى الحزمة';

  @override
  String get exportPackModeFull => 'الحزمة الكاملة (موصى بها)';

  @override
  String get exportPackModeFullSub =>
      'البيانات + ملفات الصور/المرفقات، مع تقرير مقروء دون اتصال داخل الـzip';

  @override
  String get exportPackModeDataOnly => 'البيانات فقط';

  @override
  String get exportPackModeDataOnlySub => 'الصفوف فقط، دون صور/مرفقات (أصغر)';

  @override
  String get exportVaultConfirmTitle => 'تصدير الخزنة؟';

  @override
  String get exportVaultConfirmBody =>
      'بيانات الدخول في التصدير نصًا صريحًا — من يملك الملف يقرؤها. هل تُدرج؟';

  @override
  String get exportXlsxDomainNote =>
      'يدعم Excel الدفاتر والأشياء فقط؛ ستُتجاهل النطاقات الأخرى';

  @override
  String get exportXlsxNoDomain =>
      'يدعم Excel الدفاتر والأشياء فقط — اختر واحدًا على الأقل';

  @override
  String get exportTimeRange => 'النطاق الزمني';

  @override
  String get exportAllTime => 'كل الفترات';

  @override
  String get exportCustomRange => 'نطاق مخصص';

  @override
  String get exportRangeLedgerOnly =>
      'ينطبق مرشح الوقت على معاملات الدفاتر فقط';

  @override
  String get exportRangeRequired => 'اختر نطاقًا زمنيًا أولًا';

  @override
  String get exportFrom => 'من تاريخ';

  @override
  String get exportTo => 'إلى تاريخ';

  @override
  String get exportStepFormat => '2. الصيغة';

  @override
  String get exportFormatJson => 'حزمة بيانات (zip نسخة كاملة)';

  @override
  String get exportFormatJsonSub =>
      'البيانات + الصور/المرفقات وتقرير مقروء؛ قابلة للاستعادة كاملة عبر الاستيراد';

  @override
  String get exportFormatCsv => 'CSV (دفاتر متنقلة)';

  @override
  String get exportFormatCsvSub =>
      'صفوف الإيراد/المصروف، يقرؤها مستورد الفواتير';

  @override
  String get exportCsvLedgerOnly =>
      'يصدّر CSV الدفاتر فقط (التحويلات/التسويات كصفوف غير محسوبة)';

  @override
  String get exportFormatXlsx => 'Excel كامل (.xlsx)';

  @override
  String get exportFormatXlsxSub =>
      'ملف واحد بأوراق متعددة: دفاتر/كتب/فئات/حسابات/أشياء — مقروء وقابل لإعادة الاستيراد';

  @override
  String get exportXlsxRangeNote =>
      'ينطبق النطاق الزمني على ورقة الدفاتر فقط؛ بقية الأوراق كاملة دائمًا.';

  @override
  String exportRangePrecisionNote(Object tz) {
    return 'بدقة الثواني، ويُفسَّر وفق توقيتك المحلي ($tz)';
  }

  @override
  String get exportDeleteOne => 'حذف هذا السجل';

  @override
  String get backupFileLabel => 'نسخة Abscondix الاحتياطية (json/xlsx)';

  @override
  String get importBackupTab => 'استيراد نسخة Abscondix';

  @override
  String get importExternalTab => 'استيراد فواتير خارجية';

  @override
  String get importZipTitle => 'حزمة بيانات Abscondix (zip)';

  @override
  String get importZipModeFull => 'الحزمة الكاملة';

  @override
  String get importZipModeDataOnly => 'البيانات فقط';

  @override
  String importZipDomainsN(int n) {
    return '$n نطاقات';
  }

  @override
  String importZipFilesN(int n) {
    return '$n مرفقات';
  }

  @override
  String get importZipAllNote =>
      'يستعيد جميع النطاقات في الحزمة (منطق الدمج: إدراج أو تحديث فقط، ولا حذف للبيانات المحلية أبدًا).';

  @override
  String get pickBackupFile => 'اختر ملف النسخة (.zip / .json / .xlsx)';

  @override
  String get pickBackupHint =>
      'حزمة البيانات (zip) / JSON / Excel من «إدارة → تصدير البيانات». اختر الملف أولًا ثم ما يُستعاد.';

  @override
  String get importPickDomains => 'اختر ما تستورده';

  @override
  String get domainLedgerSubJ =>
      'دفاتر وفئات وجميع المعاملات (بما فيها التحويلات/التسويات)';

  @override
  String get domainLedgerSubX =>
      'دفاتر وفئات + ورقة حسابات (تمر المعاملات بالمعاينة)';

  @override
  String get importApply => 'بدء الاستعادة';

  @override
  String get importBackupNote =>
      'منطق الدمج: الصفوف المتطابقة تُحلّ بالأحدث updated_at؛ لا يُحذف أي شيء قائم.';

  @override
  String get externalOnlyLedger =>
      'المصادر الخارجية تدعم فواتير الدفاتر فقط (للأشياء/الحسابات استخدم نسخة Abscondix)';

  @override
  String get xlsxLedgerSheetBad => 'ورقة الدفاتر غير مقروءة (ترويسة ناقصة)';

  @override
  String xlsxMergedSummary(Object merged, Object skipped) {
    return 'دُمجت الأشياء/الحسابات/الدفاتر/الفئات: $merged كُتب، $skipped بقي كما هو';
  }

  @override
  String get fbTitle => 'الإبلاغ عن خطأ / ملاحظات';

  @override
  String get helpDocs => 'الوثائق';

  @override
  String get apkDlTitle => 'تنزيل APK';

  @override
  String get apkDlQrHint => 'امسح بجهاز آخر للتنزيل';

  @override
  String get helpCheckUpdate => 'تحديث / تحميل APK';

  @override
  String get helpFeedback => 'الإبلاغ عن خطأ / ملاحظات';

  @override
  String get helpAbout => 'حول';

  @override
  String get helpPrivacy => 'سياسة الخصوصية';

  @override
  String get termsTitle => 'شروط الخدمة';

  @override
  String get termsSec1Title => '1. طبيعة الخدمة';

  @override
  String get termsSec1Body =>
      'يوفر Abscondix أدوات تسجيل شخصية وعائلية للحسابات والممتلكات والصحة وغيرها. تبقى بياناتك على جهازك افتراضيًا؛ وعند تمكين المزامنة تُرفع إلى الخادم المتصل به بصيغة مشفرة من الطرف إلى الطرف لا يمكن للخادم فك تشفيرها.';

  @override
  String get termsSec2Title => '2. الحساب والأمان';

  @override
  String get termsSec2Body =>
      'تُسجل الحسابات بالبريد الإلكتروني. عبارة المرور الرئيسية هي المفتاح الوحيد لبياناتك: لا تغادر الجهاز أبدًا ولا يمكننا استرجاعها. إذا فقدتها دون رمز استرداد قابل للاستخدام، فلن يمكن استرجاع بياناتك المشفرة — هذه نتيجة تصميم التشفير من الطرف إلى الطرف. احفظ عبارة المرور ورموز الاسترداد بأمان.';

  @override
  String get termsSec3Title => '3. سلوكك';

  @override
  String get termsSec3Body =>
      'تتعهد باستخدام الخدمة بشكل قانوني وعدم تخزين أو نشر معلومات غير مشروعة. أنت مسؤول عن المحتوى الذي تخزنه وشرعيته؛ التطبيق أداة تسجيل.';

  @override
  String get termsSec4Title => '4. الملكية الفكرية';

  @override
  String get termsSec4Body =>
      'البرمجيات والحقوق المرتبطة بها ملك للمطور. الأجزاء مفتوحة المصدر تتبع تراخيصها. المحتوى الذي تخزنه ملك لك؛ لا نطالب بأي حقوق عليه.';

  @override
  String get termsSec5Title => '5. البيانات والنسخ الاحتياطي';

  @override
  String get termsSec5Body =>
      'بياناتك ملك لك ويمكن تصديرها من التطبيق في أي وقت. نوصي بالنسخ الاحتياطي المنتظم. في الحدود التي يسمح بها القانون، لا نتحمل مسؤولية فقدان البيانات بسبب فقدان الجهاز أو أعطال النظام أو فقدان عبارة المرور.';

  @override
  String get termsSec6Title => '6. إخلاء المسؤولية';

  @override
  String get termsSec6Body =>
      'تُقدم الخدمة «كما هي». سجلات وتذكيرات قسم الصحة لتنظيم المعلومات فقط ولا تشكل نصيحة أو تشخيصًا طبيًا — استشر الأطباء للقرارات الصحية. في أقصى الحدود التي يسمح بها القانون، لا نتحمل مسؤولية الأضرار غير المباشرة.';

  @override
  String get termsSec7Title => '7. تغييرات الخدمة وإنهاؤها';

  @override
  String get termsSec7Body =>
      'قد تتغير الخدمة أو تنتهي مع تطور المنتج. في حالة إنهاء خدمة الاستضافة، سنخطرك مسبقًا ونوفر طريقًا للتصدير؛ ويمكنك أيضًا الانتقال إلى خادمك الخاص في أي وقت.';

  @override
  String get termsSec8Title => '8. القانون المطبق والتواصل';

  @override
  String get termsSec8Body =>
      ' تخضع هذه الشروط للقانون المطبق. لأي استفسار حول الشروط أو الخدمة، راسلنا على support@abscondix.com.';

  @override
  String get helpLicenses => 'تراخيص المصادر المفتوحة';

  @override
  String get helpChecking => 'جارٍ التحقق من التحديثات…';

  @override
  String get iosUpdateHint =>
      'التحديث داخل التطبيق غير متاح على iOS بعد. في مرحلة التطوير أعد التثبيت من الماك. وبعد النشر في App Store تصل التحديثات عبر المتجر.';

  @override
  String get iosUpdateGoStore => 'افتح في App Store';

  @override
  String get updStart => 'بدء التنزيل';

  @override
  String get updBrowserDownload => 'التنزيل في المتصفح';

  @override
  String get updLater => 'لاحقًا';

  @override
  String get updCancelDl => 'إلغاء';

  @override
  String get updDownloading => 'يجري التنزيل';

  @override
  String get updVerifying => 'يجري التحقق… (SHA256)';

  @override
  String get updReady => 'اكتمل التنزيل وتم التحقق، جاهز للتثبيت';

  @override
  String get updInstall => 'تثبيت';

  @override
  String get updNeedGrant =>
      'اسمح أولًا بالتثبيت من هذا التطبيق (إعدادات النظام، مرة واحدة)، ثم عد وانقر «تثبيت»';

  @override
  String get updGoSettings => 'فتح الإعدادات';

  @override
  String get updVerifyFail =>
      'فشلت بصمة الحزمة (عدم تطابق SHA256)؛ حُذف الملف، حاول لاحقًا';

  @override
  String get updNoSha => 'لم يوفر الخادم بصمة الحزمة (SHA256)؛ رُفض التثبيت';

  @override
  String updDownloadFail(Object reason) {
    return 'فشل التنزيل: $reason';
  }

  @override
  String get updWebHint => 'فتحنا متصفحك للتنزيل؛ ثبّته يدويًا بعد ذلك';

  @override
  String helpUpdateAvailable(Object version) {
    return 'الإصدار $version الجديد متاح';
  }

  @override
  String helpUpdateUpToDate(Object version) {
    return 'أنت على أحدث إصدار ($version)';
  }

  @override
  String get helpUpdateNotes => 'ملاحظات الإصدار';

  @override
  String get helpUpdateNoInfo =>
      'لا يمكن التحقق من التحديثات الآن، حاول لاحقًا';

  @override
  String get helpUpdateNoServer => 'الخادم غير مضبوط (أولًا إدارة → الحساب)';

  @override
  String helpUpdateFetchFail(Object base) {
    return 'تعذر جلب معلومات الإصدار من $base، حاول لاحقًا';
  }

  @override
  String helpCurrentVersion(Object version) {
    return 'الإصدار الحالي: $version';
  }

  @override
  String helpLatestVersion(Object version) {
    return 'أحدث إصدار: $version (المثبت)';
  }

  @override
  String helpApkVersion(Object version) {
    return 'إصدار المثبت: $version';
  }

  @override
  String get helpLocalNewer =>
      'الإصدار الحالي أحدث من المثبت (بناء محلي أو تجريبي — لا حاجة للتنزيل)';

  @override
  String get aboutTitle => 'حول';

  @override
  String get aboutAppName => 'Abscondix';

  @override
  String get aboutVersion => 'الإصدار';

  @override
  String get aboutBuild => 'الإصدار البرمجي';

  @override
  String get aboutServer => 'الخادم';

  @override
  String get aboutE2ee => 'التشفير من الطرف إلى الطرف';

  @override
  String get aboutE2eeOn => 'مفعّل';

  @override
  String get aboutE2eeOff => 'غير مفعّل';

  @override
  String get helpDocIntroTitle => 'البدء السريع';

  @override
  String get helpDocIntroBody =>
      'جاهز للاستخدام فورًا؛ تُحفظ البيانات افتراضيًا على هذا الجهاز فقط. التبويبات: الدفاتر / الأشياء / الصحة / المواعيد / إدارة. زر «＋» أسفل اليمين يسجل معاملة؛ وشاراته تضيف أشياء وسجلات صحة ومواعيد.';

  @override
  String get helpDocLedgerTitle => 'الدفاتر';

  @override
  String get helpDocLedgerBody =>
      'دفاتر متعددة وفئات من مستويين وإيراد/مصروف/تحويل/افتتاحي/تسوية. استيراد CSV من أليباو/وي تشات/تشيانجي/سويشوجي/جي دي؛ ومسح الإيصالات بـOCR. المبالغ بدقة السنت والسجل للإضافة فقط.';

  @override
  String get helpDocItemsTitle => 'الأشياء';

  @override
  String get helpDocItemsBody =>
      'تتبّع الأشياء المادية والرقمية: شجرة الفئات وقاموس الأماكن وتذكيرات الضمان والتأمين وكشف الاشتراكات؛ تُزامن الصور مشفرة من الطرف إلى الطرف.';

  @override
  String get helpDocHealthTitle => 'السجلات الصحية';

  @override
  String get helpDocHealthBody =>
      'زيارات وفحوصات وأدوية ومؤشرات؛ صور الهويات وربط مواعيد المتابعة. الموافقة مطلوبة عند أول استخدام.';

  @override
  String get helpDocScheduleTitle => 'المواعيد والتذكيرات';

  @override
  String get helpDocScheduleBody =>
      'عرض قائمة (متأخر/اليوم/القادم/منجز)، وقواعد التكرار، وتسجيل الإنجاز، وإشعارات فورية (الصوت اختياري).';

  @override
  String get helpDocVaultTitle => 'الخزنة';

  @override
  String get helpDocVaultBody =>
      'احفظ كلمات المرور والهويات ورموز TOTP والبطاقات ومفاتيح SSH؛ يُحسب TOTP على الجهاز ولا تخرج الأسرار منه أبدًا.';

  @override
  String get helpDocAccountsTitle => 'الحسابات والعملات';

  @override
  String get helpDocAccountsBody =>
      'أدِر الحسابات والعملات: التحويلات ولقطات الرصيد وتحويل العملات؛ تُخزن المبالغ بأصغر وحدة نقدية.';

  @override
  String get helpDocSyncTitle => 'المزامنة والتشفير من الطرف إلى الطرف';

  @override
  String get helpDocSyncBody =>
      'يعمل دون اتصال افتراضيًا. مع تفعيل E2EE يبقى كل ما يُرفع للخادم مشفرًا (الخادم لا يرى نصًا صريحًا أبدًا). احفظ عبارة المرور الرئيسية ورمز الاسترداد من 12 كلمة؛ الرمز يعيد تعيين العبارة المفقودة.';

  @override
  String get helpDocFamilyTitle => 'المشاركة العائلية وسيادة البيانات';

  @override
  String get helpDocFamilyBody =>
      'أنشئ مجموعة عائلية وشارك الدفاتر والأشياء والمواعيد والصور بنطاق كامل/فئة/عنصر مفرد. التصدير والاستيراد والسلة والتدقيق في «إدارة → البيانات».';

  @override
  String get helpPrivIntroTitle => 'المبادئ';

  @override
  String get helpPrivIntroBody =>
      'يتبع Abscondix تقليل البيانات والخصوصية أولًا: لا نجمع ما لا يلزم، ونعالج على الجهاز متى أمكن.';

  @override
  String get helpPrivCollectTitle => 'ما نجمعه';

  @override
  String get helpPrivCollectBody =>
      'فقط عند التسجيل وتفعيل المزامنة يُرفع نص مشفر من الطرف إلى الطرف إلى الخادم الرسمي؛ ولا يستطيع الخادم فك تشفيره. لا يحوي التطبيق أدوات تحليل أو إعلانات من طرف ثالث.';

  @override
  String get helpPrivLocalTitle => 'البيانات المحلية';

  @override
  String get helpPrivLocalBody =>
      'تُحفظ البيانات في قاعدة محلية، مشفرة عند تفعيل تشفير القاعدة كاملًا. يمكنك تصديرها أو مسحها متى شئت من «البيانات».';

  @override
  String get helpPrivCloudTitle => 'السحابة والحساب';

  @override
  String get helpPrivCloudBody =>
      'رمز الحساب وعبارة المرور يعرّفان الحساب ويفكّان تشفير البيانات؛ عبارة المرور لا تغادر الجهاز أبدًا (تُشتق المفاتيح محليًا). الملاحظات (نص+لقطات) تُرسل لمدير الخادم فقط عند إرسالك لها — دون بريد طرف ثالث. رسائل الملاحظات تصل إلى صندوق الدعم فقط عندما ترسلها بنفسك — ولا تمر عبر خادم المزامنة.';

  @override
  String get helpPrivThirdTitle => 'الأطراف والمشاركة';

  @override
  String get helpPrivThirdBody =>
      'لا نبيع بياناتك ولا نشاركها مع أطراف ثالثة أبدًا؛ المشاركة العائلية مرئية فقط لأعضاء المجموعة التي انضممت إليها.';

  @override
  String get helpPrivOcrTitle => 'ملاحظات جودة التعرف';

  @override
  String get helpPrivOcrBody =>
      'يتم التعرف على الصور على جهازك؛ ولا يُرفع المحتوى المُتعرف عليه تلقائيًا أبدًا. إذا أرسلت بنفسك رسالة ملاحظات عبر «غير دقيق؟ ساعدنا في التحسين»، فسيُقرأ محتواها (بما في ذلك صور المستندات المرفقة) فقط لتحسين خوارزمية التعرف. يمكنك مراجعة المرفقات أو حذفها قبل الإرسال.';

  @override
  String get helpPrivRightsTitle => 'حقوقك';

  @override
  String get helpPrivRightsBody =>
      'يمكنك في أي وقت تصدير بياناتك أو تعديلها أو حذفها، أو حذف حسابك (تُمسح بيانات الخادم أيضًا).';

  @override
  String get helpPrivContactTitle => 'تواصل معنا';

  @override
  String get helpPrivContactBody =>
      'لأسئلة الخصوصية، تواصل عبر مدخل «الملاحظات».';

  @override
  String get exportRun => 'تصدير';

  @override
  String get exportReadyHint => 'اضغط «تصدير» لإنشاء ملف محلي';

  @override
  String get exportDone => 'اكتمل التصدير';

  @override
  String get exportFileName => 'الملف';

  @override
  String get exportFileSize => 'الحجم';

  @override
  String get exportRowCount => 'الصفوف';

  @override
  String get exportSavedTo => 'حُفظ في';

  @override
  String get exportJsonNote =>
      'حزمة البيانات نسخة كاملة: جميع الحقول والسجلات المحذوفة منطقيًا، يمكن عرضها بعد فك الضغط واستعادتها في أي وقت عبر الاستيراد.';

  @override
  String get exportCsvNote =>
      'الـCSV للمشاركة: فقط صفوف الإيراد/المصروف قابلة لإعادة الاستيراد؛ صفوف التحويل/التسوية للاطلاع فقط. للنسخة الكاملة استخدم JSON.';

  @override
  String get exportAuditNote =>
      'سُجل هذا التصدير في سجل التدقيق المحلي (إدارة → تدقيق التصدير).';

  @override
  String get exportAuditTitle => 'تدقيق التصدير';

  @override
  String get exportAuditEmpty => 'لا سجلات لتدفق البيانات بعد';

  @override
  String get exportClearAudit => 'مسح جميع السجلات';

  @override
  String get exportClearConfirm => 'مسح جميع سجلات تدقيق التصدير؟';

  @override
  String get e2eeOn => 'مُفعّل';

  @override
  String get e2eeEnableBtn => 'تعيين عبارة المرور الرئيسية وتفعيل التشفير';

  @override
  String get e2eeChangePassBtn => 'تغيير عبارة المرور';

  @override
  String get accRecoveryEntry => 'رمز الاسترداد';

  @override
  String get accNewDeviceLogin => 'تسجيل الدخول على جهاز جديد';

  @override
  String get accRecoveryStatus => 'رمز الاسترداد';

  @override
  String get accRecoveryOn => 'مُنشأ';

  @override
  String get accRecoveryOnHint => 'مُنشأ — لا يمكن عرضه؛ انقر لإعادة الإنشاء';

  @override
  String get accRecoveryCannotView =>
      'يُعرض رمز الاسترداد مرة واحدة فقط عند إنشائه. يخزن الخادم الظرف المشفر فقط، لذا لا يمكن لأي جهاز — بمن فيه منشئه — إظهار الكلمات مجددًا.';

  @override
  String get accRecoveryOff => 'غير مُنشأ';

  @override
  String get accRecoveryOffHint =>
      'لا رمز استرداد بعد. عبادة المرور المفقودة لا تسترد بدون رمز — أنشئه الآن.';

  @override
  String get accRecoveryGenerate => 'إنشاء رمز الاسترداد';

  @override
  String get accRecoveryRegenerate => 'إعادة إنشاء رمز الاسترداد';

  @override
  String get accRecoveryRegenConfirm =>
      'إعادة الإنشاء تبطل الرمز القديم فورًا. المتابعة؟';

  @override
  String get accRecoveryTitle => 'رمز الاسترداد (دوّنه)';

  @override
  String get accRecoveryHint =>
      'يُعرض الرمز مرة واحدة فقط. دوّنه واحفظه في مكان آمن؛ يسترد بياناتك عند فقدان عبارة المرور.';

  @override
  String get accRecoveryCopy => 'نسخ';

  @override
  String get accRecoveryCopied => 'نُسخ';

  @override
  String get accRecoveryDone => 'دوّنته';

  @override
  String get accRecoveryVerify => 'تحقق من النقل';

  @override
  String get accRecoveryVerifyTitle => 'تحقق من رمز الاسترداد';

  @override
  String get accRecoveryVerifyHint =>
      'أعد إدخال الكلمات الـ12 بالترتيب؛ اختياري، فقط لتأكيد نقلك.';

  @override
  String get accRecoveryVerifyOk => 'تم التحقق من الرمز';

  @override
  String get accRecoveryVerifyFail => 'الرمز غير مطابق — تحقق وأعد المحاولة';

  @override
  String get accRecoveryUse => 'الاسترداد بالرمز';

  @override
  String get accRecoveryUseHint =>
      'أدخل الكلمات الـ12 ثم عيّن عبارة مرور رئيسية جديدة.';

  @override
  String get accRecoveryCodeLabel => 'رمز الاسترداد (12 كلمة)';

  @override
  String get accRecoveryNewPass => 'عبارة مرور رئيسية جديدة (8 أحرف على الأقل)';

  @override
  String get accRecoveryNewPassConfirm => 'تأكيد العبارة الجديدة';

  @override
  String get accRecoveryPassMismatch => 'العبارتان غير متطابقتين';

  @override
  String get accRecoveryRestored => 'تم الاسترداد — عُيّنت عبارة مرور جديدة';

  @override
  String get accRecoveryNeedPass =>
      'أدخل عبارة المرور الحالية لإنشاء رمز استرداد';

  @override
  String get accRecoveryUploadWarn =>
      'لم يُرفع الرمز إلى الخادم؛ أعد المحاولة من الحساب.';

  @override
  String get e2eePassLabel => 'عبارة المرور الرئيسية (8 أحرف على الأقل)';

  @override
  String get e2eeNewPassLabel => 'عبارة مرور جديدة (8 أحرف على الأقل)';

  @override
  String get e2eeOldPassLabel => 'عبارة المرور الحالية';

  @override
  String get e2eePassConfirmLabel => 'أعد الكتابة للتأكيد';

  @override
  String get e2eeEnableDesc =>
      'بعد التفعيل يخزن الخادم النص المشفر وبيانات المزامنة الوصفية فقط (الأوقات/أعلام الحذف) — دون أي محتوى. يُنشأ عند التفعيل رمز استرداد من 12 كلمة؛ دونّه. يمكن إعادة تعيين العبارة المفقودة بهذا الرمز.';

  @override
  String get e2eePassChanged =>
      'غُيّرت عبارة المرور (البيانات لا تُعاد تشفيرها؛ يُعاد تغليف الظرف)';

  @override
  String get syncE2eeKeyMissing => 'مفتاح E2EE غير متاح — استعده أولًا';

  @override
  String get syncPlaintextDisabled =>
      'مزامنة النص الصريح معطلة: فعّل E2EE بالأسفل أولًا ثم زامن (ستُشفَّر البيانات من الطرف إلى الطرف)';

  @override
  String get bkNeedKeyTitle => 'استعادة التشفير';

  @override
  String get bkNeedKeyBody =>
      'فك تشفير النسخة السحابية يتطلب مفتاح E2EE. أدخل عبارة المرور الرئيسية (تُستخدم على هذا الجهاز فقط ولا تُرسل أبدًا).';

  @override
  String get manageGroupLedger => 'الدفاتر';

  @override
  String get dataImportTitle => 'استيراد';

  @override
  String get dataImportTile => 'استيراد بيانات';

  @override
  String get dataImportSub =>
      'قاعدة بيانات Abscondix (JSON/ZIP/XLSX) — استعادة النسخ الاحتياطي والترحيل';

  @override
  String get dataExportTitle => 'تصدير';

  @override
  String get accQuotaManage => 'الخطة والحصة';

  @override
  String get accStatusServer => 'الخادم';

  @override
  String get accStatusUser => 'المستخدم';

  @override
  String get accStatusSync => 'المزامنة';

  @override
  String get accStatusE2ee => 'التشفير';

  @override
  String get accE2eeMismatch => 'لا يمكن فك تشفير بعض البيانات المشفرة';

  @override
  String accE2eeMismatchHint(Object n) {
    return '$n صفًا على الخادم لا يمكن فك تشفيره بمفتاح هذا الجهاز. احتمالان: ① هذا الجهاز جديد، أو غيّرت عبارة المرور على جهاز آخر — انقر «الفتح بعبارة المرور» بالأسفل للإصلاح؛ ② صفوف قديمة شُفرت بعبارة سابقة — لا عبارة تفكها (بقية بياناتك سليمة)؛ انقر «تجاهل الصفوف القديمة» للإخفاء.';
  }

  @override
  String get accE2eeRecoverBtn => 'فتح القفل بكلمة المرور';

  @override
  String get accE2eeRecoverTitle => 'أدخل كلمة المرور الرئيسية';

  @override
  String get accE2eeRecoverHint =>
      'أدخل عبارة المرور الرئيسية لهذا الحساب (المعينة عند أول تفعيل للتشفير). سيعيد هذا الجهاز توليد مفتاح الفك؛ إن لم يصلح المفتاح المحلي، يُستخدم ظرف المفاتيح المخزن على الخادم تلقائيًا.';

  @override
  String get accE2eeRecoverDone => 'تم فتح القفل، جارٍ المزامنة…';

  @override
  String get accStatusTier => 'الخطة';

  @override
  String get accStatusUsage => 'الاستخدام الكلي';

  @override
  String get accStatusQuota => 'الحصة';

  @override
  String get entQuotaUnlimited => 'غير محدود';

  @override
  String entQuotaGb(Object gb) {
    return '$gb غيغابايت';
  }

  @override
  String get e2eeEnabledToast => 'فُعّل التشفير من الطرف إلى الطرف';

  @override
  String get entSection => 'العضوية والحصة';

  @override
  String get entTierFree => 'مجاني';

  @override
  String get entTierPro => 'Pro';

  @override
  String get entTierFounder => 'مؤسس';

  @override
  String entQuotaLabel(Object gb) {
    return 'سعة التخزين: $gb غيغابايت';
  }

  @override
  String get entRestore => 'استعادة الشراء';

  @override
  String get entReceiptLabel => 'إيصال ويب (تذكرة base64)';

  @override
  String get entRestored => 'استُعيد';

  @override
  String get entEditQuota => 'ضبط الحصة';

  @override
  String get entEditQuotaHint =>
      'عيّن سقف سعة التخزين بنفسك (غيغابايت صحيحة؛ وفراغ للإلغاء). السجلات المشفرة والصور والنسخ تحتسب معًا.';

  @override
  String get entQuotaGbLabel => 'الحصة (غيغابايت)';

  @override
  String get entQuotaReset => 'استعادة الافتراضي';

  @override
  String get entPrivacyPromise =>
      'التصدير والتشفير والحذف مجانية أبدًا — جوهر الخصوصية لا يُباع أبدًا.';

  @override
  String get bkSection => 'نسخ احتياطي سحابي (تشفير شامل)';

  @override
  String get bkAuto => 'نسخ احتياطي تلقائي (يومي)';

  @override
  String get bkNever => 'لم يتم النسخ الاحتياطي';

  @override
  String bkLast(Object time) {
    return 'آخر نسخة: $time';
  }

  @override
  String get bkBackupNow => 'نسخ احتياطي الآن';

  @override
  String get bkRestore => 'استعادة من نسخة…';

  @override
  String get bkPrivacyNote =>
      'تُرفع النسخ الاحتياطية مشفرة من الطرف إلى الطرف؛ الخادم يرى النص المشفر فقط. الاستعادة لا تحدها الحصة أبدًا.';

  @override
  String bkDone(Object kb, Object pruned) {
    return 'تمت النسخة: $kb ك.ب (أُزيلت $pruned نسخة قديمة)';
  }

  @override
  String get bkQuotaTitle => 'سعة التخزين ممتلئة';

  @override
  String bkQuotaBody(Object quota, Object used) {
    return 'الحصة $quota غيغابايت، المستخدم $used غيغابايت (السجلات/الصور/النسخ مجتمعة). ارقِ خطتك أو اضبط سقفك في العضوية.';
  }

  @override
  String get bkQuotaGoEnt => 'الانتقال إلى العضوية';

  @override
  String get bkNoVersions => 'لا توجد إصدارات على الخادم بعد';

  @override
  String get bkPickVersion => 'اختر نسخة للاستعادة';

  @override
  String get bkRestoreConfirmTitle => 'استعادة النسخة الاحتياطية؟';

  @override
  String get bkRestoreConfirmBody =>
      'يُدمج محتوى النسخة في القاعدة المحلية (لا حذف لأي شيء؛ الصفوف المتطابقة تُحلّ بالأحدث updated_at).';

  @override
  String bkRestored(Object n) {
    return 'تمت الاستعادة: أُدرج/حُدّث $n صفًا';
  }

  @override
  String get pvSection => 'دفاع الخصوصية';

  @override
  String get pvBreachTitle => 'فحص تسريب البريد (HIBP)';

  @override
  String get pvBreachDesc =>
      'فحوص التسريب تذهب مباشرة إلى haveibeenpwned.com ‏(BYOK: مفتاحك الخاص) — خادم Abscondix لا يراها أبدًا. تشغيل يدوي فقط، بلا استقصاء خلفي.';

  @override
  String get pvKeyOn => 'المفتاح مضبوط (الاستعلامات تذهب مباشرة إلى HIBP)';

  @override
  String get pvKeyOff => 'لا مفتاح HIBP — فحص التسريب غير متاح';

  @override
  String get pvKeyLabel => 'مفتاح HIBP API';

  @override
  String get pvKeySave => 'حفظ';

  @override
  String get pvKeyClear => 'مسح';

  @override
  String get pvKeyHint =>
      'احصل على مفتاح من haveibeenpwned.com/API/Key ‏(اشتراك من 3.95 دولار/شهر)؛ يُخزن فقط في التخزين الآمن لهذا الجهاز، والطلبات تذهب من هنا مباشرة إلى HIBP.';

  @override
  String get pvNoKey =>
      'لا مفتاح HIBP مضبوطًا — أدخل مفتاحك أعلاه أولًا (راجع الدليل)';

  @override
  String get pvBreachMissingNoKey =>
      'الدرجة تستثني بعد التسريبات (لا مفتاح HIBP) — اضبط واحدًا وافحص لتضمينه.';

  @override
  String get pvNotChecked => 'غير مفحوص — انقر الصف';

  @override
  String pvBreachCount(Object n) {
    return 'وُجد في $n تسريبات بيانات';
  }

  @override
  String get pvAddEmailLabel => 'إضافة بريد';

  @override
  String get pvAdd => 'إضافة';

  @override
  String get pvCheckAll => 'فحص كل البريد';

  @override
  String pvCheckFailed(Object msg) {
    return 'فشل الفحص: $msg';
  }

  @override
  String get pvQuizTitle => 'التقييم الذاتي';

  @override
  String get pvQAuthCount => 'تفويضات طرف ثالث نشطة (تطبيقات/مواقع/أجهزة)';

  @override
  String get pvQDeviceLevel => 'عادة فحص أذونات الجهاز';

  @override
  String get pvDevLevel0 => 'لا أفحص أبدًا';

  @override
  String get pvDevLevel1 => 'أحيانًا';

  @override
  String get pvDevLevel2 => 'عند وجود مشاكل فقط';

  @override
  String get pvDevLevel3 => 'أفحص الأذونات بانتظام';

  @override
  String get pvQEmail2fa => 'البريد الأساسي لديه 2FA';

  @override
  String get pvQPasswordManager => 'استخدام مدير كلمات مرور';

  @override
  String get pvQAutolock => 'القفل التلقائي مفعّل على الأجهزة';

  @override
  String get pvQBackupHabit => 'عادة نسخ احتياطي منتظمة';

  @override
  String get pvQPublicWifi => 'الحذر في العمليات الحساسة على Wi-Fi عام';

  @override
  String get pvQBonus => 'امتلاك نسخة من البيانات خارج التطبيق (+5)';

  @override
  String get pvCompute => 'احسب درجة الخصوصية';

  @override
  String get pvGradeExcellent => 'ممتاز';

  @override
  String get pvGradeGood => 'جيد';

  @override
  String get pvGradePass => 'مقبول';

  @override
  String get pvGradeRisk => 'في خطر';

  @override
  String pvCompare(Object last, Object now) {
    return 'قبل $last → الآن $now';
  }

  @override
  String pvMissing(Object dims) {
    return 'غير مقاس: $dims (بقية الأبعاد منسقة)';
  }

  @override
  String get pvDimBreach => 'التسريبات';

  @override
  String get pvDimAuth => 'التفويضات';

  @override
  String get pvDimDevice => 'الجهاز';

  @override
  String get pvDimBehavior => 'السلوك';

  @override
  String get pvRBreaches => 'البريد يظهر في مجموعات التسريب';

  @override
  String get pvRHighRisk => 'تسريبات منصات عالية الخطورة';

  @override
  String get pvRAuth => 'تفويضات نشطة أكثر من اللازم';

  @override
  String get pvRDevice => 'فحوص أذونات قليلة';

  @override
  String get pvShareHint => 'التقط وشارك درجة خصوصيتك';

  @override
  String get importBill => 'استيراد فواتير (CSV أليباي/وي تشات)';

  @override
  String get language => 'اللغة';

  @override
  String get layoutLockedItem => 'إلزامي';

  @override
  String get bellPreview => 'معاينة';

  @override
  String get signOutTitle => 'تسجيل الخروج';

  @override
  String get signOutConfirm =>
      'عند الخروج يُتحقق أولًا من المزامنة مع الخادم: إن كانت مكتملة تُحذف جميع البيانات المحلية (تبقى نسخة الخادم)؛ وإلا يمكنك القفل أو الخروج (بفقدان غير المتزامن).';

  @override
  String get signOutSyncChecking => 'يجري التأكد من حالة المزامنة مع الخادم…';

  @override
  String get signOutWipeConfirm =>
      'بياناتك متزامنة. الخروج سيحذف جميع البيانات المحلية على هذا الجهاز (تبقى نسخة الخادم). لاستخدامه مجددًا سجّل الدخول وزامن. الخروج؟';

  @override
  String get signOutUnsyncedBody =>
      'بعض البيانات غير متزامنة (فشل مزامنة أو صور لم تكتمل). الخروج الآن يفقدها نهائيًا. يمكنك القفل والخروج بعد المزامنة.';

  @override
  String get signOutNoServerBody =>
      'لا خادم مزامنة مضبوط؛ البيانات المحلية بلا نسخة سحابية. الخروج الآن يفقد جميع البيانات نهائيًا. يمكنك القفل وضبط المزامنة والخروج لاحقًا.';

  @override
  String get signOutLockBtn => 'القفل بدلًا (إبقاء البيانات)';

  @override
  String get signOutLockedToast =>
      'قُفل الجهاز؛ البيانات محفوظة. اخرج مجددًا بعد نجاح المزامنة القادمة';

  @override
  String get signOutExitAnywayBtn => 'الخروج رغم ذلك (فقدان غير المتزامن)';

  @override
  String get signOutLoseConfirm =>
      'ستُفقد البيانات غير المتزامنة نهائيًا ولا يمكن استعادتها. الخروج رغم ذلك؟';

  @override
  String get gateRecoverWithCode => 'الاسترداد برمز الاسترداد (نسيت العبارة)';

  @override
  String get accRecoveryVerifyFailRetryTitle => 'فشل التحقق';

  @override
  String get accRecoveryVerifyFailRetry =>
      'الرمز غير مطابق — ربما خطأ نقل. إظهاره مجددًا لتحقق آخر؟';

  @override
  String get accRecoveryVerifyReshow => 'إظهار مجددًا';

  @override
  String get screenshotAllowTitle => 'السماح بلقطات الشاشة';

  @override
  String get screenshotAllowSub =>
      'معطل افتراضيًا: أندرويد يحجب اللقطات/التسجيل؛ وiOS يخفي المحتوى أثناء التسجيل. عند التفعيل يمكن التقاط المحتوى (وتظل الخزنة تفرض الحماية أثناء ظهور النص الصريح).';

  @override
  String get accSwitchUseRecovery => 'نسيت العبارة؟ استرد برمز الاسترداد';

  @override
  String get accSwitchNeedUrlToken =>
      'مسار الاسترداد يحتاج أولًا عنوان الخادم ورمز الحساب';

  @override
  String get accSwitchRecovered => 'استُرد برمز الاسترداد؛ وعُيّنت عبارة جديدة';

  @override
  String get screenCaptureMask => 'رُصد تسجيل شاشة — المحتوى مخفي حتى يتوقف';

  @override
  String get wipeLocalTitle => 'إعادة ضبط المصنع';

  @override
  String get wipeLocalDone => 'أُعيد الجهاز لحالة التثبيت النظيف';

  @override
  String get wipeInProgress => 'يجري مسح البيانات المحلية، انتظر…';

  @override
  String wipeFailed(Object e) {
    return 'فشل المسح: $e\nأعد المحاولة (لا تبقى حالة جزئية)';
  }

  @override
  String wipeLocalFailed(Object err) {
    return 'فشلت إعادة الضبط: $err';
  }

  @override
  String get regPartialTitle => 'أُنشئ الحساب، والتشفير غير مفعّل';

  @override
  String regPartialBody(Object err) {
    return 'تسجيل غير مكتمل: $err\n\nأُنشئ حسابك (حُفظ الرمز)، لكن مفتاح التشفير غير مفعّل. اضغط «تعيين العبارة وتفعيل» في إدارة → الحساب للإكمال؛ لن يتاح رمز الترحيل قبل ذلك.';
  }

  @override
  String get cfgQrNeedE2ee =>
      'لا يتاح QR الترحيل قبل تفعيل التشفير — استخدم أولًا «تعيين العبارة وتفعيل»';

  @override
  String get layoutUseDefault => 'التخطيط الافتراضي';

  @override
  String get catTabExamKinds => 'أنواع الفحص';

  @override
  String get catTabMetricKinds => 'أنواع المؤشرات';

  @override
  String get kindListAdd => 'إضافة نوع';

  @override
  String get kindRemoveTitle => 'حذف النوع';

  @override
  String get kindDeleteAction => 'حذف';

  @override
  String get kindRemoveConfirm =>
      'الأنواع المحذوفة تختفي من القوائم؛ ويبقى السجل يعرضها. الحذف؟';

  @override
  String get kindListHint =>
      'قاموس الأنواع (متزامن): الأنواع المضافة تظهر في قائمة النموذج المناسب.';

  @override
  String kindIdSubtitle(Object id) {
    return 'المعرف $id (إعادة التسمية لا تؤثر على السجلات المحفوظة)';
  }

  @override
  String get kindNewNameLabel => 'الاسم الجديد';

  @override
  String get catTabLocations => 'الأماكن';

  @override
  String get locAddRoom => 'غرفة جديدة';

  @override
  String get locAddSpot => 'إضافة اقتراح مكان';

  @override
  String locAddSpotOf(Object room) {
    return 'إضافة مكان تحت «$room»';
  }

  @override
  String get locRemoveRoom => 'حذف الغرفة';

  @override
  String locRemoveRoomConfirm(Object room) {
    return 'حذف الغرفة «$room» يحذف أيضًا اقتراحات أماكنها (الأشياء المحفوظة لا تتأثر). الحذف؟';
  }

  @override
  String get locRemoveSpot => 'حذف اقتراح المكان';

  @override
  String locRemoveSpotConfirm(Object spot) {
    return 'حذف اقتراح المكان «$spot»؟ (الأشياء المحفوظة لا تتأثر)';
  }

  @override
  String get locDictHint =>
      'قاموس الأماكن (اقتراحات من مستويين): اقتراحات نماذج فقط؛ وحذف الإدخالات لا يؤثر أبدًا على الأشياء المحفوظة.';

  @override
  String get appLockedHint => 'مقفل — أدخل عبارة المرور الرئيسية للفتح';

  @override
  String get appUnlock => 'فتح';

  @override
  String get newCategoryInline => 'فئة جديدة';

  @override
  String get themeTitle => 'المظهر';

  @override
  String get themeAuto => 'حسب النظام';

  @override
  String get themeClassic => 'داكن كلاسيكي';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeInk => 'حبر';

  @override
  String get themeCeladon => 'سيلادون';

  @override
  String get bellSwitchTitle => 'جرس التذكير';

  @override
  String get bellSwitchSubtitle =>
      'يرن في وقت التذكير؛ انقر الإشعار أو افتح التطبيق للإيقاف (مسار صوت المنبه في النظام)';

  @override
  String get followSystem => 'اتباع النظام';

  @override
  String get notTranslated => 'غير مترجم بعد';

  @override
  String get sectionAccounts => 'الحسابات';

  @override
  String get accountNew => 'حساب جديد';

  @override
  String get accountEdit => 'تعديل الحساب';

  @override
  String get accountName => 'اسم الحساب';

  @override
  String get kindSavings => 'توفير';

  @override
  String get kindCredit => 'بطاقة ائتمان';

  @override
  String get kindVirtualWallet => 'محفظة رقمية';

  @override
  String get accountCurrency => 'العملة';

  @override
  String get accountInstitution => 'المؤسسة (اختياري)';

  @override
  String get initialBalance => 'الرصيد الافتتاحي (CNY، ويجوز أن يكون سالبًا)';

  @override
  String get targetBalance => 'الرصيد المستهدف (يُسجل الفرق كقيد تسوية)';

  @override
  String get accBalanceInvalid =>
      'رصيد غير صالح (يسمح بالسالب، حتى منزلتين عشريتين)';

  @override
  String get accountDeleteTitle => 'حذف الحساب';

  @override
  String accountDeleteConfirm(Object name) {
    return 'حذف «$name»؟\nتبقى معاملاته (يفرّغ حقل الحساب)؛ ويُحذف قيد الرصيد الافتتاحي أيضًا.';
  }

  @override
  String get toastAccountNameRequired => 'اسم الحساب مطلوب';

  @override
  String get setInitialBalance => 'الرصيد الافتتاحي';

  @override
  String get accountPicker => 'الحساب';

  @override
  String get uncategorizedFunds => 'غير مصنف';

  @override
  String get transferTab => 'تحويل';

  @override
  String transferFromAmount(Object symbol) {
    return 'المبلغ ($symbol)';
  }

  @override
  String get initialBalanceRow => 'الرصيد الافتتاحي';

  @override
  String get balanceAdjustRow => 'تسوية الرصيد';

  @override
  String balanceInline(Object amount) {
    return 'الرصيد $amount';
  }

  @override
  String transferToLine(Object name) {
    return 'تحويل إلى $name';
  }

  @override
  String get rateInvalid => 'سعر غير صالح (عدد موجب)';

  @override
  String transferRateLabel(Object from, Object to) {
    return 'السعر (1 $from = $to)';
  }

  @override
  String get transferRateHint => 'يُملأ بسعر اليوم إن توفر؛ وقابل للتعديل';

  @override
  String transferReceiveEstimate(Object symbol, Object amount) {
    return 'تستلم ≈ $symbol$amount';
  }

  @override
  String get transferFrom => 'من';

  @override
  String get transferTo => 'إلى';

  @override
  String get transferSameAccount => 'لا يمكن أن يكون «من» و«إلى» نفس الحساب';

  @override
  String transferDone(Object filename) {
    return 'أُنشئت الحزمة المشفرة: $filename';
  }

  @override
  String get emptyMonth => 'لا سجلات هذا الشهر. انقر + للإضافة';

  @override
  String get amountInvalid => 'مبلغ غير صالح (منزلتان عشريتان كحد أقصى)';

  @override
  String get pickCategoryFirst => 'اختر فئة أولًا';

  @override
  String get amountLabel => 'المبلغ (CNY)';

  @override
  String get noteOptional => 'ملاحظة (اختياري)';

  @override
  String get today => 'اليوم';

  @override
  String get save => 'حفظ';

  @override
  String yearLabel(Object year) {
    return '$year';
  }

  @override
  String get balance => 'الرصيد';

  @override
  String get ledgerSummaryIncome => 'الإيراد';

  @override
  String get ledgerSummaryExpense => 'المصروف';

  @override
  String ledgerHeroSub(Object month, Object book, Object count) {
    return '$month · $book · $count دفاتر';
  }

  @override
  String get ledgerDomainSettings => 'إعدادات الدفاتر';

  @override
  String get ledgerBookAll => 'الكل';

  @override
  String get ledgerDomainBooks => 'دفاتر · حسابات · فئات';

  @override
  String get ledgerDomainBooksSub => 'أدِر الدفاتر والحسابات والفئات';

  @override
  String itemsSegVault(Object n) {
    return 'الخزنة $n';
  }

  @override
  String get itemsDomainSettings => 'إعدادات الأشياء';

  @override
  String get itemsDomainCats => 'فئات الأشياء وأماكنها';

  @override
  String get itemsDomainCatsSub => 'أدِر فئات الأشياء وقاموس الأماكن';

  @override
  String get todayHeroTitle => 'اليوم';

  @override
  String todayHeroSub(Object date, Object n, Object m) {
    return '$date · $n مهمة · $m للمتابعة';
  }

  @override
  String todayDigestExpense(Object amount) {
    return 'أنفق هذا الشهر: $amount';
  }

  @override
  String todayTodoSummary(num n, num m) {
    return '$n مهمة اليوم ($m متأخرة)';
  }

  @override
  String get todayViewAll => 'عرض الكل (المواعيد)';

  @override
  String todayDigestRemind(Object n) {
    return '$n تذكيرات أشياء';
  }

  @override
  String get segChecklist => 'القوائم';

  @override
  String get segForget => 'الملاحظات';

  @override
  String get paletteSearchBtn => 'بحث';

  @override
  String get paletteRecordGroup => 'البيانات';

  @override
  String get paletteRecordSub => 'سجل';

  @override
  String get setGroupAccountData => 'الحساب والبيانات';

  @override
  String get setGroupMe => 'الحساب';

  @override
  String get setGroupMyData => 'البيانات';

  @override
  String get accDangerZone => 'منطقة الخطر';

  @override
  String get autoLockTitle => 'القفل التلقائي';

  @override
  String get autoLockEnable => 'القفل التلقائي';

  @override
  String get autoLockOnPause => 'القفل عند مغادرة التطبيق';

  @override
  String get autoLockOnSystemLock => 'القفل عند قفل الشاشة';

  @override
  String get autoLockIdleLabel =>
      'القفل عند الخمول (التطبيق بالمقدمة دون استخدام)';

  @override
  String get autoLockIdleNever => 'أبدًا';

  @override
  String autoLockIdleMinutes(String n) {
    return '$n دقيقة';
  }

  @override
  String get autoLockIdleCustom => 'مخصص';

  @override
  String get autoLockIdleMinUnit => 'دقيقة';

  @override
  String get bioUnlockTitle => 'الفتح السريع بالقياسات الحيوية';

  @override
  String get bioUnlockSub =>
      'استخدم البصمة/الوجه بدل عبارة المرور (يُحفظ مفتاح فتح فقط، وليس العبارة)';

  @override
  String get bioUnlockNoLockHint =>
      'لا يوجد قفل تلقائي مفعّل (لا يُقفل أبدًا)، لذا لا حاجة إلى فتح القفل السريع';

  @override
  String get bioUnlockEnableTitle => 'تفعيل الفتح بالقياسات الحيوية';

  @override
  String get categoryPickerTitle => 'اختر فئة';

  @override
  String get memberPicker => 'عضو';

  @override
  String get memberPickerNone => 'غير محدد';

  @override
  String get memberNameLabel => 'اسم العضو';

  @override
  String get bioUnlockEnableBody =>
      'أدخل عبارة المرور الرئيسية للتحقق — سيُحفظ في التخزين الآمن لهذا الجهاز مفتاح فتح فقط (وليس العبارة ذاتها)، يُستخدم للفتح السريع بعد التحقق الحيوي.';

  @override
  String get seedResetTitle => 'إعادة بناء البيانات المسبقة';

  @override
  String get seedResetSub =>
      'إعادة بناء الدفاتر/الفئات/الأعضاء المسبقة باللغة الحالية (بياناتك الخاصة لا تتأثر)';

  @override
  String get seedResetConfirm =>
      'ستُعاد المسبقات إلى أسماء اللغة الحالية (المسبقات المُعاد تسميتها وبياناتك تبقى). هل تريد المتابعة؟';

  @override
  String seedResetDone(Object n) {
    return 'أُعيد بناء $n صفًا مسبقًا';
  }

  @override
  String get bioUnlockAuthReason =>
      'تحقق بالقياسات الحيوية لتفعيل الفتح السريع';

  @override
  String get bioUnlockOn => 'فُعّل الفتح بالقياسات الحيوية';

  @override
  String get bioUnlockBtn => 'الفتح بالقياسات الحيوية';

  @override
  String get bioUnlockNotAvail => 'القياسات الحيوية غير متاحة على هذا الجهاز';

  @override
  String get itemsSegVaultPlain => 'الخزنة';

  @override
  String get setGroupSafety => 'الأمان';

  @override
  String get setGroupLook => 'التخصيص';

  @override
  String get setGroupAbout => 'مركز المساعدة';

  @override
  String get setGroupSecurity => 'الأمان والسلوك';

  @override
  String get setGroupSmart => 'ذكي';

  @override
  String get setGroupSub => 'الاشتراك';

  @override
  String get setFabPos => 'موضع زر الإضافة';

  @override
  String get setFabLeft => 'يسار';

  @override
  String get setFabLeftHint => 'نقل زر «إضافة» إلى أسفل اليسار (لليد اليسرى)';

  @override
  String get privacySectionName => 'الخصوصية';

  @override
  String get healthDomainCats => 'أنواع الصحة';

  @override
  String get itemStatusInPlace => 'في مكانه';

  @override
  String get itemStatusField => 'الحالة';

  @override
  String get itemStatusLentOut => 'معار';

  @override
  String get itemStatusTransferred => 'منقول';

  @override
  String get itemStatusConfiscated => 'مصادَر';

  @override
  String get itemStatusLost => 'مفقود';

  @override
  String get itemStatusDiscarded => 'متخلَّص منه';

  @override
  String get itemStatusConsumed => 'مستهلَك';

  @override
  String get itemStatusSold => 'مباع';

  @override
  String get itemEventLend => 'إعارة';

  @override
  String get itemEventReturn => 'إرجاع';

  @override
  String get itemEventTransfer => 'تنازل';

  @override
  String get itemEventConfiscate => 'مصادَر';

  @override
  String get itemEventLose => 'إبلاغ بفقدان';

  @override
  String get itemEventDiscard => 'متخلَّص منه';

  @override
  String get itemEventConsume => 'مستهلَك';

  @override
  String get itemEventSell => 'بيع';

  @override
  String get itemEventNote => 'ملاحظة';

  @override
  String get reminderWarranty => 'الضمان';

  @override
  String get reminderValid => 'صالح حتى';

  @override
  String get reminderReturnDue => 'استحقاق الإرجاع';

  @override
  String get reminderTrial => 'نهاية التجربة';

  @override
  String get reminderPremium => 'استحقاق التجديد التلقائي';

  @override
  String get reminderGrace => 'منتهٍ — أكد الدفع';

  @override
  String get reminderClaim => 'مهلة الإبلاغ';

  @override
  String get warrantyFilterLabel => 'الضمان';

  @override
  String get warrantyAll => 'كل الأشياء';

  @override
  String get warrantyIn => 'ضمن الضمان';

  @override
  String get warrantyExpiring => 'تنتهي قريبًا';

  @override
  String get warrantyExpired => 'منتهية';

  @override
  String warrantyLeft(Object n) {
    return 'بقي $n يومًا من الضمان';
  }

  @override
  String warrantyExpiredAgo(Object n) {
    return 'انتهت قبل $n يومًا';
  }

  @override
  String get subTitle => 'الاشتراكات';

  @override
  String get subMonthlyTotal => 'الإجمالي الشهري';

  @override
  String get subYearlyTotal => 'الإجمالي السنوي';

  @override
  String get subCycleMonthly => 'شهري';

  @override
  String get subCycleQuarterly => 'ربع سنوي';

  @override
  String get subCycleYearly => 'سنوي';

  @override
  String subLastCharge(Object date) {
    return 'آخر خصم $date';
  }

  @override
  String subNextExpected(Object date) {
    return 'القادم ~$date';
  }

  @override
  String subChargeCount(Object n) {
    return '$n خصومات';
  }

  @override
  String get subEmpty => 'لم تُرصد مدفوعات متكررة';

  @override
  String get subEmptyHint =>
      'يُرصد عندما تظهر نفس الملاحظة + المبلغ مرتين على الأقل بفاصل منتظم. اكتب اسم الخدمة في الملاحظة (مثل «اشتراك فيديو») لتحسين الرصد.';

  @override
  String get subToItem => 'إنشاء كشيء';

  @override
  String get subIgnore => 'تجاهل';

  @override
  String get subCreated => 'أُنشئ شيء الاشتراك (تذكيرات التجديد نشطة)';

  @override
  String get subEntryTooltip => 'الاشتراكات';

  @override
  String get kindPhysical => 'مادي';

  @override
  String get kindVirtual => 'رقمي';

  @override
  String get itemsTitle => 'الأشياء';

  @override
  String get filterAll => 'الكل';

  @override
  String get showTerminal => 'إظهار ما خرج (منقول/متخلَّص منه)';

  @override
  String get hideTerminal => 'إخفاء ما خرج';

  @override
  String get itemsEmpty => 'لا أشياء بعد. انقر + للإضافة';

  @override
  String get filterCategory => 'الفئة';

  @override
  String get filterAllCategories => 'كل الفئات';

  @override
  String get filterStatus => 'الحالة';

  @override
  String get filterAllStatuses => 'كل الحالات';

  @override
  String get menuReturn => 'إرجاع';

  @override
  String get menuGiveAway => 'إهداء';

  @override
  String get menuReportLost => 'تسجيل فقده';

  @override
  String get menuDiscard => 'تجاهل';

  @override
  String get menuRestore => 'استعادة إلى «في مكانه»';

  @override
  String get menuAddNote => 'إضافة ملاحظة';

  @override
  String get menuHistory => 'سجل الأحداث';

  @override
  String restoreConfirm(Object name, Object status) {
    return '«$name» حاليًا $status. استعادته إلى القائمة الرئيسية؟ يُحفظ السجل وتُضاف ملاحظة استعادة تلقائيًا.';
  }

  @override
  String get restoreDone => 'استُعيد';

  @override
  String daysOverdue(Object n) {
    return 'متأخر $n يومًا';
  }

  @override
  String get dueToday => 'يستحق اليوم';

  @override
  String daysLeft(Object n) {
    return 'بقي $n يومًا';
  }

  @override
  String get itemNew => 'شيء جديد';

  @override
  String get itemEdit => 'تعديل الشيء';

  @override
  String get kindHint => 'أنشئ الأنواع الجديدة أولًا في إدارة → فئات الأشياء';

  @override
  String get fieldName => 'الاسم';

  @override
  String get fieldCategory => 'الفئة';

  @override
  String get fieldQuantity => 'الكمية';

  @override
  String get fieldPrice => 'السعر (CNY)';

  @override
  String get fieldReturnDays => 'التجربة (أيام)';

  @override
  String get fieldAcquiredDate => 'تاريخ الاقتناء';

  @override
  String get fieldLocationRoom => 'الموقع · أين';

  @override
  String get fieldLocationSpot => 'الموقع · أين بالضبط';

  @override
  String get suggestionsHint => 'انقر للتعبئة · اضغط مطولًا للإزالة';

  @override
  String get noMatchHint => 'لا اقتراح مطابق. اكتب بحرية (يُحفظ عند الحفظ)';

  @override
  String removeRoomConfirm(Object name) {
    return 'إزالة اقتراح «$name»؟';
  }

  @override
  String get removeRoomImpact =>
      'تُزال أيضًا اقتراحات «أين بالضبط» التابعة له. يؤثر في الاقتراحات فقط لا في الأشياء المسجلة.';

  @override
  String removeSpotConfirm(Object name) {
    return 'إزالة اقتراح «$name»؟';
  }

  @override
  String removeSpotImpact(Object room) {
    return 'يؤثر فقط في الاقتراحات تحت «$room»، لا في الأشياء المسجلة.';
  }

  @override
  String get pickRoomFirst => 'اختر «أين» يسارًا أولًا؛ ثم تأتي «أين بالضبط»';

  @override
  String get fieldWarranty => 'الضمان حتى';

  @override
  String get photoSectionTitle => 'الصور';

  @override
  String get photoAdd => 'إضافة صورة';

  @override
  String get photoMissing => 'ليست على هذا الجهاز';

  @override
  String get photoMissingHint =>
      'تُزامن الصور بتشفير من الطرف إلى الطرف؛ هذه لم تصل بعد — زامن على الجهاز الذي أضافها ثم أعد المحاولة';

  @override
  String get photoPreviewTitle => 'صورة';

  @override
  String get photoDelete => 'حذف الصورة';

  @override
  String get photoDeleteTitle => 'حذف الصورة';

  @override
  String get photoDeleteConfirm =>
      'حذف هذه الصورة؟ ستذهب معها صورة العنصر المصغرة.';

  @override
  String get photoFileMissing =>
      'الصورة ليست على هذا الجهاز ولم توجد في القناة السحابية المشفرة (جرت محاولة الجلب؛ زامن على الجهاز الذي أضافها ثم أعد المحاولة)';

  @override
  String get fieldIssuer => 'الجهة المصدرة';

  @override
  String get fieldValidUntil => 'صالح حتى';

  @override
  String get unlimited => 'بلا انتهاء';

  @override
  String get unlimitedLabel => 'بلا انتهاء (طويل الأمد)';

  @override
  String get unset => 'غير مضبوط';

  @override
  String get fieldWebsite => 'الموقع الإلكتروني';

  @override
  String get websiteHint => 'مثل www.iqiyi.com';

  @override
  String get fieldAccountRef => 'الحساب المرتبط';

  @override
  String get accountRefHint =>
      'اسم مستخدم / هاتف / بريد (لا تحفظ كلمات المرور أبدًا؛ استخدم مدير كلمات مرور)';

  @override
  String get fieldBalance => 'الرصيد (CNY)';

  @override
  String get autoRenew => 'تجديد تلقائي';

  @override
  String get toastNameRequired => 'الاسم مطلوب';

  @override
  String get toastCategoryRequired => 'اختر فئة';

  @override
  String get toastPriceInvalid => 'سعر غير صالح (منزلتان كحد أقصى)';

  @override
  String get toastBalanceInvalid => 'رصيد غير صالح';

  @override
  String get btnUpdate => 'تحديث';

  @override
  String get deleteItem => 'حذف';

  @override
  String get deleteItemTitle => 'حذف العنصر';

  @override
  String deleteItemConfirm(Object name) {
    return 'حذف «$name»؟\nيختفي من القائمة (يبقى سجل الأحداث في قاعدة البيانات).';
  }

  @override
  String recordEventTitle(Object name) {
    return '$name · تسجيل حدث';
  }

  @override
  String get eventTypeLabel => 'نوع الحدث';

  @override
  String get eventOther => 'أخرى (مخصص)';

  @override
  String get customTypeLabel => 'نوع مخصص';

  @override
  String get customTypeHint => 'مثل إصلاح / تنظيف';

  @override
  String get eventDateLabel => 'تاريخ الحدث';

  @override
  String get counterpartyLabel => 'الشخص';

  @override
  String get counterpartyRequired => 'الشخص';

  @override
  String get counterpartyHint => 'أُعير لـ / سُلّم لـ / حُجز بواسطة';

  @override
  String get expectedReturnLabel => 'الإرجاع المتوقع';

  @override
  String get toastTypeRequired => 'اختر أو اكتب نوع الحدث';

  @override
  String get toastCounterpartyRequired =>
      'الشخص مطلوب (أُعير لـ/سُلّم لـ/حُجز بواسطة)';

  @override
  String get toastReturnDateRequired => 'اختر تاريخ الإرجاع المتوقع';

  @override
  String get btnRecord => 'تسجيل';

  @override
  String get noteLabel => 'ملاحظة';

  @override
  String get itemCategoriesTitle => 'فئات الأشياء';

  @override
  String get newKind => 'نوع جديد';

  @override
  String categoryWithCount(Object name, Object n) {
    return '$name ($n)';
  }

  @override
  String newTopCategoryKind(Object kind) {
    return 'رئيسية جديدة ($kind)';
  }

  @override
  String get newKindTitle => 'اسم النوع الجديد';

  @override
  String get disableKeepHistoryItems => 'تعطيل (تبقى العناصر)';

  @override
  String get defaultCategoryName => 'أخرى';

  @override
  String eventsHistoryTitle(Object name) {
    return 'سجل الأحداث · $name';
  }

  @override
  String get noEvents => 'لا أحداث بعد';

  @override
  String loadFailed(Object e) {
    return 'فشل التحميل: $e';
  }

  @override
  String expectedReturnOn(Object date) {
    return 'أرجِعه قبل $date';
  }

  @override
  String get cfgShowQr => 'QR ترحيل الجهاز';

  @override
  String get cfgQrNeedSaved => 'املأ أولًا عنوان الخادم والرمز';

  @override
  String get cfgQrHint =>
      'امسح الرمز (أو اكتب رمز الاقتران المكوّن من 8 أرقام بالأسفل) ثم أدخل عبارة المرور الرئيسية على الجهاز الجديد. الرمز لمرة واحدة وصالح 10 دقائق.';

  @override
  String get cfgQrInvalid => 'ليس رمز إعداد صالحًا';

  @override
  String cfgQrExpiry(Object t) {
    return 'صالح حتى $t (لمرة واحدة؛ أعد التوليد بعد انتهاء الصلاحية)';
  }

  @override
  String get cfgQrLegacyHint =>
      'استُورد رمز إعداد قديم (كان يحوي بيانات دخول). للترحيل فضّل رمز الاقتران الجديد لتبقى الأجهزة قابلة للتمييز فرديًا.';

  @override
  String get cfgQrImported => 'مُلئ — تحقق وانقر حفظ';

  @override
  String get cfgQrScanHint => 'وجّه نحو QR الإعداد المعروض على الجهاز الآخر';

  @override
  String scanCameraFailed(Object detail) {
    return 'فشل تهيئة الكاميرا: $detail';
  }

  @override
  String get syncSaved => 'محفوظ';

  @override
  String get syncUnsaved => 'غير محفوظ';

  @override
  String get syncNow => 'مزامنة الآن';

  @override
  String get syncNever => 'لم تتم المزامنة';

  @override
  String get syncSyncing => 'جارٍ المزامنة…';

  @override
  String get syncNotConfigured => 'غير مُهيأ';

  @override
  String syncOk(Object pushed, Object pulled) {
    return 'تمت المزامنة: أُرسل $pushed / استُقبل $pulled';
  }

  @override
  String syncFailed(Object error) {
    return 'خطأ: $error';
  }

  @override
  String get importTitle => 'استيراد';

  @override
  String get csvFileLabel => 'فواتير CSV';

  @override
  String get pickCsv => 'اختر ملف فواتير CSV';

  @override
  String get repick => 'إعادة اختيار الملف';

  @override
  String get importHint =>
      'يدعم ملفات CSV المصدرة من Alipay / WeChat / Qianji / SuiShouJi / JD Finance ‏(GBK و UTF-8).\nتُتخطى تلقائيًا المبالغ المستردة والمعلقة والتحويلات والصفوف المستبعدة؛ إعادة استيراد نفس الملف تُبلغ عن 0 جديد.';

  @override
  String get importUnrecognized =>
      'تنسيق فاتورة غير معروف: لم يُعثر على ترويسة مصدر مدعومة.\nالمدعوم حاليًا: Alipay / WeChat / Qianji / SuiShouJi / JD Finance.\nتأكد من تصدير ملف CSV الأصلي (غير معاد حفظه بـExcel).';

  @override
  String readFileFailed(Object e) {
    return 'فشل قراءة الملف: $e';
  }

  @override
  String get noBook => 'لا دفتر متاحًا. أنشئ واحدًا في الإدارة أولًا';

  @override
  String missingCategory(Object n) {
    return '$n صفًا بلا فئة مختارة (أخفق التعيين الافتراضي). اختر لكل صف أو استخدم فئة أخرى.';
  }

  @override
  String get confirmImport => 'استيراد';

  @override
  String importDone(Object added, Object dup, Object invalid) {
    return 'اكتمل الاستيراد: أُضيفت $added، وتخطي $dup مكررة، وتخطي $invalid غير صالحة';
  }

  @override
  String summarySource(Object src) {
    return 'المصدر: $src';
  }

  @override
  String summaryImportable(Object n) {
    return '$n قابلًا للاستيراد';
  }

  @override
  String summaryDup(Object n) {
    return '$n مكررًا';
  }

  @override
  String summaryNoMap(Object n) {
    return '$n بلا فئة';
  }

  @override
  String summarySkipped(Object n) {
    return '$n متخطى تلقائيًا (استرداد/معلق/مستبعد إلخ)';
  }

  @override
  String get noCategoryLabel => 'بلا فئة';

  @override
  String skipPrefix(Object reason) {
    return 'تخطي: $reason';
  }

  @override
  String get dupRow => 'مكرر (نفس البصمة موجودة)';

  @override
  String get suspectedDup =>
      'تكرار محتمل: نفس الوقت والمبلغ لسجل قائم (ملاحظة مختلفة) — ألغِ الاستيراد إن كان نفسه';

  @override
  String get txnDetailTitle => 'تفاصيل المعاملة';

  @override
  String get detailKind => 'النوع';

  @override
  String get detailCategory => 'الفئة';

  @override
  String get detailAmount => 'المبلغ';

  @override
  String get detailAccount => 'الحساب';

  @override
  String get detailBalanceAfter => 'الرصيد بعدها';

  @override
  String get detailTransferTo => 'إلى حساب';

  @override
  String get detailReceived => 'المستلم';

  @override
  String get detailRate => 'السعر';

  @override
  String rateOneTo(Object from, Object rate, Object to) {
    return '1 $from = $rate $to';
  }

  @override
  String get detailCurrency => 'العملة';

  @override
  String get detailNote => 'ملاحظة';

  @override
  String get detailTags => 'الوسوم';

  @override
  String get detailOccurredAt => 'حدث في';

  @override
  String get detailCreatedAt => 'سُجل في';

  @override
  String get detailUuid => 'المعرّف';

  @override
  String get noNote => 'بلا ملاحظة';

  @override
  String get kindTransferRow => 'تحويل';

  @override
  String get detailDelete => 'حذف هذه المعاملة';

  @override
  String get currentBalanceLabel => 'الرصيد الحالي';

  @override
  String get accountTxns => 'المعاملات';

  @override
  String get accountTxnsEmpty => 'لا توجد معاملات';

  @override
  String fromAccountLine(Object name) {
    return 'من $name';
  }

  @override
  String get trashTitle => 'سلة المحذوفات';

  @override
  String get trashScopeLedger => 'سلة الدفاتر';

  @override
  String get trashScopeItems => 'سلة الأشياء';

  @override
  String get trashScopeHealth => 'سلة الصحة';

  @override
  String get trashScopeToday => 'سلة المواعيد';

  @override
  String get trashEmpty => 'السلة فارغة';

  @override
  String get addFirstTxn => 'إضافة أول قيد';

  @override
  String trashCount(Object n) {
    return '$n سجل محذوف';
  }

  @override
  String get trashSub => 'السجلات المحذوفة تبقى هنا ويمكن استعادتها في أي وقت';

  @override
  String get restore => 'استعادة';

  @override
  String get movedToTrash => 'نُقل إلى السلة';

  @override
  String selectionCount(num n) {
    return 'حُدد $n';
  }

  @override
  String get selectionAll => 'تحديد الكل';

  @override
  String deletedAtLine(Object time) {
    return 'حُذف في $time';
  }

  @override
  String get trashTabDeleted => 'المحذوفة';

  @override
  String get trashTabConflicts => 'التعارضات';

  @override
  String get conflictEmpty => 'لا لقطات تعارض';

  @override
  String get conflictSub =>
      'النسخ التي استُبدلت بتعارضات المزامنة تبقى هنا 30 يومًا ويمكن استعادتها';

  @override
  String conflictLine(Object loser, Object winner) {
    return 'نسخة $loser · كُتبت فوقها في $winner';
  }

  @override
  String get healthEmpty => 'لا توجد سجلات صحية';

  @override
  String get healthAdd => 'إضافة زيارة';

  @override
  String get healthEdit => 'تعديل الزيارة';

  @override
  String healthDatePick(Object date) {
    return 'تاريخ الزيارة $date';
  }

  @override
  String get healthOrg => 'المنشأة';

  @override
  String get healthDepartment => 'القسم';

  @override
  String get healthDoctor => 'الطبيب';

  @override
  String get healthChiefComplaint => 'الشكوى الرئيسية';

  @override
  String get healthDiagnosis => 'التشخيص (حسب الطبيب)';

  @override
  String get healthTreatment => 'العلاج والوصفات';

  @override
  String get healthFollowupPick => 'تاريخ المتابعة (اختياري)';

  @override
  String healthFollowupOn(Object date) {
    return 'متابعة $date';
  }

  @override
  String get healthFollowupClear => 'مسح تاريخ المتابعة';

  @override
  String get healthNote => 'ملاحظة';

  @override
  String get healthVisitFallback => 'زيارة';

  @override
  String get healthFollowupGen => 'إنشاء موعد متابعة';

  @override
  String get healthFollowupDone => 'أُنشئ موعد المتابعة';

  @override
  String healthFollowupSchTitle(Object where) {
    return 'متابعة: $where';
  }

  @override
  String healthYearLabel(Object y) {
    return '$y';
  }

  @override
  String get healthConsentTitle => 'تفعيل السجلات الصحية';

  @override
  String get healthConsentAgree => 'أوافق وأفعّل';

  @override
  String get healthConsentLater => 'ليس الآن';

  @override
  String get healthConsentP1 =>
      'ما يُحفظ: سجلات الزيارات وخطط الأدوية والمؤشرات الصحية، كلها تدخلها يدويًا.';

  @override
  String get healthConsentP2 =>
      'أين تُحفظ: على هذا الجهاز فقط (مشفرة محليًا)؛ ومزامنة البيانات الصحية سحابيًا تتطلب دائمًا تشفيرًا من الطرف إلى الطرف.';

  @override
  String get healthConsentP3 =>
      'الاحتفاظ: تحت سيطرتك الكاملة — احذف أي سجل أو كل البيانات الصحية متى شئت.';

  @override
  String get healthConsentP4 =>
      'لا يقدم Abscondix استشارة طبية أو تشخيصًا أو علاجًا. هذه الميزة للتسجيل والتذكير فقط.';

  @override
  String get healthTabVisits => 'الزيارات';

  @override
  String get healthTabMetrics => 'المؤشرات';

  @override
  String get metricEmpty => 'لا مؤشرات بعد — أضف واحدًا للتصفية حسب النوع';

  @override
  String get metricAdd => 'إضافة مؤشر';

  @override
  String get metricTrendTitle => 'الاتجاهات';

  @override
  String get metricEdit => 'تعديل المؤشر';

  @override
  String metricDatePick(Object date) {
    return 'قِيس في $date';
  }

  @override
  String get metricTypeLabel => 'نوع المؤشر';

  @override
  String get metricTypeBp => 'ضغط الدم';

  @override
  String get metricTypeGlucose => 'سكر الدم';

  @override
  String get metricTypeWeight => 'الوزن';

  @override
  String get metricTypeHeight => 'الطول';

  @override
  String get metricTypeHr => 'النبض';

  @override
  String get metricTypeTemp => 'الحرارة';

  @override
  String get metricUnitBp => 'mmHg';

  @override
  String get metricUnitGlucose => 'mmol/L';

  @override
  String get metricUnitWeight => 'kg';

  @override
  String get metricUnitHeight => 'cm';

  @override
  String get metricUnitHr => 'bpm';

  @override
  String get metricUnitTemp => '°C';

  @override
  String get metricValueLabel => 'القيمة';

  @override
  String get metricValueRequired => 'القيمة لا يمكن أن تكون فارغة';

  @override
  String get metricValueHint => 'مثل 120/80 أو 65.5';

  @override
  String get metricAll => 'الكل';

  @override
  String get metricLatest => 'الأحدث';

  @override
  String get metricEarliest => 'الأقدم';

  @override
  String get metricCount => 'العدد';

  @override
  String metricCountN(Object n) {
    return '$n سجلات';
  }

  @override
  String syncWarnBadCipherSkip(Object n) {
    return 'تُخطيت $n صفًا مشفرًا بمفتاح قديم (بيانات سابقة لتغيير مفتاح على الخادم؛ غير مقروءة بمفتاح هذا الجهاز، ومتجاهَلة)';
  }

  @override
  String get syncWarnGatedStalePush =>
      'فشل دفع المسارات الجديدة (مواعيد/خزنة/صحة) — ستتعافى تلقائيًا بعد ترقية الخادم، دون إجراء';

  @override
  String get syncWarnGatedStalePull =>
      'فشل سحب المسارات الجديدة (مواعيد/خزنة/صحة) — ستتعافى تلقائيًا بعد ترقية الخادم، دون إجراء';

  @override
  String syncWarnPhotoBlobFailed(Object detail) {
    return 'فشل قناة الصور: $detail';
  }

  @override
  String syncWarnPhotoBlobDropped(Object n) {
    return 'ألقت قناة الصور $n كتلة فشلت في تحقق البصمة';
  }

  @override
  String get healthTabMeds => 'الأدوية';

  @override
  String get medEmpty => 'لا خطط أدوية بعد';

  @override
  String get medAdd => 'إضافة دواء';

  @override
  String get medEdit => 'تعديل الدواء';

  @override
  String get medName => 'الدواء';

  @override
  String get medDosage => 'الجرعة (مثل قرص 250 مغ)';

  @override
  String get medTimes => 'المواعيد اليومية';

  @override
  String get medAddTime => 'إضافة موعد';

  @override
  String medStartPick(Object date) {
    return 'يبدأ $date';
  }

  @override
  String get medEndPick => 'تاريخ الانتهاء (فارغ = مستمر)';

  @override
  String medEndsOn(Object date) {
    return 'حتى $date';
  }

  @override
  String get medEndClear => 'مسح تاريخ الانتهاء';

  @override
  String get medOngoing => 'مستمر';

  @override
  String get medRemind => 'التذكير في المواعيد';

  @override
  String get medRemindOn => 'التذكير مفعّل';

  @override
  String get healthTabExams => 'الفحوصات';

  @override
  String get examEmpty => 'لا سجلات فحص بعد';

  @override
  String get examAdd => 'إضافة فحص';

  @override
  String get examEdit => 'تعديل الفحص';

  @override
  String examDatePick(Object date) {
    return 'تاريخ الفحص $date';
  }

  @override
  String get examKind => 'نوع الفحص';

  @override
  String get examKindExam => 'فحص دوري';

  @override
  String get examKindBlood => 'تحليل دم';

  @override
  String get examKindImaging => 'تصوير';

  @override
  String get examKindOther => 'أخرى';

  @override
  String get examOrg => 'المنشأة';

  @override
  String get examItems => 'البنود والنتائج (بند في كل سطر)';

  @override
  String get examConclusion => 'الخلاصة';

  @override
  String examPhotoN(Object n) {
    return '$n صورة';
  }

  @override
  String exportRowsN(Object n) {
    return '$n صفًا';
  }

  @override
  String get photoImageFilter => 'الصور';

  @override
  String get photoSourceTakeCamera => 'التقاط صورة';

  @override
  String get photoSourceFromGallery => 'اختيار من المكتبة';

  @override
  String get photoSourceTitle => 'إضافة صورة';

  @override
  String get kitTitle => 'حقيبة الطوارئ';

  @override
  String get kitIntro =>
      'حزّم مسبقًا بيانات مهمة ليتسلمها جهة موثوقة إذا حادثٌ منعك من الوصول إلى حسابك. الطلبات تبدأ فترة انتظار؛ يمكنك الرفض متى شئت، واستخدامك المعتاد يؤجل التسليم تلقائيًا. الحزم مشفرة من الطرف إلى الطرف — الخادم لا يستطيع فك تشفيرها.';

  @override
  String get kitWaitDays => 'أيام الانتظار';

  @override
  String get kitWaitDaysCustom => 'أيام مخصصة';

  @override
  String kitWaitDaysInvalid(Object min, Object max) {
    return 'يجب أن تكون فترة الانتظار $min-$max يومًا';
  }

  @override
  String kitMaterialBody(Object url, Object code) {
    return 'مستند استلام حقيبة الطوارئ Abscondix\nرابط الاستلام: $url\nرمز الاستلام: $code\nافتح الرابط وأدخل الرمز (بعد فترة الانتظار).';
  }

  @override
  String get kitWaitDaysHint =>
      'ينتظر جهات الاتصال N يومًا بعد الطلب؛ وكل مرة تفتح فيها التطبيق تؤجل التسليم.';

  @override
  String get kitDaysUnit => 'يوم';

  @override
  String get kitDomains => 'نطاق الحزمة';

  @override
  String get kitVaultPick =>
      'مدخلات الخزنة (معطلة افتراضيًا؛ سيمتلك جهات الاتصال تلك البيانات نصًا صريحًا بشكل دائم)';

  @override
  String get kitVaultEmpty => 'لا مدخلات في الخزنة بعد';

  @override
  String get kitNote => 'رسالة';

  @override
  String get kitNoteHint => 'ملاحظات لجهات الاتصال (اختياري)';

  @override
  String get kitContacts => 'جهات الاتصال (1-3، لكل منها مدتها)';

  @override
  String get kitAddContact => 'إضافة جهة اتصال';

  @override
  String get kitClaimCode => 'رمز الاستلام';

  @override
  String get kitRegenerate => 'إعادة توليد';

  @override
  String get kitSave => 'تحزيم وحفظ';

  @override
  String get kitSavedTitle => 'تم التحزيم — سلّم الآن مستند الاستلام';

  @override
  String get kitClaimMaterialHint =>
      'سلّم المستند (الرابط + الرمز) لجهات الاتصال عبر قناة أخرى؛ يكفي فتح الرابط وإدخال الرمز (بعد فترة الانتظار). يمكن إعادة توليد الرمز عند تعديل جهة اتصال — احفظ أحدث مستند.';

  @override
  String get kitSlotLabel => 'الخانة';

  @override
  String get kitMaterialCopied => 'سُلّم، إغلاق';

  @override
  String get kitErrNoContact => 'أضف جهة اتصال واحدة على الأقل';

  @override
  String get kitErrNoContent => 'اختر نطاقًا أو مدخلة خزنة واحدة على الأقل';

  @override
  String get kitStatusTitle => 'حالة الحقيبة';

  @override
  String get kitBlobSize => 'حجم الحزمة';

  @override
  String get kitUpdatedAt => 'محدث';

  @override
  String get kitRequests => 'طلبات الوصول';

  @override
  String get kitNoRequests => 'لا طلبات معلقة';

  @override
  String get kitRequestedAt => 'طُلب';

  @override
  String get kitReadyAt => 'يُسلَّم';

  @override
  String get kitVeto => 'رفض';

  @override
  String get kitVetoDone => 'رُفض الطلب';

  @override
  String get kitVetoFail => 'فشل الرفض، أعد المحاولة';

  @override
  String get kitClaimMaterialTitle => 'مستند الاستلام';

  @override
  String get kitMaterialsLocked => 'الخزنة مقفلة — المستند غير متاح';

  @override
  String get kitLoadFail =>
      'فشل تحميل بيانات الحقيبة (الشبكة أو الخادم غير متاح)';

  @override
  String get kitRepack => 'إعادة تحزيم';

  @override
  String get kitDelete => 'حذف الحقيبة';

  @override
  String get kitConfirmDelete =>
      'لن تستطيع جهات الاتصال الاستلام بعد الآن (المستلم لا يمكن إبطاله). الحذف؟';

  @override
  String get kitDeleted => 'حُذفت الحقيبة';

  @override
  String get kitDeleteFail => 'فشل الحذف، أعد المحاولة';

  @override
  String get kitShareButton => 'مشاركة / حفظ صورة';

  @override
  String get kitCopyButton => 'نسخ النص';

  @override
  String get kitCopiedDone => 'نُسخ مستند الاستلام';

  @override
  String get kitShareUnsupported =>
      'مشاركة النظام غير متاحة هنا — استخدم نسخ النص';

  @override
  String get kitContentTitle => 'محتوى الحزمة';

  @override
  String get kitRowsUnit => 'صف';

  @override
  String get kitVaultPickShort => 'الخزنة';

  @override
  String get kitFilesSection => 'ملفات الحزمة (مشتركة بين كل الحقائب)';

  @override
  String get kitFilesEmpty =>
      'أرفق ملفات حرة مثل الوصايا أو العقود — تُخزن مشفرة؛ ويستلم المستلمون الأصول في files/ بعد الاستلام';

  @override
  String get kitFilesAdd => 'إضافة ملفات';

  @override
  String get kitContentHint =>
      'أعداد حية لمكتبتك؛ إعادة التحزيم التلقائية تبقي الحزمة متزامنة (إعادة التسمية والإضافة والحذف والصور تُشعلها).';

  @override
  String get kitAddNew => 'حقيبة طوارئ جديدة';

  @override
  String get visitEmptyLight => 'لا زيارات بعد (سجلات الفحص بالأسفل)';

  @override
  String get kitEmptyHint =>
      'لا حقائب بعد — انقر + أسفل اليمين لإنشاء أول حقيبة';

  @override
  String get kitLimitHint => 'بلغت حد الحقائب';

  @override
  String get kitContactsUnit => 'جهة اتصال';

  @override
  String kitPendingN(Object n, Object date) {
    return '$n طلبًا معلقًا (الأبكر $date)';
  }

  @override
  String get kitConfigure => 'إعداد حقيبة الطوارئ';

  @override
  String get kitEdit => 'تعديل';

  @override
  String get kitRepacked => 'أُعيد التحزيم';

  @override
  String get kitUnlockToView => 'افتح القفل للعرض';

  @override
  String get kitUnlockPassphraseLabel => 'عبارة المرور الرئيسية';

  @override
  String get kitUnlocked => 'مفتوح';

  @override
  String get kitUnlockFail => 'عبارة مرور خاطئة أو فشل الفتح';

  @override
  String get kitClaimedOn => 'استُلم في';

  @override
  String get kitVetoedOn => 'رُفض في';

  @override
  String get receiptScanTooltip => 'امسح إيصالًا لإضافة معاملة';

  @override
  String get receiptScanBtn => 'مسح الإيصال';

  @override
  String get regNickLabel => 'الاسم المستعار';

  @override
  String get regAvatarLabel => 'الصورة الرمزية';

  @override
  String get accProfileEntry => 'الاسم المستعار والصورة';

  @override
  String get accProfileRefreshServer => 'تحديث الملف الشخصي من الخادم';

  @override
  String get accProfileRefreshConfirm =>
      'هذا يحذف فقط ذاكرة الملف الشخصي المحلية ويعيد سحب الاسم/الصورة من الخادم. بقية البيانات لا تُمس. المتابعة؟';

  @override
  String get accProfileRefreshDone => 'حُدّث الملف الشخصي من الخادم';

  @override
  String get accProfileRefreshMissing =>
      'لا ملف شخصي على الخادم؛ احفظه أولًا على جهاز آخر';

  @override
  String get accProfileSaved => 'تم تحديث الملف الشخصي';

  @override
  String get accProfileNeedName => 'لا يمكن أن يكون الاسم المستعار فارغاً';

  @override
  String get layoutEditEntry => 'تعديل التخطيط';

  @override
  String get avatarNotImage => 'ليست صورة صالحة، اختر غيرها';

  @override
  String get storageUsageTitle => 'التخزين (الجهاز / السحابة)';

  @override
  String get storageLabelRecords => 'سجلات مشفرة';

  @override
  String get storageLabelFiles => 'الملفات';

  @override
  String get storageLabelBackup => 'النسخ الاحتياطية';

  @override
  String get storageLabelSpace => 'المساحة المستخدمة';

  @override
  String get storagePieTitle => 'تفصيل التخزين السحابي';

  @override
  String get storageCountHint =>
      'تتضمن العدّادات السلة بانتظار التنظيف؛ إجماليات السحابة على مستوى الحساب (كل الأجهزة)';

  @override
  String get noteTitle => 'ملاحظة سريعة';

  @override
  String get noteFieldTitle => 'العنوان (اختياري)';

  @override
  String get noteFieldContent => 'المحتوى';

  @override
  String get noteEmpty => 'لا ملاحظات بعد — انقر + للكتابة';

  @override
  String get dataAddMedia => 'صورة / فيديو / صوت / ملف';

  @override
  String get dataAddVault => 'كلمة مرور / هوية / بطاقة بنكية…';

  @override
  String get dataAddPlace => 'مكان';

  @override
  String get dataCatPhoto => 'الصور';

  @override
  String get dataCatVideo => 'الفيديو';

  @override
  String get dataCatAudio => 'صوت';

  @override
  String get dataCatFile => 'الملفات';

  @override
  String get dataCatPlace => 'الأماكن';

  @override
  String get dataCatAdd => 'إضافة';

  @override
  String get dataCatOrderEdit => 'ترتيب فئات المكتبة';

  @override
  String get vaultBoxEmpty =>
      'الخزنة فارغة — اختر مدخلات من التبويبات لتقفلها هنا';

  @override
  String get vaultBoxMoveOut => 'إخراج من الخزنة';

  @override
  String get vaultBoxPickTitle => 'اختر مدخلة لنقلها إلى الخزنة';

  @override
  String get dataEmptyTitle => 'مكتبتك فارغة';

  @override
  String get dataEmptyHint =>
      'الصور وكلمات المرور والهويات والبطاقات والأماكن والملاحظات… احفظها هنا؛ وانقل الأشياء إلى الخزنة لحماية إضافية.';

  @override
  String get singleTabTitle => 'مفتوح بالفعل في تبويب آخر';

  @override
  String get singleTabBody =>
      'لسلامة البيانات يُدعم تبويب واحد فقط لكل متصفح. عد إلى التبويب المفتوح؛ وبعد إغلاقه حدّث هذه الصفحة لتفتح هنا.';

  @override
  String get storageTotalUsed => 'الإجمالي المستخدم';

  @override
  String get storageUnlimited => 'غير محدود';

  @override
  String get storageCloudUnavailable =>
      'استخدام السحابة يتطلب حسابًا مسجل الدخول (الخوادم القديمة غير مدعومة)';

  @override
  String get receiptScanEmpty => 'لم يُتعرف على نص الإيصال';

  @override
  String get receiptScanNoAmount => 'لم يُتعرف على المبلغ، أدخله يدويًا';

  @override
  String get bellStyleTitle => 'صوت الجرس';

  @override
  String get bellStyleMarimba => 'ماريمبا (افتراضي)';

  @override
  String get bellStyleAlarm => 'منبه متصاعد';

  @override
  String get bellStyleAscending => 'صاعد مشرق';

  @override
  String get bellStyleBouncy => 'ستاكاتو نابض';

  @override
  String get bellStyleDuet => 'ثنائي ماريمبا';

  @override
  String get bellStyleLullaby => 'كليمبا هادئة';

  @override
  String get ocrTurnToText => 'إلى نص';

  @override
  String get ocrResultTitle => 'النص المتعرف عليه';

  @override
  String get ocrWriteIn => 'كتابة في السجل';

  @override
  String get ocrCopy => 'نسخ';

  @override
  String get ocrEmpty => 'لم يُتعرف على نص';

  @override
  String get ocrFailed => 'فشل التعرف؛ أعد المحاولة أو أدخل يدويًا';

  @override
  String get ocrNotSupported => 'التعرف على النصوص غير مدعوم على هذا الجهاز';

  @override
  String get ocrFbLink => 'غير دقيق؟ ساعدنا في التحسين';

  @override
  String get ocrFbDialogTitle => 'ساعد في تحسين التعرف';

  @override
  String get ocrFbDialogBody =>
      'يقرأ رسالة الملاحظات فريق الدعم لدينا؛ وتُستخدم صور الإيصالات المرفقة فقط لتحسين خوارزمية التعرف. يمكنك مراجعة المرفقات أو حذفها في تطبيق البريد قبل الإرسال. لا يُرفع المحتوى المُتعرف عليه تلقائيًا أبدًا — الرسائل التي ترسلها بنفسك فقط هي ما يغادر جهازك.';

  @override
  String get ocrFbGo => 'متابعة';

  @override
  String get ocrFbMailSubject => '[OCR] ملاحظات حول جودة التعرف';

  @override
  String ocrFbMailBody(Object platform, Object version) {
    return 'يرجى وصف مشكلة التعرف (نوع المستند، وما الخطأ):\n\n\nيرجى إرفاق صورة المستند الأصلية (أضفها في تطبيق البريد) — تُستخدم فقط لتحسين خوارزمية التعرف.\n\n—\nإصدار التطبيق: $version\nالمنصة: $platform';
  }

  @override
  String get groupSectionTitle => 'المشاركة العائلية';

  @override
  String get groupPageTitle => 'المشاركة العائلية';

  @override
  String get groupEmpty => 'لا توجد مجموعات';

  @override
  String get groupCreate => 'إنشاء مجموعة';

  @override
  String get groupCreateHint => 'اسم المجموعة (مثل بيتنا)';

  @override
  String get groupJoin => 'انضمام';

  @override
  String get groupJoinHint => 'أدخل رمز الدعوة';

  @override
  String get groupRoleReadwrite => 'قراءة وكتابة';

  @override
  String get groupRoleReadonly => 'قراءة فقط';

  @override
  String get groupMembersTitle => 'الأعضاء';

  @override
  String get groupInvite => 'دعوة';

  @override
  String get groupInviteTitle => 'دعوة عضو';

  @override
  String get groupInviteHint =>
      'أرسل هذا الرمز أو رمز QR لعائلتك. لمرة واحدة، صالح 7 أيام.';

  @override
  String get groupInviteRoleLabel => 'صلاحية العضو الجديد';

  @override
  String get groupCopyCode => 'نسخ الرمز';

  @override
  String get groupCopied => 'نُسخ';

  @override
  String get groupCreated => 'أُنشئت المجموعة العائلية';

  @override
  String get groupJoined => 'انضممت إلى المجموعة العائلية';

  @override
  String get groupLeave => 'مغادرة';

  @override
  String get groupLeaveConfirm =>
      'لن ترى بيانات هذه المجموعة المشتركة بعد الآن.';

  @override
  String get groupDissolve => 'حل المجموعة';

  @override
  String get groupDissolveConfirm =>
      'سيفقد جميع الأعضاء الوصول إلى البيانات المشتركة، بلا رجعة.';

  @override
  String get groupRemoveMember => 'إزالة عضو';

  @override
  String get groupRemoveConfirm => 'لن يرى العضو البيانات المشتركة بعد الآن.';

  @override
  String get groupMakeReadwrite => 'تعيين قراءة وكتابة';

  @override
  String get groupMakeReadonly => 'تعيين قراءة فقط';

  @override
  String get groupMeSuffix => ' (أنا)';

  @override
  String get groupOwnerBadge => 'المالك';

  @override
  String get bookShare => 'مشاركة مع المجموعة العائلية';

  @override
  String get bookSharedTooltip => 'مشترك مع العائلة';

  @override
  String get ledgerPickBook => 'اختر دفترًا';

  @override
  String get ledgerMyBooks => 'دفاتري';

  @override
  String get ledgerFamilyBooks => 'دفاتر العائلة';

  @override
  String get groupInvitesManage => 'إدارة الدعوات';

  @override
  String get groupInviteRevoke => 'إبطال';

  @override
  String get groupInviteRevokeConfirm => 'سيُبطل رمز الدعوة هذا فورًا.';

  @override
  String get groupInviteNone => 'لا دعوات نشطة';

  @override
  String groupInviteUsed(Object used, Object max) {
    return 'مستخدمة $used/$max';
  }

  @override
  String get groupRotating => 'يجري تدوير المفتاح المشترك…';

  @override
  String get groupRotatedDone => 'تم تدوير المفتاح المشترك';

  @override
  String groupRotateFailed(Object error) {
    return 'فشل التدوير: $error';
  }

  @override
  String get groupShareScope => 'نطاق المشاركة';

  @override
  String get shareTreeEmpty => 'لا شيء هنا بعد';

  @override
  String get shareRowInheritedTooltip =>
      'مشمول بنطاق مشاركة أعلى (نطاق/فئة) — أوقف مشاركة الأعلى أولًا لتعديل هذا العنصر';

  @override
  String get shareTreeRecentLimit => 'يُعرض آخر 50 عنصرًا فقط';

  @override
  String get groupJoinOpenTitle => 'السماح بانضمام أعضاء جدد';

  @override
  String get groupJoinOpenSub =>
      'عند الإيقاف تُعلّق كل رموز الدعوة؛ الأعضاء الحاليون لا يتأثرون';

  @override
  String get inviteStatusActive => 'نشط';

  @override
  String get inviteStatusUsed => 'مستخدم بالكامل';

  @override
  String get inviteStatusExpired => 'منتهي';

  @override
  String get inviteStatusRevoked => 'مبطل';

  @override
  String get groupRoleReadwriteSub => 'يمكنه إضافة سجلات وتعديل ومشاركة محتواه';

  @override
  String get groupRoleReadonlySub => 'عرض المحتوى المشترك فقط';

  @override
  String get groupScanJoin => 'امسح للانضمام';

  @override
  String get inviteShowQr => 'عرض رمز QR';

  @override
  String get groupMembersLoadError =>
      'فشل تحميل الأعضاء — إن أُزلت من المجموعة فالنسخ المحلية للرجوع فقط (نظفها في إدارة البيانات)';

  @override
  String get regModeInvite => 'رمز الدعوة';

  @override
  String get regEmail => 'البريد الإلكتروني';

  @override
  String get regSendCode => 'إرسال الرمز';

  @override
  String get regModeOpen => 'تسجيل مفتوح';

  @override
  String get regVCodeLabel => 'رمز البريد';

  @override
  String get regOpenModeHint =>
      'أُرسل الرمز. أدخل الرمز الذي وصلك لإكمال التسجيل؛ تعرض الإخفاقات سبب الخادم (النافذة مغلقة / الحصة ممتلئة).';

  @override
  String get accRegisterBody =>
      'عنوان الخادم + رمز دعوة (لمرة واحدة من المدير) + كلمة مرور رئيسية. يضبط المزامنة والتشفير دفعة واحدة.';

  @override
  String get regSubmit => 'تسجيل';

  @override
  String get regDoneTitle => 'تم التسجيل — المزامنة مضبوطة';

  @override
  String regDoneUser(Object id) {
    return 'معرّف المستخدم: $id';
  }

  @override
  String get regDoneNext =>
      'حُفظ الرمز (انسخه أعلاه؛ يمكن استرجاعه لاحقًا عبر إدارة → الحساب → إعدادات رمز الاقتران). التشفير مفعّل وأُنجزت أول مزامنة — لا شيء آخر مطلوب.';

  @override
  String get regDoneNextV2 =>
      'عُيّنت كلمة المرور وفُعّل التشفير واكتملت أول مزامنة.\n\nلتسجيل الدخول على جهاز آخر، أنشئ رمز اقتران في «أجهزتي».';

  @override
  String get regSwitchTitle => 'تبديل الحساب؟ توجد بيانات محلية';

  @override
  String get regSwitchBody =>
      'ما زال هذا الجهاز يحتفظ ببيانات الحساب الحالي ومفاتيحه. التبديل الآن سيدفع هذه البيانات إلى الحساب الجديد في المزامنة القادمة. الموصى به: امسح البيانات المحلية (نسخة الحساب القديم على الخادم تبقى سليمة)، ثم عيّن عبارة مرور رئيسية جديدة وزامن.';

  @override
  String get regSwitchWipe => 'مسح وتبديل';

  @override
  String get accRegister => 'إنشاء حساب';

  @override
  String get accCodeHint =>
      'رمز دعوة للاستخدام مرة واحدة يصدره المدير في وحدة التحكم — لإنشاء حساب جديد';

  @override
  String get accNewPassHint =>
      '8 أحرف على الأقل؛ تشفّر بياناتك — أعِد التعيين برمز الاسترداد عند فقدانها';

  @override
  String get accFieldUrl => 'عنوان الخادم';

  @override
  String get accFieldInviteCode => 'رمز الدعوة';

  @override
  String get accFieldToken => 'رمز الحساب';

  @override
  String get accFieldMasterPass => 'كلمة المرور الرئيسية';

  @override
  String get accScanLogin => 'امسح لتسجيل الدخول';

  @override
  String get accPairGenerate => 'تسجيل الدخول على الويب (رمز)';

  @override
  String get accPairLoginWeb => 'تسجيل الدخول برمز';

  @override
  String get accPairCodeLogin => 'تسجيل الدخول';

  @override
  String get accPairCodeLabel => 'رمز الاقتران';

  @override
  String get accPairCodeHint =>
      'أنشئ رمزًا من 8 أرقام على هاتف مسجل الدخول. صالح 10 دقائق، لمرة واحدة.';

  @override
  String get accPairLoginBody =>
      'أدخل رمز الاقتران من هاتفك وعبارة المرور الرئيسية. الرمز يُستبدل برمز جلسة فقط؛ وتظل البيانات تتطلب عبارة المرور للفك. ستمسح البيانات المحلية للحساب الحالي (الخادم سليم) ثم يُستعاد الحساب.';

  @override
  String get accPairCodeTitle => 'رمز اقتران الويب';

  @override
  String accPairCodeExpires(Object time) {
    return 'صالح حتى $time';
  }

  @override
  String get accPairCodeCopy => 'نسخ';

  @override
  String get accPairCodeCopied => 'تم نسخ الرمز';

  @override
  String get accPairCodeRefresh => 'تحديث الرمز';

  @override
  String get accPairCodeInvalid => 'رمز غير صالح؛ أنشئ رمزاً جديداً';

  @override
  String get accPairCodeExpired => 'انتهت صلاحية الرمز؛ حدّث وحاول مرة أخرى';

  @override
  String get accPairLocked => 'محاولات كثيرة جدًا. أعد المحاولة بعد 15 دقيقة.';

  @override
  String get accNeedFields => 'املأ جميع الحقول (كلمة المرور ≥ 8 أحرف)';

  @override
  String get accLoginTitle => 'تسجيل الدخول';

  @override
  String get accLoginNeedFields => 'يرجى ملء جميع الحقول';

  @override
  String get accLoginBody =>
      'أدخل كلمة المرور الرئيسية لتسجيل الدخول (بيانات من QR)';

  @override
  String accResendIn(Object s) {
    return 'إعادة الإرسال بعد $s ث';
  }

  @override
  String accCodeSent(Object delivery) {
    return 'أُرسل الرمز ($delivery)';
  }

  @override
  String get accSwitch => 'تبديل الحساب';

  @override
  String get devicesPairCodeExpires => 'صالح حتى';

  @override
  String get accAddDevice => 'إضافة جهاز';

  @override
  String get devicesTitle => 'أجهزتي';

  @override
  String get devicesEmpty =>
      'لا أجهزة مقترنة (لم يسجل هذا الجهاز الدخول برمز اقتران، أو الخادم قديم)';

  @override
  String devicesLoadFail(Object e) {
    return 'فشل التحميل: $e';
  }

  @override
  String get devicesUnsupported => 'الخادم قديم جدًا؛ إدارة الأجهزة غير مدعومة';

  @override
  String get deviceCurrent => 'الحالي';

  @override
  String deviceLastUsed(Object t) {
    return 'آخر نشاط: $t';
  }

  @override
  String get deviceRevoke => 'إلغاء';

  @override
  String get deviceRevokeTitle => 'إلغاء جلسة الجهاز';

  @override
  String get deviceRevokeBody =>
      'بعد الإلغاء تتوقف المزامنة على ذلك الجهاز فورًا؛ وستمسح بياناته المحلية (بما فيها الصور والمفاتيح) تلقائيًا عند اتصاله القادم (غير قابل للتراجع). يجب أن يتصل الجهاز ليتم المسح.';

  @override
  String get deviceRevokeCurrentBody =>
      'هذا هو الجهاز الحالي! بعد الإلغاء تتوقف المزامنة وستمسح جميع البيانات المحلية (بما فيها الصور والمفاتيح) عند الاتصال القادم (غير قابل للتراجع). تأكد من عدم الحاجة لأي بيانات محلية.';

  @override
  String get deviceRevoked => 'أُلغي الجهاز';

  @override
  String get deviceRevokeCurrentDone =>
      'أُلغي الجهاز الحالي — ستمسح البيانات المحلية عند المزامنة القادمة؛ أعد الاقتران للمتابعة';

  @override
  String get syncLocked => 'مقفل';

  @override
  String get syncSessionRevoked =>
      'أُلغي هذا الجهاز عن بُعد — مُسحت البيانات المحلية؛ أعد الاقتران أو سجّل الدخول مجددًا';

  @override
  String get accRecoverTitle => 'استرداد رمز المزامنة';

  @override
  String get accRecoverBody =>
      'استرد رمز المزامنة عبر رمز يُرسل إلى بريدك المرتبط (يُبطل الرمز القديم؛ وتظل البيانات تتطلب عبارة المرور)';

  @override
  String get accRecoverSendCode => 'إرسال الرمز';

  @override
  String get accRecoverCodeHint => 'أدخل رمز الأرقام الستة من بريدك';

  @override
  String get accRecoverCodeSent => 'أُرسل الرمز (إن كان لذلك البريد حساب)';

  @override
  String get accRecoverSubmit => 'تحقق وأعد الإصدار';

  @override
  String get accRecoverDone =>
      'صُدر رمز جديد — أدخل عبارة المرور في الخطوة التالية';

  @override
  String get accEmailLoginWrongPass => 'كلمة المرور غير صحيحة، حاول مرة أخرى';

  @override
  String get accEmailLoginTitle => 'تسجيل الدخول عبر البريد الإلكتروني';

  @override
  String get accEmailLoginSend => 'إرسال رمز الاقتران';

  @override
  String get accEmailLoginBody =>
      'أدخل بريدك المرتبط؛ سيُرسل رمز اقتران (صالح 10 دقائق)';

  @override
  String get accEmailLoginCodeSent => 'تم إرسال الرمز؛ تحقق من بريدك الوارد';

  @override
  String get accEmailLoginCodeHint =>
      'رمز الاقتران من البريد (صالح لمدة 10 دقائق)';

  @override
  String get accEmailLoginStep2Body =>
      'أدخل رمز الاقتران من البريد وكلمة المرور الرئيسية';

  @override
  String get accLoginDone => 'تم تسجيل الدخول';

  @override
  String get accRecoverEntry => 'استرداد الرمز';

  @override
  String get accSwitchBody =>
      'تُمسح البيانات المحلية للحساب الحالي (الخادم سليم)؛ ثم يُضبط الحساب الجديد وتُستعاد مفاتيحه بعبارة المرور ويُزامن.';

  @override
  String get accSwitchTokenHint =>
      'رمز الحساب: يظهر مرة عند التسجيل، ويمكن نسخه من «إعدادات رمز الاقتران» على الجهاز القديم، أو جلبه بمسح QR الترحيل الخاص به';

  @override
  String get accSwitchPassHint => 'عبارة المرور الرئيسية لذلك الحساب';

  @override
  String get accSwitchDone => 'تم التبديل';

  @override
  String get accDelete => 'حذف الحساب';

  @override
  String get accDeletePassHint => 'أدخل كلمة المرور الرئيسية للتأكيد';

  @override
  String get accDeleteWrongPass => 'كلمة المرور الرئيسية غير صحيحة';

  @override
  String get accDeleteWarning =>
      'تحذير: ① تُحذف جميع بيانات هذا الحساب على الخادم (بيانات المزامنة / الصور / النسخ / المجموعات المشتركة) نهائيًا؛ ② تُصفّر الصلاحيات المشتراة (الخطة والمدة) بلا استرداد؛ ③ تُمسح البيانات والإعدادات المحلية أيضًا. الحذف رغم ذلك؟';

  @override
  String get accDeleteNoConfig => 'لا حساب مضبوط على هذا الجهاز';

  @override
  String get accDeleteDone => 'تم حذف الحساب؛ تمت إعادة تعيين الجهاز';

  @override
  String get accLock => 'قفل';

  @override
  String get accSignOutDone =>
      'تم الخروج: مُسحت البيانات المحلية على هذا الجهاز';

  @override
  String get wipeLocalConfirmNew =>
      'يمسح جميع البيانات والإعدادات المحلية ويعيد حالة التثبيت النظيف. بيانات الخادم لا تُمس. المتابعة؟';

  @override
  String get gateSwitchRecover => 'الاسترداد برمز الحساب (تبديل الحساب)';

  @override
  String get gateSwitchRecoverHint =>
      'معك رمز الحساب وكلمة المرور الرئيسية؟ استعد هذا الجهاز من الخادم مباشرة — دون إعادة ضبط.';

  @override
  String get gateNoRecoveryHint =>
      'لا مفتاح قابل للاسترداد على هذا الجهاز (الظرف المحلي وإعداد الخادم كلاهما مفقود)؛ لا تستطيع العبارة الفتح.';

  @override
  String get gateResetTitle => 'إعادة ضبط الجهاز';

  @override
  String get gateResetBody =>
      'يمسح كل البيانات والإعدادات المحلية ويعيد حالة التثبيت النظيف (الخادم سليم). لا مخرج سواه. إعادة الضبط؟';

  @override
  String get subCloudBackup => 'النسخ السحابي';

  @override
  String get accBadToken =>
      'رمز غير صالح أو الخادم غير قابل للوصول؛ تحقق من عنوان الخادم ورمز الحساب';

  @override
  String get accAdminTokenRejected =>
      'هذا رمز المدير (SYNC_TOKEN) ولا يصلح للدخول كحساب — استخدم رمز مستخدم (من وحدة التحكم/التسجيل)';

  @override
  String get quickCaptureTxn => 'إضافة قيد';

  @override
  String get quickCaptureItem => 'إضافة شيء';

  @override
  String get quickCaptureVault => 'إضافة مدخلة في الخزنة';

  @override
  String get placeFavAdd => 'إضافة مكان';

  @override
  String get clNew => 'قائمة جديدة';

  @override
  String get shareTreeOwnerScoped => 'مشاركة المالك';

  @override
  String get quickCaptureSchedule => 'إضافة موعد';

  @override
  String get quickCaptureHealthVisit => 'زيارة';

  @override
  String get quickCaptureHealthMetric => 'مؤشر';

  @override
  String get quickCaptureHealthMed => 'دواء';

  @override
  String get quickCaptureHealthExam => 'فحص';

  @override
  String get segBasic => 'الأساسيات';

  @override
  String get segDetail => 'التفاصيل';

  @override
  String get segExtra => 'المزيد';

  @override
  String get segLink => 'الروابط والتذكيرات';

  @override
  String get emptyTasksHint => 'تختفي بطاقة المهام هذه بعد أول سجل لك';

  @override
  String get importBillTask => 'استيراد فواتير';

  @override
  String get accStatusTitle => 'حالة الحساب';

  @override
  String get accAccountManage => 'إدارة الحساب';

  @override
  String get errAccNameEmpty => 'اسم الحساب مطلوب';

  @override
  String get errAccKindUnknown => 'نوع حساب غير معروف';

  @override
  String get errAccCurrencyUnknown => 'عملة غير معروفة (المجموعة المشتركة)';

  @override
  String get errAccNotFound => 'الحساب غير موجود أو محذوف';

  @override
  String get errAccTransferSame => 'يجب أن يختلف حسابا التحويل';

  @override
  String get errAccAmountPositive => 'يجب أن يكون المبلغ موجبًا';

  @override
  String get errAccToAmountPositive => 'يجب أن يكون المبلغ المستلم موجبًا';

  @override
  String get errTxnKindInvalid => 'يجب أن يكون مصروفًا أو إيرادًا';

  @override
  String get errTxnAmountPositiveInt =>
      'يجب أن يكون المبلغ عددًا صحيحًا موجبًا (بالسنت)';

  @override
  String get errTxnRefMissing => 'الدفتر/الفئة مطلوب';

  @override
  String get errBookNameEmpty => 'اسم الدفتر مطلوب';

  @override
  String get errCatNameEmpty => 'اسم الفئة مطلوب';

  @override
  String get errCatKindInvalid => 'يجب أن يكون نوع الفئة مصروفًا أو إيرادًا';

  @override
  String get errShareConflictAncestor =>
      'هذا العنصر مشمول بنطاق مشاركة أعلى (نطاق/فئة) — أزل المشاركة الأعلى أولًا';

  @override
  String get errHibpKeyInvalid =>
      'مفتاح HIBP غير صالح (تحقق من الاشتراك والمفتاح)';

  @override
  String get errHibpRateLimited => 'تجاوزت حد طلبات HIBP — حاول لاحقًا';

  @override
  String errHibpQueryFailed(Object status) {
    return 'فشل البحث في التسريبات (HTTP $status)';
  }

  @override
  String errHibpPasswordCheckFailed(Object status) {
    return 'فشل فحص كلمة المرور (HTTP $status)';
  }

  @override
  String get errHibpEmailInvalid => 'تنسيق بريد غير صالح';

  @override
  String errKitContactsRange(Object max) {
    return 'يجب أن يتراوح عدد جهات الاتصال بين 1 و$max';
  }

  @override
  String get errKitSlotDuplicate =>
      'خانات جهات الاتصال مكررة — عدّلها وأعد المحاولة';

  @override
  String get errKitConfigUnavailable =>
      'الإعداد المحلي غير متاح (المفتاح مقفل أو غير مضبوط)';

  @override
  String get errFcDirectionUnknown => 'يجب أن يكون الاتجاه مصروفًا أو إيرادًا';

  @override
  String get errFcAmountPositive =>
      'يجب أن يكون المبلغ عددًا صحيحًا موجبًا (بالسنت)';

  @override
  String get errFcDateFormat => 'يجب أن يكون التاريخ بصيغة yyyy-MM-dd';

  @override
  String get errFcRepeatUnknown => 'تكرار غير معروف';

  @override
  String get errFcUntilFormat => 'يجب أن يكون نهاية التكرار بصيغة yyyy-MM-dd';

  @override
  String get errFcUntilBeforeDate =>
      'لا يمكن أن تسبق نهاية التكرار التاريخ المتوقع';

  @override
  String get errFcCertaintyUnknown => 'مستوى يقين غير معروف';

  @override
  String get trashDomainForecast => 'الميزانية';

  @override
  String get ledgerSegBudget => 'الميزانية';

  @override
  String get quickCaptureForecast => 'إضافة توقع';

  @override
  String get fcHint =>
      'التوقعات تقديرات فقط وقد تختلف عن الواقع؛ ولا تُسجل تلقائيًا كمعاملات أبدًا.';

  @override
  String get fcPeriodTitle => 'المتوقع هذه الفترة';

  @override
  String get fcExpectedNet => 'الصافي المتوقع';

  @override
  String get fcProjectionTitle => 'إسقاط الرصيد';

  @override
  String get fcScenarioConservative => 'متحفظ';

  @override
  String get fcScenarioNeutral => 'محايد';

  @override
  String get fcScenarioOptimistic => 'متفائل';

  @override
  String fcLowestAt(Object date, Object amount) {
    return 'الأدنى $date · $amount';
  }

  @override
  String fcShortfall(Object date, Object amount) {
    return 'عجز متوقع بمقدار $amount في $date — الالتزامات الثابتة قد تتجاوز رصيدك';
  }

  @override
  String fcHorizonDays(Object n) {
    return '$n الأيام القادمة';
  }

  @override
  String get fcGroupExpired => 'منتهية';

  @override
  String fcGroupSoonDays(Object n) {
    return '$n الأيام القادمة';
  }

  @override
  String get fcGroupPeriod => 'هذه الفترة';

  @override
  String get fcGroupLater => 'لاحقًا';

  @override
  String get fcCertaintyCommitted => 'ثابت';

  @override
  String get fcCertaintyLikely => 'مرجح';

  @override
  String get fcCertaintyPossible => 'محتمل';

  @override
  String get fcRepeatNone => 'مرة واحدة';

  @override
  String get fcRepeatWeekly => 'أسبوعي';

  @override
  String get fcRepeatMonthly => 'شهري';

  @override
  String get fcRepeatQuarterly => 'ربع سنوي';

  @override
  String get fcRepeatYearly => 'سنوي';

  @override
  String get fcFormNew => 'توقع جديد';

  @override
  String get fcFormEdit => 'تعديل التوقع';

  @override
  String get fcFieldAmount => 'المبلغ (يوان)';

  @override
  String get fcFieldCategory => 'الفئة';

  @override
  String get fcCategoryUnset => 'غير مصنف';

  @override
  String get fcFieldExpectedDate => 'التاريخ المتوقع';

  @override
  String get fcFieldRepeat => 'التكرار';

  @override
  String get fcFieldRepeatUntil => 'التكرار حتى';

  @override
  String get fcRepeatUntilUnset => 'بلا تاريخ نهاية';

  @override
  String get fcFieldCertainty => 'درجة التأكد';

  @override
  String get fcFieldAccount => 'الحساب';

  @override
  String get fcAccountUnset => 'غير محدد';

  @override
  String get fcFieldNote => 'ملاحظة';

  @override
  String get fcAmountInvalid => 'يجب أن يكون المبلغ عددًا موجبًا';

  @override
  String get fcFixedHint =>
      'المصروفات الثابتة تتكرر شهريًا عادة — التكرار الشهري هو الأنسب';

  @override
  String get fcDeleteTitle => 'حذف التوقع';

  @override
  String get fcDeleteConfirm => 'سينتقل إلى السلة ويمكن استعادته في أي وقت.';

  @override
  String get fcDetailTitle => 'تفاصيل التوقع';

  @override
  String get fcNextOccurrence => 'التكرار القادم';

  @override
  String get fcRecordNow => 'سجّل الآن';

  @override
  String get fcRecordHint =>
      'يملأ نموذج المعاملة مسبقًا — لا يُسجل شيء حتى تؤكد.';

  @override
  String get fcEmpty =>
      'لا توقعات بعد. انقر + لإضافة الإيجار والراتب والمكافآت وغيرها.';

  @override
  String get fcPurge => 'مسح المنتهية';

  @override
  String fcPurgeDone(Object n) {
    return 'مُسح $n';
  }

  @override
  String get fcPurgeNone => 'لا شيء منتهٍ';

  @override
  String get fcExpiredTag => 'منتهٍ (غير مسجل)';

  @override
  String get errVisitDateFormat => 'يجب أن يكون تاريخ الزيارة بصيغة yyyy-MM-dd';

  @override
  String get errVisitFollowupDateFormat =>
      'يجب أن يكون تاريخ المتابعة بصيغة yyyy-MM-dd';

  @override
  String get errMetricDateFormat => 'يجب أن يكون تاريخ القياس بصيغة yyyy-MM-dd';

  @override
  String get errMetricTypeEmpty => 'نوع المؤشر مطلوب';

  @override
  String get errMetricValueEmpty => 'القيمة مطلوبة';

  @override
  String errMedTimesCount(Object max) {
    return 'يجب أن تكون الجرعات اليومية من 1 إلى $max';
  }

  @override
  String get errMedTimeFormat => 'يجب أن يكون الوقت بصيغة HH:mm';

  @override
  String get errMedStartDateFormat =>
      'يجب أن يكون تاريخ البدء بصيغة yyyy-MM-dd';

  @override
  String get errMedEndDateFormat =>
      'يجب أن يكون تاريخ الانتهاء بصيغة yyyy-MM-dd';

  @override
  String get errMedEndBeforeStart =>
      'لا يمكن أن يسبق تاريخ الانتهاء تاريخ البدء';

  @override
  String get errExamDateFormat => 'يجب أن يكون تاريخ الفحص بصيغة yyyy-MM-dd';

  @override
  String get errExamKindEmpty => 'نوع الفحص مطلوب';

  @override
  String get errItemKindEmpty => 'النوع مطلوب';

  @override
  String get errItemRefEmpty => 'الشيء مطلوب';

  @override
  String get errItemNameEmpty => 'اسم الشيء مطلوب';

  @override
  String get errItemCategoryEmpty => 'الفئة مطلوبة';

  @override
  String get errItemQuantityMin => 'يجب أن تكون الكمية ≥ 1';

  @override
  String get errItemReturnDaysMin => 'يجب أن تكون أيام الإرجاع/التجربة ≥ 1';

  @override
  String get errItemStatusEmpty => 'الحالة مطلوبة';

  @override
  String get errItemNotFound => 'الشيء غير موجود أو محذوف';

  @override
  String get errEventTypeEmpty => 'نوع الحدث مطلوب';

  @override
  String get errEventDateFormat => 'يجب أن يكون التاريخ بصيغة yyyy-MM-dd';

  @override
  String get errEventReturnDateFormat =>
      'يجب أن يكون تاريخ الإرجاع المتوقع بصيغة yyyy-MM-dd';

  @override
  String get errIcatNameEmpty => 'اسم الفئة مطلوب';

  @override
  String get errIcatKindEmpty => 'النوع مطلوب';

  @override
  String get errSchTitleEmpty => 'العنوان مطلوب';

  @override
  String get errSchDateFormat => 'يجب أن يكون التاريخ بصيغة yyyy-MM-dd';

  @override
  String get errSchTimeFormat => 'يجب أن يكون الوقت بصيغة HH:mm';

  @override
  String get errSchKindUnknown => 'نوع غير معروف';

  @override
  String get errSchRepeatUnknown => 'تكرار غير معروف';

  @override
  String get errVltSiteEmpty => 'الاسم مطلوب';

  @override
  String get errVltUserEmpty => 'الحساب مطلوب';

  @override
  String get errVltSecretEmpty => 'السر/الرقم مطلوب';

  @override
  String get errVltTypeUnknown => 'نوع إدخال غير معروف';

  @override
  String get errVltTotpBase32 => 'يجب أن يكون سر TOTP بصيغة Base32';

  @override
  String get errMkPassSet =>
      'عبارة المرور الرئيسية مضبوطة مسبقًا (استخدم تغيير العبارة)';

  @override
  String get errMkPassUnset => 'لم تُضبط عبارة المرور الرئيسية بعد';

  @override
  String get errMkUnavailable =>
      'التشفير غير جاهز — استعد بعبارة المرور الرئيسية';

  @override
  String get errGkInviteBad => 'رمز الدعوة غير صحيح أو الظرف تالف';

  @override
  String get errGkEnvelopeBad =>
      'تعذر فتح ظرف المجموعة (المفتاح غير مطابق أو لست مستلمًا)';

  @override
  String get errGkContentBad => 'محتوى ظرف المجموعة غير صالح';

  @override
  String get errCbKeyUnavailable =>
      'التشفير غير جاهز (استعد بعبارة المرور أولًا)';

  @override
  String get errCbFormatBad => 'تنسيق محتوى النسخة الاحتياطية غير مطابق';

  @override
  String get errNetUnreachable =>
      'تعذّر الوصول إلى الخادم. تحقّق من اتصال الشبكة وعنوان الخادم. إذا استمر الخطأ بعد تثبيت التطبيق مباشرة، فاسمح له بالوصول إلى الشبكة في إعدادات النظام (البيانات اللاسلكية / الشبكة المحلية) وأعد المحاولة.';

  @override
  String get errMedNameEmpty => 'اسم الدواء مطلوب';

  @override
  String get errMemberNameEmpty => 'لا يمكن أن يكون اسم العضو فارغًا';

  @override
  String get errGkPhotoFekFail =>
      'فشل فك مفتاح الصورة (المفتاح المحلي غير مطابق) — استعد المفاتيح قبل المشاركة';

  @override
  String get errSyncNotConfigured => 'قم أولًا بتكوين عنوان الخادم والرمز';

  @override
  String get errE2eeAlreadyEnabled =>
      'التشفير الطرفي مفعّل بالفعل على الخادم — انقر «إلغاء القفل بعبارة المرور الرئيسية» وأدخل العبارة الأصلية. إعادة التفعيل ستنشئ مفتاحًا جديدًا وتجعل البيانات القديمة غير قابلة للقراءة';

  @override
  String get errE2eeLocalDataNoEnvelope =>
      'يحتوي هذا الجهاز على بيانات مشفرة بمفتاح قديم، لكن لا يوجد على الخادم مظروف مفتاح مطابق. إعادة التفعيل ستجعلها غير قابلة للقراءة نهائيًا. اتصل بالخادم الأصلي (بدّل الحساب + العبارة الأصلية) أو اختر «مسح البيانات المحلية»';

  @override
  String get errE2eeOtherDeviceEnabled =>
      'جهاز آخر فعّل التشفير الطرفي أولًا. انقر «إلغاء القفل بعبارة المرور الرئيسية» واستخدم العبارة الأصلية — إعادة التفعيل ستتلف البيانات القديمة';

  @override
  String get errE2eeEnvelopeMissing =>
      'لا يوجد مظروف مفتاح على الخادم (فعّله أولًا على الجهاز الأصلي)';

  @override
  String get errE2eeEnvelopeIncomplete =>
      'مظروف مفتاح الخادم غير مكتمل (wrapped_dek مفقود)';

  @override
  String get errE2eeRecoveryUnsupported =>
      'إصدار الخادم لا يدعم رموز الاسترداد — حدّث الخادم أولًا';

  @override
  String get errE2eeRecoveryEnvelopeMissing =>
      'لا يوجد مظروف رمز استرداد على الخادم (أنشئه أولًا على الجهاز الأصلي)';

  @override
  String get errE2eeRecoveryEnvelopeIncomplete =>
      'مظروف الاسترداد على الخادم غير مكتمل (wrapped_dek مفقود)';

  @override
  String get errE2eeNoLocalRecoveryEnvelope =>
      'لا يوجد مظروف استرداد على هذا الجهاز';

  @override
  String get errE2eeKeyMismatchServer =>
      'المفتاح المحلي لا يطابق مظروف الخادم ولا يمكن للعبارة فك تشفيره. تم تعطيل المفتاح المحلي القديم؛ افتح القفل بعبارة المرور الرئيسية الحالية للخادم أو استخدم رمز استرداد';

  @override
  String get errE2eePassWrong =>
      'عبارة المرور غير صحيحة (جرّبنا أيضًا مظروف الخادم). إذا غيّرتها مؤخرًا على جهاز آخر فأدخل الأحدث؛ إن استمر الفشل تحقق من الشبكة وأعد المحاولة';

  @override
  String get errE2eeLockedHint =>
      'مقفل — أدخل عبارة المرور الرئيسية لفتح القفل والمزامنة تلقائيًا';

  @override
  String get errE2eeDecryptMismatch =>
      'فشل فك التشفير: المفتاح المحلي لا يطابق نص الخادم المشفر — على جهاز جديد أو بعد إعادة التثبيت استخدم «إلغاء القفل بعبارة المرور الرئيسية»';

  @override
  String get errGroupKeyEnvelopeMissing =>
      'مظروف مفتاح المجموعة مفقود على هذا الجهاز — انضم مجددًا برمز دعوة';

  @override
  String errGroupMemberKeysMissing(String count) {
    return 'مفاتيح هوية الأعضاء العامة مفقودة ($count) — أُلغيت التدوير';
  }

  @override
  String get errGroupMemberKeysUnavailable =>
      'تعذر جلب مفاتيح الأعضاء العامة — التدوير غير متاح';

  @override
  String get errGroupInviteEnvelopeMissing => 'الدعوة تفتقد مظروف المفتاح';

  @override
  String get errGroupKeyNotReady =>
      'انضممت إلى المجموعة لكن مفتاح المجموعة لم يجهز بعد';

  @override
  String get errGroupKeyUnavailable =>
      'مفتاح المجموعة غير متاح — أعد دخول المجموعة';

  @override
  String get errSubCategoryCreateFailed => 'فشل إنشاء الفئة';

  @override
  String get errGkInviteNoEnvelope =>
      'الدعوة بلا ظرف مفتاح — اطلب من مالك المجموعة إنشاء دعوة جديدة';

  @override
  String get errGkJoinKeysPending =>
      'انضممت إلى المجموعة، لكن مفتاحها لم يجهز بعد — أعد المزامنة أو اطلب من المالك تدوير المفتاح وإعادة الدعوة';

  @override
  String get errGkRotateMembersMissing =>
      'بعض الأعضاء بلا مفتاح عام للهوية؛ أُلغي التدوير — اطلب منهم إكمال إعداد المفاتيح أولًا';

  @override
  String get forgetTitle => 'ملاحظات عابرة';

  @override
  String get forgetLocalOnly => 'هذا الجهاز فقط';

  @override
  String get forgetHint => 'سجّل بسرعة — تحترق عند الاستحقاق…';

  @override
  String get forgetAdd => 'تدوين (مدة افتراضية)';

  @override
  String get forgetOptions => 'خيارات الملاحظة';

  @override
  String get forgetDirectionLabel => 'الاتجاه';

  @override
  String get forgetDirNone => 'بلا';

  @override
  String get forgetDirOut => 'أعرته';

  @override
  String get forgetDirIn => 'استعرته';

  @override
  String get forgetAmountLabel => 'المبلغ (اختياري)';

  @override
  String get forgetAmountInvalid => 'مبلغ غير صالح';

  @override
  String get forgetNeedContent => 'اكتب شيئًا أولًا';

  @override
  String get forgetSave => 'حفظ';

  @override
  String get forgetTtlLabel => 'الاحتفاظ لمدة';

  @override
  String forgetTtlDays(Object days) {
    return '$days يوم';
  }

  @override
  String get forgetTtlCustom => 'مخصص';

  @override
  String forgetTtlCustomLabel(Object max) {
    return 'الأيام (1-$max)';
  }

  @override
  String forgetTtlInvalid(Object max) {
    return 'يجب أن تكون الأيام بين 1 و$max';
  }

  @override
  String get forgetSaveOptions => 'حفظ الخيارات';

  @override
  String get forgetEmpty => 'لا شيء معلق — دوّن سطرًا؛ يحترق عند الاستحقاق';

  @override
  String get forgetBurnToday => 'يحترق اليوم';

  @override
  String get forgetBurnTomorrow => 'يحترق غدًا';

  @override
  String forgetBurnInDays(Object days) {
    return 'بقي $days يوم';
  }

  @override
  String get forgetBurnNow => 'يحترق الآن';

  @override
  String get forgetSettleTooltip => 'تسوية (احرق الآن)';

  @override
  String get forgetBurned => 'احترقت';

  @override
  String forgetAdded(Object days) {
    return 'دُوّن — يحترق بعد $days يوم';
  }

  @override
  String get vltTypePasskey => 'مفتاح مرور';

  @override
  String get vltSitePasskey => 'موقع أو خدمة';

  @override
  String get vltFieldRecovery => 'رموز الاسترداد (اختياري)';

  @override
  String get vltAuthenticator => 'مفتاح المرور محفوظ في';

  @override
  String get vltAuthIcloud => 'سلسلة مفاتيح iCloud';

  @override
  String get vltAuthBrowser => 'متصفح أو هاتف';

  @override
  String get vltAuthHardware => 'مفتاح أمان عتادي';

  @override
  String get vltAuthManager => 'مدير كلمات المرور';

  @override
  String get vltAuthOther => 'أخرى';

  @override
  String get accE2eeIgnoreBtn => 'تجاهل البيانات القديمة';

  @override
  String get placeKindName => 'الأماكن';

  @override
  String get placeAddAction => 'إضافة مكان';

  @override
  String get placeEmpty =>
      'لا أماكن محفوظة بعد — مطاعم، أماكن مميزة، أي مكان تحبه';

  @override
  String get placeGroupUngrouped => 'بلا مجموعة';

  @override
  String get placeFormAdd => 'إضافة مكان';

  @override
  String get placeFormEdit => 'تعديل المكان';

  @override
  String get placeFieldName => 'اسم المكان';

  @override
  String get placeFieldNote => 'ملاحظة (اختياري)';

  @override
  String get placeFieldGroup => 'المجموعة (اختياري)';

  @override
  String get placeAdded => 'حُفظ';

  @override
  String get placeUpdated => 'حُدّث';

  @override
  String get placeDeleted => 'حُذف';

  @override
  String placeDeleteConfirm(Object name) {
    return 'حذف «$name»؟';
  }

  @override
  String get placeDeleteImpact =>
      'يُزال هذا المفضل فقط؛ وبقية البيانات لا تتأثر.';

  @override
  String get clPageTitle => 'قوائم التحقق';

  @override
  String get clCreate => 'قائمة جديدة';

  @override
  String get clPresetSection => 'قوائم جاهزة';

  @override
  String get clMySection => 'قوائمي';

  @override
  String get clMyEmpty =>
      'لا قوائم خاصة بعد — تجهيز سفر، مراجعة مشروع… أنشئ بالأسفل';

  @override
  String clSubtitle(Object n) {
    return '$n بندًا';
  }

  @override
  String clSubtitleRich(Object n) {
    return '$n بندًا · مع ملاحظات الاستخدام';
  }

  @override
  String get clCreateTitle => 'قائمة جديدة';

  @override
  String clEditTitle(Object t) {
    return 'تعديل «$t»';
  }

  @override
  String get clFieldTitle => 'عنوان القائمة';

  @override
  String get clFieldItem => 'البند';

  @override
  String get clFieldDetail => 'ملاحظة (اختياري — الطريقة / تنبيهات)';

  @override
  String get clAddItem => 'إضافة بند';

  @override
  String get clEdit => 'تعديل القائمة';

  @override
  String get clResetChecks => 'تصفير التحديد';

  @override
  String get clResetDone => 'صُفّرت — جاهزة للجولة القادمة';

  @override
  String get clCreated => 'أُنشئت القائمة';

  @override
  String get clSaved => 'حُفظت القائمة';

  @override
  String get clGone => 'القائمة غير موجودة (ربما حُذفت)';

  @override
  String get clErrTitleEmpty => 'العنوان لا يمكن أن يكون فارغًا';

  @override
  String get clErrNoItems => 'يلزم بند واحد على الأقل';

  @override
  String get placeFieldAddress => 'العنوان (اختياري)';

  @override
  String get placeFieldAddressHint => 'مثل شارع تشونغشان 88 (انقر للتنقل)';

  @override
  String get placeFieldCoord => 'الإحداثيات (اختياري)';

  @override
  String get placeFieldCoordHint =>
      'الصق رابط مشاركة خريطة أو إحداثيات، مثل 39.9042, 116.4074';

  @override
  String get albumTitle => 'المكتبة';

  @override
  String get albumEmpty =>
      'لا شيء بعد — انقر + للإضافة (صورة / فيديو / صوت / ملف، بتشفير من الطرف إلى الطرف)';

  @override
  String get albumAddPhoto => 'إضافة تذكار';

  @override
  String get albumRecStart => 'بدء التسجيل';

  @override
  String get albumRecRunning => 'يجري التسجيل… انقر «إيقاف» للحفظ';

  @override
  String get albumRecHint =>
      'التسجيل يُشفّر ويُحفظ في التذكارات (مرئي فقط على هذا الجهاز والأجهزة المتزامنة)';

  @override
  String get albumFormatsHint =>
      'الملفات: PDF / Word / Excel / PPT / TXT / Markdown / CSV / JSON / ZIP؛ الصوت والفيديو: MP3 / M4A / WAV / MP4 / MOV وأكثر؛ حتى 128MB لكل منها، بتشفير من الطرف إلى الطرف';

  @override
  String get attachSectionTitle => 'المرفقات (مشفرة من الطرف إلى الطرف)';

  @override
  String get attachOcrHint =>
      'انقر على صورة لمعاينتها — التعرف على النص متاح في المعاينة';

  @override
  String get attachAddPhoto => 'صورة';

  @override
  String get attachAddVideo => 'فيديو';

  @override
  String get attachAddRec => 'صوت';

  @override
  String get attachAddFile => 'ملف';

  @override
  String get attachAdd => 'إضافة مرفق';

  @override
  String get attachOpen => 'فتح';

  @override
  String attachBadType(Object ext) {
    return 'النوع .$ext غير مدعوم (مدعوم: PDF/Office/TXT/ZIP وغيرها)';
  }

  @override
  String get attachRec => 'تسجيل';

  @override
  String get attachRecStop => 'إيقاف';

  @override
  String get attachMicDenied =>
      'رُفض إذن المايكروفون (اسمح به من إعدادات النظام وأعد المحاولة)';

  @override
  String get attachVideo => 'فيديو';

  @override
  String get attachTooLarge =>
      'الملف يتجاوز حد 128MB (اختر مقطعًا أقصر أو اضغطه)';

  @override
  String get videoSourceTitle => 'اختر مصدر الفيديو';

  @override
  String get videoSourceRecord => 'تسجيل فيديو';

  @override
  String get videoSourceFromGallery => 'من المعرض';

  @override
  String get videoSourceFilter => 'ملفات الفيديو';

  @override
  String mapOpenIn(Object a) {
    return 'افتح «$a» في الخرائط';
  }

  @override
  String get mapOpenFailed => 'فشل فتح الخرائط (التطبيق غير مثبت؟)';

  @override
  String get mapAmap => 'خرائط Amap';

  @override
  String get mapBaidu => 'خرائط Baidu';

  @override
  String get mapApple => 'خرائط Apple';

  @override
  String get mapGoogle => 'خرائط Google';

  @override
  String get notifyTapStopBell => 'انقر هذا الإشعار لإيقاف الجرس';

  @override
  String get rebootHintTitle => 'حول التذكيرات بعد إعادة التشغيل';

  @override
  String get rebootHintBody =>
      'بعض الأنظمة (مثل شاومي/ريدمي) تمنع التطبيقات من البدء تلقائيًا بعد إعادة التشغيل، فقد تتوقف التذكيرات المجدولة عن الإشعار أو الرنين. إن حدث ذلك اسمح بالبدء التلقائي لهذا التطبيق من إعدادات النظام لتستعيد. وما لم تُعد تشغيل الهاتف تعمل التذكيرات طبيعيًا. الخيار لك.';

  @override
  String get clCopy => 'نسخ القائمة';

  @override
  String get clCopied => 'نُسخ إلى قوائمي — أعد التسمية كما تشاء';

  @override
  String get clCopySuffix => ' (نسخة)';

  @override
  String get clExpandAll => 'توسيع الكل';

  @override
  String get clCollapseAll => 'طي الكل';

  @override
  String get clResetPreset => 'استعادة الجاهزة';

  @override
  String get clResetPresetConfirm =>
      'تُستعاد هذه القائمة فقط: يعود العنوان والبنود إلى وضع المصنع؛ وتُلغى التحديدات وتعديلاتك الحالية.';

  @override
  String get overviewIncomeStructure => 'هيكل الإيرادات';

  @override
  String get overviewExpenseLayers => 'طبقات المصروف';

  @override
  String get overviewFixedExpense => 'المصروفات الثابتة';

  @override
  String get overviewVariableExpense => 'المصروفات المتغيرة';

  @override
  String get overviewFixedTag => 'ثابت';

  @override
  String get overviewTrend => 'الاتجاهات';

  @override
  String get overviewCashFlow => 'التدفق النقدي';

  @override
  String get overviewNetWorth => 'صافي الثروة';

  @override
  String get accountsAssets => 'الأصول';

  @override
  String get accountsLiabilities => 'الالتزامات';

  @override
  String get kindCounterparty => 'الطرف الآخر';

  @override
  String get ledgerSegOverview => 'النظرة العامة';

  @override
  String get ledgerSegDetail => 'التفاصيل';

  @override
  String get ledgerSegAccounts => 'الحسابات';

  @override
  String get filterBooks => 'الدفاتر';

  @override
  String get filterAccounts => 'الحسابات';

  @override
  String get filterPeriodWeek => 'أسبوع';

  @override
  String get filterPeriodMonth => 'شهر';

  @override
  String get filterPeriodQuarter => 'ربع سنة';

  @override
  String get filterPeriodYear => 'سنة';

  @override
  String get bookHidden => 'مخفي';

  @override
  String get bookShow => 'إظهار';

  @override
  String get bookHide => 'إخفاء';

  @override
  String get accHidden => 'مخفي';

  @override
  String get accShow => 'إظهار';

  @override
  String get accHide => 'إخفاء';

  @override
  String get bookClosed => 'مغلق';

  @override
  String get prefWeekStart => 'الأسبوع يبدأ يوم';

  @override
  String get prefWeekStartMon => 'الاثنين';

  @override
  String get prefWeekStartSun => 'الأحد';

  @override
  String get admCancel => 'إلغاء';

  @override
  String get admCopy => 'نسخ';

  @override
  String get admOk => 'موافق';

  @override
  String get admUserEmail => 'البريد الإلكتروني';

  @override
  String get formDiscardChangesHint =>
      'في هذا النموذج تغييرات غير محفوظة. تجاهلها؟';

  @override
  String get formDiscardChangesConfirm => 'تجاهل';

  @override
  String get categoryTier1 => 'الفئة';

  @override
  String get hierarchyCardTitle => 'توزيع مستويات الحاجات';

  @override
  String get categoryTier2 => 'فئة فرعية (اختيارية)';

  @override
  String get categoryTier2None => 'المستوى الرئيسي فقط';

  @override
  String get regConfiguring => 'يجري إعداد التشفير من الطرف إلى الطرف…';

  @override
  String get accStatusTierExpiry => 'صالح حتى';

  @override
  String get entTierNoExpiry => 'دائم';

  @override
  String get loginProgress => 'تسجيل الدخول…';

  @override
  String syncProgressBanner(Object count) {
    return 'مزامنة البيانات… (نُزّل $count صفًا)';
  }

  @override
  String get helpDataCollectionTitle => 'جمع المعلومات الشخصية';

  @override
  String get helpDataSharingTitle => 'المشاركة مع الجهات الخارجية';

  @override
  String get helpPermissionsTitle => 'أذونات النظام';

  @override
  String get helpDisclaimerTitle => 'إخلاء المسؤولية';

  @override
  String get helpDcCollectGroup => 'المعلومات التي نجمعها';

  @override
  String get helpDcNotCollectGroup => 'المعلومات التي لا نجمعها أبدًا';

  @override
  String get helpDcLogsGroup => 'السجلات (تدوير 30 يومًا)';

  @override
  String get helpDcRowEmail => 'البريد الإلكتروني';

  @override
  String get helpDcRowEmailP =>
      'التسجيل والتحقق عند تسجيل الدخول واستعادة الحساب وإشعارات الخدمة';

  @override
  String get helpDcRowUsage => 'الاستخدام (بايتات التخزين / عدد الصفوف)';

  @override
  String get helpDcRowUsageP => 'إدارة الحصص وعرض الاستخدام';

  @override
  String get helpDcRowActive => 'آخر نشاط';

  @override
  String get helpDcRowActiveP => 'تشغيل الخدمة وحساب فترة انتظار حقيبة الطوارئ';

  @override
  String get helpDcRowDevice => 'منصة الجهاز واسمه';

  @override
  String get helpDcRowDeviceP => 'إدارة الأجهزة (يظهر في «أجهزتي»)';

  @override
  String get helpDcRowProfile => 'الاسم المستعار والصورة الرمزية';

  @override
  String get helpDcRowProfileP =>
      'التعرف بين أعضاء المجموعة العائلية (مخزّنة بتشفير من الطرف إلى الطرف)';

  @override
  String get helpDcRowOcr => 'ملاحظات جودة التعرف';

  @override
  String get helpDcRowOcrP =>
      'فقط عندما ترسل رسالة الملاحظات بنفسك — المستندات المرفقة تُستخدم فقط لتحسين التعرف';

  @override
  String get helpDcNoContent => 'محتوى بياناتك';

  @override
  String get helpDcNoContentP =>
      'مشفّر من الطرف إلى الطرف — لا يستطيع الخادم قراءته';

  @override
  String get helpDcNoContacts => 'جهات الاتصال / الموقع / معلومات الصور';

  @override
  String get helpDcNoContactsP => 'لا تُجمع أو تُرسل أبدًا';

  @override
  String get helpDcNoTrackers => 'معرّفات الإعلانات / معرّفات الجهاز';

  @override
  String get helpDcNoTrackersP => 'لا تُجمع أبدًا';

  @override
  String get helpDcNoBehavior => 'تتبّع السلوك / تدفقات النقر';

  @override
  String get helpDcNoBehaviorP => 'لا تُجمع أبدًا؛ بدون تحليلات خارجية';

  @override
  String get helpDcRowLog => 'عنوان IP ومسار الطلب';

  @override
  String get helpDcRowLogP =>
      'لاستكشاف أخطاء الأمان فقط؛ يُحذف تلقائيًا بعد 30 يومًا';

  @override
  String get helpDcRequired => 'ضروري';

  @override
  String get helpDcOptional => 'اختياري';

  @override
  String get helpDcFooter =>
      'أُعدّت هذه القائمة وفقًا للمادة 17 من قانون حماية المعلومات الشخصية الصيني. التفاصيل في سياسة الخصوصية.';

  @override
  String get helpDsIntro =>
      'باستثناء الحالات التالية، لا نكشف معلوماتك الشخصية لأي جهة خارجية.';

  @override
  String get helpDsMail => 'إرسال البريد (Aliyun)';

  @override
  String get helpDsMailP =>
      'الغرض: إرسال رموز التحقق ورموز الاقتران وإشعارات حقيبة الطوارئ. المشترك: عنوان بريد المستلم. نستخدم Aliyun DirectMail كقناة إرسال.';

  @override
  String get helpDsPay => 'مزوّدو الدفع (Apple / Google / Paddle)';

  @override
  String get helpDsPayP =>
      'الغرض: معالجة مدفوعات الاشتراك. المشترك: معلومات الطلب (وليس محتوى بياناتك أبدًا). تُعالج الدفعة مباشرة لدى المزوّد؛ ولا نخزّن بيانات الدفع.';

  @override
  String get helpDsNoSell => 'لا بيع للبيانات';

  @override
  String get helpDsNoSellP => 'لا نبيع بياناتك الشخصية ولا نتاجر بها أبدًا.';

  @override
  String get helpDsNoAds => 'بلا إعلانات';

  @override
  String get helpDsNoAdsP =>
      'بلا إعلانات، وبلا أدوات تحليل خارجية، وبلا تتبّع سلوك.';

  @override
  String get helpDsNoTrain => 'لا تدريب للنماذج';

  @override
  String get helpDsNoTrainP =>
      'بياناتك مشفّرة من الطرف إلى الطرف؛ لا نستطيع الوصول إليها، فمن باب أولى ألا تُستخدم لتدريب النماذج.';

  @override
  String get helpPermCamera => 'الكاميرا (التقاط صورة)';

  @override
  String get helpPermCameraP =>
      'فقط عند التقاط صورة كمرفق — وليس أبدًا في الخلفية.';

  @override
  String get helpPermPhotos => 'مكتبة الصور (اختيار صورة)';

  @override
  String get helpPermPhotosP =>
      'عند إضافة مرفقات — الصور التي تختارها فقط، وليس فحصًا شاملًا أبدًا.';

  @override
  String get helpPermNotif => 'الإشعارات (تذكيرات المواعيد / الأدوية)';

  @override
  String get helpPermNotifP => 'تذكيرات محلية على الجهاز — دون أي اتصال شبكي.';

  @override
  String get helpPermNetwork => 'الشبكة (مزامنة البيانات)';

  @override
  String get helpPermNetworkP =>
      'يتصل بخادم المزامنة السحابية — للمزامنة والنسخ الاحتياطي المشفّرين من الطرف إلى الطرف.';

  @override
  String get helpPermBiometric => 'القياسات الحيوية (Face ID / البصمة)';

  @override
  String get helpPermBiometricP =>
      'يستدعي التحقق الحيوي من النظام فقط — لا يجمع التطبيق بيانات بصمة أو وجه ولا يخزّنها، ولا يتلقى سوى نتيجة نجاح/فشل؛ وتظل بيانات فتح القفل في التخزين الآمن للنظام.';

  @override
  String get helpPermFooter =>
      'هذه كل أذونات النظام التي يطلبها التطبيق. لا نطلب أبدًا: جهات الاتصال، أو الموقع في الخلفية، أو قراءة الحافظة في الخلفية.';

  @override
  String get helpDiscHealth => 'السجلات الصحية';

  @override
  String get helpDiscHealthP =>
      'ميزات الصحة تسجّل وتذكّر وتؤرشف الزيارات والأدوية والفحوصات فقط، ولا تقدّم استشارة طبية أو تشخيصًا أو علاجًا. استشر طبيبًا مرخّصًا لأي شأن صحي.';

  @override
  String get helpDiscSecurity => 'أمان البيانات';

  @override
  String get helpDiscSecurityP =>
      'بياناتك محمية بتشفير من الطرف إلى الطرف. احفظ عبارة المرور الرئيسية وعبارة الاسترداد جيدًا — عند فقدانهما لا يمكن استعادة البيانات من الخادم. صدّر نسخًا احتياطية بانتظام.';

  @override
  String get helpDiscAvail => 'توفر الخدمة';

  @override
  String get helpDiscAvailP =>
      'بياناتك تبقى افتراضيًا على جهازك؛ وتعطل السحابة لا يؤثر على التسجيل أو العرض على هذا الجهاز. مسؤوليتنا عن الانقطاع محدودة بما دفعته خلال الأشهر الـ12 السابقة.';

  @override
  String get helpDiscUser => 'مسؤوليتك';

  @override
  String get helpDiscUserP =>
      'أنت مسؤول عن دقة البيانات التي تُدخلها. لا تستخدم التطبيق لتخزين محتوى غير قانوني.';

  @override
  String get helpDiscScope => 'نطاق إخلاء المسؤولية';

  @override
  String get helpDiscScopeP =>
      'إلى أقصى حد يسمح به القانون، لا نتحمل الأضرار غير المباشرة أو الأرباح الفائتة. فقدان البيانات بسبب نسيان عبارة المرور من خصائص التشفير من الطرف إلى الطرف ولا يخضع للتعويض.';

  @override
  String get helpDocBackupTitle => 'النسخ الاحتياطي والتصدير';

  @override
  String get helpDocBackupBody =>
      'يمكن تصدير جميع البيانات في أي وقت كملفات JSON/CSV على جهازك. البيانات السحابية مشفّرة من الطرف إلى الطرف ولا يستطيع الخادم قراءتها؛ الملفات المصدَّرة غير مشفّرة — احفظها في مكان آمن.';

  @override
  String get helpDocSubTitle => 'الاشتراك والحصة';

  @override
  String get helpDocSubBody =>
      'جميع البيانات تبقى افتراضيًا على جهازك — يعمل التطبيق فور تثبيته. تأتي المزامنة والنسخ الاحتياطي السحابي مع الاشتراك، بسعات تخزين متدرجة. تابع مستواك واستخدامك في إدارة → الاشتراك.';

  @override
  String storageRowsCountN(Object n) {
    return '$n سجلًا';
  }

  @override
  String get consentGateTitle => 'مرحبا بك في Abscondix';

  @override
  String get consentGatePrivacy => 'النقاط الرئيسية لسياسة الخصوصية';

  @override
  String get consentGateP1 =>
      'نجمع فقط بريدك الإلكتروني (للتسجيل) وبيانات وصفية للاستخدام — محتوى بياناتك مشفر على جهازك، لا يمكن للخادم قراءته';

  @override
  String get consentGateP2 =>
      'بلا إعلانات، بلا تتبع، بلا تحليلات خارجية، بلا بيع بيانات';

  @override
  String get consentGateP3 =>
      'يتضمن هذا التطبيق سجلات صحية (بيانات شخصية حساسة، يلزم موافقة منفصلة عند أول استخدام)';

  @override
  String get consentGateWarn => 'تنبيه مهم';

  @override
  String get consentGateWarnBody =>
      'عبارة المرور الرئيسية ورمز الاسترداد من 12 كلمة موجودان فقط على أجهزتك — عند فقدانهما لا يمكن استعادة البيانات السحابية (خاصية التشفير من الطرف إلى الطرف). احفظ نسخة من رمز الاسترداد.';

  @override
  String get consentGatePrivacyLink => 'سياسة الخصوصية الكاملة';

  @override
  String get consentGateTermsLink => 'شروط الخدمة';

  @override
  String get consentGateAgree => 'موافقة ومتابعة';

  @override
  String get consentGateDisagree => 'عدم الموافقة';

  @override
  String get consentGateDisagreeTitle => 'الموافقة مطلوبة';

  @override
  String get consentGateDisagreeBody =>
      'يتطلب Abscondix فهمك وموافقتك على سياسة الخصوصية وشروط الخدمة قبل الاستخدام. يمكنك مراجعتها في أي وقت في مركز المساعدة.';

  @override
  String get consentGateDisagreeRetry => 'مراجعة مرة أخرى';

  @override
  String get consentGateExit => 'خروج';

  @override
  String get regConsentLabel =>
      'قرأت وأوافق على شروط الخدمة وسياسة الخصوصية، وأفهم أن التشفير من الطرف إلى الطرف يعني: فقدان عبارة المرور = بيانات سحابية لا يمكن استعادتها';

  @override
  String get healthConsentBarHint =>
      'البيانات الصحية معلومات شخصية حساسة، مشفرة من الطرف إلى الطرف على أجهزتك والسحابة المشفرة فقط. يمكنك حذف جميع السجلات الصحية في أي وقت.';

  @override
  String get healthConsentBarExpand => 'عرض الإشعار الكامل';

  @override
  String get regConsentRequired => 'يرجى تحديد مربع الموافقة للمتابعة';

  @override
  String get fbEmailIntro =>
      'هل لديك مشكلة أو اقتراح؟ راسلنا عبر البريد الإلكتروني. البريد لا يعتمد على خادمنا ويعمل حتى أثناء الانقطاعات.';

  @override
  String get fbOpenMail => 'فتح تطبيق البريد';

  @override
  String get fbCopyAddress => 'نسخ عنوان البريد الإلكتروني';

  @override
  String get fbCopied => 'تم النسخ — الصقه في تطبيق البريد';

  @override
  String get fbEmailNote =>
      'لا يمر بريدك عبر خوادمنا. أرفق لقطات الشاشة مباشرة في تطبيق البريد إذا لزم الأمر.';

  @override
  String get fbMailSubject => 'ملاحظات Abscondix';

  @override
  String get diagLogTile => 'تصدير سجل التشخيص';

  @override
  String get diagLogIntro =>
      'سجلات التشخيص تحتوي على معلومات تقنية فقط (الأخطاء، آثار المكدس، أسماء الوحدات والطوابع الزمنية) — لا شيء من بياناتك. تُحفظ محليًا لمدة 30 يومًا. أرفق الملف المُصدَّر برسالة ملاحظات لمساعدتنا في تشخيص المشكلات.';

  @override
  String get diagLogConfirm => 'تصدير';

  @override
  String get diagLogEmpty => 'لا توجد سجلات للتصدير بعد';

  @override
  String diagLogDone(String where) {
    return 'تم تصدير سجل التشخيص: $where';
  }

  @override
  String get diagLogWhereShared =>
      'لوحة المشاركة (الموقع الذي اخترته عند الحفظ في الملفات على iOS)';

  @override
  String get diagLogWhereDownload => 'تنزيل المتصفح (مجلد التنزيلات الافتراضي)';

  @override
  String diagLogFailed(String error) {
    return 'فشل التصدير: $error';
  }

  @override
  String fbMailBody(String version, String platform, String language) {
    return 'يرجى وصف المشكلة أو الاقتراح:\n\n\n—\nإصدار التطبيق: $version\nالمنصة: $platform\nاللغة: $language';
  }

  @override
  String entValidityLabel(String value) {
    return 'الصلاحية: $value';
  }

  @override
  String get entValidityPermanent => 'دائم';

  @override
  String entValidityUntil(String date) {
    return 'حتى $date';
  }
}
