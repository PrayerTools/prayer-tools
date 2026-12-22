// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_strings.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppStringsZh extends AppStrings {
  AppStringsZh([String locale = 'zh']) : super(locale);

  @override
  String get appName => 'Prayer.Tools';

  @override
  String get home => '首页';

  @override
  String get pray => '祷告';

  @override
  String get campaigns => '活动';

  @override
  String nCampaigns(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个活动',
      one: '1 个活动',
      zero: '没有活动',
    );
    return '$_temp0';
  }

  @override
  String get searchCampaigns => '搜索活动';

  @override
  String get prayerTimes => '祷告时间';

  @override
  String get yourPrayerTimes => '您的祷告时间';

  @override
  String get settings => '设置';

  @override
  String get accountSection => '账号';

  @override
  String get signInIntro => '登录后，您的活动和祷告会出现在每部手机上，也会出现在 prayer.tools 上。';

  @override
  String get signInWithGoogle => '使用 Google 登录';

  @override
  String get signInWithApple => '通过 Apple 登录';

  @override
  String get signInWithEmail => '使用电子邮箱登录';

  @override
  String get signIn => '登录';

  @override
  String get emailAddress => '电子邮箱';

  @override
  String get emailSendCode => '发送验证码';

  @override
  String emailCodeSent(String email) {
    return '我们已向 $email 发送 6 位验证码，请在此输入。';
  }

  @override
  String get emailCodeLabel => '6 位验证码';

  @override
  String get emailCodeWrong => '验证码不正确或已过期。请检查，或重新获取。';

  @override
  String get emailCodeTooMany => '尝试次数过多。请稍后再试。';

  @override
  String emailCodeTooManyWait(String wait) {
    return '尝试次数过多。请在 $wait后再试。';
  }

  @override
  String get emailResendCode => '重新发送验证码';

  @override
  String emailResendCodeIn(String time) {
    return '重新发送验证码 ($time)';
  }

  @override
  String get emailUseAnother => '使用其他邮箱';

  @override
  String get signInNamedNote => '您关注的活动将能看到您的名字和电子邮箱。';

  @override
  String signedInAs(String email) {
    return '已登录：$email';
  }

  @override
  String get signInFailed => '登录未成功。请重试。';

  @override
  String get signInOffline => '无法登录。请检查网络连接后重试。';

  @override
  String get signInConfirmOnWeb =>
      '此账户需要先在网站上确认。请在网站上使用同一个 Google 或 Apple 账号登录，然后在这里重试。';

  @override
  String get combinedTimesIntro =>
      '你在网站上为一个逐日祷告的活动设过另一个祷告时间。这个活动每人只有一个祷告时间，所以我们保留了你进度更靠前的那个。';

  @override
  String combinedTimeLine(String campaign, String time) {
    return '$campaign：你现在的祷告时间是 $time';
  }

  @override
  String get combinedTimesChange => '更改时间';

  @override
  String get openWebsite => '打开网站';

  @override
  String get language => '语言';

  @override
  String get retry => '重试';

  @override
  String get couldNotLoadCampaignsMessage => '无法加载活动。';

  @override
  String get selectCampaign => '选择一个活动';

  @override
  String get deselect => '取消选择';

  @override
  String get campaign => '活动';

  @override
  String get couldNotLoadCampaignDetailsMessage => '无法加载活动详情。';

  @override
  String get share => '分享';

  @override
  String get search => '搜索';

  @override
  String get appearance => '外观';

  @override
  String get themeSystem => '跟随系统';

  @override
  String get themeLight => '浅色';

  @override
  String get themeDark => '深色';

  @override
  String get campaignsTab => '活动';

  @override
  String get pauseAndPray => '停下来祷告';

  @override
  String get select => '选择';

  @override
  String get selected => '已选择';

  @override
  String get yes => '是';

  @override
  String get no => '否';

  @override
  String get partial => '部分';

  @override
  String get status => '状态';

  @override
  String get amen => '阿们';

  @override
  String get timerStart => '开始祷告计时';

  @override
  String get timerPause => '暂停祷告计时';

  @override
  String get timerRestart => '重新开始祷告计时';

  @override
  String get timerLength => '选择祷告时长';

  @override
  String get timerDone => '完成';

  @override
  String timerMin(int n) {
    return '$n 分钟';
  }

  @override
  String get timerSound => '时间到时响铃';

  @override
  String get timerNotificationBody => '你的祷告时间到了。';

  @override
  String get groupQuestion => '和小组一起祷告？';

  @override
  String get groupTellUs => '告诉我们有几个人';

  @override
  String get groupCount => '一起祷告的有多少人（包括您自己）？';

  @override
  String get groupSubmit => '提交';

  @override
  String get groupThanks => '谢谢！您小组的祷告已记录。';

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

    return '请输入 $minString 到 $maxString 之间的数字。';
  }

  @override
  String get noCampaignSelected => '选择一个活动，开始祷告。';

  @override
  String get couldNotLoadPrayerContent => '无法加载祷告内容。';

  @override
  String get noPrayerContentAvailable => '这一天没有祷告内容。';

  @override
  String get prayerThankYouTitle => '感谢您的祷告';

  @override
  String get prayedToday => '今天已祷告';

  @override
  String get pictureCreditLabel => '图片来源';

  @override
  String get clearSearchLabel => '清除搜索';

  @override
  String get forwardLabel => '前进';

  @override
  String get prayerRecordedAnnouncement => '已记录祷告';

  @override
  String prayingWithYou(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 人正在祷告',
    );
    return '$_temp0';
  }

  @override
  String get newPrayerTime => '新的祷告时间';

  @override
  String get editPrayerTime => '编辑祷告时间';

  @override
  String signUpToPray(String name) {
    return '您什么时候为 $name 祷告？';
  }

  @override
  String prayerTimeNumber(int n) {
    return '祷告时间 $n';
  }

  @override
  String get addAnotherTime => '再添加一个时间';

  @override
  String get removeThisTime => '删除这个时间';

  @override
  String get timezone => '时区';

  @override
  String get save => '保存';

  @override
  String get time => '时间';

  @override
  String get daysOfWeek => '星期几';

  @override
  String get everyDay => '每天';

  @override
  String get noDaysSelected => '未选择日期';

  @override
  String get changeNotSaved => '有一项更改未能保存到 Prayer.Tools，已撤销。';

  @override
  String get prayerTimeNotSavedEnded => '本活动已结束，因此祷告时间未保存。';

  @override
  String get prayerTimeNotSavedLimit => '每个活动最多可有 24 个祷告时间，因此这个时间未保存。';

  @override
  String get prayerTimeLimitReached => '本活动已有 24 个祷告时间，已达上限。';

  @override
  String get prayerTimeSaved => '祷告时间已保存。';

  @override
  String monthlyOnDay(int day) {
    String _temp0 = intl.Intl.pluralLogic(
      day,
      locale: localeName,
      other: '每月 $day 日',
      one: '每月 1 日',
    );
    return '$_temp0';
  }

  @override
  String monthlyOnWeekday(String weekday) {
    return '每月第一个$weekday';
  }

  @override
  String get onChosenDates => '在选定的日期';

  @override
  String get dayOfMonth => '每月几号';

  @override
  String get prayerLength => '时长';

  @override
  String minutesLabel(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes 分钟',
      one: '1 分钟',
    );
    return '$_temp0';
  }

  @override
  String get reminderNotificationTitle => '祷告时间到了';

  @override
  String get reminderNotificationBody => '打开 Prayer.Tools，开始今天的祷告。';

  @override
  String get notifications => '通知';

  @override
  String get notificationsDisabledStatus => '通知已关闭，因此不会显示您的祷告提醒。';

  @override
  String get notificationsHowToEnable => '点击下方打开设置，然后允许 Prayer.Tools 发送通知。';

  @override
  String get exactAlarmsDisabledStatus =>
      'Prayer.Tools 未获准使用精确闹钟，因此您的祷告提醒可能会晚几分钟。';

  @override
  String get allowExactAlarms => '允许精确闹钟';

  @override
  String get exactAlarmsPromptBody => '为了让祷告提醒准时到达，请允许 Prayer.Tools 使用精确闹钟。';

  @override
  String get allow => '允许';

  @override
  String get notNow => '以后再说';

  @override
  String get enableNotifications => '开启通知';

  @override
  String get openSettings => '打开设置';

  @override
  String get wizardWelcomeTitle => '欢迎使用 Prayer.Tools';

  @override
  String get wizardWelcomeBody =>
      'Prayer.Tools 帮助您参与为各地和各族群代祷的祷告活动。我们会帮您选择一个活动和一个祷告时间。';

  @override
  String get wizardGetStarted => '开始';

  @override
  String get wizardChooseCampaignTitle => '选择一个活动';

  @override
  String wizardConfirmCampaignTitle(String name) {
    return '为 $name 祷告？';
  }

  @override
  String get wizardConfirmCampaignBody =>
      '我们会为您显示这个活动的祷告内容。接下来，选择您什么时候祷告。之后可以随时更改。';

  @override
  String get wizardPrayerTimeTitle => '选择一个祷告时间';

  @override
  String wizardPrayerTimeBody(String name) {
    return '您什么时候为 $name 祷告？我们可以在这部手机上提醒您。';
  }

  @override
  String get back => '返回';

  @override
  String get continueLabel => '继续';

  @override
  String get skip => '跳过';

  @override
  String get enableNotificationsPromptBody => '开启通知，也能在手机上收到这些更新。';

  @override
  String get enableNotificationsButton => '开启通知';

  @override
  String get signUp => '报名';

  @override
  String shareMessage(String name) {
    return '和我一起为 $name 祷告。下载 Prayer.Tools 应用程序：';
  }

  @override
  String get shareLink => '分享链接';

  @override
  String scanToPray(String name) {
    return '扫码下载应用程序，为 $name 祷告';
  }

  @override
  String appVersion(String version) {
    return '版本 $version';
  }

  @override
  String get previousDay => '前一天';

  @override
  String get nextDay => '后一天';

  @override
  String get pressBackAgainToExit => '再按一次返回键退出';

  @override
  String get cancel => '取消';

  @override
  String get chooseCampaign => '选择一个活动';

  @override
  String get addAnotherCampaign => '再添加一个活动';

  @override
  String get moreActions => '更多操作';

  @override
  String campaignEndedTitle(String name) {
    return '$name 已结束';
  }

  @override
  String get campaignEndedThanks => '感谢您的祷告。您为这个活动献上的每一个祷告，神都垂听了。';

  @override
  String prayersCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次祷告',
      one: '1 次祷告',
    );
    return '$_temp0';
  }

  @override
  String get seeHowItWent => '查看活动成果';

  @override
  String get clearFromHome => '从首页移除';

  @override
  String get pastCampaigns => '往期活动';

  @override
  String get noPastCampaigns => '您参与祷告的活动结束后，或您离开活动后，会列在这里。';

  @override
  String get showAsGrid => '以网格显示';

  @override
  String get showAsCarousel => '以轮播显示';

  @override
  String removeCampaignTitle(String name) {
    return '停止为 $name 祷告？';
  }

  @override
  String get removeCampaignBody => '它会从您的首页移除。您可以随时再次添加。';

  @override
  String lastPrayerTimeIntro(String name) {
    return '这是您为 $name 设定的最后一个祷告时间。';
  }

  @override
  String removeCampaignPrayerTimes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '它的 $count 个祷告时间将被删除。',
      one: '它的祷告时间将被删除。',
    );
    return '$_temp0';
  }

  @override
  String get stopPraying => '停止祷告';

  @override
  String get noPrayerTimesYet => '还没有祷告时间';

  @override
  String get reminderCampaign => '活动';

  @override
  String get sortEarliestFirst => '最早的在前';

  @override
  String get sortByCampaign => '按活动';

  @override
  String get noCampaignsForPrayerTime => '选择一个活动，报名祷告时间。';

  @override
  String reminderNotificationBodyForGroup(String name) {
    return '打开 Prayer.Tools，为 $name 祷告。';
  }

  @override
  String prayForNextGroup(String name) {
    return '为 $name 祷告';
  }

  @override
  String get map => '地图';

  @override
  String get filters => '筛选';

  @override
  String get allLanguages => '所有语言';

  @override
  String get allStatuses => '所有状态';

  @override
  String nSelected(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已选 $count 项',
      one: '已选 1 项',
      zero: '未选择',
    );
    return '$_temp0';
  }

  @override
  String get clear => '清除';

  @override
  String get done => '完成';

  @override
  String get clearFilters => '清除筛选';

  @override
  String get chooseDay => '选择一天';

  @override
  String dayNumber(int day) {
    return '第 $day 天';
  }

  @override
  String dayOfTotal(int day, int total) {
    return '第 $day 天，共 $total 天';
  }

  @override
  String dayLocked(int day) {
    return '第 $day 天，尚未开放';
  }

  @override
  String dayPrayed(int day) {
    return '第 $day 天，已祷告';
  }

  @override
  String get startsTomorrow => '明天开始';

  @override
  String startsInDays(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days 天后开始',
    );
    return '$_temp0';
  }

  @override
  String get campaignNotStartedTitle => '本活动尚未开始';

  @override
  String campaignNotStartedTomorrow(String date) {
    return '本活动将于 $date 开始，就在明天。第一篇祷告内容会在那天出现在这里。';
  }

  @override
  String campaignNotStartedBody(String date, num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '还有 $days 天',
    );
    return '本活动将于 $date 开始，$_temp0。第一篇祷告内容会在那天出现在这里。';
  }

  @override
  String get campaignNotStartedBodyUndated => '第一篇祷告内容会在活动开始当天出现在这里。';

  @override
  String get seeCampaignDetails => '查看活动';

  @override
  String campaignEndedNote(String date) {
    return '本活动已于 $date 结束。您仍可以阅读其中的祷告内容。';
  }

  @override
  String get campaignEndedNoteUndated => '本活动已结束。您仍可以阅读其中的祷告内容。';

  @override
  String get campaignFinishedNote => '您已完成本活动每一天的祷告，可以在这里再次阅读。';

  @override
  String get details => '详情';

  @override
  String get landingTab => '活动';

  @override
  String get aboutTab => '关于';

  @override
  String get campaignType => '类型';

  @override
  String get allTypes => '所有类型';

  @override
  String get templateRamadan => '斋月';

  @override
  String get templateCrisis => '危机';

  @override
  String get templateOngoing => '长期';

  @override
  String get templateOther => '其他';

  @override
  String get stateUpcoming => '即将开始';

  @override
  String get stateActive => '正在进行';

  @override
  String get stateEnded => '已结束';

  @override
  String get campaignFinished => '已完成';

  @override
  String get campaignUnavailable => '已无法使用';

  @override
  String get removeCampaign => '移除';

  @override
  String get prayerLanguage => '语言';

  @override
  String get prayerLanguageHint => '应用程序及其祷告内容所用的语言。您为某个活动单独设定的语言会保持不变。';

  @override
  String get sameAsApp => '与应用程序相同';

  @override
  String get sortBy => '排序方式';

  @override
  String get sortStartingSoonest => '最快开始';

  @override
  String get sortFurthestFromGoal => '距离目标最远';

  @override
  String get sortAlphabetical => '按名称';

  @override
  String startsOn(String date) {
    return '$date 开始';
  }

  @override
  String endedOn(String date) {
    return '已于 $date 结束';
  }

  @override
  String liveUntil(String date) {
    return '正在进行 · 至 $date';
  }

  @override
  String get liveNow => '正在进行';

  @override
  String get startAnyDay => '随时可以开始';

  @override
  String progressPeople(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n 人承诺祷告',
      one: '$n 人承诺祷告',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleUpcoming(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n 人已报名',
      one: '$n 人已报名',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleEnded(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n 人参与了祷告',
      one: '$n 人参与了祷告',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleTarget(String n, String target) {
    return '$n / $target 人承诺祷告';
  }

  @override
  String progressPeopleTargetUpcoming(String n, String target) {
    return '$n / $target 人已报名';
  }

  @override
  String progressPeopleTargetEnded(String n, String target) {
    return '$n / $target 人参与了祷告';
  }

  @override
  String progressPrayerTime(String minutes, String target) {
    return '每天祷告 $minutes，目标 $target';
  }

  @override
  String progressCoverage(String percent) {
    return '$percent% 的时间已有祷告覆盖';
  }

  @override
  String weekNumber(String n) {
    return '第 $n 周';
  }

  @override
  String weekOfTotal(String n, String total) {
    return '第 $n 周，共 $total 周';
  }

  @override
  String monthNumber(String n) {
    return '第 $n 个月';
  }

  @override
  String monthOfTotal(String n, String total) {
    return '第 $n 个月，共 $total 个月';
  }

  @override
  String daysLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '还剩 $n 天',
      one: '还剩 $n 天',
    );
    return '$_temp0';
  }

  @override
  String weeksLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '还剩 $n 周',
      one: '还剩 $n 周',
    );
    return '$_temp0';
  }

  @override
  String monthsLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '还剩 $n 个月',
      one: '还剩 $n 个月',
    );
    return '$_temp0';
  }

  @override
  String get lastDay => '最后一天';

  @override
  String get lastWeek => '最后一周';

  @override
  String get lastMonth => '最后一个月';

  @override
  String sinceDate(String date) {
    return '自 $date 起';
  }

  @override
  String peoplePrayingNow(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n 人正在祷告',
      one: '$n 人正在祷告',
    );
    return '$_temp0';
  }

  @override
  String get landingGoalTitle => '我们的进展';

  @override
  String get landingWhyTitle => '我们为何祷告';

  @override
  String get landingAboutTitle => '关于本活动';

  @override
  String get landingAboutTitleRamadan => '关于斋月';

  @override
  String get landingStoriesTitle => '见证故事';

  @override
  String get landingHowTitle => '如何运作';

  @override
  String get landingSignupTitle => '报名祷告';

  @override
  String get landingSignupIntro => '选择一个祷告时间，并接收提醒。';

  @override
  String get landingTodayTitle => '今日祷告';

  @override
  String get continuePraying => '继续阅读并祷告';

  @override
  String get landingShareTitle => '邀请别人一起祷告';

  @override
  String get landingShareBody => '朋友一起祷告，祷告就更兴旺。把本活动分享给愿意和您一起祷告的人吧。';

  @override
  String get landingContactTitle => '联系我们';

  @override
  String get landingContactBody => '对本活动有疑问，或在祷告指南中发现错别字？请给我们留言。';

  @override
  String get landingSideNow => '正在进行';

  @override
  String get landingSideSoon => '即将开始';

  @override
  String get storyAnonymous => '匿名';

  @override
  String signedUpSince(num count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '自 $date 起已有 $count 人报名',
      one: '自 $date 起已有 1 人报名',
    );
    return '$_temp0';
  }

  @override
  String get aboutTogetherTitle => '我们为何一起祷告';

  @override
  String get aboutPrayerToolsTitle => '为什么是 Prayer.Tools';

  @override
  String get aboutPrayerToolsBody =>
      'Prayer.Tools 的存在是为了透过祷告造就门徒。祷告改变我们所代祷的人和地方，也在我们祷告的时候改变我们自己。我们建立祷告活动，是为了让每一个心里记挂某个族群、某个地方或某件事的人，都能召集别人一起祷告，并帮助他们以既合乎圣经又有策略的方式祷告。\n\nPrayer.Tools 对所有活动都是免费的。它靠着天国的经济运作：人们献上时间、技能和金钱，让别人可以白白使用这些工具，正如我们白白地得来（马太福音10章8节）。如果这些工具帮助了您祷告，您也可以通过奉献参与其中。';

  @override
  String get betweenThanks => '感谢您的祷告';

  @override
  String get betweenEnded => '本活动已结束。';

  @override
  String get betweenCtaDefault => '继续';

  @override
  String betweenKeepPraying(String campaign) {
    return '继续与 $campaign 一起祷告';
  }

  @override
  String betweenStillPraying(String campaign) {
    return '您仍在与 $campaign 一起祷告。';
  }

  @override
  String get betweenGuide => '阅读祷告指南';

  @override
  String get betweenResults => '最终结果';

  @override
  String betweenAgainTitle(String campaign) {
    return '$campaign 再次开始了';
  }

  @override
  String get betweenNotifyTitle => '本活动再次举办时通知我';

  @override
  String get betweenNotifyButton => '通知我';

  @override
  String get notifyAsked => '活动再次举行时，我们会向这部手机发送通知。';

  @override
  String get notifyAskedEmail => '活动再次举行时，我们会向您发送通知和电子邮件。';

  @override
  String get notifyAddEmail => '也用邮件通知我';

  @override
  String notifyEmailNote(String email, String site) {
    return '我们也会发邮件到 $email，$site 也可能向您发送最新消息。';
  }

  @override
  String notifyEmailIntro(String site) {
    return '这个活动再次举行时，我们会发邮件通知您，$site 也可能向您发送最新消息。您也会用此邮箱登录，以保留您的活动和祷告记录。';
  }

  @override
  String get notifyOffline => '无法发送您的请求。请检查网络连接后重试。';

  @override
  String get notifyFailed => '无法发送您的请求。请稍后再试。';

  @override
  String get openCampaign => '了解更多';

  @override
  String get feedback => '反馈';

  @override
  String get sendFeedback => '发送反馈';

  @override
  String get feedbackIntro => '发现了问题，或有什么想法？请告诉 Prayer.Tools 团队。';

  @override
  String get feedbackProblem => '问题';

  @override
  String get feedbackIdea => '想法';

  @override
  String get feedbackProblemLabel => '出了什么问题？';

  @override
  String get feedbackIdeaLabel => '您有什么想法？';

  @override
  String get feedbackYourName => '您的名字';

  @override
  String get feedbackYourEmail => '您的电子邮箱（选填）';

  @override
  String get feedbackEmailHint => '方便我们回复您';

  @override
  String get feedbackSend => '发送';

  @override
  String get feedbackScreenshot => '当前屏幕的截图';

  @override
  String get feedbackIncludeScreenshot => '附上截图';

  @override
  String get feedbackScreenshotHint => '您刚才所在的屏幕';

  @override
  String get feedbackDetailsIncluded => '您的应用版本、设备型号和刚才所在的屏幕会一并发送，帮助我们查找问题。';

  @override
  String get feedbackSent => '谢谢！您的反馈已发送。';

  @override
  String get feedbackOffline => '无法发送反馈。请检查网络连接后重试。';

  @override
  String get feedbackTooMany => '您在短时间内发送了多条反馈。请一分钟后再试。';

  @override
  String get feedbackInvalidEmail => '请检查您的电子邮箱地址。';

  @override
  String get feedbackFailed => '无法发送反馈。请稍后再试。';

  @override
  String prayedMinutes(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String prayedHours(int hours) {
    return '$hours 小时';
  }

  @override
  String prayedHoursMinutes(int hours, int minutes) {
    return '$hours 小时 $minutes 分钟';
  }

  @override
  String get landingHowStep1 => '报名祷告';

  @override
  String get landingHowStep2 => '接收提醒';

  @override
  String get landingHowStep3 => '花时间祷告';

  @override
  String get landingHowStep4 => '在祷告中遇见神';

  @override
  String get reportCampaign => '举报此活动';

  @override
  String reportIntro(String name) {
    return '告诉 Prayer.Tools 团队 $name 有什么问题。他们会进行调查。';
  }

  @override
  String get reportReason => '你为什么举报它？';

  @override
  String get reportNotPrayer => '不是真正的祷告活动';

  @override
  String get reportHarmful => '冒犯性或有害内容';

  @override
  String get reportSpam => '垃圾信息或诈骗';

  @override
  String get reportOther => '其他';

  @override
  String get reportNote => '还有什么需要我们知道的吗？（选填）';

  @override
  String get reportNoteRequired => '有什么问题？';

  @override
  String get reportSend => '提交举报';

  @override
  String get reportSent => '谢谢。您的举报已发送。';

  @override
  String get reportOffline => '无法发送举报。请检查网络连接后重试。';

  @override
  String get reportFailed => '无法发送举报。请稍后再试。';

  @override
  String get giveToPrayerTools => '奉献支持 Prayer.Tools';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String get couldNotOpenLink => '无法打开页面。请检查网络连接后重试。';

  @override
  String get signOut => '退出登录';

  @override
  String signOutConfirm(String email) {
    return '要退出 $email 吗？\n\n您的活动、祷告时间和祷告记录都会保留在您的账号中。这部手机会从头开始，提醒也会停止，直到您再次登录。';
  }

  @override
  String get signOutOffline => '无法退出登录。请检查网络连接后重试，以免丢失尚未发送的内容。';

  @override
  String get signOutFailed => '无法退出登录。请稍后再试。';

  @override
  String get downloadMyData => '下载我的数据';

  @override
  String get downloadMyDataFailed => '无法下载你的数据。请检查网络连接后重试。';

  @override
  String get deleteMyAccount => '删除我的账户';

  @override
  String get deleteAccountConfirmTitle => '删除你的账户？';

  @override
  String get deleteAccountConfirmBody =>
      '这将从每个活动中删除你的姓名、邮箱和提醒。你已做的祷告仍会计入每个活动的总数，但不再与你关联。此操作无法撤消。';

  @override
  String deleteAccountKeepsChampion(String sites) {
    return '你的账户会保留，因为你是 $sites 的活动负责人。';
  }

  @override
  String get deleteAccountKeepsAdmin => '你的账户会保留，因为你也用它登录 Prayer.Tools 管理应用。';

  @override
  String get deleteAccountFailed => '无法删除你的账户。请检查网络连接后重试。';

  @override
  String get accountDeleted => '您的数据已删除。';

  @override
  String get accountDeletedKeptOperator =>
      '您的数据已删除。由于您是 Prayer.Tools 的运营人员，您的账号会保留。';

  @override
  String get accountDeletedKeptTeam =>
      '您的数据已删除。由于您是某个活动团队的成员，您的账号会保留。您可以在管理后台的账号页面删除它。';

  @override
  String get accountDeletedKeptAdminSignIn =>
      '您的数据已删除。由于您用此账号通过密码或 Apple 登录管理后台，您的账号会保留。您可以在管理后台的账号页面删除它。';

  @override
  String get accountDeletedKeptRecords =>
      '您的数据已删除。由于您在某个活动团队中创建的记录仍关联此账号，您的账号会保留。';

  @override
  String timeThereAndHere(String time, String place, String localTime) {
    return '$place $time · 本地 $localTime';
  }

  @override
  String get prayerTimesEnded => '您的祷告时间已结束';

  @override
  String get signUpForMore => '报名更多祷告时间';

  @override
  String get leaveThisCampaign => '离开此活动';

  @override
  String renewTitle(String name) {
    return '继续为 $name 祷告吗？';
  }

  @override
  String get renewBody => '您的祷告时间已结束。报名更多祷告时间以继续祷告，或离开此活动。您的祷告记录会保留在往期活动中。';

  @override
  String get renewNotificationBody => '您的祷告时间已结束。报名更多，或离开此活动。';

  @override
  String leftCampaign(String name) {
    return '您已离开 $name。';
  }

  @override
  String get switchCampaign => '选择要为哪个活动祷告';

  @override
  String sharePromptBody(String name) {
    return '感谢您为 $name 祷告。还有谁可以和您一起祷告？邀请他们加入吧。';
  }

  @override
  String get statsTitle => '祷告进展';

  @override
  String get statsPeople => '承诺祷告的人数';

  @override
  String get statsSignedUpTotal => '开始以来的报名人数';

  @override
  String get statsCommitments => '祷告时间';

  @override
  String get statsPrayers => '祷告次数';

  @override
  String get statsMinutes => '祷告时长';

  @override
  String get statsTimeCommitted => '承诺时间';

  @override
  String get statsGroupPrayers => '小组祷告';

  @override
  String get statsPrayingNow => '正在祷告';

  @override
  String get storyTitle => '分享见证或反馈';

  @override
  String storyIntro(String site) {
    return '神应允了您的祷告，或者有什么事想分享？请告诉 $site 背后的团队。';
  }

  @override
  String get storyLabel => '您的见证';

  @override
  String get storyPermissions => '您的见证可以怎样使用？';

  @override
  String get storyMayPublish => '本活动可以发布这个见证';

  @override
  String get storyMayPlatform => 'Prayer.Tools 可以在宣传中使用这个见证';

  @override
  String get storyNameChoice => '如果分享出去';

  @override
  String get storyKeepAnonymous => '请匿名';

  @override
  String get storyUseName => '使用我的名字';

  @override
  String get storySend => '发送见证';

  @override
  String get storyDone => '感谢您分享见证！';

  @override
  String contactIntro(String site) {
    return '写信给 $site 背后的团队，他们会通过电子邮件回复您。';
  }

  @override
  String get contactMessage => '留言内容';

  @override
  String get contactSend => '发送留言';

  @override
  String get contactDone => '谢谢！您的留言已发送，团队会通过电子邮件回复您。';

  @override
  String get signupContactInfo => '联系方式';

  @override
  String get signupFirstName => '名字';

  @override
  String get signupWithApple => '用 Apple 报名';

  @override
  String get signupWithGoogle => '用 Google 报名';

  @override
  String get signupConsentTitle => '保持联系（选填）';

  @override
  String consentSiteUpdates(String site) {
    return '给我发送 $site 的最新消息';
  }

  @override
  String get consentPlatformNews =>
      '接收Prayer.Tools的最新消息，还有偶尔来自GospelAmbition.org的消息推送';

  @override
  String get requiredQuestions => '请回答必填问题。';

  @override
  String get questionRequired => '必填';

  @override
  String get chooseOption => '请选择…';

  @override
  String get optionalHint => '选填';

  @override
  String get commitmentTitle => '祷告承诺';

  @override
  String get whenWillYouPray => '您什么时候祷告？';

  @override
  String get howLongWillYouPray => '您要祷告多久？';

  @override
  String get howOften => '多久一次？';

  @override
  String get dailyOption => '每天';

  @override
  String get datesOption => '选择日期和时间';

  @override
  String stepOf(String step, String total) {
    return '第 $step 步，共 $total 步';
  }

  @override
  String get pickSlots => '在祷告日历上选择具体日期';

  @override
  String get pickTime => '时间';

  @override
  String get pickDate => '日期';

  @override
  String get timeOfDay => '时段';

  @override
  String get overnight => '凌晨';

  @override
  String get morning => '上午';

  @override
  String get afternoon => '下午';

  @override
  String get evening => '晚上';

  @override
  String get slotOpen => '需要有人';

  @override
  String get slotCovered => '已覆盖';

  @override
  String get slotSelected => '您的选择';

  @override
  String get slotCountKey => '已报名人数';

  @override
  String get noUpcomingTimes => '暂无即将到来的祷告时间。';

  @override
  String get pickedTimes => '您在日历上选择的时间';

  @override
  String get prayerSchedule => '您的祷告时间表';

  @override
  String timesShownIn(String tz) {
    return '时间按 $tz 显示';
  }

  @override
  String peopleInSlot(String n) {
    return '$n 人在祷告';
  }

  @override
  String get todayLabel => '今天';

  @override
  String get statsTab => '统计';

  @override
  String get seeTheStats => '查看统计';

  @override
  String get shareYourStory => '分享你的故事';

  @override
  String reportSignedInEmail(String email) {
    return '如需回复，我们会写信到 $email。';
  }

  @override
  String get reportConfidential =>
      '只有 Prayer.Tools 团队能看到你的举报和邮箱地址，活动组织者看不到。如果我们将举报用于其他用途，会先移除你的个人信息。';

  @override
  String get signUpWithEmail => '用邮箱注册';

  @override
  String get signupStepBody => '注册后，你的活动会保留在每部手机上，并能收到团队的消息。你也可以跳过此步。';

  @override
  String get campaignUnsubscribed => '已退订';

  @override
  String get rejoinCampaign => '重新开始';

  @override
  String get prayerTimePaused => '已暂停';

  @override
  String get pausePrayerTime => '暂停这个祷告时间';

  @override
  String get resumePrayerTime => '恢复这个祷告时间';

  @override
  String get stopPrayerTime => '结束这个祷告时间';

  @override
  String get prayerTimePausedNote => '已暂停：在您恢复之前，这部手机和电子邮件都不会发送提醒。';

  @override
  String get phoneRemindersOn => '这部手机上的提醒：开';

  @override
  String get phoneRemindersOff => '这部手机上的提醒：关';

  @override
  String get emailRemindersOn => '电子邮件提醒：开';

  @override
  String get emailRemindersOff => '电子邮件提醒：关';

  @override
  String get changeNotifications => '更改通知';

  @override
  String get appNotificationsOff => '此应用中的通知已关闭，因此不会显示您的祷告提醒。';

  @override
  String get turnOn => '开启';

  @override
  String get notificationsOnThisPhone => '这部手机上的通知';

  @override
  String get prayerRemindersOnThisPhone => '祷告提醒和消息';

  @override
  String get prayerRemindersOnThisPhoneHelp =>
      '在您的祷告时间提醒您，并接收您关注的活动发来的消息。如只想停止某个祷告时间的提醒，请暂停它。';

  @override
  String get campaignEmailsHeading => '哪些活动给您发电子邮件';

  @override
  String get campaignEmailsAll => '所有活动';

  @override
  String get campaignEmailsNone => '关注活动后，您可以在这里选择它是否给您发电子邮件。';

  @override
  String get campaignEmailsAddEmail => '用您的电子邮件地址登录，也通过电子邮件接收祷告提醒。';

  @override
  String get addToCalendar => '添加到日历';

  @override
  String get calendarUnavailable => '无法打开你的日历。';

  @override
  String get nameSaved => '你的名字已保存。';

  @override
  String get changeEmail => '更改邮箱';

  @override
  String get newEmailAddress => '新邮箱地址';

  @override
  String changeEmailConfirmFirst(String email) {
    return '请先确认是你本人：输入我们发送到 $email 的 6 位验证码。';
  }

  @override
  String emailChanged(String email) {
    return '你的邮箱现在是 $email。';
  }

  @override
  String get accountEmailInAdmin => '此账号的邮箱需在管理应用中更改。';

  @override
  String get openMyPrayerOnWeb => '在网页上打开“我的祷告”';

  @override
  String get couldNotSend => '无法发送。请稍后再试。';

  @override
  String get couldNotSendOffline => '无法发送。请检查网络连接后重试。';

  @override
  String get couldNotLoadTimes => '无法加载祷告时间。请检查网络连接后重试。';

  @override
  String get signedUpTitle => '您已报名成功';

  @override
  String get signedUpThanks => '感谢您与我们一起祷告！';

  @override
  String calendarFromPrayerTimes(String screen) {
    return '要将日期添加到日历，请在“$screen”中打开它。';
  }
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppStringsZhHant extends AppStringsZh {
  AppStringsZhHant() : super('zh_Hant');

  @override
  String get appName => 'Prayer.Tools';

  @override
  String get home => '首頁';

  @override
  String get pray => '禱告';

  @override
  String get campaigns => '禱告活動';

  @override
  String nCampaigns(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個禱告活動',
      one: '1 個禱告活動',
      zero: '沒有禱告活動',
    );
    return '$_temp0';
  }

  @override
  String get searchCampaigns => '搜尋禱告活動';

  @override
  String get prayerTimes => '禱告時間';

  @override
  String get yourPrayerTimes => '您的禱告時間';

  @override
  String get settings => '設定';

  @override
  String get accountSection => '帳號';

  @override
  String get signInIntro => '登入後，您的禱告活動和禱告內容會出現在每支手機上，也會出現在 prayer.tools 上。';

  @override
  String get signInWithGoogle => '使用 Google 帳戶登入';

  @override
  String get signInWithApple => '使用 Apple 登入';

  @override
  String get signInWithEmail => '使用電子郵件登入';

  @override
  String get signIn => '登入';

  @override
  String get emailAddress => '電子郵件地址';

  @override
  String get emailSendCode => '傳送驗證碼';

  @override
  String emailCodeSent(String email) {
    return '我們已將 6 位數驗證碼傳送至 $email，請在此輸入。';
  }

  @override
  String get emailCodeLabel => '6 位數驗證碼';

  @override
  String get emailCodeWrong => '驗證碼不正確或已過期。請檢查，或重新取得。';

  @override
  String get emailCodeTooMany => '嘗試次數過多。請稍後再試。';

  @override
  String emailCodeTooManyWait(String wait) {
    return '嘗試次數過多。請在 $wait後再試。';
  }

  @override
  String get emailResendCode => '重新傳送驗證碼';

  @override
  String emailResendCodeIn(String time) {
    return '重新傳送驗證碼 ($time)';
  }

  @override
  String get emailUseAnother => '使用其他電子郵件';

  @override
  String get signInNamedNote => '您關注的禱告活動將能看到您的名字和電子郵件。';

  @override
  String signedInAs(String email) {
    return '已登入為 $email';
  }

  @override
  String get signInFailed => '登入未成功。請再試一次。';

  @override
  String get signInOffline => '無法登入。請檢查網路連線後再試一次。';

  @override
  String get signInConfirmOnWeb =>
      '此帳戶需要先在網站上確認。請在網站上使用同一個 Google 或 Apple 帳號登入，然後在這裡再試一次。';

  @override
  String get combinedTimesIntro =>
      '你在網站上為一個逐日禱告的活動設過另一個禱告時間。這個活動每人只有一個禱告時間，所以我們保留了你進度更前面的那個。';

  @override
  String combinedTimeLine(String campaign, String time) {
    return '$campaign：你現在的禱告時間是 $time';
  }

  @override
  String get combinedTimesChange => '更改時間';

  @override
  String get openWebsite => '開啟網站';

  @override
  String get language => '語言';

  @override
  String get retry => '重試';

  @override
  String get couldNotLoadCampaignsMessage => '無法載入禱告活動。';

  @override
  String get selectCampaign => '選擇一個禱告活動';

  @override
  String get deselect => '取消選擇';

  @override
  String get campaign => '禱告活動';

  @override
  String get couldNotLoadCampaignDetailsMessage => '無法載入禱告活動的詳細資料。';

  @override
  String get share => '分享';

  @override
  String get search => '搜尋';

  @override
  String get appearance => '外觀';

  @override
  String get themeSystem => '跟隨系統';

  @override
  String get themeLight => '淺色';

  @override
  String get themeDark => '深色';

  @override
  String get campaignsTab => '活動';

  @override
  String get pauseAndPray => '停下來禱告';

  @override
  String get select => '選擇';

  @override
  String get selected => '已選擇';

  @override
  String get yes => '是';

  @override
  String get no => '否';

  @override
  String get partial => '部分';

  @override
  String get status => '狀態';

  @override
  String get amen => '阿們';

  @override
  String get timerStart => '開始禱告計時器';

  @override
  String get timerPause => '暫停禱告計時器';

  @override
  String get timerRestart => '重新開始禱告計時器';

  @override
  String get timerLength => '選擇禱告時長';

  @override
  String get timerDone => '完成';

  @override
  String timerMin(int n) {
    return '$n 分鐘';
  }

  @override
  String get timerSound => '時間到時發出聲音';

  @override
  String get timerNotificationBody => '你的禱告時間到了。';

  @override
  String get groupQuestion => '和小組一起禱告嗎？';

  @override
  String get groupTellUs => '請告訴我們有多少人';

  @override
  String get groupCount => '有多少人一起禱告（包括您自己）？';

  @override
  String get groupSubmit => '送出';

  @override
  String get groupThanks => '謝謝！您小組的禱告已記錄。';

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

    return '請輸入 $minString 到 $maxString 之間的數字。';
  }

  @override
  String get noCampaignSelected => '選擇一個禱告活動，開始禱告。';

  @override
  String get couldNotLoadPrayerContent => '無法載入禱告內容。';

  @override
  String get noPrayerContentAvailable => '這一天沒有禱告內容。';

  @override
  String get prayerThankYouTitle => '感謝您的禱告';

  @override
  String get prayedToday => '今天已禱告';

  @override
  String get pictureCreditLabel => '圖片來源';

  @override
  String get clearSearchLabel => '清除搜尋';

  @override
  String get forwardLabel => '前進';

  @override
  String get prayerRecordedAnnouncement => '已記錄禱告';

  @override
  String prayingWithYou(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 人正在禱告',
    );
    return '$_temp0';
  }

  @override
  String get newPrayerTime => '新的禱告時間';

  @override
  String get editPrayerTime => '編輯禱告時間';

  @override
  String signUpToPray(String name) {
    return '您什麼時候為 $name 禱告？';
  }

  @override
  String prayerTimeNumber(int n) {
    return '禱告時間 $n';
  }

  @override
  String get addAnotherTime => '新增另一個時間';

  @override
  String get removeThisTime => '移除這個時間';

  @override
  String get timezone => '時區';

  @override
  String get save => '儲存';

  @override
  String get time => '時間';

  @override
  String get daysOfWeek => '星期幾';

  @override
  String get everyDay => '每天';

  @override
  String get noDaysSelected => '未選擇日子';

  @override
  String get changeNotSaved => '有一項變更無法儲存到 Prayer.Tools，因此已復原。';

  @override
  String get prayerTimeNotSavedEnded => '此禱告活動已結束，因此未儲存禱告時間。';

  @override
  String get prayerTimeNotSavedLimit => '每個禱告活動最多可有 24 個禱告時間，因此未儲存這個時間。';

  @override
  String get prayerTimeLimitReached => '此禱告活動已有 24 個禱告時間，已達上限。';

  @override
  String get prayerTimeSaved => '禱告時間已儲存。';

  @override
  String monthlyOnDay(int day) {
    String _temp0 = intl.Intl.pluralLogic(
      day,
      locale: localeName,
      other: '每月 $day 日',
      one: '每月 1 日',
    );
    return '$_temp0';
  }

  @override
  String monthlyOnWeekday(String weekday) {
    return '每月第一個$weekday';
  }

  @override
  String get onChosenDates => '在選定的日期';

  @override
  String get dayOfMonth => '每月幾號';

  @override
  String get prayerLength => '時長';

  @override
  String minutesLabel(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes 分鐘',
      one: '1 分鐘',
    );
    return '$_temp0';
  }

  @override
  String get reminderNotificationTitle => '禱告時間到了';

  @override
  String get reminderNotificationBody => '開啟 Prayer.Tools，開始今天的禱告。';

  @override
  String get notifications => '通知';

  @override
  String get notificationsDisabledStatus => '通知已關閉，因此不會顯示您的禱告提醒。';

  @override
  String get notificationsHowToEnable => '點選下方開啟設定，然後允許 Prayer.Tools 傳送通知。';

  @override
  String get exactAlarmsDisabledStatus =>
      'Prayer.Tools 未獲准使用精確鬧鐘，因此您的禱告提醒可能會晚幾分鐘。';

  @override
  String get allowExactAlarms => '允許精確鬧鐘';

  @override
  String get exactAlarmsPromptBody => '為了讓禱告提醒準時送達，請允許 Prayer.Tools 使用精確鬧鐘。';

  @override
  String get allow => '允許';

  @override
  String get notNow => '以後再說';

  @override
  String get enableNotifications => '開啟通知';

  @override
  String get openSettings => '開啟設定';

  @override
  String get wizardWelcomeTitle => '歡迎使用 Prayer.Tools';

  @override
  String get wizardWelcomeBody =>
      'Prayer.Tools 幫助您參與為各地和各族群代禱的禱告活動。我們會幫您選擇一個禱告活動和禱告時間。';

  @override
  String get wizardGetStarted => '開始';

  @override
  String get wizardChooseCampaignTitle => '選擇一個禱告活動';

  @override
  String wizardConfirmCampaignTitle(String name) {
    return '為 $name 禱告？';
  }

  @override
  String get wizardConfirmCampaignBody =>
      '我們會為您顯示此禱告活動的禱告內容。接下來，請選擇您什麼時候禱告。之後可以隨時更改。';

  @override
  String get wizardPrayerTimeTitle => '選擇禱告時間';

  @override
  String wizardPrayerTimeBody(String name) {
    return '您什麼時候為 $name 禱告？我們可以在這支手機上提醒您。';
  }

  @override
  String get back => '返回';

  @override
  String get continueLabel => '繼續';

  @override
  String get skip => '略過';

  @override
  String get enableNotificationsPromptBody => '開啟通知，也能在手機上收到這些消息。';

  @override
  String get enableNotificationsButton => '開啟通知';

  @override
  String get signUp => '報名';

  @override
  String shareMessage(String name) {
    return '和我一起為 $name 禱告。下載 Prayer.Tools App：';
  }

  @override
  String get shareLink => '分享連結';

  @override
  String scanToPray(String name) {
    return '掃描下載 App，為 $name 禱告';
  }

  @override
  String appVersion(String version) {
    return '版本 $version';
  }

  @override
  String get previousDay => '前一天';

  @override
  String get nextDay => '後一天';

  @override
  String get pressBackAgainToExit => '再按一次返回鍵即可離開';

  @override
  String get cancel => '取消';

  @override
  String get chooseCampaign => '選擇一個禱告活動';

  @override
  String get addAnotherCampaign => '新增另一個禱告活動';

  @override
  String get moreActions => '更多動作';

  @override
  String campaignEndedTitle(String name) {
    return '$name 已結束';
  }

  @override
  String get campaignEndedThanks => '感謝您的禱告。您為此禱告活動獻上的每一個禱告，神都垂聽了。';

  @override
  String prayersCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次禱告',
      one: '1 次禱告',
    );
    return '$_temp0';
  }

  @override
  String get seeHowItWent => '查看活動成果';

  @override
  String get clearFromHome => '從首頁移除';

  @override
  String get pastCampaigns => '過去的禱告活動';

  @override
  String get noPastCampaigns => '您參與禱告的活動結束後，或您離開活動後，會列在這裡。';

  @override
  String get showAsGrid => '以格狀顯示';

  @override
  String get showAsCarousel => '以輪播顯示';

  @override
  String removeCampaignTitle(String name) {
    return '停止為 $name 禱告？';
  }

  @override
  String get removeCampaignBody => '它會從您的首頁移除。您可以隨時再次新增。';

  @override
  String lastPrayerTimeIntro(String name) {
    return '這是您為 $name 設定的最後一個禱告時間。';
  }

  @override
  String removeCampaignPrayerTimes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '它的 $count 個禱告時間將被刪除。',
      one: '它的禱告時間將被刪除。',
    );
    return '$_temp0';
  }

  @override
  String get stopPraying => '停止禱告';

  @override
  String get noPrayerTimesYet => '還沒有禱告時間';

  @override
  String get reminderCampaign => '禱告活動';

  @override
  String get sortEarliestFirst => '最早的在前';

  @override
  String get sortByCampaign => '依禱告活動';

  @override
  String get noCampaignsForPrayerTime => '選擇一個禱告活動，報名禱告時間。';

  @override
  String reminderNotificationBodyForGroup(String name) {
    return '開啟 Prayer.Tools，為 $name 禱告。';
  }

  @override
  String prayForNextGroup(String name) {
    return '為 $name 禱告';
  }

  @override
  String get map => '地圖';

  @override
  String get filters => '篩選';

  @override
  String get allLanguages => '所有語言';

  @override
  String get allStatuses => '所有狀態';

  @override
  String nSelected(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已選擇 $count 項',
      one: '已選擇 1 項',
      zero: '未選擇',
    );
    return '$_temp0';
  }

  @override
  String get clear => '清除';

  @override
  String get done => '完成';

  @override
  String get clearFilters => '清除篩選';

  @override
  String get chooseDay => '選擇一天';

  @override
  String dayNumber(int day) {
    return '第 $day 天';
  }

  @override
  String dayOfTotal(int day, int total) {
    return '第 $day 天，共 $total 天';
  }

  @override
  String dayLocked(int day) {
    return '第 $day 天，尚未開放';
  }

  @override
  String dayPrayed(int day) {
    return '第 $day 天，已禱告';
  }

  @override
  String get startsTomorrow => '明天開始';

  @override
  String startsInDays(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days 天後開始',
    );
    return '$_temp0';
  }

  @override
  String get campaignNotStartedTitle => '此禱告活動尚未開始';

  @override
  String campaignNotStartedTomorrow(String date) {
    return '此禱告活動將於 $date 開始，就在明天。第一篇禱告內容會在那天出現在這裡。';
  }

  @override
  String campaignNotStartedBody(String date, num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '還有 $days 天',
    );
    return '此禱告活動將於 $date 開始，$_temp0。第一篇禱告內容會在那天出現在這裡。';
  }

  @override
  String get campaignNotStartedBodyUndated => '第一篇禱告內容會在活動開始當天出現在這裡。';

  @override
  String get seeCampaignDetails => '查看禱告活動';

  @override
  String campaignEndedNote(String date) {
    return '此禱告活動已於 $date 結束。您仍可以閱讀其中的禱告內容。';
  }

  @override
  String get campaignEndedNoteUndated => '此禱告活動已結束。您仍可以閱讀其中的禱告內容。';

  @override
  String get campaignFinishedNote => '您已完成此禱告活動每一天的禱告，可以在這裡再次閱讀。';

  @override
  String get details => '詳細資料';

  @override
  String get landingTab => '活動';

  @override
  String get aboutTab => '關於';

  @override
  String get campaignType => '類型';

  @override
  String get allTypes => '所有類型';

  @override
  String get templateRamadan => '齋月';

  @override
  String get templateCrisis => '危機';

  @override
  String get templateOngoing => '長期';

  @override
  String get templateOther => '其他';

  @override
  String get stateUpcoming => '即將開始';

  @override
  String get stateActive => '進行中';

  @override
  String get stateEnded => '已結束';

  @override
  String get campaignFinished => '已完成';

  @override
  String get campaignUnavailable => '已無法使用';

  @override
  String get removeCampaign => '移除';

  @override
  String get prayerLanguage => '語言';

  @override
  String get prayerLanguageHint => 'App 及其禱告內容所使用的語言。您為某個禱告活動單獨設定的語言會保持不變。';

  @override
  String get sameAsApp => '與 App 相同';

  @override
  String get sortBy => '排序方式';

  @override
  String get sortStartingSoonest => '最快開始';

  @override
  String get sortFurthestFromGoal => '距離目標最遠';

  @override
  String get sortAlphabetical => '依名稱';

  @override
  String startsOn(String date) {
    return '$date 開始';
  }

  @override
  String endedOn(String date) {
    return '已於 $date 結束';
  }

  @override
  String liveUntil(String date) {
    return '進行中 · 至 $date';
  }

  @override
  String get liveNow => '進行中';

  @override
  String get startAnyDay => '隨時可以開始';

  @override
  String progressPeople(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n 人承諾禱告',
      one: '$n 人承諾禱告',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleUpcoming(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n 人已報名',
      one: '$n 人已報名',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleEnded(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n 人參與禱告',
      one: '$n 人參與禱告',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleTarget(String n, String target) {
    return '$n／$target 人承諾禱告';
  }

  @override
  String progressPeopleTargetUpcoming(String n, String target) {
    return '$n／$target 人已報名';
  }

  @override
  String progressPeopleTargetEnded(String n, String target) {
    return '$n／$target 人參與禱告';
  }

  @override
  String progressPrayerTime(String minutes, String target) {
    return '每天禱告 $minutes（目標 $target）';
  }

  @override
  String progressCoverage(String percent) {
    return '$percent% 的時間已有禱告覆蓋';
  }

  @override
  String weekNumber(String n) {
    return '第 $n 週';
  }

  @override
  String weekOfTotal(String n, String total) {
    return '第 $n 週，共 $total 週';
  }

  @override
  String monthNumber(String n) {
    return '第 $n 個月';
  }

  @override
  String monthOfTotal(String n, String total) {
    return '第 $n 個月，共 $total 個月';
  }

  @override
  String daysLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '剩餘 $n 天',
      one: '剩餘 $n 天',
    );
    return '$_temp0';
  }

  @override
  String weeksLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '剩餘 $n 週',
      one: '剩餘 $n 週',
    );
    return '$_temp0';
  }

  @override
  String monthsLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '剩餘 $n 個月',
      one: '剩餘 $n 個月',
    );
    return '$_temp0';
  }

  @override
  String get lastDay => '最後一天';

  @override
  String get lastWeek => '最後一週';

  @override
  String get lastMonth => '最後一個月';

  @override
  String sinceDate(String date) {
    return '自 $date 起';
  }

  @override
  String peoplePrayingNow(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n 人正在禱告',
      one: '$n 人正在禱告',
    );
    return '$_temp0';
  }

  @override
  String get landingGoalTitle => '我們的進度';

  @override
  String get landingWhyTitle => '我們為何禱告';

  @override
  String get landingAboutTitle => '關於此禱告活動';

  @override
  String get landingAboutTitleRamadan => '關於齋月';

  @override
  String get landingStoriesTitle => '見證分享';

  @override
  String get landingHowTitle => '如何運作';

  @override
  String get landingSignupTitle => '報名禱告';

  @override
  String get landingSignupIntro => '選擇一個禱告時間，並接收提醒。';

  @override
  String get landingTodayTitle => '今日禱告';

  @override
  String get continuePraying => '繼續閱讀並禱告';

  @override
  String get landingShareTitle => '邀請他人一起禱告';

  @override
  String get landingShareBody => '朋友們一起禱告，禱告就會不斷擴展。把這個禱告活動分享給願意和您一起禱告的人。';

  @override
  String get landingContactTitle => '聯絡我們';

  @override
  String get landingContactBody => '對此禱告活動有疑問，或在禱告指引中發現錯字嗎？請傳訊息給我們。';

  @override
  String get landingSideNow => '同時進行中';

  @override
  String get landingSideSoon => '即將開始';

  @override
  String get storyAnonymous => '匿名';

  @override
  String signedUpSince(num count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '自 $date 起已有 $count 人報名',
      one: '自 $date 起已有 1 人報名',
    );
    return '$_temp0';
  }

  @override
  String get aboutTogetherTitle => '我們為何一起禱告';

  @override
  String get aboutPrayerToolsTitle => '為什麼是 Prayer.Tools';

  @override
  String get aboutPrayerToolsBody =>
      'Prayer.Tools 的存在是為了透過禱告造就門徒。禱告改變我們所代禱的人和地方，也在我們禱告時改變我們自己。我們建立禱告活動，好讓每一位心中記掛某個族群、地方或事件的人，都能召聚別人一起禱告，並幫助他們以合乎聖經又有策略的方式禱告。\n\nPrayer.Tools 對每個禱告活動都是免費的。它靠著天國的經濟運作：有人擺上時間、技能和金錢，讓別人可以白白使用這些工具，正如我們白白地得來（馬太福音10章8節）。如果這些工具幫助您禱告，您也可以藉著奉獻參與其中。';

  @override
  String get betweenThanks => '感謝您的禱告';

  @override
  String get betweenEnded => '此禱告活動已結束。';

  @override
  String get betweenCtaDefault => '繼續';

  @override
  String betweenKeepPraying(String campaign) {
    return '繼續與 $campaign 一起禱告';
  }

  @override
  String betweenStillPraying(String campaign) {
    return '您仍在與 $campaign 一起禱告。';
  }

  @override
  String get betweenGuide => '閱讀禱告指引';

  @override
  String get betweenResults => '最終結果';

  @override
  String betweenAgainTitle(String campaign) {
    return '$campaign 再次舉辦';
  }

  @override
  String get betweenNotifyTitle => '此禱告活動再次舉辦時通知我';

  @override
  String get betweenNotifyButton => '通知我';

  @override
  String get notifyAsked => '活動再次舉行時，我們會向這支手機傳送通知。';

  @override
  String get notifyAskedEmail => '活動再次舉行時，我們會向您傳送通知和電子郵件。';

  @override
  String get notifyAddEmail => '也用電子郵件通知我';

  @override
  String notifyEmailNote(String email, String site) {
    return '我們也會寄信到 $email，$site 也可能向您傳送最新消息。';
  }

  @override
  String notifyEmailIntro(String site) {
    return '這個活動再次舉行時，我們會寄信通知您，$site 也可能向您傳送最新消息。您也會用此電子郵件登入，以保留您的活動和禱告紀錄。';
  }

  @override
  String get notifyOffline => '無法送出您的請求。請檢查網路連線後再試一次。';

  @override
  String get notifyFailed => '無法送出您的請求。請稍後再試。';

  @override
  String get openCampaign => '了解更多';

  @override
  String get feedback => '意見回饋';

  @override
  String get sendFeedback => '傳送意見回饋';

  @override
  String get feedbackIntro => '發現了問題，或有什麼想法？請告訴 Prayer.Tools 團隊。';

  @override
  String get feedbackProblem => '問題';

  @override
  String get feedbackIdea => '想法';

  @override
  String get feedbackProblemLabel => '出了什麼問題？';

  @override
  String get feedbackIdeaLabel => '您有什麼想法？';

  @override
  String get feedbackYourName => '您的名字';

  @override
  String get feedbackYourEmail => '您的電子郵件（選填）';

  @override
  String get feedbackEmailHint => '方便我們回覆您';

  @override
  String get feedbackSend => '送出';

  @override
  String get feedbackScreenshot => '此畫面的螢幕截圖';

  @override
  String get feedbackIncludeScreenshot => '附上螢幕截圖';

  @override
  String get feedbackScreenshotHint => '您剛才所在的畫面';

  @override
  String get feedbackDetailsIncluded => '您的 App 版本、裝置型號和剛才所在的畫面會一併送出，幫助我們查明問題。';

  @override
  String get feedbackSent => '謝謝！您的意見回饋已送出。';

  @override
  String get feedbackOffline => '無法送出您的意見回饋。請檢查網路連線後再試一次。';

  @override
  String get feedbackTooMany => '您在短時間內送出了多則回饋。請一分鐘後再試。';

  @override
  String get feedbackInvalidEmail => '請檢查您的電子郵件地址。';

  @override
  String get feedbackFailed => '無法送出您的意見回饋。請稍後再試。';

  @override
  String prayedMinutes(int minutes) {
    return '$minutes 分鐘';
  }

  @override
  String prayedHours(int hours) {
    return '$hours 小時';
  }

  @override
  String prayedHoursMinutes(int hours, int minutes) {
    return '$hours 小時 $minutes 分鐘';
  }

  @override
  String get landingHowStep1 => '報名禱告';

  @override
  String get landingHowStep2 => '接收提醒';

  @override
  String get landingHowStep3 => '花時間禱告';

  @override
  String get landingHowStep4 => '在禱告中遇見神';

  @override
  String get reportCampaign => '檢舉此禱告活動';

  @override
  String reportIntro(String name) {
    return '告訴 Prayer.Tools 團隊 $name 有什麼問題。他們會進行了解。';
  }

  @override
  String get reportReason => '你為什麼檢舉它？';

  @override
  String get reportNotPrayer => '不是真正的禱告活動';

  @override
  String get reportHarmful => '冒犯性或有害的內容';

  @override
  String get reportSpam => '垃圾訊息或詐騙';

  @override
  String get reportOther => '其他';

  @override
  String get reportNote => '還有什麼需要讓我們知道的嗎？（選填）';

  @override
  String get reportNoteRequired => '有什麼問題？';

  @override
  String get reportSend => '送出檢舉';

  @override
  String get reportSent => '謝謝。您的檢舉已送出。';

  @override
  String get reportOffline => '無法送出您的檢舉。請檢查網路連線後再試一次。';

  @override
  String get reportFailed => '無法送出您的檢舉。請稍後再試。';

  @override
  String get giveToPrayerTools => '奉獻支持 Prayer.Tools';

  @override
  String get privacyPolicy => '隱私權政策';

  @override
  String get couldNotOpenLink => '無法開啟頁面。請檢查網路連線後再試一次。';

  @override
  String get signOut => '登出';

  @override
  String signOutConfirm(String email) {
    return '要登出 $email 嗎？\n\n您的禱告活動、禱告時間和禱告紀錄都會保留在您的帳號中。這支手機會從頭開始，提醒也會停止，直到您再次登入。';
  }

  @override
  String get signOutOffline => '無法登出。請檢查網路連線後再試一次，以免遺失尚未送出的內容。';

  @override
  String get signOutFailed => '無法登出。請稍後再試。';

  @override
  String get downloadMyData => '下載我的資料';

  @override
  String get downloadMyDataFailed => '無法下載你的資料。請檢查網路連線後重試。';

  @override
  String get deleteMyAccount => '刪除我的帳戶';

  @override
  String get deleteAccountConfirmTitle => '刪除你的帳戶？';

  @override
  String get deleteAccountConfirmBody =>
      '這將從每個活動中刪除你的姓名、電子郵件和提醒。你已做的禱告仍會計入每個活動的總數，但不再與你關聯。此操作無法復原。';

  @override
  String deleteAccountKeepsChampion(String sites) {
    return '你的帳戶會保留，因為你是 $sites 的活動負責人。';
  }

  @override
  String get deleteAccountKeepsAdmin => '你的帳戶會保留，因為你也用它登入 Prayer.Tools 管理應用程式。';

  @override
  String get deleteAccountFailed => '無法刪除你的帳戶。請檢查網路連線後重試。';

  @override
  String get accountDeleted => '您的資料已刪除。';

  @override
  String get accountDeletedKeptOperator =>
      '您的資料已刪除。由於您是 Prayer.Tools 營運人員，您的帳號會保留。';

  @override
  String get accountDeletedKeptTeam =>
      '您的資料已刪除。由於您是某個禱告活動團隊的成員，您的帳號會保留。您可以在管理後台的帳號頁面刪除它。';

  @override
  String get accountDeletedKeptAdminSignIn =>
      '您的資料已刪除。由於您使用密碼或 Apple 以此帳號登入管理後台，您的帳號會保留。您可以在管理後台的帳號頁面刪除它。';

  @override
  String get accountDeletedKeptRecords =>
      '您的資料已刪除。由於您在禱告活動團隊中建立的紀錄仍與此帳號相關，您的帳號會保留。';

  @override
  String timeThereAndHere(String time, String place, String localTime) {
    return '$place $time · 本地 $localTime';
  }

  @override
  String get prayerTimesEnded => '您的禱告時間已結束';

  @override
  String get signUpForMore => '報名更多禱告時間';

  @override
  String get leaveThisCampaign => '離開此禱告活動';

  @override
  String renewTitle(String name) {
    return '要繼續為 $name 禱告嗎？';
  }

  @override
  String get renewBody =>
      '您的禱告時間已結束。報名更多禱告時間以繼續禱告，或離開此禱告活動。您的禱告紀錄會保留在過去的禱告活動中。';

  @override
  String get renewNotificationBody => '您的禱告時間已結束。報名更多，或離開此禱告活動。';

  @override
  String leftCampaign(String name) {
    return '您已離開 $name。';
  }

  @override
  String get switchCampaign => '選擇要為哪個禱告活動禱告';

  @override
  String sharePromptBody(String name) {
    return '感謝您為 $name 禱告。還有誰可以和您一起禱告？邀請他們加入吧。';
  }

  @override
  String get statsTitle => '目前的禱告';

  @override
  String get statsPeople => '承諾禱告的人數';

  @override
  String get statsSignedUpTotal => '開始以來的報名人數';

  @override
  String get statsCommitments => '禱告時間';

  @override
  String get statsPrayers => '禱告次數';

  @override
  String get statsMinutes => '禱告時間總計';

  @override
  String get statsTimeCommitted => '承諾時間';

  @override
  String get statsGroupPrayers => '小組禱告';

  @override
  String get statsPrayingNow => '正在禱告';

  @override
  String get storyTitle => '分享見證或回饋';

  @override
  String storyIntro(String site) {
    return '神回應了禱告，或有什麼事想分享嗎？請告訴 $site 背後的團隊。';
  }

  @override
  String get storyLabel => '您的見證';

  @override
  String get storyPermissions => '您的見證可以如何使用？';

  @override
  String get storyMayPublish => '此禱告活動可以公開這篇見證';

  @override
  String get storyMayPlatform => 'Prayer.Tools 可以在其對外分享中使用這篇見證';

  @override
  String get storyNameChoice => '如果分享出去';

  @override
  String get storyKeepAnonymous => '請匿名';

  @override
  String get storyUseName => '使用我的名字';

  @override
  String get storySend => '送出見證';

  @override
  String get storyDone => '感謝您分享見證！';

  @override
  String contactIntro(String site) {
    return '寫信給 $site 背後的團隊，他們會以電子郵件回覆。';
  }

  @override
  String get contactMessage => '訊息';

  @override
  String get contactSend => '傳送訊息';

  @override
  String get contactDone => '謝謝！您的訊息已送出，團隊會以電子郵件回覆。';

  @override
  String get signupContactInfo => '聯絡方式';

  @override
  String get signupFirstName => '名字';

  @override
  String get signupWithApple => '使用 Apple 報名';

  @override
  String get signupWithGoogle => '使用 Google 報名';

  @override
  String get signupConsentTitle => '保持聯繫（選填）';

  @override
  String consentSiteUpdates(String site) {
    return '寄給我 $site 的最新消息';
  }

  @override
  String get consentPlatformNews =>
      '接收Prayer.Tools的最新消息，還有偶爾來自GospelAmbition.org的消息推送';

  @override
  String get requiredQuestions => '請回答必填問題。';

  @override
  String get questionRequired => '必填';

  @override
  String get chooseOption => '請選擇…';

  @override
  String get optionalHint => '選填';

  @override
  String get commitmentTitle => '禱告承諾';

  @override
  String get whenWillYouPray => '您什麼時候禱告？';

  @override
  String get howLongWillYouPray => '您要禱告多久？';

  @override
  String get howOften => '多久一次？';

  @override
  String get dailyOption => '每天';

  @override
  String get datesOption => '選擇日期和時間';

  @override
  String stepOf(String step, String total) {
    return '第 $step 步，共 $total 步';
  }

  @override
  String get pickSlots => '在禱告日曆上選擇特定日期';

  @override
  String get pickTime => '時間';

  @override
  String get pickDate => '日期';

  @override
  String get timeOfDay => '時段';

  @override
  String get overnight => '凌晨';

  @override
  String get morning => '上午';

  @override
  String get afternoon => '下午';

  @override
  String get evening => '晚上';

  @override
  String get slotOpen => '需要有人';

  @override
  String get slotCovered => '已覆蓋';

  @override
  String get slotSelected => '您的選擇';

  @override
  String get slotCountKey => '已報名人數';

  @override
  String get noUpcomingTimes => '暫無即將到來的禱告時間。';

  @override
  String get pickedTimes => '您在日曆上選擇的時間';

  @override
  String get prayerSchedule => '您的禱告時間表';

  @override
  String timesShownIn(String tz) {
    return '時間以 $tz 顯示';
  }

  @override
  String peopleInSlot(String n) {
    return '$n 人正在禱告';
  }

  @override
  String get todayLabel => '今天';

  @override
  String get statsTab => '統計';

  @override
  String get seeTheStats => '查看統計';

  @override
  String get shareYourStory => '分享你的故事';

  @override
  String reportSignedInEmail(String email) {
    return '如需回覆，我們會寫信到 $email。';
  }

  @override
  String get reportConfidential =>
      '只有 Prayer.Tools 團隊能看到你的檢舉和電子郵件地址，活動主辦者看不到。如果我們將檢舉用於其他用途，會先移除你的個人資料。';

  @override
  String get signUpWithEmail => '用電子郵件註冊';

  @override
  String get signupStepBody => '註冊後，你的活動會保留在每支手機上，並能收到團隊的消息。你也可以略過此步驟。';

  @override
  String get campaignUnsubscribed => '已取消訂閱';

  @override
  String get rejoinCampaign => '重新開始';

  @override
  String get prayerTimePaused => '已暫停';

  @override
  String get pausePrayerTime => '暫停這個禱告時間';

  @override
  String get resumePrayerTime => '恢復這個禱告時間';

  @override
  String get stopPrayerTime => '結束這個禱告時間';

  @override
  String get prayerTimePausedNote => '已暫停：在您恢復之前，這支手機和電子郵件都不會發送提醒。';

  @override
  String get phoneRemindersOn => '這支手機上的提醒：開';

  @override
  String get phoneRemindersOff => '這支手機上的提醒：關';

  @override
  String get emailRemindersOn => '電子郵件提醒：開';

  @override
  String get emailRemindersOff => '電子郵件提醒：關';

  @override
  String get changeNotifications => '更改通知';

  @override
  String get appNotificationsOff => '此應用程式中的通知已關閉，因此不會顯示您的禱告提醒。';

  @override
  String get turnOn => '開啟';

  @override
  String get notificationsOnThisPhone => '這支手機上的通知';

  @override
  String get prayerRemindersOnThisPhone => '禱告提醒和訊息';

  @override
  String get prayerRemindersOnThisPhoneHelp =>
      '在您的禱告時間提醒您，並接收您關注的活動傳來的訊息。如只想停止某個禱告時間的提醒，請暫停它。';

  @override
  String get campaignEmailsHeading => '哪些活動寄電子郵件給您';

  @override
  String get campaignEmailsAll => '所有活動';

  @override
  String get campaignEmailsNone => '關注活動後，您可以在這裡選擇它是否寄電子郵件給您。';

  @override
  String get campaignEmailsAddEmail => '用您的電子郵件地址登入，也透過電子郵件接收禱告提醒。';

  @override
  String get addToCalendar => '加入行事曆';

  @override
  String get calendarUnavailable => '無法開啟你的行事曆。';

  @override
  String get nameSaved => '你的名字已儲存。';

  @override
  String get changeEmail => '更改電子郵件';

  @override
  String get newEmailAddress => '新的電子郵件地址';

  @override
  String changeEmailConfirmFirst(String email) {
    return '請先確認是你本人：輸入我們寄到 $email 的 6 位數驗證碼。';
  }

  @override
  String emailChanged(String email) {
    return '你的電子郵件現在是 $email。';
  }

  @override
  String get accountEmailInAdmin => '此帳號的電子郵件需在管理應用程式中變更。';

  @override
  String get openMyPrayerOnWeb => '在網頁上開啟「我的禱告」';

  @override
  String get couldNotSend => '無法傳送。請稍後再試。';

  @override
  String get couldNotSendOffline => '無法傳送。請檢查網路連線後重試。';

  @override
  String get couldNotLoadTimes => '無法載入禱告時間。請檢查網路連線後重試。';

  @override
  String get signedUpTitle => '報名成功！';

  @override
  String get signedUpThanks => '感謝您和我們一起禱告！';

  @override
  String calendarFromPrayerTimes(String screen) {
    return '若要將日期加入行事曆，請在「$screen」中開啟。';
  }
}
