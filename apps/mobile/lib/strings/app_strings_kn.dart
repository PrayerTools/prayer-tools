// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_strings.dart';

// ignore_for_file: type=lint

/// The translations for Kannada (`kn`).
class AppStringsKn extends AppStrings {
  AppStringsKn([String locale = 'kn']) : super(locale);

  @override
  String get appName => 'Prayer.Tools';

  @override
  String get home => 'ಮುಖಪುಟ';

  @override
  String get pray => 'ಪ್ರಾರ್ಥಿಸಿ';

  @override
  String get campaigns => 'ಅಭಿಯಾನಗಳು';

  @override
  String nCampaigns(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಅಭಿಯಾನಗಳು',
      one: '1 ಅಭಿಯಾನ',
      zero: 'ಅಭಿಯಾನಗಳಿಲ್ಲ',
    );
    return '$_temp0';
  }

  @override
  String get searchCampaigns => 'ಅಭಿಯಾನಗಳನ್ನು ಹುಡುಕಿ';

  @override
  String get prayerTimes => 'ಪ್ರಾರ್ಥನೆ ಸಮಯಗಳು';

  @override
  String get yourPrayerTimes => 'ನಿಮ್ಮ ಪ್ರಾರ್ಥನೆ ಸಮಯಗಳು';

  @override
  String get settings => 'ಸೆಟ್ಟಿಂಗ್‌ಗಳು';

  @override
  String get accountSection => 'ಖಾತೆ';

  @override
  String get signInIntro =>
      'ನಿಮ್ಮ ಅಭಿಯಾನಗಳು ಮತ್ತು ಪ್ರಾರ್ಥನೆಗಳು ಪ್ರತಿ ಫೋನಿನಲ್ಲಿ ಮತ್ತು prayer.tools ನಲ್ಲಿ ಇರುವಂತೆ ಸೈನ್ ಇನ್ ಮಾಡಿ.';

  @override
  String get signInWithGoogle => 'Google ಮೂಲಕ ಸೈನ್ ಇನ್ ಮಾಡಿ';

  @override
  String get signInWithApple => 'Apple ಮೂಲಕ ಸೈನ್ ಇನ್ ಮಾಡಿ';

  @override
  String get signInWithEmail => 'ಇಮೇಲ್ ಮೂಲಕ ಸೈನ್ ಇನ್ ಮಾಡಿ';

  @override
  String get signIn => 'ಸೈನ್ ಇನ್ ಮಾಡಿ';

  @override
  String get emailAddress => 'ಇಮೇಲ್ ವಿಳಾಸ';

  @override
  String get emailSendCode => 'ನನಗೆ ಕೋಡ್ ಕಳುಹಿಸಿ';

  @override
  String emailCodeSent(String email) {
    return '$email ಗೆ 6 ಅಂಕಿಗಳ ಕೋಡ್ ಕಳುಹಿಸಿದ್ದೇವೆ. ಅದನ್ನು ಇಲ್ಲಿ ನಮೂದಿಸಿ.';
  }

  @override
  String get emailCodeLabel => '6 ಅಂಕಿಗಳ ಕೋಡ್';

  @override
  String get emailCodeWrong =>
      'ಆ ಕೋಡ್ ತಪ್ಪಾಗಿದೆ ಅಥವಾ ಅವಧಿ ಮುಗಿದಿದೆ. ಪರಿಶೀಲಿಸಿ ಅಥವಾ ಹೊಸದನ್ನು ಕೇಳಿ.';

  @override
  String get emailCodeTooMany =>
      'ತುಂಬಾ ಪ್ರಯತ್ನಗಳಾಗಿವೆ. ಸ್ವಲ್ಪ ಸಮಯ ಕಾದು ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String emailCodeTooManyWait(String wait) {
    return 'ತುಂಬಾ ಪ್ರಯತ್ನಗಳಾಗಿವೆ. ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಲು ಉಳಿದಿರುವ ಸಮಯ: $wait.';
  }

  @override
  String get emailResendCode => 'ಹೊಸ ಕೋಡ್ ಕಳುಹಿಸಿ';

  @override
  String emailResendCodeIn(String time) {
    return 'ಹೊಸ ಕೋಡ್ ಕಳುಹಿಸಿ ($time)';
  }

  @override
  String get emailUseAnother => 'ಬೇರೆ ಇಮೇಲ್ ಬಳಸಿ';

  @override
  String get signInNamedNote =>
      'ನೀವು ಅನುಸರಿಸುವ ಅಭಿಯಾನಗಳು ನಿಮ್ಮ ಹೆಸರು ಮತ್ತು ಇಮೇಲ್ ಅನ್ನು ನೋಡುತ್ತವೆ.';

  @override
  String signedInAs(String email) {
    return '$email ಆಗಿ ಸೈನ್ ಇನ್ ಆಗಿದ್ದೀರಿ';
  }

  @override
  String get signInFailed => 'ಸೈನ್ ಇನ್ ಆಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get signInOffline =>
      'ಸೈನ್ ಇನ್ ಮಾಡಲಾಗಲಿಲ್ಲ. ನಿಮ್ಮ ಸಂಪರ್ಕವನ್ನು ಪರಿಶೀಲಿಸಿ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get signInConfirmOnWeb =>
      'ಈ ಖಾತೆಯನ್ನು ಮೊದಲು ವೆಬ್‌ಸೈಟ್‌ನಲ್ಲಿ ದೃಢೀಕರಿಸಬೇಕು. ಅಲ್ಲಿ ಅದೇ Google ಅಥವಾ Apple ಲಾಗಿನ್‌ನೊಂದಿಗೆ ಸೈನ್ ಇನ್ ಮಾಡಿ, ನಂತರ ಇಲ್ಲಿ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get combinedTimesIntro =>
      'ನೀವು ದಿನದಿನಕ್ಕೆ ಪ್ರಾರ್ಥಿಸುವ ಅಭಿಯಾನಕ್ಕೆ ವೆಬ್‌ಸೈಟ್‌ನಲ್ಲಿ ಬೇರೆ ಪ್ರಾರ್ಥನಾ ಸಮಯವಿತ್ತು. ಅದರಲ್ಲಿ ಪ್ರತಿಯೊಬ್ಬರಿಗೂ ಒಂದೇ ಸಮಯ, ಆದ್ದರಿಂದ ನೀವು ಹೆಚ್ಚು ಮುಂದುವರಿದಿದ್ದ ಸಮಯವನ್ನು ಇಟ್ಟುಕೊಂಡಿದ್ದೇವೆ.';

  @override
  String combinedTimeLine(String campaign, String time) {
    return '$campaign: ಈಗ ನೀವು $timeಕ್ಕೆ ಪ್ರಾರ್ಥಿಸುತ್ತೀರಿ';
  }

  @override
  String get combinedTimesChange => 'ಸಮಯ ಬದಲಿಸಿ';

  @override
  String get openWebsite => 'ವೆಬ್‌ಸೈಟ್ ತೆರೆಯಿರಿ';

  @override
  String get language => 'ಭಾಷೆ';

  @override
  String get retry => 'ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ';

  @override
  String get couldNotLoadCampaignsMessage => 'ಅಭಿಯಾನಗಳನ್ನು ಲೋಡ್ ಮಾಡಲಾಗಲಿಲ್ಲ.';

  @override
  String get selectCampaign => 'ಒಂದು ಅಭಿಯಾನವನ್ನು ಆರಿಸಿ';

  @override
  String get deselect => 'ಆಯ್ಕೆ ತೆಗೆಯಿರಿ';

  @override
  String get campaign => 'ಅಭಿಯಾನ';

  @override
  String get couldNotLoadCampaignDetailsMessage =>
      'ಅಭಿಯಾನದ ವಿವರಗಳನ್ನು ಲೋಡ್ ಮಾಡಲಾಗಲಿಲ್ಲ.';

  @override
  String get share => 'ಹಂಚಿಕೊಳ್ಳಿ';

  @override
  String get search => 'ಹುಡುಕಿ';

  @override
  String get appearance => 'ನೋಟ';

  @override
  String get themeSystem => 'ಸಿಸ್ಟಮ್';

  @override
  String get themeLight => 'ಬೆಳಕು';

  @override
  String get themeDark => 'ಗಾಢ';

  @override
  String get campaignsTab => 'ಅಭಿಯಾನಗಳು';

  @override
  String get pauseAndPray => 'ನಿಂತು ಪ್ರಾರ್ಥಿಸಿ';

  @override
  String get select => 'ಆರಿಸಿ';

  @override
  String get selected => 'ಆರಿಸಲಾಗಿದೆ';

  @override
  String get yes => 'ಹೌದು';

  @override
  String get no => 'ಇಲ್ಲ';

  @override
  String get partial => 'ಭಾಗಶಃ';

  @override
  String get status => 'ಸ್ಥಿತಿ';

  @override
  String get amen => 'ಆಮೆನ್';

  @override
  String get timerStart => 'ಪ್ರಾರ್ಥನೆ ಟೈಮರ್ ಪ್ರಾರಂಭಿಸಿ';

  @override
  String get timerPause => 'ಪ್ರಾರ್ಥನೆ ಟೈಮರ್ ವಿರಾಮಗೊಳಿಸಿ';

  @override
  String get timerRestart => 'ಪ್ರಾರ್ಥನೆ ಟೈಮರ್ ಮತ್ತೆ ಪ್ರಾರಂಭಿಸಿ';

  @override
  String get timerLength => 'ಎಷ್ಟು ಹೊತ್ತು ಪ್ರಾರ್ಥಿಸಬೇಕೆಂದು ಆರಿಸಿ';

  @override
  String get timerDone => 'ಮುಗಿಯಿತು';

  @override
  String timerMin(int n) {
    return '$n ನಿಮಿಷ';
  }

  @override
  String get timerSound => 'ಸಮಯ ಮುಗಿದಾಗ ಶಬ್ದ';

  @override
  String get timerNotificationBody => 'ನಿಮ್ಮ ಪ್ರಾರ್ಥನೆಯ ಸಮಯ ಮುಗಿದಿದೆ.';

  @override
  String get groupQuestion => 'ಗುಂಪಾಗಿ ಪ್ರಾರ್ಥಿಸುತ್ತಿದ್ದೀರಾ?';

  @override
  String get groupTellUs => 'ಎಷ್ಟು ಜನ ಎಂದು ತಿಳಿಸಿ';

  @override
  String get groupCount =>
      'ಎಷ್ಟು ಜನರು ಒಟ್ಟಾಗಿ ಪ್ರಾರ್ಥಿಸಿದರು (ನಿಮ್ಮನ್ನೂ ಒಳಗೊಂಡಂತೆ)?';

  @override
  String get groupSubmit => 'ಕಳುಹಿಸಿ';

  @override
  String get groupThanks =>
      'ಕೃತಜ್ಞತೆಗಳು! ನಿಮ್ಮ ಗುಂಪಿನ ಪ್ರಾರ್ಥನೆಗಳನ್ನು ಎಣಿಸಲಾಗಿದೆ.';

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

    return '$minString ರಿಂದ $maxString ವರೆಗಿನ ಸಂಖ್ಯೆಯನ್ನು ನಮೂದಿಸಿ.';
  }

  @override
  String get noCampaignSelected =>
      'ಪ್ರಾರ್ಥಿಸಲು ಪ್ರಾರಂಭಿಸಲು ಒಂದು ಅಭಿಯಾನವನ್ನು ಆರಿಸಿ.';

  @override
  String get couldNotLoadPrayerContent =>
      'ಪ್ರಾರ್ಥನೆಯ ವಿಷಯವನ್ನು ಲೋಡ್ ಮಾಡಲಾಗಲಿಲ್ಲ.';

  @override
  String get noPrayerContentAvailable => 'ಈ ದಿನಕ್ಕೆ ಪ್ರಾರ್ಥನೆ ಇಲ್ಲ.';

  @override
  String get prayerThankYouTitle => 'ಪ್ರಾರ್ಥಿಸಿದ್ದಕ್ಕಾಗಿ ಕೃತಜ್ಞತೆಗಳು';

  @override
  String get prayedToday => 'ಇಂದು ಪ್ರಾರ್ಥಿಸಿದಿರಿ';

  @override
  String get pictureCreditLabel => 'ಚಿತ್ರ ಕೃಪೆ';

  @override
  String get clearSearchLabel => 'ಹುಡುಕಾಟ ತೆರವುಗೊಳಿಸಿ';

  @override
  String get forwardLabel => 'ಮುಂದೆ';

  @override
  String get prayerRecordedAnnouncement => 'ಪ್ರಾರ್ಥನೆ ದಾಖಲಾಗಿದೆ';

  @override
  String prayingWithYou(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಜನರು ಈಗ ಪ್ರಾರ್ಥಿಸುತ್ತಿದ್ದಾರೆ',
    );
    return '$_temp0';
  }

  @override
  String get newPrayerTime => 'ಹೊಸ ಪ್ರಾರ್ಥನೆ ಸಮಯ';

  @override
  String get editPrayerTime => 'ಪ್ರಾರ್ಥನೆ ಸಮಯವನ್ನು ಬದಲಿಸಿ';

  @override
  String signUpToPray(String name) {
    return '$name ಗಾಗಿ ನೀವು ಯಾವಾಗ ಪ್ರಾರ್ಥಿಸುವಿರಿ?';
  }

  @override
  String prayerTimeNumber(int n) {
    return 'ಪ್ರಾರ್ಥನೆ ಸಮಯ $n';
  }

  @override
  String get addAnotherTime => 'ಇನ್ನೊಂದು ಸಮಯ ಸೇರಿಸಿ';

  @override
  String get removeThisTime => 'ಈ ಸಮಯವನ್ನು ತೆಗೆದುಹಾಕಿ';

  @override
  String get timezone => 'ಸಮಯ ವಲಯ';

  @override
  String get save => 'ಉಳಿಸಿ';

  @override
  String get time => 'ಸಮಯ';

  @override
  String get daysOfWeek => 'ವಾರದ ದಿನಗಳು';

  @override
  String get everyDay => 'ಪ್ರತಿದಿನ';

  @override
  String get noDaysSelected => 'ಯಾವುದೇ ದಿನ ಆರಿಸಿಲ್ಲ';

  @override
  String get changeNotSaved =>
      'ಒಂದು ಬದಲಾವಣೆಯನ್ನು Prayer.Tools ನಲ್ಲಿ ಉಳಿಸಲಾಗಲಿಲ್ಲ, ಆದ್ದರಿಂದ ಅದನ್ನು ಹಿಂಪಡೆಯಲಾಗಿದೆ.';

  @override
  String get prayerTimeNotSavedEnded =>
      'ಈ ಅಭಿಯಾನ ಕೊನೆಗೊಂಡಿದೆ, ಆದ್ದರಿಂದ ಪ್ರಾರ್ಥನೆ ಸಮಯವನ್ನು ಉಳಿಸಲಾಗಿಲ್ಲ.';

  @override
  String get prayerTimeNotSavedLimit =>
      'ಒಂದು ಅಭಿಯಾನದಲ್ಲಿ ಗರಿಷ್ಠ 24 ಪ್ರಾರ್ಥನೆ ಸಮಯಗಳಿರಬಹುದು, ಆದ್ದರಿಂದ ಈ ಸಮಯವನ್ನು ಉಳಿಸಲಾಗಿಲ್ಲ.';

  @override
  String get prayerTimeLimitReached =>
      'ಈ ಅಭಿಯಾನದಲ್ಲಿ 24 ಪ್ರಾರ್ಥನೆ ಸಮಯಗಳಿವೆ, ಇದು ಗರಿಷ್ಠ ಮಿತಿ.';

  @override
  String get prayerTimeSaved => 'ಪ್ರಾರ್ಥನೆ ಸಮಯವನ್ನು ಉಳಿಸಲಾಗಿದೆ.';

  @override
  String monthlyOnDay(int day) {
    String _temp0 = intl.Intl.pluralLogic(
      day,
      locale: localeName,
      other: 'ಪ್ರತಿ ತಿಂಗಳ $dayನೇ ದಿನಾಂಕ',
      one: 'ಪ್ರತಿ ತಿಂಗಳ 1ನೇ ದಿನಾಂಕ',
    );
    return '$_temp0';
  }

  @override
  String monthlyOnWeekday(String weekday) {
    return 'ಪ್ರತಿ ತಿಂಗಳ ಮೊದಲ $weekday';
  }

  @override
  String get onChosenDates => 'ಆರಿಸಿದ ದಿನಾಂಕಗಳಂದು';

  @override
  String get dayOfMonth => 'ತಿಂಗಳ ದಿನಾಂಕ';

  @override
  String get prayerLength => 'ಎಷ್ಟು ಹೊತ್ತು';

  @override
  String minutesLabel(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes ನಿಮಿಷಗಳು',
      one: '1 ನಿಮಿಷ',
    );
    return '$_temp0';
  }

  @override
  String get reminderNotificationTitle => 'ಪ್ರಾರ್ಥಿಸುವ ಸಮಯ';

  @override
  String get reminderNotificationBody =>
      'ಇಂದಿನ ಪ್ರಾರ್ಥನೆ ಪ್ರಾರಂಭಿಸಲು Prayer.Tools ತೆರೆಯಿರಿ.';

  @override
  String get notifications => 'ಅಧಿಸೂಚನೆಗಳು';

  @override
  String get notificationsDisabledStatus =>
      'ಅಧಿಸೂಚನೆಗಳು ಆಫ್ ಆಗಿವೆ, ಆದ್ದರಿಂದ ನಿಮ್ಮ ಪ್ರಾರ್ಥನೆ ಜ್ಞಾಪನೆಗಳು ಕಾಣಿಸುವುದಿಲ್ಲ.';

  @override
  String get notificationsHowToEnable =>
      'ಸೆಟ್ಟಿಂಗ್‌ಗಳನ್ನು ತೆರೆಯಲು ಕೆಳಗೆ ಒತ್ತಿ, ನಂತರ Prayer.Tools ಗೆ ಅಧಿಸೂಚನೆಗಳನ್ನು ಅನುಮತಿಸಿ.';

  @override
  String get exactAlarmsDisabledStatus =>
      'Prayer.Tools ಗೆ ನಿಖರ ಅಲಾರಾಂಗಳಿಗೆ ಅನುಮತಿ ಇಲ್ಲ, ಆದ್ದರಿಂದ ನಿಮ್ಮ ಪ್ರಾರ್ಥನೆ ಜ್ಞಾಪನೆಗಳು ಕೆಲವು ನಿಮಿಷ ತಡವಾಗಿ ಬರಬಹುದು.';

  @override
  String get allowExactAlarms => 'ನಿಖರ ಅಲಾರಾಂಗಳನ್ನು ಅನುಮತಿಸಿ';

  @override
  String get exactAlarmsPromptBody =>
      'ನಿಮ್ಮ ಪ್ರಾರ್ಥನೆ ಜ್ಞಾಪನೆಗಳು ಸರಿಯಾದ ಸಮಯಕ್ಕೆ ಬರಲು, Prayer.Tools ನಿಖರ ಅಲಾರಾಂಗಳನ್ನು ಬಳಸಲು ಅನುಮತಿಸಿ.';

  @override
  String get allow => 'ಅನುಮತಿಸಿ';

  @override
  String get notNow => 'ಈಗ ಬೇಡ';

  @override
  String get enableNotifications => 'ಅಧಿಸೂಚನೆಗಳನ್ನು ಆನ್ ಮಾಡಿ';

  @override
  String get openSettings => 'ಸೆಟ್ಟಿಂಗ್‌ಗಳನ್ನು ತೆರೆಯಿರಿ';

  @override
  String get wizardWelcomeTitle => 'Prayer.Tools ಗೆ ಸ್ವಾಗತ';

  @override
  String get wizardWelcomeBody =>
      'ಸ್ಥಳಗಳಿಗಾಗಿ ಮತ್ತು ಜನಾಂಗಗಳಿಗಾಗಿ ನಡೆಯುವ ಪ್ರಾರ್ಥನಾ ಅಭಿಯಾನಗಳಲ್ಲಿ ಸೇರಲು Prayer.Tools ನಿಮಗೆ ಸಹಾಯ ಮಾಡುತ್ತದೆ. ಒಂದು ಅಭಿಯಾನವನ್ನು ಮತ್ತು ಪ್ರಾರ್ಥಿಸುವ ಸಮಯವನ್ನು ಆರಿಸಲು ನಾವು ಸಹಾಯ ಮಾಡುತ್ತೇವೆ.';

  @override
  String get wizardGetStarted => 'ಪ್ರಾರಂಭಿಸಿ';

  @override
  String get wizardChooseCampaignTitle => 'ಒಂದು ಅಭಿಯಾನವನ್ನು ಆರಿಸಿ';

  @override
  String wizardConfirmCampaignTitle(String name) {
    return '$name ಗಾಗಿ ಪ್ರಾರ್ಥಿಸುವಿರಾ?';
  }

  @override
  String get wizardConfirmCampaignBody =>
      'ಈ ಅಭಿಯಾನದ ಪ್ರಾರ್ಥನೆಗಳನ್ನು ನಿಮಗೆ ತೋರಿಸುತ್ತೇವೆ. ಮುಂದೆ, ನೀವು ಯಾವಾಗ ಪ್ರಾರ್ಥಿಸುವಿರಿ ಎಂದು ಆರಿಸಿ. ಇದನ್ನು ನಂತರ ಬದಲಿಸಬಹುದು.';

  @override
  String get wizardPrayerTimeTitle => 'ಪ್ರಾರ್ಥಿಸಲು ಒಂದು ಸಮಯವನ್ನು ಆರಿಸಿ';

  @override
  String wizardPrayerTimeBody(String name) {
    return '$name ಗಾಗಿ ನೀವು ಯಾವಾಗ ಪ್ರಾರ್ಥಿಸುವಿರಿ? ಈ ಫೋನಿನಲ್ಲಿ ನಿಮಗೆ ನೆನಪಿಸಬಹುದು.';
  }

  @override
  String get back => 'ಹಿಂದೆ';

  @override
  String get continueLabel => 'ಮುಂದುವರಿಸಿ';

  @override
  String get skip => 'ಬಿಟ್ಟುಬಿಡಿ';

  @override
  String get enableNotificationsPromptBody =>
      'ಈ ಮಾಹಿತಿಗಳನ್ನು ನಿಮ್ಮ ಫೋನಿನಲ್ಲೂ ಪಡೆಯಲು ಅಧಿಸೂಚನೆಗಳನ್ನು ಆನ್ ಮಾಡಿ.';

  @override
  String get enableNotificationsButton => 'ಅಧಿಸೂಚನೆಗಳನ್ನು ಆನ್ ಮಾಡಿ';

  @override
  String get signUp => 'ಸೈನ್ ಅಪ್ ಮಾಡಿ';

  @override
  String shareMessage(String name) {
    return '$name ಗಾಗಿ ನನ್ನೊಂದಿಗೆ ಪ್ರಾರ್ಥಿಸಿ — Prayer.Tools ಆ್ಯಪ್ ಪಡೆಯಿರಿ:';
  }

  @override
  String get shareLink => 'ಲಿಂಕ್ ಹಂಚಿಕೊಳ್ಳಿ';

  @override
  String scanToPray(String name) {
    return 'ಆ್ಯಪ್ ಪಡೆದು $name ಗಾಗಿ ಪ್ರಾರ್ಥಿಸಲು ಸ್ಕ್ಯಾನ್ ಮಾಡಿ';
  }

  @override
  String appVersion(String version) {
    return 'ಆವೃತ್ತಿ $version';
  }

  @override
  String get previousDay => 'ಹಿಂದಿನ ದಿನ';

  @override
  String get nextDay => 'ಮುಂದಿನ ದಿನ';

  @override
  String get pressBackAgainToExit => 'ನಿರ್ಗಮಿಸಲು ಮತ್ತೆ ಹಿಂದೆ ಒತ್ತಿ';

  @override
  String get cancel => 'ರದ್ದುಮಾಡಿ';

  @override
  String get chooseCampaign => 'ಒಂದು ಅಭಿಯಾನವನ್ನು ಆರಿಸಿ';

  @override
  String get addAnotherCampaign => 'ಇನ್ನೊಂದು ಅಭಿಯಾನ ಸೇರಿಸಿ';

  @override
  String get moreActions => 'ಇನ್ನಷ್ಟು ಆಯ್ಕೆಗಳು';

  @override
  String campaignEndedTitle(String name) {
    return '$name ಕೊನೆಗೊಂಡಿದೆ';
  }

  @override
  String get campaignEndedThanks =>
      'ಪ್ರಾರ್ಥಿಸಿದ್ದಕ್ಕಾಗಿ ಕೃತಜ್ಞತೆಗಳು. ಈ ಅಭಿಯಾನಕ್ಕಾಗಿ ನೀವು ಮಾಡಿದ ಪ್ರತಿಯೊಂದು ಪ್ರಾರ್ಥನೆಯೂ ಕೇಳಲ್ಪಟ್ಟಿದೆ.';

  @override
  String prayersCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಪ್ರಾರ್ಥನೆಗಳು',
      one: '1 ಪ್ರಾರ್ಥನೆ',
    );
    return '$_temp0';
  }

  @override
  String get seeHowItWent => 'ಹೇಗೆ ನಡೆಯಿತು ಎಂದು ನೋಡಿ';

  @override
  String get clearFromHome => 'ಮುಖಪುಟದಿಂದ ತೆಗೆದುಹಾಕಿ';

  @override
  String get pastCampaigns => 'ಹಿಂದಿನ ಅಭಿಯಾನಗಳು';

  @override
  String get noPastCampaigns =>
      'ನೀವು ಪ್ರಾರ್ಥಿಸಿದ ಅಭಿಯಾನಗಳು ಕೊನೆಗೊಂಡ ನಂತರ ಅಥವಾ ನೀವು ಅವುಗಳನ್ನು ಬಿಟ್ಟ ನಂತರ ಇಲ್ಲಿ ಕಾಣಿಸುತ್ತವೆ.';

  @override
  String get showAsGrid => 'ಗ್ರಿಡ್ ಆಗಿ ತೋರಿಸಿ';

  @override
  String get showAsCarousel => 'ಸ್ಲೈಡ್‌ಗಳಾಗಿ ತೋರಿಸಿ';

  @override
  String removeCampaignTitle(String name) {
    return '$name ಗಾಗಿ ಪ್ರಾರ್ಥಿಸುವುದನ್ನು ನಿಲ್ಲಿಸಬೇಕೇ?';
  }

  @override
  String get removeCampaignBody =>
      'ಇದು ನಿಮ್ಮ ಮುಖಪುಟದಿಂದ ತೆಗೆದುಹಾಕಲ್ಪಡುತ್ತದೆ. ಯಾವಾಗ ಬೇಕಾದರೂ ಮತ್ತೆ ಸೇರಿಸಬಹುದು.';

  @override
  String lastPrayerTimeIntro(String name) {
    return 'ಇದು $name ಗಾಗಿ ನಿಮ್ಮ ಕೊನೆಯ ಪ್ರಾರ್ಥನೆ ಸಮಯ.';
  }

  @override
  String removeCampaignPrayerTimes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ಅದರ $count ಪ್ರಾರ್ಥನೆ ಸಮಯಗಳನ್ನು ಅಳಿಸಲಾಗುತ್ತದೆ.',
      one: 'ಅದರ ಪ್ರಾರ್ಥನೆ ಸಮಯವನ್ನು ಅಳಿಸಲಾಗುತ್ತದೆ.',
    );
    return '$_temp0';
  }

  @override
  String get stopPraying => 'ಪ್ರಾರ್ಥಿಸುವುದನ್ನು ನಿಲ್ಲಿಸಿ';

  @override
  String get noPrayerTimesYet => 'ಇನ್ನೂ ಪ್ರಾರ್ಥನೆ ಸಮಯಗಳಿಲ್ಲ';

  @override
  String get reminderCampaign => 'ಅಭಿಯಾನ';

  @override
  String get sortEarliestFirst => 'ಮೊದಲು ಬರುವವು ಮೊದಲು';

  @override
  String get sortByCampaign => 'ಅಭಿಯಾನದ ಪ್ರಕಾರ';

  @override
  String get noCampaignsForPrayerTime =>
      'ಪ್ರಾರ್ಥನೆ ಸಮಯಕ್ಕೆ ಸೈನ್ ಅಪ್ ಮಾಡಲು ಒಂದು ಅಭಿಯಾನವನ್ನು ಆರಿಸಿ.';

  @override
  String reminderNotificationBodyForGroup(String name) {
    return '$name ಗಾಗಿ ಪ್ರಾರ್ಥಿಸಲು Prayer.Tools ತೆರೆಯಿರಿ.';
  }

  @override
  String prayForNextGroup(String name) {
    return '$name ಗಾಗಿ ಪ್ರಾರ್ಥಿಸಿ';
  }

  @override
  String get map => 'ನಕ್ಷೆ';

  @override
  String get filters => 'ಫಿಲ್ಟರ್‌ಗಳು';

  @override
  String get allLanguages => 'ಎಲ್ಲಾ ಭಾಷೆಗಳು';

  @override
  String get allStatuses => 'ಎಲ್ಲಾ ಸ್ಥಿತಿಗಳು';

  @override
  String nSelected(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಆರಿಸಲಾಗಿದೆ',
      one: '1 ಆರಿಸಲಾಗಿದೆ',
      zero: 'ಯಾವುದನ್ನೂ ಆರಿಸಿಲ್ಲ',
    );
    return '$_temp0';
  }

  @override
  String get clear => 'ತೆರವುಗೊಳಿಸಿ';

  @override
  String get done => 'ಆಯಿತು';

  @override
  String get clearFilters => 'ಫಿಲ್ಟರ್‌ಗಳನ್ನು ತೆರವುಗೊಳಿಸಿ';

  @override
  String get chooseDay => 'ಒಂದು ದಿನವನ್ನು ಆರಿಸಿ';

  @override
  String dayNumber(int day) {
    return 'ದಿನ $day';
  }

  @override
  String dayOfTotal(int day, int total) {
    return 'ದಿನ $day / $total';
  }

  @override
  String dayLocked(int day) {
    return 'ದಿನ $day, ಇನ್ನೂ ತೆರೆದಿಲ್ಲ';
  }

  @override
  String dayPrayed(int day) {
    return 'ದಿನ $day, ಪ್ರಾರ್ಥಿಸಲಾಗಿದೆ';
  }

  @override
  String get startsTomorrow => 'ನಾಳೆ ಪ್ರಾರಂಭವಾಗುತ್ತದೆ';

  @override
  String startsInDays(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days ದಿನಗಳಲ್ಲಿ ಪ್ರಾರಂಭವಾಗುತ್ತದೆ',
    );
    return '$_temp0';
  }

  @override
  String get campaignNotStartedTitle => 'ಈ ಅಭಿಯಾನ ಇನ್ನೂ ಪ್ರಾರಂಭವಾಗಿಲ್ಲ';

  @override
  String campaignNotStartedTomorrow(String date) {
    return 'ಇದು $date ರಂದು, ನಾಳೆ ಪ್ರಾರಂಭವಾಗುತ್ತದೆ. ಅದರ ಮೊದಲ ಪ್ರಾರ್ಥನೆ ಆ ದಿನ ಇಲ್ಲಿರುತ್ತದೆ.';
  }

  @override
  String campaignNotStartedBody(String date, num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days ದಿನಗಳಲ್ಲಿ',
    );
    return 'ಇದು $date ರಂದು, $_temp0 ಪ್ರಾರಂಭವಾಗುತ್ತದೆ. ಅದರ ಮೊದಲ ಪ್ರಾರ್ಥನೆ ಆ ದಿನ ಇಲ್ಲಿರುತ್ತದೆ.';
  }

  @override
  String get campaignNotStartedBodyUndated =>
      'ಇದು ಪ್ರಾರಂಭವಾಗುವ ದಿನ ಅದರ ಮೊದಲ ಪ್ರಾರ್ಥನೆ ಇಲ್ಲಿರುತ್ತದೆ.';

  @override
  String get seeCampaignDetails => 'ಅಭಿಯಾನವನ್ನು ನೋಡಿ';

  @override
  String campaignEndedNote(String date) {
    return 'ಈ ಅಭಿಯಾನ $date ರಂದು ಕೊನೆಗೊಂಡಿತು. ಅದರ ಪ್ರಾರ್ಥನೆಗಳನ್ನು ನೀವು ಈಗಲೂ ಓದಬಹುದು.';
  }

  @override
  String get campaignEndedNoteUndated =>
      'ಈ ಅಭಿಯಾನ ಕೊನೆಗೊಂಡಿದೆ. ಅದರ ಪ್ರಾರ್ಥನೆಗಳನ್ನು ನೀವು ಈಗಲೂ ಓದಬಹುದು.';

  @override
  String get campaignFinishedNote =>
      'ಈ ಅಭಿಯಾನದ ಪ್ರತಿದಿನವೂ ನೀವು ಪ್ರಾರ್ಥಿಸಿದ್ದೀರಿ. ಅವುಗಳನ್ನು ಇಲ್ಲಿ ಮತ್ತೆ ಓದಬಹುದು.';

  @override
  String get details => 'ವಿವರಗಳು';

  @override
  String get landingTab => 'ಅಭಿಯಾನ';

  @override
  String get aboutTab => 'ಕುರಿತು';

  @override
  String get campaignType => 'ಪ್ರಕಾರ';

  @override
  String get allTypes => 'ಎಲ್ಲಾ ಪ್ರಕಾರಗಳು';

  @override
  String get templateRamadan => 'ರಂಜಾನ್';

  @override
  String get templateCrisis => 'ಸಂಕಷ್ಟ';

  @override
  String get templateOngoing => 'ನಿರಂತರ';

  @override
  String get templateOther => 'ಇತರೆ';

  @override
  String get stateUpcoming => 'ಮುಂಬರುವುದು';

  @override
  String get stateActive => 'ಈಗ ನಡೆಯುತ್ತಿದೆ';

  @override
  String get stateEnded => 'ಕೊನೆಗೊಂಡಿದೆ';

  @override
  String get campaignFinished => 'ಪೂರ್ಣಗೊಂಡಿದೆ';

  @override
  String get campaignUnavailable => 'ಇನ್ನು ಲಭ್ಯವಿಲ್ಲ';

  @override
  String get removeCampaign => 'ತೆಗೆದುಹಾಕಿ';

  @override
  String get prayerLanguage => 'ಭಾಷೆ';

  @override
  String get prayerLanguageHint =>
      'ಆ್ಯಪ್ ಮತ್ತು ಅದರ ಪ್ರಾರ್ಥನೆಗಳು ತೋರಿಸಲ್ಪಡುವ ಭಾಷೆ. ನೀವು ಬೇರೆ ಭಾಷೆ ಹೊಂದಿಸಿದ ಅಭಿಯಾನ ಅದೇ ಭಾಷೆಯಲ್ಲಿರುತ್ತದೆ.';

  @override
  String get sameAsApp => 'ಆ್ಯಪ್‌ನಂತೆಯೇ';

  @override
  String get sortBy => 'ಕ್ರಮಗೊಳಿಸಿ';

  @override
  String get sortStartingSoonest => 'ಬೇಗ ಪ್ರಾರಂಭವಾಗುವವು';

  @override
  String get sortFurthestFromGoal => 'ಗುರಿಯಿಂದ ದೂರವಿರುವವು';

  @override
  String get sortAlphabetical => 'ಅಕ್ಷರ ಕ್ರಮ';

  @override
  String startsOn(String date) {
    return '$date ರಂದು ಪ್ರಾರಂಭವಾಗುತ್ತದೆ';
  }

  @override
  String endedOn(String date) {
    return '$date ರಂದು ಕೊನೆಗೊಂಡಿತು';
  }

  @override
  String liveUntil(String date) {
    return 'ಈಗ ನಡೆಯುತ್ತಿದೆ · $date ವರೆಗೆ';
  }

  @override
  String get liveNow => 'ಈಗ ನಡೆಯುತ್ತಿದೆ';

  @override
  String get startAnyDay => 'ಯಾವ ದಿನವಾದರೂ ಪ್ರಾರಂಭಿಸಿ';

  @override
  String progressPeople(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n ಜನರು ಪ್ರಾರ್ಥಿಸಲು ಬದ್ಧರಾಗಿದ್ದಾರೆ',
      one: '$n ವ್ಯಕ್ತಿ ಪ್ರಾರ್ಥಿಸಲು ಬದ್ಧರಾಗಿದ್ದಾರೆ',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleUpcoming(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n ಜನರು ಸೈನ್ ಅಪ್ ಮಾಡಿದ್ದಾರೆ',
      one: '$n ವ್ಯಕ್ತಿ ಸೈನ್ ಅಪ್ ಮಾಡಿದ್ದಾರೆ',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleEnded(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n ಜನರು ಪ್ರಾರ್ಥಿಸಿದರು',
      one: '$n ವ್ಯಕ್ತಿ ಪ್ರಾರ್ಥಿಸಿದರು',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleTarget(String n, String target) {
    return '$target ಜನರಲ್ಲಿ $n ಜನರು ಪ್ರಾರ್ಥಿಸಲು ಬದ್ಧರಾಗಿದ್ದಾರೆ';
  }

  @override
  String progressPeopleTargetUpcoming(String n, String target) {
    return '$target ಜನರಲ್ಲಿ $n ಜನರು ಸೈನ್ ಅಪ್ ಮಾಡಿದ್ದಾರೆ';
  }

  @override
  String progressPeopleTargetEnded(String n, String target) {
    return '$target ಜನರಲ್ಲಿ $n ಜನರು ಪ್ರಾರ್ಥಿಸಿದರು';
  }

  @override
  String progressPrayerTime(String minutes, String target) {
    return 'ಪ್ರತಿದಿನ $target ಪೈಕಿ $minutes ಪ್ರಾರ್ಥನೆ';
  }

  @override
  String progressCoverage(String percent) {
    return 'ಸಮಯದ $percent% ಪ್ರಾರ್ಥನೆಯಿಂದ ಆವರಿಸಲ್ಪಟ್ಟಿದೆ';
  }

  @override
  String weekNumber(String n) {
    return 'ವಾರ $n';
  }

  @override
  String weekOfTotal(String n, String total) {
    return 'ವಾರ $n / $total';
  }

  @override
  String monthNumber(String n) {
    return 'ತಿಂಗಳು $n';
  }

  @override
  String monthOfTotal(String n, String total) {
    return 'ತಿಂಗಳು $n / $total';
  }

  @override
  String daysLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n ದಿನಗಳು ಉಳಿದಿವೆ',
      one: '$n ದಿನ ಉಳಿದಿದೆ',
    );
    return '$_temp0';
  }

  @override
  String weeksLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n ವಾರಗಳು ಉಳಿದಿವೆ',
      one: '$n ವಾರ ಉಳಿದಿದೆ',
    );
    return '$_temp0';
  }

  @override
  String monthsLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n ತಿಂಗಳುಗಳು ಉಳಿದಿವೆ',
      one: '$n ತಿಂಗಳು ಉಳಿದಿದೆ',
    );
    return '$_temp0';
  }

  @override
  String get lastDay => 'ಕೊನೆಯ ದಿನ';

  @override
  String get lastWeek => 'ಕೊನೆಯ ವಾರ';

  @override
  String get lastMonth => 'ಕೊನೆಯ ತಿಂಗಳು';

  @override
  String sinceDate(String date) {
    return '$date ರಿಂದ';
  }

  @override
  String peoplePrayingNow(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n ಜನರು ಈಗ ಪ್ರಾರ್ಥಿಸುತ್ತಿದ್ದಾರೆ',
      one: '$n ವ್ಯಕ್ತಿ ಈಗ ಪ್ರಾರ್ಥಿಸುತ್ತಿದ್ದಾರೆ',
    );
    return '$_temp0';
  }

  @override
  String get landingGoalTitle => 'ನಮ್ಮ ಪ್ರಗತಿ';

  @override
  String get landingWhyTitle => 'ನಾವು ಏಕೆ ಪ್ರಾರ್ಥಿಸುತ್ತೇವೆ';

  @override
  String get landingAboutTitle => 'ಈ ಅಭಿಯಾನದ ಬಗ್ಗೆ';

  @override
  String get landingAboutTitleRamadan => 'ರಂಜಾನ್ ಬಗ್ಗೆ';

  @override
  String get landingStoriesTitle => 'ಸಾಕ್ಷಿಗಳು';

  @override
  String get landingHowTitle => 'ಇದು ಹೇಗೆ ಕೆಲಸ ಮಾಡುತ್ತದೆ';

  @override
  String get landingSignupTitle => 'ಪ್ರಾರ್ಥನೆಗೆ ಸೈನ್ ಅಪ್ ಮಾಡಿ';

  @override
  String get landingSignupIntro =>
      'ಪ್ರಾರ್ಥಿಸಲು ಒಂದು ಸಮಯವನ್ನು ಆರಿಸಿ ಮತ್ತು ಜ್ಞಾಪನೆಗಳನ್ನು ಸ್ವೀಕರಿಸಿ.';

  @override
  String get landingTodayTitle => 'ಇಂದಿನ ಪ್ರಾರ್ಥನೆ';

  @override
  String get continuePraying => 'ಮುಂದೆ ಓದಿ ಪ್ರಾರ್ಥಿಸಿ';

  @override
  String get landingShareTitle => 'ಪ್ರಾರ್ಥಿಸಲು ಇತರರನ್ನು ಆಹ್ವಾನಿಸಿ';

  @override
  String get landingShareBody =>
      'ಸ್ನೇಹಿತರು ಒಟ್ಟಾಗಿ ಪ್ರಾರ್ಥಿಸುವಾಗ ಪ್ರಾರ್ಥನೆ ಬೆಳೆಯುತ್ತದೆ. ನಿಮ್ಮೊಂದಿಗೆ ಸೇರಬಹುದಾದ ಯಾರೊಂದಿಗಾದರೂ ಈ ಅಭಿಯಾನವನ್ನು ಹಂಚಿಕೊಳ್ಳಿ.';

  @override
  String get landingContactTitle => 'ನಮ್ಮನ್ನು ಸಂಪರ್ಕಿಸಿ';

  @override
  String get landingContactBody =>
      'ಈ ಅಭಿಯಾನದ ಬಗ್ಗೆ ಪ್ರಶ್ನೆಗಳಿವೆಯೇ, ಅಥವಾ ಪ್ರಾರ್ಥನಾ ಮಾರ್ಗದರ್ಶಿಯಲ್ಲಿ ಅಕ್ಷರದೋಷ ಕಂಡಿತೇ? ನಮಗೆ ಸಂದೇಶ ಕಳುಹಿಸಿ.';

  @override
  String get landingSideNow => 'ಈಗ ಇವೂ ನಡೆಯುತ್ತಿವೆ';

  @override
  String get landingSideSoon => 'ಮುಂಬರುವವು';

  @override
  String get storyAnonymous => 'ಅನಾಮಧೇಯ';

  @override
  String signedUpSince(num count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$date ರಿಂದ $count ಜನರು ಸೈನ್ ಅಪ್ ಮಾಡಿದ್ದಾರೆ',
      one: '$date ರಿಂದ 1 ವ್ಯಕ್ತಿ ಸೈನ್ ಅಪ್ ಮಾಡಿದ್ದಾರೆ',
    );
    return '$_temp0';
  }

  @override
  String get aboutTogetherTitle => 'ನಾವು ಏಕೆ ಒಟ್ಟಾಗಿ ಪ್ರಾರ್ಥಿಸುತ್ತೇವೆ';

  @override
  String get aboutPrayerToolsTitle => 'ಏಕೆ Prayer.Tools';

  @override
  String get aboutPrayerToolsBody =>
      'Prayer.Tools ಪ್ರಾರ್ಥನೆಯ ಮೂಲಕ ಶಿಷ್ಯತ್ವಕ್ಕಾಗಿ ಇದೆ. ನಾವು ಯಾವ ಜನರಿಗಾಗಿ ಮತ್ತು ಸ್ಥಳಗಳಿಗಾಗಿ ಪ್ರಾರ್ಥಿಸುತ್ತೇವೆಯೋ ಅವುಗಳನ್ನು ಪ್ರಾರ್ಥನೆ ಬದಲಾಯಿಸುತ್ತದೆ, ಮತ್ತು ನಾವು ಪ್ರಾರ್ಥಿಸುವಾಗ ಅದು ನಮ್ಮನ್ನೂ ಬದಲಾಯಿಸುತ್ತದೆ. ಒಂದು ಜನಾಂಗ, ಸ್ಥಳ ಅಥವಾ ಘಟನೆಯ ಭಾರವನ್ನು ಹೃದಯದಲ್ಲಿ ಹೊತ್ತಿರುವ ಯಾರಾದರೂ ಇತರರನ್ನು ಪ್ರಾರ್ಥನೆಗಾಗಿ ಒಟ್ಟುಗೂಡಿಸಲು, ಮತ್ತು ಸತ್ಯವೇದಾನುಸಾರವಾಗಿಯೂ ಕಾರ್ಯತಂತ್ರದಿಂದಲೂ ಪ್ರಾರ್ಥಿಸಲು ಅವರಿಗೆ ಸಹಾಯ ಮಾಡಲು ನಾವು ಪ್ರಾರ್ಥನಾ ಅಭಿಯಾನಗಳನ್ನು ನಿರ್ಮಿಸಿದ್ದೇವೆ.\n\nPrayer.Tools ಪ್ರತಿಯೊಂದು ಅಭಿಯಾನಕ್ಕೂ ಉಚಿತವಾಗಿದೆ. ಇದು ಪರಲೋಕದ ಆರ್ಥಿಕತೆಯಲ್ಲಿ ನಡೆಯುತ್ತದೆ: ನಾವು ಉಚಿತವಾಗಿ ಹೊಂದಿದಂತೆಯೇ (ಮತ್ತಾಯ 10:8), ಇತರರು ಈ ಸಾಧನಗಳನ್ನು ಉಚಿತವಾಗಿ ಬಳಸಲೆಂದು ಜನರು ತಮ್ಮ ಸಮಯ, ಕೌಶಲ್ಯ ಮತ್ತು ಹಣವನ್ನು ಕೊಡುತ್ತಾರೆ. ಈ ಸಾಧನಗಳು ನಿಮಗೆ ಪ್ರಾರ್ಥಿಸಲು ಸಹಾಯ ಮಾಡಿದರೆ, ಕಾಣಿಕೆ ನೀಡುವ ಮೂಲಕ ನೀವೂ ಇದರಲ್ಲಿ ಪಾಲುಗಾರರಾಗಬಹುದು.';

  @override
  String get betweenThanks => 'ಪ್ರಾರ್ಥಿಸಿದ್ದಕ್ಕಾಗಿ ಕೃತಜ್ಞತೆಗಳು';

  @override
  String get betweenEnded => 'ಈ ಅಭಿಯಾನ ಕೊನೆಗೊಂಡಿದೆ.';

  @override
  String get betweenCtaDefault => 'ಮುಂದುವರಿಸಿ';

  @override
  String betweenKeepPraying(String campaign) {
    return '$campaign ಜೊತೆ ಪ್ರಾರ್ಥನೆ ಮುಂದುವರಿಸಿ';
  }

  @override
  String betweenStillPraying(String campaign) {
    return 'ನೀವು ಇನ್ನೂ $campaign ಜೊತೆ ಪ್ರಾರ್ಥಿಸುತ್ತಿದ್ದೀರಿ.';
  }

  @override
  String get betweenGuide => 'ಪ್ರಾರ್ಥನಾ ಮಾರ್ಗದರ್ಶಿಯನ್ನು ಓದಿ';

  @override
  String get betweenResults => 'ಅಂತಿಮ ಫಲಿತಾಂಶಗಳು';

  @override
  String betweenAgainTitle(String campaign) {
    return '$campaign ಮತ್ತೆ ನಡೆಯುತ್ತಿದೆ';
  }

  @override
  String get betweenNotifyTitle => 'ಈ ಅಭಿಯಾನ ಮತ್ತೆ ನಡೆಯುವಾಗ ನನಗೆ ತಿಳಿಸಿ';

  @override
  String get betweenNotifyButton => 'ನನಗೆ ತಿಳಿಸಿ';

  @override
  String get notifyAsked =>
      'ಇದು ಮತ್ತೆ ನಡೆದಾಗ ಈ ಫೋನ್‌ಗೆ ಅಧಿಸೂಚನೆ ಕಳುಹಿಸುತ್ತೇವೆ.';

  @override
  String get notifyAskedEmail =>
      'ಇದು ಮತ್ತೆ ನಡೆದಾಗ ನಿಮಗೆ ಅಧಿಸೂಚನೆ ಮತ್ತು ಇಮೇಲ್ ಕಳುಹಿಸುತ್ತೇವೆ.';

  @override
  String get notifyAddEmail => 'ನನಗೆ ಇಮೇಲ್ ಸಹ ಮಾಡಿ';

  @override
  String notifyEmailNote(String email, String site) {
    return '$email ಗೂ ಬರೆಯುತ್ತೇವೆ, ಮತ್ತು $site ನಿಮಗೆ ತನ್ನ ಸುದ್ದಿಗಳನ್ನು ಕಳುಹಿಸಬಹುದು.';
  }

  @override
  String notifyEmailIntro(String site) {
    return 'ಈ ಅಭಿಯಾನ ಮತ್ತೆ ನಡೆದಾಗ ನಿಮಗೆ ಇಮೇಲ್ ಮಾಡುತ್ತೇವೆ, ಮತ್ತು $site ನಿಮಗೆ ತನ್ನ ಸುದ್ದಿಗಳನ್ನು ಕಳುಹಿಸಬಹುದು. ನಿಮ್ಮ ಇಮೇಲ್ ನಿಮ್ಮನ್ನು ಸೈನ್ ಇನ್ ಸಹ ಮಾಡುತ್ತದೆ, ಇದರಿಂದ ನಿಮ್ಮ ಅಭಿಯಾನಗಳು ಮತ್ತು ಪ್ರಾರ್ಥನೆಗಳು ಉಳಿಯುತ್ತವೆ.';
  }

  @override
  String get notifyOffline =>
      'ನಿಮ್ಮ ವಿನಂತಿಯನ್ನು ಕಳುಹಿಸಲಾಗಲಿಲ್ಲ. ಸಂಪರ್ಕವನ್ನು ಪರಿಶೀಲಿಸಿ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get notifyFailed =>
      'ನಿಮ್ಮ ವಿನಂತಿಯನ್ನು ಕಳುಹಿಸಲಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು ನಂತರ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get openCampaign => 'ಇನ್ನಷ್ಟು ತಿಳಿಯಿರಿ';

  @override
  String get feedback => 'ಅಭಿಪ್ರಾಯ';

  @override
  String get sendFeedback => 'ಅಭಿಪ್ರಾಯ ಕಳುಹಿಸಿ';

  @override
  String get feedbackIntro =>
      'ಸಮಸ್ಯೆ ಕಂಡಿತೇ ಅಥವಾ ಹೊಸ ಆಲೋಚನೆ ಇದೆಯೇ? Prayer.Tools ತಂಡಕ್ಕೆ ತಿಳಿಸಿ.';

  @override
  String get feedbackProblem => 'ಸಮಸ್ಯೆ';

  @override
  String get feedbackIdea => 'ಆಲೋಚನೆ';

  @override
  String get feedbackProblemLabel => 'ಏನು ತಪ್ಪಾಯಿತು?';

  @override
  String get feedbackIdeaLabel => 'ನಿಮ್ಮ ಆಲೋಚನೆ ಏನು?';

  @override
  String get feedbackYourName => 'ನಿಮ್ಮ ಹೆಸರು';

  @override
  String get feedbackYourEmail => 'ನಿಮ್ಮ ಇಮೇಲ್ (ಐಚ್ಛಿಕ)';

  @override
  String get feedbackEmailHint => 'ನಾವು ನಿಮಗೆ ಉತ್ತರಿಸಲು';

  @override
  String get feedbackSend => 'ಕಳುಹಿಸಿ';

  @override
  String get feedbackScreenshot => 'ಈ ಪರದೆಯ ಸ್ಕ್ರೀನ್‌ಶಾಟ್';

  @override
  String get feedbackIncludeScreenshot => 'ಸ್ಕ್ರೀನ್‌ಶಾಟ್ ಸೇರಿಸಿ';

  @override
  String get feedbackScreenshotHint => 'ನೀವು ಇದ್ದ ಪರದೆಯದು';

  @override
  String get feedbackDetailsIncluded =>
      'ಇದನ್ನು ಪರಿಶೀಲಿಸಲು ನಮಗೆ ಸಹಾಯವಾಗುವಂತೆ, ನಿಮ್ಮ ಆ್ಯಪ್ ಆವೃತ್ತಿ, ಸಾಧನದ ಮಾದರಿ ಮತ್ತು ನೀವು ಇದ್ದ ಪರದೆಯನ್ನೂ ಇದರೊಂದಿಗೆ ಕಳುಹಿಸಲಾಗುತ್ತದೆ.';

  @override
  String get feedbackSent => 'ಧನ್ಯವಾದಗಳು! ನಿಮ್ಮ ಅಭಿಪ್ರಾಯ ಕಳುಹಿಸಲಾಗಿದೆ.';

  @override
  String get feedbackOffline =>
      'ನಿಮ್ಮ ಅಭಿಪ್ರಾಯವನ್ನು ಕಳುಹಿಸಲಾಗಲಿಲ್ಲ. ನಿಮ್ಮ ಸಂಪರ್ಕವನ್ನು ಪರಿಶೀಲಿಸಿ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get feedbackTooMany =>
      'ನೀವು ಸ್ವಲ್ಪ ಸಮಯದಲ್ಲಿ ಹಲವು ಬಾರಿ ಕಳುಹಿಸಿದ್ದೀರಿ. ದಯವಿಟ್ಟು ಒಂದು ನಿಮಿಷದ ನಂತರ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get feedbackInvalidEmail =>
      'ದಯವಿಟ್ಟು ನಿಮ್ಮ ಇಮೇಲ್ ವಿಳಾಸವನ್ನು ಪರಿಶೀಲಿಸಿ.';

  @override
  String get feedbackFailed =>
      'ನಿಮ್ಮ ಅಭಿಪ್ರಾಯವನ್ನು ಕಳುಹಿಸಲಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು ನಂತರ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String prayedMinutes(int minutes) {
    return '$minutes ನಿಮಿಷ';
  }

  @override
  String prayedHours(int hours) {
    return '$hours ಗಂ';
  }

  @override
  String prayedHoursMinutes(int hours, int minutes) {
    return '$hours ಗಂ $minutes ನಿಮಿಷ';
  }

  @override
  String get landingHowStep1 => 'ಪ್ರಾರ್ಥನೆಗೆ ಸೈನ್ ಅಪ್ ಮಾಡಿ';

  @override
  String get landingHowStep2 => 'ಜ್ಞಾಪನೆಗಳನ್ನು ಸ್ವೀಕರಿಸಿ';

  @override
  String get landingHowStep3 => 'ಪ್ರಾರ್ಥನೆಯಲ್ಲಿ ಸಮಯ ಕಳೆಯಿರಿ';

  @override
  String get landingHowStep4 => 'ಪ್ರಾರ್ಥಿಸುವಾಗ ದೇವರ ಸನ್ನಿಧಿಯನ್ನು ಅನುಭವಿಸಿ';

  @override
  String get reportCampaign => 'ಈ ಅಭಿಯಾನವನ್ನು ವರದಿ ಮಾಡಿ';

  @override
  String reportIntro(String name) {
    return '$name ನಲ್ಲಿ ಏನು ತಪ್ಪಾಗಿದೆ ಎಂದು Prayer.Tools ತಂಡಕ್ಕೆ ತಿಳಿಸಿ. ಅವರು ಅದನ್ನು ಪರಿಶೀಲಿಸುತ್ತಾರೆ.';
  }

  @override
  String get reportReason => 'ನೀವು ಇದನ್ನು ಏಕೆ ವರದಿ ಮಾಡುತ್ತಿದ್ದೀರಿ?';

  @override
  String get reportNotPrayer => 'ಇದು ನಿಜವಾದ ಪ್ರಾರ್ಥನಾ ಅಭಿಯಾನವಲ್ಲ';

  @override
  String get reportHarmful => 'ಆಕ್ಷೇಪಾರ್ಹ ಅಥವಾ ಹಾನಿಕಾರಕ ವಿಷಯ';

  @override
  String get reportSpam => 'ಸ್ಪ್ಯಾಮ್ ಅಥವಾ ವಂಚನೆ';

  @override
  String get reportOther => 'ಬೇರೆ ಏನಾದರೂ';

  @override
  String get reportNote => 'ನಾವು ತಿಳಿದುಕೊಳ್ಳಬೇಕಾದ ಬೇರೆ ಏನಾದರೂ ಇದೆಯೇ? (ಐಚ್ಛಿಕ)';

  @override
  String get reportNoteRequired => 'ಏನು ತಪ್ಪಾಗಿದೆ?';

  @override
  String get reportSend => 'ವರದಿ ಕಳುಹಿಸಿ';

  @override
  String get reportSent => 'ಧನ್ಯವಾದಗಳು. ನಿಮ್ಮ ವರದಿಯನ್ನು ಕಳುಹಿಸಲಾಗಿದೆ.';

  @override
  String get reportOffline =>
      'ನಿಮ್ಮ ವರದಿಯನ್ನು ಕಳುಹಿಸಲಾಗಲಿಲ್ಲ. ನಿಮ್ಮ ಸಂಪರ್ಕವನ್ನು ಪರಿಶೀಲಿಸಿ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get reportFailed =>
      'ನಿಮ್ಮ ವರದಿಯನ್ನು ಕಳುಹಿಸಲಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು ನಂತರ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get giveToPrayerTools => 'Prayer.Tools ಗೆ ದೇಣಿಗೆ ನೀಡಿ';

  @override
  String get privacyPolicy => 'ಗೌಪ್ಯತಾ ನೀತಿ';

  @override
  String get couldNotOpenLink =>
      'ಪುಟವನ್ನು ತೆರೆಯಲಾಗಲಿಲ್ಲ. ನಿಮ್ಮ ಸಂಪರ್ಕವನ್ನು ಪರಿಶೀಲಿಸಿ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get signOut => 'ಸೈನ್ ಔಟ್ ಮಾಡಿ';

  @override
  String signOutConfirm(String email) {
    return '$email ನಿಂದ ಸೈನ್ ಔಟ್ ಮಾಡಬೇಕೇ?\n\nನಿಮ್ಮ ಅಭಿಯಾನಗಳು, ಪ್ರಾರ್ಥನೆ ಸಮಯಗಳು ಮತ್ತು ಪ್ರಾರ್ಥನೆಗಳು ನಿಮ್ಮ ಖಾತೆಯಲ್ಲಿ ಉಳಿಯುತ್ತವೆ. ಈ ಫೋನ್ ಮತ್ತೆ ಮೊದಲಿನಿಂದ ಪ್ರಾರಂಭವಾಗುತ್ತದೆ, ಮತ್ತು ನೀವು ಮತ್ತೆ ಸೈನ್ ಇನ್ ಮಾಡುವವರೆಗೆ ಅದರ ಜ್ಞಾಪನೆಗಳು ನಿಲ್ಲುತ್ತವೆ.';
  }

  @override
  String get signOutOffline =>
      'ಸೈನ್ ಔಟ್ ಮಾಡಲಾಗಲಿಲ್ಲ. ಕಳುಹಿಸಲು ಕಾಯುತ್ತಿರುವ ಯಾವುದೂ ಕಳೆದುಹೋಗದಂತೆ ನಿಮ್ಮ ಸಂಪರ್ಕವನ್ನು ಪರಿಶೀಲಿಸಿ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get signOutFailed =>
      'ಸೈನ್ ಔಟ್ ಮಾಡಲಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು ನಂತರ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get downloadMyData => 'ನನ್ನ ಡೇಟಾ ಡೌನ್‌ಲೋಡ್ ಮಾಡಿ';

  @override
  String get downloadMyDataFailed =>
      'ನಿಮ್ಮ ಡೇಟಾವನ್ನು ಡೌನ್‌ಲೋಡ್ ಮಾಡಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ನಿಮ್ಮ ಸಂಪರ್ಕವನ್ನು ಪರಿಶೀಲಿಸಿ ಮತ್ತು ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get deleteMyAccount => 'ನನ್ನ ಖಾತೆಯನ್ನು ಅಳಿಸಿ';

  @override
  String get deleteAccountConfirmTitle => 'ನಿಮ್ಮ ಖಾತೆಯನ್ನು ಅಳಿಸಬೇಕೇ?';

  @override
  String get deleteAccountConfirmBody =>
      'ಇದು ಪ್ರತಿಯೊಂದು ಅಭಿಯಾನದಿಂದ ನಿಮ್ಮ ಹೆಸರು, ಇಮೇಲ್ ಮತ್ತು ಜ್ಞಾಪನೆಗಳನ್ನು ತೆಗೆದುಹಾಕುತ್ತದೆ. ನೀವು ಮಾಡಿದ ಪ್ರಾರ್ಥನೆಗಳು ಪ್ರತಿ ಅಭಿಯಾನದ ಒಟ್ಟು ಎಣಿಕೆಯಲ್ಲಿ ಉಳಿಯುತ್ತವೆ, ಆದರೆ ಅವು ನಿಮ್ಮೊಂದಿಗೆ ಜೋಡಣೆಯಾಗಿರುವುದಿಲ್ಲ. ಇದನ್ನು ರದ್ದುಗೊಳಿಸಲು ಸಾಧ್ಯವಿಲ್ಲ.';

  @override
  String deleteAccountKeepsChampion(String sites) {
    return 'ನೀವು $sites ನ ಅಭಿಯಾನ ನಾಯಕರಾಗಿರುವುದರಿಂದ ನಿಮ್ಮ ಖಾತೆ ಉಳಿಯುತ್ತದೆ.';
  }

  @override
  String get deleteAccountKeepsAdmin =>
      'Prayer.Tools ನಿರ್ವಾಹಕ ಆ್ಯಪ್‌ಗೆ ಸೈನ್ ಇನ್ ಮಾಡಲು ನೀವು ಇದನ್ನು ಬಳಸುವುದರಿಂದ ನಿಮ್ಮ ಖಾತೆ ಉಳಿಯುತ್ತದೆ.';

  @override
  String get deleteAccountFailed =>
      'ನಿಮ್ಮ ಖಾತೆಯನ್ನು ಅಳಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ನಿಮ್ಮ ಸಂಪರ್ಕವನ್ನು ಪರಿಶೀಲಿಸಿ ಮತ್ತು ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get accountDeleted => 'ನಿಮ್ಮ ಡೇಟಾವನ್ನು ಅಳಿಸಲಾಗಿದೆ.';

  @override
  String get accountDeletedKeptOperator =>
      'ನಿಮ್ಮ ಡೇಟಾವನ್ನು ಅಳಿಸಲಾಗಿದೆ. ನೀವು Prayer.Tools ಆಪರೇಟರ್ ಆಗಿರುವುದರಿಂದ ನಿಮ್ಮ ಖಾತೆ ಉಳಿದಿದೆ.';

  @override
  String get accountDeletedKeptTeam =>
      'ನಿಮ್ಮ ಡೇಟಾವನ್ನು ಅಳಿಸಲಾಗಿದೆ. ನೀವು ಒಂದು ಅಭಿಯಾನದ ತಂಡದಲ್ಲಿರುವುದರಿಂದ ನಿಮ್ಮ ಖಾತೆ ಉಳಿದಿದೆ. ನಿರ್ವಾಹಕ ಆ್ಯಪ್‌ನ ನಿಮ್ಮ ಖಾತೆ ಪುಟದಿಂದ ನೀವು ಅದನ್ನು ಅಳಿಸಬಹುದು.';

  @override
  String get accountDeletedKeptAdminSignIn =>
      'ನಿಮ್ಮ ಡೇಟಾವನ್ನು ಅಳಿಸಲಾಗಿದೆ. ನೀವು ಪಾಸ್‌ವರ್ಡ್ ಅಥವಾ Apple ಬಳಸಿ ಈ ಖಾತೆಯೊಂದಿಗೆ ನಿರ್ವಾಹಕ ಆ್ಯಪ್‌ಗೆ ಸೈನ್ ಇನ್ ಮಾಡುವುದರಿಂದ ನಿಮ್ಮ ಖಾತೆ ಉಳಿದಿದೆ. ನಿರ್ವಾಹಕ ಆ್ಯಪ್‌ನ ನಿಮ್ಮ ಖಾತೆ ಪುಟದಿಂದ ನೀವು ಅದನ್ನು ಅಳಿಸಬಹುದು.';

  @override
  String get accountDeletedKeptRecords =>
      'ನಿಮ್ಮ ಡೇಟಾವನ್ನು ಅಳಿಸಲಾಗಿದೆ. ಅಭಿಯಾನದ ತಂಡದಲ್ಲಿ ನೀವು ರಚಿಸಿದ ದಾಖಲೆಗಳು ಇನ್ನೂ ಅದನ್ನು ಸೂಚಿಸುವುದರಿಂದ ನಿಮ್ಮ ಖಾತೆ ಉಳಿದಿದೆ.';

  @override
  String timeThereAndHere(String time, String place, String localTime) {
    return '$place ನಲ್ಲಿ $time · ಇಲ್ಲಿ $localTime';
  }

  @override
  String get prayerTimesEnded => 'ನಿಮ್ಮ ಪ್ರಾರ್ಥನೆ ಸಮಯಗಳು ಮುಗಿದಿವೆ';

  @override
  String get signUpForMore => 'ಇನ್ನಷ್ಟು ಪ್ರಾರ್ಥನೆ ಸಮಯಗಳಿಗೆ ಸೈನ್ ಅಪ್ ಮಾಡಿ';

  @override
  String get leaveThisCampaign => 'ಈ ಅಭಿಯಾನವನ್ನು ಬಿಡಿ';

  @override
  String renewTitle(String name) {
    return '$name ಗಾಗಿ ಪ್ರಾರ್ಥಿಸುವುದನ್ನು ಮುಂದುವರಿಸುವಿರಾ?';
  }

  @override
  String get renewBody =>
      'ನಿಮ್ಮ ಪ್ರಾರ್ಥನೆ ಸಮಯಗಳು ಮುಗಿದಿವೆ. ಪ್ರಾರ್ಥಿಸುವುದನ್ನು ಮುಂದುವರಿಸಲು ಇನ್ನಷ್ಟು ಸಮಯಗಳಿಗೆ ಸೈನ್ ಅಪ್ ಮಾಡಿ, ಅಥವಾ ಅಭಿಯಾನವನ್ನು ಬಿಡಿ. ನೀವು ಮಾಡಿದ ಪ್ರಾರ್ಥನೆಗಳು ನಿಮ್ಮ ಹಿಂದಿನ ಅಭಿಯಾನಗಳಲ್ಲಿ ಉಳಿಯುತ್ತವೆ.';

  @override
  String get renewNotificationBody =>
      'ನಿಮ್ಮ ಪ್ರಾರ್ಥನೆ ಸಮಯಗಳು ಮುಗಿದಿವೆ. ಇನ್ನಷ್ಟು ಸಮಯಗಳಿಗೆ ಸೈನ್ ಅಪ್ ಮಾಡಿ, ಅಥವಾ ಅಭಿಯಾನವನ್ನು ಬಿಡಿ.';

  @override
  String leftCampaign(String name) {
    return 'ನೀವು $name ಅನ್ನು ಬಿಟ್ಟಿದ್ದೀರಿ.';
  }

  @override
  String get switchCampaign => 'ಪ್ರಾರ್ಥಿಸಲು ಒಂದು ಅಭಿಯಾನವನ್ನು ಆರಿಸಿ';

  @override
  String sharePromptBody(String name) {
    return '$name ಗಾಗಿ ಪ್ರಾರ್ಥಿಸಿದ್ದಕ್ಕಾಗಿ ಕೃತಜ್ಞತೆಗಳು. ನಿಮ್ಮೊಂದಿಗೆ ಬೇರೆ ಯಾರು ಪ್ರಾರ್ಥಿಸಬಹುದು? ಸೇರಲು ಅವರನ್ನು ಆಹ್ವಾನಿಸಿ.';
  }

  @override
  String get statsTitle => 'ಇಲ್ಲಿಯವರೆಗಿನ ಪ್ರಾರ್ಥನೆ';

  @override
  String get statsPeople => 'ಪ್ರಾರ್ಥಿಸಲು ಬದ್ಧರಾದ ಜನರು';

  @override
  String get statsSignedUpTotal => 'ಆರಂಭದಿಂದ ಸೈನ್ ಅಪ್ ಮಾಡಿದವರು';

  @override
  String get statsCommitments => 'ಪ್ರಾರ್ಥನೆ ಸಮಯಗಳು';

  @override
  String get statsPrayers => 'ಪ್ರಾರ್ಥನೆಗಳು';

  @override
  String get statsMinutes => 'ಪ್ರಾರ್ಥನೆಯಲ್ಲಿ ಕಳೆದ ಸಮಯ';

  @override
  String get statsTimeCommitted => 'ಸಮರ್ಪಿಸಿದ ಸಮಯ';

  @override
  String get statsGroupPrayers => 'ಗುಂಪುಗಳಲ್ಲಿ ಪ್ರಾರ್ಥಿಸಿದ್ದು';

  @override
  String get statsPrayingNow => 'ಈಗ ಪ್ರಾರ್ಥಿಸುತ್ತಿರುವವರು';

  @override
  String get storyTitle => 'ಸಾಕ್ಷಿ ಅಥವಾ ಅಭಿಪ್ರಾಯವನ್ನು ಹಂಚಿಕೊಳ್ಳಿ';

  @override
  String storyIntro(String site) {
    return 'ದೇವರು ಪ್ರಾರ್ಥನೆಗೆ ಉತ್ತರ ನೀಡಿದ್ದಾರೆಯೇ, ಅಥವಾ ನೀವು ಹಂಚಿಕೊಳ್ಳಲು ಬಯಸುವ ಏನಾದರೂ ನಡೆಯುತ್ತಿದೆಯೇ? $site ತಂಡಕ್ಕೆ ತಿಳಿಸಿ.';
  }

  @override
  String get storyLabel => 'ನಿಮ್ಮ ಸಾಕ್ಷಿ';

  @override
  String get storyPermissions => 'ನಿಮ್ಮ ಸಾಕ್ಷಿಯನ್ನು ಹೇಗೆ ಬಳಸಬಹುದು?';

  @override
  String get storyMayPublish => 'ಈ ಅಭಿಯಾನವು ಈ ಸಾಕ್ಷಿಯನ್ನು ಪ್ರಕಟಿಸಬಹುದು';

  @override
  String get storyMayPlatform =>
      'Prayer.Tools ತನ್ನ ಸಂವಹನಗಳಲ್ಲಿ ಈ ಸಾಕ್ಷಿಯನ್ನು ಬಳಸಬಹುದು';

  @override
  String get storyNameChoice => 'ಇದನ್ನು ಹಂಚಿಕೊಂಡರೆ';

  @override
  String get storyKeepAnonymous => 'ನನ್ನ ಹೆಸರನ್ನು ಗೌಪ್ಯವಾಗಿಡಿ';

  @override
  String get storyUseName => 'ನನ್ನ ಹೆಸರನ್ನು ಬಳಸಿ';

  @override
  String get storySend => 'ಸಾಕ್ಷಿ ಕಳುಹಿಸಿ';

  @override
  String get storyDone => 'ನಿಮ್ಮ ಸಾಕ್ಷಿಯನ್ನು ಹಂಚಿಕೊಂಡಿದ್ದಕ್ಕಾಗಿ ಕೃತಜ್ಞತೆಗಳು!';

  @override
  String contactIntro(String site) {
    return '$site ತಂಡಕ್ಕೆ ಬರೆಯಿರಿ. ಅವರು ಇಮೇಲ್ ಮೂಲಕ ಉತ್ತರಿಸುತ್ತಾರೆ.';
  }

  @override
  String get contactMessage => 'ಸಂದೇಶ';

  @override
  String get contactSend => 'ಸಂದೇಶ ಕಳುಹಿಸಿ';

  @override
  String get contactDone =>
      'ಕೃತಜ್ಞತೆಗಳು! ನಿಮ್ಮ ಸಂದೇಶವನ್ನು ಕಳುಹಿಸಲಾಗಿದೆ. ತಂಡವು ಇಮೇಲ್ ಮೂಲಕ ಉತ್ತರಿಸುತ್ತದೆ.';

  @override
  String get signupContactInfo => 'ಸಂಪರ್ಕ ಮಾಹಿತಿ';

  @override
  String get signupFirstName => 'ಮೊದಲ ಹೆಸರು';

  @override
  String get signupWithApple => 'Apple ಮೂಲಕ ಸೈನ್ ಅಪ್ ಮಾಡಿ';

  @override
  String get signupWithGoogle => 'Google ಮೂಲಕ ಸೈನ್ ಅಪ್ ಮಾಡಿ';

  @override
  String get signupConsentTitle => 'ಸಂಪರ್ಕದಲ್ಲಿರಿ (ಐಚ್ಛಿಕ)';

  @override
  String consentSiteUpdates(String site) {
    return '$site ನಿಂದ ನನಗೆ ಹೊಸ ಮಾಹಿತಿ ಕಳುಹಿಸಿ';
  }

  @override
  String get consentPlatformNews =>
      'Prayer.Tools ನಿಂದ ಸುದ್ದಿಗಳನ್ನು ಮತ್ತು GospelAmbition.org ನಿಂದ ಸಾಂದರ್ಭಿಕ ಸಂವಹನಗಳನ್ನು ಸ್ವೀಕರಿಸಿ';

  @override
  String get requiredQuestions => 'ದಯವಿಟ್ಟು ಅಗತ್ಯವಿರುವ ಪ್ರಶ್ನೆಗಳಿಗೆ ಉತ್ತರಿಸಿ.';

  @override
  String get questionRequired => 'ಅಗತ್ಯವಿದೆ';

  @override
  String get chooseOption => 'ಆರಿಸಿ…';

  @override
  String get optionalHint => 'ಐಚ್ಛಿಕ';

  @override
  String get commitmentTitle => 'ಪ್ರಾರ್ಥನೆಯ ಬದ್ಧತೆ';

  @override
  String get whenWillYouPray => 'ನೀವು ಯಾವಾಗ ಪ್ರಾರ್ಥಿಸುವಿರಿ?';

  @override
  String get howLongWillYouPray => 'ನೀವು ಎಷ್ಟು ಹೊತ್ತು ಪ್ರಾರ್ಥಿಸುವಿರಿ?';

  @override
  String get howOften => 'ಎಷ್ಟು ಬಾರಿ?';

  @override
  String get dailyOption => 'ಪ್ರತಿದಿನ';

  @override
  String get datesOption => 'ದಿನಾಂಕಗಳು ಮತ್ತು ಸಮಯಗಳನ್ನು ಆರಿಸಿ';

  @override
  String stepOf(String step, String total) {
    return '$total ರಲ್ಲಿ ಹಂತ $step';
  }

  @override
  String get pickSlots =>
      'ಪ್ರಾರ್ಥನೆ ದಿನಾಂಕ ಪಟ್ಟಿಯಲ್ಲಿ ನಿರ್ದಿಷ್ಟ ದಿನಾಂಕಗಳನ್ನು ಆರಿಸಿ';

  @override
  String get pickTime => 'ಸಮಯ';

  @override
  String get pickDate => 'ದಿನಾಂಕ';

  @override
  String get timeOfDay => 'ದಿನದ ಸಮಯ';

  @override
  String get overnight => 'ರಾತ್ರಿ';

  @override
  String get morning => 'ಬೆಳಿಗ್ಗೆ';

  @override
  String get afternoon => 'ಮಧ್ಯಾಹ್ನ';

  @override
  String get evening => 'ಸಂಜೆ';

  @override
  String get slotOpen => 'ಯಾರಾದರೂ ಬೇಕಾಗಿದ್ದಾರೆ';

  @override
  String get slotCovered => 'ಆವರಿಸಲ್ಪಟ್ಟಿದೆ';

  @override
  String get slotSelected => 'ನಿಮ್ಮ ಆಯ್ಕೆ';

  @override
  String get slotCountKey => 'ಸೈನ್ ಅಪ್ ಮಾಡಿದವರು';

  @override
  String get noUpcomingTimes => 'ಮುಂಬರುವ ಯಾವುದೇ ಪ್ರಾರ್ಥನೆ ಸಮಯಗಳು ಲಭ್ಯವಿಲ್ಲ.';

  @override
  String get pickedTimes => 'ನೀವು ದಿನಾಂಕ ಪಟ್ಟಿಯಲ್ಲಿ ಆರಿಸಿದ ಸಮಯಗಳು';

  @override
  String get prayerSchedule => 'ನಿಮ್ಮ ಪ್ರಾರ್ಥನೆ ವೇಳಾಪಟ್ಟಿ';

  @override
  String timesShownIn(String tz) {
    return '$tz ಪ್ರಕಾರ ಸಮಯಗಳನ್ನು ತೋರಿಸಲಾಗಿದೆ';
  }

  @override
  String peopleInSlot(String n) {
    return '$n ಜನರು ಪ್ರಾರ್ಥಿಸುತ್ತಿದ್ದಾರೆ';
  }

  @override
  String get todayLabel => 'ಇಂದು';

  @override
  String get statsTab => 'ಅಂಕಿಅಂಶಗಳು';

  @override
  String get seeTheStats => 'ಅಂಕಿಅಂಶಗಳನ್ನು ನೋಡಿ';

  @override
  String get shareYourStory => 'ನಿಮ್ಮ ಕಥೆಯನ್ನು ಹಂಚಿಕೊಳ್ಳಿ';

  @override
  String reportSignedInEmail(String email) {
    return 'ನಾವು ಉತ್ತರಿಸಬೇಕಾದರೆ, $email ಗೆ ಬರೆಯುತ್ತೇವೆ.';
  }

  @override
  String get reportConfidential =>
      'ನಿಮ್ಮ ವರದಿ ಮತ್ತು ಇಮೇಲ್ ವಿಳಾಸವನ್ನು Prayer.Tools ತಂಡ ಮಾತ್ರ ನೋಡುತ್ತದೆ. ಅಭಿಯಾನದ ಆಯೋಜಕರು ನೋಡುವುದಿಲ್ಲ. ವರದಿಗಳನ್ನು ಬೇರೆ ಯಾವುದಕ್ಕಾದರೂ ಬಳಸಿದರೆ, ಮೊದಲು ನಿಮ್ಮ ವಿವರಗಳನ್ನು ತೆಗೆದುಹಾಕುತ್ತೇವೆ.';

  @override
  String get signUpWithEmail => 'ಇಮೇಲ್ ಮೂಲಕ ಸೈನ್ ಅಪ್ ಮಾಡಿ';

  @override
  String get signupStepBody =>
      'ನಿಮ್ಮ ಅಭಿಯಾನಗಳನ್ನು ಪ್ರತಿ ಫೋನ್‌ನಲ್ಲೂ ಇರಿಸಿಕೊಳ್ಳಲು ಮತ್ತು ತಂಡದಿಂದ ಸುದ್ದಿ ಪಡೆಯಲು ಸೈನ್ ಅಪ್ ಮಾಡಿ. ಇದನ್ನು ಬಿಟ್ಟುಬಿಡಲೂಬಹುದು.';

  @override
  String get campaignUnsubscribed => 'ಚಂದಾದಾರಿಕೆ ರದ್ದಾಗಿದೆ';

  @override
  String get rejoinCampaign => 'ಮತ್ತೆ ಪ್ರಾರಂಭಿಸಿ';

  @override
  String get prayerTimePaused => 'ವಿರಾಮಗೊಳಿಸಲಾಗಿದೆ';

  @override
  String get pausePrayerTime => 'ಈ ಪ್ರಾರ್ಥನೆ ಸಮಯವನ್ನು ವಿರಾಮಗೊಳಿಸಿ';

  @override
  String get resumePrayerTime => 'ಈ ಪ್ರಾರ್ಥನೆ ಸಮಯವನ್ನು ಮುಂದುವರಿಸಿ';

  @override
  String get stopPrayerTime => 'ಈ ಪ್ರಾರ್ಥನೆ ಸಮಯವನ್ನು ನಿಲ್ಲಿಸಿ';

  @override
  String get prayerTimePausedNote =>
      'ವಿರಾಮಗೊಳಿಸಲಾಗಿದೆ: ನೀವು ಮುಂದುವರಿಸುವವರೆಗೆ ಈ ಫೋನ್‌ನಲ್ಲಿ ಅಥವಾ ಇಮೇಲ್ ಮೂಲಕ ಜ್ಞಾಪನೆಗಳಿಲ್ಲ.';

  @override
  String get phoneRemindersOn => 'ಈ ಫೋನ್‌ನಲ್ಲಿ ಜ್ಞಾಪನೆಗಳು: ಆನ್';

  @override
  String get phoneRemindersOff => 'ಈ ಫೋನ್‌ನಲ್ಲಿ ಜ್ಞಾಪನೆಗಳು: ಆಫ್';

  @override
  String get emailRemindersOn => 'ಇಮೇಲ್ ಮೂಲಕ ಜ್ಞಾಪನೆಗಳು: ಆನ್';

  @override
  String get emailRemindersOff => 'ಇಮೇಲ್ ಮೂಲಕ ಜ್ಞಾಪನೆಗಳು: ಆಫ್';

  @override
  String get changeNotifications => 'ಅಧಿಸೂಚನೆಗಳನ್ನು ಬದಲಿಸಿ';

  @override
  String get appNotificationsOff =>
      'ಈ ಆ್ಯಪ್‌ನಲ್ಲಿ ಅಧಿಸೂಚನೆಗಳು ಆಫ್ ಆಗಿವೆ, ಆದ್ದರಿಂದ ನಿಮ್ಮ ಪ್ರಾರ್ಥನೆ ಜ್ಞಾಪನೆಗಳು ಕಾಣಿಸುವುದಿಲ್ಲ.';

  @override
  String get turnOn => 'ಆನ್ ಮಾಡಿ';

  @override
  String get notificationsOnThisPhone => 'ಈ ಫೋನ್‌ನಲ್ಲಿ ಅಧಿಸೂಚನೆಗಳು';

  @override
  String get prayerRemindersOnThisPhone =>
      'ಪ್ರಾರ್ಥನೆ ಜ್ಞಾಪನೆಗಳು ಮತ್ತು ಸಂದೇಶಗಳು';

  @override
  String get prayerRemindersOnThisPhoneHelp =>
      'ನಿಮ್ಮ ಪ್ರಾರ್ಥನೆ ಸಮಯಗಳಲ್ಲಿ ಜ್ಞಾಪನೆಗಳು, ಮತ್ತು ನೀವು ಅನುಸರಿಸುವ ಅಭಿಯಾನಗಳಿಂದ ಸಂದೇಶಗಳು. ಒಂದು ಪ್ರಾರ್ಥನೆ ಸಮಯದ ಜ್ಞಾಪನೆಗಳನ್ನು ನಿಲ್ಲಿಸಲು ಅದನ್ನು ವಿರಾಮಗೊಳಿಸಿ.';

  @override
  String get campaignEmailsHeading => 'ಯಾವ ಅಭಿಯಾನಗಳು ನಿಮಗೆ ಇಮೇಲ್ ಕಳುಹಿಸುತ್ತವೆ';

  @override
  String get campaignEmailsAll => 'ಎಲ್ಲಾ ಅಭಿಯಾನಗಳು';

  @override
  String get campaignEmailsNone =>
      'ನೀವು ಒಂದು ಅಭಿಯಾನವನ್ನು ಅನುಸರಿಸಿದ ನಂತರ, ಅದು ನಿಮಗೆ ಇಮೇಲ್ ಕಳುಹಿಸಬೇಕೇ ಎಂದು ಇಲ್ಲಿ ಆಯ್ಕೆ ಮಾಡಬಹುದು.';

  @override
  String get campaignEmailsAddEmail =>
      'ಇಮೇಲ್ ಮೂಲಕವೂ ಪ್ರಾರ್ಥನೆ ಜ್ಞಾಪನೆಗಳನ್ನು ಪಡೆಯಲು ನಿಮ್ಮ ಇಮೇಲ್ ವಿಳಾಸದಿಂದ ಸೈನ್ ಇನ್ ಮಾಡಿ.';

  @override
  String get addToCalendar => 'ಕ್ಯಾಲೆಂಡರ್‌ಗೆ ಸೇರಿಸಿ';

  @override
  String get calendarUnavailable => 'ನಿಮ್ಮ ಕ್ಯಾಲೆಂಡರ್ ತೆರೆಯಲಾಗಲಿಲ್ಲ.';

  @override
  String get nameSaved => 'ನಿಮ್ಮ ಹೆಸರನ್ನು ಉಳಿಸಲಾಗಿದೆ.';

  @override
  String get changeEmail => 'ಇಮೇಲ್ ಬದಲಾಯಿಸಿ';

  @override
  String get newEmailAddress => 'ಹೊಸ ಇಮೇಲ್ ವಿಳಾಸ';

  @override
  String changeEmailConfirmFirst(String email) {
    return 'ಮೊದಲು, ಇದು ನೀವೇ ಎಂದು ದೃಢೀಕರಿಸಿ: $email ಗೆ ಕಳುಹಿಸಿದ 6 ಅಂಕಿಯ ಕೋಡ್ ನಮೂದಿಸಿ.';
  }

  @override
  String emailChanged(String email) {
    return 'ನಿಮ್ಮ ಇಮೇಲ್ ಈಗ $email.';
  }

  @override
  String get accountEmailInAdmin =>
      'ಈ ಖಾತೆಯ ಇಮೇಲ್ ಅನ್ನು ಅಡ್ಮಿನ್ ಆ್ಯಪ್‌ನಲ್ಲಿ ಬದಲಾಯಿಸಲಾಗುತ್ತದೆ.';

  @override
  String get openMyPrayerOnWeb => 'ವೆಬ್‌ನಲ್ಲಿ “ನನ್ನ ಪ್ರಾರ್ಥನೆ” ತೆರೆಯಿರಿ';

  @override
  String get couldNotSend => 'ಕಳುಹಿಸಲಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು ನಂತರ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get couldNotSendOffline =>
      'ಕಳುಹಿಸಲಾಗಲಿಲ್ಲ. ನಿಮ್ಮ ಸಂಪರ್ಕವನ್ನು ಪರಿಶೀಲಿಸಿ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get couldNotLoadTimes =>
      'ಪ್ರಾರ್ಥನಾ ಸಮಯಗಳನ್ನು ಲೋಡ್ ಮಾಡಲಾಗಲಿಲ್ಲ. ನಿಮ್ಮ ಸಂಪರ್ಕವನ್ನು ಪರಿಶೀಲಿಸಿ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get signedUpTitle => 'ನೀವು ಸೈನ್ ಅಪ್ ಆಗಿದ್ದೀರಿ';

  @override
  String get signedUpThanks =>
      'ಪ್ರಾರ್ಥನೆಯಲ್ಲಿ ನಮ್ಮೊಂದಿಗೆ ಸೇರಿದ್ದಕ್ಕಾಗಿ ಕೃತಜ್ಞತೆಗಳು!';

  @override
  String calendarFromPrayerTimes(String screen) {
    return 'ದಿನಾಂಕವನ್ನು ನಿಮ್ಮ ಕ್ಯಾಲೆಂಡರ್‌ಗೆ ಸೇರಿಸಲು, ಅದನ್ನು “$screen” ನಲ್ಲಿ ತೆರೆಯಿರಿ.';
  }
}
