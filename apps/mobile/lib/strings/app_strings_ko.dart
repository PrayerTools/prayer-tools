// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_strings.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppStringsKo extends AppStrings {
  AppStringsKo([String locale = 'ko']) : super(locale);

  @override
  String get appName => 'Prayer.Tools';

  @override
  String get home => '홈';

  @override
  String get pray => '기도하기';

  @override
  String get campaigns => '캠페인';

  @override
  String nCampaigns(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '캠페인 $count개',
      one: '캠페인 1개',
      zero: '캠페인 없음',
    );
    return '$_temp0';
  }

  @override
  String get searchCampaigns => '캠페인 검색';

  @override
  String get prayerTimes => '기도 시간';

  @override
  String get yourPrayerTimes => '나의 기도 시간';

  @override
  String get settings => '설정';

  @override
  String get accountSection => '계정';

  @override
  String get signInIntro =>
      '로그인하면 모든 휴대폰과 prayer.tools에서 캠페인과 기도를 그대로 볼 수 있습니다.';

  @override
  String get signInWithGoogle => 'Google로 로그인';

  @override
  String get signInWithApple => 'Apple로 로그인';

  @override
  String get signInWithEmail => '이메일로 로그인';

  @override
  String get signIn => '로그인';

  @override
  String get emailAddress => '이메일 주소';

  @override
  String get emailSendCode => '코드 보내기';

  @override
  String emailCodeSent(String email) {
    return '$email(으)로 6자리 코드를 보냈습니다. 여기에 입력하세요.';
  }

  @override
  String get emailCodeLabel => '6자리 코드';

  @override
  String get emailCodeWrong => '코드가 올바르지 않거나 만료되었습니다. 확인하거나 새 코드를 요청하세요.';

  @override
  String get emailCodeTooMany => '시도 횟수가 너무 많습니다. 잠시 후 다시 시도하세요.';

  @override
  String emailCodeTooManyWait(String wait) {
    return '시도 횟수가 너무 많습니다. $wait 후에 다시 시도하세요.';
  }

  @override
  String get emailResendCode => '새 코드 받기';

  @override
  String emailResendCodeIn(String time) {
    return '새 코드 받기 ($time)';
  }

  @override
  String get emailUseAnother => '다른 이메일 사용';

  @override
  String get signInNamedNote => '팔로우하는 캠페인에 이름과 이메일이 표시됩니다.';

  @override
  String signedInAs(String email) {
    return '$email(으)로 로그인됨';
  }

  @override
  String get signInFailed => '로그인하지 못했습니다. 다시 시도해 주세요.';

  @override
  String get signInOffline => '로그인할 수 없습니다. 인터넷 연결을 확인하고 다시 시도해 주세요.';

  @override
  String get signInConfirmOnWeb =>
      '이 계정은 먼저 웹사이트에서 확인해야 합니다. 웹사이트에서 같은 Google 또는 Apple 계정으로 로그인한 다음 여기에서 다시 시도해 주세요.';

  @override
  String get combinedTimesIntro =>
      '하루씩 기도하는 캠페인에 웹에서 다른 기도 시간을 정해 두셨습니다. 그 캠페인은 한 사람당 기도 시간이 하나라서, 더 많이 진행한 쪽을 남겼습니다.';

  @override
  String combinedTimeLine(String campaign, String time) {
    return '$campaign: 이제 $time에 기도합니다';
  }

  @override
  String get combinedTimesChange => '시간 변경';

  @override
  String get openWebsite => '웹사이트 열기';

  @override
  String get language => '언어';

  @override
  String get retry => '다시 시도';

  @override
  String get couldNotLoadCampaignsMessage => '캠페인을 불러오지 못했습니다.';

  @override
  String get selectCampaign => '캠페인 선택';

  @override
  String get deselect => '선택 해제';

  @override
  String get campaign => '캠페인';

  @override
  String get couldNotLoadCampaignDetailsMessage => '캠페인 정보를 불러오지 못했습니다.';

  @override
  String get share => '공유';

  @override
  String get search => '검색';

  @override
  String get appearance => '화면 모드';

  @override
  String get themeSystem => '시스템 설정';

  @override
  String get themeLight => '라이트';

  @override
  String get themeDark => '다크';

  @override
  String get campaignsTab => '캠페인';

  @override
  String get pauseAndPray => '잠시 멈춰 기도하기';

  @override
  String get select => '선택';

  @override
  String get selected => '선택됨';

  @override
  String get yes => '예';

  @override
  String get no => '아니요';

  @override
  String get partial => '일부';

  @override
  String get status => '상태';

  @override
  String get amen => '아멘';

  @override
  String get timerStart => '기도 타이머 시작';

  @override
  String get timerPause => '기도 타이머 일시정지';

  @override
  String get timerRestart => '기도 타이머 다시 시작';

  @override
  String get timerLength => '기도할 시간 선택';

  @override
  String get timerDone => '완료';

  @override
  String timerMin(int n) {
    return '$n분';
  }

  @override
  String get timerSound => '시간이 되면 소리 알림';

  @override
  String get timerNotificationBody => '기도 시간이 끝났습니다.';

  @override
  String get groupQuestion => '단체로 기도하시나요?';

  @override
  String get groupTellUs => '몇 명인지 알려 주세요';

  @override
  String get groupCount => '함께 기도한 사람은 몇 명인가요(본인 포함)?';

  @override
  String get groupSubmit => '보내기';

  @override
  String get groupThanks => '감사합니다! 여러분 모임의 기도가 집계되었습니다.';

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

    return '$minString에서 $maxString 사이의 숫자를 입력하세요.';
  }

  @override
  String get noCampaignSelected => '캠페인을 선택하고 기도를 시작하세요.';

  @override
  String get couldNotLoadPrayerContent => '기도 내용을 불러오지 못했습니다.';

  @override
  String get noPrayerContentAvailable => '이 날의 기도가 없습니다.';

  @override
  String get prayerThankYouTitle => '기도해 주셔서 감사합니다';

  @override
  String get prayedToday => '오늘 기도함';

  @override
  String get pictureCreditLabel => '사진 출처';

  @override
  String get clearSearchLabel => '검색어 지우기';

  @override
  String get forwardLabel => '앞으로';

  @override
  String get prayerRecordedAnnouncement => '기도가 기록되었습니다';

  @override
  String prayingWithYou(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '지금 $count명이 기도 중',
    );
    return '$_temp0';
  }

  @override
  String get newPrayerTime => '새 기도 시간';

  @override
  String get editPrayerTime => '기도 시간 수정';

  @override
  String signUpToPray(String name) {
    return '언제 $name을(를) 위해 기도하시겠어요?';
  }

  @override
  String prayerTimeNumber(int n) {
    return '기도 시간 $n';
  }

  @override
  String get addAnotherTime => '시간 추가';

  @override
  String get removeThisTime => '이 시간 삭제';

  @override
  String get timezone => '시간대';

  @override
  String get save => '저장';

  @override
  String get time => '시간';

  @override
  String get daysOfWeek => '요일';

  @override
  String get everyDay => '매일';

  @override
  String get noDaysSelected => '선택한 요일 없음';

  @override
  String get changeNotSaved => '변경 사항을 Prayer.Tools에 저장하지 못해 되돌렸습니다.';

  @override
  String get prayerTimeNotSavedEnded => '이 캠페인은 종료되어 기도 시간이 저장되지 않았습니다.';

  @override
  String get prayerTimeNotSavedLimit =>
      '캠페인에는 기도 시간을 최대 24개까지 둘 수 있어 이 시간은 저장되지 않았습니다.';

  @override
  String get prayerTimeLimitReached => '이 캠페인에는 기도 시간이 24개 있으며, 이는 최대 개수입니다.';

  @override
  String get prayerTimeSaved => '기도 시간이 저장되었습니다.';

  @override
  String monthlyOnDay(int day) {
    String _temp0 = intl.Intl.pluralLogic(
      day,
      locale: localeName,
      other: '매월 $day일',
      one: '매월 1일',
    );
    return '$_temp0';
  }

  @override
  String monthlyOnWeekday(String weekday) {
    return '매월 첫째 $weekday';
  }

  @override
  String get onChosenDates => '선택한 날짜에';

  @override
  String get dayOfMonth => '날짜';

  @override
  String get prayerLength => '기도 시간 길이';

  @override
  String minutesLabel(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes분',
      one: '1분',
    );
    return '$_temp0';
  }

  @override
  String get reminderNotificationTitle => '기도할 시간입니다';

  @override
  String get reminderNotificationBody => 'Prayer.Tools를 열고 오늘의 기도를 시작하세요.';

  @override
  String get notifications => '알림';

  @override
  String get notificationsDisabledStatus => '알림이 꺼져 있어 기도 알림이 표시되지 않습니다.';

  @override
  String get notificationsHowToEnable =>
      '아래를 눌러 설정을 열고 Prayer.Tools의 알림을 허용하세요.';

  @override
  String get exactAlarmsDisabledStatus =>
      'Prayer.Tools에 정확한 알람이 허용되지 않아 기도 알림이 몇 분 늦게 올 수 있습니다.';

  @override
  String get allowExactAlarms => '정확한 알람 허용';

  @override
  String get exactAlarmsPromptBody =>
      '기도 알림이 제시간에 오도록 Prayer.Tools에서 정확한 알람을 사용할 수 있게 허용해 주세요.';

  @override
  String get allow => '허용';

  @override
  String get notNow => '나중에';

  @override
  String get enableNotifications => '알림 켜기';

  @override
  String get openSettings => '설정 열기';

  @override
  String get wizardWelcomeTitle => 'Prayer.Tools에 오신 것을 환영합니다';

  @override
  String get wizardWelcomeBody =>
      'Prayer.Tools는 여러 지역과 민족을 위한 기도 캠페인에 함께하도록 돕습니다. 캠페인과 기도할 시간을 고르도록 도와 드릴게요.';

  @override
  String get wizardGetStarted => '시작하기';

  @override
  String get wizardChooseCampaignTitle => '캠페인 선택';

  @override
  String wizardConfirmCampaignTitle(String name) {
    return '$name을(를) 위해 기도하시겠어요?';
  }

  @override
  String get wizardConfirmCampaignBody =>
      '이 캠페인의 기도를 보여 드릴게요. 다음으로 언제 기도할지 선택하세요. 나중에 바꿀 수 있습니다.';

  @override
  String get wizardPrayerTimeTitle => '기도할 시간 선택';

  @override
  String wizardPrayerTimeBody(String name) {
    return '언제 $name을(를) 위해 기도하시겠어요? 이 휴대폰으로 알림을 보내 드릴 수 있습니다.';
  }

  @override
  String get back => '이전';

  @override
  String get continueLabel => '계속';

  @override
  String get skip => '건너뛰기';

  @override
  String get enableNotificationsPromptBody => '알림을 켜면 이 소식을 휴대폰으로도 받을 수 있습니다.';

  @override
  String get enableNotificationsButton => '알림 켜기';

  @override
  String get signUp => '신청하기';

  @override
  String shareMessage(String name) {
    return '$name을(를) 위해 함께 기도해요. Prayer.Tools 앱 받기:';
  }

  @override
  String get shareLink => '링크 공유';

  @override
  String scanToPray(String name) {
    return '스캔하여 앱을 받고 $name을(를) 위해 기도하세요';
  }

  @override
  String appVersion(String version) {
    return '버전 $version';
  }

  @override
  String get previousDay => '이전 날';

  @override
  String get nextDay => '다음 날';

  @override
  String get pressBackAgainToExit => '한 번 더 누르면 종료됩니다';

  @override
  String get cancel => '취소';

  @override
  String get chooseCampaign => '캠페인 선택';

  @override
  String get addAnotherCampaign => '캠페인 추가';

  @override
  String get moreActions => '더 보기';

  @override
  String campaignEndedTitle(String name) {
    return '$name이(가) 끝났습니다';
  }

  @override
  String get campaignEndedThanks =>
      '기도해 주셔서 감사합니다. 이 캠페인을 위해 드린 모든 기도를 하나님께서 들으셨습니다.';

  @override
  String prayersCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '기도 $count회',
      one: '기도 1회',
    );
    return '$_temp0';
  }

  @override
  String get seeHowItWent => '결과 보기';

  @override
  String get clearFromHome => '홈에서 지우기';

  @override
  String get pastCampaigns => '지난 캠페인';

  @override
  String get noPastCampaigns => '기도했던 캠페인이 끝나거나 그만두면 여기에 표시됩니다.';

  @override
  String get showAsGrid => '격자로 보기';

  @override
  String get showAsCarousel => '슬라이드로 보기';

  @override
  String removeCampaignTitle(String name) {
    return '$name을(를) 위한 기도를 중단하시겠어요?';
  }

  @override
  String get removeCampaignBody => '홈 화면에서 삭제됩니다. 언제든지 다시 추가할 수 있습니다.';

  @override
  String lastPrayerTimeIntro(String name) {
    return '$name을(를) 위한 마지막 기도 시간입니다.';
  }

  @override
  String removeCampaignPrayerTimes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '기도 시간 $count개가 삭제됩니다.',
      one: '기도 시간이 삭제됩니다.',
    );
    return '$_temp0';
  }

  @override
  String get stopPraying => '기도 중단';

  @override
  String get noPrayerTimesYet => '아직 기도 시간이 없습니다';

  @override
  String get reminderCampaign => '캠페인';

  @override
  String get sortEarliestFirst => '이른 시간순';

  @override
  String get sortByCampaign => '캠페인별';

  @override
  String get noCampaignsForPrayerTime => '기도 시간을 신청하려면 캠페인을 선택하세요.';

  @override
  String reminderNotificationBodyForGroup(String name) {
    return 'Prayer.Tools를 열고 $name을(를) 위해 기도하세요.';
  }

  @override
  String prayForNextGroup(String name) {
    return '$name을(를) 위해 기도하기';
  }

  @override
  String get map => '지도';

  @override
  String get filters => '필터';

  @override
  String get allLanguages => '모든 언어';

  @override
  String get allStatuses => '모든 상태';

  @override
  String nSelected(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 선택됨',
      one: '1개 선택됨',
      zero: '선택 안 함',
    );
    return '$_temp0';
  }

  @override
  String get clear => '지우기';

  @override
  String get done => '완료';

  @override
  String get clearFilters => '필터 지우기';

  @override
  String get chooseDay => '날짜 선택';

  @override
  String dayNumber(int day) {
    return '$day일차';
  }

  @override
  String dayOfTotal(int day, int total) {
    return '$total일 중 $day일차';
  }

  @override
  String dayLocked(int day) {
    return '$day일차, 아직 열리지 않음';
  }

  @override
  String dayPrayed(int day) {
    return '$day일차, 기도함';
  }

  @override
  String get startsTomorrow => '내일 시작';

  @override
  String startsInDays(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일 후 시작',
    );
    return '$_temp0';
  }

  @override
  String get campaignNotStartedTitle => '이 캠페인은 아직 시작되지 않았습니다';

  @override
  String campaignNotStartedTomorrow(String date) {
    return '$date, 내일 시작됩니다. 첫 기도는 그날 여기에 올라옵니다.';
  }

  @override
  String campaignNotStartedBody(String date, num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일 후',
    );
    return '$date, $_temp0 시작됩니다. 첫 기도는 그날 여기에 올라옵니다.';
  }

  @override
  String get campaignNotStartedBodyUndated => '첫 기도는 시작하는 날 여기에 올라옵니다.';

  @override
  String get seeCampaignDetails => '캠페인 보기';

  @override
  String campaignEndedNote(String date) {
    return '이 캠페인은 $date에 종료되었습니다. 기도는 계속 읽으실 수 있습니다.';
  }

  @override
  String get campaignEndedNoteUndated => '이 캠페인은 종료되었습니다. 기도는 계속 읽으실 수 있습니다.';

  @override
  String get campaignFinishedNote =>
      '이 캠페인의 모든 날을 기도하셨습니다. 여기에서 다시 읽으실 수 있습니다.';

  @override
  String get details => '자세히';

  @override
  String get landingTab => '캠페인';

  @override
  String get aboutTab => '소개';

  @override
  String get campaignType => '유형';

  @override
  String get allTypes => '모든 유형';

  @override
  String get templateRamadan => '라마단';

  @override
  String get templateCrisis => '위기';

  @override
  String get templateOngoing => '상시';

  @override
  String get templateOther => '기타';

  @override
  String get stateUpcoming => '예정';

  @override
  String get stateActive => '진행 중';

  @override
  String get stateEnded => '종료됨';

  @override
  String get campaignFinished => '완료됨';

  @override
  String get campaignUnavailable => '더 이상 이용할 수 없음';

  @override
  String get removeCampaign => '삭제';

  @override
  String get prayerLanguage => '언어';

  @override
  String get prayerLanguageHint =>
      '앱과 기도가 표시되는 언어입니다. 캠페인별로 따로 정한 언어는 그대로 유지됩니다.';

  @override
  String get sameAsApp => '앱과 동일';

  @override
  String get sortBy => '정렬';

  @override
  String get sortStartingSoonest => '곧 시작하는 순';

  @override
  String get sortFurthestFromGoal => '목표까지 먼 순';

  @override
  String get sortAlphabetical => '가나다순';

  @override
  String startsOn(String date) {
    return '$date에 시작';
  }

  @override
  String endedOn(String date) {
    return '$date에 종료';
  }

  @override
  String liveUntil(String date) {
    return '진행 중 · $date까지';
  }

  @override
  String get liveNow => '진행 중';

  @override
  String get startAnyDay => '언제든 시작';

  @override
  String progressPeople(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n명이 기도를 약속했습니다',
      one: '$n명이 기도를 약속했습니다',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleUpcoming(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n명이 신청했습니다',
      one: '$n명이 신청했습니다',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleEnded(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n명이 기도했습니다',
      one: '$n명이 기도했습니다',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleTarget(String n, String target) {
    return '$target명 중 $n명이 기도를 약속했습니다';
  }

  @override
  String progressPeopleTargetUpcoming(String n, String target) {
    return '$target명 중 $n명이 신청했습니다';
  }

  @override
  String progressPeopleTargetEnded(String n, String target) {
    return '$target명 중 $n명이 기도했습니다';
  }

  @override
  String progressPrayerTime(String minutes, String target) {
    return '매일 기도 목표 $target 중 $minutes';
  }

  @override
  String progressCoverage(String percent) {
    return '시간의 $percent%가 기도로 채워졌습니다';
  }

  @override
  String weekNumber(String n) {
    return '$n주차';
  }

  @override
  String weekOfTotal(String n, String total) {
    return '$total주 중 $n주차';
  }

  @override
  String monthNumber(String n) {
    return '$n개월차';
  }

  @override
  String monthOfTotal(String n, String total) {
    return '$total개월 중 $n개월차';
  }

  @override
  String daysLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n일 남음',
      one: '$n일 남음',
    );
    return '$_temp0';
  }

  @override
  String weeksLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n주 남음',
      one: '$n주 남음',
    );
    return '$_temp0';
  }

  @override
  String monthsLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n개월 남음',
      one: '$n개월 남음',
    );
    return '$_temp0';
  }

  @override
  String get lastDay => '마지막 날';

  @override
  String get lastWeek => '마지막 주';

  @override
  String get lastMonth => '마지막 달';

  @override
  String sinceDate(String date) {
    return '$date부터';
  }

  @override
  String peoplePrayingNow(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '지금 $n명이 기도 중',
      one: '지금 $n명이 기도 중',
    );
    return '$_temp0';
  }

  @override
  String get landingGoalTitle => '우리의 진행 상황';

  @override
  String get landingWhyTitle => '우리가 기도하는 이유';

  @override
  String get landingAboutTitle => '이 캠페인에 대해';

  @override
  String get landingAboutTitleRamadan => '라마단에 대해';

  @override
  String get landingStoriesTitle => '이야기';

  @override
  String get landingHowTitle => '참여 방법';

  @override
  String get landingSignupTitle => '기도 신청하기';

  @override
  String get landingSignupIntro => '기도할 시간을 선택하고 알림을 받으세요.';

  @override
  String get landingTodayTitle => '오늘의 기도';

  @override
  String get continuePraying => '계속 읽으며 기도하기';

  @override
  String get landingShareTitle => '함께 기도하도록 초대하기';

  @override
  String get landingShareBody =>
      '친구들이 함께 기도할 때 기도는 더 커집니다. 함께할 만한 분께 이 캠페인을 공유해 주세요.';

  @override
  String get landingContactTitle => '문의하기';

  @override
  String get landingContactBody =>
      '이 캠페인에 대해 궁금한 점이 있거나 기도 가이드에서 오타를 발견하셨나요? 메시지를 보내 주세요.';

  @override
  String get landingSideNow => '지금 진행 중';

  @override
  String get landingSideSoon => '곧 시작';

  @override
  String get storyAnonymous => '익명';

  @override
  String signedUpSince(num count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$date 이후 $count명이 신청했습니다',
      one: '$date 이후 1명이 신청했습니다',
    );
    return '$_temp0';
  }

  @override
  String get aboutTogetherTitle => '우리가 함께 기도하는 이유';

  @override
  String get aboutPrayerToolsTitle => '왜 Prayer.Tools인가';

  @override
  String get aboutPrayerToolsBody =>
      'Prayer.Tools는 기도를 통한 제자 훈련을 위해 존재합니다. 기도는 우리가 기도하는 사람들과 지역을 변화시키고, 기도하는 우리 자신도 변화시킵니다. 우리는 어떤 민족이나 지역, 행사를 마음에 품은 사람이라면 누구나 다른 사람들을 모아 함께 기도하고, 성경적이면서도 전략적으로 기도하도록 도울 수 있도록 기도 캠페인을 만들었습니다.\n\nPrayer.Tools는 모든 캠페인에 무료입니다. 이 도구는 하늘의 경제로 운영됩니다. 우리가 거저 받았으니 거저 주라는 말씀처럼(마태복음 10:8), 사람들이 자신의 시간과 재능과 물질을 드려 다른 이들이 이 도구를 자유롭게 사용할 수 있게 합니다. 이 도구가 기도에 도움이 된다면, 후원으로 이 일에 함께하실 수 있습니다.';

  @override
  String get betweenThanks => '기도해 주셔서 감사합니다';

  @override
  String get betweenEnded => '이 캠페인은 종료되었습니다.';

  @override
  String get betweenCtaDefault => '계속';

  @override
  String betweenKeepPraying(String campaign) {
    return '$campaign에서 계속 기도하기';
  }

  @override
  String betweenStillPraying(String campaign) {
    return '$campaign에서 계속 기도하고 계십니다.';
  }

  @override
  String get betweenGuide => '기도 가이드 읽기';

  @override
  String get betweenResults => '최종 결과';

  @override
  String betweenAgainTitle(String campaign) {
    return '$campaign이(가) 다시 열렸습니다';
  }

  @override
  String get betweenNotifyTitle => '이 캠페인이 다시 열리면 알려 주세요';

  @override
  String get betweenNotifyButton => '알림 받기';

  @override
  String get notifyAsked => '캠페인이 다시 열리면 이 휴대전화로 알림을 보내 드립니다.';

  @override
  String get notifyAskedEmail => '캠페인이 다시 열리면 알림과 이메일을 보내 드립니다.';

  @override
  String get notifyAddEmail => '이메일로도 받기';

  @override
  String notifyEmailNote(String email, String site) {
    return '$email(으)로도 알려 드리며, $site에서 소식을 보내 드릴 수 있습니다.';
  }

  @override
  String notifyEmailIntro(String site) {
    return '이 캠페인이 다시 열리면 이메일로 알려 드리며, $site에서 소식을 보내 드릴 수 있습니다. 이 이메일로 로그인도 되어 캠페인과 기도 기록이 보관됩니다.';
  }

  @override
  String get notifyOffline => '요청을 보낼 수 없습니다. 연결을 확인하고 다시 시도하세요.';

  @override
  String get notifyFailed => '요청을 보낼 수 없습니다. 나중에 다시 시도하세요.';

  @override
  String get openCampaign => '자세히 보기';

  @override
  String get feedback => '의견';

  @override
  String get sendFeedback => '의견 보내기';

  @override
  String get feedbackIntro => '문제를 발견했거나 좋은 아이디어가 있나요? Prayer.Tools 팀에 알려 주세요.';

  @override
  String get feedbackProblem => '문제';

  @override
  String get feedbackIdea => '아이디어';

  @override
  String get feedbackProblemLabel => '어떤 문제가 있었나요?';

  @override
  String get feedbackIdeaLabel => '어떤 아이디어인가요?';

  @override
  String get feedbackYourName => '이름';

  @override
  String get feedbackYourEmail => '이메일 (선택 사항)';

  @override
  String get feedbackEmailHint => '답장을 드릴 수 있도록';

  @override
  String get feedbackSend => '보내기';

  @override
  String get feedbackScreenshot => '이 화면의 스크린샷';

  @override
  String get feedbackIncludeScreenshot => '스크린샷 첨부';

  @override
  String get feedbackScreenshotHint => '보고 계시던 화면';

  @override
  String get feedbackDetailsIncluded =>
      '확인에 도움이 되도록 앱 버전, 기기 모델, 보고 계시던 화면이 함께 전송됩니다.';

  @override
  String get feedbackSent => '감사합니다! 의견이 전송되었습니다.';

  @override
  String get feedbackOffline => '의견을 보내지 못했습니다. 인터넷 연결을 확인하고 다시 시도해 주세요.';

  @override
  String get feedbackTooMany => '짧은 시간에 여러 번 보내셨습니다. 1분 후에 다시 시도해 주세요.';

  @override
  String get feedbackInvalidEmail => '이메일 주소를 확인해 주세요.';

  @override
  String get feedbackFailed => '의견을 보내지 못했습니다. 나중에 다시 시도해 주세요.';

  @override
  String prayedMinutes(int minutes) {
    return '$minutes분';
  }

  @override
  String prayedHours(int hours) {
    return '$hours시간';
  }

  @override
  String prayedHoursMinutes(int hours, int minutes) {
    return '$hours시간 $minutes분';
  }

  @override
  String get landingHowStep1 => '기도 신청하기';

  @override
  String get landingHowStep2 => '알림 받기';

  @override
  String get landingHowStep3 => '기도하는 시간 보내기';

  @override
  String get landingHowStep4 => '기도하며 하나님을 만나기';

  @override
  String get reportCampaign => '이 캠페인 신고하기';

  @override
  String reportIntro(String name) {
    return '$name에 어떤 문제가 있는지 Prayer.Tools 팀에 알려 주세요. 팀에서 확인하겠습니다.';
  }

  @override
  String get reportReason => '신고하는 이유가 무엇인가요?';

  @override
  String get reportNotPrayer => '실제 기도 캠페인이 아님';

  @override
  String get reportHarmful => '불쾌하거나 해로운 콘텐츠';

  @override
  String get reportSpam => '스팸 또는 사기';

  @override
  String get reportOther => '기타';

  @override
  String get reportNote => '더 알려 주실 내용이 있나요? (선택 사항)';

  @override
  String get reportNoteRequired => '무엇이 문제인가요?';

  @override
  String get reportSend => '신고 보내기';

  @override
  String get reportSent => '감사합니다. 신고가 전송되었습니다.';

  @override
  String get reportOffline => '신고를 보내지 못했습니다. 인터넷 연결을 확인하고 다시 시도해 주세요.';

  @override
  String get reportFailed => '신고를 보내지 못했습니다. 나중에 다시 시도해 주세요.';

  @override
  String get giveToPrayerTools => 'Prayer.Tools 후원하기';

  @override
  String get privacyPolicy => '개인정보 처리방침';

  @override
  String get couldNotOpenLink => '페이지를 열 수 없습니다. 인터넷 연결을 확인하고 다시 시도해 주세요.';

  @override
  String get signOut => '로그아웃';

  @override
  String signOutConfirm(String email) {
    return '$email에서 로그아웃할까요?\n\n캠페인, 기도 시간, 기도 기록은 계정에 그대로 남습니다. 이 휴대폰은 처음부터 다시 시작하며, 다시 로그인할 때까지 알림이 멈춥니다.';
  }

  @override
  String get signOutOffline =>
      '로그아웃할 수 없습니다. 전송을 기다리는 내용이 사라지지 않도록 인터넷 연결을 확인하고 다시 시도해 주세요.';

  @override
  String get signOutFailed => '로그아웃할 수 없습니다. 나중에 다시 시도해 주세요.';

  @override
  String get downloadMyData => '내 데이터 다운로드';

  @override
  String get downloadMyDataFailed => '데이터를 다운로드할 수 없습니다. 연결을 확인하고 다시 시도하세요.';

  @override
  String get deleteMyAccount => '내 계정 삭제';

  @override
  String get deleteAccountConfirmTitle => '계정을 삭제할까요?';

  @override
  String get deleteAccountConfirmBody =>
      '모든 캠페인에서 이름, 이메일, 알림이 삭제됩니다. 지금까지 드린 기도는 각 캠페인의 합계에 계속 포함되지만, 더 이상 본인과 연결되지 않습니다. 되돌릴 수 없습니다.';

  @override
  String deleteAccountKeepsChampion(String sites) {
    return '$sites의 캠페인 리더이므로 계정은 유지됩니다.';
  }

  @override
  String get deleteAccountKeepsAdmin =>
      'Prayer.Tools 관리자 앱 로그인에도 이 계정을 사용하므로 계정은 유지됩니다.';

  @override
  String get deleteAccountFailed => '계정을 삭제할 수 없습니다. 연결을 확인하고 다시 시도하세요.';

  @override
  String get accountDeleted => '데이터가 삭제되었습니다.';

  @override
  String get accountDeletedKeptOperator =>
      '데이터가 삭제되었습니다. Prayer.Tools 운영자이시므로 계정은 유지됩니다.';

  @override
  String get accountDeletedKeptTeam =>
      '데이터가 삭제되었습니다. 캠페인 팀에 속해 계시므로 계정은 유지됩니다. 관리자 앱의 계정 페이지에서 삭제하실 수 있습니다.';

  @override
  String get accountDeletedKeptAdminSignIn =>
      '데이터가 삭제되었습니다. 이 계정으로 비밀번호나 Apple을 사용해 관리자 앱에 로그인하시므로 계정은 유지됩니다. 관리자 앱의 계정 페이지에서 삭제하실 수 있습니다.';

  @override
  String get accountDeletedKeptRecords =>
      '데이터가 삭제되었습니다. 캠페인 팀에서 작성하신 기록이 이 계정을 참조하고 있어 계정은 유지됩니다.';

  @override
  String timeThereAndHere(String time, String place, String localTime) {
    return '$place 기준 $time · 이곳 기준 $localTime';
  }

  @override
  String get prayerTimesEnded => '기도 시간이 모두 끝났습니다';

  @override
  String get signUpForMore => '기도 시간 더 신청하기';

  @override
  String get leaveThisCampaign => '이 캠페인 나가기';

  @override
  String renewTitle(String name) {
    return '$name을(를) 위해 계속 기도할까요?';
  }

  @override
  String get renewBody =>
      '기도 시간이 모두 끝났습니다. 계속 기도하려면 더 신청하거나, 캠페인에서 나가세요. 기도한 기록은 지난 캠페인에 남아 있습니다.';

  @override
  String get renewNotificationBody => '기도 시간이 모두 끝났습니다. 더 신청하거나 캠페인에서 나가세요.';

  @override
  String leftCampaign(String name) {
    return '$name에서 나갔습니다.';
  }

  @override
  String get switchCampaign => '기도할 캠페인 선택';

  @override
  String sharePromptBody(String name) {
    return '$name을(를) 위해 기도해 주셔서 감사합니다. 함께 기도할 사람이 또 있을까요? 함께하도록 초대해 보세요.';
  }

  @override
  String get statsTitle => '지금까지의 기도';

  @override
  String get statsPeople => '기도를 약속한 사람';

  @override
  String get statsSignedUpTotal => '시작 이후 신청한 사람';

  @override
  String get statsCommitments => '기도 시간';

  @override
  String get statsPrayers => '기도';

  @override
  String get statsMinutes => '기도한 시간';

  @override
  String get statsTimeCommitted => '약속된 시간';

  @override
  String get statsGroupPrayers => '단체 기도';

  @override
  String get statsPrayingNow => '지금 기도 중';

  @override
  String get storyTitle => '이야기나 의견 나누기';

  @override
  String storyIntro(String site) {
    return '하나님께서 기도에 응답하셨거나 나누고 싶은 일이 있으신가요? $site 운영팀에게 들려주세요.';
  }

  @override
  String get storyLabel => '나의 이야기';

  @override
  String get storyPermissions => '이야기를 어떻게 사용해도 될까요?';

  @override
  String get storyMayPublish => '이 캠페인에서 이 이야기를 게시해도 됩니다';

  @override
  String get storyMayPlatform => 'Prayer.Tools가 소식을 전할 때 이 이야기를 사용해도 됩니다';

  @override
  String get storyNameChoice => '공유될 경우';

  @override
  String get storyKeepAnonymous => '익명으로 해 주세요';

  @override
  String get storyUseName => '내 이름을 사용해 주세요';

  @override
  String get storySend => '이야기 보내기';

  @override
  String get storyDone => '이야기를 나눠 주셔서 감사합니다!';

  @override
  String contactIntro(String site) {
    return '$site 운영팀에게 글을 남겨 주세요. 이메일로 답장해 드립니다.';
  }

  @override
  String get contactMessage => '메시지';

  @override
  String get contactSend => '메시지 보내기';

  @override
  String get contactDone => '감사합니다! 메시지가 전송되었습니다. 운영팀이 이메일로 답장해 드릴 것입니다.';

  @override
  String get signupContactInfo => '연락처';

  @override
  String get signupFirstName => '이름';

  @override
  String get signupWithApple => 'Apple로 신청하기';

  @override
  String get signupWithGoogle => 'Google로 신청하기';

  @override
  String get signupConsentTitle => '소식 받기 (선택 사항)';

  @override
  String consentSiteUpdates(String site) {
    return '$site의 소식 받기';
  }

  @override
  String get consentPlatformNews =>
      'Prayer.Tools의 소식과 GospelAmbition.org로부터 가끔 연락을 받습니다.';

  @override
  String get requiredQuestions => '필수 질문에 답해 주세요.';

  @override
  String get questionRequired => '필수 항목';

  @override
  String get chooseOption => '선택하세요…';

  @override
  String get optionalHint => '선택 사항';

  @override
  String get commitmentTitle => '기도 헌신';

  @override
  String get whenWillYouPray => '언제 기도하시겠어요?';

  @override
  String get howLongWillYouPray => '얼마 동안 기도하시겠어요?';

  @override
  String get howOften => '얼마나 자주?';

  @override
  String get dailyOption => '매일';

  @override
  String get datesOption => '날짜와 시간 선택';

  @override
  String stepOf(String step, String total) {
    return '$total단계 중 $step단계';
  }

  @override
  String get pickSlots => '기도 달력에서 날짜 직접 선택하기';

  @override
  String get pickTime => '시간';

  @override
  String get pickDate => '날짜';

  @override
  String get timeOfDay => '하루 중 시간';

  @override
  String get overnight => '새벽';

  @override
  String get morning => '오전';

  @override
  String get afternoon => '오후';

  @override
  String get evening => '저녁';

  @override
  String get slotOpen => '기도자 필요';

  @override
  String get slotCovered => '채워짐';

  @override
  String get slotSelected => '내 선택';

  @override
  String get slotCountKey => '신청한 사람 수';

  @override
  String get noUpcomingTimes => '예정된 기도 시간이 없습니다.';

  @override
  String get pickedTimes => '달력에서 선택한 시간';

  @override
  String get prayerSchedule => '나의 기도 일정';

  @override
  String timesShownIn(String tz) {
    return '$tz 기준 시간';
  }

  @override
  String peopleInSlot(String n) {
    return '$n명 기도 중';
  }

  @override
  String get todayLabel => '오늘';

  @override
  String get statsTab => '통계';

  @override
  String get seeTheStats => '통계 보기';

  @override
  String get shareYourStory => '이야기 나누기';

  @override
  String reportSignedInEmail(String email) {
    return '답장이 필요하면 $email(으)로 연락드리겠습니다.';
  }

  @override
  String get reportConfidential =>
      '신고 내용과 이메일 주소는 Prayer.Tools 팀만 볼 수 있으며 캠페인 주최자는 볼 수 없습니다. 신고를 다른 용도로 사용할 경우 먼저 회원님의 정보를 삭제합니다.';

  @override
  String get signUpWithEmail => '이메일로 가입';

  @override
  String get signupStepBody =>
      '가입하면 모든 휴대폰에서 캠페인을 유지하고 팀의 소식을 받을 수 있습니다. 이 단계는 건너뛰어도 됩니다.';

  @override
  String get campaignUnsubscribed => '구독 취소됨';

  @override
  String get rejoinCampaign => '다시 시작';

  @override
  String get prayerTimePaused => '일시 중지됨';

  @override
  String get pausePrayerTime => '이 기도 시간 일시 중지';

  @override
  String get resumePrayerTime => '이 기도 시간 다시 시작';

  @override
  String get stopPrayerTime => '이 기도 시간 끝내기';

  @override
  String get prayerTimePausedNote =>
      '일시 중지됨: 다시 시작할 때까지 이 휴대폰과 이메일로 알림이 오지 않습니다.';

  @override
  String get phoneRemindersOn => '이 휴대폰 알림: 켜짐';

  @override
  String get phoneRemindersOff => '이 휴대폰 알림: 꺼짐';

  @override
  String get emailRemindersOn => '이메일 알림: 켜짐';

  @override
  String get emailRemindersOff => '이메일 알림: 꺼짐';

  @override
  String get changeNotifications => '알림 변경';

  @override
  String get appNotificationsOff => '이 앱에서 알림이 꺼져 있어 기도 알림이 표시되지 않습니다.';

  @override
  String get turnOn => '켜기';

  @override
  String get notificationsOnThisPhone => '이 휴대폰의 알림';

  @override
  String get prayerRemindersOnThisPhone => '기도 알림과 메시지';

  @override
  String get prayerRemindersOnThisPhoneHelp =>
      '기도 시간에 맞춘 알림과 팔로우하는 캠페인의 메시지입니다. 기도 시간 하나의 알림만 멈추려면 그 시간을 일시 중지하세요.';

  @override
  String get campaignEmailsHeading => '이메일을 보내는 캠페인';

  @override
  String get campaignEmailsAll => '모든 캠페인';

  @override
  String get campaignEmailsNone =>
      '캠페인을 팔로우하면 여기에서 그 캠페인이 이메일을 보낼지 선택할 수 있습니다.';

  @override
  String get campaignEmailsAddEmail => '이메일로도 기도 알림을 받으려면 이메일 주소로 로그인하세요.';

  @override
  String get addToCalendar => '캘린더에 추가';

  @override
  String get calendarUnavailable => '캘린더를 열 수 없습니다.';

  @override
  String get nameSaved => '이름이 저장되었습니다.';

  @override
  String get changeEmail => '이메일 변경';

  @override
  String get newEmailAddress => '새 이메일 주소';

  @override
  String changeEmailConfirmFirst(String email) {
    return '먼저 본인 확인이 필요합니다. $email(으)로 보낸 6자리 코드를 입력하세요.';
  }

  @override
  String emailChanged(String email) {
    return '이메일이 $email(으)로 변경되었습니다.';
  }

  @override
  String get accountEmailInAdmin => '이 계정의 이메일은 관리자 앱에서 변경합니다.';

  @override
  String get openMyPrayerOnWeb => '웹에서 ‘나의 기도’ 열기';

  @override
  String get couldNotSend => '보낼 수 없습니다. 나중에 다시 시도해 주세요.';

  @override
  String get couldNotSendOffline => '보낼 수 없습니다. 연결을 확인하고 다시 시도해 주세요.';

  @override
  String get couldNotLoadTimes => '기도 시간을 불러올 수 없습니다. 연결을 확인하고 다시 시도해 주세요.';

  @override
  String get signedUpTitle => '신청이 완료되었습니다';

  @override
  String get signedUpThanks => '함께 기도해 주셔서 감사합니다!';

  @override
  String calendarFromPrayerTimes(String screen) {
    return '날짜를 캘린더에 추가하려면 ‘$screen’에서 여세요.';
  }
}
