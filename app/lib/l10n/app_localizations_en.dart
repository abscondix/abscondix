// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Abscondix';

  @override
  String get navLedger => 'Records';

  @override
  String get navItems => 'Items';

  @override
  String get vltEmpty => 'No credentials saved yet';

  @override
  String get vltSharedBadge => 'Shared by family';

  @override
  String get vltSharedReadonly =>
      'Family-shared entries are read-only; copying works. Edits are made by the owner (manage in Family Sharing)';

  @override
  String sharedBadgeN(Object n, Object name) {
    return '$name +$n';
  }

  @override
  String get sharedBadgeOwner => 'by ';

  @override
  String get loadingCategories => 'Loading categories…';

  @override
  String get shareTreeMemberHint =>
      'Items marked \"Shared by owner\" are the group owner\'s shared scope (group-wide); you can tick your own content below to share';

  @override
  String get shareTreeReadOnlyHint =>
      'Read-only member: you can view shared scopes but not change them';

  @override
  String shareScopeBulkOnTitle(Object name) {
    return 'Share “$name”';
  }

  @override
  String get shareScopeBulkOnConfirm =>
      'All existing content and future additions in this scope will be shared with the group. Continue?';

  @override
  String shareScopeBulkOffTitle(Object name) {
    return 'Unshare “$name”';
  }

  @override
  String get shareScopeBulkOffConfirm =>
      'All content in this scope will be removed from the group. Continue?';

  @override
  String get vltAdd => 'Add';

  @override
  String get vltEdit => 'Edit credential';

  @override
  String get vltSite => 'Site (e.g. some shop)';

  @override
  String get vltUsername => 'Username';

  @override
  String get vltPassword => 'Password';

  @override
  String get vltTypePassword => 'Password';

  @override
  String get vltTypeIdCard => 'ID document';

  @override
  String get vltTypeTotp => '2FA';

  @override
  String get vltTypeBankCard => 'Bank card';

  @override
  String get vltTypeSshKey => 'SSH key';

  @override
  String get vltSiteIdCard => 'Document name (e.g. passport)';

  @override
  String get vltSiteTotp => 'Service';

  @override
  String get vltSiteBankCard => 'Bank';

  @override
  String get vltSiteSshKey => 'Purpose/host';

  @override
  String get vltUserHolder => 'Name/holder';

  @override
  String get vltUserSsh => 'Username';

  @override
  String get vltFieldNumber => 'Document number';

  @override
  String get vltFieldTotpSecret => 'TOTP secret (Base32)';

  @override
  String get vltFieldCardNo => 'Card number';

  @override
  String get vltFieldPrivateKey => 'Private key';

  @override
  String get vltValidUntil => 'Valid until';

  @override
  String get vltIssuer => 'Issuer';

  @override
  String get vltCardType => 'Card type (debit/credit)';

  @override
  String get vltUrl => 'URL (optional)';

  @override
  String get vltNote => 'Note (optional)';

  @override
  String get vltGenerate => 'Generate';

  @override
  String get vltCheckOne => 'Check breach';

  @override
  String get vltCheckAll => 'Check all';

  @override
  String get vltCheckNone => 'No password entries to check';

  @override
  String get vltSafe => 'Not found in known breaches';

  @override
  String get vltCopy => 'Copy password';

  @override
  String get vltSaved => 'Saved';

  @override
  String get vltUpdated => 'Updated';

  @override
  String get vltLockedHint => 'Vault locked — enter master passphrase';

  @override
  String get vltPlainWarning =>
      'E2EE off: passwords stored in plaintext on this device. Enable E2EE in Manage.';

  @override
  String vltPwnedCount(Object n) {
    return '$n password(s) found in breaches!';
  }

  @override
  String vltPwned(Object n) {
    return 'Pwned ($n occurrences)';
  }

  @override
  String vltCopied(Object s) {
    return 'Copied — clipboard clears in ${s}s';
  }

  @override
  String get vltTotpWaitSecret => 'Enter a valid secret to show the live code';

  @override
  String get vltTotpCopied => 'Copied';

  @override
  String get vltHealthEntry => 'Vault health check';

  @override
  String vltHealthProgress(Object n, Object m) {
    return 'Checking $n/$m …';
  }

  @override
  String vltCheckNetFail(Object n) {
    return '$n check(s) failed (network)';
  }

  @override
  String get schEmpty => 'No schedules yet';

  @override
  String get schAdd => 'Add';

  @override
  String get schEdit => 'Edit schedule';

  @override
  String get schTitle => 'Title';

  @override
  String get schTitleRequired => 'Title cannot be empty';

  @override
  String get schNote => 'Note (optional)';

  @override
  String get schKind => 'Kind';

  @override
  String get schKindTodo => 'To-do';

  @override
  String get schKindEvent => 'Event';

  @override
  String get schKindAnniversary => 'Anniversary';

  @override
  String get schRepeat => 'Repeat';

  @override
  String get schRepeatLabel => 'Repeats';

  @override
  String get schRepNone => 'Never';

  @override
  String get schRepDaily => 'Daily';

  @override
  String get schRepWeekly => 'Weekly';

  @override
  String get schRepMonthly => 'Monthly';

  @override
  String get schRepYearly => 'Yearly';

  @override
  String get schRemind => 'Remind (in-app)';

  @override
  String get schRemindOff => 'Off';

  @override
  String schRemindAt(Object m) {
    return '$m min before';
  }

  @override
  String get schOverdue => 'Overdue';

  @override
  String get schToday => 'Today';

  @override
  String get schUpcoming => 'Upcoming';

  @override
  String get schDone => 'Done';

  @override
  String get schAllDay => 'All day';

  @override
  String schDatePick(Object d) {
    return 'Date $d';
  }

  @override
  String schCountdown(Object d, Object h, Object m) {
    return 'in ${d}d ${h}h ${m}m';
  }

  @override
  String schCountdownHm(Object h, Object m) {
    return 'in ${h}h ${m}m';
  }

  @override
  String schCountdownM(Object m) {
    return 'in ${m}m';
  }

  @override
  String schRemindTooClose(Object m) {
    return 'Reminder time already passed or too close (lead $m min) — no reminder set';
  }

  @override
  String get schNotifyFail =>
      'Failed to schedule the reminder (check notification/alarm permissions)';

  @override
  String monthShort(Object m) {
    return '$m';
  }

  @override
  String schStartsAt(Object time) {
    return 'starts at $time';
  }

  @override
  String schStartsAtDay(Object date) {
    return 'on $date (all day)';
  }

  @override
  String get navSchedule => 'Schedule';

  @override
  String get navVault => 'Vault';

  @override
  String get privacyFirstAsk =>
      'Take a one-minute privacy self-check? (Manage → Privacy defense)';

  @override
  String get privacyFirstAskGo => 'Do it';

  @override
  String get privacyFirstAskLater => 'Later';

  @override
  String get navManage => 'Manage';

  @override
  String get navHealth => 'Health';

  @override
  String get navDashboard => 'Overview';

  @override
  String get navToday => 'Today';

  @override
  String get cmdPaletteHint => 'Search records… (Ctrl+K)';

  @override
  String get cmdActionsHeader => 'Commands';

  @override
  String get cmdRecordsHeader => 'Records';

  @override
  String get cmdNoResult => 'No match';

  @override
  String get cmdGoPrivacy => 'Data & security';

  @override
  String get cmdGoSovereignty => 'Data sovereignty (export/transfer/trash)';

  @override
  String get cmdGoCategory => 'Category hub';

  @override
  String get paletteJumpGroup => 'Go to';

  @override
  String get paletteDomainSub => 'domain';

  @override
  String get paletteSettingsSub => 'settings';

  @override
  String get insightEnable => 'Insight cards';

  @override
  String get insightEnableDesc =>
      'Local rule engine (data never leaves this device); off by default — when on, hits appear on the overview page';

  @override
  String get insightParamDeficit => 'Deficit streak months';

  @override
  String get insightParamShare => 'Single-category share %';

  @override
  String get insightParamPile => 'Overdue schedule pile';

  @override
  String get insightParamMeds => 'Meds ending in days';

  @override
  String get insightSaved => 'Saved and applied';

  @override
  String get insightParamsTitle => 'Insight params';

  @override
  String insRuleDeficit(Object n, Object cur) {
    return '$cur has been in deficit for $n consecutive months — check your spending mix';
  }

  @override
  String insRuleShare(Object cat, Object share) {
    return '「$cat」takes $share% of this month\'s spending — quite concentrated';
  }

  @override
  String insRuleWarranty(Object n) {
    return '$n item(s) with warranty expiring soon — plan ahead';
  }

  @override
  String insRuleBorrow(Object n) {
    return '$n lent-out item(s) due or overdue for return';
  }

  @override
  String insRulePile(Object n) {
    return '$n schedule(s) overdue — clean up or reschedule';
  }

  @override
  String insRuleMeds(Object n, Object days) {
    return '$n medication plan(s) ending within $days days';
  }

  @override
  String get accountsSectionTitle => 'Ledger accounts';

  @override
  String get sectionBooks => 'Books';

  @override
  String get newBook => 'New Book';

  @override
  String get newBookHint => 'e.g. Reimburse, Travel';

  @override
  String get sectionCategories => 'Categories';

  @override
  String get kindExpense => 'Expense';

  @override
  String get kindIncome => 'Income';

  @override
  String categoryWithKind(Object name, Object kind) {
    return '$name ($kind)';
  }

  @override
  String addSubOf(Object name) {
    return 'Add subcategory of \"$name\"';
  }

  @override
  String newSubUnder(Object name) {
    return 'Add subcategory under \"$name\"';
  }

  @override
  String get newTopCategory => 'New Top-level Category';

  @override
  String get categoryNameHint => 'Category name';

  @override
  String get nameHint => 'Name';

  @override
  String get renameCategory => 'Rename Category';

  @override
  String get rename => 'Rename';

  @override
  String get bookDeleteEntry => 'Delete book';

  @override
  String get bookDeleteConfirm =>
      'Delete this book? Transactions in it are kept (still visible under \"All\"); the book can be restored from trash.';

  @override
  String get disableKeepHistory => 'Disable (history kept)';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'OK';

  @override
  String get done => 'Done';

  @override
  String get next => 'Next';

  @override
  String get retry => 'Retry';

  @override
  String get exportTitle => 'Export data';

  @override
  String get exportEntry => 'Export data';

  @override
  String get exportEntrySub => 'Full JSON backup / ledger CSV, fully offline';

  @override
  String get exportAuditEntry => 'Export audit';

  @override
  String get exportAuditEntrySub => 'Local trail of data leaving this device';

  @override
  String get exportStepRange => '1. Scope';

  @override
  String get exportDomainLedger => 'Ledger';

  @override
  String get exportDomainLedgerSub =>
      'Books, categories, all transactions (incl. transfers/adjustments)';

  @override
  String get exportDomainItems => 'Items';

  @override
  String get exportDomainItemsSub => 'Items, events, item categories';

  @override
  String get exportDomainAccounts => 'Accounts';

  @override
  String get exportDomainSchedule => 'Schedules';

  @override
  String get exportDomainHealth => 'Health';

  @override
  String get exportDomainVault => 'Vault';

  @override
  String get exportDomainVaultSub =>
      'Credentials are sensitive: exported in plaintext, keep the file safe';

  @override
  String get exportDomainChecklists => 'Checklists';

  @override
  String get exportDomainPlaceFavs => 'Favorite places';

  @override
  String get exportDomainNotes => 'Quick notes';

  @override
  String get exportDomainAlbum => 'Album';

  @override
  String get exportPackModeTitle => 'Package contents';

  @override
  String get exportPackModeFull => 'Full package (recommended)';

  @override
  String get exportPackModeFullSub =>
      'Data + photo/attachment files, with an offline-readable report inside the zip';

  @override
  String get exportPackModeDataOnly => 'Data only';

  @override
  String get exportPackModeDataOnlySub =>
      'Rows only, no photo/attachment files (smaller)';

  @override
  String get exportVaultConfirmTitle => 'Export the vault?';

  @override
  String get exportVaultConfirmBody =>
      'Vault credentials in the export are plaintext — anyone with the file can read them. Include them?';

  @override
  String get exportXlsxDomainNote =>
      'Excel supports ledger and items only; other domains will be skipped';

  @override
  String get exportXlsxNoDomain =>
      'Excel supports ledger and items only — select at least one';

  @override
  String get exportTimeRange => 'Time range';

  @override
  String get exportAllTime => 'All time';

  @override
  String get exportCustomRange => 'Custom range';

  @override
  String get exportRangeLedgerOnly =>
      'Time filter applies to ledger transactions only';

  @override
  String get exportRangeRequired => 'Pick a date range first';

  @override
  String get exportFrom => 'From date';

  @override
  String get exportTo => 'To date';

  @override
  String get exportStepFormat => '2. Format';

  @override
  String get exportFormatJson => 'Data package (zip full backup)';

  @override
  String get exportFormatJsonSub =>
      'Data + photo/attachment files and a readable report; fully restorable in Import page';

  @override
  String get exportFormatCsv => 'CSV (ledger portable)';

  @override
  String get exportFormatCsvSub =>
      'Income/expense rows, readable by the bill importer';

  @override
  String get exportCsvLedgerOnly =>
      'CSV exports ledger only (transfers/adjustments exported as no-count rows)';

  @override
  String get exportFormatXlsx => 'Excel full (.xlsx)';

  @override
  String get exportFormatXlsxSub =>
      'One file, multiple sheets: ledger/books/categories/accounts/items — readable & re-importable';

  @override
  String get exportXlsxRangeNote =>
      'Time range applies to the ledger sheet only; other sheets are always full.';

  @override
  String exportRangePrecisionNote(Object tz) {
    return 'Precise to seconds, interpreted in your local timezone ($tz)';
  }

  @override
  String get exportDeleteOne => 'Delete this record';

  @override
  String get backupFileLabel => 'Abscondix backup (json/xlsx)';

  @override
  String get importBackupTab => 'Import Abscondix backup';

  @override
  String get importExternalTab => 'Import external bills';

  @override
  String get importZipTitle => 'Abscondix data package (zip)';

  @override
  String get importZipModeFull => 'Full package';

  @override
  String get importZipModeDataOnly => 'Data only';

  @override
  String importZipDomainsN(int n) {
    return '$n domains';
  }

  @override
  String importZipFilesN(int n) {
    return '$n attachments';
  }

  @override
  String get importZipAllNote =>
      'Restores all domains in the package (merge semantics: insert or update only, never deletes local data).';

  @override
  String get pickBackupFile => 'Pick backup file (.zip / .json / .xlsx)';

  @override
  String get pickBackupHint =>
      'Data package (zip) / JSON / Excel from Manage → Export data. Pick the file first, then choose what to restore.';

  @override
  String get importPickDomains => 'Choose what to import';

  @override
  String get domainLedgerSubJ =>
      'Books, categories, all transactions (incl. transfers/adjustments)';

  @override
  String get domainLedgerSubX =>
      'Books, categories + ledger sheet (transactions go through preview)';

  @override
  String get importApply => 'Start restore';

  @override
  String get importBackupNote =>
      'Merge semantics: same-name rows resolve by newest updated_at; nothing existing is deleted.';

  @override
  String get externalOnlyLedger =>
      'External sources support ledger bills only (use Abscondix backup for items/accounts)';

  @override
  String get xlsxLedgerSheetBad =>
      'Ledger sheet unrecognizable (incomplete header)';

  @override
  String xlsxMergedSummary(Object merged, Object skipped) {
    return 'Items/accounts/books/categories merged: $merged written, $skipped kept as-is';
  }

  @override
  String get fbTitle => 'Report a bug / feedback';

  @override
  String get helpDocs => 'User guide';

  @override
  String get apkDlTitle => 'Download APK';

  @override
  String get apkDlQrHint => 'Scan with another device to download';

  @override
  String get helpCheckUpdate => 'Update / download APK';

  @override
  String get helpFeedback => 'Report a bug / feedback';

  @override
  String get helpAbout => 'About';

  @override
  String get helpPrivacy => 'Privacy policy';

  @override
  String get termsTitle => 'Terms of Service';

  @override
  String get termsSec1Title => '1. Nature of the service';

  @override
  String get termsSec1Body =>
      'Abscondix provides personal and family record-keeping tools for ledger, inventory, health and more. Your data stays on your device by default; when you actively enable sync, data is uploaded to your connected server in end-to-end encrypted form, which the server cannot decrypt.';

  @override
  String get termsSec2Title => '2. Account and security';

  @override
  String get termsSec2Body =>
      'Accounts are registered with an email address. The master passphrase is the sole key to your data: it never leaves your device and cannot be recovered by us. If you lose it without a usable recovery code, your encrypted data cannot be recovered — this is by design of end-to-end encryption. Keep your passphrase and recovery codes safe.';

  @override
  String get termsSec3Title => '3. Your conduct';

  @override
  String get termsSec3Body =>
      'You agree to use the service lawfully and not to store or distribute unlawful information with it. You are responsible for the content you store and its legality; the app is a record-keeping tool.';

  @override
  String get termsSec4Title => '4. Intellectual property';

  @override
  String get termsSec4Body =>
      'The software and related intellectual property belong to the developer. Open-source parts of the app follow their respective licenses. Content you store belongs to you; we claim no rights over it.';

  @override
  String get termsSec5Title => '5. Data and backup';

  @override
  String get termsSec5Body =>
      'Your data belongs to you and can be exported from the app at any time. Regular backups are recommended. To the extent permitted by law, we are not liable for data loss caused by device loss, system failure, or a lost passphrase.';

  @override
  String get termsSec6Title => '6. Disclaimer';

  @override
  String get termsSec6Body =>
      'The service is provided \"as is\". Health-domain records and reminders are for information organization only and do not constitute medical advice or diagnosis — consult qualified physicians for health decisions. To the maximum extent permitted by law, we are not liable for indirect damages.';

  @override
  String get termsSec7Title => '7. Service changes and termination';

  @override
  String get termsSec7Body =>
      'The service may change or terminate as it evolves. If the hosted service is discontinued, we will notify you in advance and provide an export path; you may also migrate to a server you run yourself at any time.';

  @override
  String get termsSec8Title => '8. Governing law and contact';

  @override
  String get termsSec8Body =>
      'These terms are governed by the laws of your applicable jurisdiction. For questions about the terms or the service, contact support@abscondix.com.';

  @override
  String get helpLicenses => 'Open-source licenses';

  @override
  String get helpChecking => 'Checking for updates…';

  @override
  String get iosUpdateHint =>
      'In-app updates aren\'t available on iOS yet. During development, reinstall from your Mac. Once published on the App Store, updates will arrive through the store.';

  @override
  String get iosUpdateGoStore => 'Open in App Store';

  @override
  String get updStart => 'Start download';

  @override
  String get updBrowserDownload => 'Download in browser';

  @override
  String get updLater => 'Later';

  @override
  String get updCancelDl => 'Cancel';

  @override
  String get updDownloading => 'Downloading';

  @override
  String get updVerifying => 'Verifying… (SHA256)';

  @override
  String get updReady => 'Download complete & verified, ready to install';

  @override
  String get updInstall => 'Install';

  @override
  String get updNeedGrant =>
      'Allow installs from this app first (system settings, one time only), then come back and tap Install';

  @override
  String get updGoSettings => 'Open settings';

  @override
  String get updVerifyFail =>
      'Package checksum failed (SHA256 mismatch); file deleted, try again later';

  @override
  String get updNoSha =>
      'Server did not provide a package checksum (SHA256); install refused';

  @override
  String updDownloadFail(Object reason) {
    return 'Download failed: $reason';
  }

  @override
  String get updWebHint =>
      'Opened your browser to download; install it manually afterwards';

  @override
  String helpUpdateAvailable(Object version) {
    return 'New version $version available';
  }

  @override
  String helpUpdateUpToDate(Object version) {
    return 'You\'re up to date ($version)';
  }

  @override
  String get helpUpdateNotes => 'Release notes';

  @override
  String get helpUpdateNoInfo =>
      'Can\'t check for updates right now, please try later';

  @override
  String get helpUpdateNoServer =>
      'Server not configured yet (Manage → Account first)';

  @override
  String helpUpdateFetchFail(Object base) {
    return 'Could not fetch version info from $base, try again later';
  }

  @override
  String helpCurrentVersion(Object version) {
    return 'Current version: $version';
  }

  @override
  String helpLatestVersion(Object version) {
    return 'Latest version: $version (installer)';
  }

  @override
  String helpApkVersion(Object version) {
    return 'Installer version: $version';
  }

  @override
  String get helpLocalNewer =>
      'Current version is newer than the installer (local or beta build — no download needed)';

  @override
  String get aboutTitle => 'About';

  @override
  String get aboutAppName => 'Abscondix';

  @override
  String get aboutVersion => 'Version';

  @override
  String get aboutBuild => 'Build';

  @override
  String get aboutServer => 'Server';

  @override
  String get aboutE2ee => 'End-to-end encryption';

  @override
  String get aboutE2eeOn => 'Enabled';

  @override
  String get aboutE2eeOff => 'Not enabled';

  @override
  String get helpDocIntroTitle => 'Getting started';

  @override
  String get helpDocIntroBody =>
      'Ready to use out of the box; data lives only on this device by default. Tabs: Ledger / Items / Health / Schedule / Manage. The bottom-right + logs a transaction; its badges add items, health records and events.';

  @override
  String get helpDocLedgerTitle => 'Ledger';

  @override
  String get helpDocLedgerBody =>
      'Multiple books, two-level categories, income/expense/transfer/opening/adjustment. Import CSV from Alipay/WeChat/Qianji/Suishouji/JD; scan receipts via OCR. Amounts are exact to the cent and history is append-only.';

  @override
  String get helpDocItemsTitle => 'Items';

  @override
  String get helpDocItemsBody =>
      'Track physical and virtual items: category tree, location dictionary, warranty & policy reminders, subscription detection; photos sync end-to-end encrypted.';

  @override
  String get helpDocHealthTitle => 'Health records';

  @override
  String get helpDocHealthBody =>
      'Visits, checkups, medications, metrics; ID photos and follow-up schedule links. Consent is required on first use.';

  @override
  String get helpDocScheduleTitle => 'Schedule & reminders';

  @override
  String get helpDocScheduleBody =>
      'List view (overdue/today/upcoming/done groups), recurrence rules, completion check-ins, and push notifications (optional sound).';

  @override
  String get helpDocVaultTitle => 'Vault';

  @override
  String get helpDocVaultBody =>
      'Store passwords, IDs, TOTP codes, bank cards, SSH keys; TOTP is computed on-device and secrets never leave it.';

  @override
  String get helpDocAccountsTitle => 'Accounts & currencies';

  @override
  String get helpDocAccountsBody =>
      'Manage accounts and currencies: transfers, balance snapshots, FX conversion; amounts stored in the smallest currency unit.';

  @override
  String get helpDocSyncTitle => 'Sync & end-to-end encryption';

  @override
  String get helpDocSyncBody =>
      'Works offline by default. With E2EE on, everything uploaded to the server stays encrypted (the server never sees plaintext). Keep your master passphrase and 12-word recovery code safe; the recovery code can reset a lost passphrase.';

  @override
  String get helpDocFamilyTitle => 'Family sharing & data sovereignty';

  @override
  String get helpDocFamilyBody =>
      'Create a family group and share books, items, schedules and photos by whole-domain/category/single item. Export, import, recycle bin and audit logs live under Manage → Data.';

  @override
  String get helpPrivIntroTitle => 'Principles';

  @override
  String get helpPrivIntroBody =>
      'Abscondix follows data minimization and privacy-first: collect nothing you don\'t have to, process on-device whenever possible.';

  @override
  String get helpPrivCollectTitle => 'What we collect';

  @override
  String get helpPrivCollectBody =>
      'Only when you actively register and enable sync is end-to-end encrypted ciphertext uploaded to the officially hosted server; the server cannot decrypt it. This app contains no third-party analytics or advertising SDKs.';

  @override
  String get helpPrivLocalTitle => 'Local data';

  @override
  String get helpPrivLocalBody =>
      'Data lives in a local database and is stored encrypted when full-database encryption is on. You can export or wipe it anytime under Data.';

  @override
  String get helpPrivCloudTitle => 'Cloud & account';

  @override
  String get helpPrivCloudBody =>
      'Your account token and master password identify the account and decrypt data; the master password never leaves the device (keys are derived locally). In-app feedback (text + screenshots) is sent to the server administrator only when you submit it — no third-party email involved. Feedback emails are received by the support inbox only when you send them yourself — they do not pass through the sync server.';

  @override
  String get helpPrivThirdTitle => 'Third parties & sharing';

  @override
  String get helpPrivThirdBody =>
      'We never sell or share your data with third parties; family sharing is visible only to group members you join.';

  @override
  String get helpPrivOcrTitle => 'Recognition quality feedback';

  @override
  String get helpPrivOcrBody =>
      'Photo recognition runs on your device; recognized content is never uploaded automatically. If you actively send a feedback email via \"Inaccurate? Help us improve\", the email content (including document photos you attach) is read by the team solely to improve the recognition algorithm. You can review or remove attachments in your mail app before sending.';

  @override
  String get helpPrivRightsTitle => 'Your rights';

  @override
  String get helpPrivRightsBody =>
      'You can export, edit or delete your data, or delete your account (server data is erased too) at any time.';

  @override
  String get helpPrivContactTitle => 'Contact us';

  @override
  String get helpPrivContactBody =>
      'For privacy questions, reach us via the Feedback entry.';

  @override
  String get exportRun => 'Export';

  @override
  String get exportReadyHint => 'Click Export to generate a local file';

  @override
  String get exportDone => 'Export complete';

  @override
  String get exportFileName => 'File';

  @override
  String get exportFileSize => 'Size';

  @override
  String get exportRowCount => 'Rows';

  @override
  String get exportSavedTo => 'Saved to';

  @override
  String get exportJsonNote =>
      'The data package is a full backup: all fields and soft-deleted records, viewable after unzip and restorable anytime via Import page.';

  @override
  String get exportCsvNote =>
      'CSV is portable: only income/expense rows are re-importable; transfer/adjustment rows are for review only. Use JSON for full backup.';

  @override
  String get exportAuditNote =>
      'This export has been recorded in the local audit log (Manage → Export audit).';

  @override
  String get exportAuditTitle => 'Export audit';

  @override
  String get exportAuditEmpty => 'No data outlet records yet';

  @override
  String get exportClearAudit => 'Clear all records';

  @override
  String get exportClearConfirm => 'Clear all export audit records?';

  @override
  String get e2eeOn => 'On';

  @override
  String get e2eeEnableBtn => 'Set master passphrase & enable';

  @override
  String get e2eeChangePassBtn => 'Change passphrase';

  @override
  String get accRecoveryEntry => 'Recovery code';

  @override
  String get accNewDeviceLogin => 'New device sign-in';

  @override
  String get accRecoveryStatus => 'Recovery code';

  @override
  String get accRecoveryOn => 'Generated';

  @override
  String get accRecoveryOnHint =>
      'Generated — cannot be viewed; tap to regenerate';

  @override
  String get accRecoveryCannotView =>
      'The recovery code is shown only once, when it is generated. The server stores only the encrypted envelope, so no device — including the one that generated it — can display the words again.';

  @override
  String get accRecoveryOff => 'Not generated';

  @override
  String get accRecoveryOffHint =>
      'No recovery code yet. A lost master passphrase cannot be recovered — generate one now.';

  @override
  String get accRecoveryGenerate => 'Generate recovery code';

  @override
  String get accRecoveryRegenerate => 'Regenerate recovery code';

  @override
  String get accRecoveryRegenConfirm =>
      'Regenerating invalidates the old recovery code immediately. Continue?';

  @override
  String get accRecoveryTitle => 'Recovery code (write it down)';

  @override
  String get accRecoveryHint =>
      'The recovery code is shown only once. Write it down and keep it safe; it can recover your data if the master passphrase is lost.';

  @override
  String get accRecoveryCopy => 'Copy';

  @override
  String get accRecoveryCopied => 'Copied';

  @override
  String get accRecoveryDone => 'I have written it down';

  @override
  String get accRecoveryVerify => 'Verify transcription';

  @override
  String get accRecoveryVerifyTitle => 'Verify recovery code';

  @override
  String get accRecoveryVerifyHint =>
      'Re-enter the 12 words in order; optional, just to confirm your transcription.';

  @override
  String get accRecoveryVerifyOk => 'Recovery code verified';

  @override
  String get accRecoveryVerifyFail =>
      'Recovery code does not match — please check and retry';

  @override
  String get accRecoveryUse => 'Recover with recovery code';

  @override
  String get accRecoveryUseHint =>
      'Enter the 12 words, then set a new master passphrase.';

  @override
  String get accRecoveryCodeLabel => 'Recovery code (12 words)';

  @override
  String get accRecoveryNewPass => 'New master passphrase (min 8 chars)';

  @override
  String get accRecoveryNewPassConfirm => 'Confirm new passphrase';

  @override
  String get accRecoveryPassMismatch => 'The two passphrases do not match';

  @override
  String get accRecoveryRestored => 'Recovered — new master passphrase set';

  @override
  String get accRecoveryNeedPass =>
      'Enter your current master passphrase to generate a recovery code';

  @override
  String get accRecoveryUploadWarn =>
      'Recovery code was not uploaded to the server; retry from Account.';

  @override
  String get e2eePassLabel => 'Master passphrase (min 8 chars)';

  @override
  String get e2eeNewPassLabel => 'New passphrase (min 8 chars)';

  @override
  String get e2eeOldPassLabel => 'Current passphrase';

  @override
  String get e2eePassConfirmLabel => 'Repeat to confirm';

  @override
  String get e2eeEnableDesc =>
      'Once enabled, the server stores only ciphertext and sync metadata (timestamps / soft-delete flags) — no content. A 12-word recovery code is generated on enable; write it down. A lost passphrase can be reset with the recovery code.';

  @override
  String get e2eePassChanged =>
      'Passphrase changed (data not re-encrypted; envelope rewrapped)';

  @override
  String get syncE2eeKeyMissing => 'E2EE key unavailable — restore it first';

  @override
  String get syncPlaintextDisabled =>
      'Plaintext sync is disabled: enable E2EE below first, then sync (data will be end-to-end encrypted)';

  @override
  String get bkNeedKeyTitle => 'Restore encryption';

  @override
  String get bkNeedKeyBody =>
      'Decrypting the cloud backup needs the E2EE key. Enter the master passphrase (used on this device only, never uploaded).';

  @override
  String get manageGroupLedger => 'Ledger';

  @override
  String get dataImportTitle => 'Import';

  @override
  String get dataImportTile => 'Import data';

  @override
  String get dataImportSub =>
      'Abscondix database (JSON/ZIP/XLSX) — backup restore & migration';

  @override
  String get dataExportTitle => 'Export';

  @override
  String get accQuotaManage => 'Plan & quota';

  @override
  String get accStatusServer => 'Server';

  @override
  String get accStatusUser => 'User';

  @override
  String get accStatusSync => 'Sync';

  @override
  String get accStatusE2ee => 'Encryption';

  @override
  String get accE2eeMismatch => 'Some encrypted data can\'t be decrypted';

  @override
  String accE2eeMismatchHint(Object n) {
    return '$n row(s) on the server can\'t be decrypted with this device\'s key. Two possibilities: ① this device is new, or you changed the master passphrase on another device — tap \"Unlock with master passphrase\" below to fix; ② these are legacy rows encrypted with an earlier master passphrase — no passphrase can decrypt them (the rest of your data is unaffected); tap \"Ignore legacy rows\" to dismiss.';
  }

  @override
  String get accE2eeRecoverBtn => 'Unlock with master passphrase';

  @override
  String get accE2eeRecoverTitle => 'Enter master passphrase';

  @override
  String get accE2eeRecoverHint =>
      'Enter this account\'s master passphrase (the one set when encryption was first enabled). This device will regenerate its decryption key; if the local key can\'t be used, the key envelope stored on the server is used automatically.';

  @override
  String get accE2eeRecoverDone => 'Unlocked, syncing…';

  @override
  String get accStatusTier => 'Tier';

  @override
  String get accStatusUsage => 'Total usage';

  @override
  String get accStatusQuota => 'Quota';

  @override
  String get entQuotaUnlimited => 'Unlimited';

  @override
  String entQuotaGb(Object gb) {
    return '$gb GB';
  }

  @override
  String get e2eeEnabledToast => 'End-to-end encryption enabled';

  @override
  String get entSection => 'Membership & quota';

  @override
  String get entTierFree => 'Free';

  @override
  String get entTierPro => 'Pro';

  @override
  String get entTierFounder => 'Founder';

  @override
  String entQuotaLabel(Object gb) {
    return 'Storage capacity: $gb GB';
  }

  @override
  String get entRestore => 'Restore purchase';

  @override
  String get entReceiptLabel => 'Web receipt (base64 ticket)';

  @override
  String get entRestored => 'Restored';

  @override
  String get entEditQuota => 'Adjust quota';

  @override
  String get entEditQuotaHint =>
      'Set your own storage capacity cap (whole GB; empty to cancel). Encrypted records, photos and backups count together.';

  @override
  String get entQuotaGbLabel => 'Quota (GB)';

  @override
  String get entQuotaReset => 'Reset to default';

  @override
  String get entPrivacyPromise =>
      'Export, encryption and deletion are forever free — privacy essentials are never paywalled.';

  @override
  String get bkSection => 'Cloud backup (E2EE)';

  @override
  String get bkAuto => 'Auto backup (daily, checked on launch)';

  @override
  String get bkNever => 'Never backed up';

  @override
  String bkLast(Object time) {
    return 'Last backup: $time';
  }

  @override
  String get bkBackupNow => 'Back up now';

  @override
  String get bkRestore => 'Restore from backup…';

  @override
  String get bkPrivacyNote =>
      'Backups upload end-to-end encrypted; the server sees only ciphertext. Restore is never quota-limited.';

  @override
  String bkDone(Object kb, Object pruned) {
    return 'Backup done: $kb KB (pruned $pruned old versions)';
  }

  @override
  String get bkQuotaTitle => 'Storage capacity full';

  @override
  String bkQuotaBody(Object quota, Object used) {
    return 'Quota $quota GB, used $used GB (records/photos/backups combined). Upgrade your tier or adjust your self-set cap in Membership.';
  }

  @override
  String get bkQuotaGoEnt => 'Go to Membership';

  @override
  String get bkNoVersions => 'No backup versions on the server yet';

  @override
  String get bkPickVersion => 'Pick a version to restore';

  @override
  String get bkRestoreConfirmTitle => 'Restore backup?';

  @override
  String get bkRestoreConfirmBody =>
      'Backup content merges into the local DB (nothing is deleted; same-name rows resolve by newest updated_at).';

  @override
  String bkRestored(Object n) {
    return 'Restore done: $n rows inserted/updated';
  }

  @override
  String get pvSection => 'Privacy defense';

  @override
  String get pvBreachTitle => 'Email breach check (HIBP)';

  @override
  String get pvBreachDesc =>
      'Breach checks go straight to haveibeenpwned.com (BYOK: your own API key) — the Abscondix server never sees them. Manual trigger only, no background polling.';

  @override
  String get pvKeyOn => 'API key configured (queries go direct to HIBP)';

  @override
  String get pvKeyOff => 'No HIBP API key — breach check unavailable';

  @override
  String get pvKeyLabel => 'HIBP API key';

  @override
  String get pvKeySave => 'Save';

  @override
  String get pvKeyClear => 'Clear';

  @override
  String get pvKeyHint =>
      'Get a key at haveibeenpwned.com/API/Key (subscription from \$3.95/mo); stored only in this device\'s secure storage, requests go direct from here to HIBP.';

  @override
  String get pvNoKey =>
      'No HIBP API key configured — enter your own key above first (see the guide)';

  @override
  String get pvBreachMissingNoKey =>
      'Score excludes the breach dimension (no HIBP key) — configure one and check to include it.';

  @override
  String get pvNotChecked => 'Not checked — tap the row';

  @override
  String pvBreachCount(Object n) {
    return 'Found in $n data breaches';
  }

  @override
  String get pvAddEmailLabel => 'Add email';

  @override
  String get pvAdd => 'Add';

  @override
  String get pvCheckAll => 'Check all emails';

  @override
  String pvCheckFailed(Object msg) {
    return 'Check failed: $msg';
  }

  @override
  String get pvQuizTitle => 'Self assessment';

  @override
  String get pvQAuthCount =>
      'Active third-party authorizations (apps/sites/devices)';

  @override
  String get pvQDeviceLevel => 'Device permission check habit';

  @override
  String get pvDevLevel0 => 'Never check';

  @override
  String get pvDevLevel1 => 'Occasionally';

  @override
  String get pvDevLevel2 => 'Only when issues arise';

  @override
  String get pvDevLevel3 => 'Check permissions regularly';

  @override
  String get pvQEmail2fa => 'Main email has 2FA';

  @override
  String get pvQPasswordManager => 'Use a password manager';

  @override
  String get pvQAutolock => 'Auto-lock enabled on devices';

  @override
  String get pvQBackupHabit => 'Regular backup habit';

  @override
  String get pvQPublicWifi => 'Careful with sensitive ops on public Wi-Fi';

  @override
  String get pvQBonus => 'Have an off-app data backup copy (+5)';

  @override
  String get pvCompute => 'Compute privacy score';

  @override
  String get pvGradeExcellent => 'Excellent';

  @override
  String get pvGradeGood => 'Good';

  @override
  String get pvGradePass => 'Pass';

  @override
  String get pvGradeRisk => 'At risk';

  @override
  String pvCompare(Object last, Object now) {
    return 'Last $last → now $now';
  }

  @override
  String pvMissing(Object dims) {
    return 'Not measured: $dims (other dimensions normalized)';
  }

  @override
  String get pvDimBreach => 'Breach';

  @override
  String get pvDimAuth => 'Authorization';

  @override
  String get pvDimDevice => 'Device';

  @override
  String get pvDimBehavior => 'Behavior';

  @override
  String get pvRBreaches => 'Email appears in breach corpora';

  @override
  String get pvRHighRisk => 'High-risk platform breaches';

  @override
  String get pvRAuth => 'Too many active authorizations';

  @override
  String get pvRDevice => 'Insrequent permission checks';

  @override
  String get pvShareHint => 'Screenshot & share your privacy score';

  @override
  String get importBill => 'Import Bills (Alipay/WeChat CSV)';

  @override
  String get language => 'Language';

  @override
  String get layoutLockedItem => 'Required';

  @override
  String get bellPreview => 'Preview';

  @override
  String get signOutTitle => 'Sign out';

  @override
  String get signOutConfirm =>
      'Signing out first confirms sync with the server: if synced, all local data is deleted (server copy kept); if not, you can lock instead or sign out (losing unsynced data).';

  @override
  String get signOutSyncChecking => 'Confirming sync status with the server…';

  @override
  String get signOutWipeConfirm =>
      'Your data is synced to the server. Signing out will delete ALL local data on this device (the server copy is kept). To use this device again, sign in and sync. Sign out?';

  @override
  String get signOutUnsyncedBody =>
      'Some data has not been synced to the server (sync failed or photos not finished uploading). Signing out now will permanently lose that data. You can lock instead and sign out after syncing.';

  @override
  String get signOutNoServerBody =>
      'No sync server is configured; local data has no cloud copy. Signing out now will permanently lose ALL data. You can lock instead, configure sync, and sign out later.';

  @override
  String get signOutLockBtn => 'Lock instead (keep data)';

  @override
  String get signOutLockedToast =>
      'Locked; data kept. Sign out again after the next successful sync';

  @override
  String get signOutExitAnywayBtn => 'Sign out anyway (lose unsynced data)';

  @override
  String get signOutLoseConfirm =>
      'Unsynced data will be permanently lost and cannot be recovered. Sign out anyway?';

  @override
  String get gateRecoverWithCode =>
      'Recover with recovery code (forgot passphrase)';

  @override
  String get accRecoveryVerifyFailRetryTitle => 'Verification failed';

  @override
  String get accRecoveryVerifyFailRetry =>
      'The recovery code does not match — possibly a transcription error. Show it again for another check?';

  @override
  String get accRecoveryVerifyReshow => 'Show again';

  @override
  String get screenshotAllowTitle => 'Allow screenshots';

  @override
  String get screenshotAllowSub =>
      'Off by default: Android blocks screenshots/recording; iOS masks content while recording. When on, content can be captured (the vault still forces protection while its plaintext is visible).';

  @override
  String get accSwitchUseRecovery =>
      'Forgot passphrase? Recover with recovery code';

  @override
  String get accSwitchNeedUrlToken =>
      'The recovery path needs the server address and account token first';

  @override
  String get accSwitchRecovered =>
      'Recovered with the recovery code; a new passphrase is set';

  @override
  String get screenCaptureMask =>
      'Screen recording detected — content hidden until recording stops';

  @override
  String get wipeLocalTitle => 'Factory reset';

  @override
  String get wipeLocalDone => 'Reset to fresh install';

  @override
  String get wipeInProgress => 'Clearing local data, please wait…';

  @override
  String wipeFailed(Object e) {
    return 'Wipe failed: $e\nPlease retry (no partial state is kept)';
  }

  @override
  String wipeLocalFailed(Object err) {
    return 'Factory reset failed: $err';
  }

  @override
  String get regPartialTitle => 'Account created, encryption not enabled';

  @override
  String regPartialBody(Object err) {
    return 'Registration incomplete: $err\n\nYour account was created (token saved), but the encryption key is not enabled. Tap \"Set passphrase & enable\" in Account management to finish; device migration QR is unavailable until then.';
  }

  @override
  String get cfgQrNeedE2ee =>
      'Migration QR unavailable until encryption is enabled — use \"Set passphrase & enable\" first';

  @override
  String get layoutUseDefault => 'Default layout';

  @override
  String get catTabExamKinds => 'Exam kinds';

  @override
  String get catTabMetricKinds => 'Metric kinds';

  @override
  String get kindListAdd => 'Add kind';

  @override
  String get kindRemoveTitle => 'Remove kind';

  @override
  String get kindDeleteAction => 'Delete';

  @override
  String get kindRemoveConfirm =>
      'Removed kinds no longer appear in form dropdowns; history keeps showing them. Remove?';

  @override
  String get kindListHint =>
      'Kind dictionary (synced): added kinds appear in the matching form dropdown.';

  @override
  String kindIdSubtitle(Object id) {
    return 'id $id (renames do not affect saved records)';
  }

  @override
  String get kindNewNameLabel => 'New name';

  @override
  String get catTabLocations => 'Locations';

  @override
  String get locAddRoom => 'New room';

  @override
  String get locAddSpot => 'Add spot suggestion';

  @override
  String locAddSpotOf(Object room) {
    return 'Add spot under \'$room\'';
  }

  @override
  String get locRemoveRoom => 'Remove room';

  @override
  String locRemoveRoomConfirm(Object room) {
    return 'Removing room \'$room\' also removes its spot suggestions (saved items are not affected). Remove?';
  }

  @override
  String get locRemoveSpot => 'Remove spot suggestion';

  @override
  String locRemoveSpotConfirm(Object spot) {
    return 'Remove spot suggestion \'$spot\'? (saved items are not affected)';
  }

  @override
  String get locDictHint =>
      'Location dictionary (two-level suggestions): form suggestions only; removing entries never affects saved items.';

  @override
  String get appLockedHint => 'Locked — enter master passphrase to unlock';

  @override
  String get appUnlock => 'Unlock';

  @override
  String get newCategoryInline => 'New category';

  @override
  String get themeTitle => 'Theme';

  @override
  String get themeAuto => 'Follow system';

  @override
  String get themeClassic => 'Classic dark';

  @override
  String get themeLight => 'Light';

  @override
  String get themeInk => 'Ink';

  @override
  String get themeCeladon => 'Celadon';

  @override
  String get bellSwitchTitle => 'Reminder bell';

  @override
  String get bellSwitchSubtitle =>
      'Rings at reminder time; tap the notification or open the app to stop (system alarm audio stream)';

  @override
  String get followSystem => 'Follow System';

  @override
  String get notTranslated => 'Not translated yet';

  @override
  String get sectionAccounts => 'Accounts';

  @override
  String get accountNew => 'New Account';

  @override
  String get accountEdit => 'Edit Account';

  @override
  String get accountName => 'Account Name';

  @override
  String get kindSavings => 'Savings';

  @override
  String get kindCredit => 'Credit Card';

  @override
  String get kindVirtualWallet => 'Virtual Wallet';

  @override
  String get accountCurrency => 'Currency';

  @override
  String get accountInstitution => 'Institution (optional)';

  @override
  String get initialBalance => 'Initial balance (CNY, can be negative)';

  @override
  String get targetBalance =>
      'Target balance (difference is recorded as an adjustment entry)';

  @override
  String get accBalanceInvalid =>
      'Invalid balance (negative allowed, up to 2 decimals)';

  @override
  String get accountDeleteTitle => 'Delete Account';

  @override
  String accountDeleteConfirm(Object name) {
    return 'Delete \"$name\"?\nIts transactions stay (account field cleared); the initial-balance entry is removed too.';
  }

  @override
  String get toastAccountNameRequired => 'Account name is required';

  @override
  String get setInitialBalance => 'Initial balance';

  @override
  String get accountPicker => 'Account';

  @override
  String get uncategorizedFunds => 'Uncategorized';

  @override
  String get transferTab => 'Transfer';

  @override
  String transferFromAmount(Object symbol) {
    return 'Amount ($symbol)';
  }

  @override
  String get initialBalanceRow => 'Initial balance';

  @override
  String get balanceAdjustRow => 'Balance adjustment';

  @override
  String balanceInline(Object amount) {
    return 'Balance $amount';
  }

  @override
  String transferToLine(Object name) {
    return 'Transfer to $name';
  }

  @override
  String get rateInvalid => 'Invalid rate (positive number)';

  @override
  String transferRateLabel(Object from, Object to) {
    return 'Rate (1 $from = $to)';
  }

  @override
  String get transferRateHint =>
      'Auto-filled with today\'s rate when available; adjustable';

  @override
  String transferReceiveEstimate(Object symbol, Object amount) {
    return 'Receive ≈ $symbol$amount';
  }

  @override
  String get transferFrom => 'From';

  @override
  String get transferTo => 'To';

  @override
  String get transferSameAccount => 'From and To cannot be the same account';

  @override
  String transferDone(Object filename) {
    return 'Encrypted package created: $filename';
  }

  @override
  String get emptyMonth => 'No records this month. Tap + to add one';

  @override
  String get amountInvalid => 'Invalid amount (max 2 decimal places)';

  @override
  String get pickCategoryFirst => 'Please pick a category';

  @override
  String get amountLabel => 'Amount (CNY)';

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get today => 'Today';

  @override
  String get save => 'Save';

  @override
  String yearLabel(Object year) {
    return '$year';
  }

  @override
  String get balance => 'Balance';

  @override
  String get ledgerSummaryIncome => 'Income';

  @override
  String get ledgerSummaryExpense => 'Expense';

  @override
  String ledgerHeroSub(Object month, Object book, Object count) {
    return '$month · $book · $count books';
  }

  @override
  String get ledgerDomainSettings => 'Ledger settings';

  @override
  String get ledgerBookAll => 'All';

  @override
  String get ledgerDomainBooks => 'Books · accounts · categories';

  @override
  String get ledgerDomainBooksSub => 'Manage books, accounts and categories';

  @override
  String itemsSegVault(Object n) {
    return 'Vault $n';
  }

  @override
  String get itemsDomainSettings => 'Item settings';

  @override
  String get itemsDomainCats => 'Item categories & places';

  @override
  String get itemsDomainCatsSub =>
      'Manage item categories and place dictionary';

  @override
  String get todayHeroTitle => 'Today';

  @override
  String todayHeroSub(Object date, Object n, Object m) {
    return '$date · $n tasks · $m to follow up';
  }

  @override
  String todayDigestExpense(Object amount) {
    return 'Spent this month: $amount';
  }

  @override
  String todayTodoSummary(num n, num m) {
    return '$n to-dos today ($m overdue)';
  }

  @override
  String get todayViewAll => 'See all (Schedule)';

  @override
  String todayDigestRemind(Object n) {
    return '$n item reminders';
  }

  @override
  String get segChecklist => 'Lists';

  @override
  String get segForget => 'Notes';

  @override
  String get paletteSearchBtn => 'Search';

  @override
  String get paletteRecordGroup => 'Data';

  @override
  String get paletteRecordSub => 'record';

  @override
  String get setGroupAccountData => 'Account & data';

  @override
  String get setGroupMe => 'Account';

  @override
  String get setGroupMyData => 'Data';

  @override
  String get accDangerZone => 'Danger zone';

  @override
  String get autoLockTitle => 'Auto lock';

  @override
  String get autoLockEnable => 'Auto lock';

  @override
  String get autoLockOnPause => 'Lock when leaving the app';

  @override
  String get autoLockOnSystemLock => 'Lock when screen locks';

  @override
  String get autoLockIdleLabel =>
      'Lock when idle (app in foreground but unused)';

  @override
  String get autoLockIdleNever => 'Never';

  @override
  String autoLockIdleMinutes(String n) {
    return '$n min';
  }

  @override
  String get autoLockIdleCustom => 'Custom';

  @override
  String get autoLockIdleMinUnit => 'min';

  @override
  String get bioUnlockTitle => 'Biometric quick unlock';

  @override
  String get bioUnlockSub =>
      'Use fingerprint/face instead of the master passphrase (only an unlock key, not the passphrase, is stored)';

  @override
  String get bioUnlockNoLockHint =>
      'No auto-lock is enabled (never locks), so quick unlock is not needed';

  @override
  String get bioUnlockEnableTitle => 'Enable biometric unlock';

  @override
  String get categoryPickerTitle => 'Choose a category';

  @override
  String get memberPicker => 'Member';

  @override
  String get memberPickerNone => 'Not specified';

  @override
  String get memberNameLabel => 'Member name';

  @override
  String get bioUnlockEnableBody =>
      'Enter the master passphrase to verify — only an unlock key (not the passphrase itself) will be stored in this device\'s secure storage, used for quick unlock after biometric check.';

  @override
  String get seedResetTitle => 'Rebuild preset data';

  @override
  String get seedResetSub =>
      'Rebuild preset books/categories/member names in the current language (your own data untouched)';

  @override
  String get seedResetConfirm =>
      'Preset books/categories/members will be reset to the current language names (renamed presets and your own data stay). Continue?';

  @override
  String seedResetDone(Object n) {
    return 'Rebuilt $n preset rows';
  }

  @override
  String get bioUnlockAuthReason => 'Verify biometrics to enable quick unlock';

  @override
  String get bioUnlockOn => 'Biometric unlock enabled';

  @override
  String get bioUnlockBtn => 'Unlock with biometrics';

  @override
  String get bioUnlockNotAvail => 'Biometrics not available on this device';

  @override
  String get itemsSegVaultPlain => 'Vault';

  @override
  String get setGroupSafety => 'Safety';

  @override
  String get setGroupLook => 'Personalize';

  @override
  String get setGroupAbout => 'Help center';

  @override
  String get setGroupSecurity => 'Security & Behavior';

  @override
  String get setGroupSmart => 'Smart';

  @override
  String get setGroupSub => 'Subscription';

  @override
  String get setFabPos => 'Add button position';

  @override
  String get setFabLeft => 'Left';

  @override
  String get setFabLeftHint =>
      'Move the \"Add\" button to the bottom-left (left-handed)';

  @override
  String get privacySectionName => 'Privacy';

  @override
  String get healthDomainCats => 'Health kinds';

  @override
  String get itemStatusInPlace => 'In Place';

  @override
  String get itemStatusField => 'Status';

  @override
  String get itemStatusLentOut => 'Lent Out';

  @override
  String get itemStatusTransferred => 'Transferred';

  @override
  String get itemStatusConfiscated => 'Confiscated';

  @override
  String get itemStatusLost => 'Lost';

  @override
  String get itemStatusDiscarded => 'Discarded';

  @override
  String get itemStatusConsumed => 'Consumed';

  @override
  String get itemStatusSold => 'Sold';

  @override
  String get itemEventLend => 'Lend';

  @override
  String get itemEventReturn => 'Return';

  @override
  String get itemEventTransfer => 'Transfer';

  @override
  String get itemEventConfiscate => 'Confiscated';

  @override
  String get itemEventLose => 'Reported Lost';

  @override
  String get itemEventDiscard => 'Discarded';

  @override
  String get itemEventConsume => 'Consumed';

  @override
  String get itemEventSell => 'Sold';

  @override
  String get itemEventNote => 'Note';

  @override
  String get reminderWarranty => 'Warranty';

  @override
  String get reminderValid => 'Valid Until';

  @override
  String get reminderReturnDue => 'Return Due';

  @override
  String get reminderTrial => 'Trial Ends';

  @override
  String get reminderPremium => 'Auto-renewal due';

  @override
  String get reminderGrace => 'Expired — confirm payment';

  @override
  String get reminderClaim => 'Claim reporting deadline';

  @override
  String get warrantyFilterLabel => 'Warranty';

  @override
  String get warrantyAll => 'All items';

  @override
  String get warrantyIn => 'In warranty';

  @override
  String get warrantyExpiring => 'Expiring soon';

  @override
  String get warrantyExpired => 'Expired';

  @override
  String warrantyLeft(Object n) {
    return '$n days of warranty left';
  }

  @override
  String warrantyExpiredAgo(Object n) {
    return 'Expired $n days ago';
  }

  @override
  String get subTitle => 'Subscriptions';

  @override
  String get subMonthlyTotal => 'Monthly total';

  @override
  String get subYearlyTotal => 'Yearly total';

  @override
  String get subCycleMonthly => 'Monthly';

  @override
  String get subCycleQuarterly => 'Quarterly';

  @override
  String get subCycleYearly => 'Yearly';

  @override
  String subLastCharge(Object date) {
    return 'Last $date';
  }

  @override
  String subNextExpected(Object date) {
    return 'Next ~$date';
  }

  @override
  String subChargeCount(Object n) {
    return '$n charges';
  }

  @override
  String get subEmpty => 'No recurring charges detected';

  @override
  String get subEmptyHint =>
      'Detected when the same note + amount appears at least twice at a stable interval. Put the merchant in the note (e.g. \'video membership\') for better detection.';

  @override
  String get subToItem => 'Create as item';

  @override
  String get subIgnore => 'Ignore';

  @override
  String get subCreated =>
      'Subscription item created (renewal reminders active)';

  @override
  String get subEntryTooltip => 'Subscriptions';

  @override
  String get kindPhysical => 'Physical';

  @override
  String get kindVirtual => 'Virtual';

  @override
  String get itemsTitle => 'Items';

  @override
  String get filterAll => 'All';

  @override
  String get showTerminal => 'Show moved out (transferred/discarded)';

  @override
  String get hideTerminal => 'Hide moved out';

  @override
  String get itemsEmpty => 'No items yet. Tap + to add';

  @override
  String get filterCategory => 'Category';

  @override
  String get filterAllCategories => 'All Categories';

  @override
  String get filterStatus => 'Status';

  @override
  String get filterAllStatuses => 'All Statuses';

  @override
  String get menuReturn => 'Return';

  @override
  String get menuGiveAway => 'Give Away';

  @override
  String get menuReportLost => 'Report Lost';

  @override
  String get menuDiscard => 'Discard';

  @override
  String get menuRestore => 'Restore to In Place';

  @override
  String get menuAddNote => 'Add Note';

  @override
  String get menuHistory => 'Event History';

  @override
  String restoreConfirm(Object name, Object status) {
    return '\"$name\" is currently $status. Restore it to the main list? Original history is kept and a restore note is added automatically.';
  }

  @override
  String get restoreDone => 'Restored';

  @override
  String daysOverdue(Object n) {
    return '$n days overdue';
  }

  @override
  String get dueToday => 'Due today';

  @override
  String daysLeft(Object n) {
    return '$n days left';
  }

  @override
  String get itemNew => 'New Item';

  @override
  String get itemEdit => 'Edit Item';

  @override
  String get kindHint => 'Create new kinds in Manage → Item Categories first';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldCategory => 'Category';

  @override
  String get fieldQuantity => 'Qty';

  @override
  String get fieldPrice => 'Price (CNY)';

  @override
  String get fieldReturnDays => 'Trial (days)';

  @override
  String get fieldAcquiredDate => 'Acquired Date';

  @override
  String get fieldLocationRoom => 'Location · Where';

  @override
  String get fieldLocationSpot => 'Location · Where Exactly';

  @override
  String get suggestionsHint => 'Tap to fill · Long-press to remove';

  @override
  String get noMatchHint =>
      'No preset matches. Type freely (remembered on save)';

  @override
  String removeRoomConfirm(Object name) {
    return 'Remove \"$name\" suggestion?';
  }

  @override
  String get removeRoomImpact =>
      'Its \"Where Exactly\" suggestions are removed too. Only affects suggestions, not recorded items.';

  @override
  String removeSpotConfirm(Object name) {
    return 'Remove \"$name\" suggestion?';
  }

  @override
  String removeSpotImpact(Object room) {
    return 'Only affects suggestions under \"$room\", not recorded items.';
  }

  @override
  String get pickRoomFirst =>
      'Pick \"Where\" on the left first; \"Where Exactly\" follows it';

  @override
  String get fieldWarranty => 'Warranty Until';

  @override
  String get photoSectionTitle => 'Photos';

  @override
  String get photoAdd => 'Add';

  @override
  String get photoMissing => 'Not on this device';

  @override
  String get photoMissingHint =>
      'Photos sync end-to-end encrypted; this one hasn\'t arrived yet — sync on the device that added it, then retry';

  @override
  String get photoPreviewTitle => 'Photo';

  @override
  String get photoDelete => 'Delete Photo';

  @override
  String get photoDeleteTitle => 'Delete Photo';

  @override
  String get photoDeleteConfirm =>
      'Delete this photo? The item thumbnail goes with it.';

  @override
  String get photoFileMissing =>
      'Photo not on this device and not found in the encrypted cloud channel (pull was attempted; sync on the device that added it, then retry)';

  @override
  String get fieldIssuer => 'Issuer';

  @override
  String get fieldValidUntil => 'Valid Until';

  @override
  String get unlimited => 'No Expiry';

  @override
  String get unlimitedLabel => 'No expiry (long-term)';

  @override
  String get unset => 'Not set';

  @override
  String get fieldWebsite => 'Website';

  @override
  String get websiteHint => 'e.g. www.iqiyi.com';

  @override
  String get fieldAccountRef => 'Linked Account';

  @override
  String get accountRefHint =>
      'Username / phone / email (never store passwords; use a password manager)';

  @override
  String get fieldBalance => 'Balance (CNY)';

  @override
  String get autoRenew => 'Auto-renew';

  @override
  String get toastNameRequired => 'Name is required';

  @override
  String get toastCategoryRequired => 'Please pick a category';

  @override
  String get toastPriceInvalid => 'Invalid price (max 2 decimal places)';

  @override
  String get toastBalanceInvalid => 'Invalid balance';

  @override
  String get btnUpdate => 'Update';

  @override
  String get deleteItem => 'Delete';

  @override
  String get deleteItemTitle => 'Delete Item';

  @override
  String deleteItemConfirm(Object name) {
    return 'Delete \"$name\"?\nIt disappears from the list (event history stays in the database).';
  }

  @override
  String recordEventTitle(Object name) {
    return '$name · Record Event';
  }

  @override
  String get eventTypeLabel => 'Event Type';

  @override
  String get eventOther => 'Other (custom)';

  @override
  String get customTypeLabel => 'Custom Type';

  @override
  String get customTypeHint => 'e.g. Repair / Cleaning';

  @override
  String get eventDateLabel => 'Event Date';

  @override
  String get counterpartyLabel => 'Person';

  @override
  String get counterpartyRequired => 'Person';

  @override
  String get counterpartyHint => 'Lent to / Given to / Confiscated by';

  @override
  String get expectedReturnLabel => 'Expected Return';

  @override
  String get toastTypeRequired => 'Please pick or type an event type';

  @override
  String get toastCounterpartyRequired =>
      'Person is required (lent to / given to / confiscated by)';

  @override
  String get toastReturnDateRequired => 'Please pick the expected return date';

  @override
  String get btnRecord => 'Record';

  @override
  String get noteLabel => 'Note';

  @override
  String get itemCategoriesTitle => 'Item Categories';

  @override
  String get newKind => 'New Kind';

  @override
  String categoryWithCount(Object name, Object n) {
    return '$name ($n)';
  }

  @override
  String newTopCategoryKind(Object kind) {
    return 'New Top-level ($kind)';
  }

  @override
  String get newKindTitle => 'New Kind Name';

  @override
  String get disableKeepHistoryItems => 'Disable (items kept)';

  @override
  String get defaultCategoryName => 'Other';

  @override
  String eventsHistoryTitle(Object name) {
    return 'Event History · $name';
  }

  @override
  String get noEvents => 'No events yet';

  @override
  String loadFailed(Object e) {
    return 'Failed to load: $e';
  }

  @override
  String expectedReturnOn(Object date) {
    return 'Return by $date';
  }

  @override
  String get cfgShowQr => 'Device migration QR';

  @override
  String get cfgQrNeedSaved => 'Fill in server URL & token first';

  @override
  String get cfgQrHint =>
      'Scan the code (or type the 8-digit pairing code below), then enter the master passphrase on the new device. The code is single-use and valid for 10 minutes.';

  @override
  String get cfgQrInvalid => 'Not a valid config code';

  @override
  String cfgQrExpiry(Object t) {
    return 'Valid until $t (single-use; regenerate after expiry)';
  }

  @override
  String get cfgQrLegacyHint =>
      'Legacy config code imported (it carried credentials). Prefer the new pairing code for migration so devices stay individually identifiable.';

  @override
  String get cfgQrImported => 'Filled in — check and tap Save';

  @override
  String get cfgQrScanHint =>
      'Point at the config QR shown on the other device';

  @override
  String scanCameraFailed(Object detail) {
    return 'Camera initialization failed: $detail';
  }

  @override
  String get syncSaved => 'Saved';

  @override
  String get syncUnsaved => 'Unsaved';

  @override
  String get syncNow => 'Sync Now';

  @override
  String get syncNever => 'Never synced';

  @override
  String get syncSyncing => 'Syncing...';

  @override
  String get syncNotConfigured => 'Server not configured';

  @override
  String syncOk(Object pushed, Object pulled) {
    return 'OK: pushed $pushed / pulled $pulled';
  }

  @override
  String syncFailed(Object error) {
    return 'Failed: $error';
  }

  @override
  String get importTitle => 'Import Bills';

  @override
  String get csvFileLabel => 'CSV bills';

  @override
  String get pickCsv => 'Pick a CSV bill file';

  @override
  String get repick => 'Re-pick file';

  @override
  String get importHint =>
      'Supports Alipay / WeChat / Qianji / SuiShouJi / JD Finance CSV exports (GBK & UTF-8).\nRefunds, pending, transfers and excluded rows are skipped automatically; re-importing the same file reports 0 new.';

  @override
  String get importUnrecognized =>
      'Unrecognized bill format: no supported source header found.\nCurrently supported: Alipay / WeChat / Qianji / SuiShouJi / JD Finance.\nMake sure you exported the original CSV (not re-saved by Excel).';

  @override
  String readFileFailed(Object e) {
    return 'Failed to read file: $e';
  }

  @override
  String get noBook => 'No book available. Create one in Manage first';

  @override
  String missingCategory(Object n) {
    return '$n rows have no category picked (default mapping missed). Pick each or use another category.';
  }

  @override
  String get confirmImport => 'Import';

  @override
  String importDone(Object added, Object dup, Object invalid) {
    return 'Done: added $added, skipped duplicates $dup, skipped invalid $invalid';
  }

  @override
  String summarySource(Object src) {
    return 'Source: $src';
  }

  @override
  String summaryImportable(Object n) {
    return '$n importable';
  }

  @override
  String summaryDup(Object n) {
    return '$n duplicates';
  }

  @override
  String summaryNoMap(Object n) {
    return '$n need category';
  }

  @override
  String summarySkipped(Object n) {
    return '$n auto-skipped (refund/pending/excluded etc.)';
  }

  @override
  String get noCategoryLabel => 'No category';

  @override
  String skipPrefix(Object reason) {
    return 'Skip: $reason';
  }

  @override
  String get dupRow => 'Duplicate (same fingerprint exists)';

  @override
  String get suspectedDup =>
      'Suspected duplicate: same time & amount as an existing record (different note) — cancel import if it is the same one';

  @override
  String get txnDetailTitle => 'Transaction details';

  @override
  String get detailKind => 'Type';

  @override
  String get detailCategory => 'Category';

  @override
  String get detailAmount => 'Amount';

  @override
  String get detailAccount => 'Account';

  @override
  String get detailBalanceAfter => 'Balance after';

  @override
  String get detailTransferTo => 'To account';

  @override
  String get detailReceived => 'Received';

  @override
  String get detailRate => 'Rate';

  @override
  String rateOneTo(Object from, Object rate, Object to) {
    return '1 $from = $rate $to';
  }

  @override
  String get detailCurrency => 'Currency';

  @override
  String get detailNote => 'Note';

  @override
  String get detailTags => 'Tags';

  @override
  String get detailOccurredAt => 'Occurred at';

  @override
  String get detailCreatedAt => 'Recorded at';

  @override
  String get detailUuid => 'ID';

  @override
  String get noNote => 'No note';

  @override
  String get kindTransferRow => 'Transfer';

  @override
  String get detailDelete => 'Delete this transaction';

  @override
  String get currentBalanceLabel => 'Current balance';

  @override
  String get accountTxns => 'Transactions';

  @override
  String get accountTxnsEmpty => 'No transactions yet';

  @override
  String fromAccountLine(Object name) {
    return 'From $name';
  }

  @override
  String get trashTitle => 'Trash';

  @override
  String get trashScopeLedger => 'Ledger trash';

  @override
  String get trashScopeItems => 'Items trash';

  @override
  String get trashScopeHealth => 'Health trash';

  @override
  String get trashScopeToday => 'Schedule trash';

  @override
  String get trashEmpty => 'Trash is empty';

  @override
  String get addFirstTxn => 'Add first entry';

  @override
  String trashCount(Object n) {
    return '$n deleted record(s)';
  }

  @override
  String get trashSub =>
      'Deleted records live here and can be restored anytime';

  @override
  String get restore => 'Restore';

  @override
  String get movedToTrash => 'Moved to trash';

  @override
  String selectionCount(num n) {
    return '$n selected';
  }

  @override
  String get selectionAll => 'Select all';

  @override
  String deletedAtLine(Object time) {
    return 'Deleted at $time';
  }

  @override
  String get trashTabDeleted => 'Deleted';

  @override
  String get trashTabConflicts => 'Conflicts';

  @override
  String get conflictEmpty => 'No conflict snapshots';

  @override
  String get conflictSub =>
      'Versions overwritten by sync conflicts are kept here for 30 days and can be restored';

  @override
  String conflictLine(Object loser, Object winner) {
    return 'Version of $loser · overwritten at $winner';
  }

  @override
  String get healthEmpty => 'No visit records yet';

  @override
  String get healthAdd => 'Add visit';

  @override
  String get healthEdit => 'Edit visit';

  @override
  String healthDatePick(Object date) {
    return 'Visit date $date';
  }

  @override
  String get healthOrg => 'Facility';

  @override
  String get healthDepartment => 'Department';

  @override
  String get healthDoctor => 'Doctor';

  @override
  String get healthChiefComplaint => 'Chief complaint';

  @override
  String get healthDiagnosis => 'Diagnosis (as told by doctor)';

  @override
  String get healthTreatment => 'Treatment & prescriptions';

  @override
  String get healthFollowupPick => 'Follow-up date (optional)';

  @override
  String healthFollowupOn(Object date) {
    return 'Follow-up $date';
  }

  @override
  String get healthFollowupClear => 'Clear follow-up date';

  @override
  String get healthNote => 'Note';

  @override
  String get healthVisitFallback => 'Visit';

  @override
  String get healthFollowupGen => 'Create follow-up schedule';

  @override
  String get healthFollowupDone => 'Follow-up schedule created';

  @override
  String healthFollowupSchTitle(Object where) {
    return 'Follow-up: $where';
  }

  @override
  String healthYearLabel(Object y) {
    return '$y';
  }

  @override
  String get healthConsentTitle => 'Enable health records';

  @override
  String get healthConsentAgree => 'Agree & enable';

  @override
  String get healthConsentLater => 'Not now';

  @override
  String get healthConsentP1 =>
      'What is stored: visit records, medication plans and health metrics, all entered by you manually.';

  @override
  String get healthConsentP2 =>
      'Where it is stored: on this device only (locally encrypted); cloud sync of health data always requires end-to-end encryption.';

  @override
  String get healthConsentP3 =>
      'Retention: fully under your control — delete any record or wipe all health data at any time.';

  @override
  String get healthConsentP4 =>
      'Abscondix does not provide medical advice, diagnosis or treatment. This feature is for recording and reminders only.';

  @override
  String get healthTabVisits => 'Visits';

  @override
  String get healthTabMetrics => 'Metrics';

  @override
  String get metricEmpty => 'No metrics yet — add one to filter by type';

  @override
  String get metricAdd => 'Add metric';

  @override
  String get metricTrendTitle => 'Trends';

  @override
  String get metricEdit => 'Edit metric';

  @override
  String metricDatePick(Object date) {
    return 'Measured on $date';
  }

  @override
  String get metricTypeLabel => 'Metric type';

  @override
  String get metricTypeBp => 'Blood pressure';

  @override
  String get metricTypeGlucose => 'Blood glucose';

  @override
  String get metricTypeWeight => 'Weight';

  @override
  String get metricTypeHeight => 'Height';

  @override
  String get metricTypeHr => 'Heart rate';

  @override
  String get metricTypeTemp => 'Temperature';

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
  String get metricValueLabel => 'Value';

  @override
  String get metricValueRequired => 'Value cannot be empty';

  @override
  String get metricValueHint => 'e.g. 120/80 or 65.5';

  @override
  String get metricAll => 'All';

  @override
  String get metricLatest => 'Latest';

  @override
  String get metricEarliest => 'Earliest';

  @override
  String get metricCount => 'Count';

  @override
  String metricCountN(Object n) {
    return '$n entries';
  }

  @override
  String syncWarnBadCipherSkip(Object n) {
    return 'Skipped $n row(s) encrypted with an old key (data from before a key change on the server; unreadable by this device\'s key, ignored)';
  }

  @override
  String get syncWarnGatedStalePush =>
      'New routes (schedules/vault/health) push failed — will recover automatically after the server is upgraded, no action needed';

  @override
  String get syncWarnGatedStalePull =>
      'New routes (schedules/vault/health) pull failed — will recover automatically after the server is upgraded, no action needed';

  @override
  String syncWarnPhotoBlobFailed(Object detail) {
    return 'Photo channel failed: $detail';
  }

  @override
  String syncWarnPhotoBlobDropped(Object n) {
    return 'Photo channel dropped $n blob(s) that failed hash verification';
  }

  @override
  String get healthTabMeds => 'Meds';

  @override
  String get medEmpty => 'No medication plans yet';

  @override
  String get medAdd => 'Add medication';

  @override
  String get medEdit => 'Edit medication';

  @override
  String get medName => 'Medicine';

  @override
  String get medDosage => 'Dosage (e.g. 1 tablet 250mg)';

  @override
  String get medTimes => 'Daily times';

  @override
  String get medAddTime => 'Add time';

  @override
  String medStartPick(Object date) {
    return 'Starts $date';
  }

  @override
  String get medEndPick => 'End date (empty = ongoing)';

  @override
  String medEndsOn(Object date) {
    return 'until $date';
  }

  @override
  String get medEndClear => 'Clear end date';

  @override
  String get medOngoing => 'Ongoing';

  @override
  String get medRemind => 'Remind at times';

  @override
  String get medRemindOn => 'Reminder on';

  @override
  String get healthTabExams => 'Exams';

  @override
  String get examEmpty => 'No exam records yet';

  @override
  String get examAdd => 'Add exam';

  @override
  String get examEdit => 'Edit exam';

  @override
  String examDatePick(Object date) {
    return 'Exam date $date';
  }

  @override
  String get examKind => 'Exam type';

  @override
  String get examKindExam => 'Checkup';

  @override
  String get examKindBlood => 'Blood test';

  @override
  String get examKindImaging => 'Imaging';

  @override
  String get examKindOther => 'Other';

  @override
  String get examOrg => 'Facility';

  @override
  String get examItems => 'Items & results (one per line)';

  @override
  String get examConclusion => 'Conclusion';

  @override
  String examPhotoN(Object n) {
    return '$n photo(s)';
  }

  @override
  String exportRowsN(Object n) {
    return '$n rows';
  }

  @override
  String get photoImageFilter => 'Images';

  @override
  String get photoSourceTakeCamera => 'Take photo';

  @override
  String get photoSourceFromGallery => 'Choose from library';

  @override
  String get photoSourceTitle => 'Add photo';

  @override
  String get kitTitle => 'Emergency kit';

  @override
  String get kitIntro =>
      'Pre-package important data for a trusted contact to receive if an accident ever leaves you unable to access your account. Requests trigger a waiting period; you can veto anytime, and your normal usage automatically postpones the release. Packages are end-to-end encrypted — the server cannot decrypt them.';

  @override
  String get kitWaitDays => 'Waiting period';

  @override
  String get kitWaitDaysCustom => 'Custom days';

  @override
  String kitWaitDaysInvalid(Object min, Object max) {
    return 'Custom waiting period must be $min-$max days';
  }

  @override
  String kitMaterialBody(Object url, Object code) {
    return 'Abscondix Emergency Kit claim material\nClaim link: $url\nClaim code: $code\nOpen the link and enter the code (after the waiting period).';
  }

  @override
  String get kitWaitDaysHint =>
      'Contacts must wait N days after requesting; any time you open the app postpones it.';

  @override
  String get kitDaysUnit => 'days';

  @override
  String get kitDomains => 'Package scope';

  @override
  String get kitVaultPick =>
      'Vault entries (off by default; contacts will hold those credentials in plaintext permanently)';

  @override
  String get kitVaultEmpty => 'No vault entries yet';

  @override
  String get kitNote => 'Message';

  @override
  String get kitNoteHint => 'Notes for your contacts (optional)';

  @override
  String get kitContacts => 'Contacts (1-3, each with own tier)';

  @override
  String get kitAddContact => 'Add contact';

  @override
  String get kitClaimCode => 'Claim code';

  @override
  String get kitRegenerate => 'Regenerate';

  @override
  String get kitSave => 'Pack & save';

  @override
  String get kitSavedTitle => 'Packed — deliver claim materials now';

  @override
  String get kitClaimMaterialHint =>
      'Deliver the claim materials (claim link + claim code) to contacts out-of-band; opening the link and entering the code is all it takes (after the waiting period). The code can be regenerated when editing a contact — keep the latest materials safe.';

  @override
  String get kitSlotLabel => 'Slot';

  @override
  String get kitMaterialCopied => 'Delivered, close';

  @override
  String get kitErrNoContact => 'Add at least one contact';

  @override
  String get kitErrNoContent => 'Select at least one scope or vault entry';

  @override
  String get kitStatusTitle => 'Kit status';

  @override
  String get kitBlobSize => 'Package size';

  @override
  String get kitUpdatedAt => 'Updated';

  @override
  String get kitRequests => 'Access requests';

  @override
  String get kitNoRequests => 'No pending requests';

  @override
  String get kitRequestedAt => 'Requested';

  @override
  String get kitReadyAt => 'Releases';

  @override
  String get kitVeto => 'Veto';

  @override
  String get kitVetoDone => 'Request vetoed';

  @override
  String get kitVetoFail => 'Veto failed, retry';

  @override
  String get kitClaimMaterialTitle => 'Claim materials';

  @override
  String get kitMaterialsLocked => 'Vault locked — materials unavailable';

  @override
  String get kitLoadFail =>
      'Failed to load emergency kit data (network or server unavailable)';

  @override
  String get kitRepack => 'Repack';

  @override
  String get kitDelete => 'Delete kit';

  @override
  String get kitConfirmDelete =>
      'Contacts will no longer be able to claim (already claimed content cannot be revoked). Delete?';

  @override
  String get kitDeleted => 'Kit deleted';

  @override
  String get kitDeleteFail => 'Delete failed, retry';

  @override
  String get kitShareButton => 'Share / Save image';

  @override
  String get kitCopyButton => 'Copy text';

  @override
  String get kitCopiedDone => 'Claim materials copied';

  @override
  String get kitShareUnsupported =>
      'System share unavailable here — use Copy text';

  @override
  String get kitContentTitle => 'Package contents';

  @override
  String get kitRowsUnit => 'rows';

  @override
  String get kitVaultPickShort => 'Vault';

  @override
  String get kitFilesSection => 'Package files (shared by all kits)';

  @override
  String get kitFilesEmpty =>
      'Attach arbitrary files such as wills or contracts — stored encrypted; recipients get the originals in files/ after claiming';

  @override
  String get kitFilesAdd => 'Add files';

  @override
  String get kitContentHint =>
      'Live counts of your library; auto-repack keeps the package in sync (renames, additions, deletions, photos all trigger).';

  @override
  String get kitAddNew => 'New emergency kit';

  @override
  String get visitEmptyLight => 'No visits yet (exam records below)';

  @override
  String get kitEmptyHint =>
      'No emergency kits yet — tap + at the bottom right to create your first';

  @override
  String get kitLimitHint => 'Emergency kit limit reached';

  @override
  String get kitContactsUnit => 'contacts';

  @override
  String kitPendingN(Object n, Object date) {
    return '$n pending request(s) (earliest $date)';
  }

  @override
  String get kitConfigure => 'Set up emergency kit';

  @override
  String get kitEdit => 'Edit';

  @override
  String get kitRepacked => 'Repacked';

  @override
  String get kitUnlockToView => 'Unlock to view';

  @override
  String get kitUnlockPassphraseLabel => 'Master passphrase';

  @override
  String get kitUnlocked => 'Unlocked';

  @override
  String get kitUnlockFail => 'Wrong passphrase or unlock failed';

  @override
  String get kitClaimedOn => 'claimed on';

  @override
  String get kitVetoedOn => 'vetoed on';

  @override
  String get receiptScanTooltip => 'Scan receipt to add transaction';

  @override
  String get receiptScanBtn => 'Scan receipt';

  @override
  String get regNickLabel => 'Nickname';

  @override
  String get regAvatarLabel => 'Avatar';

  @override
  String get accProfileEntry => 'Nickname & avatar';

  @override
  String get accProfileRefreshServer => 'Refresh profile from server';

  @override
  String get accProfileRefreshConfirm =>
      'This only deletes the local profile cache and re-pulls nickname/avatar from the server. Other data is untouched. Continue?';

  @override
  String get accProfileRefreshDone => 'Profile refreshed from server';

  @override
  String get accProfileRefreshMissing =>
      'No profile on the server; save it on another device first';

  @override
  String get accProfileSaved => 'Profile updated';

  @override
  String get accProfileNeedName => 'Nickname cannot be empty';

  @override
  String get layoutEditEntry => 'Edit layout';

  @override
  String get avatarNotImage => 'Not a valid image, please pick another';

  @override
  String get storageUsageTitle => 'Storage (device / cloud)';

  @override
  String get storageLabelRecords => 'Encrypted records';

  @override
  String get storageLabelFiles => 'Files';

  @override
  String get storageLabelBackup => 'Backups';

  @override
  String get storageLabelSpace => 'Space used';

  @override
  String get storagePieTitle => 'Cloud storage breakdown';

  @override
  String get storageCountHint =>
      'Counts include trash pending cleanup; cloud totals are account-wide (all devices)';

  @override
  String get noteTitle => 'Quick note';

  @override
  String get noteFieldTitle => 'Title (optional)';

  @override
  String get noteFieldContent => 'Content';

  @override
  String get noteEmpty => 'No notes yet — tap + to write one';

  @override
  String get dataAddMedia => 'Photo / video / audio / file';

  @override
  String get dataAddVault => 'Password / ID / bank card…';

  @override
  String get dataAddPlace => 'Place';

  @override
  String get dataCatPhoto => 'Photos';

  @override
  String get dataCatVideo => 'Videos';

  @override
  String get dataCatAudio => 'Audio';

  @override
  String get dataCatFile => 'Files';

  @override
  String get dataCatPlace => 'Places';

  @override
  String get dataCatAdd => 'Add';

  @override
  String get dataCatOrderEdit => 'Library category order';

  @override
  String get vaultBoxEmpty =>
      'Vault is empty — pick entries from tabs to lock them here';

  @override
  String get vaultBoxMoveOut => 'Move out of vault';

  @override
  String get vaultBoxPickTitle => 'Pick an entry to move into vault';

  @override
  String get dataEmptyTitle => 'Your library is empty';

  @override
  String get dataEmptyHint =>
      'Photos, passwords, IDs, bank cards, places, notes… store them here; move items into the vault for extra protection.';

  @override
  String get singleTabTitle => 'Already open in another tab';

  @override
  String get singleTabBody =>
      'For data safety, only one tab per browser is supported. Please return to the open tab; after closing it, refresh this page to open here.';

  @override
  String get storageTotalUsed => 'Total used';

  @override
  String get storageUnlimited => 'unlimited';

  @override
  String get storageCloudUnavailable =>
      'Cloud usage needs a signed-in account (older servers unsupported)';

  @override
  String get receiptScanEmpty => 'No receipt text recognized';

  @override
  String get receiptScanNoAmount =>
      'Amount not recognized, please fill in manually';

  @override
  String get bellStyleTitle => 'Bell sound';

  @override
  String get bellStyleMarimba => 'Marimba (default)';

  @override
  String get bellStyleAlarm => 'Crescendo alarm';

  @override
  String get bellStyleAscending => 'Bright ascending';

  @override
  String get bellStyleBouncy => 'Bouncy staccato';

  @override
  String get bellStyleDuet => 'Marimba duet';

  @override
  String get bellStyleLullaby => 'Gentle kalimba';

  @override
  String get ocrTurnToText => 'To text';

  @override
  String get ocrResultTitle => 'Recognized text';

  @override
  String get ocrWriteIn => 'Write to record';

  @override
  String get ocrCopy => 'Copy';

  @override
  String get ocrEmpty => 'No text recognized';

  @override
  String get ocrFailed => 'Recognition failed; retry or enter manually';

  @override
  String get ocrNotSupported =>
      'Text recognition is not supported on this device';

  @override
  String get ocrFbLink => 'Inaccurate? Help us improve';

  @override
  String get ocrFbDialogTitle => 'Help improve recognition';

  @override
  String get ocrFbDialogBody =>
      'The feedback email is read by our support team; attached receipt photos are used solely to improve the recognition algorithm. You can review or remove attachments in your mail app before sending. Recognition content is never uploaded automatically — only emails you send yourself leave your device.';

  @override
  String get ocrFbGo => 'Continue';

  @override
  String get ocrFbMailSubject => '[OCR] Recognition quality feedback';

  @override
  String ocrFbMailBody(Object platform, Object version) {
    return 'Please describe the recognition issue (document type, what was wrong):\n\n\nPlease attach the original document photo (add it in your mail app) — used solely to improve the recognition algorithm.\n\n—\nApp version: $version\nPlatform: $platform';
  }

  @override
  String get groupSectionTitle => 'Family sharing';

  @override
  String get groupPageTitle => 'Family sharing';

  @override
  String get groupEmpty => 'No family groups yet';

  @override
  String get groupCreate => 'Create family group';

  @override
  String get groupCreateHint => 'Group name (e.g. Our home)';

  @override
  String get groupJoin => 'Join family group';

  @override
  String get groupJoinHint => 'Enter invite code';

  @override
  String get groupRoleReadwrite => 'Read & write';

  @override
  String get groupRoleReadonly => 'Read only';

  @override
  String get groupMembersTitle => 'Members';

  @override
  String get groupInvite => 'Invite member';

  @override
  String get groupInviteTitle => 'Invite member';

  @override
  String get groupInviteHint =>
      'Send this code or QR to your family. One-time, valid 7 days.';

  @override
  String get groupInviteRoleLabel => 'New member permission';

  @override
  String get groupCopyCode => 'Copy code';

  @override
  String get groupCopied => 'Copied';

  @override
  String get groupCreated => 'Family group created';

  @override
  String get groupJoined => 'Joined family group';

  @override
  String get groupLeave => 'Leave group';

  @override
  String get groupLeaveConfirm =>
      'You will no longer see this group\'s shared data.';

  @override
  String get groupDissolve => 'Dissolve group';

  @override
  String get groupDissolveConfirm =>
      'All members will lose access to this group\'s shared data, irreversibly.';

  @override
  String get groupRemoveMember => 'Remove member';

  @override
  String get groupRemoveConfirm =>
      'The member will no longer see the shared data.';

  @override
  String get groupMakeReadwrite => 'Set read & write';

  @override
  String get groupMakeReadonly => 'Set read only';

  @override
  String get groupMeSuffix => ' (me)';

  @override
  String get groupOwnerBadge => 'Owner';

  @override
  String get bookShare => 'Share to family group';

  @override
  String get bookSharedTooltip => 'Shared with family';

  @override
  String get ledgerPickBook => 'Choose book';

  @override
  String get ledgerMyBooks => 'My books';

  @override
  String get ledgerFamilyBooks => 'Family books';

  @override
  String get groupInvitesManage => 'Manage invites';

  @override
  String get groupInviteRevoke => 'Revoke';

  @override
  String get groupInviteRevokeConfirm =>
      'This invite code will be invalidated immediately.';

  @override
  String get groupInviteNone => 'No active invites';

  @override
  String groupInviteUsed(Object used, Object max) {
    return 'Used $used/$max';
  }

  @override
  String get groupRotating => 'Rotating shared key…';

  @override
  String get groupRotatedDone => 'Shared key rotated';

  @override
  String groupRotateFailed(Object error) {
    return 'Key rotation failed: $error';
  }

  @override
  String get groupShareScope => 'Shared scope';

  @override
  String get shareTreeEmpty => 'Nothing here yet';

  @override
  String get shareRowInheritedTooltip =>
      'Covered by a parent sharing scope (domain/category) — unshare the parent first to adjust this entry';

  @override
  String get shareTreeRecentLimit => 'Showing the latest 50 entries only';

  @override
  String get groupJoinOpenTitle => 'Allow new members to join';

  @override
  String get groupJoinOpenSub =>
      'When off, all invite codes are suspended; existing members are unaffected';

  @override
  String get inviteStatusActive => 'Active';

  @override
  String get inviteStatusUsed => 'Fully used';

  @override
  String get inviteStatusExpired => 'Expired';

  @override
  String get inviteStatusRevoked => 'Revoked';

  @override
  String get groupRoleReadwriteSub =>
      'Can add records, edit and share their own content';

  @override
  String get groupRoleReadonlySub => 'View shared content only';

  @override
  String get groupScanJoin => 'Scan to join';

  @override
  String get inviteShowQr => 'Show QR code';

  @override
  String get groupMembersLoadError =>
      'Failed to load members — if you were removed from this group, local copies are for reference only (clear them in Data management)';

  @override
  String get regModeInvite => 'Invite code';

  @override
  String get regEmail => 'Email';

  @override
  String get regSendCode => 'Send code';

  @override
  String get regModeOpen => 'Open sign-up';

  @override
  String get regVCodeLabel => 'Email code';

  @override
  String get regOpenModeHint =>
      'Code sent. Enter the code you received to finish registration; failures show the server reason (window closed / quota full).';

  @override
  String get accRegisterBody =>
      'Server URL + invite code (a one-time code issued by the admin) + set a master password. Auto-configures sync and encryption in one go.';

  @override
  String get regSubmit => 'Register';

  @override
  String get regDoneTitle => 'Registered — sync configured';

  @override
  String regDoneUser(Object id) {
    return 'User ID: $id';
  }

  @override
  String get regDoneNext =>
      'Token saved (copy above; retrieve later via Manage → Account → Pairing code settings). Encryption is enabled and the first sync is done — nothing else to do.';

  @override
  String get regDoneNextV2 =>
      'Password set, encryption enabled, first sync complete.\n\nTo sign in on another device, generate a pairing code in My Devices.';

  @override
  String get regSwitchTitle => 'Switch account? Local data exists';

  @override
  String get regSwitchBody =>
      'This device still holds the current account\'s data and keys. Switching now would push that data to the new account on next sync. Recommended: wipe local data (server copy of the old account is untouched), then set a new master passphrase and sync.';

  @override
  String get regSwitchWipe => 'Wipe & switch';

  @override
  String get accRegister => 'Register new account';

  @override
  String get accCodeHint =>
      'One-time invite code issued by the admin in the management console — used to create a new account';

  @override
  String get accNewPassHint =>
      'Min 8 chars; encrypts your data — reset with the recovery code if lost';

  @override
  String get accFieldUrl => 'Server URL';

  @override
  String get accFieldInviteCode => 'Invite code';

  @override
  String get accFieldToken => 'Account token';

  @override
  String get accFieldMasterPass => 'Master password';

  @override
  String get accScanLogin => 'Scan to log in';

  @override
  String get accPairGenerate => 'Sign in on Web (pairing code)';

  @override
  String get accPairLoginWeb => 'Sign in with pairing code';

  @override
  String get accPairCodeLogin => 'Sign in';

  @override
  String get accPairCodeLabel => 'Pairing code';

  @override
  String get accPairCodeHint =>
      'Generate an 8-digit code on a signed-in phone. Valid for 10 minutes, single use.';

  @override
  String get accPairLoginBody =>
      'Enter the pairing code from your phone and the master passphrase. The pairing code only exchanges for a session token; data still requires the master passphrase to decrypt. Local data of the current account will be wiped (server untouched), then the account is restored.';

  @override
  String get accPairCodeTitle => 'Web pairing code';

  @override
  String accPairCodeExpires(Object time) {
    return 'Valid until $time';
  }

  @override
  String get accPairCodeCopy => 'Copy';

  @override
  String get accPairCodeCopied => 'Pairing code copied';

  @override
  String get accPairCodeRefresh => 'Refresh code';

  @override
  String get accPairCodeInvalid => 'Invalid pairing code; generate a new one';

  @override
  String get accPairCodeExpired =>
      'Pairing code expired; refresh and try again';

  @override
  String get accPairLocked => 'Too many attempts. Try again in 15 minutes.';

  @override
  String get accNeedFields => 'Fill in all fields (passphrase ≥ 8 chars)';

  @override
  String get accLoginTitle => 'Sign in';

  @override
  String get accLoginNeedFields => 'Please fill all fields';

  @override
  String get accLoginBody =>
      'Enter master password to sign in (credentials from QR)';

  @override
  String accResendIn(Object s) {
    return 'Resend in ${s}s';
  }

  @override
  String accCodeSent(Object delivery) {
    return 'Code sent ($delivery)';
  }

  @override
  String get accSwitch => 'Switch account';

  @override
  String get devicesPairCodeExpires => 'Valid until';

  @override
  String get accAddDevice => 'Add device';

  @override
  String get devicesTitle => 'My devices';

  @override
  String get devicesEmpty =>
      'No paired devices (this device has not signed in via a pairing code, or the server is outdated)';

  @override
  String devicesLoadFail(Object e) {
    return 'Load failed: $e';
  }

  @override
  String get devicesUnsupported =>
      'Server version is too old; device management is not supported';

  @override
  String get deviceCurrent => 'Current';

  @override
  String deviceLastUsed(Object t) {
    return 'Last active: $t';
  }

  @override
  String get deviceRevoke => 'Revoke';

  @override
  String get deviceRevokeTitle => 'Revoke device session';

  @override
  String get deviceRevokeBody =>
      'After revoking, sync on this device stops immediately; its local data (photos and keys included) will be erased automatically the next time it comes online (irreversible). The device must come online for the erase to run.';

  @override
  String get deviceRevokeCurrentBody =>
      'This is the CURRENT device! After revoking, sync stops and ALL local data (photos and keys included) will be erased the next time it comes online (irreversible). Make sure nothing local is still needed.';

  @override
  String get deviceRevoked => 'Device revoked';

  @override
  String get deviceRevokeCurrentDone =>
      'Current device revoked — local data will be erased on next online sync; re-pair to continue';

  @override
  String get syncLocked =>
      'Locked — unlock with your master passphrase to resume syncing';

  @override
  String get syncSessionRevoked =>
      'This device was remotely revoked — local data has been erased; re-pair or sign in again';

  @override
  String get accRecoverTitle => 'Recover sync token';

  @override
  String get accRecoverBody =>
      'Recover your sync token via a code sent to your bound email (old token is revoked; data still requires your master passphrase)';

  @override
  String get accRecoverSendCode => 'Send code';

  @override
  String get accRecoverCodeHint => 'Enter the 6-digit code from your email';

  @override
  String get accRecoverCodeSent => 'Code sent (if that email has an account)';

  @override
  String get accRecoverSubmit => 'Verify & reissue';

  @override
  String get accRecoverDone =>
      'New token issued — enter your master passphrase in the next step';

  @override
  String get accEmailLoginWrongPass => 'Incorrect password, please try again';

  @override
  String get accEmailLoginTitle => 'Sign in via email';

  @override
  String get accEmailLoginSend => 'Send pairing code';

  @override
  String get accEmailLoginBody =>
      'Enter your bound email; a pairing code will be sent (valid for 10 minutes)';

  @override
  String get accEmailLoginCodeSent =>
      'Pairing code sent; please check your inbox';

  @override
  String get accEmailLoginCodeHint =>
      'Pairing code from email (valid for 10 minutes)';

  @override
  String get accEmailLoginStep2Body =>
      'Enter the pairing code from your email and your master password';

  @override
  String get accLoginDone => 'Signed in';

  @override
  String get accRecoverEntry => 'Recover token';

  @override
  String get accSwitchBody =>
      'Local data of the current account will be wiped (server untouched); then configure the new account, restore its key with the master passphrase and sync.';

  @override
  String get accSwitchTokenHint =>
      'The account\'s token: shown once at registration, copyable via \"Pairing code settings\" on the old device, or brought in by scanning its migration QR';

  @override
  String get accSwitchPassHint => 'Master passphrase of that account';

  @override
  String get accSwitchDone => 'Account switched and encryption restored';

  @override
  String get accDelete => 'Delete account';

  @override
  String get accDeletePassHint => 'Enter current master passphrase to verify';

  @override
  String get accDeleteWrongPass => 'Wrong master passphrase';

  @override
  String get accDeleteWarning =>
      'WARNING: ① ALL data of this account on the server (sync data / photos / backups / shared groups) will be permanently deleted; ② purchased entitlements (tier, term) are reset to zero, non-recoverable; ③ local data & config wiped too. Delete anyway?';

  @override
  String get accDeleteNoConfig => 'No account configured on this device';

  @override
  String get accDeleteDone => 'Account deleted; device reset to fresh state';

  @override
  String get accLock => 'Lock';

  @override
  String get accSignOutDone =>
      'Signed out: local data on this device has been wiped';

  @override
  String get wipeLocalConfirmNew =>
      'Wipes ALL local data and config, restoring fresh-install state. Server data is untouched. Continue?';

  @override
  String get gateSwitchRecover => 'Recover with account token (switch account)';

  @override
  String get gateSwitchRecoverHint =>
      'Have your account token & master password? Restore this device from the server directly — no reset needed.';

  @override
  String get gateNoRecoveryHint =>
      'No recoverable key on this device (local envelope and server config both missing); the passphrase cannot unlock.';

  @override
  String get gateResetTitle => 'Reset device';

  @override
  String get gateResetBody =>
      'Wipes all local data & config back to fresh install (server untouched). This is the only way out. Reset?';

  @override
  String get subCloudBackup => 'Cloud Backup';

  @override
  String get accBadToken =>
      'Invalid token or server unreachable; check the server URL and the account token';

  @override
  String get accAdminTokenRejected =>
      'That is the admin token (SYNC_TOKEN) and cannot log in as an account — use a user token (from console/registration)';

  @override
  String get quickCaptureTxn => 'Add record';

  @override
  String get quickCaptureItem => 'Add item';

  @override
  String get quickCaptureVault => 'Add vault entry';

  @override
  String get placeFavAdd => 'Add place';

  @override
  String get clNew => 'New list';

  @override
  String get shareTreeOwnerScoped => 'Shared by owner';

  @override
  String get quickCaptureSchedule => 'Add schedule';

  @override
  String get quickCaptureHealthVisit => 'Visit';

  @override
  String get quickCaptureHealthMetric => 'Metric';

  @override
  String get quickCaptureHealthMed => 'Medication';

  @override
  String get quickCaptureHealthExam => 'Exam';

  @override
  String get segBasic => 'Basics';

  @override
  String get segDetail => 'Details';

  @override
  String get segExtra => 'More';

  @override
  String get segLink => 'Linked & reminders';

  @override
  String get emptyTasksHint =>
      'This task card disappears once you have your first record';

  @override
  String get importBillTask => 'Import bills';

  @override
  String get accStatusTitle => 'Account status';

  @override
  String get accAccountManage => 'Account management';

  @override
  String get errAccNameEmpty => 'Account name is required';

  @override
  String get errAccKindUnknown => 'Unknown account type';

  @override
  String get errAccCurrencyUnknown => 'Unknown currency (common set)';

  @override
  String get errAccNotFound => 'Account not found or deleted';

  @override
  String get errAccTransferSame => 'Transfer accounts must differ';

  @override
  String get errAccAmountPositive => 'Amount must be positive';

  @override
  String get errAccToAmountPositive => 'Received amount must be positive';

  @override
  String get errTxnKindInvalid => 'Must be expense|income';

  @override
  String get errTxnAmountPositiveInt =>
      'Amount must be a positive integer (cents)';

  @override
  String get errTxnRefMissing => 'Book/category is required';

  @override
  String get errBookNameEmpty => 'Book name is required';

  @override
  String get errCatNameEmpty => 'Category name is required';

  @override
  String get errCatKindInvalid => 'Category kind must be expense|income';

  @override
  String get errShareConflictAncestor =>
      'This item is covered by a higher-level share scope (domain/category) — remove the higher-level share first';

  @override
  String get errHibpKeyInvalid =>
      'HIBP API key is invalid (check subscription and key)';

  @override
  String get errHibpRateLimited => 'HIBP rate limited — try again later';

  @override
  String errHibpQueryFailed(Object status) {
    return 'Breach lookup failed (HTTP $status)';
  }

  @override
  String errHibpPasswordCheckFailed(Object status) {
    return 'Password check failed (HTTP $status)';
  }

  @override
  String get errHibpEmailInvalid => 'Invalid email format';

  @override
  String errKitContactsRange(Object max) {
    return 'Contacts must be between 1 and $max';
  }

  @override
  String get errKitSlotDuplicate =>
      'Duplicate contact slots — adjust and retry';

  @override
  String get errKitConfigUnavailable =>
      'Local config unavailable (key locked or not configured)';

  @override
  String get errFcDirectionUnknown => 'Direction must be expense|income';

  @override
  String get errFcAmountPositive => 'Amount must be a positive integer (cents)';

  @override
  String get errFcDateFormat => 'Date must be yyyy-MM-dd';

  @override
  String get errFcRepeatUnknown => 'Unknown repeat';

  @override
  String get errFcUntilFormat => 'Repeat-until must be yyyy-MM-dd';

  @override
  String get errFcUntilBeforeDate =>
      'Repeat-until cannot be earlier than the expected date';

  @override
  String get errFcCertaintyUnknown => 'Unknown certainty level';

  @override
  String get trashDomainForecast => 'Budget';

  @override
  String get ledgerSegBudget => 'Budget';

  @override
  String get quickCaptureForecast => 'Add forecast';

  @override
  String get fcHint =>
      'Forecasts are estimates only and may differ from actual results; they are never auto-recorded as transactions.';

  @override
  String get fcPeriodTitle => 'Expected this period';

  @override
  String get fcExpectedNet => 'Expected net';

  @override
  String get fcProjectionTitle => 'Balance projection';

  @override
  String get fcScenarioConservative => 'Conservative';

  @override
  String get fcScenarioNeutral => 'Neutral';

  @override
  String get fcScenarioOptimistic => 'Optimistic';

  @override
  String fcLowestAt(Object date, Object amount) {
    return 'Lowest $date · $amount';
  }

  @override
  String fcShortfall(Object date, Object amount) {
    return 'Projected shortfall of $amount on $date — committed outflows may exceed your balance';
  }

  @override
  String fcHorizonDays(Object n) {
    return 'Next $n days';
  }

  @override
  String get fcGroupExpired => 'Expired';

  @override
  String fcGroupSoonDays(Object n) {
    return 'Next $n days';
  }

  @override
  String get fcGroupPeriod => 'This period';

  @override
  String get fcGroupLater => 'Later';

  @override
  String get fcCertaintyCommitted => 'Fixed';

  @override
  String get fcCertaintyLikely => 'Likely';

  @override
  String get fcCertaintyPossible => 'Possible';

  @override
  String get fcRepeatNone => 'Once';

  @override
  String get fcRepeatWeekly => 'Weekly';

  @override
  String get fcRepeatMonthly => 'Monthly';

  @override
  String get fcRepeatQuarterly => 'Quarterly';

  @override
  String get fcRepeatYearly => 'Yearly';

  @override
  String get fcFormNew => 'New forecast';

  @override
  String get fcFormEdit => 'Edit forecast';

  @override
  String get fcFieldAmount => 'Amount (yuan)';

  @override
  String get fcFieldCategory => 'Category';

  @override
  String get fcCategoryUnset => 'Unclassified';

  @override
  String get fcFieldExpectedDate => 'Expected date';

  @override
  String get fcFieldRepeat => 'Repeat';

  @override
  String get fcFieldRepeatUntil => 'Repeat until';

  @override
  String get fcRepeatUntilUnset => 'No end date';

  @override
  String get fcFieldCertainty => 'Certainty';

  @override
  String get fcFieldAccount => 'Account';

  @override
  String get fcAccountUnset => 'Unspecified';

  @override
  String get fcFieldNote => 'Note';

  @override
  String get fcAmountInvalid => 'Amount must be a positive number';

  @override
  String get fcFixedHint =>
      'Fixed expenses usually recur monthly — a monthly repeat fits best';

  @override
  String get fcDeleteTitle => 'Delete forecast';

  @override
  String get fcDeleteConfirm =>
      'It will be moved to trash and can be restored anytime.';

  @override
  String get fcDetailTitle => 'Forecast detail';

  @override
  String get fcNextOccurrence => 'Next occurrence';

  @override
  String get fcRecordNow => 'Record now';

  @override
  String get fcRecordHint =>
      'Prefills the transaction form — nothing is recorded until you confirm.';

  @override
  String get fcEmpty =>
      'No forecasts yet. Tap + to add rent, salary, bonus and more.';

  @override
  String get fcPurge => 'Clear expired';

  @override
  String fcPurgeDone(Object n) {
    return 'Cleared $n';
  }

  @override
  String get fcPurgeNone => 'Nothing expired';

  @override
  String get fcExpiredTag => 'Expired (not recorded)';

  @override
  String get errVisitDateFormat => 'Visit date must be yyyy-MM-dd';

  @override
  String get errVisitFollowupDateFormat => 'Follow-up date must be yyyy-MM-dd';

  @override
  String get errMetricDateFormat => 'Measure date must be yyyy-MM-dd';

  @override
  String get errMetricTypeEmpty => 'Metric type is required';

  @override
  String get errMetricValueEmpty => 'Value is required';

  @override
  String errMedTimesCount(Object max) {
    return 'Daily times must be 1~$max';
  }

  @override
  String get errMedTimeFormat => 'Time must be HH:mm';

  @override
  String get errMedStartDateFormat => 'Start date must be yyyy-MM-dd';

  @override
  String get errMedEndDateFormat => 'End date must be yyyy-MM-dd';

  @override
  String get errMedEndBeforeStart => 'End date cannot be before start date';

  @override
  String get errExamDateFormat => 'Exam date must be yyyy-MM-dd';

  @override
  String get errExamKindEmpty => 'Exam kind is required';

  @override
  String get errItemKindEmpty => 'Kind is required';

  @override
  String get errItemRefEmpty => 'Item is required';

  @override
  String get errItemNameEmpty => 'Item name is required';

  @override
  String get errItemCategoryEmpty => 'Category is required';

  @override
  String get errItemQuantityMin => 'Quantity must be ≥ 1';

  @override
  String get errItemReturnDaysMin => 'Return/trial days must be ≥ 1';

  @override
  String get errItemStatusEmpty => 'Status is required';

  @override
  String get errItemNotFound => 'Item not found or deleted';

  @override
  String get errEventTypeEmpty => 'Event type is required';

  @override
  String get errEventDateFormat => 'Date must be yyyy-MM-dd';

  @override
  String get errEventReturnDateFormat =>
      'Expected return date must be yyyy-MM-dd';

  @override
  String get errIcatNameEmpty => 'Category name is required';

  @override
  String get errIcatKindEmpty => 'Kind is required';

  @override
  String get errSchTitleEmpty => 'Title is required';

  @override
  String get errSchDateFormat => 'Date must be yyyy-MM-dd';

  @override
  String get errSchTimeFormat => 'Time must be HH:mm';

  @override
  String get errSchKindUnknown => 'Unknown type';

  @override
  String get errSchRepeatUnknown => 'Unknown repeat';

  @override
  String get errVltSiteEmpty => 'Name is required';

  @override
  String get errVltUserEmpty => 'Account is required';

  @override
  String get errVltSecretEmpty => 'Secret/number is required';

  @override
  String get errVltTypeUnknown => 'Unknown entry type';

  @override
  String get errVltTotpBase32 => 'TOTP secret must be Base32';

  @override
  String get errMkPassSet =>
      'Master passphrase already set (use Change passphrase)';

  @override
  String get errMkPassUnset => 'Master passphrase not set yet';

  @override
  String get errMkUnavailable =>
      'Encryption not ready — restore with master passphrase';

  @override
  String get errGkInviteBad => 'Invite code incorrect or envelope damaged';

  @override
  String get errGkEnvelopeBad =>
      'Group envelope failed to open (key mismatch or not a recipient)';

  @override
  String get errGkContentBad => 'Group envelope content invalid';

  @override
  String get errCbKeyUnavailable =>
      'Encryption not ready (restore with passphrase first)';

  @override
  String get errCbFormatBad => 'Backup content format mismatch';

  @override
  String get errNetUnreachable =>
      'Cannot reach the server. Check your network connection and the server address. If this keeps failing right after installing the app, allow it network access in system settings (Wireless Data / Local Network) and try again.';

  @override
  String get errMedNameEmpty => 'Medication name is required';

  @override
  String get errMemberNameEmpty => 'Member name cannot be empty';

  @override
  String get errGkPhotoFekFail =>
      'Photo key unwrap failed (local key mismatch) — restore keys before sharing';

  @override
  String get errSyncNotConfigured =>
      'Please configure the server address and token first';

  @override
  String get errE2eeAlreadyEnabled =>
      'E2EE is already enabled on the server — tap \"Unlock with master passphrase\" and enter the original passphrase. Re-enabling would generate a new key and make old data undecryptable';

  @override
  String get errE2eeLocalDataNoEnvelope =>
      'This device holds data encrypted with an old key, but the server has no matching key envelope. Re-enabling would make this data permanently undecryptable. Connect to the original server to restore the key (switch account and enter the original passphrase), or choose \"Wipe local data\" to discard it';

  @override
  String get errE2eeOtherDeviceEnabled =>
      'Another device enabled E2EE first. Tap \"Unlock with master passphrase\" and use the original passphrase — re-enabling would make old data undecryptable';

  @override
  String get errE2eeEnvelopeMissing =>
      'No key envelope on the server (enable it on the original device first)';

  @override
  String get errE2eeEnvelopeIncomplete =>
      'Server key envelope is incomplete (missing wrapped_dek)';

  @override
  String get errE2eeRecoveryUnsupported =>
      'Server version does not support recovery codes — upgrade the server first';

  @override
  String get errE2eeRecoveryEnvelopeMissing =>
      'No recovery code envelope on the server (generate one on the original device first)';

  @override
  String get errE2eeRecoveryEnvelopeIncomplete =>
      'Server recovery envelope is incomplete (missing wrapped_dek)';

  @override
  String get errE2eeNoLocalRecoveryEnvelope =>
      'No recovery code envelope on this device';

  @override
  String get errE2eeKeyMismatchServer =>
      'The local key does not match the server envelope and the passphrase cannot decrypt it. The old local key is now disabled; unlock with the server\\u2019s current master passphrase or use a recovery code';

  @override
  String get errE2eePassWrong =>
      'Incorrect passphrase (the server envelope was also tried). If you recently changed the passphrase on another device, enter the latest one; if it still fails, check the network and retry';

  @override
  String get errE2eeLockedHint =>
      'Locked — enter the master passphrase to unlock and sync automatically';

  @override
  String get errE2eeDecryptMismatch =>
      'Decryption failed: local key does not match server ciphertext — on a new device or after reinstall, use \"Unlock with master passphrase\" to restore the key';

  @override
  String get errGroupKeyEnvelopeMissing =>
      'This device is missing the group key envelope — rejoin with an invite code';

  @override
  String errGroupMemberKeysMissing(String count) {
    return 'Member identity public keys missing ($count) — rotation aborted';
  }

  @override
  String get errGroupMemberKeysUnavailable =>
      'Cannot fetch member identity public keys — rotation unavailable';

  @override
  String get errGroupInviteEnvelopeMissing =>
      'The invitation is missing its key envelope';

  @override
  String get errGroupKeyNotReady =>
      'Joined the group, but the group key is not ready yet';

  @override
  String get errGroupKeyUnavailable =>
      'Group key unavailable — please re-enter the group';

  @override
  String get errSubCategoryCreateFailed => 'Failed to create category';

  @override
  String get errGkInviteNoEnvelope =>
      'Invite has no key envelope — ask the group owner to create a new invite';

  @override
  String get errGkJoinKeysPending =>
      'Joined the group, but its key is not ready yet — retry sync, or ask the owner to rotate and re-invite';

  @override
  String get errGkRotateMembersMissing =>
      'Some members have no identity public key; rotation aborted — ask them to finish key setup first';

  @override
  String get forgetTitle => 'Forget Notes';

  @override
  String get forgetLocalOnly => 'This device only';

  @override
  String get forgetHint => 'Jot it down — it burns when due…';

  @override
  String get forgetAdd => 'Jot (default TTL)';

  @override
  String get forgetOptions => 'Note options';

  @override
  String get forgetDirectionLabel => 'Direction';

  @override
  String get forgetDirNone => 'None';

  @override
  String get forgetDirOut => 'Lent out';

  @override
  String get forgetDirIn => 'Borrowed';

  @override
  String get forgetAmountLabel => 'Amount (optional)';

  @override
  String get forgetAmountInvalid => 'Invalid amount';

  @override
  String get forgetNeedContent => 'Write something first';

  @override
  String get forgetSave => 'Save';

  @override
  String get forgetTtlLabel => 'Keep for';

  @override
  String forgetTtlDays(Object days) {
    return '$days d';
  }

  @override
  String get forgetTtlCustom => 'Custom';

  @override
  String forgetTtlCustomLabel(Object max) {
    return 'Days (1-$max)';
  }

  @override
  String forgetTtlInvalid(Object max) {
    return 'Days must be within 1-$max';
  }

  @override
  String get forgetSaveOptions => 'Save options';

  @override
  String get forgetEmpty => 'Nothing pending — jot a line; it burns when due';

  @override
  String get forgetBurnToday => 'Burns today';

  @override
  String get forgetBurnTomorrow => 'Burns tomorrow';

  @override
  String forgetBurnInDays(Object days) {
    return '$days d left';
  }

  @override
  String get forgetBurnNow => 'Burning';

  @override
  String get forgetSettleTooltip => 'Settle (burn now)';

  @override
  String get forgetBurned => 'Burned';

  @override
  String forgetAdded(Object days) {
    return 'Noted — burns in $days d';
  }

  @override
  String get vltTypePasskey => 'Passkey';

  @override
  String get vltSitePasskey => 'Website or service';

  @override
  String get vltFieldRecovery => 'Recovery codes (optional)';

  @override
  String get vltAuthenticator => 'Passkey stored in';

  @override
  String get vltAuthIcloud => 'iCloud Keychain';

  @override
  String get vltAuthBrowser => 'Browser or phone';

  @override
  String get vltAuthHardware => 'Hardware security key';

  @override
  String get vltAuthManager => 'Password manager';

  @override
  String get vltAuthOther => 'Other';

  @override
  String get accE2eeIgnoreBtn => 'Ignore legacy rows';

  @override
  String get placeKindName => 'Places';

  @override
  String get placeAddAction => 'Add place';

  @override
  String get placeEmpty =>
      'No saved places yet — restaurants, secret spots, anywhere you love';

  @override
  String get placeGroupUngrouped => 'Ungrouped';

  @override
  String get placeFormAdd => 'Add place';

  @override
  String get placeFormEdit => 'Edit place';

  @override
  String get placeFieldName => 'Place name';

  @override
  String get placeFieldNote => 'Note (optional)';

  @override
  String get placeFieldGroup => 'Group (optional)';

  @override
  String get placeAdded => 'Saved';

  @override
  String get placeUpdated => 'Updated';

  @override
  String get placeDeleted => 'Deleted';

  @override
  String placeDeleteConfirm(Object name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get placeDeleteImpact =>
      'Only this favorite is removed; other data is unaffected.';

  @override
  String get clPageTitle => 'Checklists';

  @override
  String get clCreate => 'New checklist';

  @override
  String get clPresetSection => 'Preset checklists';

  @override
  String get clMySection => 'My checklists';

  @override
  String get clMyEmpty =>
      'No custom checklists yet — trip prep, project review… tap below to create';

  @override
  String clSubtitle(Object n) {
    return '$n items';
  }

  @override
  String clSubtitleRich(Object n) {
    return '$n items · with how-to notes';
  }

  @override
  String get clCreateTitle => 'New checklist';

  @override
  String clEditTitle(Object t) {
    return 'Edit \"$t\"';
  }

  @override
  String get clFieldTitle => 'Checklist title';

  @override
  String get clFieldItem => 'Item';

  @override
  String get clFieldDetail => 'Note (optional — how to / cautions)';

  @override
  String get clAddItem => 'Add item';

  @override
  String get clEdit => 'Edit checklist';

  @override
  String get clResetChecks => 'Reset checks';

  @override
  String get clResetDone => 'Reset — ready for the next run-through';

  @override
  String get clCreated => 'Checklist created';

  @override
  String get clSaved => 'Checklist saved';

  @override
  String get clGone => 'Checklist not found (may have been deleted)';

  @override
  String get clErrTitleEmpty => 'Title cannot be empty';

  @override
  String get clErrNoItems => 'At least one item is required';

  @override
  String get placeFieldAddress => 'Address (optional)';

  @override
  String get placeFieldAddressHint => 'e.g. 88 Zhongshan Rd (tap to navigate)';

  @override
  String get placeFieldCoord => 'Coordinates (optional)';

  @override
  String get placeFieldCoordHint =>
      'Paste a map share link or coordinates, e.g. 39.9042, 116.4074';

  @override
  String get albumTitle => 'Library';

  @override
  String get albumEmpty =>
      'Nothing yet — tap + to add (photo / video / audio / file, end-to-end encrypted)';

  @override
  String get albumAddPhoto => 'Add keepsake';

  @override
  String get albumRecStart => 'Start recording';

  @override
  String get albumRecRunning => 'Recording… tap \"Stop\" to save';

  @override
  String get albumRecHint =>
      'Recording is encrypted and kept in Keepsakes (visible only on this device and synced devices)';

  @override
  String get albumFormatsHint =>
      'Files: PDF / Word / Excel / PPT / TXT / Markdown / CSV / JSON / ZIP; audio & video: MP3 / M4A / WAV / MP4 / MOV and more; up to 128MB each, end-to-end encrypted';

  @override
  String get attachSectionTitle => 'Attachments (end-to-end encrypted)';

  @override
  String get attachOcrHint =>
      'Tap a photo to preview — text recognition available in preview';

  @override
  String get attachAddPhoto => 'Photo';

  @override
  String get attachAddVideo => 'Video';

  @override
  String get attachAddRec => 'Audio';

  @override
  String get attachAddFile => 'File';

  @override
  String get attachAdd => 'Add attachment';

  @override
  String get attachOpen => 'Open';

  @override
  String attachBadType(Object ext) {
    return 'Unsupported type .$ext (PDF/Office/TXT/ZIP etc. supported)';
  }

  @override
  String get attachRec => 'Record';

  @override
  String get attachRecStop => 'Stop';

  @override
  String get attachMicDenied =>
      'Microphone permission denied (allow in system settings and retry)';

  @override
  String get attachVideo => 'Video';

  @override
  String get attachTooLarge =>
      'File exceeds the 128MB limit (pick a shorter clip or compress)';

  @override
  String get videoSourceTitle => 'Choose video source';

  @override
  String get videoSourceRecord => 'Record video';

  @override
  String get videoSourceFromGallery => 'From gallery';

  @override
  String get videoSourceFilter => 'Video files';

  @override
  String mapOpenIn(Object a) {
    return 'Open \"$a\" in maps';
  }

  @override
  String get mapOpenFailed => 'Failed to open maps (app not installed?)';

  @override
  String get mapAmap => 'Amap';

  @override
  String get mapBaidu => 'Baidu Maps';

  @override
  String get mapApple => 'Apple Maps';

  @override
  String get mapGoogle => 'Google Maps';

  @override
  String get notifyTapStopBell => 'Tap this notification to stop the bell';

  @override
  String get rebootHintTitle => 'About reminders after a restart';

  @override
  String get rebootHintBody =>
      'Some phone systems (e.g. Xiaomi/Redmi) restrict apps from starting automatically after a restart, so scheduled reminders may stop showing notifications or ringing. If this happens, allowing this app to auto-start in system settings restores them. Reminders work normally as long as the phone is not restarted. The choice is yours.';

  @override
  String get clCopy => 'Copy list';

  @override
  String get clCopied => 'Copied to My lists — rename as you like';

  @override
  String get clCopySuffix => ' (copy)';

  @override
  String get clExpandAll => 'Expand all';

  @override
  String get clCollapseAll => 'Collapse all';

  @override
  String get clResetPreset => 'Reset to preset';

  @override
  String get clResetPresetConfirm =>
      'Only this list is reset: title and items restore to factory preset; current checks and your edits will be discarded.';

  @override
  String get overviewIncomeStructure => 'Income Structure';

  @override
  String get overviewExpenseLayers => 'Expense Layers';

  @override
  String get overviewFixedExpense => 'Fixed Expenses';

  @override
  String get overviewVariableExpense => 'Variable Expenses';

  @override
  String get overviewFixedTag => 'Fixed';

  @override
  String get overviewTrend => 'Trends';

  @override
  String get overviewCashFlow => 'Cash Flow';

  @override
  String get overviewNetWorth => 'Net Worth';

  @override
  String get accountsAssets => 'Assets';

  @override
  String get accountsLiabilities => 'Liabilities';

  @override
  String get kindCounterparty => 'Counterparty';

  @override
  String get ledgerSegOverview => 'Overview';

  @override
  String get ledgerSegDetail => 'Detail';

  @override
  String get ledgerSegAccounts => 'Accounts';

  @override
  String get filterBooks => 'Books';

  @override
  String get filterAccounts => 'Accounts';

  @override
  String get filterPeriodWeek => 'Week';

  @override
  String get filterPeriodMonth => 'Month';

  @override
  String get filterPeriodQuarter => 'Quarter';

  @override
  String get filterPeriodYear => 'Year';

  @override
  String get bookHidden => 'Hidden';

  @override
  String get bookShow => 'Show';

  @override
  String get bookHide => 'Hide';

  @override
  String get accHidden => 'Hidden';

  @override
  String get accShow => 'Show';

  @override
  String get accHide => 'Hide';

  @override
  String get bookClosed => 'Closed';

  @override
  String get prefWeekStart => 'Week starts on';

  @override
  String get prefWeekStartMon => 'Monday';

  @override
  String get prefWeekStartSun => 'Sunday';

  @override
  String get admCancel => 'Cancel';

  @override
  String get admCopy => 'Copy';

  @override
  String get admOk => 'OK';

  @override
  String get admUserEmail => 'Email';

  @override
  String get formDiscardChangesHint =>
      'This form has unsaved changes. Discard them?';

  @override
  String get formDiscardChangesConfirm => 'Discard';

  @override
  String get categoryTier1 => 'Category';

  @override
  String get hierarchyCardTitle => 'Needs-hierarchy breakdown';

  @override
  String get categoryTier2 => 'Subcategory (optional)';

  @override
  String get categoryTier2None => 'Top-level only';

  @override
  String get regConfiguring => 'Setting up end-to-end encryption…';

  @override
  String get accStatusTierExpiry => 'Valid Until';

  @override
  String get entTierNoExpiry => 'Permanent';

  @override
  String get loginProgress => 'Signing in…';

  @override
  String syncProgressBanner(Object count) {
    return 'Syncing data… ($count rows downloaded)';
  }

  @override
  String get helpDataCollectionTitle => 'Personal Information Collection';

  @override
  String get helpDataSharingTitle => 'Third-Party Data Sharing';

  @override
  String get helpPermissionsTitle => 'System Permissions';

  @override
  String get helpDisclaimerTitle => 'Disclaimer';

  @override
  String get helpDcCollectGroup => 'Information we collect';

  @override
  String get helpDcNotCollectGroup => 'Information we never collect';

  @override
  String get helpDcLogsGroup => 'Logs (rolling 30 days)';

  @override
  String get helpDcRowEmail => 'Email address';

  @override
  String get helpDcRowEmailP =>
      'Registration, login verification, account recovery, service notices';

  @override
  String get helpDcRowUsage => 'Usage (storage bytes / row count)';

  @override
  String get helpDcRowUsageP => 'Quota management and usage display';

  @override
  String get helpDcRowActive => 'Last active time';

  @override
  String get helpDcRowActiveP =>
      'Service operation, emergency kit waiting-period calculation';

  @override
  String get helpDcRowDevice => 'Device platform and name';

  @override
  String get helpDcRowDeviceP => 'Device management (shown in \"My Devices\")';

  @override
  String get helpDcRowProfile => 'Nickname and avatar';

  @override
  String get helpDcRowProfileP =>
      'Member recognition in family sharing (stored end-to-end encrypted)';

  @override
  String get helpDcRowOcr => 'Recognition quality feedback';

  @override
  String get helpDcRowOcrP =>
      'Only when you actively send a feedback email — attached documents are used solely to improve recognition';

  @override
  String get helpDcNoContent => 'Your data content';

  @override
  String get helpDcNoContentP =>
      'End-to-end encrypted — the server cannot read it';

  @override
  String get helpDcNoContacts => 'Contacts / location / photo info';

  @override
  String get helpDcNoContactsP => 'Never collected or uploaded';

  @override
  String get helpDcNoTrackers => 'Advertising identifiers / device IDs';

  @override
  String get helpDcNoTrackersP => 'Never collected';

  @override
  String get helpDcNoBehavior => 'Behavior tracking / click streams';

  @override
  String get helpDcNoBehaviorP => 'Never collected; no third-party analytics';

  @override
  String get helpDcRowLog => 'IP address and request path';

  @override
  String get helpDcRowLogP =>
      'Security troubleshooting only; auto-deleted after 30 days';

  @override
  String get helpDcRequired => 'Required';

  @override
  String get helpDcOptional => 'Optional';

  @override
  String get helpDcFooter =>
      'This list is provided per Article 17 of the Personal Information Protection Law of the PRC. See the Privacy Policy for details.';

  @override
  String get helpDsIntro =>
      'Except for the cases below, we do not disclose your personal information to any third party.';

  @override
  String get helpDsMail => 'Email delivery (Aliyun)';

  @override
  String get helpDsMailP =>
      'Purpose: sending verification codes, pairing codes, and emergency kit notices. Shared: recipient email address. We use Aliyun DirectMail as our email delivery channel.';

  @override
  String get helpDsPay => 'Payment providers (Apple / Google / Paddle)';

  @override
  String get helpDsPayP =>
      'Purpose: processing subscription payments. Shared: order information (never your data content). Payments are handled directly by the provider; we do not store payment credentials.';

  @override
  String get helpDsNoSell => 'No selling data';

  @override
  String get helpDsNoSellP =>
      'We never sell or trade your personal information to anyone.';

  @override
  String get helpDsNoAds => 'No advertising';

  @override
  String get helpDsNoAdsP =>
      'No ads, no third-party analytics SDKs, no behavior tracking.';

  @override
  String get helpDsNoTrain => 'No AI training';

  @override
  String get helpDsNoTrainP =>
      'Your data is end-to-end encrypted; we cannot access it, let alone use it for model training.';

  @override
  String get helpPermCamera => 'Camera (take photo)';

  @override
  String get helpPermCameraP =>
      'Used only when you take a photo for an attachment — never in the background.';

  @override
  String get helpPermPhotos => 'Photo library (pick photo)';

  @override
  String get helpPermPhotosP =>
      'Used when adding photo attachments — only the photos you pick, never a full scan.';

  @override
  String get helpPermNotif => 'Notifications (schedule / medication reminders)';

  @override
  String get helpPermNotifP =>
      'Local reminders triggered on-device — no network communication involved.';

  @override
  String get helpPermNetwork => 'Network (data sync)';

  @override
  String get helpPermNetworkP =>
      'Communicates with the cloud sync server — for end-to-end encrypted sync and backup.';

  @override
  String get helpPermBiometric => 'Biometrics (Face ID / fingerprint)';

  @override
  String get helpPermBiometricP =>
      'Calls the system biometric prompt only — the app never collects or stores fingerprint or face data and only receives a pass/fail result; the unlock credential stays in system secure storage.';

  @override
  String get helpPermFooter =>
      'These are all the system permissions this app requests. We never request: contacts, background location, or background clipboard access.';

  @override
  String get helpDiscHealth => 'Health records';

  @override
  String get helpDiscHealthP =>
      'The health features only record, remind, and archive your visits, medications, and test results. They do not provide medical advice, diagnosis, or treatment. Consult a licensed physician for any health concerns.';

  @override
  String get helpDiscSecurity => 'Data security';

  @override
  String get helpDiscSecurityP =>
      'Your data is protected by end-to-end encryption. Keep your master passphrase and recovery phrase safe — if lost, server-side data cannot be recovered. Export regular backups to local secure storage.';

  @override
  String get helpDiscAvail => 'Service availability';

  @override
  String get helpDiscAvailP =>
      'Your data lives on your device by default; a cloud outage does not affect recording or viewing data on this device. Liability for service downtime is capped at the fees you paid in the previous 12 months.';

  @override
  String get helpDiscUser => 'Your responsibility';

  @override
  String get helpDiscUserP =>
      'You are responsible for the accuracy of the data you enter. Do not use this app to store unlawful content.';

  @override
  String get helpDiscScope => 'Scope of disclaimer';

  @override
  String get helpDiscScopeP =>
      'To the maximum extent permitted by law, we are not liable for indirect or consequential damages or lost profits. Data loss caused by a lost passphrase is a design property of end-to-end encryption and is not compensable.';

  @override
  String get helpDocBackupTitle => 'Backup & export';

  @override
  String get helpDocBackupBody =>
      'All data can be exported anytime as JSON/CSV files kept on your device. Cloud data is end-to-end encrypted and unreadable by the server; exported files are not encrypted — store them somewhere safe.';

  @override
  String get helpDocSubTitle => 'Subscription & quota';

  @override
  String get helpDocSubBody =>
      'All data lives on your device by default — the app works out of the box. Cloud sync and backup come with the hosted subscription, with storage tiers. Check your tier and usage under Manage → Subscription.';

  @override
  String storageRowsCountN(Object n) {
    return '$n records';
  }

  @override
  String get consentGateTitle => 'Welcome to Abscondix';

  @override
  String get consentGatePrivacy => 'Privacy Policy Highlights';

  @override
  String get consentGateP1 =>
      'We only collect your email (for registration) and usage metadata — your data content is encrypted on your device, unreadable by the server';

  @override
  String get consentGateP2 =>
      'No ads, no tracking, no third-party analytics, no data selling';

  @override
  String get consentGateP3 =>
      'This app includes health records (sensitive personal data, separate consent required on first use)';

  @override
  String get consentGateWarn => 'Important Notice';

  @override
  String get consentGateWarnBody =>
      'Your master passphrase and 12-word recovery code exist only on your devices — if lost, cloud data cannot be recovered (a design property of end-to-end encryption). Please back up your recovery code.';

  @override
  String get consentGatePrivacyLink => 'Full Privacy Policy';

  @override
  String get consentGateTermsLink => 'Terms of Service';

  @override
  String get consentGateAgree => 'Agree & Continue';

  @override
  String get consentGateDisagree => 'Disagree';

  @override
  String get consentGateDisagreeTitle => 'Consent Required';

  @override
  String get consentGateDisagreeBody =>
      'Abscondix requires your understanding and agreement to the Privacy Policy and Terms of Service before use. You can review these anytime in the Help Center.';

  @override
  String get consentGateDisagreeRetry => 'Review Again';

  @override
  String get consentGateExit => 'Exit App';

  @override
  String get regConsentLabel =>
      'I have read and agree to the Terms of Service and Privacy Policy, and understand that end-to-end encryption means lost passphrase = unrecoverable cloud data';

  @override
  String get healthConsentBarHint =>
      'Health data is sensitive personal information, encrypted end-to-end on your devices and encrypted cloud only. You can delete all health records anytime.';

  @override
  String get healthConsentBarExpand => 'View full notice';

  @override
  String get regConsentRequired => 'Please check the consent box to continue';

  @override
  String get fbEmailIntro =>
      'Have a problem or suggestion? Email us. Email does not depend on our server and works even during outages.';

  @override
  String get fbOpenMail => 'Open mail app';

  @override
  String get fbCopyAddress => 'Copy email address';

  @override
  String get fbCopied => 'Copied — paste it into your mail app';

  @override
  String get fbEmailNote =>
      'Your email does not pass through our servers. Attach screenshots directly in your mail app if needed.';

  @override
  String get fbMailSubject => 'Abscondix feedback';

  @override
  String get diagLogTile => 'Export diagnostic logs';

  @override
  String get diagLogIntro =>
      'Diagnostic logs contain only technical info (errors, stack traces, module names and timestamps) — none of your data. Kept locally for 30 days. Attach the exported file to a feedback email to help us diagnose issues.';

  @override
  String get diagLogConfirm => 'Export';

  @override
  String get diagLogEmpty => 'No logs to export yet';

  @override
  String diagLogDone(String where) {
    return 'Diagnostic log exported: $where';
  }

  @override
  String get diagLogWhereShared =>
      'share sheet (the location you chose when saving to Files on iOS)';

  @override
  String get diagLogWhereDownload =>
      'browser download (default Downloads folder)';

  @override
  String diagLogFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String fbMailBody(String version, String platform, String language) {
    return 'Please describe your problem or suggestion:\n\n\n—\nApp version: $version\nPlatform: $platform\nLanguage: $language';
  }

  @override
  String entValidityLabel(String value) {
    return 'Validity: $value';
  }

  @override
  String get entValidityPermanent => 'Permanent';

  @override
  String entValidityUntil(String date) {
    return 'Until $date';
  }
}
