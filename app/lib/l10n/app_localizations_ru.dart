// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Abscondix';

  @override
  String get navLedger => 'Записи';

  @override
  String get navItems => 'Вещи';

  @override
  String get vltEmpty => 'Сохранённых учётных данных пока нет';

  @override
  String get vltSharedBadge => 'Семейный доступ';

  @override
  String get vltSharedReadonly =>
      'Записи из семейного доступа доступны только для чтения, их можно копировать; изменения вносит владелец (управление — в «Семейном доступе»)';

  @override
  String sharedBadgeN(Object n, Object name) {
    return '$name и ещё $n';
  }

  @override
  String get sharedBadgeOwner => 'от ';

  @override
  String get loadingCategories => 'Загрузка категорий…';

  @override
  String get shareTreeMemberHint =>
      'Пометка «Доступно от владельца» = область, открытая владельцем группы (действует на всю группу); ниже вы можете отметить собственный контент для общего доступа';

  @override
  String get shareTreeReadOnlyHint =>
      'Участник с правом чтения: может просматривать области доступа, но не менять их';

  @override
  String shareScopeBulkOnTitle(Object name) {
    return 'Открыть доступ «$name»';
  }

  @override
  String get shareScopeBulkOnConfirm =>
      'Всё существующее и будущее содержимое этой области станет доступно группе и её участникам. Открыть доступ?';

  @override
  String shareScopeBulkOffTitle(Object name) {
    return 'Закрыть доступ «$name»';
  }

  @override
  String get shareScopeBulkOffConfirm =>
      'Всё содержимое этой области будет удалено из группы, семья больше его не увидит. Закрыть доступ?';

  @override
  String get vltAdd => 'Добавить';

  @override
  String get vltEdit => 'Изменить учётные данные';

  @override
  String get vltSite => 'Сайт (например: интернет-магазин)';

  @override
  String get vltUsername => 'Имя пользователя / логин';

  @override
  String get vltPassword => 'Пароль';

  @override
  String get vltTypePassword => 'Пароль';

  @override
  String get vltTypeIdCard => 'Документ';

  @override
  String get vltTypeTotp => 'Двухфакторная аутентификация';

  @override
  String get vltTypeBankCard => 'Банковская карта';

  @override
  String get vltTypeSshKey => 'SSH-ключ';

  @override
  String get vltSiteIdCard => 'Название документа (например: паспорт)';

  @override
  String get vltSiteTotp => 'Сервис';

  @override
  String get vltSiteBankCard => 'Банк';

  @override
  String get vltSiteSshKey => 'Назначение / хост';

  @override
  String get vltUserHolder => 'Имя / держатель карты';

  @override
  String get vltUserSsh => 'Имя пользователя';

  @override
  String get vltFieldNumber => 'Номер документа';

  @override
  String get vltFieldTotpSecret => 'Секрет TOTP (Base32)';

  @override
  String get vltFieldCardNo => 'Номер карты';

  @override
  String get vltFieldPrivateKey => 'Приватный ключ';

  @override
  String get vltValidUntil => 'Действует до';

  @override
  String get vltIssuer => 'Кем выдан';

  @override
  String get vltCardType => 'Тип карты (дебетовая/кредитная)';

  @override
  String get vltUrl => 'Адрес (необязательно)';

  @override
  String get vltNote => 'Заметка (необязательно)';

  @override
  String get vltGenerate => 'Сгенерировать';

  @override
  String get vltCheckOne => 'Проверить на утечки';

  @override
  String get vltCheckAll => 'Проверить всё';

  @override
  String get vltCheckNone => 'Нет записей с паролями для проверки';

  @override
  String get vltSafe => 'Не найдено в известных утечках';

  @override
  String get vltCopy => 'Скопировать пароль';

  @override
  String get vltSaved => 'Сохранено';

  @override
  String get vltUpdated => 'Обновлено';

  @override
  String get vltLockedHint => 'Сейф заблокирован — введите мастер-пароль';

  @override
  String get vltPlainWarning =>
      'Сквозное шифрование выключено: пароли хранятся на устройстве в открытом виде. Включите E2EE в разделе «Управление».';

  @override
  String vltPwnedCount(Object n) {
    return '$n паролей найдено в утечках!';
  }

  @override
  String vltPwned(Object n) {
    return 'Утечка (встречается $n раз)';
  }

  @override
  String vltCopied(Object s) {
    return 'Скопировано — буфер очистится через $s с';
  }

  @override
  String get vltTotpWaitSecret =>
      'Введите корректный секрет для показа живого кода';

  @override
  String get vltTotpCopied => 'Скопировано';

  @override
  String get vltHealthEntry => 'Проверка состояния сейфа';

  @override
  String vltHealthProgress(Object n, Object m) {
    return 'Проверка $n/$m …';
  }

  @override
  String vltCheckNetFail(Object n) {
    return 'Проверок не выполнено: $n (сеть)';
  }

  @override
  String get schEmpty => 'Расписаний и задач пока нет';

  @override
  String get schAdd => 'Добавить';

  @override
  String get schEdit => 'Изменить запись';

  @override
  String get schTitle => 'Заголовок';

  @override
  String get schTitleRequired => 'Заголовок не может быть пустым';

  @override
  String get schNote => 'Заметка (необязательно)';

  @override
  String get schKind => 'Тип';

  @override
  String get schKindTodo => 'Задача';

  @override
  String get schKindEvent => 'Событие';

  @override
  String get schKindAnniversary => 'Годовщина';

  @override
  String get schRepeat => 'Повтор';

  @override
  String get schRepeatLabel => 'Повторяется';

  @override
  String get schRepNone => 'Без повтора';

  @override
  String get schRepDaily => 'Ежедневно';

  @override
  String get schRepWeekly => 'Еженедельно';

  @override
  String get schRepMonthly => 'Ежемесячно';

  @override
  String get schRepYearly => 'Ежегодно';

  @override
  String get schRemind => 'Напомнить (в приложении)';

  @override
  String get schRemindOff => 'Выключено';

  @override
  String schRemindAt(Object m) {
    return 'за $m мин';
  }

  @override
  String get schOverdue => 'Просрочено';

  @override
  String get schToday => 'Сегодня';

  @override
  String get schUpcoming => 'Предстоящие';

  @override
  String get schDone => 'Выполнено';

  @override
  String get schAllDay => 'Весь день';

  @override
  String schDatePick(Object d) {
    return 'Дата $d';
  }

  @override
  String schCountdown(Object d, Object h, Object m) {
    return 'через $dд $hч $mм';
  }

  @override
  String schCountdownHm(Object h, Object m) {
    return 'через $hч $mм';
  }

  @override
  String schCountdownM(Object m) {
    return 'через $mм';
  }

  @override
  String schRemindTooClose(Object m) {
    return 'Время напоминания уже прошло или слишком близко (за $m мин) — напоминание не установлено';
  }

  @override
  String get schNotifyFail =>
      'Не удалось запланировать напоминание (проверьте разрешения на уведомления/будильник)';

  @override
  String monthShort(Object m) {
    return '$m';
  }

  @override
  String schStartsAt(Object time) {
    return 'начало в $time';
  }

  @override
  String schStartsAtDay(Object date) {
    return '$date (весь день)';
  }

  @override
  String get navSchedule => 'Расписание';

  @override
  String get navVault => 'Сейф';

  @override
  String get privacyFirstAsk =>
      'Пройти минутную проверку приватности? (Управление → Защита данных)';

  @override
  String get privacyFirstAskGo => 'Пройти';

  @override
  String get privacyFirstAskLater => 'Позже';

  @override
  String get navManage => 'Управление';

  @override
  String get navHealth => 'Здоровье';

  @override
  String get navDashboard => 'Обзор';

  @override
  String get navToday => 'Сегодня';

  @override
  String get cmdPaletteHint => 'Поиск по записям… (Ctrl+K)';

  @override
  String get cmdActionsHeader => 'Команды';

  @override
  String get cmdRecordsHeader => 'Записи';

  @override
  String get cmdNoResult => 'Ничего не найдено';

  @override
  String get cmdGoPrivacy => 'Данные и безопасность';

  @override
  String get cmdGoSovereignty =>
      'Суверенитет данных (экспорт/передача/корзина)';

  @override
  String get cmdGoCategory => 'Центр категорий';

  @override
  String get paletteJumpGroup => 'Перейти';

  @override
  String get paletteDomainSub => 'домен';

  @override
  String get paletteSettingsSub => 'настройки';

  @override
  String get insightEnable => 'Карточки аналитики';

  @override
  String get insightEnableDesc =>
      'Локальный движок правил (данные не покидают устройство); по умолчанию выключен — при включении попадания показываются на панели обзора';

  @override
  String get insightParamDeficit => 'Месяцев дефицита подряд';

  @override
  String get insightParamShare => 'Доля одной категории, %';

  @override
  String get insightParamPile => 'Накоплено просроченных записей';

  @override
  String get insightParamMeds => 'Дней до конца приёма лекарств';

  @override
  String get insightSaved => 'Параметры сохранены и применены';

  @override
  String get insightParamsTitle => 'Параметры аналитики';

  @override
  String insRuleDeficit(Object n, Object cur) {
    return '«$cur» в дефиците $n месяцев подряд — проверьте структуру расходов';
  }

  @override
  String insRuleShare(Object cat, Object share) {
    return '«$cat» занял $share% расходов этого месяца — высокая концентрация';
  }

  @override
  String insRuleWarranty(Object n) {
    return 'У $n вещей скоро истекает гарантия — спланируйте заранее';
  }

  @override
  String insRuleBorrow(Object n) {
    return '$n одолженных вещей достигли/просрочили срок возврата';
  }

  @override
  String insRulePile(Object n) {
    return 'Просроченных записей: $n — стоит разобрать или перенести';
  }

  @override
  String insRuleMeds(Object n, Object days) {
    return '$n планов приёма лекарств закончатся в течение $days дн.';
  }

  @override
  String get accountsSectionTitle => 'Счета учёта';

  @override
  String get sectionBooks => 'Книги';

  @override
  String get newBook => 'Новая книга';

  @override
  String get newBookHint => 'например: командировка, поездка';

  @override
  String get sectionCategories => 'Категории';

  @override
  String get kindExpense => 'Расход';

  @override
  String get kindIncome => 'Доход';

  @override
  String categoryWithKind(Object name, Object kind) {
    return '$name ($kind)';
  }

  @override
  String addSubOf(Object name) {
    return 'Добавить подкатегорию к «$name»';
  }

  @override
  String newSubUnder(Object name) {
    return 'Новая подкатегория в «$name»';
  }

  @override
  String get newTopCategory => 'Новая категория верхнего уровня';

  @override
  String get categoryNameHint => 'Название категории';

  @override
  String get nameHint => 'Название';

  @override
  String get renameCategory => 'Переименовать категорию';

  @override
  String get rename => 'Переименовать';

  @override
  String get bookDeleteEntry => 'Удалить книгу';

  @override
  String get bookDeleteConfirm =>
      'Удалить книгу? Транзакции останутся (видны в «Все»); книгу можно вернуть из корзины.';

  @override
  String get disableKeepHistory => 'Отключить (история сохраняется)';

  @override
  String get cancel => 'Отмена';

  @override
  String get confirm => 'ОК';

  @override
  String get done => 'Готово';

  @override
  String get next => 'Далее';

  @override
  String get retry => 'Повторить';

  @override
  String get exportTitle => 'Экспорт данных';

  @override
  String get exportEntry => 'Экспорт данных';

  @override
  String get exportEntrySub =>
      'Полная копия JSON / CSV записей, полностью офлайн';

  @override
  String get exportAuditEntry => 'Аудит экспорта';

  @override
  String get exportAuditEntrySub =>
      'След выгрузок с устройства: можно смотреть и очищать';

  @override
  String get exportStepRange => '① Что выгружать';

  @override
  String get exportDomainLedger => 'Записи';

  @override
  String get exportDomainLedgerSub =>
      'Книги, категории, счета, все транзакции (включая переводы/корректировки)';

  @override
  String get exportDomainItems => 'Вещи';

  @override
  String get exportDomainItemsSub => 'Вещи, события, категории вещей';

  @override
  String get exportDomainAccounts => 'Счета';

  @override
  String get exportDomainSchedule => 'Расписания';

  @override
  String get exportDomainHealth => 'Здоровье';

  @override
  String get exportDomainVault => 'Сейф';

  @override
  String get exportDomainVaultSub =>
      'Данные чувствительны: в экспорте они будут открытым текстом — храните файл надёжно';

  @override
  String get exportDomainChecklists => 'Списки дел';

  @override
  String get exportDomainPlaceFavs => 'Избранные места';

  @override
  String get exportDomainNotes => 'Быстрые заметки';

  @override
  String get exportDomainAlbum => 'Альбом';

  @override
  String get exportPackModeTitle => 'Содержимое пакета';

  @override
  String get exportPackModeFull => 'Полный пакет (рекомендуется)';

  @override
  String get exportPackModeFullSub =>
      'Данные + файлы фото/вложений, внутри zip — отчёт, читаемый офлайн';

  @override
  String get exportPackModeDataOnly => 'Только данные';

  @override
  String get exportPackModeDataOnlySub =>
      'Только строки данных, без фото и вложений (меньше вес)';

  @override
  String get exportVaultConfirmTitle => 'Экспортировать сейф?';

  @override
  String get exportVaultConfirmBody =>
      'Учётные данные сейфа попадут в экспорт открытым текстом — любой, у кого есть файл, их прочитает. Включить?';

  @override
  String get exportXlsxDomainNote =>
      'Excel поддерживает только домены «Записи» и «Вещи»; остальные будут пропущены';

  @override
  String get exportXlsxNoDomain =>
      'Excel — только «Записи» и «Вещи»; отметьте хотя бы один';

  @override
  String get exportTimeRange => 'Период времени';

  @override
  String get exportAllTime => 'За всё время';

  @override
  String get exportCustomRange => 'Свой диапазон';

  @override
  String get exportRangeLedgerOnly =>
      'Фильтр времени действует только на транзакции';

  @override
  String get exportRangeRequired =>
      'Для своего диапазона выберите даты начала и конца';

  @override
  String get exportFrom => 'Дата начала';

  @override
  String get exportTo => 'Дата окончания';

  @override
  String get exportStepFormat => '② Формат';

  @override
  String get exportFormatJson => 'Пакет данных (полная копия zip)';

  @override
  String get exportFormatJsonSub =>
      'Данные + фото/вложения и читаемый отчёт; полностью восстанавливается на странице импорта';

  @override
  String get exportFormatCsv => 'CSV (переносной формат)';

  @override
  String get exportFormatCsvSub =>
      'Строки доходов/расходов; читаются обратно импортером счетов';

  @override
  String get exportCsvLedgerOnly =>
      'CSV выгружает только домен «Записи» (переводы/корректировки — как строки вне учёта)';

  @override
  String get exportFormatXlsx => 'Excel полный (.xlsx)';

  @override
  String get exportFormatXlsxSub =>
      'Один файл, несколько листов: записи/книги/категории/счета/вещи — читается и импортируется обратно';

  @override
  String get exportXlsxRangeNote =>
      'Диапазон времени действует только для листа учёта; остальные листы всегда выгружаются целиком.';

  @override
  String exportRangePrecisionNote(Object tz) {
    return 'Точность до секунды, трактуется в вашем часовом поясе ($tz)';
  }

  @override
  String get exportDeleteOne => 'Удалить эту запись';

  @override
  String get backupFileLabel => 'Файл копии Abscondix (json/xlsx)';

  @override
  String get importBackupTab => 'Импорт копии Abscondix';

  @override
  String get importExternalTab => 'Импорт внешних счетов';

  @override
  String get importZipTitle => 'Пакет данных Abscondix (zip)';

  @override
  String get importZipModeFull => 'Полный пакет';

  @override
  String get importZipModeDataOnly => 'Только данные';

  @override
  String importZipDomainsN(int n) {
    return 'доменов: $n';
  }

  @override
  String importZipFilesN(int n) {
    return 'вложений: $n';
  }

  @override
  String get importZipAllNote =>
      'Восстановит все домены пакета (семантика слияния: только вставка или обновление, существующие данные не удаляются).';

  @override
  String get pickBackupFile => 'Выберите файл копии (.zip / .json / .xlsx)';

  @override
  String get pickBackupHint =>
      'Пакет (zip) / JSON / Excel из «Управление → Экспорт данных». Сначала выберите файл, затем отметьте, что восстановить.';

  @override
  String get importPickDomains => 'Отметьте, что импортировать';

  @override
  String get domainLedgerSubJ =>
      'Книги, категории, все транзакции (включая переводы/корректировки)';

  @override
  String get domainLedgerSubX =>
      'Книги, категории + лист учёта (транзакции через предпросмотр)';

  @override
  String get importApply => 'Начать восстановление';

  @override
  String get importBackupNote =>
      'Семантика слияния: при совпадении имён побеждает более новый; ничего существующего не удаляется.';

  @override
  String get externalOnlyLedger =>
      'Внешние источники пока поддерживают только счета учёта (для вещей и счетов используйте резервную копию Abscondix)';

  @override
  String get xlsxLedgerSheetBad =>
      'Лист учёта не распознан (неполная шапка таблицы)';

  @override
  String xlsxMergedSummary(Object merged, Object skipped) {
    return 'Вещи/счета/книги/категории объединены: записано $merged, оставлено без изменений $skipped';
  }

  @override
  String get fbTitle => 'Сообщение об ошибке / предложение';

  @override
  String get helpDocs => 'Руководство пользователя';

  @override
  String get apkDlTitle => 'Загрузка установщика (APK)';

  @override
  String get apkDlQrHint =>
      'Отсканируйте с другого устройства, чтобы скачать напрямую';

  @override
  String get helpCheckUpdate => 'Обновление / загрузка установщика';

  @override
  String get helpFeedback => 'Сообщение об ошибке / предложение';

  @override
  String get helpAbout => 'О приложении';

  @override
  String get helpPrivacy => 'Политика конфиденциальности';

  @override
  String get termsTitle => 'Условия использования';

  @override
  String get termsSec1Title => '1. Характер сервиса';

  @override
  String get termsSec1Body =>
      'Abscondix — инструмент личного и семейного учёта: финансы, имущество, здоровье и другое. Данные по умолчанию хранятся на вашем устройстве; при включении синхронизации они загружаются на подключённый вами сервер в сквозном шифрованном виде, который сервер расшифровать не может.';

  @override
  String get termsSec2Title => '2. Аккаунт и безопасность';

  @override
  String get termsSec2Body =>
      'Аккаунты регистрируются по электронной почте. Мастер-пароль — единственный ключ к вашим данным: он не покидает устройство, и мы не можем его восстановить. Если вы потеряете его без работающего кода восстановления, зашифрованные данные будет невозможно вернуть — это следствие сквозного шифрования. Храните мастер-пароль и коды восстановления надёжно.';

  @override
  String get termsSec3Title => '3. Ваше поведение';

  @override
  String get termsSec3Body =>
      'Вы обязуетесь использовать сервис правомерно и не хранить либо распространять незаконную информацию. Ответственность за хранимый контент и его правомерность несёте вы; приложение — инструмент ведения записей.';

  @override
  String get termsSec4Title => '4. Интеллектуальная собственность';

  @override
  String get termsSec4Body =>
      'ПО и связанные права принадлежат разработчику. Открытые части следуют своим лицензиям. Контент, который вы храните, принадлежит вам; мы не заявляем на него прав.';

  @override
  String get termsSec5Title => '5. Данные и резервные копии';

  @override
  String get termsSec5Body =>
      'Ваши данные принадлежат вам и могут быть экспортированы из приложения в любой момент. Рекомендуем регулярные резервные копии. В пределах, допускаемых законом, мы не отвечаем за потерю данных из-за утери устройства, сбоев системы или утраты пароля.';

  @override
  String get termsSec6Title => '6. Отказ от ответственности';

  @override
  String get termsSec6Body =>
      'Сервис предоставляется «как есть». Записи и напоминания в разделе здоровья служат только для организации информации и не являются медицинской консультацией или диагнозом — по вопросам здоровья консультируйтесь с врачами. В максимальных пределах, допускаемых законом, мы не отвечаем за косвенные убытки.';

  @override
  String get termsSec7Title => '7. Изменения и прекращение сервиса';

  @override
  String get termsSec7Body =>
      'Сервис может меняться или завершаться по мере развития. При прекращении хостинг-сервиса мы предупредим заранее и предоставим путь экспорта; вы также можете в любой момент перейти на собственный сервер.';

  @override
  String get termsSec8Title => '8. Применимое право и контакты';

  @override
  String get termsSec8Body =>
      'Условия подчиняются применимому праву. Вопросы по условиям или сервису направляйте на support@abscondix.com.';

  @override
  String get helpLicenses => 'Лицензии открытого кода';

  @override
  String get helpChecking => 'Проверка обновлений…';

  @override
  String get iosUpdateHint =>
      'Обновление внутри приложения на iOS пока недоступно. На этапе разработки переустанавливайте новую версию с Mac; после публикации в App Store обновления будут приходить через магазин.';

  @override
  String get iosUpdateGoStore => 'Открыть в App Store';

  @override
  String get updStart => 'Начать загрузку';

  @override
  String get updBrowserDownload => 'Скачать в браузере';

  @override
  String get updLater => 'Напомнить позже';

  @override
  String get updCancelDl => 'Отменить загрузку';

  @override
  String get updDownloading => 'Загрузка';

  @override
  String get updVerifying => 'Проверка… (SHA256)';

  @override
  String get updReady =>
      'Загрузка завершена, проверка пройдена — можно устанавливать';

  @override
  String get updInstall => 'Установить';

  @override
  String get updNeedGrant =>
      'Сначала разрешите установку из этого приложения (в настройках системы, однократно), затем вернитесь и нажмите «Установить»';

  @override
  String get updGoSettings => 'Открыть настройки';

  @override
  String get updVerifyFail =>
      'Контрольная сумма пакета не совпала (SHA256); файл удалён, попробуйте позже';

  @override
  String get updNoSha =>
      'Сервер не предоставил контрольную сумму пакета (SHA256) — установка отклонена';

  @override
  String updDownloadFail(Object reason) {
    return 'Ошибка загрузки: $reason';
  }

  @override
  String get updWebHint =>
      'Открыта загрузка в браузере — после завершения установите вручную';

  @override
  String helpUpdateAvailable(Object version) {
    return 'Доступна новая версия $version';
  }

  @override
  String helpUpdateUpToDate(Object version) {
    return 'У вас последняя версия ($version)';
  }

  @override
  String get helpUpdateNotes => 'Что нового';

  @override
  String get helpUpdateNoInfo =>
      'Не удалось получить сведения об обновлении — попробуйте позже';

  @override
  String get helpUpdateNoServer =>
      'Сервер не настроен — сначала выполните вход (Управление → Аккаунт)';

  @override
  String helpUpdateFetchFail(Object base) {
    return 'Не удалось получить сведения о версии с $base — попробуйте позже';
  }

  @override
  String helpCurrentVersion(Object version) {
    return 'Текущая версия: $version';
  }

  @override
  String helpLatestVersion(Object version) {
    return 'Последняя версия: $version (установщик)';
  }

  @override
  String helpApkVersion(Object version) {
    return 'Версия установщика: $version';
  }

  @override
  String get helpLocalNewer =>
      'Текущая версия новее установщика (локальная или тестовая сборка — загрузка не требуется)';

  @override
  String get aboutTitle => 'О приложении';

  @override
  String get aboutAppName => 'Abscondix';

  @override
  String get aboutVersion => 'Версия';

  @override
  String get aboutBuild => 'Сборка';

  @override
  String get aboutServer => 'Сервер';

  @override
  String get aboutE2ee => 'Сквозное шифрование';

  @override
  String get aboutE2eeOn => 'включено';

  @override
  String get aboutE2eeOff => 'выключено';

  @override
  String get helpDocIntroTitle => 'Быстрый старт';

  @override
  String get helpDocIntroBody =>
      'Работает сразу, по умолчанию данные хранятся только на устройстве. Вкладки внизу: Записи / Вещи / Здоровье / Расписание / Управление; кнопка «＋» справа внизу быстро создаёт запись, а её уголки добавляют вещь, показатель здоровья или событие.';

  @override
  String get helpDocLedgerTitle => 'Записи';

  @override
  String get helpDocLedgerBody =>
      'Несколько книг, двухуровневые категории, доходы/расходы/переводы/остатки на начало/корректировки; импорт CSV из Alipay/WeChat/Qianji/Suishouji/JD, распознавание чеков по фото. Суммы точны до копейки, история только дополняется и не переписывается.';

  @override
  String get helpDocItemsTitle => 'Вещи';

  @override
  String get helpDocItemsBody =>
      'Учёт реальных и цифровых вещей: дерево категорий, словарь мест, напоминания о гарантии и страховке, распознавание подписок; фотографии синхронизируются в сквозном шифровании.';

  @override
  String get helpDocHealthTitle => 'Медкарта';

  @override
  String get helpDocHealthBody =>
      'Приёмы, обследования, лекарства, показатели; фото документов и связь с повторными визитами. При первом использовании требуется согласие.';

  @override
  String get helpDocScheduleTitle => 'Расписание и напоминания';

  @override
  String get helpDocScheduleBody =>
      'Список (группы: просрочено/сегодня/предстоящие/готово), правила повтора, отметки выполнения и push-уведомления (звук по желанию).';

  @override
  String get helpDocVaultTitle => 'Сейф';

  @override
  String get helpDocVaultBody =>
      'Храните пароли, документы, коды TOTP, банковские карты, SSH-ключи; TOTP считается полностью на устройстве, секреты его не покидают.';

  @override
  String get helpDocAccountsTitle => 'Счета и валюты';

  @override
  String get helpDocAccountsBody =>
      'Управление несколькими счетами и валютами: переводы, срезы баланса, конвертация курсов; суммы хранятся в минимальных единицах валюты.';

  @override
  String get helpDocSyncTitle => 'Синхронизация и сквозное шифрование';

  @override
  String get helpDocSyncBody =>
      'По умолчанию работает офлайн. Со включённым E2EE всё, что уходит на сервер, остаётся шифрованным (сервер не видит открытый текст). Храните мастер-пароль и 12-словный код восстановления в безопасности; код поможет сбросить забытый пароль.';

  @override
  String get helpDocFamilyTitle => 'Семейный доступ и суверенитет данных';

  @override
  String get helpDocFamilyBody =>
      'Создайте семейную группу и открывайте доступ к книгам, вещам, расписаниям и фото целыми доменами, категориями или отдельными записями. Экспорт, импорт, корзина и аудит — в «Управление → Данные».';

  @override
  String get helpPrivIntroTitle => 'Общие принципы';

  @override
  String get helpPrivIntroBody =>
      'Abscondix придерживается минимизации данных и приоритета приватности: не собирать лишнего, обрабатывать на устройстве, когда возможно.';

  @override
  String get helpPrivCollectTitle => 'Что мы собираем';

  @override
  String get helpPrivCollectBody =>
      'Только при вашей явной регистрации и включённой синхронизации на официально обслуживаемый сервер загружаются зашифрованные E2EE данные; сервер не может их расшифровать. В приложении нет сторонней аналитики и рекламных SDK.';

  @override
  String get helpPrivLocalTitle => 'Локальные данные';

  @override
  String get helpPrivLocalBody =>
      'Данные хранятся в локальной базе; при включённом шифровании всей базы пишутся на диск в шифрованном виде. Экспорт или очистка доступны в любой момент в разделе «Данные».';

  @override
  String get helpPrivCloudTitle => 'Облако и аккаунт';

  @override
  String get helpPrivCloudBody =>
      'Токен аккаунта и мастер-пароль служат для идентификации и расшифровки; мастер-пароль не покидает устройство (ключи выводятся локально). Обратная связь из приложения (текст и снимки) отправляется администратору вашего сервера только по вашей инициативе, без сторонних почтовых сервисов. Письма обратной связи попадают в ящик поддержки только когда вы отправляете их сами — они не проходят через сервер синхронизации.';

  @override
  String get helpPrivThirdTitle => 'Третьи лица и доступ';

  @override
  String get helpPrivThirdBody =>
      'Мы никогда не продаём и не передаём ваши данные третьим лицам; семейный доступ виден только членам групп, к которым вы сами присоединились.';

  @override
  String get helpPrivOcrTitle => 'Отзыв о качестве распознавания';

  @override
  String get helpPrivOcrBody =>
      'Распознавание фото выполняется на устройстве; распознанный текст никогда не отправляется автоматически. Если вы сами отправите письмо обратной связи через «Неточно? Помогите нам улучшить», его содержимое (включая вложенные фото документов) будет прочитано только для улучшения алгоритма распознавания. Перед отправкой вы можете просмотреть или удалить вложения.';

  @override
  String get helpPrivRightsTitle => 'Ваши права';

  @override
  String get helpPrivRightsBody =>
      'Вы в любой момент можете экспортировать, изменить или удалить данные, а также удалить аккаунт (данные на сервере стираются тоже).';

  @override
  String get helpPrivContactTitle => 'Связаться с нами';

  @override
  String get helpPrivContactBody =>
      'По вопросам приватности пишите через раздел «Обратная связь».';

  @override
  String get exportRun => 'Экспортировать';

  @override
  String get exportReadyHint =>
      'Нажмите «Экспортировать», чтобы создать локальный файл';

  @override
  String get exportDone => 'Экспорт завершён';

  @override
  String get exportFileName => 'Имя файла';

  @override
  String get exportFileSize => 'Размер';

  @override
  String get exportRowCount => 'Строк';

  @override
  String get exportSavedTo => 'Сохранено в';

  @override
  String get exportJsonNote =>
      'Пакет данных — полная копия: все поля и записи с мягким удалением; можно распаковать и посмотреть или восстановить в любой момент на странице импорта.';

  @override
  String get exportCsvNote =>
      'CSV — переносимый формат: обратно читаются только строки доходов/расходов; переводы и корректировки — только для сверки. Полная копия — JSON.';

  @override
  String get exportAuditNote =>
      'Этот экспорт записан в локальный журнал аудита (Управление → Аудит экспорта).';

  @override
  String get exportAuditTitle => 'Аудит экспорта';

  @override
  String get exportAuditEmpty => 'Записей о выгрузке данных пока нет';

  @override
  String get exportClearAudit => 'Очистить все записи';

  @override
  String get exportClearConfirm => 'Удалить все записи аудита экспорта?';

  @override
  String get e2eeOn => 'включено';

  @override
  String get e2eeEnableBtn => 'Задать мастер-пароль и включить';

  @override
  String get e2eeChangePassBtn => 'Сменить пароль';

  @override
  String get accRecoveryEntry => 'Код восстановления';

  @override
  String get accNewDeviceLogin => 'Вход на новом устройстве';

  @override
  String get accRecoveryStatus => 'Код восстановления';

  @override
  String get accRecoveryOn => 'создан';

  @override
  String get accRecoveryOnHint =>
      'Создан, посмотреть нельзя; нажмите для перегенерации';

  @override
  String get accRecoveryCannotView =>
      'Код восстановления показывается один раз при создании. Сервер хранит только шифрованный конверт, поэтому ни одно устройство — включая создавший код — не покажет слова повторно.';

  @override
  String get accRecoveryOff => 'не создан';

  @override
  String get accRecoveryOffHint =>
      'Кода пока нет. При потере мастер-пароля данные будет не восстановить — лучше создать сейчас.';

  @override
  String get accRecoveryGenerate => 'Создать код восстановления';

  @override
  String get accRecoveryRegenerate => 'Пересоздать код восстановления';

  @override
  String get accRecoveryRegenConfirm =>
      'После пересоздания старый код немедленно теряет силу. Продолжить?';

  @override
  String get accRecoveryTitle => 'Код восстановления (запишите)';

  @override
  String get accRecoveryHint =>
      'Код показывается один раз — запишите и храните надёжно; он выручит при утере мастер-пароля.';

  @override
  String get accRecoveryCopy => 'Скопировать';

  @override
  String get accRecoveryCopied => 'Скопировано';

  @override
  String get accRecoveryDone => 'Я записал';

  @override
  String get accRecoveryVerify => 'Проверить запись';

  @override
  String get accRecoveryVerifyTitle => 'Проверка кода восстановления';

  @override
  String get accRecoveryVerifyHint =>
      'Введите 12 слов по порядку; необязательно — просто чтобы убедиться, что записано верно.';

  @override
  String get accRecoveryVerifyOk => 'Код восстановления подтверждён';

  @override
  String get accRecoveryVerifyFail =>
      'Код не совпал — проверьте и попробуйте снова';

  @override
  String get accRecoveryUse => 'Восстановление по коду';

  @override
  String get accRecoveryUseHint =>
      'Введите 12 слов и задайте новый мастер-пароль.';

  @override
  String get accRecoveryCodeLabel => 'Код восстановления (12 слов)';

  @override
  String get accRecoveryNewPass => 'Новый мастер-пароль (минимум 8 символов)';

  @override
  String get accRecoveryNewPassConfirm => 'Подтвердите новый мастер-пароль';

  @override
  String get accRecoveryPassMismatch => 'Введённые пароли не совпадают';

  @override
  String get accRecoveryRestored => 'Восстановлено — задан новый мастер-пароль';

  @override
  String get accRecoveryNeedPass =>
      'Введите текущий мастер-пароль для создания кода восстановления';

  @override
  String get accRecoveryUploadWarn =>
      'Код не выгрузился на сервер — повторите на странице аккаунта';

  @override
  String get e2eePassLabel => 'Мастер-пароль (минимум 8 символов)';

  @override
  String get e2eeNewPassLabel => 'Новый пароль (минимум 8 символов)';

  @override
  String get e2eeOldPassLabel => 'Текущий пароль';

  @override
  String get e2eePassConfirmLabel => 'Повторите для подтверждения';

  @override
  String get e2eeEnableDesc =>
      'После включения сервер хранит только шифротекст и метаданные синхронизации (время/признаки удаления) и не видит содержимого. При включении создаётся 12-словный код восстановления — запишите его. Забытый пароль можно сбросить кодом восстановления.';

  @override
  String get e2eePassChanged =>
      'Пароль изменён (данные не перешифрованы; конверта переупакована)';

  @override
  String get syncE2eeKeyMissing =>
      'Ключ шифрования недоступен — сначала восстановите его';

  @override
  String get syncPlaintextDisabled =>
      'Синхронизация открытым текстом отключена: сначала включите E2EE ниже, затем синхронизируйте (данные будут зашифрованы сквозным образом)';

  @override
  String get bkNeedKeyTitle => 'Восстановление шифрования';

  @override
  String get bkNeedKeyBody =>
      'Для расшифровки облачной резервной копии нужен мастер-пароль (используется только на этом устройстве и не отправляется на сервер).';

  @override
  String get manageGroupLedger => 'Записи';

  @override
  String get dataImportTitle => 'Импорт';

  @override
  String get dataImportTile => 'Импорт данных';

  @override
  String get dataImportSub =>
      'База данных Abscondix (JSON/ZIP/XLSX) — восстановление и миграция';

  @override
  String get dataExportTitle => 'Экспорт';

  @override
  String get accQuotaManage => 'Тариф и квота';

  @override
  String get accStatusServer => 'Сервер';

  @override
  String get accStatusUser => 'Пользователь';

  @override
  String get accStatusSync => 'Синхронизация';

  @override
  String get accStatusE2ee => 'Шифрование';

  @override
  String get accE2eeMismatch =>
      'Часть зашифрованных данных не расшифровывается';

  @override
  String accE2eeMismatchHint(Object n) {
    return '$n строк на сервере не расшифровываются ключом этого устройства. Два варианта: ① устройство новое или мастер-пароль менялся на другом устройстве — нажмите ниже «Разблокировать мастер-паролем»; ② это старые строки, зашифрованные прежним мастер-паролем — ни один пароль их не откроет (остальные данные не затронуты); нажмите «Игнорировать старые строки».';
  }

  @override
  String get accE2eeRecoverBtn => 'Разблокировать мастер-паролем';

  @override
  String get accE2eeRecoverTitle => 'Введите мастер-пароль';

  @override
  String get accE2eeRecoverHint =>
      'Введите мастер-пароль этого аккаунта (задан при первом включении шифрования). Устройство пересоздаст ключ расшифровки; если локальный ключ не подходит, автоматически будет использован конверт ключа с сервера.';

  @override
  String get accE2eeRecoverDone => 'Разблокировано, идёт синхронизация…';

  @override
  String get accStatusTier => 'Тариф';

  @override
  String get accStatusUsage => 'Всего занято';

  @override
  String get accStatusQuota => 'Квота';

  @override
  String get entQuotaUnlimited => 'Без лимита';

  @override
  String entQuotaGb(Object gb) {
    return '$gb ГБ';
  }

  @override
  String get e2eeEnabledToast => 'Сквозное шифрование включено';

  @override
  String get entSection => 'Тариф и квота';

  @override
  String get entTierFree => 'Бесплатный';

  @override
  String get entTierPro => 'Pro';

  @override
  String get entTierFounder => 'Основатель';

  @override
  String entQuotaLabel(Object gb) {
    return 'Ёмкость хранилища: $gb ГБ';
  }

  @override
  String get entRestore => 'Восстановить покупку';

  @override
  String get entReceiptLabel => 'Квитанция с сайта (билет base64)';

  @override
  String get entRestored => 'Восстановлено';

  @override
  String get entEditQuota => 'Настроить квоту';

  @override
  String get entEditQuotaHint =>
      'Задайте собственный предел ёмкости (целые ГБ; пусто = отмена). Зашифрованные записи, фото и копии считаются вместе.';

  @override
  String get entQuotaGbLabel => 'Квота (ГБ)';

  @override
  String get entQuotaReset => 'Сбросить к стандарту';

  @override
  String get entPrivacyPromise =>
      'Экспорт, шифрование и удаление бесплатны навсегда — основа приватности никогда не будет за платной стеной.';

  @override
  String get bkSection => 'Облачная копия (E2EE)';

  @override
  String get bkAuto => 'Автокопия (раз в день, проверка при запуске)';

  @override
  String get bkNever => 'Никогда не копировалось';

  @override
  String bkLast(Object time) {
    return 'Последняя копия: $time';
  }

  @override
  String get bkBackupNow => 'Скопировать сейчас';

  @override
  String get bkRestore => 'Восстановить из копии…';

  @override
  String get bkPrivacyNote =>
      'Копии выгружаются со сквозным шифрованием; сервер видит только шифротекст. Восстановление никогда не ограничивается квотой.';

  @override
  String bkDone(Object kb, Object pruned) {
    return 'Копия завершена: $kb КБ (удалено старых версий: $pruned)';
  }

  @override
  String get bkQuotaTitle => 'Хранилище заполнено';

  @override
  String bkQuotaBody(Object quota, Object used) {
    return 'Квота $quota ГБ, занято $used ГБ (записи/фото/копии суммируются). Повысьте тариф или измените личный лимит в разделе «Тариф и квота».';
  }

  @override
  String get bkQuotaGoEnt => 'К тарифу и квоте';

  @override
  String get bkNoVersions => 'На сервере ещё нет версий копии';

  @override
  String get bkPickVersion => 'Выберите версию для восстановления';

  @override
  String get bkRestoreConfirmTitle => 'Восстановить копию?';

  @override
  String get bkRestoreConfirmBody =>
      'Содержимое копии будет влито в локальную базу (без удаления; при совпадении имён побеждает более новый по времени изменения).';

  @override
  String bkRestored(Object n) {
    return 'Восстановлено: записей добавлено/обновлено $n';
  }

  @override
  String get pvSection => 'Защита приватности';

  @override
  String get pvBreachTitle => 'Проверка утечек почты (HIBP)';

  @override
  String get pvBreachDesc =>
      'Проверка идёт напрямую в haveibeenpwned.com (BYOK: ваш собственный API-ключ), сервер Abscondix в ней не участвует. Запуск только вручную, фоновой проверки нет.';

  @override
  String get pvKeyOn => 'API-ключ настроен (запросы идут напрямую в HIBP)';

  @override
  String get pvKeyOff => 'Нет API-ключа HIBP — проверка утечек недоступна';

  @override
  String get pvKeyLabel => 'API-ключ HIBP';

  @override
  String get pvKeySave => 'Сохранить';

  @override
  String get pvKeyClear => 'Очистить';

  @override
  String get pvKeyHint =>
      'Ключ можно получить на haveibeenpwned.com/API/Key (подписка от \$3.95/мес); хранится только в защищённом хранилище устройства, запросы уходят с устройства напрямую в HIBP.';

  @override
  String get pvNoKey =>
      'API-ключ HIBP не настроен — сначала введите свой ключ выше (инструкция в описании)';

  @override
  String get pvBreachMissingNoKey =>
      'Оценка не учитывает раздел утечек (нет ключа HIBP) — настройте ключ и проверьте, чтобы он учитывался.';

  @override
  String get pvNotChecked => 'Не проверено — нажмите строку';

  @override
  String pvBreachCount(Object n) {
    return 'Найдено в $n утечках данных';
  }

  @override
  String get pvAddEmailLabel => 'Добавить почту';

  @override
  String get pvAdd => 'Добавить';

  @override
  String get pvCheckAll => 'Проверить всю почту';

  @override
  String pvCheckFailed(Object msg) {
    return 'Ошибка проверки: $msg';
  }

  @override
  String get pvQuizTitle => 'Самооценка защиты';

  @override
  String get pvQAuthCount =>
      'Количество активных сторонних разрешений (приложения/сайты/устройства)';

  @override
  String get pvQDeviceLevel => 'Привычка проверять разрешения на устройстве';

  @override
  String get pvDevLevel0 => 'Никогда не проверяю';

  @override
  String get pvDevLevel1 => 'Иногда проверяю';

  @override
  String get pvDevLevel2 => 'Проверяю только при проблемах';

  @override
  String get pvDevLevel3 => 'Проверяю регулярно';

  @override
  String get pvQEmail2fa =>
      'На основной почте включена двухфакторная аутентификация';

  @override
  String get pvQPasswordManager => 'Использую менеджер паролей';

  @override
  String get pvQAutolock => 'На устройстве включена автоблокировка';

  @override
  String get pvQBackupHabit => 'Есть привычка регулярных копий';

  @override
  String get pvQPublicWifi =>
      'Осторожен с чувствительными операциями в публичном Wi-Fi';

  @override
  String get pvQBonus => 'Есть копия данных вне Abscondix (+5)';

  @override
  String get pvCompute => 'Рассчитать оценку приватности';

  @override
  String get pvGradeExcellent => 'Отлично';

  @override
  String get pvGradeGood => 'Хорошо';

  @override
  String get pvGradePass => 'Удовлетворительно';

  @override
  String get pvGradeRisk => 'Есть риск';

  @override
  String pvCompare(Object last, Object now) {
    return 'Было $last → стало $now';
  }

  @override
  String pvMissing(Object dims) {
    return 'Не измерялось: $dims (вес остальных нормализован)';
  }

  @override
  String get pvDimBreach => 'Утечки';

  @override
  String get pvDimAuth => 'Авторизации';

  @override
  String get pvDimDevice => 'Устройство';

  @override
  String get pvDimBehavior => 'Поведение';

  @override
  String get pvRBreaches => 'Почта найдена в базах утечек';

  @override
  String get pvRHighRisk => 'Есть утечки с высокорисковых платформ';

  @override
  String get pvRAuth => 'Слишком много активных авторизаций';

  @override
  String get pvRDevice => 'Недостаточная привычка проверять разрешения';

  @override
  String get pvShareHint =>
      'Сделайте снимок и поделитесь своей оценкой приватности';

  @override
  String get importBill => 'Импорт данных (счета/база Abscondix)';

  @override
  String get language => 'Язык';

  @override
  String get layoutLockedItem => 'Обязательный элемент';

  @override
  String get bellPreview => 'Прослушать';

  @override
  String get signOutTitle => 'Выход';

  @override
  String get signOutConfirm =>
      'При выходе сначала сверяется состояние синхронизации с сервером: если всё синхронизировано — локальные данные удаляются (копия на сервере остаётся); если нет — можно сначала заблокировать или выйти с потерей несинхронизированного.';

  @override
  String get signOutSyncChecking =>
      'Проверка состояния синхронизации с сервером…';

  @override
  String get signOutWipeConfirm =>
      'Данные синхронизированы. Выход удалит все локальные данные на этом устройстве (копия на сервере останется). Для повторного использования войдите и синхронизируйтесь. Выйти?';

  @override
  String get signOutUnsyncedBody =>
      'Часть данных не синхронизирована (сбой синхронизации или недогруженные фото). Выход сейчас навсегда их потеряет. Можно сначала заблокировать и выйти после завершения синхронизации.';

  @override
  String get signOutNoServerBody =>
      'Сервер синхронизации не настроен — у локальных данных нет облачной копии. Выход сейчас навсегда удалит всё. Можно сначала заблокировать, настроить синхронизацию и выйти позже.';

  @override
  String get signOutLockBtn => 'Заблокировать (сохранить данные)';

  @override
  String get signOutLockedToast =>
      'Заблокировано, данные сохранены; после успешной синхронизации можно выйти';

  @override
  String get signOutExitAnywayBtn =>
      'Всё равно выйти (потерять несинхронизированное)';

  @override
  String get signOutLoseConfirm =>
      'Несинхронизированные данные будут утрачены безвозвратно. Всё равно выйти?';

  @override
  String get gateRecoverWithCode =>
      'Разблокировать кодом восстановления (если пароль забыт)';

  @override
  String get accRecoveryVerifyFailRetryTitle => 'Проверка не пройдена';

  @override
  String get accRecoveryVerifyFailRetry =>
      'Код не совпал — возможно, ошибка при переписывании. Показать ещё раз для сверки?';

  @override
  String get accRecoveryVerifyReshow => 'Показать снова';

  @override
  String get screenshotAllowTitle => 'Разрешить снимки экрана';

  @override
  String get screenshotAllowSub =>
      'По умолчанию выключено: в Android скриншоты и запись блокируются, на iOS при записи показывается маска. При включении содержимое может быть снято (в сейфе защита всё равно принудительна, пока виден открытый текст).';

  @override
  String get accSwitchUseRecovery => 'Забыли пароль? Восстановите кодом';

  @override
  String get accSwitchNeedUrlToken =>
      'Для восстановления кодом сначала укажите адрес сервера и токен аккаунта';

  @override
  String get accSwitchRecovered =>
      'Восстановлено кодом, задан новый мастер-пароль';

  @override
  String get screenCaptureMask =>
      'Идёт запись экрана — содержимое скрыто; вернётся после остановки записи';

  @override
  String get wipeLocalTitle => 'Сброс к заводским настройкам';

  @override
  String get wipeLocalDone => 'Устройство возвращено к исходному состоянию';

  @override
  String get wipeInProgress => 'Идёт очистка локальных данных, подождите…';

  @override
  String wipeFailed(Object e) {
    return 'Сбой очистки: $e\nПопробуйте снова (частичных состояний не остаётся)';
  }

  @override
  String wipeLocalFailed(Object err) {
    return 'Сбой сброса: $err';
  }

  @override
  String get regPartialTitle => 'Аккаунт создан, шифрование не включено';

  @override
  String regPartialBody(Object err) {
    return 'Регистрация не завершена: $err\n\nАккаунт создан (токен сохранён), но E2EE не включено. Нажмите «Задать мастер-пароль и включить» в разделе аккаунта; до этого QR-миграция устройства недоступна.';
  }

  @override
  String get cfgQrNeedE2ee =>
      'Шифрование не включено, QR-миграция недоступна — сначала «Задать мастер-пароль и включить»';

  @override
  String get layoutUseDefault => 'Стандартная раскладка';

  @override
  String get catTabExamKinds => 'Виды обследований';

  @override
  String get catTabMetricKinds => 'Виды показателей';

  @override
  String get kindListAdd => 'Добавить вид';

  @override
  String get kindRemoveTitle => 'Удалить вид';

  @override
  String get kindDeleteAction => 'Удалить';

  @override
  String get kindRemoveConfirm =>
      'Удалённые виды исчезнут из выпадающих списков; история сохранит прежние значения. Удалить?';

  @override
  String get kindListHint =>
      'Словарь видов (синхронизируется): добавленные виды появляются в выпадающих списках форм.';

  @override
  String kindIdSubtitle(Object id) {
    return 'идентификатор $id (переименование не влияет на сохранённые записи)';
  }

  @override
  String get kindNewNameLabel => 'Новое название';

  @override
  String get catTabLocations => 'Места';

  @override
  String get locAddRoom => 'Новая комната';

  @override
  String get locAddSpot => 'Добавить место хранения';

  @override
  String locAddSpotOf(Object room) {
    return 'Добавить место хранения в «$room»';
  }

  @override
  String get locRemoveRoom => 'Удалить комнату';

  @override
  String locRemoveRoomConfirm(Object room) {
    return 'Удаление комнаты «$room» уберёт и все её места хранения (значения у сохранённых вещей не изменятся). Удалить?';
  }

  @override
  String get locRemoveSpot => 'Удалить место хранения';

  @override
  String locRemoveSpotConfirm(Object spot) {
    return 'Удалить место хранения «$spot»? (значения у сохранённых вещей не изменятся)';
  }

  @override
  String get locDictHint =>
      'Словарь мест (двухуровневые подсказки): только для форм; удаление не влияет на сохранённые вещи.';

  @override
  String get appLockedHint =>
      'Заблокировано — введите мастер-пароль для доступа ко всем данным';

  @override
  String get appUnlock => 'Разблокировать';

  @override
  String get newCategoryInline => 'Новая категория';

  @override
  String get themeTitle => 'Тема';

  @override
  String get themeAuto => 'Как в системе';

  @override
  String get themeClassic => 'Классическая тёмная';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeInk => 'Чернила';

  @override
  String get themeCeladon => 'Селадон';

  @override
  String get bellSwitchTitle => 'Звук напоминаний';

  @override
  String get bellSwitchSubtitle =>
      'Звонит в момент напоминания; нажатие уведомления или открытие приложения останавливает (звук системного будильника)';

  @override
  String get followSystem => 'Следовать системе';

  @override
  String get notTranslated => 'Ещё не переведено';

  @override
  String get sectionAccounts => 'Счета';

  @override
  String get accountNew => 'Новый счёт';

  @override
  String get accountEdit => 'Изменить счёт';

  @override
  String get accountName => 'Название счёта';

  @override
  String get kindSavings => 'Сбережения';

  @override
  String get kindCredit => 'Кредитная карта';

  @override
  String get kindVirtualWallet => 'Виртуальный кошелёк';

  @override
  String get accountCurrency => 'Валюта';

  @override
  String get accountInstitution => 'Организация (необязательно)';

  @override
  String get initialBalance =>
      'Начальный остаток (юань, может быть отрицательным)';

  @override
  String get targetBalance =>
      'Целевой остаток (разница будет записана корректировкой)';

  @override
  String get accBalanceInvalid =>
      'Неверный формат остатка (допустим минус, до двух знаков)';

  @override
  String get accountDeleteTitle => 'Удалить счёт';

  @override
  String accountDeleteConfirm(Object name) {
    return 'Удалить «$name»?\nТранзакции сохранятся (поле счёта очистится), запись начального остатка тоже будет удалена.';
  }

  @override
  String get toastAccountNameRequired => 'Укажите название счёта';

  @override
  String get setInitialBalance => 'Начальный остаток';

  @override
  String get accountPicker => 'Счёт';

  @override
  String get uncategorizedFunds => 'Без категории';

  @override
  String get transferTab => 'Перевод';

  @override
  String transferFromAmount(Object symbol) {
    return 'Сумма списания ($symbol) *';
  }

  @override
  String get initialBalanceRow => 'Начальный остаток';

  @override
  String get balanceAdjustRow => 'Корректировка баланса';

  @override
  String balanceInline(Object amount) {
    return 'Остаток $amount';
  }

  @override
  String transferToLine(Object name) {
    return 'Перевод на $name';
  }

  @override
  String get rateInvalid => 'Неверный курс (должен быть положительным)';

  @override
  String transferRateLabel(Object from, Object to) {
    return 'Курс (1 $from = $to)';
  }

  @override
  String get transferRateHint =>
      'При наличии курса дня подставляется автоматически; можно править';

  @override
  String transferReceiveEstimate(Object symbol, Object amount) {
    return 'Поступит ≈ $symbol$amount';
  }

  @override
  String get transferFrom => 'Списать со счёта';

  @override
  String get transferTo => 'Зачислить на счёт';

  @override
  String get transferSameAccount =>
      'Счета списания и зачисления не могут совпадать';

  @override
  String transferDone(Object filename) {
    return 'Шифрованный пакет создан: $filename';
  }

  @override
  String get emptyMonth =>
      'В этом месяце записей нет — нажмите «+», чтобы добавить';

  @override
  String get amountInvalid =>
      'Неверная сумма (максимум два знака после запятой)';

  @override
  String get pickCategoryFirst => 'Выберите категорию';

  @override
  String get amountLabel => 'Сумма (юани)';

  @override
  String get noteOptional => 'Заметка (необязательно)';

  @override
  String get today => 'Сегодня';

  @override
  String get save => 'Сохранить';

  @override
  String yearLabel(Object year) {
    return '$year г.';
  }

  @override
  String get balance => 'Остаток';

  @override
  String get ledgerSummaryIncome => 'Доходы';

  @override
  String get ledgerSummaryExpense => 'Расходы';

  @override
  String ledgerHeroSub(Object month, Object book, Object count) {
    return '$month · $book · книг: $count';
  }

  @override
  String get ledgerDomainSettings => 'Настройки записей';

  @override
  String get ledgerBookAll => 'Все';

  @override
  String get ledgerDomainBooks => 'Книги · счета · категории';

  @override
  String get ledgerDomainBooksSub =>
      'Управление книгами, счетами и категориями';

  @override
  String itemsSegVault(Object n) {
    return 'Сейф $n';
  }

  @override
  String get itemsDomainSettings => 'Настройки вещей';

  @override
  String get itemsDomainCats => 'Категории и места вещей';

  @override
  String get itemsDomainCatsSub =>
      'Управление категориями вещей и словарём мест';

  @override
  String get todayHeroTitle => 'Сегодня';

  @override
  String todayHeroSub(Object date, Object n, Object m) {
    return '$date · задач: $n · к контролю: $m';
  }

  @override
  String todayDigestExpense(Object amount) {
    return 'Расходы за месяц: $amount';
  }

  @override
  String todayTodoSummary(num n, num m) {
    return 'Задач на сегодня: $n (просрочено $m)';
  }

  @override
  String get todayViewAll => 'Показать все (расписание)';

  @override
  String todayDigestRemind(Object n) {
    return 'Напоминаний о вещах: $n';
  }

  @override
  String get segChecklist => 'Списки';

  @override
  String get segForget => 'Заметки';

  @override
  String get paletteSearchBtn => 'Поиск';

  @override
  String get paletteRecordGroup => 'Данные';

  @override
  String get paletteRecordSub => 'запись';

  @override
  String get setGroupAccountData => 'Аккаунт и данные';

  @override
  String get setGroupMe => 'Аккаунт';

  @override
  String get setGroupMyData => 'Данные';

  @override
  String get accDangerZone => 'Опасная зона';

  @override
  String get autoLockTitle => 'Автоблокировка';

  @override
  String get autoLockEnable => 'Автоблокировка';

  @override
  String get autoLockOnPause => 'Блокировать при выходе из приложения';

  @override
  String get autoLockOnSystemLock => 'Блокировать при блокировке экрана';

  @override
  String get autoLockIdleLabel =>
      'Блокировать при простое (приложение открыто, но долго без действий)';

  @override
  String get autoLockIdleNever => 'Никогда';

  @override
  String autoLockIdleMinutes(String n) {
    return '$n мин';
  }

  @override
  String get autoLockIdleCustom => 'Своё значение';

  @override
  String get autoLockIdleMinUnit => 'мин';

  @override
  String get bioUnlockTitle => 'Быстрая разблокировка биометрией';

  @override
  String get bioUnlockSub =>
      'Отпечаток/лицо вместо мастер-пароля (хранится только ключ разблокировки, не сам пароль)';

  @override
  String get bioUnlockNoLockHint =>
      'Автоблокировка отключена (никогда не блокируется) — быстрая разблокировка не требуется';

  @override
  String get bioUnlockEnableTitle => 'Включить биометрию';

  @override
  String get categoryPickerTitle => 'Выберите категорию';

  @override
  String get memberPicker => 'Участник';

  @override
  String get memberPickerNone => 'Не указан';

  @override
  String get memberNameLabel => 'Имя участника';

  @override
  String get bioUnlockEnableBody =>
      'Для включения введите мастер-пароль для проверки — в защищённом хранилище устройства сохранится только ключ разблокировки (не сам пароль), используемый после успешной биометрии.';

  @override
  String get seedResetTitle => 'Перестроить предустановки';

  @override
  String get seedResetSub =>
      'Перестроить предустановленные книги/категории/участников на текущем языке (свои данные не затрагиваются)';

  @override
  String get seedResetConfirm =>
      'Предустановки будут сброшены на текущий язык (переименованные предустановки и свои данные останутся). Продолжить?';

  @override
  String seedResetDone(Object n) {
    return 'Перестроено строк предустановок: $n';
  }

  @override
  String get bioUnlockAuthReason =>
      'Подтвердите биометрию для включения быстрой разблокировки';

  @override
  String get bioUnlockOn => 'Биометрия включена';

  @override
  String get bioUnlockBtn => 'Разблокировать биометрией';

  @override
  String get bioUnlockNotAvail => 'Биометрия на устройстве недоступна';

  @override
  String get itemsSegVaultPlain => 'Сейф';

  @override
  String get setGroupSafety => 'Безопасность';

  @override
  String get setGroupLook => 'Персонализация';

  @override
  String get setGroupAbout => 'Справка';

  @override
  String get setGroupSecurity => 'Безопасность и поведение';

  @override
  String get setGroupSmart => 'Умное';

  @override
  String get setGroupSub => 'Подписки';

  @override
  String get setFabPos => 'Положение кнопки добавления';

  @override
  String get setFabLeft => 'Слева внизу';

  @override
  String get setFabLeftHint =>
      'Перенести кнопку «Добавить» в левый нижний угол (для левшей)';

  @override
  String get privacySectionName => 'Приватность';

  @override
  String get healthDomainCats => 'Виды для здоровья';

  @override
  String get itemStatusInPlace => 'На месте';

  @override
  String get itemStatusField => 'Статус';

  @override
  String get itemStatusLentOut => 'Одолжено';

  @override
  String get itemStatusTransferred => 'Передано';

  @override
  String get itemStatusConfiscated => 'Изъято';

  @override
  String get itemStatusLost => 'Утеряно';

  @override
  String get itemStatusDiscarded => 'Списано';

  @override
  String get itemStatusConsumed => 'Израсходовано';

  @override
  String get itemStatusSold => 'Продано';

  @override
  String get itemEventLend => 'Одолжить';

  @override
  String get itemEventReturn => 'Вернуть';

  @override
  String get itemEventTransfer => 'Передать';

  @override
  String get itemEventConfiscate => 'Изъятие';

  @override
  String get itemEventLose => 'Утеря';

  @override
  String get itemEventDiscard => 'Списание';

  @override
  String get itemEventConsume => 'Расход';

  @override
  String get itemEventSell => 'Продажа';

  @override
  String get itemEventNote => 'Заметка';

  @override
  String get reminderWarranty => 'Гарантия';

  @override
  String get reminderValid => 'Срок действия';

  @override
  String get reminderReturnDue => 'Срок возврата';

  @override
  String get reminderTrial => 'Конец пробного периода';

  @override
  String get reminderPremium => 'Скоре автопродление';

  @override
  String get reminderGrace => 'Истёк — подтвердите платёж';

  @override
  String get reminderClaim => 'Срок заявления о страховом случае';

  @override
  String get warrantyFilterLabel => 'Гарантия';

  @override
  String get warrantyAll => 'Все вещи';

  @override
  String get warrantyIn => 'На гарантии';

  @override
  String get warrantyExpiring => 'Скоро истечёт';

  @override
  String get warrantyExpired => 'Истекла';

  @override
  String warrantyLeft(Object n) {
    return 'Осталось $n дн.';
  }

  @override
  String warrantyExpiredAgo(Object n) {
    return 'Истекла $n дн. назад';
  }

  @override
  String get subTitle => 'Подписки';

  @override
  String get subMonthlyTotal => 'В среднем за месяц';

  @override
  String get subYearlyTotal => 'В среднем за год';

  @override
  String get subCycleMonthly => 'Ежемесячно';

  @override
  String get subCycleQuarterly => 'Ежеквартально';

  @override
  String get subCycleYearly => 'Ежегодно';

  @override
  String subLastCharge(Object date) {
    return 'Последний: $date';
  }

  @override
  String subNextExpected(Object date) {
    return 'Следующий ≈ $date';
  }

  @override
  String subChargeCount(Object n) {
    return 'платежей: $n';
  }

  @override
  String get subEmpty => 'Периодические списания не распознаны';

  @override
  String get subEmptyHint =>
      'Условия распознавания: одинаковая заметка + одинаковая сумма минимум 2 раза со стабильным интервалом. Указывайте получателя в заметке (например «видеосервис») — точность выше.';

  @override
  String get subToItem => 'Создать как вещь';

  @override
  String get subIgnore => 'Игнорировать';

  @override
  String get subCreated =>
      'Вещь-подписка создана (напоминания о продлении включены)';

  @override
  String get subEntryTooltip => 'Подписки';

  @override
  String get kindPhysical => 'Реальная';

  @override
  String get kindVirtual => 'Цифровая';

  @override
  String get itemsTitle => 'Вещи';

  @override
  String get filterAll => 'Все';

  @override
  String get showTerminal => 'Показать выбывшие (передано/списано и т.п.)';

  @override
  String get hideTerminal => 'Скрыть выбывшие';

  @override
  String get itemsEmpty => 'Вещей пока нет — нажмите «+»';

  @override
  String get filterCategory => 'Категория';

  @override
  String get filterAllCategories => 'Все категории';

  @override
  String get filterStatus => 'Статус';

  @override
  String get filterAllStatuses => 'Все статусы';

  @override
  String get menuReturn => 'Возврат';

  @override
  String get menuGiveAway => 'Передать (подарить)';

  @override
  String get menuReportLost => 'Утеря';

  @override
  String get menuDiscard => 'Списать';

  @override
  String get menuRestore => 'Вернуть в список';

  @override
  String get menuAddNote => 'Добавить заметку';

  @override
  String get menuHistory => 'История событий';

  @override
  String restoreConfirm(Object name, Object status) {
    return '«$name» сейчас $status. Вернуть в основной список? Исходная история сохранится, добавится заметка о восстановлении.';
  }

  @override
  String get restoreDone => 'Восстановлено';

  @override
  String daysOverdue(Object n) {
    return 'Просрочено на $n дн.';
  }

  @override
  String get dueToday => 'Сегодня срок';

  @override
  String daysLeft(Object n) {
    return 'Осталось $n дн.';
  }

  @override
  String get itemNew => 'Новая вещь';

  @override
  String get itemEdit => 'Изменить вещь';

  @override
  String get kindHint =>
      'Новые виды сначала создайте в «Управление → Категории вещей»';

  @override
  String get fieldName => 'Название';

  @override
  String get fieldCategory => 'Категория';

  @override
  String get fieldQuantity => 'Количество';

  @override
  String get fieldPrice => 'Цена (юани)';

  @override
  String get fieldReturnDays => 'Возврат/проба (дней)';

  @override
  String get fieldAcquiredDate => 'Дата приобретения';

  @override
  String get fieldLocationRoom => 'Место · где';

  @override
  String get fieldLocationSpot => 'Место · точнее';

  @override
  String get suggestionsHint =>
      'Нажмите для вставки · удерживайте для удаления';

  @override
  String get noMatchHint =>
      'Нет подходящей подсказки — просто введите (сохранится автоматически)';

  @override
  String removeRoomConfirm(Object name) {
    return 'Удалить подсказку «$name»?';
  }

  @override
  String get removeRoomImpact =>
      'Связанные подсказки «точнее» тоже удалятся. Влияет только на подсказки, не на сохранённые вещи.';

  @override
  String removeSpotConfirm(Object name) {
    return 'Удалить подсказку «$name»?';
  }

  @override
  String removeSpotImpact(Object room) {
    return 'Влияет только на подсказки внутри «$room», не на сохранённые вещи.';
  }

  @override
  String get pickRoomFirst =>
      'Сначала выберите слева «где», подсказки «точнее» подстроятся';

  @override
  String get fieldWarranty => 'Гарантия до';

  @override
  String get photoSectionTitle => 'Фотографии';

  @override
  String get photoAdd => 'Добавить';

  @override
  String get photoMissing => 'Фото нет на устройстве';

  @override
  String get photoMissingHint =>
      'Фото синхронизируются в сквозном шифровании; это ещё не пришло — синхронизируйте устройство, где его добавили, и повторите';

  @override
  String get photoPreviewTitle => 'Фото';

  @override
  String get photoDelete => 'Удалить фото';

  @override
  String get photoDeleteTitle => 'Удалить фото';

  @override
  String get photoDeleteConfirm =>
      'Удалить это фото? Миниатюра записи тоже исчезнет.';

  @override
  String get photoFileMissing =>
      'Фото нет ни на устройстве, ни в шифрованном облачном канале (загрузка была попытана; синхронизируйте устройство-источник и повторите)';

  @override
  String get fieldIssuer => 'Эмитент';

  @override
  String get fieldValidUntil => 'Действует до';

  @override
  String get unlimited => 'Бессрочно';

  @override
  String get unlimitedLabel => 'Бессрочно (долгосрочно)';

  @override
  String get unset => 'Не задано';

  @override
  String get fieldWebsite => 'Сайт';

  @override
  String get websiteHint => 'например www.iqiyi.com';

  @override
  String get fieldAccountRef => 'Связанный аккаунт';

  @override
  String get accountRefHint =>
      'Логин/телефон/почта (пароли не храним — используйте менеджер паролей)';

  @override
  String get fieldBalance => 'Номинал/остаток (юани)';

  @override
  String get autoRenew => 'Автопродление';

  @override
  String get toastNameRequired => 'Укажите название';

  @override
  String get toastCategoryRequired => 'Выберите категорию';

  @override
  String get toastPriceInvalid => 'Неверная цена (максимум два знака)';

  @override
  String get toastBalanceInvalid => 'Неверный остаток';

  @override
  String get btnUpdate => 'Обновить';

  @override
  String get deleteItem => 'Удалить';

  @override
  String get deleteItemTitle => 'Удалить вещь';

  @override
  String deleteItemConfirm(Object name) {
    return 'Удалить «$name»?\nОна исчезнет из списка (история событий останется в базе).';
  }

  @override
  String recordEventTitle(Object name) {
    return '$name · событие';
  }

  @override
  String get eventTypeLabel => 'Тип события';

  @override
  String get eventOther => 'Другое (своё)';

  @override
  String get customTypeLabel => 'Свой тип события';

  @override
  String get customTypeHint => 'напр. Ремонт / Химчистка';

  @override
  String get eventDateLabel => 'Дата события';

  @override
  String get counterpartyLabel => 'Кто вовлечён';

  @override
  String get counterpartyRequired => 'Кто вовлечён';

  @override
  String get counterpartyHint => 'кому отдали / от кого получили / кто изъял';

  @override
  String get expectedReturnLabel => 'Дата возврата';

  @override
  String get toastTypeRequired => 'Выберите или впишите тип события';

  @override
  String get toastCounterpartyRequired =>
      'Укажите, кто вовлечён (кому/от кого/кто изъял)';

  @override
  String get toastReturnDateRequired => 'Выберите дату возврата';

  @override
  String get btnRecord => 'Записать';

  @override
  String get noteLabel => 'Заметка';

  @override
  String get itemCategoriesTitle => 'Категории вещей';

  @override
  String get newKind => 'Новый вид';

  @override
  String categoryWithCount(Object name, Object n) {
    return '$name ($n)';
  }

  @override
  String newTopCategoryKind(Object kind) {
    return 'Новая категория 1-го уровня ($kind)';
  }

  @override
  String get newKindTitle => 'Название вида';

  @override
  String get disableKeepHistoryItems => 'Отключить (вещи сохраняются)';

  @override
  String get defaultCategoryName => 'Прочее';

  @override
  String eventsHistoryTitle(Object name) {
    return 'История событий · $name';
  }

  @override
  String get noEvents => 'Событий пока нет';

  @override
  String loadFailed(Object e) {
    return 'Ошибка загрузки: $e';
  }

  @override
  String expectedReturnOn(Object date) {
    return 'Вернуть до $date';
  }

  @override
  String get cfgShowQr => 'QR-код миграции устройства';

  @override
  String get cfgQrNeedSaved => 'Сначала заполните адрес сервера и токен';

  @override
  String get cfgQrHint =>
      'Отсканируйте код (или введите 8-значный код сопряжения ниже), затем введите мастер-пароль на новом устройстве. Код одноразовый и действует 10 минут.';

  @override
  String get cfgQrInvalid => 'Неверный код конфигурации';

  @override
  String cfgQrExpiry(Object t) {
    return 'Действует до $t (одноразово; после — создать заново)';
  }

  @override
  String get cfgQrLegacyHint =>
      'Импортирован старый код конфигурации (содержал учётные данные). Для миграции лучше использовать новый код сопряжения — устройства различаются по отдельности.';

  @override
  String get cfgQrImported => 'Заполнено — проверьте и нажмите «Сохранить»';

  @override
  String get cfgQrScanHint =>
      'Наведите на QR-код конфигурации на другом устройстве';

  @override
  String scanCameraFailed(Object detail) {
    return 'Сбой инициализации камеры: $detail';
  }

  @override
  String get syncSaved => 'Сохранено';

  @override
  String get syncUnsaved => 'Не сохранено';

  @override
  String get syncNow => 'Синхронизировать сейчас';

  @override
  String get syncNever => 'Не синхронизировалось';

  @override
  String get syncSyncing => 'Синхронизация…';

  @override
  String get syncNotConfigured => 'Сервер не настроен';

  @override
  String syncOk(Object pushed, Object pulled) {
    return 'Готово: отправлено $pushed / получено $pulled';
  }

  @override
  String syncFailed(Object error) {
    return 'Ошибка: $error';
  }

  @override
  String get importTitle => 'Импорт счетов';

  @override
  String get csvFileLabel => 'CSV счета';

  @override
  String get pickCsv => 'Выберите файл CSV';

  @override
  String get repick => 'Выбрать другой файл';

  @override
  String get importHint =>
      'Поддерживаются CSV от Alipay / WeChat / Qianji / SuiShouJi / JD Finance (кодировки GBK и UTF-8).\nВозвраты, ожидаемые, переводы и строки вне учёта пропускаются автоматически; повторный импорт того же файла даст 0 новых.';

  @override
  String get importUnrecognized =>
      'Формат не распознан: подходящих заголовков поддерживаемых источников не найдено.\nПоддержка: Alipay / WeChat / Qianji / SuiShouJi / JD Finance.\nУбедитесь, что экспортирован оригинальный CSV (не пересохранённый в Excel).';

  @override
  String readFileFailed(Object e) {
    return 'Ошибка чтения файла: $e';
  }

  @override
  String get noBook =>
      'Нет доступных книг — сначала создайте в разделе управления';

  @override
  String missingCategory(Object n) {
    return '$n строк без категории (автомаппинг не сработал) — выберите вручную или другую категорию.';
  }

  @override
  String get confirmImport => 'Импортировать';

  @override
  String importDone(Object added, Object dup, Object invalid) {
    return 'Готово: добавлено $added, пропущено дублей $dup, пропущено некорректных $invalid';
  }

  @override
  String summarySource(Object src) {
    return 'Источник: $src';
  }

  @override
  String summaryImportable(Object n) {
    return 'можно импортировать: $n';
  }

  @override
  String summaryDup(Object n) {
    return 'дублей: $n';
  }

  @override
  String summaryNoMap(Object n) {
    return 'без категории: $n';
  }

  @override
  String summarySkipped(Object n) {
    return 'пропущено автоматически: $n (возвраты/ожидание/вне учёта и т.п.)';
  }

  @override
  String get noCategoryLabel => 'без категории';

  @override
  String skipPrefix(Object reason) {
    return 'Пропущено: $reason';
  }

  @override
  String get dupRow => 'Дубль (такая же запись уже есть)';

  @override
  String get suspectedDup =>
      'Возможный дубль: время и сумма совпадают с существующей записью (заметка отличается) — если это она, отмените импорт';

  @override
  String get txnDetailTitle => 'Детали транзакции';

  @override
  String get detailKind => 'Тип';

  @override
  String get detailCategory => 'Категория';

  @override
  String get detailAmount => 'Сумма';

  @override
  String get detailAccount => 'Счёт';

  @override
  String get detailBalanceAfter => 'Остаток после списания';

  @override
  String get detailTransferTo => 'На счёт';

  @override
  String get detailReceived => 'Поступило';

  @override
  String get detailRate => 'Курс';

  @override
  String rateOneTo(Object from, Object rate, Object to) {
    return '1 $from = $rate $to';
  }

  @override
  String get detailCurrency => 'Валюта';

  @override
  String get detailNote => 'Заметка';

  @override
  String get detailTags => 'Метки';

  @override
  String get detailOccurredAt => 'Когда';

  @override
  String get detailCreatedAt => 'Записано';

  @override
  String get detailUuid => '№';

  @override
  String get noNote => 'без заметки';

  @override
  String get kindTransferRow => 'Перевод';

  @override
  String get detailDelete => 'Удалить транзакцию';

  @override
  String get currentBalanceLabel => 'Текущий остаток';

  @override
  String get accountTxns => 'Все транзакции';

  @override
  String get accountTxnsEmpty => 'Транзакций пока нет';

  @override
  String fromAccountLine(Object name) {
    return 'Со счёта $name';
  }

  @override
  String get trashTitle => 'Корзина';

  @override
  String get trashScopeLedger => 'Корзина записей';

  @override
  String get trashScopeItems => 'Корзина вещей';

  @override
  String get trashScopeHealth => 'Корзина здоровья';

  @override
  String get trashScopeToday => 'Корзина расписания';

  @override
  String get trashEmpty => 'Корзина пуста';

  @override
  String get addFirstTxn => 'Первая запись';

  @override
  String trashCount(Object n) {
    return 'удалённых записей: $n';
  }

  @override
  String get trashSub =>
      'Удалённое хранится здесь и восстанавливается в любой момент';

  @override
  String get restore => 'Восстановить';

  @override
  String get movedToTrash => 'Перемещено в корзину';

  @override
  String selectionCount(num n) {
    return 'выбрано: $n';
  }

  @override
  String get selectionAll => 'Выбрать все';

  @override
  String deletedAtLine(Object time) {
    return 'Удалено: $time';
  }

  @override
  String get trashTabDeleted => 'Удалённые';

  @override
  String get trashTabConflicts => 'История конфликтов';

  @override
  String get conflictEmpty => 'Снимков конфликтов пока нет';

  @override
  String get conflictSub =>
      'Версии, перезаписанные при конфликтах синхронизации, хранятся 30 дней и восстановимы';

  @override
  String conflictLine(Object loser, Object winner) {
    return 'Версия $loser · перезаписана $winner';
  }

  @override
  String get healthEmpty => 'Записей визитов пока нет';

  @override
  String get healthAdd => 'Добавить визит';

  @override
  String get healthEdit => 'Изменить визит';

  @override
  String healthDatePick(Object date) {
    return 'Дата визита $date';
  }

  @override
  String get healthOrg => 'Учреждение';

  @override
  String get healthDepartment => 'Отделение';

  @override
  String get healthDoctor => 'Врач';

  @override
  String get healthChiefComplaint => 'Жалобы';

  @override
  String get healthDiagnosis => 'Диагноз (со слов врача, вручную)';

  @override
  String get healthTreatment => 'Лечение/назначения';

  @override
  String get healthFollowupPick => 'Дата повторного визита (необязательно)';

  @override
  String healthFollowupOn(Object date) {
    return 'Контроль $date';
  }

  @override
  String get healthFollowupClear => 'Убрать дату контроля';

  @override
  String get healthNote => 'Заметка';

  @override
  String get healthVisitFallback => 'Визит';

  @override
  String get healthFollowupGen => 'Создать запись контроля';

  @override
  String get healthFollowupDone => 'Запись контроля создана';

  @override
  String healthFollowupSchTitle(Object where) {
    return 'Контроль: $where';
  }

  @override
  String healthYearLabel(Object y) {
    return '$y г.';
  }

  @override
  String get healthConsentTitle => 'Включить медкарту';

  @override
  String get healthConsentAgree => 'Согласен, включить';

  @override
  String get healthConsentLater => 'Не сейчас';

  @override
  String get healthConsentP1 =>
      'Что записывается: визиты, планы лекарств, показатели — всё вводится вами вручную.';

  @override
  String get healthConsentP2 =>
      'Где хранится: только на устройстве (локальное шифрование); при облачной синхронизации данные здоровья — всегда строго E2EE.';

  @override
  String get healthConsentP3 =>
      'Срок хранения: полностью под вашим контролем — удаляйте записи по одной или сотрите всё в любой момент.';

  @override
  String get healthConsentP4 =>
      'Abscondix не даёт медицинских рекомендаций, диагностики или лечения — функция только ведёт записи и напоминает.';

  @override
  String get healthTabVisits => 'Визиты';

  @override
  String get healthTabMetrics => 'Показатели';

  @override
  String get metricEmpty =>
      'Показателей нет — добавьте, чтобы фильтровать по типу';

  @override
  String get metricAdd => 'Добавить показатель';

  @override
  String get metricTrendTitle => 'Быстрый обзор динамики';

  @override
  String get metricEdit => 'Изменить показатель';

  @override
  String metricDatePick(Object date) {
    return 'Измерено $date';
  }

  @override
  String get metricTypeLabel => 'Тип показателя';

  @override
  String get metricTypeBp => 'Давление';

  @override
  String get metricTypeGlucose => 'Глюкоза';

  @override
  String get metricTypeWeight => 'Вес';

  @override
  String get metricTypeHeight => 'Рост';

  @override
  String get metricTypeHr => 'Пульс';

  @override
  String get metricTypeTemp => 'Температура';

  @override
  String get metricUnitBp => 'мм рт.ст.';

  @override
  String get metricUnitGlucose => 'ммоль/л';

  @override
  String get metricUnitWeight => 'кг';

  @override
  String get metricUnitHeight => 'см';

  @override
  String get metricUnitHr => 'уд/мин';

  @override
  String get metricUnitTemp => '℃';

  @override
  String get metricValueLabel => 'Значение';

  @override
  String get metricValueRequired => 'Укажите значение';

  @override
  String get metricValueHint => 'напр. 120/80 или 65,5';

  @override
  String get metricAll => 'Все';

  @override
  String get metricLatest => 'Последние';

  @override
  String get metricEarliest => 'Первые';

  @override
  String get metricCount => 'Количество';

  @override
  String metricCountN(Object n) {
    return 'записей: $n';
  }

  @override
  String syncWarnBadCipherSkip(Object n) {
    return 'Пропущено $n строк со старым ключом (данные до смены ключа на сервере; текущим ключом не читаются, игнорируются)';
  }

  @override
  String get syncWarnGatedStalePush =>
      'Не удалось отправить новые маршруты (расписание/сейф/здоровье) — само восстановится после обновления сервера, действий не нужно';

  @override
  String get syncWarnGatedStalePull =>
      'Не удалось получить новые маршруты (расписание/сейф/здоровье) — само восстановится после обновления сервера, действий не нужно';

  @override
  String syncWarnPhotoBlobFailed(Object detail) {
    return 'Сбой канала фотографий: $detail';
  }

  @override
  String syncWarnPhotoBlobDropped(Object n) {
    return 'Канал фото отбросил $n блоков с несовпадением хеша';
  }

  @override
  String get healthTabMeds => 'Лекарства';

  @override
  String get medEmpty => 'Планов приёма пока нет';

  @override
  String get medAdd => 'Добавить лекарство';

  @override
  String get medEdit => 'Изменить лекарство';

  @override
  String get medName => 'Название';

  @override
  String get medDosage => 'Дозировка (напр. 1 таблетка 250 мг)';

  @override
  String get medTimes => 'Время приёма';

  @override
  String get medAddTime => 'Добавить время';

  @override
  String medStartPick(Object date) {
    return 'Начало $date';
  }

  @override
  String get medEndPick => 'Дата конца (пусто = бессрочно)';

  @override
  String medEndsOn(Object date) {
    return 'до $date';
  }

  @override
  String get medEndClear => 'Убрать дату конца';

  @override
  String get medOngoing => 'Бессрочно';

  @override
  String get medRemind => 'Напоминать в приём';

  @override
  String get medRemindOn => 'Напоминания включены';

  @override
  String get healthTabExams => 'Обследования';

  @override
  String get examEmpty => 'Записей обследований нет';

  @override
  String get examAdd => 'Добавить обследование';

  @override
  String get examEdit => 'Изменить обследование';

  @override
  String examDatePick(Object date) {
    return 'Дата обследования $date';
  }

  @override
  String get examKind => 'Тип обследования';

  @override
  String get examKindExam => 'Профосмотр';

  @override
  String get examKindBlood => 'Анализ крови';

  @override
  String get examKindImaging => 'Визуализация';

  @override
  String get examKindOther => 'Другое';

  @override
  String get examOrg => 'Учреждение';

  @override
  String get examItems =>
      'Пункты и результаты (по одному в строке, напр.: общий анализ крови — норма)';

  @override
  String get examConclusion => 'Заключение';

  @override
  String examPhotoN(Object n) {
    return 'фото: $n';
  }

  @override
  String exportRowsN(Object n) {
    return 'строк: $n';
  }

  @override
  String get photoImageFilter => 'Изображения';

  @override
  String get photoSourceTakeCamera => 'Снять фото';

  @override
  String get photoSourceFromGallery => 'Выбрать из галереи';

  @override
  String get photoSourceTitle => 'Добавить фото';

  @override
  String get kitTitle => 'Аварийный набор';

  @override
  String get kitIntro =>
      'Заранее упакуйте важные данные для доверенного контакта — на случай, если несчастье лишит вас доступа к аккаунту. Запуск активирует период ожидания; вы можете в любой момент наложить вето, а обычное использование отодвигает выдачу. Пакеты шифруются сквозным образом — сервер их не читает.';

  @override
  String get kitWaitDays => 'Период ожидания';

  @override
  String get kitWaitDaysCustom => 'Своё число дней';

  @override
  String kitWaitDaysInvalid(Object min, Object max) {
    return 'Свой период должен составлять $min–$max дней';
  }

  @override
  String kitMaterialBody(Object url, Object code) {
    return 'Материалы для получения аварийного набора Abscondix\nСсылка: $url\nКод получения: $code\nОткройте ссылку и введите код (после периода ожидания).';
  }

  @override
  String get kitWaitDaysHint =>
      'Контакт ждёт N дней после запроса; каждое ваше открытие приложения отодвигает срок.';

  @override
  String get kitDaysUnit => 'дн.';

  @override
  String get kitDomains => 'Что в пакете';

  @override
  String get kitVaultPick =>
      'Записи сейфа (по умолчанию выключено; контакты получат эти данные открытым текстом насовсем)';

  @override
  String get kitVaultEmpty => 'В сейфе записей нет';

  @override
  String get kitNote => 'Послание';

  @override
  String get kitNoteHint => 'Поручения для контакта (необязательно)';

  @override
  String get kitContacts => 'Контакты (1–3, у каждого свой уровень)';

  @override
  String get kitAddContact => 'Добавить контакт';

  @override
  String get kitClaimCode => 'Код получения';

  @override
  String get kitRegenerate => 'Пересоздать';

  @override
  String get kitSave => 'Упаковать и сохранить';

  @override
  String get kitSavedTitle =>
      'Упаковано — передайте материалы получателю сейчас';

  @override
  String get kitClaimMaterialHint =>
      'Материалы (ссылка + код) передайте контакту вне системы; достаточно открыть ссылку и ввести код (после ожидания). Код можно пересоздать при редактировании контакта — храните актуальные материалы надёжно.';

  @override
  String get kitSlotLabel => 'Слот';

  @override
  String get kitMaterialCopied => 'Передано, закрыть';

  @override
  String get kitErrNoContact => 'Добавьте хотя бы один контакт';

  @override
  String get kitErrNoContent => 'Выберите хотя бы один домен или запись сейфа';

  @override
  String get kitStatusTitle => 'Состояние набора';

  @override
  String get kitBlobSize => 'Размер пакета';

  @override
  String get kitUpdatedAt => 'Обновлён';

  @override
  String get kitRequests => 'Запросы доступа';

  @override
  String get kitNoRequests => 'Активных запросов нет';

  @override
  String get kitRequestedAt => 'Запрошено';

  @override
  String get kitReadyAt => 'Выдача';

  @override
  String get kitVeto => 'Вето';

  @override
  String get kitVetoDone => 'Запрос отклонён';

  @override
  String get kitVetoFail => 'Не удалось наложить вето, повторите';

  @override
  String get kitClaimMaterialTitle => 'Материалы получения';

  @override
  String get kitMaterialsLocked => 'Сейф заблокирован — материалы недоступны';

  @override
  String get kitLoadFail =>
      'Не удалось загрузить данные набора (сеть или сервер недоступны)';

  @override
  String get kitRepack => 'Перепаковать';

  @override
  String get kitDelete => 'Удалить набор';

  @override
  String get kitConfirmDelete =>
      'Контакт больше не сможет получить доступ (уже полученное не отозвать). Удалить?';

  @override
  String get kitDeleted => 'Набор удалён';

  @override
  String get kitDeleteFail => 'Не удалось удалить, повторите';

  @override
  String get kitShareButton => 'Поделиться / сохранить изображение';

  @override
  String get kitCopyButton => 'Скопировать текст';

  @override
  String get kitCopiedDone => 'Материалы скопированы';

  @override
  String get kitShareUnsupported =>
      'Системное partager недоступно — используйте «Скопировать текст»';

  @override
  String get kitContentTitle => 'Содержимое пакета';

  @override
  String get kitRowsUnit => 'строк';

  @override
  String get kitVaultPickShort => 'Сейф';

  @override
  String get kitFilesSection => 'Файлы в пакете (общие для всех наборов)';

  @override
  String get kitFilesEmpty =>
      'Приложите любые файлы — завещание, договоры — они хранятся шифрованными; получатель найдёт оригиналы в files/ после распаковки';

  @override
  String get kitFilesAdd => 'Добавить файлы';

  @override
  String get kitContentHint =>
      'Статистика библиотеки в реальном времени; автоперепаковка держит пакет в актуальном виде (переименования, добавления, удаления, фото — всё триггерит).';

  @override
  String get kitAddNew => 'Новый набор';

  @override
  String get visitEmptyLight => 'Визитов нет (обследования ниже)';

  @override
  String get kitEmptyHint =>
      'Наборов нет — нажмите «+» справа внизу, чтобы создать первый';

  @override
  String get kitLimitHint => 'Достигнут предел числа наборов';

  @override
  String get kitContactsUnit => 'контактов';

  @override
  String kitPendingN(Object n, Object date) {
    return 'активных запросов: $n (ранняя выдача $date)';
  }

  @override
  String get kitConfigure => 'Настроить набор';

  @override
  String get kitEdit => 'Настроить';

  @override
  String get kitRepacked => 'Перепаковано';

  @override
  String get kitUnlockToView => 'Открыть просмотр';

  @override
  String get kitUnlockPassphraseLabel => 'Мастер-пароль';

  @override
  String get kitUnlocked => 'Разблокировано';

  @override
  String get kitUnlockFail => 'Неверный пароль или сбой разблокировки';

  @override
  String get kitClaimedOn => 'получено';

  @override
  String get kitVetoedOn => 'отклонено';

  @override
  String get receiptScanTooltip => 'Сканировать чек в запись';

  @override
  String get receiptScanBtn => 'Сканировать чек';

  @override
  String get regNickLabel => 'Ник';

  @override
  String get regAvatarLabel => 'Аватар';

  @override
  String get accProfileEntry => 'Ник и аватар';

  @override
  String get accProfileRefreshServer => 'Обновить профиль с сервера';

  @override
  String get accProfileRefreshConfirm =>
      'Удалится только локальный кэш профиля, затем ник/аватар заново скачаются с сервера. Остальные данные не затрагиваются. Продолжить?';

  @override
  String get accProfileRefreshDone => 'Профиль обновлён с сервера';

  @override
  String get accProfileRefreshMissing =>
      'На сервере нет профиля — сначала сохраните ник/аватар на другом устройстве';

  @override
  String get accProfileSaved => 'Профиль обновлён';

  @override
  String get accProfileNeedName => 'Ник не может быть пустым';

  @override
  String get layoutEditEntry => 'Изменить раскладку';

  @override
  String get avatarNotImage =>
      'Выбранный файл — не изображение, выберите другой';

  @override
  String get storageUsageTitle => 'Хранилище (устройство / облако)';

  @override
  String get storageLabelRecords => 'Шифрованные записи';

  @override
  String get storageLabelFiles => 'Файлы';

  @override
  String get storageLabelBackup => 'Копии';

  @override
  String get storageLabelSpace => 'Занято';

  @override
  String get storagePieTitle => 'Состав облака';

  @override
  String get storageCountHint =>
      'Счётчики включают корзину до очистки; облачные итоги — на весь аккаунт (все устройства)';

  @override
  String get noteTitle => 'Быстрая заметка';

  @override
  String get noteFieldTitle => 'Заголовок (необязательно)';

  @override
  String get noteFieldContent => 'Содержание';

  @override
  String get noteEmpty => 'Заметок нет — нажмите «+» справа внизу';

  @override
  String get dataAddMedia => 'Фото / видео / звук / файл';

  @override
  String get dataAddVault => 'Пароли / документы / карты…';

  @override
  String get dataAddPlace => 'Место';

  @override
  String get dataCatPhoto => 'Фото';

  @override
  String get dataCatVideo => 'Видео';

  @override
  String get dataCatAudio => 'Аудио';

  @override
  String get dataCatFile => 'Файлы';

  @override
  String get dataCatPlace => 'Места';

  @override
  String get dataCatAdd => 'Добавить';

  @override
  String get dataCatOrderEdit => 'Порядок разделов библиотеки';

  @override
  String get vaultBoxEmpty =>
      'Сейф-хранилище пуст — выберите записи на вкладках и перенесите их сюда';

  @override
  String get vaultBoxMoveOut => 'Вынести из сейфа';

  @override
  String get vaultBoxPickTitle => 'Выберите запись для переноса в сейф';

  @override
  String get dataEmptyTitle => 'Библиотека пуста';

  @override
  String get dataEmptyHint =>
      'Фото, пароли, документы, карты, места, заметки — всё хранится здесь; для защиты перенесите в сейф.';

  @override
  String get singleTabTitle => 'Приложение уже открыто в другой вкладке';

  @override
  String get singleTabBody =>
      'Для безопасности данных браузер держит лишь одну вкладку. Вернитесь в открытую; закрыв её и обновив страницу, сможете открыть здесь.';

  @override
  String get storageTotalUsed => 'Всего занято';

  @override
  String get storageUnlimited => 'без лимита';

  @override
  String get storageCloudUnavailable =>
      'Для облачной статистики нужен вход в аккаунт (старые серверы не поддерживают)';

  @override
  String get receiptScanEmpty => 'Текст чека не распознан';

  @override
  String get receiptScanNoAmount => 'Сумма не распознана — впишите вручную';

  @override
  String get bellStyleTitle => 'Тембр звонка';

  @override
  String get bellStyleMarimba => 'Маримба (по умолчанию)';

  @override
  String get bellStyleAlarm => 'Нарастающий будильник';

  @override
  String get bellStyleAscending => 'Бодрый восходящий';

  @override
  String get bellStyleBouncy => 'Игривый стаккато';

  @override
  String get bellStyleDuet => 'Маримба-дуэт';

  @override
  String get bellStyleLullaby => 'Нежная калимба';

  @override
  String get ocrTurnToText => 'В текст';

  @override
  String get ocrResultTitle => 'Распознанный текст';

  @override
  String get ocrWriteIn => 'Записать';

  @override
  String get ocrCopy => 'Скопировать';

  @override
  String get ocrEmpty => 'Текст не распознан';

  @override
  String get ocrFailed => 'Сбой распознавания — повторите или введите вручную';

  @override
  String get ocrNotSupported =>
      'Распознавание текста не поддерживается на этом устройстве';

  @override
  String get ocrFbLink => 'Неточно? Помогите нам улучшить';

  @override
  String get ocrFbDialogTitle => 'Помочь улучшить распознавание';

  @override
  String get ocrFbDialogBody =>
      'Письмо обратной связи читает наша команда поддержки; вложенные фото документов используются только для улучшения алгоритма распознавания. Перед отправкой вы можете просмотреть или удалить вложения в почтовом приложении. Распознанный текст никогда не отправляется автоматически — устройство покидают только письма, которые вы отправляете сами.';

  @override
  String get ocrFbGo => 'Продолжить';

  @override
  String get ocrFbMailSubject => '[OCR] Отзыв о качестве распознавания';

  @override
  String ocrFbMailBody(Object platform, Object version) {
    return 'Опишите проблему распознавания (тип документа, что было не так):\n\n\nПриложите фото оригинала документа (добавьте его в почтовом приложении) — используется только для улучшения алгоритма распознавания.\n\n—\nВерсия приложения: $version\nПлатформа: $platform';
  }

  @override
  String get groupSectionTitle => 'Семейный доступ';

  @override
  String get groupPageTitle => 'Семейный доступ';

  @override
  String get groupEmpty => 'Семейных групп пока нет';

  @override
  String get groupCreate => 'Создать семейную группу';

  @override
  String get groupCreateHint => 'Название группы (напр. «Наш дом»)';

  @override
  String get groupJoin => 'Присоединиться к группе';

  @override
  String get groupJoinHint => 'Введите код приглашения';

  @override
  String get groupRoleReadwrite => 'Чтение и запись';

  @override
  String get groupRoleReadonly => 'Только чтение';

  @override
  String get groupMembersTitle => 'Участники';

  @override
  String get groupInvite => 'Пригласить участника';

  @override
  String get groupInviteTitle => 'Приглашение участника';

  @override
  String get groupInviteHint =>
      'Отправьте семье этот код или QR. Одноразовый, действует 7 дней.';

  @override
  String get groupInviteRoleLabel => 'Права нового участника';

  @override
  String get groupCopyCode => 'Скопировать код';

  @override
  String get groupCopied => 'Скопировано';

  @override
  String get groupCreated => 'Группа создана';

  @override
  String get groupJoined => 'Вы в группе';

  @override
  String get groupLeave => 'Покинуть группу';

  @override
  String get groupLeaveConfirm =>
      'После выхода общие данные группы станут недоступны.';

  @override
  String get groupDissolve => 'Распустить группу';

  @override
  String get groupDissolveConfirm =>
      'Все участники потеряют доступ к общим данным безвозвратно.';

  @override
  String get groupRemoveMember => 'Исключить участника';

  @override
  String get groupRemoveConfirm =>
      'После исключения участник не увидит общие данные.';

  @override
  String get groupMakeReadwrite => 'Дать чтение и запись';

  @override
  String get groupMakeReadonly => 'Дать только чтение';

  @override
  String get groupMeSuffix => ' (я)';

  @override
  String get groupOwnerBadge => 'Создатель';

  @override
  String get bookShare => 'Открыть группе';

  @override
  String get bookSharedTooltip => 'В семейном доступе';

  @override
  String get ledgerPickBook => 'Выбрать книгу';

  @override
  String get ledgerMyBooks => 'Мои книги';

  @override
  String get ledgerFamilyBooks => 'Семейные книги';

  @override
  String get groupInvitesManage => 'Управление приглашениями';

  @override
  String get groupInviteRevoke => 'Отозвать';

  @override
  String get groupInviteRevokeConfirm =>
      'Код приглашения немедленно потеряет силу.';

  @override
  String get groupInviteNone => 'Активных приглашений нет';

  @override
  String groupInviteUsed(Object used, Object max) {
    return 'использовано $used/$max';
  }

  @override
  String get groupRotating => 'Идёт смена общего ключа…';

  @override
  String get groupRotatedDone => 'Общий ключ сменён';

  @override
  String groupRotateFailed(Object error) {
    return 'Сбой смены ключа: $error';
  }

  @override
  String get groupShareScope => 'Область общего доступа';

  @override
  String get shareTreeEmpty => 'Пока ничего нет';

  @override
  String get shareRowInheritedTooltip =>
      'Покрыто верхней областью (домен/категория) — сначала отмените её, чтобы менять отдельную запись';

  @override
  String get shareTreeRecentLimit =>
      'Показаны последние 50; более старые смотрите в соответствующих разделах';

  @override
  String get groupJoinOpenTitle => 'Разрешить вступление новым участникам';

  @override
  String get groupJoinOpenSub =>
      'Выключено — все коды приостановлены; уже вступившие не затронуты';

  @override
  String get inviteStatusActive => 'Активно';

  @override
  String get inviteStatusUsed => 'Исчерпано';

  @override
  String get inviteStatusExpired => 'Истекло';

  @override
  String get inviteStatusRevoked => 'Отозвано';

  @override
  String get groupRoleReadwriteSub =>
      'Может вести записи, редактировать и делиться своим';

  @override
  String get groupRoleReadonlySub => 'Только просмотр общего';

  @override
  String get groupScanJoin => 'Вступить по QR';

  @override
  String get inviteShowQr => 'Показать QR-код';

  @override
  String get groupMembersLoadError =>
      'Не удалось загрузить участников — если вас исключили, локальные копии только для справки (очистите в управлении данными)';

  @override
  String get regModeInvite => 'Код приглашения';

  @override
  String get regEmail => 'Почта';

  @override
  String get regSendCode => 'Отправить код';

  @override
  String get regModeOpen => 'Открытая регистрация';

  @override
  String get regVCodeLabel => 'Код из письма';

  @override
  String get regOpenModeHint =>
      'Код отправлен. Введите его на странице регистрации; при сбое будет показана причина от сервера (окно закрыто/квота исчерпана).';

  @override
  String get accRegisterBody =>
      'Три шага: адрес сервера + код приглашения (одноразовый, выдаёт администратор) + мастер-пароль. Синхронизация и шифрование настроятся автоматически.';

  @override
  String get regSubmit => 'Зарегистрироваться';

  @override
  String get regDoneTitle => 'Готово — синхронизация настроена';

  @override
  String regDoneUser(Object id) {
    return 'ID пользователя: $id';
  }

  @override
  String get regDoneNext =>
      'Токен сохранён автоматически. Шифрование включено, первая синхронизация выполнена — больше ничего не нужно.';

  @override
  String get regDoneNextV2 =>
      'Пароль задан, шифрование включено, первая синхронизация выполнена.\n\nДля входа на других устройствах создайте код сопряжения в «Мои устройства».';

  @override
  String get regSwitchTitle =>
      'Сменить аккаунт? На устройстве есть данные старого';

  @override
  String get regSwitchBody =>
      'Устройство хранит данные и ключи текущего аккаунта. При смене следующая синхронизация утащит их в новый аккаунт. Рекомендуется «Стереть и сменить»: локальные данные очистятся (серверная копия старого аккаунта не затрагивается), затем зададите пароль и синхронизируетесь заново.';

  @override
  String get regSwitchWipe => 'Стереть и сменить';

  @override
  String get accRegister => 'Регистрация нового аккаунта';

  @override
  String get accCodeHint =>
      'Одноразовый код приглашения от администратора для создания аккаунта (используется один раз)';

  @override
  String get accNewPassHint =>
      'Минимум 8 символов; шифрует ваши данные — сбрасывается кодом восстановления при утрате';

  @override
  String get accFieldUrl => 'Адрес сервера';

  @override
  String get accFieldInviteCode => 'Код приглашения';

  @override
  String get accFieldToken => 'Токен аккаунта';

  @override
  String get accFieldMasterPass => 'Мастер-пароль';

  @override
  String get accScanLogin => 'Войти по QR';

  @override
  String get accPairGenerate => 'Вход в Web (код сопряжения)';

  @override
  String get accPairLoginWeb => 'Вход по коду';

  @override
  String get accPairCodeLogin => 'Вход по коду';

  @override
  String get accPairCodeLabel => 'Код сопряжения';

  @override
  String get accPairCodeHint =>
      'Создайте 8-значный код на вошедшем телефоне; действует 10 минут, одноразово.';

  @override
  String get accPairLoginBody =>
      'Введите код с телефона и мастер-пароль. Код лишь обменивается на токен; данные расшифровываются мастер-паролем. Локальные данные старого аккаунта будут стёрты (сервер не затрагивается), затем аккаунт восстановится.';

  @override
  String get accPairCodeTitle => 'Код сопряжения для Web';

  @override
  String accPairCodeExpires(Object time) {
    return 'Действует до $time';
  }

  @override
  String get accPairCodeCopy => 'Скопировать';

  @override
  String get accPairCodeCopied => 'Код скопирован';

  @override
  String get accPairCodeRefresh => 'Обновить код';

  @override
  String get accPairCodeInvalid => 'Неверный код — создайте заново';

  @override
  String get accPairCodeExpired => 'Код истёк — обновите и повторите';

  @override
  String get accPairLocked =>
      'Слишком много попыток. Повторите через 15 минут.';

  @override
  String get accNeedFields => 'Заполните все поля (пароль от 8 символов)';

  @override
  String get accLoginTitle => 'Вход';

  @override
  String get accLoginNeedFields => 'Заполните все поля';

  @override
  String get accLoginBody => 'Введите мастер-пароль (данные QR уже получены)';

  @override
  String accResendIn(Object s) {
    return 'Повтор через $s с';
  }

  @override
  String accCodeSent(Object delivery) {
    return 'Код отправлен ($delivery)';
  }

  @override
  String get accSwitch => 'Сменить аккаунт';

  @override
  String get devicesPairCodeExpires => 'Действует до';

  @override
  String get accAddDevice => 'Добавить устройство';

  @override
  String get devicesTitle => 'Мои устройства';

  @override
  String get devicesEmpty =>
      'Сопряжённых устройств нет (вход по коду не выполнялся, либо сервер устарел)';

  @override
  String devicesLoadFail(Object e) {
    return 'Ошибка загрузки: $e';
  }

  @override
  String get devicesUnsupported =>
      'Сервер устарел — управление устройствами не поддерживается';

  @override
  String get deviceCurrent => 'текущее';

  @override
  String deviceLastUsed(Object t) {
    return 'Активность: $t';
  }

  @override
  String get deviceRevoke => 'Отозвать';

  @override
  String get deviceRevokeTitle => 'Отзыв сессии устройства';

  @override
  String get deviceRevokeBody =>
      'После отзыва синхронизация устройства остановится немедленно; при следующем выходе в сеть его локальные данные (включая фото и ключи) сотрутся автоматически и безвозвратно. Для стирания устройству нужно выйти в сеть.';

  @override
  String get deviceRevokeCurrentBody =>
      'Это текущее устройство! После отзыва синхронизация остановится, а при следующем подключении локальные данные (включая фото и ключи) сотрутся автоматически и безвозвратно. Убедитесь, что локально не осталось нужного.';

  @override
  String get deviceRevoked => 'Устройство отозвано';

  @override
  String get deviceRevokeCurrentDone =>
      'Это устройство отозвано — локальные данные сотрутся при следующем подключении; заново сопрягите для продолжения работы';

  @override
  String get syncLocked =>
      'Заблокировано — введите мастер-пароль для разблокировки и автосинхронизации';

  @override
  String get syncSessionRevoked =>
      'Сессия этого устройства отозвана удалённо — локальные данные стёрты; заново сопрягите или войдите';

  @override
  String get accRecoverTitle => 'Восстановление токена синхронизации';

  @override
  String get accRecoverBody =>
      'Через привязанную почту придёт код сопряжения; введите его и мастер-пароль (старый токен аннулируется; данные требуют мастер-пароля, влияния нет)';

  @override
  String get accRecoverSendCode => 'Отправить код';

  @override
  String get accRecoverCodeHint => 'Введите 6-значный код из письма';

  @override
  String get accRecoverCodeSent =>
      'Код отправлен (если к этой почте привязан аккаунт)';

  @override
  String get accRecoverSubmit => 'Проверить и перевыпустить';

  @override
  String get accRecoverDone =>
      'Новый токен выдан — на следующем шаге введите мастер-пароль';

  @override
  String get accEmailLoginWrongPass => 'Неверный пароль, попробуйте снова';

  @override
  String get accEmailLoginTitle => 'Вход по почте';

  @override
  String get accEmailLoginSend => 'Отправить код сопряжения';

  @override
  String get accEmailLoginBody =>
      'Введите привязанную почту — сервер отправит код сопряжения (действует 10 минут)';

  @override
  String get accEmailLoginCodeSent => 'Код отправлен на почту — проверьте ящик';

  @override
  String get accEmailLoginCodeHint => 'Код из письма (действует 10 минут)';

  @override
  String get accEmailLoginStep2Body => 'Введите код из письма и мастер-пароль';

  @override
  String get accLoginDone => 'Вход выполнен';

  @override
  String get accRecoverEntry => 'Найти токен';

  @override
  String get accSwitchBody =>
      'Локальные данные текущего аккаунта будут стёрты (сервер не затрагивается); затем настраивается новый аккаунт, его ключ восстанавливается мастер-паролем и данные подтягиваются синхронизацией.';

  @override
  String get accSwitchTokenHint =>
      'Токен аккаунта: показывается один раз при регистрации, копируется через «Код сопряжения» на старом устройстве или переносится QR-кодом миграции';

  @override
  String get accSwitchPassHint => 'Мастер-пароль этого аккаунта';

  @override
  String get accSwitchDone => 'Аккаунт переключён, шифрование восстановлено';

  @override
  String get accDelete => 'Удалить аккаунт';

  @override
  String get accDeletePassHint =>
      'Введите мастер-пароль текущего аккаунта для проверки';

  @override
  String get accDeleteWrongPass => 'Неверный мастер-пароль';

  @override
  String get accDeleteWarning =>
      'Внимание: ① ВСЕ данные аккаунта на сервере (синхронизация/фото/копии/группы) будут удалены навсегда; ② приобретённые права (тариф, срок) обнуляются без восстановления; ③ локальные данные и настройки тоже сотрутся. Удалить?';

  @override
  String get accDeleteNoConfig =>
      'Аккаунт на устройстве не настроен — удалять нечего';

  @override
  String get accDeleteDone =>
      'Аккаунт удалён; устройство возвращено к исходному состоянию';

  @override
  String get accLock => 'Заблокировать';

  @override
  String get accSignOutDone => 'Вы вышли: локальные данные устройства стёрты';

  @override
  String get wipeLocalConfirmNew =>
      'Сотрёт ВСЕ локальные данные и настройки, вернув устройство к состоянию новой установки. Данные на сервере не затрагиваются. Продолжить?';

  @override
  String get gateSwitchRecover =>
      'Восстановить токеном аккаунта (смена аккаунта)';

  @override
  String get gateSwitchRecoverHint =>
      'Есть токен аккаунта и мастер-пароль? Восстановите устройство прямо с сервера — сброс не нужен.';

  @override
  String get gateNoRecoveryHint =>
      'На устройстве нет расшифровываемого ключа (локальная коперта и серверная настройка отсутствуют) — паролем не разблокировать.';

  @override
  String get gateResetTitle => 'Сброс устройства';

  @override
  String get gateResetBody =>
      'Сотрёт все локальные данные и настройки до состояния новой установки (сервер не затрагивается). Другого выхода сейчас нет. Сбросить?';

  @override
  String get subCloudBackup => 'Облачная копия';

  @override
  String get accBadToken =>
      'Токен неверен или сервер недоступен — проверьте адрес сервера и токен аккаунта';

  @override
  String get accAdminTokenRejected =>
      'Это административный токен (SYNC_TOKEN), он не для входа в аккаунт — используйте пользовательский токен (выдаётся при регистрации/создании в консоли)';

  @override
  String get quickCaptureTxn => 'Запись';

  @override
  String get quickCaptureItem => 'Вещь';

  @override
  String get quickCaptureVault => 'В сейф';

  @override
  String get placeFavAdd => 'Добавить место';

  @override
  String get clNew => 'Новый список';

  @override
  String get shareTreeOwnerScoped => 'От владельца';

  @override
  String get quickCaptureSchedule => 'Событие';

  @override
  String get quickCaptureHealthVisit => 'Визит';

  @override
  String get quickCaptureHealthMetric => 'Показатель';

  @override
  String get quickCaptureHealthMed => 'Лекарство';

  @override
  String get quickCaptureHealthExam => 'Обследование';

  @override
  String get segBasic => 'Основное';

  @override
  String get segDetail => 'Подробности';

  @override
  String get segExtra => 'Дополнительно';

  @override
  String get segLink => 'Связи и напоминания';

  @override
  String get emptyTasksHint =>
      'После первой записи эта карточка задач исчезнет сама';

  @override
  String get importBillTask => 'Импорт счетов';

  @override
  String get accStatusTitle => 'Состояние аккаунта';

  @override
  String get accAccountManage => 'Управление аккаунтом';

  @override
  String get errAccNameEmpty => 'Название счёта обязательно';

  @override
  String get errAccKindUnknown => 'Неизвестный тип счёта';

  @override
  String get errAccCurrencyUnknown => 'Неизвестная валюта (из常用 набора)';

  @override
  String get errAccNotFound => 'Счёт не найден или удалён';

  @override
  String get errAccTransferSame => 'Счета перевода должны различаться';

  @override
  String get errAccAmountPositive => 'Сумма должна быть положительной';

  @override
  String get errAccToAmountPositive =>
      'Получаемая сумма должна быть положительной';

  @override
  String get errTxnKindInvalid => 'Тип должен быть expense|income';

  @override
  String get errTxnAmountPositiveInt =>
      'Сумма должна быть положительным целым (в копейках)';

  @override
  String get errTxnRefMissing => 'Книга/категория обязательны';

  @override
  String get errBookNameEmpty => 'Название книги обязательно';

  @override
  String get errCatNameEmpty => 'Название категории обязательно';

  @override
  String get errCatKindInvalid => 'Тип категории должен быть expense|income';

  @override
  String get errShareConflictAncestor =>
      'Запись покрыта верхней областью доступа (домен/категория) — сначала снимите верхнюю';

  @override
  String get errHibpKeyInvalid =>
      'Неверный API-ключ HIBP (проверьте подписку и ключ)';

  @override
  String get errHibpRateLimited => 'Лимит запросов HIBP — попробуйте позже';

  @override
  String errHibpQueryFailed(Object status) {
    return 'Запрос об утечках не удался (HTTP $status)';
  }

  @override
  String errHibpPasswordCheckFailed(Object status) {
    return 'Проверка пароля не удалась (HTTP $status)';
  }

  @override
  String get errHibpEmailInvalid => 'Некорректный формат почты';

  @override
  String errKitContactsRange(Object max) {
    return 'Контактов должно быть от 1 до $max';
  }

  @override
  String get errKitSlotDuplicate =>
      'Слоты контактов повторяются — исправьте и повторите';

  @override
  String get errKitConfigUnavailable =>
      'Локальная настройка недоступна (ключ заблокирован или не настроен)';

  @override
  String get errFcDirectionUnknown => 'Направление должно быть expense|income';

  @override
  String get errFcAmountPositive =>
      'Сумма должна быть положительным целым (в копейках)';

  @override
  String get errFcDateFormat => 'Дата в формате yyyy-MM-dd';

  @override
  String get errFcRepeatUnknown => 'Неизвестный повтор';

  @override
  String get errFcUntilFormat => 'Окончание повтора в формате yyyy-MM-dd';

  @override
  String get errFcUntilBeforeDate =>
      'Окончание повтора не может быть раньше даты';

  @override
  String get errFcCertaintyUnknown => 'Неизвестный уровень уверенности';

  @override
  String get trashDomainForecast => 'Прогнозы';

  @override
  String get ledgerSegBudget => 'Прогнозы';

  @override
  String get quickCaptureForecast => 'Прогноз';

  @override
  String get fcHint =>
      'Прогнозы — ориентир, реальность может отличаться; в транзакции автоматически не попадают.';

  @override
  String get fcPeriodTitle => 'Ожидается за период';

  @override
  String get fcExpectedNet => 'Ожидаемый итог';

  @override
  String get fcProjectionTitle => 'Прогноз баланса';

  @override
  String get fcScenarioConservative => 'Консервативный';

  @override
  String get fcScenarioNeutral => 'Нейтральный';

  @override
  String get fcScenarioOptimistic => 'Оптимистичный';

  @override
  String fcLowestAt(Object date, Object amount) {
    return 'Минимум $date · $amount';
  }

  @override
  String fcShortfall(Object date, Object amount) {
    return 'Прогноз дефицита $amount на $date — обязательные платежи могут пробить баланс, планируйте заранее';
  }

  @override
  String fcHorizonDays(Object n) {
    return 'Следующие $n дней';
  }

  @override
  String get fcGroupExpired => 'Истёкшие';

  @override
  String fcGroupSoonDays(Object n) {
    return 'в течение $n дней';
  }

  @override
  String get fcGroupPeriod => 'Этот период';

  @override
  String get fcGroupLater => 'Позже';

  @override
  String get fcCertaintyCommitted => 'Обязательный';

  @override
  String get fcCertaintyLikely => 'Вероятный';

  @override
  String get fcCertaintyPossible => 'Возможный';

  @override
  String get fcRepeatNone => 'Однократно';

  @override
  String get fcRepeatWeekly => 'Еженедельно';

  @override
  String get fcRepeatMonthly => 'Ежемесячно';

  @override
  String get fcRepeatQuarterly => 'Ежеквартально';

  @override
  String get fcRepeatYearly => 'Ежегодно';

  @override
  String get fcFormNew => 'Новый прогноз';

  @override
  String get fcFormEdit => 'Изменить прогноз';

  @override
  String get fcFieldAmount => 'Сумма (юани)';

  @override
  String get fcFieldCategory => 'Категория';

  @override
  String get fcCategoryUnset => 'Без категории';

  @override
  String get fcFieldExpectedDate => 'Ожидаемая дата';

  @override
  String get fcFieldRepeat => 'Повтор';

  @override
  String get fcFieldRepeatUntil => 'Повторять до';

  @override
  String get fcRepeatUntilUnset => 'Бессрочно';

  @override
  String get fcFieldCertainty => 'Уверенность';

  @override
  String get fcFieldAccount => 'Счёт';

  @override
  String get fcAccountUnset => 'Не указан';

  @override
  String get fcFieldNote => 'Заметка';

  @override
  String get fcAmountInvalid => 'Сумма должна быть положительной';

  @override
  String get fcFixedHint =>
      'Фиксированные расходы обычно ежемесячные — повтор «ежемесячно» подходит лучше всего';

  @override
  String get fcDeleteTitle => 'Удалить прогноз';

  @override
  String get fcDeleteConfirm =>
      'Попадёт в корзину, восстановить можно в любой момент.';

  @override
  String get fcDetailTitle => 'Детали прогноза';

  @override
  String get fcNextOccurrence => 'Следующий раз';

  @override
  String get fcRecordNow => 'Записать сейчас';

  @override
  String get fcRecordHint =>
      'Предзаполнит форму транзакции — запись попадёт в учёт только после подтверждения.';

  @override
  String get fcEmpty =>
      'Прогнозов нет. Нажмите «+», чтобы добавить аренду, зарплату, премию и другое.';

  @override
  String get fcPurge => 'Очистить истёкшие';

  @override
  String fcPurgeDone(Object n) {
    return 'Очищено: $n';
  }

  @override
  String get fcPurgeNone => 'Истёкших прогнозов нет';

  @override
  String get fcExpiredTag => 'Истёк (не записан)';

  @override
  String get errVisitDateFormat => 'Дата визита: yyyy-MM-dd';

  @override
  String get errVisitFollowupDateFormat => 'Дата контроля: yyyy-MM-dd';

  @override
  String get errMetricDateFormat => 'Дата измерения: yyyy-MM-dd';

  @override
  String get errMetricTypeEmpty => 'Укажите тип показателя';

  @override
  String get errMetricValueEmpty => 'Укажите значение';

  @override
  String errMedTimesCount(Object max) {
    return 'Времён приёма: 1–$max';
  }

  @override
  String get errMedTimeFormat => 'Время в формате HH:mm';

  @override
  String get errMedStartDateFormat => 'Дата начала: yyyy-MM-dd';

  @override
  String get errMedEndDateFormat => 'Дата конца: yyyy-MM-dd';

  @override
  String get errMedEndBeforeStart => 'Дата конца не раньше даты начала';

  @override
  String get errExamDateFormat => 'Дата обследования: yyyy-MM-dd';

  @override
  String get errExamKindEmpty => 'Укажите тип обследования';

  @override
  String get errItemKindEmpty => 'Укажите вид';

  @override
  String get errItemRefEmpty => 'Укажите вещь';

  @override
  String get errItemNameEmpty => 'Укажите название вещи';

  @override
  String get errItemCategoryEmpty => 'Укажите категорию';

  @override
  String get errItemQuantityMin => 'Количество должно быть ≥ 1';

  @override
  String get errItemReturnDaysMin => 'Дней пробы должно быть ≥ 1';

  @override
  String get errItemStatusEmpty => 'Укажите статус';

  @override
  String get errItemNotFound => 'Вещь не найдена или удалена';

  @override
  String get errEventTypeEmpty => 'Укажите тип события';

  @override
  String get errEventDateFormat => 'Дата: yyyy-MM-dd';

  @override
  String get errEventReturnDateFormat => 'Дата возврата: yyyy-MM-dd';

  @override
  String get errIcatNameEmpty => 'Укажите название категории';

  @override
  String get errIcatKindEmpty => 'Укажите вид';

  @override
  String get errSchTitleEmpty => 'Укажите заголовок';

  @override
  String get errSchDateFormat => 'Дата: yyyy-MM-dd';

  @override
  String get errSchTimeFormat => 'Время: HH:mm';

  @override
  String get errSchKindUnknown => 'Неизвестный тип';

  @override
  String get errSchRepeatUnknown => 'Неизвестный повтор';

  @override
  String get errVltSiteEmpty => 'Укажите название';

  @override
  String get errVltUserEmpty => 'Укажите аккаунт';

  @override
  String get errVltSecretEmpty => 'Укажите ключ/номер';

  @override
  String get errVltTypeUnknown => 'Неизвестный тип записи';

  @override
  String get errVltTotpBase32 => 'Секрет TOTP должен быть в Base32';

  @override
  String get errMkPassSet =>
      'Мастер-пароль уже задан (смените через «Сменить пароль»)';

  @override
  String get errMkPassUnset => 'Мастер-пароль ещё не задан';

  @override
  String get errMkUnavailable =>
      'Ключ недоступен — восстановите мастер-паролем';

  @override
  String get errGkInviteBad =>
      'Неверный код приглашения или повреждённая коперта';

  @override
  String get errGkEnvelopeBad =>
      'Не удалось вскрыть коперту группы (ключ не совпал или вы не получатель)';

  @override
  String get errGkContentBad => 'Содержимое коперты группы недопустимо';

  @override
  String get errCbKeyUnavailable =>
      'Ключ недоступен (сначала восстановите паролем)';

  @override
  String get errCbFormatBad => 'Формат содержимого копии не совпадает';

  @override
  String get errNetUnreachable =>
      'Не удалось связаться с сервером. Проверьте сетевое подключение и адрес сервера. Если ошибка повторяется сразу после установки приложения, разрешите ему доступ к сети в настройках системы (Мобильные данные / Локальная сеть) и повторите.';

  @override
  String get errMedNameEmpty => 'Укажите название лекарства';

  @override
  String get errMemberNameEmpty => 'Имя участника не может быть пустым';

  @override
  String get errGkPhotoFekFail =>
      'Не удалось распаковать ключ фото (ключ не совпал) — сначала восстановите ключ, затем делитесь';

  @override
  String get errSyncNotConfigured => 'Сначала настройте адрес сервера и токен';

  @override
  String get errE2eeAlreadyEnabled =>
      'E2EE уже включён на сервере — нажмите «Разблокировать мастер-паролем» и введите исходный пароль. Повторное включение создаст новый ключ, и старые данные станут нечитаемыми';

  @override
  String get errE2eeLocalDataNoEnvelope =>
      'На устройстве есть данные, зашифрованные старым ключом, но на сервере нет соответствующего конверта ключа. Повторное включение сделает их навсегда нечитаемыми. Подключитесь к исходному серверу (смена аккаунта + исходный пароль) или выберите «Очистить локальные данные»';

  @override
  String get errE2eeOtherDeviceEnabled =>
      'Другое устройство включило E2EE первым. Нажмите «Разблокировать мастер-паролем» и используйте исходный пароль — повторное включение сделает старые данные нечитаемыми';

  @override
  String get errE2eeEnvelopeMissing =>
      'На сервере нет конверта ключа (сначала включите на исходном устройстве)';

  @override
  String get errE2eeEnvelopeIncomplete =>
      'Конверт ключа сервера неполный (нет wrapped_dek)';

  @override
  String get errE2eeRecoveryUnsupported =>
      'Версия сервера не поддерживает коды восстановления — сначала обновите сервер';

  @override
  String get errE2eeRecoveryEnvelopeMissing =>
      'На сервере нет конверта кода восстановления (сначала создайте на исходном устройстве)';

  @override
  String get errE2eeRecoveryEnvelopeIncomplete =>
      'Конверт восстановления сервера неполный (нет wrapped_dek)';

  @override
  String get errE2eeNoLocalRecoveryEnvelope =>
      'На этом устройстве нет конверта восстановления';

  @override
  String get errE2eeKeyMismatchServer =>
      'Локальный ключ не совпадает с конвертом сервера, и пароль не может его расшифровать. Старый локальный ключ отключён; разблокируйте текущим мастер-паролем сервера или используйте код восстановления';

  @override
  String get errE2eePassWrong =>
      'Неверный пароль (конверт сервера также был проверен). Если недавно меняли его на другом устройстве, введите самый новый; при неудаче проверьте сеть и повторите';

  @override
  String get errE2eeLockedHint =>
      'Заблокировано — введите мастер-пароль для разблокировки и автосинхронизации';

  @override
  String get errE2eeDecryptMismatch =>
      'Ошибка расшифровки: локальный ключ не совпадает с шифротекстом сервера — на новом устройстве/после переустановки используйте «Разблокировать мастер-паролем»';

  @override
  String get errGroupKeyEnvelopeMissing =>
      'На устройстве нет конверта ключа группы — присоединитесь заново по коду приглашения';

  @override
  String errGroupMemberKeysMissing(String count) {
    return 'Отсутствуют открытые ключи личности участников ($count) — ротация прервана';
  }

  @override
  String get errGroupMemberKeysUnavailable =>
      'Не удалось получить открытые ключи участников — ротация недоступна';

  @override
  String get errGroupInviteEnvelopeMissing =>
      'В приглашении нет конверта ключа';

  @override
  String get errGroupKeyNotReady =>
      'Вы вступили в группу, но ключ группы ещё не готов';

  @override
  String get errGroupKeyUnavailable =>
      'Ключ группы недоступен — заново войдите в группу';

  @override
  String get errSubCategoryCreateFailed => 'Не удалось создать категорию';

  @override
  String get errGkInviteNoEnvelope =>
      'В приглашении нет ключевой коперты — попросите владельца создать новый код';

  @override
  String get errGkJoinKeysPending =>
      'Вы в группе, но ключ ещё не готов — повторите синхронизацию или попросите владельца о ротации и новом приглашении';

  @override
  String get errGkRotateMembersMissing =>
      'У части участников нет открытых ключей — ротация остановлена; пусть сначала завершат настройку ключей';

  @override
  String get forgetTitle => 'Самосжигающиеся заметки';

  @override
  String get forgetLocalOnly => 'Только это устройство';

  @override
  String get forgetHint => 'Запишите — сгорит в срок…';

  @override
  String get forgetAdd => 'Записать (стандартный срок)';

  @override
  String get forgetOptions => 'Параметры заметки';

  @override
  String get forgetDirectionLabel => 'Направление';

  @override
  String get forgetDirNone => 'Нет';

  @override
  String get forgetDirOut => 'Отдал(а)';

  @override
  String get forgetDirIn => 'Получил(а)';

  @override
  String get forgetAmountLabel => 'Сумма (необязательно)';

  @override
  String get forgetAmountInvalid => 'Неверный формат суммы';

  @override
  String get forgetNeedContent => 'Сначала что-нибудь напишите';

  @override
  String get forgetSave => 'Сохранить';

  @override
  String get forgetTtlLabel => 'Хранить';

  @override
  String forgetTtlDays(Object days) {
    return '$days дн.';
  }

  @override
  String get forgetTtlCustom => 'Своё';

  @override
  String forgetTtlCustomLabel(Object max) {
    return 'Дней (1–$max)';
  }

  @override
  String forgetTtlInvalid(Object max) {
    return 'Дни должны быть в пределах 1–$max';
  }

  @override
  String get forgetSaveOptions => 'Параметры сохранения';

  @override
  String get forgetEmpty => 'Ничего нет — запишите строку, она сгорит в срок';

  @override
  String get forgetBurnToday => 'Сгорит сегодня';

  @override
  String get forgetBurnTomorrow => 'Сгорит завтра';

  @override
  String forgetBurnInDays(Object days) {
    return 'Осталось $days дн.';
  }

  @override
  String get forgetBurnNow => 'Сгорает';

  @override
  String get forgetSettleTooltip => 'Закрыть (сжечь сейчас)';

  @override
  String get forgetBurned => 'Сгорело';

  @override
  String forgetAdded(Object days) {
    return 'Записано — сгорит через $days дн.';
  }

  @override
  String get vltTypePasskey => 'Ключ доступа';

  @override
  String get vltSitePasskey => 'Сайт или сервис';

  @override
  String get vltFieldRecovery => 'Коды восстановления (необязательно)';

  @override
  String get vltAuthenticator => 'Ключ хранится в';

  @override
  String get vltAuthIcloud => 'Связка ключей iCloud';

  @override
  String get vltAuthBrowser => 'Браузер или телефон';

  @override
  String get vltAuthHardware => 'Аппаратный ключ-токен';

  @override
  String get vltAuthManager => 'Менеджер паролей';

  @override
  String get vltAuthOther => 'Другое';

  @override
  String get accE2eeIgnoreBtn => 'Игнорировать старые строки (не напоминать)';

  @override
  String get placeKindName => 'Место';

  @override
  String get placeAddAction => 'Добавить место';

  @override
  String get placeEmpty =>
      'Избранных мест нет — ресторан, укромный уголок, частые точки — сохраняйте';

  @override
  String get placeGroupUngrouped => 'Без группы';

  @override
  String get placeFormAdd => 'Добавить место';

  @override
  String get placeFormEdit => 'Изменить место';

  @override
  String get placeFieldName => 'Название места';

  @override
  String get placeFieldNote => 'Заметка (необязательно)';

  @override
  String get placeFieldGroup => 'Группа (необязательно)';

  @override
  String get placeAdded => 'Сохранено в избранное';

  @override
  String get placeUpdated => 'Обновлено';

  @override
  String get placeDeleted => 'Удалено';

  @override
  String placeDeleteConfirm(Object name) {
    return 'Удалить избранное «$name»?';
  }

  @override
  String get placeDeleteImpact =>
      'Удалится только эта закладка, другие данные не затрагиваются.';

  @override
  String get clPageTitle => 'Списки дел';

  @override
  String get clCreate => 'Новый список';

  @override
  String get clPresetSection => 'Готовые списки';

  @override
  String get clMySection => 'Мои списки';

  @override
  String get clMyEmpty =>
      'Своих списков нет — сборы в поездку, чек-лист проекта… нажмите «+» справа внизу';

  @override
  String clSubtitle(Object n) {
    return '$n пунктов';
  }

  @override
  String clSubtitleRich(Object n) {
    return '$n пунктов · с пояснениями';
  }

  @override
  String get clCreateTitle => 'Новый список';

  @override
  String clEditTitle(Object t) {
    return 'Изменить «$t»';
  }

  @override
  String get clFieldTitle => 'Заголовок списка';

  @override
  String get clFieldItem => 'Пункт';

  @override
  String get clFieldDetail =>
      'Пояснение (необязательно — как делать/на что смотреть)';

  @override
  String get clAddItem => 'Добавить пункт';

  @override
  String get clEdit => 'Изменить список';

  @override
  String get clResetChecks => 'Сбросить отметки';

  @override
  String get clResetDone => 'Сброшено — можно перепроверить';

  @override
  String get clCreated => 'Список создан';

  @override
  String get clSaved => 'Список сохранён';

  @override
  String get clGone => 'Списка нет (вероятно, удалён)';

  @override
  String get clErrTitleEmpty => 'Укажите заголовок списка';

  @override
  String get clErrNoItems => 'Нужен хотя бы один пункт';

  @override
  String get placeFieldAddress => 'Адрес (необязательно)';

  @override
  String get placeFieldAddressHint =>
      'напр. ул. Чжуншань 88 (клик ведёт в навигатор)';

  @override
  String get placeFieldCoord => 'Координаты (необязательно)';

  @override
  String get placeFieldCoordHint =>
      'Вставьте ссылку «поделиться» с карты или координаты, напр. 55.7558, 37.6173';

  @override
  String get albumTitle => 'Материалы';

  @override
  String get albumEmpty =>
      'Пока ничего нет — нажмите «+» справа внизу (фото/видео/звук/файлы, сквозное шифрование)';

  @override
  String get albumAddPhoto => 'Добавить в драгоценности';

  @override
  String get albumRecStart => 'Начать запись';

  @override
  String get albumRecRunning =>
      'Идёт запись… нажмите «Стоп», чтобы сохранить в драгоценности';

  @override
  String get albumRecHint =>
      'Запись шифруется и хранится в драгоценностях (видна только на этом и синхронизированных устройствах)';

  @override
  String get albumFormatsHint =>
      'Файлы: PDF/Word/Excel/PPT/TXT/Markdown/CSV/JSON/ZIP; медиа: MP3/M4A/WAV/MP4/MOV и др.; лимит на файл 128 МБ, сквозное шифрование';

  @override
  String get attachSectionTitle => 'Вложения (E2EE)';

  @override
  String get attachOcrHint =>
      'Нажмите на фото для просмотра — распознавание текста доступно в предпросмотре';

  @override
  String get attachAddPhoto => 'Фото';

  @override
  String get attachAddVideo => 'Видео';

  @override
  String get attachAddRec => 'Голосовая запись';

  @override
  String get attachAddFile => 'Файл';

  @override
  String get attachAdd => 'Добавить вложение';

  @override
  String get attachOpen => 'Открыть';

  @override
  String attachBadType(Object ext) {
    return 'Тип .$ext не поддерживается (допустимы PDF/Office/TXT/ZIP и т.п.)';
  }

  @override
  String get attachRec => 'Запись';

  @override
  String get attachRecStop => 'Стоп';

  @override
  String get attachMicDenied =>
      'Нет доступа к микрофону (разрешите в настройках системы и повторите)';

  @override
  String get attachVideo => 'Видео';

  @override
  String get attachTooLarge =>
      'Файл больше 128 МБ (возьмите короче или сожмите)';

  @override
  String get videoSourceTitle => 'Источник видео';

  @override
  String get videoSourceRecord => 'Снять';

  @override
  String get videoSourceFromGallery => 'Из галереи';

  @override
  String get videoSourceFilter => 'Видеофайлы';

  @override
  String mapOpenIn(Object a) {
    return 'Открыть «$a» на карте';
  }

  @override
  String get mapOpenFailed =>
      'Не удалось открыть карту (нет установленного приложения?)';

  @override
  String get mapAmap => 'Gaode Maps';

  @override
  String get mapBaidu => 'Baidu Maps';

  @override
  String get mapApple => 'Apple Maps';

  @override
  String get mapGoogle => 'Google Maps';

  @override
  String get notifyTapStopBell =>
      'Нажмите на уведомление, чтобы остановить звонок';

  @override
  String get rebootHintTitle => 'О напоминаниях после перезагрузки';

  @override
  String get rebootHintBody =>
      'Некоторые системы (например Xiaomi/Redmi) по умолчанию запрещают автозапуск приложений — после перезагрузки напоминания могут не звонить. Разрешите автозапуск в настройках, и всё восстановится. Без этого тоже работает, пока телефон не перезагружался. Решение за вами.';

  @override
  String get clCopy => 'Скопировать список';

  @override
  String get clCopied => 'Скопировано в «Мои списки» — можно переименовать';

  @override
  String get clCopySuffix => '(копия)';

  @override
  String get clExpandAll => 'Развернуть всё';

  @override
  String get clCollapseAll => 'Свернуть всё';

  @override
  String get clResetPreset => 'Сбросить к заводскому';

  @override
  String get clResetPresetConfirm =>
      'Сбросится только этот список: заголовок и пункты вернутся к заводским, текущие отметки и ваши правки пропадут.';

  @override
  String get overviewIncomeStructure => 'Структура доходов';

  @override
  String get overviewExpenseLayers => 'Слои расходов';

  @override
  String get overviewFixedExpense => 'Фиксированные';

  @override
  String get overviewVariableExpense => 'Переменные';

  @override
  String get overviewFixedTag => 'постоянные';

  @override
  String get overviewTrend => 'Тренд';

  @override
  String get overviewCashFlow => 'Денежный поток';

  @override
  String get overviewNetWorth => 'Чистые активы';

  @override
  String get accountsAssets => 'Активы';

  @override
  String get accountsLiabilities => 'Обязательства';

  @override
  String get kindCounterparty => 'Контрагент';

  @override
  String get ledgerSegOverview => 'Обзор';

  @override
  String get ledgerSegDetail => 'Детали';

  @override
  String get ledgerSegAccounts => 'Счета';

  @override
  String get filterBooks => 'Книги';

  @override
  String get filterAccounts => 'Счета';

  @override
  String get filterPeriodWeek => 'неделя';

  @override
  String get filterPeriodMonth => 'месяц';

  @override
  String get filterPeriodQuarter => 'квартал';

  @override
  String get filterPeriodYear => 'год';

  @override
  String get bookHidden => 'скрыта';

  @override
  String get bookShow => 'Показать';

  @override
  String get bookHide => 'Скрыть';

  @override
  String get accHidden => 'скрыт';

  @override
  String get accShow => 'Показать';

  @override
  String get accHide => 'Скрыть';

  @override
  String get bookClosed => 'закрыта';

  @override
  String get prefWeekStart => 'Начало недели';

  @override
  String get prefWeekStartMon => 'понедельник';

  @override
  String get prefWeekStartSun => 'воскресенье';

  @override
  String get admCancel => 'Отмена';

  @override
  String get admCopy => 'Скопировать';

  @override
  String get admOk => 'ОК';

  @override
  String get admUserEmail => 'Почта';

  @override
  String get formDiscardChangesHint =>
      'Форма не сохранена — закрыть и потерять изменения?';

  @override
  String get formDiscardChangesConfirm => 'Отбросить изменения';

  @override
  String get categoryTier1 => 'Категория';

  @override
  String get hierarchyCardTitle => 'Распределение по потребностям';

  @override
  String get categoryTier2 => 'Подкатегория (необязательно)';

  @override
  String get categoryTier2None => 'Только первый уровень';

  @override
  String get regConfiguring => 'Настройка сквозного шифрования…';

  @override
  String get accStatusTierExpiry => 'Срок действия';

  @override
  String get entTierNoExpiry => 'Бессрочно';

  @override
  String get loginProgress => 'Вход…';

  @override
  String syncProgressBanner(Object count) {
    return 'Синхронизация данных… (получено $count строк)';
  }

  @override
  String get helpDataCollectionTitle => 'Список собираемых данных';

  @override
  String get helpDataSharingTitle => 'Список передаваемых третьим лицам';

  @override
  String get helpPermissionsTitle => 'Разрешения системы';

  @override
  String get helpDisclaimerTitle => 'Отказ от ответственности';

  @override
  String get helpDcCollectGroup => 'Мы собираем';

  @override
  String get helpDcNotCollectGroup => 'Мы не собираем';

  @override
  String get helpDcLogsGroup => 'Журналы (хранятся 30 дней)';

  @override
  String get helpDcRowEmail => 'Адрес почты';

  @override
  String get helpDcRowEmailP =>
      'Регистрация, вход, восстановление, уведомления';

  @override
  String get helpDcRowUsage => 'Использование (байты/строки)';

  @override
  String get helpDcRowUsageP => 'Управление квотой и показ расхода';

  @override
  String get helpDcRowActive => 'Время последней активности';

  @override
  String get helpDcRowActiveP => 'Работа сервиса, расчёт периодов ожидания';

  @override
  String get helpDcRowDevice => 'Платформа и имя устройства';

  @override
  String get helpDcRowDeviceP =>
      'Управление устройствами (список «Мои устройства»)';

  @override
  String get helpDcRowProfile => 'Ник и аватар';

  @override
  String get helpDcRowProfileP =>
      'Взаимное узнавание в семейном доступе (хранится зашифрованным)';

  @override
  String get helpDcRowOcr => 'Отзыв о качестве распознавания';

  @override
  String get helpDcRowOcrP =>
      'Только когда вы сами отправляете письмо обратной связи — вложенные документы используются только для улучшения распознавания';

  @override
  String get helpDcNoContent => 'Содержимое данных';

  @override
  String get helpDcNoContentP =>
      'Сквозное шифрование — серверу недоступно технически';

  @override
  String get helpDcNoContacts => 'Контакты / геолокация / фото';

  @override
  String get helpDcNoContactsP => 'Не собираем и не передаём';

  @override
  String get helpDcNoTrackers => 'Рекламные идентификаторы / ID устройства';

  @override
  String get helpDcNoTrackersP => 'Не собираем';

  @override
  String get helpDcNoBehavior => 'Поведенческие данные / клики';

  @override
  String get helpDcNoBehaviorP =>
      'Не собираем; сторонняя аналитика отсутствует';

  @override
  String get helpDcRowLog => 'IP и путь запроса';

  @override
  String get helpDcRowLogP =>
      'Только для устранения неполадок; авто-удаление через 30 дней';

  @override
  String get helpDcRequired => 'необходимо';

  @override
  String get helpDcOptional => 'по желанию';

  @override
  String get helpDcFooter =>
      'Перечень составлен по ст. 17 Закона КНР о защите персональных данных; подробности — в «Политике приватности».';

  @override
  String get helpDsIntro =>
      'Кроме перечисленных случаев мы никому не передаём ваши данные.';

  @override
  String get helpDsMail => 'Почтовая рассылка (Alibaba Cloud)';

  @override
  String get helpDsMailP =>
      'Отправка кодов регистрации, входа и уведомлений; передаётся только адрес получателя. Провайдер — Alibaba Cloud DirectMail.';

  @override
  String get helpDsPay => 'Платёжные провайдеры (Apple / Google / Paddle)';

  @override
  String get helpDsPayP =>
      'Обработка подписок; передаются сведения о заказе (без содержимого данных). Оплату проводит провайдер напрямую, мы не храним платёжные реквизиты.';

  @override
  String get helpDsNoSell => 'Не продаём третьим лицам';

  @override
  String get helpDsNoSellP =>
      'Мы не продаём и не перепродаём ваши персональные данные.';

  @override
  String get helpDsNoAds => 'Не для рекламы';

  @override
  String get helpDsNoAdsP =>
      'Без рекламы, аналитики третьих сторон и слежки за поведением.';

  @override
  String get helpDsNoTrain => 'Не для обучения ИИ';

  @override
  String get helpDsNoTrainP =>
      'Содержимое зашифровано — технически недоступно нам, а значит не может попасть в обучающие данные.';

  @override
  String get helpPermCamera => 'Камера (съёмка)';

  @override
  String get helpPermCameraP =>
      'Для съёмки фото-вложений по вашему запросу; в фоне не используется.';

  @override
  String get helpPermPhotos => 'Фото (выбор)';

  @override
  String get helpPermPhotosP =>
      'Используется при добавлении фото-вложений — только выбранные вами фото, без полного сканирования.';

  @override
  String get helpPermNotif => 'Уведомления (расписание/лекарства)';

  @override
  String get helpPermNotifP =>
      'Локальные напоминания на устройстве — без сетевого обмена.';

  @override
  String get helpPermNetwork => 'Сеть (синхронизация данных)';

  @override
  String get helpPermNetworkP =>
      'Связь с облачным сервером синхронизации — для E2EE-синхронизации и копий.';

  @override
  String get helpPermBiometric => 'Биометрия (Face ID / отпечаток)';

  @override
  String get helpPermBiometricP =>
      'Только вызов системной биометрии для проверки (приложение не собирает и не хранит отпечатки или лица, получает лишь результат «да/нет»); ключ разблокировки лежит в системном защищённом хранилище.';

  @override
  String get helpPermFooter =>
      'Это все запрашиваемые приложением разрешения. Мы не просим: контакты, фоновую геолокацию, чтение буфера в фоне.';

  @override
  String get helpDiscHealth => 'Медицинская запись';

  @override
  String get helpDiscHealthP =>
      'Функции здоровья лишь записывают, напоминают и архивируют визиты, лекарства и результаты — без медицинских советов, диагностики или лечения. По вопросам здоровья обращайтесь к лицензированному врачу.';

  @override
  String get helpDiscSecurity => 'Безопасность данных';

  @override
  String get helpDiscSecurityP =>
      'Данные защищены сквозным шифрованием. Храните мастер-пароль и код восстановления надёжно — при утрате серверные данные не восстановить. Регулярно выгружайте копии в локальное защищённое хранилище.';

  @override
  String get helpDiscAvail => 'Доступность сервиса';

  @override
  String get helpDiscAvailP =>
      'Данные по умолчанию живут на устройстве; сбой облака не мешает записи и просмотру. Ответственность за простой ограничена платами за предыдущие 12 месяцев.';

  @override
  String get helpDiscUser => 'Ответственность пользователя';

  @override
  String get helpDiscUserP =>
      'Вы отвечаете за достоверность введённых данных; запрещается хранить незаконный контент.';

  @override
  String get helpDiscScope => 'Границы отказа от ответственности';

  @override
  String get helpDiscScopeP =>
      'В пределах, допускаемых законом, приложение не отвечает за косвенные убытки и упущенную выгоду; потеря данных из-за забытого пароля — свойство сквозного шифрования и возмещению не подлежит.';

  @override
  String get helpDocBackupTitle => 'Резервные копии и экспорт';

  @override
  String get helpDocBackupBody =>
      'Все данные в любой момент выгружаются в JSON/CSV на устройстве. Облачные данные зашифрованы сквозным образом и сервером не читаются; файлы экспорта не шифруются — храните их в надёжном месте.';

  @override
  String get helpDocSubTitle => 'Подписка и квота';

  @override
  String get helpDocSubBody =>
      'Все данные по умолчанию на устройстве — приложение работает из коробки; облачная синхронизация и копии входят в托管 подписку с тарифами ёмкости. Текущий тариф и расход — в «Управление → Подписка».';

  @override
  String storageRowsCountN(Object n) {
    return 'записей: $n';
  }

  @override
  String get consentGateTitle => 'Добро пожаловать в Abscondix';

  @override
  String get consentGatePrivacy => 'Главное о приватности';

  @override
  String get consentGateP1 =>
      'Мы собираем только почту (для регистрации) и метаданные использования — содержимое ваших данных шифруется на устройстве и сервером не читается';

  @override
  String get consentGateP2 =>
      'Без рекламы, слежки, сторонней аналитики и продажи данных';

  @override
  String get consentGateP3 =>
      'В приложении есть медкарта (чувствительные персональные данные — при первом использовании запрашивается отдельное согласие)';

  @override
  String get consentGateWarn => 'Важно';

  @override
  String get consentGateWarnBody =>
      'Мастер-пароль и 12-словный код восстановления существуют только у вас — при утрате облачные данные не восстановить (свойство E2EE). Обязательно сохраните код восстановления.';

  @override
  String get consentGatePrivacyLink => 'Полная политика приватности';

  @override
  String get consentGateTermsLink => 'Пользовательское соглашение';

  @override
  String get consentGateAgree => 'Согласен, продолжить';

  @override
  String get consentGateDisagree => 'Не согласен';

  @override
  String get consentGateDisagreeTitle => 'Для использования нужно согласие';

  @override
  String get consentGateDisagreeBody =>
      'Abscondix требует вашего согласия с политикой приватности и соглашением. Их можно перечитать в любой момент в «Справке».';

  @override
  String get consentGateDisagreeRetry => 'Перечитать';

  @override
  String get consentGateExit => 'Выйти из приложения';

  @override
  String get regConsentLabel =>
      'Я прочитал(а) и принимаю Пользовательское соглашение и Политику приватности, понимаю, что при сквозном шифровании утрата мастер-пароля делает облачные данные невосстановимыми';

  @override
  String get healthConsentBarHint =>
      'Данные здоровья — чувствительные персональные данные; хранятся только на устройствах и в шифрованном облаке. Все записи можно удалить в любой момент.';

  @override
  String get healthConsentBarExpand => 'Показать полностью';

  @override
  String get regConsentRequired =>
      'Сначала отметьте согласие с соглашением и политикой';

  @override
  String get fbEmailIntro =>
      'Проблема или предложение? Напишите нам. Почта не зависит от нашего сервера и работает даже при сбоях.';

  @override
  String get fbOpenMail => 'Открыть почтовое приложение';

  @override
  String get fbCopyAddress => 'Скопировать адрес';

  @override
  String get fbCopied => 'Скопировано — вставьте в почтовое приложение';

  @override
  String get fbEmailNote =>
      'Письмо не проходит через наши серверы. Скриншоты прикрепите прямо в почте.';

  @override
  String get fbMailSubject => 'Обратная связь Abscondix';

  @override
  String get diagLogTile => 'Экспорт журнала диагностики';

  @override
  String get diagLogIntro =>
      'Журналы диагностики содержат только техническую информацию (ошибки, трассировки стека, имена модулей и метки времени) — никаких ваших данных. Хранятся локально 30 дней. Приложите экспортированный файл к письму обратной связи, чтобы помочь нам диагностировать проблему.';

  @override
  String get diagLogConfirm => 'Экспортировать';

  @override
  String get diagLogEmpty => 'Пока нет журналов для экспорта';

  @override
  String diagLogDone(String where) {
    return 'Журнал диагностики экспортирован: $where';
  }

  @override
  String get diagLogWhereShared =>
      'панель «Поделиться» (место, выбранное при сохранении в Файлы на iOS)';

  @override
  String get diagLogWhereDownload =>
      'загрузка браузера (папка «Загрузки» по умолчанию)';

  @override
  String diagLogFailed(String error) {
    return 'Ошибка экспорта: $error';
  }

  @override
  String fbMailBody(String version, String platform, String language) {
    return 'Опишите проблему или предложение:\n\n\n——\nВерсия: $version\nПлатформа: $platform\nЯзык: $language';
  }

  @override
  String entValidityLabel(String value) {
    return 'Срок: $value';
  }

  @override
  String get entValidityPermanent => 'Бессрочно';

  @override
  String entValidityUntil(String date) {
    return 'До $date';
  }
}
