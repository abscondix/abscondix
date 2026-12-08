// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Abscondix';

  @override
  String get navLedger => 'Buchhaltung';

  @override
  String get navItems => 'Gegenstände';

  @override
  String get vltEmpty => 'Noch keine Zugangsdaten';

  @override
  String get vltSharedBadge => 'Familiengeteilt';

  @override
  String get vltSharedReadonly =>
      'Familiengeteilte Einträge sind schreibgeschützt; Kopieren funktioniert. Änderungen macht der Eigentümer (in der Familienfreigabe verwalten)';

  @override
  String sharedBadgeN(Object n, Object name) {
    return '$name +$n';
  }

  @override
  String get sharedBadgeOwner => 'von ';

  @override
  String get loadingCategories => 'Kategorien werden geladen…';

  @override
  String get shareTreeMemberHint =>
      'Einträge mit „Vom Eigentümer geteilt“ sind der Freigabeumfang des Gruppeneigentümers (gruppenweit); unten kannst du eigene Inhalte zum Teilen markieren';

  @override
  String get shareTreeReadOnlyHint =>
      'Nur-Lese-Mitglied: geteilte Bereiche sehen, aber nicht ändern';

  @override
  String shareScopeBulkOnTitle(Object name) {
    return '„$name“ teilen';
  }

  @override
  String get shareScopeBulkOnConfirm =>
      'Alle bestehenden Inhalte und künftigen Ergänzungen in diesem Bereich werden mit der Gruppe geteilt. Fortfahren?';

  @override
  String shareScopeBulkOffTitle(Object name) {
    return '„$name“ nicht mehr teilen';
  }

  @override
  String get shareScopeBulkOffConfirm =>
      'Alle Inhalte dieses Bereichs werden aus der Gruppe entfernt. Fortfahren?';

  @override
  String get vltAdd => 'Zugangsdaten hinzufügen';

  @override
  String get vltEdit => 'Zugangsdaten bearbeiten';

  @override
  String get vltSite => 'Seite (z. B. irgendein Shop)';

  @override
  String get vltUsername => 'Benutzername';

  @override
  String get vltPassword => 'Passwort';

  @override
  String get vltTypePassword => 'Passwort';

  @override
  String get vltTypeIdCard => 'Ausweisdokument';

  @override
  String get vltTypeTotp => '2FA';

  @override
  String get vltTypeBankCard => 'Bankkarte';

  @override
  String get vltTypeSshKey => 'SSH-Schlüssel';

  @override
  String get vltSiteIdCard => 'Dokumentname (z. B. Reisepass)';

  @override
  String get vltSiteTotp => 'Dienst';

  @override
  String get vltSiteBankCard => 'Bank';

  @override
  String get vltSiteSshKey => 'Zweck/Host';

  @override
  String get vltUserHolder => 'Name/Inhaber';

  @override
  String get vltUserSsh => 'Benutzername';

  @override
  String get vltFieldNumber => 'Dokumentnummer';

  @override
  String get vltFieldTotpSecret => 'TOTP-Geheimnis (Base32)';

  @override
  String get vltFieldCardNo => 'Kartennummer';

  @override
  String get vltFieldPrivateKey => 'Privater Schlüssel';

  @override
  String get vltValidUntil => 'Gültig bis';

  @override
  String get vltIssuer => 'Aussteller';

  @override
  String get vltCardType => 'Kartentyp (Debit/Kredit)';

  @override
  String get vltUrl => 'URL';

  @override
  String get vltNote => 'Notiz (optional)';

  @override
  String get vltGenerate => 'Generieren';

  @override
  String get vltCheckOne => 'Leak-Check';

  @override
  String get vltCheckAll => 'Alle prüfen';

  @override
  String get vltCheckNone => 'Keine Passwort-Einträge zu prüfen';

  @override
  String get vltSafe => 'In bekannten Leaks nicht gefunden';

  @override
  String get vltCopy => 'Passwort kopieren';

  @override
  String get vltSaved => 'Gespeichert';

  @override
  String get vltUpdated => 'Aktualisiert';

  @override
  String get vltLockedHint => 'Tresor gesperrt — Master-Passphrase eingeben';

  @override
  String get vltPlainWarning =>
      'E2EE aus: Passwörter liegen auf diesem Gerät im Klartext. Aktiviere E2EE unter Verwalten.';

  @override
  String vltPwnedCount(Object n) {
    return '$n Passwort/Passwörter in Leaks gefunden!';
  }

  @override
  String vltPwned(Object n) {
    return 'Kompromittiert ($n Vorkommen)';
  }

  @override
  String vltCopied(Object s) {
    return 'Kopiert — Zwischenablage löscht sich in $s Sek.';
  }

  @override
  String get vltTotpWaitSecret =>
      'Gib ein gültiges Geheimnis ein, um den Live-Code zu sehen';

  @override
  String get vltTotpCopied => 'Kopiert';

  @override
  String get vltHealthEntry => 'Tresor-Gesundheitscheck';

  @override
  String vltHealthProgress(Object n, Object m) {
    return 'Prüfe $n/$m …';
  }

  @override
  String vltCheckNetFail(Object n) {
    return '$n Prüfungen fehlgeschlagen (Netzwerk)';
  }

  @override
  String get schEmpty => 'Keine Termine';

  @override
  String get schAdd => 'Hinzufügen';

  @override
  String get schEdit => 'Termin bearbeiten';

  @override
  String get schTitle => 'Titel';

  @override
  String get schTitleRequired => 'Titel darf nicht leer sein';

  @override
  String get schNote => 'Notiz (optional)';

  @override
  String get schKind => 'Art';

  @override
  String get schKindTodo => 'Aufgabe';

  @override
  String get schKindEvent => 'Ereignis';

  @override
  String get schKindAnniversary => 'Jahrestag';

  @override
  String get schRepeat => 'Wiederholen';

  @override
  String get schRepeatLabel => 'Wiederholt sich';

  @override
  String get schRepNone => 'Nie';

  @override
  String get schRepDaily => 'Täglich';

  @override
  String get schRepWeekly => 'Wöchentlich';

  @override
  String get schRepMonthly => 'Monatlich';

  @override
  String get schRepYearly => 'Jährlich';

  @override
  String get schRemind => 'Erinnern (in der App)';

  @override
  String get schRemindOff => 'Aus';

  @override
  String schRemindAt(Object m) {
    return '$m Min. vorher';
  }

  @override
  String get schOverdue => 'Überfällig';

  @override
  String get schToday => 'Heute';

  @override
  String get schUpcoming => 'Bevorstehend';

  @override
  String get schDone => 'Fertig';

  @override
  String get schAllDay => 'Ganztägig';

  @override
  String schDatePick(Object d) {
    return 'Datum $d';
  }

  @override
  String schCountdown(Object d, Object h, Object m) {
    return 'in $d T. $h Std. $m Min.';
  }

  @override
  String schCountdownHm(Object h, Object m) {
    return 'in $h Std. $m Min.';
  }

  @override
  String schCountdownM(Object m) {
    return 'in $m Min.';
  }

  @override
  String schRemindTooClose(Object m) {
    return 'Erinnerungszeit ist bereits vorbei oder zu knapp (Vorlauf $m Min.) — keine Erinnerung gesetzt';
  }

  @override
  String get schNotifyFail =>
      'Erinnerung konnte nicht geplant werden (Benachrichtigungs-/Alarmberechtigungen prüfen)';

  @override
  String monthShort(Object m) {
    return '$m';
  }

  @override
  String schStartsAt(Object time) {
    return 'beginnt um $time';
  }

  @override
  String schStartsAtDay(Object date) {
    return 'am $date (ganztägig)';
  }

  @override
  String get navSchedule => 'Termine';

  @override
  String get navVault => 'Tresor';

  @override
  String get privacyFirstAsk =>
      'Einminütigen Datenschutz-Selbstcheck machen? (Verwalten → Datenschutz-Abwehr)';

  @override
  String get privacyFirstAskGo => 'Jetzt machen';

  @override
  String get privacyFirstAskLater => 'Später';

  @override
  String get navManage => 'Einstellungen';

  @override
  String get navHealth => 'Gesundheit';

  @override
  String get navDashboard => 'Übersicht';

  @override
  String get navToday => 'Heute';

  @override
  String get cmdPaletteHint => 'Einträge suchen… (Ctrl+K)';

  @override
  String get cmdActionsHeader => 'Befehle';

  @override
  String get cmdRecordsHeader => 'Einträge';

  @override
  String get cmdNoResult => 'Kein Treffer';

  @override
  String get cmdGoPrivacy => 'Daten & Sicherheit';

  @override
  String get cmdGoSovereignty =>
      'Datensouveränität (Export/Transfer/Papierkorb)';

  @override
  String get cmdGoCategory => 'Kategorie-Hub';

  @override
  String get paletteJumpGroup => 'Gehe zu';

  @override
  String get paletteDomainSub => 'Domäne';

  @override
  String get paletteSettingsSub => 'Einstellungen';

  @override
  String get insightEnable => 'Insight-Karten';

  @override
  String get insightEnableDesc =>
      'Lokale Regel-Engine (Daten verlassen dieses Gerät nie); standardmäßig aus — eingeschaltet erscheinen Treffer auf der Übersicht';

  @override
  String get insightParamDeficit => 'Defizit-Monate in Folge';

  @override
  String get insightParamShare => 'Anteil einer Kategorie %';

  @override
  String get insightParamPile => 'Überfällige Termine stapeln';

  @override
  String get insightParamMeds => 'Medikamente enden in Tagen';

  @override
  String get insightSaved => 'Gespeichert und angewandt';

  @override
  String get insightParamsTitle => 'Insight-Parameter';

  @override
  String insRuleDeficit(Object n, Object cur) {
    return '$cur ist seit $n Monaten im Defizit — prüfe deine Ausgabenstruktur';
  }

  @override
  String insRuleShare(Object cat, Object share) {
    return '„$cat“ macht $share% der Ausgaben dieses Monats aus — ziemlich konzentriert';
  }

  @override
  String insRuleWarranty(Object n) {
    return '$n Gegenstand/Gegenstände mit bald ablaufender Garantie — vorausplanen';
  }

  @override
  String insRuleBorrow(Object n) {
    return '$n verliehene(r) Gegenstand/Gegenstände mit fälliger oder überfälliger Rückgabe';
  }

  @override
  String insRulePile(Object n) {
    return '$n überfällige(r) Termin(e) — aufräumen oder verschieben';
  }

  @override
  String insRuleMeds(Object n, Object days) {
    return '$n Medikationsplan/-pläne enden innerhalb von $days Tagen';
  }

  @override
  String get accountsSectionTitle => 'Konten';

  @override
  String get sectionBooks => 'Bücher';

  @override
  String get newBook => 'Neues Buch';

  @override
  String get newBookHint => 'z. B. Erstattungen, Reisen';

  @override
  String get sectionCategories => 'Kategorien';

  @override
  String get kindExpense => 'Ausgabe';

  @override
  String get kindIncome => 'Einnahme';

  @override
  String categoryWithKind(Object name, Object kind) {
    return '$name ($kind)';
  }

  @override
  String addSubOf(Object name) {
    return 'Unterkategorie von „$name“ hinzufügen';
  }

  @override
  String newSubUnder(Object name) {
    return 'Unterkategorie unter „$name“ anlegen';
  }

  @override
  String get newTopCategory => 'Neue Hauptkategorie';

  @override
  String get categoryNameHint => 'Kategoriename';

  @override
  String get nameHint => 'Name';

  @override
  String get renameCategory => 'Kategorie umbenennen';

  @override
  String get rename => 'Umbenennen';

  @override
  String get bookDeleteEntry => 'Buch löschen';

  @override
  String get bookDeleteConfirm =>
      'Dieses Buch löschen? Transaktionen darin bleiben (weiter unter „Alle“ sichtbar); das Buch kann aus dem Papierkorb wiederhergestellt werden.';

  @override
  String get disableKeepHistory => 'Deaktivieren (Historie bleibt)';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get confirm => 'OK';

  @override
  String get done => 'Fertig';

  @override
  String get next => 'Weiter';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get exportTitle => 'Daten exportieren';

  @override
  String get exportEntry => 'Daten exportieren';

  @override
  String get exportEntrySub =>
      'Vollständiges JSON-Backup / Buchhaltungs-CSV, vollständig offline';

  @override
  String get exportAuditEntry => 'Export-Audit';

  @override
  String get exportAuditEntrySub =>
      'Lokale Spur der Daten, die dieses Gerät verlassen';

  @override
  String get exportStepRange => '1. Umfang';

  @override
  String get exportDomainLedger => 'Buchhaltung';

  @override
  String get exportDomainLedgerSub =>
      'Bücher, Kategorien, alle Transaktionen (inkl. Umbuchungen/Korrekturen)';

  @override
  String get exportDomainItems => 'Gegenstände';

  @override
  String get exportDomainItemsSub =>
      'Gegenstände, Ereignisse, Gegenstandskategorien';

  @override
  String get exportDomainAccounts => 'Konten';

  @override
  String get exportDomainSchedule => 'Termine';

  @override
  String get exportDomainHealth => 'Gesundheit';

  @override
  String get exportDomainVault => 'Tresor';

  @override
  String get exportDomainVaultSub =>
      'Zugangsdaten sind sensibel: werden im Klartext exportiert, Datei sicher aufbewahren';

  @override
  String get exportDomainChecklists => 'Checklisten';

  @override
  String get exportDomainPlaceFavs => 'Lieblingsorte';

  @override
  String get exportDomainNotes => 'Schnellnotizen';

  @override
  String get exportDomainAlbum => 'Album';

  @override
  String get exportPackModeTitle => 'Paketinhalt';

  @override
  String get exportPackModeFull => 'Vollpaket (empfohlen)';

  @override
  String get exportPackModeFullSub =>
      'Daten + Foto-/Anhangsdateien, mit offline lesbarem Bericht im Zip';

  @override
  String get exportPackModeDataOnly => 'Nur Daten';

  @override
  String get exportPackModeDataOnlySub =>
      'Nur Zeilen, ohne Fotos/Anhänge (kleiner)';

  @override
  String get exportVaultConfirmTitle => 'Tresor exportieren?';

  @override
  String get exportVaultConfirmBody =>
      'Zugangsdaten im Export sind Klartext — jeder mit der Datei kann sie lesen. Einschließen?';

  @override
  String get exportXlsxDomainNote =>
      'Excel unterstützt nur Buchhaltung und Gegenstände; andere Bereiche werden übersprungen';

  @override
  String get exportXlsxNoDomain =>
      'Excel unterstützt nur Buchhaltung und Gegenstände — wähle mindestens eines';

  @override
  String get exportTimeRange => 'Zeitraum';

  @override
  String get exportAllTime => 'Gesamter Zeitraum';

  @override
  String get exportCustomRange => 'Benutzerdefinierter Zeitraum';

  @override
  String get exportRangeLedgerOnly =>
      'Der Zeitfilter gilt nur für Buchhaltungstransaktionen';

  @override
  String get exportRangeRequired => 'Wähle zuerst einen Zeitraum';

  @override
  String get exportFrom => 'Von Datum';

  @override
  String get exportTo => 'Bis Datum';

  @override
  String get exportStepFormat => '2. Format';

  @override
  String get exportFormatJson => 'Datenpaket (Zip-Vollbackup)';

  @override
  String get exportFormatJsonSub =>
      'Daten + Fotos/Anhänge und ein lesbarer Bericht; im Import vollständig wiederherstellbar';

  @override
  String get exportFormatCsv => 'CSV (Buchhaltung, portabel)';

  @override
  String get exportFormatCsvSub =>
      'Einnahmen-/Ausgaben-Zeilen, lesbar für den Rechnungs-Import';

  @override
  String get exportCsvLedgerOnly =>
      'CSV exportiert nur die Buchhaltung (Umbuchungen/Korrekturen als nicht gezählte Zeilen)';

  @override
  String get exportFormatXlsx => 'Excel vollständig (.xlsx)';

  @override
  String get exportFormatXlsxSub =>
      'Eine Datei, mehrere Blätter: Buchhaltung/Bücher/Kategorien/Konten/Gegenstände — lesbar & re-importierbar';

  @override
  String get exportXlsxRangeNote =>
      'Der Zeitraum gilt nur für das Buchhaltungsblatt; andere Blätter sind immer vollständig.';

  @override
  String exportRangePrecisionNote(Object tz) {
    return 'Sekundengenau, interpretiert in deiner lokalen Zeitzone ($tz)';
  }

  @override
  String get exportDeleteOne => 'Diesen Eintrag löschen';

  @override
  String get backupFileLabel => 'Abscondix-Backup (json/xlsx)';

  @override
  String get importBackupTab => 'Abscondix-Backup importieren';

  @override
  String get importExternalTab => 'Externe Rechnungen importieren';

  @override
  String get importZipTitle => 'Abscondix-Datenpaket (Zip)';

  @override
  String get importZipModeFull => 'Vollpaket';

  @override
  String get importZipModeDataOnly => 'Nur Daten';

  @override
  String importZipDomainsN(int n) {
    return '$n Bereiche';
  }

  @override
  String importZipFilesN(int n) {
    return '$n Anhänge';
  }

  @override
  String get importZipAllNote =>
      'Stellt alle Bereiche im Paket wieder her (Merge-Semantik: nur einfügen oder aktualisieren, löscht niemals lokale Daten).';

  @override
  String get pickBackupFile => 'Backup-Datei wählen (.zip / .json / .xlsx)';

  @override
  String get pickBackupHint =>
      'Datenpaket (zip) / JSON / Excel aus Verwalten → Daten exportieren. Erst die Datei wählen, dann was wiederhergestellt wird.';

  @override
  String get importPickDomains => 'Wähle, was importiert werden soll';

  @override
  String get domainLedgerSubJ =>
      'Bücher, Kategorien, alle Transaktionen (inkl. Umbuchungen/Korrekturen)';

  @override
  String get domainLedgerSubX =>
      'Bücher, Kategorien + Buchhaltungsblatt (Transaktionen gehen über die Vorschau)';

  @override
  String get importApply => 'Wiederherstellung starten';

  @override
  String get importBackupNote =>
      'Merge-Semantik: gleichnamige Zeilen werden nach neuestem updated_at aufgelöst; nichts Bestehendes wird gelöscht.';

  @override
  String get externalOnlyLedger =>
      'Externe Quellen unterstützen nur Buchhaltungsrechnungen (für Gegenstände/Konten das Abscondix-Backup nutzen)';

  @override
  String get xlsxLedgerSheetBad =>
      'Buchhaltungsblatt unlesbar (unvollständige Kopfzeile)';

  @override
  String xlsxMergedSummary(Object merged, Object skipped) {
    return 'Gegenstände/Konten/Bücher/Kategorien zusammengeführt: $merged geschrieben, $skipped unverändert';
  }

  @override
  String get fbTitle => 'Fehler melden / Feedback';

  @override
  String get helpDocs => 'Dokumentation';

  @override
  String get apkDlTitle => 'APK herunterladen';

  @override
  String get apkDlQrHint => 'Mit anderem Gerät scannen zum Herunterladen';

  @override
  String get helpCheckUpdate => 'Update / APK herunterladen';

  @override
  String get helpFeedback => 'Fehler melden / Feedback';

  @override
  String get helpAbout => 'Über';

  @override
  String get helpPrivacy => 'Datenschutzerklärung';

  @override
  String get termsTitle => 'Nutzungsbedingungen';

  @override
  String get termsSec1Title => '1. Art des Dienstes';

  @override
  String get termsSec1Body =>
      'Abscondix bietet Werkzeuge zur persönlichen und familiären Verwaltung von Haushaltsbuch, Inventar, Gesundheit und mehr. Deine Daten bleiben standardmäßig auf deinem Gerät; wenn du die Synchronisierung aktivierst, werden sie Ende-zu-Ende-verschlüsselt auf den von dir verbundenen Server hochgeladen, den der Server nicht entschlüsseln kann.';

  @override
  String get termsSec2Title => '2. Konto und Sicherheit';

  @override
  String get termsSec2Body =>
      'Konten werden per E-Mail registriert. Die Master-Passphrase ist der einzige Schlüssel zu deinen Daten: Sie verlässt dein Gerät nie und kann von uns nicht wiederhergestellt werden. Gehst du sie ohne nutzbaren Wiederherstellungscode verloren, können deine verschlüsselten Daten nicht wiederhergestellt werden — das ist die Folge der Ende-zu-Ende-Verschlüsselung. Bewahre Passphrase und Wiederherstellungscodes sicher auf.';

  @override
  String get termsSec3Title => '3. Dein Verhalten';

  @override
  String get termsSec3Body =>
      'Du verpflichtest dich, den Dienst rechtmäßig zu nutzen und keine rechtswidrigen Informationen zu speichern oder zu verbreiten. Du bist für die gespeicherten Inhalte und deren Rechtmäßigkeit verantwortlich; die App ist ein Aufzeichnungswerkzeug.';

  @override
  String get termsSec4Title => '4. Geistiges Eigentum';

  @override
  String get termsSec4Body =>
      'Die Software und die zugehörigen Rechte gehören dem Entwickler. Open-Source-Teile folgen ihren jeweiligen Lizenzen. Deine gespeicherten Inhalte gehören dir; wir erheben keine Rechte daran.';

  @override
  String get termsSec5Title => '5. Daten und Backup';

  @override
  String get termsSec5Body =>
      'Deine Daten gehören dir und können jederzeit aus der App exportiert werden. Regelmäßige Backups werden empfohlen. Soweit gesetzlich zulässig, haften wir nicht für Datenverluste durch Geräteverlust, Systemausfälle oder verlorene Passphrasen.';

  @override
  String get termsSec6Title => '6. Haftungsausschluss';

  @override
  String get termsSec6Body =>
      'Der Dienst wird „wie besehen\" bereitgestellt. Aufzeichnungen und Erinnerungen im Gesundheitsbereich dienen nur der Ordnung von Informationen und stellen keine medizinische Beratung oder Diagnose dar — konsultiere für Gesundheitsentscheidungen Fachärzte. Im gesetzlich zulässigen Umfang haften wir nicht für indirekte Schäden.';

  @override
  String get termsSec7Title => '7. Änderungen und Beendigung';

  @override
  String get termsSec7Body =>
      'Der Dienst kann sich im Laufe der Entwicklung ändern oder eingestellt werden. Bei Einstellung des gehosteten Dienstes benachrichtigen wir dich rechtzeitig und stellen einen Exportweg bereit; du kannst jederzeit auf einen selbst gehosteten Server wechseln.';

  @override
  String get termsSec8Title => '8. Anwendbares Recht und Kontakt';

  @override
  String get termsSec8Body =>
      'Diese Bedingungen unterliegen dem anwendbaren Recht. Fragen zu den Bedingungen oder zum Dienst richte an support@abscondix.com.';

  @override
  String get helpLicenses => 'Open-Source-Lizenzen';

  @override
  String get helpChecking => 'Suche nach Updates…';

  @override
  String get iosUpdateHint =>
      'In-App-Updates sind auf iOS noch nicht verfügbar. In der Entwicklung: vom Mac neu installieren. Nach der Veröffentlichung im App Store kommen Updates über den Store.';

  @override
  String get iosUpdateGoStore => 'Im App Store öffnen';

  @override
  String get updStart => 'Download starten';

  @override
  String get updBrowserDownload => 'Im Browser herunterladen';

  @override
  String get updLater => 'Später';

  @override
  String get updCancelDl => 'Abbrechen';

  @override
  String get updDownloading => 'Wird geladen';

  @override
  String get updVerifying => 'Prüfe… (SHA256)';

  @override
  String get updReady =>
      'Download abgeschlossen & geprüft, bereit zur Installation';

  @override
  String get updInstall => 'Installieren';

  @override
  String get updNeedGrant =>
      'Erlaube zuerst Installationen aus dieser App (Systemeinstellungen, nur einmal), dann zurückkommen und „Installieren“ tippen';

  @override
  String get updGoSettings => 'Einstellungen öffnen';

  @override
  String get updVerifyFail =>
      'Prüfsumme falsch (SHA256); Datei gelöscht, später erneut versuchen';

  @override
  String get updNoSha =>
      'Server hat keine Prüfsumme (SHA256) geliefert; Installation verweigert';

  @override
  String updDownloadFail(Object reason) {
    return 'Download fehlgeschlagen: $reason';
  }

  @override
  String get updWebHint =>
      'Browser zum Download geöffnet; danach manuell installieren';

  @override
  String helpUpdateAvailable(Object version) {
    return 'Neue Version $version verfügbar';
  }

  @override
  String helpUpdateUpToDate(Object version) {
    return 'Du bist aktuell ($version)';
  }

  @override
  String get helpUpdateNotes => 'Versionshinweise';

  @override
  String get helpUpdateNoInfo =>
      'Update-Prüfung gerade nicht möglich, später erneut';

  @override
  String get helpUpdateNoServer =>
      'Server noch nicht konfiguriert (zuerst Verwalten → Konto)';

  @override
  String helpUpdateFetchFail(Object base) {
    return 'Versionsinfo von $base nicht abrufbar, später erneut versuchen';
  }

  @override
  String helpCurrentVersion(Object version) {
    return 'Aktuelle Version: $version';
  }

  @override
  String helpLatestVersion(Object version) {
    return 'Neueste Version: $version (Installer)';
  }

  @override
  String helpApkVersion(Object version) {
    return 'Installer-Version: $version';
  }

  @override
  String get helpLocalNewer =>
      'Aktuelle Version ist neuer als der Installer (Lokal- oder Beta-Build — kein Download nötig)';

  @override
  String get aboutTitle => 'Über';

  @override
  String get aboutAppName => 'Abscondix';

  @override
  String get aboutVersion => 'Version';

  @override
  String get aboutBuild => 'Build';

  @override
  String get aboutServer => 'Server';

  @override
  String get aboutE2ee => 'Ende-zu-Ende-Verschlüsselung';

  @override
  String get aboutE2eeOn => 'Aktiviert';

  @override
  String get aboutE2eeOff => 'Nicht aktiviert';

  @override
  String get helpDocIntroTitle => 'Erste Schritte';

  @override
  String get helpDocIntroBody =>
      'Sofort einsatzbereit; Daten bleiben standardmäßig nur auf diesem Gerät. Tabs: Buchhaltung / Gegenstände / Gesundheit / Termine / Verwalten. Das + rechts unten erfasst eine Transaktion; die Badges fügen Gegenstände, Gesundheitsdaten und Termine hinzu.';

  @override
  String get helpDocLedgerTitle => 'Buchhaltung';

  @override
  String get helpDocLedgerBody =>
      'Mehrere Bücher, zweistufige Kategorien, Einnahme/Ausgabe/Umbuchung/Eröffnung/Korrektur. CSV-Import von Alipay/WeChat/Qianji/SuiShouJi/JD; Belege per OCR scannen. Beträge centgenau, Historie nur-anhängend.';

  @override
  String get helpDocItemsTitle => 'Gegenstände';

  @override
  String get helpDocItemsBody =>
      'Physische und digitale Gegenstände: Kategorienbaum, Ortsverzeichnis, Garantie-/Versicherungserinnerungen, Abo-Erkennung; Fotos synchronisieren Ende-zu-Ende-verschlüsselt.';

  @override
  String get helpDocHealthTitle => 'Gesundheitsdaten';

  @override
  String get helpDocHealthBody =>
      'Besuche, Check-ups, Medikamente, Messwerte; Ausweisfotos und Folgetermin-Verknüpfung. Beim ersten Einsatz ist eine Zustimmung nötig.';

  @override
  String get helpDocScheduleTitle => 'Termine & Erinnerungen';

  @override
  String get helpDocScheduleBody =>
      'Listenansicht (überfällig/heute/bevorstehend/erledigt), Wiederholungsregeln, Erledigungs-Check-in und Push-Benachrichtigungen (Ton optional).';

  @override
  String get helpDocVaultTitle => 'Tresor';

  @override
  String get helpDocVaultBody =>
      'Passwörter, Ausweise, TOTP-Codes, Bankkarten, SSH-Schlüssel; TOTP wird auf dem Gerät berechnet, Geheimnisse verlassen es nie.';

  @override
  String get helpDocAccountsTitle => 'Konten & Währungen';

  @override
  String get helpDocAccountsBody =>
      'Konten und Währungen verwalten: Umbuchungen, Saldo-Snapshots, Umrechnung; Beträge in der kleinsten Währungseinheit.';

  @override
  String get helpDocSyncTitle => 'Sync & Ende-zu-Ende-Verschlüsselung';

  @override
  String get helpDocSyncBody =>
      'Standardmäßig offline. Mit E2EE bleibt alles Hochgeladene verschlüsselt (der Server sieht nie Klartext). Bewahre Master-Passphrase und 12-Wörter-Wiederherstellungscode sicher auf; der Code setzt eine verlorene Passphrase zurück.';

  @override
  String get helpDocFamilyTitle => 'Familienfreigabe & Datensouveränität';

  @override
  String get helpDocFamilyBody =>
      'Familiengruppe erstellen und Bücher, Gegenstände, Termine und Fotos nach gesamtem Bereich/Kategorie/Einzelitem teilen. Export, Import, Papierkorb und Audit unter Verwalten → Daten.';

  @override
  String get helpPrivIntroTitle => 'Grundsätze';

  @override
  String get helpPrivIntroBody =>
      'Abscondix folgt Datenminimierung und Privacy First: nichts Unnötiges erheben, möglichst auf dem Gerät verarbeiten.';

  @override
  String get helpPrivCollectTitle => 'Was wir erheben';

  @override
  String get helpPrivCollectBody =>
      'Nur wenn du dich aktiv registrierst und Sync aktivierst, wird Ende-zu-Ende-verschlüsselter Chiffretext zum offiziellen Server hochgeladen; der Server kann ihn nicht entschlüsseln. Keine Analyse- oder Werbe-SDKs von Drittanbietern.';

  @override
  String get helpPrivLocalTitle => 'Lokale Daten';

  @override
  String get helpPrivLocalBody =>
      'Daten liegen in einer lokalen Datenbank, verschlüsselt bei aktivierter Vollverschlüsselung. Export oder Löschen jederzeit unter Daten.';

  @override
  String get helpPrivCloudTitle => 'Cloud & Konto';

  @override
  String get helpPrivCloudBody =>
      'Konto-Token und Master-Passwort identifizieren das Konto und entschlüsseln Daten; das Passwort verlässt das Gerät nie (Schlüssel lokal abgeleitet). Feedback (Text + Screenshots) geht nur bei Absenden an den Server-Administrator — ohne Drittanbieter-E-Mail. Feedback-E-Mails werden nur dann vom Support-Postfach empfangen, wenn du sie selbst sendest — sie laufen nicht über den Synchronisationsserver.';

  @override
  String get helpPrivThirdTitle => 'Dritte & Teilen';

  @override
  String get helpPrivThirdBody =>
      'Wir verkaufen oder teilen deine Daten nie mit Dritten; Familienfreigabe sehen nur Mitglieder der Gruppe, der du beigetreten bist.';

  @override
  String get helpPrivOcrTitle => 'Feedback zur Erkennungsqualität';

  @override
  String get helpPrivOcrBody =>
      'Die Fotoerkennung läuft auf deinem Gerät; erkannte Inhalte werden nie automatisch hochgeladen. Wenn du aktiv eine Feedback-E-Mail über „Ungenau? Uns verbessern helfen\" sendest, wird deren Inhalt (inklusive von dir angehängter Belegfotos) ausschließlich zur Verbesserung des Erkennungsalgorithmus gelesen. Du kannst Anhänge vor dem Senden prüfen oder entfernen.';

  @override
  String get helpPrivRightsTitle => 'Deine Rechte';

  @override
  String get helpPrivRightsBody =>
      'Du kannst deine Daten jederzeit exportieren, bearbeiten oder löschen sowie dein Konto löschen (Serverdaten werden ebenfalls gelöscht).';

  @override
  String get helpPrivContactTitle => 'Kontakt';

  @override
  String get helpPrivContactBody =>
      'Für Datenschutzfragen erreiche uns über den Eintrag „Feedback“.';

  @override
  String get exportRun => 'Exportieren';

  @override
  String get exportReadyHint =>
      'Klicke auf Exportieren, um eine lokale Datei zu erzeugen';

  @override
  String get exportDone => 'Export abgeschlossen';

  @override
  String get exportFileName => 'Datei';

  @override
  String get exportFileSize => 'Größe';

  @override
  String get exportRowCount => 'Zeilen';

  @override
  String get exportSavedTo => 'Gespeichert unter';

  @override
  String get exportJsonNote =>
      'Das Datenpaket ist ein Vollbackup: alle Felder und vorläufig gelöschte Einträge, nach dem Entpacken einsehbar und jederzeit über den Import wiederherstellbar.';

  @override
  String get exportCsvNote =>
      'CSV ist portabel: nur Einnahmen-/Ausgaben-Zeilen sind re-importierbar; Umbuchungs-/Korrekturzeilen sind nur zur Ansicht. Für ein Vollbackup JSON nutzen.';

  @override
  String get exportAuditNote =>
      'Dieser Export wurde im lokalen Audit-Log vermerkt (Verwalten → Export-Audit).';

  @override
  String get exportAuditTitle => 'Export-Audit';

  @override
  String get exportAuditEmpty => 'Noch keine Datenausgangs-Einträge';

  @override
  String get exportClearAudit => 'Alle Einträge löschen';

  @override
  String get exportClearConfirm => 'Alle Export-Audit-Einträge löschen?';

  @override
  String get e2eeOn => 'Aktiviert';

  @override
  String get e2eeEnableBtn => 'Master-Passphrase festlegen & aktivieren';

  @override
  String get e2eeChangePassBtn => 'Passphrase ändern';

  @override
  String get accRecoveryEntry => 'Wiederherstellungscode';

  @override
  String get accNewDeviceLogin => 'Auf neuem Gerät anmelden';

  @override
  String get accRecoveryStatus => 'Wiederherstellungscode';

  @override
  String get accRecoveryOn => 'Erstellt';

  @override
  String get accRecoveryOnHint =>
      'Erstellt — nicht anzeigbar; tippen zum Neuerstellen';

  @override
  String get accRecoveryCannotView =>
      'Der Wiederherstellungscode wird nur einmal bei der Erzeugung angezeigt. Der Server speichert nur den verschlüsselten Umschlag, daher kann kein Gerät — auch nicht das erzeugende — die Wörter erneut zeigen.';

  @override
  String get accRecoveryOff => 'Nicht erstellt';

  @override
  String get accRecoveryOffHint =>
      'Noch kein Wiederherstellungscode. Ohne ihn ist eine verlorene Master-Passphrase unwiederbringlich — jetzt einen erstellen.';

  @override
  String get accRecoveryGenerate => 'Wiederherstellungscode erstellen';

  @override
  String get accRecoveryRegenerate => 'Wiederherstellungscode neu erstellen';

  @override
  String get accRecoveryRegenConfirm =>
      'Neuerstellen erklärt den alten Code sofort ungültig. Fortfahren?';

  @override
  String get accRecoveryTitle => 'Wiederherstellungscode (notieren)';

  @override
  String get accRecoveryHint =>
      'Der Code wird nur einmal angezeigt. Schreibe ihn auf und bewahre ihn sicher auf; er rettet deine Daten bei verlorener Passphrase.';

  @override
  String get accRecoveryCopy => 'Kopieren';

  @override
  String get accRecoveryCopied => 'Kopiert';

  @override
  String get accRecoveryDone => 'Habe ich notiert';

  @override
  String get accRecoveryVerify => 'Abschrift prüfen';

  @override
  String get accRecoveryVerifyTitle => 'Wiederherstellungscode prüfen';

  @override
  String get accRecoveryVerifyHint =>
      'Gib die 12 Wörter der Reihe nach erneut ein; optional, nur zur Bestätigung deiner Abschrift.';

  @override
  String get accRecoveryVerifyOk => 'Wiederherstellungscode bestätigt';

  @override
  String get accRecoveryVerifyFail =>
      'Code stimmt nicht überein — prüfen und erneut versuchen';

  @override
  String get accRecoveryUse => 'Mit Wiederherstellungscode wiederherstellen';

  @override
  String get accRecoveryUseHint =>
      'Gib die 12 Wörter ein und setze eine neue Master-Passphrase.';

  @override
  String get accRecoveryCodeLabel => 'Wiederherstellungscode (12 Wörter)';

  @override
  String get accRecoveryNewPass => 'Neue Master-Passphrase (mind. 8 Zeichen)';

  @override
  String get accRecoveryNewPassConfirm => 'Neue Passphrase bestätigen';

  @override
  String get accRecoveryPassMismatch =>
      'Die beiden Passphrasen stimmen nicht überein';

  @override
  String get accRecoveryRestored =>
      'Wiederhergestellt — neue Master-Passphrase gesetzt';

  @override
  String get accRecoveryNeedPass =>
      'Gib deine aktuelle Master-Passphrase ein, um einen Wiederherstellungscode zu erzeugen';

  @override
  String get accRecoveryUploadWarn =>
      'Code wurde nicht zum Server hochgeladen; über Konto erneut versuchen.';

  @override
  String get e2eePassLabel => 'Master-Passphrase (mind. 8 Zeichen)';

  @override
  String get e2eeNewPassLabel => 'Neue Passphrase (mind. 8 Zeichen)';

  @override
  String get e2eeOldPassLabel => 'Aktuelle Passphrase';

  @override
  String get e2eePassConfirmLabel => 'Zur Bestätigung wiederholen';

  @override
  String get e2eeEnableDesc =>
      'Nach der Aktivierung speichert der Server nur Chiffretext und Synchron-Metadaten (Zeitstempel / Soft-Delete-Flags) — keine Inhalte. Beim Aktivieren wird ein 12-Wörter-Wiederherstellungscode erzeugt; schreibe ihn auf. Eine verlorene Passphrase lässt sich damit zurücksetzen.';

  @override
  String get e2eePassChanged =>
      'Passphrase geändert (Daten werden nicht neu verschlüsselt; Umschlag neu versiegelt)';

  @override
  String get syncE2eeKeyMissing =>
      'E2EE-Schlüssel nicht verfügbar — zuerst wiederherstellen';

  @override
  String get syncPlaintextDisabled =>
      'Klartext-Sync ist deaktiviert: aktiviere zuerst unten E2EE und synchronisiere dann (Daten werden Ende-zu-Ende-verschlüsselt)';

  @override
  String get bkNeedKeyTitle => 'Verschlüsselung wiederherstellen';

  @override
  String get bkNeedKeyBody =>
      'Zum Entschlüsseln des Cloud-Backups wird der E2EE-Schlüssel benötigt. Gib die Master-Passphrase ein (nur auf diesem Gerät genutzt, niemals hochgeladen).';

  @override
  String get manageGroupLedger => 'Buchhaltung';

  @override
  String get dataImportTitle => 'Importieren';

  @override
  String get dataImportTile => 'Daten importieren';

  @override
  String get dataImportSub =>
      'Abscondix-Datenbank (JSON/ZIP/XLSX) — Backup-Wiederherstellung & Migration';

  @override
  String get dataExportTitle => 'Exportieren';

  @override
  String get accQuotaManage => 'Tarif & Speicher';

  @override
  String get accStatusServer => 'Server';

  @override
  String get accStatusUser => 'Benutzer';

  @override
  String get accStatusSync => 'Sync';

  @override
  String get accStatusE2ee => 'Verschlüsselung';

  @override
  String get accE2eeMismatch =>
      'Einige verschlüsselte Daten können nicht entschlüsselt werden';

  @override
  String accE2eeMismatchHint(Object n) {
    return '$n Zeile(n) auf dem Server lassen sich mit dem Schlüssel dieses Geräts nicht entschlüsseln. Zwei Möglichkeiten: ① dieses Gerät ist neu, oder du hast die Master-Passphrase auf einem anderen Gerät geändert — tippe unten auf „Mit Master-Passphrase entsperren“; ② es sind Alt-Zeilen, verschlüsselt mit einer früheren Passphrase — keine Passphrase kann sie entschlüsseln (der Rest deiner Daten ist unberührt); tippe „Alt-Zeilen ignorieren“ zum Ausblenden.';
  }

  @override
  String get accE2eeRecoverBtn => 'Mit Passwort entsperren';

  @override
  String get accE2eeRecoverTitle => 'Master-Passwort eingeben';

  @override
  String get accE2eeRecoverHint =>
      'Gib die Master-Passphrase dieses Kontos ein (die beim ersten Aktivieren der Verschlüsselung gesetzte). Dieses Gerät erzeugt seinen Entschlüsselungsschlüssel neu; kann der lokale Schlüssel nicht verwendet werden, wird automatisch der auf dem Server gespeicherte Schlüssel-Umschlag genutzt.';

  @override
  String get accE2eeRecoverDone => 'Entsperrt, synchronisiere…';

  @override
  String get accStatusTier => 'Stufe';

  @override
  String get accStatusUsage => 'Gesamtnutzung';

  @override
  String get accStatusQuota => 'Kontingent';

  @override
  String get entQuotaUnlimited => 'Unbegrenzt';

  @override
  String entQuotaGb(Object gb) {
    return '$gb GB';
  }

  @override
  String get e2eeEnabledToast => 'Ende-zu-Ende-Verschlüsselung aktiviert';

  @override
  String get entSection => 'Mitgliedschaft & Kontingent';

  @override
  String get entTierFree => 'Gratis';

  @override
  String get entTierPro => 'Pro';

  @override
  String get entTierFounder => 'Gründer';

  @override
  String entQuotaLabel(Object gb) {
    return 'Speicherkapazität: $gb GB';
  }

  @override
  String get entRestore => 'Kauf wiederherstellen';

  @override
  String get entReceiptLabel => 'Web-Beleg (base64-Ticket)';

  @override
  String get entRestored => 'Wiederhergestellt';

  @override
  String get entEditQuota => 'Kontingent anpassen';

  @override
  String get entEditQuotaHint =>
      'Eigenes Speicherkapazitäts-Limit setzen (ganze GB; leer zum Aufheben). Verschlüsselte Einträge, Fotos und Backups zählen zusammen.';

  @override
  String get entQuotaGbLabel => 'Kontingent (GB)';

  @override
  String get entQuotaReset => 'Auf Standard zurücksetzen';

  @override
  String get entPrivacyPromise =>
      'Export, Verschlüsselung und Löschen sind für immer kostenlos — Datenschutz-Grundlagen stehen nie hinter einer Paywall.';

  @override
  String get bkSection => 'Cloud-Backup (E2EE)';

  @override
  String get bkAuto => 'Automatische Sicherung (täglich)';

  @override
  String get bkNever => 'Noch nie gesichert';

  @override
  String bkLast(Object time) {
    return 'Letzte Sicherung: $time';
  }

  @override
  String get bkBackupNow => 'Jetzt sichern';

  @override
  String get bkRestore => 'Aus Sicherung wiederherstellen…';

  @override
  String get bkPrivacyNote =>
      'Backups werden Ende-zu-Ende-verschlüsselt hochgeladen; der Server sieht nur Chiffretext. Die Wiederherstellung ist nie kontingentbegrenzt.';

  @override
  String bkDone(Object kb, Object pruned) {
    return 'Backup fertig: $kb KB ($pruned alte Versionen entfernt)';
  }

  @override
  String get bkQuotaTitle => 'Speicherkapazität voll';

  @override
  String bkQuotaBody(Object quota, Object used) {
    return 'Kontingent $quota GB, belegt $used GB (Einträge/Fotos/Backups zusammen). Upgrade deinen Plan oder passe dein Limit in der Mitgliedschaft an.';
  }

  @override
  String get bkQuotaGoEnt => 'Zur Mitgliedschaft';

  @override
  String get bkNoVersions => 'Noch keine Versionen auf dem Server';

  @override
  String get bkPickVersion => 'Wähle eine Version zum Wiederherstellen';

  @override
  String get bkRestoreConfirmTitle => 'Sicherung wiederherstellen?';

  @override
  String get bkRestoreConfirmBody =>
      'Backup-Inhalte werden in die lokale DB gemergt (nichts wird gelöscht; gleichnamige Zeilen nach neuestem updated_at).';

  @override
  String bkRestored(Object n) {
    return 'Wiederherstellung fertig: $n Zeilen eingefügt/aktualisiert';
  }

  @override
  String get pvSection => 'Datenschutz-Abwehr';

  @override
  String get pvBreachTitle => 'E-Mail-Leak-Check (HIBP)';

  @override
  String get pvBreachDesc =>
      'Leak-Prüfungen gehen direkt an haveibeenpwned.com (BYOK: dein eigener API-Schlüssel) — der Abscondix-Server sieht sie nie. Nur manuell, kein Hintergrund-Polling.';

  @override
  String get pvKeyOn =>
      'API-Schlüssel konfiguriert (Abfragen gehen direkt an HIBP)';

  @override
  String get pvKeyOff => 'Kein HIBP-API-Schlüssel — Leak-Check nicht verfügbar';

  @override
  String get pvKeyLabel => 'HIBP-API-Schlüssel';

  @override
  String get pvKeySave => 'Speichern';

  @override
  String get pvKeyClear => 'Leeren';

  @override
  String get pvKeyHint =>
      'Schlüssel unter haveibeenpwned.com/API/Key (Abo ab 3,95 \$/Monat); wird nur im sicheren Speicher dieses Geräts abgelegt, Anfragen gehen von hier direkt an HIBP.';

  @override
  String get pvNoKey =>
      'Kein HIBP-API-Schlüssel konfiguriert — zuerst oben den eigenen Schlüssel eingeben (siehe Anleitung)';

  @override
  String get pvBreachMissingNoKey =>
      'Die Bewertung schließt die Leak-Dimension aus (kein HIBP-Schlüssel) — einen konfigurieren und prüfen, um sie einzubeziehen.';

  @override
  String get pvNotChecked => 'Nicht geprüft — Zeile antippen';

  @override
  String pvBreachCount(Object n) {
    return 'In $n Datenleaks gefunden';
  }

  @override
  String get pvAddEmailLabel => 'E-Mail hinzufügen';

  @override
  String get pvAdd => 'Hinzufügen';

  @override
  String get pvCheckAll => 'Alle E-Mails prüfen';

  @override
  String pvCheckFailed(Object msg) {
    return 'Prüfung fehlgeschlagen: $msg';
  }

  @override
  String get pvQuizTitle => 'Selbsteinschätzung';

  @override
  String get pvQAuthCount =>
      'Aktive Drittanbieter-Autorisierungen (Apps/Seiten/Geräte)';

  @override
  String get pvQDeviceLevel => 'Gewohnheit, Geräteberechtigungen zu prüfen';

  @override
  String get pvDevLevel0 => 'Prüfe nie';

  @override
  String get pvDevLevel1 => 'Gelegentlich';

  @override
  String get pvDevLevel2 => 'Nur bei Problemen';

  @override
  String get pvDevLevel3 => 'Prüfe Berechtigungen regelmäßig';

  @override
  String get pvQEmail2fa => 'Haupt-E-Mail hat 2FA';

  @override
  String get pvQPasswordManager => 'Passwort-Manager nutzen';

  @override
  String get pvQAutolock => 'Auto-Sperre auf Geräten aktiv';

  @override
  String get pvQBackupHabit => 'Regelmäßige Backup-Gewohnheit';

  @override
  String get pvQPublicWifi =>
      'Vorsichtig bei sensiblen Aktionen im öffentlichen WLAN';

  @override
  String get pvQBonus => 'Daten-Backup-Kopie außerhalb der App vorhanden (+5)';

  @override
  String get pvCompute => 'Datenschutz-Score berechnen';

  @override
  String get pvGradeExcellent => 'Ausgezeichnet';

  @override
  String get pvGradeGood => 'Gut';

  @override
  String get pvGradePass => 'Bestanden';

  @override
  String get pvGradeRisk => 'Riskant';

  @override
  String pvCompare(Object last, Object now) {
    return 'Vorher $last → jetzt $now';
  }

  @override
  String pvMissing(Object dims) {
    return 'Nicht gemessen: $dims (andere Dimensionen normalisiert)';
  }

  @override
  String get pvDimBreach => 'Leaks';

  @override
  String get pvDimAuth => 'Autorisierungen';

  @override
  String get pvDimDevice => 'Gerät';

  @override
  String get pvDimBehavior => 'Verhalten';

  @override
  String get pvRBreaches => 'E-Mail taucht in Leak-Beständen auf';

  @override
  String get pvRHighRisk => 'Leaks von Hochrisiko-Plattformen';

  @override
  String get pvRAuth => 'Zu viele aktive Autorisierungen';

  @override
  String get pvRDevice => 'Selten Berechtigungen geprüft';

  @override
  String get pvShareHint =>
      'Screenshot deines Datenschutz-Scores machen & teilen';

  @override
  String get importBill => 'Rechnungen importieren (Alipay/WeChat CSV)';

  @override
  String get language => 'Sprache';

  @override
  String get layoutLockedItem => 'Pflicht';

  @override
  String get bellPreview => 'Vorschau';

  @override
  String get signOutTitle => 'Abmelden';

  @override
  String get signOutConfirm =>
      'Beim Abmelden wird zuerst der Sync mit dem Server bestätigt: bei vorhandenem Sync werden alle lokalen Daten gelöscht (Serverkopie bleibt); andernfalls kannst du sperren oder abmelden (unsyncte Daten gehen verloren).';

  @override
  String get signOutSyncChecking =>
      'Synchronisierungsstatus wird mit dem Server abgeglichen…';

  @override
  String get signOutWipeConfirm =>
      'Deine Daten sind synchronisiert. Beim Abmelden werden ALLE lokalen Daten auf diesem Gerät gelöscht (die Serverkopie bleibt). Zur weiteren Nutzung: anmelden und synchronisieren. Abmelden?';

  @override
  String get signOutUnsyncedBody =>
      'Einige Daten sind noch nicht synchronisiert (Sync fehlgeschlagen oder Fotos noch beim Upload). Jetzt abmelden verliert diese Daten endgültig. Du kannst stattdessen sperren und nach dem Sync abmelden.';

  @override
  String get signOutNoServerBody =>
      'Kein Sync-Server konfiguriert; lokale Daten haben keine Cloud-Kopie. Jetzt abmelden verliert ALLE Daten endgültig. Du kannst sperren, Sync einrichten und später abmelden.';

  @override
  String get signOutLockBtn => 'Stattdessen sperren (Daten behalten)';

  @override
  String get signOutLockedToast =>
      'Gesperrt; Daten behalten. Nach dem nächsten erfolgreichen Sync erneut abmelden';

  @override
  String get signOutExitAnywayBtn =>
      'Trotzdem abmelden (unsyncte Daten verlieren)';

  @override
  String get signOutLoseConfirm =>
      'Unsynchronisierte Daten gehen unwiederbringlich verloren. Trotzdem abmelden?';

  @override
  String get gateRecoverWithCode =>
      'Mit Wiederherstellungscode wiederherstellen (Passphrase vergessen)';

  @override
  String get accRecoveryVerifyFailRetryTitle => 'Prüfung fehlgeschlagen';

  @override
  String get accRecoveryVerifyFailRetry =>
      'Der Code stimmt nicht überein — womöglich ein Abschriftfehler. Erneut anzeigen und nochmal prüfen?';

  @override
  String get accRecoveryVerifyReshow => 'Erneut anzeigen';

  @override
  String get screenshotAllowTitle => 'Screenshots erlauben';

  @override
  String get screenshotAllowSub =>
      'Standardmäßig aus: Android blockiert Screenshots/Aufnahmen; iOS maskiert Inhalte bei Aufnahmen. Eingeschaltet kann Inhalt aufgenommen werden (der Tresor erzwingt Schutz weiterhin, solange Klartext sichtbar ist).';

  @override
  String get accSwitchUseRecovery =>
      'Passphrase vergessen? Mit Wiederherstellungscode wiederherstellen';

  @override
  String get accSwitchNeedUrlToken =>
      'Der Wiederherstellungspfad braucht zuerst die Serveradresse und das Konto-Token';

  @override
  String get accSwitchRecovered =>
      'Mit dem Wiederherstellungscode wiederhergestellt; neue Passphrase gesetzt';

  @override
  String get screenCaptureMask =>
      'Bildschirmaufnahme erkannt — Inhalt verborgen bis zum Ende';

  @override
  String get wipeLocalTitle => 'Zurücksetzen auf Werkszustand';

  @override
  String get wipeLocalDone => 'Auf frische Installation zurückgesetzt';

  @override
  String get wipeInProgress => 'Lokale Daten werden gelöscht, bitte warten…';

  @override
  String wipeFailed(Object e) {
    return 'Löschen fehlgeschlagen: $e\nBitte erneut versuchen (es bleibt kein Zwischenzustand)';
  }

  @override
  String wipeLocalFailed(Object err) {
    return 'Zurücksetzen fehlgeschlagen: $err';
  }

  @override
  String get regPartialTitle => 'Konto erstellt, Verschlüsselung nicht aktiv';

  @override
  String regPartialBody(Object err) {
    return 'Registrierung unvollständig: $err\n\nDein Konto wurde erstellt (Token gespeichert), aber der Verschlüsselungsschlüssel ist nicht aktiv. Tippe unter Verwalten → Konto auf „Passphrase festlegen & aktivieren“, um abzuschließen; der Migrations-QR ist erst danach verfügbar.';
  }

  @override
  String get cfgQrNeedE2ee =>
      'Migrations-QR erst nach Aktivierung der Verschlüsselung verfügbar — zuerst „Passphrase festlegen & aktivieren“';

  @override
  String get layoutUseDefault => 'Standardlayout';

  @override
  String get catTabExamKinds => 'Untersuchungsarten';

  @override
  String get catTabMetricKinds => 'Messwertarten';

  @override
  String get kindListAdd => 'Art hinzufügen';

  @override
  String get kindRemoveTitle => 'Art entfernen';

  @override
  String get kindDeleteAction => 'Löschen';

  @override
  String get kindRemoveConfirm =>
      'Entfernte Arten erscheinen nicht mehr in Dropdowns; die Historie zeigt sie weiter. Entfernen?';

  @override
  String get kindListHint =>
      'Artenverzeichnis (synchronisiert): neue Arten erscheinen im passenden Formular-Dropdown.';

  @override
  String kindIdSubtitle(Object id) {
    return 'id $id (Umbenennungen beeinflussen gespeicherte Einträge nicht)';
  }

  @override
  String get kindNewNameLabel => 'Neuer Name';

  @override
  String get catTabLocations => 'Orte';

  @override
  String get locAddRoom => 'Neuer Raum';

  @override
  String get locAddSpot => 'Ortsvorschlag hinzufügen';

  @override
  String locAddSpotOf(Object room) {
    return 'Ort unter „$room“ hinzufügen';
  }

  @override
  String get locRemoveRoom => 'Raum entfernen';

  @override
  String locRemoveRoomConfirm(Object room) {
    return 'Beim Entfernen des Raums „$room“ werden auch seine Ortsvorschläge entfernt (gespeicherte Gegenstände unberührt). Entfernen?';
  }

  @override
  String get locRemoveSpot => 'Ortsvorschlag entfernen';

  @override
  String locRemoveSpotConfirm(Object spot) {
    return 'Ortsvorschlag „$spot“ entfernen? (gespeicherte Gegenstände unberührt)';
  }

  @override
  String get locDictHint =>
      'Ortsverzeichnis (zweistufige Vorschläge): nur Formularvorschläge; das Entfernen beeinflusst gespeicherte Gegenstände nie.';

  @override
  String get appLockedHint =>
      'Gesperrt — Master-Passphrase eingeben zum Entsperren';

  @override
  String get appUnlock => 'Entsperren';

  @override
  String get newCategoryInline => 'Neue Kategorie';

  @override
  String get themeTitle => 'Design';

  @override
  String get themeAuto => 'System folgen';

  @override
  String get themeClassic => 'Klassisch dunkel';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeInk => 'Tinte';

  @override
  String get themeCeladon => 'Seladon';

  @override
  String get bellSwitchTitle => 'Erinnerungsglocke';

  @override
  String get bellSwitchSubtitle =>
      'Klingelt zur Erinnerungszeit; Benachrichtigung tippen oder App öffnen zum Stoppen (System-Alarm-Audiostream)';

  @override
  String get followSystem => 'System folgen';

  @override
  String get notTranslated => 'Noch nicht übersetzt';

  @override
  String get sectionAccounts => 'Konten';

  @override
  String get accountNew => 'Neues Konto';

  @override
  String get accountEdit => 'Konto bearbeiten';

  @override
  String get accountName => 'Kontoname';

  @override
  String get kindSavings => 'Sparbuch';

  @override
  String get kindCredit => 'Kreditkarte';

  @override
  String get kindVirtualWallet => 'Digitale Brieftasche';

  @override
  String get accountCurrency => 'Währung';

  @override
  String get accountInstitution => 'Institut (optional)';

  @override
  String get initialBalance => 'Anfangssaldo (CNY, negativ möglich)';

  @override
  String get targetBalance =>
      'Zielsaldo (Differenz wird als Korrekturbuchung erfasst)';

  @override
  String get accBalanceInvalid =>
      'Ungültiger Saldo (negativ erlaubt, bis 2 Dezimalstellen)';

  @override
  String get accountDeleteTitle => 'Konto löschen';

  @override
  String accountDeleteConfirm(Object name) {
    return '„$name“ löschen?\nDie Transaktionen bleiben (Kontofeld geleert); der Eröffnungssaldo-Eintrag wird ebenfalls entfernt.';
  }

  @override
  String get toastAccountNameRequired => 'Kontoname ist erforderlich';

  @override
  String get setInitialBalance => 'Anfangssaldo';

  @override
  String get accountPicker => 'Konto';

  @override
  String get uncategorizedFunds => 'Unkategorisiert';

  @override
  String get transferTab => 'Umbuchung';

  @override
  String transferFromAmount(Object symbol) {
    return 'Betrag ($symbol)';
  }

  @override
  String get initialBalanceRow => 'Anfangssaldo';

  @override
  String get balanceAdjustRow => 'Saldoanpassung';

  @override
  String balanceInline(Object amount) {
    return 'Saldo $amount';
  }

  @override
  String transferToLine(Object name) {
    return 'Umbuchung an $name';
  }

  @override
  String get rateInvalid => 'Ungültiger Kurs (positive Zahl)';

  @override
  String transferRateLabel(Object from, Object to) {
    return 'Kurs (1 $from = $to)';
  }

  @override
  String get transferRateHint =>
      'Wird mit dem Tageskurs gefüllt, falls vorhanden; anpassbar';

  @override
  String transferReceiveEstimate(Object symbol, Object amount) {
    return 'Erhalt ≈ $symbol$amount';
  }

  @override
  String get transferFrom => 'Von';

  @override
  String get transferTo => 'Nach';

  @override
  String get transferSameAccount =>
      'Von und Ziel dürfen nicht dasselbe Konto sein';

  @override
  String transferDone(Object filename) {
    return 'Verschlüsseltes Paket erstellt: $filename';
  }

  @override
  String get emptyMonth =>
      'Keine Einträge diesen Monat. Tippe + zum Hinzufügen';

  @override
  String get amountInvalid => 'Ungültiger Betrag (max. 2 Dezimalstellen)';

  @override
  String get pickCategoryFirst => 'Bitte zuerst eine Kategorie wählen';

  @override
  String get amountLabel => 'Betrag (CNY)';

  @override
  String get noteOptional => 'Notiz (optional)';

  @override
  String get today => 'Heute';

  @override
  String get save => 'Speichern';

  @override
  String yearLabel(Object year) {
    return '$year';
  }

  @override
  String get balance => 'Saldo';

  @override
  String get ledgerSummaryIncome => 'Einnahme';

  @override
  String get ledgerSummaryExpense => 'Ausgabe';

  @override
  String ledgerHeroSub(Object month, Object book, Object count) {
    return '$month · $book · $count Bücher';
  }

  @override
  String get ledgerDomainSettings => 'Buchhaltungs-Einstellungen';

  @override
  String get ledgerBookAll => 'Alle';

  @override
  String get ledgerDomainBooks => 'Bücher · Konten · Kategorien';

  @override
  String get ledgerDomainBooksSub => 'Bücher, Konten und Kategorien verwalten';

  @override
  String itemsSegVault(Object n) {
    return 'Tresor $n';
  }

  @override
  String get itemsDomainSettings => 'Gegenstands-Einstellungen';

  @override
  String get itemsDomainCats => 'Gegenstandskategorien & Orte';

  @override
  String get itemsDomainCatsSub =>
      'Gegenstandskategorien und Ortsverzeichnis verwalten';

  @override
  String get todayHeroTitle => 'Heute';

  @override
  String todayHeroSub(Object date, Object n, Object m) {
    return '$date · $n Aufgaben · $m zu verfolgen';
  }

  @override
  String todayDigestExpense(Object amount) {
    return 'Diesen Monat ausgegeben: $amount';
  }

  @override
  String todayTodoSummary(num n, num m) {
    return '$n Aufgaben heute ($m überfällig)';
  }

  @override
  String get todayViewAll => 'Alle ansehen (Termine)';

  @override
  String todayDigestRemind(Object n) {
    return '$n Gegenstands-Erinnerungen';
  }

  @override
  String get segChecklist => 'Listen';

  @override
  String get segForget => 'Notizen';

  @override
  String get paletteSearchBtn => 'Suchen';

  @override
  String get paletteRecordGroup => 'Daten';

  @override
  String get paletteRecordSub => 'Eintrag';

  @override
  String get setGroupAccountData => 'Konto & Daten';

  @override
  String get setGroupMe => 'Konto';

  @override
  String get setGroupMyData => 'Daten';

  @override
  String get accDangerZone => 'Gefahrenzone';

  @override
  String get autoLockTitle => 'Automatische Sperre';

  @override
  String get autoLockEnable => 'Automatische Sperre';

  @override
  String get autoLockOnPause => 'Beim Verlassen der App sperren';

  @override
  String get autoLockOnSystemLock => 'Bei Displaysperre sperren';

  @override
  String get autoLockIdleLabel =>
      'Bei Inaktivität sperren (App im Vordergrund, aber ungenutzt)';

  @override
  String get autoLockIdleNever => 'Nie';

  @override
  String autoLockIdleMinutes(String n) {
    return '$n Min.';
  }

  @override
  String get autoLockIdleCustom => 'Benutzerdefiniert';

  @override
  String get autoLockIdleMinUnit => 'Min.';

  @override
  String get bioUnlockTitle => 'Biometrisches Schnellentsperren';

  @override
  String get bioUnlockSub =>
      'Fingerabdruck/Gesicht statt Master-Passphrase (gespeichert wird nur ein Entsperrschlüssel, nicht die Passphrase)';

  @override
  String get bioUnlockNoLockHint =>
      'Keine automatische Sperre aktiv (sperrt nie), schnelles Entsperren wird nicht benötigt';

  @override
  String get bioUnlockEnableTitle => 'Biometrisches Entsperren aktivieren';

  @override
  String get categoryPickerTitle => 'Kategorie wählen';

  @override
  String get memberPicker => 'Mitglied';

  @override
  String get memberPickerNone => 'Nicht angegeben';

  @override
  String get memberNameLabel => 'Mitgliedsname';

  @override
  String get bioUnlockEnableBody =>
      'Gib zur Bestätigung die Master-Passphrase ein — gespeichert wird nur ein Entsperrschlüssel (nicht die Passphrase) im sicheren Speicher dieses Geräts, genutzt für Schnellentsperren nach Biometrie-Prüfung.';

  @override
  String get seedResetTitle => 'Vorgabedaten neu aufbauen';

  @override
  String get seedResetSub =>
      'Vorgegebene Bücher/Kategorien/Mitglieder in der aktuellen Sprache neu aufbauen (eigene Daten bleiben unberührt)';

  @override
  String get seedResetConfirm =>
      'Vorgaben werden auf die Namen der aktuellen Sprache zurückgesetzt (umbenannte Vorgaben und eigene Daten bleiben). Fortfahren?';

  @override
  String seedResetDone(Object n) {
    return '$n Vorgabezeilen neu aufgebaut';
  }

  @override
  String get bioUnlockAuthReason =>
      'Biometrie bestätigen, um Schnellentsperren zu aktivieren';

  @override
  String get bioUnlockOn => 'Biometrisches Entsperren aktiviert';

  @override
  String get bioUnlockBtn => 'Mit Biometrie entsperren';

  @override
  String get bioUnlockNotAvail => 'Biometrie auf diesem Gerät nicht verfügbar';

  @override
  String get itemsSegVaultPlain => 'Tresor';

  @override
  String get setGroupSafety => 'Sicherheit';

  @override
  String get setGroupLook => 'Anpassen';

  @override
  String get setGroupAbout => 'Hilfe-Center';

  @override
  String get setGroupSecurity => 'Sicherheit & Verhalten';

  @override
  String get setGroupSmart => 'Smart';

  @override
  String get setGroupSub => 'Abo';

  @override
  String get setFabPos => 'Position der Hinzufügen-Schaltfläche';

  @override
  String get setFabLeft => 'Links';

  @override
  String get setFabLeftHint =>
      '„Hinzufügen“-Button nach unten links (für Linkshänder)';

  @override
  String get privacySectionName => 'Datenschutz';

  @override
  String get healthDomainCats => 'Gesundheitsarten';

  @override
  String get itemStatusInPlace => 'Am Platz';

  @override
  String get itemStatusField => 'Status';

  @override
  String get itemStatusLentOut => 'Verliehen';

  @override
  String get itemStatusTransferred => 'Weitergegeben';

  @override
  String get itemStatusConfiscated => 'Abgenommen';

  @override
  String get itemStatusLost => 'Verloren';

  @override
  String get itemStatusDiscarded => 'Entsorgt';

  @override
  String get itemStatusConsumed => 'Verbraucht';

  @override
  String get itemStatusSold => 'Verkauft';

  @override
  String get itemEventLend => 'Verleihen';

  @override
  String get itemEventReturn => 'Rückgabe';

  @override
  String get itemEventTransfer => 'Weitergegeben';

  @override
  String get itemEventConfiscate => 'Abgenommen';

  @override
  String get itemEventLose => 'Als verloren gemeldet';

  @override
  String get itemEventDiscard => 'Entsorgt';

  @override
  String get itemEventConsume => 'Verbraucht';

  @override
  String get itemEventSell => 'Verkauft';

  @override
  String get itemEventNote => 'Notiz';

  @override
  String get reminderWarranty => 'Garantie';

  @override
  String get reminderValid => 'Gültig bis';

  @override
  String get reminderReturnDue => 'Rückgabe fällig';

  @override
  String get reminderTrial => 'Testphase endet';

  @override
  String get reminderPremium => 'Auto-Verlängerung fällig';

  @override
  String get reminderGrace => 'Abgelaufen — Zahlung prüfen';

  @override
  String get reminderClaim => 'Meldungsfrist';

  @override
  String get warrantyFilterLabel => 'Garantie';

  @override
  String get warrantyAll => 'Alle Gegenstände';

  @override
  String get warrantyIn => 'In Garantie';

  @override
  String get warrantyExpiring => 'Läuft bald ab';

  @override
  String get warrantyExpired => 'Abgelaufen';

  @override
  String warrantyLeft(Object n) {
    return '$n Tage Garantie übrig';
  }

  @override
  String warrantyExpiredAgo(Object n) {
    return 'Vor $n Tagen abgelaufen';
  }

  @override
  String get subTitle => 'Abos';

  @override
  String get subMonthlyTotal => 'Summe pro Monat';

  @override
  String get subYearlyTotal => 'Summe pro Jahr';

  @override
  String get subCycleMonthly => 'Monatlich';

  @override
  String get subCycleQuarterly => 'Vierteljährlich';

  @override
  String get subCycleYearly => 'Jährlich';

  @override
  String subLastCharge(Object date) {
    return 'Zuletzt $date';
  }

  @override
  String subNextExpected(Object date) {
    return 'Nächstes ~$date';
  }

  @override
  String subChargeCount(Object n) {
    return '$n Abbuchungen';
  }

  @override
  String get subEmpty => 'Keine wiederkehrenden Abbuchungen erkannt';

  @override
  String get subEmptyHint =>
      'Erkannt, wenn dieselbe Notiz + derselbe Betrag mindestens zweimal in stabilem Abstand erscheint. Schreibe den Anbieter in die Notiz (z. B. „Video-Abo“) für bessere Erkennung.';

  @override
  String get subToItem => 'Als Gegenstand anlegen';

  @override
  String get subIgnore => 'Ignorieren';

  @override
  String get subCreated =>
      'Abo-Gegenstand erstellt (Verlängerungserinnerungen aktiv)';

  @override
  String get subEntryTooltip => 'Abos';

  @override
  String get kindPhysical => 'Physisch';

  @override
  String get kindVirtual => 'Digital';

  @override
  String get itemsTitle => 'Gegenstände';

  @override
  String get filterAll => 'Alle';

  @override
  String get showTerminal => 'Ausgezogene anzeigen (weitergegeben/entsorgt)';

  @override
  String get hideTerminal => 'Ausgezogene ausblenden';

  @override
  String get itemsEmpty => 'Noch keine Gegenstände. Tippe + zum Hinzufügen';

  @override
  String get filterCategory => 'Kategorie';

  @override
  String get filterAllCategories => 'Alle Kategorien';

  @override
  String get filterStatus => 'Status';

  @override
  String get filterAllStatuses => 'Alle Status';

  @override
  String get menuReturn => 'Rückgabe';

  @override
  String get menuGiveAway => 'Verschenken';

  @override
  String get menuReportLost => 'Als verloren melden';

  @override
  String get menuDiscard => 'Verwerfen';

  @override
  String get menuRestore => 'Zurück auf „Am Platz“';

  @override
  String get menuAddNote => 'Notiz hinzufügen';

  @override
  String get menuHistory => 'Ereignishistorie';

  @override
  String restoreConfirm(Object name, Object status) {
    return '„$name“ ist derzeit $status. Zur Hauptliste zurückholen? Die Historie bleibt, eine Wiederherstellungsnotiz wird automatisch ergänzt.';
  }

  @override
  String get restoreDone => 'Wiederhergestellt';

  @override
  String daysOverdue(Object n) {
    return '$n Tage überfällig';
  }

  @override
  String get dueToday => 'Heute fällig';

  @override
  String daysLeft(Object n) {
    return '$n Tage übrig';
  }

  @override
  String get itemNew => 'Neuer Gegenstand';

  @override
  String get itemEdit => 'Gegenstand bearbeiten';

  @override
  String get kindHint =>
      'Neue Arten zuerst unter Verwalten → Gegenstandskategorien anlegen';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldCategory => 'Kategorie';

  @override
  String get fieldQuantity => 'Anzahl';

  @override
  String get fieldPrice => 'Preis (CNY)';

  @override
  String get fieldReturnDays => 'Probe (Tage)';

  @override
  String get fieldAcquiredDate => 'Erworben am';

  @override
  String get fieldLocationRoom => 'Ort · Wo';

  @override
  String get fieldLocationSpot => 'Ort · Genau wo';

  @override
  String get suggestionsHint => 'Tippen zum Einfügen · Langdruck zum Entfernen';

  @override
  String get noMatchHint =>
      'Keine Vorschlagsübereinstimmung. Frei tippen (wird beim Speichern gemerkt)';

  @override
  String removeRoomConfirm(Object name) {
    return 'Vorschlag „$name“ entfernen?';
  }

  @override
  String get removeRoomImpact =>
      'Seine „Genau wo“-Vorschläge werden ebenfalls entfernt. Betrifft nur Vorschläge, nicht erfasste Gegenstände.';

  @override
  String removeSpotConfirm(Object name) {
    return 'Vorschlag „$name“ entfernen?';
  }

  @override
  String removeSpotImpact(Object room) {
    return 'Betrifft nur Vorschläge unter „$room“, nicht erfasste Gegenstände.';
  }

  @override
  String get pickRoomFirst =>
      'Wähle zuerst links „Wo“; „Genau wo“ folgt danach';

  @override
  String get fieldWarranty => 'Garantie bis';

  @override
  String get photoSectionTitle => 'Fotos';

  @override
  String get photoAdd => 'Foto hinzufügen';

  @override
  String get photoMissing => 'Nicht auf diesem Gerät';

  @override
  String get photoMissingHint =>
      'Fotos synchronisieren Ende-zu-Ende-verschlüsselt; dieses ist noch nicht angekommen — auf dem hinzufügenden Gerät synchronisieren, dann erneut';

  @override
  String get photoPreviewTitle => 'Foto';

  @override
  String get photoDelete => 'Foto löschen';

  @override
  String get photoDeleteTitle => 'Foto löschen';

  @override
  String get photoDeleteConfirm =>
      'Dieses Foto löschen? Das Gegenstands-Vorschaubild geht damit mit.';

  @override
  String get photoFileMissing =>
      'Foto nicht auf diesem Gerät und nicht im verschlüsselten Cloud-Kanal gefunden (Abruf versucht; auf dem hinzufügenden Gerät synchronisieren, dann erneut)';

  @override
  String get fieldIssuer => 'Aussteller';

  @override
  String get fieldValidUntil => 'Gültig bis';

  @override
  String get unlimited => 'Ohne Ablauf';

  @override
  String get unlimitedLabel => 'Ohne Ablauf (langfristig)';

  @override
  String get unset => 'Nicht gesetzt';

  @override
  String get fieldWebsite => 'Website';

  @override
  String get websiteHint => 'z. B. www.iqiyi.com';

  @override
  String get fieldAccountRef => 'Verknüpftes Konto';

  @override
  String get accountRefHint =>
      'Benutzername / Telefon / E-Mail (niemals Passwörter speichern; nutze einen Passwort-Manager)';

  @override
  String get fieldBalance => 'Saldo (CNY)';

  @override
  String get autoRenew => 'Auto-Verlängerung';

  @override
  String get toastNameRequired => 'Name ist erforderlich';

  @override
  String get toastCategoryRequired => 'Bitte eine Kategorie wählen';

  @override
  String get toastPriceInvalid => 'Ungültiger Preis (max. 2 Dezimalstellen)';

  @override
  String get toastBalanceInvalid => 'Ungültiger Saldo';

  @override
  String get btnUpdate => 'Aktualisieren';

  @override
  String get deleteItem => 'Löschen';

  @override
  String get deleteItemTitle => 'Gegenstand löschen';

  @override
  String deleteItemConfirm(Object name) {
    return '„$name“ löschen?\nVerschwindet aus der Liste (die Ereignishistorie bleibt in der Datenbank).';
  }

  @override
  String recordEventTitle(Object name) {
    return '$name · Ereignis erfassen';
  }

  @override
  String get eventTypeLabel => 'Ereignisart';

  @override
  String get eventOther => 'Sonstiges (eigene)';

  @override
  String get customTypeLabel => 'Eigener Typ';

  @override
  String get customTypeHint => 'z. B. Reparatur / Reinigung';

  @override
  String get eventDateLabel => 'Ereignisdatum';

  @override
  String get counterpartyLabel => 'Person';

  @override
  String get counterpartyRequired => 'Person';

  @override
  String get counterpartyHint => 'Verliehen an / Übergeben an / Abgenommen von';

  @override
  String get expectedReturnLabel => 'Rückgabe erwartet';

  @override
  String get toastTypeRequired => 'Bitte Ereignisart wählen oder eingeben';

  @override
  String get toastCounterpartyRequired =>
      'Person ist erforderlich (verliehen an / übergeben an / abgenommen von)';

  @override
  String get toastReturnDateRequired => 'Bitte Rückgabedatum wählen';

  @override
  String get btnRecord => 'Aufnehmen';

  @override
  String get noteLabel => 'Notiz';

  @override
  String get itemCategoriesTitle => 'Gegenstandskategorien';

  @override
  String get newKind => 'Neue Art';

  @override
  String categoryWithCount(Object name, Object n) {
    return '$name ($n)';
  }

  @override
  String newTopCategoryKind(Object kind) {
    return 'Neue Hauptkategorie ($kind)';
  }

  @override
  String get newKindTitle => 'Name der neuen Art';

  @override
  String get disableKeepHistoryItems => 'Deaktivieren (Gegenstände bleiben)';

  @override
  String get defaultCategoryName => 'Sonstige';

  @override
  String eventsHistoryTitle(Object name) {
    return 'Ereignishistorie · $name';
  }

  @override
  String get noEvents => 'Noch keine Ereignisse';

  @override
  String loadFailed(Object e) {
    return 'Laden fehlgeschlagen: $e';
  }

  @override
  String expectedReturnOn(Object date) {
    return 'Zurück bis $date';
  }

  @override
  String get cfgShowQr => 'Geräte-Migrations-QR';

  @override
  String get cfgQrNeedSaved => 'Zuerst Server-URL & Token ausfüllen';

  @override
  String get cfgQrHint =>
      'Scanne den Code (oder gib unten den 8-stelligen Kopplungscode ein) und gib dann auf dem neuen Gerät die Master-Passphrase ein. Der Code ist einmalig und 10 Minuten gültig.';

  @override
  String get cfgQrInvalid => 'Kein gültiger Konfigurationscode';

  @override
  String cfgQrExpiry(Object t) {
    return 'Gültig bis $t (einmalig; nach Ablauf neu generieren)';
  }

  @override
  String get cfgQrLegacyHint =>
      'Alter Konfigurationscode importiert (enthielt Zugangsdaten). Für Migration den neuen Kopplungscode bevorzugen, damit Geräte einzeln identifizierbar bleiben.';

  @override
  String get cfgQrImported => 'Ausgefüllt — prüfen und Speichern tippen';

  @override
  String get cfgQrScanHint =>
      'Auf den Konfigurations-QR des anderen Geräts richten';

  @override
  String scanCameraFailed(Object detail) {
    return 'Kamera-Initialisierung fehlgeschlagen: $detail';
  }

  @override
  String get syncSaved => 'Gespeichert';

  @override
  String get syncUnsaved => 'Nicht gespeichert';

  @override
  String get syncNow => 'Jetzt synchronisieren';

  @override
  String get syncNever => 'Nie synchronisiert';

  @override
  String get syncSyncing => 'Synchronisiere…';

  @override
  String get syncNotConfigured => 'Nicht konfiguriert';

  @override
  String syncOk(Object pushed, Object pulled) {
    return 'OK: gesendet $pushed / empfangen $pulled';
  }

  @override
  String syncFailed(Object error) {
    return 'Fehler: $error';
  }

  @override
  String get importTitle => 'Importieren';

  @override
  String get csvFileLabel => 'CSV-Rechnungen';

  @override
  String get pickCsv => 'CSV-Rechnungsdatei wählen';

  @override
  String get repick => 'Datei neu wählen';

  @override
  String get importHint =>
      'Unterstützt CSV-Exporte von Alipay / WeChat / Qianji / SuiShouJi / JD Finance (GBK & UTF-8).\nRückerstattungen, Ausstehendes, Umbuchungen und ausgeschlossene Zeilen werden automatisch übersprungen; erneutes Importieren derselben Datei meldet 0 neu.';

  @override
  String get importUnrecognized =>
      'Unbekanntes Rechnungsformat: kein unterstützter Quell-Header gefunden.\nDerzeit unterstützt: Alipay / WeChat / Qianji / SuiShouJi / JD Finance.\nStelle sicher, dass du das Original-CSV exportiert hast (nicht mit Excel neu gespeichert).';

  @override
  String readFileFailed(Object e) {
    return 'Datei konnte nicht gelesen werden: $e';
  }

  @override
  String get noBook => 'Kein Buch verfügbar. Erst unter Verwalten anlegen';

  @override
  String missingCategory(Object n) {
    return '$n Zeilen ohne gewählte Kategorie (Standardzuordnung verfehlt). Jeweils wählen oder andere Kategorie nutzen.';
  }

  @override
  String get confirmImport => 'Importieren';

  @override
  String importDone(Object added, Object dup, Object invalid) {
    return 'Import abgeschlossen: $added hinzugefügt, $dup Duplikate übersprungen, $invalid ungültig übersprungen';
  }

  @override
  String summarySource(Object src) {
    return 'Quelle: $src';
  }

  @override
  String summaryImportable(Object n) {
    return '$n importierbar';
  }

  @override
  String summaryDup(Object n) {
    return '$n Duplikate';
  }

  @override
  String summaryNoMap(Object n) {
    return '$n ohne Kategorie';
  }

  @override
  String summarySkipped(Object n) {
    return '$n automatisch übersprungen (Erstattung/ausstehend/ausgeschlossen etc.)';
  }

  @override
  String get noCategoryLabel => 'Keine Kategorie';

  @override
  String skipPrefix(Object reason) {
    return 'Übersprungen: $reason';
  }

  @override
  String get dupRow => 'Duplikat (gleicher Fingerabdruck existiert)';

  @override
  String get suspectedDup =>
      'Mögliches Duplikat: gleiche Zeit & Betrag wie ein bestehender Eintrag (andere Notiz) — bei identischem Eintrag Import abbrechen';

  @override
  String get txnDetailTitle => 'Transaktionsdetails';

  @override
  String get detailKind => 'Art';

  @override
  String get detailCategory => 'Kategorie';

  @override
  String get detailAmount => 'Betrag';

  @override
  String get detailAccount => 'Konto';

  @override
  String get detailBalanceAfter => 'Saldo danach';

  @override
  String get detailTransferTo => 'Zielkonto';

  @override
  String get detailReceived => 'Erhalten';

  @override
  String get detailRate => 'Kurs';

  @override
  String rateOneTo(Object from, Object rate, Object to) {
    return '1 $from = $rate $to';
  }

  @override
  String get detailCurrency => 'Währung';

  @override
  String get detailNote => 'Notiz';

  @override
  String get detailTags => 'Tags';

  @override
  String get detailOccurredAt => 'Stattgefunden am';

  @override
  String get detailCreatedAt => 'Erfasst am';

  @override
  String get detailUuid => 'ID';

  @override
  String get noNote => 'Keine Notiz';

  @override
  String get kindTransferRow => 'Umbuchung';

  @override
  String get detailDelete => 'Diese Transaktion löschen';

  @override
  String get currentBalanceLabel => 'Aktueller Saldo';

  @override
  String get accountTxns => 'Transaktionen';

  @override
  String get accountTxnsEmpty => 'Noch keine Transaktionen';

  @override
  String fromAccountLine(Object name) {
    return 'Von $name';
  }

  @override
  String get trashTitle => 'Papierkorb';

  @override
  String get trashScopeLedger => 'Buchhaltungs-Papierkorb';

  @override
  String get trashScopeItems => 'Gegenstands-Papierkorb';

  @override
  String get trashScopeHealth => 'Gesundheits-Papierkorb';

  @override
  String get trashScopeToday => 'Termin-Papierkorb';

  @override
  String get trashEmpty => 'Der Papierkorb ist leer';

  @override
  String get addFirstTxn => 'Ersten Eintrag hinzufügen';

  @override
  String trashCount(Object n) {
    return '$n gelöschte Einträge';
  }

  @override
  String get trashSub =>
      'Gelöschte Einträge liegen hier und können jederzeit wiederhergestellt werden';

  @override
  String get restore => 'Wiederherstellen';

  @override
  String get movedToTrash => 'In den Papierkorb verschoben';

  @override
  String selectionCount(num n) {
    return '$n ausgewählt';
  }

  @override
  String get selectionAll => 'Alle auswählen';

  @override
  String deletedAtLine(Object time) {
    return 'Gelöscht am $time';
  }

  @override
  String get trashTabDeleted => 'Gelöscht';

  @override
  String get trashTabConflicts => 'Konflikte';

  @override
  String get conflictEmpty => 'Keine Konflikt-Snapshots';

  @override
  String get conflictSub =>
      'Von Sync-Konflikten überschriebene Versionen liegen hier 30 Tage und sind wiederherstellbar';

  @override
  String conflictLine(Object loser, Object winner) {
    return 'Version von $loser · überschrieben an $winner';
  }

  @override
  String get healthEmpty => 'Keine Gesundheitsdaten';

  @override
  String get healthAdd => 'Besuch hinzufügen';

  @override
  String get healthEdit => 'Besuch bearbeiten';

  @override
  String healthDatePick(Object date) {
    return 'Besuchsdatum $date';
  }

  @override
  String get healthOrg => 'Einrichtung';

  @override
  String get healthDepartment => 'Abteilung';

  @override
  String get healthDoctor => 'Arzt';

  @override
  String get healthChiefComplaint => 'Hauptbeschwerde';

  @override
  String get healthDiagnosis => 'Diagnose (laut Arzt)';

  @override
  String get healthTreatment => 'Behandlung & Rezepte';

  @override
  String get healthFollowupPick => 'Folgetermin (optional)';

  @override
  String healthFollowupOn(Object date) {
    return 'Folgetermin $date';
  }

  @override
  String get healthFollowupClear => 'Folgetermin löschen';

  @override
  String get healthNote => 'Notiz';

  @override
  String get healthVisitFallback => 'Besuch';

  @override
  String get healthFollowupGen => 'Folgetermin anlegen';

  @override
  String get healthFollowupDone => 'Folgetermin angelegt';

  @override
  String healthFollowupSchTitle(Object where) {
    return 'Folgetermin: $where';
  }

  @override
  String healthYearLabel(Object y) {
    return '$y';
  }

  @override
  String get healthConsentTitle => 'Gesundheitsdaten aktivieren';

  @override
  String get healthConsentAgree => 'Zustimmen & aktivieren';

  @override
  String get healthConsentLater => 'Jetzt nicht';

  @override
  String get healthConsentP1 =>
      'Was gespeichert wird: Besuche, Medikationspläne und Messwerte — alles von dir manuell eingegeben.';

  @override
  String get healthConsentP2 =>
      'Wo gespeichert wird: nur auf diesem Gerät (lokal verschlüsselt); Cloud-Sync von Gesundheitsdaten erfordert immer Ende-zu-Ende-Verschlüsselung.';

  @override
  String get healthConsentP3 =>
      'Aufbewahrung: komplett in deiner Hand — jederzeit einzelne oder alle Gesundheitsdaten löschen.';

  @override
  String get healthConsentP4 =>
      'Abscondix gibt keine medizinischen Ratschläge, Diagnosen oder Behandlungen. Diese Funktion dient nur Aufzeichnung und Erinnerung.';

  @override
  String get healthTabVisits => 'Besuche';

  @override
  String get healthTabMetrics => 'Messwerte';

  @override
  String get metricEmpty =>
      'Noch keine Messwerte — füge einen hinzu, um nach Typ zu filtern';

  @override
  String get metricAdd => 'Messwert hinzufügen';

  @override
  String get metricTrendTitle => 'Verläufe';

  @override
  String get metricEdit => 'Messwert bearbeiten';

  @override
  String metricDatePick(Object date) {
    return 'Gemessen am $date';
  }

  @override
  String get metricTypeLabel => 'Messwerttyp';

  @override
  String get metricTypeBp => 'Blutdruck';

  @override
  String get metricTypeGlucose => 'Blutzucker';

  @override
  String get metricTypeWeight => 'Gewicht';

  @override
  String get metricTypeHeight => 'Größe';

  @override
  String get metricTypeHr => 'Herzfrequenz';

  @override
  String get metricTypeTemp => 'Temperatur';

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
  String get metricValueLabel => 'Wert';

  @override
  String get metricValueRequired => 'Wert darf nicht leer sein';

  @override
  String get metricValueHint => 'z. B. 120/80 oder 65,5';

  @override
  String get metricAll => 'Alle';

  @override
  String get metricLatest => 'Neueste';

  @override
  String get metricEarliest => 'Älteste';

  @override
  String get metricCount => 'Anzahl';

  @override
  String metricCountN(Object n) {
    return '$n Einträge';
  }

  @override
  String syncWarnBadCipherSkip(Object n) {
    return '$n Zeile(n) mit altem Schlüssel übersprungen (Daten von vor einem Schlüsselwechsel auf dem Server; mit dem Schlüssel dieses Geräts unlesbar, ignoriert)';
  }

  @override
  String get syncWarnGatedStalePush =>
      'Push neuer Routen (Termine/Tresor/Gesundheit) fehlgeschlagen — wird nach dem Server-Upgrade automatisch behoben, kein Handeln nötig';

  @override
  String get syncWarnGatedStalePull =>
      'Pull neuer Routen (Termine/Tresor/Gesundheit) fehlgeschlagen — wird nach dem Server-Upgrade automatisch behoben, kein Handeln nötig';

  @override
  String syncWarnPhotoBlobFailed(Object detail) {
    return 'Foto-Kanal fehlgeschlagen: $detail';
  }

  @override
  String syncWarnPhotoBlobDropped(Object n) {
    return 'Foto-Kanal hat $n Blob(s) mit fehlerhafter Hash-Prüfung verworfen';
  }

  @override
  String get healthTabMeds => 'Medikamente';

  @override
  String get medEmpty => 'Noch keine Medikationspläne';

  @override
  String get medAdd => 'Medikament hinzufügen';

  @override
  String get medEdit => 'Medikament bearbeiten';

  @override
  String get medName => 'Medikament';

  @override
  String get medDosage => 'Dosierung (z. B. 1 Tablette 250 mg)';

  @override
  String get medTimes => 'Tägliche Zeiten';

  @override
  String get medAddTime => 'Zeit hinzufügen';

  @override
  String medStartPick(Object date) {
    return 'Beginnt $date';
  }

  @override
  String get medEndPick => 'Enddatum (leer = laufend)';

  @override
  String medEndsOn(Object date) {
    return 'bis $date';
  }

  @override
  String get medEndClear => 'Enddatum löschen';

  @override
  String get medOngoing => 'Laufend';

  @override
  String get medRemind => 'Zu den Zeiten erinnern';

  @override
  String get medRemindOn => 'Erinnerung aktiv';

  @override
  String get healthTabExams => 'Untersuchungen';

  @override
  String get examEmpty => 'Noch keine Untersuchungseinträge';

  @override
  String get examAdd => 'Untersuchung hinzufügen';

  @override
  String get examEdit => 'Untersuchung bearbeiten';

  @override
  String examDatePick(Object date) {
    return 'Untersuchungsdatum $date';
  }

  @override
  String get examKind => 'Untersuchungsart';

  @override
  String get examKindExam => 'Check-up';

  @override
  String get examKindBlood => 'Bluttest';

  @override
  String get examKindImaging => 'Bildgebung';

  @override
  String get examKindOther => 'Sonstige';

  @override
  String get examOrg => 'Einrichtung';

  @override
  String get examItems => 'Werte & Ergebnisse (eins pro Zeile)';

  @override
  String get examConclusion => 'Befund';

  @override
  String examPhotoN(Object n) {
    return '$n Foto(s)';
  }

  @override
  String exportRowsN(Object n) {
    return '$n Zeilen';
  }

  @override
  String get photoImageFilter => 'Bilder';

  @override
  String get photoSourceTakeCamera => 'Foto aufnehmen';

  @override
  String get photoSourceFromGallery => 'Aus Bibliothek wählen';

  @override
  String get photoSourceTitle => 'Foto hinzufügen';

  @override
  String get kitTitle => 'Notfall-Kit';

  @override
  String get kitIntro =>
      'Paketiere wichtige Daten vorab, damit eine Vertrauensperson sie erhält, falls ein Unfall dich je den Zugriff auf dein Konto verliert. Anfragen starten eine Wartefrist; du kannst jederzeit veto einlegen, und deine normale Nutzung verschiebt die Freigabe automatisch. Pakete sind Ende-zu-Ende-verschlüsselt — der Server kann sie nicht entschlüsseln.';

  @override
  String get kitWaitDays => 'Wartetage';

  @override
  String get kitWaitDaysCustom => 'Benutzerdefinierte Tage';

  @override
  String kitWaitDaysInvalid(Object min, Object max) {
    return 'Wartefrist muss $min–$max Tage betragen';
  }

  @override
  String kitMaterialBody(Object url, Object code) {
    return 'Abscondix-Notfall-Kit-Antragsmaterial\nAntragslink: $url\nAntragscode: $code\nLink öffnen und Code eingeben (nach Ablauf der Wartefrist).';
  }

  @override
  String get kitWaitDaysHint =>
      'Kontakte müssen nach der Anfrage N Tage warten; jedes Öffnen der App verschiebt den Termin.';

  @override
  String get kitDaysUnit => 'Tage';

  @override
  String get kitDomains => 'Paketumfang';

  @override
  String get kitVaultPick =>
      'Tresor-Einträge (standardmäßig aus; Kontakte besitzen diese Zugangsdaten dauerhaft im Klartext)';

  @override
  String get kitVaultEmpty => 'Noch keine Tresor-Einträge';

  @override
  String get kitNote => 'Nachricht';

  @override
  String get kitNoteHint => 'Hinweise für deine Kontakte (optional)';

  @override
  String get kitContacts => 'Kontakte (1–3, jeweils eigene Stufe)';

  @override
  String get kitAddContact => 'Kontakt hinzufügen';

  @override
  String get kitClaimCode => 'Antragscode';

  @override
  String get kitRegenerate => 'Neu generieren';

  @override
  String get kitSave => 'Packen & speichern';

  @override
  String get kitSavedTitle => 'Gepackt — übergib jetzt das Antragsmaterial';

  @override
  String get kitClaimMaterialHint =>
      'Übergib das Material (Link + Code) auf anderem Weg an die Kontakte; Link öffnen und Code eingeben genügt (nach der Wartefrist). Der Code lässt sich beim Bearbeiten neu generieren — bewahre das neueste Material auf.';

  @override
  String get kitSlotLabel => 'Slot';

  @override
  String get kitMaterialCopied => 'Übergeben, schließen';

  @override
  String get kitErrNoContact => 'Füge mindestens einen Kontakt hinzu';

  @override
  String get kitErrNoContent =>
      'Wähle mindestens einen Bereich oder Tresor-Eintrag';

  @override
  String get kitStatusTitle => 'Kit-Status';

  @override
  String get kitBlobSize => 'Paketgröße';

  @override
  String get kitUpdatedAt => 'Aktualisiert';

  @override
  String get kitRequests => 'Zugriffsanfragen';

  @override
  String get kitNoRequests => 'Keine offenen Anfragen';

  @override
  String get kitRequestedAt => 'Angefragt';

  @override
  String get kitReadyAt => 'Freigabe';

  @override
  String get kitVeto => 'Veto';

  @override
  String get kitVetoDone => 'Anfrage abgelehnt';

  @override
  String get kitVetoFail => 'Veto fehlgeschlagen, erneut versuchen';

  @override
  String get kitClaimMaterialTitle => 'Antragsmaterial';

  @override
  String get kitMaterialsLocked => 'Tresor gesperrt — Material nicht verfügbar';

  @override
  String get kitLoadFail =>
      'Kit-Daten konnten nicht geladen werden (Netzwerk oder Server nicht erreichbar)';

  @override
  String get kitRepack => 'Neu packen';

  @override
  String get kitDelete => 'Kit löschen';

  @override
  String get kitConfirmDelete =>
      'Kontakte können künftig nicht mehr beanspruchen (bereits beanspruchte Inhalte lassen sich nicht widerrufen). Löschen?';

  @override
  String get kitDeleted => 'Kit gelöscht';

  @override
  String get kitDeleteFail => 'Löschen fehlgeschlagen, erneut versuchen';

  @override
  String get kitShareButton => 'Teilen / Bild speichern';

  @override
  String get kitCopyButton => 'Text kopieren';

  @override
  String get kitCopiedDone => 'Antragsmaterial kopiert';

  @override
  String get kitShareUnsupported =>
      'System-Teilen hier nicht verfügbar — nutze Text kopieren';

  @override
  String get kitContentTitle => 'Paketinhalt';

  @override
  String get kitRowsUnit => 'Zeilen';

  @override
  String get kitVaultPickShort => 'Tresor';

  @override
  String get kitFilesSection => 'Paketdateien (von allen Kits geteilt)';

  @override
  String get kitFilesEmpty =>
      'Beliebige Dateien wie Testamente oder Verträge anhängen — verschlüsselt gespeichert; Empfänger erhalten die Originale unter files/ nach dem Beanspruchen';

  @override
  String get kitFilesAdd => 'Dateien hinzufügen';

  @override
  String get kitContentHint =>
      'Live-Zählungen deiner Bibliothek; Auto-Repack hält das Paket synchron (Umbenennen, Hinzufügen, Löschen und Fotos lösen es aus).';

  @override
  String get kitAddNew => 'Neues Notfall-Kit';

  @override
  String get visitEmptyLight => 'Noch keine Besuche (Untersuchungen unten)';

  @override
  String get kitEmptyHint =>
      'Noch keine Kits — tippe unten rechts auf + für dein erstes';

  @override
  String get kitLimitHint => 'Kit-Limit erreicht';

  @override
  String get kitContactsUnit => 'Kontakte';

  @override
  String kitPendingN(Object n, Object date) {
    return '$n offene Anfrage(n) (früheste $date)';
  }

  @override
  String get kitConfigure => 'Notfall-Kit einrichten';

  @override
  String get kitEdit => 'Bearbeiten';

  @override
  String get kitRepacked => 'Neu gepackt';

  @override
  String get kitUnlockToView => 'Zum Ansehen entsperren';

  @override
  String get kitUnlockPassphraseLabel => 'Master-Passphrase';

  @override
  String get kitUnlocked => 'Entsperrt';

  @override
  String get kitUnlockFail =>
      'Falsche Passphrase oder Entsperren fehlgeschlagen';

  @override
  String get kitClaimedOn => 'beansprucht am';

  @override
  String get kitVetoedOn => 'abgelehnt am';

  @override
  String get receiptScanTooltip =>
      'Beleg scannen, um eine Transaktion hinzuzufügen';

  @override
  String get receiptScanBtn => 'Beleg scannen';

  @override
  String get regNickLabel => 'Spitzname';

  @override
  String get regAvatarLabel => 'Avatar';

  @override
  String get accProfileEntry => 'Name & Avatar';

  @override
  String get accProfileRefreshServer => 'Profil vom Server aktualisieren';

  @override
  String get accProfileRefreshConfirm =>
      'Löscht nur den lokalen Profil-Cache und lädt Spitznamen/Avatar neu vom Server. Andere Daten bleiben unberührt. Fortfahren?';

  @override
  String get accProfileRefreshDone => 'Profil vom Server aktualisiert';

  @override
  String get accProfileRefreshMissing =>
      'Kein Profil auf dem Server; speichere es zuerst auf einem anderen Gerät';

  @override
  String get accProfileSaved => 'Profil aktualisiert';

  @override
  String get accProfileNeedName => 'Name darf nicht leer sein';

  @override
  String get layoutEditEntry => 'Layout bearbeiten';

  @override
  String get avatarNotImage => 'Kein gültiges Bild, bitte ein anderes wählen';

  @override
  String get storageUsageTitle => 'Speicher (Gerät / Cloud)';

  @override
  String get storageLabelRecords => 'Verschlüsselte Einträge';

  @override
  String get storageLabelFiles => 'Dateien';

  @override
  String get storageLabelBackup => 'Backups';

  @override
  String get storageLabelSpace => 'Belegter Speicher';

  @override
  String get storagePieTitle => 'Cloud-Speicher-Aufschlüsselung';

  @override
  String get storageCountHint =>
      'Zählungen enthalten den noch nicht geleerten Papierkorb; Cloud-Summen gelten kontoweit (alle Geräte)';

  @override
  String get noteTitle => 'Schnellnotiz';

  @override
  String get noteFieldTitle => 'Titel (optional)';

  @override
  String get noteFieldContent => 'Inhalt';

  @override
  String get noteEmpty => 'Noch keine Notizen — tippe + zum Schreiben';

  @override
  String get dataAddMedia => 'Foto / Video / Audio / Datei';

  @override
  String get dataAddVault => 'Passwort / Ausweis / Bankkarte…';

  @override
  String get dataAddPlace => 'Ort';

  @override
  String get dataCatPhoto => 'Fotos';

  @override
  String get dataCatVideo => 'Videos';

  @override
  String get dataCatAudio => 'Audio';

  @override
  String get dataCatFile => 'Dateien';

  @override
  String get dataCatPlace => 'Orte';

  @override
  String get dataCatAdd => 'Hinzufügen';

  @override
  String get dataCatOrderEdit => 'Reihenfolge der Bibliothekskategorien';

  @override
  String get vaultBoxEmpty =>
      'Tresor ist leer — wähle Einträge aus den Tabs, um sie hier einzusperren';

  @override
  String get vaultBoxMoveOut => 'Aus dem Tresor nehmen';

  @override
  String get vaultBoxPickTitle =>
      'Eintrag zum Verschieben in den Tresor wählen';

  @override
  String get dataEmptyTitle => 'Deine Bibliothek ist leer';

  @override
  String get dataEmptyHint =>
      'Fotos, Passwörter, Ausweise, Karten, Orte, Notizen… hier aufbewahren; Gegenstände für extra Schutz in den Tresor verschieben.';

  @override
  String get singleTabTitle => 'Bereits in einem anderen Tab geöffnet';

  @override
  String get singleTabBody =>
      'Zur Datensicherheit wird nur ein Tab pro Browser unterstützt. Kehre zum offenen Tab zurück; nach dem Schließen diese Seite neu laden.';

  @override
  String get storageTotalUsed => 'Gesamt belegt';

  @override
  String get storageUnlimited => 'unbegrenzt';

  @override
  String get storageCloudUnavailable =>
      'Cloud-Nutzung erfordert eine angemeldete Sitzung (ältere Server nicht unterstützt)';

  @override
  String get receiptScanEmpty => 'Kein Belegtext erkannt';

  @override
  String get receiptScanNoAmount =>
      'Betrag nicht erkannt, bitte manuell eintragen';

  @override
  String get bellStyleTitle => 'Glockenton';

  @override
  String get bellStyleMarimba => 'Marimba (Standard)';

  @override
  String get bellStyleAlarm => 'Crescendo-Alarm';

  @override
  String get bellStyleAscending => 'Helles Aufsteigen';

  @override
  String get bellStyleBouncy => 'Springendes Staccato';

  @override
  String get bellStyleDuet => 'Marimba-Duett';

  @override
  String get bellStyleLullaby => 'Sanfte Kalimba';

  @override
  String get ocrTurnToText => 'In Text';

  @override
  String get ocrResultTitle => 'Erkannter Text';

  @override
  String get ocrWriteIn => 'In Eintrag schreiben';

  @override
  String get ocrCopy => 'Kopieren';

  @override
  String get ocrEmpty => 'Kein Text erkannt';

  @override
  String get ocrFailed =>
      'Erkennung fehlgeschlagen; erneut versuchen oder manuell eingeben';

  @override
  String get ocrNotSupported =>
      'Texterkennung wird auf diesem Gerät nicht unterstützt';

  @override
  String get ocrFbLink => 'Ungenau? Uns verbessern helfen';

  @override
  String get ocrFbDialogTitle => 'Erkennung verbessern helfen';

  @override
  String get ocrFbDialogBody =>
      'Die Feedback-E-Mail wird von unserem Support-Team gelesen; angehängte Belegfotos dienen ausschließlich der Verbesserung des Erkennungsalgorithmus. Du kannst Anhänge vor dem Senden in deiner Mail-App prüfen oder entfernen. Erkennungsinhalte werden nie automatisch hochgeladen — nur von dir selbst gesendete E-Mails verlassen dein Gerät.';

  @override
  String get ocrFbGo => 'Weiter';

  @override
  String get ocrFbMailSubject => '[OCR] Feedback zur Erkennungsqualität';

  @override
  String ocrFbMailBody(Object platform, Object version) {
    return 'Bitte beschreibe das Erkennungsproblem (Belegtyp, was falsch war):\n\n\nBitte hänge das Originalfoto des Belegs an (in deiner Mail-App hinzufügen) — dient ausschließlich der Verbesserung des Erkennungsalgorithmus.\n\n—\nApp-Version: $version\nPlattform: $platform';
  }

  @override
  String get groupSectionTitle => 'Familienfreigabe';

  @override
  String get groupPageTitle => 'Familienfreigabe';

  @override
  String get groupEmpty => 'Keine Gruppen';

  @override
  String get groupCreate => 'Gruppe erstellen';

  @override
  String get groupCreateHint => 'Gruppenname (z. B. Unser Zuhause)';

  @override
  String get groupJoin => 'Beitreten';

  @override
  String get groupJoinHint => 'Einladungscode eingeben';

  @override
  String get groupRoleReadwrite => 'Lesen & schreiben';

  @override
  String get groupRoleReadonly => 'Nur lesen';

  @override
  String get groupMembersTitle => 'Mitglieder';

  @override
  String get groupInvite => 'Einladen';

  @override
  String get groupInviteTitle => 'Mitglied einladen';

  @override
  String get groupInviteHint =>
      'Sende diesen Code oder QR an deine Familie. Einmalig, 7 Tage gültig.';

  @override
  String get groupInviteRoleLabel => 'Berechtigung des neuen Mitglieds';

  @override
  String get groupCopyCode => 'Code kopieren';

  @override
  String get groupCopied => 'Kopiert';

  @override
  String get groupCreated => 'Familiengruppe erstellt';

  @override
  String get groupJoined => 'Familiengruppe beigetreten';

  @override
  String get groupLeave => 'Verlassen';

  @override
  String get groupLeaveConfirm =>
      'Du siehst die geteilten Daten dieser Gruppe nicht mehr.';

  @override
  String get groupDissolve => 'Gruppe auflösen';

  @override
  String get groupDissolveConfirm =>
      'Alle Mitglieder verlieren unwiderruflich den Zugriff auf die geteilten Daten.';

  @override
  String get groupRemoveMember => 'Mitglied entfernen';

  @override
  String get groupRemoveConfirm =>
      'Das Mitglied sieht die geteilten Daten nicht mehr.';

  @override
  String get groupMakeReadwrite => 'Lesen & schreiben setzen';

  @override
  String get groupMakeReadonly => 'Nur lesen setzen';

  @override
  String get groupMeSuffix => ' (ich)';

  @override
  String get groupOwnerBadge => 'Eigentümer';

  @override
  String get bookShare => 'Mit Familiengruppe teilen';

  @override
  String get bookSharedTooltip => 'Mit Familie geteilt';

  @override
  String get ledgerPickBook => 'Buch wählen';

  @override
  String get ledgerMyBooks => 'Meine Bücher';

  @override
  String get ledgerFamilyBooks => 'Familienbücher';

  @override
  String get groupInvitesManage => 'Einladungen verwalten';

  @override
  String get groupInviteRevoke => 'Widerrufen';

  @override
  String get groupInviteRevokeConfirm =>
      'Dieser Einladungscode wird sofort ungültig.';

  @override
  String get groupInviteNone => 'Keine aktiven Einladungen';

  @override
  String groupInviteUsed(Object used, Object max) {
    return 'Benutzt $used/$max';
  }

  @override
  String get groupRotating => 'Gemeinsamer Schlüssel wird rotiert…';

  @override
  String get groupRotatedDone => 'Gemeinsamer Schlüssel rotiert';

  @override
  String groupRotateFailed(Object error) {
    return 'Rotation fehlgeschlagen: $error';
  }

  @override
  String get groupShareScope => 'Freigabeumfang';

  @override
  String get shareTreeEmpty => 'Noch nichts hier';

  @override
  String get shareRowInheritedTooltip =>
      'Durch einen übergeordneten Freigabebereich (Domäne/Kategorie) abgedeckt — zuerst die übergeordnete Freigabe aufheben, um diesen Eintrag anzupassen';

  @override
  String get shareTreeRecentLimit =>
      'Es werden nur die letzten 50 Einträge angezeigt';

  @override
  String get groupJoinOpenTitle => 'Neue Mitglieder zulassen';

  @override
  String get groupJoinOpenSub =>
      'Aus: alle Einladungscodes sind ausgesetzt; bestehende Mitglieder sind nicht betroffen';

  @override
  String get inviteStatusActive => 'Aktiv';

  @override
  String get inviteStatusUsed => 'Vollständig genutzt';

  @override
  String get inviteStatusExpired => 'Abgelaufen';

  @override
  String get inviteStatusRevoked => 'Widerrufen';

  @override
  String get groupRoleReadwriteSub =>
      'Kann Einträge hinzufügen, bearbeiten und eigene Inhalte teilen';

  @override
  String get groupRoleReadonlySub => 'Nur geteilte Inhalte ansehen';

  @override
  String get groupScanJoin => 'Zum Beitreten scannen';

  @override
  String get inviteShowQr => 'QR-Code anzeigen';

  @override
  String get groupMembersLoadError =>
      'Mitglieder konnten nicht geladen werden — wurdest du aus der Gruppe entfernt, sind lokale Kopien nur Referenz (unter Datenverwaltung löschen)';

  @override
  String get regModeInvite => 'Einladungscode';

  @override
  String get regEmail => 'E-Mail';

  @override
  String get regSendCode => 'Code senden';

  @override
  String get regModeOpen => 'Offene Registrierung';

  @override
  String get regVCodeLabel => 'E-Mail-Code';

  @override
  String get regOpenModeHint =>
      'Code gesendet. Gib den erhaltenen Code ein, um die Registrierung abzuschließen; Fehler zeigen den Servergrund (Fenster geschlossen / Kontingent voll).';

  @override
  String get accRegisterBody =>
      'Server-URL + Einladungscode (einmalig, vom Admin ausgestellt) + Master-Passwort. Richtet Sync und Verschlüsselung in einem Rutsch ein.';

  @override
  String get regSubmit => 'Registrieren';

  @override
  String get regDoneTitle => 'Registriert — Sync eingerichtet';

  @override
  String regDoneUser(Object id) {
    return 'Benutzer-ID: $id';
  }

  @override
  String get regDoneNext =>
      'Token gespeichert (oben kopieren; später über Verwalten → Konto → Kopplungscode-Einstellungen abrufbar). Verschlüsselung aktiv, erster Sync erledigt — nichts weiter zu tun.';

  @override
  String get regDoneNextV2 =>
      'Passwort gesetzt, Verschlüsselung aktiv, erster Sync abgeschlossen.\n\nFür die Anmeldung auf einem anderen Gerät in „Meine Geräte“ einen Kopplungscode erzeugen.';

  @override
  String get regSwitchTitle => 'Konto wechseln? Lokale Daten vorhanden';

  @override
  String get regSwitchBody =>
      'Dieses Gerät hält noch Daten und Schlüssel des aktuellen Kontos. Ein Wechsel würde diese Daten beim nächsten Sync zum neuen Konto übertragen. Empfohlen: lokale Daten löschen (Serverkopie des alten Kontos bleibt unberührt), dann neue Master-Passphrase festlegen und synchronisieren.';

  @override
  String get regSwitchWipe => 'Löschen & wechseln';

  @override
  String get accRegister => 'Konto erstellen';

  @override
  String get accCodeHint =>
      'Einmaliger Einladungscode, vom Admin in der Konsole ausgestellt — zur Erstellung eines neuen Kontos';

  @override
  String get accNewPassHint =>
      'Mind. 8 Zeichen; verschlüsselt deine Daten — bei Verlust mit dem Wiederherstellungscode zurücksetzen';

  @override
  String get accFieldUrl => 'Server-URL';

  @override
  String get accFieldInviteCode => 'Einladungscode';

  @override
  String get accFieldToken => 'Konto-Token';

  @override
  String get accFieldMasterPass => 'Master-Passwort';

  @override
  String get accScanLogin => 'Zum Anmelden scannen';

  @override
  String get accPairGenerate => 'Im Web anmelden (Code)';

  @override
  String get accPairLoginWeb => 'Mit Code anmelden';

  @override
  String get accPairCodeLogin => 'Anmelden';

  @override
  String get accPairCodeLabel => 'Kopplungscode';

  @override
  String get accPairCodeHint =>
      'Erzeuge einen 8-stelligen Code auf einem angemeldeten Telefon. 10 Minuten gültig, einmalig.';

  @override
  String get accPairLoginBody =>
      'Gib den Kopplungscode deines Telefons und die Master-Passphrase ein. Der Code wird nur gegen ein Sitzungs-Token getauscht; Daten brauchen weiterhin die Master-Passphrase. Lokale Daten des aktuellen Kontos werden gelöscht (Server unberührt), dann wird das Konto wiederhergestellt.';

  @override
  String get accPairCodeTitle => 'Web-Kopplungscode';

  @override
  String accPairCodeExpires(Object time) {
    return 'Gültig bis $time';
  }

  @override
  String get accPairCodeCopy => 'Kopieren';

  @override
  String get accPairCodeCopied => 'Code kopiert';

  @override
  String get accPairCodeRefresh => 'Code aktualisieren';

  @override
  String get accPairCodeInvalid => 'Ungültiger Code; neuen generieren';

  @override
  String get accPairCodeExpired =>
      'Code abgelaufen; aktualisieren und erneut versuchen';

  @override
  String get accPairLocked =>
      'Zu viele Versuche. Versuche es in 15 Minuten erneut.';

  @override
  String get accNeedFields => 'Alle Felder ausfüllen (Passwort ≥ 8 Zeichen)';

  @override
  String get accLoginTitle => 'Anmelden';

  @override
  String get accLoginNeedFields => 'Bitte alle Felder ausfüllen';

  @override
  String get accLoginBody =>
      'Master-Passwort eingeben zum Anmelden (Zugangsdaten aus QR)';

  @override
  String accResendIn(Object s) {
    return 'Erneut senden in $s Sek.';
  }

  @override
  String accCodeSent(Object delivery) {
    return 'Code gesendet ($delivery)';
  }

  @override
  String get accSwitch => 'Konto wechseln';

  @override
  String get devicesPairCodeExpires => 'Gültig bis';

  @override
  String get accAddDevice => 'Gerät hinzufügen';

  @override
  String get devicesTitle => 'Meine Geräte';

  @override
  String get devicesEmpty =>
      'Keine gekoppelten Geräte (dieses Gerät hat sich nicht per Kopplungscode angemeldet, oder der Server ist veraltet)';

  @override
  String devicesLoadFail(Object e) {
    return 'Laden fehlgeschlagen: $e';
  }

  @override
  String get devicesUnsupported =>
      'Server zu alt; Geräteverwaltung wird nicht unterstützt';

  @override
  String get deviceCurrent => 'Aktuell';

  @override
  String deviceLastUsed(Object t) {
    return 'Zuletzt aktiv: $t';
  }

  @override
  String get deviceRevoke => 'Widerrufen';

  @override
  String get deviceRevokeTitle => 'Gerätesitzung widerrufen';

  @override
  String get deviceRevokeBody =>
      'Nach dem Widerruf stoppt der Sync auf diesem Gerät sofort; seine lokalen Daten (inkl. Fotos und Schlüssel) werden beim nächsten Online-Kontakt automatisch gelöscht (unumkehrbar). Das Gerät muss dafür online kommen.';

  @override
  String get deviceRevokeCurrentBody =>
      'Dies ist das AKTUELLE Gerät! Nach dem Widerruf stoppt der Sync und ALLE lokalen Daten (inkl. Fotos und Schlüssel) werden beim nächsten Online-Kontakt gelöscht (unumkehrbar). Stelle sicher, dass lokal nichts mehr gebraucht wird.';

  @override
  String get deviceRevoked => 'Gerät widerrufen';

  @override
  String get deviceRevokeCurrentDone =>
      'Aktuelles Gerät widerrufen — lokale Daten werden beim nächsten Online-Sync gelöscht; zum Fortfahren neu koppeln';

  @override
  String get syncLocked => 'Gesperrt';

  @override
  String get syncSessionRevoked =>
      'Dieses Gerät wurde remote widerrufen — lokale Daten wurden gelöscht; neu koppeln oder neu anmelden';

  @override
  String get accRecoverTitle => 'Sync-Token wiederherstellen';

  @override
  String get accRecoverBody =>
      'Stelle dein Sync-Token über einen Code an deine gebundene E-Mail wieder her (altes Token wird widerrufen; Daten benötigen weiterhin deine Master-Passphrase)';

  @override
  String get accRecoverSendCode => 'Code senden';

  @override
  String get accRecoverCodeHint =>
      'Gib den 6-stelligen Code aus deiner E-Mail ein';

  @override
  String get accRecoverCodeSent =>
      'Code gesendet (falls dieses Postfach ein Konto hat)';

  @override
  String get accRecoverSubmit => 'Prüfen & neu ausstellen';

  @override
  String get accRecoverDone =>
      'Neues Token ausgestellt — im nächsten Schritt Master-Passphrase eingeben';

  @override
  String get accEmailLoginWrongPass =>
      'Falsches Passwort, bitte erneut versuchen';

  @override
  String get accEmailLoginTitle => 'Per E-Mail anmelden';

  @override
  String get accEmailLoginSend => 'Kopplungscode senden';

  @override
  String get accEmailLoginBody =>
      'Gib deine gebundene E-Mail ein; ein Kopplungscode wird gesendet (10 Minuten gültig)';

  @override
  String get accEmailLoginCodeSent =>
      'Code gesendet; prüfen Sie Ihren Posteingang';

  @override
  String get accEmailLoginCodeHint =>
      'Kopplungscode aus der E-Mail (10 Min. gültig)';

  @override
  String get accEmailLoginStep2Body =>
      'Gib den Kopplungscode aus deiner E-Mail und dein Master-Passwort ein';

  @override
  String get accLoginDone => 'Angemeldet';

  @override
  String get accRecoverEntry => 'Token wiederherstellen';

  @override
  String get accSwitchBody =>
      'Lokale Daten des aktuellen Kontos werden gelöscht (Server unberührt); danach neues Konto konfigurieren, dessen Schlüssel mit der Master-Passphrase wiederherstellen und synchronisieren.';

  @override
  String get accSwitchTokenHint =>
      'Das Token des Kontos: einmalig bei der Registrierung angezeigt, kopierbar über „Kopplungscode-Einstellungen“ am alten Gerät, oder durch Scannen dessen Migrations-QR';

  @override
  String get accSwitchPassHint => 'Master-Passphrase dieses Kontos';

  @override
  String get accSwitchDone => 'Gewechselt';

  @override
  String get accDelete => 'Konto löschen';

  @override
  String get accDeletePassHint => 'Master-Passwort zur Bestätigung eingeben';

  @override
  String get accDeleteWrongPass => 'Falsches Master-Passwort';

  @override
  String get accDeleteWarning =>
      'WARNUNG: ① ALLE Daten dieses Kontos auf dem Server (Sync-Daten / Fotos / Backups / geteilte Gruppen) werden endgültig gelöscht; ② gekaufte Berechtigungen (Stufe, Laufzeit) werden auf null gesetzt, nicht wiederherstellbar; ③ lokale Daten & Einstellungen werden ebenfalls gelöscht. Trotzdem löschen?';

  @override
  String get accDeleteNoConfig => 'Kein Konto auf diesem Gerät konfiguriert';

  @override
  String get accDeleteDone => 'Konto gelöscht; Gerät zurückgesetzt';

  @override
  String get accLock => 'Sperren';

  @override
  String get accSignOutDone =>
      'Abgemeldet: lokale Daten auf diesem Gerät wurden gelöscht';

  @override
  String get wipeLocalConfirmNew =>
      'Löscht ALLE lokalen Daten und Einstellungen und stellt den frischen Installationszustand wieder her. Serverdaten bleiben unberührt. Fortfahren?';

  @override
  String get gateSwitchRecover =>
      'Mit Konto-Token wiederherstellen (Konto wechseln)';

  @override
  String get gateSwitchRecoverHint =>
      'Konto-Token & Master-Passwort zur Hand? Stelle dieses Gerät direkt vom Server wieder her — kein Reset nötig.';

  @override
  String get gateNoRecoveryHint =>
      'Kein wiederherstellbarer Schlüssel auf diesem Gerät (lokaler Umschlag und Serverkonfiguration fehlen beide); die Passphrase kann nicht entsperren.';

  @override
  String get gateResetTitle => 'Gerät zurücksetzen';

  @override
  String get gateResetBody =>
      'Löscht alle lokalen Daten & Einstellungen zurück auf frische Installation (Server unberührt). Das ist der einzige Ausweg. Zurücksetzen?';

  @override
  String get subCloudBackup => 'Cloud-Backup';

  @override
  String get accBadToken =>
      'Ungültiges Token oder Server nicht erreichbar; prüfe die Server-URL und das Konto-Token';

  @override
  String get accAdminTokenRejected =>
      'Das ist das Admin-Token (SYNC_TOKEN) und kann sich nicht als Konto anmelden — nutze ein Benutzer-Token (aus Konsole/Registrierung)';

  @override
  String get quickCaptureTxn => 'Eintrag hinzufügen';

  @override
  String get quickCaptureItem => 'Gegenstand hinzufügen';

  @override
  String get quickCaptureVault => 'Tresor-Eintrag hinzufügen';

  @override
  String get placeFavAdd => 'Ort hinzufügen';

  @override
  String get clNew => 'Neue Liste';

  @override
  String get shareTreeOwnerScoped => 'Vom Eigentümer geteilt';

  @override
  String get quickCaptureSchedule => 'Termin hinzufügen';

  @override
  String get quickCaptureHealthVisit => 'Besuch';

  @override
  String get quickCaptureHealthMetric => 'Messwert';

  @override
  String get quickCaptureHealthMed => 'Medikament';

  @override
  String get quickCaptureHealthExam => 'Untersuchung';

  @override
  String get segBasic => 'Basis';

  @override
  String get segDetail => 'Details';

  @override
  String get segExtra => 'Mehr';

  @override
  String get segLink => 'Verknüpft & Erinnerungen';

  @override
  String get emptyTasksHint =>
      'Diese Aufgabenkarte verschwindet nach deinem ersten Eintrag';

  @override
  String get importBillTask => 'Rechnungen importieren';

  @override
  String get accStatusTitle => 'Kontostatus';

  @override
  String get accAccountManage => 'Kontoverwaltung';

  @override
  String get errAccNameEmpty => 'Kontoname ist erforderlich';

  @override
  String get errAccKindUnknown => 'Unbekannter Kontotyp';

  @override
  String get errAccCurrencyUnknown => 'Unbekannte Währung (gemeinsamer Satz)';

  @override
  String get errAccNotFound => 'Konto nicht gefunden oder gelöscht';

  @override
  String get errAccTransferSame =>
      'Die Konten der Umbuchung müssen unterschiedlich sein';

  @override
  String get errAccAmountPositive => 'Der Betrag muss positiv sein';

  @override
  String get errAccToAmountPositive => 'Der erhaltene Betrag muss positiv sein';

  @override
  String get errTxnKindInvalid => 'Muss Ausgabe oder Einnahme sein';

  @override
  String get errTxnAmountPositiveInt =>
      'Betrag muss eine positive Ganzzahl sein (Cent)';

  @override
  String get errTxnRefMissing => 'Buch/Kategorie ist erforderlich';

  @override
  String get errBookNameEmpty => 'Buchname ist erforderlich';

  @override
  String get errCatNameEmpty => 'Kategoriename ist erforderlich';

  @override
  String get errCatKindInvalid =>
      'Kategorieart muss Ausgabe oder Einnahme sein';

  @override
  String get errShareConflictAncestor =>
      'Dieser Eintrag ist durch eine übergeordnete Freigabe (Domäne/Kategorie) abgedeckt — entferne zuerst die übergeordnete Freigabe';

  @override
  String get errHibpKeyInvalid =>
      'HIBP-API-Schlüssel ungültig (Abo und Schlüssel prüfen)';

  @override
  String get errHibpRateLimited => 'HIBP-Ratenlimit — später erneut versuchen';

  @override
  String errHibpQueryFailed(Object status) {
    return 'Leak-Suche fehlgeschlagen (HTTP $status)';
  }

  @override
  String errHibpPasswordCheckFailed(Object status) {
    return 'Passwortprüfung fehlgeschlagen (HTTP $status)';
  }

  @override
  String get errHibpEmailInvalid => 'Ungültiges E-Mail-Format';

  @override
  String errKitContactsRange(Object max) {
    return 'Kontakte müssen zwischen 1 und $max liegen';
  }

  @override
  String get errKitSlotDuplicate =>
      'Doppelte Kontakt-Slots — anpassen und erneut versuchen';

  @override
  String get errKitConfigUnavailable =>
      'Lokale Konfiguration nicht verfügbar (Schlüssel gesperrt oder nicht eingerichtet)';

  @override
  String get errFcDirectionUnknown =>
      'Richtung muss Ausgabe oder Einnahme sein';

  @override
  String get errFcAmountPositive =>
      'Betrag muss eine positive Ganzzahl sein (Cent)';

  @override
  String get errFcDateFormat => 'Datum muss yyyy-MM-dd sein';

  @override
  String get errFcRepeatUnknown => 'Unbekannte Wiederholung';

  @override
  String get errFcUntilFormat => 'Wiederholungsende muss yyyy-MM-dd sein';

  @override
  String get errFcUntilBeforeDate =>
      'Wiederholungsende darf nicht vor dem Termin liegen';

  @override
  String get errFcCertaintyUnknown => 'Unbekannte Sicherheitsstufe';

  @override
  String get trashDomainForecast => 'Budget';

  @override
  String get ledgerSegBudget => 'Budget';

  @override
  String get quickCaptureForecast => 'Prognose hinzufügen';

  @override
  String get fcHint =>
      'Prognosen sind nur Schätzungen und können von den Ist-Werten abweichen; sie werden nie automatisch als Transaktionen erfasst.';

  @override
  String get fcPeriodTitle => 'Diesen Zeitraum erwartet';

  @override
  String get fcExpectedNet => 'Erwartet netto';

  @override
  String get fcProjectionTitle => 'Saldo-Projektion';

  @override
  String get fcScenarioConservative => 'Konservativ';

  @override
  String get fcScenarioNeutral => 'Neutral';

  @override
  String get fcScenarioOptimistic => 'Optimistisch';

  @override
  String fcLowestAt(Object date, Object amount) {
    return 'Tiefststand $date · $amount';
  }

  @override
  String fcShortfall(Object date, Object amount) {
    return 'Projektierter Fehlbetrag von $amount am $date — feste Ausgaben könnten dein Guthaben übersteigen';
  }

  @override
  String fcHorizonDays(Object n) {
    return 'Nächste $n Tage';
  }

  @override
  String get fcGroupExpired => 'Abgelaufen';

  @override
  String fcGroupSoonDays(Object n) {
    return 'Nächste $n Tage';
  }

  @override
  String get fcGroupPeriod => 'Dieser Zeitraum';

  @override
  String get fcGroupLater => 'Später';

  @override
  String get fcCertaintyCommitted => 'Fest';

  @override
  String get fcCertaintyLikely => 'Wahrscheinlich';

  @override
  String get fcCertaintyPossible => 'Möglich';

  @override
  String get fcRepeatNone => 'Einmalig';

  @override
  String get fcRepeatWeekly => 'Wöchentlich';

  @override
  String get fcRepeatMonthly => 'Monatlich';

  @override
  String get fcRepeatQuarterly => 'Vierteljährlich';

  @override
  String get fcRepeatYearly => 'Jährlich';

  @override
  String get fcFormNew => 'Neue Prognose';

  @override
  String get fcFormEdit => 'Prognose bearbeiten';

  @override
  String get fcFieldAmount => 'Betrag (Yuan)';

  @override
  String get fcFieldCategory => 'Kategorie';

  @override
  String get fcCategoryUnset => 'Unkategorisiert';

  @override
  String get fcFieldExpectedDate => 'Erwartet am';

  @override
  String get fcFieldRepeat => 'Wiederholung';

  @override
  String get fcFieldRepeatUntil => 'Wiederholen bis';

  @override
  String get fcRepeatUntilUnset => 'Kein Enddatum';

  @override
  String get fcFieldCertainty => 'Sicherheit';

  @override
  String get fcFieldAccount => 'Konto';

  @override
  String get fcAccountUnset => 'Nicht angegeben';

  @override
  String get fcFieldNote => 'Notiz';

  @override
  String get fcAmountInvalid => 'Betrag muss eine positive Zahl sein';

  @override
  String get fcFixedHint =>
      'Fixkosten kehren meist monatlich wieder — monatliche Wiederholung passt am besten';

  @override
  String get fcDeleteTitle => 'Prognose löschen';

  @override
  String get fcDeleteConfirm =>
      'Wird in den Papierkorb verschoben und ist jederzeit wiederherstellbar.';

  @override
  String get fcDetailTitle => 'Prognosendetail';

  @override
  String get fcNextOccurrence => 'Nächstes Mal';

  @override
  String get fcRecordNow => 'Jetzt erfassen';

  @override
  String get fcRecordHint =>
      'Befüllt das Transaktionsformular — erfasst wird erst nach deiner Bestätigung.';

  @override
  String get fcEmpty =>
      'Noch keine Prognosen. Tippe + für Miete, Gehalt, Bonus und mehr.';

  @override
  String get fcPurge => 'Abgelaufene entfernen';

  @override
  String fcPurgeDone(Object n) {
    return '$n entfernt';
  }

  @override
  String get fcPurgeNone => 'Nichts abgelaufen';

  @override
  String get fcExpiredTag => 'Abgelaufen (nicht erfasst)';

  @override
  String get errVisitDateFormat => 'Besuchsdatum muss yyyy-MM-dd sein';

  @override
  String get errVisitFollowupDateFormat => 'Folgetermin muss yyyy-MM-dd sein';

  @override
  String get errMetricDateFormat => 'Messdatum muss yyyy-MM-dd sein';

  @override
  String get errMetricTypeEmpty => 'Messwerttyp ist erforderlich';

  @override
  String get errMetricValueEmpty => 'Wert ist erforderlich';

  @override
  String errMedTimesCount(Object max) {
    return 'Tägliche Einnahmen müssen zwischen 1 und $max liegen';
  }

  @override
  String get errMedTimeFormat => 'Zeit muss HH:mm sein';

  @override
  String get errMedStartDateFormat => 'Startdatum muss yyyy-MM-dd sein';

  @override
  String get errMedEndDateFormat => 'Enddatum muss yyyy-MM-dd sein';

  @override
  String get errMedEndBeforeStart =>
      'Enddatum darf nicht vor dem Startdatum liegen';

  @override
  String get errExamDateFormat => 'Untersuchungsdatum muss yyyy-MM-dd sein';

  @override
  String get errExamKindEmpty => 'Untersuchungsart ist erforderlich';

  @override
  String get errItemKindEmpty => 'Art ist erforderlich';

  @override
  String get errItemRefEmpty => 'Gegenstand ist erforderlich';

  @override
  String get errItemNameEmpty => 'Gegenstandsname ist erforderlich';

  @override
  String get errItemCategoryEmpty => 'Kategorie ist erforderlich';

  @override
  String get errItemQuantityMin => 'Menge muss ≥ 1 sein';

  @override
  String get errItemReturnDaysMin => 'Rückgabe-/Testtage müssen ≥ 1 sein';

  @override
  String get errItemStatusEmpty => 'Status ist erforderlich';

  @override
  String get errItemNotFound => 'Gegenstand nicht gefunden oder gelöscht';

  @override
  String get errEventTypeEmpty => 'Ereignisart ist erforderlich';

  @override
  String get errEventDateFormat => 'Datum muss yyyy-MM-dd sein';

  @override
  String get errEventReturnDateFormat =>
      'Voraussichtliches Rückgabedatum muss yyyy-MM-dd sein';

  @override
  String get errIcatNameEmpty => 'Kategoriename ist erforderlich';

  @override
  String get errIcatKindEmpty => 'Art ist erforderlich';

  @override
  String get errSchTitleEmpty => 'Titel ist erforderlich';

  @override
  String get errSchDateFormat => 'Datum muss yyyy-MM-dd sein';

  @override
  String get errSchTimeFormat => 'Zeit muss HH:mm sein';

  @override
  String get errSchKindUnknown => 'Unbekannter Typ';

  @override
  String get errSchRepeatUnknown => 'Unbekannte Wiederholung';

  @override
  String get errVltSiteEmpty => 'Name ist erforderlich';

  @override
  String get errVltUserEmpty => 'Konto ist erforderlich';

  @override
  String get errVltSecretEmpty => 'Geheimnis/Nummer ist erforderlich';

  @override
  String get errVltTypeUnknown => 'Unbekannter Eintragstyp';

  @override
  String get errVltTotpBase32 => 'TOTP-Geheimnis muss Base32 sein';

  @override
  String get errMkPassSet =>
      'Master-Passphrase ist bereits gesetzt (bitte Änderungsfunktion nutzen)';

  @override
  String get errMkPassUnset => 'Master-Passphrase ist noch nicht gesetzt';

  @override
  String get errMkUnavailable =>
      'Verschlüsselung nicht bereit — mit Master-Passphrase wiederherstellen';

  @override
  String get errGkInviteBad => 'Einladungscode falsch oder Umschlag beschädigt';

  @override
  String get errGkEnvelopeBad =>
      'Gruppen-Umschlag ließ sich nicht öffnen (Schlüssel falsch oder kein Empfänger)';

  @override
  String get errGkContentBad => 'Inhalt des Gruppen-Umschlags ungültig';

  @override
  String get errCbKeyUnavailable =>
      'Verschlüsselung nicht bereit (zuerst mit Passphrase wiederherstellen)';

  @override
  String get errCbFormatBad => 'Format des Backup-Inhalts stimmt nicht überein';

  @override
  String get errNetUnreachable =>
      'Server nicht erreichbar. Prüfe die Netzwerkverbindung und die Serveradresse. Wenn der Fehler direkt nach der Installation der App weiter auftritt, erlaube den Netzwerkzugriff in den Systemeinstellungen (Funkdaten / Lokales Netzwerk) und versuche es erneut.';

  @override
  String get errMedNameEmpty => 'Medikamentenname ist erforderlich';

  @override
  String get errMemberNameEmpty => 'Mitgliedsname darf nicht leer sein';

  @override
  String get errGkPhotoFekFail =>
      'Foto-Schlüssel ließ sich nicht entpacken (lokaler Schlüssel falsch) — vor dem Teilen Schlüssel wiederherstellen';

  @override
  String get errSyncNotConfigured =>
      'Bitte zuerst Serveradresse und Token konfigurieren';

  @override
  String get errE2eeAlreadyEnabled =>
      'E2EE ist auf dem Server bereits aktiviert — tippe auf „Mit Master-Passwort entsperren\" und gib das ursprüngliche Passwort ein. Erneutes Aktivieren erzeugt einen neuen Schlüssel und macht alte Daten unlesbar';

  @override
  String get errE2eeLocalDataNoEnvelope =>
      'Dieses Gerät enthält Daten, die mit einem alten Schlüssel verschlüsselt sind, aber der Server hat kein passendes Schlüsselumschlag. Erneutes Aktivieren macht diese Daten dauerhaft unlesbar. Verbinde dich mit dem ursprünglichen Server (Konto wechseln + ursprüngliches Passwort) oder wähle „Lokale Daten löschen\"';

  @override
  String get errE2eeOtherDeviceEnabled =>
      'Ein anderes Gerät hat E2EE zuerst aktiviert. Tippe auf „Mit Master-Passwort entsperren\" und nutze das ursprüngliche Passwort — erneutes Aktivieren macht alte Daten unlesbar';

  @override
  String get errE2eeEnvelopeMissing =>
      'Kein Schlüsseluumschlag auf dem Server (zuerst auf dem Originalgerät aktivieren)';

  @override
  String get errE2eeEnvelopeIncomplete =>
      'Server-Schlüsseluumschlag unvollständig (wrapped_dek fehlt)';

  @override
  String get errE2eeRecoveryUnsupported =>
      'Serverversion unterstützt keine Wiederherstellungscodes — zuerst Server aktualisieren';

  @override
  String get errE2eeRecoveryEnvelopeMissing =>
      'Kein Wiederherstellungs-Umschlag auf dem Server (zuerst auf dem Originalgerät erzeugen)';

  @override
  String get errE2eeRecoveryEnvelopeIncomplete =>
      'Server-Wiederherstellungs-Umschlag unvollständig (wrapped_dek fehlt)';

  @override
  String get errE2eeNoLocalRecoveryEnvelope =>
      'Kein Wiederherstellungs-Umschlag auf diesem Gerät';

  @override
  String get errE2eeKeyMismatchServer =>
      'Der lokale Schlüssel passt nicht zum Server-Umschlag und das Passwort kann ihn nicht entschlüsseln. Der alte lokale Schlüssel ist deaktiviert; entsperre mit dem aktuellen Master-Passwort des Servers oder nutze einen Wiederherstellungscode';

  @override
  String get errE2eePassWrong =>
      'Falsches Passwort (der Server-Umschlag wurde ebenfalls versucht). Falls du kürzlich auf einem anderen Gerät geändert hast, gib das neueste ein; andernfalls Netzwerk prüfen und erneut versuchen';

  @override
  String get errE2eeLockedHint =>
      'Gesperrt — Master-Passwort eingeben zum Entsperren und automatischen Synchronisieren';

  @override
  String get errE2eeDecryptMismatch =>
      'Entschlüsselung fehlgeschlagen: lokaler Schlüssel passt nicht zum Server-Chiffretext — nutze auf neuem Gerät/Neuinstallation „Mit Master-Passwort entsperren\"';

  @override
  String get errGroupKeyEnvelopeMissing =>
      'Diesem Gerät fehlt der Gruppen-Schlüsseluumschlag — mit Einladungscode neu beitreten';

  @override
  String errGroupMemberKeysMissing(String count) {
    return 'Identitäts-Public-Keys von Mitgliedern fehlen ($count) — Rotation abgebrochen';
  }

  @override
  String get errGroupMemberKeysUnavailable =>
      'Identitäts-Public-Keys der Mitglieder nicht abrufbar — Rotation nicht verfügbar';

  @override
  String get errGroupInviteEnvelopeMissing =>
      'Der Einladung fehlt der Schlüsseluumschlag';

  @override
  String get errGroupKeyNotReady =>
      'Gruppe beigetreten, aber der Gruppenschlüssel ist noch nicht bereit';

  @override
  String get errGroupKeyUnavailable =>
      'Gruppenschlüssel nicht verfügbar — bitte Gruppe neu betreten';

  @override
  String get errSubCategoryCreateFailed =>
      'Kategorie konnte nicht erstellt werden';

  @override
  String get errGkInviteNoEnvelope =>
      'Einladung ohne Schlüssel-Umschlag — Eigentümer um eine neue Einladung bitten';

  @override
  String get errGkJoinKeysPending =>
      'Gruppe beigetreten, aber ihr Schlüssel ist noch nicht bereit — Sync erneut versuchen oder Eigentümer um Rotation und neue Einladung bitten';

  @override
  String get errGkRotateMembersMissing =>
      'Einige Mitglieder haben keinen Identitätsschlüssel; Rotation abgebrochen — bitte zuerst Schlüssel einrichten lassen';

  @override
  String get forgetTitle => 'Kurznotizen (verbrennend)';

  @override
  String get forgetLocalOnly => 'Nur dieses Gerät';

  @override
  String get forgetHint => 'Notier’s — bei Fälligkeit verbrannt…';

  @override
  String get forgetAdd => 'Notieren (Standard-TTL)';

  @override
  String get forgetOptions => 'Notizoptionen';

  @override
  String get forgetDirectionLabel => 'Richtung';

  @override
  String get forgetDirNone => 'Keine';

  @override
  String get forgetDirOut => 'Verliehen';

  @override
  String get forgetDirIn => 'Geliehen';

  @override
  String get forgetAmountLabel => 'Betrag (optional)';

  @override
  String get forgetAmountInvalid => 'Ungültiger Betrag';

  @override
  String get forgetNeedContent => 'Schreibe zuerst etwas';

  @override
  String get forgetSave => 'Speichern';

  @override
  String get forgetTtlLabel => 'Behalten für';

  @override
  String forgetTtlDays(Object days) {
    return '$days T.';
  }

  @override
  String get forgetTtlCustom => 'Benutzerdefiniert';

  @override
  String forgetTtlCustomLabel(Object max) {
    return 'Tage (1–$max)';
  }

  @override
  String forgetTtlInvalid(Object max) {
    return 'Tage müssen zwischen 1 und $max liegen';
  }

  @override
  String get forgetSaveOptions => 'Optionen speichern';

  @override
  String get forgetEmpty =>
      'Nichts offen — notiere eine Zeile; bei Fälligkeit verbrannt';

  @override
  String get forgetBurnToday => 'Verbrennt heute';

  @override
  String get forgetBurnTomorrow => 'Verbrennt morgen';

  @override
  String forgetBurnInDays(Object days) {
    return '$days T. übrig';
  }

  @override
  String get forgetBurnNow => 'Brennt';

  @override
  String get forgetSettleTooltip => 'Begleichen (jetzt verbrennen)';

  @override
  String get forgetBurned => 'Verbrannt';

  @override
  String forgetAdded(Object days) {
    return 'Notiert — verbrennt in $days T.';
  }

  @override
  String get vltTypePasskey => 'Passkey';

  @override
  String get vltSitePasskey => 'Website oder Dienst';

  @override
  String get vltFieldRecovery => 'Wiederherstellungscodes (optional)';

  @override
  String get vltAuthenticator => 'Passkey gespeichert in';

  @override
  String get vltAuthIcloud => 'iCloud-Schlüsselbund';

  @override
  String get vltAuthBrowser => 'Browser oder Telefon';

  @override
  String get vltAuthHardware => 'Hardware-Sicherheitsschlüssel';

  @override
  String get vltAuthManager => 'Passwort-Manager';

  @override
  String get vltAuthOther => 'Sonstige';

  @override
  String get accE2eeIgnoreBtn => 'Alte Daten ignorieren';

  @override
  String get placeKindName => 'Orte';

  @override
  String get placeAddAction => 'Ort hinzufügen';

  @override
  String get placeEmpty =>
      'Noch keine gespeicherten Orte — Restaurants, Geheimtipps, jeden Lieblingsplatz';

  @override
  String get placeGroupUngrouped => 'Ohne Gruppe';

  @override
  String get placeFormAdd => 'Ort hinzufügen';

  @override
  String get placeFormEdit => 'Ort bearbeiten';

  @override
  String get placeFieldName => 'Ortsname';

  @override
  String get placeFieldNote => 'Notiz (optional)';

  @override
  String get placeFieldGroup => 'Gruppe (optional)';

  @override
  String get placeAdded => 'Gespeichert';

  @override
  String get placeUpdated => 'Aktualisiert';

  @override
  String get placeDeleted => 'Gelöscht';

  @override
  String placeDeleteConfirm(Object name) {
    return '„$name“ löschen?';
  }

  @override
  String get placeDeleteImpact =>
      'Nur dieser Favorit wird entfernt; andere Daten sind unberührt.';

  @override
  String get clPageTitle => 'Checklisten';

  @override
  String get clCreate => 'Neue Checkliste';

  @override
  String get clPresetSection => 'Vorlagen';

  @override
  String get clMySection => 'Meine Checklisten';

  @override
  String get clMyEmpty =>
      'Noch keine eigenen Listen — Reisvorbereitung, Projektcheck… unten erstellen';

  @override
  String clSubtitle(Object n) {
    return '$n Einträge';
  }

  @override
  String clSubtitleRich(Object n) {
    return '$n Einträge · mit Anleitungen';
  }

  @override
  String get clCreateTitle => 'Neue Checkliste';

  @override
  String clEditTitle(Object t) {
    return '„$t“ bearbeiten';
  }

  @override
  String get clFieldTitle => 'Checklisten-Titel';

  @override
  String get clFieldItem => 'Eintrag';

  @override
  String get clFieldDetail => 'Notiz (optional — Vorgehen / Hinweise)';

  @override
  String get clAddItem => 'Eintrag hinzufügen';

  @override
  String get clEdit => 'Checkliste bearbeiten';

  @override
  String get clResetChecks => 'Haken zurücksetzen';

  @override
  String get clResetDone => 'Zurückgesetzt — bereit für den nächsten Durchlauf';

  @override
  String get clCreated => 'Checkliste erstellt';

  @override
  String get clSaved => 'Checkliste gespeichert';

  @override
  String get clGone => 'Checkliste nicht gefunden (evtl. gelöscht)';

  @override
  String get clErrTitleEmpty => 'Titel darf nicht leer sein';

  @override
  String get clErrNoItems => 'Mindestens ein Eintrag ist erforderlich';

  @override
  String get placeFieldAddress => 'Adresse (optional)';

  @override
  String get placeFieldAddressHint =>
      'z. B. Zhongshan-Str. 88 (antippen zum Navigieren)';

  @override
  String get placeFieldCoord => 'Koordinaten (optional)';

  @override
  String get placeFieldCoordHint =>
      'Karten-Teillink oder Koordinaten einfügen, z. B. 39.9042, 116.4074';

  @override
  String get albumTitle => 'Bibliothek';

  @override
  String get albumEmpty =>
      'Noch nichts — tippe + zum Hinzufügen (Foto / Video / Audio / Datei, Ende-zu-Ende-verschlüsselt)';

  @override
  String get albumAddPhoto => 'Andenken hinzufügen';

  @override
  String get albumRecStart => 'Aufnahme starten';

  @override
  String get albumRecRunning => 'Aufnahme… tippe „Stop“ zum Speichern';

  @override
  String get albumRecHint =>
      'Die Aufnahme wird verschlüsselt in Andenken gespeichert (nur auf diesem und synchronisierten Geräten sichtbar)';

  @override
  String get albumFormatsHint =>
      'Dateien: PDF / Word / Excel / PPT / TXT / Markdown / CSV / JSON / ZIP; Audio & Video: MP3 / M4A / WAV / MP4 / MOV und mehr; bis 128MB je Datei, Ende-zu-Ende-verschlüsselt';

  @override
  String get attachSectionTitle => 'Anhänge (Ende-zu-Ende-verschlüsselt)';

  @override
  String get attachOcrHint =>
      'Tippe auf ein Foto für die Vorschau — Texterkennung in der Vorschau verfügbar';

  @override
  String get attachAddPhoto => 'Foto';

  @override
  String get attachAddVideo => 'Video';

  @override
  String get attachAddRec => 'Audio';

  @override
  String get attachAddFile => 'Datei';

  @override
  String get attachAdd => 'Anhang hinzufügen';

  @override
  String get attachOpen => 'Öffnen';

  @override
  String attachBadType(Object ext) {
    return 'Typ .$ext nicht unterstützt (PDF/Office/TXT/ZIP etc. möglich)';
  }

  @override
  String get attachRec => 'Aufnehmen';

  @override
  String get attachRecStop => 'Stopp';

  @override
  String get attachMicDenied =>
      'Mikrofonberechtigung verweigert (in Systemeinstellungen erlauben und erneut versuchen)';

  @override
  String get attachVideo => 'Video';

  @override
  String get attachTooLarge =>
      'Datei überschreitet das 128MB-Limit (kürzeren Clip wählen oder komprimieren)';

  @override
  String get videoSourceTitle => 'Videoquelle wählen';

  @override
  String get videoSourceRecord => 'Video aufnehmen';

  @override
  String get videoSourceFromGallery => 'Aus Galerie';

  @override
  String get videoSourceFilter => 'Videodateien';

  @override
  String mapOpenIn(Object a) {
    return '„$a“ in Karten öffnen';
  }

  @override
  String get mapOpenFailed =>
      'Karten konnten nicht geöffnet werden (App nicht installiert?)';

  @override
  String get mapAmap => 'Amap';

  @override
  String get mapBaidu => 'Baidu Maps';

  @override
  String get mapApple => 'Apple Maps';

  @override
  String get mapGoogle => 'Google Maps';

  @override
  String get notifyTapStopBell =>
      'Tippe diese Benachrichtigung, um die Glocke zu stoppen';

  @override
  String get rebootHintTitle => 'Zu Erinnerungen nach einem Neustart';

  @override
  String get rebootHintBody =>
      'Manche Handys (z. B. Xiaomi/Redmi) blockieren den Autostart von Apps nach dem Neustart, sodass geplante Erinnerungen stumm bleiben können. Erlaube in den Systemeinstellungen den Autostart dieser App, um sie wiederherzustellen. Solange das Telefon nicht neu startet, funktionieren die Erinnerungen normal. Deine Entscheidung.';

  @override
  String get clCopy => 'Liste kopieren';

  @override
  String get clCopied =>
      'In „Meine Listen“ kopiert — benenne sie nach Belieben';

  @override
  String get clCopySuffix => ' (Kopie)';

  @override
  String get clExpandAll => 'Alle ausklappen';

  @override
  String get clCollapseAll => 'Alle einklappen';

  @override
  String get clResetPreset => 'Auf Vorlage zurücksetzen';

  @override
  String get clResetPresetConfirm =>
      'Nur diese Liste wird zurückgesetzt: Titel und Einträge kehren zur Werksvorlage; aktuelle Haken und deine Änderungen werden verworfen.';

  @override
  String get overviewIncomeStructure => 'Einnahmenstruktur';

  @override
  String get overviewExpenseLayers => 'Ausgaben-Schichten';

  @override
  String get overviewFixedExpense => 'Fixkosten';

  @override
  String get overviewVariableExpense => 'Variable Kosten';

  @override
  String get overviewFixedTag => 'Fix';

  @override
  String get overviewTrend => 'Verläufe';

  @override
  String get overviewCashFlow => 'Geldfluss';

  @override
  String get overviewNetWorth => 'Nettovermögen';

  @override
  String get accountsAssets => 'Aktiva';

  @override
  String get accountsLiabilities => 'Passiva';

  @override
  String get kindCounterparty => 'Gegenpartei';

  @override
  String get ledgerSegOverview => 'Übersicht';

  @override
  String get ledgerSegDetail => 'Detail';

  @override
  String get ledgerSegAccounts => 'Konten';

  @override
  String get filterBooks => 'Bücher';

  @override
  String get filterAccounts => 'Konten';

  @override
  String get filterPeriodWeek => 'Woche';

  @override
  String get filterPeriodMonth => 'Monat';

  @override
  String get filterPeriodQuarter => 'Quartal';

  @override
  String get filterPeriodYear => 'Jahr';

  @override
  String get bookHidden => 'Ausgeblendet';

  @override
  String get bookShow => 'Anzeigen';

  @override
  String get bookHide => 'Ausblenden';

  @override
  String get accHidden => 'Ausgeblendet';

  @override
  String get accShow => 'Anzeigen';

  @override
  String get accHide => 'Ausblenden';

  @override
  String get bookClosed => 'Abgeschlossen';

  @override
  String get prefWeekStart => 'Woche beginnt am';

  @override
  String get prefWeekStartMon => 'Montag';

  @override
  String get prefWeekStartSun => 'Sonntag';

  @override
  String get admCancel => 'Abbrechen';

  @override
  String get admCopy => 'Kopieren';

  @override
  String get admOk => 'OK';

  @override
  String get admUserEmail => 'E-Mail';

  @override
  String get formDiscardChangesHint =>
      'Dieses Formular hat ungespeicherte Änderungen. Verwerfen?';

  @override
  String get formDiscardChangesConfirm => 'Verwerfen';

  @override
  String get categoryTier1 => 'Kategorie';

  @override
  String get hierarchyCardTitle => 'Bedürfnis-Ebenen-Verteilung';

  @override
  String get categoryTier2 => 'Unterkategorie (optional)';

  @override
  String get categoryTier2None => 'Nur Hauptebene';

  @override
  String get regConfiguring =>
      'Ende-zu-Ende-Verschlüsselung wird eingerichtet…';

  @override
  String get accStatusTierExpiry => 'Gültig bis';

  @override
  String get entTierNoExpiry => 'Dauerhaft';

  @override
  String get loginProgress => 'Anmelden…';

  @override
  String syncProgressBanner(Object count) {
    return 'Daten werden synchronisiert… ($count Zeilen geladen)';
  }

  @override
  String get helpDataCollectionTitle => 'Erhebung personenbezogener Daten';

  @override
  String get helpDataSharingTitle => 'Weitergabe an Dritte';

  @override
  String get helpPermissionsTitle => 'Systemberechtigungen';

  @override
  String get helpDisclaimerTitle => 'Haftungsausschluss';

  @override
  String get helpDcCollectGroup => 'Daten, die wir erheben';

  @override
  String get helpDcNotCollectGroup => 'Daten, die wir niemals erheben';

  @override
  String get helpDcLogsGroup => 'Protokolle (30 Tage rollierend)';

  @override
  String get helpDcRowEmail => 'E-Mail-Adresse';

  @override
  String get helpDcRowEmailP =>
      'Registrierung, Login-Verifizierung, Kontowiederherstellung, Servicehinweise';

  @override
  String get helpDcRowUsage => 'Nutzung (Speicher-Bytes / Zeilenanzahl)';

  @override
  String get helpDcRowUsageP => 'Kontingentverwaltung und Nutzungsanzeige';

  @override
  String get helpDcRowActive => 'Letzte Aktivität';

  @override
  String get helpDcRowActiveP =>
      'Servicebetrieb, Berechnung der Wartefrist des Notfall-Kits';

  @override
  String get helpDcRowDevice => 'Geräteplattform und -name';

  @override
  String get helpDcRowDeviceP =>
      'Geräteverwaltung (sichtbar unter „Meine Geräte“)';

  @override
  String get helpDcRowProfile => 'Spitzname und Avatar';

  @override
  String get helpDcRowProfileP =>
      'Mitgliedererkennung in der Familiengruppe (Ende-zu-Ende-verschlüsselt gespeichert)';

  @override
  String get helpDcRowOcr => 'Feedback zur Erkennungsqualität';

  @override
  String get helpDcRowOcrP =>
      'Nur wenn du aktiv eine Feedback-E-Mail sendest — angehängte Belege dienen ausschließlich der Verbesserung';

  @override
  String get helpDcNoContent => 'Deine Dateninhalte';

  @override
  String get helpDcNoContentP =>
      'Ende-zu-Ende-verschlüsselt — der Server kann sie nicht lesen';

  @override
  String get helpDcNoContacts => 'Kontakte / Standort / Foto-Infos';

  @override
  String get helpDcNoContactsP => 'Werden nie erhoben oder hochgeladen';

  @override
  String get helpDcNoTrackers => 'Werbe-IDs / Geräte-IDs';

  @override
  String get helpDcNoTrackersP => 'Werden nie erhoben';

  @override
  String get helpDcNoBehavior => 'Verhaltens-Tracking / Klickströme';

  @override
  String get helpDcNoBehaviorP => 'Werden nie erhoben; keine Drittanalyse';

  @override
  String get helpDcRowLog => 'IP-Adresse und Anforderungspfad';

  @override
  String get helpDcRowLogP =>
      'Nur zur Sicherheitsanalyse; automatische Löschung nach 30 Tagen';

  @override
  String get helpDcRequired => 'Erforderlich';

  @override
  String get helpDcOptional => 'Optional';

  @override
  String get helpDcFooter =>
      'Diese Liste folgt Art. 17 des Personal Information Protection Law der VR China. Details siehe Datenschutzerklärung.';

  @override
  String get helpDsIntro =>
      'Außer in den folgenden Fällen geben wir deine personenbezogenen Daten an keine Dritten weiter.';

  @override
  String get helpDsMail => 'E-Mail-Versand (Aliyun)';

  @override
  String get helpDsMailP =>
      'Zweck: Versand von Bestätigungscodes, Kopplungscodes und Notfall-Kit-Hinweisen. Weitergegeben: E-Mail-Adresse des Empfängers. Als Versandkanal nutzen wir Aliyun DirectMail.';

  @override
  String get helpDsPay => 'Zahlungsanbieter (Apple / Google / Paddle)';

  @override
  String get helpDsPayP =>
      'Zweck: Abwicklung von Abo-Zahlungen. Weitergegeben: Bestellinformationen (niemals deine Dateninhalte). Die Zahlung wird direkt vom Anbieter abgewickelt; wir speichern keine Zahlungsdaten.';

  @override
  String get helpDsNoSell => 'Kein Datenverkauf';

  @override
  String get helpDsNoSellP =>
      'Wir verkaufen oder vermitteln deine personenbezogenen Daten niemals.';

  @override
  String get helpDsNoAds => 'Keine Werbung';

  @override
  String get helpDsNoAdsP =>
      'Keine Werbung, keine Analyse-SDKs von Drittanbietern, kein Verhaltens-Tracking.';

  @override
  String get helpDsNoTrain => 'Kein KI-Training';

  @override
  String get helpDsNoTrainP =>
      'Deine Daten sind Ende-zu-Ende-verschlüsselt; wir können nicht darauf zugreifen — erst recht nicht für Modelltraining.';

  @override
  String get helpPermCamera => 'Kamera (Foto aufnehmen)';

  @override
  String get helpPermCameraP =>
      'Nur wenn du ein Foto als Anhang aufnimmst — nie im Hintergrund.';

  @override
  String get helpPermPhotos => 'Fotomediathek (Foto wählen)';

  @override
  String get helpPermPhotosP =>
      'Beim Hinzufügen von Foto-Anhängen — nur die von dir gewählten Fotos, nie ein kompletter Scan.';

  @override
  String get helpPermNotif =>
      'Mitteilungen (Termin-/Medikamenten-Erinnerungen)';

  @override
  String get helpPermNotifP =>
      'Lokale Erinnerungen auf dem Gerät — ohne Netzwerkkommunikation.';

  @override
  String get helpPermNetwork => 'Netzwerk (Datensynchronisierung)';

  @override
  String get helpPermNetworkP =>
      'Kommuniziert mit dem Cloud-Sync-Server — für Ende-zu-Ende-verschlüsselte Synchronisierung und Backup.';

  @override
  String get helpPermBiometric => 'Biometrie (Face ID / Fingerabdruck)';

  @override
  String get helpPermBiometricP =>
      'Ruft nur die systemeigene Biometrie auf — die App speichert niemals Fingerabdruck- oder Gesichtsdaten und erhält nur ein Erfolgs-/Missergebnis; das Entsperr-Token bleibt im sicheren Systemspeicher.';

  @override
  String get helpPermFooter =>
      'Das sind alle Systemberechtigungen, die diese App anfragt. Wir fragen niemals: Kontakte, Hintergrund-Standort oder Hintergrund-Zugriff auf die Zwischenablage.';

  @override
  String get helpDiscHealth => 'Gesundheitsaufzeichnungen';

  @override
  String get helpDiscHealthP =>
      'Die Gesundheitsfunktionen erfassen, erinnern und archivieren nur Besuche, Medikamente und Befunde. Sie stellen keinen medizinischen Rat, keine Diagnose und keine Therapie dar. Bitte ärztlichen Rat einholen.';

  @override
  String get helpDiscSecurity => 'Datensicherheit';

  @override
  String get helpDiscSecurityP =>
      'Deine Daten sind Ende-zu-Ende-verschlüsselt. Bewahre Master-Passphrase und Wiederherstellungssatz sicher auf — bei Verlust sind serverseitige Daten nicht wiederherstellbar. Exportiere regelmäßig Sicherungen.';

  @override
  String get helpDiscAvail => 'Verfügbarkeit';

  @override
  String get helpDiscAvailP =>
      'Deine Daten liegen standardmäßig auf deinem Gerät; ein Cloud-Ausfall beeinträchtigt Erfassen und Ansehen auf diesem Gerät nicht. Die Haftung für Ausfälle ist auf die in den letzten 12 Monaten gezahlten Gebühren begrenzt.';

  @override
  String get helpDiscUser => 'Deine Verantwortung';

  @override
  String get helpDiscUserP =>
      'Für die Richtigkeit deiner Eingaben bist du verantwortlich. Speichere keine rechtswidrigen Inhalte.';

  @override
  String get helpDiscScope => 'Umfang des Haftungsausschlusses';

  @override
  String get helpDiscScopeP =>
      'Soweit gesetzlich zulässig, haften wir nicht für indirekte Schäden oder entgangenen Gewinn. Datenverlust durch vergessene Passphrase ist eine Eigenschaft der Ende-zu-Ende-Verschlüsselung und nicht ersatzfähig.';

  @override
  String get helpDocBackupTitle => 'Backup & Export';

  @override
  String get helpDocBackupBody =>
      'Alle Daten lassen sich jederzeit als JSON/CSV auf deinem Gerät exportieren. Clouddaten sind Ende-zu-Ende-verschlüsselt und für den Server unlesbar; exportierte Dateien sind unverschlüsselt — bewahre sie sicher auf.';

  @override
  String get helpDocSubTitle => 'Abo & Kontingent';

  @override
  String get helpDocSubBody =>
      'Alle Daten liegen standardmäßig auf deinem Gerät — die App funktioniert sofort. Cloud-Sync und Backup kommen mit dem Abo, mit gestaffelten Speichergrößen. Prüfe Stufe und Nutzung unter Verwalten → Abo.';

  @override
  String storageRowsCountN(Object n) {
    return '$n Einträge';
  }

  @override
  String get consentGateTitle => 'Willkommen bei Abscondix';

  @override
  String get consentGatePrivacy => 'Datenschutzerklärung – Kernpunkte';

  @override
  String get consentGateP1 =>
      'Wir erheben nur deine E-Mail (für Registrierung) und Nutzungsmetadaten — deine Dateninhalte sind auf deinem Gerät verschlüsselt, für den Server unlesbar';

  @override
  String get consentGateP2 =>
      'Keine Werbung, kein Tracking, keine Drittanalysen, kein Datenverkauf';

  @override
  String get consentGateP3 =>
      'Diese App enthält Gesundheitsdaten (sensible personenbezogene Daten, separate Zustimmung bei Erstanwendung erforderlich)';

  @override
  String get consentGateWarn => 'Wichtiger Hinweis';

  @override
  String get consentGateWarnBody =>
      'Master-Passphrase und 12-Wörter-Wiederherstellungscode existieren nur auf deinen Geräten — bei Verlust sind Cloud-Daten nicht wiederherstellbar (Eigenschaft der Ende-zu-Ende-Verschlüsselung). Bitte sichere deinen Wiederherstellungscode.';

  @override
  String get consentGatePrivacyLink => 'Vollständige Datenschutzerklärung';

  @override
  String get consentGateTermsLink => 'Nutzungsbedingungen';

  @override
  String get consentGateAgree => 'Zustimmen & fortfahren';

  @override
  String get consentGateDisagree => 'Nicht zustimmen';

  @override
  String get consentGateDisagreeTitle => 'Zustimmung erforderlich';

  @override
  String get consentGateDisagreeBody =>
      'Abscondix erfordert dein Verständnis und deine Zustimmung zur Datenschutzerklärung und zu den Nutzungsbedingungen. Du kannst diese jederzeit im Hilfe-Center einsehen.';

  @override
  String get consentGateDisagreeRetry => 'Erneut ansehen';

  @override
  String get consentGateExit => 'App beenden';

  @override
  String get regConsentLabel =>
      'Ich habe die Nutzungsbedingungen und Datenschutzerklärung gelesen und stimme zu. Ich verstehe, dass Ende-zu-Ende-Verschlüsselung bedeutet: verlorene Passphrase = unwiederbringliche Cloud-Daten';

  @override
  String get healthConsentBarHint =>
      'Gesundheitsdaten sind sensible personenbezogene Daten, Ende-zu-Ende-verschlüsselt nur auf deinen Geräten und verschlüsseltem Cloud-Speicher. Du kannst alle Gesundheitsdaten jederzeit löschen.';

  @override
  String get healthConsentBarExpand => 'Vollständigen Hinweis anzeigen';

  @override
  String get regConsentRequired =>
      'Bitte das Kontrollkästchen aktivieren, um fortzufahren';

  @override
  String get fbEmailIntro =>
      'Problem oder Vorschlag? Schreiben Sie uns eine E-Mail. E-Mail hängt nicht von unserem Server ab und funktioniert auch bei Ausfällen.';

  @override
  String get fbOpenMail => 'E-Mail-App öffnen';

  @override
  String get fbCopyAddress => 'E-Mail-Adresse kopieren';

  @override
  String get fbCopied => 'Kopiert — in Ihre E-Mail-App einfügen';

  @override
  String get fbEmailNote =>
      'Ihre E-Mail läuft nicht über unsere Server. Hängen Sie Screenshots bei Bedarf direkt in Ihrer E-Mail-App an.';

  @override
  String get fbMailSubject => 'Abscondix-Feedback';

  @override
  String get diagLogTile => 'Diagnoseprotokoll exportieren';

  @override
  String get diagLogIntro =>
      'Diagnoseprotokolle enthalten nur technische Informationen (Fehler, Stack-Traces, Modulnamen und Zeitstempel) — keine deiner Daten. Lokal 30 Tage aufbewahrt. Hänge die exportierte Datei an eine Feedback-E-Mail an, um bei der Fehlersuche zu helfen.';

  @override
  String get diagLogConfirm => 'Exportieren';

  @override
  String get diagLogEmpty => 'Noch keine Protokolle zum Exportieren';

  @override
  String diagLogDone(String where) {
    return 'Diagnoseprotokoll exportiert: $where';
  }

  @override
  String get diagLogWhereShared =>
      'Teilen-Panel (der von dir gewählte Ort beim Sichern in Dateien auf iOS)';

  @override
  String get diagLogWhereDownload =>
      'Browser-Download (Standard-Downloadordner)';

  @override
  String diagLogFailed(String error) {
    return 'Export fehlgeschlagen: $error';
  }

  @override
  String fbMailBody(String version, String platform, String language) {
    return 'Bitte beschreiben Sie Ihr Problem oder Ihren Vorschlag:\n\n\n—\nApp-Version: $version\nPlattform: $platform\nSprache: $language';
  }

  @override
  String entValidityLabel(String value) {
    return 'Gültigkeit: $value';
  }

  @override
  String get entValidityPermanent => 'Unbefristet';

  @override
  String entValidityUntil(String date) {
    return 'Bis $date';
  }
}
