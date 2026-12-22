// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_strings.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppStringsFr extends AppStrings {
  AppStringsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Prayer.Tools';

  @override
  String get home => 'Accueil';

  @override
  String get pray => 'Prier';

  @override
  String get campaigns => 'Campagnes';

  @override
  String nCampaigns(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count campagnes',
      one: '1 campagne',
      zero: 'Aucune campagne',
    );
    return '$_temp0';
  }

  @override
  String get searchCampaigns => 'Rechercher des campagnes';

  @override
  String get prayerTimes => 'Moments de prière';

  @override
  String get yourPrayerTimes => 'Vos moments de prière';

  @override
  String get settings => 'Réglages';

  @override
  String get accountSection => 'Compte';

  @override
  String get signInIntro =>
      'Connectez-vous pour retrouver vos campagnes et vos prières sur tous vos téléphones et sur prayer.tools.';

  @override
  String get signInWithGoogle => 'Se connecter avec Google';

  @override
  String get signInWithApple => 'Se connecter avec Apple';

  @override
  String get signInWithEmail => 'Se connecter par e-mail';

  @override
  String get signIn => 'Se connecter';

  @override
  String get emailAddress => 'Adresse e-mail';

  @override
  String get emailSendCode => 'M’envoyer un code';

  @override
  String emailCodeSent(String email) {
    return 'Nous avons envoyé un code à 6 chiffres à $email. Saisissez-le ici.';
  }

  @override
  String get emailCodeLabel => 'Code à 6 chiffres';

  @override
  String get emailCodeWrong =>
      'Ce code est incorrect ou a expiré. Vérifiez-le ou demandez-en un nouveau.';

  @override
  String get emailCodeTooMany =>
      'Trop de tentatives. Patientez un peu, puis réessayez.';

  @override
  String emailCodeTooManyWait(String wait) {
    return 'Trop de tentatives. Réessayez dans $wait.';
  }

  @override
  String get emailResendCode => 'Envoyer un nouveau code';

  @override
  String emailResendCodeIn(String time) {
    return 'Envoyer un nouveau code ($time)';
  }

  @override
  String get emailUseAnother => 'Utiliser un autre e-mail';

  @override
  String get signInNamedNote =>
      'Les campagnes que vous suivez verront votre nom et votre e-mail.';

  @override
  String signedInAs(String email) {
    return 'Connecté en tant que $email';
  }

  @override
  String get signInFailed => 'La connexion a échoué. Veuillez réessayer.';

  @override
  String get signInOffline =>
      'Impossible de vous connecter. Vérifiez votre connexion et réessayez.';

  @override
  String get signInConfirmOnWeb =>
      'Ce compte doit d\'abord être confirmé sur le site web. Connectez-vous-y avec le même identifiant Google ou Apple, puis réessayez ici.';

  @override
  String get combinedTimesIntro =>
      'Sur le site, vous aviez une autre heure de prière pour une campagne que vous priez jour après jour. Chaque personne y a une seule heure de prière : nous avons gardé celle où vous étiez le plus avancé.';

  @override
  String combinedTimeLine(String campaign, String time) {
    return '$campaign : vous priez désormais à $time';
  }

  @override
  String get combinedTimesChange => 'Changer l’heure';

  @override
  String get openWebsite => 'Ouvrir le site web';

  @override
  String get language => 'Langue';

  @override
  String get retry => 'Réessayer';

  @override
  String get couldNotLoadCampaignsMessage =>
      'Impossible de charger les campagnes.';

  @override
  String get selectCampaign => 'Choisissez une campagne';

  @override
  String get deselect => 'Désélectionner';

  @override
  String get campaign => 'Campagne';

  @override
  String get couldNotLoadCampaignDetailsMessage =>
      'Impossible de charger les détails de la campagne.';

  @override
  String get share => 'Partager';

  @override
  String get search => 'Rechercher';

  @override
  String get appearance => 'Apparence';

  @override
  String get themeSystem => 'Système';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get campaignsTab => 'Campagnes';

  @override
  String get pauseAndPray => 'Pause et prière';

  @override
  String get select => 'Sélectionner';

  @override
  String get selected => 'Sélectionné';

  @override
  String get yes => 'Oui';

  @override
  String get no => 'Non';

  @override
  String get partial => 'Partiel';

  @override
  String get status => 'Statut';

  @override
  String get amen => 'Amen';

  @override
  String get timerStart => 'Lancer le minuteur de prière';

  @override
  String get timerPause => 'Mettre en pause le minuteur de prière';

  @override
  String get timerRestart => 'Relancer le minuteur de prière';

  @override
  String get timerLength => 'Choisir la durée de prière';

  @override
  String get timerDone => 'Terminé';

  @override
  String timerMin(int n) {
    return '$n min';
  }

  @override
  String get timerSound => 'Son à la fin du temps';

  @override
  String get timerNotificationBody => 'Votre temps de prière est écoulé.';

  @override
  String get groupQuestion => 'Vous priez en groupe ?';

  @override
  String get groupTellUs => 'Dites-nous combien vous êtes';

  @override
  String get groupCount =>
      'Combien de personnes ont prié ensemble (vous compris) ?';

  @override
  String get groupSubmit => 'Envoyer';

  @override
  String get groupThanks =>
      'Merci ! Les prières de votre groupe sont comptées.';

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

    return 'Saisissez un nombre entre $minString et $maxString.';
  }

  @override
  String get noCampaignSelected =>
      'Choisissez une campagne pour commencer à prier.';

  @override
  String get couldNotLoadPrayerContent => 'Impossible de charger la prière.';

  @override
  String get noPrayerContentAvailable =>
      'Il n\'y a pas de prière pour ce jour.';

  @override
  String get prayerThankYouTitle => 'Merci d\'avoir prié';

  @override
  String get prayedToday => 'Prié aujourd\'hui';

  @override
  String get pictureCreditLabel => 'Crédit photo';

  @override
  String get clearSearchLabel => 'Effacer la recherche';

  @override
  String get forwardLabel => 'Suivant';

  @override
  String get prayerRecordedAnnouncement => 'Prière enregistrée';

  @override
  String prayingWithYou(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes prient en ce moment',
      one: '1 personne prie en ce moment',
    );
    return '$_temp0';
  }

  @override
  String get newPrayerTime => 'Nouveau moment de prière';

  @override
  String get editPrayerTime => 'Modifier le moment de prière';

  @override
  String signUpToPray(String name) {
    return 'Quand prierez-vous pour $name ?';
  }

  @override
  String prayerTimeNumber(int n) {
    return 'Moment de prière $n';
  }

  @override
  String get addAnotherTime => 'Ajouter un autre moment';

  @override
  String get removeThisTime => 'Retirer ce moment';

  @override
  String get timezone => 'Fuseau horaire';

  @override
  String get save => 'Enregistrer';

  @override
  String get time => 'Heure';

  @override
  String get daysOfWeek => 'Jours de la semaine';

  @override
  String get everyDay => 'Tous les jours';

  @override
  String get noDaysSelected => 'Aucun jour sélectionné';

  @override
  String get changeNotSaved =>
      'Une modification n\'a pas pu être enregistrée sur Prayer.Tools, elle a donc été annulée.';

  @override
  String get prayerTimeNotSavedEnded =>
      'Cette campagne est terminée, le moment de prière n\'a donc pas été enregistré.';

  @override
  String get prayerTimeNotSavedLimit =>
      'Une campagne peut avoir jusqu\'à 24 moments de prière, celui-ci n\'a donc pas été enregistré.';

  @override
  String get prayerTimeLimitReached =>
      'Cette campagne a déjà 24 moments de prière, le maximum possible.';

  @override
  String get prayerTimeSaved => 'Moment de prière enregistré.';

  @override
  String monthlyOnDay(int day) {
    String _temp0 = intl.Intl.pluralLogic(
      day,
      locale: localeName,
      other: 'Le $day de chaque mois',
      one: 'Le 1er de chaque mois',
    );
    return '$_temp0';
  }

  @override
  String monthlyOnWeekday(String weekday) {
    return 'Premier $weekday du mois';
  }

  @override
  String get onChosenDates => 'À des dates choisies';

  @override
  String get dayOfMonth => 'Jour du mois';

  @override
  String get prayerLength => 'Durée';

  @override
  String minutesLabel(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String get reminderNotificationTitle => 'C\'est l\'heure de prier';

  @override
  String get reminderNotificationBody =>
      'Ouvrez Prayer.Tools pour commencer la prière du jour.';

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationsDisabledStatus =>
      'Les notifications sont désactivées : vos rappels de prière ne s\'afficheront pas.';

  @override
  String get notificationsHowToEnable =>
      'Touchez ci-dessous pour ouvrir les réglages, puis autorisez les notifications pour Prayer.Tools.';

  @override
  String get exactAlarmsDisabledStatus =>
      'Les alarmes exactes ne sont pas autorisées pour Prayer.Tools : vos rappels de prière peuvent arriver avec plusieurs minutes de retard.';

  @override
  String get allowExactAlarms => 'Autoriser les alarmes exactes';

  @override
  String get exactAlarmsPromptBody =>
      'Pour que vos rappels de prière arrivent à l\'heure, autorisez Prayer.Tools à utiliser les alarmes exactes.';

  @override
  String get allow => 'Autoriser';

  @override
  String get notNow => 'Plus tard';

  @override
  String get enableNotifications => 'Activer les notifications';

  @override
  String get openSettings => 'Ouvrir les réglages';

  @override
  String get wizardWelcomeTitle => 'Bienvenue dans Prayer.Tools';

  @override
  String get wizardWelcomeBody =>
      'Prayer.Tools vous aide à rejoindre des campagnes de prière pour des lieux et des peuples. Nous allons vous aider à choisir une campagne et un moment pour prier.';

  @override
  String get wizardGetStarted => 'Commencer';

  @override
  String get wizardChooseCampaignTitle => 'Choisissez une campagne';

  @override
  String wizardConfirmCampaignTitle(String name) {
    return 'Prier pour $name ?';
  }

  @override
  String get wizardConfirmCampaignBody =>
      'Nous vous montrerons les prières de cette campagne. Ensuite, choisissez quand vous prierez. Vous pourrez le modifier plus tard.';

  @override
  String get wizardPrayerTimeTitle => 'Choisissez un moment pour prier';

  @override
  String wizardPrayerTimeBody(String name) {
    return 'Quand prierez-vous pour $name ? Nous pouvons vous le rappeler sur ce téléphone.';
  }

  @override
  String get back => 'Retour';

  @override
  String get continueLabel => 'Continuer';

  @override
  String get skip => 'Passer';

  @override
  String get enableNotificationsPromptBody =>
      'Activez les notifications pour recevoir aussi ces nouvelles sur votre téléphone.';

  @override
  String get enableNotificationsButton => 'Activer les notifications';

  @override
  String get signUp => 'S\'inscrire';

  @override
  String shareMessage(String name) {
    return 'Priez avec moi pour $name. Téléchargez l\'application Prayer.Tools :';
  }

  @override
  String get shareLink => 'Partager le lien';

  @override
  String scanToPray(String name) {
    return 'Scannez pour obtenir l\'application et prier pour $name';
  }

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get previousDay => 'Jour précédent';

  @override
  String get nextDay => 'Jour suivant';

  @override
  String get pressBackAgainToExit =>
      'Appuyez de nouveau sur retour pour quitter';

  @override
  String get cancel => 'Annuler';

  @override
  String get chooseCampaign => 'Choisissez une campagne';

  @override
  String get addAnotherCampaign => 'Ajouter une autre campagne';

  @override
  String get moreActions => 'Plus d\'actions';

  @override
  String campaignEndedTitle(String name) {
    return '$name a pris fin';
  }

  @override
  String get campaignEndedThanks =>
      'Merci d\'avoir prié. Chacune de vos prières pour cette campagne a été entendue.';

  @override
  String prayersCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count prières',
      one: '1 prière',
    );
    return '$_temp0';
  }

  @override
  String get seeHowItWent => 'Voir le bilan';

  @override
  String get clearFromHome => 'Retirer de l\'accueil';

  @override
  String get pastCampaigns => 'Campagnes passées';

  @override
  String get noPastCampaigns =>
      'Les campagnes pour lesquelles vous avez prié s\'affichent ici une fois terminées ou quand vous les quittez.';

  @override
  String get showAsGrid => 'Afficher en grille';

  @override
  String get showAsCarousel => 'Afficher en carrousel';

  @override
  String removeCampaignTitle(String name) {
    return 'Ne plus prier pour $name ?';
  }

  @override
  String get removeCampaignBody =>
      'Cette campagne sera retirée de votre écran d\'accueil. Vous pourrez l\'ajouter de nouveau à tout moment.';

  @override
  String lastPrayerTimeIntro(String name) {
    return 'C\'est votre dernier moment de prière pour $name.';
  }

  @override
  String removeCampaignPrayerTimes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ses $count moments de prière seront supprimés.',
      one: 'Son moment de prière sera supprimé.',
    );
    return '$_temp0';
  }

  @override
  String get stopPraying => 'Ne plus prier';

  @override
  String get noPrayerTimesYet => 'Pas encore de moment de prière';

  @override
  String get reminderCampaign => 'Campagne';

  @override
  String get sortEarliestFirst => 'Le plus tôt d\'abord';

  @override
  String get sortByCampaign => 'Par campagne';

  @override
  String get noCampaignsForPrayerTime =>
      'Choisissez une campagne pour vous inscrire à un moment de prière.';

  @override
  String reminderNotificationBodyForGroup(String name) {
    return 'Ouvrez Prayer.Tools pour prier pour $name.';
  }

  @override
  String prayForNextGroup(String name) {
    return 'Prier pour $name';
  }

  @override
  String get map => 'Carte';

  @override
  String get filters => 'Filtres';

  @override
  String get allLanguages => 'Toutes les langues';

  @override
  String get allStatuses => 'Tous les statuts';

  @override
  String nSelected(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sélectionnés',
      one: '1 sélectionné',
      zero: 'Aucune sélection',
    );
    return '$_temp0';
  }

  @override
  String get clear => 'Effacer';

  @override
  String get done => 'OK';

  @override
  String get clearFilters => 'Effacer les filtres';

  @override
  String get chooseDay => 'Choisissez un jour';

  @override
  String dayNumber(int day) {
    return 'Jour $day';
  }

  @override
  String dayOfTotal(int day, int total) {
    return 'Jour $day sur $total';
  }

  @override
  String dayLocked(int day) {
    return 'Jour $day, pas encore ouvert';
  }

  @override
  String dayPrayed(int day) {
    return 'Jour $day, prié';
  }

  @override
  String get startsTomorrow => 'Commence demain';

  @override
  String startsInDays(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Commence dans $days jours',
    );
    return '$_temp0';
  }

  @override
  String get campaignNotStartedTitle =>
      'Cette campagne n\'a pas encore commencé';

  @override
  String campaignNotStartedTomorrow(String date) {
    return 'Elle commence le $date, demain. Sa première prière sera ici ce jour-là.';
  }

  @override
  String campaignNotStartedBody(String date, num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'dans $days jours',
    );
    return 'Elle commence le $date, $_temp0. Sa première prière sera ici ce jour-là.';
  }

  @override
  String get campaignNotStartedBodyUndated =>
      'Sa première prière sera ici le jour où elle commence.';

  @override
  String get seeCampaignDetails => 'Voir la campagne';

  @override
  String campaignEndedNote(String date) {
    return 'Cette campagne s\'est terminée le $date. Vous pouvez toujours lire ses prières.';
  }

  @override
  String get campaignEndedNoteUndated =>
      'Cette campagne est terminée. Vous pouvez toujours lire ses prières.';

  @override
  String get campaignFinishedNote =>
      'Vous avez prié chaque jour de cette campagne. Vous pouvez relire les prières ici.';

  @override
  String get details => 'Détails';

  @override
  String get landingTab => 'Campagne';

  @override
  String get aboutTab => 'À propos';

  @override
  String get campaignType => 'Type';

  @override
  String get allTypes => 'Tous les types';

  @override
  String get templateRamadan => 'Ramadan';

  @override
  String get templateCrisis => 'Crise';

  @override
  String get templateOngoing => 'En continu';

  @override
  String get templateOther => 'Autre';

  @override
  String get stateUpcoming => 'À venir';

  @override
  String get stateActive => 'En cours';

  @override
  String get stateEnded => 'Terminée';

  @override
  String get campaignFinished => 'Achevée';

  @override
  String get campaignUnavailable => 'Plus disponible';

  @override
  String get removeCampaign => 'Retirer';

  @override
  String get prayerLanguage => 'Langue';

  @override
  String get prayerLanguageHint =>
      'La langue dans laquelle l\'application et ses prières s\'affichent. Une campagne à laquelle vous avez donné sa propre langue la garde.';

  @override
  String get sameAsApp => 'Comme l\'application';

  @override
  String get sortBy => 'Trier par';

  @override
  String get sortStartingSoonest => 'Début le plus proche';

  @override
  String get sortFurthestFromGoal => 'Le plus loin de l\'objectif';

  @override
  String get sortAlphabetical => 'A–Z';

  @override
  String startsOn(String date) {
    return 'Commence le $date';
  }

  @override
  String endedOn(String date) {
    return 'Terminée le $date';
  }

  @override
  String liveUntil(String date) {
    return 'En cours · jusqu\'au $date';
  }

  @override
  String get liveNow => 'En cours';

  @override
  String get startAnyDay => 'Commencez quand vous voulez';

  @override
  String progressPeople(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n personnes engagées à prier',
      one: '$n personne engagée à prier',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleUpcoming(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n personnes inscrites',
      one: '$n personne inscrite',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleEnded(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n personnes ont prié',
      one: '$n personne a prié',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleTarget(String n, String target) {
    return '$n sur $target personnes engagées à prier';
  }

  @override
  String progressPeopleTargetUpcoming(String n, String target) {
    return '$n sur $target personnes inscrites';
  }

  @override
  String progressPeopleTargetEnded(String n, String target) {
    return '$n sur $target personnes ont prié';
  }

  @override
  String progressPrayerTime(String minutes, String target) {
    return '$minutes sur $target de prière chaque jour';
  }

  @override
  String progressCoverage(String percent) {
    return '$percent % du temps couvert par la prière';
  }

  @override
  String weekNumber(String n) {
    return 'Semaine $n';
  }

  @override
  String weekOfTotal(String n, String total) {
    return 'Semaine $n sur $total';
  }

  @override
  String monthNumber(String n) {
    return 'Mois $n';
  }

  @override
  String monthOfTotal(String n, String total) {
    return 'Mois $n sur $total';
  }

  @override
  String daysLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n jours restants',
      one: '$n jour restant',
    );
    return '$_temp0';
  }

  @override
  String weeksLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n semaines restantes',
      one: '$n semaine restante',
    );
    return '$_temp0';
  }

  @override
  String monthsLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n mois restants',
      one: '$n mois restant',
    );
    return '$_temp0';
  }

  @override
  String get lastDay => 'Dernier jour';

  @override
  String get lastWeek => 'Dernière semaine';

  @override
  String get lastMonth => 'Dernier mois';

  @override
  String sinceDate(String date) {
    return 'Depuis le $date';
  }

  @override
  String peoplePrayingNow(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n personnes prient en ce moment',
      one: '$n personne prie en ce moment',
    );
    return '$_temp0';
  }

  @override
  String get landingGoalTitle => 'Notre progression';

  @override
  String get landingWhyTitle => 'Pourquoi nous prions';

  @override
  String get landingAboutTitle => 'À propos de cette campagne';

  @override
  String get landingAboutTitleRamadan => 'À propos du Ramadan';

  @override
  String get landingStoriesTitle => 'Témoignages';

  @override
  String get landingHowTitle => 'Comment ça marche';

  @override
  String get landingSignupTitle => 'S\'inscrire pour prier';

  @override
  String get landingSignupIntro =>
      'Choisissez un moment pour prier et recevez des rappels.';

  @override
  String get landingTodayTitle => 'La prière du jour';

  @override
  String get continuePraying => 'Continuer la lecture et prier';

  @override
  String get landingShareTitle => 'Invitez d\'autres personnes à prier';

  @override
  String get landingShareBody =>
      'La prière grandit quand des amis prient ensemble. Partagez cette campagne avec quelqu\'un qui aimerait se joindre à vous.';

  @override
  String get landingContactTitle => 'Nous contacter';

  @override
  String get landingContactBody =>
      'Une question sur cette campagne, ou une coquille dans le guide de prière ? Envoyez-nous un message.';

  @override
  String get landingSideNow => 'Aussi en ce moment';

  @override
  String get landingSideSoon => 'Bientôt';

  @override
  String get storyAnonymous => 'Anonyme';

  @override
  String signedUpSince(num count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes se sont inscrites depuis le $date',
      one: '1 personne s\'est inscrite depuis le $date',
    );
    return '$_temp0';
  }

  @override
  String get aboutTogetherTitle => 'Pourquoi prier ensemble';

  @override
  String get aboutPrayerToolsTitle => 'Pourquoi Prayer.Tools';

  @override
  String get aboutPrayerToolsBody =>
      'Prayer.Tools existe pour faire des disciples par la prière. La prière transforme les personnes et les lieux pour lesquels nous prions, et elle nous transforme pendant que nous prions. Nous avons créé les campagnes de prière pour que toute personne qui porte à cœur un peuple, un lieu ou un événement puisse rassembler d\'autres personnes pour prier, et les aider à prier de façon biblique et stratégique.\n\nPrayer.Tools est gratuit pour toutes les campagnes. Il fonctionne selon une économie du ciel : des personnes donnent leur temps, leurs compétences et leur argent pour que d\'autres puissent utiliser ces outils gratuitement, comme nous avons reçu gratuitement (Matthieu 10.8). Si ces outils vous aident à prier, vous pouvez y participer en donnant.';

  @override
  String get betweenThanks => 'Merci d\'avoir prié';

  @override
  String get betweenEnded => 'Cette campagne a pris fin.';

  @override
  String get betweenCtaDefault => 'Continuer';

  @override
  String betweenKeepPraying(String campaign) {
    return 'Continuez à prier avec $campaign';
  }

  @override
  String betweenStillPraying(String campaign) {
    return 'Vous priez toujours avec $campaign.';
  }

  @override
  String get betweenGuide => 'Lire le guide de prière';

  @override
  String get betweenResults => 'Résultats finaux';

  @override
  String betweenAgainTitle(String campaign) {
    return '$campaign reprend';
  }

  @override
  String get betweenNotifyTitle =>
      'Me prévenir lorsque cette campagne reprendra';

  @override
  String get betweenNotifyButton => 'Me prévenir';

  @override
  String get notifyAsked =>
      'Nous enverrons une notification sur ce téléphone lorsqu’elle reprendra.';

  @override
  String get notifyAskedEmail =>
      'Nous vous enverrons une notification et un e-mail lorsqu’elle reprendra.';

  @override
  String get notifyAddEmail => 'Me prévenir aussi par e-mail';

  @override
  String notifyEmailNote(String email, String site) {
    return 'Nous écrirons aussi à $email, et $site pourra vous envoyer ses nouvelles.';
  }

  @override
  String notifyEmailIntro(String site) {
    return 'Nous vous écrirons lorsque cette campagne reprendra, et $site pourra vous envoyer ses nouvelles. Votre e-mail vous connecte aussi, pour conserver vos campagnes et vos prières.';
  }

  @override
  String get notifyOffline =>
      'Impossible d’envoyer votre demande. Vérifiez votre connexion et réessayez.';

  @override
  String get notifyFailed =>
      'Votre demande n’a pas pu être envoyée. Réessayez plus tard.';

  @override
  String get openCampaign => 'En savoir plus';

  @override
  String get feedback => 'Avis';

  @override
  String get sendFeedback => 'Envoyer un avis';

  @override
  String get feedbackIntro =>
      'Un problème ou une idée ? Dites-le à l\'équipe Prayer.Tools.';

  @override
  String get feedbackProblem => 'Problème';

  @override
  String get feedbackIdea => 'Idée';

  @override
  String get feedbackProblemLabel => 'Qu\'est-ce qui n\'a pas marché ?';

  @override
  String get feedbackIdeaLabel => 'Quelle est votre idée ?';

  @override
  String get feedbackYourName => 'Votre nom';

  @override
  String get feedbackYourEmail => 'Votre e-mail (facultatif)';

  @override
  String get feedbackEmailHint => 'Pour que nous puissions vous répondre';

  @override
  String get feedbackSend => 'Envoyer';

  @override
  String get feedbackScreenshot => 'Capture de cet écran';

  @override
  String get feedbackIncludeScreenshot => 'Joindre une capture d\'écran';

  @override
  String get feedbackScreenshotHint => 'De l\'écran où vous étiez';

  @override
  String get feedbackDetailsIncluded =>
      'La version de l\'application, le modèle de l\'appareil et l\'écran où vous étiez sont envoyés avec votre message, pour nous aider à l\'examiner.';

  @override
  String get feedbackSent => 'Merci ! Votre avis a été envoyé.';

  @override
  String get feedbackOffline =>
      'Impossible d\'envoyer votre avis. Vérifiez votre connexion et réessayez.';

  @override
  String get feedbackTooMany =>
      'Vous en avez envoyé plusieurs en peu de temps. Veuillez réessayer dans une minute.';

  @override
  String get feedbackInvalidEmail => 'Veuillez vérifier votre adresse e-mail.';

  @override
  String get feedbackFailed =>
      'Impossible d\'envoyer votre avis. Veuillez réessayer plus tard.';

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
  String get landingHowStep1 => 'S\'inscrire pour prier';

  @override
  String get landingHowStep2 => 'Recevoir des rappels';

  @override
  String get landingHowStep3 => 'Prendre du temps pour prier';

  @override
  String get landingHowStep4 => 'Rencontrer Dieu dans la prière';

  @override
  String get reportCampaign => 'Signaler cette campagne';

  @override
  String reportIntro(String name) {
    return 'Dites à l\'équipe Prayer.Tools ce qui ne va pas avec $name. Elle examinera le problème.';
  }

  @override
  String get reportReason => 'Pourquoi la signalez-vous ?';

  @override
  String get reportNotPrayer => 'Pas une vraie campagne de prière';

  @override
  String get reportHarmful => 'Contenu offensant ou nuisible';

  @override
  String get reportSpam => 'Spam ou arnaque';

  @override
  String get reportOther => 'Autre chose';

  @override
  String get reportNote => 'Autre chose à nous signaler ? (facultatif)';

  @override
  String get reportNoteRequired => 'Quel est le problème ?';

  @override
  String get reportSend => 'Envoyer le signalement';

  @override
  String get reportSent => 'Merci. Votre signalement a été envoyé.';

  @override
  String get reportOffline =>
      'Impossible d\'envoyer votre signalement. Vérifiez votre connexion et réessayez.';

  @override
  String get reportFailed =>
      'Impossible d\'envoyer votre signalement. Veuillez réessayer plus tard.';

  @override
  String get giveToPrayerTools => 'Faire un don à Prayer.Tools';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get couldNotOpenLink =>
      'Impossible d\'ouvrir la page. Vérifiez votre connexion et réessayez.';

  @override
  String get signOut => 'Se déconnecter';

  @override
  String signOutConfirm(String email) {
    return 'Se déconnecter de $email ?\n\nVos campagnes, vos moments de prière et vos prières restent sur votre compte. Ce téléphone repart du début, et ses rappels s\'arrêtent jusqu\'à ce que vous vous reconnectiez.';
  }

  @override
  String get signOutOffline =>
      'Impossible de vous déconnecter. Vérifiez votre connexion et réessayez, pour ne rien perdre de ce qui attend d\'être envoyé.';

  @override
  String get signOutFailed =>
      'Impossible de vous déconnecter. Veuillez réessayer plus tard.';

  @override
  String get downloadMyData => 'Télécharger mes données';

  @override
  String get downloadMyDataFailed =>
      'Impossible de télécharger vos données. Vérifiez votre connexion et réessayez.';

  @override
  String get deleteMyAccount => 'Supprimer mon compte';

  @override
  String get deleteAccountConfirmTitle => 'Supprimer votre compte ?';

  @override
  String get deleteAccountConfirmBody =>
      'Cela supprime votre nom, votre e-mail et vos rappels de toutes les campagnes. Les prières que vous avez faites comptent toujours dans les totaux de chaque campagne, mais ne sont plus liées à vous. Cette action est irréversible.';

  @override
  String deleteAccountKeepsChampion(String sites) {
    return 'Votre compte reste, car vous êtes responsable de $sites.';
  }

  @override
  String get deleteAccountKeepsAdmin =>
      'Votre compte reste, car vous l’utilisez aussi pour vous connecter à l’application d’administration de Prayer.Tools.';

  @override
  String get deleteAccountFailed =>
      'Impossible de supprimer votre compte. Vérifiez votre connexion et réessayez.';

  @override
  String get accountDeleted => 'Vos données ont été supprimées.';

  @override
  String get accountDeletedKeptOperator =>
      'Vos données ont été supprimées. Votre compte est conservé, car vous êtes opérateur de Prayer.Tools.';

  @override
  String get accountDeletedKeptTeam =>
      'Vos données ont été supprimées. Votre compte est conservé, car vous faites partie de l’équipe d’une campagne. Vous pouvez le supprimer depuis la page de votre compte dans l\'application d\'administration.';

  @override
  String get accountDeletedKeptAdminSignIn =>
      'Vos données ont été supprimées. Votre compte est conservé, car vous vous connectez avec lui à l\'application d\'administration par mot de passe ou avec Apple. Vous pouvez le supprimer depuis la page de votre compte dans l\'application d\'administration.';

  @override
  String get accountDeletedKeptRecords =>
      'Vos données ont été supprimées. Votre compte est conservé, car des fiches que vous avez créées dans l’équipe d’une campagne y font encore référence.';

  @override
  String timeThereAndHere(String time, String place, String localTime) {
    return '$time à $place · $localTime ici';
  }

  @override
  String get prayerTimesEnded => 'Vos moments de prière sont terminés';

  @override
  String get signUpForMore => 'S\'inscrire à d\'autres moments de prière';

  @override
  String get leaveThisCampaign => 'Quitter cette campagne';

  @override
  String renewTitle(String name) {
    return 'Continuer à prier pour $name ?';
  }

  @override
  String get renewBody =>
      'Vos moments de prière sont terminés. Inscrivez-vous à d\'autres pour continuer à prier, ou quittez la campagne. Ce que vous avez prié reste dans vos campagnes passées.';

  @override
  String get renewNotificationBody =>
      'Vos moments de prière sont terminés. Inscrivez-vous à d\'autres, ou quittez la campagne.';

  @override
  String leftCampaign(String name) {
    return 'Vous avez quitté $name.';
  }

  @override
  String get switchCampaign => 'Choisissez une campagne pour laquelle prier';

  @override
  String sharePromptBody(String name) {
    return 'Merci de prier pour $name. Qui d\'autre pourrait prier avec vous ? Invitez-les à vous rejoindre.';
  }

  @override
  String get statsTitle => 'La prière jusqu\'ici';

  @override
  String get statsPeople => 'Personnes engagées à prier';

  @override
  String get statsSignedUpTotal => 'Inscrits depuis le début';

  @override
  String get statsCommitments => 'Moments de prière';

  @override
  String get statsPrayers => 'Prières';

  @override
  String get statsMinutes => 'Temps de prière';

  @override
  String get statsTimeCommitted => 'Temps engagé';

  @override
  String get statsGroupPrayers => 'Prières en groupe';

  @override
  String get statsPrayingNow => 'En prière maintenant';

  @override
  String get storyTitle => 'Partagez un témoignage ou vos commentaires';

  @override
  String storyIntro(String site) {
    return 'Dieu a-t-il répondu à une prière, ou se passe-t-il quelque chose que vous aimeriez partager ? Racontez-le à l\'équipe de $site.';
  }

  @override
  String get storyLabel => 'Votre témoignage';

  @override
  String get storyPermissions =>
      'Comment votre témoignage peut-il être utilisé ?';

  @override
  String get storyMayPublish => 'Cette campagne peut publier ce témoignage';

  @override
  String get storyMayPlatform =>
      'Prayer.Tools peut utiliser ce témoignage dans ses communications';

  @override
  String get storyNameChoice => 'S\'il est partagé';

  @override
  String get storyKeepAnonymous => 'Rester anonyme';

  @override
  String get storyUseName => 'Utiliser mon nom';

  @override
  String get storySend => 'Envoyer le témoignage';

  @override
  String get storyDone => 'Merci d\'avoir partagé votre témoignage !';

  @override
  String contactIntro(String site) {
    return 'Écrivez à l\'équipe de $site. Elle vous répondra par e-mail.';
  }

  @override
  String get contactMessage => 'Message';

  @override
  String get contactSend => 'Envoyer le message';

  @override
  String get contactDone =>
      'Merci ! Votre message a été envoyé. L\'équipe vous répondra par e-mail.';

  @override
  String get signupContactInfo => 'Coordonnées';

  @override
  String get signupFirstName => 'Prénom';

  @override
  String get signupWithApple => 'S\'inscrire avec Apple';

  @override
  String get signupWithGoogle => 'S\'inscrire avec Google';

  @override
  String get signupConsentTitle => 'Restons en contact (facultatif)';

  @override
  String consentSiteUpdates(String site) {
    return 'Recevoir des nouvelles de $site';
  }

  @override
  String get consentPlatformNews =>
      'Recevez des nouvelles de Prayer.Tools, ainsi que des communications occasionnelles de GospelAmbition.org';

  @override
  String get requiredQuestions =>
      'Veuillez répondre aux questions obligatoires.';

  @override
  String get questionRequired => 'Obligatoire';

  @override
  String get chooseOption => 'Choisir…';

  @override
  String get optionalHint => 'Facultatif';

  @override
  String get commitmentTitle => 'Engagement de prière';

  @override
  String get whenWillYouPray => 'Quand allez-vous prier ?';

  @override
  String get howLongWillYouPray => 'Combien de temps allez-vous prier ?';

  @override
  String get howOften => 'À quelle fréquence ?';

  @override
  String get dailyOption => 'Tous les jours';

  @override
  String get datesOption => 'Choisir des dates et heures';

  @override
  String stepOf(String step, String total) {
    return 'Étape $step sur $total';
  }

  @override
  String get pickSlots =>
      'Choisir des dates précises dans le calendrier de prière';

  @override
  String get pickTime => 'Heure';

  @override
  String get pickDate => 'Date';

  @override
  String get timeOfDay => 'Moment de la journée';

  @override
  String get overnight => 'Nuit';

  @override
  String get morning => 'Matin';

  @override
  String get afternoon => 'Après-midi';

  @override
  String get evening => 'Soir';

  @override
  String get slotOpen => 'À couvrir';

  @override
  String get slotCovered => 'Couvert';

  @override
  String get slotSelected => 'Votre choix';

  @override
  String get slotCountKey => 'Personnes inscrites';

  @override
  String get noUpcomingTimes =>
      'Aucun créneau de prière à venir n’est disponible.';

  @override
  String get pickedTimes => 'Créneaux choisis dans le calendrier';

  @override
  String get prayerSchedule => 'Votre horaire de prière';

  @override
  String timesShownIn(String tz) {
    return 'Heures affichées en $tz';
  }

  @override
  String peopleInSlot(String n) {
    return '$n personnes en prière';
  }

  @override
  String get todayLabel => 'aujourd’hui';

  @override
  String get statsTab => 'Statistiques';

  @override
  String get seeTheStats => 'Voir les statistiques';

  @override
  String get shareYourStory => 'Partagez votre histoire';

  @override
  String reportSignedInEmail(String email) {
    return 'Si nous devons répondre, nous écrirons à $email.';
  }

  @override
  String get reportConfidential =>
      'Seule l\'équipe de Prayer.Tools voit votre signalement et votre adresse e-mail. Les organisateurs de la campagne ne les voient pas. Si nous utilisons les signalements à d\'autres fins, nous retirons d\'abord vos informations.';

  @override
  String get signUpWithEmail => 'S\'inscrire par e-mail';

  @override
  String get signupStepBody =>
      'Inscrivez-vous pour garder vos campagnes sur tous vos téléphones et recevoir des nouvelles de l\'équipe. Vous pouvez aussi passer cette étape.';

  @override
  String get campaignUnsubscribed => 'Désinscrit';

  @override
  String get rejoinCampaign => 'Recommencer';

  @override
  String get prayerTimePaused => 'En pause';

  @override
  String get pausePrayerTime => 'Mettre ce moment de prière en pause';

  @override
  String get resumePrayerTime => 'Reprendre ce moment de prière';

  @override
  String get stopPrayerTime => 'Arrêter ce moment de prière';

  @override
  String get prayerTimePausedNote =>
      'En pause : aucun rappel sur ce téléphone ni par e-mail jusqu\'à ce que vous le repreniez.';

  @override
  String get phoneRemindersOn => 'Rappels sur ce téléphone : activés';

  @override
  String get phoneRemindersOff => 'Rappels sur ce téléphone : désactivés';

  @override
  String get emailRemindersOn => 'Rappels par e-mail : activés';

  @override
  String get emailRemindersOff => 'Rappels par e-mail : désactivés';

  @override
  String get changeNotifications => 'Modifier les notifications';

  @override
  String get appNotificationsOff =>
      'Les notifications sont désactivées dans cette application : vos rappels de prière ne s\'afficheront pas.';

  @override
  String get turnOn => 'Activer';

  @override
  String get notificationsOnThisPhone => 'Notifications sur ce téléphone';

  @override
  String get prayerRemindersOnThisPhone => 'Rappels de prière et messages';

  @override
  String get prayerRemindersOnThisPhoneHelp =>
      'Des rappels à vos moments de prière et des messages des campagnes que vous suivez. Pour arrêter les rappels d\'un moment de prière, mettez-le en pause.';

  @override
  String get campaignEmailsHeading =>
      'Les campagnes qui vous écrivent par e-mail';

  @override
  String get campaignEmailsAll => 'Toutes les campagnes';

  @override
  String get campaignEmailsNone =>
      'Quand vous suivrez une campagne, vous pourrez choisir ici si elle vous écrit par e-mail.';

  @override
  String get campaignEmailsAddEmail =>
      'Connectez-vous avec votre adresse e-mail pour recevoir aussi les rappels de prière par e-mail.';

  @override
  String get addToCalendar => 'Ajouter au calendrier';

  @override
  String get calendarUnavailable => 'Impossible d\'ouvrir votre calendrier.';

  @override
  String get nameSaved => 'Votre nom a été enregistré.';

  @override
  String get changeEmail => 'Changer d\'e-mail';

  @override
  String get newEmailAddress => 'Nouvelle adresse e-mail';

  @override
  String changeEmailConfirmFirst(String email) {
    return 'Confirmez d\'abord qu\'il s\'agit bien de vous : saisissez le code à 6 chiffres envoyé à $email.';
  }

  @override
  String emailChanged(String email) {
    return 'Votre adresse e-mail est maintenant $email.';
  }

  @override
  String get accountEmailInAdmin =>
      'L’adresse e-mail de ce compte se modifie dans l’application d’administration.';

  @override
  String get openMyPrayerOnWeb => 'Ouvrir « Ma prière » sur le web';

  @override
  String get couldNotSend => 'Envoi impossible. Veuillez réessayer plus tard.';

  @override
  String get couldNotSendOffline =>
      'Envoi impossible. Vérifiez votre connexion et réessayez.';

  @override
  String get couldNotLoadTimes =>
      'Impossible de charger les temps de prière. Vérifiez votre connexion et réessayez.';

  @override
  String get signedUpTitle => 'Vous êtes inscrit';

  @override
  String get signedUpThanks => 'Merci de vous joindre à nous dans la prière !';

  @override
  String calendarFromPrayerTimes(String screen) {
    return 'Pour ajouter une date à votre calendrier, ouvrez-la dans « $screen ».';
  }
}
