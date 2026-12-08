// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'Abscondix';

  @override
  String get navLedger => '家計簿';

  @override
  String get navItems => 'アイテム';

  @override
  String get vltEmpty => '資格情報がありません';

  @override
  String get vltSharedBadge => '家族共有';

  @override
  String get vltSharedReadonly => '家族共有のエントリは閲覧専用（コピーは可）。編集は所有者が行います（家族共有で管理）';

  @override
  String sharedBadgeN(Object n, Object name) {
    return '$name +$n';
  }

  @override
  String get sharedBadgeOwner => '作成：';

  @override
  String get loadingCategories => 'カテゴリを読み込み中…';

  @override
  String get shareTreeMemberHint =>
      '「オーナーの共有」と表示された項目は、グループオーナーの共有範囲（グループ全体）です。下で自分のコンテンツにチェックを入れて共有できます';

  @override
  String get shareTreeReadOnlyHint => '閲覧専用メンバー：共有範囲は見られるが変更はできません';

  @override
  String shareScopeBulkOnTitle(Object name) {
    return '「$name」を共有';
  }

  @override
  String get shareScopeBulkOnConfirm =>
      'この範囲の既存コンテンツと今後の追加はすべてグループに共有されます。続けますか？';

  @override
  String shareScopeBulkOffTitle(Object name) {
    return '「$name」の共有を解除';
  }

  @override
  String get shareScopeBulkOffConfirm => 'この範囲のコンテンツはすべてグループから削除されます。続けますか？';

  @override
  String get vltAdd => '資格情報を追加';

  @override
  String get vltEdit => '資格情報を編集';

  @override
  String get vltSite => 'サイト（例：某ショップ）';

  @override
  String get vltUsername => 'ユーザー名';

  @override
  String get vltPassword => 'パスワード';

  @override
  String get vltTypePassword => 'パスワード';

  @override
  String get vltTypeIdCard => '身分証';

  @override
  String get vltTypeTotp => '2FA';

  @override
  String get vltTypeBankCard => 'キャッシュカード';

  @override
  String get vltTypeSshKey => 'SSH 鍵';

  @override
  String get vltSiteIdCard => '書類名（例：パスポート）';

  @override
  String get vltSiteTotp => 'サービス';

  @override
  String get vltSiteBankCard => '銀行';

  @override
  String get vltSiteSshKey => '用途／ホスト';

  @override
  String get vltUserHolder => '名義';

  @override
  String get vltUserSsh => 'ユーザー名';

  @override
  String get vltFieldNumber => '書類番号';

  @override
  String get vltFieldTotpSecret => 'TOTP シークレット（Base32）';

  @override
  String get vltFieldCardNo => 'カード番号';

  @override
  String get vltFieldPrivateKey => '秘密鍵';

  @override
  String get vltValidUntil => '有効期限';

  @override
  String get vltIssuer => '発行者';

  @override
  String get vltCardType => 'カード種別（デビット／クレジット）';

  @override
  String get vltUrl => 'URL';

  @override
  String get vltNote => 'メモ（任意）';

  @override
  String get vltGenerate => '生成';

  @override
  String get vltCheckOne => '漏洩チェック';

  @override
  String get vltCheckAll => 'すべてチェック';

  @override
  String get vltCheckNone => 'チェックできるパスワードがありません';

  @override
  String get vltSafe => '既知の漏洩には見つかりませんでした';

  @override
  String get vltCopy => 'パスワードをコピー';

  @override
  String get vltSaved => '保存しました';

  @override
  String get vltUpdated => '更新済み';

  @override
  String get vltLockedHint => 'セーフはロック中 — マスターパスフレーズを入力';

  @override
  String get vltPlainWarning =>
      'E2EE 無効：パスワードはこの端末に平文で保存されます。管理で E2EE を有効にしてください。';

  @override
  String vltPwnedCount(Object n) {
    return '$n 件のパスワードが漏洩に見つかりました！';
  }

  @override
  String vltPwned(Object n) {
    return '漏洩済み（$n 件）';
  }

  @override
  String vltCopied(Object s) {
    return 'コピーしました — クリップボードは $s 秒で消去';
  }

  @override
  String get vltTotpWaitSecret => '有効なシークレットを入力するとライブコードを表示します';

  @override
  String get vltTotpCopied => 'コピーしました';

  @override
  String get vltHealthEntry => 'セーフ健全性チェック';

  @override
  String vltHealthProgress(Object n, Object m) {
    return 'チェック中 $n/$m…';
  }

  @override
  String vltCheckNetFail(Object n) {
    return '$n 件失敗（ネットワーク）';
  }

  @override
  String get schEmpty => '予定がありません';

  @override
  String get schAdd => '追加';

  @override
  String get schEdit => '予定を編集';

  @override
  String get schTitle => 'タイトル';

  @override
  String get schTitleRequired => 'タイトルは必須です';

  @override
  String get schNote => 'メモ（任意）';

  @override
  String get schKind => '種類';

  @override
  String get schKindTodo => 'ToDo';

  @override
  String get schKindEvent => 'イベント';

  @override
  String get schKindAnniversary => '記念日';

  @override
  String get schRepeat => '繰り返し';

  @override
  String get schRepeatLabel => '繰り返し';

  @override
  String get schRepNone => 'なし';

  @override
  String get schRepDaily => '毎日';

  @override
  String get schRepWeekly => '毎週';

  @override
  String get schRepMonthly => '毎月';

  @override
  String get schRepYearly => '毎年';

  @override
  String get schRemind => 'リマインド（アプリ内）';

  @override
  String get schRemindOff => 'オフ';

  @override
  String schRemindAt(Object m) {
    return '$m 分前';
  }

  @override
  String get schOverdue => '期限切れ';

  @override
  String get schToday => '今日';

  @override
  String get schUpcoming => '今後';

  @override
  String get schDone => '完了';

  @override
  String get schAllDay => '終日';

  @override
  String schDatePick(Object d) {
    return '日付 $d';
  }

  @override
  String schCountdown(Object d, Object h, Object m) {
    return 'あと $d日 $h時間 $m分';
  }

  @override
  String schCountdownHm(Object h, Object m) {
    return 'あと $h時間 $m分';
  }

  @override
  String schCountdownM(Object m) {
    return 'あと $m分';
  }

  @override
  String schRemindTooClose(Object m) {
    return 'リマインド時刻は経過済みか近すぎます（余裕 $m 分）— リマインドなし';
  }

  @override
  String get schNotifyFail => 'リマインダーの登録に失敗しました（通知／アラーム権限を確認）';

  @override
  String monthShort(Object m) {
    return '$m';
  }

  @override
  String schStartsAt(Object time) {
    return '$time 開始';
  }

  @override
  String schStartsAtDay(Object date) {
    return '$date（終日）';
  }

  @override
  String get navSchedule => '予定';

  @override
  String get navVault => 'セーフ';

  @override
  String get privacyFirstAsk => '1 分のプライバシー自己診断をしますか？（管理 → プライバシー防御）';

  @override
  String get privacyFirstAskGo => 'やる';

  @override
  String get privacyFirstAskLater => '後で';

  @override
  String get navManage => '設定';

  @override
  String get navHealth => '健康';

  @override
  String get navDashboard => '概覧';

  @override
  String get navToday => '今日';

  @override
  String get cmdPaletteHint => '記録を検索…（Ctrl+K）';

  @override
  String get cmdActionsHeader => 'コマンド';

  @override
  String get cmdRecordsHeader => '記録';

  @override
  String get cmdNoResult => '該当なし';

  @override
  String get cmdGoPrivacy => 'データとセキュリティ';

  @override
  String get cmdGoSovereignty => 'データ主権（エクスポート／移行／ごみ箱）';

  @override
  String get cmdGoCategory => 'カテゴリハブ';

  @override
  String get paletteJumpGroup => '移動';

  @override
  String get paletteDomainSub => 'ドメイン';

  @override
  String get paletteSettingsSub => '設定';

  @override
  String get insightEnable => 'インサイトカード';

  @override
  String get insightEnableDesc =>
      'ローカルルールエンジン（データは端末の外に出ません）。既定はオフ — オンにすると概覧にヒットが表示されます';

  @override
  String get insightParamDeficit => '連続赤字月数';

  @override
  String get insightParamShare => '単一カテゴリの占有率 %';

  @override
  String get insightParamPile => '期限切れ予定の積み数';

  @override
  String get insightParamMeds => '終了間近日数（服薬）';

  @override
  String get insightSaved => '保存して適用しました';

  @override
  String get insightParamsTitle => 'インサイトのパラメータ';

  @override
  String insRuleDeficit(Object n, Object cur) {
    return '$cur が $n か月連続赤字 — 支出構成を見直しましょう';
  }

  @override
  String insRuleShare(Object cat, Object share) {
    return '「$cat」が今月の支出の $share% を占めています — 偏り気味';
  }

  @override
  String insRuleWarranty(Object n) {
    return '保証が近く切れるアイテム $n 点 — 計画を';
  }

  @override
  String insRuleBorrow(Object n) {
    return '貸出中の $n 点が返却期日または超過';
  }

  @override
  String insRulePile(Object n) {
    return '期限切れの予定 $n 件 — 整理か日程変更を';
  }

  @override
  String insRuleMeds(Object n, Object days) {
    return '$days 日以内に終了する服薬計画 $n 件';
  }

  @override
  String get accountsSectionTitle => '口座一覧';

  @override
  String get sectionBooks => '帳簿';

  @override
  String get newBook => '新しい帳簿';

  @override
  String get newBookHint => '例：立替金、旅行';

  @override
  String get sectionCategories => 'カテゴリ';

  @override
  String get kindExpense => '支出';

  @override
  String get kindIncome => '収入';

  @override
  String categoryWithKind(Object name, Object kind) {
    return '$name（$kind）';
  }

  @override
  String addSubOf(Object name) {
    return '「$name」のサブカテゴリを追加';
  }

  @override
  String newSubUnder(Object name) {
    return '「$name」の下にサブカテゴリを追加';
  }

  @override
  String get newTopCategory => '新しい第 1 階層カテゴリ';

  @override
  String get categoryNameHint => 'カテゴリ名';

  @override
  String get nameHint => '名前';

  @override
  String get renameCategory => 'カテゴリ名を変更';

  @override
  String get rename => '名前を変更';

  @override
  String get bookDeleteEntry => '帳簿を削除';

  @override
  String get bookDeleteConfirm =>
      'この帳簿を削除しますか？取引は保持されます（「すべて」で閲覧可）。帳簿はごみ箱から復元できます。';

  @override
  String get disableKeepHistory => '無効化（履歴は保持）';

  @override
  String get cancel => 'キャンセル';

  @override
  String get confirm => 'OK';

  @override
  String get done => '完了';

  @override
  String get next => '次へ';

  @override
  String get retry => '再試行';

  @override
  String get exportTitle => 'データのエクスポート';

  @override
  String get exportEntry => 'データのエクスポート';

  @override
  String get exportEntrySub => 'JSON 完全バックアップ／帳簿 CSV、完全オフライン';

  @override
  String get exportAuditEntry => 'エクスポート監査';

  @override
  String get exportAuditEntrySub => 'この端末から出たデータのローカル記録';

  @override
  String get exportStepRange => '1. 範囲';

  @override
  String get exportDomainLedger => '記帳';

  @override
  String get exportDomainLedgerSub => '帳簿・カテゴリ・すべての取引（振替／調整を含む）';

  @override
  String get exportDomainItems => 'アイテム';

  @override
  String get exportDomainItemsSub => 'アイテム・イベント・アイテムカテゴリ';

  @override
  String get exportDomainAccounts => '口座';

  @override
  String get exportDomainSchedule => '予定';

  @override
  String get exportDomainHealth => '健康';

  @override
  String get exportDomainVault => 'セーフ';

  @override
  String get exportDomainVaultSub => '認証情報は機密です：平文でエクスポートされます。ファイルを厳重に保管してください';

  @override
  String get exportDomainChecklists => 'チェックリスト';

  @override
  String get exportDomainPlaceFavs => 'お気に入りの場所';

  @override
  String get exportDomainNotes => 'クイックメモ';

  @override
  String get exportDomainAlbum => 'アルバム';

  @override
  String get exportPackModeTitle => 'パッケージの内容';

  @override
  String get exportPackModeFull => '完全パッケージ（推奨）';

  @override
  String get exportPackModeFullSub => 'データ＋写真／添付ファイル。zip 内にオフラインで読めるレポートを同梱';

  @override
  String get exportPackModeDataOnly => 'データのみ';

  @override
  String get exportPackModeDataOnlySub => '行のみ。写真／添付ファイルなし（小容量）';

  @override
  String get exportVaultConfirmTitle => 'セーフをエクスポートしますか？';

  @override
  String get exportVaultConfirmBody =>
      'エクスポート内のセーフの認証情報は平文です。ファイルを持つ人は誰でも読めます。含めますか？';

  @override
  String get exportXlsxDomainNote => 'Excel は記帳とアイテムのみ対応。他の範囲はスキップされます';

  @override
  String get exportXlsxNoDomain => 'Excel は記帳とアイテムのみ対応 — 少なくとも 1 つ選択してください';

  @override
  String get exportTimeRange => '期間';

  @override
  String get exportAllTime => '全期間';

  @override
  String get exportCustomRange => 'カスタム期間';

  @override
  String get exportRangeLedgerOnly => '期間フィルタは帳簿の取引にのみ適用されます';

  @override
  String get exportRangeRequired => '先に期間を選択してください';

  @override
  String get exportFrom => '開始日';

  @override
  String get exportTo => '終了日';

  @override
  String get exportStepFormat => '2. 形式';

  @override
  String get exportFormatJson => 'データパッケージ（zip 完全バックアップ）';

  @override
  String get exportFormatJsonSub => 'データ＋写真／添付ファイルと読めるレポート。インポート画面から完全復元可能';

  @override
  String get exportFormatCsv => 'CSV（帳簿ポータブル）';

  @override
  String get exportFormatCsvSub => '収支行。請求書インポーターで読み込み可能';

  @override
  String get exportCsvLedgerOnly => 'CSV は記帳のみエクスポート（振替／調整は計外行として出力）';

  @override
  String get exportFormatXlsx => 'Excel 完全版（.xlsx）';

  @override
  String get exportFormatXlsxSub =>
      '1 ファイル複数シート：帳簿／帳簿一覧／カテゴリ／口座／アイテム — 読み取り・再取込可能';

  @override
  String get exportXlsxRangeNote => '期間は帳簿シートにのみ適用。他のシートは常に全件。';

  @override
  String exportRangePrecisionNote(Object tz) {
    return '秒精度。ローカルのタイムゾーン（$tz）で解釈されます';
  }

  @override
  String get exportDeleteOne => 'この記録を削除';

  @override
  String get backupFileLabel => 'Abscondix バックアップ（json/xlsx）';

  @override
  String get importBackupTab => 'Abscondix バックアップをインポート';

  @override
  String get importExternalTab => '外部明細をインポート';

  @override
  String get importZipTitle => 'Abscondix データパッケージ（zip）';

  @override
  String get importZipModeFull => '完全パッケージ';

  @override
  String get importZipModeDataOnly => 'データのみ';

  @override
  String importZipDomainsN(int n) {
    return '$n 範囲';
  }

  @override
  String importZipFilesN(int n) {
    return '添付 $n 件';
  }

  @override
  String get importZipAllNote =>
      'パッケージ内の全範囲を復元します（マージ方式：挿入または更新のみ。ローカルデータは削除しません）。';

  @override
  String get pickBackupFile => 'バックアップファイルを選択（.zip / .json / .xlsx）';

  @override
  String get pickBackupHint =>
      'データパッケージ（zip）／JSON／Excel は「管理 → データのエクスポート」から。先にファイルを選び、次に復元範囲を。';

  @override
  String get importPickDomains => 'インポートする項目を選択';

  @override
  String get domainLedgerSubJ => '帳簿・カテゴリ・すべての取引（振替／調整を含む）';

  @override
  String get domainLedgerSubX => '帳簿・カテゴリ＋会計シート（取引はプレビューを経由）';

  @override
  String get importApply => '復元を開始';

  @override
  String get importBackupNote =>
      'マージ方式：同名の行は updated_at の新しい方で解決。既存データは削除されません。';

  @override
  String get externalOnlyLedger => '外部ソースは帳簿明細のみ対応（アイテム／口座は Abscondix バックアップで）';

  @override
  String get xlsxLedgerSheetBad => '帳簿シートを認識できません（ヘッダー不完全）';

  @override
  String xlsxMergedSummary(Object merged, Object skipped) {
    return 'アイテム／口座／帳簿／カテゴリ統合：$merged 件書き込み、$skipped 件現状維持';
  }

  @override
  String get fbTitle => 'バグ報告 / フィードバック';

  @override
  String get helpDocs => 'ドキュメント';

  @override
  String get apkDlTitle => 'APK をダウンロード';

  @override
  String get apkDlQrHint => '別の端末でスキャンしてダウンロード';

  @override
  String get helpCheckUpdate => 'アップデート / APK ダウンロード';

  @override
  String get helpFeedback => 'バグ報告／フィードバック';

  @override
  String get helpAbout => 'このアプリについて';

  @override
  String get helpPrivacy => 'プライバシーポリシー';

  @override
  String get termsTitle => '利用規約';

  @override
  String get termsSec1Title => '一、サービスの性質';

  @override
  String get termsSec1Body =>
      'Abscondix は家計、物品、健康などの個人・家庭向け記録ツールを提供します。データは既定で端末内に保存されます。同期を有効にした場合のみ、エンドツーエンド暗号化された形で接続先サーバーにアップロードされ、サーバーは内容を復号できません。';

  @override
  String get termsSec2Title => '二、アカウントとセキュリティ';

  @override
  String get termsSec2Body =>
      'アカウントはメールアドレスで登録します。マスターパスワードはあなたのデータへの唯一の鍵です。端末を離れず、当社も復元できません。利用可能な復旧コードなしに失うと、暗号化されたデータは復元できません。エンドツーエード暗号の設計上の帰結です。パスワードと復旧コードは厳重に保管してください。';

  @override
  String get termsSec3Title => '三、利用者の行為';

  @override
  String get termsSec3Body =>
      '本サービスを合法的に利用し、違法な情報を保存・拡散しないことを約定します。保存する内容とその適法性についての責任はあなたにあります。本アプリは記録ツールです。';

  @override
  String get termsSec4Title => '四、知的財産権';

  @override
  String get termsSec4Body =>
      '本ソフトウェアおよび関連する知的財産権は開発者に帰属します。アプリ内のオープンソース部分は各ライセンスに従います。あなたが保存するコンテンツはあなたの所有物であり、当社はいかなる権利も主張しません。';

  @override
  String get termsSec5Title => '五、データとバックアップ';

  @override
  String get termsSec5Body =>
      'データはあなたの所有物であり、アプリ内からいつでもエクスポートできます。定期的なバックアップを推奨します。法律の許す範囲において、端末の紛失、システム障害、パスワードの紛失によるデータ損失について当社は責任を負いません。';

  @override
  String get termsSec6Title => '六、免責事項';

  @override
  String get termsSec6Body =>
      '本サービスは「現状有姿」で提供されます。健康関連の記録・リマインダーは情報整理のみを目的とし、医療上の助言や診断ではありません。健康に関する判断は専門医にご相談ください。法律の許す最大限の範囲で、当社は間接的損害について責任を負いません。';

  @override
  String get termsSec7Title => '七、サービスの変更と終了';

  @override
  String get termsSec7Body =>
      'サービスは進化に伴い変更・終了する場合があります。ホスティングサービスを終了する場合は事前にお知らせし、データのエクスポート手段を提供します。セルフホストサーバーへの移行もいつでも可能です。';

  @override
  String get termsSec8Title => '八、準拠法と連絡先';

  @override
  String get termsSec8Body =>
      '本規約は適用される法令に準拠します。規約やサービスについての質問は support@abscondix.com までご連絡ください。';

  @override
  String get helpLicenses => 'オープンソースライセンス';

  @override
  String get helpChecking => '更新を確認中…';

  @override
  String get iosUpdateHint =>
      'iOS ではアプリ内更新に対応していません。開発中は Mac から再インストールしてください。App Store 公開後はストア経由で更新されます。';

  @override
  String get iosUpdateGoStore => 'App Store で開く';

  @override
  String get updStart => 'ダウンロード開始';

  @override
  String get updBrowserDownload => 'ブラウザでダウンロード';

  @override
  String get updLater => '後で';

  @override
  String get updCancelDl => 'キャンセル';

  @override
  String get updDownloading => 'ダウンロード中';

  @override
  String get updVerifying => '検証中…（SHA256）';

  @override
  String get updReady => 'ダウンロード完了・検証済み。インストールできます';

  @override
  String get updInstall => 'インストール';

  @override
  String get updNeedGrant =>
      '先に本アプリからのインストールを許可してください（システム設定、一度だけ）。戻って「インストール」を押してください';

  @override
  String get updGoSettings => '設定を開く';

  @override
  String get updVerifyFail => 'チェックサム不一致（SHA256）。ファイルを削除しました。後でお試しください';

  @override
  String get updNoSha => 'サーバーがチェックサム（SHA256）を提供していません。インストールを拒否しました';

  @override
  String updDownloadFail(Object reason) {
    return 'ダウンロード失敗：$reason';
  }

  @override
  String get updWebHint => 'ブラウザでダウンロードを開きました。後で手動インストールしてください';

  @override
  String helpUpdateAvailable(Object version) {
    return '新しいバージョン $version があります';
  }

  @override
  String helpUpdateUpToDate(Object version) {
    return '最新です（$version）';
  }

  @override
  String get helpUpdateNotes => 'リリースノート';

  @override
  String get helpUpdateNoInfo => '今は更新を確認できません。後でお試しください';

  @override
  String get helpUpdateNoServer => 'サーバー未設定（先に 管理 → アカウント）';

  @override
  String helpUpdateFetchFail(Object base) {
    return '$base からバージョン情報を取得できませんでした。後でお試しください';
  }

  @override
  String helpCurrentVersion(Object version) {
    return '現在のバージョン：$version';
  }

  @override
  String helpLatestVersion(Object version) {
    return '最新バージョン：$version（インストーラー）';
  }

  @override
  String helpApkVersion(Object version) {
    return 'インストーラーのバージョン：$version';
  }

  @override
  String get helpLocalNewer => '現在のバージョンの方が新しいです（ローカル／ベータビルド — ダウンロード不要）';

  @override
  String get aboutTitle => 'このアプリについて';

  @override
  String get aboutAppName => 'Abscondix';

  @override
  String get aboutVersion => 'バージョン';

  @override
  String get aboutBuild => 'ビルド';

  @override
  String get aboutServer => 'サーバー';

  @override
  String get aboutE2ee => 'エンドツーエンド暗号化';

  @override
  String get aboutE2eeOn => '有効';

  @override
  String get aboutE2eeOff => '無効';

  @override
  String get helpDocIntroTitle => 'はじめに';

  @override
  String get helpDocIntroBody =>
      'インストールしてすぐ使えます。データは既定でこの端末にのみ保存されます。タブ：記帳／アイテム／健康／予定／管理。右下の「＋」で取引を記録し、バッジからアイテム・健康記録・予定を追加できます。';

  @override
  String get helpDocLedgerTitle => '記帳';

  @override
  String get helpDocLedgerBody =>
      '複数の帳簿、2 階層カテゴリ、収入／支出／振替／期首／調整。Alipay／WeChat／銭迹／随手记／JD から CSV 取込、レシートの OCR スキャンに対応。金額は分単位まで正確で、履歴は追記専用です。';

  @override
  String get helpDocItemsTitle => 'アイテム';

  @override
  String get helpDocItemsBody =>
      '実物・デジタルの持ち物を管理：カテゴリツリー、場所辞書、保証・保険のリマインダー、サブスク検出。写真はエンドツーエンド暗号化で同期します。';

  @override
  String get helpDocHealthTitle => '健康記録';

  @override
  String get helpDocHealthBody => '受診・健診・服薬・指標を記録。証件写真や再診予定と連携。初回使用には同意が必要です。';

  @override
  String get helpDocScheduleTitle => '予定とリマインダー';

  @override
  String get helpDocScheduleBody =>
      'リスト表示（期限切れ／今日／今後／完了）、繰り返しルール、完了チェック、プッシュ通知（音は任意）。';

  @override
  String get helpDocVaultTitle => 'セーフ';

  @override
  String get helpDocVaultBody =>
      'パスワード、証明書、TOTP、キャッシュカード、SSH 鍵を保管。TOTP は端末内で計算され、秘密は端末の外に出ません。';

  @override
  String get helpDocAccountsTitle => '口座と通貨';

  @override
  String get helpDocAccountsBody =>
      '口座と通貨を管理：振替、残高スナップショット、換算。金額は最小通貨単位で保存されます。';

  @override
  String get helpDocSyncTitle => '同期とエンドツーエンド暗号化';

  @override
  String get helpDocSyncBody =>
      '既定でオフライン動作。E2EE 有効時、サーバーへ上げるものはすべて暗号化され（サーバーは平文を見ません）。マスターパスフレーズと 12 語の復旧コードを大切に保管してください。復旧コードでパスフレーズを再設定できます。';

  @override
  String get helpDocFamilyTitle => '家族共有とデータ主権';

  @override
  String get helpDocFamilyBody =>
      '家族グループを作り、帳簿・アイテム・予定・写真をドメイン全体／カテゴリ／個別で共有。エクスポート・インポート・ごみ箱・監査は「管理 → データ」にあります。';

  @override
  String get helpPrivIntroTitle => '原則';

  @override
  String get helpPrivIntroBody =>
      'Abscondix はデータ最小化とプライバシー優先：不要なものは収集せず、可能な限り端末内で処理します。';

  @override
  String get helpPrivCollectTitle => '収集するもの';

  @override
  String get helpPrivCollectBody =>
      'あなたが登録し同期を有効にしたときのみ、エンドツーエンド暗号化された暗号文が公式サーバーへアップロードされます。サーバーは復号できません。第三者の分析・広告 SDK は含まれません。';

  @override
  String get helpPrivLocalTitle => 'ローカルデータ';

  @override
  String get helpPrivLocalBody =>
      'データはローカル DB に保存され、全庫暗号化が有効なら暗号化して保存されます。「データ」からいつでもエクスポート・消去できます。';

  @override
  String get helpPrivCloudTitle => 'クラウドとアカウント';

  @override
  String get helpPrivCloudBody =>
      'アカウントトークンとマスターパスワードはアカウント識別と復号に使われ、パスワードは端末を離れません（鍵はローカル導出）。フィードバック（文章＋スクリーンショット）は送信時にのみサーバー管理者へ届きます。第三者メールは経由しません。 フィードバックメールは、あなたが自ら送信した場合にのみサポート宛てに届きます。同期サーバーは経由しません。';

  @override
  String get helpPrivThirdTitle => '第三者と共有';

  @override
  String get helpPrivThirdBody =>
      'データを第三者に売ったり共有したりすることはありません。家族共有は、参加したグループのメンバーにのみ見えます。';

  @override
  String get helpPrivOcrTitle => '認識品質フィードバック';

  @override
  String get helpPrivOcrBody =>
      '写真の認識は端末上で行われ、認識内容が自動的にアップロードされることはありません。「認識が不正確？改善にご協力ください」からフィードバックメールを自ら送信した場合、その内容（添付した書類写真を含む）は認識アルゴリズムの改善のみを目的として確認されます。送信前に添付ファイルを確認・削除できます。';

  @override
  String get helpPrivRightsTitle => 'あなたの権利';

  @override
  String get helpPrivRightsBody =>
      'データのエクスポート・編集・削除、アカウント削除（サーバー側データも消去）はいつでも可能です。';

  @override
  String get helpPrivContactTitle => 'お問い合わせ';

  @override
  String get helpPrivContactBody => 'プライバシーについてのご質問は「フィードバック」からご連絡ください。';

  @override
  String get exportRun => 'エクスポート';

  @override
  String get exportReadyHint => '「エクスポート」を押すとローカルファイルを生成します';

  @override
  String get exportDone => 'エクスポート完了';

  @override
  String get exportFileName => 'ファイル';

  @override
  String get exportFileSize => 'サイズ';

  @override
  String get exportRowCount => '行数';

  @override
  String get exportSavedTo => '保存先';

  @override
  String get exportJsonNote =>
      'データパッケージは完全バックアップ：全フィールドと削除済み記録を含み、解凍して閲覧でき、いつでもインポートから復元できます。';

  @override
  String get exportCsvNote =>
      'CSV はポータブル用：再取込できるのは収支行のみ。振替／調整行は閲覧用。完全バックアップには JSON を使ってください。';

  @override
  String get exportAuditNote => 'このエクスポートはローカル監査ログに記録されました（管理 → エクスポート監査）。';

  @override
  String get exportAuditTitle => 'エクスポート監査';

  @override
  String get exportAuditEmpty => 'データ流出の記録はまだありません';

  @override
  String get exportClearAudit => '全記録を消去';

  @override
  String get exportClearConfirm => 'エクスポート監査の全記録を消去しますか？';

  @override
  String get e2eeOn => '有効';

  @override
  String get e2eeEnableBtn => 'マスターパスフレーズを設定して有効化';

  @override
  String get e2eeChangePassBtn => 'パスフレーズを変更';

  @override
  String get accRecoveryEntry => '復旧コード';

  @override
  String get accNewDeviceLogin => '新しいデバイスでログイン';

  @override
  String get accRecoveryStatus => '復旧コード';

  @override
  String get accRecoveryOn => '生成済み';

  @override
  String get accRecoveryOnHint => '生成済み — 再表示不可。タップで再生成';

  @override
  String get accRecoveryCannotView =>
      '復旧コードは生成時に一度だけ表示されます。サーバーは暗号化された封筒のみを保存するため、生成した端末を含めどこでも単語を再表示できません。';

  @override
  String get accRecoveryOff => '未生成';

  @override
  String get accRecoveryOffHint =>
      '復旧コードがまだありません。マスターパスフレーズを失うと復旧できません — 今すぐ生成しましょう。';

  @override
  String get accRecoveryGenerate => '復旧コードを生成';

  @override
  String get accRecoveryRegenerate => '復旧コードを再生成';

  @override
  String get accRecoveryRegenConfirm => '再生成すると古いコードは直ちに無効になります。続けますか？';

  @override
  String get accRecoveryTitle => '復旧コード（書き留めてください）';

  @override
  String get accRecoveryHint =>
      '復旧コードは一度しか表示されません。書き留めて厳重に保管してください。マスターパスフレーズを失った場合にデータを復旧できます。';

  @override
  String get accRecoveryCopy => 'コピー';

  @override
  String get accRecoveryCopied => 'コピーしました';

  @override
  String get accRecoveryDone => '書き留めました';

  @override
  String get accRecoveryVerify => '書き写しを確認';

  @override
  String get accRecoveryVerifyTitle => '復旧コードの確認';

  @override
  String get accRecoveryVerifyHint => '12 語を順に入力し直してください（任意。書き写しの確認用）。';

  @override
  String get accRecoveryVerifyOk => '復旧コードを確認しました';

  @override
  String get accRecoveryVerifyFail => '復旧コードが一致しません — 確認して再試行してください';

  @override
  String get accRecoveryUse => '復旧コードで復旧';

  @override
  String get accRecoveryUseHint => '12 語を入力し、新しいマスターパスフレーズを設定してください。';

  @override
  String get accRecoveryCodeLabel => '復旧コード（12 語）';

  @override
  String get accRecoveryNewPass => '新しいマスターパスフレーズ（8 文字以上）';

  @override
  String get accRecoveryNewPassConfirm => '新しいパスフレーズを確認';

  @override
  String get accRecoveryPassMismatch => '2 つのパスフレーズが一致しません';

  @override
  String get accRecoveryRestored => '復旧しました — 新しいパスフレーズを設定済み';

  @override
  String get accRecoveryNeedPass => '復旧コードを生成するには現在のマスターパスフレーズを入力してください';

  @override
  String get accRecoveryUploadWarn =>
      '復旧コードがサーバーへアップロードされていません。アカウントから再試行してください。';

  @override
  String get e2eePassLabel => 'マスターパスフレーズ（8 文字以上）';

  @override
  String get e2eeNewPassLabel => '新しいパスフレーズ（8 文字以上）';

  @override
  String get e2eeOldPassLabel => '現在のパスフレーズ';

  @override
  String get e2eePassConfirmLabel => '確認のため再入力';

  @override
  String get e2eeEnableDesc =>
      '有効にすると、サーバーには暗号文と同期メタデータ（時刻／削除フラグ）のみが保存され、内容は一切保存されません。有効化時に 12 語の復旧コードが生成されます。必ず書き留めてください。パスフレーズを忘れた場合は復旧コードで再設定できます。';

  @override
  String get e2eePassChanged => 'パスフレーズを変更しました（データは再暗号化せず、封筒のみ再包装）';

  @override
  String get syncE2eeKeyMissing => 'E2EE 鍵が利用できません。先に復元してください';

  @override
  String get syncPlaintextDisabled =>
      '平文同期は無効です。先に下で E2EE を有効にしてから同期してください（データはエンドツーエンド暗号化されます）';

  @override
  String get bkNeedKeyTitle => '暗号の復元';

  @override
  String get bkNeedKeyBody =>
      'クラウドバックアップの復号には E2EE 鍵が必要です。マスターパスフレーズを入力してください（この端末内でのみ使用、アップロードされません）。';

  @override
  String get manageGroupLedger => '記帳';

  @override
  String get dataImportTitle => 'インポート';

  @override
  String get dataImportTile => 'データをインポート';

  @override
  String get dataImportSub => 'Abscondix データベース（JSON/ZIP/XLSX）——バックアップ復元と移行';

  @override
  String get dataExportTitle => 'エクスポート';

  @override
  String get accQuotaManage => 'プランと容量';

  @override
  String get accStatusServer => 'サーバー';

  @override
  String get accStatusUser => 'ユーザー';

  @override
  String get accStatusSync => '同期';

  @override
  String get accStatusE2ee => '暗号化';

  @override
  String get accE2eeMismatch => '一部の暗号化データを復号できません';

  @override
  String accE2eeMismatchHint(Object n) {
    return 'サーバーの $n 行をこの端末の鍵で復号できません。可能性は 2 つ：①この端末が新しい、または別の端末でパスフレーズを変えた — 下の「パスフレーズでロック解除」を押して修復；②以前のパスフレーズで暗号化された旧データ — どのパスフレーズでも復号できません（他のデータには影響なし）。「旧行を無視」で閉じられます。';
  }

  @override
  String get accE2eeRecoverBtn => 'パスワードでロック解除';

  @override
  String get accE2eeRecoverTitle => 'マスターパスワードを入力';

  @override
  String get accE2eeRecoverHint =>
      'このアカウントのマスターパスフレーズ（初めて暗号化を有効にしたときのもの）を入力してください。この端末は復号鍵を再生成します。ローカルの鍵が使えない場合は、サーバーに保存された鍵の封筒が自動で使われます。';

  @override
  String get accE2eeRecoverDone => 'ロック解除、同期中…';

  @override
  String get accStatusTier => 'プラン';

  @override
  String get accStatusUsage => '合計使用量';

  @override
  String get accStatusQuota => 'クォータ';

  @override
  String get entQuotaUnlimited => '無制限';

  @override
  String entQuotaGb(Object gb) {
    return '$gb GB';
  }

  @override
  String get e2eeEnabledToast => 'エンドツーエンド暗号化を有効にしました';

  @override
  String get entSection => 'メンバーシップとクォータ';

  @override
  String get entTierFree => '無料';

  @override
  String get entTierPro => 'Pro';

  @override
  String get entTierFounder => '創設メンバー';

  @override
  String entQuotaLabel(Object gb) {
    return 'ストレージ容量：$gb GB';
  }

  @override
  String get entRestore => '購入を復元';

  @override
  String get entReceiptLabel => 'Web レシート（base64 チケット）';

  @override
  String get entRestored => '復元しました';

  @override
  String get entEditQuota => 'クォータを調整';

  @override
  String get entEditQuotaHint =>
      'ストレージ容量の上限を自分で設定（整数 GB。空欄で解除）。暗号レコード・写真・バックアップは合算されます。';

  @override
  String get entQuotaGbLabel => 'クォータ（GB）';

  @override
  String get entQuotaReset => '既定値に戻す';

  @override
  String get entPrivacyPromise => 'エクスポート・暗号化・削除は永久に無料 — プライバシー本体は決して課金されません。';

  @override
  String get bkSection => 'クラウドバックアップ（E2EE）';

  @override
  String get bkAuto => '自動バックアップ（毎日）';

  @override
  String get bkNever => 'バックアップ未実施';

  @override
  String bkLast(Object time) {
    return '最終バックアップ：$time';
  }

  @override
  String get bkBackupNow => '今すぐバックアップ';

  @override
  String get bkRestore => 'バックアップから復元…';

  @override
  String get bkPrivacyNote =>
      'バックアップはエンドツーエンド暗号化でアップロードされ、サーバーには暗号文しか見えません。復元はクォータ制限を受けません。';

  @override
  String bkDone(Object kb, Object pruned) {
    return 'バックアップ完了：$kb KB（旧版 $pruned 件を整理）';
  }

  @override
  String get bkQuotaTitle => 'ストレージ容量がいっぱいです';

  @override
  String bkQuotaBody(Object quota, Object used) {
    return 'クォータ $quota GB、使用 $used GB（レコード・写真・バックアップ合算）。プランを上げるか、メンバーシップで上限を調整してください。';
  }

  @override
  String get bkQuotaGoEnt => 'メンバーシップへ';

  @override
  String get bkNoVersions => 'サーバーにバージョンがありません';

  @override
  String get bkPickVersion => '復元するバージョンを選択';

  @override
  String get bkRestoreConfirmTitle => 'バックアップを復元しますか？';

  @override
  String get bkRestoreConfirmBody =>
      'バックアップの内容はローカル DB にマージされます（削除は一切なし。同名行は updated_at の新しい方で解決）。';

  @override
  String bkRestored(Object n) {
    return '復元完了：$n 行を挿入／更新';
  }

  @override
  String get pvSection => 'プライバシー防御';

  @override
  String get pvBreachTitle => 'メール漏洩チェック（HIBP）';

  @override
  String get pvBreachDesc =>
      '漏洩チェックは haveibeenpwned.com へ直送（BYOK：あなた自身の API キー）— Abscondix サーバーは一切関与しません。手動実行のみでバックグラウンド調査はありません。';

  @override
  String get pvKeyOn => 'キー設定済み（問い合わせは HIBP へ直送）';

  @override
  String get pvKeyOff => 'HIBP API キーなし — 漏洩チェック不可';

  @override
  String get pvKeyLabel => 'HIBP API キー';

  @override
  String get pvKeySave => '保存';

  @override
  String get pvKeyClear => 'クリア';

  @override
  String get pvKeyHint =>
      'キーは haveibeenpwned.com/API/Key で取得（\$3.95/月〜）。この端末の安全なストレージにのみ保存され、リクエストはここから HIBP へ直送されます。';

  @override
  String get pvNoKey => 'HIBP API キー未設定 — 上で自分のキーを先に入力してください（ガイド参照）';

  @override
  String get pvBreachMissingNoKey =>
      'スコアに漏洩次元は含まれません（HIBP キーなし）— キーを設定してチェックすると含まれます。';

  @override
  String get pvNotChecked => '未チェック — 行をタップ';

  @override
  String pvBreachCount(Object n) {
    return '$n 件の漏洩で見つかりました';
  }

  @override
  String get pvAddEmailLabel => 'メールを追加';

  @override
  String get pvAdd => '追加';

  @override
  String get pvCheckAll => '全メールをチェック';

  @override
  String pvCheckFailed(Object msg) {
    return 'チェック失敗：$msg';
  }

  @override
  String get pvQuizTitle => '自己評価';

  @override
  String get pvQAuthCount => '有効なサードパーティ認可（アプリ／サイト／端末）';

  @override
  String get pvQDeviceLevel => '端末の権限確認習慣';

  @override
  String get pvDevLevel0 => '全く確認しない';

  @override
  String get pvDevLevel1 => 'たまに';

  @override
  String get pvDevLevel2 => '問題が出たときだけ';

  @override
  String get pvDevLevel3 => '定期的に権限を確認';

  @override
  String get pvQEmail2fa => 'メール本体に 2FA 有効';

  @override
  String get pvQPasswordManager => 'パスワードマネージャー利用';

  @override
  String get pvQAutolock => '端末で自動ロック有効';

  @override
  String get pvQBackupHabit => '定期的なバックアップ習慣';

  @override
  String get pvQPublicWifi => '公共 Wi-Fi での機密操作に注意';

  @override
  String get pvQBonus => 'アプリ外にデータのバックアップコピーがある（+5）';

  @override
  String get pvCompute => 'プライバシースコアを計算';

  @override
  String get pvGradeExcellent => '素晴らしい';

  @override
  String get pvGradeGood => '良好';

  @override
  String get pvGradePass => '合格';

  @override
  String get pvGradeRisk => 'リスクあり';

  @override
  String pvCompare(Object last, Object now) {
    return '以前 $last → 現在 $now';
  }

  @override
  String pvMissing(Object dims) {
    return '未測定：$dims（他の次元は正規化済み）';
  }

  @override
  String get pvDimBreach => '漏洩';

  @override
  String get pvDimAuth => '認可';

  @override
  String get pvDimDevice => '端末';

  @override
  String get pvDimBehavior => '行動';

  @override
  String get pvRBreaches => 'メールが漏洩コーパスに存在';

  @override
  String get pvRHighRisk => 'ハイリスクプラットフォームの漏洩';

  @override
  String get pvRAuth => '有効な認可が多すぎ';

  @override
  String get pvRDevice => '権限確認の頻度が低い';

  @override
  String get pvShareHint => 'プライバシースコアをスクリーンショット＆共有';

  @override
  String get importBill => '明細をインポート（Alipay／WeChat CSV）';

  @override
  String get language => '言語';

  @override
  String get layoutLockedItem => '必須';

  @override
  String get bellPreview => 'プレビュー';

  @override
  String get signOutTitle => 'サインアウト';

  @override
  String get signOutConfirm =>
      'サインアウト時にまずサーバーとの同期を確認します：同期済みならローカルデータをすべて削除し（サーバーのコピーは保持）、未同期ならロックまたはサインアウト（未同期データは失われます）を選べます。';

  @override
  String get signOutSyncChecking => 'サーバーとの同期状態を確認中…';

  @override
  String get signOutWipeConfirm =>
      'データは同期済みです。サインアウトするとこの端末のローカルデータをすべて削除します（サーバーのコピーは保持）。再び使うにはサインインして同期してください。サインアウトしますか？';

  @override
  String get signOutUnsyncedBody =>
      '未同期のデータがあります（同期失敗または写真のアップロード未完了）。今サインアウトするとそのデータは永久に失われます。ロックして、同期後にサインアウトすることもできます。';

  @override
  String get signOutNoServerBody =>
      '同期サーバーが未設定のため、ローカルデータはクラウドにありません。今サインアウトすると全データを永久に失います。ロックして、同期を設定してから後でサインアウトすることもできます。';

  @override
  String get signOutLockBtn => '代わりにロック（データ保持）';

  @override
  String get signOutLockedToast => 'ロックしました。データは保持されます。次回同期成功後にサインアウトしてください';

  @override
  String get signOutExitAnywayBtn => 'それでもサインアウト（未同期データは喪失）';

  @override
  String get signOutLoseConfirm => '未同期データは永久に失われ復元できません。それでもサインアウトしますか？';

  @override
  String get gateRecoverWithCode => '復旧コードで復旧（パスフレーズを忘れた）';

  @override
  String get accRecoveryVerifyFailRetryTitle => '確認失敗';

  @override
  String get accRecoveryVerifyFailRetry =>
      '復旧コードが一致しません — 書き写しミスの可能性があります。もう一度表示して確認しますか？';

  @override
  String get accRecoveryVerifyReshow => '再表示';

  @override
  String get screenshotAllowTitle => 'スクリーンショットを許可';

  @override
  String get screenshotAllowSub =>
      '既定はオフ：Android はスクリーンショット／録画をブロックし、iOS は録画中の内容をマスクします。オンにすると撮影可能になります（セーフは平文表示中も保護を強制します）。';

  @override
  String get accSwitchUseRecovery => 'パスフレーズを忘れた？復旧コードで復旧';

  @override
  String get accSwitchNeedUrlToken => '復旧パスにはまずサーバーアドレスとアカウントトークンが必要です';

  @override
  String get accSwitchRecovered => '復旧コードで復旧し、新しいパスフレーズを設定しました';

  @override
  String get screenCaptureMask => '画面録画を検出 — 録画終了まで内容を非表示にします';

  @override
  String get wipeLocalTitle => '初期化';

  @override
  String get wipeLocalDone => '初期インストール状態に戻しました';

  @override
  String get wipeInProgress => 'ローカルデータを消去中です。お待ちください…';

  @override
  String wipeFailed(Object e) {
    return '消去に失敗：$e\n再試行してください（中間状態は残りません）';
  }

  @override
  String wipeLocalFailed(Object err) {
    return '初期化に失敗しました：$err';
  }

  @override
  String get regPartialTitle => 'アカウント作成済み、暗号化は未設定';

  @override
  String regPartialBody(Object err) {
    return '登録が未完了です：$err\n\nアカウントは作成されました（トークン保存済み）が、暗号鍵が有効になっていません。管理 → アカウントで「パスフレーズを設定して有効化」を押して完了してください。それまで移行 QR は利用できません。';
  }

  @override
  String get cfgQrNeedE2ee => '暗号化を有効にするまで移行 QR は使えません — 先に「パスフレーズを設定して有効化」を';

  @override
  String get layoutUseDefault => '既定レイアウト';

  @override
  String get catTabExamKinds => '検査の種類';

  @override
  String get catTabMetricKinds => '指標の種類';

  @override
  String get kindListAdd => '種別を追加';

  @override
  String get kindRemoveTitle => '種別を削除';

  @override
  String get kindDeleteAction => '削除';

  @override
  String get kindRemoveConfirm =>
      '削除した種別はフォームのドロップダウンに表示されなくなります。履歴には残ります。削除しますか？';

  @override
  String get kindListHint => '種別辞書（同期済み）：追加した種別は該当フォームのドロップダウンに現れます。';

  @override
  String kindIdSubtitle(Object id) {
    return 'id $id（改名しても保存済み記録に影響しません）';
  }

  @override
  String get kindNewNameLabel => '新しい名前';

  @override
  String get catTabLocations => '場所';

  @override
  String get locAddRoom => '新しい部屋';

  @override
  String get locAddSpot => '場所候補を追加';

  @override
  String locAddSpotOf(Object room) {
    return '「$room」の下に場所を追加';
  }

  @override
  String get locRemoveRoom => '部屋を削除';

  @override
  String locRemoveRoomConfirm(Object room) {
    return '部屋「$room」を削除すると、その場所候補も削除されます（保存済みアイテムは無影響）。削除しますか？';
  }

  @override
  String get locRemoveSpot => '場所候補を削除';

  @override
  String locRemoveSpotConfirm(Object spot) {
    return '場所候補「$spot」を削除しますか？（保存済みアイテムは無影響）';
  }

  @override
  String get locDictHint => '場所辞書（2 階層の候補）：フォームの候補表示のみ。削除しても保存済みアイテムには影響しません。';

  @override
  String get appLockedHint => 'ロック中 — マスターパスフレーズでロック解除';

  @override
  String get appUnlock => 'ロック解除';

  @override
  String get newCategoryInline => '新しいカテゴリ';

  @override
  String get themeTitle => 'テーマ';

  @override
  String get themeAuto => 'システムに従う';

  @override
  String get themeClassic => 'クラシックダーク';

  @override
  String get themeLight => 'ライト';

  @override
  String get themeInk => '墨';

  @override
  String get themeCeladon => '青磁';

  @override
  String get bellSwitchTitle => 'リマインダーベル';

  @override
  String get bellSwitchSubtitle =>
      'リマインド時刻に鳴ります。通知をタップするかアプリを開くと停止します（システムのアラーム音声ストリーム）';

  @override
  String get followSystem => 'システムに従う';

  @override
  String get notTranslated => '未翻訳です';

  @override
  String get sectionAccounts => '口座';

  @override
  String get accountNew => '新しい口座';

  @override
  String get accountEdit => '口座を編集';

  @override
  String get accountName => '口座名';

  @override
  String get kindSavings => '貯蓄';

  @override
  String get kindCredit => 'クレジットカード';

  @override
  String get kindVirtualWallet => '電子ウォレット';

  @override
  String get accountCurrency => '通貨';

  @override
  String get accountInstitution => '金融機関（任意）';

  @override
  String get initialBalance => '期首残高（CNY、負も可）';

  @override
  String get targetBalance => '目標残高（差額は調整記入として記録）';

  @override
  String get accBalanceInvalid => '残高が不正です（負数可、小数点 2 桁まで）';

  @override
  String get accountDeleteTitle => '口座を削除';

  @override
  String accountDeleteConfirm(Object name) {
    return '「$name」を削除しますか？\n取引は残ります（口座欄は空に）。期首残高の記録も削除されます。';
  }

  @override
  String get toastAccountNameRequired => '口座名は必須です';

  @override
  String get setInitialBalance => '期首残高';

  @override
  String get accountPicker => '口座';

  @override
  String get uncategorizedFunds => '未分類';

  @override
  String get transferTab => '振替';

  @override
  String transferFromAmount(Object symbol) {
    return '金額（$symbol）';
  }

  @override
  String get initialBalanceRow => '期首残高';

  @override
  String get balanceAdjustRow => '残高調整';

  @override
  String balanceInline(Object amount) {
    return '残高 $amount';
  }

  @override
  String transferToLine(Object name) {
    return '$name へ振替';
  }

  @override
  String get rateInvalid => 'レートが不正です（正の数）';

  @override
  String transferRateLabel(Object from, Object to) {
    return 'レート（1 $from = $to）';
  }

  @override
  String get transferRateHint => '本日のレートがあれば自動挿入。調整可能です';

  @override
  String transferReceiveEstimate(Object symbol, Object amount) {
    return '受取 ≈ $symbol$amount';
  }

  @override
  String get transferFrom => '出金';

  @override
  String get transferTo => '入金';

  @override
  String get transferSameAccount => '出金と入金が同じ口座は選べません';

  @override
  String transferDone(Object filename) {
    return '暗号化パッケージを作成：$filename';
  }

  @override
  String get emptyMonth => '今月の記録がありません。+ で追加';

  @override
  String get amountInvalid => '金額が不正です（小数点 2 桁まで）';

  @override
  String get pickCategoryFirst => '先にカテゴリを選んでください';

  @override
  String get amountLabel => '金額（CNY）';

  @override
  String get noteOptional => 'メモ（任意）';

  @override
  String get today => '今日';

  @override
  String get save => '保存';

  @override
  String yearLabel(Object year) {
    return '$year';
  }

  @override
  String get balance => '残高';

  @override
  String get ledgerSummaryIncome => '収入';

  @override
  String get ledgerSummaryExpense => '支出';

  @override
  String ledgerHeroSub(Object month, Object book, Object count) {
    return '$month · $book · $count 帳簿';
  }

  @override
  String get ledgerDomainSettings => '記帳設定';

  @override
  String get ledgerBookAll => 'すべて';

  @override
  String get ledgerDomainBooks => '帳簿 · 口座 · カテゴリ';

  @override
  String get ledgerDomainBooksSub => '帳簿・口座・カテゴリを管理';

  @override
  String itemsSegVault(Object n) {
    return 'セーフ $n';
  }

  @override
  String get itemsDomainSettings => 'アイテム設定';

  @override
  String get itemsDomainCats => 'アイテムのカテゴリと場所';

  @override
  String get itemsDomainCatsSub => 'アイテムカテゴリと場所辞書を管理';

  @override
  String get todayHeroTitle => '今日';

  @override
  String todayHeroSub(Object date, Object n, Object m) {
    return '$date · タスク $n · 要フォロー $m';
  }

  @override
  String todayDigestExpense(Object amount) {
    return '今月の支出：$amount';
  }

  @override
  String todayTodoSummary(num n, num m) {
    return '今日のToDo $n 件（遅延 $m）';
  }

  @override
  String get todayViewAll => 'すべて見る（予定）';

  @override
  String todayDigestRemind(Object n) {
    return 'アイテムのリマインダー $n 件';
  }

  @override
  String get segChecklist => 'リスト';

  @override
  String get segForget => 'メモ';

  @override
  String get paletteSearchBtn => '検索';

  @override
  String get paletteRecordGroup => 'データ';

  @override
  String get paletteRecordSub => 'レコード';

  @override
  String get setGroupAccountData => 'アカウントとデータ';

  @override
  String get setGroupMe => 'アカウント';

  @override
  String get setGroupMyData => 'データ';

  @override
  String get accDangerZone => '危険な操作';

  @override
  String get autoLockTitle => '自動ロック';

  @override
  String get autoLockEnable => '自動ロック';

  @override
  String get autoLockOnPause => 'アプリを離れたらロック';

  @override
  String get autoLockOnSystemLock => '画面ロック時にロック';

  @override
  String get autoLockIdleLabel => 'アイドル時（アプリ前面・未操作）にロック';

  @override
  String get autoLockIdleNever => 'なし';

  @override
  String autoLockIdleMinutes(String n) {
    return '$n 分';
  }

  @override
  String get autoLockIdleCustom => 'カスタム';

  @override
  String get autoLockIdleMinUnit => '分';

  @override
  String get bioUnlockTitle => '生体認証クイック解除';

  @override
  String get bioUnlockSub =>
      'パスフレーズの代わりに指紋／顔を使用（保存されるのはロック解除鍵のみで、パスフレーズではありません）';

  @override
  String get bioUnlockNoLockHint => '自動ロックが無効（ロックされない）のため、クイックロック解除は不要です';

  @override
  String get bioUnlockEnableTitle => '生体認証ロック解除を有効化';

  @override
  String get categoryPickerTitle => 'カテゴリを選択';

  @override
  String get memberPicker => 'メンバー';

  @override
  String get memberPickerNone => '指定しない';

  @override
  String get memberNameLabel => 'メンバー名';

  @override
  String get bioUnlockEnableBody =>
      '確認のためマスターパスフレーズを入力 — この端末の安全なストレージに保存されるのはロック解除鍵（パスフレーズ自身ではない）だけで、生体認証後のクイック解除に使われます。';

  @override
  String get seedResetTitle => 'プリセットデータを再構築';

  @override
  String get seedResetSub => '現在の言語でプリセットの帳簿/カテゴリ/メンバー名を再構築（自作データは影響なし）';

  @override
  String get seedResetConfirm =>
      'プリセットを現在の言語の名前にリセットします（改名した項目と自作データはそのまま）。続行しますか？';

  @override
  String seedResetDone(Object n) {
    return 'プリセット $n 行を再構築しました';
  }

  @override
  String get bioUnlockAuthReason => 'クイック解除を有効にするため生体認証を行います';

  @override
  String get bioUnlockOn => '生体認証ロック解除を有効にしました';

  @override
  String get bioUnlockBtn => '生体認証でロック解除';

  @override
  String get bioUnlockNotAvail => 'この端末では生体認証を利用できません';

  @override
  String get itemsSegVaultPlain => 'セーフ';

  @override
  String get setGroupSafety => '安全';

  @override
  String get setGroupLook => 'カスタマイズ';

  @override
  String get setGroupAbout => 'ヘルプセンター';

  @override
  String get setGroupSecurity => 'セキュリティと動作';

  @override
  String get setGroupSmart => 'スマート';

  @override
  String get setGroupSub => 'サブスクリプション';

  @override
  String get setFabPos => '追加ボタンの位置';

  @override
  String get setFabLeft => '左';

  @override
  String get setFabLeftHint => '「追加」ボタンを左下へ（左利き向け）';

  @override
  String get privacySectionName => 'プライバシー';

  @override
  String get healthDomainCats => '健康の種類';

  @override
  String get itemStatusInPlace => '所定位置';

  @override
  String get itemStatusField => '状態';

  @override
  String get itemStatusLentOut => '貸出中';

  @override
  String get itemStatusTransferred => '譲渡済み';

  @override
  String get itemStatusConfiscated => '取り上げ';

  @override
  String get itemStatusLost => '紛失';

  @override
  String get itemStatusDiscarded => '廃棄済み';

  @override
  String get itemStatusConsumed => '消費済み';

  @override
  String get itemStatusSold => '売却済み';

  @override
  String get itemEventLend => '貸出';

  @override
  String get itemEventReturn => '返却';

  @override
  String get itemEventTransfer => '譲渡';

  @override
  String get itemEventConfiscate => '取り上げ';

  @override
  String get itemEventLose => '紛失届';

  @override
  String get itemEventDiscard => '廃棄';

  @override
  String get itemEventConsume => '消費';

  @override
  String get itemEventSell => '売却';

  @override
  String get itemEventNote => 'メモ';

  @override
  String get reminderWarranty => '保証';

  @override
  String get reminderValid => '有効期限';

  @override
  String get reminderReturnDue => '返却期限';

  @override
  String get reminderTrial => '試用終了';

  @override
  String get reminderPremium => '自動更新期限';

  @override
  String get reminderGrace => '期限切れ — 支払いを確認';

  @override
  String get reminderClaim => '保険請求期限';

  @override
  String get warrantyFilterLabel => '保証';

  @override
  String get warrantyAll => 'すべてのアイテム';

  @override
  String get warrantyIn => '保証内';

  @override
  String get warrantyExpiring => 'まもなく期限';

  @override
  String get warrantyExpired => '期限切れ';

  @override
  String warrantyLeft(Object n) {
    return '保証残り $n 日';
  }

  @override
  String warrantyExpiredAgo(Object n) {
    return '$n 日前に期限切れ';
  }

  @override
  String get subTitle => 'サブスクリプション';

  @override
  String get subMonthlyTotal => '月額合計';

  @override
  String get subYearlyTotal => '年額合計';

  @override
  String get subCycleMonthly => '毎月';

  @override
  String get subCycleQuarterly => '三か月ごと';

  @override
  String get subCycleYearly => '毎年';

  @override
  String subLastCharge(Object date) {
    return '前回 $date';
  }

  @override
  String subNextExpected(Object date) {
    return '次回 ~$date';
  }

  @override
  String subChargeCount(Object n) {
    return '$n 回の請求';
  }

  @override
  String get subEmpty => '継続課金は検出されませんでした';

  @override
  String get subEmptyHint =>
      '同じメモ＋金額が安定した間隔で 2 回以上出現すると検出されます。検出精度を上げるにはメモにサービス名を入れてください（例：「動画メンバーシップ」）。';

  @override
  String get subToItem => 'アイテムとして作成';

  @override
  String get subIgnore => '無視';

  @override
  String get subCreated => 'サブスクのアイテムを作成しました（更新リマインダー有効）';

  @override
  String get subEntryTooltip => 'サブスクリプション';

  @override
  String get kindPhysical => '実物';

  @override
  String get kindVirtual => 'デジタル';

  @override
  String get itemsTitle => 'アイテム';

  @override
  String get filterAll => 'すべて';

  @override
  String get showTerminal => '手放したものを表示（譲渡・廃棄）';

  @override
  String get hideTerminal => '手放したものを隠す';

  @override
  String get itemsEmpty => 'アイテムがまだありません。+ で追加';

  @override
  String get filterCategory => 'カテゴリ';

  @override
  String get filterAllCategories => 'すべてのカテゴリ';

  @override
  String get filterStatus => '状態';

  @override
  String get filterAllStatuses => 'すべての状態';

  @override
  String get menuReturn => '返却';

  @override
  String get menuGiveAway => '譲る';

  @override
  String get menuReportLost => '紛失として報告';

  @override
  String get menuDiscard => '破棄';

  @override
  String get menuRestore => '所定位置へ戻す';

  @override
  String get menuAddNote => 'メモを追加';

  @override
  String get menuHistory => 'イベント履歴';

  @override
  String restoreConfirm(Object name, Object status) {
    return '「$name」は現在 $status です。メインリストに戻しますか？履歴は保持され、復元メモが自動で追加されます。';
  }

  @override
  String get restoreDone => '復元しました';

  @override
  String daysOverdue(Object n) {
    return '$n 日超過';
  }

  @override
  String get dueToday => '本日期限';

  @override
  String daysLeft(Object n) {
    return '残り $n 日';
  }

  @override
  String get itemNew => '新しいアイテム';

  @override
  String get itemEdit => 'アイテムを編集';

  @override
  String get kindHint => '新しい種別は先に「管理 → アイテムカテゴリ」で作成してください';

  @override
  String get fieldName => '名前';

  @override
  String get fieldCategory => 'カテゴリ';

  @override
  String get fieldQuantity => '数量';

  @override
  String get fieldPrice => '価格（CNY）';

  @override
  String get fieldReturnDays => '試用（日）';

  @override
  String get fieldAcquiredDate => '取得日';

  @override
  String get fieldLocationRoom => '場所 · どこ';

  @override
  String get fieldLocationSpot => '場所 · どのへん';

  @override
  String get suggestionsHint => 'タップで入力 · 長押しで削除';

  @override
  String get noMatchHint => '一致する候補がありません。自由入力可（保存時に記憶）';

  @override
  String removeRoomConfirm(Object name) {
    return '「$name」の候補を削除しますか？';
  }

  @override
  String get removeRoomImpact => 'その「どのへん」候補も削除されます。候補のみに影響し、記録済みアイテムには影響しません。';

  @override
  String removeSpotConfirm(Object name) {
    return '「$name」の候補を削除しますか？';
  }

  @override
  String removeSpotImpact(Object room) {
    return '「$room」配下の候補のみに影響し、記録済みアイテムには影響しません。';
  }

  @override
  String get pickRoomFirst => '左の「どこ」を先に選ぶと「どのへん」が続きます';

  @override
  String get fieldWarranty => '保証期限';

  @override
  String get photoSectionTitle => '写真';

  @override
  String get photoAdd => '写真を追加';

  @override
  String get photoMissing => 'この端末にありません';

  @override
  String get photoMissingHint =>
      '写真はエンドツーエンド暗号化で同期されます。まだ届いていません — 追加した端末で同期して再試行を';

  @override
  String get photoPreviewTitle => '写真';

  @override
  String get photoDelete => '写真を削除';

  @override
  String get photoDeleteTitle => '写真を削除';

  @override
  String get photoDeleteConfirm => 'この写真を削除しますか？アイテムのサムネイルも消えます。';

  @override
  String get photoFileMissing =>
      'この端末に写真がなく、暗号化クラウド経路にも見つかりませんでした（取得試行済み）。追加した端末で同期してから再試行してください';

  @override
  String get fieldIssuer => '発行元';

  @override
  String get fieldValidUntil => '有効期限';

  @override
  String get unlimited => '期限なし';

  @override
  String get unlimitedLabel => '期限なし（長期）';

  @override
  String get unset => '未設定';

  @override
  String get fieldWebsite => 'ウェブサイト';

  @override
  String get websiteHint => '例：www.iqiyi.com';

  @override
  String get fieldAccountRef => '連携口座';

  @override
  String get accountRefHint => 'ユーザー名／電話／メール（パスワードは保存しない。パスワードマネージャーを使ってください）';

  @override
  String get fieldBalance => '残高（CNY）';

  @override
  String get autoRenew => '自動更新';

  @override
  String get toastNameRequired => '名前は必須です';

  @override
  String get toastCategoryRequired => 'カテゴリを選んでください';

  @override
  String get toastPriceInvalid => '価格が不正です（小数点 2 桁まで）';

  @override
  String get toastBalanceInvalid => '残高が不正です';

  @override
  String get btnUpdate => '更新';

  @override
  String get deleteItem => '削除';

  @override
  String get deleteItemTitle => 'アイテムを削除';

  @override
  String deleteItemConfirm(Object name) {
    return '「$name」を削除しますか？\nリストから消えます（イベント履歴は DB に残ります）。';
  }

  @override
  String recordEventTitle(Object name) {
    return '$name · イベントを記録';
  }

  @override
  String get eventTypeLabel => 'イベント種別';

  @override
  String get eventOther => 'その他（カスタム）';

  @override
  String get customTypeLabel => 'カスタム種別';

  @override
  String get customTypeHint => '例：修理／掃除';

  @override
  String get eventDateLabel => 'イベント日';

  @override
  String get counterpartyLabel => '相手';

  @override
  String get counterpartyRequired => '相手';

  @override
  String get counterpartyHint => '貸した先／渡した先／取上げた相手';

  @override
  String get expectedReturnLabel => '返却予定';

  @override
  String get toastTypeRequired => 'イベント種別を選ぶか入力してください';

  @override
  String get toastCounterpartyRequired => '相手は必須です（貸した先／渡した先／取上げた相手）';

  @override
  String get toastReturnDateRequired => '返却予定日を選んでください';

  @override
  String get btnRecord => '録音';

  @override
  String get noteLabel => 'メモ';

  @override
  String get itemCategoriesTitle => 'アイテムカテゴリ';

  @override
  String get newKind => '新しい種別';

  @override
  String categoryWithCount(Object name, Object n) {
    return '$name（$n）';
  }

  @override
  String newTopCategoryKind(Object kind) {
    return '新規第 1 階層（$kind）';
  }

  @override
  String get newKindTitle => '新しい種別名';

  @override
  String get disableKeepHistoryItems => '無効化（アイテムは保持）';

  @override
  String get defaultCategoryName => 'その他';

  @override
  String eventsHistoryTitle(Object name) {
    return 'イベント履歴 · $name';
  }

  @override
  String get noEvents => 'イベントはまだありません';

  @override
  String loadFailed(Object e) {
    return '読み込み失敗：$e';
  }

  @override
  String expectedReturnOn(Object date) {
    return '$date までに返却';
  }

  @override
  String get cfgShowQr => '端末移行 QR';

  @override
  String get cfgQrNeedSaved => '先にサーバー URL とトークンを入力してください';

  @override
  String get cfgQrHint =>
      'コードをスキャン（または下に 8 桁のペアリングコードを入力）し、新しい端末でマスターパスフレーズを入力してください。コードは一回限り・10 分間有効です。';

  @override
  String get cfgQrInvalid => '有効な設定コードではありません';

  @override
  String cfgQrExpiry(Object t) {
    return '$t まで有効（一回限り。期限後は再生成）';
  }

  @override
  String get cfgQrLegacyHint =>
      '旧形式の設定コードを取り込みました（資格情報を含む）。移行には新しいペアリングコードを推奨します（端末が個別に識別可能なまま）。';

  @override
  String get cfgQrImported => '入力済み — 確認して「保存」を押してください';

  @override
  String get cfgQrScanHint => 'もう一方の端末に表示された設定 QR にかざしてください';

  @override
  String scanCameraFailed(Object detail) {
    return 'カメラ初期化に失敗：$detail';
  }

  @override
  String get syncSaved => '保存済み';

  @override
  String get syncUnsaved => '未保存';

  @override
  String get syncNow => '今すぐ同期';

  @override
  String get syncNever => '未同期';

  @override
  String get syncSyncing => '同期中…';

  @override
  String get syncNotConfigured => '未設定';

  @override
  String syncOk(Object pushed, Object pulled) {
    return 'OK：送信 $pushed / 受信 $pulled';
  }

  @override
  String syncFailed(Object error) {
    return 'エラー：$error';
  }

  @override
  String get importTitle => 'インポート';

  @override
  String get csvFileLabel => 'CSV 明細';

  @override
  String get pickCsv => 'CSV 明細ファイルを選択';

  @override
  String get repick => 'ファイルを選び直す';

  @override
  String get importHint =>
      'Alipay／WeChat／銭迹（Qianji）／随手记（SuiShouJi）／JD Finance の CSV エクスポートに対応（GBK と UTF-8）。\n返金・未確定・振替・除外行は自動スキップ。同一ファイルの再インポートは新規 0 件と報告されます。';

  @override
  String get importUnrecognized =>
      '明細形式を認識できませんでした。対応するヘッダーが見つかりません。\n現在対応：Alipay／WeChat／銭迹／随手记／JD Finance。\n元の CSV をそのままエクスポートしたものを使ってください（Excel で再保存しない）。';

  @override
  String readFileFailed(Object e) {
    return 'ファイル読み取り失敗：$e';
  }

  @override
  String get noBook => '利用できる帳簿がありません。先に管理で作成してください';

  @override
  String missingCategory(Object n) {
    return '$n 行にカテゴリ未設定（既定マッピング外）。それぞれ選ぶか別のカテゴリを使ってください。';
  }

  @override
  String get confirmImport => 'インポート';

  @override
  String importDone(Object added, Object dup, Object invalid) {
    return 'インポート完了：新規 $added 件、重複スキップ $dup 件、無効スキップ $invalid 件';
  }

  @override
  String summarySource(Object src) {
    return 'ソース：$src';
  }

  @override
  String summaryImportable(Object n) {
    return '取込可能 $n 件';
  }

  @override
  String summaryDup(Object n) {
    return '重複 $n 件';
  }

  @override
  String summaryNoMap(Object n) {
    return 'カテゴリ未設定 $n 件';
  }

  @override
  String summarySkipped(Object n) {
    return '自動スキップ $n 件（返金・保留・除外など）';
  }

  @override
  String get noCategoryLabel => 'カテゴリなし';

  @override
  String skipPrefix(Object reason) {
    return 'スキップ：$reason';
  }

  @override
  String get dupRow => '重複（同一フィンガープリントが存在）';

  @override
  String get suspectedDup => '重複の疑い：既存の記録と同時刻・同額（メモは異なる）— 同一なら取込をキャンセル';

  @override
  String get txnDetailTitle => '取引の詳細';

  @override
  String get detailKind => '種別';

  @override
  String get detailCategory => 'カテゴリ';

  @override
  String get detailAmount => '金額';

  @override
  String get detailAccount => '口座';

  @override
  String get detailBalanceAfter => '取引後残高';

  @override
  String get detailTransferTo => '振替先口座';

  @override
  String get detailReceived => '受取額';

  @override
  String get detailRate => '為替レート';

  @override
  String rateOneTo(Object from, Object rate, Object to) {
    return '1 $from = $rate $to';
  }

  @override
  String get detailCurrency => '通貨';

  @override
  String get detailNote => 'メモ';

  @override
  String get detailTags => 'タグ';

  @override
  String get detailOccurredAt => '発生日時';

  @override
  String get detailCreatedAt => '記録日時';

  @override
  String get detailUuid => 'ID';

  @override
  String get noNote => 'メモなし';

  @override
  String get kindTransferRow => '振替';

  @override
  String get detailDelete => 'この取引を削除';

  @override
  String get currentBalanceLabel => '現在の残高';

  @override
  String get accountTxns => '取引';

  @override
  String get accountTxnsEmpty => '取引がありません';

  @override
  String fromAccountLine(Object name) {
    return '$name から';
  }

  @override
  String get trashTitle => 'ごみ箱';

  @override
  String get trashScopeLedger => '記帳のごみ箱';

  @override
  String get trashScopeItems => 'アイテムのごみ箱';

  @override
  String get trashScopeHealth => '健康のごみ箱';

  @override
  String get trashScopeToday => '予定のごみ箱';

  @override
  String get trashEmpty => 'ごみ箱は空です';

  @override
  String get addFirstTxn => '最初の記入を追加';

  @override
  String trashCount(Object n) {
    return '削除済み $n 件';
  }

  @override
  String get trashSub => '削除された記録はここに保存され、いつでも復元できます';

  @override
  String get restore => '復元';

  @override
  String get movedToTrash => 'ごみ箱へ移動しました';

  @override
  String selectionCount(num n) {
    return '$n 件選択中';
  }

  @override
  String get selectionAll => 'すべて選択';

  @override
  String deletedAtLine(Object time) {
    return '$time に削除';
  }

  @override
  String get trashTabDeleted => '削除済み';

  @override
  String get trashTabConflicts => '競合';

  @override
  String get conflictEmpty => '競合スナップショットはありません';

  @override
  String get conflictSub => '同期競合で上書きされた版はここに 30 日保管され、復元できます';

  @override
  String conflictLine(Object loser, Object winner) {
    return '$loser の版 · $winner で上書き';
  }

  @override
  String get healthEmpty => '健康記録がありません';

  @override
  String get healthAdd => '受診を追加';

  @override
  String get healthEdit => '受診を編集';

  @override
  String healthDatePick(Object date) {
    return '受診日 $date';
  }

  @override
  String get healthOrg => '医療機関';

  @override
  String get healthDepartment => '診療科';

  @override
  String get healthDoctor => '医師';

  @override
  String get healthChiefComplaint => '主訴';

  @override
  String get healthDiagnosis => '診断（医師の説明）';

  @override
  String get healthTreatment => '治療と処方';

  @override
  String get healthFollowupPick => '再診日（任意）';

  @override
  String healthFollowupOn(Object date) {
    return '再診 $date';
  }

  @override
  String get healthFollowupClear => '再診日を消す';

  @override
  String get healthNote => 'メモ';

  @override
  String get healthVisitFallback => '受診';

  @override
  String get healthFollowupGen => '再診予定を作成';

  @override
  String get healthFollowupDone => '再診予定を作成しました';

  @override
  String healthFollowupSchTitle(Object where) {
    return '再診：$where';
  }

  @override
  String healthYearLabel(Object y) {
    return '$y';
  }

  @override
  String get healthConsentTitle => '健康記録を有効にする';

  @override
  String get healthConsentAgree => '同意して有効化';

  @override
  String get healthConsentLater => 'あとで';

  @override
  String get healthConsentP1 => '保存されるもの：受診記録・服薬計画・健康指標。すべてあなたが手動で入力します。';

  @override
  String get healthConsentP2 =>
      '保存先：この端末内のみ（ローカル暗号化）。健康データのクラウド同期には常にエンドツーエンド暗号化が必要です。';

  @override
  String get healthConsentP3 => '保持：完全にあなたの管理下 — いつでも個別または全件を削除できます。';

  @override
  String get healthConsentP4 =>
      'Abscondix は医学的助言・診断・治療を提供しません。本機能は記録とリマインド専用です。';

  @override
  String get healthTabVisits => '受診';

  @override
  String get healthTabMetrics => '指標';

  @override
  String get metricEmpty => '指標がまだありません — 追加すると種類で絞り込めます';

  @override
  String get metricAdd => '指標を追加';

  @override
  String get metricTrendTitle => '推移';

  @override
  String get metricEdit => '指標を編集';

  @override
  String metricDatePick(Object date) {
    return '測定日 $date';
  }

  @override
  String get metricTypeLabel => '指標の種類';

  @override
  String get metricTypeBp => '血圧';

  @override
  String get metricTypeGlucose => '血糖値';

  @override
  String get metricTypeWeight => '体重';

  @override
  String get metricTypeHeight => '身長';

  @override
  String get metricTypeHr => '心拍数';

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
  String get metricUnitHr => 'bpm';

  @override
  String get metricUnitTemp => '°C';

  @override
  String get metricValueLabel => '値';

  @override
  String get metricValueRequired => '値は必須です';

  @override
  String get metricValueHint => '例：120/80 または 65.5';

  @override
  String get metricAll => 'すべて';

  @override
  String get metricLatest => '最新';

  @override
  String get metricEarliest => '最古';

  @override
  String get metricCount => '件数';

  @override
  String metricCountN(Object n) {
    return '$n 件';
  }

  @override
  String syncWarnBadCipherSkip(Object n) {
    return '旧鍵で暗号化された $n 行をスキップしました（サーバー側の鍵変更以前のデータ。この端末の鍵では読めないため無視）';
  }

  @override
  String get syncWarnGatedStalePush =>
      '新ルート（予定／セーフ／健康）の送信に失敗 — サーバー更新後に自動復旧します。操作は不要です';

  @override
  String get syncWarnGatedStalePull =>
      '新ルート（予定／セーフ／健康）の取得に失敗 — サーバー更新後に自動復旧します。操作は不要です';

  @override
  String syncWarnPhotoBlobFailed(Object detail) {
    return '写真チャンネル失敗：$detail';
  }

  @override
  String syncWarnPhotoBlobDropped(Object n) {
    return 'ハッシュ検証に失敗した $n 個の blob を破棄しました';
  }

  @override
  String get healthTabMeds => '服薬';

  @override
  String get medEmpty => '服薬計画がまだありません';

  @override
  String get medAdd => '服薬を追加';

  @override
  String get medEdit => '服薬を編集';

  @override
  String get medName => '薬剤名';

  @override
  String get medDosage => '用量（例：1 錠 250mg）';

  @override
  String get medTimes => '1 日の服用時刻';

  @override
  String get medAddTime => '時刻を追加';

  @override
  String medStartPick(Object date) {
    return '開始 $date';
  }

  @override
  String get medEndPick => '終了日（空欄＝継続）';

  @override
  String medEndsOn(Object date) {
    return '$date まで';
  }

  @override
  String get medEndClear => '終了日を消す';

  @override
  String get medOngoing => '継続中';

  @override
  String get medRemind => '時刻でリマインド';

  @override
  String get medRemindOn => 'リマインド有効';

  @override
  String get healthTabExams => '検査';

  @override
  String get examEmpty => '検査記録がまだありません';

  @override
  String get examAdd => '検査を追加';

  @override
  String get examEdit => '検査を編集';

  @override
  String examDatePick(Object date) {
    return '検査日 $date';
  }

  @override
  String get examKind => '検査の種類';

  @override
  String get examKindExam => '健診';

  @override
  String get examKindBlood => '血液検査';

  @override
  String get examKindImaging => '画像検査';

  @override
  String get examKindOther => 'その他';

  @override
  String get examOrg => '医療機関';

  @override
  String get examItems => '項目と結果（1 行 1 項目）';

  @override
  String get examConclusion => '所見・結論';

  @override
  String examPhotoN(Object n) {
    return '写真 $n 枚';
  }

  @override
  String exportRowsN(Object n) {
    return '$n 行';
  }

  @override
  String get photoImageFilter => '画像';

  @override
  String get photoSourceTakeCamera => '撮影する';

  @override
  String get photoSourceFromGallery => 'ライブラリから選ぶ';

  @override
  String get photoSourceTitle => '写真を追加';

  @override
  String get kitTitle => '緊急キット';

  @override
  String get kitIntro =>
      'もしもの事故でアカウントにアクセスできなくなったとき、信頼する相手が受け取れるよう重要データを事前にパッケージ化します。請求で待機期間が始まり、いつでも拒否（ベト）でき、普段の利用が解放を自動延期します。パッケージはエンドツーエンド暗号化 — サーバーは復号できません。';

  @override
  String get kitWaitDays => '待機日数';

  @override
  String get kitWaitDaysCustom => 'カスタム日数';

  @override
  String kitWaitDaysInvalid(Object min, Object max) {
    return '待機期間は $min〜$max 日で指定してください';
  }

  @override
  String kitMaterialBody(Object url, Object code) {
    return 'Abscondix 緊急キット受け取り資料\n受け取りリンク：$url\n受け取りコード：$code\nリンクを開きコードを入力してください（待機期間経過後）。';
  }

  @override
  String get kitWaitDaysHint => '相手は請求後 N 日待つ必要があります。あなたがアプリを開くたびに延期されます。';

  @override
  String get kitDaysUnit => '日';

  @override
  String get kitDomains => 'パッケージ範囲';

  @override
  String get kitVaultPick => 'セーフのエントリ（既定はオフ。相手はこれらの資格情報を平文で恒久的に保持します）';

  @override
  String get kitVaultEmpty => 'セーフにまだエントリがありません';

  @override
  String get kitNote => 'メッセージ';

  @override
  String get kitNoteHint => '相手へのメモ（任意）';

  @override
  String get kitContacts => '連絡先（1〜3 名、各自に待機日数）';

  @override
  String get kitAddContact => '連絡先を追加';

  @override
  String get kitClaimCode => '受け取りコード';

  @override
  String get kitRegenerate => '再生成';

  @override
  String get kitSave => 'パッケージ化して保存';

  @override
  String get kitSavedTitle => 'パッケージ化完了 — 受け取り資料を渡してください';

  @override
  String get kitClaimMaterialHint =>
      '受け取り資料（リンク＋コード）を別の経路で相手に渡してください。リンクを開いてコードを入力するだけです（待機期間経過後）。コードは連絡先編集時に再生成できます — 最新の資料を保管してください。';

  @override
  String get kitSlotLabel => 'スロット';

  @override
  String get kitMaterialCopied => '受け取り完了、閉じる';

  @override
  String get kitErrNoContact => '連絡先を 1 件以上追加してください';

  @override
  String get kitErrNoContent => '範囲またはセーフのエントリを 1 つ以上選択してください';

  @override
  String get kitStatusTitle => 'キット状態';

  @override
  String get kitBlobSize => 'パッケージサイズ';

  @override
  String get kitUpdatedAt => '更新';

  @override
  String get kitRequests => 'アクセス請求';

  @override
  String get kitNoRequests => '保留中の請求はありません';

  @override
  String get kitRequestedAt => '請求日時';

  @override
  String get kitReadyAt => '解放日時';

  @override
  String get kitVeto => '拒否';

  @override
  String get kitVetoDone => '請求を拒否しました';

  @override
  String get kitVetoFail => '拒否に失敗、再試行してください';

  @override
  String get kitClaimMaterialTitle => '受け取り資料';

  @override
  String get kitMaterialsLocked => 'セーフはロック中 — 資料を表示できません';

  @override
  String get kitLoadFail => 'キットデータの読み込みに失敗（ネットワークまたはサーバー不可）';

  @override
  String get kitRepack => '再パッケージ化';

  @override
  String get kitDelete => 'キットを削除';

  @override
  String get kitConfirmDelete => '相手は今後受け取れなくなります（受け取り済みの内容は取り消せません）。削除しますか？';

  @override
  String get kitDeleted => 'キットを削除しました';

  @override
  String get kitDeleteFail => '削除に失敗、再試行してください';

  @override
  String get kitShareButton => '共有／画像を保存';

  @override
  String get kitCopyButton => 'テキストをコピー';

  @override
  String get kitCopiedDone => '受け取り資料をコピーしました';

  @override
  String get kitShareUnsupported => 'ここではシステム共有を利用できません — テキストコピーを使用してください';

  @override
  String get kitContentTitle => 'パッケージ内容';

  @override
  String get kitRowsUnit => '行';

  @override
  String get kitVaultPickShort => 'セーフ';

  @override
  String get kitFilesSection => 'パッケージファイル（全キット共通）';

  @override
  String get kitFilesEmpty =>
      '遺言や契約書など任意のファイルを添付できます — 暗号化して保存され、受け取り後 files/ に原本が渡ります';

  @override
  String get kitFilesAdd => 'ファイルを追加';

  @override
  String get kitContentHint =>
      'ライブラリの実況カウント。自動再パッケージ化で同期を保ちます（リネーム・追加・削除・写真すべてがトリガー）。';

  @override
  String get kitAddNew => '新しい緊急キット';

  @override
  String get visitEmptyLight => '受診はまだありません（下に検査記録）';

  @override
  String get kitEmptyHint => 'キットはまだありません — 右下の + で最初のキットを作成';

  @override
  String get kitLimitHint => '緊急キットの上限に達しました';

  @override
  String get kitContactsUnit => '名';

  @override
  String kitPendingN(Object n, Object date) {
    return '保留中の請求 $n 件（最も早いもの $date）';
  }

  @override
  String get kitConfigure => '緊急キットを設定';

  @override
  String get kitEdit => '編集';

  @override
  String get kitRepacked => '再パッケージ化しました';

  @override
  String get kitUnlockToView => 'ロック解除して表示';

  @override
  String get kitUnlockPassphraseLabel => 'マスターパスフレーズ';

  @override
  String get kitUnlocked => 'ロック解除済み';

  @override
  String get kitUnlockFail => 'パスフレーズが違うか解除に失敗しました';

  @override
  String get kitClaimedOn => '受け取り日';

  @override
  String get kitVetoedOn => '拒否日';

  @override
  String get receiptScanTooltip => 'レシートをスキャンして取引を追加';

  @override
  String get receiptScanBtn => 'レシートをスキャン';

  @override
  String get regNickLabel => 'ニックネーム';

  @override
  String get regAvatarLabel => 'アバター';

  @override
  String get accProfileEntry => 'ニックネームとアバター';

  @override
  String get accProfileRefreshServer => 'プロフィールをサーバーから更新';

  @override
  String get accProfileRefreshConfirm =>
      'ローカルのプロフィールキャッシュを削除し、ニックネーム／アバターをサーバーから再取得するだけです。他のデータには触れません。続けますか？';

  @override
  String get accProfileRefreshDone => 'プロフィールをサーバーから更新しました';

  @override
  String get accProfileRefreshMissing => 'サーバーにプロフィールがありません。先に別の端末で保存してください';

  @override
  String get accProfileSaved => 'プロフィールを更新しました';

  @override
  String get accProfileNeedName => 'ニックネームは空にできません';

  @override
  String get layoutEditEntry => 'レイアウトを編集';

  @override
  String get avatarNotImage => '有効な画像ではありません。別のものを選んでください';

  @override
  String get storageUsageTitle => 'ストレージ（端末／クラウド）';

  @override
  String get storageLabelRecords => '暗号レコード';

  @override
  String get storageLabelFiles => 'ファイル';

  @override
  String get storageLabelBackup => 'バックアップ';

  @override
  String get storageLabelSpace => '使用量';

  @override
  String get storagePieTitle => 'クラウドストレージの内訳';

  @override
  String get storageCountHint => '件数には清掃待ちのごみ箱を含みます。クラウド合計はアカウント全体（全端末）の値です';

  @override
  String get noteTitle => 'クイックメモ';

  @override
  String get noteFieldTitle => 'タイトル（任意）';

  @override
  String get noteFieldContent => '本文';

  @override
  String get noteEmpty => 'メモはまだありません — + で書く';

  @override
  String get dataAddMedia => '写真／動画／音声／ファイル';

  @override
  String get dataAddVault => 'パスワード／証明書／キャッシュカード…';

  @override
  String get dataAddPlace => '場所';

  @override
  String get dataCatPhoto => '写真';

  @override
  String get dataCatVideo => '動画';

  @override
  String get dataCatAudio => '音声';

  @override
  String get dataCatFile => 'ファイル';

  @override
  String get dataCatPlace => '場所';

  @override
  String get dataCatAdd => '追加';

  @override
  String get dataCatOrderEdit => 'ライブラリのカテゴリ順';

  @override
  String get vaultBoxEmpty => 'セーフは空です — タブから項目を選んでここに格納';

  @override
  String get vaultBoxMoveOut => 'セーフから出す';

  @override
  String get vaultBoxPickTitle => 'セーフへ入れる項目を選択';

  @override
  String get dataEmptyTitle => 'ライブラリは空です';

  @override
  String get dataEmptyHint =>
      '写真・パスワード・証明書・カード・場所・メモ… ここに保管し、アイテムはセーフに移すとさらに安全です。';

  @override
  String get singleTabTitle => '既に別のタブで開いています';

  @override
  String get singleTabBody =>
      'データ保護のため、ブラウザでは 1 タブのみ対応です。開いているタブに戻り、閉じた後このページを更新してください。';

  @override
  String get storageTotalUsed => '合計使用量';

  @override
  String get storageUnlimited => '無制限';

  @override
  String get storageCloudUnavailable => 'クラウド使用量にはサインインが必要です（旧サーバーは非対応）';

  @override
  String get receiptScanEmpty => 'レシートの文字を認識できませんでした';

  @override
  String get receiptScanNoAmount => '金額を認識できませんでした。手入力してください';

  @override
  String get bellStyleTitle => 'ベルの音';

  @override
  String get bellStyleMarimba => 'マリンバ（既定）';

  @override
  String get bellStyleAlarm => 'クレッシェンドアラーム';

  @override
  String get bellStyleAscending => '明るい上昇';

  @override
  String get bellStyleBouncy => '弾むスタッカート';

  @override
  String get bellStyleDuet => 'マリンバ二重奏';

  @override
  String get bellStyleLullaby => 'やさしいカリンバ';

  @override
  String get ocrTurnToText => 'テキストへ';

  @override
  String get ocrResultTitle => '認識結果';

  @override
  String get ocrWriteIn => '記録に書き込む';

  @override
  String get ocrCopy => 'コピー';

  @override
  String get ocrEmpty => 'テキストを認識できませんでした';

  @override
  String get ocrFailed => '認識に失敗。再試行するか手入力してください';

  @override
  String get ocrNotSupported => 'この端末では文字認識を利用できません';

  @override
  String get ocrFbLink => '認識が不正確？改善にご協力ください';

  @override
  String get ocrFbDialogTitle => '認識の改善にご協力';

  @override
  String get ocrFbDialogBody =>
      'フィードバックメールはサポートチームが確認します。添付されたレシート写真は認識アルゴリズムの改善のみに使用されます。送信前にメールアプリで添付ファイルを確認・削除できます。認識内容が自動的にアップロードされることはありません。あなたが自ら送信したメールだけが端末を離れます。';

  @override
  String get ocrFbGo => '続ける';

  @override
  String get ocrFbMailSubject => '［OCR］認識品質フィードバック';

  @override
  String ocrFbMailBody(Object platform, Object version) {
    return '認識の問題を教えてください（書類の種類・何が間違っていたか）：\n\n\n元の書類の写真を添付してください（メールアプリで追加）——認識アルゴリズムの改善のみに使用します。\n\n——\nアプリバージョン：$version\nプラットフォーム：$platform';
  }

  @override
  String get groupSectionTitle => '家族共有';

  @override
  String get groupPageTitle => '家族共有';

  @override
  String get groupEmpty => 'グループがありません';

  @override
  String get groupCreate => 'グループを作成';

  @override
  String get groupCreateHint => 'グループ名（例：うちの家）';

  @override
  String get groupJoin => '参加';

  @override
  String get groupJoinHint => '招待コードを入力';

  @override
  String get groupRoleReadwrite => '読み書き';

  @override
  String get groupRoleReadonly => '閲覧のみ';

  @override
  String get groupMembersTitle => 'メンバー';

  @override
  String get groupInvite => '招待';

  @override
  String get groupInviteTitle => 'メンバーを招待';

  @override
  String get groupInviteHint => 'このコードか QR を家族に送ってください。1 回限り、7 日間有効。';

  @override
  String get groupInviteRoleLabel => '新メンバーの権限';

  @override
  String get groupCopyCode => 'コードをコピー';

  @override
  String get groupCopied => 'コピーしました';

  @override
  String get groupCreated => '家族グループを作成しました';

  @override
  String get groupJoined => '家族グループに参加しました';

  @override
  String get groupLeave => '退出';

  @override
  String get groupLeaveConfirm => 'このグループの共有データは表示されなくなります。';

  @override
  String get groupDissolve => 'グループを解散';

  @override
  String get groupDissolveConfirm =>
      '全メンバーがこのグループの共有データへアクセスできなくなります（元に戻せません）。';

  @override
  String get groupRemoveMember => 'メンバーを除外';

  @override
  String get groupRemoveConfirm => 'そのメンバーは共有データを表示できなくなります。';

  @override
  String get groupMakeReadwrite => '読み書きにする';

  @override
  String get groupMakeReadonly => '閲覧のみにする';

  @override
  String get groupMeSuffix => '（自分）';

  @override
  String get groupOwnerBadge => 'オーナー';

  @override
  String get bookShare => '家族グループと共有';

  @override
  String get bookSharedTooltip => '家族と共有';

  @override
  String get ledgerPickBook => '帳簿を選択';

  @override
  String get ledgerMyBooks => 'マイ帳簿';

  @override
  String get ledgerFamilyBooks => '家族の帳簿';

  @override
  String get groupInvitesManage => '招待を管理';

  @override
  String get groupInviteRevoke => '失効';

  @override
  String get groupInviteRevokeConfirm => 'この招待コードは直ちに無効になります。';

  @override
  String get groupInviteNone => '有効な招待はありません';

  @override
  String groupInviteUsed(Object used, Object max) {
    return '使用 $used/$max';
  }

  @override
  String get groupRotating => '共有鍵をローテーション中…';

  @override
  String get groupRotatedDone => '共有鍵をローテーションしました';

  @override
  String groupRotateFailed(Object error) {
    return 'ローテーション失敗：$error';
  }

  @override
  String get groupShareScope => '共有範囲';

  @override
  String get shareTreeEmpty => 'まだ何もありません';

  @override
  String get shareRowInheritedTooltip =>
      '上位の共有範囲（ドメイン／カテゴリ）でカバーされています。この項目を調整するには先に上位の共有を解除してください';

  @override
  String get shareTreeRecentLimit => '最新 50 件のみ表示中';

  @override
  String get groupJoinOpenTitle => '新メンバーの参加を許可';

  @override
  String get groupJoinOpenSub => 'オフにするとすべての招待コードが停止します。既存メンバーには影響しません';

  @override
  String get inviteStatusActive => '有効';

  @override
  String get inviteStatusUsed => '使用済み';

  @override
  String get inviteStatusExpired => '期限切れ';

  @override
  String get inviteStatusRevoked => '失効';

  @override
  String get groupRoleReadwriteSub => '記録の追加・編集と自分のコンテンツの共有が可能';

  @override
  String get groupRoleReadonlySub => '共有コンテンツの閲覧のみ';

  @override
  String get groupScanJoin => 'スキャンで参加';

  @override
  String get inviteShowQr => 'QR コードを表示';

  @override
  String get groupMembersLoadError =>
      'メンバーの読み込みに失敗 — グループから外された場合、ローカルのコピーは参考値です（データ管理で消去してください）';

  @override
  String get regModeInvite => '招待コード';

  @override
  String get regEmail => 'メールアドレス';

  @override
  String get regSendCode => 'コードを送信';

  @override
  String get regModeOpen => 'オープン登録';

  @override
  String get regVCodeLabel => 'メールコード';

  @override
  String get regOpenModeHint =>
      'コードを送信しました。受信したコードを入力して登録を完了してください。失敗時はサーバーの理由が表示されます（期間外／枠満）。';

  @override
  String get accRegisterBody =>
      'サーバー URL ＋招待コード（管理者発行の一回限り）＋マスターパスワード。同期と暗号化を一度に設定します。';

  @override
  String get regSubmit => '登録';

  @override
  String get regDoneTitle => '登録完了 — 同期設定済み';

  @override
  String regDoneUser(Object id) {
    return 'ユーザー ID：$id';
  }

  @override
  String get regDoneNext =>
      'トークン保存済み（上をコピー。管理 → アカウント → ペアリングコード設定から再取得可）。暗号化は有効、初回同期も完了 — やることはありません。';

  @override
  String get regDoneNextV2 =>
      'パスワード設定済み、暗号化有効、初回同期完了。\n\n別の端末で使うには「マイ端末」でペアリングコードを生成してください。';

  @override
  String get regSwitchTitle => 'アカウントを切り替えますか？ローカルデータがあります';

  @override
  String get regSwitchBody =>
      'この端末には現在のアカウントのデータと鍵が残っています。今切り替えると、次回同期でそのデータが新アカウントに送信されます。推奨：ローカルデータを消去し（旧アカウントのサーバー側は無傷）、新しいマスターパスフレーズを設定して同期してください。';

  @override
  String get regSwitchWipe => '消去して切り替え';

  @override
  String get accRegister => '新規登録';

  @override
  String get accCodeHint => '管理コンソールで発行された一回限りの招待コード — 新規アカウント作成に使用';

  @override
  String get accNewPassHint => '8 文字以上。データを暗号化します — 紛失時は復旧コードで再設定';

  @override
  String get accFieldUrl => 'サーバーURL';

  @override
  String get accFieldInviteCode => '招待コード';

  @override
  String get accFieldToken => 'アカウントトークン';

  @override
  String get accFieldMasterPass => 'マスターパスワード';

  @override
  String get accScanLogin => 'スキャンしてログイン';

  @override
  String get accPairGenerate => 'Web でログイン（コード）';

  @override
  String get accPairLoginWeb => 'ペアリングコードでログイン';

  @override
  String get accPairCodeLogin => 'ログイン';

  @override
  String get accPairCodeLabel => 'ペアリングコード';

  @override
  String get accPairCodeHint => 'サインイン済みのスマホで 8 桁コードを生成。10 分間有効・一回限り。';

  @override
  String get accPairLoginBody =>
      'スマホのペアリングコードとマスターパスフレーズを入力。コードはセッショントークンと引き換えるだけです。データの復号には引き続きパスフレーズが必要です。現在のアカウントのローカルデータは消去され（サーバーは無傷）、その後アカウントが復元されます。';

  @override
  String get accPairCodeTitle => 'Web ペアリングコード';

  @override
  String accPairCodeExpires(Object time) {
    return '$time まで有効';
  }

  @override
  String get accPairCodeCopy => 'コピー';

  @override
  String get accPairCodeCopied => 'コピーしました';

  @override
  String get accPairCodeRefresh => 'コードを更新';

  @override
  String get accPairCodeInvalid => '無効なコードです。新しいコードを生成してください';

  @override
  String get accPairCodeExpired => 'コードの有効期限が切れました。更新して再試行してください';

  @override
  String get accPairLocked => '試行回数が多すぎます。15分後にもう一度お試しください。';

  @override
  String get accNeedFields => 'すべての項目を入力してください（パスワード8文字以上）';

  @override
  String get accLoginTitle => 'ログイン';

  @override
  String get accLoginNeedFields => 'すべての項目を入力してください';

  @override
  String get accLoginBody => 'ログインするにはマスターパスワードを入力（QR の資格情報）';

  @override
  String accResendIn(Object s) {
    return '$s 秒後に再送';
  }

  @override
  String accCodeSent(Object delivery) {
    return 'コードを送信しました（$delivery）';
  }

  @override
  String get accSwitch => 'アカウントを切り替え';

  @override
  String get devicesPairCodeExpires => '有効期限';

  @override
  String get accAddDevice => 'デバイスを追加';

  @override
  String get devicesTitle => 'マイ端末';

  @override
  String get devicesEmpty =>
      'ペアリング済みの端末がありません（この端末はペアリングコードでサインインしていないか、サーバーが旧式です）';

  @override
  String devicesLoadFail(Object e) {
    return '読み込み失敗：$e';
  }

  @override
  String get devicesUnsupported => 'サーバーが古すぎます。端末管理は利用できません';

  @override
  String get deviceCurrent => '現在';

  @override
  String deviceLastUsed(Object t) {
    return '最終アクティブ：$t';
  }

  @override
  String get deviceRevoke => '失効';

  @override
  String get deviceRevokeTitle => '端末セッションを失効';

  @override
  String get deviceRevokeBody =>
      '失効すると、その端末の同期は直ちに停止し、ローカルデータ（写真・鍵を含む）は次回オンライン時に自動消去されます（取り消せません）。消去には端末がオンラインになる必要があります。';

  @override
  String get deviceRevokeCurrentBody =>
      'これは「現在の端末」です！失効すると同期が停止し、すべてのローカルデータ（写真・鍵を含む）は次回オンライン時に自動消去されます（取り消せません）。ローカルに必要なデータがないか確認してください。';

  @override
  String get deviceRevoked => '端末を失効しました';

  @override
  String get deviceRevokeCurrentDone =>
      '現在の端末を失効しました — ローカルデータは次回オンライン同期時に消去されます。続けるには再ペアリングしてください';

  @override
  String get syncLocked => 'ロック中';

  @override
  String get syncSessionRevoked =>
      'この端末は遠隔失効されました — ローカルデータは消去済みです。再ペアリングまたは再サインインしてください';

  @override
  String get accRecoverTitle => '同期トークンの復旧';

  @override
  String get accRecoverBody =>
      '紐付けたメール宛のコードで同期トークンを復旧します（旧トークンは失効。データには引き続きマスターパスフレーズが必要です）';

  @override
  String get accRecoverSendCode => 'コードを送信';

  @override
  String get accRecoverCodeHint => 'メールの 6 桁コードを入力';

  @override
  String get accRecoverCodeSent => 'コードを送信しました（そのメールにアカウントがあれば）';

  @override
  String get accRecoverSubmit => '確認して再発行';

  @override
  String get accRecoverDone => '新しいトークンを発行しました — 次のステップでマスターパスフレーズを入力してください';

  @override
  String get accEmailLoginWrongPass => 'パスワードが正しくありません。もう一度お試しください';

  @override
  String get accEmailLoginTitle => 'メールでログイン';

  @override
  String get accEmailLoginSend => 'ペアリングコードを送信';

  @override
  String get accEmailLoginBody => '紐付けたメールを入力すると、ペアリングコードが送られます（10 分間有効）';

  @override
  String get accEmailLoginCodeSent => 'コードを送信しました。受信箱を確認してください';

  @override
  String get accEmailLoginCodeHint => 'メールのペアリングコード（10分間有効）';

  @override
  String get accEmailLoginStep2Body => 'メールのペアリングコードとマスターパスワードを入力してください';

  @override
  String get accLoginDone => 'ログインしました';

  @override
  String get accRecoverEntry => 'トークンを復旧';

  @override
  String get accSwitchBody =>
      '現在のアカウントのローカルデータは消去され（サーバーは無傷）、その後新しいアカウントを設定し、パスフレーズで鍵を復元して同期します。';

  @override
  String get accSwitchTokenHint =>
      'アカウントのトークン：登録時に一度表示、旧端末の「ペアリングコード設定」からコピー可、または移行 QR のスキャンで取り込み';

  @override
  String get accSwitchPassHint => 'そのアカウントのマスターパスフレーズ';

  @override
  String get accSwitchDone => '切り替えました';

  @override
  String get accDelete => 'アカウントを削除';

  @override
  String get accDeletePassHint => '確認のためマスターパスワードを入力してください';

  @override
  String get accDeleteWrongPass => 'マスターパスワードが正しくありません';

  @override
  String get accDeleteWarning =>
      '警告：①サーバー上のこのアカウントの全データ（同期データ／写真／バックアップ／共有グループ）は完全に削除されます；②購入した権益（プラン・期間）はゼロに戻り、復元できません；③ローカルのデータと設定も消去されます。それでも削除しますか？';

  @override
  String get accDeleteNoConfig => 'この端末にアカウントが設定されていません';

  @override
  String get accDeleteDone => 'アカウントを削除しました。デバイスを初期化しました';

  @override
  String get accLock => 'ロック';

  @override
  String get accSignOutDone => 'ログアウトしました：この端末のローカルデータは消去済みです';

  @override
  String get wipeLocalConfirmNew =>
      'すべてのローカルデータと設定を消去し、初期状態に戻します。サーバーのデータには影響しません。続けますか？';

  @override
  String get gateSwitchRecover => 'アカウントトークンで復旧（アカウント切替）';

  @override
  String get gateSwitchRecoverHint =>
      'トークンとマスターパスワードをお持ちなら、サーバーから直接この端末を復元できます — リセット不要。';

  @override
  String get gateNoRecoveryHint =>
      'この端末に復元可能な鍵がありません（ローカルの封筒もサーバー設定も欠落）。パスフレーズではロック解除できません。';

  @override
  String get gateResetTitle => '端末をリセット';

  @override
  String get gateResetBody =>
      'ローカルの全データと設定を消去して初期状態に戻します（サーバーは無傷）。他に抜ける道はありません。リセットしますか？';

  @override
  String get subCloudBackup => 'クラウドバックアップ';

  @override
  String get accBadToken => 'トークンが無効かサーバーに届きません。サーバー URL とアカウントトークンを確認してください';

  @override
  String get accAdminTokenRejected =>
      'それは管理者トークン（SYNC_TOKEN）で、アカウントとしてログインできません — ユーザートークンを使ってください（コンソール／登録）';

  @override
  String get quickCaptureTxn => '記入を追加';

  @override
  String get quickCaptureItem => 'アイテムを追加';

  @override
  String get quickCaptureVault => 'セーフ項目を追加';

  @override
  String get placeFavAdd => '場所を追加';

  @override
  String get clNew => '新規リスト';

  @override
  String get shareTreeOwnerScoped => 'オーナーの共有';

  @override
  String get quickCaptureSchedule => '予定を追加';

  @override
  String get quickCaptureHealthVisit => '受診';

  @override
  String get quickCaptureHealthMetric => '指標';

  @override
  String get quickCaptureHealthMed => '服薬';

  @override
  String get quickCaptureHealthExam => '検査';

  @override
  String get segBasic => '基本';

  @override
  String get segDetail => '詳細';

  @override
  String get segExtra => 'その他';

  @override
  String get segLink => '連携とリマインド';

  @override
  String get emptyTasksHint => '最初の記録ができるとこのタスクカードは消えます';

  @override
  String get importBillTask => '明細をインポート';

  @override
  String get accStatusTitle => 'アカウント状態';

  @override
  String get accAccountManage => 'アカウント管理';

  @override
  String get errAccNameEmpty => '口座名は必須です';

  @override
  String get errAccKindUnknown => '不明な口座種別です';

  @override
  String get errAccCurrencyUnknown => '不明な通貨です（共通セット）';

  @override
  String get errAccNotFound => '口座が見つからないか削除されました';

  @override
  String get errAccTransferSame => '振替の両口座は異なる必要があります';

  @override
  String get errAccAmountPositive => '金額は正の数にしてください';

  @override
  String get errAccToAmountPositive => '受取金額は正の数にしてください';

  @override
  String get errTxnKindInvalid => '支出か収入を指定してください';

  @override
  String get errTxnAmountPositiveInt => '金額は正の整数（最小単位）にしてください';

  @override
  String get errTxnRefMissing => '帳簿／カテゴリは必須です';

  @override
  String get errBookNameEmpty => '帳簿名は必須です';

  @override
  String get errCatNameEmpty => 'カテゴリ名は必須です';

  @override
  String get errCatKindInvalid => 'カテゴリ種別は支出か収入です';

  @override
  String get errShareConflictAncestor =>
      'この項目は上位の共有範囲（ドメイン／カテゴリ）でカバーされています。先に上位の共有を解除してください';

  @override
  String get errHibpKeyInvalid => 'HIBP API キーが無効です（サブスクリプションとキーを確認）';

  @override
  String get errHibpRateLimited => 'HIBP のレート制限中です。しばらくしてから再試行してください';

  @override
  String errHibpQueryFailed(Object status) {
    return '漏洩検索に失敗しました（HTTP $status）';
  }

  @override
  String errHibpPasswordCheckFailed(Object status) {
    return 'パスワード検査に失敗しました（HTTP $status）';
  }

  @override
  String get errHibpEmailInvalid => 'メールアドレスの形式が不正です';

  @override
  String errKitContactsRange(Object max) {
    return '連絡先は 1〜$max 人にしてください';
  }

  @override
  String get errKitSlotDuplicate => '連絡先スロットが重複しています。調整して再試行してください';

  @override
  String get errKitConfigUnavailable => 'ローカル設定を利用できません（キーがロック中または未設定）';

  @override
  String get errFcDirectionUnknown => '方向は支出か収入です';

  @override
  String get errFcAmountPositive => '金額は正の整数（最小単位）にしてください';

  @override
  String get errFcDateFormat => '日付は yyyy-MM-dd 形式にしてください';

  @override
  String get errFcRepeatUnknown => '不明な繰り返しです';

  @override
  String get errFcUntilFormat => '繰り返し終了は yyyy-MM-dd 形式にしてください';

  @override
  String get errFcUntilBeforeDate => '繰り返し終了は予定日より前にできません';

  @override
  String get errFcCertaintyUnknown => '不明な確実度です';

  @override
  String get trashDomainForecast => '予算';

  @override
  String get ledgerSegBudget => '予算';

  @override
  String get quickCaptureForecast => '予測を追加';

  @override
  String get fcHint => '予測はあくまで推定で、実績と異なる場合があります。取引として自動記帳されることはありません。';

  @override
  String get fcPeriodTitle => '今期の見込み';

  @override
  String get fcExpectedNet => '期待純額';

  @override
  String get fcProjectionTitle => '残高シミュレーション';

  @override
  String get fcScenarioConservative => '保守的';

  @override
  String get fcScenarioNeutral => '中立';

  @override
  String get fcScenarioOptimistic => '楽観的';

  @override
  String fcLowestAt(Object date, Object amount) {
    return '最安 $date · $amount';
  }

  @override
  String fcShortfall(Object date, Object amount) {
    return '$date に $amount の不足が見込まれます — 確定支出が残高を超える可能性';
  }

  @override
  String fcHorizonDays(Object n) {
    return '今後 $n 日';
  }

  @override
  String get fcGroupExpired => '期限切れ';

  @override
  String fcGroupSoonDays(Object n) {
    return '今後 $n 日';
  }

  @override
  String get fcGroupPeriod => '今期';

  @override
  String get fcGroupLater => '後日';

  @override
  String get fcCertaintyCommitted => '確定';

  @override
  String get fcCertaintyLikely => '高い';

  @override
  String get fcCertaintyPossible => 'あり得る';

  @override
  String get fcRepeatNone => '1 回';

  @override
  String get fcRepeatWeekly => '毎週';

  @override
  String get fcRepeatMonthly => '毎月';

  @override
  String get fcRepeatQuarterly => '四半期ごと';

  @override
  String get fcRepeatYearly => '毎年';

  @override
  String get fcFormNew => '新しい予測';

  @override
  String get fcFormEdit => '予測を編集';

  @override
  String get fcFieldAmount => '金額（元）';

  @override
  String get fcFieldCategory => 'カテゴリ';

  @override
  String get fcCategoryUnset => '未分類';

  @override
  String get fcFieldExpectedDate => '予定日';

  @override
  String get fcFieldRepeat => '繰り返し';

  @override
  String get fcFieldRepeatUntil => '繰り返し終了';

  @override
  String get fcRepeatUntilUnset => '終了日なし';

  @override
  String get fcFieldCertainty => '確実度';

  @override
  String get fcFieldAccount => '口座';

  @override
  String get fcAccountUnset => '未指定';

  @override
  String get fcFieldNote => 'メモ';

  @override
  String get fcAmountInvalid => '金額は正の数にしてください';

  @override
  String get fcFixedHint => '固定費は通常毎月発生 — 月次繰り返しが最適です';

  @override
  String get fcDeleteTitle => '予測を削除';

  @override
  String get fcDeleteConfirm => 'ごみ箱へ移動し、いつでも復元できます。';

  @override
  String get fcDetailTitle => '予測の詳細';

  @override
  String get fcNextOccurrence => '次回';

  @override
  String get fcRecordNow => '今すぐ記帳';

  @override
  String get fcRecordHint => '取引入力を事前埋めするだけ — 確認するまで記帳されません。';

  @override
  String get fcEmpty => '予測はまだありません。+ で家賃・給与・賞与などを追加。';

  @override
  String get fcPurge => '期限切れを消去';

  @override
  String fcPurgeDone(Object n) {
    return '$n 件消去';
  }

  @override
  String get fcPurgeNone => '期限切れはありません';

  @override
  String get fcExpiredTag => '期限切れ（未記帳）';

  @override
  String get errVisitDateFormat => '受診日は yyyy-MM-dd 形式にしてください';

  @override
  String get errVisitFollowupDateFormat => '再診日は yyyy-MM-dd 形式にしてください';

  @override
  String get errMetricDateFormat => '測定日は yyyy-MM-dd 形式にしてください';

  @override
  String get errMetricTypeEmpty => '指標の種類は必須です';

  @override
  String get errMetricValueEmpty => '値は必須です';

  @override
  String errMedTimesCount(Object max) {
    return '1 日の回数は 1〜$max 回にしてください';
  }

  @override
  String get errMedTimeFormat => '時刻は HH:mm 形式にしてください';

  @override
  String get errMedStartDateFormat => '開始日は yyyy-MM-dd 形式にしてください';

  @override
  String get errMedEndDateFormat => '終了日は yyyy-MM-dd 形式にしてください';

  @override
  String get errMedEndBeforeStart => '終了日は開始日より前にできません';

  @override
  String get errExamDateFormat => '検査日は yyyy-MM-dd 形式にしてください';

  @override
  String get errExamKindEmpty => '検査の種類は必須です';

  @override
  String get errItemKindEmpty => '種類は必須です';

  @override
  String get errItemRefEmpty => 'アイテムは必須です';

  @override
  String get errItemNameEmpty => 'アイテム名は必須です';

  @override
  String get errItemCategoryEmpty => 'カテゴリは必須です';

  @override
  String get errItemQuantityMin => '数量は 1 以上にしてください';

  @override
  String get errItemReturnDaysMin => '返却／試用日数は 1 以上にしてください';

  @override
  String get errItemStatusEmpty => '状態は必須です';

  @override
  String get errItemNotFound => 'アイテムが見つからないか削除されました';

  @override
  String get errEventTypeEmpty => 'イベントの種類は必須です';

  @override
  String get errEventDateFormat => '日付は yyyy-MM-dd 形式にしてください';

  @override
  String get errEventReturnDateFormat => '返却予定日は yyyy-MM-dd 形式にしてください';

  @override
  String get errIcatNameEmpty => 'カテゴリ名は必須です';

  @override
  String get errIcatKindEmpty => '種類は必須です';

  @override
  String get errSchTitleEmpty => 'タイトルは必須です';

  @override
  String get errSchDateFormat => '日付は yyyy-MM-dd 形式にしてください';

  @override
  String get errSchTimeFormat => '時刻は HH:mm 形式にしてください';

  @override
  String get errSchKindUnknown => '不明な種別です';

  @override
  String get errSchRepeatUnknown => '不明な繰り返しです';

  @override
  String get errVltSiteEmpty => '名前は必須です';

  @override
  String get errVltUserEmpty => 'アカウントは必須です';

  @override
  String get errVltSecretEmpty => 'シークレット／番号は必須です';

  @override
  String get errVltTypeUnknown => '不明なエントリ種別です';

  @override
  String get errVltTotpBase32 => 'TOTP シークレットは Base32 にしてください';

  @override
  String get errMkPassSet => 'マスターパスフレーズは既に設定済みです（変更機能を使ってください）';

  @override
  String get errMkPassUnset => 'マスターパスフレーズがまだ設定されていません';

  @override
  String get errMkUnavailable => '暗号化の準備ができていません。マスターパスフレーズで復元してください';

  @override
  String get errGkInviteBad => '招待コードが不正か封筒が破損しています';

  @override
  String get errGkEnvelopeBad => 'グループの封筒を開けませんでした（キー不一致か受信者ではありません）';

  @override
  String get errGkContentBad => 'グループ封筒の内容が無効です';

  @override
  String get errCbKeyUnavailable => '暗号化の準備ができていません（先にパスフレーズで復元してください）';

  @override
  String get errCbFormatBad => 'バックアップ内容の形式が一致しません';

  @override
  String get errNetUnreachable =>
      'サーバーに接続できません。ネットワーク接続とサーバーアドレスを確認してください。インストール直後に失敗が続く場合は、システム設定でこのアプリのネットワークアクセスを許可（ワイヤレスデータ／ローカルネットワーク）してから再試行してください。';

  @override
  String get errMedNameEmpty => '薬名は必須です';

  @override
  String get errMemberNameEmpty => 'メンバー名は空にできません';

  @override
  String get errGkPhotoFekFail => '写真キーの展開に失敗しました（ローカルキー不一致）。共有前にキーを復元してください';

  @override
  String get errSyncNotConfigured => '先にサーバーアドレスとトークンを設定してください';

  @override
  String get errE2eeAlreadyEnabled =>
      'このサーバーでは E2EE が既に有効です——「マスターパスワードでロック解除」から元のパスワードを入力してください。再度有効化すると新しい鍵が生成され、旧データが復号できなくなります';

  @override
  String get errE2eeLocalDataNoEnvelope =>
      'この端末には旧鍵で暗号化されたデータがありますが、サーバーに対応する鍵エンベロープがありません。再有効化するとこれらは永久に復号不能になります。元のサーバーに接続して鍵を復元（アカウント切替＋元のパスワード）するか、「ローカルデータを消去」してください';

  @override
  String get errE2eeOtherDeviceEnabled =>
      '別の端末が先に E2EE を有効化しました。「マスターパスワードでロック解除」から元のパスワードで復元してください——再有効化すると旧データが復号できなくなります';

  @override
  String get errE2eeEnvelopeMissing => 'サーバーに鍵エンベロープがありません（先に元の端末で有効化してください）';

  @override
  String get errE2eeEnvelopeIncomplete => 'サーバーの鍵エンベロープが不完全です（wrapped_dek が不足）';

  @override
  String get errE2eeRecoveryUnsupported =>
      'サーバーのバージョンがリカバリーコードに対応していません——先にサーバーを更新してください';

  @override
  String get errE2eeRecoveryEnvelopeMissing =>
      'サーバーにリカバリーコードのエンベロープがありません（先に元の端末で生成してください）';

  @override
  String get errE2eeRecoveryEnvelopeIncomplete =>
      'サーバーのリカバリーエンベロープが不完全です（wrapped_dek が不足）';

  @override
  String get errE2eeNoLocalRecoveryEnvelope => 'この端末にリカバリーエンベロープがありません';

  @override
  String get errE2eeKeyMismatchServer =>
      'ローカルの鍵がサーバーのエンベロープと一致せず、パスワードでも復号できません。旧ローカル鍵は無効化されました。サーバーの現在のマスターパスワードでロック解除するか、リカバリーコードを使用してください';

  @override
  String get errE2eePassWrong =>
      'パスワードが正しくありません（サーバーエンベロープも試しました）。最近別の端末で変更した場合は最新のものを入力してください。失敗が続く場合はネットワークを確認して再試行してください';

  @override
  String get errE2eeLockedHint => 'ロック中——マスターパスワードを入力すると自動同期します';

  @override
  String get errE2eeDecryptMismatch =>
      '復号失敗：ローカル鍵がサーバーの暗号文と一致しません——新端末・再インストール後は「マスターパスワードでロック解除」で鍵を復元してください';

  @override
  String get errGroupKeyEnvelopeMissing =>
      'この端末にはグループ鍵エンベロープがありません——招待コードで再参加してください';

  @override
  String errGroupMemberKeysMissing(String count) {
    return 'メンバーの識別用公開鍵が不足（$count 名）——ローテーションを中止しました';
  }

  @override
  String get errGroupMemberKeysUnavailable => 'メンバーの公開鍵を取得できません——ローテーション利用不可';

  @override
  String get errGroupInviteEnvelopeMissing => '招待に鍵エンベロープがありません';

  @override
  String get errGroupKeyNotReady => 'グループに参加しましたが、グループ鍵はまだ準備中です';

  @override
  String get errGroupKeyUnavailable => 'グループ鍵を利用できません——グループに再入室してください';

  @override
  String get errSubCategoryCreateFailed => 'カテゴリの作成に失敗しました';

  @override
  String get errGkInviteNoEnvelope =>
      '招待にキー封筒がありません。グループオーナーに新しい招待を作ってもらってください';

  @override
  String get errGkJoinKeysPending =>
      'グループに参加しましたが、キーの準備がまだです。同期を再試行するか、オーナーにローテーションと再招待を依頼してください';

  @override
  String get errGkRotateMembersMissing =>
      'ID 公開鍵のないメンバーがいるためローテーションを中止しました。先に鍵設定を完了してもらってください';

  @override
  String get forgetTitle => '覚え書き（焚焼）';

  @override
  String get forgetLocalOnly => 'この端末のみ';

  @override
  String get forgetHint => 'さっとメモ — 期限が来たら燃えます…';

  @override
  String get forgetAdd => 'メモ（既定 TTL）';

  @override
  String get forgetOptions => 'メモのオプション';

  @override
  String get forgetDirectionLabel => '方向';

  @override
  String get forgetDirNone => 'なし';

  @override
  String get forgetDirOut => '貸した';

  @override
  String get forgetDirIn => '借りた';

  @override
  String get forgetAmountLabel => '金額（任意）';

  @override
  String get forgetAmountInvalid => '金額が不正です';

  @override
  String get forgetNeedContent => '先に何か書いてください';

  @override
  String get forgetSave => '保存';

  @override
  String get forgetTtlLabel => '保持期間';

  @override
  String forgetTtlDays(Object days) {
    return '$days 日';
  }

  @override
  String get forgetTtlCustom => 'カスタム';

  @override
  String forgetTtlCustomLabel(Object max) {
    return '日数（1〜$max）';
  }

  @override
  String forgetTtlInvalid(Object max) {
    return '日数は 1〜$max の範囲で';
  }

  @override
  String get forgetSaveOptions => 'オプションを保存';

  @override
  String get forgetEmpty => '保留中のメモはありません — さっと書けば、期限で燃えます';

  @override
  String get forgetBurnToday => '今日燃えます';

  @override
  String get forgetBurnTomorrow => '明日燃えます';

  @override
  String forgetBurnInDays(Object days) {
    return '残り $days 日';
  }

  @override
  String get forgetBurnNow => '燃焼中';

  @override
  String get forgetSettleTooltip => '精算（今すぐ燃やす）';

  @override
  String get forgetBurned => '燃えました';

  @override
  String forgetAdded(Object days) {
    return 'メモしました — $days 日後に燃えます';
  }

  @override
  String get vltTypePasskey => 'パスキー';

  @override
  String get vltSitePasskey => 'ウェブサイトまたはサービス';

  @override
  String get vltFieldRecovery => 'リカバリコード（任意）';

  @override
  String get vltAuthenticator => 'パスキーの保存先';

  @override
  String get vltAuthIcloud => 'iCloud キーチェーン';

  @override
  String get vltAuthBrowser => 'ブラウザまたはスマホ';

  @override
  String get vltAuthHardware => 'ハードウェアセキュリティキー';

  @override
  String get vltAuthManager => 'パスワードマネージャー';

  @override
  String get vltAuthOther => 'その他';

  @override
  String get accE2eeIgnoreBtn => '旧データを無視';

  @override
  String get placeKindName => '場所';

  @override
  String get placeAddAction => '場所を追加';

  @override
  String get placeEmpty => '保存した場所はまだありません — レストラン、お気に入りスポット、好きな場所を';

  @override
  String get placeGroupUngrouped => '未分類';

  @override
  String get placeFormAdd => '場所を追加';

  @override
  String get placeFormEdit => '場所を編集';

  @override
  String get placeFieldName => '場所の名前';

  @override
  String get placeFieldNote => 'メモ（任意）';

  @override
  String get placeFieldGroup => 'グループ（任意）';

  @override
  String get placeAdded => '保存しました';

  @override
  String get placeUpdated => '更新しました';

  @override
  String get placeDeleted => '削除しました';

  @override
  String placeDeleteConfirm(Object name) {
    return '「$name」を削除しますか？';
  }

  @override
  String get placeDeleteImpact => 'このお気に入りだけが削除され、他のデータには影響しません。';

  @override
  String get clPageTitle => 'チェックリスト';

  @override
  String get clCreate => '新しいチェックリスト';

  @override
  String get clPresetSection => 'プリセット';

  @override
  String get clMySection => 'マイチェックリスト';

  @override
  String get clMyEmpty => '自作リストはまだありません — 旅行準備、プロジェクト確認… 下から作成';

  @override
  String clSubtitle(Object n) {
    return '$n 項目';
  }

  @override
  String clSubtitleRich(Object n) {
    return '$n 項目 · 手順メモ付き';
  }

  @override
  String get clCreateTitle => '新しいチェックリスト';

  @override
  String clEditTitle(Object t) {
    return '「$t」を編集';
  }

  @override
  String get clFieldTitle => 'チェックリスト名';

  @override
  String get clFieldItem => '項目';

  @override
  String get clFieldDetail => 'メモ（任意 — 手順／注意）';

  @override
  String get clAddItem => '項目を追加';

  @override
  String get clEdit => 'チェックリストを編集';

  @override
  String get clResetChecks => 'チェックをリセット';

  @override
  String get clResetDone => 'リセットしました — 次の回しにどうぞ';

  @override
  String get clCreated => 'リストを作成しました';

  @override
  String get clSaved => 'リストを保存しました';

  @override
  String get clGone => 'リストが見つかりません（削除された可能性）';

  @override
  String get clErrTitleEmpty => 'タイトルは必須です';

  @override
  String get clErrNoItems => '最低 1 項目が必要です';

  @override
  String get placeFieldAddress => '住所（任意）';

  @override
  String get placeFieldAddressHint => '例：中山路 88 号（タップでナビ）';

  @override
  String get placeFieldCoord => '座標（任意）';

  @override
  String get placeFieldCoordHint => '地図共有リンクか座標を貼る、例：39.9042, 116.4074';

  @override
  String get albumTitle => 'ライブラリ';

  @override
  String get albumEmpty => 'まだ何もありません — + で追加（写真／動画／音声／ファイル、エンドツーエンド暗号化）';

  @override
  String get albumAddPhoto => '思い出を追加';

  @override
  String get albumRecStart => '録音を開始';

  @override
  String get albumRecRunning => '録音中…「停止」で保存';

  @override
  String get albumRecHint => '録音は暗号化され「思い出」に保存されます（この端末と同期端末のみ閲覧可）';

  @override
  String get albumFormatsHint =>
      'ファイル：PDF／Word／Excel／PPT／TXT／Markdown／CSV／JSON／ZIP；音声・動画：MP3／M4A／WAV／MP4／MOV など；各 128MB まで、エンドツーエンド暗号化';

  @override
  String get attachSectionTitle => '添付（エンドツーエンド暗号化）';

  @override
  String get attachOcrHint => '写真をタップするとプレビュー表示されます（プレビュー内で文字認識が利用できます）';

  @override
  String get attachAddPhoto => '写真';

  @override
  String get attachAddVideo => '動画';

  @override
  String get attachAddRec => '音声';

  @override
  String get attachAddFile => 'ファイル';

  @override
  String get attachAdd => '添付を追加';

  @override
  String get attachOpen => '開く';

  @override
  String attachBadType(Object ext) {
    return '.$ext は未対応の形式です（PDF／Office／TXT／ZIP などは対応）';
  }

  @override
  String get attachRec => '録音';

  @override
  String get attachRecStop => '停止';

  @override
  String get attachMicDenied => 'マイク権限が拒否されました（システム設定で許可して再試行）';

  @override
  String get attachVideo => '動画';

  @override
  String get attachTooLarge => 'ファイルが 128MB の上限を超えています（短いクリップにするか圧縮してください）';

  @override
  String get videoSourceTitle => '動画のソースを選択';

  @override
  String get videoSourceRecord => '動画を撮る';

  @override
  String get videoSourceFromGallery => 'ギャラリーから';

  @override
  String get videoSourceFilter => '動画ファイル';

  @override
  String mapOpenIn(Object a) {
    return '「$a」を地図で開く';
  }

  @override
  String get mapOpenFailed => '地図を開けませんでした（アプリ未インストール？）';

  @override
  String get mapAmap => 'Amap（高德地図）';

  @override
  String get mapBaidu => '百度地図';

  @override
  String get mapApple => 'Apple マップ';

  @override
  String get mapGoogle => 'Google マップ';

  @override
  String get notifyTapStopBell => 'この通知をタップしてベルを停止';

  @override
  String get rebootHintTitle => '再起動後のリマインダーについて';

  @override
  String get rebootHintBody =>
      '一部のスマホ（Xiaomi／Redmi など）は再起動後のアプリ自動起動を制限するため、登録済みリマインダーが通知・着信しなくなることがあります。その場合はシステム設定で本アプリの自動起動を許可すると復旧します。再起動しない限りリマインダーは正常に動きます。選択はあなた次第です。';

  @override
  String get clCopy => 'リストをコピー';

  @override
  String get clCopied => 'マイリストにコピーしました — 好きに改名できます';

  @override
  String get clCopySuffix => '（コピー）';

  @override
  String get clExpandAll => 'すべて展開';

  @override
  String get clCollapseAll => 'すべて折りたたむ';

  @override
  String get clResetPreset => 'プリセットに戻す';

  @override
  String get clResetPresetConfirm =>
      'このリストだけ戻します：タイトルと項目は工場出荷時へ。現在のチェックと編集内容は破棄されます。';

  @override
  String get overviewIncomeStructure => '収入構成';

  @override
  String get overviewExpenseLayers => '支出レイヤー';

  @override
  String get overviewFixedExpense => '固定費';

  @override
  String get overviewVariableExpense => '変動費';

  @override
  String get overviewFixedTag => '固定';

  @override
  String get overviewTrend => '推移';

  @override
  String get overviewCashFlow => 'キャッシュフロー';

  @override
  String get overviewNetWorth => '純資産';

  @override
  String get accountsAssets => '資産';

  @override
  String get accountsLiabilities => '負債';

  @override
  String get kindCounterparty => '相手方';

  @override
  String get ledgerSegOverview => '概覧';

  @override
  String get ledgerSegDetail => '明細';

  @override
  String get ledgerSegAccounts => '口座';

  @override
  String get filterBooks => '帳簿';

  @override
  String get filterAccounts => '口座';

  @override
  String get filterPeriodWeek => '週';

  @override
  String get filterPeriodMonth => '月';

  @override
  String get filterPeriodQuarter => '四半期';

  @override
  String get filterPeriodYear => '年';

  @override
  String get bookHidden => '非表示';

  @override
  String get bookShow => '表示';

  @override
  String get bookHide => '非表示';

  @override
  String get accHidden => '非表示';

  @override
  String get accShow => '表示';

  @override
  String get accHide => '非表示';

  @override
  String get bookClosed => '決済済み';

  @override
  String get prefWeekStart => '週の開始';

  @override
  String get prefWeekStartMon => '月曜日';

  @override
  String get prefWeekStartSun => '日曜日';

  @override
  String get admCancel => 'キャンセル';

  @override
  String get admCopy => 'コピー';

  @override
  String get admOk => 'OK';

  @override
  String get admUserEmail => 'メール';

  @override
  String get formDiscardChangesHint => '未保存の変更があります。破棄しますか？';

  @override
  String get formDiscardChangesConfirm => '破棄';

  @override
  String get categoryTier1 => 'カテゴリ';

  @override
  String get hierarchyCardTitle => 'ニーズ階層の分布';

  @override
  String get categoryTier2 => 'サブカテゴリ（任意）';

  @override
  String get categoryTier2None => '第1階層のみ';

  @override
  String get regConfiguring => 'エンドツーエンド暗号化を設定中…';

  @override
  String get accStatusTierExpiry => '有効期限';

  @override
  String get entTierNoExpiry => '永久';

  @override
  String get loginProgress => 'サインイン中…';

  @override
  String syncProgressBanner(Object count) {
    return 'データを同期中…（$count 行取得）';
  }

  @override
  String get helpDataCollectionTitle => '個人情報の収集';

  @override
  String get helpDataSharingTitle => '第三者への情報提供';

  @override
  String get helpPermissionsTitle => 'システム権限について';

  @override
  String get helpDisclaimerTitle => '免責事項';

  @override
  String get helpDcCollectGroup => '収集する情報';

  @override
  String get helpDcNotCollectGroup => '収集しない情報';

  @override
  String get helpDcLogsGroup => 'ログ（30 日間ローテーション）';

  @override
  String get helpDcRowEmail => 'メールアドレス';

  @override
  String get helpDcRowEmailP => '登録、ログイン確認、アカウント復旧、サービス通知';

  @override
  String get helpDcRowUsage => '使用量（保存バイト数／行数）';

  @override
  String get helpDcRowUsageP => 'クォータ管理と使用量表示';

  @override
  String get helpDcRowActive => '最終アクティブ時刻';

  @override
  String get helpDcRowActiveP => 'サービス運用、緊急キット待機期間の計算';

  @override
  String get helpDcRowDevice => '端末のプラットフォームと名前';

  @override
  String get helpDcRowDeviceP => '端末管理（「マイ端末」に表示）';

  @override
  String get helpDcRowProfile => 'ニックネームとアバター';

  @override
  String get helpDcRowProfileP => '家族グループでのメンバー識別（エンドツーエンド暗号化で保存）';

  @override
  String get helpDcRowOcr => '認識品質フィードバック';

  @override
  String get helpDcRowOcrP => 'フィードバックメールを自ら送信した場合のみ——添付書類は認識改善のみに使用';

  @override
  String get helpDcNoContent => 'データの内容';

  @override
  String get helpDcNoContentP => 'エンドツーエンド暗号化——サーバーは読み取れません';

  @override
  String get helpDcNoContacts => '連絡先／位置情報／写真情報';

  @override
  String get helpDcNoContactsP => '収集も送信も行いません';

  @override
  String get helpDcNoTrackers => '広告識別子／端末 ID';

  @override
  String get helpDcNoTrackersP => '収集しません';

  @override
  String get helpDcNoBehavior => '行動履歴／クリックストリーム';

  @override
  String get helpDcNoBehaviorP => '収集せず、第三者分析もありません';

  @override
  String get helpDcRowLog => 'IP アドレスとリクエストパス';

  @override
  String get helpDcRowLogP => 'セキュリティ調査のみ。30 日後に自動削除';

  @override
  String get helpDcRequired => '必須';

  @override
  String get helpDcOptional => '任意';

  @override
  String get helpDcFooter =>
      '本リストは中華人民共和国個人情報保護法第 17 条に基づきます。詳細はプライバシーポリシーをご覧ください。';

  @override
  String get helpDsIntro => '以下の場合を除き、個人情報を第三者に提供することはありません。';

  @override
  String get helpDsMail => 'メール配信（Aliyun）';

  @override
  String get helpDsMailP =>
      '目的：確認コード・ペアリングコード・緊急キット通知の送信。提供内容：受信者のメールアドレス。配信チャネルには Aliyun DirectMail を使用します。';

  @override
  String get helpDsPay => '決済プロバイダ（Apple / Google / Paddle）';

  @override
  String get helpDsPayP =>
      '目的：サブスクリプションの支払い処理。提供内容：注文情報（データの内容は含みません）。支払いはプロバイダが直接処理し、支払情報は保存しません。';

  @override
  String get helpDsNoSell => 'データを売らない';

  @override
  String get helpDsNoSellP => '個人情報を第三者に売買することはありません。';

  @override
  String get helpDsNoAds => '広告なし';

  @override
  String get helpDsNoAdsP => '広告なし、第三者分析 SDK なし、行動追跡なし。';

  @override
  String get helpDsNoTrain => 'AI 学習に不使用';

  @override
  String get helpDsNoTrainP =>
      'データはエンドツーエンド暗号化されておりアクセスできないため、モデル学習に使うこともできません。';

  @override
  String get helpPermCamera => 'カメラ（撮影）';

  @override
  String get helpPermCameraP => '添付写真の撮影時のみ。バックグラウンドでは起動しません。';

  @override
  String get helpPermPhotos => 'フォトライブラリ（写真を選択）';

  @override
  String get helpPermPhotosP => '添付写真の追加時。選択した写真のみで、全体スキャンはしません。';

  @override
  String get helpPermNotif => '通知（予定／服薬リマインダー）';

  @override
  String get helpPermNotifP => '端末内で動くローカル通知。通信は伴いません。';

  @override
  String get helpPermNetwork => 'ネットワーク（データ同期）';

  @override
  String get helpPermNetworkP => 'クラウド同期サーバーとの通信——エンドツーエンド暗号化された同期とバックアップのため。';

  @override
  String get helpPermBiometric => '生体認証（Face ID／指紋）';

  @override
  String get helpPermBiometricP =>
      'システムの生体認証を呼び出すだけ——アプリは指紋や顔のデータを収集・保存せず、合否の結果のみを受け取ります。ロック解除の鍵はシステムの安全なストレージに保存されます。';

  @override
  String get helpPermFooter =>
      '以上が本アプリが要求するすべてのシステム権限です。連絡先、バックグラウンド位置情報、バックグラウンドでのクリップボード読み取りは要求しません。';

  @override
  String get helpDiscHealth => '健康記録';

  @override
  String get helpDiscHealthP =>
      '健康機能は受診・服薬・検査の記録、リマインダー、保管のみを行い、医学的助言・診断・治療は提供しません。健康上の問題は医師にご相談ください。';

  @override
  String get helpDiscSecurity => 'データの安全';

  @override
  String get helpDiscSecurityP =>
      'データはエンドツーエンド暗号化で保護されています。マスターパスフレーズと復旧フレーズは厳重に保管してください。紛失するとサーバー側のデータは復元できません。定期的にバックアップをエクスポートしてください。';

  @override
  String get helpDiscAvail => 'サービス可用性';

  @override
  String get helpDiscAvailP =>
      'データは既定で端末内にあり、クラウド障害があっても本端末での記録・閲覧に影響しません。サービス停止に関する賠償は直近 12 か月の支払額を上限とします。';

  @override
  String get helpDiscUser => 'ユーザーの責任';

  @override
  String get helpDiscUserP =>
      '入力するデータの正確性はユーザーの責任です。違法なコンテンツの保存に本アプリを使用しないでください。';

  @override
  String get helpDiscScope => '免責の範囲';

  @override
  String get helpDiscScopeP =>
      '法律で許される最大限の範囲において、間接損害や逸失利益については責任を負いません。パスフレーズ紛失によるデータ消失はエンドツーエンド暗号化の特性であり、賠償対象外です。';

  @override
  String get helpDocBackupTitle => 'バックアップとエクスポート';

  @override
  String get helpDocBackupBody =>
      'すべてのデータは JSON／CSV としていつでも端末にエクスポートできます。クラウド上のデータはエンドツーウーエンド暗号化されておりサーバーは読めません。エクスポートされたファイルは暗号化されないため、安全な場所に保管してください。';

  @override
  String get helpDocSubTitle => 'サブスクリプションとクォータ';

  @override
  String get helpDocSubBody =>
      'すべてのデータは既定で端末内にあり、アプリはインストール直後に使えます。クラウド同期とバックアップはサブスクリプションで提供され、保存容量はプランごとに異なります。プランと使用量は「管理 → サブスクリプション」で確認できます。';

  @override
  String storageRowsCountN(Object n) {
    return '$n 件';
  }

  @override
  String get consentGateTitle => '妥匣へようこそ';

  @override
  String get consentGatePrivacy => 'プライバシーポリシーの要点';

  @override
  String get consentGateP1 =>
      '収集するのはメールアドレス（登録用）と利用メタデータのみ——データの内容は端末上で暗号化され、サーバーは読めません';

  @override
  String get consentGateP2 => '広告なし・追跡なし・第三者分析なし・データ売却なし';

  @override
  String get consentGateP3 => '本アプリには健康記録機能が含まれます（センシティブ情報、初回使用時に個別同意が必要です）';

  @override
  String get consentGateWarn => '重要なお知らせ';

  @override
  String get consentGateWarnBody =>
      'マスターパスフレーズと12語の復旧コードは端末にしか存在しません——紛失するとクラウドデータは復元できません（エンドツーエンド暗号化の設計特性）。復旧コードのバックアップをお願いします。';

  @override
  String get consentGatePrivacyLink => 'プライバシーポリシー全文';

  @override
  String get consentGateTermsLink => '利用規約';

  @override
  String get consentGateAgree => '同意して続行';

  @override
  String get consentGateDisagree => '同意しない';

  @override
  String get consentGateDisagreeTitle => '同意が必要です';

  @override
  String get consentGateDisagreeBody =>
      '妥匣を使用するには、プライバシーポリシーと利用規約をご理解のうえ同意いただく必要があります。ヘルプセンターでいつでも確認できます。';

  @override
  String get consentGateDisagreeRetry => 'もう一度確認';

  @override
  String get consentGateExit => 'アプリを終了';

  @override
  String get regConsentLabel =>
      '利用規約とプライバシーポリシーを読み、同意しました。エンドツーエンド暗号化によりパスフレーズを紛失するとクラウドデータが復元できないことを理解しています';

  @override
  String get healthConsentBarHint =>
      '健康データはセンシティブ情報であり、エンドツーエンド暗号化で端末と暗号化クラウドにのみ保存されます。健康記録はいつでも全件削除できます。';

  @override
  String get healthConsentBarExpand => '全文を見る';

  @override
  String get regConsentRequired => '同意チェックボックスにチェックしてから続行してください';

  @override
  String get fbEmailIntro =>
      '問題やご提案はメールでお知らせください。メールは当社サーバーに依存しないため、サーバー障害中でも届きます。';

  @override
  String get fbOpenMail => 'メールアプリを開く';

  @override
  String get fbCopyAddress => 'メールアドレスをコピー';

  @override
  String get fbCopied => 'コピーしました。メールアプリに貼り付けてください';

  @override
  String get fbEmailNote =>
      'メールの内容は当社サーバーを経由しません。スクリーンショットが必要な場合はメールに直接添付してください。';

  @override
  String get fbMailSubject => 'Abscondix フィードバック';

  @override
  String get diagLogTile => '診断ログのエクスポート';

  @override
  String get diagLogIntro =>
      '診断ログには技術情報（エラー、スタックトレース、モジュール名、タイムスタンプ）のみが含まれ、あなたのデータは含まれません。ローカルに30日間保存されます。エクスポートしたファイルをフィードバックメールに添付すると、問題の特定に役立ちます。';

  @override
  String get diagLogConfirm => 'エクスポート';

  @override
  String get diagLogEmpty => 'エクスポートできるログはまだありません';

  @override
  String diagLogDone(String where) {
    return '診断ログをエクスポートしました：$where';
  }

  @override
  String get diagLogWhereShared => '共有シート（iOS の「ファイルに保存」で選んだ場所）';

  @override
  String get diagLogWhereDownload => 'ブラウザダウンロード（デフォルトのダウンロードフォルダ）';

  @override
  String diagLogFailed(String error) {
    return 'エクスポートに失敗しました：$error';
  }

  @override
  String fbMailBody(String version, String platform, String language) {
    return '問題やご提案をご記入ください：\n\n\n——\nアプリバージョン：$version\nプラットフォーム：$platform\n言語：$language';
  }

  @override
  String entValidityLabel(String value) {
    return '有効期限：$value';
  }

  @override
  String get entValidityPermanent => '無期限';

  @override
  String entValidityUntil(String date) {
    return '$date まで';
  }
}
