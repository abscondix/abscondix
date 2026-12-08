// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Abscondix';

  @override
  String get navLedger => 'Cuentas';

  @override
  String get navItems => 'Objetos';

  @override
  String get vltEmpty => 'Aún no hay credenciales guardadas';

  @override
  String get vltSharedBadge => 'Compartido por la familia';

  @override
  String get vltSharedReadonly =>
      'Las entradas compartidas por la familia son de solo lectura; copiar funciona. Las ediciones las hace el propietario (gestiona en Compartición familiar)';

  @override
  String sharedBadgeN(Object n, Object name) {
    return '$name +$n';
  }

  @override
  String get sharedBadgeOwner => 'por ';

  @override
  String get loadingCategories => 'Cargando categorías…';

  @override
  String get shareTreeMemberHint =>
      'Los elementos marcados como «Compartido por el propietario» son el ámbito compartido del propietario del grupo (para todo el grupo); abajo puedes marcar tu propio contenido para compartirlo';

  @override
  String get shareTreeReadOnlyHint =>
      'Miembro de solo lectura: puedes ver los ámbitos compartidos pero no cambiarlos';

  @override
  String shareScopeBulkOnTitle(Object name) {
    return 'Compartir «$name»';
  }

  @override
  String get shareScopeBulkOnConfirm =>
      'Todo el contenido existente y las adiciones futuras de este ámbito se compartirán con el grupo. ¿Continuar?';

  @override
  String shareScopeBulkOffTitle(Object name) {
    return 'Dejar de compartir «$name»';
  }

  @override
  String get shareScopeBulkOffConfirm =>
      'Todo el contenido de este ámbito se eliminará del grupo. ¿Continuar?';

  @override
  String get vltAdd => 'Añadir credencial';

  @override
  String get vltEdit => 'Editar credencial';

  @override
  String get vltSite => 'Sitio (p. ej. alguna tienda)';

  @override
  String get vltUsername => 'Usuario';

  @override
  String get vltPassword => 'Contraseña';

  @override
  String get vltTypePassword => 'Contraseña';

  @override
  String get vltTypeIdCard => 'Documento de identidad';

  @override
  String get vltTypeTotp => '2FA';

  @override
  String get vltTypeBankCard => 'Tarjeta bancaria';

  @override
  String get vltTypeSshKey => 'Clave SSH';

  @override
  String get vltSiteIdCard => 'Nombre del documento (p. ej. pasaporte)';

  @override
  String get vltSiteTotp => 'Servicio';

  @override
  String get vltSiteBankCard => 'Banco';

  @override
  String get vltSiteSshKey => 'Uso/host';

  @override
  String get vltUserHolder => 'Nombre/titular';

  @override
  String get vltUserSsh => 'Usuario';

  @override
  String get vltFieldNumber => 'Número de documento';

  @override
  String get vltFieldTotpSecret => 'Secreto TOTP (Base32)';

  @override
  String get vltFieldCardNo => 'Número de tarjeta';

  @override
  String get vltFieldPrivateKey => 'Clave privada';

  @override
  String get vltValidUntil => 'Válido hasta';

  @override
  String get vltIssuer => 'Emisor';

  @override
  String get vltCardType => 'Tipo de tarjeta (débito/crédito)';

  @override
  String get vltUrl => 'URL';

  @override
  String get vltNote => 'Nota (opcional)';

  @override
  String get vltGenerate => 'Generar';

  @override
  String get vltCheckOne => 'Comprobar filtración';

  @override
  String get vltCheckAll => 'Comprobar todas';

  @override
  String get vltCheckNone => 'No hay contraseñas que comprobar';

  @override
  String get vltSafe => 'No aparece en filtraciones conocidas';

  @override
  String get vltCopy => 'Copiar contraseña';

  @override
  String get vltSaved => 'Credencial guardada';

  @override
  String get vltUpdated => 'Actualizada';

  @override
  String get vltLockedHint => 'Bóveda bloqueada — introduce la frase maestra';

  @override
  String get vltPlainWarning =>
      'E2EE apagado: contraseñas en texto claro en este dispositivo. Activa E2EE en Administrar.';

  @override
  String vltPwnedCount(Object n) {
    return '¡$n contraseña(s) aparecen en filtraciones!';
  }

  @override
  String vltPwned(Object n) {
    return 'Comprometida ($n apariciones)';
  }

  @override
  String vltCopied(Object s) {
    return 'Copiada — el portapapeles se limpia en ${s}s';
  }

  @override
  String get vltTotpWaitSecret =>
      'Introduce un secreto válido para ver el código en vivo';

  @override
  String get vltTotpCopied => 'Copiado';

  @override
  String get vltHealthEntry => 'Chequeo de la bóveda';

  @override
  String vltHealthProgress(Object n, Object m) {
    return 'Comprobando $n/$m…';
  }

  @override
  String vltCheckNetFail(Object n) {
    return '$n comprobaciones fallidas (red)';
  }

  @override
  String get schEmpty => 'Sin eventos';

  @override
  String get schAdd => 'Añadir';

  @override
  String get schEdit => 'Editar evento';

  @override
  String get schTitle => 'Título';

  @override
  String get schTitleRequired => 'El título no puede estar vacío';

  @override
  String get schNote => 'Nota (opcional)';

  @override
  String get schKind => 'Tipo';

  @override
  String get schKindTodo => 'Tarea';

  @override
  String get schKindEvent => 'Evento';

  @override
  String get schKindAnniversary => 'Aniversario';

  @override
  String get schRepeat => 'Repetir';

  @override
  String get schRepeatLabel => 'Se repite';

  @override
  String get schRepNone => 'Nunca';

  @override
  String get schRepDaily => 'Diario';

  @override
  String get schRepWeekly => 'Semanal';

  @override
  String get schRepMonthly => 'Mensual';

  @override
  String get schRepYearly => 'Anual';

  @override
  String get schRemind => 'Recordar (en la app)';

  @override
  String get schRemindOff => 'Apagado';

  @override
  String schRemindAt(Object m) {
    return '$m min antes';
  }

  @override
  String get schOverdue => 'Vencido';

  @override
  String get schToday => 'Hoy';

  @override
  String get schUpcoming => 'Próximo';

  @override
  String get schDone => 'Hecho';

  @override
  String get schAllDay => 'Todo el día';

  @override
  String schDatePick(Object d) {
    return 'Fecha $d';
  }

  @override
  String schCountdown(Object d, Object h, Object m) {
    return 'en ${d}d ${h}h ${m}m';
  }

  @override
  String schCountdownHm(Object h, Object m) {
    return 'en ${h}h ${m}m';
  }

  @override
  String schCountdownM(Object m) {
    return 'en ${m}m';
  }

  @override
  String schRemindTooClose(Object m) {
    return 'La hora del recordatorio ya pasó o está demasiado cerca (margen $m min) — sin recordatorio';
  }

  @override
  String get schNotifyFail =>
      'No se pudo programar el recordatorio (revisa permisos de notificación/alarma)';

  @override
  String monthShort(Object m) {
    return '$m';
  }

  @override
  String schStartsAt(Object time) {
    return 'empieza a las $time';
  }

  @override
  String schStartsAtDay(Object date) {
    return 'el $date (todo el día)';
  }

  @override
  String get navSchedule => 'Agenda';

  @override
  String get navVault => 'Bóveda';

  @override
  String get privacyFirstAsk =>
      '¿Hacer una autoevaluación de privacidad de un minuto? (Administrar → Defensa de privacidad)';

  @override
  String get privacyFirstAskGo => 'Hacerla';

  @override
  String get privacyFirstAskLater => 'Más tarde';

  @override
  String get navManage => 'Ajustes';

  @override
  String get navHealth => 'Salud';

  @override
  String get navDashboard => 'Resumen';

  @override
  String get navToday => 'Agenda';

  @override
  String get cmdPaletteHint => 'Buscar registros… (Ctrl+K)';

  @override
  String get cmdActionsHeader => 'Comandos';

  @override
  String get cmdRecordsHeader => 'Registros';

  @override
  String get cmdNoResult => 'Sin coincidencias';

  @override
  String get cmdGoPrivacy => 'Datos y seguridad';

  @override
  String get cmdGoSovereignty =>
      'Soberanía de datos (exportar/transferir/papelera)';

  @override
  String get cmdGoCategory => 'Centro de categorías';

  @override
  String get paletteJumpGroup => 'Ir a';

  @override
  String get paletteDomainSub => 'dominio';

  @override
  String get paletteSettingsSub => 'ajustes';

  @override
  String get insightEnable => 'Tarjetas de análisis';

  @override
  String get insightEnableDesc =>
      'Motor de reglas local (los datos nunca salen de este dispositivo); apagado por defecto — al encender, los hallazgos aparecen en la página de resumen';

  @override
  String get insightParamDeficit => 'Meses seguidos en déficit';

  @override
  String get insightParamShare => '% de una sola categoría';

  @override
  String get insightParamPile => 'Agenda vencida acumulada';

  @override
  String get insightParamMeds => 'Medicación terminando en días';

  @override
  String get insightSaved => 'Guardado y aplicado';

  @override
  String get insightParamsTitle => 'Parámetros de análisis';

  @override
  String insRuleDeficit(Object n, Object cur) {
    return '$cur lleva $n meses seguidos en déficit — revisa tu estructura de gastos';
  }

  @override
  String insRuleShare(Object cat, Object share) {
    return '「$cat」 ocupa el $share% del gasto de este mes — bastante concentrado';
  }

  @override
  String insRuleWarranty(Object n) {
    return '$n objeto(s) con garantía a punto de caducar — planifica';
  }

  @override
  String insRuleBorrow(Object n) {
    return '$n objeto(s) prestados con devolución vencida o próxima';
  }

  @override
  String insRulePile(Object n) {
    return '$n agenda(s) vencida(s) — limpia o reprograma';
  }

  @override
  String insRuleMeds(Object n, Object days) {
    return '$n plan(es) de medicación que terminan en $days días';
  }

  @override
  String get accountsSectionTitle => 'Cuentas del libro';

  @override
  String get sectionBooks => 'Libros';

  @override
  String get newBook => 'Nuevo libro';

  @override
  String get newBookHint => 'p. ej. Reembolsos, Viajes';

  @override
  String get sectionCategories => 'Categorías';

  @override
  String get kindExpense => 'Gasto';

  @override
  String get kindIncome => 'Ingreso';

  @override
  String categoryWithKind(Object name, Object kind) {
    return '$name ($kind)';
  }

  @override
  String addSubOf(Object name) {
    return 'Añadir subcategoría de «$name»';
  }

  @override
  String newSubUnder(Object name) {
    return 'Añadir subcategoría bajo «$name»';
  }

  @override
  String get newTopCategory => 'Nueva categoría de primer nivel';

  @override
  String get categoryNameHint => 'Nombre de categoría';

  @override
  String get nameHint => 'Nombre';

  @override
  String get renameCategory => 'Renombrar categoría';

  @override
  String get rename => 'Renombrar';

  @override
  String get bookDeleteEntry => 'Eliminar libro';

  @override
  String get bookDeleteConfirm =>
      '¿Eliminar este libro? Sus transacciones se conservan (visibles en «Todos»); el libro se puede restaurar desde la papelera.';

  @override
  String get disableKeepHistory => 'Desactivar (historial se conserva)';

  @override
  String get cancel => 'Cancelar';

  @override
  String get confirm => 'Aceptar';

  @override
  String get done => 'Hecho';

  @override
  String get next => 'Siguiente';

  @override
  String get retry => 'Reintentar';

  @override
  String get exportTitle => 'Exportar datos';

  @override
  String get exportEntry => 'Exportar datos';

  @override
  String get exportEntrySub =>
      'Copia completa JSON / CSV del libro, totalmente sin conexión';

  @override
  String get exportAuditEntry => 'Auditoría de exportación';

  @override
  String get exportAuditEntrySub =>
      'Registro local de los datos que salen de este dispositivo';

  @override
  String get exportStepRange => '1. Ámbito';

  @override
  String get exportDomainLedger => 'Contabilidad';

  @override
  String get exportDomainLedgerSub =>
      'Libros, categorías y todas las transacciones (incl. traspasos/ajustes)';

  @override
  String get exportDomainItems => 'Objetos';

  @override
  String get exportDomainItemsSub => 'Objetos, eventos y categorías de objetos';

  @override
  String get exportDomainAccounts => 'Cuentas';

  @override
  String get exportDomainSchedule => 'Agenda';

  @override
  String get exportDomainHealth => 'Salud';

  @override
  String get exportDomainVault => 'Bóveda';

  @override
  String get exportDomainVaultSub =>
      'Las credenciales son sensibles: se exportan en texto claro; guarda bien el archivo';

  @override
  String get exportDomainChecklists => 'Listas';

  @override
  String get exportDomainPlaceFavs => 'Sitios favoritos';

  @override
  String get exportDomainNotes => 'Notas rápidas';

  @override
  String get exportDomainAlbum => 'Álbum';

  @override
  String get exportPackModeTitle => 'Contenido del paquete';

  @override
  String get exportPackModeFull => 'Paquete completo (recomendado)';

  @override
  String get exportPackModeFullSub =>
      'Datos + archivos de fotos/adjuntos, con un informe legible sin conexión dentro del zip';

  @override
  String get exportPackModeDataOnly => 'Solo datos';

  @override
  String get exportPackModeDataOnlySub =>
      'Solo filas, sin fotos ni adjuntos (más pequeño)';

  @override
  String get exportVaultConfirmTitle => '¿Exportar la bóveda?';

  @override
  String get exportVaultConfirmBody =>
      'Las credenciales de la bóveda se exportan en texto claro: cualquiera con el archivo puede leerlas. ¿Incluirlas?';

  @override
  String get exportXlsxDomainNote =>
      'Excel solo admite contabilidad y objetos; los demás ámbitos se omitirán';

  @override
  String get exportXlsxNoDomain =>
      'Excel solo admite contabilidad y objetos — selecciona al menos uno';

  @override
  String get exportTimeRange => 'Rango de fechas';

  @override
  String get exportAllTime => 'Todo el tiempo';

  @override
  String get exportCustomRange => 'Rango personalizado';

  @override
  String get exportRangeLedgerOnly =>
      'El filtro de fechas se aplica solo a las transacciones del libro';

  @override
  String get exportRangeRequired => 'Elige primero un rango de fechas';

  @override
  String get exportFrom => 'Desde';

  @override
  String get exportTo => 'Hasta';

  @override
  String get exportStepFormat => '2. Formato';

  @override
  String get exportFormatJson => 'Paquete de datos (zip, copia completa)';

  @override
  String get exportFormatJsonSub =>
      'Datos + fotos/adjuntos y un informe legible; restaurable por completo en Importar';

  @override
  String get exportFormatCsv => 'CSV (portátil, contabilidad)';

  @override
  String get exportFormatCsvSub =>
      'Filas de ingresos/gastos, legibles por el importador de facturas';

  @override
  String get exportCsvLedgerOnly =>
      'El CSV exporta solo contabilidad (traspasos/ajustes como filas sin cómputo)';

  @override
  String get exportFormatXlsx => 'Excel completo (.xlsx)';

  @override
  String get exportFormatXlsxSub =>
      'Un archivo, varias hojas: libro/libros/categorías/cuentas/objetos — legible y reimportable';

  @override
  String get exportXlsxRangeNote =>
      'El rango de fechas se aplica solo a la hoja del libro; las demás hojas siempre completas.';

  @override
  String exportRangePrecisionNote(Object tz) {
    return 'Precisión de segundos, interpretado en tu zona horaria local ($tz)';
  }

  @override
  String get exportDeleteOne => 'Eliminar este registro';

  @override
  String get backupFileLabel => 'Copia de Abscondix (json/xlsx)';

  @override
  String get importBackupTab => 'Importar copia de Abscondix';

  @override
  String get importExternalTab => 'Importar facturas externas';

  @override
  String get importZipTitle => 'Paquete de datos de Abscondix (zip)';

  @override
  String get importZipModeFull => 'Paquete completo';

  @override
  String get importZipModeDataOnly => 'Solo datos';

  @override
  String importZipDomainsN(int n) {
    return '$n ámbitos';
  }

  @override
  String importZipFilesN(int n) {
    return '$n adjuntos';
  }

  @override
  String get importZipAllNote =>
      'Restaura todos los ámbitos del paquete (semántica de fusión: solo inserta o actualiza, nunca borra datos locales).';

  @override
  String get pickBackupFile => 'Elegir archivo de copia (.zip / .json / .xlsx)';

  @override
  String get pickBackupHint =>
      'Paquete de datos (zip) / JSON / Excel desde Administrar → Exportar datos. Elige primero el archivo y luego qué restaurar.';

  @override
  String get importPickDomains => 'Elige qué importar';

  @override
  String get domainLedgerSubJ =>
      'Libros, categorías, todas las transacciones (incl. traspasos/ajustes)';

  @override
  String get domainLedgerSubX =>
      'Libros, categorías + hoja contable (las transacciones pasan por previsualización)';

  @override
  String get importApply => 'Iniciar restauración';

  @override
  String get importBackupNote =>
      'Semántica de fusión: las filas homónimas se resuelven por el updated_at más reciente; no se borra nada existente.';

  @override
  String get externalOnlyLedger =>
      'Las fuentes externas solo admiten facturas del libro (usa la copia de Abscondix para objetos/cuentas)';

  @override
  String get xlsxLedgerSheetBad =>
      'Hoja contable irreconocible (cabecera incompleta)';

  @override
  String xlsxMergedSummary(Object merged, Object skipped) {
    return 'Objetos/cuentas/libros/categorías fusionados: $merged escritos, $skipped sin cambios';
  }

  @override
  String get fbTitle => 'Reportar error / Comentarios';

  @override
  String get helpDocs => 'Documentación';

  @override
  String get apkDlTitle => 'Descargar APK';

  @override
  String get apkDlQrHint => 'Escanea con otro dispositivo para descargar';

  @override
  String get helpCheckUpdate => 'Actualizar / Descargar APK';

  @override
  String get helpFeedback => 'Reportar error / comentario';

  @override
  String get helpAbout => 'Acerca de';

  @override
  String get helpPrivacy => 'Política de privacidad';

  @override
  String get termsTitle => 'Términos del servicio';

  @override
  String get termsSec1Title => '1. Naturaleza del servicio';

  @override
  String get termsSec1Body =>
      'Abscondix ofrece herramientas de registro personal y familiar para contabilidad, inventario, salud y más. Tus datos permanecen en tu dispositivo por defecto; al activar la sincronización, se suben cifrados de extremo a extremo al servidor al que te conectas, sin que este pueda descifrarlos.';

  @override
  String get termsSec2Title => '2. Cuenta y seguridad';

  @override
  String get termsSec2Body =>
      'Las cuentas se registran con correo electrónico. La contraseña maestra es la única llave de tus datos: nunca sale del dispositivo y no podemos recuperarla. Si la pierdes sin un código de recuperación utilizable, tus datos cifrados no podrán recuperarse — es el resultado del cifrado de extremo a extremo. Guarda la contraseña y los códigos de recuperación con cuidado.';

  @override
  String get termsSec3Title => '3. Tu conducta';

  @override
  String get termsSec3Body =>
      'Te comprometes a usar el servicio legalmente y a no almacenar ni difundir información ilícita. Eres responsable del contenido que almacenas y de su legalidad; la app es una herramienta de registro.';

  @override
  String get termsSec4Title => '4. Propiedad intelectual';

  @override
  String get termsSec4Body =>
      'El software y los derechos relacionados pertenecen al desarrollador. Las partes de código abierto siguen sus respectivas licencias. El contenido que almacenas es tuyo; no reclamamos ningún derecho sobre él.';

  @override
  String get termsSec5Title => '5. Datos y copias de seguridad';

  @override
  String get termsSec5Body =>
      'Tus datos te pertenecen y puedes exportarlos desde la app en cualquier momento. Recomendamos copias de seguridad periódicas. En la medida en que lo permita la ley, no respondemos por pérdidas de datos causadas por pérdida del dispositivo, fallos del sistema o contraseñas perdidas.';

  @override
  String get termsSec6Title => '6. Aviso legal';

  @override
  String get termsSec6Body =>
      'El servicio se proporciona «tal cual». Los registros y recordatorios del ámbito de salud son solo organización de información y no constituyen consejo ni diagnóstico médico — consulta a médicos profesionales para decisiones de salud. En la máxima medida permitida por la ley, no respondemos por daños indirectos.';

  @override
  String get termsSec7Title => '7. Cambios y terminación del servicio';

  @override
  String get termsSec7Body =>
      'El servicio puede cambiar o terminar a medida que evoluciona. Si se discontinúa el servicio alojado, te avisaremos con antelación y proporcionaremos una vía de exportación; también puedes migrar a un servidor autoalojado en cualquier momento.';

  @override
  String get termsSec8Title => '8. Ley aplicable y contacto';

  @override
  String get termsSec8Body =>
      'Estos términos se rigen por la ley aplicable en tu jurisdicción. Para preguntas sobre los términos o el servicio, escribe a support@abscondix.com.';

  @override
  String get helpLicenses => 'Licencias de código abierto';

  @override
  String get helpChecking => 'Buscando actualizaciones…';

  @override
  String get iosUpdateHint =>
      'Las actualizaciones dentro de la app aún no están disponibles en iOS. Durante el desarrollo, reinstala desde tu Mac. Cuando se publique en la App Store, las actualizaciones llegarán por la tienda.';

  @override
  String get iosUpdateGoStore => 'Abrir en App Store';

  @override
  String get updStart => 'Iniciar descarga';

  @override
  String get updBrowserDownload => 'Descargar en el navegador';

  @override
  String get updLater => 'Más tarde';

  @override
  String get updCancelDl => 'Cancelar';

  @override
  String get updDownloading => 'Descargando';

  @override
  String get updVerifying => 'Verificando… (SHA256)';

  @override
  String get updReady => 'Descarga completa y verificada, listo para instalar';

  @override
  String get updInstall => 'Instalar';

  @override
  String get updNeedGrant =>
      'Permite primero instalaciones desde esta app (ajustes del sistema, solo una vez) y vuelve a pulsar Instalar';

  @override
  String get updGoSettings => 'Abrir ajustes';

  @override
  String get updVerifyFail =>
      'Suma del paquete fallida (SHA256 no coincide); archivo borrado, prueba más tarde';

  @override
  String get updNoSha =>
      'El servidor no dio suma de verificación (SHA256); instalación rechazada';

  @override
  String updDownloadFail(Object reason) {
    return 'Fallo de descarga: $reason';
  }

  @override
  String get updWebHint =>
      'Abrimos tu navegador para descargar; instala manualmente después';

  @override
  String helpUpdateAvailable(Object version) {
    return 'Nueva versión $version disponible';
  }

  @override
  String helpUpdateUpToDate(Object version) {
    return 'Estás al día ($version)';
  }

  @override
  String get helpUpdateNotes => 'Notas de la versión';

  @override
  String get helpUpdateNoInfo =>
      'No se pueden buscar actualizaciones ahora, prueba más tarde';

  @override
  String get helpUpdateNoServer =>
      'Servidor sin configurar (primero Administrar → Cuenta)';

  @override
  String helpUpdateFetchFail(Object base) {
    return 'No se pudo obtener información de versión de $base, prueba más tarde';
  }

  @override
  String helpCurrentVersion(Object version) {
    return 'Versión actual: $version';
  }

  @override
  String helpLatestVersion(Object version) {
    return 'Última versión: $version (instalador)';
  }

  @override
  String helpApkVersion(Object version) {
    return 'Versión del instalador: $version';
  }

  @override
  String get helpLocalNewer =>
      'La versión actual es más nueva que el instalador (build local o beta — no hace falta descargar)';

  @override
  String get aboutTitle => 'Acerca de';

  @override
  String get aboutAppName => 'Abscondix';

  @override
  String get aboutVersion => 'Versión';

  @override
  String get aboutBuild => 'Compilación';

  @override
  String get aboutServer => 'Servidor';

  @override
  String get aboutE2ee => 'Cifrado de extremo a extremo';

  @override
  String get aboutE2eeOn => 'Activado';

  @override
  String get aboutE2eeOff => 'No activado';

  @override
  String get helpDocIntroTitle => 'Primeros pasos';

  @override
  String get helpDocIntroBody =>
      'Listo para usar al abrir; los datos viven solo en este dispositivo por defecto. Pestañas: Contabilidad / Objetos / Salud / Agenda / Administrar. El + de la esquina inferior derecha registra una transacción; sus accesos añaden objetos, registros de salud y eventos.';

  @override
  String get helpDocLedgerTitle => 'Contabilidad';

  @override
  String get helpDocLedgerBody =>
      'Varios libros, categorías de dos niveles, ingreso/gasto/traspaso/apertura/ajuste. Importa CSV de Alipay/WeChat/Qianji/SuiShouJi/JD; escanea recibos con OCR. Los importes son exactos al céntimo y el historial es de solo añadido.';

  @override
  String get helpDocItemsTitle => 'Objetos';

  @override
  String get helpDocItemsBody =>
      'Registra objetos físicos y virtuales: árbol de categorías, diccionario de ubicaciones, avisos de garantía y póliza, detección de suscripciones; las fotos se sincronizan cifradas de extremo a extremo.';

  @override
  String get helpDocHealthTitle => 'Registros de salud';

  @override
  String get helpDocHealthBody =>
      'Visitas, chequeos, medicamentos, métricas; fotos de documentos y enlaces a citas de seguimiento. Se requiere consentimiento en el primer uso.';

  @override
  String get helpDocScheduleTitle => 'Agenda y recordatorios';

  @override
  String get helpDocScheduleBody =>
      'Vista de lista (grupos vencido/hoy/próximo/hecho), reglas de repetición, check-in de finalización y notificaciones push (sonido opcional).';

  @override
  String get helpDocVaultTitle => 'Bóveda';

  @override
  String get helpDocVaultBody =>
      'Guarda contraseñas, documentos, códigos TOTP, tarjetas bancarias, claves SSH; el TOTP se calcula en el dispositivo y los secretos nunca lo abandonan.';

  @override
  String get helpDocAccountsTitle => 'Cuentas y monedas';

  @override
  String get helpDocAccountsBody =>
      'Gestiona cuentas y monedas: traspasos, instantáneas de saldo, conversión de divisas; los importes se guardan en la menor unidad monetaria.';

  @override
  String get helpDocSyncTitle =>
      'Sincronización y cifrado de extremo a extremo';

  @override
  String get helpDocSyncBody =>
      'Funciona sin conexión por defecto. Con E2EE activo, todo lo subido al servidor viaja cifrado (el servidor nunca ve texto claro). Guarda tu frase maestra y el código de recuperación de 12 palabras; el código permite restablecer una frase perdida.';

  @override
  String get helpDocFamilyTitle => 'Compartición familiar y soberanía de datos';

  @override
  String get helpDocFamilyBody =>
      'Crea un grupo familiar y comparte libros, objetos, agenda y fotos por dominio completo/categoría/elemento. Exportación, importación, papelera y auditoría están en Administrar → Datos.';

  @override
  String get helpPrivIntroTitle => 'Principios';

  @override
  String get helpPrivIntroBody =>
      'Abscondix aplica minimización de datos y privacidad ante todo: no recolecta lo innecesario y procesa en el dispositivo siempre que es posible.';

  @override
  String get helpPrivCollectTitle => 'Qué recopilamos';

  @override
  String get helpPrivCollectBody =>
      'Solo cuando te registras y activas la sincronización se sube texto cifrado de extremo a extremo al servidor oficial; el servidor no puede descifrarlo. Esta app no contiene SDK de análisis ni publicidad de terceros.';

  @override
  String get helpPrivLocalTitle => 'Datos locales';

  @override
  String get helpPrivLocalBody =>
      'Los datos viven en una base local y se guardan cifrados cuando el cifrado completo está activo. Puedes exportarlos o borrarlos cuando quieras en Datos.';

  @override
  String get helpPrivCloudTitle => 'Nube y cuenta';

  @override
  String get helpPrivCloudBody =>
      'Tu token de cuenta y contraseña maestra identifican la cuenta y descifran los datos; la contraseña maestra nunca sale del dispositivo (las claves se derivan localmente). Los comentarios (texto + capturas) se envían al administrador del servidor solo cuando los envías — sin correo de terceros. Los correos de comentarios llegan al buzón de soporte solo cuando tú los envías — no pasan por el servidor de sincronización.';

  @override
  String get helpPrivThirdTitle => 'Terceros y compartir';

  @override
  String get helpPrivThirdBody =>
      'Nunca vendemos ni compartimos tus datos con terceros; la compartición familiar solo es visible para los miembros del grupo al que te unes.';

  @override
  String get helpPrivOcrTitle => 'Comentarios sobre el reconocimiento';

  @override
  String get helpPrivOcrBody =>
      'El reconocimiento de fotos se realiza en tu dispositivo; el contenido reconocido nunca se sube automáticamente. Si envías activamente un correo de comentarios mediante «¿Inexacto? Ayúdanos a mejorar», su contenido (incluidas las fotos de documentos que adjuntes) se lee únicamente para mejorar el algoritmo de reconocimiento. Puedes revisar o quitar los adjuntos antes de enviar.';

  @override
  String get helpPrivRightsTitle => 'Tus derechos';

  @override
  String get helpPrivRightsBody =>
      'Puedes exportar, modificar o borrar tus datos, o eliminar tu cuenta (los datos del servidor también se borran) en cualquier momento.';

  @override
  String get helpPrivContactTitle => 'Contacto';

  @override
  String get helpPrivContactBody =>
      'Para temas de privacidad, escríbenos desde la entrada «Comentarios».';

  @override
  String get exportRun => 'Exportar';

  @override
  String get exportReadyHint => 'Pulsa Exportar para generar un archivo local';

  @override
  String get exportDone => 'Exportación completada';

  @override
  String get exportFileName => 'Archivo';

  @override
  String get exportFileSize => 'Tamaño';

  @override
  String get exportRowCount => 'Filas';

  @override
  String get exportSavedTo => 'Guardado en';

  @override
  String get exportJsonNote =>
      'El paquete de datos es una copia completa: todos los campos y los registros eliminados; consultable al descomprimir y restaurable en cualquier momento desde Importar.';

  @override
  String get exportCsvNote =>
      'El CSV es portátil: solo las filas de ingreso/gasto son reimportables; las de traspaso/ajuste son solo consulta. Para copia completa usa JSON.';

  @override
  String get exportAuditNote =>
      'Esta exportación quedó registrada en la auditoría local (Administrar → Auditoría de exportación).';

  @override
  String get exportAuditTitle => 'Auditoría de exportación';

  @override
  String get exportAuditEmpty => 'Aún no hay registros de salida de datos';

  @override
  String get exportClearAudit => 'Borrar todos los registros';

  @override
  String get exportClearConfirm =>
      '¿Borrar todos los registros de auditoría de exportación?';

  @override
  String get e2eeOn => 'Activado';

  @override
  String get e2eeEnableBtn => 'Definir frase maestra y activar';

  @override
  String get e2eeChangePassBtn => 'Cambiar frase';

  @override
  String get accRecoveryEntry => 'Código de recuperación';

  @override
  String get accNewDeviceLogin => 'Iniciar sesión en nuevo dispositivo';

  @override
  String get accRecoveryStatus => 'Código de recuperación';

  @override
  String get accRecoveryOn => 'Generado';

  @override
  String get accRecoveryOnHint =>
      'Generado — no se puede ver; toca para regenerar';

  @override
  String get accRecoveryCannotView =>
      'El código de recuperación se muestra una sola vez, al generarse. El servidor guarda solo el sobre cifrado, así que ningún dispositivo — incluido el que lo generó — puede volver a mostrar las palabras.';

  @override
  String get accRecoveryOff => 'Sin generar';

  @override
  String get accRecoveryOffHint =>
      'Aún no hay código. Una frase maestra perdida no se puede recuperar — genera uno ahora.';

  @override
  String get accRecoveryGenerate => 'Generar código de recuperación';

  @override
  String get accRecoveryRegenerate => 'Regenerar código de recuperación';

  @override
  String get accRecoveryRegenConfirm =>
      'Regenerar invalida el código antiguo de inmediato. ¿Continuar?';

  @override
  String get accRecoveryTitle => 'Código de recuperación (anótalo)';

  @override
  String get accRecoveryHint =>
      'El código se muestra una sola vez. Anótalo y guárdalo; permite recuperar tus datos si pierdes la frase maestra.';

  @override
  String get accRecoveryCopy => 'Copiar';

  @override
  String get accRecoveryCopied => 'Copiado';

  @override
  String get accRecoveryDone => 'Lo he anotado';

  @override
  String get accRecoveryVerify => 'Verificar transcripción';

  @override
  String get accRecoveryVerifyTitle => 'Verificar código de recuperación';

  @override
  String get accRecoveryVerifyHint =>
      'Reintroduce las 12 palabras en orden; opcional, solo para confirmar tu transcripción.';

  @override
  String get accRecoveryVerifyOk => 'Código verificado';

  @override
  String get accRecoveryVerifyFail =>
      'El código no coincide — revisa y reintenta';

  @override
  String get accRecoveryUse => 'Recuperar con código';

  @override
  String get accRecoveryUseHint =>
      'Introduce las 12 palabras y define una nueva frase maestra.';

  @override
  String get accRecoveryCodeLabel => 'Código de recuperación (12 palabras)';

  @override
  String get accRecoveryNewPass => 'Nueva frase maestra (mín. 8 caracteres)';

  @override
  String get accRecoveryNewPassConfirm => 'Confirmar nueva frase';

  @override
  String get accRecoveryPassMismatch => 'Las dos frases no coinciden';

  @override
  String get accRecoveryRestored => 'Recuperado — nueva frase maestra definida';

  @override
  String get accRecoveryNeedPass =>
      'Introduce tu frase maestra actual para generar un código de recuperación';

  @override
  String get accRecoveryUploadWarn =>
      'El código no se subió al servidor; reintenta desde Cuenta.';

  @override
  String get e2eePassLabel => 'Frase maestra (mín. 8 caracteres)';

  @override
  String get e2eeNewPassLabel => 'Nueva frase (mín. 8 caracteres)';

  @override
  String get e2eeOldPassLabel => 'Frase actual';

  @override
  String get e2eePassConfirmLabel => 'Repite para confirmar';

  @override
  String get e2eeEnableDesc =>
      'Al activar, el servidor guarda solo texto cifrado y metadatos de sincronización (marcas de tiempo / borrado lógico), sin contenido. Se genera un código de recuperación de 12 palabras; anótalo. Una frase perdida se puede restablecer con ese código.';

  @override
  String get e2eePassChanged =>
      'Frase cambiada (los datos no se recifran; se reenvuelve el sobre)';

  @override
  String get syncE2eeKeyMissing =>
      'Clave E2EE no disponible; restáurala primero';

  @override
  String get syncPlaintextDisabled =>
      'La sincronización en claro está desactivada: activa primero E2EE aquí abajo y luego sincroniza (los datos viajarán cifrados de extremo a extremo)';

  @override
  String get bkNeedKeyTitle => 'Restaurar cifrado';

  @override
  String get bkNeedKeyBody =>
      'Para descifrar la copia en la nube se necesita la clave E2EE. Introduce la frase maestra (solo se usa en este dispositivo, nunca se sube).';

  @override
  String get manageGroupLedger => 'Contabilidad';

  @override
  String get dataImportTitle => 'Importar';

  @override
  String get dataImportTile => 'Importar datos';

  @override
  String get dataImportSub =>
      'Base de datos Abscondix (JSON/ZIP/XLSX) — restauración y migración';

  @override
  String get dataExportTitle => 'Exportar';

  @override
  String get accQuotaManage => 'Plan y cuota';

  @override
  String get accStatusServer => 'Servidor';

  @override
  String get accStatusUser => 'Usuario';

  @override
  String get accStatusSync => 'Sincronización';

  @override
  String get accStatusE2ee => 'Cifrado';

  @override
  String get accE2eeMismatch => 'Algunos datos cifrados no se pueden descifrar';

  @override
  String accE2eeMismatchHint(Object n) {
    return '$n fila(s) del servidor no se pueden descifrar con la clave de este dispositivo. Dos posibilidades: ① este dispositivo es nuevo o cambiaste la frase maestra en otro dispositivo — pulsa «Desbloquear con frase maestra» abajo para arreglarlo; ② son filas antiguas cifradas con una frase maestra previa — ninguna frase puede descifrarlas (el resto de tus datos no se ve afectado); pulsa «Ignorar filas antiguas» para descartar.';
  }

  @override
  String get accE2eeRecoverBtn => 'Desbloquear con contraseña maestra';

  @override
  String get accE2eeRecoverTitle => 'Introduce la contraseña maestra';

  @override
  String get accE2eeRecoverHint =>
      'Introduce la frase maestra de esta cuenta (la definida al activar el cifrado por primera vez). Este dispositivo regenerará su clave de descifrado; si la clave local no sirve, se usa automáticamente el sobre de claves guardado en el servidor.';

  @override
  String get accE2eeRecoverDone => 'Desbloqueado, sincronizando…';

  @override
  String get accStatusTier => 'Nivel';

  @override
  String get accStatusUsage => 'Uso total';

  @override
  String get accStatusQuota => 'Cuota';

  @override
  String get entQuotaUnlimited => 'Ilimitado';

  @override
  String entQuotaGb(Object gb) {
    return '$gb GB';
  }

  @override
  String get e2eeEnabledToast => 'Cifrado de extremo a extremo activado';

  @override
  String get entSection => 'Membresía y cuota';

  @override
  String get entTierFree => 'Gratis';

  @override
  String get entTierPro => 'Pro';

  @override
  String get entTierFounder => 'Fundador';

  @override
  String entQuotaLabel(Object gb) {
    return 'Capacidad de almacenamiento: $gb GB';
  }

  @override
  String get entRestore => 'Restaurar compra';

  @override
  String get entReceiptLabel => 'Recibo web (ticket base64)';

  @override
  String get entRestored => 'Restaurado';

  @override
  String get entEditQuota => 'Ajustar cuota';

  @override
  String get entEditQuotaHint =>
      'Define tu propio límite de capacidad de almacenamiento (GB enteros; vacío para cancelar). Registros cifrados, fotos y copias cuentan juntos.';

  @override
  String get entQuotaGbLabel => 'Cuota (GB)';

  @override
  String get entQuotaReset => 'Restablecer valor por defecto';

  @override
  String get entPrivacyPromise =>
      'Exportar, cifrar y borrar son gratis para siempre — lo esencial de la privacidad nunca se cobra.';

  @override
  String get bkSection => 'Copia de seguridad en la nube (E2EE)';

  @override
  String get bkAuto => 'Copia automática (diaria)';

  @override
  String get bkNever => 'Nunca se ha hecho copia';

  @override
  String bkLast(Object time) {
    return 'Última copia: $time';
  }

  @override
  String get bkBackupNow => 'Hacer copia ahora';

  @override
  String get bkRestore => 'Restaurar copia…';

  @override
  String get bkPrivacyNote =>
      'Las copias se suben cifradas de extremo a extremo; el servidor solo ve texto cifrado. La restauración nunca está limitada por cuota.';

  @override
  String bkDone(Object kb, Object pruned) {
    return 'Copia hecha: $kb KB (purgadas $pruned versiones antiguas)';
  }

  @override
  String get bkQuotaTitle => 'Capacidad de almacenamiento llena';

  @override
  String bkQuotaBody(Object quota, Object used) {
    return 'Cuota $quota GB, usado $used GB (registros/fotos/copias en conjunto). Mejora tu plan o ajusta tu límite en Membresía.';
  }

  @override
  String get bkQuotaGoEnt => 'Ir a Membresía';

  @override
  String get bkNoVersions => 'Aún no hay versiones en el servidor';

  @override
  String get bkPickVersion => 'Elige una versión para restaurar';

  @override
  String get bkRestoreConfirmTitle => '¿Restaurar copia?';

  @override
  String get bkRestoreConfirmBody =>
      'El contenido de la copia se fusiona con la base local (no se borra nada; las filas homónimas se resuelven por el updated_at más reciente).';

  @override
  String bkRestored(Object n) {
    return 'Restauración hecha: $n filas insertadas/actualizadas';
  }

  @override
  String get pvSection => 'Defensa de privacidad';

  @override
  String get pvBreachTitle => 'Comprobación de filtraciones de correo (HIBP)';

  @override
  String get pvBreachDesc =>
      'Las comprobaciones van directas a haveibeenpwned.com (BYOK: tu propia clave API) — el servidor de Abscondix nunca las ve. Solo manual, sin sondeos en segundo plano.';

  @override
  String get pvKeyOn => 'Clave configurada (las consultas van directas a HIBP)';

  @override
  String get pvKeyOff => 'Sin clave API de HIBP — comprobación no disponible';

  @override
  String get pvKeyLabel => 'Clave API de HIBP';

  @override
  String get pvKeySave => 'Guardar';

  @override
  String get pvKeyClear => 'Borrar';

  @override
  String get pvKeyHint =>
      'Consigue una clave en haveibeenpwned.com/API/Key (suscripción desde 3,95 USD/mes); se guarda solo en el almacenamiento seguro de este dispositivo y las peticiones van directas de aquí a HIBP.';

  @override
  String get pvNoKey =>
      'Sin clave API de HIBP — introduce primero tu clave arriba (mira la guía)';

  @override
  String get pvBreachMissingNoKey =>
      'La puntuación excluye la dimensión de filtraciones (sin clave HIBP) — configura una y comprueba para incluirla.';

  @override
  String get pvNotChecked => 'Sin comprobar — toca la fila';

  @override
  String pvBreachCount(Object n) {
    return 'Encontrado en $n filtraciones de datos';
  }

  @override
  String get pvAddEmailLabel => 'Añadir correo';

  @override
  String get pvAdd => 'Añadir';

  @override
  String get pvCheckAll => 'Comprobar todos los correos';

  @override
  String pvCheckFailed(Object msg) {
    return 'Fallo al comprobar: $msg';
  }

  @override
  String get pvQuizTitle => 'Autoevaluación';

  @override
  String get pvQAuthCount =>
      'Autorizaciones activas de terceros (apps/sitios/dispositivos)';

  @override
  String get pvQDeviceLevel => 'Hábito de revisar permisos del dispositivo';

  @override
  String get pvDevLevel0 => 'Nunca compruebo';

  @override
  String get pvDevLevel1 => 'De vez en cuando';

  @override
  String get pvDevLevel2 => 'Solo cuando hay problemas';

  @override
  String get pvDevLevel3 => 'Compruebo permisos con regularidad';

  @override
  String get pvQEmail2fa => 'El correo principal tiene 2FA';

  @override
  String get pvQPasswordManager => 'Usar gestor de contraseñas';

  @override
  String get pvQAutolock => 'Bloqueo automático activado en los dispositivos';

  @override
  String get pvQBackupHabit => 'Hábito de copia regular';

  @override
  String get pvQPublicWifi =>
      'Cuidado con operaciones sensibles en Wi-Fi público';

  @override
  String get pvQBonus => 'Tener copia de los datos fuera de la app (+5)';

  @override
  String get pvCompute => 'Calcular puntuación de privacidad';

  @override
  String get pvGradeExcellent => 'Excelente';

  @override
  String get pvGradeGood => 'Bien';

  @override
  String get pvGradePass => 'Aprobado';

  @override
  String get pvGradeRisk => 'En riesgo';

  @override
  String pvCompare(Object last, Object now) {
    return 'Antes $last → ahora $now';
  }

  @override
  String pvMissing(Object dims) {
    return 'Sin medir: $dims (otras dimensiones normalizadas)';
  }

  @override
  String get pvDimBreach => 'Filtraciones';

  @override
  String get pvDimAuth => 'Autorizaciones';

  @override
  String get pvDimDevice => 'Dispositivo';

  @override
  String get pvDimBehavior => 'Comportamiento';

  @override
  String get pvRBreaches => 'El correo aparece en filtraciones';

  @override
  String get pvRHighRisk => 'Filtraciones de plataformas de alto riesgo';

  @override
  String get pvRAuth => 'Demasiadas autorizaciones activas';

  @override
  String get pvRDevice => 'Revisiones de permisos poco frecuentes';

  @override
  String get pvShareHint => 'Captura y comparte tu puntuación de privacidad';

  @override
  String get importBill => 'Importar facturas (CSV de Alipay/WeChat)';

  @override
  String get language => 'Idioma';

  @override
  String get layoutLockedItem => 'Obligatorio';

  @override
  String get bellPreview => 'Vista previa';

  @override
  String get signOutTitle => 'Cerrar sesión';

  @override
  String get signOutConfirm =>
      'Al cerrar sesión se confirma primero la sincronización con el servidor: si está sincronizado, se borran todos los datos locales (la copia del servidor se conserva); si no, puedes bloquear o cerrar sesión (perdiendo lo no sincronizado).';

  @override
  String get signOutSyncChecking =>
      'Confirmando el estado de sincronización con el servidor…';

  @override
  String get signOutWipeConfirm =>
      'Tus datos están sincronizados. Cerrar sesión borrará TODOS los datos locales de este dispositivo (la copia del servidor se conserva). Para volver a usarlo, inicia sesión y sincroniza. ¿Cerrar sesión?';

  @override
  String get signOutUnsyncedBody =>
      'Algunos datos no se han sincronizado (fallo de sincronización o fotos aún en subida). Cerrar ahora los perderá definitivamente. Puedes bloquear y cerrar sesión tras sincronizar.';

  @override
  String get signOutNoServerBody =>
      'No hay servidor configurado; los datos locales no tienen copia en la nube. Cerrar ahora perderá TODOS los datos. Puedes bloquear, configurar la sincronización y cerrar más tarde.';

  @override
  String get signOutLockBtn => 'Bloquear en su lugar (conservar datos)';

  @override
  String get signOutLockedToast =>
      'Bloqueado; datos conservados. Cierra sesión de nuevo tras la próxima sincronización correcta';

  @override
  String get signOutExitAnywayBtn =>
      'Cerrar de todos modos (perder lo no sincronizado)';

  @override
  String get signOutLoseConfirm =>
      'Los datos no sincronizados se perderán definitivamente y no se podrán recuperar. ¿Cerrar sesión de todos modos?';

  @override
  String get gateRecoverWithCode =>
      'Recuperar con código de recuperación (olvidé la frase)';

  @override
  String get accRecoveryVerifyFailRetryTitle => 'Verificación fallida';

  @override
  String get accRecoveryVerifyFailRetry =>
      'El código no coincide — posiblemente un error de transcripción. ¿Mostrarlo de nuevo para otra comprobación?';

  @override
  String get accRecoveryVerifyReshow => 'Mostrar de nuevo';

  @override
  String get screenshotAllowTitle => 'Permitir capturas de pantalla';

  @override
  String get screenshotAllowSub =>
      'Apagado por defecto: Android bloquea capturas/grabación; iOS enmascara el contenido al grabar. Encendido, el contenido puede capturarse (la bóveda sigue forzando protección mientras su texto claro es visible).';

  @override
  String get accSwitchUseRecovery =>
      '¿Olvidaste la frase? Recupera con el código de recuperación';

  @override
  String get accSwitchNeedUrlToken =>
      'La vía de recuperación necesita primero la dirección del servidor y el token de la cuenta';

  @override
  String get accSwitchRecovered =>
      'Recuperado con el código de recuperación; se definió una frase nueva';

  @override
  String get screenCaptureMask =>
      'Grabación de pantalla detectada — contenido oculto hasta que termine';

  @override
  String get wipeLocalTitle => 'Restablecimiento de fábrica';

  @override
  String get wipeLocalDone => 'Restablecido a instalación limpia';

  @override
  String get wipeInProgress => 'Borrando datos locales, espera…';

  @override
  String wipeFailed(Object e) {
    return 'Fallo al borrar: $e\nReintenta (no queda estado parcial)';
  }

  @override
  String wipeLocalFailed(Object err) {
    return 'Falló el restablecimiento: $err';
  }

  @override
  String get regPartialTitle => 'Cuenta creada, cifrado sin activar';

  @override
  String regPartialBody(Object err) {
    return 'Registro incompleto: $err\n\nTu cuenta se creó (token guardado), pero la clave de cifrado no está activa. Pulsa «Definir frase y activar» en Administrar → Cuenta para terminar; el QR de migración no estará disponible hasta entonces.';
  }

  @override
  String get cfgQrNeedE2ee =>
      'El QR de migración no está disponible hasta activar el cifrado — usa primero «Definir frase y activar»';

  @override
  String get layoutUseDefault => 'Diseño por defecto';

  @override
  String get catTabExamKinds => 'Tipos de análisis';

  @override
  String get catTabMetricKinds => 'Tipos de métrica';

  @override
  String get kindListAdd => 'Añadir tipo';

  @override
  String get kindRemoveTitle => 'Eliminar tipo';

  @override
  String get kindDeleteAction => 'Eliminar';

  @override
  String get kindRemoveConfirm =>
      'Los tipos eliminados dejan de aparecer en los desplegables; el historial los sigue mostrando. ¿Eliminar?';

  @override
  String get kindListHint =>
      'Diccionario de tipos (sincronizado): los tipos añadidos aparecen en el desplegable del formulario correspondiente.';

  @override
  String kindIdSubtitle(Object id) {
    return 'id $id (los renombrados no afectan a los registros guardados)';
  }

  @override
  String get kindNewNameLabel => 'Nuevo nombre';

  @override
  String get catTabLocations => 'Ubicaciones';

  @override
  String get locAddRoom => 'Nueva habitación';

  @override
  String get locAddSpot => 'Añadir sugerencia de punto';

  @override
  String locAddSpotOf(Object room) {
    return 'Añadir punto bajo \'$room\'';
  }

  @override
  String get locRemoveRoom => 'Eliminar habitación';

  @override
  String locRemoveRoomConfirm(Object room) {
    return 'Eliminar la habitación \'$room\' también elimina sus puntos sugeridos (los objetos guardados no se ven afectados). ¿Eliminar?';
  }

  @override
  String get locRemoveSpot => 'Eliminar punto sugerido';

  @override
  String locRemoveSpotConfirm(Object spot) {
    return '¿Eliminar el punto sugerido \'$spot\'? (los objetos guardados no se ven afectados)';
  }

  @override
  String get locDictHint =>
      'Diccionario de ubicaciones (sugerencias de dos niveles): solo sugerencias en formularios; eliminar entradas nunca afecta a los objetos guardados.';

  @override
  String get appLockedHint =>
      'Bloqueado — introduce la frase maestra para desbloquear';

  @override
  String get appUnlock => 'Desbloquear';

  @override
  String get newCategoryInline => 'Nueva categoría';

  @override
  String get themeTitle => 'Tema';

  @override
  String get themeAuto => 'Seguir al sistema';

  @override
  String get themeClassic => 'Oscuro clásico';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeInk => 'Tinta';

  @override
  String get themeCeladon => 'Celadón';

  @override
  String get bellSwitchTitle => 'Campana de recordatorio';

  @override
  String get bellSwitchSubtitle =>
      'Suena a la hora del recordatorio; toca la notificación o abre la app para parar (flujo de audio de alarma del sistema)';

  @override
  String get followSystem => 'Seguir el sistema';

  @override
  String get notTranslated => 'Aún sin traducir';

  @override
  String get sectionAccounts => 'Cuentas';

  @override
  String get accountNew => 'Nueva cuenta';

  @override
  String get accountEdit => 'Editar cuenta';

  @override
  String get accountName => 'Nombre de cuenta';

  @override
  String get kindSavings => 'Ahorro';

  @override
  String get kindCredit => 'Tarjeta de crédito';

  @override
  String get kindVirtualWallet => 'Monedero virtual';

  @override
  String get accountCurrency => 'Moneda';

  @override
  String get accountInstitution => 'Institución (opcional)';

  @override
  String get initialBalance => 'Saldo inicial (CNY, puede ser negativo)';

  @override
  String get targetBalance =>
      'Saldo objetivo (la diferencia se registra como ajuste)';

  @override
  String get accBalanceInvalid =>
      'Saldo no válido (negativos permitidos, hasta 2 decimales)';

  @override
  String get accountDeleteTitle => 'Eliminar cuenta';

  @override
  String accountDeleteConfirm(Object name) {
    return '¿Eliminar «$name»?\nSus transacciones se quedan (campo de cuenta vacío); el asiento de saldo inicial también se elimina.';
  }

  @override
  String get toastAccountNameRequired =>
      'El nombre de la cuenta es obligatorio';

  @override
  String get setInitialBalance => 'Saldo inicial';

  @override
  String get accountPicker => 'Cuenta';

  @override
  String get uncategorizedFunds => 'Sin categorizar';

  @override
  String get transferTab => 'Traspaso';

  @override
  String transferFromAmount(Object symbol) {
    return 'Importe ($symbol)';
  }

  @override
  String get initialBalanceRow => 'Saldo inicial';

  @override
  String get balanceAdjustRow => 'Ajuste de saldo';

  @override
  String balanceInline(Object amount) {
    return 'Saldo $amount';
  }

  @override
  String transferToLine(Object name) {
    return 'Traspasar a $name';
  }

  @override
  String get rateInvalid => 'Tipo no válido (número positivo)';

  @override
  String transferRateLabel(Object from, Object to) {
    return 'Tipo (1 $from = $to)';
  }

  @override
  String get transferRateHint =>
      'Se rellena con el tipo del día si existe; ajustable';

  @override
  String transferReceiveEstimate(Object symbol, Object amount) {
    return 'Recibes ≈ $symbol$amount';
  }

  @override
  String get transferFrom => 'Desde';

  @override
  String get transferTo => 'Hasta';

  @override
  String get transferSameAccount =>
      'Desde y Hasta no pueden ser la misma cuenta';

  @override
  String transferDone(Object filename) {
    return 'Paquete cifrado creado: $filename';
  }

  @override
  String get emptyMonth => 'Sin registros este mes. Toca + para añadir uno';

  @override
  String get amountInvalid => 'Importe no válido (máx. 2 decimales)';

  @override
  String get pickCategoryFirst => 'Elige primero una categoría';

  @override
  String get amountLabel => 'Importe (CNY)';

  @override
  String get noteOptional => 'Nota (opcional)';

  @override
  String get today => 'Hoy';

  @override
  String get save => 'Guardar';

  @override
  String yearLabel(Object year) {
    return '$year';
  }

  @override
  String get balance => 'Saldo';

  @override
  String get ledgerSummaryIncome => 'Ingreso';

  @override
  String get ledgerSummaryExpense => 'Gasto';

  @override
  String ledgerHeroSub(Object month, Object book, Object count) {
    return '$month · $book · $count libros';
  }

  @override
  String get ledgerDomainSettings => 'Ajustes de contabilidad';

  @override
  String get ledgerBookAll => 'Todo';

  @override
  String get ledgerDomainBooks => 'Libros · cuentas · categorías';

  @override
  String get ledgerDomainBooksSub => 'Gestiona libros, cuentas y categorías';

  @override
  String itemsSegVault(Object n) {
    return 'Bóveda $n';
  }

  @override
  String get itemsDomainSettings => 'Ajustes de objetos';

  @override
  String get itemsDomainCats => 'Categorías y lugares de objetos';

  @override
  String get itemsDomainCatsSub =>
      'Gestiona categorías de objetos y el diccionario de lugares';

  @override
  String get todayHeroTitle => 'Hoy';

  @override
  String todayHeroSub(Object date, Object n, Object m) {
    return '$date · $n tareas · $m por seguir';
  }

  @override
  String todayDigestExpense(Object amount) {
    return 'Gastado este mes: $amount';
  }

  @override
  String todayTodoSummary(num n, num m) {
    return '$n tareas hoy ($m vencidas)';
  }

  @override
  String get todayViewAll => 'Ver todo (Agenda)';

  @override
  String todayDigestRemind(Object n) {
    return '$n recordatorios de objetos';
  }

  @override
  String get segChecklist => 'Listas';

  @override
  String get segForget => 'Notas';

  @override
  String get paletteSearchBtn => 'Buscar';

  @override
  String get paletteRecordGroup => 'Datos';

  @override
  String get paletteRecordSub => 'registro';

  @override
  String get setGroupAccountData => 'Cuenta y datos';

  @override
  String get setGroupMe => 'Cuenta';

  @override
  String get setGroupMyData => 'Datos';

  @override
  String get accDangerZone => 'Zona de peligro';

  @override
  String get autoLockTitle => 'Bloqueo automático';

  @override
  String get autoLockEnable => 'Bloqueo automático';

  @override
  String get autoLockOnPause => 'Bloquear al salir de la app';

  @override
  String get autoLockOnSystemLock => 'Bloquear al apagarse la pantalla';

  @override
  String get autoLockIdleLabel =>
      'Bloquear por inactividad (app en primer plano sin uso)';

  @override
  String get autoLockIdleNever => 'Nunca';

  @override
  String autoLockIdleMinutes(String n) {
    return '$n min';
  }

  @override
  String get autoLockIdleCustom => 'Personalizado';

  @override
  String get autoLockIdleMinUnit => 'min';

  @override
  String get bioUnlockTitle => 'Desbloqueo biométrico rápido';

  @override
  String get bioUnlockSub =>
      'Usa huella/rostro en lugar de la frase maestra (solo se guarda una clave de desbloqueo, no la frase)';

  @override
  String get bioUnlockNoLockHint =>
      'No hay bloqueo automático activado (nunca se bloquea), el desbloqueo rápido no es necesario';

  @override
  String get bioUnlockEnableTitle => 'Activar desbloqueo biométrico';

  @override
  String get categoryPickerTitle => 'Elegir una categoría';

  @override
  String get memberPicker => 'Miembro';

  @override
  String get memberPickerNone => 'Sin especificar';

  @override
  String get memberNameLabel => 'Nombre del miembro';

  @override
  String get bioUnlockEnableBody =>
      'Introduce la frase maestra para verificar — solo se guardará una clave de desbloqueo (no la frase) en el almacenamiento seguro de este dispositivo, usada para el desbloqueo rápido tras la comprobación biométrica.';

  @override
  String get seedResetTitle => 'Reconstruir datos predefinidos';

  @override
  String get seedResetSub =>
      'Reconstruye libros/categorías/miembros predefinidos en el idioma actual (tus propios datos no se tocan)';

  @override
  String get seedResetConfirm =>
      'Los predefinidos se restablecerán a los nombres del idioma actual (los renombrados y tus datos se quedan). ¿Continuar?';

  @override
  String seedResetDone(Object n) {
    return 'Reconstruidas $n filas predefinidas';
  }

  @override
  String get bioUnlockAuthReason =>
      'Verifica tu biometría para activar el desbloqueo rápido';

  @override
  String get bioUnlockOn => 'Desbloqueo biométrico activado';

  @override
  String get bioUnlockBtn => 'Desbloquear con biometría';

  @override
  String get bioUnlockNotAvail => 'Biometría no disponible en este dispositivo';

  @override
  String get itemsSegVaultPlain => 'Bóveda';

  @override
  String get setGroupSafety => 'Seguridad';

  @override
  String get setGroupLook => 'Personalizar';

  @override
  String get setGroupAbout => 'Centro de ayuda';

  @override
  String get setGroupSecurity => 'Seguridad y comportamiento';

  @override
  String get setGroupSmart => 'Inteligencia';

  @override
  String get setGroupSub => 'Suscripción';

  @override
  String get setFabPos => 'Posición del botón Añadir';

  @override
  String get setFabLeft => 'Izquierda';

  @override
  String get setFabLeftHint =>
      'Mueve el botón «Añadir» abajo a la izquierda (zurdos)';

  @override
  String get privacySectionName => 'Privacidad';

  @override
  String get healthDomainCats => 'Tipos de salud';

  @override
  String get itemStatusInPlace => 'En su sitio';

  @override
  String get itemStatusField => 'Estado';

  @override
  String get itemStatusLentOut => 'Prestado';

  @override
  String get itemStatusTransferred => 'Traspasado';

  @override
  String get itemStatusConfiscated => 'Retenido';

  @override
  String get itemStatusLost => 'Perdido';

  @override
  String get itemStatusDiscarded => 'Descartado';

  @override
  String get itemStatusConsumed => 'Consumido';

  @override
  String get itemStatusSold => 'Vendido';

  @override
  String get itemEventLend => 'Prestar';

  @override
  String get itemEventReturn => 'Devolver';

  @override
  String get itemEventTransfer => 'Traspasar';

  @override
  String get itemEventConfiscate => 'Retenido';

  @override
  String get itemEventLose => 'Reportado perdido';

  @override
  String get itemEventDiscard => 'Descartado';

  @override
  String get itemEventConsume => 'Consumido';

  @override
  String get itemEventSell => 'Vendido';

  @override
  String get itemEventNote => 'Nota';

  @override
  String get reminderWarranty => 'Garantía';

  @override
  String get reminderValid => 'Válido hasta';

  @override
  String get reminderReturnDue => 'Devolución';

  @override
  String get reminderTrial => 'Fin de prueba';

  @override
  String get reminderPremium => 'Renovación automática';

  @override
  String get reminderGrace => 'Expirado — confirma el pago';

  @override
  String get reminderClaim => 'Límite para reclamar';

  @override
  String get warrantyFilterLabel => 'Garantía';

  @override
  String get warrantyAll => 'Todos los objetos';

  @override
  String get warrantyIn => 'En garantía';

  @override
  String get warrantyExpiring => 'Caduca pronto';

  @override
  String get warrantyExpired => 'Caducada';

  @override
  String warrantyLeft(Object n) {
    return 'Quedan $n días de garantía';
  }

  @override
  String warrantyExpiredAgo(Object n) {
    return 'Caducó hace $n días';
  }

  @override
  String get subTitle => 'Suscripciones';

  @override
  String get subMonthlyTotal => 'Total mensual';

  @override
  String get subYearlyTotal => 'Total anual';

  @override
  String get subCycleMonthly => 'Mensual';

  @override
  String get subCycleQuarterly => 'Trimestral';

  @override
  String get subCycleYearly => 'Anual';

  @override
  String subLastCharge(Object date) {
    return 'Último $date';
  }

  @override
  String subNextExpected(Object date) {
    return 'Próximo ~$date';
  }

  @override
  String subChargeCount(Object n) {
    return '$n cobros';
  }

  @override
  String get subEmpty => 'No se detectaron pagos recurrentes';

  @override
  String get subEmptyHint =>
      'Se detecta cuando la misma nota + importe aparece al menos dos veces con intervalo estable. Pon el comercio en la nota (p. ej. «suscripción de vídeo») para mejorar la detección.';

  @override
  String get subToItem => 'Crear como objeto';

  @override
  String get subIgnore => 'Ignorar';

  @override
  String get subCreated =>
      'Objeto de suscripción creado (recordatorios de renovación activos)';

  @override
  String get subEntryTooltip => 'Suscripciones';

  @override
  String get kindPhysical => 'Físico';

  @override
  String get kindVirtual => 'Virtual';

  @override
  String get itemsTitle => 'Objetos';

  @override
  String get filterAll => 'Todo';

  @override
  String get showTerminal => 'Mostrar movidos fuera (traspasados/descartados)';

  @override
  String get hideTerminal => 'Ocultar movidos fuera';

  @override
  String get itemsEmpty => 'Aún no hay objetos. Toca + para añadir';

  @override
  String get filterCategory => 'Categoría';

  @override
  String get filterAllCategories => 'Todas las categorías';

  @override
  String get filterStatus => 'Estado';

  @override
  String get filterAllStatuses => 'Todos los estados';

  @override
  String get menuReturn => 'Devolver';

  @override
  String get menuGiveAway => 'Regalar';

  @override
  String get menuReportLost => 'Reportar perdido';

  @override
  String get menuDiscard => 'Descartar';

  @override
  String get menuRestore => 'Restaurar a En su sitio';

  @override
  String get menuAddNote => 'Añadir nota';

  @override
  String get menuHistory => 'Historial de eventos';

  @override
  String restoreConfirm(Object name, Object status) {
    return '«$name» está actualmente $status. ¿Restaurarlo a la lista principal? El historial se conserva y se añade una nota de restauración automáticamente.';
  }

  @override
  String get restoreDone => 'Restaurado';

  @override
  String daysOverdue(Object n) {
    return '$n días de retraso';
  }

  @override
  String get dueToday => 'Vence hoy';

  @override
  String daysLeft(Object n) {
    return 'Quedan $n días';
  }

  @override
  String get itemNew => 'Nuevo objeto';

  @override
  String get itemEdit => 'Editar objeto';

  @override
  String get kindHint =>
      'Crea primero nuevos tipos en Administrar → Categorías de objetos';

  @override
  String get fieldName => 'Nombre';

  @override
  String get fieldCategory => 'Categoría';

  @override
  String get fieldQuantity => 'Cant.';

  @override
  String get fieldPrice => 'Precio (CNY)';

  @override
  String get fieldReturnDays => 'Prueba (días)';

  @override
  String get fieldAcquiredDate => 'Fecha de adquisición';

  @override
  String get fieldLocationRoom => 'Ubicación · Dónde';

  @override
  String get fieldLocationSpot => 'Ubicación · Exactamente dónde';

  @override
  String get suggestionsHint =>
      'Toca para rellenar · Mantén pulsado para quitar';

  @override
  String get noMatchHint =>
      'Ningún preajuste coincide. Escribe libremente (se recordará al guardar)';

  @override
  String removeRoomConfirm(Object name) {
    return '¿Quitar la sugerencia «$name»?';
  }

  @override
  String get removeRoomImpact =>
      'También se quitan sus sugerencias de «Dónde exactamente». Solo afecta a sugerencias, no a los objetos registrados.';

  @override
  String removeSpotConfirm(Object name) {
    return '¿Quitar la sugerencia «$name»?';
  }

  @override
  String removeSpotImpact(Object room) {
    return 'Solo afecta a las sugerencias bajo «$room», no a los objetos registrados.';
  }

  @override
  String get pickRoomFirst =>
      'Elige primero «Dónde» a la izquierda; «Dónde exactamente» lo sigue';

  @override
  String get fieldWarranty => 'Garantía hasta';

  @override
  String get photoSectionTitle => 'Fotos';

  @override
  String get photoAdd => 'Añadir foto';

  @override
  String get photoMissing => 'No está en este dispositivo';

  @override
  String get photoMissingHint =>
      'Las fotos se sincronizan cifradas de extremo a extremo; esta aún no llegó — sincroniza en el dispositivo que la añadió y reintenta';

  @override
  String get photoPreviewTitle => 'Foto';

  @override
  String get photoDelete => 'Eliminar foto';

  @override
  String get photoDeleteTitle => 'Eliminar foto';

  @override
  String get photoDeleteConfirm =>
      '¿Eliminar esta foto? La miniatura del objeto se va con ella.';

  @override
  String get photoFileMissing =>
      'La foto no está en este dispositivo ni se encontró en el canal cifrado de la nube (se intentó bajar; sincroniza en el dispositivo que la añadió y reintenta)';

  @override
  String get fieldIssuer => 'Emisor';

  @override
  String get fieldValidUntil => 'Válido hasta';

  @override
  String get unlimited => 'Sin caducidad';

  @override
  String get unlimitedLabel => 'Sin caducidad (largo plazo)';

  @override
  String get unset => 'Sin definir';

  @override
  String get fieldWebsite => 'Sitio web';

  @override
  String get websiteHint => 'p. ej. www.iqiyi.com';

  @override
  String get fieldAccountRef => 'Cuenta vinculada';

  @override
  String get accountRefHint =>
      'Usuario / teléfono / correo (nunca guardes contraseñas; usa un gestor de contraseñas)';

  @override
  String get fieldBalance => 'Saldo (CNY)';

  @override
  String get autoRenew => 'Renovación automática';

  @override
  String get toastNameRequired => 'El nombre es obligatorio';

  @override
  String get toastCategoryRequired => 'Elige una categoría';

  @override
  String get toastPriceInvalid => 'Precio no válido (máx. 2 decimales)';

  @override
  String get toastBalanceInvalid => 'Saldo no válido';

  @override
  String get btnUpdate => 'Actualizar';

  @override
  String get deleteItem => 'Eliminar';

  @override
  String get deleteItemTitle => 'Eliminar elemento';

  @override
  String deleteItemConfirm(Object name) {
    return '¿Eliminar «$name»?\nDesaparece de la lista (el historial de eventos queda en la base de datos).';
  }

  @override
  String recordEventTitle(Object name) {
    return '$name · Registrar evento';
  }

  @override
  String get eventTypeLabel => 'Tipo de evento';

  @override
  String get eventOther => 'Otro (personalizado)';

  @override
  String get customTypeLabel => 'Tipo personalizado';

  @override
  String get customTypeHint => 'p. ej. Reparación / Limpieza';

  @override
  String get eventDateLabel => 'Fecha del evento';

  @override
  String get counterpartyLabel => 'Persona';

  @override
  String get counterpartyRequired => 'Persona';

  @override
  String get counterpartyHint => 'Prestado a / Entregado a / Retenido por';

  @override
  String get expectedReturnLabel => 'Devolución esperada';

  @override
  String get toastTypeRequired => 'Elige o escribe un tipo de evento';

  @override
  String get toastCounterpartyRequired =>
      'La persona es obligatoria (prestado a / entregado a / retenido por)';

  @override
  String get toastReturnDateRequired => 'Elige la fecha de devolución prevista';

  @override
  String get btnRecord => 'Grabar';

  @override
  String get noteLabel => 'Nota';

  @override
  String get itemCategoriesTitle => 'Categorías de objetos';

  @override
  String get newKind => 'Nuevo tipo';

  @override
  String categoryWithCount(Object name, Object n) {
    return '$name ($n)';
  }

  @override
  String newTopCategoryKind(Object kind) {
    return 'Nueva de primer nivel ($kind)';
  }

  @override
  String get newKindTitle => 'Nombre del nuevo tipo';

  @override
  String get disableKeepHistoryItems => 'Desactivar (elementos se conservan)';

  @override
  String get defaultCategoryName => 'Otros';

  @override
  String eventsHistoryTitle(Object name) {
    return 'Historial de eventos · $name';
  }

  @override
  String get noEvents => 'Aún no hay eventos';

  @override
  String loadFailed(Object e) {
    return 'Error al cargar: $e';
  }

  @override
  String expectedReturnOn(Object date) {
    return 'Devolver antes del $date';
  }

  @override
  String get cfgShowQr => 'QR de migración de dispositivo';

  @override
  String get cfgQrNeedSaved => 'Rellena primero la URL del servidor y el token';

  @override
  String get cfgQrHint =>
      'Escanea el código (o teclea el código de emparejamiento de 8 dígitos abajo) y luego introduce la frase maestra en el dispositivo nuevo. El código es de un solo uso y vale 10 minutos.';

  @override
  String get cfgQrInvalid => 'Código de configuración no válido';

  @override
  String cfgQrExpiry(Object t) {
    return 'Válido hasta $t (un solo uso; regenera tras caducar)';
  }

  @override
  String get cfgQrLegacyHint =>
      'Código de configuración antiguo importado (llevaba credenciales). Para migrar prefiere el nuevo código de emparejamiento y que los dispositivos sigan identificables individualmente.';

  @override
  String get cfgQrImported => 'Rellenado — revisa y pulsa Guardar';

  @override
  String get cfgQrScanHint =>
      'Apunta al QR de configuración del otro dispositivo';

  @override
  String scanCameraFailed(Object detail) {
    return 'Fallo al iniciar la cámara: $detail';
  }

  @override
  String get syncSaved => 'Guardado';

  @override
  String get syncUnsaved => 'Sin guardar';

  @override
  String get syncNow => 'Sincronizar ahora';

  @override
  String get syncNever => 'Nunca sincronizado';

  @override
  String get syncSyncing => 'Sincronizando…';

  @override
  String get syncNotConfigured => 'No configurado';

  @override
  String syncOk(Object pushed, Object pulled) {
    return 'OK: subidos $pushed / descargados $pulled';
  }

  @override
  String syncFailed(Object error) {
    return 'Error: $error';
  }

  @override
  String get importTitle => 'Importar';

  @override
  String get csvFileLabel => 'Facturas CSV';

  @override
  String get pickCsv => 'Elige un archivo de facturas CSV';

  @override
  String get repick => 'Reelegir archivo';

  @override
  String get importHint =>
      'Admite CSV exportados de Alipay / WeChat / Qianji / SuiShouJi / JD Finance (GBK y UTF-8).\nSe omiten automáticamente reembolsos, pendientes, traspasos y filas excluidas; reimportar el mismo archivo reporta 0 nuevas.';

  @override
  String get importUnrecognized =>
      'Formato de factura no reconocido: no se encontró cabecera de origen compatible.\nCompatibles actualmente: Alipay / WeChat / Qianji / SuiShouJi / JD Finance.\nAsegúrate de exportar el CSV original (no re-guardado con Excel).';

  @override
  String readFileFailed(Object e) {
    return 'Error al leer el archivo: $e';
  }

  @override
  String get noBook =>
      'No hay libro disponible. Crea uno primero en Administrar';

  @override
  String missingCategory(Object n) {
    return '$n filas sin categoría elegida (mapeo por defecto falló). Elige cada una o usa otra categoría.';
  }

  @override
  String get confirmImport => 'Importar';

  @override
  String importDone(Object added, Object dup, Object invalid) {
    return 'Importación completada: añadidas $added, duplicados omitidos $dup, no válidos omitidos $invalid';
  }

  @override
  String summarySource(Object src) {
    return 'Origen: $src';
  }

  @override
  String summaryImportable(Object n) {
    return '$n importables';
  }

  @override
  String summaryDup(Object n) {
    return '$n duplicados';
  }

  @override
  String summaryNoMap(Object n) {
    return '$n sin categoría';
  }

  @override
  String summarySkipped(Object n) {
    return '$n omitidos automáticamente (reembolso/pendiente/excluido etc.)';
  }

  @override
  String get noCategoryLabel => 'Sin categoría';

  @override
  String skipPrefix(Object reason) {
    return 'Omitido: $reason';
  }

  @override
  String get dupRow => 'Duplicado (ya existe la misma huella)';

  @override
  String get suspectedDup =>
      'Posible duplicado: misma hora e importe que un registro existente (nota distinta) — cancela la importación si es el mismo';

  @override
  String get txnDetailTitle => 'Detalles de la transacción';

  @override
  String get detailKind => 'Tipo';

  @override
  String get detailCategory => 'Categoría';

  @override
  String get detailAmount => 'Importe';

  @override
  String get detailAccount => 'Cuenta';

  @override
  String get detailBalanceAfter => 'Saldo tras la operación';

  @override
  String get detailTransferTo => 'A cuenta';

  @override
  String get detailReceived => 'Recibido';

  @override
  String get detailRate => 'Tipo de cambio';

  @override
  String rateOneTo(Object from, Object rate, Object to) {
    return '1 $from = $rate $to';
  }

  @override
  String get detailCurrency => 'Moneda';

  @override
  String get detailNote => 'Nota';

  @override
  String get detailTags => 'Etiquetas';

  @override
  String get detailOccurredAt => 'Ocurrido el';

  @override
  String get detailCreatedAt => 'Registrado el';

  @override
  String get detailUuid => 'ID';

  @override
  String get noNote => 'Sin nota';

  @override
  String get kindTransferRow => 'Traspaso';

  @override
  String get detailDelete => 'Eliminar esta transacción';

  @override
  String get currentBalanceLabel => 'Saldo actual';

  @override
  String get accountTxns => 'Transacciones';

  @override
  String get accountTxnsEmpty => 'Sin transacciones aún';

  @override
  String fromAccountLine(Object name) {
    return 'Desde $name';
  }

  @override
  String get trashTitle => 'Papelera';

  @override
  String get trashScopeLedger => 'Papelera de contabilidad';

  @override
  String get trashScopeItems => 'Papelera de objetos';

  @override
  String get trashScopeHealth => 'Papelera de salud';

  @override
  String get trashScopeToday => 'Papelera de agenda';

  @override
  String get trashEmpty => 'La papelera está vacía';

  @override
  String get addFirstTxn => 'Añadir primer asiento';

  @override
  String trashCount(Object n) {
    return '$n registro(s) eliminado(s)';
  }

  @override
  String get trashSub =>
      'Los registros eliminados viven aquí y se pueden restaurar en cualquier momento';

  @override
  String get restore => 'Restaurar';

  @override
  String get movedToTrash => 'Movido a la papelera';

  @override
  String selectionCount(num n) {
    return '$n seleccionados';
  }

  @override
  String get selectionAll => 'Seleccionar todo';

  @override
  String deletedAtLine(Object time) {
    return 'Eliminado el $time';
  }

  @override
  String get trashTabDeleted => 'Eliminados';

  @override
  String get trashTabConflicts => 'Conflictos';

  @override
  String get conflictEmpty => 'Sin instantáneas de conflicto';

  @override
  String get conflictSub =>
      'Las versiones sobrescritas por conflictos de sincronización se guardan aquí 30 días y se pueden restaurar';

  @override
  String conflictLine(Object loser, Object winner) {
    return 'Versión de $loser · sobrescrita en $winner';
  }

  @override
  String get healthEmpty => 'Sin registros de salud';

  @override
  String get healthAdd => 'Añadir visita';

  @override
  String get healthEdit => 'Editar visita';

  @override
  String healthDatePick(Object date) {
    return 'Fecha de visita $date';
  }

  @override
  String get healthOrg => 'Centro';

  @override
  String get healthDepartment => 'Departamento';

  @override
  String get healthDoctor => 'Médico';

  @override
  String get healthChiefComplaint => 'Motivo de consulta';

  @override
  String get healthDiagnosis => 'Diagnóstico (según el médico)';

  @override
  String get healthTreatment => 'Tratamiento y recetas';

  @override
  String get healthFollowupPick => 'Fecha de revisión (opcional)';

  @override
  String healthFollowupOn(Object date) {
    return 'Revisión $date';
  }

  @override
  String get healthFollowupClear => 'Borrar fecha de revisión';

  @override
  String get healthNote => 'Nota';

  @override
  String get healthVisitFallback => 'Visita';

  @override
  String get healthFollowupGen => 'Crear agenda de revisión';

  @override
  String get healthFollowupDone => 'Agenda de revisión creada';

  @override
  String healthFollowupSchTitle(Object where) {
    return 'Revisión: $where';
  }

  @override
  String healthYearLabel(Object y) {
    return '$y';
  }

  @override
  String get healthConsentTitle => 'Activar registros de salud';

  @override
  String get healthConsentAgree => 'Aceptar y activar';

  @override
  String get healthConsentLater => 'Ahora no';

  @override
  String get healthConsentP1 =>
      'Qué se guarda: registros de visitas, planes de medicación y métricas de salud, todo introducido por ti manualmente.';

  @override
  String get healthConsentP2 =>
      'Dónde se guarda: solo en este dispositivo (cifrado local); la sincronización en la nube de datos de salud siempre requiere cifrado de extremo a extremo.';

  @override
  String get healthConsentP3 =>
      'Retención: bajo tu control total — borra cualquier registro o todos los datos de salud en cualquier momento.';

  @override
  String get healthConsentP4 =>
      'Abscondix no proporciona consejo médico, diagnóstico ni tratamiento. Esta función es solo para registro y recordatorios.';

  @override
  String get healthTabVisits => 'Visitas';

  @override
  String get healthTabMetrics => 'Métricas';

  @override
  String get metricEmpty =>
      'Aún no hay métricas — añade una para filtrar por tipo';

  @override
  String get metricAdd => 'Añadir métrica';

  @override
  String get metricTrendTitle => 'Tendencias';

  @override
  String get metricEdit => 'Editar métrica';

  @override
  String metricDatePick(Object date) {
    return 'Medida el $date';
  }

  @override
  String get metricTypeLabel => 'Tipo de métrica';

  @override
  String get metricTypeBp => 'Tensión arterial';

  @override
  String get metricTypeGlucose => 'Glucosa en sangre';

  @override
  String get metricTypeWeight => 'Peso';

  @override
  String get metricTypeHeight => 'Altura';

  @override
  String get metricTypeHr => 'Frecuencia cardíaca';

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
  String get metricUnitHr => 'ppm';

  @override
  String get metricUnitTemp => '°C';

  @override
  String get metricValueLabel => 'Valor';

  @override
  String get metricValueRequired => 'El valor no puede estar vacío';

  @override
  String get metricValueHint => 'p. ej. 120/80 o 65,5';

  @override
  String get metricAll => 'Todas';

  @override
  String get metricLatest => 'Última';

  @override
  String get metricEarliest => 'Primera';

  @override
  String get metricCount => 'Recuento';

  @override
  String metricCountN(Object n) {
    return '$n entradas';
  }

  @override
  String syncWarnBadCipherSkip(Object n) {
    return 'Omitidas $n fila(s) cifradas con una clave antigua (datos previos a un cambio de clave en el servidor; ilegibles para la clave de este dispositivo, se ignoran)';
  }

  @override
  String get syncWarnGatedStalePush =>
      'Subida fallida en rutas nuevas (agenda/bóveda/salud) — se recuperará automáticamente tras actualizar el servidor, sin acción';

  @override
  String get syncWarnGatedStalePull =>
      'Descarga fallida en rutas nuevas (agenda/bóveda/salud) — se recuperará automáticamente tras actualizar el servidor, sin acción';

  @override
  String syncWarnPhotoBlobFailed(Object detail) {
    return 'El canal de fotos falló: $detail';
  }

  @override
  String syncWarnPhotoBlobDropped(Object n) {
    return 'El canal de fotos descartó $n blob(s) que fallaron la verificación de hash';
  }

  @override
  String get healthTabMeds => 'Medicación';

  @override
  String get medEmpty => 'Aún no hay planes de medicación';

  @override
  String get medAdd => 'Añadir medicamento';

  @override
  String get medEdit => 'Editar medicamento';

  @override
  String get medName => 'Medicamento';

  @override
  String get medDosage => 'Dosis (p. ej. 1 comprimido de 250 mg)';

  @override
  String get medTimes => 'Horas diarias';

  @override
  String get medAddTime => 'Añadir hora';

  @override
  String medStartPick(Object date) {
    return 'Empieza $date';
  }

  @override
  String get medEndPick => 'Fecha de fin (vacío = en curso)';

  @override
  String medEndsOn(Object date) {
    return 'hasta $date';
  }

  @override
  String get medEndClear => 'Borrar fecha de fin';

  @override
  String get medOngoing => 'En curso';

  @override
  String get medRemind => 'Recordar a las horas';

  @override
  String get medRemindOn => 'Recordatorio activo';

  @override
  String get healthTabExams => 'Análisis';

  @override
  String get examEmpty => 'Aún no hay registros de análisis';

  @override
  String get examAdd => 'Añadir análisis';

  @override
  String get examEdit => 'Editar análisis';

  @override
  String examDatePick(Object date) {
    return 'Fecha del análisis $date';
  }

  @override
  String get examKind => 'Tipo de análisis';

  @override
  String get examKindExam => 'Chequeo';

  @override
  String get examKindBlood => 'Analítica';

  @override
  String get examKindImaging => 'Imagen';

  @override
  String get examKindOther => 'Otro';

  @override
  String get examOrg => 'Centro';

  @override
  String get examItems => 'Ítems y resultados (uno por línea)';

  @override
  String get examConclusion => 'Conclusión';

  @override
  String examPhotoN(Object n) {
    return '$n foto(s)';
  }

  @override
  String exportRowsN(Object n) {
    return '$n filas';
  }

  @override
  String get photoImageFilter => 'Imágenes';

  @override
  String get photoSourceTakeCamera => 'Tomar foto';

  @override
  String get photoSourceFromGallery => 'Elegir de la biblioteca';

  @override
  String get photoSourceTitle => 'Añadir foto';

  @override
  String get kitTitle => 'Kit de emergencia';

  @override
  String get kitIntro =>
      'Empaqueta de antemano datos importantes para que un contacto de confianza los reciba si un accidente te deja sin acceso a tu cuenta. Las solicitudes inician un periodo de espera; puedes vetar en cualquier momento y tu uso normal pospone la liberación automáticamente. Los paquetes están cifrados de extremo a extremo — el servidor no puede descifrarlos.';

  @override
  String get kitWaitDays => 'Días de espera';

  @override
  String get kitWaitDaysCustom => 'Días personalizados';

  @override
  String kitWaitDaysInvalid(Object min, Object max) {
    return 'La espera personalizada debe ser de $min-$max días';
  }

  @override
  String kitMaterialBody(Object url, Object code) {
    return 'Material de reclamación del Kit de Emergencia de Abscondix\nEnlace de reclamación: $url\nCódigo de reclamación: $code\nAbre el enlace e introduce el código (tras el periodo de espera).';
  }

  @override
  String get kitWaitDaysHint =>
      'Los contactos deben esperar N días tras solicitar; cualquier apertura de la app por tu parte lo pospone.';

  @override
  String get kitDaysUnit => 'días';

  @override
  String get kitDomains => 'Ámbito del paquete';

  @override
  String get kitVaultPick =>
      'Entradas de la bóveda (desactivado por defecto; los contactos conservarán esas credenciales en texto claro de forma permanente)';

  @override
  String get kitVaultEmpty => 'Aún no hay entradas en la bóveda';

  @override
  String get kitNote => 'Mensaje';

  @override
  String get kitNoteHint => 'Notas para tus contactos (opcional)';

  @override
  String get kitContacts => 'Contactos (1-3, cada uno con su nivel)';

  @override
  String get kitAddContact => 'Añadir contacto';

  @override
  String get kitClaimCode => 'Código de reclamación';

  @override
  String get kitRegenerate => 'Regenerar';

  @override
  String get kitSave => 'Empaquetar y guardar';

  @override
  String get kitSavedTitle =>
      'Empaquetado — entrega ahora el material de reclamación';

  @override
  String get kitClaimMaterialHint =>
      'Entrega el material (enlace + código) a los contactos por otro canal; basta abrir el enlace e introducir el código (tras la espera). El código se puede regenerar al editar un contacto — conserva el material más reciente.';

  @override
  String get kitSlotLabel => 'Ranura';

  @override
  String get kitMaterialCopied => 'Entregado, cerrar';

  @override
  String get kitErrNoContact => 'Añade al menos un contacto';

  @override
  String get kitErrNoContent =>
      'Selecciona al menos un ámbito o entrada de bóveda';

  @override
  String get kitStatusTitle => 'Estado del kit';

  @override
  String get kitBlobSize => 'Tamaño del paquete';

  @override
  String get kitUpdatedAt => 'Actualizado';

  @override
  String get kitRequests => 'Solicitudes de acceso';

  @override
  String get kitNoRequests => 'Sin solicitudes pendientes';

  @override
  String get kitRequestedAt => 'Solicitada';

  @override
  String get kitReadyAt => 'Se libera';

  @override
  String get kitVeto => 'Vetar';

  @override
  String get kitVetoDone => 'Solicitud vetada';

  @override
  String get kitVetoFail => 'Veto fallido, reintenta';

  @override
  String get kitClaimMaterialTitle => 'Material de reclamación';

  @override
  String get kitMaterialsLocked => 'Bóveda bloqueada — material no disponible';

  @override
  String get kitLoadFail =>
      'No se pudieron cargar los datos del kit (red o servidor no disponible)';

  @override
  String get kitRepack => 'Reempaquetar';

  @override
  String get kitDelete => 'Eliminar kit';

  @override
  String get kitConfirmDelete =>
      'Los contactos ya no podrán reclamar (lo ya reclamado no se puede revocar). ¿Eliminar?';

  @override
  String get kitDeleted => 'Kit eliminado';

  @override
  String get kitDeleteFail => 'Fallo al eliminar, reintenta';

  @override
  String get kitShareButton => 'Compartir / Guardar imagen';

  @override
  String get kitCopyButton => 'Copiar texto';

  @override
  String get kitCopiedDone => 'Material de reclamación copiado';

  @override
  String get kitShareUnsupported =>
      'Compartir del sistema no disponible aquí — usa Copiar texto';

  @override
  String get kitContentTitle => 'Contenido del paquete';

  @override
  String get kitRowsUnit => 'filas';

  @override
  String get kitVaultPickShort => 'Bóveda';

  @override
  String get kitFilesSection =>
      'Archivos del paquete (compartidos por todos los kits)';

  @override
  String get kitFilesEmpty =>
      'Adjunta archivos arbitrarios como testamentos o contratos — se guardan cifrados; los destinatarios reciben los originales en files/ tras reclamar';

  @override
  String get kitFilesAdd => 'Añadir archivos';

  @override
  String get kitContentHint =>
      'Recuentos en vivo de tu biblioteca; el reempaquetado automático mantiene el paquete sincronizado (renombrar, añadir, borrar y fotos lo disparan).';

  @override
  String get kitAddNew => 'Nuevo kit de emergencia';

  @override
  String get visitEmptyLight =>
      'Aún no hay visitas (registros de análisis abajo)';

  @override
  String get kitEmptyHint =>
      'Aún no hay kits — toca + abajo a la derecha para crear el primero';

  @override
  String get kitLimitHint => 'Límite de kits alcanzado';

  @override
  String get kitContactsUnit => 'contactos';

  @override
  String kitPendingN(Object n, Object date) {
    return '$n solicitud(es) pendiente(s) (la más temprana $date)';
  }

  @override
  String get kitConfigure => 'Configurar kit de emergencia';

  @override
  String get kitEdit => 'Editar';

  @override
  String get kitRepacked => 'Reempaquetado';

  @override
  String get kitUnlockToView => 'Desbloquea para ver';

  @override
  String get kitUnlockPassphraseLabel => 'Frase maestra';

  @override
  String get kitUnlocked => 'Desbloqueado';

  @override
  String get kitUnlockFail => 'Frase incorrecta o fallo al desbloquear';

  @override
  String get kitClaimedOn => 'reclamado el';

  @override
  String get kitVetoedOn => 'vetado el';

  @override
  String get receiptScanTooltip =>
      'Escanea un recibo para añadir la transacción';

  @override
  String get receiptScanBtn => 'Escanear recibo';

  @override
  String get regNickLabel => 'Apodo';

  @override
  String get regAvatarLabel => 'Avatar';

  @override
  String get accProfileEntry => 'Apodo y avatar';

  @override
  String get accProfileRefreshServer => 'Actualizar perfil desde el servidor';

  @override
  String get accProfileRefreshConfirm =>
      'Esto solo borra la caché local del perfil y vuelve a bajar apodo/avatar del servidor. El resto de datos no se toca. ¿Continuar?';

  @override
  String get accProfileRefreshDone => 'Perfil actualizado desde el servidor';

  @override
  String get accProfileRefreshMissing =>
      'No hay perfil en el servidor; guárdalo primero en otro dispositivo';

  @override
  String get accProfileSaved => 'Perfil actualizado';

  @override
  String get accProfileNeedName => 'El apodo no puede estar vacío';

  @override
  String get layoutEditEntry => 'Editar diseño';

  @override
  String get avatarNotImage => 'No es una imagen válida, elige otra';

  @override
  String get storageUsageTitle => 'Almacenamiento (dispositivo / nube)';

  @override
  String get storageLabelRecords => 'Registros cifrados';

  @override
  String get storageLabelFiles => 'Archivos';

  @override
  String get storageLabelBackup => 'Copias';

  @override
  String get storageLabelSpace => 'Espacio usado';

  @override
  String get storagePieTitle => 'Desglose del almacenamiento en la nube';

  @override
  String get storageCountHint =>
      'Los recuentos incluyen la papelera pendiente de limpiar; los totales de nube son de toda la cuenta (todos los dispositivos)';

  @override
  String get noteTitle => 'Nota rápida';

  @override
  String get noteFieldTitle => 'Título (opcional)';

  @override
  String get noteFieldContent => 'Contenido';

  @override
  String get noteEmpty => 'Aún no hay notas — toca + para escribir una';

  @override
  String get dataAddMedia => 'Foto / vídeo / audio / archivo';

  @override
  String get dataAddVault => 'Contraseña / documento / tarjeta bancaria…';

  @override
  String get dataAddPlace => 'Sitio';

  @override
  String get dataCatPhoto => 'Fotos';

  @override
  String get dataCatVideo => 'Vídeos';

  @override
  String get dataCatAudio => 'Audio';

  @override
  String get dataCatFile => 'Archivos';

  @override
  String get dataCatPlace => 'Sitios';

  @override
  String get dataCatAdd => 'Añadir';

  @override
  String get dataCatOrderEdit => 'Orden de categorías de la biblioteca';

  @override
  String get vaultBoxEmpty =>
      'La bóveda está vacía — elige entradas de las pestañas para protegerlas aquí';

  @override
  String get vaultBoxMoveOut => 'Sacar de la bóveda';

  @override
  String get vaultBoxPickTitle => 'Elige una entrada para mover a la bóveda';

  @override
  String get dataEmptyTitle => 'Tu biblioteca está vacía';

  @override
  String get dataEmptyHint =>
      'Fotos, contraseñas, documentos, tarjetas, sitios, notas… guárdalos aquí; mueve elementos a la bóveda para protección extra.';

  @override
  String get singleTabTitle => 'Ya está abierta en otra pestaña';

  @override
  String get singleTabBody =>
      'Por seguridad de los datos, solo se admite una pestaña por navegador. Vuelve a la pestaña abierta; tras cerrarla, refresca esta página para abrirla aquí.';

  @override
  String get storageTotalUsed => 'Total usado';

  @override
  String get storageUnlimited => 'ilimitado';

  @override
  String get storageCloudUnavailable =>
      'El uso de la nube requiere sesión iniciada (servidores antiguos no compatibles)';

  @override
  String get receiptScanEmpty => 'No se reconoció texto del recibo';

  @override
  String get receiptScanNoAmount =>
      'Importe no reconocido, rellénalo manualmente';

  @override
  String get bellStyleTitle => 'Sonido de campana';

  @override
  String get bellStyleMarimba => 'Marimba (predeterminado)';

  @override
  String get bellStyleAlarm => 'Alarma creciente';

  @override
  String get bellStyleAscending => 'Ascendente brillante';

  @override
  String get bellStyleBouncy => 'Staccato saltarín';

  @override
  String get bellStyleDuet => 'Dúo de marimba';

  @override
  String get bellStyleLullaby => 'Kalimba suave';

  @override
  String get ocrTurnToText => 'A texto';

  @override
  String get ocrResultTitle => 'Texto reconocido';

  @override
  String get ocrWriteIn => 'Escribir en el registro';

  @override
  String get ocrCopy => 'Copiar';

  @override
  String get ocrEmpty => 'No se reconoció texto';

  @override
  String get ocrFailed =>
      'Falló el reconocimiento; reintenta o escribe manualmente';

  @override
  String get ocrNotSupported =>
      'El reconocimiento de texto no está disponible en este dispositivo';

  @override
  String get ocrFbLink => '¿Inexacto? Ayúdanos a mejorar';

  @override
  String get ocrFbDialogTitle => 'Ayudar a mejorar el reconocimiento';

  @override
  String get ocrFbDialogBody =>
      'El correo de comentarios lo lee nuestro equipo de soporte; las fotos de recibos adjuntas se usan únicamente para mejorar el algoritmo de reconocimiento. Puedes revisar o quitar los adjuntos en tu app de correo antes de enviar. El contenido reconocido nunca se sube automáticamente — solo los correos que tú envías salen de tu dispositivo.';

  @override
  String get ocrFbGo => 'Continuar';

  @override
  String get ocrFbMailSubject =>
      '[OCR] Comentarios sobre la calidad del reconocimiento';

  @override
  String ocrFbMailBody(Object platform, Object version) {
    return 'Describe el problema de reconocimiento (tipo de documento, qué salió mal):\n\n\nAdjunta la foto del documento original (añádela en tu app de correo) — se usa únicamente para mejorar el algoritmo de reconocimiento.\n\n—\nVersión de la app: $version\nPlataforma: $platform';
  }

  @override
  String get groupSectionTitle => 'Compartición familiar';

  @override
  String get groupPageTitle => 'Compartición familiar';

  @override
  String get groupEmpty => 'Sin grupos';

  @override
  String get groupCreate => 'Crear grupo';

  @override
  String get groupCreateHint => 'Nombre del grupo (p. ej. Nuestra casa)';

  @override
  String get groupJoin => 'Unirse';

  @override
  String get groupJoinHint => 'Introduce el código de invitación';

  @override
  String get groupRoleReadwrite => 'Lectura y escritura';

  @override
  String get groupRoleReadonly => 'Solo lectura';

  @override
  String get groupMembersTitle => 'Miembros';

  @override
  String get groupInvite => 'Invitar';

  @override
  String get groupInviteTitle => 'Invitar miembro';

  @override
  String get groupInviteHint =>
      'Envía este código o QR a tu familia. De un solo uso, válido 7 días.';

  @override
  String get groupInviteRoleLabel => 'Permiso del nuevo miembro';

  @override
  String get groupCopyCode => 'Copiar código';

  @override
  String get groupCopied => 'Copiado';

  @override
  String get groupCreated => 'Grupo familiar creado';

  @override
  String get groupJoined => 'Te uniste al grupo';

  @override
  String get groupLeave => 'Salir';

  @override
  String get groupLeaveConfirm =>
      'Ya no verás los datos compartidos de este grupo.';

  @override
  String get groupDissolve => 'Disolver grupo';

  @override
  String get groupDissolveConfirm =>
      'Todos los miembros perderán acceso a los datos compartidos, de forma irreversible.';

  @override
  String get groupRemoveMember => 'Quitar miembro';

  @override
  String get groupRemoveConfirm =>
      'El miembro ya no verá los datos compartidos.';

  @override
  String get groupMakeReadwrite => 'Dar lectura y escritura';

  @override
  String get groupMakeReadonly => 'Poner en solo lectura';

  @override
  String get groupMeSuffix => ' (yo)';

  @override
  String get groupOwnerBadge => 'Propietario';

  @override
  String get bookShare => 'Compartir con grupo familiar';

  @override
  String get bookSharedTooltip => 'Compartido con la familia';

  @override
  String get ledgerPickBook => 'Elegir libro';

  @override
  String get ledgerMyBooks => 'Mis libros';

  @override
  String get ledgerFamilyBooks => 'Libros familiares';

  @override
  String get groupInvitesManage => 'Gestionar invitaciones';

  @override
  String get groupInviteRevoke => 'Revocar';

  @override
  String get groupInviteRevokeConfirm =>
      'Este código de invitación quedará invalidado de inmediato.';

  @override
  String get groupInviteNone => 'Sin invitaciones activas';

  @override
  String groupInviteUsed(Object used, Object max) {
    return 'Usadas $used/$max';
  }

  @override
  String get groupRotating => 'Rotando clave compartida…';

  @override
  String get groupRotatedDone => 'Clave compartida rotada';

  @override
  String groupRotateFailed(Object error) {
    return 'Fallo al rotar la clave: $error';
  }

  @override
  String get groupShareScope => 'Ámbito compartido';

  @override
  String get shareTreeEmpty => 'Aún no hay nada';

  @override
  String get shareRowInheritedTooltip =>
      'Cubierto por un ámbito superior (dominio/categoría) — deja de compartir el superior para ajustar esta entrada';

  @override
  String get shareTreeRecentLimit => 'Mostrando solo las últimas 50 entradas';

  @override
  String get groupJoinOpenTitle => 'Permitir que entren nuevos miembros';

  @override
  String get groupJoinOpenSub =>
      'Apagado: todos los códigos de invitación quedan suspendidos; los miembros actuales no se ven afectados';

  @override
  String get inviteStatusActive => 'Activa';

  @override
  String get inviteStatusUsed => 'Usada por completo';

  @override
  String get inviteStatusExpired => 'Caducada';

  @override
  String get inviteStatusRevoked => 'Revocada';

  @override
  String get groupRoleReadwriteSub =>
      'Puede añadir registros, editar y compartir su propio contenido';

  @override
  String get groupRoleReadonlySub => 'Solo ver el contenido compartido';

  @override
  String get groupScanJoin => 'Escanear para unirse';

  @override
  String get inviteShowQr => 'Mostrar código QR';

  @override
  String get groupMembersLoadError =>
      'Fallo al cargar miembros — si te quitaron del grupo, las copias locales son solo referencia (límpialas en Gestión de datos)';

  @override
  String get regModeInvite => 'Código de invitación';

  @override
  String get regEmail => 'Correo electrónico';

  @override
  String get regSendCode => 'Enviar código';

  @override
  String get regModeOpen => 'Registro abierto';

  @override
  String get regVCodeLabel => 'Código del correo';

  @override
  String get regOpenModeHint =>
      'Código enviado. Introduce el código recibido para terminar el registro; los fallos muestran el motivo del servidor (ventana cerrada / cupo lleno).';

  @override
  String get accRegisterBody =>
      'URL del servidor + código de invitación (de un solo uso, emitido por el administrador) + contraseña maestra. Configura sincronización y cifrado de una vez.';

  @override
  String get regSubmit => 'Registrarse';

  @override
  String get regDoneTitle => 'Registrado — sincronización configurada';

  @override
  String regDoneUser(Object id) {
    return 'ID de usuario: $id';
  }

  @override
  String get regDoneNext =>
      'Token guardado (cópialo arriba; recupéralo en Administrar → Cuenta → Ajustes de código de emparejamiento). El cifrado está activo y la primera sincronización hecha — nada más por hacer.';

  @override
  String get regDoneNextV2 =>
      'Contraseña definida, cifrado activo, primera sincronización completa.\n\nPara iniciar sesión en otro dispositivo, genera un código de emparejamiento en Mis dispositivos.';

  @override
  String get regSwitchTitle => '¿Cambiar de cuenta? Hay datos locales';

  @override
  String get regSwitchBody =>
      'Este dispositivo aún conserva datos y claves de la cuenta actual. Cambiar ahora enviaría esos datos a la nueva cuenta en la próxima sincronización. Recomendado: borra los datos locales (la copia del servidor de la cuenta antigua queda intacta), define una nueva frase maestra y sincroniza.';

  @override
  String get regSwitchWipe => 'Borrar y cambiar';

  @override
  String get accRegister => 'Crear cuenta';

  @override
  String get accCodeHint =>
      'Código de invitación de un solo uso emitido por el administrador en la consola — usado para crear una cuenta nueva';

  @override
  String get accNewPassHint =>
      'Mín. 8 caracteres; cifra tus datos — restablece con el código de recuperación si la pierdes';

  @override
  String get accFieldUrl => 'URL del servidor';

  @override
  String get accFieldInviteCode => 'Código de invitación';

  @override
  String get accFieldToken => 'Token de la cuenta';

  @override
  String get accFieldMasterPass => 'Contraseña maestra';

  @override
  String get accScanLogin => 'Escanear para iniciar sesión';

  @override
  String get accPairGenerate => 'Iniciar sesión en web (código)';

  @override
  String get accPairLoginWeb => 'Iniciar sesión con código';

  @override
  String get accPairCodeLogin => 'Iniciar sesión';

  @override
  String get accPairCodeLabel => 'Código de emparejamiento';

  @override
  String get accPairCodeHint =>
      'Genera un código de 8 dígitos en un teléfono con sesión iniciada. Válido 10 minutos, de un solo uso.';

  @override
  String get accPairLoginBody =>
      'Introduce el código de emparejamiento de tu teléfono y la frase maestra. El código solo se cambia por un token de sesión; los datos siguen requiriendo la frase maestra para descifrar. Los datos locales de la cuenta actual se borrarán (servidor intacto) y luego la cuenta se restaura.';

  @override
  String get accPairCodeTitle => 'Código de emparejamiento web';

  @override
  String accPairCodeExpires(Object time) {
    return 'Válido hasta $time';
  }

  @override
  String get accPairCodeCopy => 'Copiar';

  @override
  String get accPairCodeCopied => 'Código copiado';

  @override
  String get accPairCodeRefresh => 'Actualizar código';

  @override
  String get accPairCodeInvalid => 'Código inválido; genera uno nuevo';

  @override
  String get accPairCodeExpired =>
      'Código expirado; actualiza e inténtalo de nuevo';

  @override
  String get accPairLocked =>
      'Demasiados intentos. Inténtalo de nuevo en 15 minutos.';

  @override
  String get accNeedFields =>
      'Completa todos los campos (contraseña ≥ 8 caracteres)';

  @override
  String get accLoginTitle => 'Iniciar sesión';

  @override
  String get accLoginNeedFields => 'Por favor completa todos los campos';

  @override
  String get accLoginBody =>
      'Introduce la contraseña maestra para iniciar sesión (credenciales del QR)';

  @override
  String accResendIn(Object s) {
    return 'Reenviar en ${s}s';
  }

  @override
  String accCodeSent(Object delivery) {
    return 'Código enviado ($delivery)';
  }

  @override
  String get accSwitch => 'Cambiar de cuenta';

  @override
  String get devicesPairCodeExpires => 'Válido hasta';

  @override
  String get accAddDevice => 'Añadir dispositivo';

  @override
  String get devicesTitle => 'Mis dispositivos';

  @override
  String get devicesEmpty =>
      'No hay dispositivos emparejados (este no inició sesión con código de emparejamiento, o el servidor está desactualizado)';

  @override
  String devicesLoadFail(Object e) {
    return 'Fallo al cargar: $e';
  }

  @override
  String get devicesUnsupported =>
      'El servidor es demasiado antiguo; la gestión de dispositivos no está soportada';

  @override
  String get deviceCurrent => 'Actual';

  @override
  String deviceLastUsed(Object t) {
    return 'Última actividad: $t';
  }

  @override
  String get deviceRevoke => 'Revocar';

  @override
  String get deviceRevokeTitle => 'Revocar sesión del dispositivo';

  @override
  String get deviceRevokeBody =>
      'Tras revocar, la sincronización en ese dispositivo se detiene de inmediato; sus datos locales (fotos y claves incluidas) se borrarán automáticamente la próxima vez que se conecte (irreversible). El dispositivo debe conectarse para que el borrado se ejecute.';

  @override
  String get deviceRevokeCurrentBody =>
      '¡Este es el dispositivo ACTUAL! Tras revocar, la sincronización se detiene y TODOS los datos locales (fotos y claves incluidas) se borrarán la próxima vez que se conecte (irreversible). Asegúrate de no necesitar nada local.';

  @override
  String get deviceRevoked => 'Dispositivo revocado';

  @override
  String get deviceRevokeCurrentDone =>
      'Dispositivo actual revocado — los datos locales se borrarán en la próxima sincronización; vuelve a emparejar para continuar';

  @override
  String get syncLocked => 'Bloqueado';

  @override
  String get syncSessionRevoked =>
      'Este dispositivo fue revocado remotamente — los datos locales se han borrado; vuelve a emparejar o inicia sesión de nuevo';

  @override
  String get accRecoverTitle => 'Recuperar token de sincronización';

  @override
  String get accRecoverBody =>
      'Recupera tu token mediante un código enviado a tu correo vinculado (el token antiguo se revoca; los datos siguen requiriendo tu frase maestra)';

  @override
  String get accRecoverSendCode => 'Enviar código';

  @override
  String get accRecoverCodeHint =>
      'Introduce el código de 6 dígitos de tu correo';

  @override
  String get accRecoverCodeSent =>
      'Código enviado (si ese correo tiene cuenta)';

  @override
  String get accRecoverSubmit => 'Verificar y reemitir';

  @override
  String get accRecoverDone =>
      'Nuevo token emitido — introduce tu frase maestra en el siguiente paso';

  @override
  String get accEmailLoginWrongPass =>
      'Contraseña incorrecta, inténtalo de nuevo';

  @override
  String get accEmailLoginTitle => 'Iniciar sesión por email';

  @override
  String get accEmailLoginSend => 'Enviar código de emparejamiento';

  @override
  String get accEmailLoginBody =>
      'Introduce tu correo vinculado; se enviará un código de emparejamiento (válido 10 minutos)';

  @override
  String get accEmailLoginCodeSent =>
      'Código enviado; revisa tu bandeja de entrada';

  @override
  String get accEmailLoginCodeHint =>
      'Código de emparejamiento del email (válido 10 min)';

  @override
  String get accEmailLoginStep2Body =>
      'Introduce el código de emparejamiento del correo y tu contraseña maestra';

  @override
  String get accLoginDone => 'Sesión iniciada';

  @override
  String get accRecoverEntry => 'Recuperar token';

  @override
  String get accSwitchBody =>
      'Los datos locales de la cuenta actual se borrarán (servidor intacto); luego se configura la cuenta nueva, se restaura su clave con la frase maestra y se sincroniza.';

  @override
  String get accSwitchTokenHint =>
      'El token de la cuenta: se muestra una vez al registrarse, copiable vía «Ajustes de código de emparejamiento» en el dispositivo antiguo, o se trae escaneando su QR de migración';

  @override
  String get accSwitchPassHint => 'Frase maestra de esa cuenta';

  @override
  String get accSwitchDone => 'Cuenta cambiada';

  @override
  String get accDelete => 'Eliminar cuenta';

  @override
  String get accDeletePassHint =>
      'Introduce tu contraseña maestra para verificar';

  @override
  String get accDeleteWrongPass => 'Contraseña maestra incorrecta';

  @override
  String get accDeleteWarning =>
      'ATENCIÓN: ① TODOS los datos de esta cuenta en el servidor (sincronización / fotos / copias / grupos compartidos) se borrarán definitivamente; ② las suscripciones compradas (nivel, plazo) se ponen a cero, irrecuperables; ③ los datos y configuración locales también se borran. ¿Eliminar de todos modos?';

  @override
  String get accDeleteNoConfig =>
      'No hay cuenta configurada en este dispositivo';

  @override
  String get accDeleteDone => 'Cuenta eliminada; dispositivo restablecido';

  @override
  String get accLock => 'Bloquear';

  @override
  String get accSignOutDone =>
      'Sesión cerrada: los datos locales de este dispositivo se han borrado';

  @override
  String get wipeLocalConfirmNew =>
      'Borra TODOS los datos y configuración locales, dejando el estado de instalación limpia. Los datos del servidor no se tocan. ¿Continuar?';

  @override
  String get gateSwitchRecover =>
      'Recuperar con token de cuenta (cambiar de cuenta)';

  @override
  String get gateSwitchRecoverHint =>
      '¿Tienes tu token y contraseña maestra? Restaura este dispositivo desde el servidor directamente — sin restablecer.';

  @override
  String get gateNoRecoveryHint =>
      'No hay clave recuperable en este dispositivo (falta el sobre local y la configuración del servidor); la frase no puede desbloquear.';

  @override
  String get gateResetTitle => 'Restablecer dispositivo';

  @override
  String get gateResetBody =>
      'Borra todos los datos y configuración locales volviendo a instalación limpia (servidor intacto). Es la única salida. ¿Restablecer?';

  @override
  String get subCloudBackup => 'Copia en la nube';

  @override
  String get accBadToken =>
      'Token no válido o servidor inaccesible; revisa la URL del servidor y el token de la cuenta';

  @override
  String get accAdminTokenRejected =>
      'Ese es el token de administrador (SYNC_TOKEN) y no puede iniciar sesión como cuenta — usa un token de usuario (desde consola/registro)';

  @override
  String get quickCaptureTxn => 'Añadir registro';

  @override
  String get quickCaptureItem => 'Añadir objeto';

  @override
  String get quickCaptureVault => 'Añadir entrada de bóveda';

  @override
  String get placeFavAdd => 'Añadir lugar';

  @override
  String get clNew => 'Nueva lista';

  @override
  String get shareTreeOwnerScoped => 'Compartido por el propietario';

  @override
  String get quickCaptureSchedule => 'Añadir evento';

  @override
  String get quickCaptureHealthVisit => 'Visita';

  @override
  String get quickCaptureHealthMetric => 'Métrica';

  @override
  String get quickCaptureHealthMed => 'Medicamento';

  @override
  String get quickCaptureHealthExam => 'Análisis';

  @override
  String get segBasic => 'Básico';

  @override
  String get segDetail => 'Detalles';

  @override
  String get segExtra => 'Más';

  @override
  String get segLink => 'Vinculado y recordatorios';

  @override
  String get emptyTasksHint =>
      'Esta tarjeta de tareas desaparece cuando tengas tu primer registro';

  @override
  String get importBillTask => 'Importar facturas';

  @override
  String get accStatusTitle => 'Estado de la cuenta';

  @override
  String get accAccountManage => 'Gestión de cuenta';

  @override
  String get errAccNameEmpty => 'El nombre de la cuenta es obligatorio';

  @override
  String get errAccKindUnknown => 'Tipo de cuenta desconocido';

  @override
  String get errAccCurrencyUnknown => 'Moneda desconocida (conjunto común)';

  @override
  String get errAccNotFound => 'Cuenta no encontrada o eliminada';

  @override
  String get errAccTransferSame =>
      'Las cuentas de la transferencia deben ser distintas';

  @override
  String get errAccAmountPositive => 'El importe debe ser positivo';

  @override
  String get errAccToAmountPositive => 'El importe recibido debe ser positivo';

  @override
  String get errTxnKindInvalid => 'Debe ser gasto o ingreso';

  @override
  String get errTxnAmountPositiveInt =>
      'El importe debe ser un entero positivo (céntimos)';

  @override
  String get errTxnRefMissing => 'Libro/categoría obligatorios';

  @override
  String get errBookNameEmpty => 'El nombre del libro es obligatorio';

  @override
  String get errCatNameEmpty => 'El nombre de la categoría es obligatorio';

  @override
  String get errCatKindInvalid =>
      'El tipo de categoría debe ser gasto o ingreso';

  @override
  String get errShareConflictAncestor =>
      'Este elemento está cubierto por un ámbito de compartición superior (dominio/categoría): elimina primero la compartición superior';

  @override
  String get errHibpKeyInvalid =>
      'La clave de API de HIBP no es válida (revisa la suscripción y la clave)';

  @override
  String get errHibpRateLimited =>
      'Límite de peticiones de HIBP alcanzado; inténtalo más tarde';

  @override
  String errHibpQueryFailed(Object status) {
    return 'La consulta de filtraciones falló (HTTP $status)';
  }

  @override
  String errHibpPasswordCheckFailed(Object status) {
    return 'La comprobación de contraseña falló (HTTP $status)';
  }

  @override
  String get errHibpEmailInvalid => 'Formato de correo no válido';

  @override
  String errKitContactsRange(Object max) {
    return 'Los contactos deben estar entre 1 y $max';
  }

  @override
  String get errKitSlotDuplicate =>
      'Huecos de contacto duplicados; ajústalos y reintenta';

  @override
  String get errKitConfigUnavailable =>
      'Configuración local no disponible (clave bloqueada o sin configurar)';

  @override
  String get errFcDirectionUnknown => 'La dirección debe ser gasto o ingreso';

  @override
  String get errFcAmountPositive =>
      'El importe debe ser un entero positivo (céntimos)';

  @override
  String get errFcDateFormat => 'La fecha debe ser yyyy-MM-dd';

  @override
  String get errFcRepeatUnknown => 'Repetición desconocida';

  @override
  String get errFcUntilFormat => 'El fin de repetición debe ser yyyy-MM-dd';

  @override
  String get errFcUntilBeforeDate =>
      'El fin de repetición no puede ser anterior a la fecha prevista';

  @override
  String get errFcCertaintyUnknown => 'Nivel de certeza desconocido';

  @override
  String get trashDomainForecast => 'Presupuesto';

  @override
  String get ledgerSegBudget => 'Presupuesto';

  @override
  String get quickCaptureForecast => 'Añadir previsión';

  @override
  String get fcHint =>
      'Las previsiones son solo estimaciones y pueden diferir de los resultados reales; nunca se registran automáticamente como transacciones.';

  @override
  String get fcPeriodTitle => 'Esperado este período';

  @override
  String get fcExpectedNet => 'Neto esperado';

  @override
  String get fcProjectionTitle => 'Proyección de saldo';

  @override
  String get fcScenarioConservative => 'Conservador';

  @override
  String get fcScenarioNeutral => 'Neutral';

  @override
  String get fcScenarioOptimistic => 'Optimista';

  @override
  String fcLowestAt(Object date, Object amount) {
    return 'Mínimo el $date · $amount';
  }

  @override
  String fcShortfall(Object date, Object amount) {
    return 'Descubierto proyectado de $amount el $date — los compromisos pueden superar tu saldo';
  }

  @override
  String fcHorizonDays(Object n) {
    return 'Próximos $n días';
  }

  @override
  String get fcGroupExpired => 'Caducadas';

  @override
  String fcGroupSoonDays(Object n) {
    return 'Próximos $n días';
  }

  @override
  String get fcGroupPeriod => 'Este período';

  @override
  String get fcGroupLater => 'Más tarde';

  @override
  String get fcCertaintyCommitted => 'Fijo';

  @override
  String get fcCertaintyLikely => 'Probable';

  @override
  String get fcCertaintyPossible => 'Posible';

  @override
  String get fcRepeatNone => 'Una vez';

  @override
  String get fcRepeatWeekly => 'Semanal';

  @override
  String get fcRepeatMonthly => 'Mensual';

  @override
  String get fcRepeatQuarterly => 'Trimestral';

  @override
  String get fcRepeatYearly => 'Anual';

  @override
  String get fcFormNew => 'Nueva previsión';

  @override
  String get fcFormEdit => 'Editar previsión';

  @override
  String get fcFieldAmount => 'Importe (yuanes)';

  @override
  String get fcFieldCategory => 'Categoría';

  @override
  String get fcCategoryUnset => 'Sin clasificar';

  @override
  String get fcFieldExpectedDate => 'Fecha prevista';

  @override
  String get fcFieldRepeat => 'Repetición';

  @override
  String get fcFieldRepeatUntil => 'Repetir hasta';

  @override
  String get fcRepeatUntilUnset => 'Sin fecha de fin';

  @override
  String get fcFieldCertainty => 'Certeza';

  @override
  String get fcFieldAccount => 'Cuenta';

  @override
  String get fcAccountUnset => 'Sin especificar';

  @override
  String get fcFieldNote => 'Nota';

  @override
  String get fcAmountInvalid => 'El importe debe ser un número positivo';

  @override
  String get fcFixedHint =>
      'Los gastos fijos suelen repetirse cada mes — la repetición mensual encaja mejor';

  @override
  String get fcDeleteTitle => 'Eliminar previsión';

  @override
  String get fcDeleteConfirm =>
      'Se moverá a la papelera y se podrá restaurar en cualquier momento.';

  @override
  String get fcDetailTitle => 'Detalle de previsión';

  @override
  String get fcNextOccurrence => 'Próxima ocurrencia';

  @override
  String get fcRecordNow => 'Registrar ahora';

  @override
  String get fcRecordHint =>
      'Rellena el formulario de transacción — no se registra nada hasta que confirmes.';

  @override
  String get fcEmpty =>
      'Aún no hay previsiones. Toca + para añadir alquiler, salario, bonos y más.';

  @override
  String get fcPurge => 'Limpiar caducadas';

  @override
  String fcPurgeDone(Object n) {
    return 'Limpiadas $n';
  }

  @override
  String get fcPurgeNone => 'Nada caducado';

  @override
  String get fcExpiredTag => 'Caducada (sin registrar)';

  @override
  String get errVisitDateFormat => 'La fecha de consulta debe ser yyyy-MM-dd';

  @override
  String get errVisitFollowupDateFormat =>
      'La fecha de revisión debe ser yyyy-MM-dd';

  @override
  String get errMetricDateFormat => 'La fecha de medición debe ser yyyy-MM-dd';

  @override
  String get errMetricTypeEmpty => 'El tipo de indicador es obligatorio';

  @override
  String get errMetricValueEmpty => 'El valor es obligatorio';

  @override
  String errMedTimesCount(Object max) {
    return 'Las tomas diarias deben ser de 1 a $max';
  }

  @override
  String get errMedTimeFormat => 'La hora debe ser HH:mm';

  @override
  String get errMedStartDateFormat => 'La fecha de inicio debe ser yyyy-MM-dd';

  @override
  String get errMedEndDateFormat => 'La fecha de fin debe ser yyyy-MM-dd';

  @override
  String get errMedEndBeforeStart =>
      'La fecha de fin no puede ser anterior a la de inicio';

  @override
  String get errExamDateFormat => 'La fecha del análisis debe ser yyyy-MM-dd';

  @override
  String get errExamKindEmpty => 'El tipo de análisis es obligatorio';

  @override
  String get errItemKindEmpty => 'El tipo es obligatorio';

  @override
  String get errItemRefEmpty => 'El objeto es obligatorio';

  @override
  String get errItemNameEmpty => 'El nombre del objeto es obligatorio';

  @override
  String get errItemCategoryEmpty => 'La categoría es obligatoria';

  @override
  String get errItemQuantityMin => 'La cantidad debe ser ≥ 1';

  @override
  String get errItemReturnDaysMin =>
      'Los días de devolución/prueba deben ser ≥ 1';

  @override
  String get errItemStatusEmpty => 'El estado es obligatorio';

  @override
  String get errItemNotFound => 'Objeto no encontrado o eliminado';

  @override
  String get errEventTypeEmpty => 'El tipo de evento es obligatorio';

  @override
  String get errEventDateFormat => 'La fecha debe ser yyyy-MM-dd';

  @override
  String get errEventReturnDateFormat =>
      'La fecha de devolución prevista debe ser yyyy-MM-dd';

  @override
  String get errIcatNameEmpty => 'El nombre de la categoría es obligatorio';

  @override
  String get errIcatKindEmpty => 'El tipo es obligatorio';

  @override
  String get errSchTitleEmpty => 'El título es obligatorio';

  @override
  String get errSchDateFormat => 'La fecha debe ser yyyy-MM-dd';

  @override
  String get errSchTimeFormat => 'La hora debe ser HH:mm';

  @override
  String get errSchKindUnknown => 'Tipo desconocido';

  @override
  String get errSchRepeatUnknown => 'Repetición desconocida';

  @override
  String get errVltSiteEmpty => 'El nombre es obligatorio';

  @override
  String get errVltUserEmpty => 'La cuenta es obligatoria';

  @override
  String get errVltSecretEmpty => 'El secreto/número es obligatorio';

  @override
  String get errVltTypeUnknown => 'Tipo de entrada desconocido';

  @override
  String get errVltTotpBase32 => 'El secreto TOTP debe ser Base32';

  @override
  String get errMkPassSet =>
      'La frase maestra ya está configurada (usa Cambiar frase)';

  @override
  String get errMkPassUnset => 'La frase maestra aún no está configurada';

  @override
  String get errMkUnavailable =>
      'Cifrado no listo; restaura con la frase maestra';

  @override
  String get errGkInviteBad => 'Código de invitación incorrecto o sobre dañado';

  @override
  String get errGkEnvelopeBad =>
      'No se pudo abrir el sobre del grupo (clave no coincidente o no destinatario)';

  @override
  String get errGkContentBad => 'Contenido del sobre del grupo no válido';

  @override
  String get errCbKeyUnavailable =>
      'Cifrado no listo (restaura primero con la frase)';

  @override
  String get errCbFormatBad =>
      'El formato del contenido de la copia no coincide';

  @override
  String get errNetUnreachable =>
      'No se puede conectar con el servidor. Comprueba la conexión de red y la dirección del servidor. Si el error persiste justo después de instalar la app, permite el acceso a red en los ajustes del sistema (Datos inalámbricos / Red local) e inténtalo de nuevo.';

  @override
  String get errMedNameEmpty => 'El nombre del medicamento es obligatorio';

  @override
  String get errMemberNameEmpty => 'El nombre del miembro no puede estar vacío';

  @override
  String get errGkPhotoFekFail =>
      'Fallo al desenvolver la clave de foto (clave local no coincidente); restaura las claves antes de compartir';

  @override
  String get errSyncNotConfigured =>
      'Configura primero la dirección del servidor y el token';

  @override
  String get errE2eeAlreadyEnabled =>
      'E2EE ya está habilitado en el servidor — toca «Desbloquear con frase maestra» e introduce la frase original. Rehabilitar generaría una clave nueva y los datos antiguos serían ilegibles';

  @override
  String get errE2eeLocalDataNoEnvelope =>
      'Este dispositivo tiene datos cifrados con una clave antigua, pero el servidor no tiene el sobre correspondiente. Rehabilitar los haría ilegibles de forma permanente. Conéctate al servidor original (cambia de cuenta e introduce la frase original) o elige «Borrar datos locales»';

  @override
  String get errE2eeOtherDeviceEnabled =>
      'Otro dispositivo habilitó E2EE primero. Toca «Desbloquear con frase maestra» y usa la frase original — rehabilitar haría ilegibles los datos antiguos';

  @override
  String get errE2eeEnvelopeMissing =>
      'No hay sobre de clave en el servidor (habilítalo primero en el dispositivo original)';

  @override
  String get errE2eeEnvelopeIncomplete =>
      'El sobre del servidor está incompleto (falta wrapped_dek)';

  @override
  String get errE2eeRecoveryUnsupported =>
      'La versión del servidor no admite códigos de recuperación — actualiza primero el servidor';

  @override
  String get errE2eeRecoveryEnvelopeMissing =>
      'No hay sobre de código de recuperación en el servidor (genéralo primero en el dispositivo original)';

  @override
  String get errE2eeRecoveryEnvelopeIncomplete =>
      'El sobre de recuperación del servidor está incompleto (falta wrapped_dek)';

  @override
  String get errE2eeNoLocalRecoveryEnvelope =>
      'No hay sobre de recuperación en este dispositivo';

  @override
  String get errE2eeKeyMismatchServer =>
      'La clave local no coincide con el sobre del servidor y la frase no puede descifrarlo. La clave local antigua quedó deshabilitada; desbloquea con la frase maestra actual del servidor o usa un código de recuperación';

  @override
  String get errE2eePassWrong =>
      'Frase incorrecta (también se probó el sobre del servidor). Si la cambiaste recientemente en otro dispositivo, introduce la más reciente; si falla, revisa la red y reintenta';

  @override
  String get errE2eeLockedHint =>
      'Bloqueado — introduce la frase maestra para desbloquear y sincronizar automáticamente';

  @override
  String get errE2eeDecryptMismatch =>
      'Fallo de descifrado: la clave local no coincide con el texto cifrado del servidor — en dispositivo nuevo o tras reinstalar, usa «Desbloquear con frase maestra»';

  @override
  String get errGroupKeyEnvelopeMissing =>
      'Falta el sobre de clave de grupo en este dispositivo — vuelve a unirte con un código de invitación';

  @override
  String errGroupMemberKeysMissing(String count) {
    return 'Faltan claves públicas de identidad de miembros ($count) — rotación cancelada';
  }

  @override
  String get errGroupMemberKeysUnavailable =>
      'No se pueden obtener las claves públicas de los miembros — rotación no disponible';

  @override
  String get errGroupInviteEnvelopeMissing =>
      'A la invitación le falta el sobre de clave';

  @override
  String get errGroupKeyNotReady =>
      'Te uniste al grupo, pero la clave de grupo aún no está lista';

  @override
  String get errGroupKeyUnavailable =>
      'Clave de grupo no disponible — vuelve a entrar al grupo';

  @override
  String get errSubCategoryCreateFailed => 'No se pudo crear la categoría';

  @override
  String get errGkInviteNoEnvelope =>
      'La invitación no tiene sobre de clave; pide al propietario una nueva invitación';

  @override
  String get errGkJoinKeysPending =>
      'Te uniste al grupo, pero su clave aún no está lista; reintenta la sincronización o pide al propietario rotar y volver a invitar';

  @override
  String get errGkRotateMembersMissing =>
      'Algunos miembros no tienen clave pública de identidad; rotación cancelada; pídeles completar la configuración de claves primero';

  @override
  String get forgetTitle => 'Notas efímeras';

  @override
  String get forgetLocalOnly => 'Solo este dispositivo';

  @override
  String get forgetHint => 'Anótalo — se quemará al vencer…';

  @override
  String get forgetAdd => 'Anotar (TTL por defecto)';

  @override
  String get forgetOptions => 'Opciones de la nota';

  @override
  String get forgetDirectionLabel => 'Dirección';

  @override
  String get forgetDirNone => 'Ninguna';

  @override
  String get forgetDirOut => 'Prestado';

  @override
  String get forgetDirIn => 'Tomado prestado';

  @override
  String get forgetAmountLabel => 'Importe (opcional)';

  @override
  String get forgetAmountInvalid => 'Importe no válido';

  @override
  String get forgetNeedContent => 'Escribe algo primero';

  @override
  String get forgetSave => 'Guardar';

  @override
  String get forgetTtlLabel => 'Conservar por';

  @override
  String forgetTtlDays(Object days) {
    return '$days d';
  }

  @override
  String get forgetTtlCustom => 'Personalizado';

  @override
  String forgetTtlCustomLabel(Object max) {
    return 'Días (1-$max)';
  }

  @override
  String forgetTtlInvalid(Object max) {
    return 'Los días deben estar entre 1 y $max';
  }

  @override
  String get forgetSaveOptions => 'Guardar opciones';

  @override
  String get forgetEmpty => 'Nada pendiente — anota algo; se quemará al vencer';

  @override
  String get forgetBurnToday => 'Se quema hoy';

  @override
  String get forgetBurnTomorrow => 'Se quema mañana';

  @override
  String forgetBurnInDays(Object days) {
    return '$days d restantes';
  }

  @override
  String get forgetBurnNow => 'Quemándose';

  @override
  String get forgetSettleTooltip => 'Liquidar (quemar ahora)';

  @override
  String get forgetBurned => 'Quemada';

  @override
  String forgetAdded(Object days) {
    return 'Anotado — se quema en $days d';
  }

  @override
  String get vltTypePasskey => 'Passkey';

  @override
  String get vltSitePasskey => 'Web o servicio';

  @override
  String get vltFieldRecovery => 'Códigos de recuperación (opcional)';

  @override
  String get vltAuthenticator => 'Passkey guardado en';

  @override
  String get vltAuthIcloud => 'iCloud Keychain';

  @override
  String get vltAuthBrowser => 'Navegador o teléfono';

  @override
  String get vltAuthHardware => 'Llave de seguridad física';

  @override
  String get vltAuthManager => 'Gestor de contraseñas';

  @override
  String get vltAuthOther => 'Otro';

  @override
  String get accE2eeIgnoreBtn => 'Ignorar filas antiguas';

  @override
  String get placeKindName => 'Lugares';

  @override
  String get placeAddAction => 'Añadir lugar';

  @override
  String get placeEmpty =>
      'Aún no hay lugares guardados — restaurantes, rincones, cualquier sitio que ames';

  @override
  String get placeGroupUngrouped => 'Sin grupo';

  @override
  String get placeFormAdd => 'Añadir lugar';

  @override
  String get placeFormEdit => 'Editar lugar';

  @override
  String get placeFieldName => 'Nombre del lugar';

  @override
  String get placeFieldNote => 'Nota (opcional)';

  @override
  String get placeFieldGroup => 'Grupo (opcional)';

  @override
  String get placeAdded => 'Guardado';

  @override
  String get placeUpdated => 'Actualizado';

  @override
  String get placeDeleted => 'Eliminado';

  @override
  String placeDeleteConfirm(Object name) {
    return '¿Eliminar «$name»?';
  }

  @override
  String get placeDeleteImpact =>
      'Solo se elimina este favorito; el resto de datos no se ve afectado.';

  @override
  String get clPageTitle => 'Listas';

  @override
  String get clCreate => 'Nueva lista';

  @override
  String get clPresetSection => 'Listas predefinidas';

  @override
  String get clMySection => 'Mis listas';

  @override
  String get clMyEmpty =>
      'Aún no hay listas propias — viaje, revisión de proyectos… toca abajo para crear';

  @override
  String clSubtitle(Object n) {
    return '$n elementos';
  }

  @override
  String clSubtitleRich(Object n) {
    return '$n elementos · con notas de uso';
  }

  @override
  String get clCreateTitle => 'Nueva lista';

  @override
  String clEditTitle(Object t) {
    return 'Editar «$t»';
  }

  @override
  String get clFieldTitle => 'Título de la lista';

  @override
  String get clFieldItem => 'Elemento';

  @override
  String get clFieldDetail => 'Nota (opcional — cómo hacerlo / precauciones)';

  @override
  String get clAddItem => 'Añadir elemento';

  @override
  String get clEdit => 'Editar lista';

  @override
  String get clResetChecks => 'Reiniciar marcas';

  @override
  String get clResetDone => 'Reiniciada — lista para la próxima pasada';

  @override
  String get clCreated => 'Lista creada';

  @override
  String get clSaved => 'Lista guardada';

  @override
  String get clGone => 'Lista no encontrada (puede haber sido eliminada)';

  @override
  String get clErrTitleEmpty => 'El título no puede estar vacío';

  @override
  String get clErrNoItems => 'Se requiere al menos un elemento';

  @override
  String get placeFieldAddress => 'Dirección (opcional)';

  @override
  String get placeFieldAddressHint =>
      'p. ej. Av. Zhongshan 88 (toca para navegar)';

  @override
  String get placeFieldCoord => 'Coordenadas (opcional)';

  @override
  String get placeFieldCoordHint =>
      'Pega un enlace de mapa compartido o coordenadas, p. ej. 39.9042, 116.4074';

  @override
  String get albumTitle => 'Biblioteca';

  @override
  String get albumEmpty =>
      'Nada aún — toca + para añadir (foto / vídeo / audio / archivo, cifrado de extremo a extremo)';

  @override
  String get albumAddPhoto => 'Añadir recuerdo';

  @override
  String get albumRecStart => 'Iniciar grabación';

  @override
  String get albumRecRunning => 'Grabando… pulsa «Detener» para guardar';

  @override
  String get albumRecHint =>
      'La grabación se cifra y se guarda en Recuerdos (visible solo en este dispositivo y los sincronizados)';

  @override
  String get albumFormatsHint =>
      'Archivos: PDF / Word / Excel / PPT / TXT / Markdown / CSV / JSON / ZIP; audio y vídeo: MP3 / M4A / WAV / MP4 / MOV y más; hasta 128MB cada uno, cifrado de extremo a extremo';

  @override
  String get attachSectionTitle => 'Adjuntos (cifrado de extremo a extremo)';

  @override
  String get attachOcrHint =>
      'Toca una foto para verla — reconocimiento de texto disponible en la vista previa';

  @override
  String get attachAddPhoto => 'Foto';

  @override
  String get attachAddVideo => 'Vídeo';

  @override
  String get attachAddRec => 'Audio';

  @override
  String get attachAddFile => 'Archivo';

  @override
  String get attachAdd => 'Añadir adjunto';

  @override
  String get attachOpen => 'Abrir';

  @override
  String attachBadType(Object ext) {
    return 'Tipo .$ext no soportado (PDF/Office/TXT/ZIP etc.)';
  }

  @override
  String get attachRec => 'Grabar';

  @override
  String get attachRecStop => 'Detener';

  @override
  String get attachMicDenied =>
      'Permiso de micrófono denegado (permítelo en ajustes del sistema y reintenta)';

  @override
  String get attachVideo => 'Vídeo';

  @override
  String get attachTooLarge =>
      'El archivo supera el límite de 128MB (elige un recorte más corto o comprime)';

  @override
  String get videoSourceTitle => 'Elige el origen del vídeo';

  @override
  String get videoSourceRecord => 'Grabar vídeo';

  @override
  String get videoSourceFromGallery => 'De la galería';

  @override
  String get videoSourceFilter => 'Archivos de vídeo';

  @override
  String mapOpenIn(Object a) {
    return 'Abrir «$a» en mapas';
  }

  @override
  String get mapOpenFailed => 'No se pudo abrir mapas (¿app no instalada?)';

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
      'Toca esta notificación para parar la campana';

  @override
  String get rebootHintTitle => 'Sobre los recordatorios tras un reinicio';

  @override
  String get rebootHintBody =>
      'Algunos sistemas (p. ej. Xiaomi/Redmi) impiden que las apps se inicien solas tras reiniciar, por lo que los recordatorios programados pueden dejar de sonar o notificar. Si ocurre, permite el inicio automático de esta app en los ajustes del sistema para restaurarlos. Mientras no reinicies, los recordatorios funcionan con normalidad. La decisión es tuya.';

  @override
  String get clCopy => 'Copiar lista';

  @override
  String get clCopied => 'Copiado a Mis listas — renómbrala como quieras';

  @override
  String get clCopySuffix => ' (copia)';

  @override
  String get clExpandAll => 'Expandir todo';

  @override
  String get clCollapseAll => 'Contraer todo';

  @override
  String get clResetPreset => 'Restablecer a predefinida';

  @override
  String get clResetPresetConfirm =>
      'Solo esta lista se restablece: título y elementos vuelven al preajuste de fábrica; las marcas actuales y tus ediciones se descartan.';

  @override
  String get overviewIncomeStructure => 'Estructura de ingresos';

  @override
  String get overviewExpenseLayers => 'Capas de gasto';

  @override
  String get overviewFixedExpense => 'Gastos fijos';

  @override
  String get overviewVariableExpense => 'Gastos variables';

  @override
  String get overviewFixedTag => 'Fijo';

  @override
  String get overviewTrend => 'Tendencias';

  @override
  String get overviewCashFlow => 'Flujo de caja';

  @override
  String get overviewNetWorth => 'Patrimonio neto';

  @override
  String get accountsAssets => 'Activos';

  @override
  String get accountsLiabilities => 'Pasivos';

  @override
  String get kindCounterparty => 'Contraparte';

  @override
  String get ledgerSegOverview => 'Resumen';

  @override
  String get ledgerSegDetail => 'Detalle';

  @override
  String get ledgerSegAccounts => 'Cuentas';

  @override
  String get filterBooks => 'Libros';

  @override
  String get filterAccounts => 'Cuentas';

  @override
  String get filterPeriodWeek => 'Semana';

  @override
  String get filterPeriodMonth => 'Mes';

  @override
  String get filterPeriodQuarter => 'Trimestre';

  @override
  String get filterPeriodYear => 'Año';

  @override
  String get bookHidden => 'Oculto';

  @override
  String get bookShow => 'Mostrar';

  @override
  String get bookHide => 'Ocultar';

  @override
  String get accHidden => 'Oculto';

  @override
  String get accShow => 'Mostrar';

  @override
  String get accHide => 'Ocultar';

  @override
  String get bookClosed => 'Cerrado';

  @override
  String get prefWeekStart => 'La semana empieza en';

  @override
  String get prefWeekStartMon => 'Lunes';

  @override
  String get prefWeekStartSun => 'Domingo';

  @override
  String get admCancel => 'Cancelar';

  @override
  String get admCopy => 'Copiar';

  @override
  String get admOk => 'Aceptar';

  @override
  String get admUserEmail => 'Correo';

  @override
  String get formDiscardChangesHint =>
      'Este formulario tiene cambios sin guardar. ¿Descartarlos?';

  @override
  String get formDiscardChangesConfirm => 'Descartar';

  @override
  String get categoryTier1 => 'Categoría';

  @override
  String get hierarchyCardTitle => 'Distribución por necesidades';

  @override
  String get categoryTier2 => 'Subcategoría (opcional)';

  @override
  String get categoryTier2None => 'Solo nivel superior';

  @override
  String get regConfiguring => 'Configurando el cifrado de extremo a extremo…';

  @override
  String get accStatusTierExpiry => 'Válido hasta';

  @override
  String get entTierNoExpiry => 'Permanente';

  @override
  String get loginProgress => 'Iniciando sesión…';

  @override
  String syncProgressBanner(Object count) {
    return 'Sincronizando datos… ($count filas descargadas)';
  }

  @override
  String get helpDataCollectionTitle => 'Recopilación de información personal';

  @override
  String get helpDataSharingTitle => 'Compartición con terceros';

  @override
  String get helpPermissionsTitle => 'Permisos del sistema';

  @override
  String get helpDisclaimerTitle => 'Aviso legal';

  @override
  String get helpDcCollectGroup => 'Información que recopilamos';

  @override
  String get helpDcNotCollectGroup => 'Información que nunca recopilamos';

  @override
  String get helpDcLogsGroup => 'Registros (rotación de 30 días)';

  @override
  String get helpDcRowEmail => 'Correo electrónico';

  @override
  String get helpDcRowEmailP =>
      'Registro, verificación de inicio de sesión, recuperación de cuenta y avisos del servicio';

  @override
  String get helpDcRowUsage =>
      'Uso (bytes de almacenamiento / número de filas)';

  @override
  String get helpDcRowUsageP => 'Gestión de cuotas y visualización del uso';

  @override
  String get helpDcRowActive => 'Última actividad';

  @override
  String get helpDcRowActiveP =>
      'Operación del servicio y cálculo del periodo de espera del kit de emergencia';

  @override
  String get helpDcRowDevice => 'Plataforma y nombre del dispositivo';

  @override
  String get helpDcRowDeviceP =>
      'Gestión de dispositivos (visible en «Mis dispositivos»)';

  @override
  String get helpDcRowProfile => 'Apodo y avatar';

  @override
  String get helpDcRowProfileP =>
      'Reconocimiento entre miembros del grupo familiar (almacenado con cifrado de extremo a extremo)';

  @override
  String get helpDcRowOcr => 'Comentarios sobre el reconocimiento';

  @override
  String get helpDcRowOcrP =>
      'Solo cuando envías activamente un correo de comentarios — los documentos adjuntos se usan solo para mejorar el reconocimiento';

  @override
  String get helpDcNoContent => 'El contenido de tus datos';

  @override
  String get helpDcNoContentP =>
      'Cifrado de extremo a extremo: el servidor no puede leerlo';

  @override
  String get helpDcNoContacts => 'Contactos / ubicación / información de fotos';

  @override
  String get helpDcNoContactsP => 'Nunca se recopila ni se sube';

  @override
  String get helpDcNoTrackers =>
      'Identificadores publicitarios / IDs de dispositivo';

  @override
  String get helpDcNoTrackersP => 'Nunca se recopilan';

  @override
  String get helpDcNoBehavior =>
      'Seguimiento de comportamiento / flujos de clics';

  @override
  String get helpDcNoBehaviorP =>
      'Nunca se recopila; sin analíticas de terceros';

  @override
  String get helpDcRowLog => 'Dirección IP y ruta de la solicitud';

  @override
  String get helpDcRowLogP =>
      'Solo para resolución de problemas de seguridad; se elimina automáticamente a los 30 días';

  @override
  String get helpDcRequired => 'Necesario';

  @override
  String get helpDcOptional => 'Opcional';

  @override
  String get helpDcFooter =>
      'Esta lista se elabora conforme al artículo 17 de la Ley de Protección de Información Personal de la RPC. Consulta la Política de privacidad para más detalles.';

  @override
  String get helpDsIntro =>
      'Salvo los casos siguientes, no facilitamos tu información personal a ningún tercero.';

  @override
  String get helpDsMail => 'Envío de correo (Aliyun)';

  @override
  String get helpDsMailP =>
      'Finalidad: enviar códigos de verificación, códigos de emparejamiento y avisos del kit de emergencia. Compartido: la dirección de correo del destinatario. Usamos Aliyun DirectMail como canal de envío.';

  @override
  String get helpDsPay => 'Proveedores de pago (Apple / Google / Paddle)';

  @override
  String get helpDsPayP =>
      'Finalidad: procesar pagos de suscripción. Compartido: información del pedido (nunca el contenido de tus datos). El pago lo gestiona directamente el proveedor; no almacenamos credenciales de pago.';

  @override
  String get helpDsNoSell => 'No vendemos datos';

  @override
  String get helpDsNoSellP =>
      'Nunca vendemos ni comerciamos con tu información personal.';

  @override
  String get helpDsNoAds => 'Sin publicidad';

  @override
  String get helpDsNoAdsP =>
      'Sin anuncios, sin SDK de analíticas de terceros, sin seguimiento de comportamiento.';

  @override
  String get helpDsNoTrain => 'Sin entrenamiento de IA';

  @override
  String get helpDsNoTrainP =>
      'Tus datos están cifrados de extremo a extremo; no podemos acceder a ellos, y mucho menos usarlos para entrenar modelos.';

  @override
  String get helpPermCamera => 'Cámara (tomar foto)';

  @override
  String get helpPermCameraP =>
      'Solo cuando tomas una foto para un adjunto; nunca en segundo plano.';

  @override
  String get helpPermPhotos => 'Fototeca (elegir foto)';

  @override
  String get helpPermPhotosP =>
      'Al añadir adjuntos; solo las fotos que eliges, nunca un escaneo completo.';

  @override
  String get helpPermNotif =>
      'Notificaciones (recordatorios de agenda / medicación)';

  @override
  String get helpPermNotifP =>
      'Recordatorios locales generados en el dispositivo; sin comunicación de red.';

  @override
  String get helpPermNetwork => 'Red (sincronización de datos)';

  @override
  String get helpPermNetworkP =>
      'Se comunica con el servidor de sincronización en la nube — para la sincronización y copia cifradas de extremo a extremo.';

  @override
  String get helpPermBiometric => 'Biometría (Face ID / huella)';

  @override
  String get helpPermBiometricP =>
      'Solo invoca la verificación biométrica del sistema: la app nunca recopila ni almacena datos de huella o rostro y solo recibe un resultado de éxito/fallo; la credencial de desbloqueo permanece en el almacenamiento seguro del sistema.';

  @override
  String get helpPermFooter =>
      'Estos son todos los permisos del sistema que solicita esta app. Nunca pedimos: contactos, ubicación en segundo plano ni lectura del portapapeles en segundo plano.';

  @override
  String get helpDiscHealth => 'Registros de salud';

  @override
  String get helpDiscHealthP =>
      'Las funciones de salud solo registran, recuerdan y archivan consultas, medicamentos y pruebas. No constituyen consejo médico, diagnóstico ni tratamiento. Consulta a un médico titulado para cualquier cuestión de salud.';

  @override
  String get helpDiscSecurity => 'Seguridad de los datos';

  @override
  String get helpDiscSecurityP =>
      'Tus datos están protegidos con cifrado de extremo a extremo. Guarda bien tu contraseña maestra y la frase de recuperación: si las pierdes, los datos del servidor no se pueden recuperar. Exporta copias de seguridad con regularidad.';

  @override
  String get helpDiscAvail => 'Disponibilidad del servicio';

  @override
  String get helpDiscAvailP =>
      'Tus datos viven por defecto en tu dispositivo; una caída de la nube no afecta al registro ni a la consulta en este dispositivo. La responsabilidad por interrupciones queda limitada a las tarifas pagadas en los 12 meses anteriores.';

  @override
  String get helpDiscUser => 'Tu responsabilidad';

  @override
  String get helpDiscUserP =>
      'Eres responsable de la exactitud de los datos que introduces. No utilices esta app para almacenar contenido ilegal.';

  @override
  String get helpDiscScope => 'Alcance del aviso';

  @override
  String get helpDiscScopeP =>
      'En la medida máxima permitida por la ley, no respondemos por daños indirectos o lucro cesante. La pérdida de datos por olvido de la contraseña es una propiedad del cifrado de extremo a extremo y no es indemnizable.';

  @override
  String get helpDocBackupTitle => 'Copia y exportación';

  @override
  String get helpDocBackupBody =>
      'Todos los datos pueden exportarse en cualquier momento como JSON/CSV en tu dispositivo. Los datos en la nube están cifrados de extremo a extremo y el servidor no puede leerlos; los archivos exportados no están cifrados: guárdalos en un lugar seguro.';

  @override
  String get helpDocSubTitle => 'Suscripción y cuota';

  @override
  String get helpDocSubBody =>
      'Todos los datos viven por defecto en tu dispositivo: la app funciona nada más instalarla. La sincronización y copia en la nube llegan con la suscripción, con distintos niveles de almacenamiento. Consulta tu nivel y uso en Administrar → Suscripción.';

  @override
  String storageRowsCountN(Object n) {
    return '$n registros';
  }

  @override
  String get consentGateTitle => 'Bienvenido a Abscondix';

  @override
  String get consentGatePrivacy => 'Puntos clave de la Política de Privacidad';

  @override
  String get consentGateP1 =>
      'Solo recopilamos tu correo (para registro) y metadatos de uso — el contenido de tus datos está cifrado en tu dispositivo, ilegible para el servidor';

  @override
  String get consentGateP2 =>
      'Sin anuncios, sin rastreo, sin análisis de terceros, sin venta de datos';

  @override
  String get consentGateP3 =>
      'Esta app incluye registros de salud (datos personales sensibles, se requiere consentimiento separado al primer uso)';

  @override
  String get consentGateWarn => 'Aviso Importante';

  @override
  String get consentGateWarnBody =>
      'Tu frase maestra y código de recuperación de 12 palabras solo existen en tus dispositivos — si los pierdes, los datos en la nube no se pueden recuperar (propiedad del cifrado de extremo a extremo). Guarda tu código de recuperación.';

  @override
  String get consentGatePrivacyLink => 'Política de Privacidad completa';

  @override
  String get consentGateTermsLink => 'Términos del Servicio';

  @override
  String get consentGateAgree => 'Aceptar y continuar';

  @override
  String get consentGateDisagree => 'No aceptar';

  @override
  String get consentGateDisagreeTitle => 'Se requiere consentimiento';

  @override
  String get consentGateDisagreeBody =>
      'Abscondix requiere que comprendas y aceptes la Política de Privacidad y los Términos del Servicio antes de usar. Puedes revisarlos en el Centro de Ayuda.';

  @override
  String get consentGateDisagreeRetry => 'Revisar de nuevo';

  @override
  String get consentGateExit => 'Salir';

  @override
  String get regConsentLabel =>
      'He leído y acepto los Términos del Servicio y la Política de Privacidad, y entiendo que el cifrado de extremo a extremo significa que perder la frase = datos en la nube irrecuperables';

  @override
  String get healthConsentBarHint =>
      'Los datos de salud son información personal sensible, cifrados de extremo a extremo solo en tus dispositivos y nube cifrada. Puedes eliminar todos los registros de salud en cualquier momento.';

  @override
  String get healthConsentBarExpand => 'Ver aviso completo';

  @override
  String get regConsentRequired =>
      'Marque la casilla de consentimiento para continuar';

  @override
  String get fbEmailIntro =>
      '¿Tiene un problema o una sugerencia? Escríbanos por correo electrónico. El correo no depende de nuestro servidor y funciona incluso durante las caídas.';

  @override
  String get fbOpenMail => 'Abrir la aplicación de correo';

  @override
  String get fbCopyAddress => 'Copiar la dirección de correo';

  @override
  String get fbCopied => 'Copiado: péguelo en su aplicación de correo';

  @override
  String get fbEmailNote =>
      'Su correo no pasa por nuestros servidores. Adjunte capturas directamente en su aplicación de correo si lo necesita.';

  @override
  String get fbMailSubject => 'Comentarios de Abscondix';

  @override
  String get diagLogTile => 'Exportar registro de diagnóstico';

  @override
  String get diagLogIntro =>
      'Los registros de diagnóstico contienen solo información técnica (errores, trazas de pila, nombres de módulos y marcas de tiempo), ninguno de tus datos. Se conservan localmente 30 días. Adjunta el archivo exportado a un correo de comentarios para ayudarnos a diagnosticar problemas.';

  @override
  String get diagLogConfirm => 'Exportar';

  @override
  String get diagLogEmpty => 'Aún no hay registros para exportar';

  @override
  String diagLogDone(String where) {
    return 'Registro de diagnóstico exportado: $where';
  }

  @override
  String get diagLogWhereShared =>
      'panel de compartir (la ubicación que elegiste al guardar en Archivos en iOS)';

  @override
  String get diagLogWhereDownload =>
      'descarga del navegador (carpeta Descargas)';

  @override
  String diagLogFailed(String error) {
    return 'Error al exportar: $error';
  }

  @override
  String fbMailBody(String version, String platform, String language) {
    return 'Describa su problema o sugerencia:\n\n\n—\nVersión de la app: $version\nPlataforma: $platform\nIdioma: $language';
  }

  @override
  String entValidityLabel(String value) {
    return 'Validez: $value';
  }

  @override
  String get entValidityPermanent => 'Permanente';

  @override
  String entValidityUntil(String date) {
    return 'Hasta $date';
  }
}
