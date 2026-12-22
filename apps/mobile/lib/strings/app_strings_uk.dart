// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_strings.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppStringsUk extends AppStrings {
  AppStringsUk([String locale = 'uk']) : super(locale);

  @override
  String get appName => 'Prayer.Tools';

  @override
  String get home => 'Головна';

  @override
  String get pray => 'Молитва';

  @override
  String get campaigns => 'Кампанії';

  @override
  String nCampaigns(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count кампанії',
      many: '$count кампаній',
      few: '$count кампанії',
      one: '$count кампанія',
      zero: 'Немає кампаній',
    );
    return '$_temp0';
  }

  @override
  String get searchCampaigns => 'Пошук кампаній';

  @override
  String get prayerTimes => 'Часи молитви';

  @override
  String get yourPrayerTimes => 'Ваші часи молитви';

  @override
  String get settings => 'Налаштування';

  @override
  String get accountSection => 'Обліковий запис';

  @override
  String get signInIntro =>
      'Увійдіть, щоб ваші кампанії й молитви були на кожному телефоні та на prayer.tools.';

  @override
  String get signInWithGoogle => 'Увійти через Google';

  @override
  String get signInWithApple => 'Увійти з Apple';

  @override
  String get signInWithEmail => 'Увійти за ел. поштою';

  @override
  String get signIn => 'Увійти';

  @override
  String get emailAddress => 'Адреса ел. пошти';

  @override
  String get emailSendCode => 'Надіслати код';

  @override
  String emailCodeSent(String email) {
    return 'Ми надіслали код із 6 цифр на $email. Введіть його тут.';
  }

  @override
  String get emailCodeLabel => 'Код із 6 цифр';

  @override
  String get emailCodeWrong =>
      'Код неправильний або застарів. Перевірте його або запросіть новий.';

  @override
  String get emailCodeTooMany =>
      'Забагато спроб. Зачекайте трохи й спробуйте знову.';

  @override
  String emailCodeTooManyWait(String wait) {
    return 'Забагато спроб. Спробуйте знову через $wait.';
  }

  @override
  String get emailResendCode => 'Надіслати новий код';

  @override
  String emailResendCodeIn(String time) {
    return 'Надіслати новий код ($time)';
  }

  @override
  String get emailUseAnother => 'Вказати іншу адресу';

  @override
  String get signInNamedNote =>
      'Кампанії, на які ви підписані, бачитимуть ваше ім\'я та електронну адресу.';

  @override
  String signedInAs(String email) {
    return 'Ви увійшли як $email';
  }

  @override
  String get signInFailed => 'Не вдалося увійти. Спробуйте ще раз.';

  @override
  String get signInOffline =>
      'Не вдалося увійти. Перевірте з\'єднання й спробуйте ще раз.';

  @override
  String get signInConfirmOnWeb =>
      'Спершу цей обліковий запис потрібно підтвердити на сайті. Увійдіть там з тим самим обліковим записом Google або Apple, а потім спробуйте ще раз тут.';

  @override
  String get combinedTimesIntro =>
      'На сайті у вас був інший час молитви для кампанії, яку ви проходите день за днем. У ній кожен має один час молитви, тож ми залишили той, з яким ви просунулися далі.';

  @override
  String combinedTimeLine(String campaign, String time) {
    return '$campaign: тепер ви молитеся о $time';
  }

  @override
  String get combinedTimesChange => 'Змінити час';

  @override
  String get openWebsite => 'Відкрити сайт';

  @override
  String get language => 'Мова';

  @override
  String get retry => 'Спробувати ще раз';

  @override
  String get couldNotLoadCampaignsMessage => 'Не вдалося завантажити кампанії.';

  @override
  String get selectCampaign => 'Оберіть кампанію';

  @override
  String get deselect => 'Скасувати вибір';

  @override
  String get campaign => 'Кампанія';

  @override
  String get couldNotLoadCampaignDetailsMessage =>
      'Не вдалося завантажити відомості про кампанію.';

  @override
  String get share => 'Поділитися';

  @override
  String get search => 'Пошук';

  @override
  String get appearance => 'Вигляд';

  @override
  String get themeSystem => 'Як у системі';

  @override
  String get themeLight => 'Світла';

  @override
  String get themeDark => 'Темна';

  @override
  String get campaignsTab => 'Кампанії';

  @override
  String get pauseAndPray => 'Пауза для молитви';

  @override
  String get select => 'Обрати';

  @override
  String get selected => 'Обрано';

  @override
  String get yes => 'Так';

  @override
  String get no => 'Ні';

  @override
  String get partial => 'Частково';

  @override
  String get status => 'Статус';

  @override
  String get amen => 'Амінь';

  @override
  String get timerStart => 'Запустити таймер молитви';

  @override
  String get timerPause => 'Призупинити таймер молитви';

  @override
  String get timerRestart => 'Запустити таймер молитви знову';

  @override
  String get timerLength => 'Оберіть, скільки часу молитися';

  @override
  String get timerDone => 'Готово';

  @override
  String timerMin(int n) {
    return '$n хв';
  }

  @override
  String get timerSound => 'Звуковий сигнал наприкінці';

  @override
  String get timerNotificationBody => 'Ваш час молитви закінчився.';

  @override
  String get groupQuestion => 'Молитеся групою?';

  @override
  String get groupTellUs => 'Скажіть, скільки вас';

  @override
  String get groupCount => 'Скільки людей молилося разом (включно з вами)?';

  @override
  String get groupSubmit => 'Надіслати';

  @override
  String get groupThanks => 'Дякуємо! Молитви вашої групи враховано.';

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

    return 'Введіть число від $minString до $maxString.';
  }

  @override
  String get noCampaignSelected => 'Оберіть кампанію, щоб почати молитися.';

  @override
  String get couldNotLoadPrayerContent => 'Не вдалося завантажити молитву.';

  @override
  String get noPrayerContentAvailable => 'На цей день молитви немає.';

  @override
  String get prayerThankYouTitle => 'Дякуємо за вашу молитву';

  @override
  String get prayedToday => 'Сьогодні ви помолилися';

  @override
  String get pictureCreditLabel => 'Автор фото';

  @override
  String get clearSearchLabel => 'Очистити пошук';

  @override
  String get forwardLabel => 'Вперед';

  @override
  String get prayerRecordedAnnouncement => 'Молитву зараховано';

  @override
  String prayingWithYou(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count людини моляться зараз',
      many: '$count людей моляться зараз',
      few: '$count людини моляться зараз',
      one: '$count людина молиться зараз',
    );
    return '$_temp0';
  }

  @override
  String get newPrayerTime => 'Новий час молитви';

  @override
  String get editPrayerTime => 'Змінити час молитви';

  @override
  String signUpToPray(String name) {
    return 'Коли ви молитиметеся в кампанії «$name»?';
  }

  @override
  String prayerTimeNumber(int n) {
    return 'Час молитви $n';
  }

  @override
  String get addAnotherTime => 'Додати ще час';

  @override
  String get removeThisTime => 'Видалити цей час';

  @override
  String get timezone => 'Часовий пояс';

  @override
  String get save => 'Зберегти';

  @override
  String get time => 'Час';

  @override
  String get daysOfWeek => 'Дні тижня';

  @override
  String get everyDay => 'Щодня';

  @override
  String get noDaysSelected => 'Дні не обрано';

  @override
  String get changeNotSaved =>
      'Не вдалося зберегти зміну в Prayer.Tools, тому її скасовано.';

  @override
  String get prayerTimeNotSavedEnded =>
      'Ця кампанія завершилася, тому час молитви не збережено.';

  @override
  String get prayerTimeNotSavedLimit =>
      'У кампанії може бути не більше 24 часів молитви, тому цей час не збережено.';

  @override
  String get prayerTimeLimitReached =>
      'У цій кампанії вже 24 часи молитви — це максимум.';

  @override
  String get prayerTimeSaved => 'Час молитви збережено.';

  @override
  String monthlyOnDay(int day) {
    String _temp0 = intl.Intl.pluralLogic(
      day,
      locale: localeName,
      other: '$day-го числа кожного місяця',
      one: '1-го числа кожного місяця',
    );
    return '$_temp0';
  }

  @override
  String monthlyOnWeekday(String weekday) {
    return 'Щомісяця: $weekday першого тижня';
  }

  @override
  String get onChosenDates => 'В обрані дати';

  @override
  String get dayOfMonth => 'День місяця';

  @override
  String get prayerLength => 'Тривалість';

  @override
  String minutesLabel(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes хвилини',
      many: '$minutes хвилин',
      few: '$minutes хвилини',
      one: '$minutes хвилина',
    );
    return '$_temp0';
  }

  @override
  String get reminderNotificationTitle => 'Час молитися';

  @override
  String get reminderNotificationBody =>
      'Відкрийте Prayer.Tools, щоб почати сьогоднішню молитву.';

  @override
  String get notifications => 'Сповіщення';

  @override
  String get notificationsDisabledStatus =>
      'Сповіщення вимкнено, тому нагадування про молитву не з\'являтимуться.';

  @override
  String get notificationsHowToEnable =>
      'Натисніть нижче, щоб відкрити налаштування, і дозвольте сповіщення для Prayer.Tools.';

  @override
  String get exactAlarmsDisabledStatus =>
      'Для Prayer.Tools не дозволено точні будильники, тому нагадування про молитву можуть надходити на кілька хвилин пізніше.';

  @override
  String get allowExactAlarms => 'Дозволити точні будильники';

  @override
  String get exactAlarmsPromptBody =>
      'Щоб нагадування про молитву надходили точно вчасно, дозвольте Prayer.Tools використовувати точні будильники.';

  @override
  String get allow => 'Дозволити';

  @override
  String get notNow => 'Не зараз';

  @override
  String get enableNotifications => 'Увімкнути сповіщення';

  @override
  String get openSettings => 'Відкрити налаштування';

  @override
  String get wizardWelcomeTitle => 'Ласкаво просимо до Prayer.Tools';

  @override
  String get wizardWelcomeBody =>
      'Prayer.Tools допомагає долучитися до молитовних кампаній за місця й народи. Ми допоможемо вам обрати кампанію та час для молитви.';

  @override
  String get wizardGetStarted => 'Почати';

  @override
  String get wizardChooseCampaignTitle => 'Оберіть кампанію';

  @override
  String wizardConfirmCampaignTitle(String name) {
    return 'Молитися в кампанії «$name»?';
  }

  @override
  String get wizardConfirmCampaignBody =>
      'Ми покажемо вам молитви цієї кампанії. Далі оберіть, коли ви молитиметеся. Це можна змінити пізніше.';

  @override
  String get wizardPrayerTimeTitle => 'Оберіть час для молитви';

  @override
  String wizardPrayerTimeBody(String name) {
    return 'Коли ви молитиметеся в кампанії «$name»? Ми можемо нагадувати вам на цьому телефоні.';
  }

  @override
  String get back => 'Назад';

  @override
  String get continueLabel => 'Продовжити';

  @override
  String get skip => 'Пропустити';

  @override
  String get enableNotificationsPromptBody =>
      'Увімкніть сповіщення, щоб отримувати ці новини й на телефон.';

  @override
  String get enableNotificationsButton => 'Увімкнути сповіщення';

  @override
  String get signUp => 'Записатися';

  @override
  String shareMessage(String name) {
    return 'Моліться разом зі мною в кампанії «$name» — завантажте додаток Prayer.Tools:';
  }

  @override
  String get shareLink => 'Поділитися посиланням';

  @override
  String scanToPray(String name) {
    return 'Відскануйте, щоб завантажити додаток і молитися в кампанії «$name»';
  }

  @override
  String appVersion(String version) {
    return 'Версія $version';
  }

  @override
  String get previousDay => 'Попередній день';

  @override
  String get nextDay => 'Наступний день';

  @override
  String get pressBackAgainToExit => 'Натисніть «Назад» ще раз, щоб вийти';

  @override
  String get cancel => 'Скасувати';

  @override
  String get chooseCampaign => 'Оберіть кампанію';

  @override
  String get addAnotherCampaign => 'Додати ще кампанію';

  @override
  String get moreActions => 'Інші дії';

  @override
  String campaignEndedTitle(String name) {
    return 'Кампанія «$name» завершилася';
  }

  @override
  String get campaignEndedThanks =>
      'Дякуємо за вашу молитву. Кожну молитву, яку ви піднесли в цій кампанії, почуто.';

  @override
  String prayersCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count молитви',
      many: '$count молитов',
      few: '$count молитви',
      one: '$count молитва',
    );
    return '$_temp0';
  }

  @override
  String get seeHowItWent => 'Переглянути підсумки';

  @override
  String get clearFromHome => 'Прибрати з головної';

  @override
  String get pastCampaigns => 'Минулі кампанії';

  @override
  String get noPastCampaigns =>
      'Тут з\'являться кампанії, у яких ви молилися, коли вони завершаться або коли ви з них вийдете.';

  @override
  String get showAsGrid => 'Показати сіткою';

  @override
  String get showAsCarousel => 'Показати каруселлю';

  @override
  String removeCampaignTitle(String name) {
    return 'Припинити молитися в кампанії «$name»?';
  }

  @override
  String get removeCampaignBody =>
      'Кампанію буде прибрано з головного екрана. Ви можете знову додати її будь-коли.';

  @override
  String lastPrayerTimeIntro(String name) {
    return 'Це ваш останній час молитви в кампанії «$name».';
  }

  @override
  String removeCampaignPrayerTimes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Усі ваші часи молитви в ній ($count) буде видалено.',
      one: 'Ваш час молитви в ній буде видалено.',
    );
    return '$_temp0';
  }

  @override
  String get stopPraying => 'Припинити молитися';

  @override
  String get noPrayerTimesYet => 'Поки що немає часів молитви';

  @override
  String get reminderCampaign => 'Кампанія';

  @override
  String get sortEarliestFirst => 'Спершу найраніші';

  @override
  String get sortByCampaign => 'За кампаніями';

  @override
  String get noCampaignsForPrayerTime =>
      'Оберіть кампанію, щоб записатися на час молитви.';

  @override
  String reminderNotificationBodyForGroup(String name) {
    return 'Відкрийте Prayer.Tools, щоб помолитися: $name.';
  }

  @override
  String prayForNextGroup(String name) {
    return 'Молитися: $name';
  }

  @override
  String get map => 'Мапа';

  @override
  String get filters => 'Фільтри';

  @override
  String get allLanguages => 'Усі мови';

  @override
  String get allStatuses => 'Усі статуси';

  @override
  String nSelected(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Обрано: $count',
      one: 'Обрано: 1',
      zero: 'Нічого не обрано',
    );
    return '$_temp0';
  }

  @override
  String get clear => 'Очистити';

  @override
  String get done => 'Готово';

  @override
  String get clearFilters => 'Скинути фільтри';

  @override
  String get chooseDay => 'Оберіть день';

  @override
  String dayNumber(int day) {
    return 'День $day';
  }

  @override
  String dayOfTotal(int day, int total) {
    return 'День $day з $total';
  }

  @override
  String dayLocked(int day) {
    return 'День $day, ще не відкрито';
  }

  @override
  String dayPrayed(int day) {
    return 'День $day, ви помолилися';
  }

  @override
  String get startsTomorrow => 'Почнеться завтра';

  @override
  String startsInDays(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Почнеться через $days дня',
      many: 'Почнеться через $days днів',
      few: 'Почнеться через $days дні',
      one: 'Почнеться через $days день',
    );
    return '$_temp0';
  }

  @override
  String get campaignNotStartedTitle => 'Ця кампанія ще не почалася';

  @override
  String campaignNotStartedTomorrow(String date) {
    return 'Вона почнеться $date, завтра. Того дня тут з\'явиться перша молитва.';
  }

  @override
  String campaignNotStartedBody(String date, num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'через $days дня',
      many: 'через $days днів',
      few: 'через $days дні',
      one: 'через $days день',
    );
    return 'Вона почнеться $date, $_temp0. Того дня тут з\'явиться перша молитва.';
  }

  @override
  String get campaignNotStartedBodyUndated =>
      'Перша молитва з\'явиться тут у день початку кампанії.';

  @override
  String get seeCampaignDetails => 'Відкрити кампанію';

  @override
  String campaignEndedNote(String date) {
    return 'Ця кампанія завершилася $date. Її молитви все ще можна читати.';
  }

  @override
  String get campaignEndedNoteUndated =>
      'Ця кампанія завершилася. Її молитви все ще можна читати.';

  @override
  String get campaignFinishedNote =>
      'Ви молилися кожного дня цієї кампанії. Тут можна перечитати молитви.';

  @override
  String get details => 'Подробиці';

  @override
  String get landingTab => 'Кампанія';

  @override
  String get aboutTab => 'Про кампанію';

  @override
  String get campaignType => 'Тип';

  @override
  String get allTypes => 'Усі типи';

  @override
  String get templateRamadan => 'Рамадан';

  @override
  String get templateCrisis => 'Криза';

  @override
  String get templateOngoing => 'Постійна';

  @override
  String get templateOther => 'Інше';

  @override
  String get stateUpcoming => 'Незабаром';

  @override
  String get stateActive => 'Триває зараз';

  @override
  String get stateEnded => 'Завершено';

  @override
  String get campaignFinished => 'Пройдено';

  @override
  String get campaignUnavailable => 'Більше недоступна';

  @override
  String get removeCampaign => 'Видалити';

  @override
  String get prayerLanguage => 'Мова';

  @override
  String get prayerLanguageHint =>
      'Мова додатка та молитов. Кампанія, для якої ви обрали окрему мову, зберігає її.';

  @override
  String get sameAsApp => 'Як у додатку';

  @override
  String get sortBy => 'Сортування';

  @override
  String get sortStartingSoonest => 'Найближчі до початку';

  @override
  String get sortFurthestFromGoal => 'Найдалі від мети';

  @override
  String get sortAlphabetical => 'А–Я';

  @override
  String startsOn(String date) {
    return 'Початок: $date';
  }

  @override
  String endedOn(String date) {
    return 'Завершено: $date';
  }

  @override
  String liveUntil(String date) {
    return 'Триває зараз · до $date';
  }

  @override
  String get liveNow => 'Триває зараз';

  @override
  String get startAnyDay => 'Почніть будь-якого дня';

  @override
  String progressPeople(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Зобов\'язалися молитися: $n',
      one: '$n людина зобов\'язалася молитися',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleUpcoming(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Записалося людей: $n',
      one: 'Записалася $n людина',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleEnded(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Молилося людей: $n',
      one: 'Молилася $n людина',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleTarget(String n, String target) {
    return 'Зобов\'язалися молитися: $n із $target';
  }

  @override
  String progressPeopleTargetUpcoming(String n, String target) {
    return 'Записалися: $n із $target';
  }

  @override
  String progressPeopleTargetEnded(String n, String target) {
    return 'Молилися: $n із $target';
  }

  @override
  String progressPrayerTime(String minutes, String target) {
    return '$minutes із $target молитви щодня';
  }

  @override
  String progressCoverage(String percent) {
    return '$percent% часу покрито молитвою';
  }

  @override
  String weekNumber(String n) {
    return 'Тиждень $n';
  }

  @override
  String weekOfTotal(String n, String total) {
    return 'Тиждень $n з $total';
  }

  @override
  String monthNumber(String n) {
    return 'Місяць $n';
  }

  @override
  String monthOfTotal(String n, String total) {
    return 'Місяць $n з $total';
  }

  @override
  String daysLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Залишилося днів: $n',
      one: 'Залишився $n день',
    );
    return '$_temp0';
  }

  @override
  String weeksLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Залишилося тижнів: $n',
      one: 'Залишився $n тиждень',
    );
    return '$_temp0';
  }

  @override
  String monthsLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Залишилося місяців: $n',
      one: 'Залишився $n місяць',
    );
    return '$_temp0';
  }

  @override
  String get lastDay => 'Останній день';

  @override
  String get lastWeek => 'Останній тиждень';

  @override
  String get lastMonth => 'Останній місяць';

  @override
  String sinceDate(String date) {
    return 'З $date';
  }

  @override
  String peoplePrayingNow(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Зараз моляться: $n',
      one: 'Зараз молиться $n людина',
    );
    return '$_temp0';
  }

  @override
  String get landingGoalTitle => 'Наш прогрес';

  @override
  String get landingWhyTitle => 'Чому ми молимося';

  @override
  String get landingAboutTitle => 'Про цю кампанію';

  @override
  String get landingAboutTitleRamadan => 'Про Рамадан';

  @override
  String get landingStoriesTitle => 'Історії';

  @override
  String get landingHowTitle => 'Як це працює';

  @override
  String get landingSignupTitle => 'Запишіться на молитву';

  @override
  String get landingSignupIntro =>
      'Оберіть час для молитви й отримуйте нагадування.';

  @override
  String get landingTodayTitle => 'Сьогоднішня молитва';

  @override
  String get continuePraying => 'Читати далі й молитися';

  @override
  String get landingShareTitle => 'Запросіть інших до молитви';

  @override
  String get landingShareBody =>
      'Молитва зростає, коли друзі моляться разом. Поділіться цією кампанією з тими, хто міг би до вас приєднатися.';

  @override
  String get landingContactTitle => 'Зв\'язатися з нами';

  @override
  String get landingContactBody =>
      'Маєте запитання про цю кампанію або знайшли помилку в молитовному посібнику? Напишіть нам.';

  @override
  String get landingSideNow => 'Також триває зараз';

  @override
  String get landingSideSoon => 'Незабаром';

  @override
  String get storyAnonymous => 'Анонімно';

  @override
  String signedUpSince(num count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'З $date записалося $count людини',
      many: 'З $date записалися $count людей',
      few: 'З $date записалися $count людини',
      one: 'З $date записалася $count людина',
    );
    return '$_temp0';
  }

  @override
  String get aboutTogetherTitle => 'Чому ми молимося разом';

  @override
  String get aboutPrayerToolsTitle => 'Чому Prayer.Tools';

  @override
  String get aboutPrayerToolsBody =>
      'Prayer.Tools існує для учнівства через молитву. Молитва змінює людей і місця, за які ми молимося, і змінює нас самих, коли ми молимося. Ми створили молитовні кампанії, щоб кожен, у кого на серці певний народ, місце чи подія, міг зібрати інших до молитви й допомогти їм молитися біблійно та стратегічно.\n\nPrayer.Tools безкоштовний для кожної кампанії. Він працює за законами небесної економіки: люди віддають свій час, уміння й кошти, щоб інші могли вільно користуватися цими інструментами, адже ми й самі даром одержали (Матвія 10:8). Якщо ці інструменти допомагають вам молитися, ви теж можете долучитися своєю пожертвою.';

  @override
  String get betweenThanks => 'Дякуємо за вашу молитву';

  @override
  String get betweenEnded => 'Ця кампанія завершилася.';

  @override
  String get betweenCtaDefault => 'Продовжити';

  @override
  String betweenKeepPraying(String campaign) {
    return 'Продовжуйте молитися з $campaign';
  }

  @override
  String betweenStillPraying(String campaign) {
    return 'Ви й далі молитеся з $campaign.';
  }

  @override
  String get betweenGuide => 'Читати молитовний посібник';

  @override
  String get betweenResults => 'Підсумки';

  @override
  String betweenAgainTitle(String campaign) {
    return '$campaign знову триває';
  }

  @override
  String get betweenNotifyTitle =>
      'Повідомте мене, коли ця кампанія почнеться знову';

  @override
  String get betweenNotifyButton => 'Повідомити мене';

  @override
  String get notifyAsked =>
      'Ми надішлемо сповіщення на цей телефон, коли кампанія відбудеться знову.';

  @override
  String get notifyAskedEmail =>
      'Ми надішлемо вам сповіщення й лист, коли кампанія відбудеться знову.';

  @override
  String get notifyAddEmail => 'Повідомити й поштою';

  @override
  String notifyEmailNote(String email, String site) {
    return 'Ми також напишемо на $email, а $site зможе надсилати вам новини.';
  }

  @override
  String notifyEmailIntro(String site) {
    return 'Ми напишемо вам, коли ця кампанія відбудеться знову, а $site зможе надсилати вам новини. За цією адресою ви також увійдете в обліковий запис, і ваші кампанії та молитви збережуться.';
  }

  @override
  String get notifyOffline =>
      'Не вдалося надіслати запит. Перевірте з’єднання та спробуйте знову.';

  @override
  String get notifyFailed => 'Не вдалося надіслати запит. Спробуйте пізніше.';

  @override
  String get openCampaign => 'Дізнатися більше';

  @override
  String get feedback => 'Відгук';

  @override
  String get sendFeedback => 'Надіслати відгук';

  @override
  String get feedbackIntro =>
      'Помітили проблему чи маєте ідею? Розкажіть команді Prayer.Tools.';

  @override
  String get feedbackProblem => 'Проблема';

  @override
  String get feedbackIdea => 'Ідея';

  @override
  String get feedbackProblemLabel => 'Що пішло не так?';

  @override
  String get feedbackIdeaLabel => 'Яка у вас ідея?';

  @override
  String get feedbackYourName => 'Ваше ім\'я';

  @override
  String get feedbackYourEmail => 'Ваша електронна адреса (необов\'язково)';

  @override
  String get feedbackEmailHint => 'Щоб ми могли вам відповісти';

  @override
  String get feedbackSend => 'Надіслати';

  @override
  String get feedbackScreenshot => 'Знімок цього екрана';

  @override
  String get feedbackIncludeScreenshot => 'Додати знімок екрана';

  @override
  String get feedbackScreenshotHint => 'Екрана, на якому ви були';

  @override
  String get feedbackDetailsIncluded =>
      'Разом із відгуком надсилаються версія додатка, модель пристрою та екран, на якому ви були, щоб нам було легше розібратися.';

  @override
  String get feedbackSent => 'Дякуємо! Ваш відгук надіслано.';

  @override
  String get feedbackOffline =>
      'Не вдалося надіслати відгук. Перевірте з\'єднання й спробуйте ще раз.';

  @override
  String get feedbackTooMany =>
      'Ви надіслали кілька відгуків за короткий час. Спробуйте ще раз за хвилину.';

  @override
  String get feedbackInvalidEmail => 'Перевірте свою електронну адресу.';

  @override
  String get feedbackFailed =>
      'Не вдалося надіслати відгук. Спробуйте пізніше.';

  @override
  String prayedMinutes(int minutes) {
    return '$minutes хв';
  }

  @override
  String prayedHours(int hours) {
    return '$hours год';
  }

  @override
  String prayedHoursMinutes(int hours, int minutes) {
    return '$hours год $minutes хв';
  }

  @override
  String get landingHowStep1 => 'Запишіться на молитву';

  @override
  String get landingHowStep2 => 'Отримуйте нагадування';

  @override
  String get landingHowStep3 => 'Проводьте час у молитві';

  @override
  String get landingHowStep4 => 'Зустріньте Бога в молитві';

  @override
  String get reportCampaign => 'Поскаржитися на кампанію';

  @override
  String reportIntro(String name) {
    return 'Розкажіть команді Prayer.Tools, що не так із кампанією «$name». Вона з цим розбереться.';
  }

  @override
  String get reportReason => 'Чому ви скаржитеся?';

  @override
  String get reportNotPrayer => 'Це не справжня молитовна кампанія';

  @override
  String get reportHarmful => 'Образливий або шкідливий вміст';

  @override
  String get reportSpam => 'Спам або шахрайство';

  @override
  String get reportOther => 'Інше';

  @override
  String get reportNote => 'Хочете ще щось додати? (необов\'язково)';

  @override
  String get reportNoteRequired => 'Що не так?';

  @override
  String get reportSend => 'Надіслати скаргу';

  @override
  String get reportSent => 'Дякуємо. Вашу скаргу надіслано.';

  @override
  String get reportOffline =>
      'Не вдалося надіслати скаргу. Перевірте з\'єднання й спробуйте ще раз.';

  @override
  String get reportFailed => 'Не вдалося надіслати скаргу. Спробуйте пізніше.';

  @override
  String get giveToPrayerTools => 'Підтримати Prayer.Tools';

  @override
  String get privacyPolicy => 'Політика конфіденційності';

  @override
  String get couldNotOpenLink =>
      'Не вдалося відкрити сторінку. Перевірте з\'єднання й спробуйте ще раз.';

  @override
  String get signOut => 'Вийти';

  @override
  String signOutConfirm(String email) {
    return 'Вийти з облікового запису $email?\n\nВаші кампанії, часи молитви й молитви залишаться в обліковому записі. Цей телефон почне все спочатку, а його нагадування припиняться, доки ви знову не ввійдете.';
  }

  @override
  String get signOutOffline =>
      'Не вдалося вийти. Перевірте з\'єднання й спробуйте ще раз, щоб не втратити нічого, що чекає на надсилання.';

  @override
  String get signOutFailed => 'Не вдалося вийти. Спробуйте пізніше.';

  @override
  String get downloadMyData => 'Завантажити мої дані';

  @override
  String get downloadMyDataFailed =>
      'Не вдалося завантажити ваші дані. Перевірте з’єднання та спробуйте ще раз.';

  @override
  String get deleteMyAccount => 'Видалити мій обліковий запис';

  @override
  String get deleteAccountConfirmTitle => 'Видалити обліковий запис?';

  @override
  String get deleteAccountConfirmBody =>
      'Це видалить ваше ім’я, адресу ел. пошти та нагадування з усіх кампаній. Ваші звершені молитви й надалі враховуються в підсумках кожної кампанії, але більше не пов’язані з вами. Цю дію не можна скасувати.';

  @override
  String deleteAccountKeepsChampion(String sites) {
    return 'Обліковий запис залишиться, бо ви керуєте кампанією $sites.';
  }

  @override
  String get deleteAccountKeepsAdmin =>
      'Обліковий запис залишиться, бо ви також входите з ним у застосунок адміністрування Prayer.Tools.';

  @override
  String get deleteAccountFailed =>
      'Не вдалося видалити обліковий запис. Перевірте з’єднання та спробуйте ще раз.';

  @override
  String get accountDeleted => 'Ваші дані видалено.';

  @override
  String get accountDeletedKeptOperator =>
      'Ваші дані видалено. Обліковий запис залишається, бо ви оператор Prayer.Tools.';

  @override
  String get accountDeletedKeptTeam =>
      'Ваші дані видалено. Обліковий запис залишається, бо ви входите до команди однієї з кампаній. Видалити його можна на сторінці облікового запису в адмін-панелі.';

  @override
  String get accountDeletedKeptAdminSignIn =>
      'Ваші дані видалено. Обліковий запис залишається, бо ви входите з ним в адмін-панель за допомогою пароля або Apple. Видалити його можна на сторінці облікового запису в адмін-панелі.';

  @override
  String get accountDeletedKeptRecords =>
      'Ваші дані видалено. Обліковий запис залишається, бо на нього досі посилаються записи, які ви створили в команді кампанії.';

  @override
  String timeThereAndHere(String time, String place, String localTime) {
    return '$time ($place) · $localTime тут';
  }

  @override
  String get prayerTimesEnded => 'Ваші часи молитви завершилися';

  @override
  String get signUpForMore => 'Записатися на нові часи молитви';

  @override
  String get leaveThisCampaign => 'Вийти з цієї кампанії';

  @override
  String renewTitle(String name) {
    return 'Продовжити молитися в кампанії «$name»?';
  }

  @override
  String get renewBody =>
      'Ваші часи молитви завершилися. Запишіться знову, щоб і далі молитися, або вийдіть із кампанії. Ваші молитви залишаться в минулих кампаніях.';

  @override
  String get renewNotificationBody =>
      'Ваші часи молитви завершилися. Запишіться знову або вийдіть із кампанії.';

  @override
  String leftCampaign(String name) {
    return 'Ви вийшли з кампанії «$name».';
  }

  @override
  String get switchCampaign => 'Оберіть кампанію для молитви';

  @override
  String sharePromptBody(String name) {
    return 'Дякуємо, що молитеся в кампанії «$name». Хто ще міг би молитися разом із вами? Запросіть їх приєднатися.';
  }

  @override
  String get statsTitle => 'Підсумки молитви';

  @override
  String get statsPeople => 'Зобов\'язалися молитися';

  @override
  String get statsSignedUpTotal => 'Записалися від початку';

  @override
  String get statsCommitments => 'Часи молитви';

  @override
  String get statsPrayers => 'Молитви';

  @override
  String get statsMinutes => 'Час у молитві';

  @override
  String get statsTimeCommitted => 'Запланований час';

  @override
  String get statsGroupPrayers => 'Молилися в групах';

  @override
  String get statsPrayingNow => 'Моляться зараз';

  @override
  String get storyTitle => 'Поділитися історією або відгуком';

  @override
  String storyIntro(String site) {
    return 'Бог відповів на молитву або відбувається щось, чим ви хочете поділитися? Розкажіть команді $site.';
  }

  @override
  String get storyLabel => 'Ваша історія';

  @override
  String get storyPermissions => 'Як можна використати вашу історію?';

  @override
  String get storyMayPublish => 'Цю історію може опублікувати ця кампанія';

  @override
  String get storyMayPlatform =>
      'Prayer.Tools може використовувати цю історію у своїх матеріалах';

  @override
  String get storyNameChoice => 'Якщо нею поділяться';

  @override
  String get storyKeepAnonymous => 'Не вказувати моє ім\'я';

  @override
  String get storyUseName => 'Вказати моє ім\'я';

  @override
  String get storySend => 'Надіслати історію';

  @override
  String get storyDone => 'Дякуємо, що поділилися своєю історією!';

  @override
  String contactIntro(String site) {
    return 'Напишіть команді $site. Вам дадуть відповідь електронною поштою.';
  }

  @override
  String get contactMessage => 'Повідомлення';

  @override
  String get contactSend => 'Надіслати повідомлення';

  @override
  String get contactDone =>
      'Дякуємо! Ваше повідомлення надіслано. Команда відповість вам електронною поштою.';

  @override
  String get signupContactInfo => 'Контактні дані';

  @override
  String get signupFirstName => 'Ім\'я';

  @override
  String get signupWithApple => 'Зареєструватися через Apple';

  @override
  String get signupWithGoogle => 'Зареєструватися через Google';

  @override
  String get signupConsentTitle => 'Залишатися на зв\'язку (необов\'язково)';

  @override
  String consentSiteUpdates(String site) {
    return 'Надсилати мені новини від $site';
  }

  @override
  String get consentPlatformNews =>
      'Отримуйте новини від Prayer.Tools та періодичні повідомлення від GospelAmbition.org';

  @override
  String get requiredQuestions =>
      'Будь ласка, дайте відповідь на обов\'язкові запитання.';

  @override
  String get questionRequired => 'Обов\'язково';

  @override
  String get chooseOption => 'Оберіть…';

  @override
  String get optionalHint => 'Необов\'язково';

  @override
  String get commitmentTitle => 'Молитовне зобов\'язання';

  @override
  String get whenWillYouPray => 'Коли ви молитиметеся?';

  @override
  String get howLongWillYouPray => 'Скільки часу ви молитиметеся?';

  @override
  String get howOften => 'Як часто?';

  @override
  String get dailyOption => 'Щодня';

  @override
  String get datesOption => 'Оберіть дати й час';

  @override
  String stepOf(String step, String total) {
    return 'Крок $step з $total';
  }

  @override
  String get pickSlots => 'Обрати конкретні дати в календарі молитви';

  @override
  String get pickTime => 'Час';

  @override
  String get pickDate => 'Дата';

  @override
  String get timeOfDay => 'Час доби';

  @override
  String get overnight => 'Ніч';

  @override
  String get morning => 'Ранок';

  @override
  String get afternoon => 'День';

  @override
  String get evening => 'Вечір';

  @override
  String get slotOpen => 'Потрібна людина';

  @override
  String get slotCovered => 'Покрито';

  @override
  String get slotSelected => 'Ваш вибір';

  @override
  String get slotCountKey => 'Записалися';

  @override
  String get noUpcomingTimes => 'Немає найближчих доступних часів молитви.';

  @override
  String get pickedTimes => 'Часи, обрані в календарі';

  @override
  String get prayerSchedule => 'Ваш розклад молитви';

  @override
  String timesShownIn(String tz) {
    return 'Часовий пояс: $tz';
  }

  @override
  String peopleInSlot(String n) {
    return 'Моляться: $n';
  }

  @override
  String get todayLabel => 'сьогодні';

  @override
  String get statsTab => 'Статистика';

  @override
  String get seeTheStats => 'Переглянути статистику';

  @override
  String get shareYourStory => 'Поділіться своєю історією';

  @override
  String reportSignedInEmail(String email) {
    return 'Якщо потрібно буде відповісти, ми напишемо на $email.';
  }

  @override
  String get reportConfidential =>
      'Вашу скаргу й адресу електронної пошти бачить лише команда Prayer.Tools, а не організатори кампанії. Якщо ми використаємо скарги для чогось іншого, спершу вилучимо ваші дані.';

  @override
  String get signUpWithEmail => 'Зареєструватися через ел. пошту';

  @override
  String get signupStepBody =>
      'Зареєструйтеся, щоб мати свої кампанії на кожному телефоні й отримувати новини від команди. Цей крок можна пропустити.';

  @override
  String get campaignUnsubscribed => 'Підписку скасовано';

  @override
  String get rejoinCampaign => 'Почати знову';

  @override
  String get prayerTimePaused => 'Призупинено';

  @override
  String get pausePrayerTime => 'Призупинити цей час молитви';

  @override
  String get resumePrayerTime => 'Відновити цей час молитви';

  @override
  String get stopPrayerTime => 'Завершити цей час молитви';

  @override
  String get prayerTimePausedNote =>
      'Призупинено: нагадувань на цьому телефоні й електронною поштою не буде, доки ви його не відновите.';

  @override
  String get phoneRemindersOn => 'Нагадування на цьому телефоні: увімк.';

  @override
  String get phoneRemindersOff => 'Нагадування на цьому телефоні: вимк.';

  @override
  String get emailRemindersOn => 'Нагадування електронною поштою: увімк.';

  @override
  String get emailRemindersOff => 'Нагадування електронною поштою: вимк.';

  @override
  String get changeNotifications => 'Змінити сповіщення';

  @override
  String get appNotificationsOff =>
      'Сповіщення вимкнено в цьому застосунку, тому нагадування про молитву не з\'являтимуться.';

  @override
  String get turnOn => 'Увімкнути';

  @override
  String get notificationsOnThisPhone => 'Сповіщення на цьому телефоні';

  @override
  String get prayerRemindersOnThisPhone =>
      'Нагадування про молитву й повідомлення';

  @override
  String get prayerRemindersOnThisPhoneHelp =>
      'Нагадування у ваш час молитви та повідомлення від кампаній, за якими ви стежите. Щоб зупинити нагадування одного часу молитви, призупиніть його.';

  @override
  String get campaignEmailsHeading => 'Які кампанії пишуть вам на пошту';

  @override
  String get campaignEmailsAll => 'Усі кампанії';

  @override
  String get campaignEmailsNone =>
      'Коли ви стежитимете за кампанією, тут можна буде вибрати, чи писатиме вона вам на пошту.';

  @override
  String get campaignEmailsAddEmail =>
      'Увійдіть зі своєю адресою електронної пошти, щоб отримувати нагадування про молитву й поштою.';

  @override
  String get addToCalendar => 'Додати в календар';

  @override
  String get calendarUnavailable => 'Не вдалося відкрити календар.';

  @override
  String get nameSaved => 'Ваше ім’я збережено.';

  @override
  String get changeEmail => 'Змінити ел. пошту';

  @override
  String get newEmailAddress => 'Нова адреса ел. пошти';

  @override
  String changeEmailConfirmFirst(String email) {
    return 'Спершу підтвердьте, що це ви: введіть 6-значний код, надісланий на $email.';
  }

  @override
  String emailChanged(String email) {
    return 'Тепер ваша адреса — $email.';
  }

  @override
  String get accountEmailInAdmin =>
      'Адресу цього облікового запису змінюють у застосунку адміністратора.';

  @override
  String get openMyPrayerOnWeb => 'Відкрити «Моя молитва» на сайті';

  @override
  String get couldNotSend => 'Не вдалося надіслати. Спробуйте пізніше.';

  @override
  String get couldNotSendOffline =>
      'Не вдалося надіслати. Перевірте з’єднання та спробуйте ще раз.';

  @override
  String get couldNotLoadTimes =>
      'Не вдалося завантажити час молитви. Перевірте з’єднання та спробуйте ще раз.';

  @override
  String get signedUpTitle => 'Ви записалися';

  @override
  String get signedUpThanks => 'Дякуємо, що приєдналися до молитви!';

  @override
  String calendarFromPrayerTimes(String screen) {
    return 'Щоб додати дату в календар, відкрийте її в розділі «$screen».';
  }
}
