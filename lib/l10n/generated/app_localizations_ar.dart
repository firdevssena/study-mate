// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'Focus: Study Mate';

  @override
  String get tabFocus => 'التركيز';

  @override
  String get tabWorld => 'عالمي';

  @override
  String get tabStats => 'الإحصاءات';

  @override
  String get tabSettings => 'الإعدادات';

  @override
  String get phaseFocus => 'تركيز';

  @override
  String get phaseShortBreak => 'استراحة قصيرة';

  @override
  String get phaseLongBreak => 'استراحة طويلة';

  @override
  String get start => 'ابدأ';

  @override
  String get pause => 'إيقاف مؤقت';

  @override
  String get resume => 'استئناف';

  @override
  String get giveUp => 'استسلام';

  @override
  String get skipBreak => 'تخطَّ الاستراحة';

  @override
  String pausesLeft(int count) {
    return 'تبقّى $count إيقافات مؤقتة';
  }

  @override
  String get noPausesLeft => 'لا إيقافات متبقية، أنت قادر على ذلك!';

  @override
  String pausedHint(int minutes) {
    return 'متوقف مؤقتًا. عُد خلال $minutes دقيقة وإلا سيذبل أحدث شيء في عالمك.';
  }

  @override
  String growing(String name) {
    return 'ينمو الآن: $name';
  }

  @override
  String get giveUpTitle => 'هل تريد التخلي عن هذه الجلسة؟';

  @override
  String get giveUpBody =>
      'سيذبل أحدث شيء في عالمك قليلًا. جلسة مكتملة واحدة تعيده.';

  @override
  String get giveUpGraceBody => 'لقد بدأت للتو، لن يذبل شيء.';

  @override
  String get keepGoing => 'واصل';

  @override
  String get giveUpConfirm => 'استسلام';

  @override
  String get sessionDoneTitle => 'اكتملت الجلسة!';

  @override
  String rewardMinutes(int minutes) {
    return '+$minutes دقيقة دراسة';
  }

  @override
  String rewardCoins(int coins) {
    return '+$coins عملة';
  }

  @override
  String newLevelUnlocked(String name) {
    return 'تم فتح جديد: $name';
  }

  @override
  String get revived => 'كل ما ذبل عاد نضرًا ✨';

  @override
  String get wiltedTitle => 'تضرّرت أحدث إضافة لك قليلًا';

  @override
  String get notWiltedTitle => 'انتهت الجلسة';

  @override
  String get pauseTooLongTitle => 'كان الإيقاف المؤقت طويلًا جدًا';

  @override
  String get breakDoneTitle => 'انتهت الاستراحة';

  @override
  String get breakDoneBody => 'هل أنت مستعد لجلسة تركيز أخرى؟';

  @override
  String get startBreak => 'ابدأ الاستراحة';

  @override
  String get startFocus => 'ابدأ التركيز';

  @override
  String get ok => 'حسنًا';

  @override
  String get notifFocusTitle => 'اكتملت جلسة التركيز 🎉';

  @override
  String get notifFocusBody => 'اكتملت الجلسة ونما عالمك. حان وقت الاستراحة!';

  @override
  String get notifBreakTitle => 'انتهت الاستراحة';

  @override
  String get notifBreakBody => 'لنزرع شيئًا جديدًا.';

  @override
  String get motivationDone0 => 'عمل رائع، خطوة أقرب! 🌟';

  @override
  String get motivationDone1 => 'عالمك يشكرك 🌍';

  @override
  String get motivationDone2 => 'التركيز يليق بك ✨';

  @override
  String get motivationDone3 => 'جلسات صغيرة، أحلام كبيرة 💪';

  @override
  String get motivationDone4 => 'لقد حضرت، وهذا ما يهم 💛';

  @override
  String get motivationWilt0 => 'كنت في منتصف الطريق 💫 جلسة أخرى؟';

  @override
  String get motivationWilt1 =>
      'الجميع يحتاج إلى استراحة. عُد عندما تكون مستعدًا 💛';

  @override
  String get motivationWilt2 => 'لا تقلق، ستتألق من جديد مع الجلسة القادمة 🌸';

  @override
  String get motivationWilt3 => 'ستشكرك نفسك غدًا لأنك حاولت مجددًا اليوم ✨';

  @override
  String get motivationWilt4 =>
      'الخطوات الصغيرة تُحتسب أيضًا. لنجرب جلسة أقصر؟ 🐢';

  @override
  String get chooseThemeTitle => 'اختر عالمك';

  @override
  String get chooseThemeBody =>
      'ماذا تحب أن تُنمّي أثناء الدراسة؟ يمكنك التغيير في أي وقت.';

  @override
  String get continueBtn => 'متابعة';

  @override
  String coins(int coins) {
    return '$coins عملة';
  }

  @override
  String themeMinutes(int minutes) {
    return '$minutes دقيقة في هذا العالم';
  }

  @override
  String get changeTheme => 'تغيير العالم';

  @override
  String get levels => 'المستويات';

  @override
  String get myCollection => 'مجموعتي';

  @override
  String get emptyCollection => 'أكمل جلسة تركيز لتُنمّي أول قطعة!';

  @override
  String unlockWithTime(int minutes) {
    return 'يُفتح عند $minutes دقيقة';
  }

  @override
  String buyFor(int price) {
    return '$price 🪙';
  }

  @override
  String get selected => 'محدد';

  @override
  String get select => 'اختيار';

  @override
  String get notEnoughCoins => 'لا تكفي عملاتك بعد، واصل الدراسة!';

  @override
  String unlocked(String name) {
    return 'تم الفتح: $name';
  }

  @override
  String get statsToday => 'اليوم';

  @override
  String get statsWeek => 'هذا الأسبوع';

  @override
  String get statsTotal => 'الإجمالي';

  @override
  String get statsStreak => 'سلسلة الأيام';

  @override
  String get statsLongest => 'أفضل سلسلة';

  @override
  String get statsSessions => 'الجلسات';

  @override
  String minutesShort(int minutes) {
    return '$minutes د';
  }

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get last7Days => 'آخر 7 أيام';

  @override
  String get settingsTimer => 'المؤقت';

  @override
  String get focusMinutes => 'مدة التركيز';

  @override
  String get shortBreakMinutes => 'استراحة قصيرة';

  @override
  String get longBreakMinutes => 'استراحة طويلة';

  @override
  String get longBreakEvery => 'استراحة طويلة بعد';

  @override
  String sessionsCount(int count) {
    return '$count جلسات';
  }

  @override
  String get settingsAppearance => 'المظهر';

  @override
  String get themeSystem => 'النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get languageSystem => 'لغة الجهاز';

  @override
  String get settingsAppliesNext => 'تُطبَّق تغييرات المؤقت في الجلسة التالية.';

  @override
  String get loading => 'جارٍ التحميل…';

  @override
  String get errorGeneric => 'حدث خطأ ما. يُرجى المحاولة مرة أخرى.';

  @override
  String semanticTimer(int minutes, int seconds) {
    return 'تبقّى $minutes دقيقة و$seconds ثانية';
  }

  @override
  String get studyInThisWorld => 'ادرس في هذا العالم';

  @override
  String get currentWorld => 'أنت هنا';

  @override
  String get lockedDuringSession => 'لا يمكن تغيير هذا أثناء الجلسة.';

  @override
  String get buildThis => 'ابنِ هذا';

  @override
  String get buildingNext => 'التالي في البناء';

  @override
  String get underConstruction => 'قيد الإنشاء';

  @override
  String builtTimes(int count) {
    return 'بُني $count مرات';
  }

  @override
  String get notBuiltYet => 'لم يُبنَ بعد. ابنه بجلسة تركيز!';

  @override
  String openedOn(String date) {
    return 'افتُتح: $date';
  }

  @override
  String minutesOnBuilding(int minutes) {
    return 'درست $minutes دقيقة على هذا';
  }

  @override
  String get wiltedBuilding => 'متهالك قليلًا. الجلسة القادمة تُصلحه.';

  @override
  String lockedNeeds(int minutes, int price) {
    return 'يُفتح بعد $minutes دقيقة أو مقابل $price عملة';
  }

  @override
  String get reduceMotion => 'تقليل الحركة';

  @override
  String get reduceMotionBody => 'يوقف رسوم العالم المتحركة';

  @override
  String worldSceneLabel(String name, int built, int total) {
    return '$name: $built من $total مكتسبة';
  }

  @override
  String get tapThemeToChange => 'اضغط لتغيير العالم';

  @override
  String get ambientSound => 'صوت محيطي';

  @override
  String get ambientSoundBody => 'طنين خافت في الفضاء، وفقاعات وماء تحت البحر';

  @override
  String themeRetired(String name, String next) {
    return 'تم إيقاف عالم «$name». نقلناك إلى $next؛ عملاتك ودقائقك في أمان.';
  }

  @override
  String get panelExpand => 'توسيع اللوحة';

  @override
  String get panelCollapse => 'تصغير اللوحة';

  @override
  String get realSeasons => 'فصول حقيقية';

  @override
  String get realSeasonsBody => 'يتبع البستان فصل السنة في التقويم';

  @override
  String plantedOn(String date) {
    return 'زُرعت: $date';
  }

  @override
  String treesOf(int count) {
    return '$count أشجار من هذه الفاكهة';
  }

  @override
  String get zoneOpened => 'افتُتحت منطقة جديدة!';

  @override
  String get greetingIstanbul => 'Merhaba';

  @override
  String get factIstanbul =>
      'إسطنبول هي المدينة الكبرى الوحيدة الممتدة على قارتين.';

  @override
  String get greetingParis => 'Bonjour';

  @override
  String get factParis => 'يزداد طول برج إيفل نحو 15 سم في حر الصيف.';

  @override
  String get greetingRome => 'Ciao';

  @override
  String get factRome => 'تُرمى عملات بآلاف اليوروهات في نافورة تريفي كل يوم.';

  @override
  String get greetingTokyo => 'Konnichiwa';

  @override
  String get factTokyo => 'طوكيو هي أكثر المناطق الحضرية سكانًا في العالم.';

  @override
  String get greetingCairo => 'مرحبا';

  @override
  String get factCairo =>
      'أهرامات الجيزة هي الأعجوبة الوحيدة من عجائب العالم القديم التي ما زالت قائمة.';

  @override
  String get greetingNewYork => 'Hello';

  @override
  String get factNewYork => 'يُتحدَّث في نيويورك أكثر من 800 لغة.';

  @override
  String get greetingRio => 'Olá';

  @override
  String get factRio => 'اكتمل تمثال المسيح الفادي عام 1931.';

  @override
  String get greetingSydney => 'G\'day';

  @override
  String get factSydney => 'سقف دار الأوبرا مغطى بأكثر من مليون بلاطة.';

  @override
  String get passport => 'جواز السفر';

  @override
  String get passportHint => 'كل جلسة تطير إلى مدينة وتضيف ختمًا.';

  @override
  String localTime(String time) {
    return 'التوقيت المحلي $time';
  }

  @override
  String visitedOn(String date) {
    return 'تمت الزيارة: $date';
  }

  @override
  String minutesInCity(int minutes) {
    return 'درست هنا $minutes دقيقة';
  }

  @override
  String get notVisitedYet => 'لم تُزَر بعد';

  @override
  String get backToMap => 'العودة إلى الخريطة';

  @override
  String flyingTo(String name) {
    return 'متجه إلى: $name';
  }

  @override
  String get mapPacific => 'المحيط الهادئ';

  @override
  String get mapAtlantic => 'المحيط الأطلسي';

  @override
  String get mapIndian => 'المحيط الهندي';

  @override
  String get mapArctic => 'المحيط المتجمد الشمالي';

  @override
  String get mapSouthern => 'المحيط الجنوبي';

  @override
  String get mapNorthAmerica => 'أمريكا الشمالية';

  @override
  String get mapSouthAmerica => 'أمريكا الجنوبية';

  @override
  String get mapEurope => 'أوروبا';

  @override
  String get mapAfrica => 'أفريقيا';

  @override
  String get mapAsia => 'آسيا';

  @override
  String get mapOceania => 'أوقيانوسيا';

  @override
  String get mapAntarctica => 'القارة القطبية الجنوبية';

  @override
  String get passportCityStamps => 'أختام المدن';

  @override
  String get passportSpecialStamps => 'أختام خاصة';

  @override
  String get passportSpecialHint =>
      'تُكتسب بطريقة سفرك. اضغط على أحدها لترى الطريقة.';

  @override
  String get stampLocked => 'لم يُكتسب بعد';

  @override
  String stampEarnedOn(String date) {
    return 'اكتُسب في $date';
  }

  @override
  String newSpecialStamp(String name) {
    return 'ختم خاص جديد: $name';
  }

  @override
  String get statFlights => 'الرحلات';

  @override
  String get statDistance => 'المسافة';

  @override
  String get statCities => 'المدن';

  @override
  String get statContinents => 'القارات';

  @override
  String kmShort(String km) {
    return '$km كم';
  }

  @override
  String get stampFirstFlight => 'الرحلة الأولى';

  @override
  String get stampFirstFlightHow => 'سافر إلى مدينة جديدة لأول مرة.';

  @override
  String get stampEurope => 'أوروبا';

  @override
  String get stampEuropeHow => 'ادرس في مدينة أوروبية.';

  @override
  String get stampAsia => 'آسيا';

  @override
  String get stampAsiaHow => 'ادرس في مدينة آسيوية.';

  @override
  String get stampAfrica => 'أفريقيا';

  @override
  String get stampAfricaHow => 'ادرس في مدينة أفريقية.';

  @override
  String get stampNorthAmerica => 'أمريكا الشمالية';

  @override
  String get stampNorthAmericaHow => 'ادرس في مدينة في أمريكا الشمالية.';

  @override
  String get stampSouthAmerica => 'أمريكا الجنوبية';

  @override
  String get stampSouthAmericaHow => 'ادرس في مدينة في أمريكا الجنوبية.';

  @override
  String get stampOceania => 'أوقيانوسيا';

  @override
  String get stampOceaniaHow => 'ادرس في مدينة في أوقيانوسيا.';

  @override
  String get stampEquator => 'عبور خط الاستواء';

  @override
  String get stampEquatorHow => 'سافر من نصف الكرة الأرضية إلى النصف الآخر.';

  @override
  String get stampLongHaul => 'رحلة طويلة';

  @override
  String get stampLongHaulHow => 'قم برحلة واحدة لمسافة 8000 كم أو أكثر.';

  @override
  String get stampNightLanding => 'هبوط ليلي';

  @override
  String get stampNightLandingHow =>
      'اهبط في مدينة عندما يكون الوقت ليلًا فيها.';

  @override
  String get stampHomecoming => 'العودة إلى الوطن';

  @override
  String get stampHomecomingHow => 'عُد إلى إسطنبول بعد رحلة.';

  @override
  String get stampExplorer => 'مستكشف';

  @override
  String get stampExplorerHow => 'سافر 10000 كم إجمالًا.';

  @override
  String get stampAroundTheWorld => 'حول العالم';

  @override
  String get stampAroundTheWorldHow =>
      'سافر 40075 كم إجمالًا، دورة كاملة حول خط الاستواء.';

  @override
  String get stampFrequentFlyer => 'مسافر دائم';

  @override
  String get stampFrequentFlyerHow => 'قم بـ 10 رحلات.';

  @override
  String get stampGoldFlyer => 'مسافر ذهبي';

  @override
  String get stampGoldFlyerHow => 'قم بـ 25 رحلة.';

  @override
  String get stampWorldTour => 'اكتملت الجولة العالمية';

  @override
  String get stampWorldTourHow => 'زُر كل مدن الجولة.';

  @override
  String get tabTogether => 'معًا';

  @override
  String get togetherTitle => 'ادرسوا معًا';

  @override
  String get togetherSubtitle =>
      'ركّز في الوقت نفسه مع أصدقائك. لا تُفتح الغرف إلا برمز دعوة.';

  @override
  String get cafeCardTitle => 'الدراسة في المقهى';

  @override
  String get cafeCardBody => 'أنت تحدد مدة التركيز والاستراحة وعدد الجولات';

  @override
  String get roomRounds => 'الجولات';

  @override
  String get flightCardTitle => 'سافروا معًا';

  @override
  String get flightCardBody => 'اختر مسارًا وحلّقوا معًا';

  @override
  String get joinWithCode => 'انضم برمز دعوة';

  @override
  String get codeHint => 'مثال: K7P2QM';

  @override
  String get join => 'انضمام';

  @override
  String get codeNotFound => 'لا توجد غرفة مفتوحة بهذا الرمز، أو أنها ممتلئة.';

  @override
  String get demoNote =>
      'معاينة: الآخرون أصدقاء تجريبيون حاليًا. ستأتي الغرف الحقيقية مع الحسابات.';

  @override
  String get myTable => 'طاولتي';

  @override
  String get inviteCode => 'رمز الدعوة';

  @override
  String get codeCopied => 'تم نسخ الرمز';

  @override
  String get startTogether => 'الجميع جاهز، ابدأ';

  @override
  String get waitingHost => 'بانتظار أن يبدأ المضيف…';

  @override
  String get roomFocus => 'تركيز';

  @override
  String get roomBreak => 'استراحة';

  @override
  String get roomLayover => 'توقف';

  @override
  String get roomLeave => 'مغادرة';

  @override
  String get roomLeaveTitle => 'مغادرة الغرفة؟';

  @override
  String get roomLeaveBody => 'يواصل الآخرون؛ تذبل أحدث نبتة لديك فقط.';

  @override
  String get flightLeaveTitle => 'القفز بالمظلة؟';

  @override
  String get flightLeaveBody =>
      'تواصل الطائرة الطيران؛ تذبل أحدث نبتة لديك فقط.';

  @override
  String get stay => 'البقاء';

  @override
  String get roomDoneTitle => 'نجحتم معًا!';

  @override
  String roomDoneBody(Object minutes, Object coins) {
    return '$minutes دقيقة تركيز، و$coins عملة مكتسبة.';
  }

  @override
  String landedIn(Object city) {
    return 'هبطت في $city! 🛬';
  }

  @override
  String seatsLeft(Object count) {
    return 'تبقّى $count مقاعد';
  }

  @override
  String get planFrom => 'من';

  @override
  String get planTo => 'إلى';

  @override
  String planSummary(Object km, Object minutes) {
    return '$km كم · $minutes دقيقة تركيز';
  }

  @override
  String planLegs(Object count) {
    return '$count مراحل، مع توقف 10 دقائق بينها';
  }

  @override
  String get createFlight => 'إنشاء الرحلة';

  @override
  String get openTable => 'افتح طاولة';

  @override
  String get memberLeft => 'غادر';

  @override
  String get you => 'أنت';

  @override
  String get passportGroupStamps => 'أختام الرحلات الجماعية';

  @override
  String get passportGroupHint =>
      'كل مدينة تهبط فيها مع أصدقائك تُختم في جوازك.';

  @override
  String newCityStamp(Object city) {
    return 'خُتمت $city في جواز سفرك!';
  }

  @override
  String get statsCalendar => 'آخر 12 أسبوعًا';

  @override
  String get statsHours => 'في أي وقت من اليوم؟';

  @override
  String get statsBestDay => 'أفضل يوم';

  @override
  String get statsAverage => 'المعدل اليومي';

  @override
  String get statsLess => 'أقل';

  @override
  String get statsMore => 'أكثر';

  @override
  String get statsEmptyTitle => 'لا إحصاءات بعد';

  @override
  String get statsEmptyBody =>
      'أنهِ أول جلسة تركيز وستظهر هنا سلسلتك ورسومك البيانية وتقويمك.';

  @override
  String statsStreakHint(int count) {
    return 'أطول سلسلة: $count يومًا';
  }

  @override
  String get statsKeepGoing => 'جلسة واحدة اليوم تُبقي سلسلتك حيّة!';

  @override
  String get statsStreakToday => 'درست اليوم، السلسلة مستمرة';

  @override
  String statsDayValue(String day, int minutes) {
    return '$day: $minutes د';
  }

  @override
  String statsHourValue(int hour, int minutes) {
    return '$hour:00 · $minutes د';
  }

  @override
  String get introSkip => 'تخطٍّ';

  @override
  String get introNext => 'التالي';

  @override
  String get introStart => 'لنبدأ';

  @override
  String get intro1Title => 'ركّز، وسيكبر عالمك';

  @override
  String get intro1Body =>
      'كل جلسة تركيز تضيف شيئًا إلى عالمك: شجرة، حيوانًا، مبنى، مدينة.';

  @override
  String get intro2Title => 'دفعة لطيفة';

  @override
  String get intro2Body =>
      'إذا استسلمت في المنتصف تذبل أحدث نبتة فقط. أنهِ جلستك التالية فتعود إلى الحياة.';

  @override
  String get intro3Title => 'ادرسوا معًا';

  @override
  String get intro3Body =>
      'ركّز مع أصدقائك على طاولة مقهى واحدة أو في رحلة واحدة، بمؤقت مشترك.';

  @override
  String get roomNameTitle => 'سمِّ غرفتك';

  @override
  String get roomNameHint => 'مثال: غرفة القراءة';

  @override
  String get roomPresetReading => 'غرفة القراءة';

  @override
  String get roomPresetExam => 'التحضير للامتحان';

  @override
  String get roomPresetCode => 'البرمجة';

  @override
  String get roomPresetLanguage => 'ممارسة اللغة';

  @override
  String get roomPresetQuiet => 'دراسة هادئة';

  @override
  String get roomCreate => 'افتح الغرفة';

  @override
  String get friendsTitle => 'الأصدقاء';

  @override
  String get friendsEmpty => 'لا أصدقاء بعد. أضف شخصًا برمز صديقه.';

  @override
  String get addFriend => 'إضافة صديق';

  @override
  String get myFriendCode => 'رمز صديقك الخاص بك';

  @override
  String get myFriendCodeBody => 'أرسل هذا الرمز لصديق ليتمكن من إضافتك.';

  @override
  String get friendCodeHint => 'رمز صديقك';

  @override
  String friendAdded(String name) {
    return 'أصبح $name صديقك الآن 🎉';
  }

  @override
  String get friendNotFound =>
      'الرمز غير صالح، أو أن هذا الشخص موجود في قائمتك بالفعل.';

  @override
  String get friendOnline => 'متصل';

  @override
  String get friendOffline => 'غير متصل';

  @override
  String friendInRoom(String room) {
    return 'يدرس · $room';
  }

  @override
  String get removeFriend => 'إزالة الصديق';

  @override
  String get poke => 'نكز';

  @override
  String get sendCoffee => 'أرسل قهوة';

  @override
  String pokeSent(String name) {
    return 'نكزت $name 👉';
  }

  @override
  String pokeWait(String name) {
    return 'انتظر قليلًا، لقد نكزت $name للتو.';
  }

  @override
  String coffeeSent(String name) {
    return 'أُرسلت قهوة إلى $name ☕';
  }

  @override
  String eventPoke(String name) {
    return 'نكزك $name 👉';
  }

  @override
  String eventCoffee(String name) {
    return 'أرسل لك $name قهوة ☕';
  }

  @override
  String eventJoinedRoom(String name, String room) {
    return 'دخل $name إلى «$room»';
  }

  @override
  String eventFriendAdded(String name) {
    return 'أنت و$name صديقان الآن';
  }

  @override
  String eventMyPoke(String name) {
    return 'نكزت $name';
  }

  @override
  String eventMyCoffee(String name) {
    return 'أرسلت قهوة إلى $name';
  }

  @override
  String get activityTitle => 'النشاط';

  @override
  String get activityEmpty => 'لا شيء بعد. لمَ لا تنكز صديقًا؟';

  @override
  String get pokeBack => 'رد النكزة';

  @override
  String get justNow => 'الآن';

  @override
  String minutesAgo(int minutes) {
    return 'قبل $minutes د';
  }

  @override
  String hoursAgo(int hours) {
    return 'قبل $hours س';
  }

  @override
  String get roomSoundOn => 'تشغيل الأجواء';

  @override
  String get roomSoundOff => 'إيقاف الأجواء';

  @override
  String seatsSummary(int count) {
    return '$count يدرسون';
  }

  @override
  String get colorTheme => 'نسق الألوان';

  @override
  String get paletteSage => 'مريمية';

  @override
  String get paletteLavender => 'خزامى';

  @override
  String get paletteOcean => 'محيط';

  @override
  String get paletteRose => 'وردي';

  @override
  String get paletteAmber => 'كهرماني';

  @override
  String get myCharacter => 'شخصيتي';

  @override
  String get editCharacter => 'عدّل شخصيتك';

  @override
  String get editCharacterBody =>
      'اختر شعرك وملابسك وإكسسواراتك؛ هكذا ستظهر في المقهى وعلى متن الطائرة.';

  @override
  String get characterRandom => 'فاجئني';

  @override
  String get tabSkin => 'البشرة';

  @override
  String get tabHair => 'الشعر';

  @override
  String get tabClothes => 'الملابس';

  @override
  String get tabAccessories => 'الإكسسوارات';

  @override
  String get skinTone => 'لون البشرة';

  @override
  String get hairStyle => 'تسريحة الشعر';

  @override
  String get hairColor => 'لون الشعر';

  @override
  String get topColor => 'القطعة العلوية';

  @override
  String get legsColor => 'البنطال';

  @override
  String get headItem => 'على الرأس';

  @override
  String get faceItem => 'على الوجه';

  @override
  String get accessoryColor => 'لون الإكسسوار';

  @override
  String get optionNone => 'بلا';

  @override
  String get hairShort => 'قصير';

  @override
  String get hairLong => 'طويل';

  @override
  String get hairBun => 'كعكة';

  @override
  String get hairCurly => 'مجعد';

  @override
  String get hairBob => 'بوب';

  @override
  String get hairPonytail => 'ذيل حصان';

  @override
  String get hairNone => 'أصلع';

  @override
  String get itemCap => 'قبعة';

  @override
  String get itemBeanie => 'قبعة صوفية';

  @override
  String get itemHeadphones => 'سماعات';

  @override
  String get itemBow => 'فيونكة';

  @override
  String get itemGlasses => 'نظارة';

  @override
  String get itemSunglasses => 'نظارة شمسية';

  @override
  String get itemBeard => 'لحية';

  @override
  String get focusSoundTitle => 'صوت التركيز';

  @override
  String get focusSoundWorld => 'صوت العالم';

  @override
  String get soundOff => 'إيقاف';

  @override
  String get soundNature => 'الطبيعة والضوضاء';

  @override
  String get soundMusic => 'موسيقى';

  @override
  String get soundRain => 'مطر';

  @override
  String get soundForest => 'غابة';

  @override
  String get soundOcean => 'أمواج البحر';

  @override
  String get soundFire => 'مدفأة';

  @override
  String get soundSpace => 'الفضاء';

  @override
  String get soundBrown => 'ضوضاء بنية';

  @override
  String get soundCafe => 'مقهى';

  @override
  String get soundCabin => 'مقصورة الطائرة';

  @override
  String get soundPiano => 'بيانو هادئ';

  @override
  String get soundPad => 'موسيقى محيطية';

  @override
  String get showWorld => 'اعرض عالمي';

  @override
  String get backToFocus => 'العودة إلى التركيز';

  @override
  String get settingsFocusMode => 'وضع التركيز';

  @override
  String get focusFullscreen => 'تركيز بملء الشاشة';

  @override
  String get focusFullscreenBody =>
      'تُفتح الجلسات بملء الشاشة مع المؤقت وما تُنمّيه';

  @override
  String get strictMode => 'الوضع الصارم';

  @override
  String get strictModeBody => 'مغادرة التطبيق أثناء التركيز تُنهي الجلسة';

  @override
  String get strictGrace => 'الوقت المسموح خارج التطبيق';

  @override
  String strictGraceValue(int seconds) {
    return '$seconds ث';
  }

  @override
  String get strictFailedTitle => 'انتهت الجلسة';

  @override
  String get strictFailedBody =>
      'غادرت التطبيق في الوضع الصارم، لذا لم تُحتسب هذه الجلسة. تضرّرت أحدث إضافة لك قليلًا.';

  @override
  String get strictNotifTitle => 'عُد إلى Focus: Study Mate!';

  @override
  String strictNotifBody(int seconds) {
    return 'الوضع الصارم مفعّل: عُد خلال $seconds ثانية وإلا ستنتهي الجلسة.';
  }

  @override
  String get strictLocked => 'مغادرة التطبيق معطّلة حتى تنتهي الجلسة.';

  @override
  String get inviteFriend => 'ادعُ صديقًا';

  @override
  String inviteMessage(String code) {
    return 'لنركّز معًا في Focus: Study Mate! أضفني برمز الصداقة: $code';
  }

  @override
  String get messageFriend => 'رسالة';

  @override
  String get chatHint => 'اكتب رسالة…';

  @override
  String get chatSend => 'إرسال';

  @override
  String chatEmpty(String name) {
    return 'قل مرحبًا لـ $name 👋';
  }

  @override
  String eventMessage(String name) {
    return 'أرسل لك $name رسالة 💬';
  }

  @override
  String get quick1 => 'هيا نذاكر! 📚';

  @override
  String get quick2 => 'على ماذا تعمل؟';

  @override
  String get quick3 => 'استراحة؟ ☕';

  @override
  String get quick4 => 'تستطيع فعلها! 💪';

  @override
  String get reply1 => 'بالتأكيد، أنا معك! 📚';

  @override
  String get reply2 => 'الرياضيات الآن، أوشكت على الانتهاء.';

  @override
  String get reply3 => 'شكرًا، وأنت أيضًا! 💪';

  @override
  String get reply4 => 'قهوة بعد هذه الجلسة؟ ☕';

  @override
  String get parachuteBye => 'أراك على الأرض! 🪂';

  @override
  String get parachuteCost => 'انقطع التركيز: تضرّرت أحدث إضافة لك قليلًا 🥀';

  @override
  String get visitWorld => 'زيارة عالمه';

  @override
  String get leaveHeart => 'اترك قلبًا';

  @override
  String get heartSent => 'تم إرسال القلب! ❤️';

  @override
  String get leaderboard => 'الترتيب';

  @override
  String get rankWeek => 'هذا الأسبوع';

  @override
  String get rankMonth => 'هذا الشهر';

  @override
  String get rankAll => 'كل الأوقات';

  @override
  String playerLevel(int level) {
    return 'المستوى $level';
  }

  @override
  String levelToNext(int minutes) {
    return '$minutes دقيقة للمستوى التالي';
  }

  @override
  String get rankYou => 'أنت';

  @override
  String rankPlace(int place) {
    return 'أنت في المركز $place';
  }

  @override
  String rankBehind(int minutes, String name) {
    return '$minutes دقيقة لتتجاوز $name';
  }

  @override
  String get rankLeading => 'أنت في الصدارة! استمر 🏆';

  @override
  String get weeklyChampion => 'كنت بطل الأسبوع الماضي! 🏆';

  @override
  String weeklyPodium(int place) {
    return 'حللت في المركز $place الأسبوع الماضي! 🎉';
  }

  @override
  String get weeklyRecap => 'بدأ أسبوع جديد';

  @override
  String weeklyMinutes(int minutes) {
    return 'ركزت الأسبوع الماضي لمدة $minutes دقيقة.';
  }

  @override
  String weeklyPrize(int coins) {
    return '+$coins 🪙 جائزة';
  }

  @override
  String get weeklyGo => 'أثبت نفسك هذا الأسبوع أيضًا 💪';

  @override
  String get weeklyNice => 'رائع!';

  @override
  String overtaken(String name) {
    return 'تجاوزك $name في الترتيب! ابدأ جلسة تركيز لتستعيد مكانك 🔥';
  }

  @override
  String heldNotices(int count) {
    return 'وصلت $count إشعارات أثناء تركيزك';
  }

  @override
  String get seeAll => 'عرض';

  @override
  String get greetingLondon => 'Hello';

  @override
  String get factLondon =>
      'بيغ بن هو في الحقيقة اسم الجرس الكبير داخل برج الساعة.';

  @override
  String get greetingMoscow => 'Privet';

  @override
  String get factMoscow =>
      'لكاتدرائية القديس باسيل تسع كنائس صغيرة، لكل منها قبتها الخاصة.';

  @override
  String get greetingDubai => 'Marhaba';

  @override
  String get factDubai => 'برج خليفة هو أطول مبنى في العالم بارتفاع 828 مترًا.';

  @override
  String get greetingAgra => 'Namaste';

  @override
  String get factAgra =>
      'يبدو أن رخام تاج محل الأبيض يتغير لونه من الفجر حتى الغسق.';

  @override
  String get greetingBeijing => 'Nǐ hǎo';

  @override
  String get factBeijing => 'بُني معبد السماء دون مسمار واحد.';

  @override
  String get greetingCapeTown => 'Howzit';

  @override
  String get factCapeTown => 'جبل الطاولة هو من أقدم الجبال على وجه الأرض.';

  @override
  String get greetingAntarctica => 'Brrr!';

  @override
  String get factAntarctica =>
      'تحتوي القارة القطبية الجنوبية على نحو 70٪ من المياه العذبة على الأرض.';

  @override
  String get greetingMachuPicchu => 'Hola';

  @override
  String get factMachuPicchu => 'بنى الإنكا ماتشو بيتشو دون استخدام الملاط.';

  @override
  String get greetingMexico => '¡Hola!';

  @override
  String get factMexico =>
      'في الاعتدال، تنزلق أفعى من الظل على درجات تشيتشن إيتزا.';

  @override
  String get greetingSanFrancisco => 'Hey there';

  @override
  String get factSanFrancisco =>
      'جسر البوابة الذهبية مطلي بلون يُسمى البرتقالي الدولي.';

  @override
  String get stampAntarctica => 'القارة القطبية الجنوبية';

  @override
  String get stampAntarcticaHow => 'ادرس في القارة القطبية الجنوبية.';

  @override
  String friendFocusing(int minutes) {
    return 'في وضع التركيز · $minutes د اليوم';
  }

  @override
  String friendOnlineToday(int minutes) {
    return 'متصل · $minutes د اليوم';
  }

  @override
  String get socialSignInTitle => 'ادرس مع أصدقائك';

  @override
  String get socialSignInBody =>
      'سجّل الدخول لإضافة الأصدقاء ونكزهم ومعرفة من يركّز الآن. باقي التطبيق يعمل بدون حساب.';

  @override
  String get signInWithApple => 'تسجيل الدخول باستخدام Apple';

  @override
  String get signInFailed => 'تعذّر تسجيل الدخول. حاول مرة أخرى.';

  @override
  String get nicknameTitle => 'كيف تريد أن يراك أصدقاؤك؟';

  @override
  String get nicknameHint => 'الاسم المستعار';

  @override
  String get nicknameSave => 'حفظ';

  @override
  String get accountMenu => 'الحساب';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String get deleteAccountBody =>
      'سيُحذف حسابك وقائمة أصدقائك وكل ما أرسلته نهائيًا. تبقى حديقتك وإحصاءاتك على هذا الهاتف.';

  @override
  String get deleteAccountDone => 'تم حذف حسابك.';

  @override
  String get actionFailed => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get blockFriend => 'حظر';

  @override
  String get blockFriendBody =>
      'ستتم إزالته ولن يتمكن من إضافتك أو إرسال أي شيء إليك.';

  @override
  String get reportFriend => 'إبلاغ';

  @override
  String get reportSent => 'شكرًا، سنراجع الأمر.';

  @override
  String get renovate => 'ترتيب';

  @override
  String get renovatePick => 'المس شيئًا لنقله';

  @override
  String renovatePlace(String name) {
    return 'الآن المس المكان الجديد لـ $name';
  }

  @override
  String get renovateCantGo => 'لا يمكن وضعه هناك';

  @override
  String get renovateUnlockFirst => 'افتحه أولًا';

  @override
  String get renovateDone => 'تم';

  @override
  String get renovateReset => 'إعادة تعيين';

  @override
  String get deskLaptop => 'حاسوب';

  @override
  String get deskNotebook => 'دفتر';

  @override
  String get deskTablet => 'جهاز لوحي';

  @override
  String get deskBook => 'كتاب';

  @override
  String get pickSeat => 'المس كرسيًا فارغًا للجلوس';

  @override
  String get greetingMecca => 'السلام عليكم';

  @override
  String get factMecca =>
      'يطوف ملايين الحجاج كل عام حول الكعبة المشرفة في قلب المسجد الحرام.';

  @override
  String get charDone => 'تم';

  @override
  String get charCancel => 'إلغاء';

  @override
  String get customColor => 'لون مخصص';

  @override
  String get outfitStyle => 'الزي';

  @override
  String get hairSpiky => 'مدبب';

  @override
  String get hairBraids => 'ضفائر';

  @override
  String get hairAfro => 'أفرو';

  @override
  String get hairMohawk => 'موهوك';

  @override
  String get hairWavy => 'مموج';

  @override
  String get itemBeret => 'بيريه';

  @override
  String get itemBandana => 'باندانا';

  @override
  String get itemFlower => 'زهرة';

  @override
  String get itemCrown => 'تاج';

  @override
  String get itemRoundGlasses => 'نظارة دائرية';

  @override
  String get itemMustache => 'شارب';

  @override
  String get itemEarrings => 'أقراط';

  @override
  String get itemFreckles => 'نمش';

  @override
  String get outfitHoodie => 'هودي';

  @override
  String get outfitCollar => 'قميص';

  @override
  String get outfitJacket => 'سترة';

  @override
  String get outfitTie => 'ربطة عنق';

  @override
  String get outfitScarf => 'وشاح';

  @override
  String get townBuild => 'ابنِ';

  @override
  String get townHintPick => 'اختر شيئًا ثم المس مربعًا';

  @override
  String townHintPlace(Object name) {
    return 'المس مكان $name';
  }

  @override
  String get townHintPaint => 'المس المربعات للرسم ومرة أخرى للمسح';

  @override
  String get townHintSelected => 'أدره أو أزله أو المس مربعًا جديدًا لنقله';

  @override
  String get townTabBuildings => 'مبانٍ';

  @override
  String get townTabDecor => 'طبيعة';

  @override
  String get townTabGround => 'أرض';

  @override
  String get townRoad => 'طريق';

  @override
  String get townWater => 'بركة';

  @override
  String get townErase => 'ممحاة';

  @override
  String get townTurn => 'تدوير';

  @override
  String get townRemove => 'إزالة';

  @override
  String get townOnMap => 'على الخريطة';

  @override
  String get townToPlace => 'ضعه';

  @override
  String openWithCoins(Object coins) {
    return 'اختره لفتحه: $coins عملة';
  }

  @override
  String get decorTree => 'شجرة';

  @override
  String get decorPine => 'صنوبر';

  @override
  String get decorFlowers => 'زهور';

  @override
  String get decorFence => 'سياج';

  @override
  String get decorRock => 'صخرة';

  @override
  String get decorKennel => 'بيت كلب';

  @override
  String get decorDock => 'رصيف';

  @override
  String get editWorld => 'تعديل عالمي';

  @override
  String get openRoom => 'افتح غرفة';

  @override
  String get openRoomBody => 'ركّز في نفس الوقت مع أصدقائك';

  @override
  String get liveNow => 'الآن';

  @override
  String get openRooms => 'الغرف المفتوحة';

  @override
  String get noOpenRooms => 'لا توجد غرف مفتوحة الآن. افتح أول طاولة!';

  @override
  String get sitNext => 'اجلس معهم';

  @override
  String roomPeople(Object count) {
    return '$count أشخاص';
  }

  @override
  String get inviteEmptyTitle => 'معًا أفضل';

  @override
  String get inviteEmptyBody => 'ادعُ صديقًا وادرسا على الطاولة نفسها.';

  @override
  String get weeklyGoalTitle => 'هدف المجموعة الأسبوعي';

  @override
  String weeklyGoalBody(Object done, Object goal) {
    return '$done / $goal ساعة معًا';
  }

  @override
  String weeklyGoalDone(Object coins) {
    return 'تحقق الهدف! +$coins 🪙';
  }

  @override
  String get shareRoom => 'مشاركة';

  @override
  String shareRoomMessage(Object code) {
    return 'تعال إلى طاولتي في Focus: Study Mate! رمز الدعوة: $code';
  }

  @override
  String togetherBonus(Object coins) {
    return '+$coins 🪙 مكافأة معًا';
  }

  @override
  String get togetherBonusHint => 'الجلسات مع صديق تمنح +25٪ عملات';

  @override
  String jointStreak(Object count) {
    return 'سلسلة $count أيام معًا';
  }

  @override
  String get settingsAbout => 'حول';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get adPrivacy => 'خيارات خصوصية الإعلانات';

  @override
  String get supportPage => 'الدعم';

  @override
  String get roomSignInTitle => 'سجّل الدخول للدراسة معًا';

  @override
  String get roomSignInBody =>
      'سجّل الدخول لتدرس في الغرفة نفسها مع أصدقائك. أو انضم كضيف باسم فقط، دون حساب.';

  @override
  String get roomNeedsNickname => 'اختر اسمك المستعار أولًا في تبويب معًا.';

  @override
  String get signInWithGoogle => 'تسجيل الدخول باستخدام Google';

  @override
  String get orGuest => 'أو انضم بدون حساب';

  @override
  String get guestNameHint => 'اسمك في الغرفة';

  @override
  String get continueAsGuest => 'المتابعة كضيف';

  @override
  String get faceMood => 'تعبير الوجه';

  @override
  String get moodSmile => 'ابتسامة';

  @override
  String get moodGrin => 'ضحكة';

  @override
  String get moodWink => 'غمزة';

  @override
  String get moodSurprised => 'متفاجئ';

  @override
  String get moodSleepy => 'نعسان';

  @override
  String get moodCalm => 'هادئ';

  @override
  String get widgetPaused => 'متوقف مؤقتًا';

  @override
  String get widgetIdle => 'مستعد للتركيز؟';

  @override
  String widgetStreak(int n) {
    return 'سلسلة $n يوم';
  }

  @override
  String get watchToUnlock => 'شاهد فيديو لفتح القفل';

  @override
  String get adNotReady => 'الفيديو غير جاهز بعد. حاول مرة أخرى بعد قليل.';

  @override
  String get coinAdTitle => 'عملات مجانية';

  @override
  String coinAdBody(int coins) {
    return 'شاهد فيديو قصيرًا واحصل على $coins عملة. يمكنك ذلك مرة كل 3 ساعات.';
  }

  @override
  String get coinAdWatch => 'شاهد الفيديو';

  @override
  String coinAdDone(int coins) {
    return '+$coins عملة!';
  }

  @override
  String get nameNotAllowed => 'هذا الاسم غير مسموح به. يرجى اختيار اسم آخر.';

  @override
  String get termsOfUse => 'شروط الاستخدام';

  @override
  String get signInAgree =>
      'بالمتابعة فإنك توافق على شروط الاستخدام وسياسة الخصوصية.';

  @override
  String get soundCredits => 'مصادر الأصوات';

  @override
  String get soundCreditsNote =>
      'تسجيلات مستخدمة في أصوات التركيز، تم قصها وتكرارها للتطبيق. اضغط على أحدها لفتح مصدره.';
}
