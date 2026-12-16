// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Focus: Study Mate';

  @override
  String get tabFocus => '专注';

  @override
  String get tabWorld => '我的世界';

  @override
  String get tabStats => '统计';

  @override
  String get tabSettings => '设置';

  @override
  String get phaseFocus => '专注';

  @override
  String get phaseShortBreak => '短休息';

  @override
  String get phaseLongBreak => '长休息';

  @override
  String get start => '开始';

  @override
  String get pause => '暂停';

  @override
  String get resume => '继续';

  @override
  String get giveUp => '放弃';

  @override
  String get skipBreak => '跳过休息';

  @override
  String pausesLeft(int count) {
    return '还剩 $count 次暂停';
  }

  @override
  String get noPausesLeft => '没有暂停次数了，你可以的！';

  @override
  String pausedHint(int minutes) {
    return '已暂停。$minutes 分钟内不回来，你世界里最新的东西就会枯萎。';
  }

  @override
  String growing(String name) {
    return '生长中：$name';
  }

  @override
  String get giveUpTitle => '要放弃这次专注吗？';

  @override
  String get giveUpBody => '你世界里最新的东西会稍微枯萎。完成一次专注即可恢复。';

  @override
  String get giveUpGraceBody => '你刚开始，不会有任何东西枯萎。';

  @override
  String get keepGoing => '继续加油';

  @override
  String get giveUpConfirm => '放弃';

  @override
  String get sessionDoneTitle => '专注完成！';

  @override
  String rewardMinutes(int minutes) {
    return '+$minutes 分钟学习';
  }

  @override
  String rewardCoins(int coins) {
    return '+$coins 金币';
  }

  @override
  String newLevelUnlocked(String name) {
    return '新解锁：$name';
  }

  @override
  String get revived => '枯萎的一切又焕然一新 ✨';

  @override
  String get wiltedTitle => '你最新的作品有点受损了';

  @override
  String get notWiltedTitle => '专注结束';

  @override
  String get pauseTooLongTitle => '暂停时间太长了';

  @override
  String get breakDoneTitle => '休息结束';

  @override
  String get breakDoneBody => '准备好下一次专注了吗？';

  @override
  String get startBreak => '开始休息';

  @override
  String get startFocus => '开始专注';

  @override
  String get ok => '好的';

  @override
  String get notifFocusTitle => '专注完成 🎉';

  @override
  String get notifFocusBody => '专注完成，你的世界又长大了。休息一下吧！';

  @override
  String get notifBreakTitle => '休息结束';

  @override
  String get notifBreakBody => '一起种点新东西吧。';

  @override
  String get motivationDone0 => '干得好，又近了一步！ 🌟';

  @override
  String get motivationDone1 => '你的世界感谢你 🌍';

  @override
  String get motivationDone2 => '专注的你真好看 ✨';

  @override
  String get motivationDone3 => '小小专注，大大梦想 💪';

  @override
  String get motivationDone4 => '你来了，这才最重要 💛';

  @override
  String get motivationWilt0 => '你已经完成一半了 💫 再来一次？';

  @override
  String get motivationWilt1 => '每个人都需要休息。准备好了再回来 💛';

  @override
  String get motivationWilt2 => '别担心，下一次专注后它会重新焕发光彩 🌸';

  @override
  String get motivationWilt3 => '明天的你会感谢今天再试一次的你 ✨';

  @override
  String get motivationWilt4 => '小步也算数。试试短一点的？ 🐢';

  @override
  String get chooseThemeTitle => '选择你的世界';

  @override
  String get chooseThemeBody => '学习时你想种出什么？随时都可以更换。';

  @override
  String get continueBtn => '继续';

  @override
  String coins(int coins) {
    return '$coins 金币';
  }

  @override
  String themeMinutes(int minutes) {
    return '在这个世界 $minutes 分钟';
  }

  @override
  String get changeTheme => '更换世界';

  @override
  String get levels => '等级';

  @override
  String get myCollection => '我的收藏';

  @override
  String get emptyCollection => '完成一次专注，种出你的第一个吧！';

  @override
  String unlockWithTime(int minutes) {
    return '$minutes 分钟时解锁';
  }

  @override
  String buyFor(int price) {
    return '$price 🪙';
  }

  @override
  String get selected => '已选择';

  @override
  String get select => '选择';

  @override
  String get notEnoughCoins => '金币还不够，继续学习吧！';

  @override
  String unlocked(String name) {
    return '已解锁：$name';
  }

  @override
  String get statsToday => '今天';

  @override
  String get statsWeek => '本周';

  @override
  String get statsTotal => '总计';

  @override
  String get statsStreak => '连续天数';

  @override
  String get statsLongest => '最长连续';

  @override
  String get statsSessions => '专注次数';

  @override
  String minutesShort(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天',
    );
    return '$_temp0';
  }

  @override
  String get last7Days => '最近 7 天';

  @override
  String get settingsTimer => '计时器';

  @override
  String get focusMinutes => '专注时长';

  @override
  String get shortBreakMinutes => '短休息';

  @override
  String get longBreakMinutes => '长休息';

  @override
  String get longBreakEvery => '长休息间隔';

  @override
  String sessionsCount(int count) {
    return '$count 次专注';
  }

  @override
  String get settingsAppearance => '外观';

  @override
  String get themeSystem => '跟随系统';

  @override
  String get themeLight => '浅色';

  @override
  String get themeDark => '深色';

  @override
  String get settingsLanguage => '语言';

  @override
  String get languageSystem => '设备语言';

  @override
  String get settingsAppliesNext => '计时器的修改将在下一次专注生效。';

  @override
  String get loading => '加载中…';

  @override
  String get errorGeneric => '出了点问题，请重试。';

  @override
  String semanticTimer(int minutes, int seconds) {
    return '还剩 $minutes 分 $seconds 秒';
  }

  @override
  String get studyInThisWorld => '在这个世界学习';

  @override
  String get currentWorld => '你在这里';

  @override
  String get lockedDuringSession => '专注期间无法更改。';

  @override
  String get buildThis => '建造这个';

  @override
  String get buildingNext => '下一个建造';

  @override
  String get underConstruction => '建造中';

  @override
  String builtTimes(int count) {
    return '已建造 $count 次';
  }

  @override
  String get notBuiltYet => '还没有建造。用一次专注来建造它吧！';

  @override
  String openedOn(String date) {
    return '开放：$date';
  }

  @override
  String minutesOnBuilding(int minutes) {
    return '你为它学习了 $minutes 分钟';
  }

  @override
  String get wiltedBuilding => '有点破旧了。下一次专注会修好它。';

  @override
  String lockedNeeds(int minutes, int price) {
    return '$minutes 分钟后或用 $price 金币开启';
  }

  @override
  String get reduceMotion => '减少动态效果';

  @override
  String get reduceMotionBody => '关闭世界动画';

  @override
  String worldSceneLabel(String name, int built, int total) {
    return '$name：已获得 $built/$total';
  }

  @override
  String get tapThemeToChange => '点按更换世界';

  @override
  String get ambientSound => '环境音';

  @override
  String get ambientSoundBody => '太空中的低鸣，海底的气泡和水声';

  @override
  String themeRetired(String name, String next) {
    return '“$name”世界已下线。我们已带你前往$next；你的金币和时长都在。';
  }

  @override
  String get panelExpand => '展开面板';

  @override
  String get panelCollapse => '收起面板';

  @override
  String get realSeasons => '真实季节';

  @override
  String get realSeasonsBody => '果园会跟随日历上的季节变化';

  @override
  String plantedOn(String date) {
    return '种植于：$date';
  }

  @override
  String treesOf(int count) {
    return '这种水果有 $count 棵树';
  }

  @override
  String get zoneOpened => '新区域开放了！';

  @override
  String get greetingIstanbul => 'Merhaba';

  @override
  String get factIstanbul => '伊斯坦布尔是唯一横跨两大洲的大城市。';

  @override
  String get greetingParis => 'Bonjour';

  @override
  String get factParis => '埃菲尔铁塔在夏天高温下会长高约 15 厘米。';

  @override
  String get greetingRome => 'Ciao';

  @override
  String get factRome => '每天都有价值数千欧元的硬币被扔进特雷维喷泉。';

  @override
  String get greetingTokyo => 'Konnichiwa';

  @override
  String get factTokyo => '东京是世界上人口最多的都市圈。';

  @override
  String get greetingCairo => 'Marhaba';

  @override
  String get factCairo => '吉萨金字塔是古代世界七大奇迹中唯一留存至今的。';

  @override
  String get greetingNewYork => 'Hello';

  @override
  String get factNewYork => '纽约有超过 800 种语言在使用。';

  @override
  String get greetingRio => 'Olá';

  @override
  String get factRio => '救世基督像于 1931 年建成。';

  @override
  String get greetingSydney => 'G\'day';

  @override
  String get factSydney => '悉尼歌剧院的屋顶覆盖着一百多万块瓷砖。';

  @override
  String get passport => '护照';

  @override
  String get passportHint => '每次专注都会飞往一座城市，盖上一个印章。';

  @override
  String localTime(String time) {
    return '当地时间 $time';
  }

  @override
  String visitedOn(String date) {
    return '到访：$date';
  }

  @override
  String minutesInCity(int minutes) {
    return '你在这里学习了 $minutes 分钟';
  }

  @override
  String get notVisitedYet => '尚未到访';

  @override
  String get backToMap => '返回地图';

  @override
  String flyingTo(String name) {
    return '飞往：$name';
  }

  @override
  String get mapPacific => '太平洋';

  @override
  String get mapAtlantic => '大西洋';

  @override
  String get mapIndian => '印度洋';

  @override
  String get mapArctic => '北冰洋';

  @override
  String get mapSouthern => '南大洋';

  @override
  String get mapNorthAmerica => '北美洲';

  @override
  String get mapSouthAmerica => '南美洲';

  @override
  String get mapEurope => '欧洲';

  @override
  String get mapAfrica => '非洲';

  @override
  String get mapAsia => '亚洲';

  @override
  String get mapOceania => '大洋洲';

  @override
  String get mapAntarctica => '南极洲';

  @override
  String get passportCityStamps => '城市印章';

  @override
  String get passportSpecialStamps => '特别印章';

  @override
  String get passportSpecialHint => '根据你的旅行方式获得。点按查看获得方法。';

  @override
  String get stampLocked => '尚未获得';

  @override
  String stampEarnedOn(String date) {
    return '$date 获得';
  }

  @override
  String newSpecialStamp(String name) {
    return '新的特别印章：$name';
  }

  @override
  String get statFlights => '航班';

  @override
  String get statDistance => '距离';

  @override
  String get statCities => '城市';

  @override
  String get statContinents => '大洲';

  @override
  String kmShort(String km) {
    return '$km 公里';
  }

  @override
  String get stampFirstFlight => '首次飞行';

  @override
  String get stampFirstFlightHow => '第一次飞往一座新城市。';

  @override
  String get stampEurope => '欧洲';

  @override
  String get stampEuropeHow => '在欧洲城市学习。';

  @override
  String get stampAsia => '亚洲';

  @override
  String get stampAsiaHow => '在亚洲城市学习。';

  @override
  String get stampAfrica => '非洲';

  @override
  String get stampAfricaHow => '在非洲城市学习。';

  @override
  String get stampNorthAmerica => '北美洲';

  @override
  String get stampNorthAmericaHow => '在北美城市学习。';

  @override
  String get stampSouthAmerica => '南美洲';

  @override
  String get stampSouthAmericaHow => '在南美城市学习。';

  @override
  String get stampOceania => '大洋洲';

  @override
  String get stampOceaniaHow => '在大洋洲城市学习。';

  @override
  String get stampEquator => '穿越赤道';

  @override
  String get stampEquatorHow => '从一个半球飞到另一个半球。';

  @override
  String get stampLongHaul => '远程航线';

  @override
  String get stampLongHaulHow => '单次飞行 8,000 公里以上。';

  @override
  String get stampNightLanding => '夜间降落';

  @override
  String get stampNightLandingHow => '在当地是夜晚的城市降落。';

  @override
  String get stampHomecoming => '回家';

  @override
  String get stampHomecomingHow => '旅行后飞回伊斯坦布尔。';

  @override
  String get stampExplorer => '探险家';

  @override
  String get stampExplorerHow => '累计飞行 10,000 公里。';

  @override
  String get stampAroundTheWorld => '环游世界';

  @override
  String get stampAroundTheWorldHow => '累计飞行 40,075 公里，绕赤道一圈。';

  @override
  String get stampFrequentFlyer => '常旅客';

  @override
  String get stampFrequentFlyerHow => '完成 10 次飞行。';

  @override
  String get stampGoldFlyer => '金卡旅客';

  @override
  String get stampGoldFlyerHow => '完成 25 次飞行。';

  @override
  String get stampWorldTour => '环球之旅完成';

  @override
  String get stampWorldTourHow => '到访路线上的每一座城市。';

  @override
  String get tabTogether => '一起';

  @override
  String get togetherTitle => '一起学习';

  @override
  String get togetherSubtitle => '和朋友同时专注。房间只能通过邀请码进入。';

  @override
  String get cafeCardTitle => '在咖啡馆学习';

  @override
  String get cafeCardBody => '专注、休息和轮数由你设定';

  @override
  String get roomRounds => '轮数';

  @override
  String get flightCardTitle => '一起飞行';

  @override
  String get flightCardBody => '选一条航线，一起飞';

  @override
  String get joinWithCode => '用邀请码加入';

  @override
  String get codeHint => '例如 K7P2QM';

  @override
  String get join => '加入';

  @override
  String get codeNotFound => '没有使用该邀请码的开放房间，或房间已满。';

  @override
  String get demoNote => '预览：目前其他人是示例好友。真正的房间将随账号功能推出。';

  @override
  String get myTable => '我的桌子';

  @override
  String get inviteCode => '邀请码';

  @override
  String get codeCopied => '邀请码已复制';

  @override
  String get startTogether => '大家都准备好了，开始';

  @override
  String get waitingHost => '等待房主开始…';

  @override
  String get roomFocus => '专注';

  @override
  String get roomBreak => '休息';

  @override
  String get roomLayover => '中转';

  @override
  String get roomLeave => '离开';

  @override
  String get roomLeaveTitle => '要离开房间吗？';

  @override
  String get roomLeaveBody => '其他人会继续；只有你最新的植物会枯萎。';

  @override
  String get flightLeaveTitle => '要跳伞离开吗？';

  @override
  String get flightLeaveBody => '飞机会继续飞行；只有你最新的植物会枯萎。';

  @override
  String get stay => '留下';

  @override
  String get roomDoneTitle => '你们一起做到了！';

  @override
  String roomDoneBody(Object minutes, Object coins) {
    return '专注 $minutes 分钟，获得 $coins 金币。';
  }

  @override
  String landedIn(Object city) {
    return '抵达$city！ 🛬';
  }

  @override
  String seatsLeft(Object count) {
    return '还剩 $count 个座位';
  }

  @override
  String get planFrom => '出发';

  @override
  String get planTo => '到达';

  @override
  String planSummary(Object km, Object minutes) {
    return '$km 公里 · 专注 $minutes 分钟';
  }

  @override
  String planLegs(Object count) {
    return '$count 段航程，中间中转 10 分钟';
  }

  @override
  String get createFlight => '创建航班';

  @override
  String get openTable => '开一张桌子';

  @override
  String get memberLeft => '已离开';

  @override
  String get you => '你';

  @override
  String get passportGroupStamps => '团体航班印章';

  @override
  String get passportGroupHint => '和朋友一起降落的每座城市都会盖进你的护照。';

  @override
  String newCityStamp(Object city) {
    return '$city已盖进你的护照！';
  }

  @override
  String get statsCalendar => '最近 12 周';

  @override
  String get statsHours => '一天中的哪个时段？';

  @override
  String get statsBestDay => '最佳一天';

  @override
  String get statsAverage => '每日平均';

  @override
  String get statsLess => '少';

  @override
  String get statsMore => '多';

  @override
  String get statsEmptyTitle => '还没有统计';

  @override
  String get statsEmptyBody => '完成第一次专注后，连续天数、图表和日历会显示在这里。';

  @override
  String statsStreakHint(int count) {
    return '最长连续：$count 天';
  }

  @override
  String get statsKeepGoing => '今天专注一次就能保持连续！';

  @override
  String get statsStreakToday => '今天已学习，连续继续';

  @override
  String statsDayValue(String day, int minutes) {
    return '$day：$minutes 分钟';
  }

  @override
  String statsHourValue(int hour, int minutes) {
    return '$hour:00 · $minutes 分钟';
  }

  @override
  String get introSkip => '跳过';

  @override
  String get introNext => '下一步';

  @override
  String get introStart => '开始吧';

  @override
  String get intro1Title => '专注，你的世界就会成长';

  @override
  String get intro1Body => '每次专注都会为你的世界添上一样东西：一棵树、一只动物、一座建筑、一座城市。';

  @override
  String get intro2Title => '温柔的提醒';

  @override
  String get intro2Body => '中途放弃只会让最新的植物枯萎。完成下一次专注，它就会复活。';

  @override
  String get intro3Title => '一起学习';

  @override
  String get intro3Body => '和朋友在同一张咖啡桌或同一架航班上，用同一个计时器专注。';

  @override
  String get roomNameTitle => '给房间起个名字';

  @override
  String get roomNameHint => '例如 阅读室';

  @override
  String get roomPresetReading => '阅读室';

  @override
  String get roomPresetExam => '备考';

  @override
  String get roomPresetCode => '编程';

  @override
  String get roomPresetLanguage => '语言练习';

  @override
  String get roomPresetQuiet => '安静自习';

  @override
  String get roomCreate => '开启房间';

  @override
  String get friendsTitle => '好友';

  @override
  String get friendsEmpty => '还没有好友。用好友码添加吧。';

  @override
  String get addFriend => '添加好友';

  @override
  String get myFriendCode => '你的好友码';

  @override
  String get myFriendCodeBody => '把这个码发给朋友，他们就能添加你。';

  @override
  String get friendCodeHint => '朋友的好友码';

  @override
  String friendAdded(String name) {
    return '$name 已成为你的好友 🎉';
  }

  @override
  String get friendNotFound => '好友码无效，或此人已在你的列表中。';

  @override
  String get friendOnline => '在线';

  @override
  String get friendOffline => '离线';

  @override
  String friendInRoom(String room) {
    return '学习中 · $room';
  }

  @override
  String get removeFriend => '删除好友';

  @override
  String get poke => '戳一下';

  @override
  String get sendCoffee => '送杯咖啡';

  @override
  String pokeSent(String name) {
    return '你戳了 $name 👉';
  }

  @override
  String pokeWait(String name) {
    return '稍等一下，你刚戳过 $name。';
  }

  @override
  String coffeeSent(String name) {
    return '已给 $name 送咖啡 ☕';
  }

  @override
  String eventPoke(String name) {
    return '$name 戳了你 👉';
  }

  @override
  String eventCoffee(String name) {
    return '$name 送了你一杯咖啡 ☕';
  }

  @override
  String eventJoinedRoom(String name, String room) {
    return '$name 进入了“$room”';
  }

  @override
  String eventFriendAdded(String name) {
    return '你和 $name 成为了好友';
  }

  @override
  String eventMyPoke(String name) {
    return '你戳了 $name';
  }

  @override
  String eventMyCoffee(String name) {
    return '你给 $name 送了咖啡';
  }

  @override
  String get activityTitle => '动态';

  @override
  String get activityEmpty => '还没有动态。戳戳朋友吧？';

  @override
  String get pokeBack => '戳回去';

  @override
  String get justNow => '刚刚';

  @override
  String minutesAgo(int minutes) {
    return '$minutes 分钟前';
  }

  @override
  String hoursAgo(int hours) {
    return '$hours 小时前';
  }

  @override
  String get roomSoundOn => '打开环境音';

  @override
  String get roomSoundOff => '关闭环境音';

  @override
  String seatsSummary(int count) {
    return '$count 人在学习';
  }

  @override
  String get colorTheme => '配色主题';

  @override
  String get paletteSage => '鼠尾草';

  @override
  String get paletteLavender => '薰衣草';

  @override
  String get paletteOcean => '海洋';

  @override
  String get paletteRose => '玫瑰';

  @override
  String get paletteAmber => '琥珀';

  @override
  String get myCharacter => '我的角色';

  @override
  String get editCharacter => '编辑角色';

  @override
  String get editCharacterBody => '选择发型、衣服和配饰；在咖啡馆和飞机上你就是这个样子。';

  @override
  String get characterRandom => '随机一下';

  @override
  String get tabSkin => '肤色';

  @override
  String get tabHair => '头发';

  @override
  String get tabClothes => '衣服';

  @override
  String get tabAccessories => '配饰';

  @override
  String get skinTone => '肤色';

  @override
  String get hairStyle => '发型';

  @override
  String get hairColor => '发色';

  @override
  String get topColor => '上衣';

  @override
  String get legsColor => '裤子';

  @override
  String get headItem => '头部';

  @override
  String get faceItem => '脸部';

  @override
  String get accessoryColor => '配饰颜色';

  @override
  String get optionNone => '无';

  @override
  String get hairShort => '短发';

  @override
  String get hairLong => '长发';

  @override
  String get hairBun => '丸子头';

  @override
  String get hairCurly => '卷发';

  @override
  String get hairBob => '波波头';

  @override
  String get hairPonytail => '马尾';

  @override
  String get hairNone => '光头';

  @override
  String get itemCap => '棒球帽';

  @override
  String get itemBeanie => '针织帽';

  @override
  String get itemHeadphones => '耳机';

  @override
  String get itemBow => '蝴蝶结';

  @override
  String get itemGlasses => '眼镜';

  @override
  String get itemSunglasses => '墨镜';

  @override
  String get itemBeard => '胡子';

  @override
  String get focusSoundTitle => '专注声音';

  @override
  String get focusSoundWorld => '世界原声';

  @override
  String get soundOff => '关闭';

  @override
  String get soundNature => '自然与噪音';

  @override
  String get soundMusic => '音乐';

  @override
  String get soundRain => '雨声';

  @override
  String get soundForest => '森林';

  @override
  String get soundOcean => '海浪';

  @override
  String get soundFire => '壁炉';

  @override
  String get soundSpace => '太空';

  @override
  String get soundBrown => '褐噪音';

  @override
  String get soundCafe => '咖啡馆';

  @override
  String get soundCabin => '机舱';

  @override
  String get soundPiano => '舒缓钢琴';

  @override
  String get soundPad => '氛围音乐';

  @override
  String get showWorld => '查看我的世界';

  @override
  String get backToFocus => '返回专注';

  @override
  String get settingsFocusMode => '专注模式';

  @override
  String get focusFullscreen => '全屏专注';

  @override
  String get focusFullscreenBody => '专注时全屏显示计时器和正在成长的东西';

  @override
  String get strictMode => '严格模式';

  @override
  String get strictModeBody => '专注期间离开应用会结束本次专注';

  @override
  String get strictGrace => '允许离开应用的时间';

  @override
  String strictGraceValue(int seconds) {
    return '$seconds 秒';
  }

  @override
  String get strictFailedTitle => '本次专注已结束';

  @override
  String get strictFailedBody => '你在严格模式下离开了应用，因此本次不计入。你最新的作品有点受损了。';

  @override
  String get strictNotifTitle => '回到 Focus: Study Mate！';

  @override
  String strictNotifBody(int seconds) {
    return '严格模式已开启：$seconds 秒内不回来，本次专注将结束。';
  }

  @override
  String get strictLocked => '专注结束前无法离开应用。';

  @override
  String get inviteFriend => '邀请好友';

  @override
  String inviteMessage(String code) {
    return '一起在 Focus: Study Mate 专注吧！用我的好友码加我：$code';
  }

  @override
  String get messageFriend => '消息';

  @override
  String get chatHint => '写条消息…';

  @override
  String get chatSend => '发送';

  @override
  String chatEmpty(String name) {
    return '和 $name 打个招呼 👋';
  }

  @override
  String eventMessage(String name) {
    return '$name 给你发了消息 💬';
  }

  @override
  String get quick1 => '一起学习吧！📚';

  @override
  String get quick2 => '你在学什么？';

  @override
  String get quick3 => '休息一下？☕';

  @override
  String get quick4 => '你一定行！💪';

  @override
  String get reply1 => '好呀，我加入！📚';

  @override
  String get reply2 => '在做数学，快做完了。';

  @override
  String get reply3 => '谢谢，你也是！💪';

  @override
  String get reply4 => '这轮结束后喝杯咖啡？☕';

  @override
  String get parachuteBye => '地面上见！🪂';

  @override
  String get parachuteCost => '专注中断：你最新的作品有点受损了 🥀';

  @override
  String get visitWorld => '参观TA的世界';

  @override
  String get leaveHeart => '留下爱心';

  @override
  String get heartSent => '爱心已送出！❤️';

  @override
  String get leaderboard => '排行榜';

  @override
  String get rankWeek => '本周';

  @override
  String get rankMonth => '本月';

  @override
  String get rankAll => '全部';

  @override
  String playerLevel(int level) {
    return '等级 $level';
  }

  @override
  String levelToNext(int minutes) {
    return '距下一级还差$minutes分钟';
  }

  @override
  String get rankYou => '你';

  @override
  String rankPlace(int place) {
    return '你排第$place名';
  }

  @override
  String rankBehind(int minutes, String name) {
    return '再$minutes分钟就能超过$name';
  }

  @override
  String get rankLeading => '你领先了！继续加油 🏆';

  @override
  String get weeklyChampion => '你是上周冠军！🏆';

  @override
  String weeklyPodium(int place) {
    return '上周你排第$place名！🎉';
  }

  @override
  String get weeklyRecap => '新的一周开始了';

  @override
  String weeklyMinutes(int minutes) {
    return '上周你专注了$minutes分钟。';
  }

  @override
  String weeklyPrize(int coins) {
    return '+$coins 🪙 奖励';
  }

  @override
  String get weeklyGo => '这周也拿出实力 💪';

  @override
  String get weeklyNice => '太棒了！';

  @override
  String overtaken(String name) {
    return '$name超过了你！开始专注夺回来 🔥';
  }

  @override
  String heldNotices(int count) {
    return '专注期间收到$count条通知';
  }

  @override
  String get seeAll => '查看';

  @override
  String get greetingLondon => 'Hello';

  @override
  String get factLondon => '大本钟其实是钟楼里那口大钟的名字。';

  @override
  String get greetingMoscow => 'Privet';

  @override
  String get factMoscow => '圣瓦西里大教堂有九座小教堂，每座都有自己的圆顶。';

  @override
  String get greetingDubai => 'Marhaba';

  @override
  String get factDubai => '哈利法塔高828米，是世界上最高的建筑。';

  @override
  String get greetingAgra => 'Namaste';

  @override
  String get factAgra => '泰姬陵的白色大理石从黎明到黄昏仿佛会变换颜色。';

  @override
  String get greetingBeijing => 'Nǐ hǎo';

  @override
  String get factBeijing => '天坛的建造没有用一根钉子。';

  @override
  String get greetingCapeTown => 'Howzit';

  @override
  String get factCapeTown => '桌山是地球上最古老的山脉之一。';

  @override
  String get greetingAntarctica => 'Brrr!';

  @override
  String get factAntarctica => '南极洲储存着地球上约70%的淡水。';

  @override
  String get greetingMachuPicchu => 'Hola';

  @override
  String get factMachuPicchu => '马丘比丘是印加人不用砂浆建成的。';

  @override
  String get greetingMexico => '¡Hola!';

  @override
  String get factMexico => '每逢春分秋分，奇琴伊察的台阶上会出现一条影子巨蛇。';

  @override
  String get greetingSanFrancisco => 'Hey there';

  @override
  String get factSanFrancisco => '金门大桥漆成了一种叫“国际橙”的颜色。';

  @override
  String get stampAntarctica => '南极洲';

  @override
  String get stampAntarcticaHow => '在南极洲学习。';

  @override
  String friendFocusing(int minutes) {
    return '专注中 · 今天 $minutes 分钟';
  }

  @override
  String friendOnlineToday(int minutes) {
    return '在线 · 今天 $minutes 分钟';
  }

  @override
  String get socialSignInTitle => '和朋友一起学习';

  @override
  String get socialSignInBody => '登录后可以添加好友、戳一戳他们，并查看谁正在专注。应用的其他部分无需账号即可使用。';

  @override
  String get signInWithApple => '通过 Apple 登录';

  @override
  String get signInFailed => '登录失败，请重试。';

  @override
  String get nicknameTitle => '朋友会怎样看到你？';

  @override
  String get nicknameHint => '昵称';

  @override
  String get nicknameSave => '保存';

  @override
  String get accountMenu => '账号';

  @override
  String get signOut => '退出登录';

  @override
  String get deleteAccount => '删除账号';

  @override
  String get deleteAccountBody =>
      '你的账号、好友列表和你发送的所有内容将被永久删除。你的花园和统计数据会保留在这部手机上。';

  @override
  String get deleteAccountDone => '你的账号已删除。';

  @override
  String get actionFailed => '出了点问题，请重试。';

  @override
  String get blockFriend => '屏蔽';

  @override
  String get blockFriendBody => '对方将被移除，并且无法再添加你或向你发送任何内容。';

  @override
  String get reportFriend => '举报';

  @override
  String get reportSent => '谢谢，我们会处理。';

  @override
  String get renovate => '布置';

  @override
  String get renovatePick => '点按要移动的东西';

  @override
  String renovatePlace(String name) {
    return '现在点按$name的新位置';
  }

  @override
  String get renovateCantGo => '不能放在那里';

  @override
  String get renovateUnlockFirst => '先解锁它';

  @override
  String get renovateDone => '完成';

  @override
  String get renovateReset => '重置';

  @override
  String get deskLaptop => '笔记本电脑';

  @override
  String get deskNotebook => '笔记本';

  @override
  String get deskTablet => '平板';

  @override
  String get deskBook => '书';

  @override
  String get pickSeat => '点按空椅子坐下';

  @override
  String get greetingMecca => '愿你平安';

  @override
  String get factMecca => '每年都有数百万朝觐者在禁寺中心环绕天房而行。';

  @override
  String get charDone => '完成';

  @override
  String get charCancel => '取消';

  @override
  String get customColor => '自定义颜色';

  @override
  String get outfitStyle => '服装';

  @override
  String get hairSpiky => '刺猬头';

  @override
  String get hairBraids => '辫子';

  @override
  String get hairAfro => '爆炸头';

  @override
  String get hairMohawk => '莫西干';

  @override
  String get hairWavy => '波浪卷';

  @override
  String get itemBeret => '贝雷帽';

  @override
  String get itemBandana => '头巾';

  @override
  String get itemFlower => '花朵';

  @override
  String get itemCrown => '王冠';

  @override
  String get itemRoundGlasses => '圆框眼镜';

  @override
  String get itemMustache => '小胡子';

  @override
  String get itemEarrings => '耳环';

  @override
  String get itemFreckles => '雀斑';

  @override
  String get outfitHoodie => '连帽衫';

  @override
  String get outfitCollar => '衬衫';

  @override
  String get outfitJacket => '夹克';

  @override
  String get outfitTie => '领带';

  @override
  String get outfitScarf => '围巾';

  @override
  String get townBuild => '建造';

  @override
  String get townHintPick => '选择一样东西，再点一个格子';

  @override
  String townHintPlace(Object name) {
    return '点一个格子放置$name';
  }

  @override
  String get townHintPaint => '点格子绘制，再点一次清除';

  @override
  String get townHintSelected => '旋转、移除，或点新格子移动';

  @override
  String get townTabBuildings => '建筑';

  @override
  String get townTabDecor => '自然';

  @override
  String get townTabGround => '地面';

  @override
  String get townRoad => '道路';

  @override
  String get townWater => '池塘';

  @override
  String get townErase => '橡皮';

  @override
  String get townTurn => '旋转';

  @override
  String get townRemove => '移除';

  @override
  String get townOnMap => '已放置';

  @override
  String get townToPlace => '放置';

  @override
  String openWithCoins(Object coins) {
    return '选择开启：$coins 金币';
  }

  @override
  String get decorTree => '树';

  @override
  String get decorPine => '松树';

  @override
  String get decorFlowers => '花';

  @override
  String get decorFence => '栅栏';

  @override
  String get decorRock => '岩石';

  @override
  String get decorKennel => '狗屋';

  @override
  String get decorDock => '码头';

  @override
  String get editWorld => '编辑我的世界';

  @override
  String get openRoom => '开个房间';

  @override
  String get openRoomBody => '和朋友同时专注';

  @override
  String get liveNow => '现在';

  @override
  String get openRooms => '开放的房间';

  @override
  String get noOpenRooms => '现在没有开放的房间。来开第一张桌子吧!';

  @override
  String get sitNext => '坐过去';

  @override
  String roomPeople(Object count) {
    return '$count 人';
  }

  @override
  String get inviteEmptyTitle => '一起更好';

  @override
  String get inviteEmptyBody => '邀请朋友,在同一张桌子学习。';

  @override
  String get weeklyGoalTitle => '每周小组目标';

  @override
  String weeklyGoalBody(Object done, Object goal) {
    return '一起 $done / $goal 小时';
  }

  @override
  String weeklyGoalDone(Object coins) {
    return '目标达成!+$coins 🪙';
  }

  @override
  String get shareRoom => '分享';

  @override
  String shareRoomMessage(Object code) {
    return '来 Focus: Study Mate 我的桌子吧!邀请码:$code';
  }

  @override
  String togetherBonus(Object coins) {
    return '+$coins 🪙 一起奖励';
  }

  @override
  String get togetherBonusHint => '和朋友完成的专注可多得 25% 金币';

  @override
  String jointStreak(Object count) {
    return '一起连续 $count 天';
  }

  @override
  String get settingsAbout => '关于';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String get adPrivacy => '广告隐私选项';

  @override
  String get supportPage => '支持';

  @override
  String get roomSignInTitle => '登录后一起学习';

  @override
  String get roomSignInBody => '登录后即可和朋友在同一房间学习。也可以不注册，只填名字以访客身份加入。';

  @override
  String get roomNeedsNickname => '请先在“一起”标签页设置昵称。';

  @override
  String get signInWithGoogle => '使用 Google 登录';

  @override
  String get orGuest => '或无需账号加入';

  @override
  String get guestNameHint => '你在房间里的名字';

  @override
  String get continueAsGuest => '以访客身份继续';

  @override
  String get faceMood => '表情';

  @override
  String get moodSmile => '微笑';

  @override
  String get moodGrin => '大笑';

  @override
  String get moodWink => '眨眼';

  @override
  String get moodSurprised => '惊讶';

  @override
  String get moodSleepy => '困倦';

  @override
  String get moodCalm => '平静';

  @override
  String get widgetPaused => '已暂停';

  @override
  String get widgetIdle => '准备好专注了吗？';

  @override
  String widgetStreak(int n) {
    return '连续 $n 天';
  }

  @override
  String get watchToUnlock => '观看视频即可解锁';

  @override
  String get adNotReady => '视频还没准备好，请稍后再试。';

  @override
  String get coinAdTitle => '免费金币';

  @override
  String coinAdBody(int coins) {
    return '观看一段短视频即可获得 $coins 枚金币。每 3 小时可领取一次。';
  }

  @override
  String get coinAdWatch => '观看视频';

  @override
  String coinAdDone(int coins) {
    return '+$coins 金币！';
  }

  @override
  String get nameNotAllowed => '此名称不可用，请换一个。';

  @override
  String get termsOfUse => '使用条款';

  @override
  String get signInAgree => '继续即表示你同意使用条款和隐私政策。';

  @override
  String get soundCredits => '声音来源';

  @override
  String get soundCreditsNote => '专注声音中使用的录音，已为本应用剪辑并循环处理。点按可打开来源。';
}
