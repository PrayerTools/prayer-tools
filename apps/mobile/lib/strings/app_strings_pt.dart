// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_strings.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppStringsPt extends AppStrings {
  AppStringsPt([String locale = 'pt']) : super(locale);

  @override
  String get appName => 'Prayer.Tools';

  @override
  String get home => 'Início';

  @override
  String get pray => 'Orar';

  @override
  String get campaigns => 'Campanhas';

  @override
  String nCampaigns(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count campanhas',
      one: '1 campanha',
      zero: 'Nenhuma campanha',
    );
    return '$_temp0';
  }

  @override
  String get searchCampaigns => 'Buscar campanhas';

  @override
  String get prayerTimes => 'Horários de oração';

  @override
  String get yourPrayerTimes => 'Seus horários de oração';

  @override
  String get settings => 'Configurações';

  @override
  String get accountSection => 'Conta';

  @override
  String get signInIntro =>
      'Entre para ter suas campanhas e orações em todos os seus celulares e em prayer.tools.';

  @override
  String get signInWithGoogle => 'Fazer login com o Google';

  @override
  String get signInWithApple => 'Iniciar sessão com a Apple';

  @override
  String get signInWithEmail => 'Entrar com e-mail';

  @override
  String get signIn => 'Entrar';

  @override
  String get emailAddress => 'Endereço de e-mail';

  @override
  String get emailSendCode => 'Enviar um código';

  @override
  String emailCodeSent(String email) {
    return 'Enviamos um código de 6 dígitos para $email. Digite-o aqui.';
  }

  @override
  String get emailCodeLabel => 'Código de 6 dígitos';

  @override
  String get emailCodeWrong =>
      'Esse código está errado ou expirou. Confira-o ou peça um novo.';

  @override
  String get emailCodeTooMany =>
      'Muitas tentativas. Espere um pouco e tente de novo.';

  @override
  String emailCodeTooManyWait(String wait) {
    return 'Muitas tentativas. Tente de novo em $wait.';
  }

  @override
  String get emailResendCode => 'Enviar novo código';

  @override
  String emailResendCodeIn(String time) {
    return 'Enviar novo código ($time)';
  }

  @override
  String get emailUseAnother => 'Usar outro e-mail';

  @override
  String get signInNamedNote =>
      'As campanhas que você segue verão seu nome e seu e-mail.';

  @override
  String signedInAs(String email) {
    return 'Conectado como $email';
  }

  @override
  String get signInFailed => 'Não foi possível entrar. Tente novamente.';

  @override
  String get signInOffline =>
      'Não foi possível entrar. Verifique sua conexão e tente novamente.';

  @override
  String get signInConfirmOnWeb =>
      'Esta conta precisa ser confirmada primeiro no site. Entre lá com o mesmo login do Google ou da Apple e depois tente novamente aqui.';

  @override
  String get combinedTimesIntro =>
      'No site você tinha outro horário de oração para uma campanha que você ora dia a dia. Nela cada pessoa tem um só horário, então mantivemos aquele em que você estava mais adiantado.';

  @override
  String combinedTimeLine(String campaign, String time) {
    return '$campaign: agora você ora às $time';
  }

  @override
  String get combinedTimesChange => 'Mudar horário';

  @override
  String get openWebsite => 'Abrir o site';

  @override
  String get language => 'Idioma';

  @override
  String get retry => 'Tentar novamente';

  @override
  String get couldNotLoadCampaignsMessage =>
      'Não foi possível carregar as campanhas.';

  @override
  String get selectCampaign => 'Escolha uma campanha';

  @override
  String get deselect => 'Desmarcar';

  @override
  String get campaign => 'Campanha';

  @override
  String get couldNotLoadCampaignDetailsMessage =>
      'Não foi possível carregar os detalhes da campanha.';

  @override
  String get share => 'Compartilhar';

  @override
  String get search => 'Buscar';

  @override
  String get appearance => 'Aparência';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get campaignsTab => 'Campanhas';

  @override
  String get pauseAndPray => 'Pare e ore';

  @override
  String get select => 'Selecionar';

  @override
  String get selected => 'Selecionado';

  @override
  String get yes => 'Sim';

  @override
  String get no => 'Não';

  @override
  String get partial => 'Parcial';

  @override
  String get status => 'Status';

  @override
  String get amen => 'Amém';

  @override
  String get timerStart => 'Iniciar o cronômetro de oração';

  @override
  String get timerPause => 'Pausar o cronômetro de oração';

  @override
  String get timerRestart => 'Reiniciar o cronômetro de oração';

  @override
  String get timerLength => 'Escolha quanto tempo orar';

  @override
  String get timerDone => 'Pronto';

  @override
  String timerMin(int n) {
    return '$n min';
  }

  @override
  String get timerSound => 'Som quando o tempo acabar';

  @override
  String get timerNotificationBody => 'O seu tempo de oração terminou.';

  @override
  String get groupQuestion => 'Orando em grupo?';

  @override
  String get groupTellUs => 'Conte quantas pessoas são';

  @override
  String get groupCount => 'Quantas pessoas oraram juntas (incluindo você)?';

  @override
  String get groupSubmit => 'Enviar';

  @override
  String get groupThanks => 'Obrigado! As orações do seu grupo foram contadas.';

  @override
  String groupCountRange(int min, int max) {
    final intl.NumberFormat minNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String minString = minNumberFormat.format(min);
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'Digite um número de $minString a $maxString.';
  }

  @override
  String get noCampaignSelected => 'Escolha uma campanha para começar a orar.';

  @override
  String get couldNotLoadPrayerContent => 'Não foi possível carregar a oração.';

  @override
  String get noPrayerContentAvailable => 'Não há oração para este dia.';

  @override
  String get prayerThankYouTitle => 'Obrigado por orar';

  @override
  String get prayedToday => 'Orou hoje';

  @override
  String get pictureCreditLabel => 'Crédito da imagem';

  @override
  String get clearSearchLabel => 'Limpar busca';

  @override
  String get forwardLabel => 'Avançar';

  @override
  String get prayerRecordedAnnouncement => 'Oração registrada';

  @override
  String prayingWithYou(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pessoas orando agora',
      one: '1 pessoa orando agora',
    );
    return '$_temp0';
  }

  @override
  String get newPrayerTime => 'Novo horário de oração';

  @override
  String get editPrayerTime => 'Editar horário de oração';

  @override
  String signUpToPray(String name) {
    return 'Quando você vai orar por $name?';
  }

  @override
  String prayerTimeNumber(int n) {
    return 'Horário de oração $n';
  }

  @override
  String get addAnotherTime => 'Adicionar outro horário';

  @override
  String get removeThisTime => 'Remover este horário';

  @override
  String get timezone => 'Fuso horário';

  @override
  String get save => 'Salvar';

  @override
  String get time => 'Horário';

  @override
  String get daysOfWeek => 'Dias da semana';

  @override
  String get everyDay => 'Todos os dias';

  @override
  String get noDaysSelected => 'Nenhum dia selecionado';

  @override
  String get changeNotSaved =>
      'Uma alteração não pôde ser salva no Prayer.Tools, então foi desfeita.';

  @override
  String get prayerTimeNotSavedEnded =>
      'Esta campanha já terminou, então o horário de oração não foi salvo.';

  @override
  String get prayerTimeNotSavedLimit =>
      'Uma campanha pode ter até 24 horários de oração, então este não foi salvo.';

  @override
  String get prayerTimeLimitReached =>
      'Esta campanha já tem 24 horários de oração, o máximo possível.';

  @override
  String get prayerTimeSaved => 'Horário de oração salvo.';

  @override
  String monthlyOnDay(int day) {
    String _temp0 = intl.Intl.pluralLogic(
      day,
      locale: localeName,
      other: 'Dia $day de cada mês',
      one: 'Dia 1 de cada mês',
    );
    return '$_temp0';
  }

  @override
  String monthlyOnWeekday(String weekday) {
    return 'Primeira semana do mês: $weekday';
  }

  @override
  String get onChosenDates => 'Em datas escolhidas';

  @override
  String get dayOfMonth => 'Dia do mês';

  @override
  String get prayerLength => 'Por quanto tempo';

  @override
  String minutesLabel(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutos',
      one: '1 minuto',
    );
    return '$_temp0';
  }

  @override
  String get reminderNotificationTitle => 'Hora de orar';

  @override
  String get reminderNotificationBody =>
      'Abra o Prayer.Tools para começar a oração de hoje.';

  @override
  String get notifications => 'Notificações';

  @override
  String get notificationsDisabledStatus =>
      'As notificações estão desativadas, então seus lembretes de oração não vão aparecer.';

  @override
  String get notificationsHowToEnable =>
      'Toque abaixo para abrir as configurações e permita as notificações do Prayer.Tools.';

  @override
  String get exactAlarmsDisabledStatus =>
      'O Prayer.Tools não tem permissão para usar alarmes exatos, então seus lembretes de oração podem chegar alguns minutos atrasados.';

  @override
  String get allowExactAlarms => 'Permitir alarmes exatos';

  @override
  String get exactAlarmsPromptBody =>
      'Para que seus lembretes de oração cheguem na hora certa, permita que o Prayer.Tools use alarmes exatos.';

  @override
  String get allow => 'Permitir';

  @override
  String get notNow => 'Agora não';

  @override
  String get enableNotifications => 'Ativar notificações';

  @override
  String get openSettings => 'Abrir configurações';

  @override
  String get wizardWelcomeTitle => 'Boas-vindas ao Prayer.Tools';

  @override
  String get wizardWelcomeBody =>
      'O Prayer.Tools ajuda você a participar de campanhas de oração por lugares e povos. Vamos ajudar você a escolher uma campanha e um horário para orar.';

  @override
  String get wizardGetStarted => 'Começar';

  @override
  String get wizardChooseCampaignTitle => 'Escolha uma campanha';

  @override
  String wizardConfirmCampaignTitle(String name) {
    return 'Orar por $name?';
  }

  @override
  String get wizardConfirmCampaignBody =>
      'Vamos mostrar as orações desta campanha. Depois, escolha quando você vai orar. Você pode mudar isso mais tarde.';

  @override
  String get wizardPrayerTimeTitle => 'Escolha um horário para orar';

  @override
  String wizardPrayerTimeBody(String name) {
    return 'Quando você vai orar por $name? Podemos lembrar você neste celular.';
  }

  @override
  String get back => 'Voltar';

  @override
  String get continueLabel => 'Continuar';

  @override
  String get skip => 'Pular';

  @override
  String get enableNotificationsPromptBody =>
      'Ative as notificações para receber essas novidades também no seu celular.';

  @override
  String get enableNotificationsButton => 'Ativar notificações';

  @override
  String get signUp => 'Inscrever-me';

  @override
  String shareMessage(String name) {
    return 'Ore comigo por $name. Baixe o aplicativo Prayer.Tools:';
  }

  @override
  String get shareLink => 'Compartilhar link';

  @override
  String scanToPray(String name) {
    return 'Escaneie para baixar o aplicativo e orar por $name';
  }

  @override
  String appVersion(String version) {
    return 'Versão $version';
  }

  @override
  String get previousDay => 'Dia anterior';

  @override
  String get nextDay => 'Próximo dia';

  @override
  String get pressBackAgainToExit => 'Toque em voltar de novo para sair';

  @override
  String get cancel => 'Cancelar';

  @override
  String get chooseCampaign => 'Escolha uma campanha';

  @override
  String get addAnotherCampaign => 'Adicionar outra campanha';

  @override
  String get moreActions => 'Mais ações';

  @override
  String campaignEndedTitle(String name) {
    return '$name chegou ao fim';
  }

  @override
  String get campaignEndedThanks =>
      'Obrigado por orar. Cada oração que você fez por esta campanha foi ouvida.';

  @override
  String prayersCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orações',
      one: '1 oração',
    );
    return '$_temp0';
  }

  @override
  String get seeHowItWent => 'Ver como foi';

  @override
  String get clearFromHome => 'Tirar do Início';

  @override
  String get pastCampaigns => 'Campanhas anteriores';

  @override
  String get noPastCampaigns =>
      'As campanhas pelas quais você orou aparecem aqui quando terminam ou quando você sai delas.';

  @override
  String get showAsGrid => 'Ver em grade';

  @override
  String get showAsCarousel => 'Ver em carrossel';

  @override
  String removeCampaignTitle(String name) {
    return 'Parar de orar por $name?';
  }

  @override
  String get removeCampaignBody =>
      'Ela será removida da sua tela inicial. Você pode adicioná-la de novo a qualquer momento.';

  @override
  String lastPrayerTimeIntro(String name) {
    return 'Este é seu último horário de oração por $name.';
  }

  @override
  String removeCampaignPrayerTimes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Os $count horários de oração dela serão excluídos.',
      one: 'O horário de oração dela será excluído.',
    );
    return '$_temp0';
  }

  @override
  String get stopPraying => 'Parar de orar';

  @override
  String get noPrayerTimesYet => 'Nenhum horário de oração ainda';

  @override
  String get reminderCampaign => 'Campanha';

  @override
  String get sortEarliestFirst => 'Mais cedo primeiro';

  @override
  String get sortByCampaign => 'Por campanha';

  @override
  String get noCampaignsForPrayerTime =>
      'Escolha uma campanha para se inscrever em um horário de oração.';

  @override
  String reminderNotificationBodyForGroup(String name) {
    return 'Abra o Prayer.Tools para orar por $name.';
  }

  @override
  String prayForNextGroup(String name) {
    return 'Orar por $name';
  }

  @override
  String get map => 'Mapa';

  @override
  String get filters => 'Filtros';

  @override
  String get allLanguages => 'Todos os idiomas';

  @override
  String get allStatuses => 'Todos os status';

  @override
  String nSelected(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selecionados',
      one: '1 selecionado',
      zero: 'Nenhum selecionado',
    );
    return '$_temp0';
  }

  @override
  String get clear => 'Limpar';

  @override
  String get done => 'Concluir';

  @override
  String get clearFilters => 'Limpar filtros';

  @override
  String get chooseDay => 'Escolha um dia';

  @override
  String dayNumber(int day) {
    return 'Dia $day';
  }

  @override
  String dayOfTotal(int day, int total) {
    return 'Dia $day de $total';
  }

  @override
  String dayLocked(int day) {
    return 'Dia $day, ainda não liberado';
  }

  @override
  String dayPrayed(int day) {
    return 'Dia $day, orado';
  }

  @override
  String get startsTomorrow => 'Começa amanhã';

  @override
  String startsInDays(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Começa em $days dias',
    );
    return '$_temp0';
  }

  @override
  String get campaignNotStartedTitle => 'Esta campanha ainda não começou';

  @override
  String campaignNotStartedTomorrow(String date) {
    return 'Ela começa em $date, amanhã. A primeira oração estará aqui nesse dia.';
  }

  @override
  String campaignNotStartedBody(String date, num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'daqui a $days dias',
    );
    return 'Ela começa em $date, $_temp0. A primeira oração estará aqui nesse dia.';
  }

  @override
  String get campaignNotStartedBodyUndated =>
      'A primeira oração estará aqui no dia em que ela começar.';

  @override
  String get seeCampaignDetails => 'Ver a campanha';

  @override
  String campaignEndedNote(String date) {
    return 'Esta campanha terminou em $date. Você ainda pode ler as orações.';
  }

  @override
  String get campaignEndedNoteUndated =>
      'Esta campanha chegou ao fim. Você ainda pode ler as orações.';

  @override
  String get campaignFinishedNote =>
      'Você orou todos os dias desta campanha. Pode ler as orações de novo aqui.';

  @override
  String get details => 'Detalhes';

  @override
  String get landingTab => 'Campanha';

  @override
  String get aboutTab => 'Sobre';

  @override
  String get campaignType => 'Tipo';

  @override
  String get allTypes => 'Todos os tipos';

  @override
  String get templateRamadan => 'Ramadã';

  @override
  String get templateCrisis => 'Crise';

  @override
  String get templateOngoing => 'Permanente';

  @override
  String get templateOther => 'Outro';

  @override
  String get stateUpcoming => 'Em breve';

  @override
  String get stateActive => 'Acontecendo agora';

  @override
  String get stateEnded => 'Encerrada';

  @override
  String get campaignFinished => 'Concluída';

  @override
  String get campaignUnavailable => 'Não está mais disponível';

  @override
  String get removeCampaign => 'Remover';

  @override
  String get prayerLanguage => 'Idioma';

  @override
  String get prayerLanguageHint =>
      'O idioma em que o aplicativo e as orações aparecem. Uma campanha em que você definir um idioma próprio mantém esse idioma.';

  @override
  String get sameAsApp => 'Igual ao aplicativo';

  @override
  String get sortBy => 'Ordenar por';

  @override
  String get sortStartingSoonest => 'Começam primeiro';

  @override
  String get sortFurthestFromGoal => 'Mais longe da meta';

  @override
  String get sortAlphabetical => 'A–Z';

  @override
  String startsOn(String date) {
    return 'Começa em $date';
  }

  @override
  String endedOn(String date) {
    return 'Terminou em $date';
  }

  @override
  String liveUntil(String date) {
    return 'Acontecendo agora · até $date';
  }

  @override
  String get liveNow => 'Acontecendo agora';

  @override
  String get startAnyDay => 'Comece quando quiser';

  @override
  String progressPeople(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n pessoas comprometidas a orar',
      one: '$n pessoa comprometida a orar',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleUpcoming(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n pessoas inscritas',
      one: '$n pessoa inscrita',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleEnded(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n pessoas oraram',
      one: '$n pessoa orou',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleTarget(String n, String target) {
    return '$n de $target pessoas comprometidas a orar';
  }

  @override
  String progressPeopleTargetUpcoming(String n, String target) {
    return '$n de $target pessoas inscritas';
  }

  @override
  String progressPeopleTargetEnded(String n, String target) {
    return '$n de $target pessoas oraram';
  }

  @override
  String progressPrayerTime(String minutes, String target) {
    return '$minutes de $target de oração por dia';
  }

  @override
  String progressCoverage(String percent) {
    return '$percent% do tempo coberto em oração';
  }

  @override
  String weekNumber(String n) {
    return 'Semana $n';
  }

  @override
  String weekOfTotal(String n, String total) {
    return 'Semana $n de $total';
  }

  @override
  String monthNumber(String n) {
    return 'Mês $n';
  }

  @override
  String monthOfTotal(String n, String total) {
    return 'Mês $n de $total';
  }

  @override
  String daysLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $n dias',
      one: 'Falta $n dia',
    );
    return '$_temp0';
  }

  @override
  String weeksLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $n semanas',
      one: 'Falta $n semana',
    );
    return '$_temp0';
  }

  @override
  String monthsLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $n meses',
      one: 'Falta $n mês',
    );
    return '$_temp0';
  }

  @override
  String get lastDay => 'Último dia';

  @override
  String get lastWeek => 'Última semana';

  @override
  String get lastMonth => 'Último mês';

  @override
  String sinceDate(String date) {
    return 'Desde $date';
  }

  @override
  String peoplePrayingNow(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n pessoas orando agora',
      one: '$n pessoa orando agora',
    );
    return '$_temp0';
  }

  @override
  String get landingGoalTitle => 'Nosso progresso';

  @override
  String get landingWhyTitle => 'Por que oramos';

  @override
  String get landingAboutTitle => 'Sobre esta campanha';

  @override
  String get landingAboutTitleRamadan => 'Sobre o Ramadã';

  @override
  String get landingStoriesTitle => 'Testemunhos';

  @override
  String get landingHowTitle => 'Como funciona';

  @override
  String get landingSignupTitle => 'Inscreva-se para orar';

  @override
  String get landingSignupIntro =>
      'Escolha um horário para orar e receba lembretes.';

  @override
  String get landingTodayTitle => 'A oração de hoje';

  @override
  String get continuePraying => 'Continue lendo e ore';

  @override
  String get landingShareTitle => 'Convide outras pessoas para orar';

  @override
  String get landingShareBody =>
      'A oração cresce quando amigos oram juntos. Compartilhe esta campanha com alguém que oraria com você.';

  @override
  String get landingContactTitle => 'Fale conosco';

  @override
  String get landingContactBody =>
      'Tem dúvidas sobre esta campanha ou encontrou um erro no guia de oração? Envie uma mensagem para nós.';

  @override
  String get landingSideNow => 'Também acontecendo agora';

  @override
  String get landingSideSoon => 'Em breve';

  @override
  String get storyAnonymous => 'Anônimo';

  @override
  String signedUpSince(num count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pessoas se inscreveram desde $date',
      one: '1 pessoa se inscreveu desde $date',
    );
    return '$_temp0';
  }

  @override
  String get aboutTogetherTitle => 'Por que oramos juntos';

  @override
  String get aboutPrayerToolsTitle => 'Por que o Prayer.Tools';

  @override
  String get aboutPrayerToolsBody =>
      'O Prayer.Tools existe para fazer discípulos por meio da oração. A oração transforma as pessoas e os lugares pelos quais oramos, e nos transforma enquanto oramos. Criamos as campanhas de oração para que qualquer pessoa que carregue no coração um povo, um lugar ou um acontecimento possa reunir outros para orar, e ajudá-los a orar de forma bíblica e estratégica.\n\nO Prayer.Tools é gratuito para todas as campanhas. Ele funciona com uma economia do céu: pessoas doam seu tempo, suas habilidades e seu dinheiro para que outros possam usar estas ferramentas de graça, assim como de graça recebemos (Mateus 10:8). Se estas ferramentas ajudam você a orar, você pode fazer parte disso contribuindo.';

  @override
  String get betweenThanks => 'Obrigado por orar';

  @override
  String get betweenEnded => 'Esta campanha chegou ao fim.';

  @override
  String get betweenCtaDefault => 'Continuar';

  @override
  String betweenKeepPraying(String campaign) {
    return 'Continue orando com $campaign';
  }

  @override
  String betweenStillPraying(String campaign) {
    return 'Você continua orando com $campaign.';
  }

  @override
  String get betweenGuide => 'Ler o guia de oração';

  @override
  String get betweenResults => 'Resultados finais';

  @override
  String betweenAgainTitle(String campaign) {
    return '$campaign está acontecendo de novo';
  }

  @override
  String get betweenNotifyTitle =>
      'Avise-me quando esta campanha acontecer de novo';

  @override
  String get betweenNotifyButton => 'Avise-me';

  @override
  String get notifyAsked =>
      'Enviaremos uma notificação para este telefone quando ela acontecer de novo.';

  @override
  String get notifyAskedEmail =>
      'Enviaremos uma notificação e um e-mail quando ela acontecer de novo.';

  @override
  String get notifyAddEmail => 'Avisar também por e-mail';

  @override
  String notifyEmailNote(String email, String site) {
    return 'Também escreveremos para $email, e $site poderá enviar suas novidades.';
  }

  @override
  String notifyEmailIntro(String site) {
    return 'Escreveremos quando esta campanha acontecer de novo, e $site poderá enviar suas novidades. Seu e-mail também faz seu login, para guardar suas campanhas e orações.';
  }

  @override
  String get notifyOffline =>
      'Não foi possível enviar seu pedido. Verifique sua conexão e tente de novo.';

  @override
  String get notifyFailed =>
      'Não foi possível enviar seu pedido. Tente de novo mais tarde.';

  @override
  String get openCampaign => 'Saiba mais';

  @override
  String get feedback => 'Comentários';

  @override
  String get sendFeedback => 'Enviar comentários';

  @override
  String get feedbackIntro =>
      'Encontrou um problema ou tem uma ideia? Conte para a equipe do Prayer.Tools.';

  @override
  String get feedbackProblem => 'Problema';

  @override
  String get feedbackIdea => 'Ideia';

  @override
  String get feedbackProblemLabel => 'O que deu errado?';

  @override
  String get feedbackIdeaLabel => 'Qual é a sua ideia?';

  @override
  String get feedbackYourName => 'Seu nome';

  @override
  String get feedbackYourEmail => 'Seu e-mail (opcional)';

  @override
  String get feedbackEmailHint => 'Para podermos responder a você';

  @override
  String get feedbackSend => 'Enviar';

  @override
  String get feedbackScreenshot => 'Captura desta tela';

  @override
  String get feedbackIncludeScreenshot => 'Incluir uma captura de tela';

  @override
  String get feedbackScreenshotHint => 'Da tela em que você estava';

  @override
  String get feedbackDetailsIncluded =>
      'A versão do aplicativo, o modelo do aparelho e a tela em que você estava são enviados junto, para nos ajudar a verificar.';

  @override
  String get feedbackSent => 'Obrigado! Seus comentários foram enviados.';

  @override
  String get feedbackOffline =>
      'Não foi possível enviar seus comentários. Verifique sua conexão e tente novamente.';

  @override
  String get feedbackTooMany =>
      'Você enviou vários em pouco tempo. Tente novamente daqui a um minuto.';

  @override
  String get feedbackInvalidEmail => 'Verifique seu endereço de e-mail.';

  @override
  String get feedbackFailed =>
      'Não foi possível enviar seus comentários. Tente novamente mais tarde.';

  @override
  String prayedMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String prayedHours(int hours) {
    return '$hours h';
  }

  @override
  String prayedHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get landingHowStep1 => 'Inscreva-se para orar';

  @override
  String get landingHowStep2 => 'Receba lembretes';

  @override
  String get landingHowStep3 => 'Dedique tempo à oração';

  @override
  String get landingHowStep4 => 'Encontre Deus ao orar';

  @override
  String get reportCampaign => 'Denunciar esta campanha';

  @override
  String reportIntro(String name) {
    return 'Conte para a equipe do Prayer.Tools o que há de errado com $name. Ela vai analisar.';
  }

  @override
  String get reportReason => 'Por que você está denunciando?';

  @override
  String get reportNotPrayer => 'Não é uma campanha de oração real';

  @override
  String get reportHarmful => 'Conteúdo ofensivo ou prejudicial';

  @override
  String get reportSpam => 'Spam ou golpe';

  @override
  String get reportOther => 'Outra coisa';

  @override
  String get reportNote => 'Algo mais que devemos saber? (opcional)';

  @override
  String get reportNoteRequired => 'Qual é o problema?';

  @override
  String get reportSend => 'Enviar denúncia';

  @override
  String get reportSent => 'Obrigado. Sua denúncia foi enviada.';

  @override
  String get reportOffline =>
      'Não foi possível enviar sua denúncia. Verifique sua conexão e tente novamente.';

  @override
  String get reportFailed =>
      'Não foi possível enviar sua denúncia. Tente novamente mais tarde.';

  @override
  String get giveToPrayerTools => 'Doar para o Prayer.Tools';

  @override
  String get privacyPolicy => 'Política de privacidade';

  @override
  String get couldNotOpenLink =>
      'Não foi possível abrir a página. Verifique sua conexão e tente novamente.';

  @override
  String get signOut => 'Sair';

  @override
  String signOutConfirm(String email) {
    return 'Sair de $email?\n\nSuas campanhas, horários de oração e orações continuam na sua conta. Este celular recomeça do início, e os lembretes dele param até você entrar de novo.';
  }

  @override
  String get signOutOffline =>
      'Não foi possível sair. Verifique sua conexão e tente novamente, para que nada que esteja aguardando envio se perca.';

  @override
  String get signOutFailed =>
      'Não foi possível sair. Tente novamente mais tarde.';

  @override
  String get downloadMyData => 'Baixar meus dados';

  @override
  String get downloadMyDataFailed =>
      'Não foi possível descarregar os seus dados. Verifique a ligação e tente novamente.';

  @override
  String get deleteMyAccount => 'Eliminar a minha conta';

  @override
  String get deleteAccountConfirmTitle => 'Eliminar a sua conta?';

  @override
  String get deleteAccountConfirmBody =>
      'Isto remove o seu nome, o seu e-mail e os seus lembretes de todas as campanhas. As orações que fez continuam a contar nos totais de cada campanha, mas deixam de estar associadas a si. Não pode ser anulado.';

  @override
  String deleteAccountKeepsChampion(String sites) {
    return 'A sua conta mantém-se porque é responsável de $sites.';
  }

  @override
  String get deleteAccountKeepsAdmin =>
      'A sua conta mantém-se porque também a usa para iniciar sessão na aplicação de administração do Prayer.Tools.';

  @override
  String get deleteAccountFailed =>
      'Não foi possível eliminar a sua conta. Verifique a ligação e tente novamente.';

  @override
  String get accountDeleted => 'Seus dados foram excluídos.';

  @override
  String get accountDeletedKeptOperator =>
      'Seus dados foram excluídos. Sua conta continua porque você é operador do Prayer.Tools.';

  @override
  String get accountDeletedKeptTeam =>
      'Seus dados foram excluídos. Sua conta continua porque você está na equipe de uma campanha. Você pode excluí-la na página da sua conta no aplicativo de administração.';

  @override
  String get accountDeletedKeptAdminSignIn =>
      'Seus dados foram excluídos. Sua conta continua porque você entra no aplicativo de administração com ela usando uma senha ou a Apple. Você pode excluí-la na página da sua conta no aplicativo de administração.';

  @override
  String get accountDeletedKeptRecords =>
      'Seus dados foram excluídos. Sua conta continua porque registros que você criou na equipe de uma campanha ainda fazem referência a ela.';

  @override
  String timeThereAndHere(String time, String place, String localTime) {
    return '$time em $place · $localTime aqui';
  }

  @override
  String get prayerTimesEnded => 'Seus horários de oração terminaram';

  @override
  String get signUpForMore => 'Inscreva-se em mais horários de oração';

  @override
  String get leaveThisCampaign => 'Sair desta campanha';

  @override
  String renewTitle(String name) {
    return 'Continuar orando por $name?';
  }

  @override
  String get renewBody =>
      'Seus horários de oração terminaram. Inscreva-se em mais para continuar orando, ou saia da campanha. O que você orou fica nas suas campanhas anteriores.';

  @override
  String get renewNotificationBody =>
      'Seus horários de oração terminaram. Inscreva-se em mais, ou saia da campanha.';

  @override
  String leftCampaign(String name) {
    return 'Você saiu de $name.';
  }

  @override
  String get switchCampaign => 'Escolha uma campanha pela qual orar';

  @override
  String sharePromptBody(String name) {
    return 'Obrigado por orar por $name. Quem mais poderia orar com você? Convide essas pessoas para participar.';
  }

  @override
  String get statsTitle => 'A oração até agora';

  @override
  String get statsPeople => 'Pessoas comprometidas a orar';

  @override
  String get statsSignedUpTotal => 'Inscritos desde o início';

  @override
  String get statsCommitments => 'Horários de oração';

  @override
  String get statsPrayers => 'Orações';

  @override
  String get statsMinutes => 'Tempo em oração';

  @override
  String get statsTimeCommitted => 'Tempo comprometido';

  @override
  String get statsGroupPrayers => 'Orações em grupo';

  @override
  String get statsPrayingNow => 'Orando agora';

  @override
  String get storyTitle => 'Compartilhe uma história ou sua opinião';

  @override
  String storyIntro(String site) {
    return 'Deus respondeu a uma oração ou está acontecendo algo que você quer compartilhar? Conte para a equipe de $site.';
  }

  @override
  String get storyLabel => 'Seu testemunho';

  @override
  String get storyPermissions => 'Como seu testemunho pode ser usado?';

  @override
  String get storyMayPublish => 'Esta campanha pode publicar este testemunho';

  @override
  String get storyMayPlatform =>
      'O Prayer.Tools pode usar este testemunho em suas comunicações';

  @override
  String get storyNameChoice => 'Se for compartilhado';

  @override
  String get storyKeepAnonymous => 'Manter-me anônimo';

  @override
  String get storyUseName => 'Usar meu nome';

  @override
  String get storySend => 'Enviar testemunho';

  @override
  String get storyDone => 'Obrigado por compartilhar seu testemunho!';

  @override
  String contactIntro(String site) {
    return 'Escreva para a equipe de $site. Ela responderá por e-mail.';
  }

  @override
  String get contactMessage => 'Mensagem';

  @override
  String get contactSend => 'Enviar mensagem';

  @override
  String get contactDone =>
      'Obrigado! Sua mensagem foi enviada. A equipe responderá por e-mail.';

  @override
  String get signupContactInfo => 'Dados de contato';

  @override
  String get signupFirstName => 'Nome';

  @override
  String get signupWithApple => 'Inscrever-se com a Apple';

  @override
  String get signupWithGoogle => 'Inscrever-se com o Google';

  @override
  String get signupConsentTitle => 'Vamos manter contato (opcional)';

  @override
  String consentSiteUpdates(String site) {
    return 'Quero receber novidades de $site';
  }

  @override
  String get consentPlatformNews =>
      'Receber notícias do Prayer.Tools e, ocasionalmente, comunicações do GospelAmbition.org';

  @override
  String get requiredQuestions => 'Responda às perguntas obrigatórias.';

  @override
  String get questionRequired => 'Obrigatório';

  @override
  String get chooseOption => 'Escolha…';

  @override
  String get optionalHint => 'Opcional';

  @override
  String get commitmentTitle => 'Compromisso de oração';

  @override
  String get whenWillYouPray => 'Quando você vai orar?';

  @override
  String get howLongWillYouPray => 'Por quanto tempo você vai orar?';

  @override
  String get howOften => 'Com que frequência?';

  @override
  String get dailyOption => 'Diariamente';

  @override
  String get datesOption => 'Escolher datas e horários';

  @override
  String stepOf(String step, String total) {
    return 'Etapa $step de $total';
  }

  @override
  String get pickSlots => 'Escolher datas específicas no calendário de oração';

  @override
  String get pickTime => 'Horário';

  @override
  String get pickDate => 'Data';

  @override
  String get timeOfDay => 'Período do dia';

  @override
  String get overnight => 'Madrugada';

  @override
  String get morning => 'Manhã';

  @override
  String get afternoon => 'Tarde';

  @override
  String get evening => 'Noite';

  @override
  String get slotOpen => 'Precisa de alguém';

  @override
  String get slotCovered => 'Coberto';

  @override
  String get slotSelected => 'Sua escolha';

  @override
  String get slotCountKey => 'Pessoas inscritas';

  @override
  String get noUpcomingTimes =>
      'Não há horários de oração futuros disponíveis.';

  @override
  String get pickedTimes => 'Horários que você escolheu no calendário';

  @override
  String get prayerSchedule => 'Seu horário de oração';

  @override
  String timesShownIn(String tz) {
    return 'Horários em $tz';
  }

  @override
  String peopleInSlot(String n) {
    return '$n pessoas orando';
  }

  @override
  String get todayLabel => 'hoje';

  @override
  String get statsTab => 'Estatísticas';

  @override
  String get seeTheStats => 'Ver as estatísticas';

  @override
  String get shareYourStory => 'Compartilhe sua história';

  @override
  String reportSignedInEmail(String email) {
    return 'Se precisarmos responder, escreveremos para $email.';
  }

  @override
  String get reportConfidential =>
      'Somente a equipe do Prayer.Tools vê sua denúncia e seu e-mail. Os organizadores da campanha não os veem. Se usarmos as denúncias para outra finalidade, removeremos seus dados antes.';

  @override
  String get signUpWithEmail => 'Inscrever-se com e-mail';

  @override
  String get signupStepBody =>
      'Inscreva-se para manter suas campanhas em todos os seus celulares e receber notícias da equipe. Você também pode pular esta etapa.';

  @override
  String get campaignUnsubscribed => 'Inscrição cancelada';

  @override
  String get rejoinCampaign => 'Começar de novo';

  @override
  String get prayerTimePaused => 'Pausado';

  @override
  String get pausePrayerTime => 'Pausar este horário de oração';

  @override
  String get resumePrayerTime => 'Retomar este horário de oração';

  @override
  String get stopPrayerTime => 'Encerrar este horário de oração';

  @override
  String get prayerTimePausedNote =>
      'Pausado: sem lembretes neste celular nem por e-mail até você retomá-lo.';

  @override
  String get phoneRemindersOn => 'Lembretes neste celular: ativados';

  @override
  String get phoneRemindersOff => 'Lembretes neste celular: desativados';

  @override
  String get emailRemindersOn => 'Lembretes por e-mail: ativados';

  @override
  String get emailRemindersOff => 'Lembretes por e-mail: desativados';

  @override
  String get changeNotifications => 'Alterar notificações';

  @override
  String get appNotificationsOff =>
      'As notificações estão desativadas neste app, então seus lembretes de oração não vão aparecer.';

  @override
  String get turnOn => 'Ativar';

  @override
  String get notificationsOnThisPhone => 'Notificações neste celular';

  @override
  String get prayerRemindersOnThisPhone => 'Lembretes de oração e mensagens';

  @override
  String get prayerRemindersOnThisPhoneHelp =>
      'Lembretes nos seus horários de oração e mensagens das campanhas que você segue. Para parar os lembretes de um horário, pause-o.';

  @override
  String get campaignEmailsHeading =>
      'Quais campanhas enviam e-mails para você';

  @override
  String get campaignEmailsAll => 'Todas as campanhas';

  @override
  String get campaignEmailsNone =>
      'Quando você seguir uma campanha, poderá escolher aqui se ela envia e-mails para você.';

  @override
  String get campaignEmailsAddEmail =>
      'Entre com seu endereço de e-mail para receber lembretes de oração também por e-mail.';

  @override
  String get addToCalendar => 'Adicionar ao calendário';

  @override
  String get calendarUnavailable => 'Não foi possível abrir seu calendário.';

  @override
  String get nameSaved => 'Seu nome foi salvo.';

  @override
  String get changeEmail => 'Alterar e-mail';

  @override
  String get newEmailAddress => 'Novo endereço de e-mail';

  @override
  String changeEmailConfirmFirst(String email) {
    return 'Primeiro, confirme que é você: digite o código de 6 dígitos que enviamos para $email.';
  }

  @override
  String emailChanged(String email) {
    return 'Seu e-mail agora é $email.';
  }

  @override
  String get accountEmailInAdmin =>
      'O e-mail desta conta é alterado no aplicativo de administração.';

  @override
  String get openMyPrayerOnWeb => 'Abrir “Minha oração” na web';

  @override
  String get couldNotSend =>
      'Não foi possível enviar. Tente novamente mais tarde.';

  @override
  String get couldNotSendOffline =>
      'Não foi possível enviar. Verifique sua conexão e tente novamente.';

  @override
  String get couldNotLoadTimes =>
      'Não foi possível carregar os horários de oração. Verifique sua conexão e tente novamente.';

  @override
  String get signedUpTitle => 'Sua inscrição foi feita';

  @override
  String get signedUpThanks => 'Obrigado por se juntar a nós em oração!';

  @override
  String calendarFromPrayerTimes(String screen) {
    return 'Para adicionar uma data ao seu calendário, abra-a em “$screen”.';
  }
}
