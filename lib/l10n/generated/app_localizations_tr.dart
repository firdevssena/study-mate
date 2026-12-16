// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Focus: Study Mate';

  @override
  String get tabFocus => 'Odak';

  @override
  String get tabWorld => 'Dünyam';

  @override
  String get tabStats => 'İstatistik';

  @override
  String get tabSettings => 'Ayarlar';

  @override
  String get phaseFocus => 'Odak';

  @override
  String get phaseShortBreak => 'Kısa mola';

  @override
  String get phaseLongBreak => 'Uzun mola';

  @override
  String get start => 'Başlat';

  @override
  String get pause => 'Duraklat';

  @override
  String get resume => 'Devam et';

  @override
  String get giveUp => 'Vazgeç';

  @override
  String get skipBreak => 'Molayı geç';

  @override
  String pausesLeft(int count) {
    return '$count duraklatma hakkın var';
  }

  @override
  String get noPausesLeft => 'Duraklatma hakkın bitti, başarabilirsin!';

  @override
  String pausedHint(int minutes) {
    return 'Duraklatıldı. $minutes dk içinde dönmezsen dünyandaki son eklenen solar.';
  }

  @override
  String growing(String name) {
    return 'Büyüyor: $name';
  }

  @override
  String get giveUpTitle => 'Bu seanstan vazgeçilsin mi?';

  @override
  String get giveUpBody =>
      'Dünyana en son eklenen biraz solacak. Tamamlanan bir seans onu geri canlandırır.';

  @override
  String get giveUpGraceBody => 'Daha yeni başladın, hiçbir şey solmayacak.';

  @override
  String get keepGoing => 'Devam edeyim';

  @override
  String get giveUpConfirm => 'Vazgeç';

  @override
  String get sessionDoneTitle => 'Seans tamamlandı!';

  @override
  String rewardMinutes(int minutes) {
    return '+$minutes dk çalıştın';
  }

  @override
  String rewardCoins(int coins) {
    return '+$coins coin';
  }

  @override
  String newLevelUnlocked(String name) {
    return 'Yeni kilit açıldı: $name';
  }

  @override
  String get revived => 'Solan her şey yeniden canlandı ✨';

  @override
  String get wiltedTitle => 'Son eklediğin biraz yıprandı';

  @override
  String get notWiltedTitle => 'Seans bitti';

  @override
  String get pauseTooLongTitle => 'Mola biraz uzun sürdü';

  @override
  String get breakDoneTitle => 'Mola bitti';

  @override
  String get breakDoneBody => 'Yeni bir odak seansına hazır mısın?';

  @override
  String get startBreak => 'Molayı başlat';

  @override
  String get startFocus => 'Odaklanmaya başla';

  @override
  String get ok => 'Tamam';

  @override
  String get notifFocusTitle => 'Odak seansı tamamlandı 🎉';

  @override
  String get notifFocusBody =>
      'Seans tamamlandı, dünyana yeni bir şey eklendi. Mola zamanı!';

  @override
  String get notifBreakTitle => 'Mola bitti';

  @override
  String get notifBreakBody => 'Hadi yeni bir şey büyütelim.';

  @override
  String get motivationDone0 => 'Harika iş, bir adım daha yakınsın! 🌟';

  @override
  String get motivationDone1 => 'Dünyan sana teşekkür ediyor 🌍';

  @override
  String get motivationDone2 => 'Odaklanmak sana çok yakışıyor ✨';

  @override
  String get motivationDone3 => 'Küçük seanslar, büyük hayaller 💪';

  @override
  String get motivationDone4 => 'Geldin ve yaptın, önemli olan bu 💛';

  @override
  String get motivationWilt0 =>
      'Yolun yarısındaydın 💫 Bir seans daha ister misin?';

  @override
  String get motivationWilt1 =>
      'Herkesin molaya ihtiyacı olur. Hazır olunca dön 💛';

  @override
  String get motivationWilt2 =>
      'Merak etme, bir sonraki seansla yeniden parlayacak 🌸';

  @override
  String get motivationWilt3 =>
      'Yarınki sen, bugün tekrar denediğin için teşekkür edecek ✨';

  @override
  String get motivationWilt4 =>
      'Küçük adımlar da sayılır. Daha kısa bir seans dener misin? 🐢';

  @override
  String get chooseThemeTitle => 'Dünyanı seç';

  @override
  String get chooseThemeBody =>
      'Çalışırken ne büyütmek istersin? İstediğin zaman değiştirebilirsin.';

  @override
  String get continueBtn => 'Devam';

  @override
  String coins(int coins) {
    return '$coins coin';
  }

  @override
  String themeMinutes(int minutes) {
    return 'Bu dünyada $minutes dk';
  }

  @override
  String get changeTheme => 'Dünya değiştir';

  @override
  String get levels => 'Seviyeler';

  @override
  String get myCollection => 'Koleksiyonum';

  @override
  String get emptyCollection => 'İlkini büyütmek için bir odak seansı tamamla!';

  @override
  String unlockWithTime(int minutes) {
    return '$minutes dk\'da açılır';
  }

  @override
  String buyFor(int price) {
    return '$price 🪙';
  }

  @override
  String get selected => 'Seçili';

  @override
  String get select => 'Seç';

  @override
  String get notEnoughCoins => 'Henüz yeterli coin yok, çalışmaya devam!';

  @override
  String unlocked(String name) {
    return 'Kilit açıldı: $name';
  }

  @override
  String get statsToday => 'Bugün';

  @override
  String get statsWeek => 'Bu hafta';

  @override
  String get statsTotal => 'Toplam';

  @override
  String get statsStreak => 'Seri';

  @override
  String get statsLongest => 'En uzun seri';

  @override
  String get statsSessions => 'Seans';

  @override
  String minutesShort(int minutes) {
    return '$minutes dk';
  }

  @override
  String days(int count) {
    return '$count gün';
  }

  @override
  String get last7Days => 'Son 7 gün';

  @override
  String get settingsTimer => 'Zamanlayıcı';

  @override
  String get focusMinutes => 'Odak süresi';

  @override
  String get shortBreakMinutes => 'Kısa mola';

  @override
  String get longBreakMinutes => 'Uzun mola';

  @override
  String get longBreakEvery => 'Uzun mola sıklığı';

  @override
  String sessionsCount(int count) {
    return '$count seansta bir';
  }

  @override
  String get settingsAppearance => 'Görünüm';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';

  @override
  String get settingsLanguage => 'Dil';

  @override
  String get languageSystem => 'Cihaz dili';

  @override
  String get settingsAppliesNext =>
      'Zamanlayıcı değişiklikleri bir sonraki seansta geçerli olur.';

  @override
  String get loading => 'Yükleniyor…';

  @override
  String get errorGeneric => 'Bir şeyler ters gitti. Lütfen tekrar dene.';

  @override
  String semanticTimer(int minutes, int seconds) {
    return '$minutes dakika $seconds saniye kaldı';
  }

  @override
  String get studyInThisWorld => 'Bu dünyada çalış';

  @override
  String get currentWorld => 'Şu an buradasın';

  @override
  String get lockedDuringSession => 'Seans sürerken değiştirilemez.';

  @override
  String get buildThis => 'Bunu inşa et';

  @override
  String get buildingNext => 'Sıradaki inşaat';

  @override
  String get underConstruction => 'İnşaat sürüyor';

  @override
  String builtTimes(int count) {
    return '$count kez inşa edildi';
  }

  @override
  String get notBuiltYet => 'Henüz inşa edilmedi. Bir odak seansıyla yap!';

  @override
  String openedOn(String date) {
    return 'Açıldı: $date';
  }

  @override
  String minutesOnBuilding(int minutes) {
    return 'Bunun için $minutes dk çalıştın';
  }

  @override
  String get wiltedBuilding => 'Biraz harap oldu. Sonraki seansla onarılır.';

  @override
  String lockedNeeds(int minutes, int price) {
    return '$minutes dk çalışınca ya da $price coin ile açılır';
  }

  @override
  String get reduceMotion => 'Azaltılmış hareket';

  @override
  String get reduceMotionBody => 'Dünyadaki animasyonları kapatır';

  @override
  String worldSceneLabel(String name, int built, int total) {
    return '$name: $built / $total kazanıldı';
  }

  @override
  String get tapThemeToChange => 'Dünyayı değiştirmek için dokun';

  @override
  String get ambientSound => 'Ortam sesi';

  @override
  String get ambientSoundBody =>
      'Uzayda alçak bir uğultu, su altında kabarcık ve su sesi';

  @override
  String themeRetired(String name, String next) {
    return '\"$name\" dünyası kaldırıldı. Seni $next dünyasına taşıdık; coin ve dakikaların yerinde.';
  }

  @override
  String get panelExpand => 'Paneli büyüt';

  @override
  String get panelCollapse => 'Paneli küçült';

  @override
  String get realSeasons => 'Gerçek mevsim';

  @override
  String get realSeasonsBody => 'Meyve bahçesi takvimdeki mevsime göre değişir';

  @override
  String plantedOn(String date) {
    return 'Dikildi: $date';
  }

  @override
  String treesOf(int count) {
    return 'Bu meyveden $count ağaç';
  }

  @override
  String get zoneOpened => 'Yeni bölge açıldı!';

  @override
  String get greetingIstanbul => 'Merhaba';

  @override
  String get factIstanbul => 'İstanbul, iki kıtaya yayılan tek büyük şehirdir.';

  @override
  String get greetingParis => 'Bonjour';

  @override
  String get factParis => 'Eiffel Kulesi yaz sıcağında yaklaşık 15 cm uzar.';

  @override
  String get greetingRome => 'Ciao';

  @override
  String get factRome =>
      'Trevi Çeşmesi\'ne her gün binlerce euro bozuk para atılır.';

  @override
  String get greetingTokyo => 'Konnichiwa';

  @override
  String get factTokyo => 'Tokyo, dünyanın en kalabalık metropol bölgesidir.';

  @override
  String get greetingCairo => 'Marhaba';

  @override
  String get factCairo =>
      'Giza piramitleri, antik dünyanın yedi harikasından ayakta kalan tek eserdir.';

  @override
  String get greetingNewYork => 'Hello';

  @override
  String get factNewYork => 'New York\'ta 800\'den fazla dil konuşulur.';

  @override
  String get greetingRio => 'Olá';

  @override
  String get factRio => 'Kurtarıcı İsa heykeli 1931\'de tamamlandı.';

  @override
  String get greetingSydney => 'G\'day';

  @override
  String get factSydney =>
      'Opera Binası\'nın çatısı bir milyondan fazla karoyla kaplıdır.';

  @override
  String get passport => 'Pasaport';

  @override
  String get passportHint => 'Her seans bir şehre uçar ve bir damga basar.';

  @override
  String localTime(String time) {
    return 'Yerel saat $time';
  }

  @override
  String visitedOn(String date) {
    return 'Ziyaret: $date';
  }

  @override
  String minutesInCity(int minutes) {
    return 'Burada $minutes dk çalıştın';
  }

  @override
  String get notVisitedYet => 'Henüz gidilmedi';

  @override
  String get backToMap => 'Haritaya dön';

  @override
  String flyingTo(String name) {
    return 'Uçuyor: $name';
  }

  @override
  String get mapPacific => 'Pasifik Okyanusu';

  @override
  String get mapAtlantic => 'Atlas Okyanusu';

  @override
  String get mapIndian => 'Hint Okyanusu';

  @override
  String get mapArctic => 'Arktik Okyanusu';

  @override
  String get mapSouthern => 'Güney Okyanusu';

  @override
  String get mapNorthAmerica => 'Kuzey Amerika';

  @override
  String get mapSouthAmerica => 'Güney Amerika';

  @override
  String get mapEurope => 'Avrupa';

  @override
  String get mapAfrica => 'Afrika';

  @override
  String get mapAsia => 'Asya';

  @override
  String get mapOceania => 'Okyanusya';

  @override
  String get mapAntarctica => 'Antarktika';

  @override
  String get passportCityStamps => 'Şehir damgaları';

  @override
  String get passportSpecialStamps => 'Özel damgalar';

  @override
  String get passportSpecialHint =>
      'Seyahat şeklinle kazanılır. Nasıl kazanıldığını görmek için dokun.';

  @override
  String get stampLocked => 'Henüz kazanılmadı';

  @override
  String stampEarnedOn(String date) {
    return '$date tarihinde kazanıldı';
  }

  @override
  String newSpecialStamp(String name) {
    return 'Yeni özel damga: $name';
  }

  @override
  String get statFlights => 'Uçuş';

  @override
  String get statDistance => 'Mesafe';

  @override
  String get statCities => 'Şehir';

  @override
  String get statContinents => 'Kıta';

  @override
  String kmShort(String km) {
    return '$km km';
  }

  @override
  String get stampFirstFlight => 'İlk Uçuş';

  @override
  String get stampFirstFlightHow => 'İlk kez yeni bir şehre uç.';

  @override
  String get stampEurope => 'Avrupa';

  @override
  String get stampEuropeHow => 'Bir Avrupa şehrinde çalış.';

  @override
  String get stampAsia => 'Asya';

  @override
  String get stampAsiaHow => 'Bir Asya şehrinde çalış.';

  @override
  String get stampAfrica => 'Afrika';

  @override
  String get stampAfricaHow => 'Bir Afrika şehrinde çalış.';

  @override
  String get stampNorthAmerica => 'Kuzey Amerika';

  @override
  String get stampNorthAmericaHow => 'Bir Kuzey Amerika şehrinde çalış.';

  @override
  String get stampSouthAmerica => 'Güney Amerika';

  @override
  String get stampSouthAmericaHow => 'Bir Güney Amerika şehrinde çalış.';

  @override
  String get stampOceania => 'Okyanusya';

  @override
  String get stampOceaniaHow => 'Okyanusya\'da bir şehirde çalış.';

  @override
  String get stampEquator => 'Ekvator Geçişi';

  @override
  String get stampEquatorHow => 'Bir yarım küreden diğerine uç.';

  @override
  String get stampLongHaul => 'Uzun Yol';

  @override
  String get stampLongHaulHow =>
      'Tek seferde 8.000 km veya daha uzun bir uçuş yap.';

  @override
  String get stampNightLanding => 'Gece İnişi';

  @override
  String get stampNightLandingHow => 'Bir şehre orada gece olduğu saatte in.';

  @override
  String get stampHomecoming => 'Eve Dönüş';

  @override
  String get stampHomecomingHow =>
      'Bir yolculuktan sonra İstanbul\'a geri dön.';

  @override
  String get stampExplorer => 'Kâşif';

  @override
  String get stampExplorerHow => 'Toplam 10.000 km uç.';

  @override
  String get stampAroundTheWorld => 'Dünyanın Çevresi';

  @override
  String get stampAroundTheWorldHow =>
      'Toplam 40.075 km uç: ekvator boyunca bir tur.';

  @override
  String get stampFrequentFlyer => 'Sadık Yolcu';

  @override
  String get stampFrequentFlyerHow => '10 uçuş yap.';

  @override
  String get stampGoldFlyer => 'Altın Yolcu';

  @override
  String get stampGoldFlyerHow => '25 uçuş yap.';

  @override
  String get stampWorldTour => 'Dünya Turu Tamamlandı';

  @override
  String get stampWorldTourHow => 'Turdaki bütün şehirleri ziyaret et.';

  @override
  String get tabTogether => 'Birlikte';

  @override
  String get togetherTitle => 'Birlikte çalış';

  @override
  String get togetherSubtitle =>
      'Arkadaşlarınla aynı anda odaklan. Odalara sadece davet koduyla girilir.';

  @override
  String get cafeCardTitle => 'Kafede çalış';

  @override
  String get cafeCardBody => 'Odak, mola ve tur sayısını sen ayarla';

  @override
  String get roomRounds => 'Tur';

  @override
  String get flightCardTitle => 'Birlikte uç';

  @override
  String get flightCardBody => 'Rotanı seç, birlikte uç';

  @override
  String get joinWithCode => 'Davet koduyla katıl';

  @override
  String get codeHint => 'Örn. K7P2QM';

  @override
  String get join => 'Katıl';

  @override
  String get codeNotFound => 'Bu kodla açık bir oda yok ya da oda dolu.';

  @override
  String get demoNote =>
      'Önizleme: diğer kişiler şimdilik örnek arkadaşlar. Gerçek odalar hesap sistemiyle gelecek.';

  @override
  String get myTable => 'Benim masam';

  @override
  String get inviteCode => 'Davet kodu';

  @override
  String get codeCopied => 'Kod kopyalandı';

  @override
  String get startTogether => 'Herkes hazır, başlat';

  @override
  String get waitingHost => 'Ev sahibinin başlatması bekleniyor…';

  @override
  String get roomFocus => 'Odak';

  @override
  String get roomBreak => 'Mola';

  @override
  String get roomLayover => 'Aktarma molası';

  @override
  String get roomLeave => 'Ayrıl';

  @override
  String get roomLeaveTitle => 'Odadan ayrılıyor musun?';

  @override
  String get roomLeaveBody =>
      'Diğerleri devam eder; sadece senin en yeni bitkin solar.';

  @override
  String get flightLeaveTitle => 'Paraşütle atlıyor musun?';

  @override
  String get flightLeaveBody =>
      'Uçak yoluna devam eder; sadece senin en yeni bitkin solar.';

  @override
  String get stay => 'Kal';

  @override
  String get roomDoneTitle => 'Birlikte başardınız!';

  @override
  String roomDoneBody(Object minutes, Object coins) {
    return '$minutes dk odak, $coins jeton kazandın.';
  }

  @override
  String landedIn(Object city) {
    return '$city şehrine indiniz! 🛬';
  }

  @override
  String seatsLeft(Object count) {
    return '$count boş koltuk';
  }

  @override
  String get planFrom => 'Nereden';

  @override
  String get planTo => 'Nereye';

  @override
  String planSummary(Object km, Object minutes) {
    return '$km km · $minutes dk odak';
  }

  @override
  String planLegs(Object count) {
    return '$count bacak, aralarda 10 dk aktarma';
  }

  @override
  String get createFlight => 'Uçuşu oluştur';

  @override
  String get openTable => 'Masa aç';

  @override
  String get memberLeft => 'ayrıldı';

  @override
  String get you => 'Sen';

  @override
  String get passportGroupStamps => 'Birlikte uçuş damgaları';

  @override
  String get passportGroupHint =>
      'Arkadaşlarınla birlikte uçup indiğin her şehir bir damga basar.';

  @override
  String newCityStamp(Object city) {
    return 'Pasaportuna $city damgası basıldı!';
  }

  @override
  String get statsCalendar => 'Son 12 hafta';

  @override
  String get statsHours => 'Günün hangi saatinde?';

  @override
  String get statsBestDay => 'En iyi gün';

  @override
  String get statsAverage => 'Günlük ortalama';

  @override
  String get statsLess => 'Az';

  @override
  String get statsMore => 'Çok';

  @override
  String get statsEmptyTitle => 'Henüz istatistik yok';

  @override
  String get statsEmptyBody =>
      'İlk odak seansını bitirdiğinde serin, grafiklerin ve takvimin burada belirecek.';

  @override
  String statsStreakHint(int count) {
    return 'En uzun serin: $count gün';
  }

  @override
  String get statsKeepGoing => 'Bugün bir seans daha serini korur!';

  @override
  String get statsStreakToday => 'Bugün çalıştın, seri devam ediyor';

  @override
  String statsDayValue(String day, int minutes) {
    return '$day: $minutes dk';
  }

  @override
  String statsHourValue(int hour, int minutes) {
    return '$hour:00 · $minutes dk';
  }

  @override
  String get introSkip => 'Atla';

  @override
  String get introNext => 'İleri';

  @override
  String get introStart => 'Hadi başlayalım';

  @override
  String get intro1Title => 'Odaklan, dünyan büyüsün';

  @override
  String get intro1Body =>
      'Her odak seansı dünyana yeni bir şey ekler: bir ağaç, bir hayvan, bir bina, bir şehir.';

  @override
  String get intro2Title => 'Nazik bir hatırlatma';

  @override
  String get intro2Body =>
      'Seansı yarıda bırakırsan yalnızca en yeni bitkin solar. Bir sonraki seansı bitirdiğinde yeniden canlanır.';

  @override
  String get intro3Title => 'Birlikte çalış';

  @override
  String get intro3Body =>
      'Arkadaşlarınla kafede aynı masada ya da aynı uçakta, aynı sayaçla odaklanın.';

  @override
  String get roomNameTitle => 'Odana bir isim ver';

  @override
  String get roomNameHint => 'Örn. Kitap okuma odası';

  @override
  String get roomPresetReading => 'Kitap okuma odası';

  @override
  String get roomPresetExam => 'Sınav hazırlığı';

  @override
  String get roomPresetCode => 'Kod yazma';

  @override
  String get roomPresetLanguage => 'Dil çalışması';

  @override
  String get roomPresetQuiet => 'Sessiz çalışma';

  @override
  String get roomCreate => 'Odayı aç';

  @override
  String get friendsTitle => 'Arkadaşlar';

  @override
  String get friendsEmpty =>
      'Henüz arkadaşın yok. Arkadaş koduyla birini ekle.';

  @override
  String get addFriend => 'Arkadaş ekle';

  @override
  String get myFriendCode => 'Senin arkadaş kodun';

  @override
  String get myFriendCodeBody =>
      'Bu kodu arkadaşına gönder; o da seni eklesin.';

  @override
  String get friendCodeHint => 'Arkadaşının kodu';

  @override
  String friendAdded(String name) {
    return '$name artık arkadaşın 🎉';
  }

  @override
  String get friendNotFound => 'Bu kod geçersiz ya da bu kişi zaten listende.';

  @override
  String get friendOnline => 'Çevrimiçi';

  @override
  String get friendOffline => 'Çevrimdışı';

  @override
  String friendInRoom(String room) {
    return 'Çalışıyor · $room';
  }

  @override
  String get removeFriend => 'Arkadaşlıktan çıkar';

  @override
  String get poke => 'Dürt';

  @override
  String get sendCoffee => 'Kahve yolla';

  @override
  String pokeSent(String name) {
    return 'Dürtüldü: $name 👉';
  }

  @override
  String pokeWait(String name) {
    return 'Biraz bekle, $name az önce dürtüldü.';
  }

  @override
  String coffeeSent(String name) {
    return 'Kahve yollandı: $name ☕';
  }

  @override
  String eventPoke(String name) {
    return '$name seni dürttü 👉';
  }

  @override
  String eventCoffee(String name) {
    return '$name sana kahve yolladı ☕';
  }

  @override
  String eventJoinedRoom(String name, String room) {
    return '$name “$room” odasına girdi';
  }

  @override
  String eventFriendAdded(String name) {
    return '$name ile arkadaş oldunuz';
  }

  @override
  String eventMyPoke(String name) {
    return '$name kişisini dürttün';
  }

  @override
  String eventMyCoffee(String name) {
    return '$name kişisine kahve yolladın';
  }

  @override
  String get activityTitle => 'Etkinlikler';

  @override
  String get activityEmpty =>
      'Henüz bir etkinlik yok. Bir arkadaşını dürtmeye ne dersin?';

  @override
  String get pokeBack => 'Geri dürt';

  @override
  String get justNow => 'şimdi';

  @override
  String minutesAgo(int minutes) {
    return '$minutes dk önce';
  }

  @override
  String hoursAgo(int hours) {
    return '$hours sa önce';
  }

  @override
  String get roomSoundOn => 'Ortam sesini aç';

  @override
  String get roomSoundOff => 'Ortam sesini kapat';

  @override
  String seatsSummary(int count) {
    return '$count kişi çalışıyor';
  }

  @override
  String get colorTheme => 'Renk teması';

  @override
  String get paletteSage => 'Adaçayı';

  @override
  String get paletteLavender => 'Lavanta';

  @override
  String get paletteOcean => 'Okyanus';

  @override
  String get paletteRose => 'Gül';

  @override
  String get paletteAmber => 'Kehribar';

  @override
  String get myCharacter => 'Karakterim';

  @override
  String get editCharacter => 'Karakterini düzenle';

  @override
  String get editCharacterBody =>
      'Saçını, kıyafetini ve aksesuarlarını seç; kafede ve uçakta böyle görüneceksin.';

  @override
  String get characterRandom => 'Rastgele';

  @override
  String get tabSkin => 'Ten';

  @override
  String get tabHair => 'Saç';

  @override
  String get tabClothes => 'Kıyafet';

  @override
  String get tabAccessories => 'Aksesuar';

  @override
  String get skinTone => 'Ten rengi';

  @override
  String get hairStyle => 'Saç modeli';

  @override
  String get hairColor => 'Saç rengi';

  @override
  String get topColor => 'Üst';

  @override
  String get legsColor => 'Alt';

  @override
  String get headItem => 'Başa';

  @override
  String get faceItem => 'Yüze';

  @override
  String get accessoryColor => 'Aksesuar rengi';

  @override
  String get optionNone => 'Yok';

  @override
  String get hairShort => 'Kısa';

  @override
  String get hairLong => 'Uzun';

  @override
  String get hairBun => 'Topuz';

  @override
  String get hairCurly => 'Kıvırcık';

  @override
  String get hairBob => 'Küt';

  @override
  String get hairPonytail => 'At kuyruğu';

  @override
  String get hairNone => 'Saçsız';

  @override
  String get itemCap => 'Şapka';

  @override
  String get itemBeanie => 'Bere';

  @override
  String get itemHeadphones => 'Kulaklık';

  @override
  String get itemBow => 'Toka';

  @override
  String get itemGlasses => 'Gözlük';

  @override
  String get itemSunglasses => 'Güneş gözlüğü';

  @override
  String get itemBeard => 'Sakal';

  @override
  String get focusSoundTitle => 'Odak sesi';

  @override
  String get focusSoundWorld => 'Dünyanın kendi sesi';

  @override
  String get soundOff => 'Kapalı';

  @override
  String get soundNature => 'Doğa ve gürültü';

  @override
  String get soundMusic => 'Müzik';

  @override
  String get soundRain => 'Yağmur';

  @override
  String get soundForest => 'Orman';

  @override
  String get soundOcean => 'Okyanus dalgaları';

  @override
  String get soundFire => 'Şömine';

  @override
  String get soundSpace => 'Uzay';

  @override
  String get soundBrown => 'Kahverengi gürültü';

  @override
  String get soundCafe => 'Kafe';

  @override
  String get soundCabin => 'Uçak kabini';

  @override
  String get soundPiano => 'Sakin piyano';

  @override
  String get soundPad => 'Ambiyans';

  @override
  String get showWorld => 'Dünyamı göster';

  @override
  String get backToFocus => 'Odağa dön';

  @override
  String get settingsFocusMode => 'Odak modu';

  @override
  String get focusFullscreen => 'Tam ekran odak';

  @override
  String get focusFullscreenBody =>
      'Oturum, sayaç ve büyüyen nesneyle tam ekran açılır';

  @override
  String get strictMode => 'Katı mod';

  @override
  String get strictModeBody =>
      'Odak sırasında uygulamadan çıkarsan oturum bozulur';

  @override
  String get strictGrace => 'Uygulama dışında izin verilen süre';

  @override
  String strictGraceValue(int seconds) {
    return '$seconds sn';
  }

  @override
  String get strictFailedTitle => 'Oturum bozuldu';

  @override
  String get strictFailedBody =>
      'Katı moddayken uygulamadan çıktığın için bu oturum sayılmadı. Son eklediğin biraz yıprandı.';

  @override
  String get strictNotifTitle => 'Focus: Study Mate\'e geri dön!';

  @override
  String strictNotifBody(int seconds) {
    return 'Katı mod açık: $seconds saniye içinde dönmezsen oturum bozulur.';
  }

  @override
  String get strictLocked => 'Oturum bitene kadar uygulamadan çıkış kapalı.';

  @override
  String get inviteFriend => 'Arkadaşını davet et';

  @override
  String inviteMessage(String code) {
    return 'Focus: Study Mate\'te birlikte odaklanalım! Arkadaş kodumla beni ekle: $code';
  }

  @override
  String get messageFriend => 'Mesaj';

  @override
  String get chatHint => 'Bir mesaj yaz…';

  @override
  String get chatSend => 'Gönder';

  @override
  String chatEmpty(String name) {
    return '$name ile selamlaş 👋';
  }

  @override
  String eventMessage(String name) {
    return '$name sana mesaj gönderdi 💬';
  }

  @override
  String get quick1 => 'Hadi çalışalım! 📚';

  @override
  String get quick2 => 'Ne çalışıyorsun?';

  @override
  String get quick3 => 'Mola mı? ☕';

  @override
  String get quick4 => 'Başaracaksın! 💪';

  @override
  String get reply1 => 'Tabii, ben varım! 📚';

  @override
  String get reply2 => 'Şu an matematik, az kaldı.';

  @override
  String get reply3 => 'Sağ ol, sen de! 💪';

  @override
  String get reply4 => 'Bu seanstan sonra kahve? ☕';

  @override
  String get parachuteBye => 'Yerde görüşürüz! 🪂';

  @override
  String get parachuteCost =>
      'Odak yarıda kaldı: son eklediğin biraz yıprandı 🥀';

  @override
  String get visitWorld => 'Dünyasını gez';

  @override
  String get leaveHeart => 'Kalp bırak';

  @override
  String get heartSent => 'Kalbin gönderildi! ❤️';

  @override
  String get leaderboard => 'Sıralama';

  @override
  String get rankWeek => 'Bu hafta';

  @override
  String get rankMonth => 'Bu ay';

  @override
  String get rankAll => 'Tüm zamanlar';

  @override
  String playerLevel(int level) {
    return 'Seviye $level';
  }

  @override
  String levelToNext(int minutes) {
    return 'Sonraki seviyeye $minutes dk';
  }

  @override
  String get rankYou => 'Sen';

  @override
  String rankPlace(int place) {
    return '$place. sıradasın';
  }

  @override
  String rankBehind(int minutes, String name) {
    return '$name seni $minutes dk geçiyor';
  }

  @override
  String get rankLeading => 'Zirvedesin! Böyle devam 🏆';

  @override
  String get weeklyChampion => 'Geçen haftanın şampiyonu sensin! 🏆';

  @override
  String weeklyPodium(int place) {
    return 'Geçen hafta $place. oldun! 🎉';
  }

  @override
  String get weeklyRecap => 'Yeni hafta başladı';

  @override
  String weeklyMinutes(int minutes) {
    return 'Geçen hafta $minutes dk odaklandın.';
  }

  @override
  String weeklyPrize(int coins) {
    return '+$coins 🪙 ödül';
  }

  @override
  String get weeklyGo => 'Bu hafta da göster kendini 💪';

  @override
  String get weeklyNice => 'Harika!';

  @override
  String overtaken(String name) {
    return '$name seni sıralamada geçti! Geri almak için bir odak başlat 🔥';
  }

  @override
  String heldNotices(int count) {
    return 'Odaktayken $count bildirim geldi';
  }

  @override
  String get seeAll => 'Gör';

  @override
  String get greetingLondon => 'Hello';

  @override
  String get factLondon =>
      'Big Ben aslında saat kulesinin içindeki büyük çanın adıdır.';

  @override
  String get greetingMoscow => 'Privet';

  @override
  String get factMoscow =>
      'Aziz Vasil Katedrali\'nin dokuz şapeli var ve her birinin kendi kubbesi bulunur.';

  @override
  String get greetingDubai => 'Marhaba';

  @override
  String get factDubai =>
      'Burj Khalifa 828 metreyle dünyanın en yüksek binasıdır.';

  @override
  String get greetingAgra => 'Namaste';

  @override
  String get factAgra =>
      'Tac Mahal\'in beyaz mermeri sabahtan akşama renk değiştiriyormuş gibi görünür.';

  @override
  String get greetingBeijing => 'Nǐ hǎo';

  @override
  String get factBeijing =>
      'Cennet Tapınağı tek bir çivi kullanılmadan inşa edilmiştir.';

  @override
  String get greetingCapeTown => 'Howzit';

  @override
  String get factCapeTown =>
      'Masa Dağı, Dünya\'nın en yaşlı dağlarından biridir.';

  @override
  String get greetingAntarctica => 'Brrr!';

  @override
  String get factAntarctica =>
      'Antarktika, Dünya\'daki tatlı suyun yaklaşık %70\'ini barındırır.';

  @override
  String get greetingMachuPicchu => 'Hola';

  @override
  String get factMachuPicchu =>
      'Machu Picchu, İnkalar tarafından harç kullanılmadan inşa edildi.';

  @override
  String get greetingMexico => '¡Hola!';

  @override
  String get factMexico =>
      'Ekinokslarda Chichén Itzá\'nın merdivenlerinden bir gölge yılan süzülür.';

  @override
  String get greetingSanFrancisco => 'Hey there';

  @override
  String get factSanFrancisco =>
      'Golden Gate Köprüsü \'Uluslararası Turuncu\' adlı bir renge boyanmıştır.';

  @override
  String get stampAntarctica => 'Antarktika';

  @override
  String get stampAntarcticaHow => 'Antarktika\'da çalış.';

  @override
  String friendFocusing(int minutes) {
    return 'Odakta · bugün $minutes dk';
  }

  @override
  String friendOnlineToday(int minutes) {
    return 'Çevrimiçi · bugün $minutes dk';
  }

  @override
  String get socialSignInTitle => 'Arkadaşlarınla birlikte çalış';

  @override
  String get socialSignInBody =>
      'Arkadaş eklemek ve kimin odakta olduğunu görmek için giriş yap.';

  @override
  String get signInWithApple => 'Apple ile giriş yap';

  @override
  String get signInFailed => 'Giriş yapılamadı. Tekrar dene.';

  @override
  String get nicknameTitle => 'Arkadaşların seni nasıl görsün?';

  @override
  String get nicknameHint => 'Takma ad';

  @override
  String get nicknameSave => 'Kaydet';

  @override
  String get accountMenu => 'Hesap';

  @override
  String get signOut => 'Çıkış yap';

  @override
  String get deleteAccount => 'Hesabı sil';

  @override
  String get deleteAccountBody =>
      'Hesabın, arkadaş listen ve gönderdiğin her şey kalıcı olarak silinir. Bahçen ve istatistiklerin bu telefonda kalır.';

  @override
  String get deleteAccountDone => 'Hesabın silindi.';

  @override
  String get actionFailed => 'Bir şeyler ters gitti. Tekrar dene.';

  @override
  String get blockFriend => 'Engelle';

  @override
  String get blockFriendBody =>
      'Listenden çıkar; seni bir daha ekleyemez ve sana bir şey gönderemez.';

  @override
  String get reportFriend => 'Bildir';

  @override
  String get reportSent => 'Teşekkürler, inceleyeceğiz.';

  @override
  String get renovate => 'Düzenle';

  @override
  String get renovatePick => 'Taşımak istediğin şeye dokun';

  @override
  String renovatePlace(String name) {
    return '$name için yeni yere dokun';
  }

  @override
  String get renovateCantGo => 'Bu oraya konamaz';

  @override
  String get renovateUnlockFirst => 'Önce kilidini aç';

  @override
  String get renovateDone => 'Bitti';

  @override
  String get renovateReset => 'Sıfırla';

  @override
  String get deskLaptop => 'Laptop';

  @override
  String get deskNotebook => 'Defter';

  @override
  String get deskTablet => 'Tablet';

  @override
  String get deskBook => 'Kitap';

  @override
  String get pickSeat => 'Oturmak için boş bir sandalyeye dokun';

  @override
  String get greetingMecca => 'Esselamü aleyküm';

  @override
  String get factMecca =>
      'Her yıl milyonlarca hacı, Mescid-i Haram\'ın kalbindeki Kâbe\'yi tavaf eder.';

  @override
  String get charDone => 'Bitti';

  @override
  String get charCancel => 'İptal';

  @override
  String get customColor => 'Özel renk';

  @override
  String get outfitStyle => 'Kıyafet stili';

  @override
  String get hairSpiky => 'Diken';

  @override
  String get hairBraids => 'Örgü';

  @override
  String get hairAfro => 'Afro';

  @override
  String get hairMohawk => 'Mohikan';

  @override
  String get hairWavy => 'Dalgalı';

  @override
  String get itemBeret => 'Bere';

  @override
  String get itemBandana => 'Bandana';

  @override
  String get itemFlower => 'Çiçek';

  @override
  String get itemCrown => 'Taç';

  @override
  String get itemRoundGlasses => 'Yuvarlak gözlük';

  @override
  String get itemMustache => 'Bıyık';

  @override
  String get itemEarrings => 'Küpe';

  @override
  String get itemFreckles => 'Çil';

  @override
  String get outfitHoodie => 'Kapüşonlu';

  @override
  String get outfitCollar => 'Gömlek';

  @override
  String get outfitJacket => 'Ceket';

  @override
  String get outfitTie => 'Kravat';

  @override
  String get outfitScarf => 'Atkı';

  @override
  String get townBuild => 'Kasabayı kur';

  @override
  String get townHintPick => 'Bir şey seç, sonra bir kareye dokun';

  @override
  String townHintPlace(Object name) {
    return '$name için bir kareye dokun';
  }

  @override
  String get townHintPaint =>
      'Karelere dokunarak boya, tekrar dokununca silinir';

  @override
  String get townHintSelected =>
      'Döndür, kaldır ya da taşımak için yeni bir kareye dokun';

  @override
  String get townTabBuildings => 'Binalar';

  @override
  String get townTabDecor => 'Süsler';

  @override
  String get townTabGround => 'Zemin';

  @override
  String get townRoad => 'Yol';

  @override
  String get townWater => 'Gölet';

  @override
  String get townErase => 'Silgi';

  @override
  String get townTurn => 'Döndür';

  @override
  String get townRemove => 'Kaldır';

  @override
  String get townOnMap => 'Haritada';

  @override
  String get townToPlace => 'Yerleştir';

  @override
  String openWithCoins(Object coins) {
    return 'Açmak için seç: $coins coin';
  }

  @override
  String get decorTree => 'Ağaç';

  @override
  String get decorPine => 'Çam';

  @override
  String get decorFlowers => 'Çiçek';

  @override
  String get decorFence => 'Çit';

  @override
  String get decorRock => 'Kaya';

  @override
  String get decorKennel => 'Kulübe';

  @override
  String get decorDock => 'İskele';

  @override
  String get editWorld => 'Dünyamı düzenle';

  @override
  String get openRoom => 'Oda aç';

  @override
  String get openRoomBody => 'Arkadaşlarınla aynı anda odaklan';

  @override
  String get liveNow => 'Şimdi';

  @override
  String get openRooms => 'Şu an açık odalar';

  @override
  String get noOpenRooms => 'Şu an açık oda yok. İlk masayı sen aç!';

  @override
  String get sitNext => 'Yanına otur';

  @override
  String roomPeople(Object count) {
    return '$count kişi';
  }

  @override
  String get inviteEmptyTitle => 'Birlikte daha keyifli';

  @override
  String get inviteEmptyBody => 'Arkadaşını davet et, aynı masada çalışın.';

  @override
  String get weeklyGoalTitle => 'Haftalık ortak hedef';

  @override
  String weeklyGoalBody(Object done, Object goal) {
    return 'Birlikte $done / $goal saat';
  }

  @override
  String weeklyGoalDone(Object coins) {
    return 'Hedef tamam! +$coins 🪙';
  }

  @override
  String get shareRoom => 'Paylaş';

  @override
  String shareRoomMessage(Object code) {
    return 'Focus: Study Mate\'de masama gel! Davet kodu: $code';
  }

  @override
  String togetherBonus(Object coins) {
    return '+$coins 🪙 birlikte bonusu';
  }

  @override
  String get togetherBonusHint =>
      'Arkadaşla bitirilen oturumlar +%25 coin kazandırır';

  @override
  String jointStreak(Object count) {
    return 'Birlikte $count gün seri';
  }

  @override
  String get settingsAbout => 'Hakkında';

  @override
  String get privacyPolicy => 'Gizlilik politikası';

  @override
  String get adPrivacy => 'Reklam gizlilik seçenekleri';

  @override
  String get supportPage => 'Destek';

  @override
  String get roomSignInTitle => 'Birlikte çalışmak için giriş yap';

  @override
  String get roomSignInBody =>
      'Arkadaşlarınla aynı odada çalışmak için giriş yap. İstersen hesap açmadan, sadece bir isimle misafir olarak da katılabilirsin.';

  @override
  String get roomNeedsNickname => 'Önce Birlikte sekmesinde takma adını seç.';

  @override
  String get signInWithGoogle => 'Google ile giriş yap';

  @override
  String get orGuest => 'ya da hesapsız katıl';

  @override
  String get guestNameHint => 'Odada görünecek adın';

  @override
  String get continueAsGuest => 'Misafir olarak devam et';

  @override
  String get faceMood => 'Yüz ifadesi';

  @override
  String get moodSmile => 'Gülümseme';

  @override
  String get moodGrin => 'Kahkaha';

  @override
  String get moodWink => 'Göz kırpma';

  @override
  String get moodSurprised => 'Şaşkın';

  @override
  String get moodSleepy => 'Uykulu';

  @override
  String get moodCalm => 'Sakin';

  @override
  String get widgetPaused => 'Duraklatıldı';

  @override
  String get widgetIdle => 'Odaklanmaya hazır mısın?';

  @override
  String widgetStreak(int n) {
    return '$n gün seri';
  }

  @override
  String get watchToUnlock => 'Video izle, kilidi aç';

  @override
  String get adNotReady => 'Video henüz hazır değil. Biraz sonra tekrar dene.';

  @override
  String get coinAdTitle => 'Bedava coin';

  @override
  String coinAdBody(int coins) {
    return 'Kısa bir video izle, $coins coin kazan. Bunu 3 saatte bir yapabilirsin.';
  }

  @override
  String get coinAdWatch => 'Video izle';

  @override
  String coinAdDone(int coins) {
    return '+$coins coin!';
  }

  @override
  String get nameNotAllowed =>
      'Bu isme izin verilmiyor. Lütfen başka bir isim seç.';

  @override
  String get termsOfUse => 'Kullanım koşulları';

  @override
  String get signInAgree =>
      'Devam ederek Kullanım Koşulları ve Gizlilik Politikası\'nı kabul etmiş olursun.';

  @override
  String get soundCredits => 'Ses kaynakları';

  @override
  String get soundCreditsNote =>
      'Odak seslerinde kullanılan kayıtlar; uygulama için kırpılıp döngüye alındı. Kaynağını açmak için dokun.';
}
