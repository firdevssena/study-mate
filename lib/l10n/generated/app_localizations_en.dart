// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Focus: Study Mate';

  @override
  String get tabFocus => 'Focus';

  @override
  String get tabWorld => 'My World';

  @override
  String get tabStats => 'Stats';

  @override
  String get tabSettings => 'Settings';

  @override
  String get phaseFocus => 'Focus';

  @override
  String get phaseShortBreak => 'Short break';

  @override
  String get phaseLongBreak => 'Long break';

  @override
  String get start => 'Start';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Resume';

  @override
  String get giveUp => 'Give up';

  @override
  String get skipBreak => 'Skip break';

  @override
  String pausesLeft(int count) {
    return '$count pauses left';
  }

  @override
  String get noPausesLeft => 'No pauses left, you\'ve got this!';

  @override
  String pausedHint(int minutes) {
    return 'Paused. Come back within $minutes min or the newest thing in your world will wilt.';
  }

  @override
  String growing(String name) {
    return 'Growing: $name';
  }

  @override
  String get giveUpTitle => 'Give up this session?';

  @override
  String get giveUpBody =>
      'The newest thing in your world will wilt a little. One completed session brings it back.';

  @override
  String get giveUpGraceBody => 'You just started, nothing will wilt.';

  @override
  String get keepGoing => 'Keep going';

  @override
  String get giveUpConfirm => 'Give up';

  @override
  String get sessionDoneTitle => 'Session complete!';

  @override
  String rewardMinutes(int minutes) {
    return '+$minutes min studied';
  }

  @override
  String rewardCoins(int coins) {
    return '+$coins coins';
  }

  @override
  String newLevelUnlocked(String name) {
    return 'New unlocked: $name';
  }

  @override
  String get revived => 'Everything that wilted is fresh again ✨';

  @override
  String get wiltedTitle => 'Your newest piece got a little worn';

  @override
  String get notWiltedTitle => 'Session ended';

  @override
  String get pauseTooLongTitle => 'The pause was too long';

  @override
  String get breakDoneTitle => 'Break\'s over';

  @override
  String get breakDoneBody => 'Ready for another focus session?';

  @override
  String get startBreak => 'Start break';

  @override
  String get startFocus => 'Start focus';

  @override
  String get ok => 'OK';

  @override
  String get notifFocusTitle => 'Focus session complete 🎉';

  @override
  String get notifFocusBody =>
      'Session complete, something new joined your world. Time for a break!';

  @override
  String get notifBreakTitle => 'Break\'s over';

  @override
  String get notifBreakBody => 'Let\'s grow something new.';

  @override
  String get motivationDone0 => 'Great job, one step closer! 🌟';

  @override
  String get motivationDone1 => 'Your world thanks you 🌍';

  @override
  String get motivationDone2 => 'Focus looks good on you ✨';

  @override
  String get motivationDone3 => 'Little sessions, big dreams 💪';

  @override
  String get motivationDone4 => 'You showed up, that\'s what matters 💛';

  @override
  String get motivationWilt0 => 'You were halfway there 💫 One more session?';

  @override
  String get motivationWilt1 =>
      'Everyone needs a pause. Come back when you\'re ready 💛';

  @override
  String get motivationWilt2 =>
      'No worries, it\'ll shine again with the next session 🌸';

  @override
  String get motivationWilt3 =>
      'Tomorrow\'s you will thank today\'s you for trying again ✨';

  @override
  String get motivationWilt4 =>
      'Small steps still count. Let\'s try a shorter one? 🐢';

  @override
  String get chooseThemeTitle => 'Choose your world';

  @override
  String get chooseThemeBody =>
      'What would you like to grow while you study? You can switch any time.';

  @override
  String get continueBtn => 'Continue';

  @override
  String coins(int coins) {
    return '$coins coins';
  }

  @override
  String themeMinutes(int minutes) {
    return '$minutes min in this world';
  }

  @override
  String get changeTheme => 'Change world';

  @override
  String get levels => 'Levels';

  @override
  String get myCollection => 'My collection';

  @override
  String get emptyCollection =>
      'Complete a focus session to grow your first one!';

  @override
  String unlockWithTime(int minutes) {
    return 'Unlocks at $minutes min';
  }

  @override
  String buyFor(int price) {
    return '$price 🪙';
  }

  @override
  String get selected => 'Selected';

  @override
  String get select => 'Select';

  @override
  String get notEnoughCoins => 'Not enough coins yet, keep studying!';

  @override
  String unlocked(String name) {
    return 'Unlocked: $name';
  }

  @override
  String get statsToday => 'Today';

  @override
  String get statsWeek => 'This week';

  @override
  String get statsTotal => 'Total';

  @override
  String get statsStreak => 'Streak';

  @override
  String get statsLongest => 'Best streak';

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
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get last7Days => 'Last 7 days';

  @override
  String get settingsTimer => 'Timer';

  @override
  String get focusMinutes => 'Focus length';

  @override
  String get shortBreakMinutes => 'Short break';

  @override
  String get longBreakMinutes => 'Long break';

  @override
  String get longBreakEvery => 'Long break after';

  @override
  String sessionsCount(int count) {
    return '$count sessions';
  }

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageSystem => 'Device language';

  @override
  String get settingsAppliesNext => 'Timer changes apply to the next session.';

  @override
  String get loading => 'Loading…';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String semanticTimer(int minutes, int seconds) {
    return '$minutes minutes $seconds seconds left';
  }

  @override
  String get studyInThisWorld => 'Study in this world';

  @override
  String get currentWorld => 'You are here';

  @override
  String get lockedDuringSession => 'Can\'t change this during a session.';

  @override
  String get buildThis => 'Build this';

  @override
  String get buildingNext => 'Next to build';

  @override
  String get underConstruction => 'Under construction';

  @override
  String builtTimes(int count) {
    return 'Built $count times';
  }

  @override
  String get notBuiltYet => 'Not built yet. Build it with a focus session!';

  @override
  String openedOn(String date) {
    return 'Opened: $date';
  }

  @override
  String minutesOnBuilding(int minutes) {
    return 'You studied $minutes min on this';
  }

  @override
  String get wiltedBuilding => 'A bit run-down. The next session repairs it.';

  @override
  String lockedNeeds(int minutes, int price) {
    return 'Opens after $minutes min or for $price coins';
  }

  @override
  String get reduceMotion => 'Reduce motion';

  @override
  String get reduceMotionBody => 'Turns off world animations';

  @override
  String worldSceneLabel(String name, int built, int total) {
    return '$name: $built of $total earned';
  }

  @override
  String get tapThemeToChange => 'Tap to change world';

  @override
  String get ambientSound => 'Ambient sound';

  @override
  String get ambientSoundBody =>
      'A low hum in space, bubbles and water under the sea';

  @override
  String themeRetired(String name, String next) {
    return 'The \"$name\" world was retired. We moved you to $next; your coins and minutes are safe.';
  }

  @override
  String get panelExpand => 'Expand panel';

  @override
  String get panelCollapse => 'Shrink panel';

  @override
  String get realSeasons => 'Real seasons';

  @override
  String get realSeasonsBody =>
      'The orchard follows the season on the calendar';

  @override
  String plantedOn(String date) {
    return 'Planted: $date';
  }

  @override
  String treesOf(int count) {
    return '$count trees of this fruit';
  }

  @override
  String get zoneOpened => 'A new area opened!';

  @override
  String get greetingIstanbul => 'Merhaba';

  @override
  String get factIstanbul =>
      'Istanbul is the only major city spread across two continents.';

  @override
  String get greetingParis => 'Bonjour';

  @override
  String get factParis =>
      'The Eiffel Tower grows about 15 cm in the summer heat.';

  @override
  String get greetingRome => 'Ciao';

  @override
  String get factRome =>
      'Thousands of euros in coins are thrown into the Trevi Fountain every day.';

  @override
  String get greetingTokyo => 'Konnichiwa';

  @override
  String get factTokyo =>
      'Tokyo is the most populous metropolitan area in the world.';

  @override
  String get greetingCairo => 'Marhaba';

  @override
  String get factCairo =>
      'The Pyramids of Giza are the only Wonder of the Ancient World still standing.';

  @override
  String get greetingNewYork => 'Hello';

  @override
  String get factNewYork => 'More than 800 languages are spoken in New York.';

  @override
  String get greetingRio => 'Olá';

  @override
  String get factRio => 'Christ the Redeemer was completed in 1931.';

  @override
  String get greetingSydney => 'G\'day';

  @override
  String get factSydney =>
      'The Opera House roof is covered by more than a million tiles.';

  @override
  String get passport => 'Passport';

  @override
  String get passportHint => 'Every session flies to a city and adds a stamp.';

  @override
  String localTime(String time) {
    return 'Local time $time';
  }

  @override
  String visitedOn(String date) {
    return 'Visited: $date';
  }

  @override
  String minutesInCity(int minutes) {
    return 'You studied $minutes min here';
  }

  @override
  String get notVisitedYet => 'Not visited yet';

  @override
  String get backToMap => 'Back to the map';

  @override
  String flyingTo(String name) {
    return 'Flying to: $name';
  }

  @override
  String get mapPacific => 'Pacific Ocean';

  @override
  String get mapAtlantic => 'Atlantic Ocean';

  @override
  String get mapIndian => 'Indian Ocean';

  @override
  String get mapArctic => 'Arctic Ocean';

  @override
  String get mapSouthern => 'Southern Ocean';

  @override
  String get mapNorthAmerica => 'North America';

  @override
  String get mapSouthAmerica => 'South America';

  @override
  String get mapEurope => 'Europe';

  @override
  String get mapAfrica => 'Africa';

  @override
  String get mapAsia => 'Asia';

  @override
  String get mapOceania => 'Oceania';

  @override
  String get mapAntarctica => 'Antarctica';

  @override
  String get passportCityStamps => 'City stamps';

  @override
  String get passportSpecialStamps => 'Special stamps';

  @override
  String get passportSpecialHint =>
      'Earned by how you travel. Tap one to see how.';

  @override
  String get stampLocked => 'Not earned yet';

  @override
  String stampEarnedOn(String date) {
    return 'Earned on $date';
  }

  @override
  String newSpecialStamp(String name) {
    return 'New special stamp: $name';
  }

  @override
  String get statFlights => 'Flights';

  @override
  String get statDistance => 'Distance';

  @override
  String get statCities => 'Cities';

  @override
  String get statContinents => 'Continents';

  @override
  String kmShort(String km) {
    return '$km km';
  }

  @override
  String get stampFirstFlight => 'First Flight';

  @override
  String get stampFirstFlightHow => 'Fly to a new city for the first time.';

  @override
  String get stampEurope => 'Europe';

  @override
  String get stampEuropeHow => 'Study in a European city.';

  @override
  String get stampAsia => 'Asia';

  @override
  String get stampAsiaHow => 'Study in an Asian city.';

  @override
  String get stampAfrica => 'Africa';

  @override
  String get stampAfricaHow => 'Study in an African city.';

  @override
  String get stampNorthAmerica => 'North America';

  @override
  String get stampNorthAmericaHow => 'Study in a North American city.';

  @override
  String get stampSouthAmerica => 'South America';

  @override
  String get stampSouthAmericaHow => 'Study in a South American city.';

  @override
  String get stampOceania => 'Oceania';

  @override
  String get stampOceaniaHow => 'Study in a city in Oceania.';

  @override
  String get stampEquator => 'Equator Crossing';

  @override
  String get stampEquatorHow => 'Fly from one hemisphere to the other.';

  @override
  String get stampLongHaul => 'Long Haul';

  @override
  String get stampLongHaulHow => 'Make a single flight of 8,000 km or more.';

  @override
  String get stampNightLanding => 'Night Landing';

  @override
  String get stampNightLandingHow => 'Land in a city when it is night there.';

  @override
  String get stampHomecoming => 'Homecoming';

  @override
  String get stampHomecomingHow => 'Fly back to Istanbul after a trip.';

  @override
  String get stampExplorer => 'Explorer';

  @override
  String get stampExplorerHow => 'Fly 10,000 km in total.';

  @override
  String get stampAroundTheWorld => 'Around the World';

  @override
  String get stampAroundTheWorldHow =>
      'Fly 40,075 km in total, once around the equator.';

  @override
  String get stampFrequentFlyer => 'Frequent Flyer';

  @override
  String get stampFrequentFlyerHow => 'Take 10 flights.';

  @override
  String get stampGoldFlyer => 'Gold Flyer';

  @override
  String get stampGoldFlyerHow => 'Take 25 flights.';

  @override
  String get stampWorldTour => 'World Tour Complete';

  @override
  String get stampWorldTourHow => 'Visit every city on the tour.';

  @override
  String get tabTogether => 'Together';

  @override
  String get togetherTitle => 'Study together';

  @override
  String get togetherSubtitle =>
      'Focus at the same time as your friends. Rooms open only with an invite code.';

  @override
  String get cafeCardTitle => 'Study at the café';

  @override
  String get cafeCardBody => 'You set the focus, break and rounds';

  @override
  String get roomRounds => 'Rounds';

  @override
  String get flightCardTitle => 'Fly together';

  @override
  String get flightCardBody => 'Pick a route and fly together';

  @override
  String get joinWithCode => 'Join with an invite code';

  @override
  String get codeHint => 'e.g. K7P2QM';

  @override
  String get join => 'Join';

  @override
  String get codeNotFound => 'No open room with that code, or it is full.';

  @override
  String get demoNote =>
      'Preview: the others are sample friends for now. Real rooms arrive with accounts.';

  @override
  String get myTable => 'My table';

  @override
  String get inviteCode => 'Invite code';

  @override
  String get codeCopied => 'Code copied';

  @override
  String get startTogether => 'Everyone\'s ready, start';

  @override
  String get waitingHost => 'Waiting for the host to start…';

  @override
  String get roomFocus => 'Focus';

  @override
  String get roomBreak => 'Break';

  @override
  String get roomLayover => 'Layover';

  @override
  String get roomLeave => 'Leave';

  @override
  String get roomLeaveTitle => 'Leave the room?';

  @override
  String get roomLeaveBody =>
      'The others keep going; only your newest plant wilts.';

  @override
  String get flightLeaveTitle => 'Parachute out?';

  @override
  String get flightLeaveBody =>
      'The plane flies on; only your newest plant wilts.';

  @override
  String get stay => 'Stay';

  @override
  String get roomDoneTitle => 'You did it together!';

  @override
  String roomDoneBody(Object minutes, Object coins) {
    return '$minutes min of focus, $coins coins earned.';
  }

  @override
  String landedIn(Object city) {
    return 'Landed in $city! 🛬';
  }

  @override
  String seatsLeft(Object count) {
    return '$count seats left';
  }

  @override
  String get planFrom => 'From';

  @override
  String get planTo => 'To';

  @override
  String planSummary(Object km, Object minutes) {
    return '$km km · $minutes min focus';
  }

  @override
  String planLegs(Object count) {
    return '$count legs, 10-min layovers between';
  }

  @override
  String get createFlight => 'Create the flight';

  @override
  String get openTable => 'Open a table';

  @override
  String get memberLeft => 'left';

  @override
  String get you => 'You';

  @override
  String get passportGroupStamps => 'Group flight stamps';

  @override
  String get passportGroupHint =>
      'Every city you land in with friends stamps your passport.';

  @override
  String newCityStamp(Object city) {
    return '$city was stamped in your passport!';
  }

  @override
  String get statsCalendar => 'Last 12 weeks';

  @override
  String get statsHours => 'What time of day?';

  @override
  String get statsBestDay => 'Best day';

  @override
  String get statsAverage => 'Daily average';

  @override
  String get statsLess => 'Less';

  @override
  String get statsMore => 'More';

  @override
  String get statsEmptyTitle => 'No stats yet';

  @override
  String get statsEmptyBody =>
      'Finish your first focus session and your streak, charts and calendar will show up here.';

  @override
  String statsStreakHint(int count) {
    return 'Longest streak: $count days';
  }

  @override
  String get statsKeepGoing => 'One session today keeps your streak alive!';

  @override
  String get statsStreakToday => 'You studied today, the streak goes on';

  @override
  String statsDayValue(String day, int minutes) {
    return '$day: $minutes min';
  }

  @override
  String statsHourValue(int hour, int minutes) {
    return '$hour:00 · $minutes min';
  }

  @override
  String get introSkip => 'Skip';

  @override
  String get introNext => 'Next';

  @override
  String get introStart => 'Let\'s begin';

  @override
  String get intro1Title => 'Focus, and your world grows';

  @override
  String get intro1Body =>
      'Every focus session adds something to your world: a tree, an animal, a building, a city.';

  @override
  String get intro2Title => 'A gentle nudge';

  @override
  String get intro2Body =>
      'Give up halfway and only your newest plant wilts. Finish your next session and it comes back to life.';

  @override
  String get intro3Title => 'Study together';

  @override
  String get intro3Body =>
      'Focus with friends at one café table or on one flight, on one shared timer.';

  @override
  String get roomNameTitle => 'Name your room';

  @override
  String get roomNameHint => 'e.g. Reading room';

  @override
  String get roomPresetReading => 'Reading room';

  @override
  String get roomPresetExam => 'Exam prep';

  @override
  String get roomPresetCode => 'Coding';

  @override
  String get roomPresetLanguage => 'Language practice';

  @override
  String get roomPresetQuiet => 'Quiet study';

  @override
  String get roomCreate => 'Open room';

  @override
  String get friendsTitle => 'Friends';

  @override
  String get friendsEmpty =>
      'No friends yet. Add someone with their friend code.';

  @override
  String get addFriend => 'Add friend';

  @override
  String get myFriendCode => 'Your friend code';

  @override
  String get myFriendCodeBody =>
      'Send this code to a friend so they can add you.';

  @override
  String get friendCodeHint => 'Your friend\'s code';

  @override
  String friendAdded(String name) {
    return '$name is now your friend 🎉';
  }

  @override
  String get friendNotFound =>
      'That code is invalid, or this person is already on your list.';

  @override
  String get friendOnline => 'Online';

  @override
  String get friendOffline => 'Offline';

  @override
  String friendInRoom(String room) {
    return 'Studying · $room';
  }

  @override
  String get removeFriend => 'Remove friend';

  @override
  String get poke => 'Poke';

  @override
  String get sendCoffee => 'Send a coffee';

  @override
  String pokeSent(String name) {
    return 'You poked $name 👉';
  }

  @override
  String pokeWait(String name) {
    return 'Give it a moment, you just poked $name.';
  }

  @override
  String coffeeSent(String name) {
    return 'Coffee sent to $name ☕';
  }

  @override
  String eventPoke(String name) {
    return '$name poked you 👉';
  }

  @override
  String eventCoffee(String name) {
    return '$name sent you a coffee ☕';
  }

  @override
  String eventJoinedRoom(String name, String room) {
    return '$name entered “$room”';
  }

  @override
  String eventFriendAdded(String name) {
    return 'You and $name are now friends';
  }

  @override
  String eventMyPoke(String name) {
    return 'You poked $name';
  }

  @override
  String eventMyCoffee(String name) {
    return 'You sent $name a coffee';
  }

  @override
  String get activityTitle => 'Activity';

  @override
  String get activityEmpty => 'Nothing yet. Why not poke a friend?';

  @override
  String get pokeBack => 'Poke back';

  @override
  String get justNow => 'just now';

  @override
  String minutesAgo(int minutes) {
    return '$minutes min ago';
  }

  @override
  String hoursAgo(int hours) {
    return '$hours h ago';
  }

  @override
  String get roomSoundOn => 'Turn ambience on';

  @override
  String get roomSoundOff => 'Turn ambience off';

  @override
  String seatsSummary(int count) {
    return '$count studying';
  }

  @override
  String get colorTheme => 'Colour theme';

  @override
  String get paletteSage => 'Sage';

  @override
  String get paletteLavender => 'Lavender';

  @override
  String get paletteOcean => 'Ocean';

  @override
  String get paletteRose => 'Rose';

  @override
  String get paletteAmber => 'Amber';

  @override
  String get myCharacter => 'My character';

  @override
  String get editCharacter => 'Edit your character';

  @override
  String get editCharacterBody =>
      'Pick your hair, clothes and accessories; this is how you look in the café and on the plane.';

  @override
  String get characterRandom => 'Surprise me';

  @override
  String get tabSkin => 'Skin';

  @override
  String get tabHair => 'Hair';

  @override
  String get tabClothes => 'Clothes';

  @override
  String get tabAccessories => 'Accessories';

  @override
  String get skinTone => 'Skin tone';

  @override
  String get hairStyle => 'Hairstyle';

  @override
  String get hairColor => 'Hair colour';

  @override
  String get topColor => 'Top';

  @override
  String get legsColor => 'Trousers';

  @override
  String get headItem => 'On your head';

  @override
  String get faceItem => 'On your face';

  @override
  String get accessoryColor => 'Accessory colour';

  @override
  String get optionNone => 'None';

  @override
  String get hairShort => 'Short';

  @override
  String get hairLong => 'Long';

  @override
  String get hairBun => 'Bun';

  @override
  String get hairCurly => 'Curly';

  @override
  String get hairBob => 'Bob';

  @override
  String get hairPonytail => 'Ponytail';

  @override
  String get hairNone => 'Bald';

  @override
  String get itemCap => 'Cap';

  @override
  String get itemBeanie => 'Beanie';

  @override
  String get itemHeadphones => 'Headphones';

  @override
  String get itemBow => 'Bow';

  @override
  String get itemGlasses => 'Glasses';

  @override
  String get itemSunglasses => 'Sunglasses';

  @override
  String get itemBeard => 'Beard';

  @override
  String get focusSoundTitle => 'Focus sound';

  @override
  String get focusSoundWorld => 'World\'s own sound';

  @override
  String get soundOff => 'Off';

  @override
  String get soundNature => 'Nature and noise';

  @override
  String get soundMusic => 'Music';

  @override
  String get soundRain => 'Rain';

  @override
  String get soundForest => 'Forest';

  @override
  String get soundOcean => 'Ocean waves';

  @override
  String get soundFire => 'Fireplace';

  @override
  String get soundSpace => 'Space';

  @override
  String get soundBrown => 'Brown noise';

  @override
  String get soundCafe => 'Café';

  @override
  String get soundCabin => 'Plane cabin';

  @override
  String get soundPiano => 'Calm piano';

  @override
  String get soundPad => 'Ambient';

  @override
  String get showWorld => 'Show my world';

  @override
  String get backToFocus => 'Back to focus';

  @override
  String get settingsFocusMode => 'Focus mode';

  @override
  String get focusFullscreen => 'Full-screen focus';

  @override
  String get focusFullscreenBody =>
      'Sessions open full screen with the timer and what you are growing';

  @override
  String get strictMode => 'Strict mode';

  @override
  String get strictModeBody => 'Leaving the app during focus ends the session';

  @override
  String get strictGrace => 'Time allowed outside the app';

  @override
  String strictGraceValue(int seconds) {
    return '$seconds s';
  }

  @override
  String get strictFailedTitle => 'Session ended';

  @override
  String get strictFailedBody =>
      'You left the app in strict mode, so this session didn\'t count. Your newest piece got a little worn.';

  @override
  String get strictNotifTitle => 'Come back to Focus: Study Mate!';

  @override
  String strictNotifBody(int seconds) {
    return 'Strict mode is on: come back within $seconds seconds or the session ends.';
  }

  @override
  String get strictLocked =>
      'Leaving the app is turned off until the session ends.';

  @override
  String get inviteFriend => 'Invite a friend';

  @override
  String inviteMessage(String code) {
    return 'Let\'s focus together on Focus: Study Mate! Add me with my friend code: $code';
  }

  @override
  String get messageFriend => 'Message';

  @override
  String get chatHint => 'Write a message…';

  @override
  String get chatSend => 'Send';

  @override
  String chatEmpty(String name) {
    return 'Say hi to $name 👋';
  }

  @override
  String eventMessage(String name) {
    return '$name sent you a message 💬';
  }

  @override
  String get quick1 => 'Let\'s study! 📚';

  @override
  String get quick2 => 'What are you working on?';

  @override
  String get quick3 => 'Break time? ☕';

  @override
  String get quick4 => 'You\'ve got this! 💪';

  @override
  String get reply1 => 'Sure, I\'m in! 📚';

  @override
  String get reply2 => 'Maths right now, nearly done.';

  @override
  String get reply3 => 'Thanks, you too! 💪';

  @override
  String get reply4 => 'After this session, coffee? ☕';

  @override
  String get parachuteBye => 'See you on the ground! 🪂';

  @override
  String get parachuteCost =>
      'Focus left halfway: your newest piece got a little worn 🥀';

  @override
  String get visitWorld => 'Visit their world';

  @override
  String get leaveHeart => 'Leave a heart';

  @override
  String get heartSent => 'Heart sent! ❤️';

  @override
  String get leaderboard => 'Leaderboard';

  @override
  String get rankWeek => 'This week';

  @override
  String get rankMonth => 'This month';

  @override
  String get rankAll => 'All time';

  @override
  String playerLevel(int level) {
    return 'Level $level';
  }

  @override
  String levelToNext(int minutes) {
    return '$minutes min to the next level';
  }

  @override
  String get rankYou => 'You';

  @override
  String rankPlace(int place) {
    return 'You are #$place';
  }

  @override
  String rankBehind(int minutes, String name) {
    return '$minutes min to pass $name';
  }

  @override
  String get rankLeading => 'You\'re in the lead! Keep it up 🏆';

  @override
  String get weeklyChampion => 'You were last week\'s champion! 🏆';

  @override
  String weeklyPodium(int place) {
    return 'You came #$place last week! 🎉';
  }

  @override
  String get weeklyRecap => 'A new week has begun';

  @override
  String weeklyMinutes(int minutes) {
    return 'Last week you focused for $minutes min.';
  }

  @override
  String weeklyPrize(int coins) {
    return '+$coins 🪙 prize';
  }

  @override
  String get weeklyGo => 'Show them again this week 💪';

  @override
  String get weeklyNice => 'Great!';

  @override
  String overtaken(String name) {
    return '$name just passed you on the leaderboard! Start a focus to win it back 🔥';
  }

  @override
  String heldNotices(int count) {
    return '$count notifications arrived while you focused';
  }

  @override
  String get seeAll => 'See';

  @override
  String get greetingLondon => 'Hello';

  @override
  String get factLondon =>
      'Big Ben is actually the name of the great bell inside the clock tower.';

  @override
  String get greetingMoscow => 'Privet';

  @override
  String get factMoscow =>
      'St Basil\'s Cathedral has nine chapels, each topped by its own dome.';

  @override
  String get greetingDubai => 'Marhaba';

  @override
  String get factDubai =>
      'The Burj Khalifa is the tallest building in the world, at 828 metres.';

  @override
  String get greetingAgra => 'Namaste';

  @override
  String get factAgra =>
      'The Taj Mahal\'s white marble seems to change colour from dawn to dusk.';

  @override
  String get greetingBeijing => 'Nǐ hǎo';

  @override
  String get factBeijing =>
      'The Temple of Heaven was built without a single nail.';

  @override
  String get greetingCapeTown => 'Howzit';

  @override
  String get factCapeTown =>
      'Table Mountain is one of the oldest mountains on Earth.';

  @override
  String get greetingAntarctica => 'Brrr!';

  @override
  String get factAntarctica =>
      'Antarctica holds about 70% of all the fresh water on Earth.';

  @override
  String get greetingMachuPicchu => 'Hola';

  @override
  String get factMachuPicchu =>
      'Machu Picchu was built by the Incas without using mortar.';

  @override
  String get greetingMexico => '¡Hola!';

  @override
  String get factMexico =>
      'At the equinox, a shadow serpent slides down Chichén Itzá\'s stairs.';

  @override
  String get greetingSanFrancisco => 'Hey there';

  @override
  String get factSanFrancisco =>
      'The Golden Gate Bridge is painted a colour called International Orange.';

  @override
  String get stampAntarctica => 'Antarctica';

  @override
  String get stampAntarcticaHow => 'Study in Antarctica.';

  @override
  String friendFocusing(int minutes) {
    return 'Focusing · $minutes min today';
  }

  @override
  String friendOnlineToday(int minutes) {
    return 'Online · $minutes min today';
  }

  @override
  String get socialSignInTitle => 'Study with your friends';

  @override
  String get socialSignInBody =>
      'Sign in to add friends and see who is focusing.';

  @override
  String get signInWithApple => 'Sign in with Apple';

  @override
  String get signInFailed => 'Could not sign in. Please try again.';

  @override
  String get nicknameTitle => 'How should friends see you?';

  @override
  String get nicknameHint => 'Nickname';

  @override
  String get nicknameSave => 'Save';

  @override
  String get accountMenu => 'Account';

  @override
  String get signOut => 'Sign out';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountBody =>
      'Your account, friend list and everything you sent will be deleted for good. Your garden and stats stay on this phone.';

  @override
  String get deleteAccountDone => 'Your account was deleted.';

  @override
  String get actionFailed => 'Something went wrong. Please try again.';

  @override
  String get blockFriend => 'Block';

  @override
  String get blockFriendBody =>
      'They will be removed and can no longer add you or send you anything.';

  @override
  String get reportFriend => 'Report';

  @override
  String get reportSent => 'Thanks, we will look into it.';

  @override
  String get renovate => 'Arrange';

  @override
  String get renovatePick => 'Tap something to move it';

  @override
  String renovatePlace(String name) {
    return 'Now tap where $name should go';
  }

  @override
  String get renovateCantGo => 'That can\'t go there';

  @override
  String get renovateUnlockFirst => 'Unlock it first';

  @override
  String get renovateDone => 'Done';

  @override
  String get renovateReset => 'Reset';

  @override
  String get deskLaptop => 'Laptop';

  @override
  String get deskNotebook => 'Notebook';

  @override
  String get deskTablet => 'Tablet';

  @override
  String get deskBook => 'Book';

  @override
  String get pickSeat => 'Tap an empty chair to sit there';

  @override
  String get greetingMecca => 'As-salamu alaykum';

  @override
  String get factMecca =>
      'Every year millions of pilgrims walk around the Kaaba, at the heart of the Grand Mosque.';

  @override
  String get charDone => 'Done';

  @override
  String get charCancel => 'Cancel';

  @override
  String get customColor => 'Any colour';

  @override
  String get outfitStyle => 'Outfit';

  @override
  String get hairSpiky => 'Spiky';

  @override
  String get hairBraids => 'Braids';

  @override
  String get hairAfro => 'Afro';

  @override
  String get hairMohawk => 'Mohawk';

  @override
  String get hairWavy => 'Wavy';

  @override
  String get itemBeret => 'Beret';

  @override
  String get itemBandana => 'Bandana';

  @override
  String get itemFlower => 'Flower';

  @override
  String get itemCrown => 'Crown';

  @override
  String get itemRoundGlasses => 'Round glasses';

  @override
  String get itemMustache => 'Mustache';

  @override
  String get itemEarrings => 'Earrings';

  @override
  String get itemFreckles => 'Freckles';

  @override
  String get outfitHoodie => 'Hoodie';

  @override
  String get outfitCollar => 'Shirt';

  @override
  String get outfitJacket => 'Jacket';

  @override
  String get outfitTie => 'Tie';

  @override
  String get outfitScarf => 'Scarf';

  @override
  String get townBuild => 'Build';

  @override
  String get townHintPick => 'Pick something, then tap a square';

  @override
  String townHintPlace(Object name) {
    return 'Tap where $name goes';
  }

  @override
  String get townHintPaint => 'Tap squares to paint, again to clear';

  @override
  String get townHintSelected =>
      'Turn it, remove it, or tap a new square to move it';

  @override
  String get townTabBuildings => 'Buildings';

  @override
  String get townTabDecor => 'Nature';

  @override
  String get townTabGround => 'Ground';

  @override
  String get townRoad => 'Road';

  @override
  String get townWater => 'Pond';

  @override
  String get townErase => 'Eraser';

  @override
  String get townTurn => 'Turn';

  @override
  String get townRemove => 'Remove';

  @override
  String get townOnMap => 'On the map';

  @override
  String get townToPlace => 'Place it';

  @override
  String openWithCoins(Object coins) {
    return 'Choose it to open: $coins coins';
  }

  @override
  String get decorTree => 'Tree';

  @override
  String get decorPine => 'Pine';

  @override
  String get decorFlowers => 'Flowers';

  @override
  String get decorFence => 'Fence';

  @override
  String get decorRock => 'Rock';

  @override
  String get decorKennel => 'Kennel';

  @override
  String get decorDock => 'Jetty';

  @override
  String get editWorld => 'Edit my world';

  @override
  String get openRoom => 'Open a room';

  @override
  String get openRoomBody => 'Focus at the same time as your friends';

  @override
  String get liveNow => 'Now';

  @override
  String get openRooms => 'Open rooms';

  @override
  String get noOpenRooms => 'No open rooms right now. Open the first table!';

  @override
  String get sitNext => 'Sit with them';

  @override
  String roomPeople(Object count) {
    return '$count people';
  }

  @override
  String get inviteEmptyTitle => 'Better together';

  @override
  String get inviteEmptyBody => 'Invite a friend and study at the same table.';

  @override
  String get weeklyGoalTitle => 'Weekly group goal';

  @override
  String weeklyGoalBody(Object done, Object goal) {
    return '$done / $goal h together';
  }

  @override
  String weeklyGoalDone(Object coins) {
    return 'Goal reached! +$coins 🪙';
  }

  @override
  String get shareRoom => 'Share';

  @override
  String shareRoomMessage(Object code) {
    return 'Come to my table on Focus: Study Mate! Invite code: $code';
  }

  @override
  String togetherBonus(Object coins) {
    return '+$coins 🪙 together bonus';
  }

  @override
  String get togetherBonusHint =>
      'Sessions finished with a friend earn +25% coins';

  @override
  String jointStreak(Object count) {
    return '$count-day streak together';
  }

  @override
  String get settingsAbout => 'About';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get adPrivacy => 'Ad privacy choices';

  @override
  String get supportPage => 'Support';

  @override
  String get roomSignInTitle => 'Sign in to study together';

  @override
  String get roomSignInBody =>
      'Sign in to study in the same room as your friends. Or join as a guest with just a name, no account needed.';

  @override
  String get roomNeedsNickname =>
      'Pick your nickname on the Together tab first.';

  @override
  String get signInWithGoogle => 'Sign in with Google';

  @override
  String get orGuest => 'or join without an account';

  @override
  String get guestNameHint => 'Your name in the room';

  @override
  String get continueAsGuest => 'Continue as guest';

  @override
  String get faceMood => 'Expression';

  @override
  String get moodSmile => 'Smile';

  @override
  String get moodGrin => 'Grin';

  @override
  String get moodWink => 'Wink';

  @override
  String get moodSurprised => 'Surprised';

  @override
  String get moodSleepy => 'Sleepy';

  @override
  String get moodCalm => 'Calm';

  @override
  String get widgetPaused => 'Paused';

  @override
  String get widgetIdle => 'Ready to focus?';

  @override
  String widgetStreak(int n) {
    return '$n-day streak';
  }

  @override
  String get watchToUnlock => 'Watch a video to unlock';

  @override
  String get adNotReady => 'The video isn\'t ready yet. Try again in a moment.';

  @override
  String get coinAdTitle => 'Free coins';

  @override
  String coinAdBody(int coins) {
    return 'Watch a short video and get $coins coins. You can do this once every 3 hours.';
  }

  @override
  String get coinAdWatch => 'Watch video';

  @override
  String coinAdDone(int coins) {
    return '+$coins coins!';
  }

  @override
  String get nameNotAllowed =>
      'This name is not allowed. Please choose another.';

  @override
  String get termsOfUse => 'Terms of use';

  @override
  String get signInAgree =>
      'By continuing you agree to the Terms of Use and Privacy Policy.';

  @override
  String get soundCredits => 'Sound credits';

  @override
  String get soundCreditsNote =>
      'Recordings used in the focus sounds, trimmed and looped for the app. Tap one to open its source.';
}
