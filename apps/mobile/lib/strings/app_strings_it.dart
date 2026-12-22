// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_strings.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppStringsIt extends AppStrings {
  AppStringsIt([String locale = 'it']) : super(locale);

  @override
  String get appName => 'Prayer.Tools';

  @override
  String get home => 'Home';

  @override
  String get pray => 'Prega';

  @override
  String get campaigns => 'Campagne';

  @override
  String nCampaigns(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count campagne',
      one: '1 campagna',
      zero: 'Nessuna campagna',
    );
    return '$_temp0';
  }

  @override
  String get searchCampaigns => 'Cerca campagne';

  @override
  String get prayerTimes => 'Orari di preghiera';

  @override
  String get yourPrayerTimes => 'I tuoi orari di preghiera';

  @override
  String get settings => 'Impostazioni';

  @override
  String get accountSection => 'Account';

  @override
  String get signInIntro =>
      'Accedi per avere le tue campagne e preghiere su ogni telefono e su prayer.tools.';

  @override
  String get signInWithGoogle => 'Accedi con Google';

  @override
  String get signInWithApple => 'Accedi con Apple';

  @override
  String get signInWithEmail => 'Accedi con l’email';

  @override
  String get signIn => 'Accedi';

  @override
  String get emailAddress => 'Indirizzo email';

  @override
  String get emailSendCode => 'Inviami un codice';

  @override
  String emailCodeSent(String email) {
    return 'Abbiamo inviato un codice di 6 cifre a $email. Inseriscilo qui.';
  }

  @override
  String get emailCodeLabel => 'Codice di 6 cifre';

  @override
  String get emailCodeWrong =>
      'Il codice è errato o scaduto. Controllalo o chiedine uno nuovo.';

  @override
  String get emailCodeTooMany => 'Troppi tentativi. Attendi un po’ e riprova.';

  @override
  String emailCodeTooManyWait(String wait) {
    return 'Troppi tentativi. Riprova tra $wait.';
  }

  @override
  String get emailResendCode => 'Invia un nuovo codice';

  @override
  String emailResendCodeIn(String time) {
    return 'Invia un nuovo codice ($time)';
  }

  @override
  String get emailUseAnother => 'Usa un’altra email';

  @override
  String get signInNamedNote =>
      'Le campagne che segui vedranno il tuo nome e la tua email.';

  @override
  String signedInAs(String email) {
    return 'Accesso effettuato come $email';
  }

  @override
  String get signInFailed => 'Accesso non riuscito. Riprova.';

  @override
  String get signInOffline =>
      'Impossibile accedere. Controlla la connessione e riprova.';

  @override
  String get signInConfirmOnWeb =>
      'Questo account deve prima essere confermato sul sito web. Accedi lì con lo stesso account Google o Apple, poi riprova qui.';

  @override
  String get combinedTimesIntro =>
      'Sul sito avevi un altro orario di preghiera per una campagna che preghi giorno per giorno. Lì ogni persona ha un solo orario, quindi abbiamo tenuto quello con cui eri più avanti.';

  @override
  String combinedTimeLine(String campaign, String time) {
    return '$campaign: ora preghi alle $time';
  }

  @override
  String get combinedTimesChange => 'Cambia orario';

  @override
  String get openWebsite => 'Apri il sito web';

  @override
  String get language => 'Lingua';

  @override
  String get retry => 'Riprova';

  @override
  String get couldNotLoadCampaignsMessage =>
      'Impossibile caricare le campagne.';

  @override
  String get selectCampaign => 'Scegli una campagna';

  @override
  String get deselect => 'Deseleziona';

  @override
  String get campaign => 'Campagna';

  @override
  String get couldNotLoadCampaignDetailsMessage =>
      'Impossibile caricare i dettagli della campagna.';

  @override
  String get share => 'Condividi';

  @override
  String get search => 'Cerca';

  @override
  String get appearance => 'Aspetto';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Chiaro';

  @override
  String get themeDark => 'Scuro';

  @override
  String get campaignsTab => 'Campagne';

  @override
  String get pauseAndPray => 'Fermati e prega';

  @override
  String get select => 'Seleziona';

  @override
  String get selected => 'Selezionato';

  @override
  String get yes => 'Sì';

  @override
  String get no => 'No';

  @override
  String get partial => 'Parziale';

  @override
  String get status => 'Stato';

  @override
  String get amen => 'Amen';

  @override
  String get timerStart => 'Avvia il timer di preghiera';

  @override
  String get timerPause => 'Metti in pausa il timer di preghiera';

  @override
  String get timerRestart => 'Riavvia il timer di preghiera';

  @override
  String get timerLength => 'Scegli per quanto tempo pregare';

  @override
  String get timerDone => 'Fatto';

  @override
  String timerMin(int n) {
    return '$n min';
  }

  @override
  String get timerSound => 'Suono allo scadere del tempo';

  @override
  String get timerNotificationBody => 'Il tuo tempo di preghiera è finito.';

  @override
  String get groupQuestion => 'State pregando in gruppo?';

  @override
  String get groupTellUs => 'Dicci quanti siete';

  @override
  String get groupCount =>
      'Quante persone hanno pregato insieme (te compreso)?';

  @override
  String get groupSubmit => 'Invia';

  @override
  String get groupThanks =>
      'Grazie! Le preghiere del tuo gruppo sono state contate.';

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

    return 'Inserisci un numero da $minString a $maxString.';
  }

  @override
  String get noCampaignSelected =>
      'Scegli una campagna per iniziare a pregare.';

  @override
  String get couldNotLoadPrayerContent => 'Impossibile caricare la preghiera.';

  @override
  String get noPrayerContentAvailable =>
      'Non c\'è una preghiera per questo giorno.';

  @override
  String get prayerThankYouTitle => 'Grazie per aver pregato';

  @override
  String get prayedToday => 'Pregato oggi';

  @override
  String get pictureCreditLabel => 'Crediti foto';

  @override
  String get clearSearchLabel => 'Cancella ricerca';

  @override
  String get forwardLabel => 'Avanti';

  @override
  String get prayerRecordedAnnouncement => 'Preghiera registrata';

  @override
  String prayingWithYou(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persone stanno pregando ora',
      one: '1 persona sta pregando ora',
    );
    return '$_temp0';
  }

  @override
  String get newPrayerTime => 'Nuovo orario di preghiera';

  @override
  String get editPrayerTime => 'Modifica orario di preghiera';

  @override
  String signUpToPray(String name) {
    return 'Quando pregherai per $name?';
  }

  @override
  String prayerTimeNumber(int n) {
    return 'Orario di preghiera $n';
  }

  @override
  String get addAnotherTime => 'Aggiungi un altro orario';

  @override
  String get removeThisTime => 'Rimuovi questo orario';

  @override
  String get timezone => 'Fuso orario';

  @override
  String get save => 'Salva';

  @override
  String get time => 'Orario';

  @override
  String get daysOfWeek => 'Giorni della settimana';

  @override
  String get everyDay => 'Ogni giorno';

  @override
  String get noDaysSelected => 'Nessun giorno selezionato';

  @override
  String get changeNotSaved =>
      'Una modifica non è stata salvata su Prayer.Tools, quindi è stata annullata.';

  @override
  String get prayerTimeNotSavedEnded =>
      'Questa campagna è terminata, quindi l\'orario di preghiera non è stato salvato.';

  @override
  String get prayerTimeNotSavedLimit =>
      'Una campagna può avere fino a 24 orari di preghiera, quindi questo non è stato salvato.';

  @override
  String get prayerTimeLimitReached =>
      'Questa campagna ha già 24 orari di preghiera, il massimo possibile.';

  @override
  String get prayerTimeSaved => 'Orario di preghiera salvato.';

  @override
  String monthlyOnDay(int day) {
    String _temp0 = intl.Intl.pluralLogic(
      day,
      locale: localeName,
      other: 'Il $day di ogni mese',
      one: 'Il 1° di ogni mese',
    );
    return '$_temp0';
  }

  @override
  String monthlyOnWeekday(String weekday) {
    String _temp0 = intl.Intl.selectLogic(weekday, {
      'domenica': 'La prima domenica del mese',
      'other': 'Il primo $weekday del mese',
    });
    return '$_temp0';
  }

  @override
  String get onChosenDates => 'In date scelte';

  @override
  String get dayOfMonth => 'Giorno del mese';

  @override
  String get prayerLength => 'Per quanto tempo';

  @override
  String minutesLabel(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minuti',
      one: '1 minuto',
    );
    return '$_temp0';
  }

  @override
  String get reminderNotificationTitle => 'È ora di pregare';

  @override
  String get reminderNotificationBody =>
      'Apri Prayer.Tools per iniziare la preghiera di oggi.';

  @override
  String get notifications => 'Notifiche';

  @override
  String get notificationsDisabledStatus =>
      'Le notifiche sono disattivate, quindi i tuoi promemoria di preghiera non appariranno.';

  @override
  String get notificationsHowToEnable =>
      'Tocca qui sotto per aprire le impostazioni, poi consenti le notifiche per Prayer.Tools.';

  @override
  String get exactAlarmsDisabledStatus =>
      'Prayer.Tools non ha il permesso di usare le sveglie esatte, quindi i tuoi promemoria di preghiera potrebbero arrivare con alcuni minuti di ritardo.';

  @override
  String get allowExactAlarms => 'Consenti sveglie esatte';

  @override
  String get exactAlarmsPromptBody =>
      'Perché i tuoi promemoria di preghiera arrivino puntuali, consenti a Prayer.Tools di usare le sveglie esatte.';

  @override
  String get allow => 'Consenti';

  @override
  String get notNow => 'Non ora';

  @override
  String get enableNotifications => 'Attiva le notifiche';

  @override
  String get openSettings => 'Apri impostazioni';

  @override
  String get wizardWelcomeTitle => 'Ti diamo il benvenuto in Prayer.Tools';

  @override
  String get wizardWelcomeBody =>
      'Prayer.Tools ti aiuta a unirti a campagne di preghiera per luoghi e popoli. Ti aiuteremo a scegliere una campagna e un orario per pregare.';

  @override
  String get wizardGetStarted => 'Inizia';

  @override
  String get wizardChooseCampaignTitle => 'Scegli una campagna';

  @override
  String wizardConfirmCampaignTitle(String name) {
    return 'Pregare per $name?';
  }

  @override
  String get wizardConfirmCampaignBody =>
      'Ti mostreremo le preghiere di questa campagna. Poi scegli quando pregherai. Potrai cambiarlo in seguito.';

  @override
  String get wizardPrayerTimeTitle => 'Scegli un orario per pregare';

  @override
  String wizardPrayerTimeBody(String name) {
    return 'Quando pregherai per $name? Possiamo ricordartelo su questo telefono.';
  }

  @override
  String get back => 'Indietro';

  @override
  String get continueLabel => 'Continua';

  @override
  String get skip => 'Salta';

  @override
  String get enableNotificationsPromptBody =>
      'Attiva le notifiche per ricevere questi aggiornamenti anche sul telefono.';

  @override
  String get enableNotificationsButton => 'Attiva le notifiche';

  @override
  String get signUp => 'Iscriviti';

  @override
  String shareMessage(String name) {
    return 'Prega con me per $name. Scarica l\'app Prayer.Tools:';
  }

  @override
  String get shareLink => 'Condividi link';

  @override
  String scanToPray(String name) {
    return 'Inquadra per scaricare l\'app e pregare per $name';
  }

  @override
  String appVersion(String version) {
    return 'Versione $version';
  }

  @override
  String get previousDay => 'Giorno precedente';

  @override
  String get nextDay => 'Giorno successivo';

  @override
  String get pressBackAgainToExit => 'Premi di nuovo indietro per uscire';

  @override
  String get cancel => 'Annulla';

  @override
  String get chooseCampaign => 'Scegli una campagna';

  @override
  String get addAnotherCampaign => 'Aggiungi un\'altra campagna';

  @override
  String get moreActions => 'Altre azioni';

  @override
  String campaignEndedTitle(String name) {
    return '$name: la campagna è terminata';
  }

  @override
  String get campaignEndedThanks =>
      'Grazie per aver pregato. Ogni preghiera che hai fatto per questa campagna è stata ascoltata.';

  @override
  String prayersCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count preghiere',
      one: '1 preghiera',
    );
    return '$_temp0';
  }

  @override
  String get seeHowItWent => 'Guarda com\'è andata';

  @override
  String get clearFromHome => 'Togli dalla Home';

  @override
  String get pastCampaigns => 'Campagne passate';

  @override
  String get noPastCampaigns =>
      'Le campagne per cui hai pregato compaiono qui quando terminano o quando le lasci.';

  @override
  String get showAsGrid => 'Mostra come griglia';

  @override
  String get showAsCarousel => 'Mostra come carosello';

  @override
  String removeCampaignTitle(String name) {
    return 'Smettere di pregare per $name?';
  }

  @override
  String get removeCampaignBody =>
      'La campagna verrà tolta dalla schermata Home. Puoi aggiungerla di nuovo in qualsiasi momento.';

  @override
  String lastPrayerTimeIntro(String name) {
    return 'Questo è il tuo ultimo orario di preghiera per $name.';
  }

  @override
  String removeCampaignPrayerTimes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'I suoi $count orari di preghiera verranno eliminati.',
      one: 'Il suo orario di preghiera verrà eliminato.',
    );
    return '$_temp0';
  }

  @override
  String get stopPraying => 'Smetti di pregare';

  @override
  String get noPrayerTimesYet => 'Ancora nessun orario di preghiera';

  @override
  String get reminderCampaign => 'Campagna';

  @override
  String get sortEarliestFirst => 'Dal più presto';

  @override
  String get sortByCampaign => 'Per campagna';

  @override
  String get noCampaignsForPrayerTime =>
      'Scegli una campagna per iscriverti a un orario di preghiera.';

  @override
  String reminderNotificationBodyForGroup(String name) {
    return 'Apri Prayer.Tools per pregare per $name.';
  }

  @override
  String prayForNextGroup(String name) {
    return 'Prega per $name';
  }

  @override
  String get map => 'Mappa';

  @override
  String get filters => 'Filtri';

  @override
  String get allLanguages => 'Tutte le lingue';

  @override
  String get allStatuses => 'Tutti gli stati';

  @override
  String nSelected(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selezionati',
      one: '1 selezionato',
      zero: 'Nessuno selezionato',
    );
    return '$_temp0';
  }

  @override
  String get clear => 'Cancella';

  @override
  String get done => 'Fatto';

  @override
  String get clearFilters => 'Cancella filtri';

  @override
  String get chooseDay => 'Scegli un giorno';

  @override
  String dayNumber(int day) {
    return 'Giorno $day';
  }

  @override
  String dayOfTotal(int day, int total) {
    return 'Giorno $day di $total';
  }

  @override
  String dayLocked(int day) {
    return 'Giorno $day, non ancora disponibile';
  }

  @override
  String dayPrayed(int day) {
    return 'Giorno $day, pregato';
  }

  @override
  String get startsTomorrow => 'Inizia domani';

  @override
  String startsInDays(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Inizia tra $days giorni',
    );
    return '$_temp0';
  }

  @override
  String get campaignNotStartedTitle => 'Questa campagna non è ancora iniziata';

  @override
  String campaignNotStartedTomorrow(String date) {
    return 'Inizia il $date, domani. La sua prima preghiera sarà qui quel giorno.';
  }

  @override
  String campaignNotStartedBody(String date, num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'tra $days giorni',
    );
    return 'Inizia il $date, $_temp0. La sua prima preghiera sarà qui quel giorno.';
  }

  @override
  String get campaignNotStartedBodyUndated =>
      'La sua prima preghiera sarà qui il giorno in cui inizia.';

  @override
  String get seeCampaignDetails => 'Vedi la campagna';

  @override
  String campaignEndedNote(String date) {
    return 'Questa campagna è terminata il $date. Puoi ancora leggere le sue preghiere.';
  }

  @override
  String get campaignEndedNoteUndated =>
      'Questa campagna è terminata. Puoi ancora leggere le sue preghiere.';

  @override
  String get campaignFinishedNote =>
      'Hai pregato ogni giorno di questa campagna. Qui puoi rileggere le preghiere.';

  @override
  String get details => 'Dettagli';

  @override
  String get landingTab => 'Campagna';

  @override
  String get aboutTab => 'Informazioni';

  @override
  String get campaignType => 'Tipo';

  @override
  String get allTypes => 'Tutti i tipi';

  @override
  String get templateRamadan => 'Ramadan';

  @override
  String get templateCrisis => 'Crisi';

  @override
  String get templateOngoing => 'Permanente';

  @override
  String get templateOther => 'Altro';

  @override
  String get stateUpcoming => 'Prossimamente';

  @override
  String get stateActive => 'In corso';

  @override
  String get stateEnded => 'Terminata';

  @override
  String get campaignFinished => 'Completata';

  @override
  String get campaignUnavailable => 'Non più disponibile';

  @override
  String get removeCampaign => 'Rimuovi';

  @override
  String get prayerLanguage => 'Lingua';

  @override
  String get prayerLanguageHint =>
      'La lingua in cui vengono mostrate l\'app e le sue preghiere. Una campagna a cui hai dato una lingua propria la mantiene.';

  @override
  String get sameAsApp => 'Come l\'app';

  @override
  String get sortBy => 'Ordina per';

  @override
  String get sortStartingSoonest => 'Inizio più vicino';

  @override
  String get sortFurthestFromGoal => 'Più lontane dall\'obiettivo';

  @override
  String get sortAlphabetical => 'A–Z';

  @override
  String startsOn(String date) {
    return 'Inizia il $date';
  }

  @override
  String endedOn(String date) {
    return 'Terminata il $date';
  }

  @override
  String liveUntil(String date) {
    return 'In corso · fino al $date';
  }

  @override
  String get liveNow => 'In corso';

  @override
  String get startAnyDay => 'Inizia quando vuoi';

  @override
  String progressPeople(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n persone si sono impegnate a pregare',
      one: '$n persona si è impegnata a pregare',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleUpcoming(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n persone iscritte',
      one: '$n persona iscritta',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleEnded(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n persone hanno pregato',
      one: '$n persona ha pregato',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleTarget(String n, String target) {
    return '$n su $target persone si sono impegnate a pregare';
  }

  @override
  String progressPeopleTargetUpcoming(String n, String target) {
    return '$n su $target persone iscritte';
  }

  @override
  String progressPeopleTargetEnded(String n, String target) {
    return '$n su $target persone hanno pregato';
  }

  @override
  String progressPrayerTime(String minutes, String target) {
    return '$minutes su $target di preghiera ogni giorno';
  }

  @override
  String progressCoverage(String percent) {
    return '$percent% del tempo coperto in preghiera';
  }

  @override
  String weekNumber(String n) {
    return 'Settimana $n';
  }

  @override
  String weekOfTotal(String n, String total) {
    return 'Settimana $n di $total';
  }

  @override
  String monthNumber(String n) {
    return 'Mese $n';
  }

  @override
  String monthOfTotal(String n, String total) {
    return 'Mese $n di $total';
  }

  @override
  String daysLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mancano $n giorni',
      one: 'Manca $n giorno',
    );
    return '$_temp0';
  }

  @override
  String weeksLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mancano $n settimane',
      one: 'Manca $n settimana',
    );
    return '$_temp0';
  }

  @override
  String monthsLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mancano $n mesi',
      one: 'Manca $n mese',
    );
    return '$_temp0';
  }

  @override
  String get lastDay => 'Ultimo giorno';

  @override
  String get lastWeek => 'Ultima settimana';

  @override
  String get lastMonth => 'Ultimo mese';

  @override
  String sinceDate(String date) {
    return 'Dal $date';
  }

  @override
  String peoplePrayingNow(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n persone stanno pregando ora',
      one: '$n persona sta pregando ora',
    );
    return '$_temp0';
  }

  @override
  String get landingGoalTitle => 'I nostri progressi';

  @override
  String get landingWhyTitle => 'Perché preghiamo';

  @override
  String get landingAboutTitle => 'Informazioni su questa campagna';

  @override
  String get landingAboutTitleRamadan => 'Informazioni sul Ramadan';

  @override
  String get landingStoriesTitle => 'Testimonianze';

  @override
  String get landingHowTitle => 'Come funziona';

  @override
  String get landingSignupTitle => 'Iscriviti per pregare';

  @override
  String get landingSignupIntro =>
      'Scegli un orario per pregare e ricevi i promemoria.';

  @override
  String get landingTodayTitle => 'La preghiera di oggi';

  @override
  String get continuePraying => 'Continua a leggere e prega';

  @override
  String get landingShareTitle => 'Invita altri a pregare';

  @override
  String get landingShareBody =>
      'La preghiera cresce quando gli amici pregano insieme. Condividi questa campagna con chi vorrebbe unirsi a te.';

  @override
  String get landingContactTitle => 'Contattaci';

  @override
  String get landingContactBody =>
      'Hai domande su questa campagna o hai trovato un errore nella guida di preghiera? Scrivici.';

  @override
  String get landingSideNow => 'In corso anche';

  @override
  String get landingSideSoon => 'Prossimamente';

  @override
  String get storyAnonymous => 'Anonimo';

  @override
  String signedUpSince(num count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persone si sono iscritte dal $date',
      one: '1 persona si è iscritta dal $date',
    );
    return '$_temp0';
  }

  @override
  String get aboutTogetherTitle => 'Perché preghiamo insieme';

  @override
  String get aboutPrayerToolsTitle => 'Perché Prayer.Tools';

  @override
  String get aboutPrayerToolsBody =>
      'Prayer.Tools esiste per fare discepoli attraverso la preghiera. La preghiera trasforma le persone e i luoghi per cui preghiamo, e trasforma anche noi mentre preghiamo. Abbiamo creato le campagne di preghiera perché chiunque porti nel cuore un popolo, un luogo o un evento possa radunare altri a pregare, e aiutarli a pregare in modo biblico e strategico.\n\nPrayer.Tools è gratuito per ogni campagna. Funziona secondo un\'economia del cielo: c\'è chi dona tempo, capacità e denaro perché altri possano usare questi strumenti gratuitamente, proprio come noi abbiamo ricevuto gratuitamente (Matteo 10:8). Se questi strumenti ti aiutano a pregare, puoi farne parte anche tu con una donazione.';

  @override
  String get betweenThanks => 'Grazie per aver pregato';

  @override
  String get betweenEnded => 'Questa campagna è terminata.';

  @override
  String get betweenCtaDefault => 'Continua';

  @override
  String betweenKeepPraying(String campaign) {
    return 'Continua a pregare con $campaign';
  }

  @override
  String betweenStillPraying(String campaign) {
    return 'Stai ancora pregando con $campaign.';
  }

  @override
  String get betweenGuide => 'Leggi la guida di preghiera';

  @override
  String get betweenResults => 'Risultati finali';

  @override
  String betweenAgainTitle(String campaign) {
    return '$campaign riparte';
  }

  @override
  String get betweenNotifyTitle => 'Avvisami quando questa campagna ripartirà';

  @override
  String get betweenNotifyButton => 'Avvisami';

  @override
  String get notifyAsked =>
      'Invieremo una notifica a questo telefono quando ripartirà.';

  @override
  String get notifyAskedEmail =>
      'Ti invieremo una notifica e un’email quando ripartirà.';

  @override
  String get notifyAddEmail => 'Avvisami anche via email';

  @override
  String notifyEmailNote(String email, String site) {
    return 'Scriveremo anche a $email, e $site potrà inviarti i suoi aggiornamenti.';
  }

  @override
  String notifyEmailIntro(String site) {
    return 'Ti scriveremo quando questa campagna ripartirà, e $site potrà inviarti i suoi aggiornamenti. La tua email ti fa anche accedere, così conservi campagne e preghiere.';
  }

  @override
  String get notifyOffline =>
      'Impossibile inviare la richiesta. Controlla la connessione e riprova.';

  @override
  String get notifyFailed =>
      'Impossibile inviare la richiesta. Riprova più tardi.';

  @override
  String get openCampaign => 'Scopri di più';

  @override
  String get feedback => 'Feedback';

  @override
  String get sendFeedback => 'Invia feedback';

  @override
  String get feedbackIntro =>
      'Hai notato un problema o hai un\'idea? Dillo al team di Prayer.Tools.';

  @override
  String get feedbackProblem => 'Problema';

  @override
  String get feedbackIdea => 'Idea';

  @override
  String get feedbackProblemLabel => 'Cosa non ha funzionato?';

  @override
  String get feedbackIdeaLabel => 'Qual è la tua idea?';

  @override
  String get feedbackYourName => 'Il tuo nome';

  @override
  String get feedbackYourEmail => 'La tua email (facoltativa)';

  @override
  String get feedbackEmailHint => 'Così possiamo risponderti';

  @override
  String get feedbackSend => 'Invia';

  @override
  String get feedbackScreenshot => 'Screenshot di questa schermata';

  @override
  String get feedbackIncludeScreenshot => 'Includi uno screenshot';

  @override
  String get feedbackScreenshotHint => 'Della schermata in cui eri';

  @override
  String get feedbackDetailsIncluded =>
      'Insieme al messaggio inviamo la versione dell\'app, il modello del dispositivo e la schermata in cui eri, per aiutarci a verificare.';

  @override
  String get feedbackSent => 'Grazie! Il tuo feedback è stato inviato.';

  @override
  String get feedbackOffline =>
      'Impossibile inviare il tuo feedback. Controlla la connessione e riprova.';

  @override
  String get feedbackTooMany =>
      'Ne hai inviati diversi in poco tempo. Riprova tra un minuto.';

  @override
  String get feedbackInvalidEmail => 'Controlla il tuo indirizzo email.';

  @override
  String get feedbackFailed =>
      'Impossibile inviare il tuo feedback. Riprova più tardi.';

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
  String get landingHowStep1 => 'Iscriviti per pregare';

  @override
  String get landingHowStep2 => 'Ricevi i promemoria';

  @override
  String get landingHowStep3 => 'Trascorri del tempo in preghiera';

  @override
  String get landingHowStep4 => 'Incontra Dio mentre preghi';

  @override
  String get reportCampaign => 'Segnala questa campagna';

  @override
  String reportIntro(String name) {
    return 'Di\' al team di Prayer.Tools cosa non va in $name. Se ne occuperanno.';
  }

  @override
  String get reportReason => 'Perché la segnali?';

  @override
  String get reportNotPrayer => 'Non è una vera campagna di preghiera';

  @override
  String get reportHarmful => 'Contenuti offensivi o dannosi';

  @override
  String get reportSpam => 'Spam o truffa';

  @override
  String get reportOther => 'Altro';

  @override
  String get reportNote => 'C\'è altro che dovremmo sapere? (facoltativo)';

  @override
  String get reportNoteRequired => 'Qual è il problema?';

  @override
  String get reportSend => 'Invia segnalazione';

  @override
  String get reportSent => 'Grazie. La tua segnalazione è stata inviata.';

  @override
  String get reportOffline =>
      'Impossibile inviare la segnalazione. Controlla la connessione e riprova.';

  @override
  String get reportFailed =>
      'Impossibile inviare la segnalazione. Riprova più tardi.';

  @override
  String get giveToPrayerTools => 'Dona a Prayer.Tools';

  @override
  String get privacyPolicy => 'Informativa sulla privacy';

  @override
  String get couldNotOpenLink =>
      'Impossibile aprire la pagina. Controlla la connessione e riprova.';

  @override
  String get signOut => 'Esci';

  @override
  String signOutConfirm(String email) {
    return 'Uscire da $email?\n\nLe tue campagne, i tuoi orari di preghiera e le tue preghiere restano nel tuo account. Questo telefono riparte dall\'inizio e i suoi promemoria si fermano finché non accedi di nuovo.';
  }

  @override
  String get signOutOffline =>
      'Impossibile uscire. Controlla la connessione e riprova, così non va perso nulla di ciò che è in attesa di invio.';

  @override
  String get signOutFailed => 'Impossibile uscire. Riprova più tardi.';

  @override
  String get downloadMyData => 'Scarica i miei dati';

  @override
  String get downloadMyDataFailed =>
      'Impossibile scaricare i tuoi dati. Controlla la connessione e riprova.';

  @override
  String get deleteMyAccount => 'Elimina il mio account';

  @override
  String get deleteAccountConfirmTitle => 'Eliminare il tuo account?';

  @override
  String get deleteAccountConfirmBody =>
      'Questo rimuove il tuo nome, la tua email e i tuoi promemoria da ogni campagna. Le preghiere che hai fatto contano ancora nei totali di ogni campagna, ma non sono più collegate a te. Non può essere annullato.';

  @override
  String deleteAccountKeepsChampion(String sites) {
    return 'Il tuo account resta perché sei responsabile di $sites.';
  }

  @override
  String get deleteAccountKeepsAdmin =>
      'Il tuo account resta perché lo usi anche per accedere all’app di amministrazione di Prayer.Tools.';

  @override
  String get deleteAccountFailed =>
      'Impossibile eliminare il tuo account. Controlla la connessione e riprova.';

  @override
  String get accountDeleted => 'I tuoi dati sono stati eliminati.';

  @override
  String get accountDeletedKeptOperator =>
      'I tuoi dati sono stati eliminati. Il tuo account resta perché sei un operatore di Prayer.Tools.';

  @override
  String get accountDeletedKeptTeam =>
      'I tuoi dati sono stati eliminati. Il tuo account resta perché fai parte del team di una campagna. Puoi eliminarlo dalla pagina del tuo account nell\'app di amministrazione.';

  @override
  String get accountDeletedKeptAdminSignIn =>
      'I tuoi dati sono stati eliminati. Il tuo account resta perché lo usi per accedere all\'app di amministrazione con una password o con Apple. Puoi eliminarlo dalla pagina del tuo account nell\'app di amministrazione.';

  @override
  String get accountDeletedKeptRecords =>
      'I tuoi dati sono stati eliminati. Il tuo account resta perché i record che hai creato nel team di una campagna fanno ancora riferimento a esso.';

  @override
  String timeThereAndHere(String time, String place, String localTime) {
    return '$time a $place · $localTime qui';
  }

  @override
  String get prayerTimesEnded => 'I tuoi orari di preghiera sono terminati';

  @override
  String get signUpForMore => 'Iscriviti ad altri orari di preghiera';

  @override
  String get leaveThisCampaign => 'Lascia questa campagna';

  @override
  String renewTitle(String name) {
    return 'Continuare a pregare per $name?';
  }

  @override
  String get renewBody =>
      'I tuoi orari di preghiera sono terminati. Iscriviti ad altri per continuare a pregare, oppure lascia la campagna. Ciò che hai pregato resta nelle tue campagne passate.';

  @override
  String get renewNotificationBody =>
      'I tuoi orari di preghiera sono terminati. Iscriviti ad altri, oppure lascia la campagna.';

  @override
  String leftCampaign(String name) {
    return 'Hai lasciato $name.';
  }

  @override
  String get switchCampaign => 'Scegli una campagna per cui pregare';

  @override
  String sharePromptBody(String name) {
    return 'Grazie per pregare per $name. Chi altro potrebbe pregare con te? Invitali a unirsi.';
  }

  @override
  String get statsTitle => 'La preghiera finora';

  @override
  String get statsPeople => 'Persone impegnate a pregare';

  @override
  String get statsSignedUpTotal => 'Iscritti dall\'inizio';

  @override
  String get statsCommitments => 'Intervalli di preghiera';

  @override
  String get statsPrayers => 'Preghiere';

  @override
  String get statsMinutes => 'Tempo in preghiera';

  @override
  String get statsTimeCommitted => 'Tempo prenotato';

  @override
  String get statsGroupPrayers => 'Preghiere in gruppo';

  @override
  String get statsPrayingNow => 'In preghiera ora';

  @override
  String get storyTitle => 'Condividi una testimonianza o un commento';

  @override
  String storyIntro(String site) {
    return 'Dio ha risposto alla preghiera, o sta succedendo qualcosa che vuoi raccontare? Scrivilo al team di $site.';
  }

  @override
  String get storyLabel => 'La tua testimonianza';

  @override
  String get storyPermissions => 'Come possiamo usare la tua testimonianza?';

  @override
  String get storyMayPublish =>
      'Questa campagna può pubblicare la mia testimonianza';

  @override
  String get storyMayPlatform =>
      'Prayer.Tools può usare questa testimonianza nelle sue comunicazioni';

  @override
  String get storyNameChoice => 'Se viene condivisa';

  @override
  String get storyKeepAnonymous => 'Mantieni l\'anonimato';

  @override
  String get storyUseName => 'Usa il mio nome';

  @override
  String get storySend => 'Invia testimonianza';

  @override
  String get storyDone => 'Grazie per aver condiviso la tua testimonianza!';

  @override
  String contactIntro(String site) {
    return 'Scrivi al team di $site. Ti risponderanno via email.';
  }

  @override
  String get contactMessage => 'Messaggio';

  @override
  String get contactSend => 'Invia messaggio';

  @override
  String get contactDone =>
      'Grazie! Il tuo messaggio è stato inviato. Il team ti risponderà via email.';

  @override
  String get signupContactInfo => 'Dati di contatto';

  @override
  String get signupFirstName => 'Nome';

  @override
  String get signupWithApple => 'Iscriviti con Apple';

  @override
  String get signupWithGoogle => 'Iscriviti con Google';

  @override
  String get signupConsentTitle => 'Restiamo in contatto (facoltativo)';

  @override
  String consentSiteUpdates(String site) {
    return 'Inviami aggiornamenti da $site';
  }

  @override
  String get consentPlatformNews =>
      'Ricevi notizie da Prayer.Tools e comunicazioni occasionali da GospelAmbition.org';

  @override
  String get requiredQuestions => 'Rispondi alle domande obbligatorie.';

  @override
  String get questionRequired => 'Obbligatorio';

  @override
  String get chooseOption => 'Scegli…';

  @override
  String get optionalHint => 'Facoltativo';

  @override
  String get commitmentTitle => 'Impegno di preghiera';

  @override
  String get whenWillYouPray => 'Quando pregherai?';

  @override
  String get howLongWillYouPray => 'Per quanto tempo pregherai?';

  @override
  String get howOften => 'Quanto spesso?';

  @override
  String get dailyOption => 'Ogni giorno';

  @override
  String get datesOption => 'Scegli date e orari';

  @override
  String stepOf(String step, String total) {
    return 'Passo $step di $total';
  }

  @override
  String get pickSlots => 'Scegli date precise sul calendario di preghiera';

  @override
  String get pickTime => 'Orario';

  @override
  String get pickDate => 'Data';

  @override
  String get timeOfDay => 'Momento della giornata';

  @override
  String get overnight => 'Notte';

  @override
  String get morning => 'Mattina';

  @override
  String get afternoon => 'Pomeriggio';

  @override
  String get evening => 'Sera';

  @override
  String get slotOpen => 'Serve qualcuno';

  @override
  String get slotCovered => 'Coperto';

  @override
  String get slotSelected => 'La tua scelta';

  @override
  String get slotCountKey => 'Persone iscritte';

  @override
  String get noUpcomingTimes =>
      'Non ci sono prossimi orari di preghiera disponibili.';

  @override
  String get pickedTimes => 'Orari scelti sul calendario';

  @override
  String get prayerSchedule => 'Il tuo programma di preghiera';

  @override
  String timesShownIn(String tz) {
    return 'Orari mostrati in $tz';
  }

  @override
  String peopleInSlot(String n) {
    return '$n persone in preghiera';
  }

  @override
  String get todayLabel => 'oggi';

  @override
  String get statsTab => 'Statistiche';

  @override
  String get seeTheStats => 'Vedi le statistiche';

  @override
  String get shareYourStory => 'Condividi la tua storia';

  @override
  String reportSignedInEmail(String email) {
    return 'Se dobbiamo rispondere, scriveremo a $email.';
  }

  @override
  String get reportConfidential =>
      'Solo il team di Prayer.Tools vede la tua segnalazione e il tuo indirizzo email. Gli organizzatori della campagna non li vedono. Se usiamo le segnalazioni per altro, prima rimuoviamo i tuoi dati.';

  @override
  String get signUpWithEmail => 'Iscriviti con l\'email';

  @override
  String get signupStepBody =>
      'Iscriviti per avere le tue campagne su ogni telefono e ricevere notizie dal team. Puoi anche saltare questo passaggio.';

  @override
  String get campaignUnsubscribed => 'Iscrizione annullata';

  @override
  String get rejoinCampaign => 'Ricomincia';

  @override
  String get prayerTimePaused => 'In pausa';

  @override
  String get pausePrayerTime => 'Metti in pausa questo orario di preghiera';

  @override
  String get resumePrayerTime => 'Riprendi questo orario di preghiera';

  @override
  String get stopPrayerTime => 'Termina questo orario di preghiera';

  @override
  String get prayerTimePausedNote =>
      'In pausa: nessun promemoria su questo telefono o via email finché non lo riprendi.';

  @override
  String get phoneRemindersOn => 'Promemoria su questo telefono: attivi';

  @override
  String get phoneRemindersOff => 'Promemoria su questo telefono: disattivati';

  @override
  String get emailRemindersOn => 'Promemoria via email: attivi';

  @override
  String get emailRemindersOff => 'Promemoria via email: disattivati';

  @override
  String get changeNotifications => 'Modifica le notifiche';

  @override
  String get appNotificationsOff =>
      'Le notifiche sono disattivate in questa app, quindi i tuoi promemoria di preghiera non appariranno.';

  @override
  String get turnOn => 'Attiva';

  @override
  String get notificationsOnThisPhone => 'Notifiche su questo telefono';

  @override
  String get prayerRemindersOnThisPhone => 'Promemoria di preghiera e messaggi';

  @override
  String get prayerRemindersOnThisPhoneHelp =>
      'Promemoria ai tuoi orari di preghiera e messaggi dalle campagne che segui. Per fermare i promemoria di un orario, mettilo in pausa.';

  @override
  String get campaignEmailsHeading => 'Quali campagne ti scrivono via email';

  @override
  String get campaignEmailsAll => 'Tutte le campagne';

  @override
  String get campaignEmailsNone =>
      'Quando segui una campagna, qui puoi scegliere se ti scrive via email.';

  @override
  String get campaignEmailsAddEmail =>
      'Accedi con il tuo indirizzo email per ricevere i promemoria di preghiera anche via email.';

  @override
  String get addToCalendar => 'Aggiungi al calendario';

  @override
  String get calendarUnavailable => 'Impossibile aprire il calendario.';

  @override
  String get nameSaved => 'Il tuo nome è stato salvato.';

  @override
  String get changeEmail => 'Cambia email';

  @override
  String get newEmailAddress => 'Nuovo indirizzo email';

  @override
  String changeEmailConfirmFirst(String email) {
    return 'Prima conferma che sei tu: inserisci il codice di 6 cifre che abbiamo inviato a $email.';
  }

  @override
  String emailChanged(String email) {
    return 'La tua email ora è $email.';
  }

  @override
  String get accountEmailInAdmin =>
      'L\'email di questo account si modifica nell\'app di amministrazione.';

  @override
  String get openMyPrayerOnWeb => 'Apri «La mia preghiera» sul web';

  @override
  String get couldNotSend => 'Invio non riuscito. Riprova più tardi.';

  @override
  String get couldNotSendOffline =>
      'Invio non riuscito. Controlla la connessione e riprova.';

  @override
  String get couldNotLoadTimes =>
      'Impossibile caricare gli orari di preghiera. Controlla la connessione e riprova.';

  @override
  String get signedUpTitle => 'La tua iscrizione è completa';

  @override
  String get signedUpThanks => 'Grazie per unirti a noi in preghiera!';

  @override
  String calendarFromPrayerTimes(String screen) {
    return 'Per aggiungere una data al tuo calendario, aprila in «$screen».';
  }
}
