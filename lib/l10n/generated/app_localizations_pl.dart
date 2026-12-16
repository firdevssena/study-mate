// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appTitle => 'Focus: Study Mate';

  @override
  String get tabFocus => 'Skupienie';

  @override
  String get tabWorld => 'Mój świat';

  @override
  String get tabStats => 'Statystyki';

  @override
  String get tabSettings => 'Ustawienia';

  @override
  String get phaseFocus => 'Skupienie';

  @override
  String get phaseShortBreak => 'Krótka przerwa';

  @override
  String get phaseLongBreak => 'Długa przerwa';

  @override
  String get start => 'Start';

  @override
  String get pause => 'Pauza';

  @override
  String get resume => 'Wznów';

  @override
  String get giveUp => 'Poddaj się';

  @override
  String get skipBreak => 'Pomiń przerwę';

  @override
  String pausesLeft(int count) {
    return 'Pozostałe pauzy: $count';
  }

  @override
  String get noPausesLeft => 'Brak pauz, dasz radę!';

  @override
  String pausedHint(int minutes) {
    return 'Wstrzymano. Wróć w ciągu $minutes min, inaczej najnowsza rzecz w twoim świecie zwiędnie.';
  }

  @override
  String growing(String name) {
    return 'Rośnie: $name';
  }

  @override
  String get giveUpTitle => 'Przerwać tę sesję?';

  @override
  String get giveUpBody =>
      'Najnowsza rzecz w twoim świecie trochę zwiędnie. Jedna ukończona sesja ją przywróci.';

  @override
  String get giveUpGraceBody => 'Dopiero zacząłeś, nic nie zwiędnie.';

  @override
  String get keepGoing => 'Działam dalej';

  @override
  String get giveUpConfirm => 'Przerwij';

  @override
  String get sessionDoneTitle => 'Sesja ukończona!';

  @override
  String rewardMinutes(int minutes) {
    return '+$minutes min nauki';
  }

  @override
  String rewardCoins(int coins) {
    return '+$coins monet';
  }

  @override
  String newLevelUnlocked(String name) {
    return 'Odblokowano: $name';
  }

  @override
  String get revived => 'Wszystko, co zwiędło, znów jest świeże ✨';

  @override
  String get wiltedTitle => 'Twój najnowszy element trochę się zniszczył';

  @override
  String get notWiltedTitle => 'Sesja zakończona';

  @override
  String get pauseTooLongTitle => 'Pauza była za długa';

  @override
  String get breakDoneTitle => 'Koniec przerwy';

  @override
  String get breakDoneBody => 'Gotowy na kolejną sesję skupienia?';

  @override
  String get startBreak => 'Zacznij przerwę';

  @override
  String get startFocus => 'Zacznij skupienie';

  @override
  String get ok => 'OK';

  @override
  String get notifFocusTitle => 'Sesja skupienia ukończona 🎉';

  @override
  String get notifFocusBody =>
      'Sesja ukończona, twój świat urósł. Czas na przerwę!';

  @override
  String get notifBreakTitle => 'Koniec przerwy';

  @override
  String get notifBreakBody => 'Wyhodujmy coś nowego.';

  @override
  String get motivationDone0 => 'Świetnie, o krok bliżej! 🌟';

  @override
  String get motivationDone1 => 'Twój świat ci dziękuje 🌍';

  @override
  String get motivationDone2 => 'Skupienie ci służy ✨';

  @override
  String get motivationDone3 => 'Małe sesje, wielkie marzenia 💪';

  @override
  String get motivationDone4 => 'Pojawiłeś się, to się liczy 💛';

  @override
  String get motivationWilt0 => 'Byłeś w połowie drogi 💫 Jeszcze jedna sesja?';

  @override
  String get motivationWilt1 =>
      'Każdy potrzebuje odpoczynku. Wróć, gdy będziesz gotowy 💛';

  @override
  String get motivationWilt2 =>
      'Spokojnie, przy następnej sesji znów zabłyśnie 🌸';

  @override
  String get motivationWilt3 =>
      'Jutrzejszy ty podziękuje dzisiejszemu za kolejną próbę ✨';

  @override
  String get motivationWilt4 =>
      'Małe kroki też się liczą. Spróbujemy krótszej? 🐢';

  @override
  String get chooseThemeTitle => 'Wybierz swój świat';

  @override
  String get chooseThemeBody =>
      'Co chcesz hodować podczas nauki? Możesz zmienić w każdej chwili.';

  @override
  String get continueBtn => 'Dalej';

  @override
  String coins(int coins) {
    return '$coins monet';
  }

  @override
  String themeMinutes(int minutes) {
    return '$minutes min w tym świecie';
  }

  @override
  String get changeTheme => 'Zmień świat';

  @override
  String get levels => 'Poziomy';

  @override
  String get myCollection => 'Moja kolekcja';

  @override
  String get emptyCollection =>
      'Ukończ sesję skupienia, aby wyhodować pierwszą rzecz!';

  @override
  String unlockWithTime(int minutes) {
    return 'Otwiera się przy $minutes min';
  }

  @override
  String buyFor(int price) {
    return '$price 🪙';
  }

  @override
  String get selected => 'Wybrano';

  @override
  String get select => 'Wybierz';

  @override
  String get notEnoughCoins => 'Za mało monet, ucz się dalej!';

  @override
  String unlocked(String name) {
    return 'Odblokowano: $name';
  }

  @override
  String get statsToday => 'Dziś';

  @override
  String get statsWeek => 'Ten tydzień';

  @override
  String get statsTotal => 'Razem';

  @override
  String get statsStreak => 'Seria';

  @override
  String get statsLongest => 'Najlepsza seria';

  @override
  String get statsSessions => 'Sesje';

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dni',
      one: '1 dzień',
    );
    return '$_temp0';
  }

  @override
  String get last7Days => 'Ostatnie 7 dni';

  @override
  String get settingsTimer => 'Minutnik';

  @override
  String get focusMinutes => 'Długość skupienia';

  @override
  String get shortBreakMinutes => 'Krótka przerwa';

  @override
  String get longBreakMinutes => 'Długa przerwa';

  @override
  String get longBreakEvery => 'Długa przerwa po';

  @override
  String sessionsCount(int count) {
    return '$count sesjach';
  }

  @override
  String get settingsAppearance => 'Wygląd';

  @override
  String get themeSystem => 'Systemowy';

  @override
  String get themeLight => 'Jasny';

  @override
  String get themeDark => 'Ciemny';

  @override
  String get settingsLanguage => 'Język';

  @override
  String get languageSystem => 'Język urządzenia';

  @override
  String get settingsAppliesNext =>
      'Zmiany minutnika obowiązują od następnej sesji.';

  @override
  String get loading => 'Ładowanie…';

  @override
  String get errorGeneric => 'Coś poszło nie tak. Spróbuj ponownie.';

  @override
  String semanticTimer(int minutes, int seconds) {
    return 'Pozostało $minutes minut $seconds sekund';
  }

  @override
  String get studyInThisWorld => 'Ucz się w tym świecie';

  @override
  String get currentWorld => 'Jesteś tutaj';

  @override
  String get lockedDuringSession => 'Nie można tego zmienić podczas sesji.';

  @override
  String get buildThis => 'Zbuduj to';

  @override
  String get buildingNext => 'Następna budowa';

  @override
  String get underConstruction => 'W budowie';

  @override
  String builtTimes(int count) {
    return 'Zbudowano $count razy';
  }

  @override
  String get notBuiltYet => 'Jeszcze nie zbudowano. Zbuduj to sesją skupienia!';

  @override
  String openedOn(String date) {
    return 'Otwarto: $date';
  }

  @override
  String minutesOnBuilding(int minutes) {
    return 'Uczyłeś się na to $minutes min';
  }

  @override
  String get wiltedBuilding => 'Trochę zaniedbane. Następna sesja to naprawi.';

  @override
  String lockedNeeds(int minutes, int price) {
    return 'Otwiera się po $minutes min lub za $price monet';
  }

  @override
  String get reduceMotion => 'Ogranicz ruch';

  @override
  String get reduceMotionBody => 'Wyłącza animacje świata';

  @override
  String worldSceneLabel(String name, int built, int total) {
    return '$name: zdobyto $built z $total';
  }

  @override
  String get tapThemeToChange => 'Dotknij, aby zmienić świat';

  @override
  String get ambientSound => 'Dźwięk otoczenia';

  @override
  String get ambientSoundBody =>
      'Cichy szum w kosmosie, bąbelki i woda pod morzem';

  @override
  String themeRetired(String name, String next) {
    return 'Świat „$name” został wycofany. Przenieśliśmy cię do $next; twoje monety i minuty są bezpieczne.';
  }

  @override
  String get panelExpand => 'Rozwiń panel';

  @override
  String get panelCollapse => 'Zwiń panel';

  @override
  String get realSeasons => 'Prawdziwe pory roku';

  @override
  String get realSeasonsBody => 'Sad podąża za porą roku z kalendarza';

  @override
  String plantedOn(String date) {
    return 'Posadzono: $date';
  }

  @override
  String treesOf(int count) {
    return '$count drzew tego owocu';
  }

  @override
  String get zoneOpened => 'Otwarto nowy obszar!';

  @override
  String get greetingIstanbul => 'Merhaba';

  @override
  String get factIstanbul =>
      'Stambuł to jedyne wielkie miasto położone na dwóch kontynentach.';

  @override
  String get greetingParis => 'Bonjour';

  @override
  String get factParis => 'Wieża Eiffla w letnim upale rośnie o około 15 cm.';

  @override
  String get greetingRome => 'Ciao';

  @override
  String get factRome =>
      'Codziennie do Fontanny di Trevi wrzuca się monety warte tysiące euro.';

  @override
  String get greetingTokyo => 'Konnichiwa';

  @override
  String get factTokyo =>
      'Tokio to najludniejszy obszar metropolitalny na świecie.';

  @override
  String get greetingCairo => 'Marhaba';

  @override
  String get factCairo =>
      'Piramidy w Gizie to jedyny wciąż stojący cud świata starożytnego.';

  @override
  String get greetingNewYork => 'Hello';

  @override
  String get factNewYork => 'W Nowym Jorku mówi się w ponad 800 językach.';

  @override
  String get greetingRio => 'Olá';

  @override
  String get factRio => 'Pomnik Chrystusa Odkupiciela ukończono w 1931 roku.';

  @override
  String get greetingSydney => 'G\'day';

  @override
  String get factSydney => 'Dach Opery w Sydney pokrywa ponad milion płytek.';

  @override
  String get passport => 'Paszport';

  @override
  String get passportHint => 'Każda sesja leci do miasta i dodaje pieczątkę.';

  @override
  String localTime(String time) {
    return 'Czas lokalny $time';
  }

  @override
  String visitedOn(String date) {
    return 'Odwiedzono: $date';
  }

  @override
  String minutesInCity(int minutes) {
    return 'Uczyłeś się tu $minutes min';
  }

  @override
  String get notVisitedYet => 'Jeszcze nie odwiedzono';

  @override
  String get backToMap => 'Wróć do mapy';

  @override
  String flyingTo(String name) {
    return 'Lot do: $name';
  }

  @override
  String get mapPacific => 'Ocean Spokojny';

  @override
  String get mapAtlantic => 'Ocean Atlantycki';

  @override
  String get mapIndian => 'Ocean Indyjski';

  @override
  String get mapArctic => 'Ocean Arktyczny';

  @override
  String get mapSouthern => 'Ocean Południowy';

  @override
  String get mapNorthAmerica => 'Ameryka Północna';

  @override
  String get mapSouthAmerica => 'Ameryka Południowa';

  @override
  String get mapEurope => 'Europa';

  @override
  String get mapAfrica => 'Afryka';

  @override
  String get mapAsia => 'Azja';

  @override
  String get mapOceania => 'Oceania';

  @override
  String get mapAntarctica => 'Antarktyda';

  @override
  String get passportCityStamps => 'Pieczątki miast';

  @override
  String get passportSpecialStamps => 'Pieczątki specjalne';

  @override
  String get passportSpecialHint =>
      'Zdobywasz je sposobem podróżowania. Dotknij, by zobaczyć jak.';

  @override
  String get stampLocked => 'Jeszcze nie zdobyto';

  @override
  String stampEarnedOn(String date) {
    return 'Zdobyto $date';
  }

  @override
  String newSpecialStamp(String name) {
    return 'Nowa pieczątka specjalna: $name';
  }

  @override
  String get statFlights => 'Loty';

  @override
  String get statDistance => 'Dystans';

  @override
  String get statCities => 'Miasta';

  @override
  String get statContinents => 'Kontynenty';

  @override
  String kmShort(String km) {
    return '$km km';
  }

  @override
  String get stampFirstFlight => 'Pierwszy lot';

  @override
  String get stampFirstFlightHow => 'Poleć po raz pierwszy do nowego miasta.';

  @override
  String get stampEurope => 'Europa';

  @override
  String get stampEuropeHow => 'Ucz się w europejskim mieście.';

  @override
  String get stampAsia => 'Azja';

  @override
  String get stampAsiaHow => 'Ucz się w azjatyckim mieście.';

  @override
  String get stampAfrica => 'Afryka';

  @override
  String get stampAfricaHow => 'Ucz się w afrykańskim mieście.';

  @override
  String get stampNorthAmerica => 'Ameryka Północna';

  @override
  String get stampNorthAmericaHow => 'Ucz się w mieście Ameryki Północnej.';

  @override
  String get stampSouthAmerica => 'Ameryka Południowa';

  @override
  String get stampSouthAmericaHow => 'Ucz się w mieście Ameryki Południowej.';

  @override
  String get stampOceania => 'Oceania';

  @override
  String get stampOceaniaHow => 'Ucz się w mieście w Oceanii.';

  @override
  String get stampEquator => 'Przekroczenie równika';

  @override
  String get stampEquatorHow => 'Przeleć z jednej półkuli na drugą.';

  @override
  String get stampLongHaul => 'Długi dystans';

  @override
  String get stampLongHaulHow => 'Odbądź jeden lot na 8000 km lub więcej.';

  @override
  String get stampNightLanding => 'Nocne lądowanie';

  @override
  String get stampNightLandingHow => 'Wyląduj w mieście, gdy jest tam noc.';

  @override
  String get stampHomecoming => 'Powrót do domu';

  @override
  String get stampHomecomingHow => 'Wróć do Stambułu po podróży.';

  @override
  String get stampExplorer => 'Odkrywca';

  @override
  String get stampExplorerHow => 'Przeleć łącznie 10 000 km.';

  @override
  String get stampAroundTheWorld => 'Dookoła świata';

  @override
  String get stampAroundTheWorldHow =>
      'Przeleć łącznie 40 075 km, raz wokół równika.';

  @override
  String get stampFrequentFlyer => 'Stały pasażer';

  @override
  String get stampFrequentFlyerHow => 'Odbądź 10 lotów.';

  @override
  String get stampGoldFlyer => 'Złoty pasażer';

  @override
  String get stampGoldFlyerHow => 'Odbądź 25 lotów.';

  @override
  String get stampWorldTour => 'Podróż dookoła świata ukończona';

  @override
  String get stampWorldTourHow => 'Odwiedź każde miasto na trasie.';

  @override
  String get tabTogether => 'Razem';

  @override
  String get togetherTitle => 'Nauka razem';

  @override
  String get togetherSubtitle =>
      'Skupiaj się w tym samym czasie co znajomi. Pokoje otwierają się tylko z kodem zaproszenia.';

  @override
  String get cafeCardTitle => 'Nauka w kawiarni';

  @override
  String get cafeCardBody =>
      'Ty ustalasz czas skupienia, przerwy i liczbę rund';

  @override
  String get roomRounds => 'Rundy';

  @override
  String get flightCardTitle => 'Lećmy razem';

  @override
  String get flightCardBody => 'Wybierz trasę i leć razem';

  @override
  String get joinWithCode => 'Dołącz z kodem zaproszenia';

  @override
  String get codeHint => 'np. K7P2QM';

  @override
  String get join => 'Dołącz';

  @override
  String get codeNotFound =>
      'Brak otwartego pokoju z tym kodem lub jest pełny.';

  @override
  String get demoNote => 'Podgląd: pozostali to na razie przykładowi znajomi.';

  @override
  String get myTable => 'Mój stolik';

  @override
  String get inviteCode => 'Kod zaproszenia';

  @override
  String get codeCopied => 'Skopiowano kod';

  @override
  String get startTogether => 'Wszyscy gotowi, start';

  @override
  String get waitingHost => 'Czekamy, aż gospodarz zacznie…';

  @override
  String get roomFocus => 'Skupienie';

  @override
  String get roomBreak => 'Przerwa';

  @override
  String get roomLayover => 'Przesiadka';

  @override
  String get roomLeave => 'Wyjdź';

  @override
  String get roomLeaveTitle => 'Opuścić pokój?';

  @override
  String get roomLeaveBody =>
      'Inni działają dalej; zwiędnie tylko twoja najnowsza roślina.';

  @override
  String get flightLeaveTitle => 'Skok ze spadochronem?';

  @override
  String get flightLeaveBody =>
      'Samolot leci dalej; zwiędnie tylko twoja najnowsza roślina.';

  @override
  String get stay => 'Zostań';

  @override
  String get roomDoneTitle => 'Zrobiliście to razem!';

  @override
  String roomDoneBody(Object minutes, Object coins) {
    return '$minutes min skupienia, zdobyto $coins monet.';
  }

  @override
  String landedIn(Object city) {
    return 'Wylądowano w $city! 🛬';
  }

  @override
  String seatsLeft(Object count) {
    return 'Wolne miejsca: $count';
  }

  @override
  String get planFrom => 'Skąd';

  @override
  String get planTo => 'Dokąd';

  @override
  String planSummary(Object km, Object minutes) {
    return '$km km · $minutes min skupienia';
  }

  @override
  String planLegs(Object count) {
    return '$count odcinki, 10 min przesiadki pomiędzy';
  }

  @override
  String get createFlight => 'Utwórz lot';

  @override
  String get openTable => 'Otwórz stolik';

  @override
  String get memberLeft => 'wyszedł';

  @override
  String get you => 'Ty';

  @override
  String get passportGroupStamps => 'Pieczątki lotów grupowych';

  @override
  String get passportGroupHint =>
      'Każde miasto, w którym lądujesz ze znajomymi, trafia do paszportu.';

  @override
  String newCityStamp(Object city) {
    return '$city ma pieczątkę w twoim paszporcie!';
  }

  @override
  String get statsCalendar => 'Ostatnie 12 tygodni';

  @override
  String get statsHours => 'O jakiej porze dnia?';

  @override
  String get statsBestDay => 'Najlepszy dzień';

  @override
  String get statsAverage => 'Średnia dzienna';

  @override
  String get statsLess => 'Mniej';

  @override
  String get statsMore => 'Więcej';

  @override
  String get statsEmptyTitle => 'Brak statystyk';

  @override
  String get statsEmptyBody =>
      'Ukończ pierwszą sesję skupienia, a tu pojawią się seria, wykresy i kalendarz.';

  @override
  String statsStreakHint(int count) {
    return 'Najdłuższa seria: $count dni';
  }

  @override
  String get statsKeepGoing => 'Jedna sesja dziś utrzyma twoją serię!';

  @override
  String get statsStreakToday => 'Uczyłeś się dziś, seria trwa';

  @override
  String statsDayValue(String day, int minutes) {
    return '$day: $minutes min';
  }

  @override
  String statsHourValue(int hour, int minutes) {
    return '$hour:00 · $minutes min';
  }

  @override
  String get introSkip => 'Pomiń';

  @override
  String get introNext => 'Dalej';

  @override
  String get introStart => 'Zaczynajmy';

  @override
  String get intro1Title => 'Skup się, a twój świat urośnie';

  @override
  String get intro1Body =>
      'Każda sesja skupienia dodaje coś do twojego świata: drzewo, zwierzę, budynek, miasto.';

  @override
  String get intro2Title => 'Delikatna zachęta';

  @override
  String get intro2Body =>
      'Jeśli przerwiesz w połowie, zwiędnie tylko najnowsza roślina. Ukończ następną sesję, a odżyje.';

  @override
  String get intro3Title => 'Nauka razem';

  @override
  String get intro3Body =>
      'Skupiaj się ze znajomymi przy jednym stoliku w kawiarni lub w jednym locie, na wspólnym minutniku.';

  @override
  String get roomNameTitle => 'Nazwij swój pokój';

  @override
  String get roomNameHint => 'np. Czytelnia';

  @override
  String get roomPresetReading => 'Czytelnia';

  @override
  String get roomPresetExam => 'Przygotowanie do egzaminu';

  @override
  String get roomPresetCode => 'Programowanie';

  @override
  String get roomPresetLanguage => 'Nauka języka';

  @override
  String get roomPresetQuiet => 'Cicha nauka';

  @override
  String get roomCreate => 'Otwórz pokój';

  @override
  String get friendsTitle => 'Znajomi';

  @override
  String get friendsEmpty =>
      'Brak znajomych. Dodaj kogoś za pomocą kodu znajomego.';

  @override
  String get addFriend => 'Dodaj znajomego';

  @override
  String get myFriendCode => 'Twój kod znajomego';

  @override
  String get myFriendCodeBody =>
      'Wyślij ten kod znajomemu, aby mógł cię dodać.';

  @override
  String get friendCodeHint => 'Kod znajomego';

  @override
  String friendAdded(String name) {
    return '$name jest teraz twoim znajomym 🎉';
  }

  @override
  String get friendNotFound =>
      'Ten kod jest nieprawidłowy lub ta osoba jest już na liście.';

  @override
  String get friendOnline => 'Online';

  @override
  String get friendOffline => 'Offline';

  @override
  String friendInRoom(String room) {
    return 'Uczy się · $room';
  }

  @override
  String get removeFriend => 'Usuń znajomego';

  @override
  String get poke => 'Zaczep';

  @override
  String get sendCoffee => 'Wyślij kawę';

  @override
  String pokeSent(String name) {
    return 'Zaczepiłeś $name 👉';
  }

  @override
  String pokeWait(String name) {
    return 'Chwileczkę, właśnie zaczepiłeś $name.';
  }

  @override
  String coffeeSent(String name) {
    return 'Wysłano kawę do $name ☕';
  }

  @override
  String eventPoke(String name) {
    return '$name cię zaczepił 👉';
  }

  @override
  String eventCoffee(String name) {
    return '$name wysłał ci kawę ☕';
  }

  @override
  String eventJoinedRoom(String name, String room) {
    return '$name wszedł do „$room”';
  }

  @override
  String eventFriendAdded(String name) {
    return 'Ty i $name jesteście teraz znajomymi';
  }

  @override
  String eventMyPoke(String name) {
    return 'Zaczepiłeś $name';
  }

  @override
  String eventMyCoffee(String name) {
    return 'Wysłałeś kawę do $name';
  }

  @override
  String get activityTitle => 'Aktywność';

  @override
  String get activityEmpty => 'Na razie nic. Może zaczepisz znajomego?';

  @override
  String get pokeBack => 'Odpowiedz zaczepką';

  @override
  String get justNow => 'przed chwilą';

  @override
  String minutesAgo(int minutes) {
    return '$minutes min temu';
  }

  @override
  String hoursAgo(int hours) {
    return '$hours godz. temu';
  }

  @override
  String get roomSoundOn => 'Włącz dźwięk otoczenia';

  @override
  String get roomSoundOff => 'Wyłącz dźwięk otoczenia';

  @override
  String seatsSummary(int count) {
    return '$count się uczy';
  }

  @override
  String get colorTheme => 'Motyw kolorów';

  @override
  String get paletteSage => 'Szałwia';

  @override
  String get paletteLavender => 'Lawenda';

  @override
  String get paletteOcean => 'Ocean';

  @override
  String get paletteRose => 'Róża';

  @override
  String get paletteAmber => 'Bursztyn';

  @override
  String get myCharacter => 'Moja postać';

  @override
  String get editCharacter => 'Edytuj postać';

  @override
  String get editCharacterBody =>
      'Wybierz fryzurę, ubrania i dodatki; tak wyglądasz w kawiarni i w samolocie.';

  @override
  String get characterRandom => 'Zaskocz mnie';

  @override
  String get tabSkin => 'Skóra';

  @override
  String get tabHair => 'Włosy';

  @override
  String get tabClothes => 'Ubrania';

  @override
  String get tabAccessories => 'Dodatki';

  @override
  String get skinTone => 'Odcień skóry';

  @override
  String get hairStyle => 'Fryzura';

  @override
  String get hairColor => 'Kolor włosów';

  @override
  String get topColor => 'Góra';

  @override
  String get legsColor => 'Spodnie';

  @override
  String get headItem => 'Na głowie';

  @override
  String get faceItem => 'Na twarzy';

  @override
  String get accessoryColor => 'Kolor dodatku';

  @override
  String get optionNone => 'Brak';

  @override
  String get hairShort => 'Krótkie';

  @override
  String get hairLong => 'Długie';

  @override
  String get hairBun => 'Kok';

  @override
  String get hairCurly => 'Kręcone';

  @override
  String get hairBob => 'Bob';

  @override
  String get hairPonytail => 'Kucyk';

  @override
  String get hairNone => 'Łysy';

  @override
  String get itemCap => 'Czapka z daszkiem';

  @override
  String get itemBeanie => 'Czapka';

  @override
  String get itemHeadphones => 'Słuchawki';

  @override
  String get itemBow => 'Kokarda';

  @override
  String get itemGlasses => 'Okulary';

  @override
  String get itemSunglasses => 'Okulary przeciwsłoneczne';

  @override
  String get itemBeard => 'Broda';

  @override
  String get focusSoundTitle => 'Dźwięk skupienia';

  @override
  String get focusSoundWorld => 'Dźwięk świata';

  @override
  String get soundOff => 'Wyłączony';

  @override
  String get soundNature => 'Natura i szum';

  @override
  String get soundMusic => 'Muzyka';

  @override
  String get soundRain => 'Deszcz';

  @override
  String get soundForest => 'Las';

  @override
  String get soundOcean => 'Fale oceanu';

  @override
  String get soundFire => 'Kominek';

  @override
  String get soundSpace => 'Kosmos';

  @override
  String get soundBrown => 'Brązowy szum';

  @override
  String get soundCafe => 'Kawiarnia';

  @override
  String get soundCabin => 'Kabina samolotu';

  @override
  String get soundPiano => 'Spokojne pianino';

  @override
  String get soundPad => 'Ambient';

  @override
  String get showWorld => 'Pokaż mój świat';

  @override
  String get backToFocus => 'Wróć do skupienia';

  @override
  String get settingsFocusMode => 'Tryb skupienia';

  @override
  String get focusFullscreen => 'Skupienie na pełnym ekranie';

  @override
  String get focusFullscreenBody =>
      'Sesje otwierają się na pełnym ekranie z minutnikiem i tym, co hodujesz';

  @override
  String get strictMode => 'Tryb ścisły';

  @override
  String get strictModeBody =>
      'Wyjście z aplikacji podczas skupienia kończy sesję';

  @override
  String get strictGrace => 'Dozwolony czas poza aplikacją';

  @override
  String strictGraceValue(int seconds) {
    return '$seconds s';
  }

  @override
  String get strictFailedTitle => 'Sesja zakończona';

  @override
  String get strictFailedBody =>
      'Opuściłeś aplikację w trybie ścisłym, więc sesja się nie liczy. Twój najnowszy element trochę się zniszczył.';

  @override
  String get strictNotifTitle => 'Wróć do Focus: Study Mate!';

  @override
  String strictNotifBody(int seconds) {
    return 'Tryb ścisły jest włączony: wróć w ciągu $seconds sekund, inaczej sesja się zakończy.';
  }

  @override
  String get strictLocked =>
      'Wychodzenie z aplikacji jest wyłączone do końca sesji.';

  @override
  String get inviteFriend => 'Zaproś znajomego';

  @override
  String inviteMessage(String code) {
    return 'Skupmy się razem w Focus: Study Mate! Dodaj mnie moim kodem znajomego: $code';
  }

  @override
  String get messageFriend => 'Wiadomość';

  @override
  String get chatHint => 'Napisz wiadomość…';

  @override
  String get chatSend => 'Wyślij';

  @override
  String chatEmpty(String name) {
    return 'Przywitaj się z $name 👋';
  }

  @override
  String eventMessage(String name) {
    return '$name wysłał ci wiadomość 💬';
  }

  @override
  String get quick1 => 'Uczmy się! 📚';

  @override
  String get quick2 => 'Nad czym pracujesz?';

  @override
  String get quick3 => 'Czas na przerwę? ☕';

  @override
  String get quick4 => 'Dasz radę! 💪';

  @override
  String get reply1 => 'Jasne, wchodzę! 📚';

  @override
  String get reply2 => 'Teraz matematyka, prawie koniec.';

  @override
  String get reply3 => 'Dzięki, ty też! 💪';

  @override
  String get reply4 => 'Po tej sesji kawa? ☕';

  @override
  String get parachuteBye => 'Do zobaczenia na ziemi! 🪂';

  @override
  String get parachuteCost =>
      'Skupienie przerwane w połowie: twój najnowszy element trochę się zniszczył 🥀';

  @override
  String get visitWorld => 'Odwiedź ich świat';

  @override
  String get leaveHeart => 'Zostaw serduszko';

  @override
  String get heartSent => 'Wysłano serduszko! ❤️';

  @override
  String get leaderboard => 'Ranking';

  @override
  String get rankWeek => 'Ten tydzień';

  @override
  String get rankMonth => 'Ten miesiąc';

  @override
  String get rankAll => 'Cały czas';

  @override
  String playerLevel(int level) {
    return 'Poziom $level';
  }

  @override
  String levelToNext(int minutes) {
    return '$minutes min do następnego poziomu';
  }

  @override
  String get rankYou => 'Ty';

  @override
  String rankPlace(int place) {
    return 'Jesteś #$place';
  }

  @override
  String rankBehind(int minutes, String name) {
    return '$minutes min, by wyprzedzić $name';
  }

  @override
  String get rankLeading => 'Prowadzisz! Tak trzymaj 🏆';

  @override
  String get weeklyChampion => 'Byłeś mistrzem zeszłego tygodnia! 🏆';

  @override
  String weeklyPodium(int place) {
    return 'W zeszłym tygodniu zająłeś #$place! 🎉';
  }

  @override
  String get weeklyRecap => 'Zaczął się nowy tydzień';

  @override
  String weeklyMinutes(int minutes) {
    return 'W zeszłym tygodniu skupiałeś się $minutes min.';
  }

  @override
  String weeklyPrize(int coins) {
    return '+$coins 🪙 nagrody';
  }

  @override
  String get weeklyGo => 'Pokaż im znowu w tym tygodniu 💪';

  @override
  String get weeklyNice => 'Super!';

  @override
  String overtaken(String name) {
    return '$name właśnie wyprzedził cię w rankingu! Zacznij skupienie, by odzyskać miejsce 🔥';
  }

  @override
  String heldNotices(int count) {
    return '$count powiadomień przyszło podczas skupienia';
  }

  @override
  String get seeAll => 'Zobacz';

  @override
  String get greetingLondon => 'Hello';

  @override
  String get factLondon =>
      'Big Ben to tak naprawdę nazwa wielkiego dzwonu w wieży zegarowej.';

  @override
  String get greetingMoscow => 'Privet';

  @override
  String get factMoscow =>
      'Sobór Wasyla Błogosławionego ma dziewięć kaplic, każdą z własną kopułą.';

  @override
  String get greetingDubai => 'Marhaba';

  @override
  String get factDubai =>
      'Burj Khalifa to najwyższy budynek świata, ma 828 metrów.';

  @override
  String get greetingAgra => 'Namaste';

  @override
  String get factAgra =>
      'Biały marmur Tadż Mahal zdaje się zmieniać kolor od świtu do zmierzchu.';

  @override
  String get greetingBeijing => 'Nǐ hǎo';

  @override
  String get factBeijing =>
      'Świątynię Nieba zbudowano bez ani jednego gwoździa.';

  @override
  String get greetingCapeTown => 'Howzit';

  @override
  String get factCapeTown =>
      'Góra Stołowa to jedna z najstarszych gór na Ziemi.';

  @override
  String get greetingAntarctica => 'Brrr!';

  @override
  String get factAntarctica =>
      'Antarktyda skrywa około 70% całej słodkiej wody na Ziemi.';

  @override
  String get greetingMachuPicchu => 'Hola';

  @override
  String get factMachuPicchu =>
      'Inkowie zbudowali Machu Picchu bez użycia zaprawy.';

  @override
  String get greetingMexico => '¡Hola!';

  @override
  String get factMexico =>
      'W czasie równonocy cień węża zsuwa się po schodach Chichén Itzá.';

  @override
  String get greetingSanFrancisco => 'Hey there';

  @override
  String get factSanFrancisco =>
      'Most Golden Gate pomalowano kolorem zwanym International Orange.';

  @override
  String get stampAntarctica => 'Antarktyda';

  @override
  String get stampAntarcticaHow => 'Ucz się na Antarktydzie.';

  @override
  String friendFocusing(int minutes) {
    return 'Skupia się · $minutes min dziś';
  }

  @override
  String friendOnlineToday(int minutes) {
    return 'Online · $minutes min dziś';
  }

  @override
  String get socialSignInTitle => 'Ucz się ze znajomymi';

  @override
  String get socialSignInBody =>
      'Zaloguj się, aby dodawać znajomych i widzieć, kto się skupia.';

  @override
  String get signInWithApple => 'Zaloguj się przez Apple';

  @override
  String get signInFailed => 'Nie udało się zalogować. Spróbuj ponownie.';

  @override
  String get nicknameTitle => 'Jak mają cię widzieć znajomi?';

  @override
  String get nicknameHint => 'Pseudonim';

  @override
  String get nicknameSave => 'Zapisz';

  @override
  String get accountMenu => 'Konto';

  @override
  String get signOut => 'Wyloguj się';

  @override
  String get deleteAccount => 'Usuń konto';

  @override
  String get deleteAccountBody =>
      'Twoje konto, lista znajomych i wszystko, co wysłałeś, zostaną trwale usunięte. Twój świat i statystyki zostaną na tym telefonie.';

  @override
  String get deleteAccountDone => 'Twoje konto zostało usunięte.';

  @override
  String get actionFailed => 'Coś poszło nie tak. Spróbuj ponownie.';

  @override
  String get blockFriend => 'Zablokuj';

  @override
  String get blockFriendBody =>
      'Ta osoba zostanie usunięta i nie będzie mogła cię dodać ani nic wysłać.';

  @override
  String get reportFriend => 'Zgłoś';

  @override
  String get reportSent => 'Dziękujemy, przyjrzymy się temu.';

  @override
  String get renovate => 'Urządź';

  @override
  String get renovatePick => 'Dotknij czegoś, aby to przesunąć';

  @override
  String renovatePlace(String name) {
    return 'Teraz dotknij, gdzie ma stać $name';
  }

  @override
  String get renovateCantGo => 'To nie może tam stać';

  @override
  String get renovateUnlockFirst => 'Najpierw to odblokuj';

  @override
  String get renovateDone => 'Gotowe';

  @override
  String get renovateReset => 'Przywróć';

  @override
  String get deskLaptop => 'Laptop';

  @override
  String get deskNotebook => 'Zeszyt';

  @override
  String get deskTablet => 'Tablet';

  @override
  String get deskBook => 'Książka';

  @override
  String get pickSeat => 'Dotknij wolnego krzesła, aby usiąść';

  @override
  String get greetingMecca => 'As-salamu alaykum';

  @override
  String get factMecca =>
      'Co roku miliony pielgrzymów okrążają Kaabę w sercu Wielkiego Meczetu.';

  @override
  String get charDone => 'Gotowe';

  @override
  String get charCancel => 'Anuluj';

  @override
  String get customColor => 'Dowolny kolor';

  @override
  String get outfitStyle => 'Strój';

  @override
  String get hairSpiky => 'Na jeża';

  @override
  String get hairBraids => 'Warkocze';

  @override
  String get hairAfro => 'Afro';

  @override
  String get hairMohawk => 'Irokez';

  @override
  String get hairWavy => 'Falowane';

  @override
  String get itemBeret => 'Beret';

  @override
  String get itemBandana => 'Bandana';

  @override
  String get itemFlower => 'Kwiat';

  @override
  String get itemCrown => 'Korona';

  @override
  String get itemRoundGlasses => 'Okrągłe okulary';

  @override
  String get itemMustache => 'Wąsy';

  @override
  String get itemEarrings => 'Kolczyki';

  @override
  String get itemFreckles => 'Piegi';

  @override
  String get outfitHoodie => 'Bluza';

  @override
  String get outfitCollar => 'Koszula';

  @override
  String get outfitJacket => 'Marynarka';

  @override
  String get outfitTie => 'Krawat';

  @override
  String get outfitScarf => 'Szalik';

  @override
  String get townBuild => 'Buduj';

  @override
  String get townHintPick => 'Wybierz coś, potem dotknij pola';

  @override
  String townHintPlace(Object name) {
    return 'Dotknij, gdzie ma stać $name';
  }

  @override
  String get townHintPaint => 'Dotykaj pól, by malować, ponownie, by wyczyścić';

  @override
  String get townHintSelected =>
      'Obróć, usuń lub dotknij nowego pola, by przesunąć';

  @override
  String get townTabBuildings => 'Budynki';

  @override
  String get townTabDecor => 'Natura';

  @override
  String get townTabGround => 'Teren';

  @override
  String get townRoad => 'Droga';

  @override
  String get townWater => 'Staw';

  @override
  String get townErase => 'Gumka';

  @override
  String get townTurn => 'Obróć';

  @override
  String get townRemove => 'Usuń';

  @override
  String get townOnMap => 'Na mapie';

  @override
  String get townToPlace => 'Do ustawienia';

  @override
  String openWithCoins(Object coins) {
    return 'Wybierz, aby otworzyć: $coins monet';
  }

  @override
  String get decorTree => 'Drzewo';

  @override
  String get decorPine => 'Sosna';

  @override
  String get decorFlowers => 'Kwiaty';

  @override
  String get decorFence => 'Płot';

  @override
  String get decorRock => 'Skała';

  @override
  String get decorKennel => 'Buda';

  @override
  String get decorDock => 'Pomost';

  @override
  String get editWorld => 'Edytuj mój świat';

  @override
  String get openRoom => 'Otwórz pokój';

  @override
  String get openRoomBody => 'Skupiaj się w tym samym czasie co znajomi';

  @override
  String get liveNow => 'Teraz';

  @override
  String get openRooms => 'Otwarte pokoje';

  @override
  String get noOpenRooms => 'Brak otwartych pokoi. Otwórz pierwszy stolik!';

  @override
  String get sitNext => 'Dosiądź się';

  @override
  String roomPeople(Object count) {
    return '$count osób';
  }

  @override
  String get inviteEmptyTitle => 'Razem lepiej';

  @override
  String get inviteEmptyBody =>
      'Zaproś znajomego i uczcie się przy jednym stoliku.';

  @override
  String get weeklyGoalTitle => 'Tygodniowy cel grupy';

  @override
  String weeklyGoalBody(Object done, Object goal) {
    return '$done / $goal godz. razem';
  }

  @override
  String weeklyGoalDone(Object coins) {
    return 'Cel osiągnięty! +$coins 🪙';
  }

  @override
  String get shareRoom => 'Udostępnij';

  @override
  String shareRoomMessage(Object code) {
    return 'Przyjdź do mojego stolika w Focus: Study Mate! Kod: $code';
  }

  @override
  String togetherBonus(Object coins) {
    return '+$coins 🪙 bonus za wspólną naukę';
  }

  @override
  String get togetherBonusHint => 'Sesje ze znajomym dają +25% monet';

  @override
  String jointStreak(Object count) {
    return 'Wspólna seria: $count dni';
  }

  @override
  String get settingsAbout => 'O aplikacji';

  @override
  String get privacyPolicy => 'Polityka prywatności';

  @override
  String get adPrivacy => 'Ustawienia prywatności reklam';

  @override
  String get supportPage => 'Pomoc';

  @override
  String get roomSignInTitle => 'Zaloguj się, aby uczyć się razem';

  @override
  String get roomSignInBody =>
      'Zaloguj się, aby uczyć się w tym samym pokoju co przyjaciele. Albo dołącz jako gość tylko z imieniem, bez konta.';

  @override
  String get roomNeedsNickname => 'Najpierw wybierz pseudonim w karcie Razem.';

  @override
  String get signInWithGoogle => 'Zaloguj się przez Google';

  @override
  String get orGuest => 'lub dołącz bez konta';

  @override
  String get guestNameHint => 'Twoje imię w pokoju';

  @override
  String get continueAsGuest => 'Kontynuuj jako gość';

  @override
  String get faceMood => 'Mina';

  @override
  String get moodSmile => 'Uśmiech';

  @override
  String get moodGrin => 'Śmiech';

  @override
  String get moodWink => 'Mrugnięcie';

  @override
  String get moodSurprised => 'Zaskoczenie';

  @override
  String get moodSleepy => 'Senny';

  @override
  String get moodCalm => 'Spokojny';

  @override
  String get widgetPaused => 'Wstrzymano';

  @override
  String get widgetIdle => 'Gotowy, by się skupić?';

  @override
  String widgetStreak(int n) {
    return 'Seria: $n dni';
  }

  @override
  String get watchToUnlock => 'Obejrzyj film, aby odblokować';

  @override
  String get adNotReady => 'Film nie jest jeszcze gotowy. Spróbuj za chwilę.';

  @override
  String get coinAdTitle => 'Darmowe monety';

  @override
  String coinAdBody(int coins) {
    return 'Obejrzyj krótki film i zdobądź $coins monet. Możesz to robić raz na 3 godziny.';
  }

  @override
  String get coinAdWatch => 'Obejrzyj film';

  @override
  String coinAdDone(int coins) {
    return '+$coins monet!';
  }

  @override
  String get nameNotAllowed => 'Ta nazwa jest niedozwolona. Wybierz inną.';

  @override
  String get termsOfUse => 'Warunki korzystania';

  @override
  String get signInAgree =>
      'Kontynuując, akceptujesz Warunki korzystania i Politykę prywatności.';

  @override
  String get soundCredits => 'Źródła dźwięków';

  @override
  String get soundCreditsNote =>
      'Nagrania użyte w dźwiękach skupienia, przycięte i zapętlone na potrzeby aplikacji. Dotknij, aby otworzyć źródło.';
}
