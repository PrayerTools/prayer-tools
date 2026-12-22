// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_strings.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppStringsTr extends AppStrings {
  AppStringsTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'Prayer.Tools';

  @override
  String get home => 'Ana sayfa';

  @override
  String get pray => 'Dua et';

  @override
  String get campaigns => 'Kampanyalar';

  @override
  String nCampaigns(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kampanya',
      one: '1 kampanya',
      zero: 'Kampanya yok',
    );
    return '$_temp0';
  }

  @override
  String get searchCampaigns => 'Kampanya ara';

  @override
  String get prayerTimes => 'Dua zamanları';

  @override
  String get yourPrayerTimes => 'Dua zamanlarınız';

  @override
  String get settings => 'Ayarlar';

  @override
  String get accountSection => 'Hesap';

  @override
  String get signInIntro =>
      'Kampanyalarınızın ve dualarınızın her telefonda ve prayer.tools\'ta olması için giriş yapın.';

  @override
  String get signInWithGoogle => 'Google ile giriş yap';

  @override
  String get signInWithApple => 'Apple ile giriş yap';

  @override
  String get signInWithEmail => 'E-posta ile giriş yap';

  @override
  String get signIn => 'Giriş yap';

  @override
  String get emailAddress => 'E-posta adresi';

  @override
  String get emailSendCode => 'Bana kod gönder';

  @override
  String emailCodeSent(String email) {
    return '$email adresine 6 haneli bir kod gönderdik. Buraya girin.';
  }

  @override
  String get emailCodeLabel => '6 haneli kod';

  @override
  String get emailCodeWrong =>
      'Bu kod yanlış veya süresi dolmuş. Kontrol edin ya da yeni bir kod isteyin.';

  @override
  String get emailCodeTooMany =>
      'Çok fazla deneme. Biraz bekleyip yeniden deneyin.';

  @override
  String emailCodeTooManyWait(String wait) {
    return 'Çok fazla deneme. Yeniden denemek için kalan süre: $wait.';
  }

  @override
  String get emailResendCode => 'Yeni kod gönder';

  @override
  String emailResendCodeIn(String time) {
    return 'Yeni kod gönder ($time)';
  }

  @override
  String get emailUseAnother => 'Başka e-posta kullan';

  @override
  String get signInNamedNote =>
      'Takip ettiğiniz kampanyalar adınızı ve e-posta adresinizi görecek.';

  @override
  String signedInAs(String email) {
    return '$email olarak giriş yapıldı';
  }

  @override
  String get signInFailed => 'Giriş yapılamadı. Lütfen tekrar deneyin.';

  @override
  String get signInOffline =>
      'Giriş yapılamadı. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get signInConfirmOnWeb =>
      'Bu hesabın önce web sitesinde onaylanması gerekiyor. Orada aynı Google veya Apple girişiyle oturum açın, sonra burada tekrar deneyin.';

  @override
  String get combinedTimesIntro =>
      'Web sitesinde, gün gün dua ettiğiniz bir kampanya için farklı bir dua saatiniz vardı. Orada herkesin tek bir dua saati olur, bu yüzden daha ileride olduğunuz saati tuttuk.';

  @override
  String combinedTimeLine(String campaign, String time) {
    return '$campaign: artık saat $time\'de dua ediyorsunuz';
  }

  @override
  String get combinedTimesChange => 'Saati değiştir';

  @override
  String get openWebsite => 'Web sitesini aç';

  @override
  String get language => 'Dil';

  @override
  String get retry => 'Tekrar dene';

  @override
  String get couldNotLoadCampaignsMessage => 'Kampanyalar yüklenemedi.';

  @override
  String get selectCampaign => 'Bir kampanya seçin';

  @override
  String get deselect => 'Seçimi kaldır';

  @override
  String get campaign => 'Kampanya';

  @override
  String get couldNotLoadCampaignDetailsMessage =>
      'Kampanya ayrıntıları yüklenemedi.';

  @override
  String get share => 'Paylaş';

  @override
  String get search => 'Ara';

  @override
  String get appearance => 'Görünüm';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';

  @override
  String get campaignsTab => 'Kampanyalar';

  @override
  String get pauseAndPray => 'Dur ve dua et';

  @override
  String get select => 'Seç';

  @override
  String get selected => 'Seçildi';

  @override
  String get yes => 'Evet';

  @override
  String get no => 'Hayır';

  @override
  String get partial => 'Kısmen';

  @override
  String get status => 'Durum';

  @override
  String get amen => 'Amin';

  @override
  String get timerStart => 'Dua zamanlayıcısını başlat';

  @override
  String get timerPause => 'Dua zamanlayıcısını duraklat';

  @override
  String get timerRestart => 'Dua zamanlayıcısını yeniden başlat';

  @override
  String get timerLength => 'Ne kadar dua edeceğinizi seçin';

  @override
  String get timerDone => 'Bitti';

  @override
  String timerMin(int n) {
    return '$n dk';
  }

  @override
  String get timerSound => 'Süre dolunca ses çal';

  @override
  String get timerNotificationBody => 'Dua süreniz doldu.';

  @override
  String get groupQuestion => 'Grup olarak mı dua ediyorsunuz?';

  @override
  String get groupTellUs => 'Kaç kişi olduğunuzu bize bildirin';

  @override
  String get groupCount => 'Kaç kişi birlikte dua etti (siz dahil)?';

  @override
  String get groupSubmit => 'Gönder';

  @override
  String get groupThanks => 'Teşekkürler! Grubunuzun duaları sayıldı.';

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

    return '$minString ile $maxString arasında bir sayı girin.';
  }

  @override
  String get noCampaignSelected =>
      'Dua etmeye başlamak için bir kampanya seçin.';

  @override
  String get couldNotLoadPrayerContent => 'Dua içeriği yüklenemedi.';

  @override
  String get noPrayerContentAvailable => 'Bu gün için dua yok.';

  @override
  String get prayerThankYouTitle => 'Dua ettiğiniz için teşekkür ederiz';

  @override
  String get prayedToday => 'Bugün dua edildi';

  @override
  String get pictureCreditLabel => 'Fotoğraf';

  @override
  String get clearSearchLabel => 'Aramayı temizle';

  @override
  String get forwardLabel => 'İleri';

  @override
  String get prayerRecordedAnnouncement => 'Dua kaydedildi';

  @override
  String prayingWithYou(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Şu anda $count kişi dua ediyor',
    );
    return '$_temp0';
  }

  @override
  String get newPrayerTime => 'Yeni dua zamanı';

  @override
  String get editPrayerTime => 'Dua zamanını düzenle';

  @override
  String signUpToPray(String name) {
    return '$name için ne zaman dua edeceksiniz?';
  }

  @override
  String prayerTimeNumber(int n) {
    return 'Dua zamanı $n';
  }

  @override
  String get addAnotherTime => 'Başka bir zaman ekle';

  @override
  String get removeThisTime => 'Bu zamanı kaldır';

  @override
  String get timezone => 'Saat dilimi';

  @override
  String get save => 'Kaydet';

  @override
  String get time => 'Saat';

  @override
  String get daysOfWeek => 'Haftanın günleri';

  @override
  String get everyDay => 'Her gün';

  @override
  String get noDaysSelected => 'Gün seçilmedi';

  @override
  String get changeNotSaved =>
      'Bir değişiklik Prayer.Tools\'a kaydedilemediği için geri alındı.';

  @override
  String get prayerTimeNotSavedEnded =>
      'Bu kampanya sona erdiği için dua zamanı kaydedilmedi.';

  @override
  String get prayerTimeNotSavedLimit =>
      'Bir kampanyada en fazla 24 dua zamanı olabilir, bu yüzden bu zaman kaydedilmedi.';

  @override
  String get prayerTimeLimitReached =>
      'Bu kampanyada 24 dua zamanı var, bu en fazla olabilecek sayı.';

  @override
  String get prayerTimeSaved => 'Dua zamanı kaydedildi.';

  @override
  String monthlyOnDay(int day) {
    String _temp0 = intl.Intl.pluralLogic(
      day,
      locale: localeName,
      other: 'Her ayın $day\'i',
      one: 'Her ayın 1\'i',
    );
    return '$_temp0';
  }

  @override
  String monthlyOnWeekday(String weekday) {
    return 'Her ayın ilk $weekday günü';
  }

  @override
  String get onChosenDates => 'Seçilen tarihlerde';

  @override
  String get dayOfMonth => 'Ayın günü';

  @override
  String get prayerLength => 'Süre';

  @override
  String minutesLabel(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes dakika',
      one: '1 dakika',
    );
    return '$_temp0';
  }

  @override
  String get reminderNotificationTitle => 'Dua zamanı';

  @override
  String get reminderNotificationBody =>
      'Bugünün duasına başlamak için Prayer.Tools\'u açın.';

  @override
  String get notifications => 'Bildirimler';

  @override
  String get notificationsDisabledStatus =>
      'Bildirimler kapalı, bu yüzden dua hatırlatmalarınız görünmeyecek.';

  @override
  String get notificationsHowToEnable =>
      'Ayarları açmak için aşağıya dokunun, ardından Prayer.Tools için bildirimlere izin verin.';

  @override
  String get exactAlarmsDisabledStatus =>
      'Prayer.Tools için tam zamanlı alarmlara izin verilmiyor, bu yüzden dua hatırlatmalarınız birkaç dakika gecikebilir.';

  @override
  String get allowExactAlarms => 'Tam zamanlı alarmlara izin ver';

  @override
  String get exactAlarmsPromptBody =>
      'Dua hatırlatmalarınızın tam zamanında gelmesi için Prayer.Tools\'un tam zamanlı alarmlar kullanmasına izin verin.';

  @override
  String get allow => 'İzin ver';

  @override
  String get notNow => 'Şimdi değil';

  @override
  String get enableNotifications => 'Bildirimleri aç';

  @override
  String get openSettings => 'Ayarları aç';

  @override
  String get wizardWelcomeTitle => 'Prayer.Tools\'a hoş geldiniz';

  @override
  String get wizardWelcomeBody =>
      'Prayer.Tools, yerler ve halklar için dua kampanyalarına katılmanıza yardımcı olur. Bir kampanya ve dua zamanı seçmenize yardım edeceğiz.';

  @override
  String get wizardGetStarted => 'Başlayın';

  @override
  String get wizardChooseCampaignTitle => 'Bir kampanya seçin';

  @override
  String wizardConfirmCampaignTitle(String name) {
    return '$name için dua etmek ister misiniz?';
  }

  @override
  String get wizardConfirmCampaignBody =>
      'Size bu kampanyanın dualarını göstereceğiz. Ardından ne zaman dua edeceğinizi seçin. Bunu daha sonra değiştirebilirsiniz.';

  @override
  String get wizardPrayerTimeTitle => 'Dua etmek için bir zaman seçin';

  @override
  String wizardPrayerTimeBody(String name) {
    return '$name için ne zaman dua edeceksiniz? Size bu telefonda hatırlatabiliriz.';
  }

  @override
  String get back => 'Geri';

  @override
  String get continueLabel => 'Devam';

  @override
  String get skip => 'Atla';

  @override
  String get enableNotificationsPromptBody =>
      'Bu güncellemeleri telefonunuzda da almak için bildirimleri açın.';

  @override
  String get enableNotificationsButton => 'Bildirimleri aç';

  @override
  String get signUp => 'Kaydol';

  @override
  String shareMessage(String name) {
    return '$name için benimle dua edin — Prayer.Tools uygulamasını indirin:';
  }

  @override
  String get shareLink => 'Bağlantıyı paylaş';

  @override
  String scanToPray(String name) {
    return 'Uygulamayı indirip $name için dua etmek üzere tarayın';
  }

  @override
  String appVersion(String version) {
    return 'Sürüm $version';
  }

  @override
  String get previousDay => 'Önceki gün';

  @override
  String get nextDay => 'Sonraki gün';

  @override
  String get pressBackAgainToExit => 'Çıkmak için tekrar geri tuşuna basın';

  @override
  String get cancel => 'İptal';

  @override
  String get chooseCampaign => 'Bir kampanya seçin';

  @override
  String get addAnotherCampaign => 'Başka bir kampanya ekle';

  @override
  String get moreActions => 'Diğer işlemler';

  @override
  String campaignEndedTitle(String name) {
    return '$name sona erdi';
  }

  @override
  String get campaignEndedThanks =>
      'Dua ettiğiniz için teşekkür ederiz. Bu kampanya için ettiğiniz her dua işitildi.';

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
  String get seeHowItWent => 'Nasıl geçtiğini görün';

  @override
  String get clearFromHome => 'Ana sayfadan kaldır';

  @override
  String get pastCampaigns => 'Geçmiş kampanyalar';

  @override
  String get noPastCampaigns =>
      'Dua ettiğiniz kampanyalar sona erdiğinde ya da onlardan ayrıldığınızda burada listelenir.';

  @override
  String get showAsGrid => 'Izgara olarak göster';

  @override
  String get showAsCarousel => 'Kaydırmalı olarak göster';

  @override
  String removeCampaignTitle(String name) {
    return '$name için dua etmeyi bırakmak istiyor musunuz?';
  }

  @override
  String get removeCampaignBody =>
      'Kampanya ana ekranınızdan kaldırılacak. İstediğiniz zaman yeniden ekleyebilirsiniz.';

  @override
  String lastPrayerTimeIntro(String name) {
    return 'Bu, $name için son dua zamanınız.';
  }

  @override
  String removeCampaignPrayerTimes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dua zamanı silinecek.',
      one: 'Dua zamanı silinecek.',
    );
    return '$_temp0';
  }

  @override
  String get stopPraying => 'Dua etmeyi bırak';

  @override
  String get noPrayerTimesYet => 'Henüz dua zamanı yok';

  @override
  String get reminderCampaign => 'Kampanya';

  @override
  String get sortEarliestFirst => 'Önce en erken';

  @override
  String get sortByCampaign => 'Kampanyaya göre';

  @override
  String get noCampaignsForPrayerTime =>
      'Bir dua zamanına kaydolmak için bir kampanya seçin.';

  @override
  String reminderNotificationBodyForGroup(String name) {
    return '$name için dua etmek üzere Prayer.Tools\'u açın.';
  }

  @override
  String prayForNextGroup(String name) {
    return '$name için dua edin';
  }

  @override
  String get map => 'Harita';

  @override
  String get filters => 'Filtreler';

  @override
  String get allLanguages => 'Tüm diller';

  @override
  String get allStatuses => 'Tüm durumlar';

  @override
  String nSelected(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seçildi',
      one: '1 seçildi',
      zero: 'Hiçbiri seçilmedi',
    );
    return '$_temp0';
  }

  @override
  String get clear => 'Temizle';

  @override
  String get done => 'Bitti';

  @override
  String get clearFilters => 'Filtreleri temizle';

  @override
  String get chooseDay => 'Bir gün seçin';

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
    return 'Gün $day, henüz açılmadı';
  }

  @override
  String dayPrayed(int day) {
    return 'Gün $day, dua edildi';
  }

  @override
  String get startsTomorrow => 'Yarın başlıyor';

  @override
  String startsInDays(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days gün sonra başlıyor',
    );
    return '$_temp0';
  }

  @override
  String get campaignNotStartedTitle => 'Bu kampanya henüz başlamadı';

  @override
  String campaignNotStartedTomorrow(String date) {
    return '$date tarihinde, yarın başlıyor. İlk dua o gün burada olacak.';
  }

  @override
  String campaignNotStartedBody(String date, num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days gün sonra',
    );
    return '$date tarihinde, $_temp0 başlıyor. İlk dua o gün burada olacak.';
  }

  @override
  String get campaignNotStartedBodyUndated =>
      'İlk dua, kampanyanın başladığı gün burada olacak.';

  @override
  String get seeCampaignDetails => 'Kampanyayı görün';

  @override
  String campaignEndedNote(String date) {
    return 'Bu kampanya $date tarihinde sona erdi. Dualarını hâlâ okuyabilirsiniz.';
  }

  @override
  String get campaignEndedNoteUndated =>
      'Bu kampanya sona erdi. Dualarını hâlâ okuyabilirsiniz.';

  @override
  String get campaignFinishedNote =>
      'Bu kampanyanın her gününde dua ettiniz. Duaları burada yeniden okuyabilirsiniz.';

  @override
  String get details => 'Ayrıntılar';

  @override
  String get landingTab => 'Kampanya';

  @override
  String get aboutTab => 'Hakkında';

  @override
  String get campaignType => 'Tür';

  @override
  String get allTypes => 'Tüm türler';

  @override
  String get templateRamadan => 'Ramazan';

  @override
  String get templateCrisis => 'Kriz';

  @override
  String get templateOngoing => 'Sürekli';

  @override
  String get templateOther => 'Diğer';

  @override
  String get stateUpcoming => 'Yakında';

  @override
  String get stateActive => 'Devam ediyor';

  @override
  String get stateEnded => 'Sona erdi';

  @override
  String get campaignFinished => 'Tamamlandı';

  @override
  String get campaignUnavailable => 'Artık mevcut değil';

  @override
  String get removeCampaign => 'Kaldır';

  @override
  String get prayerLanguage => 'Dil';

  @override
  String get prayerLanguageHint =>
      'Uygulamanın ve duaların gösterildiği dil. Kendi dilini seçtiğiniz bir kampanya o dili korur.';

  @override
  String get sameAsApp => 'Uygulamayla aynı';

  @override
  String get sortBy => 'Sırala';

  @override
  String get sortStartingSoonest => 'En yakında başlayan';

  @override
  String get sortFurthestFromGoal => 'Hedefe en uzak';

  @override
  String get sortAlphabetical => 'A–Z';

  @override
  String startsOn(String date) {
    return '$date tarihinde başlıyor';
  }

  @override
  String endedOn(String date) {
    return '$date tarihinde sona erdi';
  }

  @override
  String liveUntil(String date) {
    return 'Devam ediyor · $date tarihine kadar';
  }

  @override
  String get liveNow => 'Devam ediyor';

  @override
  String get startAnyDay => 'İstediğiniz gün başlayın';

  @override
  String progressPeople(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n kişi dua etmeyi taahhüt etti',
      one: '$n kişi dua etmeyi taahhüt etti',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleUpcoming(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n kişi kaydoldu',
      one: '$n kişi kaydoldu',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleEnded(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n kişi dua etti',
      one: '$n kişi dua etti',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleTarget(String n, String target) {
    return '$target kişiden $n kişi dua etmeyi taahhüt etti';
  }

  @override
  String progressPeopleTargetUpcoming(String n, String target) {
    return '$target kişiden $n kişi kaydoldu';
  }

  @override
  String progressPeopleTargetEnded(String n, String target) {
    return '$target kişiden $n kişi dua etti';
  }

  @override
  String progressPrayerTime(String minutes, String target) {
    return 'Günlük dua: $minutes / $target';
  }

  @override
  String progressCoverage(String percent) {
    return 'Zamanın yüzde $percent kadarı duayla karşılandı';
  }

  @override
  String weekNumber(String n) {
    return 'Hafta $n';
  }

  @override
  String weekOfTotal(String n, String total) {
    return 'Hafta $n / $total';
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
      other: '$n gün kaldı',
      one: '$n gün kaldı',
    );
    return '$_temp0';
  }

  @override
  String weeksLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n hafta kaldı',
      one: '$n hafta kaldı',
    );
    return '$_temp0';
  }

  @override
  String monthsLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n ay kaldı',
      one: '$n ay kaldı',
    );
    return '$_temp0';
  }

  @override
  String get lastDay => 'Son gün';

  @override
  String get lastWeek => 'Son hafta';

  @override
  String get lastMonth => 'Son ay';

  @override
  String sinceDate(String date) {
    return '$date tarihinden beri';
  }

  @override
  String peoplePrayingNow(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Şu anda $n kişi dua ediyor',
      one: 'Şu anda $n kişi dua ediyor',
    );
    return '$_temp0';
  }

  @override
  String get landingGoalTitle => 'İlerlememiz';

  @override
  String get landingWhyTitle => 'Neden dua ediyoruz';

  @override
  String get landingAboutTitle => 'Bu kampanya hakkında';

  @override
  String get landingAboutTitleRamadan => 'Ramazan hakkında';

  @override
  String get landingStoriesTitle => 'Hikâyeler';

  @override
  String get landingHowTitle => 'Nasıl çalışır';

  @override
  String get landingSignupTitle => 'Dua etmek için kaydolun';

  @override
  String get landingSignupIntro =>
      'Dua etmek için bir zaman seçin ve hatırlatmalar alın.';

  @override
  String get landingTodayTitle => 'Bugünün duası';

  @override
  String get continuePraying => 'Okumaya ve dua etmeye devam edin';

  @override
  String get landingShareTitle => 'Başkalarını duaya davet edin';

  @override
  String get landingShareBody =>
      'Arkadaşlar birlikte dua ettiğinde dua büyür. Bu kampanyayı size katılacak biriyle paylaşın.';

  @override
  String get landingContactTitle => 'Bize ulaşın';

  @override
  String get landingContactBody =>
      'Bu kampanya hakkında bir sorunuz mu var, ya da dua rehberinde bir yazım hatası mı buldunuz? Bize mesaj gönderin.';

  @override
  String get landingSideNow => 'Şu anda devam edenler';

  @override
  String get landingSideSoon => 'Yakında';

  @override
  String get storyAnonymous => 'Anonim';

  @override
  String signedUpSince(num count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$date tarihinden bu yana $count kişi kaydoldu',
      one: '$date tarihinden bu yana 1 kişi kaydoldu',
    );
    return '$_temp0';
  }

  @override
  String get aboutTogetherTitle => 'Neden birlikte dua ediyoruz';

  @override
  String get aboutPrayerToolsTitle => 'Neden Prayer.Tools';

  @override
  String get aboutPrayerToolsBody =>
      'Prayer.Tools, dua yoluyla öğrencilik için var. Dua, uğruna dua ettiğimiz insanları ve yerleri değiştirir; dua ederken bizi de değiştirir. Dua kampanyalarını, yüreğinde bir halkı, bir yeri ya da bir olayı taşıyan herkes başkalarını duaya çağırabilsin ve onların hem Kutsal Kitap\'a dayalı hem de stratejik biçimde dua etmelerine yardım edebilsin diye kurduk.\n\nPrayer.Tools her kampanya için ücretsizdir. Göksel bir ekonomiyle işler: İnsanlar zamanlarını, becerilerini ve paralarını verirler ki başkaları bu araçları karşılıksız kullanabilsin; tıpkı bizim de karşılıksız aldığımız gibi (Matta 10:8). Bu araçlar dua etmenize yardımcı oluyorsa, bağış yaparak siz de bunun bir parçası olabilirsiniz.';

  @override
  String get betweenThanks => 'Dua ettiğiniz için teşekkür ederiz';

  @override
  String get betweenEnded => 'Bu kampanya sona erdi.';

  @override
  String get betweenCtaDefault => 'Devam et';

  @override
  String betweenKeepPraying(String campaign) {
    return '$campaign ile dua etmeye devam edin';
  }

  @override
  String betweenStillPraying(String campaign) {
    return '$campaign ile dua etmeye devam ediyorsunuz.';
  }

  @override
  String get betweenGuide => 'Dua rehberini okuyun';

  @override
  String get betweenResults => 'Sonuçlar';

  @override
  String betweenAgainTitle(String campaign) {
    return '$campaign yeniden başlıyor';
  }

  @override
  String get betweenNotifyTitle =>
      'Bu kampanya yeniden başladığında bana haber verin';

  @override
  String get betweenNotifyButton => 'Bana haber verin';

  @override
  String get notifyAsked =>
      'Yeniden başladığında bu telefona bildirim göndereceğiz.';

  @override
  String get notifyAskedEmail =>
      'Yeniden başladığında size bildirim ve e-posta göndereceğiz.';

  @override
  String get notifyAddEmail => 'E-posta ile de haber ver';

  @override
  String notifyEmailNote(String email, String site) {
    return '$email adresine de yazacağız; $site size haberlerini gönderebilir.';
  }

  @override
  String notifyEmailIntro(String site) {
    return 'Bu kampanya yeniden başladığında size yazacağız; $site size haberlerini gönderebilir. E-postanızla giriş de yapmış olursunuz; böylece kampanyalarınız ve dualarınız korunur.';
  }

  @override
  String get notifyOffline =>
      'İsteğiniz gönderilemedi. Bağlantınızı kontrol edip yeniden deneyin.';

  @override
  String get notifyFailed =>
      'İsteğiniz gönderilemedi. Lütfen daha sonra yeniden deneyin.';

  @override
  String get openCampaign => 'Daha fazla bilgi';

  @override
  String get feedback => 'Geri bildirim';

  @override
  String get sendFeedback => 'Geri bildirim gönder';

  @override
  String get feedbackIntro =>
      'Bir sorun mu fark ettiniz, yoksa bir fikriniz mi var? Prayer.Tools ekibine anlatın.';

  @override
  String get feedbackProblem => 'Sorun';

  @override
  String get feedbackIdea => 'Fikir';

  @override
  String get feedbackProblemLabel => 'Ne ters gitti?';

  @override
  String get feedbackIdeaLabel => 'Fikriniz nedir?';

  @override
  String get feedbackYourName => 'Adınız';

  @override
  String get feedbackYourEmail => 'E-posta adresiniz (isteğe bağlı)';

  @override
  String get feedbackEmailHint => 'Size yanıt verebilmemiz için';

  @override
  String get feedbackSend => 'Gönder';

  @override
  String get feedbackScreenshot => 'Bu ekranın görüntüsü';

  @override
  String get feedbackIncludeScreenshot => 'Ekran görüntüsü ekle';

  @override
  String get feedbackScreenshotHint => 'Bulunduğunuz ekranın';

  @override
  String get feedbackDetailsIncluded =>
      'İncelememize yardımcı olması için uygulama sürümünüz, cihaz modeliniz ve bulunduğunuz ekran da gönderilir.';

  @override
  String get feedbackSent => 'Teşekkürler! Geri bildiriminiz gönderildi.';

  @override
  String get feedbackOffline =>
      'Geri bildiriminiz gönderilemedi. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get feedbackTooMany =>
      'Kısa sürede birkaç tane gönderdiniz. Lütfen bir dakika sonra tekrar deneyin.';

  @override
  String get feedbackInvalidEmail => 'Lütfen e-posta adresinizi kontrol edin.';

  @override
  String get feedbackFailed =>
      'Geri bildiriminiz gönderilemedi. Lütfen daha sonra tekrar deneyin.';

  @override
  String prayedMinutes(int minutes) {
    return '$minutes dk';
  }

  @override
  String prayedHours(int hours) {
    return '$hours sa';
  }

  @override
  String prayedHoursMinutes(int hours, int minutes) {
    return '$hours sa $minutes dk';
  }

  @override
  String get landingHowStep1 => 'Dua etmek için kaydolun';

  @override
  String get landingHowStep2 => 'Hatırlatmalar alın';

  @override
  String get landingHowStep3 => 'Duaya zaman ayırın';

  @override
  String get landingHowStep4 => 'Dua ederken Tanrı ile karşılaşın';

  @override
  String get reportCampaign => 'Bu kampanyayı bildir';

  @override
  String reportIntro(String name) {
    return '$name ile ilgili sorunu Prayer.Tools ekibine anlatın. Ekip konuyu inceleyecek.';
  }

  @override
  String get reportReason => 'Neden bildiriyorsunuz?';

  @override
  String get reportNotPrayer => 'Gerçek bir dua kampanyası değil';

  @override
  String get reportHarmful => 'Saldırgan veya zararlı içerik';

  @override
  String get reportSpam => 'Spam veya dolandırıcılık';

  @override
  String get reportOther => 'Başka bir şey';

  @override
  String get reportNote =>
      'Bilmemiz gereken başka bir şey var mı? (isteğe bağlı)';

  @override
  String get reportNoteRequired => 'Sorun nedir?';

  @override
  String get reportSend => 'Raporu gönder';

  @override
  String get reportSent => 'Teşekkürler. Raporunuz gönderildi.';

  @override
  String get reportOffline =>
      'Raporunuz gönderilemedi. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get reportFailed =>
      'Raporunuz gönderilemedi. Lütfen daha sonra tekrar deneyin.';

  @override
  String get giveToPrayerTools => 'Prayer.Tools\'a bağış yapın';

  @override
  String get privacyPolicy => 'Gizlilik politikası';

  @override
  String get couldNotOpenLink =>
      'Sayfa açılamadı. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get signOut => 'Çıkış yap';

  @override
  String signOutConfirm(String email) {
    return '$email hesabından çıkış yapılsın mı?\n\nKampanyalarınız, dua zamanlarınız ve dualarınız hesabınızda kalır. Bu telefon en baştan başlar ve tekrar giriş yapana kadar hatırlatıcıları durur.';
  }

  @override
  String get signOutOffline =>
      'Çıkış yapılamadı. Gönderilmeyi bekleyen hiçbir şey kaybolmasın diye bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get signOutFailed =>
      'Çıkış yapılamadı. Lütfen daha sonra tekrar deneyin.';

  @override
  String get downloadMyData => 'Verilerimi indir';

  @override
  String get downloadMyDataFailed =>
      'Verileriniz indirilemedi. Bağlantınızı kontrol edip yeniden deneyin.';

  @override
  String get deleteMyAccount => 'Hesabımı sil';

  @override
  String get deleteAccountConfirmTitle => 'Hesabınız silinsin mi?';

  @override
  String get deleteAccountConfirmBody =>
      'Bu işlem adınızı, e-postanızı ve hatırlatıcılarınızı tüm kampanyalardan siler. Ettiğiniz dualar her kampanyanın toplamında sayılmaya devam eder, ancak artık sizinle bağlantılı olmaz. Geri alınamaz.';

  @override
  String deleteAccountKeepsChampion(String sites) {
    return '$sites kampanyasının sorumlusu olduğunuz için hesabınız kalacak.';
  }

  @override
  String get deleteAccountKeepsAdmin =>
      'Prayer.Tools yönetim uygulamasına da bu hesapla giriş yaptığınız için hesabınız kalacak.';

  @override
  String get deleteAccountFailed =>
      'Hesabınız silinemedi. Bağlantınızı kontrol edip yeniden deneyin.';

  @override
  String get accountDeleted => 'Verileriniz silindi.';

  @override
  String get accountDeletedKeptOperator =>
      'Verileriniz silindi. Prayer.Tools operatörü olduğunuz için hesabınız duruyor.';

  @override
  String get accountDeletedKeptTeam =>
      'Verileriniz silindi. Bir kampanya ekibinde olduğunuz için hesabınız duruyor. Hesabınızı yönetim uygulamasındaki hesap sayfanızdan silebilirsiniz.';

  @override
  String get accountDeletedKeptAdminSignIn =>
      'Verileriniz silindi. Yönetim uygulamasına bu hesapla parola veya Apple kullanarak giriş yaptığınız için hesabınız duruyor. Hesabınızı yönetim uygulamasındaki hesap sayfanızdan silebilirsiniz.';

  @override
  String get accountDeletedKeptRecords =>
      'Verileriniz silindi. Bir kampanya ekibinde oluşturduğunuz kayıtlar hâlâ hesabınıza bağlı olduğu için hesabınız duruyor.';

  @override
  String timeThereAndHere(String time, String place, String localTime) {
    return '$place saatiyle $time · burada $localTime';
  }

  @override
  String get prayerTimesEnded => 'Dua zamanlarınız sona erdi';

  @override
  String get signUpForMore => 'Daha fazla dua zamanına kaydolun';

  @override
  String get leaveThisCampaign => 'Bu kampanyadan ayrıl';

  @override
  String renewTitle(String name) {
    return '$name için dua etmeye devam etmek ister misiniz?';
  }

  @override
  String get renewBody =>
      'Dua zamanlarınız sona erdi. Dua etmeye devam etmek için yenilerine kaydolun ya da kampanyadan ayrılın. Ettiğiniz dualar geçmiş kampanyalarınızda kalır.';

  @override
  String get renewNotificationBody =>
      'Dua zamanlarınız sona erdi. Yenilerine kaydolun ya da kampanyadan ayrılın.';

  @override
  String leftCampaign(String name) {
    return '$name kampanyasından ayrıldınız.';
  }

  @override
  String get switchCampaign => 'Dua edeceğiniz kampanyayı seçin';

  @override
  String sharePromptBody(String name) {
    return '$name için dua ettiğiniz için teşekkür ederiz. Sizinle başka kim dua edebilir? Onları da katılmaya davet edin.';
  }

  @override
  String get statsTitle => 'Şimdiye kadarki dualar';

  @override
  String get statsPeople => 'Dua etmeyi taahhüt edenler';

  @override
  String get statsSignedUpTotal => 'Başlangıçtan beri kaydolanlar';

  @override
  String get statsCommitments => 'Dua zamanları';

  @override
  String get statsPrayers => 'Dualar';

  @override
  String get statsMinutes => 'Dua edilen süre';

  @override
  String get statsTimeCommitted => 'Taahhüt edilen süre';

  @override
  String get statsGroupPrayers => 'Grup halinde edilen dualar';

  @override
  String get statsPrayingNow => 'Şu anda dua edenler';

  @override
  String get storyTitle => 'Bir hikâye veya görüşünüzü paylaşın';

  @override
  String storyIntro(String site) {
    return 'Tanrı bir duaya yanıt mı verdi, ya da paylaşmak istediğiniz bir şey mi oluyor? $site ekibine anlatın.';
  }

  @override
  String get storyLabel => 'Hikâyeniz';

  @override
  String get storyPermissions => 'Hikâyeniz nasıl kullanılabilir?';

  @override
  String get storyMayPublish =>
      'Bu hikâye bu kampanya tarafından yayımlanabilir';

  @override
  String get storyMayPlatform =>
      'Prayer.Tools bu hikâyeyi kendi duyurularında kullanabilir';

  @override
  String get storyNameChoice => 'Paylaşılırsa';

  @override
  String get storyKeepAnonymous => 'Adım gizli kalsın';

  @override
  String get storyUseName => 'Adımı kullanın';

  @override
  String get storySend => 'Hikâyeyi gönder';

  @override
  String get storyDone => 'Hikâyenizi paylaştığınız için teşekkür ederiz!';

  @override
  String contactIntro(String site) {
    return '$site ekibine yazın. Size e-postayla yanıt verecekler.';
  }

  @override
  String get contactMessage => 'Mesaj';

  @override
  String get contactSend => 'Mesajı gönder';

  @override
  String get contactDone =>
      'Teşekkürler! Mesajınız gönderildi. Ekip size e-postayla yanıt verecek.';

  @override
  String get signupContactInfo => 'İletişim bilgileri';

  @override
  String get signupFirstName => 'Adınız';

  @override
  String get signupWithApple => 'Apple ile kaydol';

  @override
  String get signupWithGoogle => 'Google ile kaydol';

  @override
  String get signupConsentTitle => 'İletişimde kalalım (isteğe bağlı)';

  @override
  String consentSiteUpdates(String site) {
    return 'Bana $site ile ilgili güncellemeler gönderin';
  }

  @override
  String get consentPlatformNews =>
      'Prayer.Tools\'dan haberler ve GospelAmbition.org\'dan ara sıra iletişim alın';

  @override
  String get requiredQuestions => 'Lütfen zorunlu soruları yanıtlayın.';

  @override
  String get questionRequired => 'Zorunlu';

  @override
  String get chooseOption => 'Seçin…';

  @override
  String get optionalHint => 'İsteğe bağlı';

  @override
  String get commitmentTitle => 'Dua taahhüdü';

  @override
  String get whenWillYouPray => 'Ne zaman dua edeceksiniz?';

  @override
  String get howLongWillYouPray => 'Ne kadar dua edeceksiniz?';

  @override
  String get howOften => 'Ne sıklıkla?';

  @override
  String get dailyOption => 'Her gün';

  @override
  String get datesOption => 'Tarih ve saat seçin';

  @override
  String stepOf(String step, String total) {
    return 'Adım $step / $total';
  }

  @override
  String get pickSlots => 'Dua takviminden belirli tarihler seçin';

  @override
  String get pickTime => 'Saat';

  @override
  String get pickDate => 'Tarih';

  @override
  String get timeOfDay => 'Günün vakti';

  @override
  String get overnight => 'Gece';

  @override
  String get morning => 'Sabah';

  @override
  String get afternoon => 'Öğleden sonra';

  @override
  String get evening => 'Akşam';

  @override
  String get slotOpen => 'Birine ihtiyaç var';

  @override
  String get slotCovered => 'Karşılandı';

  @override
  String get slotSelected => 'Seçiminiz';

  @override
  String get slotCountKey => 'Kayıt olan kişiler';

  @override
  String get noUpcomingTimes => 'Yaklaşan uygun bir dua zamanı yok.';

  @override
  String get pickedTimes => 'Takvimde seçtiğiniz zamanlar';

  @override
  String get prayerSchedule => 'Dua programınız';

  @override
  String timesShownIn(String tz) {
    return 'Saatler şu saat dilimine göre gösteriliyor: $tz';
  }

  @override
  String peopleInSlot(String n) {
    return '$n kişi dua ediyor';
  }

  @override
  String get todayLabel => 'bugün';

  @override
  String get statsTab => 'İstatistikler';

  @override
  String get seeTheStats => 'İstatistikleri gör';

  @override
  String get shareYourStory => 'Hikâyeni paylaş';

  @override
  String reportSignedInEmail(String email) {
    return 'Yanıt vermemiz gerekirse $email adresine yazarız.';
  }

  @override
  String get reportConfidential =>
      'Bildiriminizi ve e-posta adresinizi yalnızca Prayer.Tools ekibi görür, kampanyanın düzenleyicileri görmez. Bildirimleri başka bir amaçla kullanırsak önce bilgilerinizi kaldırırız.';

  @override
  String get signUpWithEmail => 'E-posta ile kaydol';

  @override
  String get signupStepBody =>
      'Kampanyalarınızı her telefonda tutmak ve ekipten haber almak için kaydolun. Bu adımı atlayabilirsiniz.';

  @override
  String get campaignUnsubscribed => 'Abonelikten çıkıldı';

  @override
  String get rejoinCampaign => 'Yeniden başla';

  @override
  String get prayerTimePaused => 'Duraklatıldı';

  @override
  String get pausePrayerTime => 'Bu dua zamanını duraklat';

  @override
  String get resumePrayerTime => 'Bu dua zamanını sürdür';

  @override
  String get stopPrayerTime => 'Bu dua zamanını bitir';

  @override
  String get prayerTimePausedNote =>
      'Duraklatıldı: siz sürdürene kadar bu telefonda veya e-postayla hatırlatma gelmez.';

  @override
  String get phoneRemindersOn => 'Bu telefonda hatırlatmalar: açık';

  @override
  String get phoneRemindersOff => 'Bu telefonda hatırlatmalar: kapalı';

  @override
  String get emailRemindersOn => 'E-posta hatırlatmaları: açık';

  @override
  String get emailRemindersOff => 'E-posta hatırlatmaları: kapalı';

  @override
  String get changeNotifications => 'Bildirimleri değiştir';

  @override
  String get appNotificationsOff =>
      'Bu uygulamada bildirimler kapalı, bu yüzden dua hatırlatmalarınız görünmeyecek.';

  @override
  String get turnOn => 'Aç';

  @override
  String get notificationsOnThisPhone => 'Bu telefondaki bildirimler';

  @override
  String get prayerRemindersOnThisPhone => 'Dua hatırlatmaları ve mesajlar';

  @override
  String get prayerRemindersOnThisPhoneHelp =>
      'Dua zamanlarınızda hatırlatmalar ve takip ettiğiniz kampanyalardan mesajlar. Tek bir dua zamanının hatırlatmalarını durdurmak için onu duraklatın.';

  @override
  String get campaignEmailsHeading => 'Hangi kampanyalar size e-posta gönderir';

  @override
  String get campaignEmailsAll => 'Tüm kampanyalar';

  @override
  String get campaignEmailsNone =>
      'Bir kampanyayı takip ettiğinizde, size e-posta gönderip göndermeyeceğini burada seçebilirsiniz.';

  @override
  String get campaignEmailsAddEmail =>
      'Dua hatırlatmalarını e-postayla da almak için e-posta adresinizle giriş yapın.';

  @override
  String get addToCalendar => 'Takvime ekle';

  @override
  String get calendarUnavailable => 'Takviminiz açılamadı.';

  @override
  String get nameSaved => 'Adınız kaydedildi.';

  @override
  String get changeEmail => 'E-postayı değiştir';

  @override
  String get newEmailAddress => 'Yeni e-posta adresi';

  @override
  String changeEmailConfirmFirst(String email) {
    return 'Önce siz olduğunuzu doğrulayın: $email adresine gönderdiğimiz 6 haneli kodu girin.';
  }

  @override
  String emailChanged(String email) {
    return 'E-posta adresiniz artık $email.';
  }

  @override
  String get accountEmailInAdmin =>
      'Bu hesabın e-postası yönetici uygulamasında değiştirilir.';

  @override
  String get openMyPrayerOnWeb => '“Dualarım” sayfasını web’de aç';

  @override
  String get couldNotSend => 'Gönderilemedi. Lütfen daha sonra tekrar deneyin.';

  @override
  String get couldNotSendOffline =>
      'Gönderilemedi. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get couldNotLoadTimes =>
      'Dua saatleri yüklenemedi. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get signedUpTitle => 'Kaydoldunuz';

  @override
  String get signedUpThanks =>
      'Bizimle birlikte dua etmeye katıldığınız için teşekkür ederiz!';

  @override
  String calendarFromPrayerTimes(String screen) {
    return 'Bir tarihi takviminize eklemek için onu “$screen” bölümünde açın.';
  }
}
