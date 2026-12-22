// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_strings.dart';

// ignore_for_file: type=lint

/// The translations for Romanian Moldavian Moldovan (`ro`).
class AppStringsRo extends AppStrings {
  AppStringsRo([String locale = 'ro']) : super(locale);

  @override
  String get appName => 'Prayer.Tools';

  @override
  String get home => 'Acasă';

  @override
  String get pray => 'Rugăciune';

  @override
  String get campaigns => 'Campanii';

  @override
  String nCampaigns(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de campanii',
      few: '$count campanii',
      one: '$count campanie',
      zero: 'Nicio campanie',
    );
    return '$_temp0';
  }

  @override
  String get searchCampaigns => 'Căutați campanii';

  @override
  String get prayerTimes => 'Ore de rugăciune';

  @override
  String get yourPrayerTimes => 'Orele dumneavoastră de rugăciune';

  @override
  String get settings => 'Setări';

  @override
  String get accountSection => 'Cont';

  @override
  String get signInIntro =>
      'Autentificați-vă ca să aveți campaniile și rugăciunile pe orice telefon și pe prayer.tools.';

  @override
  String get signInWithGoogle => 'Conectați-vă cu Google';

  @override
  String get signInWithApple => 'Conectați-vă cu Apple';

  @override
  String get signInWithEmail => 'Conectare cu e-mail';

  @override
  String get signIn => 'Conectare';

  @override
  String get emailAddress => 'Adresă de e-mail';

  @override
  String get emailSendCode => 'Trimiteți-mi un cod';

  @override
  String emailCodeSent(String email) {
    return 'Am trimis un cod de 6 cifre la $email. Introduceți-l aici.';
  }

  @override
  String get emailCodeLabel => 'Cod de 6 cifre';

  @override
  String get emailCodeWrong =>
      'Codul este greșit sau a expirat. Verificați-l sau cereți altul.';

  @override
  String get emailCodeTooMany =>
      'Prea multe încercări. Așteptați puțin și încercați din nou.';

  @override
  String emailCodeTooManyWait(String wait) {
    return 'Prea multe încercări. Încercați din nou peste $wait.';
  }

  @override
  String get emailResendCode => 'Trimiteți alt cod';

  @override
  String emailResendCodeIn(String time) {
    return 'Trimiteți alt cod ($time)';
  }

  @override
  String get emailUseAnother => 'Folosiți alt e-mail';

  @override
  String get signInNamedNote =>
      'Campaniile pe care le urmăriți vor vedea numele și e-mailul dumneavoastră.';

  @override
  String signedInAs(String email) {
    return 'Autentificat ca $email';
  }

  @override
  String get signInFailed => 'Autentificarea nu a reușit. Încercați din nou.';

  @override
  String get signInOffline =>
      'Autentificarea nu a fost posibilă. Verificați conexiunea și încercați din nou.';

  @override
  String get signInConfirmOnWeb =>
      'Acest cont trebuie mai întâi confirmat pe site. Autentificați-vă acolo cu același cont Google sau Apple, apoi încercați din nou aici.';

  @override
  String get combinedTimesIntro =>
      'Pe site aveai altă oră de rugăciune pentru o campanie prin care te rogi zi de zi. Acolo fiecare are o singură oră, așa că am păstrat-o pe cea cu care ajunseseși mai departe.';

  @override
  String combinedTimeLine(String campaign, String time) {
    return '$campaign: acum te rogi la ora $time';
  }

  @override
  String get combinedTimesChange => 'Schimbă ora';

  @override
  String get openWebsite => 'Deschideți site-ul';

  @override
  String get language => 'Limbă';

  @override
  String get retry => 'Încercați din nou';

  @override
  String get couldNotLoadCampaignsMessage =>
      'Campaniile nu au putut fi încărcate.';

  @override
  String get selectCampaign => 'Alegeți o campanie';

  @override
  String get deselect => 'Deselectați';

  @override
  String get campaign => 'Campanie';

  @override
  String get couldNotLoadCampaignDetailsMessage =>
      'Detaliile campaniei nu au putut fi încărcate.';

  @override
  String get share => 'Distribuiți';

  @override
  String get search => 'Căutare';

  @override
  String get appearance => 'Aspect';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Luminos';

  @override
  String get themeDark => 'Întunecat';

  @override
  String get campaignsTab => 'Campanii';

  @override
  String get pauseAndPray => 'Opriți-vă și rugați-vă';

  @override
  String get select => 'Selectați';

  @override
  String get selected => 'Selectat';

  @override
  String get yes => 'Da';

  @override
  String get no => 'Nu';

  @override
  String get partial => 'Parțial';

  @override
  String get status => 'Stare';

  @override
  String get amen => 'Amin';

  @override
  String get timerStart => 'Porniți cronometrul de rugăciune';

  @override
  String get timerPause => 'Puneți pe pauză cronometrul de rugăciune';

  @override
  String get timerRestart => 'Reporniți cronometrul de rugăciune';

  @override
  String get timerLength => 'Alegeți cât timp să vă rugați';

  @override
  String get timerDone => 'Gata';

  @override
  String timerMin(int n) {
    return '$n min';
  }

  @override
  String get timerSound => 'Semnal sonor la final';

  @override
  String get timerNotificationBody => 'Timpul tău de rugăciune s-a încheiat.';

  @override
  String get groupQuestion => 'Vă rugați în grup?';

  @override
  String get groupTellUs => 'Spuneți-ne câți sunteți';

  @override
  String get groupCount =>
      'Câte persoane s-au rugat împreună (inclusiv dumneavoastră)?';

  @override
  String get groupSubmit => 'Trimiteți';

  @override
  String get groupThanks =>
      'Mulțumim! Rugăciunile grupului dumneavoastră au fost numărate.';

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

    return 'Introdu un număr de la $minString la $maxString.';
  }

  @override
  String get noCampaignSelected =>
      'Alegeți o campanie pentru a începe să vă rugați.';

  @override
  String get couldNotLoadPrayerContent => 'Rugăciunea nu a putut fi încărcată.';

  @override
  String get noPrayerContentAvailable =>
      'Nu există o rugăciune pentru această zi.';

  @override
  String get prayerThankYouTitle => 'Vă mulțumim că v-ați rugat';

  @override
  String get prayedToday => 'V-ați rugat astăzi';

  @override
  String get pictureCreditLabel => 'Sursa foto';

  @override
  String get clearSearchLabel => 'Ștergeți căutarea';

  @override
  String get forwardLabel => 'Înainte';

  @override
  String get prayerRecordedAnnouncement => 'Rugăciune înregistrată';

  @override
  String prayingWithYou(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de persoane se roagă acum',
      few: '$count persoane se roagă acum',
      one: '$count persoană se roagă acum',
    );
    return '$_temp0';
  }

  @override
  String get newPrayerTime => 'Oră nouă de rugăciune';

  @override
  String get editPrayerTime => 'Modificați ora de rugăciune';

  @override
  String signUpToPray(String name) {
    return 'Când vă veți ruga pentru $name?';
  }

  @override
  String prayerTimeNumber(int n) {
    return 'Ora de rugăciune $n';
  }

  @override
  String get addAnotherTime => 'Adăugați încă o oră';

  @override
  String get removeThisTime => 'Eliminați această oră';

  @override
  String get timezone => 'Fus orar';

  @override
  String get save => 'Salvați';

  @override
  String get time => 'Ora';

  @override
  String get daysOfWeek => 'Zilele săptămânii';

  @override
  String get everyDay => 'În fiecare zi';

  @override
  String get noDaysSelected => 'Nicio zi aleasă';

  @override
  String get changeNotSaved =>
      'O modificare nu a putut fi salvată pe Prayer.Tools, așa că a fost anulată.';

  @override
  String get prayerTimeNotSavedEnded =>
      'Această campanie s-a încheiat, așa că ora de rugăciune nu a fost salvată.';

  @override
  String get prayerTimeNotSavedLimit =>
      'O campanie poate avea cel mult 24 de ore de rugăciune, așa că aceasta nu a fost salvată.';

  @override
  String get prayerTimeLimitReached =>
      'Această campanie are deja 24 de ore de rugăciune, numărul maxim.';

  @override
  String get prayerTimeSaved => 'Ora de rugăciune a fost salvată.';

  @override
  String monthlyOnDay(int day) {
    String _temp0 = intl.Intl.pluralLogic(
      day,
      locale: localeName,
      other: 'Pe $day a fiecărei luni',
      one: 'Pe 1 a fiecărei luni',
    );
    return '$_temp0';
  }

  @override
  String monthlyOnWeekday(String weekday) {
    return 'Prima $weekday din fiecare lună';
  }

  @override
  String get onChosenDates => 'În datele alese';

  @override
  String get dayOfMonth => 'Ziua din lună';

  @override
  String get prayerLength => 'Cât timp';

  @override
  String minutesLabel(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes de minute',
      few: '$minutes minute',
      one: '$minutes minut',
    );
    return '$_temp0';
  }

  @override
  String get reminderNotificationTitle => 'E timpul pentru rugăciune';

  @override
  String get reminderNotificationBody =>
      'Deschideți Prayer.Tools pentru a începe rugăciunea de astăzi.';

  @override
  String get notifications => 'Notificări';

  @override
  String get notificationsDisabledStatus =>
      'Notificările sunt dezactivate, așa că mementourile de rugăciune nu vor apărea.';

  @override
  String get notificationsHowToEnable =>
      'Atingeți mai jos pentru a deschide setările, apoi permiteți notificările pentru Prayer.Tools.';

  @override
  String get exactAlarmsDisabledStatus =>
      'Alarmele exacte nu sunt permise pentru Prayer.Tools, așa că mementourile de rugăciune pot întârzia câteva minute.';

  @override
  String get allowExactAlarms => 'Permiteți alarmele exacte';

  @override
  String get exactAlarmsPromptBody =>
      'Pentru ca mementourile de rugăciune să sosească exact la timp, permiteți ca Prayer.Tools să folosească alarme exacte.';

  @override
  String get allow => 'Permiteți';

  @override
  String get notNow => 'Nu acum';

  @override
  String get enableNotifications => 'Activați notificările';

  @override
  String get openSettings => 'Deschideți setările';

  @override
  String get wizardWelcomeTitle => 'Bun venit la Prayer.Tools';

  @override
  String get wizardWelcomeBody =>
      'Prayer.Tools vă ajută să vă alăturați campaniilor de rugăciune pentru locuri și popoare. Vă vom ajuta să alegeți o campanie și o oră de rugăciune.';

  @override
  String get wizardGetStarted => 'Să începem';

  @override
  String get wizardChooseCampaignTitle => 'Alegeți o campanie';

  @override
  String wizardConfirmCampaignTitle(String name) {
    return 'Vă rugați pentru $name?';
  }

  @override
  String get wizardConfirmCampaignBody =>
      'Vă vom arăta rugăciunile acestei campanii. Apoi alegeți când vă veți ruga. Puteți schimba acest lucru mai târziu.';

  @override
  String get wizardPrayerTimeTitle => 'Alegeți o oră de rugăciune';

  @override
  String wizardPrayerTimeBody(String name) {
    return 'Când vă veți ruga pentru $name? Vă putem aminti pe acest telefon.';
  }

  @override
  String get back => 'Înapoi';

  @override
  String get continueLabel => 'Continuați';

  @override
  String get skip => 'Omiteți';

  @override
  String get enableNotificationsPromptBody =>
      'Activați notificările pentru a primi aceste noutăți și pe telefon.';

  @override
  String get enableNotificationsButton => 'Activați notificările';

  @override
  String get signUp => 'Înscrieți-vă';

  @override
  String shareMessage(String name) {
    return 'Rugați-vă cu mine pentru $name — descărcați aplicația Prayer.Tools:';
  }

  @override
  String get shareLink => 'Distribuiți linkul';

  @override
  String scanToPray(String name) {
    return 'Scanați pentru a descărca aplicația și a vă ruga pentru $name';
  }

  @override
  String appVersion(String version) {
    return 'Versiunea $version';
  }

  @override
  String get previousDay => 'Ziua anterioară';

  @override
  String get nextDay => 'Ziua următoare';

  @override
  String get pressBackAgainToExit => 'Apăsați din nou Înapoi pentru a ieși';

  @override
  String get cancel => 'Anulați';

  @override
  String get chooseCampaign => 'Alegeți o campanie';

  @override
  String get addAnotherCampaign => 'Adăugați încă o campanie';

  @override
  String get moreActions => 'Mai multe acțiuni';

  @override
  String campaignEndedTitle(String name) {
    return '$name s-a încheiat';
  }

  @override
  String get campaignEndedThanks =>
      'Vă mulțumim că v-ați rugat. Fiecare rugăciune pe care ați înălțat-o pentru această campanie a fost auzită.';

  @override
  String prayersCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de rugăciuni',
      few: '$count rugăciuni',
      one: '$count rugăciune',
    );
    return '$_temp0';
  }

  @override
  String get seeHowItWent => 'Vedeți cum a fost';

  @override
  String get clearFromHome => 'Eliminați din Acasă';

  @override
  String get pastCampaigns => 'Campanii anterioare';

  @override
  String get noPastCampaigns =>
      'Campaniile pentru care v-ați rugat apar aici după ce se încheie sau după ce le părăsiți.';

  @override
  String get showAsGrid => 'Afișați ca grilă';

  @override
  String get showAsCarousel => 'Afișați ca carusel';

  @override
  String removeCampaignTitle(String name) {
    return 'Opriți rugăciunea pentru $name?';
  }

  @override
  String get removeCampaignBody =>
      'Campania va fi eliminată de pe ecranul principal. O puteți adăuga din nou oricând.';

  @override
  String lastPrayerTimeIntro(String name) {
    return 'Aceasta este ultima dumneavoastră oră de rugăciune pentru $name.';
  }

  @override
  String removeCampaignPrayerTimes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cele $count de ore de rugăciune ale ei vor fi șterse.',
      few: 'Cele $count ore de rugăciune ale ei vor fi șterse.',
      one: 'Ora ei de rugăciune va fi ștearsă.',
    );
    return '$_temp0';
  }

  @override
  String get stopPraying => 'Opriți rugăciunea';

  @override
  String get noPrayerTimesYet => 'Încă nu aveți ore de rugăciune';

  @override
  String get reminderCampaign => 'Campanie';

  @override
  String get sortEarliestFirst => 'Cele mai devreme întâi';

  @override
  String get sortByCampaign => 'După campanie';

  @override
  String get noCampaignsForPrayerTime =>
      'Alegeți o campanie pentru a vă înscrie la o oră de rugăciune.';

  @override
  String reminderNotificationBodyForGroup(String name) {
    return 'Deschideți Prayer.Tools pentru a vă ruga pentru $name.';
  }

  @override
  String prayForNextGroup(String name) {
    return 'Rugați-vă pentru $name';
  }

  @override
  String get map => 'Hartă';

  @override
  String get filters => 'Filtre';

  @override
  String get allLanguages => 'Toate limbile';

  @override
  String get allStatuses => 'Toate stările';

  @override
  String nSelected(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Selectate: $count',
      one: '1 selectat',
      zero: 'Nimic selectat',
    );
    return '$_temp0';
  }

  @override
  String get clear => 'Ștergeți';

  @override
  String get done => 'Gata';

  @override
  String get clearFilters => 'Ștergeți filtrele';

  @override
  String get chooseDay => 'Alegeți o zi';

  @override
  String dayNumber(int day) {
    return 'Ziua $day';
  }

  @override
  String dayOfTotal(int day, int total) {
    return 'Ziua $day din $total';
  }

  @override
  String dayLocked(int day) {
    return 'Ziua $day, încă nedeschisă';
  }

  @override
  String dayPrayed(int day) {
    return 'Ziua $day, v-ați rugat';
  }

  @override
  String get startsTomorrow => 'Începe mâine';

  @override
  String startsInDays(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Începe peste $days de zile',
      few: 'Începe peste $days zile',
    );
    return '$_temp0';
  }

  @override
  String get campaignNotStartedTitle => 'Această campanie nu a început încă';

  @override
  String campaignNotStartedTomorrow(String date) {
    return 'Începe pe $date, mâine. Prima ei rugăciune va fi aici în acea zi.';
  }

  @override
  String campaignNotStartedBody(String date, num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'peste $days de zile',
      few: 'peste $days zile',
    );
    return 'Începe pe $date, $_temp0. Prima ei rugăciune va fi aici în acea zi.';
  }

  @override
  String get campaignNotStartedBodyUndated =>
      'Prima ei rugăciune va fi aici în ziua în care începe.';

  @override
  String get seeCampaignDetails => 'Vedeți campania';

  @override
  String campaignEndedNote(String date) {
    return 'Această campanie s-a încheiat pe $date. Puteți citi în continuare rugăciunile ei.';
  }

  @override
  String get campaignEndedNoteUndated =>
      'Această campanie s-a încheiat. Puteți citi în continuare rugăciunile ei.';

  @override
  String get campaignFinishedNote =>
      'V-ați rugat în fiecare zi a acestei campanii. Puteți citi din nou rugăciunile aici.';

  @override
  String get details => 'Detalii';

  @override
  String get landingTab => 'Campanie';

  @override
  String get aboutTab => 'Despre';

  @override
  String get campaignType => 'Tip';

  @override
  String get allTypes => 'Toate tipurile';

  @override
  String get templateRamadan => 'Ramadan';

  @override
  String get templateCrisis => 'Criză';

  @override
  String get templateOngoing => 'Permanentă';

  @override
  String get templateOther => 'Altele';

  @override
  String get stateUpcoming => 'În curând';

  @override
  String get stateActive => 'În desfășurare';

  @override
  String get stateEnded => 'Încheiată';

  @override
  String get campaignFinished => 'Terminată';

  @override
  String get campaignUnavailable => 'Nu mai este disponibilă';

  @override
  String get removeCampaign => 'Eliminați';

  @override
  String get prayerLanguage => 'Limbă';

  @override
  String get prayerLanguageHint =>
      'Limba în care sunt afișate aplicația și rugăciunile. O campanie căreia i-ați setat o limbă proprie o păstrează.';

  @override
  String get sameAsApp => 'La fel ca aplicația';

  @override
  String get sortBy => 'Sortați după';

  @override
  String get sortStartingSoonest => 'Cele care încep primele';

  @override
  String get sortFurthestFromGoal => 'Cele mai departe de obiectiv';

  @override
  String get sortAlphabetical => 'A–Z';

  @override
  String startsOn(String date) {
    return 'Începe pe $date';
  }

  @override
  String endedOn(String date) {
    return 'S-a încheiat pe $date';
  }

  @override
  String liveUntil(String date) {
    return 'În desfășurare · până pe $date';
  }

  @override
  String get liveNow => 'În desfășurare';

  @override
  String get startAnyDay => 'Începeți în orice zi';

  @override
  String progressPeople(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Persoane angajate să se roage: $n',
      one: '$n persoană s-a angajat să se roage',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleUpcoming(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Persoane înscrise: $n',
      one: '$n persoană înscrisă',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleEnded(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Persoane care s-au rugat: $n',
      one: '$n persoană s-a rugat',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleTarget(String n, String target) {
    return 'Persoane angajate să se roage: $n din $target';
  }

  @override
  String progressPeopleTargetUpcoming(String n, String target) {
    return 'Persoane înscrise: $n din $target';
  }

  @override
  String progressPeopleTargetEnded(String n, String target) {
    return 'Persoane care s-au rugat: $n din $target';
  }

  @override
  String progressPrayerTime(String minutes, String target) {
    return '$minutes din $target de rugăciune în fiecare zi';
  }

  @override
  String progressCoverage(String percent) {
    return '$percent% din timp acoperit cu rugăciune';
  }

  @override
  String weekNumber(String n) {
    return 'Săptămâna $n';
  }

  @override
  String weekOfTotal(String n, String total) {
    return 'Săptămâna $n din $total';
  }

  @override
  String monthNumber(String n) {
    return 'Luna $n';
  }

  @override
  String monthOfTotal(String n, String total) {
    return 'Luna $n din $total';
  }

  @override
  String daysLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zile rămase: $n',
      one: '$n zi rămasă',
    );
    return '$_temp0';
  }

  @override
  String weeksLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Săptămâni rămase: $n',
      one: '$n săptămână rămasă',
    );
    return '$_temp0';
  }

  @override
  String monthsLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Luni rămase: $n',
      one: '$n lună rămasă',
    );
    return '$_temp0';
  }

  @override
  String get lastDay => 'Ultima zi';

  @override
  String get lastWeek => 'Ultima săptămână';

  @override
  String get lastMonth => 'Ultima lună';

  @override
  String sinceDate(String date) {
    return 'Din $date';
  }

  @override
  String peoplePrayingNow(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Persoane care se roagă acum: $n',
      one: '$n persoană se roagă acum',
    );
    return '$_temp0';
  }

  @override
  String get landingGoalTitle => 'Progresul nostru';

  @override
  String get landingWhyTitle => 'De ce ne rugăm';

  @override
  String get landingAboutTitle => 'Despre această campanie';

  @override
  String get landingAboutTitleRamadan => 'Despre Ramadan';

  @override
  String get landingStoriesTitle => 'Povești';

  @override
  String get landingHowTitle => 'Cum funcționează';

  @override
  String get landingSignupTitle => 'Înscrieți-vă pentru rugăciune';

  @override
  String get landingSignupIntro =>
      'Alegeți o oră de rugăciune și primiți mementouri.';

  @override
  String get landingTodayTitle => 'Rugăciunea de astăzi';

  @override
  String get continuePraying => 'Citiți mai departe și rugați-vă';

  @override
  String get landingShareTitle => 'Invitați-i și pe alții să se roage';

  @override
  String get landingShareBody =>
      'Rugăciunea crește când prietenii se roagă împreună. Trimiteți această campanie cuiva care vi s-ar alătura.';

  @override
  String get landingContactTitle => 'Contactați-ne';

  @override
  String get landingContactBody =>
      'Aveți întrebări despre această campanie sau ați găsit o greșeală în ghidul de rugăciune? Trimiteți-ne un mesaj.';

  @override
  String get landingSideNow => 'În desfășurare acum';

  @override
  String get landingSideSoon => 'În curând';

  @override
  String get storyAnonymous => 'Anonim';

  @override
  String signedUpSince(num count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de persoane s-au înscris din $date',
      few: '$count persoane s-au înscris din $date',
      one: '$count persoană s-a înscris din $date',
    );
    return '$_temp0';
  }

  @override
  String get aboutTogetherTitle => 'De ce ne rugăm împreună';

  @override
  String get aboutPrayerToolsTitle => 'De ce Prayer.Tools';

  @override
  String get aboutPrayerToolsBody =>
      'Prayer.Tools există pentru ucenicie prin rugăciune. Rugăciunea îi schimbă pe oamenii și locurile pentru care ne rugăm și ne schimbă și pe noi în timp ce ne rugăm. Am creat campaniile de rugăciune pentru ca oricine poartă pe inimă un popor, un loc sau un eveniment să-i poată aduna pe alții la rugăciune și să-i ajute să se roage într-un mod biblic și strategic.\n\nPrayer.Tools este gratuit pentru fiecare campanie. Funcționează după o economie cerească: oamenii își dăruiesc timpul, priceperea și banii pentru ca alții să poată folosi aceste instrumente fără plată, așa cum și noi am primit fără plată (Matei 10:8). Dacă aceste instrumente vă ajută să vă rugați, puteți lua parte la această lucrare prin dăruire.';

  @override
  String get betweenThanks => 'Vă mulțumim că v-ați rugat';

  @override
  String get betweenEnded => 'Această campanie s-a încheiat.';

  @override
  String get betweenCtaDefault => 'Continuați';

  @override
  String betweenKeepPraying(String campaign) {
    return 'Continuați să vă rugați cu $campaign';
  }

  @override
  String betweenStillPraying(String campaign) {
    return 'Încă vă rugați cu $campaign.';
  }

  @override
  String get betweenGuide => 'Citiți ghidul de rugăciune';

  @override
  String get betweenResults => 'Rezultate finale';

  @override
  String betweenAgainTitle(String campaign) {
    return '$campaign are loc din nou';
  }

  @override
  String get betweenNotifyTitle =>
      'Anunțați-mă când această campanie are loc din nou';

  @override
  String get betweenNotifyButton => 'Anunțați-mă';

  @override
  String get notifyAsked =>
      'Vom trimite o notificare pe acest telefon când va avea loc din nou.';

  @override
  String get notifyAskedEmail =>
      'Vă vom trimite o notificare și un e-mail când va avea loc din nou.';

  @override
  String get notifyAddEmail => 'Anunțați-mă și prin e-mail';

  @override
  String notifyEmailNote(String email, String site) {
    return 'Vom scrie și la $email, iar $site vă poate trimite noutăți.';
  }

  @override
  String notifyEmailIntro(String site) {
    return 'Vă vom scrie când această campanie va avea loc din nou, iar $site vă poate trimite noutăți. E-mailul vă și conectează, ca să vă păstrați campaniile și rugăciunile.';
  }

  @override
  String get notifyOffline =>
      'Cererea nu a putut fi trimisă. Verificați conexiunea și încercați din nou.';

  @override
  String get notifyFailed =>
      'Cererea nu a putut fi trimisă. Încercați din nou mai târziu.';

  @override
  String get openCampaign => 'Aflați mai multe';

  @override
  String get feedback => 'Feedback';

  @override
  String get sendFeedback => 'Trimiteți feedback';

  @override
  String get feedbackIntro =>
      'Ați observat o problemă sau aveți o idee? Spuneți-le echipei Prayer.Tools.';

  @override
  String get feedbackProblem => 'Problemă';

  @override
  String get feedbackIdea => 'Idee';

  @override
  String get feedbackProblemLabel => 'Ce nu a funcționat?';

  @override
  String get feedbackIdeaLabel => 'Care este ideea dumneavoastră?';

  @override
  String get feedbackYourName => 'Numele dumneavoastră';

  @override
  String get feedbackYourEmail => 'E-mailul dumneavoastră (opțional)';

  @override
  String get feedbackEmailHint => 'Ca să vă putem răspunde';

  @override
  String get feedbackSend => 'Trimiteți';

  @override
  String get feedbackScreenshot => 'Captură a acestui ecran';

  @override
  String get feedbackIncludeScreenshot => 'Includeți o captură de ecran';

  @override
  String get feedbackScreenshotHint => 'A ecranului pe care erați';

  @override
  String get feedbackDetailsIncluded =>
      'Versiunea aplicației, modelul dispozitivului și ecranul pe care erați sunt trimise împreună cu mesajul, ca să ne ajute să analizăm situația.';

  @override
  String get feedbackSent =>
      'Mulțumim! Feedbackul dumneavoastră a fost trimis.';

  @override
  String get feedbackOffline =>
      'Feedbackul nu a putut fi trimis. Verificați conexiunea și încercați din nou.';

  @override
  String get feedbackTooMany =>
      'Ați trimis mai multe mesaje într-un timp scurt. Încercați din nou peste un minut.';

  @override
  String get feedbackInvalidEmail => 'Verificați adresa de e-mail.';

  @override
  String get feedbackFailed =>
      'Feedbackul nu a putut fi trimis. Încercați din nou mai târziu.';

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
  String get landingHowStep1 => 'Înscrieți-vă pentru rugăciune';

  @override
  String get landingHowStep2 => 'Primiți mementouri';

  @override
  String get landingHowStep3 => 'Petreceți timp în rugăciune';

  @override
  String get landingHowStep4 => 'Întâlniți-L pe Dumnezeu în rugăciune';

  @override
  String get reportCampaign => 'Raportați această campanie';

  @override
  String reportIntro(String name) {
    return 'Spuneți-le echipei Prayer.Tools ce nu este în regulă cu $name. Vor analiza situația.';
  }

  @override
  String get reportReason => 'De ce o raportezi?';

  @override
  String get reportNotPrayer => 'Nu este o campanie de rugăciune reală';

  @override
  String get reportHarmful => 'Conținut ofensator sau dăunător';

  @override
  String get reportSpam => 'Spam sau înșelătorie';

  @override
  String get reportOther => 'Altceva';

  @override
  String get reportNote => 'Mai este ceva ce ar trebui să știm? (opțional)';

  @override
  String get reportNoteRequired => 'Ce nu este în regulă?';

  @override
  String get reportSend => 'Trimiteți raportul';

  @override
  String get reportSent => 'Vă mulțumim. Raportul a fost trimis.';

  @override
  String get reportOffline =>
      'Raportul nu a putut fi trimis. Verificați conexiunea și încercați din nou.';

  @override
  String get reportFailed =>
      'Raportul nu a putut fi trimis. Încercați din nou mai târziu.';

  @override
  String get giveToPrayerTools => 'Donați pentru Prayer.Tools';

  @override
  String get privacyPolicy => 'Politica de confidențialitate';

  @override
  String get couldNotOpenLink =>
      'Pagina nu a putut fi deschisă. Verificați conexiunea și încercați din nou.';

  @override
  String get signOut => 'Deconectați-vă';

  @override
  String signOutConfirm(String email) {
    return 'Vă deconectați de la $email?\n\nCampaniile, orele de rugăciune și rugăciunile dumneavoastră rămân în cont. Acest telefon o ia de la început, iar mementourile lui se opresc până când vă autentificați din nou.';
  }

  @override
  String get signOutOffline =>
      'Deconectarea nu a fost posibilă. Verificați conexiunea și încercați din nou, ca să nu se piardă nimic din ce așteaptă să fie trimis.';

  @override
  String get signOutFailed =>
      'Deconectarea nu a fost posibilă. Încercați din nou mai târziu.';

  @override
  String get downloadMyData => 'Descărcați datele mele';

  @override
  String get downloadMyDataFailed =>
      'Datele tale nu au putut fi descărcate. Verifică-ți conexiunea și încearcă din nou.';

  @override
  String get deleteMyAccount => 'Șterge-mi contul';

  @override
  String get deleteAccountConfirmTitle => 'Ștergi contul?';

  @override
  String get deleteAccountConfirmBody =>
      'Aceasta îți elimină numele, e-mailul și mementourile din fiecare campanie. Rugăciunile pe care le-ai făcut rămân în totalurile fiecărei campanii, dar nu mai sunt legate de tine. Acțiunea nu poate fi anulată.';

  @override
  String deleteAccountKeepsChampion(String sites) {
    return 'Contul rămâne, pentru că ești responsabil de campanie pentru $sites.';
  }

  @override
  String get deleteAccountKeepsAdmin =>
      'Contul rămâne, pentru că îl folosești și ca să te conectezi în aplicația de administrare Prayer.Tools.';

  @override
  String get deleteAccountFailed =>
      'Contul nu a putut fi șters. Verifică-ți conexiunea și încearcă din nou.';

  @override
  String get accountDeleted => 'Datele dumneavoastră au fost șterse.';

  @override
  String get accountDeletedKeptOperator =>
      'Datele dumneavoastră au fost șterse. Contul rămâne, pentru că sunteți operator Prayer.Tools.';

  @override
  String get accountDeletedKeptTeam =>
      'Datele dumneavoastră au fost șterse. Contul rămâne, pentru că faceți parte din echipa unei campanii. Îl puteți șterge din pagina contului, în aplicația de administrare.';

  @override
  String get accountDeletedKeptAdminSignIn =>
      'Datele dumneavoastră au fost șterse. Contul rămâne, pentru că vă autentificați cu el în aplicația de administrare, cu o parolă sau cu Apple. Îl puteți șterge din pagina contului, în aplicația de administrare.';

  @override
  String get accountDeletedKeptRecords =>
      'Datele dumneavoastră au fost șterse. Contul rămâne, pentru că înregistrările create de dumneavoastră în echipa unei campanii fac încă referire la el.';

  @override
  String timeThereAndHere(String time, String place, String localTime) {
    return '$time în $place · $localTime aici';
  }

  @override
  String get prayerTimesEnded =>
      'Orele dumneavoastră de rugăciune s-au încheiat';

  @override
  String get signUpForMore => 'Înscrieți-vă la mai multe ore de rugăciune';

  @override
  String get leaveThisCampaign => 'Părăsiți această campanie';

  @override
  String renewTitle(String name) {
    return 'Continuați să vă rugați pentru $name?';
  }

  @override
  String get renewBody =>
      'Orele dumneavoastră de rugăciune s-au încheiat. Înscrieți-vă la altele ca să continuați să vă rugați sau părăsiți campania. Rugăciunile dumneavoastră rămân în campaniile anterioare.';

  @override
  String get renewNotificationBody =>
      'Orele dumneavoastră de rugăciune s-au încheiat. Înscrieți-vă la altele sau părăsiți campania.';

  @override
  String leftCampaign(String name) {
    return 'Ați părăsit $name.';
  }

  @override
  String get switchCampaign => 'Alegeți o campanie pentru care să vă rugați';

  @override
  String sharePromptBody(String name) {
    return 'Vă mulțumim că vă rugați pentru $name. Cine altcineva s-ar putea ruga împreună cu dumneavoastră? Invitați-i să se alăture.';
  }

  @override
  String get statsTitle => 'Rugăciunea de până acum';

  @override
  String get statsPeople => 'Persoane angajate să se roage';

  @override
  String get statsSignedUpTotal => 'Înscriși de la început';

  @override
  String get statsCommitments => 'Ore de rugăciune';

  @override
  String get statsPrayers => 'Rugăciuni';

  @override
  String get statsMinutes => 'Timp în rugăciune';

  @override
  String get statsTimeCommitted => 'Timp angajat';

  @override
  String get statsGroupPrayers => 'Rugăciuni în grup';

  @override
  String get statsPrayingNow => 'Se roagă acum';

  @override
  String get storyTitle => 'Împărtășiți o poveste sau o părere';

  @override
  String storyIntro(String site) {
    return 'Dumnezeu a răspuns la rugăciune sau se întâmplă ceva ce doriți să împărtășiți? Spuneți-i echipei $site.';
  }

  @override
  String get storyLabel => 'Povestea dumneavoastră';

  @override
  String get storyPermissions =>
      'Cum poate fi folosită povestea dumneavoastră?';

  @override
  String get storyMayPublish =>
      'Această poveste poate fi publicată de această campanie';

  @override
  String get storyMayPlatform =>
      'Prayer.Tools poate folosi această poveste în comunicările sale';

  @override
  String get storyNameChoice => 'Dacă este făcută publică';

  @override
  String get storyKeepAnonymous => 'Vreau să rămân anonim';

  @override
  String get storyUseName => 'Folosiți numele meu';

  @override
  String get storySend => 'Trimiteți povestea';

  @override
  String get storyDone => 'Vă mulțumim că ne-ați împărtășit povestea!';

  @override
  String contactIntro(String site) {
    return 'Scrieți echipei $site. Vă va răspunde prin e-mail.';
  }

  @override
  String get contactMessage => 'Mesaj';

  @override
  String get contactSend => 'Trimiteți mesajul';

  @override
  String get contactDone =>
      'Mulțumim! Mesajul a fost trimis. Echipa vă va răspunde prin e-mail.';

  @override
  String get signupContactInfo => 'Date de contact';

  @override
  String get signupFirstName => 'Prenume';

  @override
  String get signupWithApple => 'Înscrieți-vă cu Apple';

  @override
  String get signupWithGoogle => 'Înscrieți-vă cu Google';

  @override
  String get signupConsentTitle => 'Rămâneți în legătură (opțional)';

  @override
  String consentSiteUpdates(String site) {
    return 'Trimiteți-mi noutăți de la $site';
  }

  @override
  String get consentPlatformNews =>
      'Primiți știri de la Prayer.Tools și comunicări ocazionale de la GospelAmbition.org';

  @override
  String get requiredQuestions =>
      'Vă rugăm să răspundeți la întrebările obligatorii.';

  @override
  String get questionRequired => 'Obligatoriu';

  @override
  String get chooseOption => 'Alegeți…';

  @override
  String get optionalHint => 'Opțional';

  @override
  String get commitmentTitle => 'Angajament de rugăciune';

  @override
  String get whenWillYouPray => 'Când vă veți ruga?';

  @override
  String get howLongWillYouPray => 'Cât timp vă veți ruga?';

  @override
  String get howOften => 'Cât de des?';

  @override
  String get dailyOption => 'Zilnic';

  @override
  String get datesOption => 'Alegeți date și ore';

  @override
  String stepOf(String step, String total) {
    return 'Pasul $step din $total';
  }

  @override
  String get pickSlots => 'Alegeți anumite date în calendarul de rugăciune';

  @override
  String get pickTime => 'Ora';

  @override
  String get pickDate => 'Data';

  @override
  String get timeOfDay => 'Momentul zilei';

  @override
  String get overnight => 'Noaptea';

  @override
  String get morning => 'Dimineața';

  @override
  String get afternoon => 'După-amiaza';

  @override
  String get evening => 'Seara';

  @override
  String get slotOpen => 'E nevoie de cineva';

  @override
  String get slotCovered => 'Acoperit';

  @override
  String get slotSelected => 'Alegerea dumneavoastră';

  @override
  String get slotCountKey => 'Persoane înscrise';

  @override
  String get noUpcomingTimes =>
      'Nu sunt disponibile ore de rugăciune în perioada următoare.';

  @override
  String get pickedTimes => 'Orele alese în calendar';

  @override
  String get prayerSchedule => 'Programul dumneavoastră de rugăciune';

  @override
  String timesShownIn(String tz) {
    return 'Ore afișate în fusul orar $tz';
  }

  @override
  String peopleInSlot(String n) {
    return 'Persoane care se roagă: $n';
  }

  @override
  String get todayLabel => 'astăzi';

  @override
  String get statsTab => 'Statistici';

  @override
  String get seeTheStats => 'Vezi statisticile';

  @override
  String get shareYourStory => 'Împărtășește povestea ta';

  @override
  String reportSignedInEmail(String email) {
    return 'Dacă trebuie să răspundem, îți vom scrie la $email.';
  }

  @override
  String get reportConfidential =>
      'Doar echipa Prayer.Tools vede raportarea și adresa ta de e-mail. Organizatorii campaniei nu le văd. Dacă folosim raportările în alt scop, îți eliminăm mai întâi datele.';

  @override
  String get signUpWithEmail => 'Înscrie-te cu e-mail';

  @override
  String get signupStepBody =>
      'Înscrie-te pentru a-ți păstra campaniile pe orice telefon și a primi vești de la echipă. Poți și să sari peste acest pas.';

  @override
  String get campaignUnsubscribed => 'Dezabonat';

  @override
  String get rejoinCampaign => 'Începe din nou';

  @override
  String get prayerTimePaused => 'În pauză';

  @override
  String get pausePrayerTime => 'Puneți pe pauză această oră de rugăciune';

  @override
  String get resumePrayerTime => 'Reluați această oră de rugăciune';

  @override
  String get stopPrayerTime => 'Opriți această oră de rugăciune';

  @override
  String get prayerTimePausedNote =>
      'În pauză: niciun memento pe acest telefon sau prin e-mail până când o reluați.';

  @override
  String get phoneRemindersOn => 'Mementouri pe acest telefon: activate';

  @override
  String get phoneRemindersOff => 'Mementouri pe acest telefon: dezactivate';

  @override
  String get emailRemindersOn => 'Mementouri prin e-mail: activate';

  @override
  String get emailRemindersOff => 'Mementouri prin e-mail: dezactivate';

  @override
  String get changeNotifications => 'Schimbați notificările';

  @override
  String get appNotificationsOff =>
      'Notificările sunt dezactivate în această aplicație, așa că mementourile de rugăciune nu vor apărea.';

  @override
  String get turnOn => 'Activați';

  @override
  String get notificationsOnThisPhone => 'Notificări pe acest telefon';

  @override
  String get prayerRemindersOnThisPhone => 'Mementouri de rugăciune și mesaje';

  @override
  String get prayerRemindersOnThisPhoneHelp =>
      'Mementouri la orele de rugăciune și mesaje de la campaniile pe care le urmăriți. Pentru a opri mementourile unei singure ore, puneți-o pe pauză.';

  @override
  String get campaignEmailsHeading => 'Ce campanii vă trimit e-mailuri';

  @override
  String get campaignEmailsAll => 'Toate campaniile';

  @override
  String get campaignEmailsNone =>
      'După ce urmăriți o campanie, puteți alege aici dacă vă trimite e-mailuri.';

  @override
  String get campaignEmailsAddEmail =>
      'Conectați-vă cu adresa de e-mail ca să primiți mementouri de rugăciune și prin e-mail.';

  @override
  String get addToCalendar => 'Adaugă în calendar';

  @override
  String get calendarUnavailable => 'Calendarul tău nu a putut fi deschis.';

  @override
  String get nameSaved => 'Numele tău a fost salvat.';

  @override
  String get changeEmail => 'Schimbă e-mailul';

  @override
  String get newEmailAddress => 'Adresă de e-mail nouă';

  @override
  String changeEmailConfirmFirst(String email) {
    return 'Mai întâi, confirmă că ești tu: introdu codul de 6 cifre trimis la $email.';
  }

  @override
  String emailChanged(String email) {
    return 'E-mailul tău este acum $email.';
  }

  @override
  String get accountEmailInAdmin =>
      'E-mailul acestui cont se schimbă în aplicația de administrare.';

  @override
  String get openMyPrayerOnWeb => 'Deschide „Rugăciunea mea” pe web';

  @override
  String get couldNotSend =>
      'Nu s-a putut trimite. Încearcă din nou mai târziu.';

  @override
  String get couldNotSendOffline =>
      'Nu s-a putut trimite. Verifică-ți conexiunea și încearcă din nou.';

  @override
  String get couldNotLoadTimes =>
      'Orele de rugăciune nu au putut fi încărcate. Verifică-ți conexiunea și încearcă din nou.';

  @override
  String get signedUpTitle => 'V-ați înscris';

  @override
  String get signedUpThanks => 'Vă mulțumim că ni vă alăturați în rugăciune!';

  @override
  String calendarFromPrayerTimes(String screen) {
    return 'Pentru a adăuga o dată în calendar, deschideți-o în „$screen”.';
  }
}
