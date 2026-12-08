// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Abscondix';

  @override
  String get navLedger => 'Kayıtlar';

  @override
  String get navItems => 'Eşyalar';

  @override
  String get vltEmpty => 'Henüz kayıtlı kimlik bilgisi yok';

  @override
  String get vltSharedBadge => 'Aile paylaşımlı';

  @override
  String get vltSharedReadonly =>
      'Aile ile paylaşılan kayıtlar salt-okunur ve kopyalanabilir; düzenlemeyi sahibi yapar (Aile Paylaşımı\'nda yönetin)';

  @override
  String sharedBadgeN(Object n, Object name) {
    return '$name +$n';
  }

  @override
  String get sharedBadgeOwner => 'tarafından ';

  @override
  String get loadingCategories => 'Kategoriler yükleniyor…';

  @override
  String get shareTreeMemberHint =>
      '«Sahibi tarafından paylaşılan» işareti = grup sahibinin paylaşım kapsamı (grubu kapsar); kendi içeriğinizi paylaşmak için aşağıda işaretleyin';

  @override
  String get shareTreeReadOnlyHint =>
      'Salt-okunur üye: paylaşım kapsamlarını görebilir ama değiştiremez';

  @override
  String shareScopeBulkOnTitle(Object name) {
    return '«$name» paylaş';
  }

  @override
  String get shareScopeBulkOnConfirm =>
      'Bu kapsamdaki tüm mevcut ve gelecekteki içerik gruba paylaşılacak ve aile üyeleri görebilecek. Paylaşılsın mı?';

  @override
  String shareScopeBulkOffTitle(Object name) {
    return '«$name» paylaşımını kaldır';
  }

  @override
  String get shareScopeBulkOffConfirm =>
      'Bu kapsamdaki tüm içerik gruptan çıkarılacak ve aile artık görmeyecek. Kaldırılsın mı?';

  @override
  String get vltAdd => 'Ekle';

  @override
  String get vltEdit => 'Kimlik bilgisini düzenle';

  @override
  String get vltSite => 'Site (örn. bir alışveriş sitesi)';

  @override
  String get vltUsername => 'Kullanıcı adı';

  @override
  String get vltPassword => 'Şifre';

  @override
  String get vltTypePassword => 'Şifre';

  @override
  String get vltTypeIdCard => 'Kimlik belgesi';

  @override
  String get vltTypeTotp => '2FA';

  @override
  String get vltTypeBankCard => 'Banka kartı';

  @override
  String get vltTypeSshKey => 'SSH anahtarı';

  @override
  String get vltSiteIdCard => 'Belge adı (örn. kimlik)';

  @override
  String get vltSiteTotp => 'Hizmet';

  @override
  String get vltSiteBankCard => 'Banka';

  @override
  String get vltSiteSshKey => 'Amaç/sunucu';

  @override
  String get vltUserHolder => 'Ad/kart sahibi';

  @override
  String get vltUserSsh => 'Kullanıcı adı';

  @override
  String get vltFieldNumber => 'Belge numarası';

  @override
  String get vltFieldTotpSecret => 'TOTP anahtarı (Base32)';

  @override
  String get vltFieldCardNo => 'Kart numarası';

  @override
  String get vltFieldPrivateKey => 'Özel anahtar';

  @override
  String get vltValidUntil => 'Geçerlilik bitişi';

  @override
  String get vltIssuer => 'Veren kurum';

  @override
  String get vltCardType => 'Kart türü (banka/kredi)';

  @override
  String get vltUrl => 'URL (isteğe bağlı)';

  @override
  String get vltNote => 'Not (isteğe bağlı)';

  @override
  String get vltGenerate => 'Üret';

  @override
  String get vltCheckOne => 'İhlal kontrolü';

  @override
  String get vltCheckAll => 'Tümünü kontrol et';

  @override
  String get vltCheckNone => 'Kontrol edilecek şifre kaydı yok';

  @override
  String get vltSafe => 'Bilinen ihlallerde bulunamadı';

  @override
  String get vltCopy => 'Şifreyi kopyala';

  @override
  String get vltSaved => 'Kaydedildi';

  @override
  String get vltUpdated => 'Güncellendi';

  @override
  String get vltLockedHint => 'Kasa kilitli — ana parolayı girin';

  @override
  String get vltPlainWarning =>
      'Uçtan uca şifreleme kapalı: şifreler bu cihazda düz metin saklanıyor. Yönetim\'den E2EE\'yi etkinleştirin.';

  @override
  String vltPwnedCount(Object n) {
    return '$n şifre ihlallerde bulundu!';
  }

  @override
  String vltPwned(Object n) {
    return 'Sızdırılmış ($n kez)';
  }

  @override
  String vltCopied(Object s) {
    return 'Kopyalandı — pano $s sn içinde temizlenecek';
  }

  @override
  String get vltTotpWaitSecret =>
      'Canlı kodu görmek için geçerli bir anahtar girin';

  @override
  String get vltTotpCopied => 'Kopyalandı';

  @override
  String get vltHealthEntry => 'Kasa sağlık kontrolü';

  @override
  String vltHealthProgress(Object n, Object m) {
    return 'Kontrol ediliyor $n/$m …';
  }

  @override
  String vltCheckNetFail(Object n) {
    return '$n kontrol başarısız (ağ)';
  }

  @override
  String get schEmpty => 'Henüz ajanda veya yapılacak yok';

  @override
  String get schAdd => 'Ekle';

  @override
  String get schEdit => 'Ajandayı düzenle';

  @override
  String get schTitle => 'Başlık';

  @override
  String get schTitleRequired => 'Başlık boş olamaz';

  @override
  String get schNote => 'Not (isteğe bağlı)';

  @override
  String get schKind => 'Tür';

  @override
  String get schKindTodo => 'Yapılacak';

  @override
  String get schKindEvent => 'Etkinlik';

  @override
  String get schKindAnniversary => 'Yıl dönümü';

  @override
  String get schRepeat => 'Tekrar';

  @override
  String get schRepeatLabel => 'Tekrarlanır';

  @override
  String get schRepNone => 'Asla';

  @override
  String get schRepDaily => 'Günlük';

  @override
  String get schRepWeekly => 'Haftalık';

  @override
  String get schRepMonthly => 'Aylık';

  @override
  String get schRepYearly => 'Yıllık';

  @override
  String get schRemind => 'Hatırlat (uygulama içi)';

  @override
  String get schRemindOff => 'Kapalı';

  @override
  String schRemindAt(Object m) {
    return '$m dk önce';
  }

  @override
  String get schOverdue => 'Gecikmiş';

  @override
  String get schToday => 'Bugün';

  @override
  String get schUpcoming => 'Yaklaşan';

  @override
  String get schDone => 'Bitti';

  @override
  String get schAllDay => 'Tüm gün';

  @override
  String schDatePick(Object d) {
    return 'Tarih $d';
  }

  @override
  String schCountdown(Object d, Object h, Object m) {
    return '${d}g ${h}s ${m}d içinde';
  }

  @override
  String schCountdownHm(Object h, Object m) {
    return '${h}s ${m}d içinde';
  }

  @override
  String schCountdownM(Object m) {
    return '${m}d içinde';
  }

  @override
  String schRemindTooClose(Object m) {
    return 'Hatırlatma zamanı geçti veya çok yakın ($m dk önce) — hatırlatma ayarlanmadı';
  }

  @override
  String get schNotifyFail =>
      'Hatırlatma planlanamadı (bildirim/alarm izinlerini kontrol edin)';

  @override
  String monthShort(Object m) {
    return '$m';
  }

  @override
  String schStartsAt(Object time) {
    return '$time başlar';
  }

  @override
  String schStartsAtDay(Object date) {
    return '$date (tüm gün)';
  }

  @override
  String get navSchedule => 'Ajanda';

  @override
  String get navVault => 'Kasa';

  @override
  String get privacyFirstAsk =>
      'Bir dakikalık gizlilik kontrolü ister misiniz? (Yönetim → Gizlilik savunması)';

  @override
  String get privacyFirstAskGo => 'Yap';

  @override
  String get privacyFirstAskLater => 'Sonra';

  @override
  String get navManage => 'Yönetim';

  @override
  String get navHealth => 'Sağlık';

  @override
  String get navDashboard => 'Genel bakış';

  @override
  String get navToday => 'Bugün';

  @override
  String get cmdPaletteHint => 'Kayıtlarda ara… (Ctrl+K)';

  @override
  String get cmdActionsHeader => 'Komutlar';

  @override
  String get cmdRecordsHeader => 'Kayıtlar';

  @override
  String get cmdNoResult => 'Sonuç yok';

  @override
  String get cmdGoPrivacy => 'Veri ve güvenlik';

  @override
  String get cmdGoSovereignty =>
      'Veri egemenliği (dışa aktar/aktarım/çöp kutusu)';

  @override
  String get cmdGoCategory => 'Kategori merkezi';

  @override
  String get paletteJumpGroup => 'Git';

  @override
  String get paletteDomainSub => 'etki alanı';

  @override
  String get paletteSettingsSub => 'ayarlar';

  @override
  String get insightEnable => 'İçgörü kartları';

  @override
  String get insightEnableDesc =>
      'Yerel kural motoru (veriler cihazdan çıkmaz); varsayılan kapalı — açıldığında bulgular genel bakışta görünür';

  @override
  String get insightParamDeficit => 'Üst üste açık veren aylar';

  @override
  String get insightParamShare => 'Tek kategori payı %';

  @override
  String get insightParamPile => 'Birikmiş gecikmiş ajanda';

  @override
  String get insightParamMeds => 'İlaçların bitmesine kalan gün';

  @override
  String get insightSaved => 'Parametreler kaydedildi ve uygulandı';

  @override
  String get insightParamsTitle => 'İçgörü parametreleri';

  @override
  String insRuleDeficit(Object n, Object cur) {
    return '$cur üst üste $n ay açık verdi — harcama yapınızı gözden geçirin';
  }

  @override
  String insRuleShare(Object cat, Object share) {
    return '«$cat» bu ayın harcamalarının %$share\'i — oldukça yoğun';
  }

  @override
  String insRuleWarranty(Object n) {
    return '$n eşyanın garantisi dolmak üzere — planlayın';
  }

  @override
  String insRuleBorrow(Object n) {
    return '$n ödünç eşyanın iade tarihi geldi veya geçti';
  }

  @override
  String insRulePile(Object n) {
    return '$n ajanda gecikmiş — temizleyin veya ertelein';
  }

  @override
  String insRuleMeds(Object n, Object days) {
    return '$n ilaç planı $days gün içinde bitiyor';
  }

  @override
  String get accountsSectionTitle => 'Kayıt hesapları';

  @override
  String get sectionBooks => 'Defterler';

  @override
  String get newBook => 'Yeni defter';

  @override
  String get newBookHint => 'örn. masraf, seyahat';

  @override
  String get sectionCategories => 'Kategoriler';

  @override
  String get kindExpense => 'Gider';

  @override
  String get kindIncome => 'Gelir';

  @override
  String categoryWithKind(Object name, Object kind) {
    return '$name ($kind)';
  }

  @override
  String addSubOf(Object name) {
    return '«$name» alt kategorisi ekle';
  }

  @override
  String newSubUnder(Object name) {
    return '«$name» altında yeni alt kategori';
  }

  @override
  String get newTopCategory => 'Yeni üst düzey kategori';

  @override
  String get categoryNameHint => 'Kategori adı';

  @override
  String get nameHint => 'Ad';

  @override
  String get renameCategory => 'Kategoriyi yeniden adlandır';

  @override
  String get rename => 'Yeniden adlandır';

  @override
  String get bookDeleteEntry => 'Defteri sil';

  @override
  String get bookDeleteConfirm =>
      'Defter silinsin mi? İşlemleri kalır («Tümü»nde görünür); defter çöpten geri alınabilir.';

  @override
  String get disableKeepHistory => 'Devre dışı bırak (geçmiş korunur)';

  @override
  String get cancel => 'İptal';

  @override
  String get confirm => 'Tamam';

  @override
  String get done => 'Bitti';

  @override
  String get next => 'İleri';

  @override
  String get retry => 'Yeniden dene';

  @override
  String get exportTitle => 'Verileri dışa aktar';

  @override
  String get exportEntry => 'Verileri dışa aktar';

  @override
  String get exportEntrySub =>
      'Tam JSON yedeği / kayıt CSV\'si, tamamen çevrimdışı';

  @override
  String get exportAuditEntry => 'Dışa aktarma denetimi';

  @override
  String get exportAuditEntrySub =>
      'Cihazdan çıkan verilerin izi: görüntülenebilir ve silinebilir';

  @override
  String get exportStepRange => '1. Kapsam';

  @override
  String get exportDomainLedger => 'Kayıtlar';

  @override
  String get exportDomainLedgerSub =>
      'Defterler, kategoriler, hesaplar, tüm işlemler (transfer/düzeltme dahil)';

  @override
  String get exportDomainItems => 'Eşyalar';

  @override
  String get exportDomainItemsSub => 'Eşyalar, olaylar, eşya kategorileri';

  @override
  String get exportDomainAccounts => 'Hesaplar';

  @override
  String get exportDomainSchedule => 'Ajanlar';

  @override
  String get exportDomainHealth => 'Sağlık';

  @override
  String get exportDomainVault => 'Kasa';

  @override
  String get exportDomainVaultSub =>
      'Kimlik bilgileri hassastır: düz metin olarak dışa aktarılır, dosyayı güvende tutun';

  @override
  String get exportDomainChecklists => 'Listeler';

  @override
  String get exportDomainPlaceFavs => 'Favori konumlar';

  @override
  String get exportDomainNotes => 'Hızlı notlar';

  @override
  String get exportDomainAlbum => 'Albüm';

  @override
  String get exportPackModeTitle => 'Paket içeriği';

  @override
  String get exportPackModeFull => 'Tam paket (önerilir)';

  @override
  String get exportPackModeFullSub =>
      'Veriler + foto/ek dosyaları; zip içinde çevrimdışı okunabilir rapor';

  @override
  String get exportPackModeDataOnly => 'Yalnızca veri';

  @override
  String get exportPackModeDataOnlySub =>
      'Yalnızca veri satırları; foto/ek yok (daha küçük)';

  @override
  String get exportVaultConfirmTitle => 'Kasa dışa aktarılsın mı?';

  @override
  String get exportVaultConfirmBody =>
      'Kasadaki kimlik bilgileri düz metin olarak dışa aktarılır — dosyaya sahip herkes okuyabilir. Dahil edilsin mi?';

  @override
  String get exportXlsxDomainNote =>
      'Excel yalnızca kayıtlar ve eşyalar etki alanlarını destekler; diğerleri atlanır';

  @override
  String get exportXlsxNoDomain =>
      'Excel yalnızca kayıtlar ve eşyalar — en az birini seçin';

  @override
  String get exportTimeRange => 'Zaman aralığı';

  @override
  String get exportAllTime => 'Tüm zamanlar';

  @override
  String get exportCustomRange => 'Özel aralık';

  @override
  String get exportRangeLedgerOnly =>
      'Zaman filtresi yalnızca kayıt işlemlerine uygulanır';

  @override
  String get exportRangeRequired =>
      'Özel aralık için önce başlangıç/bitiş tarihi seçin';

  @override
  String get exportFrom => 'Başlangıç';

  @override
  String get exportTo => 'Bitiş';

  @override
  String get exportStepFormat => '2. Biçim';

  @override
  String get exportFormatJson => 'Veri paketi (tam zip yedeği)';

  @override
  String get exportFormatJsonSub =>
      'Veriler + foto/ekler ve okunabilir rapor; İçe Aktar sayfasından tamamen geri yüklenebilir';

  @override
  String get exportFormatCsv => 'CSV (taşınabilir kayıtlar)';

  @override
  String get exportFormatCsvSub =>
      'Gelir/gider satırları; fatura içe aktarıcı tarafından geri okunabilir';

  @override
  String get exportCsvLedgerOnly =>
      'CSV yalnızca kayıt etki alanını dışa aktarır (transfer/düzeltme sayılmayan satır olarak)';

  @override
  String get exportFormatXlsx => 'Tam Excel (.xlsx)';

  @override
  String get exportFormatXlsxSub =>
      'Tek dosya, çok sayfa: kayıtlar/defterler/kategoriler/hesaplar/eşyalar — okunabilir ve geri içe aktarılabilir';

  @override
  String get exportXlsxRangeNote =>
      'Zaman aralığı yalnızca kayıt sayfası için geçerlidir; diğer sayfalar her zaman tamdır.';

  @override
  String exportRangePrecisionNote(Object tz) {
    return 'Saniyeye kadar hassas, yerel saat diliminizde yorumlanır ($tz)';
  }

  @override
  String get exportDeleteOne => 'Bu kaydı sil';

  @override
  String get backupFileLabel => 'Abscondix yedek dosyası (json/xlsx)';

  @override
  String get importBackupTab => 'Abscondix yedeğini içe aktar';

  @override
  String get importExternalTab => 'Harici faturaları içe aktar';

  @override
  String get importZipTitle => 'Abscondix veri paketi (zip)';

  @override
  String get importZipModeFull => 'Tam paket';

  @override
  String get importZipModeDataOnly => 'Yalnızca veri';

  @override
  String importZipDomainsN(int n) {
    return '$n etki alanı';
  }

  @override
  String importZipFilesN(int n) {
    return '$n ek';
  }

  @override
  String get importZipAllNote =>
      'Paketteki tüm etki alanlarını geri yükler (birleştirme semantiği: yalnızca ekleme veya güncelleme, yerel veri silinmez).';

  @override
  String get pickBackupFile => 'Yedek dosyası seçin (.zip / .json / .xlsx)';

  @override
  String get pickBackupHint =>
      'Yönetim → Verileri dışa aktar\'dan paket (zip) / JSON / Excel. Önce dosyayı seçin, sonra geri yüklenecekleri işaretleyin.';

  @override
  String get importPickDomains => 'İçe aktarılacakları seçin';

  @override
  String get domainLedgerSubJ =>
      'Defterler, kategoriler, tüm işlemler (transfer/düzeltme dahil)';

  @override
  String get domainLedgerSubX =>
      'Defterler, kategoriler + kayıt sayfası (işlemler önizlemeden geçer)';

  @override
  String get importApply => 'Geri yüklemeyi başlat';

  @override
  String get importBackupNote =>
      'Birleştirme semantiği: aynı adlı satırlarda en yeni kazanır; mevcut veri silinmez.';

  @override
  String get externalOnlyLedger =>
      'Harici kaynaklar şimdilik yalnızca kayıt faturalarını destekliyor (eşya/hesaplar için Abscondix yedeklemesini kullanın)';

  @override
  String get xlsxLedgerSheetBad => 'Kayıt sayfası tanınamadı (başlık eksik)';

  @override
  String xlsxMergedSummary(Object merged, Object skipped) {
    return 'Eşya/hesap/defter/kategoriler birleştirildi: $merged yazıldı, $skipped korundu';
  }

  @override
  String get fbTitle => 'Hata bildir / geri bildirim';

  @override
  String get helpDocs => 'Kullanım kılavuzu';

  @override
  String get apkDlTitle => 'Yükleyiciyi indir (APK)';

  @override
  String get apkDlQrHint => 'Doğrudan indirmek için başka bir cihazla tarayın';

  @override
  String get helpCheckUpdate => 'Güncelle / yükleme paketini indir';

  @override
  String get helpFeedback => 'Hata bildir / geri bildirim';

  @override
  String get helpAbout => 'Hakkında';

  @override
  String get helpPrivacy => 'Gizlilik politikası';

  @override
  String get termsTitle => 'Hizmet Koşulları';

  @override
  String get termsSec1Title => '1. Hizmetin niteliği';

  @override
  String get termsSec1Body =>
      'Abscondix; muhasebe, envanter, sağlık ve daha fazlası için kişisel ve ailevi kayıt araçları sunar. Verilerin varsayılan olarak cihazında kalır; eşitlemeyi etkinleştirdiğinde, bağlandığın sunucuya uçtan uca şifreli biçimde yüklenir ve sunucu içeriği çözemez.';

  @override
  String get termsSec2Title => '2. Hesap ve güvenlik';

  @override
  String get termsSec2Body =>
      'Hesaplar e-posta ile kaydedilir. Ana parola verilerinin tek anahtarıdır: cihazdan asla çıkmaz ve biz onu kurtaramayız. Kullanılabilir bir kurtarma kodu olmadan kaybedersen, şifreli verilerin kurtarılamaz — bu uçtan uca şifrelemenin tasarım sonucudur. Ana parolanı ve kurtarma kodlarını güvenle sakla.';

  @override
  String get termsSec3Title => '3. Davranışın';

  @override
  String get termsSec3Body =>
      'Hizmeti hukuka uygun kullanmayı ve yasadışı bilgi depolamamayı veya yaymamayı taahhüt edersin. Depoladığın içerikten ve yasallığından sen sorumlusun; uygulama bir kayıt aracıdır.';

  @override
  String get termsSec4Title => '4. Fikri mülkiyet';

  @override
  String get termsSec4Body =>
      'Yazılım ve ilgili haklar geliştiriciye aittir. Açık kaynak bölümleri kendi lisanslarına tabidir. Depoladığın içerik senindir; üzerinde hiçbir hak talep etmiyoruz.';

  @override
  String get termsSec5Title => '5. Veriler ve yedekleme';

  @override
  String get termsSec5Body =>
      'Verilerin senindir ve uygulamadan her zaman dışa aktarılabilir. Düzenli yedekleme önerilir. Yasaların izin verdiği ölçüde, cihaz kaybı, sistem arızası veya kaybolan parola kaynaklı veri kaybından sorumlu değiliz.';

  @override
  String get termsSec6Title => '6. Sorumluluk reddi';

  @override
  String get termsSec6Body =>
      'Hizmet «olduğu gibi» sunulur. Sağlık alanındaki kayıtlar ve hatırlatmalar yalnızca bilgi düzenleme amaçlıdır; tıbbi tavsiye veya teşhis değildir — sağlık kararları için hekimlere danış. Yasaların izin verdiği en geniş ölçüde dolaylı zararlardan sorumlu değiliz.';

  @override
  String get termsSec7Title => '7. Hizmet değişiklikleri ve sonlandırma';

  @override
  String get termsSec7Body =>
      'Hizmet, ürün geliştikçe değişebilir veya sonlandırılabilir. Barındırılan hizmet sonlandırılırsa önceden haber vereceğiz ve dışa aktarma yolu sunacağız; kendi sunucuna da her zaman geçebilirsin.';

  @override
  String get termsSec8Title => '8. Uygulanacak hukuk ve iletişim';

  @override
  String get termsSec8Body =>
      'Bu koşullar geçerli hukuka tabidir. Koşullar veya hizmet hakkında soruların için support@abscondix.com adresine yaz.';

  @override
  String get helpLicenses => 'Açık kaynak lisansları';

  @override
  String get helpChecking => 'Güncellemeler kontrol ediliyor…';

  @override
  String get iosUpdateHint =>
      'iOS\'ta uygulama içi güncelleme henüz yok. Geliştirme aşamasında Mac\'inizden yeniden kurun; App Store\'da yayımlandıktan sonra güncellemeler mağazadan gelecek.';

  @override
  String get iosUpdateGoStore => 'App Store\'da aç';

  @override
  String get updStart => 'İndirmeyi başlat';

  @override
  String get updBrowserDownload => 'Tarayıcıda indir';

  @override
  String get updLater => 'Sonra';

  @override
  String get updCancelDl => 'İptal';

  @override
  String get updDownloading => 'İndiriliyor';

  @override
  String get updVerifying => 'Doğrulanıyor… (SHA256)';

  @override
  String get updReady => 'İndirme tamamlandı ve doğrulandı, kuruluma hazır';

  @override
  String get updInstall => 'Yükle';

  @override
  String get updNeedGrant =>
      'Önce bu uygulamadan yüklemeye izin verin (sistem ayarları, yalnızca bir kez), sonra dönüp Yükle\'ye dokunun';

  @override
  String get updGoSettings => 'Ayarları aç';

  @override
  String get updVerifyFail =>
      'Paket sağlaması başarısız (SHA256 uyuşmuyor); dosya silindi, sonra tekrar deneyin';

  @override
  String get updNoSha =>
      'Sunucu paket sağlaması (SHA256) sağlamadı; yükleme reddedildi';

  @override
  String updDownloadFail(Object reason) {
    return 'İndirme başarısız: $reason';
  }

  @override
  String get updWebHint =>
      'İndirme için tarayıcı açıldı; afterwards kendiniz kurun';

  @override
  String helpUpdateAvailable(Object version) {
    return 'Yeni sürüm $version mevcut';
  }

  @override
  String helpUpdateUpToDate(Object version) {
    return 'Günceldesiniz ($version)';
  }

  @override
  String get helpUpdateNotes => 'Sürüm notları';

  @override
  String get helpUpdateNoInfo =>
      'Güncelleme bilgisi alınamadı, sonra tekrar deneyin';

  @override
  String get helpUpdateNoServer =>
      'Sunucu henüz yapılandırılmadı (önce Yönetim → Hesap)';

  @override
  String helpUpdateFetchFail(Object base) {
    return 'Sürüm bilgisi $base adresinden alınamadı, tekrar deneyin';
  }

  @override
  String helpCurrentVersion(Object version) {
    return 'Mevcut sürüm: $version';
  }

  @override
  String helpLatestVersion(Object version) {
    return 'En yeni sürüm: $version (yükleyici)';
  }

  @override
  String helpApkVersion(Object version) {
    return 'Yükleyici sürümü: $version';
  }

  @override
  String get helpLocalNewer =>
      'Mevcut sürüm yükleyiciden daha yeni (yerel/beta derleme — indirme gerekmez)';

  @override
  String get aboutTitle => 'Hakkında';

  @override
  String get aboutAppName => 'Abscondix';

  @override
  String get aboutVersion => 'Sürüm';

  @override
  String get aboutBuild => 'Derleme';

  @override
  String get aboutServer => 'Sunucu';

  @override
  String get aboutE2ee => 'Uçtan uca şifreleme';

  @override
  String get aboutE2eeOn => 'etkin';

  @override
  String get aboutE2eeOff => 'kapalı';

  @override
  String get helpDocIntroTitle => 'Hızlı başlangıç';

  @override
  String get helpDocIntroBody =>
      'Kutudan çıktığı gibi kullanılır; veriler varsayılan olarak yalnızca bu cihazda. Alt sekmeler: Kayıtlar / Eşyalar / Sağlık / Ajanda / Yönetim; sağ alttaki «＋» bir işlem kaydeder; rozetleri eşya, sağlık kaydı ve ajanda ekler.';

  @override
  String get helpDocLedgerTitle => 'Kayıtlar';

  @override
  String get helpDocLedgerBody =>
      'Çoklu defter, iki düzeyli kategoriler, gelir/gider/transfer/açılış/düzeltme; Alipay/WeChat/Qianji/Suishouji/JD\'den CSV içe aktarma; fişleri OCR ile tara. Tutarlar kuruşuna kadar kesin, geçmiş yalnızca eklemelidir.';

  @override
  String get helpDocItemsTitle => 'Eşyalar';

  @override
  String get helpDocItemsBody =>
      'Fiziksel ve sanal eşyaları kaydedin: kategori ağacı, konum sözlüğü, garanti ve poliçe hatırlatmaları, abonelik algılama; fotoğraflar uçtan uca şifreli eşitlenir.';

  @override
  String get helpDocHealthTitle => 'Sağlık kayıtları';

  @override
  String get helpDocHealthBody =>
      'Muayeneler, kontroller, ilaçlar, göstergeler; kimlik fotoğrafları ve kontrol randevusu bağlantıları. İlk kullanımda onay gerekir.';

  @override
  String get helpDocScheduleTitle => 'Ajanda ve hatırlatmalar';

  @override
  String get helpDocScheduleBody =>
      'Liste görünümü (gecikmiş/bugün/yaklaşan/bitti), yineleme kuralları, tamam işareti ve anlık bildirimler (isteğe bağlı ses).';

  @override
  String get helpDocVaultTitle => 'Kasa';

  @override
  String get helpDocVaultBody =>
      'Şifreleri, kimlik belgelerini, TOTP kodlarını, banka kartlarını, SSH anahtarlarını saklayın; TOTP tamamen cihazda hesaplanır, anahtarlar cihazdan çıkmaz.';

  @override
  String get helpDocAccountsTitle => 'Hesaplar ve para birimleri';

  @override
  String get helpDocAccountsBody =>
      'Birden çok hesap ve para birimini yönetin: transferler, banyaklık anlık görüntüleri, döviz çevirimi; tutarlar en küçük para biriminde saklanır.';

  @override
  String get helpDocSyncTitle => 'Eşitleme ve uçtan uca şifreleme';

  @override
  String get helpDocSyncBody =>
      'Varsayılan olarak çevrimdışı çalışır. E2EE açıkken sunucuya yüklenen her şey şifreli kalır (sunucu düz metni görmez). Ana parolanızı ve 12 kelimelik kurtarma kodunuzu güvende tutun; kurtarma kodu unutulan parolayı sıfırlar.';

  @override
  String get helpDocFamilyTitle => 'Aile paylaşımı ve veri egemenliği';

  @override
  String get helpDocFamilyBody =>
      'Bir aile grubu oluşturun; defterleri, eşyaları, ajandayı ve fotoğrafları tüm-etki alanı/kategori/tek kayıt bazında paylaşın. Dışa/içe aktarma, çöp kutusu ve denetim: Yönetim → Veri.';

  @override
  String get helpPrivIntroTitle => 'İlkeler';

  @override
  String get helpPrivIntroBody =>
      'Abscondix veri asgariyeti ve gizlilik önceliğini benimser: gereksiz toplama, mümkünse cihazda işle.';

  @override
  String get helpPrivCollectTitle => 'Neleri topluyoruz';

  @override
  String get helpPrivCollectBody =>
      'Yalnızca kayıt olup eşitlemeyi açtığınızda, uçtan uca şifreli veri resmî sunucuya yüklenir; sunucu onu çözemez. Bu uygulamada üçüncü taraf analitik veya reklam SDK\'sı yoktur.';

  @override
  String get helpPrivLocalTitle => 'Yerel veriler';

  @override
  String get helpPrivLocalBody =>
      'Veriler yerel veritabanında durur; tam veritabanı şifrelemesi açıkken şifreli yazılır. Veri bölümünden dilediğiniz an dışa aktarabilir veya silebilirsiniz.';

  @override
  String get helpPrivCloudTitle => 'Bulut ve hesap';

  @override
  String get helpPrivCloudBody =>
      'Hesap jetonu ve ana parola hesabı tanımlar ve verilerin şifresini çözer; ana parola asla cihazdan çıkmaz (anahtarlar yerel türetilir). Uygulama içi geri bildirim (metin + ekran görüntüsü) yalnızca siz gönderdiğinizde sunucu yöneticisine gider — üçüncü taraf e-postası yok. Geri bildirim e-postaları yalnızca sen gönderdiğinde destek kutusuna ulaşır — eşitleme sunucusunu kullanmaz.';

  @override
  String get helpPrivThirdTitle => 'Üçüncü taraflar ve paylaşım';

  @override
  String get helpPrivThirdBody =>
      'Verilerinizi asla üçüncü taraflara satmıyor veya paylaşmıyoruz; aile paylaşımı yalnızca katıldığınız grup üyelerine görünür.';

  @override
  String get helpPrivOcrTitle => 'Tanıma kalitesi geri bildirimi';

  @override
  String get helpPrivOcrBody =>
      'Fotoğraf tanıma cihazında çalışır; tanınan içerik asla otomatik yüklenmez. «Hatalı mı? Geliştirmemize yardım et» aracılığıyla aktif olarak geri bildirim e-postası gönderirsen, içeriği (eklediğin belge fotoğrafları dahil) yalnızca tanıma algoritmasını geliştirmek için okunur. Göndermeden önce ekleri gözden geçirebilir veya kaldırabilirsin.';

  @override
  String get helpPrivRightsTitle => 'Haklarınız';

  @override
  String get helpPrivRightsBody =>
      'Verilerinizi dilediğiniz an dışa aktarabilir, değiştirebilir veya silebilir; hesabı da silebilirsiniz (sunucudaki veriler de silinir).';

  @override
  String get helpPrivContactTitle => 'Bize ulaşın';

  @override
  String get helpPrivContactBody =>
      'Gizlilikle ilgili sorularınız için Geri Bildirim bölümünden bize ulaşın.';

  @override
  String get exportRun => 'Dışa aktar';

  @override
  String get exportReadyHint =>
      'Yerel dosya oluşturmak için Dışa Aktar\'a dokunun';

  @override
  String get exportDone => 'Dışa aktarma tamamlandı';

  @override
  String get exportFileName => 'Dosya adı';

  @override
  String get exportFileSize => 'Boyut';

  @override
  String get exportRowCount => 'Satır';

  @override
  String get exportSavedTo => 'Kayıt yeri';

  @override
  String get exportJsonNote =>
      'Veri paketi tam bir yedektir: tüm alanlar ve yumuşak-silinmiş kayıtlar; sıkıştırmayı açıp görüntüleyebilir veya İçe Aktar sayfasından dilediğiniz an geri yükleyebilirsiniz.';

  @override
  String get exportCsvNote =>
      'CSV taşınabilirdir: yalnızca gelir/gider satırları geri okunabilir; transfer/düzeltme satırları yalnızca inceleme içindir. Tam yedek için JSON kullanın.';

  @override
  String get exportAuditNote =>
      'Bu dışa aktarma yerel denetim günlüğüne kaydedildi (Yönetim → Dışa aktarma denetimi).';

  @override
  String get exportAuditTitle => 'Dışa aktarma denetimi';

  @override
  String get exportAuditEmpty => 'Henüz veri çıkış kaydı yok';

  @override
  String get exportClearAudit => 'Tüm kayıtları sil';

  @override
  String get exportClearConfirm =>
      'Tüm dışa aktarma denetim kayıtları silinsin mi?';

  @override
  String get e2eeOn => 'etkin';

  @override
  String get e2eeEnableBtn => 'Ana parolayı belirle ve etkinleştir';

  @override
  String get e2eeChangePassBtn => 'Parolayı değiştir';

  @override
  String get accRecoveryEntry => 'Kurtarma kodu';

  @override
  String get accNewDeviceLogin => 'Yeni cihazda oturum';

  @override
  String get accRecoveryStatus => 'Kurtarma kodu';

  @override
  String get accRecoveryOn => 'üretilmiş';

  @override
  String get accRecoveryOnHint =>
      'Üretilmiş, görüntülenemez; yeniden üretmek için dokunun';

  @override
  String get accRecoveryCannotView =>
      'Kurtarma kodu yalnızca üretildiğinde bir kez gösterilir. Sunucu yalnızca şifreli zarfı saklar; bu yüzden onu üreten cihaz dahil hiçbir cihaz kelimeleri tekrar gösteremez.';

  @override
  String get accRecoveryOff => 'üretilmemiş';

  @override
  String get accRecoveryOffHint =>
      'Henüz kurtarma kodu yok. Kayıp ana parola kurtarılamaz — şimdi üretin.';

  @override
  String get accRecoveryGenerate => 'Kurtarma kodu üret';

  @override
  String get accRecoveryRegenerate => 'Kurtarma kodunu yeniden üret';

  @override
  String get accRecoveryRegenConfirm =>
      'Yeniden üretim eski kodu anında geçersiz kılar. Devam edilsin mi?';

  @override
  String get accRecoveryTitle => 'Kurtarma kodu (not edin)';

  @override
  String get accRecoveryHint =>
      'Kod yalnızca bir kez gösterilir — not edip güvenle saklayın; ana parolayı kaybederseniz verilerinizi kurtarır.';

  @override
  String get accRecoveryCopy => 'Kopyala';

  @override
  String get accRecoveryCopied => 'Kopyalandı';

  @override
  String get accRecoveryDone => 'Not ettim';

  @override
  String get accRecoveryVerify => 'Notu doğrula';

  @override
  String get accRecoveryVerifyTitle => 'Kurtarma kodu doğrulama';

  @override
  String get accRecoveryVerifyHint =>
      '12 kelimeyi sırayla yeniden girin; isteğe bağlı, yalnızca notun doğru olduğunu teyit için.';

  @override
  String get accRecoveryVerifyOk => 'Kurtarma kodu doğrulandı';

  @override
  String get accRecoveryVerifyFail =>
      'Kod uyuşmuyor — kontrol edip tekrar deneyin';

  @override
  String get accRecoveryUse => 'Kodla kurtar';

  @override
  String get accRecoveryUseHint =>
      '12 kelimeyi girin, sonra yeni bir ana parola belirleyin.';

  @override
  String get accRecoveryCodeLabel => 'Kurtarma kodu (12 kelime)';

  @override
  String get accRecoveryNewPass => 'Yeni ana parola (en az 8 karakter)';

  @override
  String get accRecoveryNewPassConfirm => 'Yeni ana parolayı onaylayın';

  @override
  String get accRecoveryPassMismatch => 'Girilen parolalar uyuşmuyor';

  @override
  String get accRecoveryRestored => 'Kurtarıldı — yeni ana parola belirlendi';

  @override
  String get accRecoveryNeedPass =>
      'Kurtarma kodu üretmek için mevcut ana parolayı girin';

  @override
  String get accRecoveryUploadWarn =>
      'Kod sunucuya yüklenemedi; Hesap sayfasından tekrar deneyin.';

  @override
  String get e2eePassLabel => 'Ana parola (en az 8 karakter)';

  @override
  String get e2eeNewPassLabel => 'Yeni parola (en az 8 karakter)';

  @override
  String get e2eeOldPassLabel => 'Mevcut parola';

  @override
  String get e2eePassConfirmLabel => 'Onaylamak için tekrar girin';

  @override
  String get e2eeEnableDesc =>
      'Etkinleştirildikten sonra sunucu yalnızca şifreli veriyi ve eşitleme üst verisini (zaman/silme işaretleri) saklar; içeriği görmez. Etkinleştirmede 12 kelimelik bir kurtarma kodu üretilir; not edin. Unutulan parola kurtarma koduyla sıfırlanabilir.';

  @override
  String get e2eePassChanged =>
      'Parola değiştirildi (veriler yeniden şifrelenmedi; zarf yeniden paketlendi)';

  @override
  String get syncE2eeKeyMissing => 'E2EE anahtarı yok — önce geri yükleyin';

  @override
  String get syncPlaintextDisabled =>
      'Düz metin eşitleme kapalı: önce aşağıdan E2EE\'yi etkinleştirin, sonra eşitleyin (veriler uçtan uca şifrelenir)';

  @override
  String get bkNeedKeyTitle => 'Şifrelemeyi geri yükle';

  @override
  String get bkNeedKeyBody =>
      'Bulut yedeklemesinin şifresini çözmek ana parola gerektirir (yalnızca bu cihazda kullanılır, asla yüklenmez).';

  @override
  String get manageGroupLedger => 'Kayıtlar';

  @override
  String get dataImportTitle => 'İçe aktar';

  @override
  String get dataImportTile => 'Veri içe aktar';

  @override
  String get dataImportSub =>
      'Abscondix veritabanı (JSON/ZIP/XLSX) — yedek geri yükleme ve göç';

  @override
  String get dataExportTitle => 'Dışa aktar';

  @override
  String get accQuotaManage => 'Plan ve kota';

  @override
  String get accStatusServer => 'Sunucu';

  @override
  String get accStatusUser => 'Kullanıcı';

  @override
  String get accStatusSync => 'Eşitleme';

  @override
  String get accStatusE2ee => 'Şifreleme';

  @override
  String get accE2eeMismatch => 'Bazı şifreli veriler çözülemiyor';

  @override
  String accE2eeMismatchHint(Object n) {
    return 'Sunucudaki $n satır bu cihazın anahtarıyla çözülemiyor. İki olasılık: ① cihaz yeni ya da ana parolayı başka cihazda değiştiniz — aşağıdan «Ana parola ile kilidi aç»a dokunun; ② bunlar eski ana parolayla şifrelenmiş eski satırlar — hiçbir parola açamaz (diğer veriler etkilenmez); «Eski satırları yoksay»a dokunun.';
  }

  @override
  String get accE2eeRecoverBtn => 'Ana parola ile kilidi aç';

  @override
  String get accE2eeRecoverTitle => 'Ana parolayı girin';

  @override
  String get accE2eeRecoverHint =>
      'Bu hesabın ana parolasını girin (şifreleme ilk etkinleştirildiğinde belirlenen). Cihaz şifre çözme anahtarını yeniden üretir; yerel anahtar işe yaramazsa sunucudaki anahtar zarfı otomatik kullanılır.';

  @override
  String get accE2eeRecoverDone => 'Kilit açıldı, eşitleniyor…';

  @override
  String get accStatusTier => 'Plan';

  @override
  String get accStatusUsage => 'Toplam kullanım';

  @override
  String get accStatusQuota => 'Kota';

  @override
  String get entQuotaUnlimited => 'Sınırsız';

  @override
  String entQuotaGb(Object gb) {
    return '$gb GB';
  }

  @override
  String get e2eeEnabledToast => 'Uçtan uca şifreleme etkin';

  @override
  String get entSection => 'Üyelik ve kota';

  @override
  String get entTierFree => 'Ücretsiz';

  @override
  String get entTierPro => 'Pro';

  @override
  String get entTierFounder => 'Kurucu üye';

  @override
  String entQuotaLabel(Object gb) {
    return 'Depolama kapasitesi: $gb GB';
  }

  @override
  String get entRestore => 'Satın almayı geri yükle';

  @override
  String get entReceiptLabel => 'Web makbuzu (base64 bilet)';

  @override
  String get entRestored => 'Geri yüklendi';

  @override
  String get entEditQuota => 'Kotayı ayarla';

  @override
  String get entEditQuotaHint =>
      'Kendi depolama kapasitesi üst sınırınızı belirleyin (tam GB; iptal için boş). Şifreli kayıtlar, fotoğraflar ve yedekler birlikte sayılır.';

  @override
  String get entQuotaGbLabel => 'Kota (GB)';

  @override
  String get entQuotaReset => 'Varsayılana dön';

  @override
  String get entPrivacyPromise =>
      'Dışa aktarma, şifreleme ve silme sonsuza dek ücretsiz — gizliliğin özü asla ücret duvarına girmeyecek.';

  @override
  String get bkSection => 'Bulut yedekleme (E2EE)';

  @override
  String get bkAuto => 'Otomatik yedekleme (günlük, açılışta kontrol)';

  @override
  String get bkNever => 'Hiç yedeklenmedi';

  @override
  String bkLast(Object time) {
    return 'Son yedekleme: $time';
  }

  @override
  String get bkBackupNow => 'Şimdi yedekle';

  @override
  String get bkRestore => 'Yedekten geri yükle…';

  @override
  String get bkPrivacyNote =>
      'Yedekler uçtan uca şifreli yüklenir; sunucu yalnızca şifreli veriyi görür. Geri yükleme hiçbir zaman kotayla sınırlanmaz.';

  @override
  String bkDone(Object kb, Object pruned) {
    return 'Yedekleme bitti: $kb KB ($pruned eski sürüm budandı)';
  }

  @override
  String get bkQuotaTitle => 'Depolama kapasitesi doldu';

  @override
  String bkQuotaBody(Object quota, Object used) {
    return 'Kota $quota GB, kullanılan $used GB (kayıtlar/fotoğraflar/yedekler birleşik). Planı yükseltin veya üyelikten özel sınırınızı ayarlayın.';
  }

  @override
  String get bkQuotaGoEnt => 'Üyeliğe git';

  @override
  String get bkNoVersions => 'Sunucuda henüz yedek sürümü yok';

  @override
  String get bkPickVersion => 'Geri yüklenecek sürümü seçin';

  @override
  String get bkRestoreConfirmTitle => 'Yedek geri yüklensin mi?';

  @override
  String get bkRestoreConfirmBody =>
      'Yedek içeriği yerel veritabanına birleştirilecek (hiçbir şey silinmez; aynı adlı satırlarda en güncel updated_at kazanır).';

  @override
  String bkRestored(Object n) {
    return 'Geri yükleme bitti: $n satır eklendi/güncellendi';
  }

  @override
  String get pvSection => 'Gizlilik savunması';

  @override
  String get pvBreachTitle => 'E-posta ihlal kontrolü (HIBP)';

  @override
  String get pvBreachDesc =>
      'İhlal kontrolleri doğrudan haveibeenpwned.com\'a gider (BYOK: kendi API anahtarınız) — Abscondix sunucusu görmez. Yalnızca manuel tetiklenir, arka plan taraması yok.';

  @override
  String get pvKeyOn =>
      'API anahtarı yapılandırıldı (sorgular doğrudan HIBP\'ye)';

  @override
  String get pvKeyOff => 'HIBP API anahtarı yok — ihlal kontrolü kullanılamaz';

  @override
  String get pvKeyLabel => 'HIBP API anahtarı';

  @override
  String get pvKeySave => 'Kaydet';

  @override
  String get pvKeyClear => 'Temizle';

  @override
  String get pvKeyHint =>
      'Anahtarı haveibeenpwned.com/API/Key adresinden alın (abonelik \$3,95/ay\'dan itibaren); yalnızca cihazın güvenli deposunda saklanır, istekler cihazdan doğrudan HIBP\'ye gider.';

  @override
  String get pvNoKey =>
      'HIBP API anahtarı yapılandırılmamış — önce yukarıya kendi anahtarınızı girin (kılavuza bakın)';

  @override
  String get pvBreachMissingNoKey =>
      'Puan ihlal boyutunu dışlıyor (HIBP anahtarı yok) — yapılandırıp kontrol edin.';

  @override
  String get pvNotChecked => 'Kontrol edilmedi — satıra dokunun';

  @override
  String pvBreachCount(Object n) {
    return '$n veri ihlalinde bulundu';
  }

  @override
  String get pvAddEmailLabel => 'E-posta ekle';

  @override
  String get pvAdd => 'Ekle';

  @override
  String get pvCheckAll => 'Tüm e-postaları kontrol et';

  @override
  String pvCheckFailed(Object msg) {
    return 'Kontrol başarısız: $msg';
  }

  @override
  String get pvQuizTitle => 'Kendi değerlendirmeniz';

  @override
  String get pvQAuthCount =>
      'Aktif üçüncü taraf yetkileri sayısı (uygulama/site/cihaz)';

  @override
  String get pvQDeviceLevel => 'Cihaz izinlerini kontrol etme alışkanlığı';

  @override
  String get pvDevLevel0 => 'Asla';

  @override
  String get pvDevLevel1 => 'Ara sıra';

  @override
  String get pvDevLevel2 => 'Sorun olunca';

  @override
  String get pvDevLevel3 => 'Düzenli kontrol ederim';

  @override
  String get pvQEmail2fa => 'Ana e-postada 2FA açık';

  @override
  String get pvQPasswordManager => 'Şifre yöneticisi kullanıyorum';

  @override
  String get pvQAutolock => 'Cihazda otomatik kilit açık';

  @override
  String get pvQBackupHabit => 'Düzenli yedekleme alışkanlığı';

  @override
  String get pvQPublicWifi =>
      'Herkese açık Wi-Fi\'da hassas işlemlerde dikkatli';

  @override
  String get pvQBonus => 'Uygulama dışında veri yedeği var (+5)';

  @override
  String get pvCompute => 'Gizlilik puanını hesapla';

  @override
  String get pvGradeExcellent => 'Mükemmel';

  @override
  String get pvGradeGood => 'İyi';

  @override
  String get pvGradePass => 'Geçer';

  @override
  String get pvGradeRisk => 'Riskli';

  @override
  String pvCompare(Object last, Object now) {
    return 'Önce $last → şimdi $now';
  }

  @override
  String pvMissing(Object dims) {
    return 'Ölçülmedi: $dims (diğer boyutlar normalize edildi)';
  }

  @override
  String get pvDimBreach => 'İhlaller';

  @override
  String get pvDimAuth => 'Yetkiler';

  @override
  String get pvDimDevice => 'Cihaz';

  @override
  String get pvDimBehavior => 'Davranış';

  @override
  String get pvRBreaches => 'E-posta ihlal veritabanlarında bulundu';

  @override
  String get pvRHighRisk => 'Yüksek riskli platform ihlalleri var';

  @override
  String get pvRAuth => 'Çok fazla aktif yetki';

  @override
  String get pvRDevice => 'İzin kontrol alışkanlığı yetersiz';

  @override
  String get pvShareHint =>
      'Gizlilik puanınızın ekran görüntüsünü alın ve paylaşın';

  @override
  String get importBill => 'Faturaları içe aktar (Alipay/WeChat CSV)';

  @override
  String get language => 'Dil';

  @override
  String get layoutLockedItem => 'Zorunlu';

  @override
  String get bellPreview => 'Önizleme';

  @override
  String get signOutTitle => 'Oturumu kapat';

  @override
  String get signOutConfirm =>
      'Oturum kapatılırken önce sunucuyla eşitleme durumu doğrulanır: eşitlenmişse tüm yerel veriler silinir (sunucu kopyası kalır); değilse kilitleyebilir veya eşitlenmemiş verileri kaybederek çıkabilirsiniz.';

  @override
  String get signOutSyncChecking => 'Sunucuyla eşitleme durumu doğrulanıyor…';

  @override
  String get signOutWipeConfirm =>
      'Verileriniz sunucuyla eşitlendi. Oturumu kapatmak bu cihazdaki TÜM yerel verileri silecek (sunucu kopyası kalır). Cihazı tekrar kullanmak için oturum açıp eşitleyin. Çıkılsın mı?';

  @override
  String get signOutUnsyncedBody =>
      'Bazı veriler sunucuya eşitlenmedi (eşitleme hatası veya yüklenmemiş fotoğraflar). Şimdi çıkmak bu verileri kalıcı olarak kaybettirir. Önce kilitleyip eşitleme bitince çıkabilirsiniz.';

  @override
  String get signOutNoServerBody =>
      'Eşitleme sunucusu yapılandırılmadı; yerel verilerin bulut kopyası yok. Şimdi çıkmak her şeyi kalıcı olarak kaybettirir. Önce kilitleyip eşitlemeyi yapılandırıp sonra çıkabilirsiniz.';

  @override
  String get signOutLockBtn => 'Kilitle (verileri sakla)';

  @override
  String get signOutLockedToast =>
      'Kilitlendi; veriler saklandı. Başarılı eşitlemeden sonra tekrar çıkın';

  @override
  String get signOutExitAnywayBtn =>
      'Yine de çık (eşitlenmemiş verileri kaybet)';

  @override
  String get signOutLoseConfirm =>
      'Eşitlenmemiş veriler kalıcı olarak kaybolacak. Yine de çıkılsın mı?';

  @override
  String get gateRecoverWithCode =>
      'Kurtarma koduyla kurtar (parolayı unuttum)';

  @override
  String get accRecoveryVerifyFailRetryTitle => 'Doğrulama başarısız';

  @override
  String get accRecoveryVerifyFailRetry =>
      'Kod uyuşmuyor — yanlış not alınmış olabilir. Kontrol için tekrar gösterilsin mi?';

  @override
  String get accRecoveryVerifyReshow => 'Tekrar göster';

  @override
  String get screenshotAllowTitle => 'Ekran görüntüsüne izin ver';

  @override
  String get screenshotAllowSub =>
      'Varsayılan kapalı: Android ekran görüntüsü/kayıtı engeller; iOS kayıt sırasında maske gösterir. Açıkken içerim yakalanabilir (kasanın düz metni görünürken koruma yine zorunludur).';

  @override
  String get accSwitchUseRecovery => 'Parolayı mı unuttunuz? Kodla kurtarın';

  @override
  String get accSwitchNeedUrlToken =>
      'Kurtarma yolu önce sunucu adresini ve hesap jetonunu gerektirir';

  @override
  String get accSwitchRecovered =>
      'Kodla kurtarıldı; yeni ana parola belirlendi';

  @override
  String get screenCaptureMask =>
      'Ekran kaydı algılandı — kayıt durana kadar içerik gizli';

  @override
  String get wipeLocalTitle => 'Fabrika ayarlarına dön';

  @override
  String get wipeLocalDone => 'Yeni kurulum durumuna döndürüldü';

  @override
  String get wipeInProgress => 'Yerel veriler temizleniyor, lütfen bekleyin…';

  @override
  String wipeFailed(Object e) {
    return 'Temizleme başarısız: $e\nLütfen tekrar deneyin (kısmî durum kalmaz)';
  }

  @override
  String wipeLocalFailed(Object err) {
    return 'Fabrika ayarına dönme başarısız: $err';
  }

  @override
  String get regPartialTitle => 'Hesap oluşturuldu, şifreleme etkin değil';

  @override
  String regPartialBody(Object err) {
    return 'Kayıt tamamlanmadı: $err\n\nHesabınız oluşturuldu (jeton kaydedildi) ancak şifreleme anahtarı etkin değil. Hesap yönetiminde «Parolayı belirle ve etkinleştir»e dokunun; o zamana kadar cihaz taşıma QR\'u kullanılamaz.';
  }

  @override
  String get cfgQrNeedE2ee =>
      'Şifreleme etkinleşene kadar taşıma QR\'u yok — önce «Parolayı belirle ve etkinleştir»';

  @override
  String get layoutUseDefault => 'Varsayılan düzen';

  @override
  String get catTabExamKinds => 'Tetkik türleri';

  @override
  String get catTabMetricKinds => 'Gösterge türleri';

  @override
  String get kindListAdd => 'Tür ekle';

  @override
  String get kindRemoveTitle => 'Türü sil';

  @override
  String get kindDeleteAction => 'Sil';

  @override
  String get kindRemoveConfirm =>
      'Silinen türler açılır listelerden kaybolur; geçmiş eski değerleri gösterir. Silinsin mi?';

  @override
  String get kindListHint =>
      'Tür sözlüğü (eşitlenir): eklenen türler ilgili form açılır listelerinde görünür.';

  @override
  String kindIdSubtitle(Object id) {
    return 'id $id (yeniden adlandırma kayıtlı veriyi etkilemez)';
  }

  @override
  String get kindNewNameLabel => 'Yeni ad';

  @override
  String get catTabLocations => 'Konumlar';

  @override
  String get locAddRoom => 'Yeni oda';

  @override
  String get locAddSpot => 'Saklama önerisi ekle';

  @override
  String locAddSpotOf(Object room) {
    return '«$room» altına saklama önerisi ekle';
  }

  @override
  String get locRemoveRoom => 'Odayı sil';

  @override
  String locRemoveRoomConfirm(Object room) {
    return '«$room» odası silinince saklama önerileri de silinir (kayıtlı eşyaların konum değerleri etkilenmez). Silinsin mi?';
  }

  @override
  String get locRemoveSpot => 'Saklama önerisini sil';

  @override
  String locRemoveSpotConfirm(Object spot) {
    return '«$spot» saklama önerisi silinsin mi? (kayıtlı eşyaların konum değerleri etkilenmez)';
  }

  @override
  String get locDictHint =>
      'Konum sözlüğü (iki düzeyli öneri): yalnızca form önerileri; silme kayıtlı eşyaları etkilemez.';

  @override
  String get appLockedHint =>
      'Kilitli — tüm verileri açmak için ana parolayı girin';

  @override
  String get appUnlock => 'Kilidi aç';

  @override
  String get newCategoryInline => 'Yeni kategori';

  @override
  String get themeTitle => 'Tema';

  @override
  String get themeAuto => 'Sistemi izle';

  @override
  String get themeClassic => 'Klasik koyu';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeInk => 'Mürekkep';

  @override
  String get themeCeladon => 'Seladon';

  @override
  String get bellSwitchTitle => 'Hatırlatma zili';

  @override
  String get bellSwitchSubtitle =>
      'Hatırlatma anında çalar; bildirime dokunun veya uygulamayı açınca durur (sistem alarm ses akışı)';

  @override
  String get followSystem => 'Sistemi izle';

  @override
  String get notTranslated => 'Henüz çevrilmedi';

  @override
  String get sectionAccounts => 'Hesaplar';

  @override
  String get accountNew => 'Yeni hesap';

  @override
  String get accountEdit => 'Hesabı düzenle';

  @override
  String get accountName => 'Hesap adı';

  @override
  String get kindSavings => 'Tasarruf';

  @override
  String get kindCredit => 'Kredi kartı';

  @override
  String get kindVirtualWallet => 'Sanal cüzdan';

  @override
  String get accountCurrency => 'Para birimi';

  @override
  String get accountInstitution => 'Kurum (isteğe bağlı)';

  @override
  String get initialBalance => 'Açılış bakiyesi (CNY, negatif olabilir)';

  @override
  String get targetBalance =>
      'Hedef bakiye (fark düzeltme kaydı olarak yazılır)';

  @override
  String get accBalanceInvalid =>
      'Geçersiz bakiye biçimi (eksi olabilir, en fazla 2 basamak)';

  @override
  String get accountDeleteTitle => 'Hesabı sil';

  @override
  String accountDeleteConfirm(Object name) {
    return '«$name» silinsin mi?\nİşlemleri kalır (hesap alanı boşaltılır); açılış bakiyesi satırı da silinir.';
  }

  @override
  String get toastAccountNameRequired => 'Hesap adı gerekli';

  @override
  String get setInitialBalance => 'Açılış bakiyesi';

  @override
  String get accountPicker => 'Hesap';

  @override
  String get uncategorizedFunds => 'Kategorisiz';

  @override
  String get transferTab => 'Transfer';

  @override
  String transferFromAmount(Object symbol) {
    return 'Tutar ($symbol) *';
  }

  @override
  String get initialBalanceRow => 'Açılış bakiyesi';

  @override
  String get balanceAdjustRow => 'Bakiye düzeltmesi';

  @override
  String balanceInline(Object amount) {
    return 'Bakiye $amount';
  }

  @override
  String transferToLine(Object name) {
    return '$name hesabına transfer';
  }

  @override
  String get rateInvalid => 'Geçersiz kur (pozitif olmalı)';

  @override
  String transferRateLabel(Object from, Object to) {
    return 'Kur (1 $from = $to)';
  }

  @override
  String get transferRateHint =>
      'Günün kuru varsa otomatik dolar; düzenlenebilir';

  @override
  String transferReceiveEstimate(Object symbol, Object amount) {
    return 'Alınacak ≈ $symbol$amount';
  }

  @override
  String get transferFrom => 'Gönderen hesap';

  @override
  String get transferTo => 'Alıcı hesap';

  @override
  String get transferSameAccount => 'Gönderen ve alıcı hesap aynı olamaz';

  @override
  String transferDone(Object filename) {
    return 'Şifreli paket oluşturuldu: $filename';
  }

  @override
  String get emptyMonth => 'Bu ay kayıt yok. Eklemek için +\'ya dokunun';

  @override
  String get amountInvalid => 'Geçersiz tutar (en fazla 2 basamak)';

  @override
  String get pickCategoryFirst => 'Önce kategori seçin';

  @override
  String get amountLabel => 'Tutar (CNY)';

  @override
  String get noteOptional => 'Not (isteğe bağlı)';

  @override
  String get today => 'Bugün';

  @override
  String get save => 'Kaydet';

  @override
  String yearLabel(Object year) {
    return '$year';
  }

  @override
  String get balance => 'Bakiye';

  @override
  String get ledgerSummaryIncome => 'Gelir';

  @override
  String get ledgerSummaryExpense => 'Gider';

  @override
  String ledgerHeroSub(Object month, Object book, Object count) {
    return '$month · $book · $count defter';
  }

  @override
  String get ledgerDomainSettings => 'Kayıt ayarları';

  @override
  String get ledgerBookAll => 'Tümü';

  @override
  String get ledgerDomainBooks => 'Defterler · hesaplar · kategoriler';

  @override
  String get ledgerDomainBooksSub => 'Defter, hesap ve kategorileri yönetin';

  @override
  String itemsSegVault(Object n) {
    return 'Kasa $n';
  }

  @override
  String get itemsDomainSettings => 'Eşya ayarları';

  @override
  String get itemsDomainCats => 'Eşya kategorileri ve konumlar';

  @override
  String get itemsDomainCatsSub =>
      'Eşya kategorilerini ve konum sözlüğünü yönetin';

  @override
  String get todayHeroTitle => 'Bugün';

  @override
  String todayHeroSub(Object date, Object n, Object m) {
    return '$date · $n görev · $m takip';
  }

  @override
  String todayDigestExpense(Object amount) {
    return 'Bu ayın harcaması: $amount';
  }

  @override
  String todayTodoSummary(num n, num m) {
    return 'Bugün $n yapılacak ($m gecikmiş)';
  }

  @override
  String get todayViewAll => 'Tümünü gör (Ajanda)';

  @override
  String todayDigestRemind(Object n) {
    return '$n eşya hatırlatması';
  }

  @override
  String get segChecklist => 'Listeler';

  @override
  String get segForget => 'Notlar';

  @override
  String get paletteSearchBtn => 'Ara';

  @override
  String get paletteRecordGroup => 'Veri';

  @override
  String get paletteRecordSub => 'kayıt';

  @override
  String get setGroupAccountData => 'Hesap ve veri';

  @override
  String get setGroupMe => 'Hesap';

  @override
  String get setGroupMyData => 'Veri';

  @override
  String get accDangerZone => 'Tehlikeli bölge';

  @override
  String get autoLockTitle => 'Otomatik kilit';

  @override
  String get autoLockEnable => 'Otomatik kilit';

  @override
  String get autoLockOnPause => 'Uygulamadan çıkınca kilitle';

  @override
  String get autoLockOnSystemLock => 'Ekran kilitlendiğinde kilitle';

  @override
  String get autoLockIdleLabel =>
      'Boştayken kilitle (uygulama açık ama kullanılmıyor)';

  @override
  String get autoLockIdleNever => 'Asla';

  @override
  String autoLockIdleMinutes(String n) {
    return '$n dk';
  }

  @override
  String get autoLockIdleCustom => 'Özel';

  @override
  String get autoLockIdleMinUnit => 'dk';

  @override
  String get bioUnlockTitle => 'Biyometrik hızlı kilit açma';

  @override
  String get bioUnlockSub =>
      'Ana parola yerine parmak izi/yüz (yalnızca açma anahtarı saklanır, parolanın kendisi değil)';

  @override
  String get bioUnlockNoLockHint =>
      'Hiçbir otomatik kilit etkin değil (asla kilitlenmez), hızlı kilit açma gerekmez';

  @override
  String get bioUnlockEnableTitle => 'Biyometrik açmayı etkinleştir';

  @override
  String get categoryPickerTitle => 'Kategori seçin';

  @override
  String get memberPicker => 'Üye';

  @override
  String get memberPickerNone => 'Belirtilmedi';

  @override
  String get memberNameLabel => 'Üye adı';

  @override
  String get bioUnlockEnableBody =>
      'Etkinleştirmek için ana parolayı girin — güvenli depoya yalnızca açma anahtarı kaydedilir (parolanın kendisi değil), biyometrik doğrulamadan sonra hızlı açma için kullanılır.';

  @override
  String get seedResetTitle => 'Hazır verileri yeniden oluştur';

  @override
  String get seedResetSub =>
      'Hazır defterler/kategoriler/üyeler mevcut dilde yeniden oluşturulur (kendi verileriniz etkilenmez)';

  @override
  String get seedResetConfirm =>
      'Hazırlıklar geçerli dil adlarına sıfırlanacak (yeniden adlandırılmış hazır öğeler ve kendi verileriniz kalır). Devam edilsin mi?';

  @override
  String seedResetDone(Object n) {
    return '$n hazır satır yeniden oluşturuldu';
  }

  @override
  String get bioUnlockAuthReason =>
      'Hızlı açmayı etkinleştirmek için biyometriyi doğrulayın';

  @override
  String get bioUnlockOn => 'Biyometrik açma etkin';

  @override
  String get bioUnlockBtn => 'Biyometrikle aç';

  @override
  String get bioUnlockNotAvail => 'Bu cihazda biyometri yok';

  @override
  String get itemsSegVaultPlain => 'Kasa';

  @override
  String get setGroupSafety => 'Güvenlik';

  @override
  String get setGroupLook => 'Kişiselleştirme';

  @override
  String get setGroupAbout => 'Yardım merkezi';

  @override
  String get setGroupSecurity => 'Güvenlik ve davranış';

  @override
  String get setGroupSmart => 'Akıllı';

  @override
  String get setGroupSub => 'Abonelikler';

  @override
  String get setFabPos => 'Ekle düğmesi konumu';

  @override
  String get setFabLeft => 'Sol alt';

  @override
  String get setFabLeftHint => '«Ekle» düğmesini sol alta taşı (solaklar için)';

  @override
  String get privacySectionName => 'Gizlilik';

  @override
  String get healthDomainCats => 'Sağlık türleri';

  @override
  String get itemStatusInPlace => 'Mevcut';

  @override
  String get itemStatusField => 'Durum';

  @override
  String get itemStatusLentOut => 'Ödünç verildi';

  @override
  String get itemStatusTransferred => 'Devredildi';

  @override
  String get itemStatusConfiscated => 'Zabaya alındı';

  @override
  String get itemStatusLost => 'Kayıp';

  @override
  String get itemStatusDiscarded => 'Atıldı';

  @override
  String get itemStatusConsumed => 'Tüketildi';

  @override
  String get itemStatusSold => 'Satıldı';

  @override
  String get itemEventLend => 'Ödünç ver';

  @override
  String get itemEventReturn => 'İade al';

  @override
  String get itemEventTransfer => 'Devret';

  @override
  String get itemEventConfiscate => 'Zabaya alma';

  @override
  String get itemEventLose => 'Kayıp';

  @override
  String get itemEventDiscard => 'Atma';

  @override
  String get itemEventConsume => 'Tüketim';

  @override
  String get itemEventSell => 'Satış';

  @override
  String get itemEventNote => 'Not';

  @override
  String get reminderWarranty => 'Garanti';

  @override
  String get reminderValid => 'Geçerlilik';

  @override
  String get reminderReturnDue => 'İade tarihi';

  @override
  String get reminderTrial => 'Deneme bitişi';

  @override
  String get reminderPremium => 'Otomatik yenileme';

  @override
  String get reminderGrace => 'Süresi doldu — ödemeyi onaylayın';

  @override
  String get reminderClaim => 'Hasar bildirim süresi';

  @override
  String get warrantyFilterLabel => 'Garanti';

  @override
  String get warrantyAll => 'Tüm eşyalar';

  @override
  String get warrantyIn => 'Garantide';

  @override
  String get warrantyExpiring => 'Dolmak üzere';

  @override
  String get warrantyExpired => 'Doldu';

  @override
  String warrantyLeft(Object n) {
    return '$n gün kaldı';
  }

  @override
  String warrantyExpiredAgo(Object n) {
    return '$n gün önce doldu';
  }

  @override
  String get subTitle => 'Abonelikler';

  @override
  String get subMonthlyTotal => 'Aylık toplam';

  @override
  String get subYearlyTotal => 'Yıllık toplam';

  @override
  String get subCycleMonthly => 'Aylık';

  @override
  String get subCycleQuarterly => 'Üç aylık';

  @override
  String get subCycleYearly => 'Yıllık';

  @override
  String subLastCharge(Object date) {
    return 'Son $date';
  }

  @override
  String subNextExpected(Object date) {
    return 'Sonraki ~$date';
  }

  @override
  String subChargeCount(Object n) {
    return '$n ödeme';
  }

  @override
  String get subEmpty => 'Yinelenen ödeme algılanmadı';

  @override
  String get subEmptyHint =>
      'Aynı not + tutar en az iki kez istikrarlı aralıkla tekrarlanınca algılanır. Notu收款方 yazın (örn. \'video üyeliği\') — daha isabetli.';

  @override
  String get subToItem => 'Eşya olarak oluştur';

  @override
  String get subIgnore => 'Yoksay';

  @override
  String get subCreated =>
      'Abonelik eşyası oluşturuldu (yenileme hatırlatmaları etkin)';

  @override
  String get subEntryTooltip => 'Abonelikler';

  @override
  String get kindPhysical => 'Fiziksel';

  @override
  String get kindVirtual => 'Sanal';

  @override
  String get itemsTitle => 'Eşyalar';

  @override
  String get filterAll => 'Tümü';

  @override
  String get showTerminal => 'Çıkanları göster (devredilen/atılan vb.)';

  @override
  String get hideTerminal => 'Çıkanları gizle';

  @override
  String get itemsEmpty => 'Eşya yok. Eklemek için +\'ya dokunun';

  @override
  String get filterCategory => 'Kategori';

  @override
  String get filterAllCategories => 'Tüm kategoriler';

  @override
  String get filterStatus => 'Durum';

  @override
  String get filterAllStatuses => 'Tüm durumlar';

  @override
  String get menuReturn => 'İade';

  @override
  String get menuGiveAway => 'Hediye et';

  @override
  String get menuReportLost => 'Kayıp bildir';

  @override
  String get menuDiscard => 'At';

  @override
  String get menuRestore => 'Listeye geri al';

  @override
  String get menuAddNote => 'Not ekle';

  @override
  String get menuHistory => 'Olay geçmişi';

  @override
  String restoreConfirm(Object name, Object status) {
    return '«$name» şu anda $status. Ana listeye geri alınsın mı? Orijinal geçmiş korunur ve bir geri alma notu eklenir.';
  }

  @override
  String get restoreDone => 'Geri alındı';

  @override
  String daysOverdue(Object n) {
    return '$n gün gecikmiş';
  }

  @override
  String get dueToday => 'Bugün bitiyor';

  @override
  String daysLeft(Object n) {
    return '$n gün kaldı';
  }

  @override
  String get itemNew => 'Yeni eşya';

  @override
  String get itemEdit => 'Eşyayı düzenle';

  @override
  String get kindHint =>
      'Yeni türleri önce Yönetim → Eşya Kategorileri\'nde oluşturun';

  @override
  String get fieldName => 'Ad';

  @override
  String get fieldCategory => 'Kategori';

  @override
  String get fieldQuantity => 'Adet';

  @override
  String get fieldPrice => 'Fiyat (CNY)';

  @override
  String get fieldReturnDays => 'Deneme (gün)';

  @override
  String get fieldAcquiredDate => 'Alım tarihi';

  @override
  String get fieldLocationRoom => 'Konum · Nerede';

  @override
  String get fieldLocationSpot => 'Konum · Tam yeri';

  @override
  String get suggestionsHint =>
      'Doldurmak için dokunun · silmek için basılı tutun';

  @override
  String get noMatchHint =>
      'Uygun öneri yok. Serbestçe yazın (kaydedince hatırlanır)';

  @override
  String removeRoomConfirm(Object name) {
    return '«$name» önerisi silinsin mi?';
  }

  @override
  String get removeRoomImpact =>
      'İlgili alt öneriler de silinir. Yalnızca önerileri etkiler, kayıtlı eşyaları değil.';

  @override
  String removeSpotConfirm(Object name) {
    return '«$name» önerisi silinsin mi?';
  }

  @override
  String removeSpotImpact(Object room) {
    return 'Yalnızca «$room» altındaki önerileri etkiler, kayıtlı eşyaları değil.';
  }

  @override
  String get pickRoomFirst =>
      'Önce soldan «Nerede» seçin; «Tam yeri» ona göre gelir';

  @override
  String get fieldWarranty => 'Garanti bitişi';

  @override
  String get photoSectionTitle => 'Fotoğraflar';

  @override
  String get photoAdd => 'Ekle';

  @override
  String get photoMissing => 'Foto bu cihazda değil';

  @override
  String get photoMissingHint =>
      'Fotoğraflar uçtan uca şifreli eşitlenir; bu henüz gelmedi — ekleyen cihazda eşitleyip tekrar deneyin';

  @override
  String get photoPreviewTitle => 'Fotoğraf';

  @override
  String get photoDelete => 'Fotoğrafı sil';

  @override
  String get photoDeleteTitle => 'Fotoğrafı sil';

  @override
  String get photoDeleteConfirm =>
      'Bu fotoğraf silinsin mi? Kayıt küçük resmi de gider.';

  @override
  String get photoFileMissing =>
      'Foto ne cihazda ne de şifreli bulut kanalında bulundu (çekme denendi; kaynağı eşitleyip tekrar deneyin)';

  @override
  String get fieldIssuer => 'İhraç eden';

  @override
  String get fieldValidUntil => 'Geçerlilik bitişi';

  @override
  String get unlimited => 'Süresiz';

  @override
  String get unlimitedLabel => 'Süresiz (uzun vadeli)';

  @override
  String get unset => 'Ayarlanmadı';

  @override
  String get fieldWebsite => 'Web sitesi';

  @override
  String get websiteHint => 'örn. www.iqiyi.com';

  @override
  String get fieldAccountRef => 'Bağlı hesap';

  @override
  String get accountRefHint =>
      'Kullanıcı adı/telefon/e-posta (şifre saklamayın; şifre yöneticisi kullanın)';

  @override
  String get fieldBalance => 'Değer/bakiye (CNY)';

  @override
  String get autoRenew => 'Otomatik yenileme';

  @override
  String get toastNameRequired => 'Ad gerekli';

  @override
  String get toastCategoryRequired => 'Kategori seçin';

  @override
  String get toastPriceInvalid => 'Geçersiz fiyat (en fazla 2 basamak)';

  @override
  String get toastBalanceInvalid => 'Geçersiz bakiye';

  @override
  String get btnUpdate => 'Güncelle';

  @override
  String get deleteItem => 'Sil';

  @override
  String get deleteItemTitle => 'Eşyayı sil';

  @override
  String deleteItemConfirm(Object name) {
    return '«$name» silinsin mi?\nListeden kaybolur (olay geçmişi veritabanında kalır).';
  }

  @override
  String recordEventTitle(Object name) {
    return '$name · Olay Kaydet';
  }

  @override
  String get eventTypeLabel => 'Olay türü';

  @override
  String get eventOther => 'Diğer (özel)';

  @override
  String get customTypeLabel => 'Özel tür';

  @override
  String get customTypeHint => 'örn. Tamir / Kuru temizleme';

  @override
  String get eventDateLabel => 'Olay tarihi';

  @override
  String get counterpartyLabel => 'İlgili kişi';

  @override
  String get counterpartyRequired => 'İlgili kişi';

  @override
  String get counterpartyHint => 'kime / kimden / kim zabaya aldı';

  @override
  String get expectedReturnLabel => 'Beklenen iade';

  @override
  String get toastTypeRequired => 'Olay türünü seçin veya yazın';

  @override
  String get toastCounterpartyRequired =>
      'İlgili kişiyi girin (kime/kimden/kim)';

  @override
  String get toastReturnDateRequired => 'İade tarihini seçin';

  @override
  String get btnRecord => 'Kaydet';

  @override
  String get noteLabel => 'Not';

  @override
  String get itemCategoriesTitle => 'Eşya kategorileri';

  @override
  String get newKind => 'Yeni tür';

  @override
  String categoryWithCount(Object name, Object n) {
    return '$name ($n)';
  }

  @override
  String newTopCategoryKind(Object kind) {
    return 'Yeni üst kategori ($kind)';
  }

  @override
  String get newKindTitle => 'Tür adı';

  @override
  String get disableKeepHistoryItems => 'Devre dışı bırak (eşyalar korunur)';

  @override
  String get defaultCategoryName => 'Diğer';

  @override
  String eventsHistoryTitle(Object name) {
    return 'Olay geçmişi · $name';
  }

  @override
  String get noEvents => 'Henüz olay yok';

  @override
  String loadFailed(Object e) {
    return 'Yüklenemedi: $e';
  }

  @override
  String expectedReturnOn(Object date) {
    return '$date kadar iade';
  }

  @override
  String get cfgShowQr => 'Cihaz taşıma QR\'ı';

  @override
  String get cfgQrNeedSaved => 'Önce sunucu adresi ve jetonu doldurun';

  @override
  String get cfgQrHint =>
      'Kodu tarayın (veya aşağıdaki 8 hanel eşleştirme kodunu girin), sonra yeni cihazda ana parolayı girin. Kod tek kullanımlık, 10 dakika geçerli.';

  @override
  String get cfgQrInvalid => 'Geçerli bir yapılandırma kodu değil';

  @override
  String cfgQrExpiry(Object t) {
    return '$t kadar geçerli (tek kullanım; süresi geçince yeniden üretin)';
  }

  @override
  String get cfgQrLegacyHint =>
      'Eski yapılandırma kodu (kimlik bilgisi taşıyordu) içe aktarıldı — taşıma için yeni eşleştirme kodunu kullanın (cihazlar ayrı ayrı tanınabilir kalır).';

  @override
  String get cfgQrImported => 'Dolduruldu — kontrol edip Kaydet\'e dokunun';

  @override
  String get cfgQrScanHint =>
      'Diğer cihazda gösterilen yapılandırma QR\'ına doğrultun';

  @override
  String scanCameraFailed(Object detail) {
    return 'Kamera başlatılamadı: $detail';
  }

  @override
  String get syncSaved => 'Kaydedildi';

  @override
  String get syncUnsaved => 'Kaydedilmedi';

  @override
  String get syncNow => 'Şimdi eşitle';

  @override
  String get syncNever => 'Hiç eşitlenmedi';

  @override
  String get syncSyncing => 'Eşitleniyor…';

  @override
  String get syncNotConfigured => 'Sunucu yapılandırılmadı';

  @override
  String syncOk(Object pushed, Object pulled) {
    return 'Tamam: gönderilen $pushed / alınan $pulled';
  }

  @override
  String syncFailed(Object error) {
    return 'Başarısız: $error';
  }

  @override
  String get importTitle => 'Faturaları içe aktar';

  @override
  String get csvFileLabel => 'CSV faturalar';

  @override
  String get pickCsv => 'CSV fatura dosyası seçin';

  @override
  String get repick => 'Dosyayı yeniden seç';

  @override
  String get importHint =>
      'Alipay / WeChat / Qianji / SuiShouJi / JD Finance CSV\'lerini destekler (GBK ve UTF-8).\nİade, bekleyen, transfer ve hariç tutulan satırlar otomatik atlanır; aynı dosyayı tekrar içe aktarmak 0 yeni verir.';

  @override
  String get importUnrecognized =>
      'Fatura biçimi tanınamadı: desteklenen kaynak başlığı bulunamadı.\nDesteklenenler: Alipay / WeChat / Qianji / SuiShouJi / JD Finance.\nOrijinal CSV\'yi dışa aktardığınızdan emin olun (Excel\'den yeniden kaydedilmemiş).';

  @override
  String readFileFailed(Object e) {
    return 'Dosya okunamadı: $e';
  }

  @override
  String get noBook => 'Kullanılabilir defter yok. Önce Yönetim\'den oluşturun';

  @override
  String missingCategory(Object n) {
    return '$n satır kategorisiz (otomatik eşleme ıskaladı). Tek tek seçin veya başka kategori kullanın.';
  }

  @override
  String get confirmImport => 'İçe aktar';

  @override
  String importDone(Object added, Object dup, Object invalid) {
    return 'Bitti: $added eklendi, $dup kopya atlandı, $invalid geçersiz atlandı';
  }

  @override
  String summarySource(Object src) {
    return 'Kaynak: $src';
  }

  @override
  String summaryImportable(Object n) {
    return '$n içe aktarılabilir';
  }

  @override
  String summaryDup(Object n) {
    return '$n kopya';
  }

  @override
  String summaryNoMap(Object n) {
    return '$n kategori bekliyor';
  }

  @override
  String summarySkipped(Object n) {
    return '$n otomatik atlandı (iade/bekleyen/hariç vb.)';
  }

  @override
  String get noCategoryLabel => 'Kategorisiz';

  @override
  String skipPrefix(Object reason) {
    return 'Atla: $reason';
  }

  @override
  String get dupRow => 'Kopya (aynı parmak izine sahip kayıt mevcut)';

  @override
  String get suspectedDup =>
      'Olası kopya: mevcut kayıtla saat ve tutar aynı (not farklı) — aynıysa içe aktarmayı iptal edin';

  @override
  String get txnDetailTitle => 'İşlem ayrıntıları';

  @override
  String get detailKind => 'Tür';

  @override
  String get detailCategory => 'Kategori';

  @override
  String get detailAmount => 'Tutar';

  @override
  String get detailAccount => 'Hesap';

  @override
  String get detailBalanceAfter => 'Sonraki bakiye';

  @override
  String get detailTransferTo => 'Alıcı hesap';

  @override
  String get detailReceived => 'Alınan';

  @override
  String get detailRate => 'Kur';

  @override
  String rateOneTo(Object from, Object rate, Object to) {
    return '1 $from = $rate $to';
  }

  @override
  String get detailCurrency => 'Para birimi';

  @override
  String get detailNote => 'Not';

  @override
  String get detailTags => 'Etiketler';

  @override
  String get detailOccurredAt => 'İşlem zamanı';

  @override
  String get detailCreatedAt => 'Kayıt zamanı';

  @override
  String get detailUuid => 'ID';

  @override
  String get noNote => 'Not yok';

  @override
  String get kindTransferRow => 'Transfer';

  @override
  String get detailDelete => 'Bu işlemi sil';

  @override
  String get currentBalanceLabel => 'Mevcut bakiye';

  @override
  String get accountTxns => 'İşlemler';

  @override
  String get accountTxnsEmpty => 'Henüz işlem yok';

  @override
  String fromAccountLine(Object name) {
    return '$name hesabından';
  }

  @override
  String get trashTitle => 'Çöp kutusu';

  @override
  String get trashScopeLedger => 'Kayıt çöp kutusu';

  @override
  String get trashScopeItems => 'Eşya çöp kutusu';

  @override
  String get trashScopeHealth => 'Sağlık çöp kutusu';

  @override
  String get trashScopeToday => 'Ajanda çöp kutusu';

  @override
  String get trashEmpty => 'Çöp kutusu boş';

  @override
  String get addFirstTxn => 'İlk kaydı gir';

  @override
  String trashCount(Object n) {
    return '$n silinmiş kayıt';
  }

  @override
  String get trashSub =>
      'Silinen kayıtlar burada durur ve dilediğiniz an geri alınabilir';

  @override
  String get restore => 'Geri al';

  @override
  String get movedToTrash => 'Çöp kutusuna taşındı';

  @override
  String selectionCount(num n) {
    return '$n seçildi';
  }

  @override
  String get selectionAll => 'Tümünü seç';

  @override
  String deletedAtLine(Object time) {
    return 'Silinme: $time';
  }

  @override
  String get trashTabDeleted => 'Silinmiş';

  @override
  String get trashTabConflicts => 'Çakışma geçmişi';

  @override
  String get conflictEmpty => 'Henüz çakışma anlık görüntüsü yok';

  @override
  String get conflictSub =>
      'Eşitleme çakışmasında ezilen sürümler 30 gün saklanır ve geri alınabilir';

  @override
  String conflictLine(Object loser, Object winner) {
    return '$loser sürümü · $winner tarafından ezildi';
  }

  @override
  String get healthEmpty => 'Henüz muayene kaydı yok';

  @override
  String get healthAdd => 'Muayene ekle';

  @override
  String get healthEdit => 'Muayeneyi düzenle';

  @override
  String healthDatePick(Object date) {
    return 'Muayene tarihi $date';
  }

  @override
  String get healthOrg => 'Kurum';

  @override
  String get healthDepartment => 'Bölüm';

  @override
  String get healthDoctor => 'Doktor';

  @override
  String get healthChiefComplaint => 'Başvuru şikayeti';

  @override
  String get healthDiagnosis => 'Teşhis (doktorun ifadesiyle)';

  @override
  String get healthTreatment => 'Tedavi/reçete özeti';

  @override
  String get healthFollowupPick => 'Kontrol tarihi (isteğe bağlı)';

  @override
  String healthFollowupOn(Object date) {
    return 'Kontrol $date';
  }

  @override
  String get healthFollowupClear => 'Kontrol tarihini kaldır';

  @override
  String get healthNote => 'Not';

  @override
  String get healthVisitFallback => 'Muayene';

  @override
  String get healthFollowupGen => 'Kontrol ajandası oluştur';

  @override
  String get healthFollowupDone => 'Kontrol ajandası oluşturuldu';

  @override
  String healthFollowupSchTitle(Object where) {
    return 'Kontrol: $where';
  }

  @override
  String healthYearLabel(Object y) {
    return '$y';
  }

  @override
  String get healthConsentTitle => 'Sağlık kayıtlarını aç';

  @override
  String get healthConsentAgree => 'Kabul et ve aç';

  @override
  String get healthConsentLater => 'Şimdi değil';

  @override
  String get healthConsentP1 =>
      'Kaydedilenler: muayene kayıtları, ilaç planları ve sağlık göstergeleri; hepsini siz elle girersiniz.';

  @override
  String get healthConsentP2 =>
      'Nerede saklanır: yalnızca bu cihazda (yerel şifreli); sağlık verilerinin bulut eşitlemesi her zaman uçtan uca şifreleme ister.';

  @override
  String get healthConsentP3 =>
      'Saklama süresi: tamamen sizin kontrolünüzde — tek tek silebilir veya tüm sağlık verilerini dilediğiniz an temizleyebilirsiniz.';

  @override
  String get healthConsentP4 =>
      'Abscondix tıbbi tavsiye, teşhis veya tedavi sunmaz — bu özellik yalnızca kayıt ve hatırlatma içindir.';

  @override
  String get healthTabVisits => 'Muayeneler';

  @override
  String get healthTabMetrics => 'Göstergeler';

  @override
  String get metricEmpty =>
      'Gösterge yok — türe göre süzmek için bir tane ekleyin';

  @override
  String get metricAdd => 'Gösterge ekle';

  @override
  String get metricTrendTitle => 'Trend özeti';

  @override
  String get metricEdit => 'Göstergeyi düzenle';

  @override
  String metricDatePick(Object date) {
    return 'Ölçüm $date';
  }

  @override
  String get metricTypeLabel => 'Gösterge türü';

  @override
  String get metricTypeBp => 'Tansiyon';

  @override
  String get metricTypeGlucose => 'Kan şekeri';

  @override
  String get metricTypeWeight => 'Kilo';

  @override
  String get metricTypeHeight => 'Boy';

  @override
  String get metricTypeHr => 'Nabız';

  @override
  String get metricTypeTemp => 'Ateş';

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
  String get metricValueLabel => 'Değer';

  @override
  String get metricValueRequired => 'Değer gerekli';

  @override
  String get metricValueHint => 'örn. 120/80 veya 65.5';

  @override
  String get metricAll => 'Tümü';

  @override
  String get metricLatest => 'En yeni';

  @override
  String get metricEarliest => 'En eski';

  @override
  String get metricCount => 'Sayı';

  @override
  String metricCountN(Object n) {
    return '$n kayıt';
  }

  @override
  String syncWarnBadCipherSkip(Object n) {
    return 'Eski anahtarla şifrelenmiş $n satır atlandı (sunucudaki anahtar değişiminden önceki veriler; mevcut anahtarla okunamıyor, yok sayıldı)';
  }

  @override
  String get syncWarnGatedStalePush =>
      'Yeni rotalar (ajanda/kasa/sağlık) gönderilemedi — sunucu yükseltmesinden sonra otomatik düzelir, işlem gerekmez';

  @override
  String get syncWarnGatedStalePull =>
      'Yeni rotalar (ajanda/kasa/sağlık) alınamadı — sunucu yükseltmesinden sonra otomatik düzelir';

  @override
  String syncWarnPhotoBlobFailed(Object detail) {
    return 'Foto kanalı başarısız: $detail';
  }

  @override
  String syncWarnPhotoBlobDropped(Object n) {
    return 'Foto kanalı doğrulamayı geçemeyen $n bloğu attı';
  }

  @override
  String get healthTabMeds => 'İlaçlar';

  @override
  String get medEmpty => 'Henüz ilaç planı yok';

  @override
  String get medAdd => 'İlaç ekle';

  @override
  String get medEdit => 'İlacı düzenle';

  @override
  String get medName => 'İlaç adı';

  @override
  String get medDosage => 'Doz (örn. 1 tablet 250mg)';

  @override
  String get medTimes => 'Günlük saatler';

  @override
  String get medAddTime => 'Saat ekle';

  @override
  String medStartPick(Object date) {
    return 'Başlangıç $date';
  }

  @override
  String get medEndPick => 'Bitiş tarihi (boş = süresiz)';

  @override
  String medEndsOn(Object date) {
    return '$date kadar';
  }

  @override
  String get medEndClear => 'Bitiş tarihini kaldır';

  @override
  String get medOngoing => 'Süresiz';

  @override
  String get medRemind => 'Saatlerinde hatırlat';

  @override
  String get medRemindOn => 'Hatırlatma açık';

  @override
  String get healthTabExams => 'Tetkikler';

  @override
  String get examEmpty => 'Henüz tetkik kaydı yok';

  @override
  String get examAdd => 'Tetkik ekle';

  @override
  String get examEdit => 'Tetkiki düzenle';

  @override
  String examDatePick(Object date) {
    return 'Tetkik tarihi $date';
  }

  @override
  String get examKind => 'Tetkik türü';

  @override
  String get examKindExam => 'Checkup';

  @override
  String get examKindBlood => 'Kan testi';

  @override
  String get examKindImaging => 'Görüntüleme';

  @override
  String get examKindOther => 'Diğer';

  @override
  String get examOrg => 'Kurum';

  @override
  String get examItems =>
      'Kalemler ve sonuçlar (satır başına bir tane, ör.: tam kan normal)';

  @override
  String get examConclusion => 'Sonuç';

  @override
  String examPhotoN(Object n) {
    return '$n fotoğraf';
  }

  @override
  String exportRowsN(Object n) {
    return '$n satır';
  }

  @override
  String get photoImageFilter => 'Görseller';

  @override
  String get photoSourceTakeCamera => 'Foto çek';

  @override
  String get photoSourceFromGallery => 'Galeriden seç';

  @override
  String get photoSourceTitle => 'Fotoğraf ekle';

  @override
  String get kitTitle => 'Acil durum paketi';

  @override
  String get kitIntro =>
      'Önemli verilerinizi önceden paketleyip güvenilir bir kişiye emanet edin — bir kaza hesabınıza erişiminizi engellerse diye. İstek bir bekleme süresi başlatır; dilediğiniz an veto edebilir, normal kullanım teslimi otomatik erteler. Paketler uçtan uca şifreli — sunucu okuyamaz.';

  @override
  String get kitWaitDays => 'Bekleme süresi';

  @override
  String get kitWaitDaysCustom => 'Özel gün sayısı';

  @override
  String kitWaitDaysInvalid(Object min, Object max) {
    return 'Özel bekleme süresi $min-$max gün olmalı';
  }

  @override
  String kitMaterialBody(Object url, Object code) {
    return 'Abscondix Acil Durum Paketi teslim materyali\nBağlantı: $url\nKod: $code\nBağlantıyı açıp kodu girin (bekleme süresinden sonra).';
  }

  @override
  String get kitWaitDaysHint =>
      'Kişi istekten sonra N gün bekler; uygulamayı her açışınız süreyi öteler.';

  @override
  String get kitDaysUnit => 'gün';

  @override
  String get kitDomains => 'Paket kapsamı';

  @override
  String get kitVaultPick =>
      'Kasa kayıtları (varsayılan kapalı; kişi bu kimlik bilgilerini kalıcı olarak düz metin elde eder)';

  @override
  String get kitVaultEmpty => 'Kasada kayıt yok';

  @override
  String get kitNote => 'Mesaj';

  @override
  String get kitNoteHint => 'Kişiye notlarınız (isteğe bağlı)';

  @override
  String get kitContacts => 'Kişiler (1-3, her birinin kendi düzeyi)';

  @override
  String get kitAddContact => 'Kişi ekle';

  @override
  String get kitClaimCode => 'Teslim kodu';

  @override
  String get kitRegenerate => 'Yeniden üret';

  @override
  String get kitSave => 'Paketle ve kaydet';

  @override
  String get kitSavedTitle => 'Paketlendi — teslim materyallerini şimdi iletin';

  @override
  String get kitClaimMaterialHint =>
      'Materyalleri (bağlantı + kod) bant dışı iletin; bağlantıyı açıp kodu girmek yeter (bekleme süresinden sonra). Kod, kişiyi düzenlerken yeniden üretilebilir — en güncel materyalleri güvenle saklayın.';

  @override
  String get kitSlotLabel => 'Yuva';

  @override
  String get kitMaterialCopied => 'Teslim edildi, kapat';

  @override
  String get kitErrNoContact => 'En az bir kişi ekleyin';

  @override
  String get kitErrNoContent => 'En az bir kapsam veya kasa kaydı seçin';

  @override
  String get kitStatusTitle => 'Paket durumu';

  @override
  String get kitBlobSize => 'Paket boyutu';

  @override
  String get kitUpdatedAt => 'Güncellendi';

  @override
  String get kitRequests => 'Erişim istekleri';

  @override
  String get kitNoRequests => 'Bekleyen istek yok';

  @override
  String get kitRequestedAt => 'İstendi';

  @override
  String get kitReadyAt => 'Teslim';

  @override
  String get kitVeto => 'Veto';

  @override
  String get kitVetoDone => 'İstek veto edildi';

  @override
  String get kitVetoFail => 'Veto başarısız, tekrar deneyin';

  @override
  String get kitClaimMaterialTitle => 'Teslim materyalleri';

  @override
  String get kitMaterialsLocked => 'Kasa kilitli — materyaller kullanılamaz';

  @override
  String get kitLoadFail => 'Paket verileri yüklenemedi (ağ/sunucu erişilemez)';

  @override
  String get kitRepack => 'Yeniden paketle';

  @override
  String get kitDelete => 'Paketi sil';

  @override
  String get kitConfirmDelete =>
      'Kişi artık teslim alamaz (alınmış içerik geri alınamaz). Silinsin mi?';

  @override
  String get kitDeleted => 'Paket silindi';

  @override
  String get kitDeleteFail => 'Silme başarısız, tekrar deneyin';

  @override
  String get kitShareButton => 'Paylaş / görseli kaydet';

  @override
  String get kitCopyButton => 'Metni kopyala';

  @override
  String get kitCopiedDone => 'Materyaller kopyalandı';

  @override
  String get kitShareUnsupported =>
      'Sistem paylaşımı yok — Metni kopyala\'yı kullanın';

  @override
  String get kitContentTitle => 'Paket içeriği';

  @override
  String get kitRowsUnit => 'satır';

  @override
  String get kitVaultPickShort => 'Kasa';

  @override
  String get kitFilesSection => 'Paket dosyaları (tüm paketlerle ortak)';

  @override
  String get kitFilesEmpty =>
      'Vasiyet, sözleşme gibi dosyalar ekleyin — şifreli saklanır; alan kişi paketi açtıktan sonra originals dosyalarına files/ içinde ulaşır';

  @override
  String get kitFilesAdd => 'Dosya ekle';

  @override
  String get kitContentHint =>
      'Kitaplığınızın canlı istatistikleri; otomatik yeniden paketleme paketi güncel tutar (yeniden adlandırma/ekleme/silme/foto tetikler).';

  @override
  String get kitAddNew => 'Yeni acil durum paketi';

  @override
  String get visitEmptyLight => 'Muayene yok (tetkik kayıtları aşağıda)';

  @override
  String get kitEmptyHint =>
      'Paket yok — ilkini oluşturmak için sağ alttaki +\'ya dokunun';

  @override
  String get kitLimitHint => 'Paket sayısı sınırına ulaşıldı';

  @override
  String get kitContactsUnit => 'kişi';

  @override
  String kitPendingN(Object n, Object date) {
    return '$n bekleyen istek (en erken $date)';
  }

  @override
  String get kitConfigure => 'Paketi yapılandır';

  @override
  String get kitEdit => 'Düzenle';

  @override
  String get kitRepacked => 'Yeniden paketlendi';

  @override
  String get kitUnlockToView => 'Görüntülemek için kilidi aç';

  @override
  String get kitUnlockPassphraseLabel => 'Ana parola';

  @override
  String get kitUnlocked => 'Kilit açıldı';

  @override
  String get kitUnlockFail => 'Parola yanlış veya kilit açılamadı';

  @override
  String get kitClaimedOn => 'teslim alındı';

  @override
  String get kitVetoedOn => 'veto edildi';

  @override
  String get receiptScanTooltip => 'Fişi okut';

  @override
  String get receiptScanBtn => 'Fiş tara';

  @override
  String get regNickLabel => 'Takma ad';

  @override
  String get regAvatarLabel => 'Avatar';

  @override
  String get accProfileEntry => 'Takma ad ve avatar';

  @override
  String get accProfileRefreshServer => 'Profili sunucudan yenile';

  @override
  String get accProfileRefreshConfirm =>
      'Yalnızca yerel profil önbelleğini siler ve takma ad/avatayı sunucudan yeniden çeker. Diğer verilere dokunmaz. Devam edilsin mi?';

  @override
  String get accProfileRefreshDone => 'Profil sunucudan yenilendi';

  @override
  String get accProfileRefreshMissing =>
      'Sunucuda profil yok; önce başka cihazda kaydedin';

  @override
  String get accProfileSaved => 'Profil güncellendi';

  @override
  String get accProfileNeedName => 'Takma ad boş olamaz';

  @override
  String get layoutEditEntry => 'Düzeni düzenle';

  @override
  String get avatarNotImage => 'Geçerli bir görsel değil, başka seçin';

  @override
  String get storageUsageTitle => 'Depolama (cihaz / bulut)';

  @override
  String get storageLabelRecords => 'Şifreli kayıtlar';

  @override
  String get storageLabelFiles => 'Dosyalar';

  @override
  String get storageLabelBackup => 'Yedekler';

  @override
  String get storageLabelSpace => 'Kullanılan';

  @override
  String get storagePieTitle => 'Bulut depolama dağılımı';

  @override
  String get storageCountHint =>
      'Sayımlar çöp kutusunu içerir; bulut toplamları hesap geneli (tüm cihazlar)';

  @override
  String get noteTitle => 'Hızlı not';

  @override
  String get noteFieldTitle => 'Başlık (isteğe bağlı)';

  @override
  String get noteFieldContent => 'İçerik';

  @override
  String get noteEmpty => 'Not yok — sağ alttaki +\'ya dokunun';

  @override
  String get dataAddMedia => 'Foto / video / ses / dosya';

  @override
  String get dataAddVault => 'Şifre / belge / banka kartı…';

  @override
  String get dataAddPlace => 'Konum';

  @override
  String get dataCatPhoto => 'Fotoğraflar';

  @override
  String get dataCatVideo => 'Videolar';

  @override
  String get dataCatAudio => 'Sesler';

  @override
  String get dataCatFile => 'Dosyalar';

  @override
  String get dataCatPlace => 'Konumlar';

  @override
  String get dataCatAdd => 'Ekle';

  @override
  String get dataCatOrderEdit => 'Kitaplık kategori sırası';

  @override
  String get vaultBoxEmpty =>
      'Kasa kutusu boş — sekmelerden kayıt seçip buraya taşıyın';

  @override
  String get vaultBoxMoveOut => 'Kasadan çıkar';

  @override
  String get vaultBoxPickTitle => 'Kasaya taşınacak kaydı seçin';

  @override
  String get dataEmptyTitle => 'Kitaplığınız boş';

  @override
  String get dataEmptyHint =>
      'Foto, şifre, belge, kart, konum, not… hepsi burada; ekstra koruma için kasaya taşıyın.';

  @override
  String get singleTabTitle => 'Başka bir sekmede zaten açık';

  @override
  String get singleTabBody =>
      'Veri güvenliği için tarayıcı başına tek sekme. Açık sekmeye dönün; onu kapattıktan sonra bu sayfayı yenileyin.';

  @override
  String get storageTotalUsed => 'Toplam kullanılan';

  @override
  String get storageUnlimited => 'sınırsız';

  @override
  String get storageCloudUnavailable =>
      'Bulut kullanımı için oturum gerekli (eski sunucular desteklemez)';

  @override
  String get receiptScanEmpty => 'Fiş metni tanınmadı';

  @override
  String get receiptScanNoAmount => 'Tutar tanınmadı, elle girin';

  @override
  String get bellStyleTitle => 'Zil tonu';

  @override
  String get bellStyleMarimba => 'Marimba (varsayılan)';

  @override
  String get bellStyleAlarm => 'Yükselen alarm';

  @override
  String get bellStyleAscending => 'Parlak yükselen';

  @override
  String get bellStyleBouncy => 'Zıplayan staccato';

  @override
  String get bellStyleDuet => 'Marimba düeti';

  @override
  String get bellStyleLullaby => 'Yumuşak kalimba';

  @override
  String get ocrTurnToText => 'Metne çevir';

  @override
  String get ocrResultTitle => 'Tanınan metin';

  @override
  String get ocrWriteIn => 'Kayda yaz';

  @override
  String get ocrCopy => 'Kopyala';

  @override
  String get ocrEmpty => 'Metin tanınmadı';

  @override
  String get ocrFailed => 'Tanıma başarısız; tekrar deneyin veya elle girin';

  @override
  String get ocrNotSupported => 'Metin tanıma bu cihazda desteklenmiyor';

  @override
  String get ocrFbLink => 'Hatalı mı? Geliştirmemize yardım et';

  @override
  String get ocrFbDialogTitle => 'Tanımayı geliştirmemize yardım et';

  @override
  String get ocrFbDialogBody =>
      'Geri bildirim e-postasını destek ekibimiz okur; eklenen fiş fotoğrafları yalnızca tanıma algoritmasını geliştirmek için kullanılır. Göndermeden önce ekleri e-posta uygulamanızda gözden geçirebilir veya kaldırabilirsiniz. Tanınan içerik asla otomatik yüklenmez — yalnızca senin gönderdiğin e-postalar cihazdan çıkar.';

  @override
  String get ocrFbGo => 'Devam et';

  @override
  String get ocrFbMailSubject => '[OCR] Tanıma kalitesi geri bildirimi';

  @override
  String ocrFbMailBody(Object platform, Object version) {
    return 'Tanıma sorununu açıkla (belge türü, ne yanlıştı):\n\n\nOrijinal belge fotoğrafını ekleyin (e-posta uygulamanızda ekleyin) — yalnızca tanıma algoritmasını geliştirmek için kullanılır.\n\n—\nUygulama sürümü: $version\nPlatform: $platform';
  }

  @override
  String get groupSectionTitle => 'Aile paylaşımı';

  @override
  String get groupPageTitle => 'Aile paylaşımı';

  @override
  String get groupEmpty => 'Henüz aile grubu yok';

  @override
  String get groupCreate => 'Aile grubu oluştur';

  @override
  String get groupCreateHint => 'Grup adı (örn. Evimiz)';

  @override
  String get groupJoin => 'Gruba katıl';

  @override
  String get groupJoinHint => 'Davet kodunu girin';

  @override
  String get groupRoleReadwrite => 'Okuma & yazma';

  @override
  String get groupRoleReadonly => 'Salt okuma';

  @override
  String get groupMembersTitle => 'Üyeler';

  @override
  String get groupInvite => 'Üye davet et';

  @override
  String get groupInviteTitle => 'Üye daveti';

  @override
  String get groupInviteHint =>
      'Bu kodu veya QR\'ı ailenize gönderin. Tek kullanımlık, 7 gün geçerli.';

  @override
  String get groupInviteRoleLabel => 'Yeni üye izni';

  @override
  String get groupCopyCode => 'Kodu kopyala';

  @override
  String get groupCopied => 'Kopyalandı';

  @override
  String get groupCreated => 'Aile grubu oluşturuldu';

  @override
  String get groupJoined => 'Gruba katıldınız';

  @override
  String get groupLeave => 'Gruptan ayrıl';

  @override
  String get groupLeaveConfirm =>
      'Grubun paylaşılan verilerini artık göremezsiniz.';

  @override
  String get groupDissolve => 'Grubu dağıt';

  @override
  String get groupDissolveConfirm =>
      'Tüm üyeler paylaşılan verilere erişimi geri alınamaz şekilde kaybeder.';

  @override
  String get groupRemoveMember => 'Üyeyi çıkar';

  @override
  String get groupRemoveConfirm => 'Üye paylaşılan verileri artık göremez.';

  @override
  String get groupMakeReadwrite => 'Okuma & yazma yap';

  @override
  String get groupMakeReadonly => 'Salt okuma yap';

  @override
  String get groupMeSuffix => ' (ben)';

  @override
  String get groupOwnerBadge => 'Kurucu';

  @override
  String get bookShare => 'Aile grubuna paylaş';

  @override
  String get bookSharedTooltip => 'Aile ile paylaşılıyor';

  @override
  String get ledgerPickBook => 'Defter seç';

  @override
  String get ledgerMyBooks => 'Defterlerim';

  @override
  String get ledgerFamilyBooks => 'Aile defterleri';

  @override
  String get groupInvitesManage => 'Davetleri yönet';

  @override
  String get groupInviteRevoke => 'İptal et';

  @override
  String get groupInviteRevokeConfirm => 'Davet kodu anında geçersiz olur.';

  @override
  String get groupInviteNone => 'Aktif davet yok';

  @override
  String groupInviteUsed(Object used, Object max) {
    return 'Kullanılan $used/$max';
  }

  @override
  String get groupRotating => 'Paylaşılan anahtar döndürülüyor…';

  @override
  String get groupRotatedDone => 'Paylaşılan anahtar döndürüldü';

  @override
  String groupRotateFailed(Object error) {
    return 'Anahtar döndürme başarısız: $error';
  }

  @override
  String get groupShareScope => 'Paylaşım kapsamı';

  @override
  String get shareTreeEmpty => 'Henüz bir şey yok';

  @override
  String get shareRowInheritedTooltip =>
      'Üst kapsam (etki alanı/kategori) kapsıyor — bu kaydı ayarlamak için önce üstünü kaldırın';

  @override
  String get shareTreeRecentLimit => 'Yalnızca en son 50 kayıt gösteriliyor';

  @override
  String get groupJoinOpenTitle => 'Yeni üyelerin katılmasına izin ver';

  @override
  String get groupJoinOpenSub =>
      'Kapalıyken tüm davet kodları askıda; mevcut üyeler etkilenmez';

  @override
  String get inviteStatusActive => 'Aktif';

  @override
  String get inviteStatusUsed => 'Tükendi';

  @override
  String get inviteStatusExpired => 'Süresi doldu';

  @override
  String get inviteStatusRevoked => 'İptal edildi';

  @override
  String get groupRoleReadwriteSub =>
      'Kayıt tutabilir, düzenleyebilir ve kendi içeriğini paylaşabilir';

  @override
  String get groupRoleReadonlySub => 'Yalnızca paylaşılan içeriği görüntüleme';

  @override
  String get groupScanJoin => 'Katılmak için tara';

  @override
  String get inviteShowQr => 'QR göster';

  @override
  String get groupMembersLoadError =>
      'Üyeler yüklenemedi — çıkarıldıysanız yerel kopyalar yalnızca referans (veri yönetiminden temizleyin)';

  @override
  String get regModeInvite => 'Davet kodu';

  @override
  String get regEmail => 'E-posta';

  @override
  String get regSendCode => 'Kod gönder';

  @override
  String get regModeOpen => 'Açık kayıt';

  @override
  String get regVCodeLabel => 'E-posta kodu';

  @override
  String get regOpenModeHint =>
      'Kod gönderildi. Kayıt sayfasında alınan kodu girin; hata olursa sunucu gerekçesi gösterilir (pencere kapalı/kota dolu).';

  @override
  String get accRegisterBody =>
      'Üç adım: sunucu adresi + davet kodu (yöneticinin verdiği tek kullanımlık) + ana parola. Eşitleme ve şifreleme otomatik kurulur.';

  @override
  String get regSubmit => 'Kaydol';

  @override
  String get regDoneTitle => 'Kayıt tamam — eşitleme kuruldu';

  @override
  String regDoneUser(Object id) {
    return 'Kullanıcı ID: $id';
  }

  @override
  String get regDoneNext =>
      'Jeton otomatik kaydedildi. Şifreleme etkin, ilk eşitleme tamam — yapılacak başka bir şey yok.';

  @override
  String get regDoneNextV2 =>
      'Parola belirlendi, şifreleme etkin, ilk eşitleme tamam.\n\nDiğer cihazlarda giriş için «Cihazlarım»dan eşleştirme kodu üretin.';

  @override
  String get regSwitchTitle => 'Hesap değiştirilsin mi? Yerel veri var';

  @override
  String get regSwitchBody =>
      'Cihaz mevcut hesabın verilerini ve anahtarlarını tutuyor. Şimdi değiştirirseniz sonraki eşitleme bu verileri yeni hesaba iter. Önerilen: «Temizle ve değiştir» — yerel veriler silinir (eski hesabın sunucu kopyası dokunulmaz), sonra yeni parola belirlenip eşitlenir.';

  @override
  String get regSwitchWipe => 'Temizle ve değiştir';

  @override
  String get accRegister => 'Yeni hesap oluştur';

  @override
  String get accCodeHint =>
      'Yöneticinin konsoldan verdiği tek kullanımlık davet kodu — yeni hesap açmak için';

  @override
  String get accNewPassHint =>
      'En az 8 karakter; verilerinizi şifreler — kaybederseniz kurtarma koduyla sıfırlanır';

  @override
  String get accFieldUrl => 'Sunucu adresi';

  @override
  String get accFieldInviteCode => 'Davet kodu';

  @override
  String get accFieldToken => 'Hesap jetonu';

  @override
  String get accFieldMasterPass => 'Ana parola';

  @override
  String get accScanLogin => 'QR ile giriş';

  @override
  String get accPairGenerate => 'Web\'de giriş (eşleştirme kodu)';

  @override
  String get accPairLoginWeb => 'Kodla giriş';

  @override
  String get accPairCodeLogin => 'Giriş';

  @override
  String get accPairCodeLabel => 'Eşleştirme kodu';

  @override
  String get accPairCodeHint =>
      'Giriş yapılmış telefonda 8 haneli kod üretin. 10 dakika geçerli, tek kullanım.';

  @override
  String get accPairLoginBody =>
      'Telefondaki kodu ve ana parolayı girin. Kod yalnızca jetonla takas edilir; verilerin şifresi ana parolayla çözülür. Eski hesabın yerel verileri silinir (sunucu etkilenmez), sonra hesap geri yüklenir.';

  @override
  String get accPairCodeTitle => 'Web eşleştirme kodu';

  @override
  String accPairCodeExpires(Object time) {
    return '$time kadar geçerli';
  }

  @override
  String get accPairCodeCopy => 'Kopyala';

  @override
  String get accPairCodeCopied => 'Kod kopyalandı';

  @override
  String get accPairCodeRefresh => 'Kodu yenile';

  @override
  String get accPairCodeInvalid => 'Kod geçersiz; yeniden üretin';

  @override
  String get accPairCodeExpired =>
      'Kodun süresi doldu; yenileyip tekrar deneyin';

  @override
  String get accPairLocked => 'Çok fazla deneme. 15 dakika sonra tekrar dene.';

  @override
  String get accNeedFields => 'Tüm alanları doldurun (parola ≥ 8 karakter)';

  @override
  String get accLoginTitle => 'Giriş';

  @override
  String get accLoginNeedFields => 'Tüm alanları doldurun';

  @override
  String get accLoginBody =>
      'Ana parolayı girin (QR\'dan kimlik bilgileri alındı)';

  @override
  String accResendIn(Object s) {
    return '$s sn içinde yeniden';
  }

  @override
  String accCodeSent(Object delivery) {
    return 'Kod gönderildi ($delivery)';
  }

  @override
  String get accSwitch => 'Hesabı değiştir';

  @override
  String get devicesPairCodeExpires => 'Geçerlilik';

  @override
  String get accAddDevice => 'Cihaz ekle';

  @override
  String get devicesTitle => 'Cihazlarım';

  @override
  String get devicesEmpty =>
      'Eşleştirilmiş cihaz yok (kodla giriş yapılmadı veya sunucu eski)';

  @override
  String devicesLoadFail(Object e) {
    return 'Yüklenemedi: $e';
  }

  @override
  String get devicesUnsupported =>
      'Sunucu sürümü eski; cihaz yönetimi desteklenmiyor';

  @override
  String get deviceCurrent => 'Mevcut';

  @override
  String deviceLastUsed(Object t) {
    return 'Son etkinlik: $t';
  }

  @override
  String get deviceRevoke => 'İptal et';

  @override
  String get deviceRevokeTitle => 'Cihaz oturumunu iptal et';

  @override
  String get deviceRevokeBody =>
      'İptalden sonra eşitleme anında durur; cihaz bir dahaki çevrimiçi olduğunda yerel verileri (foto ve anahtarlar dahil) otomatik ve kalıcı olarak silinir. Silme için cihazın çevrimiçi olması gerekir.';

  @override
  String get deviceRevokeCurrentBody =>
      'Bu MEVCUT cihaz! İptalden sonra eşitleme durur ve cihaz bir dahaki çevrimiçi olduğunda TÜM yerel veriler (foto ve anahtarlar dahil) otomatik ve geri alınamaz şekilde silinir. Yerelde gereken bir şey kalmadığından emin olun.';

  @override
  String get deviceRevoked => 'Cihaz iptal edildi';

  @override
  String get deviceRevokeCurrentDone =>
      'Bu cihaz iptal edildi — yerel veriler bir sonraki çevrimiçi olduğunda silinecek; kullanmak için yeniden eşleştirin';

  @override
  String get syncLocked =>
      'Kilitli — açmak ve otomatik eşitlemek için ana parolayı girin';

  @override
  String get syncSessionRevoked =>
      'Bu cihazın oturumu uzaktan iptal edildi — yerel veriler silindi; yeniden eşleştirin veya giriş yapın';

  @override
  String get accRecoverTitle => 'Eşitleme jetonunu kurtar';

  @override
  String get accRecoverBody =>
      'Bağlı e-postadan eşleştirme kodu alın, kodu ve ana parolayı girin (eski jeton geçersiz olur; veriler ana parolayla korunur, etkilenmez)';

  @override
  String get accRecoverSendCode => 'Kod gönder';

  @override
  String get accRecoverCodeHint => 'E-postanızdaki 6 haneli kodu girin';

  @override
  String get accRecoverCodeSent =>
      'Kod gönderildi (bu e-postaya hesap bağlıysa)';

  @override
  String get accRecoverSubmit => 'Doğrula ve yeniden ver';

  @override
  String get accRecoverDone =>
      'Yeni jeton verildi — sonraki adımda ana parolayı girin';

  @override
  String get accEmailLoginWrongPass => 'Parola yanlış, tekrar deneyin';

  @override
  String get accEmailLoginTitle => 'E-posta ile giriş';

  @override
  String get accEmailLoginSend => 'Eşleştirme kodu gönder';

  @override
  String get accEmailLoginBody =>
      'Bağlı e-postanızı girin; bir eşleştirme kodu gönderilecek (10 dakika geçerli)';

  @override
  String get accEmailLoginCodeSent =>
      'Kod e-postaya gönderildi; gelen kutusunu kontrol edin';

  @override
  String get accEmailLoginCodeHint => 'E-postadaki kod (10 dakika geçerli)';

  @override
  String get accEmailLoginStep2Body => 'E-postadaki kodu ve ana parolayı girin';

  @override
  String get accLoginDone => 'Giriş yapıldı';

  @override
  String get accRecoverEntry => 'Jetonu kurtar';

  @override
  String get accSwitchBody =>
      'Mevcut hesabın yerel verileri silinir (sunucu etkilenmez); sonra yeni hesap yapılandırılır, anahtarı ana parolayla geri yüklenir ve veriler eşitlemeyle çekilir.';

  @override
  String get accSwitchTokenHint =>
      'Hesap jetonu: kayıtta bir kez gösterilir, eski cihazdaki «Eşleştirme kodu ayarları»ndan kopyalanabilir ya da taşıma QR\'ı ile getirilir';

  @override
  String get accSwitchPassHint => 'O hesabın ana parolası';

  @override
  String get accSwitchDone => 'Hesap değiştirildi ve şifreleme geri yüklendi';

  @override
  String get accDelete => 'Hesabı sil';

  @override
  String get accDeletePassHint => 'Doğrulama için mevcut ana parolayı girin';

  @override
  String get accDeleteWrongPass => 'Ana parola yanlış';

  @override
  String get accDeleteWarning =>
      'UYARI: ① Hesabın sunucudaki TÜM verileri (eşitleme/foto/yedek/grup) kalıcı olarak silinir; ② satın alınan haklar (plan, süre) kurtarılamaz şekilde sıfırlanır; ③ yerel veri ve yapılandırma da silinir. Silinsin mi?';

  @override
  String get accDeleteNoConfig => 'Bu cihazda hesap yapılandırılmamış';

  @override
  String get accDeleteDone => 'Hesap silindi; cihaz ilk duruma döndürüldü';

  @override
  String get accLock => 'Kilitle';

  @override
  String get accSignOutDone => 'Çıktınız: bu cihazdaki yerel veriler silindi';

  @override
  String get wipeLocalConfirmNew =>
      'TÜM yerel veri ve yapılandırmayı siler, yeni kurulum durumuna döner. Sunucu verilerine dokunmaz. Devam edilsin mi?';

  @override
  String get gateSwitchRecover => 'Hesap jetonuyla kurtar (hesap değiştir)';

  @override
  String get gateSwitchRecoverHint =>
      'Hesap jetonu ve ana parolanız mı var? Cihazı doğrudan sunucudan geri yükleyin — sıfırlamaya gerek yok.';

  @override
  String get gateNoRecoveryHint =>
      'Bu cihazda kurtarılabilir anahtar yok (yerel zarf ve sunucu yapılandırması ikisi de eksik); parola kilidi açamaz.';

  @override
  String get gateResetTitle => 'Cihazı sıfırla';

  @override
  String get gateResetBody =>
      'Tüm yerel veri ve yapılandırmayı yeni kurulum durumuna siler (sunucuya dokunmaz). Tek çıkış yolu bu. Sıfırlansın mı?';

  @override
  String get subCloudBackup => 'Bulut Yedekleme';

  @override
  String get accBadToken =>
      'Jeton geçersiz veya sunucu erişilemez; sunucu adresini ve hesap jetonunu kontrol edin';

  @override
  String get accAdminTokenRejected =>
      'Bu yönetici jetonu (SYNC_TOKEN) ve hesap olarak giriş yapamaz — kullanıcı jetonu kullanın (konsol/kayıttan)';

  @override
  String get quickCaptureTxn => 'Kaydet';

  @override
  String get quickCaptureItem => 'Eşya';

  @override
  String get quickCaptureVault => 'Kasa kaydı';

  @override
  String get placeFavAdd => 'Konum ekle';

  @override
  String get clNew => 'Yeni liste';

  @override
  String get shareTreeOwnerScoped => 'Sahibi tarafından paylaşılan';

  @override
  String get quickCaptureSchedule => 'Ajanda';

  @override
  String get quickCaptureHealthVisit => 'Muayene';

  @override
  String get quickCaptureHealthMetric => 'Gösterge';

  @override
  String get quickCaptureHealthMed => 'İlaç';

  @override
  String get quickCaptureHealthExam => 'Tetkik';

  @override
  String get segBasic => 'Temel';

  @override
  String get segDetail => 'Ayrıntılar';

  @override
  String get segExtra => 'Ek';

  @override
  String get segLink => 'Bağlantılar ve hatırlatmalar';

  @override
  String get emptyTasksHint => 'İlk kaydınızdan sonra bu görev kartı kaybolur';

  @override
  String get importBillTask => 'Faturaları içe aktar';

  @override
  String get accStatusTitle => 'Hesap durumu';

  @override
  String get accAccountManage => 'Hesap yönetimi';

  @override
  String get errAccNameEmpty => 'Hesap adı gerekli';

  @override
  String get errAccKindUnknown => 'Bilinmeyen hesap türü';

  @override
  String get errAccCurrencyUnknown => 'Bilinmeyen para birimi (yaygın set)';

  @override
  String get errAccNotFound => 'Hesap bulunamadı veya silindi';

  @override
  String get errAccTransferSame => 'Transfer hesapları farklı olmalı';

  @override
  String get errAccAmountPositive => 'Tutar pozitif olmalı';

  @override
  String get errAccToAmountPositive => 'Alınan tutar pozitif olmalı';

  @override
  String get errTxnKindInvalid => 'Tür expense|income olmalı';

  @override
  String get errTxnAmountPositiveInt => 'Tutar pozitif tam sayı olmalı (kuruş)';

  @override
  String get errTxnRefMissing => 'Defter/kategori gerekli';

  @override
  String get errBookNameEmpty => 'Defter adı gerekli';

  @override
  String get errCatNameEmpty => 'Kategori adı gerekli';

  @override
  String get errCatKindInvalid => 'Kategori türü expense|income olmalı';

  @override
  String get errShareConflictAncestor =>
      'Üst kapsam (etki alanı/kategori) kapsıyor — önce üsttekini kaldırın';

  @override
  String get errHibpKeyInvalid =>
      'HIBP API anahtarı geçersiz (aboneliği ve anahtarı kontrol edin)';

  @override
  String get errHibpRateLimited => 'HIBP hız sınırı — sonra tekrar deneyin';

  @override
  String errHibpQueryFailed(Object status) {
    return 'İhlal sorgusu başarısız (HTTP $status)';
  }

  @override
  String errHibpPasswordCheckFailed(Object status) {
    return 'Şifre kontrolü başarısız (HTTP $status)';
  }

  @override
  String get errHibpEmailInvalid => 'Geçersiz e-posta biçimi';

  @override
  String errKitContactsRange(Object max) {
    return 'Kişi sayısı 1 ile $max arasında olmalı';
  }

  @override
  String get errKitSlotDuplicate =>
      'Kişi yuvaları tekrar ediyor — düzeltip tekrar deneyin';

  @override
  String get errKitConfigUnavailable =>
      'Yerel yapılandırma kullanılamıyor (anahtar kilitli veya ayarlanmamış)';

  @override
  String get errFcDirectionUnknown => 'Yön expense|income olmalı';

  @override
  String get errFcAmountPositive => 'Tutar pozitif tam sayı olmalı (kuruş)';

  @override
  String get errFcDateFormat => 'Tarih yyyy-MM-dd olmalı';

  @override
  String get errFcRepeatUnknown => 'Bilinmeyen yineleme';

  @override
  String get errFcUntilFormat => 'Yineleme bitişi yyyy-MM-dd olmalı';

  @override
  String get errFcUntilBeforeDate => 'Yineleme bitişi tarihten önce olamaz';

  @override
  String get errFcCertaintyUnknown => 'Bilinmeyen kesinlik düzeyi';

  @override
  String get trashDomainForecast => 'Bütçe';

  @override
  String get ledgerSegBudget => 'Bütçe';

  @override
  String get quickCaptureForecast => 'Bütçe';

  @override
  String get fcHint =>
      'Bütçeler yalnızca tahmindir, gerçek sonuçtan farklı olabilir; hiçbir zaman otomatik işleme yazılmaz.';

  @override
  String get fcPeriodTitle => 'Bu dönemde beklenen';

  @override
  String get fcExpectedNet => 'Beklenen net';

  @override
  String get fcProjectionTitle => 'Bakiye projeksiyonu';

  @override
  String get fcScenarioConservative => 'Muhafazakâr';

  @override
  String get fcScenarioNeutral => 'Nötr';

  @override
  String get fcScenarioOptimistic => 'İyimser';

  @override
  String fcLowestAt(Object date, Object amount) {
    return 'En düşük $date · $amount';
  }

  @override
  String fcShortfall(Object date, Object amount) {
    return '$date için öngörülen açık $amount — sabit giderler bakiyeyi aşabilir, önceden planlayın';
  }

  @override
  String fcHorizonDays(Object n) {
    return 'Önümüzdeki $n gün';
  }

  @override
  String get fcGroupExpired => 'Geçmiş';

  @override
  String fcGroupSoonDays(Object n) {
    return '$n gün içinde';
  }

  @override
  String get fcGroupPeriod => 'Bu dönem';

  @override
  String get fcGroupLater => 'Daha sonra';

  @override
  String get fcCertaintyCommitted => 'Sabit';

  @override
  String get fcCertaintyLikely => 'Muhtemel';

  @override
  String get fcCertaintyPossible => 'Olası';

  @override
  String get fcRepeatNone => 'Tek sefer';

  @override
  String get fcRepeatWeekly => 'Haftalık';

  @override
  String get fcRepeatMonthly => 'Aylık';

  @override
  String get fcRepeatQuarterly => 'Üç aylık';

  @override
  String get fcRepeatYearly => 'Yıllık';

  @override
  String get fcFormNew => 'Yeni bütçe';

  @override
  String get fcFormEdit => 'Bütçeyi düzenle';

  @override
  String get fcFieldAmount => 'Tutar (yuan)';

  @override
  String get fcFieldCategory => 'Kategori';

  @override
  String get fcCategoryUnset => 'Kategorisiz';

  @override
  String get fcFieldExpectedDate => 'Beklenen tarih';

  @override
  String get fcFieldRepeat => 'Tekrar';

  @override
  String get fcFieldRepeatUntil => 'Kadar tekrarla';

  @override
  String get fcRepeatUntilUnset => 'Süresiz';

  @override
  String get fcFieldCertainty => 'Kesinlik';

  @override
  String get fcFieldAccount => 'Hesap';

  @override
  String get fcAccountUnset => 'Belirtilmemiş';

  @override
  String get fcFieldNote => 'Not';

  @override
  String get fcAmountInvalid => 'Tutar pozitif olmalı';

  @override
  String get fcFixedHint =>
      'Sabit giderler genelde aylıktır — aylık tekrar en uygunu';

  @override
  String get fcDeleteTitle => 'Bütçeyi sil';

  @override
  String get fcDeleteConfirm =>
      'Çöp kutusuna gider, dilediğiniz an geri alınabilir.';

  @override
  String get fcDetailTitle => 'Bütçe ayrıntısı';

  @override
  String get fcNextOccurrence => 'Sonraki tekrar';

  @override
  String get fcRecordNow => 'Şimdi kaydet';

  @override
  String get fcRecordHint =>
      'İşlem formunu önceden doldurur — onaylayana kadar kayıt girilmez.';

  @override
  String get fcEmpty =>
      'Bütçe yok. Kira, maaş, ikramiye eklemek için +\'ya dokunun.';

  @override
  String get fcPurge => 'Geçmişleri temizle';

  @override
  String fcPurgeDone(Object n) {
    return '$n temizlendi';
  }

  @override
  String get fcPurgeNone => 'Geçmiş yok';

  @override
  String get fcExpiredTag => 'Geçti (kaydedilmedi)';

  @override
  String get errVisitDateFormat => 'Muayene tarihi yyyy-MM-dd olmalı';

  @override
  String get errVisitFollowupDateFormat => 'Kontrol tarihi yyyy-MM-dd olmalı';

  @override
  String get errMetricDateFormat => 'Ölçüm tarihi yyyy-MM-dd olmalı';

  @override
  String get errMetricTypeEmpty => 'Gösterge türü gerekli';

  @override
  String get errMetricValueEmpty => 'Değer gerekli';

  @override
  String errMedTimesCount(Object max) {
    return 'Günlük saatler 1~$max olmalı';
  }

  @override
  String get errMedTimeFormat => 'Saat HH:mm olmalı';

  @override
  String get errMedStartDateFormat => 'Başlangıç tarihi yyyy-MM-dd olmalı';

  @override
  String get errMedEndDateFormat => 'Bitiş tarihi yyyy-MM-dd olmalı';

  @override
  String get errMedEndBeforeStart => 'Bitiş, başlangıçtan önce olamaz';

  @override
  String get errExamDateFormat => 'Tetkik tarihi yyyy-MM-dd olmalı';

  @override
  String get errExamKindEmpty => 'Tetkik türü gerekli';

  @override
  String get errItemKindEmpty => 'Tür gerekli';

  @override
  String get errItemRefEmpty => 'Eşya gerekli';

  @override
  String get errItemNameEmpty => 'Eşya adı gerekli';

  @override
  String get errItemCategoryEmpty => 'Kategori gerekli';

  @override
  String get errItemQuantityMin => 'Adet ≥ 1 olmalı';

  @override
  String get errItemReturnDaysMin => 'Deneme günü ≥ 1 olmalı';

  @override
  String get errItemStatusEmpty => 'Durum gerekli';

  @override
  String get errItemNotFound => 'Eşya bulunamadı veya silindi';

  @override
  String get errEventTypeEmpty => 'Olay türü gerekli';

  @override
  String get errEventDateFormat => 'Tarih yyyy-MM-dd olmalı';

  @override
  String get errEventReturnDateFormat => 'İade tarihi yyyy-MM-dd olmalı';

  @override
  String get errIcatNameEmpty => 'Kategori adı gerekli';

  @override
  String get errIcatKindEmpty => 'Tür gerekli';

  @override
  String get errSchTitleEmpty => 'Başlık gerekli';

  @override
  String get errSchDateFormat => 'Tarih yyyy-MM-dd olmalı';

  @override
  String get errSchTimeFormat => 'Saat HH:mm olmalı';

  @override
  String get errSchKindUnknown => 'Bilinmeyen tür';

  @override
  String get errSchRepeatUnknown => 'Bilinmeyen yineleme';

  @override
  String get errVltSiteEmpty => 'Ad gerekli';

  @override
  String get errVltUserEmpty => 'Hesap gerekli';

  @override
  String get errVltSecretEmpty => 'Anahtar/numara gerekli';

  @override
  String get errVltTypeUnknown => 'Bilinmeyen kayıt türü';

  @override
  String get errVltTotpBase32 => 'TOTP anahtarı Base32 olmalı';

  @override
  String get errMkPassSet =>
      'Ana parola zaten ayarlı (Parolayı değiştir\'i kullanın)';

  @override
  String get errMkPassUnset => 'Ana parola henüz belirlenmedi';

  @override
  String get errMkUnavailable =>
      'Şifreleme hazır değil — ana parolayla geri yükleyin';

  @override
  String get errGkInviteBad => 'Davet kodu hatalı veya zarf bozuk';

  @override
  String get errGkEnvelopeBad =>
      'Grup zarfı açılamadı (anahtar uyuşmuyor veya alıcı değilsiniz)';

  @override
  String get errGkContentBad => 'Grup zarfının içeriği geçersiz';

  @override
  String get errCbKeyUnavailable =>
      'Şifreleme hazır değil (önce parolayla geri yükleyin)';

  @override
  String get errCbFormatBad => 'Yedek içeriği biçimi uyuşmuyor';

  @override
  String get errNetUnreachable =>
      'Sunucuya ulaşılamıyor. Ağ bağlantınızı ve sunucu adresini kontrol edin. Uygulamayı yeni kurduktan sonra da hata sürüyorsa, sistem ayarlarından ağ erişimine izin verin (Kablosuz veri / Yerel ağ) ve tekrar deneyin.';

  @override
  String get errMedNameEmpty => 'İlaç adı gerekli';

  @override
  String get errMemberNameEmpty => 'Üye adı boş olamaz';

  @override
  String get errGkPhotoFekFail =>
      'Foto anahtarı çözülemedi (anahtar uyuşmuyor) — paylaşmadan önce anahtarı geri yükleyin';

  @override
  String get errSyncNotConfigured =>
      'Önce sunucu adresini ve token’ı yapılandır';

  @override
  String get errE2eeAlreadyEnabled =>
      'E2EE bu sunucuda zaten etkin — «Ana parola ile kilidi aç» üzerine dokun ve özgün parolayı gir. Yeniden etkinleştirmek yeni anahtar üretir ve eski veriler okunamaz olur';

  @override
  String get errE2eeLocalDataNoEnvelope =>
      'Bu cihazda eski bir anahtarla şifrelenmiş veriler var, ama sunucuda eşleşen anahtar zarfı yok. Yeniden etkinleştirmek bu verileri kalıcı olarak okunamaz yapar. Özgün sunucuya bağlan (hesap değiştir + özgün parola) ya da «Yerel verileri sil» seç';

  @override
  String get errE2eeOtherDeviceEnabled =>
      'Başka bir cihaz E2EE’yi önce etkinleştirdi. «Ana parola ile kilidi aç» üzerine dokun ve özgün parolayı kullan — yeniden etkinleştirmek eski verileri okunamaz yapar';

  @override
  String get errE2eeEnvelopeMissing =>
      'Sunucuda anahtar zarfı yok (önce özgün cihazda etkinleştir)';

  @override
  String get errE2eeEnvelopeIncomplete =>
      'Sunucu anahtar zarfı eksik (wrapped_dek yok)';

  @override
  String get errE2eeRecoveryUnsupported =>
      'Sunucu sürümü kurtarma kodlarını desteklemiyor — önce sunucuyu yükselt';

  @override
  String get errE2eeRecoveryEnvelopeMissing =>
      'Sunucuda kurtarma kodu zarfı yok (önce özgün cihazda oluştur)';

  @override
  String get errE2eeRecoveryEnvelopeIncomplete =>
      'Sunucu kurtarma zarfı eksik (wrapped_dek yok)';

  @override
  String get errE2eeNoLocalRecoveryEnvelope => 'Bu cihazda kurtarma zarfı yok';

  @override
  String get errE2eeKeyMismatchServer =>
      'Yerel anahtar sunucu zarfıyla eşleşmiyor ve parola onu çözamıyor. Eski yerel anahtar devre dışı; sunucunun güncel ana parolasıyla kilidi aç ya da kurtarma kodu kullan';

  @override
  String get errE2eePassWrong =>
      'Parola hatalı (sunucu zarfı da denendi). Yakında başka cihazda değiştirdiysen en yenisini gir; yine başarısız olursa ağı kontrol edip tekrar dene';

  @override
  String get errE2eeLockedHint =>
      'Kilitli — açmak ve otomatik eşitlemek için ana parolayı gir';

  @override
  String get errE2eeDecryptMismatch =>
      'Şifre çözme başarısız: yerel anahtar sunucu şifre metniyle eşleşmiyor — yeni cihazda/yeniden yükledikten sonra «Ana parola ile kilidi aç» kullan';

  @override
  String get errGroupKeyEnvelopeMissing =>
      'Bu cihazda grup anahtarı zarfı eksik — davet koduyla yeniden katıl';

  @override
  String errGroupMemberKeysMissing(String count) {
    return 'Üye kimlik açık anahtarları eksik ($count) — rotasyon iptal edildi';
  }

  @override
  String get errGroupMemberKeysUnavailable =>
      'Üye açık anahtarları alınamıyor — rotasyon kullanılamıyor';

  @override
  String get errGroupInviteEnvelopeMissing => 'Davetiyede anahtar zarfı eksik';

  @override
  String get errGroupKeyNotReady =>
      'Gruba katıldın ama grup anahtarı henüz hazır değil';

  @override
  String get errGroupKeyUnavailable =>
      'Grup anahtarı kullanılamıyor — gruba yeniden gir';

  @override
  String get errSubCategoryCreateFailed => 'Kategori oluşturulamadı';

  @override
  String get errGkInviteNoEnvelope =>
      'Davette anahtar zarfı yok — sahibinden yeni kod isteyin';

  @override
  String get errGkJoinKeysPending =>
      'Gruba girdiniz ama anahtar hazır değil — eşitlemeyi tekrar deneyin veya sahibinden döndürme ve yeniden davet isteyin';

  @override
  String get errGkRotateMembersMissing =>
      'Bazı üyelerin kimlik anahtarı yok; döndürme durduruldu — önce anahtar kurulumunu tamamlamalarını isteyin';

  @override
  String get forgetTitle => 'Unutma notları';

  @override
  String get forgetLocalOnly => 'Yalnızca bu cihaz';

  @override
  String get forgetHint => 'Bir satır yaz — vakti gelince yanar…';

  @override
  String get forgetAdd => 'Not al (varsayılan süre)';

  @override
  String get forgetOptions => 'Not seçenekleri';

  @override
  String get forgetDirectionLabel => 'Yön';

  @override
  String get forgetDirNone => 'Yok';

  @override
  String get forgetDirOut => 'Verildi';

  @override
  String get forgetDirIn => 'Alındı';

  @override
  String get forgetAmountLabel => 'Tutar (isteğe bağlı)';

  @override
  String get forgetAmountInvalid => 'Geçersiz tutar biçimi';

  @override
  String get forgetNeedContent => 'Önce bir şeyler yazın';

  @override
  String get forgetSave => 'Kaydet';

  @override
  String get forgetTtlLabel => 'Süre';

  @override
  String forgetTtlDays(Object days) {
    return '$days g';
  }

  @override
  String get forgetTtlCustom => 'Özel';

  @override
  String forgetTtlCustomLabel(Object max) {
    return 'Gün (1-$max)';
  }

  @override
  String forgetTtlInvalid(Object max) {
    return 'Günler 1-$max arasında olmalı';
  }

  @override
  String get forgetSaveOptions => 'Kaydetme seçenekleri';

  @override
  String get forgetEmpty =>
      'Bekleyen yok — bir satır yazın; vakti gelince yanar';

  @override
  String get forgetBurnToday => 'Bugün yanar';

  @override
  String get forgetBurnTomorrow => 'Yarın yanar';

  @override
  String forgetBurnInDays(Object days) {
    return '$days gün kaldı';
  }

  @override
  String get forgetBurnNow => 'Yanıyor';

  @override
  String get forgetSettleTooltip => 'Kapat (şimdi yak)';

  @override
  String get forgetBurned => 'Yandı';

  @override
  String forgetAdded(Object days) {
    return 'Not alındı — $days gün içinde yanacak';
  }

  @override
  String get vltTypePasskey => 'Passkey';

  @override
  String get vltSitePasskey => 'Site veya hizmet';

  @override
  String get vltFieldRecovery => 'Kurtarma kodları (isteğe bağlı)';

  @override
  String get vltAuthenticator => 'Anahtarın saklandığı yer';

  @override
  String get vltAuthIcloud => 'iCloud Anahtar Zinciri';

  @override
  String get vltAuthBrowser => 'Tarayıcı veya telefon';

  @override
  String get vltAuthHardware => 'Donanım güvenlik anahtarı';

  @override
  String get vltAuthManager => 'Şifre yöneticisi';

  @override
  String get vltAuthOther => 'Diğer';

  @override
  String get accE2eeIgnoreBtn => 'Eski satırları yoksay (bir daha gösterme)';

  @override
  String get placeKindName => 'Konum';

  @override
  String get placeAddAction => 'Konum ekle';

  @override
  String get placeEmpty =>
      'Favori konum yok — restoran, gizli köşe, sık gittiğiniz yerler: kaydedin';

  @override
  String get placeGroupUngrouped => 'Grupsuz';

  @override
  String get placeFormAdd => 'Konum ekle';

  @override
  String get placeFormEdit => 'Konumu düzenle';

  @override
  String get placeFieldName => 'Konum adı';

  @override
  String get placeFieldNote => 'Not (isteğe bağlı)';

  @override
  String get placeFieldGroup => 'Grup (isteğe bağlı)';

  @override
  String get placeAdded => 'Favorilere eklendi';

  @override
  String get placeUpdated => 'Güncellendi';

  @override
  String get placeDeleted => 'Silindi';

  @override
  String placeDeleteConfirm(Object name) {
    return '«$name» favorisi silinsin mi?';
  }

  @override
  String get placeDeleteImpact =>
      'Yalnızca bu yer imi silinir, diğer veriler etkilenmez.';

  @override
  String get clPageTitle => 'Listeler';

  @override
  String get clCreate => 'Yeni liste';

  @override
  String get clPresetSection => 'Hazır listeler';

  @override
  String get clMySection => 'Listelerim';

  @override
  String get clMyEmpty =>
      'Kendi listeniz yok — seyahat hazırlığı, proje kontrol listesi… sağ alttaki +\'ya dokunun';

  @override
  String clSubtitle(Object n) {
    return '$n madde';
  }

  @override
  String clSubtitleRich(Object n) {
    return '$n madde · açıklamalı';
  }

  @override
  String get clCreateTitle => 'Yeni liste oluştur';

  @override
  String clEditTitle(Object t) {
    return '«$t» düzenle';
  }

  @override
  String get clFieldTitle => 'Liste başlığı';

  @override
  String get clFieldItem => 'Madde';

  @override
  String get clFieldDetail => 'Açıklama (isteğe bağlı — nasıl/ne)';

  @override
  String get clAddItem => 'Madde ekle';

  @override
  String get clEdit => 'Listeyi düzenle';

  @override
  String get clResetChecks => 'İşaretleri sıfırla';

  @override
  String get clResetDone => 'Sıfırlandı — yeniden kontrol edebilirsiniz';

  @override
  String get clCreated => 'Liste oluşturuldu';

  @override
  String get clSaved => 'Liste kaydedildi';

  @override
  String get clGone => 'Liste yok (silinmiş olabilir)';

  @override
  String get clErrTitleEmpty => 'Liste başlığı gerekli';

  @override
  String get clErrNoItems => 'En az bir madde gerekli';

  @override
  String get placeFieldAddress => 'Adres (isteğe bağlı)';

  @override
  String get placeFieldAddressHint =>
      'örn. Zhongshan Cd. 88 (dokununca yol tarife açılır)';

  @override
  String get placeFieldCoord => 'Koordinat (isteğe bağlı)';

  @override
  String get placeFieldCoordHint =>
      'Harita paylaşım bağlantısını veya koordinatları yapıştırın, ör. 39.92, 32.85';

  @override
  String get albumTitle => 'Materyaller';

  @override
  String get albumEmpty =>
      'Henüz içerik yok — sağ alttaki +\'ya dokunun (foto/video/ses/dosya, uçtan uca şifreli)';

  @override
  String get albumAddPhoto => 'Koleksiyona ekle';

  @override
  String get albumRecStart => 'Kayda başla';

  @override
  String get albumRecRunning =>
      'Kaydediliyor… kaydetmek için «Durdur»a dokunun';

  @override
  String get albumRecHint =>
      'Kayıt koleksiyonda şifreli saklanır (yalnızca bu ve eşitlenmiş cihazlarda görünür)';

  @override
  String get albumFormatsHint =>
      'Dosyalar: PDF/Word/Excel/PPT/TXT/Markdown/CSV/JSON/ZIP; medya: MP3/M4A/WAV/MP4/MOV vb.; dosya başına 128MB sınırı, uçtan uca şifreli';

  @override
  String get attachSectionTitle => 'Ekler (uçtan uca şifreli)';

  @override
  String get attachOcrHint =>
      'Bir fotoğrafa dokunarak önizle — metin tanıma önizlemede kullanılabilir';

  @override
  String get attachAddPhoto => 'Fotoğraf';

  @override
  String get attachAddVideo => 'Video';

  @override
  String get attachAddRec => 'Ses kaydı';

  @override
  String get attachAddFile => 'Dosya';

  @override
  String get attachAdd => 'Ek ekle';

  @override
  String get attachOpen => 'Aç';

  @override
  String attachBadType(Object ext) {
    return '.$ext türü desteklenmiyor (PDF/Office/TXT/ZIP vb.)';
  }

  @override
  String get attachRec => 'Kaydet';

  @override
  String get attachRecStop => 'Durdur';

  @override
  String get attachMicDenied =>
      'Mikrofon izni reddedildi (sistem ayarlarından izin verip tekrar deneyin)';

  @override
  String get attachVideo => 'Video';

  @override
  String get attachTooLarge =>
      'Dosya 128MB sınırını aşıyor (daha kısa kesit seçin veya sıkıştırın)';

  @override
  String get videoSourceTitle => 'Video kaynağı';

  @override
  String get videoSourceRecord => 'Çek';

  @override
  String get videoSourceFromGallery => 'Galeriden';

  @override
  String get videoSourceFilter => 'Video dosyaları';

  @override
  String mapOpenIn(Object a) {
    return '«$a» haritada aç';
  }

  @override
  String get mapOpenFailed =>
      'Harita açılamadı (harita uygulaması kurulu değil mi?)';

  @override
  String get mapAmap => 'Amap';

  @override
  String get mapBaidu => 'Baidu Maps';

  @override
  String get mapApple => 'Apple Maps';

  @override
  String get mapGoogle => 'Google Maps';

  @override
  String get notifyTapStopBell => 'Zili durdurmak için bildirime dokunun';

  @override
  String get rebootHintTitle =>
      'Yeniden başlatma sonrası hatırlatmalar hakkında';

  @override
  String get rebootHintBody =>
      'Bazı sistemler (örn. Xiaomi/Redmi) otomatik başlatmayı kısıtlar — telefon yeniden başlatıldığında hatırlatmalar sesli gelmeyebilir. Ayarlardan otomatik başlatmaya izin verin, normale döner. Vermeseniz de telefon yeniden başlatılmadığı sürece her şey çalışır. Karar sizin.';

  @override
  String get clCopy => 'Listeyi kopyala';

  @override
  String get clCopied =>
      '«Listelerim»e kopyalandı — yeniden adlandırabilirsiniz';

  @override
  String get clCopySuffix => '(kopya)';

  @override
  String get clExpandAll => 'Tümünü aç';

  @override
  String get clCollapseAll => 'Tümünü kapat';

  @override
  String get clResetPreset => 'Hazır hale sıfırla';

  @override
  String get clResetPresetConfirm =>
      'Yalnızca bu liste sıfırlanır: başlık ve maddeler hazır hale döner, işaretler ve düzenlemeleriniz atılır.';

  @override
  String get overviewIncomeStructure => 'Gelir yapısı';

  @override
  String get overviewExpenseLayers => 'Gider katmanları';

  @override
  String get overviewFixedExpense => 'Sabit giderler';

  @override
  String get overviewVariableExpense => 'Değişken giderler';

  @override
  String get overviewFixedTag => 'sabit';

  @override
  String get overviewTrend => 'Eğilim';

  @override
  String get overviewCashFlow => 'Nakit akışı';

  @override
  String get overviewNetWorth => 'Net varlık';

  @override
  String get accountsAssets => 'Varlıklar';

  @override
  String get accountsLiabilities => 'Yükümlülükler';

  @override
  String get kindCounterparty => 'Karşı taraf';

  @override
  String get ledgerSegOverview => 'Genel';

  @override
  String get ledgerSegDetail => 'Ayrıntı';

  @override
  String get ledgerSegAccounts => 'Hesaplar';

  @override
  String get filterBooks => 'Defterler';

  @override
  String get filterAccounts => 'Hesaplar';

  @override
  String get filterPeriodWeek => 'Hafta';

  @override
  String get filterPeriodMonth => 'Ay';

  @override
  String get filterPeriodQuarter => 'Çeyrek';

  @override
  String get filterPeriodYear => 'Yıl';

  @override
  String get bookHidden => 'gizli';

  @override
  String get bookShow => 'Göster';

  @override
  String get bookHide => 'Gizle';

  @override
  String get accHidden => 'gizli';

  @override
  String get accShow => 'Göster';

  @override
  String get accHide => 'Gizle';

  @override
  String get bookClosed => 'kapalı';

  @override
  String get prefWeekStart => 'Hafta başlangıcı';

  @override
  String get prefWeekStartMon => 'pazartesi';

  @override
  String get prefWeekStartSun => 'pazar';

  @override
  String get admCancel => 'İptal';

  @override
  String get admCopy => 'Kopyala';

  @override
  String get admOk => 'Tamam';

  @override
  String get admUserEmail => 'E-posta';

  @override
  String get formDiscardChangesHint =>
      'Form kaydedilmedi; kapatmak değişiklikleri kaybettirir. Bu değişikliklerden vazgeçilsin mi?';

  @override
  String get formDiscardChangesConfirm => 'Değişiklikleri at';

  @override
  String get categoryTier1 => 'Kategori';

  @override
  String get hierarchyCardTitle => 'İhtiyaç katmanı dağılımı';

  @override
  String get categoryTier2 => 'Alt kategori (isteğe bağlı)';

  @override
  String get categoryTier2None => 'Yalnızca 1. düzey';

  @override
  String get regConfiguring => 'Uçtan uca şifreleme yapılandırılıyor…';

  @override
  String get accStatusTierExpiry => 'Geçerlilik süresi';

  @override
  String get entTierNoExpiry => 'Süresiz';

  @override
  String get loginProgress => 'Giriş yapılıyor…';

  @override
  String syncProgressBanner(Object count) {
    return 'Veriler eşitleniyor… ($count satır alındı)';
  }

  @override
  String get helpDataCollectionTitle => 'Toplanan veriler listesi';

  @override
  String get helpDataSharingTitle => 'Üçüncü taraflarla paylaşım listesi';

  @override
  String get helpPermissionsTitle => 'Sistem izinleri';

  @override
  String get helpDisclaimerTitle => 'Sorumluluk reddi';

  @override
  String get helpDcCollectGroup => 'Topladığımız';

  @override
  String get helpDcNotCollectGroup => 'Toplamadıklarımız';

  @override
  String get helpDcLogsGroup => 'Günlükler (30 gün)';

  @override
  String get helpDcRowEmail => 'E-posta adresi';

  @override
  String get helpDcRowEmailP =>
      'Kayıt, giriş doğrulama, hesap kurtarma, bildirimler';

  @override
  String get helpDcRowUsage => 'Kullanım (bayt/satır)';

  @override
  String get helpDcRowUsageP => 'Kota yönetimi ve kullanım görünümü';

  @override
  String get helpDcRowActive => 'Son etkinlik zamanı';

  @override
  String get helpDcRowActiveP => 'Hizmet işleyişi, bekleme süresi hesabı';

  @override
  String get helpDcRowDevice => 'Cihaz platformu ve adı';

  @override
  String get helpDcRowDeviceP => 'Cihaz yönetimi («Cihazlarım» listesi)';

  @override
  String get helpDcRowProfile => 'Takma ad ve avatar';

  @override
  String get helpDcRowProfileP =>
      'Aile paylaşımında karşılıklı tanıma (şifreli saklanır)';

  @override
  String get helpDcRowOcr => 'Tanıma kalitesi geri bildirimi';

  @override
  String get helpDcRowOcrP =>
      'Yalnızca geri bildirim e-postasını kendin gönderdiğinde — ekli belgeler yalnızca tanımayı geliştirmek için';

  @override
  String get helpDcNoContent => 'Veri içeriği';

  @override
  String get helpDcNoContentP =>
      'Uçtan uca şifreleme — sunucu teknik olarak okuyamaz';

  @override
  String get helpDcNoContacts => 'Kişiler / konum / foto bilgisi';

  @override
  String get helpDcNoContactsP => 'Toplanmaz, yüklenmez';

  @override
  String get helpDcNoTrackers => 'Reklam kimliği / cihaz kimliği';

  @override
  String get helpDcNoTrackersP => 'Toplanmaz';

  @override
  String get helpDcNoBehavior => 'Davranış / tık akışı';

  @override
  String get helpDcNoBehaviorP => 'Toplanmaz; üçüncü taraf analitiği yok';

  @override
  String get helpDcRowLog => 'IP ve istek yolu';

  @override
  String get helpDcRowLogP =>
      'Yalnızca güvenlik/sorun giderme; 30 gün sonra otomatik silinir';

  @override
  String get helpDcRequired => 'zorunlu';

  @override
  String get helpDcOptional => 'isteğe bağlı';

  @override
  String get helpDcFooter =>
      'Bu liste Çin PIPL Md. 17\'ye göre hazırlanmıştır; ayrıntılar Gizlilik Politikası\'nda.';

  @override
  String get helpDsIntro =>
      'Aşağıdaki durumlar dışında kişisel verilerinizi hiçbir üçüncü tarafa vermeyiz.';

  @override
  String get helpDsMail => 'E-posta servisi (Alibaba Cloud)';

  @override
  String get helpDsMailP =>
      'Doğrulama kodları ve bildirimleri gönderir; yalnızca alıcı adresi paylaşılır. Alibaba Cloud DirectMail kullanıyoruz.';

  @override
  String get helpDsPay => 'Ödeme sağlayıcıları (Apple / Google / Paddle)';

  @override
  String get helpDsPayP =>
      'Abonelik ödemelerini işler; sipariş bilgisi paylaşılır (veri içeriği hariç). Ödemeyi sağlayıcı doğrudan işler; ödeme bilgisi saklamayız.';

  @override
  String get helpDsNoSell => 'Üçüncü taraflara satılmaz';

  @override
  String get helpDsNoSellP =>
      'Kişisel verilerinizi satmıyor veya ticarete koşmuyoruz.';

  @override
  String get helpDsNoAds => 'Reklam için değil';

  @override
  String get helpDsNoAdsP =>
      'Reklam, üçüncü taraf analitiği veya davranış takibi yok.';

  @override
  String get helpDsNoTrain => 'AI eğitimi için değil';

  @override
  String get helpDsNoTrainP =>
      'İçerik şifreli — teknik olarak erişemeyiz, dolayısıyla eğitim verisine giremez.';

  @override
  String get helpPermCamera => 'Kamera (çekim)';

  @override
  String get helpPermCameraP =>
      'İstediğinizde foto eki çekmek için; arka planda kullanılmaz.';

  @override
  String get helpPermPhotos => 'Foto galerisi (seçim)';

  @override
  String get helpPermPhotosP =>
      'Foto eki eklerken kullanılır — yalnızca seçtiğiniz fotoğraflar, tam tarama yok.';

  @override
  String get helpPermNotif => 'Bildirimler (ajanda/ilaç hatırlatmaları)';

  @override
  String get helpPermNotifP =>
      'Cihazda tetiklenen yerel hatırlatmalar — ağ iletişimi yok.';

  @override
  String get helpPermNetwork => 'Ağ (veri eşitleme)';

  @override
  String get helpPermNetworkP =>
      'Bulut eşitleme sunucusuyla iletişim — uçtan uca şifreli eşitleme ve yedekleme için.';

  @override
  String get helpPermBiometric => 'Biyometri (Face ID / parmak izi)';

  @override
  String get helpPermBiometricP =>
      'Yalnızca sistem biyometrik istemini çağırır — uygulama parmak izi/yüz verisi toplamaz veya saklamaz, yalnızca geçti/kalmadı sonucunu alır; açma kimliği sistem güvenli deposunda kalır.';

  @override
  String get helpPermFooter =>
      'Uygulamanın istediği tüm izinler bunlar. Asla istemiyoruz: kişiler, arka plan konumu veya arka plan pano erişimi.';

  @override
  String get helpDiscHealth => 'Sağlık kayıtları';

  @override
  String get helpDiscHealthP =>
      'Sağlık özellikleri yalnızca muayeneleri, ilaçları ve sonuçları kaydeder, hatırlatır ve arşivler — tıbbi tavsiye, teşhis veya tedavi vermez. Sağlık sorunlarınız için yetkili bir hekime başvurun.';

  @override
  String get helpDiscSecurity => 'Veri güvenliği';

  @override
  String get helpDiscSecurityP =>
      'Verileriniz uçtan uca şifrelemeyle korunur. Ana parolayı ve kurtarma kodunu güvende tutun — kaybedilirse sunucu tarafındaki veriler kurtarılamaz. Düzenli olarak yedekleri güvenli yerel depoya alın.';

  @override
  String get helpDiscAvail => 'Hizmet kullanılabilirliği';

  @override
  String get helpDiscAvailP =>
      'Veriler varsayılan olarak cihazınızdadır; bulut arızası kayıt ve görüntülemeyi etkilemez. Hizmet kesintisi sorumluluğu, son 12 ayda ödediğiniz ücretlerle sınırlıdır.';

  @override
  String get helpDiscUser => 'Kullanıcı sorumluluğu';

  @override
  String get helpDiscUserP =>
      'Girdiğiniz verilerin doğruluğundan siz sorumlusunuz; uygulamayı yasa dışı içerik depolamak için kullanmayın.';

  @override
  String get helpDiscScope => 'Sorumluluk reddi kapsamı';

  @override
  String get helpDiscScopeP =>
      'Yasanın izin verdiği ölçüde dolaylı zararlardan ve kazanç kaybından sorumlu değiliz; parola kaybından kaynaklanan veri kaybı uçtan uca şifrelemenin tasarım özelliğidir ve tazmin edilmez.';

  @override
  String get helpDocBackupTitle => 'Yedekleme ve dışa aktarma';

  @override
  String get helpDocBackupBody =>
      'Tüm veriler dilediğiniz an cihazınıza JSON/CSV olarak aktarılır. Bulut verileri uçtan uca şifrelidir ve sunucu tarafından okunamaz; dışa aktarılan dosyalar şifreli değildir — güvenli bir yerde saklayın.';

  @override
  String get helpDocSubTitle => 'Abonelik ve kota';

  @override
  String get helpDocSubBody =>
      'Tüm veriler varsayılan olarak cihazdadır — uygulama kutudan çıkar; bulut eşitleme ve yedekleme, farklı depolama düzeyleriyle barındırma aboneliğine dahildir. Planınızı ve kullanımı Yönetim → Abonelik\'te görün.';

  @override
  String storageRowsCountN(Object n) {
    return '$n kayıt';
  }

  @override
  String get consentGateTitle => 'Abscondix\'e hoş geldiniz';

  @override
  String get consentGatePrivacy => 'Gizlilik Politikası Özeti';

  @override
  String get consentGateP1 =>
      'Yalnızca e-posta (kayıt için) ve kullanım üst verisi toplarız — verilerinizin içeriği cihazda şifrelenir, sunucu okuyamaz';

  @override
  String get consentGateP2 =>
      'Reklam yok, izleme yok, üçüncü taraf analitiği yok, veri satışı yok';

  @override
  String get consentGateP3 =>
      'Uygulama sağlık kayıtları içerir (hassas kişisel veri, ilk kullanımda ayrı onay istenir)';

  @override
  String get consentGateWarn => 'Önemli uyarı';

  @override
  String get consentGateWarnBody =>
      'Ana parola ve 12 kelimelik kurtarma kodu yalnızca sizde — kaybedilirse bulut verileri kurtarılamaz (uçtan uca şifrelemenin doğası). Kurtarma kodunu mutlaka yedekleyin.';

  @override
  String get consentGatePrivacyLink => 'Tam Gizlilik Politikası';

  @override
  String get consentGateTermsLink => 'Hizmet Şartları';

  @override
  String get consentGateAgree => 'Kabul et ve devam et';

  @override
  String get consentGateDisagree => 'Kabul etmiyorum';

  @override
  String get consentGateDisagreeTitle => 'Onay gerekli';

  @override
  String get consentGateDisagreeBody =>
      'Abscondix, Gizlilik Politikası ve Hizmet Şartları\'nı anlayıp kabul etmenizi gerektirir. Bunları dilediğiniz an Yardım Merkezi\'nde görebilirsiniz.';

  @override
  String get consentGateDisagreeRetry => 'Tekrar incele';

  @override
  String get consentGateExit => 'Uygulamadan çık';

  @override
  String get regConsentLabel =>
      'Hizmet Şartları ve Gizlilik Politikası\'nı okudum ve kabul ediyorum; uçtan uca şifrelemenin parola kaybı = bulut verilerinin kurtarılamaz olması anlamına geldiğini anlıyorum';

  @override
  String get healthConsentBarHint =>
      'Sağlık verileri hassas kişisel bilgidir; yalnızca cihazlarınızda ve şifreli bulutta uçtan uca şifreli tutulur. Tüm sağlık kayıtlarını dilediğiniz an silebilirsiniz.';

  @override
  String get healthConsentBarExpand => 'Tam bildirimi gör';

  @override
  String get regConsentRequired => 'Devam etmek için onay kutusunu işaretleyin';

  @override
  String get fbEmailIntro =>
      'Sorun mu, öneri mi? Bize yazın. E-posta sunucumuza bağlı değildir ve kesintilerde bile çalışır.';

  @override
  String get fbOpenMail => 'E-posta uygulamasını aç';

  @override
  String get fbCopyAddress => 'Adresi kopyala';

  @override
  String get fbCopied => 'Kopyalandı — e-posta uygulamanıza yapıştırın';

  @override
  String get fbEmailNote =>
      'E-postanız sunucularımızdan geçmez. Ekran görüntülerini doğrudan e-posta uygulamasında ekleyin.';

  @override
  String get fbMailSubject => 'Abscondix geri bildirim';

  @override
  String get diagLogTile => 'Tanılama günlüğünü dışa aktar';

  @override
  String get diagLogIntro =>
      'Tanılama günlükleri yalnızca teknik bilgi içerir (hatalar, yığın izleri, modül adları ve zaman damgaları) — verilerinizden hiçbiri yoktur. Yerel olarak 30 gün saklanır. Sorunları teşhis etmemize yardımcı olmak için dışa aktarılan dosyayı bir geri bildirim e-postasına ekleyin.';

  @override
  String get diagLogConfirm => 'Dışa aktar';

  @override
  String get diagLogEmpty => 'Dışa aktarılacak günlük henüz yok';

  @override
  String diagLogDone(String where) {
    return 'Tanılama günlüğü dışa aktarıldı: $where';
  }

  @override
  String get diagLogWhereShared =>
      ' paylaşım paneli (iOS’ta Dosyalar’a kaydederken seçtiğin konum)';

  @override
  String get diagLogWhereDownload =>
      'tarayıcı indirmesi (varsayılan İndirilenler klasörü)';

  @override
  String diagLogFailed(String error) {
    return 'Dışa aktarma başarısız: $error';
  }

  @override
  String fbMailBody(String version, String platform, String language) {
    return 'Sorununuzu veya önerinizi yazın:\n\n\n—\nUygulama sürümü: $version\nPlatform: $platform\nDil: $language';
  }

  @override
  String entValidityLabel(String value) {
    return 'Geçerlilik: $value';
  }

  @override
  String get entValidityPermanent => 'Kalıcı';

  @override
  String entValidityUntil(String date) {
    return '$date kadar';
  }
}
