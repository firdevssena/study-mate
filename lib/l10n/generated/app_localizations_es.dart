// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Focus: Study Mate';

  @override
  String get tabFocus => 'Enfoque';

  @override
  String get tabWorld => 'Mi mundo';

  @override
  String get tabStats => 'Estadísticas';

  @override
  String get tabSettings => 'Ajustes';

  @override
  String get phaseFocus => 'Enfoque';

  @override
  String get phaseShortBreak => 'Descanso corto';

  @override
  String get phaseLongBreak => 'Descanso largo';

  @override
  String get start => 'Empezar';

  @override
  String get pause => 'Pausa';

  @override
  String get resume => 'Reanudar';

  @override
  String get giveUp => 'Rendirse';

  @override
  String get skipBreak => 'Saltar descanso';

  @override
  String pausesLeft(int count) {
    return 'Quedan $count pausas';
  }

  @override
  String get noPausesLeft => 'No quedan pausas, ¡tú puedes!';

  @override
  String pausedHint(int minutes) {
    return 'En pausa. Vuelve en $minutes min o lo más nuevo de tu mundo se marchitará.';
  }

  @override
  String growing(String name) {
    return 'Creciendo: $name';
  }

  @override
  String get giveUpTitle => '¿Abandonar esta sesión?';

  @override
  String get giveUpBody =>
      'Lo más nuevo de tu mundo se marchitará un poco. Una sesión completada lo recupera.';

  @override
  String get giveUpGraceBody => 'Acabas de empezar, nada se marchitará.';

  @override
  String get keepGoing => 'Seguir';

  @override
  String get giveUpConfirm => 'Rendirse';

  @override
  String get sessionDoneTitle => '¡Sesión completada!';

  @override
  String rewardMinutes(int minutes) {
    return '+$minutes min de estudio';
  }

  @override
  String rewardCoins(int coins) {
    return '+$coins monedas';
  }

  @override
  String newLevelUnlocked(String name) {
    return 'Nuevo desbloqueado: $name';
  }

  @override
  String get revived => 'Todo lo marchito vuelve a estar fresco ✨';

  @override
  String get wiltedTitle => 'Lo más nuevo se desgastó un poco';

  @override
  String get notWiltedTitle => 'Sesión terminada';

  @override
  String get pauseTooLongTitle => 'La pausa fue demasiado larga';

  @override
  String get breakDoneTitle => 'Se acabó el descanso';

  @override
  String get breakDoneBody => '¿Listo para otra sesión de enfoque?';

  @override
  String get startBreak => 'Empezar descanso';

  @override
  String get startFocus => 'Empezar enfoque';

  @override
  String get ok => 'OK';

  @override
  String get notifFocusTitle => 'Sesión de enfoque completada 🎉';

  @override
  String get notifFocusBody =>
      '¡Sesión completada, tu mundo ha crecido! Hora del descanso.';

  @override
  String get notifBreakTitle => 'Se acabó el descanso';

  @override
  String get notifBreakBody => 'Hagamos crecer algo nuevo.';

  @override
  String get motivationDone0 => '¡Buen trabajo, un paso más cerca! 🌟';

  @override
  String get motivationDone1 => 'Tu mundo te lo agradece 🌍';

  @override
  String get motivationDone2 => 'El enfoque te sienta bien ✨';

  @override
  String get motivationDone3 => 'Sesiones pequeñas, grandes sueños 💪';

  @override
  String get motivationDone4 => 'Apareciste, y eso es lo que cuenta 💛';

  @override
  String get motivationWilt0 => 'Ibas por la mitad 💫 ¿Otra sesión?';

  @override
  String get motivationWilt1 =>
      'Todos necesitamos una pausa. Vuelve cuando estés listo 💛';

  @override
  String get motivationWilt2 =>
      'Tranquilo, volverá a brillar con la próxima sesión 🌸';

  @override
  String get motivationWilt3 =>
      'Tu yo de mañana agradecerá que lo intentes de nuevo ✨';

  @override
  String get motivationWilt4 =>
      'Los pasos pequeños también cuentan. ¿Probamos una más corta? 🐢';

  @override
  String get chooseThemeTitle => 'Elige tu mundo';

  @override
  String get chooseThemeBody =>
      '¿Qué te gustaría hacer crecer mientras estudias? Puedes cambiarlo cuando quieras.';

  @override
  String get continueBtn => 'Continuar';

  @override
  String coins(int coins) {
    return '$coins monedas';
  }

  @override
  String themeMinutes(int minutes) {
    return '$minutes min en este mundo';
  }

  @override
  String get changeTheme => 'Cambiar de mundo';

  @override
  String get levels => 'Niveles';

  @override
  String get myCollection => 'Mi colección';

  @override
  String get emptyCollection =>
      '¡Completa una sesión de enfoque para hacer crecer la primera!';

  @override
  String unlockWithTime(int minutes) {
    return 'Se desbloquea a los $minutes min';
  }

  @override
  String buyFor(int price) {
    return '$price 🪙';
  }

  @override
  String get selected => 'Seleccionado';

  @override
  String get select => 'Seleccionar';

  @override
  String get notEnoughCoins =>
      'Aún no tienes monedas suficientes, ¡sigue estudiando!';

  @override
  String unlocked(String name) {
    return 'Desbloqueado: $name';
  }

  @override
  String get statsToday => 'Hoy';

  @override
  String get statsWeek => 'Esta semana';

  @override
  String get statsTotal => 'Total';

  @override
  String get statsStreak => 'Racha';

  @override
  String get statsLongest => 'Mejor racha';

  @override
  String get statsSessions => 'Sesiones';

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String get last7Days => 'Últimos 7 días';

  @override
  String get settingsTimer => 'Temporizador';

  @override
  String get focusMinutes => 'Duración del enfoque';

  @override
  String get shortBreakMinutes => 'Descanso corto';

  @override
  String get longBreakMinutes => 'Descanso largo';

  @override
  String get longBreakEvery => 'Descanso largo tras';

  @override
  String sessionsCount(int count) {
    return '$count sesiones';
  }

  @override
  String get settingsAppearance => 'Apariencia';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get languageSystem => 'Idioma del dispositivo';

  @override
  String get settingsAppliesNext =>
      'Los cambios del temporizador se aplican en la próxima sesión.';

  @override
  String get loading => 'Cargando…';

  @override
  String get errorGeneric => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String semanticTimer(int minutes, int seconds) {
    return 'Quedan $minutes minutos $seconds segundos';
  }

  @override
  String get studyInThisWorld => 'Estudiar en este mundo';

  @override
  String get currentWorld => 'Estás aquí';

  @override
  String get lockedDuringSession => 'No se puede cambiar durante una sesión.';

  @override
  String get buildThis => 'Construir esto';

  @override
  String get buildingNext => 'Siguiente en construirse';

  @override
  String get underConstruction => 'En construcción';

  @override
  String builtTimes(int count) {
    return 'Construido $count veces';
  }

  @override
  String get notBuiltYet =>
      'Aún sin construir. ¡Constrúyelo con una sesión de enfoque!';

  @override
  String openedOn(String date) {
    return 'Abierto: $date';
  }

  @override
  String minutesOnBuilding(int minutes) {
    return 'Estudiaste $minutes min en esto';
  }

  @override
  String get wiltedBuilding => 'Algo deteriorado. La próxima sesión lo repara.';

  @override
  String lockedNeeds(int minutes, int price) {
    return 'Se abre tras $minutes min o por $price monedas';
  }

  @override
  String get reduceMotion => 'Reducir movimiento';

  @override
  String get reduceMotionBody => 'Desactiva las animaciones del mundo';

  @override
  String worldSceneLabel(String name, int built, int total) {
    return '$name: $built de $total conseguidos';
  }

  @override
  String get tapThemeToChange => 'Toca para cambiar de mundo';

  @override
  String get ambientSound => 'Sonido ambiente';

  @override
  String get ambientSoundBody =>
      'Un zumbido suave en el espacio, burbujas y agua bajo el mar';

  @override
  String themeRetired(String name, String next) {
    return 'El mundo «$name» se retiró. Te llevamos a $next; tus monedas y minutos están a salvo.';
  }

  @override
  String get panelExpand => 'Ampliar panel';

  @override
  String get panelCollapse => 'Reducir panel';

  @override
  String get realSeasons => 'Estaciones reales';

  @override
  String get realSeasonsBody => 'El huerto sigue la estación del calendario';

  @override
  String plantedOn(String date) {
    return 'Plantado: $date';
  }

  @override
  String treesOf(int count) {
    return '$count árboles de esta fruta';
  }

  @override
  String get zoneOpened => '¡Se abrió una nueva zona!';

  @override
  String get greetingIstanbul => 'Merhaba';

  @override
  String get factIstanbul =>
      'Estambul es la única gran ciudad que se extiende por dos continentes.';

  @override
  String get greetingParis => 'Bonjour';

  @override
  String get factParis =>
      'La Torre Eiffel crece unos 15 cm con el calor del verano.';

  @override
  String get greetingRome => 'Ciao';

  @override
  String get factRome =>
      'Cada día se lanzan miles de euros en monedas a la Fontana di Trevi.';

  @override
  String get greetingTokyo => 'Konnichiwa';

  @override
  String get factTokyo =>
      'Tokio es el área metropolitana más poblada del mundo.';

  @override
  String get greetingCairo => 'Marhaba';

  @override
  String get factCairo =>
      'Las pirámides de Guiza son la única maravilla del mundo antiguo que sigue en pie.';

  @override
  String get greetingNewYork => 'Hello';

  @override
  String get factNewYork => 'En Nueva York se hablan más de 800 idiomas.';

  @override
  String get greetingRio => 'Olá';

  @override
  String get factRio => 'El Cristo Redentor se terminó en 1931.';

  @override
  String get greetingSydney => 'G\'day';

  @override
  String get factSydney =>
      'El tejado de la Ópera está cubierto por más de un millón de azulejos.';

  @override
  String get passport => 'Pasaporte';

  @override
  String get passportHint => 'Cada sesión vuela a una ciudad y añade un sello.';

  @override
  String localTime(String time) {
    return 'Hora local $time';
  }

  @override
  String visitedOn(String date) {
    return 'Visitado: $date';
  }

  @override
  String minutesInCity(int minutes) {
    return 'Estudiaste $minutes min aquí';
  }

  @override
  String get notVisitedYet => 'Aún no visitado';

  @override
  String get backToMap => 'Volver al mapa';

  @override
  String flyingTo(String name) {
    return 'Volando a: $name';
  }

  @override
  String get mapPacific => 'Océano Pacífico';

  @override
  String get mapAtlantic => 'Océano Atlántico';

  @override
  String get mapIndian => 'Océano Índico';

  @override
  String get mapArctic => 'Océano Ártico';

  @override
  String get mapSouthern => 'Océano Austral';

  @override
  String get mapNorthAmerica => 'América del Norte';

  @override
  String get mapSouthAmerica => 'América del Sur';

  @override
  String get mapEurope => 'Europa';

  @override
  String get mapAfrica => 'África';

  @override
  String get mapAsia => 'Asia';

  @override
  String get mapOceania => 'Oceanía';

  @override
  String get mapAntarctica => 'Antártida';

  @override
  String get passportCityStamps => 'Sellos de ciudades';

  @override
  String get passportSpecialStamps => 'Sellos especiales';

  @override
  String get passportSpecialHint =>
      'Se ganan según cómo viajas. Toca uno para ver cómo.';

  @override
  String get stampLocked => 'Aún no conseguido';

  @override
  String stampEarnedOn(String date) {
    return 'Conseguido el $date';
  }

  @override
  String newSpecialStamp(String name) {
    return 'Nuevo sello especial: $name';
  }

  @override
  String get statFlights => 'Vuelos';

  @override
  String get statDistance => 'Distancia';

  @override
  String get statCities => 'Ciudades';

  @override
  String get statContinents => 'Continentes';

  @override
  String kmShort(String km) {
    return '$km km';
  }

  @override
  String get stampFirstFlight => 'Primer vuelo';

  @override
  String get stampFirstFlightHow => 'Vuela a una ciudad nueva por primera vez.';

  @override
  String get stampEurope => 'Europa';

  @override
  String get stampEuropeHow => 'Estudia en una ciudad europea.';

  @override
  String get stampAsia => 'Asia';

  @override
  String get stampAsiaHow => 'Estudia en una ciudad asiática.';

  @override
  String get stampAfrica => 'África';

  @override
  String get stampAfricaHow => 'Estudia en una ciudad africana.';

  @override
  String get stampNorthAmerica => 'América del Norte';

  @override
  String get stampNorthAmericaHow => 'Estudia en una ciudad norteamericana.';

  @override
  String get stampSouthAmerica => 'América del Sur';

  @override
  String get stampSouthAmericaHow => 'Estudia en una ciudad sudamericana.';

  @override
  String get stampOceania => 'Oceanía';

  @override
  String get stampOceaniaHow => 'Estudia en una ciudad de Oceanía.';

  @override
  String get stampEquator => 'Cruce del ecuador';

  @override
  String get stampEquatorHow => 'Vuela de un hemisferio al otro.';

  @override
  String get stampLongHaul => 'Largo recorrido';

  @override
  String get stampLongHaulHow => 'Haz un solo vuelo de 8.000 km o más.';

  @override
  String get stampNightLanding => 'Aterrizaje nocturno';

  @override
  String get stampNightLandingHow =>
      'Aterriza en una ciudad cuando allí es de noche.';

  @override
  String get stampHomecoming => 'Regreso a casa';

  @override
  String get stampHomecomingHow => 'Vuelve a Estambul después de un viaje.';

  @override
  String get stampExplorer => 'Explorador';

  @override
  String get stampExplorerHow => 'Vuela 10.000 km en total.';

  @override
  String get stampAroundTheWorld => 'La vuelta al mundo';

  @override
  String get stampAroundTheWorldHow =>
      'Vuela 40.075 km en total, una vuelta al ecuador.';

  @override
  String get stampFrequentFlyer => 'Viajero frecuente';

  @override
  String get stampFrequentFlyerHow => 'Haz 10 vuelos.';

  @override
  String get stampGoldFlyer => 'Viajero oro';

  @override
  String get stampGoldFlyerHow => 'Haz 25 vuelos.';

  @override
  String get stampWorldTour => 'Gira mundial completa';

  @override
  String get stampWorldTourHow => 'Visita todas las ciudades de la gira.';

  @override
  String get tabTogether => 'Juntos';

  @override
  String get togetherTitle => 'Estudiar juntos';

  @override
  String get togetherSubtitle =>
      'Concéntrate a la vez que tus amigos. Las salas solo se abren con un código de invitación.';

  @override
  String get cafeCardTitle => 'Estudiar en la cafetería';

  @override
  String get cafeCardBody => 'Tú eliges el foco, la pausa y las rondas';

  @override
  String get roomRounds => 'Rondas';

  @override
  String get flightCardTitle => 'Volar juntos';

  @override
  String get flightCardBody => 'Elige una ruta y volad juntos';

  @override
  String get joinWithCode => 'Unirse con un código';

  @override
  String get codeHint => 'p. ej. K7P2QM';

  @override
  String get join => 'Unirse';

  @override
  String get codeNotFound =>
      'No hay ninguna sala abierta con ese código, o está llena.';

  @override
  String get demoNote =>
      'Vista previa: por ahora los demás son amigos de ejemplo. Las salas reales llegarán con las cuentas.';

  @override
  String get myTable => 'Mi mesa';

  @override
  String get inviteCode => 'Código de invitación';

  @override
  String get codeCopied => 'Código copiado';

  @override
  String get startTogether => 'Todos listos, empezar';

  @override
  String get waitingHost => 'Esperando a que el anfitrión empiece…';

  @override
  String get roomFocus => 'Enfoque';

  @override
  String get roomBreak => 'Descanso';

  @override
  String get roomLayover => 'Escala';

  @override
  String get roomLeave => 'Salir';

  @override
  String get roomLeaveTitle => '¿Salir de la sala?';

  @override
  String get roomLeaveBody =>
      'Los demás siguen; solo tu planta más nueva se marchita.';

  @override
  String get flightLeaveTitle => '¿Saltar en paracaídas?';

  @override
  String get flightLeaveBody =>
      'El avión sigue volando; solo tu planta más nueva se marchita.';

  @override
  String get stay => 'Quedarse';

  @override
  String get roomDoneTitle => '¡Lo lograsteis juntos!';

  @override
  String roomDoneBody(Object minutes, Object coins) {
    return '$minutes min de enfoque, $coins monedas ganadas.';
  }

  @override
  String landedIn(Object city) {
    return '¡Aterrizaste en $city! 🛬';
  }

  @override
  String seatsLeft(Object count) {
    return 'Quedan $count asientos';
  }

  @override
  String get planFrom => 'Desde';

  @override
  String get planTo => 'Hasta';

  @override
  String planSummary(Object km, Object minutes) {
    return '$km km · $minutes min de enfoque';
  }

  @override
  String planLegs(Object count) {
    return '$count tramos, con escalas de 10 min';
  }

  @override
  String get createFlight => 'Crear el vuelo';

  @override
  String get openTable => 'Abrir una mesa';

  @override
  String get memberLeft => 'se fue';

  @override
  String get you => 'Tú';

  @override
  String get passportGroupStamps => 'Sellos de vuelos en grupo';

  @override
  String get passportGroupHint =>
      'Cada ciudad donde aterrizas con amigos sella tu pasaporte.';

  @override
  String newCityStamp(Object city) {
    return '¡$city quedó sellada en tu pasaporte!';
  }

  @override
  String get statsCalendar => 'Últimas 12 semanas';

  @override
  String get statsHours => '¿A qué hora del día?';

  @override
  String get statsBestDay => 'Mejor día';

  @override
  String get statsAverage => 'Media diaria';

  @override
  String get statsLess => 'Menos';

  @override
  String get statsMore => 'Más';

  @override
  String get statsEmptyTitle => 'Aún no hay estadísticas';

  @override
  String get statsEmptyBody =>
      'Termina tu primera sesión de enfoque y aquí aparecerán tu racha, gráficos y calendario.';

  @override
  String statsStreakHint(int count) {
    return 'Racha más larga: $count días';
  }

  @override
  String get statsKeepGoing => '¡Una sesión hoy mantiene viva tu racha!';

  @override
  String get statsStreakToday => 'Hoy estudiaste, la racha continúa';

  @override
  String statsDayValue(String day, int minutes) {
    return '$day: $minutes min';
  }

  @override
  String statsHourValue(int hour, int minutes) {
    return '$hour:00 · $minutes min';
  }

  @override
  String get introSkip => 'Saltar';

  @override
  String get introNext => 'Siguiente';

  @override
  String get introStart => 'Empecemos';

  @override
  String get intro1Title => 'Concéntrate y tu mundo crece';

  @override
  String get intro1Body =>
      'Cada sesión de enfoque añade algo a tu mundo: un árbol, un animal, un edificio, una ciudad.';

  @override
  String get intro2Title => 'Un empujoncito amable';

  @override
  String get intro2Body =>
      'Si te rindes a medias, solo se marchita tu planta más nueva. Termina la siguiente sesión y vuelve a la vida.';

  @override
  String get intro3Title => 'Estudiar juntos';

  @override
  String get intro3Body =>
      'Concéntrate con amigos en una mesa de cafetería o en un vuelo, con un temporizador compartido.';

  @override
  String get roomNameTitle => 'Ponle nombre a tu sala';

  @override
  String get roomNameHint => 'p. ej. Sala de lectura';

  @override
  String get roomPresetReading => 'Sala de lectura';

  @override
  String get roomPresetExam => 'Preparación de exámenes';

  @override
  String get roomPresetCode => 'Programación';

  @override
  String get roomPresetLanguage => 'Práctica de idiomas';

  @override
  String get roomPresetQuiet => 'Estudio en silencio';

  @override
  String get roomCreate => 'Abrir sala';

  @override
  String get friendsTitle => 'Amigos';

  @override
  String get friendsEmpty =>
      'Aún no tienes amigos. Añade a alguien con su código de amigo.';

  @override
  String get addFriend => 'Añadir amigo';

  @override
  String get myFriendCode => 'Tu código de amigo';

  @override
  String get myFriendCodeBody =>
      'Envía este código a un amigo para que pueda añadirte.';

  @override
  String get friendCodeHint => 'Código de tu amigo';

  @override
  String friendAdded(String name) {
    return '$name ya es tu amigo 🎉';
  }

  @override
  String get friendNotFound =>
      'Ese código no es válido o esa persona ya está en tu lista.';

  @override
  String get friendOnline => 'En línea';

  @override
  String get friendOffline => 'Desconectado';

  @override
  String friendInRoom(String room) {
    return 'Estudiando · $room';
  }

  @override
  String get removeFriend => 'Eliminar amigo';

  @override
  String get poke => 'Dar un toque';

  @override
  String get sendCoffee => 'Enviar un café';

  @override
  String pokeSent(String name) {
    return 'Le diste un toque a $name 👉';
  }

  @override
  String pokeWait(String name) {
    return 'Espera un momento, acabas de darle un toque a $name.';
  }

  @override
  String coffeeSent(String name) {
    return 'Café enviado a $name ☕';
  }

  @override
  String eventPoke(String name) {
    return '$name te dio un toque 👉';
  }

  @override
  String eventCoffee(String name) {
    return '$name te envió un café ☕';
  }

  @override
  String eventJoinedRoom(String name, String room) {
    return '$name entró en «$room»';
  }

  @override
  String eventFriendAdded(String name) {
    return 'Tú y $name ya sois amigos';
  }

  @override
  String eventMyPoke(String name) {
    return 'Le diste un toque a $name';
  }

  @override
  String eventMyCoffee(String name) {
    return 'Le enviaste un café a $name';
  }

  @override
  String get activityTitle => 'Actividad';

  @override
  String get activityEmpty =>
      'Nada todavía. ¿Por qué no le das un toque a un amigo?';

  @override
  String get pokeBack => 'Devolver el toque';

  @override
  String get justNow => 'ahora mismo';

  @override
  String minutesAgo(int minutes) {
    return 'hace $minutes min';
  }

  @override
  String hoursAgo(int hours) {
    return 'hace $hours h';
  }

  @override
  String get roomSoundOn => 'Activar ambiente';

  @override
  String get roomSoundOff => 'Desactivar ambiente';

  @override
  String seatsSummary(int count) {
    return '$count estudiando';
  }

  @override
  String get colorTheme => 'Tema de color';

  @override
  String get paletteSage => 'Salvia';

  @override
  String get paletteLavender => 'Lavanda';

  @override
  String get paletteOcean => 'Océano';

  @override
  String get paletteRose => 'Rosa';

  @override
  String get paletteAmber => 'Ámbar';

  @override
  String get myCharacter => 'Mi personaje';

  @override
  String get editCharacter => 'Edita tu personaje';

  @override
  String get editCharacterBody =>
      'Elige pelo, ropa y accesorios; así te verán en la cafetería y en el avión.';

  @override
  String get characterRandom => 'Sorpréndeme';

  @override
  String get tabSkin => 'Piel';

  @override
  String get tabHair => 'Pelo';

  @override
  String get tabClothes => 'Ropa';

  @override
  String get tabAccessories => 'Accesorios';

  @override
  String get skinTone => 'Tono de piel';

  @override
  String get hairStyle => 'Peinado';

  @override
  String get hairColor => 'Color de pelo';

  @override
  String get topColor => 'Parte de arriba';

  @override
  String get legsColor => 'Pantalón';

  @override
  String get headItem => 'En la cabeza';

  @override
  String get faceItem => 'En la cara';

  @override
  String get accessoryColor => 'Color del accesorio';

  @override
  String get optionNone => 'Ninguno';

  @override
  String get hairShort => 'Corto';

  @override
  String get hairLong => 'Largo';

  @override
  String get hairBun => 'Moño';

  @override
  String get hairCurly => 'Rizado';

  @override
  String get hairBob => 'Bob';

  @override
  String get hairPonytail => 'Coleta';

  @override
  String get hairNone => 'Calvo';

  @override
  String get itemCap => 'Gorra';

  @override
  String get itemBeanie => 'Gorro';

  @override
  String get itemHeadphones => 'Auriculares';

  @override
  String get itemBow => 'Lazo';

  @override
  String get itemGlasses => 'Gafas';

  @override
  String get itemSunglasses => 'Gafas de sol';

  @override
  String get itemBeard => 'Barba';

  @override
  String get focusSoundTitle => 'Sonido de enfoque';

  @override
  String get focusSoundWorld => 'Sonido del mundo';

  @override
  String get soundOff => 'Apagado';

  @override
  String get soundNature => 'Naturaleza y ruido';

  @override
  String get soundMusic => 'Música';

  @override
  String get soundRain => 'Lluvia';

  @override
  String get soundForest => 'Bosque';

  @override
  String get soundOcean => 'Olas del mar';

  @override
  String get soundFire => 'Chimenea';

  @override
  String get soundSpace => 'Espacio';

  @override
  String get soundBrown => 'Ruido marrón';

  @override
  String get soundCafe => 'Cafetería';

  @override
  String get soundCabin => 'Cabina de avión';

  @override
  String get soundPiano => 'Piano tranquilo';

  @override
  String get soundPad => 'Ambiental';

  @override
  String get showWorld => 'Ver mi mundo';

  @override
  String get backToFocus => 'Volver al enfoque';

  @override
  String get settingsFocusMode => 'Modo enfoque';

  @override
  String get focusFullscreen => 'Enfoque a pantalla completa';

  @override
  String get focusFullscreenBody =>
      'Las sesiones se abren a pantalla completa con el temporizador y lo que estás haciendo crecer';

  @override
  String get strictMode => 'Modo estricto';

  @override
  String get strictModeBody =>
      'Salir de la app durante el enfoque termina la sesión';

  @override
  String get strictGrace => 'Tiempo permitido fuera de la app';

  @override
  String strictGraceValue(int seconds) {
    return '$seconds s';
  }

  @override
  String get strictFailedTitle => 'Sesión terminada';

  @override
  String get strictFailedBody =>
      'Saliste de la app en modo estricto, así que esta sesión no contó. Lo más nuevo se desgastó un poco.';

  @override
  String get strictNotifTitle => '¡Vuelve a Focus: Study Mate!';

  @override
  String strictNotifBody(int seconds) {
    return 'Modo estricto activo: vuelve en $seconds segundos o la sesión terminará.';
  }

  @override
  String get strictLocked =>
      'Salir de la app está desactivado hasta que termine la sesión.';

  @override
  String get inviteFriend => 'Invitar a un amigo';

  @override
  String inviteMessage(String code) {
    return '¡Concentrémonos juntos en Focus: Study Mate! Agrégame con mi código: $code';
  }

  @override
  String get messageFriend => 'Mensaje';

  @override
  String get chatHint => 'Escribe un mensaje…';

  @override
  String get chatSend => 'Enviar';

  @override
  String chatEmpty(String name) {
    return 'Saluda a $name 👋';
  }

  @override
  String eventMessage(String name) {
    return '$name te envió un mensaje 💬';
  }

  @override
  String get quick1 => '¡A estudiar! 📚';

  @override
  String get quick2 => '¿En qué estás trabajando?';

  @override
  String get quick3 => '¿Descanso? ☕';

  @override
  String get quick4 => '¡Tú puedes! 💪';

  @override
  String get reply1 => '¡Claro, me apunto! 📚';

  @override
  String get reply2 => 'Ahora mates, casi termino.';

  @override
  String get reply3 => '¡Gracias, tú también! 💪';

  @override
  String get reply4 => '¿Café después de esta sesión? ☕';

  @override
  String get parachuteBye => '¡Nos vemos en tierra! 🪂';

  @override
  String get parachuteCost =>
      'Enfoque a medias: lo más nuevo se desgastó un poco 🥀';

  @override
  String get visitWorld => 'Visitar su mundo';

  @override
  String get leaveHeart => 'Dejar un corazón';

  @override
  String get heartSent => '¡Corazón enviado! ❤️';

  @override
  String get leaderboard => 'Clasificación';

  @override
  String get rankWeek => 'Esta semana';

  @override
  String get rankMonth => 'Este mes';

  @override
  String get rankAll => 'Siempre';

  @override
  String playerLevel(int level) {
    return 'Nivel $level';
  }

  @override
  String levelToNext(int minutes) {
    return '$minutes min para el siguiente nivel';
  }

  @override
  String get rankYou => 'Tú';

  @override
  String rankPlace(int place) {
    return 'Vas en el puesto $place';
  }

  @override
  String rankBehind(int minutes, String name) {
    return '$minutes min para superar a $name';
  }

  @override
  String get rankLeading => '¡Vas primero! Sigue así 🏆';

  @override
  String get weeklyChampion => '¡Fuiste el campeón de la semana pasada! 🏆';

  @override
  String weeklyPodium(int place) {
    return '¡La semana pasada quedaste en el puesto $place! 🎉';
  }

  @override
  String get weeklyRecap => 'Ha empezado una nueva semana';

  @override
  String weeklyMinutes(int minutes) {
    return 'La semana pasada te concentraste $minutes min.';
  }

  @override
  String weeklyPrize(int coins) {
    return '+$coins 🪙 de premio';
  }

  @override
  String get weeklyGo => 'Demuéstralo también esta semana 💪';

  @override
  String get weeklyNice => '¡Genial!';

  @override
  String overtaken(String name) {
    return '¡$name te ha superado! Empieza un enfoque para recuperarlo 🔥';
  }

  @override
  String heldNotices(int count) {
    return 'Llegaron $count avisos mientras te concentrabas';
  }

  @override
  String get seeAll => 'Ver';

  @override
  String get greetingLondon => 'Hello';

  @override
  String get factLondon =>
      'Big Ben es en realidad el nombre de la gran campana de la torre del reloj.';

  @override
  String get greetingMoscow => 'Privet';

  @override
  String get factMoscow =>
      'La catedral de San Basilio tiene nueve capillas, cada una con su propia cúpula.';

  @override
  String get greetingDubai => 'Marhaba';

  @override
  String get factDubai =>
      'El Burj Khalifa es el edificio más alto del mundo, con 828 metros.';

  @override
  String get greetingAgra => 'Namaste';

  @override
  String get factAgra =>
      'El mármol blanco del Taj Mahal parece cambiar de color del amanecer al anochecer.';

  @override
  String get greetingBeijing => 'Nǐ hǎo';

  @override
  String get factBeijing =>
      'El Templo del Cielo se construyó sin un solo clavo.';

  @override
  String get greetingCapeTown => 'Howzit';

  @override
  String get factCapeTown =>
      'La Montaña de la Mesa es una de las montañas más antiguas de la Tierra.';

  @override
  String get greetingAntarctica => 'Brrr!';

  @override
  String get factAntarctica =>
      'La Antártida guarda cerca del 70 % del agua dulce de la Tierra.';

  @override
  String get greetingMachuPicchu => 'Hola';

  @override
  String get factMachuPicchu =>
      'Machu Picchu fue construido por los incas sin usar argamasa.';

  @override
  String get greetingMexico => '¡Hola!';

  @override
  String get factMexico =>
      'En el equinoccio, una serpiente de sombra desciende por las escaleras de Chichén Itzá.';

  @override
  String get greetingSanFrancisco => 'Hey there';

  @override
  String get factSanFrancisco =>
      'El puente Golden Gate está pintado de un color llamado naranja internacional.';

  @override
  String get stampAntarctica => 'Antártida';

  @override
  String get stampAntarcticaHow => 'Estudia en la Antártida.';

  @override
  String friendFocusing(int minutes) {
    return 'Concentrado · $minutes min hoy';
  }

  @override
  String friendOnlineToday(int minutes) {
    return 'En línea · $minutes min hoy';
  }

  @override
  String get socialSignInTitle => 'Estudia con tus amigos';

  @override
  String get socialSignInBody =>
      'Inicia sesión para añadir amigos, darles un toque y ver quién se está concentrando. El resto de la app funciona sin cuenta.';

  @override
  String get signInWithApple => 'Iniciar sesión con Apple';

  @override
  String get signInFailed => 'No se pudo iniciar sesión. Inténtalo de nuevo.';

  @override
  String get nicknameTitle => '¿Cómo te verán tus amigos?';

  @override
  String get nicknameHint => 'Apodo';

  @override
  String get nicknameSave => 'Guardar';

  @override
  String get accountMenu => 'Cuenta';

  @override
  String get signOut => 'Cerrar sesión';

  @override
  String get deleteAccount => 'Eliminar cuenta';

  @override
  String get deleteAccountBody =>
      'Tu cuenta, tu lista de amigos y todo lo que enviaste se eliminarán para siempre. Tu jardín y tus estadísticas se quedan en este teléfono.';

  @override
  String get deleteAccountDone => 'Tu cuenta se ha eliminado.';

  @override
  String get actionFailed => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get blockFriend => 'Bloquear';

  @override
  String get blockFriendBody =>
      'Se eliminará y ya no podrá añadirte ni enviarte nada.';

  @override
  String get reportFriend => 'Denunciar';

  @override
  String get reportSent => 'Gracias, lo revisaremos.';

  @override
  String get renovate => 'Organizar';

  @override
  String get renovatePick => 'Toca algo para moverlo';

  @override
  String renovatePlace(String name) {
    return 'Ahora toca dónde va $name';
  }

  @override
  String get renovateCantGo => 'Eso no puede ir ahí';

  @override
  String get renovateUnlockFirst => 'Desbloquéalo primero';

  @override
  String get renovateDone => 'Listo';

  @override
  String get renovateReset => 'Restablecer';

  @override
  String get deskLaptop => 'Portátil';

  @override
  String get deskNotebook => 'Cuaderno';

  @override
  String get deskTablet => 'Tableta';

  @override
  String get deskBook => 'Libro';

  @override
  String get pickSeat => 'Toca una silla libre para sentarte';

  @override
  String get greetingMecca => 'As-salamu alaikum';

  @override
  String get factMecca =>
      'Cada año millones de peregrinos rodean la Kaaba, en el corazón de la Gran Mezquita.';

  @override
  String get charDone => 'Listo';

  @override
  String get charCancel => 'Cancelar';

  @override
  String get customColor => 'Cualquier color';

  @override
  String get outfitStyle => 'Estilo';

  @override
  String get hairSpiky => 'Puntas';

  @override
  String get hairBraids => 'Trenzas';

  @override
  String get hairAfro => 'Afro';

  @override
  String get hairMohawk => 'Cresta';

  @override
  String get hairWavy => 'Ondulado';

  @override
  String get itemBeret => 'Boina';

  @override
  String get itemBandana => 'Pañuelo';

  @override
  String get itemFlower => 'Flor';

  @override
  String get itemCrown => 'Corona';

  @override
  String get itemRoundGlasses => 'Gafas redondas';

  @override
  String get itemMustache => 'Bigote';

  @override
  String get itemEarrings => 'Pendientes';

  @override
  String get itemFreckles => 'Pecas';

  @override
  String get outfitHoodie => 'Sudadera';

  @override
  String get outfitCollar => 'Camisa';

  @override
  String get outfitJacket => 'Chaqueta';

  @override
  String get outfitTie => 'Corbata';

  @override
  String get outfitScarf => 'Bufanda';

  @override
  String get townBuild => 'Construir';

  @override
  String get townHintPick => 'Elige algo y toca una casilla';

  @override
  String townHintPlace(Object name) {
    return 'Toca dónde va $name';
  }

  @override
  String get townHintPaint => 'Toca casillas para pintar; otra vez para borrar';

  @override
  String get townHintSelected =>
      'Gíralo, quítalo o toca otra casilla para moverlo';

  @override
  String get townTabBuildings => 'Edificios';

  @override
  String get townTabDecor => 'Naturaleza';

  @override
  String get townTabGround => 'Suelo';

  @override
  String get townRoad => 'Camino';

  @override
  String get townWater => 'Estanque';

  @override
  String get townErase => 'Borrar';

  @override
  String get townTurn => 'Girar';

  @override
  String get townRemove => 'Quitar';

  @override
  String get townOnMap => 'En el mapa';

  @override
  String get townToPlace => 'Colocar';

  @override
  String openWithCoins(Object coins) {
    return 'Elígelo para abrirlo: $coins monedas';
  }

  @override
  String get decorTree => 'Árbol';

  @override
  String get decorPine => 'Pino';

  @override
  String get decorFlowers => 'Flores';

  @override
  String get decorFence => 'Valla';

  @override
  String get decorRock => 'Roca';

  @override
  String get decorKennel => 'Caseta';

  @override
  String get decorDock => 'Muelle';

  @override
  String get editWorld => 'Editar mi mundo';

  @override
  String get openRoom => 'Abrir sala';

  @override
  String get openRoomBody => 'Concéntrate a la vez que tus amigos';

  @override
  String get liveNow => 'Ahora';

  @override
  String get openRooms => 'Salas abiertas';

  @override
  String get noOpenRooms =>
      'No hay salas abiertas ahora. ¡Abre la primera mesa!';

  @override
  String get sitNext => 'Sentarse con ellos';

  @override
  String roomPeople(Object count) {
    return '$count personas';
  }

  @override
  String get inviteEmptyTitle => 'Mejor juntos';

  @override
  String get inviteEmptyBody =>
      'Invita a un amigo y estudiad en la misma mesa.';

  @override
  String get weeklyGoalTitle => 'Meta semanal del grupo';

  @override
  String weeklyGoalBody(Object done, Object goal) {
    return '$done / $goal h juntos';
  }

  @override
  String weeklyGoalDone(Object coins) {
    return '¡Meta cumplida! +$coins 🪙';
  }

  @override
  String get shareRoom => 'Compartir';

  @override
  String shareRoomMessage(Object code) {
    return '¡Ven a mi mesa en Focus: Study Mate! Código: $code';
  }

  @override
  String togetherBonus(Object coins) {
    return '+$coins 🪙 bonus en grupo';
  }

  @override
  String get togetherBonusHint =>
      'Las sesiones con un amigo dan +25 % de monedas';

  @override
  String jointStreak(Object count) {
    return 'Racha de $count días juntos';
  }

  @override
  String get settingsAbout => 'Acerca de';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get adPrivacy => 'Opciones de privacidad de anuncios';

  @override
  String get supportPage => 'Soporte';

  @override
  String get roomSignInTitle => 'Inicia sesión para estudiar juntos';

  @override
  String get roomSignInBody =>
      'Inicia sesión para estudiar en la misma sala que tus amigos. O únete como invitado solo con un nombre, sin cuenta.';

  @override
  String get roomNeedsNickname =>
      'Primero elige tu apodo en la pestaña Juntos.';

  @override
  String get signInWithGoogle => 'Iniciar sesión con Google';

  @override
  String get orGuest => 'o únete sin cuenta';

  @override
  String get guestNameHint => 'Tu nombre en la sala';

  @override
  String get continueAsGuest => 'Continuar como invitado';

  @override
  String get faceMood => 'Expresión';

  @override
  String get moodSmile => 'Sonrisa';

  @override
  String get moodGrin => 'Carcajada';

  @override
  String get moodWink => 'Guiño';

  @override
  String get moodSurprised => 'Sorprendido';

  @override
  String get moodSleepy => 'Somnoliento';

  @override
  String get moodCalm => 'Tranquilo';

  @override
  String get widgetPaused => 'En pausa';

  @override
  String get widgetIdle => '¿Listo para concentrarte?';

  @override
  String widgetStreak(int n) {
    return 'Racha de $n días';
  }

  @override
  String get watchToUnlock => 'Mira un vídeo para desbloquear';

  @override
  String get adNotReady =>
      'El vídeo aún no está listo. Inténtalo en un momento.';

  @override
  String get coinAdTitle => 'Monedas gratis';

  @override
  String coinAdBody(int coins) {
    return 'Mira un vídeo corto y consigue $coins monedas. Puedes hacerlo una vez cada 3 horas.';
  }

  @override
  String get coinAdWatch => 'Ver vídeo';

  @override
  String coinAdDone(int coins) {
    return '¡+$coins monedas!';
  }

  @override
  String get nameNotAllowed => 'Este nombre no está permitido. Elige otro.';

  @override
  String get termsOfUse => 'Términos de uso';

  @override
  String get signInAgree =>
      'Al continuar aceptas los Términos de uso y la Política de privacidad.';

  @override
  String get soundCredits => 'Créditos de sonido';

  @override
  String get soundCreditsNote =>
      'Grabaciones usadas en los sonidos de concentración, recortadas y en bucle para la app. Toca una para abrir su fuente.';
}
