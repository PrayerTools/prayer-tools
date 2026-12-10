// The app's English strings, in code. Started as a copy of Prayer.Tools's generated
// English localisations; edit them here directly.
// ignore_for_file: unnecessary_brace_in_string_interps, unnecessary_string_interpolations, no_leading_underscores_for_local_identifiers

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' as intl;

class AppStrings {
  const AppStrings();

  /// Kept so call sites read like the old localisations lookup.
  static AppStrings of(BuildContext context) => const AppStrings();

  String get localeName => 'en';

  String get appName => 'Prayer.Tools';

  String get home => 'Home';

  String get pray => 'Pray';

  String get campaigns => 'Campaigns';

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

  String get searchCampaigns => 'Search Campaigns';

  String get prayerTimes => 'Prayer times';

  String get yourPrayerTimes => 'Your prayer times';

  String get settings => 'Settings';

  String get language => 'Language';

  String get retry => 'Retry';

  String get couldNotLoadCampaignsMessage => 'Could not load campaigns.';

  String get selectCampaign => 'Select a campaign';

  String get deselect => 'Deselect';

  String get campaign => 'Campaign';

  String get couldNotLoadCampaignDetailsMessage =>
      'Could not load campaign details.';

  String get share => 'Share';

  String get search => 'Search';

  String get appearance => 'Appearance';

  String get campaignsTab => 'Campaigns';

  String get pauseAndPray => 'Pause & Pray';

  String get select => 'Select';

  String get selected => 'Selected';

  String get yes => 'Yes';

  String get no => 'No';

  String get partial => 'Partial';

  String get status => 'Status';

  String nPeopleCommitted(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people praying',
      one: '1 person praying',
    );
    return '$_temp0';
  }

  String get amen => 'Amen';

  String get noCampaignSelected => 'Choose a campaign to start praying.';

  String get couldNotLoadPrayerContent => 'Could not load prayer content.';

  String get noPrayerContentAvailable => 'There is no prayer for this day.';

  String get prayerThankYouTitle => 'Thank you for praying';

  String get prayedToday => 'Prayed today';

  String get pictureCreditLabel => 'Picture credit';

  String get clearSearchLabel => 'Clear search';

  String get forwardLabel => 'Forward';

  String get prayerRecordedAnnouncement => 'Prayer recorded';

  String prayingWithYou(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString praying now',
    );
    return '$_temp0';
  }

  String get newPrayerTime => 'New prayer time';

  String get editPrayerTime => 'Edit prayer time';

  String signUpToPray(String name) => 'When will you pray for $name?';

  String prayerTimeNumber(int n) => 'Prayer time $n';

  String get addAnotherTime => 'Add another time';

  String get removeThisTime => 'Remove this time';

  String get timezone => 'Time zone';

  String get remindMeOnThisPhone => 'Remind me on this phone';

  String get notificationsAreOff =>
      'Notifications are off, so no reminder will appear.';

  String get save => 'Save';

  String get delete => 'Delete';

  String get time => 'Time';

  String get daysOfWeek => 'Days of week';

  String get everyDay => 'Every day';

  String get noDaysSelected => 'No days selected';

  String get changeNotSaved =>
      'A change couldn\'t be saved on Prayer.Tools, so it was undone.';

  String get prayerTimeNotSavedEnded =>
      'This campaign has ended, so the prayer time wasn\'t saved.';

  String monthlyOnDay(int day) =>
      day == 1 ? '1st of each month' : '${day}th of each month';

  String monthlyOnWeekday(String weekday) => 'First $weekday of each month';

  String get onChosenDates => 'On chosen dates';

  String get dayOfMonth => 'Day of the month';

  String get prayerLength => 'How long';

  String minutesLabel(int minutes) =>
      minutes == 1 ? '1 minute' : '$minutes minutes';

  String get reminderNotificationTitle => 'Time to pray';

  String get reminderNotificationBody =>
      'Open Prayer.Tools to start today\'s prayer.';

  String get notifications => 'Notifications';

  String get notificationsEnabledStatus =>
      'Notifications are on. Your prayer reminders will be delivered.';

  String get notificationsDisabledStatus =>
      'Notifications are turned off, so your prayer reminders won\'t appear.';

  String get notificationsHowToEnable =>
      'Tap below to open settings, then allow notifications for Prayer.Tools.';

  String get exactAlarmsDisabledStatus =>
      'Exact alarms aren\'t allowed for Prayer.Tools, so your prayer reminders may arrive several minutes late.';

  String get allowExactAlarms => 'Allow exact alarms';

  String get exactAlarmsPromptBody =>
      'For your prayer reminders to arrive right on time, allow Prayer.Tools to use exact alarms.';

  String get allow => 'Allow';

  String get notNow => 'Not now';

  String get enableNotifications => 'Enable notifications';

  String get openSettings => 'Open settings';

  String get wizardWelcomeTitle => 'Welcome to Prayer.Tools';

  String get wizardWelcomeBody =>
      'Prayer.Tools helps you join prayer campaigns for places and peoples. We\'ll help you choose a campaign and a time to pray.';

  String get wizardGetStarted => 'Get started';

  String get wizardChooseCampaignTitle => 'Choose a campaign';

  String wizardConfirmCampaignTitle(String name) {
    return 'Pray for $name?';
  }

  String get wizardConfirmCampaignBody =>
      'We\'ll show you this campaign\'s prayers. Next, choose when you\'ll pray. You can change this later.';

  String get wizardPrayerTimeTitle => 'Choose a time to pray';

  String wizardPrayerTimeBody(String name) =>
      'When will you pray for $name? We can remind you on this phone.';

  String get back => 'Back';

  String get continueLabel => 'Continue';

  String get skip => 'Skip';

  String get enableNotificationsPromptBody =>
      'Enable notifications to also get these updates on your phone.';

  String get enableNotificationsButton => 'Enable notifications';

  String get signUp => 'Sign up';

  String shareMessage(String name) {
    return 'Pray with me for the $name — get the Prayer.Tools app:';
  }

  String get shareLink => 'Share link';

  String scanToPray(String name) {
    return 'Scan to get the app and pray for the $name';
  }

  String appVersion(String version) {
    return 'Version $version';
  }

  String get previousDay => 'Previous day';

  String get nextDay => 'Next day';

  String get pressBackAgainToExit => 'Press back again to exit';

  String get notificationsEnabled => 'Notifications enabled';

  String get notificationsDisabled => 'Notifications disabled';

  String get cancel => 'Cancel';

  String get chooseCampaign => 'Choose a campaign';

  String get addAnotherCampaign => 'Add another campaign';

  String get moreActions => 'More actions';

  String campaignEndedTitle(String name) => '$name has ended';

  String get campaignEndedThanks =>
      'Thank you for praying. Every prayer you prayed for this campaign was heard.';

  String prayersCount(num count) => intl.Intl.pluralLogic(
    count,
    locale: localeName,
    one: '1 prayer',
    other: '$count prayers',
  );

  /// Time spent praying: "45 min", "3 h 20 min", "2 h".
  String prayedTime(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (h == 0) return '$m min';
    return m == 0 ? '$h h' : '$h h $m min';
  }

  String get seeHowItWent => 'See how it went';

  String get clearFromHome => 'Clear from Home';

  String get pastCampaigns => 'Past campaigns';

  String get noPastCampaigns =>
      'Campaigns you have prayed for are listed here once they end or you leave them.';

  String get showAsGrid => 'Show as grid';

  String get showAsCarousel => 'Show as carousel';

  String removeCampaignTitle(String name) {
    return 'Stop praying for $name?';
  }

  String get removeCampaignBody =>
      'They will be removed from your home screen. You can add them again at any time.';

  String lastPrayerTimeIntro(String name) =>
      'This is your last prayer time for $name.';

  String removeCampaignPrayerTimes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Its $count prayer times will be deleted.',
      one: 'Its prayer time will be deleted.',
    );
    return '$_temp0';
  }

  String get stopPraying => 'Stop praying';

  String get noPrayerTimesYet => 'No prayer times yet';

  String get reminderCampaign => 'Campaign';

  String get sortEarliestFirst => 'Earliest first';

  String get sortByCampaign => 'By campaign';

  String get noCampaignsForPrayerTime =>
      'Choose a campaign to sign up for a prayer time.';

  String reminderNotificationBodyForGroup(String name) {
    return 'Open Prayer.Tools to pray for $name.';
  }

  String prayForNextGroup(String name) {
    return 'Pray for $name';
  }

  String get map => 'Map';

  String get filters => 'Filters';

  String get allLanguages => 'All languages';

  String get allStatuses => 'All statuses';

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

  String get clear => 'Clear';

  String get done => 'Done';

  String get clearFilters => 'Clear filters';

  String get chooseDay => 'Choose a day';

  /// A personal-start campaign's day, on the bar above its prayer.
  String dayNumber(int day) => 'Day $day';

  String dayOfTotal(int day, int total) => 'Day $day of $total';

  /// A day of a personal-start campaign the person hasn't reached yet.
  String dayLocked(int day) => 'Day $day, not open yet';

  /// A day the person has already prayed.
  String dayPrayed(int day) => 'Day $day, prayed';

  /// The upcoming campaign's countdown, on its card and the Pray tab.
  String startsInDays(num days) => intl.Intl.pluralLogic(
    days,
    locale: localeName,
    one: 'Starts tomorrow',
    other: 'Starts in $days days',
  );

  String get campaignNotStartedTitle => 'This campaign hasn’t started yet';

  /// [date] is when it starts, [days] how long until then.
  String campaignNotStartedBody(String date, num days) =>
      'It starts on $date, ${days == 1 ? 'tomorrow' : 'in $days days'}. '
      'Its first prayer will be here that day.';

  String get campaignNotStartedBodyUndated =>
      'Its first prayer will be here on the day it starts.';

  String get seeCampaignDetails => 'See the campaign';

  /// Above the date bar of a campaign that has ended.
  String campaignEndedNote(String date) =>
      'This campaign ended on $date. You can still read its prayers.';

  String get campaignEndedNoteUndated =>
      'This campaign has ended. You can still read its prayers.';

  /// Above the day bar of a personal-start campaign the person has finished.
  String get campaignFinishedNote =>
      'You’ve prayed every day of this campaign. You can read them again here.';

  // Campaign cards, filters and Details. Section headings and the between-
  // campaigns wording follow the website's English strings
  // (apps/public/i18n/locales/en.json).

  String get details => 'Details';

  String get landingTab => 'Campaign';

  String get aboutTab => 'About';

  String get campaignType => 'Type';

  String get allTypes => 'All types';

  String get templateRamadan => 'Ramadan';

  String get templateCrisis => 'Crisis';

  String get templateOngoing => 'Ongoing';

  String get templateOther => 'Other';

  String get stateUpcoming => 'Upcoming';

  String get stateActive => 'Live now';

  String get stateEnded => 'Ended';

  String get campaignFinished => 'Finished';

  String get campaignUnavailable => 'No longer available';

  String get removeCampaign => 'Remove';

  String get prayerLanguage => 'Prayer language';

  String get prayerLanguageHint =>
      'The language prayers are shown in. The app itself stays in English for now.';

  String get sameAsApp => 'Same as app';

  String get sortBy => 'Sort by';

  String get sortStartingSoonest => 'Starting soonest';

  String get sortFurthestFromGoal => 'Furthest from goal';

  String get sortAlphabetical => 'A–Z';

  String startsOn(String date) => 'Starts $date';

  String endedOn(String date) => 'Ended $date';

  String liveUntil(String date) => 'Live now · until $date';

  String get liveNow => 'Live now';

  String get startAnyDay => 'Start any day';

  String goalPercent(num percent) => '$percent% of goal';

  String get landingGoalTitle => 'Our progress';

  String get landingWhyTitle => 'Why we pray';

  String get landingAboutTitle => 'About this campaign';

  String get landingAboutTitleRamadan => 'About Ramadan';

  String get landingStoriesTitle => 'Stories';

  String get landingHowTitle => 'How it works';

  List<String> get landingHowSteps => const [
    'Sign up to pray',
    'Receive reminders',
    'Spend time in prayer',
    'Encounter God as you pray',
  ];

  String get landingSignupTitle => 'Sign up to pray';

  String get landingSignupIntro =>
      'Choose a time to pray and receive reminders.';

  String get landingTodayTitle => "Today's prayer";

  String get continuePraying => 'Keep reading and pray';

  String get landingShareTitle => 'Invite others to pray';

  String get landingShareBody =>
      'Prayer grows when friends pray together. Share this campaign with someone who would join you.';

  String get landingContactTitle => 'Contact us';

  String get landingContactBody =>
      'Questions about this campaign, or found a typo in the prayer guide? Send us a message.';

  String get landingSideNow => 'Also happening now';

  String get landingSideSoon => 'Coming up';

  String get storyAnonymous => 'Anonymous';

  String signedUpSince(num count, String date) => intl.Intl.pluralLogic(
    count,
    locale: localeName,
    one: '1 person has signed up since $date',
    other: '$count people have signed up since $date',
  );

  String get aboutTogetherTitle => 'Why we pray together';

  String get aboutPrayerToolsTitle => 'Why Prayer.Tools';

  String get aboutPrayerToolsBody =>
      'Prayer.Tools exists for discipleship through prayer. Prayer changes the people and places we pray for, and it changes us as we pray. We built prayer campaigns so that anyone who carries a people, a place or an event on their heart can gather others to pray, and help them pray in ways that are both biblical and strategic.\n\nPrayer.Tools is free for every campaign. It runs on a heavenly economy: people give their time, skills and money so that others can use these tools freely, just as we have freely received (Matthew 10:8). If these tools help you pray, you can be part of that by giving.';

  String get betweenThanks => 'Thank you for praying';

  String get betweenEnded => 'This campaign has ended.';

  String get betweenResults => 'Final results';

  String betweenAgainTitle(String campaign) => '$campaign is running again';

  String get betweenNotifyTitle => 'Notify me when this campaign runs again';

  String get betweenNotifyButton => 'Notify me';

  String nCommitments(num count) => intl.Intl.pluralLogic(
    count,
    locale: localeName,
    one: '1 person prayed',
    other: '$count people prayed',
  );

  String get openCampaign => 'Find out more';

  String get feedback => 'Feedback';

  String get sendFeedback => 'Send feedback';

  String get feedbackIntro =>
      'Spotted a problem or have an idea? Tell the Prayer.Tools team.';

  String get feedbackProblem => 'Problem';

  String get feedbackIdea => 'Idea';

  String get feedbackProblemLabel => 'What went wrong?';

  String get feedbackIdeaLabel => 'What is your idea?';

  String get feedbackYourName => 'Your name';

  String get feedbackYourEmail => 'Your email (optional)';

  String get feedbackEmailHint => 'So we can reply to you';

  String get feedbackSend => 'Send';

  String get feedbackScreenshot => 'Screenshot of this screen';

  String get feedbackIncludeScreenshot => 'Include a screenshot';

  String get feedbackScreenshotHint => 'Of the screen you were on';

  String get feedbackDetailsIncluded =>
      'Your app version, device model and the screen you were on are sent '
      'with it, to help us look into it.';

  String get feedbackSent => 'Thank you! Your feedback was sent.';

  String get feedbackOffline =>
      'Could not send your feedback. Check your connection and try again.';

  String get feedbackTooMany =>
      'You have sent several in a short time. Please try again in a minute.';

  String get feedbackInvalidEmail => 'Please check your email address.';

  String get feedbackFailed =>
      'Could not send your feedback. Please try again later.';
}
