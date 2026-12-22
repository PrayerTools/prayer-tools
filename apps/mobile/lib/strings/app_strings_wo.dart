// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_strings.dart';

// ignore_for_file: type=lint

/// The translations for Wolof (`wo`).
class AppStringsWo extends AppStrings {
  AppStringsWo([String locale = 'wo']) : super(locale);

  @override
  String get appName => 'Prayer.Tools';

  @override
  String get home => 'Kër';

  @override
  String get pray => 'Ñaan';

  @override
  String get campaigns => 'Kampaañ yi';

  @override
  String nCampaigns(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kampaañ',
      one: '1 kampaañ',
      zero: 'Amul kampaañ',
    );
    return '$_temp0';
  }

  @override
  String get searchCampaigns => 'Seet kampaañ';

  @override
  String get prayerTimes => 'Waxtu ñaan';

  @override
  String get yourPrayerTimes => 'Say waxtu ñaan';

  @override
  String get settings => 'Paramet yi';

  @override
  String get accountSection => 'Kont';

  @override
  String get signInIntro =>
      'Duggal ngir sa kampaañ yi ak sa ñaan yi nekk ci telefon yépp ak ci prayer.tools.';

  @override
  String get signInWithGoogle => 'Dugg ak Google';

  @override
  String get signInWithApple => 'Dugg ak Apple';

  @override
  String get signInWithEmail => 'Duggal ak imeel';

  @override
  String get signIn => 'Duggal';

  @override
  String get emailAddress => 'Adres imeel';

  @override
  String get emailSendCode => 'Yónnee ma kod';

  @override
  String emailCodeSent(String email) {
    return 'Yónnee nañu kod bu am 6 siifar ci $email. Bindal ko fii.';
  }

  @override
  String get emailCodeLabel => 'Kod bu am 6 siifar';

  @override
  String get emailCodeWrong =>
      'Kod bi baaxul walla àppam jeex na. Seetaatal ko walla nga laaj beneen.';

  @override
  String get emailCodeTooMany => 'Jéem nga lu bare. Xaaral tuuti nga jéemaat.';

  @override
  String emailCodeTooManyWait(String wait) {
    return 'Jéem nga lu bare. Jéemaatal fi ak $wait.';
  }

  @override
  String get emailResendCode => 'Yónnee beneen kod';

  @override
  String emailResendCodeIn(String time) {
    return 'Yónnee beneen kod ($time)';
  }

  @override
  String get emailUseAnother => 'Jëfandikoo beneen imeel';

  @override
  String get signInNamedNote =>
      'Kampaañ yi ngay topp dinañu gis sa tur ak sa email.';

  @override
  String signedInAs(String email) {
    return 'Dugg nga ni $email';
  }

  @override
  String get signInFailed => 'Mënunu la dugal. Jéemaatal.';

  @override
  String get signInOffline => 'Mënunu la dugal. Seetal sa internet te jéemaat.';

  @override
  String get signInConfirmOnWeb =>
      'Fàww nga dëggal kont bii ci site web bi njëkk. Duggal fa ak benn login Google walla Apple bi, ba noppi jéemaat fii.';

  @override
  String get combinedTimesIntro =>
      'Ci site bi, amoon nga beneen waxtu ñaan ngir kampaañ boo ñaan bés bu nekk. Fa, ku nekk am na benn waxtu rekk, kon nu denc bi nga gëna dem.';

  @override
  String combinedTimeLine(String campaign, String time) {
    return '$campaign: léegi dangay ñaan ci $time';
  }

  @override
  String get combinedTimesChange => 'Soppi waxtu bi';

  @override
  String get openWebsite => 'Ubbi site web bi';

  @override
  String get language => 'Làkk';

  @override
  String get retry => 'Jéemaat';

  @override
  String get couldNotLoadCampaignsMessage => 'Mënunu yeb kampaañ yi.';

  @override
  String get selectCampaign => 'Tànnal ab kampaañ';

  @override
  String get deselect => 'Dindi tànn bi';

  @override
  String get campaign => 'Kampaañ';

  @override
  String get couldNotLoadCampaignDetailsMessage =>
      'Mënunu yeb xibaari kampaañ bi.';

  @override
  String get share => 'Séddoo';

  @override
  String get search => 'Seet';

  @override
  String get appearance => 'Melo';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Leer';

  @override
  String get themeDark => 'Lëndëm';

  @override
  String get campaignsTab => 'Kampaañ yi';

  @override
  String get pauseAndPray => 'Taxaw te ñaan';

  @override
  String get select => 'Tànn';

  @override
  String get selected => 'Tànn nañu ko';

  @override
  String get yes => 'Waaw';

  @override
  String get no => 'Déedéet';

  @override
  String get partial => 'Lenn ci';

  @override
  String get status => 'Nekkin';

  @override
  String get amen => 'Amiin';

  @override
  String get timerStart => 'Tàmbali montaru ñaan bi';

  @override
  String get timerPause => 'Taxawal montaru ñaan bi';

  @override
  String get timerRestart => 'Tàmbaliwaat montaru ñaan bi';

  @override
  String get timerLength => 'Tànnal ñaata diir ngay ñaan';

  @override
  String get timerDone => 'Jeex na';

  @override
  String timerMin(int n) {
    return '$n minit';
  }

  @override
  String get timerSound => 'Riir bu waxtu wi jeexee';

  @override
  String get timerNotificationBody => 'Sa waxtu ñaan jeex na.';

  @override
  String get groupQuestion => 'Ndax ngeen di ñaan ci mbooloo?';

  @override
  String get groupTellUs => 'Wax nu ñaata ngeen';

  @override
  String get groupCount => 'Ñaata nit ñoo ñaanandoo (yow itam ci biir)?';

  @override
  String get groupSubmit => 'Yónne';

  @override
  String get groupThanks => 'Jërëjëf! Ñaanu sa mbooloo lim nañu ko.';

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

    return 'Bindal ab limu ci diggante $minString ak $maxString.';
  }

  @override
  String get noCampaignSelected => 'Tànnal ab kampaañ ngir tàmbali ñaan.';

  @override
  String get couldNotLoadPrayerContent => 'Mënunu yeb ñaan bi.';

  @override
  String get noPrayerContentAvailable => 'Amul ñaan ci bés bii.';

  @override
  String get prayerThankYouTitle => 'Jërëjëf ci sa ñaan';

  @override
  String get prayedToday => 'Ñaan nga tey';

  @override
  String get pictureCreditLabel => 'Ki def nataal bi';

  @override
  String get clearSearchLabel => 'Far seet bi';

  @override
  String get forwardLabel => 'Kanam';

  @override
  String get prayerRecordedAnnouncement => 'Bind nañu sa ñaan';

  @override
  String prayingWithYou(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nit di ñaan leegi',
    );
    return '$_temp0';
  }

  @override
  String get newPrayerTime => 'Waxtu ñaan bu bees';

  @override
  String get editPrayerTime => 'Soppi waxtu ñaan bi';

  @override
  String signUpToPray(String name) {
    return 'Kañ ngay ñaan ngir $name?';
  }

  @override
  String prayerTimeNumber(int n) {
    return 'Waxtu ñaan $n';
  }

  @override
  String get addAnotherTime => 'Yokk beneen waxtu';

  @override
  String get removeThisTime => 'Dindi waxtu bii';

  @override
  String get timezone => 'Waxtu bérab';

  @override
  String get save => 'Denc';

  @override
  String get time => 'Waxtu';

  @override
  String get daysOfWeek => 'Bési ayu-bés bi';

  @override
  String get everyDay => 'Bés bu nekk';

  @override
  String get noDaysSelected => 'Tànnuloo benn bés';

  @override
  String get changeNotSaved =>
      'Mënunu denc ab coppite ci Prayer.Tools, kon dindi nañu ko.';

  @override
  String get prayerTimeNotSavedEnded =>
      'Kampaañ bii jeex na, kon dencunu waxtu ñaan bi.';

  @override
  String get prayerTimeNotSavedLimit =>
      'Kampaañ mën na am ba 24 waxtu ñaan rekk, kon denccuñu waxtu bii.';

  @override
  String get prayerTimeLimitReached =>
      'Kampaañ bii am na 24 waxtu ñaan, mooy li ëpp.';

  @override
  String get prayerTimeSaved => 'Waxtu ñaan bi denc nañu ko.';

  @override
  String monthlyOnDay(int day) {
    String _temp0 = intl.Intl.pluralLogic(
      day,
      locale: localeName,
      other: 'Bés $day ci weer wu nekk',
      one: 'Bés 1 ci weer wu nekk',
    );
    return '$_temp0';
  }

  @override
  String monthlyOnWeekday(String weekday) {
    return '$weekday bu jëkk ci weer wu nekk';
  }

  @override
  String get onChosenDates => 'Ci bés yi nga tànn';

  @override
  String get dayOfMonth => 'Bésu weer wi';

  @override
  String get prayerLength => 'Ñaata diir';

  @override
  String minutesLabel(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minit',
      one: '1 minit',
    );
    return '$_temp0';
  }

  @override
  String get reminderNotificationTitle => 'Waxtu ñaan jot na';

  @override
  String get reminderNotificationBody =>
      'Ubbil Prayer.Tools ngir tàmbali ñaanu tey.';

  @override
  String get notifications => 'Yëgle yi';

  @override
  String get notificationsDisabledStatus =>
      'Yëgle yi fey nañu, kon sa fàttaliy ñaan duñu feeñ.';

  @override
  String get notificationsHowToEnable =>
      'Bësal ci suuf ngir ubbi paramet yi, te nga may Prayer.Tools mu yónne la yëgle.';

  @override
  String get exactAlarmsDisabledStatus =>
      'Prayer.Tools amul ndigal ngir jëfandikoo alaarm yu jub, kon sa fàttaliy ñaan mën nañu yéex ay minit.';

  @override
  String get allowExactAlarms => 'May alaarm yu jub';

  @override
  String get exactAlarmsPromptBody =>
      'Ngir sa fàttaliy ñaan agsi ci waxtu wi, mayal Prayer.Tools mu jëfandikoo alaarm yu jub.';

  @override
  String get allow => 'May';

  @override
  String get notNow => 'Leegi déet';

  @override
  String get enableNotifications => 'Taal yëgle yi';

  @override
  String get openSettings => 'Ubbi paramet yi';

  @override
  String get wizardWelcomeTitle => 'Dalal ak jàmm ci Prayer.Tools';

  @override
  String get wizardWelcomeBody =>
      'Prayer.Tools dafay la dimbali nga bokk ci kampaañi ñaan ngir ay bérab ak ay xeet. Dinanu la dimbali nga tànn ab kampaañ ak ab waxtu ngir ñaan.';

  @override
  String get wizardGetStarted => 'Tàmbali';

  @override
  String get wizardChooseCampaignTitle => 'Tànnal ab kampaañ';

  @override
  String wizardConfirmCampaignTitle(String name) {
    return 'Ñaan ngir $name?';
  }

  @override
  String get wizardConfirmCampaignBody =>
      'Dinanu la won ñaani kampaañ bii. Ginnaaw loolu, tànnal kañ ngay ñaan. Mën nga ko soppi ci kanam.';

  @override
  String get wizardPrayerTimeTitle => 'Tànnal ab waxtu ngir ñaan';

  @override
  String wizardPrayerTimeBody(String name) {
    return 'Kañ ngay ñaan ngir $name? Mën nanu la fàttali ci telefon bii.';
  }

  @override
  String get back => 'Dellu';

  @override
  String get continueLabel => 'Wéyal';

  @override
  String get skip => 'Romb';

  @override
  String get enableNotificationsPromptBody =>
      'Taalal yëgle yi ngir jot xibaar yii itam ci sa telefon.';

  @override
  String get enableNotificationsButton => 'Taal yëgle yi';

  @override
  String get signUp => 'Bindu';

  @override
  String shareMessage(String name) {
    return 'Ñaanandool ak man ngir $name — jëlal aplikasioŋu Prayer.Tools:';
  }

  @override
  String get shareLink => 'Séddoo lien bi';

  @override
  String scanToPray(String name) {
    return 'Skaneel ngir jël aplikasioŋ bi te ñaan ngir $name';
  }

  @override
  String appVersion(String version) {
    return 'Wersioŋ $version';
  }

  @override
  String get previousDay => 'Bés bi weesu';

  @override
  String get nextDay => 'Bés bi ci topp';

  @override
  String get pressBackAgainToExit => 'Bësaatal dellu ngir génn';

  @override
  String get cancel => 'Neenal';

  @override
  String get chooseCampaign => 'Tànnal ab kampaañ';

  @override
  String get addAnotherCampaign => 'Yokk beneen kampaañ';

  @override
  String get moreActions => 'Yeneen tànneef';

  @override
  String campaignEndedTitle(String name) {
    return '$name jeex na';
  }

  @override
  String get campaignEndedThanks =>
      'Jërëjëf ci sa ñaan. Ñaan bu nekk boo ñaan ngir kampaañ bii, Yàlla dégg na ko.';

  @override
  String prayersCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ñaan',
      one: '1 ñaan',
    );
    return '$_temp0';
  }

  @override
  String get seeHowItWent => 'Xool naka la demee';

  @override
  String get clearFromHome => 'Dindi ko ci Kër';

  @override
  String get pastCampaigns => 'Kampaañ yi weesu';

  @override
  String get noPastCampaigns =>
      'Kampaañ yi nga ñaanal dinañu feeñ fii bu ñu jeexee walla bu nga leen bàyyee.';

  @override
  String get showAsGrid => 'Wone ko ni kaaro';

  @override
  String get showAsCarousel => 'Wone ko benn-benn';

  @override
  String removeCampaignTitle(String name) {
    return 'Dakkal ñaan ngir $name?';
  }

  @override
  String get removeCampaignBody =>
      'Dinañu ko dindi ci sa Kër. Mën nga ko yokkaat saa su la neexee.';

  @override
  String lastPrayerTimeIntro(String name) {
    return 'Lii mooy sa waxtu ñaan bu mujj ngir $name.';
  }

  @override
  String removeCampaignPrayerTimes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dinañu far $count waxtu ñaan yi.',
      one: 'Dinañu far waxtu ñaan bi.',
    );
    return '$_temp0';
  }

  @override
  String get stopPraying => 'Dakkal ñaan';

  @override
  String get noPrayerTimesYet => 'Amagul waxtu ñaan';

  @override
  String get reminderCampaign => 'Kampaañ';

  @override
  String get sortEarliestFirst => 'Bu jëkk ci jëkk';

  @override
  String get sortByCampaign => 'Ci kampaañ';

  @override
  String get noCampaignsForPrayerTime =>
      'Tànnal ab kampaañ ngir bindu ci ab waxtu ñaan.';

  @override
  String reminderNotificationBodyForGroup(String name) {
    return 'Ubbil Prayer.Tools ngir ñaan ngir $name.';
  }

  @override
  String prayForNextGroup(String name) {
    return 'Ñaan ngir $name';
  }

  @override
  String get map => 'Kàrt';

  @override
  String get filters => 'Filtar yi';

  @override
  String get allLanguages => 'Làkk yépp';

  @override
  String get allStatuses => 'Nekkin yépp';

  @override
  String nSelected(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lu tànnu',
      one: '1 lu tànnu',
      zero: 'Tànnuñu dara',
    );
    return '$_temp0';
  }

  @override
  String get clear => 'Far';

  @override
  String get done => 'Jeex na';

  @override
  String get clearFilters => 'Far filtar yi';

  @override
  String get chooseDay => 'Tànnal ab bés';

  @override
  String dayNumber(int day) {
    return 'Bés $day';
  }

  @override
  String dayOfTotal(int day, int total) {
    return 'Bés $day ci $total';
  }

  @override
  String dayLocked(int day) {
    return 'Bés $day, ubbikuagul';
  }

  @override
  String dayPrayed(int day) {
    return 'Bés $day, ñaan nga';
  }

  @override
  String get startsTomorrow => 'Dina tàmbali ëllëg';

  @override
  String startsInDays(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Dina tàmbali ci $days bés',
    );
    return '$_temp0';
  }

  @override
  String get campaignNotStartedTitle => 'Kampaañ bii tàmbalagul';

  @override
  String campaignNotStartedTomorrow(String date) {
    return 'Dina tàmbali $date, ëllëg. Ñaanam bu jëkk dina nekk fii bés boobu.';
  }

  @override
  String campaignNotStartedBody(String date, num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'ci $days bés',
    );
    return 'Dina tàmbali $date, $_temp0. Ñaanam bu jëkk dina nekk fii bés boobu.';
  }

  @override
  String get campaignNotStartedBodyUndated =>
      'Ñaanam bu jëkk dina nekk fii bés bu muy tàmbali.';

  @override
  String get seeCampaignDetails => 'Xool kampaañ bi';

  @override
  String campaignEndedNote(String date) {
    return 'Kampaañ bii jeex na $date. Mën nga jàng ay ñaanam ba tey.';
  }

  @override
  String get campaignEndedNoteUndated =>
      'Kampaañ bii jeex na. Mën nga jàng ay ñaanam ba tey.';

  @override
  String get campaignFinishedNote =>
      'Ñaan nga bés bu nekk ci kampaañ bii. Mën nga leen jàngaat fii.';

  @override
  String get details => 'Leeral';

  @override
  String get landingTab => 'Kampaañ';

  @override
  String get aboutTab => 'Xibaar';

  @override
  String get campaignType => 'Xeet';

  @override
  String get allTypes => 'Xeet yépp';

  @override
  String get templateRamadan => 'Koor';

  @override
  String get templateCrisis => 'Musiba';

  @override
  String get templateOngoing => 'Di wéy';

  @override
  String get templateOther => 'Yeneen';

  @override
  String get stateUpcoming => 'Di ñëw';

  @override
  String get stateActive => 'Mi ngi xew leegi';

  @override
  String get stateEnded => 'Jeex na';

  @override
  String get campaignFinished => 'Mat na';

  @override
  String get campaignUnavailable => 'Amatul';

  @override
  String get removeCampaign => 'Dindi';

  @override
  String get prayerLanguage => 'Làkk';

  @override
  String get prayerLanguageHint =>
      'Làkk wi aplikasioŋ bi ak ay ñaanam di feeñe. Kampaañ boo tànnal làkkam, dina ko denc.';

  @override
  String get sameAsApp => 'Ni aplikasioŋ bi';

  @override
  String get sortBy => 'Toftale ci';

  @override
  String get sortStartingSoonest => 'Yi gën a gaaw tàmbali';

  @override
  String get sortFurthestFromGoal => 'Yi gën a sore jubluwaay bi';

  @override
  String get sortAlphabetical => 'A–Z';

  @override
  String startsOn(String date) {
    return 'Dina tàmbali $date';
  }

  @override
  String endedOn(String date) {
    return 'Jeex na $date';
  }

  @override
  String liveUntil(String date) {
    return 'Mi ngi xew leegi · ba $date';
  }

  @override
  String get liveNow => 'Mi ngi xew leegi';

  @override
  String get startAnyDay => 'Tàmbali ci bés boo bëgg';

  @override
  String progressPeople(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n nit dige nañu ñaan',
      one: '$n nit dige na ñaan',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleUpcoming(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n nit bindu nañu',
      one: '$n nit bindu na',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleEnded(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n nit ñaan nañu',
      one: '$n nit ñaan na',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleTarget(String n, String target) {
    return '$n ci $target nit dige nañu ñaan';
  }

  @override
  String progressPeopleTargetUpcoming(String n, String target) {
    return '$n ci $target nit bindu nañu';
  }

  @override
  String progressPeopleTargetEnded(String n, String target) {
    return '$n ci $target nit ñaan nañu';
  }

  @override
  String progressPrayerTime(String minutes, String target) {
    return '$minutes ci $target ci ñaan bés bu nekk';
  }

  @override
  String progressCoverage(String percent) {
    return '$percent% ci waxtu yi am nañu ñaan';
  }

  @override
  String weekNumber(String n) {
    return 'Ayu-bés $n';
  }

  @override
  String weekOfTotal(String n, String total) {
    return 'Ayu-bés $n ci $total';
  }

  @override
  String monthNumber(String n) {
    return 'Weer $n';
  }

  @override
  String monthOfTotal(String n, String total) {
    return 'Weer $n ci $total';
  }

  @override
  String daysLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Des na $n bés',
      one: 'Des na $n bés',
    );
    return '$_temp0';
  }

  @override
  String weeksLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Des na $n ayu-bés',
      one: 'Des na $n ayu-bés',
    );
    return '$_temp0';
  }

  @override
  String monthsLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Des na $n weer',
      one: 'Des na $n weer',
    );
    return '$_temp0';
  }

  @override
  String get lastDay => 'Bés bu mujj';

  @override
  String get lastWeek => 'Ayu-bés bu mujj';

  @override
  String get lastMonth => 'Weer wu mujj';

  @override
  String sinceDate(String date) {
    return 'Dale ko $date';
  }

  @override
  String peoplePrayingNow(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n nit di ñaan leegi',
      one: '$n nit di ñaan leegi',
    );
    return '$_temp0';
  }

  @override
  String get landingGoalTitle => 'Sunu yokkute';

  @override
  String get landingWhyTitle => 'Lu tax nuy ñaan';

  @override
  String get landingAboutTitle => 'Lu jëm ci kampaañ bii';

  @override
  String get landingAboutTitleRamadan => 'Lu jëm ci Koor';

  @override
  String get landingStoriesTitle => 'Seede yi';

  @override
  String get landingHowTitle => 'Naka la liggéeye';

  @override
  String get landingSignupTitle => 'Bindu ngir ñaan';

  @override
  String get landingSignupIntro => 'Tànnal ab waxtu ngir ñaan te jot fàttali.';

  @override
  String get landingTodayTitle => 'Ñaanu tey';

  @override
  String get continuePraying => 'Wéyal jàng te ñaan';

  @override
  String get landingShareTitle => 'Woo ñeneen ñu ñaan';

  @override
  String get landingShareBody =>
      'Ñaan dafay gëna yaatu bu xarit yi ñaanandoo. Séddoo kampaañ bii ak ku mën a ñaan ak yow.';

  @override
  String get landingContactTitle => 'Jokkoo ak nun';

  @override
  String get landingContactBody =>
      'Am nga laaj ci kampaañ bii, walla gis nga njuumte ci gindikaayu ñaan bi? Yónne nu ab bataaxal.';

  @override
  String get landingSideNow => 'Lu xew leegi itam';

  @override
  String get landingSideSoon => 'Lu ñëw';

  @override
  String get storyAnonymous => 'Ku amul tur';

  @override
  String signedUpSince(num count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nit bindu nañu dale ko $date',
      one: '1 nit bindu na dale ko $date',
    );
    return '$_temp0';
  }

  @override
  String get aboutTogetherTitle => 'Lu tax nuy ñaanandoo';

  @override
  String get aboutPrayerToolsTitle => 'Lu tax Prayer.Tools';

  @override
  String get aboutPrayerToolsBody =>
      'Prayer.Tools am na ngir def ay taalibe ci ñaan. Ñaan dafay soppi nit ñi ak bérab yi nuy ñaanal, te dafay soppi nun itam bu nuy ñaan. Defar nanu kampaañu ñaan ngir ku yor ci xolam ab xeet, ab bérab walla ab xew-xew mën a dajale ñeneen ñu ñaan, te dimbali leen ñu ñaan ci anam gu topp Kàddug Yàlla te am pexe.\n\nPrayer.Tools ci neen la ngir kampaañ bu nekk. Mi ngi dox ci koomu asamaan: nit ñi dañuy joxe seen jot, seen xam-xam ak seen xaalis ngir ñeneen mën a jëfandikoo jumtukaay yii ci neen, ni nun itam nu ko jote ci neen (Macë 10:8). Su jumtukaay yii di la dimbali ci ñaan, mën nga ci bokk ci joxe.';

  @override
  String get betweenThanks => 'Jërëjëf ci sa ñaan';

  @override
  String get betweenEnded => 'Kampaañ bii jeex na.';

  @override
  String get betweenCtaDefault => 'Wéy';

  @override
  String betweenKeepPraying(String campaign) {
    return 'Wéyal ñaan ak $campaign';
  }

  @override
  String betweenStillPraying(String campaign) {
    return 'Yaa ngi ñaan ba tey ak $campaign.';
  }

  @override
  String get betweenGuide => 'Jàng gindikaayu ñaan bi';

  @override
  String get betweenResults => 'Njeexital yu mujj yi';

  @override
  String betweenAgainTitle(String campaign) {
    return '$campaign tàmbaliwaat na';
  }

  @override
  String get betweenNotifyTitle => 'Yëgal ma bu kampaañ bii tàmbaliwaatee';

  @override
  String get betweenNotifyButton => 'Yëgal ma';

  @override
  String get notifyAsked =>
      'Dinanu yónnee yégle ci telefon bii bu kàmpaañ bi amaatee.';

  @override
  String get notifyAskedEmail =>
      'Dinanu la yónnee yégle ak imeel bu kàmpaañ bi amaatee.';

  @override
  String get notifyAddEmail => 'Yónnee ma imeel itam';

  @override
  String notifyEmailNote(String email, String site) {
    return 'Dinanu bind itam $email, te $site mën na la yónnee ay xibaaram.';
  }

  @override
  String notifyEmailIntro(String site) {
    return 'Dinanu la bind bu kàmpaañ bii amaatee, te $site mën na la yónnee ay xibaaram. Sa imeel dina la dugal itam, ngir say kàmpaañ ak say ñaan des.';
  }

  @override
  String get notifyOffline =>
      'Mënuñu yónnee sa laaj. Seetal sa konneksioŋ te jéemaat.';

  @override
  String get notifyFailed => 'Mënuñu yónnee sa laaj. Jéemaatal ci kanam.';

  @override
  String get openCampaign => 'Xam lu ëpp';

  @override
  String get feedback => 'Sa xalaat';

  @override
  String get sendFeedback => 'Yónne sa xalaat';

  @override
  String get feedbackIntro =>
      'Gis nga ab jafe-jafe walla am nga ab xalaat? Wax ko ekipu Prayer.Tools.';

  @override
  String get feedbackProblem => 'Jafe-jafe';

  @override
  String get feedbackIdea => 'Xalaat';

  @override
  String get feedbackProblemLabel => 'Lan moo baaxul?';

  @override
  String get feedbackIdeaLabel => 'Lan mooy sa xalaat?';

  @override
  String get feedbackYourName => 'Sa tur';

  @override
  String get feedbackYourEmail => 'Sa email (bu la neexee)';

  @override
  String get feedbackEmailHint => 'Ngir nu mën la tontu';

  @override
  String get feedbackSend => 'Yónne';

  @override
  String get feedbackScreenshot => 'Nataalu xët wii';

  @override
  String get feedbackIncludeScreenshot => 'Boole ci ab nataalu xët';

  @override
  String get feedbackScreenshotHint => 'Bu xët wi nga nekkoon';

  @override
  String get feedbackDetailsIncluded =>
      'Wersioŋu sa aplikasioŋ, xeetu sa telefon ak xët wi nga nekkoon dinañu leen boole ci, ngir dimbali nu nu xool ko.';

  @override
  String get feedbackSent => 'Jërëjëf! Yónne nañu sa xalaat.';

  @override
  String get feedbackOffline =>
      'Mënunu yónne sa xalaat. Seetal sa internet te jéemaat.';

  @override
  String get feedbackTooMany =>
      'Yónne nga lu bare ci diir bu gàtt. Xaaral ab minit te jéemaat.';

  @override
  String get feedbackInvalidEmail => 'Seetal sa adrees email.';

  @override
  String get feedbackFailed => 'Mënunu yónne sa xalaat. Jéemaatal ci kanam.';

  @override
  String prayedMinutes(int minutes) {
    return '$minutes minit';
  }

  @override
  String prayedHours(int hours) {
    return '$hours waxtu';
  }

  @override
  String prayedHoursMinutes(int hours, int minutes) {
    return '$hours waxtu $minutes minit';
  }

  @override
  String get landingHowStep1 => 'Bindu ngir ñaan';

  @override
  String get landingHowStep2 => 'Jot ay fàttali';

  @override
  String get landingHowStep3 => 'Jagleel ab diir ci ñaan';

  @override
  String get landingHowStep4 => 'Gis Yàlla bu ngay ñaan';

  @override
  String get reportCampaign => 'Yégle kampaañ bii';

  @override
  String reportIntro(String name) {
    return 'Waxal ekipu Prayer.Tools li baaxul ci $name. Dinañu ko seet.';
  }

  @override
  String get reportReason => 'Lu tax nga koy yëgle?';

  @override
  String get reportNotPrayer => 'Du ab kampaañu ñaan bu dëgg';

  @override
  String get reportHarmful => 'Lu ñaaw walla lu yàq';

  @override
  String get reportSpam => 'Spam walla njuuj';

  @override
  String get reportOther => 'Leneen';

  @override
  String get reportNote => 'Am na leneen lu nu wara xam? (bu la neexee)';

  @override
  String get reportNoteRequired => 'Lan moo baaxul?';

  @override
  String get reportSend => 'Yónne yégle bi';

  @override
  String get reportSent => 'Jërëjëf. Yónne nañu sa yégle.';

  @override
  String get reportOffline =>
      'Mënunu yónne sa yégle. Seetal sa internet te jéemaat.';

  @override
  String get reportFailed => 'Mënunu yónne sa yégle. Jéemaatal ci kanam.';

  @override
  String get giveToPrayerTools => 'Joxe ngir Prayer.Tools';

  @override
  String get privacyPolicy => 'Politigu sutura';

  @override
  String get couldNotOpenLink =>
      'Mënunu ubbi xët wi. Seetal sa internet te jéemaat.';

  @override
  String get signOut => 'Génn';

  @override
  String signOutConfirm(String email) {
    return 'Génn ci $email?\n\nSa kampaañ yi, sa waxtu ñaan yi ak sa ñaan yi dinañu des ci sa kont. Telefon bii dina tàmbaliwaat ca njëlbéen ga, te fàttaliku yi dinañu taxaw ba nga duggaat.';
  }

  @override
  String get signOutOffline =>
      'Mënunu la génne. Seetal sa internet te jéemaat, ngir dara lu xaar a yónnee bañ a réer.';

  @override
  String get signOutFailed => 'Mënunu la génne. Jéemaatal ci kanam.';

  @override
  String get downloadMyData => 'Jël sama xibaar yi';

  @override
  String get downloadMyDataFailed =>
      'Mënunu ñu yeb sa njoxe yi. Seetal sa connexion te jéemaat.';

  @override
  String get deleteMyAccount => 'Far sama compte';

  @override
  String get deleteAccountConfirmTitle => 'Ndax nga bëgg far sa compte?';

  @override
  String get deleteAccountConfirmBody =>
      'Lii dina far sa tur, sa email ak say fàttali ci kampaañ yépp. Ñaan yi nga def dinañu leen wéy di waññ ci limu kampaañ bu nekk, waaye duñu leen lëkkale ak yaw. Mënunu ko dellu.';

  @override
  String deleteAccountKeepsChampion(String sites) {
    return 'Sa compte dina des ndax yaa yore kampaañ $sites.';
  }

  @override
  String get deleteAccountKeepsAdmin =>
      'Sa compte dina des ndax danga koy jëfandikoo itam ngir dugg ci appli admin bu Prayer.Tools.';

  @override
  String get deleteAccountFailed =>
      'Mënunu ñu far sa compte. Seetal sa connexion te jéemaat.';

  @override
  String get accountDeleted => 'Say xibaar far nañu leen.';

  @override
  String get accountDeletedKeptOperator =>
      'Say xibaar far nañu leen. Sa kont des na ndax yaa di doxalkatu Prayer.Tools.';

  @override
  String get accountDeletedKeptTeam =>
      'Say xibaar far nañu leen. Sa kont des na ndax bokk nga ci ekipu ab kampaañ. Mën nga ko far ci xëtu sa kont ci aplikasioŋu saytu bi.';

  @override
  String get accountDeletedKeptAdminSignIn =>
      'Say xibaar far nañu leen. Sa kont des na ndax dangay dugg ak moom ci aplikasioŋu saytu bi, ak ab baatu jàll walla Apple. Mën nga ko far ci xëtu sa kont ci aplikasioŋu saytu bi.';

  @override
  String get accountDeletedKeptRecords =>
      'Say xibaar far nañu leen. Sa kont des na ndax ay mbind yoo def ci ekipu ab kampaañ ñoo ngi koy jëfandikoo ba tey.';

  @override
  String timeThereAndHere(String time, String place, String localTime) {
    return '$time ci $place · $localTime fii';
  }

  @override
  String get prayerTimesEnded => 'Sa waxtu ñaan yi jeex nañu';

  @override
  String get signUpForMore => 'Bindu ci yeneen waxtu ñaan';

  @override
  String get leaveThisCampaign => 'Bàyyi kampaañ bii';

  @override
  String renewTitle(String name) {
    return 'Ndax dangay wéy di ñaan ngir $name?';
  }

  @override
  String get renewBody =>
      'Sa waxtu ñaan yi jeex nañu. Bindu ci yeneen ngir wéy di ñaan, walla bàyyi kampaañ bi. Li nga ñaan dina des ci sa kampaañ yi weesu.';

  @override
  String get renewNotificationBody =>
      'Sa waxtu ñaan yi jeex nañu. Bindu ci yeneen, walla bàyyi kampaañ bi.';

  @override
  String leftCampaign(String name) {
    return 'Bàyyi nga $name.';
  }

  @override
  String get switchCampaign => 'Tànnal ab kampaañ boo ñaanal';

  @override
  String sharePromptBody(String name) {
    return 'Jërëjëf ci sa ñaan ngir $name. Kan moo mën a ñaan ak yow? Woo leen ñu ànd ak yow.';
  }

  @override
  String get statsTitle => 'Ñaan yi ba leegi';

  @override
  String get statsPeople => 'Ñi dige ñaan';

  @override
  String get statsSignedUpTotal => 'Ñi bindu dale ko ca njàlbéen';

  @override
  String get statsCommitments => 'Waxtu ñaan';

  @override
  String get statsPrayers => 'Ñaan';

  @override
  String get statsMinutes => 'Diir ñaan';

  @override
  String get statsTimeCommitted => 'Diir bi ñu dige';

  @override
  String get statsGroupPrayers => 'Ñaan ci mbooloo';

  @override
  String get statsPrayingNow => 'Ñiy ñaan leegi';

  @override
  String get storyTitle => 'Wax ab seede walla sa xalaat';

  @override
  String storyIntro(String site) {
    return 'Ndax Yàlla tontu na ab ñaan, walla am na lu xew loo bëgg a wax? Wax ko ekip bi yor $site.';
  }

  @override
  String get storyLabel => 'Sa seede';

  @override
  String get storyPermissions => 'Naka lañu mën a jëfandikoo sa seede?';

  @override
  String get storyMayPublish => 'Kampaañ bii mën na siiwal seede bii';

  @override
  String get storyMayPlatform =>
      'Prayer.Tools mën na jëfandikoo seede bii ci ay xibaaram';

  @override
  String get storyNameChoice => 'Bu ñu ko séddoo';

  @override
  String get storyKeepAnonymous => 'Bul wone sama tur';

  @override
  String get storyUseName => 'Jëfandikoo sama tur';

  @override
  String get storySend => 'Yónne seede bi';

  @override
  String get storyDone => 'Jërëjëf ci li nga séddoo sa seede!';

  @override
  String contactIntro(String site) {
    return 'Bindal ekip bi yor $site. Dinañu la tontu ci email.';
  }

  @override
  String get contactMessage => 'Bataaxal';

  @override
  String get contactSend => 'Yónne bataaxal bi';

  @override
  String get contactDone =>
      'Jërëjëf! Sa bataaxal yónne nañu ko. Ekip bi dina la tontu ci email.';

  @override
  String get signupContactInfo => 'Xibaar ngir jokkoo';

  @override
  String get signupFirstName => 'Tur';

  @override
  String get signupWithApple => 'Bindu ak Apple';

  @override
  String get signupWithGoogle => 'Bindu ak Google';

  @override
  String get signupConsentTitle => 'Nanu wéy di jokkoo (bu la neexee)';

  @override
  String consentSiteUpdates(String site) {
    return 'Yónne ma xibaar yu $site';
  }

  @override
  String get consentPlatformNews =>
      'Jot xibaar yu Prayer.Tools, ak ay bataaxal yu GospelAmbition.org';

  @override
  String get requiredQuestions => 'Tontul laaj yi nga war a tontu.';

  @override
  String get questionRequired => 'War nga ko tontu';

  @override
  String get chooseOption => 'Tànnal…';

  @override
  String get optionalHint => 'Bu la neexee';

  @override
  String get commitmentTitle => 'Dige ñaan';

  @override
  String get whenWillYouPray => 'Kañ ngay ñaan?';

  @override
  String get howLongWillYouPray => 'Ñaata diir ngay ñaan?';

  @override
  String get howOften => 'Ñaata yoon?';

  @override
  String get dailyOption => 'Bés bu nekk';

  @override
  String get datesOption => 'Tànn ay bés ak ay waxtu';

  @override
  String stepOf(String step, String total) {
    return 'Jéego $step ci $total';
  }

  @override
  String get pickSlots => 'Tànn ay bés ci arminaatu ñaan bi';

  @override
  String get pickTime => 'Waxtu';

  @override
  String get pickDate => 'Bés';

  @override
  String get timeOfDay => 'Waxtu ci bés bi';

  @override
  String get overnight => 'Guddi';

  @override
  String get morning => 'Suba';

  @override
  String get afternoon => 'Bëccëg';

  @override
  String get evening => 'Ngoon';

  @override
  String get slotOpen => 'Soxla na kenn';

  @override
  String get slotCovered => 'Am na ñaan';

  @override
  String get slotSelected => 'Sa tànn';

  @override
  String get slotCountKey => 'Ñi bindu';

  @override
  String get noUpcomingTimes => 'Amul benn waxtu ñaan bu ñëw.';

  @override
  String get pickedTimes => 'Waxtu yi nga tànn ci arminaat bi';

  @override
  String get prayerSchedule => 'Say waxtu ñaan';

  @override
  String timesShownIn(String tz) {
    return 'Waxtu yi ñu wone ci $tz';
  }

  @override
  String peopleInSlot(String n) {
    return '$n nit di ñaan';
  }

  @override
  String get todayLabel => 'tey';

  @override
  String get statsTab => 'Limat yi';

  @override
  String get seeTheStats => 'Gis limat yi';

  @override
  String get shareYourStory => 'Séddool sa jaar-jaar';

  @override
  String reportSignedInEmail(String email) {
    return 'Su nu waree tontu, dinanu bind $email.';
  }

  @override
  String get reportConfidential =>
      'Ekib Prayer.Tools rekk mooy gis sa kàddu ak sa adresu email. Ñi taxawal kàmpaañ bi duñu ko gis. Su nu jëfandikoo kàddu yi ci leneen, dinanu jëkk dindi say leeral.';

  @override
  String get signUpWithEmail => 'Bindu ak email';

  @override
  String get signupStepBody =>
      'Bindul ngir denc say kàmpaañ ci telefon yépp te jot xibaar yu jóge ci ekib bi. Mën nga tëb lii itam.';

  @override
  String get campaignUnsubscribed => 'Génn nga ci abonnemaa bi';

  @override
  String get rejoinCampaign => 'Tàmbaliwaat';

  @override
  String get prayerTimePaused => 'Taxaw na';

  @override
  String get pausePrayerTime => 'Taxawal waxtu ñaan bii';

  @override
  String get resumePrayerTime => 'Delloo waxtu ñaan bii';

  @override
  String get stopPrayerTime => 'Dakkal waxtu ñaan bii';

  @override
  String get prayerTimePausedNote =>
      'Taxaw na: dootoo am fàttali ci telefon bii walla ci imeel ba ngay ko delloo.';

  @override
  String get phoneRemindersOn => 'Fàttali ci telefon bii: taal na';

  @override
  String get phoneRemindersOff => 'Fàttali ci telefon bii: fey na';

  @override
  String get emailRemindersOn => 'Fàttali ci imeel: taal na';

  @override
  String get emailRemindersOff => 'Fàttali ci imeel: fey na';

  @override
  String get changeNotifications => 'Soppi yëgle yi';

  @override
  String get appNotificationsOff =>
      'Yëgle yi fey nañu ci aplikasioŋ bii, kon sa fàttaliy ñaan duñu feeñ.';

  @override
  String get turnOn => 'Taal';

  @override
  String get notificationsOnThisPhone => 'Yëgle yi ci telefon bii';

  @override
  String get prayerRemindersOnThisPhone => 'Fàttaliy ñaan ak bataaxal';

  @override
  String get prayerRemindersOnThisPhoneHelp =>
      'Fàttali ci sa waxtuy ñaan, ak bataaxal yu kampaañ yi ngay topp. Ngir dakkal fàttaliy benn waxtu ñaan, taxawal ko.';

  @override
  String get campaignEmailsHeading => 'Ban kampaañ ñoo lay yónnee imeel';

  @override
  String get campaignEmailsAll => 'Kampaañ yépp';

  @override
  String get campaignEmailsNone =>
      'Bu nga toppee benn kampaañ, man ngaa tànn fii ndax dina la yónnee imeel.';

  @override
  String get campaignEmailsAddEmail =>
      'Duggal ak sa adrees imeel ngir jot fàttaliy ñaan ci imeel itam.';

  @override
  String get addToCalendar => 'Yokk ci arminaat bi';

  @override
  String get calendarUnavailable => 'Mënuñu ubbi sa arminaat.';

  @override
  String get nameSaved => 'Denc nañu sa tur.';

  @override
  String get changeEmail => 'Soppi email';

  @override
  String get newEmailAddress => 'Adresu email bu bees';

  @override
  String changeEmailConfirmFirst(String email) {
    return 'Jëkkal a dëggal ne yow la: dugalal kod 6 siifar bi nu yónnee $email.';
  }

  @override
  String emailChanged(String email) {
    return 'Sa email léegi mooy $email.';
  }

  @override
  String get accountEmailInAdmin =>
      'Imeel bu kont bii, ci aplikaasioŋ admin bi lañu koy soppee.';

  @override
  String get openMyPrayerOnWeb => 'Ubbi “Samay ñaan” ci web bi';

  @override
  String get couldNotSend => 'Mënuñu ko yónnee. Jéemaatal ci kanam.';

  @override
  String get couldNotSendOffline =>
      'Mënuñu ko yónnee. Seetal sa lëkkaloo te jéemaat.';

  @override
  String get couldNotLoadTimes =>
      'Mënuñu yeb waxtu ñaan yi. Seetal sa lëkkaloo te jéemaat.';

  @override
  String get signedUpTitle => 'Bindu nga';

  @override
  String get signedUpThanks => 'Jërëjëf ci li nga ñaanandoo ak nun!';

  @override
  String calendarFromPrayerTimes(String screen) {
    return 'Ngir yokk bis ci sa arminaat, ubbil ko ci “$screen”.';
  }
}
