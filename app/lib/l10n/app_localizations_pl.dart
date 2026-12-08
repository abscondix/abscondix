// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appTitle => 'Abscondix';

  @override
  String get navLedger => 'Zapisy';

  @override
  String get navItems => 'Rzeczy';

  @override
  String get vltEmpty => 'Brak zapisanych danych uwierzytelniających';

  @override
  String get vltSharedBadge => 'Udostępnione rodzinie';

  @override
  String get vltSharedReadonly =>
      'Wpisy udostępnione rodzinie są tylko do odczytu i można je kopiować; edycji dokonuje właściciel (zarządzaj w Udostępnianiu rodzinnym)';

  @override
  String sharedBadgeN(Object n, Object name) {
    return '$name +$n';
  }

  @override
  String get sharedBadgeOwner => 'od ';

  @override
  String get loadingCategories => 'Ładowanie kategorii…';

  @override
  String get shareTreeMemberHint =>
      'Znacznik „Udostępnione przez właściciela” = zakres udostępniony przez właściciela grupy (obowiązuje w całej grupie); poniżej możesz zaznaczyć własne treści do udostępnienia';

  @override
  String get shareTreeReadOnlyHint =>
      'Członek tylko do odczytu: może przeglądać zakresy udostępniania, ale nie zmieniać ich';

  @override
  String shareScopeBulkOnTitle(Object name) {
    return 'Udostępnij „$name”';
  }

  @override
  String get shareScopeBulkOnConfirm =>
      'Cała istniejąca i przyszła zawartość tego zakresu zostanie udostępniona grupie i widoczna dla rodziny. Udostępnić?';

  @override
  String shareScopeBulkOffTitle(Object name) {
    return 'Cofnij udostępnienie „$name”';
  }

  @override
  String get shareScopeBulkOffConfirm =>
      'Cała zawartość tego zakresu zostanie usunięta z grupy i rodzina już jej nie zobaczy. Cofnąć?';

  @override
  String get vltAdd => 'Dodaj';

  @override
  String get vltEdit => 'Edytuj dane uwierzytelniające';

  @override
  String get vltSite => 'Witryna (np. sklep internetowy)';

  @override
  String get vltUsername => 'Nazwa użytkownika';

  @override
  String get vltPassword => 'Hasło';

  @override
  String get vltTypePassword => 'Hasło';

  @override
  String get vltTypeIdCard => 'Dokument';

  @override
  String get vltTypeTotp => '2FA';

  @override
  String get vltTypeBankCard => 'Karta bankowa';

  @override
  String get vltTypeSshKey => 'Klucz SSH';

  @override
  String get vltSiteIdCard => 'Nazwa dokumentu (np. dowód)';

  @override
  String get vltSiteTotp => 'Usługa';

  @override
  String get vltSiteBankCard => 'Bank';

  @override
  String get vltSiteSshKey => 'Przeznaczenie/host';

  @override
  String get vltUserHolder => 'Imię i nazwisko / posiadacz';

  @override
  String get vltUserSsh => 'Nazwa użytkownika';

  @override
  String get vltFieldNumber => 'Numer dokumentu';

  @override
  String get vltFieldTotpSecret => 'Sekret TOTP (Base32)';

  @override
  String get vltFieldCardNo => 'Numer karty';

  @override
  String get vltFieldPrivateKey => 'Klucz prywatny';

  @override
  String get vltValidUntil => 'Ważne do';

  @override
  String get vltIssuer => 'Wystawca';

  @override
  String get vltCardType => 'Typ karty (debetowa/kredytowa)';

  @override
  String get vltUrl => 'Adres URL (opcjonalnie)';

  @override
  String get vltNote => 'Notatka (opcjonalnie)';

  @override
  String get vltGenerate => 'Wygeneruj';

  @override
  String get vltCheckOne => 'Sprawdź wycieki';

  @override
  String get vltCheckAll => 'Sprawdź wszystkie';

  @override
  String get vltCheckNone => 'Brak haseł do sprawdzenia';

  @override
  String get vltSafe => 'Nie znaleziono w znanych wyciekach';

  @override
  String get vltCopy => 'Skopiuj hasło';

  @override
  String get vltSaved => 'Zapisano';

  @override
  String get vltUpdated => 'Zaktualizowano';

  @override
  String get vltLockedHint => 'Sejf zablokowany — wpisz hasło główne';

  @override
  String get vltPlainWarning =>
      'Szyfrowanie E2EE wyłączone: hasła zapisane jawnie na tym urządzeniu. Włącz E2EE w sekcji Zarządzaj.';

  @override
  String vltPwnedCount(Object n) {
    return 'Znaleziono $n haseł w wyciekach!';
  }

  @override
  String vltPwned(Object n) {
    return 'Wyciek ($n wystąpień)';
  }

  @override
  String vltCopied(Object s) {
    return 'Skopiowano — schowek wyczyści się za ${s}s';
  }

  @override
  String get vltTotpWaitSecret => 'Wpisz prawidłowy sekret, aby pokazać kod';

  @override
  String get vltTotpCopied => 'Skopiowano';

  @override
  String get vltHealthEntry => 'Kontrola zdrowia sejfu';

  @override
  String vltHealthProgress(Object n, Object m) {
    return 'Sprawdzanie $n/$m …';
  }

  @override
  String vltCheckNetFail(Object n) {
    return 'Nie udało się sprawdzić: $n (sieć)';
  }

  @override
  String get schEmpty => 'Brak harmonogramów i zadań';

  @override
  String get schAdd => 'Dodaj';

  @override
  String get schEdit => 'Edytuj wpis';

  @override
  String get schTitle => 'Tytuł';

  @override
  String get schTitleRequired => 'Tytuł nie może być pusty';

  @override
  String get schNote => 'Notatka (opcjonalnie)';

  @override
  String get schKind => 'Rodzaj';

  @override
  String get schKindTodo => 'Zadanie';

  @override
  String get schKindEvent => 'Wydarzenie';

  @override
  String get schKindAnniversary => 'Rocznica';

  @override
  String get schRepeat => 'Powtarzanie';

  @override
  String get schRepeatLabel => 'Powtarza się';

  @override
  String get schRepNone => 'Nigdy';

  @override
  String get schRepDaily => 'Codziennie';

  @override
  String get schRepWeekly => 'Co tydzień';

  @override
  String get schRepMonthly => 'Co miesiąc';

  @override
  String get schRepYearly => 'Co rok';

  @override
  String get schRemind => 'Przypomnij (w aplikacji)';

  @override
  String get schRemindOff => 'Wyłączone';

  @override
  String schRemindAt(Object m) {
    return '$m min przed';
  }

  @override
  String get schOverdue => 'Zaległe';

  @override
  String get schToday => 'Dziś';

  @override
  String get schUpcoming => 'Nadchodzące';

  @override
  String get schDone => 'Zrobione';

  @override
  String get schAllDay => 'Cały dzień';

  @override
  String schDatePick(Object d) {
    return 'Data $d';
  }

  @override
  String schCountdown(Object d, Object h, Object m) {
    return 'za ${d}d ${h}g ${m}m';
  }

  @override
  String schCountdownHm(Object h, Object m) {
    return 'za ${h}g ${m}m';
  }

  @override
  String schCountdownM(Object m) {
    return 'za ${m}m';
  }

  @override
  String schRemindTooClose(Object m) {
    return 'Czas przypomnienia już minął lub jest za blisko (z wyprzedzeniem $m min) — nie ustawiono przypomnienia';
  }

  @override
  String get schNotifyFail =>
      'Nie udało się zaplanować przypomnienia (sprawdź uprawnienia powiadomień/alarmu)';

  @override
  String monthShort(Object m) {
    return '$m';
  }

  @override
  String schStartsAt(Object time) {
    return 'start o $time';
  }

  @override
  String schStartsAtDay(Object date) {
    return '$date (cały dzień)';
  }

  @override
  String get navSchedule => 'Harmonogram';

  @override
  String get navVault => 'Sejf';

  @override
  String get privacyFirstAsk =>
      'Minutowy audyt prywatności? (Zarządzaj → Obrona prywatności)';

  @override
  String get privacyFirstAskGo => 'Rób';

  @override
  String get privacyFirstAskLater => 'Później';

  @override
  String get navManage => 'Zarządzaj';

  @override
  String get navHealth => 'Zdrowie';

  @override
  String get navDashboard => 'Przegląd';

  @override
  String get navToday => 'Dziś';

  @override
  String get cmdPaletteHint => 'Szukaj w zapisach… (Ctrl+K)';

  @override
  String get cmdActionsHeader => 'Polecenia';

  @override
  String get cmdRecordsHeader => 'Zapisy';

  @override
  String get cmdNoResult => 'Brak wyników';

  @override
  String get cmdGoPrivacy => 'Dane i bezpieczeństwo';

  @override
  String get cmdGoSovereignty =>
      'Suwerenność danych (eksport/przekazanie/kosz)';

  @override
  String get cmdGoCategory => 'Centrum kategorii';

  @override
  String get paletteJumpGroup => 'Przejdź';

  @override
  String get paletteDomainSub => 'domena';

  @override
  String get paletteSettingsSub => 'ustawienia';

  @override
  String get insightEnable => 'Karty analiz';

  @override
  String get insightEnableDesc =>
      'Lokalny silnik reguł (dane nie opuszczają urządzenia); domyślnie wyłączony — po włączeniu trafienia widoczne w przeglądzie';

  @override
  String get insightParamDeficit => 'Miesiące deficytu z rzędu';

  @override
  String get insightParamShare => 'Udział jednej kategorii %';

  @override
  String get insightParamPile => 'Zaległe wpisy narosłe';

  @override
  String get insightParamMeds => 'Dni do końca leków';

  @override
  String get insightSaved => 'Parametry zapisane i zastosowane';

  @override
  String get insightParamsTitle => 'Parametry analiz';

  @override
  String insRuleDeficit(Object n, Object cur) {
    return '„$cur” ma deficyt od $n miesięcy z rzędu — sprawdź strukturę wydatków';
  }

  @override
  String insRuleShare(Object cat, Object share) {
    return '„$cat” to $share% wydatków tego miesiąca — spora koncentracja';
  }

  @override
  String insRuleWarranty(Object n) {
    return '$n rzeczy z kończącą się gwarancją — zaplanuj';
  }

  @override
  String insRuleBorrow(Object n) {
    return '$n pożyczonych rzeczy z terminem zwrotu przekroczonym lub bliskim';
  }

  @override
  String insRulePile(Object n) {
    return 'Zaległych wpisów: $n — posprzątaj lub przełóż';
  }

  @override
  String insRuleMeds(Object n, Object days) {
    return '$n planów leków kończy się w ciągu $days dni';
  }

  @override
  String get accountsSectionTitle => 'Konta księgowe';

  @override
  String get sectionBooks => 'Książki';

  @override
  String get newBook => 'Nowa książka';

  @override
  String get newBookHint => 'np. rozliczenia, podróż';

  @override
  String get sectionCategories => 'Kategorie';

  @override
  String get kindExpense => 'Wydatek';

  @override
  String get kindIncome => 'Przychód';

  @override
  String categoryWithKind(Object name, Object kind) {
    return '$name ($kind)';
  }

  @override
  String addSubOf(Object name) {
    return 'Dodaj podkategorię do „$name”';
  }

  @override
  String newSubUnder(Object name) {
    return 'Nowa podkategoria w „$name”';
  }

  @override
  String get newTopCategory => 'Nowa kategoria nadrzędna';

  @override
  String get categoryNameHint => 'Nazwa kategorii';

  @override
  String get nameHint => 'Nazwa';

  @override
  String get renameCategory => 'Zmień nazwę kategorii';

  @override
  String get rename => 'Zmień nazwę';

  @override
  String get bookDeleteEntry => 'Usuń książkę';

  @override
  String get bookDeleteConfirm =>
      'Usunąć książkę? Transakcje zostają (widoczne w „Wszystkie”); książkę można przywrócić z kosza.';

  @override
  String get disableKeepHistory => 'Wyłącz (historia zachowana)';

  @override
  String get cancel => 'Anuluj';

  @override
  String get confirm => 'OK';

  @override
  String get done => 'Gotowe';

  @override
  String get next => 'Dalej';

  @override
  String get retry => 'Ponów';

  @override
  String get exportTitle => 'Eksport danych';

  @override
  String get exportEntry => 'Eksport danych';

  @override
  String get exportEntrySub => 'Pełna kopia JSON / CSV księgi, w pełni offline';

  @override
  String get exportAuditEntry => 'Audyt eksportu';

  @override
  String get exportAuditEntrySub =>
      'Ślad danych opuszczających urządzenie: podgląd i czyszczenie';

  @override
  String get exportStepRange => '1. Zakres';

  @override
  String get exportDomainLedger => 'Księga';

  @override
  String get exportDomainLedgerSub =>
      'Książki, kategorie, konta, wszystkie transakcje (wraz z przelewami/korektami)';

  @override
  String get exportDomainItems => 'Rzeczy';

  @override
  String get exportDomainItemsSub => 'Rzeczy, zdarzenia, kategorie rzeczy';

  @override
  String get exportDomainAccounts => 'Konta';

  @override
  String get exportDomainSchedule => 'Harmonogramy';

  @override
  String get exportDomainHealth => 'Zdrowie';

  @override
  String get exportDomainVault => 'Sejf';

  @override
  String get exportDomainVaultSub =>
      'Dane uwierzytelniające są wrażliwe: eksportowane jawnie, chroń plik';

  @override
  String get exportDomainChecklists => 'Listy zadań';

  @override
  String get exportDomainPlaceFavs => 'Ulubione miejsca';

  @override
  String get exportDomainNotes => 'Szybkie notatki';

  @override
  String get exportDomainAlbum => 'Album';

  @override
  String get exportPackModeTitle => 'Zawartość pakietu';

  @override
  String get exportPackModeFull => 'Pełny pakiet (zalecany)';

  @override
  String get exportPackModeFullSub =>
      'Dane + pliki zdjęć/załączników, z raportem offline do czytania w zipie';

  @override
  String get exportPackModeDataOnly => 'Tylko dane';

  @override
  String get exportPackModeDataOnlySub =>
      'Tylko wiersze danych, bez plików zdjęć/załączników (mniejszy rozmiar)';

  @override
  String get exportVaultConfirmTitle => 'Wyeksportować sejf?';

  @override
  String get exportVaultConfirmBody =>
      'Dane sejfu w eksporcie będą jawne — każdy z plikiem je odczyta. Dołączyć?';

  @override
  String get exportXlsxDomainNote =>
      'Excel obsługuje tylko księgę i rzeczy; pozostałe domeny zostaną pominięte';

  @override
  String get exportXlsxNoDomain =>
      'Excel tylko księga i rzeczy — wybierz co najmniej jeden';

  @override
  String get exportTimeRange => 'Zakres czasu';

  @override
  String get exportAllTime => 'Cały czas';

  @override
  String get exportCustomRange => 'Własny zakres';

  @override
  String get exportRangeLedgerOnly => 'Filtr czasu dotyczy tylko transakcji';

  @override
  String get exportRangeRequired => 'Najpierw wybierz daty początku i końca';

  @override
  String get exportFrom => 'Od';

  @override
  String get exportTo => 'Do';

  @override
  String get exportStepFormat => '2. Format';

  @override
  String get exportFormatJson => 'Pakiet danych (pełna kopia zip)';

  @override
  String get exportFormatJsonSub =>
      'Dane + zdjęcia/załączniki i czytelny raport; w pełni przywracalne na stronie importu';

  @override
  String get exportFormatCsv => 'CSV (przenośna księga)';

  @override
  String get exportFormatCsvSub =>
      'Wiersze przychodów/wydatków; odczytywalne przez import rachunków';

  @override
  String get exportCsvLedgerOnly =>
      'CSV eksportuje tylko księgę (przelewy/korekty jako wiersze pozabilansowe)';

  @override
  String get exportFormatXlsx => 'Pełny Excel (.xlsx)';

  @override
  String get exportFormatXlsxSub =>
      'Jeden plik, wiele arkuszy: księga/książki/kategorie/konta/rzeczy — czytelne i reimportowalne';

  @override
  String get exportXlsxRangeNote =>
      'Zakres czasu dotyczy tylko arkusza księgi; pozostałe arkusze są zawsze pełne.';

  @override
  String exportRangePrecisionNote(Object tz) {
    return 'Dokładność do sekundy, w Twojej strefie czasowej ($tz)';
  }

  @override
  String get exportDeleteOne => 'Usuń ten wpis';

  @override
  String get backupFileLabel => 'Plik kopii Abscondix (json/xlsx)';

  @override
  String get importBackupTab => 'Importuj kopię Abscondix';

  @override
  String get importExternalTab => 'Importuj rachunki zewnętrzne';

  @override
  String get importZipTitle => 'Pakiet danych Abscondix (zip)';

  @override
  String get importZipModeFull => 'Pełny pakiet';

  @override
  String get importZipModeDataOnly => 'Tylko dane';

  @override
  String importZipDomainsN(int n) {
    return '$n domen';
  }

  @override
  String importZipFilesN(int n) {
    return '$n załączników';
  }

  @override
  String get importZipAllNote =>
      'Przywróci wszystkie domeny pakietu (semantyka scalania: tylko wstawianie lub aktualizacja, nigdy usunięcie lokalnych danych).';

  @override
  String get pickBackupFile => 'Wybierz plik kopii (.zip / .json / .xlsx)';

  @override
  String get pickBackupHint =>
      'Pakiet (zip) / JSON / Excel z Zarządzaj → Eksport danych. Najpierw wybierz plik, potem co przywrócić.';

  @override
  String get importPickDomains => 'Wybierz, co zaimportować';

  @override
  String get domainLedgerSubJ =>
      'Książki, kategorie, wszystkie transakcje (wraz z przelewami/korektami)';

  @override
  String get domainLedgerSubX =>
      'Książki, kategorie + arkusz księgi (transakcje przez podgląd)';

  @override
  String get importApply => 'Rozpocznij przywracanie';

  @override
  String get importBackupNote =>
      'Semantyka scalania: przy duplikatach wygrywa nowszy; nic istniejącego nie jest usuwane.';

  @override
  String get externalOnlyLedger =>
      'Źródła zewnętrzne obsługują na razie tylko rachunki księgi (dla rzeczy/kont użyj kopii zapasowej Abscondix)';

  @override
  String get xlsxLedgerSheetBad =>
      'Arkusz księgi nierozpoznawalny (nagłówek niekompletny)';

  @override
  String xlsxMergedSummary(Object merged, Object skipped) {
    return 'Rzeczy/konta/książki/kategorie scalone: zapisano $merged, zachowano $skipped';
  }

  @override
  String get fbTitle => 'Zgłoś błąd / uwagi';

  @override
  String get helpDocs => 'Instrukcja obsługi';

  @override
  String get apkDlTitle => 'Pobierz instalator (APK)';

  @override
  String get apkDlQrHint =>
      'Zeskanuj innym urządzeniem, aby pobrać bezpośrednio';

  @override
  String get helpCheckUpdate => 'Aktualizacja / pobierz instalator';

  @override
  String get helpFeedback => 'Zgłoś błąd / uwagi';

  @override
  String get helpAbout => 'O aplikacji';

  @override
  String get helpPrivacy => 'Polityka prywatności';

  @override
  String get termsTitle => 'Regulamin usługi';

  @override
  String get termsSec1Title => '1. Charakter usługi';

  @override
  String get termsSec1Body =>
      'Abscondix zapewnia narzędzia do prowadzenia osobistych i rodzinnych zapisów: księgowości, inwentarza, zdrowia i innych. Twoje dane domyślnie pozostają na Twoim urządzeniu; po włączeniu synchronizacji są wysyłane w formie szyfrowanej end-to-end na serwer, z którym się łączysz, a serwer nie może ich odszyfrować.';

  @override
  String get termsSec2Title => '2. Konto i bezpieczeństwo';

  @override
  String get termsSec2Body =>
      'Konta rejestruje się adresem e-mail. Hasło główne to jedyny klucz do Twoich danych: nigdy nie opuszcza urządzenia i nie możemy go odzyskać. Jeśli je zgubisz bez użytecznego kodu odzyskiwania, zaszyfrowane dane będą nieodzyskiwalne — to skutek szyfrowania end-to-end. Przechowuj hasło i kody odzyskiwania bezpiecznie.';

  @override
  String get termsSec3Title => '3. Twoje zachowanie';

  @override
  String get termsSec3Body =>
      'Zobowiązujesz się korzystać z usługi zgodnie z prawem i nie przechowywać ani rozpowszechniać informacji niezgodnych z prawem. Odpowiadasz za przechowywane treści i ich legalność; aplikacja jest narzędziem do prowadzenia zapisów.';

  @override
  String get termsSec4Title => '4. Własność intelektualna';

  @override
  String get termsSec4Body =>
      'Oprogramowanie i powiązane prawa należą do dewelopera. Części open-source podlegają własnym licencjom. Treści, które przechowujesz, są Twoje; nie rościmy do nich żadnych praw.';

  @override
  String get termsSec5Title => '5. Dane i kopie zapasowe';

  @override
  String get termsSec5Body =>
      'Twoje dane należą do Ciebie i można je wyeksportować z aplikacji w dowolnym momencie. Zalecamy regularne kopie zapasowe. W zakresie dozwolonym prawem nie odpowiadamy za utratę danych wskutek utraty urządzenia, awarii systemu lub utraty hasła.';

  @override
  String get termsSec6Title => '6. Zastrzeżenia';

  @override
  String get termsSec6Body =>
      'Usługa jest świadczona „w stanie, w jakim jest\". Zapisy i przypomnienia w dziedzinie zdrowia służą wyłącznie porządkowaniu informacji i nie stanowią porady ani diagnozy medycznej — w sprawach zdrowotnych konsultuj lekarzy. W maksymalnym zakresie dozwolonym prawem nie odpowiadamy za straty pośrednie.';

  @override
  String get termsSec7Title => '7. Zmiany i zakończenie usługi';

  @override
  String get termsSec7Body =>
      'Usługa może się zmieniać lub zostać zakończona wraz z rozwojem produktu. W razie zakończenia usługi hostowanej powiadomimy Cię wcześniej i zapewnimy możliwość eksportu; możesz też w każdej chwili przenieść się na własny serwer.';

  @override
  String get termsSec8Title => '8. Prawo właściwe i kontakt';

  @override
  String get termsSec8Body =>
      'Regulamin podlega właściwemu prawu. Pytania dotyczące regulaminu lub usługi kieruj na support@abscondix.com.';

  @override
  String get helpLicenses => 'Licencje open-source';

  @override
  String get helpChecking => 'Sprawdzanie aktualizacji…';

  @override
  String get iosUpdateHint =>
      'Aktualizacje w aplikacji nie są jeszcze dostępne na iOS. W fazie rozwoju instaluj ponownie z Maca; po publikacji w App Store aktualizacje będą przychodzić ze sklepu.';

  @override
  String get iosUpdateGoStore => 'Otwórz w App Store';

  @override
  String get updStart => 'Rozpocznij pobieranie';

  @override
  String get updBrowserDownload => 'Pobierz w przeglądarce';

  @override
  String get updLater => 'Później';

  @override
  String get updCancelDl => 'Anuluj';

  @override
  String get updDownloading => 'Pobieranie';

  @override
  String get updVerifying => 'Weryfikacja… (SHA256)';

  @override
  String get updReady =>
      'Pobieranie zakończone i zweryfikowane, gotowe do instalacji';

  @override
  String get updInstall => 'Zainstaluj';

  @override
  String get updNeedGrant =>
      'Najpierw zezwól na instalacje z tej aplikacji (w ustawieniach systemu, jednorazowo), potem wróć i dotknij „Zainstaluj”';

  @override
  String get updGoSettings => 'Otwórz ustawienia';

  @override
  String get updVerifyFail =>
      'Suma kontrolna pakietu niezgodna (SHA256); plik usunięty, spróbuj później';

  @override
  String get updNoSha =>
      'Serwer nie dostarczył sumy kontrolnej pakietu (SHA256); instalacja odrzucona';

  @override
  String updDownloadFail(Object reason) {
    return 'Pobieranie nie powiodło się: $reason';
  }

  @override
  String get updWebHint =>
      'Otwarto przeglądarkę do pobrania; potem zainstaluj ręcznie';

  @override
  String helpUpdateAvailable(Object version) {
    return 'Dostępna nowa wersja $version';
  }

  @override
  String helpUpdateUpToDate(Object version) {
    return 'Masz najnowszą wersję ($version)';
  }

  @override
  String get helpUpdateNotes => 'Informacje o wydaniu';

  @override
  String get helpUpdateNoInfo =>
      'Nie można teraz sprawdzić aktualizacji, spróbuj później';

  @override
  String get helpUpdateNoServer =>
      'Serwer nieskonfigurowany (najpierw Zarządzaj → Konto)';

  @override
  String helpUpdateFetchFail(Object base) {
    return 'Nie udało się pobrać informacji z $base, spróbuj ponownie';
  }

  @override
  String helpCurrentVersion(Object version) {
    return 'Bieżąca wersja: $version';
  }

  @override
  String helpLatestVersion(Object version) {
    return 'Najnowsza wersja: $version (instalator)';
  }

  @override
  String helpApkVersion(Object version) {
    return 'Wersja instalatora: $version';
  }

  @override
  String get helpLocalNewer =>
      'Bieżąca wersja jest nowsza od instalatora (kompilacja lokalna/beta — pobieranie zbędne)';

  @override
  String get aboutTitle => 'O aplikacji';

  @override
  String get aboutAppName => 'Abscondix';

  @override
  String get aboutVersion => 'Wersja';

  @override
  String get aboutBuild => 'Kompilacja';

  @override
  String get aboutServer => 'Serwer';

  @override
  String get aboutE2ee => 'Szyfrowanie E2EE';

  @override
  String get aboutE2eeOn => 'włączone';

  @override
  String get aboutE2eeOff => 'wyłączone';

  @override
  String get helpDocIntroTitle => 'Szybki start';

  @override
  String get helpDocIntroBody =>
      'Działa od razu; domyślnie dane zostają tylko na tym urządzeniu. Dolne zakładki: Zapisy / Rzeczy / Zdrowie / Harmonogram / Zarządzaj; «＋» w prawym dolnym rogu zapisuje transakcję, a jego plakietki dodają rzeczy, dane zdrowotne i wpisy.';

  @override
  String get helpDocLedgerTitle => 'Zapisy';

  @override
  String get helpDocLedgerBody =>
      'Wiele książek, kategorie dwupoziomowe, przychody/wydatki/przelewy/salda otwarcia/korekty; import CSV z Alipay/WeChat/Qianji/Suishouji/JD; skanowanie paragonów OCR. Kwoty dokładne do grosza, historia tylko dopisywana.';

  @override
  String get helpDocItemsTitle => 'Rzeczy';

  @override
  String get helpDocItemsBody =>
      'Ewidencja rzeczy fizycznych i cyfrowych: drzewo kategorii, słownik miejsc, przypomnienia gwarancji i polis, wykrywanie subskrypcji; zdjęcia synchronizowane z szyfrowaniem E2EE.';

  @override
  String get helpDocHealthTitle => 'Karta zdrowia';

  @override
  String get helpDocHealthBody =>
      'Wizyty, badania, leki, wskaźniki; zdjęcia dokumentów i powiązania z wizytami kontrolnymi. Przy pierwszym użyciu wymagana zgoda.';

  @override
  String get helpDocScheduleTitle => 'Harmonogram i przypomnienia';

  @override
  String get helpDocScheduleBody =>
      'Widok listy (zaległe/dziś/nadchodzące/zrobione), reguły powtarzania, odhaczanie i powiadomienia push (dźwięk opcjonalnie).';

  @override
  String get helpDocVaultTitle => 'Sejf';

  @override
  String get helpDocVaultBody =>
      'Przechowuj hasła, dokumenty, kody TOTP, karty bankowe, klucze SSH; TOTP liczone w całości na urządzeniu, sekrety nigdy go nie opuszczają.';

  @override
  String get helpDocAccountsTitle => 'Konta i waluty';

  @override
  String get helpDocAccountsBody =>
      'Zarządzaj wieloma kontami i walutami: przelewy, migawki sald, przewalutowanie; kwoty w najmniejszej jednostce waluty.';

  @override
  String get helpDocSyncTitle => 'Synchronizacja i szyfrowanie E2EE';

  @override
  String get helpDocSyncBody =>
      'Domyślnie działa offline. Po włączeniu E2EE wszystko wysyłane na serwer pozostaje zaszyfrowane (serwer nie widzi jawnych danych). Chroń hasło główne i 12-słowny kod odzyskiwania; kod umożliwia reset zapomnianego hasła.';

  @override
  String get helpDocFamilyTitle =>
      'Udostępnianie rodzinne i suwerenność danych';

  @override
  String get helpDocFamilyBody =>
      'Utwórz grupę rodzinną i udostępniaj książki, rzeczy, harmonogramy i zdjęcia całym domenem, kategoriami lub pojedynczymi wpisami. Eksport, import, kosz i audyt w Zarządzaj → Dane.';

  @override
  String get helpPrivIntroTitle => 'Zasady';

  @override
  String get helpPrivIntroBody =>
      'Abscondix stosuje minimalizację danych i priorytet prywatności: nie zbierać zbednego, przetwarzać na urządzeniu, gdy to możliwe.';

  @override
  String get helpPrivCollectTitle => 'Co zbieramy';

  @override
  String get helpPrivCollectBody =>
      'Tylko gdy rejestrujesz się i włączasz synchronizację, na oficjalny serwer trafiają dane zaszyfrowane E2EE; serwer nie może ich odszyfrować. Aplikacja nie zawiera SDK analityki ani reklam firm trzecich.';

  @override
  String get helpPrivLocalTitle => 'Dane lokalne';

  @override
  String get helpPrivLocalBody =>
      'Dane żyją w lokalnej bazie; przy włączonym pełnym szyfrowaniu zapisywane zaszyfrowane. Eksport lub wyczyszczenie w dowolnym momencie w Dane.';

  @override
  String get helpPrivCloudTitle => 'Chmura i konto';

  @override
  String get helpPrivCloudBody =>
      'Token konta i hasło główne identyfikują konto i odszyfrowują dane; hasło nigdy nie opuszcza urządzenia (klucze pochodne liczone lokalnie). Opinie z aplikacji (tekst + zrzuty) trafiają do administratora Twojego serwera tylko, gdy sam je wyślesz — bez poczty firm trzecich. Wiadomości zwrotne trafiają do skrzynki wsparcia tylko wtedy, gdy sam je wyślesz — nie przechodzą przez serwer synchronizacji.';

  @override
  String get helpPrivThirdTitle => 'Podmioty trzecie i udostępnianie';

  @override
  String get helpPrivThirdBody =>
      'Nigdy nie sprzedajemy ani nie przekazujemy Twoich danych podmiotom trzecim; udostępnianie rodzinne widoczne tylko dla członków grup, do których sam dołączyłeś.';

  @override
  String get helpPrivOcrTitle => 'Informacja o jakości rozpoznawania';

  @override
  String get helpPrivOcrBody =>
      'Rozpoznawanie zdjęć odbywa się na Twoim urządzeniu; rozpoznana treść nigdy nie jest automatycznie wysyłana. Jeśli sam wyślesz wiadomość zwrotną przez „Niedokładne? Pomóż nam ulepszyć”, jej treść (wraz z załączonymi zdjęciami dokumentów) będzie czytana wyłącznie w celu ulepszania algorytmu rozpoznawania. Przed wysłaniem możesz sprawdzić lub usunąć załączniki.';

  @override
  String get helpPrivRightsTitle => 'Twoje prawa';

  @override
  String get helpPrivRightsBody =>
      'W dowolnym momencie możesz eksportować, edytować lub usuwać dane, a także usunąć konto (dane na serwerze też zostaną usunięte).';

  @override
  String get helpPrivContactTitle => 'Skontaktuj się z nami';

  @override
  String get helpPrivContactBody =>
      'W sprawach prywatności skontaktuj się z nami przez sekcję Opinii.';

  @override
  String get exportRun => 'Eksportuj';

  @override
  String get exportReadyHint => 'Dotknij Eksportuj, aby utworzyć plik lokalny';

  @override
  String get exportDone => 'Eksport zakończony';

  @override
  String get exportFileName => 'Nazwa pliku';

  @override
  String get exportFileSize => 'Rozmiar';

  @override
  String get exportRowCount => 'Wiersze';

  @override
  String get exportSavedTo => 'Zapisano w';

  @override
  String get exportJsonNote =>
      'Pakiet danych to pełna kopia: wszystkie pola i wpisy z miękkim usunięciem; można podejrzeć po rozpakowaniu i przywrócić w każdej chwili na stronie Importu.';

  @override
  String get exportCsvNote =>
      'CSV jest przenośny: tylko wiersze przychodów/wydatków da się ponownie wczytać; przelewy/korekty tylko do wglądu. Pełna kopia — JSON.';

  @override
  String get exportAuditNote =>
      'Ten eksport został zapisany w lokalnym dzienniku audytu (Zarządzaj → Audyt eksportu).';

  @override
  String get exportAuditTitle => 'Audyt eksportu';

  @override
  String get exportAuditEmpty => 'Brak jeszcze zapisów eksportu danych';

  @override
  String get exportClearAudit => 'Wyczyść wszystkie wpisy';

  @override
  String get exportClearConfirm => 'Usunąć wszystkie wpisy audytu eksportu?';

  @override
  String get e2eeOn => 'włączone';

  @override
  String get e2eeEnableBtn => 'Ustaw hasło główne i włącz';

  @override
  String get e2eeChangePassBtn => 'Zmień hasło';

  @override
  String get accRecoveryEntry => 'Kod odzyskiwania';

  @override
  String get accNewDeviceLogin => 'Logowanie na nowym urządzeniu';

  @override
  String get accRecoveryStatus => 'Kod odzyskiwania';

  @override
  String get accRecoveryOn => 'wygenerowany';

  @override
  String get accRecoveryOnHint =>
      'Wygenerowany, niepodglądalny; dotknij, aby wygenerować ponownie';

  @override
  String get accRecoveryCannotView =>
      'Kod odzyskiwania pokazywany jest raz, przy generowaniu. Serwer przechowuje tylko zaszyfrowaną kopertę, więc żadne urządzenie — także to, które go utworzyło — nie wyświetli słów ponownie.';

  @override
  String get accRecoveryOff => 'niewygenerowany';

  @override
  String get accRecoveryOffHint =>
      'Brak kodu odzyskiwania. Utraconego hasła głównego nie da się odzyskać — wygeneruj go teraz.';

  @override
  String get accRecoveryGenerate => 'Wygeneruj kod odzyskiwania';

  @override
  String get accRecoveryRegenerate => 'Wygeneruj ponownie kod odzyskiwania';

  @override
  String get accRecoveryRegenConfirm =>
      'Ponowne wygenerowanie natychmiast unieważnia stary kod. Kontynuować?';

  @override
  String get accRecoveryTitle => 'Kod odzyskiwania (zapisz go)';

  @override
  String get accRecoveryHint =>
      'Kod pokazywany raz — zapisz i przechowuj bezpiecznie; odzyska dane po utracie hasła głównego.';

  @override
  String get accRecoveryCopy => 'Skopiuj';

  @override
  String get accRecoveryCopied => 'Skopiowano';

  @override
  String get accRecoveryDone => 'Zapisałem';

  @override
  String get accRecoveryVerify => 'Zweryfikuj zapis';

  @override
  String get accRecoveryVerifyTitle => 'Weryfikacja kodu odzyskiwania';

  @override
  String get accRecoveryVerifyHint =>
      'Wpisz ponownie 12 słów w kolejności; opcjonalnie, tylko dla potwierdzenia zapisu.';

  @override
  String get accRecoveryVerifyOk => 'Kod odzyskiwania zweryfikowany';

  @override
  String get accRecoveryVerifyFail =>
      'Kod niezgodny — sprawdź i spróbuj ponownie';

  @override
  String get accRecoveryUse => 'Odzyskaj kodem';

  @override
  String get accRecoveryUseHint =>
      'Wpisz 12 słów, a potem ustaw nowe hasło główne.';

  @override
  String get accRecoveryCodeLabel => 'Kod odzyskiwania (12 słów)';

  @override
  String get accRecoveryNewPass => 'Nowe hasło główne (min. 8 znaków)';

  @override
  String get accRecoveryNewPassConfirm => 'Potwierdź nowe hasło główne';

  @override
  String get accRecoveryPassMismatch => 'Wpisane hasła nie są zgodne';

  @override
  String get accRecoveryRestored => 'Odzyskano — ustawiono nowe hasło główne';

  @override
  String get accRecoveryNeedPass =>
      'Wpisz bieżące hasło główne, aby wygenerować kod odzyskiwania';

  @override
  String get accRecoveryUploadWarn =>
      'Kod nie został wysłany na serwer; spróbuj ponownie na stronie Konta.';

  @override
  String get e2eePassLabel => 'Hasło główne (min. 8 znaków)';

  @override
  String get e2eeNewPassLabel => 'Nowe hasło (min. 8 znaków)';

  @override
  String get e2eeOldPassLabel => 'Bieżące hasło';

  @override
  String get e2eePassConfirmLabel => 'Powtórz, aby potwierdzić';

  @override
  String get e2eeEnableDesc =>
      'Po włączeniu serwer przechowuje wyłącznie szyfrogram i metadane synchronizacji (czasy/flagi usunięcia) — zero treści. Przy włączeniu generowany jest 12-słowny kod odzyskiwania — zapisz go. Zapomniane hasło można zresetować kodem odzyskiwania.';

  @override
  String get e2eePassChanged =>
      'Hasło zmienione (dane niezaszyfrowane ponownie; koperta przepakowana)';

  @override
  String get syncE2eeKeyMissing => 'Brak klucza E2EE — najpierw go przywróć';

  @override
  String get syncPlaintextDisabled =>
      'Synchronizacja jawnym tekstem wyłączona: najpierw włącz poniżej E2EE, potem synchronizuj (dane będą szyfrowane E2EE)';

  @override
  String get bkNeedKeyTitle => 'Przywróć szyfrowanie';

  @override
  String get bkNeedKeyBody =>
      'Odszyfrowanie kopii w chmurze wymaga hasła głównego (używane tylko na tym urządzeniu, nigdy nie wysyłane).';

  @override
  String get manageGroupLedger => 'Zapisy';

  @override
  String get dataImportTitle => 'Import';

  @override
  String get dataImportTile => 'Importuj dane';

  @override
  String get dataImportSub =>
      'Baza danych Abscondix (JSON/ZIP/XLSX) — przywracanie kopii i migracja';

  @override
  String get dataExportTitle => 'Eksport';

  @override
  String get accQuotaManage => 'Plan i limit';

  @override
  String get accStatusServer => 'Serwer';

  @override
  String get accStatusUser => 'Użytkownik';

  @override
  String get accStatusSync => 'Synchronizacja';

  @override
  String get accStatusE2ee => 'Szyfrowanie';

  @override
  String get accE2eeMismatch =>
      'Część zaszyfrowanych danych nie da się odszyfrować';

  @override
  String accE2eeMismatchHint(Object n) {
    return '$n wierszy na serwerze nie daje się odszyfrować kluczem tego urządzenia. Dwie możliwości: ① nowe urządzenie albo zmiana hasła głównego na innym urządzeniu — dotknij poniżej „Odblokuj hasłem głównym”; ② to stare wiersze zaszyfrowane dawnym hasłem — żadne hasło ich nie otworzy (reszta danych nietknięta); dotknij „Ignoruj stare wiersze”.';
  }

  @override
  String get accE2eeRecoverBtn => 'Odblokuj hasłem głównym';

  @override
  String get accE2eeRecoverTitle => 'Wpisz hasło główne';

  @override
  String get accE2eeRecoverHint =>
      'Wpisz hasło główne tego konta (ustawione przy pierwszym włączeniu szyfrowania). Urządzenie odtworzy klucz odszyfrowania; jeśli klucz lokalny nie działa, automatycznie użyta zostanie koperta klucza z serwera.';

  @override
  String get accE2eeRecoverDone => 'Odblokowano, trwa synchronizacja…';

  @override
  String get accStatusTier => 'Plan';

  @override
  String get accStatusUsage => 'Całkowite użycie';

  @override
  String get accStatusQuota => 'Limit';

  @override
  String get entQuotaUnlimited => 'Bez limitu';

  @override
  String entQuotaGb(Object gb) {
    return '$gb GB';
  }

  @override
  String get e2eeEnabledToast => 'Szyfrowanie E2EE włączone';

  @override
  String get entSection => 'Członkostwo i limit';

  @override
  String get entTierFree => 'Free';

  @override
  String get entTierPro => 'Pro';

  @override
  String get entTierFounder => 'Founder';

  @override
  String entQuotaLabel(Object gb) {
    return 'Pojemność pamięci: $gb GB';
  }

  @override
  String get entRestore => 'Przywróć zakup';

  @override
  String get entReceiptLabel => 'Potwierdzenie ze strony (bilet base64)';

  @override
  String get entRestored => 'Przywrócono';

  @override
  String get entEditQuota => 'Dostosuj limit';

  @override
  String get entEditQuotaHint =>
      'Ustaw własny limit pojemności (pełne GB; pusto = anuluj). Szyfrowane zapisy, zdjęcia i kopie liczone razem.';

  @override
  String get entQuotaGbLabel => 'Limit (GB)';

  @override
  String get entQuotaReset => 'Przywróć domyślny';

  @override
  String get entPrivacyPromise =>
      'Eksport, szyfrowanie i usuwanie na zawsze bezpłatne — fundamenty prywatności nigdy za paywallem.';

  @override
  String get bkSection => 'Kopia w chmurze (E2EE)';

  @override
  String get bkAuto =>
      'Automatyczna kopia (codziennie, sprawdzana przy starcie)';

  @override
  String get bkNever => 'Nigdy nie wykonano';

  @override
  String bkLast(Object time) {
    return 'Ostatnia kopia: $time';
  }

  @override
  String get bkBackupNow => 'Wykonaj kopię teraz';

  @override
  String get bkRestore => 'Przywróć z kopii…';

  @override
  String get bkPrivacyNote =>
      'Kopie wysyłane z szyfrowaniem E2EE; serwer widzi tylko szyfrogram. Przywracanie nigdy nie jest limitowane.';

  @override
  String bkDone(Object kb, Object pruned) {
    return 'Kopia zakończona: $kb KB (wycięto $pruned starych wersji)';
  }

  @override
  String get bkQuotaTitle => 'Limit pamięci wyczerpany';

  @override
  String bkQuotaBody(Object quota, Object used) {
    return 'Limit $quota GB, użyte $used GB (zapisy/zdjęcia/kopie łącznie). Podnieś plan lub zmień własny limit w Członkostwie.';
  }

  @override
  String get bkQuotaGoEnt => 'Przejdź do Członkostwa';

  @override
  String get bkNoVersions => 'Brak wersji kopii na serwerze';

  @override
  String get bkPickVersion => 'Wybierz wersję do przywrócenia';

  @override
  String get bkRestoreConfirmTitle => 'Przywrócić kopię?';

  @override
  String get bkRestoreConfirmBody =>
      'Zawartość kopii zostanie scalona z lokalną bazą (nic nie jest usuwane; przy duplikatach wygrywa nowszy updated_at).';

  @override
  String bkRestored(Object n) {
    return 'Przywrócono: dodano/zaktualizowano $n wierszy';
  }

  @override
  String get pvSection => 'Obrona prywatności';

  @override
  String get pvBreachTitle => 'Sprawdzanie wycieków e-mail (HIBP)';

  @override
  String get pvBreachDesc =>
      'Sprawdzanie wycieków idzie bezpośrednio do haveibeenpwned.com (BYOK: własny klucz API) — serwer Abscondix nie uczestniczy. Tylko ręczne uruchomienie, bez odpytywania w tle.';

  @override
  String get pvKeyOn => 'Klucz API skonfigurowany (zapytania wprost do HIBP)';

  @override
  String get pvKeyOff =>
      'Brak klucza API HIBP — sprawdzanie wycieków niedostępne';

  @override
  String get pvKeyLabel => 'Klucz API HIBP';

  @override
  String get pvKeySave => 'Zapisz';

  @override
  String get pvKeyClear => 'Wyczyść';

  @override
  String get pvKeyHint =>
      'Klucz uzyskasz na haveibeenpwned.com/API/Key (subskrypcja od 3,95 USD/mies.); przechowywany tylko w bezpiecznym magazynie urządzenia, zapytania lecą wprost z urządzenia do HIBP.';

  @override
  String get pvNoKey =>
      'Brak klucza API HIBP — najpierw wpisz własny klucz powyżej (patrz instrukcja)';

  @override
  String get pvBreachMissingNoKey =>
      'Wynik pomija wymiar wycieków (brak klucza HIBP) — skonfiguruj i sprawdź, aby go uwzględnić.';

  @override
  String get pvNotChecked => 'Nie sprawdzono — dotknij wiersza';

  @override
  String pvBreachCount(Object n) {
    return 'Znaleziono w $n wyciekach danych';
  }

  @override
  String get pvAddEmailLabel => 'Dodaj e-mail';

  @override
  String get pvAdd => 'Dodaj';

  @override
  String get pvCheckAll => 'Sprawdź wszystkie adresy';

  @override
  String pvCheckFailed(Object msg) {
    return 'Sprawdzanie nie powiodło się: $msg';
  }

  @override
  String get pvQuizTitle => 'Samoocena';

  @override
  String get pvQAuthCount =>
      'Liczba aktywnych autoryzacji firm trzecich (aplikacje/serwisy/urządzenia)';

  @override
  String get pvQDeviceLevel => 'Nawyk sprawdzania uprawnień urządzenia';

  @override
  String get pvDevLevel0 => 'Nigdy';

  @override
  String get pvDevLevel1 => 'Czasami';

  @override
  String get pvDevLevel2 => 'Tylko przy problemach';

  @override
  String get pvDevLevel3 => 'Sprawdzam regularnie';

  @override
  String get pvQEmail2fa => 'Główny e-mail ma 2FA';

  @override
  String get pvQPasswordManager => 'Korzystam z menedżera haseł';

  @override
  String get pvQAutolock => 'Autoblokada włączona na urządzeniu';

  @override
  String get pvQBackupHabit => 'Regularne wykonywanie kopii';

  @override
  String get pvQPublicWifi =>
      'Ostrożność przy wrażliwych operacjach w publicznym Wi-Fi';

  @override
  String get pvQBonus => 'Kopia danych poza aplikacją (+5)';

  @override
  String get pvCompute => 'Oblicz wynik prywatności';

  @override
  String get pvGradeExcellent => 'Świetny';

  @override
  String get pvGradeGood => 'Dobry';

  @override
  String get pvGradePass => 'Zadowalający';

  @override
  String get pvGradeRisk => 'Zagrożony';

  @override
  String pvCompare(Object last, Object now) {
    return 'Wcześniej $last → teraz $now';
  }

  @override
  String pvMissing(Object dims) {
    return 'Nie mierzono: $dims (pozostałe wymiary znormalizowane)';
  }

  @override
  String get pvDimBreach => 'Wycieki';

  @override
  String get pvDimAuth => 'Autoryzacje';

  @override
  String get pvDimDevice => 'Urządzenie';

  @override
  String get pvDimBehavior => 'Zachowanie';

  @override
  String get pvRBreaches => 'E-mail widnieje w bazach wycieków';

  @override
  String get pvRHighRisk => 'Wycieki z platform wysokiego ryzyka';

  @override
  String get pvRAuth => 'Zbyt wiele aktywnych autoryzacji';

  @override
  String get pvRDevice => 'Niewystarczająca kontrola uprawnień';

  @override
  String get pvShareHint =>
      'Zrób zrzut ekranu i podziel się swoim wynikiem prywatności';

  @override
  String get importBill => 'Importuj rachunki (CSV Alipay/WeChat)';

  @override
  String get language => 'Język';

  @override
  String get layoutLockedItem => 'Wymagane';

  @override
  String get bellPreview => 'Posłuchaj';

  @override
  String get signOutTitle => 'Wyloguj';

  @override
  String get signOutConfirm =>
      ' Przy wylogowaniu najpierw sprawdzana jest synchronizacja z serwerem: jeśli zsynchronizowane — wszystkie lokalne dane są usuwane (kopia na serwerze zostaje); jeśli nie — możesz najpierw zablokować lub wylogować się, tracąc niezsynchronizowane dane.';

  @override
  String get signOutSyncChecking => 'Sprawdzanie synchronizacji z serwerem…';

  @override
  String get signOutWipeConfirm =>
      'Dane są zsynchronizowane z serwerem. Wylogowanie usunie WSZYSTKIE lokalne dane z tego urządzenia (kopia na serwerze zostanie). Aby użyć urządzenia ponownie, zaloguj się i zsynchronizuj. Wylogować?';

  @override
  String get signOutUnsyncedBody =>
      'Część danych nie jest zsynchronizowana (błąd synchronizacji lub niedoglane zdjęcia). Wylogowanie teraz trwale je utraci. Możesz najpierw zablokować i wylogować się po zakończeniu synchronizacji.';

  @override
  String get signOutNoServerBody =>
      'Serwer synchronizacji nieskonfigurowany; lokalne dane nie mają kopii w chmurze. Wylogowanie teraz trwale utraci WSZYSTKO. Możesz najpierw zablokować, skonfigurować synchronizację i wylogować później.';

  @override
  String get signOutLockBtn => 'Zablokuj (zachowaj dane)';

  @override
  String get signOutLockedToast =>
      'Zablokowano; dane zachowane. Wyloguj ponownie po udanej synchronizacji';

  @override
  String get signOutExitAnywayBtn =>
      'Wyloguj mimo to (utrata niezsynchronizowanych)';

  @override
  String get signOutLoseConfirm =>
      'Niezsynchronizowane dane przepadną bezpowrotnie. Wylogować mimo to?';

  @override
  String get gateRecoverWithCode =>
      'Odzyskaj kodem odzyskiwania (zapomniane hasło)';

  @override
  String get accRecoveryVerifyFailRetryTitle => 'Weryfikacja nieudana';

  @override
  String get accRecoveryVerifyFailRetry =>
      'Kod niezgodny — możliwy błąd przepisania. Pokazać ponownie do sprawdzenia?';

  @override
  String get accRecoveryVerifyReshow => 'Pokaż ponownie';

  @override
  String get screenshotAllowTitle => 'Zezwól na zrzuty ekranu';

  @override
  String get screenshotAllowSub =>
      'Domyślnie wyłączone: Android blokuje zrzuty/nagrywanie; iOS pokazuje maskę podczas nagrywania. Po włączeniu treść może zostać przechwycona (sejf i tak wymusza ochronę, gdy jawny tekst jest widoczny).';

  @override
  String get accSwitchUseRecovery => 'Zapomniałeś hasła? Odzyskaj kodem';

  @override
  String get accSwitchNeedUrlToken =>
      'Ścieżka odzyskiwania wymaga najpierw adresu serwera i tokenu konta';

  @override
  String get accSwitchRecovered =>
      'Odzyskano kodem; ustawiono nowe hasło główne';

  @override
  String get screenCaptureMask =>
      'Wykryto nagrywanie ekranu — treść ukryta do końca nagrywania';

  @override
  String get wipeLocalTitle => 'Reset fabryczny';

  @override
  String get wipeLocalDone => 'Przywrócono stan świeżej instalacji';

  @override
  String get wipeInProgress => 'Czyszczenie danych lokalnych, czekaj…';

  @override
  String wipeFailed(Object e) {
    return 'Czyszczenie nie powiodło się: $e\nSpróbuj ponownie (brak stanów częściowych)';
  }

  @override
  String wipeLocalFailed(Object err) {
    return 'Reset fabryczny nieudany: $err';
  }

  @override
  String get regPartialTitle => 'Konto utworzone, szyfrowanie niewłączone';

  @override
  String regPartialBody(Object err) {
    return 'Rejestracja niedokończona: $err\n\nKonto zostało utworzone (token zapisany), ale klucz szyfrowania nieaktywny. Dotknij „Ustaw hasło i włącz” w zarządzaniu kontem; do tego czasu QR migracji urządzenia niedostępny.';
  }

  @override
  String get cfgQrNeedE2ee =>
      'QR migracji niedostępny do włączenia szyfrowania — najpierw „Ustaw hasło i włącz”';

  @override
  String get layoutUseDefault => 'Domyślny układ';

  @override
  String get catTabExamKinds => 'Rodzaje badań';

  @override
  String get catTabMetricKinds => 'Rodzaje wskaźników';

  @override
  String get kindListAdd => 'Dodaj rodzaj';

  @override
  String get kindRemoveTitle => 'Usuń rodzaj';

  @override
  String get kindDeleteAction => 'Usuń';

  @override
  String get kindRemoveConfirm =>
      'Usunięte rodzaje znikną z list rozwijanych; historia zachowa dawne wartości. Usunąć?';

  @override
  String get kindListHint =>
      'Słownik rodzajów (synchronizowany): dodane rodzaje pojawiają się w listach formularzy.';

  @override
  String kindIdSubtitle(Object id) {
    return 'id $id (zmiany nazw nie dotykają zapisanych rekordów)';
  }

  @override
  String get kindNewNameLabel => 'Nowa nazwa';

  @override
  String get catTabLocations => 'Miejsca';

  @override
  String get locAddRoom => 'Nowy pokój';

  @override
  String get locAddSpot => 'Dodaj sugestię miejsca';

  @override
  String locAddSpotOf(Object room) {
    return 'Dodaj miejsce w „$room”';
  }

  @override
  String get locRemoveRoom => 'Usuń pokój';

  @override
  String locRemoveRoomConfirm(Object room) {
    return 'Usunięcie pokoju „$room” usunie też jego miejsca przechowywania (wartości zapisanych rzeczy bez zmian). Usunąć?';
  }

  @override
  String get locRemoveSpot => 'Usuń sugestię miejsca';

  @override
  String locRemoveSpotConfirm(Object spot) {
    return 'Usunąć miejsce „$spot”? (wartości zapisanych rzeczy bez zmian)';
  }

  @override
  String get locDictHint =>
      'Słownik miejsc (sugestie dwupoziomowe): tylko dla formularzy; usunięcie nie dotyka zapisanych rzeczy.';

  @override
  String get appLockedHint =>
      'Zablokowane — wpisz hasło główne, aby odblokować dane';

  @override
  String get appUnlock => 'Odblokuj';

  @override
  String get newCategoryInline => 'Nowa kategoria';

  @override
  String get themeTitle => 'Motyw';

  @override
  String get themeAuto => 'Zgodnie z systemem';

  @override
  String get themeClassic => 'Klasyczny ciemny';

  @override
  String get themeLight => 'Jasny';

  @override
  String get themeInk => 'Atrament';

  @override
  String get themeCeladon => 'Celadon';

  @override
  String get bellSwitchTitle => 'Dzwonek przypomnień';

  @override
  String get bellSwitchSubtitle =>
      'Dzwoni o czasie przypomnienia; dotknięcie powiadomienia lub otwarcie aplikacji zatrzymuje (strumień dźwięku systemowego alarmu)';

  @override
  String get followSystem => 'Zgodnie z systemem';

  @override
  String get notTranslated => 'Jeszcze nieprzetłumaczone';

  @override
  String get sectionAccounts => 'Konta';

  @override
  String get accountNew => 'Nowe konto';

  @override
  String get accountEdit => 'Edytuj konto';

  @override
  String get accountName => 'Nazwa konta';

  @override
  String get kindSavings => 'Oszczędności';

  @override
  String get kindCredit => 'Karta kredytowa';

  @override
  String get kindVirtualWallet => 'Portfel wirtualny';

  @override
  String get accountCurrency => 'Waluta';

  @override
  String get accountInstitution => 'Instytucja (opcjonalnie)';

  @override
  String get initialBalance => 'Saldo początkowe (CNY, może być ujemne)';

  @override
  String get targetBalance => 'Saldo docelowe (różnica zapisana jako korekta)';

  @override
  String get accBalanceInvalid =>
      'Nieprawidłowe saldo (ujemne dozwolone, do 2 miejsc)';

  @override
  String get accountDeleteTitle => 'Usuń konto';

  @override
  String accountDeleteConfirm(Object name) {
    return 'Usunąć „$name”?\nTransakcje zostaną (pole konta wyczyszczone); wpis salda początkowego też usunięty.';
  }

  @override
  String get toastAccountNameRequired => 'Nazwa konta jest wymagana';

  @override
  String get setInitialBalance => 'Saldo początkowe';

  @override
  String get accountPicker => 'Konto';

  @override
  String get uncategorizedFunds => 'Bez kategorii';

  @override
  String get transferTab => 'Przelew';

  @override
  String transferFromAmount(Object symbol) {
    return 'Kwota ($symbol) *';
  }

  @override
  String get initialBalanceRow => 'Saldo początkowe';

  @override
  String get balanceAdjustRow => 'Korekta salda';

  @override
  String balanceInline(Object amount) {
    return 'Saldo $amount';
  }

  @override
  String transferToLine(Object name) {
    return 'Przelew do: $name';
  }

  @override
  String get rateInvalid => 'Nieprawidłowy kurs (musi być dodatni)';

  @override
  String transferRateLabel(Object from, Object to) {
    return 'Kurs (1 $from = $to)';
  }

  @override
  String get transferRateHint =>
      'Wypełniany kursem dnia, jeśli dostępny; do edycji';

  @override
  String transferReceiveEstimate(Object symbol, Object amount) {
    return 'Otrzymasz ≈ $symbol$amount';
  }

  @override
  String get transferFrom => 'Z konta';

  @override
  String get transferTo => 'Na konto';

  @override
  String get transferSameAccount =>
      'Konto źródłowe i docelowe nie mogą być takie same';

  @override
  String transferDone(Object filename) {
    return 'Utworzono pakiet zaszyfrowany: $filename';
  }

  @override
  String get emptyMonth => 'Brak wpisów w tym miesiącu. Dotknij +, aby dodać';

  @override
  String get amountInvalid => 'Nieprawidłowa kwota (maks. 2 miejsca)';

  @override
  String get pickCategoryFirst => 'Najpierw wybierz kategorię';

  @override
  String get amountLabel => 'Kwota (CNY)';

  @override
  String get noteOptional => 'Notatka (opcjonalnie)';

  @override
  String get today => 'Dziś';

  @override
  String get save => 'Zapisz';

  @override
  String yearLabel(Object year) {
    return '$year';
  }

  @override
  String get balance => 'Saldo';

  @override
  String get ledgerSummaryIncome => 'Przychody';

  @override
  String get ledgerSummaryExpense => 'Wydatki';

  @override
  String ledgerHeroSub(Object month, Object book, Object count) {
    return '$month · $book · książek: $count';
  }

  @override
  String get ledgerDomainSettings => 'Ustawienia księgi';

  @override
  String get ledgerBookAll => 'Wszystkie';

  @override
  String get ledgerDomainBooks => 'Książki · konta · kategorie';

  @override
  String get ledgerDomainBooksSub =>
      'Zarządzaj książkami, kontami i kategoriami';

  @override
  String itemsSegVault(Object n) {
    return 'Sejf $n';
  }

  @override
  String get itemsDomainSettings => 'Ustawienia rzeczy';

  @override
  String get itemsDomainCats => 'Kategorie i miejsca';

  @override
  String get itemsDomainCatsSub =>
      'Zarządzaj kategoriami rzeczy i słownikiem miejsc';

  @override
  String get todayHeroTitle => 'Dziś';

  @override
  String todayHeroSub(Object date, Object n, Object m) {
    return '$date · zadań: $n · do nadzorowania: $m';
  }

  @override
  String todayDigestExpense(Object amount) {
    return 'Wydane w tym miesiącu: $amount';
  }

  @override
  String todayTodoSummary(num n, num m) {
    return 'Dziś zadań: $n (zaległe $m)';
  }

  @override
  String get todayViewAll => 'Zobacz wszystko (Harmonogram)';

  @override
  String todayDigestRemind(Object n) {
    return 'Przypomnień o rzeczach: $n';
  }

  @override
  String get segChecklist => 'Listy';

  @override
  String get segForget => 'Notatki';

  @override
  String get paletteSearchBtn => 'Szukaj';

  @override
  String get paletteRecordGroup => 'Dane';

  @override
  String get paletteRecordSub => 'wpis';

  @override
  String get setGroupAccountData => 'Konto i dane';

  @override
  String get setGroupMe => 'Konto';

  @override
  String get setGroupMyData => 'Dane';

  @override
  String get accDangerZone => 'Strefa niebezpieczna';

  @override
  String get autoLockTitle => 'Autoblokada';

  @override
  String get autoLockEnable => 'Autoblokada';

  @override
  String get autoLockOnPause => 'Blokuj przy opuszczaniu aplikacji';

  @override
  String get autoLockOnSystemLock => 'Blokuj przy blokadzie ekranu';

  @override
  String get autoLockIdleLabel =>
      'Blokuj przy bezczynności (aplikacja otwarta, nieużywana)';

  @override
  String get autoLockIdleNever => 'Nigdy';

  @override
  String autoLockIdleMinutes(String n) {
    return '$n min';
  }

  @override
  String get autoLockIdleCustom => 'Własne';

  @override
  String get autoLockIdleMinUnit => 'min';

  @override
  String get bioUnlockTitle => 'Szybkie odblokowanie biometryczne';

  @override
  String get bioUnlockSub =>
      'Odcisk/twarz zamiast hasła głównego (przechowywany tylko klucz odblokowania, nie hasło)';

  @override
  String get bioUnlockNoLockHint =>
      'Brak automatycznej blokady (nigdy nie blokuje), szybkie odblokowanie nie jest potrzebne';

  @override
  String get bioUnlockEnableTitle => 'Włącz odblokowanie biometryczne';

  @override
  String get categoryPickerTitle => 'Wybierz kategorię';

  @override
  String get memberPicker => 'Członek';

  @override
  String get memberPickerNone => 'Nie określono';

  @override
  String get memberNameLabel => 'Nazwa członka';

  @override
  String get bioUnlockEnableBody =>
      'Aby włączyć, wpisz hasło główne do weryfikacji — w bezpiecznym magazynie zapisany zostanie tylko klucz odblokowania (nie samo hasło), używany po pomyślnej biometrii.';

  @override
  String get seedResetTitle => 'Przebuduj dane predefiniowane';

  @override
  String get seedResetSub =>
      'Przebuduj predefiniowane książki/kategorie/członków w bieżącym języku (własne dane nietknięte)';

  @override
  String get seedResetConfirm =>
      'Predefiniowane dane zostaną zresetowane do nazw w bieżącym języku (zmienione nazwy i własne dane zostają). Kontynuować?';

  @override
  String seedResetDone(Object n) {
    return 'Przebudowano $n wierszy predefiniowanych';
  }

  @override
  String get bioUnlockAuthReason =>
      'Potwierdź biometrię, aby włączyć szybkie odblokowanie';

  @override
  String get bioUnlockOn => 'Odblokowanie biometryczne włączone';

  @override
  String get bioUnlockBtn => 'Odblokuj biometrią';

  @override
  String get bioUnlockNotAvail => 'Biometria niedostępna na tym urządzeniu';

  @override
  String get itemsSegVaultPlain => 'Sejf';

  @override
  String get setGroupSafety => 'Bezpieczeństwo';

  @override
  String get setGroupLook => 'Personalizacja';

  @override
  String get setGroupAbout => 'Centrum pomocy';

  @override
  String get setGroupSecurity => 'Bezpieczeństwo i zachowanie';

  @override
  String get setGroupSmart => 'Inteligentne';

  @override
  String get setGroupSub => 'Subskrypcje';

  @override
  String get setFabPos => 'Pozycja przycisku dodawania';

  @override
  String get setFabLeft => 'Lewy dolny';

  @override
  String get setFabLeftHint =>
      'Przenieś przycisk „Dodaj” do lewego dolnego rogu (dla leworęcznych)';

  @override
  String get privacySectionName => 'Prywatność';

  @override
  String get healthDomainCats => 'Rodzaje zdrowotne';

  @override
  String get itemStatusInPlace => 'Na miejscu';

  @override
  String get itemStatusField => 'Status';

  @override
  String get itemStatusLentOut => 'Pożyczone';

  @override
  String get itemStatusTransferred => 'Przekazane';

  @override
  String get itemStatusConfiscated => 'Zajęte';

  @override
  String get itemStatusLost => 'Zgubione';

  @override
  String get itemStatusDiscarded => 'Zlikwidowane';

  @override
  String get itemStatusConsumed => 'Skonsumowane';

  @override
  String get itemStatusSold => 'Sprzedane';

  @override
  String get itemEventLend => 'Pożycz';

  @override
  String get itemEventReturn => 'Zwróć';

  @override
  String get itemEventTransfer => 'Przekaż';

  @override
  String get itemEventConfiscate => 'Zajęcie';

  @override
  String get itemEventLose => 'Zguba';

  @override
  String get itemEventDiscard => 'Likwidacja';

  @override
  String get itemEventConsume => 'Zużycie';

  @override
  String get itemEventSell => 'Sprzedaż';

  @override
  String get itemEventNote => 'Notatka';

  @override
  String get reminderWarranty => 'Gwarancja';

  @override
  String get reminderValid => 'Ważność';

  @override
  String get reminderReturnDue => 'Zwrot';

  @override
  String get reminderTrial => 'Koniec okresu próbnego';

  @override
  String get reminderPremium => 'Auto-odnowienie';

  @override
  String get reminderGrace => 'Wygasł — potwierdź płatność';

  @override
  String get reminderClaim => 'Termin zgłoszenia szkody';

  @override
  String get warrantyFilterLabel => 'Gwarancja';

  @override
  String get warrantyAll => 'Wszystkie rzeczy';

  @override
  String get warrantyIn => 'Na gwarancji';

  @override
  String get warrantyExpiring => 'Wkrótce wygasa';

  @override
  String get warrantyExpired => 'Wygasła';

  @override
  String warrantyLeft(Object n) {
    return 'Pozostało $n dni';
  }

  @override
  String warrantyExpiredAgo(Object n) {
    return 'Wygasła $n dni temu';
  }

  @override
  String get subTitle => 'Subskrypcje';

  @override
  String get subMonthlyTotal => 'Suma miesięczna';

  @override
  String get subYearlyTotal => 'Suma roczna';

  @override
  String get subCycleMonthly => 'Co miesiąc';

  @override
  String get subCycleQuarterly => 'Co kwartał';

  @override
  String get subCycleYearly => 'Co rok';

  @override
  String subLastCharge(Object date) {
    return 'Ostatnie $date';
  }

  @override
  String subNextExpected(Object date) {
    return 'Następne ~$date';
  }

  @override
  String subChargeCount(Object n) {
    return 'płatności: $n';
  }

  @override
  String get subEmpty => 'Nie wykryto płatności cyklicznych';

  @override
  String get subEmptyHint =>
      'Wykrywane, gdy ta sama notatka + kwota pojawi się co najmniej 2× w stabilnych odstępach. Wpisuj w notatce usługodawcę (np. „wideo”), dla lepszej skuteczności.';

  @override
  String get subToItem => 'Utwórz jako rzecz';

  @override
  String get subIgnore => 'Ignoruj';

  @override
  String get subCreated =>
      'Utworzono rzecz-subskrypcję (przypomnienia odnowienia aktywne)';

  @override
  String get subEntryTooltip => 'Subskrypcje';

  @override
  String get kindPhysical => 'Fizyczna';

  @override
  String get kindVirtual => 'Wirtualna';

  @override
  String get itemsTitle => 'Rzeczy';

  @override
  String get filterAll => 'Wszystkie';

  @override
  String get showTerminal => 'Pokaż przekazane (przekazane/likwidowane itd.)';

  @override
  String get hideTerminal => 'Ukryj przekazane';

  @override
  String get itemsEmpty => 'Brak rzeczy. Dotknij +, aby dodać';

  @override
  String get filterCategory => 'Kategoria';

  @override
  String get filterAllCategories => 'Wszystkie kategorie';

  @override
  String get filterStatus => 'Status';

  @override
  String get filterAllStatuses => 'Wszystkie statusy';

  @override
  String get menuReturn => 'Zwrot';

  @override
  String get menuGiveAway => 'Oddaj (podaruj)';

  @override
  String get menuReportLost => 'Zgłoś zgubę';

  @override
  String get menuDiscard => 'Likwiduj';

  @override
  String get menuRestore => 'Przywróć do listy';

  @override
  String get menuAddNote => 'Dodaj notatkę';

  @override
  String get menuHistory => 'Historia zdarzeń';

  @override
  String restoreConfirm(Object name, Object status) {
    return '„$name” jest obecnie $status. Przywrócić na główną listę? Oryginalna historia zostanie, doda się notatkę przywrócenia.';
  }

  @override
  String get restoreDone => 'Przywrócono';

  @override
  String daysOverdue(Object n) {
    return 'Zaległo $n dni';
  }

  @override
  String get dueToday => 'Na dziś';

  @override
  String daysLeft(Object n) {
    return 'Pozostało $n dni';
  }

  @override
  String get itemNew => 'Nowa rzecz';

  @override
  String get itemEdit => 'Edytuj rzecz';

  @override
  String get kindHint =>
      'Nowe rodzaje twórz najpierw w Zarządzaj → Kategorie rzeczy';

  @override
  String get fieldName => 'Nazwa';

  @override
  String get fieldCategory => 'Kategoria';

  @override
  String get fieldQuantity => 'Ilość';

  @override
  String get fieldPrice => 'Cena (CNY)';

  @override
  String get fieldReturnDays => 'Próba (dni)';

  @override
  String get fieldAcquiredDate => 'Data nabycia';

  @override
  String get fieldLocationRoom => 'Miejsce · Gdzie';

  @override
  String get fieldLocationSpot => 'Miejsce · Dokładnie';

  @override
  String get suggestionsHint => 'Dotknij, by wstawić · przytrzymaj, by usunąć';

  @override
  String get noMatchHint =>
      'Brak pasującej sugestii. Wpisz dowolnie (zapamiętane przy zapisie)';

  @override
  String removeRoomConfirm(Object name) {
    return 'Usunąć sugestię „$name”?';
  }

  @override
  String get removeRoomImpact =>
      'Powiązane sugestie też zostaną usunięte. Dotyczy tylko sugestii, nie zapisanych rzeczy.';

  @override
  String removeSpotConfirm(Object name) {
    return 'Usunąć sugestię „$name”?';
  }

  @override
  String removeSpotImpact(Object room) {
    return 'Dotyczy tylko sugestii wewnątrz „$room”, nie zapisanych rzeczy.';
  }

  @override
  String get pickRoomFirst =>
      'Najpierw wybierz z lewej „Gdzie”; „Dokładnie” dostosuje się';

  @override
  String get fieldWarranty => 'Gwarancja do';

  @override
  String get photoSectionTitle => 'Zdjęcia';

  @override
  String get photoAdd => 'Dodaj';

  @override
  String get photoMissing => 'Zdjęcia brak na urządzeniu';

  @override
  String get photoMissingHint =>
      'Zdjęcia synchronizują się z E2EE; to jeszcze nie dotarło — zsynchronizuj na urządzeniu, które je dodało, i spróbuj ponownie';

  @override
  String get photoPreviewTitle => 'Zdjęcie';

  @override
  String get photoDelete => 'Usuń zdjęcie';

  @override
  String get photoDeleteTitle => 'Usuń zdjęcie';

  @override
  String get photoDeleteConfirm =>
      'Usunąć to zdjęcie? Miniatura wpisu również zniknie.';

  @override
  String get photoFileMissing =>
      'Zdjęcia nie ma na urządzeniu ani w szyfrowanym kanale chmury (pobieranie próbowane; zsynchronizuj urządzenie źródłowe i ponów)';

  @override
  String get fieldIssuer => 'Wystawca';

  @override
  String get fieldValidUntil => 'Ważne do';

  @override
  String get unlimited => 'Bez terminu';

  @override
  String get unlimitedLabel => 'Bez wygaśnięcia (długoterminowe)';

  @override
  String get unset => 'Nieustawione';

  @override
  String get fieldWebsite => 'Witryna';

  @override
  String get websiteHint => 'np. www.iqiyi.com';

  @override
  String get fieldAccountRef => 'Powiązane konto';

  @override
  String get accountRefHint =>
      'Login/telefon/e-mail (nie przechowuj haseł; używaj menedżera)';

  @override
  String get fieldBalance => 'Wartość/saldo (CNY)';

  @override
  String get autoRenew => 'Auto-odnawianie';

  @override
  String get toastNameRequired => 'Nazwa jest wymagana';

  @override
  String get toastCategoryRequired => 'Wybierz kategorię';

  @override
  String get toastPriceInvalid => 'Nieprawidłowa cena (maks. 2 miejsca)';

  @override
  String get toastBalanceInvalid => 'Nieprawidłowe saldo';

  @override
  String get btnUpdate => 'Aktualizuj';

  @override
  String get deleteItem => 'Usuń';

  @override
  String get deleteItemTitle => 'Usuń rzecz';

  @override
  String deleteItemConfirm(Object name) {
    return 'Usunąć „$name”?\nZniknie z listy (historia zdarzeń zostanie w bazie).';
  }

  @override
  String recordEventTitle(Object name) {
    return '$name · Zarejestruj zdarzenie';
  }

  @override
  String get eventTypeLabel => 'Rodzaj zdarzenia';

  @override
  String get eventOther => 'Inne (własne)';

  @override
  String get customTypeLabel => 'Własny typ';

  @override
  String get customTypeHint => 'np. Naprawa / Pranie';

  @override
  String get eventDateLabel => 'Data zdarzenia';

  @override
  String get counterpartyLabel => 'Osoba';

  @override
  String get counterpartyRequired => 'Osoba';

  @override
  String get counterpartyHint => 'komu / od kogo / kto zajął';

  @override
  String get expectedReturnLabel => 'Oczekiwany zwrot';

  @override
  String get toastTypeRequired => 'Wybierz lub wpisz rodzaj zdarzenia';

  @override
  String get toastCounterpartyRequired =>
      'Podaj osobę (komu/od kogo/kto zajął)';

  @override
  String get toastReturnDateRequired => 'Wybierz datę zwrotu';

  @override
  String get btnRecord => 'Zapisz';

  @override
  String get noteLabel => 'Notatka';

  @override
  String get itemCategoriesTitle => 'Kategorie rzeczy';

  @override
  String get newKind => 'Nowy rodzaj';

  @override
  String categoryWithCount(Object name, Object n) {
    return '$name ($n)';
  }

  @override
  String newTopCategoryKind(Object kind) {
    return 'Nowa kategoria nadrzędna ($kind)';
  }

  @override
  String get newKindTitle => 'Nazwa rodzaju';

  @override
  String get disableKeepHistoryItems => 'Wyłącz (rzeczy zachowane)';

  @override
  String get defaultCategoryName => 'Inne';

  @override
  String eventsHistoryTitle(Object name) {
    return 'Historia zdarzeń · $name';
  }

  @override
  String get noEvents => 'Brak zdarzeń';

  @override
  String loadFailed(Object e) {
    return 'Nie udało się wczytać: $e';
  }

  @override
  String expectedReturnOn(Object date) {
    return 'Zwrócić do $date';
  }

  @override
  String get cfgShowQr => 'QR migracji urządzenia';

  @override
  String get cfgQrNeedSaved => 'Najpierw wypełnij adres serwera i token';

  @override
  String get cfgQrHint =>
      'Zeskanuj kod (lub wpisz 8-cyfrowy kod parowania poniżej), a potem wpisz hasło główne na nowym urządzeniu. Kod jednorazowy, ważny 10 minut.';

  @override
  String get cfgQrInvalid => 'Nieprawidłowy kod konfiguracji';

  @override
  String cfgQrExpiry(Object t) {
    return 'Ważny do $t (jednorazowo; po wygaśnięciu wygeneruj ponownie)';
  }

  @override
  String get cfgQrLegacyHint =>
      'Zaimportowano stary kod konfiguracji (zawierał dane logowania). Do migracji preferuj nowy kod parowania — urządzenia pozostaną osobno rozpoznawalne.';

  @override
  String get cfgQrImported => 'Wypełniono — sprawdź i dotknij „Zapisz”';

  @override
  String get cfgQrScanHint =>
      'Wyceluj w QR konfiguracji pokazany na drugim urządzeniu';

  @override
  String scanCameraFailed(Object detail) {
    return 'Nie udało się uruchomić aparatu: $detail';
  }

  @override
  String get syncSaved => 'Zapisano';

  @override
  String get syncUnsaved => 'Niezapisane';

  @override
  String get syncNow => 'Synchronizuj teraz';

  @override
  String get syncNever => 'Nigdy nie synchronizowano';

  @override
  String get syncSyncing => 'Synchronizowanie…';

  @override
  String get syncNotConfigured => 'Serwer nieskonfigurowany';

  @override
  String syncOk(Object pushed, Object pulled) {
    return 'OK: wysłano $pushed / pobrano $pulled';
  }

  @override
  String syncFailed(Object error) {
    return 'Nie powiodło się: $error';
  }

  @override
  String get importTitle => 'Importuj rachunki';

  @override
  String get csvFileLabel => 'Rachunki CSV';

  @override
  String get pickCsv => 'Wybierz plik CSV rachunków';

  @override
  String get repick => 'Wybierz plik ponownie';

  @override
  String get importHint =>
      'Obsługuje CSV z Alipay / WeChat / Qianji / SuiShouJi / JD Finance (GBK i UTF-8).\nZwroty, oczekujące, przelewy i wiersze wyłączone są pomijane; ponowny import tego samego pliku da 0 nowych.';

  @override
  String get importUnrecognized =>
      'Nie rozpoznano formatu: brak nagłówków obsługiwanych źródeł.\nObsługiwane: Alipay / WeChat / Qianji / SuiShouJi / JD Finance.\nUpewnij się, że eksport to oryginalny CSV (nie zapisany ponownie w Excelu).';

  @override
  String readFileFailed(Object e) {
    return 'Nie udało się odczytać pliku: $e';
  }

  @override
  String get noBook => 'Brak dostępnych książek. Najpierw utwórz w Zarządzaj';

  @override
  String missingCategory(Object n) {
    return '$n wierszy bez kategorii (automatyczne mapowanie nie trafiło). Wybierz po kolei lub inną kategorię.';
  }

  @override
  String get confirmImport => 'Importuj';

  @override
  String importDone(Object added, Object dup, Object invalid) {
    return 'Gotowe: dodano $added, pominięto duplikaty $dup, pominięto błędne $invalid';
  }

  @override
  String summarySource(Object src) {
    return 'Źródło: $src';
  }

  @override
  String summaryImportable(Object n) {
    return '$n do zaimportowania';
  }

  @override
  String summaryDup(Object n) {
    return 'duplikatów: $n';
  }

  @override
  String summaryNoMap(Object n) {
    return '$n bez kategorii';
  }

  @override
  String summarySkipped(Object n) {
    return '$n automatycznie pominięte (zwroty/oczekujące/wyłączone itd.)';
  }

  @override
  String get noCategoryLabel => 'Bez kategorii';

  @override
  String skipPrefix(Object reason) {
    return 'Pominięto: $reason';
  }

  @override
  String get dupRow => 'Duplikat (ten sam odcisk już istnieje)';

  @override
  String get suspectedDup =>
      'Prawdopodobny duplikat: ten sam czas i kwota co istniejący wpis (inna notatka) — jeśli to to samo, anuluj import';

  @override
  String get txnDetailTitle => 'Szczegóły transakcji';

  @override
  String get detailKind => 'Rodzaj';

  @override
  String get detailCategory => 'Kategoria';

  @override
  String get detailAmount => 'Kwota';

  @override
  String get detailAccount => 'Konto';

  @override
  String get detailBalanceAfter => 'Saldo po';

  @override
  String get detailTransferTo => 'Na konto';

  @override
  String get detailReceived => 'Otrzymano';

  @override
  String get detailRate => 'Kurs';

  @override
  String rateOneTo(Object from, Object rate, Object to) {
    return '1 $from = $rate $to';
  }

  @override
  String get detailCurrency => 'Waluta';

  @override
  String get detailNote => 'Notatka';

  @override
  String get detailTags => 'Etykiety';

  @override
  String get detailOccurredAt => 'Data operacji';

  @override
  String get detailCreatedAt => 'Zapisano';

  @override
  String get detailUuid => 'ID';

  @override
  String get noNote => 'Bez notatki';

  @override
  String get kindTransferRow => 'Przelew';

  @override
  String get detailDelete => 'Usuń tę transakcję';

  @override
  String get currentBalanceLabel => 'Bieżące saldo';

  @override
  String get accountTxns => 'Transakcje';

  @override
  String get accountTxnsEmpty => 'Brak transakcji';

  @override
  String fromAccountLine(Object name) {
    return 'Z konta $name';
  }

  @override
  String get trashTitle => 'Kosz';

  @override
  String get trashScopeLedger => 'Kosz księgi';

  @override
  String get trashScopeItems => 'Kosz rzeczy';

  @override
  String get trashScopeHealth => 'Kosz zdrowia';

  @override
  String get trashScopeToday => 'Kosz harmonogramu';

  @override
  String get trashEmpty => 'Kosz jest pusty';

  @override
  String get addFirstTxn => 'Pierwszy wpis';

  @override
  String trashCount(Object n) {
    return 'usuniętych wpisów: $n';
  }

  @override
  String get trashSub =>
      'Usunięte wpisy leżą tu i można je przywrócić w każdej chwili';

  @override
  String get restore => 'Przywróć';

  @override
  String get movedToTrash => 'Przeniesiono do kosza';

  @override
  String selectionCount(num n) {
    return 'wybrano: $n';
  }

  @override
  String get selectionAll => 'Zaznacz wszystkie';

  @override
  String deletedAtLine(Object time) {
    return 'Usunięto: $time';
  }

  @override
  String get trashTabDeleted => 'Usunięte';

  @override
  String get trashTabConflicts => 'Historia konfliktów';

  @override
  String get conflictEmpty => 'Brak migawek konfliktów';

  @override
  String get conflictSub =>
      'Wersje nadpisane przez konflikty synchronizacji są trzymane 30 dni i można je przywrócić';

  @override
  String conflictLine(Object loser, Object winner) {
    return 'Wersja $loser · nadpisana $winner';
  }

  @override
  String get healthEmpty => 'Brak zapisów wizyt';

  @override
  String get healthAdd => 'Dodaj wizytę';

  @override
  String get healthEdit => 'Edytuj wizytę';

  @override
  String healthDatePick(Object date) {
    return 'Data wizyty $date';
  }

  @override
  String get healthOrg => 'Placówka';

  @override
  String get healthDepartment => 'Oddział';

  @override
  String get healthDoctor => 'Lekarz';

  @override
  String get healthChiefComplaint => 'Skarga główna';

  @override
  String get healthDiagnosis => 'Diagnoza (wg lekarza, ręcznie)';

  @override
  String get healthTreatment => 'Leczenie/recepty';

  @override
  String get healthFollowupPick => 'Data wizyty kontrolnej (opcjonalnie)';

  @override
  String healthFollowupOn(Object date) {
    return 'Kontrola $date';
  }

  @override
  String get healthFollowupClear => 'Usuń datę kontroli';

  @override
  String get healthNote => 'Notatka';

  @override
  String get healthVisitFallback => 'Wizyta';

  @override
  String get healthFollowupGen => 'Utwórz wpis kontroli';

  @override
  String get healthFollowupDone => 'Utworzono wpis kontroli';

  @override
  String healthFollowupSchTitle(Object where) {
    return 'Kontrola: $where';
  }

  @override
  String healthYearLabel(Object y) {
    return '$y';
  }

  @override
  String get healthConsentTitle => 'Włącz kartę zdrowia';

  @override
  String get healthConsentAgree => 'Zgadzam się, włącz';

  @override
  String get healthConsentLater => 'Nie teraz';

  @override
  String get healthConsentP1 =>
      'Co jest zapisywane: wizyty, plany leków i wskaźniki — wszystko wprowadzasz ręcznie.';

  @override
  String get healthConsentP2 =>
      'Gdzie jest przechowywane: tylko na urządzeniu (lokalnie szyfrowane); synchronizacja chmurowa danych zdrowotnych zawsze wymaga E2EE.';

  @override
  String get healthConsentP3 =>
      'Przechowywanie: w pełni pod Twoją kontrolą — usuwaj pojedyncze wpisy lub wymaż wszystkie dane zdrowotne w dowolnym momencie.';

  @override
  String get healthConsentP4 =>
      'Abscondix nie świadczy porad medycznych, diagnoz ani leczenia — funkcja służy wyłącznie do zapisów i przypomnień.';

  @override
  String get healthTabVisits => 'Wizyty';

  @override
  String get healthTabMetrics => 'Wskaźniki';

  @override
  String get metricEmpty => 'Brak wskaźników — dodaj, by filtrować po typie';

  @override
  String get metricAdd => 'Dodaj wskaźnik';

  @override
  String get metricTrendTitle => 'Przegląd trendów';

  @override
  String get metricEdit => 'Edytuj wskaźnik';

  @override
  String metricDatePick(Object date) {
    return 'Zmierzono $date';
  }

  @override
  String get metricTypeLabel => 'Rodzaj wskaźnika';

  @override
  String get metricTypeBp => 'Ciśnienie';

  @override
  String get metricTypeGlucose => 'Glukoza';

  @override
  String get metricTypeWeight => 'Waga';

  @override
  String get metricTypeHeight => 'Wzrost';

  @override
  String get metricTypeHr => 'Tętno';

  @override
  String get metricTypeTemp => 'Temperatura';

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
  String get metricValueLabel => 'Wartość';

  @override
  String get metricValueRequired => 'Wartość jest wymagana';

  @override
  String get metricValueHint => 'np. 120/80 lub 65,5';

  @override
  String get metricAll => 'Wszystkie';

  @override
  String get metricLatest => 'Najnowsze';

  @override
  String get metricEarliest => 'Najstarsze';

  @override
  String get metricCount => 'Liczba';

  @override
  String metricCountN(Object n) {
    return 'wpisów: $n';
  }

  @override
  String syncWarnBadCipherSkip(Object n) {
    return 'Pominięto $n wierszy zaszyfrowanych starym kluczem (dane sprzed zmiany klucza na serwerze; nieczytelne bieżącym kluczem, zignorowane)';
  }

  @override
  String get syncWarnGatedStalePush =>
      'Wysyłka nowych tras (harmonogram/sejf/zdrowie) nie powiodła się — sam się naprawi po aktualizacji serwera, bez działań';

  @override
  String get syncWarnGatedStalePull =>
      'Pobieranie nowych tras (harmonogram/sejf/zdrowie) nie powiodło się — sam się naprawi po aktualizacji serwera';

  @override
  String syncWarnPhotoBlobFailed(Object detail) {
    return 'Kanał zdjęć nie powiódł się: $detail';
  }

  @override
  String syncWarnPhotoBlobDropped(Object n) {
    return 'Kanał zdjęć odrzucił $n bloków z niezgodnym hashem';
  }

  @override
  String get healthTabMeds => 'Leki';

  @override
  String get medEmpty => 'Brak planów leków';

  @override
  String get medAdd => 'Dodaj lek';

  @override
  String get medEdit => 'Edytuj lek';

  @override
  String get medName => 'Nazwa';

  @override
  String get medDosage => 'Dawka (np. 1 tabletka 250 mg)';

  @override
  String get medTimes => 'Godziny dzienne';

  @override
  String get medAddTime => 'Dodaj godzinę';

  @override
  String medStartPick(Object date) {
    return 'Początek $date';
  }

  @override
  String get medEndPick => 'Data końca (pusto = w trakcie)';

  @override
  String medEndsOn(Object date) {
    return 'do $date';
  }

  @override
  String get medEndClear => 'Usuń datę końca';

  @override
  String get medOngoing => 'W trakcie';

  @override
  String get medRemind => 'Przypominaj o porach';

  @override
  String get medRemindOn => 'Przypomnienia włączone';

  @override
  String get healthTabExams => 'Badania';

  @override
  String get examEmpty => 'Brak zapisów badań';

  @override
  String get examAdd => 'Dodaj badanie';

  @override
  String get examEdit => 'Edytuj badanie';

  @override
  String examDatePick(Object date) {
    return 'Data badania $date';
  }

  @override
  String get examKind => 'Rodzaj badania';

  @override
  String get examKindExam => 'Badanie kontrolne';

  @override
  String get examKindBlood => 'Badanie krwi';

  @override
  String get examKindImaging => 'Obrazowanie';

  @override
  String get examKindOther => 'Inne';

  @override
  String get examOrg => 'Placówka';

  @override
  String get examItems =>
      'Pozycje i wyniki (po jednym w wierszu, np.: morfologia w normie)';

  @override
  String get examConclusion => 'Wnioski';

  @override
  String examPhotoN(Object n) {
    return 'zdjęć: $n';
  }

  @override
  String exportRowsN(Object n) {
    return 'wierszy: $n';
  }

  @override
  String get photoImageFilter => 'Obrazy';

  @override
  String get photoSourceTakeCamera => 'Zrób zdjęcie';

  @override
  String get photoSourceFromGallery => 'Wybierz z galerii';

  @override
  String get photoSourceTitle => 'Dodaj zdjęcie';

  @override
  String get kitTitle => 'Pakiet awaryjny';

  @override
  String get kitIntro =>
      'Zapakuj z góry ważne dane dla zaufanego kontaktu — na wypadek, gdyby nieszczęście odcięło ci dostęp do konta. Prośba uruchamia okres oczekiwania; w każdej chwili możesz zawetować, a normalne używanie odkłada wydanie. Pakiety są szyfrowane E2EE — serwer ich nie odczyta.';

  @override
  String get kitWaitDays => 'Okres oczekiwania';

  @override
  String get kitWaitDaysCustom => 'Własna liczba dni';

  @override
  String kitWaitDaysInvalid(Object min, Object max) {
    return 'Własny okres musi wynosić $min-$max dni';
  }

  @override
  String kitMaterialBody(Object url, Object code) {
    return 'Materiały odbioru pakietu awaryjnego Abscondix\nLink: $url\nKod: $code\nOtwórz link i wpisz kod (po okresie oczekiwania).';
  }

  @override
  String get kitWaitDaysHint =>
      'Kontakt czeka N dni od prośby; każde Twoje otwarcie aplikacji ją odsuwa.';

  @override
  String get kitDaysUnit => 'dni';

  @override
  String get kitDomains => 'Zakres pakietu';

  @override
  String get kitVaultPick =>
      'Wpisy sejfu (domyślnie wyłączone; kontakt będzie trwale miał te dane jawne)';

  @override
  String get kitVaultEmpty => 'Brak wpisów w sejfie';

  @override
  String get kitNote => 'Wiadomość';

  @override
  String get kitNoteHint => 'Uwagi dla kontaktów (opcjonalnie)';

  @override
  String get kitContacts => 'Kontakty (1–3, każdy z własnym poziomem)';

  @override
  String get kitAddContact => 'Dodaj kontakt';

  @override
  String get kitClaimCode => 'Kod odbioru';

  @override
  String get kitRegenerate => 'Wygeneruj ponownie';

  @override
  String get kitSave => 'Zapakuj i zapisz';

  @override
  String get kitSavedTitle => 'Zapakowano — przekaż teraz materiały odbioru';

  @override
  String get kitClaimMaterialHint =>
      'Materiały (link + kod) przekaż kontaktowi poza pasmem; wystarczy otworzyć link i wpisać kod (po oczekiwaniu). Kod można wygenerować ponownie przy edycji kontaktu — przechowuj najnowsze materiały bezpiecznie.';

  @override
  String get kitSlotLabel => 'Slot';

  @override
  String get kitMaterialCopied => 'Przekazano, zamknij';

  @override
  String get kitErrNoContact => 'Dodaj co najmniej jeden kontakt';

  @override
  String get kitErrNoContent =>
      'Wybierz co najmniej jeden zakres lub wpis sejfu';

  @override
  String get kitStatusTitle => 'Stan pakietu';

  @override
  String get kitBlobSize => 'Rozmiar pakietu';

  @override
  String get kitUpdatedAt => 'Zaktualizowano';

  @override
  String get kitRequests => 'Prośby o dostęp';

  @override
  String get kitNoRequests => 'Brak aktywnych próśb';

  @override
  String get kitRequestedAt => 'Zażądano';

  @override
  String get kitReadyAt => 'Wydanie';

  @override
  String get kitVeto => 'Weto';

  @override
  String get kitVetoDone => 'Prośba zawetowana';

  @override
  String get kitVetoFail => 'Weto nieudane, spróbuj ponownie';

  @override
  String get kitClaimMaterialTitle => 'Materiały odbioru';

  @override
  String get kitMaterialsLocked => 'Sejf zablokowany — materiały niedostępne';

  @override
  String get kitLoadFail =>
      'Nie udało się wczytać danych pakietu (sieć lub serwer niedostępny)';

  @override
  String get kitRepack => 'Przepakuj';

  @override
  String get kitDelete => 'Usuń pakiet';

  @override
  String get kitConfirmDelete =>
      'Kontakt nie będzie mógł już odebrać (odebranego nie da się cofnąć). Usunąć?';

  @override
  String get kitDeleted => 'Pakiet usunięty';

  @override
  String get kitDeleteFail => 'Usunięcie nieudane, spróbuj ponownie';

  @override
  String get kitShareButton => 'Udostępnij / zapisz obraz';

  @override
  String get kitCopyButton => 'Skopiuj tekst';

  @override
  String get kitCopiedDone => 'Materiały skopiowane';

  @override
  String get kitShareUnsupported =>
      'Udostępnianie systemowe niedostępne — użyj „Skopiuj tekst”';

  @override
  String get kitContentTitle => 'Zawartość pakietu';

  @override
  String get kitRowsUnit => 'wierszy';

  @override
  String get kitVaultPickShort => 'Sejf';

  @override
  String get kitFilesSection => 'Pliki pakietu (wspólne dla wszystkich)';

  @override
  String get kitFilesEmpty =>
      'Dołącz dowolne pliki — testamenty, umowy — szyfrowane; odbiorca znajdzie oryginały w files/ po odbiorze';

  @override
  String get kitFilesAdd => 'Dodaj pliki';

  @override
  String get kitContentHint =>
      'Statystyki biblioteki na żywo; automatyczne przepakowanie utrzymuje pakiet aktualny (zmiany nazw, dodatki, usunięcia, zdjęcia — wszystko triggeruje).';

  @override
  String get kitAddNew => 'Nowy pakiet awaryjny';

  @override
  String get visitEmptyLight => 'Brak wizyt (badania poniżej)';

  @override
  String get kitEmptyHint =>
      'Brak pakietów — dotknij + w prawym dolnym rogu, by utworzyć pierwszy';

  @override
  String get kitLimitHint => 'Osiągnięto limit pakietów';

  @override
  String get kitContactsUnit => 'kontaktów';

  @override
  String kitPendingN(Object n, Object date) {
    return 'aktywnych próśb: $n (najwcześniejsza $date)';
  }

  @override
  String get kitConfigure => 'Skonfiguruj pakiet';

  @override
  String get kitEdit => 'Edytuj';

  @override
  String get kitRepacked => 'Przepakowano';

  @override
  String get kitUnlockToView => 'Odblokuj, by zobaczyć';

  @override
  String get kitUnlockPassphraseLabel => 'Hasło główne';

  @override
  String get kitUnlocked => 'Odblokowano';

  @override
  String get kitUnlockFail => 'Błędne hasło lub nieudane odblokowanie';

  @override
  String get kitClaimedOn => 'odebrano';

  @override
  String get kitVetoedOn => 'zawetowano';

  @override
  String get receiptScanTooltip => 'Skanuj paragon';

  @override
  String get receiptScanBtn => 'Skanuj paragon';

  @override
  String get regNickLabel => 'Pseudonim';

  @override
  String get regAvatarLabel => 'Awatar';

  @override
  String get accProfileEntry => 'Pseudonim i awatar';

  @override
  String get accProfileRefreshServer => 'Odśwież profil z serwera';

  @override
  String get accProfileRefreshConfirm =>
      'Usunie tylko lokalną pamięć profilu i ponownie pobierze pseudonim/awatar z serwera. Pozostałe dane nietknięte. Kontynuować?';

  @override
  String get accProfileRefreshDone => 'Profil odświeżono z serwera';

  @override
  String get accProfileRefreshMissing =>
      'Brak profilu na serwerze; zapisz go najpierw na innym urządzeniu';

  @override
  String get accProfileSaved => 'Profil zaktualizowano';

  @override
  String get accProfileNeedName => 'Pseudonim nie może być pusty';

  @override
  String get layoutEditEntry => 'Edytuj układ';

  @override
  String get avatarNotImage => 'To nieprawidłowy obraz, wybierz inny';

  @override
  String get storageUsageTitle => 'Pamięć (urządzenie / chmura)';

  @override
  String get storageLabelRecords => 'Zaszyfrowane zapisy';

  @override
  String get storageLabelFiles => 'Pliki';

  @override
  String get storageLabelBackup => 'Kopie';

  @override
  String get storageLabelSpace => 'Zajęte';

  @override
  String get storagePieTitle => 'Skład chmury';

  @override
  String get storageCountHint =>
      'Liczniki obejmują kosz; sumy chmury są dla całego konta (wszystkie urządzenia)';

  @override
  String get noteTitle => 'Szybka notatka';

  @override
  String get noteFieldTitle => 'Tytuł (opcjonalnie)';

  @override
  String get noteFieldContent => 'Treść';

  @override
  String get noteEmpty => 'Brak notatek — dotknij + w prawym dolnym rogu';

  @override
  String get dataAddMedia => 'Zdjęcie / wideo / audio / plik';

  @override
  String get dataAddVault => 'Hasła / dokumenty / karty…';

  @override
  String get dataAddPlace => 'Miejsce';

  @override
  String get dataCatPhoto => 'Zdjęcia';

  @override
  String get dataCatVideo => 'Wideo';

  @override
  String get dataCatAudio => 'Audio';

  @override
  String get dataCatFile => 'Pliki';

  @override
  String get dataCatPlace => 'Miejsca';

  @override
  String get dataCatAdd => 'Dodaj';

  @override
  String get dataCatOrderEdit => 'Kolejność kategorii biblioteki';

  @override
  String get vaultBoxEmpty =>
      'Sejf jest pusty — wybierz wpisy z zakładek i przenieś je tutaj';

  @override
  String get vaultBoxMoveOut => 'Wynieś z sejfu';

  @override
  String get vaultBoxPickTitle => 'Wybierz wpis do przeniesienia do sejfu';

  @override
  String get dataEmptyTitle => 'Twoja biblioteka jest pusta';

  @override
  String get dataEmptyHint =>
      'Zdjęcia, hasła, dokumenty, karty, miejsca, notatki… trzymaj tutaj; przenieś do sejfu, by chronić.';

  @override
  String get singleTabTitle => 'Już otwarte w innej karcie';

  @override
  String get singleTabBody =>
      'Dla bezpieczeństwa danych jedna karta na przeglądarkę. Wróć do otwartej; po jej zamknięciu odśwież tę stronę.';

  @override
  String get storageTotalUsed => 'Całkowicie użyte';

  @override
  String get storageUnlimited => 'bez limitu';

  @override
  String get storageCloudUnavailable =>
      'Użycie chmury wymaga zalogowania (starsze serwery nieobsługiwane)';

  @override
  String get receiptScanEmpty => 'Nie rozpoznano tekstu paragonu';

  @override
  String get receiptScanNoAmount => 'Kwota nierozpoznana, wpisz ręcznie';

  @override
  String get bellStyleTitle => 'Ton dzwonka';

  @override
  String get bellStyleMarimba => 'Marimba (domyślny)';

  @override
  String get bellStyleAlarm => 'Narastający alarm';

  @override
  String get bellStyleAscending => 'Jasny wstępujący';

  @override
  String get bellStyleBouncy => 'Skoczne staccato';

  @override
  String get bellStyleDuet => 'Duet marimby';

  @override
  String get bellStyleLullaby => 'Łagodna kalimba';

  @override
  String get ocrTurnToText => 'Na tekst';

  @override
  String get ocrResultTitle => 'Rozpoznany tekst';

  @override
  String get ocrWriteIn => 'Wpisz do rejestru';

  @override
  String get ocrCopy => 'Skopiuj';

  @override
  String get ocrEmpty => 'Nie rozpoznano tekstu';

  @override
  String get ocrFailed =>
      'Rozpoznanie nieudane; spróbuj ponownie lub wpisz ręcznie';

  @override
  String get ocrNotSupported =>
      'Rozpoznawanie tekstu nie jest obsługiwane na tym urządzeniu';

  @override
  String get ocrFbLink => 'Niedokładne? Pomóż nam ulepszyć';

  @override
  String get ocrFbDialogTitle => 'Pomóż ulepszyć rozpoznawanie';

  @override
  String get ocrFbDialogBody =>
      'Wiadomość zwrotną czyta nasz zespół wsparcia; załączone zdjęcia paragonów służą wyłącznie do ulepszania algorytmu rozpoznawania. Przed wysłaniem możesz sprawdzić lub usunąć załączniki w aplikacji pocztowej. Rozpoznana treść nigdy nie jest automatycznie wysyłana — tylko wiadomości, które sam wyślesz, opuszczają urządzenie.';

  @override
  String get ocrFbGo => 'Kontynuuj';

  @override
  String get ocrFbMailSubject => '[OCR] Informacja o jakości rozpoznawania';

  @override
  String ocrFbMailBody(Object platform, Object version) {
    return 'Opisz problem z rozpoznawaniem (typ dokumentu, co było nie tak):\n\n\nDołącz zdjęcie oryginalnego dokumentu (dodaj je w aplikacji pocztowej) — służy wyłącznie do ulepszania algorytmu rozpoznawania.\n\n—\nWersja aplikacji: $version\nPlatforma: $platform';
  }

  @override
  String get groupSectionTitle => 'Udostępnianie rodzinne';

  @override
  String get groupPageTitle => 'Udostępnianie rodzinne';

  @override
  String get groupEmpty => 'Brak grup rodzinnych';

  @override
  String get groupCreate => 'Utwórz grupę rodzinną';

  @override
  String get groupCreateHint => 'Nazwa grupy (np. Nasz dom)';

  @override
  String get groupJoin => 'Dołącz do grupy';

  @override
  String get groupJoinHint => 'Wpisz kod zaproszenia';

  @override
  String get groupRoleReadwrite => 'Odczyt i zapis';

  @override
  String get groupRoleReadonly => 'Tylko odczyt';

  @override
  String get groupMembersTitle => 'Członkowie';

  @override
  String get groupInvite => 'Zaproś członka';

  @override
  String get groupInviteTitle => 'Zaproszenie członka';

  @override
  String get groupInviteHint =>
      'Wyślij rodzinie ten kod lub QR. Jednorazowy, ważny 7 dni.';

  @override
  String get groupInviteRoleLabel => 'Uprawnienia nowego członka';

  @override
  String get groupCopyCode => 'Skopiuj kod';

  @override
  String get groupCopied => 'Skopiowano';

  @override
  String get groupCreated => 'Grupa utworzona';

  @override
  String get groupJoined => 'Dołączono do grupy';

  @override
  String get groupLeave => 'Opuść grupę';

  @override
  String get groupLeaveConfirm =>
      'Nie będziesz już widzieć danych udostępnianych grupy.';

  @override
  String get groupDissolve => 'Rozwiąż grupę';

  @override
  String get groupDissolveConfirm =>
      'Wszyscy członkowie stracą dostęp do danych grupy, bezpowrotnie.';

  @override
  String get groupRemoveMember => 'Usuń członka';

  @override
  String get groupRemoveConfirm =>
      'Członek nie będzie już widzieć danych udostępnianych.';

  @override
  String get groupMakeReadwrite => 'Ustaw odczyt i zapis';

  @override
  String get groupMakeReadonly => 'Ustaw tylko odczyt';

  @override
  String get groupMeSuffix => ' (ja)';

  @override
  String get groupOwnerBadge => 'Założyciel';

  @override
  String get bookShare => 'Udostępnij grupie';

  @override
  String get bookSharedTooltip => 'Udostępniane rodzinie';

  @override
  String get ledgerPickBook => 'Wybierz książkę';

  @override
  String get ledgerMyBooks => 'Moje książki';

  @override
  String get ledgerFamilyBooks => 'Książki rodzinne';

  @override
  String get groupInvitesManage => 'Zarządzaj zaproszeniami';

  @override
  String get groupInviteRevoke => 'Cofnij';

  @override
  String get groupInviteRevokeConfirm =>
      'Kod zaproszenia natychmiast straci ważność.';

  @override
  String get groupInviteNone => 'Brak aktywnych zaproszeń';

  @override
  String groupInviteUsed(Object used, Object max) {
    return 'Wykorzystano $used/$max';
  }

  @override
  String get groupRotating => 'Trwa rotacja klucza współdzielonego…';

  @override
  String get groupRotatedDone => 'Klucz współdzielony zrotowany';

  @override
  String groupRotateFailed(Object error) {
    return 'Rotacja klucza nieudana: $error';
  }

  @override
  String get groupShareScope => 'Zakres udostępniania';

  @override
  String get shareTreeEmpty => 'Jeszcze nic tu nie ma';

  @override
  String get shareRowInheritedTooltip =>
      'Pokryte zakresem nadrzędnym (domena/kategoria) — najpierw cofnij nadrzędny, by zmienić ten wpis';

  @override
  String get shareTreeRecentLimit => 'Pokazuje tylko ostatnie 50 wpisów';

  @override
  String get groupJoinOpenTitle => 'Pozwól dołączać nowym członkom';

  @override
  String get groupJoinOpenSub =>
      'Gdy wyłączone, wszystkie kody zaproszeń zawieszone; obecni członkowie nietknięci';

  @override
  String get inviteStatusActive => 'Aktywne';

  @override
  String get inviteStatusUsed => 'Wykorzystane';

  @override
  String get inviteStatusExpired => 'Wygasło';

  @override
  String get inviteStatusRevoked => 'Cofnięte';

  @override
  String get groupRoleReadwriteSub =>
      'Może dodawać wpisy, edytować i udostępniać własne treści';

  @override
  String get groupRoleReadonlySub => 'Tylko podgląd udostępnianych treści';

  @override
  String get groupScanJoin => 'Zeskanuj, by dołączyć';

  @override
  String get inviteShowQr => 'Pokaż QR';

  @override
  String get groupMembersLoadError =>
      'Nie udało się wczytać członków — jeśli zostałeś usunięty, lokalne kopie tylko do wglądu (wyczyść w zarządzaniu danymi)';

  @override
  String get regModeInvite => 'Kod zaproszenia';

  @override
  String get regEmail => 'E-mail';

  @override
  String get regSendCode => 'Wyślij kod';

  @override
  String get regModeOpen => 'Otwarta rejestracja';

  @override
  String get regVCodeLabel => 'Kod z e-maila';

  @override
  String get regOpenModeHint =>
      'Kod wysłany. Wpisz go na stronie rejestracji; przy błędzie pojawi się przyczyna z serwera (okno zamknięte/limit wyczerpany).';

  @override
  String get accRegisterBody =>
      'Trzy kroki: adres serwera + kod zaproszenia (jednorazowy od administratora) + hasło główne. Synchronizacja i szyfrowanie skonfigurują się same.';

  @override
  String get regSubmit => 'Zarejestruj się';

  @override
  String get regDoneTitle => 'Zarejestrowano — synchronizacja skonfigurowana';

  @override
  String regDoneUser(Object id) {
    return 'ID użytkownika: $id';
  }

  @override
  String get regDoneNext =>
      'Token zapisany automatycznie. Szyfrowanie włączone, pierwsza synchronizacja wykonana — nic więcej do zrobienia.';

  @override
  String get regDoneNextV2 =>
      'Hasło ustawione, szyfrowanie włączone, pierwsza synchronizacja wykonana.\n\nAby logować się na innych urządzeniach, wygeneruj kod parowania w „Moje urządzenia”.';

  @override
  String get regSwitchTitle => 'Zmienić konto? Są lokalne dane';

  @override
  String get regSwitchBody =>
      'Urządzenie trzyma dane i klucze bieżącego konta. Zmiana teraz popchnęłaby je do nowego konta przy następnej synchronizacji. Zalecane „Wyczyść i zmień”: lokalne dane zostaną usunięte (kopia na serwerze starego konta nietknięta), potem ustawisz hasło i zsynchronizujesz.';

  @override
  String get regSwitchWipe => 'Wyczyść i zmień';

  @override
  String get accRegister => 'Utwórz nowe konto';

  @override
  String get accCodeHint =>
      'Jednorazowy kod zaproszenia od administratora — do utworzenia konta';

  @override
  String get accNewPassHint =>
      'Min. 8 znaków; szyfruje dane — reset kodem odzyskiwania po utracie';

  @override
  String get accFieldUrl => 'Adres serwera';

  @override
  String get accFieldInviteCode => 'Kod zaproszenia';

  @override
  String get accFieldToken => 'Token konta';

  @override
  String get accFieldMasterPass => 'Hasło główne';

  @override
  String get accScanLogin => 'Zaloguj QR';

  @override
  String get accPairGenerate => 'Logowanie w Web (kod parowania)';

  @override
  String get accPairLoginWeb => 'Logowanie kodem';

  @override
  String get accPairCodeLogin => 'Zaloguj';

  @override
  String get accPairCodeLabel => 'Kod parowania';

  @override
  String get accPairCodeHint =>
      'Wygeneruj 8-cyfrowy kod na zalogowanym telefonie. Ważny 10 minut, jednorazowo.';

  @override
  String get accPairLoginBody =>
      'Wpisz kod z telefonu i hasło główne. Kod wymienia tylko na token; dane wymagają hasła. Lokalne dane starego konta zostaną wyczyszczone (serwer nietknięty), potem konto zostanie przywrócone.';

  @override
  String get accPairCodeTitle => 'Kod parowania Web';

  @override
  String accPairCodeExpires(Object time) {
    return 'Ważny do $time';
  }

  @override
  String get accPairCodeCopy => 'Skopiuj';

  @override
  String get accPairCodeCopied => 'Kod skopiowano';

  @override
  String get accPairCodeRefresh => 'Odśwież kod';

  @override
  String get accPairCodeInvalid => 'Kod nieprawidłowy; wygeneruj ponownie';

  @override
  String get accPairCodeExpired => 'Kod wygasł; odśwież i spróbuj ponownie';

  @override
  String get accPairLocked => 'Zbyt wiele prób. Spróbuj ponownie za 15 minut.';

  @override
  String get accNeedFields => 'Wypełnij wszystkie pola (hasło ≥ 8 znaków)';

  @override
  String get accLoginTitle => 'Zaloguj się';

  @override
  String get accLoginNeedFields => 'Wypełnij wszystkie pola';

  @override
  String get accLoginBody => 'Wpisz hasło główne (dane z QR)';

  @override
  String accResendIn(Object s) {
    return 'Ponowna wysyłka za ${s}s';
  }

  @override
  String accCodeSent(Object delivery) {
    return 'Kod wysłany ($delivery)';
  }

  @override
  String get accSwitch => 'Zmień konto';

  @override
  String get devicesPairCodeExpires => 'Ważny do';

  @override
  String get accAddDevice => 'Dodaj urządzenie';

  @override
  String get devicesTitle => 'Moje urządzenia';

  @override
  String get devicesEmpty =>
      'Brak sparowanych urządzeń (nie logowano kodem lub serwer stary)';

  @override
  String devicesLoadFail(Object e) {
    return 'Nie udało się wczytać: $e';
  }

  @override
  String get devicesUnsupported =>
      'Wersja serwera zbyt stara; zarządzanie urządzeniami nieobsługiwane';

  @override
  String get deviceCurrent => 'bieżące';

  @override
  String deviceLastUsed(Object t) {
    return 'Ostatnia aktywność: $t';
  }

  @override
  String get deviceRevoke => 'Odwołaj';

  @override
  String get deviceRevokeTitle => 'Odwołaj sesję urządzenia';

  @override
  String get deviceRevokeBody =>
      'Po odwołaniu synchronizacja zatrzyma się natychmiast; przy następnym połączeniu lokalne dane (ze zdjęciami i kluczami) zostaną automatycznie i trwale usunięte. Urządzenie musi się połączyć, by wymazanie nastąpiło.';

  @override
  String get deviceRevokeCurrentBody =>
      'To BIEŻĄCE urządzenie! Po odwołaniu synchronizacja się zatrzyma, a przy następnym połączeniu WSZYSTKIE lokalne dane (ze zdjęciami i kluczami) zostaną automatycznie i bezpowrotnie usunięte. Upewnij się, że lokalnie nie ma nic potrzebnego.';

  @override
  String get deviceRevoked => 'Urządzenie odwołane';

  @override
  String get deviceRevokeCurrentDone =>
      'Urządzenie odwołane — lokalne dane zostaną wyczyszczone przy następnym połączeniu; sparuj ponownie';

  @override
  String get syncLocked =>
      'Zablokowane — wpisz hasło główne, by odblokować i zsynchronizować';

  @override
  String get syncSessionRevoked =>
      'Sesja urządzenia odwołana zdalnie — lokalne dane wyczyszczone; sparuj ponownie lub zaloguj się';

  @override
  String get accRecoverTitle => 'Odzyskaj token synchronizacji';

  @override
  String get accRecoverBody =>
      'Kod parowania przyjdzie na powiązany e-mail; wpisz go wraz z hasłem głównym (stary token zostaje unieważniony; dane chronione hasłem, bez wpływu)';

  @override
  String get accRecoverSendCode => 'Wyślij kod';

  @override
  String get accRecoverCodeHint => 'Wpisz 6-cyfrowy kod z e-maila';

  @override
  String get accRecoverCodeSent => 'Kod wysłany (jeśli ten e-mail ma konto)';

  @override
  String get accRecoverSubmit => 'Zweryfikuj i wydaj ponownie';

  @override
  String get accRecoverDone =>
      'Nowy token wydany — w kolejnym kroku wpisz hasło główne';

  @override
  String get accEmailLoginWrongPass => 'Błędne hasło, spróbuj ponownie';

  @override
  String get accEmailLoginTitle => 'Logowanie przez e-mail';

  @override
  String get accEmailLoginSend => 'Wyślij kod parowania';

  @override
  String get accEmailLoginBody =>
      'Wpisz powiązany e-mail; zostanie wysłany kod parowania (ważny 10 minut)';

  @override
  String get accEmailLoginCodeSent => 'Kod wysłany na e-mail; sprawdź skrzynkę';

  @override
  String get accEmailLoginCodeHint => 'Kod z e-maila (ważny 10 minut)';

  @override
  String get accEmailLoginStep2Body => 'Wpisz kod z e-maila i hasło główne';

  @override
  String get accLoginDone => 'Zalogowano';

  @override
  String get accRecoverEntry => 'Odzyskaj token';

  @override
  String get accSwitchBody =>
      'Lokalne dane bieżącego konta zostaną wyczyszczone (serwer nietknięty); potem konfiguruje się nowe konto, przywraca jego klucz hasłem głównym i pobiera dane synchronizacją.';

  @override
  String get accSwitchTokenHint =>
      'Token konta: pokazywany raz przy rejestracji, do skopiowania przez „Ustawienia kodu parowania” na starym urządzeniu albo import QR migracji';

  @override
  String get accSwitchPassHint => 'Hasło główne tego konta';

  @override
  String get accSwitchDone => 'Konto przełączone, szyfrowanie przywrócone';

  @override
  String get accDelete => 'Usuń konto';

  @override
  String get accDeletePassHint =>
      'Wpisz bieżące hasło główne, aby zweryfikować';

  @override
  String get accDeleteWrongPass => 'Błędne hasło główne';

  @override
  String get accDeleteWarning =>
      'OSTRZEŻENIE: ① WSZYSTKIE dane konta na serwerze (sync/zdjęcia/kopie/grupy) zostaną trwale usunięte; ② nabyte uprawnienia (plan, okres) zostaną wyzerowane, nieodzyskiwalne; ③ lokalne dane i konfiguracja też wyczyszczone. Usunąć?';

  @override
  String get accDeleteNoConfig => 'Brak skonfigurowanego konta na urządzeniu';

  @override
  String get accDeleteDone =>
      'Konto usunięte; urządzenie przywrócone do stanu początkowego';

  @override
  String get accLock => 'Zablokuj';

  @override
  String get accSignOutDone =>
      'Wylogowano: lokalne dane urządzenia zostały wyczyszczone';

  @override
  String get wipeLocalConfirmNew =>
      'Wymaże WSZYSTKIE lokalne dane i ustawienia, przywracając stan świeżej instalacji. Dane na serwerze nietknięte. Kontynuować?';

  @override
  String get gateSwitchRecover => 'Odzyskaj tokenem konta (zmiana konta)';

  @override
  String get gateSwitchRecoverHint =>
      'Masz token konta i hasło główne? Przywróć urządzenie wprost z serwera — bez resetu.';

  @override
  String get gateNoRecoveryHint =>
      'Brak odzyskiwalnego klucza na urządzeniu (lokalna koperta i konfiguracja serwera nieobecne); hasło nie odblokuje.';

  @override
  String get gateResetTitle => 'Reset urządzenia';

  @override
  String get gateResetBody =>
      'Wymaże wszystkie lokalne dane i ustawienia do stanu świeżej instalacji (serwer nietknięty). To jedyne wyjście. Zresetować?';

  @override
  String get subCloudBackup => 'Kopia w chmurze';

  @override
  String get accBadToken =>
      'Token nieprawidłowy lub serwer nieosiągalny; sprawdź adres serwera i token konta';

  @override
  String get accAdminTokenRejected =>
      'To token administratora (SYNC_TOKEN) i nie służy do logowania na konto — użyj tokenu użytkownika (z konsoli/rejestracji)';

  @override
  String get quickCaptureTxn => 'Zapisz';

  @override
  String get quickCaptureItem => 'Rzecz';

  @override
  String get quickCaptureVault => 'Wpis do sejfu';

  @override
  String get placeFavAdd => 'Dodaj miejsce';

  @override
  String get clNew => 'Nowa lista';

  @override
  String get shareTreeOwnerScoped => 'Udostępnione przez właściciela';

  @override
  String get quickCaptureSchedule => 'Wpis';

  @override
  String get quickCaptureHealthVisit => 'Wizyta';

  @override
  String get quickCaptureHealthMetric => 'Wskaźnik';

  @override
  String get quickCaptureHealthMed => 'Lek';

  @override
  String get quickCaptureHealthExam => 'Badanie';

  @override
  String get segBasic => 'Podstawowe';

  @override
  String get segDetail => 'Szczegóły';

  @override
  String get segExtra => 'Dodatkowe';

  @override
  String get segLink => 'Powiązania i przypomnienia';

  @override
  String get emptyTasksHint => 'Ta karta zniknie po pierwszym wpisie';

  @override
  String get importBillTask => 'Importuj rachunki';

  @override
  String get accStatusTitle => 'Stan konta';

  @override
  String get accAccountManage => 'Zarządzanie kontem';

  @override
  String get errAccNameEmpty => 'Nazwa konta jest wymagana';

  @override
  String get errAccKindUnknown => 'Nieznany typ konta';

  @override
  String get errAccCurrencyUnknown => 'Nieznana waluta (zestaw popularny)';

  @override
  String get errAccNotFound => 'Konto nieznalezione lub usunięte';

  @override
  String get errAccTransferSame => 'Konta przelewu muszą się różnić';

  @override
  String get errAccAmountPositive => 'Kwota musi być dodatnia';

  @override
  String get errAccToAmountPositive => 'Otrzymywana kwota musi być dodatnia';

  @override
  String get errTxnKindInvalid => 'Rodzaj musi być expense|income';

  @override
  String get errTxnAmountPositiveInt =>
      'Kwota musi być dodatnią liczbą całkowitą (grosze)';

  @override
  String get errTxnRefMissing => 'Książka/kategoria wymagane';

  @override
  String get errBookNameEmpty => 'Nazwa książki jest wymagana';

  @override
  String get errCatNameEmpty => 'Nazwa kategorii jest wymagana';

  @override
  String get errCatKindInvalid => 'Rodzaj kategorii musi być expense|income';

  @override
  String get errShareConflictAncestor =>
      'Pokryte zakresem nadrzędnym (domena/kategoria) — najpierw usuń nadrzędny';

  @override
  String get errHibpKeyInvalid =>
      'Nieprawidłowy klucz API HIBP (sprawdź subskrypcję i klucz)';

  @override
  String get errHibpRateLimited => 'Limit zapytań HIBP — spróbuj później';

  @override
  String errHibpQueryFailed(Object status) {
    return 'Zapytanie o wycieki nie powiodło się (HTTP $status)';
  }

  @override
  String errHibpPasswordCheckFailed(Object status) {
    return 'Sprawdzenie hasła nie powiodło się (HTTP $status)';
  }

  @override
  String get errHibpEmailInvalid => 'Nieprawidłowy format e-maila';

  @override
  String errKitContactsRange(Object max) {
    return 'Kontaktów musi być od 1 do $max';
  }

  @override
  String get errKitSlotDuplicate =>
      'Sloty kontaktów się powtarzają — popraw i ponów';

  @override
  String get errKitConfigUnavailable =>
      'Lokalna konfiguracja niedostępna (klucz zablokowany lub nieskonfigurowany)';

  @override
  String get errFcDirectionUnknown => 'Kierunek musi być expense|income';

  @override
  String get errFcAmountPositive =>
      'Kwota musi być dodatnią liczbą całkowitą (grosze)';

  @override
  String get errFcDateFormat => 'Data w formacie yyyy-MM-dd';

  @override
  String get errFcRepeatUnknown => 'Nieznane powtarzanie';

  @override
  String get errFcUntilFormat => 'Repeat-until w formacie yyyy-MM-dd';

  @override
  String get errFcUntilBeforeDate =>
      'Repeat-until nie może być wcześniejszy niż data';

  @override
  String get errFcCertaintyUnknown => 'Nieznany poziom pewności';

  @override
  String get trashDomainForecast => 'Budżet';

  @override
  String get ledgerSegBudget => 'Budżet';

  @override
  String get quickCaptureForecast => 'Budżet';

  @override
  String get fcHint =>
      'Prognozy są tylko szacunkami i mogą różnić się od rzeczywistości; nigdy nie są automatycznie zapisywane.';

  @override
  String get fcPeriodTitle => 'Oczekiwane w okresie';

  @override
  String get fcExpectedNet => 'Oczekiwana netto';

  @override
  String get fcProjectionTitle => 'Projekcja salda';

  @override
  String get fcScenarioConservative => 'Konserwatywny';

  @override
  String get fcScenarioNeutral => 'Neutralny';

  @override
  String get fcScenarioOptimistic => 'Optymistyczny';

  @override
  String fcLowestAt(Object date, Object amount) {
    return 'Minimum $date · $amount';
  }

  @override
  String fcShortfall(Object date, Object amount) {
    return 'Prognozowany deficyt $amount na $date — stałe wydatki mogą przebić saldo, zaplanuj z wyprzedzeniem';
  }

  @override
  String fcHorizonDays(Object n) {
    return 'Najbliższych $n dni';
  }

  @override
  String get fcGroupExpired => 'Wygasłe';

  @override
  String fcGroupSoonDays(Object n) {
    return 'w ciągu $n dni';
  }

  @override
  String get fcGroupPeriod => 'Ten okres';

  @override
  String get fcGroupLater => 'Później';

  @override
  String get fcCertaintyCommitted => 'Stały';

  @override
  String get fcCertaintyLikely => 'Prawdopodobny';

  @override
  String get fcCertaintyPossible => 'Możliwy';

  @override
  String get fcRepeatNone => 'Jednorazowo';

  @override
  String get fcRepeatWeekly => 'Co tydzień';

  @override
  String get fcRepeatMonthly => 'Co miesiąc';

  @override
  String get fcRepeatQuarterly => 'Co kwartał';

  @override
  String get fcRepeatYearly => 'Co rok';

  @override
  String get fcFormNew => 'Nowa prognoza';

  @override
  String get fcFormEdit => 'Edytuj prognozę';

  @override
  String get fcFieldAmount => 'Kwota (yuan)';

  @override
  String get fcFieldCategory => 'Kategoria';

  @override
  String get fcCategoryUnset => 'Bez kategorii';

  @override
  String get fcFieldExpectedDate => 'Przewidywana data';

  @override
  String get fcFieldRepeat => 'Powtarzanie';

  @override
  String get fcFieldRepeatUntil => 'Powtarzaj do';

  @override
  String get fcRepeatUntilUnset => 'Bez końca';

  @override
  String get fcFieldCertainty => 'Pewność';

  @override
  String get fcFieldAccount => 'Konto';

  @override
  String get fcAccountUnset => 'Nieokreślone';

  @override
  String get fcFieldNote => 'Notatka';

  @override
  String get fcAmountInvalid => 'Kwota musi być dodatnia';

  @override
  String get fcFixedHint =>
      'Stałe wydatki są zwykle miesięczne — powtarzanie miesięczne pasuje najlepiej';

  @override
  String get fcDeleteTitle => 'Usuń prognozę';

  @override
  String get fcDeleteConfirm =>
      'Trafi do kosza, można przywrócić w każdej chwili.';

  @override
  String get fcDetailTitle => 'Szczegóły prognozy';

  @override
  String get fcNextOccurrence => 'Następne wystąpienie';

  @override
  String get fcRecordNow => 'Zapisz teraz';

  @override
  String get fcRecordHint =>
      'Wstępnie wypełni formularz transakcji — nic nie zostanie zapisane bez potwierdzenia.';

  @override
  String get fcEmpty =>
      'Brak prognoz. Dotknij +, by dodać czynsz, pensję, bonus i inne.';

  @override
  String get fcPurge => 'Wyczyść wygasłe';

  @override
  String fcPurgeDone(Object n) {
    return 'Wyczyszczono: $n';
  }

  @override
  String get fcPurgeNone => 'Brak wygasłych';

  @override
  String get fcExpiredTag => 'Wygasł (niezapisany)';

  @override
  String get errVisitDateFormat => 'Data wizyty: yyyy-MM-dd';

  @override
  String get errVisitFollowupDateFormat => 'Data kontroli: yyyy-MM-dd';

  @override
  String get errMetricDateFormat => 'Data pomiaru: yyyy-MM-dd';

  @override
  String get errMetricTypeEmpty => 'Rodzaj wskaźnika jest wymagany';

  @override
  String get errMetricValueEmpty => 'Wartość jest wymagana';

  @override
  String errMedTimesCount(Object max) {
    return 'Godziny: 1–$max';
  }

  @override
  String get errMedTimeFormat => 'Godzina w formacie HH:mm';

  @override
  String get errMedStartDateFormat => 'Data początku: yyyy-MM-dd';

  @override
  String get errMedEndDateFormat => 'Data końca: yyyy-MM-dd';

  @override
  String get errMedEndBeforeStart => 'Data końca nie może być przed początkiem';

  @override
  String get errExamDateFormat => 'Data badania: yyyy-MM-dd';

  @override
  String get errExamKindEmpty => 'Rodzaj badania jest wymagany';

  @override
  String get errItemKindEmpty => 'Rodzaj jest wymagany';

  @override
  String get errItemRefEmpty => 'Rzecz jest wymagana';

  @override
  String get errItemNameEmpty => 'Nazwa rzeczy jest wymagana';

  @override
  String get errItemCategoryEmpty => 'Kategoria jest wymagana';

  @override
  String get errItemQuantityMin => 'Ilość musi być ≥ 1';

  @override
  String get errItemReturnDaysMin => 'Dni próby muszą być ≥ 1';

  @override
  String get errItemStatusEmpty => 'Status jest wymagany';

  @override
  String get errItemNotFound => 'Rzecz nieznaleziona lub usunięta';

  @override
  String get errEventTypeEmpty => 'Rodzaj zdarzenia jest wymagany';

  @override
  String get errEventDateFormat => 'Data: yyyy-MM-dd';

  @override
  String get errEventReturnDateFormat => 'Data zwrotu: yyyy-MM-dd';

  @override
  String get errIcatNameEmpty => 'Nazwa kategorii jest wymagana';

  @override
  String get errIcatKindEmpty => 'Rodzaj jest wymagany';

  @override
  String get errSchTitleEmpty => 'Tytuł jest wymagany';

  @override
  String get errSchDateFormat => 'Data: yyyy-MM-dd';

  @override
  String get errSchTimeFormat => 'Godzina: HH:mm';

  @override
  String get errSchKindUnknown => 'Nieznany typ';

  @override
  String get errSchRepeatUnknown => 'Nieznane powtarzanie';

  @override
  String get errVltSiteEmpty => 'Nazwa jest wymagana';

  @override
  String get errVltUserEmpty => 'Konto jest wymagane';

  @override
  String get errVltSecretEmpty => 'Klucz/numer jest wymagany';

  @override
  String get errVltTypeUnknown => 'Nieznany typ wpisu';

  @override
  String get errVltTotpBase32 => 'Sekret TOTP musi być w Base32';

  @override
  String get errMkPassSet => 'Hasło główne już ustawione (użyj Zmień hasło)';

  @override
  String get errMkPassUnset => 'Hasło główne jeszcze nieustawione';

  @override
  String get errMkUnavailable =>
      'Szyfrowanie niegotowe — przywróć hasłem głównym';

  @override
  String get errGkInviteBad => 'Błędny kod zaproszenia lub uszkodzona koperta';

  @override
  String get errGkEnvelopeBad =>
      'Nie udało się otworzyć koperty grupy (klucz niezgodny lub nie jesteś odbiorcą)';

  @override
  String get errGkContentBad => 'Zawartość koperty grupy nieprawidłowa';

  @override
  String get errCbKeyUnavailable =>
      'Szyfrowanie niegotowe (najpierw przywróć hasłem)';

  @override
  String get errCbFormatBad => 'Format zawartości kopii niezgodny';

  @override
  String get errNetUnreachable =>
      'Nie można połączyć się z serwerem. Sprawdź połączenie sieciowe i adres serwera. Jeśli błąd występuje zaraz po zainstalowaniu aplikacji, zezwól jej na dostęp do sieci w ustawieniach systemu (Dane bezprzewodowe / Sieć lokalna) i spróbuj ponownie.';

  @override
  String get errMedNameEmpty => 'Nazwa leku jest wymagana';

  @override
  String get errMemberNameEmpty => 'Nazwa członka nie może być pusta';

  @override
  String get errGkPhotoFekFail =>
      'Nie udało się rozpakować klucza zdjęcia (niezgodność) — przywróć klucze przed udostępnieniem';

  @override
  String get errSyncNotConfigured =>
      'Najpierw skonfiguruj adres serwera i token';

  @override
  String get errE2eeAlreadyEnabled =>
      'E2EE jest już włączone na serwerze — dotknij „Odblokuj hasłem głównym\" i wpisz oryginalne hasło. Ponowne włączenie utworzy nowy klucz i stare dane staną się nieczytelne';

  @override
  String get errE2eeLocalDataNoEnvelope =>
      'To urządzenie zawiera dane zaszyfrowane starym kluczem, ale serwer nie ma pasującej koperty klucza. Ponowne włączenie uczyni je trwale nieczytelnymi. Połącz się z oryginalnym serwerem (zmień konto + oryginalne hasło) albo wybierz „Wyczyść dane lokalne\"';

  @override
  String get errE2eeOtherDeviceEnabled =>
      'Inne urządzenie włączyło E2EE jako pierwsze. Dotknij „Odblokuj hasłem głównym\" i użyj oryginalnego hasła — ponowne włączenie uczyni stare dane nieczytelnymi';

  @override
  String get errE2eeEnvelopeMissing =>
      'Brak koperty klucza na serwerze (najpierw włącz na oryginalnym urządzeniu)';

  @override
  String get errE2eeEnvelopeIncomplete =>
      'Koperta klucza serwera jest niekompletna (brak wrapped_dek)';

  @override
  String get errE2eeRecoveryUnsupported =>
      'Wersja serwera nie obsługuje kodów odzyskiwania — najpierw zaktualizuj serwer';

  @override
  String get errE2eeRecoveryEnvelopeMissing =>
      'Brak koperty kodu odzyskiwania na serwerze (najpierw wygeneruj na oryginalnym urządzeniu)';

  @override
  String get errE2eeRecoveryEnvelopeIncomplete =>
      'Koperta odzyskiwania serwera jest niekompletna (brak wrapped_dek)';

  @override
  String get errE2eeNoLocalRecoveryEnvelope =>
      'Brak koperty odzyskiwania na tym urządzeniu';

  @override
  String get errE2eeKeyMismatchServer =>
      'Klucz lokalny nie pasuje do koperty serwera i hasło nie może jej odszyfrować. Stary klucz lokalny został wyłączony; odblokuj aktualnym hasłem głównym serwera lub użyj kodu odzyskiwania';

  @override
  String get errE2eePassWrong =>
      'Błędne hasło (spróbowano też koperty serwera). Jeśli niedawno zmieniono je na innym urządzeniu, wpisz najnowsze; w razie niepowodzenia sprawdź sieć i spróbuj ponownie';

  @override
  String get errE2eeLockedHint =>
      'Zablokowane — wpisz hasło główne, aby odblokować i synchronizować automatycznie';

  @override
  String get errE2eeDecryptMismatch =>
      'Błąd odszyfrowywania: klucz lokalny nie pasuje do szyfrogramu serwera — na nowym urządzeniu/po reinstalacji użyj „Odblokuj hasłem głównym\"';

  @override
  String get errGroupKeyEnvelopeMissing =>
      'Brak koperty klucza grupy na tym urządzeniu — dołącz ponownie kodem zaproszenia';

  @override
  String errGroupMemberKeysMissing(String count) {
    return 'Brak kluczy publicznych tożsamości członków ($count) — rotacja przerwana';
  }

  @override
  String get errGroupMemberKeysUnavailable =>
      'Nie można pobrać kluczy publicznych członków — rotacja niedostępna';

  @override
  String get errGroupInviteEnvelopeMissing =>
      'Zaproszeniu brakuje koperty klucza';

  @override
  String get errGroupKeyNotReady =>
      'Dołączono do grupy, ale klucz grupy nie jest jeszcze gotowy';

  @override
  String get errGroupKeyUnavailable =>
      'Klucz grupy niedostępny — wejdź do grupy ponownie';

  @override
  String get errSubCategoryCreateFailed => 'Nie udało się utworzyć kategorii';

  @override
  String get errGkInviteNoEnvelope =>
      'Zaproszenie bez koperty klucza — poproś właściciela o nowy kod';

  @override
  String get errGkJoinKeysPending =>
      'Jesteś w grupie, ale klucz niegotowy — ponów synchronizację lub poproś właściciela o rotację i nowe zaproszenie';

  @override
  String get errGkRotateMembersMissing =>
      'Część członków nie ma kluczy publicznych; rotacja wstrzymana — poproś ich o ukończenie konfiguracji kluczy';

  @override
  String get forgetTitle => 'Notaty ulotne';

  @override
  String get forgetLocalOnly => 'Tylko to urządzenie';

  @override
  String get forgetHint => 'Zapisz jedno zdanie — spłonie w terminie…';

  @override
  String get forgetAdd => 'Zapisz (domyślny TTL)';

  @override
  String get forgetOptions => 'Opcje notatki';

  @override
  String get forgetDirectionLabel => 'Kierunek';

  @override
  String get forgetDirNone => 'Brak';

  @override
  String get forgetDirOut => 'Pożyczone';

  @override
  String get forgetDirIn => 'Pożyczone';

  @override
  String get forgetAmountLabel => 'Kwota (opcjonalnie)';

  @override
  String get forgetAmountInvalid => 'Nieprawidłowy format kwoty';

  @override
  String get forgetNeedContent => 'Najpierw coś napisz';

  @override
  String get forgetSave => 'Zapisz';

  @override
  String get forgetTtlLabel => 'Trzymaj';

  @override
  String forgetTtlDays(Object days) {
    return '$days d';
  }

  @override
  String get forgetTtlCustom => 'Własne';

  @override
  String forgetTtlCustomLabel(Object max) {
    return 'Dni (1–$max)';
  }

  @override
  String forgetTtlInvalid(Object max) {
    return 'Dni muszą być w zakresie 1–$max';
  }

  @override
  String get forgetSaveOptions => 'Opcje zapisu';

  @override
  String get forgetEmpty => 'Nic w toku — zapisz linię; spłonie w terminie';

  @override
  String get forgetBurnToday => 'Spłonie dziś';

  @override
  String get forgetBurnTomorrow => 'Spłonie jutro';

  @override
  String forgetBurnInDays(Object days) {
    return 'Pozostało $days d';
  }

  @override
  String get forgetBurnNow => 'Płonie';

  @override
  String get forgetSettleTooltip => 'Rozlicz (spal teraz)';

  @override
  String get forgetBurned => 'Spłonęła';

  @override
  String forgetAdded(Object days) {
    return 'Zapisano — spłonie za $days d';
  }

  @override
  String get vltTypePasskey => 'Passkey';

  @override
  String get vltSitePasskey => 'Witryna lub usługa';

  @override
  String get vltFieldRecovery => 'Kody odzyskiwania (opcjonalnie)';

  @override
  String get vltAuthenticator => 'Klucz przechowywany w';

  @override
  String get vltAuthIcloud => 'Pęk kluczy iCloud';

  @override
  String get vltAuthBrowser => 'Przeglądarka lub telefon';

  @override
  String get vltAuthHardware => 'Klucz sprzętowy';

  @override
  String get vltAuthManager => 'Menedżer haseł';

  @override
  String get vltAuthOther => 'Inne';

  @override
  String get accE2eeIgnoreBtn => 'Ignoruj stare wiersze (nie pokazuj więcej)';

  @override
  String get placeKindName => 'Miejsce';

  @override
  String get placeAddAction => 'Dodaj miejsce';

  @override
  String get placeEmpty =>
      'Brak ulubionych miejsc — restauracje, ustronia, częste punkty: zapisuj';

  @override
  String get placeGroupUngrouped => 'Bez grupy';

  @override
  String get placeFormAdd => 'Dodaj miejsce';

  @override
  String get placeFormEdit => 'Edytuj miejsce';

  @override
  String get placeFieldName => 'Nazwa miejsca';

  @override
  String get placeFieldNote => 'Notatka (opcjonalnie)';

  @override
  String get placeFieldGroup => 'Grupa (opcjonalnie)';

  @override
  String get placeAdded => 'Dodano do ulubionych';

  @override
  String get placeUpdated => 'Zaktualizowano';

  @override
  String get placeDeleted => 'Usunięto';

  @override
  String placeDeleteConfirm(Object name) {
    return 'Usunąć ulubione „$name”?';
  }

  @override
  String get placeDeleteImpact =>
      'Usunie tylko tę zakładkę, inne dane nietknięte.';

  @override
  String get clPageTitle => 'Listy zadań';

  @override
  String get clCreate => 'Nowa lista';

  @override
  String get clPresetSection => 'Listy wbudowane';

  @override
  String get clMySection => 'Moje listy';

  @override
  String get clMyEmpty =>
      'Brak własnych list — przygotowania do wyjazdu, checklisty projektów… dotknij + w prawym dolnym rogu';

  @override
  String clSubtitle(Object n) {
    return 'pozycji: $n';
  }

  @override
  String clSubtitleRich(Object n) {
    return 'pozycji: $n · z instrukcjami';
  }

  @override
  String get clCreateTitle => 'Nowa lista';

  @override
  String clEditTitle(Object t) {
    return 'Edytuj „$t”';
  }

  @override
  String get clFieldTitle => 'Tytuł listy';

  @override
  String get clFieldItem => 'Pozycja';

  @override
  String get clFieldDetail => 'Instrukcja (opcjonalnie — jak/co)';

  @override
  String get clAddItem => 'Dodaj pozycję';

  @override
  String get clEdit => 'Edytuj listę';

  @override
  String get clResetChecks => 'Reset odznaczeń';

  @override
  String get clResetDone => 'Zresetowano — można sprawdzić ponownie';

  @override
  String get clCreated => 'Lista utworzona';

  @override
  String get clSaved => 'Lista zapisana';

  @override
  String get clGone => 'Listy brak (możliwe, usunięta)';

  @override
  String get clErrTitleEmpty => 'Tytuł listy jest wymagany';

  @override
  String get clErrNoItems => 'Potrzebna co najmniej jedna pozycja';

  @override
  String get placeFieldAddress => 'Adres (opcjonalnie)';

  @override
  String get placeFieldAddressHint =>
      'np. ul. Zhongshan 88 (dotknięcie otwiera nawigację)';

  @override
  String get placeFieldCoord => 'Współrzędne (opcjonalnie)';

  @override
  String get placeFieldCoordHint =>
      'Wklej link udostępniania mapy lub współrzędne, np. 52.2297, 21.0122';

  @override
  String get albumTitle => 'Materiały';

  @override
  String get albumEmpty =>
      'Jeszcze nic — dotknij + w prawym dolnym rogu (zdjęcia/wideo/audio/pliki, E2EE)';

  @override
  String get albumAddPhoto => 'Dodaj do skarbca';

  @override
  String get albumRecStart => 'Rozpocznij nagrywanie';

  @override
  String get albumRecRunning => 'Nagrywanie… dotknij „Zatrzymaj”, by zapisać';

  @override
  String get albumRecHint =>
      'Nagranie szyfrowane w skarbcu (widoczne tylko na tym i zsynchronizowanych urządzeniach)';

  @override
  String get albumFormatsHint =>
      'Pliki: PDF/Word/Excel/PPT/TXT/Markdown/CSV/JSON/ZIP; media: MP3/M4A/WAV/MP4/MOV itd.; limit 128 MB na plik, E2EE';

  @override
  String get attachSectionTitle => 'Załączniki (E2EE)';

  @override
  String get attachOcrHint =>
      'Dotknij zdjęcia, aby wyświetlić podgląd — rozpoznawanie tekstu dostępne w podglądzie';

  @override
  String get attachAddPhoto => 'Zdjęcie';

  @override
  String get attachAddVideo => 'Wideo';

  @override
  String get attachAddRec => 'Nagranie';

  @override
  String get attachAddFile => 'Plik';

  @override
  String get attachAdd => 'Dodaj załącznik';

  @override
  String get attachOpen => 'Otwórz';

  @override
  String attachBadType(Object ext) {
    return 'Typ .$ext nieobsługiwany (PDF/Office/TXT/ZIP itd.)';
  }

  @override
  String get attachRec => 'Nagraj';

  @override
  String get attachRecStop => 'Stop';

  @override
  String get attachMicDenied =>
      'Odmowa dostępu do mikrofonu (zezwól w ustawieniach systemu i ponów)';

  @override
  String get attachVideo => 'Wideo';

  @override
  String get attachTooLarge =>
      'Plik ponad 128 MB (wybierz krótszy fragment lub skompresuj)';

  @override
  String get videoSourceTitle => 'Źródło wideo';

  @override
  String get videoSourceRecord => 'Nagraj';

  @override
  String get videoSourceFromGallery => 'Z galerii';

  @override
  String get videoSourceFilter => 'Pliki wideo';

  @override
  String mapOpenIn(Object a) {
    return 'Otwórz „$a” w mapach';
  }

  @override
  String get mapOpenFailed =>
      'Nie udało się otworzyć mapy (brak zainstalowanej aplikacji?)';

  @override
  String get mapAmap => 'Amap';

  @override
  String get mapBaidu => 'Baidu Maps';

  @override
  String get mapApple => 'Apple Maps';

  @override
  String get mapGoogle => 'Google Maps';

  @override
  String get notifyTapStopBell => 'Dotknij powiadomienia, by zatrzymać dzwonek';

  @override
  String get rebootHintTitle => 'O przypomnieniach po restarcie';

  @override
  String get rebootHintBody =>
      'Niektóre systemy (np. Xiaomi/Redmi) ograniczają autostart — po restarcie przypomnienia mogą nie dzwonić. Zezwól na autostart w ustawieniach, a wróci do normy. Bez tego też działa, dopóki telefon nie zostanie zrestartowany. Decyzja należy do ciebie.';

  @override
  String get clCopy => 'Kopiuj listę';

  @override
  String get clCopied => 'Skopiowano do „Moich list” — można zmienić nazwę';

  @override
  String get clCopySuffix => '(kopia)';

  @override
  String get clExpandAll => 'Rozwiń wszystko';

  @override
  String get clCollapseAll => 'Zwiń wszystko';

  @override
  String get clResetPreset => 'Przywróć wbudowaną';

  @override
  String get clResetPresetConfirm =>
      'Zresetuje tylko tę listę: tytuł i pozycje wrócą do wbudowanych, odznaczenia i Twoje zmiany przepadną.';

  @override
  String get overviewIncomeStructure => 'Struktura przychodów';

  @override
  String get overviewExpenseLayers => 'Warstwy wydatków';

  @override
  String get overviewFixedExpense => 'Stałe';

  @override
  String get overviewVariableExpense => 'Zmienne';

  @override
  String get overviewFixedTag => 'stałe';

  @override
  String get overviewTrend => 'Trend';

  @override
  String get overviewCashFlow => 'Przepływ gotówkowy';

  @override
  String get overviewNetWorth => 'Majątek netto';

  @override
  String get accountsAssets => 'Aktywa';

  @override
  String get accountsLiabilities => 'Pasywa';

  @override
  String get kindCounterparty => 'Kontrahent';

  @override
  String get ledgerSegOverview => 'Przegląd';

  @override
  String get ledgerSegDetail => 'Szczegóły';

  @override
  String get ledgerSegAccounts => 'Konta';

  @override
  String get filterBooks => 'Książki';

  @override
  String get filterAccounts => 'Konta';

  @override
  String get filterPeriodWeek => 'Tydzień';

  @override
  String get filterPeriodMonth => 'Miesiąc';

  @override
  String get filterPeriodQuarter => 'Kwartał';

  @override
  String get filterPeriodYear => 'Rok';

  @override
  String get bookHidden => 'ukryta';

  @override
  String get bookShow => 'Pokaż';

  @override
  String get bookHide => 'Ukryj';

  @override
  String get accHidden => 'ukryte';

  @override
  String get accShow => 'Pokaż';

  @override
  String get accHide => 'Ukryj';

  @override
  String get bookClosed => 'zamknięta';

  @override
  String get prefWeekStart => 'Początek tygodnia';

  @override
  String get prefWeekStartMon => 'poniedziałek';

  @override
  String get prefWeekStartSun => 'niedziela';

  @override
  String get admCancel => 'Anuluj';

  @override
  String get admCopy => 'Skopiuj';

  @override
  String get admOk => 'OK';

  @override
  String get admUserEmail => 'E-mail';

  @override
  String get formDiscardChangesHint =>
      'Formularz niezapisany; zamknięcie utrata zmian. Odrzucić zmiany?';

  @override
  String get formDiscardChangesConfirm => 'Odrzuć zmiany';

  @override
  String get categoryTier1 => 'Kategoria';

  @override
  String get hierarchyCardTitle => 'Podział wg poziomów potrzeb';

  @override
  String get categoryTier2 => 'Podkategoria (opcjonalna)';

  @override
  String get categoryTier2None => 'Tylko pierwszy poziom';

  @override
  String get regConfiguring => 'Konfigurowanie szyfrowania E2EE…';

  @override
  String get accStatusTierExpiry => 'Ważność';

  @override
  String get entTierNoExpiry => 'Bez terminu';

  @override
  String get loginProgress => 'Logowanie…';

  @override
  String syncProgressBanner(Object count) {
    return 'Synchronizacja danych… (pobrano $count wierszy)';
  }

  @override
  String get helpDataCollectionTitle => 'Wykaz zbieranych danych';

  @override
  String get helpDataSharingTitle => 'Wykaz udostępnianych podmiotom trzecim';

  @override
  String get helpPermissionsTitle => 'Uprawnienia systemowe';

  @override
  String get helpDisclaimerTitle => 'Zastrzeżenia';

  @override
  String get helpDcCollectGroup => 'Zbieramy';

  @override
  String get helpDcNotCollectGroup => 'Nie zbieramy';

  @override
  String get helpDcLogsGroup => 'Logi (przechowywane 30 dni)';

  @override
  String get helpDcRowEmail => 'Adres e-mail';

  @override
  String get helpDcRowEmailP =>
      'Rejestracja, logowanie, odzyskiwanie, powiadomienia';

  @override
  String get helpDcRowUsage => 'Użycie (bajty/wiersze)';

  @override
  String get helpDcRowUsageP => 'Zarządzanie limitem i pokaz użycia';

  @override
  String get helpDcRowActive => 'Ostatnia aktywność';

  @override
  String get helpDcRowActiveP =>
      'Działanie usługi, wyliczanie okresów oczekiwania';

  @override
  String get helpDcRowDevice => 'Platforma i nazwa urządzenia';

  @override
  String get helpDcRowDeviceP =>
      'Zarządzanie urządzeniami (lista „Moje urządzenia”)';

  @override
  String get helpDcRowProfile => 'Pseudonim i awatar';

  @override
  String get helpDcRowProfileP =>
      'Wzajemna identyfikacja w udostępnianiu (przechowywane zaszyfrowane)';

  @override
  String get helpDcRowOcr => 'Informacja o jakości rozpoznawania';

  @override
  String get helpDcRowOcrP =>
      'Tylko gdy sam wyślesz wiadomość zwrotną — załączone dokumenty służą wyłącznie do ulepszania rozpoznawania';

  @override
  String get helpDcNoContent => 'Treść danych';

  @override
  String get helpDcNoContentP =>
      'Szyfrowanie E2EE — serwer technicznie nie może odczytać';

  @override
  String get helpDcNoContacts => 'Kontakty / lokalizacja / dane zdjęć';

  @override
  String get helpDcNoContactsP => 'Nie zbierane ani nie wysyłane';

  @override
  String get helpDcNoTrackers => 'Identyfikatory reklamowe / ID urządzenia';

  @override
  String get helpDcNoTrackersP => 'Nie zbierane';

  @override
  String get helpDcNoBehavior => 'Zachowanie / kliknięcia';

  @override
  String get helpDcNoBehaviorP => 'Nie zbierane; brak analityki firm trzecich';

  @override
  String get helpDcRowLog => 'IP i ścieżka żądania';

  @override
  String get helpDcRowLogP =>
      'Tylko bezpieczeństwo/diagnostyka; automatycznie usuwane po 30 dniach';

  @override
  String get helpDcRequired => 'wymagane';

  @override
  String get helpDcOptional => 'opcjonalne';

  @override
  String get helpDcFooter =>
      'Wykaz sporządzono wg art. 17 chińskiego PIPL; szczegóły w polityce prywatności.';

  @override
  String get helpDsIntro =>
      'Poza wymienionymi przypadkami nie przekazujemy twoich danych podmiotom trzecim.';

  @override
  String get helpDsMail => 'Usługa e-mail (Alibaba Cloud)';

  @override
  String get helpDsMailP =>
      'Wysyłka kodów i powiadomień; udostępniany tylko adres odbiorcy. Korzystamy z Alibaba Cloud DirectMail.';

  @override
  String get helpDsPay => 'Dostawcy płatności (Apple / Google / Paddle)';

  @override
  String get helpDsPayP =>
      'Przetwarzanie płatności; udostępniane dane zamówienia (bez treści). Płatność przetwarza dostawca; nie przechowujemy danych karta/płatność.';

  @override
  String get helpDsNoSell => 'Nie sprzedajemy firmom trzecim';

  @override
  String get helpDsNoSellP => 'Nie sprzedajemy ani nie obracamy Twoimi danymi.';

  @override
  String get helpDsNoAds => 'Nie dla reklam';

  @override
  String get helpDsNoAdsP =>
      'Bez reklam, analityki trzecich stron i śledzenia zachowań.';

  @override
  String get helpDsNoTrain => 'Nie do treningu AI';

  @override
  String get helpDsNoTrainP =>
      'Treść zaszyfrowana — technicznie niedostępna, więc nie może trafić do zbiorów treningowych.';

  @override
  String get helpPermCamera => 'Aparat (zdjęcia)';

  @override
  String get helpPermCameraP =>
      'Do robienia zdjęć-złącz na życzenie; nigdy w tle.';

  @override
  String get helpPermPhotos => 'Biblioteka zdjęć (wybór)';

  @override
  String get helpPermPhotosP =>
      'Używane przy dodawaniu załączników zdjęć — tylko wybrane przez ciebie zdjęcia, bez pełnego skanowania.';

  @override
  String get helpPermNotif => 'Powiadomienia (harmonogram/leki)';

  @override
  String get helpPermNotifP =>
      'Lokalne przypomienia wyzwalane na urządzeniu — bez komunikacji sieciowej.';

  @override
  String get helpPermNetwork => 'Sieć (synchronizacja danych)';

  @override
  String get helpPermNetworkP =>
      'Komunikacja z chmurowym serwerem synchronizacji — dla synchronizacji i kopii E2EE.';

  @override
  String get helpPermBiometric => 'Biometria (Face ID / odcisk)';

  @override
  String get helpPermBiometricP =>
      'Wywołuje tylko systemowy monit biometryczny — aplikacja nie zbiera ani nie przechowuje danych odcisków czy twarzy, otrzymuje jedynie wynik zaliczono/nie; poświadczenie odblokowania leży w systemowym bezpiecznym magazynie.';

  @override
  String get helpPermFooter =>
      'To wszystkie uprawnienia, o które prosi aplikacja. Nigdy nie żądamy: kontaktów, lokalizacji w tle ani dostępu do schowka w tle.';

  @override
  String get helpDiscHealth => 'Karta zdrowia';

  @override
  String get helpDiscHealthP =>
      'Funkcje zdrowia jedynie zapisują, przypominają i archiwizują wizyty, leki i wyniki — bez porad medycznych, diagnoz czy leczenia. W sprawach zdrowotnych konsultuj się z lekarzem.';

  @override
  String get helpDiscSecurity => 'Bezpieczeństwo danych';

  @override
  String get helpDiscSecurityP =>
      'Dane chronione są szyfrowaniem E2EE. Chroń hasło główne i kod odzyskiwania — po utracie dane serwerowe są nieodzyskiwalne. Regularnie eksportuj kopie do bezpiecznego magazynu lokalnego.';

  @override
  String get helpDiscAvail => 'Dostępność usługi';

  @override
  String get helpDiscAvailP =>
      'Dane domyślnie żyją na urządzeniu; awaria chmury nie przeszkadza w zapisie i podglądzie. Odpowiedzialność za przestoje ograniczona jest do opłat z poprzednich 12 miesięcy.';

  @override
  String get helpDiscUser => 'Odpowiedzialność użytkownika';

  @override
  String get helpDiscUserP =>
      'Odpowiadasz za dokładność wprowadzanych danych; nie używaj aplikacji do przechowywania nielegalnych treści.';

  @override
  String get helpDiscScope => 'Zakres disclaimera';

  @override
  String get helpDiscScopeP =>
      'W granicach dozwolonych prawem nie odpowiadamy za straty pośrednie ani utracone zyski; utrata danych wskutek zgubionego hasła jest cechą E2EE i nie podlega odszkodowaniu.';

  @override
  String get helpDocBackupTitle => 'Kopie i eksport';

  @override
  String get helpDocBackupBody =>
      'Wszystkie dane można w każdej chwili wyeksportować do JSON/CSV na urządzeniu. Dane w chmurze są szyfrowane E2EE i nieczytelne dla serwera; pliki eksportu nie są szyfrowane — przechowuj je w bezpiecznym miejscu.';

  @override
  String get helpDocSubTitle => 'Subskrypcja i limit';

  @override
  String get helpDocSubBody =>
      'Wszystkie dane domyślnie na urządzeniu — aplikacja działa od razu; synchronizacja i kopie w chmurze wchodzą w skład subskrypcji hostingowej z poziomami pojemności. Sprawdź plan i użycie w Zarządzaj → Subskrypcja.';

  @override
  String storageRowsCountN(Object n) {
    return 'wpisów: $n';
  }

  @override
  String get consentGateTitle => 'Witamy w Abscondix';

  @override
  String get consentGatePrivacy => 'Najważniejsze z polityki prywatności';

  @override
  String get consentGateP1 =>
      'Zbieramy tylko e-mail (do rejestracji) i metadane użycia — treść danych jest szyfrowana na urządzeniu i nieczytelna dla serwera';

  @override
  String get consentGateP2 =>
      'Bez reklam, śledzenia, analityki firm trzecich i sprzedaży danych';

  @override
  String get consentGateP3 =>
      'Aplikacja zawiera kartę zdrowia (dane wrażliwe — przy pierwszym użyciu wymagana osobna zgoda)';

  @override
  String get consentGateWarn => 'Ważne';

  @override
  String get consentGateWarnBody =>
      'Hasło główne i 12-słowny kod odzyskiwania istnieją tylko u ciebie — po utracie dane w chmurze są nieodzyskiwalne (cecha E2EE). Koniecznie zarchiwizuj kod odzyskiwania.';

  @override
  String get consentGatePrivacyLink => 'Pełna polityka prywatności';

  @override
  String get consentGateTermsLink => 'Regulamin usługi';

  @override
  String get consentGateAgree => 'Zgadzam się, dalej';

  @override
  String get consentGateDisagree => 'Nie zgadzam się';

  @override
  String get consentGateDisagreeTitle => 'Wymagana zgoda';

  @override
  String get consentGateDisagreeBody =>
      'Abscondix wymaga poznania i akceptacji polityki prywatności oraz regulaminu. Możesz je przeglądać w Centrum pomocy.';

  @override
  String get consentGateDisagreeRetry => 'Przejrzyj ponownie';

  @override
  String get consentGateExit => 'Wyjdź z aplikacji';

  @override
  String get regConsentLabel =>
      'Przeczytałem(-am) i akceptuję regulamin oraz politykę prywatności oraz rozumiem, że E2EE oznacza: utrata hasła = nieodzyskiwalne dane w chmurze';

  @override
  String get healthConsentBarHint =>
      'Dane zdrowotne to wrażliwe dane osobowe, szyfrowane E2EE wyłącznie na urządzeniach i w szyfrowanej chmurze. Wszystkie wpisy możesz usunąć w dowolnym momencie.';

  @override
  String get healthConsentBarExpand => 'Zobacz pełną informację';

  @override
  String get regConsentRequired => 'Zaznacz pole zgody, aby kontynuować';

  @override
  String get fbEmailIntro =>
      'Problem lub sugestia? Napisz do nas. E-mail nie zależy od naszego serwera i działa nawet podczas awarii.';

  @override
  String get fbOpenMail => 'Otwórz aplikację e-mail';

  @override
  String get fbCopyAddress => 'Skopiuj adres';

  @override
  String get fbCopied => 'Skopiowano — wklej do swojej aplikacji e-mail';

  @override
  String get fbEmailNote =>
      'E-mail nie przechodzi przez nasze serwery. Zrzuty ekranu dołącz bezpośrednio w aplikacji.';

  @override
  String get fbMailSubject => 'Uwagi Abscondix';

  @override
  String get diagLogTile => 'Eksportuj dziennik diagnostyczny';

  @override
  String get diagLogIntro =>
      'Dzienniki diagnostyczne zawierają wyłącznie informacje techniczne (błędy, ślady stosu, nazwy modułów i znaczniki czasu) — żadnych twoich danych. Przechowywane lokalnie przez 30 dni. Dołącz wyeksportowany plik do e-maila z uwagami, aby pomóc nam zdiagnozować problem.';

  @override
  String get diagLogConfirm => 'Eksportuj';

  @override
  String get diagLogEmpty => 'Brak dzienników do wyeksportowania';

  @override
  String diagLogDone(String where) {
    return 'Wyeksportowano dziennik diagnostyczny: $where';
  }

  @override
  String get diagLogWhereShared =>
      'panel udostępniania (lokalizacja wybrana przy zapisie do Plików na iOS)';

  @override
  String get diagLogWhereDownload =>
      'pobranie przeglądarki (domyślny folder Pobrane)';

  @override
  String diagLogFailed(String error) {
    return 'Eksport nie powiódł się: $error';
  }

  @override
  String fbMailBody(String version, String platform, String language) {
    return 'Opisz problem lub sugestię:\n\n\n——\nWersja: $version\nPlatforma: $platform\nJęzyk: $language';
  }

  @override
  String entValidityLabel(String value) {
    return 'Ważność: $value';
  }

  @override
  String get entValidityPermanent => 'Bezterminowo';

  @override
  String entValidityUntil(String date) {
    return 'Do $date';
  }
}
