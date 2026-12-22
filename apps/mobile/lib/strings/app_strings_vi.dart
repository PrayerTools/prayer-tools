// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_strings.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppStringsVi extends AppStrings {
  AppStringsVi([String locale = 'vi']) : super(locale);

  @override
  String get appName => 'Prayer.Tools';

  @override
  String get home => 'Trang chủ';

  @override
  String get pray => 'Cầu nguyện';

  @override
  String get campaigns => 'Chiến dịch';

  @override
  String nCampaigns(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chiến dịch',
      one: '1 chiến dịch',
      zero: 'Không có chiến dịch',
    );
    return '$_temp0';
  }

  @override
  String get searchCampaigns => 'Tìm chiến dịch';

  @override
  String get prayerTimes => 'Thời gian cầu nguyện';

  @override
  String get yourPrayerTimes => 'Thời gian cầu nguyện của bạn';

  @override
  String get settings => 'Cài đặt';

  @override
  String get accountSection => 'Tài khoản';

  @override
  String get signInIntro =>
      'Đăng nhập để giữ các chiến dịch và lời cầu nguyện của bạn trên mọi điện thoại và trên prayer.tools.';

  @override
  String get signInWithGoogle => 'Đăng nhập bằng Google';

  @override
  String get signInWithApple => 'Đăng nhập bằng Apple';

  @override
  String get signInWithEmail => 'Đăng nhập bằng email';

  @override
  String get signIn => 'Đăng nhập';

  @override
  String get emailAddress => 'Địa chỉ email';

  @override
  String get emailSendCode => 'Gửi mã cho tôi';

  @override
  String emailCodeSent(String email) {
    return 'Chúng tôi đã gửi mã 6 chữ số đến $email. Hãy nhập mã tại đây.';
  }

  @override
  String get emailCodeLabel => 'Mã 6 chữ số';

  @override
  String get emailCodeWrong =>
      'Mã này sai hoặc đã hết hạn. Hãy kiểm tra lại hoặc yêu cầu mã mới.';

  @override
  String get emailCodeTooMany =>
      'Quá nhiều lần thử. Hãy đợi một lát rồi thử lại.';

  @override
  String emailCodeTooManyWait(String wait) {
    return 'Quá nhiều lần thử. Hãy thử lại sau $wait.';
  }

  @override
  String get emailResendCode => 'Gửi mã mới';

  @override
  String emailResendCodeIn(String time) {
    return 'Gửi mã mới ($time)';
  }

  @override
  String get emailUseAnother => 'Dùng email khác';

  @override
  String get signInNamedNote =>
      'Các chiến dịch bạn theo dõi sẽ thấy tên và email của bạn.';

  @override
  String signedInAs(String email) {
    return 'Đã đăng nhập với $email';
  }

  @override
  String get signInFailed => 'Đăng nhập không thành công. Vui lòng thử lại.';

  @override
  String get signInOffline =>
      'Không thể đăng nhập. Hãy kiểm tra kết nối mạng rồi thử lại.';

  @override
  String get signInConfirmOnWeb =>
      'Tài khoản này cần được xác nhận trên trang web trước. Hãy đăng nhập ở đó bằng cùng tài khoản Google hoặc Apple, rồi thử lại tại đây.';

  @override
  String get combinedTimesIntro =>
      'Trên trang web, bạn có một giờ cầu nguyện khác cho một chiến dịch bạn cầu nguyện từng ngày. Ở đó mỗi người chỉ có một giờ, nên chúng tôi giữ giờ mà bạn đã đi xa hơn.';

  @override
  String combinedTimeLine(String campaign, String time) {
    return '$campaign: giờ đây bạn cầu nguyện lúc $time';
  }

  @override
  String get combinedTimesChange => 'Đổi giờ';

  @override
  String get openWebsite => 'Mở trang web';

  @override
  String get language => 'Ngôn ngữ';

  @override
  String get retry => 'Thử lại';

  @override
  String get couldNotLoadCampaignsMessage => 'Không thể tải các chiến dịch.';

  @override
  String get selectCampaign => 'Chọn một chiến dịch';

  @override
  String get deselect => 'Bỏ chọn';

  @override
  String get campaign => 'Chiến dịch';

  @override
  String get couldNotLoadCampaignDetailsMessage =>
      'Không thể tải thông tin chiến dịch.';

  @override
  String get share => 'Chia sẻ';

  @override
  String get search => 'Tìm kiếm';

  @override
  String get appearance => 'Giao diện';

  @override
  String get themeSystem => 'Theo hệ thống';

  @override
  String get themeLight => 'Sáng';

  @override
  String get themeDark => 'Tối';

  @override
  String get campaignsTab => 'Chiến dịch';

  @override
  String get pauseAndPray => 'Dừng lại và cầu nguyện';

  @override
  String get select => 'Chọn';

  @override
  String get selected => 'Đã chọn';

  @override
  String get yes => 'Có';

  @override
  String get no => 'Không';

  @override
  String get partial => 'Một phần';

  @override
  String get status => 'Trạng thái';

  @override
  String get amen => 'A-men';

  @override
  String get timerStart => 'Bắt đầu đồng hồ cầu nguyện';

  @override
  String get timerPause => 'Tạm dừng đồng hồ cầu nguyện';

  @override
  String get timerRestart => 'Bắt đầu lại đồng hồ cầu nguyện';

  @override
  String get timerLength => 'Chọn thời lượng cầu nguyện';

  @override
  String get timerDone => 'Xong';

  @override
  String timerMin(int n) {
    return '$n phút';
  }

  @override
  String get timerSound => 'Phát âm thanh khi hết giờ';

  @override
  String get timerNotificationBody => 'Thời gian cầu nguyện của bạn đã hết.';

  @override
  String get groupQuestion => 'Cầu nguyện theo nhóm?';

  @override
  String get groupTellUs => 'Hãy cho chúng tôi biết số người';

  @override
  String get groupCount =>
      'Có bao nhiêu người đã cùng nhau cầu nguyện (bao gồm cả bạn)?';

  @override
  String get groupSubmit => 'Gửi';

  @override
  String get groupThanks =>
      'Cảm ơn bạn! Sự cầu nguyện của nhóm bạn đã được ghi nhận.';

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

    return 'Nhập một số từ $minString đến $maxString.';
  }

  @override
  String get noCampaignSelected =>
      'Hãy chọn một chiến dịch để bắt đầu cầu nguyện.';

  @override
  String get couldNotLoadPrayerContent => 'Không thể tải nội dung cầu nguyện.';

  @override
  String get noPrayerContentAvailable =>
      'Không có lời cầu nguyện cho ngày này.';

  @override
  String get prayerThankYouTitle => 'Cảm ơn bạn đã cầu nguyện';

  @override
  String get prayedToday => 'Đã cầu nguyện hôm nay';

  @override
  String get pictureCreditLabel => 'Nguồn ảnh';

  @override
  String get clearSearchLabel => 'Xóa tìm kiếm';

  @override
  String get forwardLabel => 'Tiếp';

  @override
  String get prayerRecordedAnnouncement => 'Đã ghi nhận lời cầu nguyện';

  @override
  String prayingWithYou(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count người đang cầu nguyện',
    );
    return '$_temp0';
  }

  @override
  String get newPrayerTime => 'Thời gian cầu nguyện mới';

  @override
  String get editPrayerTime => 'Sửa thời gian cầu nguyện';

  @override
  String signUpToPray(String name) {
    return 'Bạn sẽ cầu nguyện cho $name khi nào?';
  }

  @override
  String prayerTimeNumber(int n) {
    return 'Thời gian cầu nguyện $n';
  }

  @override
  String get addAnotherTime => 'Thêm thời gian khác';

  @override
  String get removeThisTime => 'Xóa thời gian này';

  @override
  String get timezone => 'Múi giờ';

  @override
  String get save => 'Lưu';

  @override
  String get time => 'Giờ';

  @override
  String get daysOfWeek => 'Các ngày trong tuần';

  @override
  String get everyDay => 'Mỗi ngày';

  @override
  String get noDaysSelected => 'Chưa chọn ngày nào';

  @override
  String get changeNotSaved =>
      'Không thể lưu một thay đổi trên Prayer.Tools nên thay đổi đó đã được hoàn tác.';

  @override
  String get prayerTimeNotSavedEnded =>
      'Chiến dịch này đã kết thúc nên thời gian cầu nguyện chưa được lưu.';

  @override
  String get prayerTimeNotSavedLimit =>
      'Mỗi chiến dịch có tối đa 24 thời gian cầu nguyện, nên thời gian này chưa được lưu.';

  @override
  String get prayerTimeLimitReached =>
      'Chiến dịch này đã có 24 thời gian cầu nguyện, mức tối đa.';

  @override
  String get prayerTimeSaved => 'Đã lưu thời gian cầu nguyện.';

  @override
  String monthlyOnDay(int day) {
    String _temp0 = intl.Intl.pluralLogic(
      day,
      locale: localeName,
      other: 'Ngày $day hằng tháng',
      one: 'Ngày 1 hằng tháng',
    );
    return '$_temp0';
  }

  @override
  String monthlyOnWeekday(String weekday) {
    return '$weekday đầu tiên của tháng';
  }

  @override
  String get onChosenDates => 'Vào những ngày đã chọn';

  @override
  String get dayOfMonth => 'Ngày trong tháng';

  @override
  String get prayerLength => 'Bao lâu';

  @override
  String minutesLabel(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes phút',
      one: '1 phút',
    );
    return '$_temp0';
  }

  @override
  String get reminderNotificationTitle => 'Đến giờ cầu nguyện';

  @override
  String get reminderNotificationBody =>
      'Mở Prayer.Tools để bắt đầu lời cầu nguyện hôm nay.';

  @override
  String get notifications => 'Thông báo';

  @override
  String get notificationsDisabledStatus =>
      'Thông báo đang tắt nên lời nhắc cầu nguyện của bạn sẽ không hiện ra.';

  @override
  String get notificationsHowToEnable =>
      'Nhấn bên dưới để mở cài đặt, rồi cho phép Prayer.Tools gửi thông báo.';

  @override
  String get exactAlarmsDisabledStatus =>
      'Prayer.Tools chưa được phép dùng báo thức chính xác nên lời nhắc cầu nguyện có thể đến trễ vài phút.';

  @override
  String get allowExactAlarms => 'Cho phép báo thức chính xác';

  @override
  String get exactAlarmsPromptBody =>
      'Để lời nhắc cầu nguyện đến đúng giờ, hãy cho phép Prayer.Tools dùng báo thức chính xác.';

  @override
  String get allow => 'Cho phép';

  @override
  String get notNow => 'Để sau';

  @override
  String get enableNotifications => 'Bật thông báo';

  @override
  String get openSettings => 'Mở cài đặt';

  @override
  String get wizardWelcomeTitle => 'Chào mừng bạn đến với Prayer.Tools';

  @override
  String get wizardWelcomeBody =>
      'Prayer.Tools giúp bạn tham gia các chiến dịch cầu nguyện cho các nơi chốn và các dân tộc. Chúng tôi sẽ giúp bạn chọn một chiến dịch và thời gian cầu nguyện.';

  @override
  String get wizardGetStarted => 'Bắt đầu';

  @override
  String get wizardChooseCampaignTitle => 'Chọn một chiến dịch';

  @override
  String wizardConfirmCampaignTitle(String name) {
    return 'Cầu nguyện cho $name?';
  }

  @override
  String get wizardConfirmCampaignBody =>
      'Chúng tôi sẽ cho bạn xem các lời cầu nguyện của chiến dịch này. Tiếp theo, hãy chọn khi nào bạn sẽ cầu nguyện. Bạn có thể thay đổi sau.';

  @override
  String get wizardPrayerTimeTitle => 'Chọn thời gian cầu nguyện';

  @override
  String wizardPrayerTimeBody(String name) {
    return 'Bạn sẽ cầu nguyện cho $name khi nào? Chúng tôi có thể nhắc bạn trên điện thoại này.';
  }

  @override
  String get back => 'Quay lại';

  @override
  String get continueLabel => 'Tiếp tục';

  @override
  String get skip => 'Bỏ qua';

  @override
  String get enableNotificationsPromptBody =>
      'Bật thông báo để nhận cả những cập nhật này trên điện thoại.';

  @override
  String get enableNotificationsButton => 'Bật thông báo';

  @override
  String get signUp => 'Đăng ký';

  @override
  String shareMessage(String name) {
    return 'Hãy cùng tôi cầu nguyện cho $name. Tải ứng dụng Prayer.Tools:';
  }

  @override
  String get shareLink => 'Chia sẻ liên kết';

  @override
  String scanToPray(String name) {
    return 'Quét mã để tải ứng dụng và cầu nguyện cho $name';
  }

  @override
  String appVersion(String version) {
    return 'Phiên bản $version';
  }

  @override
  String get previousDay => 'Ngày trước';

  @override
  String get nextDay => 'Ngày tiếp theo';

  @override
  String get pressBackAgainToExit => 'Nhấn quay lại lần nữa để thoát';

  @override
  String get cancel => 'Hủy';

  @override
  String get chooseCampaign => 'Chọn một chiến dịch';

  @override
  String get addAnotherCampaign => 'Thêm chiến dịch khác';

  @override
  String get moreActions => 'Tùy chọn khác';

  @override
  String campaignEndedTitle(String name) {
    return '$name đã kết thúc';
  }

  @override
  String get campaignEndedThanks =>
      'Cảm ơn bạn đã cầu nguyện. Chúa đã nghe mọi lời cầu nguyện bạn dâng lên cho chiến dịch này.';

  @override
  String prayersCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lượt cầu nguyện',
      one: '1 lượt cầu nguyện',
    );
    return '$_temp0';
  }

  @override
  String get seeHowItWent => 'Xem kết quả';

  @override
  String get clearFromHome => 'Gỡ khỏi Trang chủ';

  @override
  String get pastCampaigns => 'Các chiến dịch đã qua';

  @override
  String get noPastCampaigns =>
      'Các chiến dịch bạn đã cầu nguyện sẽ hiện ở đây khi kết thúc hoặc khi bạn rời khỏi.';

  @override
  String get showAsGrid => 'Xem dạng lưới';

  @override
  String get showAsCarousel => 'Xem dạng trượt';

  @override
  String removeCampaignTitle(String name) {
    return 'Ngừng cầu nguyện cho $name?';
  }

  @override
  String get removeCampaignBody =>
      'Chiến dịch sẽ được gỡ khỏi màn hình chính. Bạn có thể thêm lại bất cứ lúc nào.';

  @override
  String lastPrayerTimeIntro(String name) {
    return 'Đây là thời gian cầu nguyện cuối cùng của bạn cho $name.';
  }

  @override
  String removeCampaignPrayerTimes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count thời gian cầu nguyện của chiến dịch sẽ bị xóa.',
      one: 'Thời gian cầu nguyện của chiến dịch sẽ bị xóa.',
    );
    return '$_temp0';
  }

  @override
  String get stopPraying => 'Ngừng cầu nguyện';

  @override
  String get noPrayerTimesYet => 'Chưa có thời gian cầu nguyện';

  @override
  String get reminderCampaign => 'Chiến dịch';

  @override
  String get sortEarliestFirst => 'Sớm nhất trước';

  @override
  String get sortByCampaign => 'Theo chiến dịch';

  @override
  String get noCampaignsForPrayerTime =>
      'Hãy chọn một chiến dịch để đăng ký thời gian cầu nguyện.';

  @override
  String reminderNotificationBodyForGroup(String name) {
    return 'Mở Prayer.Tools để cầu nguyện cho $name.';
  }

  @override
  String prayForNextGroup(String name) {
    return 'Cầu nguyện cho $name';
  }

  @override
  String get map => 'Bản đồ';

  @override
  String get filters => 'Bộ lọc';

  @override
  String get allLanguages => 'Tất cả ngôn ngữ';

  @override
  String get allStatuses => 'Tất cả trạng thái';

  @override
  String nSelected(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đã chọn $count',
      one: 'Đã chọn 1',
      zero: 'Chưa chọn',
    );
    return '$_temp0';
  }

  @override
  String get clear => 'Xóa';

  @override
  String get done => 'Xong';

  @override
  String get clearFilters => 'Xóa bộ lọc';

  @override
  String get chooseDay => 'Chọn ngày';

  @override
  String dayNumber(int day) {
    return 'Ngày $day';
  }

  @override
  String dayOfTotal(int day, int total) {
    return 'Ngày $day/$total';
  }

  @override
  String dayLocked(int day) {
    return 'Ngày $day, chưa mở';
  }

  @override
  String dayPrayed(int day) {
    return 'Ngày $day, đã cầu nguyện';
  }

  @override
  String get startsTomorrow => 'Bắt đầu ngày mai';

  @override
  String startsInDays(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Bắt đầu sau $days ngày',
    );
    return '$_temp0';
  }

  @override
  String get campaignNotStartedTitle => 'Chiến dịch này chưa bắt đầu';

  @override
  String campaignNotStartedTomorrow(String date) {
    return 'Chiến dịch bắt đầu vào $date, tức là ngày mai. Lời cầu nguyện đầu tiên sẽ có ở đây vào ngày đó.';
  }

  @override
  String campaignNotStartedBody(String date, num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'sau $days ngày nữa',
    );
    return 'Chiến dịch bắt đầu vào $date, $_temp0. Lời cầu nguyện đầu tiên sẽ có ở đây vào ngày đó.';
  }

  @override
  String get campaignNotStartedBodyUndated =>
      'Lời cầu nguyện đầu tiên sẽ có ở đây vào ngày chiến dịch bắt đầu.';

  @override
  String get seeCampaignDetails => 'Xem chiến dịch';

  @override
  String campaignEndedNote(String date) {
    return 'Chiến dịch này đã kết thúc vào $date. Bạn vẫn có thể đọc các lời cầu nguyện.';
  }

  @override
  String get campaignEndedNoteUndated =>
      'Chiến dịch này đã kết thúc. Bạn vẫn có thể đọc các lời cầu nguyện.';

  @override
  String get campaignFinishedNote =>
      'Bạn đã cầu nguyện trọn mọi ngày của chiến dịch này. Bạn có thể đọc lại tại đây.';

  @override
  String get details => 'Chi tiết';

  @override
  String get landingTab => 'Chiến dịch';

  @override
  String get aboutTab => 'Giới thiệu';

  @override
  String get campaignType => 'Loại';

  @override
  String get allTypes => 'Tất cả các loại';

  @override
  String get templateRamadan => 'Ramadan';

  @override
  String get templateCrisis => 'Khủng hoảng';

  @override
  String get templateOngoing => 'Thường xuyên';

  @override
  String get templateOther => 'Khác';

  @override
  String get stateUpcoming => 'Sắp diễn ra';

  @override
  String get stateActive => 'Đang diễn ra';

  @override
  String get stateEnded => 'Đã kết thúc';

  @override
  String get campaignFinished => 'Đã hoàn thành';

  @override
  String get campaignUnavailable => 'Không còn khả dụng';

  @override
  String get removeCampaign => 'Gỡ bỏ';

  @override
  String get prayerLanguage => 'Ngôn ngữ';

  @override
  String get prayerLanguageHint =>
      'Ngôn ngữ hiển thị của ứng dụng và các lời cầu nguyện. Chiến dịch nào bạn đã đặt ngôn ngữ riêng sẽ giữ nguyên ngôn ngữ đó.';

  @override
  String get sameAsApp => 'Giống ứng dụng';

  @override
  String get sortBy => 'Sắp xếp theo';

  @override
  String get sortStartingSoonest => 'Sắp bắt đầu nhất';

  @override
  String get sortFurthestFromGoal => 'Xa mục tiêu nhất';

  @override
  String get sortAlphabetical => 'A–Z';

  @override
  String startsOn(String date) {
    return 'Bắt đầu $date';
  }

  @override
  String endedOn(String date) {
    return 'Đã kết thúc $date';
  }

  @override
  String liveUntil(String date) {
    return 'Đang diễn ra · đến $date';
  }

  @override
  String get liveNow => 'Đang diễn ra';

  @override
  String get startAnyDay => 'Bắt đầu bất cứ ngày nào';

  @override
  String progressPeople(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n người đã cam kết cầu nguyện',
      one: '$n người đã cam kết cầu nguyện',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleUpcoming(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n người đã đăng ký',
      one: '$n người đã đăng ký',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleEnded(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n người đã cầu nguyện',
      one: '$n người đã cầu nguyện',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleTarget(String n, String target) {
    return '$n trên $target người đã cam kết cầu nguyện';
  }

  @override
  String progressPeopleTargetUpcoming(String n, String target) {
    return '$n trên $target người đã đăng ký';
  }

  @override
  String progressPeopleTargetEnded(String n, String target) {
    return '$n trên $target người đã cầu nguyện';
  }

  @override
  String progressPrayerTime(String minutes, String target) {
    return '$minutes trên $target cầu nguyện mỗi ngày';
  }

  @override
  String progressCoverage(String percent) {
    return '$percent% thời gian đã được bao phủ bằng sự cầu nguyện';
  }

  @override
  String weekNumber(String n) {
    return 'Tuần $n';
  }

  @override
  String weekOfTotal(String n, String total) {
    return 'Tuần $n/$total';
  }

  @override
  String monthNumber(String n) {
    return 'Tháng $n';
  }

  @override
  String monthOfTotal(String n, String total) {
    return 'Tháng $n/$total';
  }

  @override
  String daysLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Còn $n ngày',
      one: 'Còn $n ngày',
    );
    return '$_temp0';
  }

  @override
  String weeksLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Còn $n tuần',
      one: 'Còn $n tuần',
    );
    return '$_temp0';
  }

  @override
  String monthsLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Còn $n tháng',
      one: 'Còn $n tháng',
    );
    return '$_temp0';
  }

  @override
  String get lastDay => 'Ngày cuối cùng';

  @override
  String get lastWeek => 'Tuần cuối cùng';

  @override
  String get lastMonth => 'Tháng cuối cùng';

  @override
  String sinceDate(String date) {
    return 'Từ $date';
  }

  @override
  String peoplePrayingNow(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n người đang cầu nguyện',
      one: '$n người đang cầu nguyện',
    );
    return '$_temp0';
  }

  @override
  String get landingGoalTitle => 'Tiến độ của chúng tôi';

  @override
  String get landingWhyTitle => 'Vì sao chúng ta cầu nguyện';

  @override
  String get landingAboutTitle => 'Về chiến dịch này';

  @override
  String get landingAboutTitleRamadan => 'Về Ramadan';

  @override
  String get landingStoriesTitle => 'Câu chuyện';

  @override
  String get landingHowTitle => 'Cách thức hoạt động';

  @override
  String get landingSignupTitle => 'Đăng ký cầu nguyện';

  @override
  String get landingSignupIntro =>
      'Chọn thời gian cầu nguyện và nhận lời nhắc.';

  @override
  String get landingTodayTitle => 'Lời cầu nguyện hôm nay';

  @override
  String get continuePraying => 'Tiếp tục đọc và cầu nguyện';

  @override
  String get landingShareTitle => 'Mời người khác cùng cầu nguyện';

  @override
  String get landingShareBody =>
      'Sự cầu nguyện lớn mạnh khi bạn bè cùng nhau cầu nguyện. Hãy chia sẻ chiến dịch này với người có thể tham gia cùng bạn.';

  @override
  String get landingContactTitle => 'Liên hệ với chúng tôi';

  @override
  String get landingContactBody =>
      'Bạn có câu hỏi về chiến dịch này, hoặc thấy lỗi chính tả trong hướng dẫn cầu nguyện? Hãy gửi tin nhắn cho chúng tôi.';

  @override
  String get landingSideNow => 'Cũng đang diễn ra';

  @override
  String get landingSideSoon => 'Sắp diễn ra';

  @override
  String get storyAnonymous => 'Ẩn danh';

  @override
  String signedUpSince(num count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count người đã đăng ký từ $date',
      one: '1 người đã đăng ký từ $date',
    );
    return '$_temp0';
  }

  @override
  String get aboutTogetherTitle => 'Vì sao chúng ta cùng nhau cầu nguyện';

  @override
  String get aboutPrayerToolsTitle => 'Vì sao có Prayer.Tools';

  @override
  String get aboutPrayerToolsBody =>
      'Prayer.Tools ra đời vì mục đích môn đồ hóa qua sự cầu nguyện. Sự cầu nguyện thay đổi những con người và nơi chốn mà chúng ta cầu thay, và cũng thay đổi chính chúng ta khi cầu nguyện. Chúng tôi xây dựng các chiến dịch cầu nguyện để bất kỳ ai mang gánh nặng cho một dân tộc, một nơi chốn hay một sự kiện đều có thể quy tụ người khác cùng cầu nguyện, và giúp họ cầu nguyện theo cách vừa đúng với Kinh Thánh vừa có chiến lược.\n\nPrayer.Tools miễn phí cho mọi chiến dịch. Prayer.Tools vận hành theo nền kinh tế của thiên đàng: nhiều người dâng thời gian, kỹ năng và tiền bạc để người khác được dùng các công cụ này cách nhưng không, cũng như chúng ta đã nhận lãnh cách nhưng không (Ma-thi-ơ 10:8). Nếu những công cụ này giúp bạn cầu nguyện, bạn có thể góp phần bằng cách dâng hiến.';

  @override
  String get betweenThanks => 'Cảm ơn bạn đã cầu nguyện';

  @override
  String get betweenEnded => 'Chiến dịch này đã kết thúc.';

  @override
  String get betweenCtaDefault => 'Tiếp tục';

  @override
  String betweenKeepPraying(String campaign) {
    return 'Tiếp tục cầu nguyện cùng $campaign';
  }

  @override
  String betweenStillPraying(String campaign) {
    return 'Bạn vẫn đang cầu nguyện cùng $campaign.';
  }

  @override
  String get betweenGuide => 'Đọc hướng dẫn cầu nguyện';

  @override
  String get betweenResults => 'Kết quả cuối cùng';

  @override
  String betweenAgainTitle(String campaign) {
    return '$campaign đang diễn ra lại';
  }

  @override
  String get betweenNotifyTitle => 'Báo cho tôi khi chiến dịch này diễn ra lại';

  @override
  String get betweenNotifyButton => 'Báo cho tôi';

  @override
  String get notifyAsked =>
      'Chúng tôi sẽ gửi thông báo đến điện thoại này khi chiến dịch diễn ra lần nữa.';

  @override
  String get notifyAskedEmail =>
      'Chúng tôi sẽ gửi cho bạn thông báo và email khi chiến dịch diễn ra lần nữa.';

  @override
  String get notifyAddEmail => 'Gửi cả email cho tôi';

  @override
  String notifyEmailNote(String email, String site) {
    return 'Chúng tôi cũng sẽ gửi email đến $email, và $site có thể gửi tin tức cho bạn.';
  }

  @override
  String notifyEmailIntro(String site) {
    return 'Chúng tôi sẽ gửi email khi chiến dịch này diễn ra lần nữa, và $site có thể gửi tin tức cho bạn. Email cũng giúp bạn đăng nhập để giữ lại các chiến dịch và lời cầu nguyện.';
  }

  @override
  String get notifyOffline =>
      'Không thể gửi yêu cầu của bạn. Hãy kiểm tra kết nối rồi thử lại.';

  @override
  String get notifyFailed =>
      'Không thể gửi yêu cầu của bạn. Vui lòng thử lại sau.';

  @override
  String get openCampaign => 'Tìm hiểu thêm';

  @override
  String get feedback => 'Góp ý';

  @override
  String get sendFeedback => 'Gửi góp ý';

  @override
  String get feedbackIntro =>
      'Bạn thấy có vấn đề hoặc có ý tưởng? Hãy cho đội ngũ Prayer.Tools biết.';

  @override
  String get feedbackProblem => 'Vấn đề';

  @override
  String get feedbackIdea => 'Ý tưởng';

  @override
  String get feedbackProblemLabel => 'Đã xảy ra vấn đề gì?';

  @override
  String get feedbackIdeaLabel => 'Ý tưởng của bạn là gì?';

  @override
  String get feedbackYourName => 'Tên của bạn';

  @override
  String get feedbackYourEmail => 'Email của bạn (không bắt buộc)';

  @override
  String get feedbackEmailHint => 'Để chúng tôi có thể trả lời bạn';

  @override
  String get feedbackSend => 'Gửi';

  @override
  String get feedbackScreenshot => 'Ảnh chụp màn hình này';

  @override
  String get feedbackIncludeScreenshot => 'Đính kèm ảnh chụp màn hình';

  @override
  String get feedbackScreenshotHint => 'Của màn hình bạn vừa xem';

  @override
  String get feedbackDetailsIncluded =>
      'Phiên bản ứng dụng, mẫu thiết bị và màn hình bạn vừa xem sẽ được gửi kèm để giúp chúng tôi kiểm tra.';

  @override
  String get feedbackSent => 'Cảm ơn bạn! Góp ý của bạn đã được gửi.';

  @override
  String get feedbackOffline =>
      'Không thể gửi góp ý. Hãy kiểm tra kết nối mạng rồi thử lại.';

  @override
  String get feedbackTooMany =>
      'Bạn đã gửi nhiều lần trong thời gian ngắn. Vui lòng thử lại sau một phút.';

  @override
  String get feedbackInvalidEmail => 'Vui lòng kiểm tra địa chỉ email của bạn.';

  @override
  String get feedbackFailed => 'Không thể gửi góp ý. Vui lòng thử lại sau.';

  @override
  String prayedMinutes(int minutes) {
    return '$minutes phút';
  }

  @override
  String prayedHours(int hours) {
    return '$hours giờ';
  }

  @override
  String prayedHoursMinutes(int hours, int minutes) {
    return '$hours giờ $minutes phút';
  }

  @override
  String get landingHowStep1 => 'Đăng ký cầu nguyện';

  @override
  String get landingHowStep2 => 'Nhận lời nhắc';

  @override
  String get landingHowStep3 => 'Dành thời gian cầu nguyện';

  @override
  String get landingHowStep4 => 'Gặp gỡ Chúa khi bạn cầu nguyện';

  @override
  String get reportCampaign => 'Báo cáo chiến dịch này';

  @override
  String reportIntro(String name) {
    return 'Hãy cho đội ngũ Prayer.Tools biết $name có vấn đề gì. Họ sẽ xem xét.';
  }

  @override
  String get reportReason => 'Vì sao bạn báo cáo?';

  @override
  String get reportNotPrayer => 'Không phải chiến dịch cầu nguyện thật';

  @override
  String get reportHarmful => 'Nội dung xúc phạm hoặc có hại';

  @override
  String get reportSpam => 'Thư rác hoặc lừa đảo';

  @override
  String get reportOther => 'Lý do khác';

  @override
  String get reportNote =>
      'Bạn còn muốn cho chúng tôi biết điều gì không? (không bắt buộc)';

  @override
  String get reportNoteRequired => 'Có vấn đề gì?';

  @override
  String get reportSend => 'Gửi báo cáo';

  @override
  String get reportSent => 'Cảm ơn bạn. Báo cáo của bạn đã được gửi.';

  @override
  String get reportOffline =>
      'Không thể gửi báo cáo. Hãy kiểm tra kết nối mạng rồi thử lại.';

  @override
  String get reportFailed => 'Không thể gửi báo cáo. Vui lòng thử lại sau.';

  @override
  String get giveToPrayerTools => 'Dâng hiến cho Prayer.Tools';

  @override
  String get privacyPolicy => 'Chính sách quyền riêng tư';

  @override
  String get couldNotOpenLink =>
      'Không thể mở trang. Hãy kiểm tra kết nối mạng rồi thử lại.';

  @override
  String get signOut => 'Đăng xuất';

  @override
  String signOutConfirm(String email) {
    return 'Đăng xuất khỏi $email?\n\nCác chiến dịch, thời gian cầu nguyện và lời cầu nguyện của bạn vẫn được giữ trong tài khoản. Điện thoại này sẽ bắt đầu lại từ đầu, và các lời nhắc sẽ dừng cho đến khi bạn đăng nhập lại.';
  }

  @override
  String get signOutOffline =>
      'Không thể đăng xuất. Hãy kiểm tra kết nối mạng rồi thử lại, để không mất những gì đang chờ gửi.';

  @override
  String get signOutFailed => 'Không thể đăng xuất. Vui lòng thử lại sau.';

  @override
  String get downloadMyData => 'Tải xuống dữ liệu của tôi';

  @override
  String get downloadMyDataFailed =>
      'Không thể tải dữ liệu của bạn. Hãy kiểm tra kết nối và thử lại.';

  @override
  String get deleteMyAccount => 'Xóa tài khoản của tôi';

  @override
  String get deleteAccountConfirmTitle => 'Xóa tài khoản của bạn?';

  @override
  String get deleteAccountConfirmBody =>
      'Thao tác này xóa tên, email và lời nhắc của bạn khỏi mọi chiến dịch. Những lần bạn đã cầu nguyện vẫn được tính trong tổng số của từng chiến dịch, nhưng không còn liên kết với bạn. Không thể hoàn tác.';

  @override
  String deleteAccountKeepsChampion(String sites) {
    return 'Tài khoản vẫn được giữ vì bạn là người phụ trách $sites.';
  }

  @override
  String get deleteAccountKeepsAdmin =>
      'Tài khoản vẫn được giữ vì bạn cũng dùng nó để đăng nhập ứng dụng quản trị Prayer.Tools.';

  @override
  String get deleteAccountFailed =>
      'Không thể xóa tài khoản của bạn. Hãy kiểm tra kết nối và thử lại.';

  @override
  String get accountDeleted => 'Dữ liệu của bạn đã được xóa.';

  @override
  String get accountDeletedKeptOperator =>
      'Dữ liệu của bạn đã được xóa. Tài khoản của bạn vẫn được giữ vì bạn là người điều hành Prayer.Tools.';

  @override
  String get accountDeletedKeptTeam =>
      'Dữ liệu của bạn đã được xóa. Tài khoản của bạn vẫn được giữ vì bạn thuộc đội ngũ của một chiến dịch. Bạn có thể xóa tài khoản từ trang tài khoản trong ứng dụng quản trị.';

  @override
  String get accountDeletedKeptAdminSignIn =>
      'Dữ liệu của bạn đã được xóa. Tài khoản của bạn vẫn được giữ vì bạn dùng tài khoản này để đăng nhập ứng dụng quản trị bằng mật khẩu hoặc Apple. Bạn có thể xóa tài khoản từ trang tài khoản trong ứng dụng quản trị.';

  @override
  String get accountDeletedKeptRecords =>
      'Dữ liệu của bạn đã được xóa. Tài khoản của bạn vẫn được giữ vì các hồ sơ bạn đã tạo trong đội ngũ của một chiến dịch vẫn liên kết đến tài khoản này.';

  @override
  String timeThereAndHere(String time, String place, String localTime) {
    return '$time tại $place · $localTime ở đây';
  }

  @override
  String get prayerTimesEnded => 'Thời gian cầu nguyện của bạn đã kết thúc';

  @override
  String get signUpForMore => 'Đăng ký thêm thời gian cầu nguyện';

  @override
  String get leaveThisCampaign => 'Rời khỏi chiến dịch này';

  @override
  String renewTitle(String name) {
    return 'Tiếp tục cầu nguyện cho $name?';
  }

  @override
  String get renewBody =>
      'Thời gian cầu nguyện của bạn đã kết thúc. Hãy đăng ký thêm để tiếp tục cầu nguyện, hoặc rời khỏi chiến dịch. Những gì bạn đã cầu nguyện vẫn còn trong các chiến dịch đã qua.';

  @override
  String get renewNotificationBody =>
      'Thời gian cầu nguyện của bạn đã kết thúc. Hãy đăng ký thêm, hoặc rời khỏi chiến dịch.';

  @override
  String leftCampaign(String name) {
    return 'Bạn đã rời khỏi $name.';
  }

  @override
  String get switchCampaign => 'Chọn một chiến dịch để cầu nguyện';

  @override
  String sharePromptBody(String name) {
    return 'Cảm ơn bạn đã cầu nguyện cho $name. Còn ai có thể cầu nguyện cùng bạn? Hãy mời họ tham gia.';
  }

  @override
  String get statsTitle => 'Sự cầu nguyện cho đến nay';

  @override
  String get statsPeople => 'Số người cam kết cầu nguyện';

  @override
  String get statsSignedUpTotal => 'Đã đăng ký từ đầu';

  @override
  String get statsCommitments => 'Cam kết cầu nguyện';

  @override
  String get statsPrayers => 'Lượt cầu nguyện';

  @override
  String get statsMinutes => 'Thời gian đã cầu nguyện';

  @override
  String get statsTimeCommitted => 'Thời gian cam kết';

  @override
  String get statsGroupPrayers => 'Đã cầu nguyện theo nhóm';

  @override
  String get statsPrayingNow => 'Đang cầu nguyện';

  @override
  String get storyTitle => 'Chia sẻ câu chuyện hoặc góp ý';

  @override
  String storyIntro(String site) {
    return 'Chúa đã nhậm lời cầu nguyện, hay có điều gì đang xảy ra mà bạn muốn chia sẻ? Hãy kể cho đội ngũ phụ trách $site.';
  }

  @override
  String get storyLabel => 'Câu chuyện của bạn';

  @override
  String get storyPermissions =>
      'Câu chuyện của bạn có thể được dùng như thế nào?';

  @override
  String get storyMayPublish => 'Chiến dịch này có thể đăng câu chuyện này';

  @override
  String get storyMayPlatform =>
      'Prayer.Tools có thể dùng câu chuyện này trong truyền thông của mình';

  @override
  String get storyNameChoice => 'Nếu được chia sẻ';

  @override
  String get storyKeepAnonymous => 'Giữ ẩn danh';

  @override
  String get storyUseName => 'Dùng tên của tôi';

  @override
  String get storySend => 'Gửi câu chuyện';

  @override
  String get storyDone => 'Cảm ơn bạn đã chia sẻ câu chuyện!';

  @override
  String contactIntro(String site) {
    return 'Viết cho đội ngũ phụ trách $site. Họ sẽ trả lời qua email.';
  }

  @override
  String get contactMessage => 'Tin nhắn';

  @override
  String get contactSend => 'Gửi tin nhắn';

  @override
  String get contactDone =>
      'Cảm ơn bạn! Tin nhắn của bạn đã được gửi. Đội ngũ sẽ trả lời qua email.';

  @override
  String get signupContactInfo => 'Thông tin liên hệ';

  @override
  String get signupFirstName => 'Tên';

  @override
  String get signupWithApple => 'Đăng ký bằng Apple';

  @override
  String get signupWithGoogle => 'Đăng ký bằng Google';

  @override
  String get signupConsentTitle => 'Giữ liên lạc (không bắt buộc)';

  @override
  String consentSiteUpdates(String site) {
    return 'Gửi cho tôi tin tức cập nhật từ $site';
  }

  @override
  String get consentPlatformNews =>
      'Nhận tin tức từ Prayer.Tools và thỉnh thoảng nhận thông tin từ GospelAmbition.org';

  @override
  String get requiredQuestions => 'Vui lòng trả lời các câu hỏi bắt buộc.';

  @override
  String get questionRequired => 'Bắt buộc';

  @override
  String get chooseOption => 'Chọn…';

  @override
  String get optionalHint => 'Không bắt buộc';

  @override
  String get commitmentTitle => 'Cam kết cầu nguyện';

  @override
  String get whenWillYouPray => 'Bạn sẽ cầu nguyện khi nào?';

  @override
  String get howLongWillYouPray => 'Bạn sẽ cầu nguyện bao lâu?';

  @override
  String get howOften => 'Bao lâu một lần?';

  @override
  String get dailyOption => 'Hằng ngày';

  @override
  String get datesOption => 'Chọn ngày và giờ';

  @override
  String stepOf(String step, String total) {
    return 'Bước $step/$total';
  }

  @override
  String get pickSlots => 'Chọn ngày cụ thể trên lịch cầu nguyện';

  @override
  String get pickTime => 'Giờ';

  @override
  String get pickDate => 'Ngày';

  @override
  String get timeOfDay => 'Thời điểm trong ngày';

  @override
  String get overnight => 'Ban đêm';

  @override
  String get morning => 'Buổi sáng';

  @override
  String get afternoon => 'Buổi chiều';

  @override
  String get evening => 'Buổi tối';

  @override
  String get slotOpen => 'Cần người';

  @override
  String get slotCovered => 'Đã bao phủ';

  @override
  String get slotSelected => 'Lựa chọn của bạn';

  @override
  String get slotCountKey => 'Số người đã đăng ký';

  @override
  String get noUpcomingTimes => 'Không có thời gian cầu nguyện sắp tới nào.';

  @override
  String get pickedTimes => 'Thời gian bạn đã chọn trên lịch';

  @override
  String get prayerSchedule => 'Lịch cầu nguyện của bạn';

  @override
  String timesShownIn(String tz) {
    return 'Giờ hiển thị theo $tz';
  }

  @override
  String peopleInSlot(String n) {
    return '$n người cầu nguyện';
  }

  @override
  String get todayLabel => 'hôm nay';

  @override
  String get statsTab => 'Thống kê';

  @override
  String get seeTheStats => 'Xem thống kê';

  @override
  String get shareYourStory => 'Chia sẻ câu chuyện của bạn';

  @override
  String reportSignedInEmail(String email) {
    return 'Nếu cần trả lời, chúng tôi sẽ viết tới $email.';
  }

  @override
  String get reportConfidential =>
      'Chỉ đội ngũ Prayer.Tools thấy báo cáo và địa chỉ email của bạn. Ban tổ chức chiến dịch không thấy. Nếu dùng báo cáo cho việc khác, chúng tôi sẽ xóa thông tin của bạn trước.';

  @override
  String get signUpWithEmail => 'Đăng ký bằng email';

  @override
  String get signupStepBody =>
      'Đăng ký để giữ các chiến dịch của bạn trên mọi điện thoại và nhận tin từ đội ngũ. Bạn cũng có thể bỏ qua bước này.';

  @override
  String get campaignUnsubscribed => 'Đã hủy đăng ký';

  @override
  String get rejoinCampaign => 'Bắt đầu lại';

  @override
  String get prayerTimePaused => 'Đã tạm dừng';

  @override
  String get pausePrayerTime => 'Tạm dừng thời gian cầu nguyện này';

  @override
  String get resumePrayerTime => 'Tiếp tục thời gian cầu nguyện này';

  @override
  String get stopPrayerTime => 'Kết thúc thời gian cầu nguyện này';

  @override
  String get prayerTimePausedNote =>
      'Đã tạm dừng: không có lời nhắc trên điện thoại này hay qua email cho đến khi bạn tiếp tục.';

  @override
  String get phoneRemindersOn => 'Lời nhắc trên điện thoại này: bật';

  @override
  String get phoneRemindersOff => 'Lời nhắc trên điện thoại này: tắt';

  @override
  String get emailRemindersOn => 'Lời nhắc qua email: bật';

  @override
  String get emailRemindersOff => 'Lời nhắc qua email: tắt';

  @override
  String get changeNotifications => 'Thay đổi thông báo';

  @override
  String get appNotificationsOff =>
      'Thông báo đang tắt trong ứng dụng này nên lời nhắc cầu nguyện của bạn sẽ không hiện ra.';

  @override
  String get turnOn => 'Bật';

  @override
  String get notificationsOnThisPhone => 'Thông báo trên điện thoại này';

  @override
  String get prayerRemindersOnThisPhone => 'Lời nhắc cầu nguyện và tin nhắn';

  @override
  String get prayerRemindersOnThisPhoneHelp =>
      'Lời nhắc vào giờ cầu nguyện của bạn và tin nhắn từ các chiến dịch bạn theo dõi. Để ngừng lời nhắc của một thời gian cầu nguyện, hãy tạm dừng nó.';

  @override
  String get campaignEmailsHeading => 'Chiến dịch nào gửi email cho bạn';

  @override
  String get campaignEmailsAll => 'Tất cả chiến dịch';

  @override
  String get campaignEmailsNone =>
      'Khi bạn theo dõi một chiến dịch, bạn có thể chọn ở đây việc chiến dịch đó có gửi email cho bạn hay không.';

  @override
  String get campaignEmailsAddEmail =>
      'Đăng nhập bằng địa chỉ email để nhận lời nhắc cầu nguyện qua email nữa.';

  @override
  String get addToCalendar => 'Thêm vào lịch';

  @override
  String get calendarUnavailable => 'Không thể mở lịch của bạn.';

  @override
  String get nameSaved => 'Đã lưu tên của bạn.';

  @override
  String get changeEmail => 'Đổi email';

  @override
  String get newEmailAddress => 'Địa chỉ email mới';

  @override
  String changeEmailConfirmFirst(String email) {
    return 'Trước tiên, hãy xác nhận đó là bạn: nhập mã 6 chữ số chúng tôi đã gửi tới $email.';
  }

  @override
  String emailChanged(String email) {
    return 'Email của bạn bây giờ là $email.';
  }

  @override
  String get accountEmailInAdmin =>
      'Email của tài khoản này được thay đổi trong ứng dụng quản trị.';

  @override
  String get openMyPrayerOnWeb => 'Mở “Cầu nguyện của tôi” trên web';

  @override
  String get couldNotSend => 'Không thể gửi. Vui lòng thử lại sau.';

  @override
  String get couldNotSendOffline =>
      'Không thể gửi. Hãy kiểm tra kết nối và thử lại.';

  @override
  String get couldNotLoadTimes =>
      'Không thể tải các giờ cầu nguyện. Hãy kiểm tra kết nối và thử lại.';

  @override
  String get signedUpTitle => 'Bạn đã đăng ký thành công';

  @override
  String get signedUpThanks => 'Cảm ơn bạn đã cùng chúng tôi cầu nguyện!';

  @override
  String calendarFromPrayerTimes(String screen) {
    return 'Để thêm một ngày vào lịch, hãy mở ngày đó trong “$screen”.';
  }
}
