import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_strings_ar.dart';
import 'app_strings_az.dart';
import 'app_strings_de.dart';
import 'app_strings_en.dart';
import 'app_strings_es.dart';
import 'app_strings_fr.dart';
import 'app_strings_hi.dart';
import 'app_strings_id.dart';
import 'app_strings_it.dart';
import 'app_strings_kn.dart';
import 'app_strings_ko.dart';
import 'app_strings_ne.dart';
import 'app_strings_nl.dart';
import 'app_strings_pt.dart';
import 'app_strings_ro.dart';
import 'app_strings_ru.dart';
import 'app_strings_ta.dart';
import 'app_strings_te.dart';
import 'app_strings_th.dart';
import 'app_strings_tr.dart';
import 'app_strings_uk.dart';
import 'app_strings_ur.dart';
import 'app_strings_vi.dart';
import 'app_strings_wo.dart';
import 'app_strings_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppStrings
/// returned by `AppStrings.of(context)`.
///
/// Applications need to include `AppStrings.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'strings/app_strings.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppStrings.localizationsDelegates,
///   supportedLocales: AppStrings.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppStrings.supportedLocales
/// property.
abstract class AppStrings {
  AppStrings(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppStrings of(BuildContext context) {
    return Localizations.of<AppStrings>(context, AppStrings)!;
  }

  static const LocalizationsDelegate<AppStrings> delegate =
      _AppStringsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('az'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('hi'),
    Locale('id'),
    Locale('it'),
    Locale('kn'),
    Locale('ko'),
    Locale('ne'),
    Locale('nl'),
    Locale('pt'),
    Locale('ro'),
    Locale('ru'),
    Locale('ta'),
    Locale('te'),
    Locale('th'),
    Locale('tr'),
    Locale('uk'),
    Locale('ur'),
    Locale('vi'),
    Locale('wo'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Prayer.Tools'**
  String get appName;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @pray.
  ///
  /// In en, this message translates to:
  /// **'Pray'**
  String get pray;

  /// No description provided for @campaigns.
  ///
  /// In en, this message translates to:
  /// **'Campaigns'**
  String get campaigns;

  /// No description provided for @nCampaigns.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No Campaigns} =1{1 Campaign} other{{count} Campaigns}}'**
  String nCampaigns(num count);

  /// No description provided for @searchCampaigns.
  ///
  /// In en, this message translates to:
  /// **'Search Campaigns'**
  String get searchCampaigns;

  /// No description provided for @prayerTimes.
  ///
  /// In en, this message translates to:
  /// **'Prayer times'**
  String get prayerTimes;

  /// No description provided for @yourPrayerTimes.
  ///
  /// In en, this message translates to:
  /// **'Your prayer times'**
  String get yourPrayerTimes;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// Settings section heading: who the person is signed in as, or sign-in.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountSection;

  /// No description provided for @signInIntro.
  ///
  /// In en, this message translates to:
  /// **'Sign in to keep your campaigns and prayers on every phone, and on prayer.tools.'**
  String get signInIntro;

  /// No description provided for @signInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get signInWithGoogle;

  /// No description provided for @signInWithApple.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Apple'**
  String get signInWithApple;

  /// No description provided for @signInWithEmail.
  ///
  /// In en, this message translates to:
  /// **'Sign in with email'**
  String get signInWithEmail;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailAddress;

  /// No description provided for @emailSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send me a code'**
  String get emailSendCode;

  /// No description provided for @emailCodeSent.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to {email}. Enter it here.'**
  String emailCodeSent(String email);

  /// No description provided for @emailCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get emailCodeLabel;

  /// No description provided for @emailCodeWrong.
  ///
  /// In en, this message translates to:
  /// **'That code is wrong or has expired. Check it, or ask for a new one.'**
  String get emailCodeWrong;

  /// No description provided for @emailCodeTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Please wait a while and try again.'**
  String get emailCodeTooMany;

  /// [wait] is a length of time: "42 min".
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Try again in {wait}.'**
  String emailCodeTooManyWait(String wait);

  /// No description provided for @emailResendCode.
  ///
  /// In en, this message translates to:
  /// **'Send a new code'**
  String get emailResendCode;

  /// The resend button while it waits; [time] counts down: "0:30".
  ///
  /// In en, this message translates to:
  /// **'Send a new code in {time}'**
  String emailResendCodeIn(String time);

  /// No description provided for @emailUseAnother.
  ///
  /// In en, this message translates to:
  /// **'Use another email'**
  String get emailUseAnother;

  /// No description provided for @signInNamedNote.
  ///
  /// In en, this message translates to:
  /// **'Campaigns you follow will see your name and email.'**
  String get signInNamedNote;

  /// No description provided for @signedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {email}'**
  String signedInAs(String email);

  /// No description provided for @signInFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign-in didn\'t work. Please try again.'**
  String get signInFailed;

  /// No description provided for @signInOffline.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in. Check your connection and try again.'**
  String get signInOffline;

  /// The account has admin access, so its Google or Apple login must be confirmed by email on the website before the app can use it.
  ///
  /// In en, this message translates to:
  /// **'This account needs confirming on the website first. Sign in there with the same Google or Apple login, then try again here.'**
  String get signInConfirmOnWeb;

  /// After signing in: the account already had a different prayer time on the web in a personal-start campaign, and one was kept.
  ///
  /// In en, this message translates to:
  /// **'You had a different prayer time on the web for a campaign you pray through one day at a time. It has one prayer time per person, so we kept the one you were further along with.'**
  String get combinedTimesIntro;

  /// No description provided for @combinedTimeLine.
  ///
  /// In en, this message translates to:
  /// **'{campaign}: you now pray at {time}'**
  String combinedTimeLine(String campaign, String time);

  /// No description provided for @combinedTimesChange.
  ///
  /// In en, this message translates to:
  /// **'Change time'**
  String get combinedTimesChange;

  /// No description provided for @openWebsite.
  ///
  /// In en, this message translates to:
  /// **'Open the website'**
  String get openWebsite;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @couldNotLoadCampaignsMessage.
  ///
  /// In en, this message translates to:
  /// **'Could not load campaigns.'**
  String get couldNotLoadCampaignsMessage;

  /// No description provided for @selectCampaign.
  ///
  /// In en, this message translates to:
  /// **'Select a campaign'**
  String get selectCampaign;

  /// No description provided for @deselect.
  ///
  /// In en, this message translates to:
  /// **'Deselect'**
  String get deselect;

  /// No description provided for @campaign.
  ///
  /// In en, this message translates to:
  /// **'Campaign'**
  String get campaign;

  /// No description provided for @couldNotLoadCampaignDetailsMessage.
  ///
  /// In en, this message translates to:
  /// **'Could not load campaign details.'**
  String get couldNotLoadCampaignDetailsMessage;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// Theme: follow the device's light or dark mode.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @campaignsTab.
  ///
  /// In en, this message translates to:
  /// **'Campaigns'**
  String get campaignsTab;

  /// No description provided for @pauseAndPray.
  ///
  /// In en, this message translates to:
  /// **'Pause & Pray'**
  String get pauseAndPray;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @selected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get selected;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @partial.
  ///
  /// In en, this message translates to:
  /// **'Partial'**
  String get partial;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @amen.
  ///
  /// In en, this message translates to:
  /// **'Amen'**
  String get amen;

  /// Screen-reader label of the prayer timer button before it runs.
  ///
  /// In en, this message translates to:
  /// **'Start the prayer timer'**
  String get timerStart;

  /// Screen-reader label of the prayer timer button while it runs.
  ///
  /// In en, this message translates to:
  /// **'Pause the prayer timer'**
  String get timerPause;

  /// Screen-reader label of the prayer timer button once time is up.
  ///
  /// In en, this message translates to:
  /// **'Start the prayer timer again'**
  String get timerRestart;

  /// The prayer timer's menu button: its length and sound.
  ///
  /// In en, this message translates to:
  /// **'Choose how long to pray'**
  String get timerLength;

  /// The prayer timer once time is up.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get timerDone;

  /// Minutes left on the prayer timer, and its lengths in the menu.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String timerMin(int n);

  /// A switch in the prayer timer's menu.
  ///
  /// In en, this message translates to:
  /// **'Sound when time is up'**
  String get timerSound;

  /// The notification when the prayer timer ends; its title is the campaign's name.
  ///
  /// In en, this message translates to:
  /// **'Your time of prayer is up.'**
  String get timerNotificationBody;

  /// Under the Amen button, beside the button that opens a field for how many prayed together.
  ///
  /// In en, this message translates to:
  /// **'Praying as a group?'**
  String get groupQuestion;

  /// Button after "Praying as a group?": opens a field for how many prayed together.
  ///
  /// In en, this message translates to:
  /// **'Tell us how many'**
  String get groupTellUs;

  /// Label of the number field for a group prayer.
  ///
  /// In en, this message translates to:
  /// **'How many people prayed together (including you)?'**
  String get groupCount;

  /// Sends how many prayed together.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get groupSubmit;

  /// After sending how many prayed together.
  ///
  /// In en, this message translates to:
  /// **'Thank you! Your group\'s prayers are counted.'**
  String get groupThanks;

  /// Under the group count when it is outside the range that can be sent.
  ///
  /// In en, this message translates to:
  /// **'Enter a number from {min} to {max}.'**
  String groupCountRange(int min, int max);

  /// No description provided for @noCampaignSelected.
  ///
  /// In en, this message translates to:
  /// **'Choose a campaign to start praying.'**
  String get noCampaignSelected;

  /// No description provided for @couldNotLoadPrayerContent.
  ///
  /// In en, this message translates to:
  /// **'Could not load prayer content.'**
  String get couldNotLoadPrayerContent;

  /// No description provided for @noPrayerContentAvailable.
  ///
  /// In en, this message translates to:
  /// **'There is no prayer for this day.'**
  String get noPrayerContentAvailable;

  /// No description provided for @prayerThankYouTitle.
  ///
  /// In en, this message translates to:
  /// **'Thank you for praying'**
  String get prayerThankYouTitle;

  /// No description provided for @prayedToday.
  ///
  /// In en, this message translates to:
  /// **'Prayed today'**
  String get prayedToday;

  /// No description provided for @pictureCreditLabel.
  ///
  /// In en, this message translates to:
  /// **'Picture credit'**
  String get pictureCreditLabel;

  /// No description provided for @clearSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearchLabel;

  /// No description provided for @forwardLabel.
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get forwardLabel;

  /// No description provided for @prayerRecordedAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Prayer recorded'**
  String get prayerRecordedAnnouncement;

  /// No description provided for @prayingWithYou.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} praying now}}'**
  String prayingWithYou(num count);

  /// No description provided for @newPrayerTime.
  ///
  /// In en, this message translates to:
  /// **'New prayer time'**
  String get newPrayerTime;

  /// No description provided for @editPrayerTime.
  ///
  /// In en, this message translates to:
  /// **'Edit prayer time'**
  String get editPrayerTime;

  /// No description provided for @signUpToPray.
  ///
  /// In en, this message translates to:
  /// **'When will you pray for {name}?'**
  String signUpToPray(String name);

  /// No description provided for @prayerTimeNumber.
  ///
  /// In en, this message translates to:
  /// **'Prayer time {n}'**
  String prayerTimeNumber(int n);

  /// No description provided for @addAnotherTime.
  ///
  /// In en, this message translates to:
  /// **'Add another time'**
  String get addAnotherTime;

  /// No description provided for @removeThisTime.
  ///
  /// In en, this message translates to:
  /// **'Remove this time'**
  String get removeThisTime;

  /// No description provided for @timezone.
  ///
  /// In en, this message translates to:
  /// **'Time zone'**
  String get timezone;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @daysOfWeek.
  ///
  /// In en, this message translates to:
  /// **'Days of week'**
  String get daysOfWeek;

  /// No description provided for @everyDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get everyDay;

  /// No description provided for @noDaysSelected.
  ///
  /// In en, this message translates to:
  /// **'No days selected'**
  String get noDaysSelected;

  /// No description provided for @changeNotSaved.
  ///
  /// In en, this message translates to:
  /// **'A change couldn\'t be saved on Prayer.Tools, so it was undone.'**
  String get changeNotSaved;

  /// No description provided for @prayerTimeNotSavedEnded.
  ///
  /// In en, this message translates to:
  /// **'This campaign has ended, so the prayer time wasn\'t saved.'**
  String get prayerTimeNotSavedEnded;

  /// No description provided for @prayerTimeNotSavedLimit.
  ///
  /// In en, this message translates to:
  /// **'A campaign can have up to 24 prayer times, so this one wasn\'t saved.'**
  String get prayerTimeNotSavedLimit;

  /// No description provided for @prayerTimeLimitReached.
  ///
  /// In en, this message translates to:
  /// **'This campaign has 24 prayer times, the most it can have.'**
  String get prayerTimeLimitReached;

  /// No description provided for @prayerTimeSaved.
  ///
  /// In en, this message translates to:
  /// **'Prayer time saved.'**
  String get prayerTimeSaved;

  /// No description provided for @monthlyOnDay.
  ///
  /// In en, this message translates to:
  /// **'{day, plural, =1{1st of each month} other{{day}th of each month}}'**
  String monthlyOnDay(int day);

  /// No description provided for @monthlyOnWeekday.
  ///
  /// In en, this message translates to:
  /// **'First {weekday} of each month'**
  String monthlyOnWeekday(String weekday);

  /// No description provided for @onChosenDates.
  ///
  /// In en, this message translates to:
  /// **'On chosen dates'**
  String get onChosenDates;

  /// No description provided for @dayOfMonth.
  ///
  /// In en, this message translates to:
  /// **'Day of the month'**
  String get dayOfMonth;

  /// No description provided for @prayerLength.
  ///
  /// In en, this message translates to:
  /// **'How long'**
  String get prayerLength;

  /// No description provided for @minutesLabel.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{1 minute} other{{minutes} minutes}}'**
  String minutesLabel(int minutes);

  /// No description provided for @reminderNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Time to pray'**
  String get reminderNotificationTitle;

  /// No description provided for @reminderNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'Open Prayer.Tools to start today\'s prayer.'**
  String get reminderNotificationBody;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @notificationsDisabledStatus.
  ///
  /// In en, this message translates to:
  /// **'Notifications are turned off, so your prayer reminders won\'t appear.'**
  String get notificationsDisabledStatus;

  /// No description provided for @notificationsHowToEnable.
  ///
  /// In en, this message translates to:
  /// **'Tap below to open settings, then allow notifications for Prayer.Tools.'**
  String get notificationsHowToEnable;

  /// No description provided for @exactAlarmsDisabledStatus.
  ///
  /// In en, this message translates to:
  /// **'Exact alarms aren\'t allowed for Prayer.Tools, so your prayer reminders may arrive several minutes late.'**
  String get exactAlarmsDisabledStatus;

  /// No description provided for @allowExactAlarms.
  ///
  /// In en, this message translates to:
  /// **'Allow exact alarms'**
  String get allowExactAlarms;

  /// No description provided for @exactAlarmsPromptBody.
  ///
  /// In en, this message translates to:
  /// **'For your prayer reminders to arrive right on time, allow Prayer.Tools to use exact alarms.'**
  String get exactAlarmsPromptBody;

  /// No description provided for @allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allow;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @enableNotifications.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications'**
  String get enableNotifications;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @wizardWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Prayer.Tools'**
  String get wizardWelcomeTitle;

  /// No description provided for @wizardWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Prayer.Tools helps you join prayer campaigns for places and peoples. We\'ll help you choose a campaign and a time to pray.'**
  String get wizardWelcomeBody;

  /// No description provided for @wizardGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get wizardGetStarted;

  /// No description provided for @wizardChooseCampaignTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a campaign'**
  String get wizardChooseCampaignTitle;

  /// No description provided for @wizardConfirmCampaignTitle.
  ///
  /// In en, this message translates to:
  /// **'Pray for {name}?'**
  String wizardConfirmCampaignTitle(String name);

  /// No description provided for @wizardConfirmCampaignBody.
  ///
  /// In en, this message translates to:
  /// **'We\'ll show you this campaign\'s prayers. Next, choose when you\'ll pray. You can change this later.'**
  String get wizardConfirmCampaignBody;

  /// No description provided for @wizardPrayerTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a time to pray'**
  String get wizardPrayerTimeTitle;

  /// No description provided for @wizardPrayerTimeBody.
  ///
  /// In en, this message translates to:
  /// **'When will you pray for {name}? We can remind you on this phone.'**
  String wizardPrayerTimeBody(String name);

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @enableNotificationsPromptBody.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications to also get these updates on your phone.'**
  String get enableNotificationsPromptBody;

  /// No description provided for @enableNotificationsButton.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications'**
  String get enableNotificationsButton;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUp;

  /// No description provided for @shareMessage.
  ///
  /// In en, this message translates to:
  /// **'Pray with me for the {name} — get the Prayer.Tools app:'**
  String shareMessage(String name);

  /// No description provided for @shareLink.
  ///
  /// In en, this message translates to:
  /// **'Share link'**
  String get shareLink;

  /// No description provided for @scanToPray.
  ///
  /// In en, this message translates to:
  /// **'Scan to get the app and pray for the {name}'**
  String scanToPray(String name);

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String appVersion(String version);

  /// No description provided for @previousDay.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get previousDay;

  /// No description provided for @nextDay.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get nextDay;

  /// No description provided for @pressBackAgainToExit.
  ///
  /// In en, this message translates to:
  /// **'Press back again to exit'**
  String get pressBackAgainToExit;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @chooseCampaign.
  ///
  /// In en, this message translates to:
  /// **'Choose a campaign'**
  String get chooseCampaign;

  /// No description provided for @addAnotherCampaign.
  ///
  /// In en, this message translates to:
  /// **'Add another campaign'**
  String get addAnotherCampaign;

  /// No description provided for @moreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get moreActions;

  /// No description provided for @campaignEndedTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} has ended'**
  String campaignEndedTitle(String name);

  /// No description provided for @campaignEndedThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you for praying. Every prayer you prayed for this campaign was heard.'**
  String get campaignEndedThanks;

  /// No description provided for @prayersCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 prayer} other{{count} prayers}}'**
  String prayersCount(num count);

  /// No description provided for @seeHowItWent.
  ///
  /// In en, this message translates to:
  /// **'See how it went'**
  String get seeHowItWent;

  /// No description provided for @clearFromHome.
  ///
  /// In en, this message translates to:
  /// **'Clear from Home'**
  String get clearFromHome;

  /// No description provided for @pastCampaigns.
  ///
  /// In en, this message translates to:
  /// **'Past campaigns'**
  String get pastCampaigns;

  /// No description provided for @noPastCampaigns.
  ///
  /// In en, this message translates to:
  /// **'Campaigns you have prayed for are listed here once they end or you leave them.'**
  String get noPastCampaigns;

  /// No description provided for @showAsGrid.
  ///
  /// In en, this message translates to:
  /// **'Show as grid'**
  String get showAsGrid;

  /// No description provided for @showAsCarousel.
  ///
  /// In en, this message translates to:
  /// **'Show as carousel'**
  String get showAsCarousel;

  /// No description provided for @removeCampaignTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop praying for {name}?'**
  String removeCampaignTitle(String name);

  /// No description provided for @removeCampaignBody.
  ///
  /// In en, this message translates to:
  /// **'They will be removed from your home screen. You can add them again at any time.'**
  String get removeCampaignBody;

  /// No description provided for @lastPrayerTimeIntro.
  ///
  /// In en, this message translates to:
  /// **'This is your last prayer time for {name}.'**
  String lastPrayerTimeIntro(String name);

  /// No description provided for @removeCampaignPrayerTimes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Its prayer time will be deleted.} other{Its {count} prayer times will be deleted.}}'**
  String removeCampaignPrayerTimes(num count);

  /// No description provided for @stopPraying.
  ///
  /// In en, this message translates to:
  /// **'Stop praying'**
  String get stopPraying;

  /// No description provided for @noPrayerTimesYet.
  ///
  /// In en, this message translates to:
  /// **'No prayer times yet'**
  String get noPrayerTimesYet;

  /// No description provided for @reminderCampaign.
  ///
  /// In en, this message translates to:
  /// **'Campaign'**
  String get reminderCampaign;

  /// No description provided for @sortEarliestFirst.
  ///
  /// In en, this message translates to:
  /// **'Earliest first'**
  String get sortEarliestFirst;

  /// No description provided for @sortByCampaign.
  ///
  /// In en, this message translates to:
  /// **'By campaign'**
  String get sortByCampaign;

  /// No description provided for @noCampaignsForPrayerTime.
  ///
  /// In en, this message translates to:
  /// **'Choose a campaign to sign up for a prayer time.'**
  String get noCampaignsForPrayerTime;

  /// No description provided for @reminderNotificationBodyForGroup.
  ///
  /// In en, this message translates to:
  /// **'Open Prayer.Tools to pray for {name}.'**
  String reminderNotificationBodyForGroup(String name);

  /// No description provided for @prayForNextGroup.
  ///
  /// In en, this message translates to:
  /// **'Pray for {name}'**
  String prayForNextGroup(String name);

  /// No description provided for @map.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get map;

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @allLanguages.
  ///
  /// In en, this message translates to:
  /// **'All languages'**
  String get allLanguages;

  /// No description provided for @allStatuses.
  ///
  /// In en, this message translates to:
  /// **'All statuses'**
  String get allStatuses;

  /// No description provided for @nSelected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{None selected} =1{1 selected} other{{count} selected}}'**
  String nSelected(num count);

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @chooseDay.
  ///
  /// In en, this message translates to:
  /// **'Choose a day'**
  String get chooseDay;

  /// A personal-start campaign's day, on the bar above its prayer.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String dayNumber(int day);

  /// No description provided for @dayOfTotal.
  ///
  /// In en, this message translates to:
  /// **'Day {day} of {total}'**
  String dayOfTotal(int day, int total);

  /// A day of a personal-start campaign the person hasn't reached yet.
  ///
  /// In en, this message translates to:
  /// **'Day {day}, not open yet'**
  String dayLocked(int day);

  /// A day the person has already prayed.
  ///
  /// In en, this message translates to:
  /// **'Day {day}, prayed'**
  String dayPrayed(int day);

  /// The upcoming campaign's countdown when it starts tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Starts tomorrow'**
  String get startsTomorrow;

  /// The upcoming campaign's countdown, on its card and the Pray tab.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, other{Starts in {days} days}}'**
  String startsInDays(num days);

  /// No description provided for @campaignNotStartedTitle.
  ///
  /// In en, this message translates to:
  /// **'This campaign hasn’t started yet'**
  String get campaignNotStartedTitle;

  /// [date] is when the campaign starts: tomorrow.
  ///
  /// In en, this message translates to:
  /// **'It starts on {date}, tomorrow. Its first prayer will be here that day.'**
  String campaignNotStartedTomorrow(String date);

  /// [date] is when it starts, [days] how long until then.
  ///
  /// In en, this message translates to:
  /// **'It starts on {date}, {days, plural, other{in {days} days}}. Its first prayer will be here that day.'**
  String campaignNotStartedBody(String date, num days);

  /// No description provided for @campaignNotStartedBodyUndated.
  ///
  /// In en, this message translates to:
  /// **'Its first prayer will be here on the day it starts.'**
  String get campaignNotStartedBodyUndated;

  /// No description provided for @seeCampaignDetails.
  ///
  /// In en, this message translates to:
  /// **'See the campaign'**
  String get seeCampaignDetails;

  /// Above the date bar of a campaign that has ended.
  ///
  /// In en, this message translates to:
  /// **'This campaign ended on {date}. You can still read its prayers.'**
  String campaignEndedNote(String date);

  /// No description provided for @campaignEndedNoteUndated.
  ///
  /// In en, this message translates to:
  /// **'This campaign has ended. You can still read its prayers.'**
  String get campaignEndedNoteUndated;

  /// Above the day bar of a personal-start campaign the person has finished.
  ///
  /// In en, this message translates to:
  /// **'You’ve prayed every day of this campaign. You can read them again here.'**
  String get campaignFinishedNote;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @landingTab.
  ///
  /// In en, this message translates to:
  /// **'Campaign'**
  String get landingTab;

  /// No description provided for @aboutTab.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTab;

  /// No description provided for @campaignType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get campaignType;

  /// No description provided for @allTypes.
  ///
  /// In en, this message translates to:
  /// **'All types'**
  String get allTypes;

  /// No description provided for @templateRamadan.
  ///
  /// In en, this message translates to:
  /// **'Ramadan'**
  String get templateRamadan;

  /// No description provided for @templateCrisis.
  ///
  /// In en, this message translates to:
  /// **'Crisis'**
  String get templateCrisis;

  /// No description provided for @templateOngoing.
  ///
  /// In en, this message translates to:
  /// **'Ongoing'**
  String get templateOngoing;

  /// No description provided for @templateOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get templateOther;

  /// No description provided for @stateUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get stateUpcoming;

  /// No description provided for @stateActive.
  ///
  /// In en, this message translates to:
  /// **'Live now'**
  String get stateActive;

  /// No description provided for @stateEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get stateEnded;

  /// No description provided for @campaignFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get campaignFinished;

  /// No description provided for @campaignUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No longer available'**
  String get campaignUnavailable;

  /// No description provided for @removeCampaign.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeCampaign;

  /// No description provided for @prayerLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get prayerLanguage;

  /// No description provided for @prayerLanguageHint.
  ///
  /// In en, this message translates to:
  /// **'The language the app and its prayers are shown in. A campaign you set to its own language keeps it.'**
  String get prayerLanguageHint;

  /// No description provided for @sameAsApp.
  ///
  /// In en, this message translates to:
  /// **'Same as app'**
  String get sameAsApp;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortBy;

  /// No description provided for @sortStartingSoonest.
  ///
  /// In en, this message translates to:
  /// **'Starting soonest'**
  String get sortStartingSoonest;

  /// No description provided for @sortFurthestFromGoal.
  ///
  /// In en, this message translates to:
  /// **'Furthest from goal'**
  String get sortFurthestFromGoal;

  /// No description provided for @sortAlphabetical.
  ///
  /// In en, this message translates to:
  /// **'A–Z'**
  String get sortAlphabetical;

  /// No description provided for @startsOn.
  ///
  /// In en, this message translates to:
  /// **'Starts {date}'**
  String startsOn(String date);

  /// No description provided for @endedOn.
  ///
  /// In en, this message translates to:
  /// **'Ended {date}'**
  String endedOn(String date);

  /// No description provided for @liveUntil.
  ///
  /// In en, this message translates to:
  /// **'Live now · until {date}'**
  String liveUntil(String date);

  /// No description provided for @liveNow.
  ///
  /// In en, this message translates to:
  /// **'Live now'**
  String get liveNow;

  /// No description provided for @startAnyDay.
  ///
  /// In en, this message translates to:
  /// **'Start any day'**
  String get startAnyDay;

  /// A running campaign's progress when its people goal has no target.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{n} person committed to pray} other{{n} people committed to pray}}'**
  String progressPeople(num count, String n);

  /// [progressPeople] before the campaign starts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{n} person signed up} other{{n} people signed up}}'**
  String progressPeopleUpcoming(num count, String n);

  /// [progressPeople] once the campaign has ended.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{n} person prayed} other{{n} people prayed}}'**
  String progressPeopleEnded(num count, String n);

  /// A running campaign's progress towards its people goal, above the bar.
  ///
  /// In en, this message translates to:
  /// **'{n} of {target} people committed to pray'**
  String progressPeopleTarget(String n, String target);

  /// [progressPeopleTarget] before the campaign starts.
  ///
  /// In en, this message translates to:
  /// **'{n} of {target} people signed up'**
  String progressPeopleTargetUpcoming(String n, String target);

  /// [progressPeopleTarget] once the campaign has ended.
  ///
  /// In en, this message translates to:
  /// **'{n} of {target} people prayed'**
  String progressPeopleTargetEnded(String n, String target);

  /// Progress towards a daily amount of prayer: [minutes] and [target] are times, such as "45 min" and "2 h".
  ///
  /// In en, this message translates to:
  /// **'{minutes} of {target} of prayer each day'**
  String progressPrayerTime(String minutes, String target);

  /// Progress towards covering the whole day in prayer.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of the time covered in prayer'**
  String progressCoverage(String percent);

  /// Which week an open-ended weekly campaign is in.
  ///
  /// In en, this message translates to:
  /// **'Week {n}'**
  String weekNumber(String n);

  /// Which week a weekly campaign is in.
  ///
  /// In en, this message translates to:
  /// **'Week {n} of {total}'**
  String weekOfTotal(String n, String total);

  /// Which month an open-ended monthly campaign is in.
  ///
  /// In en, this message translates to:
  /// **'Month {n}'**
  String monthNumber(String n);

  /// Which month a monthly campaign is in.
  ///
  /// In en, this message translates to:
  /// **'Month {n} of {total}'**
  String monthOfTotal(String n, String total);

  /// Days a campaign has left, today included.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{n} day left} other{{n} days left}}'**
  String daysLeft(num count, String n);

  /// Weeks a campaign has left, this one included.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{n} week left} other{{n} weeks left}}'**
  String weeksLeft(num count, String n);

  /// Months a campaign has left, this one included.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{n} month left} other{{n} months left}}'**
  String monthsLeft(num count, String n);

  /// In place of [daysLeft] on a campaign's last day.
  ///
  /// In en, this message translates to:
  /// **'Final day'**
  String get lastDay;

  /// In place of [weeksLeft] in a campaign's last week.
  ///
  /// In en, this message translates to:
  /// **'Final week'**
  String get lastWeek;

  /// In place of [monthsLeft] in a campaign's last month.
  ///
  /// In en, this message translates to:
  /// **'Final month'**
  String get lastMonth;

  /// When a campaign with no end started.
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String sinceDate(String date);

  /// How many people are praying at this moment, on the campaign page.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{n} person praying now} other{{n} people praying now}}'**
  String peoplePrayingNow(num count, String n);

  /// No description provided for @landingGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Our progress'**
  String get landingGoalTitle;

  /// No description provided for @landingWhyTitle.
  ///
  /// In en, this message translates to:
  /// **'Why we pray'**
  String get landingWhyTitle;

  /// No description provided for @landingAboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About this campaign'**
  String get landingAboutTitle;

  /// No description provided for @landingAboutTitleRamadan.
  ///
  /// In en, this message translates to:
  /// **'About Ramadan'**
  String get landingAboutTitleRamadan;

  /// No description provided for @landingStoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Stories'**
  String get landingStoriesTitle;

  /// No description provided for @landingHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get landingHowTitle;

  /// No description provided for @landingSignupTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign up to pray'**
  String get landingSignupTitle;

  /// No description provided for @landingSignupIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose a time to pray and receive reminders.'**
  String get landingSignupIntro;

  /// No description provided for @landingTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s prayer'**
  String get landingTodayTitle;

  /// No description provided for @continuePraying.
  ///
  /// In en, this message translates to:
  /// **'Keep reading and pray'**
  String get continuePraying;

  /// No description provided for @landingShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite others to pray'**
  String get landingShareTitle;

  /// No description provided for @landingShareBody.
  ///
  /// In en, this message translates to:
  /// **'Prayer grows when friends pray together. Share this campaign with someone who would join you.'**
  String get landingShareBody;

  /// No description provided for @landingContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get landingContactTitle;

  /// No description provided for @landingContactBody.
  ///
  /// In en, this message translates to:
  /// **'Questions about this campaign, or found a typo in the prayer guide? Send us a message.'**
  String get landingContactBody;

  /// No description provided for @landingSideNow.
  ///
  /// In en, this message translates to:
  /// **'Also happening now'**
  String get landingSideNow;

  /// No description provided for @landingSideSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get landingSideSoon;

  /// No description provided for @storyAnonymous.
  ///
  /// In en, this message translates to:
  /// **'Anonymous'**
  String get storyAnonymous;

  /// No description provided for @signedUpSince.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person has signed up since {date}} other{{count} people have signed up since {date}}}'**
  String signedUpSince(num count, String date);

  /// No description provided for @aboutTogetherTitle.
  ///
  /// In en, this message translates to:
  /// **'Why we pray together'**
  String get aboutTogetherTitle;

  /// No description provided for @aboutPrayerToolsTitle.
  ///
  /// In en, this message translates to:
  /// **'Why Prayer.Tools'**
  String get aboutPrayerToolsTitle;

  /// No description provided for @aboutPrayerToolsBody.
  ///
  /// In en, this message translates to:
  /// **'Prayer.Tools exists for discipleship through prayer. Prayer changes the people and places we pray for, and it changes us as we pray. We built prayer campaigns so that anyone who carries a people, a place or an event on their heart can gather others to pray, and help them pray in ways that are both biblical and strategic.\n\nPrayer.Tools is free for every campaign. It runs on a heavenly economy: people give their time, skills and money so that others can use these tools freely, just as we have freely received (Matthew 10:8). If these tools help you pray, you can be part of that by giving.'**
  String get aboutPrayerToolsBody;

  /// No description provided for @betweenThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you for praying'**
  String get betweenThanks;

  /// No description provided for @betweenEnded.
  ///
  /// In en, this message translates to:
  /// **'This campaign has ended.'**
  String get betweenEnded;

  /// The champion's call-to-action button on an ended campaign when they gave it no label.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get betweenCtaDefault;

  /// Button on an ended campaign: opens the campaign it hands on to.
  ///
  /// In en, this message translates to:
  /// **'Keep praying with {campaign}'**
  String betweenKeepPraying(String campaign);

  /// On an ended campaign, when the person already prays in the campaign it hands on to.
  ///
  /// In en, this message translates to:
  /// **'You\'re still praying with {campaign}.'**
  String betweenStillPraying(String campaign);

  /// Button on an ended campaign: opens its prayers from day 1.
  ///
  /// In en, this message translates to:
  /// **'Read the prayer guide'**
  String get betweenGuide;

  /// No description provided for @betweenResults.
  ///
  /// In en, this message translates to:
  /// **'Final results'**
  String get betweenResults;

  /// No description provided for @betweenAgainTitle.
  ///
  /// In en, this message translates to:
  /// **'{campaign} is running again'**
  String betweenAgainTitle(String campaign);

  /// No description provided for @betweenNotifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Notify me when this campaign runs again'**
  String get betweenNotifyTitle;

  /// No description provided for @betweenNotifyButton.
  ///
  /// In en, this message translates to:
  /// **'Notify me'**
  String get betweenNotifyButton;

  /// No description provided for @notifyAsked.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send a notification to this phone when it runs again.'**
  String get notifyAsked;

  /// No description provided for @notifyAskedEmail.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send you a notification and an email when it runs again.'**
  String get notifyAskedEmail;

  /// No description provided for @notifyAddEmail.
  ///
  /// In en, this message translates to:
  /// **'Email me too'**
  String get notifyAddEmail;

  /// No description provided for @notifyEmailNote.
  ///
  /// In en, this message translates to:
  /// **'We\'ll also email {email}, and {site} may send you its updates.'**
  String notifyEmailNote(String email, String site);

  /// No description provided for @notifyEmailIntro.
  ///
  /// In en, this message translates to:
  /// **'We\'ll email you when this campaign runs again, and {site} may send you its updates. Your email also signs you in, so your campaigns and prayers are kept.'**
  String notifyEmailIntro(String site);

  /// No description provided for @notifyOffline.
  ///
  /// In en, this message translates to:
  /// **'Could not send your request. Check your connection and try again.'**
  String get notifyOffline;

  /// No description provided for @notifyFailed.
  ///
  /// In en, this message translates to:
  /// **'Your request could not be sent. Please try again later.'**
  String get notifyFailed;

  /// No description provided for @openCampaign.
  ///
  /// In en, this message translates to:
  /// **'Find out more'**
  String get openCampaign;

  /// No description provided for @feedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get feedback;

  /// No description provided for @sendFeedback.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get sendFeedback;

  /// No description provided for @feedbackIntro.
  ///
  /// In en, this message translates to:
  /// **'Spotted a problem or have an idea? Tell the Prayer.Tools team.'**
  String get feedbackIntro;

  /// No description provided for @feedbackProblem.
  ///
  /// In en, this message translates to:
  /// **'Problem'**
  String get feedbackProblem;

  /// No description provided for @feedbackIdea.
  ///
  /// In en, this message translates to:
  /// **'Idea'**
  String get feedbackIdea;

  /// No description provided for @feedbackProblemLabel.
  ///
  /// In en, this message translates to:
  /// **'What went wrong?'**
  String get feedbackProblemLabel;

  /// No description provided for @feedbackIdeaLabel.
  ///
  /// In en, this message translates to:
  /// **'What is your idea?'**
  String get feedbackIdeaLabel;

  /// No description provided for @feedbackYourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get feedbackYourName;

  /// No description provided for @feedbackYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Your email (optional)'**
  String get feedbackYourEmail;

  /// No description provided for @feedbackEmailHint.
  ///
  /// In en, this message translates to:
  /// **'So we can reply to you'**
  String get feedbackEmailHint;

  /// No description provided for @feedbackSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get feedbackSend;

  /// No description provided for @feedbackScreenshot.
  ///
  /// In en, this message translates to:
  /// **'Screenshot of this screen'**
  String get feedbackScreenshot;

  /// No description provided for @feedbackIncludeScreenshot.
  ///
  /// In en, this message translates to:
  /// **'Include a screenshot'**
  String get feedbackIncludeScreenshot;

  /// No description provided for @feedbackScreenshotHint.
  ///
  /// In en, this message translates to:
  /// **'Of the screen you were on'**
  String get feedbackScreenshotHint;

  /// No description provided for @feedbackDetailsIncluded.
  ///
  /// In en, this message translates to:
  /// **'Your app version, device model and the screen you were on are sent with it, to help us look into it.'**
  String get feedbackDetailsIncluded;

  /// No description provided for @feedbackSent.
  ///
  /// In en, this message translates to:
  /// **'Thank you! Your feedback was sent.'**
  String get feedbackSent;

  /// No description provided for @feedbackOffline.
  ///
  /// In en, this message translates to:
  /// **'Could not send your feedback. Check your connection and try again.'**
  String get feedbackOffline;

  /// No description provided for @feedbackTooMany.
  ///
  /// In en, this message translates to:
  /// **'You have sent several in a short time. Please try again in a minute.'**
  String get feedbackTooMany;

  /// No description provided for @feedbackInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please check your email address.'**
  String get feedbackInvalidEmail;

  /// No description provided for @feedbackFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send your feedback. Please try again later.'**
  String get feedbackFailed;

  /// Time spent praying, under an hour: "45 min".
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String prayedMinutes(int minutes);

  /// Time spent praying, whole hours: "2 h".
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String prayedHours(int hours);

  /// Time spent praying: "3 h 20 min".
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String prayedHoursMinutes(int hours, int minutes);

  /// How it works, step 1.
  ///
  /// In en, this message translates to:
  /// **'Sign up to pray'**
  String get landingHowStep1;

  /// How it works, step 2.
  ///
  /// In en, this message translates to:
  /// **'Receive reminders'**
  String get landingHowStep2;

  /// How it works, step 3.
  ///
  /// In en, this message translates to:
  /// **'Spend time in prayer'**
  String get landingHowStep3;

  /// How it works, step 4.
  ///
  /// In en, this message translates to:
  /// **'Encounter God as you pray'**
  String get landingHowStep4;

  /// Link at the foot of a campaign's page, and the title of the sheet it opens: tells Prayer.Tools a campaign is inappropriate.
  ///
  /// In en, this message translates to:
  /// **'Report this campaign'**
  String get reportCampaign;

  /// No description provided for @reportIntro.
  ///
  /// In en, this message translates to:
  /// **'Tell the Prayer.Tools team what\'s wrong with {name}. They will look into it.'**
  String reportIntro(String name);

  /// Heading above the reasons to choose from when reporting a campaign.
  ///
  /// In en, this message translates to:
  /// **'Why are you reporting it?'**
  String get reportReason;

  /// No description provided for @reportNotPrayer.
  ///
  /// In en, this message translates to:
  /// **'Not a real prayer campaign'**
  String get reportNotPrayer;

  /// No description provided for @reportHarmful.
  ///
  /// In en, this message translates to:
  /// **'Offensive or harmful content'**
  String get reportHarmful;

  /// No description provided for @reportSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam or scam'**
  String get reportSpam;

  /// No description provided for @reportOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get reportOther;

  /// No description provided for @reportNote.
  ///
  /// In en, this message translates to:
  /// **'Anything else we should know? (optional)'**
  String get reportNote;

  /// No description provided for @reportNoteRequired.
  ///
  /// In en, this message translates to:
  /// **'What is wrong?'**
  String get reportNoteRequired;

  /// No description provided for @reportSend.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get reportSend;

  /// No description provided for @reportSent.
  ///
  /// In en, this message translates to:
  /// **'Thank you. Your report was sent.'**
  String get reportSent;

  /// No description provided for @reportOffline.
  ///
  /// In en, this message translates to:
  /// **'Could not send your report. Check your connection and try again.'**
  String get reportOffline;

  /// No description provided for @reportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send your report. Please try again later.'**
  String get reportFailed;

  /// Settings row and button that open Prayer.Tools' donation page in the browser.
  ///
  /// In en, this message translates to:
  /// **'Give to Prayer.Tools'**
  String get giveToPrayerTools;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @couldNotOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Could not open the page. Check your connection and try again.'**
  String get couldNotOpenLink;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Sign out of {email}?\n\nYour campaigns, prayer times and prayers stay on your account. This phone starts again from the beginning, and its reminders stop until you sign in again.'**
  String signOutConfirm(String email);

  /// No description provided for @signOutOffline.
  ///
  /// In en, this message translates to:
  /// **'Could not sign out. Check your connection and try again, so nothing waiting to be sent is lost.'**
  String get signOutOffline;

  /// No description provided for @signOutFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not sign out. Please try again later.'**
  String get signOutFailed;

  /// Settings row: shares a file of everything the account holds.
  ///
  /// In en, this message translates to:
  /// **'Download my data'**
  String get downloadMyData;

  /// When the data download fails.
  ///
  /// In en, this message translates to:
  /// **'Could not download your data. Check your connection and try again.'**
  String get downloadMyDataFailed;

  /// Settings row, and the button that confirms it.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteMyAccount;

  /// Title of the confirmation before deleting the account.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountConfirmTitle;

  /// The confirmation before deleting the account.
  ///
  /// In en, this message translates to:
  /// **'This removes your name, email and reminders from every campaign. The prayers you\'ve prayed still count in each campaign\'s totals, but are no longer linked to you. It cannot be undone.'**
  String get deleteAccountConfirmBody;

  /// In the confirmation, when the person runs campaign sites.
  ///
  /// In en, this message translates to:
  /// **'Your account stays because you\'re a champion of {sites}.'**
  String deleteAccountKeepsChampion(String sites);

  /// In the confirmation, when the account is an operator's or signs in to the admin app.
  ///
  /// In en, this message translates to:
  /// **'Your account stays because you also use it to sign in to the Prayer.Tools admin app.'**
  String get deleteAccountKeepsAdmin;

  /// When deleting the account fails.
  ///
  /// In en, this message translates to:
  /// **'Could not delete your account. Check your connection and try again.'**
  String get deleteAccountFailed;

  /// After deleting the account.
  ///
  /// In en, this message translates to:
  /// **'Your data has been deleted.'**
  String get accountDeleted;

  /// After deleting, when the account stays.
  ///
  /// In en, this message translates to:
  /// **'Your data has been deleted. Your account stays because you are a Prayer.Tools operator.'**
  String get accountDeletedKeptOperator;

  /// After deleting, when the account stays.
  ///
  /// In en, this message translates to:
  /// **'Your data has been deleted. Your account stays because you are on a campaign\'s team. You can delete it from your account page in the admin app.'**
  String get accountDeletedKeptTeam;

  /// After deleting, when the account stays.
  ///
  /// In en, this message translates to:
  /// **'Your data has been deleted. Your account stays because you sign in to the admin app with it using a password or Apple. You can delete it from your account page in the admin app.'**
  String get accountDeletedKeptAdminSignIn;

  /// After deleting, when the account stays.
  ///
  /// In en, this message translates to:
  /// **'Your data has been deleted. Your account stays because records you created on a campaign\'s team still refer to it.'**
  String get accountDeletedKeptRecords;

  /// A prayer time set in another time zone than the phone is in now (the person is travelling): its time where it was set, and the same moment where the phone is.
  ///
  /// In en, this message translates to:
  /// **'{time} in {place} · {localTime} here'**
  String timeThereAndHere(String time, String place, String localTime);

  /// On a Home card: every prayer time the person set in this ongoing campaign has passed.
  ///
  /// In en, this message translates to:
  /// **'Your prayer times have ended'**
  String get prayerTimesEnded;

  /// No description provided for @signUpForMore.
  ///
  /// In en, this message translates to:
  /// **'Sign up for more prayer times'**
  String get signUpForMore;

  /// No description provided for @leaveThisCampaign.
  ///
  /// In en, this message translates to:
  /// **'Leave this campaign'**
  String get leaveThisCampaign;

  /// No description provided for @renewTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep praying for {name}?'**
  String renewTitle(String name);

  /// No description provided for @renewBody.
  ///
  /// In en, this message translates to:
  /// **'Your prayer times have ended. Sign up for more to keep praying, or leave the campaign. What you prayed stays in your past campaigns.'**
  String get renewBody;

  /// No description provided for @renewNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'Your prayer times have ended. Sign up for more, or leave the campaign.'**
  String get renewNotificationBody;

  /// No description provided for @leftCampaign.
  ///
  /// In en, this message translates to:
  /// **'You left {name}.'**
  String leftCampaign(String name);

  /// Tooltip and screen-reader label of the Pray tab's campaign picture in the top bar, which drops down the campaigns the person follows.
  ///
  /// In en, this message translates to:
  /// **'Choose a campaign to pray for'**
  String get switchCampaign;

  /// Asked after someone's 3rd and 7th prayer for a campaign, and when it ends.
  ///
  /// In en, this message translates to:
  /// **'Thank you for praying for {name}. Who else could pray with you? Invite them to join.'**
  String sharePromptBody(String name);

  /// No description provided for @statsTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer so far'**
  String get statsTitle;

  /// No description provided for @statsPeople.
  ///
  /// In en, this message translates to:
  /// **'People committed to pray'**
  String get statsPeople;

  /// No description provided for @statsSignedUpTotal.
  ///
  /// In en, this message translates to:
  /// **'Signed up since the start'**
  String get statsSignedUpTotal;

  /// No description provided for @statsCommitments.
  ///
  /// In en, this message translates to:
  /// **'Prayer times'**
  String get statsCommitments;

  /// No description provided for @statsPrayers.
  ///
  /// In en, this message translates to:
  /// **'Prayers'**
  String get statsPrayers;

  /// No description provided for @statsMinutes.
  ///
  /// In en, this message translates to:
  /// **'Time in prayer'**
  String get statsMinutes;

  /// No description provided for @statsTimeCommitted.
  ///
  /// In en, this message translates to:
  /// **'Time committed'**
  String get statsTimeCommitted;

  /// No description provided for @statsGroupPrayers.
  ///
  /// In en, this message translates to:
  /// **'Prayed in groups'**
  String get statsGroupPrayers;

  /// No description provided for @statsPrayingNow.
  ///
  /// In en, this message translates to:
  /// **'Praying now'**
  String get statsPrayingNow;

  /// No description provided for @storyTitle.
  ///
  /// In en, this message translates to:
  /// **'Share a story or feedback'**
  String get storyTitle;

  /// No description provided for @storyIntro.
  ///
  /// In en, this message translates to:
  /// **'Has God answered prayer, or is something happening you want to share? Tell the team behind {site}.'**
  String storyIntro(String site);

  /// No description provided for @storyLabel.
  ///
  /// In en, this message translates to:
  /// **'Your story'**
  String get storyLabel;

  /// No description provided for @storyPermissions.
  ///
  /// In en, this message translates to:
  /// **'How may your story be used?'**
  String get storyPermissions;

  /// No description provided for @storyMayPublish.
  ///
  /// In en, this message translates to:
  /// **'This story may be published by this campaign'**
  String get storyMayPublish;

  /// No description provided for @storyMayPlatform.
  ///
  /// In en, this message translates to:
  /// **'Prayer.Tools may use this story in its communications'**
  String get storyMayPlatform;

  /// No description provided for @storyNameChoice.
  ///
  /// In en, this message translates to:
  /// **'If it is shared'**
  String get storyNameChoice;

  /// No description provided for @storyKeepAnonymous.
  ///
  /// In en, this message translates to:
  /// **'Keep me anonymous'**
  String get storyKeepAnonymous;

  /// No description provided for @storyUseName.
  ///
  /// In en, this message translates to:
  /// **'Use my name'**
  String get storyUseName;

  /// No description provided for @storySend.
  ///
  /// In en, this message translates to:
  /// **'Send story'**
  String get storySend;

  /// No description provided for @storyDone.
  ///
  /// In en, this message translates to:
  /// **'Thank you for sharing your story!'**
  String get storyDone;

  /// No description provided for @contactIntro.
  ///
  /// In en, this message translates to:
  /// **'Write to the team behind {site}. They will reply by email.'**
  String contactIntro(String site);

  /// No description provided for @contactMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get contactMessage;

  /// No description provided for @contactSend.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get contactSend;

  /// No description provided for @contactDone.
  ///
  /// In en, this message translates to:
  /// **'Thank you! Your message was sent. The team will reply by email.'**
  String get contactDone;

  /// No description provided for @signupContactInfo.
  ///
  /// In en, this message translates to:
  /// **'Contact info'**
  String get signupContactInfo;

  /// No description provided for @signupFirstName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get signupFirstName;

  /// No description provided for @signupWithApple.
  ///
  /// In en, this message translates to:
  /// **'Sign up with Apple'**
  String get signupWithApple;

  /// No description provided for @signupWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign up with Google'**
  String get signupWithGoogle;

  /// No description provided for @signupConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Stay in touch (optional)'**
  String get signupConsentTitle;

  /// No description provided for @consentSiteUpdates.
  ///
  /// In en, this message translates to:
  /// **'Send me updates from {site}'**
  String consentSiteUpdates(String site);

  /// No description provided for @consentPlatformNews.
  ///
  /// In en, this message translates to:
  /// **'Receive news from Prayer.Tools and occasional communication from GospelAmbition.org'**
  String get consentPlatformNews;

  /// No description provided for @requiredQuestions.
  ///
  /// In en, this message translates to:
  /// **'Please answer the required questions.'**
  String get requiredQuestions;

  /// No description provided for @questionRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get questionRequired;

  /// No description provided for @chooseOption.
  ///
  /// In en, this message translates to:
  /// **'Choose…'**
  String get chooseOption;

  /// No description provided for @optionalHint.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optionalHint;

  /// No description provided for @commitmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer commitment'**
  String get commitmentTitle;

  /// No description provided for @whenWillYouPray.
  ///
  /// In en, this message translates to:
  /// **'When will you pray?'**
  String get whenWillYouPray;

  /// No description provided for @howLongWillYouPray.
  ///
  /// In en, this message translates to:
  /// **'How long will you pray?'**
  String get howLongWillYouPray;

  /// No description provided for @howOften.
  ///
  /// In en, this message translates to:
  /// **'How often?'**
  String get howOften;

  /// No description provided for @dailyOption.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get dailyOption;

  /// No description provided for @datesOption.
  ///
  /// In en, this message translates to:
  /// **'Pick dates and times'**
  String get datesOption;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String stepOf(String step, String total);

  /// No description provided for @pickSlots.
  ///
  /// In en, this message translates to:
  /// **'Pick specific dates on the prayer calendar'**
  String get pickSlots;

  /// No description provided for @pickTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get pickTime;

  /// No description provided for @pickDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get pickDate;

  /// No description provided for @timeOfDay.
  ///
  /// In en, this message translates to:
  /// **'Time of day'**
  String get timeOfDay;

  /// No description provided for @overnight.
  ///
  /// In en, this message translates to:
  /// **'Overnight'**
  String get overnight;

  /// No description provided for @morning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get morning;

  /// No description provided for @afternoon.
  ///
  /// In en, this message translates to:
  /// **'Afternoon'**
  String get afternoon;

  /// No description provided for @evening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get evening;

  /// No description provided for @slotOpen.
  ///
  /// In en, this message translates to:
  /// **'Needs someone'**
  String get slotOpen;

  /// No description provided for @slotCovered.
  ///
  /// In en, this message translates to:
  /// **'Covered'**
  String get slotCovered;

  /// No description provided for @slotSelected.
  ///
  /// In en, this message translates to:
  /// **'Your choice'**
  String get slotSelected;

  /// No description provided for @slotCountKey.
  ///
  /// In en, this message translates to:
  /// **'People signed up'**
  String get slotCountKey;

  /// No description provided for @noUpcomingTimes.
  ///
  /// In en, this message translates to:
  /// **'No upcoming prayer times are available.'**
  String get noUpcomingTimes;

  /// No description provided for @pickedTimes.
  ///
  /// In en, this message translates to:
  /// **'Times you picked on the calendar'**
  String get pickedTimes;

  /// No description provided for @prayerSchedule.
  ///
  /// In en, this message translates to:
  /// **'Your prayer schedule'**
  String get prayerSchedule;

  /// No description provided for @timesShownIn.
  ///
  /// In en, this message translates to:
  /// **'Times shown in {tz}'**
  String timesShownIn(String tz);

  /// No description provided for @peopleInSlot.
  ///
  /// In en, this message translates to:
  /// **'{n} people praying'**
  String peopleInSlot(String n);

  /// No description provided for @todayLabel.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get todayLabel;

  /// No description provided for @statsTab.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get statsTab;

  /// No description provided for @seeTheStats.
  ///
  /// In en, this message translates to:
  /// **'See the stats'**
  String get seeTheStats;

  /// No description provided for @shareYourStory.
  ///
  /// In en, this message translates to:
  /// **'Share your story'**
  String get shareYourStory;

  /// No description provided for @reportSignedInEmail.
  ///
  /// In en, this message translates to:
  /// **'If we need to reply, we\'ll write to {email}.'**
  String reportSignedInEmail(String email);

  /// No description provided for @reportConfidential.
  ///
  /// In en, this message translates to:
  /// **'Only the Prayer.Tools team sees your report and email address. The campaign\'s organisers don\'t. If we use reports for anything else, we remove your details first.'**
  String get reportConfidential;

  /// No description provided for @signUpWithEmail.
  ///
  /// In en, this message translates to:
  /// **'Sign up with email'**
  String get signUpWithEmail;

  /// No description provided for @signupStepBody.
  ///
  /// In en, this message translates to:
  /// **'Sign up to keep your campaigns on every phone and to hear from the team. You can also skip this.'**
  String get signupStepBody;

  /// No description provided for @campaignUnsubscribed.
  ///
  /// In en, this message translates to:
  /// **'Unsubscribed'**
  String get campaignUnsubscribed;

  /// No description provided for @rejoinCampaign.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get rejoinCampaign;

  /// No description provided for @prayerTimePaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get prayerTimePaused;

  /// No description provided for @pausePrayerTime.
  ///
  /// In en, this message translates to:
  /// **'Pause this prayer time'**
  String get pausePrayerTime;

  /// No description provided for @resumePrayerTime.
  ///
  /// In en, this message translates to:
  /// **'Resume this prayer time'**
  String get resumePrayerTime;

  /// Button in a prayer time's editor: ends the time today; what was prayed stays counted.
  ///
  /// In en, this message translates to:
  /// **'Stop this prayer time'**
  String get stopPrayerTime;

  /// No description provided for @prayerTimePausedNote.
  ///
  /// In en, this message translates to:
  /// **'Paused: no reminders on this phone or by email until you resume it.'**
  String get prayerTimePausedNote;

  /// No description provided for @phoneRemindersOn.
  ///
  /// In en, this message translates to:
  /// **'Reminders on this phone: on'**
  String get phoneRemindersOn;

  /// No description provided for @phoneRemindersOff.
  ///
  /// In en, this message translates to:
  /// **'Reminders on this phone: off'**
  String get phoneRemindersOff;

  /// No description provided for @emailRemindersOn.
  ///
  /// In en, this message translates to:
  /// **'Reminders by email: on'**
  String get emailRemindersOn;

  /// No description provided for @emailRemindersOff.
  ///
  /// In en, this message translates to:
  /// **'Reminders by email: off'**
  String get emailRemindersOff;

  /// No description provided for @changeNotifications.
  ///
  /// In en, this message translates to:
  /// **'Change notifications'**
  String get changeNotifications;

  /// No description provided for @appNotificationsOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications are switched off in this app, so your prayer reminders won\'t appear.'**
  String get appNotificationsOff;

  /// Banner button that turns the app's notifications back on.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get turnOn;

  /// No description provided for @notificationsOnThisPhone.
  ///
  /// In en, this message translates to:
  /// **'Notifications on this phone'**
  String get notificationsOnThisPhone;

  /// The app-wide switch for this phone's notifications: local prayer reminders and pushes.
  ///
  /// In en, this message translates to:
  /// **'Prayer reminders and messages'**
  String get prayerRemindersOnThisPhone;

  /// No description provided for @prayerRemindersOnThisPhoneHelp.
  ///
  /// In en, this message translates to:
  /// **'Reminders at your prayer times, and messages from the campaigns you follow. To stop one prayer time\'s reminders, pause it.'**
  String get prayerRemindersOnThisPhoneHelp;

  /// Heading over one switch per followed campaign site, deciding whether it sends the person emails.
  ///
  /// In en, this message translates to:
  /// **'Which campaigns email you'**
  String get campaignEmailsHeading;

  /// No description provided for @campaignEmailsAll.
  ///
  /// In en, this message translates to:
  /// **'All campaigns'**
  String get campaignEmailsAll;

  /// No description provided for @campaignEmailsNone.
  ///
  /// In en, this message translates to:
  /// **'Once you follow a campaign, you can choose here whether it emails you.'**
  String get campaignEmailsNone;

  /// No description provided for @campaignEmailsAddEmail.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your email address to get prayer reminders by email too.'**
  String get campaignEmailsAddEmail;

  /// No description provided for @addToCalendar.
  ///
  /// In en, this message translates to:
  /// **'Add to calendar'**
  String get addToCalendar;

  /// No description provided for @calendarUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not open your calendar.'**
  String get calendarUnavailable;

  /// No description provided for @nameSaved.
  ///
  /// In en, this message translates to:
  /// **'Your name was saved.'**
  String get nameSaved;

  /// No description provided for @changeEmail.
  ///
  /// In en, this message translates to:
  /// **'Change email'**
  String get changeEmail;

  /// No description provided for @newEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'New email address'**
  String get newEmailAddress;

  /// No description provided for @changeEmailConfirmFirst.
  ///
  /// In en, this message translates to:
  /// **'First, confirm it\'s you: enter the 6-digit code we sent to {email}.'**
  String changeEmailConfirmFirst(String email);

  /// No description provided for @emailChanged.
  ///
  /// In en, this message translates to:
  /// **'Your email is now {email}.'**
  String emailChanged(String email);

  /// Shown to a platform admin under the Change email button, which opens the admin app's account page in the browser for them.
  ///
  /// In en, this message translates to:
  /// **'This account\'s email is changed in the admin app.'**
  String get accountEmailInAdmin;

  /// Row in the Account page's list with Download my data, shown when signed in. Opens the website's My prayer page (named "My prayer" on the site, so use the site's translation of that name) in the browser, already signed in.
  ///
  /// In en, this message translates to:
  /// **'Open My prayer on the web'**
  String get openMyPrayerOnWeb;

  /// No description provided for @couldNotSend.
  ///
  /// In en, this message translates to:
  /// **'Could not send it. Please try again later.'**
  String get couldNotSend;

  /// No description provided for @couldNotSendOffline.
  ///
  /// In en, this message translates to:
  /// **'Could not send it. Check your connection and try again.'**
  String get couldNotSendOffline;

  /// No description provided for @couldNotLoadTimes.
  ///
  /// In en, this message translates to:
  /// **'Could not load the prayer times. Check your connection and try again.'**
  String get couldNotLoadTimes;

  /// No description provided for @signedUpTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re signed up'**
  String get signedUpTitle;

  /// No description provided for @signedUpThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you for joining us in prayer!'**
  String get signedUpThanks;

  /// No description provided for @calendarFromPrayerTimes.
  ///
  /// In en, this message translates to:
  /// **'To add a date to your calendar, open it in {screen}.'**
  String calendarFromPrayerTimes(String screen);
}

class _AppStringsDelegate extends LocalizationsDelegate<AppStrings> {
  const _AppStringsDelegate();

  @override
  Future<AppStrings> load(Locale locale) {
    return SynchronousFuture<AppStrings>(lookupAppStrings(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'az',
    'de',
    'en',
    'es',
    'fr',
    'hi',
    'id',
    'it',
    'kn',
    'ko',
    'ne',
    'nl',
    'pt',
    'ro',
    'ru',
    'ta',
    'te',
    'th',
    'tr',
    'uk',
    'ur',
    'vi',
    'wo',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppStringsDelegate old) => false;
}

AppStrings lookupAppStrings(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hant':
            return AppStringsZhHant();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppStringsAr();
    case 'az':
      return AppStringsAz();
    case 'de':
      return AppStringsDe();
    case 'en':
      return AppStringsEn();
    case 'es':
      return AppStringsEs();
    case 'fr':
      return AppStringsFr();
    case 'hi':
      return AppStringsHi();
    case 'id':
      return AppStringsId();
    case 'it':
      return AppStringsIt();
    case 'kn':
      return AppStringsKn();
    case 'ko':
      return AppStringsKo();
    case 'ne':
      return AppStringsNe();
    case 'nl':
      return AppStringsNl();
    case 'pt':
      return AppStringsPt();
    case 'ro':
      return AppStringsRo();
    case 'ru':
      return AppStringsRu();
    case 'ta':
      return AppStringsTa();
    case 'te':
      return AppStringsTe();
    case 'th':
      return AppStringsTh();
    case 'tr':
      return AppStringsTr();
    case 'uk':
      return AppStringsUk();
    case 'ur':
      return AppStringsUr();
    case 'vi':
      return AppStringsVi();
    case 'wo':
      return AppStringsWo();
    case 'zh':
      return AppStringsZh();
  }

  throw FlutterError(
    'AppStrings.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
