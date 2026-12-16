// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Focus: Study Mate';

  @override
  String get tabFocus => 'Fokus';

  @override
  String get tabWorld => 'Meine Welt';

  @override
  String get tabStats => 'Statistik';

  @override
  String get tabSettings => 'Einstellungen';

  @override
  String get phaseFocus => 'Fokus';

  @override
  String get phaseShortBreak => 'Kurze Pause';

  @override
  String get phaseLongBreak => 'Lange Pause';

  @override
  String get start => 'Start';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Weiter';

  @override
  String get giveUp => 'Aufgeben';

  @override
  String get skipBreak => 'Pause überspringen';

  @override
  String pausesLeft(int count) {
    return 'Noch $count Pausen';
  }

  @override
  String get noPausesLeft => 'Keine Pausen mehr, du schaffst das!';

  @override
  String pausedHint(int minutes) {
    return 'Pausiert. Komm innerhalb von $minutes Min. zurück, sonst welkt das Neueste in deiner Welt.';
  }

  @override
  String growing(String name) {
    return 'Wächst: $name';
  }

  @override
  String get giveUpTitle => 'Diese Sitzung aufgeben?';

  @override
  String get giveUpBody =>
      'Das Neueste in deiner Welt welkt ein wenig. Eine abgeschlossene Sitzung bringt es zurück.';

  @override
  String get giveUpGraceBody =>
      'Du hast gerade erst angefangen, nichts wird welken.';

  @override
  String get keepGoing => 'Weitermachen';

  @override
  String get giveUpConfirm => 'Aufgeben';

  @override
  String get sessionDoneTitle => 'Sitzung geschafft!';

  @override
  String rewardMinutes(int minutes) {
    return '+$minutes Min. gelernt';
  }

  @override
  String rewardCoins(int coins) {
    return '+$coins Münzen';
  }

  @override
  String newLevelUnlocked(String name) {
    return 'Neu freigeschaltet: $name';
  }

  @override
  String get revived => 'Alles Verwelkte ist wieder frisch ✨';

  @override
  String get wiltedTitle => 'Dein Neuestes hat etwas gelitten';

  @override
  String get notWiltedTitle => 'Sitzung beendet';

  @override
  String get pauseTooLongTitle => 'Die Pause war zu lang';

  @override
  String get breakDoneTitle => 'Pause vorbei';

  @override
  String get breakDoneBody => 'Bereit für die nächste Fokus-Sitzung?';

  @override
  String get startBreak => 'Pause starten';

  @override
  String get startFocus => 'Fokus starten';

  @override
  String get ok => 'OK';

  @override
  String get notifFocusTitle => 'Fokus-Sitzung geschafft 🎉';

  @override
  String get notifFocusBody =>
      'Sitzung geschafft, deine Welt ist gewachsen. Zeit für eine Pause!';

  @override
  String get notifBreakTitle => 'Pause vorbei';

  @override
  String get notifBreakBody => 'Lass uns etwas Neues wachsen lassen.';

  @override
  String get motivationDone0 => 'Super, wieder ein Schritt weiter! 🌟';

  @override
  String get motivationDone1 => 'Deine Welt dankt dir 🌍';

  @override
  String get motivationDone2 => 'Fokus steht dir gut ✨';

  @override
  String get motivationDone3 => 'Kleine Sitzungen, große Träume 💪';

  @override
  String get motivationDone4 => 'Du warst da, das zählt 💛';

  @override
  String get motivationWilt0 => 'Du warst schon halb da 💫 Noch eine Sitzung?';

  @override
  String get motivationWilt1 =>
      'Jeder braucht mal eine Pause. Komm zurück, wenn du bereit bist 💛';

  @override
  String get motivationWilt2 =>
      'Keine Sorge, mit der nächsten Sitzung strahlt es wieder 🌸';

  @override
  String get motivationWilt3 =>
      'Dein Ich von morgen dankt dir fürs erneute Versuchen ✨';

  @override
  String get motivationWilt4 =>
      'Kleine Schritte zählen auch. Versuchen wir eine kürzere? 🐢';

  @override
  String get chooseThemeTitle => 'Wähle deine Welt';

  @override
  String get chooseThemeBody =>
      'Was möchtest du beim Lernen wachsen lassen? Du kannst jederzeit wechseln.';

  @override
  String get continueBtn => 'Weiter';

  @override
  String coins(int coins) {
    return '$coins Münzen';
  }

  @override
  String themeMinutes(int minutes) {
    return '$minutes Min. in dieser Welt';
  }

  @override
  String get changeTheme => 'Welt wechseln';

  @override
  String get levels => 'Stufen';

  @override
  String get myCollection => 'Meine Sammlung';

  @override
  String get emptyCollection =>
      'Schließe eine Fokus-Sitzung ab, um dein erstes Stück wachsen zu lassen!';

  @override
  String unlockWithTime(int minutes) {
    return 'Freigeschaltet ab $minutes Min.';
  }

  @override
  String buyFor(int price) {
    return '$price 🪙';
  }

  @override
  String get selected => 'Ausgewählt';

  @override
  String get select => 'Auswählen';

  @override
  String get notEnoughCoins => 'Noch nicht genug Münzen, lern weiter!';

  @override
  String unlocked(String name) {
    return 'Freigeschaltet: $name';
  }

  @override
  String get statsToday => 'Heute';

  @override
  String get statsWeek => 'Diese Woche';

  @override
  String get statsTotal => 'Gesamt';

  @override
  String get statsStreak => 'Serie';

  @override
  String get statsLongest => 'Beste Serie';

  @override
  String get statsSessions => 'Sitzungen';

  @override
  String minutesShort(int minutes) {
    return '$minutes Min.';
  }

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get last7Days => 'Letzte 7 Tage';

  @override
  String get settingsTimer => 'Timer';

  @override
  String get focusMinutes => 'Fokusdauer';

  @override
  String get shortBreakMinutes => 'Kurze Pause';

  @override
  String get longBreakMinutes => 'Lange Pause';

  @override
  String get longBreakEvery => 'Lange Pause nach';

  @override
  String sessionsCount(int count) {
    return '$count Sitzungen';
  }

  @override
  String get settingsAppearance => 'Darstellung';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get settingsLanguage => 'Sprache';

  @override
  String get languageSystem => 'Gerätesprache';

  @override
  String get settingsAppliesNext =>
      'Timer-Änderungen gelten ab der nächsten Sitzung.';

  @override
  String get loading => 'Lädt…';

  @override
  String get errorGeneric =>
      'Etwas ist schiefgelaufen. Bitte versuch es erneut.';

  @override
  String semanticTimer(int minutes, int seconds) {
    return 'Noch $minutes Minuten $seconds Sekunden';
  }

  @override
  String get studyInThisWorld => 'In dieser Welt lernen';

  @override
  String get currentWorld => 'Du bist hier';

  @override
  String get lockedDuringSession => 'Während einer Sitzung nicht änderbar.';

  @override
  String get buildThis => 'Das bauen';

  @override
  String get buildingNext => 'Als Nächstes gebaut';

  @override
  String get underConstruction => 'Im Bau';

  @override
  String builtTimes(int count) {
    return '$count-mal gebaut';
  }

  @override
  String get notBuiltYet =>
      'Noch nicht gebaut. Bau es mit einer Fokus-Sitzung!';

  @override
  String openedOn(String date) {
    return 'Eröffnet: $date';
  }

  @override
  String minutesOnBuilding(int minutes) {
    return 'Du hast hierfür $minutes Min. gelernt';
  }

  @override
  String get wiltedBuilding =>
      'Etwas heruntergekommen. Die nächste Sitzung repariert es.';

  @override
  String lockedNeeds(int minutes, int price) {
    return 'Öffnet nach $minutes Min. oder für $price Münzen';
  }

  @override
  String get reduceMotion => 'Bewegung reduzieren';

  @override
  String get reduceMotionBody => 'Schaltet Weltanimationen aus';

  @override
  String worldSceneLabel(String name, int built, int total) {
    return '$name: $built von $total verdient';
  }

  @override
  String get tapThemeToChange => 'Tippen, um die Welt zu wechseln';

  @override
  String get ambientSound => 'Umgebungsklang';

  @override
  String get ambientSoundBody =>
      'Leises Summen im All, Blubbern und Wasser unter dem Meer';

  @override
  String themeRetired(String name, String next) {
    return 'Die Welt „$name“ wurde eingestellt. Wir haben dich nach $next gebracht; deine Münzen und Minuten sind sicher.';
  }

  @override
  String get panelExpand => 'Bereich vergrößern';

  @override
  String get panelCollapse => 'Bereich verkleinern';

  @override
  String get realSeasons => 'Echte Jahreszeiten';

  @override
  String get realSeasonsBody =>
      'Der Obstgarten folgt der Jahreszeit im Kalender';

  @override
  String plantedOn(String date) {
    return 'Gepflanzt: $date';
  }

  @override
  String treesOf(int count) {
    return '$count Bäume dieser Frucht';
  }

  @override
  String get zoneOpened => 'Ein neuer Bereich ist offen!';

  @override
  String get greetingIstanbul => 'Merhaba';

  @override
  String get factIstanbul =>
      'Istanbul ist die einzige Großstadt, die sich über zwei Kontinente erstreckt.';

  @override
  String get greetingParis => 'Bonjour';

  @override
  String get factParis =>
      'Der Eiffelturm wächst in der Sommerhitze um etwa 15 cm.';

  @override
  String get greetingRome => 'Ciao';

  @override
  String get factRome =>
      'Jeden Tag werden Münzen im Wert von Tausenden Euro in den Trevi-Brunnen geworfen.';

  @override
  String get greetingTokyo => 'Konnichiwa';

  @override
  String get factTokyo =>
      'Tokio ist der bevölkerungsreichste Ballungsraum der Welt.';

  @override
  String get greetingCairo => 'Marhaba';

  @override
  String get factCairo =>
      'Die Pyramiden von Gizeh sind das einzige noch stehende Weltwunder der Antike.';

  @override
  String get greetingNewYork => 'Hello';

  @override
  String get factNewYork =>
      'In New York werden mehr als 800 Sprachen gesprochen.';

  @override
  String get greetingRio => 'Olá';

  @override
  String get factRio => 'Die Christusstatue wurde 1931 fertiggestellt.';

  @override
  String get greetingSydney => 'G\'day';

  @override
  String get factSydney =>
      'Das Dach des Opernhauses ist mit mehr als einer Million Fliesen bedeckt.';

  @override
  String get passport => 'Reisepass';

  @override
  String get passportHint =>
      'Jede Sitzung fliegt in eine Stadt und bringt einen Stempel.';

  @override
  String localTime(String time) {
    return 'Ortszeit $time';
  }

  @override
  String visitedOn(String date) {
    return 'Besucht: $date';
  }

  @override
  String minutesInCity(int minutes) {
    return 'Du hast hier $minutes Min. gelernt';
  }

  @override
  String get notVisitedYet => 'Noch nicht besucht';

  @override
  String get backToMap => 'Zurück zur Karte';

  @override
  String flyingTo(String name) {
    return 'Flug nach: $name';
  }

  @override
  String get mapPacific => 'Pazifischer Ozean';

  @override
  String get mapAtlantic => 'Atlantischer Ozean';

  @override
  String get mapIndian => 'Indischer Ozean';

  @override
  String get mapArctic => 'Arktischer Ozean';

  @override
  String get mapSouthern => 'Südlicher Ozean';

  @override
  String get mapNorthAmerica => 'Nordamerika';

  @override
  String get mapSouthAmerica => 'Südamerika';

  @override
  String get mapEurope => 'Europa';

  @override
  String get mapAfrica => 'Afrika';

  @override
  String get mapAsia => 'Asien';

  @override
  String get mapOceania => 'Ozeanien';

  @override
  String get mapAntarctica => 'Antarktis';

  @override
  String get passportCityStamps => 'Stadtstempel';

  @override
  String get passportSpecialStamps => 'Sonderstempel';

  @override
  String get passportSpecialHint =>
      'Verdient durch deine Art zu reisen. Tippe einen an, um zu sehen wie.';

  @override
  String get stampLocked => 'Noch nicht verdient';

  @override
  String stampEarnedOn(String date) {
    return 'Verdient am $date';
  }

  @override
  String newSpecialStamp(String name) {
    return 'Neuer Sonderstempel: $name';
  }

  @override
  String get statFlights => 'Flüge';

  @override
  String get statDistance => 'Strecke';

  @override
  String get statCities => 'Städte';

  @override
  String get statContinents => 'Kontinente';

  @override
  String kmShort(String km) {
    return '$km km';
  }

  @override
  String get stampFirstFlight => 'Erster Flug';

  @override
  String get stampFirstFlightHow => 'Flieg zum ersten Mal in eine neue Stadt.';

  @override
  String get stampEurope => 'Europa';

  @override
  String get stampEuropeHow => 'Lerne in einer europäischen Stadt.';

  @override
  String get stampAsia => 'Asien';

  @override
  String get stampAsiaHow => 'Lerne in einer asiatischen Stadt.';

  @override
  String get stampAfrica => 'Afrika';

  @override
  String get stampAfricaHow => 'Lerne in einer afrikanischen Stadt.';

  @override
  String get stampNorthAmerica => 'Nordamerika';

  @override
  String get stampNorthAmericaHow => 'Lerne in einer nordamerikanischen Stadt.';

  @override
  String get stampSouthAmerica => 'Südamerika';

  @override
  String get stampSouthAmericaHow => 'Lerne in einer südamerikanischen Stadt.';

  @override
  String get stampOceania => 'Ozeanien';

  @override
  String get stampOceaniaHow => 'Lerne in einer Stadt in Ozeanien.';

  @override
  String get stampEquator => 'Äquatortaufe';

  @override
  String get stampEquatorHow => 'Flieg von einer Erdhalbkugel auf die andere.';

  @override
  String get stampLongHaul => 'Langstrecke';

  @override
  String get stampLongHaulHow =>
      'Mach einen einzelnen Flug von 8.000 km oder mehr.';

  @override
  String get stampNightLanding => 'Nachtlandung';

  @override
  String get stampNightLandingHow =>
      'Lande in einer Stadt, wenn dort Nacht ist.';

  @override
  String get stampHomecoming => 'Heimkehr';

  @override
  String get stampHomecomingHow =>
      'Flieg nach einer Reise zurück nach Istanbul.';

  @override
  String get stampExplorer => 'Entdecker';

  @override
  String get stampExplorerHow => 'Flieg insgesamt 10.000 km.';

  @override
  String get stampAroundTheWorld => 'Um die Welt';

  @override
  String get stampAroundTheWorldHow =>
      'Flieg insgesamt 40.075 km, einmal um den Äquator.';

  @override
  String get stampFrequentFlyer => 'Vielflieger';

  @override
  String get stampFrequentFlyerHow => 'Mach 10 Flüge.';

  @override
  String get stampGoldFlyer => 'Gold-Flieger';

  @override
  String get stampGoldFlyerHow => 'Mach 25 Flüge.';

  @override
  String get stampWorldTour => 'Weltreise geschafft';

  @override
  String get stampWorldTourHow => 'Besuche jede Stadt der Tour.';

  @override
  String get tabTogether => 'Zusammen';

  @override
  String get togetherTitle => 'Zusammen lernen';

  @override
  String get togetherSubtitle =>
      'Konzentriert euch gleichzeitig mit Freunden. Räume öffnen sich nur mit einem Einladungscode.';

  @override
  String get cafeCardTitle => 'Im Café lernen';

  @override
  String get cafeCardBody => 'Fokus, Pause und Runden legst du fest';

  @override
  String get roomRounds => 'Runden';

  @override
  String get flightCardTitle => 'Zusammen fliegen';

  @override
  String get flightCardBody => 'Wähle eine Route und fliegt zusammen';

  @override
  String get joinWithCode => 'Mit Einladungscode beitreten';

  @override
  String get codeHint => 'z. B. K7P2QM';

  @override
  String get join => 'Beitreten';

  @override
  String get codeNotFound =>
      'Kein offener Raum mit diesem Code, oder er ist voll.';

  @override
  String get demoNote =>
      'Vorschau: Die anderen sind vorerst Beispielfreunde. Echte Räume kommen mit Konten.';

  @override
  String get myTable => 'Mein Tisch';

  @override
  String get inviteCode => 'Einladungscode';

  @override
  String get codeCopied => 'Code kopiert';

  @override
  String get startTogether => 'Alle bereit, los';

  @override
  String get waitingHost => 'Warte, bis der Gastgeber startet…';

  @override
  String get roomFocus => 'Fokus';

  @override
  String get roomBreak => 'Pause';

  @override
  String get roomLayover => 'Zwischenstopp';

  @override
  String get roomLeave => 'Verlassen';

  @override
  String get roomLeaveTitle => 'Raum verlassen?';

  @override
  String get roomLeaveBody =>
      'Die anderen machen weiter; nur deine neueste Pflanze welkt.';

  @override
  String get flightLeaveTitle => 'Mit dem Fallschirm raus?';

  @override
  String get flightLeaveBody =>
      'Das Flugzeug fliegt weiter; nur deine neueste Pflanze welkt.';

  @override
  String get stay => 'Bleiben';

  @override
  String get roomDoneTitle => 'Ihr habt es zusammen geschafft!';

  @override
  String roomDoneBody(Object minutes, Object coins) {
    return '$minutes Min. Fokus, $coins Münzen verdient.';
  }

  @override
  String landedIn(Object city) {
    return 'Gelandet in $city! 🛬';
  }

  @override
  String seatsLeft(Object count) {
    return 'Noch $count Plätze';
  }

  @override
  String get planFrom => 'Von';

  @override
  String get planTo => 'Nach';

  @override
  String planSummary(Object km, Object minutes) {
    return '$km km · $minutes Min. Fokus';
  }

  @override
  String planLegs(Object count) {
    return '$count Etappen, dazwischen 10 Min. Zwischenstopp';
  }

  @override
  String get createFlight => 'Flug erstellen';

  @override
  String get openTable => 'Tisch öffnen';

  @override
  String get memberLeft => 'gegangen';

  @override
  String get you => 'Du';

  @override
  String get passportGroupStamps => 'Gruppenflug-Stempel';

  @override
  String get passportGroupHint =>
      'Jede Stadt, in der du mit Freunden landest, kommt in deinen Pass.';

  @override
  String newCityStamp(Object city) {
    return '$city wurde in deinen Pass gestempelt!';
  }

  @override
  String get statsCalendar => 'Letzte 12 Wochen';

  @override
  String get statsHours => 'Zu welcher Tageszeit?';

  @override
  String get statsBestDay => 'Bester Tag';

  @override
  String get statsAverage => 'Tagesdurchschnitt';

  @override
  String get statsLess => 'Weniger';

  @override
  String get statsMore => 'Mehr';

  @override
  String get statsEmptyTitle => 'Noch keine Statistik';

  @override
  String get statsEmptyBody =>
      'Schließe deine erste Fokus-Sitzung ab, dann erscheinen hier Serie, Diagramme und Kalender.';

  @override
  String statsStreakHint(int count) {
    return 'Längste Serie: $count Tage';
  }

  @override
  String get statsKeepGoing => 'Eine Sitzung heute hält deine Serie am Leben!';

  @override
  String get statsStreakToday => 'Du hast heute gelernt, die Serie geht weiter';

  @override
  String statsDayValue(String day, int minutes) {
    return '$day: $minutes Min.';
  }

  @override
  String statsHourValue(int hour, int minutes) {
    return '$hour:00 · $minutes Min.';
  }

  @override
  String get introSkip => 'Überspringen';

  @override
  String get introNext => 'Weiter';

  @override
  String get introStart => 'Los geht\'s';

  @override
  String get intro1Title => 'Konzentrier dich, und deine Welt wächst';

  @override
  String get intro1Body =>
      'Jede Fokus-Sitzung bringt etwas in deine Welt: einen Baum, ein Tier, ein Gebäude, eine Stadt.';

  @override
  String get intro2Title => 'Ein sanfter Schubs';

  @override
  String get intro2Body =>
      'Gibst du mittendrin auf, welkt nur deine neueste Pflanze. Schließ die nächste Sitzung ab und sie lebt wieder auf.';

  @override
  String get intro3Title => 'Zusammen lernen';

  @override
  String get intro3Body =>
      'Lerne mit Freunden an einem Café-Tisch oder auf einem Flug, mit einem gemeinsamen Timer.';

  @override
  String get roomNameTitle => 'Gib deinem Raum einen Namen';

  @override
  String get roomNameHint => 'z. B. Leseraum';

  @override
  String get roomPresetReading => 'Leseraum';

  @override
  String get roomPresetExam => 'Prüfungsvorbereitung';

  @override
  String get roomPresetCode => 'Programmieren';

  @override
  String get roomPresetLanguage => 'Sprachpraxis';

  @override
  String get roomPresetQuiet => 'Stilles Lernen';

  @override
  String get roomCreate => 'Raum öffnen';

  @override
  String get friendsTitle => 'Freunde';

  @override
  String get friendsEmpty =>
      'Noch keine Freunde. Füge jemanden mit seinem Freundescode hinzu.';

  @override
  String get addFriend => 'Freund hinzufügen';

  @override
  String get myFriendCode => 'Dein Freundescode';

  @override
  String get myFriendCodeBody =>
      'Schick diesen Code an einen Freund, damit er dich hinzufügen kann.';

  @override
  String get friendCodeHint => 'Code deines Freundes';

  @override
  String friendAdded(String name) {
    return '$name ist jetzt dein Freund 🎉';
  }

  @override
  String get friendNotFound =>
      'Der Code ist ungültig oder die Person ist schon in deiner Liste.';

  @override
  String get friendOnline => 'Online';

  @override
  String get friendOffline => 'Offline';

  @override
  String friendInRoom(String room) {
    return 'Lernt · $room';
  }

  @override
  String get removeFriend => 'Freund entfernen';

  @override
  String get poke => 'Anstupsen';

  @override
  String get sendCoffee => 'Kaffee senden';

  @override
  String pokeSent(String name) {
    return 'Du hast $name angestupst 👉';
  }

  @override
  String pokeWait(String name) {
    return 'Warte kurz, du hast $name gerade angestupst.';
  }

  @override
  String coffeeSent(String name) {
    return 'Kaffee an $name gesendet ☕';
  }

  @override
  String eventPoke(String name) {
    return '$name hat dich angestupst 👉';
  }

  @override
  String eventCoffee(String name) {
    return '$name hat dir einen Kaffee geschickt ☕';
  }

  @override
  String eventJoinedRoom(String name, String room) {
    return '$name ist „$room“ beigetreten';
  }

  @override
  String eventFriendAdded(String name) {
    return 'Du und $name seid jetzt Freunde';
  }

  @override
  String eventMyPoke(String name) {
    return 'Du hast $name angestupst';
  }

  @override
  String eventMyCoffee(String name) {
    return 'Du hast $name einen Kaffee geschickt';
  }

  @override
  String get activityTitle => 'Aktivität';

  @override
  String get activityEmpty =>
      'Noch nichts. Wie wär\'s, einen Freund anzustupsen?';

  @override
  String get pokeBack => 'Zurückstupsen';

  @override
  String get justNow => 'gerade eben';

  @override
  String minutesAgo(int minutes) {
    return 'vor $minutes Min.';
  }

  @override
  String hoursAgo(int hours) {
    return 'vor $hours Std.';
  }

  @override
  String get roomSoundOn => 'Umgebungsklang an';

  @override
  String get roomSoundOff => 'Umgebungsklang aus';

  @override
  String seatsSummary(int count) {
    return '$count lernen';
  }

  @override
  String get colorTheme => 'Farbthema';

  @override
  String get paletteSage => 'Salbei';

  @override
  String get paletteLavender => 'Lavendel';

  @override
  String get paletteOcean => 'Ozean';

  @override
  String get paletteRose => 'Rose';

  @override
  String get paletteAmber => 'Bernstein';

  @override
  String get myCharacter => 'Mein Charakter';

  @override
  String get editCharacter => 'Charakter bearbeiten';

  @override
  String get editCharacterBody =>
      'Wähle Haare, Kleidung und Accessoires; so siehst du im Café und im Flugzeug aus.';

  @override
  String get characterRandom => 'Überrasch mich';

  @override
  String get tabSkin => 'Haut';

  @override
  String get tabHair => 'Haare';

  @override
  String get tabClothes => 'Kleidung';

  @override
  String get tabAccessories => 'Accessoires';

  @override
  String get skinTone => 'Hautton';

  @override
  String get hairStyle => 'Frisur';

  @override
  String get hairColor => 'Haarfarbe';

  @override
  String get topColor => 'Oberteil';

  @override
  String get legsColor => 'Hose';

  @override
  String get headItem => 'Auf dem Kopf';

  @override
  String get faceItem => 'Im Gesicht';

  @override
  String get accessoryColor => 'Accessoire-Farbe';

  @override
  String get optionNone => 'Keins';

  @override
  String get hairShort => 'Kurz';

  @override
  String get hairLong => 'Lang';

  @override
  String get hairBun => 'Dutt';

  @override
  String get hairCurly => 'Lockig';

  @override
  String get hairBob => 'Bob';

  @override
  String get hairPonytail => 'Pferdeschwanz';

  @override
  String get hairNone => 'Glatze';

  @override
  String get itemCap => 'Kappe';

  @override
  String get itemBeanie => 'Mütze';

  @override
  String get itemHeadphones => 'Kopfhörer';

  @override
  String get itemBow => 'Schleife';

  @override
  String get itemGlasses => 'Brille';

  @override
  String get itemSunglasses => 'Sonnenbrille';

  @override
  String get itemBeard => 'Bart';

  @override
  String get focusSoundTitle => 'Fokus-Klang';

  @override
  String get focusSoundWorld => 'Klang der Welt';

  @override
  String get soundOff => 'Aus';

  @override
  String get soundNature => 'Natur und Rauschen';

  @override
  String get soundMusic => 'Musik';

  @override
  String get soundRain => 'Regen';

  @override
  String get soundForest => 'Wald';

  @override
  String get soundOcean => 'Meereswellen';

  @override
  String get soundFire => 'Kaminfeuer';

  @override
  String get soundSpace => 'Weltraum';

  @override
  String get soundBrown => 'Braunes Rauschen';

  @override
  String get soundCafe => 'Café';

  @override
  String get soundCabin => 'Flugzeugkabine';

  @override
  String get soundPiano => 'Ruhiges Klavier';

  @override
  String get soundPad => 'Ambient';

  @override
  String get showWorld => 'Meine Welt zeigen';

  @override
  String get backToFocus => 'Zurück zum Fokus';

  @override
  String get settingsFocusMode => 'Fokusmodus';

  @override
  String get focusFullscreen => 'Vollbild-Fokus';

  @override
  String get focusFullscreenBody =>
      'Sitzungen öffnen im Vollbild mit Timer und dem, was gerade wächst';

  @override
  String get strictMode => 'Strenger Modus';

  @override
  String get strictModeBody =>
      'Wer die App während des Fokus verlässt, beendet die Sitzung';

  @override
  String get strictGrace => 'Erlaubte Zeit außerhalb der App';

  @override
  String strictGraceValue(int seconds) {
    return '$seconds s';
  }

  @override
  String get strictFailedTitle => 'Sitzung beendet';

  @override
  String get strictFailedBody =>
      'Du hast die App im strengen Modus verlassen, daher zählt diese Sitzung nicht. Dein Neuestes hat etwas gelitten.';

  @override
  String get strictNotifTitle => 'Komm zurück zu Focus: Study Mate!';

  @override
  String strictNotifBody(int seconds) {
    return 'Strenger Modus: Komm innerhalb von $seconds Sekunden zurück, sonst endet die Sitzung.';
  }

  @override
  String get strictLocked =>
      'Das Verlassen der App ist bis zum Ende der Sitzung gesperrt.';

  @override
  String get inviteFriend => 'Freund einladen';

  @override
  String inviteMessage(String code) {
    return 'Lass uns zusammen in Focus: Study Mate lernen! Füge mich mit meinem Code hinzu: $code';
  }

  @override
  String get messageFriend => 'Nachricht';

  @override
  String get chatHint => 'Nachricht schreiben…';

  @override
  String get chatSend => 'Senden';

  @override
  String chatEmpty(String name) {
    return 'Sag $name hallo 👋';
  }

  @override
  String eventMessage(String name) {
    return '$name hat dir geschrieben 💬';
  }

  @override
  String get quick1 => 'Lass uns lernen! 📚';

  @override
  String get quick2 => 'Woran arbeitest du?';

  @override
  String get quick3 => 'Pause? ☕';

  @override
  String get quick4 => 'Du schaffst das! 💪';

  @override
  String get reply1 => 'Klar, bin dabei! 📚';

  @override
  String get reply2 => 'Gerade Mathe, fast fertig.';

  @override
  String get reply3 => 'Danke, du auch! 💪';

  @override
  String get reply4 => 'Nach dieser Runde Kaffee? ☕';

  @override
  String get parachuteBye => 'Wir sehen uns am Boden! 🪂';

  @override
  String get parachuteCost =>
      'Fokus abgebrochen: dein Neuestes hat etwas gelitten 🥀';

  @override
  String get visitWorld => 'Welt besuchen';

  @override
  String get leaveHeart => 'Herz dalassen';

  @override
  String get heartSent => 'Herz gesendet! ❤️';

  @override
  String get leaderboard => 'Rangliste';

  @override
  String get rankWeek => 'Diese Woche';

  @override
  String get rankMonth => 'Diesen Monat';

  @override
  String get rankAll => 'Gesamt';

  @override
  String playerLevel(int level) {
    return 'Level $level';
  }

  @override
  String levelToNext(int minutes) {
    return 'Noch $minutes Min. bis zum nächsten Level';
  }

  @override
  String get rankYou => 'Du';

  @override
  String rankPlace(int place) {
    return 'Du bist auf Platz $place';
  }

  @override
  String rankBehind(int minutes, String name) {
    return 'Noch $minutes Min., um $name zu überholen';
  }

  @override
  String get rankLeading => 'Du führst! Weiter so 🏆';

  @override
  String get weeklyChampion => 'Du warst der Champion der letzten Woche! 🏆';

  @override
  String weeklyPodium(int place) {
    return 'Letzte Woche warst du auf Platz $place! 🎉';
  }

  @override
  String get weeklyRecap => 'Eine neue Woche beginnt';

  @override
  String weeklyMinutes(int minutes) {
    return 'Letzte Woche warst du $minutes Min. fokussiert.';
  }

  @override
  String weeklyPrize(int coins) {
    return '+$coins 🪙 Preis';
  }

  @override
  String get weeklyGo => 'Zeig es ihnen auch diese Woche 💪';

  @override
  String get weeklyNice => 'Super!';

  @override
  String overtaken(String name) {
    return '$name hat dich überholt! Starte einen Fokus und hol es dir zurück 🔥';
  }

  @override
  String heldNotices(int count) {
    return '$count Benachrichtigungen während deines Fokus';
  }

  @override
  String get seeAll => 'Ansehen';

  @override
  String get greetingLondon => 'Hello';

  @override
  String get factLondon =>
      'Big Ben ist eigentlich der Name der großen Glocke im Uhrturm.';

  @override
  String get greetingMoscow => 'Privet';

  @override
  String get factMoscow =>
      'Die Basilius-Kathedrale hat neun Kapellen, jede mit eigener Kuppel.';

  @override
  String get greetingDubai => 'Marhaba';

  @override
  String get factDubai =>
      'Der Burj Khalifa ist mit 828 Metern das höchste Gebäude der Welt.';

  @override
  String get greetingAgra => 'Namaste';

  @override
  String get factAgra =>
      'Der weiße Marmor des Taj Mahal scheint von morgens bis abends die Farbe zu wechseln.';

  @override
  String get greetingBeijing => 'Nǐ hǎo';

  @override
  String get factBeijing =>
      'Der Himmelstempel wurde ohne einen einzigen Nagel gebaut.';

  @override
  String get greetingCapeTown => 'Howzit';

  @override
  String get factCapeTown =>
      'Der Tafelberg ist einer der ältesten Berge der Erde.';

  @override
  String get greetingAntarctica => 'Brrr!';

  @override
  String get factAntarctica =>
      'In der Antarktis lagern etwa 70 % des Süßwassers der Erde.';

  @override
  String get greetingMachuPicchu => 'Hola';

  @override
  String get factMachuPicchu =>
      'Machu Picchu wurde von den Inka ganz ohne Mörtel erbaut.';

  @override
  String get greetingMexico => '¡Hola!';

  @override
  String get factMexico =>
      'Zur Tagundnachtgleiche gleitet eine Schattenschlange die Treppe von Chichén Itzá hinab.';

  @override
  String get greetingSanFrancisco => 'Hey there';

  @override
  String get factSanFrancisco =>
      'Die Golden Gate Bridge ist in einer Farbe namens „International Orange“ gestrichen.';

  @override
  String get stampAntarctica => 'Antarktis';

  @override
  String get stampAntarcticaHow => 'Lerne in der Antarktis.';

  @override
  String friendFocusing(int minutes) {
    return 'Im Fokus · heute $minutes Min.';
  }

  @override
  String friendOnlineToday(int minutes) {
    return 'Online · heute $minutes Min.';
  }

  @override
  String get socialSignInTitle => 'Lerne mit deinen Freunden';

  @override
  String get socialSignInBody =>
      'Melde dich an, um Freunde hinzuzufügen, sie anzustupsen und zu sehen, wer gerade fokussiert. Der Rest der App funktioniert ohne Konto.';

  @override
  String get signInWithApple => 'Mit Apple anmelden';

  @override
  String get signInFailed =>
      'Anmeldung fehlgeschlagen. Bitte versuche es erneut.';

  @override
  String get nicknameTitle => 'Wie sollen Freunde dich sehen?';

  @override
  String get nicknameHint => 'Spitzname';

  @override
  String get nicknameSave => 'Speichern';

  @override
  String get accountMenu => 'Konto';

  @override
  String get signOut => 'Abmelden';

  @override
  String get deleteAccount => 'Konto löschen';

  @override
  String get deleteAccountBody =>
      'Dein Konto, deine Freundesliste und alles, was du gesendet hast, werden endgültig gelöscht. Dein Garten und deine Statistiken bleiben auf diesem Handy.';

  @override
  String get deleteAccountDone => 'Dein Konto wurde gelöscht.';

  @override
  String get actionFailed =>
      'Etwas ist schiefgelaufen. Bitte versuche es erneut.';

  @override
  String get blockFriend => 'Blockieren';

  @override
  String get blockFriendBody =>
      'Die Person wird entfernt und kann dich nicht mehr hinzufügen oder dir etwas senden.';

  @override
  String get reportFriend => 'Melden';

  @override
  String get reportSent => 'Danke, wir sehen uns das an.';

  @override
  String get renovate => 'Anordnen';

  @override
  String get renovatePick => 'Tippe auf etwas, um es zu verschieben';

  @override
  String renovatePlace(String name) {
    return 'Tippe jetzt, wohin $name soll';
  }

  @override
  String get renovateCantGo => 'Das passt dort nicht hin';

  @override
  String get renovateUnlockFirst => 'Schalte es zuerst frei';

  @override
  String get renovateDone => 'Fertig';

  @override
  String get renovateReset => 'Zurücksetzen';

  @override
  String get deskLaptop => 'Laptop';

  @override
  String get deskNotebook => 'Heft';

  @override
  String get deskTablet => 'Tablet';

  @override
  String get deskBook => 'Buch';

  @override
  String get pickSeat => 'Tippe auf einen freien Stuhl, um dich zu setzen';

  @override
  String get greetingMecca => 'As-salamu alaikum';

  @override
  String get factMecca =>
      'Jedes Jahr umrunden Millionen Pilger die Kaaba im Herzen der Großen Moschee.';

  @override
  String get charDone => 'Fertig';

  @override
  String get charCancel => 'Abbrechen';

  @override
  String get customColor => 'Eigene Farbe';

  @override
  String get outfitStyle => 'Outfit';

  @override
  String get hairSpiky => 'Stachelig';

  @override
  String get hairBraids => 'Zöpfe';

  @override
  String get hairAfro => 'Afro';

  @override
  String get hairMohawk => 'Irokese';

  @override
  String get hairWavy => 'Wellig';

  @override
  String get itemBeret => 'Baskenmütze';

  @override
  String get itemBandana => 'Bandana';

  @override
  String get itemFlower => 'Blume';

  @override
  String get itemCrown => 'Krone';

  @override
  String get itemRoundGlasses => 'Runde Brille';

  @override
  String get itemMustache => 'Schnurrbart';

  @override
  String get itemEarrings => 'Ohrringe';

  @override
  String get itemFreckles => 'Sommersprossen';

  @override
  String get outfitHoodie => 'Hoodie';

  @override
  String get outfitCollar => 'Hemd';

  @override
  String get outfitJacket => 'Jacke';

  @override
  String get outfitTie => 'Krawatte';

  @override
  String get outfitScarf => 'Schal';

  @override
  String get townBuild => 'Bauen';

  @override
  String get townHintPick => 'Wähle etwas und tippe auf ein Feld';

  @override
  String townHintPlace(Object name) {
    return 'Tippe, wo $name hin soll';
  }

  @override
  String get townHintPaint => 'Tippe Felder zum Malen, nochmal zum Löschen';

  @override
  String get townHintSelected =>
      'Drehen, entfernen oder auf ein neues Feld tippen';

  @override
  String get townTabBuildings => 'Gebäude';

  @override
  String get townTabDecor => 'Natur';

  @override
  String get townTabGround => 'Boden';

  @override
  String get townRoad => 'Straße';

  @override
  String get townWater => 'Teich';

  @override
  String get townErase => 'Radierer';

  @override
  String get townTurn => 'Drehen';

  @override
  String get townRemove => 'Entfernen';

  @override
  String get townOnMap => 'Auf der Karte';

  @override
  String get townToPlace => 'Platzieren';

  @override
  String openWithCoins(Object coins) {
    return 'Zum Öffnen wählen: $coins Münzen';
  }

  @override
  String get decorTree => 'Baum';

  @override
  String get decorPine => 'Kiefer';

  @override
  String get decorFlowers => 'Blumen';

  @override
  String get decorFence => 'Zaun';

  @override
  String get decorRock => 'Fels';

  @override
  String get decorKennel => 'Hundehütte';

  @override
  String get decorDock => 'Steg';

  @override
  String get editWorld => 'Meine Welt bearbeiten';

  @override
  String get openRoom => 'Raum öffnen';

  @override
  String get openRoomBody => 'Konzentriere dich gleichzeitig mit Freunden';

  @override
  String get liveNow => 'Jetzt';

  @override
  String get openRooms => 'Offene Räume';

  @override
  String get noOpenRooms =>
      'Gerade keine offenen Räume. Öffne den ersten Tisch!';

  @override
  String get sitNext => 'Dazusetzen';

  @override
  String roomPeople(Object count) {
    return '$count Personen';
  }

  @override
  String get inviteEmptyTitle => 'Gemeinsam besser';

  @override
  String get inviteEmptyBody =>
      'Lade einen Freund ein und lernt am selben Tisch.';

  @override
  String get weeklyGoalTitle => 'Wöchentliches Gruppenziel';

  @override
  String weeklyGoalBody(Object done, Object goal) {
    return '$done / $goal Std. gemeinsam';
  }

  @override
  String weeklyGoalDone(Object coins) {
    return 'Ziel erreicht! +$coins 🪙';
  }

  @override
  String get shareRoom => 'Teilen';

  @override
  String shareRoomMessage(Object code) {
    return 'Komm an meinen Tisch in Focus: Study Mate! Einladungscode: $code';
  }

  @override
  String togetherBonus(Object coins) {
    return '+$coins 🪙 Gemeinsam-Bonus';
  }

  @override
  String get togetherBonusHint =>
      'Mit Freunden beendete Sitzungen bringen +25 % Münzen';

  @override
  String jointStreak(Object count) {
    return '$count Tage Serie zusammen';
  }

  @override
  String get settingsAbout => 'Über';

  @override
  String get privacyPolicy => 'Datenschutzerklärung';

  @override
  String get adPrivacy => 'Datenschutzoptionen für Werbung';

  @override
  String get supportPage => 'Support';

  @override
  String get roomSignInTitle => 'Melde dich an, um gemeinsam zu lernen';

  @override
  String get roomSignInBody =>
      'Melde dich an, um mit Freunden im selben Raum zu lernen. Oder tritt ohne Konto als Gast nur mit einem Namen bei.';

  @override
  String get roomNeedsNickname =>
      'Wähle zuerst im Tab „Zusammen“ deinen Spitznamen.';

  @override
  String get signInWithGoogle => 'Mit Google anmelden';

  @override
  String get orGuest => 'oder ohne Konto beitreten';

  @override
  String get guestNameHint => 'Dein Name im Raum';

  @override
  String get continueAsGuest => 'Als Gast fortfahren';

  @override
  String get faceMood => 'Gesichtsausdruck';

  @override
  String get moodSmile => 'Lächeln';

  @override
  String get moodGrin => 'Grinsen';

  @override
  String get moodWink => 'Zwinkern';

  @override
  String get moodSurprised => 'Überrascht';

  @override
  String get moodSleepy => 'Müde';

  @override
  String get moodCalm => 'Ruhig';

  @override
  String get widgetPaused => 'Pausiert';

  @override
  String get widgetIdle => 'Bereit zum Fokussieren?';

  @override
  String widgetStreak(int n) {
    return '$n Tage in Folge';
  }

  @override
  String get watchToUnlock => 'Video ansehen & freischalten';

  @override
  String get adNotReady =>
      'Das Video ist noch nicht bereit. Versuch es gleich noch einmal.';

  @override
  String get coinAdTitle => 'Gratis-Münzen';

  @override
  String coinAdBody(int coins) {
    return 'Sieh dir ein kurzes Video an und erhalte $coins Münzen. Das geht alle 3 Stunden einmal.';
  }

  @override
  String get coinAdWatch => 'Video ansehen';

  @override
  String coinAdDone(int coins) {
    return '+$coins Münzen!';
  }

  @override
  String get nameNotAllowed =>
      'Dieser Name ist nicht erlaubt. Bitte wähle einen anderen.';

  @override
  String get termsOfUse => 'Nutzungsbedingungen';

  @override
  String get signInAgree =>
      'Mit dem Fortfahren stimmst du den Nutzungsbedingungen und der Datenschutzerklärung zu.';

  @override
  String get soundCredits => 'Tonquellen';

  @override
  String get soundCreditsNote =>
      'Aufnahmen in den Fokusklängen, für die App gekürzt und als Schleife bearbeitet. Tippe, um die Quelle zu öffnen.';
}
