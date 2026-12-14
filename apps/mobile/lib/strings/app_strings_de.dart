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
  String nPeopleCommitted(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Personen beten',
      one: '1 Person betet',
    );
    return '$_temp0';
  }

  @override
  String get amen => 'Amen';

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
  String get remindMeOnThisPhone => 'Auf diesem Handy erinnern';

  @override
  String get notificationsAreOff =>
      'Mitteilungen sind ausgeschaltet, deshalb erscheint keine Erinnerung.';

  @override
  String get save => 'Speichern';

  @override
  String get delete => 'Löschen';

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
  String get notificationsEnabledStatus =>
      'Mitteilungen sind eingeschaltet. Deine Gebetserinnerungen kommen an.';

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
  String get notificationsEnabled => 'Mitteilungen eingeschaltet';

  @override
  String get notificationsDisabled => 'Mitteilungen ausgeschaltet';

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
  String goalPercent(num percent) {
    return '$percent % des Ziels';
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
  String nCommitments(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Personen haben gebetet',
      one: '1 Person hat gebetet',
    );
    return '$_temp0';
  }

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
  String get reportCampaign => 'Report this campaign';

  @override
  String reportIntro(String name) {
    return 'Tell the Prayer.Tools team what\'s wrong with $name. They will look into it.';
  }

  @override
  String get reportNotPrayer => 'Not a real prayer campaign';

  @override
  String get reportHarmful => 'Offensive or harmful content';

  @override
  String get reportSpam => 'Spam or scam';

  @override
  String get reportOther => 'Something else';

  @override
  String get reportNote => 'Anything else we should know? (optional)';

  @override
  String get reportNoteRequired => 'What is wrong?';

  @override
  String get reportSend => 'Send report';

  @override
  String get reportSent => 'Thank you. Your report was sent.';

  @override
  String get reportOffline =>
      'Could not send your report. Check your connection and try again.';

  @override
  String get reportFailed =>
      'Could not send your report. Please try again later.';

  @override
  String get giveToPrayerTools => 'Give to Prayer.Tools';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get couldNotOpenLink =>
      'Could not open the page. Check your connection and try again.';

  @override
  String get signOut => 'Sign out';

  @override
  String signOutConfirm(String email) {
    return 'Sign out of $email?\n\nYour campaigns, prayer times and prayers stay on your account. This phone starts again from the beginning, and its reminders stop until you sign in again.';
  }

  @override
  String get signOutOffline =>
      'Could not sign out. Check your connection and try again, so nothing waiting to be sent is lost.';

  @override
  String get signOutFailed => 'Could not sign out. Please try again later.';

  @override
  String timeThereAndHere(String time, String place, String localTime) {
    return '$time in $place · $localTime here';
  }

  @override
  String get prayerTimesEnded => 'Your prayer times have ended';

  @override
  String get signUpForMore => 'Sign up for more prayer times';

  @override
  String get leaveThisCampaign => 'Leave this campaign';

  @override
  String renewTitle(String name) {
    return 'Keep praying for $name?';
  }

  @override
  String get renewBody =>
      'Your prayer times have ended. Sign up for more to keep praying, or leave the campaign. What you prayed stays in your past campaigns.';

  @override
  String get renewNotificationBody =>
      'Your prayer times have ended. Sign up for more, or leave the campaign.';

  @override
  String leftCampaign(String name) {
    return 'You left $name.';
  }

  @override
  String get switchCampaign => 'Choose a campaign to pray for';

  @override
  String sharePromptBody(String name) {
    return 'Thank you for praying for $name. Who else could pray with you? Invite them to join.';
  }
}
