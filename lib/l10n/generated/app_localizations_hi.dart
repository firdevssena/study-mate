// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'Focus: Study Mate';

  @override
  String get tabFocus => 'फ़ोकस';

  @override
  String get tabWorld => 'मेरी दुनिया';

  @override
  String get tabStats => 'आँकड़े';

  @override
  String get tabSettings => 'सेटिंग्स';

  @override
  String get phaseFocus => 'फ़ोकस';

  @override
  String get phaseShortBreak => 'छोटा ब्रेक';

  @override
  String get phaseLongBreak => 'लंबा ब्रेक';

  @override
  String get start => 'शुरू करें';

  @override
  String get pause => 'रोकें';

  @override
  String get resume => 'जारी रखें';

  @override
  String get giveUp => 'हार मानें';

  @override
  String get skipBreak => 'ब्रेक छोड़ें';

  @override
  String pausesLeft(int count) {
    return '$count विराम बाकी';
  }

  @override
  String get noPausesLeft => 'अब कोई विराम नहीं बचा, आप कर सकते हैं!';

  @override
  String pausedHint(int minutes) {
    return 'रुका हुआ। $minutes मिनट में लौटें, वरना आपकी दुनिया की सबसे नई चीज़ मुरझा जाएगी।';
  }

  @override
  String growing(String name) {
    return 'बढ़ रहा है: $name';
  }

  @override
  String get giveUpTitle => 'यह सत्र छोड़ दें?';

  @override
  String get giveUpBody =>
      'आपकी दुनिया की सबसे नई चीज़ थोड़ी मुरझाएगी। एक पूरा सत्र उसे फिर से ताज़ा कर देगा।';

  @override
  String get giveUpGraceBody => 'आपने अभी शुरू किया है, कुछ नहीं मुरझाएगा।';

  @override
  String get keepGoing => 'जारी रखें';

  @override
  String get giveUpConfirm => 'हार मानें';

  @override
  String get sessionDoneTitle => 'सत्र पूरा हुआ!';

  @override
  String rewardMinutes(int minutes) {
    return '+$minutes मिनट पढ़ाई';
  }

  @override
  String rewardCoins(int coins) {
    return '+$coins सिक्के';
  }

  @override
  String newLevelUnlocked(String name) {
    return 'नया खुला: $name';
  }

  @override
  String get revived => 'मुरझाई हर चीज़ फिर से ताज़ा है ✨';

  @override
  String get wiltedTitle => 'आपकी सबसे नई चीज़ थोड़ी घिस गई';

  @override
  String get notWiltedTitle => 'सत्र समाप्त';

  @override
  String get pauseTooLongTitle => 'विराम बहुत लंबा था';

  @override
  String get breakDoneTitle => 'ब्रेक खत्म';

  @override
  String get breakDoneBody => 'अगले फ़ोकस सत्र के लिए तैयार हैं?';

  @override
  String get startBreak => 'ब्रेक शुरू करें';

  @override
  String get startFocus => 'फ़ोकस शुरू करें';

  @override
  String get ok => 'ठीक है';

  @override
  String get notifFocusTitle => 'फ़ोकस सत्र पूरा 🎉';

  @override
  String get notifFocusBody => 'सत्र पूरा हुआ, आपकी दुनिया बढ़ी। ब्रेक का समय!';

  @override
  String get notifBreakTitle => 'ब्रेक खत्म';

  @override
  String get notifBreakBody => 'चलिए कुछ नया उगाते हैं।';

  @override
  String get motivationDone0 => 'बहुत बढ़िया, एक कदम और करीब! 🌟';

  @override
  String get motivationDone1 => 'आपकी दुनिया आपको धन्यवाद देती है 🌍';

  @override
  String get motivationDone2 => 'फ़ोकस आप पर अच्छा लगता है ✨';

  @override
  String get motivationDone3 => 'छोटे सत्र, बड़े सपने 💪';

  @override
  String get motivationDone4 => 'आप आए, यही मायने रखता है 💛';

  @override
  String get motivationWilt0 => 'आप आधे रास्ते पर थे 💫 एक और सत्र?';

  @override
  String get motivationWilt1 =>
      'हर किसी को ठहराव चाहिए। तैयार हों तो लौट आइए 💛';

  @override
  String get motivationWilt2 => 'चिंता न करें, अगले सत्र से यह फिर चमकेगी 🌸';

  @override
  String get motivationWilt3 =>
      'कल का आप, आज फिर कोशिश करने के लिए धन्यवाद देगा ✨';

  @override
  String get motivationWilt4 =>
      'छोटे कदम भी गिने जाते हैं। छोटा सत्र आज़माएँ? 🐢';

  @override
  String get chooseThemeTitle => 'अपनी दुनिया चुनें';

  @override
  String get chooseThemeBody =>
      'पढ़ते समय आप क्या उगाना चाहेंगे? आप कभी भी बदल सकते हैं।';

  @override
  String get continueBtn => 'आगे बढ़ें';

  @override
  String coins(int coins) {
    return '$coins सिक्के';
  }

  @override
  String themeMinutes(int minutes) {
    return 'इस दुनिया में $minutes मिनट';
  }

  @override
  String get changeTheme => 'दुनिया बदलें';

  @override
  String get levels => 'स्तर';

  @override
  String get myCollection => 'मेरा संग्रह';

  @override
  String get emptyCollection => 'पहला उगाने के लिए एक फ़ोकस सत्र पूरा करें!';

  @override
  String unlockWithTime(int minutes) {
    return '$minutes मिनट पर खुलेगा';
  }

  @override
  String buyFor(int price) {
    return '$price 🪙';
  }

  @override
  String get selected => 'चुना गया';

  @override
  String get select => 'चुनें';

  @override
  String get notEnoughCoins => 'अभी पर्याप्त सिक्के नहीं हैं, पढ़ते रहिए!';

  @override
  String unlocked(String name) {
    return 'खुला: $name';
  }

  @override
  String get statsToday => 'आज';

  @override
  String get statsWeek => 'इस सप्ताह';

  @override
  String get statsTotal => 'कुल';

  @override
  String get statsStreak => 'लगातार दिन';

  @override
  String get statsLongest => 'सबसे लंबी लकीर';

  @override
  String get statsSessions => 'सत्र';

  @override
  String minutesShort(int minutes) {
    return '$minutes मिनट';
  }

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन',
      one: '1 दिन',
    );
    return '$_temp0';
  }

  @override
  String get last7Days => 'पिछले 7 दिन';

  @override
  String get settingsTimer => 'टाइमर';

  @override
  String get focusMinutes => 'फ़ोकस अवधि';

  @override
  String get shortBreakMinutes => 'छोटा ब्रेक';

  @override
  String get longBreakMinutes => 'लंबा ब्रेक';

  @override
  String get longBreakEvery => 'लंबा ब्रेक इतने सत्रों बाद';

  @override
  String sessionsCount(int count) {
    return '$count सत्र';
  }

  @override
  String get settingsAppearance => 'रूप';

  @override
  String get themeSystem => 'सिस्टम';

  @override
  String get themeLight => 'हल्का';

  @override
  String get themeDark => 'गहरा';

  @override
  String get settingsLanguage => 'भाषा';

  @override
  String get languageSystem => 'डिवाइस की भाषा';

  @override
  String get settingsAppliesNext => 'टाइमर के बदलाव अगले सत्र से लागू होंगे।';

  @override
  String get loading => 'लोड हो रहा है…';

  @override
  String get errorGeneric => 'कुछ गलत हो गया। कृपया फिर कोशिश करें।';

  @override
  String semanticTimer(int minutes, int seconds) {
    return '$minutes मिनट $seconds सेकंड बाकी';
  }

  @override
  String get studyInThisWorld => 'इस दुनिया में पढ़ें';

  @override
  String get currentWorld => 'आप यहाँ हैं';

  @override
  String get lockedDuringSession => 'सत्र के दौरान इसे बदला नहीं जा सकता।';

  @override
  String get buildThis => 'यह बनाएँ';

  @override
  String get buildingNext => 'अगला निर्माण';

  @override
  String get underConstruction => 'निर्माणाधीन';

  @override
  String builtTimes(int count) {
    return '$count बार बनाया';
  }

  @override
  String get notBuiltYet => 'अभी नहीं बना। फ़ोकस सत्र से इसे बनाएँ!';

  @override
  String openedOn(String date) {
    return 'खुला: $date';
  }

  @override
  String minutesOnBuilding(int minutes) {
    return 'आपने इस पर $minutes मिनट पढ़ाई की';
  }

  @override
  String get wiltedBuilding => 'थोड़ा जर्जर है। अगला सत्र इसे ठीक कर देगा।';

  @override
  String lockedNeeds(int minutes, int price) {
    return '$minutes मिनट बाद या $price सिक्कों में खुलेगा';
  }

  @override
  String get reduceMotion => 'गति कम करें';

  @override
  String get reduceMotionBody => 'दुनिया के एनिमेशन बंद करता है';

  @override
  String worldSceneLabel(String name, int built, int total) {
    return '$name: $total में से $built मिले';
  }

  @override
  String get tapThemeToChange => 'दुनिया बदलने के लिए टैप करें';

  @override
  String get ambientSound => 'परिवेश ध्वनि';

  @override
  String get ambientSoundBody =>
      'अंतरिक्ष में धीमी गूँज, समुद्र के नीचे बुलबुले और पानी';

  @override
  String themeRetired(String name, String next) {
    return '\"$name\" दुनिया बंद कर दी गई है। हमने आपको $next में भेज दिया है; आपके सिक्के और मिनट सुरक्षित हैं।';
  }

  @override
  String get panelExpand => 'पैनल बड़ा करें';

  @override
  String get panelCollapse => 'पैनल छोटा करें';

  @override
  String get realSeasons => 'असली मौसम';

  @override
  String get realSeasonsBody => 'बाग़ कैलेंडर के मौसम के साथ बदलता है';

  @override
  String plantedOn(String date) {
    return 'लगाया गया: $date';
  }

  @override
  String treesOf(int count) {
    return 'इस फल के $count पेड़';
  }

  @override
  String get zoneOpened => 'एक नया क्षेत्र खुल गया!';

  @override
  String get greetingIstanbul => 'Merhaba';

  @override
  String get factIstanbul =>
      'इस्तांबुल दो महाद्वीपों में फैला इकलौता बड़ा शहर है।';

  @override
  String get greetingParis => 'Bonjour';

  @override
  String get factParis => 'गर्मी में एफ़िल टॉवर लगभग 15 सेमी बढ़ जाता है।';

  @override
  String get greetingRome => 'Ciao';

  @override
  String get factRome =>
      'त्रेवी फव्वारे में रोज़ हज़ारों यूरो के सिक्के फेंके जाते हैं।';

  @override
  String get greetingTokyo => 'Konnichiwa';

  @override
  String get factTokyo =>
      'टोक्यो दुनिया का सबसे अधिक आबादी वाला महानगरीय क्षेत्र है।';

  @override
  String get greetingCairo => 'Marhaba';

  @override
  String get factCairo =>
      'गीज़ा के पिरामिड प्राचीन विश्व के एकमात्र अजूबे हैं जो आज भी खड़े हैं।';

  @override
  String get greetingNewYork => 'Hello';

  @override
  String get factNewYork => 'न्यूयॉर्क में 800 से अधिक भाषाएँ बोली जाती हैं।';

  @override
  String get greetingRio => 'Olá';

  @override
  String get factRio => 'क्राइस्ट द रिडीमर की प्रतिमा 1931 में पूरी हुई थी।';

  @override
  String get greetingSydney => 'G\'day';

  @override
  String get factSydney => 'ओपेरा हाउस की छत दस लाख से अधिक टाइलों से ढकी है।';

  @override
  String get passport => 'पासपोर्ट';

  @override
  String get passportHint => 'हर सत्र एक शहर तक उड़ता है और एक मुहर जोड़ता है।';

  @override
  String localTime(String time) {
    return 'स्थानीय समय $time';
  }

  @override
  String visitedOn(String date) {
    return 'यात्रा की: $date';
  }

  @override
  String minutesInCity(int minutes) {
    return 'आपने यहाँ $minutes मिनट पढ़ाई की';
  }

  @override
  String get notVisitedYet => 'अभी नहीं गए';

  @override
  String get backToMap => 'नक्शे पर लौटें';

  @override
  String flyingTo(String name) {
    return 'उड़ान: $name';
  }

  @override
  String get mapPacific => 'प्रशांत महासागर';

  @override
  String get mapAtlantic => 'अटलांटिक महासागर';

  @override
  String get mapIndian => 'हिंद महासागर';

  @override
  String get mapArctic => 'आर्कटिक महासागर';

  @override
  String get mapSouthern => 'दक्षिणी महासागर';

  @override
  String get mapNorthAmerica => 'उत्तरी अमेरिका';

  @override
  String get mapSouthAmerica => 'दक्षिणी अमेरिका';

  @override
  String get mapEurope => 'यूरोप';

  @override
  String get mapAfrica => 'अफ़्रीका';

  @override
  String get mapAsia => 'एशिया';

  @override
  String get mapOceania => 'ओशिनिया';

  @override
  String get mapAntarctica => 'अंटार्कटिका';

  @override
  String get passportCityStamps => 'शहरों की मुहरें';

  @override
  String get passportSpecialStamps => 'खास मुहरें';

  @override
  String get passportSpecialHint =>
      'आपके यात्रा करने के तरीके से मिलती हैं। तरीका देखने के लिए किसी पर टैप करें।';

  @override
  String get stampLocked => 'अभी नहीं मिली';

  @override
  String stampEarnedOn(String date) {
    return '$date को मिली';
  }

  @override
  String newSpecialStamp(String name) {
    return 'नई खास मुहर: $name';
  }

  @override
  String get statFlights => 'उड़ानें';

  @override
  String get statDistance => 'दूरी';

  @override
  String get statCities => 'शहर';

  @override
  String get statContinents => 'महाद्वीप';

  @override
  String kmShort(String km) {
    return '$km किमी';
  }

  @override
  String get stampFirstFlight => 'पहली उड़ान';

  @override
  String get stampFirstFlightHow => 'पहली बार किसी नए शहर तक उड़ें।';

  @override
  String get stampEurope => 'यूरोप';

  @override
  String get stampEuropeHow => 'किसी यूरोपीय शहर में पढ़ें।';

  @override
  String get stampAsia => 'एशिया';

  @override
  String get stampAsiaHow => 'किसी एशियाई शहर में पढ़ें।';

  @override
  String get stampAfrica => 'अफ़्रीका';

  @override
  String get stampAfricaHow => 'किसी अफ़्रीकी शहर में पढ़ें।';

  @override
  String get stampNorthAmerica => 'उत्तरी अमेरिका';

  @override
  String get stampNorthAmericaHow => 'उत्तरी अमेरिका के किसी शहर में पढ़ें।';

  @override
  String get stampSouthAmerica => 'दक्षिणी अमेरिका';

  @override
  String get stampSouthAmericaHow => 'दक्षिणी अमेरिका के किसी शहर में पढ़ें।';

  @override
  String get stampOceania => 'ओशिनिया';

  @override
  String get stampOceaniaHow => 'ओशिनिया के किसी शहर में पढ़ें।';

  @override
  String get stampEquator => 'भूमध्य रेखा पार';

  @override
  String get stampEquatorHow => 'एक गोलार्ध से दूसरे गोलार्ध तक उड़ें।';

  @override
  String get stampLongHaul => 'लंबी उड़ान';

  @override
  String get stampLongHaulHow => 'एक ही बार में 8,000 किमी या उससे अधिक उड़ें।';

  @override
  String get stampNightLanding => 'रात की लैंडिंग';

  @override
  String get stampNightLandingHow => 'ऐसे शहर में उतरें जहाँ उस समय रात हो।';

  @override
  String get stampHomecoming => 'घर वापसी';

  @override
  String get stampHomecomingHow => 'यात्रा के बाद इस्तांबुल लौटें।';

  @override
  String get stampExplorer => 'खोजी';

  @override
  String get stampExplorerHow => 'कुल 10,000 किमी उड़ें।';

  @override
  String get stampAroundTheWorld => 'दुनिया का चक्कर';

  @override
  String get stampAroundTheWorldHow =>
      'कुल 40,075 किमी उड़ें, भूमध्य रेखा का एक चक्कर।';

  @override
  String get stampFrequentFlyer => 'नियमित यात्री';

  @override
  String get stampFrequentFlyerHow => '10 उड़ानें भरें।';

  @override
  String get stampGoldFlyer => 'गोल्ड यात्री';

  @override
  String get stampGoldFlyerHow => '25 उड़ानें भरें।';

  @override
  String get stampWorldTour => 'विश्व यात्रा पूरी';

  @override
  String get stampWorldTourHow => 'यात्रा के हर शहर में जाएँ।';

  @override
  String get tabTogether => 'साथ में';

  @override
  String get togetherTitle => 'साथ पढ़ें';

  @override
  String get togetherSubtitle =>
      'दोस्तों के साथ एक ही समय पर फ़ोकस करें। कमरे सिर्फ़ आमंत्रण कोड से खुलते हैं।';

  @override
  String get cafeCardTitle => 'कैफ़े में पढ़ें';

  @override
  String get cafeCardBody => 'फ़ोकस, ब्रेक और राउंड आप तय करें';

  @override
  String get roomRounds => 'राउंड';

  @override
  String get flightCardTitle => 'साथ उड़ें';

  @override
  String get flightCardBody => 'रूट चुनो और साथ उड़ो';

  @override
  String get joinWithCode => 'आमंत्रण कोड से जुड़ें';

  @override
  String get codeHint => 'जैसे K7P2QM';

  @override
  String get join => 'जुड़ें';

  @override
  String get codeNotFound =>
      'इस कोड का कोई खुला कमरा नहीं है, या वह भर चुका है।';

  @override
  String get demoNote =>
      'पूर्वावलोकन: अभी बाकी लोग नमूना दोस्त हैं। असली कमरे खातों के साथ आएँगे।';

  @override
  String get myTable => 'मेरी टेबल';

  @override
  String get inviteCode => 'आमंत्रण कोड';

  @override
  String get codeCopied => 'कोड कॉपी हुआ';

  @override
  String get startTogether => 'सब तैयार हैं, शुरू करें';

  @override
  String get waitingHost => 'होस्ट के शुरू करने का इंतज़ार…';

  @override
  String get roomFocus => 'फ़ोकस';

  @override
  String get roomBreak => 'ब्रेक';

  @override
  String get roomLayover => 'ठहराव';

  @override
  String get roomLeave => 'छोड़ें';

  @override
  String get roomLeaveTitle => 'कमरा छोड़ें?';

  @override
  String get roomLeaveBody =>
      'बाकी लोग जारी रखेंगे; सिर्फ़ आपका सबसे नया पौधा मुरझाएगा।';

  @override
  String get flightLeaveTitle => 'पैराशूट से कूदें?';

  @override
  String get flightLeaveBody =>
      'विमान उड़ता रहेगा; सिर्फ़ आपका सबसे नया पौधा मुरझाएगा।';

  @override
  String get stay => 'रुकें';

  @override
  String get roomDoneTitle => 'आपने साथ मिलकर कर दिखाया!';

  @override
  String roomDoneBody(Object minutes, Object coins) {
    return '$minutes मिनट फ़ोकस, $coins सिक्के कमाए।';
  }

  @override
  String landedIn(Object city) {
    return '$city में उतरे! 🛬';
  }

  @override
  String seatsLeft(Object count) {
    return '$count सीटें बाकी';
  }

  @override
  String get planFrom => 'कहाँ से';

  @override
  String get planTo => 'कहाँ तक';

  @override
  String planSummary(Object km, Object minutes) {
    return '$km किमी · $minutes मिनट फ़ोकस';
  }

  @override
  String planLegs(Object count) {
    return '$count हिस्से, बीच में 10 मिनट का ठहराव';
  }

  @override
  String get createFlight => 'उड़ान बनाएँ';

  @override
  String get openTable => 'टेबल खोलें';

  @override
  String get memberLeft => 'चले गए';

  @override
  String get you => 'आप';

  @override
  String get passportGroupStamps => 'समूह उड़ान मुहरें';

  @override
  String get passportGroupHint =>
      'दोस्तों के साथ जिस भी शहर में उतरें, उसकी मुहर आपके पासपोर्ट पर लगती है।';

  @override
  String newCityStamp(Object city) {
    return '$city की मुहर आपके पासपोर्ट पर लग गई!';
  }

  @override
  String get statsCalendar => 'पिछले 12 सप्ताह';

  @override
  String get statsHours => 'दिन के किस समय?';

  @override
  String get statsBestDay => 'सबसे अच्छा दिन';

  @override
  String get statsAverage => 'दैनिक औसत';

  @override
  String get statsLess => 'कम';

  @override
  String get statsMore => 'ज़्यादा';

  @override
  String get statsEmptyTitle => 'अभी कोई आँकड़े नहीं';

  @override
  String get statsEmptyBody =>
      'अपना पहला फ़ोकस सत्र पूरा करें, फिर आपकी लकीर, चार्ट और कैलेंडर यहाँ दिखेंगे।';

  @override
  String statsStreakHint(int count) {
    return 'सबसे लंबी लकीर: $count दिन';
  }

  @override
  String get statsKeepGoing => 'आज एक सत्र आपकी लकीर बनाए रखेगा!';

  @override
  String get statsStreakToday => 'आज आपने पढ़ाई की, लकीर जारी है';

  @override
  String statsDayValue(String day, int minutes) {
    return '$day: $minutes मिनट';
  }

  @override
  String statsHourValue(int hour, int minutes) {
    return '$hour:00 · $minutes मिनट';
  }

  @override
  String get introSkip => 'छोड़ें';

  @override
  String get introNext => 'आगे';

  @override
  String get introStart => 'चलिए शुरू करें';

  @override
  String get intro1Title => 'फ़ोकस करें, और आपकी दुनिया बढ़ेगी';

  @override
  String get intro1Body =>
      'हर फ़ोकस सत्र आपकी दुनिया में कुछ जोड़ता है: एक पेड़, एक जानवर, एक इमारत, एक शहर।';

  @override
  String get intro2Title => 'एक प्यारा सा धक्का';

  @override
  String get intro2Body =>
      'बीच में हार मानेंगे तो सिर्फ़ सबसे नया पौधा मुरझाएगा। अगला सत्र पूरा करें और वह फिर जी उठेगा।';

  @override
  String get intro3Title => 'साथ पढ़ें';

  @override
  String get intro3Body =>
      'दोस्तों के साथ एक कैफ़े टेबल या एक उड़ान में, एक साझा टाइमर पर फ़ोकस करें।';

  @override
  String get roomNameTitle => 'अपने कमरे का नाम रखें';

  @override
  String get roomNameHint => 'जैसे पढ़ने का कमरा';

  @override
  String get roomPresetReading => 'पढ़ने का कमरा';

  @override
  String get roomPresetExam => 'परीक्षा की तैयारी';

  @override
  String get roomPresetCode => 'कोडिंग';

  @override
  String get roomPresetLanguage => 'भाषा अभ्यास';

  @override
  String get roomPresetQuiet => 'शांत पढ़ाई';

  @override
  String get roomCreate => 'कमरा खोलें';

  @override
  String get friendsTitle => 'दोस्त';

  @override
  String get friendsEmpty =>
      'अभी कोई दोस्त नहीं। किसी को उनके फ़्रेंड कोड से जोड़ें।';

  @override
  String get addFriend => 'दोस्त जोड़ें';

  @override
  String get myFriendCode => 'आपका फ़्रेंड कोड';

  @override
  String get myFriendCodeBody =>
      'यह कोड किसी दोस्त को भेजें ताकि वे आपको जोड़ सकें।';

  @override
  String get friendCodeHint => 'दोस्त का कोड';

  @override
  String friendAdded(String name) {
    return '$name अब आपके दोस्त हैं 🎉';
  }

  @override
  String get friendNotFound =>
      'यह कोड गलत है, या यह व्यक्ति पहले से आपकी सूची में है।';

  @override
  String get friendOnline => 'ऑनलाइन';

  @override
  String get friendOffline => 'ऑफ़लाइन';

  @override
  String friendInRoom(String room) {
    return 'पढ़ रहे हैं · $room';
  }

  @override
  String get removeFriend => 'दोस्त हटाएँ';

  @override
  String get poke => 'टोकें';

  @override
  String get sendCoffee => 'कॉफ़ी भेजें';

  @override
  String pokeSent(String name) {
    return 'आपने $name को टोका 👉';
  }

  @override
  String pokeWait(String name) {
    return 'थोड़ा रुकिए, आपने अभी $name को टोका है।';
  }

  @override
  String coffeeSent(String name) {
    return '$name को कॉफ़ी भेजी ☕';
  }

  @override
  String eventPoke(String name) {
    return '$name ने आपको टोका 👉';
  }

  @override
  String eventCoffee(String name) {
    return '$name ने आपको कॉफ़ी भेजी ☕';
  }

  @override
  String eventJoinedRoom(String name, String room) {
    return '$name \"$room\" में आए';
  }

  @override
  String eventFriendAdded(String name) {
    return 'आप और $name अब दोस्त हैं';
  }

  @override
  String eventMyPoke(String name) {
    return 'आपने $name को टोका';
  }

  @override
  String eventMyCoffee(String name) {
    return 'आपने $name को कॉफ़ी भेजी';
  }

  @override
  String get activityTitle => 'गतिविधि';

  @override
  String get activityEmpty => 'अभी कुछ नहीं। किसी दोस्त को टोकें?';

  @override
  String get pokeBack => 'वापस टोकें';

  @override
  String get justNow => 'अभी-अभी';

  @override
  String minutesAgo(int minutes) {
    return '$minutes मिनट पहले';
  }

  @override
  String hoursAgo(int hours) {
    return '$hours घंटे पहले';
  }

  @override
  String get roomSoundOn => 'माहौल की आवाज़ चालू करें';

  @override
  String get roomSoundOff => 'माहौल की आवाज़ बंद करें';

  @override
  String seatsSummary(int count) {
    return '$count पढ़ रहे हैं';
  }

  @override
  String get colorTheme => 'रंग थीम';

  @override
  String get paletteSage => 'सेज';

  @override
  String get paletteLavender => 'लैवेंडर';

  @override
  String get paletteOcean => 'सागर';

  @override
  String get paletteRose => 'गुलाब';

  @override
  String get paletteAmber => 'अंबर';

  @override
  String get myCharacter => 'मेरा किरदार';

  @override
  String get editCharacter => 'अपना किरदार बदलें';

  @override
  String get editCharacterBody =>
      'बाल, कपड़े और एक्सेसरीज़ चुनें; कैफ़े और विमान में आप ऐसे ही दिखेंगे।';

  @override
  String get characterRandom => 'मुझे चौंकाओ';

  @override
  String get tabSkin => 'त्वचा';

  @override
  String get tabHair => 'बाल';

  @override
  String get tabClothes => 'कपड़े';

  @override
  String get tabAccessories => 'एक्सेसरीज़';

  @override
  String get skinTone => 'त्वचा का रंग';

  @override
  String get hairStyle => 'हेयरस्टाइल';

  @override
  String get hairColor => 'बालों का रंग';

  @override
  String get topColor => 'टॉप';

  @override
  String get legsColor => 'पैंट';

  @override
  String get headItem => 'सिर पर';

  @override
  String get faceItem => 'चेहरे पर';

  @override
  String get accessoryColor => 'एक्सेसरी का रंग';

  @override
  String get optionNone => 'कोई नहीं';

  @override
  String get hairShort => 'छोटे';

  @override
  String get hairLong => 'लंबे';

  @override
  String get hairBun => 'जूड़ा';

  @override
  String get hairCurly => 'घुँघराले';

  @override
  String get hairBob => 'बॉब';

  @override
  String get hairPonytail => 'पोनीटेल';

  @override
  String get hairNone => 'गंजा';

  @override
  String get itemCap => 'टोपी';

  @override
  String get itemBeanie => 'ऊनी टोपी';

  @override
  String get itemHeadphones => 'हेडफ़ोन';

  @override
  String get itemBow => 'बो';

  @override
  String get itemGlasses => 'चश्मा';

  @override
  String get itemSunglasses => 'धूप का चश्मा';

  @override
  String get itemBeard => 'दाढ़ी';

  @override
  String get focusSoundTitle => 'फ़ोकस ध्वनि';

  @override
  String get focusSoundWorld => 'दुनिया की अपनी ध्वनि';

  @override
  String get soundOff => 'बंद';

  @override
  String get soundNature => 'प्रकृति और शोर';

  @override
  String get soundMusic => 'संगीत';

  @override
  String get soundRain => 'बारिश';

  @override
  String get soundForest => 'जंगल';

  @override
  String get soundOcean => 'समुद्र की लहरें';

  @override
  String get soundFire => 'अलाव';

  @override
  String get soundSpace => 'अंतरिक्ष';

  @override
  String get soundBrown => 'ब्राउन नॉइज़';

  @override
  String get soundCafe => 'कैफ़े';

  @override
  String get soundCabin => 'विमान केबिन';

  @override
  String get soundPiano => 'शांत पियानो';

  @override
  String get soundPad => 'एम्बिएंट';

  @override
  String get showWorld => 'मेरी दुनिया दिखाएँ';

  @override
  String get backToFocus => 'फ़ोकस पर लौटें';

  @override
  String get settingsFocusMode => 'फ़ोकस मोड';

  @override
  String get focusFullscreen => 'फ़ुल-स्क्रीन फ़ोकस';

  @override
  String get focusFullscreenBody =>
      'सत्र टाइमर और बढ़ती चीज़ के साथ फ़ुल स्क्रीन में खुलते हैं';

  @override
  String get strictMode => 'सख़्त मोड';

  @override
  String get strictModeBody =>
      'फ़ोकस के दौरान ऐप छोड़ने से सत्र खत्म हो जाता है';

  @override
  String get strictGrace => 'ऐप से बाहर की अनुमत अवधि';

  @override
  String strictGraceValue(int seconds) {
    return '$seconds से.';
  }

  @override
  String get strictFailedTitle => 'सत्र समाप्त';

  @override
  String get strictFailedBody =>
      'आपने सख़्त मोड में ऐप छोड़ा, इसलिए यह सत्र नहीं गिना गया। आपकी सबसे नई चीज़ थोड़ी घिस गई।';

  @override
  String get strictNotifTitle => 'Focus: Study Mate पर लौटिए!';

  @override
  String strictNotifBody(int seconds) {
    return 'सख़्त मोड चालू है: $seconds सेकंड में लौटें वरना सत्र खत्म हो जाएगा।';
  }

  @override
  String get strictLocked => 'सत्र खत्म होने तक ऐप से बाहर जाना बंद है।';

  @override
  String get inviteFriend => 'दोस्त को आमंत्रित करें';

  @override
  String inviteMessage(String code) {
    return 'चलो Focus: Study Mate पर साथ पढ़ें! मेरे कोड से मुझे जोड़ो: $code';
  }

  @override
  String get messageFriend => 'संदेश';

  @override
  String get chatHint => 'संदेश लिखें…';

  @override
  String get chatSend => 'भेजें';

  @override
  String chatEmpty(String name) {
    return '$name को हाय कहें 👋';
  }

  @override
  String eventMessage(String name) {
    return '$name ने आपको संदेश भेजा 💬';
  }

  @override
  String get quick1 => 'चलो पढ़ें! 📚';

  @override
  String get quick2 => 'क्या पढ़ रहे हो?';

  @override
  String get quick3 => 'ब्रेक? ☕';

  @override
  String get quick4 => 'तुम कर लोगे! 💪';

  @override
  String get reply1 => 'हाँ, मैं तैयार हूँ! 📚';

  @override
  String get reply2 => 'अभी गणित, लगभग हो गया।';

  @override
  String get reply3 => 'धन्यवाद, तुम भी! 💪';

  @override
  String get reply4 => 'इस सत्र के बाद कॉफ़ी? ☕';

  @override
  String get parachuteBye => 'ज़मीन पर मिलते हैं! 🪂';

  @override
  String get parachuteCost =>
      'फ़ोकस अधूरा रहा: आपकी सबसे नई चीज़ थोड़ी घिस गई 🥀';

  @override
  String get visitWorld => 'दुनिया देखें';

  @override
  String get leaveHeart => 'दिल छोड़ें';

  @override
  String get heartSent => 'दिल भेज दिया! ❤️';

  @override
  String get leaderboard => 'रैंकिंग';

  @override
  String get rankWeek => 'इस हफ़्ते';

  @override
  String get rankMonth => 'इस महीने';

  @override
  String get rankAll => 'अब तक';

  @override
  String playerLevel(int level) {
    return 'लेवल $level';
  }

  @override
  String levelToNext(int minutes) {
    return 'अगले लेवल तक $minutes मिनट';
  }

  @override
  String get rankYou => 'तुम';

  @override
  String rankPlace(int place) {
    return 'तुम $placeवें स्थान पर हो';
  }

  @override
  String rankBehind(int minutes, String name) {
    return '$name से आगे निकलने को $minutes मिनट';
  }

  @override
  String get rankLeading => 'तुम सबसे आगे हो! ऐसे ही चलते रहो 🏆';

  @override
  String get weeklyChampion => 'पिछले हफ़्ते के चैंपियन तुम थे! 🏆';

  @override
  String weeklyPodium(int place) {
    return 'पिछले हफ़्ते तुम $placeवें स्थान पर रहे! 🎉';
  }

  @override
  String get weeklyRecap => 'नया हफ़्ता शुरू हो गया';

  @override
  String weeklyMinutes(int minutes) {
    return 'पिछले हफ़्ते तुमने $minutes मिनट फ़ोकस किया।';
  }

  @override
  String weeklyPrize(int coins) {
    return '+$coins 🪙 इनाम';
  }

  @override
  String get weeklyGo => 'इस हफ़्ते भी दिखा दो 💪';

  @override
  String get weeklyNice => 'बढ़िया!';

  @override
  String overtaken(String name) {
    return '$name तुमसे आगे निकल गया! वापस पाने के लिए फ़ोकस शुरू करो 🔥';
  }

  @override
  String heldNotices(int count) {
    return 'फ़ोकस के दौरान $count सूचनाएँ आईं';
  }

  @override
  String get seeAll => 'देखें';

  @override
  String get greetingLondon => 'Hello';

  @override
  String get factLondon =>
      'बिग बेन असल में घंटाघर के अंदर लगी बड़ी घंटी का नाम है।';

  @override
  String get greetingMoscow => 'Privet';

  @override
  String get factMoscow =>
      'सेंट बेसिल कैथेड्रल में नौ चैपल हैं, हर एक पर अपना गुंबद है।';

  @override
  String get greetingDubai => 'Marhaba';

  @override
  String get factDubai =>
      'बुर्ज ख़लीफ़ा 828 मीटर के साथ दुनिया की सबसे ऊँची इमारत है।';

  @override
  String get greetingAgra => 'Namaste';

  @override
  String get factAgra =>
      'ताज महल का सफ़ेद संगमरमर सुबह से शाम तक रंग बदलता हुआ लगता है।';

  @override
  String get greetingBeijing => 'Nǐ hǎo';

  @override
  String get factBeijing => 'स्वर्ग का मंदिर एक भी कील के बिना बनाया गया था।';

  @override
  String get greetingCapeTown => 'Howzit';

  @override
  String get factCapeTown =>
      'टेबल माउंटेन धरती के सबसे पुराने पहाड़ों में से एक है।';

  @override
  String get greetingAntarctica => 'Brrr!';

  @override
  String get factAntarctica => 'धरती के लगभग 70% मीठे पानी अंटार्कटिका में है।';

  @override
  String get greetingMachuPicchu => 'Hola';

  @override
  String get factMachuPicchu =>
      'माचू पिच्चू को इंका लोगों ने बिना गारे के बनाया था।';

  @override
  String get greetingMexico => '¡Hola!';

  @override
  String get factMexico =>
      'विषुव के दिन चिचेन इत्ज़ा की सीढ़ियों पर छाया का एक साँप उतरता है।';

  @override
  String get greetingSanFrancisco => 'Hey there';

  @override
  String get factSanFrancisco =>
      'गोल्डन गेट ब्रिज को \"इंटरनेशनल ऑरेंज\" नाम के रंग से रंगा गया है।';

  @override
  String get stampAntarctica => 'अंटार्कटिका';

  @override
  String get stampAntarcticaHow => 'अंटार्कटिका में पढ़ाई करो।';

  @override
  String friendFocusing(int minutes) {
    return 'फ़ोकस में · आज $minutes मिनट';
  }

  @override
  String friendOnlineToday(int minutes) {
    return 'ऑनलाइन · आज $minutes मिनट';
  }

  @override
  String get socialSignInTitle => 'दोस्तों के साथ पढ़ाई करो';

  @override
  String get socialSignInBody =>
      'दोस्त जोड़ने, उन्हें पोक करने और यह देखने के लिए कि कौन फ़ोकस कर रहा है, साइन इन करो। बाकी ऐप बिना खाते के चलता है।';

  @override
  String get signInWithApple => 'Apple से साइन इन करें';

  @override
  String get signInFailed => 'साइन इन नहीं हो सका। फिर से कोशिश करो।';

  @override
  String get nicknameTitle => 'दोस्त तुम्हें किस नाम से देखें?';

  @override
  String get nicknameHint => 'उपनाम';

  @override
  String get nicknameSave => 'सेव करें';

  @override
  String get accountMenu => 'खाता';

  @override
  String get signOut => 'साइन आउट';

  @override
  String get deleteAccount => 'खाता हटाएँ';

  @override
  String get deleteAccountBody =>
      'तुम्हारा खाता, दोस्तों की सूची और तुमने जो कुछ भी भेजा, वह हमेशा के लिए हट जाएगा। तुम्हारा बगीचा और आँकड़े इसी फ़ोन पर रहेंगे।';

  @override
  String get deleteAccountDone => 'तुम्हारा खाता हटा दिया गया।';

  @override
  String get actionFailed => 'कुछ गलत हो गया। फिर से कोशिश करो।';

  @override
  String get blockFriend => 'ब्लॉक करें';

  @override
  String get blockFriendBody =>
      'उन्हें हटा दिया जाएगा और वे तुम्हें फिर से जोड़ या कुछ भेज नहीं पाएँगे।';

  @override
  String get reportFriend => 'रिपोर्ट करें';

  @override
  String get reportSent => 'धन्यवाद, हम इसे देखेंगे।';

  @override
  String get renovate => 'सजाओ';

  @override
  String get renovatePick => 'जिसे हटाना है उसे छुओ';

  @override
  String renovatePlace(String name) {
    return 'अब $name की नई जगह छुओ';
  }

  @override
  String get renovateCantGo => 'यह वहाँ नहीं जा सकता';

  @override
  String get renovateUnlockFirst => 'पहले इसे अनलॉक करो';

  @override
  String get renovateDone => 'हो गया';

  @override
  String get renovateReset => 'रीसेट';

  @override
  String get deskLaptop => 'लैपटॉप';

  @override
  String get deskNotebook => 'कॉपी';

  @override
  String get deskTablet => 'टैबलेट';

  @override
  String get deskBook => 'किताब';

  @override
  String get pickSeat => 'बैठने के लिए खाली कुर्सी छुओ';

  @override
  String get greetingMecca => 'अस्सलाम अलैकुम';

  @override
  String get factMecca =>
      'हर साल लाखों हाजी मस्जिद अल-हराम के बीच स्थित काबा की परिक्रमा करते हैं।';

  @override
  String get charDone => 'हो गया';

  @override
  String get charCancel => 'रद्द करें';

  @override
  String get customColor => 'कोई भी रंग';

  @override
  String get outfitStyle => 'पहनावा';

  @override
  String get hairSpiky => 'कांटेदार';

  @override
  String get hairBraids => 'चोटियाँ';

  @override
  String get hairAfro => 'एफ्रो';

  @override
  String get hairMohawk => 'मोहॉक';

  @override
  String get hairWavy => 'लहरदार';

  @override
  String get itemBeret => 'बेरे टोपी';

  @override
  String get itemBandana => 'बंदाना';

  @override
  String get itemFlower => 'फूल';

  @override
  String get itemCrown => 'मुकुट';

  @override
  String get itemRoundGlasses => 'गोल चश्मा';

  @override
  String get itemMustache => 'मूँछ';

  @override
  String get itemEarrings => 'झुमके';

  @override
  String get itemFreckles => 'झाइयाँ';

  @override
  String get outfitHoodie => 'हुडी';

  @override
  String get outfitCollar => 'शर्ट';

  @override
  String get outfitJacket => 'जैकेट';

  @override
  String get outfitTie => 'टाई';

  @override
  String get outfitScarf => 'स्कार्फ़';

  @override
  String get townBuild => 'बनाएँ';

  @override
  String get townHintPick => 'कुछ चुनें, फिर किसी खाने पर टैप करें';

  @override
  String townHintPlace(Object name) {
    return '$name कहाँ रखें, टैप करें';
  }

  @override
  String get townHintPaint => 'रंगने के लिए टैप करें, हटाने के लिए फिर से';

  @override
  String get townHintSelected => 'घुमाएँ, हटाएँ या नए खाने पर टैप करके ले जाएँ';

  @override
  String get townTabBuildings => 'इमारतें';

  @override
  String get townTabDecor => 'प्रकृति';

  @override
  String get townTabGround => 'ज़मीन';

  @override
  String get townRoad => 'सड़क';

  @override
  String get townWater => 'तालाब';

  @override
  String get townErase => 'मिटाएँ';

  @override
  String get townTurn => 'घुमाएँ';

  @override
  String get townRemove => 'हटाएँ';

  @override
  String get townOnMap => 'नक्शे पर';

  @override
  String get townToPlace => 'रखें';

  @override
  String openWithCoins(Object coins) {
    return 'खोलने के लिए चुनें: $coins सिक्के';
  }

  @override
  String get decorTree => 'पेड़';

  @override
  String get decorPine => 'चीड़';

  @override
  String get decorFlowers => 'फूल';

  @override
  String get decorFence => 'बाड़';

  @override
  String get decorRock => 'चट्टान';

  @override
  String get decorKennel => 'कुत्ता-घर';

  @override
  String get decorDock => 'घाट';

  @override
  String get editWorld => 'मेरी दुनिया संपादित करें';

  @override
  String get openRoom => 'रूम खोलें';

  @override
  String get openRoomBody => 'दोस्तों के साथ एक ही समय पर ध्यान लगाएँ';

  @override
  String get liveNow => 'अभी';

  @override
  String get openRooms => 'खुले रूम';

  @override
  String get noOpenRooms => 'अभी कोई रूम खुला नहीं है। पहली मेज़ आप खोलें!';

  @override
  String get sitNext => 'साथ बैठें';

  @override
  String roomPeople(Object count) {
    return '$count लोग';
  }

  @override
  String get inviteEmptyTitle => 'साथ में बेहतर';

  @override
  String get inviteEmptyBody => 'किसी दोस्त को बुलाएँ और एक ही मेज़ पर पढ़ें।';

  @override
  String get weeklyGoalTitle => 'साप्ताहिक समूह लक्ष्य';

  @override
  String weeklyGoalBody(Object done, Object goal) {
    return 'साथ में $done / $goal घंटे';
  }

  @override
  String weeklyGoalDone(Object coins) {
    return 'लक्ष्य पूरा! +$coins 🪙';
  }

  @override
  String get shareRoom => 'शेयर करें';

  @override
  String shareRoomMessage(Object code) {
    return 'Focus: Study Mate पर मेरी मेज़ पर आओ! कोड: $code';
  }

  @override
  String togetherBonus(Object coins) {
    return '+$coins 🪙 साथ बोनस';
  }

  @override
  String get togetherBonusHint => 'दोस्त के साथ पूरे सत्र +25% सिक्के देते हैं';

  @override
  String jointStreak(Object count) {
    return 'साथ में $count दिन की लय';
  }

  @override
  String get settingsAbout => 'परिचय';

  @override
  String get privacyPolicy => 'गोपनीयता नीति';

  @override
  String get adPrivacy => 'विज्ञापन गोपनीयता विकल्प';

  @override
  String get supportPage => 'सहायता';

  @override
  String get roomSignInTitle => 'साथ पढ़ने के लिए साइन इन करें';

  @override
  String get roomSignInBody =>
      'दोस्तों के साथ एक ही कमरे में पढ़ने के लिए साइन इन करें। या बिना खाते के, सिर्फ़ नाम के साथ मेहमान बनकर जुड़ें।';

  @override
  String get roomNeedsNickname => 'पहले साथ टैब में अपना उपनाम चुनें।';

  @override
  String get signInWithGoogle => 'Google से साइन इन करें';

  @override
  String get orGuest => 'या बिना खाते के जुड़ें';

  @override
  String get guestNameHint => 'कमरे में आपका नाम';

  @override
  String get continueAsGuest => 'मेहमान के रूप में जारी रखें';

  @override
  String get faceMood => 'चेहरे का भाव';

  @override
  String get moodSmile => 'मुस्कान';

  @override
  String get moodGrin => 'हँसी';

  @override
  String get moodWink => 'आँख मारना';

  @override
  String get moodSurprised => 'हैरान';

  @override
  String get moodSleepy => 'उनींदा';

  @override
  String get moodCalm => 'शांत';

  @override
  String get widgetPaused => 'रुका हुआ';

  @override
  String get widgetIdle => 'ध्यान लगाने के लिए तैयार?';

  @override
  String widgetStreak(int n) {
    return '$n दिन की लय';
  }

  @override
  String get watchToUnlock => 'अनलॉक करने के लिए वीडियो देखें';

  @override
  String get adNotReady =>
      'वीडियो अभी तैयार नहीं है। थोड़ी देर में फिर कोशिश करें।';

  @override
  String get coinAdTitle => 'मुफ़्त सिक्के';

  @override
  String coinAdBody(int coins) {
    return 'एक छोटा वीडियो देखें और $coins सिक्के पाएं। यह हर 3 घंटे में एक बार कर सकते हैं।';
  }

  @override
  String get coinAdWatch => 'वीडियो देखें';

  @override
  String coinAdDone(int coins) {
    return '+$coins सिक्के!';
  }

  @override
  String get nameNotAllowed => 'यह नाम अनुमत नहीं है। कृपया कोई और नाम चुनें।';

  @override
  String get termsOfUse => 'उपयोग की शर्तें';

  @override
  String get signInAgree =>
      'जारी रखकर आप उपयोग की शर्तों और गोपनीयता नीति से सहमत होते हैं।';

  @override
  String get soundCredits => 'ध्वनि स्रोत';

  @override
  String get soundCreditsNote =>
      'फ़ोकस ध्वनियों में इस्तेमाल रिकॉर्डिंग, ऐप के लिए काटी और लूप की गईं। स्रोत खोलने के लिए टैप करें।';
}
