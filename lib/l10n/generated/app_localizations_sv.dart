// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Swedish (`sv`).
class AppLocalizationsSv extends AppLocalizations {
  AppLocalizationsSv([String locale = 'sv']) : super(locale);

  @override
  String get appTitle => 'Focus: Study Mate';

  @override
  String get tabFocus => 'Fokus';

  @override
  String get tabWorld => 'Min värld';

  @override
  String get tabStats => 'Statistik';

  @override
  String get tabSettings => 'Inställningar';

  @override
  String get phaseFocus => 'Fokus';

  @override
  String get phaseShortBreak => 'Kort paus';

  @override
  String get phaseLongBreak => 'Lång paus';

  @override
  String get start => 'Starta';

  @override
  String get pause => 'Pausa';

  @override
  String get resume => 'Fortsätt';

  @override
  String get giveUp => 'Ge upp';

  @override
  String get skipBreak => 'Hoppa över paus';

  @override
  String pausesLeft(int count) {
    return '$count pauser kvar';
  }

  @override
  String get noPausesLeft => 'Inga pauser kvar, du klarar det!';

  @override
  String pausedHint(int minutes) {
    return 'Pausad. Kom tillbaka inom $minutes min, annars vissnar det nyaste i din värld.';
  }

  @override
  String growing(String name) {
    return 'Växer: $name';
  }

  @override
  String get giveUpTitle => 'Avbryta passet?';

  @override
  String get giveUpBody =>
      'Det nyaste i din värld vissnar lite. Ett avslutat pass väcker det till liv igen.';

  @override
  String get giveUpGraceBody => 'Du har precis börjat, inget vissnar.';

  @override
  String get keepGoing => 'Fortsätt';

  @override
  String get giveUpConfirm => 'Avbryt';

  @override
  String get sessionDoneTitle => 'Passet klart!';

  @override
  String rewardMinutes(int minutes) {
    return '+$minutes min studier';
  }

  @override
  String rewardCoins(int coins) {
    return '+$coins mynt';
  }

  @override
  String newLevelUnlocked(String name) {
    return 'Upplåst: $name';
  }

  @override
  String get revived => 'Allt som vissnat är fräscht igen ✨';

  @override
  String get wiltedTitle => 'Ditt senaste föremål tog lite skada';

  @override
  String get notWiltedTitle => 'Passet avslutat';

  @override
  String get pauseTooLongTitle => 'Pausen blev för lång';

  @override
  String get breakDoneTitle => 'Pausen är slut';

  @override
  String get breakDoneBody => 'Redo för nästa fokuspass?';

  @override
  String get startBreak => 'Starta paus';

  @override
  String get startFocus => 'Starta fokus';

  @override
  String get ok => 'OK';

  @override
  String get notifFocusTitle => 'Fokuspass klart 🎉';

  @override
  String get notifFocusBody =>
      'Passet klart, din värld har vuxit. Dags för paus!';

  @override
  String get notifBreakTitle => 'Pausen är slut';

  @override
  String get notifBreakBody => 'Låt oss odla något nytt.';

  @override
  String get motivationDone0 => 'Snyggt, ett steg närmare! 🌟';

  @override
  String get motivationDone1 => 'Din värld tackar dig 🌍';

  @override
  String get motivationDone2 => 'Fokus klär dig ✨';

  @override
  String get motivationDone3 => 'Små pass, stora drömmar 💪';

  @override
  String get motivationDone4 => 'Du dök upp, det är det som räknas 💛';

  @override
  String get motivationWilt0 => 'Du var halvvägs 💫 Ett pass till?';

  @override
  String get motivationWilt1 =>
      'Alla behöver vila. Kom tillbaka när du är redo 💛';

  @override
  String get motivationWilt2 =>
      'Ingen fara, nästa pass får den att lysa igen 🌸';

  @override
  String get motivationWilt3 =>
      'Morgondagens du tackar dagens du för ett nytt försök ✨';

  @override
  String get motivationWilt4 =>
      'Små steg räknas också. Ska vi prova ett kortare? 🐢';

  @override
  String get chooseThemeTitle => 'Välj din värld';

  @override
  String get chooseThemeBody =>
      'Vad vill du odla medan du pluggar? Du kan byta när som helst.';

  @override
  String get continueBtn => 'Fortsätt';

  @override
  String coins(int coins) {
    return '$coins mynt';
  }

  @override
  String themeMinutes(int minutes) {
    return '$minutes min i den här världen';
  }

  @override
  String get changeTheme => 'Byt värld';

  @override
  String get levels => 'Nivåer';

  @override
  String get myCollection => 'Min samling';

  @override
  String get emptyCollection =>
      'Avsluta ett fokuspass för att odla din första sak!';

  @override
  String unlockWithTime(int minutes) {
    return 'Öppnas vid $minutes min';
  }

  @override
  String buyFor(int price) {
    return '$price 🪙';
  }

  @override
  String get selected => 'Vald';

  @override
  String get select => 'Välj';

  @override
  String get notEnoughCoins => 'Inte tillräckligt med mynt, fortsätt plugga!';

  @override
  String unlocked(String name) {
    return 'Upplåst: $name';
  }

  @override
  String get statsToday => 'Idag';

  @override
  String get statsWeek => 'Denna vecka';

  @override
  String get statsTotal => 'Totalt';

  @override
  String get statsStreak => 'Svit';

  @override
  String get statsLongest => 'Bästa svit';

  @override
  String get statsSessions => 'Pass';

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagar',
      one: '1 dag',
    );
    return '$_temp0';
  }

  @override
  String get last7Days => 'Senaste 7 dagarna';

  @override
  String get settingsTimer => 'Timer';

  @override
  String get focusMinutes => 'Fokuslängd';

  @override
  String get shortBreakMinutes => 'Kort paus';

  @override
  String get longBreakMinutes => 'Lång paus';

  @override
  String get longBreakEvery => 'Lång paus efter';

  @override
  String sessionsCount(int count) {
    return '$count pass';
  }

  @override
  String get settingsAppearance => 'Utseende';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Ljust';

  @override
  String get themeDark => 'Mörkt';

  @override
  String get settingsLanguage => 'Språk';

  @override
  String get languageSystem => 'Enhetens språk';

  @override
  String get settingsAppliesNext => 'Timerändringar gäller från nästa pass.';

  @override
  String get loading => 'Laddar…';

  @override
  String get errorGeneric => 'Något gick fel. Försök igen.';

  @override
  String semanticTimer(int minutes, int seconds) {
    return '$minutes minuter $seconds sekunder kvar';
  }

  @override
  String get studyInThisWorld => 'Plugga i den här världen';

  @override
  String get currentWorld => 'Du är här';

  @override
  String get lockedDuringSession => 'Kan inte ändras under ett pass.';

  @override
  String get buildThis => 'Bygg detta';

  @override
  String get buildingNext => 'Byggs härnäst';

  @override
  String get underConstruction => 'Under uppbyggnad';

  @override
  String builtTimes(int count) {
    return 'Byggd $count gånger';
  }

  @override
  String get notBuiltYet => 'Inte byggd än. Bygg den med ett fokuspass!';

  @override
  String openedOn(String date) {
    return 'Öppnad $date';
  }

  @override
  String minutesOnBuilding(int minutes) {
    return 'Du pluggade $minutes min för detta';
  }

  @override
  String get wiltedBuilding => 'Lite eftersatt. Nästa pass fixar det.';

  @override
  String lockedNeeds(int minutes, int price) {
    return 'Öppnas vid $minutes min eller för $price mynt';
  }

  @override
  String get reduceMotion => 'Minska rörelse';

  @override
  String get reduceMotionBody => 'Stänger av världsanimationer';

  @override
  String worldSceneLabel(String name, int built, int total) {
    return '$name: $built av $total uppnådda';
  }

  @override
  String get tapThemeToChange => 'Tryck för att byta värld';

  @override
  String get ambientSound => 'Omgivningsljud';

  @override
  String get ambientSoundBody =>
      'Mjukt brus i rymden, bubblor och vatten under havet';

  @override
  String themeRetired(String name, String next) {
    return 'Världen \"$name\" har tagits bort. Vi flyttade dig till $next; dina mynt och minuter är kvar.';
  }

  @override
  String get panelExpand => 'Visa panel';

  @override
  String get panelCollapse => 'Dölj panel';

  @override
  String get realSeasons => 'Riktiga årstider';

  @override
  String get realSeasonsBody => 'Fruktträdgården följer kalenderns årstid';

  @override
  String plantedOn(String date) {
    return 'Planterad $date';
  }

  @override
  String treesOf(int count) {
    return '$count träd av denna frukt';
  }

  @override
  String get zoneOpened => 'Ett nytt område har öppnats!';

  @override
  String get greetingIstanbul => 'Merhaba';

  @override
  String get factIstanbul =>
      'Istanbul är den enda storstaden som ligger på två kontinenter.';

  @override
  String get greetingParis => 'Bonjour';

  @override
  String get factParis => 'Eiffeltornet växer cirka 15 cm i sommarvärmen.';

  @override
  String get greetingRome => 'Ciao';

  @override
  String get factRome =>
      'Varje dag kastas mynt för tusentals euro i Fontana di Trevi.';

  @override
  String get greetingTokyo => 'Konnichiwa';

  @override
  String get factTokyo => 'Tokyo är världens folkrikaste storstadsområde.';

  @override
  String get greetingCairo => 'Marhaba';

  @override
  String get factCairo =>
      'Pyramiderna i Giza är det enda av antikens underverk som fortfarande står.';

  @override
  String get greetingNewYork => 'Hello';

  @override
  String get factNewYork => 'Över 800 språk talas i New York.';

  @override
  String get greetingRio => 'Olá';

  @override
  String get factRio => 'Kristusstatyn färdigställdes 1931.';

  @override
  String get greetingSydney => 'G\'day';

  @override
  String get factSydney =>
      'Operahusets tak i Sydney täcks av över en miljon plattor.';

  @override
  String get passport => 'Pass';

  @override
  String get passportHint =>
      'Varje pass flyger till en stad och ger en stämpel.';

  @override
  String localTime(String time) {
    return 'Lokal tid $time';
  }

  @override
  String visitedOn(String date) {
    return 'Besökt $date';
  }

  @override
  String minutesInCity(int minutes) {
    return 'Du pluggade $minutes min här';
  }

  @override
  String get notVisitedYet => 'Inte besökt än';

  @override
  String get backToMap => 'Tillbaka till kartan';

  @override
  String flyingTo(String name) {
    return 'Flyger till $name';
  }

  @override
  String get mapPacific => 'Stilla havet';

  @override
  String get mapAtlantic => 'Atlanten';

  @override
  String get mapIndian => 'Indiska oceanen';

  @override
  String get mapArctic => 'Norra ishavet';

  @override
  String get mapSouthern => 'Södra ishavet';

  @override
  String get mapNorthAmerica => 'Nordamerika';

  @override
  String get mapSouthAmerica => 'Sydamerika';

  @override
  String get mapEurope => 'Europa';

  @override
  String get mapAfrica => 'Afrika';

  @override
  String get mapAsia => 'Asien';

  @override
  String get mapOceania => 'Oceanien';

  @override
  String get mapAntarctica => 'Antarktis';

  @override
  String get passportCityStamps => 'Stadsstämplar';

  @override
  String get passportSpecialStamps => 'Specialstämplar';

  @override
  String get passportSpecialHint =>
      'Du får dem genom hur du reser. Tryck för att se hur.';

  @override
  String get stampLocked => 'Inte uppnådd än';

  @override
  String stampEarnedOn(String date) {
    return 'Uppnådd $date';
  }

  @override
  String newSpecialStamp(String name) {
    return 'Ny specialstämpel: $name';
  }

  @override
  String get statFlights => 'Flyg';

  @override
  String get statDistance => 'Distans';

  @override
  String get statCities => 'Städer';

  @override
  String get statContinents => 'Kontinenter';

  @override
  String kmShort(String km) {
    return '$km km';
  }

  @override
  String get stampFirstFlight => 'Första flyget';

  @override
  String get stampFirstFlightHow => 'Flyg till en ny stad för första gången.';

  @override
  String get stampEurope => 'Europa';

  @override
  String get stampEuropeHow => 'Plugga i en europeisk stad.';

  @override
  String get stampAsia => 'Asien';

  @override
  String get stampAsiaHow => 'Plugga i en asiatisk stad.';

  @override
  String get stampAfrica => 'Afrika';

  @override
  String get stampAfricaHow => 'Plugga i en afrikansk stad.';

  @override
  String get stampNorthAmerica => 'Nordamerika';

  @override
  String get stampNorthAmericaHow => 'Plugga i en nordamerikansk stad.';

  @override
  String get stampSouthAmerica => 'Sydamerika';

  @override
  String get stampSouthAmericaHow => 'Plugga i en sydamerikansk stad.';

  @override
  String get stampOceania => 'Oceanien';

  @override
  String get stampOceaniaHow => 'Plugga i en stad i Oceanien.';

  @override
  String get stampEquator => 'Ekvatorpassage';

  @override
  String get stampEquatorHow => 'Flyg från ett halvklot till det andra.';

  @override
  String get stampLongHaul => 'Långdistans';

  @override
  String get stampLongHaulHow => 'Gör ett flyg på 8 000 km eller mer.';

  @override
  String get stampNightLanding => 'Nattlandning';

  @override
  String get stampNightLandingHow => 'Landa i en stad när det är natt där.';

  @override
  String get stampHomecoming => 'Hemkomst';

  @override
  String get stampHomecomingHow => 'Återvänd till Istanbul efter en resa.';

  @override
  String get stampExplorer => 'Upptäckare';

  @override
  String get stampExplorerHow => 'Flyg totalt 10 000 km.';

  @override
  String get stampAroundTheWorld => 'Jorden runt';

  @override
  String get stampAroundTheWorldHow =>
      'Flyg totalt 40 075 km, ett varv runt ekvatorn.';

  @override
  String get stampFrequentFlyer => 'Flitig flygare';

  @override
  String get stampFrequentFlyerHow => 'Gör 10 flyg.';

  @override
  String get stampGoldFlyer => 'Guldflygare';

  @override
  String get stampGoldFlyerHow => 'Gör 25 flyg.';

  @override
  String get stampWorldTour => 'Världsturné klar';

  @override
  String get stampWorldTourHow => 'Besök varje stad på rutten.';

  @override
  String get tabTogether => 'Tillsammans';

  @override
  String get togetherTitle => 'Plugga tillsammans';

  @override
  String get togetherSubtitle =>
      'Fokusera samtidigt som dina vänner. Rum öppnas bara med en inbjudningskod.';

  @override
  String get cafeCardTitle => 'Plugga på café';

  @override
  String get cafeCardBody => 'Du väljer fokus, paus och omgångar';

  @override
  String get roomRounds => 'Omgångar';

  @override
  String get flightCardTitle => 'Flyg tillsammans';

  @override
  String get flightCardBody => 'Välj en rutt och flyg tillsammans';

  @override
  String get joinWithCode => 'Gå med via inbjudningskod';

  @override
  String get codeHint => 't.ex. K7P2QM';

  @override
  String get join => 'Gå med';

  @override
  String get codeNotFound =>
      'Inget öppet rum med den koden, eller så är det fullt.';

  @override
  String get demoNote =>
      'Förhandsvisning: de andra är exempelvänner för tillfället.';

  @override
  String get myTable => 'Mitt bord';

  @override
  String get inviteCode => 'Inbjudningskod';

  @override
  String get codeCopied => 'Koden kopierad';

  @override
  String get startTogether => 'Alla redo, starta';

  @override
  String get waitingHost => 'Väntar på att värden startar…';

  @override
  String get roomFocus => 'Fokus';

  @override
  String get roomBreak => 'Paus';

  @override
  String get roomLayover => 'Mellanlandning';

  @override
  String get roomLeave => 'Lämna';

  @override
  String get roomLeaveTitle => 'Lämna rummet?';

  @override
  String get roomLeaveBody =>
      'De andra fortsätter; bara din senaste växt vissnar.';

  @override
  String get flightLeaveTitle => 'Hoppa fallskärm?';

  @override
  String get flightLeaveBody =>
      'Planet flyger vidare; bara din senaste växt vissnar.';

  @override
  String get stay => 'Stanna';

  @override
  String get roomDoneTitle => 'Ni klarade det tillsammans!';

  @override
  String roomDoneBody(Object minutes, Object coins) {
    return '$minutes min fokus, $coins mynt intjänade.';
  }

  @override
  String landedIn(Object city) {
    return 'Landat i $city! 🛬';
  }

  @override
  String seatsLeft(Object count) {
    return '$count platser kvar';
  }

  @override
  String get planFrom => 'Från';

  @override
  String get planTo => 'Till';

  @override
  String planSummary(Object km, Object minutes) {
    return '$km km · $minutes min fokus';
  }

  @override
  String planLegs(Object count) {
    return '$count etapper, 10 min mellanlandning emellan';
  }

  @override
  String get createFlight => 'Skapa flyg';

  @override
  String get openTable => 'Öppna bord';

  @override
  String get memberLeft => 'gick';

  @override
  String get you => 'Du';

  @override
  String get passportGroupStamps => 'Gruppflygstämplar';

  @override
  String get passportGroupHint =>
      'Varje stad du landar i med vänner hamnar i ditt pass.';

  @override
  String newCityStamp(Object city) {
    return '$city är stämplad i ditt pass!';
  }

  @override
  String get statsCalendar => 'Senaste 12 veckorna';

  @override
  String get statsHours => 'Vilken tid på dagen?';

  @override
  String get statsBestDay => 'Bästa dag';

  @override
  String get statsAverage => 'Dagligt snitt';

  @override
  String get statsLess => 'Mindre';

  @override
  String get statsMore => 'Mer';

  @override
  String get statsEmptyTitle => 'Ingen statistik än';

  @override
  String get statsEmptyBody =>
      'Avsluta ditt första fokuspass så visas svit, diagram och kalender här.';

  @override
  String statsStreakHint(int count) {
    return 'Längsta svit: $count dagar';
  }

  @override
  String get statsKeepGoing => 'Ett pass idag håller din svit vid liv!';

  @override
  String get statsStreakToday => 'Du pluggade idag, sviten fortsätter';

  @override
  String statsDayValue(String day, int minutes) {
    return '$day: $minutes min';
  }

  @override
  String statsHourValue(int hour, int minutes) {
    return '$hour:00 · $minutes min';
  }

  @override
  String get introSkip => 'Hoppa över';

  @override
  String get introNext => 'Nästa';

  @override
  String get introStart => 'Kom igång';

  @override
  String get intro1Title => 'Fokusera och se din värld växa';

  @override
  String get intro1Body =>
      'Varje fokuspass lägger till något i din värld: ett träd, ett djur, en byggnad, en stad.';

  @override
  String get intro2Title => 'En mild knuff';

  @override
  String get intro2Body =>
      'Avbryter du halvvägs vissnar bara den senaste växten. Avsluta nästa pass så blommar den igen.';

  @override
  String get intro3Title => 'Plugga tillsammans';

  @override
  String get intro3Body =>
      'Fokusera med vänner vid samma cafébord eller på samma flyg, med en gemensam timer.';

  @override
  String get roomNameTitle => 'Namnge ditt rum';

  @override
  String get roomNameHint => 't.ex. Läsrum';

  @override
  String get roomPresetReading => 'Läsrum';

  @override
  String get roomPresetExam => 'Tentaplugg';

  @override
  String get roomPresetCode => 'Kodning';

  @override
  String get roomPresetLanguage => 'Språkstudier';

  @override
  String get roomPresetQuiet => 'Tyst plugg';

  @override
  String get roomCreate => 'Öppna rum';

  @override
  String get friendsTitle => 'Vänner';

  @override
  String get friendsEmpty => 'Inga vänner än. Lägg till någon med en vänkod.';

  @override
  String get addFriend => 'Lägg till vän';

  @override
  String get myFriendCode => 'Din vänkod';

  @override
  String get myFriendCodeBody =>
      'Skicka koden till en vän så kan hen lägga till dig.';

  @override
  String get friendCodeHint => 'Vänkod';

  @override
  String friendAdded(String name) {
    return '$name är nu din vän 🎉';
  }

  @override
  String get friendNotFound =>
      'Koden är ogiltig eller personen finns redan i listan.';

  @override
  String get friendOnline => 'Online';

  @override
  String get friendOffline => 'Offline';

  @override
  String friendInRoom(String room) {
    return 'Pluggar · $room';
  }

  @override
  String get removeFriend => 'Ta bort vän';

  @override
  String get poke => 'Peta';

  @override
  String get sendCoffee => 'Skicka kaffe';

  @override
  String pokeSent(String name) {
    return 'Du petade på $name 👉';
  }

  @override
  String pokeWait(String name) {
    return 'Vänta lite, du petade nyss på $name.';
  }

  @override
  String coffeeSent(String name) {
    return 'Kaffe skickat till $name ☕';
  }

  @override
  String eventPoke(String name) {
    return '$name petade på dig 👉';
  }

  @override
  String eventCoffee(String name) {
    return '$name skickade kaffe till dig ☕';
  }

  @override
  String eventJoinedRoom(String name, String room) {
    return '$name gick in i \"$room\"';
  }

  @override
  String eventFriendAdded(String name) {
    return 'Du och $name är nu vänner';
  }

  @override
  String eventMyPoke(String name) {
    return 'Du petade på $name';
  }

  @override
  String eventMyCoffee(String name) {
    return 'Du skickade kaffe till $name';
  }

  @override
  String get activityTitle => 'Aktivitet';

  @override
  String get activityEmpty => 'Inget än. Varför inte peta på en vän?';

  @override
  String get pokeBack => 'Peta tillbaka';

  @override
  String get justNow => 'nyss';

  @override
  String minutesAgo(int minutes) {
    return '$minutes min sedan';
  }

  @override
  String hoursAgo(int hours) {
    return '$hours tim sedan';
  }

  @override
  String get roomSoundOn => 'Slå på omgivningsljud';

  @override
  String get roomSoundOff => 'Stäng av omgivningsljud';

  @override
  String seatsSummary(int count) {
    return '$count pluggar';
  }

  @override
  String get colorTheme => 'Färgtema';

  @override
  String get paletteSage => 'Salvia';

  @override
  String get paletteLavender => 'Lavendel';

  @override
  String get paletteOcean => 'Hav';

  @override
  String get paletteRose => 'Ros';

  @override
  String get paletteAmber => 'Bärnsten';

  @override
  String get myCharacter => 'Min karaktär';

  @override
  String get editCharacter => 'Redigera karaktär';

  @override
  String get editCharacterBody =>
      'Välj frisyr, kläder och tillbehör; så ser du ut på caféet och i planet.';

  @override
  String get characterRandom => 'Överraska mig';

  @override
  String get tabSkin => 'Hud';

  @override
  String get tabHair => 'Hår';

  @override
  String get tabClothes => 'Kläder';

  @override
  String get tabAccessories => 'Tillbehör';

  @override
  String get skinTone => 'Hudton';

  @override
  String get hairStyle => 'Frisyr';

  @override
  String get hairColor => 'Hårfärg';

  @override
  String get topColor => 'Överdel';

  @override
  String get legsColor => 'Byxor';

  @override
  String get headItem => 'På huvudet';

  @override
  String get faceItem => 'I ansiktet';

  @override
  String get accessoryColor => 'Tillbehörsfärg';

  @override
  String get optionNone => 'Ingen';

  @override
  String get hairShort => 'Kort';

  @override
  String get hairLong => 'Långt';

  @override
  String get hairBun => 'Knut';

  @override
  String get hairCurly => 'Lockigt';

  @override
  String get hairBob => 'Page';

  @override
  String get hairPonytail => 'Hästsvans';

  @override
  String get hairNone => 'Skallig';

  @override
  String get itemCap => 'Keps';

  @override
  String get itemBeanie => 'Mössa';

  @override
  String get itemHeadphones => 'Hörlurar';

  @override
  String get itemBow => 'Rosett';

  @override
  String get itemGlasses => 'Glasögon';

  @override
  String get itemSunglasses => 'Solglasögon';

  @override
  String get itemBeard => 'Skägg';

  @override
  String get focusSoundTitle => 'Fokusljud';

  @override
  String get focusSoundWorld => 'Världens ljud';

  @override
  String get soundOff => 'Av';

  @override
  String get soundNature => 'Natur och brus';

  @override
  String get soundMusic => 'Musik';

  @override
  String get soundRain => 'Regn';

  @override
  String get soundForest => 'Skog';

  @override
  String get soundOcean => 'Havsvågor';

  @override
  String get soundFire => 'Brasa';

  @override
  String get soundSpace => 'Rymden';

  @override
  String get soundBrown => 'Brunt brus';

  @override
  String get soundCafe => 'Café';

  @override
  String get soundCabin => 'Flygplanskabin';

  @override
  String get soundPiano => 'Lugnt piano';

  @override
  String get soundPad => 'Ambient';

  @override
  String get showWorld => 'Visa min värld';

  @override
  String get backToFocus => 'Tillbaka till fokus';

  @override
  String get settingsFocusMode => 'Fokusläge';

  @override
  String get focusFullscreen => 'Fokus i helskärm';

  @override
  String get focusFullscreenBody =>
      'Pass öppnas i helskärm med timern och det du odlar';

  @override
  String get strictMode => 'Strikt läge';

  @override
  String get strictModeBody => 'Lämnar du appen under fokus avslutas passet';

  @override
  String get strictGrace => 'Tillåten tid utanför appen';

  @override
  String strictGraceValue(int seconds) {
    return '$seconds s';
  }

  @override
  String get strictFailedTitle => 'Passet avslutat';

  @override
  String get strictFailedBody =>
      'Du lämnade appen i strikt läge, så passet räknas inte. Ditt senaste föremål tog lite skada.';

  @override
  String get strictNotifTitle => 'Kom tillbaka till Focus: Study Mate!';

  @override
  String strictNotifBody(int seconds) {
    return 'Strikt läge är på: kom tillbaka inom $seconds sekunder, annars avslutas passet.';
  }

  @override
  String get strictLocked => 'Det går inte att lämna förrän passet är slut.';

  @override
  String get inviteFriend => 'Bjud in en vän';

  @override
  String inviteMessage(String code) {
    return 'Låt oss fokusera tillsammans i Focus: Study Mate! Lägg till mig med min vänkod: $code';
  }

  @override
  String get messageFriend => 'Meddelande';

  @override
  String get chatHint => 'Skriv ett meddelande…';

  @override
  String get chatSend => 'Skicka';

  @override
  String chatEmpty(String name) {
    return 'Säg hej till $name 👋';
  }

  @override
  String eventMessage(String name) {
    return '$name skickade ett meddelande 💬';
  }

  @override
  String get quick1 => 'Nu pluggar vi! 📚';

  @override
  String get quick2 => 'Vad jobbar du med?';

  @override
  String get quick3 => 'Dags för paus? ☕';

  @override
  String get quick4 => 'Du klarar det! 💪';

  @override
  String get reply1 => 'Absolut, jag är med! 📚';

  @override
  String get reply2 => 'Matte just nu, nästan klar.';

  @override
  String get reply3 => 'Tack, du med! 💪';

  @override
  String get reply4 => 'Kaffe efter det här passet? ☕';

  @override
  String get parachuteBye => 'Vi ses på marken! 🪂';

  @override
  String get parachuteCost =>
      'Fokus avbröts halvvägs: ditt senaste föremål tog lite skada 🥀';

  @override
  String get visitWorld => 'Besök deras värld';

  @override
  String get leaveHeart => 'Lämna ett hjärta';

  @override
  String get heartSent => 'Hjärta skickat! ❤️';

  @override
  String get leaderboard => 'Topplista';

  @override
  String get rankWeek => 'Denna vecka';

  @override
  String get rankMonth => 'Denna månad';

  @override
  String get rankAll => 'Totalt';

  @override
  String playerLevel(int level) {
    return 'Nivå $level';
  }

  @override
  String levelToNext(int minutes) {
    return '$minutes min till nästa nivå';
  }

  @override
  String get rankYou => 'Du';

  @override
  String rankPlace(int place) {
    return 'Du är #$place';
  }

  @override
  String rankBehind(int minutes, String name) {
    return '$minutes min för att gå om $name';
  }

  @override
  String get rankLeading => 'Du leder! Fortsätt så 🏆';

  @override
  String get weeklyChampion => 'Du var förra veckans mästare! 🏆';

  @override
  String weeklyPodium(int place) {
    return 'Du kom #$place förra veckan! 🎉';
  }

  @override
  String get weeklyRecap => 'En ny vecka har börjat';

  @override
  String weeklyMinutes(int minutes) {
    return 'Förra veckan fokuserade du $minutes min.';
  }

  @override
  String weeklyPrize(int coins) {
    return '+$coins 🪙 belöning';
  }

  @override
  String get weeklyGo => 'Visa dem igen den här veckan 💪';

  @override
  String get weeklyNice => 'Toppen!';

  @override
  String overtaken(String name) {
    return '$name gick precis om dig på topplistan! Starta fokus för att ta tillbaka platsen 🔥';
  }

  @override
  String heldNotices(int count) {
    return '$count aviseringar kom under fokus';
  }

  @override
  String get seeAll => 'Visa';

  @override
  String get greetingLondon => 'Hello';

  @override
  String get factLondon =>
      'Big Ben är egentligen namnet på den stora klockan i klocktornet.';

  @override
  String get greetingMoscow => 'Privet';

  @override
  String get factMoscow =>
      'Vasilijkatedralen har nio kapell, vart och ett med egen kupol.';

  @override
  String get greetingDubai => 'Marhaba';

  @override
  String get factDubai => 'Burj Khalifa är världens högsta byggnad, 828 meter.';

  @override
  String get greetingAgra => 'Namaste';

  @override
  String get factAgra =>
      'Taj Mahals vita marmor verkar byta färg från gryning till skymning.';

  @override
  String get greetingBeijing => 'Nǐ hǎo';

  @override
  String get factBeijing => 'Himmelens tempel byggdes utan en enda spik.';

  @override
  String get greetingCapeTown => 'Howzit';

  @override
  String get factCapeTown => 'Taffelberget är ett av jordens äldsta berg.';

  @override
  String get greetingAntarctica => 'Brrr!';

  @override
  String get factAntarctica =>
      'Antarktis rymmer omkring 70 % av jordens sötvatten.';

  @override
  String get greetingMachuPicchu => 'Hola';

  @override
  String get factMachuPicchu => 'Inkafolket byggde Machu Picchu utan murbruk.';

  @override
  String get greetingMexico => '¡Hola!';

  @override
  String get factMexico =>
      'Vid dagjämningen glider en ormskugga nerför trappan i Chichén Itzá.';

  @override
  String get greetingSanFrancisco => 'Hey there';

  @override
  String get factSanFrancisco =>
      'Golden Gate-bron är målad i en färg som heter International Orange.';

  @override
  String get stampAntarctica => 'Antarktis';

  @override
  String get stampAntarcticaHow => 'Plugga i Antarktis.';

  @override
  String friendFocusing(int minutes) {
    return 'Fokuserar · $minutes min idag';
  }

  @override
  String friendOnlineToday(int minutes) {
    return 'Online · $minutes min idag';
  }

  @override
  String get socialSignInTitle => 'Plugga med vänner';

  @override
  String get socialSignInBody =>
      'Logga in för att lägga till vänner och se vem som fokuserar.';

  @override
  String get signInWithApple => 'Logga in med Apple';

  @override
  String get signInFailed => 'Inloggningen misslyckades. Försök igen.';

  @override
  String get nicknameTitle => 'Vad ska dina vänner se?';

  @override
  String get nicknameHint => 'Smeknamn';

  @override
  String get nicknameSave => 'Spara';

  @override
  String get accountMenu => 'Konto';

  @override
  String get signOut => 'Logga ut';

  @override
  String get deleteAccount => 'Radera konto';

  @override
  String get deleteAccountBody =>
      'Ditt konto, din vänlista och allt du skickat raderas permanent. Din värld och statistik finns kvar på den här telefonen.';

  @override
  String get deleteAccountDone => 'Ditt konto har raderats.';

  @override
  String get actionFailed => 'Något gick fel. Försök igen.';

  @override
  String get blockFriend => 'Blockera';

  @override
  String get blockFriendBody =>
      'Personen tas bort och kan inte lägga till dig eller skicka något.';

  @override
  String get reportFriend => 'Anmäl';

  @override
  String get reportSent => 'Tack, vi tittar på det.';

  @override
  String get renovate => 'Inred';

  @override
  String get renovatePick => 'Tryck på något för att flytta det';

  @override
  String renovatePlace(String name) {
    return 'Tryck nu där $name ska stå';
  }

  @override
  String get renovateCantGo => 'Det kan inte stå där';

  @override
  String get renovateUnlockFirst => 'Lås upp det först';

  @override
  String get renovateDone => 'Klar';

  @override
  String get renovateReset => 'Återställ';

  @override
  String get deskLaptop => 'Laptop';

  @override
  String get deskNotebook => 'Anteckningsbok';

  @override
  String get deskTablet => 'Surfplatta';

  @override
  String get deskBook => 'Bok';

  @override
  String get pickSeat => 'Tryck på en ledig stol för att sätta dig';

  @override
  String get greetingMecca => 'As-salamu alaykum';

  @override
  String get factMecca =>
      'Varje år går miljontals pilgrimer runt Kaba i hjärtat av den Stora moskén.';

  @override
  String get charDone => 'Klar';

  @override
  String get charCancel => 'Avbryt';

  @override
  String get customColor => 'Valfri färg';

  @override
  String get outfitStyle => 'Klädsel';

  @override
  String get hairSpiky => 'Taggigt';

  @override
  String get hairBraids => 'Flätor';

  @override
  String get hairAfro => 'Afro';

  @override
  String get hairMohawk => 'Tuppkam';

  @override
  String get hairWavy => 'Vågigt';

  @override
  String get itemBeret => 'Basker';

  @override
  String get itemBandana => 'Bandana';

  @override
  String get itemFlower => 'Blomma';

  @override
  String get itemCrown => 'Krona';

  @override
  String get itemRoundGlasses => 'Runda glasögon';

  @override
  String get itemMustache => 'Mustasch';

  @override
  String get itemEarrings => 'Örhängen';

  @override
  String get itemFreckles => 'Fräknar';

  @override
  String get outfitHoodie => 'Huvtröja';

  @override
  String get outfitCollar => 'Skjorta';

  @override
  String get outfitJacket => 'Kavaj';

  @override
  String get outfitTie => 'Slips';

  @override
  String get outfitScarf => 'Halsduk';

  @override
  String get townBuild => 'Bygg';

  @override
  String get townHintPick => 'Välj något, tryck sedan på en ruta';

  @override
  String townHintPlace(Object name) {
    return 'Tryck där $name ska stå';
  }

  @override
  String get townHintPaint => 'Tryck på rutor för att måla, igen för att rensa';

  @override
  String get townHintSelected =>
      'Vrid, ta bort eller tryck på en ny ruta för att flytta';

  @override
  String get townTabBuildings => 'Byggnader';

  @override
  String get townTabDecor => 'Natur';

  @override
  String get townTabGround => 'Mark';

  @override
  String get townRoad => 'Väg';

  @override
  String get townWater => 'Damm';

  @override
  String get townErase => 'Sudda';

  @override
  String get townTurn => 'Vrid';

  @override
  String get townRemove => 'Ta bort';

  @override
  String get townOnMap => 'På kartan';

  @override
  String get townToPlace => 'Att placera';

  @override
  String openWithCoins(Object coins) {
    return 'Välj för att öppna: $coins mynt';
  }

  @override
  String get decorTree => 'Träd';

  @override
  String get decorPine => 'Tall';

  @override
  String get decorFlowers => 'Blommor';

  @override
  String get decorFence => 'Staket';

  @override
  String get decorRock => 'Sten';

  @override
  String get decorKennel => 'Hundkoja';

  @override
  String get decorDock => 'Brygga';

  @override
  String get editWorld => 'Redigera min värld';

  @override
  String get openRoom => 'Öppna rum';

  @override
  String get openRoomBody => 'Fokusera samtidigt som dina vänner';

  @override
  String get liveNow => 'Nu';

  @override
  String get openRooms => 'Öppna rum';

  @override
  String get noOpenRooms => 'Inga öppna rum just nu. Öppna det första bordet!';

  @override
  String get sitNext => 'Sätt dig bredvid';

  @override
  String roomPeople(Object count) {
    return '$count personer';
  }

  @override
  String get inviteEmptyTitle => 'Bättre tillsammans';

  @override
  String get inviteEmptyBody => 'Bjud in en vän och plugga vid samma bord.';

  @override
  String get weeklyGoalTitle => 'Gruppens veckomål';

  @override
  String weeklyGoalBody(Object done, Object goal) {
    return '$done / $goal h tillsammans';
  }

  @override
  String weeklyGoalDone(Object coins) {
    return 'Målet nått! +$coins 🪙';
  }

  @override
  String get shareRoom => 'Dela';

  @override
  String shareRoomMessage(Object code) {
    return 'Kom till mitt bord i Focus: Study Mate! Kod: $code';
  }

  @override
  String togetherBonus(Object coins) {
    return '+$coins 🪙 tillsammansbonus';
  }

  @override
  String get togetherBonusHint => 'Pass med en vän ger +25 % mynt';

  @override
  String jointStreak(Object count) {
    return '$count dagars svit tillsammans';
  }

  @override
  String get settingsAbout => 'Om';

  @override
  String get privacyPolicy => 'Integritetspolicy';

  @override
  String get adPrivacy => 'Integritetsval för annonser';

  @override
  String get supportPage => 'Support';

  @override
  String get roomSignInTitle => 'Logga in för att plugga tillsammans';

  @override
  String get roomSignInBody =>
      'Logga in för att plugga i samma rum som dina vänner. Eller gå med som gäst med bara ett namn, utan konto.';

  @override
  String get roomNeedsNickname =>
      'Välj först ditt smeknamn på fliken Tillsammans.';

  @override
  String get signInWithGoogle => 'Logga in med Google';

  @override
  String get orGuest => 'eller gå med utan konto';

  @override
  String get guestNameHint => 'Ditt namn i rummet';

  @override
  String get continueAsGuest => 'Fortsätt som gäst';

  @override
  String get faceMood => 'Ansiktsuttryck';

  @override
  String get moodSmile => 'Leende';

  @override
  String get moodGrin => 'Flin';

  @override
  String get moodWink => 'Blinkning';

  @override
  String get moodSurprised => 'Förvånad';

  @override
  String get moodSleepy => 'Sömnig';

  @override
  String get moodCalm => 'Lugn';

  @override
  String get widgetPaused => 'Pausad';

  @override
  String get widgetIdle => 'Redo att fokusera?';

  @override
  String widgetStreak(int n) {
    return '$n dagar i rad';
  }

  @override
  String get watchToUnlock => 'Titta på en video för att låsa upp';

  @override
  String get adNotReady => 'Videon är inte redo än. Försök igen om en stund.';

  @override
  String get coinAdTitle => 'Gratis mynt';

  @override
  String coinAdBody(int coins) {
    return 'Titta på en kort video och få $coins mynt. Det går en gång var tredje timme.';
  }

  @override
  String get coinAdWatch => 'Titta på video';

  @override
  String coinAdDone(int coins) {
    return '+$coins mynt!';
  }

  @override
  String get nameNotAllowed =>
      'Det här namnet är inte tillåtet. Välj ett annat.';

  @override
  String get termsOfUse => 'Användarvillkor';

  @override
  String get signInAgree =>
      'Genom att fortsätta godkänner du användarvillkoren och integritetspolicyn.';

  @override
  String get soundCredits => 'Ljudkällor';

  @override
  String get soundCreditsNote =>
      'Inspelningar i fokusljuden, klippta och loopade för appen. Tryck för att öppna källan.';
}
