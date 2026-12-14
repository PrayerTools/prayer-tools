// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_strings.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppStringsAr extends AppStrings {
  AppStringsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'Prayer.Tools';

  @override
  String get home => 'الرئيسية';

  @override
  String get pray => 'صلِّ';

  @override
  String get campaigns => 'الحملات';

  @override
  String nCampaigns(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حملة',
      many: '$count حملة',
      few: '$count حملات',
      two: 'حملتان',
      one: 'حملة واحدة',
      zero: 'لا توجد حملات',
    );
    return '$_temp0';
  }

  @override
  String get searchCampaigns => 'ابحث في الحملات';

  @override
  String get prayerTimes => 'أوقات الصلاة';

  @override
  String get yourPrayerTimes => 'أوقات صلاتك';

  @override
  String get settings => 'الإعدادات';

  @override
  String get accountSection => 'الحساب';

  @override
  String get signInIntro =>
      'سجّل الدخول لتبقى حملاتك وصلواتك على كل هاتف وعلى prayer.tools.';

  @override
  String get signInWithGoogle => 'تسجيل الدخول باستخدام Google';

  @override
  String get signInWithApple => 'تسجيل الدخول باستخدام Apple';

  @override
  String get signInNamedNote =>
      'ستَرى الحملات التي تتابعها اسمك وبريدك الإلكتروني.';

  @override
  String signedInAs(String email) {
    return 'مسجّل الدخول باسم $email';
  }

  @override
  String get signInFailed => 'لم ينجح تسجيل الدخول. يُرجى المحاولة مرة أخرى.';

  @override
  String get signInOffline =>
      'تعذّر تسجيل الدخول. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get signInConfirmOnWeb =>
      'يجب تأكيد هذا الحساب على الموقع الإلكتروني أولاً. سجّل الدخول هناك بحساب Google أو Apple نفسه، ثم حاول مرة أخرى هنا.';

  @override
  String get openWebsite => 'افتح الموقع الإلكتروني';

  @override
  String get language => 'اللغة';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get couldNotLoadCampaignsMessage => 'تعذّر تحميل الحملات.';

  @override
  String get selectCampaign => 'اختر حملة';

  @override
  String get deselect => 'إلغاء التحديد';

  @override
  String get campaign => 'الحملة';

  @override
  String get couldNotLoadCampaignDetailsMessage => 'تعذّر تحميل تفاصيل الحملة.';

  @override
  String get share => 'مشاركة';

  @override
  String get search => 'بحث';

  @override
  String get appearance => 'المظهر';

  @override
  String get themeSystem => 'حسب الجهاز';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get campaignsTab => 'الحملات';

  @override
  String get pauseAndPray => 'توقّف وصلِّ';

  @override
  String get select => 'تحديد';

  @override
  String get selected => 'محدَّد';

  @override
  String get yes => 'نعم';

  @override
  String get no => 'لا';

  @override
  String get partial => 'جزئيًا';

  @override
  String get status => 'الحالة';

  @override
  String nPeopleCommitted(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شخص يصلّون',
      many: '$count شخصًا يصلّون',
      few: '$count أشخاص يصلّون',
      two: 'شخصان يصليان',
      one: 'شخص واحد يصلي',
    );
    return '$_temp0';
  }

  @override
  String get amen => 'آمين';

  @override
  String get noCampaignSelected => 'اختر حملة لتبدأ الصلاة.';

  @override
  String get couldNotLoadPrayerContent => 'تعذّر تحميل محتوى الصلاة.';

  @override
  String get noPrayerContentAvailable => 'لا توجد صلاة لهذا اليوم.';

  @override
  String get prayerThankYouTitle => 'شكرًا لك على الصلاة';

  @override
  String get prayedToday => 'صلّيت اليوم';

  @override
  String get pictureCreditLabel => 'مصدر الصورة';

  @override
  String get clearSearchLabel => 'مسح البحث';

  @override
  String get forwardLabel => 'التالي';

  @override
  String get prayerRecordedAnnouncement => 'تم تسجيل صلاتك';

  @override
  String prayingWithYou(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شخص يصلّون الآن',
      many: '$count شخصًا يصلّون الآن',
      few: '$count أشخاص يصلّون الآن',
      two: 'شخصان يصليان الآن',
      one: 'شخص واحد يصلي الآن',
    );
    return '$_temp0';
  }

  @override
  String get newPrayerTime => 'وقت صلاة جديد';

  @override
  String get editPrayerTime => 'تعديل وقت الصلاة';

  @override
  String signUpToPray(String name) {
    return 'متى ستصلي من أجل $name؟';
  }

  @override
  String prayerTimeNumber(int n) {
    return 'وقت الصلاة $n';
  }

  @override
  String get addAnotherTime => 'أضف وقتًا آخر';

  @override
  String get removeThisTime => 'احذف هذا الوقت';

  @override
  String get timezone => 'المنطقة الزمنية';

  @override
  String get remindMeOnThisPhone => 'ذكّرني على هذا الهاتف';

  @override
  String get notificationsAreOff => 'الإشعارات متوقفة، لذا لن يظهر أي تذكير.';

  @override
  String get save => 'حفظ';

  @override
  String get delete => 'حذف';

  @override
  String get time => 'الوقت';

  @override
  String get daysOfWeek => 'أيام الأسبوع';

  @override
  String get everyDay => 'كل يوم';

  @override
  String get noDaysSelected => 'لم تحدّد أي يوم';

  @override
  String get changeNotSaved =>
      'تعذّر حفظ أحد التغييرات على Prayer.Tools، لذا تم التراجع عنه.';

  @override
  String get prayerTimeNotSavedEnded =>
      'انتهت هذه الحملة، لذا لم يُحفظ وقت الصلاة.';

  @override
  String monthlyOnDay(int day) {
    String _temp0 = intl.Intl.pluralLogic(
      day,
      locale: localeName,
      other: 'اليوم $day من كل شهر',
      one: 'اليوم 1 من كل شهر',
    );
    return '$_temp0';
  }

  @override
  String monthlyOnWeekday(String weekday) {
    return 'أول يوم $weekday من كل شهر';
  }

  @override
  String get onChosenDates => 'في تواريخ تختارها';

  @override
  String get dayOfMonth => 'يوم الشهر';

  @override
  String get prayerLength => 'المدة';

  @override
  String minutesLabel(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes دقيقة',
      many: '$minutes دقيقة',
      few: '$minutes دقائق',
      two: 'دقيقتان',
      one: 'دقيقة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get reminderNotificationTitle => 'حان وقت الصلاة';

  @override
  String get reminderNotificationBody => 'افتح Prayer.Tools لتبدأ صلاة اليوم.';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get notificationsEnabledStatus =>
      'الإشعارات مفعّلة. ستصلك تذكيرات الصلاة.';

  @override
  String get notificationsDisabledStatus =>
      'الإشعارات متوقفة، لذا لن تظهر تذكيرات الصلاة.';

  @override
  String get notificationsHowToEnable =>
      'اضغط أدناه لفتح الإعدادات، ثم اسمح بالإشعارات لتطبيق Prayer.Tools.';

  @override
  String get exactAlarmsDisabledStatus =>
      'المنبّهات الدقيقة غير مسموح بها لتطبيق Prayer.Tools، لذا قد تصل تذكيرات الصلاة متأخرة بضع دقائق.';

  @override
  String get allowExactAlarms => 'السماح بالمنبّهات الدقيقة';

  @override
  String get exactAlarmsPromptBody =>
      'لكي تصل تذكيرات الصلاة في موعدها تمامًا، اسمح لتطبيق Prayer.Tools باستخدام المنبّهات الدقيقة.';

  @override
  String get allow => 'سماح';

  @override
  String get notNow => 'ليس الآن';

  @override
  String get enableNotifications => 'تفعيل الإشعارات';

  @override
  String get openSettings => 'فتح الإعدادات';

  @override
  String get wizardWelcomeTitle => 'مرحبًا بك في Prayer.Tools';

  @override
  String get wizardWelcomeBody =>
      'يساعدك Prayer.Tools على الانضمام إلى حملات صلاة من أجل الأماكن والشعوب. سنساعدك على اختيار حملة ووقت للصلاة.';

  @override
  String get wizardGetStarted => 'لنبدأ';

  @override
  String get wizardChooseCampaignTitle => 'اختر حملة';

  @override
  String wizardConfirmCampaignTitle(String name) {
    return 'هل تصلي من أجل $name؟';
  }

  @override
  String get wizardConfirmCampaignBody =>
      'سنعرض لك صلوات هذه الحملة. بعد ذلك، اختر متى ستصلي. يمكنك تغيير ذلك لاحقًا.';

  @override
  String get wizardPrayerTimeTitle => 'اختر وقتًا للصلاة';

  @override
  String wizardPrayerTimeBody(String name) {
    return 'متى ستصلي من أجل $name؟ يمكننا تذكيرك على هذا الهاتف.';
  }

  @override
  String get back => 'رجوع';

  @override
  String get continueLabel => 'متابعة';

  @override
  String get skip => 'تخطٍّ';

  @override
  String get enableNotificationsPromptBody =>
      'فعّل الإشعارات لتصلك هذه التحديثات على هاتفك أيضًا.';

  @override
  String get enableNotificationsButton => 'تفعيل الإشعارات';

  @override
  String get signUp => 'سجّل';

  @override
  String shareMessage(String name) {
    return 'صلِّ معي من أجل $name — حمّل تطبيق Prayer.Tools:';
  }

  @override
  String get shareLink => 'مشاركة الرابط';

  @override
  String scanToPray(String name) {
    return 'امسح الرمز لتحميل التطبيق والصلاة من أجل $name';
  }

  @override
  String appVersion(String version) {
    return 'الإصدار $version';
  }

  @override
  String get previousDay => 'اليوم السابق';

  @override
  String get nextDay => 'اليوم التالي';

  @override
  String get pressBackAgainToExit => 'اضغط رجوع مرة أخرى للخروج';

  @override
  String get notificationsEnabled => 'تم تفعيل الإشعارات';

  @override
  String get notificationsDisabled => 'تم إيقاف الإشعارات';

  @override
  String get cancel => 'إلغاء';

  @override
  String get chooseCampaign => 'اختر حملة';

  @override
  String get addAnotherCampaign => 'أضف حملة أخرى';

  @override
  String get moreActions => 'المزيد من الإجراءات';

  @override
  String campaignEndedTitle(String name) {
    return 'انتهت حملة $name';
  }

  @override
  String get campaignEndedThanks =>
      'شكرًا لك على الصلاة. كل صلاة رفعتها من أجل هذه الحملة قد سُمعت.';

  @override
  String prayersCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صلاة',
      many: '$count صلاة',
      few: '$count صلوات',
      two: 'صلاتان',
      one: 'صلاة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get seeHowItWent => 'اطّلع على النتائج';

  @override
  String get clearFromHome => 'إزالة من الرئيسية';

  @override
  String get pastCampaigns => 'الحملات السابقة';

  @override
  String get noPastCampaigns =>
      'تظهر هنا الحملات التي صلّيت من أجلها بعد انتهائها أو مغادرتك لها.';

  @override
  String get showAsGrid => 'عرض كشبكة';

  @override
  String get showAsCarousel => 'عرض كشريط متحرّك';

  @override
  String removeCampaignTitle(String name) {
    return 'هل تريد التوقف عن الصلاة من أجل $name؟';
  }

  @override
  String get removeCampaignBody =>
      'ستُزال من شاشتك الرئيسية. يمكنك إضافتها مجددًا في أي وقت.';

  @override
  String lastPrayerTimeIntro(String name) {
    return 'هذا آخر وقت صلاة لك من أجل $name.';
  }

  @override
  String removeCampaignPrayerTimes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ستُحذف أوقات الصلاة الخاصة بها وعددها $count.',
      many: 'ستُحذف أوقات الصلاة الخاصة بها وعددها $count.',
      few: 'ستُحذف أوقات الصلاة الخاصة بها وعددها $count.',
      two: 'سيُحذف وقتا الصلاة الخاصان بها.',
      one: 'سيُحذف وقت الصلاة الخاص بها.',
    );
    return '$_temp0';
  }

  @override
  String get stopPraying => 'التوقف عن الصلاة';

  @override
  String get noPrayerTimesYet => 'لا توجد أوقات صلاة بعد';

  @override
  String get reminderCampaign => 'الحملة';

  @override
  String get sortEarliestFirst => 'الأقرب أولًا';

  @override
  String get sortByCampaign => 'حسب الحملة';

  @override
  String get noCampaignsForPrayerTime => 'اختر حملة لتسجّل وقتًا للصلاة.';

  @override
  String reminderNotificationBodyForGroup(String name) {
    return 'افتح Prayer.Tools لتصلي من أجل $name.';
  }

  @override
  String prayForNextGroup(String name) {
    return 'صلِّ من أجل $name';
  }

  @override
  String get map => 'الخريطة';

  @override
  String get filters => 'التصفية';

  @override
  String get allLanguages => 'كل اللغات';

  @override
  String get allStatuses => 'كل الحالات';

  @override
  String nSelected(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنصر محدَّد',
      many: '$count عنصرًا محدَّدًا',
      few: '$count عناصر محدَّدة',
      two: 'عنصران محدَّدان',
      one: 'عنصر واحد محدَّد',
      zero: 'لم يُحدَّد شيء',
    );
    return '$_temp0';
  }

  @override
  String get clear => 'مسح';

  @override
  String get done => 'تم';

  @override
  String get clearFilters => 'مسح التصفية';

  @override
  String get chooseDay => 'اختر يومًا';

  @override
  String dayNumber(int day) {
    return 'اليوم $day';
  }

  @override
  String dayOfTotal(int day, int total) {
    return 'اليوم $day من $total';
  }

  @override
  String dayLocked(int day) {
    return 'اليوم $day، لم يُفتح بعد';
  }

  @override
  String dayPrayed(int day) {
    return 'اليوم $day، تمّت الصلاة';
  }

  @override
  String get startsTomorrow => 'تبدأ غدًا';

  @override
  String startsInDays(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'تبدأ بعد $days يوم',
      many: 'تبدأ بعد $days يومًا',
      few: 'تبدأ بعد $days أيام',
      two: 'تبدأ بعد يومين',
    );
    return '$_temp0';
  }

  @override
  String get campaignNotStartedTitle => 'لم تبدأ هذه الحملة بعد';

  @override
  String campaignNotStartedTomorrow(String date) {
    return 'تبدأ في $date، أي غدًا. ستجد أول صلاة لها هنا في ذلك اليوم.';
  }

  @override
  String campaignNotStartedBody(String date, num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'أي بعد $days يوم',
      many: 'أي بعد $days يومًا',
      few: 'أي بعد $days أيام',
      two: 'أي بعد يومين',
    );
    return 'تبدأ في $date، $_temp0. ستجد أول صلاة لها هنا في ذلك اليوم.';
  }

  @override
  String get campaignNotStartedBodyUndated =>
      'ستجد أول صلاة لها هنا في يوم بدئها.';

  @override
  String get seeCampaignDetails => 'عرض الحملة';

  @override
  String campaignEndedNote(String date) {
    return 'انتهت هذه الحملة في $date. لا يزال بإمكانك قراءة صلواتها.';
  }

  @override
  String get campaignEndedNoteUndated =>
      'انتهت هذه الحملة. لا يزال بإمكانك قراءة صلواتها.';

  @override
  String get campaignFinishedNote =>
      'لقد صلّيت كل أيام هذه الحملة. يمكنك قراءتها مجددًا هنا.';

  @override
  String get details => 'التفاصيل';

  @override
  String get landingTab => 'الحملة';

  @override
  String get aboutTab => 'حول';

  @override
  String get campaignType => 'النوع';

  @override
  String get allTypes => 'كل الأنواع';

  @override
  String get templateRamadan => 'رمضان';

  @override
  String get templateCrisis => 'أزمة';

  @override
  String get templateOngoing => 'مستمرة';

  @override
  String get templateOther => 'أخرى';

  @override
  String get stateUpcoming => 'قادمة';

  @override
  String get stateActive => 'جارية الآن';

  @override
  String get stateEnded => 'انتهت';

  @override
  String get campaignFinished => 'مكتملة';

  @override
  String get campaignUnavailable => 'لم تعد متاحة';

  @override
  String get removeCampaign => 'إزالة';

  @override
  String get prayerLanguage => 'اللغة';

  @override
  String get prayerLanguageHint =>
      'اللغة التي يُعرض بها التطبيق وصلواته. الحملة التي اخترت لها لغة خاصة تحتفظ بها.';

  @override
  String get sameAsApp => 'مثل التطبيق';

  @override
  String get sortBy => 'الترتيب حسب';

  @override
  String get sortStartingSoonest => 'الأقرب بدءًا';

  @override
  String get sortFurthestFromGoal => 'الأبعد عن الهدف';

  @override
  String get sortAlphabetical => 'أبجديًا';

  @override
  String startsOn(String date) {
    return 'تبدأ في $date';
  }

  @override
  String endedOn(String date) {
    return 'انتهت في $date';
  }

  @override
  String liveUntil(String date) {
    return 'جارية الآن · حتى $date';
  }

  @override
  String get liveNow => 'جارية الآن';

  @override
  String get startAnyDay => 'ابدأ في أي يوم';

  @override
  String goalPercent(num percent) {
    return '$percent% من الهدف';
  }

  @override
  String get landingGoalTitle => 'تقدّمنا';

  @override
  String get landingWhyTitle => 'لماذا نصلي';

  @override
  String get landingAboutTitle => 'عن هذه الحملة';

  @override
  String get landingAboutTitleRamadan => 'عن رمضان';

  @override
  String get landingStoriesTitle => 'شهادات';

  @override
  String get landingHowTitle => 'كيف تعمل';

  @override
  String get landingSignupTitle => 'سجّل للصلاة';

  @override
  String get landingSignupIntro => 'اختر وقتًا للصلاة واحصل على التذكيرات.';

  @override
  String get landingTodayTitle => 'صلاة اليوم';

  @override
  String get continuePraying => 'تابع القراءة وصلِّ';

  @override
  String get landingShareTitle => 'ادعُ الآخرين إلى الصلاة';

  @override
  String get landingShareBody =>
      'تنمو الصلاة حين يصلي الأصدقاء معًا. شارك هذه الحملة مع شخص قد ينضم إليك.';

  @override
  String get landingContactTitle => 'اتصل بنا';

  @override
  String get landingContactBody =>
      'هل لديك أسئلة حول هذه الحملة، أو وجدت خطأً في دليل الصلاة؟ أرسل إلينا رسالة.';

  @override
  String get landingSideNow => 'جارية الآن أيضًا';

  @override
  String get landingSideSoon => 'قريبًا';

  @override
  String get storyAnonymous => 'مجهول الهوية';

  @override
  String signedUpSince(num count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'سجّل $count شخص منذ $date',
      many: 'سجّل $count شخصًا منذ $date',
      few: 'سجّل $count أشخاص منذ $date',
      two: 'سجّل شخصان منذ $date',
      one: 'سجّل شخص واحد منذ $date',
    );
    return '$_temp0';
  }

  @override
  String get aboutTogetherTitle => 'لماذا نصلي معًا';

  @override
  String get aboutPrayerToolsTitle => 'لماذا Prayer.Tools';

  @override
  String get aboutPrayerToolsBody =>
      'وُجد Prayer.Tools من أجل التلمذة من خلال الصلاة. فالصلاة تغيّر الأشخاص والأماكن التي نصلي من أجلها، وتغيّرنا نحن بينما نصلي. أنشأنا حملات الصلاة لكي يتمكّن كل من يحمل في قلبه شعبًا أو مكانًا أو حدثًا من أن يجمع آخرين للصلاة، ويساعدهم على الصلاة بطريقة كتابية واستراتيجية.\n\nPrayer.Tools مجاني لكل الحملات. وهو يقوم على اقتصاد سماوي: أناس يقدّمون وقتهم ومهاراتهم ومالهم لكي يستخدم الآخرون هذه الأدوات مجانًا، كما أخذنا مجانًا (متى 10: 8). إن كانت هذه الأدوات تساعدك على الصلاة، يمكنك أن تكون جزءًا من ذلك بالعطاء.';

  @override
  String get betweenThanks => 'شكرًا لك على الصلاة';

  @override
  String get betweenEnded => 'انتهت هذه الحملة.';

  @override
  String get betweenResults => 'النتائج النهائية';

  @override
  String betweenAgainTitle(String campaign) {
    return '$campaign تُقام مجددًا';
  }

  @override
  String get betweenNotifyTitle => 'أعلمني عندما تُقام هذه الحملة مجددًا';

  @override
  String get betweenNotifyButton => 'أعلمني';

  @override
  String nCommitments(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'صلّى $count شخص',
      many: 'صلّى $count شخصًا',
      few: 'صلّى $count أشخاص',
      two: 'صلّى شخصان',
      one: 'صلّى شخص واحد',
    );
    return '$_temp0';
  }

  @override
  String get openCampaign => 'اعرف المزيد';

  @override
  String get feedback => 'الملاحظات';

  @override
  String get sendFeedback => 'أرسل ملاحظاتك';

  @override
  String get feedbackIntro =>
      'هل لاحظت مشكلة أو لديك فكرة؟ أخبر فريق Prayer.Tools.';

  @override
  String get feedbackProblem => 'مشكلة';

  @override
  String get feedbackIdea => 'فكرة';

  @override
  String get feedbackProblemLabel => 'ما المشكلة التي حدثت؟';

  @override
  String get feedbackIdeaLabel => 'ما فكرتك؟';

  @override
  String get feedbackYourName => 'اسمك';

  @override
  String get feedbackYourEmail => 'بريدك الإلكتروني (اختياري)';

  @override
  String get feedbackEmailHint => 'حتى نتمكن من الرد عليك';

  @override
  String get feedbackSend => 'إرسال';

  @override
  String get feedbackScreenshot => 'لقطة لهذه الشاشة';

  @override
  String get feedbackIncludeScreenshot => 'إرفاق لقطة شاشة';

  @override
  String get feedbackScreenshotHint => 'للشاشة التي كنت عليها';

  @override
  String get feedbackDetailsIncluded =>
      'يُرسل معها إصدار التطبيق وطراز جهازك والشاشة التي كنت عليها، لمساعدتنا على فحص الأمر.';

  @override
  String get feedbackSent => 'شكرًا! تم إرسال ملاحظاتك.';

  @override
  String get feedbackOffline =>
      'تعذّر إرسال ملاحظاتك. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get feedbackTooMany =>
      'لقد أرسلت عدة رسائل في وقت قصير. يُرجى المحاولة مرة أخرى بعد دقيقة.';

  @override
  String get feedbackInvalidEmail => 'يُرجى التحقق من عنوان بريدك الإلكتروني.';

  @override
  String get feedbackFailed => 'تعذّر إرسال ملاحظاتك. يُرجى المحاولة لاحقًا.';

  @override
  String prayedMinutes(int minutes) {
    return '$minutes د';
  }

  @override
  String prayedHours(int hours) {
    return '$hours س';
  }

  @override
  String prayedHoursMinutes(int hours, int minutes) {
    return '$hours س $minutes د';
  }

  @override
  String get landingHowStep1 => 'سجّل للصلاة';

  @override
  String get landingHowStep2 => 'تلقَّ التذكيرات';

  @override
  String get landingHowStep3 => 'خصّص وقتًا للصلاة';

  @override
  String get landingHowStep4 => 'التقِ بالله وأنت تصلي';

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
