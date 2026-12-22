// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_strings.dart';

// ignore_for_file: type=lint

/// The translations for Telugu (`te`).
class AppStringsTe extends AppStrings {
  AppStringsTe([String locale = 'te']) : super(locale);

  @override
  String get appName => 'Prayer.Tools';

  @override
  String get home => 'హోమ్';

  @override
  String get pray => 'ప్రార్థించండి';

  @override
  String get campaigns => 'క్యాంపెయిన్‌లు';

  @override
  String nCampaigns(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count క్యాంపెయిన్‌లు',
      one: '1 క్యాంపెయిన్',
      zero: 'క్యాంపెయిన్‌లు లేవు',
    );
    return '$_temp0';
  }

  @override
  String get searchCampaigns => 'క్యాంపెయిన్‌లను వెతకండి';

  @override
  String get prayerTimes => 'ప్రార్థనా సమయాలు';

  @override
  String get yourPrayerTimes => 'మీ ప్రార్థనా సమయాలు';

  @override
  String get settings => 'సెట్టింగ్‌లు';

  @override
  String get accountSection => 'ఎకౌంటు';

  @override
  String get signInIntro =>
      'మీ క్యాంపెయిన్‌లు, ప్రార్థనలు ప్రతి ఫోన్‌లో, prayer.tools లో ఉండేలా సైన్ ఇన్ చేయండి.';

  @override
  String get signInWithGoogle => 'Google తో సైన్ ఇన్ చేయండి';

  @override
  String get signInWithApple => 'Apple తో సైన్ ఇన్ చేయండి';

  @override
  String get signInWithEmail => 'ఇమెయిల్‌తో సైన్ ఇన్ చేయండి';

  @override
  String get signIn => 'సైన్ ఇన్ చేయండి';

  @override
  String get emailAddress => 'ఇమెయిల్ చిరునామా';

  @override
  String get emailSendCode => 'నాకు కోడ్ పంపండి';

  @override
  String emailCodeSent(String email) {
    return '$emailకు 6 అంకెల కోడ్ పంపాము. దాన్ని ఇక్కడ నమోదు చేయండి.';
  }

  @override
  String get emailCodeLabel => '6 అంకెల కోడ్';

  @override
  String get emailCodeWrong =>
      'ఆ కోడ్ తప్పు లేదా దాని గడువు ముగిసింది. సరిచూడండి లేదా కొత్తది అడగండి.';

  @override
  String get emailCodeTooMany =>
      'చాలా ప్రయత్నాలు జరిగాయి. కాసేపు ఆగి మళ్ళీ ప్రయత్నించండి.';

  @override
  String emailCodeTooManyWait(String wait) {
    return 'చాలా ప్రయత్నాలు జరిగాయి. మళ్ళీ ప్రయత్నించడానికి మిగిలిన సమయం: $wait.';
  }

  @override
  String get emailResendCode => 'కొత్త కోడ్ పంపండి';

  @override
  String emailResendCodeIn(String time) {
    return 'కొత్త కోడ్ పంపండి ($time)';
  }

  @override
  String get emailUseAnother => 'వేరే ఇమెయిల్ వాడండి';

  @override
  String get signInNamedNote =>
      'మీరు ఫాలో అయ్యే క్యాంపెయిన్‌లు మీ పేరు, ఈమెయిల్ చూస్తాయి.';

  @override
  String signedInAs(String email) {
    return '$email గా సైన్ ఇన్ అయ్యారు';
  }

  @override
  String get signInFailed => 'సైన్ ఇన్ కాలేదు. దయచేసి మళ్ళీ ప్రయత్నించండి.';

  @override
  String get signInOffline =>
      'సైన్ ఇన్ చేయలేకపోయాము. మీ కనెక్షన్ చూసి మళ్ళీ ప్రయత్నించండి.';

  @override
  String get signInConfirmOnWeb =>
      'ఈ ఖాతాను ముందుగా వెబ్‌సైట్‌లో నిర్ధారించాలి. అక్కడ అదే Google లేదా Apple లాగిన్‌తో సైన్ ఇన్ చేసి, తర్వాత ఇక్కడ మళ్ళీ ప్రయత్నించండి.';

  @override
  String get combinedTimesIntro =>
      'మీరు రోజుకొకటిగా ప్రార్థించే ప్రచారానికి వెబ్‌సైట్‌లో వేరే ప్రార్థన సమయం ఉండేది. అందులో ప్రతి ఒక్కరికీ ఒకే సమయం, కాబట్టి మీరు ఎక్కువ ముందుకు వెళ్లిన సమయాన్ని ఉంచాము.';

  @override
  String combinedTimeLine(String campaign, String time) {
    return '$campaign: ఇప్పుడు మీరు $timeకి ప్రార్థిస్తారు';
  }

  @override
  String get combinedTimesChange => 'సమయం మార్చండి';

  @override
  String get openWebsite => 'వెబ్‌సైట్ తెరవండి';

  @override
  String get language => 'భాష';

  @override
  String get retry => 'మళ్ళీ ప్రయత్నించండి';

  @override
  String get couldNotLoadCampaignsMessage =>
      'క్యాంపెయిన్‌లను లోడ్ చేయలేకపోయాము.';

  @override
  String get selectCampaign => 'ఒక క్యాంపెయిన్‌ను ఎంచుకోండి';

  @override
  String get deselect => 'ఎంపిక తీసివేయండి';

  @override
  String get campaign => 'క్యాంపెయిన్';

  @override
  String get couldNotLoadCampaignDetailsMessage =>
      'క్యాంపెయిన్ వివరాలను లోడ్ చేయలేకపోయాము.';

  @override
  String get share => 'పంచుకోండి';

  @override
  String get search => 'వెతకండి';

  @override
  String get appearance => 'రూపం';

  @override
  String get themeSystem => 'సిస్టమ్';

  @override
  String get themeLight => 'లైట్';

  @override
  String get themeDark => 'డార్క్';

  @override
  String get campaignsTab => 'క్యాంపెయిన్‌లు';

  @override
  String get pauseAndPray => 'ఆగి ప్రార్థించండి';

  @override
  String get select => 'ఎంచుకోండి';

  @override
  String get selected => 'ఎంచుకోబడింది';

  @override
  String get yes => 'అవును';

  @override
  String get no => 'కాదు';

  @override
  String get partial => 'కొంత';

  @override
  String get status => 'స్థితి';

  @override
  String get amen => 'ఆమెన్';

  @override
  String get timerStart => 'ప్రార్థనా టైమర్ ప్రారంభించండి';

  @override
  String get timerPause => 'ప్రార్థనా టైమర్‌ను ఆపండి';

  @override
  String get timerRestart => 'ప్రార్థనా టైమర్‌ను మళ్లీ ప్రారంభించండి';

  @override
  String get timerLength => 'ఎంతసేపు ప్రార్థించాలో ఎంచుకోండి';

  @override
  String get timerDone => 'పూర్తయింది';

  @override
  String timerMin(int n) {
    return '$n నిమి';
  }

  @override
  String get timerSound => 'సమయం ముగిసినప్పుడు శబ్దం';

  @override
  String get timerNotificationBody => 'మీ ప్రార్థన సమయం ముగిసింది.';

  @override
  String get groupQuestion => 'సమూహముగా ప్రార్థిస్తున్నారా?';

  @override
  String get groupTellUs => 'ఎంతమందో మాకు తెలియజేయండి';

  @override
  String get groupCount => 'ఎంతమంది కలిసి ప్రార్థించారు (మీతో కలిపి)?';

  @override
  String get groupSubmit => 'పంపండి';

  @override
  String get groupThanks => 'కృతజ్ఞతలు! మీ సమూహ ప్రార్థనలు లెక్కించబడ్డాయి.';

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

    return '$minString నుండి $maxString వరకు ఒక సంఖ్యను నమోదు చేయండి.';
  }

  @override
  String get noCampaignSelected =>
      'ప్రార్థించడం మొదలుపెట్టడానికి ఒక క్యాంపెయిన్‌ను ఎంచుకోండి.';

  @override
  String get couldNotLoadPrayerContent =>
      'ప్రార్థనా విషయాన్ని లోడ్ చేయలేకపోయాము.';

  @override
  String get noPrayerContentAvailable => 'ఈ రోజుకు ప్రార్థన లేదు.';

  @override
  String get prayerThankYouTitle => 'ప్రార్థించినందుకు కృతజ్ఞతలు';

  @override
  String get prayedToday => 'ఈ రోజు ప్రార్థించారు';

  @override
  String get pictureCreditLabel => 'ఫోటో సౌజన్యం';

  @override
  String get clearSearchLabel => 'వెతుకులాట క్లియర్ చేయండి';

  @override
  String get forwardLabel => 'ముందుకు';

  @override
  String get prayerRecordedAnnouncement => 'ప్రార్థన నమోదైంది';

  @override
  String prayingWithYou(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ఇప్పుడు $count మంది ప్రార్థిస్తున్నారు',
    );
    return '$_temp0';
  }

  @override
  String get newPrayerTime => 'కొత్త ప్రార్థనా సమయం';

  @override
  String get editPrayerTime => 'ప్రార్థనా సమయాన్ని మార్చండి';

  @override
  String signUpToPray(String name) {
    return '$name కోసం మీరు ఎప్పుడు ప్రార్థిస్తారు?';
  }

  @override
  String prayerTimeNumber(int n) {
    return 'ప్రార్థనా సమయం $n';
  }

  @override
  String get addAnotherTime => 'మరొక సమయాన్ని జోడించండి';

  @override
  String get removeThisTime => 'ఈ సమయాన్ని తొలగించండి';

  @override
  String get timezone => 'టైం జోన్';

  @override
  String get save => 'సేవ్ చేయండి';

  @override
  String get time => 'సమయం';

  @override
  String get daysOfWeek => 'వారంలో రోజులు';

  @override
  String get everyDay => 'ప్రతి రోజు';

  @override
  String get noDaysSelected => 'ఏ రోజూ ఎంచుకోలేదు';

  @override
  String get changeNotSaved =>
      'ఒక మార్పు Prayer.Tools లో సేవ్ కాలేదు, కాబట్టి అది వెనక్కి తీసుకోబడింది.';

  @override
  String get prayerTimeNotSavedEnded =>
      'ఈ క్యాంపెయిన్ ముగిసింది, కాబట్టి ప్రార్థనా సమయం సేవ్ కాలేదు.';

  @override
  String get prayerTimeNotSavedLimit =>
      'ఒక క్యాంపెయిన్‌లో గరిష్ఠంగా 24 ప్రార్థనా సమయాలు ఉండవచ్చు, కాబట్టి ఈ సమయం సేవ్ కాలేదు.';

  @override
  String get prayerTimeLimitReached =>
      'ఈ క్యాంపెయిన్‌లో 24 ప్రార్థనా సమయాలు ఉన్నాయి, ఇదే గరిష్ఠం.';

  @override
  String get prayerTimeSaved => 'ప్రార్థనా సమయం సేవ్ అయింది.';

  @override
  String monthlyOnDay(int day) {
    String _temp0 = intl.Intl.pluralLogic(
      day,
      locale: localeName,
      other: 'ప్రతి నెల $dayవ తేదీ',
      one: 'ప్రతి నెల 1వ తేదీ',
    );
    return '$_temp0';
  }

  @override
  String monthlyOnWeekday(String weekday) {
    return 'ప్రతి నెల మొదటి $weekday';
  }

  @override
  String get onChosenDates => 'ఎంచుకున్న తేదీలలో';

  @override
  String get dayOfMonth => 'నెలలో తేదీ';

  @override
  String get prayerLength => 'ఎంతసేపు';

  @override
  String minutesLabel(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes నిమిషాలు',
      one: '1 నిమిషం',
    );
    return '$_temp0';
  }

  @override
  String get reminderNotificationTitle => 'ప్రార్థించే సమయం';

  @override
  String get reminderNotificationBody =>
      'నేటి ప్రార్థన మొదలుపెట్టడానికి Prayer.Tools తెరవండి.';

  @override
  String get notifications => 'నోటిఫికేషన్లు';

  @override
  String get notificationsDisabledStatus =>
      'నోటిఫికేషన్లు ఆఫ్ చేయబడ్డాయి, కాబట్టి మీ ప్రార్థనా రిమైండర్లు కనిపించవు.';

  @override
  String get notificationsHowToEnable =>
      'సెట్టింగ్‌లు తెరవడానికి కింద నొక్కండి, తర్వాత Prayer.Tools కి నోటిఫికేషన్లను అనుమతించండి.';

  @override
  String get exactAlarmsDisabledStatus =>
      'Prayer.Tools కి ఖచ్చితమైన అలారాలు అనుమతించబడలేదు, కాబట్టి మీ ప్రార్థనా రిమైండర్లు కొన్ని నిమిషాలు ఆలస్యంగా రావచ్చు.';

  @override
  String get allowExactAlarms => 'ఖచ్చితమైన అలారాలను అనుమతించండి';

  @override
  String get exactAlarmsPromptBody =>
      'మీ ప్రార్థనా రిమైండర్లు సరిగ్గా సమయానికి రావడానికి, Prayer.Tools ఖచ్చితమైన అలారాలు వాడటానికి అనుమతించండి.';

  @override
  String get allow => 'అనుమతించండి';

  @override
  String get notNow => 'ఇప్పుడు కాదు';

  @override
  String get enableNotifications => 'నోటిఫికేషన్లు ఆన్ చేయండి';

  @override
  String get openSettings => 'సెట్టింగ్‌లు తెరవండి';

  @override
  String get wizardWelcomeTitle => 'Prayer.Tools కి స్వాగతం';

  @override
  String get wizardWelcomeBody =>
      'ప్రాంతాల కోసం, ప్రజల కోసం జరిగే ప్రార్థనా క్యాంపెయిన్‌లలో చేరడానికి Prayer.Tools మీకు సహాయం చేస్తుంది. ఒక క్యాంపెయిన్‌ను, ప్రార్థించే సమయాన్ని ఎంచుకోవడానికి మేము సహాయం చేస్తాము.';

  @override
  String get wizardGetStarted => 'ప్రారంభించండి';

  @override
  String get wizardChooseCampaignTitle => 'ఒక క్యాంపెయిన్‌ను ఎంచుకోండి';

  @override
  String wizardConfirmCampaignTitle(String name) {
    return '$name కోసం ప్రార్థిస్తారా?';
  }

  @override
  String get wizardConfirmCampaignBody =>
      'ఈ క్యాంపెయిన్ ప్రార్థనలను మీకు చూపిస్తాము. తర్వాత, మీరు ఎప్పుడు ప్రార్థిస్తారో ఎంచుకోండి. దీనిని తర్వాత మార్చుకోవచ్చు.';

  @override
  String get wizardPrayerTimeTitle => 'ప్రార్థించడానికి ఒక సమయాన్ని ఎంచుకోండి';

  @override
  String wizardPrayerTimeBody(String name) {
    return '$name కోసం మీరు ఎప్పుడు ప్రార్థిస్తారు? ఈ ఫోన్‌లో మీకు గుర్తు చేయగలము.';
  }

  @override
  String get back => 'వెనుకకు';

  @override
  String get continueLabel => 'కొనసాగించండి';

  @override
  String get skip => 'దాటవేయండి';

  @override
  String get enableNotificationsPromptBody =>
      'ఈ అప్‌డేట్‌లను మీ ఫోన్‌లో కూడా పొందడానికి నోటిఫికేషన్లు ఆన్ చేయండి.';

  @override
  String get enableNotificationsButton => 'నోటిఫికేషన్లు ఆన్ చేయండి';

  @override
  String get signUp => 'సైన్ అప్';

  @override
  String shareMessage(String name) {
    return '$name కోసం నాతో కలిసి ప్రార్థించండి — Prayer.Tools యాప్ పొందండి:';
  }

  @override
  String get shareLink => 'లింక్ పంచుకోండి';

  @override
  String scanToPray(String name) {
    return 'యాప్ పొంది $name కోసం ప్రార్థించడానికి స్కాన్ చేయండి';
  }

  @override
  String appVersion(String version) {
    return 'వెర్షన్ $version';
  }

  @override
  String get previousDay => 'మునుపటి రోజు';

  @override
  String get nextDay => 'తరువాతి రోజు';

  @override
  String get pressBackAgainToExit => 'బయటకు వెళ్లడానికి మళ్ళీ వెనుకకు నొక్కండి';

  @override
  String get cancel => 'రద్దు చేయండి';

  @override
  String get chooseCampaign => 'ఒక క్యాంపెయిన్‌ను ఎంచుకోండి';

  @override
  String get addAnotherCampaign => 'మరొక క్యాంపెయిన్‌ను జోడించండి';

  @override
  String get moreActions => 'మరిన్ని ఎంపికలు';

  @override
  String campaignEndedTitle(String name) {
    return '$name ముగిసింది';
  }

  @override
  String get campaignEndedThanks =>
      'ప్రార్థించినందుకు కృతజ్ఞతలు. ఈ క్యాంపెయిన్ కోసం మీరు చేసిన ప్రతి ప్రార్థన వినబడింది.';

  @override
  String prayersCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ప్రార్థనలు',
      one: '1 ప్రార్థన',
    );
    return '$_temp0';
  }

  @override
  String get seeHowItWent => 'ఎలా జరిగిందో చూడండి';

  @override
  String get clearFromHome => 'హోమ్ నుండి తీసివేయండి';

  @override
  String get pastCampaigns => 'గత క్యాంపెయిన్‌లు';

  @override
  String get noPastCampaigns =>
      'మీరు ప్రార్థించిన క్యాంపెయిన్‌లు ముగిసిన తర్వాత లేదా మీరు వాటిని వదిలిన తర్వాత ఇక్కడ కనిపిస్తాయి.';

  @override
  String get showAsGrid => 'గ్రిడ్‌గా చూపించండి';

  @override
  String get showAsCarousel => 'స్లైడ్‌లుగా చూపించండి';

  @override
  String removeCampaignTitle(String name) {
    return '$name కోసం ప్రార్థించడం ఆపాలా?';
  }

  @override
  String get removeCampaignBody =>
      'ఇది మీ హోమ్ స్క్రీన్ నుండి తీసివేయబడుతుంది. ఎప్పుడైనా మళ్ళీ జోడించవచ్చు.';

  @override
  String lastPrayerTimeIntro(String name) {
    return '$name కోసం ఇది మీ చివరి ప్రార్థనా సమయం.';
  }

  @override
  String removeCampaignPrayerTimes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'దాని $count ప్రార్థనా సమయాలు తొలగించబడతాయి.',
      one: 'దాని ప్రార్థనా సమయం తొలగించబడుతుంది.',
    );
    return '$_temp0';
  }

  @override
  String get stopPraying => 'ప్రార్థించడం ఆపండి';

  @override
  String get noPrayerTimesYet => 'ఇంకా ప్రార్థనా సమయాలు లేవు';

  @override
  String get reminderCampaign => 'క్యాంపెయిన్';

  @override
  String get sortEarliestFirst => 'ముందు వచ్చేవి మొదట';

  @override
  String get sortByCampaign => 'క్యాంపెయిన్ వారీగా';

  @override
  String get noCampaignsForPrayerTime =>
      'ప్రార్థనా సమయానికి సైన్ అప్ చేయడానికి ఒక క్యాంపెయిన్‌ను ఎంచుకోండి.';

  @override
  String reminderNotificationBodyForGroup(String name) {
    return '$name కోసం ప్రార్థించడానికి Prayer.Tools తెరవండి.';
  }

  @override
  String prayForNextGroup(String name) {
    return '$name కోసం ప్రార్థించండి';
  }

  @override
  String get map => 'మ్యాప్';

  @override
  String get filters => 'ఫిల్టర్లు';

  @override
  String get allLanguages => 'అన్ని భాషలు';

  @override
  String get allStatuses => 'అన్ని స్థితులు';

  @override
  String nSelected(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ఎంచుకోబడ్డాయి',
      one: '1 ఎంచుకోబడింది',
      zero: 'ఏదీ ఎంచుకోలేదు',
    );
    return '$_temp0';
  }

  @override
  String get clear => 'క్లియర్';

  @override
  String get done => 'పూర్తయింది';

  @override
  String get clearFilters => 'ఫిల్టర్లు క్లియర్ చేయండి';

  @override
  String get chooseDay => 'ఒక రోజును ఎంచుకోండి';

  @override
  String dayNumber(int day) {
    return 'రోజు $day';
  }

  @override
  String dayOfTotal(int day, int total) {
    return '$total లో రోజు $day';
  }

  @override
  String dayLocked(int day) {
    return 'రోజు $day, ఇంకా తెరవబడలేదు';
  }

  @override
  String dayPrayed(int day) {
    return 'రోజు $day, ప్రార్థించారు';
  }

  @override
  String get startsTomorrow => 'రేపు ప్రారంభమవుతుంది';

  @override
  String startsInDays(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days రోజులలో ప్రారంభమవుతుంది',
    );
    return '$_temp0';
  }

  @override
  String get campaignNotStartedTitle => 'ఈ క్యాంపెయిన్ ఇంకా ప్రారంభం కాలేదు';

  @override
  String campaignNotStartedTomorrow(String date) {
    return 'ఇది $date న, రేపు ప్రారంభమవుతుంది. దాని మొదటి ప్రార్థన ఆ రోజు ఇక్కడ ఉంటుంది.';
  }

  @override
  String campaignNotStartedBody(String date, num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days రోజులలో',
    );
    return 'ఇది $date న, $_temp0 ప్రారంభమవుతుంది. దాని మొదటి ప్రార్థన ఆ రోజు ఇక్కడ ఉంటుంది.';
  }

  @override
  String get campaignNotStartedBodyUndated =>
      'ఇది ప్రారంభమయ్యే రోజు దాని మొదటి ప్రార్థన ఇక్కడ ఉంటుంది.';

  @override
  String get seeCampaignDetails => 'క్యాంపెయిన్ చూడండి';

  @override
  String campaignEndedNote(String date) {
    return 'ఈ క్యాంపెయిన్ $date న ముగిసింది. దాని ప్రార్థనలను మీరు ఇంకా చదవవచ్చు.';
  }

  @override
  String get campaignEndedNoteUndated =>
      'ఈ క్యాంపెయిన్ ముగిసింది. దాని ప్రార్థనలను మీరు ఇంకా చదవవచ్చు.';

  @override
  String get campaignFinishedNote =>
      'ఈ క్యాంపెయిన్ ప్రతి రోజూ మీరు ప్రార్థించారు. వాటిని ఇక్కడ మళ్ళీ చదవవచ్చు.';

  @override
  String get details => 'వివరాలు';

  @override
  String get landingTab => 'క్యాంపెయిన్';

  @override
  String get aboutTab => 'పరిచయం';

  @override
  String get campaignType => 'రకం';

  @override
  String get allTypes => 'అన్ని రకాలు';

  @override
  String get templateRamadan => 'రంజాన్';

  @override
  String get templateCrisis => 'సంక్షోభం';

  @override
  String get templateOngoing => 'కొనసాగుతున్నది';

  @override
  String get templateOther => 'ఇతర';

  @override
  String get stateUpcoming => 'రాబోతోంది';

  @override
  String get stateActive => 'ఇప్పుడు జరుగుతోంది';

  @override
  String get stateEnded => 'ముగిసింది';

  @override
  String get campaignFinished => 'పూర్తయింది';

  @override
  String get campaignUnavailable => 'ఇక అందుబాటులో లేదు';

  @override
  String get removeCampaign => 'తొలగించండి';

  @override
  String get prayerLanguage => 'భాష';

  @override
  String get prayerLanguageHint =>
      'యాప్, దాని ప్రార్థనలు చూపించబడే భాష. మీరు ప్రత్యేక భాష పెట్టిన క్యాంపెయిన్ ఆ భాషలోనే ఉంటుంది.';

  @override
  String get sameAsApp => 'యాప్‌లో ఉన్నట్లే';

  @override
  String get sortBy => 'క్రమం';

  @override
  String get sortStartingSoonest => 'త్వరగా ప్రారంభమయ్యేవి';

  @override
  String get sortFurthestFromGoal => 'లక్ష్యానికి దూరంగా ఉన్నవి';

  @override
  String get sortAlphabetical => 'అక్షర క్రమం';

  @override
  String startsOn(String date) {
    return '$date న ప్రారంభమవుతుంది';
  }

  @override
  String endedOn(String date) {
    return '$date న ముగిసింది';
  }

  @override
  String liveUntil(String date) {
    return 'ఇప్పుడు జరుగుతోంది · $date వరకు';
  }

  @override
  String get liveNow => 'ఇప్పుడు జరుగుతోంది';

  @override
  String get startAnyDay => 'ఏ రోజైనా ప్రారంభించండి';

  @override
  String progressPeople(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n మంది ప్రార్థించుటకు ఒప్పుకున్నారు',
      one: '$n వ్యక్తి ప్రార్థించుటకు ఒప్పుకున్నారు',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleUpcoming(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n మంది సైన్ అప్ చేశారు',
      one: '$n వ్యక్తి సైన్ అప్ చేశారు',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleEnded(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n మంది ప్రార్థించారు',
      one: '$n వ్యక్తి ప్రార్థించారు',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleTarget(String n, String target) {
    return '$target మందిలో $n మంది ప్రార్థించుటకు ఒప్పుకున్నారు';
  }

  @override
  String progressPeopleTargetUpcoming(String n, String target) {
    return '$target మందిలో $n మంది సైన్ అప్ చేశారు';
  }

  @override
  String progressPeopleTargetEnded(String n, String target) {
    return '$target మందిలో $n మంది ప్రార్థించారు';
  }

  @override
  String progressPrayerTime(String minutes, String target) {
    return 'ప్రతిరోజు $target లక్ష్యంలో $minutes ప్రార్థన';
  }

  @override
  String progressCoverage(String percent) {
    return '$percent% సమయం ప్రార్థనలో కవర్ అయ్యింది';
  }

  @override
  String weekNumber(String n) {
    return 'వారం $n';
  }

  @override
  String weekOfTotal(String n, String total) {
    return '$total లో వారం $n';
  }

  @override
  String monthNumber(String n) {
    return 'నెల $n';
  }

  @override
  String monthOfTotal(String n, String total) {
    return '$total లో నెల $n';
  }

  @override
  String daysLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n రోజులు మిగిలి ఉన్నాయి',
      one: '$n రోజు మిగిలి ఉంది',
    );
    return '$_temp0';
  }

  @override
  String weeksLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n వారాలు మిగిలి ఉన్నాయి',
      one: '$n వారం మిగిలి ఉంది',
    );
    return '$_temp0';
  }

  @override
  String monthsLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n నెలలు మిగిలి ఉన్నాయి',
      one: '$n నెల మిగిలి ఉంది',
    );
    return '$_temp0';
  }

  @override
  String get lastDay => 'చివరి రోజు';

  @override
  String get lastWeek => 'చివరి వారం';

  @override
  String get lastMonth => 'చివరి నెల';

  @override
  String sinceDate(String date) {
    return '$date నుండి';
  }

  @override
  String peoplePrayingNow(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ఇప్పుడు $n మంది ప్రార్థిస్తున్నారు',
      one: 'ఇప్పుడు $n వ్యక్తి ప్రార్థిస్తున్నారు',
    );
    return '$_temp0';
  }

  @override
  String get landingGoalTitle => 'మా ప్రగతి';

  @override
  String get landingWhyTitle => 'మేము ఎందుకు ప్రార్థిస్తాము';

  @override
  String get landingAboutTitle => 'ఈ క్యాంపెయిన్ గురించి';

  @override
  String get landingAboutTitleRamadan => 'రంజాన్ గురించి';

  @override
  String get landingStoriesTitle => 'సాక్ష్యాలు';

  @override
  String get landingHowTitle => 'ఇది ఎలా పని చేస్తుంది';

  @override
  String get landingSignupTitle => 'ప్రార్థించుటకు సైన్ అప్ చేయండి';

  @override
  String get landingSignupIntro =>
      'ప్రార్థించడానికి ఒక సమయాన్ని ఎంచుకొని రిమైండర్లు పొందండి.';

  @override
  String get landingTodayTitle => 'నేటి ప్రార్థన';

  @override
  String get continuePraying => 'చదువుతూ ప్రార్థించండి';

  @override
  String get landingShareTitle => 'ప్రార్థించుటకు ఇతరులను ఆహ్వానించండి';

  @override
  String get landingShareBody =>
      'స్నేహితులు కలిసి ప్రార్థించినప్పుడు ప్రార్థన పెరుగుతుంది. మీతో చేరగలవారితో ఈ క్యాంపెయిన్‌ను పంచుకోండి.';

  @override
  String get landingContactTitle => 'మమ్మును సంప్రదించండి';

  @override
  String get landingContactBody =>
      'ఈ క్యాంపెయిన్ గురించి ప్రశ్నలు ఉన్నాయా, లేక ప్రార్థనా మార్గదర్శిలో అక్షర దోషం కనిపించిందా? మాకు సందేశం పంపండి.';

  @override
  String get landingSideNow => 'ఇప్పుడు జరుగుతున్న ఇతర క్యాంపెయిన్‌లు';

  @override
  String get landingSideSoon => 'రాబోయేవి';

  @override
  String get storyAnonymous => 'అజ్ఞాత వ్యక్తి';

  @override
  String signedUpSince(num count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$date నుండి $count మంది సైన్ అప్ చేశారు',
      one: '$date నుండి 1 వ్యక్తి సైన్ అప్ చేశారు',
    );
    return '$_temp0';
  }

  @override
  String get aboutTogetherTitle => 'మేము ఎందుకు కలిసి ప్రార్థిస్తాము';

  @override
  String get aboutPrayerToolsTitle => 'Prayer.Tools ఎందుకు';

  @override
  String get aboutPrayerToolsBody =>
      'ప్రార్థన ద్వారా శిష్యత్వం కొరకే Prayer.Tools ఉంది. మనం ఏ ప్రజల కొరకు, ఏ ప్రాంతాల కొరకు ప్రార్థిస్తామో వారిని ప్రార్థన మారుస్తుంది; మనం ప్రార్థిస్తుండగా మనలను కూడా మారుస్తుంది. ఒక జనాంగాన్ని, ఒక ప్రాంతాన్ని లేక ఒక సందర్భాన్ని హృదయంలో మోస్తున్న ఎవరైనా ప్రార్థించుటకు ఇతరులను సమకూర్చగలిగేలా, బైబిలు ప్రకారంగా మరియు వ్యూహాత్మకంగా ప్రార్థించడానికి వారికి సహాయం చేయగలిగేలా మేము ప్రార్థనా క్యాంపెయిన్‌లను నిర్మించాము.\n\nPrayer.Tools ప్రతి క్యాంపెయిన్‌కు ఉచితం. ఇది పరలోక ఆర్థిక విధానంపై నడుస్తుంది: మనం ఉచితంగా పొందినట్లే (మత్తయి 10:8), ఇతరులు ఈ పరికరాలను ఉచితంగా ఉపయోగించగలిగేలా ప్రజలు తమ సమయాన్ని, నైపుణ్యాలను, ధనాన్ని ఇస్తారు. ఈ పరికరాలు మీకు ప్రార్థించడంలో సహాయపడితే, కానుక ఇవ్వడం ద్వారా మీరు కూడా అందులో భాగం కావచ్చు.';

  @override
  String get betweenThanks => 'ప్రార్థించినందుకు కృతజ్ఞతలు';

  @override
  String get betweenEnded => 'ఈ క్యాంపెయిన్ ముగిసింది.';

  @override
  String get betweenCtaDefault => 'కొనసాగించండి';

  @override
  String betweenKeepPraying(String campaign) {
    return '$campaign తో ప్రార్థించడం కొనసాగించండి';
  }

  @override
  String betweenStillPraying(String campaign) {
    return 'మీరు ఇంకా $campaign తో ప్రార్థిస్తున్నారు.';
  }

  @override
  String get betweenGuide => 'ప్రార్థనా మార్గదర్శిని చదవండి';

  @override
  String get betweenResults => 'తుది ఫలితాలు';

  @override
  String betweenAgainTitle(String campaign) {
    return '$campaign మళ్లీ జరుగుతోంది';
  }

  @override
  String get betweenNotifyTitle =>
      'ఈ క్యాంపెయిన్ మళ్లీ జరిగినప్పుడు నాకు తెలియజేయండి';

  @override
  String get betweenNotifyButton => 'నాకు తెలియజేయండి';

  @override
  String get notifyAsked =>
      'ఇది మళ్ళీ జరిగినప్పుడు ఈ ఫోన్‌కు నోటిఫికేషన్ పంపుతాము.';

  @override
  String get notifyAskedEmail =>
      'ఇది మళ్ళీ జరిగినప్పుడు మీకు నోటిఫికేషన్, ఇమెయిల్ పంపుతాము.';

  @override
  String get notifyAddEmail => 'నాకు ఇమెయిల్ కూడా పంపండి';

  @override
  String notifyEmailNote(String email, String site) {
    return '$emailకు కూడా రాస్తాము, $site మీకు తమ వార్తలు పంపవచ్చు.';
  }

  @override
  String notifyEmailIntro(String site) {
    return 'ఈ ప్రచారం మళ్ళీ జరిగినప్పుడు మీకు ఇమెయిల్ చేస్తాము, $site మీకు తమ వార్తలు పంపవచ్చు. మీ ఇమెయిల్ మిమ్మల్ని సైన్ ఇన్ కూడా చేస్తుంది, కాబట్టి మీ ప్రచారాలు, ప్రార్థనలు భద్రంగా ఉంటాయి.';
  }

  @override
  String get notifyOffline =>
      'మీ అభ్యర్థనను పంపలేకపోయాము. మీ కనెక్షన్‌ను సరిచూసి మళ్ళీ ప్రయత్నించండి.';

  @override
  String get notifyFailed =>
      'మీ అభ్యర్థనను పంపలేకపోయాము. దయచేసి తర్వాత మళ్ళీ ప్రయత్నించండి.';

  @override
  String get openCampaign => 'మరింత తెలుసుకోండి';

  @override
  String get feedback => 'అభిప్రాయం';

  @override
  String get sendFeedback => 'అభిప్రాయం పంపండి';

  @override
  String get feedbackIntro =>
      'ఏదైనా సమస్య కనిపించిందా లేదా ఏదైనా ఆలోచన ఉందా? Prayer.Tools బృందానికి చెప్పండి.';

  @override
  String get feedbackProblem => 'సమస్య';

  @override
  String get feedbackIdea => 'ఆలోచన';

  @override
  String get feedbackProblemLabel => 'ఏమి తప్పు జరిగింది?';

  @override
  String get feedbackIdeaLabel => 'మీ ఆలోచన ఏమిటి?';

  @override
  String get feedbackYourName => 'మీ పేరు';

  @override
  String get feedbackYourEmail => 'మీ ఈమెయిల్ (ఐచ్ఛికం)';

  @override
  String get feedbackEmailHint => 'మేము మీకు జవాబు ఇవ్వడానికి';

  @override
  String get feedbackSend => 'పంపండి';

  @override
  String get feedbackScreenshot => 'ఈ స్క్రీన్ స్క్రీన్‌షాట్';

  @override
  String get feedbackIncludeScreenshot => 'స్క్రీన్‌షాట్ జోడించండి';

  @override
  String get feedbackScreenshotHint => 'మీరు ఉన్న స్క్రీన్‌ది';

  @override
  String get feedbackDetailsIncluded =>
      'దీనిని పరిశీలించడానికి మాకు సహాయంగా, మీ యాప్ వెర్షన్, పరికరం మోడల్, మీరు ఉన్న స్క్రీన్ కూడా దీనితో పంపబడతాయి.';

  @override
  String get feedbackSent => 'కృతజ్ఞతలు! మీ అభిప్రాయం పంపబడింది.';

  @override
  String get feedbackOffline =>
      'మీ అభిప్రాయాన్ని పంపలేకపోయాము. మీ కనెక్షన్ చూసి మళ్ళీ ప్రయత్నించండి.';

  @override
  String get feedbackTooMany =>
      'మీరు కొద్ది సమయంలో చాలాసార్లు పంపారు. దయచేసి ఒక నిమిషం తర్వాత మళ్ళీ ప్రయత్నించండి.';

  @override
  String get feedbackInvalidEmail => 'దయచేసి మీ ఈమెయిల్ అడ్రస్ సరిచూడండి.';

  @override
  String get feedbackFailed =>
      'మీ అభిప్రాయాన్ని పంపలేకపోయాము. దయచేసి తర్వాత మళ్ళీ ప్రయత్నించండి.';

  @override
  String prayedMinutes(int minutes) {
    return '$minutes నిమి';
  }

  @override
  String prayedHours(int hours) {
    return '$hours గం';
  }

  @override
  String prayedHoursMinutes(int hours, int minutes) {
    return '$hours గం $minutes నిమి';
  }

  @override
  String get landingHowStep1 => 'ప్రార్థన కోసం సైన్ అప్ చేయండి';

  @override
  String get landingHowStep2 => 'రిమైండర్లు పొందండి';

  @override
  String get landingHowStep3 => 'ప్రార్థనలో సమయం గడపండి';

  @override
  String get landingHowStep4 => 'ప్రార్థిస్తూ దేవుణ్ణి కలుసుకోండి';

  @override
  String get reportCampaign => 'ఈ క్యాంపెయిన్‌ను రిపోర్ట్ చేయండి';

  @override
  String reportIntro(String name) {
    return '$name లో ఏమి తప్పుగా ఉందో Prayer.Tools బృందానికి చెప్పండి. వారు దాన్ని పరిశీలిస్తారు.';
  }

  @override
  String get reportReason => 'మీరు దీన్ని ఎందుకు నివేదిస్తున్నారు?';

  @override
  String get reportNotPrayer => 'ఇది నిజమైన ప్రార్థనా క్యాంపెయిన్ కాదు';

  @override
  String get reportHarmful => 'అభ్యంతరకరమైన లేదా హానికరమైన కంటెంట్';

  @override
  String get reportSpam => 'స్పామ్ లేదా మోసం';

  @override
  String get reportOther => 'ఇంకేదైనా';

  @override
  String get reportNote => 'మేము తెలుసుకోవలసినది ఇంకేమైనా ఉందా? (ఐచ్ఛికం)';

  @override
  String get reportNoteRequired => 'ఏమి తప్పుగా ఉంది?';

  @override
  String get reportSend => 'రిపోర్ట్ పంపండి';

  @override
  String get reportSent => 'కృతజ్ఞతలు. మీ రిపోర్ట్ పంపబడింది.';

  @override
  String get reportOffline =>
      'మీ రిపోర్ట్‌ను పంపలేకపోయాము. మీ కనెక్షన్ చూసి మళ్ళీ ప్రయత్నించండి.';

  @override
  String get reportFailed =>
      'మీ రిపోర్ట్‌ను పంపలేకపోయాము. దయచేసి తర్వాత మళ్ళీ ప్రయత్నించండి.';

  @override
  String get giveToPrayerTools => 'Prayer.Tools కు కానుక ఇవ్వండి';

  @override
  String get privacyPolicy => 'గోప్యతా విధానం';

  @override
  String get couldNotOpenLink =>
      'పేజీని తెరవలేకపోయాము. మీ కనెక్షన్ చూసి మళ్ళీ ప్రయత్నించండి.';

  @override
  String get signOut => 'సైన్ అవుట్ చేయండి';

  @override
  String signOutConfirm(String email) {
    return '$email నుండి సైన్ అవుట్ చేయాలా?\n\nమీ క్యాంపెయిన్‌లు, ప్రార్థనా సమయాలు, ప్రార్థనలు మీ ఎకౌంటులోనే ఉంటాయి. ఈ ఫోన్ మళ్ళీ మొదటి నుండి ప్రారంభమవుతుంది, మీరు మళ్ళీ సైన్ ఇన్ చేసే వరకు దాని రిమైండర్‌లు ఆగిపోతాయి.';
  }

  @override
  String get signOutOffline =>
      'సైన్ అవుట్ చేయలేకపోయాము. పంపడానికి వేచి ఉన్నది ఏదీ పోకుండా ఉండేలా, మీ కనెక్షన్ చూసి మళ్ళీ ప్రయత్నించండి.';

  @override
  String get signOutFailed =>
      'సైన్ అవుట్ చేయలేకపోయాము. దయచేసి తర్వాత మళ్ళీ ప్రయత్నించండి.';

  @override
  String get downloadMyData => 'నా డేటాను డౌన్‌లోడ్ చేయండి';

  @override
  String get downloadMyDataFailed =>
      'మీ డేటాను డౌన్‌లోడ్ చేయడం సాధ్యం కాలేదు. మీ కనెక్షన్‌ను తనిఖీ చేసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get deleteMyAccount => 'నా ఖాతాను తొలగించు';

  @override
  String get deleteAccountConfirmTitle => 'మీ ఖాతాను తొలగించాలా?';

  @override
  String get deleteAccountConfirmBody =>
      'ఇది ప్రతి ప్రచారం నుండి మీ పేరు, ఇమెయిల్ మరియు రిమైండర్‌లను తొలగిస్తుంది. మీరు చేసిన ప్రార్థనలు ప్రతి ప్రచారం మొత్తంలో లెక్కించబడుతూనే ఉంటాయి, కానీ అవి మీతో అనుసంధానమై ఉండవు. దీన్ని రద్దు చేయలేరు.';

  @override
  String deleteAccountKeepsChampion(String sites) {
    return 'మీరు $sites ప్రచార నాయకులు కాబట్టి మీ ఖాతా ఉంటుంది.';
  }

  @override
  String get deleteAccountKeepsAdmin =>
      'Prayer.Tools అడ్మిన్ యాప్‌లో సైన్ ఇన్ చేయడానికి కూడా మీరు దీన్ని ఉపయోగిస్తున్నందున మీ ఖాతా ఉంటుంది.';

  @override
  String get deleteAccountFailed =>
      'మీ ఖాతాను తొలగించడం సాధ్యం కాలేదు. మీ కనెక్షన్‌ను తనిఖీ చేసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get accountDeleted => 'మీ డేటా తొలగించబడింది.';

  @override
  String get accountDeletedKeptOperator =>
      'మీ డేటా తొలగించబడింది. మీరు Prayer.Tools ఆపరేటర్ కాబట్టి మీ ఎకౌంటు అలాగే ఉంటుంది.';

  @override
  String get accountDeletedKeptTeam =>
      'మీ డేటా తొలగించబడింది. మీరు ఒక క్యాంపెయిన్ బృందంలో ఉన్నందున మీ ఎకౌంటు అలాగే ఉంటుంది. అడ్మిన్ యాప్‌లోని మీ ఎకౌంటు పేజీ నుండి దానిని తొలగించవచ్చు.';

  @override
  String get accountDeletedKeptAdminSignIn =>
      'మీ డేటా తొలగించబడింది. మీరు పాస్‌వర్డ్ లేక Apple ద్వారా దానితో అడ్మిన్ యాప్‌లోకి సైన్ ఇన్ చేస్తున్నందున మీ ఎకౌంటు అలాగే ఉంటుంది. అడ్మిన్ యాప్‌లోని మీ ఎకౌంటు పేజీ నుండి దానిని తొలగించవచ్చు.';

  @override
  String get accountDeletedKeptRecords =>
      'మీ డేటా తొలగించబడింది. ఒక క్యాంపెయిన్ బృందంలో మీరు సృష్టించిన రికార్డులు ఇంకా దానిని సూచిస్తున్నందున మీ ఎకౌంటు అలాగే ఉంటుంది.';

  @override
  String timeThereAndHere(String time, String place, String localTime) {
    return '$place లో $time · ఇక్కడ $localTime';
  }

  @override
  String get prayerTimesEnded => 'మీ ప్రార్థనా సమయాలు ముగిశాయి';

  @override
  String get signUpForMore => 'మరిన్ని ప్రార్థనా సమయాలకు సైన్ అప్ చేయండి';

  @override
  String get leaveThisCampaign => 'ఈ క్యాంపెయిన్‌ను వదిలివేయండి';

  @override
  String renewTitle(String name) {
    return '$name కోసం ప్రార్థించడం కొనసాగించాలా?';
  }

  @override
  String get renewBody =>
      'మీ ప్రార్థనా సమయాలు ముగిశాయి. ప్రార్థించడం కొనసాగించడానికి మరిన్ని సమయాలకు సైన్ అప్ చేయండి, లేదా క్యాంపెయిన్‌ను వదిలివేయండి. మీరు చేసిన ప్రార్థనలు మీ గత క్యాంపెయిన్‌లలో ఉంటాయి.';

  @override
  String get renewNotificationBody =>
      'మీ ప్రార్థనా సమయాలు ముగిశాయి. మరిన్ని సమయాలకు సైన్ అప్ చేయండి, లేదా క్యాంపెయిన్‌ను వదిలివేయండి.';

  @override
  String leftCampaign(String name) {
    return 'మీరు $name ను వదిలివేశారు.';
  }

  @override
  String get switchCampaign => 'ప్రార్థించడానికి ఒక క్యాంపెయిన్‌ను ఎంచుకోండి';

  @override
  String sharePromptBody(String name) {
    return '$name కోసం ప్రార్థించినందుకు కృతజ్ఞతలు. మీతో ఇంకా ఎవరు ప్రార్థించగలరు? చేరమని వారిని ఆహ్వానించండి.';
  }

  @override
  String get statsTitle => 'ఇప్పటి వరకు ప్రార్థన';

  @override
  String get statsPeople => 'ప్రార్థించుటకు ఒప్పుకున్నవారు';

  @override
  String get statsSignedUpTotal => 'ప్రారంభం నుండి సైన్ అప్ చేసినవారు';

  @override
  String get statsCommitments => 'ప్రార్థనా సమయాలు';

  @override
  String get statsPrayers => 'ప్రార్థనలు';

  @override
  String get statsMinutes => 'ప్రార్థనలో గడిపిన సమయం';

  @override
  String get statsTimeCommitted => 'ఒప్పుకున్న సమయం';

  @override
  String get statsGroupPrayers => 'సమూహాలుగా చేసిన ప్రార్థనలు';

  @override
  String get statsPrayingNow => 'ఇప్పుడు ప్రార్థిస్తున్నవారు';

  @override
  String get storyTitle => 'సాక్ష్యం లేక అభిప్రాయం పంచుకోండి';

  @override
  String storyIntro(String site) {
    return 'దేవుడు ప్రార్థనకు జవాబిచ్చాడా, లేక మీరు పంచుకోవాలనుకునేది ఏదైనా జరుగుతోందా? $site వెనుక ఉన్న బృందానికి చెప్పండి.';
  }

  @override
  String get storyLabel => 'మీ సాక్ష్యం';

  @override
  String get storyPermissions => 'మీ సాక్ష్యాన్ని ఎలా ఉపయోగించవచ్చు?';

  @override
  String get storyMayPublish => 'ఈ క్యాంపెయిన్ ఈ సాక్ష్యాన్ని ప్రచురించవచ్చు';

  @override
  String get storyMayPlatform =>
      'Prayer.Tools తన ప్రచురణలలో ఈ సాక్ష్యాన్ని ఉపయోగించవచ్చు';

  @override
  String get storyNameChoice => 'ఇది పంచుకోబడితే';

  @override
  String get storyKeepAnonymous => 'నా పేరు వెల్లడించవద్దు';

  @override
  String get storyUseName => 'నా పేరు ఉపయోగించండి';

  @override
  String get storySend => 'సాక్ష్యం పంపండి';

  @override
  String get storyDone => 'మీ సాక్ష్యాన్ని పంచుకున్నందుకు కృతజ్ఞతలు!';

  @override
  String contactIntro(String site) {
    return '$site వెనుక ఉన్న బృందానికి వ్రాయండి. వారు ఈమెయిల్ ద్వారా జవాబిస్తారు.';
  }

  @override
  String get contactMessage => 'సందేశం';

  @override
  String get contactSend => 'సందేశం పంపండి';

  @override
  String get contactDone =>
      'కృతజ్ఞతలు! మీ సందేశం పంపబడింది. బృందం ఈమెయిల్ ద్వారా జవాబిస్తుంది.';

  @override
  String get signupContactInfo => 'సంప్రదింపు వివరాలు';

  @override
  String get signupFirstName => 'మొదటి పేరు';

  @override
  String get signupWithApple => 'Apple తో సైన్ అప్ చేయండి';

  @override
  String get signupWithGoogle => 'Google తో సైన్ అప్ చేయండి';

  @override
  String get signupConsentTitle => 'సంప్రదింపులో ఉండండి (ఐచ్ఛికం)';

  @override
  String consentSiteUpdates(String site) {
    return '$site నుండి నాకు సమాచారం పంపండి';
  }

  @override
  String get consentPlatformNews =>
      'Prayer.Tools నుండి సమాచారమును, GospelAmbition.org నుండి అప్పుడప్పుడు పత్రికలను పొందండి';

  @override
  String get requiredQuestions => 'దయచేసి తప్పనిసరి ప్రశ్నలకు జవాబివ్వండి.';

  @override
  String get questionRequired => 'తప్పనిసరి';

  @override
  String get chooseOption => 'ఎంచుకోండి…';

  @override
  String get optionalHint => 'ఐచ్ఛికం';

  @override
  String get commitmentTitle => 'ప్రార్థనా నిబద్ధత';

  @override
  String get whenWillYouPray => 'మీరు ఎప్పుడు ప్రార్థిస్తారు?';

  @override
  String get howLongWillYouPray => 'మీరు ఎంతసేపు ప్రార్థిస్తారు?';

  @override
  String get howOften => 'ఎంత తరచుగా?';

  @override
  String get dailyOption => 'ప్రతి రోజు';

  @override
  String get datesOption => 'తేదీలు మరియు సమయాలను ఎంచుకోండి';

  @override
  String stepOf(String step, String total) {
    return '$totalలో దశ $step';
  }

  @override
  String get pickSlots => 'ప్రార్థనా క్యాలెండర్‌లో నిర్దిష్ట తేదీలను ఎంచుకోండి';

  @override
  String get pickTime => 'సమయం';

  @override
  String get pickDate => 'తేదీ';

  @override
  String get timeOfDay => 'రోజులో సమయం';

  @override
  String get overnight => 'రాత్రి';

  @override
  String get morning => 'ఉదయం';

  @override
  String get afternoon => 'మధ్యాహ్నం';

  @override
  String get evening => 'సాయంత్రం';

  @override
  String get slotOpen => 'ఎవరైనా అవసరం';

  @override
  String get slotCovered => 'కవర్ అయ్యింది';

  @override
  String get slotSelected => 'మీ ఎంపిక';

  @override
  String get slotCountKey => 'సైన్ అప్ చేసినవారు';

  @override
  String get noUpcomingTimes => 'రాబోయే ప్రార్థనా సమయాలు ఏవీ అందుబాటులో లేవు.';

  @override
  String get pickedTimes => 'మీరు క్యాలెండర్‌లో ఎంచుకున్న సమయాలు';

  @override
  String get prayerSchedule => 'మీ ప్రార్థనా షెడ్యూల్';

  @override
  String timesShownIn(String tz) {
    return 'సమయాలు $tz లో చూపబడ్డాయి';
  }

  @override
  String peopleInSlot(String n) {
    return '$n మంది ప్రార్థిస్తున్నారు';
  }

  @override
  String get todayLabel => 'ఈరోజు';

  @override
  String get statsTab => 'గణాంకాలు';

  @override
  String get seeTheStats => 'గణాంకాలు చూడండి';

  @override
  String get shareYourStory => 'మీ కథను పంచుకోండి';

  @override
  String reportSignedInEmail(String email) {
    return 'మేము సమాధానం ఇవ్వాల్సి వస్తే, $email కు రాస్తాము.';
  }

  @override
  String get reportConfidential =>
      'మీ ఫిర్యాదును, ఇమెయిల్ చిరునామాను Prayer.Tools బృందం మాత్రమే చూస్తుంది. ప్రచార నిర్వాహకులు చూడరు. ఫిర్యాదులను మరే ఇతర పనికైనా ఉపయోగిస్తే, ముందుగా మీ వివరాలను తొలగిస్తాము.';

  @override
  String get signUpWithEmail => 'ఇమెయిల్‌తో సైన్ అప్ చేయండి';

  @override
  String get signupStepBody =>
      'మీ ప్రచారాలను ప్రతి ఫోన్‌లో ఉంచుకోవడానికి, బృందం నుండి వార్తలు పొందడానికి సైన్ అప్ చేయండి. దీన్ని దాటవేయవచ్చు కూడా.';

  @override
  String get campaignUnsubscribed => 'సభ్యత్వం రద్దయింది';

  @override
  String get rejoinCampaign => 'మళ్లీ ప్రారంభించండి';

  @override
  String get prayerTimePaused => 'పాజ్ చేయబడింది';

  @override
  String get pausePrayerTime => 'ఈ ప్రార్థనా సమయాన్ని పాజ్ చేయండి';

  @override
  String get resumePrayerTime => 'ఈ ప్రార్థనా సమయాన్ని కొనసాగించండి';

  @override
  String get stopPrayerTime => 'ఈ ప్రార్థనా సమయాన్ని ఆపండి';

  @override
  String get prayerTimePausedNote =>
      'పాజ్ చేయబడింది: మీరు కొనసాగించే వరకు ఈ ఫోన్‌లో లేదా ఈమెయిల్ ద్వారా రిమైండర్లు రావు.';

  @override
  String get phoneRemindersOn => 'ఈ ఫోన్‌లో రిమైండర్లు: ఆన్';

  @override
  String get phoneRemindersOff => 'ఈ ఫోన్‌లో రిమైండర్లు: ఆఫ్';

  @override
  String get emailRemindersOn => 'ఈమెయిల్ రిమైండర్లు: ఆన్';

  @override
  String get emailRemindersOff => 'ఈమెయిల్ రిమైండర్లు: ఆఫ్';

  @override
  String get changeNotifications => 'నోటిఫికేషన్లను మార్చండి';

  @override
  String get appNotificationsOff =>
      'ఈ యాప్‌లో నోటిఫికేషన్లు ఆఫ్ చేయబడ్డాయి, కాబట్టి మీ ప్రార్థనా రిమైండర్లు కనిపించవు.';

  @override
  String get turnOn => 'ఆన్ చేయండి';

  @override
  String get notificationsOnThisPhone => 'ఈ ఫోన్‌లో నోటిఫికేషన్లు';

  @override
  String get prayerRemindersOnThisPhone =>
      'ప్రార్థనా రిమైండర్లు మరియు సందేశాలు';

  @override
  String get prayerRemindersOnThisPhoneHelp =>
      'మీ ప్రార్థనా సమయాల్లో రిమైండర్లు, మీరు అనుసరించే ప్రచారాల నుండి సందేశాలు. ఒక ప్రార్థనా సమయం రిమైండర్లను ఆపడానికి, దాన్ని పాజ్ చేయండి.';

  @override
  String get campaignEmailsHeading => 'ఏ ప్రచారాలు మీకు ఈమెయిల్ పంపుతాయి';

  @override
  String get campaignEmailsAll => 'అన్ని ప్రచారాలు';

  @override
  String get campaignEmailsNone =>
      'మీరు ఒక ప్రచారాన్ని అనుసరించిన తర్వాత, అది మీకు ఈమెయిల్ పంపాలో లేదో ఇక్కడ ఎంచుకోవచ్చు.';

  @override
  String get campaignEmailsAddEmail =>
      'ఈమెయిల్ ద్వారా కూడా ప్రార్థనా రిమైండర్లు పొందడానికి మీ ఈమెయిల్ చిరునామాతో సైన్ ఇన్ చేయండి.';

  @override
  String get addToCalendar => 'క్యాలెండర్‌కు జోడించండి';

  @override
  String get calendarUnavailable => 'మీ క్యాలెండర్‌ను తెరవలేకపోయాము.';

  @override
  String get nameSaved => 'మీ పేరు సేవ్ అయింది.';

  @override
  String get changeEmail => 'ఇమెయిల్ మార్చండి';

  @override
  String get newEmailAddress => 'కొత్త ఇమెయిల్ చిరునామా';

  @override
  String changeEmailConfirmFirst(String email) {
    return 'ముందుగా, ఇది మీరేనని నిర్ధారించండి: $email కు పంపిన 6 అంకెల కోడ్‌ను నమోదు చేయండి.';
  }

  @override
  String emailChanged(String email) {
    return 'మీ ఇమెయిల్ ఇప్పుడు $email.';
  }

  @override
  String get accountEmailInAdmin =>
      'ఈ ఖాతా ఇమెయిల్‌ను అడ్మిన్ యాప్‌లో మార్చాలి.';

  @override
  String get openMyPrayerOnWeb => 'వెబ్‌లో “నా ప్రార్థన” తెరవండి';

  @override
  String get couldNotSend => 'పంపలేకపోయాము. దయచేసి తర్వాత మళ్లీ ప్రయత్నించండి.';

  @override
  String get couldNotSendOffline =>
      'పంపలేకపోయాము. మీ కనెక్షన్‌ను తనిఖీ చేసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get couldNotLoadTimes =>
      'ప్రార్థన సమయాలను లోడ్ చేయలేకపోయాము. మీ కనెక్షన్‌ను తనిఖీ చేసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get signedUpTitle => 'మీరు సైన్ అప్ అయ్యారు';

  @override
  String get signedUpThanks => 'ప్రార్థనలో మాతో చేరినందుకు కృతజ్ఞతలు!';

  @override
  String calendarFromPrayerTimes(String screen) {
    return 'తేదీని మీ క్యాలెండర్‌కు జోడించడానికి, దాన్ని “$screen”లో తెరవండి.';
  }
}
