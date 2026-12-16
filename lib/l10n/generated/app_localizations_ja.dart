// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'Focus: Study Mate';

  @override
  String get tabFocus => '集中';

  @override
  String get tabWorld => 'マイワールド';

  @override
  String get tabStats => '統計';

  @override
  String get tabSettings => '設定';

  @override
  String get phaseFocus => '集中';

  @override
  String get phaseShortBreak => '小休憩';

  @override
  String get phaseLongBreak => '長めの休憩';

  @override
  String get start => 'スタート';

  @override
  String get pause => '一時停止';

  @override
  String get resume => '再開';

  @override
  String get giveUp => 'あきらめる';

  @override
  String get skipBreak => '休憩をスキップ';

  @override
  String pausesLeft(int count) {
    return '残り$count回の一時停止';
  }

  @override
  String get noPausesLeft => '一時停止はもうありません。あなたならできる！';

  @override
  String pausedHint(int minutes) {
    return '一時停止中。$minutes分以内に戻らないと、世界の一番新しいものがしおれます。';
  }

  @override
  String growing(String name) {
    return '育成中：$name';
  }

  @override
  String get giveUpTitle => 'このセッションをやめますか？';

  @override
  String get giveUpBody => '世界の一番新しいものが少ししおれます。セッションを1回終えると元に戻ります。';

  @override
  String get giveUpGraceBody => '始めたばかりなので、何もしおれません。';

  @override
  String get keepGoing => '続ける';

  @override
  String get giveUpConfirm => 'やめる';

  @override
  String get sessionDoneTitle => 'セッション完了！';

  @override
  String rewardMinutes(int minutes) {
    return '+$minutes分 勉強';
  }

  @override
  String rewardCoins(int coins) {
    return '+$coinsコイン';
  }

  @override
  String newLevelUnlocked(String name) {
    return '新しく解放：$name';
  }

  @override
  String get revived => 'しおれたものがすべて元気になりました ✨';

  @override
  String get wiltedTitle => 'いちばん新しい作品が少し傷んだ';

  @override
  String get notWiltedTitle => 'セッション終了';

  @override
  String get pauseTooLongTitle => '一時停止が長すぎました';

  @override
  String get breakDoneTitle => '休憩おわり';

  @override
  String get breakDoneBody => '次の集中セッションの準備はできた？';

  @override
  String get startBreak => '休憩を始める';

  @override
  String get startFocus => '集中を始める';

  @override
  String get ok => 'OK';

  @override
  String get notifFocusTitle => '集中セッション完了 🎉';

  @override
  String get notifFocusBody => 'セッション完了、世界が広がりました。休憩しましょう！';

  @override
  String get notifBreakTitle => '休憩おわり';

  @override
  String get notifBreakBody => '新しいものを育てよう。';

  @override
  String get motivationDone0 => 'よくできました、また一歩前進！ 🌟';

  @override
  String get motivationDone1 => 'あなたの世界がありがとうと言っている 🌍';

  @override
  String get motivationDone2 => '集中しているあなた、素敵です ✨';

  @override
  String get motivationDone3 => '小さなセッション、大きな夢 💪';

  @override
  String get motivationDone4 => '取り組んだこと、それが大切 💛';

  @override
  String get motivationWilt0 => 'あと半分だったよ 💫 もう1セッションどう？';

  @override
  String get motivationWilt1 => '誰にでも休みは必要。準備ができたら戻ってきてね 💛';

  @override
  String get motivationWilt2 => '大丈夫、次のセッションでまた輝くよ 🌸';

  @override
  String get motivationWilt3 => 'もう一度挑戦したことを、明日のあなたが感謝します ✨';

  @override
  String get motivationWilt4 => '小さな一歩も大事。短めのセッションにしてみる？ 🐢';

  @override
  String get chooseThemeTitle => 'ワールドを選ぼう';

  @override
  String get chooseThemeBody => '勉強しながら何を育てたい？いつでも変更できます。';

  @override
  String get continueBtn => '続ける';

  @override
  String coins(int coins) {
    return '$coinsコイン';
  }

  @override
  String themeMinutes(int minutes) {
    return 'このワールドで$minutes分';
  }

  @override
  String get changeTheme => 'ワールドを変更';

  @override
  String get levels => 'レベル';

  @override
  String get myCollection => 'マイコレクション';

  @override
  String get emptyCollection => '集中セッションを終えて、最初の1つを育てよう！';

  @override
  String unlockWithTime(int minutes) {
    return '$minutes分で解放';
  }

  @override
  String buyFor(int price) {
    return '$price 🪙';
  }

  @override
  String get selected => '選択中';

  @override
  String get select => '選択';

  @override
  String get notEnoughCoins => 'コインがまだ足りません。勉強を続けよう！';

  @override
  String unlocked(String name) {
    return '解放：$name';
  }

  @override
  String get statsToday => '今日';

  @override
  String get statsWeek => '今週';

  @override
  String get statsTotal => '合計';

  @override
  String get statsStreak => '連続記録';

  @override
  String get statsLongest => '最高連続記録';

  @override
  String get statsSessions => 'セッション';

  @override
  String minutesShort(int minutes) {
    return '$minutes分';
  }

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日',
    );
    return '$_temp0';
  }

  @override
  String get last7Days => '過去7日間';

  @override
  String get settingsTimer => 'タイマー';

  @override
  String get focusMinutes => '集中時間';

  @override
  String get shortBreakMinutes => '小休憩';

  @override
  String get longBreakMinutes => '長めの休憩';

  @override
  String get longBreakEvery => '長めの休憩までの回数';

  @override
  String sessionsCount(int count) {
    return '$countセッション';
  }

  @override
  String get settingsAppearance => '表示';

  @override
  String get themeSystem => 'システム';

  @override
  String get themeLight => 'ライト';

  @override
  String get themeDark => 'ダーク';

  @override
  String get settingsLanguage => '言語';

  @override
  String get languageSystem => '端末の言語';

  @override
  String get settingsAppliesNext => 'タイマーの変更は次のセッションから適用されます。';

  @override
  String get loading => '読み込み中…';

  @override
  String get errorGeneric => '問題が発生しました。もう一度お試しください。';

  @override
  String semanticTimer(int minutes, int seconds) {
    return '残り$minutes分$seconds秒';
  }

  @override
  String get studyInThisWorld => 'このワールドで勉強';

  @override
  String get currentWorld => '現在地';

  @override
  String get lockedDuringSession => 'セッション中は変更できません。';

  @override
  String get buildThis => 'これを建てる';

  @override
  String get buildingNext => '次に建てるもの';

  @override
  String get underConstruction => '建設中';

  @override
  String builtTimes(int count) {
    return '$count回建設';
  }

  @override
  String get notBuiltYet => 'まだ建っていません。集中セッションで建てよう！';

  @override
  String openedOn(String date) {
    return 'オープン：$date';
  }

  @override
  String minutesOnBuilding(int minutes) {
    return 'これに$minutes分勉強しました';
  }

  @override
  String get wiltedBuilding => '少し傷んでいます。次のセッションで直ります。';

  @override
  String lockedNeeds(int minutes, int price) {
    return '$minutes分経過、または$priceコインで解放';
  }

  @override
  String get reduceMotion => '動きを減らす';

  @override
  String get reduceMotionBody => 'ワールドのアニメーションをオフにします';

  @override
  String worldSceneLabel(String name, int built, int total) {
    return '$name：$total個中$built個獲得';
  }

  @override
  String get tapThemeToChange => 'タップしてワールドを変更';

  @override
  String get ambientSound => '環境音';

  @override
  String get ambientSoundBody => '宇宙の静かなうなり、海の中の泡と水の音';

  @override
  String themeRetired(String name, String next) {
    return '「$name」ワールドは終了しました。$nextに移動しました。コインと時間はそのままです。';
  }

  @override
  String get panelExpand => 'パネルを広げる';

  @override
  String get panelCollapse => 'パネルを縮める';

  @override
  String get realSeasons => '本物の季節';

  @override
  String get realSeasonsBody => '果樹園がカレンダーの季節に合わせて変わります';

  @override
  String plantedOn(String date) {
    return '植えた日：$date';
  }

  @override
  String treesOf(int count) {
    return 'この果物の木が$count本';
  }

  @override
  String get zoneOpened => '新しいエリアが開きました！';

  @override
  String get greetingIstanbul => 'Merhaba';

  @override
  String get factIstanbul => 'イスタンブールは2つの大陸にまたがる唯一の大都市です。';

  @override
  String get greetingParis => 'Bonjour';

  @override
  String get factParis => 'エッフェル塔は夏の暑さで約15cm伸びます。';

  @override
  String get greetingRome => 'Ciao';

  @override
  String get factRome => 'トレヴィの泉には毎日数千ユーロ分のコインが投げ入れられます。';

  @override
  String get greetingTokyo => 'こんにちは';

  @override
  String get factTokyo => '東京は世界でいちばん人口の多い都市圏です。';

  @override
  String get greetingCairo => 'Marhaba';

  @override
  String get factCairo => 'ギザのピラミッドは今も残る唯一の古代世界の七不思議です。';

  @override
  String get greetingNewYork => 'Hello';

  @override
  String get factNewYork => 'ニューヨークでは800以上の言語が話されています。';

  @override
  String get greetingRio => 'Olá';

  @override
  String get factRio => 'コルコバードのキリスト像は1931年に完成しました。';

  @override
  String get greetingSydney => 'G\'day';

  @override
  String get factSydney => 'オペラハウスの屋根は100万枚以上のタイルで覆われています。';

  @override
  String get passport => 'パスポート';

  @override
  String get passportHint => 'セッションごとに都市へ飛び、スタンプが増えます。';

  @override
  String localTime(String time) {
    return '現地時間 $time';
  }

  @override
  String visitedOn(String date) {
    return '訪問日：$date';
  }

  @override
  String minutesInCity(int minutes) {
    return 'ここで$minutes分勉強しました';
  }

  @override
  String get notVisitedYet => 'まだ訪れていません';

  @override
  String get backToMap => '地図に戻る';

  @override
  String flyingTo(String name) {
    return '$nameへ飛行中';
  }

  @override
  String get mapPacific => '太平洋';

  @override
  String get mapAtlantic => '大西洋';

  @override
  String get mapIndian => 'インド洋';

  @override
  String get mapArctic => '北極海';

  @override
  String get mapSouthern => '南極海';

  @override
  String get mapNorthAmerica => '北アメリカ';

  @override
  String get mapSouthAmerica => '南アメリカ';

  @override
  String get mapEurope => 'ヨーロッパ';

  @override
  String get mapAfrica => 'アフリカ';

  @override
  String get mapAsia => 'アジア';

  @override
  String get mapOceania => 'オセアニア';

  @override
  String get mapAntarctica => '南極';

  @override
  String get passportCityStamps => '都市スタンプ';

  @override
  String get passportSpecialStamps => '特別スタンプ';

  @override
  String get passportSpecialHint => '旅の仕方で手に入ります。タップして条件を見よう。';

  @override
  String get stampLocked => '未獲得';

  @override
  String stampEarnedOn(String date) {
    return '$dateに獲得';
  }

  @override
  String newSpecialStamp(String name) {
    return '新しい特別スタンプ：$name';
  }

  @override
  String get statFlights => 'フライト';

  @override
  String get statDistance => '距離';

  @override
  String get statCities => '都市';

  @override
  String get statContinents => '大陸';

  @override
  String kmShort(String km) {
    return '$km km';
  }

  @override
  String get stampFirstFlight => '初フライト';

  @override
  String get stampFirstFlightHow => '初めて新しい都市へ飛ぶ。';

  @override
  String get stampEurope => 'ヨーロッパ';

  @override
  String get stampEuropeHow => 'ヨーロッパの都市で勉強する。';

  @override
  String get stampAsia => 'アジア';

  @override
  String get stampAsiaHow => 'アジアの都市で勉強する。';

  @override
  String get stampAfrica => 'アフリカ';

  @override
  String get stampAfricaHow => 'アフリカの都市で勉強する。';

  @override
  String get stampNorthAmerica => '北アメリカ';

  @override
  String get stampNorthAmericaHow => '北アメリカの都市で勉強する。';

  @override
  String get stampSouthAmerica => '南アメリカ';

  @override
  String get stampSouthAmericaHow => '南アメリカの都市で勉強する。';

  @override
  String get stampOceania => 'オセアニア';

  @override
  String get stampOceaniaHow => 'オセアニアの都市で勉強する。';

  @override
  String get stampEquator => '赤道越え';

  @override
  String get stampEquatorHow => '北半球と南半球をまたいで飛ぶ。';

  @override
  String get stampLongHaul => '長距離便';

  @override
  String get stampLongHaulHow => '1回で8,000km以上飛ぶ。';

  @override
  String get stampNightLanding => '夜間着陸';

  @override
  String get stampNightLandingHow => '現地が夜の都市に着陸する。';

  @override
  String get stampHomecoming => '帰国';

  @override
  String get stampHomecomingHow => '旅のあとにイスタンブールへ戻る。';

  @override
  String get stampExplorer => '探検家';

  @override
  String get stampExplorerHow => '合計10,000km飛ぶ。';

  @override
  String get stampAroundTheWorld => '世界一周';

  @override
  String get stampAroundTheWorldHow => '合計40,075km、赤道一周分を飛ぶ。';

  @override
  String get stampFrequentFlyer => '常連客';

  @override
  String get stampFrequentFlyerHow => '10回フライトする。';

  @override
  String get stampGoldFlyer => 'ゴールド会員';

  @override
  String get stampGoldFlyerHow => '25回フライトする。';

  @override
  String get stampWorldTour => 'ワールドツアー達成';

  @override
  String get stampWorldTourHow => 'ツアーのすべての都市を訪れる。';

  @override
  String get tabTogether => 'いっしょに';

  @override
  String get togetherTitle => 'いっしょに勉強';

  @override
  String get togetherSubtitle => '友だちと同じ時間に集中しよう。ルームは招待コードでのみ開きます。';

  @override
  String get cafeCardTitle => 'カフェで勉強';

  @override
  String get cafeCardBody => '集中・休憩・ラウンド数を自分で設定';

  @override
  String get roomRounds => 'ラウンド';

  @override
  String get flightCardTitle => 'いっしょに飛ぶ';

  @override
  String get flightCardBody => 'ルートを選んで一緒に飛ぼう';

  @override
  String get joinWithCode => '招待コードで参加';

  @override
  String get codeHint => '例：K7P2QM';

  @override
  String get join => '参加';

  @override
  String get codeNotFound => 'そのコードの開いているルームがないか、満員です。';

  @override
  String get demoNote => 'プレビュー：今は他の参加者はサンプルの友だちです。本物のルームはアカウント機能とともに登場します。';

  @override
  String get myTable => 'マイテーブル';

  @override
  String get inviteCode => '招待コード';

  @override
  String get codeCopied => 'コードをコピーしました';

  @override
  String get startTogether => '全員準備OK、スタート';

  @override
  String get waitingHost => 'ホストの開始を待っています…';

  @override
  String get roomFocus => '集中';

  @override
  String get roomBreak => '休憩';

  @override
  String get roomLayover => '乗り継ぎ';

  @override
  String get roomLeave => '退出';

  @override
  String get roomLeaveTitle => 'ルームを出ますか？';

  @override
  String get roomLeaveBody => '他の人は続けます。しおれるのはあなたの最新の植物だけです。';

  @override
  String get flightLeaveTitle => 'パラシュートで降りますか？';

  @override
  String get flightLeaveBody => '飛行機は飛び続けます。しおれるのはあなたの最新の植物だけです。';

  @override
  String get stay => '残る';

  @override
  String get roomDoneTitle => 'みんなでやり遂げました！';

  @override
  String roomDoneBody(Object minutes, Object coins) {
    return '集中$minutes分、$coinsコイン獲得。';
  }

  @override
  String landedIn(Object city) {
    return '$cityに着陸！ 🛬';
  }

  @override
  String seatsLeft(Object count) {
    return '残り$count席';
  }

  @override
  String get planFrom => '出発';

  @override
  String get planTo => '到着';

  @override
  String planSummary(Object km, Object minutes) {
    return '$km km・集中$minutes分';
  }

  @override
  String planLegs(Object count) {
    return '$count区間、間に10分の乗り継ぎ';
  }

  @override
  String get createFlight => 'フライトを作成';

  @override
  String get openTable => 'テーブルを開く';

  @override
  String get memberLeft => '退出';

  @override
  String get you => 'あなた';

  @override
  String get passportGroupStamps => 'グループフライトのスタンプ';

  @override
  String get passportGroupHint => '友だちと着陸した都市がパスポートに押されます。';

  @override
  String newCityStamp(Object city) {
    return '$cityがパスポートに押されました！';
  }

  @override
  String get statsCalendar => '過去12週間';

  @override
  String get statsHours => 'どの時間帯？';

  @override
  String get statsBestDay => 'ベストな日';

  @override
  String get statsAverage => '1日の平均';

  @override
  String get statsLess => '少';

  @override
  String get statsMore => '多';

  @override
  String get statsEmptyTitle => 'まだ統計がありません';

  @override
  String get statsEmptyBody => '最初の集中セッションを終えると、連続記録やグラフ、カレンダーがここに表示されます。';

  @override
  String statsStreakHint(int count) {
    return '最長連続記録：$count日';
  }

  @override
  String get statsKeepGoing => '今日1セッションで連続記録が続きます！';

  @override
  String get statsStreakToday => '今日も勉強しました、記録継続中';

  @override
  String statsDayValue(String day, int minutes) {
    return '$day：$minutes分';
  }

  @override
  String statsHourValue(int hour, int minutes) {
    return '$hour:00・$minutes分';
  }

  @override
  String get introSkip => 'スキップ';

  @override
  String get introNext => '次へ';

  @override
  String get introStart => 'はじめよう';

  @override
  String get intro1Title => '集中すると、ワールドが育つ';

  @override
  String get intro1Body => '集中セッションのたびに、木や動物、建物、都市がワールドに加わります。';

  @override
  String get intro2Title => 'やさしいひと押し';

  @override
  String get intro2Body => '途中でやめても、しおれるのは最新の植物だけ。次のセッションを終えればまた元気になります。';

  @override
  String get intro3Title => 'いっしょに勉強';

  @override
  String get intro3Body => 'カフェのテーブルや飛行機で、友だちと1つのタイマーで集中しよう。';

  @override
  String get roomNameTitle => 'ルームに名前をつける';

  @override
  String get roomNameHint => '例：読書ルーム';

  @override
  String get roomPresetReading => '読書ルーム';

  @override
  String get roomPresetExam => '試験対策';

  @override
  String get roomPresetCode => 'プログラミング';

  @override
  String get roomPresetLanguage => '語学練習';

  @override
  String get roomPresetQuiet => '静かに勉強';

  @override
  String get roomCreate => 'ルームを開く';

  @override
  String get friendsTitle => '友だち';

  @override
  String get friendsEmpty => 'まだ友だちがいません。フレンドコードで追加しよう。';

  @override
  String get addFriend => '友だちを追加';

  @override
  String get myFriendCode => 'あなたのフレンドコード';

  @override
  String get myFriendCodeBody => 'このコードを友だちに送ると、あなたを追加できます。';

  @override
  String get friendCodeHint => '友だちのコード';

  @override
  String friendAdded(String name) {
    return '$nameと友だちになりました 🎉';
  }

  @override
  String get friendNotFound => 'コードが無効か、すでにリストにいる人です。';

  @override
  String get friendOnline => 'オンライン';

  @override
  String get friendOffline => 'オフライン';

  @override
  String friendInRoom(String room) {
    return '勉強中・$room';
  }

  @override
  String get removeFriend => '友だちを削除';

  @override
  String get poke => 'つつく';

  @override
  String get sendCoffee => 'コーヒーを送る';

  @override
  String pokeSent(String name) {
    return '$nameをつつきました 👉';
  }

  @override
  String pokeWait(String name) {
    return '少し待ってね、$nameをつついたばかりです。';
  }

  @override
  String coffeeSent(String name) {
    return '$nameにコーヒーを送りました ☕';
  }

  @override
  String eventPoke(String name) {
    return '$nameがあなたをつつきました 👉';
  }

  @override
  String eventCoffee(String name) {
    return '$nameがコーヒーを送ってくれました ☕';
  }

  @override
  String eventJoinedRoom(String name, String room) {
    return '$nameが「$room」に入りました';
  }

  @override
  String eventFriendAdded(String name) {
    return '$nameと友だちになりました';
  }

  @override
  String eventMyPoke(String name) {
    return '$nameをつつきました';
  }

  @override
  String eventMyCoffee(String name) {
    return '$nameにコーヒーを送りました';
  }

  @override
  String get activityTitle => 'アクティビティ';

  @override
  String get activityEmpty => 'まだ何もありません。友だちをつついてみては？';

  @override
  String get pokeBack => 'つつき返す';

  @override
  String get justNow => 'たった今';

  @override
  String minutesAgo(int minutes) {
    return '$minutes分前';
  }

  @override
  String hoursAgo(int hours) {
    return '$hours時間前';
  }

  @override
  String get roomSoundOn => '環境音をオン';

  @override
  String get roomSoundOff => '環境音をオフ';

  @override
  String seatsSummary(int count) {
    return '$count人が勉強中';
  }

  @override
  String get colorTheme => 'カラーテーマ';

  @override
  String get paletteSage => 'セージ';

  @override
  String get paletteLavender => 'ラベンダー';

  @override
  String get paletteOcean => 'オーシャン';

  @override
  String get paletteRose => 'ローズ';

  @override
  String get paletteAmber => 'アンバー';

  @override
  String get myCharacter => 'マイキャラクター';

  @override
  String get editCharacter => 'キャラクターを編集';

  @override
  String get editCharacterBody => '髪、服、アクセサリーを選ぼう。カフェや飛行機でこの姿になります。';

  @override
  String get characterRandom => 'おまかせ';

  @override
  String get tabSkin => '肌';

  @override
  String get tabHair => '髪';

  @override
  String get tabClothes => '服';

  @override
  String get tabAccessories => 'アクセサリー';

  @override
  String get skinTone => '肌の色';

  @override
  String get hairStyle => '髪型';

  @override
  String get hairColor => '髪の色';

  @override
  String get topColor => 'トップス';

  @override
  String get legsColor => 'パンツ';

  @override
  String get headItem => '頭';

  @override
  String get faceItem => '顔';

  @override
  String get accessoryColor => 'アクセサリーの色';

  @override
  String get optionNone => 'なし';

  @override
  String get hairShort => 'ショート';

  @override
  String get hairLong => 'ロング';

  @override
  String get hairBun => 'お団子';

  @override
  String get hairCurly => 'カーリー';

  @override
  String get hairBob => 'ボブ';

  @override
  String get hairPonytail => 'ポニーテール';

  @override
  String get hairNone => 'スキンヘッド';

  @override
  String get itemCap => 'キャップ';

  @override
  String get itemBeanie => 'ニット帽';

  @override
  String get itemHeadphones => 'ヘッドホン';

  @override
  String get itemBow => 'リボン';

  @override
  String get itemGlasses => 'メガネ';

  @override
  String get itemSunglasses => 'サングラス';

  @override
  String get itemBeard => 'ひげ';

  @override
  String get focusSoundTitle => '集中サウンド';

  @override
  String get focusSoundWorld => 'ワールドの音';

  @override
  String get soundOff => 'オフ';

  @override
  String get soundNature => '自然とノイズ';

  @override
  String get soundMusic => '音楽';

  @override
  String get soundRain => '雨';

  @override
  String get soundForest => '森';

  @override
  String get soundOcean => '波の音';

  @override
  String get soundFire => '暖炉';

  @override
  String get soundSpace => '宇宙';

  @override
  String get soundBrown => 'ブラウンノイズ';

  @override
  String get soundCafe => 'カフェ';

  @override
  String get soundCabin => '機内';

  @override
  String get soundPiano => '静かなピアノ';

  @override
  String get soundPad => 'アンビエント';

  @override
  String get showWorld => 'ワールドを見る';

  @override
  String get backToFocus => '集中に戻る';

  @override
  String get settingsFocusMode => '集中モード';

  @override
  String get focusFullscreen => '全画面で集中';

  @override
  String get focusFullscreenBody => 'タイマーと育てているものを全画面で表示します';

  @override
  String get strictMode => 'ストリクトモード';

  @override
  String get strictModeBody => '集中中にアプリを離れるとセッションが終了します';

  @override
  String get strictGrace => 'アプリ外で許される時間';

  @override
  String strictGraceValue(int seconds) {
    return '$seconds秒';
  }

  @override
  String get strictFailedTitle => 'セッション終了';

  @override
  String get strictFailedBody =>
      'ストリクトモード中にアプリを離れたため、このセッションはカウントされませんでした。いちばん新しい作品が少し傷みました。';

  @override
  String get strictNotifTitle => 'Focus: Study Mateに戻ろう！';

  @override
  String strictNotifBody(int seconds) {
    return 'ストリクトモード中：$seconds秒以内に戻らないとセッションが終了します。';
  }

  @override
  String get strictLocked => 'セッションが終わるまでアプリを離れられません。';

  @override
  String get inviteFriend => '友だちを招待';

  @override
  String inviteMessage(String code) {
    return 'Focus: Study Mateで一緒に集中しよう！フレンドコードで追加してね: $code';
  }

  @override
  String get messageFriend => 'メッセージ';

  @override
  String get chatHint => 'メッセージを入力…';

  @override
  String get chatSend => '送信';

  @override
  String chatEmpty(String name) {
    return '$nameさんにあいさつしよう 👋';
  }

  @override
  String eventMessage(String name) {
    return '$nameさんからメッセージ 💬';
  }

  @override
  String get quick1 => '勉強しよう！📚';

  @override
  String get quick2 => '何やってるの？';

  @override
  String get quick3 => '休憩する？☕';

  @override
  String get quick4 => 'がんばって！💪';

  @override
  String get reply1 => 'いいよ、やろう！📚';

  @override
  String get reply2 => '今は数学、もうすぐ終わる。';

  @override
  String get reply3 => 'ありがとう、そっちもね！💪';

  @override
  String get reply4 => 'このセッションの後にコーヒーは？☕';

  @override
  String get parachuteBye => '地上で会おう！🪂';

  @override
  String get parachuteCost => '集中が途中で終了：いちばん新しい作品が少し傷んだ 🥀';

  @override
  String get visitWorld => 'ワールドを訪ねる';

  @override
  String get leaveHeart => 'ハートを贈る';

  @override
  String get heartSent => 'ハートを贈りました！❤️';

  @override
  String get leaderboard => 'ランキング';

  @override
  String get rankWeek => '今週';

  @override
  String get rankMonth => '今月';

  @override
  String get rankAll => '全期間';

  @override
  String playerLevel(int level) {
    return 'レベル $level';
  }

  @override
  String levelToNext(int minutes) {
    return '次のレベルまで$minutes分';
  }

  @override
  String get rankYou => 'あなた';

  @override
  String rankPlace(int place) {
    return 'あなたは$place位';
  }

  @override
  String rankBehind(int minutes, String name) {
    return '$nameを抜くまで$minutes分';
  }

  @override
  String get rankLeading => 'トップです！その調子 🏆';

  @override
  String get weeklyChampion => '先週のチャンピオンはあなた！🏆';

  @override
  String weeklyPodium(int place) {
    return '先週は$place位でした！🎉';
  }

  @override
  String get weeklyRecap => '新しい週が始まりました';

  @override
  String weeklyMinutes(int minutes) {
    return '先週は$minutes分集中しました。';
  }

  @override
  String weeklyPrize(int coins) {
    return '+$coins 🪙 の賞品';
  }

  @override
  String get weeklyGo => '今週も見せつけよう 💪';

  @override
  String get weeklyNice => 'やった！';

  @override
  String overtaken(String name) {
    return '$nameに抜かれました！集中して取り返そう 🔥';
  }

  @override
  String heldNotices(int count) {
    return '集中中に$count件の通知が届きました';
  }

  @override
  String get seeAll => '見る';

  @override
  String get greetingLondon => 'Hello';

  @override
  String get factLondon => 'ビッグ・ベンは、実は時計塔の中にある大きな鐘の名前です。';

  @override
  String get greetingMoscow => 'Privet';

  @override
  String get factMoscow => '聖ワシリイ大聖堂には9つの礼拝堂があり、それぞれに丸屋根があります。';

  @override
  String get greetingDubai => 'Marhaba';

  @override
  String get factDubai => 'ブルジュ・ハリファは高さ828メートルで、世界一高い建物です。';

  @override
  String get greetingAgra => 'Namaste';

  @override
  String get factAgra => 'タージ・マハルの白い大理石は、夜明けから夕暮れまで色が変わって見えます。';

  @override
  String get greetingBeijing => 'Nǐ hǎo';

  @override
  String get factBeijing => '天壇は釘を一本も使わずに建てられました。';

  @override
  String get greetingCapeTown => 'Howzit';

  @override
  String get factCapeTown => 'テーブルマウンテンは地球で最も古い山のひとつです。';

  @override
  String get greetingAntarctica => 'Brrr!';

  @override
  String get factAntarctica => '南極には地球の淡水の約70%があります。';

  @override
  String get greetingMachuPicchu => 'Hola';

  @override
  String get factMachuPicchu => 'マチュ・ピチュはインカの人々がモルタルを使わずに築きました。';

  @override
  String get greetingMexico => '¡Hola!';

  @override
  String get factMexico => '春分と秋分の日、チチェン・イッツァの階段を影の蛇が下ります。';

  @override
  String get greetingSanFrancisco => 'Hey there';

  @override
  String get factSanFrancisco => 'ゴールデン・ゲート・ブリッジは「インターナショナル・オレンジ」という色で塗られています。';

  @override
  String get stampAntarctica => '南極';

  @override
  String get stampAntarcticaHow => '南極で勉強しよう。';

  @override
  String friendFocusing(int minutes) {
    return '集中中・今日 $minutes 分';
  }

  @override
  String friendOnlineToday(int minutes) {
    return 'オンライン・今日 $minutes 分';
  }

  @override
  String get socialSignInTitle => '友だちと一緒に勉強しよう';

  @override
  String get socialSignInBody =>
      'サインインすると、友だちを追加したり、つついたり、誰が集中しているか見たりできます。ほかの機能はアカウントなしで使えます。';

  @override
  String get signInWithApple => 'Appleでサインイン';

  @override
  String get signInFailed => 'サインインできませんでした。もう一度お試しください。';

  @override
  String get nicknameTitle => '友だちにどう表示しますか？';

  @override
  String get nicknameHint => 'ニックネーム';

  @override
  String get nicknameSave => '保存';

  @override
  String get accountMenu => 'アカウント';

  @override
  String get signOut => 'サインアウト';

  @override
  String get deleteAccount => 'アカウントを削除';

  @override
  String get deleteAccountBody =>
      'アカウント、友だちリスト、送ったものはすべて完全に削除されます。庭と統計はこの端末に残ります。';

  @override
  String get deleteAccountDone => 'アカウントを削除しました。';

  @override
  String get actionFailed => '問題が発生しました。もう一度お試しください。';

  @override
  String get blockFriend => 'ブロック';

  @override
  String get blockFriendBody => '友だちから外れ、あなたを追加したり何かを送ったりできなくなります。';

  @override
  String get reportFriend => '報告';

  @override
  String get reportSent => 'ありがとうございます。確認します。';

  @override
  String get renovate => '配置';

  @override
  String get renovatePick => '動かしたいものをタップ';

  @override
  String renovatePlace(String name) {
    return '$nameの置き場所をタップ';
  }

  @override
  String get renovateCantGo => 'そこには置けません';

  @override
  String get renovateUnlockFirst => '先にロックを解除しよう';

  @override
  String get renovateDone => '完了';

  @override
  String get renovateReset => 'リセット';

  @override
  String get deskLaptop => 'ノートPC';

  @override
  String get deskNotebook => 'ノート';

  @override
  String get deskTablet => 'タブレット';

  @override
  String get deskBook => '本';

  @override
  String get pickSeat => '空いている椅子をタップして座ろう';

  @override
  String get greetingMecca => 'アッサラーム・アライクム';

  @override
  String get factMecca => '毎年何百万人もの巡礼者が、聖なるモスクの中心にあるカアバの周りを巡ります。';

  @override
  String get charDone => '完了';

  @override
  String get charCancel => 'キャンセル';

  @override
  String get customColor => '好きな色';

  @override
  String get outfitStyle => 'コーデ';

  @override
  String get hairSpiky => 'ツンツン';

  @override
  String get hairBraids => '三つ編み';

  @override
  String get hairAfro => 'アフロ';

  @override
  String get hairMohawk => 'モヒカン';

  @override
  String get hairWavy => 'ウェーブ';

  @override
  String get itemBeret => 'ベレー帽';

  @override
  String get itemBandana => 'バンダナ';

  @override
  String get itemFlower => '花';

  @override
  String get itemCrown => '王冠';

  @override
  String get itemRoundGlasses => '丸メガネ';

  @override
  String get itemMustache => '口ひげ';

  @override
  String get itemEarrings => 'イヤリング';

  @override
  String get itemFreckles => 'そばかす';

  @override
  String get outfitHoodie => 'パーカー';

  @override
  String get outfitCollar => 'シャツ';

  @override
  String get outfitJacket => 'ジャケット';

  @override
  String get outfitTie => 'ネクタイ';

  @override
  String get outfitScarf => 'マフラー';

  @override
  String get townBuild => '町づくり';

  @override
  String get townHintPick => '何かを選んでマスをタップ';

  @override
  String townHintPlace(Object name) {
    return '$nameを置くマスをタップ';
  }

  @override
  String get townHintPaint => 'マスをタップで塗る、もう一度で消す';

  @override
  String get townHintSelected => '回転・撤去、または別のマスをタップで移動';

  @override
  String get townTabBuildings => '建物';

  @override
  String get townTabDecor => '自然';

  @override
  String get townTabGround => '地面';

  @override
  String get townRoad => '道';

  @override
  String get townWater => '池';

  @override
  String get townErase => '消しゴム';

  @override
  String get townTurn => '回転';

  @override
  String get townRemove => '撤去';

  @override
  String get townOnMap => '配置済み';

  @override
  String get townToPlace => '配置する';

  @override
  String openWithCoins(Object coins) {
    return '$coinsコインで開放';
  }

  @override
  String get decorTree => '木';

  @override
  String get decorPine => '松';

  @override
  String get decorFlowers => '花';

  @override
  String get decorFence => '柵';

  @override
  String get decorRock => '岩';

  @override
  String get decorKennel => '犬小屋';

  @override
  String get decorDock => '桟橋';

  @override
  String get editWorld => 'ワールドを編集';

  @override
  String get openRoom => 'ルームを開く';

  @override
  String get openRoomBody => '友だちと同じ時間に集中しよう';

  @override
  String get liveNow => 'いま';

  @override
  String get openRooms => '開いているルーム';

  @override
  String get noOpenRooms => '開いているルームはありません。最初のテーブルを開こう!';

  @override
  String get sitNext => '一緒に座る';

  @override
  String roomPeople(Object count) {
    return '$count人';
  }

  @override
  String get inviteEmptyTitle => '一緒ならもっと楽しい';

  @override
  String get inviteEmptyBody => '友だちを招待して同じテーブルで勉強しよう。';

  @override
  String get weeklyGoalTitle => '今週のみんなの目標';

  @override
  String weeklyGoalBody(Object done, Object goal) {
    return '一緒に $done / $goal 時間';
  }

  @override
  String weeklyGoalDone(Object coins) {
    return '目標達成! +$coins 🪙';
  }

  @override
  String get shareRoom => '共有';

  @override
  String shareRoomMessage(Object code) {
    return 'Focus: Study Mateで私のテーブルに来て!招待コード: $code';
  }

  @override
  String togetherBonus(Object coins) {
    return '+$coins 🪙 一緒ボーナス';
  }

  @override
  String get togetherBonusHint => '友だちと終えたセッションはコイン+25%';

  @override
  String jointStreak(Object count) {
    return '一緒に$count日連続';
  }

  @override
  String get settingsAbout => 'このアプリについて';

  @override
  String get privacyPolicy => 'プライバシーポリシー';

  @override
  String get adPrivacy => '広告のプライバシー設定';

  @override
  String get supportPage => 'サポート';

  @override
  String get roomSignInTitle => '一緒に勉強するにはサインイン';

  @override
  String get roomSignInBody =>
      '友だちと同じ部屋で勉強するにはサインインしてください。アカウントなしで、名前だけのゲストとして参加することもできます。';

  @override
  String get roomNeedsNickname => 'まず「一緒に」タブでニックネームを決めてください。';

  @override
  String get signInWithGoogle => 'Googleでサインイン';

  @override
  String get orGuest => 'またはアカウントなしで参加';

  @override
  String get guestNameHint => '部屋での表示名';

  @override
  String get continueAsGuest => 'ゲストとして続ける';

  @override
  String get faceMood => '表情';

  @override
  String get moodSmile => 'にっこり';

  @override
  String get moodGrin => '大笑い';

  @override
  String get moodWink => 'ウインク';

  @override
  String get moodSurprised => 'びっくり';

  @override
  String get moodSleepy => 'ねむい';

  @override
  String get moodCalm => 'おだやか';

  @override
  String get widgetPaused => '一時停止中';

  @override
  String get widgetIdle => '集中する準備はできた？';

  @override
  String widgetStreak(int n) {
    return '$n日連続';
  }

  @override
  String get watchToUnlock => '動画を見てアンロック';

  @override
  String get adNotReady => '動画の準備ができていません。少ししてからもう一度お試しください。';

  @override
  String get coinAdTitle => '無料コイン';

  @override
  String coinAdBody(int coins) {
    return '短い動画を見て$coinsコインをゲット。3時間に1回できます。';
  }

  @override
  String get coinAdWatch => '動画を見る';

  @override
  String coinAdDone(int coins) {
    return '+$coinsコイン！';
  }

  @override
  String get nameNotAllowed => 'この名前は使用できません。別の名前を選んでください。';

  @override
  String get termsOfUse => '利用規約';

  @override
  String get signInAgree => '続行すると、利用規約とプライバシーポリシーに同意したことになります。';

  @override
  String get soundCredits => '音源クレジット';

  @override
  String get soundCreditsNote =>
      '集中サウンドに使用した録音です。アプリ用にカットしてループ加工しています。タップすると出典を開きます。';
}
