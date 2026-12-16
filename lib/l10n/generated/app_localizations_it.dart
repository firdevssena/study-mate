// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Focus: Study Mate';

  @override
  String get tabFocus => 'Focus';

  @override
  String get tabWorld => 'Il mio mondo';

  @override
  String get tabStats => 'Statistiche';

  @override
  String get tabSettings => 'Impostazioni';

  @override
  String get phaseFocus => 'Focus';

  @override
  String get phaseShortBreak => 'Pausa breve';

  @override
  String get phaseLongBreak => 'Pausa lunga';

  @override
  String get start => 'Inizia';

  @override
  String get pause => 'Pausa';

  @override
  String get resume => 'Riprendi';

  @override
  String get giveUp => 'Arrenditi';

  @override
  String get skipBreak => 'Salta la pausa';

  @override
  String pausesLeft(int count) {
    return 'Ancora $count pause';
  }

  @override
  String get noPausesLeft => 'Niente più pause, ce la puoi fare!';

  @override
  String pausedHint(int minutes) {
    return 'In pausa. Torna entro $minutes min o l’ultima novità del tuo mondo appassirà.';
  }

  @override
  String growing(String name) {
    return 'In crescita: $name';
  }

  @override
  String get giveUpTitle => 'Abbandonare questa sessione?';

  @override
  String get giveUpBody =>
      'L’ultima novità del tuo mondo appassirà un po’. Una sessione completata la fa rinascere.';

  @override
  String get giveUpGraceBody => 'Hai appena iniziato, non appassirà nulla.';

  @override
  String get keepGoing => 'Continua';

  @override
  String get giveUpConfirm => 'Arrenditi';

  @override
  String get sessionDoneTitle => 'Sessione completata!';

  @override
  String rewardMinutes(int minutes) {
    return '+$minutes min di studio';
  }

  @override
  String rewardCoins(int coins) {
    return '+$coins monete';
  }

  @override
  String newLevelUnlocked(String name) {
    return 'Nuovo sbloccato: $name';
  }

  @override
  String get revived => 'Tutto ciò che era appassito è di nuovo fresco ✨';

  @override
  String get wiltedTitle => 'La tua ultima creazione si è un po\' rovinata';

  @override
  String get notWiltedTitle => 'Sessione terminata';

  @override
  String get pauseTooLongTitle => 'La pausa è stata troppo lunga';

  @override
  String get breakDoneTitle => 'Pausa finita';

  @override
  String get breakDoneBody => 'Pronto per un\'altra sessione di focus?';

  @override
  String get startBreak => 'Inizia la pausa';

  @override
  String get startFocus => 'Inizia il focus';

  @override
  String get ok => 'OK';

  @override
  String get notifFocusTitle => 'Sessione di focus completata 🎉';

  @override
  String get notifFocusBody =>
      'Sessione completata, il tuo mondo è cresciuto. È ora di una pausa!';

  @override
  String get notifBreakTitle => 'Pausa finita';

  @override
  String get notifBreakBody => 'Facciamo crescere qualcosa di nuovo.';

  @override
  String get motivationDone0 => 'Ottimo lavoro, un passo più vicino! 🌟';

  @override
  String get motivationDone1 => 'Il tuo mondo ti ringrazia 🌍';

  @override
  String get motivationDone2 => 'La concentrazione ti dona ✨';

  @override
  String get motivationDone3 => 'Piccole sessioni, grandi sogni 💪';

  @override
  String get motivationDone4 => 'Ci sei stato, ed è questo che conta 💛';

  @override
  String get motivationWilt0 => 'Eri a metà strada 💫 Un\'altra sessione?';

  @override
  String get motivationWilt1 =>
      'Tutti hanno bisogno di una pausa. Torna quando sei pronto 💛';

  @override
  String get motivationWilt2 =>
      'Tranquillo, tornerà a brillare con la prossima sessione 🌸';

  @override
  String get motivationWilt3 =>
      'Il te di domani ringrazierà il te di oggi per averci riprovato ✨';

  @override
  String get motivationWilt4 =>
      'Anche i piccoli passi contano. Proviamo una più breve? 🐢';

  @override
  String get chooseThemeTitle => 'Scegli il tuo mondo';

  @override
  String get chooseThemeBody =>
      'Cosa vorresti far crescere mentre studi? Puoi cambiare in qualsiasi momento.';

  @override
  String get continueBtn => 'Continua';

  @override
  String coins(int coins) {
    return '$coins monete';
  }

  @override
  String themeMinutes(int minutes) {
    return '$minutes min in questo mondo';
  }

  @override
  String get changeTheme => 'Cambia mondo';

  @override
  String get levels => 'Livelli';

  @override
  String get myCollection => 'La mia collezione';

  @override
  String get emptyCollection =>
      'Completa una sessione di focus per far crescere il primo!';

  @override
  String unlockWithTime(int minutes) {
    return 'Si sblocca a $minutes min';
  }

  @override
  String buyFor(int price) {
    return '$price 🪙';
  }

  @override
  String get selected => 'Selezionato';

  @override
  String get select => 'Seleziona';

  @override
  String get notEnoughCoins =>
      'Non hai ancora abbastanza monete, continua a studiare!';

  @override
  String unlocked(String name) {
    return 'Sbloccato: $name';
  }

  @override
  String get statsToday => 'Oggi';

  @override
  String get statsWeek => 'Questa settimana';

  @override
  String get statsTotal => 'Totale';

  @override
  String get statsStreak => 'Serie';

  @override
  String get statsLongest => 'Serie migliore';

  @override
  String get statsSessions => 'Sessioni';

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni',
      one: '1 giorno',
    );
    return '$_temp0';
  }

  @override
  String get last7Days => 'Ultimi 7 giorni';

  @override
  String get settingsTimer => 'Timer';

  @override
  String get focusMinutes => 'Durata del focus';

  @override
  String get shortBreakMinutes => 'Pausa breve';

  @override
  String get longBreakMinutes => 'Pausa lunga';

  @override
  String get longBreakEvery => 'Pausa lunga dopo';

  @override
  String sessionsCount(int count) {
    return '$count sessioni';
  }

  @override
  String get settingsAppearance => 'Aspetto';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Chiaro';

  @override
  String get themeDark => 'Scuro';

  @override
  String get settingsLanguage => 'Lingua';

  @override
  String get languageSystem => 'Lingua del dispositivo';

  @override
  String get settingsAppliesNext =>
      'Le modifiche al timer valgono dalla prossima sessione.';

  @override
  String get loading => 'Caricamento…';

  @override
  String get errorGeneric => 'Qualcosa è andato storto. Riprova.';

  @override
  String semanticTimer(int minutes, int seconds) {
    return 'Mancano $minutes minuti $seconds secondi';
  }

  @override
  String get studyInThisWorld => 'Studia in questo mondo';

  @override
  String get currentWorld => 'Sei qui';

  @override
  String get lockedDuringSession => 'Non si può cambiare durante una sessione.';

  @override
  String get buildThis => 'Costruisci questo';

  @override
  String get buildingNext => 'Prossimo da costruire';

  @override
  String get underConstruction => 'In costruzione';

  @override
  String builtTimes(int count) {
    return 'Costruito $count volte';
  }

  @override
  String get notBuiltYet =>
      'Non ancora costruito. Costruiscilo con una sessione di focus!';

  @override
  String openedOn(String date) {
    return 'Aperto: $date';
  }

  @override
  String minutesOnBuilding(int minutes) {
    return 'Hai studiato $minutes min per questo';
  }

  @override
  String get wiltedBuilding =>
      'Un po\' malandato. La prossima sessione lo ripara.';

  @override
  String lockedNeeds(int minutes, int price) {
    return 'Si apre dopo $minutes min o per $price monete';
  }

  @override
  String get reduceMotion => 'Riduci movimento';

  @override
  String get reduceMotionBody => 'Disattiva le animazioni del mondo';

  @override
  String worldSceneLabel(String name, int built, int total) {
    return '$name: $built su $total ottenuti';
  }

  @override
  String get tapThemeToChange => 'Tocca per cambiare mondo';

  @override
  String get ambientSound => 'Suono ambientale';

  @override
  String get ambientSoundBody =>
      'Un ronzio leggero nello spazio, bolle e acqua sotto il mare';

  @override
  String themeRetired(String name, String next) {
    return 'Il mondo «$name» è stato ritirato. Ti abbiamo portato in $next; monete e minuti sono al sicuro.';
  }

  @override
  String get panelExpand => 'Espandi il pannello';

  @override
  String get panelCollapse => 'Riduci il pannello';

  @override
  String get realSeasons => 'Stagioni reali';

  @override
  String get realSeasonsBody => 'Il frutteto segue la stagione del calendario';

  @override
  String plantedOn(String date) {
    return 'Piantato: $date';
  }

  @override
  String treesOf(int count) {
    return '$count alberi di questo frutto';
  }

  @override
  String get zoneOpened => 'Si è aperta una nuova area!';

  @override
  String get greetingIstanbul => 'Merhaba';

  @override
  String get factIstanbul =>
      'Istanbul è l\'unica grande città che si estende su due continenti.';

  @override
  String get greetingParis => 'Bonjour';

  @override
  String get factParis =>
      'La Torre Eiffel cresce di circa 15 cm con il caldo estivo.';

  @override
  String get greetingRome => 'Ciao';

  @override
  String get factRome =>
      'Ogni giorno nella Fontana di Trevi vengono lanciate monete per migliaia di euro.';

  @override
  String get greetingTokyo => 'Konnichiwa';

  @override
  String get factTokyo =>
      'Tokyo è l\'area metropolitana più popolosa del mondo.';

  @override
  String get greetingCairo => 'Marhaba';

  @override
  String get factCairo =>
      'Le piramidi di Giza sono l\'unica meraviglia del mondo antico ancora in piedi.';

  @override
  String get greetingNewYork => 'Hello';

  @override
  String get factNewYork => 'A New York si parlano più di 800 lingue.';

  @override
  String get greetingRio => 'Olá';

  @override
  String get factRio => 'Il Cristo Redentore fu completato nel 1931.';

  @override
  String get greetingSydney => 'G\'day';

  @override
  String get factSydney =>
      'Il tetto dell\'Opera è coperto da più di un milione di piastrelle.';

  @override
  String get passport => 'Passaporto';

  @override
  String get passportHint =>
      'Ogni sessione vola in una città e aggiunge un timbro.';

  @override
  String localTime(String time) {
    return 'Ora locale $time';
  }

  @override
  String visitedOn(String date) {
    return 'Visitata: $date';
  }

  @override
  String minutesInCity(int minutes) {
    return 'Qui hai studiato $minutes min';
  }

  @override
  String get notVisitedYet => 'Non ancora visitata';

  @override
  String get backToMap => 'Torna alla mappa';

  @override
  String flyingTo(String name) {
    return 'In volo verso: $name';
  }

  @override
  String get mapPacific => 'Oceano Pacifico';

  @override
  String get mapAtlantic => 'Oceano Atlantico';

  @override
  String get mapIndian => 'Oceano Indiano';

  @override
  String get mapArctic => 'Oceano Artico';

  @override
  String get mapSouthern => 'Oceano Australe';

  @override
  String get mapNorthAmerica => 'America del Nord';

  @override
  String get mapSouthAmerica => 'America del Sud';

  @override
  String get mapEurope => 'Europa';

  @override
  String get mapAfrica => 'Africa';

  @override
  String get mapAsia => 'Asia';

  @override
  String get mapOceania => 'Oceania';

  @override
  String get mapAntarctica => 'Antartide';

  @override
  String get passportCityStamps => 'Timbri delle città';

  @override
  String get passportSpecialStamps => 'Timbri speciali';

  @override
  String get passportSpecialHint =>
      'Si ottengono in base a come viaggi. Toccane uno per scoprire come.';

  @override
  String get stampLocked => 'Non ancora ottenuto';

  @override
  String stampEarnedOn(String date) {
    return 'Ottenuto il $date';
  }

  @override
  String newSpecialStamp(String name) {
    return 'Nuovo timbro speciale: $name';
  }

  @override
  String get statFlights => 'Voli';

  @override
  String get statDistance => 'Distanza';

  @override
  String get statCities => 'Città';

  @override
  String get statContinents => 'Continenti';

  @override
  String kmShort(String km) {
    return '$km km';
  }

  @override
  String get stampFirstFlight => 'Primo volo';

  @override
  String get stampFirstFlightHow =>
      'Vola per la prima volta verso una nuova città.';

  @override
  String get stampEurope => 'Europa';

  @override
  String get stampEuropeHow => 'Studia in una città europea.';

  @override
  String get stampAsia => 'Asia';

  @override
  String get stampAsiaHow => 'Studia in una città asiatica.';

  @override
  String get stampAfrica => 'Africa';

  @override
  String get stampAfricaHow => 'Studia in una città africana.';

  @override
  String get stampNorthAmerica => 'America del Nord';

  @override
  String get stampNorthAmericaHow => 'Studia in una città nordamericana.';

  @override
  String get stampSouthAmerica => 'America del Sud';

  @override
  String get stampSouthAmericaHow => 'Studia in una città sudamericana.';

  @override
  String get stampOceania => 'Oceania';

  @override
  String get stampOceaniaHow => 'Studia in una città dell\'Oceania.';

  @override
  String get stampEquator => 'Passaggio dell\'equatore';

  @override
  String get stampEquatorHow => 'Vola da un emisfero all\'altro.';

  @override
  String get stampLongHaul => 'Lungo raggio';

  @override
  String get stampLongHaulHow => 'Fai un singolo volo di 8.000 km o più.';

  @override
  String get stampNightLanding => 'Atterraggio notturno';

  @override
  String get stampNightLandingHow => 'Atterra in una città quando lì è notte.';

  @override
  String get stampHomecoming => 'Ritorno a casa';

  @override
  String get stampHomecomingHow => 'Torna a Istanbul dopo un viaggio.';

  @override
  String get stampExplorer => 'Esploratore';

  @override
  String get stampExplorerHow => 'Vola 10.000 km in totale.';

  @override
  String get stampAroundTheWorld => 'Il giro del mondo';

  @override
  String get stampAroundTheWorldHow =>
      'Vola 40.075 km in totale, un giro dell\'equatore.';

  @override
  String get stampFrequentFlyer => 'Viaggiatore abituale';

  @override
  String get stampFrequentFlyerHow => 'Fai 10 voli.';

  @override
  String get stampGoldFlyer => 'Viaggiatore oro';

  @override
  String get stampGoldFlyerHow => 'Fai 25 voli.';

  @override
  String get stampWorldTour => 'Giro del mondo completato';

  @override
  String get stampWorldTourHow => 'Visita tutte le città del tour.';

  @override
  String get tabTogether => 'Insieme';

  @override
  String get togetherTitle => 'Studiare insieme';

  @override
  String get togetherSubtitle =>
      'Concentrati insieme ai tuoi amici. Le stanze si aprono solo con un codice di invito.';

  @override
  String get cafeCardTitle => 'Studiare al bar';

  @override
  String get cafeCardBody => 'Scegli tu studio, pausa e turni';

  @override
  String get roomRounds => 'Turni';

  @override
  String get flightCardTitle => 'Volare insieme';

  @override
  String get flightCardBody => 'Scegli una rotta e volate insieme';

  @override
  String get joinWithCode => 'Entra con un codice di invito';

  @override
  String get codeHint => 'es. K7P2QM';

  @override
  String get join => 'Entra';

  @override
  String get codeNotFound =>
      'Nessuna stanza aperta con quel codice, oppure è piena.';

  @override
  String get demoNote =>
      'Anteprima: per ora gli altri sono amici di esempio. Le stanze vere arriveranno con gli account.';

  @override
  String get myTable => 'Il mio tavolo';

  @override
  String get inviteCode => 'Codice di invito';

  @override
  String get codeCopied => 'Codice copiato';

  @override
  String get startTogether => 'Tutti pronti, si parte';

  @override
  String get waitingHost => 'In attesa che l\'host inizi…';

  @override
  String get roomFocus => 'Focus';

  @override
  String get roomBreak => 'Pausa';

  @override
  String get roomLayover => 'Scalo';

  @override
  String get roomLeave => 'Esci';

  @override
  String get roomLeaveTitle => 'Uscire dalla stanza?';

  @override
  String get roomLeaveBody =>
      'Gli altri continuano; appassisce solo la tua pianta più nuova.';

  @override
  String get flightLeaveTitle => 'Lanciarsi col paracadute?';

  @override
  String get flightLeaveBody =>
      'L\'aereo continua a volare; appassisce solo la tua pianta più nuova.';

  @override
  String get stay => 'Resta';

  @override
  String get roomDoneTitle => 'Ce l\'avete fatta insieme!';

  @override
  String roomDoneBody(Object minutes, Object coins) {
    return '$minutes min di focus, $coins monete guadagnate.';
  }

  @override
  String landedIn(Object city) {
    return 'Atterrato a $city! 🛬';
  }

  @override
  String seatsLeft(Object count) {
    return 'Ancora $count posti';
  }

  @override
  String get planFrom => 'Da';

  @override
  String get planTo => 'A';

  @override
  String planSummary(Object km, Object minutes) {
    return '$km km · $minutes min di focus';
  }

  @override
  String planLegs(Object count) {
    return '$count tratte, con scali di 10 min';
  }

  @override
  String get createFlight => 'Crea il volo';

  @override
  String get openTable => 'Apri un tavolo';

  @override
  String get memberLeft => 'è uscito';

  @override
  String get you => 'Tu';

  @override
  String get passportGroupStamps => 'Timbri dei voli di gruppo';

  @override
  String get passportGroupHint =>
      'Ogni città in cui atterri con gli amici timbra il tuo passaporto.';

  @override
  String newCityStamp(Object city) {
    return '$city è stata timbrata sul tuo passaporto!';
  }

  @override
  String get statsCalendar => 'Ultime 12 settimane';

  @override
  String get statsHours => 'In che momento della giornata?';

  @override
  String get statsBestDay => 'Giorno migliore';

  @override
  String get statsAverage => 'Media giornaliera';

  @override
  String get statsLess => 'Meno';

  @override
  String get statsMore => 'Di più';

  @override
  String get statsEmptyTitle => 'Ancora nessuna statistica';

  @override
  String get statsEmptyBody =>
      'Finisci la tua prima sessione di focus e qui compariranno serie, grafici e calendario.';

  @override
  String statsStreakHint(int count) {
    return 'Serie più lunga: $count giorni';
  }

  @override
  String get statsKeepGoing => 'Una sessione oggi tiene viva la tua serie!';

  @override
  String get statsStreakToday => 'Oggi hai studiato, la serie continua';

  @override
  String statsDayValue(String day, int minutes) {
    return '$day: $minutes min';
  }

  @override
  String statsHourValue(int hour, int minutes) {
    return '$hour:00 · $minutes min';
  }

  @override
  String get introSkip => 'Salta';

  @override
  String get introNext => 'Avanti';

  @override
  String get introStart => 'Cominciamo';

  @override
  String get intro1Title => 'Concentrati e il tuo mondo cresce';

  @override
  String get intro1Body =>
      'Ogni sessione di focus aggiunge qualcosa al tuo mondo: un albero, un animale, un edificio, una città.';

  @override
  String get intro2Title => 'Una spinta gentile';

  @override
  String get intro2Body =>
      'Se abbandoni a metà, appassisce solo la tua pianta più nuova. Finisci la sessione successiva e torna in vita.';

  @override
  String get intro3Title => 'Studiare insieme';

  @override
  String get intro3Body =>
      'Concentrati con gli amici a un tavolo del bar o su un volo, con un unico timer condiviso.';

  @override
  String get roomNameTitle => 'Dai un nome alla stanza';

  @override
  String get roomNameHint => 'es. Sala lettura';

  @override
  String get roomPresetReading => 'Sala lettura';

  @override
  String get roomPresetExam => 'Preparazione esami';

  @override
  String get roomPresetCode => 'Programmazione';

  @override
  String get roomPresetLanguage => 'Pratica linguistica';

  @override
  String get roomPresetQuiet => 'Studio silenzioso';

  @override
  String get roomCreate => 'Apri la stanza';

  @override
  String get friendsTitle => 'Amici';

  @override
  String get friendsEmpty =>
      'Ancora nessun amico. Aggiungi qualcuno con il suo codice amico.';

  @override
  String get addFriend => 'Aggiungi amico';

  @override
  String get myFriendCode => 'Il tuo codice amico';

  @override
  String get myFriendCodeBody =>
      'Invia questo codice a un amico così potrà aggiungerti.';

  @override
  String get friendCodeHint => 'Codice del tuo amico';

  @override
  String friendAdded(String name) {
    return '$name ora è tuo amico 🎉';
  }

  @override
  String get friendNotFound =>
      'Il codice non è valido, oppure questa persona è già nella tua lista.';

  @override
  String get friendOnline => 'Online';

  @override
  String get friendOffline => 'Offline';

  @override
  String friendInRoom(String room) {
    return 'Sta studiando · $room';
  }

  @override
  String get removeFriend => 'Rimuovi amico';

  @override
  String get poke => 'Stuzzica';

  @override
  String get sendCoffee => 'Offri un caffè';

  @override
  String pokeSent(String name) {
    return 'Hai stuzzicato $name 👉';
  }

  @override
  String pokeWait(String name) {
    return 'Aspetta un attimo, hai appena stuzzicato $name.';
  }

  @override
  String coffeeSent(String name) {
    return 'Caffè offerto a $name ☕';
  }

  @override
  String eventPoke(String name) {
    return '$name ti ha stuzzicato 👉';
  }

  @override
  String eventCoffee(String name) {
    return '$name ti ha offerto un caffè ☕';
  }

  @override
  String eventJoinedRoom(String name, String room) {
    return '$name è entrato in «$room»';
  }

  @override
  String eventFriendAdded(String name) {
    return 'Tu e $name ora siete amici';
  }

  @override
  String eventMyPoke(String name) {
    return 'Hai stuzzicato $name';
  }

  @override
  String eventMyCoffee(String name) {
    return 'Hai offerto un caffè a $name';
  }

  @override
  String get activityTitle => 'Attività';

  @override
  String get activityEmpty => 'Ancora niente. Perché non stuzzichi un amico?';

  @override
  String get pokeBack => 'Ricambia';

  @override
  String get justNow => 'proprio ora';

  @override
  String minutesAgo(int minutes) {
    return '$minutes min fa';
  }

  @override
  String hoursAgo(int hours) {
    return '$hours h fa';
  }

  @override
  String get roomSoundOn => 'Attiva l\'atmosfera';

  @override
  String get roomSoundOff => 'Disattiva l\'atmosfera';

  @override
  String seatsSummary(int count) {
    return '$count stanno studiando';
  }

  @override
  String get colorTheme => 'Tema colore';

  @override
  String get paletteSage => 'Salvia';

  @override
  String get paletteLavender => 'Lavanda';

  @override
  String get paletteOcean => 'Oceano';

  @override
  String get paletteRose => 'Rosa';

  @override
  String get paletteAmber => 'Ambra';

  @override
  String get myCharacter => 'Il mio personaggio';

  @override
  String get editCharacter => 'Modifica il personaggio';

  @override
  String get editCharacterBody =>
      'Scegli capelli, vestiti e accessori; così ti vedranno al bar e in aereo.';

  @override
  String get characterRandom => 'Sorprendimi';

  @override
  String get tabSkin => 'Pelle';

  @override
  String get tabHair => 'Capelli';

  @override
  String get tabClothes => 'Vestiti';

  @override
  String get tabAccessories => 'Accessori';

  @override
  String get skinTone => 'Carnagione';

  @override
  String get hairStyle => 'Acconciatura';

  @override
  String get hairColor => 'Colore dei capelli';

  @override
  String get topColor => 'Maglia';

  @override
  String get legsColor => 'Pantaloni';

  @override
  String get headItem => 'In testa';

  @override
  String get faceItem => 'Sul viso';

  @override
  String get accessoryColor => 'Colore dell\'accessorio';

  @override
  String get optionNone => 'Nessuno';

  @override
  String get hairShort => 'Corti';

  @override
  String get hairLong => 'Lunghi';

  @override
  String get hairBun => 'Chignon';

  @override
  String get hairCurly => 'Ricci';

  @override
  String get hairBob => 'Caschetto';

  @override
  String get hairPonytail => 'Coda di cavallo';

  @override
  String get hairNone => 'Calvo';

  @override
  String get itemCap => 'Cappellino';

  @override
  String get itemBeanie => 'Berretto';

  @override
  String get itemHeadphones => 'Cuffie';

  @override
  String get itemBow => 'Fiocco';

  @override
  String get itemGlasses => 'Occhiali';

  @override
  String get itemSunglasses => 'Occhiali da sole';

  @override
  String get itemBeard => 'Barba';

  @override
  String get focusSoundTitle => 'Suono per il focus';

  @override
  String get focusSoundWorld => 'Suono del mondo';

  @override
  String get soundOff => 'Spento';

  @override
  String get soundNature => 'Natura e rumore';

  @override
  String get soundMusic => 'Musica';

  @override
  String get soundRain => 'Pioggia';

  @override
  String get soundForest => 'Bosco';

  @override
  String get soundOcean => 'Onde del mare';

  @override
  String get soundFire => 'Camino';

  @override
  String get soundSpace => 'Spazio';

  @override
  String get soundBrown => 'Rumore marrone';

  @override
  String get soundCafe => 'Bar';

  @override
  String get soundCabin => 'Cabina dell\'aereo';

  @override
  String get soundPiano => 'Piano rilassante';

  @override
  String get soundPad => 'Ambient';

  @override
  String get showWorld => 'Mostra il mio mondo';

  @override
  String get backToFocus => 'Torna al focus';

  @override
  String get settingsFocusMode => 'Modalità focus';

  @override
  String get focusFullscreen => 'Focus a schermo intero';

  @override
  String get focusFullscreenBody =>
      'Le sessioni si aprono a schermo intero con il timer e ciò che stai facendo crescere';

  @override
  String get strictMode => 'Modalità rigorosa';

  @override
  String get strictModeBody =>
      'Uscire dall\'app durante il focus termina la sessione';

  @override
  String get strictGrace => 'Tempo consentito fuori dall\'app';

  @override
  String strictGraceValue(int seconds) {
    return '$seconds s';
  }

  @override
  String get strictFailedTitle => 'Sessione interrotta';

  @override
  String get strictFailedBody =>
      'Hai lasciato l\'app in modalità rigorosa, quindi questa sessione non conta. La tua ultima creazione si è un po\' rovinata.';

  @override
  String get strictNotifTitle => 'Torna su Focus: Study Mate!';

  @override
  String strictNotifBody(int seconds) {
    return 'Modalità rigorosa attiva: torna entro $seconds secondi o la sessione finisce.';
  }

  @override
  String get strictLocked =>
      'Uscire dall\'app è disattivato fino alla fine della sessione.';

  @override
  String get inviteFriend => 'Invita un amico';

  @override
  String inviteMessage(String code) {
    return 'Concentriamoci insieme su Focus: Study Mate! Aggiungimi con il mio codice: $code';
  }

  @override
  String get messageFriend => 'Messaggio';

  @override
  String get chatHint => 'Scrivi un messaggio…';

  @override
  String get chatSend => 'Invia';

  @override
  String chatEmpty(String name) {
    return 'Saluta $name 👋';
  }

  @override
  String eventMessage(String name) {
    return '$name ti ha scritto 💬';
  }

  @override
  String get quick1 => 'Studiamo! 📚';

  @override
  String get quick2 => 'Su cosa stai lavorando?';

  @override
  String get quick3 => 'Pausa? ☕';

  @override
  String get quick4 => 'Ce la fai! 💪';

  @override
  String get reply1 => 'Certo, ci sto! 📚';

  @override
  String get reply2 => 'Matematica, quasi finito.';

  @override
  String get reply3 => 'Grazie, anche tu! 💪';

  @override
  String get reply4 => 'Caffè dopo questa sessione? ☕';

  @override
  String get parachuteBye => 'Ci vediamo a terra! 🪂';

  @override
  String get parachuteCost =>
      'Concentrazione interrotta: la tua ultima creazione si è un po\' rovinata 🥀';

  @override
  String get visitWorld => 'Visita il suo mondo';

  @override
  String get leaveHeart => 'Lascia un cuore';

  @override
  String get heartSent => 'Cuore inviato! ❤️';

  @override
  String get leaderboard => 'Classifica';

  @override
  String get rankWeek => 'Questa settimana';

  @override
  String get rankMonth => 'Questo mese';

  @override
  String get rankAll => 'Sempre';

  @override
  String playerLevel(int level) {
    return 'Livello $level';
  }

  @override
  String levelToNext(int minutes) {
    return '$minutes min al prossimo livello';
  }

  @override
  String get rankYou => 'Tu';

  @override
  String rankPlace(int place) {
    return 'Sei al $place° posto';
  }

  @override
  String rankBehind(int minutes, String name) {
    return '$minutes min per superare $name';
  }

  @override
  String get rankLeading => 'Sei in testa! Continua così 🏆';

  @override
  String get weeklyChampion =>
      'Sei stato il campione della scorsa settimana! 🏆';

  @override
  String weeklyPodium(int place) {
    return 'La scorsa settimana sei arrivato $place°! 🎉';
  }

  @override
  String get weeklyRecap => 'È iniziata una nuova settimana';

  @override
  String weeklyMinutes(int minutes) {
    return 'La scorsa settimana ti sei concentrato per $minutes min.';
  }

  @override
  String weeklyPrize(int coins) {
    return '+$coins 🪙 di premio';
  }

  @override
  String get weeklyGo => 'Fallo vedere anche questa settimana 💪';

  @override
  String get weeklyNice => 'Fantastico!';

  @override
  String overtaken(String name) {
    return '$name ti ha superato! Avvia una sessione per riprenderti il posto 🔥';
  }

  @override
  String heldNotices(int count) {
    return '$count notifiche durante la concentrazione';
  }

  @override
  String get seeAll => 'Vedi';

  @override
  String get greetingLondon => 'Hello';

  @override
  String get factLondon =>
      'Big Ben è in realtà il nome della grande campana dentro la torre dell\'orologio.';

  @override
  String get greetingMoscow => 'Privet';

  @override
  String get factMoscow =>
      'La cattedrale di San Basilio ha nove cappelle, ognuna con la sua cupola.';

  @override
  String get greetingDubai => 'Marhaba';

  @override
  String get factDubai =>
      'Il Burj Khalifa è l\'edificio più alto del mondo, con 828 metri.';

  @override
  String get greetingAgra => 'Namaste';

  @override
  String get factAgra =>
      'Il marmo bianco del Taj Mahal sembra cambiare colore dall\'alba al tramonto.';

  @override
  String get greetingBeijing => 'Nǐ hǎo';

  @override
  String get factBeijing =>
      'Il Tempio del Cielo è stato costruito senza un solo chiodo.';

  @override
  String get greetingCapeTown => 'Howzit';

  @override
  String get factCapeTown =>
      'La Table Mountain è una delle montagne più antiche della Terra.';

  @override
  String get greetingAntarctica => 'Brrr!';

  @override
  String get factAntarctica =>
      'L\'Antartide custodisce circa il 70% dell\'acqua dolce della Terra.';

  @override
  String get greetingMachuPicchu => 'Hola';

  @override
  String get factMachuPicchu =>
      'Machu Picchu fu costruita dagli Inca senza usare malta.';

  @override
  String get greetingMexico => '¡Hola!';

  @override
  String get factMexico =>
      'All\'equinozio, un serpente d\'ombra scende lungo le scale di Chichén Itzá.';

  @override
  String get greetingSanFrancisco => 'Hey there';

  @override
  String get factSanFrancisco =>
      'Il Golden Gate Bridge è dipinto di un colore chiamato arancione internazionale.';

  @override
  String get stampAntarctica => 'Antartide';

  @override
  String get stampAntarcticaHow => 'Studia in Antartide.';

  @override
  String friendFocusing(int minutes) {
    return 'Concentrato · $minutes min oggi';
  }

  @override
  String friendOnlineToday(int minutes) {
    return 'Online · $minutes min oggi';
  }

  @override
  String get socialSignInTitle => 'Studia con i tuoi amici';

  @override
  String get socialSignInBody =>
      'Accedi per aggiungere amici, dar loro un colpetto e vedere chi si sta concentrando. Il resto dell’app funziona senza account.';

  @override
  String get signInWithApple => 'Accedi con Apple';

  @override
  String get signInFailed => 'Accesso non riuscito. Riprova.';

  @override
  String get nicknameTitle => 'Come ti vedranno i tuoi amici?';

  @override
  String get nicknameHint => 'Soprannome';

  @override
  String get nicknameSave => 'Salva';

  @override
  String get accountMenu => 'Account';

  @override
  String get signOut => 'Esci';

  @override
  String get deleteAccount => 'Elimina account';

  @override
  String get deleteAccountBody =>
      'Il tuo account, la lista amici e tutto ciò che hai inviato verranno eliminati per sempre. Il tuo giardino e le statistiche restano su questo telefono.';

  @override
  String get deleteAccountDone => 'Il tuo account è stato eliminato.';

  @override
  String get actionFailed => 'Qualcosa è andato storto. Riprova.';

  @override
  String get blockFriend => 'Blocca';

  @override
  String get blockFriendBody =>
      'Verrà rimosso e non potrà più aggiungerti né inviarti nulla.';

  @override
  String get reportFriend => 'Segnala';

  @override
  String get reportSent => 'Grazie, controlleremo.';

  @override
  String get renovate => 'Sistema';

  @override
  String get renovatePick => 'Tocca qualcosa per spostarlo';

  @override
  String renovatePlace(String name) {
    return 'Ora tocca dove mettere $name';
  }

  @override
  String get renovateCantGo => 'Non può andare lì';

  @override
  String get renovateUnlockFirst => 'Prima sbloccalo';

  @override
  String get renovateDone => 'Fatto';

  @override
  String get renovateReset => 'Ripristina';

  @override
  String get deskLaptop => 'Portatile';

  @override
  String get deskNotebook => 'Quaderno';

  @override
  String get deskTablet => 'Tablet';

  @override
  String get deskBook => 'Libro';

  @override
  String get pickSeat => 'Tocca una sedia libera per sederti';

  @override
  String get greetingMecca => 'As-salamu alaykum';

  @override
  String get factMecca =>
      'Ogni anno milioni di pellegrini girano attorno alla Kaaba, nel cuore della Grande Moschea.';

  @override
  String get charDone => 'Fatto';

  @override
  String get charCancel => 'Annulla';

  @override
  String get customColor => 'Altro colore';

  @override
  String get outfitStyle => 'Stile';

  @override
  String get hairSpiky => 'A spazzola';

  @override
  String get hairBraids => 'Trecce';

  @override
  String get hairAfro => 'Afro';

  @override
  String get hairMohawk => 'Cresta';

  @override
  String get hairWavy => 'Mossi';

  @override
  String get itemBeret => 'Basco';

  @override
  String get itemBandana => 'Bandana';

  @override
  String get itemFlower => 'Fiore';

  @override
  String get itemCrown => 'Corona';

  @override
  String get itemRoundGlasses => 'Occhiali tondi';

  @override
  String get itemMustache => 'Baffi';

  @override
  String get itemEarrings => 'Orecchini';

  @override
  String get itemFreckles => 'Lentiggini';

  @override
  String get outfitHoodie => 'Felpa';

  @override
  String get outfitCollar => 'Camicia';

  @override
  String get outfitJacket => 'Giacca';

  @override
  String get outfitTie => 'Cravatta';

  @override
  String get outfitScarf => 'Sciarpa';

  @override
  String get townBuild => 'Costruisci';

  @override
  String get townHintPick => 'Scegli qualcosa e tocca una casella';

  @override
  String townHintPlace(Object name) {
    return 'Tocca dove mettere $name';
  }

  @override
  String get townHintPaint =>
      'Tocca le caselle per dipingere, di nuovo per togliere';

  @override
  String get townHintSelected =>
      'Giralo, toglilo o tocca un\'altra casella per spostarlo';

  @override
  String get townTabBuildings => 'Edifici';

  @override
  String get townTabDecor => 'Natura';

  @override
  String get townTabGround => 'Terreno';

  @override
  String get townRoad => 'Strada';

  @override
  String get townWater => 'Stagno';

  @override
  String get townErase => 'Gomma';

  @override
  String get townTurn => 'Gira';

  @override
  String get townRemove => 'Togli';

  @override
  String get townOnMap => 'Sulla mappa';

  @override
  String get townToPlace => 'Da piazzare';

  @override
  String openWithCoins(Object coins) {
    return 'Sceglilo per aprirlo: $coins monete';
  }

  @override
  String get decorTree => 'Albero';

  @override
  String get decorPine => 'Pino';

  @override
  String get decorFlowers => 'Fiori';

  @override
  String get decorFence => 'Recinto';

  @override
  String get decorRock => 'Roccia';

  @override
  String get decorKennel => 'Cuccia';

  @override
  String get decorDock => 'Pontile';

  @override
  String get editWorld => 'Modifica il mio mondo';

  @override
  String get openRoom => 'Apri una stanza';

  @override
  String get openRoomBody => 'Concentrati insieme ai tuoi amici';

  @override
  String get liveNow => 'Ora';

  @override
  String get openRooms => 'Stanze aperte';

  @override
  String get noOpenRooms => 'Nessuna stanza aperta. Apri il primo tavolo!';

  @override
  String get sitNext => 'Siediti con loro';

  @override
  String roomPeople(Object count) {
    return '$count persone';
  }

  @override
  String get inviteEmptyTitle => 'Meglio insieme';

  @override
  String get inviteEmptyBody =>
      'Invita un amico e studiate allo stesso tavolo.';

  @override
  String get weeklyGoalTitle => 'Obiettivo settimanale del gruppo';

  @override
  String weeklyGoalBody(Object done, Object goal) {
    return '$done / $goal h insieme';
  }

  @override
  String weeklyGoalDone(Object coins) {
    return 'Obiettivo raggiunto! +$coins 🪙';
  }

  @override
  String get shareRoom => 'Condividi';

  @override
  String shareRoomMessage(Object code) {
    return 'Vieni al mio tavolo su Focus: Study Mate! Codice: $code';
  }

  @override
  String togetherBonus(Object coins) {
    return '+$coins 🪙 bonus insieme';
  }

  @override
  String get togetherBonusHint =>
      'Le sessioni finite con un amico danno +25% di monete';

  @override
  String jointStreak(Object count) {
    return 'Serie di $count giorni insieme';
  }

  @override
  String get settingsAbout => 'Informazioni';

  @override
  String get privacyPolicy => 'Informativa sulla privacy';

  @override
  String get adPrivacy => 'Scelte sulla privacy degli annunci';

  @override
  String get supportPage => 'Assistenza';

  @override
  String get roomSignInTitle => 'Accedi per studiare insieme';

  @override
  String get roomSignInBody =>
      'Accedi per studiare nella stessa stanza dei tuoi amici. Oppure entra come ospite solo con un nome, senza account.';

  @override
  String get roomNeedsNickname =>
      'Scegli prima il tuo nickname nella scheda Insieme.';

  @override
  String get signInWithGoogle => 'Accedi con Google';

  @override
  String get orGuest => 'oppure entra senza account';

  @override
  String get guestNameHint => 'Il tuo nome nella stanza';

  @override
  String get continueAsGuest => 'Continua come ospite';

  @override
  String get faceMood => 'Espressione';

  @override
  String get moodSmile => 'Sorriso';

  @override
  String get moodGrin => 'Risata';

  @override
  String get moodWink => 'Occhiolino';

  @override
  String get moodSurprised => 'Sorpreso';

  @override
  String get moodSleepy => 'Assonnato';

  @override
  String get moodCalm => 'Calmo';

  @override
  String get widgetPaused => 'In pausa';

  @override
  String get widgetIdle => 'Pronto a concentrarti?';

  @override
  String widgetStreak(int n) {
    return 'Serie di $n giorni';
  }

  @override
  String get watchToUnlock => 'Guarda un video per sbloccare';

  @override
  String get adNotReady => 'Il video non è ancora pronto. Riprova tra poco.';

  @override
  String get coinAdTitle => 'Monete gratis';

  @override
  String coinAdBody(int coins) {
    return 'Guarda un breve video e ottieni $coins monete. Puoi farlo una volta ogni 3 ore.';
  }

  @override
  String get coinAdWatch => 'Guarda video';

  @override
  String coinAdDone(int coins) {
    return '+$coins monete!';
  }

  @override
  String get nameNotAllowed =>
      'Questo nome non è consentito. Scegline un altro.';

  @override
  String get termsOfUse => 'Termini di utilizzo';

  @override
  String get signInAgree =>
      'Continuando accetti i Termini di utilizzo e l\'Informativa sulla privacy.';

  @override
  String get soundCredits => 'Crediti audio';

  @override
  String get soundCreditsNote =>
      'Registrazioni usate nei suoni per concentrarsi, tagliate e messe in loop per l\'app. Toccane una per aprire la fonte.';
}
