// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Focus: Study Mate';

  @override
  String get tabFocus => 'Concentration';

  @override
  String get tabWorld => 'Mon monde';

  @override
  String get tabStats => 'Statistiques';

  @override
  String get tabSettings => 'Réglages';

  @override
  String get phaseFocus => 'Concentration';

  @override
  String get phaseShortBreak => 'Pause courte';

  @override
  String get phaseLongBreak => 'Pause longue';

  @override
  String get start => 'Démarrer';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Reprendre';

  @override
  String get giveUp => 'Abandonner';

  @override
  String get skipBreak => 'Passer la pause';

  @override
  String pausesLeft(int count) {
    return 'Encore $count pauses';
  }

  @override
  String get noPausesLeft => 'Plus de pauses, tu peux le faire !';

  @override
  String pausedHint(int minutes) {
    return 'En pause. Reviens dans $minutes min, sinon la dernière nouveauté de ton monde va faner.';
  }

  @override
  String growing(String name) {
    return 'En croissance : $name';
  }

  @override
  String get giveUpTitle => 'Abandonner cette session ?';

  @override
  String get giveUpBody =>
      'La dernière nouveauté de ton monde va un peu faner. Une séance terminée la ranime.';

  @override
  String get giveUpGraceBody => 'Tu viens de commencer, rien ne fanera.';

  @override
  String get keepGoing => 'Continuer';

  @override
  String get giveUpConfirm => 'Abandonner';

  @override
  String get sessionDoneTitle => 'Session terminée !';

  @override
  String rewardMinutes(int minutes) {
    return '+$minutes min d\'étude';
  }

  @override
  String rewardCoins(int coins) {
    return '+$coins pièces';
  }

  @override
  String newLevelUnlocked(String name) {
    return 'Nouveau débloqué : $name';
  }

  @override
  String get revived => 'Tout ce qui avait fané est de nouveau frais ✨';

  @override
  String get wiltedTitle => 'Ta dernière création s\'est un peu abîmée';

  @override
  String get notWiltedTitle => 'Session terminée';

  @override
  String get pauseTooLongTitle => 'La pause était trop longue';

  @override
  String get breakDoneTitle => 'Fin de la pause';

  @override
  String get breakDoneBody => 'Prêt pour une nouvelle session ?';

  @override
  String get startBreak => 'Commencer la pause';

  @override
  String get startFocus => 'Commencer la concentration';

  @override
  String get ok => 'OK';

  @override
  String get notifFocusTitle => 'Session de concentration terminée 🎉';

  @override
  String get notifFocusBody =>
      'Séance terminée, ton monde a grandi. C’est l’heure de la pause !';

  @override
  String get notifBreakTitle => 'Fin de la pause';

  @override
  String get notifBreakBody => 'Faisons pousser quelque chose de nouveau.';

  @override
  String get motivationDone0 => 'Bravo, un pas de plus ! 🌟';

  @override
  String get motivationDone1 => 'Ton monde te remercie 🌍';

  @override
  String get motivationDone2 => 'La concentration te va bien ✨';

  @override
  String get motivationDone3 => 'Petites sessions, grands rêves 💪';

  @override
  String get motivationDone4 => 'Tu étais là, c\'est ce qui compte 💛';

  @override
  String get motivationWilt0 => 'Tu étais à mi-chemin 💫 Une séance de plus ?';

  @override
  String get motivationWilt1 =>
      'Tout le monde a besoin d\'une pause. Reviens quand tu es prêt 💛';

  @override
  String get motivationWilt2 =>
      'Pas d\'inquiétude, elle brillera à nouveau à la prochaine séance 🌸';

  @override
  String get motivationWilt3 =>
      'Toi de demain remerciera toi d\'aujourd\'hui d\'avoir réessayé ✨';

  @override
  String get motivationWilt4 =>
      'Les petits pas comptent aussi. On en essaie une plus courte ? 🐢';

  @override
  String get chooseThemeTitle => 'Choisis ton monde';

  @override
  String get chooseThemeBody =>
      'Que veux-tu faire pousser pendant que tu étudies ? Tu peux changer à tout moment.';

  @override
  String get continueBtn => 'Continuer';

  @override
  String coins(int coins) {
    return '$coins pièces';
  }

  @override
  String themeMinutes(int minutes) {
    return '$minutes min dans ce monde';
  }

  @override
  String get changeTheme => 'Changer de monde';

  @override
  String get levels => 'Niveaux';

  @override
  String get myCollection => 'Ma collection';

  @override
  String get emptyCollection =>
      'Termine une session de concentration pour faire pousser le premier !';

  @override
  String unlockWithTime(int minutes) {
    return 'Débloqué à $minutes min';
  }

  @override
  String buyFor(int price) {
    return '$price 🪙';
  }

  @override
  String get selected => 'Sélectionné';

  @override
  String get select => 'Choisir';

  @override
  String get notEnoughCoins =>
      'Pas encore assez de pièces, continue d\'étudier !';

  @override
  String unlocked(String name) {
    return 'Débloqué : $name';
  }

  @override
  String get statsToday => 'Aujourd\'hui';

  @override
  String get statsWeek => 'Cette semaine';

  @override
  String get statsTotal => 'Total';

  @override
  String get statsStreak => 'Série';

  @override
  String get statsLongest => 'Meilleure série';

  @override
  String get statsSessions => 'Sessions';

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String get last7Days => '7 derniers jours';

  @override
  String get settingsTimer => 'Minuteur';

  @override
  String get focusMinutes => 'Durée de concentration';

  @override
  String get shortBreakMinutes => 'Pause courte';

  @override
  String get longBreakMinutes => 'Pause longue';

  @override
  String get longBreakEvery => 'Pause longue après';

  @override
  String sessionsCount(int count) {
    return '$count sessions';
  }

  @override
  String get settingsAppearance => 'Apparence';

  @override
  String get themeSystem => 'Système';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get languageSystem => 'Langue de l\'appareil';

  @override
  String get settingsAppliesNext =>
      'Les changements du minuteur s\'appliquent à la prochaine session.';

  @override
  String get loading => 'Chargement…';

  @override
  String get errorGeneric => 'Un problème est survenu. Réessaie.';

  @override
  String semanticTimer(int minutes, int seconds) {
    return 'Il reste $minutes minutes $seconds secondes';
  }

  @override
  String get studyInThisWorld => 'Étudier dans ce monde';

  @override
  String get currentWorld => 'Tu es ici';

  @override
  String get lockedDuringSession => 'Impossible à changer pendant une session.';

  @override
  String get buildThis => 'Construire ceci';

  @override
  String get buildingNext => 'Prochaine construction';

  @override
  String get underConstruction => 'En construction';

  @override
  String builtTimes(int count) {
    return 'Construit $count fois';
  }

  @override
  String get notBuiltYet =>
      'Pas encore construit. Construis-le avec une session de concentration !';

  @override
  String openedOn(String date) {
    return 'Ouvert : $date';
  }

  @override
  String minutesOnBuilding(int minutes) {
    return 'Tu as étudié $minutes min pour ceci';
  }

  @override
  String get wiltedBuilding =>
      'Un peu délabré. La prochaine session le répare.';

  @override
  String lockedNeeds(int minutes, int price) {
    return 'S\'ouvre après $minutes min ou pour $price pièces';
  }

  @override
  String get reduceMotion => 'Réduire les animations';

  @override
  String get reduceMotionBody => 'Désactive les animations du monde';

  @override
  String worldSceneLabel(String name, int built, int total) {
    return '$name : $built sur $total obtenus';
  }

  @override
  String get tapThemeToChange => 'Touche pour changer de monde';

  @override
  String get ambientSound => 'Son d\'ambiance';

  @override
  String get ambientSoundBody =>
      'Un léger bourdonnement dans l\'espace, des bulles et de l\'eau sous la mer';

  @override
  String themeRetired(String name, String next) {
    return 'Le monde « $name » a été retiré. Nous t\'avons emmené vers $next ; tes pièces et minutes sont en sécurité.';
  }

  @override
  String get panelExpand => 'Agrandir le panneau';

  @override
  String get panelCollapse => 'Réduire le panneau';

  @override
  String get realSeasons => 'Vraies saisons';

  @override
  String get realSeasonsBody => 'Le verger suit la saison du calendrier';

  @override
  String plantedOn(String date) {
    return 'Planté : $date';
  }

  @override
  String treesOf(int count) {
    return '$count arbres de ce fruit';
  }

  @override
  String get zoneOpened => 'Une nouvelle zone s\'est ouverte !';

  @override
  String get greetingIstanbul => 'Merhaba';

  @override
  String get factIstanbul =>
      'Istanbul est la seule grande ville qui s\'étend sur deux continents.';

  @override
  String get greetingParis => 'Bonjour';

  @override
  String get factParis =>
      'La tour Eiffel grandit d\'environ 15 cm avec la chaleur de l\'été.';

  @override
  String get greetingRome => 'Ciao';

  @override
  String get factRome =>
      'Des milliers d\'euros en pièces sont jetés chaque jour dans la fontaine de Trevi.';

  @override
  String get greetingTokyo => 'Konnichiwa';

  @override
  String get factTokyo =>
      'Tokyo est l\'agglomération la plus peuplée du monde.';

  @override
  String get greetingCairo => 'Marhaba';

  @override
  String get factCairo =>
      'Les pyramides de Gizeh sont la seule merveille du monde antique encore debout.';

  @override
  String get greetingNewYork => 'Hello';

  @override
  String get factNewYork => 'Plus de 800 langues sont parlées à New York.';

  @override
  String get greetingRio => 'Olá';

  @override
  String get factRio => 'Le Christ Rédempteur a été achevé en 1931.';

  @override
  String get greetingSydney => 'G\'day';

  @override
  String get factSydney =>
      'Le toit de l\'Opéra est couvert de plus d\'un million de tuiles.';

  @override
  String get passport => 'Passeport';

  @override
  String get passportHint =>
      'Chaque session s\'envole vers une ville et ajoute un tampon.';

  @override
  String localTime(String time) {
    return 'Heure locale $time';
  }

  @override
  String visitedOn(String date) {
    return 'Visité : $date';
  }

  @override
  String minutesInCity(int minutes) {
    return 'Tu as étudié $minutes min ici';
  }

  @override
  String get notVisitedYet => 'Pas encore visité';

  @override
  String get backToMap => 'Retour à la carte';

  @override
  String flyingTo(String name) {
    return 'En vol vers : $name';
  }

  @override
  String get mapPacific => 'Océan Pacifique';

  @override
  String get mapAtlantic => 'Océan Atlantique';

  @override
  String get mapIndian => 'Océan Indien';

  @override
  String get mapArctic => 'Océan Arctique';

  @override
  String get mapSouthern => 'Océan Austral';

  @override
  String get mapNorthAmerica => 'Amérique du Nord';

  @override
  String get mapSouthAmerica => 'Amérique du Sud';

  @override
  String get mapEurope => 'Europe';

  @override
  String get mapAfrica => 'Afrique';

  @override
  String get mapAsia => 'Asie';

  @override
  String get mapOceania => 'Océanie';

  @override
  String get mapAntarctica => 'Antarctique';

  @override
  String get passportCityStamps => 'Tampons des villes';

  @override
  String get passportSpecialStamps => 'Tampons spéciaux';

  @override
  String get passportSpecialHint =>
      'Gagnés selon ta façon de voyager. Touche-en un pour savoir comment.';

  @override
  String get stampLocked => 'Pas encore obtenu';

  @override
  String stampEarnedOn(String date) {
    return 'Obtenu le $date';
  }

  @override
  String newSpecialStamp(String name) {
    return 'Nouveau tampon spécial : $name';
  }

  @override
  String get statFlights => 'Vols';

  @override
  String get statDistance => 'Distance';

  @override
  String get statCities => 'Villes';

  @override
  String get statContinents => 'Continents';

  @override
  String kmShort(String km) {
    return '$km km';
  }

  @override
  String get stampFirstFlight => 'Premier vol';

  @override
  String get stampFirstFlightHow =>
      'Envole-toi pour la première fois vers une nouvelle ville.';

  @override
  String get stampEurope => 'Europe';

  @override
  String get stampEuropeHow => 'Étudie dans une ville européenne.';

  @override
  String get stampAsia => 'Asie';

  @override
  String get stampAsiaHow => 'Étudie dans une ville asiatique.';

  @override
  String get stampAfrica => 'Afrique';

  @override
  String get stampAfricaHow => 'Étudie dans une ville africaine.';

  @override
  String get stampNorthAmerica => 'Amérique du Nord';

  @override
  String get stampNorthAmericaHow => 'Étudie dans une ville nord-américaine.';

  @override
  String get stampSouthAmerica => 'Amérique du Sud';

  @override
  String get stampSouthAmericaHow => 'Étudie dans une ville sud-américaine.';

  @override
  String get stampOceania => 'Océanie';

  @override
  String get stampOceaniaHow => 'Étudie dans une ville d\'Océanie.';

  @override
  String get stampEquator => 'Passage de l\'équateur';

  @override
  String get stampEquatorHow => 'Vole d\'un hémisphère à l\'autre.';

  @override
  String get stampLongHaul => 'Long-courrier';

  @override
  String get stampLongHaulHow => 'Fais un seul vol de 8 000 km ou plus.';

  @override
  String get stampNightLanding => 'Atterrissage de nuit';

  @override
  String get stampNightLandingHow =>
      'Atterris dans une ville quand il y fait nuit.';

  @override
  String get stampHomecoming => 'Retour au bercail';

  @override
  String get stampHomecomingHow => 'Reviens à Istanbul après un voyage.';

  @override
  String get stampExplorer => 'Explorateur';

  @override
  String get stampExplorerHow => 'Vole 10 000 km au total.';

  @override
  String get stampAroundTheWorld => 'Tour du monde';

  @override
  String get stampAroundTheWorldHow =>
      'Vole 40 075 km au total, un tour de l\'équateur.';

  @override
  String get stampFrequentFlyer => 'Grand voyageur';

  @override
  String get stampFrequentFlyerHow => 'Fais 10 vols.';

  @override
  String get stampGoldFlyer => 'Voyageur or';

  @override
  String get stampGoldFlyerHow => 'Fais 25 vols.';

  @override
  String get stampWorldTour => 'Tour du monde terminé';

  @override
  String get stampWorldTourHow => 'Visite toutes les villes du circuit.';

  @override
  String get tabTogether => 'Ensemble';

  @override
  String get togetherTitle => 'Étudier ensemble';

  @override
  String get togetherSubtitle =>
      'Concentre-toi en même temps que tes amis. Les salles ne s\'ouvrent qu\'avec un code d\'invitation.';

  @override
  String get cafeCardTitle => 'Étudier au café';

  @override
  String get cafeCardBody => 'Choisis la concentration, la pause et les tours';

  @override
  String get roomRounds => 'Tours';

  @override
  String get flightCardTitle => 'Voler ensemble';

  @override
  String get flightCardBody => 'Choisis un trajet et volez ensemble';

  @override
  String get joinWithCode => 'Rejoindre avec un code';

  @override
  String get codeHint => 'ex. K7P2QM';

  @override
  String get join => 'Rejoindre';

  @override
  String get codeNotFound =>
      'Aucune salle ouverte avec ce code, ou elle est pleine.';

  @override
  String get demoNote =>
      'Aperçu : les autres sont des amis fictifs pour l\'instant. Les vraies salles arriveront avec les comptes.';

  @override
  String get myTable => 'Ma table';

  @override
  String get inviteCode => 'Code d\'invitation';

  @override
  String get codeCopied => 'Code copié';

  @override
  String get startTogether => 'Tout le monde est prêt, c\'est parti';

  @override
  String get waitingHost => 'En attente du lancement par l\'hôte…';

  @override
  String get roomFocus => 'Concentration';

  @override
  String get roomBreak => 'Pause';

  @override
  String get roomLayover => 'Escale';

  @override
  String get roomLeave => 'Quitter';

  @override
  String get roomLeaveTitle => 'Quitter la salle ?';

  @override
  String get roomLeaveBody =>
      'Les autres continuent ; seule ta plante la plus récente fane.';

  @override
  String get flightLeaveTitle => 'Sauter en parachute ?';

  @override
  String get flightLeaveBody =>
      'L\'avion continue ; seule ta plante la plus récente fane.';

  @override
  String get stay => 'Rester';

  @override
  String get roomDoneTitle => 'Vous avez réussi ensemble !';

  @override
  String roomDoneBody(Object minutes, Object coins) {
    return '$minutes min de concentration, $coins pièces gagnées.';
  }

  @override
  String landedIn(Object city) {
    return 'Atterri à $city ! 🛬';
  }

  @override
  String seatsLeft(Object count) {
    return 'Encore $count places';
  }

  @override
  String get planFrom => 'De';

  @override
  String get planTo => 'Vers';

  @override
  String planSummary(Object km, Object minutes) {
    return '$km km · $minutes min de concentration';
  }

  @override
  String planLegs(Object count) {
    return '$count étapes, escales de 10 min entre elles';
  }

  @override
  String get createFlight => 'Créer le vol';

  @override
  String get openTable => 'Ouvrir une table';

  @override
  String get memberLeft => 'parti';

  @override
  String get you => 'Toi';

  @override
  String get passportGroupStamps => 'Tampons de vols en groupe';

  @override
  String get passportGroupHint =>
      'Chaque ville où tu atterris avec des amis tamponne ton passeport.';

  @override
  String newCityStamp(Object city) {
    return '$city a été tamponnée dans ton passeport !';
  }

  @override
  String get statsCalendar => '12 dernières semaines';

  @override
  String get statsHours => 'À quelle heure de la journée ?';

  @override
  String get statsBestDay => 'Meilleur jour';

  @override
  String get statsAverage => 'Moyenne quotidienne';

  @override
  String get statsLess => 'Moins';

  @override
  String get statsMore => 'Plus';

  @override
  String get statsEmptyTitle => 'Pas encore de statistiques';

  @override
  String get statsEmptyBody =>
      'Termine ta première session et ta série, tes graphiques et ton calendrier apparaîtront ici.';

  @override
  String statsStreakHint(int count) {
    return 'Plus longue série : $count jours';
  }

  @override
  String get statsKeepGoing =>
      'Une session aujourd\'hui garde ta série en vie !';

  @override
  String get statsStreakToday => 'Tu as étudié aujourd\'hui, la série continue';

  @override
  String statsDayValue(String day, int minutes) {
    return '$day : $minutes min';
  }

  @override
  String statsHourValue(int hour, int minutes) {
    return '$hour:00 · $minutes min';
  }

  @override
  String get introSkip => 'Passer';

  @override
  String get introNext => 'Suivant';

  @override
  String get introStart => 'C\'est parti';

  @override
  String get intro1Title => 'Concentre-toi, et ton monde grandit';

  @override
  String get intro1Body =>
      'Chaque session ajoute quelque chose à ton monde : un arbre, un animal, un bâtiment, une ville.';

  @override
  String get intro2Title => 'Un petit coup de pouce';

  @override
  String get intro2Body =>
      'Abandonne en cours de route et seule ta plante la plus récente fane. Termine la session suivante et elle revit.';

  @override
  String get intro3Title => 'Étudier ensemble';

  @override
  String get intro3Body =>
      'Concentre-toi avec des amis à une table de café ou dans un vol, avec un minuteur partagé.';

  @override
  String get roomNameTitle => 'Nomme ta salle';

  @override
  String get roomNameHint => 'ex. Salle de lecture';

  @override
  String get roomPresetReading => 'Salle de lecture';

  @override
  String get roomPresetExam => 'Révisions d\'examen';

  @override
  String get roomPresetCode => 'Programmation';

  @override
  String get roomPresetLanguage => 'Pratique des langues';

  @override
  String get roomPresetQuiet => 'Étude silencieuse';

  @override
  String get roomCreate => 'Ouvrir la salle';

  @override
  String get friendsTitle => 'Amis';

  @override
  String get friendsEmpty =>
      'Pas encore d\'amis. Ajoute quelqu\'un avec son code ami.';

  @override
  String get addFriend => 'Ajouter un ami';

  @override
  String get myFriendCode => 'Ton code ami';

  @override
  String get myFriendCodeBody =>
      'Envoie ce code à un ami pour qu\'il puisse t\'ajouter.';

  @override
  String get friendCodeHint => 'Code de ton ami';

  @override
  String friendAdded(String name) {
    return '$name est maintenant ton ami 🎉';
  }

  @override
  String get friendNotFound =>
      'Ce code n\'est pas valide, ou cette personne est déjà dans ta liste.';

  @override
  String get friendOnline => 'En ligne';

  @override
  String get friendOffline => 'Hors ligne';

  @override
  String friendInRoom(String room) {
    return 'Étudie · $room';
  }

  @override
  String get removeFriend => 'Retirer l\'ami';

  @override
  String get poke => 'Faire coucou';

  @override
  String get sendCoffee => 'Offrir un café';

  @override
  String pokeSent(String name) {
    return 'Tu as fait coucou à $name 👉';
  }

  @override
  String pokeWait(String name) {
    return 'Attends un peu, tu viens de faire coucou à $name.';
  }

  @override
  String coffeeSent(String name) {
    return 'Café offert à $name ☕';
  }

  @override
  String eventPoke(String name) {
    return '$name t\'a fait coucou 👉';
  }

  @override
  String eventCoffee(String name) {
    return '$name t\'a offert un café ☕';
  }

  @override
  String eventJoinedRoom(String name, String room) {
    return '$name est entré dans « $room »';
  }

  @override
  String eventFriendAdded(String name) {
    return '$name et toi êtes maintenant amis';
  }

  @override
  String eventMyPoke(String name) {
    return 'Tu as fait coucou à $name';
  }

  @override
  String eventMyCoffee(String name) {
    return 'Tu as offert un café à $name';
  }

  @override
  String get activityTitle => 'Activité';

  @override
  String get activityEmpty =>
      'Rien pour l\'instant. Et si tu faisais coucou à un ami ?';

  @override
  String get pokeBack => 'Répondre au coucou';

  @override
  String get justNow => 'à l\'instant';

  @override
  String minutesAgo(int minutes) {
    return 'il y a $minutes min';
  }

  @override
  String hoursAgo(int hours) {
    return 'il y a $hours h';
  }

  @override
  String get roomSoundOn => 'Activer l\'ambiance';

  @override
  String get roomSoundOff => 'Couper l\'ambiance';

  @override
  String seatsSummary(int count) {
    return '$count étudient';
  }

  @override
  String get colorTheme => 'Thème de couleur';

  @override
  String get paletteSage => 'Sauge';

  @override
  String get paletteLavender => 'Lavande';

  @override
  String get paletteOcean => 'Océan';

  @override
  String get paletteRose => 'Rose';

  @override
  String get paletteAmber => 'Ambre';

  @override
  String get myCharacter => 'Mon personnage';

  @override
  String get editCharacter => 'Modifier ton personnage';

  @override
  String get editCharacterBody =>
      'Choisis tes cheveux, vêtements et accessoires ; c\'est ton apparence au café et dans l\'avion.';

  @override
  String get characterRandom => 'Surprends-moi';

  @override
  String get tabSkin => 'Peau';

  @override
  String get tabHair => 'Cheveux';

  @override
  String get tabClothes => 'Vêtements';

  @override
  String get tabAccessories => 'Accessoires';

  @override
  String get skinTone => 'Teint';

  @override
  String get hairStyle => 'Coiffure';

  @override
  String get hairColor => 'Couleur des cheveux';

  @override
  String get topColor => 'Haut';

  @override
  String get legsColor => 'Pantalon';

  @override
  String get headItem => 'Sur la tête';

  @override
  String get faceItem => 'Sur le visage';

  @override
  String get accessoryColor => 'Couleur de l\'accessoire';

  @override
  String get optionNone => 'Aucun';

  @override
  String get hairShort => 'Courts';

  @override
  String get hairLong => 'Longs';

  @override
  String get hairBun => 'Chignon';

  @override
  String get hairCurly => 'Bouclés';

  @override
  String get hairBob => 'Carré';

  @override
  String get hairPonytail => 'Queue de cheval';

  @override
  String get hairNone => 'Chauve';

  @override
  String get itemCap => 'Casquette';

  @override
  String get itemBeanie => 'Bonnet';

  @override
  String get itemHeadphones => 'Casque audio';

  @override
  String get itemBow => 'Nœud';

  @override
  String get itemGlasses => 'Lunettes';

  @override
  String get itemSunglasses => 'Lunettes de soleil';

  @override
  String get itemBeard => 'Barbe';

  @override
  String get focusSoundTitle => 'Son de concentration';

  @override
  String get focusSoundWorld => 'Son du monde';

  @override
  String get soundOff => 'Désactivé';

  @override
  String get soundNature => 'Nature et bruit';

  @override
  String get soundMusic => 'Musique';

  @override
  String get soundRain => 'Pluie';

  @override
  String get soundForest => 'Forêt';

  @override
  String get soundOcean => 'Vagues';

  @override
  String get soundFire => 'Feu de cheminée';

  @override
  String get soundSpace => 'Espace';

  @override
  String get soundBrown => 'Bruit brun';

  @override
  String get soundCafe => 'Café';

  @override
  String get soundCabin => 'Cabine d\'avion';

  @override
  String get soundPiano => 'Piano calme';

  @override
  String get soundPad => 'Ambiance';

  @override
  String get showWorld => 'Voir mon monde';

  @override
  String get backToFocus => 'Retour à la concentration';

  @override
  String get settingsFocusMode => 'Mode concentration';

  @override
  String get focusFullscreen => 'Concentration plein écran';

  @override
  String get focusFullscreenBody =>
      'Les sessions s\'ouvrent en plein écran avec le minuteur et ce que tu fais pousser';

  @override
  String get strictMode => 'Mode strict';

  @override
  String get strictModeBody =>
      'Quitter l\'app pendant la concentration met fin à la session';

  @override
  String get strictGrace => 'Temps autorisé hors de l\'app';

  @override
  String strictGraceValue(int seconds) {
    return '$seconds s';
  }

  @override
  String get strictFailedTitle => 'Session interrompue';

  @override
  String get strictFailedBody =>
      'Tu as quitté l\'app en mode strict, cette séance ne compte donc pas. Ta dernière création s\'est un peu abîmée.';

  @override
  String get strictNotifTitle => 'Reviens sur Focus: Study Mate !';

  @override
  String strictNotifBody(int seconds) {
    return 'Mode strict actif : reviens dans $seconds secondes ou la session s\'arrête.';
  }

  @override
  String get strictLocked =>
      'Quitter l\'app est désactivé jusqu\'à la fin de la session.';

  @override
  String get inviteFriend => 'Inviter un ami';

  @override
  String inviteMessage(String code) {
    return 'Concentrons-nous ensemble sur Focus: Study Mate ! Ajoute-moi avec mon code : $code';
  }

  @override
  String get messageFriend => 'Message';

  @override
  String get chatHint => 'Écris un message…';

  @override
  String get chatSend => 'Envoyer';

  @override
  String chatEmpty(String name) {
    return 'Dis bonjour à $name 👋';
  }

  @override
  String eventMessage(String name) {
    return '$name t\'a envoyé un message 💬';
  }

  @override
  String get quick1 => 'On révise ! 📚';

  @override
  String get quick2 => 'Tu travailles sur quoi ?';

  @override
  String get quick3 => 'Une pause ? ☕';

  @override
  String get quick4 => 'Tu vas y arriver ! 💪';

  @override
  String get reply1 => 'Bien sûr, je suis partant ! 📚';

  @override
  String get reply2 => 'Des maths, j\'ai presque fini.';

  @override
  String get reply3 => 'Merci, toi aussi ! 💪';

  @override
  String get reply4 => 'Un café après cette session ? ☕';

  @override
  String get parachuteBye => 'On se retrouve au sol ! 🪂';

  @override
  String get parachuteCost =>
      'Concentration interrompue : ta dernière création s\'est un peu abîmée 🥀';

  @override
  String get visitWorld => 'Visiter son monde';

  @override
  String get leaveHeart => 'Laisser un cœur';

  @override
  String get heartSent => 'Cœur envoyé ! ❤️';

  @override
  String get leaderboard => 'Classement';

  @override
  String get rankWeek => 'Cette semaine';

  @override
  String get rankMonth => 'Ce mois-ci';

  @override
  String get rankAll => 'Depuis toujours';

  @override
  String playerLevel(int level) {
    return 'Niveau $level';
  }

  @override
  String levelToNext(int minutes) {
    return '$minutes min avant le niveau suivant';
  }

  @override
  String get rankYou => 'Toi';

  @override
  String rankPlace(int place) {
    return 'Tu es ${place}e';
  }

  @override
  String rankBehind(int minutes, String name) {
    return '$minutes min pour dépasser $name';
  }

  @override
  String get rankLeading => 'Tu es en tête ! Continue 🏆';

  @override
  String get weeklyChampion =>
      'Tu as été le champion de la semaine dernière ! 🏆';

  @override
  String weeklyPodium(int place) {
    return 'Tu as fini ${place}e la semaine dernière ! 🎉';
  }

  @override
  String get weeklyRecap => 'Une nouvelle semaine commence';

  @override
  String weeklyMinutes(int minutes) {
    return 'La semaine dernière, tu t\'es concentré $minutes min.';
  }

  @override
  String weeklyPrize(int coins) {
    return '+$coins 🪙 de récompense';
  }

  @override
  String get weeklyGo => 'Montre-leur encore cette semaine 💪';

  @override
  String get weeklyNice => 'Génial !';

  @override
  String overtaken(String name) {
    return '$name vient de te dépasser ! Lance une session pour reprendre ta place 🔥';
  }

  @override
  String heldNotices(int count) {
    return '$count notifications pendant ta concentration';
  }

  @override
  String get seeAll => 'Voir';

  @override
  String get greetingLondon => 'Hello';

  @override
  String get factLondon =>
      'Big Ben est en fait le nom de la grande cloche de la tour de l\'horloge.';

  @override
  String get greetingMoscow => 'Privet';

  @override
  String get factMoscow =>
      'La cathédrale Saint-Basile compte neuf chapelles, chacune coiffée de son propre dôme.';

  @override
  String get greetingDubai => 'Marhaba';

  @override
  String get factDubai =>
      'La Burj Khalifa est le plus haut bâtiment du monde, avec 828 mètres.';

  @override
  String get greetingAgra => 'Namaste';

  @override
  String get factAgra =>
      'Le marbre blanc du Taj Mahal semble changer de couleur de l\'aube au crépuscule.';

  @override
  String get greetingBeijing => 'Nǐ hǎo';

  @override
  String get factBeijing =>
      'Le Temple du Ciel a été construit sans un seul clou.';

  @override
  String get greetingCapeTown => 'Howzit';

  @override
  String get factCapeTown =>
      'La montagne de la Table est l’une des plus vieilles montagnes de la Terre.';

  @override
  String get greetingAntarctica => 'Brrr!';

  @override
  String get factAntarctica =>
      'L\'Antarctique contient environ 70 % de l\'eau douce de la Terre.';

  @override
  String get greetingMachuPicchu => 'Hola';

  @override
  String get factMachuPicchu =>
      'Machu Picchu a été bâti par les Incas sans mortier.';

  @override
  String get greetingMexico => '¡Hola!';

  @override
  String get factMexico =>
      'À l\'équinoxe, un serpent d\'ombre glisse le long des marches de Chichén Itzá.';

  @override
  String get greetingSanFrancisco => 'Hey there';

  @override
  String get factSanFrancisco =>
      'Le Golden Gate Bridge est peint d’une couleur appelée « orange international ».';

  @override
  String get stampAntarctica => 'Antarctique';

  @override
  String get stampAntarcticaHow => 'Étudie en Antarctique.';

  @override
  String friendFocusing(int minutes) {
    return 'Concentré · $minutes min aujourd’hui';
  }

  @override
  String friendOnlineToday(int minutes) {
    return 'En ligne · $minutes min aujourd’hui';
  }

  @override
  String get socialSignInTitle => 'Étudie avec tes amis';

  @override
  String get socialSignInBody =>
      'Connecte-toi pour ajouter des amis, leur faire un coucou et voir qui se concentre. Le reste de l’app fonctionne sans compte.';

  @override
  String get signInWithApple => 'Se connecter avec Apple';

  @override
  String get signInFailed => 'Connexion impossible. Réessaie.';

  @override
  String get nicknameTitle => 'Comment tes amis te verront-ils ?';

  @override
  String get nicknameHint => 'Pseudo';

  @override
  String get nicknameSave => 'Enregistrer';

  @override
  String get accountMenu => 'Compte';

  @override
  String get signOut => 'Se déconnecter';

  @override
  String get deleteAccount => 'Supprimer le compte';

  @override
  String get deleteAccountBody =>
      'Ton compte, ta liste d’amis et tout ce que tu as envoyé seront supprimés définitivement. Ton jardin et tes statistiques restent sur ce téléphone.';

  @override
  String get deleteAccountDone => 'Ton compte a été supprimé.';

  @override
  String get actionFailed => 'Un problème est survenu. Réessaie.';

  @override
  String get blockFriend => 'Bloquer';

  @override
  String get blockFriendBody =>
      'Cette personne sera retirée et ne pourra plus t’ajouter ni t’envoyer quoi que ce soit.';

  @override
  String get reportFriend => 'Signaler';

  @override
  String get reportSent => 'Merci, nous allons vérifier.';

  @override
  String get renovate => 'Aménager';

  @override
  String get renovatePick => 'Touche un élément pour le déplacer';

  @override
  String renovatePlace(String name) {
    return 'Touche maintenant l’endroit pour $name';
  }

  @override
  String get renovateCantGo => 'Ça ne peut pas aller là';

  @override
  String get renovateUnlockFirst => 'Débloque-le d’abord';

  @override
  String get renovateDone => 'Terminé';

  @override
  String get renovateReset => 'Réinitialiser';

  @override
  String get deskLaptop => 'Ordinateur';

  @override
  String get deskNotebook => 'Cahier';

  @override
  String get deskTablet => 'Tablette';

  @override
  String get deskBook => 'Livre';

  @override
  String get pickSeat => 'Touche une chaise libre pour t’y asseoir';

  @override
  String get greetingMecca => 'As-salam alaykoum';

  @override
  String get factMecca =>
      'Chaque année, des millions de pèlerins tournent autour de la Kaaba, au cœur de la Grande Mosquée.';

  @override
  String get charDone => 'Terminé';

  @override
  String get charCancel => 'Annuler';

  @override
  String get customColor => 'Autre couleur';

  @override
  String get outfitStyle => 'Tenue';

  @override
  String get hairSpiky => 'Hérissés';

  @override
  String get hairBraids => 'Tresses';

  @override
  String get hairAfro => 'Afro';

  @override
  String get hairMohawk => 'Crête';

  @override
  String get hairWavy => 'Ondulés';

  @override
  String get itemBeret => 'Béret';

  @override
  String get itemBandana => 'Bandana';

  @override
  String get itemFlower => 'Fleur';

  @override
  String get itemCrown => 'Couronne';

  @override
  String get itemRoundGlasses => 'Lunettes rondes';

  @override
  String get itemMustache => 'Moustache';

  @override
  String get itemEarrings => 'Boucles';

  @override
  String get itemFreckles => 'Taches de rousseur';

  @override
  String get outfitHoodie => 'Sweat à capuche';

  @override
  String get outfitCollar => 'Chemise';

  @override
  String get outfitJacket => 'Veste';

  @override
  String get outfitTie => 'Cravate';

  @override
  String get outfitScarf => 'Écharpe';

  @override
  String get townBuild => 'Construire';

  @override
  String get townHintPick => 'Choisis un objet, puis touche une case';

  @override
  String townHintPlace(Object name) {
    return 'Touche où placer $name';
  }

  @override
  String get townHintPaint =>
      'Touche les cases pour peindre, encore pour effacer';

  @override
  String get townHintSelected =>
      'Tourne-le, retire-le ou touche une autre case';

  @override
  String get townTabBuildings => 'Bâtiments';

  @override
  String get townTabDecor => 'Nature';

  @override
  String get townTabGround => 'Sol';

  @override
  String get townRoad => 'Route';

  @override
  String get townWater => 'Étang';

  @override
  String get townErase => 'Gomme';

  @override
  String get townTurn => 'Tourner';

  @override
  String get townRemove => 'Retirer';

  @override
  String get townOnMap => 'Sur la carte';

  @override
  String get townToPlace => 'À placer';

  @override
  String openWithCoins(Object coins) {
    return 'Choisis-le pour l\'ouvrir : $coins pièces';
  }

  @override
  String get decorTree => 'Arbre';

  @override
  String get decorPine => 'Sapin';

  @override
  String get decorFlowers => 'Fleurs';

  @override
  String get decorFence => 'Clôture';

  @override
  String get decorRock => 'Rocher';

  @override
  String get decorKennel => 'Niche';

  @override
  String get decorDock => 'Ponton';

  @override
  String get editWorld => 'Modifier mon monde';

  @override
  String get openRoom => 'Ouvrir une salle';

  @override
  String get openRoomBody => 'Concentre-toi en même temps que tes amis';

  @override
  String get liveNow => 'Maintenant';

  @override
  String get openRooms => 'Salles ouvertes';

  @override
  String get noOpenRooms => 'Aucune salle ouverte. Ouvre la première table !';

  @override
  String get sitNext => 'S\'asseoir avec eux';

  @override
  String roomPeople(Object count) {
    return '$count personnes';
  }

  @override
  String get inviteEmptyTitle => 'Mieux ensemble';

  @override
  String get inviteEmptyBody => 'Invite un ami et étudiez à la même table.';

  @override
  String get weeklyGoalTitle => 'Objectif hebdo du groupe';

  @override
  String weeklyGoalBody(Object done, Object goal) {
    return '$done / $goal h ensemble';
  }

  @override
  String weeklyGoalDone(Object coins) {
    return 'Objectif atteint ! +$coins 🪙';
  }

  @override
  String get shareRoom => 'Partager';

  @override
  String shareRoomMessage(Object code) {
    return 'Viens à ma table sur Focus: Study Mate ! Code : $code';
  }

  @override
  String togetherBonus(Object coins) {
    return '+$coins 🪙 bonus ensemble';
  }

  @override
  String get togetherBonusHint =>
      'Les sessions finies avec un ami rapportent +25 % de pièces';

  @override
  String jointStreak(Object count) {
    return 'Série de $count jours ensemble';
  }

  @override
  String get settingsAbout => 'À propos';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get adPrivacy => 'Choix de confidentialité des annonces';

  @override
  String get supportPage => 'Assistance';

  @override
  String get roomSignInTitle => 'Connecte-toi pour étudier ensemble';

  @override
  String get roomSignInBody =>
      'Connecte-toi pour étudier dans la même salle que tes amis. Ou rejoins en invité avec juste un nom, sans compte.';

  @override
  String get roomNeedsNickname =>
      'Choisis d’abord ton pseudo dans l’onglet Ensemble.';

  @override
  String get signInWithGoogle => 'Se connecter avec Google';

  @override
  String get orGuest => 'ou rejoindre sans compte';

  @override
  String get guestNameHint => 'Ton nom dans la salle';

  @override
  String get continueAsGuest => 'Continuer en invité';

  @override
  String get faceMood => 'Expression';

  @override
  String get moodSmile => 'Sourire';

  @override
  String get moodGrin => 'Grand sourire';

  @override
  String get moodWink => 'Clin d\'œil';

  @override
  String get moodSurprised => 'Surpris';

  @override
  String get moodSleepy => 'Endormi';

  @override
  String get moodCalm => 'Calme';

  @override
  String get widgetPaused => 'En pause';

  @override
  String get widgetIdle => 'Prêt à te concentrer ?';

  @override
  String widgetStreak(int n) {
    return 'Série de $n jours';
  }

  @override
  String get watchToUnlock => 'Regarder une vidéo pour débloquer';

  @override
  String get adNotReady =>
      'La vidéo n\'est pas encore prête. Réessaie dans un instant.';

  @override
  String get coinAdTitle => 'Pièces gratuites';

  @override
  String coinAdBody(int coins) {
    return 'Regarde une courte vidéo et gagne $coins pièces. Possible une fois toutes les 3 heures.';
  }

  @override
  String get coinAdWatch => 'Regarder';

  @override
  String coinAdDone(int coins) {
    return '+$coins pièces !';
  }

  @override
  String get nameNotAllowed =>
      'Ce nom n\'est pas autorisé. Choisis-en un autre.';

  @override
  String get termsOfUse => 'Conditions d\'utilisation';

  @override
  String get signInAgree =>
      'En continuant, tu acceptes les Conditions d\'utilisation et la Politique de confidentialité.';

  @override
  String get soundCredits => 'Crédits sonores';

  @override
  String get soundCreditsNote =>
      'Enregistrements utilisés dans les sons de concentration, coupés et mis en boucle pour l\'app. Touche-en un pour ouvrir sa source.';
}
