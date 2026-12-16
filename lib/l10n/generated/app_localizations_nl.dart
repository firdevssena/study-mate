// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get appTitle => 'Focus: Study Mate';

  @override
  String get tabFocus => 'Focus';

  @override
  String get tabWorld => 'Mijn wereld';

  @override
  String get tabStats => 'Statistieken';

  @override
  String get tabSettings => 'Instellingen';

  @override
  String get phaseFocus => 'Focus';

  @override
  String get phaseShortBreak => 'Korte pauze';

  @override
  String get phaseLongBreak => 'Lange pauze';

  @override
  String get start => 'Start';

  @override
  String get pause => 'Pauzeer';

  @override
  String get resume => 'Hervat';

  @override
  String get giveUp => 'Opgeven';

  @override
  String get skipBreak => 'Pauze overslaan';

  @override
  String pausesLeft(int count) {
    return 'Nog $count pauzes';
  }

  @override
  String get noPausesLeft => 'Geen pauzes meer, je kunt het!';

  @override
  String pausedHint(int minutes) {
    return 'Gepauzeerd. Kom binnen $minutes min terug, anders verwelkt het nieuwste in je wereld.';
  }

  @override
  String growing(String name) {
    return 'Groeit: $name';
  }

  @override
  String get giveUpTitle => 'Deze sessie opgeven?';

  @override
  String get giveUpBody =>
      'Het nieuwste in je wereld verwelkt een beetje. Eén voltooide sessie brengt het terug.';

  @override
  String get giveUpGraceBody => 'Je bent net begonnen, er verwelkt niets.';

  @override
  String get keepGoing => 'Doorgaan';

  @override
  String get giveUpConfirm => 'Opgeven';

  @override
  String get sessionDoneTitle => 'Sessie voltooid!';

  @override
  String rewardMinutes(int minutes) {
    return '+$minutes min gestudeerd';
  }

  @override
  String rewardCoins(int coins) {
    return '+$coins munten';
  }

  @override
  String newLevelUnlocked(String name) {
    return 'Nieuw ontgrendeld: $name';
  }

  @override
  String get revived => 'Alles wat verwelkt was, is weer fris ✨';

  @override
  String get wiltedTitle => 'Je nieuwste stuk is wat versleten';

  @override
  String get notWiltedTitle => 'Sessie beëindigd';

  @override
  String get pauseTooLongTitle => 'De pauze duurde te lang';

  @override
  String get breakDoneTitle => 'Pauze voorbij';

  @override
  String get breakDoneBody => 'Klaar voor nog een focussessie?';

  @override
  String get startBreak => 'Start pauze';

  @override
  String get startFocus => 'Start focus';

  @override
  String get ok => 'OK';

  @override
  String get notifFocusTitle => 'Focussessie voltooid 🎉';

  @override
  String get notifFocusBody =>
      'Sessie voltooid, je wereld is gegroeid. Tijd voor pauze!';

  @override
  String get notifBreakTitle => 'Pauze voorbij';

  @override
  String get notifBreakBody => 'Laten we iets nieuws laten groeien.';

  @override
  String get motivationDone0 => 'Goed gedaan, weer een stap dichterbij! 🌟';

  @override
  String get motivationDone1 => 'Je wereld bedankt je 🌍';

  @override
  String get motivationDone2 => 'Focus staat je goed ✨';

  @override
  String get motivationDone3 => 'Kleine sessies, grote dromen 💪';

  @override
  String get motivationDone4 => 'Je was er, dat is wat telt 💛';

  @override
  String get motivationWilt0 => 'Je was al halverwege 💫 Nog één sessie?';

  @override
  String get motivationWilt1 =>
      'Iedereen heeft soms rust nodig. Kom terug als je er klaar voor bent 💛';

  @override
  String get motivationWilt2 =>
      'Geen zorgen, met de volgende sessie straalt het weer 🌸';

  @override
  String get motivationWilt3 =>
      'Je morgen-ik bedankt je vandaag-ik voor het opnieuw proberen ✨';

  @override
  String get motivationWilt4 =>
      'Kleine stappen tellen ook. Zullen we een kortere proberen? 🐢';

  @override
  String get chooseThemeTitle => 'Kies je wereld';

  @override
  String get chooseThemeBody =>
      'Wat wil je laten groeien terwijl je studeert? Je kunt altijd wisselen.';

  @override
  String get continueBtn => 'Doorgaan';

  @override
  String coins(int coins) {
    return '$coins munten';
  }

  @override
  String themeMinutes(int minutes) {
    return '$minutes min in deze wereld';
  }

  @override
  String get changeTheme => 'Wereld wisselen';

  @override
  String get levels => 'Niveaus';

  @override
  String get myCollection => 'Mijn collectie';

  @override
  String get emptyCollection =>
      'Voltooi een focussessie om je eerste te laten groeien!';

  @override
  String unlockWithTime(int minutes) {
    return 'Opent bij $minutes min';
  }

  @override
  String buyFor(int price) {
    return '$price 🪙';
  }

  @override
  String get selected => 'Gekozen';

  @override
  String get select => 'Kiezen';

  @override
  String get notEnoughCoins => 'Nog niet genoeg munten, blijf studeren!';

  @override
  String unlocked(String name) {
    return 'Ontgrendeld: $name';
  }

  @override
  String get statsToday => 'Vandaag';

  @override
  String get statsWeek => 'Deze week';

  @override
  String get statsTotal => 'Totaal';

  @override
  String get statsStreak => 'Reeks';

  @override
  String get statsLongest => 'Beste reeks';

  @override
  String get statsSessions => 'Sessies';

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen',
      one: '1 dag',
    );
    return '$_temp0';
  }

  @override
  String get last7Days => 'Laatste 7 dagen';

  @override
  String get settingsTimer => 'Timer';

  @override
  String get focusMinutes => 'Focusduur';

  @override
  String get shortBreakMinutes => 'Korte pauze';

  @override
  String get longBreakMinutes => 'Lange pauze';

  @override
  String get longBreakEvery => 'Lange pauze na';

  @override
  String sessionsCount(int count) {
    return '$count sessies';
  }

  @override
  String get settingsAppearance => 'Weergave';

  @override
  String get themeSystem => 'Systeem';

  @override
  String get themeLight => 'Licht';

  @override
  String get themeDark => 'Donker';

  @override
  String get settingsLanguage => 'Taal';

  @override
  String get languageSystem => 'Taal van apparaat';

  @override
  String get settingsAppliesNext =>
      'Timerwijzigingen gelden vanaf de volgende sessie.';

  @override
  String get loading => 'Laden…';

  @override
  String get errorGeneric => 'Er ging iets mis. Probeer het opnieuw.';

  @override
  String semanticTimer(int minutes, int seconds) {
    return 'Nog $minutes minuten $seconds seconden';
  }

  @override
  String get studyInThisWorld => 'Studeer in deze wereld';

  @override
  String get currentWorld => 'Je bent hier';

  @override
  String get lockedDuringSession => 'Dit kan niet tijdens een sessie.';

  @override
  String get buildThis => 'Bouw dit';

  @override
  String get buildingNext => 'Volgende bouwwerk';

  @override
  String get underConstruction => 'In aanbouw';

  @override
  String builtTimes(int count) {
    return '$count keer gebouwd';
  }

  @override
  String get notBuiltYet => 'Nog niet gebouwd. Bouw het met een focussessie!';

  @override
  String openedOn(String date) {
    return 'Geopend: $date';
  }

  @override
  String minutesOnBuilding(int minutes) {
    return 'Je studeerde hier $minutes min voor';
  }

  @override
  String get wiltedBuilding =>
      'Een beetje vervallen. De volgende sessie herstelt het.';

  @override
  String lockedNeeds(int minutes, int price) {
    return 'Opent na $minutes min of voor $price munten';
  }

  @override
  String get reduceMotion => 'Minder beweging';

  @override
  String get reduceMotionBody => 'Zet wereldanimaties uit';

  @override
  String worldSceneLabel(String name, int built, int total) {
    return '$name: $built van $total verdiend';
  }

  @override
  String get tapThemeToChange => 'Tik om van wereld te wisselen';

  @override
  String get ambientSound => 'Omgevingsgeluid';

  @override
  String get ambientSoundBody =>
      'Een zacht gezoem in de ruimte, bubbels en water onder zee';

  @override
  String themeRetired(String name, String next) {
    return 'De wereld \"$name\" is verwijderd. We hebben je naar $next verplaatst; je munten en minuten zijn veilig.';
  }

  @override
  String get panelExpand => 'Paneel uitklappen';

  @override
  String get panelCollapse => 'Paneel verkleinen';

  @override
  String get realSeasons => 'Echte seizoenen';

  @override
  String get realSeasonsBody =>
      'De boomgaard volgt het seizoen van de kalender';

  @override
  String plantedOn(String date) {
    return 'Geplant: $date';
  }

  @override
  String treesOf(int count) {
    return '$count bomen van deze vrucht';
  }

  @override
  String get zoneOpened => 'Een nieuw gebied is geopend!';

  @override
  String get greetingIstanbul => 'Merhaba';

  @override
  String get factIstanbul =>
      'Istanbul is de enige grote stad die op twee continenten ligt.';

  @override
  String get greetingParis => 'Bonjour';

  @override
  String get factParis =>
      'De Eiffeltoren groeit in de zomerhitte ongeveer 15 cm.';

  @override
  String get greetingRome => 'Ciao';

  @override
  String get factRome =>
      'Elke dag worden er duizenden euro\'s aan munten in de Trevifontein gegooid.';

  @override
  String get greetingTokyo => 'Konnichiwa';

  @override
  String get factTokyo =>
      'Tokio is het dichtstbevolkte stedelijke gebied ter wereld.';

  @override
  String get greetingCairo => 'Marhaba';

  @override
  String get factCairo =>
      'De piramides van Gizeh zijn het enige wereldwonder uit de oudheid dat nog staat.';

  @override
  String get greetingNewYork => 'Hello';

  @override
  String get factNewYork => 'In New York worden meer dan 800 talen gesproken.';

  @override
  String get greetingRio => 'Olá';

  @override
  String get factRio => 'Christus de Verlosser werd in 1931 voltooid.';

  @override
  String get greetingSydney => 'G\'day';

  @override
  String get factSydney =>
      'Het dak van het Opera House is bedekt met meer dan een miljoen tegels.';

  @override
  String get passport => 'Paspoort';

  @override
  String get passportHint =>
      'Elke sessie vliegt naar een stad en voegt een stempel toe.';

  @override
  String localTime(String time) {
    return 'Lokale tijd $time';
  }

  @override
  String visitedOn(String date) {
    return 'Bezocht: $date';
  }

  @override
  String minutesInCity(int minutes) {
    return 'Je studeerde hier $minutes min';
  }

  @override
  String get notVisitedYet => 'Nog niet bezocht';

  @override
  String get backToMap => 'Terug naar de kaart';

  @override
  String flyingTo(String name) {
    return 'Vliegt naar: $name';
  }

  @override
  String get mapPacific => 'Grote Oceaan';

  @override
  String get mapAtlantic => 'Atlantische Oceaan';

  @override
  String get mapIndian => 'Indische Oceaan';

  @override
  String get mapArctic => 'Noordelijke IJszee';

  @override
  String get mapSouthern => 'Zuidelijke Oceaan';

  @override
  String get mapNorthAmerica => 'Noord-Amerika';

  @override
  String get mapSouthAmerica => 'Zuid-Amerika';

  @override
  String get mapEurope => 'Europa';

  @override
  String get mapAfrica => 'Afrika';

  @override
  String get mapAsia => 'Azië';

  @override
  String get mapOceania => 'Oceanië';

  @override
  String get mapAntarctica => 'Antarctica';

  @override
  String get passportCityStamps => 'Stadsstempels';

  @override
  String get passportSpecialStamps => 'Speciale stempels';

  @override
  String get passportSpecialHint =>
      'Verdiend door hoe je reist. Tik op een stempel om te zien hoe.';

  @override
  String get stampLocked => 'Nog niet verdiend';

  @override
  String stampEarnedOn(String date) {
    return 'Verdiend op $date';
  }

  @override
  String newSpecialStamp(String name) {
    return 'Nieuwe speciale stempel: $name';
  }

  @override
  String get statFlights => 'Vluchten';

  @override
  String get statDistance => 'Afstand';

  @override
  String get statCities => 'Steden';

  @override
  String get statContinents => 'Continenten';

  @override
  String kmShort(String km) {
    return '$km km';
  }

  @override
  String get stampFirstFlight => 'Eerste vlucht';

  @override
  String get stampFirstFlightHow =>
      'Vlieg voor het eerst naar een nieuwe stad.';

  @override
  String get stampEurope => 'Europa';

  @override
  String get stampEuropeHow => 'Studeer in een Europese stad.';

  @override
  String get stampAsia => 'Azië';

  @override
  String get stampAsiaHow => 'Studeer in een Aziatische stad.';

  @override
  String get stampAfrica => 'Afrika';

  @override
  String get stampAfricaHow => 'Studeer in een Afrikaanse stad.';

  @override
  String get stampNorthAmerica => 'Noord-Amerika';

  @override
  String get stampNorthAmericaHow => 'Studeer in een Noord-Amerikaanse stad.';

  @override
  String get stampSouthAmerica => 'Zuid-Amerika';

  @override
  String get stampSouthAmericaHow => 'Studeer in een Zuid-Amerikaanse stad.';

  @override
  String get stampOceania => 'Oceanië';

  @override
  String get stampOceaniaHow => 'Studeer in een stad in Oceanië.';

  @override
  String get stampEquator => 'Evenaar over';

  @override
  String get stampEquatorHow => 'Vlieg van het ene halfrond naar het andere.';

  @override
  String get stampLongHaul => 'Lange afstand';

  @override
  String get stampLongHaulHow => 'Maak één vlucht van 8.000 km of meer.';

  @override
  String get stampNightLanding => 'Nachtlanding';

  @override
  String get stampNightLandingHow => 'Land in een stad als het daar nacht is.';

  @override
  String get stampHomecoming => 'Thuiskomst';

  @override
  String get stampHomecomingHow => 'Vlieg na een reis terug naar Istanbul.';

  @override
  String get stampExplorer => 'Ontdekker';

  @override
  String get stampExplorerHow => 'Vlieg in totaal 10.000 km.';

  @override
  String get stampAroundTheWorld => 'Rond de wereld';

  @override
  String get stampAroundTheWorldHow =>
      'Vlieg in totaal 40.075 km, één keer rond de evenaar.';

  @override
  String get stampFrequentFlyer => 'Vaste vlieger';

  @override
  String get stampFrequentFlyerHow => 'Maak 10 vluchten.';

  @override
  String get stampGoldFlyer => 'Gouden vlieger';

  @override
  String get stampGoldFlyerHow => 'Maak 25 vluchten.';

  @override
  String get stampWorldTour => 'Wereldreis voltooid';

  @override
  String get stampWorldTourHow => 'Bezoek elke stad van de reis.';

  @override
  String get tabTogether => 'Samen';

  @override
  String get togetherTitle => 'Samen studeren';

  @override
  String get togetherSubtitle =>
      'Focus tegelijk met je vrienden. Kamers openen alleen met een uitnodigingscode.';

  @override
  String get cafeCardTitle => 'Studeren in het café';

  @override
  String get cafeCardBody => 'Jij bepaalt de focus, pauze en rondes';

  @override
  String get roomRounds => 'Rondes';

  @override
  String get flightCardTitle => 'Samen vliegen';

  @override
  String get flightCardBody => 'Kies een route en vlieg samen';

  @override
  String get joinWithCode => 'Doe mee met een uitnodigingscode';

  @override
  String get codeHint => 'bijv. K7P2QM';

  @override
  String get join => 'Meedoen';

  @override
  String get codeNotFound => 'Geen open kamer met die code, of hij is vol.';

  @override
  String get demoNote =>
      'Voorbeeld: de anderen zijn voorlopig voorbeeldvrienden.';

  @override
  String get myTable => 'Mijn tafel';

  @override
  String get inviteCode => 'Uitnodigingscode';

  @override
  String get codeCopied => 'Code gekopieerd';

  @override
  String get startTogether => 'Iedereen is klaar, start';

  @override
  String get waitingHost => 'Wachten tot de host start…';

  @override
  String get roomFocus => 'Focus';

  @override
  String get roomBreak => 'Pauze';

  @override
  String get roomLayover => 'Tussenstop';

  @override
  String get roomLeave => 'Verlaten';

  @override
  String get roomLeaveTitle => 'De kamer verlaten?';

  @override
  String get roomLeaveBody =>
      'De anderen gaan door; alleen je nieuwste plant verwelkt.';

  @override
  String get flightLeaveTitle => 'Met de parachute eruit?';

  @override
  String get flightLeaveBody =>
      'Het vliegtuig vliegt door; alleen je nieuwste plant verwelkt.';

  @override
  String get stay => 'Blijven';

  @override
  String get roomDoneTitle => 'Jullie hebben het samen gedaan!';

  @override
  String roomDoneBody(Object minutes, Object coins) {
    return '$minutes min focus, $coins munten verdiend.';
  }

  @override
  String landedIn(Object city) {
    return 'Geland in $city! 🛬';
  }

  @override
  String seatsLeft(Object count) {
    return 'Nog $count plaatsen';
  }

  @override
  String get planFrom => 'Van';

  @override
  String get planTo => 'Naar';

  @override
  String planSummary(Object km, Object minutes) {
    return '$km km · $minutes min focus';
  }

  @override
  String planLegs(Object count) {
    return '$count etappes, 10 min tussenstop ertussen';
  }

  @override
  String get createFlight => 'Vlucht maken';

  @override
  String get openTable => 'Tafel openen';

  @override
  String get memberLeft => 'is weg';

  @override
  String get you => 'Jij';

  @override
  String get passportGroupStamps => 'Groepsvluchtstempels';

  @override
  String get passportGroupHint =>
      'Elke stad waar je met vrienden landt, krijgt een stempel in je paspoort.';

  @override
  String newCityStamp(Object city) {
    return '$city is gestempeld in je paspoort!';
  }

  @override
  String get statsCalendar => 'Laatste 12 weken';

  @override
  String get statsHours => 'Hoe laat op de dag?';

  @override
  String get statsBestDay => 'Beste dag';

  @override
  String get statsAverage => 'Daggemiddelde';

  @override
  String get statsLess => 'Minder';

  @override
  String get statsMore => 'Meer';

  @override
  String get statsEmptyTitle => 'Nog geen statistieken';

  @override
  String get statsEmptyBody =>
      'Voltooi je eerste focussessie en je reeks, grafieken en kalender verschijnen hier.';

  @override
  String statsStreakHint(int count) {
    return 'Langste reeks: $count dagen';
  }

  @override
  String get statsKeepGoing => 'Eén sessie vandaag houdt je reeks in leven!';

  @override
  String get statsStreakToday =>
      'Je hebt vandaag gestudeerd, de reeks gaat door';

  @override
  String statsDayValue(String day, int minutes) {
    return '$day: $minutes min';
  }

  @override
  String statsHourValue(int hour, int minutes) {
    return '$hour:00 · $minutes min';
  }

  @override
  String get introSkip => 'Overslaan';

  @override
  String get introNext => 'Volgende';

  @override
  String get introStart => 'Laten we beginnen';

  @override
  String get intro1Title => 'Focus, en je wereld groeit';

  @override
  String get intro1Body =>
      'Elke focussessie voegt iets toe aan je wereld: een boom, een dier, een gebouw, een stad.';

  @override
  String get intro2Title => 'Een zacht duwtje';

  @override
  String get intro2Body =>
      'Geef je halverwege op, dan verwelkt alleen je nieuwste plant. Voltooi je volgende sessie en hij komt weer tot leven.';

  @override
  String get intro3Title => 'Samen studeren';

  @override
  String get intro3Body =>
      'Focus met vrienden aan één cafétafel of op één vlucht, met één gedeelde timer.';

  @override
  String get roomNameTitle => 'Geef je kamer een naam';

  @override
  String get roomNameHint => 'bijv. Leeskamer';

  @override
  String get roomPresetReading => 'Leeskamer';

  @override
  String get roomPresetExam => 'Examenvoorbereiding';

  @override
  String get roomPresetCode => 'Programmeren';

  @override
  String get roomPresetLanguage => 'Taal oefenen';

  @override
  String get roomPresetQuiet => 'Stil studeren';

  @override
  String get roomCreate => 'Kamer openen';

  @override
  String get friendsTitle => 'Vrienden';

  @override
  String get friendsEmpty =>
      'Nog geen vrienden. Voeg iemand toe met zijn vriendcode.';

  @override
  String get addFriend => 'Vriend toevoegen';

  @override
  String get myFriendCode => 'Jouw vriendcode';

  @override
  String get myFriendCodeBody =>
      'Stuur deze code naar een vriend zodat die je kan toevoegen.';

  @override
  String get friendCodeHint => 'Code van je vriend';

  @override
  String friendAdded(String name) {
    return '$name is nu je vriend 🎉';
  }

  @override
  String get friendNotFound =>
      'Die code is ongeldig, of deze persoon staat al op je lijst.';

  @override
  String get friendOnline => 'Online';

  @override
  String get friendOffline => 'Offline';

  @override
  String friendInRoom(String room) {
    return 'Studeert · $room';
  }

  @override
  String get removeFriend => 'Vriend verwijderen';

  @override
  String get poke => 'Porren';

  @override
  String get sendCoffee => 'Stuur een koffie';

  @override
  String pokeSent(String name) {
    return 'Je hebt $name gepord 👉';
  }

  @override
  String pokeWait(String name) {
    return 'Even wachten, je hebt $name net gepord.';
  }

  @override
  String coffeeSent(String name) {
    return 'Koffie gestuurd naar $name ☕';
  }

  @override
  String eventPoke(String name) {
    return '$name heeft je gepord 👉';
  }

  @override
  String eventCoffee(String name) {
    return '$name stuurde je een koffie ☕';
  }

  @override
  String eventJoinedRoom(String name, String room) {
    return '$name is “$room” binnengekomen';
  }

  @override
  String eventFriendAdded(String name) {
    return 'Jij en $name zijn nu vrienden';
  }

  @override
  String eventMyPoke(String name) {
    return 'Je hebt $name gepord';
  }

  @override
  String eventMyCoffee(String name) {
    return 'Je stuurde $name een koffie';
  }

  @override
  String get activityTitle => 'Activiteit';

  @override
  String get activityEmpty => 'Nog niets. Por eens een vriend?';

  @override
  String get pokeBack => 'Terugporren';

  @override
  String get justNow => 'zojuist';

  @override
  String minutesAgo(int minutes) {
    return '$minutes min geleden';
  }

  @override
  String hoursAgo(int hours) {
    return '$hours u geleden';
  }

  @override
  String get roomSoundOn => 'Sfeergeluid aan';

  @override
  String get roomSoundOff => 'Sfeergeluid uit';

  @override
  String seatsSummary(int count) {
    return '$count studeren';
  }

  @override
  String get colorTheme => 'Kleurthema';

  @override
  String get paletteSage => 'Salie';

  @override
  String get paletteLavender => 'Lavendel';

  @override
  String get paletteOcean => 'Oceaan';

  @override
  String get paletteRose => 'Roos';

  @override
  String get paletteAmber => 'Amber';

  @override
  String get myCharacter => 'Mijn personage';

  @override
  String get editCharacter => 'Bewerk je personage';

  @override
  String get editCharacterBody =>
      'Kies je haar, kleding en accessoires; zo zie je eruit in het café en in het vliegtuig.';

  @override
  String get characterRandom => 'Verras me';

  @override
  String get tabSkin => 'Huid';

  @override
  String get tabHair => 'Haar';

  @override
  String get tabClothes => 'Kleding';

  @override
  String get tabAccessories => 'Accessoires';

  @override
  String get skinTone => 'Huidskleur';

  @override
  String get hairStyle => 'Kapsel';

  @override
  String get hairColor => 'Haarkleur';

  @override
  String get topColor => 'Bovenstuk';

  @override
  String get legsColor => 'Broek';

  @override
  String get headItem => 'Op je hoofd';

  @override
  String get faceItem => 'Op je gezicht';

  @override
  String get accessoryColor => 'Kleur accessoire';

  @override
  String get optionNone => 'Geen';

  @override
  String get hairShort => 'Kort';

  @override
  String get hairLong => 'Lang';

  @override
  String get hairBun => 'Knotje';

  @override
  String get hairCurly => 'Krullen';

  @override
  String get hairBob => 'Bob';

  @override
  String get hairPonytail => 'Paardenstaart';

  @override
  String get hairNone => 'Kaal';

  @override
  String get itemCap => 'Pet';

  @override
  String get itemBeanie => 'Muts';

  @override
  String get itemHeadphones => 'Koptelefoon';

  @override
  String get itemBow => 'Strik';

  @override
  String get itemGlasses => 'Bril';

  @override
  String get itemSunglasses => 'Zonnebril';

  @override
  String get itemBeard => 'Baard';

  @override
  String get focusSoundTitle => 'Focusgeluid';

  @override
  String get focusSoundWorld => 'Geluid van de wereld';

  @override
  String get soundOff => 'Uit';

  @override
  String get soundNature => 'Natuur en ruis';

  @override
  String get soundMusic => 'Muziek';

  @override
  String get soundRain => 'Regen';

  @override
  String get soundForest => 'Bos';

  @override
  String get soundOcean => 'Golven';

  @override
  String get soundFire => 'Openhaard';

  @override
  String get soundSpace => 'Ruimte';

  @override
  String get soundBrown => 'Bruine ruis';

  @override
  String get soundCafe => 'Café';

  @override
  String get soundCabin => 'Vliegtuigcabine';

  @override
  String get soundPiano => 'Rustige piano';

  @override
  String get soundPad => 'Ambient';

  @override
  String get showWorld => 'Toon mijn wereld';

  @override
  String get backToFocus => 'Terug naar focus';

  @override
  String get settingsFocusMode => 'Focusmodus';

  @override
  String get focusFullscreen => 'Focus op volledig scherm';

  @override
  String get focusFullscreenBody =>
      'Sessies openen op volledig scherm met de timer en wat je laat groeien';

  @override
  String get strictMode => 'Strikte modus';

  @override
  String get strictModeBody =>
      'De app verlaten tijdens focus beëindigt de sessie';

  @override
  String get strictGrace => 'Toegestane tijd buiten de app';

  @override
  String strictGraceValue(int seconds) {
    return '$seconds s';
  }

  @override
  String get strictFailedTitle => 'Sessie beëindigd';

  @override
  String get strictFailedBody =>
      'Je verliet de app in strikte modus, dus deze sessie telt niet. Je nieuwste stuk is wat versleten.';

  @override
  String get strictNotifTitle => 'Kom terug naar Focus: Study Mate!';

  @override
  String strictNotifBody(int seconds) {
    return 'Strikte modus staat aan: kom binnen $seconds seconden terug of de sessie stopt.';
  }

  @override
  String get strictLocked => 'De app verlaten is uit tot de sessie voorbij is.';

  @override
  String get inviteFriend => 'Nodig een vriend uit';

  @override
  String inviteMessage(String code) {
    return 'Laten we samen focussen in Focus: Study Mate! Voeg me toe met mijn vriendcode: $code';
  }

  @override
  String get messageFriend => 'Bericht';

  @override
  String get chatHint => 'Schrijf een bericht…';

  @override
  String get chatSend => 'Verstuur';

  @override
  String chatEmpty(String name) {
    return 'Zeg hoi tegen $name 👋';
  }

  @override
  String eventMessage(String name) {
    return '$name stuurde je een bericht 💬';
  }

  @override
  String get quick1 => 'Laten we studeren! 📚';

  @override
  String get quick2 => 'Waar werk je aan?';

  @override
  String get quick3 => 'Pauze? ☕';

  @override
  String get quick4 => 'Jij kunt het! 💪';

  @override
  String get reply1 => 'Zeker, ik doe mee! 📚';

  @override
  String get reply2 => 'Wiskunde nu, bijna klaar.';

  @override
  String get reply3 => 'Bedankt, jij ook! 💪';

  @override
  String get reply4 => 'Na deze sessie koffie? ☕';

  @override
  String get parachuteBye => 'Tot op de grond! 🪂';

  @override
  String get parachuteCost =>
      'Focus halverwege gestopt: je nieuwste stuk is wat versleten 🥀';

  @override
  String get visitWorld => 'Bezoek hun wereld';

  @override
  String get leaveHeart => 'Laat een hartje achter';

  @override
  String get heartSent => 'Hartje gestuurd! ❤️';

  @override
  String get leaderboard => 'Ranglijst';

  @override
  String get rankWeek => 'Deze week';

  @override
  String get rankMonth => 'Deze maand';

  @override
  String get rankAll => 'Altijd';

  @override
  String playerLevel(int level) {
    return 'Niveau $level';
  }

  @override
  String levelToNext(int minutes) {
    return 'Nog $minutes min tot het volgende niveau';
  }

  @override
  String get rankYou => 'Jij';

  @override
  String rankPlace(int place) {
    return 'Je staat #$place';
  }

  @override
  String rankBehind(int minutes, String name) {
    return 'Nog $minutes min om $name in te halen';
  }

  @override
  String get rankLeading => 'Je staat bovenaan! Ga zo door 🏆';

  @override
  String get weeklyChampion => 'Jij was vorige week kampioen! 🏆';

  @override
  String weeklyPodium(int place) {
    return 'Je werd vorige week #$place! 🎉';
  }

  @override
  String get weeklyRecap => 'Een nieuwe week is begonnen';

  @override
  String weeklyMinutes(int minutes) {
    return 'Vorige week focuste je $minutes min.';
  }

  @override
  String weeklyPrize(int coins) {
    return '+$coins 🪙 prijs';
  }

  @override
  String get weeklyGo => 'Laat het deze week weer zien 💪';

  @override
  String get weeklyNice => 'Top!';

  @override
  String overtaken(String name) {
    return '$name heeft je net ingehaald op de ranglijst! Start een focus om terug te komen 🔥';
  }

  @override
  String heldNotices(int count) {
    return '$count meldingen kwamen binnen terwijl je focuste';
  }

  @override
  String get seeAll => 'Bekijk';

  @override
  String get greetingLondon => 'Hello';

  @override
  String get factLondon =>
      'Big Ben is eigenlijk de naam van de grote klok in de klokkentoren.';

  @override
  String get greetingMoscow => 'Privet';

  @override
  String get factMoscow =>
      'De Basiliuskathedraal heeft negen kapellen, elk met een eigen koepel.';

  @override
  String get greetingDubai => 'Marhaba';

  @override
  String get factDubai =>
      'De Burj Khalifa is met 828 meter het hoogste gebouw ter wereld.';

  @override
  String get greetingAgra => 'Namaste';

  @override
  String get factAgra =>
      'Het witte marmer van de Taj Mahal lijkt van kleur te veranderen van zonsopgang tot zonsondergang.';

  @override
  String get greetingBeijing => 'Nǐ hǎo';

  @override
  String get factBeijing =>
      'De Tempel van de Hemel werd gebouwd zonder één enkele spijker.';

  @override
  String get greetingCapeTown => 'Howzit';

  @override
  String get factCapeTown =>
      'De Tafelberg is een van de oudste bergen op aarde.';

  @override
  String get greetingAntarctica => 'Brrr!';

  @override
  String get factAntarctica =>
      'Antarctica bevat ongeveer 70% van al het zoete water op aarde.';

  @override
  String get greetingMachuPicchu => 'Hola';

  @override
  String get factMachuPicchu =>
      'Machu Picchu werd door de Inca\'s gebouwd zonder mortel.';

  @override
  String get greetingMexico => '¡Hola!';

  @override
  String get factMexico =>
      'Bij de equinox glijdt een schaduwslang langs de trappen van Chichén Itzá.';

  @override
  String get greetingSanFrancisco => 'Hey there';

  @override
  String get factSanFrancisco =>
      'De Golden Gate Bridge is geverfd in een kleur die International Orange heet.';

  @override
  String get stampAntarctica => 'Antarctica';

  @override
  String get stampAntarcticaHow => 'Studeer op Antarctica.';

  @override
  String friendFocusing(int minutes) {
    return 'Focust · $minutes min vandaag';
  }

  @override
  String friendOnlineToday(int minutes) {
    return 'Online · $minutes min vandaag';
  }

  @override
  String get socialSignInTitle => 'Studeer met je vrienden';

  @override
  String get socialSignInBody =>
      'Log in om vrienden toe te voegen en te zien wie er focust.';

  @override
  String get signInWithApple => 'Inloggen met Apple';

  @override
  String get signInFailed => 'Inloggen mislukt. Probeer het opnieuw.';

  @override
  String get nicknameTitle => 'Hoe moeten vrienden je zien?';

  @override
  String get nicknameHint => 'Bijnaam';

  @override
  String get nicknameSave => 'Opslaan';

  @override
  String get accountMenu => 'Account';

  @override
  String get signOut => 'Uitloggen';

  @override
  String get deleteAccount => 'Account verwijderen';

  @override
  String get deleteAccountBody =>
      'Je account, vriendenlijst en alles wat je stuurde wordt definitief verwijderd. Je wereld en statistieken blijven op deze telefoon.';

  @override
  String get deleteAccountDone => 'Je account is verwijderd.';

  @override
  String get actionFailed => 'Er ging iets mis. Probeer het opnieuw.';

  @override
  String get blockFriend => 'Blokkeren';

  @override
  String get blockFriendBody =>
      'Diegene wordt verwijderd en kan je niet meer toevoegen of iets sturen.';

  @override
  String get reportFriend => 'Melden';

  @override
  String get reportSent => 'Bedankt, we gaan ernaar kijken.';

  @override
  String get renovate => 'Inrichten';

  @override
  String get renovatePick => 'Tik op iets om het te verplaatsen';

  @override
  String renovatePlace(String name) {
    return 'Tik nu waar $name moet komen';
  }

  @override
  String get renovateCantGo => 'Dat kan daar niet';

  @override
  String get renovateUnlockFirst => 'Ontgrendel het eerst';

  @override
  String get renovateDone => 'Klaar';

  @override
  String get renovateReset => 'Herstellen';

  @override
  String get deskLaptop => 'Laptop';

  @override
  String get deskNotebook => 'Schrift';

  @override
  String get deskTablet => 'Tablet';

  @override
  String get deskBook => 'Boek';

  @override
  String get pickSeat => 'Tik op een lege stoel om daar te zitten';

  @override
  String get greetingMecca => 'As-salamu alaykum';

  @override
  String get factMecca =>
      'Elk jaar lopen miljoenen pelgrims rond de Kaäba, in het hart van de Grote Moskee.';

  @override
  String get charDone => 'Klaar';

  @override
  String get charCancel => 'Annuleren';

  @override
  String get customColor => 'Elke kleur';

  @override
  String get outfitStyle => 'Outfit';

  @override
  String get hairSpiky => 'Stekels';

  @override
  String get hairBraids => 'Vlechten';

  @override
  String get hairAfro => 'Afro';

  @override
  String get hairMohawk => 'Hanenkam';

  @override
  String get hairWavy => 'Golvend';

  @override
  String get itemBeret => 'Baret';

  @override
  String get itemBandana => 'Bandana';

  @override
  String get itemFlower => 'Bloem';

  @override
  String get itemCrown => 'Kroon';

  @override
  String get itemRoundGlasses => 'Ronde bril';

  @override
  String get itemMustache => 'Snor';

  @override
  String get itemEarrings => 'Oorbellen';

  @override
  String get itemFreckles => 'Sproeten';

  @override
  String get outfitHoodie => 'Hoodie';

  @override
  String get outfitCollar => 'Overhemd';

  @override
  String get outfitJacket => 'Jasje';

  @override
  String get outfitTie => 'Stropdas';

  @override
  String get outfitScarf => 'Sjaal';

  @override
  String get townBuild => 'Bouwen';

  @override
  String get townHintPick => 'Kies iets en tik dan op een vakje';

  @override
  String townHintPlace(Object name) {
    return 'Tik waar $name komt';
  }

  @override
  String get townHintPaint => 'Tik vakjes om te kleuren, nog eens om te wissen';

  @override
  String get townHintSelected =>
      'Draai het, verwijder het of tik een nieuw vakje om het te verplaatsen';

  @override
  String get townTabBuildings => 'Gebouwen';

  @override
  String get townTabDecor => 'Natuur';

  @override
  String get townTabGround => 'Grond';

  @override
  String get townRoad => 'Weg';

  @override
  String get townWater => 'Vijver';

  @override
  String get townErase => 'Gum';

  @override
  String get townTurn => 'Draaien';

  @override
  String get townRemove => 'Verwijderen';

  @override
  String get townOnMap => 'Op de kaart';

  @override
  String get townToPlace => 'Plaatsen';

  @override
  String openWithCoins(Object coins) {
    return 'Kies om te openen: $coins munten';
  }

  @override
  String get decorTree => 'Boom';

  @override
  String get decorPine => 'Den';

  @override
  String get decorFlowers => 'Bloemen';

  @override
  String get decorFence => 'Hek';

  @override
  String get decorRock => 'Rots';

  @override
  String get decorKennel => 'Hondenhok';

  @override
  String get decorDock => 'Steiger';

  @override
  String get editWorld => 'Mijn wereld bewerken';

  @override
  String get openRoom => 'Kamer openen';

  @override
  String get openRoomBody => 'Focus tegelijk met je vrienden';

  @override
  String get liveNow => 'Nu';

  @override
  String get openRooms => 'Open kamers';

  @override
  String get noOpenRooms => 'Geen open kamers. Open de eerste tafel!';

  @override
  String get sitNext => 'Aanschuiven';

  @override
  String roomPeople(Object count) {
    return '$count personen';
  }

  @override
  String get inviteEmptyTitle => 'Samen beter';

  @override
  String get inviteEmptyBody =>
      'Nodig een vriend uit en studeer aan dezelfde tafel.';

  @override
  String get weeklyGoalTitle => 'Wekelijks groepsdoel';

  @override
  String weeklyGoalBody(Object done, Object goal) {
    return '$done / $goal u samen';
  }

  @override
  String weeklyGoalDone(Object coins) {
    return 'Doel bereikt! +$coins 🪙';
  }

  @override
  String get shareRoom => 'Delen';

  @override
  String shareRoomMessage(Object code) {
    return 'Kom aan mijn tafel in Focus: Study Mate! Code: $code';
  }

  @override
  String togetherBonus(Object coins) {
    return '+$coins 🪙 samenbonus';
  }

  @override
  String get togetherBonusHint =>
      'Sessies met een vriend leveren +25% munten op';

  @override
  String jointStreak(Object count) {
    return '$count dagen reeks samen';
  }

  @override
  String get settingsAbout => 'Over';

  @override
  String get privacyPolicy => 'Privacybeleid';

  @override
  String get adPrivacy => 'Privacykeuzes voor advertenties';

  @override
  String get supportPage => 'Ondersteuning';

  @override
  String get roomSignInTitle => 'Log in om samen te studeren';

  @override
  String get roomSignInBody =>
      'Log in om in dezelfde kamer als je vrienden te studeren. Of doe als gast mee met alleen een naam, zonder account.';

  @override
  String get roomNeedsNickname => 'Kies eerst je bijnaam op het tabblad Samen.';

  @override
  String get signInWithGoogle => 'Inloggen met Google';

  @override
  String get orGuest => 'of doe mee zonder account';

  @override
  String get guestNameHint => 'Je naam in de kamer';

  @override
  String get continueAsGuest => 'Doorgaan als gast';

  @override
  String get faceMood => 'Gezichtsuitdrukking';

  @override
  String get moodSmile => 'Glimlach';

  @override
  String get moodGrin => 'Grijns';

  @override
  String get moodWink => 'Knipoog';

  @override
  String get moodSurprised => 'Verrast';

  @override
  String get moodSleepy => 'Slaperig';

  @override
  String get moodCalm => 'Kalm';

  @override
  String get widgetPaused => 'Gepauzeerd';

  @override
  String get widgetIdle => 'Klaar om te focussen?';

  @override
  String widgetStreak(int n) {
    return '$n dagen op rij';
  }

  @override
  String get watchToUnlock => 'Bekijk een video om te ontgrendelen';

  @override
  String get adNotReady =>
      'De video is nog niet klaar. Probeer het zo opnieuw.';

  @override
  String get coinAdTitle => 'Gratis munten';

  @override
  String coinAdBody(int coins) {
    return 'Bekijk een korte video en krijg $coins munten. Dit kan eens per 3 uur.';
  }

  @override
  String get coinAdWatch => 'Video bekijken';

  @override
  String coinAdDone(int coins) {
    return '+$coins munten!';
  }

  @override
  String get nameNotAllowed => 'Deze naam is niet toegestaan. Kies een andere.';

  @override
  String get termsOfUse => 'Gebruiksvoorwaarden';

  @override
  String get signInAgree =>
      'Door verder te gaan ga je akkoord met de Gebruiksvoorwaarden en het Privacybeleid.';

  @override
  String get soundCredits => 'Geluidsbronnen';

  @override
  String get soundCreditsNote =>
      'Opnames in de focusgeluiden, ingekort en herhaald voor de app. Tik erop om de bron te openen.';
}
