// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Focus: Study Mate';

  @override
  String get tabFocus => 'Фокус';

  @override
  String get tabWorld => 'Мой мир';

  @override
  String get tabStats => 'Статистика';

  @override
  String get tabSettings => 'Настройки';

  @override
  String get phaseFocus => 'Фокус';

  @override
  String get phaseShortBreak => 'Короткий перерыв';

  @override
  String get phaseLongBreak => 'Длинный перерыв';

  @override
  String get start => 'Начать';

  @override
  String get pause => 'Пауза';

  @override
  String get resume => 'Продолжить';

  @override
  String get giveUp => 'Сдаться';

  @override
  String get skipBreak => 'Пропустить перерыв';

  @override
  String pausesLeft(int count) {
    return 'Осталось пауз: $count';
  }

  @override
  String get noPausesLeft => 'Пауз больше нет, ты справишься!';

  @override
  String pausedHint(int minutes) {
    return 'Пауза. Вернись в течение $minutes мин, иначе самое новое в твоём мире завянет.';
  }

  @override
  String growing(String name) {
    return 'Растёт: $name';
  }

  @override
  String get giveUpTitle => 'Прервать эту сессию?';

  @override
  String get giveUpBody =>
      'Самое новое в твоём мире немного завянет. Одна завершённая сессия вернёт его.';

  @override
  String get giveUpGraceBody => 'Ты только начал, ничего не завянет.';

  @override
  String get keepGoing => 'Продолжить';

  @override
  String get giveUpConfirm => 'Сдаться';

  @override
  String get sessionDoneTitle => 'Сессия завершена!';

  @override
  String rewardMinutes(int minutes) {
    return '+$minutes мин учёбы';
  }

  @override
  String rewardCoins(int coins) {
    return '+$coins монет';
  }

  @override
  String newLevelUnlocked(String name) {
    return 'Открыто новое: $name';
  }

  @override
  String get revived => 'Всё увядшее снова свежее ✨';

  @override
  String get wiltedTitle => 'Твоё новое творение немного пострадало';

  @override
  String get notWiltedTitle => 'Сессия завершена';

  @override
  String get pauseTooLongTitle => 'Пауза была слишком долгой';

  @override
  String get breakDoneTitle => 'Перерыв окончен';

  @override
  String get breakDoneBody => 'Готов к следующей сессии фокуса?';

  @override
  String get startBreak => 'Начать перерыв';

  @override
  String get startFocus => 'Начать фокус';

  @override
  String get ok => 'ОК';

  @override
  String get notifFocusTitle => 'Сессия фокуса завершена 🎉';

  @override
  String get notifFocusBody =>
      'Сессия завершена, твой мир вырос. Время перерыва!';

  @override
  String get notifBreakTitle => 'Перерыв окончен';

  @override
  String get notifBreakBody => 'Давай вырастим что-нибудь новое.';

  @override
  String get motivationDone0 => 'Отлично, ещё на шаг ближе! 🌟';

  @override
  String get motivationDone1 => 'Твой мир благодарит тебя 🌍';

  @override
  String get motivationDone2 => 'Сосредоточенность тебе к лицу ✨';

  @override
  String get motivationDone3 => 'Маленькие сессии, большие мечты 💪';

  @override
  String get motivationDone4 => 'Ты пришёл, и это главное 💛';

  @override
  String get motivationWilt0 => 'Ты был на полпути 💫 Ещё одну сессию?';

  @override
  String get motivationWilt1 =>
      'Всем нужна передышка. Возвращайся, когда будешь готов 💛';

  @override
  String get motivationWilt2 =>
      'Не волнуйся, со следующей сессией всё снова засияет 🌸';

  @override
  String get motivationWilt3 =>
      'Завтрашний ты скажет спасибо за то, что ты попробовал снова ✨';

  @override
  String get motivationWilt4 =>
      'Маленькие шаги тоже считаются. Попробуем покороче? 🐢';

  @override
  String get chooseThemeTitle => 'Выбери свой мир';

  @override
  String get chooseThemeBody =>
      'Что ты хочешь выращивать, пока учишься? Сменить можно в любой момент.';

  @override
  String get continueBtn => 'Продолжить';

  @override
  String coins(int coins) {
    return '$coins монет';
  }

  @override
  String themeMinutes(int minutes) {
    return '$minutes мин в этом мире';
  }

  @override
  String get changeTheme => 'Сменить мир';

  @override
  String get levels => 'Уровни';

  @override
  String get myCollection => 'Моя коллекция';

  @override
  String get emptyCollection =>
      'Заверши сессию фокуса, чтобы вырастить первое!';

  @override
  String unlockWithTime(int minutes) {
    return 'Откроется на $minutes мин';
  }

  @override
  String buyFor(int price) {
    return '$price 🪙';
  }

  @override
  String get selected => 'Выбрано';

  @override
  String get select => 'Выбрать';

  @override
  String get notEnoughCoins => 'Монет пока не хватает, продолжай учиться!';

  @override
  String unlocked(String name) {
    return 'Открыто: $name';
  }

  @override
  String get statsToday => 'Сегодня';

  @override
  String get statsWeek => 'Эта неделя';

  @override
  String get statsTotal => 'Всего';

  @override
  String get statsStreak => 'Серия';

  @override
  String get statsLongest => 'Лучшая серия';

  @override
  String get statsSessions => 'Сессии';

  @override
  String minutesShort(int minutes) {
    return '$minutes мин';
  }

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String get last7Days => 'Последние 7 дней';

  @override
  String get settingsTimer => 'Таймер';

  @override
  String get focusMinutes => 'Длительность фокуса';

  @override
  String get shortBreakMinutes => 'Короткий перерыв';

  @override
  String get longBreakMinutes => 'Длинный перерыв';

  @override
  String get longBreakEvery => 'Длинный перерыв после';

  @override
  String sessionsCount(int count) {
    return 'Сессий: $count';
  }

  @override
  String get settingsAppearance => 'Оформление';

  @override
  String get themeSystem => 'Системная';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get settingsLanguage => 'Язык';

  @override
  String get languageSystem => 'Язык устройства';

  @override
  String get settingsAppliesNext =>
      'Изменения таймера вступят в силу со следующей сессии.';

  @override
  String get loading => 'Загрузка…';

  @override
  String get errorGeneric => 'Что-то пошло не так. Попробуй ещё раз.';

  @override
  String semanticTimer(int minutes, int seconds) {
    return 'Осталось $minutes мин $seconds с';
  }

  @override
  String get studyInThisWorld => 'Учиться в этом мире';

  @override
  String get currentWorld => 'Ты здесь';

  @override
  String get lockedDuringSession => 'Нельзя изменить во время сессии.';

  @override
  String get buildThis => 'Построить это';

  @override
  String get buildingNext => 'Следующая постройка';

  @override
  String get underConstruction => 'Строится';

  @override
  String builtTimes(int count) {
    return 'Построено раз: $count';
  }

  @override
  String get notBuiltYet =>
      'Ещё не построено. Построй с помощью сессии фокуса!';

  @override
  String openedOn(String date) {
    return 'Открыто: $date';
  }

  @override
  String minutesOnBuilding(int minutes) {
    return 'Ты учился ради этого $minutes мин';
  }

  @override
  String get wiltedBuilding =>
      'Немного обветшало. Следующая сессия всё починит.';

  @override
  String lockedNeeds(int minutes, int price) {
    return 'Откроется через $minutes мин или за $price монет';
  }

  @override
  String get reduceMotion => 'Меньше движения';

  @override
  String get reduceMotionBody => 'Выключает анимации мира';

  @override
  String worldSceneLabel(String name, int built, int total) {
    return '$name: получено $built из $total';
  }

  @override
  String get tapThemeToChange => 'Нажми, чтобы сменить мир';

  @override
  String get ambientSound => 'Фоновый звук';

  @override
  String get ambientSoundBody =>
      'Тихий гул в космосе, пузырьки и вода под морем';

  @override
  String themeRetired(String name, String next) {
    return 'Мир «$name» закрыт. Мы перенесли тебя в $next; монеты и минуты сохранены.';
  }

  @override
  String get panelExpand => 'Развернуть панель';

  @override
  String get panelCollapse => 'Свернуть панель';

  @override
  String get realSeasons => 'Настоящие времена года';

  @override
  String get realSeasonsBody => 'Сад меняется вместе с сезоном по календарю';

  @override
  String plantedOn(String date) {
    return 'Посажено: $date';
  }

  @override
  String treesOf(int count) {
    return 'Деревьев этого фрукта: $count';
  }

  @override
  String get zoneOpened => 'Открылась новая зона!';

  @override
  String get greetingIstanbul => 'Merhaba';

  @override
  String get factIstanbul =>
      'Стамбул — единственный крупный город, раскинувшийся на двух континентах.';

  @override
  String get greetingParis => 'Bonjour';

  @override
  String get factParis =>
      'В летнюю жару Эйфелева башня вырастает примерно на 15 см.';

  @override
  String get greetingRome => 'Ciao';

  @override
  String get factRome =>
      'Каждый день в фонтан Треви бросают монет на тысячи евро.';

  @override
  String get greetingTokyo => 'Konnichiwa';

  @override
  String get factTokyo => 'Токио — самая населённая агломерация в мире.';

  @override
  String get greetingCairo => 'Marhaba';

  @override
  String get factCairo =>
      'Пирамиды Гизы — единственное сохранившееся чудо света древности.';

  @override
  String get greetingNewYork => 'Hello';

  @override
  String get factNewYork => 'В Нью-Йорке говорят более чем на 800 языках.';

  @override
  String get greetingRio => 'Olá';

  @override
  String get factRio => 'Статуя Христа-Искупителя была завершена в 1931 году.';

  @override
  String get greetingSydney => 'G\'day';

  @override
  String get factSydney =>
      'Крыша Сиднейского оперного театра покрыта более чем миллионом плиток.';

  @override
  String get passport => 'Паспорт';

  @override
  String get passportHint => 'Каждая сессия — полёт в город и новый штамп.';

  @override
  String localTime(String time) {
    return 'Местное время $time';
  }

  @override
  String visitedOn(String date) {
    return 'Посещено: $date';
  }

  @override
  String minutesInCity(int minutes) {
    return 'Ты учился здесь $minutes мин';
  }

  @override
  String get notVisitedYet => 'Ещё не посещено';

  @override
  String get backToMap => 'Назад к карте';

  @override
  String flyingTo(String name) {
    return 'Летим в: $name';
  }

  @override
  String get mapPacific => 'Тихий океан';

  @override
  String get mapAtlantic => 'Атлантический океан';

  @override
  String get mapIndian => 'Индийский океан';

  @override
  String get mapArctic => 'Северный Ледовитый океан';

  @override
  String get mapSouthern => 'Южный океан';

  @override
  String get mapNorthAmerica => 'Северная Америка';

  @override
  String get mapSouthAmerica => 'Южная Америка';

  @override
  String get mapEurope => 'Европа';

  @override
  String get mapAfrica => 'Африка';

  @override
  String get mapAsia => 'Азия';

  @override
  String get mapOceania => 'Океания';

  @override
  String get mapAntarctica => 'Антарктида';

  @override
  String get passportCityStamps => 'Штампы городов';

  @override
  String get passportSpecialStamps => 'Особые штампы';

  @override
  String get passportSpecialHint =>
      'Даются за то, как ты путешествуешь. Нажми, чтобы узнать как.';

  @override
  String get stampLocked => 'Ещё не получен';

  @override
  String stampEarnedOn(String date) {
    return 'Получен $date';
  }

  @override
  String newSpecialStamp(String name) {
    return 'Новый особый штамп: $name';
  }

  @override
  String get statFlights => 'Перелёты';

  @override
  String get statDistance => 'Расстояние';

  @override
  String get statCities => 'Города';

  @override
  String get statContinents => 'Континенты';

  @override
  String kmShort(String km) {
    return '$km км';
  }

  @override
  String get stampFirstFlight => 'Первый полёт';

  @override
  String get stampFirstFlightHow => 'Впервые слетай в новый город.';

  @override
  String get stampEurope => 'Европа';

  @override
  String get stampEuropeHow => 'Поучись в европейском городе.';

  @override
  String get stampAsia => 'Азия';

  @override
  String get stampAsiaHow => 'Поучись в азиатском городе.';

  @override
  String get stampAfrica => 'Африка';

  @override
  String get stampAfricaHow => 'Поучись в африканском городе.';

  @override
  String get stampNorthAmerica => 'Северная Америка';

  @override
  String get stampNorthAmericaHow => 'Поучись в городе Северной Америки.';

  @override
  String get stampSouthAmerica => 'Южная Америка';

  @override
  String get stampSouthAmericaHow => 'Поучись в городе Южной Америки.';

  @override
  String get stampOceania => 'Океания';

  @override
  String get stampOceaniaHow => 'Поучись в городе Океании.';

  @override
  String get stampEquator => 'Пересечение экватора';

  @override
  String get stampEquatorHow => 'Перелети из одного полушария в другое.';

  @override
  String get stampLongHaul => 'Дальний рейс';

  @override
  String get stampLongHaulHow => 'Соверши один перелёт на 8000 км или больше.';

  @override
  String get stampNightLanding => 'Ночная посадка';

  @override
  String get stampNightLandingHow => 'Приземлись в городе, где сейчас ночь.';

  @override
  String get stampHomecoming => 'Возвращение домой';

  @override
  String get stampHomecomingHow => 'Вернись в Стамбул после путешествия.';

  @override
  String get stampExplorer => 'Исследователь';

  @override
  String get stampExplorerHow => 'Пролети в сумме 10 000 км.';

  @override
  String get stampAroundTheWorld => 'Вокруг света';

  @override
  String get stampAroundTheWorldHow =>
      'Пролети в сумме 40 075 км — один оборот по экватору.';

  @override
  String get stampFrequentFlyer => 'Частый пассажир';

  @override
  String get stampFrequentFlyerHow => 'Соверши 10 перелётов.';

  @override
  String get stampGoldFlyer => 'Золотой пассажир';

  @override
  String get stampGoldFlyerHow => 'Соверши 25 перелётов.';

  @override
  String get stampWorldTour => 'Кругосветка пройдена';

  @override
  String get stampWorldTourHow => 'Посети все города маршрута.';

  @override
  String get tabTogether => 'Вместе';

  @override
  String get togetherTitle => 'Учиться вместе';

  @override
  String get togetherSubtitle =>
      'Сосредоточься одновременно с друзьями. Комнаты открываются только по коду приглашения.';

  @override
  String get cafeCardTitle => 'Учиться в кафе';

  @override
  String get cafeCardBody => 'Вы сами задаёте фокус, перерыв и раунды';

  @override
  String get roomRounds => 'Раунды';

  @override
  String get flightCardTitle => 'Лететь вместе';

  @override
  String get flightCardBody => 'Выбери маршрут и летите вместе';

  @override
  String get joinWithCode => 'Войти по коду приглашения';

  @override
  String get codeHint => 'напр. K7P2QM';

  @override
  String get join => 'Войти';

  @override
  String get codeNotFound =>
      'Нет открытой комнаты с таким кодом, или она заполнена.';

  @override
  String get demoNote =>
      'Предпросмотр: пока остальные — примерные друзья. Настоящие комнаты появятся вместе с аккаунтами.';

  @override
  String get myTable => 'Мой столик';

  @override
  String get inviteCode => 'Код приглашения';

  @override
  String get codeCopied => 'Код скопирован';

  @override
  String get startTogether => 'Все готовы, начинаем';

  @override
  String get waitingHost => 'Ждём, когда хозяин начнёт…';

  @override
  String get roomFocus => 'Фокус';

  @override
  String get roomBreak => 'Перерыв';

  @override
  String get roomLayover => 'Пересадка';

  @override
  String get roomLeave => 'Выйти';

  @override
  String get roomLeaveTitle => 'Выйти из комнаты?';

  @override
  String get roomLeaveBody =>
      'Остальные продолжат; завянет только твоё новое растение.';

  @override
  String get flightLeaveTitle => 'Прыгнуть с парашютом?';

  @override
  String get flightLeaveBody =>
      'Самолёт летит дальше; завянет только твоё новое растение.';

  @override
  String get stay => 'Остаться';

  @override
  String get roomDoneTitle => 'Вы справились вместе!';

  @override
  String roomDoneBody(Object minutes, Object coins) {
    return '$minutes мин фокуса, заработано монет: $coins.';
  }

  @override
  String landedIn(Object city) {
    return 'Приземлились в $city! 🛬';
  }

  @override
  String seatsLeft(Object count) {
    return 'Свободных мест: $count';
  }

  @override
  String get planFrom => 'Откуда';

  @override
  String get planTo => 'Куда';

  @override
  String planSummary(Object km, Object minutes) {
    return '$km км · $minutes мин фокуса';
  }

  @override
  String planLegs(Object count) {
    return 'Этапов: $count, между ними пересадки по 10 мин';
  }

  @override
  String get createFlight => 'Создать рейс';

  @override
  String get openTable => 'Открыть столик';

  @override
  String get memberLeft => 'вышел';

  @override
  String get you => 'Ты';

  @override
  String get passportGroupStamps => 'Штампы групповых рейсов';

  @override
  String get passportGroupHint =>
      'Каждый город, где ты приземлился с друзьями, появляется в паспорте.';

  @override
  String newCityStamp(Object city) {
    return '$city теперь в твоём паспорте!';
  }

  @override
  String get statsCalendar => 'Последние 12 недель';

  @override
  String get statsHours => 'В какое время дня?';

  @override
  String get statsBestDay => 'Лучший день';

  @override
  String get statsAverage => 'В среднем за день';

  @override
  String get statsLess => 'Меньше';

  @override
  String get statsMore => 'Больше';

  @override
  String get statsEmptyTitle => 'Статистики пока нет';

  @override
  String get statsEmptyBody =>
      'Заверши первую сессию фокуса, и здесь появятся серия, графики и календарь.';

  @override
  String statsStreakHint(int count) {
    return 'Самая длинная серия, дней: $count';
  }

  @override
  String get statsKeepGoing => 'Одна сессия сегодня сохранит серию!';

  @override
  String get statsStreakToday => 'Сегодня ты учился, серия продолжается';

  @override
  String statsDayValue(String day, int minutes) {
    return '$day: $minutes мин';
  }

  @override
  String statsHourValue(int hour, int minutes) {
    return '$hour:00 · $minutes мин';
  }

  @override
  String get introSkip => 'Пропустить';

  @override
  String get introNext => 'Далее';

  @override
  String get introStart => 'Начнём';

  @override
  String get intro1Title => 'Сосредоточься, и твой мир растёт';

  @override
  String get intro1Body =>
      'Каждая сессия фокуса добавляет что-то в твой мир: дерево, животное, здание, город.';

  @override
  String get intro2Title => 'Мягкий толчок';

  @override
  String get intro2Body =>
      'Сдашься на полпути — завянет только новое растение. Заверши следующую сессию, и оно оживёт.';

  @override
  String get intro3Title => 'Учиться вместе';

  @override
  String get intro3Body =>
      'Сосредоточься с друзьями за одним столиком в кафе или в одном самолёте, с общим таймером.';

  @override
  String get roomNameTitle => 'Назови комнату';

  @override
  String get roomNameHint => 'напр. Читальный зал';

  @override
  String get roomPresetReading => 'Читальный зал';

  @override
  String get roomPresetExam => 'Подготовка к экзамену';

  @override
  String get roomPresetCode => 'Программирование';

  @override
  String get roomPresetLanguage => 'Языковая практика';

  @override
  String get roomPresetQuiet => 'Тихая учёба';

  @override
  String get roomCreate => 'Открыть комнату';

  @override
  String get friendsTitle => 'Друзья';

  @override
  String get friendsEmpty =>
      'Друзей пока нет. Добавь кого-нибудь по коду друга.';

  @override
  String get addFriend => 'Добавить друга';

  @override
  String get myFriendCode => 'Твой код друга';

  @override
  String get myFriendCodeBody =>
      'Отправь этот код другу, чтобы он смог тебя добавить.';

  @override
  String get friendCodeHint => 'Код друга';

  @override
  String friendAdded(String name) {
    return '$name теперь твой друг 🎉';
  }

  @override
  String get friendNotFound =>
      'Код неверный, или этот человек уже в твоём списке.';

  @override
  String get friendOnline => 'В сети';

  @override
  String get friendOffline => 'Не в сети';

  @override
  String friendInRoom(String room) {
    return 'Учится · $room';
  }

  @override
  String get removeFriend => 'Удалить из друзей';

  @override
  String get poke => 'Толкнуть';

  @override
  String get sendCoffee => 'Отправить кофе';

  @override
  String pokeSent(String name) {
    return 'Ты толкнул $name 👉';
  }

  @override
  String pokeWait(String name) {
    return 'Подожди немного, ты только что толкнул $name.';
  }

  @override
  String coffeeSent(String name) {
    return 'Кофе отправлен $name ☕';
  }

  @override
  String eventPoke(String name) {
    return '$name толкнул тебя 👉';
  }

  @override
  String eventCoffee(String name) {
    return '$name отправил тебе кофе ☕';
  }

  @override
  String eventJoinedRoom(String name, String room) {
    return '$name вошёл в «$room»';
  }

  @override
  String eventFriendAdded(String name) {
    return 'Ты и $name теперь друзья';
  }

  @override
  String eventMyPoke(String name) {
    return 'Ты толкнул $name';
  }

  @override
  String eventMyCoffee(String name) {
    return 'Ты отправил кофе $name';
  }

  @override
  String get activityTitle => 'Активность';

  @override
  String get activityEmpty => 'Пока ничего. Может, толкнёшь друга?';

  @override
  String get pokeBack => 'Толкнуть в ответ';

  @override
  String get justNow => 'только что';

  @override
  String minutesAgo(int minutes) {
    return '$minutes мин назад';
  }

  @override
  String hoursAgo(int hours) {
    return '$hours ч назад';
  }

  @override
  String get roomSoundOn => 'Включить атмосферу';

  @override
  String get roomSoundOff => 'Выключить атмосферу';

  @override
  String seatsSummary(int count) {
    return 'Учатся: $count';
  }

  @override
  String get colorTheme => 'Цветовая тема';

  @override
  String get paletteSage => 'Шалфей';

  @override
  String get paletteLavender => 'Лаванда';

  @override
  String get paletteOcean => 'Океан';

  @override
  String get paletteRose => 'Роза';

  @override
  String get paletteAmber => 'Янтарь';

  @override
  String get myCharacter => 'Мой персонаж';

  @override
  String get editCharacter => 'Изменить персонажа';

  @override
  String get editCharacterBody =>
      'Выбери причёску, одежду и аксессуары; так ты будешь выглядеть в кафе и в самолёте.';

  @override
  String get characterRandom => 'Удиви меня';

  @override
  String get tabSkin => 'Кожа';

  @override
  String get tabHair => 'Волосы';

  @override
  String get tabClothes => 'Одежда';

  @override
  String get tabAccessories => 'Аксессуары';

  @override
  String get skinTone => 'Тон кожи';

  @override
  String get hairStyle => 'Причёска';

  @override
  String get hairColor => 'Цвет волос';

  @override
  String get topColor => 'Верх';

  @override
  String get legsColor => 'Брюки';

  @override
  String get headItem => 'На голове';

  @override
  String get faceItem => 'На лице';

  @override
  String get accessoryColor => 'Цвет аксессуара';

  @override
  String get optionNone => 'Нет';

  @override
  String get hairShort => 'Короткие';

  @override
  String get hairLong => 'Длинные';

  @override
  String get hairBun => 'Пучок';

  @override
  String get hairCurly => 'Кудрявые';

  @override
  String get hairBob => 'Каре';

  @override
  String get hairPonytail => 'Хвост';

  @override
  String get hairNone => 'Лысый';

  @override
  String get itemCap => 'Кепка';

  @override
  String get itemBeanie => 'Шапка';

  @override
  String get itemHeadphones => 'Наушники';

  @override
  String get itemBow => 'Бант';

  @override
  String get itemGlasses => 'Очки';

  @override
  String get itemSunglasses => 'Солнечные очки';

  @override
  String get itemBeard => 'Борода';

  @override
  String get focusSoundTitle => 'Звук для фокуса';

  @override
  String get focusSoundWorld => 'Звук мира';

  @override
  String get soundOff => 'Выкл.';

  @override
  String get soundNature => 'Природа и шум';

  @override
  String get soundMusic => 'Музыка';

  @override
  String get soundRain => 'Дождь';

  @override
  String get soundForest => 'Лес';

  @override
  String get soundOcean => 'Морские волны';

  @override
  String get soundFire => 'Камин';

  @override
  String get soundSpace => 'Космос';

  @override
  String get soundBrown => 'Коричневый шум';

  @override
  String get soundCafe => 'Кафе';

  @override
  String get soundCabin => 'Салон самолёта';

  @override
  String get soundPiano => 'Спокойное фортепиано';

  @override
  String get soundPad => 'Эмбиент';

  @override
  String get showWorld => 'Показать мой мир';

  @override
  String get backToFocus => 'Вернуться к фокусу';

  @override
  String get settingsFocusMode => 'Режим фокуса';

  @override
  String get focusFullscreen => 'Фокус на весь экран';

  @override
  String get focusFullscreenBody =>
      'Сессии открываются на весь экран с таймером и тем, что растёт';

  @override
  String get strictMode => 'Строгий режим';

  @override
  String get strictModeBody =>
      'Выход из приложения во время фокуса завершает сессию';

  @override
  String get strictGrace => 'Допустимое время вне приложения';

  @override
  String strictGraceValue(int seconds) {
    return '$seconds с';
  }

  @override
  String get strictFailedTitle => 'Сессия прервана';

  @override
  String get strictFailedBody =>
      'Ты вышел из приложения в строгом режиме, поэтому сессия не засчитана. Твоё новое творение немного пострадало.';

  @override
  String get strictNotifTitle => 'Вернись в Focus: Study Mate!';

  @override
  String strictNotifBody(int seconds) {
    return 'Строгий режим: вернись в течение $seconds секунд, иначе сессия прервётся.';
  }

  @override
  String get strictLocked => 'Выход из приложения отключён до конца сессии.';

  @override
  String get inviteFriend => 'Пригласить друга';

  @override
  String inviteMessage(String code) {
    return 'Давай заниматься вместе в Focus: Study Mate! Добавь меня по коду: $code';
  }

  @override
  String get messageFriend => 'Сообщение';

  @override
  String get chatHint => 'Напиши сообщение…';

  @override
  String get chatSend => 'Отправить';

  @override
  String chatEmpty(String name) {
    return 'Поздоровайся с $name 👋';
  }

  @override
  String eventMessage(String name) {
    return '$name написал(а) тебе 💬';
  }

  @override
  String get quick1 => 'Давай заниматься! 📚';

  @override
  String get quick2 => 'Над чем работаешь?';

  @override
  String get quick3 => 'Перерыв? ☕';

  @override
  String get quick4 => 'У тебя получится! 💪';

  @override
  String get reply1 => 'Конечно, я в деле! 📚';

  @override
  String get reply2 => 'Сейчас математика, почти всё.';

  @override
  String get reply3 => 'Спасибо, и тебе! 💪';

  @override
  String get reply4 => 'Кофе после этой сессии? ☕';

  @override
  String get parachuteBye => 'Увидимся на земле! 🪂';

  @override
  String get parachuteCost =>
      'Фокус прерван: твоё новое творение немного пострадало 🥀';

  @override
  String get visitWorld => 'Посетить мир';

  @override
  String get leaveHeart => 'Оставить сердечко';

  @override
  String get heartSent => 'Сердечко отправлено! ❤️';

  @override
  String get leaderboard => 'Рейтинг';

  @override
  String get rankWeek => 'Эта неделя';

  @override
  String get rankMonth => 'Этот месяц';

  @override
  String get rankAll => 'За всё время';

  @override
  String playerLevel(int level) {
    return 'Уровень $level';
  }

  @override
  String levelToNext(int minutes) {
    return '$minutes мин до следующего уровня';
  }

  @override
  String get rankYou => 'Ты';

  @override
  String rankPlace(int place) {
    return 'Ты на $place-м месте';
  }

  @override
  String rankBehind(int minutes, String name) {
    return '$minutes мин, чтобы обогнать $name';
  }

  @override
  String get rankLeading => 'Ты лидируешь! Так держать 🏆';

  @override
  String get weeklyChampion => 'Ты чемпион прошлой недели! 🏆';

  @override
  String weeklyPodium(int place) {
    return 'На прошлой неделе ты занял $place-е место! 🎉';
  }

  @override
  String get weeklyRecap => 'Началась новая неделя';

  @override
  String weeklyMinutes(int minutes) {
    return 'На прошлой неделе ты сосредоточился на $minutes мин.';
  }

  @override
  String weeklyPrize(int coins) {
    return '+$coins 🪙 награда';
  }

  @override
  String get weeklyGo => 'Покажи себя и на этой неделе 💪';

  @override
  String get weeklyNice => 'Отлично!';

  @override
  String overtaken(String name) {
    return '$name обогнал тебя! Начни фокус, чтобы вернуть место 🔥';
  }

  @override
  String heldNotices(int count) {
    return 'Пока ты был в фокусе, пришло уведомлений: $count';
  }

  @override
  String get seeAll => 'Смотреть';

  @override
  String get greetingLondon => 'Hello';

  @override
  String get factLondon =>
      'Биг-Бен — это на самом деле название большого колокола в часовой башне.';

  @override
  String get greetingMoscow => 'Privet';

  @override
  String get factMoscow =>
      'В храме Василия Блаженного девять церквей, и у каждой свой купол.';

  @override
  String get greetingDubai => 'Marhaba';

  @override
  String get factDubai =>
      'Бурдж-Халифа — самое высокое здание в мире: 828 метров.';

  @override
  String get greetingAgra => 'Namaste';

  @override
  String get factAgra =>
      'Белый мрамор Тадж-Махала будто меняет цвет от рассвета до заката.';

  @override
  String get greetingBeijing => 'Nǐ hǎo';

  @override
  String get factBeijing => 'Храм Неба построен без единого гвоздя.';

  @override
  String get greetingCapeTown => 'Howzit';

  @override
  String get factCapeTown => 'Столовая гора — одна из старейших гор на Земле.';

  @override
  String get greetingAntarctica => 'Brrr!';

  @override
  String get factAntarctica =>
      'В Антарктиде хранится около 70 % пресной воды Земли.';

  @override
  String get greetingMachuPicchu => 'Hola';

  @override
  String get factMachuPicchu =>
      'Мачу-Пикчу построили инки без всякого раствора.';

  @override
  String get greetingMexico => '¡Hola!';

  @override
  String get factMexico =>
      'В дни равноденствия по лестнице Чичен-Ицы ползёт змея из тени.';

  @override
  String get greetingSanFrancisco => 'Hey there';

  @override
  String get factSanFrancisco =>
      'Мост Золотые Ворота окрашен в цвет «международный оранжевый».';

  @override
  String get stampAntarctica => 'Антарктида';

  @override
  String get stampAntarcticaHow => 'Позанимайся в Антарктиде.';

  @override
  String friendFocusing(int minutes) {
    return 'В фокусе · сегодня $minutes мин';
  }

  @override
  String friendOnlineToday(int minutes) {
    return 'В сети · сегодня $minutes мин';
  }

  @override
  String get socialSignInTitle => 'Учись вместе с друзьями';

  @override
  String get socialSignInBody =>
      'Войди, чтобы добавлять друзей, подталкивать их и видеть, кто сейчас в фокусе. Остальная часть приложения работает без аккаунта.';

  @override
  String get signInWithApple => 'Войти через Apple';

  @override
  String get signInFailed => 'Не удалось войти. Попробуй ещё раз.';

  @override
  String get nicknameTitle => 'Как тебя будут видеть друзья?';

  @override
  String get nicknameHint => 'Никнейм';

  @override
  String get nicknameSave => 'Сохранить';

  @override
  String get accountMenu => 'Аккаунт';

  @override
  String get signOut => 'Выйти';

  @override
  String get deleteAccount => 'Удалить аккаунт';

  @override
  String get deleteAccountBody =>
      'Твой аккаунт, список друзей и всё, что ты отправлял, будут удалены навсегда. Сад и статистика останутся на этом телефоне.';

  @override
  String get deleteAccountDone => 'Аккаунт удалён.';

  @override
  String get actionFailed => 'Что-то пошло не так. Попробуй ещё раз.';

  @override
  String get blockFriend => 'Заблокировать';

  @override
  String get blockFriendBody =>
      'Человек будет удалён и больше не сможет добавить тебя или что-то отправить.';

  @override
  String get reportFriend => 'Пожаловаться';

  @override
  String get reportSent => 'Спасибо, мы проверим.';

  @override
  String get renovate => 'Обустроить';

  @override
  String get renovatePick => 'Нажми на то, что хочешь переставить';

  @override
  String renovatePlace(String name) {
    return 'Теперь нажми, куда поставить: $name';
  }

  @override
  String get renovateCantGo => 'Сюда это поставить нельзя';

  @override
  String get renovateUnlockFirst => 'Сначала открой это';

  @override
  String get renovateDone => 'Готово';

  @override
  String get renovateReset => 'Сбросить';

  @override
  String get deskLaptop => 'Ноутбук';

  @override
  String get deskNotebook => 'Тетрадь';

  @override
  String get deskTablet => 'Планшет';

  @override
  String get deskBook => 'Книга';

  @override
  String get pickSeat => 'Нажми на свободный стул, чтобы сесть';

  @override
  String get greetingMecca => 'Ас-саляму алейкум';

  @override
  String get factMecca =>
      'Каждый год миллионы паломников обходят Каабу в сердце Заповедной мечети.';

  @override
  String get charDone => 'Готово';

  @override
  String get charCancel => 'Отмена';

  @override
  String get customColor => 'Любой цвет';

  @override
  String get outfitStyle => 'Стиль одежды';

  @override
  String get hairSpiky => 'Ёжик';

  @override
  String get hairBraids => 'Косички';

  @override
  String get hairAfro => 'Афро';

  @override
  String get hairMohawk => 'Ирокез';

  @override
  String get hairWavy => 'Волнистые';

  @override
  String get itemBeret => 'Берет';

  @override
  String get itemBandana => 'Бандана';

  @override
  String get itemFlower => 'Цветок';

  @override
  String get itemCrown => 'Корона';

  @override
  String get itemRoundGlasses => 'Круглые очки';

  @override
  String get itemMustache => 'Усы';

  @override
  String get itemEarrings => 'Серьги';

  @override
  String get itemFreckles => 'Веснушки';

  @override
  String get outfitHoodie => 'Худи';

  @override
  String get outfitCollar => 'Рубашка';

  @override
  String get outfitJacket => 'Пиджак';

  @override
  String get outfitTie => 'Галстук';

  @override
  String get outfitScarf => 'Шарф';

  @override
  String get townBuild => 'Строить';

  @override
  String get townHintPick => 'Выбери предмет и нажми на клетку';

  @override
  String townHintPlace(Object name) {
    return 'Нажми, где поставить: $name';
  }

  @override
  String get townHintPaint => 'Нажимай на клетки, повторно — убрать';

  @override
  String get townHintSelected =>
      'Поверни, убери или нажми новую клетку, чтобы перенести';

  @override
  String get townTabBuildings => 'Здания';

  @override
  String get townTabDecor => 'Природа';

  @override
  String get townTabGround => 'Земля';

  @override
  String get townRoad => 'Дорога';

  @override
  String get townWater => 'Пруд';

  @override
  String get townErase => 'Ластик';

  @override
  String get townTurn => 'Повернуть';

  @override
  String get townRemove => 'Убрать';

  @override
  String get townOnMap => 'На карте';

  @override
  String get townToPlace => 'Поставить';

  @override
  String openWithCoins(Object coins) {
    return 'Открой за $coins монет';
  }

  @override
  String get decorTree => 'Дерево';

  @override
  String get decorPine => 'Сосна';

  @override
  String get decorFlowers => 'Цветы';

  @override
  String get decorFence => 'Забор';

  @override
  String get decorRock => 'Камень';

  @override
  String get decorKennel => 'Будка';

  @override
  String get decorDock => 'Причал';

  @override
  String get editWorld => 'Изменить мой мир';

  @override
  String get openRoom => 'Открыть комнату';

  @override
  String get openRoomBody => 'Фокусируйся одновременно с друзьями';

  @override
  String get liveNow => 'Сейчас';

  @override
  String get openRooms => 'Открытые комнаты';

  @override
  String get noOpenRooms => 'Сейчас нет открытых комнат. Открой первый стол!';

  @override
  String get sitNext => 'Сесть рядом';

  @override
  String roomPeople(Object count) {
    return '$count чел.';
  }

  @override
  String get inviteEmptyTitle => 'Вместе лучше';

  @override
  String get inviteEmptyBody => 'Пригласи друга и занимайтесь за одним столом.';

  @override
  String get weeklyGoalTitle => 'Общая цель недели';

  @override
  String weeklyGoalBody(Object done, Object goal) {
    return '$done / $goal ч вместе';
  }

  @override
  String weeklyGoalDone(Object coins) {
    return 'Цель достигнута! +$coins 🪙';
  }

  @override
  String get shareRoom => 'Поделиться';

  @override
  String shareRoomMessage(Object code) {
    return 'Присоединяйся к моему столу в Focus: Study Mate! Код: $code';
  }

  @override
  String togetherBonus(Object coins) {
    return '+$coins 🪙 бонус за совместную учёбу';
  }

  @override
  String get togetherBonusHint => 'Сессии с другом дают +25% монет';

  @override
  String jointStreak(Object count) {
    return 'Серия вместе: $count дн.';
  }

  @override
  String get settingsAbout => 'О приложении';

  @override
  String get privacyPolicy => 'Политика конфиденциальности';

  @override
  String get adPrivacy => 'Настройки конфиденциальности рекламы';

  @override
  String get supportPage => 'Поддержка';

  @override
  String get roomSignInTitle => 'Войди, чтобы заниматься вместе';

  @override
  String get roomSignInBody =>
      'Войди, чтобы заниматься в одной комнате с друзьями. Или зайди как гость — только с именем, без аккаунта.';

  @override
  String get roomNeedsNickname => 'Сначала выбери никнейм на вкладке «Вместе».';

  @override
  String get signInWithGoogle => 'Войти через Google';

  @override
  String get orGuest => 'или войти без аккаунта';

  @override
  String get guestNameHint => 'Твоё имя в комнате';

  @override
  String get continueAsGuest => 'Продолжить как гость';

  @override
  String get faceMood => 'Выражение лица';

  @override
  String get moodSmile => 'Улыбка';

  @override
  String get moodGrin => 'Смех';

  @override
  String get moodWink => 'Подмигивание';

  @override
  String get moodSurprised => 'Удивление';

  @override
  String get moodSleepy => 'Сонный';

  @override
  String get moodCalm => 'Спокойный';

  @override
  String get widgetPaused => 'Пауза';

  @override
  String get widgetIdle => 'Готов сосредоточиться?';

  @override
  String widgetStreak(int n) {
    return 'Серия: $n дн.';
  }

  @override
  String get watchToUnlock => 'Посмотри видео, чтобы открыть';

  @override
  String get adNotReady => 'Видео ещё не готово. Попробуй чуть позже.';

  @override
  String get coinAdTitle => 'Бесплатные монеты';

  @override
  String coinAdBody(int coins) {
    return 'Посмотри короткое видео и получи $coins монет. Можно раз в 3 часа.';
  }

  @override
  String get coinAdWatch => 'Смотреть видео';

  @override
  String coinAdDone(int coins) {
    return '+$coins монет!';
  }

  @override
  String get nameNotAllowed => 'Это имя недопустимо. Выберите другое.';

  @override
  String get termsOfUse => 'Условия использования';

  @override
  String get signInAgree =>
      'Продолжая, вы принимаете Условия использования и Политику конфиденциальности.';

  @override
  String get soundCredits => 'Источники звуков';

  @override
  String get soundCreditsNote =>
      'Записи в звуках для концентрации, обрезаны и зациклены для приложения. Нажмите, чтобы открыть источник.';
}
