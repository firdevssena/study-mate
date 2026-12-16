// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Focus: Study Mate';

  @override
  String get tabFocus => 'Foco';

  @override
  String get tabWorld => 'Meu mundo';

  @override
  String get tabStats => 'Estatísticas';

  @override
  String get tabSettings => 'Ajustes';

  @override
  String get phaseFocus => 'Foco';

  @override
  String get phaseShortBreak => 'Pausa curta';

  @override
  String get phaseLongBreak => 'Pausa longa';

  @override
  String get start => 'Começar';

  @override
  String get pause => 'Pausar';

  @override
  String get resume => 'Retomar';

  @override
  String get giveUp => 'Desistir';

  @override
  String get skipBreak => 'Pular pausa';

  @override
  String pausesLeft(int count) {
    return 'Restam $count pausas';
  }

  @override
  String get noPausesLeft => 'Sem pausas restantes, você consegue!';

  @override
  String pausedHint(int minutes) {
    return 'Pausado. Volte em $minutes min ou a novidade mais recente do seu mundo vai murchar.';
  }

  @override
  String growing(String name) {
    return 'Crescendo: $name';
  }

  @override
  String get giveUpTitle => 'Desistir desta sessão?';

  @override
  String get giveUpBody =>
      'A novidade mais recente do seu mundo vai murchar um pouco. Uma sessão concluída a recupera.';

  @override
  String get giveUpGraceBody => 'Você acabou de começar, nada vai murchar.';

  @override
  String get keepGoing => 'Continuar';

  @override
  String get giveUpConfirm => 'Desistir';

  @override
  String get sessionDoneTitle => 'Sessão concluída!';

  @override
  String rewardMinutes(int minutes) {
    return '+$minutes min de estudo';
  }

  @override
  String rewardCoins(int coins) {
    return '+$coins moedas';
  }

  @override
  String newLevelUnlocked(String name) {
    return 'Novo desbloqueado: $name';
  }

  @override
  String get revived => 'Tudo o que murchou está fresco de novo ✨';

  @override
  String get wiltedTitle => 'Sua criação mais nova se desgastou um pouco';

  @override
  String get notWiltedTitle => 'Sessão encerrada';

  @override
  String get pauseTooLongTitle => 'A pausa foi longa demais';

  @override
  String get breakDoneTitle => 'Fim da pausa';

  @override
  String get breakDoneBody => 'Pronto para outra sessão de foco?';

  @override
  String get startBreak => 'Começar pausa';

  @override
  String get startFocus => 'Começar foco';

  @override
  String get ok => 'OK';

  @override
  String get notifFocusTitle => 'Sessão de foco concluída 🎉';

  @override
  String get notifFocusBody =>
      'Sessão concluída, seu mundo cresceu. Hora da pausa!';

  @override
  String get notifBreakTitle => 'Fim da pausa';

  @override
  String get notifBreakBody => 'Vamos cultivar algo novo.';

  @override
  String get motivationDone0 => 'Muito bem, um passo mais perto! 🌟';

  @override
  String get motivationDone1 => 'Seu mundo agradece 🌍';

  @override
  String get motivationDone2 => 'O foco combina com você ✨';

  @override
  String get motivationDone3 => 'Sessões pequenas, sonhos grandes 💪';

  @override
  String get motivationDone4 => 'Você apareceu, é isso que importa 💛';

  @override
  String get motivationWilt0 => 'Você estava na metade 💫 Mais uma sessão?';

  @override
  String get motivationWilt1 =>
      'Todo mundo precisa de uma pausa. Volte quando estiver pronto 💛';

  @override
  String get motivationWilt2 =>
      'Não se preocupe, vai brilhar de novo na próxima sessão 🌸';

  @override
  String get motivationWilt3 =>
      'O você de amanhã vai agradecer por tentar de novo hoje ✨';

  @override
  String get motivationWilt4 =>
      'Pequenos passos também contam. Vamos tentar uma mais curta? 🐢';

  @override
  String get chooseThemeTitle => 'Escolha seu mundo';

  @override
  String get chooseThemeBody =>
      'O que você gostaria de cultivar enquanto estuda? Dá para trocar quando quiser.';

  @override
  String get continueBtn => 'Continuar';

  @override
  String coins(int coins) {
    return '$coins moedas';
  }

  @override
  String themeMinutes(int minutes) {
    return '$minutes min neste mundo';
  }

  @override
  String get changeTheme => 'Trocar de mundo';

  @override
  String get levels => 'Níveis';

  @override
  String get myCollection => 'Minha coleção';

  @override
  String get emptyCollection =>
      'Conclua uma sessão de foco para cultivar o primeiro!';

  @override
  String unlockWithTime(int minutes) {
    return 'Desbloqueia com $minutes min';
  }

  @override
  String buyFor(int price) {
    return '$price 🪙';
  }

  @override
  String get selected => 'Selecionado';

  @override
  String get select => 'Selecionar';

  @override
  String get notEnoughCoins => 'Ainda faltam moedas, continue estudando!';

  @override
  String unlocked(String name) {
    return 'Desbloqueado: $name';
  }

  @override
  String get statsToday => 'Hoje';

  @override
  String get statsWeek => 'Esta semana';

  @override
  String get statsTotal => 'Total';

  @override
  String get statsStreak => 'Sequência';

  @override
  String get statsLongest => 'Melhor sequência';

  @override
  String get statsSessions => 'Sessões';

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String get last7Days => 'Últimos 7 dias';

  @override
  String get settingsTimer => 'Cronômetro';

  @override
  String get focusMinutes => 'Duração do foco';

  @override
  String get shortBreakMinutes => 'Pausa curta';

  @override
  String get longBreakMinutes => 'Pausa longa';

  @override
  String get longBreakEvery => 'Pausa longa após';

  @override
  String sessionsCount(int count) {
    return '$count sessões';
  }

  @override
  String get settingsAppearance => 'Aparência';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get languageSystem => 'Idioma do dispositivo';

  @override
  String get settingsAppliesNext =>
      'As mudanças do cronômetro valem a partir da próxima sessão.';

  @override
  String get loading => 'Carregando…';

  @override
  String get errorGeneric => 'Algo deu errado. Tente novamente.';

  @override
  String semanticTimer(int minutes, int seconds) {
    return 'Faltam $minutes minutos $seconds segundos';
  }

  @override
  String get studyInThisWorld => 'Estudar neste mundo';

  @override
  String get currentWorld => 'Você está aqui';

  @override
  String get lockedDuringSession => 'Não dá para mudar durante uma sessão.';

  @override
  String get buildThis => 'Construir isto';

  @override
  String get buildingNext => 'Próximo a construir';

  @override
  String get underConstruction => 'Em construção';

  @override
  String builtTimes(int count) {
    return 'Construído $count vezes';
  }

  @override
  String get notBuiltYet =>
      'Ainda não construído. Construa com uma sessão de foco!';

  @override
  String openedOn(String date) {
    return 'Aberto: $date';
  }

  @override
  String minutesOnBuilding(int minutes) {
    return 'Você estudou $minutes min nisto';
  }

  @override
  String get wiltedBuilding =>
      'Um pouco desgastado. A próxima sessão conserta.';

  @override
  String lockedNeeds(int minutes, int price) {
    return 'Abre após $minutes min ou por $price moedas';
  }

  @override
  String get reduceMotion => 'Reduzir movimento';

  @override
  String get reduceMotionBody => 'Desativa as animações do mundo';

  @override
  String worldSceneLabel(String name, int built, int total) {
    return '$name: $built de $total conquistados';
  }

  @override
  String get tapThemeToChange => 'Toque para trocar de mundo';

  @override
  String get ambientSound => 'Som ambiente';

  @override
  String get ambientSoundBody =>
      'Um zumbido baixo no espaço, bolhas e água no fundo do mar';

  @override
  String themeRetired(String name, String next) {
    return 'O mundo “$name” foi aposentado. Levamos você para $next; suas moedas e minutos estão seguros.';
  }

  @override
  String get panelExpand => 'Expandir painel';

  @override
  String get panelCollapse => 'Recolher painel';

  @override
  String get realSeasons => 'Estações reais';

  @override
  String get realSeasonsBody => 'O pomar segue a estação do calendário';

  @override
  String plantedOn(String date) {
    return 'Plantado: $date';
  }

  @override
  String treesOf(int count) {
    return '$count árvores desta fruta';
  }

  @override
  String get zoneOpened => 'Uma nova área foi aberta!';

  @override
  String get greetingIstanbul => 'Merhaba';

  @override
  String get factIstanbul =>
      'Istambul é a única grande cidade que se estende por dois continentes.';

  @override
  String get greetingParis => 'Bonjour';

  @override
  String get factParis =>
      'A Torre Eiffel cresce cerca de 15 cm no calor do verão.';

  @override
  String get greetingRome => 'Ciao';

  @override
  String get factRome =>
      'Milhares de euros em moedas são jogados na Fontana di Trevi todos os dias.';

  @override
  String get greetingTokyo => 'Konnichiwa';

  @override
  String get factTokyo =>
      'Tóquio é a região metropolitana mais populosa do mundo.';

  @override
  String get greetingCairo => 'Marhaba';

  @override
  String get factCairo =>
      'As pirâmides de Gizé são a única maravilha do mundo antigo ainda de pé.';

  @override
  String get greetingNewYork => 'Hello';

  @override
  String get factNewYork => 'Mais de 800 idiomas são falados em Nova York.';

  @override
  String get greetingRio => 'Olá';

  @override
  String get factRio => 'O Cristo Redentor foi concluído em 1931.';

  @override
  String get greetingSydney => 'G\'day';

  @override
  String get factSydney =>
      'O telhado da Ópera é coberto por mais de um milhão de azulejos.';

  @override
  String get passport => 'Passaporte';

  @override
  String get passportHint =>
      'Cada sessão voa para uma cidade e adiciona um carimbo.';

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
    return 'Você estudou $minutes min aqui';
  }

  @override
  String get notVisitedYet => 'Ainda não visitado';

  @override
  String get backToMap => 'Voltar ao mapa';

  @override
  String flyingTo(String name) {
    return 'Voando para: $name';
  }

  @override
  String get mapPacific => 'Oceano Pacífico';

  @override
  String get mapAtlantic => 'Oceano Atlântico';

  @override
  String get mapIndian => 'Oceano Índico';

  @override
  String get mapArctic => 'Oceano Ártico';

  @override
  String get mapSouthern => 'Oceano Antártico';

  @override
  String get mapNorthAmerica => 'América do Norte';

  @override
  String get mapSouthAmerica => 'América do Sul';

  @override
  String get mapEurope => 'Europa';

  @override
  String get mapAfrica => 'África';

  @override
  String get mapAsia => 'Ásia';

  @override
  String get mapOceania => 'Oceania';

  @override
  String get mapAntarctica => 'Antártida';

  @override
  String get passportCityStamps => 'Carimbos de cidades';

  @override
  String get passportSpecialStamps => 'Carimbos especiais';

  @override
  String get passportSpecialHint =>
      'Conquistados pelo seu jeito de viajar. Toque em um para ver como.';

  @override
  String get stampLocked => 'Ainda não conquistado';

  @override
  String stampEarnedOn(String date) {
    return 'Conquistado em $date';
  }

  @override
  String newSpecialStamp(String name) {
    return 'Novo carimbo especial: $name';
  }

  @override
  String get statFlights => 'Voos';

  @override
  String get statDistance => 'Distância';

  @override
  String get statCities => 'Cidades';

  @override
  String get statContinents => 'Continentes';

  @override
  String kmShort(String km) {
    return '$km km';
  }

  @override
  String get stampFirstFlight => 'Primeiro voo';

  @override
  String get stampFirstFlightHow =>
      'Voe para uma cidade nova pela primeira vez.';

  @override
  String get stampEurope => 'Europa';

  @override
  String get stampEuropeHow => 'Estude em uma cidade europeia.';

  @override
  String get stampAsia => 'Ásia';

  @override
  String get stampAsiaHow => 'Estude em uma cidade asiática.';

  @override
  String get stampAfrica => 'África';

  @override
  String get stampAfricaHow => 'Estude em uma cidade africana.';

  @override
  String get stampNorthAmerica => 'América do Norte';

  @override
  String get stampNorthAmericaHow => 'Estude em uma cidade norte-americana.';

  @override
  String get stampSouthAmerica => 'América do Sul';

  @override
  String get stampSouthAmericaHow => 'Estude em uma cidade sul-americana.';

  @override
  String get stampOceania => 'Oceania';

  @override
  String get stampOceaniaHow => 'Estude em uma cidade da Oceania.';

  @override
  String get stampEquator => 'Travessia do equador';

  @override
  String get stampEquatorHow => 'Voe de um hemisfério para o outro.';

  @override
  String get stampLongHaul => 'Longa distância';

  @override
  String get stampLongHaulHow => 'Faça um único voo de 8.000 km ou mais.';

  @override
  String get stampNightLanding => 'Pouso noturno';

  @override
  String get stampNightLandingHow => 'Pouse em uma cidade quando lá for noite.';

  @override
  String get stampHomecoming => 'Volta para casa';

  @override
  String get stampHomecomingHow => 'Volte para Istambul depois de uma viagem.';

  @override
  String get stampExplorer => 'Explorador';

  @override
  String get stampExplorerHow => 'Voe 10.000 km no total.';

  @override
  String get stampAroundTheWorld => 'Volta ao mundo';

  @override
  String get stampAroundTheWorldHow =>
      'Voe 40.075 km no total, uma volta no equador.';

  @override
  String get stampFrequentFlyer => 'Viajante frequente';

  @override
  String get stampFrequentFlyerHow => 'Faça 10 voos.';

  @override
  String get stampGoldFlyer => 'Viajante ouro';

  @override
  String get stampGoldFlyerHow => 'Faça 25 voos.';

  @override
  String get stampWorldTour => 'Volta ao mundo completa';

  @override
  String get stampWorldTourHow => 'Visite todas as cidades do roteiro.';

  @override
  String get tabTogether => 'Juntos';

  @override
  String get togetherTitle => 'Estudar juntos';

  @override
  String get togetherSubtitle =>
      'Foque ao mesmo tempo que seus amigos. As salas só abrem com um código de convite.';

  @override
  String get cafeCardTitle => 'Estudar no café';

  @override
  String get cafeCardBody => 'Você define o foco, a pausa e as rodadas';

  @override
  String get roomRounds => 'Rodadas';

  @override
  String get flightCardTitle => 'Voar juntos';

  @override
  String get flightCardBody => 'Escolha uma rota e voem juntos';

  @override
  String get joinWithCode => 'Entrar com código de convite';

  @override
  String get codeHint => 'ex.: K7P2QM';

  @override
  String get join => 'Entrar';

  @override
  String get codeNotFound =>
      'Nenhuma sala aberta com esse código, ou ela está cheia.';

  @override
  String get demoNote =>
      'Prévia: por enquanto os outros são amigos de exemplo. Salas reais chegam com as contas.';

  @override
  String get myTable => 'Minha mesa';

  @override
  String get inviteCode => 'Código de convite';

  @override
  String get codeCopied => 'Código copiado';

  @override
  String get startTogether => 'Todos prontos, começar';

  @override
  String get waitingHost => 'Esperando o anfitrião começar…';

  @override
  String get roomFocus => 'Foco';

  @override
  String get roomBreak => 'Pausa';

  @override
  String get roomLayover => 'Escala';

  @override
  String get roomLeave => 'Sair';

  @override
  String get roomLeaveTitle => 'Sair da sala?';

  @override
  String get roomLeaveBody =>
      'Os outros continuam; só sua planta mais nova murcha.';

  @override
  String get flightLeaveTitle => 'Saltar de paraquedas?';

  @override
  String get flightLeaveBody =>
      'O avião segue voando; só sua planta mais nova murcha.';

  @override
  String get stay => 'Ficar';

  @override
  String get roomDoneTitle => 'Vocês conseguiram juntos!';

  @override
  String roomDoneBody(Object minutes, Object coins) {
    return '$minutes min de foco, $coins moedas ganhas.';
  }

  @override
  String landedIn(Object city) {
    return 'Pousou em $city! 🛬';
  }

  @override
  String seatsLeft(Object count) {
    return 'Restam $count lugares';
  }

  @override
  String get planFrom => 'De';

  @override
  String get planTo => 'Para';

  @override
  String planSummary(Object km, Object minutes) {
    return '$km km · $minutes min de foco';
  }

  @override
  String planLegs(Object count) {
    return '$count trechos, com escalas de 10 min';
  }

  @override
  String get createFlight => 'Criar o voo';

  @override
  String get openTable => 'Abrir uma mesa';

  @override
  String get memberLeft => 'saiu';

  @override
  String get you => 'Você';

  @override
  String get passportGroupStamps => 'Carimbos de voos em grupo';

  @override
  String get passportGroupHint =>
      'Cada cidade em que você pousa com amigos carimba seu passaporte.';

  @override
  String newCityStamp(Object city) {
    return '$city foi carimbada no seu passaporte!';
  }

  @override
  String get statsCalendar => 'Últimas 12 semanas';

  @override
  String get statsHours => 'Que hora do dia?';

  @override
  String get statsBestDay => 'Melhor dia';

  @override
  String get statsAverage => 'Média diária';

  @override
  String get statsLess => 'Menos';

  @override
  String get statsMore => 'Mais';

  @override
  String get statsEmptyTitle => 'Ainda sem estatísticas';

  @override
  String get statsEmptyBody =>
      'Termine sua primeira sessão de foco e sua sequência, gráficos e calendário aparecem aqui.';

  @override
  String statsStreakHint(int count) {
    return 'Maior sequência: $count dias';
  }

  @override
  String get statsKeepGoing => 'Uma sessão hoje mantém sua sequência viva!';

  @override
  String get statsStreakToday => 'Você estudou hoje, a sequência continua';

  @override
  String statsDayValue(String day, int minutes) {
    return '$day: $minutes min';
  }

  @override
  String statsHourValue(int hour, int minutes) {
    return '$hour:00 · $minutes min';
  }

  @override
  String get introSkip => 'Pular';

  @override
  String get introNext => 'Próximo';

  @override
  String get introStart => 'Vamos começar';

  @override
  String get intro1Title => 'Foque, e seu mundo cresce';

  @override
  String get intro1Body =>
      'Cada sessão de foco adiciona algo ao seu mundo: uma árvore, um animal, um prédio, uma cidade.';

  @override
  String get intro2Title => 'Um empurrãozinho gentil';

  @override
  String get intro2Body =>
      'Desista no meio e só sua planta mais nova murcha. Termine a próxima sessão e ela volta à vida.';

  @override
  String get intro3Title => 'Estudar juntos';

  @override
  String get intro3Body =>
      'Foque com amigos em uma mesa de café ou em um voo, com um cronômetro compartilhado.';

  @override
  String get roomNameTitle => 'Dê um nome à sala';

  @override
  String get roomNameHint => 'ex.: Sala de leitura';

  @override
  String get roomPresetReading => 'Sala de leitura';

  @override
  String get roomPresetExam => 'Preparação para provas';

  @override
  String get roomPresetCode => 'Programação';

  @override
  String get roomPresetLanguage => 'Prática de idiomas';

  @override
  String get roomPresetQuiet => 'Estudo em silêncio';

  @override
  String get roomCreate => 'Abrir sala';

  @override
  String get friendsTitle => 'Amigos';

  @override
  String get friendsEmpty =>
      'Ainda sem amigos. Adicione alguém com o código de amigo.';

  @override
  String get addFriend => 'Adicionar amigo';

  @override
  String get myFriendCode => 'Seu código de amigo';

  @override
  String get myFriendCodeBody =>
      'Envie este código a um amigo para que ele possa adicionar você.';

  @override
  String get friendCodeHint => 'Código do seu amigo';

  @override
  String friendAdded(String name) {
    return '$name agora é seu amigo 🎉';
  }

  @override
  String get friendNotFound =>
      'Esse código é inválido, ou essa pessoa já está na sua lista.';

  @override
  String get friendOnline => 'Online';

  @override
  String get friendOffline => 'Offline';

  @override
  String friendInRoom(String room) {
    return 'Estudando · $room';
  }

  @override
  String get removeFriend => 'Remover amigo';

  @override
  String get poke => 'Cutucar';

  @override
  String get sendCoffee => 'Enviar um café';

  @override
  String pokeSent(String name) {
    return 'Você cutucou $name 👉';
  }

  @override
  String pokeWait(String name) {
    return 'Espere um pouco, você acabou de cutucar $name.';
  }

  @override
  String coffeeSent(String name) {
    return 'Café enviado para $name ☕';
  }

  @override
  String eventPoke(String name) {
    return '$name cutucou você 👉';
  }

  @override
  String eventCoffee(String name) {
    return '$name enviou um café para você ☕';
  }

  @override
  String eventJoinedRoom(String name, String room) {
    return '$name entrou em “$room”';
  }

  @override
  String eventFriendAdded(String name) {
    return 'Você e $name agora são amigos';
  }

  @override
  String eventMyPoke(String name) {
    return 'Você cutucou $name';
  }

  @override
  String eventMyCoffee(String name) {
    return 'Você enviou um café para $name';
  }

  @override
  String get activityTitle => 'Atividade';

  @override
  String get activityEmpty => 'Nada ainda. Que tal cutucar um amigo?';

  @override
  String get pokeBack => 'Cutucar de volta';

  @override
  String get justNow => 'agora mesmo';

  @override
  String minutesAgo(int minutes) {
    return 'há $minutes min';
  }

  @override
  String hoursAgo(int hours) {
    return 'há $hours h';
  }

  @override
  String get roomSoundOn => 'Ligar o som ambiente';

  @override
  String get roomSoundOff => 'Desligar o som ambiente';

  @override
  String seatsSummary(int count) {
    return '$count estudando';
  }

  @override
  String get colorTheme => 'Tema de cores';

  @override
  String get paletteSage => 'Sálvia';

  @override
  String get paletteLavender => 'Lavanda';

  @override
  String get paletteOcean => 'Oceano';

  @override
  String get paletteRose => 'Rosa';

  @override
  String get paletteAmber => 'Âmbar';

  @override
  String get myCharacter => 'Meu personagem';

  @override
  String get editCharacter => 'Editar personagem';

  @override
  String get editCharacterBody =>
      'Escolha cabelo, roupas e acessórios; é assim que você aparece no café e no avião.';

  @override
  String get characterRandom => 'Me surpreenda';

  @override
  String get tabSkin => 'Pele';

  @override
  String get tabHair => 'Cabelo';

  @override
  String get tabClothes => 'Roupas';

  @override
  String get tabAccessories => 'Acessórios';

  @override
  String get skinTone => 'Tom de pele';

  @override
  String get hairStyle => 'Penteado';

  @override
  String get hairColor => 'Cor do cabelo';

  @override
  String get topColor => 'Blusa';

  @override
  String get legsColor => 'Calça';

  @override
  String get headItem => 'Na cabeça';

  @override
  String get faceItem => 'No rosto';

  @override
  String get accessoryColor => 'Cor do acessório';

  @override
  String get optionNone => 'Nenhum';

  @override
  String get hairShort => 'Curto';

  @override
  String get hairLong => 'Longo';

  @override
  String get hairBun => 'Coque';

  @override
  String get hairCurly => 'Cacheado';

  @override
  String get hairBob => 'Chanel';

  @override
  String get hairPonytail => 'Rabo de cavalo';

  @override
  String get hairNone => 'Careca';

  @override
  String get itemCap => 'Boné';

  @override
  String get itemBeanie => 'Gorro';

  @override
  String get itemHeadphones => 'Fones';

  @override
  String get itemBow => 'Laço';

  @override
  String get itemGlasses => 'Óculos';

  @override
  String get itemSunglasses => 'Óculos de sol';

  @override
  String get itemBeard => 'Barba';

  @override
  String get focusSoundTitle => 'Som de foco';

  @override
  String get focusSoundWorld => 'Som do mundo';

  @override
  String get soundOff => 'Desligado';

  @override
  String get soundNature => 'Natureza e ruído';

  @override
  String get soundMusic => 'Música';

  @override
  String get soundRain => 'Chuva';

  @override
  String get soundForest => 'Floresta';

  @override
  String get soundOcean => 'Ondas do mar';

  @override
  String get soundFire => 'Lareira';

  @override
  String get soundSpace => 'Espaço';

  @override
  String get soundBrown => 'Ruído marrom';

  @override
  String get soundCafe => 'Café';

  @override
  String get soundCabin => 'Cabine do avião';

  @override
  String get soundPiano => 'Piano calmo';

  @override
  String get soundPad => 'Ambiente';

  @override
  String get showWorld => 'Ver meu mundo';

  @override
  String get backToFocus => 'Voltar ao foco';

  @override
  String get settingsFocusMode => 'Modo foco';

  @override
  String get focusFullscreen => 'Foco em tela cheia';

  @override
  String get focusFullscreenBody =>
      'As sessões abrem em tela cheia com o cronômetro e o que você está cultivando';

  @override
  String get strictMode => 'Modo rigoroso';

  @override
  String get strictModeBody => 'Sair do app durante o foco encerra a sessão';

  @override
  String get strictGrace => 'Tempo permitido fora do app';

  @override
  String strictGraceValue(int seconds) {
    return '$seconds s';
  }

  @override
  String get strictFailedTitle => 'Sessão encerrada';

  @override
  String get strictFailedBody =>
      'Você saiu do app no modo rigoroso, então esta sessão não contou. Sua criação mais nova se desgastou um pouco.';

  @override
  String get strictNotifTitle => 'Volte para o Focus: Study Mate!';

  @override
  String strictNotifBody(int seconds) {
    return 'Modo rigoroso ativo: volte em $seconds segundos ou a sessão termina.';
  }

  @override
  String get strictLocked =>
      'Sair do app está desativado até a sessão terminar.';

  @override
  String get inviteFriend => 'Convidar um amigo';

  @override
  String inviteMessage(String code) {
    return 'Vamos focar juntos no Focus: Study Mate! Me adicione com meu código: $code';
  }

  @override
  String get messageFriend => 'Mensagem';

  @override
  String get chatHint => 'Escreva uma mensagem…';

  @override
  String get chatSend => 'Enviar';

  @override
  String chatEmpty(String name) {
    return 'Diga oi para $name 👋';
  }

  @override
  String eventMessage(String name) {
    return '$name te enviou uma mensagem 💬';
  }

  @override
  String get quick1 => 'Bora estudar! 📚';

  @override
  String get quick2 => 'No que você está trabalhando?';

  @override
  String get quick3 => 'Pausa? ☕';

  @override
  String get quick4 => 'Você consegue! 💪';

  @override
  String get reply1 => 'Claro, tô dentro! 📚';

  @override
  String get reply2 => 'Matemática agora, quase acabando.';

  @override
  String get reply3 => 'Valeu, você também! 💪';

  @override
  String get reply4 => 'Café depois desta sessão? ☕';

  @override
  String get parachuteBye => 'Nos vemos em terra! 🪂';

  @override
  String get parachuteCost =>
      'Foco pela metade: sua criação mais nova se desgastou um pouco 🥀';

  @override
  String get visitWorld => 'Visitar o mundo';

  @override
  String get leaveHeart => 'Deixar um coração';

  @override
  String get heartSent => 'Coração enviado! ❤️';

  @override
  String get leaderboard => 'Classificação';

  @override
  String get rankWeek => 'Esta semana';

  @override
  String get rankMonth => 'Este mês';

  @override
  String get rankAll => 'Sempre';

  @override
  String playerLevel(int level) {
    return 'Nível $level';
  }

  @override
  String levelToNext(int minutes) {
    return '$minutes min para o próximo nível';
  }

  @override
  String get rankYou => 'Você';

  @override
  String rankPlace(int place) {
    return 'Você está em $placeº';
  }

  @override
  String rankBehind(int minutes, String name) {
    return '$minutes min para passar $name';
  }

  @override
  String get rankLeading => 'Você está na frente! Continue 🏆';

  @override
  String get weeklyChampion => 'Você foi o campeão da semana passada! 🏆';

  @override
  String weeklyPodium(int place) {
    return 'Semana passada você ficou em $placeº! 🎉';
  }

  @override
  String get weeklyRecap => 'Uma nova semana começou';

  @override
  String weeklyMinutes(int minutes) {
    return 'Semana passada você focou $minutes min.';
  }

  @override
  String weeklyPrize(int coins) {
    return '+$coins 🪙 de prêmio';
  }

  @override
  String get weeklyGo => 'Mostre de novo esta semana 💪';

  @override
  String get weeklyNice => 'Ótimo!';

  @override
  String overtaken(String name) {
    return '$name passou você! Comece um foco para recuperar 🔥';
  }

  @override
  String heldNotices(int count) {
    return '$count notificações chegaram durante o foco';
  }

  @override
  String get seeAll => 'Ver';

  @override
  String get greetingLondon => 'Hello';

  @override
  String get factLondon =>
      'Big Ben é na verdade o nome do grande sino dentro da torre do relógio.';

  @override
  String get greetingMoscow => 'Privet';

  @override
  String get factMoscow =>
      'A Catedral de São Basílio tem nove capelas, cada uma com sua própria cúpula.';

  @override
  String get greetingDubai => 'Marhaba';

  @override
  String get factDubai =>
      'O Burj Khalifa é o prédio mais alto do mundo, com 828 metros.';

  @override
  String get greetingAgra => 'Namaste';

  @override
  String get factAgra =>
      'O mármore branco do Taj Mahal parece mudar de cor do amanhecer ao anoitecer.';

  @override
  String get greetingBeijing => 'Nǐ hǎo';

  @override
  String get factBeijing =>
      'O Templo do Céu foi construído sem um único prego.';

  @override
  String get greetingCapeTown => 'Howzit';

  @override
  String get factCapeTown =>
      'A Montanha da Mesa é uma das montanhas mais antigas da Terra.';

  @override
  String get greetingAntarctica => 'Brrr!';

  @override
  String get factAntarctica =>
      'A Antártida guarda cerca de 70% da água doce da Terra.';

  @override
  String get greetingMachuPicchu => 'Hola';

  @override
  String get factMachuPicchu =>
      'Machu Picchu foi construída pelos incas sem usar argamassa.';

  @override
  String get greetingMexico => '¡Hola!';

  @override
  String get factMexico =>
      'No equinócio, uma serpente de sombra desce pelas escadas de Chichén Itzá.';

  @override
  String get greetingSanFrancisco => 'Hey there';

  @override
  String get factSanFrancisco =>
      'A ponte Golden Gate é pintada com uma cor chamada laranja internacional.';

  @override
  String get stampAntarctica => 'Antártida';

  @override
  String get stampAntarcticaHow => 'Estude na Antártida.';

  @override
  String friendFocusing(int minutes) {
    return 'Focado · $minutes min hoje';
  }

  @override
  String friendOnlineToday(int minutes) {
    return 'Online · $minutes min hoje';
  }

  @override
  String get socialSignInTitle => 'Estude com seus amigos';

  @override
  String get socialSignInBody =>
      'Entre para adicionar amigos, cutucá-los e ver quem está focado. O resto do app funciona sem conta.';

  @override
  String get signInWithApple => 'Entrar com a Apple';

  @override
  String get signInFailed => 'Não foi possível entrar. Tente novamente.';

  @override
  String get nicknameTitle => 'Como seus amigos vão te ver?';

  @override
  String get nicknameHint => 'Apelido';

  @override
  String get nicknameSave => 'Salvar';

  @override
  String get accountMenu => 'Conta';

  @override
  String get signOut => 'Sair';

  @override
  String get deleteAccount => 'Excluir conta';

  @override
  String get deleteAccountBody =>
      'Sua conta, sua lista de amigos e tudo o que você enviou serão excluídos para sempre. Seu jardim e suas estatísticas ficam neste telefone.';

  @override
  String get deleteAccountDone => 'Sua conta foi excluída.';

  @override
  String get actionFailed => 'Algo deu errado. Tente novamente.';

  @override
  String get blockFriend => 'Bloquear';

  @override
  String get blockFriendBody =>
      'A pessoa será removida e não poderá mais te adicionar nem te enviar nada.';

  @override
  String get reportFriend => 'Denunciar';

  @override
  String get reportSent => 'Obrigado, vamos verificar.';

  @override
  String get renovate => 'Organizar';

  @override
  String get renovatePick => 'Toque em algo para movê-lo';

  @override
  String renovatePlace(String name) {
    return 'Agora toque onde $name deve ficar';
  }

  @override
  String get renovateCantGo => 'Isso não pode ficar ali';

  @override
  String get renovateUnlockFirst => 'Desbloqueie primeiro';

  @override
  String get renovateDone => 'Pronto';

  @override
  String get renovateReset => 'Redefinir';

  @override
  String get deskLaptop => 'Notebook';

  @override
  String get deskNotebook => 'Caderno';

  @override
  String get deskTablet => 'Tablet';

  @override
  String get deskBook => 'Livro';

  @override
  String get pickSeat => 'Toque numa cadeira vazia para sentar';

  @override
  String get greetingMecca => 'As-salamu alaikum';

  @override
  String get factMecca =>
      'Todos os anos, milhões de peregrinos circundam a Caaba, no coração da Grande Mesquita.';

  @override
  String get charDone => 'Pronto';

  @override
  String get charCancel => 'Cancelar';

  @override
  String get customColor => 'Outra cor';

  @override
  String get outfitStyle => 'Estilo';

  @override
  String get hairSpiky => 'Espetado';

  @override
  String get hairBraids => 'Tranças';

  @override
  String get hairAfro => 'Black power';

  @override
  String get hairMohawk => 'Moicano';

  @override
  String get hairWavy => 'Ondulado';

  @override
  String get itemBeret => 'Boina';

  @override
  String get itemBandana => 'Bandana';

  @override
  String get itemFlower => 'Flor';

  @override
  String get itemCrown => 'Coroa';

  @override
  String get itemRoundGlasses => 'Óculos redondos';

  @override
  String get itemMustache => 'Bigode';

  @override
  String get itemEarrings => 'Brincos';

  @override
  String get itemFreckles => 'Sardas';

  @override
  String get outfitHoodie => 'Moletom';

  @override
  String get outfitCollar => 'Camisa';

  @override
  String get outfitJacket => 'Casaco';

  @override
  String get outfitTie => 'Gravata';

  @override
  String get outfitScarf => 'Cachecol';

  @override
  String get townBuild => 'Construir';

  @override
  String get townHintPick => 'Escolha algo e toque num quadrado';

  @override
  String townHintPlace(Object name) {
    return 'Toque onde fica $name';
  }

  @override
  String get townHintPaint => 'Toque para pintar, de novo para apagar';

  @override
  String get townHintSelected =>
      'Gire, remova ou toque noutro quadrado para mover';

  @override
  String get townTabBuildings => 'Edifícios';

  @override
  String get townTabDecor => 'Natureza';

  @override
  String get townTabGround => 'Chão';

  @override
  String get townRoad => 'Estrada';

  @override
  String get townWater => 'Lago';

  @override
  String get townErase => 'Borracha';

  @override
  String get townTurn => 'Girar';

  @override
  String get townRemove => 'Remover';

  @override
  String get townOnMap => 'No mapa';

  @override
  String get townToPlace => 'Colocar';

  @override
  String openWithCoins(Object coins) {
    return 'Escolha para abrir: $coins moedas';
  }

  @override
  String get decorTree => 'Árvore';

  @override
  String get decorPine => 'Pinheiro';

  @override
  String get decorFlowers => 'Flores';

  @override
  String get decorFence => 'Cerca';

  @override
  String get decorRock => 'Pedra';

  @override
  String get decorKennel => 'Casinha';

  @override
  String get decorDock => 'Cais';

  @override
  String get editWorld => 'Editar meu mundo';

  @override
  String get openRoom => 'Abrir sala';

  @override
  String get openRoomBody => 'Foque ao mesmo tempo que seus amigos';

  @override
  String get liveNow => 'Agora';

  @override
  String get openRooms => 'Salas abertas';

  @override
  String get noOpenRooms => 'Nenhuma sala aberta agora. Abra a primeira mesa!';

  @override
  String get sitNext => 'Sentar junto';

  @override
  String roomPeople(Object count) {
    return '$count pessoas';
  }

  @override
  String get inviteEmptyTitle => 'Melhor juntos';

  @override
  String get inviteEmptyBody => 'Convide um amigo e estudem na mesma mesa.';

  @override
  String get weeklyGoalTitle => 'Meta semanal do grupo';

  @override
  String weeklyGoalBody(Object done, Object goal) {
    return '$done / $goal h juntos';
  }

  @override
  String weeklyGoalDone(Object coins) {
    return 'Meta alcançada! +$coins 🪙';
  }

  @override
  String get shareRoom => 'Compartilhar';

  @override
  String shareRoomMessage(Object code) {
    return 'Venha para minha mesa no Focus: Study Mate! Código: $code';
  }

  @override
  String togetherBonus(Object coins) {
    return '+$coins 🪙 bônus juntos';
  }

  @override
  String get togetherBonusHint =>
      'Sessões concluídas com um amigo rendem +25% de moedas';

  @override
  String jointStreak(Object count) {
    return 'Sequência de $count dias juntos';
  }

  @override
  String get settingsAbout => 'Sobre';

  @override
  String get privacyPolicy => 'Política de privacidade';

  @override
  String get adPrivacy => 'Opções de privacidade de anúncios';

  @override
  String get supportPage => 'Suporte';

  @override
  String get roomSignInTitle => 'Entre para estudar juntos';

  @override
  String get roomSignInBody =>
      'Entre para estudar na mesma sala que seus amigos. Ou participe como convidado só com um nome, sem conta.';

  @override
  String get roomNeedsNickname => 'Escolha primeiro seu apelido na aba Juntos.';

  @override
  String get signInWithGoogle => 'Entrar com Google';

  @override
  String get orGuest => 'ou participe sem conta';

  @override
  String get guestNameHint => 'Seu nome na sala';

  @override
  String get continueAsGuest => 'Continuar como convidado';

  @override
  String get faceMood => 'Expressão';

  @override
  String get moodSmile => 'Sorriso';

  @override
  String get moodGrin => 'Gargalhada';

  @override
  String get moodWink => 'Piscadela';

  @override
  String get moodSurprised => 'Surpreso';

  @override
  String get moodSleepy => 'Sonolento';

  @override
  String get moodCalm => 'Calmo';

  @override
  String get widgetPaused => 'Pausado';

  @override
  String get widgetIdle => 'Pronto para focar?';

  @override
  String widgetStreak(int n) {
    return 'Sequência de $n dias';
  }

  @override
  String get watchToUnlock => 'Veja um vídeo para desbloquear';

  @override
  String get adNotReady =>
      'O vídeo ainda não está pronto. Tente de novo daqui a pouco.';

  @override
  String get coinAdTitle => 'Moedas grátis';

  @override
  String coinAdBody(int coins) {
    return 'Assista a um vídeo curto e ganhe $coins moedas. Dá para fazer uma vez a cada 3 horas.';
  }

  @override
  String get coinAdWatch => 'Ver vídeo';

  @override
  String coinAdDone(int coins) {
    return '+$coins moedas!';
  }

  @override
  String get nameNotAllowed => 'Este nome não é permitido. Escolha outro.';

  @override
  String get termsOfUse => 'Termos de uso';

  @override
  String get signInAgree =>
      'Ao continuar, você aceita os Termos de uso e a Política de privacidade.';

  @override
  String get soundCredits => 'Créditos de som';

  @override
  String get soundCreditsNote =>
      'Gravações usadas nos sons de foco, cortadas e em loop para o app. Toque em uma para abrir a fonte.';
}
