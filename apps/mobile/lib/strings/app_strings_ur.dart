// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_strings.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppStringsUr extends AppStrings {
  AppStringsUr([String locale = 'ur']) : super(locale);

  @override
  String get appName => 'Prayer.Tools';

  @override
  String get home => 'ہوم';

  @override
  String get pray => 'دعا کریں';

  @override
  String get campaigns => 'مہمات';

  @override
  String nCampaigns(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مہمات',
      one: '1 مہم',
      zero: 'کوئی مہم نہیں',
    );
    return '$_temp0';
  }

  @override
  String get searchCampaigns => 'مہمات تلاش کریں';

  @override
  String get prayerTimes => 'دعائیہ اوقات';

  @override
  String get yourPrayerTimes => 'آپ کے دعائیہ اوقات';

  @override
  String get settings => 'ترتیبات';

  @override
  String get accountSection => 'اکاؤنٹ';

  @override
  String get signInIntro =>
      'سائن اِن کریں تاکہ آپ کی مہمات اور دعائیں ہر فون پر اور prayer.tools پر رہیں۔';

  @override
  String get signInWithGoogle => 'Google کے ساتھ سائن اِن کریں';

  @override
  String get signInWithApple => 'Apple کے ساتھ سائن اِن کریں';

  @override
  String get signInWithEmail => 'ای میل سے سائن ان کریں';

  @override
  String get signIn => 'سائن ان کریں';

  @override
  String get emailAddress => 'ای میل پتہ';

  @override
  String get emailSendCode => 'مجھے کوڈ بھیجیں';

  @override
  String emailCodeSent(String email) {
    return 'ہم نے $email پر 6 ہندسوں کا کوڈ بھیجا ہے۔ اسے یہاں درج کریں۔';
  }

  @override
  String get emailCodeLabel => '6 ہندسوں کا کوڈ';

  @override
  String get emailCodeWrong =>
      'یہ کوڈ غلط ہے یا اس کی میعاد ختم ہو گئی ہے۔ اسے دیکھیں یا نیا کوڈ مانگیں۔';

  @override
  String get emailCodeTooMany =>
      'بہت زیادہ کوششیں۔ کچھ دیر انتظار کر کے دوبارہ کوشش کریں۔';

  @override
  String emailCodeTooManyWait(String wait) {
    return 'بہت زیادہ کوششیں۔ $wait بعد دوبارہ کوشش کریں۔';
  }

  @override
  String get emailResendCode => 'نیا کوڈ بھیجیں';

  @override
  String emailResendCodeIn(String time) {
    return 'نیا کوڈ بھیجیں ($time)';
  }

  @override
  String get emailUseAnother => 'دوسرا ای میل استعمال کریں';

  @override
  String get signInNamedNote =>
      'جن مہمات کو آپ فالو کرتے ہیں وہ آپ کا نام اور ای میل دیکھ سکیں گی۔';

  @override
  String signedInAs(String email) {
    return '$email کے طور پر سائن اِن';
  }

  @override
  String get signInFailed =>
      'سائن اِن نہیں ہو سکا۔ براہِ کرم دوبارہ کوشش کریں۔';

  @override
  String get signInOffline =>
      'سائن اِن نہیں ہو سکا۔ اپنا کنکشن چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get signInConfirmOnWeb =>
      'اس اکاؤنٹ کی پہلے ویب سائٹ پر تصدیق ضروری ہے۔ وہاں اسی Google یا Apple لاگ اِن سے سائن اِن کریں، پھر یہاں دوبارہ کوشش کریں۔';

  @override
  String get combinedTimesIntro =>
      'ویب سائٹ پر ایک ایسی مہم کے لیے آپ کا دعا کا وقت مختلف تھا جس میں آپ روز بہ روز دعا کرتے ہیں۔ اس میں ہر شخص کا ایک ہی وقت ہوتا ہے، اس لیے ہم نے وہ وقت رکھا جس میں آپ زیادہ آگے تھے۔';

  @override
  String combinedTimeLine(String campaign, String time) {
    return '$campaign: اب آپ $time بجے دعا کرتے ہیں';
  }

  @override
  String get combinedTimesChange => 'وقت تبدیل کریں';

  @override
  String get openWebsite => 'ویب سائٹ کھولیں';

  @override
  String get language => 'زبان';

  @override
  String get retry => 'دوبارہ کوشش کریں';

  @override
  String get couldNotLoadCampaignsMessage => 'مہمات لوڈ نہیں ہو سکیں۔';

  @override
  String get selectCampaign => 'مہم منتخب کریں';

  @override
  String get deselect => 'انتخاب ختم کریں';

  @override
  String get campaign => 'مہم';

  @override
  String get couldNotLoadCampaignDetailsMessage =>
      'مہم کی تفصیلات لوڈ نہیں ہو سکیں۔';

  @override
  String get share => 'شیئر کریں';

  @override
  String get search => 'تلاش';

  @override
  String get appearance => 'ظاہری شکل';

  @override
  String get themeSystem => 'سسٹم';

  @override
  String get themeLight => 'روشن';

  @override
  String get themeDark => 'تاریک';

  @override
  String get campaignsTab => 'مہمات';

  @override
  String get pauseAndPray => 'رکیں اور دعا کریں';

  @override
  String get select => 'منتخب کریں';

  @override
  String get selected => 'منتخب';

  @override
  String get yes => 'ہاں';

  @override
  String get no => 'نہیں';

  @override
  String get partial => 'جزوی';

  @override
  String get status => 'حالت';

  @override
  String get amen => 'آمین';

  @override
  String get timerStart => 'دعائیہ ٹائمر شروع کریں';

  @override
  String get timerPause => 'دعائیہ ٹائمر روکیں';

  @override
  String get timerRestart => 'دعائیہ ٹائمر دوبارہ شروع کریں';

  @override
  String get timerLength => 'منتخب کریں کہ کتنی دیر دعا کرنی ہے';

  @override
  String get timerDone => 'مکمل';

  @override
  String timerMin(int n) {
    return '$n منٹ';
  }

  @override
  String get timerSound => 'وقت ختم ہونے پر آواز';

  @override
  String get timerNotificationBody => 'آپ کی دعا کا وقت پورا ہو گیا۔';

  @override
  String get groupQuestion => 'گروہ کے ساتھ دعا کر رہے ہیں؟';

  @override
  String get groupTellUs => 'ہمیں تعداد بتائیں';

  @override
  String get groupCount => 'کتنے لوگوں نے مل کر دعا کی (آپ سمیت)؟';

  @override
  String get groupSubmit => 'بھیجیں';

  @override
  String get groupThanks => 'شکریہ! آپ کے گروہ کی دعائیں شمار کر لی گئی ہیں۔';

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

    return '$minString سے $maxString تک کوئی عدد درج کریں۔';
  }

  @override
  String get noCampaignSelected => 'دعا شروع کرنے کے لیے کوئی مہم منتخب کریں۔';

  @override
  String get couldNotLoadPrayerContent => 'دعائیہ مواد لوڈ نہیں ہو سکا۔';

  @override
  String get noPrayerContentAvailable => 'اس دن کے لیے کوئی دعا نہیں ہے۔';

  @override
  String get prayerThankYouTitle => 'دعا کرنے کا شکریہ';

  @override
  String get prayedToday => 'آج دعا کی';

  @override
  String get pictureCreditLabel => 'تصویر کا حوالہ';

  @override
  String get clearSearchLabel => 'تلاش صاف کریں';

  @override
  String get forwardLabel => 'آگے';

  @override
  String get prayerRecordedAnnouncement => 'دعا درج ہو گئی';

  @override
  String prayingWithYou(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count لوگ اس وقت دعا کر رہے ہیں',
      one: '1 شخص اس وقت دعا کر رہا ہے',
    );
    return '$_temp0';
  }

  @override
  String get newPrayerTime => 'نیا دعائیہ وقت';

  @override
  String get editPrayerTime => 'دعائیہ وقت میں ترمیم کریں';

  @override
  String signUpToPray(String name) {
    return 'آپ $name کے لیے کب دعا کریں گے؟';
  }

  @override
  String prayerTimeNumber(int n) {
    return 'دعائیہ وقت $n';
  }

  @override
  String get addAnotherTime => 'ایک اور وقت شامل کریں';

  @override
  String get removeThisTime => 'یہ وقت ہٹائیں';

  @override
  String get timezone => 'ٹائم زون';

  @override
  String get save => 'محفوظ کریں';

  @override
  String get time => 'وقت';

  @override
  String get daysOfWeek => 'ہفتے کے دن';

  @override
  String get everyDay => 'ہر روز';

  @override
  String get noDaysSelected => 'کوئی دن منتخب نہیں';

  @override
  String get changeNotSaved =>
      'Prayer.Tools پر ایک تبدیلی محفوظ نہیں ہو سکی، اس لیے اسے واپس لے لیا گیا۔';

  @override
  String get prayerTimeNotSavedEnded =>
      'یہ مہم ختم ہو چکی ہے، اس لیے دعائیہ وقت محفوظ نہیں ہوا۔';

  @override
  String get prayerTimeNotSavedLimit =>
      'ایک مہم میں زیادہ سے زیادہ 24 دعائیہ اوقات ہو سکتے ہیں، اس لیے یہ وقت محفوظ نہیں ہوا۔';

  @override
  String get prayerTimeLimitReached =>
      'اس مہم میں 24 دعائیہ اوقات ہیں، جو زیادہ سے زیادہ حد ہے۔';

  @override
  String get prayerTimeSaved => 'دعائیہ وقت محفوظ ہو گیا۔';

  @override
  String monthlyOnDay(int day) {
    String _temp0 = intl.Intl.pluralLogic(
      day,
      locale: localeName,
      other: 'ہر مہینے کی $day تاریخ',
      one: 'ہر مہینے کی 1 تاریخ',
    );
    return '$_temp0';
  }

  @override
  String monthlyOnWeekday(String weekday) {
    return 'ہر مہینے کا پہلا $weekday';
  }

  @override
  String get onChosenDates => 'منتخب تاریخوں پر';

  @override
  String get dayOfMonth => 'مہینے کی تاریخ';

  @override
  String get prayerLength => 'کتنی دیر';

  @override
  String minutesLabel(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes منٹ',
      one: '1 منٹ',
    );
    return '$_temp0';
  }

  @override
  String get reminderNotificationTitle => 'دعا کا وقت';

  @override
  String get reminderNotificationBody =>
      'آج کی دعا شروع کرنے کے لیے Prayer.Tools کھولیں۔';

  @override
  String get notifications => 'نوٹیفکیشنز';

  @override
  String get notificationsDisabledStatus =>
      'نوٹیفکیشنز بند ہیں، اس لیے آپ کی دعائیہ یاد دہانیاں نظر نہیں آئیں گی۔';

  @override
  String get notificationsHowToEnable =>
      'ترتیبات کھولنے کے لیے نیچے ٹیپ کریں، پھر Prayer.Tools کے لیے نوٹیفکیشنز کی اجازت دیں۔';

  @override
  String get exactAlarmsDisabledStatus =>
      'Prayer.Tools کو عین وقت کے الارم کی اجازت نہیں ہے، اس لیے آپ کی دعائیہ یاد دہانیاں چند منٹ دیر سے آ سکتی ہیں۔';

  @override
  String get allowExactAlarms => 'عین وقت کے الارم کی اجازت دیں';

  @override
  String get exactAlarmsPromptBody =>
      'اپنی دعائیہ یاد دہانیاں عین وقت پر پانے کے لیے Prayer.Tools کو عین وقت کے الارم استعمال کرنے کی اجازت دیں۔';

  @override
  String get allow => 'اجازت دیں';

  @override
  String get notNow => 'ابھی نہیں';

  @override
  String get enableNotifications => 'نوٹیفکیشنز آن کریں';

  @override
  String get openSettings => 'ترتیبات کھولیں';

  @override
  String get wizardWelcomeTitle => 'Prayer.Tools میں خوش آمدید';

  @override
  String get wizardWelcomeBody =>
      'Prayer.Tools آپ کو جگہوں اور قوموں کے لیے دعائیہ مہمات میں شامل ہونے میں مدد دیتا ہے۔ ہم مہم اور دعا کا وقت منتخب کرنے میں آپ کی مدد کریں گے۔';

  @override
  String get wizardGetStarted => 'شروع کریں';

  @override
  String get wizardChooseCampaignTitle => 'مہم منتخب کریں';

  @override
  String wizardConfirmCampaignTitle(String name) {
    return '$name کے لیے دعا کریں؟';
  }

  @override
  String get wizardConfirmCampaignBody =>
      'ہم آپ کو اس مہم کی دعائیں دکھائیں گے۔ اس کے بعد منتخب کریں کہ آپ کب دعا کریں گے۔ آپ اسے بعد میں بدل سکتے ہیں۔';

  @override
  String get wizardPrayerTimeTitle => 'دعا کا وقت منتخب کریں';

  @override
  String wizardPrayerTimeBody(String name) {
    return 'آپ $name کے لیے کب دعا کریں گے؟ ہم آپ کو اس فون پر یاد دلا سکتے ہیں۔';
  }

  @override
  String get back => 'واپس';

  @override
  String get continueLabel => 'جاری رکھیں';

  @override
  String get skip => 'چھوڑیں';

  @override
  String get enableNotificationsPromptBody =>
      'یہ اطلاعات اپنے فون پر بھی پانے کے لیے نوٹیفکیشنز آن کریں۔';

  @override
  String get enableNotificationsButton => 'نوٹیفکیشنز آن کریں';

  @override
  String get signUp => 'سائن اپ کریں';

  @override
  String shareMessage(String name) {
    return 'میرے ساتھ $name کے لیے دعا کریں — Prayer.Tools ایپ حاصل کریں:';
  }

  @override
  String get shareLink => 'لنک شیئر کریں';

  @override
  String scanToPray(String name) {
    return 'ایپ حاصل کرنے اور $name کے لیے دعا کرنے کے لیے اسکین کریں';
  }

  @override
  String appVersion(String version) {
    return 'ورژن $version';
  }

  @override
  String get previousDay => 'پچھلا دن';

  @override
  String get nextDay => 'اگلا دن';

  @override
  String get pressBackAgainToExit => 'باہر نکلنے کے لیے دوبارہ واپس دبائیں';

  @override
  String get cancel => 'منسوخ کریں';

  @override
  String get chooseCampaign => 'مہم منتخب کریں';

  @override
  String get addAnotherCampaign => 'ایک اور مہم شامل کریں';

  @override
  String get moreActions => 'مزید اختیارات';

  @override
  String campaignEndedTitle(String name) {
    return '$name ختم ہو گئی';
  }

  @override
  String get campaignEndedThanks =>
      'دعا کرنے کا شکریہ۔ اس مہم کے لیے آپ کی ہر دعا سنی گئی۔';

  @override
  String prayersCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دعائیں',
      one: '1 دعا',
    );
    return '$_temp0';
  }

  @override
  String get seeHowItWent => 'دیکھیں کیا ہوا';

  @override
  String get clearFromHome => 'ہوم سے ہٹائیں';

  @override
  String get pastCampaigns => 'گزشتہ مہمات';

  @override
  String get noPastCampaigns =>
      'جن مہمات کے لیے آپ نے دعا کی، وہ ختم ہونے یا آپ کے چھوڑنے کے بعد یہاں نظر آتی ہیں۔';

  @override
  String get showAsGrid => 'گرڈ کی صورت میں دکھائیں';

  @override
  String get showAsCarousel => 'کیروسل کی صورت میں دکھائیں';

  @override
  String removeCampaignTitle(String name) {
    return '$name کے لیے دعا بند کریں؟';
  }

  @override
  String get removeCampaignBody =>
      'یہ آپ کی ہوم اسکرین سے ہٹ جائے گی۔ آپ اسے کسی بھی وقت دوبارہ شامل کر سکتے ہیں۔';

  @override
  String lastPrayerTimeIntro(String name) {
    return 'یہ $name کے لیے آپ کا آخری دعائیہ وقت ہے۔';
  }

  @override
  String removeCampaignPrayerTimes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'اس کے $count دعائیہ اوقات حذف ہو جائیں گے۔',
      one: 'اس کا دعائیہ وقت حذف ہو جائے گا۔',
    );
    return '$_temp0';
  }

  @override
  String get stopPraying => 'دعا بند کریں';

  @override
  String get noPrayerTimesYet => 'ابھی کوئی دعائیہ وقت نہیں';

  @override
  String get reminderCampaign => 'مہم';

  @override
  String get sortEarliestFirst => 'پہلے والا پہلے';

  @override
  String get sortByCampaign => 'مہم کے لحاظ سے';

  @override
  String get noCampaignsForPrayerTime =>
      'دعائیہ وقت کے لیے سائن اپ کرنے کو کوئی مہم منتخب کریں۔';

  @override
  String reminderNotificationBodyForGroup(String name) {
    return '$name کے لیے دعا کرنے کو Prayer.Tools کھولیں۔';
  }

  @override
  String prayForNextGroup(String name) {
    return '$name کے لیے دعا کریں';
  }

  @override
  String get map => 'نقشہ';

  @override
  String get filters => 'فلٹرز';

  @override
  String get allLanguages => 'تمام زبانیں';

  @override
  String get allStatuses => 'تمام حالتیں';

  @override
  String nSelected(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منتخب',
      one: '1 منتخب',
      zero: 'کچھ منتخب نہیں',
    );
    return '$_temp0';
  }

  @override
  String get clear => 'صاف کریں';

  @override
  String get done => 'ہو گیا';

  @override
  String get clearFilters => 'فلٹرز صاف کریں';

  @override
  String get chooseDay => 'دن منتخب کریں';

  @override
  String dayNumber(int day) {
    return 'دن $day';
  }

  @override
  String dayOfTotal(int day, int total) {
    return 'دن $day (کل $total)';
  }

  @override
  String dayLocked(int day) {
    return 'دن $day، ابھی نہیں کھلا';
  }

  @override
  String dayPrayed(int day) {
    return 'دن $day، دعا ہو گئی';
  }

  @override
  String get startsTomorrow => 'کل شروع ہو گی';

  @override
  String startsInDays(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days دن میں شروع ہو گی',
    );
    return '$_temp0';
  }

  @override
  String get campaignNotStartedTitle => 'یہ مہم ابھی شروع نہیں ہوئی';

  @override
  String campaignNotStartedTomorrow(String date) {
    return 'یہ $date کو شروع ہو گی، یعنی کل۔ اس کی پہلی دعا اُس دن یہاں ہو گی۔';
  }

  @override
  String campaignNotStartedBody(String date, num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'یعنی $days دن میں',
    );
    return 'یہ $date کو شروع ہو گی، $_temp0۔ اس کی پہلی دعا اُس دن یہاں ہو گی۔';
  }

  @override
  String get campaignNotStartedBodyUndated =>
      'اس کی پہلی دعا اس کے شروع ہونے کے دن یہاں ہو گی۔';

  @override
  String get seeCampaignDetails => 'مہم دیکھیں';

  @override
  String campaignEndedNote(String date) {
    return 'یہ مہم $date کو ختم ہوئی۔ آپ اب بھی اس کی دعائیں پڑھ سکتے ہیں۔';
  }

  @override
  String get campaignEndedNoteUndated =>
      'یہ مہم ختم ہو چکی ہے۔ آپ اب بھی اس کی دعائیں پڑھ سکتے ہیں۔';

  @override
  String get campaignFinishedNote =>
      'آپ نے اس مہم کے ہر دن دعا کی ہے۔ آپ انہیں یہاں دوبارہ پڑھ سکتے ہیں۔';

  @override
  String get details => 'تفصیلات';

  @override
  String get landingTab => 'مہم';

  @override
  String get aboutTab => 'تعارف';

  @override
  String get campaignType => 'قسم';

  @override
  String get allTypes => 'تمام اقسام';

  @override
  String get templateRamadan => 'رمضان';

  @override
  String get templateCrisis => 'بحران';

  @override
  String get templateOngoing => 'جاری';

  @override
  String get templateOther => 'دیگر';

  @override
  String get stateUpcoming => 'آنے والی';

  @override
  String get stateActive => 'ابھی جاری';

  @override
  String get stateEnded => 'ختم';

  @override
  String get campaignFinished => 'مکمل';

  @override
  String get campaignUnavailable => 'اب دستیاب نہیں';

  @override
  String get removeCampaign => 'ہٹائیں';

  @override
  String get prayerLanguage => 'زبان';

  @override
  String get prayerLanguageHint =>
      'وہ زبان جس میں ایپ اور اس کی دعائیں دکھائی جاتی ہیں۔ جس مہم کے لیے آپ نے الگ زبان منتخب کی ہے، وہ وہی رکھے گی۔';

  @override
  String get sameAsApp => 'ایپ جیسی';

  @override
  String get sortBy => 'ترتیب';

  @override
  String get sortStartingSoonest => 'جلد شروع ہونے والی';

  @override
  String get sortFurthestFromGoal => 'ہدف سے سب سے دور';

  @override
  String get sortAlphabetical => 'حروفِ تہجی';

  @override
  String startsOn(String date) {
    return '$date سے آغاز';
  }

  @override
  String endedOn(String date) {
    return '$date کو ختم ہوئی';
  }

  @override
  String liveUntil(String date) {
    return 'ابھی جاری · $date تک';
  }

  @override
  String get liveNow => 'ابھی جاری';

  @override
  String get startAnyDay => 'کسی بھی دن شروع کریں';

  @override
  String progressPeople(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n لوگوں نے دعا کا عہد کیا',
      one: '$n شخص نے دعا کا عہد کیا',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleUpcoming(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n لوگوں نے سائن اپ کیا',
      one: '$n شخص نے سائن اپ کیا',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleEnded(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n لوگوں نے دعا کی',
      one: '$n شخص نے دعا کی',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleTarget(String n, String target) {
    return '$target میں سے $n لوگوں نے دعا کا عہد کیا';
  }

  @override
  String progressPeopleTargetUpcoming(String n, String target) {
    return '$target میں سے $n لوگوں نے سائن اپ کیا';
  }

  @override
  String progressPeopleTargetEnded(String n, String target) {
    return '$target میں سے $n لوگوں نے دعا کی';
  }

  @override
  String progressPrayerTime(String minutes, String target) {
    return 'روزانہ $target میں سے $minutes دعا';
  }

  @override
  String progressCoverage(String percent) {
    return '$percent% وقت دعا سے ڈھکا ہوا';
  }

  @override
  String weekNumber(String n) {
    return 'ہفتہ $n';
  }

  @override
  String weekOfTotal(String n, String total) {
    return 'ہفتہ $n (کل $total)';
  }

  @override
  String monthNumber(String n) {
    return 'مہینہ $n';
  }

  @override
  String monthOfTotal(String n, String total) {
    return 'مہینہ $n (کل $total)';
  }

  @override
  String daysLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n دن باقی',
      one: '$n دن باقی',
    );
    return '$_temp0';
  }

  @override
  String weeksLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n ہفتے باقی',
      one: '$n ہفتہ باقی',
    );
    return '$_temp0';
  }

  @override
  String monthsLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n مہینے باقی',
      one: '$n مہینہ باقی',
    );
    return '$_temp0';
  }

  @override
  String get lastDay => 'آخری دن';

  @override
  String get lastWeek => 'آخری ہفتہ';

  @override
  String get lastMonth => 'آخری مہینہ';

  @override
  String sinceDate(String date) {
    return '$date سے';
  }

  @override
  String peoplePrayingNow(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n لوگ اس وقت دعا کر رہے ہیں',
      one: '$n شخص اس وقت دعا کر رہا ہے',
    );
    return '$_temp0';
  }

  @override
  String get landingGoalTitle => 'ہماری پیش رفت';

  @override
  String get landingWhyTitle => 'ہم دعا کیوں کرتے ہیں';

  @override
  String get landingAboutTitle => 'اس مہم کے بارے میں';

  @override
  String get landingAboutTitleRamadan => 'رمضان کے بارے میں';

  @override
  String get landingStoriesTitle => 'کہانیاں';

  @override
  String get landingHowTitle => 'یہ کیسے کام کرتا ہے';

  @override
  String get landingSignupTitle => 'دعا کے لیے سائن اپ کریں';

  @override
  String get landingSignupIntro =>
      'دعا کا وقت منتخب کریں اور یاد دہانیاں وصول کریں۔';

  @override
  String get landingTodayTitle => 'آج کی دعا';

  @override
  String get continuePraying => 'پڑھتے رہیں اور دعا کریں';

  @override
  String get landingShareTitle => 'دوسروں کو دعا کی دعوت دیں';

  @override
  String get landingShareBody =>
      'جب دوست مل کر دعا کرتے ہیں تو دعا بڑھتی ہے۔ یہ مہم کسی ایسے شخص کے ساتھ شیئر کریں جو آپ کے ساتھ شامل ہو۔';

  @override
  String get landingContactTitle => 'ہم سے رابطہ کریں';

  @override
  String get landingContactBody =>
      'اس مہم کے بارے میں کوئی سوال ہے، یا دعائیہ رہنمائی میں کوئی غلطی نظر آئی؟ ہمیں پیغام بھیجیں۔';

  @override
  String get landingSideNow => 'یہ بھی ابھی جاری ہیں';

  @override
  String get landingSideSoon => 'جلد آنے والی';

  @override
  String get storyAnonymous => 'گمنام';

  @override
  String signedUpSince(num count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$date سے $count لوگوں نے سائن اپ کیا ہے',
      one: '$date سے 1 شخص نے سائن اپ کیا ہے',
    );
    return '$_temp0';
  }

  @override
  String get aboutTogetherTitle => 'ہم مل کر دعا کیوں کرتے ہیں';

  @override
  String get aboutPrayerToolsTitle => 'Prayer.Tools کیوں';

  @override
  String get aboutPrayerToolsBody =>
      'Prayer.Tools دعا کے ذریعے شاگردیت کے لیے ہے۔ دعا اُن لوگوں اور جگہوں کو بدلتی ہے جن کے لیے ہم دعا کرتے ہیں، اور دعا کرتے ہوئے یہ ہمیں بھی بدلتی ہے۔ ہم نے دعائیہ مہمات اس لیے بنائیں تاکہ جو کوئی بھی کسی قوم، جگہ یا واقعے کا بوجھ دل میں رکھتا ہو، وہ دوسروں کو دعا کے لیے جمع کر سکے، اور ایسی دعا میں اُن کی مدد کر سکے جو کلامِ مقدس کے مطابق بھی ہو اور حکمتِ عملی پر مبنی بھی۔\n\nPrayer.Tools ہر مہم کے لیے مفت ہے۔ یہ آسمانی معیشت پر چلتا ہے: لوگ اپنا وقت، مہارتیں اور پیسہ دیتے ہیں تاکہ دوسرے یہ ٹولز مفت استعمال کر سکیں، جیسے ہم نے مفت پایا ہے (متی ۱۰:۸)۔ اگر یہ ٹولز دعا میں آپ کی مدد کرتے ہیں تو آپ بھی عطیہ دے کر اس کا حصہ بن سکتے ہیں۔';

  @override
  String get betweenThanks => 'دعا کرنے کا شکریہ';

  @override
  String get betweenEnded => 'یہ مہم ختم ہو چکی ہے۔';

  @override
  String get betweenCtaDefault => 'جاری رکھیں';

  @override
  String betweenKeepPraying(String campaign) {
    return '$campaign کے ساتھ دعا جاری رکھیں';
  }

  @override
  String betweenStillPraying(String campaign) {
    return 'آپ ابھی بھی $campaign کے ساتھ دعا کر رہے ہیں۔';
  }

  @override
  String get betweenGuide => 'دعائیہ رہنمائی پڑھیں';

  @override
  String get betweenResults => 'حتمی نتائج';

  @override
  String betweenAgainTitle(String campaign) {
    return '$campaign دوبارہ چل رہی ہے';
  }

  @override
  String get betweenNotifyTitle => 'جب یہ مہم دوبارہ چلے تو مجھے اطلاع دیں';

  @override
  String get betweenNotifyButton => 'مجھے اطلاع دیں';

  @override
  String get notifyAsked =>
      'جب یہ مہم دوبارہ ہوگی تو ہم اس فون پر اطلاع بھیجیں گے۔';

  @override
  String get notifyAskedEmail =>
      'جب یہ مہم دوبارہ ہوگی تو ہم آپ کو اطلاع اور ای میل بھیجیں گے۔';

  @override
  String get notifyAddEmail => 'مجھے ای میل بھی کریں';

  @override
  String notifyEmailNote(String email, String site) {
    return 'ہم $email پر بھی لکھیں گے، اور $site آپ کو اپنی خبریں بھیج سکتا ہے۔';
  }

  @override
  String notifyEmailIntro(String site) {
    return 'جب یہ مہم دوبارہ ہوگی تو ہم آپ کو ای میل کریں گے، اور $site آپ کو اپنی خبریں بھیج سکتا ہے۔ آپ کا ای میل آپ کو سائن ان بھی کرتا ہے، تاکہ آپ کی مہمات اور دعائیں محفوظ رہیں۔';
  }

  @override
  String get notifyOffline =>
      'آپ کی درخواست نہیں بھیجی جا سکی۔ اپنا کنکشن دیکھیں اور دوبارہ کوشش کریں۔';

  @override
  String get notifyFailed =>
      'آپ کی درخواست نہیں بھیجی جا سکی۔ براہ کرم بعد میں کوشش کریں۔';

  @override
  String get openCampaign => 'مزید جانیں';

  @override
  String get feedback => 'رائے';

  @override
  String get sendFeedback => 'رائے بھیجیں';

  @override
  String get feedbackIntro =>
      'کوئی مسئلہ نظر آیا یا کوئی خیال ہے؟ Prayer.Tools ٹیم کو بتائیں۔';

  @override
  String get feedbackProblem => 'مسئلہ';

  @override
  String get feedbackIdea => 'خیال';

  @override
  String get feedbackProblemLabel => 'کیا غلط ہوا؟';

  @override
  String get feedbackIdeaLabel => 'آپ کا خیال کیا ہے؟';

  @override
  String get feedbackYourName => 'آپ کا نام';

  @override
  String get feedbackYourEmail => 'آپ کی ای میل (اختیاری)';

  @override
  String get feedbackEmailHint => 'تاکہ ہم آپ کو جواب دے سکیں';

  @override
  String get feedbackSend => 'بھیجیں';

  @override
  String get feedbackScreenshot => 'اس اسکرین کا اسکرین شاٹ';

  @override
  String get feedbackIncludeScreenshot => 'اسکرین شاٹ شامل کریں';

  @override
  String get feedbackScreenshotHint => 'اُس اسکرین کا جس پر آپ تھے';

  @override
  String get feedbackDetailsIncluded =>
      'آپ کی ایپ کا ورژن، ڈیوائس کا ماڈل اور وہ اسکرین جس پر آپ تھے، اس کے ساتھ بھیجے جاتے ہیں تاکہ ہم معاملے کو دیکھ سکیں۔';

  @override
  String get feedbackSent => 'شکریہ! آپ کی رائے بھیج دی گئی۔';

  @override
  String get feedbackOffline =>
      'آپ کی رائے نہیں بھیجی جا سکی۔ اپنا کنکشن چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get feedbackTooMany =>
      'آپ نے تھوڑے وقت میں کئی پیغامات بھیجے ہیں۔ براہِ کرم ایک منٹ بعد دوبارہ کوشش کریں۔';

  @override
  String get feedbackInvalidEmail => 'براہِ کرم اپنا ای میل ایڈریس چیک کریں۔';

  @override
  String get feedbackFailed =>
      'آپ کی رائے نہیں بھیجی جا سکی۔ براہِ کرم بعد میں دوبارہ کوشش کریں۔';

  @override
  String prayedMinutes(int minutes) {
    return '$minutes منٹ';
  }

  @override
  String prayedHours(int hours) {
    return '$hours گھنٹے';
  }

  @override
  String prayedHoursMinutes(int hours, int minutes) {
    return '$hours گھنٹے $minutes منٹ';
  }

  @override
  String get landingHowStep1 => 'دعا کے لیے سائن اپ کریں';

  @override
  String get landingHowStep2 => 'یاد دہانیاں وصول کریں';

  @override
  String get landingHowStep3 => 'دعا میں وقت گزاریں';

  @override
  String get landingHowStep4 => 'دعا کرتے ہوئے خدا سے ملیں';

  @override
  String get reportCampaign => 'اس مہم کی رپورٹ کریں';

  @override
  String reportIntro(String name) {
    return 'Prayer.Tools ٹیم کو بتائیں کہ $name میں کیا غلط ہے۔ ٹیم اس کا جائزہ لے گی۔';
  }

  @override
  String get reportReason => 'آپ اس کی رپورٹ کیوں کر رہے ہیں؟';

  @override
  String get reportNotPrayer => 'یہ حقیقی دعائیہ مہم نہیں ہے';

  @override
  String get reportHarmful => 'توہین آمیز یا نقصان دہ مواد';

  @override
  String get reportSpam => 'اسپام یا دھوکا دہی';

  @override
  String get reportOther => 'کچھ اور';

  @override
  String get reportNote => 'کیا کچھ اور ہے جو ہمیں جاننا چاہیے؟ (اختیاری)';

  @override
  String get reportNoteRequired => 'کیا غلط ہے؟';

  @override
  String get reportSend => 'رپورٹ بھیجیں';

  @override
  String get reportSent => 'شکریہ۔ آپ کی رپورٹ بھیج دی گئی۔';

  @override
  String get reportOffline =>
      'آپ کی رپورٹ نہیں بھیجی جا سکی۔ اپنا کنکشن چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get reportFailed =>
      'آپ کی رپورٹ نہیں بھیجی جا سکی۔ براہِ کرم بعد میں دوبارہ کوشش کریں۔';

  @override
  String get giveToPrayerTools => 'Prayer.Tools کو عطیہ دیں';

  @override
  String get privacyPolicy => 'رازداری کی پالیسی';

  @override
  String get couldNotOpenLink =>
      'صفحہ نہیں کھل سکا۔ اپنا کنکشن چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get signOut => 'سائن آؤٹ کریں';

  @override
  String signOutConfirm(String email) {
    return '$email سے سائن آؤٹ کریں؟\n\nآپ کی مہمات، دعائیہ اوقات اور دعائیں آپ کے اکاؤنٹ میں محفوظ رہتی ہیں۔ یہ فون دوبارہ شروع سے شروع ہو گا، اور جب تک آپ دوبارہ سائن اِن نہیں کرتے، اس کی یاد دہانیاں رکی رہیں گی۔';
  }

  @override
  String get signOutOffline =>
      'سائن آؤٹ نہیں ہو سکا۔ اپنا کنکشن چیک کریں اور دوبارہ کوشش کریں، تاکہ بھیجے جانے کا منتظر کچھ بھی ضائع نہ ہو۔';

  @override
  String get signOutFailed =>
      'سائن آؤٹ نہیں ہو سکا۔ براہِ کرم بعد میں دوبارہ کوشش کریں۔';

  @override
  String get downloadMyData => 'میرا ڈیٹا ڈاؤن لوڈ کریں';

  @override
  String get downloadMyDataFailed =>
      'آپ کا ڈیٹا ڈاؤن لوڈ نہیں ہو سکا۔ اپنا کنکشن چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get deleteMyAccount => 'میرا اکاؤنٹ حذف کریں';

  @override
  String get deleteAccountConfirmTitle => 'اپنا اکاؤنٹ حذف کریں؟';

  @override
  String get deleteAccountConfirmBody =>
      'اس سے ہر مہم سے آپ کا نام، ای میل اور یاد دہانیاں ہٹ جائیں گی۔ آپ کی کی ہوئی دعائیں ہر مہم کے کل شمار میں شامل رہیں گی، لیکن وہ آپ سے منسلک نہیں رہیں گی۔ اسے واپس نہیں کیا جا سکتا۔';

  @override
  String deleteAccountKeepsChampion(String sites) {
    return 'آپ کا اکاؤنٹ رہے گا کیونکہ آپ $sites کے مہم چلانے والے ہیں۔';
  }

  @override
  String get deleteAccountKeepsAdmin =>
      'آپ کا اکاؤنٹ رہے گا کیونکہ آپ اسے Prayer.Tools ایڈمن ایپ میں سائن ان کے لیے بھی استعمال کرتے ہیں۔';

  @override
  String get deleteAccountFailed =>
      'آپ کا اکاؤنٹ حذف نہیں ہو سکا۔ اپنا کنکشن چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get accountDeleted => 'آپ کا ڈیٹا حذف کر دیا گیا ہے۔';

  @override
  String get accountDeletedKeptOperator =>
      'آپ کا ڈیٹا حذف کر دیا گیا ہے۔ آپ کا اکاؤنٹ برقرار ہے کیونکہ آپ Prayer.Tools کے آپریٹر ہیں۔';

  @override
  String get accountDeletedKeptTeam =>
      'آپ کا ڈیٹا حذف کر دیا گیا ہے۔ آپ کا اکاؤنٹ برقرار ہے کیونکہ آپ کسی مہم کی ٹیم میں شامل ہیں۔ آپ اسے ایڈمن ایپ میں اپنے اکاؤنٹ کے صفحے سے حذف کر سکتے ہیں۔';

  @override
  String get accountDeletedKeptAdminSignIn =>
      'آپ کا ڈیٹا حذف کر دیا گیا ہے۔ آپ کا اکاؤنٹ برقرار ہے کیونکہ آپ پاس ورڈ یا Apple کے ذریعے اس سے ایڈمن ایپ میں سائن اِن کرتے ہیں۔ آپ اسے ایڈمن ایپ میں اپنے اکاؤنٹ کے صفحے سے حذف کر سکتے ہیں۔';

  @override
  String get accountDeletedKeptRecords =>
      'آپ کا ڈیٹا حذف کر دیا گیا ہے۔ آپ کا اکاؤنٹ برقرار ہے کیونکہ کسی مہم کی ٹیم میں آپ کے بنائے ہوئے ریکارڈ ابھی بھی اس کا حوالہ دیتے ہیں۔';

  @override
  String timeThereAndHere(String time, String place, String localTime) {
    return '$place میں $time · یہاں $localTime';
  }

  @override
  String get prayerTimesEnded => 'آپ کے دعائیہ اوقات ختم ہو گئے ہیں';

  @override
  String get signUpForMore => 'مزید دعائیہ اوقات کے لیے سائن اپ کریں';

  @override
  String get leaveThisCampaign => 'یہ مہم چھوڑیں';

  @override
  String renewTitle(String name) {
    return '$name کے لیے دعا جاری رکھیں؟';
  }

  @override
  String get renewBody =>
      'آپ کے دعائیہ اوقات ختم ہو گئے ہیں۔ دعا جاری رکھنے کے لیے مزید اوقات کے لیے سائن اپ کریں، یا مہم چھوڑ دیں۔ آپ کی دعائیں آپ کی گزشتہ مہمات میں محفوظ رہتی ہیں۔';

  @override
  String get renewNotificationBody =>
      'آپ کے دعائیہ اوقات ختم ہو گئے ہیں۔ مزید اوقات کے لیے سائن اپ کریں، یا مہم چھوڑ دیں۔';

  @override
  String leftCampaign(String name) {
    return 'آپ نے $name کو چھوڑ دیا۔';
  }

  @override
  String get switchCampaign => 'دعا کے لیے کوئی مہم منتخب کریں';

  @override
  String sharePromptBody(String name) {
    return '$name کے لیے دعا کرنے کا شکریہ۔ اور کون آپ کے ساتھ دعا کر سکتا ہے؟ انہیں شامل ہونے کی دعوت دیں۔';
  }

  @override
  String get statsTitle => 'اب تک کی دعا';

  @override
  String get statsPeople => 'دعا کا عہد کرنے والے لوگ';

  @override
  String get statsSignedUpTotal => 'آغاز سے اب تک سائن اپ';

  @override
  String get statsCommitments => 'دعائیہ اوقات';

  @override
  String get statsPrayers => 'دعائیں';

  @override
  String get statsMinutes => 'دعا میں گزرا وقت';

  @override
  String get statsTimeCommitted => 'عہد کیا گیا وقت';

  @override
  String get statsGroupPrayers => 'گروہوں میں دعا';

  @override
  String get statsPrayingNow => 'اس وقت دعا کر رہے ہیں';

  @override
  String get storyTitle => 'کوئی کہانی یا رائے شیئر کریں';

  @override
  String storyIntro(String site) {
    return 'کیا خدا نے دعا کا جواب دیا ہے، یا کچھ ہو رہا ہے جو آپ بتانا چاہتے ہیں؟ $site کے پیچھے موجود ٹیم کو بتائیں۔';
  }

  @override
  String get storyLabel => 'آپ کی کہانی';

  @override
  String get storyPermissions => 'آپ کی کہانی کیسے استعمال کی جا سکتی ہے؟';

  @override
  String get storyMayPublish => 'یہ مہم اس کہانی کو شائع کر سکتی ہے';

  @override
  String get storyMayPlatform =>
      'Prayer.Tools اس کہانی کو اپنے پیغامات میں استعمال کر سکتا ہے';

  @override
  String get storyNameChoice => 'اگر یہ شیئر کی جائے';

  @override
  String get storyKeepAnonymous => 'میرا نام ظاہر نہ کریں';

  @override
  String get storyUseName => 'میرا نام استعمال کریں';

  @override
  String get storySend => 'کہانی بھیجیں';

  @override
  String get storyDone => 'اپنی کہانی شیئر کرنے کا شکریہ!';

  @override
  String contactIntro(String site) {
    return '$site کے پیچھے موجود ٹیم کو لکھیں۔ وہ ای میل کے ذریعے جواب دیں گے۔';
  }

  @override
  String get contactMessage => 'پیغام';

  @override
  String get contactSend => 'پیغام بھیجیں';

  @override
  String get contactDone =>
      'شکریہ! آپ کا پیغام بھیج دیا گیا ہے۔ ٹیم ای میل کے ذریعے جواب دے گی۔';

  @override
  String get signupContactInfo => 'رابطے کی معلومات';

  @override
  String get signupFirstName => 'پہلا نام';

  @override
  String get signupWithApple => 'Apple کے ساتھ سائن اپ کریں';

  @override
  String get signupWithGoogle => 'Google کے ساتھ سائن اپ کریں';

  @override
  String get signupConsentTitle => 'رابطے میں رہیں (اختیاری)';

  @override
  String consentSiteUpdates(String site) {
    return 'مجھے $site کی خبریں بھیجیں';
  }

  @override
  String get consentPlatformNews =>
      'Prayer.Tools سے خبریں اور GospelAmbition.org سے کبھی کبھار پیغامات حاصل کریں';

  @override
  String get requiredQuestions => 'براہِ کرم لازمی سوالات کے جواب دیں۔';

  @override
  String get questionRequired => 'لازمی';

  @override
  String get chooseOption => 'منتخب کریں…';

  @override
  String get optionalHint => 'اختیاری';

  @override
  String get commitmentTitle => 'دعا کا عہد';

  @override
  String get whenWillYouPray => 'آپ کب دعا کریں گے؟';

  @override
  String get howLongWillYouPray => 'آپ کتنی دیر دعا کریں گے؟';

  @override
  String get howOften => 'کتنی بار؟';

  @override
  String get dailyOption => 'روزانہ';

  @override
  String get datesOption => 'تاریخیں اور اوقات منتخب کریں';

  @override
  String stepOf(String step, String total) {
    return 'مرحلہ $step از $total';
  }

  @override
  String get pickSlots => 'دعائیہ کیلنڈر پر مخصوص تاریخیں منتخب کریں';

  @override
  String get pickTime => 'وقت';

  @override
  String get pickDate => 'تاریخ';

  @override
  String get timeOfDay => 'دن کا وقت';

  @override
  String get overnight => 'رات';

  @override
  String get morning => 'صبح';

  @override
  String get afternoon => 'دوپہر';

  @override
  String get evening => 'شام';

  @override
  String get slotOpen => 'کسی کی ضرورت ہے';

  @override
  String get slotCovered => 'ڈھکا ہوا';

  @override
  String get slotSelected => 'آپ کا انتخاب';

  @override
  String get slotCountKey => 'سائن اپ کرنے والے لوگ';

  @override
  String get noUpcomingTimes => 'کوئی آنے والا دعائیہ وقت دستیاب نہیں ہے۔';

  @override
  String get pickedTimes => 'کیلنڈر پر آپ کے منتخب کردہ اوقات';

  @override
  String get prayerSchedule => 'آپ کا دعائیہ شیڈول';

  @override
  String timesShownIn(String tz) {
    return 'اوقات $tz میں دکھائے گئے ہیں';
  }

  @override
  String peopleInSlot(String n) {
    return '$n لوگ دعا کر رہے ہیں';
  }

  @override
  String get todayLabel => 'آج';

  @override
  String get statsTab => 'اعداد و شمار';

  @override
  String get seeTheStats => 'اعداد و شمار دیکھیں';

  @override
  String get shareYourStory => 'اپنی کہانی شیئر کریں';

  @override
  String reportSignedInEmail(String email) {
    return 'اگر ہمیں جواب دینا ہوا تو ہم $email پر لکھیں گے۔';
  }

  @override
  String get reportConfidential =>
      'آپ کی رپورٹ اور ای میل پتہ صرف Prayer.Tools ٹیم دیکھتی ہے، مہم کے منتظمین نہیں۔ اگر ہم رپورٹس کسی اور کام کے لیے استعمال کریں تو پہلے آپ کی تفصیلات ہٹا دیتے ہیں۔';

  @override
  String get signUpWithEmail => 'ای میل سے سائن اپ کریں';

  @override
  String get signupStepBody =>
      'اپنی مہمات ہر فون پر رکھنے اور ٹیم سے خبریں پانے کے لیے سائن اپ کریں۔ آپ اسے چھوڑ بھی سکتے ہیں۔';

  @override
  String get campaignUnsubscribed => 'رکنیت ختم';

  @override
  String get rejoinCampaign => 'دوبارہ شروع کریں';

  @override
  String get prayerTimePaused => 'موقوف';

  @override
  String get pausePrayerTime => 'یہ دعائیہ وقت موقوف کریں';

  @override
  String get resumePrayerTime => 'یہ دعائیہ وقت دوبارہ شروع کریں';

  @override
  String get stopPrayerTime => 'یہ دعائیہ وقت ختم کریں';

  @override
  String get prayerTimePausedNote =>
      'موقوف: جب تک آپ اسے دوبارہ شروع نہ کریں، اس فون پر یا ای میل سے کوئی یاد دہانی نہیں آئے گی۔';

  @override
  String get phoneRemindersOn => 'اس فون پر یاد دہانیاں: آن';

  @override
  String get phoneRemindersOff => 'اس فون پر یاد دہانیاں: آف';

  @override
  String get emailRemindersOn => 'ای میل سے یاد دہانیاں: آن';

  @override
  String get emailRemindersOff => 'ای میل سے یاد دہانیاں: آف';

  @override
  String get changeNotifications => 'نوٹیفکیشنز بدلیں';

  @override
  String get appNotificationsOff =>
      'اس ایپ میں نوٹیفکیشنز بند ہیں، اس لیے آپ کی دعائیہ یاد دہانیاں نظر نہیں آئیں گی۔';

  @override
  String get turnOn => 'آن کریں';

  @override
  String get notificationsOnThisPhone => 'اس فون پر نوٹیفکیشنز';

  @override
  String get prayerRemindersOnThisPhone => 'دعائیہ یاد دہانیاں اور پیغامات';

  @override
  String get prayerRemindersOnThisPhoneHelp =>
      'آپ کے دعائیہ اوقات پر یاد دہانیاں، اور ان مہمات کے پیغامات جنہیں آپ فالو کرتے ہیں۔ کسی ایک دعائیہ وقت کی یاد دہانیاں روکنے کے لیے اسے موقوف کریں۔';

  @override
  String get campaignEmailsHeading => 'کون سی مہمات آپ کو ای میل بھیجتی ہیں';

  @override
  String get campaignEmailsAll => 'تمام مہمات';

  @override
  String get campaignEmailsNone =>
      'کسی مہم کو فالو کرنے کے بعد آپ یہاں چن سکتے ہیں کہ وہ آپ کو ای میل بھیجے یا نہیں۔';

  @override
  String get campaignEmailsAddEmail =>
      'ای میل سے بھی دعائیہ یاد دہانیاں پانے کے لیے اپنے ای میل پتے سے سائن ان کریں۔';

  @override
  String get addToCalendar => 'کیلنڈر میں شامل کریں';

  @override
  String get calendarUnavailable => 'آپ کا کیلنڈر نہیں کھل سکا۔';

  @override
  String get nameSaved => 'آپ کا نام محفوظ ہو گیا۔';

  @override
  String get changeEmail => 'ای میل تبدیل کریں';

  @override
  String get newEmailAddress => 'نیا ای میل پتہ';

  @override
  String changeEmailConfirmFirst(String email) {
    return 'پہلے تصدیق کریں کہ یہ آپ ہی ہیں: $email پر بھیجا گیا 6 ہندسوں کا کوڈ درج کریں۔';
  }

  @override
  String emailChanged(String email) {
    return 'آپ کی ای میل اب $email ہے۔';
  }

  @override
  String get accountEmailInAdmin =>
      'اس اکاؤنٹ کا ای میل ایڈمن ایپ میں تبدیل کیا جاتا ہے۔';

  @override
  String get openMyPrayerOnWeb => 'ویب پر “میری دعا” کھولیں';

  @override
  String get couldNotSend =>
      'نہیں بھیجا جا سکا۔ براہ کرم بعد میں دوبارہ کوشش کریں۔';

  @override
  String get couldNotSendOffline =>
      'نہیں بھیجا جا سکا۔ اپنا کنکشن چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get couldNotLoadTimes =>
      'دعا کے اوقات لوڈ نہیں ہو سکے۔ اپنا کنکشن چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get signedUpTitle => 'آپ کا سائن اپ ہو گیا ہے';

  @override
  String get signedUpThanks => 'دعا میں ہمارے ساتھ شامل ہونے کا شکریہ!';

  @override
  String calendarFromPrayerTimes(String screen) {
    return 'کسی تاریخ کو اپنے کیلنڈر میں شامل کرنے کے لیے اسے ”$screen“ میں کھولیں۔';
  }
}
