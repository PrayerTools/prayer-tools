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

  String get reminders => 'Reminders';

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

  String get browseCampaigns => 'Browse campaigns';

  String get appearance => 'Appearance';

  String get campaignsTab => 'Campaigns';

  String get setReminder => 'Set reminder';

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

  String get selectCampaignConfirm => 'Do you want to select this campaign?';

  String switchCampaignConfirm(String currentName, String newName) {
    return 'Do you want to stop praying for $currentName and start praying for $newName?';
  }

  String get amen => 'Amen';

  String get noCampaignSelected => 'Choose a campaign to start praying.';

  String get couldNotLoadPrayerContent => 'Could not load prayer content.';

  String get noPrayerContentAvailable => 'No prayer content for today.';

  String get prayerThankYouTitle => 'Thank you for praying';

  String get prayedToday => 'Prayed today';

  String get prayerReminderTitle => 'Ready for today\'s prayer?';

  String prayerReminderBody(String campaign) {
    return 'Tap to pray for $campaign.';
  }

  String get dismissReminderLabel => 'Dismiss reminder';

  String prayForCampaignLabel(String campaign) {
    return 'Pray for $campaign';
  }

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

  String get newReminder => 'New reminder';

  String get editReminder => 'Edit reminder';

  String get save => 'Save';

  String get delete => 'Delete';

  String get time => 'Time';

  String get daysOfWeek => 'Days of week';

  String get everyDay => 'Every day';

  String get noDaysSelected => 'No days selected';

  String get noRemindersYet => 'No reminders yet';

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

  String get nextReminder => 'Next reminder';

  String nextReminderToday(String time) {
    return 'Today at $time';
  }

  String nextReminderTomorrow(String time) {
    return 'Tomorrow at $time';
  }

  String nextReminderOn(String weekday, String time) {
    return '$weekday at $time';
  }

  String nRemindersSet(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString reminders set',
      one: '1 reminder set',
      zero: 'No reminders set',
    );
    return '$_temp0';
  }

  String get wizardWelcomeTitle => 'Welcome to Prayer.Tools';

  String get wizardWelcomeBody =>
      'Prayer.Tools helps you join prayer campaigns for places and peoples. We\'ll help you choose a campaign, set a reminder, and stay in the loop.';

  String get wizardGetStarted => 'Get started';

  String get wizardChooseCampaignTitle => 'Choose a campaign';

  String wizardConfirmCampaignTitle(String name) {
    return 'Pray for $name?';
  }

  String get wizardConfirmCampaignBody =>
      'We\'ll show you prayer content and reminders for this campaign. You can change this later.';

  String get wizardSetReminderTitle => 'Set a prayer reminder';

  String get wizardSetReminderBody =>
      'We\'ll send you a gentle nudge at the time you choose. You can skip this and add reminders later.';

  String get wizardNewsSignupTitle => 'Stay in the loop';

  String get wizardNewsSignupBody =>
      'Optional. Get news about your campaign and updates from Prayer.Tools.';

  String get back => 'Back';

  String get continueLabel => 'Continue';

  String get skip => 'Skip';

  String get finish => 'Finish';

  String get nameLabel => 'Name';

  String get emailLabel => 'Email';

  String get emailInvalid => 'Please enter a valid email address.';

  String get nameRequired => 'Please enter your name.';

  String get updatesAboutMyCampaign => 'Receive updates about my campaign';

  String get updatesFromPrayerTools => 'Receive updates from Prayer.Tools';

  String get signUpForUpdates => 'Sign up for updates';

  String get newsSignupSuccessTitle => 'Thanks for signing up!';

  String newsSignupSuccessBody(String email) {
    return 'We\'ve sent a verification email to $email. Please open your inbox and tap the link to confirm your subscription.';
  }

  String get newsSignupError =>
      'Something went wrong. Please check your connection and try again.';

  String get enableNotificationsPromptBody =>
      'Enable notifications to also get these updates on your phone.';

  String get enableNotificationsButton => 'Enable notifications';

  String get accountSectionTitle => 'Your account';

  String get storageSectionTitle => 'Storage';

  String get storagePrayerData => 'Prayers and campaigns';

  String get storagePhotos => 'Photos';

  String get storageMap => 'Map';

  String get storageTotal => 'Total';

  String get storageExplanation =>
      'Prayers, campaigns, photos and map are saved on your device so they open instantly and work offline.';

  String get clearCache => 'Clear cache';

  String get clearCacheConfirmTitle => 'Clear cache?';

  String get clearCacheConfirmBody =>
      'Everything saved for quick access will be deleted and downloaded again when needed. Your campaigns, reminders and settings are kept.';

  String get cacheCleared => 'Cache cleared';

  String get emailVerified => 'Verified';

  String get emailUnverified => 'Not verified';

  String get resendVerification => 'Resend verification email';

  String get resendVerificationSent =>
      'Verification email sent. Check your inbox.';

  String resendVerificationCooldown(int seconds) {
    return 'Please wait ${seconds}s before requesting another email.';
  }

  String resendVerificationCountdown(int seconds) {
    return 'Resend in ${seconds}s';
  }

  String get signUp => 'Sign up';

  String get resendVerificationFailed =>
      'Couldn\'t send the email. Please try again.';

  String get emailsLoadError => 'Couldn\'t load your email addresses.';

  String get updateAvailableTitle => 'Update available';

  String get updateAvailableBody =>
      'A new version of Prayer.Tools is available.';

  String get updateRequiredTitle => 'Update required';

  String get updateRequiredBody =>
      'Please update to the latest version to keep using Prayer.Tools.';

  String get updateAction => 'Update';

  String get updateDismiss => 'Not now';

  String get feedback => 'Feedback';

  String get feedbackIntro =>
      'We\'d love to hear from you. Tell us what you think of the app.';

  String get feedbackTypeLabel => 'What kind of feedback?';

  String get feedbackTypeCompliment => 'Compliment';

  String get feedbackTypeSuggestion => 'Suggestion';

  String get feedbackTypeProblem => 'Problem';

  String get feedbackTypeRequired => 'Please choose a feedback type.';

  String get feedbackNameLabel => 'Name (optional)';

  String get feedbackMessageLabel => 'Message';

  String get feedbackMessageRequired => 'Please enter a message.';

  String get feedbackConsentLabel =>
      'Keep me updated with news from Prayer.Tools';

  String get feedbackSubmit => 'Send feedback';

  String get feedbackError =>
      'Something went wrong. Please check your connection and try again.';

  String get feedbackRateLimited =>
      'You\'ve sent a lot of feedback recently. Please try again later.';

  String get feedbackSuccessTitle => 'Thank you!';

  String feedbackSuccessBody(String email) {
    return 'Your feedback was sent as $email. If that isn\'t the right address, send it again with the correct one.';
  }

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

  String get myCampaignTitle => 'My Campaign';

  String get pressBackAgainToExit => 'Press back again to exit';

  String get notificationsEnabled => 'Notifications enabled';

  String get notificationsDisabled => 'Notifications disabled';

  String get cancel => 'Cancel';

  String addCampaignConfirm(String name) {
    return 'Do you want to start praying for $name?';
  }

  String get chooseCampaign => 'Choose a campaign';

  String get addAnotherCampaign => 'Add another campaign';

  String campaignLimitTitle(num count) {
    return 'You are praying for $count campaigns';
  }

  String campaignLimitBody(String name) {
    return 'That is as many as you can pray for at once. To add $name, choose one to stop praying for.';
  }

  String get swapCampaignAction => 'Swap';

  String removeCampaignTitle(String name) {
    return 'Stop praying for $name?';
  }

  String get removeCampaignBody =>
      'They will be removed from your home screen. You can add them again at any time.';

  String removeCampaignReminders(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Its $count reminders will be deleted.',
      one: 'Its reminder will be deleted.',
    );
    return '$_temp0';
  }

  String get stopPraying => 'Stop praying';

  String get noCampaignsForReminder =>
      'Choose a campaign before setting a reminder.';

  String get reminderCampaign => 'Campaign';

  String reminderNotificationBodyForGroup(String name) {
    return 'Open Prayer.Tools to pray for $name.';
  }

  String nextReminderForGroup(String time, String name) {
    return '$time for $name';
  }

  String prayForNextGroup(String name) {
    return 'Pray for $name';
  }

  String switchToCampaign(String name) {
    return 'Switch to $name';
  }

  String get map => 'Map';

  String mapOf(String name) {
    return 'Map of $name';
  }

  String get recenter => 'Recenter';

  String get mapUnavailableOffline => 'Map images unavailable offline';

  String get mapNotConfigured => 'The map isn\'t available right now';

  String get yourCampaigns => 'Your campaigns';

  String get viewMap => 'View map';

  String get viewOnMap => 'View on Map';

  String get moreInfo => 'More info';

  String get glossaryCampaign => 'Campaign';

  String get glossaryCampaignDefinition =>
      'A group of people with a shared set of beliefs, values, and culture.';

  String get glossaryCampaignAlternates => 'campaigns';

  String get locationNotAvailable => 'Location not available';

  String get couldNotLoadMapMessage => 'Could not load the map.';

  String get filters => 'Filters';

  String get sortByName => 'Sort by name';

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

  String get languageSwitchConfirm => 'Keep this language?';

  String get languageSwitchKeep => 'Keep';

  String languageSwitchUndo(String language) {
    return 'Back to $language';
  }

  String get chooseDay => 'Choose a day';

  String get starPrayer => 'Star';

  String get prayerStarred => 'Starred';

  String get downloadPrayer => 'Download';

  String get prayerDownloaded => 'Downloaded';

  String get prayerSaveFailed =>
      'Couldn\'t save this prayer. Check your connection and try again.';

  String get savedPrayers => 'Saved prayers';

  String get savedPrayersEmpty =>
      'Star a prayer where you sensed the Holy Spirit at work, or download one to pray offline, and it will appear here.';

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
}
