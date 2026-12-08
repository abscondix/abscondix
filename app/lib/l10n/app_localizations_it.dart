// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Abscondix';

  @override
  String get navLedger => 'Registri';

  @override
  String get navItems => 'Oggetti';

  @override
  String get vltEmpty => 'Nessuna credenziale salvata';

  @override
  String get vltSharedBadge => 'Condiviso in famiglia';

  @override
  String get vltSharedReadonly =>
      'Le voci condivise in famiglia sono di sola lettura e copiabili; le modifiche spettano al proprietario (gestisci in Condivisione familiare)';

  @override
  String sharedBadgeN(Object n, Object name) {
    return '$name +$n';
  }

  @override
  String get sharedBadgeOwner => 'da ';

  @override
  String get loadingCategories => 'Caricamento categorie…';

  @override
  String get shareTreeMemberHint =>
      'Il contrassegno «Condiviso dal proprietario» indica l\'ambito aperto dal proprietario del gruppo (valido per tutto il gruppo); sotto puoi selezionare i tuoi contenuti da condividere';

  @override
  String get shareTreeReadOnlyHint =>
      'Membro in sola lettura: può vedere gli ambiti di condivisione ma non modificarli';

  @override
  String shareScopeBulkOnTitle(Object name) {
    return 'Condividi «$name»';
  }

  @override
  String get shareScopeBulkOnConfirm =>
      'Tutti i contenuti esistenti e futuri di questo ambito saranno condivisi con il gruppo e visibili alla famiglia. Continuare?';

  @override
  String shareScopeBulkOffTitle(Object name) {
    return 'Rimuovi condivisione «$name»';
  }

  @override
  String get shareScopeBulkOffConfirm =>
      'Tutti i contenuti di questo ambito saranno rimossi dal gruppo e la famiglia non li vedrà più. Continuare?';

  @override
  String get vltAdd => 'Aggiungi';

  @override
  String get vltEdit => 'Modifica credenziale';

  @override
  String get vltSite => 'Sito (es. negozio online)';

  @override
  String get vltUsername => 'Nome utente';

  @override
  String get vltPassword => 'Password';

  @override
  String get vltTypePassword => 'Password';

  @override
  String get vltTypeIdCard => 'Documento';

  @override
  String get vltTypeTotp => '2FA';

  @override
  String get vltTypeBankCard => 'Carta bancaria';

  @override
  String get vltTypeSshKey => 'Chiave SSH';

  @override
  String get vltSiteIdCard => 'Nome documento (es. passaporto)';

  @override
  String get vltSiteTotp => 'Servizio';

  @override
  String get vltSiteBankCard => 'Banca';

  @override
  String get vltSiteSshKey => 'Scopo/host';

  @override
  String get vltUserHolder => 'Nome/titolare';

  @override
  String get vltUserSsh => 'Nome utente';

  @override
  String get vltFieldNumber => 'Numero documento';

  @override
  String get vltFieldTotpSecret => 'Segreto TOTP (Base32)';

  @override
  String get vltFieldCardNo => 'Numero carta';

  @override
  String get vltFieldPrivateKey => 'Chiave privata';

  @override
  String get vltValidUntil => 'Valido fino al';

  @override
  String get vltIssuer => 'Emittente';

  @override
  String get vltCardType => 'Tipo carta (debito/credito)';

  @override
  String get vltUrl => 'URL (facoltativo)';

  @override
  String get vltNote => 'Nota (facoltativa)';

  @override
  String get vltGenerate => 'Genera';

  @override
  String get vltCheckOne => 'Verifica fughe';

  @override
  String get vltCheckAll => 'Verifica tutte';

  @override
  String get vltCheckNone => 'Nessuna voce password da controllare';

  @override
  String get vltSafe => 'Non trovato nelle fughe note';

  @override
  String get vltCopy => 'Copia password';

  @override
  String get vltSaved => 'Salvato';

  @override
  String get vltUpdated => 'Aggiornato';

  @override
  String get vltLockedHint =>
      'Cassaforte bloccata — inserisci la master passphrase';

  @override
  String get vltPlainWarning =>
      'E2EE disattivata: password salvate in chiaro su questo dispositivo. Attiva E2EE in Gestisci.';

  @override
  String vltPwnedCount(Object n) {
    return '$n password trovate in fughe di dati!';
  }

  @override
  String vltPwned(Object n) {
    return 'Violata ($n occorrenze)';
  }

  @override
  String vltCopied(Object s) {
    return 'Copiato — appunti svuotati tra ${s}s';
  }

  @override
  String get vltTotpWaitSecret =>
      'Inserisci un segreto valido per mostrare il codice attivo';

  @override
  String get vltTotpCopied => 'Copiato';

  @override
  String get vltHealthEntry => 'Controllo salute della cassaforte';

  @override
  String vltHealthProgress(Object n, Object m) {
    return 'Verifica $n/$m …';
  }

  @override
  String vltCheckNetFail(Object n) {
    return '$n controlli non riusciti (rete)';
  }

  @override
  String get schEmpty => 'Nessun impegno o promemoria';

  @override
  String get schAdd => 'Aggiungi';

  @override
  String get schEdit => 'Modifica impegno';

  @override
  String get schTitle => 'Titolo';

  @override
  String get schTitleRequired => 'Il titolo non può essere vuoto';

  @override
  String get schNote => 'Nota (facoltativa)';

  @override
  String get schKind => 'Tipo';

  @override
  String get schKindTodo => 'Da fare';

  @override
  String get schKindEvent => 'Evento';

  @override
  String get schKindAnniversary => 'Anniversario';

  @override
  String get schRepeat => 'Ripeti';

  @override
  String get schRepeatLabel => 'Si ripete';

  @override
  String get schRepNone => 'Mai';

  @override
  String get schRepDaily => 'Ogni giorno';

  @override
  String get schRepWeekly => 'Ogni settimana';

  @override
  String get schRepMonthly => 'Ogni mese';

  @override
  String get schRepYearly => 'Ogni anno';

  @override
  String get schRemind => 'Promemoria (in-app)';

  @override
  String get schRemindOff => 'Off';

  @override
  String schRemindAt(Object m) {
    return '$m min prima';
  }

  @override
  String get schOverdue => 'Scaduto';

  @override
  String get schToday => 'Oggi';

  @override
  String get schUpcoming => 'In arrivo';

  @override
  String get schDone => 'Fatto';

  @override
  String get schAllDay => 'Tutto il giorno';

  @override
  String schDatePick(Object d) {
    return 'Data $d';
  }

  @override
  String schCountdown(Object d, Object h, Object m) {
    return 'tra ${d}g ${h}h ${m}m';
  }

  @override
  String schCountdownHm(Object h, Object m) {
    return 'tra ${h}h ${m}m';
  }

  @override
  String schCountdownM(Object m) {
    return 'tra ${m}m';
  }

  @override
  String schRemindTooClose(Object m) {
    return 'L\'orario del promemoria è già passato o troppo vicino (anticipo $m min) — nessun promemoria impostato';
  }

  @override
  String get schNotifyFail =>
      'Impossibile programmare il promemoria (verifica i permessi di notifica/sveglia)';

  @override
  String monthShort(Object m) {
    return '$m';
  }

  @override
  String schStartsAt(Object time) {
    return 'inizio alle $time';
  }

  @override
  String schStartsAtDay(Object date) {
    return 'il $date (tutto il giorno)';
  }

  @override
  String get navSchedule => 'Agenda';

  @override
  String get navVault => 'Cassaforte';

  @override
  String get privacyFirstAsk =>
      'Fai un controllo privacy di un minuto? (Gestisci → Difesa privacy)';

  @override
  String get privacyFirstAskGo => 'Fallo';

  @override
  String get privacyFirstAskLater => 'Più tardi';

  @override
  String get navManage => 'Gestisci';

  @override
  String get navHealth => 'Salute';

  @override
  String get navDashboard => 'Panoramica';

  @override
  String get navToday => 'Oggi';

  @override
  String get cmdPaletteHint => 'Cerca registri… (Ctrl+K)';

  @override
  String get cmdActionsHeader => 'Comandi';

  @override
  String get cmdRecordsHeader => 'Registri';

  @override
  String get cmdNoResult => 'Nessun risultato';

  @override
  String get cmdGoPrivacy => 'Dati e sicurezza';

  @override
  String get cmdGoSovereignty =>
      'Sovranità dei dati (esporta/trasferisci/cestino)';

  @override
  String get cmdGoCategory => 'Centro categorie';

  @override
  String get paletteJumpGroup => 'Vai a';

  @override
  String get paletteDomainSub => 'dominio';

  @override
  String get paletteSettingsSub => 'impostazioni';

  @override
  String get insightEnable => 'Schede di insight';

  @override
  String get insightEnableDesc =>
      'Motore di regole locale (i dati non lasciano il dispositivo); disattivato per impostazione predefinita — attivandolo, i risultati appaiono nella panoramica';

  @override
  String get insightParamDeficit => 'Mesi di disavanzo consecutivi';

  @override
  String get insightParamShare => 'Quota singola categoria %';

  @override
  String get insightParamPile => 'Pila di scaduti';

  @override
  String get insightParamMeds => 'Giorni alla fine dei farmaci';

  @override
  String get insightSaved => 'Parametri salvati e applicati';

  @override
  String get insightParamsTitle => 'Parametri insight';

  @override
  String insRuleDeficit(Object n, Object cur) {
    return '$cur è in disavanzo da $n mesi consecutivi — rivedi la struttura delle spese';
  }

  @override
  String insRuleShare(Object cat, Object share) {
    return '«$cat» assorbe il $share% delle spese del mese — piuttosto concentrato';
  }

  @override
  String insRuleWarranty(Object n) {
    return '$n oggetti con garanzia in scadenza — organizzati';
  }

  @override
  String insRuleBorrow(Object n) {
    return '$n oggetti prestati con restituzione scaduta o in scadenza';
  }

  @override
  String insRulePile(Object n) {
    return '$n impegni scaduti — sistemali o riprogrammali';
  }

  @override
  String insRuleMeds(Object n, Object days) {
    return '$n piani farmaco in scadenza entro $days giorni';
  }

  @override
  String get accountsSectionTitle => 'Conti del registro';

  @override
  String get sectionBooks => 'Libri';

  @override
  String get newBook => 'Nuovo libro';

  @override
  String get newBookHint => 'es. rimborsi, viaggio';

  @override
  String get sectionCategories => 'Categorie';

  @override
  String get kindExpense => 'Spesa';

  @override
  String get kindIncome => 'Entrata';

  @override
  String categoryWithKind(Object name, Object kind) {
    return '$name ($kind)';
  }

  @override
  String addSubOf(Object name) {
    return 'Aggiungi sotto-categoria di «$name»';
  }

  @override
  String newSubUnder(Object name) {
    return 'Nuova sotto-categoria in «$name»';
  }

  @override
  String get newTopCategory => 'Nuova categoria di primo livello';

  @override
  String get categoryNameHint => 'Nome categoria';

  @override
  String get nameHint => 'Nome';

  @override
  String get renameCategory => 'Rinomina categoria';

  @override
  String get rename => 'Rinomina';

  @override
  String get bookDeleteEntry => 'Elimina libro';

  @override
  String get bookDeleteConfirm =>
      'Eliminare il libro? Le transazioni restano (visibili in «Tutti»); il libro è recuperabile dal cestino.';

  @override
  String get disableKeepHistory => 'Disattiva (cronologia conservata)';

  @override
  String get cancel => 'Annulla';

  @override
  String get confirm => 'OK';

  @override
  String get done => 'Fatto';

  @override
  String get next => 'Avanti';

  @override
  String get retry => 'Riprova';

  @override
  String get exportTitle => 'Esporta dati';

  @override
  String get exportEntry => 'Esporta dati';

  @override
  String get exportEntrySub =>
      'Backup completo JSON / CSV del registro, interamente offline';

  @override
  String get exportAuditEntry => 'Audit export';

  @override
  String get exportAuditEntrySub =>
      'Traccia locale delle uscite dei dati da questo dispositivo';

  @override
  String get exportStepRange => '1. Ambito';

  @override
  String get exportDomainLedger => 'Registri';

  @override
  String get exportDomainLedgerSub =>
      'Libri, categorie, conti, tutte le transazioni (incl. trasferimenti/rettifiche)';

  @override
  String get exportDomainItems => 'Oggetti';

  @override
  String get exportDomainItemsSub => 'Oggetti, eventi, categorie oggetti';

  @override
  String get exportDomainAccounts => 'Conti';

  @override
  String get exportDomainSchedule => 'Agende';

  @override
  String get exportDomainHealth => 'Salute';

  @override
  String get exportDomainVault => 'Cassaforte';

  @override
  String get exportDomainVaultSub =>
      'Le credenziali sono sensibili: esportate in chiaro, custodisci il file';

  @override
  String get exportDomainChecklists => 'Liste';

  @override
  String get exportDomainPlaceFavs => 'Luoghi preferiti';

  @override
  String get exportDomainNotes => 'Note rapide';

  @override
  String get exportDomainAlbum => 'Album';

  @override
  String get exportPackModeTitle => 'Contenuto pacchetto';

  @override
  String get exportPackModeFull => 'Pacchetto completo (consigliato)';

  @override
  String get exportPackModeFullSub =>
      'Dati + file foto/allegati, con report leggibile offline dentro lo zip';

  @override
  String get exportPackModeDataOnly => 'Solo dati';

  @override
  String get exportPackModeDataOnlySub =>
      'Solo righe di dati, senza file foto/allegati (più piccolo)';

  @override
  String get exportVaultConfirmTitle => 'Esportare la cassaforte?';

  @override
  String get exportVaultConfirmBody =>
      'Le credenziali della cassaforte nell\'export sono in chiaro — chiunque col file può leggerle. Includerle?';

  @override
  String get exportXlsxDomainNote =>
      'Excel supporta solo registri e oggetti; gli altri domini verranno ignorati';

  @override
  String get exportXlsxNoDomain =>
      'Excel solo registri e oggetti — seleziona almeno uno';

  @override
  String get exportTimeRange => 'Intervallo di tempo';

  @override
  String get exportAllTime => 'Sempre';

  @override
  String get exportCustomRange => 'Intervallo personalizzato';

  @override
  String get exportRangeLedgerOnly =>
      'Il filtro temporale vale solo sulle transazioni';

  @override
  String get exportRangeRequired => 'Scegli prima le date di inizio e fine';

  @override
  String get exportFrom => 'Da';

  @override
  String get exportTo => 'A';

  @override
  String get exportStepFormat => '2. Formato';

  @override
  String get exportFormatJson => 'Pacchetto dati (backup completo zip)';

  @override
  String get exportFormatJsonSub =>
      'Dati + foto/allegati e report leggibile; ripristinabile al 100% dalla pagina Importa';

  @override
  String get exportFormatCsv => 'CSV (portabile)';

  @override
  String get exportFormatCsvSub =>
      'Righe entrate/uscite; rileggibili dall\'importatore di fatture';

  @override
  String get exportCsvLedgerOnly =>
      'Il CSV esporta solo il registro (trasferimenti/rettifiche come righe non contabili)';

  @override
  String get exportFormatXlsx => 'Excel completo (.xlsx)';

  @override
  String get exportFormatXlsxSub =>
      'Un file, più fogli: registri/libri/categorie/conti/oggetti — leggibili e reimportabili';

  @override
  String get exportXlsxRangeNote =>
      'L\'intervallo temporale vale solo per il foglio del registro; gli altri fogli sono sempre completi.';

  @override
  String exportRangePrecisionNote(Object tz) {
    return 'Precisione al secondo, interpretata nel tuo fuso orario ($tz)';
  }

  @override
  String get exportDeleteOne => 'Elimina questo record';

  @override
  String get backupFileLabel => 'File di backup Abscondix (json/xlsx)';

  @override
  String get importBackupTab => 'Importa backup Abscondix';

  @override
  String get importExternalTab => 'Importa fatture esterne';

  @override
  String get importZipTitle => 'Pacchetto dati Abscondix (zip)';

  @override
  String get importZipModeFull => 'Pacchetto completo';

  @override
  String get importZipModeDataOnly => 'Solo dati';

  @override
  String importZipDomainsN(int n) {
    return '$n domini';
  }

  @override
  String importZipFilesN(int n) {
    return '$n allegati';
  }

  @override
  String get importZipAllNote =>
      'Ripristina tutti i domini del pacchetto (semantica di unione: solo inserimenti o aggiornamenti, mai cancellazioni dei dati locali).';

  @override
  String get pickBackupFile =>
      'Scegli il file di backup (.zip / .json / .xlsx)';

  @override
  String get pickBackupHint =>
      'Pacchetto (zip) / JSON / Excel da Gestisci → Esporta dati. Scegli prima il file, poi cosa ripristinare.';

  @override
  String get importPickDomains => 'Scegli cosa importare';

  @override
  String get domainLedgerSubJ =>
      'Libri, categorie, tutte le transazioni (incl. trasferimenti/rettifiche)';

  @override
  String get domainLedgerSubX =>
      'Libri, categorie + foglio registro (le transazioni passano dall\'anteprima)';

  @override
  String get importApply => 'Avvia ripristino';

  @override
  String get importBackupNote =>
      'Semantica di unione: le righe omonime prevalgono per la più recente; nulla di esistente viene eliminato.';

  @override
  String get externalOnlyLedger =>
      'Le fonti esterne supportano per ora solo le fatture del registro (usa il backup di Abscondix per oggetti/conti)';

  @override
  String get xlsxLedgerSheetBad =>
      'Foglio del registro non riconoscibile (intestazione incompleta)';

  @override
  String xlsxMergedSummary(Object merged, Object skipped) {
    return 'Oggetti/conti/libri/categorie uniti: $merged scritti, $skipped conservati';
  }

  @override
  String get fbTitle => 'Segnala un bug / feedback';

  @override
  String get helpDocs => 'Guida utente';

  @override
  String get apkDlTitle => 'Scarica il pacchetto (APK)';

  @override
  String get apkDlQrHint =>
      'Scansiona con un altro dispositivo per scaricare direttamente';

  @override
  String get helpCheckUpdate => 'Aggiorna / scarica APK';

  @override
  String get helpFeedback => 'Segnala un bug / feedback';

  @override
  String get helpAbout => 'Informazioni';

  @override
  String get helpPrivacy => 'Informativa sulla privacy';

  @override
  String get termsTitle => 'Termini di servizio';

  @override
  String get termsSec1Title => '1. Natura del servizio';

  @override
  String get termsSec1Body =>
      'Abscondix offre strumenti di registrazione personali e familiari per contabilità, inventario, salute e altro. I tuoi dati restano sul tuo dispositivo per impostazione predefinita; se attivi la sincronizzazione, vengono caricati sul server a cui ti connetti in forma cifrata end-to-end, che il server non può decifrare.';

  @override
  String get termsSec2Title => '2. Account e sicurezza';

  @override
  String get termsSec2Body =>
      'Gli account si registrano via e-mail. La master passphrase è l\'unica chiave dei tuoi dati: non lascia mai il dispositivo e non possiamo recuperarla. Se la perdi senza un codice di ripristino utilizzabile, i tuoi dati cifrati non potranno essere recuperati — è la conseguenza della cifratura end-to-end. Conserva passphrase e codici di ripristino con cura.';

  @override
  String get termsSec3Title => '3. Il tuo comportamento';

  @override
  String get termsSec3Body =>
      'Ti impegni a usare il servizio legalmente e a non conservare o diffondere informazioni illecite. Sei responsabile dei contenuti che conservi e della loro legalità; l\'app è uno strumento di registrazione.';

  @override
  String get termsSec4Title => '4. Proprietà intellettuale';

  @override
  String get termsSec4Body =>
      'Il software e i diritti correlati appartengono allo sviluppatore. Le parti open source seguono le rispettive licenze. I contenuti che conservi sono tuoi; non rivendichiamo alcun diritto su di essi.';

  @override
  String get termsSec5Title => '5. Dati e backup';

  @override
  String get termsSec5Body =>
      'I tuoi dati sono tuoi e possono essere esportati dall\'app in qualsiasi momento. Si consigliano backup regolari. Nella misura consentita dalla legge, non rispondiamo di perdite di dati causate da smarrimento del dispositivo, guasti di sistema o passphrase smarrita.';

  @override
  String get termsSec6Title => '6. Dichiarazione di non responsabilità';

  @override
  String get termsSec6Body =>
      'Il servizio è fornito «così com\'è». Registrazioni e promemoria dell\'area salute servono solo a organizzare informazioni e non costituiscono consulenza o diagnosi medica — consulta medici qualificati per le decisioni di salute. Nella misura massima consentita dalla legge, non rispondiamo di danni indiretti.';

  @override
  String get termsSec7Title => '7. Modifiche e chiusura del servizio';

  @override
  String get termsSec7Body =>
      'Il servizio può cambiare o terminare con l\'evoluzione del prodotto. In caso di chiusura del servizio ospitato, ti avviseremo in anticipo e forniremo una via di esportazione; puoi inoltre migrare in qualsiasi momento a un tuo server.';

  @override
  String get termsSec8Title => '8. Legge applicabile e contatti';

  @override
  String get termsSec8Body =>
      'Questi termini sono regolati dalla legge applicabile. Per domande sui termini o sul servizio, scrivi a support@abscondix.com.';

  @override
  String get helpLicenses => 'Licenze open-source';

  @override
  String get helpChecking => 'Ricerca aggiornamenti…';

  @override
  String get iosUpdateHint =>
      'Gli aggiornamenti in-app non sono ancora disponibili su iOS. In fase di sviluppo reinstalla dal Mac; dopo la pubblicazione sull\'App Store gli aggiorn arriveranno dallo store.';

  @override
  String get iosUpdateGoStore => 'Apri nell\'App Store';

  @override
  String get updStart => 'Avvia download';

  @override
  String get updBrowserDownload => 'Scarica nel browser';

  @override
  String get updLater => 'Più tardi';

  @override
  String get updCancelDl => 'Annulla';

  @override
  String get updDownloading => 'Download in corso';

  @override
  String get updVerifying => 'Verifica… (SHA256)';

  @override
  String get updReady =>
      'Download completato e verificato, pronto per l\'installazione';

  @override
  String get updInstall => 'Installa';

  @override
  String get updNeedGrant =>
      'Consenti prima le installazioni da questa app (impostazioni di sistema, una volta sola), poi torna e tocca Installa';

  @override
  String get updGoSettings => 'Apri impostazioni';

  @override
  String get updVerifyFail =>
      'Checksum del pacchetto non corrisponde (SHA256); file eliminato, riprova più tardi';

  @override
  String get updNoSha =>
      'Il server non ha fornito il checksum del pacchetto (SHA256); installazione rifiutata';

  @override
  String updDownloadFail(Object reason) {
    return 'Download non riuscito: $reason';
  }

  @override
  String get updWebHint =>
      'Browser aperto per il download; installa manualmente al termine';

  @override
  String helpUpdateAvailable(Object version) {
    return 'Nuova versione $version disponibile';
  }

  @override
  String helpUpdateUpToDate(Object version) {
    return 'Sei aggiornato ($version)';
  }

  @override
  String get helpUpdateNotes => 'Note di rilascio';

  @override
  String get helpUpdateNoInfo =>
      'Impossibile verificare gli aggiornamenti, riprova più tardi';

  @override
  String get helpUpdateNoServer =>
      'Server non configurato (prima Gestisci → Account)';

  @override
  String helpUpdateFetchFail(Object base) {
    return 'Impossibile recuperare le informazioni da $base, riprova';
  }

  @override
  String helpCurrentVersion(Object version) {
    return 'Versione corrente: $version';
  }

  @override
  String helpLatestVersion(Object version) {
    return 'Ultima versione: $version (pacchetto)';
  }

  @override
  String helpApkVersion(Object version) {
    return 'Versione pacchetto: $version';
  }

  @override
  String get helpLocalNewer =>
      'La versione corrente è più recente del pacchetto (build locale o beta — nessun download necessario)';

  @override
  String get aboutTitle => 'Informazioni';

  @override
  String get aboutAppName => 'Abscondix';

  @override
  String get aboutVersion => 'Versione';

  @override
  String get aboutBuild => 'Build';

  @override
  String get aboutServer => 'Server';

  @override
  String get aboutE2ee => 'Cifratura end-to-end';

  @override
  String get aboutE2eeOn => 'attiva';

  @override
  String get aboutE2eeOff => 'non attiva';

  @override
  String get helpDocIntroTitle => 'Primi passi';

  @override
  String get helpDocIntroBody =>
      'Pronto all\'uso subito; per impostazione predefinita i dati restano solo su questo dispositivo. Schede in basso: Registri / Oggetti / Salute / Agenda / Gestisci; il «＋» in basso a destra registra una transazione; i suoi badge aggiungono oggetti, dati salute e impegni.';

  @override
  String get helpDocLedgerTitle => 'Registri';

  @override
  String get helpDocLedgerBody =>
      'Più libri, categorie a due livelli, entrate/uscite/trasferimenti/saldi iniziali/rettifiche; import CSV da Alipay/WeChat/Qianji/Suishouji/JD; scansiona ricevute con OCR. Importi esatti al centesimo e cronologia solo in aggiunta.';

  @override
  String get helpDocItemsTitle => 'Oggetti';

  @override
  String get helpDocItemsBody =>
      'Registra oggetti fisici e virtuali: albero categorie, dizionario luoghi, promemoria garanzia e polizza, riconoscimento abbonamenti; le foto si sincronizzano cifrate end-to-end.';

  @override
  String get helpDocHealthTitle => 'Cartella clinica';

  @override
  String get helpDocHealthBody =>
      'Visite, check-up, farmaci, parametri; foto documenti e collegamenti con le visite di controllo. Il consenso è richiesto al primo uso.';

  @override
  String get helpDocScheduleTitle => 'Agenda e promemoria';

  @override
  String get helpDocScheduleBody =>
      'Vista elenco (scaduti/oggi/in arrivo/completati), regole di ricorrenza, segna come fatto e notifiche push (audio facoltativo).';

  @override
  String get helpDocVaultTitle => 'Cassaforte';

  @override
  String get helpDocVaultBody =>
      'Conserva password, documenti, codici TOTP, carte bancarie, chiavi SSH; il TOTP è calcolato interamente sul dispositivo e i segreti non lo lasciano mai.';

  @override
  String get helpDocAccountsTitle => 'Conti e valute';

  @override
  String get helpDocAccountsBody =>
      'Gestisci più conti e valute: trasferimenti, snapshot dei saldi, conversione dei cambi; gli importi sono salvati nella più piccola unità di valuta.';

  @override
  String get helpDocSyncTitle => 'Sincronizzazione e cifratura end-to-end';

  @override
  String get helpDocSyncBody =>
      'Funziona offline per impostazione predefinita. Con E2EE attiva, tutto ciò che viene caricato resta cifrato (il server non vede il testo in chiaro). Custodisci la master passphrase e il codice di recupero di 12 parole; il codice può reimpostare una passphrase perduta.';

  @override
  String get helpDocFamilyTitle =>
      'Condivisione familiare e sovranità dei dati';

  @override
  String get helpDocFamilyBody =>
      'Crea un gruppo familiare e condividi libri, oggetti, agenda e foto per intero dominio/categoria/singola voce. Esporta, importa, cestino e audit sono in Gestisci → Dati.';

  @override
  String get helpPrivIntroTitle => 'Principi';

  @override
  String get helpPrivIntroBody =>
      'Abscondix segue la minimizzazione dei dati e la privacy al primo posto: non raccogliere il superfluo, elaborare sul dispositivo quando possibile.';

  @override
  String get helpPrivCollectTitle => 'Cosa raccogliamo';

  @override
  String get helpPrivCollectBody =>
      'Solo quando ti registri e attivi la sincronizzazione, il cifrato end-to-end viene caricato sul server ufficiale; il server non può decifrarlo. L\'app non contiene SDK di analisi o pubblicità di terze parti.';

  @override
  String get helpPrivLocalTitle => 'Dati locali';

  @override
  String get helpPrivLocalBody =>
      'I dati vivono in un database locale e vengono salvati cifrati quando la cifratura completa del database è attiva. Puoi esportarli o cancellarli quando vuoi in Dati.';

  @override
  String get helpPrivCloudTitle => 'Cloud e account';

  @override
  String get helpPrivCloudBody =>
      'Token dell\'account e master passphrase identificano l\'account e decifrano i dati; la passphrase non lascia mai il dispositivo (le chiavi sono derivate localmente). Il feedback in-app (testo + screenshot) va all\'amministratore del tuo server solo quando lo invii tu — senza e-mail di terze parti. Le e-mail di feedback arrivano alla casella di supporto solo quando le invii tu — non passano dal server di sincronizzazione.';

  @override
  String get helpPrivThirdTitle => 'Terze parti e condivisione';

  @override
  String get helpPrivThirdBody =>
      'Non vendiamo né condividiamo mai i tuoi dati con terze parti; la condivisione familiare è visibile solo ai membri dei gruppi che hai scelto tu.';

  @override
  String get helpPrivOcrTitle => 'Feedback sul riconoscimento';

  @override
  String get helpPrivOcrBody =>
      'Il riconoscimento foto avviene sul tuo dispositivo; il contenuto riconosciuto non viene mai caricato automaticamente. Se invii attivamente un’e-mail di feedback tramite «Impreciso? Aiutaci a migliorare», il suo contenuto (foto di documenti allegate comprese) viene letto solo per migliorare l’algoritmo di riconoscimento. Puoi controllare o rimuovere gli allegati prima dell’invio.';

  @override
  String get helpPrivRightsTitle => 'I tuoi diritti';

  @override
  String get helpPrivRightsBody =>
      'Puoi in ogni momento esportare, modificare o eliminare i dati, oppure eliminare l\'account (anche i dati sul server vengono cancellati).';

  @override
  String get helpPrivContactTitle => 'Contattaci';

  @override
  String get helpPrivContactBody =>
      'Per questioni sulla privacy, raggiungici dalla voce Feedback.';

  @override
  String get exportRun => 'Esporta';

  @override
  String get exportReadyHint => 'Tocca Esporta per generare un file locale';

  @override
  String get exportDone => 'Esportazione completata';

  @override
  String get exportFileName => 'Nome file';

  @override
  String get exportFileSize => 'Dimensione';

  @override
  String get exportRowCount => 'Righe';

  @override
  String get exportSavedTo => 'Salvato in';

  @override
  String get exportJsonNote =>
      'Il pacchetto dati è un backup completo: tutti i campi e i record eliminati soft; consultabile dopo l\'estrazione e ripristinabile sempre dalla pagina Importa.';

  @override
  String get exportCsvNote =>
      'CSV è portabile: solo le righe entrate/uscite sono reimportabili; trasferimenti e rettifiche sono solo di consultazione. Per il backup completo usa JSON.';

  @override
  String get exportAuditNote =>
      'Questa esportazione è stata registrata nel registro di audit locale (Gestisci → Audit export).';

  @override
  String get exportAuditTitle => 'Audit export';

  @override
  String get exportAuditEmpty => 'Nessun record di uscita dati';

  @override
  String get exportClearAudit => 'Cancella tutti i record';

  @override
  String get exportClearConfirm => 'Cancellare tutti i record di audit export?';

  @override
  String get e2eeOn => 'attiva';

  @override
  String get e2eeEnableBtn => 'Imposta passphrase e attiva';

  @override
  String get e2eeChangePassBtn => 'Cambia passphrase';

  @override
  String get accRecoveryEntry => 'Codice di recupero';

  @override
  String get accNewDeviceLogin => 'Accesso da nuovo dispositivo';

  @override
  String get accRecoveryStatus => 'Codice di recupero';

  @override
  String get accRecoveryOn => 'generato';

  @override
  String get accRecoveryOnHint =>
      'Generato, non visualizzabile; tocca per rigenerarlo';

  @override
  String get accRecoveryCannotView =>
      'Il codice di recupero viene mostrato una sola volta, alla generazione. Il server conserva solo la busta cifrata, quindi nessun dispositivo — incluso quello che l\'ha creato — può rimostrarlo.';

  @override
  String get accRecoveryOff => 'non generato';

  @override
  String get accRecoveryOffHint =>
      'Nessun codice di recupero ancora. Una passphrase persa non è recuperabile — generane uno ora.';

  @override
  String get accRecoveryGenerate => 'Genera codice di recupero';

  @override
  String get accRecoveryRegenerate => 'Rigenera codice di recupero';

  @override
  String get accRecoveryRegenConfirm =>
      'La rigenerazione invalida subito il vecchio codice. Continuare?';

  @override
  String get accRecoveryTitle => 'Codice di recupero (annotalo)';

  @override
  String get accRecoveryHint =>
      'Il codice è mostrato una sola volta: annotalo e conservalo bene; recupera i dati se perdi la passphrase.';

  @override
  String get accRecoveryCopy => 'Copia';

  @override
  String get accRecoveryCopied => 'Copiato';

  @override
  String get accRecoveryDone => 'L\'ho annotato';

  @override
  String get accRecoveryVerify => 'Verifica la trascrizione';

  @override
  String get accRecoveryVerifyTitle => 'Verifica del codice di recupero';

  @override
  String get accRecoveryVerifyHint =>
      'Reinserisci le 12 parole in ordine; facoltativo, solo per confermare la trascrizione.';

  @override
  String get accRecoveryVerifyOk => 'Codice di recupero verificato';

  @override
  String get accRecoveryVerifyFail =>
      'Il codice non corrisponde — controlla e riprova';

  @override
  String get accRecoveryUse => 'Recupera con il codice';

  @override
  String get accRecoveryUseHint =>
      'Inserisci le 12 parole, poi imposta una nuova passphrase.';

  @override
  String get accRecoveryCodeLabel => 'Codice di recupero (12 parole)';

  @override
  String get accRecoveryNewPass => 'Nuova master passphrase (min 8 caratteri)';

  @override
  String get accRecoveryNewPassConfirm => 'Conferma la nuova passphrase';

  @override
  String get accRecoveryPassMismatch => 'Le due passphrase non coincidono';

  @override
  String get accRecoveryRestored =>
      'Recupero riuscito — nuova passphrase impostata';

  @override
  String get accRecoveryNeedPass =>
      'Inserisci la master passphrase attuale per generare il codice di recupero';

  @override
  String get accRecoveryUploadWarn =>
      'Il codice non è stato caricato sul server; riprova da Account.';

  @override
  String get e2eePassLabel => 'Master passphrase (min 8 caratteri)';

  @override
  String get e2eeNewPassLabel => 'Nuova passphrase (min 8 caratteri)';

  @override
  String get e2eeOldPassLabel => 'Passphrase attuale';

  @override
  String get e2eePassConfirmLabel => 'Ripeti per confermare';

  @override
  String get e2eeEnableDesc =>
      'Una volta attivata, il server conserva solo cifrato e metadati di sincronizzazione (orari/flag di eliminazione) — nessun contenuto. All\'attivazione viene generato un codice di recupero di 12 parole: annotalo. Una passphrase persa si può reimpostare con il codice di recupero.';

  @override
  String get e2eePassChanged =>
      'Passphrase modificata (dati non ricifrati; busta reimballata)';

  @override
  String get syncE2eeKeyMissing =>
      'Chiave E2EE non disponibile — ripristinala prima';

  @override
  String get syncPlaintextDisabled =>
      'Sincronizzazione in chiaro disattivata: attiva prima l\'E2EE sotto, poi sincronizza (i dati saranno cifrati end-to-end)';

  @override
  String get bkNeedKeyTitle => 'Ripristina cifratura';

  @override
  String get bkNeedKeyBody =>
      'Decifrare il backup nel cloud richiede la master passphrase (usata solo su questo dispositivo, mai caricata).';

  @override
  String get manageGroupLedger => 'Registri';

  @override
  String get dataImportTitle => 'Importa';

  @override
  String get dataImportTile => 'Importa dati';

  @override
  String get dataImportSub =>
      'Database Abscondix (JSON/ZIP/XLSX) — ripristino backup e migrazione';

  @override
  String get dataExportTitle => 'Esporta';

  @override
  String get accQuotaManage => 'Piano e quota';

  @override
  String get accStatusServer => 'Server';

  @override
  String get accStatusUser => 'Utente';

  @override
  String get accStatusSync => 'Sincronizzazione';

  @override
  String get accStatusE2ee => 'Cifratura';

  @override
  String get accE2eeMismatch => 'Alcuni dati cifrati non si decifrano';

  @override
  String accE2eeMismatchHint(Object n) {
    return '$n righe sul server non si decifrano con la chiave di questo dispositivo. Due possibilità: ① dispositivo nuovo, o passphrase cambiata su un altro dispositivo — tocca sotto «Sblocca con master passphrase»; ② righe legacy cifrate con una passphrase precedente — nessuna passphrase le apre (il resto dei dati non è toccato); tocca «Ignora righe legacy».';
  }

  @override
  String get accE2eeRecoverBtn => 'Sblocca con master passphrase';

  @override
  String get accE2eeRecoverTitle => 'Inserisci la master passphrase';

  @override
  String get accE2eeRecoverHint =>
      'Inserisci la master passphrase dell\'account (quella impostata alla prima attivazione della cifratura). Il dispositivo rigenererà la chiave di decifratura; se la chiave locale non funziona, verrà usata automaticamente la busta della chiave sul server.';

  @override
  String get accE2eeRecoverDone => 'Sbloccato, sincronizzazione…';

  @override
  String get accStatusTier => 'Piano';

  @override
  String get accStatusUsage => 'Utilizzo totale';

  @override
  String get accStatusQuota => 'Quota';

  @override
  String get entQuotaUnlimited => 'Illimitata';

  @override
  String entQuotaGb(Object gb) {
    return '$gb GB';
  }

  @override
  String get e2eeEnabledToast => 'Cifratura end-to-end attivata';

  @override
  String get entSection => 'Abbonamento e quota';

  @override
  String get entTierFree => 'Free';

  @override
  String get entTierPro => 'Pro';

  @override
  String get entTierFounder => 'Founder';

  @override
  String entQuotaLabel(Object gb) {
    return 'Capacità di archiviazione: $gb GB';
  }

  @override
  String get entRestore => 'Ripristina acquisto';

  @override
  String get entReceiptLabel => 'Ricevuta web (ticket base64)';

  @override
  String get entRestored => 'Ripristinato';

  @override
  String get entEditQuota => 'Regola quota';

  @override
  String get entEditQuotaHint =>
      'Imposta il tuo limite di capacità (GB interi; vuoto per annullare). Registri cifrati, foto e backup contano insieme.';

  @override
  String get entQuotaGbLabel => 'Quota (GB)';

  @override
  String get entQuotaReset => 'Ripristina predefinito';

  @override
  String get entPrivacyPromise =>
      'Esporta, cifra ed elimina per sempre gratis — l\'essenza della privacy non sarà mai a pagamento.';

  @override
  String get bkSection => 'Backup nel cloud (E2EE)';

  @override
  String get bkAuto => 'Backup automatico (giornaliero, verificato all\'avvio)';

  @override
  String get bkNever => 'Mai eseguito';

  @override
  String bkLast(Object time) {
    return 'Ultimo backup: $time';
  }

  @override
  String get bkBackupNow => 'Esegui backup ora';

  @override
  String get bkRestore => 'Ripristina dal backup…';

  @override
  String get bkPrivacyNote =>
      'I backup vengono caricati cifrati end-to-end; il server vede solo cifrato. Il ripristino non è mai limitato dalla quota.';

  @override
  String bkDone(Object kb, Object pruned) {
    return 'Backup completato: $kb KB ($pruned vecchie versioni eliminate)';
  }

  @override
  String get bkQuotaTitle => 'Spazio di archiviazione esaurito';

  @override
  String bkQuotaBody(Object quota, Object used) {
    return 'Quota $quota GB, usati $used GB (registri/foto/backup combinati). Passa a un piano superiore o regola il tuo limite nell\'abbonamento.';
  }

  @override
  String get bkQuotaGoEnt => 'Vai all\'abbonamento';

  @override
  String get bkNoVersions => 'Nessuna versione di backup sul server';

  @override
  String get bkPickVersion => 'Scegli la versione da ripristinare';

  @override
  String get bkRestoreConfirmTitle => 'Ripristinare il backup?';

  @override
  String get bkRestoreConfirmBody =>
      'Il contenuto del backup verrà unito al database locale (nulla viene eliminato; le righe omonime prevalgono per updated_at più recente).';

  @override
  String bkRestored(Object n) {
    return 'Ripristino completato: $n righe inserite/aggiornate';
  }

  @override
  String get pvSection => 'Difesa privacy';

  @override
  String get pvBreachTitle => 'Verifica fughe email (HIBP)';

  @override
  String get pvBreachDesc =>
      'I controlli vanno diretti a haveibeenpwned.com (BYOK: la tua API key) — il server Abscondix non li vede. Solo attivazione manuale, nessun polling in background.';

  @override
  String get pvKeyOn =>
      'API key configurata (le richieste vanno dirette a HIBP)';

  @override
  String get pvKeyOff =>
      'Nessuna API key HIBP — verifica fughe non disponibile';

  @override
  String get pvKeyLabel => 'API key HIBP';

  @override
  String get pvKeySave => 'Salva';

  @override
  String get pvKeyClear => 'Cancella';

  @override
  String get pvKeyHint =>
      'Ottieni una key su haveibeenpwned.com/API/Key (abbonamento da \$3,95/mese); conservata solo nell\'archivio sicuro del dispositivo, le richieste partono dirette verso HIBP.';

  @override
  String get pvNoKey =>
      'Nessuna API key HIBP configurata — inserisci prima la tua key sopra (vedi la guida)';

  @override
  String get pvBreachMissingNoKey =>
      'Il punteggio esclude la dimensione fughe (nessuna key HIBP) — configurala e verifica per includerla.';

  @override
  String get pvNotChecked => 'Non verificato — tocca la riga';

  @override
  String pvBreachCount(Object n) {
    return 'Trovato in $n fughe di dati';
  }

  @override
  String get pvAddEmailLabel => 'Aggiungi email';

  @override
  String get pvAdd => 'Aggiungi';

  @override
  String get pvCheckAll => 'Verifica tutte le email';

  @override
  String pvCheckFailed(Object msg) {
    return 'Verifica non riuscita: $msg';
  }

  @override
  String get pvQuizTitle => 'Autovalutazione';

  @override
  String get pvQAuthCount =>
      'Numero di autorizzazioni di terze parti attive (app/siti/dispositivi)';

  @override
  String get pvQDeviceLevel =>
      'Abitudine a controllare i permessi del dispositivo';

  @override
  String get pvDevLevel0 => 'Mai';

  @override
  String get pvDevLevel1 => 'Occasionalmente';

  @override
  String get pvDevLevel2 => 'Solo quando ci sono problemi';

  @override
  String get pvDevLevel3 => 'Li controllo regolarmente';

  @override
  String get pvQEmail2fa => 'L\'email principale ha il 2FA';

  @override
  String get pvQPasswordManager => 'Uso un gestore di password';

  @override
  String get pvQAutolock => 'Auto-blocco attivo sul dispositivo';

  @override
  String get pvQBackupHabit => 'Abitudine di backup regolare';

  @override
  String get pvQPublicWifi =>
      'Prudenza con operazioni sensibili sul Wi-Fi pubblico';

  @override
  String get pvQBonus => 'Copia dei dati fuori dall\'app (+5)';

  @override
  String get pvCompute => 'Calcola punteggio privacy';

  @override
  String get pvGradeExcellent => 'Eccellente';

  @override
  String get pvGradeGood => 'Buono';

  @override
  String get pvGradePass => 'Sufficiente';

  @override
  String get pvGradeRisk => 'A rischio';

  @override
  String pvCompare(Object last, Object now) {
    return 'Prima $last → ora $now';
  }

  @override
  String pvMissing(Object dims) {
    return 'Non misurato: $dims (le altre dimensioni normalizzate)';
  }

  @override
  String get pvDimBreach => 'Fughe';

  @override
  String get pvDimAuth => 'Autorizzazioni';

  @override
  String get pvDimDevice => 'Dispositivo';

  @override
  String get pvDimBehavior => 'Comportamento';

  @override
  String get pvRBreaches => 'Email presente nei corpora di fughe';

  @override
  String get pvRHighRisk => 'Fughe da piattaforme ad alto rischio';

  @override
  String get pvRAuth => 'Troppe autorizzazioni attive';

  @override
  String get pvRDevice => 'Abitudine di controllo permessi insufficiente';

  @override
  String get pvShareHint =>
      'Fai uno screenshot e condividi il tuo punteggio privacy';

  @override
  String get importBill => 'Importa fatture (CSV Alipay/WeChat)';

  @override
  String get language => 'Lingua';

  @override
  String get layoutLockedItem => 'Obbligatorio';

  @override
  String get bellPreview => 'Anteprima';

  @override
  String get signOutTitle => 'Esci';

  @override
  String get signOutConfirm =>
      'Uscendo si verifica prima la sincronizzazione con il server: se sincronizzati, tutti i dati locali vengono eliminati (la copia sul server resta); altrimenti puoi bloccare oppure uscire perdendo i dati non sincronizzati.';

  @override
  String get signOutSyncChecking =>
      'Verifica della sincronizzazione con il server…';

  @override
  String get signOutWipeConfirm =>
      'I dati sono sincronizzati col server. Uscendo eliminerai TUTTI i dati locali di questo dispositivo (la copia sul server resta). Per riutilizzarlo, accedi e sincronizza. Uscire?';

  @override
  String get signOutUnsyncedBody =>
      'Alcuni dati non sono sincronizzati (sync fallita o foto non finite di caricare). Uscendo ora li perderai per sempre. Puoi invece bloccare e uscire dopo la sincronizzazione.';

  @override
  String get signOutNoServerBody =>
      'Nessun server di sincronizzazione configurato; i dati locali non hanno copia nel cloud. Uscendo ora perderai TUTTO per sempre. Puoi invece bloccare, configurare la sincronizzazione e uscire più tardi.';

  @override
  String get signOutLockBtn => 'Blocca invece (conserva i dati)';

  @override
  String get signOutLockedToast =>
      'Bloccato; dati conservati. Esci di nuovo dopo il prossimo sync riuscito';

  @override
  String get signOutExitAnywayBtn =>
      'Esci comunque (perdi i non sincronizzati)';

  @override
  String get signOutLoseConfirm =>
      'I dati non sincronizzati andranno persi per sempre. Uscire comunque?';

  @override
  String get gateRecoverWithCode =>
      'Recupera con il codice (passphrase dimenticata)';

  @override
  String get accRecoveryVerifyFailRetryTitle => 'Verifica non riuscita';

  @override
  String get accRecoveryVerifyFailRetry =>
      'Il codice non corrisponde — forse un errore di trascrizione. Mostrarlo di nuovo per controllare?';

  @override
  String get accRecoveryVerifyReshow => 'Mostra di nuovo';

  @override
  String get screenshotAllowTitle => 'Consenti screenshot';

  @override
  String get screenshotAllowSub =>
      'Disattivato per impostazione predefinita: Android blocca screenshot/registrazioni; iOS mostra una maschera durante la registrazione. Attivandolo, il contenuto può essere catturato (la cassaforte mantiene comunque la protezione quando il testo in chiaro è visibile).';

  @override
  String get accSwitchUseRecovery =>
      'Password dimenticata? Recupera col codice';

  @override
  String get accSwitchNeedUrlToken =>
      'Il percorso di recupero richiede prima l\'indirizzo del server e il token dell\'account';

  @override
  String get accSwitchRecovered =>
      'Recuperato col codice; impostata una nuova passphrase';

  @override
  String get screenCaptureMask =>
      'Registrazione schermo rilevata — contenuto nascosto finché non termina';

  @override
  String get wipeLocalTitle => 'Ripristino di fabbrica';

  @override
  String get wipeLocalDone => 'Riportato allo stato di nuova installazione';

  @override
  String get wipeInProgress =>
      'Cancellazione dei dati locali in corso, attendi…';

  @override
  String wipeFailed(Object e) {
    return 'Cancellazione non riuscita: $e\nRiprova (nessuno stato parziale)';
  }

  @override
  String wipeLocalFailed(Object err) {
    return 'Ripristino non riuscito: $err';
  }

  @override
  String get regPartialTitle => 'Account creato, cifratura non attivata';

  @override
  String regPartialBody(Object err) {
    return 'Registrazione incompleta: $err\n\nL\'account è stato creato (token salvato), ma la chiave di cifratura non è attiva. Tocca «Imposta passphrase e attiva» nella gestione account; il QR di migrazione resta indisponibile finché non completi.';
  }

  @override
  String get cfgQrNeedE2ee =>
      'QR di migrazione indisponibile finché la cifratura non è attiva — usa prima «Imposta passphrase e attiva»';

  @override
  String get layoutUseDefault => 'Layout predefinito';

  @override
  String get catTabExamKinds => 'Tipi di esame';

  @override
  String get catTabMetricKinds => 'Tipi di indicatore';

  @override
  String get kindListAdd => 'Aggiungi tipo';

  @override
  String get kindRemoveTitle => 'Rimuovi tipo';

  @override
  String get kindDeleteAction => 'Elimina';

  @override
  String get kindRemoveConfirm =>
      'I tipi rimossi spariscono dai menu a tendina; lo storico continua a mostrarli. Rimuovere?';

  @override
  String get kindListHint =>
      'Dizionario dei tipi (sincronizzato): i tipi aggiunti compaiono nei menu dei moduli.';

  @override
  String kindIdSubtitle(Object id) {
    return 'id $id (le rinomine non toccano i record salvati)';
  }

  @override
  String get kindNewNameLabel => 'Nuovo nome';

  @override
  String get catTabLocations => 'Luoghi';

  @override
  String get locAddRoom => 'Nuova stanza';

  @override
  String get locAddSpot => 'Aggiungi suggerimento posto';

  @override
  String locAddSpotOf(Object room) {
    return 'Aggiungi posto sotto «$room»';
  }

  @override
  String get locRemoveRoom => 'Rimuovi stanza';

  @override
  String locRemoveRoomConfirm(Object room) {
    return 'Rimuovere la stanza «$room» rimuove anche i suoi posti (i valori degli oggetti salvati restano invariati). Rimuovere?';
  }

  @override
  String get locRemoveSpot => 'Rimuovi suggerimento posto';

  @override
  String locRemoveSpotConfirm(Object spot) {
    return 'Rimuovere il posto «$spot»? (i valori degli oggetti salvati restano invariati)';
  }

  @override
  String get locDictHint =>
      'Dizionario luoghi (suggerimenti a due livelli): solo per i moduli; la rimozione non tocca gli oggetti salvati.';

  @override
  String get appLockedHint =>
      'Bloccato — inserisci la master passphrase per sbloccare i dati';

  @override
  String get appUnlock => 'Sblocca';

  @override
  String get newCategoryInline => 'Nuova categoria';

  @override
  String get themeTitle => 'Tema';

  @override
  String get themeAuto => 'Segui sistema';

  @override
  String get themeClassic => 'Scuro classico';

  @override
  String get themeLight => 'Chiaro';

  @override
  String get themeInk => 'Inchiostro';

  @override
  String get themeCeladon => 'Celadon';

  @override
  String get bellSwitchTitle => 'Suoneria promemoria';

  @override
  String get bellSwitchSubtitle =>
      'Suona all\'orario del promemoria; tocca la notifica o apri l\'app per fermarlo (flusso audio sveglia di sistema)';

  @override
  String get followSystem => 'Segui il sistema';

  @override
  String get notTranslated => 'Non ancora tradotto';

  @override
  String get sectionAccounts => 'Conti';

  @override
  String get accountNew => 'Nuovo conto';

  @override
  String get accountEdit => 'Modifica conto';

  @override
  String get accountName => 'Nome conto';

  @override
  String get kindSavings => 'Risparmio';

  @override
  String get kindCredit => 'Carta di credito';

  @override
  String get kindVirtualWallet => 'Portafoglio virtuale';

  @override
  String get accountCurrency => 'Valuta';

  @override
  String get accountInstitution => 'Istituto (facoltativo)';

  @override
  String get initialBalance => 'Saldo iniziale (CNY, anche negativo)';

  @override
  String get targetBalance =>
      'Saldo obiettivo (la differenza è registrata come rettifica)';

  @override
  String get accBalanceInvalid =>
      'Saldo non valido (negativo ammesso, fino a 2 decimali)';

  @override
  String get accountDeleteTitle => 'Elimina conto';

  @override
  String accountDeleteConfirm(Object name) {
    return 'Eliminare «$name»?\nLe transazioni restano (campo conto svuotato); anche la riga del saldo iniziale viene rimossa.';
  }

  @override
  String get toastAccountNameRequired => 'Il nome del conto è obbligatorio';

  @override
  String get setInitialBalance => 'Saldo iniziale';

  @override
  String get accountPicker => 'Conto';

  @override
  String get uncategorizedFunds => 'Non categorizzato';

  @override
  String get transferTab => 'Trasferimento';

  @override
  String transferFromAmount(Object symbol) {
    return 'Importo ($symbol) *';
  }

  @override
  String get initialBalanceRow => 'Saldo iniziale';

  @override
  String get balanceAdjustRow => 'Rettifica del saldo';

  @override
  String balanceInline(Object amount) {
    return 'Saldo $amount';
  }

  @override
  String transferToLine(Object name) {
    return 'Trasferimento a $name';
  }

  @override
  String get rateInvalid => 'Tasso non valido (positivo)';

  @override
  String transferRateLabel(Object from, Object to) {
    return 'Tasso (1 $from = $to)';
  }

  @override
  String get transferRateHint =>
      'Compilato automaticamente col tasso del giorno se disponibile; modificabile';

  @override
  String transferReceiveEstimate(Object symbol, Object amount) {
    return 'Ricevi ≈ $symbol$amount';
  }

  @override
  String get transferFrom => 'Dal conto';

  @override
  String get transferTo => 'Al conto';

  @override
  String get transferSameAccount =>
      'Conto di origine e destinazione non possono coincidere';

  @override
  String transferDone(Object filename) {
    return 'Pacchetto cifrato creato: $filename';
  }

  @override
  String get emptyMonth => 'Nessun record questo mese. Tocca + per aggiungerne';

  @override
  String get amountInvalid => 'Importo non valido (max 2 decimali)';

  @override
  String get pickCategoryFirst => 'Scegli una categoria';

  @override
  String get amountLabel => 'Importo (CNY)';

  @override
  String get noteOptional => 'Nota (facoltativa)';

  @override
  String get today => 'Oggi';

  @override
  String get save => 'Salva';

  @override
  String yearLabel(Object year) {
    return '$year';
  }

  @override
  String get balance => 'Saldo';

  @override
  String get ledgerSummaryIncome => 'Entrate';

  @override
  String get ledgerSummaryExpense => 'Uscite';

  @override
  String ledgerHeroSub(Object month, Object book, Object count) {
    return '$month · $book · $count libri';
  }

  @override
  String get ledgerDomainSettings => 'Impostazioni registro';

  @override
  String get ledgerBookAll => 'Tutti';

  @override
  String get ledgerDomainBooks => 'Libri · conti · categorie';

  @override
  String get ledgerDomainBooksSub => 'Gestisci libri, conti e categorie';

  @override
  String itemsSegVault(Object n) {
    return 'Cassaforte $n';
  }

  @override
  String get itemsDomainSettings => 'Impostazioni oggetti';

  @override
  String get itemsDomainCats => 'Categorie e luoghi';

  @override
  String get itemsDomainCatsSub =>
      'Gestisci categorie oggetti e dizionario luoghi';

  @override
  String get todayHeroTitle => 'Oggi';

  @override
  String todayHeroSub(Object date, Object n, Object m) {
    return '$date · $n impegni · $m da seguire';
  }

  @override
  String todayDigestExpense(Object amount) {
    return 'Speso questo mese: $amount';
  }

  @override
  String todayTodoSummary(num n, num m) {
    return '$n da fare oggi ($m scaduti)';
  }

  @override
  String get todayViewAll => 'Vedi tutto (Agenda)';

  @override
  String todayDigestRemind(Object n) {
    return '$n promemoria oggetti';
  }

  @override
  String get segChecklist => 'Liste';

  @override
  String get segForget => 'Note';

  @override
  String get paletteSearchBtn => 'Cerca';

  @override
  String get paletteRecordGroup => 'Dati';

  @override
  String get paletteRecordSub => 'record';

  @override
  String get setGroupAccountData => 'Account e dati';

  @override
  String get setGroupMe => 'Account';

  @override
  String get setGroupMyData => 'Dati';

  @override
  String get accDangerZone => 'Zona pericolosa';

  @override
  String get autoLockTitle => 'Auto-blocco';

  @override
  String get autoLockEnable => 'Auto-blocco';

  @override
  String get autoLockOnPause => 'Blocca quando lasci l\'app';

  @override
  String get autoLockOnSystemLock => 'Blocca quando lo schermo si blocca';

  @override
  String get autoLockIdleLabel =>
      'Blocca quando inattivo (app aperta ma inutilizzata)';

  @override
  String get autoLockIdleNever => 'Mai';

  @override
  String autoLockIdleMinutes(String n) {
    return '$n min';
  }

  @override
  String get autoLockIdleCustom => 'Personalizzato';

  @override
  String get autoLockIdleMinUnit => 'min';

  @override
  String get bioUnlockTitle => 'Sblocco rapido biometrico';

  @override
  String get bioUnlockSub =>
      'Impronta/volto al posto della passphrase (si conserva solo una chiave di sblocco, non la passphrase)';

  @override
  String get bioUnlockNoLockHint =>
      'Nessun blocco automatico attivo (mai bloccato), lo sblocco rapido non è necessario';

  @override
  String get bioUnlockEnableTitle => 'Attiva sblocco biometrico';

  @override
  String get categoryPickerTitle => 'Scegli una categoria';

  @override
  String get memberPicker => 'Membro';

  @override
  String get memberPickerNone => 'Non specificato';

  @override
  String get memberNameLabel => 'Nome del membro';

  @override
  String get bioUnlockEnableBody =>
      'Per attivarla inserisci la passphrase per la verifica — nell\'archivio sicuro verrà salvata solo la chiave di sblocco (non la passphrase), usata dopo il controllo biometrico.';

  @override
  String get seedResetTitle => 'Ricostruisci dati preimpostati';

  @override
  String get seedResetSub =>
      'Ricostruisci libri/categorie/membri preimpostati nella lingua corrente (i tuoi dati non vengono toccati)';

  @override
  String get seedResetConfirm =>
      'Le preimpostazioni verranno ripristinate ai nomi nella lingua corrente (preset rinominati e dati tuoi restano). Continuare?';

  @override
  String seedResetDone(Object n) {
    return 'Ricostruite $n righe preimpostate';
  }

  @override
  String get bioUnlockAuthReason =>
      'Verifica la biometria per attivare lo sblocco rapido';

  @override
  String get bioUnlockOn => 'Sblocco biometrico attivo';

  @override
  String get bioUnlockBtn => 'Sblocca con biometria';

  @override
  String get bioUnlockNotAvail =>
      'Biometria non disponibile su questo dispositivo';

  @override
  String get itemsSegVaultPlain => 'Cassaforte';

  @override
  String get setGroupSafety => 'Sicurezza';

  @override
  String get setGroupLook => 'Personalizzazione';

  @override
  String get setGroupAbout => 'Centro assistenza';

  @override
  String get setGroupSecurity => 'Sicurezza e comportamento';

  @override
  String get setGroupSmart => 'Intelligenza';

  @override
  String get setGroupSub => 'Abbonamenti';

  @override
  String get setFabPos => 'Posizione pulsante Aggiungi';

  @override
  String get setFabLeft => 'In basso a sinistra';

  @override
  String get setFabLeftHint =>
      'Sposta il pulsante «Aggiungi» in basso a sinistra (per mancini)';

  @override
  String get privacySectionName => 'Privacy';

  @override
  String get healthDomainCats => 'Tipi salute';

  @override
  String get itemStatusInPlace => 'In posto';

  @override
  String get itemStatusField => 'Stato';

  @override
  String get itemStatusLentOut => 'Prestato';

  @override
  String get itemStatusTransferred => 'Trasferito';

  @override
  String get itemStatusConfiscated => 'Confiscato';

  @override
  String get itemStatusLost => 'Perso';

  @override
  String get itemStatusDiscarded => 'Scartato';

  @override
  String get itemStatusConsumed => 'Consumato';

  @override
  String get itemStatusSold => 'Venduto';

  @override
  String get itemEventLend => 'Presta';

  @override
  String get itemEventReturn => 'Restituisci';

  @override
  String get itemEventTransfer => 'Trasferisci';

  @override
  String get itemEventConfiscate => 'Confisca';

  @override
  String get itemEventLose => 'Smarrimento';

  @override
  String get itemEventDiscard => 'Scarto';

  @override
  String get itemEventConsume => 'Consumo';

  @override
  String get itemEventSell => 'Vendita';

  @override
  String get itemEventNote => 'Nota';

  @override
  String get reminderWarranty => 'Garanzia';

  @override
  String get reminderValid => 'Validità';

  @override
  String get reminderReturnDue => 'Restituzione';

  @override
  String get reminderTrial => 'Fine prova';

  @override
  String get reminderPremium => 'Rinnovo automatico';

  @override
  String get reminderGrace => 'Scaduto — conferma il pagamento';

  @override
  String get reminderClaim => 'Termine denuncia sinistro';

  @override
  String get warrantyFilterLabel => 'Garanzia';

  @override
  String get warrantyAll => 'Tutti gli oggetti';

  @override
  String get warrantyIn => 'In garanzia';

  @override
  String get warrantyExpiring => 'In scadenza';

  @override
  String get warrantyExpired => 'Scaduta';

  @override
  String warrantyLeft(Object n) {
    return 'Restano $n giorni';
  }

  @override
  String warrantyExpiredAgo(Object n) {
    return 'Scaduta da $n giorni';
  }

  @override
  String get subTitle => 'Abbonamenti';

  @override
  String get subMonthlyTotal => 'Totale mensile';

  @override
  String get subYearlyTotal => 'Totale annuale';

  @override
  String get subCycleMonthly => 'Mensile';

  @override
  String get subCycleQuarterly => 'Trimestrale';

  @override
  String get subCycleYearly => 'Annuale';

  @override
  String subLastCharge(Object date) {
    return 'Ultimo $date';
  }

  @override
  String subNextExpected(Object date) {
    return 'Prossimo ~$date';
  }

  @override
  String subChargeCount(Object n) {
    return '$n addebiti';
  }

  @override
  String get subEmpty => 'Nessun addebito ricorrente rilevato';

  @override
  String get subEmptyHint =>
      'Rilevati quando stessa nota + importo compaiono almeno due volte a intervalli stabili. Indica l\'esercente nella nota (es. \'abbonamento video\') per migliori risultati.';

  @override
  String get subToItem => 'Crea come oggetto';

  @override
  String get subIgnore => 'Ignora';

  @override
  String get subCreated =>
      'Oggetto abbonamento creato (promemoria rinnovo attivi)';

  @override
  String get subEntryTooltip => 'Abbonamenti';

  @override
  String get kindPhysical => 'Fisico';

  @override
  String get kindVirtual => 'Virtuale';

  @override
  String get itemsTitle => 'Oggetti';

  @override
  String get filterAll => 'Tutti';

  @override
  String get showTerminal => 'Mostra usciti (trasferiti/scartati ecc.)';

  @override
  String get hideTerminal => 'Nascondi usciti';

  @override
  String get itemsEmpty => 'Nessun oggetto. Tocca + per aggiungere';

  @override
  String get filterCategory => 'Categoria';

  @override
  String get filterAllCategories => 'Tutte le categorie';

  @override
  String get filterStatus => 'Stato';

  @override
  String get filterAllStatuses => 'Tutti gli stati';

  @override
  String get menuReturn => 'Restituzione';

  @override
  String get menuGiveAway => 'Regala';

  @override
  String get menuReportLost => 'Segnala smarrimento';

  @override
  String get menuDiscard => 'Scarta';

  @override
  String get menuRestore => 'Ripristina in elenco';

  @override
  String get menuAddNote => 'Aggiungi nota';

  @override
  String get menuHistory => 'Cronologia eventi';

  @override
  String restoreConfirm(Object name, Object status) {
    return '«$name» è attualmente $status. Ripristinarlo nell\'elenco principale? La cronologia originale resta e viene aggiunta una nota di ripristino.';
  }

  @override
  String get restoreDone => 'Ripristinato';

  @override
  String daysOverdue(Object n) {
    return 'In ritardo di $n giorni';
  }

  @override
  String get dueToday => 'Scade oggi';

  @override
  String daysLeft(Object n) {
    return 'Mancano $n giorni';
  }

  @override
  String get itemNew => 'Nuovo oggetto';

  @override
  String get itemEdit => 'Modifica oggetto';

  @override
  String get kindHint =>
      'Crea prima i nuovi tipi in Gestisci → Categorie oggetti';

  @override
  String get fieldName => 'Nome';

  @override
  String get fieldCategory => 'Categoria';

  @override
  String get fieldQuantity => 'Quantità';

  @override
  String get fieldPrice => 'Prezzo (CNY)';

  @override
  String get fieldReturnDays => 'Prova (giorni)';

  @override
  String get fieldAcquiredDate => 'Data acquisto';

  @override
  String get fieldLocationRoom => 'Luogo · Dove';

  @override
  String get fieldLocationSpot => 'Luogo · Precisamente';

  @override
  String get suggestionsHint =>
      'Tocca per compilare · tieni premuto per rimuovere';

  @override
  String get noMatchHint =>
      'Nessun preset corrisponde. Scrivi liberamente (ricordato al salvataggio)';

  @override
  String removeRoomConfirm(Object name) {
    return 'Rimuovere il suggerimento «$name»?';
  }

  @override
  String get removeRoomImpact =>
      'Anche i suggerimenti correlati vengono rimossi. Incide solo sui suggerimenti, non sugli oggetti salvati.';

  @override
  String removeSpotConfirm(Object name) {
    return 'Rimuovere il suggerimento «$name»?';
  }

  @override
  String removeSpotImpact(Object room) {
    return 'Incide solo sui suggerimenti sotto «$room», non sugli oggetti salvati.';
  }

  @override
  String get pickRoomFirst =>
      'Scegli prima «Dove» a sinistra; «Precisamente» segue';

  @override
  String get fieldWarranty => 'Garanzia fino al';

  @override
  String get photoSectionTitle => 'Foto';

  @override
  String get photoAdd => 'Aggiungi';

  @override
  String get photoMissing => 'Foto non sul dispositivo';

  @override
  String get photoMissingHint =>
      'Le foto si sincronizzano cifrate end-to-end; questa non è ancora arrivata — sincronizza sul dispositivo che l\'ha aggiunta e riprova';

  @override
  String get photoPreviewTitle => 'Foto';

  @override
  String get photoDelete => 'Elimina foto';

  @override
  String get photoDeleteTitle => 'Elimina foto';

  @override
  String get photoDeleteConfirm =>
      'Eliminare questa foto? Anche la miniatura della voce sparirà.';

  @override
  String get photoFileMissing =>
      'Foto non sul dispositivo né nel canale cloud cifrato (recupero tentato; sincronizza il dispositivo sorgente e riprova)';

  @override
  String get fieldIssuer => 'Emittente';

  @override
  String get fieldValidUntil => 'Valido fino al';

  @override
  String get unlimited => 'Senza scadenza';

  @override
  String get unlimitedLabel => 'Senza scadenza (a lungo termine)';

  @override
  String get unset => 'Non impostato';

  @override
  String get fieldWebsite => 'Sito';

  @override
  String get websiteHint => 'es. www.iqiyi.com';

  @override
  String get fieldAccountRef => 'Account collegato';

  @override
  String get accountRefHint =>
      'Username/telefono/email (mai salvare password; usa un gestore)';

  @override
  String get fieldBalance => 'Valore/saldo (CNY)';

  @override
  String get autoRenew => 'Rinnovo automatico';

  @override
  String get toastNameRequired => 'Il nome è obbligatorio';

  @override
  String get toastCategoryRequired => 'Scegli una categoria';

  @override
  String get toastPriceInvalid => 'Prezzo non valido (max 2 decimali)';

  @override
  String get toastBalanceInvalid => 'Saldo non valido';

  @override
  String get btnUpdate => 'Aggiorna';

  @override
  String get deleteItem => 'Elimina';

  @override
  String get deleteItemTitle => 'Elimina oggetto';

  @override
  String deleteItemConfirm(Object name) {
    return 'Eliminare «$name»?\nSparisce dall\'elenco (la cronologia resta nel database).';
  }

  @override
  String recordEventTitle(Object name) {
    return '$name · Registra evento';
  }

  @override
  String get eventTypeLabel => 'Tipo di evento';

  @override
  String get eventOther => 'Altro (personalizzato)';

  @override
  String get customTypeLabel => 'Tipo personalizzato';

  @override
  String get customTypeHint => 'es. Riparazione / Lavaggio';

  @override
  String get eventDateLabel => 'Data evento';

  @override
  String get counterpartyLabel => 'Controparte';

  @override
  String get counterpartyRequired => 'Controparte';

  @override
  String get counterpartyHint => 'a chi / da chi / confiscato da';

  @override
  String get expectedReturnLabel => 'Restituzione prevista';

  @override
  String get toastTypeRequired => 'Scegli o scrivi il tipo di evento';

  @override
  String get toastCounterpartyRequired =>
      'Indica la controparte (a chi/da chi/confiscato da)';

  @override
  String get toastReturnDateRequired => 'Scegli la data di restituzione';

  @override
  String get btnRecord => 'Registra';

  @override
  String get noteLabel => 'Nota';

  @override
  String get itemCategoriesTitle => 'Categorie oggetti';

  @override
  String get newKind => 'Nuovo tipo';

  @override
  String categoryWithCount(Object name, Object n) {
    return '$name ($n)';
  }

  @override
  String newTopCategoryKind(Object kind) {
    return 'Nuova categoria di primo livello ($kind)';
  }

  @override
  String get newKindTitle => 'Nome del tipo';

  @override
  String get disableKeepHistoryItems => 'Disattiva (oggetti conservati)';

  @override
  String get defaultCategoryName => 'Altro';

  @override
  String eventsHistoryTitle(Object name) {
    return 'Cronologia eventi · $name';
  }

  @override
  String get noEvents => 'Nessun evento';

  @override
  String loadFailed(Object e) {
    return 'Caricamento non riuscito: $e';
  }

  @override
  String expectedReturnOn(Object date) {
    return 'Restituire entro $date';
  }

  @override
  String get cfgShowQr => 'QR di migrazione dispositivo';

  @override
  String get cfgQrNeedSaved => 'Compila prima URL del server e token';

  @override
  String get cfgQrHint =>
      'Scansiona il codice (o digita il codice di abbinamento a 8 cifre sotto), poi inserisci la master passphrase sul nuovo dispositivo. Codice monouso, valido 10 minuti.';

  @override
  String get cfgQrInvalid => 'Codice di configurazione non valido';

  @override
  String cfgQrExpiry(Object t) {
    return 'Valido fino a $t (monouso; rigenera dopo la scadenza)';
  }

  @override
  String get cfgQrLegacyHint =>
      'Importato un codice legacy (conteneva credenziali). Preferisci il nuovo codice di abbinamento per la migrazione, così i restano identificabili singolarmente.';

  @override
  String get cfgQrImported => 'Compilato — verifica e tocca Salva';

  @override
  String get cfgQrScanHint =>
      'Inquadra il QR di configurazione mostrato sull\'altro dispositivo';

  @override
  String scanCameraFailed(Object detail) {
    return 'Inizializzazione fotocamera non riuscita: $detail';
  }

  @override
  String get syncSaved => 'Salvato';

  @override
  String get syncUnsaved => 'Non salvato';

  @override
  String get syncNow => 'Sincronizza ora';

  @override
  String get syncNever => 'Mai sincronizzato';

  @override
  String get syncSyncing => 'Sincronizzazione…';

  @override
  String get syncNotConfigured => 'Server non configurato';

  @override
  String syncOk(Object pushed, Object pulled) {
    return 'OK: inviati $pushed / ricevuti $pulled';
  }

  @override
  String syncFailed(Object error) {
    return 'Non riuscito: $error';
  }

  @override
  String get importTitle => 'Importa fatture';

  @override
  String get csvFileLabel => 'Fatture CSV';

  @override
  String get pickCsv => 'Scegli il file CSV delle fatture';

  @override
  String get repick => 'Riseleziona il file';

  @override
  String get importHint =>
      'Supporta CSV di Alipay / WeChat / Qianji / SuiShouJi / JD Finance (GBK e UTF-8).\nRimborsi, in sospeso, trasferimenti e righe escluse vengono saltati; reimportare lo stesso file dà 0 nuove.';

  @override
  String get importUnrecognized =>
      'Formato non riconosciuto: nessuna intestazione di origine supportata trovata.\nSupportati: Alipay / WeChat / Qianji / SuiShouJi / JD Finance.\nAssicurati di aver esportato il CSV originale (non risalvato con Excel).';

  @override
  String readFileFailed(Object e) {
    return 'Lettura file non riuscita: $e';
  }

  @override
  String get noBook => 'Nessun libro disponibile. Creane uno in Gestisci';

  @override
  String missingCategory(Object n) {
    return '$n righe senza categoria (mappatura automatica mancata). Sceglierle una a una o usa un\'altra categoria.';
  }

  @override
  String get confirmImport => 'Importa';

  @override
  String importDone(Object added, Object dup, Object invalid) {
    return 'Fatto: aggiunte $added, duplicati saltati $dup, non validi saltati $invalid';
  }

  @override
  String summarySource(Object src) {
    return 'Origine: $src';
  }

  @override
  String summaryImportable(Object n) {
    return '$n importabili';
  }

  @override
  String summaryDup(Object n) {
    return '$n duplicati';
  }

  @override
  String summaryNoMap(Object n) {
    return '$n senza categoria';
  }

  @override
  String summarySkipped(Object n) {
    return '$n saltati automaticamente (rimborsi/in sospeso/esclusi ecc.)';
  }

  @override
  String get noCategoryLabel => 'Senza categoria';

  @override
  String skipPrefix(Object reason) {
    return 'Salta: $reason';
  }

  @override
  String get dupRow => 'Duplicato (esiste già stessa impronta)';

  @override
  String get suspectedDup =>
      'Possibile duplicato: stesso orario e importo di un record esistente (nota diversa) — annulla l\'import se è lo stesso';

  @override
  String get txnDetailTitle => 'Dettagli transazione';

  @override
  String get detailKind => 'Tipo';

  @override
  String get detailCategory => 'Categoria';

  @override
  String get detailAmount => 'Importo';

  @override
  String get detailAccount => 'Conto';

  @override
  String get detailBalanceAfter => 'Saldo dopo';

  @override
  String get detailTransferTo => 'Al conto';

  @override
  String get detailReceived => 'Ricevuto';

  @override
  String get detailRate => 'Tasso';

  @override
  String rateOneTo(Object from, Object rate, Object to) {
    return '1 $from = $rate $to';
  }

  @override
  String get detailCurrency => 'Valuta';

  @override
  String get detailNote => 'Nota';

  @override
  String get detailTags => 'Etichette';

  @override
  String get detailOccurredAt => 'Data/ora';

  @override
  String get detailCreatedAt => 'Registrato';

  @override
  String get detailUuid => 'ID';

  @override
  String get noNote => 'Nessuna nota';

  @override
  String get kindTransferRow => 'Trasferimento';

  @override
  String get detailDelete => 'Elimina questa transazione';

  @override
  String get currentBalanceLabel => 'Saldo attuale';

  @override
  String get accountTxns => 'Transazioni';

  @override
  String get accountTxnsEmpty => 'Nessuna transazione';

  @override
  String fromAccountLine(Object name) {
    return 'Da $name';
  }

  @override
  String get trashTitle => 'Cestino';

  @override
  String get trashScopeLedger => 'Cestino registri';

  @override
  String get trashScopeItems => 'Cestino oggetti';

  @override
  String get trashScopeHealth => 'Cestino salute';

  @override
  String get trashScopeToday => 'Cestino agenda';

  @override
  String get trashEmpty => 'Il cestino è vuoto';

  @override
  String get addFirstTxn => 'Prima registrazione';

  @override
  String trashCount(Object n) {
    return '$n record eliminati';
  }

  @override
  String get trashSub =>
      'I record eliminati restano qui e si ripristinano quando vuoi';

  @override
  String get restore => 'Ripristina';

  @override
  String get movedToTrash => 'Spostato nel cestino';

  @override
  String selectionCount(num n) {
    return '$n selezionati';
  }

  @override
  String get selectionAll => 'Seleziona tutto';

  @override
  String deletedAtLine(Object time) {
    return 'Eliminato $time';
  }

  @override
  String get trashTabDeleted => 'Eliminati';

  @override
  String get trashTabConflicts => 'Cronologia conflitti';

  @override
  String get conflictEmpty => 'Nessuno snapshot di conflitto';

  @override
  String get conflictSub =>
      'Le versioni sovrascritte dai conflitti di sync restano 30 giorni e si ripristinano';

  @override
  String conflictLine(Object loser, Object winner) {
    return 'Versione di $loser · sovrascritta $winner';
  }

  @override
  String get healthEmpty => 'Nessuna visita registrata';

  @override
  String get healthAdd => 'Aggiungi visita';

  @override
  String get healthEdit => 'Modifica visita';

  @override
  String healthDatePick(Object date) {
    return 'Data visita $date';
  }

  @override
  String get healthOrg => 'Struttura';

  @override
  String get healthDepartment => 'Reparto';

  @override
  String get healthDoctor => 'Medico';

  @override
  String get healthChiefComplaint => 'Motivo della visita';

  @override
  String get healthDiagnosis => 'Diagnosi (come riferita dal medico)';

  @override
  String get healthTreatment => 'Trattamento e terapie';

  @override
  String get healthFollowupPick => 'Data controllo (facoltativa)';

  @override
  String healthFollowupOn(Object date) {
    return 'Controllo $date';
  }

  @override
  String get healthFollowupClear => 'Cancella data controllo';

  @override
  String get healthNote => 'Nota';

  @override
  String get healthVisitFallback => 'Visita';

  @override
  String get healthFollowupGen => 'Crea promemoria controllo';

  @override
  String get healthFollowupDone => 'Promemoria controllo creato';

  @override
  String healthFollowupSchTitle(Object where) {
    return 'Controllo: $where';
  }

  @override
  String healthYearLabel(Object y) {
    return '$y';
  }

  @override
  String get healthConsentTitle => 'Attiva cartella clinica';

  @override
  String get healthConsentAgree => 'Acconsenti e attiva';

  @override
  String get healthConsentLater => 'Non ora';

  @override
  String get healthConsentP1 =>
      'Cosa si registra: visite, piani farmacologici e parametri, tutti inseriti manualmente da te.';

  @override
  String get healthConsentP2 =>
      'Dove risiede: solo su questo dispositivo (cifrato localmente); la sincronizzazione nel cloud dei dati salute richiede sempre la cifratura end-to-end.';

  @override
  String get healthConsentP3 =>
      'Conservazione: interamente sotto il tuo controllo — elimina record singoli o cancella tutti i dati salute quando vuoi.';

  @override
  String get healthConsentP4 =>
      'Abscondix non fornisce consulenza medica, diagnosi o terapie — questa funzione serve solo a registrare e ricordare.';

  @override
  String get healthTabVisits => 'Visite';

  @override
  String get healthTabMetrics => 'Parametri';

  @override
  String get metricEmpty =>
      'Nessun parametro — aggiungine uno per filtrare per tipo';

  @override
  String get metricAdd => 'Aggiungi parametro';

  @override
  String get metricTrendTitle => 'Panoramica tendenze';

  @override
  String get metricEdit => 'Modifica parametro';

  @override
  String metricDatePick(Object date) {
    return 'Misurato $date';
  }

  @override
  String get metricTypeLabel => 'Tipo di parametro';

  @override
  String get metricTypeBp => 'Pressione';

  @override
  String get metricTypeGlucose => 'Glicemia';

  @override
  String get metricTypeWeight => 'Peso';

  @override
  String get metricTypeHeight => 'Altezza';

  @override
  String get metricTypeHr => 'Frequenza';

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
  String get metricValueLabel => 'Valore';

  @override
  String get metricValueRequired => 'Il valore è obbligatorio';

  @override
  String get metricValueHint => 'es. 120/80 o 65,5';

  @override
  String get metricAll => 'Tutti';

  @override
  String get metricLatest => 'Più recenti';

  @override
  String get metricEarliest => 'Più antichi';

  @override
  String get metricCount => 'Conteggio';

  @override
  String metricCountN(Object n) {
    return '$n voci';
  }

  @override
  String syncWarnBadCipherSkip(Object n) {
    return 'Saltate $n righe cifrate con una chiave vecchia (dati antecedenti al cambio chiave sul server; illeggibili con la chiave attuale, ignorate)';
  }

  @override
  String get syncWarnGatedStalePush =>
      'Invio delle nuove rotte (agenda/cassaforte/salute) non riuscito — si ripristina da solo dopo l\'aggiornamento del server, nessuna azione';

  @override
  String get syncWarnGatedStalePull =>
      'Recupero delle nuove rotte (agenda/cassaforte/salute) non riuscito — si ripristina da solo dopo l\'aggiornamento del server';

  @override
  String syncWarnPhotoBlobFailed(Object detail) {
    return 'Canale foto non riuscito: $detail';
  }

  @override
  String syncWarnPhotoBlobDropped(Object n) {
    return 'Il canale foto ha scartato $n blob con hash non corrispondente';
  }

  @override
  String get healthTabMeds => 'Farmaci';

  @override
  String get medEmpty => 'Nessun piano farmacologico';

  @override
  String get medAdd => 'Aggiungi farmaco';

  @override
  String get medEdit => 'Modifica farmaco';

  @override
  String get medName => 'Nome';

  @override
  String get medDosage => 'Dosaggio (es. 1 compressa 250mg)';

  @override
  String get medTimes => 'Orari giornalieri';

  @override
  String get medAddTime => 'Aggiungi orario';

  @override
  String medStartPick(Object date) {
    return 'Inizio $date';
  }

  @override
  String get medEndPick => 'Data fine (vuoto = in corso)';

  @override
  String medEndsOn(Object date) {
    return 'fino a $date';
  }

  @override
  String get medEndClear => 'Cancella data fine';

  @override
  String get medOngoing => 'In corso';

  @override
  String get medRemind => 'Promemoria agli orari';

  @override
  String get medRemindOn => 'Promemoria attivo';

  @override
  String get healthTabExams => 'Esami';

  @override
  String get examEmpty => 'Nessun esame registrato';

  @override
  String get examAdd => 'Aggiungi esame';

  @override
  String get examEdit => 'Modifica esame';

  @override
  String examDatePick(Object date) {
    return 'Data esame $date';
  }

  @override
  String get examKind => 'Tipo di esame';

  @override
  String get examKindExam => 'Checkup';

  @override
  String get examKindBlood => 'Analisi del sangue';

  @override
  String get examKindImaging => 'Diagnostica per immagini';

  @override
  String get examKindOther => 'Altro';

  @override
  String get examOrg => 'Struttura';

  @override
  String get examItems =>
      'Voci e risultati (uno per riga, es.: emocromo normale)';

  @override
  String get examConclusion => 'Conclusioni';

  @override
  String examPhotoN(Object n) {
    return '$n foto';
  }

  @override
  String exportRowsN(Object n) {
    return '$n righe';
  }

  @override
  String get photoImageFilter => 'Immagini';

  @override
  String get photoSourceTakeCamera => 'Scatta foto';

  @override
  String get photoSourceFromGallery => 'Scegli dalla libreria';

  @override
  String get photoSourceTitle => 'Aggiungi foto';

  @override
  String get kitTitle => 'Kit di emergenza';

  @override
  String get kitIntro =>
      'Prepara in anticipo i dati importanti per un contatto fidato, qualora un incidente ti impedisse di accedere all\'account. Le richieste attivano un periodo d\'attesa; puoi porre veto in ogni momento e l\'uso normale rinvia la consegna. I pacchetti sono cifrati end-to-end — il server non li legge.';

  @override
  String get kitWaitDays => 'Periodo d\'attesa';

  @override
  String get kitWaitDaysCustom => 'Giorni personalizzati';

  @override
  String kitWaitDaysInvalid(Object min, Object max) {
    return 'Il periodo personalizzato deve essere di $min-$max giorni';
  }

  @override
  String kitMaterialBody(Object url, Object code) {
    return 'Materiale di reclamo del kit di emergenza Abscondix\nLink: $url\nCodice: $code\nApri il link e inserisci il codice (dopo l\'attesa).';
  }

  @override
  String get kitWaitDaysHint =>
      'Il contatto attende N giorni dalla richiesta; ogni tua apertura dell\'app la rinvia.';

  @override
  String get kitDaysUnit => 'giorni';

  @override
  String get kitDomains => 'Contenuto del pacchetto';

  @override
  String get kitVaultPick =>
      'Voci cassaforte (off di default; i contatti otterranno quelle credenziali in chiaro permanentemente)';

  @override
  String get kitVaultEmpty => 'Nessuna voce in cassaforte';

  @override
  String get kitNote => 'Messaggio';

  @override
  String get kitNoteHint => 'Indicazioni per i tuoi contatti (facoltative)';

  @override
  String get kitContacts => 'Contatti (1-3, ciascuno col proprio livello)';

  @override
  String get kitAddContact => 'Aggiungi contatto';

  @override
  String get kitClaimCode => 'Codice di reclamo';

  @override
  String get kitRegenerate => 'Rigenera';

  @override
  String get kitSave => 'Pacchettizza e salva';

  @override
  String get kitSavedTitle =>
      'Pacchettizzato — consegna ora i materiali di reclamo';

  @override
  String get kitClaimMaterialHint =>
      'Consegna i materiali (link + codice) fuori banda; basta aprire il link e inserire il codice (dopo l\'attesa). Il codice si rigenera modificando il contatto — conserva gli ultimi materiali al sicuro.';

  @override
  String get kitSlotLabel => 'Slot';

  @override
  String get kitMaterialCopied => 'Consegnato, chiudi';

  @override
  String get kitErrNoContact => 'Aggiungi almeno un contatto';

  @override
  String get kitErrNoContent =>
      'Seleziona almeno un ambito o una voce della cassaforte';

  @override
  String get kitStatusTitle => 'Stato del kit';

  @override
  String get kitBlobSize => 'Dimensione pacchetto';

  @override
  String get kitUpdatedAt => 'Aggiornato';

  @override
  String get kitRequests => 'Richieste di accesso';

  @override
  String get kitNoRequests => 'Nessuna richiesta in corso';

  @override
  String get kitRequestedAt => 'Richiesto';

  @override
  String get kitReadyAt => 'Rilascio';

  @override
  String get kitVeto => 'Veto';

  @override
  String get kitVetoDone => 'Richiesta respinta';

  @override
  String get kitVetoFail => 'Veto non riuscito, riprova';

  @override
  String get kitClaimMaterialTitle => 'Materiali di reclamo';

  @override
  String get kitMaterialsLocked =>
      'Cassaforte bloccata — materiali non disponibili';

  @override
  String get kitLoadFail =>
      'Caricamento dei dati del kit non riuscito (rete o server non disponibili)';

  @override
  String get kitRepack => 'Ripacchettizza';

  @override
  String get kitDelete => 'Elimina kit';

  @override
  String get kitConfirmDelete =>
      'I contatti non potranno più reclamarlo (il contenuto già reclamato non è revocabile). Eliminare?';

  @override
  String get kitDeleted => 'Kit eliminato';

  @override
  String get kitDeleteFail => 'Eliminazione non riuscita, riprova';

  @override
  String get kitShareButton => 'Condividi / salva immagine';

  @override
  String get kitCopyButton => 'Copia testo';

  @override
  String get kitCopiedDone => 'Materiali copiati';

  @override
  String get kitShareUnsupported =>
      'Condivisione di sistema non disponibile — usa Copia testo';

  @override
  String get kitContentTitle => 'Contenuto del pacchetto';

  @override
  String get kitRowsUnit => 'righe';

  @override
  String get kitVaultPickShort => 'Cassaforte';

  @override
  String get kitFilesSection => 'File del pacchetto (condivisi da tutti i kit)';

  @override
  String get kitFilesEmpty =>
      'Allega file qualsiasi come testamenti o contratti — cifrati; i destinatari li trovano in files/ dopo il reclamo';

  @override
  String get kitFilesAdd => 'Aggiungi file';

  @override
  String get kitContentHint =>
      'Statistiche live della tua libreria; il repack automatico mantiene il pacchetto sincronizzato (rinomini, aggiunte, cancellazioni e foto lo innescano).';

  @override
  String get kitAddNew => 'Nuovo kit di emergenza';

  @override
  String get visitEmptyLight => 'Nessuna visita (esami sotto)';

  @override
  String get kitEmptyHint =>
      'Nessun kit — tocca + in basso a destra per creare il primo';

  @override
  String get kitLimitHint => 'Limite di kit raggiunto';

  @override
  String get kitContactsUnit => 'contatti';

  @override
  String kitPendingN(Object n, Object date) {
    return '$n richieste in corso (prima $date)';
  }

  @override
  String get kitConfigure => 'Configura kit';

  @override
  String get kitEdit => 'Modifica';

  @override
  String get kitRepacked => 'Ripacchettizzato';

  @override
  String get kitUnlockToView => 'Sblocca per vedere';

  @override
  String get kitUnlockPassphraseLabel => 'Master passphrase';

  @override
  String get kitUnlocked => 'Sbloccato';

  @override
  String get kitUnlockFail => 'Passphrase errata o sblocco non riuscito';

  @override
  String get kitClaimedOn => 'reclamato il';

  @override
  String get kitVetoedOn => 'respinto il';

  @override
  String get receiptScanTooltip => 'Scansiona la ricevuta';

  @override
  String get receiptScanBtn => 'Scansiona ricevuta';

  @override
  String get regNickLabel => 'Nickname';

  @override
  String get regAvatarLabel => 'Avatar';

  @override
  String get accProfileEntry => 'Nickname e avatar';

  @override
  String get accProfileRefreshServer => 'Aggiorna profilo dal server';

  @override
  String get accProfileRefreshConfirm =>
      'Elimina solo la cache locale del profilo e riscarica nickname/avatar dal server. Gli altri dati restano intatti. Continuare?';

  @override
  String get accProfileRefreshDone => 'Profilo aggiornato dal server';

  @override
  String get accProfileRefreshMissing =>
      'Nessun profilo sul server; salvalo prima su un altro dispositivo';

  @override
  String get accProfileSaved => 'Profilo aggiornato';

  @override
  String get accProfileNeedName => 'Il nickname non può essere vuoto';

  @override
  String get layoutEditEntry => 'Modifica layout';

  @override
  String get avatarNotImage => 'Non è un\'immagine valida, scegline un\'altra';

  @override
  String get storageUsageTitle => 'Spazio (dispositivo / cloud)';

  @override
  String get storageLabelRecords => 'Record cifrati';

  @override
  String get storageLabelFiles => 'File';

  @override
  String get storageLabelBackup => 'Backup';

  @override
  String get storageLabelSpace => 'Spazio usato';

  @override
  String get storagePieTitle => 'Composizione del cloud';

  @override
  String get storageCountHint =>
      'I conteggi includono il cestino; i totali cloud sono per account (tutti i dispositivi)';

  @override
  String get noteTitle => 'Nota rapida';

  @override
  String get noteFieldTitle => 'Titolo (facoltativo)';

  @override
  String get noteFieldContent => 'Contenuto';

  @override
  String get noteEmpty => 'Nessuna nota — tocca + in basso a destra';

  @override
  String get dataAddMedia => 'Foto / video / audio / file';

  @override
  String get dataAddVault => 'Password / documenti / carte…';

  @override
  String get dataAddPlace => 'Luogo';

  @override
  String get dataCatPhoto => 'Foto';

  @override
  String get dataCatVideo => 'Video';

  @override
  String get dataCatAudio => 'Audio';

  @override
  String get dataCatFile => 'File';

  @override
  String get dataCatPlace => 'Luoghi';

  @override
  String get dataCatAdd => 'Aggiungi';

  @override
  String get dataCatOrderEdit => 'Ordine categorie libreria';

  @override
  String get vaultBoxEmpty =>
      'L\'archivio blindato è vuoto — scegli voci dalle schede per spostarle qui';

  @override
  String get vaultBoxMoveOut => 'Togli dalla cassaforte';

  @override
  String get vaultBoxPickTitle =>
      'Scegli una voce da spostare nella cassaforte';

  @override
  String get dataEmptyTitle => 'La tua libreria è vuota';

  @override
  String get dataEmptyHint =>
      'Foto, password, documenti, carte, luoghi, note… conservale qui; sposta nella cassaforte per proteggerle.';

  @override
  String get singleTabTitle => 'Già aperto in un\'altra scheda';

  @override
  String get singleTabBody =>
      'Per la sicurezza dei dati, una sola scheda per browser. Torna a quella aperta; dopo averla chiusa, aggiorna questa pagina.';

  @override
  String get storageTotalUsed => 'Totale usato';

  @override
  String get storageUnlimited => 'illimitato';

  @override
  String get storageCloudUnavailable =>
      'L\'uso cloud richiede l\'accesso (server meno recenti non supportati)';

  @override
  String get receiptScanEmpty => 'Nessun testo della ricevuta riconosciuto';

  @override
  String get receiptScanNoAmount =>
      'Importo non riconosciuto, inseriscilo manualmente';

  @override
  String get bellStyleTitle => 'Suoneria';

  @override
  String get bellStyleMarimba => 'Marimba (predefinita)';

  @override
  String get bellStyleAlarm => 'Allarme crescente';

  @override
  String get bellStyleAscending => 'Ascendente brillante';

  @override
  String get bellStyleBouncy => 'Staccato vivace';

  @override
  String get bellStyleDuet => 'Duetto marimba';

  @override
  String get bellStyleLullaby => 'Kalimba delicata';

  @override
  String get ocrTurnToText => 'In testo';

  @override
  String get ocrResultTitle => 'Testo riconosciuto';

  @override
  String get ocrWriteIn => 'Scrivi nel record';

  @override
  String get ocrCopy => 'Copia';

  @override
  String get ocrEmpty => 'Nessun testo riconosciuto';

  @override
  String get ocrFailed => 'Riconoscimento non riuscito; riprova o digita';

  @override
  String get ocrNotSupported =>
      'Il riconoscimento del testo non è supportato su questo dispositivo';

  @override
  String get ocrFbLink => 'Impreciso? Aiutaci a migliorare';

  @override
  String get ocrFbDialogTitle => 'Aiuta a migliorare il riconoscimento';

  @override
  String get ocrFbDialogBody =>
      'L’e-mail di feedback viene letta dal nostro team di supporto; le foto di ricevute allegate servono solo a migliorare l’algoritmo di riconoscimento. Puoi controllare o rimuovere gli allegati nella tua app e-mail prima dell’invio. Il contenuto riconosciuto non viene mai caricato automaticamente — solo le e-mail che invii tu lasciano il dispositivo.';

  @override
  String get ocrFbGo => 'Continua';

  @override
  String get ocrFbMailSubject =>
      '[OCR] Feedback sulla qualità del riconoscimento';

  @override
  String ocrFbMailBody(Object platform, Object version) {
    return 'Descrivi il problema di riconoscimento (tipo di documento, cosa non ha funzionato):\n\n\nAllega la foto del documento originale (aggiungila nella tua app e-mail) — serve solo a migliorare l’algoritmo di riconoscimento.\n\n—\nVersione app: $version\nPiattaforma: $platform';
  }

  @override
  String get groupSectionTitle => 'Condivisione familiare';

  @override
  String get groupPageTitle => 'Condivisione familiare';

  @override
  String get groupEmpty => 'Nessun gruppo familiare';

  @override
  String get groupCreate => 'Crea gruppo familiare';

  @override
  String get groupCreateHint => 'Nome gruppo (es. La nostra casa)';

  @override
  String get groupJoin => 'Unisciti al gruppo';

  @override
  String get groupJoinHint => 'Inserisci il codice invito';

  @override
  String get groupRoleReadwrite => 'Lettura e scrittura';

  @override
  String get groupRoleReadonly => 'Sola lettura';

  @override
  String get groupMembersTitle => 'Membri';

  @override
  String get groupInvite => 'Invita membro';

  @override
  String get groupInviteTitle => 'Invito membro';

  @override
  String get groupInviteHint =>
      'Invia questo codice o QR alla famiglia. Monouso, valido 7 giorni.';

  @override
  String get groupInviteRoleLabel => 'Permesso del nuovo membro';

  @override
  String get groupCopyCode => 'Copia codice';

  @override
  String get groupCopied => 'Copiato';

  @override
  String get groupCreated => 'Gruppo creato';

  @override
  String get groupJoined => 'Ti sei unito al gruppo';

  @override
  String get groupLeave => 'Lascia il gruppo';

  @override
  String get groupLeaveConfirm => 'Non vedrai più i dati condivisi del gruppo.';

  @override
  String get groupDissolve => 'Sciogli il gruppo';

  @override
  String get groupDissolveConfirm =>
      'Tutti i membri perderanno l\'accesso ai dati condivisi, in modo irreversibile.';

  @override
  String get groupRemoveMember => 'Rimuovi membro';

  @override
  String get groupRemoveConfirm => 'Il membro non vedrà più i dati condivisi.';

  @override
  String get groupMakeReadwrite => 'Imposta lettura e scrittura';

  @override
  String get groupMakeReadonly => 'Imposta sola lettura';

  @override
  String get groupMeSuffix => ' (io)';

  @override
  String get groupOwnerBadge => 'Creatore';

  @override
  String get bookShare => 'Condividi col gruppo';

  @override
  String get bookSharedTooltip => 'Condiviso in famiglia';

  @override
  String get ledgerPickBook => 'Scegli libro';

  @override
  String get ledgerMyBooks => 'I miei libri';

  @override
  String get ledgerFamilyBooks => 'Libri di famiglia';

  @override
  String get groupInvitesManage => 'Gestisci inviti';

  @override
  String get groupInviteRevoke => 'Revoca';

  @override
  String get groupInviteRevokeConfirm =>
      'Il codice invito verrà invalidato immediatamente.';

  @override
  String get groupInviteNone => 'Nessun invito attivo';

  @override
  String groupInviteUsed(Object used, Object max) {
    return 'Usati $used/$max';
  }

  @override
  String get groupRotating => 'Rotazione della chiave condivisa…';

  @override
  String get groupRotatedDone => 'Chiave condivisa ruotata';

  @override
  String groupRotateFailed(Object error) {
    return 'Rotazione non riuscita: $error';
  }

  @override
  String get groupShareScope => 'Ambito di condivisione';

  @override
  String get shareTreeEmpty => 'Ancora nulla';

  @override
  String get shareRowInheritedTooltip =>
      'Coperto da un ambito padre (dominio/categoria) — rimuovi prima il padre per regolare questa voce';

  @override
  String get shareTreeRecentLimit => 'Mostra solo le ultime 50 voci';

  @override
  String get groupJoinOpenTitle => 'Consenti l\'ingresso di nuovi membri';

  @override
  String get groupJoinOpenSub =>
      'Quando è spento, tutti i codici invito sono sospesi; i membri esistenti non sono toccati';

  @override
  String get inviteStatusActive => 'Attivo';

  @override
  String get inviteStatusUsed => 'Esaurito';

  @override
  String get inviteStatusExpired => 'Scaduto';

  @override
  String get inviteStatusRevoked => 'Revocato';

  @override
  String get groupRoleReadwriteSub =>
      'Può registrare, modificare e condividere i propri contenuti';

  @override
  String get groupRoleReadonlySub =>
      'Solo visualizzazione dei contenuti condivisi';

  @override
  String get groupScanJoin => 'Scansiona per unirti';

  @override
  String get inviteShowQr => 'Mostra QR';

  @override
  String get groupMembersLoadError =>
      'Caricamento membri non riuscito — se sei stato rimosso, le copie locali sono solo di riferimento (pulisci in gestione dati)';

  @override
  String get regModeInvite => 'Codice invito';

  @override
  String get regEmail => 'Email';

  @override
  String get regSendCode => 'Invia codice';

  @override
  String get regModeOpen => 'Registrazione aperta';

  @override
  String get regVCodeLabel => 'Codice email';

  @override
  String get regOpenModeHint =>
      'Codice inviato. Inseriscilo nella pagina di registrazione; in caso di errore vedrai il motivo dal server (finestra chiusa/quota esaurita).';

  @override
  String get accRegisterBody =>
      'Tre passi: URL del server + codice invito (monouso, emesso dall\'admin) + master passphrase. Sync e cifratura si configurano da sole.';

  @override
  String get regSubmit => 'Registrati';

  @override
  String get regDoneTitle => 'Registrato — sync configurata';

  @override
  String regDoneUser(Object id) {
    return 'ID utente: $id';
  }

  @override
  String get regDoneNext =>
      'Token salvato automaticamente. Cifratura attiva, prima sincronizzazione completata — null\'altro da fare.';

  @override
  String get regDoneNextV2 =>
      'Password impostata, cifratura attiva, prima sync completata.\n\nPer accedere su altri dispositivi, genera un codice di abbinamento in «I miei dispositivi».';

  @override
  String get regSwitchTitle => 'Cambiare account? Ci sono dati locali';

  @override
  String get regSwitchBody =>
      'Il dispositivo conserva dati e chiavi dell\'account attuale. Cambiando ora, la prossima sync li spingerebbe nel nuovo account. Consigliato «Pulisci e cambia»: i dati locali vengono cancellati (la copia sul server del vecchio account resta), poi imposti la passphrase e risincronizzi.';

  @override
  String get regSwitchWipe => 'Pulisci e cambia';

  @override
  String get accRegister => 'Registra nuovo account';

  @override
  String get accCodeHint =>
      'Codice invito monouso emesso dall\'admin — per creare un nuovo account';

  @override
  String get accNewPassHint =>
      'Min 8 caratteri; cifra i tuoi dati — ripristinabile col codice di recupero';

  @override
  String get accFieldUrl => 'URL server';

  @override
  String get accFieldInviteCode => 'Codice invito';

  @override
  String get accFieldToken => 'Token account';

  @override
  String get accFieldMasterPass => 'Master password';

  @override
  String get accScanLogin => 'Accedi con QR';

  @override
  String get accPairGenerate => 'Accesso Web (codice abbinamento)';

  @override
  String get accPairLoginWeb => 'Accesso con codice';

  @override
  String get accPairCodeLogin => 'Accedi';

  @override
  String get accPairCodeLabel => 'Codice di abbinamento';

  @override
  String get accPairCodeHint =>
      'Genera un codice a 8 cifre su un telefono con accesso. Valido 10 minuti, monouso.';

  @override
  String get accPairLoginBody =>
      'Inserisci il codice dal telefono e la master passphrase. Il codice scambia solo un token; i dati richiedono la passphrase. I dati locali del vecchio account verranno cancellati (server intatto), poi l\'account viene ripristinato.';

  @override
  String get accPairCodeTitle => 'Codice abbinamento Web';

  @override
  String accPairCodeExpires(Object time) {
    return 'Valido fino a $time';
  }

  @override
  String get accPairCodeCopy => 'Copia';

  @override
  String get accPairCodeCopied => 'Codice copiato';

  @override
  String get accPairCodeRefresh => 'Rigenera codice';

  @override
  String get accPairCodeInvalid => 'Codice non valido; rigenera';

  @override
  String get accPairCodeExpired => 'Codice scaduto; rigenera e riprova';

  @override
  String get accPairLocked => 'Troppi tentativi. Riprova tra 15 minuti.';

  @override
  String get accNeedFields =>
      'Compila tutti i campi (passphrase ≥ 8 caratteri)';

  @override
  String get accLoginTitle => 'Accedi';

  @override
  String get accLoginNeedFields => 'Compila tutti i campi';

  @override
  String get accLoginBody => 'Inserisci la master password (credenziali da QR)';

  @override
  String accResendIn(Object s) {
    return 'Reinvio tra ${s}s';
  }

  @override
  String accCodeSent(Object delivery) {
    return 'Codice inviato ($delivery)';
  }

  @override
  String get accSwitch => 'Cambia account';

  @override
  String get devicesPairCodeExpires => 'Valido fino alle';

  @override
  String get accAddDevice => 'Aggiungi dispositivo';

  @override
  String get devicesTitle => 'I miei dispositivi';

  @override
  String get devicesEmpty =>
      'Nessun dispositivo abbinato (accesso via codice mai eseguito, o server datato)';

  @override
  String devicesLoadFail(Object e) {
    return 'Caricamento non riuscito: $e';
  }

  @override
  String get devicesUnsupported =>
      'Versione server troppo vecchia; gestione dispositivi non supportata';

  @override
  String get deviceCurrent => 'Corrente';

  @override
  String deviceLastUsed(Object t) {
    return 'Ultima attività: $t';
  }

  @override
  String get deviceRevoke => 'Revoca';

  @override
  String get deviceRevokeTitle => 'Revoca sessione dispositivo';

  @override
  String get deviceRevokeBody =>
      'Dopo la revoca la sync si ferma subito; alla prossima connessione i dati locali (foto e chiavi incluse) verranno cancellati automaticamente e per sempre. Il dispositivo deve andare online perché la cancellazione avvenga.';

  @override
  String get deviceRevokeCurrentBody =>
      'Questo è il dispositivo CORRENTE! Dopo la revoca la sync si ferma e TUTTI i dati locali (foto e chiavi incluse) verranno cancellati alla prossima connessione, in modo irreversibile. Assicurati che non ci sia nulla di necessario in locale.';

  @override
  String get deviceRevoked => 'Dispositivo revocato';

  @override
  String get deviceRevokeCurrentDone =>
      'Dispositivo revocato — i dati locali verranno cancellati al prossimo collegamento; riabbinala per continuare a usarlo';

  @override
  String get syncLocked =>
      'Bloccato — inserisci la master passphrase per sbloccare e sincronizzare';

  @override
  String get syncSessionRevoked =>
      'Sessione del dispositivo revocata da remoto — dati locali cancellati; riabbina o accedi';

  @override
  String get accRecoverTitle => 'Recupera token di sincronizzazione';

  @override
  String get accRecoverBody =>
      'Ricevi un codice di abbinamento via email; inseriscilo con la master passphrase (il vecchio token viene invalidato; i dati restano protetti dalla passphrase, nessun impatto)';

  @override
  String get accRecoverSendCode => 'Invia codice';

  @override
  String get accRecoverCodeHint =>
      'Inserisci il codice a 6 cifre dalla tua email';

  @override
  String get accRecoverCodeSent =>
      'Codice inviato (se quell\'email ha un account)';

  @override
  String get accRecoverSubmit => 'Verifica e riemetti';

  @override
  String get accRecoverDone =>
      'Nuovo token emesso — inserisci la master passphrase nel passo successivo';

  @override
  String get accEmailLoginWrongPass => 'Password errata, riprova';

  @override
  String get accEmailLoginTitle => 'Accedi via email';

  @override
  String get accEmailLoginSend => 'Invia codice di abbinamento';

  @override
  String get accEmailLoginBody =>
      'Inserisci l\'email associata; verrà inviato un codice di abbinamento (valido 10 minuti)';

  @override
  String get accEmailLoginCodeSent =>
      'Codice inviato via email; controlla la casella';

  @override
  String get accEmailLoginCodeHint => 'Codice dall\'email (valido 10 minuti)';

  @override
  String get accEmailLoginStep2Body =>
      'Inserisci il codice dall\'email e la master password';

  @override
  String get accLoginDone => 'Accesso effettuato';

  @override
  String get accRecoverEntry => 'Recupera token';

  @override
  String get accSwitchBody =>
      'I dati locali dell\'account attuale verranno cancellati (server intatto); poi si configura il nuovo account, se ne ripristina la chiave con la master passphrase e i dati vengono recuperati via sync.';

  @override
  String get accSwitchTokenHint =>
      'Token dell\'account: mostrato una volta alla registrazione, copiabile da «Impostazioni codice di abbinamento» sul vecchio dispositivo, o importato col suo QR di migrazione';

  @override
  String get accSwitchPassHint => 'Master passphrase di quell\'account';

  @override
  String get accSwitchDone => 'Account cambiato e cifratura ripristinata';

  @override
  String get accDelete => 'Elimina account';

  @override
  String get accDeletePassHint =>
      'Inserisci la master passphrase attuale per verificare';

  @override
  String get accDeleteWrongPass => 'Master passphrase errata';

  @override
  String get accDeleteWarning =>
      'ATTENZIONE: ① TUTTI i dati dell\'account sul server (sync/foto/backup/gruppi) verranno eliminati per sempre; ② i diritti acquistati (piano, durata) sono azzerati, irrecuperabili; ③ anche dati e configurazione locali vengono cancellati. Eliminare?';

  @override
  String get accDeleteNoConfig =>
      'Nessun account configurato su questo dispositivo';

  @override
  String get accDeleteDone =>
      'Account eliminato; dispositivo ripristinato allo stato iniziale';

  @override
  String get accLock => 'Blocca';

  @override
  String get accSignOutDone =>
      'Sei uscito: i dati locali del dispositivo sono stati cancellati';

  @override
  String get wipeLocalConfirmNew =>
      'Cancella TUTTI i dati e le configurazioni locali, ripristinando lo stato di nuova installazione. I dati sul server restano intatti. Continuare?';

  @override
  String get gateSwitchRecover =>
      'Recupera col token dell\'account (cambia account)';

  @override
  String get gateSwitchRecoverHint =>
      'Hai token e master password? Ripristina il dispositivo direttamente dal server — nessun reset necessario.';

  @override
  String get gateNoRecoveryHint =>
      'Nessuna chiave recuperabile su questo dispositivo (busta locale e configurazione server entrambe mancanti); la passphrase non può sbloccare.';

  @override
  String get gateResetTitle => 'Reset dispositivo';

  @override
  String get gateResetBody =>
      'Cancella tutti i dati e le configurazioni locali fino allo stato di nuova installazione (server intatto). È l\'unica via d\'uscita. Resettare?';

  @override
  String get subCloudBackup => 'Backup nel cloud';

  @override
  String get accBadToken =>
      'Token non valido o server irraggiungibile; controlla URL del server e token';

  @override
  String get accAdminTokenRejected =>
      'Questo è il token amministrativo (SYNC_TOKEN) e non può accedere come account — usa un token utente (da console/registrazione)';

  @override
  String get quickCaptureTxn => 'Registra';

  @override
  String get quickCaptureItem => 'Oggetto';

  @override
  String get quickCaptureVault => 'Voce cassaforte';

  @override
  String get placeFavAdd => 'Aggiungi luogo';

  @override
  String get clNew => 'Nuova lista';

  @override
  String get shareTreeOwnerScoped => 'Condiviso dal proprietario';

  @override
  String get quickCaptureSchedule => 'Agenda';

  @override
  String get quickCaptureHealthVisit => 'Visita';

  @override
  String get quickCaptureHealthMetric => 'Parametro';

  @override
  String get quickCaptureHealthMed => 'Farmaco';

  @override
  String get quickCaptureHealthExam => 'Esame';

  @override
  String get segBasic => 'Base';

  @override
  String get segDetail => 'Dettagli';

  @override
  String get segExtra => 'Extra';

  @override
  String get segLink => 'Collegamenti e promemoria';

  @override
  String get emptyTasksHint => 'Questa scheda scomparirà dopo il primo record';

  @override
  String get importBillTask => 'Importa fatture';

  @override
  String get accStatusTitle => 'Stato account';

  @override
  String get accAccountManage => 'Gestione account';

  @override
  String get errAccNameEmpty => 'Il nome del conto è obbligatorio';

  @override
  String get errAccKindUnknown => 'Tipo di conto sconosciuto';

  @override
  String get errAccCurrencyUnknown => 'Valuta sconosciuta (set comune)';

  @override
  String get errAccNotFound => 'Conto non trovato o eliminato';

  @override
  String get errAccTransferSame => 'I conti del trasferimento devono differire';

  @override
  String get errAccAmountPositive => 'L\'importo deve essere positivo';

  @override
  String get errAccToAmountPositive =>
      'L\'importo ricevuto deve essere positivo';

  @override
  String get errTxnKindInvalid => 'Il tipo deve essere expense|income';

  @override
  String get errTxnAmountPositiveInt =>
      'L\'importo deve essere un intero positivo (centesimi)';

  @override
  String get errTxnRefMissing => 'Libro/categoria obbligatori';

  @override
  String get errBookNameEmpty => 'Il nome del libro è obbligatorio';

  @override
  String get errCatNameEmpty => 'Il nome della categoria è obbligatorio';

  @override
  String get errCatKindInvalid =>
      'Il tipo della categoria deve essere expense|income';

  @override
  String get errShareConflictAncestor =>
      'Coperto da un ambito superiore (dominio/categoria) — rimuovi prima quello superiore';

  @override
  String get errHibpKeyInvalid =>
      'API key HIBP non valida (verifica abbonamento e key)';

  @override
  String get errHibpRateLimited =>
      'HIBP ha limitato le richieste — riprova più tardi';

  @override
  String errHibpQueryFailed(Object status) {
    return 'Ricerca fughe non riuscita (HTTP $status)';
  }

  @override
  String errHibpPasswordCheckFailed(Object status) {
    return 'Verifica password non riuscita (HTTP $status)';
  }

  @override
  String get errHibpEmailInvalid => 'Formato email non valido';

  @override
  String errKitContactsRange(Object max) {
    return 'I contatti devono essere tra 1 e $max';
  }

  @override
  String get errKitSlotDuplicate =>
      'Slot dei contatti duplicati — correggi e riprova';

  @override
  String get errKitConfigUnavailable =>
      'Configurazione locale non disponibile (chiave bloccata o non configurata)';

  @override
  String get errFcDirectionUnknown => 'La direzione deve essere expense|income';

  @override
  String get errFcAmountPositive =>
      'L\'importo deve essere un intero positivo (centesimi)';

  @override
  String get errFcDateFormat => 'La data deve essere yyyy-MM-dd';

  @override
  String get errFcRepeatUnknown => 'Ripetizione sconosciuta';

  @override
  String get errFcUntilFormat => 'Repeat-until deve essere yyyy-MM-dd';

  @override
  String get errFcUntilBeforeDate => 'Repeat-until non può precedere la data';

  @override
  String get errFcCertaintyUnknown => 'Livello di certezza sconosciuto';

  @override
  String get trashDomainForecast => 'Previsioni';

  @override
  String get ledgerSegBudget => 'Previsioni';

  @override
  String get quickCaptureForecast => 'Previsione';

  @override
  String get fcHint =>
      'Le previsioni sono stime e possono differire dai risultati reali; non vengono mai registrate automaticamente.';

  @override
  String get fcPeriodTitle => 'Atteso nel periodo';

  @override
  String get fcExpectedNet => 'Risultato atteso';

  @override
  String get fcProjectionTitle => 'Proiezione saldo';

  @override
  String get fcScenarioConservative => 'Conservativo';

  @override
  String get fcScenarioNeutral => 'Neutrale';

  @override
  String get fcScenarioOptimistic => 'Ottimistico';

  @override
  String fcLowestAt(Object date, Object amount) {
    return 'Minimo $date · $amount';
  }

  @override
  String fcShortfall(Object date, Object amount) {
    return 'Deficit previsto di $amount il $date — le uscite fisse potrebbero superare il saldo, organizzati prima';
  }

  @override
  String fcHorizonDays(Object n) {
    return 'Prossimi $n giorni';
  }

  @override
  String get fcGroupExpired => 'Scaduti';

  @override
  String fcGroupSoonDays(Object n) {
    return 'entro $n giorni';
  }

  @override
  String get fcGroupPeriod => 'Questo periodo';

  @override
  String get fcGroupLater => 'Più tardi';

  @override
  String get fcCertaintyCommitted => 'Fisso';

  @override
  String get fcCertaintyLikely => 'Probabile';

  @override
  String get fcCertaintyPossible => 'Possibile';

  @override
  String get fcRepeatNone => 'Una volta';

  @override
  String get fcRepeatWeekly => 'Settimanale';

  @override
  String get fcRepeatMonthly => 'Mensile';

  @override
  String get fcRepeatQuarterly => 'Trimestrale';

  @override
  String get fcRepeatYearly => 'Annuale';

  @override
  String get fcFormNew => 'Nuova previsione';

  @override
  String get fcFormEdit => 'Modifica previsione';

  @override
  String get fcFieldAmount => 'Importo (yuan)';

  @override
  String get fcFieldCategory => 'Categoria';

  @override
  String get fcCategoryUnset => 'Senza categoria';

  @override
  String get fcFieldExpectedDate => 'Data prevista';

  @override
  String get fcFieldRepeat => 'Ripeti';

  @override
  String get fcFieldRepeatUntil => 'Ripeti fino al';

  @override
  String get fcRepeatUntilUnset => 'Senza fine';

  @override
  String get fcFieldCertainty => 'Certezza';

  @override
  String get fcFieldAccount => 'Conto';

  @override
  String get fcAccountUnset => 'Non specificato';

  @override
  String get fcFieldNote => 'Nota';

  @override
  String get fcAmountInvalid => 'L\'importo deve essere positivo';

  @override
  String get fcFixedHint =>
      'Le spese fisse sono di solito mensili — la ripetizione mensile è la più adatta';

  @override
  String get fcDeleteTitle => 'Elimina previsione';

  @override
  String get fcDeleteConfirm =>
      'Finirà nel cestino, ripristinabile quando vuoi.';

  @override
  String get fcDetailTitle => 'Dettaglio previsione';

  @override
  String get fcNextOccurrence => 'Prossima occorrenza';

  @override
  String get fcRecordNow => 'Registra ora';

  @override
  String get fcRecordHint =>
      'Precompila il modulo della transazione — nulla viene registrato finché non confermi.';

  @override
  String get fcEmpty =>
      'Nessuna previsione. Tocca + per aggiungere affitto, stipendio, bonus e altro.';

  @override
  String get fcPurge => 'Pulisci scaduti';

  @override
  String fcPurgeDone(Object n) {
    return '$n puliti';
  }

  @override
  String get fcPurgeNone => 'Niente di scaduto';

  @override
  String get fcExpiredTag => 'Scaduto (non registrato)';

  @override
  String get errVisitDateFormat => 'Data visita: yyyy-MM-dd';

  @override
  String get errVisitFollowupDateFormat => 'Data controllo: yyyy-MM-dd';

  @override
  String get errMetricDateFormat => 'Data misura: yyyy-MM-dd';

  @override
  String get errMetricTypeEmpty => 'Il tipo di parametro è obbligatorio';

  @override
  String get errMetricValueEmpty => 'Il valore è obbligatorio';

  @override
  String errMedTimesCount(Object max) {
    return 'Gli orari devono essere 1~$max';
  }

  @override
  String get errMedTimeFormat => 'L\'orario deve essere HH:mm';

  @override
  String get errMedStartDateFormat => 'Data inizio: yyyy-MM-dd';

  @override
  String get errMedEndDateFormat => 'Data fine: yyyy-MM-dd';

  @override
  String get errMedEndBeforeStart =>
      'La data di fine non può precedere l\'inizio';

  @override
  String get errExamDateFormat => 'Data esame: yyyy-MM-dd';

  @override
  String get errExamKindEmpty => 'Il tipo di esame è obbligatorio';

  @override
  String get errItemKindEmpty => 'Il tipo è obbligatorio';

  @override
  String get errItemRefEmpty => 'L\'oggetto è obbligatorio';

  @override
  String get errItemNameEmpty => 'Il nome dell\'oggetto è obbligatorio';

  @override
  String get errItemCategoryEmpty => 'La categoria è obbligatoria';

  @override
  String get errItemQuantityMin => 'La quantità deve essere ≥ 1';

  @override
  String get errItemReturnDaysMin => 'I giorni di prova devono essere ≥ 1';

  @override
  String get errItemStatusEmpty => 'Lo stato è obbligatorio';

  @override
  String get errItemNotFound => 'Oggetto non trovato o eliminato';

  @override
  String get errEventTypeEmpty => 'Il tipo di evento è obbligatorio';

  @override
  String get errEventDateFormat => 'Data: yyyy-MM-dd';

  @override
  String get errEventReturnDateFormat => 'Data di restituzione: yyyy-MM-dd';

  @override
  String get errIcatNameEmpty => 'Il nome della categoria è obbligatorio';

  @override
  String get errIcatKindEmpty => 'Il tipo è obbligatorio';

  @override
  String get errSchTitleEmpty => 'Il titolo è obbligatorio';

  @override
  String get errSchDateFormat => 'Data: yyyy-MM-dd';

  @override
  String get errSchTimeFormat => 'Ora: HH:mm';

  @override
  String get errSchKindUnknown => 'Tipo sconosciuto';

  @override
  String get errSchRepeatUnknown => 'Ripetizione sconosciuta';

  @override
  String get errVltSiteEmpty => 'Il nome è obbligatorio';

  @override
  String get errVltUserEmpty => 'L\'account è obbligatorio';

  @override
  String get errVltSecretEmpty => 'Il segreto/numero è obbligatorio';

  @override
  String get errVltTypeUnknown => 'Tipo di voce sconosciuto';

  @override
  String get errVltTotpBase32 => 'Il segreto TOTP deve essere Base32';

  @override
  String get errMkPassSet =>
      'Master passphrase già impostata (usa Cambia passphrase)';

  @override
  String get errMkPassUnset => 'Master passphrase non ancora impostata';

  @override
  String get errMkUnavailable =>
      'Cifratura non pronta — ripristina con la master passphrase';

  @override
  String get errGkInviteBad => 'Codice invito errato o busta danneggiata';

  @override
  String get errGkEnvelopeBad =>
      'Apertura della busta di gruppo non riuscita (chiave errata o non destinatario)';

  @override
  String get errGkContentBad => 'Contenuto della busta di gruppo non valido';

  @override
  String get errCbKeyUnavailable =>
      'Cifratura non pronta (prima ripristina con la passphrase)';

  @override
  String get errCbFormatBad =>
      'Formato del contenuto del backup non corrisponde';

  @override
  String get errNetUnreachable =>
      'Impossibile raggiungere il server. Controlla la connessione di rete e l\'indirizzo del server. Se l\'errore persiste subito dopo l\'installazione, consentisci l\'accesso alla rete nelle impostazioni di sistema (Dati wireless / Rete locale) e riprova.';

  @override
  String get errMedNameEmpty => 'Il nome del farmaco è obbligatorio';

  @override
  String get errMemberNameEmpty => 'Il nome del membro non può essere vuoto';

  @override
  String get errGkPhotoFekFail =>
      'Scarto della chiave foto non riuscito (chiave errata) — ripristina le chiavi prima di condividere';

  @override
  String get errSyncNotConfigured => 'Configura prima indirizzo server e token';

  @override
  String get errE2eeAlreadyEnabled =>
      'E2EE è già attivo sul server — tocca «Sblocca con frase principale» e inserisci quella originale. Riattivarlo genererebbe una nuova chiave e renderebbe i vecchi dati illeggibili';

  @override
  String get errE2eeLocalDataNoEnvelope =>
      'Questo dispositivo contiene dati cifrati con una vecchia chiave, ma il server non ha la busta corrispondente. Riattivare li renderebbe definitivamente illeggibili. Riconnettiti al server originale (cambia account e inserisci la frase originale) oppure scegli «Cancella dati locali»';

  @override
  String get errE2eeOtherDeviceEnabled =>
      'Un altro dispositivo ha attivato E2EE per primo. Tocca «Sblocca con frase principale» e usa quella originale — riattivare renderebbe i vecchi dati illeggibili';

  @override
  String get errE2eeEnvelopeMissing =>
      'Nessuna busta chiave sul server (attivala prima sul dispositivo originale)';

  @override
  String get errE2eeEnvelopeIncomplete =>
      'La busta del server è incompleta (manca wrapped_dek)';

  @override
  String get errE2eeRecoveryUnsupported =>
      'La versione del server non supporta i codici di ripristino — aggiorna prima il server';

  @override
  String get errE2eeRecoveryEnvelopeMissing =>
      'Nessuna busta di codice di ripristino sul server (generane prima uno sul dispositivo originale)';

  @override
  String get errE2eeRecoveryEnvelopeIncomplete =>
      'La busta di ripristino del server è incompleta (manca wrapped_dek)';

  @override
  String get errE2eeNoLocalRecoveryEnvelope =>
      'Nessuna busta di ripristino su questo dispositivo';

  @override
  String get errE2eeKeyMismatchServer =>
      'La chiave locale non corrisponde alla busta del server e la frase non riesce a decifrarla. La vecchia chiave locale è disattivata; sblocca con la frase principale attuale del server o usa un codice di ripristino';

  @override
  String get errE2eePassWrong =>
      'Frase errata (è stata provata anche la busta del server). Se l\\u2019hai cambiata di recente su un altro dispositivo, inserisci l\\u2019ultima; altrimenti controlla la rete e riprova';

  @override
  String get errE2eeLockedHint =>
      'Bloccato — inserisci la frase principale per sbloccare e sincronizzare automaticamente';

  @override
  String get errE2eeDecryptMismatch =>
      'Decifratura non riuscita: la chiave locale non corrisponde al testo cifrato del server — su nuovo dispositivo o dopo reinstallazione, usa «Sblocca con frase principale»';

  @override
  String get errGroupKeyEnvelopeMissing =>
      'Manca la busta chiave del gruppo su questo dispositivo — rientra con un codice invito';

  @override
  String errGroupMemberKeysMissing(String count) {
    return 'Chiavi pubbliche di identità dei membri mancanti ($count) — rotazione annullata';
  }

  @override
  String get errGroupMemberKeysUnavailable =>
      'Impossibile recuperare le chiavi pubbliche dei membri — rotazione non disponibile';

  @override
  String get errGroupInviteEnvelopeMissing =>
      'All\\u2019invito manca la busta chiave';

  @override
  String get errGroupKeyNotReady =>
      'Sei entrato nel gruppo, ma la chiave di gruppo non è ancora pronta';

  @override
  String get errGroupKeyUnavailable =>
      'Chiave di gruppo non disponibile — rientra nel gruppo';

  @override
  String get errSubCategoryCreateFailed =>
      'Creazione della categoria non riuscita';

  @override
  String get errGkInviteNoEnvelope =>
      'L\'invito è senza busta chiave — chiedi al proprietario un nuovo codice';

  @override
  String get errGkJoinKeysPending =>
      'Sei nel gruppo ma la chiave non è pronta — riprova la sync o chiedi al proprietario di ruotare e reinvitare';

  @override
  String get errGkRotateMembersMissing =>
      'Alcuni membri non hanno la chiave pubblica; rotazione interrotta — chiedi loro di completare prima l\'impostazione';

  @override
  String get forgetTitle => 'Note effimere';

  @override
  String get forgetLocalOnly => 'Solo questo dispositivo';

  @override
  String get forgetHint => 'Scrivi una riga — brucerà alla scadenza…';

  @override
  String get forgetAdd => 'Annota (scadenza standard)';

  @override
  String get forgetOptions => 'Opzioni nota';

  @override
  String get forgetDirectionLabel => 'Direzione';

  @override
  String get forgetDirNone => 'Nessuna';

  @override
  String get forgetDirOut => 'Prestato';

  @override
  String get forgetDirIn => 'Ricevuto';

  @override
  String get forgetAmountLabel => 'Importo (facoltativo)';

  @override
  String get forgetAmountInvalid => 'Formato importo non valido';

  @override
  String get forgetNeedContent => 'Scrivi qualcosa prima';

  @override
  String get forgetSave => 'Salva';

  @override
  String get forgetTtlLabel => 'Conserva per';

  @override
  String forgetTtlDays(Object days) {
    return '$days g';
  }

  @override
  String get forgetTtlCustom => 'Personalizzato';

  @override
  String forgetTtlCustomLabel(Object max) {
    return 'Giorni (1-$max)';
  }

  @override
  String forgetTtlInvalid(Object max) {
    return 'I giorni devono essere tra 1 e $max';
  }

  @override
  String get forgetSaveOptions => 'Opzioni di salvataggio';

  @override
  String get forgetEmpty =>
      'Niente in sospeso — scrivi una riga; brucerà alla scadenza';

  @override
  String get forgetBurnToday => 'Brucia oggi';

  @override
  String get forgetBurnTomorrow => 'Brucia domani';

  @override
  String forgetBurnInDays(Object days) {
    return '$days g rimasti';
  }

  @override
  String get forgetBurnNow => 'In combustione';

  @override
  String get forgetSettleTooltip => 'Estingui (brucia ora)';

  @override
  String get forgetBurned => 'Bruciata';

  @override
  String forgetAdded(Object days) {
    return 'Annotata — brucerà tra $days g';
  }

  @override
  String get vltTypePasskey => 'Passkey';

  @override
  String get vltSitePasskey => 'Sito o servizio';

  @override
  String get vltFieldRecovery => 'Codici di recupero (facoltativi)';

  @override
  String get vltAuthenticator => 'Chiave conservata in';

  @override
  String get vltAuthIcloud => 'Portachiavi iCloud';

  @override
  String get vltAuthBrowser => 'Browser o telefono';

  @override
  String get vltAuthHardware => 'Chiave hardware';

  @override
  String get vltAuthManager => 'Gestore di password';

  @override
  String get vltAuthOther => 'Altro';

  @override
  String get accE2eeIgnoreBtn => 'Ignora le righe legacy (non mostrare più)';

  @override
  String get placeKindName => 'Luogo';

  @override
  String get placeAddAction => 'Aggiungi luogo';

  @override
  String get placeEmpty =>
      'Nessun luogo preferito — ristoranti, angoli segreti, posti frequenti: salvali';

  @override
  String get placeGroupUngrouped => 'Senza gruppo';

  @override
  String get placeFormAdd => 'Aggiungi luogo';

  @override
  String get placeFormEdit => 'Modifica luogo';

  @override
  String get placeFieldName => 'Nome del luogo';

  @override
  String get placeFieldNote => 'Nota (facoltativa)';

  @override
  String get placeFieldGroup => 'Gruppo (facoltativo)';

  @override
  String get placeAdded => 'Aggiunto ai preferiti';

  @override
  String get placeUpdated => 'Aggiornato';

  @override
  String get placeDeleted => 'Eliminato';

  @override
  String placeDeleteConfirm(Object name) {
    return 'Eliminare il preferito «$name»?';
  }

  @override
  String get placeDeleteImpact =>
      'Elimina solo questo segnalibro, gli altri dati non sono toccati.';

  @override
  String get clPageTitle => 'Liste';

  @override
  String get clCreate => 'Nuova lista';

  @override
  String get clPresetSection => 'Liste predefinite';

  @override
  String get clMySection => 'Le mie liste';

  @override
  String get clMyEmpty =>
      'Nessuna lista tua — preparativi viaggio, checklist progetto… tocca + in basso a destra';

  @override
  String clSubtitle(Object n) {
    return '$n voci';
  }

  @override
  String clSubtitleRich(Object n) {
    return '$n voci · con istruzioni';
  }

  @override
  String get clCreateTitle => 'Nuova lista';

  @override
  String clEditTitle(Object t) {
    return 'Modifica «$t»';
  }

  @override
  String get clFieldTitle => 'Titolo lista';

  @override
  String get clFieldItem => 'Voce';

  @override
  String get clFieldDetail => 'Istruzione (facoltativa — come/cosa)';

  @override
  String get clAddItem => 'Aggiungi voce';

  @override
  String get clEdit => 'Modifica lista';

  @override
  String get clResetChecks => 'Reimposta spunte';

  @override
  String get clResetDone => 'Reimpostato — puoi riverificare';

  @override
  String get clCreated => 'Lista creata';

  @override
  String get clSaved => 'Lista salvata';

  @override
  String get clGone => 'Lista assente (forse eliminata)';

  @override
  String get clErrTitleEmpty => 'Il titolo è obbligatorio';

  @override
  String get clErrNoItems => 'Serve almeno una voce';

  @override
  String get placeFieldAddress => 'Indirizzo (facoltativo)';

  @override
  String get placeFieldAddressHint => 'es. Via Zhongshan 88 (tap per navigare)';

  @override
  String get placeFieldCoord => 'Coordinate (facoltative)';

  @override
  String get placeFieldCoordHint =>
      'Incolla link di condivisione mappa o coordinate, es. 41.9028, 12.4964';

  @override
  String get albumTitle => 'Materiali';

  @override
  String get albumEmpty =>
      'Ancora nulla — tocca + in basso a destra (foto/video/audio/file, cifrati end-to-end)';

  @override
  String get albumAddPhoto => 'Aggiungi ai ricordi';

  @override
  String get albumRecStart => 'Avvia registrazione';

  @override
  String get albumRecRunning => 'Registrazione… tocca «Stop» per salvare';

  @override
  String get albumRecHint =>
      'La registrazione è cifrata nella collezione (visibile solo su questo e i dispositivi sincronizzati)';

  @override
  String get albumFormatsHint =>
      'File: PDF/Word/Excel/PPT/TXT/Markdown/CSV/JSON/ZIP; media: MP3/M4A/WAV/MP4/MOV ecc.; limite 128MB per file, cifratura end-to-end';

  @override
  String get attachSectionTitle => 'Allegati (cifrati end-to-end)';

  @override
  String get attachOcrHint =>
      'Tocca una foto per l’anteprima — riconoscimento testo disponibile nell’anteprima';

  @override
  String get attachAddPhoto => 'Foto';

  @override
  String get attachAddVideo => 'Video';

  @override
  String get attachAddRec => 'Registrazione';

  @override
  String get attachAddFile => 'File';

  @override
  String get attachAdd => 'Aggiungi allegato';

  @override
  String get attachOpen => 'Apri';

  @override
  String attachBadType(Object ext) {
    return 'Tipo .$ext non supportato (PDF/Office/TXT/ZIP ecc.)';
  }

  @override
  String get attachRec => 'Registra';

  @override
  String get attachRecStop => 'Stop';

  @override
  String get attachMicDenied =>
      'Permesso microfono negato (autorizza nelle impostazioni di sistema e riprova)';

  @override
  String get attachVideo => 'Video';

  @override
  String get attachTooLarge =>
      'File oltre i 128MB (scegli un segmento più corto o comprimi)';

  @override
  String get videoSourceTitle => 'Sorgente video';

  @override
  String get videoSourceRecord => 'Registra';

  @override
  String get videoSourceFromGallery => 'Dalla libreria';

  @override
  String get videoSourceFilter => 'File video';

  @override
  String mapOpenIn(Object a) {
    return 'Apri «$a» in mappe';
  }

  @override
  String get mapOpenFailed =>
      'Apertura mappa non riuscita (nessuna app mappe installata?)';

  @override
  String get mapAmap => 'Amap';

  @override
  String get mapBaidu => 'Baidu Maps';

  @override
  String get mapApple => 'Apple Maps';

  @override
  String get mapGoogle => 'Google Maps';

  @override
  String get notifyTapStopBell => 'Tocca la notifica per fermare la suoneria';

  @override
  String get rebootHintTitle => 'Sui promemoria dopo il riavvio';

  @override
  String get rebootHintBody =>
      'Alcuni sistemi (es. Xiaomi/Redmi) limitano l\'avvio automatico: dopo un riavvio i promemoria potrebbero non suonare. Consenti l\'avvio automatico nelle impostazioni per ripristinarli. Anche senza, finché il telefono non si riavvia tutto funziona. La scelta è tua.';

  @override
  String get clCopy => 'Copia lista';

  @override
  String get clCopied => 'Copiata in «Le mie liste» — rinominabile';

  @override
  String get clCopySuffix => '(copia)';

  @override
  String get clExpandAll => 'Espandi tutto';

  @override
  String get clCollapseAll => 'Comprimi tutto';

  @override
  String get clResetPreset => 'Ripristina predefinito';

  @override
  String get clResetPresetConfirm =>
      'Reimposta solo questa lista: titolo e voci tornano ai preset, spunte e modifiche andranno perse.';

  @override
  String get overviewIncomeStructure => 'Strutura entrate';

  @override
  String get overviewExpenseLayers => 'Strati uscite';

  @override
  String get overviewFixedExpense => 'Uscite fisse';

  @override
  String get overviewVariableExpense => 'Uscite variabili';

  @override
  String get overviewFixedTag => 'fisse';

  @override
  String get overviewTrend => 'Tendenza';

  @override
  String get overviewCashFlow => 'Flusso di cassa';

  @override
  String get overviewNetWorth => 'Patrimonio netto';

  @override
  String get accountsAssets => 'Attività';

  @override
  String get accountsLiabilities => 'Passività';

  @override
  String get kindCounterparty => 'Controparte';

  @override
  String get ledgerSegOverview => 'Panoramica';

  @override
  String get ledgerSegDetail => 'Dettagli';

  @override
  String get ledgerSegAccounts => 'Conti';

  @override
  String get filterBooks => 'Libri';

  @override
  String get filterAccounts => 'Conti';

  @override
  String get filterPeriodWeek => 'Settimana';

  @override
  String get filterPeriodMonth => 'Mese';

  @override
  String get filterPeriodQuarter => 'Trimestre';

  @override
  String get filterPeriodYear => 'Anno';

  @override
  String get bookHidden => 'nascosto';

  @override
  String get bookShow => 'Mostra';

  @override
  String get bookHide => 'Nascondi';

  @override
  String get accHidden => 'nascosto';

  @override
  String get accShow => 'Mostra';

  @override
  String get accHide => 'Nascondi';

  @override
  String get bookClosed => 'chiuso';

  @override
  String get prefWeekStart => 'Inizio settimana';

  @override
  String get prefWeekStartMon => 'lunedì';

  @override
  String get prefWeekStartSun => 'domenica';

  @override
  String get admCancel => 'Annulla';

  @override
  String get admCopy => 'Copia';

  @override
  String get admOk => 'OK';

  @override
  String get admUserEmail => 'Email';

  @override
  String get formDiscardChangesHint =>
      'Il modulo non è salvato; chiudendo perderai le modifiche. Scartarle?';

  @override
  String get formDiscardChangesConfirm => 'Scarta modifiche';

  @override
  String get categoryTier1 => 'Categoria';

  @override
  String get hierarchyCardTitle => 'Ripartizione per bisogni';

  @override
  String get categoryTier2 => 'Sottocategoria (facoltativa)';

  @override
  String get categoryTier2None => 'Solo primo livello';

  @override
  String get regConfiguring => 'Configurazione della cifratura end-to-end…';

  @override
  String get accStatusTierExpiry => 'Validità';

  @override
  String get entTierNoExpiry => 'Senza scadenza';

  @override
  String get loginProgress => 'Accesso…';

  @override
  String syncProgressBanner(Object count) {
    return 'Sincronizzazione dati… ($count righe recuperate)';
  }

  @override
  String get helpDataCollectionTitle => 'Elenco dati raccolti';

  @override
  String get helpDataSharingTitle => 'Elenco condivisioni con terzi';

  @override
  String get helpPermissionsTitle => 'Permessi di sistema';

  @override
  String get helpDisclaimerTitle => 'Non responsabilità';

  @override
  String get helpDcCollectGroup => 'Ciò che raccogliamo';

  @override
  String get helpDcNotCollectGroup => 'Ciò che non raccogliamo';

  @override
  String get helpDcLogsGroup => 'Log (conservati 30 giorni)';

  @override
  String get helpDcRowEmail => 'Indirizzo email';

  @override
  String get helpDcRowEmailP => 'Registrazione, accesso, recupero, notifiche';

  @override
  String get helpDcRowUsage => 'Utilizzo (byte/righe)';

  @override
  String get helpDcRowUsageP => 'Gestione quota e visualizzazione';

  @override
  String get helpDcRowActive => 'Ultima attività';

  @override
  String get helpDcRowActiveP => 'Esercizio del servizio, calcolo attese';

  @override
  String get helpDcRowDevice => 'Piattaforma e nome dispositivo';

  @override
  String get helpDcRowDeviceP =>
      'Gestione dispositivi (elenco «I miei dispositivi»)';

  @override
  String get helpDcRowProfile => 'Nickname e avatar';

  @override
  String get helpDcRowProfileP =>
      'Riconoscimento reciproco nella condivisione (conservato cifrato)';

  @override
  String get helpDcRowOcr => 'Feedback sul riconoscimento';

  @override
  String get helpDcRowOcrP =>
      'Solo quando invii attivamente un’e-mail di feedback — i documenti allegati servono solo a migliorare il riconoscimento';

  @override
  String get helpDcNoContent => 'Contenuto dati';

  @override
  String get helpDcNoContentP =>
      'Cifratura end-to-end — tecnicamente illeggibile al server';

  @override
  String get helpDcNoContacts => 'Contatti / posizione / info foto';

  @override
  String get helpDcNoContactsP => 'Non raccolti né caricati';

  @override
  String get helpDcNoTrackers => 'ID pubblicitari / ID dispositivo';

  @override
  String get helpDcNoTrackersP => 'Non raccolti';

  @override
  String get helpDcNoBehavior => 'Comportamento / clickstream';

  @override
  String get helpDcNoBehaviorP =>
      'Non raccolti; nessuna analisi di terze parti';

  @override
  String get helpDcRowLog => 'IP e percorso richiesta';

  @override
  String get helpDcRowLogP =>
      'Solo per sicurezza/diagnosi; eliminati automaticamente dopo 30 giorni';

  @override
  String get helpDcRequired => 'necessario';

  @override
  String get helpDcOptional => 'facoltativo';

  @override
  String get helpDcFooter =>
      'Elenco redatto ex art. 17 PIPL (Cina); dettagli nella Privacy Policy.';

  @override
  String get helpDsIntro =>
      'Salvo i casi elencati, non forniamo i tuoi dati a terze parti.';

  @override
  String get helpDsMail => 'Servizio e-mail (Alibaba Cloud)';

  @override
  String get helpDsMailP =>
      'Invio codici e notifiche; condiviso solo l\'indirizzo del destinatario. Usiamo Alibaba Cloud DirectMail.';

  @override
  String get helpDsPay => 'Fornitori di pagamento (Apple / Google / Paddle)';

  @override
  String get helpDsPayP =>
      'Elaborazione pagamenti; condivise le info ordine (senza contenuti). Il pagamento è processato direttamente dal fornitore; non conserviamo credenziali.';

  @override
  String get helpDsNoSell => 'Non vendiamo a terzi';

  @override
  String get helpDsNoSellP =>
      'Non vendiamo né comercializziamo i tuoi dati personali.';

  @override
  String get helpDsNoAds => 'Non per pubblicità';

  @override
  String get helpDsNoAdsP =>
      'Niente pubblicità, analisi di terze parti o tracciamento comportamentale.';

  @override
  String get helpDsNoTrain => 'Non per addestrare IA';

  @override
  String get helpDsNoTrainP =>
      'Il contenuto è cifrato — tecnicamente inaccessibile a noi, quindi non può entrare in dataset di addestramento.';

  @override
  String get helpPermCamera => 'Fotocamera (scatto)';

  @override
  String get helpPermCameraP =>
      'Per scattare allegati quando richiedi; mai in background.';

  @override
  String get helpPermPhotos => 'Libreria foto (selezione)';

  @override
  String get helpPermPhotosP =>
      'Usato quando aggiungi allegati foto — solo le foto che scegli, mai una scansione completa.';

  @override
  String get helpPermNotif => 'Notifiche (agenda/promemoria farmaci)';

  @override
  String get helpPermNotifP =>
      'Promemoria locali generati sul dispositivo — nessuna comunicazione di rete.';

  @override
  String get helpPermNetwork => 'Rete (sincronizzazione dati)';

  @override
  String get helpPermNetworkP =>
      'Comunica col server cloud di sync — per sincronizzazione e backup cifrati end-to-end.';

  @override
  String get helpPermBiometric => 'Biometria (Face ID / impronta)';

  @override
  String get helpPermBiometricP =>
      'Invoca solo la richiesta biometrica di sistema — l\'app non raccoglie né conserva dati di impronta o volto, riceve solo un esito positivo/negativo; la credenziale di sblocco resta nell\'archivio sicuro di sistema.';

  @override
  String get helpPermFooter =>
      'Questi sono tutti i permessi richiesti dall\'app. Non richiediamo mai: contatti, posizione in background o accesso agli appunti in background.';

  @override
  String get helpDiscHealth => 'Cartella clinica';

  @override
  String get helpDiscHealthP =>
      'Le funzioni salute si limitano a registrare, ricordare e archiviare visite, farmaci ed esiti — nessun consiglio medico, diagnosi o terapia. Consulta un medico abilitato per qualunque problema di salute.';

  @override
  String get helpDiscSecurity => 'Sicurezza dei dati';

  @override
  String get helpDiscSecurityP =>
      'I dati sono protetti da cifratura end-to-end. Custodisci con cura master passphrase e codice di recupero — se perduti, i dati sul server non sono recuperabili. Esporta regolarmente backup in un archivio locale sicuro.';

  @override
  String get helpDiscAvail => 'Disponibilità del servizio';

  @override
  String get helpDiscAvailP =>
      'I dati risiedono di default sul dispositivo; un guasto del cloud non impedisce registrazione e consultazione. La responsabilità per i disservizi è limitata alle somme pagate nei 12 mesi precedenti.';

  @override
  String get helpDiscUser => 'Responsabilità dell\'utente';

  @override
  String get helpDiscUserP =>
      'Sei responsabile dell\'accuratezza dei dati inseriti; non usare l\'app per conservare contenuti illegali.';

  @override
  String get helpDiscScope => 'Ambito di non responsabilità';

  @override
  String get helpDiscScopeP =>
      'Nei limiti consentiti dalla legge, non rispondiamo di danni indiretti o mancati profitti; la perdita di dati dovuta a una passphrase smarrita è una proprietà della cifratura end-to-end e non è indennizzabile.';

  @override
  String get helpDocBackupTitle => 'Backup ed esportazione';

  @override
  String get helpDocBackupBody =>
      'Tutti i dati si esportano quando vuoi in JSON/CSV sul dispositivo. I dati nel cloud sono cifrati end-to-end e illeggibili al server; i file esportati non sono cifrati — conservali in un luogo sicuro.';

  @override
  String get helpDocSubTitle => 'Abbonamento e quota';

  @override
  String get helpDocSubBody =>
      'Tutti i dati restano di default sul dispositivo — l\'app funziona subito; sincronizzazione e backup nel cloud fanno parte dell\'abbonamento con vari livelli di spazio. Controlla piano e utilizzo in Gestisci → Abbonamenti.';

  @override
  String storageRowsCountN(Object n) {
    return '$n record';
  }

  @override
  String get consentGateTitle => 'Benvenuto in Abscondix';

  @override
  String get consentGatePrivacy => 'Punti della Privacy Policy';

  @override
  String get consentGateP1 =>
      'Raccogliamo solo l\'email (per la registrazione) e metadati d\'uso — il contenuto dei tuoi dati è cifrato sul dispositivo e illeggibile al server';

  @override
  String get consentGateP2 =>
      'Niente pubblicità, tracciamento, analisi di terze parti né vendita di dati';

  @override
  String get consentGateP3 =>
      'L\'app include la cartella clinica (dati personali sensibili, consenso separato al primo uso)';

  @override
  String get consentGateWarn => 'Avviso importante';

  @override
  String get consentGateWarnBody =>
      'Master passphrase e codice di recupero di 12 parole esistono solo sui tuoi dispositivi — se perduti, i dati nel cloud non sono recuperabili (proprietà dell\'E2EE). Assicurati di salvare il codice di recupero.';

  @override
  String get consentGatePrivacyLink => 'Privacy Policy completa';

  @override
  String get consentGateTermsLink => 'Termini di servizio';

  @override
  String get consentGateAgree => 'Acconsenti e continua';

  @override
  String get consentGateDisagree => 'Non acconsento';

  @override
  String get consentGateDisagreeTitle => 'Consenso necessario';

  @override
  String get consentGateDisagreeBody =>
      'Abscondix richiede la tua comprensione e accettazione della Privacy Policy e dei Termini. Puoi rivederli quando vuoi nel Centro assistenza.';

  @override
  String get consentGateDisagreeRetry => 'Rivedi';

  @override
  String get consentGateExit => 'Esci dall\'app';

  @override
  String get regConsentLabel =>
      'Ho letto e accetto Termini e Privacy Policy, e comprendo che la cifratura end-to-end implica: passphrase smarrita = dati nel cloud non recuperabili';

  @override
  String get healthConsentBarHint =>
      'I dati salute sono informazioni personali sensibili, cifrati end-to-end solo sui tuoi dispositivi e nel cloud cifrato. Puoi eliminare tutti i record salute quando vuoi.';

  @override
  String get healthConsentBarExpand => 'Vedi l\'avviso completo';

  @override
  String get regConsentRequired =>
      'Spunta la casella di consenso per continuare';

  @override
  String get fbEmailIntro =>
      'Problema o suggerimento? Scrivici. L\'e-mail non dipende dal nostro server e funziona anche durante i guasti.';

  @override
  String get fbOpenMail => 'Apri l\'app e-mail';

  @override
  String get fbCopyAddress => 'Copia indirizzo';

  @override
  String get fbCopied => 'Copiato — incollalo nella tua app e-mail';

  @override
  String get fbEmailNote =>
      'L\'e-mail non transita dai nostri server. Allega gli screenshot direttamente nell\'app e-mail.';

  @override
  String get fbMailSubject => 'Feedback Abscondix';

  @override
  String get diagLogTile => 'Esporta log diagnostici';

  @override
  String get diagLogIntro =>
      'I log diagnostici contengono solo informazioni tecniche (errori, stack trace, nomi dei moduli e timestamp) — nessun dato personale. Conservati localmente per 30 giorni. Allega il file esportato a un’e-mail di feedback per aiutarci a diagnosticare i problemi.';

  @override
  String get diagLogConfirm => 'Esporta';

  @override
  String get diagLogEmpty => 'Nessun log da esportare';

  @override
  String diagLogDone(String where) {
    return 'Log diagnostico esportato: $where';
  }

  @override
  String get diagLogWhereShared =>
      'pannello di condivisione (la posizione scelta salvando in File su iOS)';

  @override
  String get diagLogWhereDownload =>
      'download del browser (cartella Scaricati)';

  @override
  String diagLogFailed(String error) {
    return 'Esportazione non riuscita: $error';
  }

  @override
  String fbMailBody(String version, String platform, String language) {
    return 'Descrivi il problema o il suggerimento:\n\n\n—\nVersione app: $version\nPiattaforma: $platform\nLingua: $language';
  }

  @override
  String entValidityLabel(String value) {
    return 'Validità: $value';
  }

  @override
  String get entValidityPermanent => 'Permanente';

  @override
  String entValidityUntil(String date) {
    return 'Fino al $date';
  }
}
