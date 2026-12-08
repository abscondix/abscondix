// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Abscondix';

  @override
  String get navLedger => 'Comptes';

  @override
  String get navItems => 'Objets';

  @override
  String get vltEmpty => 'Aucun identifiant';

  @override
  String get vltSharedBadge => 'Partagé par la famille';

  @override
  String get vltSharedReadonly =>
      'Les entrées partagées par la famille sont en lecture seule ; la copie fonctionne. Les modifications sont faites par le propriétaire (gérer dans Partage familial)';

  @override
  String sharedBadgeN(Object n, Object name) {
    return '$name +$n';
  }

  @override
  String get sharedBadgeOwner => 'par ';

  @override
  String get loadingCategories => 'Chargement des catégories…';

  @override
  String get shareTreeMemberHint =>
      'Les éléments marqués « Partagé par le propriétaire » relèvent du périmètre partagé du propriétaire du groupe (pour toute la famille) ; coche ci-dessous ton propre contenu à partager';

  @override
  String get shareTreeReadOnlyHint =>
      'Membre en lecture seule : tu peux voir les périmètres partagés mais pas les modifier';

  @override
  String shareScopeBulkOnTitle(Object name) {
    return 'Partager « $name »';
  }

  @override
  String get shareScopeBulkOnConfirm =>
      'Tout le contenu existant et les ajouts futurs de ce périmètre seront partagés avec le groupe. Continuer ?';

  @override
  String shareScopeBulkOffTitle(Object name) {
    return 'Ne plus partager « $name »';
  }

  @override
  String get shareScopeBulkOffConfirm =>
      'Tout le contenu de ce périmètre sera retiré du groupe. Continuer ?';

  @override
  String get vltAdd => 'Ajouter un identifiant';

  @override
  String get vltEdit => 'Modifier l\'identifiant';

  @override
  String get vltSite => 'Site (ex. une boutique)';

  @override
  String get vltUsername => 'Nom d\'utilisateur';

  @override
  String get vltPassword => 'Mot de passe';

  @override
  String get vltTypePassword => 'Mot de passe';

  @override
  String get vltTypeIdCard => 'Pièce d\'identité';

  @override
  String get vltTypeTotp => '2FA';

  @override
  String get vltTypeBankCard => 'Carte bancaire';

  @override
  String get vltTypeSshKey => 'Clé SSH';

  @override
  String get vltSiteIdCard => 'Nom du document (ex. passeport)';

  @override
  String get vltSiteTotp => 'Service';

  @override
  String get vltSiteBankCard => 'Banque';

  @override
  String get vltSiteSshKey => 'Usage/hôte';

  @override
  String get vltUserHolder => 'Nom/titulaire';

  @override
  String get vltUserSsh => 'Nom d\'utilisateur';

  @override
  String get vltFieldNumber => 'Numéro du document';

  @override
  String get vltFieldTotpSecret => 'Secret TOTP (Base32)';

  @override
  String get vltFieldCardNo => 'Numéro de carte';

  @override
  String get vltFieldPrivateKey => 'Clé privée';

  @override
  String get vltValidUntil => 'Valide jusqu\'au';

  @override
  String get vltIssuer => 'Émetteur';

  @override
  String get vltCardType => 'Type de carte (débit/crédit)';

  @override
  String get vltUrl => 'URL';

  @override
  String get vltNote => 'Note (facultatif)';

  @override
  String get vltGenerate => 'Générer';

  @override
  String get vltCheckOne => 'Vérifier la fuite';

  @override
  String get vltCheckAll => 'Tout vérifier';

  @override
  String get vltCheckNone => 'Aucun mot de passe à vérifier';

  @override
  String get vltSafe => 'Introuvable dans les fuites connues';

  @override
  String get vltCopy => 'Copier le mot de passe';

  @override
  String get vltSaved => 'Enregistré';

  @override
  String get vltUpdated => 'Mis à jour';

  @override
  String get vltLockedHint => 'Coffre verrouillé — saisis ta phrase maître';

  @override
  String get vltPlainWarning =>
      'E2EE désactivé : mots de passe stockés en clair sur cet appareil. Active l\'E2EE dans Gérer.';

  @override
  String vltPwnedCount(Object n) {
    return '$n mot(s) de passe trouvé(s) dans des fuites !';
  }

  @override
  String vltPwned(Object n) {
    return 'Compromis ($n occurrences)';
  }

  @override
  String vltCopied(Object s) {
    return 'Copié — le presse-papiers s\'efface dans $s s';
  }

  @override
  String get vltTotpWaitSecret =>
      'Saisis un secret valide pour afficher le code en direct';

  @override
  String get vltTotpCopied => 'Copié';

  @override
  String get vltHealthEntry => 'Contrôle du coffre';

  @override
  String vltHealthProgress(Object n, Object m) {
    return 'Vérification $n/$m…';
  }

  @override
  String vltCheckNetFail(Object n) {
    return '$n vérification(s) échouée(s) (réseau)';
  }

  @override
  String get schEmpty => 'Aucun événement';

  @override
  String get schAdd => 'Ajouter';

  @override
  String get schEdit => 'Modifier l\'événement';

  @override
  String get schTitle => 'Titre';

  @override
  String get schTitleRequired => 'Le titre ne peut pas être vide';

  @override
  String get schNote => 'Note (facultatif)';

  @override
  String get schKind => 'Type';

  @override
  String get schKindTodo => 'À faire';

  @override
  String get schKindEvent => 'Événement';

  @override
  String get schKindAnniversary => 'Anniversaire';

  @override
  String get schRepeat => 'Répéter';

  @override
  String get schRepeatLabel => 'Se répète';

  @override
  String get schRepNone => 'Jamais';

  @override
  String get schRepDaily => 'Quotidien';

  @override
  String get schRepWeekly => 'Hebdomadaire';

  @override
  String get schRepMonthly => 'Mensuel';

  @override
  String get schRepYearly => 'Annuel';

  @override
  String get schRemind => 'Rappel (dans l\'app)';

  @override
  String get schRemindOff => 'Désactivé';

  @override
  String schRemindAt(Object m) {
    return '$m min avant';
  }

  @override
  String get schOverdue => 'En retard';

  @override
  String get schToday => 'Aujourd\'hui';

  @override
  String get schUpcoming => 'À venir';

  @override
  String get schDone => 'Terminé';

  @override
  String get schAllDay => 'Toute la journée';

  @override
  String schDatePick(Object d) {
    return 'Date $d';
  }

  @override
  String schCountdown(Object d, Object h, Object m) {
    return 'dans $d j $h h $m min';
  }

  @override
  String schCountdownHm(Object h, Object m) {
    return 'dans $h h $m min';
  }

  @override
  String schCountdownM(Object m) {
    return 'dans $m min';
  }

  @override
  String schRemindTooClose(Object m) {
    return 'L\'heure de rappel est déjà passée ou trop proche (marge $m min) — aucun rappel défini';
  }

  @override
  String get schNotifyFail =>
      'Impossible de planifier le rappel (vérifie les autorisations notification/alarme)';

  @override
  String monthShort(Object m) {
    return '$m';
  }

  @override
  String schStartsAt(Object time) {
    return 'commence à $time';
  }

  @override
  String schStartsAtDay(Object date) {
    return 'le $date (toute la journée)';
  }

  @override
  String get navSchedule => 'Agenda';

  @override
  String get navVault => 'Coffre';

  @override
  String get privacyFirstAsk =>
      'Faire un auto-diagnostic de confidentialité d\'une minute ? (Gérer → Défense de la vie privée)';

  @override
  String get privacyFirstAskGo => 'Le faire';

  @override
  String get privacyFirstAskLater => 'Plus tard';

  @override
  String get navManage => 'Réglages';

  @override
  String get navHealth => 'Santé';

  @override
  String get navDashboard => 'Aperçu';

  @override
  String get navToday => 'Aujourd\'hui';

  @override
  String get cmdPaletteHint => 'Rechercher des enregistrements… (Ctrl+K)';

  @override
  String get cmdActionsHeader => 'Commandes';

  @override
  String get cmdRecordsHeader => 'Enregistrements';

  @override
  String get cmdNoResult => 'Aucun résultat';

  @override
  String get cmdGoPrivacy => 'Données et sécurité';

  @override
  String get cmdGoSovereignty =>
      'Souveraineté des données (export/transfert/corbeille)';

  @override
  String get cmdGoCategory => 'Centre de catégories';

  @override
  String get paletteJumpGroup => 'Aller à';

  @override
  String get paletteDomainSub => 'domaine';

  @override
  String get paletteSettingsSub => 'réglages';

  @override
  String get insightEnable => 'Cartes d\'analyses';

  @override
  String get insightEnableDesc =>
      'Moteur de règles local (les données ne quittent jamais cet appareil) ; désactivé par défaut — activé, les résultats apparaissent sur la vue d\'ensemble';

  @override
  String get insightParamDeficit => 'Mois de déficit consécutifs';

  @override
  String get insightParamShare => 'Part d\'une seule catégorie %';

  @override
  String get insightParamPile => 'Retards d\'agenda accumulés';

  @override
  String get insightParamMeds => 'Médicaments finissant dans (jours)';

  @override
  String get insightSaved => 'Enregistré et appliqué';

  @override
  String get insightParamsTitle => 'Paramètres d\'analyse';

  @override
  String insRuleDeficit(Object n, Object cur) {
    return '$cur est en déficit depuis $n mois consécutifs — vérifie ta répartition des dépenses';
  }

  @override
  String insRuleShare(Object cat, Object share) {
    return '« $cat » prend $share% des dépenses du mois — assez concentré';
  }

  @override
  String insRuleWarranty(Object n) {
    return '$n objet(s) avec garantie expirant bientôt — anticipe';
  }

  @override
  String insRuleBorrow(Object n) {
    return '$n objet(s) prêté(s) avec retour dû ou en retard';
  }

  @override
  String insRulePile(Object n) {
    return '$n événement(s) en retard — nettoie ou replanifie';
  }

  @override
  String insRuleMeds(Object n, Object days) {
    return '$n plan(s) de médicaments se terminant sous $days jours';
  }

  @override
  String get accountsSectionTitle => 'Comptes';

  @override
  String get sectionBooks => 'Livres';

  @override
  String get newBook => 'Nouveau livre';

  @override
  String get newBookHint => 'ex. Remboursements, Voyages';

  @override
  String get sectionCategories => 'Catégories';

  @override
  String get kindExpense => 'Dépense';

  @override
  String get kindIncome => 'Revenu';

  @override
  String categoryWithKind(Object name, Object kind) {
    return '$name ($kind)';
  }

  @override
  String addSubOf(Object name) {
    return 'Ajouter une sous-catégorie de « $name »';
  }

  @override
  String newSubUnder(Object name) {
    return 'Ajouter une sous-catégorie sous « $name »';
  }

  @override
  String get newTopCategory => 'Nouvelle catégorie principale';

  @override
  String get categoryNameHint => 'Nom de la catégorie';

  @override
  String get nameHint => 'Nom';

  @override
  String get renameCategory => 'Renommer la catégorie';

  @override
  String get rename => 'Renommer';

  @override
  String get bookDeleteEntry => 'Supprimer le livre';

  @override
  String get bookDeleteConfirm =>
      'Supprimer ce livre ? Ses transactions sont conservées (visibles sous « Tous ») ; le livre est restaurable depuis la corbeille.';

  @override
  String get disableKeepHistory => 'Désactiver (historique conservé)';

  @override
  String get cancel => 'Annuler';

  @override
  String get confirm => 'OK';

  @override
  String get done => 'Terminé';

  @override
  String get next => 'Suivant';

  @override
  String get retry => 'Réessayer';

  @override
  String get exportTitle => 'Exporter les données';

  @override
  String get exportEntry => 'Exporter les données';

  @override
  String get exportEntrySub =>
      'Sauvegarde JSON complète / CSV du livre, entièrement hors ligne';

  @override
  String get exportAuditEntry => 'Audit d\'export';

  @override
  String get exportAuditEntrySub =>
      'Trace locale des données sortant de cet appareil';

  @override
  String get exportStepRange => '1. Périmètre';

  @override
  String get exportDomainLedger => 'Comptabilité';

  @override
  String get exportDomainLedgerSub =>
      'Livres, catégories, toutes les transactions (incl. virements/ajustements)';

  @override
  String get exportDomainItems => 'Objets';

  @override
  String get exportDomainItemsSub => 'Objets, événements, catégories d\'objets';

  @override
  String get exportDomainAccounts => 'Comptes';

  @override
  String get exportDomainSchedule => 'Agenda';

  @override
  String get exportDomainHealth => 'Santé';

  @override
  String get exportDomainVault => 'Coffre-fort';

  @override
  String get exportDomainVaultSub =>
      'Les identifiants sont sensibles : exportés en clair, garde le fichier en lieu sûr';

  @override
  String get exportDomainChecklists => 'Listes';

  @override
  String get exportDomainPlaceFavs => 'Lieux favoris';

  @override
  String get exportDomainNotes => 'Notes rapides';

  @override
  String get exportDomainAlbum => 'Album';

  @override
  String get exportPackModeTitle => 'Contenu du paquet';

  @override
  String get exportPackModeFull => 'Paquet complet (recommandé)';

  @override
  String get exportPackModeFullSub =>
      'Données + fichiers photos/pièces jointes, avec un rapport lisible hors ligne dans le zip';

  @override
  String get exportPackModeDataOnly => 'Données seules';

  @override
  String get exportPackModeDataOnlySub =>
      'Lignes seulement, sans photos ni pièces jointes (plus léger)';

  @override
  String get exportVaultConfirmTitle => 'Exporter le coffre-fort ?';

  @override
  String get exportVaultConfirmBody =>
      'Les identifiants du coffre dans l\'export sont en clair — quiconque a le fichier peut les lire. Les inclure ?';

  @override
  String get exportXlsxDomainNote =>
      'Excel ne prend en charge que la comptabilité et les objets ; les autres domaines seront ignorés';

  @override
  String get exportXlsxNoDomain =>
      'Excel ne prend en charge que la comptabilité et les objets — sélectionne au moins l\'un des deux';

  @override
  String get exportTimeRange => 'Période';

  @override
  String get exportAllTime => 'Toute la période';

  @override
  String get exportCustomRange => 'Période personnalisée';

  @override
  String get exportRangeLedgerOnly =>
      'Le filtre de période ne s\'applique qu\'aux transactions du livre';

  @override
  String get exportRangeRequired => 'Choisis d\'abord une période';

  @override
  String get exportFrom => 'Date de début';

  @override
  String get exportTo => 'Date de fin';

  @override
  String get exportStepFormat => '2. Format';

  @override
  String get exportFormatJson => 'Paquet de données (zip, sauvegarde complète)';

  @override
  String get exportFormatJsonSub =>
      'Données + photos/pièces jointes et un rapport lisible ; entièrement restaurable via Importer';

  @override
  String get exportFormatCsv => 'CSV (comptabilité portable)';

  @override
  String get exportFormatCsvSub =>
      'Lignes de revenus/dépenses, lisibles par l\'importateur de factures';

  @override
  String get exportCsvLedgerOnly =>
      'Le CSV n\'exporte que la comptabilité (virements/ajustements en lignes non comptées)';

  @override
  String get exportFormatXlsx => 'Excel complet (.xlsx)';

  @override
  String get exportFormatXlsxSub =>
      'Un fichier, plusieurs feuilles : livre/livres/catégories/comptes/objets — lisible et réimportable';

  @override
  String get exportXlsxRangeNote =>
      'La période ne s\'applique qu\'à la feuille du livre ; les autres feuilles sont toujours complètes.';

  @override
  String exportRangePrecisionNote(Object tz) {
    return 'Précision à la seconde, interprétée dans ton fuseau horaire local ($tz)';
  }

  @override
  String get exportDeleteOne => 'Supprimer cet enregistrement';

  @override
  String get backupFileLabel => 'Sauvegarde Abscondix (json/xlsx)';

  @override
  String get importBackupTab => 'Importer une sauvegarde Abscondix';

  @override
  String get importExternalTab => 'Importer des factures externes';

  @override
  String get importZipTitle => 'Paquet de données Abscondix (zip)';

  @override
  String get importZipModeFull => 'Paquet complet';

  @override
  String get importZipModeDataOnly => 'Données seules';

  @override
  String importZipDomainsN(int n) {
    return '$n domaines';
  }

  @override
  String importZipFilesN(int n) {
    return '$n pièces jointes';
  }

  @override
  String get importZipAllNote =>
      'Restaure tous les domaines du paquet (sémantique de fusion : insertion ou mise à jour uniquement, jamais de suppression locale).';

  @override
  String get pickBackupFile =>
      'Choisir un fichier de sauvegarde (.zip / .json / .xlsx)';

  @override
  String get pickBackupHint =>
      'Paquet de données (zip) / JSON / Excel depuis Gérer → Exporter. Choisis d\'abord le fichier, puis ce qu\'il faut restaurer.';

  @override
  String get importPickDomains => 'Choisir quoi importer';

  @override
  String get domainLedgerSubJ =>
      'Livres, catégories, toutes les transactions (incl. virements/ajustements)';

  @override
  String get domainLedgerSubX =>
      'Livres, catégories + feuille comptable (les transactions passent par l\'aperçu)';

  @override
  String get importApply => 'Démarrer la restauration';

  @override
  String get importBackupNote =>
      'Sémantique de fusion : les lignes homonymes se résolvent par le updated_at le plus récent ; rien d\'existant n\'est supprimé.';

  @override
  String get externalOnlyLedger =>
      'Les sources externes ne prennent en charge que les factures du livre (utilise la sauvegarde Abscondix pour objets/comptes)';

  @override
  String get xlsxLedgerSheetBad =>
      'Feuille comptable illisible (en-tête incomplet)';

  @override
  String xlsxMergedSummary(Object merged, Object skipped) {
    return 'Objets/comptes/livres/catégories fusionnés : $merged écrits, $skipped inchangés';
  }

  @override
  String get fbTitle => 'Signaler un bug / Commentaires';

  @override
  String get helpDocs => 'Documentation';

  @override
  String get apkDlTitle => 'Télécharger l\'APK';

  @override
  String get apkDlQrHint => 'Scanne avec un autre appareil pour télécharger';

  @override
  String get helpCheckUpdate => 'Mettre à jour / Télécharger APK';

  @override
  String get helpFeedback => 'Signaler un bug / retour';

  @override
  String get helpAbout => 'À propos';

  @override
  String get helpPrivacy => 'Politique de confidentialité';

  @override
  String get termsTitle => 'Conditions d\'utilisation';

  @override
  String get termsSec1Title => '1. Nature du service';

  @override
  String get termsSec1Body =>
      'Abscondix fournit des outils de tenue de registres personnels et familiaux (comptes, inventaire, santé, etc.). Tes données restent par défaut sur ton appareil ; si tu actives la synchronisation, elles sont envoyées chiffrées de bout en bout vers le serveur auquel tu te connectes, sans que celui-ci puisse les déchiffrer.';

  @override
  String get termsSec2Title => '2. Compte et sécurité';

  @override
  String get termsSec2Body =>
      'Les comptes s\'enregistrent par e-mail. La phrase maître est la seule clé de tes données : elle ne quitte jamais l\'appareil et nous ne pouvons pas la retrouver. Si tu la perds sans code de récupération utilisable, tes données chiffrées seront irrécupérables — c\'est la conséquence du chiffrement de bout en bout. Conserve ta phrase maître et tes codes de récupération en sécurité.';

  @override
  String get termsSec3Title => '3. Ta conduite';

  @override
  String get termsSec3Body =>
      'Tu t\'engages à utiliser le service légalement et à ne pas y stocker ni diffuser d\'informations illicites. Tu es responsable du contenu stocké et de sa légalité ; l\'appli est un outil de tenue de registres.';

  @override
  String get termsSec4Title => '4. Propriété intellectuelle';

  @override
  String get termsSec4Body =>
      'Le logiciel et les droits associés appartiennent au développeur. Les parties open source suivent leurs licences respectives. Le contenu que tu stockes t\'appartient ; nous ne revendiquons aucun droit dessus.';

  @override
  String get termsSec5Title => '5. Données et sauvegarde';

  @override
  String get termsSec5Body =>
      'Tes données t\'appartiennent et peuvent être exportées depuis l\'appli à tout moment. Des sauvegardes régulières sont recommandées. Dans la mesure permise par la loi, nous ne sommes pas responsables des pertes de données causées par la perte de l\'appareil, des pannes système ou une phrase maître perdue.';

  @override
  String get termsSec6Title => '6. Avertissement';

  @override
  String get termsSec6Body =>
      'Le service est fourni « en l\'état ». Les enregistrements et rappels du domaine santé servent uniquement à organiser l\'information et ne constituent ni avis ni diagnostic médical — consulte des médecins pour les décisions de santé. Dans la mesure maximale permise par la loi, nous ne sommes pas responsables des dommages indirects.';

  @override
  String get termsSec7Title => '7. Évolutions et fin du service';

  @override
  String get termsSec7Body =>
      'Le service peut évoluer ou s\'arrêter. En cas d\'arrêt du service hébergé, nous te préviendrons à l\'avance et fournirons un chemin d\'export ; tu peux aussi migrer à tout moment vers un serveur auto-hébergé.';

  @override
  String get termsSec8Title => '8. Droit applicable et contact';

  @override
  String get termsSec8Body =>
      'Ces conditions sont régies par le droit applicable. Pour toute question, écris à support@abscondix.com.';

  @override
  String get helpLicenses => 'Licences open source';

  @override
  String get helpChecking => 'Recherche de mises à jour…';

  @override
  String get iosUpdateHint =>
      'Les mises à jour intégrées ne sont pas encore disponibles sur iOS. Pendant le développement, réinstalle depuis ton Mac. Une fois publié sur l\'App Store, les mises à jour passeront par le magasin.';

  @override
  String get iosUpdateGoStore => 'Ouvrir dans l\'App Store';

  @override
  String get updStart => 'Démarrer le téléchargement';

  @override
  String get updBrowserDownload => 'Télécharger dans le navigateur';

  @override
  String get updLater => 'Plus tard';

  @override
  String get updCancelDl => 'Annuler';

  @override
  String get updDownloading => 'Téléchargement';

  @override
  String get updVerifying => 'Vérification… (SHA256)';

  @override
  String get updReady => 'Téléchargement terminé et vérifié, prêt à installer';

  @override
  String get updInstall => 'Installer';

  @override
  String get updNeedGrant =>
      'Autorise d\'abord les installations depuis cette app (réglages système, une seule fois), puis reviens toucher Installer';

  @override
  String get updGoSettings => 'Ouvrir les réglages';

  @override
  String get updVerifyFail =>
      'Somme du paquet incorrecte (SHA256) ; fichier supprimé, réessaie plus tard';

  @override
  String get updNoSha =>
      'Le serveur n\'a pas fourni de somme de contrôle (SHA256) ; installation refusée';

  @override
  String updDownloadFail(Object reason) {
    return 'Échec du téléchargement : $reason';
  }

  @override
  String get updWebHint =>
      'Navigateur ouvert pour le téléchargement ; installe-le manuellement ensuite';

  @override
  String helpUpdateAvailable(Object version) {
    return 'Nouvelle version $version disponible';
  }

  @override
  String helpUpdateUpToDate(Object version) {
    return 'Tu es à jour ($version)';
  }

  @override
  String get helpUpdateNotes => 'Notes de version';

  @override
  String get helpUpdateNoInfo =>
      'Impossible de vérifier les mises à jour pour l\'instant, réessaie plus tard';

  @override
  String get helpUpdateNoServer =>
      'Serveur non configuré (d\'abord Gérer → Compte)';

  @override
  String helpUpdateFetchFail(Object base) {
    return 'Impossible de récupérer les infos de version depuis $base, réessaie plus tard';
  }

  @override
  String helpCurrentVersion(Object version) {
    return 'Version actuelle : $version';
  }

  @override
  String helpLatestVersion(Object version) {
    return 'Dernière version : $version (installeur)';
  }

  @override
  String helpApkVersion(Object version) {
    return 'Version de l\'installeur : $version';
  }

  @override
  String get helpLocalNewer =>
      'La version actuelle est plus récente que l\'installeur (build local ou bêta — pas de téléchargement)';

  @override
  String get aboutTitle => 'À propos';

  @override
  String get aboutAppName => 'Abscondix';

  @override
  String get aboutVersion => 'Version';

  @override
  String get aboutBuild => 'Build';

  @override
  String get aboutServer => 'Serveur';

  @override
  String get aboutE2ee => 'Chiffrement de bout en bout';

  @override
  String get aboutE2eeOn => 'Activé';

  @override
  String get aboutE2eeOff => 'Désactivé';

  @override
  String get helpDocIntroTitle => 'Premiers pas';

  @override
  String get helpDocIntroBody =>
      'Prêt à l\'emploi ; les données restent par défaut sur cet appareil seulement. Onglets : Comptabilité / Objets / Santé / Agenda / Gérer. Le + en bas à droite enregistre une transaction ; ses badges ajoutent objets, données santé et événements.';

  @override
  String get helpDocLedgerTitle => 'Comptabilité';

  @override
  String get helpDocLedgerBody =>
      'Plusieurs livres, catégories à deux niveaux, revenu/dépense/virement/ouverture/ajustement. Import CSV d\'Alipay/WeChat/Qianji/SuiShouJi/JD ; scan de reçus par OCR. Montants exacts au centime, historique en ajout seul.';

  @override
  String get helpDocItemsTitle => 'Objets';

  @override
  String get helpDocItemsBody =>
      'Suit objets physiques et virtuels : arbre de catégories, dictionnaire de lieux, rappels de garantie et d\'assurance, détection d\'abonnements ; photos synchronisées chiffrées de bout en bout.';

  @override
  String get helpDocHealthTitle => 'Dossiers de santé';

  @override
  String get helpDocHealthBody =>
      'Consultations, bilans, médicaments, indicateurs ; photos de pièces d\'identité et liens vers rendez-vous de suivi. Consentement requis au premier usage.';

  @override
  String get helpDocScheduleTitle => 'Agenda et rappels';

  @override
  String get helpDocScheduleBody =>
      'Vue liste (groupes en retard/aujourd\'hui/à venir/terminé), règles de répétition, pointage d\'achèvement et notifications push (son optionnel).';

  @override
  String get helpDocVaultTitle => 'Coffre-fort';

  @override
  String get helpDocVaultBody =>
      'Conserve mots de passe, pièces d\'identité, codes TOTP, cartes bancaires, clés SSH ; le TOTP est calculé sur l\'appareil et les secrets ne le quittent jamais.';

  @override
  String get helpDocAccountsTitle => 'Comptes et devises';

  @override
  String get helpDocAccountsBody =>
      'Gère comptes et devises : virements, instantanés de solde, conversion ; montants stockés dans la plus petite unité monétaire.';

  @override
  String get helpDocSyncTitle =>
      'Synchronisation et chiffrement de bout en bout';

  @override
  String get helpDocSyncBody =>
      'Fonctionne hors ligne par défaut. Avec l\'E2EE activé, tout ce qui est envoyé au serveur reste chiffré (le serveur ne voit jamais de clair). Garde ta phrase maître et ton code de récupération de 12 mots en sécurité ; le code permet de réinitialiser une phrase perdue.';

  @override
  String get helpDocFamilyTitle =>
      'Partage familial et souveraineté des données';

  @override
  String get helpDocFamilyBody =>
      'Crée un groupe familial et partage livres, objets, agendas et photos par domaine entier/catégorie/élément. Export, import, corbeille et audit sont dans Gérer → Données.';

  @override
  String get helpPrivIntroTitle => 'Principes';

  @override
  String get helpPrivIntroBody =>
      'Abscondix applique la minimisation des données et la priorité à la vie privée : ne rien collecter d\'inutile, traiter sur l\'appareil autant que possible.';

  @override
  String get helpPrivCollectTitle => 'Ce que nous collectons';

  @override
  String get helpPrivCollectBody =>
      'Seulement quand tu t\'inscris et actives la synchronisation, un texte chiffré de bout en bout est envoyé au serveur officiel ; le serveur ne peut pas le déchiffrer. Cette app ne contient aucun SDK d\'analyse ni de publicité tiers.';

  @override
  String get helpPrivLocalTitle => 'Données locales';

  @override
  String get helpPrivLocalBody =>
      'Les données vivent dans une base locale, stockées chiffrées quand le chiffrement complet est actif. Tu peux les exporter ou les effacer à tout moment dans Données.';

  @override
  String get helpPrivCloudTitle => 'Cloud et compte';

  @override
  String get helpPrivCloudBody =>
      'Ton jeton de compte et ta phrase maître identifient le compte et déchiffrent les données ; la phrase maître ne quitte jamais l\'appareil (clés dérivées localement). Le retour (texte + captures) n\'est envoyé à l\'administrateur du serveur que lorsque tu le soumets — sans e-mail tiers. Les e-mails de retour ne sont reçus par la boîte support que lorsque tu les envoies toi-même — ils ne passent pas par le serveur de synchronisation.';

  @override
  String get helpPrivThirdTitle => 'Tiers et partage';

  @override
  String get helpPrivThirdBody =>
      'Nous ne vendons ni ne partageons tes données avec des tiers ; le partage familial n\'est visible que des membres du groupe que tu rejoins.';

  @override
  String get helpPrivOcrTitle => 'Retour sur la reconnaissance';

  @override
  String get helpPrivOcrBody =>
      'La reconnaissance photo s’exécute sur ton appareil ; le contenu reconnu n’est jamais envoyé automatiquement. Si tu envoies activement un e-mail de retour via « Imparfait ? Aide-nous à améliorer », son contenu (photos de documents jointes comprises) est lu uniquement pour améliorer l’algorithme de reconnaissance. Tu peux vérifier ou retirer les pièces jointes avant l’envoi.';

  @override
  String get helpPrivRightsTitle => 'Tes droits';

  @override
  String get helpPrivRightsBody =>
      'Tu peux exporter, modifier ou supprimer tes données, ou supprimer ton compte (les données serveur sont aussi effacées) à tout moment.';

  @override
  String get helpPrivContactTitle => 'Nous contacter';

  @override
  String get helpPrivContactBody =>
      'Pour toute question de confidentialité, écris-nous via l\'entrée « Retour ».';

  @override
  String get exportRun => 'Exporter';

  @override
  String get exportReadyHint =>
      'Clique sur Exporter pour générer un fichier local';

  @override
  String get exportDone => 'Export terminé';

  @override
  String get exportFileName => 'Fichier';

  @override
  String get exportFileSize => 'Taille';

  @override
  String get exportRowCount => 'Lignes';

  @override
  String get exportSavedTo => 'Enregistré sous';

  @override
  String get exportJsonNote =>
      'Le paquet de données est une sauvegarde complète : tous les champs et les enregistrements supprimés logiquement, consultables après décompression et restaurables à tout moment via Importer.';

  @override
  String get exportCsvNote =>
      'Le CSV est portable : seules les lignes de revenus/dépenses sont réimportables ; les lignes de virement/ajustement sont pour consultation. Pour une sauvegarde complète, utilise JSON.';

  @override
  String get exportAuditNote =>
      'Cet export a été consigné dans le journal d\'audit local (Gérer → Audit d\'export).';

  @override
  String get exportAuditTitle => 'Audit d\'export';

  @override
  String get exportAuditEmpty => 'Aucun enregistrement de sortie de données';

  @override
  String get exportClearAudit => 'Effacer tous les enregistrements';

  @override
  String get exportClearConfirm =>
      'Effacer tous les enregistrements d\'audit d\'export ?';

  @override
  String get e2eeOn => 'Activé';

  @override
  String get e2eeEnableBtn => 'Définir la phrase maître et activer';

  @override
  String get e2eeChangePassBtn => 'Changer la phrase';

  @override
  String get accRecoveryEntry => 'Code de récupération';

  @override
  String get accNewDeviceLogin => 'Connexion sur un nouvel appareil';

  @override
  String get accRecoveryStatus => 'Code de récupération';

  @override
  String get accRecoveryOn => 'Généré';

  @override
  String get accRecoveryOnHint =>
      'Généré — non consultable ; touche pour régénérer';

  @override
  String get accRecoveryCannotView =>
      'Le code de récupération n\'est montré qu\'une seule fois, à sa génération. Le serveur ne stocke que l\'enveloppe chiffrée : aucun appareil — même celui qui l\'a généré — ne peut réafficher les mots.';

  @override
  String get accRecoveryOff => 'Non généré';

  @override
  String get accRecoveryOffHint =>
      'Pas encore de code. Une phrase maître perdue est irrécupérable — génère-en un maintenant.';

  @override
  String get accRecoveryGenerate => 'Générer le code de récupération';

  @override
  String get accRecoveryRegenerate => 'Régénérer le code';

  @override
  String get accRecoveryRegenConfirm =>
      'Régénérer invalide immédiatement l\'ancien code. Continuer ?';

  @override
  String get accRecoveryTitle => 'Code de récupération (note-le)';

  @override
  String get accRecoveryHint =>
      'Le code n\'est affiché qu\'une fois. Note-le et garde-le en sécurité ; il permet de récupérer tes données si la phrase maître est perdue.';

  @override
  String get accRecoveryCopy => 'Copier';

  @override
  String get accRecoveryCopied => 'Copié';

  @override
  String get accRecoveryDone => 'Je l\'ai noté';

  @override
  String get accRecoveryVerify => 'Vérifier la transcription';

  @override
  String get accRecoveryVerifyTitle => 'Vérifier le code de récupération';

  @override
  String get accRecoveryVerifyHint =>
      'Saisis à nouveau les 12 mots dans l\'ordre ; optionnel, juste pour confirmer ta transcription.';

  @override
  String get accRecoveryVerifyOk => 'Code de récupération vérifié';

  @override
  String get accRecoveryVerifyFail =>
      'Le code ne correspond pas — vérifie et réessaie';

  @override
  String get accRecoveryUse => 'Récupérer avec le code';

  @override
  String get accRecoveryUseHint =>
      'Saisis les 12 mots, puis définis une nouvelle phrase maître.';

  @override
  String get accRecoveryCodeLabel => 'Code de récupération (12 mots)';

  @override
  String get accRecoveryNewPass => 'Nouvelle phrase maître (8 caractères min.)';

  @override
  String get accRecoveryNewPassConfirm => 'Confirmer la nouvelle phrase';

  @override
  String get accRecoveryPassMismatch => 'Les deux phrases ne correspondent pas';

  @override
  String get accRecoveryRestored => 'Récupéré — nouvelle phrase maître définie';

  @override
  String get accRecoveryNeedPass =>
      'Saisis ta phrase maître actuelle pour générer un code de récupération';

  @override
  String get accRecoveryUploadWarn =>
      'Le code n\'a pas été envoyé au serveur ; réessaie depuis Compte.';

  @override
  String get e2eePassLabel => 'Phrase maître (8 caractères min.)';

  @override
  String get e2eeNewPassLabel => 'Nouvelle phrase (8 caractères min.)';

  @override
  String get e2eeOldPassLabel => 'Phrase actuelle';

  @override
  String get e2eePassConfirmLabel => 'Répéter pour confirmer';

  @override
  String get e2eeEnableDesc =>
      'Une fois activé, le serveur ne stocke que du texte chiffré et des métadonnées de synchronisation (horodatages / indicateurs de suppression), aucun contenu. Un code de récupération de 12 mots est généré à l\'activation ; note-le. Une phrase perdue se réinitialise avec ce code.';

  @override
  String get e2eePassChanged =>
      'Phrase modifiée (les données ne sont pas rechiffrées ; enveloppe rescellée)';

  @override
  String get syncE2eeKeyMissing =>
      'Clé E2EE indisponible — restaure-la d\'abord';

  @override
  String get syncPlaintextDisabled =>
      'La synchronisation en clair est désactivée : active d\'abord E2EE ci-dessous, puis synchronise (les données seront chiffrées de bout en bout)';

  @override
  String get bkNeedKeyTitle => 'Restaurer le chiffrement';

  @override
  String get bkNeedKeyBody =>
      'Le déchiffrement de la sauvegarde cloud nécessite la clé E2EE. Saisis la phrase maître (utilisée uniquement sur cet appareil, jamais envoyée).';

  @override
  String get manageGroupLedger => 'Comptabilité';

  @override
  String get dataImportTitle => 'Importer';

  @override
  String get dataImportTile => 'Importer des données';

  @override
  String get dataImportSub =>
      'Base de données Abscondix (JSON/ZIP/XLSX) — restauration et migration';

  @override
  String get dataExportTitle => 'Exporter';

  @override
  String get accQuotaManage => 'Offre et quota';

  @override
  String get accStatusServer => 'Serveur';

  @override
  String get accStatusUser => 'Utilisateur';

  @override
  String get accStatusSync => 'Synchronisation';

  @override
  String get accStatusE2ee => 'Chiffrement';

  @override
  String get accE2eeMismatch =>
      'Certaines données chiffrées ne peuvent pas être déchiffrées';

  @override
  String accE2eeMismatchHint(Object n) {
    return '$n ligne(s) sur le serveur ne peuvent pas être déchiffrées avec la clé de cet appareil. Deux possibilités : ① cet appareil est neuf, ou tu as changé la phrase maître sur un autre appareil — touche « Déverrouiller avec la phrase maître » ci-dessous pour corriger ; ② ce sont d\'anciennes lignes chiffrées avec une phrase maître antérieure — aucune phrase ne peut les déchiffrer (le reste de tes données est intact) ; touche « Ignorer les anciennes lignes » pour masquer.';
  }

  @override
  String get accE2eeRecoverBtn => 'Déverrouiller avec le mot de passe';

  @override
  String get accE2eeRecoverTitle => 'Saisissez le mot de passe maître';

  @override
  String get accE2eeRecoverHint =>
      'Saisis la phrase maître de ce compte (celle définie à la première activation du chiffrement). Cet appareil régénérera sa clé de déchiffrement ; si la clé locale est inutilisable, l\'enveloppe de clé stockée sur le serveur est utilisée automatiquement.';

  @override
  String get accE2eeRecoverDone => 'Déverrouillé, synchronisation…';

  @override
  String get accStatusTier => 'Palier';

  @override
  String get accStatusUsage => 'Usage total';

  @override
  String get accStatusQuota => 'Quota';

  @override
  String get entQuotaUnlimited => 'Illimité';

  @override
  String entQuotaGb(Object gb) {
    return '$gb Go';
  }

  @override
  String get e2eeEnabledToast => 'Chiffrement de bout en bout activé';

  @override
  String get entSection => 'Adhésion et quota';

  @override
  String get entTierFree => 'Gratuit';

  @override
  String get entTierPro => 'Pro';

  @override
  String get entTierFounder => 'Fondateur';

  @override
  String entQuotaLabel(Object gb) {
    return 'Capacité de stockage : $gb Go';
  }

  @override
  String get entRestore => 'Restaurer l\'achat';

  @override
  String get entReceiptLabel => 'Reçu web (ticket base64)';

  @override
  String get entRestored => 'Restauré';

  @override
  String get entEditQuota => 'Ajuster le quota';

  @override
  String get entEditQuotaHint =>
      'Définis ton propre plafond de capacité de stockage (Go entiers ; vide pour annuler). Enregistrements chiffrés, photos et sauvegardes comptent ensemble.';

  @override
  String get entQuotaGbLabel => 'Quota (Go)';

  @override
  String get entQuotaReset => 'Rétablir la valeur par défaut';

  @override
  String get entPrivacyPromise =>
      'Exporter, chiffrer et supprimer sont gratuits pour toujours — l\'essentiel de la vie privée n\'est jamais payant.';

  @override
  String get bkSection => 'Sauvegarde cloud (E2EE)';

  @override
  String get bkAuto => 'Sauvegarde automatique (quotidienne)';

  @override
  String get bkNever => 'Jamais sauvegardé';

  @override
  String bkLast(Object time) {
    return 'Dernière sauvegarde : $time';
  }

  @override
  String get bkBackupNow => 'Sauvegarder maintenant';

  @override
  String get bkRestore => 'Restaurer depuis une sauvegarde…';

  @override
  String get bkPrivacyNote =>
      'Les sauvegardes sont envoyées chiffrées de bout en bout ; le serveur ne voit que du texte chiffré. La restauration n\'est jamais limitée par quota.';

  @override
  String bkDone(Object kb, Object pruned) {
    return 'Sauvegarde faite : $kb Ko ($pruned anciennes versions purgées)';
  }

  @override
  String get bkQuotaTitle => 'Capacité de stockage pleine';

  @override
  String bkQuotaBody(Object quota, Object used) {
    return 'Quota $quota Go, utilisé $used Go (enregistrements/photos/sauvegardes combinés). Améliore ton palier ou ajuste ton plafond dans l\'Adhésion.';
  }

  @override
  String get bkQuotaGoEnt => 'Aller à l\'Adhésion';

  @override
  String get bkNoVersions => 'Pas encore de versions sur le serveur';

  @override
  String get bkPickVersion => 'Choisir une version à restaurer';

  @override
  String get bkRestoreConfirmTitle => 'Restaurer la sauvegarde ?';

  @override
  String get bkRestoreConfirmBody =>
      'Le contenu de la sauvegarde fusionne dans la base locale (rien n\'est supprimé ; lignes homonymes résolues par le updated_at le plus récent).';

  @override
  String bkRestored(Object n) {
    return 'Restauration faite : $n lignes insérées/mises à jour';
  }

  @override
  String get pvSection => 'Défense de la vie privée';

  @override
  String get pvBreachTitle => 'Vérification de fuites d\'e-mails (HIBP)';

  @override
  String get pvBreachDesc =>
      'Les vérifications vont directement à haveibeenpwned.com (BYOK : ta propre clé API) — le serveur Abscondix ne les voit jamais. Déclenchement manuel uniquement, aucune interrogation en arrière-plan.';

  @override
  String get pvKeyOn => 'Clé configurée (les requêtes vont directement à HIBP)';

  @override
  String get pvKeyOff => 'Pas de clé API HIBP — vérification indisponible';

  @override
  String get pvKeyLabel => 'Clé API HIBP';

  @override
  String get pvKeySave => 'Enregistrer';

  @override
  String get pvKeyClear => 'Effacer';

  @override
  String get pvKeyHint =>
      'Obtiens une clé sur haveibeenpwned.com/API/Key (abonnement à partir de 3,95 \$/mois) ; stockée uniquement dans le stockage sécurisé de cet appareil, les requêtes vont d\'ici directement à HIBP.';

  @override
  String get pvNoKey =>
      'Aucune clé API HIBP configurée — saisis d\'abord ta clé ci-dessus (voir le guide)';

  @override
  String get pvBreachMissingNoKey =>
      'Le score exclut la dimension fuites (pas de clé HIBP) — configure-en une et vérifie pour l\'inclure.';

  @override
  String get pvNotChecked => 'Non vérifié — touche la ligne';

  @override
  String pvBreachCount(Object n) {
    return 'Trouvé dans $n fuites de données';
  }

  @override
  String get pvAddEmailLabel => 'Ajouter un e-mail';

  @override
  String get pvAdd => 'Ajouter';

  @override
  String get pvCheckAll => 'Vérifier tous les e-mails';

  @override
  String pvCheckFailed(Object msg) {
    return 'Échec de la vérification : $msg';
  }

  @override
  String get pvQuizTitle => 'Auto-évaluation';

  @override
  String get pvQAuthCount =>
      'Autorisations tierces actives (apps/sites/appareils)';

  @override
  String get pvQDeviceLevel =>
      'Habitude de vérifier les autorisations de l\'appareil';

  @override
  String get pvDevLevel0 => 'Je ne vérifie jamais';

  @override
  String get pvDevLevel1 => 'De temps en temps';

  @override
  String get pvDevLevel2 => 'Seulement en cas de problème';

  @override
  String get pvDevLevel3 => 'Je vérifie les autorisations régulièrement';

  @override
  String get pvQEmail2fa => 'L\'e-mail principal a le 2FA';

  @override
  String get pvQPasswordManager => 'Utiliser un gestionnaire de mots de passe';

  @override
  String get pvQAutolock => 'Verrouillage auto activé sur les appareils';

  @override
  String get pvQBackupHabit => 'Habitude de sauvegarde régulière';

  @override
  String get pvQPublicWifi =>
      'Prudence pour les opérations sensibles en Wi-Fi public';

  @override
  String get pvQBonus => 'Avoir une copie des données hors de l\'app (+5)';

  @override
  String get pvCompute => 'Calculer le score de confidentialité';

  @override
  String get pvGradeExcellent => 'Excellent';

  @override
  String get pvGradeGood => 'Bien';

  @override
  String get pvGradePass => 'Passable';

  @override
  String get pvGradeRisk => 'À risque';

  @override
  String pvCompare(Object last, Object now) {
    return 'Avant $last → maintenant $now';
  }

  @override
  String pvMissing(Object dims) {
    return 'Non mesuré : $dims (autres dimensions normalisées)';
  }

  @override
  String get pvDimBreach => 'Fuites';

  @override
  String get pvDimAuth => 'Autorisations';

  @override
  String get pvDimDevice => 'Appareil';

  @override
  String get pvDimBehavior => 'Comportement';

  @override
  String get pvRBreaches => 'L\'e-mail apparaît dans des fuites';

  @override
  String get pvRHighRisk => 'Fuites de plateformes à haut risque';

  @override
  String get pvRAuth => 'Trop d\'autorisations actives';

  @override
  String get pvRDevice => 'Vérifications d\'autorisations trop rares';

  @override
  String get pvShareHint => 'Capture et partage ton score de confidentialité';

  @override
  String get importBill => 'Importer des factures (CSV Alipay/WeChat)';

  @override
  String get language => 'Langue';

  @override
  String get layoutLockedItem => 'Requis';

  @override
  String get bellPreview => 'Aperçu';

  @override
  String get signOutTitle => 'Se déconnecter';

  @override
  String get signOutConfirm =>
      'La déconnexion confirme d\'abord la synchronisation avec le serveur : si synchronisé, toutes les données locales sont supprimées (la copie serveur est conservée) ; sinon, tu peux verrouiller ou te déconnecter (en perdant le non synchronisé).';

  @override
  String get signOutSyncChecking =>
      'Vérification de l\'état de synchronisation avec le serveur…';

  @override
  String get signOutWipeConfirm =>
      'Tes données sont synchronisées. Se déconnecter supprimera TOUTES les données locales de cet appareil (la copie serveur est conservée). Pour réutiliser l\'appareil, connecte-toi et synchronise. Se déconnecter ?';

  @override
  String get signOutUnsyncedBody =>
      'Certaines données ne sont pas synchronisées (échec de sync ou photos en cours d\'envoi). Se déconnecter maintenant les perdra définitivement. Tu peux verrouiller et te déconnecter après synchronisation.';

  @override
  String get signOutNoServerBody =>
      'Aucun serveur configuré ; les données locales n\'ont pas de copie cloud. Se déconnecter maintenant perdra TOUTES les données. Tu peux verrouiller, configurer la synchronisation et te déconnecter plus tard.';

  @override
  String get signOutLockBtn => 'Verrouiller plutôt (conserver les données)';

  @override
  String get signOutLockedToast =>
      'Verrouillé ; données conservées. Déconnecte-toi après la prochaine synchronisation réussie';

  @override
  String get signOutExitAnywayBtn =>
      'Se déconnecter quand même (perdre le non synchronisé)';

  @override
  String get signOutLoseConfirm =>
      'Les données non synchronisées seront définitivement perdues. Se déconnecter quand même ?';

  @override
  String get gateRecoverWithCode =>
      'Récupérer avec le code de récupération (phrase oubliée)';

  @override
  String get accRecoveryVerifyFailRetryTitle => 'Vérification échouée';

  @override
  String get accRecoveryVerifyFailRetry =>
      'Le code ne correspond pas — peut-être une erreur de transcription. Le réafficher pour une autre vérification ?';

  @override
  String get accRecoveryVerifyReshow => 'Réafficher';

  @override
  String get screenshotAllowTitle => 'Autoriser les captures d\'écran';

  @override
  String get screenshotAllowSub =>
      'Désactivé par défaut : Android bloque captures/enregistrements ; iOS masque le contenu pendant l\'enregistrement. Activé, le contenu peut être capturé (le coffre force toujours la protection quand son clair est visible).';

  @override
  String get accSwitchUseRecovery =>
      'Phrase oubliée ? Récupérer avec le code de récupération';

  @override
  String get accSwitchNeedUrlToken =>
      'Le chemin de récupération exige d\'abord l\'adresse du serveur et le jeton du compte';

  @override
  String get accSwitchRecovered =>
      'Récupéré avec le code de récupération ; nouvelle phrase définie';

  @override
  String get screenCaptureMask =>
      'Enregistrement d\'écran détecté — contenu masqué jusqu\'à la fin';

  @override
  String get wipeLocalTitle => 'Réinitialisation';

  @override
  String get wipeLocalDone => 'Réinitialisé comme une installation neuve';

  @override
  String get wipeInProgress => 'Effacement des données locales, patiente…';

  @override
  String wipeFailed(Object e) {
    return 'Échec de l\'effacement : $e\nRéessaie (aucun état intermédiaire n\'est conservé)';
  }

  @override
  String wipeLocalFailed(Object err) {
    return 'Échec de la réinitialisation : $err';
  }

  @override
  String get regPartialTitle => 'Compte créé, chiffrement non activé';

  @override
  String regPartialBody(Object err) {
    return 'Inscription incomplète : $err\n\nTon compte a été créé (jeton enregistré), mais la clé de chiffrement n\'est pas activée. Touche « Définir la phrase et activer » dans Gérer → Compte pour terminer ; le QR de migration sera indisponible jusque-là.';
  }

  @override
  String get cfgQrNeedE2ee =>
      'QR de migration indisponible tant que le chiffrement n\'est pas activé — utilise d\'abord « Définir la phrase et activer »';

  @override
  String get layoutUseDefault => 'Disposition par défaut';

  @override
  String get catTabExamKinds => 'Types d\'examen';

  @override
  String get catTabMetricKinds => 'Types d\'indicateur';

  @override
  String get kindListAdd => 'Ajouter un type';

  @override
  String get kindRemoveTitle => 'Retirer le type';

  @override
  String get kindDeleteAction => 'Supprimer';

  @override
  String get kindRemoveConfirm =>
      'Les types retirés disparaissent des menus ; l\'historique les montre toujours. Retirer ?';

  @override
  String get kindListHint =>
      'Dictionnaire des types (synchronisé) : les types ajoutés apparaissent dans le menu du formulaire correspondant.';

  @override
  String kindIdSubtitle(Object id) {
    return 'id $id (les renommages n\'affectent pas les enregistrements sauvegardés)';
  }

  @override
  String get kindNewNameLabel => 'Nouveau nom';

  @override
  String get catTabLocations => 'Lieux';

  @override
  String get locAddRoom => 'Nouvelle pièce';

  @override
  String get locAddSpot => 'Ajouter une suggestion de lieu';

  @override
  String locAddSpotOf(Object room) {
    return 'Ajouter un lieu sous « $room »';
  }

  @override
  String get locRemoveRoom => 'Retirer la pièce';

  @override
  String locRemoveRoomConfirm(Object room) {
    return 'Retirer la pièce « $room » retire aussi ses suggestions de lieux (objets enregistrés non affectés). Retirer ?';
  }

  @override
  String get locRemoveSpot => 'Retirer la suggestion';

  @override
  String locRemoveSpotConfirm(Object spot) {
    return 'Retirer la suggestion « $spot » ? (objets enregistrés non affectés)';
  }

  @override
  String get locDictHint =>
      'Dictionnaire des lieux (suggestions à deux niveaux) : suggestions de formulaire uniquement ; retirer des entrées n\'affecte jamais les objets enregistrés.';

  @override
  String get appLockedHint =>
      'Verrouillé — saisis la phrase maître pour déverrouiller';

  @override
  String get appUnlock => 'Déverrouiller';

  @override
  String get newCategoryInline => 'Nouvelle catégorie';

  @override
  String get themeTitle => 'Thème';

  @override
  String get themeAuto => 'Suivre le système';

  @override
  String get themeClassic => 'Sombre classique';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeInk => 'Encre';

  @override
  String get themeCeladon => 'Céladon';

  @override
  String get bellSwitchTitle => 'Cloche de rappel';

  @override
  String get bellSwitchSubtitle =>
      'Sonne à l\'heure du rappel ; touche la notification ou ouvre l\'app pour arrêter (flux audio d\'alarme système)';

  @override
  String get followSystem => 'Suivre le système';

  @override
  String get notTranslated => 'Pas encore traduit';

  @override
  String get sectionAccounts => 'Comptes';

  @override
  String get accountNew => 'Nouveau compte';

  @override
  String get accountEdit => 'Modifier le compte';

  @override
  String get accountName => 'Nom du compte';

  @override
  String get kindSavings => 'Épargne';

  @override
  String get kindCredit => 'Carte de crédit';

  @override
  String get kindVirtualWallet => 'Portefeuille virtuel';

  @override
  String get accountCurrency => 'Devise';

  @override
  String get accountInstitution => 'Établissement (optionnel)';

  @override
  String get initialBalance => 'Solde initial (CNY, peut être négatif)';

  @override
  String get targetBalance =>
      'Solde cible (la différence est enregistrée comme ajustement)';

  @override
  String get accBalanceInvalid =>
      'Solde invalide (négatif autorisé, jusqu\'à 2 décimales)';

  @override
  String get accountDeleteTitle => 'Supprimer le compte';

  @override
  String accountDeleteConfirm(Object name) {
    return 'Supprimer « $name » ?\nSes transactions restent (champ compte vidé) ; l\'écriture de solde initial est aussi supprimée.';
  }

  @override
  String get toastAccountNameRequired => 'Le nom du compte est obligatoire';

  @override
  String get setInitialBalance => 'Solde initial';

  @override
  String get accountPicker => 'Compte';

  @override
  String get uncategorizedFunds => 'Non catégorisé';

  @override
  String get transferTab => 'Virement';

  @override
  String transferFromAmount(Object symbol) {
    return 'Montant ($symbol)';
  }

  @override
  String get initialBalanceRow => 'Solde initial';

  @override
  String get balanceAdjustRow => 'Ajustement de solde';

  @override
  String balanceInline(Object amount) {
    return 'Solde $amount';
  }

  @override
  String transferToLine(Object name) {
    return 'Virement vers $name';
  }

  @override
  String get rateInvalid => 'Taux invalide (nombre positif)';

  @override
  String transferRateLabel(Object from, Object to) {
    return 'Taux (1 $from = $to)';
  }

  @override
  String get transferRateHint =>
      'Prérempli avec le taux du jour si disponible ; ajustable';

  @override
  String transferReceiveEstimate(Object symbol, Object amount) {
    return 'Reçu ≈ $symbol$amount';
  }

  @override
  String get transferFrom => 'Depuis';

  @override
  String get transferTo => 'Vers';

  @override
  String get transferSameAccount =>
      'Depuis et Vers ne peuvent pas être le même compte';

  @override
  String transferDone(Object filename) {
    return 'Paquet chiffré créé : $filename';
  }

  @override
  String get emptyMonth =>
      'Aucun enregistrement ce mois. Touche + pour en ajouter un';

  @override
  String get amountInvalid => 'Montant invalide (2 décimales max)';

  @override
  String get pickCategoryFirst => 'Choisis d\'abord une catégorie';

  @override
  String get amountLabel => 'Montant (CNY)';

  @override
  String get noteOptional => 'Note (facultatif)';

  @override
  String get today => 'Aujourd\'hui';

  @override
  String get save => 'Enregistrer';

  @override
  String yearLabel(Object year) {
    return '$year';
  }

  @override
  String get balance => 'Solde';

  @override
  String get ledgerSummaryIncome => 'Revenu';

  @override
  String get ledgerSummaryExpense => 'Dépense';

  @override
  String ledgerHeroSub(Object month, Object book, Object count) {
    return '$month · $book · $count livres';
  }

  @override
  String get ledgerDomainSettings => 'Réglages comptables';

  @override
  String get ledgerBookAll => 'Tout';

  @override
  String get ledgerDomainBooks => 'Livres · comptes · catégories';

  @override
  String get ledgerDomainBooksSub => 'Gère livres, comptes et catégories';

  @override
  String itemsSegVault(Object n) {
    return 'Coffre $n';
  }

  @override
  String get itemsDomainSettings => 'Réglages des objets';

  @override
  String get itemsDomainCats => 'Catégories et lieux d\'objets';

  @override
  String get itemsDomainCatsSub =>
      'Gère les catégories d\'objets et le dictionnaire de lieux';

  @override
  String get todayHeroTitle => 'Aujourd\'hui';

  @override
  String todayHeroSub(Object date, Object n, Object m) {
    return '$date · $n tâches · $m à suivre';
  }

  @override
  String todayDigestExpense(Object amount) {
    return 'Dépensé ce mois : $amount';
  }

  @override
  String todayTodoSummary(num n, num m) {
    return '$n tâches aujourd\'hui ($m en retard)';
  }

  @override
  String get todayViewAll => 'Tout voir (Agenda)';

  @override
  String todayDigestRemind(Object n) {
    return '$n rappels d\'objets';
  }

  @override
  String get segChecklist => 'Listes';

  @override
  String get segForget => 'Notes';

  @override
  String get paletteSearchBtn => 'Rechercher';

  @override
  String get paletteRecordGroup => 'Données';

  @override
  String get paletteRecordSub => 'enregistrement';

  @override
  String get setGroupAccountData => 'Compte et données';

  @override
  String get setGroupMe => 'Compte';

  @override
  String get setGroupMyData => 'Données';

  @override
  String get accDangerZone => 'Zone de danger';

  @override
  String get autoLockTitle => 'Verrouillage automatique';

  @override
  String get autoLockEnable => 'Verrouillage automatique';

  @override
  String get autoLockOnPause => 'Verrouiller en quittant l\'app';

  @override
  String get autoLockOnSystemLock => 'Verrouiller à l\'extinction de l\'écran';

  @override
  String get autoLockIdleLabel =>
      'Verrouiller après inactivité (app au premier plan non utilisée)';

  @override
  String get autoLockIdleNever => 'Jamais';

  @override
  String autoLockIdleMinutes(String n) {
    return '$n min';
  }

  @override
  String get autoLockIdleCustom => 'Personnalisé';

  @override
  String get autoLockIdleMinUnit => 'min';

  @override
  String get bioUnlockTitle => 'Déverrouillage biométrique rapide';

  @override
  String get bioUnlockSub =>
      'Empreinte/visage au lieu de la phrase maître (seule une clé de déverrouillage est stockée, pas la phrase)';

  @override
  String get bioUnlockNoLockHint =>
      'Aucun verrouillage automatique activé (ne se verrouille jamais), le déverrouillage rapide n\'est pas nécessaire';

  @override
  String get bioUnlockEnableTitle => 'Activer le déverrouillage biométrique';

  @override
  String get categoryPickerTitle => 'Choisir une catégorie';

  @override
  String get memberPicker => 'Membre';

  @override
  String get memberPickerNone => 'Non précisé';

  @override
  String get memberNameLabel => 'Nom du membre';

  @override
  String get bioUnlockEnableBody =>
      'Saisis la phrase maître pour vérification — seule une clé de déverrouillage (pas la phrase) sera stockée dans le stockage sécurisé de cet appareil, utilisée pour le déverrouillage rapide après vérification biométrique.';

  @override
  String get seedResetTitle => 'Reconstruire les données prédéfinies';

  @override
  String get seedResetSub =>
      'Reconstruit les livres/catégories/membres prédéfinis dans la langue actuelle (vos données ne sont pas touchées)';

  @override
  String get seedResetConfirm =>
      'Les préréglages seront réinitialisés aux noms de la langue actuelle (préréglages renommés et vos données conservés). Continuer ?';

  @override
  String seedResetDone(Object n) {
    return '$n lignes prédéfinies reconstruites';
  }

  @override
  String get bioUnlockAuthReason =>
      'Vérifie ta biométrie pour activer le déverrouillage rapide';

  @override
  String get bioUnlockOn => 'Déverrouillage biométrique activé';

  @override
  String get bioUnlockBtn => 'Déverrouiller par biométrie';

  @override
  String get bioUnlockNotAvail => 'Biométrie indisponible sur cet appareil';

  @override
  String get itemsSegVaultPlain => 'Coffre';

  @override
  String get setGroupSafety => 'Sécurité';

  @override
  String get setGroupLook => 'Personnaliser';

  @override
  String get setGroupAbout => 'Centre d\'aide';

  @override
  String get setGroupSecurity => 'Sécurité et comportement';

  @override
  String get setGroupSmart => 'Intelligent';

  @override
  String get setGroupSub => 'Abonnement';

  @override
  String get setFabPos => 'Position du bouton Ajouter';

  @override
  String get setFabLeft => 'Gauche';

  @override
  String get setFabLeftHint =>
      'Déplace le bouton « Ajouter » en bas à gauche (gaucher)';

  @override
  String get privacySectionName => 'Confidentialité';

  @override
  String get healthDomainCats => 'Types de santé';

  @override
  String get itemStatusInPlace => 'En place';

  @override
  String get itemStatusField => 'Statut';

  @override
  String get itemStatusLentOut => 'Prêté';

  @override
  String get itemStatusTransferred => 'Cédé';

  @override
  String get itemStatusConfiscated => 'Confisqué';

  @override
  String get itemStatusLost => 'Perdu';

  @override
  String get itemStatusDiscarded => 'Jeté';

  @override
  String get itemStatusConsumed => 'Consommé';

  @override
  String get itemStatusSold => 'Vendu';

  @override
  String get itemEventLend => 'Prêter';

  @override
  String get itemEventReturn => 'Retour';

  @override
  String get itemEventTransfer => 'Cédé';

  @override
  String get itemEventConfiscate => 'Confisqué';

  @override
  String get itemEventLose => 'Déclaré perdu';

  @override
  String get itemEventDiscard => 'Jeté';

  @override
  String get itemEventConsume => 'Consommé';

  @override
  String get itemEventSell => 'Vendu';

  @override
  String get itemEventNote => 'Note';

  @override
  String get reminderWarranty => 'Garantie';

  @override
  String get reminderValid => 'Valide jusqu\'au';

  @override
  String get reminderReturnDue => 'Retour dû';

  @override
  String get reminderTrial => 'Fin d\'essai';

  @override
  String get reminderPremium => 'Renouvellement auto.';

  @override
  String get reminderGrace => 'Expiré — vérifie le paiement';

  @override
  String get reminderClaim => 'Délai de déclaration';

  @override
  String get warrantyFilterLabel => 'Garantie';

  @override
  String get warrantyAll => 'Tous les objets';

  @override
  String get warrantyIn => 'Sous garantie';

  @override
  String get warrantyExpiring => 'Expire bientôt';

  @override
  String get warrantyExpired => 'Expirée';

  @override
  String warrantyLeft(Object n) {
    return '$n jours de garantie restants';
  }

  @override
  String warrantyExpiredAgo(Object n) {
    return 'Expirée depuis $n jours';
  }

  @override
  String get subTitle => 'Abonnements';

  @override
  String get subMonthlyTotal => 'Total mensuel';

  @override
  String get subYearlyTotal => 'Total annuel';

  @override
  String get subCycleMonthly => 'Mensuel';

  @override
  String get subCycleQuarterly => 'Trimestriel';

  @override
  String get subCycleYearly => 'Annuel';

  @override
  String subLastCharge(Object date) {
    return 'Dernier $date';
  }

  @override
  String subNextExpected(Object date) {
    return 'Prochain ~$date';
  }

  @override
  String subChargeCount(Object n) {
    return '$n prélèvements';
  }

  @override
  String get subEmpty => 'Aucun paiement récurrent détecté';

  @override
  String get subEmptyHint =>
      'Détecté quand la même note + le même montant apparaît au moins deux fois à intervalle stable. Mets le marchand dans la note (ex. « abonnement vidéo ») pour mieux détecter.';

  @override
  String get subToItem => 'Créer comme objet';

  @override
  String get subIgnore => 'Ignorer';

  @override
  String get subCreated =>
      'Objet d\'abonnement créé (rappels de renouvellement actifs)';

  @override
  String get subEntryTooltip => 'Abonnements';

  @override
  String get kindPhysical => 'Physique';

  @override
  String get kindVirtual => 'Virtuel';

  @override
  String get itemsTitle => 'Objets';

  @override
  String get filterAll => 'Tout';

  @override
  String get showTerminal => 'Afficher les sortis (cédés/jetés)';

  @override
  String get hideTerminal => 'Masquer les sortis';

  @override
  String get itemsEmpty => 'Aucun objet. Touche + pour ajouter';

  @override
  String get filterCategory => 'Catégorie';

  @override
  String get filterAllCategories => 'Toutes catégories';

  @override
  String get filterStatus => 'Statut';

  @override
  String get filterAllStatuses => 'Tous statuts';

  @override
  String get menuReturn => 'Retour';

  @override
  String get menuGiveAway => 'Donner';

  @override
  String get menuReportLost => 'Déclarer perdu';

  @override
  String get menuDiscard => 'Abandonner';

  @override
  String get menuRestore => 'Restaurer à « En place »';

  @override
  String get menuAddNote => 'Ajouter une note';

  @override
  String get menuHistory => 'Historique d\'événements';

  @override
  String restoreConfirm(Object name, Object status) {
    return '« $name » est actuellement $status. Le restaurer dans la liste principale ? L\'historique est conservé et une note de restauration est ajoutée automatiquement.';
  }

  @override
  String get restoreDone => 'Restauré';

  @override
  String daysOverdue(Object n) {
    return '$n jours de retard';
  }

  @override
  String get dueToday => 'Dû aujourd\'hui';

  @override
  String daysLeft(Object n) {
    return '$n jours restants';
  }

  @override
  String get itemNew => 'Nouvel objet';

  @override
  String get itemEdit => 'Modifier l\'objet';

  @override
  String get kindHint =>
      'Crée d\'abord de nouveaux types dans Gérer → Catégories d\'objets';

  @override
  String get fieldName => 'Nom';

  @override
  String get fieldCategory => 'Catégorie';

  @override
  String get fieldQuantity => 'Qté';

  @override
  String get fieldPrice => 'Prix (CNY)';

  @override
  String get fieldReturnDays => 'Essai (jours)';

  @override
  String get fieldAcquiredDate => 'Date d\'acquisition';

  @override
  String get fieldLocationRoom => 'Lieu · Où';

  @override
  String get fieldLocationSpot => 'Lieu · Où exactement';

  @override
  String get suggestionsHint => 'Touche pour remplir · Appui long pour retirer';

  @override
  String get noMatchHint =>
      'Aucune correspondance. Saisis librement (mémorisé à l\'enregistrement)';

  @override
  String removeRoomConfirm(Object name) {
    return 'Retirer la suggestion « $name » ?';
  }

  @override
  String get removeRoomImpact =>
      'Ses suggestions « Où exactement » sont aussi retirées. N\'affecte que les suggestions, pas les objets enregistrés.';

  @override
  String removeSpotConfirm(Object name) {
    return 'Retirer la suggestion « $name » ?';
  }

  @override
  String removeSpotImpact(Object room) {
    return 'N\'affecte que les suggestions sous « $room », pas les objets enregistrés.';
  }

  @override
  String get pickRoomFirst =>
      'Choisis d\'abord « Où » à gauche ; « Où exactement » suit';

  @override
  String get fieldWarranty => 'Garantie jusqu\'au';

  @override
  String get photoSectionTitle => 'Photos';

  @override
  String get photoAdd => 'Ajouter une photo';

  @override
  String get photoMissing => 'Pas sur cet appareil';

  @override
  String get photoMissingHint =>
      'Les photos se synchronisent chiffrées de bout en bout ; celle-ci n\'est pas encore arrivée — synchronise sur l\'appareil qui l\'a ajoutée, puis réessaie';

  @override
  String get photoPreviewTitle => 'Photo';

  @override
  String get photoDelete => 'Supprimer la photo';

  @override
  String get photoDeleteTitle => 'Supprimer la photo';

  @override
  String get photoDeleteConfirm =>
      'Supprimer cette photo ? La vignette de l\'objet part avec elle.';

  @override
  String get photoFileMissing =>
      'La photo n\'est ni sur cet appareil ni dans le canal cloud chiffré (récupération tentée ; synchronise sur l\'appareil qui l\'a ajoutée, puis réessaie)';

  @override
  String get fieldIssuer => 'Émetteur';

  @override
  String get fieldValidUntil => 'Valable jusqu\'au';

  @override
  String get unlimited => 'Sans expiration';

  @override
  String get unlimitedLabel => 'Sans expiration (long terme)';

  @override
  String get unset => 'Non défini';

  @override
  String get fieldWebsite => 'Site web';

  @override
  String get websiteHint => 'ex. www.iqiyi.com';

  @override
  String get fieldAccountRef => 'Compte lié';

  @override
  String get accountRefHint =>
      'Nom d\'utilisateur / téléphone / e-mail (ne stocke jamais de mots de passe ; utilise un gestionnaire)';

  @override
  String get fieldBalance => 'Solde (CNY)';

  @override
  String get autoRenew => 'Renouvellement auto.';

  @override
  String get toastNameRequired => 'Le nom est obligatoire';

  @override
  String get toastCategoryRequired => 'Choisis une catégorie';

  @override
  String get toastPriceInvalid => 'Prix invalide (2 décimales max)';

  @override
  String get toastBalanceInvalid => 'Solde invalide';

  @override
  String get btnUpdate => 'Mettre à jour';

  @override
  String get deleteItem => 'Supprimer';

  @override
  String get deleteItemTitle => 'Supprimer l\'élément';

  @override
  String deleteItemConfirm(Object name) {
    return 'Supprimer « $name » ?\nIl disparaît de la liste (l\'historique d\'événements reste en base).';
  }

  @override
  String recordEventTitle(Object name) {
    return '$name · Enregistrer l\'événement';
  }

  @override
  String get eventTypeLabel => 'Type d\'événement';

  @override
  String get eventOther => 'Autre (personnalisé)';

  @override
  String get customTypeLabel => 'Type personnalisé';

  @override
  String get customTypeHint => 'ex. Réparation / Nettoyage';

  @override
  String get eventDateLabel => 'Date de l\'événement';

  @override
  String get counterpartyLabel => 'Personne';

  @override
  String get counterpartyRequired => 'Personne';

  @override
  String get counterpartyHint => 'Prêté à / Donné à / Confisqué par';

  @override
  String get expectedReturnLabel => 'Retour attendu';

  @override
  String get toastTypeRequired => 'Choisis ou saisis un type d\'événement';

  @override
  String get toastCounterpartyRequired =>
      'La personne est obligatoire (prêté à / donné à / confisqué par)';

  @override
  String get toastReturnDateRequired => 'Choisis la date de retour prévue';

  @override
  String get btnRecord => 'Enregistrer';

  @override
  String get noteLabel => 'Note';

  @override
  String get itemCategoriesTitle => 'Catégories d\'objets';

  @override
  String get newKind => 'Nouveau type';

  @override
  String categoryWithCount(Object name, Object n) {
    return '$name ($n)';
  }

  @override
  String newTopCategoryKind(Object kind) {
    return 'Nouvelle principale ($kind)';
  }

  @override
  String get newKindTitle => 'Nom du nouveau type';

  @override
  String get disableKeepHistoryItems => 'Désactiver (éléments conservés)';

  @override
  String get defaultCategoryName => 'Autres';

  @override
  String eventsHistoryTitle(Object name) {
    return 'Historique d\'événements · $name';
  }

  @override
  String get noEvents => 'Aucun événement';

  @override
  String loadFailed(Object e) {
    return 'Échec du chargement : $e';
  }

  @override
  String expectedReturnOn(Object date) {
    return 'À rendre avant le $date';
  }

  @override
  String get cfgShowQr => 'QR de migration d\'appareil';

  @override
  String get cfgQrNeedSaved => 'Remplis d\'abord l\'URL du serveur et le jeton';

  @override
  String get cfgQrHint =>
      'Scanne le code (ou saisis ci-dessous le code d\'appairage à 8 chiffres), puis saisis la phrase maître sur le nouvel appareil. Code à usage unique, valable 10 minutes.';

  @override
  String get cfgQrInvalid => 'Code de configuration invalide';

  @override
  String cfgQrExpiry(Object t) {
    return 'Valable jusqu\'à $t (usage unique ; régénère après expiration)';
  }

  @override
  String get cfgQrLegacyHint =>
      'Ancien code de configuration importé (il contenait des identifiants). Pour la migration, préfère le nouveau code d\'appairage afin que les appareils restent identifiables individuellement.';

  @override
  String get cfgQrImported => 'Rempli — vérifie et touche Enregistrer';

  @override
  String get cfgQrScanHint =>
      'Vise le QR de configuration affiché sur l\'autre appareil';

  @override
  String scanCameraFailed(Object detail) {
    return 'Échec d\'initialisation de la caméra : $detail';
  }

  @override
  String get syncSaved => 'Enregistré';

  @override
  String get syncUnsaved => 'Non enregistré';

  @override
  String get syncNow => 'Synchroniser maintenant';

  @override
  String get syncNever => 'Jamais synchronisé';

  @override
  String get syncSyncing => 'Synchronisation…';

  @override
  String get syncNotConfigured => 'Non configuré';

  @override
  String syncOk(Object pushed, Object pulled) {
    return 'OK : envoyés $pushed / reçus $pulled';
  }

  @override
  String syncFailed(Object error) {
    return 'Erreur : $error';
  }

  @override
  String get importTitle => 'Importer';

  @override
  String get csvFileLabel => 'Factures CSV';

  @override
  String get pickCsv => 'Choisis un fichier de factures CSV';

  @override
  String get repick => 'Choisir un autre fichier';

  @override
  String get importHint =>
      'Prend en charge les exports CSV d\'Alipay / WeChat / Qianji / SuiShouJi / JD Finance (GBK et UTF-8).\nRemboursements, en attente, virements et lignes exclues sont ignorés automatiquement ; réimporter le même fichier indique 0 nouvelle ligne.';

  @override
  String get importUnrecognized =>
      'Format de facture non reconnu : aucun en-tête de source pris en charge trouvé.\nPris en charge : Alipay / WeChat / Qianji / SuiShouJi / JD Finance.\nAssure-toi d\'exporter le CSV d\'origine (pas réenregistré avec Excel).';

  @override
  String readFileFailed(Object e) {
    return 'Échec de lecture du fichier : $e';
  }

  @override
  String get noBook =>
      'Aucun livre disponible. Crées-en un dans Gérer d\'abord';

  @override
  String missingCategory(Object n) {
    return '$n lignes sans catégorie choisie (correspondance par défaut manquée). Choisis-en une ou utilise une autre catégorie.';
  }

  @override
  String get confirmImport => 'Importer';

  @override
  String importDone(Object added, Object dup, Object invalid) {
    return 'Import terminé : $added ajoutées, $dup doublons ignorés, $invalid non valides ignorés';
  }

  @override
  String summarySource(Object src) {
    return 'Source : $src';
  }

  @override
  String summaryImportable(Object n) {
    return '$n importables';
  }

  @override
  String summaryDup(Object n) {
    return '$n doublons';
  }

  @override
  String summaryNoMap(Object n) {
    return '$n sans catégorie';
  }

  @override
  String summarySkipped(Object n) {
    return '$n ignorés automatiquement (remboursement/en attente/exclus etc.)';
  }

  @override
  String get noCategoryLabel => 'Sans catégorie';

  @override
  String skipPrefix(Object reason) {
    return 'Ignoré : $reason';
  }

  @override
  String get dupRow => 'Doublon (même empreinte existante)';

  @override
  String get suspectedDup =>
      'Doublon probable : même heure et montant qu\'un enregistrement existant (note différente) — annule l\'import si c\'est le même';

  @override
  String get txnDetailTitle => 'Détails de la transaction';

  @override
  String get detailKind => 'Type';

  @override
  String get detailCategory => 'Catégorie';

  @override
  String get detailAmount => 'Montant';

  @override
  String get detailAccount => 'Compte';

  @override
  String get detailBalanceAfter => 'Solde après';

  @override
  String get detailTransferTo => 'Vers le compte';

  @override
  String get detailReceived => 'Reçu';

  @override
  String get detailRate => 'Taux';

  @override
  String rateOneTo(Object from, Object rate, Object to) {
    return '1 $from = $rate $to';
  }

  @override
  String get detailCurrency => 'Devise';

  @override
  String get detailNote => 'Note';

  @override
  String get detailTags => 'Étiquettes';

  @override
  String get detailOccurredAt => 'Survenu le';

  @override
  String get detailCreatedAt => 'Enregistré le';

  @override
  String get detailUuid => 'ID';

  @override
  String get noNote => 'Aucune note';

  @override
  String get kindTransferRow => 'Virement';

  @override
  String get detailDelete => 'Supprimer cette transaction';

  @override
  String get currentBalanceLabel => 'Solde actuel';

  @override
  String get accountTxns => 'Transactions';

  @override
  String get accountTxnsEmpty => 'Aucune transaction';

  @override
  String fromAccountLine(Object name) {
    return 'Depuis $name';
  }

  @override
  String get trashTitle => 'Corbeille';

  @override
  String get trashScopeLedger => 'Corbeille de comptabilité';

  @override
  String get trashScopeItems => 'Corbeille d\'objets';

  @override
  String get trashScopeHealth => 'Corbeille de santé';

  @override
  String get trashScopeToday => 'Corbeille d\'agenda';

  @override
  String get trashEmpty => 'La corbeille est vide';

  @override
  String get addFirstTxn => 'Ajouter la première écriture';

  @override
  String trashCount(Object n) {
    return '$n enregistrement(s) supprimé(s)';
  }

  @override
  String get trashSub =>
      'Les enregistrements supprimés restent ici et peuvent être restaurés à tout moment';

  @override
  String get restore => 'Restaurer';

  @override
  String get movedToTrash => 'Déplacé dans la corbeille';

  @override
  String selectionCount(num n) {
    return '$n sélectionnés';
  }

  @override
  String get selectionAll => 'Tout sélectionner';

  @override
  String deletedAtLine(Object time) {
    return 'Supprimé le $time';
  }

  @override
  String get trashTabDeleted => 'Supprimés';

  @override
  String get trashTabConflicts => 'Conflits';

  @override
  String get conflictEmpty => 'Aucun instantané de conflit';

  @override
  String get conflictSub =>
      'Les versions écrasées par des conflits de synchronisation sont conservées ici 30 jours et restaurables';

  @override
  String conflictLine(Object loser, Object winner) {
    return 'Version de $loser · écrasée sur $winner';
  }

  @override
  String get healthEmpty => 'Aucun dossier de santé';

  @override
  String get healthAdd => 'Ajouter une consultation';

  @override
  String get healthEdit => 'Modifier la consultation';

  @override
  String healthDatePick(Object date) {
    return 'Date de consultation $date';
  }

  @override
  String get healthOrg => 'Établissement';

  @override
  String get healthDepartment => 'Service';

  @override
  String get healthDoctor => 'Médecin';

  @override
  String get healthChiefComplaint => 'Motif de consultation';

  @override
  String get healthDiagnosis => 'Diagnostic (selon le médecin)';

  @override
  String get healthTreatment => 'Traitement et ordonnances';

  @override
  String get healthFollowupPick => 'Date de contrôle (facultatif)';

  @override
  String healthFollowupOn(Object date) {
    return 'Contrôle $date';
  }

  @override
  String get healthFollowupClear => 'Effacer la date de contrôle';

  @override
  String get healthNote => 'Note';

  @override
  String get healthVisitFallback => 'Consultation';

  @override
  String get healthFollowupGen => 'Créer le rendez-vous de contrôle';

  @override
  String get healthFollowupDone => 'Rendez-vous de contrôle créé';

  @override
  String healthFollowupSchTitle(Object where) {
    return 'Contrôle : $where';
  }

  @override
  String healthYearLabel(Object y) {
    return '$y';
  }

  @override
  String get healthConsentTitle => 'Activer les dossiers de santé';

  @override
  String get healthConsentAgree => 'Accepter et activer';

  @override
  String get healthConsentLater => 'Pas maintenant';

  @override
  String get healthConsentP1 =>
      'Ce qui est stocké : consultations, plans de médicaments et indicateurs, tous saisis manuellement par toi.';

  @override
  String get healthConsentP2 =>
      'Où c\'est stocké : uniquement sur cet appareil (chiffré localement) ; la synchronisation cloud des données de santé exige toujours le chiffrement de bout en bout.';

  @override
  String get healthConsentP3 =>
      'Conservation : entièrement sous ton contrôle — supprime n\'importe quel enregistrement ou toutes les données de santé à tout moment.';

  @override
  String get healthConsentP4 =>
      'Abscondix ne fournit ni avis médical, ni diagnostic, ni traitement. Cette fonction sert uniquement à l\'enregistrement et aux rappels.';

  @override
  String get healthTabVisits => 'Consultations';

  @override
  String get healthTabMetrics => 'Indicateurs';

  @override
  String get metricEmpty =>
      'Aucun indicateur — ajoute-en un pour filtrer par type';

  @override
  String get metricAdd => 'Ajouter un indicateur';

  @override
  String get metricTrendTitle => 'Tendances';

  @override
  String get metricEdit => 'Modifier l\'indicateur';

  @override
  String metricDatePick(Object date) {
    return 'Mesuré le $date';
  }

  @override
  String get metricTypeLabel => 'Type d\'indicateur';

  @override
  String get metricTypeBp => 'Tension artérielle';

  @override
  String get metricTypeGlucose => 'Glycémie';

  @override
  String get metricTypeWeight => 'Poids';

  @override
  String get metricTypeHeight => 'Taille';

  @override
  String get metricTypeHr => 'Fréquence cardiaque';

  @override
  String get metricTypeTemp => 'Température';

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
  String get metricValueLabel => 'Valeur';

  @override
  String get metricValueRequired => 'La valeur ne peut pas être vide';

  @override
  String get metricValueHint => 'ex. 120/80 ou 65,5';

  @override
  String get metricAll => 'Tous';

  @override
  String get metricLatest => 'Dernier';

  @override
  String get metricEarliest => 'Premier';

  @override
  String get metricCount => 'Nombre';

  @override
  String metricCountN(Object n) {
    return '$n entrées';
  }

  @override
  String syncWarnBadCipherSkip(Object n) {
    return '$n ligne(s) chiffrées avec une ancienne clé ignorées (données antérieures à un changement de clé côté serveur ; illisibles avec la clé de cet appareil, ignorées)';
  }

  @override
  String get syncWarnGatedStalePush =>
      'Échec d\'envoi des nouvelles routes (agenda/coffre/santé) — récupération automatique après la mise à jour du serveur, aucune action requise';

  @override
  String get syncWarnGatedStalePull =>
      'Échec de récupération des nouvelles routes (agenda/coffre/santé) — récupération automatique après la mise à jour du serveur, aucune action requise';

  @override
  String syncWarnPhotoBlobFailed(Object detail) {
    return 'Échec du canal photo : $detail';
  }

  @override
  String syncWarnPhotoBlobDropped(Object n) {
    return 'Le canal photo a écarté $n blob(s) ayant échoué à la vérification de hachage';
  }

  @override
  String get healthTabMeds => 'Médicaments';

  @override
  String get medEmpty => 'Aucun plan de médicaments';

  @override
  String get medAdd => 'Ajouter un médicament';

  @override
  String get medEdit => 'Modifier le médicament';

  @override
  String get medName => 'Médicament';

  @override
  String get medDosage => 'Dosage (ex. 1 comprimé 250 mg)';

  @override
  String get medTimes => 'Heures quotidiennes';

  @override
  String get medAddTime => 'Ajouter une heure';

  @override
  String medStartPick(Object date) {
    return 'Commence le $date';
  }

  @override
  String get medEndPick => 'Date de fin (vide = en cours)';

  @override
  String medEndsOn(Object date) {
    return 'jusqu\'au $date';
  }

  @override
  String get medEndClear => 'Effacer la date de fin';

  @override
  String get medOngoing => 'En cours';

  @override
  String get medRemind => 'Rappeler aux heures';

  @override
  String get medRemindOn => 'Rappel activé';

  @override
  String get healthTabExams => 'Examens';

  @override
  String get examEmpty => 'Aucun examen enregistré';

  @override
  String get examAdd => 'Ajouter un examen';

  @override
  String get examEdit => 'Modifier l\'examen';

  @override
  String examDatePick(Object date) {
    return 'Date d\'examen $date';
  }

  @override
  String get examKind => 'Type d\'examen';

  @override
  String get examKindExam => 'Bilan';

  @override
  String get examKindBlood => 'Prise de sang';

  @override
  String get examKindImaging => 'Imagerie';

  @override
  String get examKindOther => 'Autre';

  @override
  String get examOrg => 'Établissement';

  @override
  String get examItems => 'Items et résultats (un par ligne)';

  @override
  String get examConclusion => 'Conclusion';

  @override
  String examPhotoN(Object n) {
    return '$n photo(s)';
  }

  @override
  String exportRowsN(Object n) {
    return '$n lignes';
  }

  @override
  String get photoImageFilter => 'Images';

  @override
  String get photoSourceTakeCamera => 'Prendre une photo';

  @override
  String get photoSourceFromGallery => 'Choisir dans la photothèque';

  @override
  String get photoSourceTitle => 'Ajouter une photo';

  @override
  String get kitTitle => 'Kit d\'urgence';

  @override
  String get kitIntro =>
      'Prépare à l\'avance des données importantes pour qu\'un contact de confiance les reçoive si un accident t\'empêche d\'accéder à ton compte. Les demandes déclenchent un délai d\'attente ; tu peux opposer ton veto à tout moment et ton usage normal retarde automatiquement la libération. Les paquets sont chiffrés de bout en bout — le serveur ne peut pas les déchiffrer.';

  @override
  String get kitWaitDays => 'Jours d\'attente';

  @override
  String get kitWaitDaysCustom => 'Jours personnalisés';

  @override
  String kitWaitDaysInvalid(Object min, Object max) {
    return 'Le délai personnalisé doit être de $min-$max jours';
  }

  @override
  String kitMaterialBody(Object url, Object code) {
    return 'Dossier de réclamation du kit d\'urgence Abscondix\nLien de réclamation : $url\nCode de réclamation : $code\nOuvre le lien et saisis le code (après le délai d\'attente).';
  }

  @override
  String get kitWaitDaysHint =>
      'Les contacts doivent attendre N jours après la demande ; chaque ouverture de l\'app de ta part le repousse.';

  @override
  String get kitDaysUnit => 'jours';

  @override
  String get kitDomains => 'Périmètre du paquet';

  @override
  String get kitVaultPick =>
      'Entrées du coffre (désactivé par défaut ; les contacts détiendront ces identifiants en clair définitivement)';

  @override
  String get kitVaultEmpty => 'Aucune entrée dans le coffre pour l\'instant';

  @override
  String get kitNote => 'Message';

  @override
  String get kitNoteHint => 'Notes pour tes contacts (facultatif)';

  @override
  String get kitContacts => 'Contacts (1-3, chacun avec son délai)';

  @override
  String get kitAddContact => 'Ajouter un contact';

  @override
  String get kitClaimCode => 'Code de réclamation';

  @override
  String get kitRegenerate => 'Régénérer';

  @override
  String get kitSave => 'Empaqueter et enregistrer';

  @override
  String get kitSavedTitle =>
      'Empaqueté — remets maintenant le dossier de réclamation';

  @override
  String get kitClaimMaterialHint =>
      'Remets le dossier (lien + code) aux contacts par un autre canal ; il suffit d\'ouvrir le lien et de saisir le code (après le délai). Le code peut être régénéré en modifiant un contact — garde le dossier le plus récent.';

  @override
  String get kitSlotLabel => 'Emplacement';

  @override
  String get kitMaterialCopied => 'Remis, fermer';

  @override
  String get kitErrNoContact => 'Ajoute au moins un contact';

  @override
  String get kitErrNoContent =>
      'Sélectionne au moins un périmètre ou une entrée du coffre';

  @override
  String get kitStatusTitle => 'État du kit';

  @override
  String get kitBlobSize => 'Taille du paquet';

  @override
  String get kitUpdatedAt => 'Mis à jour';

  @override
  String get kitRequests => 'Demandes d\'accès';

  @override
  String get kitNoRequests => 'Aucune demande en attente';

  @override
  String get kitRequestedAt => 'Demandé';

  @override
  String get kitReadyAt => 'Libération';

  @override
  String get kitVeto => 'Veto';

  @override
  String get kitVetoDone => 'Demande rejetée';

  @override
  String get kitVetoFail => 'Échec du veto, réessaie';

  @override
  String get kitClaimMaterialTitle => 'Dossier de réclamation';

  @override
  String get kitMaterialsLocked => 'Coffre verrouillé — dossier indisponible';

  @override
  String get kitLoadFail =>
      'Échec du chargement des données du kit (réseau ou serveur indisponible)';

  @override
  String get kitRepack => 'Réempaqueter';

  @override
  String get kitDelete => 'Supprimer le kit';

  @override
  String get kitConfirmDelete =>
      'Les contacts ne pourront plus réclamer (le contenu déjà réclamé ne peut être révoqué). Supprimer ?';

  @override
  String get kitDeleted => 'Kit supprimé';

  @override
  String get kitDeleteFail => 'Échec de la suppression, réessaie';

  @override
  String get kitShareButton => 'Partager / Enregistrer l\'image';

  @override
  String get kitCopyButton => 'Copier le texte';

  @override
  String get kitCopiedDone => 'Dossier de réclamation copié';

  @override
  String get kitShareUnsupported =>
      'Partage système indisponible ici — utilise Copier le texte';

  @override
  String get kitContentTitle => 'Contenu du paquet';

  @override
  String get kitRowsUnit => 'lignes';

  @override
  String get kitVaultPickShort => 'Coffre';

  @override
  String get kitFilesSection =>
      'Fichiers du paquet (partagés par tous les kits)';

  @override
  String get kitFilesEmpty =>
      'Joins des fichiers arbitraires comme testaments ou contrats — stockés chiffrés ; les destinataires reçoivent les originaux dans files/ après réclamation';

  @override
  String get kitFilesAdd => 'Ajouter des fichiers';

  @override
  String get kitContentHint =>
      'Décomptes en direct de ta bibliothèque ; le réempaquetage automatique garde le paquet synchronisé (renommages, ajouts, suppressions et photos déclenchent).';

  @override
  String get kitAddNew => 'Nouveau kit d\'urgence';

  @override
  String get visitEmptyLight => 'Aucune consultation (examens ci-dessous)';

  @override
  String get kitEmptyHint =>
      'Aucun kit pour l\'instant — touche + en bas à droite pour créer le premier';

  @override
  String get kitLimitHint => 'Limite de kits atteinte';

  @override
  String get kitContactsUnit => 'contacts';

  @override
  String kitPendingN(Object n, Object date) {
    return '$n demande(s) en attente (la plus tôt $date)';
  }

  @override
  String get kitConfigure => 'Configurer le kit d\'urgence';

  @override
  String get kitEdit => 'Modifier';

  @override
  String get kitRepacked => 'Réempaqueté';

  @override
  String get kitUnlockToView => 'Déverrouille pour voir';

  @override
  String get kitUnlockPassphraseLabel => 'Phrase maître';

  @override
  String get kitUnlocked => 'Déverrouillé';

  @override
  String get kitUnlockFail => 'Phrase incorrecte ou échec du déverrouillage';

  @override
  String get kitClaimedOn => 'réclamé le';

  @override
  String get kitVetoedOn => 'rejeté le';

  @override
  String get receiptScanTooltip => 'Scanne un reçu pour ajouter la transaction';

  @override
  String get receiptScanBtn => 'Scanner le reçu';

  @override
  String get regNickLabel => 'Pseudo';

  @override
  String get regAvatarLabel => 'Avatar';

  @override
  String get accProfileEntry => 'Pseudo et avatar';

  @override
  String get accProfileRefreshServer =>
      'Actualiser le profil depuis le serveur';

  @override
  String get accProfileRefreshConfirm =>
      'Cela ne supprime que le cache local du profil et retélécharge pseudo/avatar depuis le serveur. Les autres données sont intactes. Continuer ?';

  @override
  String get accProfileRefreshDone => 'Profil actualisé depuis le serveur';

  @override
  String get accProfileRefreshMissing =>
      'Aucun profil sur le serveur ; enregistre-le d\'abord sur un autre appareil';

  @override
  String get accProfileSaved => 'Profil mis à jour';

  @override
  String get accProfileNeedName => 'Le pseudo ne peut pas être vide';

  @override
  String get layoutEditEntry => 'Modifier la disposition';

  @override
  String get avatarNotImage => 'Image invalide, choisis-en une autre';

  @override
  String get storageUsageTitle => 'Stockage (appareil / cloud)';

  @override
  String get storageLabelRecords => 'Enregistrements chiffrés';

  @override
  String get storageLabelFiles => 'Fichiers';

  @override
  String get storageLabelBackup => 'Sauvegardes';

  @override
  String get storageLabelSpace => 'Espace utilisé';

  @override
  String get storagePieTitle => 'Répartition du stockage cloud';

  @override
  String get storageCountHint =>
      'Les décomptes incluent la corbeille en attente de nettoyage ; les totaux cloud sont à l\'échelle du compte (tous appareils)';

  @override
  String get noteTitle => 'Note rapide';

  @override
  String get noteFieldTitle => 'Titre (facultatif)';

  @override
  String get noteFieldContent => 'Contenu';

  @override
  String get noteEmpty => 'Aucune note — touche + pour en écrire une';

  @override
  String get dataAddMedia => 'Photo / vidéo / audio / fichier';

  @override
  String get dataAddVault =>
      'Mot de passe / pièce d\'identité / carte bancaire…';

  @override
  String get dataAddPlace => 'Lieu';

  @override
  String get dataCatPhoto => 'Photos';

  @override
  String get dataCatVideo => 'Vidéos';

  @override
  String get dataCatAudio => 'Audio';

  @override
  String get dataCatFile => 'Fichiers';

  @override
  String get dataCatPlace => 'Lieux';

  @override
  String get dataCatAdd => 'Ajouter';

  @override
  String get dataCatOrderEdit => 'Ordre des catégories de la bibliothèque';

  @override
  String get vaultBoxEmpty =>
      'Le coffre est vide — choisis des entrées dans les onglets pour les y verrouiller';

  @override
  String get vaultBoxMoveOut => 'Sortir du coffre';

  @override
  String get vaultBoxPickTitle =>
      'Choisir une entrée à déplacer dans le coffre';

  @override
  String get dataEmptyTitle => 'Ta bibliothèque est vide';

  @override
  String get dataEmptyHint =>
      'Photos, mots de passe, pièces d\'identité, cartes, lieux, notes… range-les ici ; déplace les objets dans le coffre pour une protection renforcée.';

  @override
  String get singleTabTitle => 'Déjà ouvert dans un autre onglet';

  @override
  String get singleTabBody =>
      'Pour la sécurité des données, un seul onglet par navigateur est pris en charge. Retourne à l\'onglet ouvert ; après l\'avoir fermé, rafraîchis cette page.';

  @override
  String get storageTotalUsed => 'Total utilisé';

  @override
  String get storageUnlimited => 'illimité';

  @override
  String get storageCloudUnavailable =>
      'L\'usage cloud nécessite une session connectée (serveurs anciens non pris en charge)';

  @override
  String get receiptScanEmpty => 'Aucun texte de reçu reconnu';

  @override
  String get receiptScanNoAmount =>
      'Montant non reconnu, saisis-le manuellement';

  @override
  String get bellStyleTitle => 'Son de cloche';

  @override
  String get bellStyleMarimba => 'Marimba (par défaut)';

  @override
  String get bellStyleAlarm => 'Alarme en crescendo';

  @override
  String get bellStyleAscending => 'Montée claire';

  @override
  String get bellStyleBouncy => 'Staccato rebondissant';

  @override
  String get bellStyleDuet => 'Duo de marimba';

  @override
  String get bellStyleLullaby => 'Kalimba douce';

  @override
  String get ocrTurnToText => 'En texte';

  @override
  String get ocrResultTitle => 'Texte reconnu';

  @override
  String get ocrWriteIn => 'Écrire dans l\'enregistrement';

  @override
  String get ocrCopy => 'Copier';

  @override
  String get ocrEmpty => 'Aucun texte reconnu';

  @override
  String get ocrFailed =>
      'Échec de la reconnaissance ; réessaie ou saisis manuellement';

  @override
  String get ocrNotSupported =>
      'La reconnaissance de texte n’est pas prise en charge sur cet appareil';

  @override
  String get ocrFbLink => 'Imparfait ? Aide-nous à améliorer';

  @override
  String get ocrFbDialogTitle => 'Aider à améliorer la reconnaissance';

  @override
  String get ocrFbDialogBody =>
      'L’e-mail de retour est lu par notre équipe support ; les photos de reçus jointes servent uniquement à améliorer l’algorithme de reconnaissance. Tu peux vérifier ou retirer les pièces jointes dans ton appli mail avant l’envoi. Le contenu reconnu n’est jamais envoyé automatiquement — seuls les e-mails que tu envoies toi-même quittent ton appareil.';

  @override
  String get ocrFbGo => 'Continuer';

  @override
  String get ocrFbMailSubject =>
      '[OCR] Retour sur la qualité de reconnaissance';

  @override
  String ocrFbMailBody(Object platform, Object version) {
    return 'Décris le problème de reconnaissance (type de document, ce qui n’allait pas) :\n\n\nJoins la photo du document original (ajoute-la dans ton appli mail) — elle sert uniquement à améliorer l’algorithme de reconnaissance.\n\n—\nVersion de l’appli : $version\nPlateforme : $platform';
  }

  @override
  String get groupSectionTitle => 'Partage familial';

  @override
  String get groupPageTitle => 'Partage familial';

  @override
  String get groupEmpty => 'Aucun groupe';

  @override
  String get groupCreate => 'Créer un groupe';

  @override
  String get groupCreateHint => 'Nom du groupe (ex. Notre maison)';

  @override
  String get groupJoin => 'Rejoindre';

  @override
  String get groupJoinHint => 'Saisis le code d\'invitation';

  @override
  String get groupRoleReadwrite => 'Lecture et écriture';

  @override
  String get groupRoleReadonly => 'Lecture seule';

  @override
  String get groupMembersTitle => 'Membres';

  @override
  String get groupInvite => 'Inviter';

  @override
  String get groupInviteTitle => 'Inviter un membre';

  @override
  String get groupInviteHint =>
      'Envoie ce code ou ce QR à ta famille. À usage unique, valable 7 jours.';

  @override
  String get groupInviteRoleLabel => 'Droit du nouveau membre';

  @override
  String get groupCopyCode => 'Copier le code';

  @override
  String get groupCopied => 'Copié';

  @override
  String get groupCreated => 'Groupe familial créé';

  @override
  String get groupJoined => 'Groupe familial rejoint';

  @override
  String get groupLeave => 'Quitter';

  @override
  String get groupLeaveConfirm =>
      'Tu ne verras plus les données partagées de ce groupe.';

  @override
  String get groupDissolve => 'Dissoudre le groupe';

  @override
  String get groupDissolveConfirm =>
      'Tous les membres perdront l\'accès aux données partagées, de façon irréversible.';

  @override
  String get groupRemoveMember => 'Retirer le membre';

  @override
  String get groupRemoveConfirm =>
      'Le membre ne verra plus les données partagées.';

  @override
  String get groupMakeReadwrite => 'Passer en lecture-écriture';

  @override
  String get groupMakeReadonly => 'Passer en lecture seule';

  @override
  String get groupMeSuffix => ' (moi)';

  @override
  String get groupOwnerBadge => 'Propriétaire';

  @override
  String get bookShare => 'Partager avec le groupe familial';

  @override
  String get bookSharedTooltip => 'Partagé avec la famille';

  @override
  String get ledgerPickBook => 'Choisir le livre';

  @override
  String get ledgerMyBooks => 'Mes livres';

  @override
  String get ledgerFamilyBooks => 'Livres familiaux';

  @override
  String get groupInvitesManage => 'Gérer les invitations';

  @override
  String get groupInviteRevoke => 'Révoquer';

  @override
  String get groupInviteRevokeConfirm =>
      'Ce code d\'invitation sera invalidé immédiatement.';

  @override
  String get groupInviteNone => 'Aucune invitation active';

  @override
  String groupInviteUsed(Object used, Object max) {
    return 'Utilisées $used/$max';
  }

  @override
  String get groupRotating => 'Rotation de la clé partagée…';

  @override
  String get groupRotatedDone => 'Clé partagée renouvelée';

  @override
  String groupRotateFailed(Object error) {
    return 'Échec de la rotation : $error';
  }

  @override
  String get groupShareScope => 'Périmètre partagé';

  @override
  String get shareTreeEmpty => 'Rien ici pour l\'instant';

  @override
  String get shareRowInheritedTooltip =>
      'Couvert par un périmètre parent (domaine/catégorie) — retire d\'abord le partage parent pour ajuster cette entrée';

  @override
  String get shareTreeRecentLimit =>
      'Seules les 50 dernières entrées sont affichées';

  @override
  String get groupJoinOpenTitle => 'Autoriser les nouveaux membres';

  @override
  String get groupJoinOpenSub =>
      'Désactivé : tous les codes d\'invitation sont suspendus ; les membres existants ne sont pas affectés';

  @override
  String get inviteStatusActive => 'Active';

  @override
  String get inviteStatusUsed => 'Entièrement utilisée';

  @override
  String get inviteStatusExpired => 'Expirée';

  @override
  String get inviteStatusRevoked => 'Révoquée';

  @override
  String get groupRoleReadwriteSub =>
      'Peut ajouter des enregistrements, modifier et partager son propre contenu';

  @override
  String get groupRoleReadonlySub => 'Consulter le contenu partagé uniquement';

  @override
  String get groupScanJoin => 'Scanner pour rejoindre';

  @override
  String get inviteShowQr => 'Afficher le code QR';

  @override
  String get groupMembersLoadError =>
      'Échec du chargement — si tu as été retiré du groupe, les copies locales ne sont que référentielles (efface-les dans Gestion des données)';

  @override
  String get regModeInvite => 'Code d\'invitation';

  @override
  String get regEmail => 'E-mail';

  @override
  String get regSendCode => 'Envoyer le code';

  @override
  String get regModeOpen => 'Inscription ouverte';

  @override
  String get regVCodeLabel => 'Code e-mail';

  @override
  String get regOpenModeHint =>
      'Code envoyé. Saisis le code reçu pour terminer l\'inscription ; les échecs affichent la raison du serveur (fenêtre fermée / quota atteint).';

  @override
  String get accRegisterBody =>
      'URL du serveur + code d\'invitation (à usage unique, émis par l\'admin) + mot de passe maître. Configure sync et chiffrement d\'un coup.';

  @override
  String get regSubmit => 'S\'inscrire';

  @override
  String get regDoneTitle => 'Inscrit — synchronisation configurée';

  @override
  String regDoneUser(Object id) {
    return 'ID utilisateur : $id';
  }

  @override
  String get regDoneNext =>
      'Jeton enregistré (copie ci-dessus ; récupérable via Gérer → Compte → Réglages du code d\'appairage). Le chiffrement est activé et la première synchronisation est faite — rien d\'autre à faire.';

  @override
  String get regDoneNextV2 =>
      'Mot de passe défini, chiffrement activé, première synchronisation terminée.\n\nPour te connecter sur un autre appareil, génère un code d\'appairage dans Mes appareils.';

  @override
  String get regSwitchTitle =>
      'Changer de compte ? Des données locales existent';

  @override
  String get regSwitchBody =>
      'Cet appareil contient encore les données et clés du compte actuel. Changer maintenant enverrait ces données au nouveau compte à la prochaine synchronisation. Recommandé : efface les données locales (la copie serveur de l\'ancien compte reste intacte), définis une nouvelle phrase maître et synchronise.';

  @override
  String get regSwitchWipe => 'Effacer et changer';

  @override
  String get accRegister => 'Créer un compte';

  @override
  String get accCodeHint =>
      'Code d\'invitation à usage unique émis par l\'admin dans la console — sert à créer un nouveau compte';

  @override
  String get accNewPassHint =>
      '8 caractères min. ; chiffre tes données — réinitialisable avec le code de récupération si perdu';

  @override
  String get accFieldUrl => 'URL du serveur';

  @override
  String get accFieldInviteCode => 'Code d\'invitation';

  @override
  String get accFieldToken => 'Jeton du compte';

  @override
  String get accFieldMasterPass => 'Mot de passe maître';

  @override
  String get accScanLogin => 'Scanner pour se connecter';

  @override
  String get accPairGenerate => 'Se connecter sur le web (code)';

  @override
  String get accPairLoginWeb => 'Se connecter avec un code';

  @override
  String get accPairCodeLogin => 'Se connecter';

  @override
  String get accPairCodeLabel => 'Code de jumelage';

  @override
  String get accPairCodeHint =>
      'Génère un code à 8 chiffres sur un téléphone connecté. Valable 10 minutes, à usage unique.';

  @override
  String get accPairLoginBody =>
      'Saisis le code d\'appairage de ton téléphone et la phrase maître. Le code s\'échange seulement contre un jeton de session ; les données exigent toujours la phrase maître. Les données locales du compte actuel seront effacées (serveur intact), puis le compte restauré.';

  @override
  String get accPairCodeTitle => 'Code de jumelage web';

  @override
  String accPairCodeExpires(Object time) {
    return 'Valable jusqu\'à $time';
  }

  @override
  String get accPairCodeCopy => 'Copier';

  @override
  String get accPairCodeCopied => 'Code copié';

  @override
  String get accPairCodeRefresh => 'Actualiser le code';

  @override
  String get accPairCodeInvalid => 'Code invalide ; générez-en un nouveau';

  @override
  String get accPairCodeExpired => 'Code expiré ; actualisez et réessayez';

  @override
  String get accPairLocked => 'Trop de tentatives. Réessaie dans 15 minutes.';

  @override
  String get accNeedFields =>
      'Remplissez tous les champs (mot de passe ≥ 8 caractères)';

  @override
  String get accLoginTitle => 'Connexion';

  @override
  String get accLoginNeedFields => 'Veuillez remplir tous les champs';

  @override
  String get accLoginBody =>
      'Saisis le mot de passe maître pour te connecter (identifiants du QR)';

  @override
  String accResendIn(Object s) {
    return 'Renvoyer dans $s s';
  }

  @override
  String accCodeSent(Object delivery) {
    return 'Code envoyé ($delivery)';
  }

  @override
  String get accSwitch => 'Changer de compte';

  @override
  String get devicesPairCodeExpires => 'Valide jusqu\'au';

  @override
  String get accAddDevice => 'Ajouter un appareil';

  @override
  String get devicesTitle => 'Mes appareils';

  @override
  String get devicesEmpty =>
      'Aucun appareil appairé (celui-ci ne s\'est pas connecté par code d\'appairage, ou le serveur est ancien)';

  @override
  String devicesLoadFail(Object e) {
    return 'Échec du chargement : $e';
  }

  @override
  String get devicesUnsupported =>
      'Serveur trop ancien ; la gestion des appareils n\'est pas prise en charge';

  @override
  String get deviceCurrent => 'Actuel';

  @override
  String deviceLastUsed(Object t) {
    return 'Dernière activité : $t';
  }

  @override
  String get deviceRevoke => 'Révoquer';

  @override
  String get deviceRevokeTitle => 'Révoquer la session de l\'appareil';

  @override
  String get deviceRevokeBody =>
      'Après révocation, la synchronisation de cet appareil s\'arrête immédiatement ; ses données locales (photos et clés comprises) seront effacées automatiquement à sa prochaine mise en ligne (irréversible). L\'appareil doit être en ligne pour l\'effacement.';

  @override
  String get deviceRevokeCurrentBody =>
      'Ceci est l\'appareil ACTUEL ! Après révocation, la synchronisation s\'arrête et TOUTES les données locales (photos et clés comprises) seront effacées à la prochaine mise en ligne (irréversible). Vérifie qu\'il ne reste rien de nécessaire localement.';

  @override
  String get deviceRevoked => 'Appareil révoqué';

  @override
  String get deviceRevokeCurrentDone =>
      'Appareil actuel révoqué — les données locales seront effacées à la prochaine synchronisation ; réappaire pour continuer';

  @override
  String get syncLocked => 'Verrouillé';

  @override
  String get syncSessionRevoked =>
      'Cet appareil a été révoqué à distance — les données locales ont été effacées ; réappaire ou reconnecte-toi';

  @override
  String get accRecoverTitle => 'Récupérer le jeton de synchronisation';

  @override
  String get accRecoverBody =>
      'Récupère ton jeton via un code envoyé à ton e-mail lié (l\'ancien jeton est révoqué ; les données exigent toujours ta phrase maître)';

  @override
  String get accRecoverSendCode => 'Envoyer le code';

  @override
  String get accRecoverCodeHint =>
      'Saisis le code à 6 chiffres reçu par e-mail';

  @override
  String get accRecoverCodeSent => 'Code envoyé (si cet e-mail a un compte)';

  @override
  String get accRecoverSubmit => 'Vérifier et réémettre';

  @override
  String get accRecoverDone =>
      'Nouveau jeton émis — saisis ta phrase maître à l\'étape suivante';

  @override
  String get accEmailLoginWrongPass =>
      'Mot de passe incorrect, veuillez réessayer';

  @override
  String get accEmailLoginTitle => 'Connexion par e-mail';

  @override
  String get accEmailLoginSend => 'Envoyer le code de jumelage';

  @override
  String get accEmailLoginBody =>
      'Saisis ton e-mail lié ; un code d\'appairage sera envoyé (valable 10 minutes)';

  @override
  String get accEmailLoginCodeSent =>
      'Code envoyé ; vérifiez votre boîte de réception';

  @override
  String get accEmailLoginCodeHint =>
      'Code de jumelage de l\'e-mail (valide 10 min)';

  @override
  String get accEmailLoginStep2Body =>
      'Saisis le code d\'appairage de l\'e-mail et ton mot de passe maître';

  @override
  String get accLoginDone => 'Connecté';

  @override
  String get accRecoverEntry => 'Récupérer le jeton';

  @override
  String get accSwitchBody =>
      'Les données locales du compte actuel seront effacées (serveur intact) ; puis le nouveau compte est configuré, sa clé restaurée avec la phrase maître et synchronisée.';

  @override
  String get accSwitchTokenHint =>
      'Le jeton du compte : affiché une fois à l\'inscription, copiable via « Réglages du code d\'appairage » sur l\'ancien appareil, ou importé en scannant son QR de migration';

  @override
  String get accSwitchPassHint => 'Phrase maître de ce compte';

  @override
  String get accSwitchDone => 'Compte changé';

  @override
  String get accDelete => 'Supprimer le compte';

  @override
  String get accDeletePassHint =>
      'Saisissez votre mot de passe maître pour confirmer';

  @override
  String get accDeleteWrongPass => 'Mot de passe maître incorrect';

  @override
  String get accDeleteWarning =>
      'ATTENTION : ① TOUTES les données de ce compte sur le serveur (sync / photos / sauvegardes / groupes partagés) seront définitivement supprimées ; ② les droits achetés (palier, durée) sont remis à zéro, irrécupérables ; ③ données et réglages locaux aussi effacés. Supprimer quand même ?';

  @override
  String get accDeleteNoConfig => 'Aucun compte configuré sur cet appareil';

  @override
  String get accDeleteDone => 'Compte supprimé ; appareil réinitialisé';

  @override
  String get accLock => 'Verrouiller';

  @override
  String get accSignOutDone =>
      'Déconnecté : les données locales de cet appareil ont été effacées';

  @override
  String get wipeLocalConfirmNew =>
      'Efface TOUTES les données et la configuration locales pour rétablir l\'état d\'installation neuve. Les données du serveur restent intactes. Continuer ?';

  @override
  String get gateSwitchRecover =>
      'Récupérer avec le jeton de compte (changer de compte)';

  @override
  String get gateSwitchRecoverHint =>
      'Tu as ton jeton et ta phrase maître ? Restaure cet appareil directement depuis le serveur — pas de réinitialisation nécessaire.';

  @override
  String get gateNoRecoveryHint =>
      'Aucune clé récupérable sur cet appareil (enveloppe locale et configuration serveur absentes) ; la phrase ne peut pas déverrouiller.';

  @override
  String get gateResetTitle => 'Réinitialiser l\'appareil';

  @override
  String get gateResetBody =>
      'Efface toutes les données et réglages locaux, retour à l\'installation neuve (serveur intact). C\'est la seule sortie. Réinitialiser ?';

  @override
  String get subCloudBackup => 'Sauvegarde cloud';

  @override
  String get accBadToken =>
      'Jeton invalide ou serveur injoignable ; vérifie l\'URL du serveur et le jeton du compte';

  @override
  String get accAdminTokenRejected =>
      'C\'est le jeton admin (SYNC_TOKEN) et il ne peut pas se connecter en tant que compte — utilise un jeton utilisateur (console/inscription)';

  @override
  String get quickCaptureTxn => 'Ajouter une écriture';

  @override
  String get quickCaptureItem => 'Ajouter un objet';

  @override
  String get quickCaptureVault => 'Ajouter une entrée au coffre';

  @override
  String get placeFavAdd => 'Ajouter un lieu';

  @override
  String get clNew => 'Nouvelle liste';

  @override
  String get shareTreeOwnerScoped => 'Partagé par le propriétaire';

  @override
  String get quickCaptureSchedule => 'Ajouter un événement';

  @override
  String get quickCaptureHealthVisit => 'Consultation';

  @override
  String get quickCaptureHealthMetric => 'Indicateur';

  @override
  String get quickCaptureHealthMed => 'Médicament';

  @override
  String get quickCaptureHealthExam => 'Examen';

  @override
  String get segBasic => 'Essentiels';

  @override
  String get segDetail => 'Détails';

  @override
  String get segExtra => 'Plus';

  @override
  String get segLink => 'Liens et rappels';

  @override
  String get emptyTasksHint =>
      'Cette carte de tâche disparaît dès ton premier enregistrement';

  @override
  String get importBillTask => 'Importer des factures';

  @override
  String get accStatusTitle => 'État du compte';

  @override
  String get accAccountManage => 'Gestion du compte';

  @override
  String get errAccNameEmpty => 'Le nom du compte est obligatoire';

  @override
  String get errAccKindUnknown => 'Type de compte inconnu';

  @override
  String get errAccCurrencyUnknown => 'Devise inconnue (jeu commun)';

  @override
  String get errAccNotFound => 'Compte introuvable ou supprimé';

  @override
  String get errAccTransferSame =>
      'Les comptes du virement doivent être différents';

  @override
  String get errAccAmountPositive => 'Le montant doit être positif';

  @override
  String get errAccToAmountPositive => 'Le montant reçu doit être positif';

  @override
  String get errTxnKindInvalid => 'Doit être dépense ou revenu';

  @override
  String get errTxnAmountPositiveInt =>
      'Le montant doit être un entier positif (centimes)';

  @override
  String get errTxnRefMissing => 'Livre/catégorie obligatoire';

  @override
  String get errBookNameEmpty => 'Le nom du livre est obligatoire';

  @override
  String get errCatNameEmpty => 'Le nom de la catégorie est obligatoire';

  @override
  String get errCatKindInvalid =>
      'Le type de catégorie doit être dépense ou revenu';

  @override
  String get errShareConflictAncestor =>
      'Cet élément est couvert par un partage de niveau supérieur (domaine/catégorie) — supprime d\'abord le partage supérieur';

  @override
  String get errHibpKeyInvalid =>
      'Clé API HIBP invalide (vérifie l\'abonnement et la clé)';

  @override
  String get errHibpRateLimited =>
      'Limite de requêtes HIBP atteinte — réessaie plus tard';

  @override
  String errHibpQueryFailed(Object status) {
    return 'Échec de la recherche de fuites (HTTP $status)';
  }

  @override
  String errHibpPasswordCheckFailed(Object status) {
    return 'Échec de la vérification du mot de passe (HTTP $status)';
  }

  @override
  String get errHibpEmailInvalid => 'Format d\'e-mail invalide';

  @override
  String errKitContactsRange(Object max) {
    return 'Les contacts doivent être entre 1 et $max';
  }

  @override
  String get errKitSlotDuplicate =>
      'Emplacements de contact en double — ajuste et réessaie';

  @override
  String get errKitConfigUnavailable =>
      'Configuration locale indisponible (clé verrouillée ou non configurée)';

  @override
  String get errFcDirectionUnknown => 'Le sens doit être dépense ou revenu';

  @override
  String get errFcAmountPositive =>
      'Le montant doit être un entier positif (centimes)';

  @override
  String get errFcDateFormat => 'La date doit être au format yyyy-MM-dd';

  @override
  String get errFcRepeatUnknown => 'Répétition inconnue';

  @override
  String get errFcUntilFormat =>
      'La fin de répétition doit être au format yyyy-MM-dd';

  @override
  String get errFcUntilBeforeDate =>
      'La fin de répétition ne peut pas précéder la date prévue';

  @override
  String get errFcCertaintyUnknown => 'Niveau de certitude inconnu';

  @override
  String get trashDomainForecast => 'Budget';

  @override
  String get ledgerSegBudget => 'Budget';

  @override
  String get quickCaptureForecast => 'Ajouter une prévision';

  @override
  String get fcHint =>
      'Les prévisions ne sont que des estimations et peuvent différer des résultats réels ; elles ne sont jamais enregistrées automatiquement comme transactions.';

  @override
  String get fcPeriodTitle => 'Attendu cette période';

  @override
  String get fcExpectedNet => 'Net attendu';

  @override
  String get fcProjectionTitle => 'Projection de solde';

  @override
  String get fcScenarioConservative => 'Conservateur';

  @override
  String get fcScenarioNeutral => 'Neutre';

  @override
  String get fcScenarioOptimistic => 'Optimiste';

  @override
  String fcLowestAt(Object date, Object amount) {
    return 'Plus bas le $date · $amount';
  }

  @override
  String fcShortfall(Object date, Object amount) {
    return 'Découvert projeté de $amount le $date — les sorties engagées pourraient dépasser ton solde';
  }

  @override
  String fcHorizonDays(Object n) {
    return '$n prochains jours';
  }

  @override
  String get fcGroupExpired => 'Expirées';

  @override
  String fcGroupSoonDays(Object n) {
    return '$n prochains jours';
  }

  @override
  String get fcGroupPeriod => 'Cette période';

  @override
  String get fcGroupLater => 'Plus tard';

  @override
  String get fcCertaintyCommitted => 'Fixe';

  @override
  String get fcCertaintyLikely => 'Probable';

  @override
  String get fcCertaintyPossible => 'Possible';

  @override
  String get fcRepeatNone => 'Une fois';

  @override
  String get fcRepeatWeekly => 'Hebdomadaire';

  @override
  String get fcRepeatMonthly => 'Mensuelle';

  @override
  String get fcRepeatQuarterly => 'Trimestrielle';

  @override
  String get fcRepeatYearly => 'Annuelle';

  @override
  String get fcFormNew => 'Nouvelle prévision';

  @override
  String get fcFormEdit => 'Modifier la prévision';

  @override
  String get fcFieldAmount => 'Montant (yuans)';

  @override
  String get fcFieldCategory => 'Catégorie';

  @override
  String get fcCategoryUnset => 'Non classé';

  @override
  String get fcFieldExpectedDate => 'Date prévue';

  @override
  String get fcFieldRepeat => 'Répétition';

  @override
  String get fcFieldRepeatUntil => 'Répéter jusqu\'au';

  @override
  String get fcRepeatUntilUnset => 'Sans date de fin';

  @override
  String get fcFieldCertainty => 'Certitude';

  @override
  String get fcFieldAccount => 'Compte';

  @override
  String get fcAccountUnset => 'Non spécifié';

  @override
  String get fcFieldNote => 'Note';

  @override
  String get fcAmountInvalid => 'Le montant doit être un nombre positif';

  @override
  String get fcFixedHint =>
      'Les charges fixes reviennent généralement chaque mois — une répétition mensuelle convient mieux';

  @override
  String get fcDeleteTitle => 'Supprimer la prévision';

  @override
  String get fcDeleteConfirm =>
      'Elle sera déplacée dans la corbeille et restaurable à tout moment.';

  @override
  String get fcDetailTitle => 'Détail de la prévision';

  @override
  String get fcNextOccurrence => 'Prochaine échéance';

  @override
  String get fcRecordNow => 'Enregistrer maintenant';

  @override
  String get fcRecordHint =>
      'Préremplit le formulaire de transaction — rien n\'est enregistré avant ta confirmation.';

  @override
  String get fcEmpty =>
      'Aucune prévision. Touche + pour ajouter loyer, salaire, prime et plus.';

  @override
  String get fcPurge => 'Purger les expirées';

  @override
  String fcPurgeDone(Object n) {
    return '$n purgées';
  }

  @override
  String get fcPurgeNone => 'Rien d\'expiré';

  @override
  String get fcExpiredTag => 'Expirée (non enregistrée)';

  @override
  String get errVisitDateFormat =>
      'La date de consultation doit être au format yyyy-MM-dd';

  @override
  String get errVisitFollowupDateFormat =>
      'La date de contrôle doit être au format yyyy-MM-dd';

  @override
  String get errMetricDateFormat =>
      'La date de mesure doit être au format yyyy-MM-dd';

  @override
  String get errMetricTypeEmpty => 'Le type d\'indicateur est obligatoire';

  @override
  String get errMetricValueEmpty => 'La valeur est obligatoire';

  @override
  String errMedTimesCount(Object max) {
    return 'Les prises quotidiennes doivent être de 1 à $max';
  }

  @override
  String get errMedTimeFormat => 'L\'heure doit être au format HH:mm';

  @override
  String get errMedStartDateFormat =>
      'La date de début doit être au format yyyy-MM-dd';

  @override
  String get errMedEndDateFormat =>
      'La date de fin doit être au format yyyy-MM-dd';

  @override
  String get errMedEndBeforeStart =>
      'La date de fin ne peut pas précéder la date de début';

  @override
  String get errExamDateFormat =>
      'La date d\'examen doit être au format yyyy-MM-dd';

  @override
  String get errExamKindEmpty => 'Le type d\'examen est obligatoire';

  @override
  String get errItemKindEmpty => 'Le type est obligatoire';

  @override
  String get errItemRefEmpty => 'L\'objet est obligatoire';

  @override
  String get errItemNameEmpty => 'Le nom de l\'objet est obligatoire';

  @override
  String get errItemCategoryEmpty => 'La catégorie est obligatoire';

  @override
  String get errItemQuantityMin => 'La quantité doit être ≥ 1';

  @override
  String get errItemReturnDaysMin =>
      'Les jours de retour/essai doivent être ≥ 1';

  @override
  String get errItemStatusEmpty => 'Le statut est obligatoire';

  @override
  String get errItemNotFound => 'Objet introuvable ou supprimé';

  @override
  String get errEventTypeEmpty => 'Le type d\'événement est obligatoire';

  @override
  String get errEventDateFormat => 'La date doit être au format yyyy-MM-dd';

  @override
  String get errEventReturnDateFormat =>
      'La date de retour prévue doit être au format yyyy-MM-dd';

  @override
  String get errIcatNameEmpty => 'Le nom de la catégorie est obligatoire';

  @override
  String get errIcatKindEmpty => 'Le type est obligatoire';

  @override
  String get errSchTitleEmpty => 'Le titre est obligatoire';

  @override
  String get errSchDateFormat => 'La date doit être au format yyyy-MM-dd';

  @override
  String get errSchTimeFormat => 'L\'heure doit être au format HH:mm';

  @override
  String get errSchKindUnknown => 'Type inconnu';

  @override
  String get errSchRepeatUnknown => 'Répétition inconnue';

  @override
  String get errVltSiteEmpty => 'Le nom est obligatoire';

  @override
  String get errVltUserEmpty => 'Le compte est obligatoire';

  @override
  String get errVltSecretEmpty => 'Le secret/numéro est obligatoire';

  @override
  String get errVltTypeUnknown => 'Type d\'entrée inconnu';

  @override
  String get errVltTotpBase32 => 'Le secret TOTP doit être en Base32';

  @override
  String get errMkPassSet =>
      'La phrase secrète est déjà définie (utilise la fonction de changement)';

  @override
  String get errMkPassUnset => 'La phrase secrète n\'est pas encore définie';

  @override
  String get errMkUnavailable =>
      'Chiffrement non prêt — restaure avec la phrase secrète';

  @override
  String get errGkInviteBad =>
      'Code d\'invitation incorrect ou enveloppe endommagée';

  @override
  String get errGkEnvelopeBad =>
      'Impossible d\'ouvrir l\'enveloppe du groupe (clé incompatible ou non destinataire)';

  @override
  String get errGkContentBad => 'Contenu de l\'enveloppe du groupe invalide';

  @override
  String get errCbKeyUnavailable =>
      'Chiffrement non prêt (restaure d\'abord avec la phrase secrète)';

  @override
  String get errCbFormatBad =>
      'Le format du contenu de sauvegarde ne correspond pas';

  @override
  String get errNetUnreachable =>
      'Impossible de joindre le serveur. Vérifiez la connexion réseau et l\'adresse du serveur. Si l\'erreur persiste juste après l\'installation de l\'app, autorisez l\'accès au réseau dans les réglages système (Données sans fil / Réseau local) puis réessayez.';

  @override
  String get errMedNameEmpty => 'Le nom du médicament est obligatoire';

  @override
  String get errMemberNameEmpty => 'Le nom du membre ne peut pas être vide';

  @override
  String get errGkPhotoFekFail =>
      'Échec de la clé photo (clé locale incompatible) — restaure les clés avant de partager';

  @override
  String get errSyncNotConfigured =>
      'Configure d\\u2019abord l\\u2019adresse du serveur et le token';

  @override
  String get errE2eeAlreadyEnabled =>
      'E2EE est déjà activé sur le serveur — touche « Débloquer avec la phrase maître » et saisis la phrase d\\u2019origine. Réactiver générerait une nouvelle clé et rendrait les anciennes données illisibles';

  @override
  String get errE2eeLocalDataNoEnvelope =>
      'Cet appareil contient des données chiffrées avec une ancienne clé, mais le serveur n\\u2019a pas l\\u2019enveloppe correspondante. Réactiver les rendrait définitivement illisibles. Reconnecte-toi au serveur d\\u2019origine (change de compte et saisis la phrase d\\u2019origine) ou choisis « Effacer les données locales »';

  @override
  String get errE2eeOtherDeviceEnabled =>
      'Un autre appareil a activé E2EE en premier. Touche « Débloquer avec la phrase maître » et utilise la phrase d\\u2019origine — réactiver rendrait les anciennes données illisibles';

  @override
  String get errE2eeEnvelopeMissing =>
      'Pas d\\u2019enveloppe de clé sur le serveur (active-la d\\u2019abord sur l\\u2019appareil d\\u2019origine)';

  @override
  String get errE2eeEnvelopeIncomplete =>
      'L\\u2019enveloppe du serveur est incomplète (wrapped_dek manquant)';

  @override
  String get errE2eeRecoveryUnsupported =>
      'La version du serveur ne gère pas les codes de récupération — mets-le à jour d\\u2019abord';

  @override
  String get errE2eeRecoveryEnvelopeMissing =>
      'Pas d\\u2019enveloppe de code de récupération sur le serveur (génère-la d\\u2019abord sur l\\u2019appareil d\\u2019origine)';

  @override
  String get errE2eeRecoveryEnvelopeIncomplete =>
      'L\\u2019enveloppe de récupération du serveur est incomplète (wrapped_dek manquant)';

  @override
  String get errE2eeNoLocalRecoveryEnvelope =>
      'Pas d\\u2019enveloppe de récupération sur cet appareil';

  @override
  String get errE2eeKeyMismatchServer =>
      'La clé locale ne correspond pas à l\\u2019enveloppe du serveur et la phrase ne peut pas la déchiffrer. L\\u2019ancienne clé locale est désactivée ; débloque avec la phrase maître actuelle du serveur ou utilise un code de récupération';

  @override
  String get errE2eePassWrong =>
      'Phrase incorrecte (l\\u2019enveloppe du serveur a aussi été essayée). Si tu l\\u2019as changée récemment sur un autre appareil, saisis la plus récente ; sinon vérifie le réseau et réessaie';

  @override
  String get errE2eeLockedHint =>
      'Verrouillé — saisis la phrase maître pour débloquer et synchroniser automatiquement';

  @override
  String get errE2eeDecryptMismatch =>
      'Échec du déchiffrement : la clé locale ne correspond pas au texte chiffré du serveur — sur un nouvel appareil ou après réinstallation, utilise « Débloquer avec la phrase maître »';

  @override
  String get errGroupKeyEnvelopeMissing =>
      'Il manque l\\u2019enveloppe de clé de groupe sur cet appareil — rejoins le groupe avec un code d\\u2019invitation';

  @override
  String errGroupMemberKeysMissing(String count) {
    return 'Clés publiques d\\u2019identité des membres manquantes ($count) — rotation annulée';
  }

  @override
  String get errGroupMemberKeysUnavailable =>
      'Impossible de récupérer les clés publiques des membres — rotation indisponible';

  @override
  String get errGroupInviteEnvelopeMissing =>
      'Il manque l\\u2019enveloppe de clé à l\\u2019invitation';

  @override
  String get errGroupKeyNotReady =>
      'Groupe rejoint, mais la clé de groupe n\\u2019est pas encore prête';

  @override
  String get errGroupKeyUnavailable =>
      'Clé de groupe indisponible — entre à nouveau dans le groupe';

  @override
  String get errSubCategoryCreateFailed =>
      'Échec de la création de la catégorie';

  @override
  String get errGkInviteNoEnvelope =>
      'L\'invitation n\'a pas d\'enveloppe de clé — demande au propriétaire une nouvelle invitation';

  @override
  String get errGkJoinKeysPending =>
      'Groupe rejoint, mais sa clé n\'est pas prête — resynchronise ou demande au propriétaire de renouveler et réinviter';

  @override
  String get errGkRotateMembersMissing =>
      'Certains membres n\'ont pas de clé publique d\'identité ; rotation annulée — demande-leur de finir la configuration des clés';

  @override
  String get forgetTitle => 'Notes éphémères';

  @override
  String get forgetLocalOnly => 'Cet appareil seulement';

  @override
  String get forgetHint => 'Note vite — ça brûlera à l\'échéance…';

  @override
  String get forgetAdd => 'Noter (TTL par défaut)';

  @override
  String get forgetOptions => 'Options de la note';

  @override
  String get forgetDirectionLabel => 'Direction';

  @override
  String get forgetDirNone => 'Aucune';

  @override
  String get forgetDirOut => 'Prêté';

  @override
  String get forgetDirIn => 'Emprunté';

  @override
  String get forgetAmountLabel => 'Montant (facultatif)';

  @override
  String get forgetAmountInvalid => 'Montant invalide';

  @override
  String get forgetNeedContent => 'Écris d\'abord quelque chose';

  @override
  String get forgetSave => 'Enregistrer';

  @override
  String get forgetTtlLabel => 'Conserver pendant';

  @override
  String forgetTtlDays(Object days) {
    return '$days j';
  }

  @override
  String get forgetTtlCustom => 'Personnalisé';

  @override
  String forgetTtlCustomLabel(Object max) {
    return 'Jours (1-$max)';
  }

  @override
  String forgetTtlInvalid(Object max) {
    return 'Les jours doivent être entre 1 et $max';
  }

  @override
  String get forgetSaveOptions => 'Enregistrer les options';

  @override
  String get forgetEmpty =>
      'Rien en attente — note une ligne ; ça brûlera à l\'échéance';

  @override
  String get forgetBurnToday => 'Brûle aujourd\'hui';

  @override
  String get forgetBurnTomorrow => 'Brûle demain';

  @override
  String forgetBurnInDays(Object days) {
    return '$days j restants';
  }

  @override
  String get forgetBurnNow => 'En combustion';

  @override
  String get forgetSettleTooltip => 'Régler (brûler maintenant)';

  @override
  String get forgetBurned => 'Brûlé';

  @override
  String forgetAdded(Object days) {
    return 'Noté — brûle dans $days j';
  }

  @override
  String get vltTypePasskey => 'Passkey';

  @override
  String get vltSitePasskey => 'Site web ou service';

  @override
  String get vltFieldRecovery => 'Codes de récupération (facultatif)';

  @override
  String get vltAuthenticator => 'Passkey stocké dans';

  @override
  String get vltAuthIcloud => 'Trousseau iCloud';

  @override
  String get vltAuthBrowser => 'Navigateur ou téléphone';

  @override
  String get vltAuthHardware => 'Clé de sécurité physique';

  @override
  String get vltAuthManager => 'Gestionnaire de mots de passe';

  @override
  String get vltAuthOther => 'Autre';

  @override
  String get accE2eeIgnoreBtn => 'Ignorer les anciennes lignes';

  @override
  String get placeKindName => 'Lieux';

  @override
  String get placeAddAction => 'Ajouter un lieu';

  @override
  String get placeEmpty =>
      'Aucun lieu enregistré — restaurants, coins secrets, tout lieu que tu aimes';

  @override
  String get placeGroupUngrouped => 'Sans groupe';

  @override
  String get placeFormAdd => 'Ajouter un lieu';

  @override
  String get placeFormEdit => 'Modifier le lieu';

  @override
  String get placeFieldName => 'Nom du lieu';

  @override
  String get placeFieldNote => 'Note (facultatif)';

  @override
  String get placeFieldGroup => 'Groupe (facultatif)';

  @override
  String get placeAdded => 'Enregistré';

  @override
  String get placeUpdated => 'Mis à jour';

  @override
  String get placeDeleted => 'Supprimé';

  @override
  String placeDeleteConfirm(Object name) {
    return 'Supprimer « $name » ?';
  }

  @override
  String get placeDeleteImpact =>
      'Seul ce favori est retiré ; les autres données sont intactes.';

  @override
  String get clPageTitle => 'Listes de contrôle';

  @override
  String get clCreate => 'Nouvelle liste de contrôle';

  @override
  String get clPresetSection => 'Listes prédéfinies';

  @override
  String get clMySection => 'Mes listes';

  @override
  String get clMyEmpty =>
      'Aucune liste personnelle — préparation de voyage, revue de projet… touche ci-dessous pour créer';

  @override
  String clSubtitle(Object n) {
    return '$n éléments';
  }

  @override
  String clSubtitleRich(Object n) {
    return '$n éléments · avec notes d\'usage';
  }

  @override
  String get clCreateTitle => 'Nouvelle liste de contrôle';

  @override
  String clEditTitle(Object t) {
    return 'Modifier « $t »';
  }

  @override
  String get clFieldTitle => 'Titre de la liste';

  @override
  String get clFieldItem => 'Élément';

  @override
  String get clFieldDetail => 'Note (facultatif — comment faire / précautions)';

  @override
  String get clAddItem => 'Ajouter un élément';

  @override
  String get clEdit => 'Modifier la liste';

  @override
  String get clResetChecks => 'Réinitialiser les cases';

  @override
  String get clResetDone => 'Réinitialisée — prête pour le prochain passage';

  @override
  String get clCreated => 'Liste créée';

  @override
  String get clSaved => 'Liste enregistrée';

  @override
  String get clGone => 'Liste introuvable (peut-être supprimée)';

  @override
  String get clErrTitleEmpty => 'Le titre ne peut pas être vide';

  @override
  String get clErrNoItems => 'Au moins un élément est requis';

  @override
  String get placeFieldAddress => 'Adresse (facultatif)';

  @override
  String get placeFieldAddressHint =>
      'ex. 88 av. Zhongshan (touche pour naviguer)';

  @override
  String get placeFieldCoord => 'Coordonnées (facultatif)';

  @override
  String get placeFieldCoordHint =>
      'Colle un lien de partage de carte ou des coordonnées, ex. 39.9042, 116.4074';

  @override
  String get albumTitle => 'Bibliothèque';

  @override
  String get albumEmpty =>
      'Rien pour l\'instant — touche + pour ajouter (photo / vidéo / audio / fichier, chiffré de bout en bout)';

  @override
  String get albumAddPhoto => 'Ajouter un souvenir';

  @override
  String get albumRecStart => 'Démarrer l\'enregistrement';

  @override
  String get albumRecRunning =>
      'Enregistrement… touche « Arrêter » pour enregistrer';

  @override
  String get albumRecHint =>
      'L\'enregistrement est chiffré et conservé dans Souvenirs (visible seulement sur cet appareil et les appareils synchronisés)';

  @override
  String get albumFormatsHint =>
      'Fichiers : PDF / Word / Excel / PPT / TXT / Markdown / CSV / JSON / ZIP ; audio et vidéo : MP3 / M4A / WAV / MP4 / MOV et plus ; jusqu\'à 128 Mo chacun, chiffré de bout en bout';

  @override
  String get attachSectionTitle => 'Pièces jointes (chiffrées de bout en bout)';

  @override
  String get attachOcrHint =>
      'Touchez une photo pour l’afficher — reconnaissance de texte disponible dans l’aperçu';

  @override
  String get attachAddPhoto => 'Photo';

  @override
  String get attachAddVideo => 'Vidéo';

  @override
  String get attachAddRec => 'Audio';

  @override
  String get attachAddFile => 'Fichier';

  @override
  String get attachAdd => 'Ajouter une pièce jointe';

  @override
  String get attachOpen => 'Ouvrir';

  @override
  String attachBadType(Object ext) {
    return 'Type .$ext non pris en charge (PDF/Office/TXT/ZIP etc. acceptés)';
  }

  @override
  String get attachRec => 'Enregistrer';

  @override
  String get attachRecStop => 'Arrêter';

  @override
  String get attachMicDenied =>
      'Autorisation micro refusée (autorise dans les réglages système et réessaie)';

  @override
  String get attachVideo => 'Vidéo';

  @override
  String get attachTooLarge =>
      'Le fichier dépasse la limite de 128 Mo (choisis un clip plus court ou compresse)';

  @override
  String get videoSourceTitle => 'Choisir la source vidéo';

  @override
  String get videoSourceRecord => 'Filmer';

  @override
  String get videoSourceFromGallery => 'Depuis la galerie';

  @override
  String get videoSourceFilter => 'Fichiers vidéo';

  @override
  String mapOpenIn(Object a) {
    return 'Ouvrir « $a » dans les cartes';
  }

  @override
  String get mapOpenFailed =>
      'Impossible d\'ouvrir les cartes (app non installée ?)';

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
      'Touche cette notification pour arrêter la cloche';

  @override
  String get rebootHintTitle => 'À propos des rappels après un redémarrage';

  @override
  String get rebootHintBody =>
      'Certains téléphones (ex. Xiaomi/Redmi) empêchent le démarrage auto des apps après un redémarrage ; les rappels programmés peuvent alors ne plus sonner ni s\'afficher. Si cela arrive, autorise le démarrage automatique de cette app dans les réglages système pour les rétablir. Tant que le téléphone n\'est pas redémarré, les rappels fonctionnent normalement. À toi de choisir.';

  @override
  String get clCopy => 'Copier la liste';

  @override
  String get clCopied => 'Copié dans Mes listes — renomme comme tu veux';

  @override
  String get clCopySuffix => ' (copie)';

  @override
  String get clExpandAll => 'Tout déplier';

  @override
  String get clCollapseAll => 'Tout replier';

  @override
  String get clResetPreset => 'Rétablir la prédéfinie';

  @override
  String get clResetPresetConfirm =>
      'Seule cette liste est réinitialisée : titre et éléments reviennent au préréglage d\'usine ; cochages actuels et modifications seront perdus.';

  @override
  String get overviewIncomeStructure => 'Structure des revenus';

  @override
  String get overviewExpenseLayers => 'Couches de dépenses';

  @override
  String get overviewFixedExpense => 'Charges fixes';

  @override
  String get overviewVariableExpense => 'Dépenses variables';

  @override
  String get overviewFixedTag => 'Fixe';

  @override
  String get overviewTrend => 'Tendances';

  @override
  String get overviewCashFlow => 'Flux de trésorerie';

  @override
  String get overviewNetWorth => 'Patrimoine net';

  @override
  String get accountsAssets => 'Actifs';

  @override
  String get accountsLiabilities => 'Passifs';

  @override
  String get kindCounterparty => 'Contrepartie';

  @override
  String get ledgerSegOverview => 'Aperçu';

  @override
  String get ledgerSegDetail => 'Détail';

  @override
  String get ledgerSegAccounts => 'Comptes';

  @override
  String get filterBooks => 'Livres';

  @override
  String get filterAccounts => 'Comptes';

  @override
  String get filterPeriodWeek => 'Semaine';

  @override
  String get filterPeriodMonth => 'Mois';

  @override
  String get filterPeriodQuarter => 'Trimestre';

  @override
  String get filterPeriodYear => 'Année';

  @override
  String get bookHidden => 'Masqué';

  @override
  String get bookShow => 'Afficher';

  @override
  String get bookHide => 'Masquer';

  @override
  String get accHidden => 'Masqué';

  @override
  String get accShow => 'Afficher';

  @override
  String get accHide => 'Masquer';

  @override
  String get bookClosed => 'Clôturé';

  @override
  String get prefWeekStart => 'La semaine commence le';

  @override
  String get prefWeekStartMon => 'Lundi';

  @override
  String get prefWeekStartSun => 'Dimanche';

  @override
  String get admCancel => 'Annuler';

  @override
  String get admCopy => 'Copier';

  @override
  String get admOk => 'OK';

  @override
  String get admUserEmail => 'E-mail';

  @override
  String get formDiscardChangesHint =>
      'Ce formulaire a des changements non enregistrés. Les abandonner ?';

  @override
  String get formDiscardChangesConfirm => 'Abandonner';

  @override
  String get categoryTier1 => 'Catégorie';

  @override
  String get hierarchyCardTitle => 'Répartition par besoins';

  @override
  String get categoryTier2 => 'Sous-catégorie (facultative)';

  @override
  String get categoryTier2None => 'Niveau principal uniquement';

  @override
  String get regConfiguring => 'Configuration du chiffrement de bout en bout…';

  @override
  String get accStatusTierExpiry => 'Valable jusqu\'au';

  @override
  String get entTierNoExpiry => 'Permanent';

  @override
  String get loginProgress => 'Connexion…';

  @override
  String syncProgressBanner(Object count) {
    return 'Synchronisation des données… ($count lignes téléchargées)';
  }

  @override
  String get helpDataCollectionTitle => 'Collecte d\'informations personnelles';

  @override
  String get helpDataSharingTitle => 'Partage avec des tiers';

  @override
  String get helpPermissionsTitle => 'Autorisations système';

  @override
  String get helpDisclaimerTitle => 'Clause de non-responsabilité';

  @override
  String get helpDcCollectGroup => 'Informations que nous collectons';

  @override
  String get helpDcNotCollectGroup =>
      'Informations que nous ne collectons jamais';

  @override
  String get helpDcLogsGroup => 'Journaux (rotation de 30 jours)';

  @override
  String get helpDcRowEmail => 'Adresse e-mail';

  @override
  String get helpDcRowEmailP =>
      'Inscription, vérification de connexion, récupération de compte, avis de service';

  @override
  String get helpDcRowUsage => 'Usage (octets de stockage / nombre de lignes)';

  @override
  String get helpDcRowUsageP => 'Gestion des quotas et affichage de l\'usage';

  @override
  String get helpDcRowActive => 'Dernière activité';

  @override
  String get helpDcRowActiveP =>
      'Exploitation du service, calcul du délai d\'attente du kit d\'urgence';

  @override
  String get helpDcRowDevice => 'Plateforme et nom de l\'appareil';

  @override
  String get helpDcRowDeviceP =>
      'Gestion des appareils (visible dans « Mes appareils »)';

  @override
  String get helpDcRowProfile => 'Pseudo et avatar';

  @override
  String get helpDcRowProfileP =>
      'Reconnaissance des membres du groupe familial (stocké chiffré de bout en bout)';

  @override
  String get helpDcRowOcr => 'Retour sur la reconnaissance';

  @override
  String get helpDcRowOcrP =>
      'Uniquement quand tu envoies activement un e-mail de retour — les documents joints servent seulement à améliorer la reconnaissance';

  @override
  String get helpDcNoContent => 'Le contenu de tes données';

  @override
  String get helpDcNoContentP =>
      'Chiffré de bout en bout — le serveur ne peut pas le lire';

  @override
  String get helpDcNoContacts => 'Contacts / position / infos photos';

  @override
  String get helpDcNoContactsP => 'Jamais collectés ni envoyés';

  @override
  String get helpDcNoTrackers => 'Identifiants publicitaires / ID d\'appareil';

  @override
  String get helpDcNoTrackersP => 'Jamais collectés';

  @override
  String get helpDcNoBehavior => 'Suivi comportemental / flux de clics';

  @override
  String get helpDcNoBehaviorP => 'Jamais collectés ; aucune analyse tierce';

  @override
  String get helpDcRowLog => 'Adresse IP et chemin de requête';

  @override
  String get helpDcRowLogP =>
      'Uniquement pour le dépannage sécurité ; suppression automatique après 30 jours';

  @override
  String get helpDcRequired => 'Nécessaire';

  @override
  String get helpDcOptional => 'Facultatif';

  @override
  String get helpDcFooter =>
      'Cette liste est établie conformément à l\'article 17 de la loi chinoise sur la protection des informations personnelles. Voir la Politique de confidentialité pour les détails.';

  @override
  String get helpDsIntro =>
      'Hormis les cas ci-dessous, nous ne divulguons tes informations personnelles à aucun tiers.';

  @override
  String get helpDsMail => 'Envoi d\'e-mails (Aliyun)';

  @override
  String get helpDsMailP =>
      'Objet : envoi des codes de vérification, codes d\'appairage et avis du kit d\'urgence. Partagé : l\'adresse e-mail du destinataire. Nous utilisons Aliyun DirectMail comme canal d\'envoi.';

  @override
  String get helpDsPay => 'Prestataires de paiement (Apple / Google / Paddle)';

  @override
  String get helpDsPayP =>
      'Objet : traitement des paiements d\'abonnement. Partagé : informations de commande (jamais le contenu de tes données). Le paiement est traité directement par le prestataire ; nous ne stockons aucun moyen de paiement.';

  @override
  String get helpDsNoSell => 'Aucune vente de données';

  @override
  String get helpDsNoSellP =>
      'Nous ne vendons ni n\'échangeons jamais tes informations personnelles.';

  @override
  String get helpDsNoAds => 'Aucune publicité';

  @override
  String get helpDsNoAdsP =>
      'Pas de pub, pas de SDK d\'analyse tiers, pas de suivi comportemental.';

  @override
  String get helpDsNoTrain => 'Aucun entraînement d\'IA';

  @override
  String get helpDsNoTrainP =>
      'Tes données sont chiffrées de bout en bout ; nous ne pouvons pas y accéder, encore moins les utiliser pour entraîner des modèles.';

  @override
  String get helpPermCamera => 'Appareil photo (prendre une photo)';

  @override
  String get helpPermCameraP =>
      'Uniquement quand tu prends une photo comme pièce jointe — jamais en arrière-plan.';

  @override
  String get helpPermPhotos => 'Photothèque (choisir une photo)';

  @override
  String get helpPermPhotosP =>
      'À l\'ajout de pièces jointes — uniquement les photos choisies, jamais un scan complet.';

  @override
  String get helpPermNotif => 'Notifications (rappels d\'agenda / médicaments)';

  @override
  String get helpPermNotifP =>
      'Rappels locaux déclenchés sur l\'appareil — sans communication réseau.';

  @override
  String get helpPermNetwork => 'Réseau (synchronisation des données)';

  @override
  String get helpPermNetworkP =>
      'Communique avec le serveur de synchronisation cloud — pour la synchronisation et la sauvegarde chiffrées de bout en bout.';

  @override
  String get helpPermBiometric => 'Biométrie (Face ID / empreinte)';

  @override
  String get helpPermBiometricP =>
      'Fait uniquement appel à la biométrie du système — l\'app ne collecte ni ne stocke aucune donnée d\'empreinte ou de visage et ne reçoit qu\'un résultat réussite/échec ; le justificatif de déverrouillage reste dans le stockage sécurisé du système.';

  @override
  String get helpPermFooter =>
      'Voici toutes les autorisations système demandées par cette app. Nous ne demandons jamais : contacts, localisation en arrière-plan ni lecture du presse-papiers en arrière-plan.';

  @override
  String get helpDiscHealth => 'Dossiers de santé';

  @override
  String get helpDiscHealthP =>
      'Les fonctions santé ne font qu\'enregistrer, rappeler et archiver consultations, médicaments et examens. Elles ne constituent ni avis médical, ni diagnostic, ni traitement. Consulte un médecin pour toute question de santé.';

  @override
  String get helpDiscSecurity => 'Sécurité des données';

  @override
  String get helpDiscSecurityP =>
      'Tes données sont protégées par un chiffrement de bout en bout. Garde ta phrase secrète et ta phrase de récupération en lieu sûr — si tu les perds, les données côté serveur sont irrécupérables. Exporte régulièrement des sauvegardes.';

  @override
  String get helpDiscAvail => 'Disponibilité du service';

  @override
  String get helpDiscAvailP =>
      'Tes données vivent par défaut sur ton appareil ; une panne du cloud n\'affecte ni la saisie ni la consultation sur cet appareil. La responsabilité en cas d\'interruption est plafonnée aux frais payés durant les 12 derniers mois.';

  @override
  String get helpDiscUser => 'Ta responsabilité';

  @override
  String get helpDiscUserP =>
      'Tu es responsable de l\'exactitude des données saisies. N\'utilise pas cette app pour stocker des contenus illicites.';

  @override
  String get helpDiscScope => 'Portée de la clause';

  @override
  String get helpDiscScopeP =>
      'Dans la mesure permise par la loi, nous ne sommes pas responsables des dommages indirects ou de la perte de profits. La perte de données due à une phrase secrète oubliée est inhérente au chiffrement de bout en bout et n\'est pas indemnisable.';

  @override
  String get helpDocBackupTitle => 'Sauvegarde et export';

  @override
  String get helpDocBackupBody =>
      'Toutes les données peuvent être exportées à tout moment en JSON/CSV sur ton appareil. Les données cloud sont chiffrées de bout en bout et illisibles pour le serveur ; les fichiers exportés ne sont pas chiffrés — stocke-les en lieu sûr.';

  @override
  String get helpDocSubTitle => 'Abonnement et quota';

  @override
  String get helpDocSubBody =>
      'Toutes les données vivent par défaut sur ton appareil — l\'app fonctionne immédiatement. La synchronisation et la sauvegarde cloud viennent avec l\'abonnement, avec des paliers de stockage. Vérifie ton palier et ton usage sous Gérer → Abonnement.';

  @override
  String storageRowsCountN(Object n) {
    return '$n enregistrements';
  }

  @override
  String get consentGateTitle => 'Bienvenue sur Abscondix';

  @override
  String get consentGatePrivacy =>
      'Points clés de la Politique de Confidentialité';

  @override
  String get consentGateP1 =>
      'Nous ne collectons que ton e-mail (inscription) et des métadonnées d\'usage — le contenu de tes données est chiffré sur ton appareil, illisible pour le serveur';

  @override
  String get consentGateP2 =>
      'Sans publicité, sans pistage, sans analyses tierces, sans vente de données';

  @override
  String get consentGateP3 =>
      'Cette app contient des dossiers de santé (données sensibles, consentement séparé requis à la première utilisation)';

  @override
  String get consentGateWarn => 'Avertissement Important';

  @override
  String get consentGateWarnBody =>
      'Ta phrase maîtresse et ton code de récupération de 12 mots n\'existent que sur tes appareils — en cas de perte, les données cloud sont irrécupérables (propriété du chiffrement de bout en bout). Sauvegarde ton code de récupération.';

  @override
  String get consentGatePrivacyLink => 'Politique de Confidentialité complète';

  @override
  String get consentGateTermsLink => 'Conditions d\'Utilisation';

  @override
  String get consentGateAgree => 'Accepter et continuer';

  @override
  String get consentGateDisagree => 'Refuser';

  @override
  String get consentGateDisagreeTitle => 'Consentement requis';

  @override
  String get consentGateDisagreeBody =>
      'Abscondix nécessite ta compréhension et ton accord avec la Politique de Confidentialité et les Conditions d\'Utilisation. Tu peux les consulter à tout moment dans le Centre d\'Aide.';

  @override
  String get consentGateDisagreeRetry => 'Revoir';

  @override
  String get consentGateExit => 'Quitter';

  @override
  String get regConsentLabel =>
      'J\'ai lu et j\'accepte les Conditions d\'Utilisation et la Politique de Confidentialité, et je comprends que le chiffrement de bout en bout signifie : phrase perdue = données cloud irrécupérables';

  @override
  String get healthConsentBarHint =>
      'Les données de santé sont des informations sensibles, chiffrées de bout en bout uniquement sur tes appareils et dans le cloud chiffré. Tu peux supprimer tous tes dossiers de santé à tout moment.';

  @override
  String get healthConsentBarExpand => 'Voir l\'avis complet';

  @override
  String get regConsentRequired =>
      'Cochez la case de consentissement pour continuer';

  @override
  String get fbEmailIntro =>
      'Un problème ou une suggestion ? Écrivez-nous par e-mail. L’e-mail ne dépend pas de notre serveur et fonctionne même en cas de panne.';

  @override
  String get fbOpenMail => 'Ouvrir l’application e-mail';

  @override
  String get fbCopyAddress => 'Copier l’adresse e-mail';

  @override
  String get fbCopied => 'Copié — collez-le dans votre application e-mail';

  @override
  String get fbEmailNote =>
      'Votre e-mail ne transite pas par nos serveurs. Joignez les captures d’écran directement dans votre application e-mail.';

  @override
  String get fbMailSubject => 'Retour Abscondix';

  @override
  String get diagLogTile => 'Exporter le journal de diagnostic';

  @override
  String get diagLogIntro =>
      'Les journaux de diagnostic ne contiennent que des informations techniques (erreurs, traces de pile, noms de modules et horodatages) — aucune de vos données. Conservés localement 30 jours. Joignez le fichier exporté à un e-mail de retour pour nous aider à diagnostiquer les problèmes.';

  @override
  String get diagLogConfirm => 'Exporter';

  @override
  String get diagLogEmpty => 'Aucun journal à exporter pour le moment';

  @override
  String diagLogDone(String where) {
    return 'Journal de diagnostic exporté : $where';
  }

  @override
  String get diagLogWhereShared =>
      'partage (l’emplacement choisi lors de l’enregistrement dans Fichiers sur iOS)';

  @override
  String get diagLogWhereDownload =>
      'téléchargement navigateur (dossier Téléchargements)';

  @override
  String diagLogFailed(String error) {
    return 'Échec de l\'export : $error';
  }

  @override
  String fbMailBody(String version, String platform, String language) {
    return 'Décrivez votre problème ou suggestion :\n\n\n—\nVersion de l’app : $version\nPlateforme : $platform\nLangue : $language';
  }

  @override
  String entValidityLabel(String value) {
    return 'Validité : $value';
  }

  @override
  String get entValidityPermanent => 'Permanent';

  @override
  String entValidityUntil(String date) {
    return 'Jusqu\'au $date';
  }
}
