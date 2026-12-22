// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_strings.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppStringsDe extends AppStrings {
  AppStringsDe([String locale = 'de']) : super(locale);

  @override
  String get appName => 'Prayer.Tools';

  @override
  String get home => 'Start';

  @override
  String get pray => 'Beten';

  @override
  String get campaigns => 'Kampagnen';

  @override
  String nCampaigns(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kampagnen',
      one: '1 Kampagne',
      zero: 'Keine Kampagnen',
    );
    return '$_temp0';
  }

  @override
  String get searchCampaigns => 'Kampagnen suchen';

  @override
  String get prayerTimes => 'Gebetszeiten';

  @override
  String get yourPrayerTimes => 'Deine Gebetszeiten';

  @override
  String get settings => 'Einstellungen';

  @override
  String get accountSection => 'Konto';

  @override
  String get signInIntro =>
      'Melde dich an, um deine Kampagnen und Gebete auf jedem Handy und auf prayer.tools zu haben.';

  @override
  String get signInWithGoogle => 'Mit Google anmelden';

  @override
  String get signInWithApple => 'Mit Apple anmelden';

  @override
  String get signInWithEmail => 'Mit E-Mail anmelden';

  @override
  String get signIn => 'Anmelden';

  @override
  String get emailAddress => 'E-Mail-Adresse';

  @override
  String get emailSendCode => 'Code senden';

  @override
  String emailCodeSent(String email) {
    return 'Wir haben einen 6-stelligen Code an $email gesendet. Gib ihn hier ein.';
  }

  @override
  String get emailCodeLabel => '6-stelliger Code';

  @override
  String get emailCodeWrong =>
      'Dieser Code ist falsch oder abgelaufen. Prüfe ihn oder fordere einen neuen an.';

  @override
  String get emailCodeTooMany =>
      'Zu viele Versuche. Warte etwas und versuche es erneut.';

  @override
  String emailCodeTooManyWait(String wait) {
    return 'Zu viele Versuche. Versuche es in $wait erneut.';
  }

  @override
  String get emailResendCode => 'Neuen Code senden';

  @override
  String emailResendCodeIn(String time) {
    return 'Neuen Code senden ($time)';
  }

  @override
  String get emailUseAnother => 'Andere E-Mail verwenden';

  @override
  String get signInNamedNote =>
      'Kampagnen, denen du folgst, sehen deinen Namen und deine E-Mail-Adresse.';

  @override
  String signedInAs(String email) {
    return 'Angemeldet als $email';
  }

  @override
  String get signInFailed =>
      'Die Anmeldung hat nicht geklappt. Bitte versuche es noch einmal.';

  @override
  String get signInOffline =>
      'Anmeldung nicht möglich. Prüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get signInConfirmOnWeb =>
      'Dieses Konto muss zuerst auf der Website bestätigt werden. Melde dich dort mit demselben Google- oder Apple-Login an und versuche es dann hier noch einmal.';

  @override
  String get combinedTimesIntro =>
      'Du hattest im Web eine andere Gebetszeit für eine Kampagne, die du Tag für Tag durchbetest. Dort hat jede Person eine Gebetszeit, deshalb haben wir die behalten, mit der du weiter bist.';

  @override
  String combinedTimeLine(String campaign, String time) {
    return '$campaign: Du betest jetzt um $time';
  }

  @override
  String get combinedTimesChange => 'Zeit ändern';

  @override
  String get openWebsite => 'Website öffnen';

  @override
  String get language => 'Sprache';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get couldNotLoadCampaignsMessage =>
      'Kampagnen konnten nicht geladen werden.';

  @override
  String get selectCampaign => 'Wähle eine Kampagne';

  @override
  String get deselect => 'Auswahl aufheben';

  @override
  String get campaign => 'Kampagne';

  @override
  String get couldNotLoadCampaignDetailsMessage =>
      'Details der Kampagne konnten nicht geladen werden.';

  @override
  String get share => 'Teilen';

  @override
  String get search => 'Suchen';

  @override
  String get appearance => 'Darstellung';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get campaignsTab => 'Kampagnen';

  @override
  String get pauseAndPray => 'Innehalten und beten';

  @override
  String get select => 'Auswählen';

  @override
  String get selected => 'Ausgewählt';

  @override
  String get yes => 'Ja';

  @override
  String get no => 'Nein';

  @override
  String get partial => 'Teilweise';

  @override
  String get status => 'Status';

  @override
  String get amen => 'Amen';

  @override
  String get timerStart => 'Gebets-Timer starten';

  @override
  String get timerPause => 'Gebets-Timer anhalten';

  @override
  String get timerRestart => 'Gebets-Timer neu starten';

  @override
  String get timerLength => 'Wähle, wie lange du beten möchtest';

  @override
  String get timerDone => 'Fertig';

  @override
  String timerMin(int n) {
    return '$n Min.';
  }

  @override
  String get timerSound => 'Ton, wenn die Zeit um ist';

  @override
  String get timerNotificationBody => 'Deine Gebetszeit ist um.';

  @override
  String get groupQuestion => 'Betet ihr als Gruppe?';

  @override
  String get groupTellUs => 'Sag uns, wie viele ihr seid';

  @override
  String get groupCount =>
      'Wie viele Personen haben gemeinsam gebetet (einschließlich dir)?';

  @override
  String get groupSubmit => 'Senden';

  @override
  String get groupThanks =>
      'Danke! Die Gebete deiner Gruppe werden mitgezählt.';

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

    return 'Gib eine Zahl von $minString bis $maxString ein.';
  }

  @override
  String get noCampaignSelected =>
      'Wähle eine Kampagne, um mit dem Beten zu beginnen.';

  @override
  String get couldNotLoadPrayerContent =>
      'Das Gebet konnte nicht geladen werden.';

  @override
  String get noPrayerContentAvailable => 'Für diesen Tag gibt es kein Gebet.';

  @override
  String get prayerThankYouTitle => 'Danke für dein Gebet';

  @override
  String get prayedToday => 'Heute gebetet';

  @override
  String get pictureCreditLabel => 'Bildnachweis';

  @override
  String get clearSearchLabel => 'Suche löschen';

  @override
  String get forwardLabel => 'Weiter';

  @override
  String get prayerRecordedAnnouncement => 'Gebet gespeichert';

  @override
  String prayingWithYou(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Personen beten gerade',
      one: '1 Person betet gerade',
    );
    return '$_temp0';
  }

  @override
  String get newPrayerTime => 'Neue Gebetszeit';

  @override
  String get editPrayerTime => 'Gebetszeit bearbeiten';

  @override
  String signUpToPray(String name) {
    return 'Wann betest du für $name?';
  }

  @override
  String prayerTimeNumber(int n) {
    return 'Gebetszeit $n';
  }

  @override
  String get addAnotherTime => 'Weitere Zeit hinzufügen';

  @override
  String get removeThisTime => 'Diese Zeit entfernen';

  @override
  String get timezone => 'Zeitzone';

  @override
  String get save => 'Speichern';

  @override
  String get time => 'Uhrzeit';

  @override
  String get daysOfWeek => 'Wochentage';

  @override
  String get everyDay => 'Jeden Tag';

  @override
  String get noDaysSelected => 'Keine Tage ausgewählt';

  @override
  String get changeNotSaved =>
      'Eine Änderung konnte bei Prayer.Tools nicht gespeichert werden und wurde deshalb rückgängig gemacht.';

  @override
  String get prayerTimeNotSavedEnded =>
      'Diese Kampagne ist beendet, deshalb wurde die Gebetszeit nicht gespeichert.';

  @override
  String get prayerTimeNotSavedLimit =>
      'Eine Kampagne kann bis zu 24 Gebetszeiten haben, deshalb wurde diese nicht gespeichert.';

  @override
  String get prayerTimeLimitReached =>
      'Diese Kampagne hat 24 Gebetszeiten, mehr sind nicht möglich.';

  @override
  String get prayerTimeSaved => 'Gebetszeit gespeichert.';

  @override
  String monthlyOnDay(int day) {
    String _temp0 = intl.Intl.pluralLogic(
      day,
      locale: localeName,
      other: 'Am $day. jedes Monats',
      one: 'Am 1. jedes Monats',
    );
    return '$_temp0';
  }

  @override
  String monthlyOnWeekday(String weekday) {
    return 'Erster $weekday im Monat';
  }

  @override
  String get onChosenDates => 'An ausgewählten Tagen';

  @override
  String get dayOfMonth => 'Tag im Monat';

  @override
  String get prayerLength => 'Wie lange';

  @override
  String minutesLabel(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes Minuten',
      one: '1 Minute',
    );
    return '$_temp0';
  }

  @override
  String get reminderNotificationTitle => 'Zeit zum Beten';

  @override
  String get reminderNotificationBody =>
      'Öffne Prayer.Tools, um mit dem heutigen Gebet zu beginnen.';

  @override
  String get notifications => 'Mitteilungen';

  @override
  String get notificationsDisabledStatus =>
      'Mitteilungen sind ausgeschaltet, deshalb erscheinen deine Gebetserinnerungen nicht.';

  @override
  String get notificationsHowToEnable =>
      'Tippe unten, um die Einstellungen zu öffnen, und erlaube dort Mitteilungen für Prayer.Tools.';

  @override
  String get exactAlarmsDisabledStatus =>
      'Exakte Alarme sind für Prayer.Tools nicht erlaubt, deshalb können deine Gebetserinnerungen einige Minuten zu spät kommen.';

  @override
  String get allowExactAlarms => 'Exakte Alarme erlauben';

  @override
  String get exactAlarmsPromptBody =>
      'Damit deine Gebetserinnerungen pünktlich ankommen, erlaube Prayer.Tools exakte Alarme.';

  @override
  String get allow => 'Erlauben';

  @override
  String get notNow => 'Nicht jetzt';

  @override
  String get enableNotifications => 'Mitteilungen einschalten';

  @override
  String get openSettings => 'Einstellungen öffnen';

  @override
  String get wizardWelcomeTitle => 'Willkommen bei Prayer.Tools';

  @override
  String get wizardWelcomeBody =>
      'Mit Prayer.Tools kannst du bei Gebetskampagnen für Orte und Völker mitbeten. Wir helfen dir, eine Kampagne und eine Gebetszeit zu wählen.';

  @override
  String get wizardGetStarted => 'Los geht\'s';

  @override
  String get wizardChooseCampaignTitle => 'Wähle eine Kampagne';

  @override
  String wizardConfirmCampaignTitle(String name) {
    return 'Für $name beten?';
  }

  @override
  String get wizardConfirmCampaignBody =>
      'Wir zeigen dir die Gebete dieser Kampagne. Als Nächstes wählst du, wann du betest. Du kannst das später ändern.';

  @override
  String get wizardPrayerTimeTitle => 'Wähle eine Gebetszeit';

  @override
  String wizardPrayerTimeBody(String name) {
    return 'Wann betest du für $name? Wir können dich auf diesem Handy erinnern.';
  }

  @override
  String get back => 'Zurück';

  @override
  String get continueLabel => 'Weiter';

  @override
  String get skip => 'Überspringen';

  @override
  String get enableNotificationsPromptBody =>
      'Schalte Mitteilungen ein, um diese Neuigkeiten auch auf deinem Handy zu bekommen.';

  @override
  String get enableNotificationsButton => 'Mitteilungen einschalten';

  @override
  String get signUp => 'Anmelden';

  @override
  String shareMessage(String name) {
    return 'Bete mit mir für $name. Hol dir die Prayer.Tools-App:';
  }

  @override
  String get shareLink => 'Link teilen';

  @override
  String scanToPray(String name) {
    return 'Scanne den Code, um die App zu holen und für $name zu beten';
  }

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get previousDay => 'Vorheriger Tag';

  @override
  String get nextDay => 'Nächster Tag';

  @override
  String get pressBackAgainToExit => 'Zum Beenden erneut auf Zurück tippen';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get chooseCampaign => 'Wähle eine Kampagne';

  @override
  String get addAnotherCampaign => 'Weitere Kampagne hinzufügen';

  @override
  String get moreActions => 'Weitere Aktionen';

  @override
  String campaignEndedTitle(String name) {
    return '$name ist beendet';
  }

  @override
  String get campaignEndedThanks =>
      'Danke für dein Gebet. Jedes Gebet, das du für diese Kampagne gebetet hast, wurde gehört.';

  @override
  String prayersCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Gebete',
      one: '1 Gebet',
    );
    return '$_temp0';
  }

  @override
  String get seeHowItWent => 'Sieh dir das Ergebnis an';

  @override
  String get clearFromHome => 'Vom Start entfernen';

  @override
  String get pastCampaigns => 'Frühere Kampagnen';

  @override
  String get noPastCampaigns =>
      'Kampagnen, für die du gebetet hast, erscheinen hier, sobald sie enden oder du sie verlässt.';

  @override
  String get showAsGrid => 'Als Raster anzeigen';

  @override
  String get showAsCarousel => 'Als Karussell anzeigen';

  @override
  String removeCampaignTitle(String name) {
    return 'Nicht mehr für $name beten?';
  }

  @override
  String get removeCampaignBody =>
      'Die Kampagne wird von deinem Startbildschirm entfernt. Du kannst sie jederzeit wieder hinzufügen.';

  @override
  String lastPrayerTimeIntro(String name) {
    return 'Das ist deine letzte Gebetszeit für $name.';
  }

  @override
  String removeCampaignPrayerTimes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ihre $count Gebetszeiten werden gelöscht.',
      one: 'Ihre Gebetszeit wird gelöscht.',
    );
    return '$_temp0';
  }

  @override
  String get stopPraying => 'Nicht mehr beten';

  @override
  String get noPrayerTimesYet => 'Noch keine Gebetszeiten';

  @override
  String get reminderCampaign => 'Kampagne';

  @override
  String get sortEarliestFirst => 'Früheste zuerst';

  @override
  String get sortByCampaign => 'Nach Kampagne';

  @override
  String get noCampaignsForPrayerTime =>
      'Wähle eine Kampagne, um dich für eine Gebetszeit anzumelden.';

  @override
  String reminderNotificationBodyForGroup(String name) {
    return 'Öffne Prayer.Tools, um für $name zu beten.';
  }

  @override
  String prayForNextGroup(String name) {
    return 'Für $name beten';
  }

  @override
  String get map => 'Karte';

  @override
  String get filters => 'Filter';

  @override
  String get allLanguages => 'Alle Sprachen';

  @override
  String get allStatuses => 'Alle Status';

  @override
  String nSelected(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ausgewählt',
      one: '1 ausgewählt',
      zero: 'Keine ausgewählt',
    );
    return '$_temp0';
  }

  @override
  String get clear => 'Zurücksetzen';

  @override
  String get done => 'Fertig';

  @override
  String get clearFilters => 'Filter zurücksetzen';

  @override
  String get chooseDay => 'Wähle einen Tag';

  @override
  String dayNumber(int day) {
    return 'Tag $day';
  }

  @override
  String dayOfTotal(int day, int total) {
    return 'Tag $day von $total';
  }

  @override
  String dayLocked(int day) {
    return 'Tag $day, noch nicht freigeschaltet';
  }

  @override
  String dayPrayed(int day) {
    return 'Tag $day, gebetet';
  }

  @override
  String get startsTomorrow => 'Beginnt morgen';

  @override
  String startsInDays(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Beginnt in $days Tagen',
    );
    return '$_temp0';
  }

  @override
  String get campaignNotStartedTitle =>
      'Diese Kampagne hat noch nicht begonnen';

  @override
  String campaignNotStartedTomorrow(String date) {
    return 'Sie beginnt am $date, also morgen. Ihr erstes Gebet erscheint an diesem Tag hier.';
  }

  @override
  String campaignNotStartedBody(String date, num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'also in $days Tagen',
    );
    return 'Sie beginnt am $date, $_temp0. Ihr erstes Gebet erscheint an diesem Tag hier.';
  }

  @override
  String get campaignNotStartedBodyUndated =>
      'Ihr erstes Gebet erscheint hier an dem Tag, an dem sie beginnt.';

  @override
  String get seeCampaignDetails => 'Zur Kampagne';

  @override
  String campaignEndedNote(String date) {
    return 'Diese Kampagne endete am $date. Du kannst ihre Gebete weiterhin lesen.';
  }

  @override
  String get campaignEndedNoteUndated =>
      'Diese Kampagne ist beendet. Du kannst ihre Gebete weiterhin lesen.';

  @override
  String get campaignFinishedNote =>
      'Du hast an jedem Tag dieser Kampagne gebetet. Hier kannst du die Gebete noch einmal lesen.';

  @override
  String get details => 'Details';

  @override
  String get landingTab => 'Kampagne';

  @override
  String get aboutTab => 'Über uns';

  @override
  String get campaignType => 'Art';

  @override
  String get allTypes => 'Alle Arten';

  @override
  String get templateRamadan => 'Ramadan';

  @override
  String get templateCrisis => 'Krise';

  @override
  String get templateOngoing => 'Fortlaufend';

  @override
  String get templateOther => 'Andere';

  @override
  String get stateUpcoming => 'Demnächst';

  @override
  String get stateActive => 'Läuft gerade';

  @override
  String get stateEnded => 'Beendet';

  @override
  String get campaignFinished => 'Abgeschlossen';

  @override
  String get campaignUnavailable => 'Nicht mehr verfügbar';

  @override
  String get removeCampaign => 'Entfernen';

  @override
  String get prayerLanguage => 'Sprache';

  @override
  String get prayerLanguageHint =>
      'Die Sprache, in der die App und ihre Gebete angezeigt werden. Eine Kampagne, der du eine eigene Sprache gegeben hast, behält diese.';

  @override
  String get sameAsApp => 'Wie die App';

  @override
  String get sortBy => 'Sortieren nach';

  @override
  String get sortStartingSoonest => 'Beginnt am frühesten';

  @override
  String get sortFurthestFromGoal => 'Am weitesten vom Ziel';

  @override
  String get sortAlphabetical => 'A–Z';

  @override
  String startsOn(String date) {
    return 'Beginnt am $date';
  }

  @override
  String endedOn(String date) {
    return 'Beendet am $date';
  }

  @override
  String liveUntil(String date) {
    return 'Läuft gerade · bis $date';
  }

  @override
  String get liveNow => 'Läuft gerade';

  @override
  String get startAnyDay => 'Jederzeit einsteigen';

  @override
  String progressPeople(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n Personen haben Gebet zugesagt',
      one: '$n Person hat Gebet zugesagt',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleUpcoming(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n Personen angemeldet',
      one: '$n Person angemeldet',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleEnded(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n Personen haben gebetet',
      one: '$n Person hat gebetet',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleTarget(String n, String target) {
    return '$n von $target Personen haben Gebet zugesagt';
  }

  @override
  String progressPeopleTargetUpcoming(String n, String target) {
    return '$n von $target Personen angemeldet';
  }

  @override
  String progressPeopleTargetEnded(String n, String target) {
    return '$n von $target Personen haben gebetet';
  }

  @override
  String progressPrayerTime(String minutes, String target) {
    return '$minutes von $target Gebet pro Tag';
  }

  @override
  String progressCoverage(String percent) {
    return '$percent % der Zeit im Gebet abgedeckt';
  }

  @override
  String weekNumber(String n) {
    return 'Woche $n';
  }

  @override
  String weekOfTotal(String n, String total) {
    return 'Woche $n von $total';
  }

  @override
  String monthNumber(String n) {
    return 'Monat $n';
  }

  @override
  String monthOfTotal(String n, String total) {
    return 'Monat $n von $total';
  }

  @override
  String daysLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $n Tage',
      one: 'Noch $n Tag',
    );
    return '$_temp0';
  }

  @override
  String weeksLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $n Wochen',
      one: 'Noch $n Woche',
    );
    return '$_temp0';
  }

  @override
  String monthsLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $n Monate',
      one: 'Noch $n Monat',
    );
    return '$_temp0';
  }

  @override
  String get lastDay => 'Letzter Tag';

  @override
  String get lastWeek => 'Letzte Woche';

  @override
  String get lastMonth => 'Letzter Monat';

  @override
  String sinceDate(String date) {
    return 'Seit $date';
  }

  @override
  String peoplePrayingNow(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n Personen beten gerade',
      one: '$n Person betet gerade',
    );
    return '$_temp0';
  }

  @override
  String get landingGoalTitle => 'Unser Fortschritt';

  @override
  String get landingWhyTitle => 'Warum wir beten';

  @override
  String get landingAboutTitle => 'Über diese Kampagne';

  @override
  String get landingAboutTitleRamadan => 'Über Ramadan';

  @override
  String get landingStoriesTitle => 'Geschichten';

  @override
  String get landingHowTitle => 'So funktioniert es';

  @override
  String get landingSignupTitle => 'Trage dich zum Beten ein';

  @override
  String get landingSignupIntro =>
      'Wähle eine Gebetszeit und erhalte Erinnerungen.';

  @override
  String get landingTodayTitle => 'Heutiges Gebet';

  @override
  String get continuePraying => 'Weiterlesen und beten';

  @override
  String get landingShareTitle => 'Lade andere zum Beten ein';

  @override
  String get landingShareBody =>
      'Gebet wächst, wenn Freunde gemeinsam beten. Teile diese Kampagne mit jemandem, der mitbeten würde.';

  @override
  String get landingContactTitle => 'Kontaktiere uns';

  @override
  String get landingContactBody =>
      'Fragen zu dieser Kampagne oder einen Tippfehler im Gebetsleitfaden gefunden? Schreib uns eine Nachricht.';

  @override
  String get landingSideNow => 'Läuft ebenfalls gerade';

  @override
  String get landingSideSoon => 'Demnächst';

  @override
  String get storyAnonymous => 'Anonym';

  @override
  String signedUpSince(num count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Personen haben sich seit $date angemeldet',
      one: '1 Person hat sich seit $date angemeldet',
    );
    return '$_temp0';
  }

  @override
  String get aboutTogetherTitle => 'Warum wir gemeinsam beten';

  @override
  String get aboutPrayerToolsTitle => 'Warum Prayer.Tools';

  @override
  String get aboutPrayerToolsBody =>
      'Prayer.Tools gibt es für Jüngerschaft durch Gebet. Gebet verändert die Menschen und Orte, für die wir beten, und es verändert uns, während wir beten. Wir haben Gebetskampagnen entwickelt, damit jeder, dem ein Volk, ein Ort oder ein Ereignis auf dem Herzen liegt, andere zum Gebet sammeln kann – und ihnen hilft, biblisch und strategisch zu beten.\n\nPrayer.Tools ist für jede Kampagne kostenlos. Es lebt von einer himmlischen Ökonomie: Menschen geben ihre Zeit, ihre Fähigkeiten und ihr Geld, damit andere diese Werkzeuge frei nutzen können, so wie wir es umsonst empfangen haben (Matthäus 10,8). Wenn dir diese Werkzeuge beim Beten helfen, kannst du durch eine Spende ein Teil davon sein.';

  @override
  String get betweenThanks => 'Danke für dein Gebet';

  @override
  String get betweenEnded => 'Diese Kampagne ist beendet.';

  @override
  String get betweenCtaDefault => 'Weiter';

  @override
  String betweenKeepPraying(String campaign) {
    return 'Bete weiter mit $campaign';
  }

  @override
  String betweenStillPraying(String campaign) {
    return 'Du betest weiterhin mit $campaign.';
  }

  @override
  String get betweenGuide => 'Gebetsleitfaden lesen';

  @override
  String get betweenResults => 'Endergebnis';

  @override
  String betweenAgainTitle(String campaign) {
    return '$campaign findet wieder statt';
  }

  @override
  String get betweenNotifyTitle =>
      'Benachrichtige mich, wenn diese Kampagne wieder stattfindet';

  @override
  String get betweenNotifyButton => 'Benachrichtige mich';

  @override
  String get notifyAsked =>
      'Wir senden eine Mitteilung an dieses Telefon, wenn sie wieder stattfindet.';

  @override
  String get notifyAskedEmail =>
      'Wir senden dir eine Mitteilung und eine E-Mail, wenn sie wieder stattfindet.';

  @override
  String get notifyAddEmail => 'Auch per E-Mail';

  @override
  String notifyEmailNote(String email, String site) {
    return 'Wir schreiben auch an $email, und $site darf dir Neuigkeiten senden.';
  }

  @override
  String notifyEmailIntro(String site) {
    return 'Wir schreiben dir, wenn diese Kampagne wieder stattfindet, und $site darf dir Neuigkeiten senden. Mit deiner E-Mail bist du auch angemeldet, damit deine Kampagnen und Gebete erhalten bleiben.';
  }

  @override
  String get notifyOffline =>
      'Deine Anfrage konnte nicht gesendet werden. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get notifyFailed =>
      'Deine Anfrage konnte nicht gesendet werden. Versuche es später erneut.';

  @override
  String get openCampaign => 'Mehr erfahren';

  @override
  String get feedback => 'Feedback';

  @override
  String get sendFeedback => 'Feedback senden';

  @override
  String get feedbackIntro =>
      'Ein Problem entdeckt oder eine Idee? Sag es dem Prayer.Tools-Team.';

  @override
  String get feedbackProblem => 'Problem';

  @override
  String get feedbackIdea => 'Idee';

  @override
  String get feedbackProblemLabel => 'Was ist schiefgelaufen?';

  @override
  String get feedbackIdeaLabel => 'Was ist deine Idee?';

  @override
  String get feedbackYourName => 'Dein Name';

  @override
  String get feedbackYourEmail => 'Deine E-Mail-Adresse (optional)';

  @override
  String get feedbackEmailHint => 'Damit wir dir antworten können';

  @override
  String get feedbackSend => 'Senden';

  @override
  String get feedbackScreenshot => 'Screenshot dieses Bildschirms';

  @override
  String get feedbackIncludeScreenshot => 'Screenshot anhängen';

  @override
  String get feedbackScreenshotHint => 'Vom Bildschirm, auf dem du warst';

  @override
  String get feedbackDetailsIncluded =>
      'Deine App-Version, dein Gerätemodell und der Bildschirm, auf dem du warst, werden mitgeschickt, damit wir der Sache nachgehen können.';

  @override
  String get feedbackSent => 'Danke! Dein Feedback wurde gesendet.';

  @override
  String get feedbackOffline =>
      'Dein Feedback konnte nicht gesendet werden. Prüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get feedbackTooMany =>
      'Du hast in kurzer Zeit mehrere gesendet. Bitte versuche es in einer Minute noch einmal.';

  @override
  String get feedbackInvalidEmail => 'Bitte prüfe deine E-Mail-Adresse.';

  @override
  String get feedbackFailed =>
      'Dein Feedback konnte nicht gesendet werden. Bitte versuche es später noch einmal.';

  @override
  String prayedMinutes(int minutes) {
    return '$minutes Min.';
  }

  @override
  String prayedHours(int hours) {
    return '$hours Std.';
  }

  @override
  String prayedHoursMinutes(int hours, int minutes) {
    return '$hours Std. $minutes Min.';
  }

  @override
  String get landingHowStep1 => 'Zum Beten anmelden';

  @override
  String get landingHowStep2 => 'Erinnerungen erhalten';

  @override
  String get landingHowStep3 => 'Zeit im Gebet verbringen';

  @override
  String get landingHowStep4 => 'Gott im Gebet begegnen';

  @override
  String get reportCampaign => 'Diese Kampagne melden';

  @override
  String reportIntro(String name) {
    return 'Sag dem Prayer.Tools-Team, was mit $name nicht stimmt. Es kümmert sich darum.';
  }

  @override
  String get reportReason => 'Warum meldest du sie?';

  @override
  String get reportNotPrayer => 'Keine echte Gebetskampagne';

  @override
  String get reportHarmful => 'Anstößige oder schädliche Inhalte';

  @override
  String get reportSpam => 'Spam oder Betrug';

  @override
  String get reportOther => 'Etwas anderes';

  @override
  String get reportNote => 'Sollten wir noch etwas wissen? (optional)';

  @override
  String get reportNoteRequired => 'Was stimmt nicht?';

  @override
  String get reportSend => 'Meldung senden';

  @override
  String get reportSent => 'Danke. Deine Meldung wurde gesendet.';

  @override
  String get reportOffline =>
      'Deine Meldung konnte nicht gesendet werden. Prüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get reportFailed =>
      'Deine Meldung konnte nicht gesendet werden. Bitte versuche es später noch einmal.';

  @override
  String get giveToPrayerTools => 'An Prayer.Tools spenden';

  @override
  String get privacyPolicy => 'Datenschutzerklärung';

  @override
  String get couldNotOpenLink =>
      'Die Seite konnte nicht geöffnet werden. Prüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get signOut => 'Abmelden';

  @override
  String signOutConfirm(String email) {
    return 'Von $email abmelden?\n\nDeine Kampagnen, Gebetszeiten und Gebete bleiben in deinem Konto. Dieses Handy beginnt wieder von vorn, und seine Erinnerungen hören auf, bis du dich wieder anmeldest.';
  }

  @override
  String get signOutOffline =>
      'Abmelden nicht möglich. Prüfe deine Verbindung und versuche es noch einmal, damit nichts verloren geht, was noch gesendet werden muss.';

  @override
  String get signOutFailed =>
      'Abmelden nicht möglich. Bitte versuche es später noch einmal.';

  @override
  String get downloadMyData => 'Meine Daten herunterladen';

  @override
  String get downloadMyDataFailed =>
      'Deine Daten konnten nicht heruntergeladen werden. Prüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get deleteMyAccount => 'Mein Konto löschen';

  @override
  String get deleteAccountConfirmTitle => 'Dein Konto löschen?';

  @override
  String get deleteAccountConfirmBody =>
      'Damit werden dein Name, deine E-Mail-Adresse und deine Erinnerungen aus allen Kampagnen entfernt. Deine bisherigen Gebete zählen weiter in der Gesamtzahl jeder Kampagne, sind aber nicht mehr mit dir verknüpft. Das kann nicht rückgängig gemacht werden.';

  @override
  String deleteAccountKeepsChampion(String sites) {
    return 'Dein Konto bleibt, weil du Kampagnenleiter von $sites bist.';
  }

  @override
  String get deleteAccountKeepsAdmin =>
      'Dein Konto bleibt, weil du dich damit auch in der Prayer.Tools-Admin-App anmeldest.';

  @override
  String get deleteAccountFailed =>
      'Dein Konto konnte nicht gelöscht werden. Prüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get accountDeleted => 'Deine Daten wurden gelöscht.';

  @override
  String get accountDeletedKeptOperator =>
      'Deine Daten wurden gelöscht. Dein Konto bleibt bestehen, weil du Betreiber von Prayer.Tools bist.';

  @override
  String get accountDeletedKeptTeam =>
      'Deine Daten wurden gelöscht. Dein Konto bleibt bestehen, weil du im Team einer Kampagne bist. Du kannst es auf deiner Kontoseite in der Admin-App löschen.';

  @override
  String get accountDeletedKeptAdminSignIn =>
      'Deine Daten wurden gelöscht. Dein Konto bleibt bestehen, weil du dich damit per Passwort oder Apple in der Admin-App einloggst. Du kannst es auf deiner Kontoseite in der Admin-App löschen.';

  @override
  String get accountDeletedKeptRecords =>
      'Deine Daten wurden gelöscht. Dein Konto bleibt bestehen, weil Einträge, die du im Team einer Kampagne erstellt hast, noch darauf verweisen.';

  @override
  String timeThereAndHere(String time, String place, String localTime) {
    return '$time in $place · $localTime hier';
  }

  @override
  String get prayerTimesEnded => 'Deine Gebetszeiten sind vorbei';

  @override
  String get signUpForMore => 'Für weitere Gebetszeiten anmelden';

  @override
  String get leaveThisCampaign => 'Diese Kampagne verlassen';

  @override
  String renewTitle(String name) {
    return 'Weiter für $name beten?';
  }

  @override
  String get renewBody =>
      'Deine Gebetszeiten sind vorbei. Melde dich für weitere an, um weiterzubeten, oder verlasse die Kampagne. Was du gebetet hast, bleibt in deinen früheren Kampagnen.';

  @override
  String get renewNotificationBody =>
      'Deine Gebetszeiten sind vorbei. Melde dich für weitere an oder verlasse die Kampagne.';

  @override
  String leftCampaign(String name) {
    return 'Du hast $name verlassen.';
  }

  @override
  String get switchCampaign => 'Wähle eine Kampagne, für die du beten möchtest';

  @override
  String sharePromptBody(String name) {
    return 'Danke, dass du für $name betest. Wer könnte noch mit dir beten? Lade sie ein, mitzumachen.';
  }

  @override
  String get statsTitle => 'Bisheriges Gebet';

  @override
  String get statsPeople => 'Personen mit Gebetszusage';

  @override
  String get statsSignedUpTotal => 'Angemeldet seit Beginn';

  @override
  String get statsCommitments => 'Gebetszeiten';

  @override
  String get statsPrayers => 'Gebete';

  @override
  String get statsMinutes => 'Zeit im Gebet';

  @override
  String get statsTimeCommitted => 'Eingetragene Zeit';

  @override
  String get statsGroupPrayers => 'In Gruppen gebetet';

  @override
  String get statsPrayingNow => 'Beten gerade';

  @override
  String get storyTitle => 'Erzähl eine Geschichte oder gib uns Feedback';

  @override
  String storyIntro(String site) {
    return 'Hat Gott Gebet erhört, oder passiert gerade etwas, das du erzählen möchtest? Erzähl es dem Team hinter $site.';
  }

  @override
  String get storyLabel => 'Deine Geschichte';

  @override
  String get storyPermissions => 'Wie darf deine Geschichte verwendet werden?';

  @override
  String get storyMayPublish =>
      'Diese Kampagne darf die Geschichte veröffentlichen';

  @override
  String get storyMayPlatform =>
      'Prayer.Tools darf die Geschichte in seinen Mitteilungen verwenden';

  @override
  String get storyNameChoice => 'Wenn sie geteilt wird';

  @override
  String get storyKeepAnonymous => 'Anonym bleiben';

  @override
  String get storyUseName => 'Meinen Namen nennen';

  @override
  String get storySend => 'Geschichte senden';

  @override
  String get storyDone => 'Danke, dass du deine Geschichte erzählt hast!';

  @override
  String contactIntro(String site) {
    return 'Schreib dem Team hinter $site. Es antwortet dir per E-Mail.';
  }

  @override
  String get contactMessage => 'Nachricht';

  @override
  String get contactSend => 'Nachricht senden';

  @override
  String get contactDone =>
      'Danke! Deine Nachricht wurde gesendet. Das Team antwortet dir per E-Mail.';

  @override
  String get signupContactInfo => 'Kontaktdaten';

  @override
  String get signupFirstName => 'Vorname';

  @override
  String get signupWithApple => 'Mit Apple anmelden';

  @override
  String get signupWithGoogle => 'Mit Google anmelden';

  @override
  String get signupConsentTitle => 'In Kontakt bleiben (optional)';

  @override
  String consentSiteUpdates(String site) {
    return 'Ich möchte Neuigkeiten von $site erhalten';
  }

  @override
  String get consentPlatformNews =>
      'Erhalte Neuigkeiten von Prayer.Tools sowie gelegentliche Mitteilungen von GospelAmbition.org';

  @override
  String get requiredQuestions => 'Bitte beantworte die Pflichtfragen.';

  @override
  String get questionRequired => 'Erforderlich';

  @override
  String get chooseOption => 'Auswählen…';

  @override
  String get optionalHint => 'Optional';

  @override
  String get commitmentTitle => 'Gebetszusage';

  @override
  String get whenWillYouPray => 'Wann wirst du beten?';

  @override
  String get howLongWillYouPray => 'Wie lange wirst du beten?';

  @override
  String get howOften => 'Wie oft?';

  @override
  String get dailyOption => 'Täglich';

  @override
  String get datesOption => 'Tage und Uhrzeiten auswählen';

  @override
  String stepOf(String step, String total) {
    return 'Schritt $step von $total';
  }

  @override
  String get pickSlots => 'Bestimmte Tage im Gebetskalender auswählen';

  @override
  String get pickTime => 'Uhrzeit';

  @override
  String get pickDate => 'Datum';

  @override
  String get timeOfDay => 'Tageszeit';

  @override
  String get overnight => 'Nacht';

  @override
  String get morning => 'Morgen';

  @override
  String get afternoon => 'Nachmittag';

  @override
  String get evening => 'Abend';

  @override
  String get slotOpen => 'Noch offen';

  @override
  String get slotCovered => 'Abgedeckt';

  @override
  String get slotSelected => 'Deine Wahl';

  @override
  String get slotCountKey => 'Angemeldete Personen';

  @override
  String get noUpcomingTimes =>
      'Es sind keine kommenden Gebetszeiten verfügbar.';

  @override
  String get pickedTimes => 'Im Kalender ausgewählte Zeiten';

  @override
  String get prayerSchedule => 'Dein Gebetsplan';

  @override
  String timesShownIn(String tz) {
    return 'Zeiten in $tz';
  }

  @override
  String peopleInSlot(String n) {
    return '$n Personen beten';
  }

  @override
  String get todayLabel => 'heute';

  @override
  String get statsTab => 'Statistik';

  @override
  String get seeTheStats => 'Statistik ansehen';

  @override
  String get shareYourStory => 'Teile deine Geschichte';

  @override
  String reportSignedInEmail(String email) {
    return 'Falls wir antworten müssen, schreiben wir an $email.';
  }

  @override
  String get reportConfidential =>
      'Nur das Team von Prayer.Tools sieht deine Meldung und deine E-Mail-Adresse, nicht die Organisatoren der Kampagne. Wenn wir Meldungen für etwas anderes verwenden, entfernen wir vorher deine Daten.';

  @override
  String get signUpWithEmail => 'Mit E-Mail anmelden';

  @override
  String get signupStepBody =>
      'Melde dich an, um deine Kampagnen auf jedem Handy zu behalten und vom Team zu hören. Du kannst das auch überspringen.';

  @override
  String get campaignUnsubscribed => 'Abgemeldet';

  @override
  String get rejoinCampaign => 'Wieder beginnen';

  @override
  String get prayerTimePaused => 'Pausiert';

  @override
  String get pausePrayerTime => 'Diese Gebetszeit pausieren';

  @override
  String get resumePrayerTime => 'Diese Gebetszeit fortsetzen';

  @override
  String get stopPrayerTime => 'Diese Gebetszeit beenden';

  @override
  String get prayerTimePausedNote =>
      'Pausiert: keine Erinnerungen auf diesem Handy oder per E-Mail, bis du sie fortsetzt.';

  @override
  String get phoneRemindersOn => 'Erinnerungen auf diesem Handy: an';

  @override
  String get phoneRemindersOff => 'Erinnerungen auf diesem Handy: aus';

  @override
  String get emailRemindersOn => 'Erinnerungen per E-Mail: an';

  @override
  String get emailRemindersOff => 'Erinnerungen per E-Mail: aus';

  @override
  String get changeNotifications => 'Mitteilungen ändern';

  @override
  String get appNotificationsOff =>
      'Mitteilungen sind in dieser App ausgeschaltet, deshalb erscheinen deine Gebetserinnerungen nicht.';

  @override
  String get turnOn => 'Einschalten';

  @override
  String get notificationsOnThisPhone => 'Mitteilungen auf diesem Handy';

  @override
  String get prayerRemindersOnThisPhone => 'Gebetserinnerungen und Nachrichten';

  @override
  String get prayerRemindersOnThisPhoneHelp =>
      'Erinnerungen zu deinen Gebetszeiten und Nachrichten der Kampagnen, denen du folgst. Um die Erinnerungen einer Gebetszeit zu stoppen, pausiere sie.';

  @override
  String get campaignEmailsHeading => 'Welche Kampagnen dir E-Mails schicken';

  @override
  String get campaignEmailsAll => 'Alle Kampagnen';

  @override
  String get campaignEmailsNone =>
      'Sobald du einer Kampagne folgst, kannst du hier wählen, ob sie dir E-Mails schickt.';

  @override
  String get campaignEmailsAddEmail =>
      'Melde dich mit deiner E-Mail-Adresse an, um Gebetserinnerungen auch per E-Mail zu bekommen.';

  @override
  String get addToCalendar => 'Zum Kalender hinzufügen';

  @override
  String get calendarUnavailable =>
      'Dein Kalender konnte nicht geöffnet werden.';

  @override
  String get nameSaved => 'Dein Name wurde gespeichert.';

  @override
  String get changeEmail => 'E-Mail ändern';

  @override
  String get newEmailAddress => 'Neue E-Mail-Adresse';

  @override
  String changeEmailConfirmFirst(String email) {
    return 'Bestätige zuerst, dass du es bist: Gib den 6-stelligen Code ein, den wir an $email gesendet haben.';
  }

  @override
  String emailChanged(String email) {
    return 'Deine E-Mail-Adresse ist jetzt $email.';
  }

  @override
  String get accountEmailInAdmin =>
      'Die E-Mail-Adresse dieses Kontos wird in der Admin-App geändert.';

  @override
  String get openMyPrayerOnWeb => '„Mein Gebet“ im Web öffnen';

  @override
  String get couldNotSend =>
      'Konnte nicht gesendet werden. Bitte versuche es später erneut.';

  @override
  String get couldNotSendOffline =>
      'Konnte nicht gesendet werden. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get couldNotLoadTimes =>
      'Die Gebetszeiten konnten nicht geladen werden. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get signedUpTitle => 'Du bist angemeldet';

  @override
  String get signedUpThanks => 'Danke, dass du mit uns betest!';

  @override
  String calendarFromPrayerTimes(String screen) {
    return 'Um einen Termin zu deinem Kalender hinzuzufügen, öffne ihn unter „$screen“.';
  }
}
