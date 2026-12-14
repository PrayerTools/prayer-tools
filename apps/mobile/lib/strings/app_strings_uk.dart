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
  String nPeopleCommitted(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count людини моляться',
      many: '$count людей моляться',
      few: '$count людини моляться',
      one: '$count людина молиться',
    );
    return '$_temp0';
  }

  @override
  String get amen => 'Амінь';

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
  String get remindMeOnThisPhone => 'Нагадувати на цьому телефоні';

  @override
  String get notificationsAreOff =>
      'Сповіщення вимкнено, тому нагадування не з\'явиться.';

  @override
  String get save => 'Зберегти';

  @override
  String get delete => 'Видалити';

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
  String get notificationsEnabledStatus =>
      'Сповіщення увімкнено. Нагадування про молитву надходитимуть.';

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
  String get notificationsEnabled => 'Сповіщення увімкнено';

  @override
  String get notificationsDisabled => 'Сповіщення вимкнено';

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
  String goalPercent(num percent) {
    return '$percent% від мети';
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
  String nCommitments(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Молилося $count людини',
      many: 'Молилися $count людей',
      few: 'Молилися $count людини',
      one: 'Молилася $count людина',
    );
    return '$_temp0';
  }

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
