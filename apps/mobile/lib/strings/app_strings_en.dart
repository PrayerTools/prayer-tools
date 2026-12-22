// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_strings.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppStringsEn extends AppStrings {
  AppStringsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Prayer.Tools';

  @override
  String get home => 'Home';

  @override
  String get pray => 'Pray';

  @override
  String get campaigns => 'Campaigns';

  @override
  String nCampaigns(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Campaigns',
      one: '1 Campaign',
      zero: 'No Campaigns',
    );
    return '$_temp0';
  }

  @override
  String get searchCampaigns => 'Search Campaigns';

  @override
  String get prayerTimes => 'Prayer times';

  @override
  String get yourPrayerTimes => 'Your prayer times';

  @override
  String get settings => 'Settings';

  @override
  String get accountSection => 'Account';

  @override
  String get signInIntro =>
      'Sign in to keep your campaigns and prayers on every phone, and on prayer.tools.';

  @override
  String get signInWithGoogle => 'Sign in with Google';

  @override
  String get signInWithApple => 'Sign in with Apple';

  @override
  String get signInWithEmail => 'Sign in with email';

  @override
  String get signIn => 'Sign in';

  @override
  String get emailAddress => 'Email address';

  @override
  String get emailSendCode => 'Send me a code';

  @override
  String emailCodeSent(String email) {
    return 'We sent a 6-digit code to $email. Enter it here.';
  }

  @override
  String get emailCodeLabel => '6-digit code';

  @override
  String get emailCodeWrong =>
      'That code is wrong or has expired. Check it, or ask for a new one.';

  @override
  String get emailCodeTooMany =>
      'Too many tries. Please wait a while and try again.';

  @override
  String emailCodeTooManyWait(String wait) {
    return 'Too many tries. Try again in $wait.';
  }

  @override
  String get emailResendCode => 'Send a new code';

  @override
  String emailResendCodeIn(String time) {
    return 'Send a new code in $time';
  }

  @override
  String get emailUseAnother => 'Use another email';

  @override
  String get signInNamedNote =>
      'Campaigns you follow will see your name and email.';

  @override
  String signedInAs(String email) {
    return 'Signed in as $email';
  }

  @override
  String get signInFailed => 'Sign-in didn\'t work. Please try again.';

  @override
  String get signInOffline =>
      'Could not sign in. Check your connection and try again.';

  @override
  String get signInConfirmOnWeb =>
      'This account needs confirming on the website first. Sign in there with the same Google or Apple login, then try again here.';

  @override
  String get combinedTimesIntro =>
      'You had a different prayer time on the web for a campaign you pray through one day at a time. It has one prayer time per person, so we kept the one you were further along with.';

  @override
  String combinedTimeLine(String campaign, String time) {
    return '$campaign: you now pray at $time';
  }

  @override
  String get combinedTimesChange => 'Change time';

  @override
  String get openWebsite => 'Open the website';

  @override
  String get language => 'Language';

  @override
  String get retry => 'Retry';

  @override
  String get couldNotLoadCampaignsMessage => 'Could not load campaigns.';

  @override
  String get selectCampaign => 'Select a campaign';

  @override
  String get deselect => 'Deselect';

  @override
  String get campaign => 'Campaign';

  @override
  String get couldNotLoadCampaignDetailsMessage =>
      'Could not load campaign details.';

  @override
  String get share => 'Share';

  @override
  String get search => 'Search';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get campaignsTab => 'Campaigns';

  @override
  String get pauseAndPray => 'Pause & Pray';

  @override
  String get select => 'Select';

  @override
  String get selected => 'Selected';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get partial => 'Partial';

  @override
  String get status => 'Status';

  @override
  String get amen => 'Amen';

  @override
  String get timerStart => 'Start the prayer timer';

  @override
  String get timerPause => 'Pause the prayer timer';

  @override
  String get timerRestart => 'Start the prayer timer again';

  @override
  String get timerLength => 'Choose how long to pray';

  @override
  String get timerDone => 'Done';

  @override
  String timerMin(int n) {
    return '$n min';
  }

  @override
  String get timerSound => 'Sound when time is up';

  @override
  String get timerNotificationBody => 'Your time of prayer is up.';

  @override
  String get groupQuestion => 'Praying as a group?';

  @override
  String get groupTellUs => 'Tell us how many';

  @override
  String get groupCount => 'How many people prayed together (including you)?';

  @override
  String get groupSubmit => 'Send';

  @override
  String get groupThanks => 'Thank you! Your group\'s prayers are counted.';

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

    return 'Enter a number from $minString to $maxString.';
  }

  @override
  String get noCampaignSelected => 'Choose a campaign to start praying.';

  @override
  String get couldNotLoadPrayerContent => 'Could not load prayer content.';

  @override
  String get noPrayerContentAvailable => 'There is no prayer for this day.';

  @override
  String get prayerThankYouTitle => 'Thank you for praying';

  @override
  String get prayedToday => 'Prayed today';

  @override
  String get pictureCreditLabel => 'Picture credit';

  @override
  String get clearSearchLabel => 'Clear search';

  @override
  String get forwardLabel => 'Forward';

  @override
  String get prayerRecordedAnnouncement => 'Prayer recorded';

  @override
  String prayingWithYou(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count praying now',
    );
    return '$_temp0';
  }

  @override
  String get newPrayerTime => 'New prayer time';

  @override
  String get editPrayerTime => 'Edit prayer time';

  @override
  String signUpToPray(String name) {
    return 'When will you pray for $name?';
  }

  @override
  String prayerTimeNumber(int n) {
    return 'Prayer time $n';
  }

  @override
  String get addAnotherTime => 'Add another time';

  @override
  String get removeThisTime => 'Remove this time';

  @override
  String get timezone => 'Time zone';

  @override
  String get save => 'Save';

  @override
  String get time => 'Time';

  @override
  String get daysOfWeek => 'Days of week';

  @override
  String get everyDay => 'Every day';

  @override
  String get noDaysSelected => 'No days selected';

  @override
  String get changeNotSaved =>
      'A change couldn\'t be saved on Prayer.Tools, so it was undone.';

  @override
  String get prayerTimeNotSavedEnded =>
      'This campaign has ended, so the prayer time wasn\'t saved.';

  @override
  String get prayerTimeNotSavedLimit =>
      'A campaign can have up to 24 prayer times, so this one wasn\'t saved.';

  @override
  String get prayerTimeLimitReached =>
      'This campaign has 24 prayer times, the most it can have.';

  @override
  String get prayerTimeSaved => 'Prayer time saved.';

  @override
  String monthlyOnDay(int day) {
    String _temp0 = intl.Intl.pluralLogic(
      day,
      locale: localeName,
      other: '${day}th of each month',
      one: '1st of each month',
    );
    return '$_temp0';
  }

  @override
  String monthlyOnWeekday(String weekday) {
    return 'First $weekday of each month';
  }

  @override
  String get onChosenDates => 'On chosen dates';

  @override
  String get dayOfMonth => 'Day of the month';

  @override
  String get prayerLength => 'How long';

  @override
  String minutesLabel(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String get reminderNotificationTitle => 'Time to pray';

  @override
  String get reminderNotificationBody =>
      'Open Prayer.Tools to start today\'s prayer.';

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationsDisabledStatus =>
      'Notifications are turned off, so your prayer reminders won\'t appear.';

  @override
  String get notificationsHowToEnable =>
      'Tap below to open settings, then allow notifications for Prayer.Tools.';

  @override
  String get exactAlarmsDisabledStatus =>
      'Exact alarms aren\'t allowed for Prayer.Tools, so your prayer reminders may arrive several minutes late.';

  @override
  String get allowExactAlarms => 'Allow exact alarms';

  @override
  String get exactAlarmsPromptBody =>
      'For your prayer reminders to arrive right on time, allow Prayer.Tools to use exact alarms.';

  @override
  String get allow => 'Allow';

  @override
  String get notNow => 'Not now';

  @override
  String get enableNotifications => 'Enable notifications';

  @override
  String get openSettings => 'Open settings';

  @override
  String get wizardWelcomeTitle => 'Welcome to Prayer.Tools';

  @override
  String get wizardWelcomeBody =>
      'Prayer.Tools helps you join prayer campaigns for places and peoples. We\'ll help you choose a campaign and a time to pray.';

  @override
  String get wizardGetStarted => 'Get started';

  @override
  String get wizardChooseCampaignTitle => 'Choose a campaign';

  @override
  String wizardConfirmCampaignTitle(String name) {
    return 'Pray for $name?';
  }

  @override
  String get wizardConfirmCampaignBody =>
      'We\'ll show you this campaign\'s prayers. Next, choose when you\'ll pray. You can change this later.';

  @override
  String get wizardPrayerTimeTitle => 'Choose a time to pray';

  @override
  String wizardPrayerTimeBody(String name) {
    return 'When will you pray for $name? We can remind you on this phone.';
  }

  @override
  String get back => 'Back';

  @override
  String get continueLabel => 'Continue';

  @override
  String get skip => 'Skip';

  @override
  String get enableNotificationsPromptBody =>
      'Enable notifications to also get these updates on your phone.';

  @override
  String get enableNotificationsButton => 'Enable notifications';

  @override
  String get signUp => 'Sign up';

  @override
  String shareMessage(String name) {
    return 'Pray with me for the $name — get the Prayer.Tools app:';
  }

  @override
  String get shareLink => 'Share link';

  @override
  String scanToPray(String name) {
    return 'Scan to get the app and pray for the $name';
  }

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get previousDay => 'Previous day';

  @override
  String get nextDay => 'Next day';

  @override
  String get pressBackAgainToExit => 'Press back again to exit';

  @override
  String get cancel => 'Cancel';

  @override
  String get chooseCampaign => 'Choose a campaign';

  @override
  String get addAnotherCampaign => 'Add another campaign';

  @override
  String get moreActions => 'More actions';

  @override
  String campaignEndedTitle(String name) {
    return '$name has ended';
  }

  @override
  String get campaignEndedThanks =>
      'Thank you for praying. Every prayer you prayed for this campaign was heard.';

  @override
  String prayersCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count prayers',
      one: '1 prayer',
    );
    return '$_temp0';
  }

  @override
  String get seeHowItWent => 'See how it went';

  @override
  String get clearFromHome => 'Clear from Home';

  @override
  String get pastCampaigns => 'Past campaigns';

  @override
  String get noPastCampaigns =>
      'Campaigns you have prayed for are listed here once they end or you leave them.';

  @override
  String get showAsGrid => 'Show as grid';

  @override
  String get showAsCarousel => 'Show as carousel';

  @override
  String removeCampaignTitle(String name) {
    return 'Stop praying for $name?';
  }

  @override
  String get removeCampaignBody =>
      'They will be removed from your home screen. You can add them again at any time.';

  @override
  String lastPrayerTimeIntro(String name) {
    return 'This is your last prayer time for $name.';
  }

  @override
  String removeCampaignPrayerTimes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Its $count prayer times will be deleted.',
      one: 'Its prayer time will be deleted.',
    );
    return '$_temp0';
  }

  @override
  String get stopPraying => 'Stop praying';

  @override
  String get noPrayerTimesYet => 'No prayer times yet';

  @override
  String get reminderCampaign => 'Campaign';

  @override
  String get sortEarliestFirst => 'Earliest first';

  @override
  String get sortByCampaign => 'By campaign';

  @override
  String get noCampaignsForPrayerTime =>
      'Choose a campaign to sign up for a prayer time.';

  @override
  String reminderNotificationBodyForGroup(String name) {
    return 'Open Prayer.Tools to pray for $name.';
  }

  @override
  String prayForNextGroup(String name) {
    return 'Pray for $name';
  }

  @override
  String get map => 'Map';

  @override
  String get filters => 'Filters';

  @override
  String get allLanguages => 'All languages';

  @override
  String get allStatuses => 'All statuses';

  @override
  String nSelected(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
      one: '1 selected',
      zero: 'None selected',
    );
    return '$_temp0';
  }

  @override
  String get clear => 'Clear';

  @override
  String get done => 'Done';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get chooseDay => 'Choose a day';

  @override
  String dayNumber(int day) {
    return 'Day $day';
  }

  @override
  String dayOfTotal(int day, int total) {
    return 'Day $day of $total';
  }

  @override
  String dayLocked(int day) {
    return 'Day $day, not open yet';
  }

  @override
  String dayPrayed(int day) {
    return 'Day $day, prayed';
  }

  @override
  String get startsTomorrow => 'Starts tomorrow';

  @override
  String startsInDays(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Starts in $days days',
    );
    return '$_temp0';
  }

  @override
  String get campaignNotStartedTitle => 'This campaign hasn’t started yet';

  @override
  String campaignNotStartedTomorrow(String date) {
    return 'It starts on $date, tomorrow. Its first prayer will be here that day.';
  }

  @override
  String campaignNotStartedBody(String date, num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'in $days days',
    );
    return 'It starts on $date, $_temp0. Its first prayer will be here that day.';
  }

  @override
  String get campaignNotStartedBodyUndated =>
      'Its first prayer will be here on the day it starts.';

  @override
  String get seeCampaignDetails => 'See the campaign';

  @override
  String campaignEndedNote(String date) {
    return 'This campaign ended on $date. You can still read its prayers.';
  }

  @override
  String get campaignEndedNoteUndated =>
      'This campaign has ended. You can still read its prayers.';

  @override
  String get campaignFinishedNote =>
      'You’ve prayed every day of this campaign. You can read them again here.';

  @override
  String get details => 'Details';

  @override
  String get landingTab => 'Campaign';

  @override
  String get aboutTab => 'About';

  @override
  String get campaignType => 'Type';

  @override
  String get allTypes => 'All types';

  @override
  String get templateRamadan => 'Ramadan';

  @override
  String get templateCrisis => 'Crisis';

  @override
  String get templateOngoing => 'Ongoing';

  @override
  String get templateOther => 'Other';

  @override
  String get stateUpcoming => 'Upcoming';

  @override
  String get stateActive => 'Live now';

  @override
  String get stateEnded => 'Ended';

  @override
  String get campaignFinished => 'Finished';

  @override
  String get campaignUnavailable => 'No longer available';

  @override
  String get removeCampaign => 'Remove';

  @override
  String get prayerLanguage => 'Language';

  @override
  String get prayerLanguageHint =>
      'The language the app and its prayers are shown in. A campaign you set to its own language keeps it.';

  @override
  String get sameAsApp => 'Same as app';

  @override
  String get sortBy => 'Sort by';

  @override
  String get sortStartingSoonest => 'Starting soonest';

  @override
  String get sortFurthestFromGoal => 'Furthest from goal';

  @override
  String get sortAlphabetical => 'A–Z';

  @override
  String startsOn(String date) {
    return 'Starts $date';
  }

  @override
  String endedOn(String date) {
    return 'Ended $date';
  }

  @override
  String liveUntil(String date) {
    return 'Live now · until $date';
  }

  @override
  String get liveNow => 'Live now';

  @override
  String get startAnyDay => 'Start any day';

  @override
  String progressPeople(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n people committed to pray',
      one: '$n person committed to pray',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleUpcoming(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n people signed up',
      one: '$n person signed up',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleEnded(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n people prayed',
      one: '$n person prayed',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleTarget(String n, String target) {
    return '$n of $target people committed to pray';
  }

  @override
  String progressPeopleTargetUpcoming(String n, String target) {
    return '$n of $target people signed up';
  }

  @override
  String progressPeopleTargetEnded(String n, String target) {
    return '$n of $target people prayed';
  }

  @override
  String progressPrayerTime(String minutes, String target) {
    return '$minutes of $target of prayer each day';
  }

  @override
  String progressCoverage(String percent) {
    return '$percent% of the time covered in prayer';
  }

  @override
  String weekNumber(String n) {
    return 'Week $n';
  }

  @override
  String weekOfTotal(String n, String total) {
    return 'Week $n of $total';
  }

  @override
  String monthNumber(String n) {
    return 'Month $n';
  }

  @override
  String monthOfTotal(String n, String total) {
    return 'Month $n of $total';
  }

  @override
  String daysLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n days left',
      one: '$n day left',
    );
    return '$_temp0';
  }

  @override
  String weeksLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n weeks left',
      one: '$n week left',
    );
    return '$_temp0';
  }

  @override
  String monthsLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n months left',
      one: '$n month left',
    );
    return '$_temp0';
  }

  @override
  String get lastDay => 'Final day';

  @override
  String get lastWeek => 'Final week';

  @override
  String get lastMonth => 'Final month';

  @override
  String sinceDate(String date) {
    return 'Since $date';
  }

  @override
  String peoplePrayingNow(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n people praying now',
      one: '$n person praying now',
    );
    return '$_temp0';
  }

  @override
  String get landingGoalTitle => 'Our progress';

  @override
  String get landingWhyTitle => 'Why we pray';

  @override
  String get landingAboutTitle => 'About this campaign';

  @override
  String get landingAboutTitleRamadan => 'About Ramadan';

  @override
  String get landingStoriesTitle => 'Stories';

  @override
  String get landingHowTitle => 'How it works';

  @override
  String get landingSignupTitle => 'Sign up to pray';

  @override
  String get landingSignupIntro =>
      'Choose a time to pray and receive reminders.';

  @override
  String get landingTodayTitle => 'Today\'s prayer';

  @override
  String get continuePraying => 'Keep reading and pray';

  @override
  String get landingShareTitle => 'Invite others to pray';

  @override
  String get landingShareBody =>
      'Prayer grows when friends pray together. Share this campaign with someone who would join you.';

  @override
  String get landingContactTitle => 'Contact us';

  @override
  String get landingContactBody =>
      'Questions about this campaign, or found a typo in the prayer guide? Send us a message.';

  @override
  String get landingSideNow => 'Also happening now';

  @override
  String get landingSideSoon => 'Coming up';

  @override
  String get storyAnonymous => 'Anonymous';

  @override
  String signedUpSince(num count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people have signed up since $date',
      one: '1 person has signed up since $date',
    );
    return '$_temp0';
  }

  @override
  String get aboutTogetherTitle => 'Why we pray together';

  @override
  String get aboutPrayerToolsTitle => 'Why Prayer.Tools';

  @override
  String get aboutPrayerToolsBody =>
      'Prayer.Tools exists for discipleship through prayer. Prayer changes the people and places we pray for, and it changes us as we pray. We built prayer campaigns so that anyone who carries a people, a place or an event on their heart can gather others to pray, and help them pray in ways that are both biblical and strategic.\n\nPrayer.Tools is free for every campaign. It runs on a heavenly economy: people give their time, skills and money so that others can use these tools freely, just as we have freely received (Matthew 10:8). If these tools help you pray, you can be part of that by giving.';

  @override
  String get betweenThanks => 'Thank you for praying';

  @override
  String get betweenEnded => 'This campaign has ended.';

  @override
  String get betweenCtaDefault => 'Continue';

  @override
  String betweenKeepPraying(String campaign) {
    return 'Keep praying with $campaign';
  }

  @override
  String betweenStillPraying(String campaign) {
    return 'You\'re still praying with $campaign.';
  }

  @override
  String get betweenGuide => 'Read the prayer guide';

  @override
  String get betweenResults => 'Final results';

  @override
  String betweenAgainTitle(String campaign) {
    return '$campaign is running again';
  }

  @override
  String get betweenNotifyTitle => 'Notify me when this campaign runs again';

  @override
  String get betweenNotifyButton => 'Notify me';

  @override
  String get notifyAsked =>
      'We\'ll send a notification to this phone when it runs again.';

  @override
  String get notifyAskedEmail =>
      'We\'ll send you a notification and an email when it runs again.';

  @override
  String get notifyAddEmail => 'Email me too';

  @override
  String notifyEmailNote(String email, String site) {
    return 'We\'ll also email $email, and $site may send you its updates.';
  }

  @override
  String notifyEmailIntro(String site) {
    return 'We\'ll email you when this campaign runs again, and $site may send you its updates. Your email also signs you in, so your campaigns and prayers are kept.';
  }

  @override
  String get notifyOffline =>
      'Could not send your request. Check your connection and try again.';

  @override
  String get notifyFailed =>
      'Your request could not be sent. Please try again later.';

  @override
  String get openCampaign => 'Find out more';

  @override
  String get feedback => 'Feedback';

  @override
  String get sendFeedback => 'Send feedback';

  @override
  String get feedbackIntro =>
      'Spotted a problem or have an idea? Tell the Prayer.Tools team.';

  @override
  String get feedbackProblem => 'Problem';

  @override
  String get feedbackIdea => 'Idea';

  @override
  String get feedbackProblemLabel => 'What went wrong?';

  @override
  String get feedbackIdeaLabel => 'What is your idea?';

  @override
  String get feedbackYourName => 'Your name';

  @override
  String get feedbackYourEmail => 'Your email (optional)';

  @override
  String get feedbackEmailHint => 'So we can reply to you';

  @override
  String get feedbackSend => 'Send';

  @override
  String get feedbackScreenshot => 'Screenshot of this screen';

  @override
  String get feedbackIncludeScreenshot => 'Include a screenshot';

  @override
  String get feedbackScreenshotHint => 'Of the screen you were on';

  @override
  String get feedbackDetailsIncluded =>
      'Your app version, device model and the screen you were on are sent with it, to help us look into it.';

  @override
  String get feedbackSent => 'Thank you! Your feedback was sent.';

  @override
  String get feedbackOffline =>
      'Could not send your feedback. Check your connection and try again.';

  @override
  String get feedbackTooMany =>
      'You have sent several in a short time. Please try again in a minute.';

  @override
  String get feedbackInvalidEmail => 'Please check your email address.';

  @override
  String get feedbackFailed =>
      'Could not send your feedback. Please try again later.';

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
  String get landingHowStep1 => 'Sign up to pray';

  @override
  String get landingHowStep2 => 'Receive reminders';

  @override
  String get landingHowStep3 => 'Spend time in prayer';

  @override
  String get landingHowStep4 => 'Encounter God as you pray';

  @override
  String get reportCampaign => 'Report this campaign';

  @override
  String reportIntro(String name) {
    return 'Tell the Prayer.Tools team what\'s wrong with $name. They will look into it.';
  }

  @override
  String get reportReason => 'Why are you reporting it?';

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
  String get downloadMyData => 'Download my data';

  @override
  String get downloadMyDataFailed =>
      'Could not download your data. Check your connection and try again.';

  @override
  String get deleteMyAccount => 'Delete my account';

  @override
  String get deleteAccountConfirmTitle => 'Delete your account?';

  @override
  String get deleteAccountConfirmBody =>
      'This removes your name, email and reminders from every campaign. The prayers you\'ve prayed still count in each campaign\'s totals, but are no longer linked to you. It cannot be undone.';

  @override
  String deleteAccountKeepsChampion(String sites) {
    return 'Your account stays because you\'re a champion of $sites.';
  }

  @override
  String get deleteAccountKeepsAdmin =>
      'Your account stays because you also use it to sign in to the Prayer.Tools admin app.';

  @override
  String get deleteAccountFailed =>
      'Could not delete your account. Check your connection and try again.';

  @override
  String get accountDeleted => 'Your data has been deleted.';

  @override
  String get accountDeletedKeptOperator =>
      'Your data has been deleted. Your account stays because you are a Prayer.Tools operator.';

  @override
  String get accountDeletedKeptTeam =>
      'Your data has been deleted. Your account stays because you are on a campaign\'s team. You can delete it from your account page in the admin app.';

  @override
  String get accountDeletedKeptAdminSignIn =>
      'Your data has been deleted. Your account stays because you sign in to the admin app with it using a password or Apple. You can delete it from your account page in the admin app.';

  @override
  String get accountDeletedKeptRecords =>
      'Your data has been deleted. Your account stays because records you created on a campaign\'s team still refer to it.';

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

  @override
  String get statsTitle => 'Prayer so far';

  @override
  String get statsPeople => 'People committed to pray';

  @override
  String get statsSignedUpTotal => 'Signed up since the start';

  @override
  String get statsCommitments => 'Prayer times';

  @override
  String get statsPrayers => 'Prayers';

  @override
  String get statsMinutes => 'Time in prayer';

  @override
  String get statsTimeCommitted => 'Time committed';

  @override
  String get statsGroupPrayers => 'Prayed in groups';

  @override
  String get statsPrayingNow => 'Praying now';

  @override
  String get storyTitle => 'Share a story or feedback';

  @override
  String storyIntro(String site) {
    return 'Has God answered prayer, or is something happening you want to share? Tell the team behind $site.';
  }

  @override
  String get storyLabel => 'Your story';

  @override
  String get storyPermissions => 'How may your story be used?';

  @override
  String get storyMayPublish => 'This story may be published by this campaign';

  @override
  String get storyMayPlatform =>
      'Prayer.Tools may use this story in its communications';

  @override
  String get storyNameChoice => 'If it is shared';

  @override
  String get storyKeepAnonymous => 'Keep me anonymous';

  @override
  String get storyUseName => 'Use my name';

  @override
  String get storySend => 'Send story';

  @override
  String get storyDone => 'Thank you for sharing your story!';

  @override
  String contactIntro(String site) {
    return 'Write to the team behind $site. They will reply by email.';
  }

  @override
  String get contactMessage => 'Message';

  @override
  String get contactSend => 'Send message';

  @override
  String get contactDone =>
      'Thank you! Your message was sent. The team will reply by email.';

  @override
  String get signupContactInfo => 'Contact info';

  @override
  String get signupFirstName => 'First name';

  @override
  String get signupWithApple => 'Sign up with Apple';

  @override
  String get signupWithGoogle => 'Sign up with Google';

  @override
  String get signupConsentTitle => 'Stay in touch (optional)';

  @override
  String consentSiteUpdates(String site) {
    return 'Send me updates from $site';
  }

  @override
  String get consentPlatformNews =>
      'Receive news from Prayer.Tools and occasional communication from GospelAmbition.org';

  @override
  String get requiredQuestions => 'Please answer the required questions.';

  @override
  String get questionRequired => 'Required';

  @override
  String get chooseOption => 'Choose…';

  @override
  String get optionalHint => 'Optional';

  @override
  String get commitmentTitle => 'Prayer commitment';

  @override
  String get whenWillYouPray => 'When will you pray?';

  @override
  String get howLongWillYouPray => 'How long will you pray?';

  @override
  String get howOften => 'How often?';

  @override
  String get dailyOption => 'Daily';

  @override
  String get datesOption => 'Pick dates and times';

  @override
  String stepOf(String step, String total) {
    return 'Step $step of $total';
  }

  @override
  String get pickSlots => 'Pick specific dates on the prayer calendar';

  @override
  String get pickTime => 'Time';

  @override
  String get pickDate => 'Date';

  @override
  String get timeOfDay => 'Time of day';

  @override
  String get overnight => 'Overnight';

  @override
  String get morning => 'Morning';

  @override
  String get afternoon => 'Afternoon';

  @override
  String get evening => 'Evening';

  @override
  String get slotOpen => 'Needs someone';

  @override
  String get slotCovered => 'Covered';

  @override
  String get slotSelected => 'Your choice';

  @override
  String get slotCountKey => 'People signed up';

  @override
  String get noUpcomingTimes => 'No upcoming prayer times are available.';

  @override
  String get pickedTimes => 'Times you picked on the calendar';

  @override
  String get prayerSchedule => 'Your prayer schedule';

  @override
  String timesShownIn(String tz) {
    return 'Times shown in $tz';
  }

  @override
  String peopleInSlot(String n) {
    return '$n people praying';
  }

  @override
  String get todayLabel => 'today';

  @override
  String get statsTab => 'Stats';

  @override
  String get seeTheStats => 'See the stats';

  @override
  String get shareYourStory => 'Share your story';

  @override
  String reportSignedInEmail(String email) {
    return 'If we need to reply, we\'ll write to $email.';
  }

  @override
  String get reportConfidential =>
      'Only the Prayer.Tools team sees your report and email address. The campaign\'s organisers don\'t. If we use reports for anything else, we remove your details first.';

  @override
  String get signUpWithEmail => 'Sign up with email';

  @override
  String get signupStepBody =>
      'Sign up to keep your campaigns on every phone and to hear from the team. You can also skip this.';

  @override
  String get campaignUnsubscribed => 'Unsubscribed';

  @override
  String get rejoinCampaign => 'Start again';

  @override
  String get prayerTimePaused => 'Paused';

  @override
  String get pausePrayerTime => 'Pause this prayer time';

  @override
  String get resumePrayerTime => 'Resume this prayer time';

  @override
  String get stopPrayerTime => 'Stop this prayer time';

  @override
  String get prayerTimePausedNote =>
      'Paused: no reminders on this phone or by email until you resume it.';

  @override
  String get phoneRemindersOn => 'Reminders on this phone: on';

  @override
  String get phoneRemindersOff => 'Reminders on this phone: off';

  @override
  String get emailRemindersOn => 'Reminders by email: on';

  @override
  String get emailRemindersOff => 'Reminders by email: off';

  @override
  String get changeNotifications => 'Change notifications';

  @override
  String get appNotificationsOff =>
      'Notifications are switched off in this app, so your prayer reminders won\'t appear.';

  @override
  String get turnOn => 'Turn on';

  @override
  String get notificationsOnThisPhone => 'Notifications on this phone';

  @override
  String get prayerRemindersOnThisPhone => 'Prayer reminders and messages';

  @override
  String get prayerRemindersOnThisPhoneHelp =>
      'Reminders at your prayer times, and messages from the campaigns you follow. To stop one prayer time\'s reminders, pause it.';

  @override
  String get campaignEmailsHeading => 'Which campaigns email you';

  @override
  String get campaignEmailsAll => 'All campaigns';

  @override
  String get campaignEmailsNone =>
      'Once you follow a campaign, you can choose here whether it emails you.';

  @override
  String get campaignEmailsAddEmail =>
      'Sign in with your email address to get prayer reminders by email too.';

  @override
  String get addToCalendar => 'Add to calendar';

  @override
  String get calendarUnavailable => 'Could not open your calendar.';

  @override
  String get nameSaved => 'Your name was saved.';

  @override
  String get changeEmail => 'Change email';

  @override
  String get newEmailAddress => 'New email address';

  @override
  String changeEmailConfirmFirst(String email) {
    return 'First, confirm it\'s you: enter the 6-digit code we sent to $email.';
  }

  @override
  String emailChanged(String email) {
    return 'Your email is now $email.';
  }

  @override
  String get accountEmailInAdmin =>
      'This account\'s email is changed in the admin app.';

  @override
  String get openMyPrayerOnWeb => 'Open My prayer on the web';

  @override
  String get couldNotSend => 'Could not send it. Please try again later.';

  @override
  String get couldNotSendOffline =>
      'Could not send it. Check your connection and try again.';

  @override
  String get couldNotLoadTimes =>
      'Could not load the prayer times. Check your connection and try again.';

  @override
  String get signedUpTitle => 'You\'re signed up';

  @override
  String get signedUpThanks => 'Thank you for joining us in prayer!';

  @override
  String calendarFromPrayerTimes(String screen) {
    return 'To add a date to your calendar, open it in $screen.';
  }
}
