// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_strings.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppStringsHi extends AppStrings {
  AppStringsHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'Prayer.Tools';

  @override
  String get home => 'होम';

  @override
  String get pray => 'प्रार्थना';

  @override
  String get campaigns => 'अभियान';

  @override
  String nCampaigns(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अभियान',
      one: '1 अभियान',
      zero: 'कोई अभियान नहीं',
    );
    return '$_temp0';
  }

  @override
  String get searchCampaigns => 'अभियान खोजें';

  @override
  String get prayerTimes => 'प्रार्थना समय';

  @override
  String get yourPrayerTimes => 'आपके प्रार्थना समय';

  @override
  String get settings => 'सेटिंग्स';

  @override
  String get accountSection => 'अकाउंट';

  @override
  String get signInIntro =>
      'साइन इन करें, ताकि आपके अभियान और प्रार्थनाएँ हर फ़ोन पर और prayer.tools पर रहें।';

  @override
  String get signInWithGoogle => 'Google से साइन इन करें';

  @override
  String get signInWithApple => 'Apple से साइन इन करें';

  @override
  String get signInWithEmail => 'ईमेल से साइन इन करें';

  @override
  String get signIn => 'साइन इन करें';

  @override
  String get emailAddress => 'ईमेल पता';

  @override
  String get emailSendCode => 'मुझे कोड भेजें';

  @override
  String emailCodeSent(String email) {
    return 'हमने $email पर 6 अंकों का कोड भेजा है। उसे यहाँ डालें।';
  }

  @override
  String get emailCodeLabel => '6 अंकों का कोड';

  @override
  String get emailCodeWrong =>
      'यह कोड गलत है या इसका समय खत्म हो गया है। इसे जाँचें या नया कोड माँगें।';

  @override
  String get emailCodeTooMany =>
      'बहुत ज़्यादा कोशिशें हुईं। थोड़ी देर रुककर फिर कोशिश करें।';

  @override
  String emailCodeTooManyWait(String wait) {
    return 'बहुत ज़्यादा कोशिशें हुईं। $wait बाद फिर कोशिश करें।';
  }

  @override
  String get emailResendCode => 'नया कोड भेजें';

  @override
  String emailResendCodeIn(String time) {
    return 'नया कोड भेजें ($time)';
  }

  @override
  String get emailUseAnother => 'दूसरा ईमेल इस्तेमाल करें';

  @override
  String get signInNamedNote =>
      'आप जिन अभियानों को फ़ॉलो करते हैं, वे आपका नाम और ईमेल देखेंगे।';

  @override
  String signedInAs(String email) {
    return '$email के रूप में साइन इन';
  }

  @override
  String get signInFailed => 'साइन इन नहीं हो सका। कृपया फिर से प्रयास करें।';

  @override
  String get signInOffline =>
      'साइन इन नहीं हो सका। अपना कनेक्शन जाँचें और फिर से प्रयास करें।';

  @override
  String get signInConfirmOnWeb =>
      'इस खाते की पुष्टि पहले वेबसाइट पर करनी होगी। वहाँ उसी Google या Apple लॉगिन से साइन इन करें, फिर यहाँ दोबारा प्रयास करें।';

  @override
  String get combinedTimesIntro =>
      'वेबसाइट पर एक ऐसे अभियान के लिए आपका प्रार्थना का समय अलग था जिसमें आप दिन-ब-दिन प्रार्थना करते हैं। उसमें हर व्यक्ति का एक ही समय होता है, इसलिए हमने वह समय रखा जिसमें आप आगे थे।';

  @override
  String combinedTimeLine(String campaign, String time) {
    return '$campaign: अब आप $time बजे प्रार्थना करते हैं';
  }

  @override
  String get combinedTimesChange => 'समय बदलें';

  @override
  String get openWebsite => 'वेबसाइट खोलें';

  @override
  String get language => 'भाषा';

  @override
  String get retry => 'फिर से प्रयास करें';

  @override
  String get couldNotLoadCampaignsMessage => 'अभियान लोड नहीं हो सके।';

  @override
  String get selectCampaign => 'एक अभियान चुनें';

  @override
  String get deselect => 'चयन हटाएँ';

  @override
  String get campaign => 'अभियान';

  @override
  String get couldNotLoadCampaignDetailsMessage =>
      'अभियान का विवरण लोड नहीं हो सका।';

  @override
  String get share => 'साझा करें';

  @override
  String get search => 'खोजें';

  @override
  String get appearance => 'रूप-रंग';

  @override
  String get themeSystem => 'सिस्टम';

  @override
  String get themeLight => 'लाइट';

  @override
  String get themeDark => 'डार्क';

  @override
  String get campaignsTab => 'अभियान';

  @override
  String get pauseAndPray => 'रुकें और प्रार्थना करें';

  @override
  String get select => 'चुनें';

  @override
  String get selected => 'चुना गया';

  @override
  String get yes => 'हाँ';

  @override
  String get no => 'नहीं';

  @override
  String get partial => 'आंशिक';

  @override
  String get status => 'स्थिति';

  @override
  String get amen => 'आमीन';

  @override
  String get timerStart => 'प्रार्थना टाइमर शुरू करें';

  @override
  String get timerPause => 'प्रार्थना टाइमर रोकें';

  @override
  String get timerRestart => 'प्रार्थना टाइमर फिर से शुरू करें';

  @override
  String get timerLength => 'चुनें कि कितनी देर प्रार्थना करनी है';

  @override
  String get timerDone => 'पूरा हुआ';

  @override
  String timerMin(int n) {
    return '$n मिनट';
  }

  @override
  String get timerSound => 'समय पूरा होने पर ध्वनि';

  @override
  String get timerNotificationBody => 'आपका प्रार्थना का समय पूरा हुआ।';

  @override
  String get groupQuestion => 'क्या आप समूह में प्रार्थना कर रहे हैं?';

  @override
  String get groupTellUs => 'हमें बताएँ कितने लोग हैं';

  @override
  String get groupCount => 'कितने लोगों ने एक साथ प्रार्थना की (आप सहित)?';

  @override
  String get groupSubmit => 'भेजें';

  @override
  String get groupThanks => 'धन्यवाद! आपके समूह की प्रार्थनाएँ गिन ली गई हैं।';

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

    return '$minString से $maxString तक की कोई संख्या दर्ज करें।';
  }

  @override
  String get noCampaignSelected =>
      'प्रार्थना शुरू करने के लिए एक अभियान चुनें।';

  @override
  String get couldNotLoadPrayerContent => 'प्रार्थना सामग्री लोड नहीं हो सकी।';

  @override
  String get noPrayerContentAvailable => 'इस दिन के लिए कोई प्रार्थना नहीं है।';

  @override
  String get prayerThankYouTitle => 'प्रार्थना करने के लिए धन्यवाद';

  @override
  String get prayedToday => 'आज प्रार्थना की';

  @override
  String get pictureCreditLabel => 'चित्र का श्रेय';

  @override
  String get clearSearchLabel => 'खोज साफ़ करें';

  @override
  String get forwardLabel => 'आगे';

  @override
  String get prayerRecordedAnnouncement => 'प्रार्थना दर्ज की गई';

  @override
  String prayingWithYou(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count लोग अभी प्रार्थना कर रहे हैं',
      one: '1 व्यक्ति अभी प्रार्थना कर रहा है',
    );
    return '$_temp0';
  }

  @override
  String get newPrayerTime => 'नया प्रार्थना समय';

  @override
  String get editPrayerTime => 'प्रार्थना समय बदलें';

  @override
  String signUpToPray(String name) {
    return 'आप $name के लिए कब प्रार्थना करेंगे?';
  }

  @override
  String prayerTimeNumber(int n) {
    return 'प्रार्थना समय $n';
  }

  @override
  String get addAnotherTime => 'एक और समय जोड़ें';

  @override
  String get removeThisTime => 'यह समय हटाएँ';

  @override
  String get timezone => 'समय क्षेत्र';

  @override
  String get save => 'सहेजें';

  @override
  String get time => 'समय';

  @override
  String get daysOfWeek => 'सप्ताह के दिन';

  @override
  String get everyDay => 'हर दिन';

  @override
  String get noDaysSelected => 'कोई दिन नहीं चुना गया';

  @override
  String get changeNotSaved =>
      'एक बदलाव Prayer.Tools पर सहेजा नहीं जा सका, इसलिए उसे वापस ले लिया गया।';

  @override
  String get prayerTimeNotSavedEnded =>
      'यह अभियान समाप्त हो गया है, इसलिए प्रार्थना समय सहेजा नहीं गया।';

  @override
  String get prayerTimeNotSavedLimit =>
      'एक अभियान में अधिकतम 24 प्रार्थना समय हो सकते हैं, इसलिए यह समय सहेजा नहीं गया।';

  @override
  String get prayerTimeLimitReached =>
      'इस अभियान में 24 प्रार्थना समय हैं, जो अधिकतम सीमा है।';

  @override
  String get prayerTimeSaved => 'प्रार्थना समय सहेजा गया।';

  @override
  String monthlyOnDay(int day) {
    String _temp0 = intl.Intl.pluralLogic(
      day,
      locale: localeName,
      other: 'हर महीने की $day तारीख',
      one: 'हर महीने की 1 तारीख',
    );
    return '$_temp0';
  }

  @override
  String monthlyOnWeekday(String weekday) {
    return 'हर महीने का पहला $weekday';
  }

  @override
  String get onChosenDates => 'चुनी हुई तिथियों पर';

  @override
  String get dayOfMonth => 'महीने का दिन';

  @override
  String get prayerLength => 'कितनी देर';

  @override
  String minutesLabel(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes मिनट',
      one: '1 मिनट',
    );
    return '$_temp0';
  }

  @override
  String get reminderNotificationTitle => 'प्रार्थना का समय';

  @override
  String get reminderNotificationBody =>
      'आज की प्रार्थना शुरू करने के लिए Prayer.Tools खोलें।';

  @override
  String get notifications => 'सूचनाएँ';

  @override
  String get notificationsDisabledStatus =>
      'सूचनाएँ बंद हैं, इसलिए आपके प्रार्थना रिमाइंडर नहीं दिखेंगे।';

  @override
  String get notificationsHowToEnable =>
      'सेटिंग्स खोलने के लिए नीचे टैप करें, फिर Prayer.Tools के लिए सूचनाओं की अनुमति दें।';

  @override
  String get exactAlarmsDisabledStatus =>
      'Prayer.Tools को सटीक अलार्म की अनुमति नहीं है, इसलिए आपके प्रार्थना रिमाइंडर कुछ मिनट देर से आ सकते हैं।';

  @override
  String get allowExactAlarms => 'सटीक अलार्म की अनुमति दें';

  @override
  String get exactAlarmsPromptBody =>
      'प्रार्थना रिमाइंडर ठीक समय पर पाने के लिए Prayer.Tools को सटीक अलार्म इस्तेमाल करने की अनुमति दें।';

  @override
  String get allow => 'अनुमति दें';

  @override
  String get notNow => 'अभी नहीं';

  @override
  String get enableNotifications => 'सूचनाएँ चालू करें';

  @override
  String get openSettings => 'सेटिंग्स खोलें';

  @override
  String get wizardWelcomeTitle => 'Prayer.Tools में आपका स्वागत है';

  @override
  String get wizardWelcomeBody =>
      'Prayer.Tools आपको स्थानों और जनसमूहों के लिए प्रार्थना अभियानों से जुड़ने में मदद करता है। हम आपको एक अभियान और प्रार्थना का समय चुनने में मदद करेंगे।';

  @override
  String get wizardGetStarted => 'शुरू करें';

  @override
  String get wizardChooseCampaignTitle => 'एक अभियान चुनें';

  @override
  String wizardConfirmCampaignTitle(String name) {
    return '$name के लिए प्रार्थना करें?';
  }

  @override
  String get wizardConfirmCampaignBody =>
      'हम आपको इस अभियान की प्रार्थनाएँ दिखाएँगे। फिर चुनें कि आप कब प्रार्थना करेंगे। आप इसे बाद में बदल सकते हैं।';

  @override
  String get wizardPrayerTimeTitle => 'प्रार्थना का समय चुनें';

  @override
  String wizardPrayerTimeBody(String name) {
    return 'आप $name के लिए कब प्रार्थना करेंगे? हम आपको इस फ़ोन पर याद दिला सकते हैं।';
  }

  @override
  String get back => 'पीछे';

  @override
  String get continueLabel => 'आगे बढ़ें';

  @override
  String get skip => 'छोड़ें';

  @override
  String get enableNotificationsPromptBody =>
      'ये अपडेट अपने फ़ोन पर भी पाने के लिए सूचनाएँ चालू करें।';

  @override
  String get enableNotificationsButton => 'सूचनाएँ चालू करें';

  @override
  String get signUp => 'साइन अप करें';

  @override
  String shareMessage(String name) {
    return 'मेरे साथ $name के लिए प्रार्थना करें — Prayer.Tools ऐप पाएँ:';
  }

  @override
  String get shareLink => 'लिंक साझा करें';

  @override
  String scanToPray(String name) {
    return 'ऐप पाने और $name के लिए प्रार्थना करने के लिए स्कैन करें';
  }

  @override
  String appVersion(String version) {
    return 'संस्करण $version';
  }

  @override
  String get previousDay => 'पिछला दिन';

  @override
  String get nextDay => 'अगला दिन';

  @override
  String get pressBackAgainToExit => 'बाहर निकलने के लिए फिर से बैक दबाएँ';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get chooseCampaign => 'एक अभियान चुनें';

  @override
  String get addAnotherCampaign => 'एक और अभियान जोड़ें';

  @override
  String get moreActions => 'और विकल्प';

  @override
  String campaignEndedTitle(String name) {
    return '$name समाप्त हो गया';
  }

  @override
  String get campaignEndedThanks =>
      'प्रार्थना करने के लिए धन्यवाद। इस अभियान के लिए आपकी हर प्रार्थना सुनी गई।';

  @override
  String prayersCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count प्रार्थनाएँ',
      one: '1 प्रार्थना',
    );
    return '$_temp0';
  }

  @override
  String get seeHowItWent => 'देखें कैसा रहा';

  @override
  String get clearFromHome => 'होम से हटाएँ';

  @override
  String get pastCampaigns => 'पिछले अभियान';

  @override
  String get noPastCampaigns =>
      'जिन अभियानों के लिए आपने प्रार्थना की, वे समाप्त होने या आपके छोड़ने के बाद यहाँ दिखते हैं।';

  @override
  String get showAsGrid => 'ग्रिड में दिखाएँ';

  @override
  String get showAsCarousel => 'कैरोसेल में दिखाएँ';

  @override
  String removeCampaignTitle(String name) {
    return '$name के लिए प्रार्थना करना बंद करें?';
  }

  @override
  String get removeCampaignBody =>
      'यह आपकी होम स्क्रीन से हट जाएगा। आप इसे कभी भी फिर से जोड़ सकते हैं।';

  @override
  String lastPrayerTimeIntro(String name) {
    return 'यह $name के लिए आपका अंतिम प्रार्थना समय है।';
  }

  @override
  String removeCampaignPrayerTimes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'इसके $count प्रार्थना समय हटा दिए जाएँगे।',
      one: 'इसका प्रार्थना समय हटा दिया जाएगा।',
    );
    return '$_temp0';
  }

  @override
  String get stopPraying => 'प्रार्थना बंद करें';

  @override
  String get noPrayerTimesYet => 'अभी कोई प्रार्थना समय नहीं';

  @override
  String get reminderCampaign => 'अभियान';

  @override
  String get sortEarliestFirst => 'सबसे पहले वाला पहले';

  @override
  String get sortByCampaign => 'अभियान के अनुसार';

  @override
  String get noCampaignsForPrayerTime =>
      'प्रार्थना समय के लिए साइन अप करने हेतु एक अभियान चुनें।';

  @override
  String reminderNotificationBodyForGroup(String name) {
    return '$name के लिए प्रार्थना करने के लिए Prayer.Tools खोलें।';
  }

  @override
  String prayForNextGroup(String name) {
    return '$name के लिए प्रार्थना करें';
  }

  @override
  String get map => 'नक्शा';

  @override
  String get filters => 'फ़िल्टर';

  @override
  String get allLanguages => 'सभी भाषाएँ';

  @override
  String get allStatuses => 'सभी स्थितियाँ';

  @override
  String nSelected(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count चुने गए',
      one: '1 चुना गया',
      zero: 'कुछ नहीं चुना',
    );
    return '$_temp0';
  }

  @override
  String get clear => 'साफ़ करें';

  @override
  String get done => 'हो गया';

  @override
  String get clearFilters => 'फ़िल्टर साफ़ करें';

  @override
  String get chooseDay => 'एक दिन चुनें';

  @override
  String dayNumber(int day) {
    return 'दिन $day';
  }

  @override
  String dayOfTotal(int day, int total) {
    return '$total में से दिन $day';
  }

  @override
  String dayLocked(int day) {
    return 'दिन $day, अभी नहीं खुला';
  }

  @override
  String dayPrayed(int day) {
    return 'दिन $day, प्रार्थना की';
  }

  @override
  String get startsTomorrow => 'कल शुरू होगा';

  @override
  String startsInDays(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिनों में शुरू होगा',
    );
    return '$_temp0';
  }

  @override
  String get campaignNotStartedTitle => 'यह अभियान अभी शुरू नहीं हुआ है';

  @override
  String campaignNotStartedTomorrow(String date) {
    return 'यह $date को शुरू होगा, यानी कल। इसकी पहली प्रार्थना उसी दिन यहाँ होगी।';
  }

  @override
  String campaignNotStartedBody(String date, num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'यानी $days दिनों में',
    );
    return 'यह $date को शुरू होगा, $_temp0। इसकी पहली प्रार्थना उसी दिन यहाँ होगी।';
  }

  @override
  String get campaignNotStartedBodyUndated =>
      'इसकी पहली प्रार्थना इसके शुरू होने के दिन यहाँ होगी।';

  @override
  String get seeCampaignDetails => 'अभियान देखें';

  @override
  String campaignEndedNote(String date) {
    return 'यह अभियान $date को समाप्त हुआ। आप अब भी इसकी प्रार्थनाएँ पढ़ सकते हैं।';
  }

  @override
  String get campaignEndedNoteUndated =>
      'यह अभियान समाप्त हो गया है। आप अब भी इसकी प्रार्थनाएँ पढ़ सकते हैं।';

  @override
  String get campaignFinishedNote =>
      'आपने इस अभियान के हर दिन प्रार्थना की है। आप उन्हें यहाँ फिर से पढ़ सकते हैं।';

  @override
  String get details => 'विवरण';

  @override
  String get landingTab => 'अभियान';

  @override
  String get aboutTab => 'परिचय';

  @override
  String get campaignType => 'प्रकार';

  @override
  String get allTypes => 'सभी प्रकार';

  @override
  String get templateRamadan => 'रमज़ान';

  @override
  String get templateCrisis => 'संकट';

  @override
  String get templateOngoing => 'निरंतर';

  @override
  String get templateOther => 'अन्य';

  @override
  String get stateUpcoming => 'आगामी';

  @override
  String get stateActive => 'अभी जारी';

  @override
  String get stateEnded => 'समाप्त';

  @override
  String get campaignFinished => 'पूरा हुआ';

  @override
  String get campaignUnavailable => 'अब उपलब्ध नहीं';

  @override
  String get removeCampaign => 'हटाएँ';

  @override
  String get prayerLanguage => 'भाषा';

  @override
  String get prayerLanguageHint =>
      'वह भाषा जिसमें ऐप और उसकी प्रार्थनाएँ दिखाई जाती हैं। जिस अभियान के लिए आपने अलग भाषा चुनी है, वह वही रखेगा।';

  @override
  String get sameAsApp => 'ऐप जैसी';

  @override
  String get sortBy => 'क्रम';

  @override
  String get sortStartingSoonest => 'सबसे जल्द शुरू होने वाले';

  @override
  String get sortFurthestFromGoal => 'लक्ष्य से सबसे दूर';

  @override
  String get sortAlphabetical => 'वर्णानुक्रम';

  @override
  String startsOn(String date) {
    return '$date से शुरू';
  }

  @override
  String endedOn(String date) {
    return '$date को समाप्त';
  }

  @override
  String liveUntil(String date) {
    return 'अभी जारी · $date तक';
  }

  @override
  String get liveNow => 'अभी जारी';

  @override
  String get startAnyDay => 'किसी भी दिन शुरू करें';

  @override
  String progressPeople(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n लोग प्रार्थना के लिए प्रतिबद्ध',
      one: '$n व्यक्ति प्रार्थना के लिए प्रतिबद्ध',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleUpcoming(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n लोगों ने साइन अप किया',
      one: '$n व्यक्ति ने साइन अप किया',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleEnded(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n लोगों ने प्रार्थना की',
      one: '$n व्यक्ति ने प्रार्थना की',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleTarget(String n, String target) {
    return '$target में से $n लोग प्रार्थना के लिए प्रतिबद्ध';
  }

  @override
  String progressPeopleTargetUpcoming(String n, String target) {
    return '$target में से $n लोगों ने साइन अप किया';
  }

  @override
  String progressPeopleTargetEnded(String n, String target) {
    return '$target में से $n लोगों ने प्रार्थना की';
  }

  @override
  String progressPrayerTime(String minutes, String target) {
    return 'प्रतिदिन $target में से $minutes प्रार्थना';
  }

  @override
  String progressCoverage(String percent) {
    return '$percent% समय प्रार्थना से कवर हुआ';
  }

  @override
  String weekNumber(String n) {
    return 'सप्ताह $n';
  }

  @override
  String weekOfTotal(String n, String total) {
    return '$total में से सप्ताह $n';
  }

  @override
  String monthNumber(String n) {
    return 'महीना $n';
  }

  @override
  String monthOfTotal(String n, String total) {
    return '$total में से महीना $n';
  }

  @override
  String daysLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n दिन शेष',
      one: '$n दिन शेष',
    );
    return '$_temp0';
  }

  @override
  String weeksLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n सप्ताह शेष',
      one: '$n सप्ताह शेष',
    );
    return '$_temp0';
  }

  @override
  String monthsLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n महीने शेष',
      one: '$n महीना शेष',
    );
    return '$_temp0';
  }

  @override
  String get lastDay => 'अंतिम दिन';

  @override
  String get lastWeek => 'अंतिम सप्ताह';

  @override
  String get lastMonth => 'अंतिम महीना';

  @override
  String sinceDate(String date) {
    return '$date से';
  }

  @override
  String peoplePrayingNow(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n लोग अभी प्रार्थना कर रहे हैं',
      one: '$n व्यक्ति अभी प्रार्थना कर रहा है',
    );
    return '$_temp0';
  }

  @override
  String get landingGoalTitle => 'हमारी प्रगति';

  @override
  String get landingWhyTitle => 'हम प्रार्थना क्यों करते हैं';

  @override
  String get landingAboutTitle => 'इस अभियान के बारे में';

  @override
  String get landingAboutTitleRamadan => 'रमज़ान के बारे में';

  @override
  String get landingStoriesTitle => 'कहानियाँ';

  @override
  String get landingHowTitle => 'यह कैसे काम करता है';

  @override
  String get landingSignupTitle => 'प्रार्थना के लिए साइन अप करें';

  @override
  String get landingSignupIntro =>
      'प्रार्थना का एक समय चुनें और रिमाइंडर प्राप्त करें।';

  @override
  String get landingTodayTitle => 'आज की प्रार्थना';

  @override
  String get continuePraying => 'पढ़ते रहें और प्रार्थना करें';

  @override
  String get landingShareTitle => 'दूसरों को प्रार्थना के लिए आमंत्रित करें';

  @override
  String get landingShareBody =>
      'जब मित्र मिलकर प्रार्थना करते हैं, तो प्रार्थना बढ़ती है। यह अभियान किसी ऐसे व्यक्ति के साथ साझा करें जो आपके साथ जुड़ना चाहेगा।';

  @override
  String get landingContactTitle => 'हमसे संपर्क करें';

  @override
  String get landingContactBody =>
      'इस अभियान के बारे में कोई प्रश्न है, या प्रार्थना सामग्री में कोई गलती मिली? हमें संदेश भेजें।';

  @override
  String get landingSideNow => 'अभी ये भी जारी हैं';

  @override
  String get landingSideSoon => 'जल्द आने वाले';

  @override
  String get storyAnonymous => 'गुमनाम';

  @override
  String signedUpSince(num count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$date से $count लोगों ने साइन अप किया है',
      one: '$date से 1 व्यक्ति ने साइन अप किया है',
    );
    return '$_temp0';
  }

  @override
  String get aboutTogetherTitle => 'हम मिलकर प्रार्थना क्यों करते हैं';

  @override
  String get aboutPrayerToolsTitle => 'Prayer.Tools क्यों';

  @override
  String get aboutPrayerToolsBody =>
      'Prayer.Tools प्रार्थना के द्वारा चेलापन के लिए है। प्रार्थना उन लोगों और स्थानों को बदलती है जिनके लिए हम प्रार्थना करते हैं, और प्रार्थना करते हुए यह हमें भी बदलती है। हमने प्रार्थना अभियान इसलिए बनाए ताकि जिस किसी के मन में किसी जनसमूह, स्थान या घटना के लिए बोझ है, वह दूसरों को प्रार्थना के लिए इकट्ठा कर सके, और उन्हें ऐसे तरीकों से प्रार्थना करने में मदद कर सके जो बाइबल पर आधारित भी हों और रणनीतिक भी।\n\nPrayer.Tools हर अभियान के लिए निःशुल्क है। यह स्वर्गीय अर्थव्यवस्था पर चलता है: लोग अपना समय, कौशल और धन देते हैं ताकि दूसरे इन साधनों का सेंतमेंत उपयोग कर सकें, ठीक वैसे ही जैसे हमने सेंतमेंत पाया है (मत्ती 10:8)। यदि ये साधन आपको प्रार्थना करने में मदद करते हैं, तो आप दान देकर इसका हिस्सा बन सकते हैं।';

  @override
  String get betweenThanks => 'प्रार्थना करने के लिए धन्यवाद';

  @override
  String get betweenEnded => 'यह अभियान समाप्त हो गया है।';

  @override
  String get betweenCtaDefault => 'जारी रखें';

  @override
  String betweenKeepPraying(String campaign) {
    return '$campaign के साथ प्रार्थना जारी रखें';
  }

  @override
  String betweenStillPraying(String campaign) {
    return 'आप अभी भी $campaign के साथ प्रार्थना कर रहे हैं।';
  }

  @override
  String get betweenGuide => 'प्रार्थना सामग्री पढ़ें';

  @override
  String get betweenResults => 'अंतिम परिणाम';

  @override
  String betweenAgainTitle(String campaign) {
    return '$campaign फिर से चल रहा है';
  }

  @override
  String get betweenNotifyTitle => 'यह अभियान फिर से चलने पर मुझे सूचित करें';

  @override
  String get betweenNotifyButton => 'मुझे सूचित करें';

  @override
  String get notifyAsked =>
      'यह अभियान फिर से चलेगा तो हम इस फ़ोन पर सूचना भेजेंगे।';

  @override
  String get notifyAskedEmail =>
      'यह अभियान फिर से चलेगा तो हम आपको सूचना और ईमेल भेजेंगे।';

  @override
  String get notifyAddEmail => 'मुझे ईमेल भी करें';

  @override
  String notifyEmailNote(String email, String site) {
    return 'हम $email पर भी लिखेंगे, और $site आपको अपने समाचार भेज सकता है।';
  }

  @override
  String notifyEmailIntro(String site) {
    return 'यह अभियान फिर से चलेगा तो हम आपको ईमेल करेंगे, और $site आपको अपने समाचार भेज सकता है। आपका ईमेल आपको साइन इन भी करता है, ताकि आपके अभियान और प्रार्थनाएँ सुरक्षित रहें।';
  }

  @override
  String get notifyOffline =>
      'आपका अनुरोध नहीं भेजा जा सका। अपना कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get notifyFailed =>
      'आपका अनुरोध नहीं भेजा जा सका। कृपया बाद में फिर कोशिश करें।';

  @override
  String get openCampaign => 'और जानें';

  @override
  String get feedback => 'प्रतिक्रिया';

  @override
  String get sendFeedback => 'प्रतिक्रिया भेजें';

  @override
  String get feedbackIntro =>
      'कोई समस्या दिखी या कोई सुझाव है? Prayer.Tools टीम को बताएँ।';

  @override
  String get feedbackProblem => 'समस्या';

  @override
  String get feedbackIdea => 'सुझाव';

  @override
  String get feedbackProblemLabel => 'क्या गड़बड़ हुई?';

  @override
  String get feedbackIdeaLabel => 'आपका सुझाव क्या है?';

  @override
  String get feedbackYourName => 'आपका नाम';

  @override
  String get feedbackYourEmail => 'आपका ईमेल (वैकल्पिक)';

  @override
  String get feedbackEmailHint => 'ताकि हम आपको जवाब दे सकें';

  @override
  String get feedbackSend => 'भेजें';

  @override
  String get feedbackScreenshot => 'इस स्क्रीन का स्क्रीनशॉट';

  @override
  String get feedbackIncludeScreenshot => 'स्क्रीनशॉट जोड़ें';

  @override
  String get feedbackScreenshotHint => 'उस स्क्रीन का जिस पर आप थे';

  @override
  String get feedbackDetailsIncluded =>
      'आपके ऐप का संस्करण, डिवाइस का मॉडल और वह स्क्रीन जिस पर आप थे, इसके साथ भेजे जाते हैं, ताकि हम इसकी जाँच कर सकें।';

  @override
  String get feedbackSent => 'धन्यवाद! आपकी प्रतिक्रिया भेज दी गई।';

  @override
  String get feedbackOffline =>
      'आपकी प्रतिक्रिया भेजी नहीं जा सकी। अपना कनेक्शन जाँचें और फिर से प्रयास करें।';

  @override
  String get feedbackTooMany =>
      'आपने थोड़े समय में कई बार भेजा है। कृपया एक मिनट बाद फिर से प्रयास करें।';

  @override
  String get feedbackInvalidEmail => 'कृपया अपना ईमेल पता जाँचें।';

  @override
  String get feedbackFailed =>
      'आपकी प्रतिक्रिया भेजी नहीं जा सकी। कृपया बाद में फिर से प्रयास करें।';

  @override
  String prayedMinutes(int minutes) {
    return '$minutes मिनट';
  }

  @override
  String prayedHours(int hours) {
    return '$hours घंटे';
  }

  @override
  String prayedHoursMinutes(int hours, int minutes) {
    return '$hours घंटे $minutes मिनट';
  }

  @override
  String get landingHowStep1 => 'प्रार्थना के लिए साइन अप करें';

  @override
  String get landingHowStep2 => 'रिमाइंडर प्राप्त करें';

  @override
  String get landingHowStep3 => 'प्रार्थना में समय बिताएँ';

  @override
  String get landingHowStep4 => 'प्रार्थना करते हुए परमेश्वर से मिलें';

  @override
  String get reportCampaign => 'इस अभियान की रिपोर्ट करें';

  @override
  String reportIntro(String name) {
    return 'Prayer.Tools टीम को बताएँ कि $name में क्या गलत है। टीम इसकी जाँच करेगी।';
  }

  @override
  String get reportReason => 'आप इसकी रिपोर्ट क्यों कर रहे हैं?';

  @override
  String get reportNotPrayer => 'यह असली प्रार्थना अभियान नहीं है';

  @override
  String get reportHarmful => 'आपत्तिजनक या हानिकारक सामग्री';

  @override
  String get reportSpam => 'स्पैम या धोखाधड़ी';

  @override
  String get reportOther => 'कुछ और';

  @override
  String get reportNote => 'क्या कुछ और है जो हमें जानना चाहिए? (वैकल्पिक)';

  @override
  String get reportNoteRequired => 'क्या गलत है?';

  @override
  String get reportSend => 'रिपोर्ट भेजें';

  @override
  String get reportSent => 'धन्यवाद। आपकी रिपोर्ट भेज दी गई।';

  @override
  String get reportOffline =>
      'आपकी रिपोर्ट भेजी नहीं जा सकी। अपना कनेक्शन जाँचें और फिर से प्रयास करें।';

  @override
  String get reportFailed =>
      'आपकी रिपोर्ट भेजी नहीं जा सकी। कृपया बाद में फिर से प्रयास करें।';

  @override
  String get giveToPrayerTools => 'Prayer.Tools को दान दें';

  @override
  String get privacyPolicy => 'गोपनीयता नीति';

  @override
  String get couldNotOpenLink =>
      'पेज नहीं खुल सका। अपना कनेक्शन जाँचें और फिर से प्रयास करें।';

  @override
  String get signOut => 'साइन आउट करें';

  @override
  String signOutConfirm(String email) {
    return '$email से साइन आउट करें?\n\nआपके अभियान, प्रार्थना समय और प्रार्थनाएँ आपके अकाउंट में बनी रहती हैं। यह फ़ोन फिर से शुरुआत से शुरू होगा, और जब तक आप फिर से साइन इन नहीं करते, इसके रिमाइंडर बंद रहेंगे।';
  }

  @override
  String get signOutOffline =>
      'साइन आउट नहीं हो सका। अपना कनेक्शन जाँचें और फिर से प्रयास करें, ताकि भेजे जाने की प्रतीक्षा में रखी कोई चीज़ खो न जाए।';

  @override
  String get signOutFailed =>
      'साइन आउट नहीं हो सका। कृपया बाद में फिर से प्रयास करें।';

  @override
  String get downloadMyData => 'मेरा डेटा डाउनलोड करें';

  @override
  String get downloadMyDataFailed =>
      'आपका डेटा डाउनलोड नहीं हो सका। अपना कनेक्शन जाँचें और फिर से कोशिश करें।';

  @override
  String get deleteMyAccount => 'मेरा खाता हटाएँ';

  @override
  String get deleteAccountConfirmTitle => 'अपना खाता हटाएँ?';

  @override
  String get deleteAccountConfirmBody =>
      'इससे हर अभियान से आपका नाम, ईमेल और रिमाइंडर हट जाएँगे। आपकी की हुई प्रार्थनाएँ हर अभियान के कुल योग में गिनी जाती रहेंगी, लेकिन वे आपसे जुड़ी नहीं रहेंगी। इसे पूर्ववत नहीं किया जा सकता।';

  @override
  String deleteAccountKeepsChampion(String sites) {
    return 'आपका खाता बना रहेगा क्योंकि आप $sites के अभियान संचालक हैं।';
  }

  @override
  String get deleteAccountKeepsAdmin =>
      'आपका खाता बना रहेगा क्योंकि आप इससे Prayer.Tools एडमिन ऐप में भी साइन इन करते हैं।';

  @override
  String get deleteAccountFailed =>
      'आपका खाता हटाया नहीं जा सका। अपना कनेक्शन जाँचें और फिर से कोशिश करें।';

  @override
  String get accountDeleted => 'आपका डेटा हटा दिया गया है।';

  @override
  String get accountDeletedKeptOperator =>
      'आपका डेटा हटा दिया गया है। आपका अकाउंट बना रहेगा, क्योंकि आप Prayer.Tools ऑपरेटर हैं।';

  @override
  String get accountDeletedKeptTeam =>
      'आपका डेटा हटा दिया गया है। आपका अकाउंट बना रहेगा, क्योंकि आप किसी अभियान की टीम में हैं। आप इसे एडमिन ऐप में अपने अकाउंट पेज से हटा सकते हैं।';

  @override
  String get accountDeletedKeptAdminSignIn =>
      'आपका डेटा हटा दिया गया है। आपका अकाउंट बना रहेगा, क्योंकि आप इसके द्वारा पासवर्ड या Apple से एडमिन ऐप में साइन इन करते हैं। आप इसे एडमिन ऐप में अपने अकाउंट पेज से हटा सकते हैं।';

  @override
  String get accountDeletedKeptRecords =>
      'आपका डेटा हटा दिया गया है। आपका अकाउंट बना रहेगा, क्योंकि किसी अभियान की टीम में रहते हुए आपके बनाए गए रिकॉर्ड अभी भी इससे जुड़े हैं।';

  @override
  String timeThereAndHere(String time, String place, String localTime) {
    return '$place में $time · यहाँ $localTime';
  }

  @override
  String get prayerTimesEnded => 'आपके प्रार्थना समय समाप्त हो गए हैं';

  @override
  String get signUpForMore => 'और प्रार्थना समयों के लिए साइन अप करें';

  @override
  String get leaveThisCampaign => 'इस अभियान को छोड़ें';

  @override
  String renewTitle(String name) {
    return '$name के लिए प्रार्थना जारी रखें?';
  }

  @override
  String get renewBody =>
      'आपके प्रार्थना समय समाप्त हो गए हैं। प्रार्थना जारी रखने के लिए और समयों के लिए साइन अप करें, या अभियान छोड़ दें। आपकी प्रार्थनाएँ आपके पिछले अभियानों में बनी रहती हैं।';

  @override
  String get renewNotificationBody =>
      'आपके प्रार्थना समय समाप्त हो गए हैं। और समयों के लिए साइन अप करें, या अभियान छोड़ दें।';

  @override
  String leftCampaign(String name) {
    return 'आपने $name छोड़ दिया।';
  }

  @override
  String get switchCampaign => 'प्रार्थना के लिए एक अभियान चुनें';

  @override
  String sharePromptBody(String name) {
    return '$name के लिए प्रार्थना करने के लिए धन्यवाद। और कौन आपके साथ प्रार्थना कर सकता है? उन्हें जुड़ने के लिए आमंत्रित करें।';
  }

  @override
  String get statsTitle => 'अब तक की प्रार्थना';

  @override
  String get statsPeople => 'प्रार्थना के लिए प्रतिबद्ध लोग';

  @override
  String get statsSignedUpTotal => 'शुरुआत से साइन अप करने वाले';

  @override
  String get statsCommitments => 'प्रार्थना समय';

  @override
  String get statsPrayers => 'प्रार्थनाएँ';

  @override
  String get statsMinutes => 'प्रार्थना में बिताया समय';

  @override
  String get statsTimeCommitted => 'समर्पित समय';

  @override
  String get statsGroupPrayers => 'समूहों में की गई प्रार्थनाएँ';

  @override
  String get statsPrayingNow => 'अभी प्रार्थना कर रहे हैं';

  @override
  String get storyTitle => 'कोई कहानी या प्रतिक्रिया साझा करें';

  @override
  String storyIntro(String site) {
    return 'क्या परमेश्वर ने प्रार्थना का उत्तर दिया है, या कुछ ऐसा हो रहा है जो आप बताना चाहते हैं? $site की टीम को बताएँ।';
  }

  @override
  String get storyLabel => 'आपकी कहानी';

  @override
  String get storyPermissions => 'आपकी कहानी का उपयोग कैसे किया जा सकता है?';

  @override
  String get storyMayPublish => 'यह अभियान इस कहानी को प्रकाशित कर सकता है';

  @override
  String get storyMayPlatform =>
      'Prayer.Tools इस कहानी का उपयोग अपने संचार में कर सकता है';

  @override
  String get storyNameChoice => 'यदि इसे साझा किया जाए';

  @override
  String get storyKeepAnonymous => 'मेरा नाम गुप्त रखें';

  @override
  String get storyUseName => 'मेरा नाम उपयोग करें';

  @override
  String get storySend => 'कहानी भेजें';

  @override
  String get storyDone => 'अपनी कहानी साझा करने के लिए धन्यवाद!';

  @override
  String contactIntro(String site) {
    return '$site की टीम को लिखें। वे ईमेल द्वारा उत्तर देंगे।';
  }

  @override
  String get contactMessage => 'संदेश';

  @override
  String get contactSend => 'संदेश भेजें';

  @override
  String get contactDone =>
      'धन्यवाद! आपका संदेश भेज दिया गया है। टीम ईमेल द्वारा उत्तर देगी।';

  @override
  String get signupContactInfo => 'संपर्क जानकारी';

  @override
  String get signupFirstName => 'पहला नाम';

  @override
  String get signupWithApple => 'Apple के साथ साइन अप करें';

  @override
  String get signupWithGoogle => 'Google के साथ साइन अप करें';

  @override
  String get signupConsentTitle => 'संपर्क में रहें (वैकल्पिक)';

  @override
  String consentSiteUpdates(String site) {
    return 'मुझे $site से अपडेट भेजें';
  }

  @override
  String get consentPlatformNews =>
      'Prayer.Tools से समाचार और GospelAmbition.org से समय-समय पर सूचनाएँ प्राप्त करें';

  @override
  String get requiredQuestions => 'कृपया आवश्यक प्रश्नों के उत्तर दें।';

  @override
  String get questionRequired => 'आवश्यक';

  @override
  String get chooseOption => 'चुनें…';

  @override
  String get optionalHint => 'वैकल्पिक';

  @override
  String get commitmentTitle => 'प्रार्थना की प्रतिबद्धता';

  @override
  String get whenWillYouPray => 'आप कब प्रार्थना करेंगे?';

  @override
  String get howLongWillYouPray => 'आप कितनी देर प्रार्थना करेंगे?';

  @override
  String get howOften => 'कितनी बार?';

  @override
  String get dailyOption => 'प्रतिदिन';

  @override
  String get datesOption => 'तिथियाँ और समय चुनें';

  @override
  String stepOf(String step, String total) {
    return '$total में से चरण $step';
  }

  @override
  String get pickSlots => 'प्रार्थना कैलेंडर पर विशेष तिथियाँ चुनें';

  @override
  String get pickTime => 'समय';

  @override
  String get pickDate => 'तिथि';

  @override
  String get timeOfDay => 'दिन का समय';

  @override
  String get overnight => 'रात';

  @override
  String get morning => 'सुबह';

  @override
  String get afternoon => 'दोपहर';

  @override
  String get evening => 'शाम';

  @override
  String get slotOpen => 'किसी की आवश्यकता है';

  @override
  String get slotCovered => 'कवर हो चुका';

  @override
  String get slotSelected => 'आपका चुनाव';

  @override
  String get slotCountKey => 'साइन अप करने वाले लोग';

  @override
  String get noUpcomingTimes => 'आने वाला कोई प्रार्थना समय उपलब्ध नहीं है।';

  @override
  String get pickedTimes => 'कैलेंडर पर आपके चुने हुए समय';

  @override
  String get prayerSchedule => 'आपकी प्रार्थना समय-सारणी';

  @override
  String timesShownIn(String tz) {
    return 'समय $tz में दिखाए गए हैं';
  }

  @override
  String peopleInSlot(String n) {
    return '$n लोग प्रार्थना कर रहे हैं';
  }

  @override
  String get todayLabel => 'आज';

  @override
  String get statsTab => 'आँकड़े';

  @override
  String get seeTheStats => 'आँकड़े देखें';

  @override
  String get shareYourStory => 'अपनी कहानी साझा करें';

  @override
  String reportSignedInEmail(String email) {
    return 'जवाब देने की ज़रूरत हुई तो हम $email पर लिखेंगे।';
  }

  @override
  String get reportConfidential =>
      'आपकी रिपोर्ट और ईमेल पता केवल Prayer.Tools टीम देखती है, अभियान के आयोजक नहीं। अगर हम रिपोर्ट का किसी और काम के लिए उपयोग करते हैं, तो पहले आपकी जानकारी हटा देते हैं।';

  @override
  String get signUpWithEmail => 'ईमेल से साइन अप करें';

  @override
  String get signupStepBody =>
      'अपने अभियान हर फ़ोन पर रखने और टीम से समाचार पाने के लिए साइन अप करें। आप इसे छोड़ भी सकते हैं।';

  @override
  String get campaignUnsubscribed => 'सदस्यता समाप्त';

  @override
  String get rejoinCampaign => 'फिर से शुरू करें';

  @override
  String get prayerTimePaused => 'रुका हुआ';

  @override
  String get pausePrayerTime => 'इस प्रार्थना समय को रोकें';

  @override
  String get resumePrayerTime => 'इस प्रार्थना समय को फिर से शुरू करें';

  @override
  String get stopPrayerTime => 'इस प्रार्थना समय को समाप्त करें';

  @override
  String get prayerTimePausedNote =>
      'रुका हुआ: जब तक आप इसे फिर से शुरू नहीं करते, इस फ़ोन पर या ईमेल से कोई रिमाइंडर नहीं।';

  @override
  String get phoneRemindersOn => 'इस फ़ोन पर रिमाइंडर: चालू';

  @override
  String get phoneRemindersOff => 'इस फ़ोन पर रिमाइंडर: बंद';

  @override
  String get emailRemindersOn => 'ईमेल से रिमाइंडर: चालू';

  @override
  String get emailRemindersOff => 'ईमेल से रिमाइंडर: बंद';

  @override
  String get changeNotifications => 'सूचनाएँ बदलें';

  @override
  String get appNotificationsOff =>
      'इस ऐप में सूचनाएँ बंद हैं, इसलिए आपके प्रार्थना रिमाइंडर नहीं दिखेंगे।';

  @override
  String get turnOn => 'चालू करें';

  @override
  String get notificationsOnThisPhone => 'इस फ़ोन पर सूचनाएँ';

  @override
  String get prayerRemindersOnThisPhone => 'प्रार्थना रिमाइंडर और संदेश';

  @override
  String get prayerRemindersOnThisPhoneHelp =>
      'आपके प्रार्थना समयों पर रिमाइंडर, और आपके फ़ॉलो किए गए अभियानों से संदेश। किसी एक प्रार्थना समय के रिमाइंडर रोकने के लिए उसे रोकें।';

  @override
  String get campaignEmailsHeading => 'कौन से अभियान आपको ईमेल भेजते हैं';

  @override
  String get campaignEmailsAll => 'सभी अभियान';

  @override
  String get campaignEmailsNone =>
      'किसी अभियान को फ़ॉलो करने के बाद आप यहाँ चुन सकते हैं कि वह आपको ईमेल भेजे या नहीं।';

  @override
  String get campaignEmailsAddEmail =>
      'ईमेल से भी प्रार्थना रिमाइंडर पाने के लिए अपने ईमेल पते से साइन इन करें।';

  @override
  String get addToCalendar => 'कैलेंडर में जोड़ें';

  @override
  String get calendarUnavailable => 'आपका कैलेंडर नहीं खुल सका।';

  @override
  String get nameSaved => 'आपका नाम सहेज लिया गया।';

  @override
  String get changeEmail => 'ईमेल बदलें';

  @override
  String get newEmailAddress => 'नया ईमेल पता';

  @override
  String changeEmailConfirmFirst(String email) {
    return 'पहले पुष्टि करें कि यह आप ही हैं: $email पर भेजा गया 6 अंकों का कोड दर्ज करें।';
  }

  @override
  String emailChanged(String email) {
    return 'आपका ईमेल अब $email है।';
  }

  @override
  String get accountEmailInAdmin =>
      'इस खाते का ईमेल एडमिन ऐप में बदला जाता है।';

  @override
  String get openMyPrayerOnWeb => 'वेब पर “मेरी प्रार्थना” खोलें';

  @override
  String get couldNotSend => 'नहीं भेजा जा सका। कृपया बाद में फिर कोशिश करें।';

  @override
  String get couldNotSendOffline =>
      'नहीं भेजा जा सका। अपना कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get couldNotLoadTimes =>
      'प्रार्थना के समय लोड नहीं हो सके। अपना कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get signedUpTitle => 'आपने साइन अप कर लिया है';

  @override
  String get signedUpThanks => 'प्रार्थना में हमारे साथ जुड़ने के लिए धन्यवाद!';

  @override
  String calendarFromPrayerTimes(String screen) {
    return 'किसी तारीख को अपने कैलेंडर में जोड़ने के लिए, उसे “$screen” में खोलें।';
  }
}
