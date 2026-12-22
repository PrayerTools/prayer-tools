// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_strings.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppStringsRu extends AppStrings {
  AppStringsRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'Prayer.Tools';

  @override
  String get home => 'Главная';

  @override
  String get pray => 'Молиться';

  @override
  String get campaigns => 'Кампании';

  @override
  String nCampaigns(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count кампании',
      many: '$count кампаний',
      few: '$count кампании',
      one: '$count кампания',
      zero: 'Нет кампаний',
    );
    return '$_temp0';
  }

  @override
  String get searchCampaigns => 'Поиск кампаний';

  @override
  String get prayerTimes => 'Время молитвы';

  @override
  String get yourPrayerTimes => 'Ваше время молитвы';

  @override
  String get settings => 'Настройки';

  @override
  String get accountSection => 'Аккаунт';

  @override
  String get signInIntro =>
      'Войдите, чтобы ваши кампании и молитвы были на любом телефоне и на prayer.tools.';

  @override
  String get signInWithGoogle => 'Войти через Google';

  @override
  String get signInWithApple => 'Вход с Apple';

  @override
  String get signInWithEmail => 'Войти по эл. почте';

  @override
  String get signIn => 'Войти';

  @override
  String get emailAddress => 'Адрес эл. почты';

  @override
  String get emailSendCode => 'Отправить код';

  @override
  String emailCodeSent(String email) {
    return 'Мы отправили код из 6 цифр на $email. Введите его здесь.';
  }

  @override
  String get emailCodeLabel => 'Код из 6 цифр';

  @override
  String get emailCodeWrong =>
      'Код неверен или устарел. Проверьте его или запросите новый.';

  @override
  String get emailCodeTooMany =>
      'Слишком много попыток. Подождите немного и попробуйте снова.';

  @override
  String emailCodeTooManyWait(String wait) {
    return 'Слишком много попыток. Попробуйте снова через $wait.';
  }

  @override
  String get emailResendCode => 'Отправить новый код';

  @override
  String emailResendCodeIn(String time) {
    return 'Отправить новый код ($time)';
  }

  @override
  String get emailUseAnother => 'Указать другой адрес';

  @override
  String get signInNamedNote =>
      'Кампании, на которые вы подписаны, будут видеть ваше имя и адрес эл. почты.';

  @override
  String signedInAs(String email) {
    return 'Вы вошли как $email';
  }

  @override
  String get signInFailed => 'Не удалось войти. Попробуйте ещё раз.';

  @override
  String get signInOffline =>
      'Не удалось войти. Проверьте подключение и попробуйте ещё раз.';

  @override
  String get signInConfirmOnWeb =>
      'Сначала этот аккаунт нужно подтвердить на сайте. Войдите там с тем же аккаунтом Google или Apple, а затем попробуйте снова здесь.';

  @override
  String get combinedTimesIntro =>
      'На сайте у вас было другое время молитвы для кампании, которую вы проходите день за днём. В ней у каждого одно время молитвы, поэтому мы оставили то, с которым вы продвинулись дальше.';

  @override
  String combinedTimeLine(String campaign, String time) {
    return '$campaign: теперь вы молитесь в $time';
  }

  @override
  String get combinedTimesChange => 'Изменить время';

  @override
  String get openWebsite => 'Открыть сайт';

  @override
  String get language => 'Язык';

  @override
  String get retry => 'Повторить';

  @override
  String get couldNotLoadCampaignsMessage => 'Не удалось загрузить кампании.';

  @override
  String get selectCampaign => 'Выберите кампанию';

  @override
  String get deselect => 'Снять выбор';

  @override
  String get campaign => 'Кампания';

  @override
  String get couldNotLoadCampaignDetailsMessage =>
      'Не удалось загрузить сведения о кампании.';

  @override
  String get share => 'Поделиться';

  @override
  String get search => 'Поиск';

  @override
  String get appearance => 'Оформление';

  @override
  String get themeSystem => 'Как в системе';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get campaignsTab => 'Кампании';

  @override
  String get pauseAndPray => 'Пауза для молитвы';

  @override
  String get select => 'Выбрать';

  @override
  String get selected => 'Выбрано';

  @override
  String get yes => 'Да';

  @override
  String get no => 'Нет';

  @override
  String get partial => 'Частично';

  @override
  String get status => 'Статус';

  @override
  String get amen => 'Аминь';

  @override
  String get timerStart => 'Запустить таймер молитвы';

  @override
  String get timerPause => 'Приостановить таймер молитвы';

  @override
  String get timerRestart => 'Запустить таймер молитвы заново';

  @override
  String get timerLength => 'Выберите, сколько молиться';

  @override
  String get timerDone => 'Готово';

  @override
  String timerMin(int n) {
    return '$n мин';
  }

  @override
  String get timerSound => 'Звук по окончании времени';

  @override
  String get timerNotificationBody => 'Ваше время молитвы закончилось.';

  @override
  String get groupQuestion => 'Молитесь вместе с группой?';

  @override
  String get groupTellUs => 'Скажите, сколько вас';

  @override
  String get groupCount => 'Сколько человек молилось вместе (включая вас)?';

  @override
  String get groupSubmit => 'Отправить';

  @override
  String get groupThanks => 'Спасибо! Молитвы вашей группы учтены.';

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

    return 'Введите число от $minString до $maxString.';
  }

  @override
  String get noCampaignSelected => 'Выберите кампанию, чтобы начать молиться.';

  @override
  String get couldNotLoadPrayerContent => 'Не удалось загрузить молитву.';

  @override
  String get noPrayerContentAvailable => 'На этот день молитвы нет.';

  @override
  String get prayerThankYouTitle => 'Спасибо за вашу молитву';

  @override
  String get prayedToday => 'Сегодня вы помолились';

  @override
  String get pictureCreditLabel => 'Автор фото';

  @override
  String get clearSearchLabel => 'Очистить поиск';

  @override
  String get forwardLabel => 'Вперёд';

  @override
  String get prayerRecordedAnnouncement => 'Молитва отмечена';

  @override
  String prayingWithYou(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count человека молятся сейчас',
      many: '$count человек молятся сейчас',
      few: '$count человека молятся сейчас',
      one: '$count человек молится сейчас',
    );
    return '$_temp0';
  }

  @override
  String get newPrayerTime => 'Новое время молитвы';

  @override
  String get editPrayerTime => 'Изменить время молитвы';

  @override
  String signUpToPray(String name) {
    return 'Когда вы будете молиться в кампании «$name»?';
  }

  @override
  String prayerTimeNumber(int n) {
    return 'Время молитвы $n';
  }

  @override
  String get addAnotherTime => 'Добавить ещё время';

  @override
  String get removeThisTime => 'Удалить это время';

  @override
  String get timezone => 'Часовой пояс';

  @override
  String get save => 'Сохранить';

  @override
  String get time => 'Время';

  @override
  String get daysOfWeek => 'Дни недели';

  @override
  String get everyDay => 'Каждый день';

  @override
  String get noDaysSelected => 'Дни не выбраны';

  @override
  String get changeNotSaved =>
      'Не удалось сохранить изменение в Prayer.Tools, поэтому оно отменено.';

  @override
  String get prayerTimeNotSavedEnded =>
      'Эта кампания завершена, поэтому время молитвы не сохранено.';

  @override
  String get prayerTimeNotSavedLimit =>
      'В одной кампании может быть не больше 24 времён молитвы, поэтому это время не сохранено.';

  @override
  String get prayerTimeLimitReached =>
      'В этой кампании уже 24 времени молитвы — это максимум.';

  @override
  String get prayerTimeSaved => 'Время молитвы сохранено.';

  @override
  String monthlyOnDay(int day) {
    String _temp0 = intl.Intl.pluralLogic(
      day,
      locale: localeName,
      other: '$day-го числа каждого месяца',
      one: '1-го числа каждого месяца',
    );
    return '$_temp0';
  }

  @override
  String monthlyOnWeekday(String weekday) {
    return 'Ежемесячно: $weekday первой недели';
  }

  @override
  String get onChosenDates => 'В выбранные даты';

  @override
  String get dayOfMonth => 'День месяца';

  @override
  String get prayerLength => 'Длительность';

  @override
  String minutesLabel(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes минуты',
      many: '$minutes минут',
      few: '$minutes минуты',
      one: '$minutes минута',
    );
    return '$_temp0';
  }

  @override
  String get reminderNotificationTitle => 'Время молиться';

  @override
  String get reminderNotificationBody =>
      'Откройте Prayer.Tools, чтобы начать сегодняшнюю молитву.';

  @override
  String get notifications => 'Уведомления';

  @override
  String get notificationsDisabledStatus =>
      'Уведомления выключены, поэтому напоминания о молитве не будут появляться.';

  @override
  String get notificationsHowToEnable =>
      'Нажмите ниже, чтобы открыть настройки, и разрешите уведомления для Prayer.Tools.';

  @override
  String get exactAlarmsDisabledStatus =>
      'Для Prayer.Tools не разрешены точные будильники, поэтому напоминания о молитве могут приходить на несколько минут позже.';

  @override
  String get allowExactAlarms => 'Разрешить точные будильники';

  @override
  String get exactAlarmsPromptBody =>
      'Чтобы напоминания о молитве приходили точно вовремя, разрешите Prayer.Tools использовать точные будильники.';

  @override
  String get allow => 'Разрешить';

  @override
  String get notNow => 'Не сейчас';

  @override
  String get enableNotifications => 'Включить уведомления';

  @override
  String get openSettings => 'Открыть настройки';

  @override
  String get wizardWelcomeTitle => 'Добро пожаловать в Prayer.Tools';

  @override
  String get wizardWelcomeBody =>
      'Prayer.Tools помогает присоединиться к молитвенным кампаниям за места и народы. Мы поможем вам выбрать кампанию и время для молитвы.';

  @override
  String get wizardGetStarted => 'Начать';

  @override
  String get wizardChooseCampaignTitle => 'Выберите кампанию';

  @override
  String wizardConfirmCampaignTitle(String name) {
    return 'Молиться в кампании «$name»?';
  }

  @override
  String get wizardConfirmCampaignBody =>
      'Мы покажем вам молитвы этой кампании. Затем выберите, когда вы будете молиться. Это можно изменить позже.';

  @override
  String get wizardPrayerTimeTitle => 'Выберите время для молитвы';

  @override
  String wizardPrayerTimeBody(String name) {
    return 'Когда вы будете молиться в кампании «$name»? Мы можем напоминать вам на этом телефоне.';
  }

  @override
  String get back => 'Назад';

  @override
  String get continueLabel => 'Продолжить';

  @override
  String get skip => 'Пропустить';

  @override
  String get enableNotificationsPromptBody =>
      'Включите уведомления, чтобы получать эти новости и на телефон.';

  @override
  String get enableNotificationsButton => 'Включить уведомления';

  @override
  String get signUp => 'Записаться';

  @override
  String shareMessage(String name) {
    return 'Молитесь вместе со мной в кампании «$name» — установите приложение Prayer.Tools:';
  }

  @override
  String get shareLink => 'Поделиться ссылкой';

  @override
  String scanToPray(String name) {
    return 'Отсканируйте, чтобы установить приложение и молиться в кампании «$name»';
  }

  @override
  String appVersion(String version) {
    return 'Версия $version';
  }

  @override
  String get previousDay => 'Предыдущий день';

  @override
  String get nextDay => 'Следующий день';

  @override
  String get pressBackAgainToExit => 'Нажмите «Назад» ещё раз, чтобы выйти';

  @override
  String get cancel => 'Отмена';

  @override
  String get chooseCampaign => 'Выберите кампанию';

  @override
  String get addAnotherCampaign => 'Добавить ещё кампанию';

  @override
  String get moreActions => 'Другие действия';

  @override
  String campaignEndedTitle(String name) {
    return 'Кампания «$name» завершена';
  }

  @override
  String get campaignEndedThanks =>
      'Спасибо за вашу молитву. Каждая молитва, которую вы вознесли в этой кампании, услышана.';

  @override
  String prayersCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count молитвы',
      many: '$count молитв',
      few: '$count молитвы',
      one: '$count молитва',
    );
    return '$_temp0';
  }

  @override
  String get seeHowItWent => 'Посмотреть итоги';

  @override
  String get clearFromHome => 'Убрать с главной';

  @override
  String get pastCampaigns => 'Прошедшие кампании';

  @override
  String get noPastCampaigns =>
      'Здесь появятся кампании, в которых вы молились, когда они завершатся или когда вы из них выйдете.';

  @override
  String get showAsGrid => 'Показать сеткой';

  @override
  String get showAsCarousel => 'Показать каруселью';

  @override
  String removeCampaignTitle(String name) {
    return 'Выйти из кампании «$name»?';
  }

  @override
  String get removeCampaignBody =>
      'Кампания исчезнет с главного экрана. Вы можете снова добавить её в любое время.';

  @override
  String lastPrayerTimeIntro(String name) {
    return 'Это ваше последнее время молитвы в кампании «$name».';
  }

  @override
  String removeCampaignPrayerTimes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Все ваши времена молитвы в ней ($count) будут удалены.',
      one: 'Ваше время молитвы в ней будет удалено.',
    );
    return '$_temp0';
  }

  @override
  String get stopPraying => 'Выйти из кампании';

  @override
  String get noPrayerTimesYet => 'Пока нет времени молитвы';

  @override
  String get reminderCampaign => 'Кампания';

  @override
  String get sortEarliestFirst => 'Сначала ранние';

  @override
  String get sortByCampaign => 'По кампаниям';

  @override
  String get noCampaignsForPrayerTime =>
      'Выберите кампанию, чтобы записаться на время молитвы.';

  @override
  String reminderNotificationBodyForGroup(String name) {
    return 'Откройте Prayer.Tools, чтобы помолиться: $name.';
  }

  @override
  String prayForNextGroup(String name) {
    return 'Молиться: $name';
  }

  @override
  String get map => 'Карта';

  @override
  String get filters => 'Фильтры';

  @override
  String get allLanguages => 'Все языки';

  @override
  String get allStatuses => 'Все статусы';

  @override
  String nSelected(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Выбрано: $count',
      one: 'Выбрано: 1',
      zero: 'Ничего не выбрано',
    );
    return '$_temp0';
  }

  @override
  String get clear => 'Очистить';

  @override
  String get done => 'Готово';

  @override
  String get clearFilters => 'Сбросить фильтры';

  @override
  String get chooseDay => 'Выберите день';

  @override
  String dayNumber(int day) {
    return 'День $day';
  }

  @override
  String dayOfTotal(int day, int total) {
    return 'День $day из $total';
  }

  @override
  String dayLocked(int day) {
    return 'День $day, ещё не открыт';
  }

  @override
  String dayPrayed(int day) {
    return 'День $day, вы помолились';
  }

  @override
  String get startsTomorrow => 'Начнётся завтра';

  @override
  String startsInDays(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Начнётся через $days дня',
      many: 'Начнётся через $days дней',
      few: 'Начнётся через $days дня',
      one: 'Начнётся через $days день',
    );
    return '$_temp0';
  }

  @override
  String get campaignNotStartedTitle => 'Эта кампания ещё не началась';

  @override
  String campaignNotStartedTomorrow(String date) {
    return 'Она начнётся $date, завтра. В этот день здесь появится первая молитва.';
  }

  @override
  String campaignNotStartedBody(String date, num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'через $days дня',
      many: 'через $days дней',
      few: 'через $days дня',
      one: 'через $days день',
    );
    return 'Она начнётся $date, $_temp0. В этот день здесь появится первая молитва.';
  }

  @override
  String get campaignNotStartedBodyUndated =>
      'Первая молитва появится здесь в день начала кампании.';

  @override
  String get seeCampaignDetails => 'Открыть кампанию';

  @override
  String campaignEndedNote(String date) {
    return 'Эта кампания завершилась $date. Её молитвы по-прежнему можно читать.';
  }

  @override
  String get campaignEndedNoteUndated =>
      'Эта кампания завершена. Её молитвы по-прежнему можно читать.';

  @override
  String get campaignFinishedNote =>
      'Вы молились каждый день этой кампании. Здесь можно перечитать молитвы.';

  @override
  String get details => 'Подробности';

  @override
  String get landingTab => 'Кампания';

  @override
  String get aboutTab => 'О кампании';

  @override
  String get campaignType => 'Тип';

  @override
  String get allTypes => 'Все типы';

  @override
  String get templateRamadan => 'Рамадан';

  @override
  String get templateCrisis => 'Кризис';

  @override
  String get templateOngoing => 'Постоянная';

  @override
  String get templateOther => 'Другое';

  @override
  String get stateUpcoming => 'Скоро';

  @override
  String get stateActive => 'Идёт сейчас';

  @override
  String get stateEnded => 'Завершена';

  @override
  String get campaignFinished => 'Пройдена';

  @override
  String get campaignUnavailable => 'Больше недоступна';

  @override
  String get removeCampaign => 'Удалить';

  @override
  String get prayerLanguage => 'Язык';

  @override
  String get prayerLanguageHint =>
      'Язык приложения и молитв. Кампания, для которой вы выбрали отдельный язык, сохраняет его.';

  @override
  String get sameAsApp => 'Как в приложении';

  @override
  String get sortBy => 'Сортировка';

  @override
  String get sortStartingSoonest => 'Ближайшие к началу';

  @override
  String get sortFurthestFromGoal => 'Дальше всего от цели';

  @override
  String get sortAlphabetical => 'А–Я';

  @override
  String startsOn(String date) {
    return 'Начало: $date';
  }

  @override
  String endedOn(String date) {
    return 'Завершена: $date';
  }

  @override
  String liveUntil(String date) {
    return 'Идёт сейчас · до $date';
  }

  @override
  String get liveNow => 'Идёт сейчас';

  @override
  String get startAnyDay => 'Начните в любой день';

  @override
  String progressPeople(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Обязались молиться: $n чел.',
      one: '$n человек обязался молиться',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleUpcoming(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Записались: $n чел.',
      one: 'Записался $n человек',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleEnded(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Молились: $n чел.',
      one: 'Молился $n человек',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleTarget(String n, String target) {
    return '$n из $target человек обязались молиться';
  }

  @override
  String progressPeopleTargetUpcoming(String n, String target) {
    return 'Записались $n из $target человек';
  }

  @override
  String progressPeopleTargetEnded(String n, String target) {
    return 'Молились $n из $target человек';
  }

  @override
  String progressPrayerTime(String minutes, String target) {
    return '$minutes из $target молитвы каждый день';
  }

  @override
  String progressCoverage(String percent) {
    return '$percent% времени покрыто молитвой';
  }

  @override
  String weekNumber(String n) {
    return 'Неделя $n';
  }

  @override
  String weekOfTotal(String n, String total) {
    return 'Неделя $n из $total';
  }

  @override
  String monthNumber(String n) {
    return 'Месяц $n';
  }

  @override
  String monthOfTotal(String n, String total) {
    return 'Месяц $n из $total';
  }

  @override
  String daysLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Осталось дней: $n',
      one: 'Остался $n день',
    );
    return '$_temp0';
  }

  @override
  String weeksLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Осталось недель: $n',
      one: 'Осталась $n неделя',
    );
    return '$_temp0';
  }

  @override
  String monthsLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Осталось месяцев: $n',
      one: 'Остался $n месяц',
    );
    return '$_temp0';
  }

  @override
  String get lastDay => 'Последний день';

  @override
  String get lastWeek => 'Последняя неделя';

  @override
  String get lastMonth => 'Последний месяц';

  @override
  String sinceDate(String date) {
    return 'С $date';
  }

  @override
  String peoplePrayingNow(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сейчас молятся: $n чел.',
      one: 'Сейчас молится $n человек',
    );
    return '$_temp0';
  }

  @override
  String get landingGoalTitle => 'Наш прогресс';

  @override
  String get landingWhyTitle => 'Почему мы молимся';

  @override
  String get landingAboutTitle => 'Об этой кампании';

  @override
  String get landingAboutTitleRamadan => 'О Рамадане';

  @override
  String get landingStoriesTitle => 'Истории';

  @override
  String get landingHowTitle => 'Как это работает';

  @override
  String get landingSignupTitle => 'Записаться на молитву';

  @override
  String get landingSignupIntro =>
      'Выберите время для молитвы и получайте напоминания.';

  @override
  String get landingTodayTitle => 'Молитва на сегодня';

  @override
  String get continuePraying => 'Читать дальше и молиться';

  @override
  String get landingShareTitle => 'Пригласите других молиться';

  @override
  String get landingShareBody =>
      'Молитва крепнет, когда друзья молятся вместе. Поделитесь этой кампанией с тем, кто присоединится к вам.';

  @override
  String get landingContactTitle => 'Свяжитесь с нами';

  @override
  String get landingContactBody =>
      'Есть вопросы об этой кампании или нашли опечатку в молитвенном руководстве? Напишите нам.';

  @override
  String get landingSideNow => 'Также сейчас проходят';

  @override
  String get landingSideSoon => 'Скоро';

  @override
  String get storyAnonymous => 'Аноним';

  @override
  String signedUpSince(num count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'С $date записались $count человека',
      many: 'С $date записались $count человек',
      few: 'С $date записались $count человека',
      one: 'С $date записался $count человек',
    );
    return '$_temp0';
  }

  @override
  String get aboutTogetherTitle => 'Почему мы молимся вместе';

  @override
  String get aboutPrayerToolsTitle => 'Почему Prayer.Tools';

  @override
  String get aboutPrayerToolsBody =>
      'Prayer.Tools существует ради ученичества через молитву. Молитва меняет людей и места, за которые мы молимся, и меняет нас самих, когда мы молимся. Мы создали молитвенные кампании, чтобы каждый, у кого на сердце народ, место или событие, мог собрать других для молитвы и помочь им молиться библейски и стратегически.\n\nPrayer.Tools бесплатен для любой кампании. Он держится на небесной экономике: люди отдают своё время, навыки и средства, чтобы другие могли даром пользоваться этими инструментами, ведь и мы даром получили (Матфея 10:8). Если эти инструменты помогают вам молиться, вы можете стать частью этого, жертвуя.';

  @override
  String get betweenThanks => 'Спасибо за вашу молитву';

  @override
  String get betweenEnded => 'Эта кампания завершена.';

  @override
  String get betweenCtaDefault => 'Продолжить';

  @override
  String betweenKeepPraying(String campaign) {
    return 'Продолжать молиться в кампании «$campaign»';
  }

  @override
  String betweenStillPraying(String campaign) {
    return 'Вы продолжаете молиться в кампании «$campaign».';
  }

  @override
  String get betweenGuide => 'Читать молитвенное руководство';

  @override
  String get betweenResults => 'Итоги';

  @override
  String betweenAgainTitle(String campaign) {
    return '$campaign снова проходит';
  }

  @override
  String get betweenNotifyTitle =>
      'Сообщить мне, когда эта кампания пройдёт снова';

  @override
  String get betweenNotifyButton => 'Сообщить мне';

  @override
  String get notifyAsked =>
      'Мы пришлём уведомление на этот телефон, когда кампания пройдёт снова.';

  @override
  String get notifyAskedEmail =>
      'Мы пришлём вам уведомление и письмо, когда кампания пройдёт снова.';

  @override
  String get notifyAddEmail => 'Сообщить и по почте';

  @override
  String notifyEmailNote(String email, String site) {
    return 'Мы также напишем на $email, а $site сможет присылать вам новости.';
  }

  @override
  String notifyEmailIntro(String site) {
    return 'Мы напишем вам, когда эта кампания пройдёт снова, а $site сможет присылать вам новости. По этому адресу вы также войдёте в аккаунт, и ваши кампании и молитвы сохранятся.';
  }

  @override
  String get notifyOffline =>
      'Не удалось отправить запрос. Проверьте подключение и попробуйте снова.';

  @override
  String get notifyFailed => 'Не удалось отправить запрос. Попробуйте позже.';

  @override
  String get openCampaign => 'Подробнее';

  @override
  String get feedback => 'Отзыв';

  @override
  String get sendFeedback => 'Отправить отзыв';

  @override
  String get feedbackIntro =>
      'Заметили проблему или есть идея? Расскажите команде Prayer.Tools.';

  @override
  String get feedbackProblem => 'Проблема';

  @override
  String get feedbackIdea => 'Идея';

  @override
  String get feedbackProblemLabel => 'Что пошло не так?';

  @override
  String get feedbackIdeaLabel => 'Какая у вас идея?';

  @override
  String get feedbackYourName => 'Ваше имя';

  @override
  String get feedbackYourEmail => 'Ваш адрес эл. почты (необязательно)';

  @override
  String get feedbackEmailHint => 'Чтобы мы могли вам ответить';

  @override
  String get feedbackSend => 'Отправить';

  @override
  String get feedbackScreenshot => 'Снимок этого экрана';

  @override
  String get feedbackIncludeScreenshot => 'Приложить снимок экрана';

  @override
  String get feedbackScreenshotHint => 'Экрана, на котором вы были';

  @override
  String get feedbackDetailsIncluded =>
      'Вместе с отзывом отправляются версия приложения, модель устройства и экран, на котором вы были, чтобы нам было проще разобраться.';

  @override
  String get feedbackSent => 'Спасибо! Ваш отзыв отправлен.';

  @override
  String get feedbackOffline =>
      'Не удалось отправить отзыв. Проверьте подключение и попробуйте ещё раз.';

  @override
  String get feedbackTooMany =>
      'Вы отправили несколько отзывов за короткое время. Попробуйте ещё раз через минуту.';

  @override
  String get feedbackInvalidEmail => 'Проверьте адрес электронной почты.';

  @override
  String get feedbackFailed => 'Не удалось отправить отзыв. Попробуйте позже.';

  @override
  String prayedMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String prayedHours(int hours) {
    return '$hours ч';
  }

  @override
  String prayedHoursMinutes(int hours, int minutes) {
    return '$hours ч $minutes мин';
  }

  @override
  String get landingHowStep1 => 'Запишитесь на молитву';

  @override
  String get landingHowStep2 => 'Получайте напоминания';

  @override
  String get landingHowStep3 => 'Проводите время в молитве';

  @override
  String get landingHowStep4 => 'Встречайте Бога в молитве';

  @override
  String get reportCampaign => 'Пожаловаться на кампанию';

  @override
  String reportIntro(String name) {
    return 'Расскажите команде Prayer.Tools, что не так с кампанией «$name». Она разберётся.';
  }

  @override
  String get reportReason => 'Почему вы жалуетесь?';

  @override
  String get reportNotPrayer => 'Это не настоящая молитвенная кампания';

  @override
  String get reportHarmful => 'Оскорбительное или вредное содержание';

  @override
  String get reportSpam => 'Спам или мошенничество';

  @override
  String get reportOther => 'Другое';

  @override
  String get reportNote => 'Хотите что-то добавить? (необязательно)';

  @override
  String get reportNoteRequired => 'Что не так?';

  @override
  String get reportSend => 'Отправить жалобу';

  @override
  String get reportSent => 'Спасибо. Ваша жалоба отправлена.';

  @override
  String get reportOffline =>
      'Не удалось отправить жалобу. Проверьте подключение и попробуйте ещё раз.';

  @override
  String get reportFailed => 'Не удалось отправить жалобу. Попробуйте позже.';

  @override
  String get giveToPrayerTools => 'Поддержать Prayer.Tools';

  @override
  String get privacyPolicy => 'Политика конфиденциальности';

  @override
  String get couldNotOpenLink =>
      'Не удалось открыть страницу. Проверьте подключение и попробуйте ещё раз.';

  @override
  String get signOut => 'Выйти';

  @override
  String signOutConfirm(String email) {
    return 'Выйти из аккаунта $email?\n\nВаши кампании, время молитвы и молитвы останутся в аккаунте. Этот телефон начнёт всё сначала, а его напоминания прекратятся, пока вы снова не войдёте.';
  }

  @override
  String get signOutOffline =>
      'Не удалось выйти. Проверьте подключение и попробуйте ещё раз, чтобы не потерялось ничего из того, что ждёт отправки.';

  @override
  String get signOutFailed => 'Не удалось выйти. Попробуйте позже.';

  @override
  String get downloadMyData => 'Скачать мои данные';

  @override
  String get downloadMyDataFailed =>
      'Не удалось скачать ваши данные. Проверьте подключение и попробуйте ещё раз.';

  @override
  String get deleteMyAccount => 'Удалить мой аккаунт';

  @override
  String get deleteAccountConfirmTitle => 'Удалить аккаунт?';

  @override
  String get deleteAccountConfirmBody =>
      'Это удалит ваше имя, адрес эл. почты и напоминания из всех кампаний. Ваши совершённые молитвы по-прежнему учитываются в итогах каждой кампании, но больше не связаны с вами. Это действие нельзя отменить.';

  @override
  String deleteAccountKeepsChampion(String sites) {
    return 'Аккаунт останется, потому что вы руководите кампанией $sites.';
  }

  @override
  String get deleteAccountKeepsAdmin =>
      'Аккаунт останется, потому что вы также входите с ним в админ-приложение Prayer.Tools.';

  @override
  String get deleteAccountFailed =>
      'Не удалось удалить аккаунт. Проверьте подключение и попробуйте ещё раз.';

  @override
  String get accountDeleted => 'Ваши данные удалены.';

  @override
  String get accountDeletedKeptOperator =>
      'Ваши данные удалены. Аккаунт сохранён, потому что вы оператор Prayer.Tools.';

  @override
  String get accountDeletedKeptTeam =>
      'Ваши данные удалены. Аккаунт сохранён, потому что вы входите в команду кампании. Удалить его можно на странице аккаунта в админ-панели.';

  @override
  String get accountDeletedKeptAdminSignIn =>
      'Ваши данные удалены. Аккаунт сохранён, потому что вы входите с ним в админ-панель с паролем или через Apple. Удалить его можно на странице аккаунта в админ-панели.';

  @override
  String get accountDeletedKeptRecords =>
      'Ваши данные удалены. Аккаунт сохранён, потому что на него ссылаются записи, созданные вами в команде кампании.';

  @override
  String timeThereAndHere(String time, String place, String localTime) {
    return '$time ($place) · $localTime здесь';
  }

  @override
  String get prayerTimesEnded => 'Ваше время молитвы закончилось';

  @override
  String get signUpForMore => 'Записаться на новое время молитвы';

  @override
  String get leaveThisCampaign => 'Выйти из этой кампании';

  @override
  String renewTitle(String name) {
    return 'Продолжить молиться в кампании «$name»?';
  }

  @override
  String get renewBody =>
      'Ваше время молитвы закончилось. Запишитесь снова, чтобы продолжать молиться, или выйдите из кампании. Ваши молитвы останутся в прошедших кампаниях.';

  @override
  String get renewNotificationBody =>
      'Ваше время молитвы закончилось. Запишитесь снова или выйдите из кампании.';

  @override
  String leftCampaign(String name) {
    return 'Вы вышли из кампании «$name».';
  }

  @override
  String get switchCampaign => 'Выберите кампанию для молитвы';

  @override
  String sharePromptBody(String name) {
    return 'Спасибо, что молитесь в кампании «$name». Кто ещё мог бы молиться вместе с вами? Пригласите их присоединиться.';
  }

  @override
  String get statsTitle => 'Сколько мы уже помолились';

  @override
  String get statsPeople => 'Обязались молиться';

  @override
  String get statsSignedUpTotal => 'Записались с начала';

  @override
  String get statsCommitments => 'Времена молитвы';

  @override
  String get statsPrayers => 'Молитвы';

  @override
  String get statsMinutes => 'Время в молитве';

  @override
  String get statsTimeCommitted => 'Посвящённое время';

  @override
  String get statsGroupPrayers => 'Молились в группах';

  @override
  String get statsPrayingNow => 'Молятся сейчас';

  @override
  String get storyTitle => 'Поделиться историей или отзывом';

  @override
  String storyIntro(String site) {
    return 'Бог ответил на молитву, или происходит что-то, чем вы хотите поделиться? Расскажите команде $site.';
  }

  @override
  String get storyLabel => 'Ваша история';

  @override
  String get storyPermissions => 'Как можно использовать вашу историю?';

  @override
  String get storyMayPublish => 'Эта кампания может опубликовать историю';

  @override
  String get storyMayPlatform =>
      'Prayer.Tools может использовать эту историю в своих материалах';

  @override
  String get storyNameChoice => 'Если историей поделятся';

  @override
  String get storyKeepAnonymous => 'Не указывать моё имя';

  @override
  String get storyUseName => 'Указать моё имя';

  @override
  String get storySend => 'Отправить историю';

  @override
  String get storyDone => 'Спасибо, что поделились своей историей!';

  @override
  String contactIntro(String site) {
    return 'Напишите команде $site. Вам ответят по электронной почте.';
  }

  @override
  String get contactMessage => 'Сообщение';

  @override
  String get contactSend => 'Отправить сообщение';

  @override
  String get contactDone =>
      'Спасибо! Ваше сообщение отправлено. Команда ответит вам по электронной почте.';

  @override
  String get signupContactInfo => 'Контактные данные';

  @override
  String get signupFirstName => 'Имя';

  @override
  String get signupWithApple => 'Записаться через Apple';

  @override
  String get signupWithGoogle => 'Записаться через Google';

  @override
  String get signupConsentTitle => 'Оставаться на связи (необязательно)';

  @override
  String consentSiteUpdates(String site) {
    return 'Присылать мне новости от $site';
  }

  @override
  String get consentPlatformNews =>
      'Получать новости от Prayer.Tools и периодические сообщения от GospelAmbition.org';

  @override
  String get requiredQuestions =>
      'Пожалуйста, ответьте на обязательные вопросы.';

  @override
  String get questionRequired => 'Обязательно';

  @override
  String get chooseOption => 'Выберите…';

  @override
  String get optionalHint => 'Необязательно';

  @override
  String get commitmentTitle => 'Молитвенное обязательство';

  @override
  String get whenWillYouPray => 'Когда вы будете молиться?';

  @override
  String get howLongWillYouPray => 'Сколько вы будете молиться?';

  @override
  String get howOften => 'Как часто?';

  @override
  String get dailyOption => 'Ежедневно';

  @override
  String get datesOption => 'Выберите даты и время';

  @override
  String stepOf(String step, String total) {
    return 'Шаг $step из $total';
  }

  @override
  String get pickSlots => 'Выбрать конкретные даты в календаре молитвы';

  @override
  String get pickTime => 'Время';

  @override
  String get pickDate => 'Дата';

  @override
  String get timeOfDay => 'Время суток';

  @override
  String get overnight => 'Ночь';

  @override
  String get morning => 'Утро';

  @override
  String get afternoon => 'День';

  @override
  String get evening => 'Вечер';

  @override
  String get slotOpen => 'Нужен человек';

  @override
  String get slotCovered => 'Покрыто';

  @override
  String get slotSelected => 'Ваш выбор';

  @override
  String get slotCountKey => 'Записавшиеся';

  @override
  String get noUpcomingTimes => 'Предстоящих времён молитвы нет.';

  @override
  String get pickedTimes => 'Время, выбранное в календаре';

  @override
  String get prayerSchedule => 'Ваше расписание молитвы';

  @override
  String timesShownIn(String tz) {
    return 'Время указано в поясе $tz';
  }

  @override
  String peopleInSlot(String n) {
    return 'Молятся: $n';
  }

  @override
  String get todayLabel => 'сегодня';

  @override
  String get statsTab => 'Статистика';

  @override
  String get seeTheStats => 'Посмотреть статистику';

  @override
  String get shareYourStory => 'Поделитесь своей историей';

  @override
  String reportSignedInEmail(String email) {
    return 'Если нужно будет ответить, мы напишем на $email.';
  }

  @override
  String get reportConfidential =>
      'Вашу жалобу и адрес электронной почты видит только команда Prayer.Tools, но не организаторы кампании. Если мы используем жалобы для чего-то ещё, сначала удалим ваши данные.';

  @override
  String get signUpWithEmail => 'Зарегистрироваться по эл. почте';

  @override
  String get signupStepBody =>
      'Зарегистрируйтесь, чтобы ваши кампании были на каждом телефоне и вы получали новости от команды. Этот шаг можно пропустить.';

  @override
  String get campaignUnsubscribed => 'Подписка отменена';

  @override
  String get rejoinCampaign => 'Начать снова';

  @override
  String get prayerTimePaused => 'Приостановлено';

  @override
  String get pausePrayerTime => 'Приостановить это время молитвы';

  @override
  String get resumePrayerTime => 'Возобновить это время молитвы';

  @override
  String get stopPrayerTime => 'Завершить это время молитвы';

  @override
  String get prayerTimePausedNote =>
      'Приостановлено: напоминаний на этом телефоне и по эл. почте не будет, пока вы его не возобновите.';

  @override
  String get phoneRemindersOn => 'Напоминания на этом телефоне: вкл.';

  @override
  String get phoneRemindersOff => 'Напоминания на этом телефоне: выкл.';

  @override
  String get emailRemindersOn => 'Напоминания по эл. почте: вкл.';

  @override
  String get emailRemindersOff => 'Напоминания по эл. почте: выкл.';

  @override
  String get changeNotifications => 'Изменить уведомления';

  @override
  String get appNotificationsOff =>
      'Уведомления выключены в этом приложении, поэтому напоминания о молитве не будут появляться.';

  @override
  String get turnOn => 'Включить';

  @override
  String get notificationsOnThisPhone => 'Уведомления на этом телефоне';

  @override
  String get prayerRemindersOnThisPhone => 'Напоминания о молитве и сообщения';

  @override
  String get prayerRemindersOnThisPhoneHelp =>
      'Напоминания в ваше время молитвы и сообщения от кампаний, за которыми вы следите. Чтобы остановить напоминания одного времени молитвы, приостановите его.';

  @override
  String get campaignEmailsHeading => 'Какие кампании пишут вам на почту';

  @override
  String get campaignEmailsAll => 'Все кампании';

  @override
  String get campaignEmailsNone =>
      'Когда вы подпишетесь на кампанию, здесь можно будет выбрать, будет ли она писать вам на почту.';

  @override
  String get campaignEmailsAddEmail =>
      'Войдите с адресом эл. почты, чтобы получать напоминания о молитве и по почте.';

  @override
  String get addToCalendar => 'Добавить в календарь';

  @override
  String get calendarUnavailable => 'Не удалось открыть календарь.';

  @override
  String get nameSaved => 'Ваше имя сохранено.';

  @override
  String get changeEmail => 'Изменить эл. почту';

  @override
  String get newEmailAddress => 'Новый адрес эл. почты';

  @override
  String changeEmailConfirmFirst(String email) {
    return 'Сначала подтвердите, что это вы: введите 6-значный код, отправленный на $email.';
  }

  @override
  String emailChanged(String email) {
    return 'Теперь ваш адрес — $email.';
  }

  @override
  String get accountEmailInAdmin =>
      'Адрес этого аккаунта меняется в приложении администратора.';

  @override
  String get openMyPrayerOnWeb => 'Открыть «Моя молитва» на сайте';

  @override
  String get couldNotSend => 'Не удалось отправить. Попробуйте позже.';

  @override
  String get couldNotSendOffline =>
      'Не удалось отправить. Проверьте подключение и попробуйте снова.';

  @override
  String get couldNotLoadTimes =>
      'Не удалось загрузить время молитвы. Проверьте подключение и попробуйте снова.';

  @override
  String get signedUpTitle => 'Вы записаны';

  @override
  String get signedUpThanks => 'Спасибо, что присоединились к нам в молитве!';

  @override
  String calendarFromPrayerTimes(String screen) {
    return 'Чтобы добавить дату в календарь, откройте её в разделе «$screen».';
  }
}
