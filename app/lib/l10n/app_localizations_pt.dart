// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Abscondix';

  @override
  String get navLedger => 'Finanças';

  @override
  String get navItems => 'Itens';

  @override
  String get vltEmpty => 'Nenhuma credencial salva';

  @override
  String get vltSharedBadge => 'Compartilhado pela família';

  @override
  String get vltSharedReadonly =>
      'Entradas compartilhadas pela família são somente leitura; copiar funciona. Edições são feitas pelo dono (gerencie em Compartilhamento familiar)';

  @override
  String sharedBadgeN(Object n, Object name) {
    return '$name +$n';
  }

  @override
  String get sharedBadgeOwner => 'por ';

  @override
  String get loadingCategories => 'Carregando categorias…';

  @override
  String get shareTreeMemberHint =>
      'Itens marcados como «Compartilhado pelo dono» são o escopo compartilhado do dono do grupo (para todos); abaixo você pode marcar seu próprio conteúdo para compartilhar';

  @override
  String get shareTreeReadOnlyHint =>
      'Membro somente leitura: você vê os escopos compartilhados, mas não pode alterá-los';

  @override
  String shareScopeBulkOnTitle(Object name) {
    return 'Compartilhar «$name»';
  }

  @override
  String get shareScopeBulkOnConfirm =>
      'Todo o conteúdo existente e adições futuras deste escopo serão compartilhados com o grupo. Continuar?';

  @override
  String shareScopeBulkOffTitle(Object name) {
    return 'Parar de compartilhar «$name»';
  }

  @override
  String get shareScopeBulkOffConfirm =>
      'Todo o conteúdo deste escopo será removido do grupo. Continuar?';

  @override
  String get vltAdd => 'Adicionar credencial';

  @override
  String get vltEdit => 'Editar credencial';

  @override
  String get vltSite => 'Site (ex. alguma loja)';

  @override
  String get vltUsername => 'Usuário';

  @override
  String get vltPassword => 'Senha';

  @override
  String get vltTypePassword => 'Senha';

  @override
  String get vltTypeIdCard => 'Documento de identidade';

  @override
  String get vltTypeTotp => '2FA';

  @override
  String get vltTypeBankCard => 'Cartão bancário';

  @override
  String get vltTypeSshKey => 'Chave SSH';

  @override
  String get vltSiteIdCard => 'Nome do documento (ex. passaporte)';

  @override
  String get vltSiteTotp => 'Serviço';

  @override
  String get vltSiteBankCard => 'Banco';

  @override
  String get vltSiteSshKey => 'Finalidade/host';

  @override
  String get vltUserHolder => 'Nome/titular';

  @override
  String get vltUserSsh => 'Usuário';

  @override
  String get vltFieldNumber => 'Número do documento';

  @override
  String get vltFieldTotpSecret => 'Segredo TOTP (Base32)';

  @override
  String get vltFieldCardNo => 'Número do cartão';

  @override
  String get vltFieldPrivateKey => 'Chave privada';

  @override
  String get vltValidUntil => 'Válido até';

  @override
  String get vltIssuer => 'Emissor';

  @override
  String get vltCardType => 'Tipo de cartão (débito/crédito)';

  @override
  String get vltUrl => 'URL';

  @override
  String get vltNote => 'Nota (opcional)';

  @override
  String get vltGenerate => 'Gerar';

  @override
  String get vltCheckOne => 'Verificar vazamento';

  @override
  String get vltCheckAll => 'Verificar todas';

  @override
  String get vltCheckNone => 'Não há senhas para verificar';

  @override
  String get vltSafe => 'Não encontrada em vazamentos conhecidos';

  @override
  String get vltCopy => 'Copiar senha';

  @override
  String get vltSaved => 'Salvo';

  @override
  String get vltUpdated => 'Atualizada';

  @override
  String get vltLockedHint => 'Cofre bloqueado — digite a senha mestra';

  @override
  String get vltPlainWarning =>
      'E2EE desligado: senhas armazenadas em texto simples neste dispositivo. Ative o E2EE em Gerenciar.';

  @override
  String vltPwnedCount(Object n) {
    return '$n senha(s) encontrada(s) em vazamentos!';
  }

  @override
  String vltPwned(Object n) {
    return 'Comprometida ($n ocorrências)';
  }

  @override
  String vltCopied(Object s) {
    return 'Copiada — a área de transferência limpa em ${s}s';
  }

  @override
  String get vltTotpWaitSecret =>
      'Digite um segredo válido para ver o código ao vivo';

  @override
  String get vltTotpCopied => 'Copiado';

  @override
  String get vltHealthEntry => 'Checagem de saúde do cofre';

  @override
  String vltHealthProgress(Object n, Object m) {
    return 'Verificando $n/$m…';
  }

  @override
  String vltCheckNetFail(Object n) {
    return '$n verificação(ões) falharam (rede)';
  }

  @override
  String get schEmpty => 'Sem eventos';

  @override
  String get schAdd => 'Adicionar';

  @override
  String get schEdit => 'Editar compromisso';

  @override
  String get schTitle => 'Título';

  @override
  String get schTitleRequired => 'O título não pode ficar vazio';

  @override
  String get schNote => 'Nota (opcional)';

  @override
  String get schKind => 'Tipo';

  @override
  String get schKindTodo => 'Tarefa';

  @override
  String get schKindEvent => 'Evento';

  @override
  String get schKindAnniversary => 'Aniversário';

  @override
  String get schRepeat => 'Repetir';

  @override
  String get schRepeatLabel => 'Repete';

  @override
  String get schRepNone => 'Nunca';

  @override
  String get schRepDaily => 'Diário';

  @override
  String get schRepWeekly => 'Semanal';

  @override
  String get schRepMonthly => 'Mensal';

  @override
  String get schRepYearly => 'Anual';

  @override
  String get schRemind => 'Lembrar (no app)';

  @override
  String get schRemindOff => 'Desligado';

  @override
  String schRemindAt(Object m) {
    return '$m min antes';
  }

  @override
  String get schOverdue => 'Atrasado';

  @override
  String get schToday => 'Hoje';

  @override
  String get schUpcoming => 'Próximos';

  @override
  String get schDone => 'Concluído';

  @override
  String get schAllDay => 'Dia todo';

  @override
  String schDatePick(Object d) {
    return 'Data $d';
  }

  @override
  String schCountdown(Object d, Object h, Object m) {
    return 'em ${d}d ${h}h ${m}min';
  }

  @override
  String schCountdownHm(Object h, Object m) {
    return 'em ${h}h ${m}min';
  }

  @override
  String schCountdownM(Object m) {
    return 'em ${m}min';
  }

  @override
  String schRemindTooClose(Object m) {
    return 'A hora do lembrete já passou ou está próxima demais (margem $m min) — lembrete não definido';
  }

  @override
  String get schNotifyFail =>
      'Falha ao agendar o lembrete (verifique permissões de notificação/alarme)';

  @override
  String monthShort(Object m) {
    return '$m';
  }

  @override
  String schStartsAt(Object time) {
    return 'começa às $time';
  }

  @override
  String schStartsAtDay(Object date) {
    return 'em $date (o dia todo)';
  }

  @override
  String get navSchedule => 'Agenda';

  @override
  String get navVault => 'Cofre';

  @override
  String get privacyFirstAsk =>
      'Fazer uma autoavaliação de privacidade de um minuto? (Gerenciar → Defesa de privacidade)';

  @override
  String get privacyFirstAskGo => 'Fazer';

  @override
  String get privacyFirstAskLater => 'Depois';

  @override
  String get navManage => 'Configurações';

  @override
  String get navHealth => 'Saúde';

  @override
  String get navDashboard => 'Visão geral';

  @override
  String get navToday => 'Hoje';

  @override
  String get cmdPaletteHint => 'Buscar registros… (Ctrl+K)';

  @override
  String get cmdActionsHeader => 'Comandos';

  @override
  String get cmdRecordsHeader => 'Registros';

  @override
  String get cmdNoResult => 'Sem correspondência';

  @override
  String get cmdGoPrivacy => 'Dados e segurança';

  @override
  String get cmdGoSovereignty =>
      'Soberania de dados (exportar/transferir/lixeira)';

  @override
  String get cmdGoCategory => 'Central de categorias';

  @override
  String get paletteJumpGroup => 'Ir para';

  @override
  String get paletteDomainSub => 'domínio';

  @override
  String get paletteSettingsSub => 'configurações';

  @override
  String get insightEnable => 'Cartões de insights';

  @override
  String get insightEnableDesc =>
      'Motor de regras local (dados nunca saem deste dispositivo); desligado por padrão — ligado, os acertos aparecem na visão geral';

  @override
  String get insightParamDeficit => 'Meses seguidos em déficit';

  @override
  String get insightParamShare => '% de uma única categoria';

  @override
  String get insightParamPile => 'Atrasos acumulados de agenda';

  @override
  String get insightParamMeds => 'Medicação terminando em dias';

  @override
  String get insightSaved => 'Salvo e aplicado';

  @override
  String get insightParamsTitle => 'Parâmetros de insights';

  @override
  String insRuleDeficit(Object n, Object cur) {
    return '$cur está em déficit há $n meses seguidos — revise seu mix de gastos';
  }

  @override
  String insRuleShare(Object cat, Object share) {
    return '«$cat» leva $share% dos gastos deste mês — bem concentrado';
  }

  @override
  String insRuleWarranty(Object n) {
    return '$n item(ns) com garantia expirando em breve — planeje';
  }

  @override
  String insRuleBorrow(Object n) {
    return '$n item(ns) emprestado(s) com devolução vencida ou a vencer';
  }

  @override
  String insRulePile(Object n) {
    return '$n compromisso(s) atrasado(s) — limpe ou remarque';
  }

  @override
  String insRuleMeds(Object n, Object days) {
    return '$n plano(s) de medicação terminando em $days dias';
  }

  @override
  String get accountsSectionTitle => 'Contas';

  @override
  String get sectionBooks => 'Livros';

  @override
  String get newBook => 'Novo livro';

  @override
  String get newBookHint => 'ex. Reembolsos, Viagens';

  @override
  String get sectionCategories => 'Categorias';

  @override
  String get kindExpense => 'Despesa';

  @override
  String get kindIncome => 'Receita';

  @override
  String categoryWithKind(Object name, Object kind) {
    return '$name ($kind)';
  }

  @override
  String addSubOf(Object name) {
    return 'Adicionar subcategoria de «$name»';
  }

  @override
  String newSubUnder(Object name) {
    return 'Adicionar subcategoria sob «$name»';
  }

  @override
  String get newTopCategory => 'Nova categoria de topo';

  @override
  String get categoryNameHint => 'Nome da categoria';

  @override
  String get nameHint => 'Nome';

  @override
  String get renameCategory => 'Renomear categoria';

  @override
  String get rename => 'Renomear';

  @override
  String get bookDeleteEntry => 'Excluir livro';

  @override
  String get bookDeleteConfirm =>
      'Excluir este livro? As transações ficam (visíveis em «Todos»); o livro pode ser restaurado da lixeira.';

  @override
  String get disableKeepHistory => 'Desativar (histórico mantido)';

  @override
  String get cancel => 'Cancelar';

  @override
  String get confirm => 'OK';

  @override
  String get done => 'Concluído';

  @override
  String get next => 'Próximo';

  @override
  String get retry => 'Tentar novamente';

  @override
  String get exportTitle => 'Exportar dados';

  @override
  String get exportEntry => 'Exportar dados';

  @override
  String get exportEntrySub =>
      'Backup JSON completo / CSV do livro, totalmente offline';

  @override
  String get exportAuditEntry => 'Auditoria de exportação';

  @override
  String get exportAuditEntrySub =>
      'Registro local dos dados que saem deste dispositivo';

  @override
  String get exportStepRange => '1. Escopo';

  @override
  String get exportDomainLedger => 'Contabilidade';

  @override
  String get exportDomainLedgerSub =>
      'Livros, categorias, todas as transações (incl. transferências/ajustes)';

  @override
  String get exportDomainItems => 'Itens';

  @override
  String get exportDomainItemsSub => 'Itens, eventos, categorias de itens';

  @override
  String get exportDomainAccounts => 'Contas';

  @override
  String get exportDomainSchedule => 'Agenda';

  @override
  String get exportDomainHealth => 'Saúde';

  @override
  String get exportDomainVault => 'Cofre';

  @override
  String get exportDomainVaultSub =>
      'As credenciais são sensíveis: exportadas em texto simples, guarde bem o arquivo';

  @override
  String get exportDomainChecklists => 'Checklists';

  @override
  String get exportDomainPlaceFavs => 'Lugares favoritos';

  @override
  String get exportDomainNotes => 'Notas rápidas';

  @override
  String get exportDomainAlbum => 'Álbum';

  @override
  String get exportPackModeTitle => 'Conteúdo do pacote';

  @override
  String get exportPackModeFull => 'Pacote completo (recomendado)';

  @override
  String get exportPackModeFullSub =>
      'Dados + arquivos de fotos/anexos, com um relatório legível offline dentro do zip';

  @override
  String get exportPackModeDataOnly => 'Somente dados';

  @override
  String get exportPackModeDataOnlySub =>
      'Somente linhas, sem fotos/anexos (menor)';

  @override
  String get exportVaultConfirmTitle => 'Exportar o cofre?';

  @override
  String get exportVaultConfirmBody =>
      'As credenciais do cofre no export ficam em texto simples — qualquer pessoa com o arquivo pode lê-las. Incluí-las?';

  @override
  String get exportXlsxDomainNote =>
      'O Excel suporta apenas contabilidade e itens; outros escopos serão ignorados';

  @override
  String get exportXlsxNoDomain =>
      'O Excel suporta apenas contabilidade e itens — selecione pelo menos um';

  @override
  String get exportTimeRange => 'Período';

  @override
  String get exportAllTime => 'Todo o período';

  @override
  String get exportCustomRange => 'Período personalizado';

  @override
  String get exportRangeLedgerOnly =>
      'O filtro de período aplica-se apenas às transações do livro';

  @override
  String get exportRangeRequired => 'Escolha primeiro um período';

  @override
  String get exportFrom => 'De';

  @override
  String get exportTo => 'Até';

  @override
  String get exportStepFormat => '2. Formato';

  @override
  String get exportFormatJson => 'Pacote de dados (zip, backup completo)';

  @override
  String get exportFormatJsonSub =>
      'Dados + fotos/anexos e um relatório legível; totalmente restaurável na página Importar';

  @override
  String get exportFormatCsv => 'CSV (contabilidade portátil)';

  @override
  String get exportFormatCsvSub =>
      'Linhas de receita/despesa, legíveis pelo importador de faturas';

  @override
  String get exportCsvLedgerOnly =>
      'O CSV exporta apenas a contabilidade (transferências/ajustes como linhas sem contagem)';

  @override
  String get exportFormatXlsx => 'Excel completo (.xlsx)';

  @override
  String get exportFormatXlsxSub =>
      'Um arquivo, várias abas: livro/livros/categorias/contas/itens — legível e reimportável';

  @override
  String get exportXlsxRangeNote =>
      'O período aplica-se apenas à aba do livro; as demais abas são sempre completas.';

  @override
  String exportRangePrecisionNote(Object tz) {
    return 'Precisão de segundos, interpretado no seu fuso horário local ($tz)';
  }

  @override
  String get exportDeleteOne => 'Excluir este registro';

  @override
  String get backupFileLabel => 'Backup do Abscondix (json/xlsx)';

  @override
  String get importBackupTab => 'Importar backup do Abscondix';

  @override
  String get importExternalTab => 'Importar faturas externas';

  @override
  String get importZipTitle => 'Pacote de dados do Abscondix (zip)';

  @override
  String get importZipModeFull => 'Pacote completo';

  @override
  String get importZipModeDataOnly => 'Somente dados';

  @override
  String importZipDomainsN(int n) {
    return '$n escopos';
  }

  @override
  String importZipFilesN(int n) {
    return '$n anexos';
  }

  @override
  String get importZipAllNote =>
      'Restaura todos os escopos do pacote (semântica de mesclagem: insere ou atualiza apenas, nunca apaga dados locais).';

  @override
  String get pickBackupFile =>
      'Escolher arquivo de backup (.zip / .json / .xlsx)';

  @override
  String get pickBackupHint =>
      'Pacote de dados (zip) / JSON / Excel de Gerenciar → Exportar dados. Escolha primeiro o arquivo, depois o que restaurar.';

  @override
  String get importPickDomains => 'Escolha o que importar';

  @override
  String get domainLedgerSubJ =>
      'Livros, categorias, todas as transações (incl. transferências/ajustes)';

  @override
  String get domainLedgerSubX =>
      'Livros, categorias + folha contábil (transações passam pela prévia)';

  @override
  String get importApply => 'Iniciar restauração';

  @override
  String get importBackupNote =>
      'Semântica de mesclagem: linhas homônimas resolvem pelo updated_at mais recente; nada existente é excluído.';

  @override
  String get externalOnlyLedger =>
      'Fontes externas suportam apenas faturas do livro (use o backup Abscondix para itens/contas)';

  @override
  String get xlsxLedgerSheetBad =>
      'Planilha contábil ilegível (cabeçalho incompleto)';

  @override
  String xlsxMergedSummary(Object merged, Object skipped) {
    return 'Itens/contas/livros/categorias mesclados: $merged gravados, $skipped mantidos';
  }

  @override
  String get fbTitle => 'Reportar erro / Comentários';

  @override
  String get helpDocs => 'Documentação';

  @override
  String get apkDlTitle => 'Baixar APK';

  @override
  String get apkDlQrHint => 'Escaneie com outro dispositivo para baixar';

  @override
  String get helpCheckUpdate => 'Atualizar / Baixar APK';

  @override
  String get helpFeedback => 'Reportar bug / feedback';

  @override
  String get helpAbout => 'Sobre';

  @override
  String get helpPrivacy => 'Política de privacidade';

  @override
  String get termsTitle => 'Termos do serviço';

  @override
  String get termsSec1Title => '1. Natureza do serviço';

  @override
  String get termsSec1Body =>
      'O Abscondix oferece ferramentas de registro pessoal e familiar para contabilidade, inventário, saúde e mais. Seus dados ficam no seu dispositivo por padrão; ao ativar a sincronização, são enviados criptografados de ponta a ponta para o servidor ao qual você se conecta, que não consegue descriptografá-los.';

  @override
  String get termsSec2Title => '2. Conta e segurança';

  @override
  String get termsSec2Body =>
      'As contas são registradas com e-mail. A senha mestra é a única chave dos seus dados: nunca sai do dispositivo e não podemos recuperá-la. Se a perder sem um código de recuperação utilizável, seus dados criptografados não poderão ser recuperados — é a consequência da criptografia de ponta a ponta. Guarde a senha e os códigos com cuidado.';

  @override
  String get termsSec3Title => '3. Sua conduta';

  @override
  String get termsSec3Body =>
      'Você concorda em usar o serviço de forma lícita e a não armazenar nem difundir informação ilícita. Você é responsável pelo conteúdo armazenado e sua legalidade; o aplicativo é uma ferramenta de registro.';

  @override
  String get termsSec4Title => '4. Propriedade intelectual';

  @override
  String get termsSec4Body =>
      'O software e os direitos relacionados pertencem ao desenvolvedor. As partes open source seguem suas respectivas licenças. O conteúdo que você armazena é seu; não reivindicamos direitos sobre ele.';

  @override
  String get termsSec5Title => '5. Dados e backup';

  @override
  String get termsSec5Body =>
      'Seus dados são seus e podem ser exportados do aplicativo a qualquer momento. Recomendamos backups regulares. Na medida permitida por lei, não respondemos por perda de dados causada por perda do dispositivo, falhas de sistema ou senha perdida.';

  @override
  String get termsSec6Title => '6. Aviso legal';

  @override
  String get termsSec6Body =>
      'O serviço é fornecido \"no estado em que se encontra\". Registros e lembretes de saúde servem apenas para organizar informações e não constituem aconselhamento ou diagnóstico médico — consulte médicos para decisões de saúde. Na máxima medida permitida por lei, não respondemos por danos indiretos.';

  @override
  String get termsSec7Title => '7. Alterações e encerramento';

  @override
  String get termsSec7Body =>
      'O serviço pode mudar ou terminar conforme o produto evolui. Se o serviço hospedado for encerrado, avisaremos com antecedência e forneceremos um caminho de exportação; você também pode migrar para um servidor auto-hospedado a qualquer momento.';

  @override
  String get termsSec8Title => '8. Lei aplicável e contato';

  @override
  String get termsSec8Body =>
      'Estes termos regem-se pela lei aplicável. Dúvidas sobre os termos ou o serviço: support@abscondix.com.';

  @override
  String get helpLicenses => 'Licenças de código aberto';

  @override
  String get helpChecking => 'Verificando atualizações…';

  @override
  String get iosUpdateHint =>
      'Atualizações dentro do app ainda não estão disponíveis no iOS. Durante o desenvolvimento, reinstale pelo Mac. Após a publicação na App Store, as atualizações virão pela loja.';

  @override
  String get iosUpdateGoStore => 'Abrir na App Store';

  @override
  String get updStart => 'Iniciar download';

  @override
  String get updBrowserDownload => 'Baixar no navegador';

  @override
  String get updLater => 'Depois';

  @override
  String get updCancelDl => 'Cancelar';

  @override
  String get updDownloading => 'Baixando';

  @override
  String get updVerifying => 'Verificando… (SHA256)';

  @override
  String get updReady =>
      'Download concluído e verificado, pronto para instalar';

  @override
  String get updInstall => 'Instalar';

  @override
  String get updNeedGrant =>
      'Permita primeiro instalações deste app (configurações do sistema, só uma vez), depois volte e toque Instalar';

  @override
  String get updGoSettings => 'Abrir configurações';

  @override
  String get updVerifyFail =>
      'Checksum do pacote falhou (SHA256); arquivo apagado, tente mais tarde';

  @override
  String get updNoSha =>
      'O servidor não forneceu checksum (SHA256); instalação recusada';

  @override
  String updDownloadFail(Object reason) {
    return 'Falha no download: $reason';
  }

  @override
  String get updWebHint =>
      'Abrimos seu navegador para baixar; instale manualmente depois';

  @override
  String helpUpdateAvailable(Object version) {
    return 'Nova versão $version disponível';
  }

  @override
  String helpUpdateUpToDate(Object version) {
    return 'Você está atualizado ($version)';
  }

  @override
  String get helpUpdateNotes => 'Notas da versão';

  @override
  String get helpUpdateNoInfo =>
      'Não é possível verificar atualizações agora, tente mais tarde';

  @override
  String get helpUpdateNoServer =>
      'Servidor não configurado (primeiro Gerenciar → Conta)';

  @override
  String helpUpdateFetchFail(Object base) {
    return 'Não foi possível obter informações de versão de $base, tente mais tarde';
  }

  @override
  String helpCurrentVersion(Object version) {
    return 'Versão atual: $version';
  }

  @override
  String helpLatestVersion(Object version) {
    return 'Versão mais recente: $version (instalador)';
  }

  @override
  String helpApkVersion(Object version) {
    return 'Versão do instalador: $version';
  }

  @override
  String get helpLocalNewer =>
      'A versão atual é mais nova que o instalador (build local ou beta — sem download)';

  @override
  String get aboutTitle => 'Sobre';

  @override
  String get aboutAppName => 'Abscondix';

  @override
  String get aboutVersion => 'Versão';

  @override
  String get aboutBuild => 'Build';

  @override
  String get aboutServer => 'Servidor';

  @override
  String get aboutE2ee => 'Criptografia ponta a ponta';

  @override
  String get aboutE2eeOn => 'Ativada';

  @override
  String get aboutE2eeOff => 'Desativada';

  @override
  String get helpDocIntroTitle => 'Primeiros passos';

  @override
  String get helpDocIntroBody =>
      'Pronto para usar; por padrão os dados ficam somente neste dispositivo. Abas: Contabilidade / Itens / Saúde / Agenda / Gerenciar. O + no canto inferior direito registra uma transação; seus badges adicionam itens, registros de saúde e eventos.';

  @override
  String get helpDocLedgerTitle => 'Contabilidade';

  @override
  String get helpDocLedgerBody =>
      'Vários livros, categorias em dois níveis, receita/despesa/transferência/abertura/ajuste. Importe CSV de Alipay/WeChat/Qianji/SuiShouJi/JD; digitalize recibos com OCR. Valores exatos ao centavo e histórico somente aditivo.';

  @override
  String get helpDocItemsTitle => 'Itens';

  @override
  String get helpDocItemsBody =>
      'Acompanhe itens físicos e virtuais: árvore de categorias, dicionário de locais, lembretes de garantia e apólice, detecção de assinaturas; fotos sincronizam criptografadas ponta a ponta.';

  @override
  String get helpDocHealthTitle => 'Registros de saúde';

  @override
  String get helpDocHealthBody =>
      'Consultas, check-ups, medicamentos, indicadores; fotos de documentos e vínculo com retornos. Consentimento necessário no primeiro uso.';

  @override
  String get helpDocScheduleTitle => 'Agenda e lembretes';

  @override
  String get helpDocScheduleBody =>
      'Visão em lista (atrasado/hoje/próximo/concluído), regras de repetição, check-in de conclusão e notificações push (som opcional).';

  @override
  String get helpDocVaultTitle => 'Cofre';

  @override
  String get helpDocVaultBody =>
      'Guarde senhas, documentos, códigos TOTP, cartões, chaves SSH; o TOTP é calculado no dispositivo e os segredos nunca o deixam.';

  @override
  String get helpDocAccountsTitle => 'Contas e moedas';

  @override
  String get helpDocAccountsBody =>
      'Gerencie contas e moedas: transferências, saldos instantâneos, conversão cambial; valores armazenados na menor unidade monetária.';

  @override
  String get helpDocSyncTitle => 'Sincronização e criptografia ponta a ponta';

  @override
  String get helpDocSyncBody =>
      'Funciona offline por padrão. Com E2EE ativo, tudo enviado ao servidor permanece criptografado (o servidor nunca vê texto simples). Guarde sua senha mestra e o código de recuperação de 12 palavras; ele permite redefinir uma senha perdida.';

  @override
  String get helpDocFamilyTitle =>
      'Compartilhamento familiar e soberania de dados';

  @override
  String get helpDocFamilyBody =>
      'Crie um grupo familiar e compartilhe livros, itens, agendas e fotos por domínio inteiro/categoria/item único. Exportação, importação, lixeira e auditoria ficam em Gerenciar → Dados.';

  @override
  String get helpPrivIntroTitle => 'Princípios';

  @override
  String get helpPrivIntroBody =>
      'O Abscondix segue minimização de dados e privacidade em primeiro lugar: não coleta o desnecessário e processa no dispositivo sempre que possível.';

  @override
  String get helpPrivCollectTitle => 'O que coletamos';

  @override
  String get helpPrivCollectBody =>
      'Somente quando você se registra e ativa a sincronização, texto cifrado ponta a ponta é enviado ao servidor oficial; o servidor não consegue decifrá-lo. Este app não contém SDKs de análise ou publicidade de terceiros.';

  @override
  String get helpPrivLocalTitle => 'Dados locais';

  @override
  String get helpPrivLocalBody =>
      'Os dados ficam em um banco local, armazenados criptografados quando a criptografia total está ativa. Você pode exportá-los ou apagá-los a qualquer momento em Dados.';

  @override
  String get helpPrivCloudTitle => 'Nuvem e conta';

  @override
  String get helpPrivCloudBody =>
      'Seu token de conta e senha mestra identificam a conta e decifram os dados; a senha mestra nunca sai do dispositivo (chaves derivadas localmente). O feedback (texto + capturas) só é enviado ao administrador do servidor quando você o envia — sem e-mail de terceiros. Os e-mails de comentários chegam à caixa de suporte apenas quando você os envia — não passam pelo servidor de sincronização.';

  @override
  String get helpPrivThirdTitle => 'Terceiros e compartilhamento';

  @override
  String get helpPrivThirdBody =>
      'Nunca vendemos nem compartilhamos seus dados com terceiros; o compartilhamento familiar é visível apenas para os membros do grupo que você ingressou.';

  @override
  String get helpPrivOcrTitle => 'Comentários sobre o reconhecimento';

  @override
  String get helpPrivOcrBody =>
      'O reconhecimento de fotos acontece no seu dispositivo; o conteúdo reconhecido nunca é enviado automaticamente. Se você enviar ativamente um e-mail de comentários por «Impreciso? Ajude-nos a melhorar», o conteúdo (incluindo fotos de documentos anexadas) será lido apenas para melhorar o algoritmo de reconhecimento. Você pode revisar ou remover anexos antes de enviar.';

  @override
  String get helpPrivRightsTitle => 'Seus direitos';

  @override
  String get helpPrivRightsBody =>
      'Você pode exportar, editar ou excluir seus dados, ou excluir sua conta (os dados do servidor também são apagados) a qualquer momento.';

  @override
  String get helpPrivContactTitle => 'Fale conosco';

  @override
  String get helpPrivContactBody =>
      'Para questões de privacidade, use a entrada «Feedback».';

  @override
  String get exportRun => 'Exportar';

  @override
  String get exportReadyHint => 'Toque em Exportar para gerar um arquivo local';

  @override
  String get exportDone => 'Exportação concluída';

  @override
  String get exportFileName => 'Arquivo';

  @override
  String get exportFileSize => 'Tamanho';

  @override
  String get exportRowCount => 'Linhas';

  @override
  String get exportSavedTo => 'Salvo em';

  @override
  String get exportJsonNote =>
      'O pacote de dados é um backup completo: todos os campos e registros excluídos logicamente, consultável após descompactar e restaurável a qualquer momento via Importar.';

  @override
  String get exportCsvNote =>
      'O CSV é portátil: apenas linhas de receita/despesa são reimportáveis; linhas de transferência/ajuste são só consulta. Para backup completo, use JSON.';

  @override
  String get exportAuditNote =>
      'Esta exportação foi registrada na auditoria local (Gerenciar → Auditoria de exportação).';

  @override
  String get exportAuditTitle => 'Auditoria de exportação';

  @override
  String get exportAuditEmpty => 'Ainda não há registros de saída de dados';

  @override
  String get exportClearAudit => 'Limpar todos os registros';

  @override
  String get exportClearConfirm =>
      'Limpar todos os registros de auditoria de exportação?';

  @override
  String get e2eeOn => 'Ativado';

  @override
  String get e2eeEnableBtn => 'Definir senha mestra e ativar';

  @override
  String get e2eeChangePassBtn => 'Alterar senha';

  @override
  String get accRecoveryEntry => 'Código de recuperação';

  @override
  String get accNewDeviceLogin => 'Entrar em novo dispositivo';

  @override
  String get accRecoveryStatus => 'Código de recuperação';

  @override
  String get accRecoveryOn => 'Gerado';

  @override
  String get accRecoveryOnHint =>
      'Gerado — não pode ser visto; toque para regenerar';

  @override
  String get accRecoveryCannotView =>
      'O código de recuperação é exibido apenas uma vez, ao ser gerado. O servidor armazena somente o envelope criptografado; nenhum dispositivo — inclusive o que o gerou — pode exibir as palavras novamente.';

  @override
  String get accRecoveryOff => 'Não gerado';

  @override
  String get accRecoveryOffHint =>
      'Ainda não há código. Uma senha mestra perdida não pode ser recuperada — gere um agora.';

  @override
  String get accRecoveryGenerate => 'Gerar código de recuperação';

  @override
  String get accRecoveryRegenerate => 'Regenerar código de recuperação';

  @override
  String get accRecoveryRegenConfirm =>
      'Regenerar invalida imediatamente o código antigo. Continuar?';

  @override
  String get accRecoveryTitle => 'Código de recuperação (anote)';

  @override
  String get accRecoveryHint =>
      'O código é exibido uma única vez. Anote e guarde; ele recupera seus dados se a senha mestra for perdida.';

  @override
  String get accRecoveryCopy => 'Copiar';

  @override
  String get accRecoveryCopied => 'Copiado';

  @override
  String get accRecoveryDone => 'Já anotei';

  @override
  String get accRecoveryVerify => 'Verificar transcrição';

  @override
  String get accRecoveryVerifyTitle => 'Verificar código de recuperação';

  @override
  String get accRecoveryVerifyHint =>
      'Redigite as 12 palavras em ordem; opcional, só para confirmar sua transcrição.';

  @override
  String get accRecoveryVerifyOk => 'Código verificado';

  @override
  String get accRecoveryVerifyFail =>
      'O código não confere — confira e tente de novo';

  @override
  String get accRecoveryUse => 'Recuperar com o código';

  @override
  String get accRecoveryUseHint =>
      'Digite as 12 palavras e defina uma nova senha mestra.';

  @override
  String get accRecoveryCodeLabel => 'Código de recuperação (12 palavras)';

  @override
  String get accRecoveryNewPass => 'Nova senha mestra (mín. 8 caracteres)';

  @override
  String get accRecoveryNewPassConfirm => 'Confirmar nova senha';

  @override
  String get accRecoveryPassMismatch => 'As duas senhas não conferem';

  @override
  String get accRecoveryRestored => 'Recuperado — nova senha mestra definida';

  @override
  String get accRecoveryNeedPass =>
      'Digite sua senha mestra atual para gerar um código de recuperação';

  @override
  String get accRecoveryUploadWarn =>
      'O código não foi enviado ao servidor; tente novamente pela Conta.';

  @override
  String get e2eePassLabel => 'Senha mestra (mín. 8 caracteres)';

  @override
  String get e2eeNewPassLabel => 'Nova senha (mín. 8 caracteres)';

  @override
  String get e2eeOldPassLabel => 'Senha atual';

  @override
  String get e2eePassConfirmLabel => 'Repita para confirmar';

  @override
  String get e2eeEnableDesc =>
      'Ativada, o servidor armazena apenas texto cifrado e metadados de sincronização (datas / flags de exclusão) — nenhum conteúdo. Um código de recuperação de 12 palavras é gerado ao ativar; anote-o. Uma senha perdida pode ser redefinida com esse código.';

  @override
  String get e2eePassChanged =>
      'Senha alterada (dados não são recriptografados; envelope resselado)';

  @override
  String get syncE2eeKeyMissing =>
      'Chave E2EE indisponível — restaure-a primeiro';

  @override
  String get syncPlaintextDisabled =>
      'A sincronização em texto simples está desativada: ative primeiro o E2EE abaixo e então sincronize (os dados serão criptografados ponta a ponta)';

  @override
  String get bkNeedKeyTitle => 'Restaurar criptografia';

  @override
  String get bkNeedKeyBody =>
      'Para descriptografar o backup em nuvem é necessária a chave E2EE. Digite a senha mestra (usada apenas neste dispositivo, nunca enviada).';

  @override
  String get manageGroupLedger => 'Contabilidade';

  @override
  String get dataImportTitle => 'Importar';

  @override
  String get dataImportTile => 'Importar dados';

  @override
  String get dataImportSub =>
      'Banco de dados Abscondix (JSON/ZIP/XLSX) — restauração e migração';

  @override
  String get dataExportTitle => 'Exportar';

  @override
  String get accQuotaManage => 'Plano e cota';

  @override
  String get accStatusServer => 'Servidor';

  @override
  String get accStatusUser => 'Usuário';

  @override
  String get accStatusSync => 'Sincronização';

  @override
  String get accStatusE2ee => 'Criptografia';

  @override
  String get accE2eeMismatch =>
      'Alguns dados criptografados não podem ser descriptografados';

  @override
  String accE2eeMismatchHint(Object n) {
    return '$n linha(s) no servidor não podem ser decifradas com a chave deste dispositivo. Duas possibilidades: ① este dispositivo é novo, ou você mudou a senha mestra em outro dispositivo — toque em «Desbloquear com senha mestra» abaixo para corrigir; ② são linhas antigas criptografadas com uma senha anterior — nenhuma senha as decifra (o resto dos dados não é afetado); toque «Ignorar linhas antigas» para dispensar.';
  }

  @override
  String get accE2eeRecoverBtn => 'Desbloquear com senha';

  @override
  String get accE2eeRecoverTitle => 'Digite a senha mestra';

  @override
  String get accE2eeRecoverHint =>
      'Digite a senha mestra desta conta (a definida ao ativar a criptografia pela primeira vez). Este dispositivo regenerará sua chave de decifragem; se a chave local não servir, o envelope de chaves do servidor é usado automaticamente.';

  @override
  String get accE2eeRecoverDone => 'Desbloqueado, sincronizando…';

  @override
  String get accStatusTier => 'Plano';

  @override
  String get accStatusUsage => 'Uso total';

  @override
  String get accStatusQuota => 'Cota';

  @override
  String get entQuotaUnlimited => 'Ilimitado';

  @override
  String entQuotaGb(Object gb) {
    return '$gb GB';
  }

  @override
  String get e2eeEnabledToast => 'Criptografia ponta a ponta ativada';

  @override
  String get entSection => 'Associação e cota';

  @override
  String get entTierFree => 'Grátis';

  @override
  String get entTierPro => 'Pro';

  @override
  String get entTierFounder => 'Fundador';

  @override
  String entQuotaLabel(Object gb) {
    return 'Capacidade de armazenamento: $gb GB';
  }

  @override
  String get entRestore => 'Restaurar compra';

  @override
  String get entReceiptLabel => 'Recibo web (ticket base64)';

  @override
  String get entRestored => 'Restaurado';

  @override
  String get entEditQuota => 'Ajustar cota';

  @override
  String get entEditQuotaHint =>
      'Defina seu próprio limite de capacidade de armazenamento (GB inteiros; vazio para cancelar). Registros criptografados, fotos e backups contam juntos.';

  @override
  String get entQuotaGbLabel => 'Cota (GB)';

  @override
  String get entQuotaReset => 'Restaurar padrão';

  @override
  String get entPrivacyPromise =>
      'Exportar, criptografar e excluir são grátis para sempre — o essencial da privacidade nunca é pago.';

  @override
  String get bkSection => 'Backup na nuvem (E2EE)';

  @override
  String get bkAuto => 'Backup automático (diário)';

  @override
  String get bkNever => 'Nunca fez backup';

  @override
  String bkLast(Object time) {
    return 'Último backup: $time';
  }

  @override
  String get bkBackupNow => 'Fazer backup agora';

  @override
  String get bkRestore => 'Restaurar de backup…';

  @override
  String get bkPrivacyNote =>
      'Os backups sobem criptografados ponta a ponta; o servidor vê apenas texto cifrado. A restauração nunca é limitada por cota.';

  @override
  String bkDone(Object kb, Object pruned) {
    return 'Backup concluído: $kb KB ($pruned versões antigas descartadas)';
  }

  @override
  String get bkQuotaTitle => 'Capacidade de armazenamento cheia';

  @override
  String bkQuotaBody(Object quota, Object used) {
    return 'Cota $quota GB, usado $used GB (registros/fotos/backups somados). Melhore seu plano ou ajuste seu limite na Associação.';
  }

  @override
  String get bkQuotaGoEnt => 'Ir para Associação';

  @override
  String get bkNoVersions => 'Ainda não há versões no servidor';

  @override
  String get bkPickVersion => 'Escolha uma versão para restaurar';

  @override
  String get bkRestoreConfirmTitle => 'Restaurar backup?';

  @override
  String get bkRestoreConfirmBody =>
      'O conteúdo do backup mescla no banco local (nada é excluído; linhas homônimas resolvem pelo updated_at mais recente).';

  @override
  String bkRestored(Object n) {
    return 'Restauração concluída: $n linhas inseridas/atualizadas';
  }

  @override
  String get pvSection => 'Defesa de privacidade';

  @override
  String get pvBreachTitle => 'Verificação de vazamento de e-mail (HIBP)';

  @override
  String get pvBreachDesc =>
      'As verificações vão direto ao haveibeenpwned.com (BYOK: sua própria chave de API) — o servidor Abscondix nunca as vê. Somente manual, sem consultas em segundo plano.';

  @override
  String get pvKeyOn => 'Chave configurada (consultas vão direto à HIBP)';

  @override
  String get pvKeyOff => 'Sem chave de API HIBP — verificação indisponível';

  @override
  String get pvKeyLabel => 'Chave de API HIBP';

  @override
  String get pvKeySave => 'Salvar';

  @override
  String get pvKeyClear => 'Limpar';

  @override
  String get pvKeyHint =>
      'Obtenha uma chave em haveibeenpwned.com/API/Key (assinatura desde US\$ 3,95/mês); guardada só no armazenamento seguro deste dispositivo, e as requisições vão direto daqui para a HIBP.';

  @override
  String get pvNoKey =>
      'Chave de API HIBP não configurada — insira primeiro sua chave acima (veja o guia)';

  @override
  String get pvBreachMissingNoKey =>
      'A pontuação exclui a dimensão de vazamentos (sem chave HIBP) — configure uma e verifique para incluí-la.';

  @override
  String get pvNotChecked => 'Não verificado — toque na linha';

  @override
  String pvBreachCount(Object n) {
    return 'Encontrado em $n vazamentos de dados';
  }

  @override
  String get pvAddEmailLabel => 'Adicionar e-mail';

  @override
  String get pvAdd => 'Adicionar';

  @override
  String get pvCheckAll => 'Verificar todos os e-mails';

  @override
  String pvCheckFailed(Object msg) {
    return 'Falha na verificação: $msg';
  }

  @override
  String get pvQuizTitle => 'Autoavaliação';

  @override
  String get pvQAuthCount =>
      'Autorizações de terceiros ativas (apps/sites/dispositivos)';

  @override
  String get pvQDeviceLevel => 'Hábito de verificar permissões do dispositivo';

  @override
  String get pvDevLevel0 => 'Nunca verifico';

  @override
  String get pvDevLevel1 => 'Ocasionalmente';

  @override
  String get pvDevLevel2 => 'Só quando há problemas';

  @override
  String get pvDevLevel3 => 'Verifico permissões regularmente';

  @override
  String get pvQEmail2fa => 'O e-mail principal tem 2FA';

  @override
  String get pvQPasswordManager => 'Usar gerenciador de senhas';

  @override
  String get pvQAutolock => 'Bloqueio automático ativo nos dispositivos';

  @override
  String get pvQBackupHabit => 'Hábito regular de backup';

  @override
  String get pvQPublicWifi =>
      'Cuidado com operações sensíveis em Wi-Fi público';

  @override
  String get pvQBonus => 'Ter cópia dos dados fora do app (+5)';

  @override
  String get pvCompute => 'Calcular pontuação de privacidade';

  @override
  String get pvGradeExcellent => 'Excelente';

  @override
  String get pvGradeGood => 'Bom';

  @override
  String get pvGradePass => 'Aprovado';

  @override
  String get pvGradeRisk => 'Em risco';

  @override
  String pvCompare(Object last, Object now) {
    return 'Antes $last → agora $now';
  }

  @override
  String pvMissing(Object dims) {
    return 'Não medido: $dims (outras dimensões normalizadas)';
  }

  @override
  String get pvDimBreach => 'Vazamentos';

  @override
  String get pvDimAuth => 'Autorizações';

  @override
  String get pvDimDevice => 'Dispositivo';

  @override
  String get pvDimBehavior => 'Comportamento';

  @override
  String get pvRBreaches => 'O e-mail aparece em vazamentos';

  @override
  String get pvRHighRisk => 'Vazamentos de plataformas de alto risco';

  @override
  String get pvRAuth => 'Autorizações ativas em excesso';

  @override
  String get pvRDevice => 'Verificações de permissão pouco frequentes';

  @override
  String get pvShareHint =>
      'Capture e compartilhe sua pontuação de privacidade';

  @override
  String get importBill => 'Importar faturas (CSV Alipay/WeChat)';

  @override
  String get language => 'Idioma';

  @override
  String get layoutLockedItem => 'Obrigatório';

  @override
  String get bellPreview => 'Prévia';

  @override
  String get signOutTitle => 'Sair';

  @override
  String get signOutConfirm =>
      'Ao sair, primeiro se confirma a sincronização com o servidor: se sincronizado, todos os dados locais são excluídos (a cópia do servidor é mantida); senão, você pode bloquear ou sair (perdendo o não sincronizado).';

  @override
  String get signOutSyncChecking =>
      'Confirmando estado de sincronização com o servidor…';

  @override
  String get signOutWipeConfirm =>
      'Seus dados estão sincronizados. Sair excluirá TODOS os dados locais deste dispositivo (a cópia do servidor é mantida). Para usar o aparelho de novo, entre e sincronize. Sair?';

  @override
  String get signOutUnsyncedBody =>
      'Alguns dados não foram sincronizados (falha de sincronização ou fotos ainda em envio). Sair agora os perderá definitivamente. Você pode bloquear e sair após sincronizar.';

  @override
  String get signOutNoServerBody =>
      'Nenhum servidor configurado; os dados locais não têm cópia na nuvem. Sair agora perderá TODOS os dados. Você pode bloquear, configurar a sincronização e sair depois.';

  @override
  String get signOutLockBtn => 'Bloquear (manter dados)';

  @override
  String get signOutLockedToast =>
      'Bloqueado; dados mantidos. Saia novamente após a próxima sincronização bem-sucedida';

  @override
  String get signOutExitAnywayBtn =>
      'Sair mesmo assim (perder o não sincronizado)';

  @override
  String get signOutLoseConfirm =>
      'Os dados não sincronizados serão perdidos permanentemente. Sair mesmo assim?';

  @override
  String get gateRecoverWithCode =>
      'Recuperar com código de recuperação (esqueci a senha)';

  @override
  String get accRecoveryVerifyFailRetryTitle => 'Falha na verificação';

  @override
  String get accRecoveryVerifyFailRetry =>
      'O código não confere — possivelmente erro de transcrição. Exibir novamente para outra checagem?';

  @override
  String get accRecoveryVerifyReshow => 'Exibir novamente';

  @override
  String get screenshotAllowTitle => 'Permitir capturas de tela';

  @override
  String get screenshotAllowSub =>
      'Desligado por padrão: o Android bloqueia capturas/gravação; o iOS mascara o conteúdo ao gravar. Ligado, o conteúdo pode ser capturado (o cofre ainda força proteção com texto visível).';

  @override
  String get accSwitchUseRecovery =>
      'Esqueceu a senha? Recupere com o código de recuperação';

  @override
  String get accSwitchNeedUrlToken =>
      'O caminho de recuperação precisa primeiro do endereço do servidor e do token da conta';

  @override
  String get accSwitchRecovered =>
      'Recuperado com o código de recuperação; nova senha definida';

  @override
  String get screenCaptureMask =>
      'Gravação de tela detectada — conteúdo oculto até terminar';

  @override
  String get wipeLocalTitle => 'Restauração de fábrica';

  @override
  String get wipeLocalDone => 'Restaurado ao estado de instalação limpa';

  @override
  String get wipeInProgress => 'Limpando dados locais, aguarde…';

  @override
  String wipeFailed(Object e) {
    return 'Falha ao limpar: $e\nTente novamente (nenhum estado parcial é mantido)';
  }

  @override
  String wipeLocalFailed(Object err) {
    return 'Falha na restauração de fábrica: $err';
  }

  @override
  String get regPartialTitle => 'Conta criada, criptografia não ativada';

  @override
  String regPartialBody(Object err) {
    return 'Registro incompleto: $err\n\nSua conta foi criada (token salvo), mas a chave de criptografia não está ativa. Toque em «Definir senha e ativar» em Gerenciar → Conta para concluir; o QR de migração ficará indisponível até lá.';
  }

  @override
  String get cfgQrNeedE2ee =>
      'QR de migração indisponível até ativar a criptografia — use primeiro «Definir senha e ativar»';

  @override
  String get layoutUseDefault => 'Layout padrão';

  @override
  String get catTabExamKinds => 'Tipos de exame';

  @override
  String get catTabMetricKinds => 'Tipos de indicador';

  @override
  String get kindListAdd => 'Adicionar tipo';

  @override
  String get kindRemoveTitle => 'Remover tipo';

  @override
  String get kindDeleteAction => 'Excluir';

  @override
  String get kindRemoveConfirm =>
      'Tipos removidos deixam de aparecer nos dropdowns; o histórico continua mostrando. Remover?';

  @override
  String get kindListHint =>
      'Dicionário de tipos (sincronizado): tipos adicionados aparecem no dropdown do formulário correspondente.';

  @override
  String kindIdSubtitle(Object id) {
    return 'id $id (renomeações não afetam registros salvos)';
  }

  @override
  String get kindNewNameLabel => 'Novo nome';

  @override
  String get catTabLocations => 'Locais';

  @override
  String get locAddRoom => 'Novo cômodo';

  @override
  String get locAddSpot => 'Adicionar sugestão de local';

  @override
  String locAddSpotOf(Object room) {
    return 'Adicionar local sob \'$room\'';
  }

  @override
  String get locRemoveRoom => 'Remover cômodo';

  @override
  String locRemoveRoomConfirm(Object room) {
    return 'Remover o cômodo \'$room\' também remove suas sugestões de local (itens salvos não são afetados). Remover?';
  }

  @override
  String get locRemoveSpot => 'Remover sugestão';

  @override
  String locRemoveSpotConfirm(Object spot) {
    return 'Remover a sugestão \'$spot\'? (itens salvos não são afetados)';
  }

  @override
  String get locDictHint =>
      'Dicionário de locais (sugestões em dois níveis): apenas sugestões de formulário; remover entradas nunca afeta itens salvos.';

  @override
  String get appLockedHint =>
      'Bloqueado — digite a senha mestra para desbloquear';

  @override
  String get appUnlock => 'Desbloquear';

  @override
  String get newCategoryInline => 'Nova categoria';

  @override
  String get themeTitle => 'Tema';

  @override
  String get themeAuto => 'Seguir o sistema';

  @override
  String get themeClassic => 'Escuro clássico';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeInk => 'Tinta';

  @override
  String get themeCeladon => 'Celadon';

  @override
  String get bellSwitchTitle => 'Sino de lembrete';

  @override
  String get bellSwitchSubtitle =>
      'Toca na hora do lembrete; toque na notificação ou abra o app para parar (fluxo de áudio de alarme do sistema)';

  @override
  String get followSystem => 'Seguir o sistema';

  @override
  String get notTranslated => 'Ainda não traduzido';

  @override
  String get sectionAccounts => 'Contas';

  @override
  String get accountNew => 'Nova conta';

  @override
  String get accountEdit => 'Editar conta';

  @override
  String get accountName => 'Nome da conta';

  @override
  String get kindSavings => 'Poupança';

  @override
  String get kindCredit => 'Cartão de crédito';

  @override
  String get kindVirtualWallet => 'Carteira virtual';

  @override
  String get accountCurrency => 'Moeda';

  @override
  String get accountInstitution => 'Instituição (opcional)';

  @override
  String get initialBalance => 'Saldo inicial (CNY, pode ser negativo)';

  @override
  String get targetBalance => 'Saldo alvo (a diferença é lançada como ajuste)';

  @override
  String get accBalanceInvalid =>
      'Saldo inválido (negativo permitido, até 2 decimais)';

  @override
  String get accountDeleteTitle => 'Excluir conta';

  @override
  String accountDeleteConfirm(Object name) {
    return 'Excluir «$name»?\nAs transações ficam (campo conta vazio); o lançamento de saldo inicial também é removido.';
  }

  @override
  String get toastAccountNameRequired => 'O nome da conta é obrigatório';

  @override
  String get setInitialBalance => 'Saldo inicial';

  @override
  String get accountPicker => 'Conta';

  @override
  String get uncategorizedFunds => 'Não categorizado';

  @override
  String get transferTab => 'Transferência';

  @override
  String transferFromAmount(Object symbol) {
    return 'Valor ($symbol)';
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
    return 'Transferir para $name';
  }

  @override
  String get rateInvalid => 'Cotação inválida (número positivo)';

  @override
  String transferRateLabel(Object from, Object to) {
    return 'Cotação (1 $from = $to)';
  }

  @override
  String get transferRateHint =>
      'Preenchido com a cotação do dia quando disponível; ajustável';

  @override
  String transferReceiveEstimate(Object symbol, Object amount) {
    return 'Recebe ≈ $symbol$amount';
  }

  @override
  String get transferFrom => 'De';

  @override
  String get transferTo => 'Para';

  @override
  String get transferSameAccount => 'De e Para não podem ser a mesma conta';

  @override
  String transferDone(Object filename) {
    return 'Pacote criptografado criado: $filename';
  }

  @override
  String get emptyMonth => 'Sem registros este mês. Toque + para adicionar';

  @override
  String get amountInvalid => 'Valor inválido (máx. 2 decimais)';

  @override
  String get pickCategoryFirst => 'Escolha primeiro uma categoria';

  @override
  String get amountLabel => 'Valor (CNY)';

  @override
  String get noteOptional => 'Nota (opcional)';

  @override
  String get today => 'Hoje';

  @override
  String get save => 'Salvar';

  @override
  String yearLabel(Object year) {
    return '$year';
  }

  @override
  String get balance => 'Saldo';

  @override
  String get ledgerSummaryIncome => 'Receita';

  @override
  String get ledgerSummaryExpense => 'Despesa';

  @override
  String ledgerHeroSub(Object month, Object book, Object count) {
    return '$month · $book · $count livros';
  }

  @override
  String get ledgerDomainSettings => 'Configurações da contabilidade';

  @override
  String get ledgerBookAll => 'Tudo';

  @override
  String get ledgerDomainBooks => 'Livros · contas · categorias';

  @override
  String get ledgerDomainBooksSub => 'Gerencie livros, contas e categorias';

  @override
  String itemsSegVault(Object n) {
    return 'Cofre $n';
  }

  @override
  String get itemsDomainSettings => 'Configurações de itens';

  @override
  String get itemsDomainCats => 'Categorias e locais de itens';

  @override
  String get itemsDomainCatsSub =>
      'Gerencie categorias de itens e o dicionário de locais';

  @override
  String get todayHeroTitle => 'Hoje';

  @override
  String todayHeroSub(Object date, Object n, Object m) {
    return '$date · $n tarefas · $m a acompanhar';
  }

  @override
  String todayDigestExpense(Object amount) {
    return 'Gasto este mês: $amount';
  }

  @override
  String todayTodoSummary(num n, num m) {
    return '$n tarefas hoje ($m atrasadas)';
  }

  @override
  String get todayViewAll => 'Ver tudo (Agenda)';

  @override
  String todayDigestRemind(Object n) {
    return '$n lembretes de itens';
  }

  @override
  String get segChecklist => 'Listas';

  @override
  String get segForget => 'Notas';

  @override
  String get paletteSearchBtn => 'Buscar';

  @override
  String get paletteRecordGroup => 'Dados';

  @override
  String get paletteRecordSub => 'registro';

  @override
  String get setGroupAccountData => 'Conta e dados';

  @override
  String get setGroupMe => 'Conta';

  @override
  String get setGroupMyData => 'Dados';

  @override
  String get accDangerZone => 'Zona de perigo';

  @override
  String get autoLockTitle => 'Bloqueio automático';

  @override
  String get autoLockEnable => 'Bloqueio automático';

  @override
  String get autoLockOnPause => 'Bloquear ao sair do app';

  @override
  String get autoLockOnSystemLock => 'Bloquear ao travar a tela';

  @override
  String get autoLockIdleLabel =>
      'Bloquear por inatividade (app em primeiro plano sem uso)';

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
  String get bioUnlockTitle => 'Desbloqueio biométrico rápido';

  @override
  String get bioUnlockSub =>
      'Use digital/rosto em vez da senha mestra (só uma chave de desbloqueio é guardada, não a senha)';

  @override
  String get bioUnlockNoLockHint =>
      'Nenhum bloqueio automático ativado (nunca bloqueia), o desbloqueio rápido não é necessário';

  @override
  String get bioUnlockEnableTitle => 'Ativar desbloqueio biométrico';

  @override
  String get categoryPickerTitle => 'Escolher uma categoria';

  @override
  String get memberPicker => 'Membro';

  @override
  String get memberPickerNone => 'Não especificado';

  @override
  String get memberNameLabel => 'Nome do membro';

  @override
  String get bioUnlockEnableBody =>
      'Digite a senha mestra para verificação — só uma chave de desbloqueio (não a senha) será guardada no armazenamento seguro deste dispositivo, usada para desbloqueio rápido após checagem biométrica.';

  @override
  String get seedResetTitle => 'Reconstruir dados predefinidos';

  @override
  String get seedResetSub =>
      'Reconstrói livros/categorias/membros predefinidos no idioma atual (seus dados não são afetados)';

  @override
  String get seedResetConfirm =>
      'Os predefinidos serão redefinidos para os nomes do idioma atual (renomeados e seus dados ficam). Continuar?';

  @override
  String seedResetDone(Object n) {
    return '$n linhas predefinidas reconstruídas';
  }

  @override
  String get bioUnlockAuthReason =>
      'Verifique a biometria para ativar o desbloqueio rápido';

  @override
  String get bioUnlockOn => 'Desbloqueio biométrico ativado';

  @override
  String get bioUnlockBtn => 'Desbloquear com biometria';

  @override
  String get bioUnlockNotAvail => 'Biometria indisponível neste dispositivo';

  @override
  String get itemsSegVaultPlain => 'Cofre';

  @override
  String get setGroupSafety => 'Segurança';

  @override
  String get setGroupLook => 'Personalizar';

  @override
  String get setGroupAbout => 'Central de ajuda';

  @override
  String get setGroupSecurity => 'Segurança e comportamento';

  @override
  String get setGroupSmart => 'Inteligente';

  @override
  String get setGroupSub => 'Assinatura';

  @override
  String get setFabPos => 'Posição do botão Adicionar';

  @override
  String get setFabLeft => 'Esquerda';

  @override
  String get setFabLeftHint =>
      'Move o botão «Adicionar» para baixo à esquerda (canhoto)';

  @override
  String get privacySectionName => 'Privacidade';

  @override
  String get healthDomainCats => 'Tipos de saúde';

  @override
  String get itemStatusInPlace => 'No lugar';

  @override
  String get itemStatusField => 'Status';

  @override
  String get itemStatusLentOut => 'Emprestado';

  @override
  String get itemStatusTransferred => 'Transferido';

  @override
  String get itemStatusConfiscated => 'Apreendido';

  @override
  String get itemStatusLost => 'Perdido';

  @override
  String get itemStatusDiscarded => 'Descartado';

  @override
  String get itemStatusConsumed => 'Consumido';

  @override
  String get itemStatusSold => 'Vendido';

  @override
  String get itemEventLend => 'Emprestar';

  @override
  String get itemEventReturn => 'Devolução';

  @override
  String get itemEventTransfer => 'Transferido';

  @override
  String get itemEventConfiscate => 'Apreendido';

  @override
  String get itemEventLose => 'Registrado como perdido';

  @override
  String get itemEventDiscard => 'Descartado';

  @override
  String get itemEventConsume => 'Consumido';

  @override
  String get itemEventSell => 'Vendido';

  @override
  String get itemEventNote => 'Nota';

  @override
  String get reminderWarranty => 'Garantia';

  @override
  String get reminderValid => 'Válido até';

  @override
  String get reminderReturnDue => 'Devolução';

  @override
  String get reminderTrial => 'Fim do período de teste';

  @override
  String get reminderPremium => 'Renovação automática';

  @override
  String get reminderGrace => 'Expirado — confirme o pagamento';

  @override
  String get reminderClaim => 'Prazo de acionamento';

  @override
  String get warrantyFilterLabel => 'Garantia';

  @override
  String get warrantyAll => 'Todos os itens';

  @override
  String get warrantyIn => 'Na garantia';

  @override
  String get warrantyExpiring => 'Expira em breve';

  @override
  String get warrantyExpired => 'Expirada';

  @override
  String warrantyLeft(Object n) {
    return 'Restam $n dias de garantia';
  }

  @override
  String warrantyExpiredAgo(Object n) {
    return 'Expirou há $n dias';
  }

  @override
  String get subTitle => 'Assinaturas';

  @override
  String get subMonthlyTotal => 'Total mensal';

  @override
  String get subYearlyTotal => 'Total anual';

  @override
  String get subCycleMonthly => 'Mensal';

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
    return '$n cobranças';
  }

  @override
  String get subEmpty => 'Nenhuma cobrança recorrente detectada';

  @override
  String get subEmptyHint =>
      'Detectado quando a mesma descrição + valor aparece ao menos duas vezes em intervalo estável. Coloque o serviço na descrição (ex. «assinatura de vídeo») para melhorar a detecção.';

  @override
  String get subToItem => 'Criar como item';

  @override
  String get subIgnore => 'Ignorar';

  @override
  String get subCreated =>
      'Item de assinatura criado (lembretes de renovação ativos)';

  @override
  String get subEntryTooltip => 'Assinaturas';

  @override
  String get kindPhysical => 'Físico';

  @override
  String get kindVirtual => 'Virtual';

  @override
  String get itemsTitle => 'Itens';

  @override
  String get filterAll => 'Tudo';

  @override
  String get showTerminal => 'Mostrar transferidos (doados/descartados)';

  @override
  String get hideTerminal => 'Ocultar transferidos para fora';

  @override
  String get itemsEmpty => 'Sem itens ainda. Toque + para adicionar';

  @override
  String get filterCategory => 'Categoria';

  @override
  String get filterAllCategories => 'Todas as categorias';

  @override
  String get filterStatus => 'Status';

  @override
  String get filterAllStatuses => 'Todos os status';

  @override
  String get menuReturn => 'Devolver';

  @override
  String get menuGiveAway => 'Doar';

  @override
  String get menuReportLost => 'Registrar como perdido';

  @override
  String get menuDiscard => 'Descartar';

  @override
  String get menuRestore => 'Restaurar para «No lugar»';

  @override
  String get menuAddNote => 'Adicionar nota';

  @override
  String get menuHistory => 'Histórico de eventos';

  @override
  String restoreConfirm(Object name, Object status) {
    return '«$name» está atualmente $status. Restaurar à lista principal? O histórico é mantido e uma nota de restauração é adicionada automaticamente.';
  }

  @override
  String get restoreDone => 'Restaurado';

  @override
  String daysOverdue(Object n) {
    return '$n dias em atraso';
  }

  @override
  String get dueToday => 'Vence hoje';

  @override
  String daysLeft(Object n) {
    return 'Faltam $n dias';
  }

  @override
  String get itemNew => 'Novo item';

  @override
  String get itemEdit => 'Editar item';

  @override
  String get kindHint =>
      'Crie novos tipos primeiro em Gerenciar → Categorias de itens';

  @override
  String get fieldName => 'Nome';

  @override
  String get fieldCategory => 'Categoria';

  @override
  String get fieldQuantity => 'Qtd';

  @override
  String get fieldPrice => 'Preço (CNY)';

  @override
  String get fieldReturnDays => 'Teste (dias)';

  @override
  String get fieldAcquiredDate => 'Data de aquisição';

  @override
  String get fieldLocationRoom => 'Local · Onde';

  @override
  String get fieldLocationSpot => 'Local · Onde exatamente';

  @override
  String get suggestionsHint =>
      'Toque para preencher · Toque longo para remover';

  @override
  String get noMatchHint =>
      'Nenhuma sugestão corresponde. Digite livremente (lembrado ao salvar)';

  @override
  String removeRoomConfirm(Object name) {
    return 'Remover a sugestão «$name»?';
  }

  @override
  String get removeRoomImpact =>
      'Suas sugestões de «Onde exatamente» também são removidas. Afeta só sugestões, não itens registrados.';

  @override
  String removeSpotConfirm(Object name) {
    return 'Remover a sugestão «$name»?';
  }

  @override
  String removeSpotImpact(Object room) {
    return 'Afeta só sugestões sob «$room», não itens registrados.';
  }

  @override
  String get pickRoomFirst =>
      'Escolha primeiro «Onde» à esquerda; «Onde exatamente» vem depois';

  @override
  String get fieldWarranty => 'Garantia até';

  @override
  String get photoSectionTitle => 'Fotos';

  @override
  String get photoAdd => 'Adicionar foto';

  @override
  String get photoMissing => 'Não está neste dispositivo';

  @override
  String get photoMissingHint =>
      'As fotos sincronizam criptografadas ponta a ponta; esta ainda não chegou — sincronize no dispositivo que a adicionou e tente de novo';

  @override
  String get photoPreviewTitle => 'Foto';

  @override
  String get photoDelete => 'Excluir foto';

  @override
  String get photoDeleteTitle => 'Excluir foto';

  @override
  String get photoDeleteConfirm =>
      'Excluir esta foto? A miniatura do item vai junto.';

  @override
  String get photoFileMissing =>
      'A foto não está neste dispositivo nem foi encontrada no canal criptografado da nuvem (a busca foi tentada; sincronize no dispositivo que a adicionou e tente de novo)';

  @override
  String get fieldIssuer => 'Emissor';

  @override
  String get fieldValidUntil => 'Válido até';

  @override
  String get unlimited => 'Sem validade';

  @override
  String get unlimitedLabel => 'Sem validade (longo prazo)';

  @override
  String get unset => 'Não definido';

  @override
  String get fieldWebsite => 'Site';

  @override
  String get websiteHint => 'ex. www.iqiyi.com';

  @override
  String get fieldAccountRef => 'Conta vinculada';

  @override
  String get accountRefHint =>
      'Usuário / telefone / e-mail (nunca guarde senhas; use um gerenciador)';

  @override
  String get fieldBalance => 'Saldo (CNY)';

  @override
  String get autoRenew => 'Renovação automática';

  @override
  String get toastNameRequired => 'O nome é obrigatório';

  @override
  String get toastCategoryRequired => 'Escolha uma categoria';

  @override
  String get toastPriceInvalid => 'Preço inválido (máx. 2 decimais)';

  @override
  String get toastBalanceInvalid => 'Saldo inválido';

  @override
  String get btnUpdate => 'Atualizar';

  @override
  String get deleteItem => 'Excluir';

  @override
  String get deleteItemTitle => 'Excluir item';

  @override
  String deleteItemConfirm(Object name) {
    return 'Excluir «$name»?\nSome da lista (o histórico de eventos fica no banco).';
  }

  @override
  String recordEventTitle(Object name) {
    return '$name · Registrar evento';
  }

  @override
  String get eventTypeLabel => 'Tipo de evento';

  @override
  String get eventOther => 'Outro (personalizado)';

  @override
  String get customTypeLabel => 'Tipo personalizado';

  @override
  String get customTypeHint => 'ex. Conserto / Limpeza';

  @override
  String get eventDateLabel => 'Data do evento';

  @override
  String get counterpartyLabel => 'Pessoa';

  @override
  String get counterpartyRequired => 'Pessoa';

  @override
  String get counterpartyHint => 'Emprestado a / Entregue a / Retido por';

  @override
  String get expectedReturnLabel => 'Devolução prevista';

  @override
  String get toastTypeRequired => 'Escolha ou digite um tipo de evento';

  @override
  String get toastCounterpartyRequired =>
      'A pessoa é obrigatória (emprestado a / entregue a / apreendido por)';

  @override
  String get toastReturnDateRequired => 'Escolha a data prevista de devolução';

  @override
  String get btnRecord => 'Gravar';

  @override
  String get noteLabel => 'Nota';

  @override
  String get itemCategoriesTitle => 'Categorias de itens';

  @override
  String get newKind => 'Novo tipo';

  @override
  String categoryWithCount(Object name, Object n) {
    return '$name ($n)';
  }

  @override
  String newTopCategoryKind(Object kind) {
    return 'Nova de topo ($kind)';
  }

  @override
  String get newKindTitle => 'Nome do novo tipo';

  @override
  String get disableKeepHistoryItems => 'Desativar (itens mantidos)';

  @override
  String get defaultCategoryName => 'Outros';

  @override
  String eventsHistoryTitle(Object name) {
    return 'Histórico de eventos · $name';
  }

  @override
  String get noEvents => 'Sem eventos ainda';

  @override
  String loadFailed(Object e) {
    return 'Falha ao carregar: $e';
  }

  @override
  String expectedReturnOn(Object date) {
    return 'Devolver até $date';
  }

  @override
  String get cfgShowQr => 'QR de migração de dispositivo';

  @override
  String get cfgQrNeedSaved => 'Preencha primeiro a URL do servidor e o token';

  @override
  String get cfgQrHint =>
      'Escaneie o código (ou digite abaixo o código de pareamento de 8 dígitos) e digite a senha mestra no novo dispositivo. O código é de uso único e vale 10 minutos.';

  @override
  String get cfgQrInvalid => 'Código de configuração inválido';

  @override
  String cfgQrExpiry(Object t) {
    return 'Válido até $t (uso único; gere outro após expirar)';
  }

  @override
  String get cfgQrLegacyHint =>
      'Código de configuração antigo importado (continha credenciais). Prefira o novo código de pareamento para migrar, mantendo os dispositivos identificáveis individualmente.';

  @override
  String get cfgQrImported => 'Preenchido — confira e toque Salvar';

  @override
  String get cfgQrScanHint =>
      'Aponte para o QR de configuração do outro dispositivo';

  @override
  String scanCameraFailed(Object detail) {
    return 'Falha ao iniciar a câmera: $detail';
  }

  @override
  String get syncSaved => 'Salvo';

  @override
  String get syncUnsaved => 'Não salvo';

  @override
  String get syncNow => 'Sincronizar agora';

  @override
  String get syncNever => 'Nunca sincronizado';

  @override
  String get syncSyncing => 'Sincronizando…';

  @override
  String get syncNotConfigured => 'Não configurado';

  @override
  String syncOk(Object pushed, Object pulled) {
    return 'OK: enviados $pushed / recebidos $pulled';
  }

  @override
  String syncFailed(Object error) {
    return 'Erro: $error';
  }

  @override
  String get importTitle => 'Importar';

  @override
  String get csvFileLabel => 'Faturas CSV';

  @override
  String get pickCsv => 'Escolha um arquivo de faturas CSV';

  @override
  String get repick => 'Escolher outro arquivo';

  @override
  String get importHint =>
      'Suporta CSV exportados do Alipay / WeChat / Qianji / SuiShouJi / JD Finance (GBK e UTF-8).\nReembolsos, pendentes, transferências e linhas excluídas são ignorados automaticamente; reimportar o mesmo arquivo reporta 0 novas.';

  @override
  String get importUnrecognized =>
      'Formato de fatura não reconhecido: nenhum cabeçalho de fonte suportado encontrado.\nSuportados atualmente: Alipay / WeChat / Qianji / SuiShouJi / JD Finance.\nCertifique-se de exportar o CSV original (não salvo novamente pelo Excel).';

  @override
  String readFileFailed(Object e) {
    return 'Falha ao ler o arquivo: $e';
  }

  @override
  String get noBook => 'Nenhum livro disponível. Crie um em Gerenciar primeiro';

  @override
  String missingCategory(Object n) {
    return '$n linhas sem categoria escolhida (mapeamento padrão falhou). Escolha cada uma ou use outra categoria.';
  }

  @override
  String get confirmImport => 'Importar';

  @override
  String importDone(Object added, Object dup, Object invalid) {
    return 'Importação concluída: $added adicionadas, $dup duplicadas ignoradas, $invalid inválidas ignoradas';
  }

  @override
  String summarySource(Object src) {
    return 'Fonte: $src';
  }

  @override
  String summaryImportable(Object n) {
    return '$n importáveis';
  }

  @override
  String summaryDup(Object n) {
    return '$n duplicados';
  }

  @override
  String summaryNoMap(Object n) {
    return '$n sem categoria';
  }

  @override
  String summarySkipped(Object n) {
    return '$n ignorados automaticamente (reembolso/pendente/excluído etc.)';
  }

  @override
  String get noCategoryLabel => 'Sem categoria';

  @override
  String skipPrefix(Object reason) {
    return 'Ignorado: $reason';
  }

  @override
  String get dupRow => 'Duplicado (mesma impressão digital existente)';

  @override
  String get suspectedDup =>
      'Possível duplicado: mesma hora e valor de um registro existente (nota diferente) — cancele a importação se for o mesmo';

  @override
  String get txnDetailTitle => 'Detalhes da transação';

  @override
  String get detailKind => 'Tipo';

  @override
  String get detailCategory => 'Categoria';

  @override
  String get detailAmount => 'Valor';

  @override
  String get detailAccount => 'Conta';

  @override
  String get detailBalanceAfter => 'Saldo após';

  @override
  String get detailTransferTo => 'Para conta';

  @override
  String get detailReceived => 'Recebido';

  @override
  String get detailRate => 'Cotação';

  @override
  String rateOneTo(Object from, Object rate, Object to) {
    return '1 $from = $rate $to';
  }

  @override
  String get detailCurrency => 'Moeda';

  @override
  String get detailNote => 'Nota';

  @override
  String get detailTags => 'Etiquetas';

  @override
  String get detailOccurredAt => 'Ocorrido em';

  @override
  String get detailCreatedAt => 'Registrado em';

  @override
  String get detailUuid => 'ID';

  @override
  String get noNote => 'Sem nota';

  @override
  String get kindTransferRow => 'Transferência';

  @override
  String get detailDelete => 'Excluir esta transação';

  @override
  String get currentBalanceLabel => 'Saldo atual';

  @override
  String get accountTxns => 'Transações';

  @override
  String get accountTxnsEmpty => 'Sem transações';

  @override
  String fromAccountLine(Object name) {
    return 'De $name';
  }

  @override
  String get trashTitle => 'Lixeira';

  @override
  String get trashScopeLedger => 'Lixeira da contabilidade';

  @override
  String get trashScopeItems => 'Lixeira de itens';

  @override
  String get trashScopeHealth => 'Lixeira de saúde';

  @override
  String get trashScopeToday => 'Lixeira da agenda';

  @override
  String get trashEmpty => 'A lixeira está vazia';

  @override
  String get addFirstTxn => 'Adicionar primeiro lançamento';

  @override
  String trashCount(Object n) {
    return '$n registro(s) excluído(s)';
  }

  @override
  String get trashSub =>
      'Os registros excluídos ficam aqui e podem ser restaurados a qualquer momento';

  @override
  String get restore => 'Restaurar';

  @override
  String get movedToTrash => 'Movido para a lixeira';

  @override
  String selectionCount(num n) {
    return '$n selecionados';
  }

  @override
  String get selectionAll => 'Selecionar tudo';

  @override
  String deletedAtLine(Object time) {
    return 'Excluído em $time';
  }

  @override
  String get trashTabDeleted => 'Excluídos';

  @override
  String get trashTabConflicts => 'Conflitos';

  @override
  String get conflictEmpty => 'Sem snapshots de conflito';

  @override
  String get conflictSub =>
      'Versões sobrescritas por conflitos de sincronização ficam aqui por 30 dias e podem ser restauradas';

  @override
  String conflictLine(Object loser, Object winner) {
    return 'Versão de $loser · sobrescrita em $winner';
  }

  @override
  String get healthEmpty => 'Sem registros de saúde';

  @override
  String get healthAdd => 'Adicionar consulta';

  @override
  String get healthEdit => 'Editar consulta';

  @override
  String healthDatePick(Object date) {
    return 'Data da consulta $date';
  }

  @override
  String get healthOrg => 'Instituição';

  @override
  String get healthDepartment => 'Departamento';

  @override
  String get healthDoctor => 'Médico';

  @override
  String get healthChiefComplaint => 'Queixa principal';

  @override
  String get healthDiagnosis => 'Diagnóstico (conforme o médico)';

  @override
  String get healthTreatment => 'Tratamento e receitas';

  @override
  String get healthFollowupPick => 'Data de retorno (opcional)';

  @override
  String healthFollowupOn(Object date) {
    return 'Retorno $date';
  }

  @override
  String get healthFollowupClear => 'Limpar data de retorno';

  @override
  String get healthNote => 'Nota';

  @override
  String get healthVisitFallback => 'Consulta';

  @override
  String get healthFollowupGen => 'Criar compromisso de retorno';

  @override
  String get healthFollowupDone => 'Compromisso de retorno criado';

  @override
  String healthFollowupSchTitle(Object where) {
    return 'Retorno: $where';
  }

  @override
  String healthYearLabel(Object y) {
    return '$y';
  }

  @override
  String get healthConsentTitle => 'Ativar registros de saúde';

  @override
  String get healthConsentAgree => 'Concordar e ativar';

  @override
  String get healthConsentLater => 'Agora não';

  @override
  String get healthConsentP1 =>
      'O que é armazenado: registros de consultas, planos de medicação e indicadores de saúde, tudo digitado por você manualmente.';

  @override
  String get healthConsentP2 =>
      'Onde é armazenado: somente neste dispositivo (criptografado localmente); a sincronização na nuvem de dados de saúde sempre exige criptografia ponta a ponta.';

  @override
  String get healthConsentP3 =>
      'Retenção: totalmente sob seu controle — exclua qualquer registro ou todos os dados de saúde a qualquer momento.';

  @override
  String get healthConsentP4 =>
      'O Abscondix não fornece conselho médico, diagnóstico ou tratamento. Este recurso é apenas para registro e lembretes.';

  @override
  String get healthTabVisits => 'Consultas';

  @override
  String get healthTabMetrics => 'Indicadores';

  @override
  String get metricEmpty =>
      'Nenhum indicador ainda — adicione um para filtrar por tipo';

  @override
  String get metricAdd => 'Adicionar indicador';

  @override
  String get metricTrendTitle => 'Tendências';

  @override
  String get metricEdit => 'Editar indicador';

  @override
  String metricDatePick(Object date) {
    return 'Medido em $date';
  }

  @override
  String get metricTypeLabel => 'Tipo de indicador';

  @override
  String get metricTypeBp => 'Pressão arterial';

  @override
  String get metricTypeGlucose => 'Glicemia';

  @override
  String get metricTypeWeight => 'Peso';

  @override
  String get metricTypeHeight => 'Altura';

  @override
  String get metricTypeHr => 'Frequência cardíaca';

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
  String get metricValueLabel => 'Valor';

  @override
  String get metricValueRequired => 'O valor não pode ficar vazio';

  @override
  String get metricValueHint => 'ex. 120/80 ou 65,5';

  @override
  String get metricAll => 'Todos';

  @override
  String get metricLatest => 'Mais recente';

  @override
  String get metricEarliest => 'Mais antigo';

  @override
  String get metricCount => 'Contagem';

  @override
  String metricCountN(Object n) {
    return '$n registros';
  }

  @override
  String syncWarnBadCipherSkip(Object n) {
    return 'Ignoradas $n linha(s) criptografadas com chave antiga (dados anteriores a uma troca de chave no servidor; ilegíveis pela chave deste dispositivo, ignoradas)';
  }

  @override
  String get syncWarnGatedStalePush =>
      'Falha ao enviar novas rotas (agenda/cofre/saúde) — recuperará automaticamente após o servidor ser atualizado, sem ação necessária';

  @override
  String get syncWarnGatedStalePull =>
      'Falha ao baixar novas rotas (agenda/cofre/saúde) — recuperará automaticamente após o servidor ser atualizado, sem ação necessária';

  @override
  String syncWarnPhotoBlobFailed(Object detail) {
    return 'Canal de fotos falhou: $detail';
  }

  @override
  String syncWarnPhotoBlobDropped(Object n) {
    return 'O canal de fotos descartou $n blob(s) que falharam na verificação de hash';
  }

  @override
  String get healthTabMeds => 'Medicamentos';

  @override
  String get medEmpty => 'Nenhum plano de medicação ainda';

  @override
  String get medAdd => 'Adicionar medicamento';

  @override
  String get medEdit => 'Editar medicamento';

  @override
  String get medName => 'Medicamento';

  @override
  String get medDosage => 'Dose (ex. 1 comprimido 250 mg)';

  @override
  String get medTimes => 'Horários diários';

  @override
  String get medAddTime => 'Adicionar horário';

  @override
  String medStartPick(Object date) {
    return 'Começa $date';
  }

  @override
  String get medEndPick => 'Data de fim (vazio = contínuo)';

  @override
  String medEndsOn(Object date) {
    return 'até $date';
  }

  @override
  String get medEndClear => 'Limpar data de fim';

  @override
  String get medOngoing => 'Contínuo';

  @override
  String get medRemind => 'Lembrar nos horários';

  @override
  String get medRemindOn => 'Lembrete ativo';

  @override
  String get healthTabExams => 'Exames';

  @override
  String get examEmpty => 'Nenhum registro de exame ainda';

  @override
  String get examAdd => 'Adicionar exame';

  @override
  String get examEdit => 'Editar exame';

  @override
  String examDatePick(Object date) {
    return 'Data do exame $date';
  }

  @override
  String get examKind => 'Tipo de exame';

  @override
  String get examKindExam => 'Check-up';

  @override
  String get examKindBlood => 'Exame de sangue';

  @override
  String get examKindImaging => 'Imagem';

  @override
  String get examKindOther => 'Outro';

  @override
  String get examOrg => 'Instituição';

  @override
  String get examItems => 'Itens e resultados (um por linha)';

  @override
  String get examConclusion => 'Conclusão';

  @override
  String examPhotoN(Object n) {
    return '$n foto(s)';
  }

  @override
  String exportRowsN(Object n) {
    return '$n linhas';
  }

  @override
  String get photoImageFilter => 'Imagens';

  @override
  String get photoSourceTakeCamera => 'Tirar foto';

  @override
  String get photoSourceFromGallery => 'Escolher da biblioteca';

  @override
  String get photoSourceTitle => 'Adicionar foto';

  @override
  String get kitTitle => 'Kit de emergência';

  @override
  String get kitIntro =>
      'Pré-empacote dados importantes para um contato de confiança receber caso um acidente te impeça de acessar sua conta. Pedidos iniciam um período de espera; você pode vetar a qualquer momento, e seu uso normal adia automaticamente a liberação. Pacotes são criptografados ponta a ponta — o servidor não consegue decifrá-los.';

  @override
  String get kitWaitDays => 'Dias de espera';

  @override
  String get kitWaitDaysCustom => 'Dias personalizados';

  @override
  String kitWaitDaysInvalid(Object min, Object max) {
    return 'A espera personalizada deve ter $min-$max dias';
  }

  @override
  String kitMaterialBody(Object url, Object code) {
    return 'Material de resgate do kit de emergência Abscondix\nLink de resgate: $url\nCódigo de resgate: $code\nAbra o link e digite o código (após o período de espera).';
  }

  @override
  String get kitWaitDaysHint =>
      'Contatos devem esperar N dias após pedir; qualquer abertura do app por você adia.';

  @override
  String get kitDaysUnit => 'dias';

  @override
  String get kitDomains => 'Escopo do pacote';

  @override
  String get kitVaultPick =>
      'Entradas do cofre (desligado por padrão; contatos terão essas credenciais em texto simples permanentemente)';

  @override
  String get kitVaultEmpty => 'Ainda não há entradas no cofre';

  @override
  String get kitNote => 'Mensagem';

  @override
  String get kitNoteHint => 'Notas para seus contatos (opcional)';

  @override
  String get kitContacts => 'Contatos (1-3, cada um com seu prazo)';

  @override
  String get kitAddContact => 'Adicionar contato';

  @override
  String get kitClaimCode => 'Código de resgate';

  @override
  String get kitRegenerate => 'Regenerar';

  @override
  String get kitSave => 'Empacotar e salvar';

  @override
  String get kitSavedTitle =>
      'Empacotado — entregue agora o material de resgate';

  @override
  String get kitClaimMaterialHint =>
      'Entregue o material (link + código) aos contatos por outro canal; basta abrir o link e digitar o código (após a espera). O código pode ser regenerado ao editar um contato — guarde o material mais recente.';

  @override
  String get kitSlotLabel => 'Slot';

  @override
  String get kitMaterialCopied => 'Entregue, fechar';

  @override
  String get kitErrNoContact => 'Adicione pelo menos um contato';

  @override
  String get kitErrNoContent =>
      'Selecione pelo menos um escopo ou entrada do cofre';

  @override
  String get kitStatusTitle => 'Status do kit';

  @override
  String get kitBlobSize => 'Tamanho do pacote';

  @override
  String get kitUpdatedAt => 'Atualizado';

  @override
  String get kitRequests => 'Pedidos de acesso';

  @override
  String get kitNoRequests => 'Nenhum pedido pendente';

  @override
  String get kitRequestedAt => 'Pedido';

  @override
  String get kitReadyAt => 'Libera';

  @override
  String get kitVeto => 'Vetar';

  @override
  String get kitVetoDone => 'Pedido vetado';

  @override
  String get kitVetoFail => 'Falha no veto, tente novamente';

  @override
  String get kitClaimMaterialTitle => 'Material de resgate';

  @override
  String get kitMaterialsLocked => 'Cofre bloqueado — material indisponível';

  @override
  String get kitLoadFail =>
      'Falha ao carregar dados do kit (rede ou servidor indisponível)';

  @override
  String get kitRepack => 'Reempacotar';

  @override
  String get kitDelete => 'Excluir kit';

  @override
  String get kitConfirmDelete =>
      'Contatos não poderão mais resgatar (conteúdo já resgatado não pode ser revogado). Excluir?';

  @override
  String get kitDeleted => 'Kit excluído';

  @override
  String get kitDeleteFail => 'Falha ao excluir, tente novamente';

  @override
  String get kitShareButton => 'Compartilhar / Salvar imagem';

  @override
  String get kitCopyButton => 'Copiar texto';

  @override
  String get kitCopiedDone => 'Material de resgate copiado';

  @override
  String get kitShareUnsupported =>
      'Compartilhamento do sistema indisponível aqui — use Copiar texto';

  @override
  String get kitContentTitle => 'Conteúdo do pacote';

  @override
  String get kitRowsUnit => 'linhas';

  @override
  String get kitVaultPickShort => 'Cofre';

  @override
  String get kitFilesSection =>
      'Arquivos do pacote (compartilhados por todos os kits)';

  @override
  String get kitFilesEmpty =>
      'Anexe arquivos arbitrários como testamentos ou contratos — armazenados criptografados; destinatários recebem os originais em files/ após o resgate';

  @override
  String get kitFilesAdd => 'Adicionar arquivos';

  @override
  String get kitContentHint =>
      'Contagens ao vivo da sua biblioteca; o reempacotamento automático mantém o pacote em sincronia (renomear, adicionar, excluir e fotos disparam).';

  @override
  String get kitAddNew => 'Novo kit de emergência';

  @override
  String get visitEmptyLight => 'Nenhuma consulta ainda (exames abaixo)';

  @override
  String get kitEmptyHint =>
      'Nenhum kit ainda — toque no + abaixo à direita para criar o primeiro';

  @override
  String get kitLimitHint => 'Limite de kits atingido';

  @override
  String get kitContactsUnit => 'contatos';

  @override
  String kitPendingN(Object n, Object date) {
    return '$n pedido(s) pendente(s) (mais antigo $date)';
  }

  @override
  String get kitConfigure => 'Configurar kit de emergência';

  @override
  String get kitEdit => 'Editar';

  @override
  String get kitRepacked => 'Reempacotado';

  @override
  String get kitUnlockToView => 'Desbloqueie para ver';

  @override
  String get kitUnlockPassphraseLabel => 'Senha mestra';

  @override
  String get kitUnlocked => 'Desbloqueado';

  @override
  String get kitUnlockFail => 'Senha errada ou falha no desbloqueio';

  @override
  String get kitClaimedOn => 'resgatado em';

  @override
  String get kitVetoedOn => 'vetado em';

  @override
  String get receiptScanTooltip =>
      'Digitalize um recibo para adicionar a transação';

  @override
  String get receiptScanBtn => 'Digitalizar recibo';

  @override
  String get regNickLabel => 'Apelido';

  @override
  String get regAvatarLabel => 'Avatar';

  @override
  String get accProfileEntry => 'Apelido e avatar';

  @override
  String get accProfileRefreshServer => 'Atualizar perfil do servidor';

  @override
  String get accProfileRefreshConfirm =>
      'Isto só apaga o cache local do perfil e busca apelido/avatar do servidor de novo. Outros dados intactos. Continuar?';

  @override
  String get accProfileRefreshDone => 'Perfil atualizado do servidor';

  @override
  String get accProfileRefreshMissing =>
      'Não há perfil no servidor; salve primeiro em outro dispositivo';

  @override
  String get accProfileSaved => 'Perfil atualizado';

  @override
  String get accProfileNeedName => 'O apelido não pode estar vazio';

  @override
  String get layoutEditEntry => 'Editar layout';

  @override
  String get avatarNotImage => 'Não é uma imagem válida, escolha outra';

  @override
  String get storageUsageTitle => 'Armazenamento (dispositivo / nuvem)';

  @override
  String get storageLabelRecords => 'Registros criptografados';

  @override
  String get storageLabelFiles => 'Arquivos';

  @override
  String get storageLabelBackup => 'Backups';

  @override
  String get storageLabelSpace => 'Espaço usado';

  @override
  String get storagePieTitle => 'Detalhamento do armazenamento em nuvem';

  @override
  String get storageCountHint =>
      'As contagens incluem lixeira pendente de limpeza; os totais de nuvem são da conta inteira (todos os dispositivos)';

  @override
  String get noteTitle => 'Nota rápida';

  @override
  String get noteFieldTitle => 'Título (opcional)';

  @override
  String get noteFieldContent => 'Conteúdo';

  @override
  String get noteEmpty => 'Sem notas ainda — toque + para escrever';

  @override
  String get dataAddMedia => 'Foto / vídeo / áudio / arquivo';

  @override
  String get dataAddVault => 'Senha / documento / cartão bancário…';

  @override
  String get dataAddPlace => 'Lugar';

  @override
  String get dataCatPhoto => 'Fotos';

  @override
  String get dataCatVideo => 'Vídeos';

  @override
  String get dataCatAudio => 'Áudio';

  @override
  String get dataCatFile => 'Arquivos';

  @override
  String get dataCatPlace => 'Lugares';

  @override
  String get dataCatAdd => 'Adicionar';

  @override
  String get dataCatOrderEdit => 'Ordem das categorias da biblioteca';

  @override
  String get vaultBoxEmpty =>
      'O cofre está vazio — escolha entradas nas abas para trancá-las aqui';

  @override
  String get vaultBoxMoveOut => 'Tirar do cofre';

  @override
  String get vaultBoxPickTitle => 'Escolha uma entrada para mover ao cofre';

  @override
  String get dataEmptyTitle => 'Sua biblioteca está vazia';

  @override
  String get dataEmptyHint =>
      'Fotos, senhas, documentos, cartões, lugares, notas… guarde aqui; mova itens para o cofre para proteção extra.';

  @override
  String get singleTabTitle => 'Já aberto em outra aba';

  @override
  String get singleTabBody =>
      'Por segurança dos dados, só uma aba por navegador é suportada. Volte à aba aberta; após fechá-la, atualize esta página.';

  @override
  String get storageTotalUsed => 'Total usado';

  @override
  String get storageUnlimited => 'ilimitado';

  @override
  String get storageCloudUnavailable =>
      'O uso da nuvem exige uma conta conectada (servidores antigos não suportados)';

  @override
  String get receiptScanEmpty => 'Nenhum texto de recibo reconhecido';

  @override
  String get receiptScanNoAmount =>
      'Valor não reconhecido, preencha manualmente';

  @override
  String get bellStyleTitle => 'Som do sino';

  @override
  String get bellStyleMarimba => 'Marimba (padrão)';

  @override
  String get bellStyleAlarm => 'Alarme crescente';

  @override
  String get bellStyleAscending => 'Ascendente claro';

  @override
  String get bellStyleBouncy => 'Staccato saltitante';

  @override
  String get bellStyleDuet => 'Dueto de marimba';

  @override
  String get bellStyleLullaby => 'Kalimba suave';

  @override
  String get ocrTurnToText => 'Para texto';

  @override
  String get ocrResultTitle => 'Texto reconhecido';

  @override
  String get ocrWriteIn => 'Gravar no registro';

  @override
  String get ocrCopy => 'Copiar';

  @override
  String get ocrEmpty => 'Nenhum texto reconhecido';

  @override
  String get ocrFailed =>
      'Falha no reconhecimento; tente de novo ou digite manualmente';

  @override
  String get ocrNotSupported =>
      'O reconhecimento de texto não é compatível com este dispositivo';

  @override
  String get ocrFbLink => 'Impreciso? Ajude-nos a melhorar';

  @override
  String get ocrFbDialogTitle => 'Ajudar a melhorar o reconhecimento';

  @override
  String get ocrFbDialogBody =>
      'O e-mail de comentários é lido pela nossa equipe de suporte; as fotos de recibos anexadas servem apenas para melhorar o algoritmo de reconhecimento. Você pode revisar ou remover anexos no seu aplicativo de e-mail antes de enviar. O conteúdo reconhecido nunca é enviado automaticamente — apenas e-mails que você envia saem do dispositivo.';

  @override
  String get ocrFbGo => 'Continuar';

  @override
  String get ocrFbMailSubject =>
      '[OCR] Comentários sobre a qualidade do reconhecimento';

  @override
  String ocrFbMailBody(Object platform, Object version) {
    return 'Descreva o problema de reconhecimento (tipo de documento, o que deu errado):\n\n\nAnexe a foto do documento original (adicione no seu aplicativo de e-mail) — usada apenas para melhorar o algoritmo de reconhecimento.\n\n—\nVersão do app: $version\nPlataforma: $platform';
  }

  @override
  String get groupSectionTitle => 'Compartilhamento familiar';

  @override
  String get groupPageTitle => 'Compartilhamento familiar';

  @override
  String get groupEmpty => 'Sem grupos';

  @override
  String get groupCreate => 'Criar grupo';

  @override
  String get groupCreateHint => 'Nome do grupo (ex. Nossa casa)';

  @override
  String get groupJoin => 'Entrar';

  @override
  String get groupJoinHint => 'Digite o código de convite';

  @override
  String get groupRoleReadwrite => 'Leitura e escrita';

  @override
  String get groupRoleReadonly => 'Somente leitura';

  @override
  String get groupMembersTitle => 'Membros';

  @override
  String get groupInvite => 'Convidar';

  @override
  String get groupInviteTitle => 'Convidar membro';

  @override
  String get groupInviteHint =>
      'Envie este código ou QR para sua família. Uso único, válido por 7 dias.';

  @override
  String get groupInviteRoleLabel => 'Permissão do novo membro';

  @override
  String get groupCopyCode => 'Copiar código';

  @override
  String get groupCopied => 'Copiado';

  @override
  String get groupCreated => 'Grupo familiar criado';

  @override
  String get groupJoined => 'Você entrou no grupo familiar';

  @override
  String get groupLeave => 'Sair';

  @override
  String get groupLeaveConfirm =>
      'Você não verá mais os dados compartilhados deste grupo.';

  @override
  String get groupDissolve => 'Dissolver grupo';

  @override
  String get groupDissolveConfirm =>
      'Todos os membros perderão o acesso aos dados compartilhados, de forma irreversível.';

  @override
  String get groupRemoveMember => 'Remover membro';

  @override
  String get groupRemoveConfirm =>
      'O membro não verá mais os dados compartilhados.';

  @override
  String get groupMakeReadwrite => 'Definir leitura e escrita';

  @override
  String get groupMakeReadonly => 'Definir somente leitura';

  @override
  String get groupMeSuffix => ' (eu)';

  @override
  String get groupOwnerBadge => 'Dono';

  @override
  String get bookShare => 'Compartilhar com grupo familiar';

  @override
  String get bookSharedTooltip => 'Compartilhado com a família';

  @override
  String get ledgerPickBook => 'Escolher livro';

  @override
  String get ledgerMyBooks => 'Meus livros';

  @override
  String get ledgerFamilyBooks => 'Livros da família';

  @override
  String get groupInvitesManage => 'Gerenciar convites';

  @override
  String get groupInviteRevoke => 'Revogar';

  @override
  String get groupInviteRevokeConfirm =>
      'Este código de convite será invalidado imediatamente.';

  @override
  String get groupInviteNone => 'Nenhum convite ativo';

  @override
  String groupInviteUsed(Object used, Object max) {
    return 'Usados $used/$max';
  }

  @override
  String get groupRotating => 'Rotacionando chave compartilhada…';

  @override
  String get groupRotatedDone => 'Chave compartilhada rotacionada';

  @override
  String groupRotateFailed(Object error) {
    return 'Falha na rotação: $error';
  }

  @override
  String get groupShareScope => 'Escopo compartilhado';

  @override
  String get shareTreeEmpty => 'Nada aqui ainda';

  @override
  String get shareRowInheritedTooltip =>
      'Coberto por um escopo superior (domínio/categoria) — descompartilhe o escopo superior para ajustar este item';

  @override
  String get shareTreeRecentLimit => 'Exibindo apenas as últimas 50 entradas';

  @override
  String get groupJoinOpenTitle => 'Permitir novos membros';

  @override
  String get groupJoinOpenSub =>
      'Desligado: todos os códigos de convite ficam suspensos; membros existentes não são afetados';

  @override
  String get inviteStatusActive => 'Ativo';

  @override
  String get inviteStatusUsed => 'Totalmente usado';

  @override
  String get inviteStatusExpired => 'Expirado';

  @override
  String get inviteStatusRevoked => 'Revogado';

  @override
  String get groupRoleReadwriteSub =>
      'Pode adicionar registros, editar e compartilhar o próprio conteúdo';

  @override
  String get groupRoleReadonlySub =>
      'Somente visualizar o conteúdo compartilhado';

  @override
  String get groupScanJoin => 'Escanear para entrar';

  @override
  String get inviteShowQr => 'Mostrar código QR';

  @override
  String get groupMembersLoadError =>
      'Falha ao carregar membros — se você foi removido do grupo, as cópias locais são só referência (limpe em Gerenciamento de dados)';

  @override
  String get regModeInvite => 'Código de convite';

  @override
  String get regEmail => 'E-mail';

  @override
  String get regSendCode => 'Enviar código';

  @override
  String get regModeOpen => 'Cadastro aberto';

  @override
  String get regVCodeLabel => 'Código do e-mail';

  @override
  String get regOpenModeHint =>
      'Código enviado. Digite o código recebido para concluir o registro; falhas mostram o motivo do servidor (janela fechada / cota cheia).';

  @override
  String get accRegisterBody =>
      'URL do servidor + código de convite (uso único, emitido pelo administrador) + senha mestra. Configura sincronização e criptografia de uma vez.';

  @override
  String get regSubmit => 'Registrar';

  @override
  String get regDoneTitle => 'Registrado — sincronização configurada';

  @override
  String regDoneUser(Object id) {
    return 'ID do usuário: $id';
  }

  @override
  String get regDoneNext =>
      'Token salvo (copie acima; recupere depois em Gerenciar → Conta → Ajustes do código de pareamento). A criptografia está ativa e a primeira sincronização foi feita — nada mais a fazer.';

  @override
  String get regDoneNextV2 =>
      'Senha definida, criptografia ativa, primeira sincronização concluída.\n\nPara entrar em outro dispositivo, gere um código de pareamento em Meus dispositivos.';

  @override
  String get regSwitchTitle => 'Trocar de conta? Há dados locais';

  @override
  String get regSwitchBody =>
      'Este dispositivo ainda mantém dados e chaves da conta atual. Trocar agora enviaria esses dados à nova conta na próxima sincronização. Recomendado: limpe os dados locais (a cópia no servidor da conta antiga fica intacta), defina uma nova senha mestra e sincronize.';

  @override
  String get regSwitchWipe => 'Limpar e trocar';

  @override
  String get accRegister => 'Criar conta';

  @override
  String get accCodeHint =>
      'Código de convite de uso único emitido pelo administrador no console — usado para criar uma nova conta';

  @override
  String get accNewPassHint =>
      'Mín. 8 caracteres; criptografa seus dados — redefina com o código de recuperação se perder';

  @override
  String get accFieldUrl => 'URL do servidor';

  @override
  String get accFieldInviteCode => 'Código de convite';

  @override
  String get accFieldToken => 'Token da conta';

  @override
  String get accFieldMasterPass => 'Senha mestra';

  @override
  String get accScanLogin => 'Escanear para entrar';

  @override
  String get accPairGenerate => 'Entrar na web (código)';

  @override
  String get accPairLoginWeb => 'Entrar com código';

  @override
  String get accPairCodeLogin => 'Entrar';

  @override
  String get accPairCodeLabel => 'Código de pareamento';

  @override
  String get accPairCodeHint =>
      'Gere um código de 8 dígitos em um celular conectado. Válido 10 minutos, uso único.';

  @override
  String get accPairLoginBody =>
      'Digite o código de pareamento do celular e a senha mestra. O código só troca por um token de sessão; os dados ainda exigem a senha mestra. Os dados locais da conta atual serão apagados (servidor intacto) e então a conta restaurada.';

  @override
  String get accPairCodeTitle => 'Código de pareamento web';

  @override
  String accPairCodeExpires(Object time) {
    return 'Válido até $time';
  }

  @override
  String get accPairCodeCopy => 'Copiar';

  @override
  String get accPairCodeCopied => 'Código copiado';

  @override
  String get accPairCodeRefresh => 'Atualizar código';

  @override
  String get accPairCodeInvalid => 'Código inválido; gere um novo';

  @override
  String get accPairCodeExpired =>
      'Código expirado; atualize e tente novamente';

  @override
  String get accPairLocked =>
      'Tentativas demais. Tente novamente em 15 minutos.';

  @override
  String get accNeedFields => 'Preencha todos os campos (senha ≥ 8 caracteres)';

  @override
  String get accLoginTitle => 'Entrar';

  @override
  String get accLoginNeedFields => 'Preencha todos os campos';

  @override
  String get accLoginBody =>
      'Digite a senha mestra para entrar (credenciais do QR)';

  @override
  String accResendIn(Object s) {
    return 'Reenviar em ${s}s';
  }

  @override
  String accCodeSent(Object delivery) {
    return 'Código enviado ($delivery)';
  }

  @override
  String get accSwitch => 'Trocar de conta';

  @override
  String get devicesPairCodeExpires => 'Válido até';

  @override
  String get accAddDevice => 'Adicionar dispositivo';

  @override
  String get devicesTitle => 'Meus dispositivos';

  @override
  String get devicesEmpty =>
      'Nenhum dispositivo pareado (este não entrou por código de pareamento, ou o servidor está desatualizado)';

  @override
  String devicesLoadFail(Object e) {
    return 'Falha ao carregar: $e';
  }

  @override
  String get devicesUnsupported =>
      'Servidor antigo demais; o gerenciamento de dispositivos não é suportado';

  @override
  String get deviceCurrent => 'Atual';

  @override
  String deviceLastUsed(Object t) {
    return 'Última atividade: $t';
  }

  @override
  String get deviceRevoke => 'Revogar';

  @override
  String get deviceRevokeTitle => 'Revogar sessão do dispositivo';

  @override
  String get deviceRevokeBody =>
      'Após revogar, a sincronização nele para imediatamente; os dados locais (fotos e chaves incluídos) serão apagados automaticamente na próxima vez que ficar online (irreversível). O dispositivo precisa ficar online para o apagamento ocorrer.';

  @override
  String get deviceRevokeCurrentBody =>
      'Este é o dispositivo ATUAL! Após revogar, a sincronização para e TODOS os dados locais (fotos e chaves incluídos) serão apagados na próxima vez que ficar online (irreversível). Certifique-se de que nada local ainda é necessário.';

  @override
  String get deviceRevoked => 'Dispositivo revogado';

  @override
  String get deviceRevokeCurrentDone =>
      'Dispositivo atual revogado — os dados locais serão apagados na próxima sincronização online; pareie novamente para continuar';

  @override
  String get syncLocked => 'Bloqueado';

  @override
  String get syncSessionRevoked =>
      'Este dispositivo foi revogado remotamente — os dados locais foram apagados; pareie novamente ou entre de novo';

  @override
  String get accRecoverTitle => 'Recuperar token de sincronização';

  @override
  String get accRecoverBody =>
      'Recupere seu token por um código enviado ao seu e-mail vinculado (token antigo é revogado; os dados ainda exigem sua senha mestra)';

  @override
  String get accRecoverSendCode => 'Enviar código';

  @override
  String get accRecoverCodeHint => 'Digite o código de 6 dígitos do e-mail';

  @override
  String get accRecoverCodeSent =>
      'Código enviado (se esse e-mail tiver conta)';

  @override
  String get accRecoverSubmit => 'Verificar e reemitir';

  @override
  String get accRecoverDone =>
      'Novo token emitido — digite sua senha mestra na próxima etapa';

  @override
  String get accEmailLoginWrongPass => 'Senha incorreta, tente novamente';

  @override
  String get accEmailLoginTitle => 'Entrar por e-mail';

  @override
  String get accEmailLoginSend => 'Enviar código de pareamento';

  @override
  String get accEmailLoginBody =>
      'Digite seu e-mail vinculado; um código de pareamento será enviado (válido por 10 minutos)';

  @override
  String get accEmailLoginCodeSent =>
      'Código enviado; verifique sua caixa de entrada';

  @override
  String get accEmailLoginCodeHint =>
      'Código de pareamento do e-mail (válido por 10 min)';

  @override
  String get accEmailLoginStep2Body =>
      'Digite o código de pareamento do e-mail e sua senha mestra';

  @override
  String get accLoginDone => 'Conectado';

  @override
  String get accRecoverEntry => 'Recuperar token';

  @override
  String get accSwitchBody =>
      'Os dados locais da conta atual serão apagados (servidor intacto); depois a nova conta é configurada, sua chave restaurada com a senha mestra e sincronizada.';

  @override
  String get accSwitchTokenHint =>
      'O token da conta: mostrado uma vez no registro, copiável via «Ajustes do código de pareamento» no dispositivo antigo, ou trazido escaneando seu QR de migração';

  @override
  String get accSwitchPassHint => 'Senha mestra dessa conta';

  @override
  String get accSwitchDone => 'Conta alterada';

  @override
  String get accDelete => 'Excluir conta';

  @override
  String get accDeletePassHint => 'Digite sua senha mestra para confirmar';

  @override
  String get accDeleteWrongPass => 'Senha mestra incorreta';

  @override
  String get accDeleteWarning =>
      'AVISO: ① TODOS os dados desta conta no servidor (sincronização / fotos / backups / grupos compartilhados) serão excluídos permanentemente; ② direitos comprados (plano, prazo) são zerados, irrecuperáveis; ③ dados e configurações locais também são apagados. Excluir mesmo assim?';

  @override
  String get accDeleteNoConfig => 'Nenhuma conta configurada neste dispositivo';

  @override
  String get accDeleteDone => 'Conta excluída; dispositivo redefinido';

  @override
  String get accLock => 'Bloquear';

  @override
  String get accSignOutDone =>
      'Desconectado: os dados locais deste dispositivo foram apagados';

  @override
  String get wipeLocalConfirmNew =>
      'Apaga TODOS os dados e configurações locais, restaurando o estado de instalação limpa. Os dados do servidor ficam intactos. Continuar?';

  @override
  String get gateSwitchRecover =>
      'Recuperar com token da conta (trocar de conta)';

  @override
  String get gateSwitchRecoverHint =>
      'Tem seu token e senha mestra? Restaure este dispositivo direto do servidor — sem precisar redefinir.';

  @override
  String get gateNoRecoveryHint =>
      'Nenhuma chave recuperável neste dispositivo (envelope local e configuração do servidor ausentes); a senha não consegue desbloquear.';

  @override
  String get gateResetTitle => 'Redefinir dispositivo';

  @override
  String get gateResetBody =>
      'Apaga todos os dados e configurações locais, voltando ao estado de instalação limpa (servidor intacto). É a única saída. Redefinir?';

  @override
  String get subCloudBackup => 'Backup em nuvem';

  @override
  String get accBadToken =>
      'Token inválido ou servidor inacessível; confira a URL do servidor e o token da conta';

  @override
  String get accAdminTokenRejected =>
      'Esse é o token de administrador (SYNC_TOKEN) e não pode entrar como conta — use um token de usuário (console/registro)';

  @override
  String get quickCaptureTxn => 'Adicionar lançamento';

  @override
  String get quickCaptureItem => 'Adicionar item';

  @override
  String get quickCaptureVault => 'Adicionar entrada no cofre';

  @override
  String get placeFavAdd => 'Adicionar local';

  @override
  String get clNew => 'Nova lista';

  @override
  String get shareTreeOwnerScoped => 'Compartilhado pelo dono';

  @override
  String get quickCaptureSchedule => 'Adicionar compromisso';

  @override
  String get quickCaptureHealthVisit => 'Consulta';

  @override
  String get quickCaptureHealthMetric => 'Indicador';

  @override
  String get quickCaptureHealthMed => 'Medicamento';

  @override
  String get quickCaptureHealthExam => 'Exame';

  @override
  String get segBasic => 'Básico';

  @override
  String get segDetail => 'Detalhes';

  @override
  String get segExtra => 'Mais';

  @override
  String get segLink => 'Vínculos e lembretes';

  @override
  String get emptyTasksHint =>
      'Este cartão de tarefa desaparece após seu primeiro registro';

  @override
  String get importBillTask => 'Importar faturas';

  @override
  String get accStatusTitle => 'Status da conta';

  @override
  String get accAccountManage => 'Gerenciar conta';

  @override
  String get errAccNameEmpty => 'O nome da conta é obrigatório';

  @override
  String get errAccKindUnknown => 'Tipo de conta desconhecido';

  @override
  String get errAccCurrencyUnknown => 'Moeda desconhecida (conjunto comum)';

  @override
  String get errAccNotFound => 'Conta não encontrada ou excluída';

  @override
  String get errAccTransferSame =>
      'As contas da transferência devem ser diferentes';

  @override
  String get errAccAmountPositive => 'O valor deve ser positivo';

  @override
  String get errAccToAmountPositive => 'O valor recebido deve ser positivo';

  @override
  String get errTxnKindInvalid => 'Deve ser despesa ou receita';

  @override
  String get errTxnAmountPositiveInt =>
      'O valor deve ser um inteiro positivo (centavos)';

  @override
  String get errTxnRefMissing => 'Livro/categoria é obrigatório';

  @override
  String get errBookNameEmpty => 'O nome do livro é obrigatório';

  @override
  String get errCatNameEmpty => 'O nome da categoria é obrigatório';

  @override
  String get errCatKindInvalid =>
      'O tipo de categoria deve ser despesa ou receita';

  @override
  String get errShareConflictAncestor =>
      'Este item está coberto por um escopo de compartilhamento superior (domínio/categoria) — remova primeiro o compartilhamento superior';

  @override
  String get errHibpKeyInvalid =>
      'Chave de API do HIBP inválida (verifique a assinatura e a chave)';

  @override
  String get errHibpRateLimited =>
      'Limite de requisições do HIBP — tente novamente mais tarde';

  @override
  String errHibpQueryFailed(Object status) {
    return 'Falha na consulta de vazamentos (HTTP $status)';
  }

  @override
  String errHibpPasswordCheckFailed(Object status) {
    return 'Falha na verificação de senha (HTTP $status)';
  }

  @override
  String get errHibpEmailInvalid => 'Formato de e-mail inválido';

  @override
  String errKitContactsRange(Object max) {
    return 'Os contatos devem estar entre 1 e $max';
  }

  @override
  String get errKitSlotDuplicate =>
      'Slots de contato duplicados — ajuste e tente novamente';

  @override
  String get errKitConfigUnavailable =>
      'Configuração local indisponível (chave bloqueada ou não configurada)';

  @override
  String get errFcDirectionUnknown => 'A direção deve ser despesa ou receita';

  @override
  String get errFcAmountPositive =>
      'O valor deve ser um inteiro positivo (centavos)';

  @override
  String get errFcDateFormat => 'A data deve estar no formato yyyy-MM-dd';

  @override
  String get errFcRepeatUnknown => 'Repetição desconhecida';

  @override
  String get errFcUntilFormat =>
      'O fim da repetição deve estar no formato yyyy-MM-dd';

  @override
  String get errFcUntilBeforeDate =>
      'O fim da repetição não pode ser anterior à data prevista';

  @override
  String get errFcCertaintyUnknown => 'Nível de certeza desconhecido';

  @override
  String get trashDomainForecast => 'Orçamento';

  @override
  String get ledgerSegBudget => 'Orçamento';

  @override
  String get quickCaptureForecast => 'Adicionar previsão';

  @override
  String get fcHint =>
      'Previsões são apenas estimativas e podem divergir do real; nunca são lançadas automaticamente como transações.';

  @override
  String get fcPeriodTitle => 'Esperado neste período';

  @override
  String get fcExpectedNet => 'Líquido esperado';

  @override
  String get fcProjectionTitle => 'Projeção de saldo';

  @override
  String get fcScenarioConservative => 'Conservadora';

  @override
  String get fcScenarioNeutral => 'Neutra';

  @override
  String get fcScenarioOptimistic => 'Otimista';

  @override
  String fcLowestAt(Object date, Object amount) {
    return 'Mínimo em $date · $amount';
  }

  @override
  String fcShortfall(Object date, Object amount) {
    return 'Déficit projetado de $amount em $date — saídas comprometidas podem exceder seu saldo';
  }

  @override
  String fcHorizonDays(Object n) {
    return 'Próximos $n dias';
  }

  @override
  String get fcGroupExpired => 'Expiradas';

  @override
  String fcGroupSoonDays(Object n) {
    return 'Próximos $n dias';
  }

  @override
  String get fcGroupPeriod => 'Este período';

  @override
  String get fcGroupLater => 'Depois';

  @override
  String get fcCertaintyCommitted => 'Fixo';

  @override
  String get fcCertaintyLikely => 'Provável';

  @override
  String get fcCertaintyPossible => 'Possível';

  @override
  String get fcRepeatNone => 'Uma vez';

  @override
  String get fcRepeatWeekly => 'Semanal';

  @override
  String get fcRepeatMonthly => 'Mensal';

  @override
  String get fcRepeatQuarterly => 'Trimestral';

  @override
  String get fcRepeatYearly => 'Anual';

  @override
  String get fcFormNew => 'Nova previsão';

  @override
  String get fcFormEdit => 'Editar previsão';

  @override
  String get fcFieldAmount => 'Valor (yuan)';

  @override
  String get fcFieldCategory => 'Categoria';

  @override
  String get fcCategoryUnset => 'Sem classificação';

  @override
  String get fcFieldExpectedDate => 'Data prevista';

  @override
  String get fcFieldRepeat => 'Repetir';

  @override
  String get fcFieldRepeatUntil => 'Repetir até';

  @override
  String get fcRepeatUntilUnset => 'Sem data fim';

  @override
  String get fcFieldCertainty => 'Certeza';

  @override
  String get fcFieldAccount => 'Conta';

  @override
  String get fcAccountUnset => 'Não especificado';

  @override
  String get fcFieldNote => 'Nota';

  @override
  String get fcAmountInvalid => 'O valor deve ser um número positivo';

  @override
  String get fcFixedHint =>
      'Despesas fixas geralmente ocorrem todo mês — repetição mensal é o melhor encaixe';

  @override
  String get fcDeleteTitle => 'Excluir previsão';

  @override
  String get fcDeleteConfirm =>
      'Será movida para a lixeira e poderá ser restaurada a qualquer momento.';

  @override
  String get fcDetailTitle => 'Detalhe da previsão';

  @override
  String get fcNextOccurrence => 'Próxima ocorrência';

  @override
  String get fcRecordNow => 'Lançar agora';

  @override
  String get fcRecordHint =>
      'Preenche o formulário da transação — nada é lançado até você confirmar.';

  @override
  String get fcEmpty =>
      'Sem previsões ainda. Toque + para adicionar aluguel, salário, bônus e mais.';

  @override
  String get fcPurge => 'Limpar expiradas';

  @override
  String fcPurgeDone(Object n) {
    return '$n limpas';
  }

  @override
  String get fcPurgeNone => 'Nada expirado';

  @override
  String get fcExpiredTag => 'Expirada (não registrada)';

  @override
  String get errVisitDateFormat =>
      'A data da consulta deve estar no formato yyyy-MM-dd';

  @override
  String get errVisitFollowupDateFormat =>
      'A data de retorno deve estar no formato yyyy-MM-dd';

  @override
  String get errMetricDateFormat =>
      'A data da medição deve estar no formato yyyy-MM-dd';

  @override
  String get errMetricTypeEmpty => 'O tipo de indicador é obrigatório';

  @override
  String get errMetricValueEmpty => 'O valor é obrigatório';

  @override
  String errMedTimesCount(Object max) {
    return 'As tomadas diárias devem ser de 1 a $max';
  }

  @override
  String get errMedTimeFormat => 'A hora deve estar no formato HH:mm';

  @override
  String get errMedStartDateFormat =>
      'A data de início deve estar no formato yyyy-MM-dd';

  @override
  String get errMedEndDateFormat =>
      'A data de término deve estar no formato yyyy-MM-dd';

  @override
  String get errMedEndBeforeStart =>
      'A data de término não pode ser anterior à de início';

  @override
  String get errExamDateFormat =>
      'A data do exame deve estar no formato yyyy-MM-dd';

  @override
  String get errExamKindEmpty => 'O tipo de exame é obrigatório';

  @override
  String get errItemKindEmpty => 'O tipo é obrigatório';

  @override
  String get errItemRefEmpty => 'O item é obrigatório';

  @override
  String get errItemNameEmpty => 'O nome do item é obrigatório';

  @override
  String get errItemCategoryEmpty => 'A categoria é obrigatória';

  @override
  String get errItemQuantityMin => 'A quantidade deve ser ≥ 1';

  @override
  String get errItemReturnDaysMin => 'Os dias de devolução/teste devem ser ≥ 1';

  @override
  String get errItemStatusEmpty => 'O status é obrigatório';

  @override
  String get errItemNotFound => 'Item não encontrado ou excluído';

  @override
  String get errEventTypeEmpty => 'O tipo de evento é obrigatório';

  @override
  String get errEventDateFormat => 'A data deve estar no formato yyyy-MM-dd';

  @override
  String get errEventReturnDateFormat =>
      'A data prevista de devolução deve estar no formato yyyy-MM-dd';

  @override
  String get errIcatNameEmpty => 'O nome da categoria é obrigatório';

  @override
  String get errIcatKindEmpty => 'O tipo é obrigatório';

  @override
  String get errSchTitleEmpty => 'O título é obrigatório';

  @override
  String get errSchDateFormat => 'A data deve estar no formato yyyy-MM-dd';

  @override
  String get errSchTimeFormat => 'A hora deve estar no formato HH:mm';

  @override
  String get errSchKindUnknown => 'Tipo desconhecido';

  @override
  String get errSchRepeatUnknown => 'Repetição desconhecida';

  @override
  String get errVltSiteEmpty => 'O nome é obrigatório';

  @override
  String get errVltUserEmpty => 'A conta é obrigatória';

  @override
  String get errVltSecretEmpty => 'O segredo/número é obrigatório';

  @override
  String get errVltTypeUnknown => 'Tipo de entrada desconhecido';

  @override
  String get errVltTotpBase32 => 'O segredo TOTP deve ser Base32';

  @override
  String get errMkPassSet =>
      'A senha mestra já está definida (use Alterar senha)';

  @override
  String get errMkPassUnset => 'A senha mestra ainda não foi definida';

  @override
  String get errMkUnavailable =>
      'Criptografia não pronta — restaure com a senha mestra';

  @override
  String get errGkInviteBad =>
      'Código de convite incorreto ou envelope danificado';

  @override
  String get errGkEnvelopeBad =>
      'Falha ao abrir o envelope do grupo (chave incompatível ou não é destinatário)';

  @override
  String get errGkContentBad => 'Conteúdo do envelope do grupo inválido';

  @override
  String get errCbKeyUnavailable =>
      'Criptografia não pronta (restaure primeiro com a senha mestra)';

  @override
  String get errCbFormatBad =>
      'O formato do conteúdo do backup não corresponde';

  @override
  String get errNetUnreachable =>
      'Não foi possível conectar ao servidor. Verifique a conexão de rede e o endereço do servidor. Se o erro persistir logo após instalar o app, permita o acesso à rede nas configurações do sistema (Dados sem fio / Rede local) e tente novamente.';

  @override
  String get errMedNameEmpty => 'O nome do medicamento é obrigatório';

  @override
  String get errMemberNameEmpty => 'O nome do membro não pode estar vazio';

  @override
  String get errGkPhotoFekFail =>
      'Falha ao desembrulhar a chave de foto (chave local incompatível) — restaure as chaves antes de compartilhar';

  @override
  String get errSyncNotConfigured =>
      'Configure primeiro o endereço do servidor e o token';

  @override
  String get errE2eeAlreadyEnabled =>
      'O E2EE já está ativado neste servidor — toque em «Desbloquear com frase mestra» e digite a frase original. Reativar geraria uma chave nova e tornaria os dados antigos ilegíveis';

  @override
  String get errE2eeLocalDataNoEnvelope =>
      'Este aparelho contém dados cifrados com uma chave antiga, mas o servidor não tem o envelope correspondente. Reativar tornaria esses dados permanentemente ilegíveis. Conecte-se ao servidor original (troque de conta e digite a frase original) ou escolha «Apagar dados locais»';

  @override
  String get errE2eeOtherDeviceEnabled =>
      'Outro aparelho ativou o E2EE primeiro. Toque em «Desbloquear com frase mestra» e use a frase original — reativar tornaria os dados antigos ilegíveis';

  @override
  String get errE2eeEnvelopeMissing =>
      'Sem envelope de chave no servidor (ative primeiro no aparelho original)';

  @override
  String get errE2eeEnvelopeIncomplete =>
      'O envelope do servidor está incompleto (falta wrapped_dek)';

  @override
  String get errE2eeRecoveryUnsupported =>
      'A versão do servidor não suporta códigos de recuperação — atualize o servidor primeiro';

  @override
  String get errE2eeRecoveryEnvelopeMissing =>
      'Sem envelope de código de recuperação no servidor (gere primeiro no aparelho original)';

  @override
  String get errE2eeRecoveryEnvelopeIncomplete =>
      'O envelope de recuperação do servidor está incompleto (falta wrapped_dek)';

  @override
  String get errE2eeNoLocalRecoveryEnvelope =>
      'Sem envelope de recuperação neste aparelho';

  @override
  String get errE2eeKeyMismatchServer =>
      'A chave local não corresponde ao envelope do servidor e a frase não consegue decifrá-lo. A chave local antiga foi desativada; desbloqueie com a frase mestra atual do servidor ou use um código de recuperação';

  @override
  String get errE2eePassWrong =>
      'Frase incorreta (o envelope do servidor também foi tentado). Se mudou recentemente noutro aparelho, digite a mais recente; se falhar, verifique a rede e tente de novo';

  @override
  String get errE2eeLockedHint =>
      'Bloqueado — digite a frase mestra para desbloquear e sincronizar automaticamente';

  @override
  String get errE2eeDecryptMismatch =>
      'Falha na decifragem: a chave local não corresponde ao texto cifrado do servidor — num aparelho novo ou após reinstalar, use «Desbloquear com frase mestra»';

  @override
  String get errGroupKeyEnvelopeMissing =>
      'Falta o envelope de chave do grupo neste aparelho — entre novamente com um código de convite';

  @override
  String errGroupMemberKeysMissing(String count) {
    return 'Faltam chaves públicas de identidade dos membros ($count) — rotação cancelada';
  }

  @override
  String get errGroupMemberKeysUnavailable =>
      'Não foi possível obter as chaves públicas dos membros — rotação indisponível';

  @override
  String get errGroupInviteEnvelopeMissing =>
      'Falta o envelope de chave ao convite';

  @override
  String get errGroupKeyNotReady =>
      'Entrou no grupo, mas a chave do grupo ainda não está pronta';

  @override
  String get errGroupKeyUnavailable =>
      'Chave do grupo indisponível — entre novamente no grupo';

  @override
  String get errSubCategoryCreateFailed => 'Falha ao criar a categoria';

  @override
  String get errGkInviteNoEnvelope =>
      'O convite não tem envelope de chave — peça ao dono do grupo um novo convite';

  @override
  String get errGkJoinKeysPending =>
      'Você entrou no grupo, mas a chave dele ainda não está pronta — sincronize novamente ou peça ao dono para rotacionar a chave e reenviar o convite';

  @override
  String get errGkRotateMembersMissing =>
      'Alguns membros não têm chave pública de identidade; rotação abortada — peça que concluam a configuração de chaves primeiro';

  @override
  String get forgetTitle => 'Notas efêmeras';

  @override
  String get forgetLocalOnly => 'Somente este dispositivo';

  @override
  String get forgetHint => 'Anote rápido — queima no vencimento…';

  @override
  String get forgetAdd => 'Anotar (TTL padrão)';

  @override
  String get forgetOptions => 'Opções da nota';

  @override
  String get forgetDirectionLabel => 'Direção';

  @override
  String get forgetDirNone => 'Nenhuma';

  @override
  String get forgetDirOut => 'Emprestado';

  @override
  String get forgetDirIn => 'Tomado emprestado';

  @override
  String get forgetAmountLabel => 'Valor (opcional)';

  @override
  String get forgetAmountInvalid => 'Valor inválido';

  @override
  String get forgetNeedContent => 'Escreva algo primeiro';

  @override
  String get forgetSave => 'Salvar';

  @override
  String get forgetTtlLabel => 'Manter por';

  @override
  String forgetTtlDays(Object days) {
    return '$days d';
  }

  @override
  String get forgetTtlCustom => 'Personalizado';

  @override
  String forgetTtlCustomLabel(Object max) {
    return 'Dias (1-$max)';
  }

  @override
  String forgetTtlInvalid(Object max) {
    return 'Os dias devem ficar entre 1 e $max';
  }

  @override
  String get forgetSaveOptions => 'Salvar opções';

  @override
  String get forgetEmpty =>
      'Nada pendente — anote uma linha; queima no vencimento';

  @override
  String get forgetBurnToday => 'Queima hoje';

  @override
  String get forgetBurnTomorrow => 'Queima amanhã';

  @override
  String forgetBurnInDays(Object days) {
    return '$days d restantes';
  }

  @override
  String get forgetBurnNow => 'Queimando';

  @override
  String get forgetSettleTooltip => 'Quitar (queimar agora)';

  @override
  String get forgetBurned => 'Queimada';

  @override
  String forgetAdded(Object days) {
    return 'Anotado — queima em $days d';
  }

  @override
  String get vltTypePasskey => 'Passkey';

  @override
  String get vltSitePasskey => 'Site ou serviço';

  @override
  String get vltFieldRecovery => 'Códigos de recuperação (opcional)';

  @override
  String get vltAuthenticator => 'Passkey armazenado em';

  @override
  String get vltAuthIcloud => 'Chaveiro do iCloud';

  @override
  String get vltAuthBrowser => 'Navegador ou celular';

  @override
  String get vltAuthHardware => 'Chave de segurança física';

  @override
  String get vltAuthManager => 'Gerenciador de senhas';

  @override
  String get vltAuthOther => 'Outro';

  @override
  String get accE2eeIgnoreBtn => 'Ignorar dados antigos';

  @override
  String get placeKindName => 'Locais';

  @override
  String get placeAddAction => 'Adicionar local';

  @override
  String get placeEmpty =>
      'Sem locais salvos ainda — restaurantes, cantos secretos, qualquer lugar que você ame';

  @override
  String get placeGroupUngrouped => 'Sem grupo';

  @override
  String get placeFormAdd => 'Adicionar local';

  @override
  String get placeFormEdit => 'Editar local';

  @override
  String get placeFieldName => 'Nome do local';

  @override
  String get placeFieldNote => 'Nota (opcional)';

  @override
  String get placeFieldGroup => 'Grupo (opcional)';

  @override
  String get placeAdded => 'Salvo';

  @override
  String get placeUpdated => 'Atualizado';

  @override
  String get placeDeleted => 'Excluído';

  @override
  String placeDeleteConfirm(Object name) {
    return 'Excluir «$name»?';
  }

  @override
  String get placeDeleteImpact =>
      'Somente este favorito é removido; os demais dados não são afetados.';

  @override
  String get clPageTitle => 'Checklists';

  @override
  String get clCreate => 'Nova checklist';

  @override
  String get clPresetSection => 'Checklists predefinidas';

  @override
  String get clMySection => 'Minhas checklists';

  @override
  String get clMyEmpty =>
      'Sem checklists próprias — preparação de viagem, revisão de projeto… crie abaixo';

  @override
  String clSubtitle(Object n) {
    return '$n itens';
  }

  @override
  String clSubtitleRich(Object n) {
    return '$n itens · com notas de uso';
  }

  @override
  String get clCreateTitle => 'Nova checklist';

  @override
  String clEditTitle(Object t) {
    return 'Editar «$t»';
  }

  @override
  String get clFieldTitle => 'Título da checklist';

  @override
  String get clFieldItem => 'Item';

  @override
  String get clFieldDetail => 'Nota (opcional — como fazer / cuidados)';

  @override
  String get clAddItem => 'Adicionar item';

  @override
  String get clEdit => 'Editar checklist';

  @override
  String get clResetChecks => 'Zerar marcações';

  @override
  String get clResetDone => 'Zerada — pronta para a próxima rodada';

  @override
  String get clCreated => 'Checklist criada';

  @override
  String get clSaved => 'Checklist salva';

  @override
  String get clGone => 'Checklist não encontrada (pode ter sido excluída)';

  @override
  String get clErrTitleEmpty => 'O título não pode ficar vazio';

  @override
  String get clErrNoItems => 'Pelo menos um item é necessário';

  @override
  String get placeFieldAddress => 'Endereço (opcional)';

  @override
  String get placeFieldAddressHint =>
      'ex. Rua Zhongshan 88 (toque para navegar)';

  @override
  String get placeFieldCoord => 'Coordenadas (opcional)';

  @override
  String get placeFieldCoordHint =>
      'Cole um link de mapa ou coordenadas, ex. 39.9042, 116.4074';

  @override
  String get albumTitle => 'Biblioteca';

  @override
  String get albumEmpty =>
      'Nada ainda — toque + para adicionar (foto / vídeo / áudio / arquivo, criptografado ponta a ponta)';

  @override
  String get albumAddPhoto => 'Adicionar lembrança';

  @override
  String get albumRecStart => 'Iniciar gravação';

  @override
  String get albumRecRunning => 'Gravando… toque «Parar» para salvar';

  @override
  String get albumRecHint =>
      'A gravação é criptografada e guardada em Lembranças (visível só neste dispositivo e nos sincronizados)';

  @override
  String get albumFormatsHint =>
      'Arquivos: PDF / Word / Excel / PPT / TXT / Markdown / CSV / JSON / ZIP; áudio e vídeo: MP3 / M4A / WAV / MP4 / MOV e mais; até 128MB cada, criptografado ponta a ponta';

  @override
  String get attachSectionTitle => 'Anexos (criptografados ponta a ponta)';

  @override
  String get attachOcrHint =>
      'Toque numa foto para visualizar — reconhecimento de texto disponível na visualização';

  @override
  String get attachAddPhoto => 'Foto';

  @override
  String get attachAddVideo => 'Vídeo';

  @override
  String get attachAddRec => 'Áudio';

  @override
  String get attachAddFile => 'Arquivo';

  @override
  String get attachAdd => 'Adicionar anexo';

  @override
  String get attachOpen => 'Abrir';

  @override
  String attachBadType(Object ext) {
    return 'Tipo .$ext não suportado (PDF/Office/TXT/ZIP etc. suportados)';
  }

  @override
  String get attachRec => 'Gravar';

  @override
  String get attachRecStop => 'Parar';

  @override
  String get attachMicDenied =>
      'Permissão de microfone negada (permita nas configurações e tente de novo)';

  @override
  String get attachVideo => 'Vídeo';

  @override
  String get attachTooLarge =>
      'O arquivo excede o limite de 128MB (escolha um clipe mais curto ou comprima)';

  @override
  String get videoSourceTitle => 'Escolha a fonte do vídeo';

  @override
  String get videoSourceRecord => 'Gravar vídeo';

  @override
  String get videoSourceFromGallery => 'Da galeria';

  @override
  String get videoSourceFilter => 'Arquivos de vídeo';

  @override
  String mapOpenIn(Object a) {
    return 'Abrir «$a» nos mapas';
  }

  @override
  String get mapOpenFailed => 'Falha ao abrir mapas (app não instalado?)';

  @override
  String get mapAmap => 'Amap';

  @override
  String get mapBaidu => 'Baidu Maps';

  @override
  String get mapApple => 'Apple Maps';

  @override
  String get mapGoogle => 'Google Maps';

  @override
  String get notifyTapStopBell => 'Toque nesta notificação para parar o sino';

  @override
  String get rebootHintTitle => 'Sobre lembretes após reiniciar';

  @override
  String get rebootHintBody =>
      'Alguns sistemas (ex. Xiaomi/Redmi) impedem que apps iniciem sozinhas após reiniciar, então lembretes agendados podem parar de notificar ou tocar. Se acontecer, permita o autoinício deste app nas configurações para restaurá-los. Sem reiniciar, os lembretes funcionam normalmente. A escolha é sua.';

  @override
  String get clCopy => 'Copiar lista';

  @override
  String get clCopied => 'Copiado para Minhas listas — renomeie como quiser';

  @override
  String get clCopySuffix => ' (cópia)';

  @override
  String get clExpandAll => 'Expandir tudo';

  @override
  String get clCollapseAll => 'Recolher tudo';

  @override
  String get clResetPreset => 'Restaurar predefinida';

  @override
  String get clResetPresetConfirm =>
      'Só esta lista é restaurada: título e itens voltam ao padrão de fábrica; marcações e edições atuais serão descartadas.';

  @override
  String get overviewIncomeStructure => 'Estrutura de receitas';

  @override
  String get overviewExpenseLayers => 'Camadas de despesa';

  @override
  String get overviewFixedExpense => 'Despesas fixas';

  @override
  String get overviewVariableExpense => 'Despesas variáveis';

  @override
  String get overviewFixedTag => 'Fixa';

  @override
  String get overviewTrend => 'Tendências';

  @override
  String get overviewCashFlow => 'Fluxo de caixa';

  @override
  String get overviewNetWorth => 'Patrimônio líquido';

  @override
  String get accountsAssets => 'Ativos';

  @override
  String get accountsLiabilities => 'Passivos';

  @override
  String get kindCounterparty => 'Contraparte';

  @override
  String get ledgerSegOverview => 'Visão geral';

  @override
  String get ledgerSegDetail => 'Detalhe';

  @override
  String get ledgerSegAccounts => 'Contas';

  @override
  String get filterBooks => 'Livros';

  @override
  String get filterAccounts => 'Contas';

  @override
  String get filterPeriodWeek => 'Semana';

  @override
  String get filterPeriodMonth => 'Mês';

  @override
  String get filterPeriodQuarter => 'Trimestre';

  @override
  String get filterPeriodYear => 'Ano';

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
  String get bookClosed => 'Fechado';

  @override
  String get prefWeekStart => 'A semana começa em';

  @override
  String get prefWeekStartMon => 'Segunda';

  @override
  String get prefWeekStartSun => 'Domingo';

  @override
  String get admCancel => 'Cancelar';

  @override
  String get admCopy => 'Copiar';

  @override
  String get admOk => 'OK';

  @override
  String get admUserEmail => 'E-mail';

  @override
  String get formDiscardChangesHint =>
      'Este formulário tem alterações não salvas. Descartar?';

  @override
  String get formDiscardChangesConfirm => 'Descartar';

  @override
  String get categoryTier1 => 'Categoria';

  @override
  String get hierarchyCardTitle => 'Distribuição por necessidades';

  @override
  String get categoryTier2 => 'Subcategoria (opcional)';

  @override
  String get categoryTier2None => 'Somente nível principal';

  @override
  String get regConfiguring => 'Configurando a criptografia ponta a ponta…';

  @override
  String get accStatusTierExpiry => 'Válido até';

  @override
  String get entTierNoExpiry => 'Permanente';

  @override
  String get loginProgress => 'Entrando…';

  @override
  String syncProgressBanner(Object count) {
    return 'Sincronizando dados… ($count linhas baixadas)';
  }

  @override
  String get helpDataCollectionTitle => 'Coleta de informações pessoais';

  @override
  String get helpDataSharingTitle => 'Compartilhamento com terceiros';

  @override
  String get helpPermissionsTitle => 'Permissões do sistema';

  @override
  String get helpDisclaimerTitle => 'Aviso legal';

  @override
  String get helpDcCollectGroup => 'Informações que coletamos';

  @override
  String get helpDcNotCollectGroup => 'Informações que nunca coletamos';

  @override
  String get helpDcLogsGroup => 'Registros (rotativos de 30 dias)';

  @override
  String get helpDcRowEmail => 'Endereço de e-mail';

  @override
  String get helpDcRowEmailP =>
      'Registro, verificação de login, recuperação de conta e avisos do serviço';

  @override
  String get helpDcRowUsage =>
      'Uso (bytes de armazenamento / contagem de linhas)';

  @override
  String get helpDcRowUsageP => 'Gestão de cotas e exibição do uso';

  @override
  String get helpDcRowActive => 'Última atividade';

  @override
  String get helpDcRowActiveP =>
      'Operação do serviço, cálculo do período de espera do kit de emergência';

  @override
  String get helpDcRowDevice => 'Plataforma e nome do dispositivo';

  @override
  String get helpDcRowDeviceP =>
      'Gestão de dispositivos (exibido em \"Meus dispositivos\")';

  @override
  String get helpDcRowProfile => 'Apelido e avatar';

  @override
  String get helpDcRowProfileP =>
      'Reconhecimento entre membros do grupo familiar (armazenado com criptografia ponta a ponta)';

  @override
  String get helpDcRowOcr => 'Comentários sobre o reconhecimento';

  @override
  String get helpDcRowOcrP =>
      'Apenas quando você envia ativamente um e-mail de comentários — documentos anexados servem só para melhorar o reconhecimento';

  @override
  String get helpDcNoContent => 'O conteúdo dos seus dados';

  @override
  String get helpDcNoContentP =>
      'Criptografado ponta a ponta — o servidor não consegue ler';

  @override
  String get helpDcNoContacts =>
      'Contatos / localização / informações de fotos';

  @override
  String get helpDcNoContactsP => 'Nunca coletados ou enviados';

  @override
  String get helpDcNoTrackers =>
      'Identificadores de publicidade / IDs de dispositivo';

  @override
  String get helpDcNoTrackersP => 'Nunca coletados';

  @override
  String get helpDcNoBehavior =>
      'Rastreamento de comportamento / fluxos de cliques';

  @override
  String get helpDcNoBehaviorP => 'Nunca coletados; sem análises de terceiros';

  @override
  String get helpDcRowLog => 'Endereço IP e caminho da requisição';

  @override
  String get helpDcRowLogP =>
      'Somente para solução de problemas de segurança; excluído automaticamente após 30 dias';

  @override
  String get helpDcRequired => 'Necessário';

  @override
  String get helpDcOptional => 'Opcional';

  @override
  String get helpDcFooter =>
      'Esta lista é elaborada conforme o artigo 17 da Lei de Proteção de Informações Pessoais da RPC. Veja a Política de Privacidade para detalhes.';

  @override
  String get helpDsIntro =>
      'Exceto nos casos abaixo, não divulgamos suas informações pessoais a terceiros.';

  @override
  String get helpDsMail => 'Envio de e-mail (Aliyun)';

  @override
  String get helpDsMailP =>
      'Finalidade: enviar códigos de verificação, códigos de pareamento e avisos do kit de emergência. Compartilhado: endereço de e-mail do destinatário. Usamos a Aliyun DirectMail como canal de envio.';

  @override
  String get helpDsPay => 'Provedores de pagamento (Apple / Google / Paddle)';

  @override
  String get helpDsPayP =>
      'Finalidade: processar pagamentos de assinatura. Compartilhado: informações do pedido (nunca o conteúdo dos seus dados). O pagamento é processado diretamente pelo provedor; não armazenamos credenciais de pagamento.';

  @override
  String get helpDsNoSell => 'Não vendemos dados';

  @override
  String get helpDsNoSellP =>
      'Nunca vendemos ou negociamos suas informações pessoais.';

  @override
  String get helpDsNoAds => 'Sem publicidade';

  @override
  String get helpDsNoAdsP =>
      'Sem anúncios, sem SDKs de análise de terceiros, sem rastreamento de comportamento.';

  @override
  String get helpDsNoTrain => 'Sem treinamento de IA';

  @override
  String get helpDsNoTrainP =>
      'Seus dados são criptografados ponta a ponta; não podemos acessá-los, muito menos usá-los para treinar modelos.';

  @override
  String get helpPermCamera => 'Câmera (tirar foto)';

  @override
  String get helpPermCameraP =>
      'Somente quando você tira uma foto como anexo — nunca em segundo plano.';

  @override
  String get helpPermPhotos => 'Biblioteca de fotos (escolher foto)';

  @override
  String get helpPermPhotosP =>
      'Ao adicionar anexos — apenas as fotos que você escolher, nunca uma varredura completa.';

  @override
  String get helpPermNotif =>
      'Notificações (lembretes de agenda / medicamentos)';

  @override
  String get helpPermNotifP =>
      'Lembretes locais disparados no dispositivo — sem comunicação de rede.';

  @override
  String get helpPermNetwork => 'Rede (sincronização de dados)';

  @override
  String get helpPermNetworkP =>
      'Comunica-se com o servidor de sincronização em nuvem — para sincronização e backup criptografados ponta a ponta.';

  @override
  String get helpPermBiometric => 'Biometria (Face ID / digital)';

  @override
  String get helpPermBiometricP =>
      'Apenas aciona a biometria do sistema — o app nunca coleta ou armazena dados de digital ou rosto e recebe apenas um resultado de sucesso/falha; a credencial de desbloqueio fica no armazenamento seguro do sistema.';

  @override
  String get helpPermFooter =>
      'Estas são todas as permissões de sistema que o app solicita. Nunca pedimos: contatos, localização em segundo plano ou leitura da área de transferência em segundo plano.';

  @override
  String get helpDiscHealth => 'Registros de saúde';

  @override
  String get helpDiscHealthP =>
      'Os recursos de saúde apenas registram, lembram e arquivam consultas, medicamentos e exames. Não constituem conselho médico, diagnóstico ou tratamento. Consulte um médico para qualquer questão de saúde.';

  @override
  String get helpDiscSecurity => 'Segurança dos dados';

  @override
  String get helpDiscSecurityP =>
      'Seus dados são protegidos por criptografia ponta a ponta. Guarde bem a senha mestra e a frase de recuperação — se perdidas, os dados no servidor não poderão ser recuperados. Exporte cópias de segurança regularmente.';

  @override
  String get helpDiscAvail => 'Disponibilidade do serviço';

  @override
  String get helpDiscAvailP =>
      'Seus dados ficam por padrão no seu dispositivo; uma queda da nuvem não afeta o registro ou a consulta neste dispositivo. A responsabilidade por indisponibilidade é limitada às taxas pagas nos 12 meses anteriores.';

  @override
  String get helpDiscUser => 'Sua responsabilidade';

  @override
  String get helpDiscUserP =>
      'Você é responsável pela exatidão dos dados que insere. Não use este app para armazenar conteúdo ilegal.';

  @override
  String get helpDiscScope => 'Abrangência do aviso';

  @override
  String get helpDiscScopeP =>
      'Na máxima extensão permitida por lei, não respondemos por danos indiretos ou lucros cessantes. A perda de dados por esquecimento da senha é uma característica da criptografia ponta a ponta e não é indenizável.';

  @override
  String get helpDocBackupTitle => 'Backup e exportação';

  @override
  String get helpDocBackupBody =>
      'Todos os dados podem ser exportados a qualquer momento como JSON/CSV no seu dispositivo. Os dados na nuvem são criptografados ponta a ponta e o servidor não consegue lê-los; os arquivos exportados não são criptografados — guarde-os em local seguro.';

  @override
  String get helpDocSubTitle => 'Assinatura e cota';

  @override
  String get helpDocSubBody =>
      'Todos os dados ficam por padrão no seu dispositivo — o app funciona de imediato. A sincronização e o backup em nuvem vêm com a assinatura, com níveis de armazenamento. Veja seu nível e uso em Gerenciar → Assinatura.';

  @override
  String storageRowsCountN(Object n) {
    return '$n registros';
  }

  @override
  String get consentGateTitle => 'Bem-vindo ao Abscondix';

  @override
  String get consentGatePrivacy =>
      'Pontos principais da Política de Privacidade';

  @override
  String get consentGateP1 =>
      'Coletamos apenas seu e-mail (para registro) e metadados de uso — o conteúdo dos seus dados é criptografado no seu dispositivo, ilegível para o servidor';

  @override
  String get consentGateP2 =>
      'Sem anúncios, sem rastreamento, sem análises de terceiros, sem venda de dados';

  @override
  String get consentGateP3 =>
      'Este app inclui registros de saúde (dados pessoais sensíveis, consentimento separado requerido no primeiro uso)';

  @override
  String get consentGateWarn => 'Aviso Importante';

  @override
  String get consentGateWarnBody =>
      'Sua senha mestra e código de recuperação de 12 palavras existem apenas nos seus dispositivos — se perdidos, os dados na nuvem não podem ser recuperados (propriedade da criptografia ponta a ponta). Faça backup do seu código de recuperação.';

  @override
  String get consentGatePrivacyLink => 'Política de Privacidade completa';

  @override
  String get consentGateTermsLink => 'Termos do Serviço';

  @override
  String get consentGateAgree => 'Concordar e continuar';

  @override
  String get consentGateDisagree => 'Não concordar';

  @override
  String get consentGateDisagreeTitle => 'Consentimento necessário';

  @override
  String get consentGateDisagreeBody =>
      'O Abscondix requer que você compreenda e concorde com a Política de Privacidade e os Termos do Serviço antes de usar. Você pode consultá-los a qualquer momento na Central de Ajuda.';

  @override
  String get consentGateDisagreeRetry => 'Revisar novamente';

  @override
  String get consentGateExit => 'Sair';

  @override
  String get regConsentLabel =>
      'Li e concordo com os Termos do Serviço e a Política de Privacidade, e entendo que criptografia ponta a ponta significa: senha perdida = dados na nuvem irrecuperáveis';

  @override
  String get healthConsentBarHint =>
      'Dados de saúde são informações pessoais sensíveis, criptografados ponta a ponta apenas nos seus dispositivos e nuvem criptografada. Você pode excluir todos os registros de saúde a qualquer momento.';

  @override
  String get healthConsentBarExpand => 'Ver aviso completo';

  @override
  String get regConsentRequired =>
      'Marque a caixa de consentimento para continuar';

  @override
  String get fbEmailIntro =>
      'Tem um problema ou uma sugestão? Escreva para nós por e-mail. O e-mail não depende do nosso servidor e funciona mesmo durante instabilidades.';

  @override
  String get fbOpenMail => 'Abrir o aplicativo de e-mail';

  @override
  String get fbCopyAddress => 'Copiar o endereço de e-mail';

  @override
  String get fbCopied => 'Copiado — cole no seu aplicativo de e-mail';

  @override
  String get fbEmailNote =>
      'Seu e-mail não passa pelos nossos servidores. Anexe capturas de tela diretamente no seu aplicativo de e-mail, se precisar.';

  @override
  String get fbMailSubject => 'Feedback do Abscondix';

  @override
  String get diagLogTile => 'Exportar registro de diagnóstico';

  @override
  String get diagLogIntro =>
      'Os registros de diagnóstico contêm apenas informações técnicas (erros, rastreamentos de pilha, nomes de módulos e marcações de tempo) — nenhum dos seus dados. Mantidos localmente por 30 dias. Anexe o arquivo exportado a um e-mail de comentários para nos ajudar a diagnosticar problemas.';

  @override
  String get diagLogConfirm => 'Exportar';

  @override
  String get diagLogEmpty => 'Ainda não há registros para exportar';

  @override
  String diagLogDone(String where) {
    return 'Registro de diagnóstico exportado: $where';
  }

  @override
  String get diagLogWhereShared =>
      'painel de compartilhamento (o local que você escolheu ao salvar em Arquivos no iOS)';

  @override
  String get diagLogWhereDownload =>
      'download do navegador (pasta Downloads padrão)';

  @override
  String diagLogFailed(String error) {
    return 'Falha ao exportar: $error';
  }

  @override
  String fbMailBody(String version, String platform, String language) {
    return 'Descreva seu problema ou sugestão:\n\n\n—\nVersão do app: $version\nPlataforma: $platform\nIdioma: $language';
  }

  @override
  String entValidityLabel(String value) {
    return 'Validade: $value';
  }

  @override
  String get entValidityPermanent => 'Permanente';

  @override
  String entValidityUntil(String date) {
    return 'Até $date';
  }
}
