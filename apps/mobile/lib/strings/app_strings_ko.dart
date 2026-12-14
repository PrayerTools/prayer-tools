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
  String nPeopleCommitted(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count명이 기도 중',
      one: '1명이 기도 중',
    );
    return '$_temp0';
  }

  @override
  String get amen => '아멘';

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
  String get remindMeOnThisPhone => '이 휴대폰으로 알림 받기';

  @override
  String get notificationsAreOff => '알림이 꺼져 있어 알림이 표시되지 않습니다.';

  @override
  String get save => '저장';

  @override
  String get delete => '삭제';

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
  String get notificationsEnabledStatus => '알림이 켜져 있습니다. 기도 알림이 전달됩니다.';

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
  String get notificationsEnabled => '알림이 켜졌습니다';

  @override
  String get notificationsDisabled => '알림이 꺼졌습니다';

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
  String goalPercent(num percent) {
    return '목표의 $percent%';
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
  String nCommitments(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count명이 기도했습니다',
      one: '1명이 기도했습니다',
    );
    return '$_temp0';
  }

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
