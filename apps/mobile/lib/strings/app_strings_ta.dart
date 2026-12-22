// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_strings.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppStringsTa extends AppStrings {
  AppStringsTa([String locale = 'ta']) : super(locale);

  @override
  String get appName => 'Prayer.Tools';

  @override
  String get home => 'முகப்பு';

  @override
  String get pray => 'ஜெபியுங்கள்';

  @override
  String get campaigns => 'செயல்பாடுகள்';

  @override
  String nCampaigns(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count செயல்பாடுகள்',
      one: '1 செயல்பாடு',
      zero: 'செயல்பாடுகள் இல்லை',
    );
    return '$_temp0';
  }

  @override
  String get searchCampaigns => 'செயல்பாடுகளைத் தேடுங்கள்';

  @override
  String get prayerTimes => 'ஜெப நேரங்கள்';

  @override
  String get yourPrayerTimes => 'உங்கள் ஜெப நேரங்கள்';

  @override
  String get settings => 'அமைப்புகள்';

  @override
  String get accountSection => 'கணக்கு';

  @override
  String get signInIntro =>
      'உங்கள் செயல்பாடுகளும் ஜெபங்களும் ஒவ்வொரு போனிலும் prayer.tools-இலும் இருக்க உள்நுழையவும்.';

  @override
  String get signInWithGoogle => 'Google மூலம் உள்நுழைக';

  @override
  String get signInWithApple => 'Apple மூலம் உள்நுழைக';

  @override
  String get signInWithEmail => 'மின்னஞ்சல் மூலம் உள்நுழைக';

  @override
  String get signIn => 'உள்நுழைக';

  @override
  String get emailAddress => 'மின்னஞ்சல் முகவரி';

  @override
  String get emailSendCode => 'எனக்குக் குறியீடு அனுப்புக';

  @override
  String emailCodeSent(String email) {
    return '$email முகவரிக்கு 6 இலக்கக் குறியீட்டை அனுப்பினோம். அதை இங்கே உள்ளிடுங்கள்.';
  }

  @override
  String get emailCodeLabel => '6 இலக்கக் குறியீடு';

  @override
  String get emailCodeWrong =>
      'இந்தக் குறியீடு தவறானது அல்லது காலாவதியானது. சரிபார்க்கவும் அல்லது புதியதைக் கேளுங்கள்.';

  @override
  String get emailCodeTooMany =>
      'அதிக முயற்சிகள். சிறிது நேரம் காத்திருந்து மீண்டும் முயலுங்கள்.';

  @override
  String emailCodeTooManyWait(String wait) {
    return 'அதிக முயற்சிகள். மீண்டும் முயல மீதமுள்ள நேரம்: $wait.';
  }

  @override
  String get emailResendCode => 'புதிய குறியீடு அனுப்புக';

  @override
  String emailResendCodeIn(String time) {
    return 'புதிய குறியீடு அனுப்புக ($time)';
  }

  @override
  String get emailUseAnother => 'வேறு மின்னஞ்சலைப் பயன்படுத்துக';

  @override
  String get signInNamedNote =>
      'நீங்கள் பின்தொடரும் செயல்பாடுகள் உங்கள் பெயரையும் ஈமெயிலையும் பார்க்கும்.';

  @override
  String signedInAs(String email) {
    return '$email ஆக உள்நுழைந்துள்ளீர்கள்';
  }

  @override
  String get signInFailed => 'உள்நுழைய முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get signInOffline =>
      'உள்நுழைய முடியவில்லை. இணைப்பைச் சரிபார்த்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get signInConfirmOnWeb =>
      'இந்தக் கணக்கை முதலில் இணையதளத்தில் உறுதிப்படுத்த வேண்டும். அங்கே அதே Google அல்லது Apple உள்நுழைவுடன் உள்நுழைந்து, பிறகு இங்கே மீண்டும் முயற்சிக்கவும்.';

  @override
  String get combinedTimesIntro =>
      'நாள்தோறும் ஜெபிக்கும் ஒரு பிரச்சாரத்துக்கு இணையதளத்தில் உங்களுக்கு வேறொரு ஜெப நேரம் இருந்தது. அதில் ஒவ்வொருவருக்கும் ஒரே நேரம், அதனால் நீங்கள் அதிகம் முன்னேறியிருந்த நேரத்தை வைத்துக்கொண்டோம்.';

  @override
  String combinedTimeLine(String campaign, String time) {
    return '$campaign: இப்போது நீங்கள் $time மணிக்கு ஜெபிக்கிறீர்கள்';
  }

  @override
  String get combinedTimesChange => 'நேரத்தை மாற்று';

  @override
  String get openWebsite => 'இணையதளத்தைத் திற';

  @override
  String get language => 'மொழி';

  @override
  String get retry => 'மீண்டும் முயற்சிக்கவும்';

  @override
  String get couldNotLoadCampaignsMessage => 'செயல்பாடுகளை ஏற்ற முடியவில்லை.';

  @override
  String get selectCampaign => 'ஒரு செயல்பாட்டைத் தெரிவு செய்யுங்கள்';

  @override
  String get deselect => 'தெரிவை நீக்கு';

  @override
  String get campaign => 'செயல்பாடு';

  @override
  String get couldNotLoadCampaignDetailsMessage =>
      'செயல்பாட்டின் விவரங்களை ஏற்ற முடியவில்லை.';

  @override
  String get share => 'பகிர்';

  @override
  String get search => 'தேடு';

  @override
  String get appearance => 'தோற்றம்';

  @override
  String get themeSystem => 'சிஸ்டம்';

  @override
  String get themeLight => 'வெளிர்';

  @override
  String get themeDark => 'இருண்ட';

  @override
  String get campaignsTab => 'செயல்பாடுகள்';

  @override
  String get pauseAndPray => 'நின்று ஜெபியுங்கள்';

  @override
  String get select => 'தெரிவு செய்';

  @override
  String get selected => 'தெரிவு செய்யப்பட்டது';

  @override
  String get yes => 'ஆம்';

  @override
  String get no => 'இல்லை';

  @override
  String get partial => 'பகுதியளவு';

  @override
  String get status => 'நிலை';

  @override
  String get amen => 'ஆமென்';

  @override
  String get timerStart => 'ஜெப டைமரைத் தொடங்கு';

  @override
  String get timerPause => 'ஜெப டைமரை இடைநிறுத்து';

  @override
  String get timerRestart => 'ஜெப டைமரை மீண்டும் தொடங்கு';

  @override
  String get timerLength => 'எவ்வளவு நேரம் ஜெபிப்பது என்று தெரிவு செய்க';

  @override
  String get timerDone => 'முடிந்தது';

  @override
  String timerMin(int n) {
    return '$n நிமி';
  }

  @override
  String get timerSound => 'நேரம் முடிந்ததும் ஒலி';

  @override
  String get timerNotificationBody => 'உங்கள் ஜெப நேரம் முடிந்தது.';

  @override
  String get groupQuestion => 'குழுவாக ஜெபிக்கிறீர்களா?';

  @override
  String get groupTellUs => 'எத்தனை பேர் என்று சொல்லுங்கள்';

  @override
  String get groupCount =>
      '(உங்களையும் சேர்த்து) எத்தனை பேர் சேர்ந்து ஜெபித்தீர்கள்?';

  @override
  String get groupSubmit => 'அனுப்பு';

  @override
  String get groupThanks =>
      'நன்றி! உங்கள் குழுவின் ஜெபங்கள் கணக்கில் சேர்க்கப்பட்டன.';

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

    return '$minString முதல் $maxString வரை ஒரு எண்ணை உள்ளிடவும்.';
  }

  @override
  String get noCampaignSelected =>
      'ஜெபிக்கத் தொடங்க ஒரு செயல்பாட்டைத் தெரிவு செய்யுங்கள்.';

  @override
  String get couldNotLoadPrayerContent => 'ஜெப உள்ளடக்கத்தை ஏற்ற முடியவில்லை.';

  @override
  String get noPrayerContentAvailable => 'இந்த நாளுக்கு ஜெபம் இல்லை.';

  @override
  String get prayerThankYouTitle => 'ஜெபித்ததற்கு நன்றி';

  @override
  String get prayedToday => 'இன்று ஜெபித்தீர்கள்';

  @override
  String get pictureCreditLabel => 'புகைப்பட நன்றி';

  @override
  String get clearSearchLabel => 'தேடலை அழி';

  @override
  String get forwardLabel => 'முன்னே';

  @override
  String get prayerRecordedAnnouncement => 'ஜெபம் பதிவு செய்யப்பட்டது';

  @override
  String prayingWithYou(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'இப்போது $count பேர் ஜெபிக்கிறார்கள்',
    );
    return '$_temp0';
  }

  @override
  String get newPrayerTime => 'புதிய ஜெப நேரம்';

  @override
  String get editPrayerTime => 'ஜெப நேரத்தைத் திருத்து';

  @override
  String signUpToPray(String name) {
    return '$name-க்காக நீங்கள் எப்போது ஜெபிப்பீர்கள்?';
  }

  @override
  String prayerTimeNumber(int n) {
    return 'ஜெப நேரம் $n';
  }

  @override
  String get addAnotherTime => 'இன்னொரு நேரத்தைச் சேர்க்கவும்';

  @override
  String get removeThisTime => 'இந்த நேரத்தை நீக்கு';

  @override
  String get timezone => 'நேர மண்டலம்';

  @override
  String get save => 'சேமி';

  @override
  String get time => 'நேரம்';

  @override
  String get daysOfWeek => 'வாரத்தின் நாட்கள்';

  @override
  String get everyDay => 'தினமும்';

  @override
  String get noDaysSelected => 'எந்த நாளும் தெரிவு செய்யப்படவில்லை';

  @override
  String get changeNotSaved =>
      'ஒரு மாற்றத்தை Prayer.Tools-இல் சேமிக்க முடியவில்லை, எனவே அது திரும்பப் பெறப்பட்டது.';

  @override
  String get prayerTimeNotSavedEnded =>
      'இந்தச் செயல்பாடு முடிந்துவிட்டதால், ஜெப நேரம் சேமிக்கப்படவில்லை.';

  @override
  String get prayerTimeNotSavedLimit =>
      'ஒரு செயல்பாட்டில் அதிகபட்சம் 24 ஜெப நேரங்கள் இருக்கலாம், எனவே இந்த நேரம் சேமிக்கப்படவில்லை.';

  @override
  String get prayerTimeLimitReached =>
      'இந்தச் செயல்பாட்டில் 24 ஜெப நேரங்கள் உள்ளன, இதுவே அதிகபட்சம்.';

  @override
  String get prayerTimeSaved => 'ஜெப நேரம் சேமிக்கப்பட்டது.';

  @override
  String monthlyOnDay(int day) {
    String _temp0 = intl.Intl.pluralLogic(
      day,
      locale: localeName,
      other: 'ஒவ்வொரு மாதமும் $day-ஆம் தேதி',
      one: 'ஒவ்வொரு மாதமும் 1-ஆம் தேதி',
    );
    return '$_temp0';
  }

  @override
  String monthlyOnWeekday(String weekday) {
    return 'ஒவ்வொரு மாதத்தின் முதல் $weekday';
  }

  @override
  String get onChosenDates => 'தெரிவு செய்த தேதிகளில்';

  @override
  String get dayOfMonth => 'மாதத்தின் தேதி';

  @override
  String get prayerLength => 'எவ்வளவு நேரம்';

  @override
  String minutesLabel(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes நிமிடங்கள்',
      one: '1 நிமிடம்',
    );
    return '$_temp0';
  }

  @override
  String get reminderNotificationTitle => 'ஜெபிக்கும் நேரம்';

  @override
  String get reminderNotificationBody =>
      'இன்றைய ஜெபத்தைத் தொடங்க Prayer.Tools-ஐத் திறவுங்கள்.';

  @override
  String get notifications => 'அறிவிப்புகள்';

  @override
  String get notificationsDisabledStatus =>
      'அறிவிப்புகள் அணைக்கப்பட்டுள்ளன, எனவே உங்கள் ஜெப நினைவூட்டல்கள் தோன்றாது.';

  @override
  String get notificationsHowToEnable =>
      'அமைப்புகளைத் திறக்க கீழே தட்டி, Prayer.Tools-க்கு அறிவிப்புகளை அனுமதியுங்கள்.';

  @override
  String get exactAlarmsDisabledStatus =>
      'Prayer.Tools-க்கு துல்லிய அலாரங்கள் அனுமதிக்கப்படவில்லை, எனவே உங்கள் ஜெப நினைவூட்டல்கள் சில நிமிடங்கள் தாமதமாக வரலாம்.';

  @override
  String get allowExactAlarms => 'துல்லிய அலாரங்களை அனுமதி';

  @override
  String get exactAlarmsPromptBody =>
      'உங்கள் ஜெப நினைவூட்டல்கள் சரியான நேரத்தில் வர, Prayer.Tools துல்லிய அலாரங்களைப் பயன்படுத்த அனுமதியுங்கள்.';

  @override
  String get allow => 'அனுமதி';

  @override
  String get notNow => 'இப்போது வேண்டாம்';

  @override
  String get enableNotifications => 'அறிவிப்புகளை இயக்கு';

  @override
  String get openSettings => 'அமைப்புகளைத் திற';

  @override
  String get wizardWelcomeTitle => 'Prayer.Tools-க்கு வரவேற்கிறோம்';

  @override
  String get wizardWelcomeBody =>
      'இடங்களுக்காகவும் மக்கள் கூட்டங்களுக்காகவும் நடக்கும் ஜெப செயல்பாடுகளில் இணைய Prayer.Tools உதவுகிறது. ஒரு செயல்பாட்டையும் ஜெபிக்க ஒரு நேரத்தையும் தெரிவு செய்ய நாங்கள் உதவுவோம்.';

  @override
  String get wizardGetStarted => 'தொடங்குங்கள்';

  @override
  String get wizardChooseCampaignTitle =>
      'ஒரு செயல்பாட்டைத் தெரிவு செய்யுங்கள்';

  @override
  String wizardConfirmCampaignTitle(String name) {
    return '$name-க்காக ஜெபிக்கவா?';
  }

  @override
  String get wizardConfirmCampaignBody =>
      'இந்தச் செயல்பாட்டின் ஜெபங்களை உங்களுக்குக் காட்டுவோம். அடுத்து, எப்போது ஜெபிப்பீர்கள் என்று தெரிவு செய்யுங்கள். இதைப் பின்னர் மாற்றலாம்.';

  @override
  String get wizardPrayerTimeTitle =>
      'ஜெபிக்க ஒரு நேரத்தைத் தெரிவு செய்யுங்கள்';

  @override
  String wizardPrayerTimeBody(String name) {
    return '$name-க்காக நீங்கள் எப்போது ஜெபிப்பீர்கள்? இந்த போனில் உங்களுக்கு நினைவூட்டலாம்.';
  }

  @override
  String get back => 'பின்செல்';

  @override
  String get continueLabel => 'தொடரவும்';

  @override
  String get skip => 'தவிர்';

  @override
  String get enableNotificationsPromptBody =>
      'இந்தச் செய்திகளை உங்கள் போனிலும் பெற அறிவிப்புகளை இயக்குங்கள்.';

  @override
  String get enableNotificationsButton => 'அறிவிப்புகளை இயக்கு';

  @override
  String get signUp => 'சைன் அப்';

  @override
  String shareMessage(String name) {
    return '$name-க்காக என்னோடு ஜெபியுங்கள் — Prayer.Tools ஆப்பைப் பெறுங்கள்:';
  }

  @override
  String get shareLink => 'லிங்க்-ஐப் பகிர்';

  @override
  String scanToPray(String name) {
    return 'ஆப்பைப் பெற்று $name-க்காக ஜெபிக்க ஸ்கேன் செய்யுங்கள்';
  }

  @override
  String appVersion(String version) {
    return 'பதிப்பு $version';
  }

  @override
  String get previousDay => 'முந்தைய நாள்';

  @override
  String get nextDay => 'அடுத்த நாள்';

  @override
  String get pressBackAgainToExit =>
      'வெளியேற மீண்டும் பின் பொத்தானை அழுத்துங்கள்';

  @override
  String get cancel => 'ரத்து செய்';

  @override
  String get chooseCampaign => 'ஒரு செயல்பாட்டைத் தெரிவு செய்யுங்கள்';

  @override
  String get addAnotherCampaign => 'இன்னொரு செயல்பாட்டைச் சேர்க்கவும்';

  @override
  String get moreActions => 'மேலும் தேர்வுகள்';

  @override
  String campaignEndedTitle(String name) {
    return '$name முடிந்துவிட்டது';
  }

  @override
  String get campaignEndedThanks =>
      'ஜெபித்ததற்கு நன்றி. இந்தச் செயல்பாட்டிற்காக நீங்கள் ஏறெடுத்த ஒவ்வொரு ஜெபமும் கேட்கப்பட்டது.';

  @override
  String prayersCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ஜெபங்கள்',
      one: '1 ஜெபம்',
    );
    return '$_temp0';
  }

  @override
  String get seeHowItWent => 'எப்படி நடந்தது என்று பாருங்கள்';

  @override
  String get clearFromHome => 'முகப்பிலிருந்து அகற்று';

  @override
  String get pastCampaigns => 'முந்தைய செயல்பாடுகள்';

  @override
  String get noPastCampaigns =>
      'நீங்கள் ஜெபித்த செயல்பாடுகள் முடிந்த பின்போ நீங்கள் விலகிய பின்போ இங்கே பட்டியலிடப்படும்.';

  @override
  String get showAsGrid => 'கட்டங்களாகக் காட்டு';

  @override
  String get showAsCarousel => 'ஸ்லைடுகளாகக் காட்டு';

  @override
  String removeCampaignTitle(String name) {
    return '$name-க்காக ஜெபிப்பதை நிறுத்தவா?';
  }

  @override
  String get removeCampaignBody =>
      'இது உங்கள் முகப்புத் திரையிலிருந்து அகற்றப்படும். எப்போது வேண்டுமானாலும் மீண்டும் சேர்க்கலாம்.';

  @override
  String lastPrayerTimeIntro(String name) {
    return 'இது $name-க்கான உங்கள் கடைசி ஜெப நேரம்.';
  }

  @override
  String removeCampaignPrayerTimes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'அதன் $count ஜெப நேரங்கள் நீக்கப்படும்.',
      one: 'அதன் ஜெப நேரம் நீக்கப்படும்.',
    );
    return '$_temp0';
  }

  @override
  String get stopPraying => 'ஜெபிப்பதை நிறுத்து';

  @override
  String get noPrayerTimesYet => 'இன்னும் ஜெப நேரங்கள் இல்லை';

  @override
  String get reminderCampaign => 'செயல்பாடு';

  @override
  String get sortEarliestFirst => 'முந்தையது முதலில்';

  @override
  String get sortByCampaign => 'செயல்பாட்டின்படி';

  @override
  String get noCampaignsForPrayerTime =>
      'ஜெப நேரத்திற்கு சைன் அப் செய்ய ஒரு செயல்பாட்டைத் தெரிவு செய்யுங்கள்.';

  @override
  String reminderNotificationBodyForGroup(String name) {
    return '$name-க்காக ஜெபிக்க Prayer.Tools-ஐத் திறவுங்கள்.';
  }

  @override
  String prayForNextGroup(String name) {
    return '$name-க்காக ஜெபியுங்கள்';
  }

  @override
  String get map => 'வரைபடம்';

  @override
  String get filters => 'வடிகட்டிகள்';

  @override
  String get allLanguages => 'எல்லா மொழிகளும்';

  @override
  String get allStatuses => 'எல்லா நிலைகளும்';

  @override
  String nSelected(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count தெரிவு செய்யப்பட்டன',
      one: '1 தெரிவு செய்யப்பட்டது',
      zero: 'எதுவும் தெரிவு செய்யப்படவில்லை',
    );
    return '$_temp0';
  }

  @override
  String get clear => 'அழி';

  @override
  String get done => 'முடிந்தது';

  @override
  String get clearFilters => 'வடிகட்டிகளை அழி';

  @override
  String get chooseDay => 'ஒரு நாளைத் தெரிவு செய்யுங்கள்';

  @override
  String dayNumber(int day) {
    return 'நாள் $day';
  }

  @override
  String dayOfTotal(int day, int total) {
    return 'நாள் $day / $total';
  }

  @override
  String dayLocked(int day) {
    return 'நாள் $day, இன்னும் திறக்கப்படவில்லை';
  }

  @override
  String dayPrayed(int day) {
    return 'நாள் $day, ஜெபிக்கப்பட்டது';
  }

  @override
  String get startsTomorrow => 'நாளை தொடங்கும்';

  @override
  String startsInDays(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days நாட்களில் தொடங்கும்',
    );
    return '$_temp0';
  }

  @override
  String get campaignNotStartedTitle => 'இந்தச் செயல்பாடு இன்னும் தொடங்கவில்லை';

  @override
  String campaignNotStartedTomorrow(String date) {
    return 'இது $date அன்று, நாளை தொடங்குகிறது. அதன் முதல் ஜெபம் அந்த நாளில் இங்கே இருக்கும்.';
  }

  @override
  String campaignNotStartedBody(String date, num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days நாட்களில்',
    );
    return 'இது $date அன்று, $_temp0 தொடங்குகிறது. அதன் முதல் ஜெபம் அந்த நாளில் இங்கே இருக்கும்.';
  }

  @override
  String get campaignNotStartedBodyUndated =>
      'இது தொடங்கும் நாளில் அதன் முதல் ஜெபம் இங்கே இருக்கும்.';

  @override
  String get seeCampaignDetails => 'செயல்பாட்டைப் பாருங்கள்';

  @override
  String campaignEndedNote(String date) {
    return 'இந்தச் செயல்பாடு $date அன்று முடிந்தது. அதன் ஜெபங்களை நீங்கள் இன்னும் வாசிக்கலாம்.';
  }

  @override
  String get campaignEndedNoteUndated =>
      'இந்தச் செயல்பாடு முடிந்துவிட்டது. அதன் ஜெபங்களை நீங்கள் இன்னும் வாசிக்கலாம்.';

  @override
  String get campaignFinishedNote =>
      'இந்தச் செயல்பாட்டின் ஒவ்வொரு நாளும் ஜெபித்துவிட்டீர்கள். அவற்றை இங்கே மீண்டும் வாசிக்கலாம்.';

  @override
  String get details => 'விவரங்கள்';

  @override
  String get landingTab => 'செயல்பாடு';

  @override
  String get aboutTab => 'பற்றி';

  @override
  String get campaignType => 'வகை';

  @override
  String get allTypes => 'எல்லா வகைகளும்';

  @override
  String get templateRamadan => 'ரமலான்';

  @override
  String get templateCrisis => 'நெருக்கடி';

  @override
  String get templateOngoing => 'தொடர்ச்சியானது';

  @override
  String get templateOther => 'மற்றவை';

  @override
  String get stateUpcoming => 'வரவிருக்கிறது';

  @override
  String get stateActive => 'இப்போது நடைபெறுகிறது';

  @override
  String get stateEnded => 'முடிந்தது';

  @override
  String get campaignFinished => 'நிறைவடைந்தது';

  @override
  String get campaignUnavailable => 'இனி கிடைக்காது';

  @override
  String get removeCampaign => 'நீக்கு';

  @override
  String get prayerLanguage => 'மொழி';

  @override
  String get prayerLanguageHint =>
      'ஆப்பும் அதன் ஜெபங்களும் காட்டப்படும் மொழி. தனக்கென ஒரு மொழியை நீங்கள் அமைத்த செயல்பாடு அதையே வைத்திருக்கும்.';

  @override
  String get sameAsApp => 'ஆப்பில் உள்ளது போலவே';

  @override
  String get sortBy => 'வரிசைப்படுத்து';

  @override
  String get sortStartingSoonest => 'விரைவில் தொடங்குபவை';

  @override
  String get sortFurthestFromGoal => 'இலக்கிலிருந்து தொலைவில் உள்ளவை';

  @override
  String get sortAlphabetical => 'அகர வரிசை';

  @override
  String startsOn(String date) {
    return '$date அன்று தொடங்குகிறது';
  }

  @override
  String endedOn(String date) {
    return '$date அன்று முடிந்தது';
  }

  @override
  String liveUntil(String date) {
    return 'இப்போது நடைபெறுகிறது · $date வரை';
  }

  @override
  String get liveNow => 'இப்போது நடைபெறுகிறது';

  @override
  String get startAnyDay => 'எந்த நாளிலும் தொடங்கலாம்';

  @override
  String progressPeople(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n பேர் ஜெபிக்க அர்ப்பணித்துள்ளனர்',
      one: '$n நபர் ஜெபிக்க அர்ப்பணித்துள்ளார்',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleUpcoming(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n பேர் சைன் அப் செய்துள்ளனர்',
      one: '$n நபர் சைன் அப் செய்துள்ளார்',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleEnded(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n பேர் ஜெபித்தனர்',
      one: '$n நபர் ஜெபித்தார்',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleTarget(String n, String target) {
    return '$target பேரில் $n பேர் ஜெபிக்க அர்ப்பணித்துள்ளனர்';
  }

  @override
  String progressPeopleTargetUpcoming(String n, String target) {
    return '$target பேரில் $n பேர் சைன் அப் செய்துள்ளனர்';
  }

  @override
  String progressPeopleTargetEnded(String n, String target) {
    return '$target பேரில் $n பேர் ஜெபித்தனர்';
  }

  @override
  String progressPrayerTime(String minutes, String target) {
    return 'தினமும் $target இலக்கில் $minutes ஜெபம்';
  }

  @override
  String progressCoverage(String percent) {
    return '$percent% நேரம் ஜெபத்தால் நிரப்பப்பட்டுள்ளது';
  }

  @override
  String weekNumber(String n) {
    return 'வாரம் $n';
  }

  @override
  String weekOfTotal(String n, String total) {
    return 'வாரம் $n / $total';
  }

  @override
  String monthNumber(String n) {
    return 'மாதம் $n';
  }

  @override
  String monthOfTotal(String n, String total) {
    return 'மாதம் $n / $total';
  }

  @override
  String daysLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n நாட்கள் மீதமுள்ளன',
      one: '$n நாள் மீதமுள்ளது',
    );
    return '$_temp0';
  }

  @override
  String weeksLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n வாரங்கள் மீதமுள்ளன',
      one: '$n வாரம் மீதமுள்ளது',
    );
    return '$_temp0';
  }

  @override
  String monthsLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n மாதங்கள் மீதமுள்ளன',
      one: '$n மாதம் மீதமுள்ளது',
    );
    return '$_temp0';
  }

  @override
  String get lastDay => 'கடைசி நாள்';

  @override
  String get lastWeek => 'கடைசி வாரம்';

  @override
  String get lastMonth => 'கடைசி மாதம்';

  @override
  String sinceDate(String date) {
    return '$date முதல்';
  }

  @override
  String peoplePrayingNow(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'இப்போது $n பேர் ஜெபிக்கிறார்கள்',
      one: 'இப்போது $n நபர் ஜெபிக்கிறார்',
    );
    return '$_temp0';
  }

  @override
  String get landingGoalTitle => 'எங்கள் முன்னேற்றம்';

  @override
  String get landingWhyTitle => 'நாம் ஏன் ஜெபிக்கிறோம்';

  @override
  String get landingAboutTitle => 'இந்தச் செயல்பாடு பற்றி';

  @override
  String get landingAboutTitleRamadan => 'ரமலான் பற்றி';

  @override
  String get landingStoriesTitle => 'அனுபவங்கள்';

  @override
  String get landingHowTitle => 'இது எப்படி வேலை செய்கிறது';

  @override
  String get landingSignupTitle => 'ஜெபிக்க சைன் அப் செய்யுங்கள்';

  @override
  String get landingSignupIntro =>
      'ஜெபிக்க ஒரு நேரத்தைத் தெரிவு செய்து, நினைவூட்டல்களைப் பெறுங்கள்.';

  @override
  String get landingTodayTitle => 'இன்றைய ஜெபம்';

  @override
  String get continuePraying => 'தொடர்ந்து வாசித்து ஜெபியுங்கள்';

  @override
  String get landingShareTitle => 'ஜெபிக்க மற்றவர்களை அழையுங்கள்';

  @override
  String get landingShareBody =>
      'நண்பர்கள் சேர்ந்து ஜெபிக்கும்போது ஜெபம் பெருகுகிறது. உங்களோடு இணையக்கூடிய ஒருவருடன் இந்தச் செயல்பாட்டைப் பகிருங்கள்.';

  @override
  String get landingContactTitle => 'எங்களைத் தொடர்பு கொள்ளுங்கள்';

  @override
  String get landingContactBody =>
      'இந்தச் செயல்பாடு பற்றிக் கேள்விகள் உள்ளனவா, அல்லது ஜெப வழிகாட்டியில் எழுத்துப் பிழை கண்டீர்களா? எங்களுக்குச் செய்தி அனுப்புங்கள்.';

  @override
  String get landingSideNow => 'இப்போது நடைபெறுபவை';

  @override
  String get landingSideSoon => 'விரைவில் வருபவை';

  @override
  String get storyAnonymous => 'பெயர் குறிப்பிடாதவர்';

  @override
  String signedUpSince(num count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$date முதல் $count பேர் சைன் அப் செய்துள்ளனர்',
      one: '$date முதல் 1 நபர் சைன் அப் செய்துள்ளார்',
    );
    return '$_temp0';
  }

  @override
  String get aboutTogetherTitle => 'நாம் ஏன் சேர்ந்து ஜெபிக்கிறோம்';

  @override
  String get aboutPrayerToolsTitle => 'ஏன் Prayer.Tools';

  @override
  String get aboutPrayerToolsBody =>
      'ஜெபத்தின் மூலம் சீஷராக்குவதற்காகவே Prayer.Tools இருக்கிறது. நாம் யாருக்காகவும் எந்த இடங்களுக்காகவும் ஜெபிக்கிறோமோ, அவர்களை ஜெபம் மாற்றுகிறது; நாம் ஜெபிக்கும்போது அது நம்மையும் மாற்றுகிறது. ஒரு மக்கள் கூட்டத்தையோ, ஓர் இடத்தையோ, ஒரு நிகழ்வையோ இருதயத்தில் சுமக்கும் எவரும் மற்றவர்களை ஜெபிக்க ஒன்றுகூட்டவும், வேதாகமத்தின்படியும் திட்டமிட்டும் ஜெபிக்க அவர்களுக்கு உதவவும் நாங்கள் ஜெப செயல்பாடுகளை உருவாக்கினோம்.\n\nஒவ்வொரு செயல்பாட்டிற்கும் Prayer.Tools இலவசம். இது ஒரு பரலோகப் பொருளாதாரத்தில் இயங்குகிறது: நாம் இலவசமாய்ப் பெற்றதுபோல (மத்தேயு 10:8), மற்றவர்கள் இந்த உபகரணங்களை இலவசமாகப் பயன்படுத்தும்படி, மக்கள் தங்கள் நேரம், திறமைகள், பணம் ஆகியவற்றைக் கொடுக்கிறார்கள். இந்த உபகரணங்கள் நீங்கள் ஜெபிக்க உதவினால், காணிக்கை கொடுப்பதன் மூலம் நீங்களும் இதில் பங்கேற்கலாம்.';

  @override
  String get betweenThanks => 'ஜெபித்ததற்கு நன்றி';

  @override
  String get betweenEnded => 'இந்தச் செயல்பாடு முடிந்துவிட்டது.';

  @override
  String get betweenCtaDefault => 'தொடரவும்';

  @override
  String betweenKeepPraying(String campaign) {
    return '$campaign உடன் தொடர்ந்து ஜெபியுங்கள்';
  }

  @override
  String betweenStillPraying(String campaign) {
    return 'நீங்கள் இன்னும் $campaign உடன் ஜெபித்து வருகிறீர்கள்.';
  }

  @override
  String get betweenGuide => 'ஜெப வழிகாட்டியை வாசிக்கவும்';

  @override
  String get betweenResults => 'இறுதி முடிவுகள்';

  @override
  String betweenAgainTitle(String campaign) {
    return '$campaign மீண்டும் நடைபெறுகிறது';
  }

  @override
  String get betweenNotifyTitle =>
      'இந்தச் செயல்பாடு மீண்டும் நடக்கும்போது எனக்குத் தெரிவிக்கவும்';

  @override
  String get betweenNotifyButton => 'எனக்குத் தெரிவிக்கவும்';

  @override
  String get notifyAsked =>
      'இது மீண்டும் நடக்கும்போது இந்தத் தொலைபேசிக்கு அறிவிப்பு அனுப்புவோம்.';

  @override
  String get notifyAskedEmail =>
      'இது மீண்டும் நடக்கும்போது உங்களுக்கு அறிவிப்பும் மின்னஞ்சலும் அனுப்புவோம்.';

  @override
  String get notifyAddEmail => 'மின்னஞ்சலிலும் தெரிவிக்கவும்';

  @override
  String notifyEmailNote(String email, String site) {
    return '$email முகவரிக்கும் எழுதுவோம்; $site தன் செய்திகளை உங்களுக்கு அனுப்பலாம்.';
  }

  @override
  String notifyEmailIntro(String site) {
    return 'இந்த இயக்கம் மீண்டும் நடக்கும்போது உங்களுக்கு மின்னஞ்சல் அனுப்புவோம்; $site தன் செய்திகளை உங்களுக்கு அனுப்பலாம். உங்கள் மின்னஞ்சல் உங்களை உள்நுழையவும் செய்யும், எனவே உங்கள் இயக்கங்களும் ஜெபங்களும் பாதுகாக்கப்படும்.';
  }

  @override
  String get notifyOffline =>
      'உங்கள் கோரிக்கையை அனுப்ப முடியவில்லை. இணைப்பைச் சரிபார்த்து மீண்டும் முயலுங்கள்.';

  @override
  String get notifyFailed =>
      'உங்கள் கோரிக்கையை அனுப்ப முடியவில்லை. பின்னர் மீண்டும் முயலுங்கள்.';

  @override
  String get openCampaign => 'மேலும் அறிய';

  @override
  String get feedback => 'கருத்து';

  @override
  String get sendFeedback => 'கருத்தை அனுப்பு';

  @override
  String get feedbackIntro =>
      'பிரச்சினையைக் கண்டீர்களா அல்லது ஏதேனும் யோசனை உள்ளதா? Prayer.Tools குழுவிடம் சொல்லுங்கள்.';

  @override
  String get feedbackProblem => 'பிரச்சினை';

  @override
  String get feedbackIdea => 'யோசனை';

  @override
  String get feedbackProblemLabel => 'என்ன தவறு நடந்தது?';

  @override
  String get feedbackIdeaLabel => 'உங்கள் யோசனை என்ன?';

  @override
  String get feedbackYourName => 'உங்கள் பெயர்';

  @override
  String get feedbackYourEmail => 'உங்கள் ஈமெயில் (விருப்பத்தேர்வு)';

  @override
  String get feedbackEmailHint => 'நாங்கள் உங்களுக்குப் பதில் அனுப்ப';

  @override
  String get feedbackSend => 'அனுப்பு';

  @override
  String get feedbackScreenshot => 'இந்தத் திரையின் ஸ்கிரீன்ஷாட்';

  @override
  String get feedbackIncludeScreenshot => 'ஒரு ஸ்கிரீன்ஷாட்டைச் சேர்க்கவும்';

  @override
  String get feedbackScreenshotHint => 'நீங்கள் இருந்த திரையின் படம்';

  @override
  String get feedbackDetailsIncluded =>
      'இதைக் கவனிக்க எங்களுக்கு உதவ, உங்கள் ஆப் பதிப்பு, சாதன மாடல், நீங்கள் இருந்த திரை ஆகியவையும் சேர்த்து அனுப்பப்படும்.';

  @override
  String get feedbackSent => 'நன்றி! உங்கள் கருத்து அனுப்பப்பட்டது.';

  @override
  String get feedbackOffline =>
      'உங்கள் கருத்தை அனுப்ப முடியவில்லை. இணைப்பைச் சரிபார்த்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get feedbackTooMany =>
      'குறுகிய நேரத்தில் பலமுறை அனுப்பியுள்ளீர்கள். ஒரு நிமிடம் கழித்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get feedbackInvalidEmail =>
      'உங்கள் ஈமெயில் முகவரியைச் சரிபார்க்கவும்.';

  @override
  String get feedbackFailed =>
      'உங்கள் கருத்தை அனுப்ப முடியவில்லை. பின்னர் மீண்டும் முயற்சிக்கவும்.';

  @override
  String prayedMinutes(int minutes) {
    return '$minutes நிமி';
  }

  @override
  String prayedHours(int hours) {
    return '$hours மணி';
  }

  @override
  String prayedHoursMinutes(int hours, int minutes) {
    return '$hours மணி $minutes நிமி';
  }

  @override
  String get landingHowStep1 => 'ஜெபிக்க சைன் அப் செய்யுங்கள்';

  @override
  String get landingHowStep2 => 'நினைவூட்டல்களைப் பெறுங்கள்';

  @override
  String get landingHowStep3 => 'ஜெபத்தில் நேரம் செலவிடுங்கள்';

  @override
  String get landingHowStep4 => 'ஜெபிக்கும்போது தேவனைச் சந்தியுங்கள்';

  @override
  String get reportCampaign => 'இந்தச் செயல்பாட்டைப் புகாரளிக்கவும்';

  @override
  String reportIntro(String name) {
    return '$name-இல் என்ன பிரச்சினை என்று Prayer.Tools குழுவிடம் சொல்லுங்கள். அவர்கள் அதைக் கவனிப்பார்கள்.';
  }

  @override
  String get reportReason => 'ஏன் இதைப் புகாரளிக்கிறீர்கள்?';

  @override
  String get reportNotPrayer => 'இது உண்மையான ஜெபச் செயல்பாடு அல்ல';

  @override
  String get reportHarmful =>
      'புண்படுத்தும் அல்லது தீங்கு விளைவிக்கும் உள்ளடக்கம்';

  @override
  String get reportSpam => 'ஸ்பேம் அல்லது மோசடி';

  @override
  String get reportOther => 'வேறு ஏதாவது';

  @override
  String get reportNote =>
      'நாங்கள் தெரிந்துகொள்ள வேண்டியது வேறு ஏதாவது உள்ளதா? (விருப்பத்தேர்வு)';

  @override
  String get reportNoteRequired => 'என்ன பிரச்சினை?';

  @override
  String get reportSend => 'புகாரை அனுப்பு';

  @override
  String get reportSent => 'நன்றி. உங்கள் புகார் அனுப்பப்பட்டது.';

  @override
  String get reportOffline =>
      'உங்கள் புகாரை அனுப்ப முடியவில்லை. இணைப்பைச் சரிபார்த்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get reportFailed =>
      'உங்கள் புகாரை அனுப்ப முடியவில்லை. பின்னர் மீண்டும் முயற்சிக்கவும்.';

  @override
  String get giveToPrayerTools => 'Prayer.Tools-க்குக் காணிக்கை கொடுங்கள்';

  @override
  String get privacyPolicy => 'தனியுரிமைக் கொள்கை';

  @override
  String get couldNotOpenLink =>
      'பக்கத்தைத் திறக்க முடியவில்லை. இணைப்பைச் சரிபார்த்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get signOut => 'வெளியேறு';

  @override
  String signOutConfirm(String email) {
    return '$email-இலிருந்து வெளியேறவா?\n\nஉங்கள் செயல்பாடுகள், ஜெப நேரங்கள், ஜெபங்கள் உங்கள் கணக்கில் இருக்கும். இந்த போன் மீண்டும் முதலிலிருந்து தொடங்கும், நீங்கள் மீண்டும் உள்நுழையும் வரை அதன் நினைவூட்டல்கள் நின்றுவிடும்.';
  }

  @override
  String get signOutOffline =>
      'வெளியேற முடியவில்லை. அனுப்பக் காத்திருக்கும் எதுவும் இழக்கப்படாமல் இருக்க, இணைப்பைச் சரிபார்த்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get signOutFailed =>
      'வெளியேற முடியவில்லை. பின்னர் மீண்டும் முயற்சிக்கவும்.';

  @override
  String get downloadMyData => 'என் தரவைப் பதிவிறக்கு';

  @override
  String get downloadMyDataFailed =>
      'உங்கள் தரவைப் பதிவிறக்க முடியவில்லை. இணைப்பைச் சரிபார்த்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get deleteMyAccount => 'என் கணக்கை நீக்கு';

  @override
  String get deleteAccountConfirmTitle => 'உங்கள் கணக்கை நீக்கவா?';

  @override
  String get deleteAccountConfirmBody =>
      'இது ஒவ்வொரு பிரச்சாரத்திலிருந்தும் உங்கள் பெயர், மின்னஞ்சல் மற்றும் நினைவூட்டல்களை நீக்கும். நீங்கள் செய்த ஜெபங்கள் ஒவ்வொரு பிரச்சாரத்தின் மொத்த எண்ணிக்கையிலும் தொடர்ந்து கணக்கிடப்படும், ஆனால் உங்களுடன் இணைக்கப்பட்டிருக்காது. இதைத் திரும்பப் பெற முடியாது.';

  @override
  String deleteAccountKeepsChampion(String sites) {
    return 'நீங்கள் $sites இன் பிரச்சாரத் தலைவர் என்பதால் உங்கள் கணக்கு இருக்கும்.';
  }

  @override
  String get deleteAccountKeepsAdmin =>
      'Prayer.Tools நிர்வாக செயலியில் உள்நுழையவும் இதைப் பயன்படுத்துவதால் உங்கள் கணக்கு இருக்கும்.';

  @override
  String get deleteAccountFailed =>
      'உங்கள் கணக்கை நீக்க முடியவில்லை. இணைப்பைச் சரிபார்த்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get accountDeleted => 'உங்கள் தரவு நீக்கப்பட்டுவிட்டது.';

  @override
  String get accountDeletedKeptOperator =>
      'உங்கள் தரவு நீக்கப்பட்டுவிட்டது. நீங்கள் Prayer.Tools இயக்குநர் என்பதால் உங்கள் கணக்கு தொடர்ந்து இருக்கும்.';

  @override
  String get accountDeletedKeptTeam =>
      'உங்கள் தரவு நீக்கப்பட்டுவிட்டது. நீங்கள் ஒரு செயல்பாட்டின் குழுவில் இருப்பதால் உங்கள் கணக்கு தொடர்ந்து இருக்கும். நிர்வாக ஆப்பில் உள்ள உங்கள் கணக்குப் பக்கத்திலிருந்து அதை நீக்கலாம்.';

  @override
  String get accountDeletedKeptAdminSignIn =>
      'உங்கள் தரவு நீக்கப்பட்டுவிட்டது. கடவுச்சொல் அல்லது Apple மூலம் நிர்வாக ஆப்பில் உள்நுழைய உங்கள் கணக்கைப் பயன்படுத்துவதால், அது தொடர்ந்து இருக்கும். நிர்வாக ஆப்பில் உள்ள உங்கள் கணக்குப் பக்கத்திலிருந்து அதை நீக்கலாம்.';

  @override
  String get accountDeletedKeptRecords =>
      'உங்கள் தரவு நீக்கப்பட்டுவிட்டது. ஒரு செயல்பாட்டின் குழுவில் நீங்கள் உருவாக்கிய பதிவுகள் இன்னும் உங்கள் கணக்கைக் குறிப்பிடுவதால், அது தொடர்ந்து இருக்கும்.';

  @override
  String timeThereAndHere(String time, String place, String localTime) {
    return '$place-இல் $time · இங்கே $localTime';
  }

  @override
  String get prayerTimesEnded => 'உங்கள் ஜெப நேரங்கள் முடிந்துவிட்டன';

  @override
  String get signUpForMore => 'மேலும் ஜெப நேரங்களுக்கு சைன் அப் செய்யுங்கள்';

  @override
  String get leaveThisCampaign => 'இந்தச் செயல்பாட்டிலிருந்து விலகு';

  @override
  String renewTitle(String name) {
    return '$name-க்காகத் தொடர்ந்து ஜெபிக்கிறீர்களா?';
  }

  @override
  String get renewBody =>
      'உங்கள் ஜெப நேரங்கள் முடிந்துவிட்டன. தொடர்ந்து ஜெபிக்க மேலும் நேரங்களுக்கு சைன் அப் செய்யுங்கள், அல்லது செயல்பாட்டிலிருந்து விலகுங்கள். நீங்கள் ஜெபித்தவை உங்கள் முந்தைய செயல்பாடுகளில் இருக்கும்.';

  @override
  String get renewNotificationBody =>
      'உங்கள் ஜெப நேரங்கள் முடிந்துவிட்டன. மேலும் நேரங்களுக்கு சைன் அப் செய்யுங்கள், அல்லது செயல்பாட்டிலிருந்து விலகுங்கள்.';

  @override
  String leftCampaign(String name) {
    return 'நீங்கள் $name-இலிருந்து விலகினீர்கள்.';
  }

  @override
  String get switchCampaign => 'ஜெபிக்க ஒரு செயல்பாட்டைத் தெரிவு செய்யுங்கள்';

  @override
  String sharePromptBody(String name) {
    return '$name-க்காக ஜெபித்ததற்கு நன்றி. உங்களோடு வேறு யார் ஜெபிக்கலாம்? அவர்களையும் இணைய அழையுங்கள்.';
  }

  @override
  String get statsTitle => 'இதுவரையிலான ஜெபம்';

  @override
  String get statsPeople => 'ஜெபிக்க அர்ப்பணித்தவர்கள்';

  @override
  String get statsSignedUpTotal => 'தொடக்கம் முதல் சைன் அப் செய்தவர்கள்';

  @override
  String get statsCommitments => 'ஜெப நேரங்கள்';

  @override
  String get statsPrayers => 'ஜெபங்கள்';

  @override
  String get statsMinutes => 'ஜெபித்த நேரம்';

  @override
  String get statsTimeCommitted => 'அர்ப்பணித்த நேரம்';

  @override
  String get statsGroupPrayers => 'குழுக்களாக ஜெபித்தவை';

  @override
  String get statsPrayingNow => 'இப்போது ஜெபிப்பவர்கள்';

  @override
  String get storyTitle => 'அனுபவம் அல்லது கருத்தைப் பகிருங்கள்';

  @override
  String storyIntro(String site) {
    return 'தேவன் உங்கள் ஜெபத்திற்குப் பதில் அளித்திருக்கிறாரா, அல்லது நீங்கள் பகிர விரும்பும் ஏதாவது நடக்கிறதா? $site குழுவிடம் சொல்லுங்கள்.';
  }

  @override
  String get storyLabel => 'உங்கள் அனுபவம்';

  @override
  String get storyPermissions => 'உங்கள் அனுபவத்தை எப்படிப் பயன்படுத்தலாம்?';

  @override
  String get storyMayPublish => 'இந்தச் செயல்பாடு இந்த அனுபவத்தை வெளியிடலாம்';

  @override
  String get storyMayPlatform =>
      'Prayer.Tools இந்த அனுபவத்தைத் தன் தகவல்தொடர்புகளில் பயன்படுத்தலாம்';

  @override
  String get storyNameChoice => 'இது பகிரப்பட்டால்';

  @override
  String get storyKeepAnonymous => 'என் பெயரை வெளியிட வேண்டாம்';

  @override
  String get storyUseName => 'என் பெயரைப் பயன்படுத்தவும்';

  @override
  String get storySend => 'அனுபவத்தை அனுப்பு';

  @override
  String get storyDone => 'உங்கள் அனுபவத்தைப் பகிர்ந்ததற்கு நன்றி!';

  @override
  String contactIntro(String site) {
    return '$site குழுவுக்கு எழுதுங்கள். அவர்கள் ஈமெயில் மூலம் பதிலளிப்பார்கள்.';
  }

  @override
  String get contactMessage => 'செய்தி';

  @override
  String get contactSend => 'செய்தியை அனுப்பு';

  @override
  String get contactDone =>
      'நன்றி! உங்கள் செய்தி அனுப்பப்பட்டது. குழுவினர் ஈமெயில் மூலம் பதிலளிப்பார்கள்.';

  @override
  String get signupContactInfo => 'தொடர்பு விவரங்கள்';

  @override
  String get signupFirstName => 'முதல் பெயர்';

  @override
  String get signupWithApple => 'Apple மூலம் சைன் அப் செய்யவும்';

  @override
  String get signupWithGoogle => 'Google மூலம் சைன் அப் செய்யவும்';

  @override
  String get signupConsentTitle => 'தொடர்பில் இருங்கள் (விருப்பத்தேர்வு)';

  @override
  String consentSiteUpdates(String site) {
    return '$site இலிருந்து புதிய தகவல்களை எனக்கு அனுப்பவும்';
  }

  @override
  String get consentPlatformNews =>
      'ப்ரேயர்.டூல்ஸ்-ன் செய்திகளையும் GospelAmbition.org -ன் அவ்வப்போதைய தகவல்களையும் பெற்றுக்கொள்ளுங்கள்';

  @override
  String get requiredQuestions => 'தேவையான கேள்விகளுக்குப் பதிலளிக்கவும்.';

  @override
  String get questionRequired => 'தேவை';

  @override
  String get chooseOption => 'தெரிவு செய்க…';

  @override
  String get optionalHint => 'விருப்பத்தேர்வு';

  @override
  String get commitmentTitle => 'ஜெப அர்ப்பணிப்பு';

  @override
  String get whenWillYouPray => 'நீங்கள் எப்போது ஜெபிப்பீர்கள்?';

  @override
  String get howLongWillYouPray => 'எவ்வளவு நேரம் ஜெபிப்பீர்கள்?';

  @override
  String get howOften => 'எத்தனை முறை?';

  @override
  String get dailyOption => 'தினமும்';

  @override
  String get datesOption => 'தேதிகளையும் நேரங்களையும் தெரிவு செய்யவும்';

  @override
  String stepOf(String step, String total) {
    return 'படி $step / $total';
  }

  @override
  String get pickSlots =>
      'ஜெப காலண்டரில் குறிப்பிட்ட தேதிகளைத் தெரிவு செய்யவும்';

  @override
  String get pickTime => 'நேரம்';

  @override
  String get pickDate => 'தேதி';

  @override
  String get timeOfDay => 'நாளின் நேரம்';

  @override
  String get overnight => 'இரவு';

  @override
  String get morning => 'காலை';

  @override
  String get afternoon => 'மதியம்';

  @override
  String get evening => 'மாலை';

  @override
  String get slotOpen => 'ஆள் தேவை';

  @override
  String get slotCovered => 'நிரம்பியுள்ளது';

  @override
  String get slotSelected => 'உங்கள் தெரிவு';

  @override
  String get slotCountKey => 'பதிவு செய்தவர்கள்';

  @override
  String get noUpcomingTimes => 'வரவிருக்கும் ஜெப நேரங்கள் எதுவும் இல்லை.';

  @override
  String get pickedTimes => 'காலண்டரில் நீங்கள் தெரிவு செய்த நேரங்கள்';

  @override
  String get prayerSchedule => 'உங்கள் ஜெப அட்டவணை';

  @override
  String timesShownIn(String tz) {
    return 'நேரங்கள் $tz நேர மண்டலத்தில் காட்டப்பட்டுள்ளன';
  }

  @override
  String peopleInSlot(String n) {
    return '$n பேர் ஜெபிக்கிறார்கள்';
  }

  @override
  String get todayLabel => 'இன்று';

  @override
  String get statsTab => 'புள்ளிவிவரங்கள்';

  @override
  String get seeTheStats => 'புள்ளிவிவரங்களைப் பார்க்க';

  @override
  String get shareYourStory => 'உங்கள் கதையைப் பகிருங்கள்';

  @override
  String reportSignedInEmail(String email) {
    return 'நாங்கள் பதிலளிக்க வேண்டியிருந்தால், $email க்கு எழுதுவோம்.';
  }

  @override
  String get reportConfidential =>
      'உங்கள் புகாரையும் மின்னஞ்சல் முகவரியையும் Prayer.Tools குழு மட்டுமே பார்க்கும்; இயக்கத்தின் அமைப்பாளர்கள் பார்க்க மாட்டார்கள். புகார்களை வேறு எதற்காவது பயன்படுத்தினால், முதலில் உங்கள் விவரங்களை நீக்குவோம்.';

  @override
  String get signUpWithEmail => 'மின்னஞ்சல் மூலம் பதிவு செய்க';

  @override
  String get signupStepBody =>
      'உங்கள் இயக்கங்களை எல்லா போன்களிலும் வைத்திருக்கவும் குழுவிடமிருந்து செய்திகளைப் பெறவும் பதிவு செய்யுங்கள். இதைத் தவிர்க்கவும் செய்யலாம்.';

  @override
  String get campaignUnsubscribed => 'சந்தா நீக்கப்பட்டது';

  @override
  String get rejoinCampaign => 'மீண்டும் தொடங்கு';

  @override
  String get prayerTimePaused => 'இடைநிறுத்தப்பட்டது';

  @override
  String get pausePrayerTime => 'இந்த ஜெப நேரத்தை இடைநிறுத்து';

  @override
  String get resumePrayerTime => 'இந்த ஜெப நேரத்தைத் தொடர்';

  @override
  String get stopPrayerTime => 'இந்த ஜெப நேரத்தை நிறுத்து';

  @override
  String get prayerTimePausedNote =>
      'இடைநிறுத்தப்பட்டது: நீங்கள் தொடரும் வரை இந்தத் தொலைபேசியிலோ மின்னஞ்சலிலோ நினைவூட்டல்கள் வராது.';

  @override
  String get phoneRemindersOn =>
      'இந்தத் தொலைபேசியில் நினைவூட்டல்கள்: இயக்கத்தில்';

  @override
  String get phoneRemindersOff =>
      'இந்தத் தொலைபேசியில் நினைவூட்டல்கள்: அணைக்கப்பட்டது';

  @override
  String get emailRemindersOn => 'மின்னஞ்சல் நினைவூட்டல்கள்: இயக்கத்தில்';

  @override
  String get emailRemindersOff => 'மின்னஞ்சல் நினைவூட்டல்கள்: அணைக்கப்பட்டது';

  @override
  String get changeNotifications => 'அறிவிப்புகளை மாற்று';

  @override
  String get appNotificationsOff =>
      'இந்த ஆப்பில் அறிவிப்புகள் அணைக்கப்பட்டுள்ளன, எனவே உங்கள் ஜெப நினைவூட்டல்கள் தோன்றாது.';

  @override
  String get turnOn => 'இயக்கு';

  @override
  String get notificationsOnThisPhone => 'இந்தத் தொலைபேசியில் அறிவிப்புகள்';

  @override
  String get prayerRemindersOnThisPhone => 'ஜெப நினைவூட்டல்களும் செய்திகளும்';

  @override
  String get prayerRemindersOnThisPhoneHelp =>
      'உங்கள் ஜெப நேரங்களில் நினைவூட்டல்கள், நீங்கள் பின்தொடரும் பிரச்சாரங்களிலிருந்து செய்திகள். ஒரு ஜெப நேரத்தின் நினைவூட்டல்களை நிறுத்த, அதை இடைநிறுத்துங்கள்.';

  @override
  String get campaignEmailsHeading =>
      'எந்தப் பிரச்சாரங்கள் உங்களுக்கு மின்னஞ்சல் அனுப்புகின்றன';

  @override
  String get campaignEmailsAll => 'எல்லா பிரச்சாரங்களும்';

  @override
  String get campaignEmailsNone =>
      'ஒரு பிரச்சாரத்தைப் பின்தொடர்ந்ததும், அது உங்களுக்கு மின்னஞ்சல் அனுப்ப வேண்டுமா என்பதை இங்கே தேர்வு செய்யலாம்.';

  @override
  String get campaignEmailsAddEmail =>
      'மின்னஞ்சல் மூலமும் ஜெப நினைவூட்டல்களைப் பெற உங்கள் மின்னஞ்சல் முகவரியுடன் உள்நுழையுங்கள்.';

  @override
  String get addToCalendar => 'நாட்காட்டியில் சேர்';

  @override
  String get calendarUnavailable => 'உங்கள் நாட்காட்டியைத் திறக்க முடியவில்லை.';

  @override
  String get nameSaved => 'உங்கள் பெயர் சேமிக்கப்பட்டது.';

  @override
  String get changeEmail => 'மின்னஞ்சலை மாற்று';

  @override
  String get newEmailAddress => 'புதிய மின்னஞ்சல் முகவரி';

  @override
  String changeEmailConfirmFirst(String email) {
    return 'முதலில், இது நீங்கள்தான் என உறுதிப்படுத்துங்கள்: $email க்கு அனுப்பிய 6 இலக்கக் குறியீட்டை உள்ளிடுங்கள்.';
  }

  @override
  String emailChanged(String email) {
    return 'உங்கள் மின்னஞ்சல் இப்போது $email.';
  }

  @override
  String get accountEmailInAdmin =>
      'இந்தக் கணக்கின் மின்னஞ்சல் நிர்வாகச் செயலியில் மாற்றப்படுகிறது.';

  @override
  String get openMyPrayerOnWeb => 'இணையத்தில் “என் ஜெபம்” திறக்கவும்';

  @override
  String get couldNotSend =>
      'அனுப்ப முடியவில்லை. பிறகு மீண்டும் முயற்சிக்கவும்.';

  @override
  String get couldNotSendOffline =>
      'அனுப்ப முடியவில்லை. உங்கள் இணைப்பைச் சரிபார்த்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get couldNotLoadTimes =>
      'ஜெப நேரங்களை ஏற்ற முடியவில்லை. உங்கள் இணைப்பைச் சரிபார்த்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get signedUpTitle => 'நீங்கள் சைன் அப் செய்துவிட்டீர்கள்';

  @override
  String get signedUpThanks => 'எங்களோடு ஜெபத்தில் இணைந்ததற்கு நன்றி!';

  @override
  String calendarFromPrayerTimes(String screen) {
    return 'ஒரு தேதியை உங்கள் நாட்காட்டியில் சேர்க்க, அதை “$screen” பகுதியில் திறக்கவும்.';
  }
}
