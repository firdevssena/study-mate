// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Focus: Study Mate';

  @override
  String get tabFocus => 'Fokus';

  @override
  String get tabWorld => 'Duniaku';

  @override
  String get tabStats => 'Statistik';

  @override
  String get tabSettings => 'Pengaturan';

  @override
  String get phaseFocus => 'Fokus';

  @override
  String get phaseShortBreak => 'Istirahat singkat';

  @override
  String get phaseLongBreak => 'Istirahat panjang';

  @override
  String get start => 'Mulai';

  @override
  String get pause => 'Jeda';

  @override
  String get resume => 'Lanjutkan';

  @override
  String get giveUp => 'Menyerah';

  @override
  String get skipBreak => 'Lewati istirahat';

  @override
  String pausesLeft(int count) {
    return 'Sisa $count jeda';
  }

  @override
  String get noPausesLeft => 'Jeda sudah habis, kamu pasti bisa!';

  @override
  String pausedHint(int minutes) {
    return 'Dijeda. Kembali dalam $minutes menit atau hal terbaru di duniamu akan layu.';
  }

  @override
  String growing(String name) {
    return 'Sedang tumbuh: $name';
  }

  @override
  String get giveUpTitle => 'Menyerah di sesi ini?';

  @override
  String get giveUpBody =>
      'Hal terbaru di duniamu akan sedikit layu. Satu sesi selesai akan memulihkannya.';

  @override
  String get giveUpGraceBody => 'Kamu baru mulai, tidak ada yang layu.';

  @override
  String get keepGoing => 'Lanjut terus';

  @override
  String get giveUpConfirm => 'Menyerah';

  @override
  String get sessionDoneTitle => 'Sesi selesai!';

  @override
  String rewardMinutes(int minutes) {
    return '+$minutes menit belajar';
  }

  @override
  String rewardCoins(int coins) {
    return '+$coins koin';
  }

  @override
  String newLevelUnlocked(String name) {
    return 'Baru terbuka: $name';
  }

  @override
  String get revived => 'Semua yang layu segar kembali ✨';

  @override
  String get wiltedTitle => 'Kreasi terbarumu sedikit rusak';

  @override
  String get notWiltedTitle => 'Sesi berakhir';

  @override
  String get pauseTooLongTitle => 'Jedanya terlalu lama';

  @override
  String get breakDoneTitle => 'Istirahat selesai';

  @override
  String get breakDoneBody => 'Siap untuk sesi fokus berikutnya?';

  @override
  String get startBreak => 'Mulai istirahat';

  @override
  String get startFocus => 'Mulai fokus';

  @override
  String get ok => 'OK';

  @override
  String get notifFocusTitle => 'Sesi fokus selesai 🎉';

  @override
  String get notifFocusBody =>
      'Sesi selesai, duniamu bertambah. Waktunya istirahat!';

  @override
  String get notifBreakTitle => 'Istirahat selesai';

  @override
  String get notifBreakBody => 'Ayo tumbuhkan sesuatu yang baru.';

  @override
  String get motivationDone0 => 'Kerja bagus, selangkah lebih dekat! 🌟';

  @override
  String get motivationDone1 => 'Duniamu berterima kasih 🌍';

  @override
  String get motivationDone2 => 'Fokus cocok untukmu ✨';

  @override
  String get motivationDone3 => 'Sesi kecil, mimpi besar 💪';

  @override
  String get motivationDone4 => 'Kamu hadir, itu yang penting 💛';

  @override
  String get motivationWilt0 => 'Kamu sudah setengah jalan 💫 Satu sesi lagi?';

  @override
  String get motivationWilt1 =>
      'Semua orang butuh jeda. Kembali saat kamu siap 💛';

  @override
  String get motivationWilt2 =>
      'Tenang, akan bersinar lagi di sesi berikutnya 🌸';

  @override
  String get motivationWilt3 =>
      'Dirimu besok akan berterima kasih karena kamu mencoba lagi hari ini ✨';

  @override
  String get motivationWilt4 =>
      'Langkah kecil tetap berarti. Coba yang lebih singkat? 🐢';

  @override
  String get chooseThemeTitle => 'Pilih duniamu';

  @override
  String get chooseThemeBody =>
      'Apa yang ingin kamu tumbuhkan saat belajar? Bisa diganti kapan saja.';

  @override
  String get continueBtn => 'Lanjut';

  @override
  String coins(int coins) {
    return '$coins koin';
  }

  @override
  String themeMinutes(int minutes) {
    return '$minutes menit di dunia ini';
  }

  @override
  String get changeTheme => 'Ganti dunia';

  @override
  String get levels => 'Level';

  @override
  String get myCollection => 'Koleksiku';

  @override
  String get emptyCollection =>
      'Selesaikan satu sesi fokus untuk menumbuhkan yang pertama!';

  @override
  String unlockWithTime(int minutes) {
    return 'Terbuka di $minutes menit';
  }

  @override
  String buyFor(int price) {
    return '$price 🪙';
  }

  @override
  String get selected => 'Dipilih';

  @override
  String get select => 'Pilih';

  @override
  String get notEnoughCoins => 'Koinmu belum cukup, terus belajar!';

  @override
  String unlocked(String name) {
    return 'Terbuka: $name';
  }

  @override
  String get statsToday => 'Hari ini';

  @override
  String get statsWeek => 'Minggu ini';

  @override
  String get statsTotal => 'Total';

  @override
  String get statsStreak => 'Beruntun';

  @override
  String get statsLongest => 'Beruntun terbaik';

  @override
  String get statsSessions => 'Sesi';

  @override
  String minutesShort(int minutes) {
    return '$minutes mnt';
  }

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hari',
    );
    return '$_temp0';
  }

  @override
  String get last7Days => '7 hari terakhir';

  @override
  String get settingsTimer => 'Timer';

  @override
  String get focusMinutes => 'Durasi fokus';

  @override
  String get shortBreakMinutes => 'Istirahat singkat';

  @override
  String get longBreakMinutes => 'Istirahat panjang';

  @override
  String get longBreakEvery => 'Istirahat panjang setelah';

  @override
  String sessionsCount(int count) {
    return '$count sesi';
  }

  @override
  String get settingsAppearance => 'Tampilan';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Terang';

  @override
  String get themeDark => 'Gelap';

  @override
  String get settingsLanguage => 'Bahasa';

  @override
  String get languageSystem => 'Bahasa perangkat';

  @override
  String get settingsAppliesNext =>
      'Perubahan timer berlaku di sesi berikutnya.';

  @override
  String get loading => 'Memuat…';

  @override
  String get errorGeneric => 'Terjadi kesalahan. Silakan coba lagi.';

  @override
  String semanticTimer(int minutes, int seconds) {
    return 'Sisa $minutes menit $seconds detik';
  }

  @override
  String get studyInThisWorld => 'Belajar di dunia ini';

  @override
  String get currentWorld => 'Kamu di sini';

  @override
  String get lockedDuringSession => 'Tidak bisa diubah selama sesi.';

  @override
  String get buildThis => 'Bangun ini';

  @override
  String get buildingNext => 'Berikutnya dibangun';

  @override
  String get underConstruction => 'Sedang dibangun';

  @override
  String builtTimes(int count) {
    return 'Dibangun $count kali';
  }

  @override
  String get notBuiltYet => 'Belum dibangun. Bangun dengan sesi fokus!';

  @override
  String openedOn(String date) {
    return 'Dibuka: $date';
  }

  @override
  String minutesOnBuilding(int minutes) {
    return 'Kamu belajar $minutes menit untuk ini';
  }

  @override
  String get wiltedBuilding =>
      'Agak rusak. Sesi berikutnya akan memperbaikinya.';

  @override
  String lockedNeeds(int minutes, int price) {
    return 'Terbuka setelah $minutes menit atau dengan $price koin';
  }

  @override
  String get reduceMotion => 'Kurangi gerakan';

  @override
  String get reduceMotionBody => 'Mematikan animasi dunia';

  @override
  String worldSceneLabel(String name, int built, int total) {
    return '$name: $built dari $total didapat';
  }

  @override
  String get tapThemeToChange => 'Ketuk untuk ganti dunia';

  @override
  String get ambientSound => 'Suara latar';

  @override
  String get ambientSoundBody =>
      'Dengung pelan di luar angkasa, gelembung dan air di bawah laut';

  @override
  String themeRetired(String name, String next) {
    return 'Dunia \"$name\" sudah dihentikan. Kami memindahkanmu ke $next; koin dan menitmu aman.';
  }

  @override
  String get panelExpand => 'Perbesar panel';

  @override
  String get panelCollapse => 'Perkecil panel';

  @override
  String get realSeasons => 'Musim nyata';

  @override
  String get realSeasonsBody => 'Kebun buah mengikuti musim di kalender';

  @override
  String plantedOn(String date) {
    return 'Ditanam: $date';
  }

  @override
  String treesOf(int count) {
    return '$count pohon buah ini';
  }

  @override
  String get zoneOpened => 'Area baru terbuka!';

  @override
  String get greetingIstanbul => 'Merhaba';

  @override
  String get factIstanbul =>
      'Istanbul adalah satu-satunya kota besar yang membentang di dua benua.';

  @override
  String get greetingParis => 'Bonjour';

  @override
  String get factParis =>
      'Menara Eiffel bertambah tinggi sekitar 15 cm saat panas musim panas.';

  @override
  String get greetingRome => 'Ciao';

  @override
  String get factRome =>
      'Koin senilai ribuan euro dilempar ke Air Mancur Trevi setiap hari.';

  @override
  String get greetingTokyo => 'Konnichiwa';

  @override
  String get factTokyo =>
      'Tokyo adalah wilayah metropolitan terpadat di dunia.';

  @override
  String get greetingCairo => 'Marhaba';

  @override
  String get factCairo =>
      'Piramida Giza adalah satu-satunya keajaiban dunia kuno yang masih berdiri.';

  @override
  String get greetingNewYork => 'Hello';

  @override
  String get factNewYork => 'Lebih dari 800 bahasa digunakan di New York.';

  @override
  String get greetingRio => 'Olá';

  @override
  String get factRio => 'Patung Kristus Penebus selesai dibangun pada 1931.';

  @override
  String get greetingSydney => 'G\'day';

  @override
  String get factSydney =>
      'Atap Gedung Opera dilapisi lebih dari satu juta ubin.';

  @override
  String get passport => 'Paspor';

  @override
  String get passportHint =>
      'Setiap sesi terbang ke sebuah kota dan menambah cap.';

  @override
  String localTime(String time) {
    return 'Waktu setempat $time';
  }

  @override
  String visitedOn(String date) {
    return 'Dikunjungi: $date';
  }

  @override
  String minutesInCity(int minutes) {
    return 'Kamu belajar $minutes menit di sini';
  }

  @override
  String get notVisitedYet => 'Belum dikunjungi';

  @override
  String get backToMap => 'Kembali ke peta';

  @override
  String flyingTo(String name) {
    return 'Terbang ke: $name';
  }

  @override
  String get mapPacific => 'Samudra Pasifik';

  @override
  String get mapAtlantic => 'Samudra Atlantik';

  @override
  String get mapIndian => 'Samudra Hindia';

  @override
  String get mapArctic => 'Samudra Arktik';

  @override
  String get mapSouthern => 'Samudra Selatan';

  @override
  String get mapNorthAmerica => 'Amerika Utara';

  @override
  String get mapSouthAmerica => 'Amerika Selatan';

  @override
  String get mapEurope => 'Eropa';

  @override
  String get mapAfrica => 'Afrika';

  @override
  String get mapAsia => 'Asia';

  @override
  String get mapOceania => 'Oseania';

  @override
  String get mapAntarctica => 'Antarktika';

  @override
  String get passportCityStamps => 'Cap kota';

  @override
  String get passportSpecialStamps => 'Cap spesial';

  @override
  String get passportSpecialHint =>
      'Didapat dari caramu bepergian. Ketuk untuk melihat caranya.';

  @override
  String get stampLocked => 'Belum didapat';

  @override
  String stampEarnedOn(String date) {
    return 'Didapat pada $date';
  }

  @override
  String newSpecialStamp(String name) {
    return 'Cap spesial baru: $name';
  }

  @override
  String get statFlights => 'Penerbangan';

  @override
  String get statDistance => 'Jarak';

  @override
  String get statCities => 'Kota';

  @override
  String get statContinents => 'Benua';

  @override
  String kmShort(String km) {
    return '$km km';
  }

  @override
  String get stampFirstFlight => 'Penerbangan pertama';

  @override
  String get stampFirstFlightHow => 'Terbang ke kota baru untuk pertama kali.';

  @override
  String get stampEurope => 'Eropa';

  @override
  String get stampEuropeHow => 'Belajar di kota Eropa.';

  @override
  String get stampAsia => 'Asia';

  @override
  String get stampAsiaHow => 'Belajar di kota Asia.';

  @override
  String get stampAfrica => 'Afrika';

  @override
  String get stampAfricaHow => 'Belajar di kota Afrika.';

  @override
  String get stampNorthAmerica => 'Amerika Utara';

  @override
  String get stampNorthAmericaHow => 'Belajar di kota Amerika Utara.';

  @override
  String get stampSouthAmerica => 'Amerika Selatan';

  @override
  String get stampSouthAmericaHow => 'Belajar di kota Amerika Selatan.';

  @override
  String get stampOceania => 'Oseania';

  @override
  String get stampOceaniaHow => 'Belajar di kota Oseania.';

  @override
  String get stampEquator => 'Melintasi khatulistiwa';

  @override
  String get stampEquatorHow =>
      'Terbang dari satu belahan bumi ke belahan lainnya.';

  @override
  String get stampLongHaul => 'Jarak jauh';

  @override
  String get stampLongHaulHow =>
      'Lakukan satu penerbangan 8.000 km atau lebih.';

  @override
  String get stampNightLanding => 'Pendaratan malam';

  @override
  String get stampNightLandingHow =>
      'Mendarat di kota saat di sana sedang malam.';

  @override
  String get stampHomecoming => 'Pulang';

  @override
  String get stampHomecomingHow =>
      'Terbang kembali ke Istanbul setelah perjalanan.';

  @override
  String get stampExplorer => 'Penjelajah';

  @override
  String get stampExplorerHow => 'Terbang total 10.000 km.';

  @override
  String get stampAroundTheWorld => 'Keliling dunia';

  @override
  String get stampAroundTheWorldHow =>
      'Terbang total 40.075 km, sekali keliling khatulistiwa.';

  @override
  String get stampFrequentFlyer => 'Penumpang setia';

  @override
  String get stampFrequentFlyerHow => 'Lakukan 10 penerbangan.';

  @override
  String get stampGoldFlyer => 'Penumpang emas';

  @override
  String get stampGoldFlyerHow => 'Lakukan 25 penerbangan.';

  @override
  String get stampWorldTour => 'Tur dunia selesai';

  @override
  String get stampWorldTourHow => 'Kunjungi semua kota dalam tur.';

  @override
  String get tabTogether => 'Bersama';

  @override
  String get togetherTitle => 'Belajar bersama';

  @override
  String get togetherSubtitle =>
      'Fokus bersamaan dengan teman. Ruang hanya terbuka dengan kode undangan.';

  @override
  String get cafeCardTitle => 'Belajar di kafe';

  @override
  String get cafeCardBody => 'Atur sendiri fokus, istirahat, dan putaran';

  @override
  String get roomRounds => 'Putaran';

  @override
  String get flightCardTitle => 'Terbang bersama';

  @override
  String get flightCardBody => 'Pilih rute dan terbang bersama';

  @override
  String get joinWithCode => 'Gabung dengan kode undangan';

  @override
  String get codeHint => 'mis. K7P2QM';

  @override
  String get join => 'Gabung';

  @override
  String get codeNotFound =>
      'Tidak ada ruang terbuka dengan kode itu, atau sudah penuh.';

  @override
  String get demoNote =>
      'Pratinjau: untuk saat ini yang lain adalah teman contoh. Ruang sungguhan hadir bersama akun.';

  @override
  String get myTable => 'Mejaku';

  @override
  String get inviteCode => 'Kode undangan';

  @override
  String get codeCopied => 'Kode disalin';

  @override
  String get startTogether => 'Semua siap, mulai';

  @override
  String get waitingHost => 'Menunggu tuan rumah memulai…';

  @override
  String get roomFocus => 'Fokus';

  @override
  String get roomBreak => 'Istirahat';

  @override
  String get roomLayover => 'Transit';

  @override
  String get roomLeave => 'Keluar';

  @override
  String get roomLeaveTitle => 'Keluar dari ruang?';

  @override
  String get roomLeaveBody =>
      'Yang lain tetap lanjut; hanya tanaman terbarumu yang layu.';

  @override
  String get flightLeaveTitle => 'Lompat dengan parasut?';

  @override
  String get flightLeaveBody =>
      'Pesawat terus terbang; hanya tanaman terbarumu yang layu.';

  @override
  String get stay => 'Tetap';

  @override
  String get roomDoneTitle => 'Kalian berhasil bersama!';

  @override
  String roomDoneBody(Object minutes, Object coins) {
    return '$minutes menit fokus, $coins koin didapat.';
  }

  @override
  String landedIn(Object city) {
    return 'Mendarat di $city! 🛬';
  }

  @override
  String seatsLeft(Object count) {
    return 'Sisa $count kursi';
  }

  @override
  String get planFrom => 'Dari';

  @override
  String get planTo => 'Ke';

  @override
  String planSummary(Object km, Object minutes) {
    return '$km km · $minutes menit fokus';
  }

  @override
  String planLegs(Object count) {
    return '$count rute, transit 10 menit di antaranya';
  }

  @override
  String get createFlight => 'Buat penerbangan';

  @override
  String get openTable => 'Buka meja';

  @override
  String get memberLeft => 'keluar';

  @override
  String get you => 'Kamu';

  @override
  String get passportGroupStamps => 'Cap penerbangan grup';

  @override
  String get passportGroupHint =>
      'Setiap kota tempat kamu mendarat bersama teman akan dicap di paspormu.';

  @override
  String newCityStamp(Object city) {
    return '$city sudah dicap di paspormu!';
  }

  @override
  String get statsCalendar => '12 minggu terakhir';

  @override
  String get statsHours => 'Jam berapa dalam sehari?';

  @override
  String get statsBestDay => 'Hari terbaik';

  @override
  String get statsAverage => 'Rata-rata harian';

  @override
  String get statsLess => 'Sedikit';

  @override
  String get statsMore => 'Banyak';

  @override
  String get statsEmptyTitle => 'Belum ada statistik';

  @override
  String get statsEmptyBody =>
      'Selesaikan sesi fokus pertamamu, lalu beruntun, grafik, dan kalender akan muncul di sini.';

  @override
  String statsStreakHint(int count) {
    return 'Beruntun terpanjang: $count hari';
  }

  @override
  String get statsKeepGoing => 'Satu sesi hari ini menjaga beruntunmu!';

  @override
  String get statsStreakToday =>
      'Kamu sudah belajar hari ini, beruntun berlanjut';

  @override
  String statsDayValue(String day, int minutes) {
    return '$day: $minutes mnt';
  }

  @override
  String statsHourValue(int hour, int minutes) {
    return '$hour:00 · $minutes mnt';
  }

  @override
  String get introSkip => 'Lewati';

  @override
  String get introNext => 'Berikutnya';

  @override
  String get introStart => 'Ayo mulai';

  @override
  String get intro1Title => 'Fokus, dan duniamu tumbuh';

  @override
  String get intro1Body =>
      'Setiap sesi fokus menambah sesuatu ke duniamu: pohon, hewan, bangunan, kota.';

  @override
  String get intro2Title => 'Dorongan lembut';

  @override
  String get intro2Body =>
      'Menyerah di tengah jalan hanya membuat tanaman terbarumu layu. Selesaikan sesi berikutnya dan ia hidup kembali.';

  @override
  String get intro3Title => 'Belajar bersama';

  @override
  String get intro3Body =>
      'Fokus bersama teman di satu meja kafe atau satu penerbangan, dengan satu timer bersama.';

  @override
  String get roomNameTitle => 'Beri nama ruangmu';

  @override
  String get roomNameHint => 'mis. Ruang baca';

  @override
  String get roomPresetReading => 'Ruang baca';

  @override
  String get roomPresetExam => 'Persiapan ujian';

  @override
  String get roomPresetCode => 'Pemrograman';

  @override
  String get roomPresetLanguage => 'Latihan bahasa';

  @override
  String get roomPresetQuiet => 'Belajar tenang';

  @override
  String get roomCreate => 'Buka ruang';

  @override
  String get friendsTitle => 'Teman';

  @override
  String get friendsEmpty =>
      'Belum ada teman. Tambahkan seseorang dengan kode temannya.';

  @override
  String get addFriend => 'Tambah teman';

  @override
  String get myFriendCode => 'Kode temanmu';

  @override
  String get myFriendCodeBody =>
      'Kirim kode ini ke teman agar ia bisa menambahkanmu.';

  @override
  String get friendCodeHint => 'Kode temanmu';

  @override
  String friendAdded(String name) {
    return '$name sekarang temanmu 🎉';
  }

  @override
  String get friendNotFound =>
      'Kode tidak valid, atau orang ini sudah ada di daftarmu.';

  @override
  String get friendOnline => 'Online';

  @override
  String get friendOffline => 'Offline';

  @override
  String friendInRoom(String room) {
    return 'Sedang belajar · $room';
  }

  @override
  String get removeFriend => 'Hapus teman';

  @override
  String get poke => 'Colek';

  @override
  String get sendCoffee => 'Kirim kopi';

  @override
  String pokeSent(String name) {
    return 'Kamu mencolek $name 👉';
  }

  @override
  String pokeWait(String name) {
    return 'Tunggu sebentar, kamu baru saja mencolek $name.';
  }

  @override
  String coffeeSent(String name) {
    return 'Kopi terkirim ke $name ☕';
  }

  @override
  String eventPoke(String name) {
    return '$name mencolekmu 👉';
  }

  @override
  String eventCoffee(String name) {
    return '$name mengirimimu kopi ☕';
  }

  @override
  String eventJoinedRoom(String name, String room) {
    return '$name masuk ke \"$room\"';
  }

  @override
  String eventFriendAdded(String name) {
    return 'Kamu dan $name sekarang berteman';
  }

  @override
  String eventMyPoke(String name) {
    return 'Kamu mencolek $name';
  }

  @override
  String eventMyCoffee(String name) {
    return 'Kamu mengirim kopi ke $name';
  }

  @override
  String get activityTitle => 'Aktivitas';

  @override
  String get activityEmpty =>
      'Belum ada apa-apa. Bagaimana kalau mencolek teman?';

  @override
  String get pokeBack => 'Colek balik';

  @override
  String get justNow => 'baru saja';

  @override
  String minutesAgo(int minutes) {
    return '$minutes mnt lalu';
  }

  @override
  String hoursAgo(int hours) {
    return '$hours jam lalu';
  }

  @override
  String get roomSoundOn => 'Nyalakan suasana';

  @override
  String get roomSoundOff => 'Matikan suasana';

  @override
  String seatsSummary(int count) {
    return '$count sedang belajar';
  }

  @override
  String get colorTheme => 'Tema warna';

  @override
  String get paletteSage => 'Sage';

  @override
  String get paletteLavender => 'Lavender';

  @override
  String get paletteOcean => 'Samudra';

  @override
  String get paletteRose => 'Mawar';

  @override
  String get paletteAmber => 'Amber';

  @override
  String get myCharacter => 'Karakterku';

  @override
  String get editCharacter => 'Ubah karaktermu';

  @override
  String get editCharacterBody =>
      'Pilih rambut, baju, dan aksesori; begini penampilanmu di kafe dan di pesawat.';

  @override
  String get characterRandom => 'Kejutkan aku';

  @override
  String get tabSkin => 'Kulit';

  @override
  String get tabHair => 'Rambut';

  @override
  String get tabClothes => 'Pakaian';

  @override
  String get tabAccessories => 'Aksesori';

  @override
  String get skinTone => 'Warna kulit';

  @override
  String get hairStyle => 'Gaya rambut';

  @override
  String get hairColor => 'Warna rambut';

  @override
  String get topColor => 'Atasan';

  @override
  String get legsColor => 'Celana';

  @override
  String get headItem => 'Di kepala';

  @override
  String get faceItem => 'Di wajah';

  @override
  String get accessoryColor => 'Warna aksesori';

  @override
  String get optionNone => 'Tidak ada';

  @override
  String get hairShort => 'Pendek';

  @override
  String get hairLong => 'Panjang';

  @override
  String get hairBun => 'Cepol';

  @override
  String get hairCurly => 'Keriting';

  @override
  String get hairBob => 'Bob';

  @override
  String get hairPonytail => 'Kuncir kuda';

  @override
  String get hairNone => 'Botak';

  @override
  String get itemCap => 'Topi';

  @override
  String get itemBeanie => 'Kupluk';

  @override
  String get itemHeadphones => 'Headphone';

  @override
  String get itemBow => 'Pita';

  @override
  String get itemGlasses => 'Kacamata';

  @override
  String get itemSunglasses => 'Kacamata hitam';

  @override
  String get itemBeard => 'Janggut';

  @override
  String get focusSoundTitle => 'Suara fokus';

  @override
  String get focusSoundWorld => 'Suara dunia';

  @override
  String get soundOff => 'Mati';

  @override
  String get soundNature => 'Alam dan derau';

  @override
  String get soundMusic => 'Musik';

  @override
  String get soundRain => 'Hujan';

  @override
  String get soundForest => 'Hutan';

  @override
  String get soundOcean => 'Ombak laut';

  @override
  String get soundFire => 'Perapian';

  @override
  String get soundSpace => 'Luar angkasa';

  @override
  String get soundBrown => 'Derau cokelat';

  @override
  String get soundCafe => 'Kafe';

  @override
  String get soundCabin => 'Kabin pesawat';

  @override
  String get soundPiano => 'Piano tenang';

  @override
  String get soundPad => 'Ambient';

  @override
  String get showWorld => 'Lihat duniaku';

  @override
  String get backToFocus => 'Kembali fokus';

  @override
  String get settingsFocusMode => 'Mode fokus';

  @override
  String get focusFullscreen => 'Fokus layar penuh';

  @override
  String get focusFullscreenBody =>
      'Sesi terbuka layar penuh dengan timer dan yang sedang tumbuh';

  @override
  String get strictMode => 'Mode ketat';

  @override
  String get strictModeBody =>
      'Keluar dari aplikasi saat fokus akan mengakhiri sesi';

  @override
  String get strictGrace => 'Waktu yang diizinkan di luar aplikasi';

  @override
  String strictGraceValue(int seconds) {
    return '$seconds dtk';
  }

  @override
  String get strictFailedTitle => 'Sesi berakhir';

  @override
  String get strictFailedBody =>
      'Kamu keluar dari aplikasi dalam mode ketat, jadi sesi ini tidak dihitung. Kreasi terbarumu sedikit rusak.';

  @override
  String get strictNotifTitle => 'Kembali ke Focus: Study Mate!';

  @override
  String strictNotifBody(int seconds) {
    return 'Mode ketat aktif: kembali dalam $seconds detik atau sesi berakhir.';
  }

  @override
  String get strictLocked =>
      'Keluar dari aplikasi dinonaktifkan sampai sesi berakhir.';

  @override
  String get inviteFriend => 'Undang teman';

  @override
  String inviteMessage(String code) {
    return 'Ayo fokus bareng di Focus: Study Mate! Tambahkan aku dengan kode: $code';
  }

  @override
  String get messageFriend => 'Pesan';

  @override
  String get chatHint => 'Tulis pesan…';

  @override
  String get chatSend => 'Kirim';

  @override
  String chatEmpty(String name) {
    return 'Sapa $name 👋';
  }

  @override
  String eventMessage(String name) {
    return '$name mengirimimu pesan 💬';
  }

  @override
  String get quick1 => 'Ayo belajar! 📚';

  @override
  String get quick2 => 'Lagi ngerjain apa?';

  @override
  String get quick3 => 'Istirahat? ☕';

  @override
  String get quick4 => 'Kamu pasti bisa! 💪';

  @override
  String get reply1 => 'Siap, aku ikut! 📚';

  @override
  String get reply2 => 'Lagi matematika, hampir selesai.';

  @override
  String get reply3 => 'Makasih, kamu juga! 💪';

  @override
  String get reply4 => 'Habis sesi ini ngopi? ☕';

  @override
  String get parachuteBye => 'Sampai jumpa di darat! 🪂';

  @override
  String get parachuteCost =>
      'Fokus terhenti: kreasi terbarumu sedikit rusak 🥀';

  @override
  String get visitWorld => 'Kunjungi dunianya';

  @override
  String get leaveHeart => 'Tinggalkan hati';

  @override
  String get heartSent => 'Hati terkirim! ❤️';

  @override
  String get leaderboard => 'Peringkat';

  @override
  String get rankWeek => 'Minggu ini';

  @override
  String get rankMonth => 'Bulan ini';

  @override
  String get rankAll => 'Sepanjang waktu';

  @override
  String playerLevel(int level) {
    return 'Level $level';
  }

  @override
  String levelToNext(int minutes) {
    return '$minutes mnt lagi ke level berikutnya';
  }

  @override
  String get rankYou => 'Kamu';

  @override
  String rankPlace(int place) {
    return 'Kamu di peringkat $place';
  }

  @override
  String rankBehind(int minutes, String name) {
    return '$minutes mnt lagi untuk menyalip $name';
  }

  @override
  String get rankLeading => 'Kamu memimpin! Pertahankan 🏆';

  @override
  String get weeklyChampion => 'Kamu juara minggu lalu! 🏆';

  @override
  String weeklyPodium(int place) {
    return 'Minggu lalu kamu peringkat $place! 🎉';
  }

  @override
  String get weeklyRecap => 'Minggu baru dimulai';

  @override
  String weeklyMinutes(int minutes) {
    return 'Minggu lalu kamu fokus $minutes mnt.';
  }

  @override
  String weeklyPrize(int coins) {
    return '+$coins 🪙 hadiah';
  }

  @override
  String get weeklyGo => 'Tunjukkan lagi minggu ini 💪';

  @override
  String get weeklyNice => 'Mantap!';

  @override
  String overtaken(String name) {
    return '$name menyalipmu! Mulai fokus untuk merebutnya kembali 🔥';
  }

  @override
  String heldNotices(int count) {
    return '$count notifikasi masuk saat kamu fokus';
  }

  @override
  String get seeAll => 'Lihat';

  @override
  String get greetingLondon => 'Hello';

  @override
  String get factLondon =>
      'Big Ben sebenarnya adalah nama lonceng besar di dalam menara jam.';

  @override
  String get greetingMoscow => 'Privet';

  @override
  String get factMoscow =>
      'Katedral Santo Basil punya sembilan kapel, masing-masing dengan kubahnya sendiri.';

  @override
  String get greetingDubai => 'Marhaba';

  @override
  String get factDubai =>
      'Burj Khalifa adalah gedung tertinggi di dunia, setinggi 828 meter.';

  @override
  String get greetingAgra => 'Namaste';

  @override
  String get factAgra =>
      'Marmer putih Taj Mahal seolah berubah warna dari fajar hingga senja.';

  @override
  String get greetingBeijing => 'Nǐ hǎo';

  @override
  String get factBeijing => 'Kuil Surga dibangun tanpa satu paku pun.';

  @override
  String get greetingCapeTown => 'Howzit';

  @override
  String get factCapeTown =>
      'Table Mountain adalah salah satu gunung tertua di Bumi.';

  @override
  String get greetingAntarctica => 'Brrr!';

  @override
  String get factAntarctica =>
      'Antarktika menyimpan sekitar 70% air tawar di Bumi.';

  @override
  String get greetingMachuPicchu => 'Hola';

  @override
  String get factMachuPicchu =>
      'Machu Picchu dibangun bangsa Inka tanpa menggunakan semen perekat.';

  @override
  String get greetingMexico => '¡Hola!';

  @override
  String get factMexico =>
      'Saat ekuinoks, ular bayangan meluncur di tangga Chichén Itzá.';

  @override
  String get greetingSanFrancisco => 'Hey there';

  @override
  String get factSanFrancisco =>
      'Jembatan Golden Gate dicat dengan warna bernama International Orange.';

  @override
  String get stampAntarctica => 'Antarktika';

  @override
  String get stampAntarcticaHow => 'Belajarlah di Antarktika.';

  @override
  String friendFocusing(int minutes) {
    return 'Sedang fokus · $minutes mnt hari ini';
  }

  @override
  String friendOnlineToday(int minutes) {
    return 'Online · $minutes mnt hari ini';
  }

  @override
  String get socialSignInTitle => 'Belajar bersama teman';

  @override
  String get socialSignInBody =>
      'Masuk untuk menambah teman, mencolek mereka, dan melihat siapa yang sedang fokus. Bagian lain aplikasi berfungsi tanpa akun.';

  @override
  String get signInWithApple => 'Masuk dengan Apple';

  @override
  String get signInFailed => 'Gagal masuk. Coba lagi.';

  @override
  String get nicknameTitle => 'Bagaimana teman melihatmu?';

  @override
  String get nicknameHint => 'Nama panggilan';

  @override
  String get nicknameSave => 'Simpan';

  @override
  String get accountMenu => 'Akun';

  @override
  String get signOut => 'Keluar';

  @override
  String get deleteAccount => 'Hapus akun';

  @override
  String get deleteAccountBody =>
      'Akunmu, daftar teman, dan semua yang kamu kirim akan dihapus permanen. Taman dan statistikmu tetap ada di ponsel ini.';

  @override
  String get deleteAccountDone => 'Akunmu telah dihapus.';

  @override
  String get actionFailed => 'Terjadi kesalahan. Coba lagi.';

  @override
  String get blockFriend => 'Blokir';

  @override
  String get blockFriendBody =>
      'Dia akan dihapus dan tidak bisa menambahkanmu atau mengirim apa pun lagi.';

  @override
  String get reportFriend => 'Laporkan';

  @override
  String get reportSent => 'Terima kasih, kami akan memeriksanya.';

  @override
  String get renovate => 'Atur';

  @override
  String get renovatePick => 'Ketuk sesuatu untuk memindahkannya';

  @override
  String renovatePlace(String name) {
    return 'Sekarang ketuk tempat baru untuk $name';
  }

  @override
  String get renovateCantGo => 'Itu tidak bisa ditaruh di sana';

  @override
  String get renovateUnlockFirst => 'Buka dulu';

  @override
  String get renovateDone => 'Selesai';

  @override
  String get renovateReset => 'Atur ulang';

  @override
  String get deskLaptop => 'Laptop';

  @override
  String get deskNotebook => 'Buku catatan';

  @override
  String get deskTablet => 'Tablet';

  @override
  String get deskBook => 'Buku';

  @override
  String get pickSeat => 'Ketuk kursi kosong untuk duduk';

  @override
  String get greetingMecca => 'Assalamualaikum';

  @override
  String get factMecca =>
      'Setiap tahun jutaan jemaah bertawaf mengelilingi Kakbah di jantung Masjidilharam.';

  @override
  String get charDone => 'Selesai';

  @override
  String get charCancel => 'Batal';

  @override
  String get customColor => 'Warna lain';

  @override
  String get outfitStyle => 'Gaya';

  @override
  String get hairSpiky => 'Jabrik';

  @override
  String get hairBraids => 'Kepang';

  @override
  String get hairAfro => 'Afro';

  @override
  String get hairMohawk => 'Mohawk';

  @override
  String get hairWavy => 'Bergelombang';

  @override
  String get itemBeret => 'Baret';

  @override
  String get itemBandana => 'Bandana';

  @override
  String get itemFlower => 'Bunga';

  @override
  String get itemCrown => 'Mahkota';

  @override
  String get itemRoundGlasses => 'Kacamata bulat';

  @override
  String get itemMustache => 'Kumis';

  @override
  String get itemEarrings => 'Anting';

  @override
  String get itemFreckles => 'Bintik';

  @override
  String get outfitHoodie => 'Hoodie';

  @override
  String get outfitCollar => 'Kemeja';

  @override
  String get outfitJacket => 'Jaket';

  @override
  String get outfitTie => 'Dasi';

  @override
  String get outfitScarf => 'Syal';

  @override
  String get townBuild => 'Bangun';

  @override
  String get townHintPick => 'Pilih sesuatu, lalu ketuk kotak';

  @override
  String townHintPlace(Object name) {
    return 'Ketuk tempat $name';
  }

  @override
  String get townHintPaint =>
      'Ketuk kotak untuk mengecat, sekali lagi untuk hapus';

  @override
  String get townHintSelected =>
      'Putar, hapus, atau ketuk kotak baru untuk memindah';

  @override
  String get townTabBuildings => 'Bangunan';

  @override
  String get townTabDecor => 'Alam';

  @override
  String get townTabGround => 'Tanah';

  @override
  String get townRoad => 'Jalan';

  @override
  String get townWater => 'Kolam';

  @override
  String get townErase => 'Hapus';

  @override
  String get townTurn => 'Putar';

  @override
  String get townRemove => 'Singkirkan';

  @override
  String get townOnMap => 'Di peta';

  @override
  String get townToPlace => 'Taruh';

  @override
  String openWithCoins(Object coins) {
    return 'Pilih untuk membuka: $coins koin';
  }

  @override
  String get decorTree => 'Pohon';

  @override
  String get decorPine => 'Pinus';

  @override
  String get decorFlowers => 'Bunga';

  @override
  String get decorFence => 'Pagar';

  @override
  String get decorRock => 'Batu';

  @override
  String get decorKennel => 'Kandang';

  @override
  String get decorDock => 'Dermaga';

  @override
  String get editWorld => 'Ubah duniaku';

  @override
  String get openRoom => 'Buka ruang';

  @override
  String get openRoomBody => 'Fokus bersamaan dengan teman';

  @override
  String get liveNow => 'Sekarang';

  @override
  String get openRooms => 'Ruang terbuka';

  @override
  String get noOpenRooms => 'Belum ada ruang terbuka. Buka meja pertama!';

  @override
  String get sitNext => 'Duduk bersama';

  @override
  String roomPeople(Object count) {
    return '$count orang';
  }

  @override
  String get inviteEmptyTitle => 'Lebih seru bersama';

  @override
  String get inviteEmptyBody => 'Undang teman dan belajar di meja yang sama.';

  @override
  String get weeklyGoalTitle => 'Target mingguan grup';

  @override
  String weeklyGoalBody(Object done, Object goal) {
    return '$done / $goal jam bersama';
  }

  @override
  String weeklyGoalDone(Object coins) {
    return 'Target tercapai! +$coins 🪙';
  }

  @override
  String get shareRoom => 'Bagikan';

  @override
  String shareRoomMessage(Object code) {
    return 'Ayo ke mejaku di Focus: Study Mate! Kode undangan: $code';
  }

  @override
  String togetherBonus(Object coins) {
    return '+$coins 🪙 bonus bersama';
  }

  @override
  String get togetherBonusHint => 'Sesi bersama teman memberi +25% koin';

  @override
  String jointStreak(Object count) {
    return 'Beruntun $count hari bersama';
  }

  @override
  String get settingsAbout => 'Tentang';

  @override
  String get privacyPolicy => 'Kebijakan privasi';

  @override
  String get adPrivacy => 'Pilihan privasi iklan';

  @override
  String get supportPage => 'Dukungan';

  @override
  String get roomSignInTitle => 'Masuk untuk belajar bersama';

  @override
  String get roomSignInBody =>
      'Masuk untuk belajar di ruangan yang sama dengan temanmu. Atau gabung sebagai tamu hanya dengan nama, tanpa akun.';

  @override
  String get roomNeedsNickname => 'Pilih nama panggilanmu dulu di tab Bersama.';

  @override
  String get signInWithGoogle => 'Masuk dengan Google';

  @override
  String get orGuest => 'atau gabung tanpa akun';

  @override
  String get guestNameHint => 'Namamu di ruangan';

  @override
  String get continueAsGuest => 'Lanjut sebagai tamu';

  @override
  String get faceMood => 'Ekspresi';

  @override
  String get moodSmile => 'Senyum';

  @override
  String get moodGrin => 'Tertawa';

  @override
  String get moodWink => 'Kedip';

  @override
  String get moodSurprised => 'Terkejut';

  @override
  String get moodSleepy => 'Mengantuk';

  @override
  String get moodCalm => 'Tenang';

  @override
  String get widgetPaused => 'Dijeda';

  @override
  String get widgetIdle => 'Siap fokus?';

  @override
  String widgetStreak(int n) {
    return 'Runtutan $n hari';
  }

  @override
  String get watchToUnlock => 'Tonton video untuk membuka';

  @override
  String get adNotReady => 'Video belum siap. Coba lagi sebentar lagi.';

  @override
  String get coinAdTitle => 'Koin gratis';

  @override
  String coinAdBody(int coins) {
    return 'Tonton video singkat dan dapatkan $coins koin. Bisa sekali setiap 3 jam.';
  }

  @override
  String get coinAdWatch => 'Tonton video';

  @override
  String coinAdDone(int coins) {
    return '+$coins koin!';
  }

  @override
  String get nameNotAllowed =>
      'Nama ini tidak diizinkan. Silakan pilih yang lain.';

  @override
  String get termsOfUse => 'Ketentuan penggunaan';

  @override
  String get signInAgree =>
      'Dengan melanjutkan, kamu menyetujui Ketentuan Penggunaan dan Kebijakan Privasi.';

  @override
  String get soundCredits => 'Sumber suara';

  @override
  String get soundCreditsNote =>
      'Rekaman dalam suara fokus, dipotong dan diulang untuk aplikasi. Ketuk untuk membuka sumbernya.';
}
