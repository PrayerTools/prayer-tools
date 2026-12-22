// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_strings.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppStringsId extends AppStrings {
  AppStringsId([String locale = 'id']) : super(locale);

  @override
  String get appName => 'Prayer.Tools';

  @override
  String get home => 'Beranda';

  @override
  String get pray => 'Berdoa';

  @override
  String get campaigns => 'Kampanye';

  @override
  String nCampaigns(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kampanye',
      one: '1 Kampanye',
      zero: 'Tidak Ada Kampanye',
    );
    return '$_temp0';
  }

  @override
  String get searchCampaigns => 'Cari Kampanye';

  @override
  String get prayerTimes => 'Waktu doa';

  @override
  String get yourPrayerTimes => 'Waktu doa Anda';

  @override
  String get settings => 'Pengaturan';

  @override
  String get accountSection => 'Akun';

  @override
  String get signInIntro =>
      'Masuk agar kampanye dan doa Anda ada di setiap ponsel dan di prayer.tools.';

  @override
  String get signInWithGoogle => 'Masuk dengan Google';

  @override
  String get signInWithApple => 'Masuk dengan Apple';

  @override
  String get signInWithEmail => 'Masuk dengan email';

  @override
  String get signIn => 'Masuk';

  @override
  String get emailAddress => 'Alamat email';

  @override
  String get emailSendCode => 'Kirimi saya kode';

  @override
  String emailCodeSent(String email) {
    return 'Kami mengirim kode 6 digit ke $email. Masukkan di sini.';
  }

  @override
  String get emailCodeLabel => 'Kode 6 digit';

  @override
  String get emailCodeWrong =>
      'Kode itu salah atau sudah kedaluwarsa. Periksa lagi atau minta yang baru.';

  @override
  String get emailCodeTooMany =>
      'Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.';

  @override
  String emailCodeTooManyWait(String wait) {
    return 'Terlalu banyak percobaan. Coba lagi dalam $wait.';
  }

  @override
  String get emailResendCode => 'Kirim kode baru';

  @override
  String emailResendCodeIn(String time) {
    return 'Kirim kode baru ($time)';
  }

  @override
  String get emailUseAnother => 'Gunakan email lain';

  @override
  String get signInNamedNote =>
      'Kampanye yang Anda ikuti akan melihat nama dan email Anda.';

  @override
  String signedInAs(String email) {
    return 'Masuk sebagai $email';
  }

  @override
  String get signInFailed => 'Gagal masuk. Silakan coba lagi.';

  @override
  String get signInOffline =>
      'Tidak dapat masuk. Periksa koneksi Anda dan coba lagi.';

  @override
  String get signInConfirmOnWeb =>
      'Akun ini perlu dikonfirmasi di situs web terlebih dahulu. Masuklah di sana dengan login Google atau Apple yang sama, lalu coba lagi di sini.';

  @override
  String get combinedTimesIntro =>
      'Di situs web Anda punya waktu doa lain untuk kampanye yang Anda doakan hari demi hari. Di sana setiap orang punya satu waktu doa, jadi kami menyimpan yang sudah lebih jauh Anda jalani.';

  @override
  String combinedTimeLine(String campaign, String time) {
    return '$campaign: sekarang Anda berdoa pukul $time';
  }

  @override
  String get combinedTimesChange => 'Ubah waktu';

  @override
  String get openWebsite => 'Buka situs web';

  @override
  String get language => 'Bahasa';

  @override
  String get retry => 'Coba lagi';

  @override
  String get couldNotLoadCampaignsMessage => 'Tidak dapat memuat kampanye.';

  @override
  String get selectCampaign => 'Pilih kampanye';

  @override
  String get deselect => 'Batalkan pilihan';

  @override
  String get campaign => 'Kampanye';

  @override
  String get couldNotLoadCampaignDetailsMessage =>
      'Tidak dapat memuat detail kampanye.';

  @override
  String get share => 'Bagikan';

  @override
  String get search => 'Cari';

  @override
  String get appearance => 'Tampilan';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Terang';

  @override
  String get themeDark => 'Gelap';

  @override
  String get campaignsTab => 'Kampanye';

  @override
  String get pauseAndPray => 'Berhenti & Berdoa';

  @override
  String get select => 'Pilih';

  @override
  String get selected => 'Dipilih';

  @override
  String get yes => 'Ya';

  @override
  String get no => 'Tidak';

  @override
  String get partial => 'Sebagian';

  @override
  String get status => 'Status';

  @override
  String get amen => 'Amin';

  @override
  String get timerStart => 'Mulai timer doa';

  @override
  String get timerPause => 'Jeda timer doa';

  @override
  String get timerRestart => 'Mulai lagi timer doa';

  @override
  String get timerLength => 'Pilih berapa lama berdoa';

  @override
  String get timerDone => 'Selesai';

  @override
  String timerMin(int n) {
    return '$n mnt';
  }

  @override
  String get timerSound => 'Bunyi saat waktu habis';

  @override
  String get timerNotificationBody => 'Waktu doamu sudah selesai.';

  @override
  String get groupQuestion => 'Berdoa secara kelompok?';

  @override
  String get groupTellUs => 'Beri tahu kami berapa orang';

  @override
  String get groupCount => 'Berapa orang yang berdoa bersama (termasuk Anda)?';

  @override
  String get groupSubmit => 'Kirim';

  @override
  String get groupThanks => 'Terima kasih! Doa kelompok Anda sudah dihitung.';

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

    return 'Masukkan angka dari $minString sampai $maxString.';
  }

  @override
  String get noCampaignSelected => 'Pilih kampanye untuk mulai berdoa.';

  @override
  String get couldNotLoadPrayerContent => 'Tidak dapat memuat isi doa.';

  @override
  String get noPrayerContentAvailable => 'Tidak ada doa untuk hari ini.';

  @override
  String get prayerThankYouTitle => 'Terima kasih telah berdoa';

  @override
  String get prayedToday => 'Sudah berdoa hari ini';

  @override
  String get pictureCreditLabel => 'Sumber gambar';

  @override
  String get clearSearchLabel => 'Hapus pencarian';

  @override
  String get forwardLabel => 'Berikutnya';

  @override
  String get prayerRecordedAnnouncement => 'Doa tercatat';

  @override
  String prayingWithYou(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orang sedang berdoa',
    );
    return '$_temp0';
  }

  @override
  String get newPrayerTime => 'Waktu doa baru';

  @override
  String get editPrayerTime => 'Ubah waktu doa';

  @override
  String signUpToPray(String name) {
    return 'Kapan Anda akan berdoa untuk $name?';
  }

  @override
  String prayerTimeNumber(int n) {
    return 'Waktu doa $n';
  }

  @override
  String get addAnotherTime => 'Tambah waktu lain';

  @override
  String get removeThisTime => 'Hapus waktu ini';

  @override
  String get timezone => 'Zona waktu';

  @override
  String get save => 'Simpan';

  @override
  String get time => 'Waktu';

  @override
  String get daysOfWeek => 'Hari dalam seminggu';

  @override
  String get everyDay => 'Setiap hari';

  @override
  String get noDaysSelected => 'Belum ada hari yang dipilih';

  @override
  String get changeNotSaved =>
      'Sebuah perubahan tidak dapat disimpan di Prayer.Tools, jadi perubahan itu dibatalkan.';

  @override
  String get prayerTimeNotSavedEnded =>
      'Kampanye ini telah berakhir, jadi waktu doa tidak disimpan.';

  @override
  String get prayerTimeNotSavedLimit =>
      'Satu kampanye dapat memiliki paling banyak 24 waktu doa, jadi waktu ini tidak disimpan.';

  @override
  String get prayerTimeLimitReached =>
      'Kampanye ini sudah memiliki 24 waktu doa, batas maksimumnya.';

  @override
  String get prayerTimeSaved => 'Waktu doa disimpan.';

  @override
  String monthlyOnDay(int day) {
    String _temp0 = intl.Intl.pluralLogic(
      day,
      locale: localeName,
      other: 'Tanggal $day setiap bulan',
      one: 'Tanggal 1 setiap bulan',
    );
    return '$_temp0';
  }

  @override
  String monthlyOnWeekday(String weekday) {
    return '$weekday pertama setiap bulan';
  }

  @override
  String get onChosenDates => 'Pada tanggal pilihan';

  @override
  String get dayOfMonth => 'Tanggal';

  @override
  String get prayerLength => 'Berapa lama';

  @override
  String minutesLabel(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes menit',
      one: '1 menit',
    );
    return '$_temp0';
  }

  @override
  String get reminderNotificationTitle => 'Waktunya berdoa';

  @override
  String get reminderNotificationBody =>
      'Buka Prayer.Tools untuk memulai doa hari ini.';

  @override
  String get notifications => 'Notifikasi';

  @override
  String get notificationsDisabledStatus =>
      'Notifikasi dimatikan, jadi pengingat doa Anda tidak akan muncul.';

  @override
  String get notificationsHowToEnable =>
      'Ketuk di bawah untuk membuka pengaturan, lalu izinkan notifikasi untuk Prayer.Tools.';

  @override
  String get exactAlarmsDisabledStatus =>
      'Prayer.Tools tidak diizinkan memakai alarm tepat waktu, jadi pengingat doa Anda bisa terlambat beberapa menit.';

  @override
  String get allowExactAlarms => 'Izinkan alarm tepat waktu';

  @override
  String get exactAlarmsPromptBody =>
      'Agar pengingat doa Anda tiba tepat waktu, izinkan Prayer.Tools memakai alarm tepat waktu.';

  @override
  String get allow => 'Izinkan';

  @override
  String get notNow => 'Nanti saja';

  @override
  String get enableNotifications => 'Aktifkan notifikasi';

  @override
  String get openSettings => 'Buka pengaturan';

  @override
  String get wizardWelcomeTitle => 'Selamat datang di Prayer.Tools';

  @override
  String get wizardWelcomeBody =>
      'Prayer.Tools membantu Anda bergabung dalam kampanye doa bagi berbagai tempat dan suku bangsa. Kami akan membantu Anda memilih kampanye dan waktu untuk berdoa.';

  @override
  String get wizardGetStarted => 'Mulai';

  @override
  String get wizardChooseCampaignTitle => 'Pilih kampanye';

  @override
  String wizardConfirmCampaignTitle(String name) {
    return 'Berdoa untuk $name?';
  }

  @override
  String get wizardConfirmCampaignBody =>
      'Kami akan menampilkan doa-doa kampanye ini. Selanjutnya, pilih kapan Anda akan berdoa. Anda dapat mengubahnya nanti.';

  @override
  String get wizardPrayerTimeTitle => 'Pilih waktu untuk berdoa';

  @override
  String wizardPrayerTimeBody(String name) {
    return 'Kapan Anda akan berdoa untuk $name? Kami dapat mengingatkan Anda di ponsel ini.';
  }

  @override
  String get back => 'Kembali';

  @override
  String get continueLabel => 'Lanjut';

  @override
  String get skip => 'Lewati';

  @override
  String get enableNotificationsPromptBody =>
      'Aktifkan notifikasi agar kabar ini juga sampai di ponsel Anda.';

  @override
  String get enableNotificationsButton => 'Aktifkan notifikasi';

  @override
  String get signUp => 'Daftar';

  @override
  String shareMessage(String name) {
    return 'Berdoalah bersama saya untuk $name — dapatkan aplikasi Prayer.Tools:';
  }

  @override
  String get shareLink => 'Bagikan tautan';

  @override
  String scanToPray(String name) {
    return 'Pindai untuk mendapatkan aplikasi dan berdoa untuk $name';
  }

  @override
  String appVersion(String version) {
    return 'Versi $version';
  }

  @override
  String get previousDay => 'Hari sebelumnya';

  @override
  String get nextDay => 'Hari berikutnya';

  @override
  String get pressBackAgainToExit => 'Tekan kembali sekali lagi untuk keluar';

  @override
  String get cancel => 'Batal';

  @override
  String get chooseCampaign => 'Pilih kampanye';

  @override
  String get addAnotherCampaign => 'Tambah kampanye lain';

  @override
  String get moreActions => 'Tindakan lainnya';

  @override
  String campaignEndedTitle(String name) {
    return '$name telah berakhir';
  }

  @override
  String get campaignEndedThanks =>
      'Terima kasih telah berdoa. Setiap doa yang Anda naikkan untuk kampanye ini telah didengar.';

  @override
  String prayersCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count doa',
      one: '1 doa',
    );
    return '$_temp0';
  }

  @override
  String get seeHowItWent => 'Lihat hasilnya';

  @override
  String get clearFromHome => 'Hapus dari Beranda';

  @override
  String get pastCampaigns => 'Kampanye sebelumnya';

  @override
  String get noPastCampaigns =>
      'Kampanye yang Anda doakan akan muncul di sini setelah berakhir atau setelah Anda meninggalkannya.';

  @override
  String get showAsGrid => 'Tampilkan sebagai kisi';

  @override
  String get showAsCarousel => 'Tampilkan sebagai korsel';

  @override
  String removeCampaignTitle(String name) {
    return 'Berhenti berdoa untuk $name?';
  }

  @override
  String get removeCampaignBody =>
      'Kampanye ini akan dihapus dari layar beranda Anda. Anda dapat menambahkannya lagi kapan saja.';

  @override
  String lastPrayerTimeIntro(String name) {
    return 'Ini adalah waktu doa terakhir Anda untuk $name.';
  }

  @override
  String removeCampaignPrayerTimes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count waktu doanya akan dihapus.',
      one: 'Waktu doanya akan dihapus.',
    );
    return '$_temp0';
  }

  @override
  String get stopPraying => 'Berhenti berdoa';

  @override
  String get noPrayerTimesYet => 'Belum ada waktu doa';

  @override
  String get reminderCampaign => 'Kampanye';

  @override
  String get sortEarliestFirst => 'Paling awal dulu';

  @override
  String get sortByCampaign => 'Per kampanye';

  @override
  String get noCampaignsForPrayerTime =>
      'Pilih kampanye untuk mendaftar waktu doa.';

  @override
  String reminderNotificationBodyForGroup(String name) {
    return 'Buka Prayer.Tools untuk berdoa bagi $name.';
  }

  @override
  String prayForNextGroup(String name) {
    return 'Berdoa untuk $name';
  }

  @override
  String get map => 'Peta';

  @override
  String get filters => 'Filter';

  @override
  String get allLanguages => 'Semua bahasa';

  @override
  String get allStatuses => 'Semua status';

  @override
  String nSelected(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dipilih',
      one: '1 dipilih',
      zero: 'Tidak ada yang dipilih',
    );
    return '$_temp0';
  }

  @override
  String get clear => 'Hapus';

  @override
  String get done => 'Selesai';

  @override
  String get clearFilters => 'Hapus filter';

  @override
  String get chooseDay => 'Pilih hari';

  @override
  String dayNumber(int day) {
    return 'Hari $day';
  }

  @override
  String dayOfTotal(int day, int total) {
    return 'Hari $day dari $total';
  }

  @override
  String dayLocked(int day) {
    return 'Hari $day, belum dibuka';
  }

  @override
  String dayPrayed(int day) {
    return 'Hari $day, sudah didoakan';
  }

  @override
  String get startsTomorrow => 'Dimulai besok';

  @override
  String startsInDays(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Dimulai dalam $days hari',
    );
    return '$_temp0';
  }

  @override
  String get campaignNotStartedTitle => 'Kampanye ini belum dimulai';

  @override
  String campaignNotStartedTomorrow(String date) {
    return 'Kampanye ini dimulai pada $date, besok. Doa pertamanya akan ada di sini pada hari itu.';
  }

  @override
  String campaignNotStartedBody(String date, num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'dalam $days hari',
    );
    return 'Kampanye ini dimulai pada $date, $_temp0. Doa pertamanya akan ada di sini pada hari itu.';
  }

  @override
  String get campaignNotStartedBodyUndated =>
      'Doa pertamanya akan ada di sini pada hari kampanye dimulai.';

  @override
  String get seeCampaignDetails => 'Lihat kampanye';

  @override
  String campaignEndedNote(String date) {
    return 'Kampanye ini berakhir pada $date. Anda tetap dapat membaca doa-doanya.';
  }

  @override
  String get campaignEndedNoteUndated =>
      'Kampanye ini telah berakhir. Anda tetap dapat membaca doa-doanya.';

  @override
  String get campaignFinishedNote =>
      'Anda telah berdoa setiap hari dalam kampanye ini. Anda dapat membacanya lagi di sini.';

  @override
  String get details => 'Detail';

  @override
  String get landingTab => 'Kampanye';

  @override
  String get aboutTab => 'Tentang';

  @override
  String get campaignType => 'Jenis';

  @override
  String get allTypes => 'Semua jenis';

  @override
  String get templateRamadan => 'Ramadan';

  @override
  String get templateCrisis => 'Krisis';

  @override
  String get templateOngoing => 'Berkelanjutan';

  @override
  String get templateOther => 'Lainnya';

  @override
  String get stateUpcoming => 'Akan datang';

  @override
  String get stateActive => 'Sedang berlangsung';

  @override
  String get stateEnded => 'Berakhir';

  @override
  String get campaignFinished => 'Selesai';

  @override
  String get campaignUnavailable => 'Tidak tersedia lagi';

  @override
  String get removeCampaign => 'Hapus';

  @override
  String get prayerLanguage => 'Bahasa';

  @override
  String get prayerLanguageHint =>
      'Bahasa yang dipakai untuk menampilkan aplikasi dan doa-doanya. Kampanye yang Anda atur dengan bahasanya sendiri tetap memakai bahasa itu.';

  @override
  String get sameAsApp => 'Sama dengan aplikasi';

  @override
  String get sortBy => 'Urutkan';

  @override
  String get sortStartingSoonest => 'Paling segera dimulai';

  @override
  String get sortFurthestFromGoal => 'Paling jauh dari target';

  @override
  String get sortAlphabetical => 'A–Z';

  @override
  String startsOn(String date) {
    return 'Dimulai $date';
  }

  @override
  String endedOn(String date) {
    return 'Berakhir $date';
  }

  @override
  String liveUntil(String date) {
    return 'Sedang berlangsung · sampai $date';
  }

  @override
  String get liveNow => 'Sedang berlangsung';

  @override
  String get startAnyDay => 'Mulai kapan saja';

  @override
  String progressPeople(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n orang berkomitmen untuk berdoa',
      one: '$n orang berkomitmen untuk berdoa',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleUpcoming(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n orang telah mendaftar',
      one: '$n orang telah mendaftar',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleEnded(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n orang telah berdoa',
      one: '$n orang telah berdoa',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleTarget(String n, String target) {
    return '$n dari $target orang berkomitmen untuk berdoa';
  }

  @override
  String progressPeopleTargetUpcoming(String n, String target) {
    return '$n dari $target orang telah mendaftar';
  }

  @override
  String progressPeopleTargetEnded(String n, String target) {
    return '$n dari $target orang telah berdoa';
  }

  @override
  String progressPrayerTime(String minutes, String target) {
    return '$minutes dari $target waktu doa setiap hari';
  }

  @override
  String progressCoverage(String percent) {
    return '$percent% waktu telah tercakup dalam doa';
  }

  @override
  String weekNumber(String n) {
    return 'Minggu $n';
  }

  @override
  String weekOfTotal(String n, String total) {
    return 'Minggu $n dari $total';
  }

  @override
  String monthNumber(String n) {
    return 'Bulan $n';
  }

  @override
  String monthOfTotal(String n, String total) {
    return 'Bulan $n dari $total';
  }

  @override
  String daysLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n hari lagi',
      one: '$n hari lagi',
    );
    return '$_temp0';
  }

  @override
  String weeksLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n minggu lagi',
      one: '$n minggu lagi',
    );
    return '$_temp0';
  }

  @override
  String monthsLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n bulan lagi',
      one: '$n bulan lagi',
    );
    return '$_temp0';
  }

  @override
  String get lastDay => 'Hari terakhir';

  @override
  String get lastWeek => 'Minggu terakhir';

  @override
  String get lastMonth => 'Bulan terakhir';

  @override
  String sinceDate(String date) {
    return 'Sejak $date';
  }

  @override
  String peoplePrayingNow(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n orang sedang berdoa',
      one: '$n orang sedang berdoa',
    );
    return '$_temp0';
  }

  @override
  String get landingGoalTitle => 'Perkembangan kami';

  @override
  String get landingWhyTitle => 'Mengapa kita berdoa';

  @override
  String get landingAboutTitle => 'Tentang kampanye ini';

  @override
  String get landingAboutTitleRamadan => 'Tentang Ramadan';

  @override
  String get landingStoriesTitle => 'Cerita';

  @override
  String get landingHowTitle => 'Cara kerjanya';

  @override
  String get landingSignupTitle => 'Daftar untuk berdoa';

  @override
  String get landingSignupIntro =>
      'Pilih waktu untuk berdoa dan terima pengingat.';

  @override
  String get landingTodayTitle => 'Doa hari ini';

  @override
  String get continuePraying => 'Lanjutkan membaca dan berdoa';

  @override
  String get landingShareTitle => 'Ajak orang lain berdoa';

  @override
  String get landingShareBody =>
      'Doa bertumbuh ketika teman-teman berdoa bersama. Bagikan kampanye ini kepada seseorang yang mau bergabung dengan Anda.';

  @override
  String get landingContactTitle => 'Hubungi kami';

  @override
  String get landingContactBody =>
      'Ada pertanyaan tentang kampanye ini, atau menemukan salah ketik dalam panduan doa? Kirimkan pesan kepada kami.';

  @override
  String get landingSideNow => 'Juga sedang berlangsung';

  @override
  String get landingSideSoon => 'Segera hadir';

  @override
  String get storyAnonymous => 'Anonim';

  @override
  String signedUpSince(num count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orang telah mendaftar sejak $date',
      one: '1 orang telah mendaftar sejak $date',
    );
    return '$_temp0';
  }

  @override
  String get aboutTogetherTitle => 'Mengapa kita berdoa bersama';

  @override
  String get aboutPrayerToolsTitle => 'Mengapa Prayer.Tools';

  @override
  String get aboutPrayerToolsBody =>
      'Prayer.Tools ada untuk pemuridan melalui doa. Doa mengubah orang dan tempat yang kita doakan, dan doa juga mengubah kita saat kita berdoa. Kami membangun kampanye doa agar siapa pun yang memiliki beban di hatinya bagi suatu suku bangsa, tempat, atau peristiwa dapat mengajak orang lain berdoa, dan menolong mereka berdoa dengan cara yang alkitabiah sekaligus strategis.\n\nPrayer.Tools gratis untuk setiap kampanye. Semuanya berjalan dengan ekonomi surgawi: orang-orang memberikan waktu, keterampilan, dan uang mereka agar orang lain dapat memakai alat-alat ini dengan cuma-cuma, sama seperti kita telah menerimanya dengan cuma-cuma (Matius 10:8). Jika alat-alat ini menolong Anda berdoa, Anda dapat ikut ambil bagian dengan memberi.';

  @override
  String get betweenThanks => 'Terima kasih telah berdoa';

  @override
  String get betweenEnded => 'Kampanye ini telah berakhir.';

  @override
  String get betweenCtaDefault => 'Lanjutkan';

  @override
  String betweenKeepPraying(String campaign) {
    return 'Terus berdoa bersama $campaign';
  }

  @override
  String betweenStillPraying(String campaign) {
    return 'Anda masih berdoa bersama $campaign.';
  }

  @override
  String get betweenGuide => 'Baca panduan doa';

  @override
  String get betweenResults => 'Hasil akhir';

  @override
  String betweenAgainTitle(String campaign) {
    return '$campaign diadakan lagi';
  }

  @override
  String get betweenNotifyTitle =>
      'Beri tahu saya saat kampanye ini diadakan lagi';

  @override
  String get betweenNotifyButton => 'Beri tahu saya';

  @override
  String get notifyAsked =>
      'Kami akan mengirim notifikasi ke ponsel ini saat kampanye ini berjalan lagi.';

  @override
  String get notifyAskedEmail =>
      'Kami akan mengirimi Anda notifikasi dan email saat kampanye ini berjalan lagi.';

  @override
  String get notifyAddEmail => 'Kirimi saya email juga';

  @override
  String notifyEmailNote(String email, String site) {
    return 'Kami juga akan menulis ke $email, dan $site dapat mengirimkan kabarnya.';
  }

  @override
  String notifyEmailIntro(String site) {
    return 'Kami akan mengirim email saat kampanye ini berjalan lagi, dan $site dapat mengirimkan kabarnya. Email Anda juga membuat Anda masuk, sehingga kampanye dan doa Anda tersimpan.';
  }

  @override
  String get notifyOffline =>
      'Permintaan Anda tidak dapat dikirim. Periksa koneksi Anda lalu coba lagi.';

  @override
  String get notifyFailed =>
      'Permintaan Anda tidak dapat dikirim. Silakan coba lagi nanti.';

  @override
  String get openCampaign => 'Selengkapnya';

  @override
  String get feedback => 'Masukan';

  @override
  String get sendFeedback => 'Kirim masukan';

  @override
  String get feedbackIntro =>
      'Menemukan masalah atau punya ide? Beri tahu tim Prayer.Tools.';

  @override
  String get feedbackProblem => 'Masalah';

  @override
  String get feedbackIdea => 'Ide';

  @override
  String get feedbackProblemLabel => 'Apa yang salah?';

  @override
  String get feedbackIdeaLabel => 'Apa ide Anda?';

  @override
  String get feedbackYourName => 'Nama Anda';

  @override
  String get feedbackYourEmail => 'Email Anda (opsional)';

  @override
  String get feedbackEmailHint => 'Agar kami dapat membalas Anda';

  @override
  String get feedbackSend => 'Kirim';

  @override
  String get feedbackScreenshot => 'Tangkapan layar halaman ini';

  @override
  String get feedbackIncludeScreenshot => 'Sertakan tangkapan layar';

  @override
  String get feedbackScreenshotHint => 'Dari layar yang sedang Anda buka';

  @override
  String get feedbackDetailsIncluded =>
      'Versi aplikasi, model perangkat, dan layar yang sedang Anda buka ikut dikirim untuk membantu kami memeriksanya.';

  @override
  String get feedbackSent => 'Terima kasih! Masukan Anda telah terkirim.';

  @override
  String get feedbackOffline =>
      'Tidak dapat mengirim masukan Anda. Periksa koneksi Anda dan coba lagi.';

  @override
  String get feedbackTooMany =>
      'Anda telah mengirim beberapa kali dalam waktu singkat. Silakan coba lagi dalam satu menit.';

  @override
  String get feedbackInvalidEmail => 'Silakan periksa alamat email Anda.';

  @override
  String get feedbackFailed =>
      'Tidak dapat mengirim masukan Anda. Silakan coba lagi nanti.';

  @override
  String prayedMinutes(int minutes) {
    return '$minutes mnt';
  }

  @override
  String prayedHours(int hours) {
    return '$hours jam';
  }

  @override
  String prayedHoursMinutes(int hours, int minutes) {
    return '$hours jam $minutes mnt';
  }

  @override
  String get landingHowStep1 => 'Daftar untuk berdoa';

  @override
  String get landingHowStep2 => 'Terima pengingat';

  @override
  String get landingHowStep3 => 'Luangkan waktu untuk berdoa';

  @override
  String get landingHowStep4 => 'Berjumpa dengan Tuhan saat Anda berdoa';

  @override
  String get reportCampaign => 'Laporkan kampanye ini';

  @override
  String reportIntro(String name) {
    return 'Beri tahu tim Prayer.Tools apa yang salah dengan $name. Mereka akan memeriksanya.';
  }

  @override
  String get reportReason => 'Mengapa Anda melaporkannya?';

  @override
  String get reportNotPrayer => 'Bukan kampanye doa yang sebenarnya';

  @override
  String get reportHarmful => 'Konten yang menyinggung atau berbahaya';

  @override
  String get reportSpam => 'Spam atau penipuan';

  @override
  String get reportOther => 'Lainnya';

  @override
  String get reportNote => 'Ada hal lain yang perlu kami ketahui? (opsional)';

  @override
  String get reportNoteRequired => 'Apa masalahnya?';

  @override
  String get reportSend => 'Kirim laporan';

  @override
  String get reportSent => 'Terima kasih. Laporan Anda telah terkirim.';

  @override
  String get reportOffline =>
      'Tidak dapat mengirim laporan Anda. Periksa koneksi Anda dan coba lagi.';

  @override
  String get reportFailed =>
      'Tidak dapat mengirim laporan Anda. Silakan coba lagi nanti.';

  @override
  String get giveToPrayerTools => 'Berdonasi untuk Prayer.Tools';

  @override
  String get privacyPolicy => 'Kebijakan privasi';

  @override
  String get couldNotOpenLink =>
      'Tidak dapat membuka halaman. Periksa koneksi Anda dan coba lagi.';

  @override
  String get signOut => 'Keluar';

  @override
  String signOutConfirm(String email) {
    return 'Keluar dari $email?\n\nKampanye, waktu doa, dan doa Anda tetap tersimpan di akun Anda. Ponsel ini akan mulai lagi dari awal, dan pengingatnya berhenti sampai Anda masuk lagi.';
  }

  @override
  String get signOutOffline =>
      'Tidak dapat keluar. Periksa koneksi Anda dan coba lagi, agar tidak ada yang hilang dari apa yang masih menunggu untuk dikirim.';

  @override
  String get signOutFailed => 'Tidak dapat keluar. Silakan coba lagi nanti.';

  @override
  String get downloadMyData => 'Unduh data saya';

  @override
  String get downloadMyDataFailed =>
      'Datamu tidak dapat diunduh. Periksa koneksimu dan coba lagi.';

  @override
  String get deleteMyAccount => 'Hapus akun saya';

  @override
  String get deleteAccountConfirmTitle => 'Hapus akunmu?';

  @override
  String get deleteAccountConfirmBody =>
      'Ini menghapus nama, email, dan pengingatmu dari setiap kampanye. Doa yang sudah kamu panjatkan tetap dihitung dalam total setiap kampanye, tetapi tidak lagi terhubung denganmu. Tindakan ini tidak dapat dibatalkan.';

  @override
  String deleteAccountKeepsChampion(String sites) {
    return 'Akunmu tetap ada karena kamu adalah penggerak $sites.';
  }

  @override
  String get deleteAccountKeepsAdmin =>
      'Akunmu tetap ada karena kamu juga memakainya untuk masuk ke aplikasi admin Prayer.Tools.';

  @override
  String get deleteAccountFailed =>
      'Akunmu tidak dapat dihapus. Periksa koneksimu dan coba lagi.';

  @override
  String get accountDeleted => 'Data Anda telah dihapus.';

  @override
  String get accountDeletedKeptOperator =>
      'Data Anda telah dihapus. Akun Anda tetap ada karena Anda adalah operator Prayer.Tools.';

  @override
  String get accountDeletedKeptTeam =>
      'Data Anda telah dihapus. Akun Anda tetap ada karena Anda termasuk dalam tim sebuah kampanye. Anda dapat menghapusnya dari halaman akun Anda di aplikasi admin.';

  @override
  String get accountDeletedKeptAdminSignIn =>
      'Data Anda telah dihapus. Akun Anda tetap ada karena Anda menggunakannya untuk masuk ke aplikasi admin dengan kata sandi atau Apple. Anda dapat menghapusnya dari halaman akun Anda di aplikasi admin.';

  @override
  String get accountDeletedKeptRecords =>
      'Data Anda telah dihapus. Akun Anda tetap ada karena catatan yang Anda buat di tim sebuah kampanye masih merujuk ke akun tersebut.';

  @override
  String timeThereAndHere(String time, String place, String localTime) {
    return '$time di $place · $localTime di sini';
  }

  @override
  String get prayerTimesEnded => 'Waktu doa Anda telah berakhir';

  @override
  String get signUpForMore => 'Daftar untuk waktu doa lainnya';

  @override
  String get leaveThisCampaign => 'Tinggalkan kampanye ini';

  @override
  String renewTitle(String name) {
    return 'Terus berdoa untuk $name?';
  }

  @override
  String get renewBody =>
      'Waktu doa Anda telah berakhir. Daftar lagi untuk terus berdoa, atau tinggalkan kampanye ini. Doa-doa Anda tetap tersimpan di kampanye sebelumnya.';

  @override
  String get renewNotificationBody =>
      'Waktu doa Anda telah berakhir. Daftar lagi, atau tinggalkan kampanye ini.';

  @override
  String leftCampaign(String name) {
    return 'Anda telah meninggalkan $name.';
  }

  @override
  String get switchCampaign => 'Pilih kampanye untuk didoakan';

  @override
  String sharePromptBody(String name) {
    return 'Terima kasih telah berdoa untuk $name. Siapa lagi yang bisa berdoa bersama Anda? Ajak mereka bergabung.';
  }

  @override
  String get statsTitle => 'Doa sejauh ini';

  @override
  String get statsPeople => 'Orang yang berkomitmen berdoa';

  @override
  String get statsSignedUpTotal => 'Mendaftar sejak awal';

  @override
  String get statsCommitments => 'Waktu doa';

  @override
  String get statsPrayers => 'Doa';

  @override
  String get statsMinutes => 'Waktu berdoa';

  @override
  String get statsTimeCommitted => 'Waktu yang dikomitmenkan';

  @override
  String get statsGroupPrayers => 'Berdoa dalam kelompok';

  @override
  String get statsPrayingNow => 'Sedang berdoa';

  @override
  String get storyTitle => 'Bagikan cerita atau masukan';

  @override
  String storyIntro(String site) {
    return 'Apakah Tuhan telah menjawab doa, atau ada sesuatu yang sedang terjadi yang ingin Anda bagikan? Ceritakan kepada tim di balik $site.';
  }

  @override
  String get storyLabel => 'Cerita Anda';

  @override
  String get storyPermissions => 'Bagaimana cerita Anda boleh digunakan?';

  @override
  String get storyMayPublish =>
      'Cerita ini boleh diterbitkan oleh kampanye ini';

  @override
  String get storyMayPlatform =>
      'Prayer.Tools boleh menggunakan cerita ini dalam komunikasinya';

  @override
  String get storyNameChoice => 'Jika dibagikan';

  @override
  String get storyKeepAnonymous => 'Jangan cantumkan nama saya';

  @override
  String get storyUseName => 'Gunakan nama saya';

  @override
  String get storySend => 'Kirim cerita';

  @override
  String get storyDone => 'Terima kasih telah membagikan cerita Anda!';

  @override
  String contactIntro(String site) {
    return 'Tulis pesan kepada tim di balik $site. Mereka akan membalas lewat email.';
  }

  @override
  String get contactMessage => 'Pesan';

  @override
  String get contactSend => 'Kirim pesan';

  @override
  String get contactDone =>
      'Terima kasih! Pesan Anda telah terkirim. Tim akan membalas lewat email.';

  @override
  String get signupContactInfo => 'Info kontak';

  @override
  String get signupFirstName => 'Nama depan';

  @override
  String get signupWithApple => 'Daftar dengan Apple';

  @override
  String get signupWithGoogle => 'Daftar dengan Google';

  @override
  String get signupConsentTitle => 'Tetap terhubung (opsional)';

  @override
  String consentSiteUpdates(String site) {
    return 'Kirimi saya kabar terbaru dari $site';
  }

  @override
  String get consentPlatformNews =>
      'Terima berita dari Prayer.Tools dan komunikasi sesekali dari GospelAmbition.org';

  @override
  String get requiredQuestions => 'Silakan jawab pertanyaan yang wajib diisi.';

  @override
  String get questionRequired => 'Wajib diisi';

  @override
  String get chooseOption => 'Pilih…';

  @override
  String get optionalHint => 'Opsional';

  @override
  String get commitmentTitle => 'Komitmen doa';

  @override
  String get whenWillYouPray => 'Kapan Anda akan berdoa?';

  @override
  String get howLongWillYouPray => 'Berapa lama Anda akan berdoa?';

  @override
  String get howOften => 'Seberapa sering?';

  @override
  String get dailyOption => 'Setiap hari';

  @override
  String get datesOption => 'Pilih tanggal dan waktu';

  @override
  String stepOf(String step, String total) {
    return 'Langkah $step dari $total';
  }

  @override
  String get pickSlots => 'Pilih tanggal tertentu di kalender doa';

  @override
  String get pickTime => 'Jam';

  @override
  String get pickDate => 'Tanggal';

  @override
  String get timeOfDay => 'Waktu dalam sehari';

  @override
  String get overnight => 'Dini hari';

  @override
  String get morning => 'Pagi';

  @override
  String get afternoon => 'Siang';

  @override
  String get evening => 'Malam';

  @override
  String get slotOpen => 'Butuh pendoa';

  @override
  String get slotCovered => 'Terisi';

  @override
  String get slotSelected => 'Pilihan Anda';

  @override
  String get slotCountKey => 'Orang yang mendaftar';

  @override
  String get noUpcomingTimes => 'Tidak ada waktu doa mendatang yang tersedia.';

  @override
  String get pickedTimes => 'Waktu yang Anda pilih di kalender';

  @override
  String get prayerSchedule => 'Jadwal doa Anda';

  @override
  String timesShownIn(String tz) {
    return 'Waktu ditampilkan dalam $tz';
  }

  @override
  String peopleInSlot(String n) {
    return '$n orang berdoa';
  }

  @override
  String get todayLabel => 'hari ini';

  @override
  String get statsTab => 'Statistik';

  @override
  String get seeTheStats => 'Lihat statistik';

  @override
  String get shareYourStory => 'Bagikan kisah Anda';

  @override
  String reportSignedInEmail(String email) {
    return 'Jika kami perlu membalas, kami akan menulis ke $email.';
  }

  @override
  String get reportConfidential =>
      'Hanya tim Prayer.Tools yang melihat laporan dan alamat email Anda. Penyelenggara kampanye tidak melihatnya. Jika kami memakai laporan untuk hal lain, data Anda kami hapus terlebih dahulu.';

  @override
  String get signUpWithEmail => 'Daftar dengan email';

  @override
  String get signupStepBody =>
      'Daftar untuk menyimpan kampanye Anda di setiap ponsel dan menerima kabar dari tim. Anda juga dapat melewati langkah ini.';

  @override
  String get campaignUnsubscribed => 'Berhenti berlangganan';

  @override
  String get rejoinCampaign => 'Mulai lagi';

  @override
  String get prayerTimePaused => 'Dijeda';

  @override
  String get pausePrayerTime => 'Jeda waktu doa ini';

  @override
  String get resumePrayerTime => 'Lanjutkan waktu doa ini';

  @override
  String get stopPrayerTime => 'Hentikan waktu doa ini';

  @override
  String get prayerTimePausedNote =>
      'Dijeda: tidak ada pengingat di ponsel ini atau lewat email sampai Anda melanjutkannya.';

  @override
  String get phoneRemindersOn => 'Pengingat di ponsel ini: aktif';

  @override
  String get phoneRemindersOff => 'Pengingat di ponsel ini: nonaktif';

  @override
  String get emailRemindersOn => 'Pengingat lewat email: aktif';

  @override
  String get emailRemindersOff => 'Pengingat lewat email: nonaktif';

  @override
  String get changeNotifications => 'Ubah notifikasi';

  @override
  String get appNotificationsOff =>
      'Notifikasi dimatikan di aplikasi ini, jadi pengingat doa Anda tidak akan muncul.';

  @override
  String get turnOn => 'Aktifkan';

  @override
  String get notificationsOnThisPhone => 'Notifikasi di ponsel ini';

  @override
  String get prayerRemindersOnThisPhone => 'Pengingat doa dan pesan';

  @override
  String get prayerRemindersOnThisPhoneHelp =>
      'Pengingat pada waktu doa Anda, dan pesan dari kampanye yang Anda ikuti. Untuk menghentikan pengingat satu waktu doa, jeda waktu itu.';

  @override
  String get campaignEmailsHeading => 'Kampanye yang mengirimi Anda email';

  @override
  String get campaignEmailsAll => 'Semua kampanye';

  @override
  String get campaignEmailsNone =>
      'Setelah Anda mengikuti kampanye, Anda bisa memilih di sini apakah kampanye itu mengirimi Anda email.';

  @override
  String get campaignEmailsAddEmail =>
      'Masuk dengan alamat email Anda untuk juga menerima pengingat doa lewat email.';

  @override
  String get addToCalendar => 'Tambahkan ke kalender';

  @override
  String get calendarUnavailable => 'Kalender Anda tidak dapat dibuka.';

  @override
  String get nameSaved => 'Nama Anda telah disimpan.';

  @override
  String get changeEmail => 'Ubah email';

  @override
  String get newEmailAddress => 'Alamat email baru';

  @override
  String changeEmailConfirmFirst(String email) {
    return 'Pertama, pastikan ini Anda: masukkan kode 6 digit yang kami kirim ke $email.';
  }

  @override
  String emailChanged(String email) {
    return 'Email Anda sekarang $email.';
  }

  @override
  String get accountEmailInAdmin => 'Email akun ini diubah di aplikasi admin.';

  @override
  String get openMyPrayerOnWeb => 'Buka “Doa Saya” di web';

  @override
  String get couldNotSend => 'Tidak dapat dikirim. Silakan coba lagi nanti.';

  @override
  String get couldNotSendOffline =>
      'Tidak dapat dikirim. Periksa koneksi Anda dan coba lagi.';

  @override
  String get couldNotLoadTimes =>
      'Waktu doa tidak dapat dimuat. Periksa koneksi Anda dan coba lagi.';

  @override
  String get signedUpTitle => 'Anda sudah terdaftar';

  @override
  String get signedUpThanks =>
      'Terima kasih telah bergabung bersama kami dalam doa!';

  @override
  String calendarFromPrayerTimes(String screen) {
    return 'Untuk menambahkan tanggal ke kalender Anda, buka di “$screen”.';
  }
}
