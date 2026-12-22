// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_strings.dart';

// ignore_for_file: type=lint

/// The translations for Azerbaijani (`az`).
class AppStringsAz extends AppStrings {
  AppStringsAz([String locale = 'az']) : super(locale);

  @override
  String get appName => 'Prayer.Tools';

  @override
  String get home => 'Ana səhifə';

  @override
  String get pray => 'Dua';

  @override
  String get campaigns => 'Kampaniyalar';

  @override
  String nCampaigns(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kampaniya',
      one: '1 kampaniya',
      zero: 'Kampaniya yoxdur',
    );
    return '$_temp0';
  }

  @override
  String get searchCampaigns => 'Kampaniya axtarın';

  @override
  String get prayerTimes => 'Dua vaxtları';

  @override
  String get yourPrayerTimes => 'Dua vaxtlarınız';

  @override
  String get settings => 'Ayarlar';

  @override
  String get accountSection => 'Hesab';

  @override
  String get signInIntro =>
      'Kampaniyalarınız və dualarınız hər telefonda və prayer.tools-da olsun deyə daxil olun.';

  @override
  String get signInWithGoogle => 'Google ilə daxil olun';

  @override
  String get signInWithApple => 'Apple ilə daxil olun';

  @override
  String get signInWithEmail => 'E-poçtla daxil olun';

  @override
  String get signIn => 'Daxil olun';

  @override
  String get emailAddress => 'E-poçt ünvanı';

  @override
  String get emailSendCode => 'Mənə kod göndərin';

  @override
  String emailCodeSent(String email) {
    return '$email ünvanına 6 rəqəmli kod göndərdik. Onu bura daxil edin.';
  }

  @override
  String get emailCodeLabel => '6 rəqəmli kod';

  @override
  String get emailCodeWrong =>
      'Bu kod səhvdir və ya vaxtı bitib. Yoxlayın və ya yenisini istəyin.';

  @override
  String get emailCodeTooMany =>
      'Həddən çox cəhd. Bir az gözləyib yenidən cəhd edin.';

  @override
  String emailCodeTooManyWait(String wait) {
    return 'Həddən çox cəhd. Yenidən cəhd etməyə qalan vaxt: $wait.';
  }

  @override
  String get emailResendCode => 'Yeni kod göndərin';

  @override
  String emailResendCodeIn(String time) {
    return 'Yeni kod göndərin ($time)';
  }

  @override
  String get emailUseAnother => 'Başqa e-poçt istifadə edin';

  @override
  String get signInNamedNote =>
      'İzlədiyiniz kampaniyalar adınızı və e-poçtunuzu görəcək.';

  @override
  String signedInAs(String email) {
    return '$email kimi daxil olmusunuz';
  }

  @override
  String get signInFailed =>
      'Daxil olmaq alınmadı. Zəhmət olmasa, yenidən cəhd edin.';

  @override
  String get signInOffline =>
      'Daxil olmaq mümkün olmadı. İnternet bağlantınızı yoxlayıb yenidən cəhd edin.';

  @override
  String get signInConfirmOnWeb =>
      'Bu hesab əvvəlcə veb-saytda təsdiqlənməlidir. Orada eyni Google və ya Apple girişi ilə daxil olun, sonra burada yenidən cəhd edin.';

  @override
  String get combinedTimesIntro =>
      'Saytda gün-gün dua etdiyiniz bir kampaniya üçün başqa dua vaxtınız var idi. Orada hər kəsin bir dua vaxtı olur, ona görə də daha çox irəlilədiyiniz vaxtı saxladıq.';

  @override
  String combinedTimeLine(String campaign, String time) {
    return '$campaign: indi saat $time-da dua edirsiniz';
  }

  @override
  String get combinedTimesChange => 'Vaxtı dəyiş';

  @override
  String get openWebsite => 'Veb-saytı açın';

  @override
  String get language => 'Dil';

  @override
  String get retry => 'Yenidən cəhd edin';

  @override
  String get couldNotLoadCampaignsMessage =>
      'Kampaniyaları yükləmək mümkün olmadı.';

  @override
  String get selectCampaign => 'Kampaniya seçin';

  @override
  String get deselect => 'Seçimi ləğv edin';

  @override
  String get campaign => 'Kampaniya';

  @override
  String get couldNotLoadCampaignDetailsMessage =>
      'Kampaniya məlumatlarını yükləmək mümkün olmadı.';

  @override
  String get share => 'Paylaşın';

  @override
  String get search => 'Axtarış';

  @override
  String get appearance => 'Görünüş';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Açıq';

  @override
  String get themeDark => 'Tünd';

  @override
  String get campaignsTab => 'Kampaniyalar';

  @override
  String get pauseAndPray => 'Dayanın və dua edin';

  @override
  String get select => 'Seçin';

  @override
  String get selected => 'Seçilib';

  @override
  String get yes => 'Bəli';

  @override
  String get no => 'Xeyr';

  @override
  String get partial => 'Qismən';

  @override
  String get status => 'Status';

  @override
  String get amen => 'Amin';

  @override
  String get timerStart => 'Dua taymerini başladın';

  @override
  String get timerPause => 'Dua taymerinə fasilə verin';

  @override
  String get timerRestart => 'Dua taymerini yenidən başladın';

  @override
  String get timerLength => 'Nə qədər dua edəcəyinizi seçin';

  @override
  String get timerDone => 'Bitdi';

  @override
  String timerMin(int n) {
    return '$n dəq';
  }

  @override
  String get timerSound => 'Vaxt bitəndə səs siqnalı';

  @override
  String get timerNotificationBody => 'Dua vaxtınız başa çatdı.';

  @override
  String get groupQuestion => 'Qrup şəklində dua edirsiniz?';

  @override
  String get groupTellUs => 'Neçə nəfər olduğunuzu bildirin';

  @override
  String get groupCount =>
      'Neçə nəfər birlikdə dua etdi (özünüz də daxil olmaqla)?';

  @override
  String get groupSubmit => 'Göndərin';

  @override
  String get groupThanks => 'Təşəkkür edirik! Qrupunuzun duaları hesablandı.';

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

    return '$minString ilə $maxString arasında bir rəqəm daxil edin.';
  }

  @override
  String get noCampaignSelected => 'Dua etməyə başlamaq üçün kampaniya seçin.';

  @override
  String get couldNotLoadPrayerContent =>
      'Dua mövzusunu yükləmək mümkün olmadı.';

  @override
  String get noPrayerContentAvailable => 'Bu gün üçün dua mövzusu yoxdur.';

  @override
  String get prayerThankYouTitle => 'Dua etdiyiniz üçün təşəkkür edirik';

  @override
  String get prayedToday => 'Bu gün dua edildi';

  @override
  String get pictureCreditLabel => 'Foto müəllifi';

  @override
  String get clearSearchLabel => 'Axtarışı təmizləyin';

  @override
  String get forwardLabel => 'İrəli';

  @override
  String get prayerRecordedAnnouncement => 'Dua qeydə alındı';

  @override
  String prayingWithYou(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hazırda $count nəfər dua edir',
    );
    return '$_temp0';
  }

  @override
  String get newPrayerTime => 'Yeni dua vaxtı';

  @override
  String get editPrayerTime => 'Dua vaxtını dəyişin';

  @override
  String signUpToPray(String name) {
    return '$name üçün nə vaxt dua edəcəksiniz?';
  }

  @override
  String prayerTimeNumber(int n) {
    return 'Dua vaxtı $n';
  }

  @override
  String get addAnotherTime => 'Başqa vaxt əlavə edin';

  @override
  String get removeThisTime => 'Bu vaxtı silin';

  @override
  String get timezone => 'Saat qurşağı';

  @override
  String get save => 'Yadda saxlayın';

  @override
  String get time => 'Saat';

  @override
  String get daysOfWeek => 'Həftənin günləri';

  @override
  String get everyDay => 'Hər gün';

  @override
  String get noDaysSelected => 'Gün seçilməyib';

  @override
  String get changeNotSaved =>
      'Dəyişikliyi Prayer.Tools-da yadda saxlamaq mümkün olmadı, ona görə geri qaytarıldı.';

  @override
  String get prayerTimeNotSavedEnded =>
      'Bu kampaniya başa çatıb, ona görə dua vaxtı yadda saxlanılmadı.';

  @override
  String get prayerTimeNotSavedLimit =>
      'Kampaniyada ən çox 24 dua vaxtı ola bilər, ona görə bu vaxt yadda saxlanılmadı.';

  @override
  String get prayerTimeLimitReached =>
      'Bu kampaniyada 24 dua vaxtı var, bu ən çox ola bilən saydır.';

  @override
  String get prayerTimeSaved => 'Dua vaxtı yadda saxlanıldı.';

  @override
  String monthlyOnDay(int day) {
    String _temp0 = intl.Intl.pluralLogic(
      day,
      locale: localeName,
      other: 'Hər ayın $day-i',
      one: 'Hər ayın 1-i',
    );
    return '$_temp0';
  }

  @override
  String monthlyOnWeekday(String weekday) {
    return 'Hər ayın ilk $weekday';
  }

  @override
  String get onChosenDates => 'Seçilmiş tarixlərdə';

  @override
  String get dayOfMonth => 'Ayın günü';

  @override
  String get prayerLength => 'Müddət';

  @override
  String minutesLabel(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes dəqiqə',
      one: '1 dəqiqə',
    );
    return '$_temp0';
  }

  @override
  String get reminderNotificationTitle => 'Dua vaxtıdır';

  @override
  String get reminderNotificationBody =>
      'Bugünkü duaya başlamaq üçün Prayer.Tools-u açın.';

  @override
  String get notifications => 'Bildirişlər';

  @override
  String get notificationsDisabledStatus =>
      'Bildirişlər söndürülüb, ona görə dua xatırlatmalarınız görünməyəcək.';

  @override
  String get notificationsHowToEnable =>
      'Ayarları açmaq üçün aşağıya toxunun, sonra Prayer.Tools üçün bildirişlərə icazə verin.';

  @override
  String get exactAlarmsDisabledStatus =>
      'Prayer.Tools üçün dəqiq siqnallara icazə verilməyib, ona görə dua xatırlatmalarınız bir neçə dəqiqə gecikə bilər.';

  @override
  String get allowExactAlarms => 'Dəqiq siqnallara icazə verin';

  @override
  String get exactAlarmsPromptBody =>
      'Dua xatırlatmalarınızın vaxtında gəlməsi üçün Prayer.Tools-a dəqiq siqnallardan istifadə etməyə icazə verin.';

  @override
  String get allow => 'İcazə verin';

  @override
  String get notNow => 'İndi yox';

  @override
  String get enableNotifications => 'Bildirişləri aktiv edin';

  @override
  String get openSettings => 'Ayarları açın';

  @override
  String get wizardWelcomeTitle => 'Prayer.Tools-a xoş gəlmisiniz';

  @override
  String get wizardWelcomeBody =>
      'Prayer.Tools sizə yerlər və xalqlar üçün dua kampaniyalarına qoşulmağa kömək edir. Kampaniya və dua vaxtı seçməyinizə kömək edəcəyik.';

  @override
  String get wizardGetStarted => 'Başlayın';

  @override
  String get wizardChooseCampaignTitle => 'Kampaniya seçin';

  @override
  String wizardConfirmCampaignTitle(String name) {
    return '$name üçün dua edək?';
  }

  @override
  String get wizardConfirmCampaignBody =>
      'Sizə bu kampaniyanın dualarını göstərəcəyik. Sonra nə vaxt dua edəcəyinizi seçin. Bunu sonra dəyişə bilərsiniz.';

  @override
  String get wizardPrayerTimeTitle => 'Dua vaxtı seçin';

  @override
  String wizardPrayerTimeBody(String name) {
    return '$name üçün nə vaxt dua edəcəksiniz? Bu telefonda sizə xatırlada bilərik.';
  }

  @override
  String get back => 'Geri';

  @override
  String get continueLabel => 'Davam edin';

  @override
  String get skip => 'Keçin';

  @override
  String get enableNotificationsPromptBody =>
      'Bu yenilikləri telefonunuzda da almaq üçün bildirişləri aktiv edin.';

  @override
  String get enableNotificationsButton => 'Bildirişləri aktiv edin';

  @override
  String get signUp => 'Qeydiyyatdan keçin';

  @override
  String shareMessage(String name) {
    return 'Mənimlə birlikdə $name üçün dua edin. Prayer.Tools tətbiqini yükləyin:';
  }

  @override
  String get shareLink => 'Linki paylaşın';

  @override
  String scanToPray(String name) {
    return 'Tətbiqi yükləmək və $name üçün dua etmək üçün skan edin';
  }

  @override
  String appVersion(String version) {
    return 'Versiya $version';
  }

  @override
  String get previousDay => 'Əvvəlki gün';

  @override
  String get nextDay => 'Növbəti gün';

  @override
  String get pressBackAgainToExit => 'Çıxmaq üçün geri düyməsini yenidən basın';

  @override
  String get cancel => 'Ləğv edin';

  @override
  String get chooseCampaign => 'Kampaniya seçin';

  @override
  String get addAnotherCampaign => 'Başqa kampaniya əlavə edin';

  @override
  String get moreActions => 'Digər seçimlər';

  @override
  String campaignEndedTitle(String name) {
    return '$name başa çatdı';
  }

  @override
  String get campaignEndedThanks =>
      'Dua etdiyiniz üçün təşəkkür edirik. Bu kampaniya üçün etdiyiniz hər dua eşidildi.';

  @override
  String prayersCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dua',
      one: '1 dua',
    );
    return '$_temp0';
  }

  @override
  String get seeHowItWent => 'Nəticələrə baxın';

  @override
  String get clearFromHome => 'Ana səhifədən götürün';

  @override
  String get pastCampaigns => 'Keçmiş kampaniyalar';

  @override
  String get noPastCampaigns =>
      'Dua etdiyiniz kampaniyalar başa çatanda və ya onlardan çıxanda burada göstərilir.';

  @override
  String get showAsGrid => 'Şəbəkə kimi göstərin';

  @override
  String get showAsCarousel => 'Karusel kimi göstərin';

  @override
  String removeCampaignTitle(String name) {
    return '$name üçün dua etməyi dayandırırsınız?';
  }

  @override
  String get removeCampaignBody =>
      'Kampaniya ana ekranınızdan götürüləcək. Onu istənilən vaxt yenidən əlavə edə bilərsiniz.';

  @override
  String lastPrayerTimeIntro(String name) {
    return 'Bu, $name üçün son dua vaxtınızdır.';
  }

  @override
  String removeCampaignPrayerTimes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Onun $count dua vaxtı silinəcək.',
      one: 'Onun dua vaxtı silinəcək.',
    );
    return '$_temp0';
  }

  @override
  String get stopPraying => 'Dua etməyi dayandırın';

  @override
  String get noPrayerTimesYet => 'Hələ dua vaxtı yoxdur';

  @override
  String get reminderCampaign => 'Kampaniya';

  @override
  String get sortEarliestFirst => 'Ən erkən əvvəldə';

  @override
  String get sortByCampaign => 'Kampaniyaya görə';

  @override
  String get noCampaignsForPrayerTime =>
      'Dua vaxtı üçün qeydiyyatdan keçmək üçün kampaniya seçin.';

  @override
  String reminderNotificationBodyForGroup(String name) {
    return '$name üçün dua etmək üçün Prayer.Tools-u açın.';
  }

  @override
  String prayForNextGroup(String name) {
    return '$name üçün dua edin';
  }

  @override
  String get map => 'Xəritə';

  @override
  String get filters => 'Filtrlər';

  @override
  String get allLanguages => 'Bütün dillər';

  @override
  String get allStatuses => 'Bütün statuslar';

  @override
  String nSelected(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seçilib',
      one: '1 seçilib',
      zero: 'Heç biri seçilməyib',
    );
    return '$_temp0';
  }

  @override
  String get clear => 'Təmizləyin';

  @override
  String get done => 'Hazırdır';

  @override
  String get clearFilters => 'Filtrləri təmizləyin';

  @override
  String get chooseDay => 'Gün seçin';

  @override
  String dayNumber(int day) {
    return 'Gün $day';
  }

  @override
  String dayOfTotal(int day, int total) {
    return 'Gün $day / $total';
  }

  @override
  String dayLocked(int day) {
    return 'Gün $day, hələ açılmayıb';
  }

  @override
  String dayPrayed(int day) {
    return 'Gün $day, dua edilib';
  }

  @override
  String get startsTomorrow => 'Sabah başlayır';

  @override
  String startsInDays(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days gün sonra başlayır',
    );
    return '$_temp0';
  }

  @override
  String get campaignNotStartedTitle => 'Bu kampaniya hələ başlamayıb';

  @override
  String campaignNotStartedTomorrow(String date) {
    return 'O, $date tarixində, sabah başlayır. İlk dua o gün burada olacaq.';
  }

  @override
  String campaignNotStartedBody(String date, num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days gün sonra',
    );
    return 'O, $date tarixində, $_temp0 başlayır. İlk dua o gün burada olacaq.';
  }

  @override
  String get campaignNotStartedBodyUndated =>
      'İlk dua kampaniyanın başladığı gün burada olacaq.';

  @override
  String get seeCampaignDetails => 'Kampaniyaya baxın';

  @override
  String campaignEndedNote(String date) {
    return 'Bu kampaniya $date tarixində başa çatıb. Onun dualarını hələ də oxuya bilərsiniz.';
  }

  @override
  String get campaignEndedNoteUndated =>
      'Bu kampaniya başa çatıb. Onun dualarını hələ də oxuya bilərsiniz.';

  @override
  String get campaignFinishedNote =>
      'Bu kampaniyanın hər günü üçün dua etmisiniz. Onları burada yenidən oxuya bilərsiniz.';

  @override
  String get details => 'Ətraflı';

  @override
  String get landingTab => 'Kampaniya';

  @override
  String get aboutTab => 'Haqqında';

  @override
  String get campaignType => 'Növ';

  @override
  String get allTypes => 'Bütün növlər';

  @override
  String get templateRamadan => 'Ramazan';

  @override
  String get templateCrisis => 'Böhran';

  @override
  String get templateOngoing => 'Davamlı';

  @override
  String get templateOther => 'Digər';

  @override
  String get stateUpcoming => 'Tezliklə';

  @override
  String get stateActive => 'Davam edir';

  @override
  String get stateEnded => 'Başa çatıb';

  @override
  String get campaignFinished => 'Tamamlanıb';

  @override
  String get campaignUnavailable => 'Artıq mövcud deyil';

  @override
  String get removeCampaign => 'Götürün';

  @override
  String get prayerLanguage => 'Dil';

  @override
  String get prayerLanguageHint =>
      'Tətbiqin və duaların göstərildiyi dil. Öz dilini təyin etdiyiniz kampaniya həmin dili saxlayır.';

  @override
  String get sameAsApp => 'Tətbiqdəki kimi';

  @override
  String get sortBy => 'Sıralama';

  @override
  String get sortStartingSoonest => 'Ən tez başlayan';

  @override
  String get sortFurthestFromGoal => 'Hədəfdən ən uzaq';

  @override
  String get sortAlphabetical => 'A–Z';

  @override
  String startsOn(String date) {
    return 'Başlama tarixi: $date';
  }

  @override
  String endedOn(String date) {
    return 'Bitmə tarixi: $date';
  }

  @override
  String liveUntil(String date) {
    return 'Hazırda davam edir · $date tarixinədək';
  }

  @override
  String get liveNow => 'Hazırda davam edir';

  @override
  String get startAnyDay => 'İstənilən gün başlayın';

  @override
  String progressPeople(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n nəfər dua etməyi öhdəsinə götürüb',
      one: '$n nəfər dua etməyi öhdəsinə götürüb',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleUpcoming(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n nəfər qeydiyyatdan keçib',
      one: '$n nəfər qeydiyyatdan keçib',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleEnded(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n nəfər dua edib',
      one: '$n nəfər dua edib',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleTarget(String n, String target) {
    return '$target nəfərdən $n nəfər dua etməyi öhdəsinə götürüb';
  }

  @override
  String progressPeopleTargetUpcoming(String n, String target) {
    return '$target nəfərdən $n nəfər qeydiyyatdan keçib';
  }

  @override
  String progressPeopleTargetEnded(String n, String target) {
    return '$target nəfərdən $n nəfər dua edib';
  }

  @override
  String progressPrayerTime(String minutes, String target) {
    return 'Gündəlik $target dua hədəfindən $minutes';
  }

  @override
  String progressCoverage(String percent) {
    return 'Vaxtın $percent% hissəsi dua ilə əhatə olunub';
  }

  @override
  String weekNumber(String n) {
    return 'Həftə $n';
  }

  @override
  String weekOfTotal(String n, String total) {
    return 'Həftə $n / $total';
  }

  @override
  String monthNumber(String n) {
    return 'Ay $n';
  }

  @override
  String monthOfTotal(String n, String total) {
    return 'Ay $n / $total';
  }

  @override
  String daysLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n gün qalıb',
      one: '$n gün qalıb',
    );
    return '$_temp0';
  }

  @override
  String weeksLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n həftə qalıb',
      one: '$n həftə qalıb',
    );
    return '$_temp0';
  }

  @override
  String monthsLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n ay qalıb',
      one: '$n ay qalıb',
    );
    return '$_temp0';
  }

  @override
  String get lastDay => 'Son gün';

  @override
  String get lastWeek => 'Son həftə';

  @override
  String get lastMonth => 'Son ay';

  @override
  String sinceDate(String date) {
    return '$date tarixindən bəri';
  }

  @override
  String peoplePrayingNow(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hazırda $n nəfər dua edir',
      one: 'Hazırda $n nəfər dua edir',
    );
    return '$_temp0';
  }

  @override
  String get landingGoalTitle => 'İrəliləyişimiz';

  @override
  String get landingWhyTitle => 'Niyə dua edirik';

  @override
  String get landingAboutTitle => 'Bu kampaniya haqqında';

  @override
  String get landingAboutTitleRamadan => 'Ramazan haqqında';

  @override
  String get landingStoriesTitle => 'Şahidliklər';

  @override
  String get landingHowTitle => 'Necə işləyir';

  @override
  String get landingSignupTitle => 'Dua etmək üçün qeydiyyatdan keçin';

  @override
  String get landingSignupIntro => 'Dua vaxtı seçin və xatırlatmalar alın.';

  @override
  String get landingTodayTitle => 'Bugünkü dua';

  @override
  String get continuePraying => 'Oxumağa və dua etməyə davam edin';

  @override
  String get landingShareTitle => 'Başqalarını duaya dəvət edin';

  @override
  String get landingShareBody =>
      'Dostlar birlikdə dua etdikdə dua güclənir. Bu kampaniyanı sizə qoşula biləcək biri ilə paylaşın.';

  @override
  String get landingContactTitle => 'Bizimlə əlaqə saxlayın';

  @override
  String get landingContactBody =>
      'Bu kampaniya ilə bağlı sualınız var, yoxsa dua mövzularında yazı səhvi tapmısınız? Bizə mesaj göndərin.';

  @override
  String get landingSideNow => 'Hazırda bunlar da davam edir';

  @override
  String get landingSideSoon => 'Tezliklə';

  @override
  String get storyAnonymous => 'Anonim';

  @override
  String signedUpSince(num count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$date tarixindən bəri $count nəfər qeydiyyatdan keçib',
      one: '$date tarixindən bəri 1 nəfər qeydiyyatdan keçib',
    );
    return '$_temp0';
  }

  @override
  String get aboutTogetherTitle => 'Niyə birlikdə dua edirik';

  @override
  String get aboutPrayerToolsTitle => 'Niyə Prayer.Tools';

  @override
  String get aboutPrayerToolsBody =>
      'Prayer.Tools dua vasitəsilə şagirdlik üçün yaradılıb. Dua etdiyimiz insanlar və yerlər dua ilə dəyişir, dua edərkən biz də dəyişirik. Biz dua kampaniyalarını ona görə qurduq ki, qəlbində bir xalq, bir yer və ya bir hadisə daşıyan hər kəs başqalarını duaya toplaya bilsin və onlara həm Müqəddəs Kitaba əsaslanan, həm də strateji şəkildə dua etməyə kömək etsin.\n\nPrayer.Tools bütün kampaniyalar üçün pulsuzdur. O, səmavi iqtisadiyyatla işləyir: insanlar vaxtlarını, bacarıqlarını və vəsaitlərini verirlər ki, başqaları bu alətlərdən müftə istifadə edə bilsin, necə ki biz də müftə almışıq (Matta 10:8). Bu alətlər sizə dua etməyə kömək edirsə, ianə verməklə siz də bunun bir hissəsi ola bilərsiniz.';

  @override
  String get betweenThanks => 'Dua etdiyiniz üçün təşəkkür edirik';

  @override
  String get betweenEnded => 'Bu kampaniya başa çatıb.';

  @override
  String get betweenCtaDefault => 'Davam edin';

  @override
  String betweenKeepPraying(String campaign) {
    return '$campaign ilə dua etməyə davam edin';
  }

  @override
  String betweenStillPraying(String campaign) {
    return 'Siz hələ də $campaign ilə dua edirsiniz.';
  }

  @override
  String get betweenGuide => 'Dua mövzularını oxuyun';

  @override
  String get betweenResults => 'Yekun nəticələr';

  @override
  String betweenAgainTitle(String campaign) {
    return '$campaign yenidən keçirilir';
  }

  @override
  String get betweenNotifyTitle =>
      'Bu kampaniya yenidən keçiriləndə mənə xəbər verin';

  @override
  String get betweenNotifyButton => 'Mənə xəbər verin';

  @override
  String get notifyAsked =>
      'Kampaniya yenidən keçiriləndə bu telefona bildiriş göndərəcəyik.';

  @override
  String get notifyAskedEmail =>
      'Kampaniya yenidən keçiriləndə sizə bildiriş və e-poçt göndərəcəyik.';

  @override
  String get notifyAddEmail => 'Mənə e-poçt da göndərin';

  @override
  String notifyEmailNote(String email, String site) {
    return '$email ünvanına da yazacağıq və $site sizə xəbərlərini göndərə bilər.';
  }

  @override
  String notifyEmailIntro(String site) {
    return 'Bu kampaniya yenidən keçiriləndə sizə yazacağıq və $site sizə xəbərlərini göndərə bilər. E-poçtunuzla həm də hesabınıza daxil olursunuz ki, kampaniyalarınız və dualarınız qalsın.';
  }

  @override
  String get notifyOffline =>
      'Sorğunuz göndərilmədi. Bağlantınızı yoxlayıb yenidən cəhd edin.';

  @override
  String get notifyFailed =>
      'Sorğunuz göndərilmədi. Zəhmət olmasa, sonra yenidən cəhd edin.';

  @override
  String get openCampaign => 'Ətraflı';

  @override
  String get feedback => 'Rəy';

  @override
  String get sendFeedback => 'Rəy göndərin';

  @override
  String get feedbackIntro =>
      'Problem gördünüz və ya ideyanız var? Prayer.Tools komandasına bildirin.';

  @override
  String get feedbackProblem => 'Problem';

  @override
  String get feedbackIdea => 'İdeya';

  @override
  String get feedbackProblemLabel => 'Nə səhv getdi?';

  @override
  String get feedbackIdeaLabel => 'İdeyanız nədir?';

  @override
  String get feedbackYourName => 'Adınız';

  @override
  String get feedbackYourEmail => 'E-poçtunuz (istəyə bağlı)';

  @override
  String get feedbackEmailHint => 'Sizə cavab verə bilməyimiz üçün';

  @override
  String get feedbackSend => 'Göndərin';

  @override
  String get feedbackScreenshot => 'Bu ekranın şəkli';

  @override
  String get feedbackIncludeScreenshot => 'Ekran şəkli əlavə edin';

  @override
  String get feedbackScreenshotHint => 'Olduğunuz ekranın';

  @override
  String get feedbackDetailsIncluded =>
      'Araşdırmağımıza kömək etmək üçün tətbiq versiyanız, cihaz modeliniz və olduğunuz ekran da göndərilir.';

  @override
  String get feedbackSent => 'Təşəkkür edirik! Rəyiniz göndərildi.';

  @override
  String get feedbackOffline =>
      'Rəyinizi göndərmək mümkün olmadı. İnternet bağlantınızı yoxlayıb yenidən cəhd edin.';

  @override
  String get feedbackTooMany =>
      'Qısa müddətdə bir neçə dəfə göndərmisiniz. Zəhmət olmasa, bir dəqiqə sonra yenidən cəhd edin.';

  @override
  String get feedbackInvalidEmail =>
      'Zəhmət olmasa, e-poçt ünvanınızı yoxlayın.';

  @override
  String get feedbackFailed =>
      'Rəyinizi göndərmək mümkün olmadı. Zəhmət olmasa, sonra yenidən cəhd edin.';

  @override
  String prayedMinutes(int minutes) {
    return '$minutes dəq';
  }

  @override
  String prayedHours(int hours) {
    return '$hours saat';
  }

  @override
  String prayedHoursMinutes(int hours, int minutes) {
    return '$hours saat $minutes dəq';
  }

  @override
  String get landingHowStep1 => 'Dua etmək üçün qeydiyyatdan keçin';

  @override
  String get landingHowStep2 => 'Xatırlatmalar alın';

  @override
  String get landingHowStep3 => 'Duada vaxt keçirin';

  @override
  String get landingHowStep4 => 'Dua edərkən Allahla qarşılaşın';

  @override
  String get reportCampaign => 'Bu kampaniyadan şikayət edin';

  @override
  String reportIntro(String name) {
    return '$name ilə bağlı nəyin səhv olduğunu Prayer.Tools komandasına bildirin. Komanda bunu araşdıracaq.';
  }

  @override
  String get reportReason => 'Niyə şikayət edirsiniz?';

  @override
  String get reportNotPrayer => 'Həqiqi dua kampaniyası deyil';

  @override
  String get reportHarmful => 'Təhqiramiz və ya zərərli məzmun';

  @override
  String get reportSpam => 'Spam və ya fırıldaq';

  @override
  String get reportOther => 'Başqa bir şey';

  @override
  String get reportNote =>
      'Bilməli olduğumuz başqa bir şey varmı? (istəyə bağlı)';

  @override
  String get reportNoteRequired => 'Problem nədir?';

  @override
  String get reportSend => 'Şikayəti göndərin';

  @override
  String get reportSent => 'Təşəkkür edirik. Şikayətiniz göndərildi.';

  @override
  String get reportOffline =>
      'Şikayətinizi göndərmək mümkün olmadı. İnternet bağlantınızı yoxlayıb yenidən cəhd edin.';

  @override
  String get reportFailed =>
      'Şikayətinizi göndərmək mümkün olmadı. Zəhmət olmasa, sonra yenidən cəhd edin.';

  @override
  String get giveToPrayerTools => 'Prayer.Tools-a ianə edin';

  @override
  String get privacyPolicy => 'Məxfilik siyasəti';

  @override
  String get couldNotOpenLink =>
      'Səhifəni açmaq mümkün olmadı. İnternet bağlantınızı yoxlayıb yenidən cəhd edin.';

  @override
  String get signOut => 'Çıxış edin';

  @override
  String signOutConfirm(String email) {
    return '$email hesabından çıxılsın?\n\nKampaniyalarınız, dua vaxtlarınız və dualarınız hesabınızda qalır. Bu telefon hər şeyə yenidən başlayır və siz yenidən daxil olana qədər onun xatırlatmaları dayanır.';
  }

  @override
  String get signOutOffline =>
      'Çıxış etmək mümkün olmadı. Göndərilməyi gözləyən heç nə itməsin deyə internet bağlantınızı yoxlayıb yenidən cəhd edin.';

  @override
  String get signOutFailed =>
      'Çıxış etmək mümkün olmadı. Zəhmət olmasa, sonra yenidən cəhd edin.';

  @override
  String get downloadMyData => 'Məlumatlarımı yükləyin';

  @override
  String get downloadMyDataFailed =>
      'Məlumatlarınızı yükləmək mümkün olmadı. Bağlantınızı yoxlayın və yenidən cəhd edin.';

  @override
  String get deleteMyAccount => 'Hesabımı sil';

  @override
  String get deleteAccountConfirmTitle => 'Hesabınız silinsin?';

  @override
  String get deleteAccountConfirmBody =>
      'Bu, adınızı, e-poçtunuzu və xatırlatmalarınızı bütün kampaniyalardan silir. Etdiyiniz dualar hər kampaniyanın ümumi sayında qalır, lakin artıq sizinlə əlaqələndirilmir. Bunu geri qaytarmaq mümkün deyil.';

  @override
  String deleteAccountKeepsChampion(String sites) {
    return 'Hesabınız qalacaq, çünki siz $sites üçün kampaniya rəhbərisiniz.';
  }

  @override
  String get deleteAccountKeepsAdmin =>
      'Hesabınız qalacaq, çünki ondan Prayer.Tools idarəetmə tətbiqinə daxil olmaq üçün də istifadə edirsiniz.';

  @override
  String get deleteAccountFailed =>
      'Hesabınızı silmək mümkün olmadı. Bağlantınızı yoxlayın və yenidən cəhd edin.';

  @override
  String get accountDeleted => 'Məlumatlarınız silindi.';

  @override
  String get accountDeletedKeptOperator =>
      'Məlumatlarınız silindi. Prayer.Tools operatoru olduğunuz üçün hesabınız qalır.';

  @override
  String get accountDeletedKeptTeam =>
      'Məlumatlarınız silindi. Kampaniya komandasının üzvü olduğunuz üçün hesabınız qalır. Onu admin tətbiqindəki hesab səhifənizdən silə bilərsiniz.';

  @override
  String get accountDeletedKeptAdminSignIn =>
      'Məlumatlarınız silindi. Admin tətbiqinə bu hesabla parol və ya Apple vasitəsilə daxil olduğunuz üçün hesabınız qalır. Onu admin tətbiqindəki hesab səhifənizdən silə bilərsiniz.';

  @override
  String get accountDeletedKeptRecords =>
      'Məlumatlarınız silindi. Kampaniya komandasında yaratdığınız qeydlər hələ də ona istinad etdiyi üçün hesabınız qalır.';

  @override
  String timeThereAndHere(String time, String place, String localTime) {
    return '$place vaxtı ilə $time · burada $localTime';
  }

  @override
  String get prayerTimesEnded => 'Dua vaxtlarınız başa çatıb';

  @override
  String get signUpForMore => 'Daha çox dua vaxtı üçün qeydiyyatdan keçin';

  @override
  String get leaveThisCampaign => 'Bu kampaniyadan çıxın';

  @override
  String renewTitle(String name) {
    return '$name üçün dua etməyə davam edirsiniz?';
  }

  @override
  String get renewBody =>
      'Dua vaxtlarınız başa çatıb. Dua etməyə davam etmək üçün yenilərinə qeydiyyatdan keçin və ya kampaniyadan çıxın. Etdiyiniz dualar keçmiş kampaniyalarınızda qalır.';

  @override
  String get renewNotificationBody =>
      'Dua vaxtlarınız başa çatıb. Yenilərinə qeydiyyatdan keçin və ya kampaniyadan çıxın.';

  @override
  String leftCampaign(String name) {
    return '$name kampaniyasından çıxdınız.';
  }

  @override
  String get switchCampaign => 'Dua edəcəyiniz kampaniyanı seçin';

  @override
  String sharePromptBody(String name) {
    return '$name üçün dua etdiyiniz üçün təşəkkür edirik. Sizinlə daha kim dua edə bilər? Onları qoşulmağa dəvət edin.';
  }

  @override
  String get statsTitle => 'İndiyədək edilən dualar';

  @override
  String get statsPeople => 'Dua etməyi öhdəsinə götürənlər';

  @override
  String get statsSignedUpTotal => 'Başlanğıcdan bəri qeydiyyatdan keçənlər';

  @override
  String get statsCommitments => 'Dua vaxtları';

  @override
  String get statsPrayers => 'Dualar';

  @override
  String get statsMinutes => 'Duada keçirilən vaxt';

  @override
  String get statsTimeCommitted => 'Öhdəlik götürülmüş vaxt';

  @override
  String get statsGroupPrayers => 'Qrup halında dualar';

  @override
  String get statsPrayingNow => 'Hazırda dua edənlər';

  @override
  String get storyTitle => 'Şahidlik və ya rəy bölüşün';

  @override
  String storyIntro(String site) {
    return 'Allah duaya cavab verib, yoxsa bölüşmək istədiyiniz nəsə baş verir? Bunu $site komandasına danışın.';
  }

  @override
  String get storyLabel => 'Şahidliyiniz';

  @override
  String get storyPermissions => 'Şahidliyinizdən necə istifadə oluna bilər?';

  @override
  String get storyMayPublish => 'Bu kampaniya bu şahidliyi dərc edə bilər';

  @override
  String get storyMayPlatform =>
      'Prayer.Tools bu şahidlikdən öz materiallarında istifadə edə bilər';

  @override
  String get storyNameChoice => 'Paylaşılarsa';

  @override
  String get storyKeepAnonymous => 'Adım gizli qalsın';

  @override
  String get storyUseName => 'Adımı göstərin';

  @override
  String get storySend => 'Şahidliyi göndərin';

  @override
  String get storyDone => 'Şahidliyinizi bölüşdüyünüz üçün təşəkkür edirik!';

  @override
  String contactIntro(String site) {
    return '$site komandasına yazın. Onlar e-poçtla cavab verəcəklər.';
  }

  @override
  String get contactMessage => 'Mesaj';

  @override
  String get contactSend => 'Mesajı göndərin';

  @override
  String get contactDone =>
      'Təşəkkür edirik! Mesajınız göndərildi. Komanda e-poçtla cavab verəcək.';

  @override
  String get signupContactInfo => 'Əlaqə məlumatları';

  @override
  String get signupFirstName => 'Ad';

  @override
  String get signupWithApple => 'Apple ilə qeydiyyatdan keçin';

  @override
  String get signupWithGoogle => 'Google ilə qeydiyyatdan keçin';

  @override
  String get signupConsentTitle => 'Əlaqədə qalaq (istəyə bağlı)';

  @override
  String consentSiteUpdates(String site) {
    return '$site saytının yeniliklərini mənə göndərin';
  }

  @override
  String get consentPlatformNews =>
      'Prayer.Tools-dan xəbərlər və bəzən GospelAmbition.org-dan məlumatlar alın';

  @override
  String get requiredQuestions =>
      'Zəhmət olmasa, məcburi suallara cavab verin.';

  @override
  String get questionRequired => 'Mütləqdir';

  @override
  String get chooseOption => 'Seçin…';

  @override
  String get optionalHint => 'İstəyə bağlı';

  @override
  String get commitmentTitle => 'Dua öhdəliyi';

  @override
  String get whenWillYouPray => 'Nə vaxt dua edəcəksiniz?';

  @override
  String get howLongWillYouPray => 'Nə qədər dua edəcəksiniz?';

  @override
  String get howOften => 'Nə qədər tez-tez?';

  @override
  String get dailyOption => 'Hər gün';

  @override
  String get datesOption => 'Tarix və vaxtları seçin';

  @override
  String stepOf(String step, String total) {
    return 'Addım $step/$total';
  }

  @override
  String get pickSlots => 'Dua təqvimində konkret tarixlər seçin';

  @override
  String get pickTime => 'Saat';

  @override
  String get pickDate => 'Tarix';

  @override
  String get timeOfDay => 'Günün vaxtı';

  @override
  String get overnight => 'Gecə';

  @override
  String get morning => 'Səhər';

  @override
  String get afternoon => 'Günortadan sonra';

  @override
  String get evening => 'Axşam';

  @override
  String get slotOpen => 'Dua edənə ehtiyac var';

  @override
  String get slotCovered => 'Əhatə olunub';

  @override
  String get slotSelected => 'Seçiminiz';

  @override
  String get slotCountKey => 'Qeydiyyatdan keçənlər';

  @override
  String get noUpcomingTimes => 'Qarşıdakı heç bir dua vaxtı mövcud deyil.';

  @override
  String get pickedTimes => 'Təqvimdə seçdiyiniz vaxtlar';

  @override
  String get prayerSchedule => 'Dua cədvəliniz';

  @override
  String timesShownIn(String tz) {
    return 'Vaxtlar $tz üzrə göstərilir';
  }

  @override
  String peopleInSlot(String n) {
    return '$n nəfər dua edir';
  }

  @override
  String get todayLabel => 'bu gün';

  @override
  String get statsTab => 'Statistika';

  @override
  String get seeTheStats => 'Statistikaya bax';

  @override
  String get shareYourStory => 'Hekayəni paylaş';

  @override
  String reportSignedInEmail(String email) {
    return 'Cavab verməli olsaq, $email ünvanına yazacağıq.';
  }

  @override
  String get reportConfidential =>
      'Bildirişinizi və e-poçt ünvanınızı yalnız Prayer.Tools komandası görür. Kampaniyanın təşkilatçıları görmür. Bildirişlərdən başqa məqsədlə istifadə etsək, əvvəlcə məlumatlarınızı silirik.';

  @override
  String get signUpWithEmail => 'E-poçtla qeydiyyatdan keç';

  @override
  String get signupStepBody =>
      'Kampaniyalarınızı hər telefonda saxlamaq və komandadan xəbər almaq üçün qeydiyyatdan keçin. Bu addımı keçə də bilərsiniz.';

  @override
  String get campaignUnsubscribed => 'Abunəlik ləğv edilib';

  @override
  String get rejoinCampaign => 'Yenidən başla';

  @override
  String get prayerTimePaused => 'Dayandırılıb';

  @override
  String get pausePrayerTime => 'Bu dua vaxtını dayandır';

  @override
  String get resumePrayerTime => 'Bu dua vaxtını davam etdir';

  @override
  String get stopPrayerTime => 'Bu dua vaxtını bitir';

  @override
  String get prayerTimePausedNote =>
      'Dayandırılıb: davam etdirənə qədər bu telefonda və e-poçtla xatırlatma olmayacaq.';

  @override
  String get phoneRemindersOn => 'Bu telefonda xatırlatmalar: açıq';

  @override
  String get phoneRemindersOff => 'Bu telefonda xatırlatmalar: bağlı';

  @override
  String get emailRemindersOn => 'E-poçtla xatırlatmalar: açıq';

  @override
  String get emailRemindersOff => 'E-poçtla xatırlatmalar: bağlı';

  @override
  String get changeNotifications => 'Bildirişləri dəyiş';

  @override
  String get appNotificationsOff =>
      'Bu tətbiqdə bildirişlər söndürülüb, ona görə dua xatırlatmalarınız görünməyəcək.';

  @override
  String get turnOn => 'Aç';

  @override
  String get notificationsOnThisPhone => 'Bu telefonda bildirişlər';

  @override
  String get prayerRemindersOnThisPhone => 'Dua xatırlatmaları və mesajlar';

  @override
  String get prayerRemindersOnThisPhoneHelp =>
      'Dua vaxtlarınızda xatırlatmalar və izlədiyiniz kampaniyalardan mesajlar. Bir dua vaxtının xatırlatmalarını dayandırmaq üçün onu dayandırın.';

  @override
  String get campaignEmailsHeading => 'Hansı kampaniyalar sizə e-poçt göndərir';

  @override
  String get campaignEmailsAll => 'Bütün kampaniyalar';

  @override
  String get campaignEmailsNone =>
      'Bir kampaniyanı izlədikdən sonra onun sizə e-poçt göndərib-göndərməyəcəyini burada seçə bilərsiniz.';

  @override
  String get campaignEmailsAddEmail =>
      'Dua xatırlatmalarını e-poçtla da almaq üçün e-poçt ünvanınızla daxil olun.';

  @override
  String get addToCalendar => 'Təqvimə əlavə et';

  @override
  String get calendarUnavailable => 'Təqviminizi açmaq mümkün olmadı.';

  @override
  String get nameSaved => 'Adınız yadda saxlanıldı.';

  @override
  String get changeEmail => 'E-poçtu dəyiş';

  @override
  String get newEmailAddress => 'Yeni e-poçt ünvanı';

  @override
  String changeEmailConfirmFirst(String email) {
    return 'Əvvəlcə siz olduğunuzu təsdiqləyin: $email ünvanına göndərdiyimiz 6 rəqəmli kodu daxil edin.';
  }

  @override
  String emailChanged(String email) {
    return 'E-poçtunuz indi $email ünvanıdır.';
  }

  @override
  String get accountEmailInAdmin =>
      'Bu hesabın e-poçtu idarəetmə tətbiqində dəyişdirilir.';

  @override
  String get openMyPrayerOnWeb => '«Dualarım» səhifəsini vebdə aç';

  @override
  String get couldNotSend =>
      'Göndərmək mümkün olmadı. Zəhmət olmasa, sonra yenidən cəhd edin.';

  @override
  String get couldNotSendOffline =>
      'Göndərmək mümkün olmadı. Bağlantınızı yoxlayın və yenidən cəhd edin.';

  @override
  String get couldNotLoadTimes =>
      'Dua vaxtlarını yükləmək mümkün olmadı. Bağlantınızı yoxlayın və yenidən cəhd edin.';

  @override
  String get signedUpTitle => 'Qeydiyyatdan keçdiniz';

  @override
  String get signedUpThanks => 'Duada bizə qoşulduğunuz üçün təşəkkür edirik!';

  @override
  String calendarFromPrayerTimes(String screen) {
    return 'Tarixi təqviminizə əlavə etmək üçün onu “$screen” bölməsində açın.';
  }
}
