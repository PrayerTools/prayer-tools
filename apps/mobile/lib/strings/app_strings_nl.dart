// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_strings.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppStringsNl extends AppStrings {
  AppStringsNl([String locale = 'nl']) : super(locale);

  @override
  String get appName => 'Prayer.Tools';

  @override
  String get home => 'Start';

  @override
  String get pray => 'Bidden';

  @override
  String get campaigns => 'Campagnes';

  @override
  String nCampaigns(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count campagnes',
      one: '1 campagne',
      zero: 'Geen campagnes',
    );
    return '$_temp0';
  }

  @override
  String get searchCampaigns => 'Campagnes zoeken';

  @override
  String get prayerTimes => 'Gebedstijden';

  @override
  String get yourPrayerTimes => 'Uw gebedstijden';

  @override
  String get settings => 'Instellingen';

  @override
  String get accountSection => 'Account';

  @override
  String get signInIntro =>
      'Log in om uw campagnes en gebeden op elke telefoon en op prayer.tools te hebben.';

  @override
  String get signInWithGoogle => 'Inloggen met Google';

  @override
  String get signInWithApple => 'Inloggen met Apple';

  @override
  String get signInWithEmail => 'Inloggen met e-mail';

  @override
  String get signIn => 'Inloggen';

  @override
  String get emailAddress => 'E-mailadres';

  @override
  String get emailSendCode => 'Stuur mij een code';

  @override
  String emailCodeSent(String email) {
    return 'We hebben een code van 6 cijfers gestuurd naar $email. Voer die hier in.';
  }

  @override
  String get emailCodeLabel => 'Code van 6 cijfers';

  @override
  String get emailCodeWrong =>
      'Die code is onjuist of verlopen. Controleer hem of vraag een nieuwe aan.';

  @override
  String get emailCodeTooMany =>
      'Te veel pogingen. Wacht even en probeer het opnieuw.';

  @override
  String emailCodeTooManyWait(String wait) {
    return 'Te veel pogingen. Probeer het over $wait opnieuw.';
  }

  @override
  String get emailResendCode => 'Nieuwe code sturen';

  @override
  String emailResendCodeIn(String time) {
    return 'Nieuwe code sturen ($time)';
  }

  @override
  String get emailUseAnother => 'Ander e-mailadres gebruiken';

  @override
  String get signInNamedNote =>
      'Campagnes die u volgt, zien uw naam en e-mailadres.';

  @override
  String signedInAs(String email) {
    return 'Ingelogd als $email';
  }

  @override
  String get signInFailed => 'Inloggen is niet gelukt. Probeer het opnieuw.';

  @override
  String get signInOffline =>
      'Kon niet inloggen. Controleer uw verbinding en probeer het opnieuw.';

  @override
  String get signInConfirmOnWeb =>
      'Dit account moet eerst op de website worden bevestigd. Log daar in met dezelfde Google- of Apple-login en probeer het daarna hier opnieuw.';

  @override
  String get combinedTimesIntro =>
      'Op de website had je een andere gebedstijd voor een campagne die je dag voor dag doorbidt. Daar heeft iedereen één gebedstijd, dus we hebben de tijd gehouden waarmee je het verst was.';

  @override
  String combinedTimeLine(String campaign, String time) {
    return '$campaign: je bidt nu om $time';
  }

  @override
  String get combinedTimesChange => 'Tijd wijzigen';

  @override
  String get openWebsite => 'Website openen';

  @override
  String get language => 'Taal';

  @override
  String get retry => 'Opnieuw proberen';

  @override
  String get couldNotLoadCampaignsMessage => 'Kon de campagnes niet laden.';

  @override
  String get selectCampaign => 'Kies een campagne';

  @override
  String get deselect => 'Deselecteren';

  @override
  String get campaign => 'Campagne';

  @override
  String get couldNotLoadCampaignDetailsMessage =>
      'Kon de campagnegegevens niet laden.';

  @override
  String get share => 'Delen';

  @override
  String get search => 'Zoeken';

  @override
  String get appearance => 'Weergave';

  @override
  String get themeSystem => 'Systeem';

  @override
  String get themeLight => 'Licht';

  @override
  String get themeDark => 'Donker';

  @override
  String get campaignsTab => 'Campagnes';

  @override
  String get pauseAndPray => 'Stil & bid';

  @override
  String get select => 'Selecteren';

  @override
  String get selected => 'Geselecteerd';

  @override
  String get yes => 'Ja';

  @override
  String get no => 'Nee';

  @override
  String get partial => 'Gedeeltelijk';

  @override
  String get status => 'Status';

  @override
  String get amen => 'Amen';

  @override
  String get timerStart => 'Start de gebedstimer';

  @override
  String get timerPause => 'Pauzeer de gebedstimer';

  @override
  String get timerRestart => 'Start de gebedstimer opnieuw';

  @override
  String get timerLength => 'Kies hoe lang u wilt bidden';

  @override
  String get timerDone => 'Klaar';

  @override
  String timerMin(int n) {
    return '$n min';
  }

  @override
  String get timerSound => 'Geluid als de tijd om is';

  @override
  String get timerNotificationBody => 'Je gebedstijd is voorbij.';

  @override
  String get groupQuestion => 'Bidt u als groep?';

  @override
  String get groupTellUs => 'Laat ons weten met hoeveel';

  @override
  String get groupCount =>
      'Met hoeveel mensen hebt u samen gebeden (inclusief uzelf)?';

  @override
  String get groupSubmit => 'Versturen';

  @override
  String get groupThanks => 'Dank u! De gebeden van uw groep zijn meegeteld.';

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

    return 'Vul een getal in van $minString tot $maxString.';
  }

  @override
  String get noCampaignSelected =>
      'Kies een campagne om te beginnen met bidden.';

  @override
  String get couldNotLoadPrayerContent => 'Kon het gebed niet laden.';

  @override
  String get noPrayerContentAvailable => 'Er is geen gebed voor deze dag.';

  @override
  String get prayerThankYouTitle => 'Bedankt voor uw gebed';

  @override
  String get prayedToday => 'Vandaag gebeden';

  @override
  String get pictureCreditLabel => 'Fotobron';

  @override
  String get clearSearchLabel => 'Zoekopdracht wissen';

  @override
  String get forwardLabel => 'Vooruit';

  @override
  String get prayerRecordedAnnouncement => 'Gebed vastgelegd';

  @override
  String prayingWithYou(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bidden nu',
      one: '$count bidt nu',
    );
    return '$_temp0';
  }

  @override
  String get newPrayerTime => 'Nieuwe gebedstijd';

  @override
  String get editPrayerTime => 'Gebedstijd bewerken';

  @override
  String signUpToPray(String name) {
    return 'Wanneer gaat u bidden voor $name?';
  }

  @override
  String prayerTimeNumber(int n) {
    return 'Gebedstijd $n';
  }

  @override
  String get addAnotherTime => 'Nog een tijd toevoegen';

  @override
  String get removeThisTime => 'Deze tijd verwijderen';

  @override
  String get timezone => 'Tijdzone';

  @override
  String get save => 'Opslaan';

  @override
  String get time => 'Tijd';

  @override
  String get daysOfWeek => 'Dagen van de week';

  @override
  String get everyDay => 'Elke dag';

  @override
  String get noDaysSelected => 'Geen dagen gekozen';

  @override
  String get changeNotSaved =>
      'Een wijziging kon niet worden opgeslagen bij Prayer.Tools en is daarom ongedaan gemaakt.';

  @override
  String get prayerTimeNotSavedEnded =>
      'Deze campagne is afgelopen, dus de gebedstijd is niet opgeslagen.';

  @override
  String get prayerTimeNotSavedLimit =>
      'Een campagne kan maximaal 24 gebedstijden hebben, dus deze is niet opgeslagen.';

  @override
  String get prayerTimeLimitReached =>
      'Deze campagne heeft 24 gebedstijden, het maximum.';

  @override
  String get prayerTimeSaved => 'Gebedstijd opgeslagen.';

  @override
  String monthlyOnDay(int day) {
    String _temp0 = intl.Intl.pluralLogic(
      day,
      locale: localeName,
      other: 'De ${day}e van elke maand',
      one: 'De 1e van elke maand',
    );
    return '$_temp0';
  }

  @override
  String monthlyOnWeekday(String weekday) {
    return 'Eerste $weekday van elke maand';
  }

  @override
  String get onChosenDates => 'Op gekozen data';

  @override
  String get dayOfMonth => 'Dag van de maand';

  @override
  String get prayerLength => 'Hoe lang';

  @override
  String minutesLabel(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minuten',
      one: '1 minuut',
    );
    return '$_temp0';
  }

  @override
  String get reminderNotificationTitle => 'Tijd om te bidden';

  @override
  String get reminderNotificationBody =>
      'Open Prayer.Tools om met het gebed van vandaag te beginnen.';

  @override
  String get notifications => 'Meldingen';

  @override
  String get notificationsDisabledStatus =>
      'Meldingen staan uit, dus uw gebedsherinneringen verschijnen niet.';

  @override
  String get notificationsHowToEnable =>
      'Tik hieronder om de instellingen te openen en sta daar meldingen toe voor Prayer.Tools.';

  @override
  String get exactAlarmsDisabledStatus =>
      'Exacte alarmen zijn niet toegestaan voor Prayer.Tools, dus uw gebedsherinneringen kunnen een paar minuten te laat komen.';

  @override
  String get allowExactAlarms => 'Exacte alarmen toestaan';

  @override
  String get exactAlarmsPromptBody =>
      'Sta Prayer.Tools toe exacte alarmen te gebruiken, zodat uw gebedsherinneringen precies op tijd komen.';

  @override
  String get allow => 'Toestaan';

  @override
  String get notNow => 'Niet nu';

  @override
  String get enableNotifications => 'Meldingen inschakelen';

  @override
  String get openSettings => 'Instellingen openen';

  @override
  String get wizardWelcomeTitle => 'Welkom bij Prayer.Tools';

  @override
  String get wizardWelcomeBody =>
      'Met Prayer.Tools bidt u mee in gebedscampagnes voor plaatsen en volken. We helpen u een campagne en een tijd om te bidden te kiezen.';

  @override
  String get wizardGetStarted => 'Aan de slag';

  @override
  String get wizardChooseCampaignTitle => 'Kies een campagne';

  @override
  String wizardConfirmCampaignTitle(String name) {
    return 'Bidden voor $name?';
  }

  @override
  String get wizardConfirmCampaignBody =>
      'We laten u de gebeden van deze campagne zien. Kies daarna wanneer u gaat bidden. U kunt dit later wijzigen.';

  @override
  String get wizardPrayerTimeTitle => 'Kies een tijd om te bidden';

  @override
  String wizardPrayerTimeBody(String name) {
    return 'Wanneer gaat u bidden voor $name? We kunnen u herinneren op deze telefoon.';
  }

  @override
  String get back => 'Terug';

  @override
  String get continueLabel => 'Doorgaan';

  @override
  String get skip => 'Overslaan';

  @override
  String get enableNotificationsPromptBody =>
      'Schakel meldingen in om deze berichten ook op uw telefoon te ontvangen.';

  @override
  String get enableNotificationsButton => 'Meldingen inschakelen';

  @override
  String get signUp => 'Aanmelden';

  @override
  String shareMessage(String name) {
    return 'Bid met mij mee voor $name — download de Prayer.Tools-app:';
  }

  @override
  String get shareLink => 'Link delen';

  @override
  String scanToPray(String name) {
    return 'Scan om de app te downloaden en voor $name te bidden';
  }

  @override
  String appVersion(String version) {
    return 'Versie $version';
  }

  @override
  String get previousDay => 'Vorige dag';

  @override
  String get nextDay => 'Volgende dag';

  @override
  String get pressBackAgainToExit => 'Druk nogmaals op terug om af te sluiten';

  @override
  String get cancel => 'Annuleren';

  @override
  String get chooseCampaign => 'Kies een campagne';

  @override
  String get addAnotherCampaign => 'Nog een campagne toevoegen';

  @override
  String get moreActions => 'Meer acties';

  @override
  String campaignEndedTitle(String name) {
    return '$name is afgelopen';
  }

  @override
  String get campaignEndedThanks =>
      'Bedankt voor uw gebed. Elk gebed dat u voor deze campagne hebt gebeden, is gehoord.';

  @override
  String prayersCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gebeden',
      one: '1 gebed',
    );
    return '$_temp0';
  }

  @override
  String get seeHowItWent => 'Bekijk hoe het ging';

  @override
  String get clearFromHome => 'Van Start verwijderen';

  @override
  String get pastCampaigns => 'Eerdere campagnes';

  @override
  String get noPastCampaigns =>
      'Campagnes waarvoor u hebt gebeden, staan hier zodra ze zijn afgelopen of u ermee bent gestopt.';

  @override
  String get showAsGrid => 'Als raster tonen';

  @override
  String get showAsCarousel => 'Als carrousel tonen';

  @override
  String removeCampaignTitle(String name) {
    return 'Stoppen met bidden voor $name?';
  }

  @override
  String get removeCampaignBody =>
      'De campagne verdwijnt van uw startscherm. U kunt haar op elk moment weer toevoegen.';

  @override
  String lastPrayerTimeIntro(String name) {
    return 'Dit is uw laatste gebedstijd voor $name.';
  }

  @override
  String removeCampaignPrayerTimes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'De $count gebedstijden ervan worden verwijderd.',
      one: 'De gebedstijd ervan wordt verwijderd.',
    );
    return '$_temp0';
  }

  @override
  String get stopPraying => 'Stoppen met bidden';

  @override
  String get noPrayerTimesYet => 'Nog geen gebedstijden';

  @override
  String get reminderCampaign => 'Campagne';

  @override
  String get sortEarliestFirst => 'Vroegste eerst';

  @override
  String get sortByCampaign => 'Per campagne';

  @override
  String get noCampaignsForPrayerTime =>
      'Kies een campagne om u aan te melden voor een gebedstijd.';

  @override
  String reminderNotificationBodyForGroup(String name) {
    return 'Open Prayer.Tools om voor $name te bidden.';
  }

  @override
  String prayForNextGroup(String name) {
    return 'Bid voor $name';
  }

  @override
  String get map => 'Kaart';

  @override
  String get filters => 'Filters';

  @override
  String get allLanguages => 'Alle talen';

  @override
  String get allStatuses => 'Alle statussen';

  @override
  String nSelected(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count geselecteerd',
      one: '1 geselecteerd',
      zero: 'Niets geselecteerd',
    );
    return '$_temp0';
  }

  @override
  String get clear => 'Wissen';

  @override
  String get done => 'Klaar';

  @override
  String get clearFilters => 'Filters wissen';

  @override
  String get chooseDay => 'Kies een dag';

  @override
  String dayNumber(int day) {
    return 'Dag $day';
  }

  @override
  String dayOfTotal(int day, int total) {
    return 'Dag $day van $total';
  }

  @override
  String dayLocked(int day) {
    return 'Dag $day, nog niet open';
  }

  @override
  String dayPrayed(int day) {
    return 'Dag $day, gebeden';
  }

  @override
  String get startsTomorrow => 'Begint morgen';

  @override
  String startsInDays(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Begint over $days dagen',
    );
    return '$_temp0';
  }

  @override
  String get campaignNotStartedTitle => 'Deze campagne is nog niet begonnen';

  @override
  String campaignNotStartedTomorrow(String date) {
    return 'Ze begint op $date, morgen. Het eerste gebed staat hier op die dag.';
  }

  @override
  String campaignNotStartedBody(String date, num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'over $days dagen',
    );
    return 'Ze begint op $date, $_temp0. Het eerste gebed staat hier op die dag.';
  }

  @override
  String get campaignNotStartedBodyUndated =>
      'Het eerste gebed staat hier op de dag dat ze begint.';

  @override
  String get seeCampaignDetails => 'Bekijk de campagne';

  @override
  String campaignEndedNote(String date) {
    return 'Deze campagne is afgelopen op $date. U kunt de gebeden nog steeds lezen.';
  }

  @override
  String get campaignEndedNoteUndated =>
      'Deze campagne is afgelopen. U kunt de gebeden nog steeds lezen.';

  @override
  String get campaignFinishedNote =>
      'U hebt elke dag van deze campagne gebeden. U kunt de gebeden hier opnieuw lezen.';

  @override
  String get details => 'Details';

  @override
  String get landingTab => 'Campagne';

  @override
  String get aboutTab => 'Over';

  @override
  String get campaignType => 'Type';

  @override
  String get allTypes => 'Alle types';

  @override
  String get templateRamadan => 'Ramadan';

  @override
  String get templateCrisis => 'Crisis';

  @override
  String get templateOngoing => 'Doorlopend';

  @override
  String get templateOther => 'Overig';

  @override
  String get stateUpcoming => 'Binnenkort';

  @override
  String get stateActive => 'Nu bezig';

  @override
  String get stateEnded => 'Afgelopen';

  @override
  String get campaignFinished => 'Voltooid';

  @override
  String get campaignUnavailable => 'Niet meer beschikbaar';

  @override
  String get removeCampaign => 'Verwijderen';

  @override
  String get prayerLanguage => 'Taal';

  @override
  String get prayerLanguageHint =>
      'De taal waarin de app en de gebeden worden getoond. Een campagne waarvoor u een eigen taal hebt gekozen, houdt die taal.';

  @override
  String get sameAsApp => 'Zelfde als app';

  @override
  String get sortBy => 'Sorteren op';

  @override
  String get sortStartingSoonest => 'Begint het eerst';

  @override
  String get sortFurthestFromGoal => 'Verst van het doel';

  @override
  String get sortAlphabetical => 'A–Z';

  @override
  String startsOn(String date) {
    return 'Begint op $date';
  }

  @override
  String endedOn(String date) {
    return 'Afgelopen op $date';
  }

  @override
  String liveUntil(String date) {
    return 'Nu bezig · tot $date';
  }

  @override
  String get liveNow => 'Nu bezig';

  @override
  String get startAnyDay => 'Begin op elke dag';

  @override
  String progressPeople(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n mensen hebben toegezegd te bidden',
      one: '$n persoon heeft toegezegd te bidden',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleUpcoming(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n mensen aangemeld',
      one: '$n persoon aangemeld',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleEnded(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n mensen hebben gebeden',
      one: '$n persoon heeft gebeden',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleTarget(String n, String target) {
    return '$n van $target mensen hebben toegezegd te bidden';
  }

  @override
  String progressPeopleTargetUpcoming(String n, String target) {
    return '$n van $target mensen aangemeld';
  }

  @override
  String progressPeopleTargetEnded(String n, String target) {
    return '$n van $target mensen hebben gebeden';
  }

  @override
  String progressPrayerTime(String minutes, String target) {
    return '$minutes van $target gebed per dag';
  }

  @override
  String progressCoverage(String percent) {
    return '$percent% van de tijd gedekt door gebed';
  }

  @override
  String weekNumber(String n) {
    return 'Week $n';
  }

  @override
  String weekOfTotal(String n, String total) {
    return 'Week $n van $total';
  }

  @override
  String monthNumber(String n) {
    return 'Maand $n';
  }

  @override
  String monthOfTotal(String n, String total) {
    return 'Maand $n van $total';
  }

  @override
  String daysLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nog $n dagen',
      one: 'Nog $n dag',
    );
    return '$_temp0';
  }

  @override
  String weeksLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nog $n weken',
      one: 'Nog $n week',
    );
    return '$_temp0';
  }

  @override
  String monthsLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nog $n maanden',
      one: 'Nog $n maand',
    );
    return '$_temp0';
  }

  @override
  String get lastDay => 'Laatste dag';

  @override
  String get lastWeek => 'Laatste week';

  @override
  String get lastMonth => 'Laatste maand';

  @override
  String sinceDate(String date) {
    return 'Sinds $date';
  }

  @override
  String peoplePrayingNow(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n mensen bidden nu',
      one: '$n persoon bidt nu',
    );
    return '$_temp0';
  }

  @override
  String get landingGoalTitle => 'Onze voortgang';

  @override
  String get landingWhyTitle => 'Waarom we bidden';

  @override
  String get landingAboutTitle => 'Over deze campagne';

  @override
  String get landingAboutTitleRamadan => 'Over de Ramadan';

  @override
  String get landingStoriesTitle => 'Verhalen';

  @override
  String get landingHowTitle => 'Hoe het werkt';

  @override
  String get landingSignupTitle => 'Meld u aan om te bidden';

  @override
  String get landingSignupIntro =>
      'Kies een tijd om te bidden en ontvang herinneringen.';

  @override
  String get landingTodayTitle => 'Gebed van vandaag';

  @override
  String get continuePraying => 'Lees verder en bid';

  @override
  String get landingShareTitle => 'Nodig anderen uit om te bidden';

  @override
  String get landingShareBody =>
      'Gebed groeit wanneer vrienden samen bidden. Deel deze campagne met iemand die met u mee wil bidden.';

  @override
  String get landingContactTitle => 'Neem contact op';

  @override
  String get landingContactBody =>
      'Vragen over deze campagne, of een tikfout gevonden in de gebedsgids? Stuur ons een bericht.';

  @override
  String get landingSideNow => 'Ook nu bezig';

  @override
  String get landingSideSoon => 'Binnenkort';

  @override
  String get storyAnonymous => 'Anoniem';

  @override
  String signedUpSince(num count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sinds $date hebben $count mensen zich aangemeld',
      one: 'Sinds $date heeft 1 persoon zich aangemeld',
    );
    return '$_temp0';
  }

  @override
  String get aboutTogetherTitle => 'Waarom we samen bidden';

  @override
  String get aboutPrayerToolsTitle => 'Waarom Prayer.Tools';

  @override
  String get aboutPrayerToolsBody =>
      'Prayer.Tools bestaat voor discipelschap door gebed. Gebed verandert de mensen en plaatsen waarvoor we bidden, en het verandert ons terwijl we bidden. We hebben gebedscampagnes gebouwd zodat iedereen die een volk, een plaats of een gebeurtenis op het hart draagt, anderen kan samenbrengen om te bidden, en hen kan helpen bidden op een manier die zowel bijbels als strategisch is.\n\nPrayer.Tools is gratis voor elke campagne. Het draait op een hemelse economie: mensen geven hun tijd, gaven en geld, zodat anderen deze middelen gratis kunnen gebruiken, zoals wij het ook om niet ontvangen hebben (Matteüs 10:8). Helpen deze middelen u om te bidden? Dan kunt u daar met een gift aan bijdragen.';

  @override
  String get betweenThanks => 'Bedankt voor uw gebed';

  @override
  String get betweenEnded => 'Deze campagne is afgelopen.';

  @override
  String get betweenCtaDefault => 'Verder';

  @override
  String betweenKeepPraying(String campaign) {
    return 'Blijf bidden met $campaign';
  }

  @override
  String betweenStillPraying(String campaign) {
    return 'U bidt nog steeds mee met $campaign.';
  }

  @override
  String get betweenGuide => 'Lees de gebedsgids';

  @override
  String get betweenResults => 'Eindresultaten';

  @override
  String betweenAgainTitle(String campaign) {
    return '$campaign gaat opnieuw van start';
  }

  @override
  String get betweenNotifyTitle =>
      'Laat het mij weten als deze campagne opnieuw van start gaat';

  @override
  String get betweenNotifyButton => 'Houd mij op de hoogte';

  @override
  String get notifyAsked =>
      'We sturen een melding naar deze telefoon wanneer de campagne opnieuw begint.';

  @override
  String get notifyAskedEmail =>
      'We sturen u een melding en een e-mail wanneer de campagne opnieuw begint.';

  @override
  String get notifyAddEmail => 'Mail mij ook';

  @override
  String notifyEmailNote(String email, String site) {
    return 'We mailen ook naar $email, en $site mag u nieuws sturen.';
  }

  @override
  String notifyEmailIntro(String site) {
    return 'We mailen u wanneer deze campagne opnieuw begint, en $site mag u nieuws sturen. Met uw e-mailadres logt u ook in, zodat uw campagnes en gebeden bewaard blijven.';
  }

  @override
  String get notifyOffline =>
      'Uw verzoek kon niet worden verzonden. Controleer uw verbinding en probeer het opnieuw.';

  @override
  String get notifyFailed =>
      'Uw verzoek kon niet worden verzonden. Probeer het later opnieuw.';

  @override
  String get openCampaign => 'Meer informatie';

  @override
  String get feedback => 'Feedback';

  @override
  String get sendFeedback => 'Feedback sturen';

  @override
  String get feedbackIntro =>
      'Een probleem gezien of een idee? Laat het het team van Prayer.Tools weten.';

  @override
  String get feedbackProblem => 'Probleem';

  @override
  String get feedbackIdea => 'Idee';

  @override
  String get feedbackProblemLabel => 'Wat ging er mis?';

  @override
  String get feedbackIdeaLabel => 'Wat is uw idee?';

  @override
  String get feedbackYourName => 'Uw naam';

  @override
  String get feedbackYourEmail => 'Uw e-mailadres (optioneel)';

  @override
  String get feedbackEmailHint => 'Zodat we u kunnen antwoorden';

  @override
  String get feedbackSend => 'Versturen';

  @override
  String get feedbackScreenshot => 'Schermafbeelding van dit scherm';

  @override
  String get feedbackIncludeScreenshot => 'Schermafbeelding meesturen';

  @override
  String get feedbackScreenshotHint => 'Van het scherm waarop u was';

  @override
  String get feedbackDetailsIncluded =>
      'Uw appversie, toesteltype en het scherm waarop u was, worden meegestuurd, zodat we het beter kunnen uitzoeken.';

  @override
  String get feedbackSent => 'Bedankt! Uw feedback is verstuurd.';

  @override
  String get feedbackOffline =>
      'Kon uw feedback niet versturen. Controleer uw verbinding en probeer het opnieuw.';

  @override
  String get feedbackTooMany =>
      'U hebt er in korte tijd meerdere verstuurd. Probeer het over een minuut opnieuw.';

  @override
  String get feedbackInvalidEmail => 'Controleer uw e-mailadres.';

  @override
  String get feedbackFailed =>
      'Kon uw feedback niet versturen. Probeer het later opnieuw.';

  @override
  String prayedMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String prayedHours(int hours) {
    return '$hours u';
  }

  @override
  String prayedHoursMinutes(int hours, int minutes) {
    return '$hours u $minutes min';
  }

  @override
  String get landingHowStep1 => 'Meld u aan om te bidden';

  @override
  String get landingHowStep2 => 'Ontvang herinneringen';

  @override
  String get landingHowStep3 => 'Neem tijd voor gebed';

  @override
  String get landingHowStep4 => 'Ontmoet God terwijl u bidt';

  @override
  String get reportCampaign => 'Deze campagne melden';

  @override
  String reportIntro(String name) {
    return 'Laat het team van Prayer.Tools weten wat er mis is met $name. Zij zoeken het uit.';
  }

  @override
  String get reportReason => 'Waarom meld je deze?';

  @override
  String get reportNotPrayer => 'Geen echte gebedscampagne';

  @override
  String get reportHarmful => 'Aanstootgevende of schadelijke inhoud';

  @override
  String get reportSpam => 'Spam of oplichting';

  @override
  String get reportOther => 'Iets anders';

  @override
  String get reportNote => 'Is er nog iets wat we moeten weten? (optioneel)';

  @override
  String get reportNoteRequired => 'Wat is er mis?';

  @override
  String get reportSend => 'Melding versturen';

  @override
  String get reportSent => 'Bedankt. Uw melding is verstuurd.';

  @override
  String get reportOffline =>
      'Kon uw melding niet versturen. Controleer uw verbinding en probeer het opnieuw.';

  @override
  String get reportFailed =>
      'Kon uw melding niet versturen. Probeer het later opnieuw.';

  @override
  String get giveToPrayerTools => 'Geven aan Prayer.Tools';

  @override
  String get privacyPolicy => 'Privacybeleid';

  @override
  String get couldNotOpenLink =>
      'Kon de pagina niet openen. Controleer uw verbinding en probeer het opnieuw.';

  @override
  String get signOut => 'Uitloggen';

  @override
  String signOutConfirm(String email) {
    return 'Uitloggen bij $email?\n\nUw campagnes, gebedstijden en gebeden blijven in uw account. Deze telefoon begint weer bij het begin, en de herinneringen stoppen totdat u weer inlogt.';
  }

  @override
  String get signOutOffline =>
      'Kon niet uitloggen. Controleer uw verbinding en probeer het opnieuw, zodat niets verloren gaat wat nog verstuurd moet worden.';

  @override
  String get signOutFailed => 'Kon niet uitloggen. Probeer het later opnieuw.';

  @override
  String get downloadMyData => 'Mijn gegevens downloaden';

  @override
  String get downloadMyDataFailed =>
      'Je gegevens konden niet worden gedownload. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get deleteMyAccount => 'Mijn account verwijderen';

  @override
  String get deleteAccountConfirmTitle => 'Je account verwijderen?';

  @override
  String get deleteAccountConfirmBody =>
      'Hiermee worden je naam, e-mailadres en herinneringen uit elke campagne verwijderd. De gebeden die je hebt gebeden tellen nog mee in de totalen van elke campagne, maar zijn niet meer aan jou gekoppeld. Dit kan niet ongedaan worden gemaakt.';

  @override
  String deleteAccountKeepsChampion(String sites) {
    return 'Je account blijft bestaan omdat je campagneleider bent van $sites.';
  }

  @override
  String get deleteAccountKeepsAdmin =>
      'Je account blijft bestaan omdat je er ook mee inlogt in de beheerapp van Prayer.Tools.';

  @override
  String get deleteAccountFailed =>
      'Je account kon niet worden verwijderd. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get accountDeleted => 'Uw gegevens zijn verwijderd.';

  @override
  String get accountDeletedKeptOperator =>
      'Uw gegevens zijn verwijderd. Uw account blijft bestaan omdat u platformbeheerder van Prayer.Tools bent.';

  @override
  String get accountDeletedKeptTeam =>
      'Uw gegevens zijn verwijderd. Uw account blijft bestaan omdat u in het team van een campagne zit. U kunt het verwijderen via uw accountpagina in de beheer-app.';

  @override
  String get accountDeletedKeptAdminSignIn =>
      'Uw gegevens zijn verwijderd. Uw account blijft bestaan omdat u er met een wachtwoord of Apple mee inlogt in de beheer-app. U kunt het verwijderen via uw accountpagina in de beheer-app.';

  @override
  String get accountDeletedKeptRecords =>
      'Uw gegevens zijn verwijderd. Uw account blijft bestaan omdat gegevens die u in het team van een campagne hebt aangemaakt er nog naar verwijzen.';

  @override
  String timeThereAndHere(String time, String place, String localTime) {
    return '$time in $place · $localTime hier';
  }

  @override
  String get prayerTimesEnded => 'Uw gebedstijden zijn afgelopen';

  @override
  String get signUpForMore => 'Meld u aan voor meer gebedstijden';

  @override
  String get leaveThisCampaign => 'Deze campagne verlaten';

  @override
  String renewTitle(String name) {
    return 'Blijven bidden voor $name?';
  }

  @override
  String get renewBody =>
      'Uw gebedstijden zijn afgelopen. Meld u aan voor meer om te blijven bidden, of verlaat de campagne. Wat u hebt gebeden, blijft bewaard bij uw eerdere campagnes.';

  @override
  String get renewNotificationBody =>
      'Uw gebedstijden zijn afgelopen. Meld u aan voor meer, of verlaat de campagne.';

  @override
  String leftCampaign(String name) {
    return 'U hebt $name verlaten.';
  }

  @override
  String get switchCampaign => 'Kies een campagne om voor te bidden';

  @override
  String sharePromptBody(String name) {
    return 'Bedankt dat u bidt voor $name. Wie zou er nog met u mee kunnen bidden? Nodig hen uit om mee te doen.';
  }

  @override
  String get statsTitle => 'Gebed tot nu toe';

  @override
  String get statsPeople => 'Mensen die toegezegd hebben te bidden';

  @override
  String get statsSignedUpTotal => 'Aangemeld sinds de start';

  @override
  String get statsCommitments => 'Gebedstijden';

  @override
  String get statsPrayers => 'Gebeden';

  @override
  String get statsMinutes => 'Tijd in gebed';

  @override
  String get statsTimeCommitted => 'Toegezegde tijd';

  @override
  String get statsGroupPrayers => 'In groepen gebeden';

  @override
  String get statsPrayingNow => 'Nu in gebed';

  @override
  String get storyTitle => 'Deel een verhaal of feedback';

  @override
  String storyIntro(String site) {
    return 'Heeft God gebed verhoord, of gebeurt er iets wat u wilt delen? Vertel het aan het team achter $site.';
  }

  @override
  String get storyLabel => 'Uw verhaal';

  @override
  String get storyPermissions => 'Hoe mag uw verhaal gebruikt worden?';

  @override
  String get storyMayPublish => 'Deze campagne mag dit verhaal publiceren';

  @override
  String get storyMayPlatform =>
      'Prayer.Tools mag dit verhaal gebruiken in zijn communicatie';

  @override
  String get storyNameChoice => 'Als het gedeeld wordt';

  @override
  String get storyKeepAnonymous => 'Houd mij anoniem';

  @override
  String get storyUseName => 'Gebruik mijn naam';

  @override
  String get storySend => 'Verhaal versturen';

  @override
  String get storyDone => 'Bedankt voor het delen van uw verhaal!';

  @override
  String contactIntro(String site) {
    return 'Schrijf naar het team achter $site. Zij antwoorden per e-mail.';
  }

  @override
  String get contactMessage => 'Bericht';

  @override
  String get contactSend => 'Bericht versturen';

  @override
  String get contactDone =>
      'Dank u! Uw bericht is verstuurd. Het team antwoordt per e-mail.';

  @override
  String get signupContactInfo => 'Contactgegevens';

  @override
  String get signupFirstName => 'Voornaam';

  @override
  String get signupWithApple => 'Aanmelden met Apple';

  @override
  String get signupWithGoogle => 'Aanmelden met Google';

  @override
  String get signupConsentTitle => 'Blijf op de hoogte (optioneel)';

  @override
  String consentSiteUpdates(String site) {
    return 'Stuur mij nieuws van $site';
  }

  @override
  String get consentPlatformNews =>
      'Ontvang nieuws van Prayer.Tools en af en toe communicatie van GospelAmbition.org';

  @override
  String get requiredQuestions => 'Beantwoord de verplichte vragen.';

  @override
  String get questionRequired => 'Verplicht';

  @override
  String get chooseOption => 'Kies…';

  @override
  String get optionalHint => 'Optioneel';

  @override
  String get commitmentTitle => 'Gebedstoezegging';

  @override
  String get whenWillYouPray => 'Wanneer gaat u bidden?';

  @override
  String get howLongWillYouPray => 'Hoe lang gaat u bidden?';

  @override
  String get howOften => 'Hoe vaak?';

  @override
  String get dailyOption => 'Dagelijks';

  @override
  String get datesOption => 'Kies data en tijden';

  @override
  String stepOf(String step, String total) {
    return 'Stap $step van $total';
  }

  @override
  String get pickSlots => 'Kies specifieke data in de gebedskalender';

  @override
  String get pickTime => 'Tijd';

  @override
  String get pickDate => 'Datum';

  @override
  String get timeOfDay => 'Moment van de dag';

  @override
  String get overnight => 'Nacht';

  @override
  String get morning => 'Ochtend';

  @override
  String get afternoon => 'Middag';

  @override
  String get evening => 'Avond';

  @override
  String get slotOpen => 'Nog iemand nodig';

  @override
  String get slotCovered => 'Gedekt';

  @override
  String get slotSelected => 'Uw keuze';

  @override
  String get slotCountKey => 'Aangemelde personen';

  @override
  String get noUpcomingTimes =>
      'Er zijn geen komende gebedstijden beschikbaar.';

  @override
  String get pickedTimes => 'Tijden die u in de kalender hebt gekozen';

  @override
  String get prayerSchedule => 'Uw gebedsrooster';

  @override
  String timesShownIn(String tz) {
    return 'Tijden in $tz';
  }

  @override
  String peopleInSlot(String n) {
    return '$n mensen bidden';
  }

  @override
  String get todayLabel => 'vandaag';

  @override
  String get statsTab => 'Statistieken';

  @override
  String get seeTheStats => 'Bekijk de statistieken';

  @override
  String get shareYourStory => 'Deel je verhaal';

  @override
  String reportSignedInEmail(String email) {
    return 'Als we moeten antwoorden, schrijven we naar $email.';
  }

  @override
  String get reportConfidential =>
      'Alleen het team van Prayer.Tools ziet je melding en e-mailadres. De organisatoren van de campagne zien ze niet. Als we meldingen voor iets anders gebruiken, verwijderen we eerst je gegevens.';

  @override
  String get signUpWithEmail => 'Aanmelden met e-mail';

  @override
  String get signupStepBody =>
      'Meld je aan om je campagnes op elke telefoon te houden en van het team te horen. Je kunt dit ook overslaan.';

  @override
  String get campaignUnsubscribed => 'Afgemeld';

  @override
  String get rejoinCampaign => 'Opnieuw beginnen';

  @override
  String get prayerTimePaused => 'Gepauzeerd';

  @override
  String get pausePrayerTime => 'Deze gebedstijd pauzeren';

  @override
  String get resumePrayerTime => 'Deze gebedstijd hervatten';

  @override
  String get stopPrayerTime => 'Deze gebedstijd stoppen';

  @override
  String get prayerTimePausedNote =>
      'Gepauzeerd: geen herinneringen op deze telefoon of per e-mail totdat u hem hervat.';

  @override
  String get phoneRemindersOn => 'Herinneringen op deze telefoon: aan';

  @override
  String get phoneRemindersOff => 'Herinneringen op deze telefoon: uit';

  @override
  String get emailRemindersOn => 'Herinneringen per e-mail: aan';

  @override
  String get emailRemindersOff => 'Herinneringen per e-mail: uit';

  @override
  String get changeNotifications => 'Meldingen wijzigen';

  @override
  String get appNotificationsOff =>
      'Meldingen staan uit in deze app, dus uw gebedsherinneringen verschijnen niet.';

  @override
  String get turnOn => 'Aanzetten';

  @override
  String get notificationsOnThisPhone => 'Meldingen op deze telefoon';

  @override
  String get prayerRemindersOnThisPhone => 'Gebedsherinneringen en berichten';

  @override
  String get prayerRemindersOnThisPhoneHelp =>
      'Herinneringen op uw gebedstijden en berichten van de campagnes die u volgt. Pauzeer een gebedstijd om alleen de herinneringen daarvan te stoppen.';

  @override
  String get campaignEmailsHeading => 'Welke campagnes u e-mailen';

  @override
  String get campaignEmailsAll => 'Alle campagnes';

  @override
  String get campaignEmailsNone =>
      'Zodra u een campagne volgt, kunt u hier kiezen of die u e-mailt.';

  @override
  String get campaignEmailsAddEmail =>
      'Log in met uw e-mailadres om gebedsherinneringen ook per e-mail te krijgen.';

  @override
  String get addToCalendar => 'Aan agenda toevoegen';

  @override
  String get calendarUnavailable => 'Je agenda kon niet worden geopend.';

  @override
  String get nameSaved => 'Je naam is opgeslagen.';

  @override
  String get changeEmail => 'E-mail wijzigen';

  @override
  String get newEmailAddress => 'Nieuw e-mailadres';

  @override
  String changeEmailConfirmFirst(String email) {
    return 'Bevestig eerst dat jij het bent: voer de 6-cijferige code in die we naar $email hebben gestuurd.';
  }

  @override
  String emailChanged(String email) {
    return 'Je e-mailadres is nu $email.';
  }

  @override
  String get accountEmailInAdmin =>
      'Het e-mailadres van dit account wijzig je in de beheerapp.';

  @override
  String get openMyPrayerOnWeb => '“Mijn gebed” openen op het web';

  @override
  String get couldNotSend =>
      'Kon niet worden verzonden. Probeer het later opnieuw.';

  @override
  String get couldNotSendOffline =>
      'Kon niet worden verzonden. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get couldNotLoadTimes =>
      'De gebedstijden konden niet worden geladen. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get signedUpTitle => 'U bent aangemeld';

  @override
  String get signedUpThanks => 'Bedankt dat u met ons meebidt!';

  @override
  String calendarFromPrayerTimes(String screen) {
    return 'Open een datum in ‘$screen’ om die aan uw agenda toe te voegen.';
  }
}
