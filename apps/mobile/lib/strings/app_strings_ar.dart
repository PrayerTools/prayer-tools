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
  String get signInWithEmail => 'تسجيل الدخول بالبريد الإلكتروني';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get emailAddress => 'البريد الإلكتروني';

  @override
  String get emailSendCode => 'أرسل لي رمزًا';

  @override
  String emailCodeSent(String email) {
    return 'أرسلنا رمزًا من 6 أرقام إلى $email. أدخله هنا.';
  }

  @override
  String get emailCodeLabel => 'رمز من 6 أرقام';

  @override
  String get emailCodeWrong =>
      'هذا الرمز غير صحيح أو انتهت صلاحيته. تحقق منه أو اطلب رمزًا جديدًا.';

  @override
  String get emailCodeTooMany =>
      'محاولات كثيرة جدًا. انتظر قليلًا ثم حاول مرة أخرى.';

  @override
  String emailCodeTooManyWait(String wait) {
    return 'محاولات كثيرة جدًا. الوقت المتبقي للمحاولة مرة أخرى: $wait.';
  }

  @override
  String get emailResendCode => 'إرسال رمز جديد';

  @override
  String emailResendCodeIn(String time) {
    return 'إرسال رمز جديد ($time)';
  }

  @override
  String get emailUseAnother => 'استخدام بريد آخر';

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
  String get combinedTimesIntro =>
      'كان لديك على الموقع وقت صلاة مختلف لحملة تصلي فيها يومًا بيوم. لكل شخص فيها وقت صلاة واحد، لذلك أبقينا الوقت الذي تقدّمت فيه أكثر.';

  @override
  String combinedTimeLine(String campaign, String time) {
    return '$campaign: أصبحت تصلي الآن في الساعة $time';
  }

  @override
  String get combinedTimesChange => 'تغيير الوقت';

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
  String get amen => 'آمين';

  @override
  String get timerStart => 'ابدأ مؤقّت الصلاة';

  @override
  String get timerPause => 'أوقف مؤقّت الصلاة مؤقتًا';

  @override
  String get timerRestart => 'أعد تشغيل مؤقّت الصلاة';

  @override
  String get timerLength => 'اختر مدة الصلاة';

  @override
  String get timerDone => 'تم';

  @override
  String timerMin(int n) {
    return '$n دقيقة';
  }

  @override
  String get timerSound => 'صوت عند انتهاء الوقت';

  @override
  String get timerNotificationBody => 'انتهى وقت صلاتك.';

  @override
  String get groupQuestion => 'هل تصلون كمجموعة؟';

  @override
  String get groupTellUs => 'أخبرنا بعددكم';

  @override
  String get groupCount => 'كم عدد الأشخاص الذين صلّوا معًا (بمن فيهم أنت)؟';

  @override
  String get groupSubmit => 'إرسال';

  @override
  String get groupThanks => 'شكرًا! تم احتساب صلوات مجموعتك.';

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

    return 'أدخل رقمًا من $minString إلى $maxString.';
  }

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
  String get save => 'حفظ';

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
  String get prayerTimeNotSavedLimit =>
      'يمكن أن يكون للحملة 24 وقت صلاة كحد أقصى، لذا لم يُحفظ هذا الوقت.';

  @override
  String get prayerTimeLimitReached =>
      'في هذه الحملة 24 وقت صلاة، وهو الحد الأقصى.';

  @override
  String get prayerTimeSaved => 'تم حفظ وقت الصلاة.';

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
  String progressPeople(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'عدد الملتزمين بالصلاة: $n',
      one: 'شخص واحد ملتزم بالصلاة',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleUpcoming(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'عدد المسجّلين: $n',
      one: 'شخص واحد مسجّل',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleEnded(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'عدد الذين صلّوا: $n',
      one: 'صلّى شخص واحد',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleTarget(String n, String target) {
    return '$n من أصل $target ملتزم بالصلاة';
  }

  @override
  String progressPeopleTargetUpcoming(String n, String target) {
    return '$n من أصل $target مسجّل';
  }

  @override
  String progressPeopleTargetEnded(String n, String target) {
    return 'صلّى $n من أصل $target';
  }

  @override
  String progressPrayerTime(String minutes, String target) {
    return '$minutes من أصل $target من الصلاة يوميًا';
  }

  @override
  String progressCoverage(String percent) {
    return '$percent% من الوقت مغطى بالصلاة';
  }

  @override
  String weekNumber(String n) {
    return 'الأسبوع $n';
  }

  @override
  String weekOfTotal(String n, String total) {
    return 'الأسبوع $n من $total';
  }

  @override
  String monthNumber(String n) {
    return 'الشهر $n';
  }

  @override
  String monthOfTotal(String n, String total) {
    return 'الشهر $n من $total';
  }

  @override
  String daysLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'الأيام المتبقية: $n',
      one: 'الأيام المتبقية: $n',
    );
    return '$_temp0';
  }

  @override
  String weeksLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'الأسابيع المتبقية: $n',
      one: 'الأسابيع المتبقية: $n',
    );
    return '$_temp0';
  }

  @override
  String monthsLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'الأشهر المتبقية: $n',
      one: 'الأشهر المتبقية: $n',
    );
    return '$_temp0';
  }

  @override
  String get lastDay => 'اليوم الأخير';

  @override
  String get lastWeek => 'الأسبوع الأخير';

  @override
  String get lastMonth => 'الشهر الأخير';

  @override
  String sinceDate(String date) {
    return 'منذ $date';
  }

  @override
  String peoplePrayingNow(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'عدد المصلين الآن: $n',
      one: 'شخص واحد يصلي الآن',
    );
    return '$_temp0';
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
  String get betweenCtaDefault => 'متابعة';

  @override
  String betweenKeepPraying(String campaign) {
    return 'واصل الصلاة مع $campaign';
  }

  @override
  String betweenStillPraying(String campaign) {
    return 'ما زلت تصلّي مع $campaign.';
  }

  @override
  String get betweenGuide => 'اقرأ دليل الصلاة';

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
  String get notifyAsked =>
      'سنرسل إشعارًا إلى هذا الهاتف عندما تُقام الحملة مجددًا.';

  @override
  String get notifyAskedEmail =>
      'سنرسل إليك إشعارًا ورسالة بريد إلكتروني عندما تُقام الحملة مجددًا.';

  @override
  String get notifyAddEmail => 'أعلمني بالبريد أيضًا';

  @override
  String notifyEmailNote(String email, String site) {
    return 'سنراسل $email أيضًا، وقد يرسل إليك $site أخباره.';
  }

  @override
  String notifyEmailIntro(String site) {
    return 'سنراسلك عندما تُقام هذه الحملة مجددًا، وقد يرسل إليك $site أخباره. كما يسجّل بريدك دخولك لتبقى حملاتك وصلواتك محفوظة.';
  }

  @override
  String get notifyOffline =>
      'تعذّر إرسال طلبك. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get notifyFailed => 'تعذّر إرسال طلبك. حاول مرة أخرى لاحقًا.';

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
  String get reportCampaign => 'الإبلاغ عن هذه الحملة';

  @override
  String reportIntro(String name) {
    return 'أخبر فريق Prayer.Tools بالمشكلة في $name. سيتحقّق الفريق من الأمر.';
  }

  @override
  String get reportReason => 'لماذا تبلّغ عنها؟';

  @override
  String get reportNotPrayer => 'ليست حملة صلاة حقيقية';

  @override
  String get reportHarmful => 'محتوى مسيء أو ضار';

  @override
  String get reportSpam => 'رسائل مزعجة أو احتيال';

  @override
  String get reportOther => 'أمر آخر';

  @override
  String get reportNote => 'هل هناك شيء آخر ينبغي أن نعرفه؟ (اختياري)';

  @override
  String get reportNoteRequired => 'ما المشكلة؟';

  @override
  String get reportSend => 'إرسال البلاغ';

  @override
  String get reportSent => 'شكرًا لك. تم إرسال بلاغك.';

  @override
  String get reportOffline =>
      'تعذّر إرسال بلاغك. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get reportFailed => 'تعذّر إرسال بلاغك. يُرجى المحاولة لاحقًا.';

  @override
  String get giveToPrayerTools => 'تبرّع لـ Prayer.Tools';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get couldNotOpenLink =>
      'تعذّر فتح الصفحة. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String signOutConfirm(String email) {
    return 'هل تريد تسجيل الخروج من $email؟\n\nتبقى حملاتك وأوقات صلاتك وصلواتك محفوظة في حسابك. سيبدأ هذا الهاتف من جديد، وستتوقف تذكيراته حتى تسجّل الدخول مرة أخرى.';
  }

  @override
  String get signOutOffline =>
      'تعذّر تسجيل الخروج. تحقّق من اتصالك وحاول مرة أخرى، حتى لا يضيع شيء ينتظر الإرسال.';

  @override
  String get signOutFailed => 'تعذّر تسجيل الخروج. يُرجى المحاولة لاحقًا.';

  @override
  String get downloadMyData => 'تنزيل بياناتي';

  @override
  String get downloadMyDataFailed =>
      'تعذّر تنزيل بياناتك. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get deleteMyAccount => 'احذف حسابي';

  @override
  String get deleteAccountConfirmTitle => 'هل تريد حذف حسابك؟';

  @override
  String get deleteAccountConfirmBody =>
      'سيؤدي هذا إلى إزالة اسمك وبريدك الإلكتروني وتذكيراتك من كل حملة. ستبقى الصلوات التي صلّيتها محسوبة في مجموع كل حملة، لكنها لن تكون مرتبطة بك. لا يمكن التراجع عن ذلك.';

  @override
  String deleteAccountKeepsChampion(String sites) {
    return 'حسابك سيبقى لأنك قائد حملة في $sites.';
  }

  @override
  String get deleteAccountKeepsAdmin =>
      'حسابك سيبقى لأنك تستخدمه أيضًا لتسجيل الدخول إلى تطبيق إدارة Prayer.Tools.';

  @override
  String get deleteAccountFailed =>
      'تعذّر حذف حسابك. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get accountDeleted => 'تم حذف بياناتك.';

  @override
  String get accountDeletedKeptOperator =>
      'تم حذف بياناتك. يبقى حسابك لأنك مشغّل في Prayer.Tools.';

  @override
  String get accountDeletedKeptTeam =>
      'تم حذف بياناتك. يبقى حسابك لأنك في فريق إحدى الحملات. يمكنك حذفه من صفحة حسابك في تطبيق الإدارة.';

  @override
  String get accountDeletedKeptAdminSignIn =>
      'تم حذف بياناتك. يبقى حسابك لأنك تسجّل الدخول به إلى تطبيق الإدارة بكلمة مرور أو عبر Apple. يمكنك حذفه من صفحة حسابك في تطبيق الإدارة.';

  @override
  String get accountDeletedKeptRecords =>
      'تم حذف بياناتك. يبقى حسابك لأن سجلات أنشأتها في فريق إحدى الحملات لا تزال تشير إليه.';

  @override
  String timeThereAndHere(String time, String place, String localTime) {
    return '$time في $place · $localTime هنا';
  }

  @override
  String get prayerTimesEnded => 'انتهت أوقات صلاتك';

  @override
  String get signUpForMore => 'سجّل في أوقات صلاة أخرى';

  @override
  String get leaveThisCampaign => 'مغادرة هذه الحملة';

  @override
  String renewTitle(String name) {
    return 'هل تريد مواصلة الصلاة من أجل $name؟';
  }

  @override
  String get renewBody =>
      'انتهت أوقات صلاتك. سجّل في أوقات أخرى لتواصل الصلاة، أو غادر الحملة. تبقى صلواتك محفوظة في حملاتك السابقة.';

  @override
  String get renewNotificationBody =>
      'انتهت أوقات صلاتك. سجّل في أوقات أخرى، أو غادر الحملة.';

  @override
  String leftCampaign(String name) {
    return 'لقد غادرت $name.';
  }

  @override
  String get switchCampaign => 'اختر حملة لتصلي من أجلها';

  @override
  String sharePromptBody(String name) {
    return 'شكرًا لك على الصلاة من أجل $name. من غيرك يمكنه أن يصلي معك؟ ادعُهم للانضمام.';
  }

  @override
  String get statsTitle => 'الصلاة حتى الآن';

  @override
  String get statsPeople => 'الملتزمون بالصلاة';

  @override
  String get statsSignedUpTotal => 'المسجّلون منذ البداية';

  @override
  String get statsCommitments => 'أوقات الصلاة';

  @override
  String get statsPrayers => 'الصلوات';

  @override
  String get statsMinutes => 'الوقت المقضي في الصلاة';

  @override
  String get statsTimeCommitted => 'الوقت الملتزم به';

  @override
  String get statsGroupPrayers => 'صلّوا في مجموعات';

  @override
  String get statsPrayingNow => 'يصلّون الآن';

  @override
  String get storyTitle => 'شارك قصة أو ملاحظاتك';

  @override
  String storyIntro(String site) {
    return 'هل استجاب الله لصلاة، أو يحدث أمر ما تودّ مشاركته؟ أخبر فريق $site.';
  }

  @override
  String get storyLabel => 'شهادتك';

  @override
  String get storyPermissions => 'كيف يمكن استخدام شهادتك؟';

  @override
  String get storyMayPublish => 'يمكن لهذه الحملة نشر هذه الشهادة';

  @override
  String get storyMayPlatform =>
      'يمكن لـ Prayer.Tools استخدام هذه الشهادة في منشوراتها';

  @override
  String get storyNameChoice => 'في حال مشاركتها';

  @override
  String get storyKeepAnonymous => 'أبقِ هويتي مجهولة';

  @override
  String get storyUseName => 'استخدم اسمي';

  @override
  String get storySend => 'إرسال الشهادة';

  @override
  String get storyDone => 'شكرًا لك على مشاركة شهادتك!';

  @override
  String contactIntro(String site) {
    return 'اكتب إلى فريق $site. وسيردّون عليك بالبريد الإلكتروني.';
  }

  @override
  String get contactMessage => 'الرسالة';

  @override
  String get contactSend => 'إرسال الرسالة';

  @override
  String get contactDone =>
      'شكرًا! تم إرسال رسالتك. سيردّ عليك الفريق بالبريد الإلكتروني.';

  @override
  String get signupContactInfo => 'معلومات التواصل';

  @override
  String get signupFirstName => 'الاسم الأول';

  @override
  String get signupWithApple => 'التسجيل باستخدام Apple';

  @override
  String get signupWithGoogle => 'التسجيل باستخدام Google';

  @override
  String get signupConsentTitle => 'لنبقَ على تواصل (اختياري)';

  @override
  String consentSiteUpdates(String site) {
    return 'أرسلوا إليّ آخر أخبار $site';
  }

  @override
  String get consentPlatformNews =>
      'تلق تحديثات Prayer.Tools والتواصل العرضي من GospelAmbition.org';

  @override
  String get requiredQuestions => 'يُرجى الإجابة عن الأسئلة المطلوبة.';

  @override
  String get questionRequired => 'مطلوب';

  @override
  String get chooseOption => 'اختر…';

  @override
  String get optionalHint => 'اختياري';

  @override
  String get commitmentTitle => 'الالتزام بالصلاة';

  @override
  String get whenWillYouPray => 'متى ستصلي؟';

  @override
  String get howLongWillYouPray => 'كم من الوقت ستصلي؟';

  @override
  String get howOften => 'كم مرة؟';

  @override
  String get dailyOption => 'يوميًا';

  @override
  String get datesOption => 'اختر التواريخ والأوقات';

  @override
  String stepOf(String step, String total) {
    return 'الخطوة $step من $total';
  }

  @override
  String get pickSlots => 'اختر تواريخ محددة من تقويم الصلاة';

  @override
  String get pickTime => 'الوقت';

  @override
  String get pickDate => 'التاريخ';

  @override
  String get timeOfDay => 'وقت اليوم';

  @override
  String get overnight => 'ليلاً';

  @override
  String get morning => 'صباحًا';

  @override
  String get afternoon => 'بعد الظهر';

  @override
  String get evening => 'مساءً';

  @override
  String get slotOpen => 'يحتاج إلى مصلٍّ';

  @override
  String get slotCovered => 'مغطّى';

  @override
  String get slotSelected => 'اختيارك';

  @override
  String get slotCountKey => 'عدد المسجلين';

  @override
  String get noUpcomingTimes => 'لا توجد أوقات صلاة قادمة متاحة.';

  @override
  String get pickedTimes => 'الأوقات التي اخترتها من التقويم';

  @override
  String get prayerSchedule => 'جدول صلاتك';

  @override
  String timesShownIn(String tz) {
    return 'الأوقات معروضة حسب $tz';
  }

  @override
  String peopleInSlot(String n) {
    return 'المصلون: $n';
  }

  @override
  String get todayLabel => 'اليوم';

  @override
  String get statsTab => 'الإحصاءات';

  @override
  String get seeTheStats => 'عرض الإحصاءات';

  @override
  String get shareYourStory => 'شارك قصتك';

  @override
  String reportSignedInEmail(String email) {
    return 'إذا احتجنا إلى الرد، فسنكتب إلى $email.';
  }

  @override
  String get reportConfidential =>
      'لا يرى بلاغك وبريدك الإلكتروني سوى فريق Prayer.Tools، ولا يراهما منظمو الحملة. وإذا استخدمنا البلاغات لأي غرض آخر، فسنزيل بياناتك أولاً.';

  @override
  String get signUpWithEmail => 'التسجيل بالبريد الإلكتروني';

  @override
  String get signupStepBody =>
      'سجّل لتحتفظ بحملاتك على كل هواتفك ولتصلك أخبار الفريق. يمكنك أيضاً تخطي هذه الخطوة.';

  @override
  String get campaignUnsubscribed => 'تم إلغاء الاشتراك';

  @override
  String get rejoinCampaign => 'البدء من جديد';

  @override
  String get prayerTimePaused => 'متوقف مؤقتاً';

  @override
  String get pausePrayerTime => 'إيقاف وقت الصلاة هذا مؤقتاً';

  @override
  String get resumePrayerTime => 'استئناف وقت الصلاة هذا';

  @override
  String get stopPrayerTime => 'إنهاء وقت الصلاة هذا';

  @override
  String get prayerTimePausedNote =>
      'متوقف مؤقتاً: لا تذكيرات على هذا الهاتف ولا بالبريد الإلكتروني حتى تستأنفه.';

  @override
  String get phoneRemindersOn => 'التذكيرات على هذا الهاتف: مفعّلة';

  @override
  String get phoneRemindersOff => 'التذكيرات على هذا الهاتف: متوقفة';

  @override
  String get emailRemindersOn => 'التذكيرات بالبريد الإلكتروني: مفعّلة';

  @override
  String get emailRemindersOff => 'التذكيرات بالبريد الإلكتروني: متوقفة';

  @override
  String get changeNotifications => 'تغيير الإشعارات';

  @override
  String get appNotificationsOff =>
      'الإشعارات متوقفة في هذا التطبيق، لذا لن تظهر تذكيرات الصلاة.';

  @override
  String get turnOn => 'تفعيل';

  @override
  String get notificationsOnThisPhone => 'الإشعارات على هذا الهاتف';

  @override
  String get prayerRemindersOnThisPhone => 'تذكيرات الصلاة والرسائل';

  @override
  String get prayerRemindersOnThisPhoneHelp =>
      'تذكيرات في أوقات صلاتك، ورسائل من الحملات التي تتابعها. لإيقاف تذكيرات وقت صلاة واحد، أوقفه مؤقتاً.';

  @override
  String get campaignEmailsHeading => 'الحملات التي تراسلك بالبريد الإلكتروني';

  @override
  String get campaignEmailsAll => 'كل الحملات';

  @override
  String get campaignEmailsNone =>
      'عندما تتابع حملة، يمكنك أن تختار هنا إن كانت تراسلك بالبريد الإلكتروني.';

  @override
  String get campaignEmailsAddEmail =>
      'سجّل الدخول ببريدك الإلكتروني لتصلك تذكيرات الصلاة بالبريد أيضاً.';

  @override
  String get addToCalendar => 'إضافة إلى التقويم';

  @override
  String get calendarUnavailable => 'تعذّر فتح التقويم.';

  @override
  String get nameSaved => 'تم حفظ اسمك.';

  @override
  String get changeEmail => 'تغيير البريد الإلكتروني';

  @override
  String get newEmailAddress => 'عنوان البريد الإلكتروني الجديد';

  @override
  String changeEmailConfirmFirst(String email) {
    return 'أولاً، أكّد هويتك: أدخل الرمز المكوّن من 6 أرقام الذي أرسلناه إلى $email.';
  }

  @override
  String emailChanged(String email) {
    return 'بريدك الإلكتروني الآن هو $email.';
  }

  @override
  String get accountEmailInAdmin =>
      'يتم تغيير البريد الإلكتروني لهذا الحساب في تطبيق الإدارة.';

  @override
  String get openMyPrayerOnWeb => 'فتح «صلاتي» على الويب';

  @override
  String get couldNotSend => 'تعذّر الإرسال. يرجى المحاولة لاحقاً.';

  @override
  String get couldNotSendOffline =>
      'تعذّر الإرسال. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get couldNotLoadTimes =>
      'تعذّر تحميل أوقات الصلاة. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get signedUpTitle => 'تم تسجيلك';

  @override
  String get signedUpThanks => 'شكرًا لانضمامك إلينا في الصلاة!';

  @override
  String calendarFromPrayerTimes(String screen) {
    return 'لإضافة تاريخ إلى تقويمك، افتحه من «$screen».';
  }
}
