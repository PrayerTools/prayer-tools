// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_strings.dart';

// ignore_for_file: type=lint

/// The translations for Nepali (`ne`).
class AppStringsNe extends AppStrings {
  AppStringsNe([String locale = 'ne']) : super(locale);

  @override
  String get appName => 'Prayer.Tools';

  @override
  String get home => 'गृहपृष्ठ';

  @override
  String get pray => 'प्रार्थना';

  @override
  String get campaigns => 'अभियानहरू';

  @override
  String nCampaigns(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अभियानहरू',
      one: '1 अभियान',
      zero: 'कुनै अभियान छैन',
    );
    return '$_temp0';
  }

  @override
  String get searchCampaigns => 'अभियानहरू खोज्नुहोस्';

  @override
  String get prayerTimes => 'प्रार्थना समयहरू';

  @override
  String get yourPrayerTimes => 'तपाईंका प्रार्थना समयहरू';

  @override
  String get settings => 'सेटिङहरू';

  @override
  String get accountSection => 'खाता';

  @override
  String get signInIntro =>
      'आफ्ना अभियान र प्रार्थनाहरू हरेक फोनमा र prayer.tools मा राख्न साइन इन गर्नुहोस्।';

  @override
  String get signInWithGoogle => 'Google मार्फत साइन इन गर्नुहोस्';

  @override
  String get signInWithApple => 'Apple मार्फत साइन इन गर्नुहोस्';

  @override
  String get signInWithEmail => 'इमेलबाट साइन इन गर्नुहोस्';

  @override
  String get signIn => 'साइन इन गर्नुहोस्';

  @override
  String get emailAddress => 'इमेल ठेगाना';

  @override
  String get emailSendCode => 'मलाई कोड पठाउनुहोस्';

  @override
  String emailCodeSent(String email) {
    return 'हामीले $email मा ६ अङ्कको कोड पठायौं। यहाँ हाल्नुहोस्।';
  }

  @override
  String get emailCodeLabel => '६ अङ्कको कोड';

  @override
  String get emailCodeWrong =>
      'यो कोड गलत छ वा यसको म्याद सकिएको छ। जाँच्नुहोस् वा नयाँ माग्नुहोस्।';

  @override
  String get emailCodeTooMany =>
      'धेरै पटक प्रयास भयो। केही बेर पर्खेर फेरि प्रयास गर्नुहोस्।';

  @override
  String emailCodeTooManyWait(String wait) {
    return 'धेरै पटक प्रयास भयो। $wait पछि फेरि प्रयास गर्नुहोस्।';
  }

  @override
  String get emailResendCode => 'नयाँ कोड पठाउनुहोस्';

  @override
  String emailResendCodeIn(String time) {
    return 'नयाँ कोड पठाउनुहोस् ($time)';
  }

  @override
  String get emailUseAnother => 'अर्को इमेल प्रयोग गर्नुहोस्';

  @override
  String get signInNamedNote =>
      'तपाईंले पछ्याउने अभियानहरूले तपाईंको नाम र इमेल देख्नेछन्।';

  @override
  String signedInAs(String email) {
    return '$email को रूपमा साइन इन गरिएको';
  }

  @override
  String get signInFailed => 'साइन इन हुन सकेन। कृपया फेरि प्रयास गर्नुहोस्।';

  @override
  String get signInOffline =>
      'साइन इन गर्न सकिएन। आफ्नो इन्टरनेट जडान जाँच गरेर फेरि प्रयास गर्नुहोस्।';

  @override
  String get signInConfirmOnWeb =>
      'यो खाता पहिले वेबसाइटमा पुष्टि गर्नुपर्छ। त्यहाँ उही Google वा Apple लगइनबाट साइन इन गर्नुहोस्, अनि यहाँ फेरि प्रयास गर्नुहोस्।';

  @override
  String get combinedTimesIntro =>
      'तपाईंले दिनदिनै प्रार्थना गर्ने एउटा अभियानका लागि वेबसाइटमा फरक प्रार्थना समय थियो। त्यसमा प्रत्येक व्यक्तिको एउटै समय हुन्छ, त्यसैले तपाईं धेरै अघि बढेको समय हामीले राख्यौं।';

  @override
  String combinedTimeLine(String campaign, String time) {
    return '$campaign: अब तपाईं $time बजे प्रार्थना गर्नुहुन्छ';
  }

  @override
  String get combinedTimesChange => 'समय परिवर्तन गर्नुहोस्';

  @override
  String get openWebsite => 'वेबसाइट खोल्नुहोस्';

  @override
  String get language => 'भाषा';

  @override
  String get retry => 'फेरि प्रयास गर्नुहोस्';

  @override
  String get couldNotLoadCampaignsMessage => 'अभियानहरू लोड गर्न सकिएन।';

  @override
  String get selectCampaign => 'अभियान छान्नुहोस्';

  @override
  String get deselect => 'छनोट हटाउनुहोस्';

  @override
  String get campaign => 'अभियान';

  @override
  String get couldNotLoadCampaignDetailsMessage =>
      'अभियानको विवरण लोड गर्न सकिएन।';

  @override
  String get share => 'साझा गर्नुहोस्';

  @override
  String get search => 'खोज्नुहोस्';

  @override
  String get appearance => 'रूप';

  @override
  String get themeSystem => 'सिस्टम';

  @override
  String get themeLight => 'उज्यालो';

  @override
  String get themeDark => 'अँध्यारो';

  @override
  String get campaignsTab => 'अभियानहरू';

  @override
  String get pauseAndPray => 'रोकिनुहोस् र प्रार्थना गर्नुहोस्';

  @override
  String get select => 'छान्नुहोस्';

  @override
  String get selected => 'छानिएको';

  @override
  String get yes => 'हो';

  @override
  String get no => 'होइन';

  @override
  String get partial => 'आंशिक';

  @override
  String get status => 'स्थिति';

  @override
  String get amen => 'आमेन';

  @override
  String get timerStart => 'प्रार्थना टाइमर सुरु गर्नुहोस्';

  @override
  String get timerPause => 'प्रार्थना टाइमर रोक्नुहोस्';

  @override
  String get timerRestart => 'प्रार्थना टाइमर फेरि सुरु गर्नुहोस्';

  @override
  String get timerLength => 'कति समय प्रार्थना गर्ने, छान्नुहोस्';

  @override
  String get timerDone => 'सकियो';

  @override
  String timerMin(int n) {
    return '$n मिनेट';
  }

  @override
  String get timerSound => 'समय सकिँदा आवाज';

  @override
  String get timerNotificationBody => 'तपाईंको प्रार्थनाको समय सकियो।';

  @override
  String get groupQuestion => 'समूहमा प्रार्थना गर्दै हुनुहुन्छ?';

  @override
  String get groupTellUs => 'कति जना हुनुहुन्छ, बताउनुहोस्';

  @override
  String get groupCount =>
      'सँगै कति जनाले प्रार्थना गर्नुभयो (आफूलाई समेत गरेर)?';

  @override
  String get groupSubmit => 'पठाउनुहोस्';

  @override
  String get groupThanks => 'धन्यवाद! तपाईंको समूहका प्रार्थनाहरू गनिएका छन्।';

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

    return '$minString देखि $maxString सम्मको संख्या लेख्नुहोस्।';
  }

  @override
  String get noCampaignSelected =>
      'प्रार्थना सुरु गर्न एउटा अभियान छान्नुहोस्।';

  @override
  String get couldNotLoadPrayerContent => 'प्रार्थना सामग्री लोड गर्न सकिएन।';

  @override
  String get noPrayerContentAvailable => 'यस दिनका लागि कुनै प्रार्थना छैन।';

  @override
  String get prayerThankYouTitle => 'प्रार्थना गर्नुभएकोमा धन्यवाद';

  @override
  String get prayedToday => 'आज प्रार्थना गरियो';

  @override
  String get pictureCreditLabel => 'तस्बिरको श्रेय';

  @override
  String get clearSearchLabel => 'खोज हटाउनुहोस्';

  @override
  String get forwardLabel => 'अगाडि';

  @override
  String get prayerRecordedAnnouncement => 'प्रार्थना दर्ता भयो';

  @override
  String prayingWithYou(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count जना अहिले प्रार्थना गर्दै हुनुहुन्छ',
      one: '1 जना अहिले प्रार्थना गर्दै हुनुहुन्छ',
    );
    return '$_temp0';
  }

  @override
  String get newPrayerTime => 'नयाँ प्रार्थना समय';

  @override
  String get editPrayerTime => 'प्रार्थना समय सम्पादन गर्नुहोस्';

  @override
  String signUpToPray(String name) {
    return 'तपाईं $name का लागि कहिले प्रार्थना गर्नुहुन्छ?';
  }

  @override
  String prayerTimeNumber(int n) {
    return 'प्रार्थना समय $n';
  }

  @override
  String get addAnotherTime => 'अर्को समय थप्नुहोस्';

  @override
  String get removeThisTime => 'यो समय हटाउनुहोस्';

  @override
  String get timezone => 'समय क्षेत्र';

  @override
  String get save => 'सेभ गर्नुहोस्';

  @override
  String get time => 'समय';

  @override
  String get daysOfWeek => 'हप्ताका दिनहरू';

  @override
  String get everyDay => 'हरेक दिन';

  @override
  String get noDaysSelected => 'कुनै दिन छानिएको छैन';

  @override
  String get changeNotSaved =>
      'Prayer.Tools मा एउटा परिवर्तन सेभ हुन सकेन, त्यसैले त्यसलाई फिर्ता गरियो।';

  @override
  String get prayerTimeNotSavedEnded =>
      'यो अभियान समाप्त भइसकेकाले प्रार्थना समय सेभ भएन।';

  @override
  String get prayerTimeNotSavedLimit =>
      'एउटा अभियानमा बढीमा 24 वटा प्रार्थना समय हुन सक्छन्, त्यसैले यो समय सेभ भएन।';

  @override
  String get prayerTimeLimitReached =>
      'यो अभियानमा 24 वटा प्रार्थना समय छन्, जुन अधिकतम सीमा हो।';

  @override
  String get prayerTimeSaved => 'प्रार्थना समय सेभ भयो।';

  @override
  String monthlyOnDay(int day) {
    String _temp0 = intl.Intl.pluralLogic(
      day,
      locale: localeName,
      other: 'हरेक महिनाको $day गते',
      one: 'हरेक महिनाको 1 गते',
    );
    return '$_temp0';
  }

  @override
  String monthlyOnWeekday(String weekday) {
    return 'हरेक महिनाको पहिलो $weekday';
  }

  @override
  String get onChosenDates => 'छानिएका मितिहरूमा';

  @override
  String get dayOfMonth => 'महिनाको गते';

  @override
  String get prayerLength => 'कति समय';

  @override
  String minutesLabel(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes मिनेट',
      one: '1 मिनेट',
    );
    return '$_temp0';
  }

  @override
  String get reminderNotificationTitle => 'प्रार्थना गर्ने समय भयो';

  @override
  String get reminderNotificationBody =>
      'आजको प्रार्थना सुरु गर्न Prayer.Tools खोल्नुहोस्।';

  @override
  String get notifications => 'सूचनाहरू';

  @override
  String get notificationsDisabledStatus =>
      'सूचनाहरू बन्द छन्, त्यसैले तपाईंका प्रार्थना रिमाइन्डरहरू देखिने छैनन्।';

  @override
  String get notificationsHowToEnable =>
      'सेटिङहरू खोल्न तल ट्याप गर्नुहोस्, अनि Prayer.Tools का लागि सूचनाहरूलाई अनुमति दिनुहोस्।';

  @override
  String get exactAlarmsDisabledStatus =>
      'Prayer.Tools लाई सटीक अलार्मको अनुमति छैन, त्यसैले तपाईंका प्रार्थना रिमाइन्डरहरू केही मिनेट ढिलो आउन सक्छन्।';

  @override
  String get allowExactAlarms => 'सटीक अलार्मलाई अनुमति दिनुहोस्';

  @override
  String get exactAlarmsPromptBody =>
      'तपाईंका प्रार्थना रिमाइन्डरहरू ठीक समयमा आइपुगून् भनेर Prayer.Tools लाई सटीक अलार्म प्रयोग गर्ने अनुमति दिनुहोस्।';

  @override
  String get allow => 'अनुमति दिनुहोस्';

  @override
  String get notNow => 'अहिले होइन';

  @override
  String get enableNotifications => 'सूचनाहरू खोल्नुहोस्';

  @override
  String get openSettings => 'सेटिङहरू खोल्नुहोस्';

  @override
  String get wizardWelcomeTitle => 'Prayer.Tools मा स्वागत छ';

  @override
  String get wizardWelcomeBody =>
      'Prayer.Tools ले तपाईंलाई ठाउँहरू र जातिहरूका लागि प्रार्थना अभियानहरूमा सामेल हुन मद्दत गर्छ। हामी तपाईंलाई एउटा अभियान र प्रार्थना गर्ने समय छान्न मद्दत गर्नेछौं।';

  @override
  String get wizardGetStarted => 'सुरु गर्नुहोस्';

  @override
  String get wizardChooseCampaignTitle => 'अभियान छान्नुहोस्';

  @override
  String wizardConfirmCampaignTitle(String name) {
    return '$name का लागि प्रार्थना गर्ने?';
  }

  @override
  String get wizardConfirmCampaignBody =>
      'हामी तपाईंलाई यस अभियानका प्रार्थनाहरू देखाउनेछौं। त्यसपछि तपाईं कहिले प्रार्थना गर्नुहुन्छ, छान्नुहोस्। तपाईं यो पछि परिवर्तन गर्न सक्नुहुन्छ।';

  @override
  String get wizardPrayerTimeTitle => 'प्रार्थना गर्ने समय छान्नुहोस्';

  @override
  String wizardPrayerTimeBody(String name) {
    return 'तपाईं $name का लागि कहिले प्रार्थना गर्नुहुन्छ? हामी तपाईंलाई यो फोनमा सम्झाउन सक्छौं।';
  }

  @override
  String get back => 'पछाडि';

  @override
  String get continueLabel => 'जारी राख्नुहोस्';

  @override
  String get skip => 'छोड्नुहोस्';

  @override
  String get enableNotificationsPromptBody =>
      'यी अपडेटहरू आफ्नो फोनमा पनि पाउन सूचनाहरू खोल्नुहोस्।';

  @override
  String get enableNotificationsButton => 'सूचनाहरू खोल्नुहोस्';

  @override
  String get signUp => 'साइन अप गर्नुहोस्';

  @override
  String shareMessage(String name) {
    return 'मसँग $name का लागि प्रार्थना गर्नुहोस् — Prayer.Tools एप लिनुहोस्:';
  }

  @override
  String get shareLink => 'लिङ्क साझा गर्नुहोस्';

  @override
  String scanToPray(String name) {
    return 'एप लिन र $name का लागि प्रार्थना गर्न स्क्यान गर्नुहोस्';
  }

  @override
  String appVersion(String version) {
    return 'संस्करण $version';
  }

  @override
  String get previousDay => 'अघिल्लो दिन';

  @override
  String get nextDay => 'अर्को दिन';

  @override
  String get pressBackAgainToExit => 'बाहिर निस्कन फेरि ब्याक थिच्नुहोस्';

  @override
  String get cancel => 'रद्द गर्नुहोस्';

  @override
  String get chooseCampaign => 'अभियान छान्नुहोस्';

  @override
  String get addAnotherCampaign => 'अर्को अभियान थप्नुहोस्';

  @override
  String get moreActions => 'थप विकल्पहरू';

  @override
  String campaignEndedTitle(String name) {
    return '$name समाप्त भयो';
  }

  @override
  String get campaignEndedThanks =>
      'प्रार्थना गर्नुभएकोमा धन्यवाद। यस अभियानका लागि तपाईंले गर्नुभएको हरेक प्रार्थना सुनियो।';

  @override
  String prayersCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count प्रार्थनाहरू',
      one: '1 प्रार्थना',
    );
    return '$_temp0';
  }

  @override
  String get seeHowItWent => 'कस्तो भयो हेर्नुहोस्';

  @override
  String get clearFromHome => 'गृहपृष्ठबाट हटाउनुहोस्';

  @override
  String get pastCampaigns => 'विगतका अभियानहरू';

  @override
  String get noPastCampaigns =>
      'तपाईंले प्रार्थना गर्नुभएका अभियानहरू समाप्त भएपछि वा तपाईंले छोडेपछि यहाँ देखिन्छन्।';

  @override
  String get showAsGrid => 'ग्रिडमा देखाउनुहोस्';

  @override
  String get showAsCarousel => 'क्यारोसेलमा देखाउनुहोस्';

  @override
  String removeCampaignTitle(String name) {
    return '$name का लागि प्रार्थना गर्न छोड्ने हो?';
  }

  @override
  String get removeCampaignBody =>
      'यो तपाईंको गृहपृष्ठबाट हटाइनेछ। तपाईं यसलाई जुनसुकै बेला फेरि थप्न सक्नुहुन्छ।';

  @override
  String lastPrayerTimeIntro(String name) {
    return '$name का लागि यो तपाईंको अन्तिम प्रार्थना समय हो।';
  }

  @override
  String removeCampaignPrayerTimes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'यसका $count वटा प्रार्थना समयहरू मेटाइनेछन्।',
      one: 'यसको प्रार्थना समय मेटाइनेछ।',
    );
    return '$_temp0';
  }

  @override
  String get stopPraying => 'प्रार्थना गर्न छोड्नुहोस्';

  @override
  String get noPrayerTimesYet => 'अहिलेसम्म कुनै प्रार्थना समय छैन';

  @override
  String get reminderCampaign => 'अभियान';

  @override
  String get sortEarliestFirst => 'पहिलेको पहिले';

  @override
  String get sortByCampaign => 'अभियान अनुसार';

  @override
  String get noCampaignsForPrayerTime =>
      'प्रार्थना समयका लागि साइन अप गर्न एउटा अभियान छान्नुहोस्।';

  @override
  String reminderNotificationBodyForGroup(String name) {
    return '$name का लागि प्रार्थना गर्न Prayer.Tools खोल्नुहोस्।';
  }

  @override
  String prayForNextGroup(String name) {
    return '$name का लागि प्रार्थना गर्नुहोस्';
  }

  @override
  String get map => 'नक्सा';

  @override
  String get filters => 'फिल्टरहरू';

  @override
  String get allLanguages => 'सबै भाषाहरू';

  @override
  String get allStatuses => 'सबै स्थितिहरू';

  @override
  String nSelected(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count छानिए',
      one: '1 छानियो',
      zero: 'केही छानिएको छैन',
    );
    return '$_temp0';
  }

  @override
  String get clear => 'हटाउनुहोस्';

  @override
  String get done => 'भयो';

  @override
  String get clearFilters => 'फिल्टरहरू हटाउनुहोस्';

  @override
  String get chooseDay => 'दिन छान्नुहोस्';

  @override
  String dayNumber(int day) {
    return 'दिन $day';
  }

  @override
  String dayOfTotal(int day, int total) {
    return 'दिन $day ($total मध्ये)';
  }

  @override
  String dayLocked(int day) {
    return 'दिन $day, अझै खुलेको छैन';
  }

  @override
  String dayPrayed(int day) {
    return 'दिन $day, प्रार्थना गरियो';
  }

  @override
  String get startsTomorrow => 'भोलि सुरु हुन्छ';

  @override
  String startsInDays(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिनमा सुरु हुन्छ',
    );
    return '$_temp0';
  }

  @override
  String get campaignNotStartedTitle => 'यो अभियान अझै सुरु भएको छैन';

  @override
  String campaignNotStartedTomorrow(String date) {
    return 'यो $date मा सुरु हुन्छ, अर्थात् भोलि। यसको पहिलो प्रार्थना त्यस दिन यहाँ हुनेछ।';
  }

  @override
  String campaignNotStartedBody(String date, num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'अर्थात् $days दिनमा',
    );
    return 'यो $date मा सुरु हुन्छ, $_temp0। यसको पहिलो प्रार्थना त्यस दिन यहाँ हुनेछ।';
  }

  @override
  String get campaignNotStartedBodyUndated =>
      'यसको पहिलो प्रार्थना यो सुरु हुने दिन यहाँ हुनेछ।';

  @override
  String get seeCampaignDetails => 'अभियान हेर्नुहोस्';

  @override
  String campaignEndedNote(String date) {
    return 'यो अभियान $date मा समाप्त भयो। तपाईं अझै यसका प्रार्थनाहरू पढ्न सक्नुहुन्छ।';
  }

  @override
  String get campaignEndedNoteUndated =>
      'यो अभियान समाप्त भयो। तपाईं अझै यसका प्रार्थनाहरू पढ्न सक्नुहुन्छ।';

  @override
  String get campaignFinishedNote =>
      'तपाईंले यस अभियानको हरेक दिन प्रार्थना गर्नुभयो। तपाईं यहाँ ती फेरि पढ्न सक्नुहुन्छ।';

  @override
  String get details => 'विवरण';

  @override
  String get landingTab => 'अभियान';

  @override
  String get aboutTab => 'बारेमा';

  @override
  String get campaignType => 'प्रकार';

  @override
  String get allTypes => 'सबै प्रकार';

  @override
  String get templateRamadan => 'रमजान';

  @override
  String get templateCrisis => 'संकट';

  @override
  String get templateOngoing => 'निरन्तर';

  @override
  String get templateOther => 'अन्य';

  @override
  String get stateUpcoming => 'आगामी';

  @override
  String get stateActive => 'अहिले चलिरहेको';

  @override
  String get stateEnded => 'समाप्त';

  @override
  String get campaignFinished => 'पूरा भयो';

  @override
  String get campaignUnavailable => 'अब उपलब्ध छैन';

  @override
  String get removeCampaign => 'हटाउनुहोस्';

  @override
  String get prayerLanguage => 'भाषा';

  @override
  String get prayerLanguageHint =>
      'एप र यसका प्रार्थनाहरू देखाइने भाषा। तपाईंले छुट्टै भाषा तोक्नुभएको अभियानले त्यही भाषा राख्छ।';

  @override
  String get sameAsApp => 'एपजस्तै';

  @override
  String get sortBy => 'क्रम';

  @override
  String get sortStartingSoonest => 'चाँडै सुरु हुने';

  @override
  String get sortFurthestFromGoal => 'लक्ष्यबाट सबैभन्दा टाढा';

  @override
  String get sortAlphabetical => 'वर्णानुक्रम';

  @override
  String startsOn(String date) {
    return '$date मा सुरु हुन्छ';
  }

  @override
  String endedOn(String date) {
    return '$date मा समाप्त भयो';
  }

  @override
  String liveUntil(String date) {
    return 'अहिले चलिरहेको · $date सम्म';
  }

  @override
  String get liveNow => 'अहिले चलिरहेको';

  @override
  String get startAnyDay => 'जुनसुकै दिन सुरु गर्नुहोस्';

  @override
  String progressPeople(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n जनाले प्रार्थना गर्ने प्रतिबद्धता गर्नुभएको छ',
      one: '$n जनाले प्रार्थना गर्ने प्रतिबद्धता गर्नुभएको छ',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleUpcoming(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n जनाले साइन अप गर्नुभएको छ',
      one: '$n जनाले साइन अप गर्नुभएको छ',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleEnded(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n जनाले प्रार्थना गर्नुभयो',
      one: '$n जनाले प्रार्थना गर्नुभयो',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleTarget(String n, String target) {
    return '$target मध्ये $n जनाले प्रार्थना गर्ने प्रतिबद्धता गर्नुभएको छ';
  }

  @override
  String progressPeopleTargetUpcoming(String n, String target) {
    return '$target मध्ये $n जनाले साइन अप गर्नुभएको छ';
  }

  @override
  String progressPeopleTargetEnded(String n, String target) {
    return '$target मध्ये $n जनाले प्रार्थना गर्नुभयो';
  }

  @override
  String progressPrayerTime(String minutes, String target) {
    return 'हरेक दिन $target मध्ये $minutes प्रार्थना';
  }

  @override
  String progressCoverage(String percent) {
    return '$percent% समय प्रार्थनामा कभर भएको छ';
  }

  @override
  String weekNumber(String n) {
    return 'हप्ता $n';
  }

  @override
  String weekOfTotal(String n, String total) {
    return 'हप्ता $n ($total मध्ये)';
  }

  @override
  String monthNumber(String n) {
    return 'महिना $n';
  }

  @override
  String monthOfTotal(String n, String total) {
    return 'महिना $n ($total मध्ये)';
  }

  @override
  String daysLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n दिन बाँकी',
      one: '$n दिन बाँकी',
    );
    return '$_temp0';
  }

  @override
  String weeksLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n हप्ता बाँकी',
      one: '$n हप्ता बाँकी',
    );
    return '$_temp0';
  }

  @override
  String monthsLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n महिना बाँकी',
      one: '$n महिना बाँकी',
    );
    return '$_temp0';
  }

  @override
  String get lastDay => 'अन्तिम दिन';

  @override
  String get lastWeek => 'अन्तिम हप्ता';

  @override
  String get lastMonth => 'अन्तिम महिना';

  @override
  String sinceDate(String date) {
    return '$date देखि';
  }

  @override
  String peoplePrayingNow(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n जना अहिले प्रार्थना गर्दै हुनुहुन्छ',
      one: '$n जना अहिले प्रार्थना गर्दै हुनुहुन्छ',
    );
    return '$_temp0';
  }

  @override
  String get landingGoalTitle => 'हाम्रो प्रगति';

  @override
  String get landingWhyTitle => 'हामी किन प्रार्थना गर्छौं';

  @override
  String get landingAboutTitle => 'यस अभियानको बारेमा';

  @override
  String get landingAboutTitleRamadan => 'रमजानको बारेमा';

  @override
  String get landingStoriesTitle => 'कथाहरू';

  @override
  String get landingHowTitle => 'यो कसरी काम गर्छ';

  @override
  String get landingSignupTitle => 'प्रार्थनाको लागि साइन अप गर्नुहोस्';

  @override
  String get landingSignupIntro =>
      'प्रार्थना गर्ने समय छान्नुहोस् र रिमाइन्डरहरू प्राप्त गर्नुहोस्।';

  @override
  String get landingTodayTitle => 'आजको प्रार्थना';

  @override
  String get continuePraying => 'पढ्दै प्रार्थना गर्नुहोस्';

  @override
  String get landingShareTitle => 'अरूलाई प्रार्थना गर्न निम्तो दिनुहोस्';

  @override
  String get landingShareBody =>
      'साथीहरू सँगै प्रार्थना गर्दा प्रार्थना बढ्छ। तपाईंसँग सामेल हुन सक्ने कसैलाई यो अभियान साझा गर्नुहोस्।';

  @override
  String get landingContactTitle => 'हामीलाई सम्पर्क गर्नुहोस्';

  @override
  String get landingContactBody =>
      'यस अभियानबारे प्रश्न छ, वा प्रार्थना मार्गदर्शिकामा टाइपिङ त्रुटि भेट्नुभयो? हामीलाई सन्देश पठाउनुहोस्।';

  @override
  String get landingSideNow => 'अहिले यी पनि चलिरहेका छन्';

  @override
  String get landingSideSoon => 'आउँदै गरेका';

  @override
  String get storyAnonymous => 'नाम नखुलाइएको';

  @override
  String signedUpSince(num count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$date देखि $count जनाले साइन अप गर्नुभएको छ',
      one: '$date देखि 1 जनाले साइन अप गर्नुभएको छ',
    );
    return '$_temp0';
  }

  @override
  String get aboutTogetherTitle => 'हामी किन सँगै प्रार्थना गर्छौं';

  @override
  String get aboutPrayerToolsTitle => 'किन Prayer.Tools';

  @override
  String get aboutPrayerToolsBody =>
      'Prayer.Tools प्रार्थनाद्वारा चेला बनाउने उद्देश्यले बनेको हो। हामीले जसका लागि प्रार्थना गर्छौं ती मानिसहरू र ठाउँहरूलाई प्रार्थनाले परिवर्तन गर्छ, र प्रार्थना गर्दा हामीलाई पनि परिवर्तन गर्छ। कुनै जाति, ठाउँ वा घटनाको भार हृदयमा बोक्ने जो कोहीले अरूलाई प्रार्थना गर्न भेला गर्न सकून्, र उनीहरूलाई बाइबलीय र रणनीतिक दुवै तरिकाले प्रार्थना गर्न मद्दत गर्न सकून् भनेर हामीले प्रार्थना अभियानहरू बनायौं।\n\nPrayer.Tools हरेक अभियानका लागि निःशुल्क छ। यो स्वर्गीय अर्थव्यवस्थामा चल्छ: मानिसहरूले आफ्नो समय, सीप र पैसा दिन्छन्, ताकि अरूले यी साधनहरू सित्तैमा प्रयोग गर्न सकून्, जसरी हामीले सित्तैमा पाएका छौं (मत्ती १०:८)। यदि यी साधनहरूले तपाईंलाई प्रार्थना गर्न मद्दत गर्छन् भने, दान दिएर तपाईं पनि यसको भागी बन्न सक्नुहुन्छ।';

  @override
  String get betweenThanks => 'प्रार्थना गर्नुभएकोमा धन्यवाद';

  @override
  String get betweenEnded => 'यो अभियान समाप्त भयो।';

  @override
  String get betweenCtaDefault => 'जारी राख्नुहोस्';

  @override
  String betweenKeepPraying(String campaign) {
    return '$campaign सँग प्रार्थना जारी राख्नुहोस्';
  }

  @override
  String betweenStillPraying(String campaign) {
    return 'तपाईं अझै $campaign सँग प्रार्थना गर्दै हुनुहुन्छ।';
  }

  @override
  String get betweenGuide => 'प्रार्थना मार्गदर्शिका पढ्नुहोस्';

  @override
  String get betweenResults => 'अन्तिम नतिजा';

  @override
  String betweenAgainTitle(String campaign) {
    return '$campaign फेरि सुरु भएको छ';
  }

  @override
  String get betweenNotifyTitle =>
      'यो अभियान फेरि सुरु हुँदा मलाई जानकारी दिनुहोस्';

  @override
  String get betweenNotifyButton => 'मलाई जानकारी दिनुहोस्';

  @override
  String get notifyAsked =>
      'यो अभियान फेरि चल्दा हामी यस फोनमा सूचना पठाउनेछौं।';

  @override
  String get notifyAskedEmail =>
      'यो अभियान फेरि चल्दा हामी तपाईंलाई सूचना र इमेल पठाउनेछौं।';

  @override
  String get notifyAddEmail => 'मलाई इमेल पनि गर्नुहोस्';

  @override
  String notifyEmailNote(String email, String site) {
    return 'हामी $email मा पनि लेख्नेछौं, र $site ले तपाईंलाई आफ्ना समाचार पठाउन सक्छ।';
  }

  @override
  String notifyEmailIntro(String site) {
    return 'यो अभियान फेरि चल्दा हामी तपाईंलाई इमेल गर्नेछौं, र $site ले तपाईंलाई आफ्ना समाचार पठाउन सक्छ। तपाईंको इमेलले तपाईंलाई साइन इन पनि गराउँछ, ताकि तपाईंका अभियान र प्रार्थनाहरू सुरक्षित रहून्।';
  }

  @override
  String get notifyOffline =>
      'तपाईंको अनुरोध पठाउन सकिएन। आफ्नो जडान जाँचेर फेरि प्रयास गर्नुहोस्।';

  @override
  String get notifyFailed =>
      'तपाईंको अनुरोध पठाउन सकिएन। कृपया पछि फेरि प्रयास गर्नुहोस्।';

  @override
  String get openCampaign => 'थप जान्नुहोस्';

  @override
  String get feedback => 'प्रतिक्रिया';

  @override
  String get sendFeedback => 'प्रतिक्रिया पठाउनुहोस्';

  @override
  String get feedbackIntro =>
      'कुनै समस्या देख्नुभयो वा कुनै सुझाव छ? Prayer.Tools टोलीलाई बताउनुहोस्।';

  @override
  String get feedbackProblem => 'समस्या';

  @override
  String get feedbackIdea => 'सुझाव';

  @override
  String get feedbackProblemLabel => 'के गडबड भयो?';

  @override
  String get feedbackIdeaLabel => 'तपाईंको सुझाव के हो?';

  @override
  String get feedbackYourName => 'तपाईंको नाम';

  @override
  String get feedbackYourEmail => 'तपाईंको इमेल (ऐच्छिक)';

  @override
  String get feedbackEmailHint => 'ताकि हामी तपाईंलाई जवाफ दिन सकौं';

  @override
  String get feedbackSend => 'पठाउनुहोस्';

  @override
  String get feedbackScreenshot => 'यो स्क्रिनको स्क्रिनसट';

  @override
  String get feedbackIncludeScreenshot => 'स्क्रिनसट समावेश गर्नुहोस्';

  @override
  String get feedbackScreenshotHint => 'तपाईं भएको स्क्रिनको';

  @override
  String get feedbackDetailsIncluded =>
      'हामीलाई जाँच गर्न मद्दत होस् भनेर तपाईंको एपको संस्करण, डिभाइसको मोडेल र तपाईं भएको स्क्रिन पनि सँगै पठाइन्छ।';

  @override
  String get feedbackSent => 'धन्यवाद! तपाईंको प्रतिक्रिया पठाइयो।';

  @override
  String get feedbackOffline =>
      'तपाईंको प्रतिक्रिया पठाउन सकिएन। आफ्नो इन्टरनेट जडान जाँच गरेर फेरि प्रयास गर्नुहोस्।';

  @override
  String get feedbackTooMany =>
      'तपाईंले छोटो समयमा धेरै पटक पठाउनुभयो। कृपया एक मिनेटपछि फेरि प्रयास गर्नुहोस्।';

  @override
  String get feedbackInvalidEmail => 'कृपया आफ्नो इमेल ठेगाना जाँच गर्नुहोस्।';

  @override
  String get feedbackFailed =>
      'तपाईंको प्रतिक्रिया पठाउन सकिएन। कृपया पछि फेरि प्रयास गर्नुहोस्।';

  @override
  String prayedMinutes(int minutes) {
    return '$minutes मिनेट';
  }

  @override
  String prayedHours(int hours) {
    return '$hours घण्टा';
  }

  @override
  String prayedHoursMinutes(int hours, int minutes) {
    return '$hours घण्टा $minutes मिनेट';
  }

  @override
  String get landingHowStep1 => 'प्रार्थनाको लागि साइन अप गर्नुहोस्';

  @override
  String get landingHowStep2 => 'रिमाइन्डरहरू प्राप्त गर्नुहोस्';

  @override
  String get landingHowStep3 => 'प्रार्थनामा समय बिताउनुहोस्';

  @override
  String get landingHowStep4 => 'प्रार्थना गर्दा परमेश्वरलाई भेट्नुहोस्';

  @override
  String get reportCampaign => 'यो अभियानबारे रिपोर्ट गर्नुहोस्';

  @override
  String reportIntro(String name) {
    return '$name मा के गलत छ, Prayer.Tools टोलीलाई बताउनुहोस्। टोलीले यसबारे जाँच गर्नेछ।';
  }

  @override
  String get reportReason => 'तपाईं यसको रिपोर्ट किन गर्दै हुनुहुन्छ?';

  @override
  String get reportNotPrayer => 'वास्तविक प्रार्थना अभियान होइन';

  @override
  String get reportHarmful => 'आपत्तिजनक वा हानिकारक सामग्री';

  @override
  String get reportSpam => 'स्प्याम वा ठगी';

  @override
  String get reportOther => 'अरू केही';

  @override
  String get reportNote => 'हामीले थाहा पाउनुपर्ने अरू केही छ? (ऐच्छिक)';

  @override
  String get reportNoteRequired => 'के गलत छ?';

  @override
  String get reportSend => 'रिपोर्ट पठाउनुहोस्';

  @override
  String get reportSent => 'धन्यवाद। तपाईंको रिपोर्ट पठाइयो।';

  @override
  String get reportOffline =>
      'तपाईंको रिपोर्ट पठाउन सकिएन। आफ्नो इन्टरनेट जडान जाँच गरेर फेरि प्रयास गर्नुहोस्।';

  @override
  String get reportFailed =>
      'तपाईंको रिपोर्ट पठाउन सकिएन। कृपया पछि फेरि प्रयास गर्नुहोस्।';

  @override
  String get giveToPrayerTools => 'Prayer.Tools लाई दान दिनुहोस्';

  @override
  String get privacyPolicy => 'गोपनीयता नीति';

  @override
  String get couldNotOpenLink =>
      'पेज खोल्न सकिएन। आफ्नो इन्टरनेट जडान जाँच गरेर फेरि प्रयास गर्नुहोस्।';

  @override
  String get signOut => 'साइन आउट गर्नुहोस्';

  @override
  String signOutConfirm(String email) {
    return '$email बाट साइन आउट गर्ने?\n\nतपाईंका अभियान, प्रार्थना समय र प्रार्थनाहरू तपाईंको खातामा रहन्छन्। यो फोन फेरि सुरुदेखि सुरु हुन्छ, र तपाईं फेरि साइन इन नगरेसम्म यसका रिमाइन्डरहरू रोकिन्छन्।';
  }

  @override
  String get signOutOffline =>
      'साइन आउट गर्न सकिएन। पठाउन बाँकी केही नहराओस् भनेर आफ्नो इन्टरनेट जडान जाँच गरेर फेरि प्रयास गर्नुहोस्।';

  @override
  String get signOutFailed =>
      'साइन आउट गर्न सकिएन। कृपया पछि फेरि प्रयास गर्नुहोस्।';

  @override
  String get downloadMyData => 'मेरो डाटा डाउनलोड गर्नुहोस्';

  @override
  String get downloadMyDataFailed =>
      'तपाईंको डेटा डाउनलोड गर्न सकिएन। आफ्नो जडान जाँच गरेर फेरि प्रयास गर्नुहोस्।';

  @override
  String get deleteMyAccount => 'मेरो खाता मेटाउनुहोस्';

  @override
  String get deleteAccountConfirmTitle => 'आफ्नो खाता मेटाउने?';

  @override
  String get deleteAccountConfirmBody =>
      'यसले हरेक अभियानबाट तपाईंको नाम, इमेल र रिमाइन्डरहरू हटाउँछ। तपाईंले गर्नुभएका प्रार्थनाहरू हरेक अभियानको कुल संख्यामा गनिइरहनेछन्, तर तपाईंसँग जोडिएका हुने छैनन्। यो फर्काउन सकिँदैन।';

  @override
  String deleteAccountKeepsChampion(String sites) {
    return 'तपाईं $sites को अभियान अगुवा भएकाले तपाईंको खाता रहनेछ।';
  }

  @override
  String get deleteAccountKeepsAdmin =>
      'तपाईं यसलाई Prayer.Tools एडमिन एपमा साइन इन गर्न पनि प्रयोग गर्नुहुने भएकाले खाता रहनेछ।';

  @override
  String get deleteAccountFailed =>
      'तपाईंको खाता मेटाउन सकिएन। आफ्नो जडान जाँच गरेर फेरि प्रयास गर्नुहोस्।';

  @override
  String get accountDeleted => 'तपाईंको डाटा मेटाइयो।';

  @override
  String get accountDeletedKeptOperator =>
      'तपाईंको डाटा मेटाइयो। तपाईं Prayer.Tools अपरेटर भएकाले तपाईंको खाता रहन्छ।';

  @override
  String get accountDeletedKeptTeam =>
      'तपाईंको डाटा मेटाइयो। तपाईं कुनै अभियानको टोलीमा भएकाले तपाईंको खाता रहन्छ। तपाईं एडमिन एपको आफ्नो खाता पृष्ठबाट यसलाई मेटाउन सक्नुहुन्छ।';

  @override
  String get accountDeletedKeptAdminSignIn =>
      'तपाईंको डाटा मेटाइयो। तपाईं यही खाताबाट पासवर्ड वा Apple प्रयोग गरी एडमिन एपमा साइन इन गर्नुहुने भएकाले तपाईंको खाता रहन्छ। तपाईं एडमिन एपको आफ्नो खाता पृष्ठबाट यसलाई मेटाउन सक्नुहुन्छ।';

  @override
  String get accountDeletedKeptRecords =>
      'तपाईंको डाटा मेटाइयो। तपाईंले कुनै अभियानको टोलीमा बनाउनुभएका रेकर्डहरू अझै यससँग जोडिएका भएकाले तपाईंको खाता रहन्छ।';

  @override
  String timeThereAndHere(String time, String place, String localTime) {
    return '$place मा $time · यहाँ $localTime';
  }

  @override
  String get prayerTimesEnded => 'तपाईंका प्रार्थना समयहरू सकिए';

  @override
  String get signUpForMore => 'थप प्रार्थना समयका लागि साइन अप गर्नुहोस्';

  @override
  String get leaveThisCampaign => 'यो अभियान छोड्नुहोस्';

  @override
  String renewTitle(String name) {
    return '$name का लागि प्रार्थना जारी राख्ने?';
  }

  @override
  String get renewBody =>
      'तपाईंका प्रार्थना समयहरू सकिए। प्रार्थना जारी राख्न थप समयका लागि साइन अप गर्नुहोस्, वा अभियान छोड्नुहोस्। तपाईंले गर्नुभएका प्रार्थनाहरू विगतका अभियानहरूमा रहन्छन्।';

  @override
  String get renewNotificationBody =>
      'तपाईंका प्रार्थना समयहरू सकिए। थप समयका लागि साइन अप गर्नुहोस्, वा अभियान छोड्नुहोस्।';

  @override
  String leftCampaign(String name) {
    return 'तपाईंले $name छोड्नुभयो।';
  }

  @override
  String get switchCampaign => 'प्रार्थना गर्न एउटा अभियान छान्नुहोस्';

  @override
  String sharePromptBody(String name) {
    return '$name का लागि प्रार्थना गर्नुभएकोमा धन्यवाद। तपाईंसँग अरू को प्रार्थना गर्न सक्छ? उहाँहरूलाई सामेल हुन निम्तो दिनुहोस्।';
  }

  @override
  String get statsTitle => 'अहिलेसम्मको प्रार्थना';

  @override
  String get statsPeople => 'प्रार्थना गर्न प्रतिबद्ध व्यक्तिहरू';

  @override
  String get statsSignedUpTotal => 'सुरुदेखि साइन अप गर्नेहरू';

  @override
  String get statsCommitments => 'प्रार्थना समयहरू';

  @override
  String get statsPrayers => 'प्रार्थनाहरू';

  @override
  String get statsMinutes => 'प्रार्थनामा बिताएको समय';

  @override
  String get statsTimeCommitted => 'प्रतिबद्ध समय';

  @override
  String get statsGroupPrayers => 'समूहमा गरिएका प्रार्थनाहरू';

  @override
  String get statsPrayingNow => 'अहिले प्रार्थना गर्दै';

  @override
  String get storyTitle => 'कथा वा प्रतिक्रिया साझा गर्नुहोस्';

  @override
  String storyIntro(String site) {
    return 'के परमेश्वरले प्रार्थनाको जवाफ दिनुभएको छ, वा तपाईं साझा गर्न चाहनुहुने केही भइरहेको छ? $site चलाउने टोलीलाई बताउनुहोस्।';
  }

  @override
  String get storyLabel => 'तपाईंको कथा';

  @override
  String get storyPermissions => 'तपाईंको कथा कसरी प्रयोग गर्न सकिन्छ?';

  @override
  String get storyMayPublish => 'यो अभियानले यो कथा प्रकाशित गर्न सक्छ';

  @override
  String get storyMayPlatform =>
      'Prayer.Tools ले यो कथा आफ्ना सञ्चार सामग्रीमा प्रयोग गर्न सक्छ';

  @override
  String get storyNameChoice => 'साझा गरिएमा';

  @override
  String get storyKeepAnonymous => 'मेरो नाम गोप्य राख्नुहोस्';

  @override
  String get storyUseName => 'मेरो नाम प्रयोग गर्नुहोस्';

  @override
  String get storySend => 'कथा पठाउनुहोस्';

  @override
  String get storyDone => 'आफ्नो कथा साझा गर्नुभएकोमा धन्यवाद!';

  @override
  String contactIntro(String site) {
    return '$site चलाउने टोलीलाई लेख्नुहोस्। उहाँहरूले इमेलमार्फत जवाफ दिनुहुनेछ।';
  }

  @override
  String get contactMessage => 'सन्देश';

  @override
  String get contactSend => 'सन्देश पठाउनुहोस्';

  @override
  String get contactDone =>
      'धन्यवाद! तपाईंको सन्देश पठाइयो। टोलीले इमेलमार्फत जवाफ दिनेछ।';

  @override
  String get signupContactInfo => 'सम्पर्क जानकारी';

  @override
  String get signupFirstName => 'पहिलो नाम';

  @override
  String get signupWithApple => 'Apple मार्फत साइन अप गर्नुहोस्';

  @override
  String get signupWithGoogle => 'Google मार्फत साइन अप गर्नुहोस्';

  @override
  String get signupConsentTitle => 'सम्पर्कमा रहनुहोस् (ऐच्छिक)';

  @override
  String consentSiteUpdates(String site) {
    return 'मलाई $site बाट अपडेटहरू पठाउनुहोस्';
  }

  @override
  String get consentPlatformNews =>
      'Prayer.Tools बाट समाचार र GospelAmbition.org बाट समय-समयमा सन्देशहरू प्राप्त गर्नुहोस्';

  @override
  String get requiredQuestions => 'कृपया अनिवार्य प्रश्नहरूको जवाफ दिनुहोस्।';

  @override
  String get questionRequired => 'अनिवार्य';

  @override
  String get chooseOption => 'छान्नुहोस्…';

  @override
  String get optionalHint => 'ऐच्छिक';

  @override
  String get commitmentTitle => 'प्रार्थनाको प्रतिबद्धता';

  @override
  String get whenWillYouPray => 'तपाईं कहिले प्रार्थना गर्नुहुन्छ?';

  @override
  String get howLongWillYouPray => 'तपाईं कति समय प्रार्थना गर्नुहुन्छ?';

  @override
  String get howOften => 'कति पटक?';

  @override
  String get dailyOption => 'हरेक दिन';

  @override
  String get datesOption => 'मिति र समय छान्नुहोस्';

  @override
  String stepOf(String step, String total) {
    return '$total मध्ये चरण $step';
  }

  @override
  String get pickSlots => 'प्रार्थना क्यालेन्डरमा निश्चित मितिहरू छान्नुहोस्';

  @override
  String get pickTime => 'समय';

  @override
  String get pickDate => 'मिति';

  @override
  String get timeOfDay => 'दिनको समय';

  @override
  String get overnight => 'राति';

  @override
  String get morning => 'बिहान';

  @override
  String get afternoon => 'दिउँसो';

  @override
  String get evening => 'साँझ';

  @override
  String get slotOpen => 'कसैको खाँचो छ';

  @override
  String get slotCovered => 'कभर भएको';

  @override
  String get slotSelected => 'तपाईंको छनोट';

  @override
  String get slotCountKey => 'साइन अप गरेका मानिसहरू';

  @override
  String get noUpcomingTimes => 'आगामी कुनै प्रार्थना समय उपलब्ध छैन।';

  @override
  String get pickedTimes => 'तपाईंले क्यालेन्डरमा छान्नुभएका समयहरू';

  @override
  String get prayerSchedule => 'तपाईंको प्रार्थना तालिका';

  @override
  String timesShownIn(String tz) {
    return 'समयहरू $tz अनुसार देखाइएका छन्';
  }

  @override
  String peopleInSlot(String n) {
    return '$n जना प्रार्थना गर्दै';
  }

  @override
  String get todayLabel => 'आज';

  @override
  String get statsTab => 'तथ्याङ्क';

  @override
  String get seeTheStats => 'तथ्याङ्क हेर्नुहोस्';

  @override
  String get shareYourStory => 'आफ्नो कथा साझा गर्नुहोस्';

  @override
  String reportSignedInEmail(String email) {
    return 'जवाफ दिनुपर्‍यो भने हामी $email मा लेख्नेछौं।';
  }

  @override
  String get reportConfidential =>
      'तपाईंको रिपोर्ट र इमेल ठेगाना Prayer.Tools टोलीले मात्र देख्छ, अभियानका आयोजकहरूले देख्दैनन्। रिपोर्ट अरू कामका लागि प्रयोग गरेमा हामी पहिले तपाईंको विवरण हटाउँछौं।';

  @override
  String get signUpWithEmail => 'इमेलबाट साइन अप गर्नुहोस्';

  @override
  String get signupStepBody =>
      'आफ्ना अभियानहरू हरेक फोनमा राख्न र टोलीबाट खबर पाउन साइन अप गर्नुहोस्। तपाईं यो छोड्न पनि सक्नुहुन्छ।';

  @override
  String get campaignUnsubscribed => 'सदस्यता रद्द गरियो';

  @override
  String get rejoinCampaign => 'फेरि सुरु गर्नुहोस्';

  @override
  String get prayerTimePaused => 'रोकिएको';

  @override
  String get pausePrayerTime => 'यो प्रार्थना समय रोक्नुहोस्';

  @override
  String get resumePrayerTime => 'यो प्रार्थना समय फेरि सुरु गर्नुहोस्';

  @override
  String get stopPrayerTime => 'यो प्रार्थना समय अन्त्य गर्नुहोस्';

  @override
  String get prayerTimePausedNote =>
      'रोकिएको: तपाईंले फेरि सुरु नगरेसम्म यो फोनमा वा इमेलबाट कुनै रिमाइन्डर आउने छैन।';

  @override
  String get phoneRemindersOn => 'यो फोनमा रिमाइन्डर: खुला';

  @override
  String get phoneRemindersOff => 'यो फोनमा रिमाइन्डर: बन्द';

  @override
  String get emailRemindersOn => 'इमेलबाट रिमाइन्डर: खुला';

  @override
  String get emailRemindersOff => 'इमेलबाट रिमाइन्डर: बन्द';

  @override
  String get changeNotifications => 'सूचनाहरू बदल्नुहोस्';

  @override
  String get appNotificationsOff =>
      'यस एपमा सूचनाहरू बन्द छन्, त्यसैले तपाईंका प्रार्थना रिमाइन्डरहरू देखिने छैनन्।';

  @override
  String get turnOn => 'खोल्नुहोस्';

  @override
  String get notificationsOnThisPhone => 'यो फोनमा सूचनाहरू';

  @override
  String get prayerRemindersOnThisPhone => 'प्रार्थना रिमाइन्डर र सन्देशहरू';

  @override
  String get prayerRemindersOnThisPhoneHelp =>
      'तपाईंका प्रार्थना समयमा रिमाइन्डर, र तपाईंले पछ्याउनुभएका अभियानहरूबाट सन्देशहरू। एउटा प्रार्थना समयका रिमाइन्डर रोक्न त्यसलाई रोक्नुहोस्।';

  @override
  String get campaignEmailsHeading => 'कुन अभियानहरूले तपाईंलाई इमेल पठाउँछन्';

  @override
  String get campaignEmailsAll => 'सबै अभियानहरू';

  @override
  String get campaignEmailsNone =>
      'अभियान पछ्याएपछि, त्यसले तपाईंलाई इमेल पठाउने कि नपठाउने यहाँ छान्न सक्नुहुन्छ।';

  @override
  String get campaignEmailsAddEmail =>
      'इमेलबाट पनि प्रार्थना रिमाइन्डर पाउन आफ्नो इमेल ठेगानाबाट साइन इन गर्नुहोस्।';

  @override
  String get addToCalendar => 'क्यालेन्डरमा थप्नुहोस्';

  @override
  String get calendarUnavailable => 'तपाईंको क्यालेन्डर खोल्न सकिएन।';

  @override
  String get nameSaved => 'तपाईंको नाम सुरक्षित गरियो।';

  @override
  String get changeEmail => 'इमेल बदल्नुहोस्';

  @override
  String get newEmailAddress => 'नयाँ इमेल ठेगाना';

  @override
  String changeEmailConfirmFirst(String email) {
    return 'पहिले, यो तपाईं नै हो भनी पुष्टि गर्नुहोस्: $email मा पठाइएको ६ अङ्कको कोड लेख्नुहोस्।';
  }

  @override
  String emailChanged(String email) {
    return 'तपाईंको इमेल अब $email हो।';
  }

  @override
  String get accountEmailInAdmin =>
      'यस खाताको इमेल एडमिन एपमा परिवर्तन गरिन्छ।';

  @override
  String get openMyPrayerOnWeb => 'वेबमा “मेरो प्रार्थना” खोल्नुहोस्';

  @override
  String get couldNotSend => 'पठाउन सकिएन। कृपया पछि फेरि प्रयास गर्नुहोस्।';

  @override
  String get couldNotSendOffline =>
      'पठाउन सकिएन। आफ्नो जडान जाँचेर फेरि प्रयास गर्नुहोस्।';

  @override
  String get couldNotLoadTimes =>
      'प्रार्थनाका समय लोड गर्न सकिएन। आफ्नो जडान जाँचेर फेरि प्रयास गर्नुहोस्।';

  @override
  String get signedUpTitle => 'तपाईंले साइन अप गर्नुभयो';

  @override
  String get signedUpThanks => 'प्रार्थनामा हामीसँग सामेल हुनुभएकोमा धन्यवाद!';

  @override
  String calendarFromPrayerTimes(String screen) {
    return 'मिति आफ्नो क्यालेन्डरमा थप्न, त्यसलाई “$screen” मा खोल्नुहोस्।';
  }
}
