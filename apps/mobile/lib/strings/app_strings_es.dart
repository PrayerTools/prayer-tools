// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_strings.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppStringsEs extends AppStrings {
  AppStringsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Prayer.Tools';

  @override
  String get home => 'Inicio';

  @override
  String get pray => 'Orar';

  @override
  String get campaigns => 'Campañas';

  @override
  String nCampaigns(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count campañas',
      one: '1 campaña',
      zero: 'Ninguna campaña',
    );
    return '$_temp0';
  }

  @override
  String get searchCampaigns => 'Buscar campañas';

  @override
  String get prayerTimes => 'Horarios de oración';

  @override
  String get yourPrayerTimes => 'Tus horarios de oración';

  @override
  String get settings => 'Ajustes';

  @override
  String get accountSection => 'Cuenta';

  @override
  String get signInIntro =>
      'Inicia sesión para tener tus campañas y oraciones en todos tus teléfonos y en prayer.tools.';

  @override
  String get signInWithGoogle => 'Iniciar sesión con Google';

  @override
  String get signInWithApple => 'Iniciar sesión con Apple';

  @override
  String get signInWithEmail => 'Iniciar sesión con correo';

  @override
  String get signIn => 'Iniciar sesión';

  @override
  String get emailAddress => 'Correo electrónico';

  @override
  String get emailSendCode => 'Envíame un código';

  @override
  String emailCodeSent(String email) {
    return 'Enviamos un código de 6 dígitos a $email. Escríbelo aquí.';
  }

  @override
  String get emailCodeLabel => 'Código de 6 dígitos';

  @override
  String get emailCodeWrong =>
      'Ese código no es correcto o ha vencido. Revísalo o pide uno nuevo.';

  @override
  String get emailCodeTooMany =>
      'Demasiados intentos. Espera un poco y vuelve a intentarlo.';

  @override
  String emailCodeTooManyWait(String wait) {
    return 'Demasiados intentos. Vuelve a intentarlo en $wait.';
  }

  @override
  String get emailResendCode => 'Enviar otro código';

  @override
  String emailResendCodeIn(String time) {
    return 'Enviar otro código ($time)';
  }

  @override
  String get emailUseAnother => 'Usar otro correo';

  @override
  String get signInNamedNote =>
      'Las campañas que sigues verán tu nombre y tu correo.';

  @override
  String signedInAs(String email) {
    return 'Sesión iniciada como $email';
  }

  @override
  String get signInFailed => 'No se pudo iniciar sesión. Inténtalo de nuevo.';

  @override
  String get signInOffline =>
      'No se pudo iniciar sesión. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get signInConfirmOnWeb =>
      'Primero hay que confirmar esta cuenta en el sitio web. Inicia sesión allí con la misma cuenta de Google o Apple y vuelve a intentarlo aquí.';

  @override
  String get combinedTimesIntro =>
      'En la web tenías otra hora de oración para una campaña que oras día a día. Allí cada persona tiene una sola hora de oración, así que conservamos aquella con la que ibas más avanzado.';

  @override
  String combinedTimeLine(String campaign, String time) {
    return '$campaign: ahora oras a las $time';
  }

  @override
  String get combinedTimesChange => 'Cambiar hora';

  @override
  String get openWebsite => 'Abrir el sitio web';

  @override
  String get language => 'Idioma';

  @override
  String get retry => 'Reintentar';

  @override
  String get couldNotLoadCampaignsMessage =>
      'No se pudieron cargar las campañas.';

  @override
  String get selectCampaign => 'Elige una campaña';

  @override
  String get deselect => 'Quitar selección';

  @override
  String get campaign => 'Campaña';

  @override
  String get couldNotLoadCampaignDetailsMessage =>
      'No se pudieron cargar los detalles de la campaña.';

  @override
  String get share => 'Compartir';

  @override
  String get search => 'Buscar';

  @override
  String get appearance => 'Apariencia';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get campaignsTab => 'Campañas';

  @override
  String get pauseAndPray => 'Detente y ora';

  @override
  String get select => 'Seleccionar';

  @override
  String get selected => 'Seleccionado';

  @override
  String get yes => 'Sí';

  @override
  String get no => 'No';

  @override
  String get partial => 'Parcial';

  @override
  String get status => 'Estado';

  @override
  String get amen => 'Amén';

  @override
  String get timerStart => 'Iniciar el temporizador de oración';

  @override
  String get timerPause => 'Pausar el temporizador de oración';

  @override
  String get timerRestart => 'Volver a iniciar el temporizador de oración';

  @override
  String get timerLength => 'Elige cuánto tiempo orar';

  @override
  String get timerDone => 'Listo';

  @override
  String timerMin(int n) {
    return '$n min';
  }

  @override
  String get timerSound => 'Sonido al terminar el tiempo';

  @override
  String get timerNotificationBody => 'Tu tiempo de oración ha terminado.';

  @override
  String get groupQuestion => '¿Oran en grupo?';

  @override
  String get groupTellUs => 'Dinos cuántos son';

  @override
  String get groupCount =>
      '¿Cuántas personas oraron juntas (incluyéndote a ti)?';

  @override
  String get groupSubmit => 'Enviar';

  @override
  String get groupThanks =>
      '¡Gracias! Las oraciones de tu grupo quedaron registradas.';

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

    return 'Introduce un número del $minString al $maxString.';
  }

  @override
  String get noCampaignSelected => 'Elige una campaña para empezar a orar.';

  @override
  String get couldNotLoadPrayerContent => 'No se pudo cargar la oración.';

  @override
  String get noPrayerContentAvailable => 'No hay oración para este día.';

  @override
  String get prayerThankYouTitle => 'Gracias por orar';

  @override
  String get prayedToday => 'Oraste hoy';

  @override
  String get pictureCreditLabel => 'Crédito de la imagen';

  @override
  String get clearSearchLabel => 'Borrar búsqueda';

  @override
  String get forwardLabel => 'Adelante';

  @override
  String get prayerRecordedAnnouncement => 'Oración registrada';

  @override
  String prayingWithYou(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas orando ahora',
      one: '1 persona orando ahora',
    );
    return '$_temp0';
  }

  @override
  String get newPrayerTime => 'Nuevo horario de oración';

  @override
  String get editPrayerTime => 'Editar horario de oración';

  @override
  String signUpToPray(String name) {
    return '¿Cuándo orarás por $name?';
  }

  @override
  String prayerTimeNumber(int n) {
    return 'Horario de oración $n';
  }

  @override
  String get addAnotherTime => 'Agregar otro horario';

  @override
  String get removeThisTime => 'Quitar este horario';

  @override
  String get timezone => 'Zona horaria';

  @override
  String get save => 'Guardar';

  @override
  String get time => 'Hora';

  @override
  String get daysOfWeek => 'Días de la semana';

  @override
  String get everyDay => 'Todos los días';

  @override
  String get noDaysSelected => 'Ningún día seleccionado';

  @override
  String get changeNotSaved =>
      'Un cambio no se pudo guardar en Prayer.Tools, así que se deshizo.';

  @override
  String get prayerTimeNotSavedEnded =>
      'Esta campaña ha terminado, así que el horario de oración no se guardó.';

  @override
  String get prayerTimeNotSavedLimit =>
      'Una campaña puede tener hasta 24 horarios de oración, así que este no se guardó.';

  @override
  String get prayerTimeLimitReached =>
      'Esta campaña ya tiene 24 horarios de oración, el máximo posible.';

  @override
  String get prayerTimeSaved => 'Horario de oración guardado.';

  @override
  String monthlyOnDay(int day) {
    String _temp0 = intl.Intl.pluralLogic(
      day,
      locale: localeName,
      other: 'Día $day de cada mes',
      one: 'Día 1 de cada mes',
    );
    return '$_temp0';
  }

  @override
  String monthlyOnWeekday(String weekday) {
    return 'Primer $weekday de cada mes';
  }

  @override
  String get onChosenDates => 'En fechas elegidas';

  @override
  String get dayOfMonth => 'Día del mes';

  @override
  String get prayerLength => 'Cuánto tiempo';

  @override
  String minutesLabel(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutos',
      one: '1 minuto',
    );
    return '$_temp0';
  }

  @override
  String get reminderNotificationTitle => 'Es hora de orar';

  @override
  String get reminderNotificationBody =>
      'Abre Prayer.Tools para empezar la oración de hoy.';

  @override
  String get notifications => 'Notificaciones';

  @override
  String get notificationsDisabledStatus =>
      'Las notificaciones están desactivadas, así que tus recordatorios de oración no aparecerán.';

  @override
  String get notificationsHowToEnable =>
      'Toca abajo para abrir los ajustes y permite las notificaciones de Prayer.Tools.';

  @override
  String get exactAlarmsDisabledStatus =>
      'Prayer.Tools no tiene permiso para usar alarmas exactas, así que tus recordatorios de oración pueden llegar varios minutos tarde.';

  @override
  String get allowExactAlarms => 'Permitir alarmas exactas';

  @override
  String get exactAlarmsPromptBody =>
      'Para que tus recordatorios de oración lleguen a tiempo, permite que Prayer.Tools use alarmas exactas.';

  @override
  String get allow => 'Permitir';

  @override
  String get notNow => 'Ahora no';

  @override
  String get enableNotifications => 'Activar notificaciones';

  @override
  String get openSettings => 'Abrir ajustes';

  @override
  String get wizardWelcomeTitle => 'Te damos la bienvenida a Prayer.Tools';

  @override
  String get wizardWelcomeBody =>
      'Prayer.Tools te ayuda a unirte a campañas de oración por lugares y pueblos. Te ayudaremos a elegir una campaña y un horario para orar.';

  @override
  String get wizardGetStarted => 'Empezar';

  @override
  String get wizardChooseCampaignTitle => 'Elige una campaña';

  @override
  String wizardConfirmCampaignTitle(String name) {
    return '¿Orar por $name?';
  }

  @override
  String get wizardConfirmCampaignBody =>
      'Te mostraremos las oraciones de esta campaña. Después, elige cuándo vas a orar. Puedes cambiarlo más tarde.';

  @override
  String get wizardPrayerTimeTitle => 'Elige un horario para orar';

  @override
  String wizardPrayerTimeBody(String name) {
    return '¿Cuándo orarás por $name? Podemos recordártelo en este teléfono.';
  }

  @override
  String get back => 'Atrás';

  @override
  String get continueLabel => 'Continuar';

  @override
  String get skip => 'Omitir';

  @override
  String get enableNotificationsPromptBody =>
      'Activa las notificaciones para recibir también estas novedades en tu teléfono.';

  @override
  String get enableNotificationsButton => 'Activar notificaciones';

  @override
  String get signUp => 'Inscribirme';

  @override
  String shareMessage(String name) {
    return 'Ora conmigo por $name. Descarga la aplicación Prayer.Tools:';
  }

  @override
  String get shareLink => 'Compartir enlace';

  @override
  String scanToPray(String name) {
    return 'Escanea para descargar la aplicación y orar por $name';
  }

  @override
  String appVersion(String version) {
    return 'Versión $version';
  }

  @override
  String get previousDay => 'Día anterior';

  @override
  String get nextDay => 'Día siguiente';

  @override
  String get pressBackAgainToExit => 'Vuelve a pulsar atrás para salir';

  @override
  String get cancel => 'Cancelar';

  @override
  String get chooseCampaign => 'Elige una campaña';

  @override
  String get addAnotherCampaign => 'Agregar otra campaña';

  @override
  String get moreActions => 'Más acciones';

  @override
  String campaignEndedTitle(String name) {
    return '$name ha terminado';
  }

  @override
  String get campaignEndedThanks =>
      'Gracias por orar. Cada oración que hiciste por esta campaña fue escuchada.';

  @override
  String prayersCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count oraciones',
      one: '1 oración',
    );
    return '$_temp0';
  }

  @override
  String get seeHowItWent => 'Ver cómo fue';

  @override
  String get clearFromHome => 'Quitar de Inicio';

  @override
  String get pastCampaigns => 'Campañas anteriores';

  @override
  String get noPastCampaigns =>
      'Las campañas por las que has orado aparecen aquí cuando terminan o cuando las dejas.';

  @override
  String get showAsGrid => 'Ver como cuadrícula';

  @override
  String get showAsCarousel => 'Ver como carrusel';

  @override
  String removeCampaignTitle(String name) {
    return '¿Dejar de orar por $name?';
  }

  @override
  String get removeCampaignBody =>
      'Se quitará de tu pantalla de inicio. Puedes volver a agregarla cuando quieras.';

  @override
  String lastPrayerTimeIntro(String name) {
    return 'Este es tu último horario de oración por $name.';
  }

  @override
  String removeCampaignPrayerTimes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se eliminarán sus $count horarios de oración.',
      one: 'Se eliminará su horario de oración.',
    );
    return '$_temp0';
  }

  @override
  String get stopPraying => 'Dejar de orar';

  @override
  String get noPrayerTimesYet => 'Aún no tienes horarios de oración';

  @override
  String get reminderCampaign => 'Campaña';

  @override
  String get sortEarliestFirst => 'Más temprano primero';

  @override
  String get sortByCampaign => 'Por campaña';

  @override
  String get noCampaignsForPrayerTime =>
      'Elige una campaña para inscribirte en un horario de oración.';

  @override
  String reminderNotificationBodyForGroup(String name) {
    return 'Abre Prayer.Tools para orar por $name.';
  }

  @override
  String prayForNextGroup(String name) {
    return 'Orar por $name';
  }

  @override
  String get map => 'Mapa';

  @override
  String get filters => 'Filtros';

  @override
  String get allLanguages => 'Todos los idiomas';

  @override
  String get allStatuses => 'Todos los estados';

  @override
  String nSelected(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seleccionados',
      one: '1 seleccionado',
      zero: 'Ninguno seleccionado',
    );
    return '$_temp0';
  }

  @override
  String get clear => 'Borrar';

  @override
  String get done => 'Listo';

  @override
  String get clearFilters => 'Borrar filtros';

  @override
  String get chooseDay => 'Elige un día';

  @override
  String dayNumber(int day) {
    return 'Día $day';
  }

  @override
  String dayOfTotal(int day, int total) {
    return 'Día $day de $total';
  }

  @override
  String dayLocked(int day) {
    return 'Día $day, aún no disponible';
  }

  @override
  String dayPrayed(int day) {
    return 'Día $day, orado';
  }

  @override
  String get startsTomorrow => 'Comienza mañana';

  @override
  String startsInDays(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Comienza en $days días',
    );
    return '$_temp0';
  }

  @override
  String get campaignNotStartedTitle => 'Esta campaña aún no ha comenzado';

  @override
  String campaignNotStartedTomorrow(String date) {
    return 'Comienza el $date, mañana. Su primera oración estará aquí ese día.';
  }

  @override
  String campaignNotStartedBody(String date, num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'dentro de $days días',
    );
    return 'Comienza el $date, $_temp0. Su primera oración estará aquí ese día.';
  }

  @override
  String get campaignNotStartedBodyUndated =>
      'Su primera oración estará aquí el día en que comience.';

  @override
  String get seeCampaignDetails => 'Ver la campaña';

  @override
  String campaignEndedNote(String date) {
    return 'Esta campaña terminó el $date. Todavía puedes leer sus oraciones.';
  }

  @override
  String get campaignEndedNoteUndated =>
      'Esta campaña ha terminado. Todavía puedes leer sus oraciones.';

  @override
  String get campaignFinishedNote =>
      'Has orado todos los días de esta campaña. Puedes volver a leer las oraciones aquí.';

  @override
  String get details => 'Detalles';

  @override
  String get landingTab => 'Campaña';

  @override
  String get aboutTab => 'Acerca de';

  @override
  String get campaignType => 'Tipo';

  @override
  String get allTypes => 'Todos los tipos';

  @override
  String get templateRamadan => 'Ramadán';

  @override
  String get templateCrisis => 'Crisis';

  @override
  String get templateOngoing => 'Permanente';

  @override
  String get templateOther => 'Otro';

  @override
  String get stateUpcoming => 'Próximamente';

  @override
  String get stateActive => 'En curso';

  @override
  String get stateEnded => 'Terminada';

  @override
  String get campaignFinished => 'Completada';

  @override
  String get campaignUnavailable => 'Ya no está disponible';

  @override
  String get removeCampaign => 'Quitar';

  @override
  String get prayerLanguage => 'Idioma';

  @override
  String get prayerLanguageHint =>
      'El idioma en que se muestran la aplicación y sus oraciones. Una campaña a la que le asignes su propio idioma lo conserva.';

  @override
  String get sameAsApp => 'Igual que la aplicación';

  @override
  String get sortBy => 'Ordenar por';

  @override
  String get sortStartingSoonest => 'Comienzan antes';

  @override
  String get sortFurthestFromGoal => 'Más lejos de la meta';

  @override
  String get sortAlphabetical => 'A–Z';

  @override
  String startsOn(String date) {
    return 'Comienza el $date';
  }

  @override
  String endedOn(String date) {
    return 'Terminó el $date';
  }

  @override
  String liveUntil(String date) {
    return 'En curso · hasta el $date';
  }

  @override
  String get liveNow => 'En curso';

  @override
  String get startAnyDay => 'Empieza cuando quieras';

  @override
  String progressPeople(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n personas comprometidas a orar',
      one: '$n persona comprometida a orar',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleUpcoming(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n personas inscritas',
      one: '$n persona inscrita',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleEnded(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n personas oraron',
      one: '$n persona oró',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleTarget(String n, String target) {
    return '$n de $target personas comprometidas a orar';
  }

  @override
  String progressPeopleTargetUpcoming(String n, String target) {
    return '$n de $target personas inscritas';
  }

  @override
  String progressPeopleTargetEnded(String n, String target) {
    return '$n de $target personas oraron';
  }

  @override
  String progressPrayerTime(String minutes, String target) {
    return '$minutes de $target de oración cada día';
  }

  @override
  String progressCoverage(String percent) {
    return '$percent% del tiempo cubierto en oración';
  }

  @override
  String weekNumber(String n) {
    return 'Semana $n';
  }

  @override
  String weekOfTotal(String n, String total) {
    return 'Semana $n de $total';
  }

  @override
  String monthNumber(String n) {
    return 'Mes $n';
  }

  @override
  String monthOfTotal(String n, String total) {
    return 'Mes $n de $total';
  }

  @override
  String daysLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $n días',
      one: 'Queda $n día',
    );
    return '$_temp0';
  }

  @override
  String weeksLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $n semanas',
      one: 'Queda $n semana',
    );
    return '$_temp0';
  }

  @override
  String monthsLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $n meses',
      one: 'Queda $n mes',
    );
    return '$_temp0';
  }

  @override
  String get lastDay => 'Último día';

  @override
  String get lastWeek => 'Última semana';

  @override
  String get lastMonth => 'Último mes';

  @override
  String sinceDate(String date) {
    return 'Desde el $date';
  }

  @override
  String peoplePrayingNow(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n personas orando ahora',
      one: '$n persona orando ahora',
    );
    return '$_temp0';
  }

  @override
  String get landingGoalTitle => 'Nuestro progreso';

  @override
  String get landingWhyTitle => 'Por qué oramos';

  @override
  String get landingAboutTitle => 'Acerca de esta campaña';

  @override
  String get landingAboutTitleRamadan => 'Acerca del Ramadán';

  @override
  String get landingStoriesTitle => 'Testimonios';

  @override
  String get landingHowTitle => 'Cómo funciona';

  @override
  String get landingSignupTitle => 'Inscríbete para orar';

  @override
  String get landingSignupIntro =>
      'Elige un horario para orar y recibe recordatorios.';

  @override
  String get landingTodayTitle => 'La oración de hoy';

  @override
  String get continuePraying => 'Sigue leyendo y ora';

  @override
  String get landingShareTitle => 'Invita a otros a orar';

  @override
  String get landingShareBody =>
      'La oración crece cuando los amigos oran juntos. Comparte esta campaña con alguien que quiera unirse a ti.';

  @override
  String get landingContactTitle => 'Contáctanos';

  @override
  String get landingContactBody =>
      '¿Tienes preguntas sobre esta campaña o encontraste un error en la guía de oración? Envíanos un mensaje.';

  @override
  String get landingSideNow => 'También en curso';

  @override
  String get landingSideSoon => 'Próximamente';

  @override
  String get storyAnonymous => 'Anónimo';

  @override
  String signedUpSince(num count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas se han inscrito desde $date',
      one: '1 persona se ha inscrito desde $date',
    );
    return '$_temp0';
  }

  @override
  String get aboutTogetherTitle => 'Por qué oramos juntos';

  @override
  String get aboutPrayerToolsTitle => 'Por qué Prayer.Tools';

  @override
  String get aboutPrayerToolsBody =>
      'Prayer.Tools existe para el discipulado a través de la oración. La oración transforma a las personas y los lugares por los que oramos, y nos transforma a nosotros mientras oramos. Creamos las campañas de oración para que cualquiera que lleve en el corazón un pueblo, un lugar o un acontecimiento pueda reunir a otros para orar, y ayudarles a orar de una manera bíblica y estratégica.\n\nPrayer.Tools es gratuito para todas las campañas. Funciona con una economía del cielo: hay personas que dan su tiempo, sus habilidades y su dinero para que otros puedan usar estas herramientas gratuitamente, así como nosotros hemos recibido gratuitamente (Mateo 10:8). Si estas herramientas te ayudan a orar, puedes ser parte de ello dando.';

  @override
  String get betweenThanks => 'Gracias por orar';

  @override
  String get betweenEnded => 'Esta campaña ha terminado.';

  @override
  String get betweenCtaDefault => 'Continuar';

  @override
  String betweenKeepPraying(String campaign) {
    return 'Sigue orando con $campaign';
  }

  @override
  String betweenStillPraying(String campaign) {
    return 'Sigues orando con $campaign.';
  }

  @override
  String get betweenGuide => 'Leer la guía de oración';

  @override
  String get betweenResults => 'Resultados finales';

  @override
  String betweenAgainTitle(String campaign) {
    return '$campaign se realiza de nuevo';
  }

  @override
  String get betweenNotifyTitle =>
      'Avísame cuando esta campaña se realice de nuevo';

  @override
  String get betweenNotifyButton => 'Avísame';

  @override
  String get notifyAsked =>
      'Enviaremos una notificación a este teléfono cuando se realice de nuevo.';

  @override
  String get notifyAskedEmail =>
      'Te enviaremos una notificación y un correo cuando se realice de nuevo.';

  @override
  String get notifyAddEmail => 'Avísame también por correo';

  @override
  String notifyEmailNote(String email, String site) {
    return 'También escribiremos a $email, y $site podrá enviarte sus novedades.';
  }

  @override
  String notifyEmailIntro(String site) {
    return 'Te escribiremos cuando esta campaña se realice de nuevo, y $site podrá enviarte sus novedades. Tu correo también inicia tu sesión, para conservar tus campañas y oraciones.';
  }

  @override
  String get notifyOffline =>
      'No se pudo enviar tu solicitud. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get notifyFailed =>
      'No se pudo enviar tu solicitud. Inténtalo de nuevo más tarde.';

  @override
  String get openCampaign => 'Más información';

  @override
  String get feedback => 'Comentarios';

  @override
  String get sendFeedback => 'Enviar comentarios';

  @override
  String get feedbackIntro =>
      '¿Encontraste un problema o tienes una idea? Cuéntaselo al equipo de Prayer.Tools.';

  @override
  String get feedbackProblem => 'Problema';

  @override
  String get feedbackIdea => 'Idea';

  @override
  String get feedbackProblemLabel => '¿Qué salió mal?';

  @override
  String get feedbackIdeaLabel => '¿Cuál es tu idea?';

  @override
  String get feedbackYourName => 'Tu nombre';

  @override
  String get feedbackYourEmail => 'Tu correo (opcional)';

  @override
  String get feedbackEmailHint => 'Para poder responderte';

  @override
  String get feedbackSend => 'Enviar';

  @override
  String get feedbackScreenshot => 'Captura de esta pantalla';

  @override
  String get feedbackIncludeScreenshot => 'Incluir una captura de pantalla';

  @override
  String get feedbackScreenshotHint => 'De la pantalla en la que estabas';

  @override
  String get feedbackDetailsIncluded =>
      'Con tu mensaje se envían la versión de la aplicación, el modelo del dispositivo y la pantalla en la que estabas, para ayudarnos a revisarlo.';

  @override
  String get feedbackSent => '¡Gracias! Tus comentarios se enviaron.';

  @override
  String get feedbackOffline =>
      'No se pudieron enviar tus comentarios. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get feedbackTooMany =>
      'Has enviado varios en poco tiempo. Inténtalo de nuevo en un minuto.';

  @override
  String get feedbackInvalidEmail => 'Revisa tu dirección de correo.';

  @override
  String get feedbackFailed =>
      'No se pudieron enviar tus comentarios. Inténtalo de nuevo más tarde.';

  @override
  String prayedMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String prayedHours(int hours) {
    return '$hours h';
  }

  @override
  String prayedHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get landingHowStep1 => 'Inscríbete para orar';

  @override
  String get landingHowStep2 => 'Recibe recordatorios';

  @override
  String get landingHowStep3 => 'Dedica tiempo a la oración';

  @override
  String get landingHowStep4 => 'Encuentra a Dios al orar';

  @override
  String get reportCampaign => 'Reportar esta campaña';

  @override
  String reportIntro(String name) {
    return 'Cuéntale al equipo de Prayer.Tools qué problema hay con $name. Lo revisarán.';
  }

  @override
  String get reportReason => '¿Por qué la denuncias?';

  @override
  String get reportNotPrayer => 'No es una campaña de oración real';

  @override
  String get reportHarmful => 'Contenido ofensivo o dañino';

  @override
  String get reportSpam => 'Spam o estafa';

  @override
  String get reportOther => 'Otra cosa';

  @override
  String get reportNote => '¿Hay algo más que debamos saber? (opcional)';

  @override
  String get reportNoteRequired => '¿Cuál es el problema?';

  @override
  String get reportSend => 'Enviar reporte';

  @override
  String get reportSent => 'Gracias. Tu reporte se envió.';

  @override
  String get reportOffline =>
      'No se pudo enviar tu reporte. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get reportFailed =>
      'No se pudo enviar tu reporte. Inténtalo de nuevo más tarde.';

  @override
  String get giveToPrayerTools => 'Donar a Prayer.Tools';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get couldNotOpenLink =>
      'No se pudo abrir la página. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get signOut => 'Cerrar sesión';

  @override
  String signOutConfirm(String email) {
    return '¿Cerrar la sesión de $email?\n\nTus campañas, horarios de oración y oraciones se quedan en tu cuenta. Este teléfono vuelve a empezar desde el principio, y sus recordatorios se detienen hasta que vuelvas a iniciar sesión.';
  }

  @override
  String get signOutOffline =>
      'No se pudo cerrar sesión. Revisa tu conexión e inténtalo de nuevo, para que no se pierda nada de lo que está pendiente de enviar.';

  @override
  String get signOutFailed =>
      'No se pudo cerrar sesión. Inténtalo de nuevo más tarde.';

  @override
  String get downloadMyData => 'Descargar mis datos';

  @override
  String get downloadMyDataFailed =>
      'No se pudieron descargar tus datos. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get deleteMyAccount => 'Eliminar mi cuenta';

  @override
  String get deleteAccountConfirmTitle => '¿Eliminar tu cuenta?';

  @override
  String get deleteAccountConfirmBody =>
      'Esto elimina tu nombre, tu correo electrónico y tus recordatorios de todas las campañas. Las oraciones que has hecho siguen contando en los totales de cada campaña, pero ya no estarán vinculadas a ti. No se puede deshacer.';

  @override
  String deleteAccountKeepsChampion(String sites) {
    return 'Tu cuenta se mantiene porque eres responsable de $sites.';
  }

  @override
  String get deleteAccountKeepsAdmin =>
      'Tu cuenta se mantiene porque también la usas para iniciar sesión en la aplicación de administración de Prayer.Tools.';

  @override
  String get deleteAccountFailed =>
      'No se pudo eliminar tu cuenta. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get accountDeleted => 'Tus datos han sido eliminados.';

  @override
  String get accountDeletedKeptOperator =>
      'Tus datos han sido eliminados. Tu cuenta se mantiene porque eres operador de Prayer.Tools.';

  @override
  String get accountDeletedKeptTeam =>
      'Tus datos han sido eliminados. Tu cuenta se mantiene porque estás en el equipo de una campaña. Puedes eliminarla desde la página de tu cuenta en la aplicación de administración.';

  @override
  String get accountDeletedKeptAdminSignIn =>
      'Tus datos han sido eliminados. Tu cuenta se mantiene porque inicias sesión con ella en la aplicación de administración con una contraseña o con Apple. Puedes eliminarla desde la página de tu cuenta en la aplicación de administración.';

  @override
  String get accountDeletedKeptRecords =>
      'Tus datos han sido eliminados. Tu cuenta se mantiene porque los registros que creaste en el equipo de una campaña todavía hacen referencia a ella.';

  @override
  String timeThereAndHere(String time, String place, String localTime) {
    return '$time en $place · $localTime aquí';
  }

  @override
  String get prayerTimesEnded => 'Tus horarios de oración terminaron';

  @override
  String get signUpForMore => 'Inscríbete en más horarios de oración';

  @override
  String get leaveThisCampaign => 'Dejar esta campaña';

  @override
  String renewTitle(String name) {
    return '¿Seguir orando por $name?';
  }

  @override
  String get renewBody =>
      'Tus horarios de oración terminaron. Inscríbete en más para seguir orando, o deja la campaña. Lo que oraste queda en tus campañas anteriores.';

  @override
  String get renewNotificationBody =>
      'Tus horarios de oración terminaron. Inscríbete en más, o deja la campaña.';

  @override
  String leftCampaign(String name) {
    return 'Dejaste $name.';
  }

  @override
  String get switchCampaign => 'Elige una campaña por la cual orar';

  @override
  String sharePromptBody(String name) {
    return 'Gracias por orar por $name. ¿Quién más podría orar contigo? Invítalos a unirse.';
  }

  @override
  String get statsTitle => 'La oración hasta ahora';

  @override
  String get statsPeople => 'Personas comprometidas a orar';

  @override
  String get statsSignedUpTotal => 'Inscritos desde el inicio';

  @override
  String get statsCommitments => 'Horarios de oración';

  @override
  String get statsPrayers => 'Oraciones';

  @override
  String get statsMinutes => 'Tiempo en oración';

  @override
  String get statsTimeCommitted => 'Tiempo comprometido';

  @override
  String get statsGroupPrayers => 'Oraron en grupo';

  @override
  String get statsPrayingNow => 'Orando ahora';

  @override
  String get storyTitle => 'Comparte una historia o tus comentarios';

  @override
  String storyIntro(String site) {
    return '¿Dios ha respondido a la oración o está pasando algo que quieras compartir? Cuéntaselo al equipo de $site.';
  }

  @override
  String get storyLabel => 'Tu testimonio';

  @override
  String get storyPermissions => '¿Cómo podemos usar tu testimonio?';

  @override
  String get storyMayPublish => 'Esta campaña puede publicar este testimonio';

  @override
  String get storyMayPlatform =>
      'Prayer.Tools puede usar este testimonio en sus comunicaciones';

  @override
  String get storyNameChoice => 'Si se comparte';

  @override
  String get storyKeepAnonymous => 'Mantenerme en el anonimato';

  @override
  String get storyUseName => 'Usar mi nombre';

  @override
  String get storySend => 'Enviar testimonio';

  @override
  String get storyDone => '¡Gracias por compartir tu testimonio!';

  @override
  String contactIntro(String site) {
    return 'Escribe al equipo de $site. Te responderán por correo.';
  }

  @override
  String get contactMessage => 'Mensaje';

  @override
  String get contactSend => 'Enviar mensaje';

  @override
  String get contactDone =>
      '¡Gracias! Tu mensaje fue enviado. El equipo te responderá por correo.';

  @override
  String get signupContactInfo => 'Datos de contacto';

  @override
  String get signupFirstName => 'Nombre';

  @override
  String get signupWithApple => 'Inscribirse con Apple';

  @override
  String get signupWithGoogle => 'Registrarse con Google';

  @override
  String get signupConsentTitle => 'Mantengámonos en contacto (opcional)';

  @override
  String consentSiteUpdates(String site) {
    return 'Envíenme novedades de $site';
  }

  @override
  String get consentPlatformNews =>
      'Recibe novedades de Prayer.Tools y mensajes ocasionales de GospelAmbition.org';

  @override
  String get requiredQuestions => 'Responde las preguntas obligatorias.';

  @override
  String get questionRequired => 'Obligatorio';

  @override
  String get chooseOption => 'Elige…';

  @override
  String get optionalHint => 'Opcional';

  @override
  String get commitmentTitle => 'Compromiso de oración';

  @override
  String get whenWillYouPray => '¿Cuándo vas a orar?';

  @override
  String get howLongWillYouPray => '¿Cuánto tiempo vas a orar?';

  @override
  String get howOften => '¿Con qué frecuencia?';

  @override
  String get dailyOption => 'Cada día';

  @override
  String get datesOption => 'Elegir fechas y horas';

  @override
  String stepOf(String step, String total) {
    return 'Paso $step de $total';
  }

  @override
  String get pickSlots => 'Elegir fechas concretas en el calendario de oración';

  @override
  String get pickTime => 'Hora';

  @override
  String get pickDate => 'Fecha';

  @override
  String get timeOfDay => 'Momento del día';

  @override
  String get overnight => 'Madrugada';

  @override
  String get morning => 'Mañana';

  @override
  String get afternoon => 'Tarde';

  @override
  String get evening => 'Noche';

  @override
  String get slotOpen => 'Sin cubrir';

  @override
  String get slotCovered => 'Cubierto';

  @override
  String get slotSelected => 'Tu selección';

  @override
  String get slotCountKey => 'Personas inscritas';

  @override
  String get noUpcomingTimes =>
      'No hay horarios de oración próximos disponibles.';

  @override
  String get pickedTimes => 'Horarios que elegiste en el calendario';

  @override
  String get prayerSchedule => 'Tu horario de oración';

  @override
  String timesShownIn(String tz) {
    return 'Horarios en $tz';
  }

  @override
  String peopleInSlot(String n) {
    return '$n personas orando';
  }

  @override
  String get todayLabel => 'hoy';

  @override
  String get statsTab => 'Estadísticas';

  @override
  String get seeTheStats => 'Ver las estadísticas';

  @override
  String get shareYourStory => 'Comparte tu historia';

  @override
  String reportSignedInEmail(String email) {
    return 'Si necesitamos responder, escribiremos a $email.';
  }

  @override
  String get reportConfidential =>
      'Solo el equipo de Prayer.Tools ve tu denuncia y tu correo. Los organizadores de la campaña no los ven. Si usamos las denuncias para otra cosa, antes quitamos tus datos.';

  @override
  String get signUpWithEmail => 'Inscribirse con correo electrónico';

  @override
  String get signupStepBody =>
      'Inscríbete para conservar tus campañas en todos tus teléfonos y recibir noticias del equipo. También puedes omitir este paso.';

  @override
  String get campaignUnsubscribed => 'Baja confirmada';

  @override
  String get rejoinCampaign => 'Empezar de nuevo';

  @override
  String get prayerTimePaused => 'En pausa';

  @override
  String get pausePrayerTime => 'Pausar este horario de oración';

  @override
  String get resumePrayerTime => 'Reanudar este horario de oración';

  @override
  String get stopPrayerTime => 'Terminar este horario de oración';

  @override
  String get prayerTimePausedNote =>
      'En pausa: sin recordatorios en este teléfono ni por correo hasta que lo reanudes.';

  @override
  String get phoneRemindersOn => 'Recordatorios en este teléfono: activados';

  @override
  String get phoneRemindersOff =>
      'Recordatorios en este teléfono: desactivados';

  @override
  String get emailRemindersOn => 'Recordatorios por correo: activados';

  @override
  String get emailRemindersOff => 'Recordatorios por correo: desactivados';

  @override
  String get changeNotifications => 'Cambiar notificaciones';

  @override
  String get appNotificationsOff =>
      'Las notificaciones están desactivadas en esta app, así que tus recordatorios de oración no aparecerán.';

  @override
  String get turnOn => 'Activar';

  @override
  String get notificationsOnThisPhone => 'Notificaciones en este teléfono';

  @override
  String get prayerRemindersOnThisPhone =>
      'Recordatorios de oración y mensajes';

  @override
  String get prayerRemindersOnThisPhoneHelp =>
      'Recordatorios en tus horarios de oración y mensajes de las campañas que sigues. Para detener los recordatorios de un horario, ponlo en pausa.';

  @override
  String get campaignEmailsHeading => 'Qué campañas te envían correos';

  @override
  String get campaignEmailsAll => 'Todas las campañas';

  @override
  String get campaignEmailsNone =>
      'Cuando sigas una campaña, podrás elegir aquí si te envía correos.';

  @override
  String get campaignEmailsAddEmail =>
      'Inicia sesión con tu correo electrónico para recibir también recordatorios de oración por correo.';

  @override
  String get addToCalendar => 'Añadir al calendario';

  @override
  String get calendarUnavailable => 'No se pudo abrir tu calendario.';

  @override
  String get nameSaved => 'Tu nombre se guardó.';

  @override
  String get changeEmail => 'Cambiar correo';

  @override
  String get newEmailAddress => 'Nueva dirección de correo';

  @override
  String changeEmailConfirmFirst(String email) {
    return 'Primero, confirma que eres tú: introduce el código de 6 dígitos que enviamos a $email.';
  }

  @override
  String emailChanged(String email) {
    return 'Tu correo ahora es $email.';
  }

  @override
  String get accountEmailInAdmin =>
      'El correo de esta cuenta se cambia en la aplicación de administración.';

  @override
  String get openMyPrayerOnWeb => 'Abrir «Mi oración» en la web';

  @override
  String get couldNotSend => 'No se pudo enviar. Inténtalo de nuevo más tarde.';

  @override
  String get couldNotSendOffline =>
      'No se pudo enviar. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get couldNotLoadTimes =>
      'No se pudieron cargar los horarios de oración. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get signedUpTitle => '¡Ya estás inscrito!';

  @override
  String get signedUpThanks => 'Gracias por unirte a nosotros en oración.';

  @override
  String calendarFromPrayerTimes(String screen) {
    return 'Para añadir una fecha a tu calendario, ábrela en «$screen».';
  }
}
