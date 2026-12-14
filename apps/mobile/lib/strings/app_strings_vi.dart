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
  String nPeopleCommitted(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count người đang cầu nguyện',
      one: '1 người đang cầu nguyện',
    );
    return '$_temp0';
  }

  @override
  String get amen => 'A-men';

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
  String get remindMeOnThisPhone => 'Nhắc tôi trên điện thoại này';

  @override
  String get notificationsAreOff =>
      'Thông báo đang tắt nên sẽ không có lời nhắc nào hiện ra.';

  @override
  String get save => 'Lưu';

  @override
  String get delete => 'Xóa';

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
  String get notificationsEnabledStatus =>
      'Thông báo đang bật. Lời nhắc cầu nguyện của bạn sẽ được gửi đến.';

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
  String get notificationsEnabled => 'Đã bật thông báo';

  @override
  String get notificationsDisabled => 'Đã tắt thông báo';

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
  String goalPercent(num percent) {
    return '$percent% mục tiêu';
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
  String nCommitments(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count người đã cầu nguyện',
      one: '1 người đã cầu nguyện',
    );
    return '$_temp0';
  }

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
