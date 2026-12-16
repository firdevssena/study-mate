// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => 'Focus: Study Mate';

  @override
  String get tabFocus => '집중';

  @override
  String get tabWorld => '나의 월드';

  @override
  String get tabStats => '통계';

  @override
  String get tabSettings => '설정';

  @override
  String get phaseFocus => '집중';

  @override
  String get phaseShortBreak => '짧은 휴식';

  @override
  String get phaseLongBreak => '긴 휴식';

  @override
  String get start => '시작';

  @override
  String get pause => '일시정지';

  @override
  String get resume => '계속';

  @override
  String get giveUp => '포기';

  @override
  String get skipBreak => '휴식 건너뛰기';

  @override
  String pausesLeft(int count) {
    return '일시정지 $count번 남음';
  }

  @override
  String get noPausesLeft => '일시정지가 더 없어요, 할 수 있어요!';

  @override
  String pausedHint(int minutes) {
    return '일시 정지됨. $minutes분 안에 돌아오지 않으면 세계에 가장 최근 추가된 것이 시들어요.';
  }

  @override
  String growing(String name) {
    return '자라는 중: $name';
  }

  @override
  String get giveUpTitle => '이번 세션을 포기할까요?';

  @override
  String get giveUpBody => '세계에 가장 최근 추가된 것이 조금 시들어요. 세션을 하나 완료하면 되살아나요.';

  @override
  String get giveUpGraceBody => '방금 시작해서 아무것도 시들지 않아요.';

  @override
  String get keepGoing => '계속하기';

  @override
  String get giveUpConfirm => '포기';

  @override
  String get sessionDoneTitle => '세션 완료!';

  @override
  String rewardMinutes(int minutes) {
    return '+$minutes분 공부';
  }

  @override
  String rewardCoins(int coins) {
    return '+$coins 코인';
  }

  @override
  String newLevelUnlocked(String name) {
    return '새로 열림: $name';
  }

  @override
  String get revived => '시들었던 모든 것이 다시 싱싱해졌어요 ✨';

  @override
  String get wiltedTitle => '가장 최근 작품이 조금 낡았어요';

  @override
  String get notWiltedTitle => '세션 종료';

  @override
  String get pauseTooLongTitle => '일시정지가 너무 길었어요';

  @override
  String get breakDoneTitle => '휴식 끝';

  @override
  String get breakDoneBody => '다음 집중 세션 준비됐나요?';

  @override
  String get startBreak => '휴식 시작';

  @override
  String get startFocus => '집중 시작';

  @override
  String get ok => '확인';

  @override
  String get notifFocusTitle => '집중 세션 완료 🎉';

  @override
  String get notifFocusBody => '세션 완료, 세계가 자랐어요. 휴식 시간이에요!';

  @override
  String get notifBreakTitle => '휴식 끝';

  @override
  String get notifBreakBody => '새로운 걸 키워 봐요.';

  @override
  String get motivationDone0 => '잘했어요, 한 걸음 더 가까이! 🌟';

  @override
  String get motivationDone1 => '당신의 세계가 고마워해요 🌍';

  @override
  String get motivationDone2 => '집중하는 모습이 멋져요 ✨';

  @override
  String get motivationDone3 => '작은 세션, 큰 꿈 💪';

  @override
  String get motivationDone4 => '해냈다는 게 중요해요 💛';

  @override
  String get motivationWilt0 => '절반까지 왔어요 💫 한 세션 더 할까요?';

  @override
  String get motivationWilt1 => '누구나 쉼이 필요해요. 준비되면 돌아와요 💛';

  @override
  String get motivationWilt2 => '걱정 마세요, 다음 세션이면 다시 빛날 거예요 🌸';

  @override
  String get motivationWilt3 => '다시 도전한 오늘의 나에게 내일의 내가 고마워할 거예요 ✨';

  @override
  String get motivationWilt4 => '작은 걸음도 소중해요. 더 짧게 해 볼까요? 🐢';

  @override
  String get chooseThemeTitle => '월드를 고르세요';

  @override
  String get chooseThemeBody => '공부하면서 무엇을 키우고 싶나요? 언제든 바꿀 수 있어요.';

  @override
  String get continueBtn => '계속';

  @override
  String coins(int coins) {
    return '$coins 코인';
  }

  @override
  String themeMinutes(int minutes) {
    return '이 월드에서 $minutes분';
  }

  @override
  String get changeTheme => '월드 변경';

  @override
  String get levels => '레벨';

  @override
  String get myCollection => '내 컬렉션';

  @override
  String get emptyCollection => '집중 세션을 마치고 첫 번째를 키워 보세요!';

  @override
  String unlockWithTime(int minutes) {
    return '$minutes분에 열림';
  }

  @override
  String buyFor(int price) {
    return '$price 🪙';
  }

  @override
  String get selected => '선택됨';

  @override
  String get select => '선택';

  @override
  String get notEnoughCoins => '아직 코인이 부족해요, 계속 공부해요!';

  @override
  String unlocked(String name) {
    return '열림: $name';
  }

  @override
  String get statsToday => '오늘';

  @override
  String get statsWeek => '이번 주';

  @override
  String get statsTotal => '전체';

  @override
  String get statsStreak => '연속 기록';

  @override
  String get statsLongest => '최고 연속 기록';

  @override
  String get statsSessions => '세션';

  @override
  String minutesShort(int minutes) {
    return '$minutes분';
  }

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일',
    );
    return '$_temp0';
  }

  @override
  String get last7Days => '최근 7일';

  @override
  String get settingsTimer => '타이머';

  @override
  String get focusMinutes => '집중 시간';

  @override
  String get shortBreakMinutes => '짧은 휴식';

  @override
  String get longBreakMinutes => '긴 휴식';

  @override
  String get longBreakEvery => '긴 휴식 주기';

  @override
  String sessionsCount(int count) {
    return '$count세션';
  }

  @override
  String get settingsAppearance => '화면';

  @override
  String get themeSystem => '시스템';

  @override
  String get themeLight => '라이트';

  @override
  String get themeDark => '다크';

  @override
  String get settingsLanguage => '언어';

  @override
  String get languageSystem => '기기 언어';

  @override
  String get settingsAppliesNext => '타이머 변경은 다음 세션부터 적용돼요.';

  @override
  String get loading => '불러오는 중…';

  @override
  String get errorGeneric => '문제가 발생했어요. 다시 시도해 주세요.';

  @override
  String semanticTimer(int minutes, int seconds) {
    return '$minutes분 $seconds초 남음';
  }

  @override
  String get studyInThisWorld => '이 월드에서 공부하기';

  @override
  String get currentWorld => '현재 위치';

  @override
  String get lockedDuringSession => '세션 중에는 바꿀 수 없어요.';

  @override
  String get buildThis => '이것 짓기';

  @override
  String get buildingNext => '다음에 지을 것';

  @override
  String get underConstruction => '공사 중';

  @override
  String builtTimes(int count) {
    return '$count번 지음';
  }

  @override
  String get notBuiltYet => '아직 짓지 않았어요. 집중 세션으로 지어 보세요!';

  @override
  String openedOn(String date) {
    return '개장: $date';
  }

  @override
  String minutesOnBuilding(int minutes) {
    return '여기에 $minutes분 공부했어요';
  }

  @override
  String get wiltedBuilding => '조금 낡았어요. 다음 세션이 고쳐 줘요.';

  @override
  String lockedNeeds(int minutes, int price) {
    return '$minutes분 후 또는 $price 코인으로 열림';
  }

  @override
  String get reduceMotion => '동작 줄이기';

  @override
  String get reduceMotionBody => '월드 애니메이션을 꺼요';

  @override
  String worldSceneLabel(String name, int built, int total) {
    return '$name: $total개 중 $built개 획득';
  }

  @override
  String get tapThemeToChange => '눌러서 월드 변경';

  @override
  String get ambientSound => '배경 소리';

  @override
  String get ambientSoundBody => '우주의 낮은 웅웅거림, 바닷속 거품과 물소리';

  @override
  String themeRetired(String name, String next) {
    return '\'$name\' 월드가 종료됐어요. $next(으)로 옮겨 드렸어요. 코인과 시간은 그대로예요.';
  }

  @override
  String get panelExpand => '패널 펼치기';

  @override
  String get panelCollapse => '패널 접기';

  @override
  String get realSeasons => '실제 계절';

  @override
  String get realSeasonsBody => '과수원이 달력의 계절을 따라가요';

  @override
  String plantedOn(String date) {
    return '심은 날: $date';
  }

  @override
  String treesOf(int count) {
    return '이 과일 나무 $count그루';
  }

  @override
  String get zoneOpened => '새 구역이 열렸어요!';

  @override
  String get greetingIstanbul => 'Merhaba';

  @override
  String get factIstanbul => '이스탄불은 두 대륙에 걸쳐 있는 유일한 대도시예요.';

  @override
  String get greetingParis => 'Bonjour';

  @override
  String get factParis => '에펠탑은 여름 더위에 약 15cm 늘어나요.';

  @override
  String get greetingRome => 'Ciao';

  @override
  String get factRome => '트레비 분수에는 매일 수천 유로어치 동전이 던져져요.';

  @override
  String get greetingTokyo => 'Konnichiwa';

  @override
  String get factTokyo => '도쿄는 세계에서 인구가 가장 많은 대도시권이에요.';

  @override
  String get greetingCairo => 'Marhaba';

  @override
  String get factCairo => '기자의 피라미드는 지금도 남아 있는 유일한 고대 세계 불가사의예요.';

  @override
  String get greetingNewYork => 'Hello';

  @override
  String get factNewYork => '뉴욕에서는 800개가 넘는 언어가 쓰여요.';

  @override
  String get greetingRio => 'Olá';

  @override
  String get factRio => '구원의 예수상은 1931년에 완공됐어요.';

  @override
  String get greetingSydney => 'G\'day';

  @override
  String get factSydney => '오페라 하우스 지붕은 100만 장이 넘는 타일로 덮여 있어요.';

  @override
  String get passport => '여권';

  @override
  String get passportHint => '세션마다 한 도시로 날아가 도장을 찍어요.';

  @override
  String localTime(String time) {
    return '현지 시간 $time';
  }

  @override
  String visitedOn(String date) {
    return '방문: $date';
  }

  @override
  String minutesInCity(int minutes) {
    return '여기서 $minutes분 공부했어요';
  }

  @override
  String get notVisitedYet => '아직 방문하지 않음';

  @override
  String get backToMap => '지도로 돌아가기';

  @override
  String flyingTo(String name) {
    return '$name(으)로 비행 중';
  }

  @override
  String get mapPacific => '태평양';

  @override
  String get mapAtlantic => '대서양';

  @override
  String get mapIndian => '인도양';

  @override
  String get mapArctic => '북극해';

  @override
  String get mapSouthern => '남극해';

  @override
  String get mapNorthAmerica => '북아메리카';

  @override
  String get mapSouthAmerica => '남아메리카';

  @override
  String get mapEurope => '유럽';

  @override
  String get mapAfrica => '아프리카';

  @override
  String get mapAsia => '아시아';

  @override
  String get mapOceania => '오세아니아';

  @override
  String get mapAntarctica => '남극';

  @override
  String get passportCityStamps => '도시 도장';

  @override
  String get passportSpecialStamps => '특별 도장';

  @override
  String get passportSpecialHint => '여행하는 방식으로 얻어요. 눌러서 방법을 확인하세요.';

  @override
  String get stampLocked => '아직 얻지 못함';

  @override
  String stampEarnedOn(String date) {
    return '$date에 획득';
  }

  @override
  String newSpecialStamp(String name) {
    return '새 특별 도장: $name';
  }

  @override
  String get statFlights => '비행';

  @override
  String get statDistance => '거리';

  @override
  String get statCities => '도시';

  @override
  String get statContinents => '대륙';

  @override
  String kmShort(String km) {
    return '$km km';
  }

  @override
  String get stampFirstFlight => '첫 비행';

  @override
  String get stampFirstFlightHow => '처음으로 새 도시에 날아가요.';

  @override
  String get stampEurope => '유럽';

  @override
  String get stampEuropeHow => '유럽 도시에서 공부해요.';

  @override
  String get stampAsia => '아시아';

  @override
  String get stampAsiaHow => '아시아 도시에서 공부해요.';

  @override
  String get stampAfrica => '아프리카';

  @override
  String get stampAfricaHow => '아프리카 도시에서 공부해요.';

  @override
  String get stampNorthAmerica => '북아메리카';

  @override
  String get stampNorthAmericaHow => '북아메리카 도시에서 공부해요.';

  @override
  String get stampSouthAmerica => '남아메리카';

  @override
  String get stampSouthAmericaHow => '남아메리카 도시에서 공부해요.';

  @override
  String get stampOceania => '오세아니아';

  @override
  String get stampOceaniaHow => '오세아니아 도시에서 공부해요.';

  @override
  String get stampEquator => '적도 통과';

  @override
  String get stampEquatorHow => '한 반구에서 다른 반구로 날아가요.';

  @override
  String get stampLongHaul => '장거리 비행';

  @override
  String get stampLongHaulHow => '한 번에 8,000km 이상 비행해요.';

  @override
  String get stampNightLanding => '야간 착륙';

  @override
  String get stampNightLandingHow => '밤인 도시에 착륙해요.';

  @override
  String get stampHomecoming => '귀향';

  @override
  String get stampHomecomingHow => '여행 후 이스탄불로 돌아와요.';

  @override
  String get stampExplorer => '탐험가';

  @override
  String get stampExplorerHow => '총 10,000km를 비행해요.';

  @override
  String get stampAroundTheWorld => '세계 일주';

  @override
  String get stampAroundTheWorldHow => '적도 한 바퀴인 총 40,075km를 비행해요.';

  @override
  String get stampFrequentFlyer => '단골 여행자';

  @override
  String get stampFrequentFlyerHow => '10번 비행해요.';

  @override
  String get stampGoldFlyer => '골드 여행자';

  @override
  String get stampGoldFlyerHow => '25번 비행해요.';

  @override
  String get stampWorldTour => '세계 투어 완료';

  @override
  String get stampWorldTourHow => '투어의 모든 도시를 방문해요.';

  @override
  String get tabTogether => '함께';

  @override
  String get togetherTitle => '함께 공부하기';

  @override
  String get togetherSubtitle => '친구들과 같은 시간에 집중해요. 방은 초대 코드로만 열려요.';

  @override
  String get cafeCardTitle => '카페에서 공부하기';

  @override
  String get cafeCardBody => '집중, 휴식, 라운드를 직접 설정하세요';

  @override
  String get roomRounds => '라운드';

  @override
  String get flightCardTitle => '함께 비행하기';

  @override
  String get flightCardBody => '경로를 골라 함께 날아요';

  @override
  String get joinWithCode => '초대 코드로 참여';

  @override
  String get codeHint => '예: K7P2QM';

  @override
  String get join => '참여';

  @override
  String get codeNotFound => '그 코드로 열린 방이 없거나 가득 찼어요.';

  @override
  String get demoNote => '미리보기: 지금은 다른 사람들이 예시 친구예요. 실제 방은 계정 기능과 함께 나와요.';

  @override
  String get myTable => '내 테이블';

  @override
  String get inviteCode => '초대 코드';

  @override
  String get codeCopied => '코드를 복사했어요';

  @override
  String get startTogether => '모두 준비됐어요, 시작';

  @override
  String get waitingHost => '호스트가 시작하기를 기다리는 중…';

  @override
  String get roomFocus => '집중';

  @override
  String get roomBreak => '휴식';

  @override
  String get roomLayover => '경유';

  @override
  String get roomLeave => '나가기';

  @override
  String get roomLeaveTitle => '방에서 나갈까요?';

  @override
  String get roomLeaveBody => '다른 사람들은 계속해요. 내 최신 식물만 시들어요.';

  @override
  String get flightLeaveTitle => '낙하산으로 내릴까요?';

  @override
  String get flightLeaveBody => '비행기는 계속 날아가요. 내 최신 식물만 시들어요.';

  @override
  String get stay => '남기';

  @override
  String get roomDoneTitle => '함께 해냈어요!';

  @override
  String roomDoneBody(Object minutes, Object coins) {
    return '집중 $minutes분, $coins 코인 획득.';
  }

  @override
  String landedIn(Object city) {
    return '$city에 착륙! 🛬';
  }

  @override
  String seatsLeft(Object count) {
    return '$count석 남음';
  }

  @override
  String get planFrom => '출발';

  @override
  String get planTo => '도착';

  @override
  String planSummary(Object km, Object minutes) {
    return '$km km · 집중 $minutes분';
  }

  @override
  String planLegs(Object count) {
    return '$count구간, 사이에 10분 경유';
  }

  @override
  String get createFlight => '비행 만들기';

  @override
  String get openTable => '테이블 열기';

  @override
  String get memberLeft => '나감';

  @override
  String get you => '나';

  @override
  String get passportGroupStamps => '단체 비행 도장';

  @override
  String get passportGroupHint => '친구들과 착륙한 모든 도시가 여권에 찍혀요.';

  @override
  String newCityStamp(Object city) {
    return '$city 도장이 여권에 찍혔어요!';
  }

  @override
  String get statsCalendar => '최근 12주';

  @override
  String get statsHours => '하루 중 언제?';

  @override
  String get statsBestDay => '최고의 날';

  @override
  String get statsAverage => '일 평균';

  @override
  String get statsLess => '적음';

  @override
  String get statsMore => '많음';

  @override
  String get statsEmptyTitle => '아직 통계가 없어요';

  @override
  String get statsEmptyBody => '첫 집중 세션을 마치면 연속 기록, 차트, 달력이 여기 나타나요.';

  @override
  String statsStreakHint(int count) {
    return '최장 연속 기록: $count일';
  }

  @override
  String get statsKeepGoing => '오늘 한 세션이면 연속 기록이 이어져요!';

  @override
  String get statsStreakToday => '오늘 공부했어요, 연속 기록 계속';

  @override
  String statsDayValue(String day, int minutes) {
    return '$day: $minutes분';
  }

  @override
  String statsHourValue(int hour, int minutes) {
    return '$hour:00 · $minutes분';
  }

  @override
  String get introSkip => '건너뛰기';

  @override
  String get introNext => '다음';

  @override
  String get introStart => '시작하기';

  @override
  String get intro1Title => '집중하면 월드가 자라요';

  @override
  String get intro1Body => '집중 세션마다 나무, 동물, 건물, 도시가 월드에 더해져요.';

  @override
  String get intro2Title => '부드러운 응원';

  @override
  String get intro2Body => '중간에 포기하면 최신 식물만 시들어요. 다음 세션을 마치면 다시 살아나요.';

  @override
  String get intro3Title => '함께 공부하기';

  @override
  String get intro3Body => '카페 테이블이나 비행기에서 친구들과 하나의 타이머로 집중해요.';

  @override
  String get roomNameTitle => '방 이름 짓기';

  @override
  String get roomNameHint => '예: 독서실';

  @override
  String get roomPresetReading => '독서실';

  @override
  String get roomPresetExam => '시험 준비';

  @override
  String get roomPresetCode => '코딩';

  @override
  String get roomPresetLanguage => '언어 연습';

  @override
  String get roomPresetQuiet => '조용한 공부';

  @override
  String get roomCreate => '방 열기';

  @override
  String get friendsTitle => '친구';

  @override
  String get friendsEmpty => '아직 친구가 없어요. 친구 코드로 추가해 보세요.';

  @override
  String get addFriend => '친구 추가';

  @override
  String get myFriendCode => '내 친구 코드';

  @override
  String get myFriendCodeBody => '이 코드를 친구에게 보내면 나를 추가할 수 있어요.';

  @override
  String get friendCodeHint => '친구의 코드';

  @override
  String friendAdded(String name) {
    return '$name님과 친구가 됐어요 🎉';
  }

  @override
  String get friendNotFound => '코드가 잘못됐거나 이미 목록에 있는 사람이에요.';

  @override
  String get friendOnline => '온라인';

  @override
  String get friendOffline => '오프라인';

  @override
  String friendInRoom(String room) {
    return '공부 중 · $room';
  }

  @override
  String get removeFriend => '친구 삭제';

  @override
  String get poke => '콕 찌르기';

  @override
  String get sendCoffee => '커피 보내기';

  @override
  String pokeSent(String name) {
    return '$name님을 콕 찔렀어요 👉';
  }

  @override
  String pokeWait(String name) {
    return '잠시만요, 방금 $name님을 찔렀어요.';
  }

  @override
  String coffeeSent(String name) {
    return '$name님에게 커피를 보냈어요 ☕';
  }

  @override
  String eventPoke(String name) {
    return '$name님이 나를 콕 찔렀어요 👉';
  }

  @override
  String eventCoffee(String name) {
    return '$name님이 커피를 보냈어요 ☕';
  }

  @override
  String eventJoinedRoom(String name, String room) {
    return '$name님이 \'$room\'에 들어왔어요';
  }

  @override
  String eventFriendAdded(String name) {
    return '$name님과 친구가 됐어요';
  }

  @override
  String eventMyPoke(String name) {
    return '$name님을 콕 찔렀어요';
  }

  @override
  String eventMyCoffee(String name) {
    return '$name님에게 커피를 보냈어요';
  }

  @override
  String get activityTitle => '활동';

  @override
  String get activityEmpty => '아직 아무것도 없어요. 친구를 콕 찔러 볼까요?';

  @override
  String get pokeBack => '되찌르기';

  @override
  String get justNow => '방금';

  @override
  String minutesAgo(int minutes) {
    return '$minutes분 전';
  }

  @override
  String hoursAgo(int hours) {
    return '$hours시간 전';
  }

  @override
  String get roomSoundOn => '배경음 켜기';

  @override
  String get roomSoundOff => '배경음 끄기';

  @override
  String seatsSummary(int count) {
    return '$count명 공부 중';
  }

  @override
  String get colorTheme => '색상 테마';

  @override
  String get paletteSage => '세이지';

  @override
  String get paletteLavender => '라벤더';

  @override
  String get paletteOcean => '오션';

  @override
  String get paletteRose => '로즈';

  @override
  String get paletteAmber => '앰버';

  @override
  String get myCharacter => '내 캐릭터';

  @override
  String get editCharacter => '캐릭터 꾸미기';

  @override
  String get editCharacterBody => '머리, 옷, 액세서리를 골라요. 카페와 비행기에서 이 모습으로 보여요.';

  @override
  String get characterRandom => '랜덤';

  @override
  String get tabSkin => '피부';

  @override
  String get tabHair => '머리';

  @override
  String get tabClothes => '옷';

  @override
  String get tabAccessories => '액세서리';

  @override
  String get skinTone => '피부색';

  @override
  String get hairStyle => '헤어스타일';

  @override
  String get hairColor => '머리색';

  @override
  String get topColor => '상의';

  @override
  String get legsColor => '바지';

  @override
  String get headItem => '머리에';

  @override
  String get faceItem => '얼굴에';

  @override
  String get accessoryColor => '액세서리 색';

  @override
  String get optionNone => '없음';

  @override
  String get hairShort => '짧은 머리';

  @override
  String get hairLong => '긴 머리';

  @override
  String get hairBun => '똥머리';

  @override
  String get hairCurly => '곱슬머리';

  @override
  String get hairBob => '단발';

  @override
  String get hairPonytail => '포니테일';

  @override
  String get hairNone => '민머리';

  @override
  String get itemCap => '모자';

  @override
  String get itemBeanie => '비니';

  @override
  String get itemHeadphones => '헤드폰';

  @override
  String get itemBow => '리본';

  @override
  String get itemGlasses => '안경';

  @override
  String get itemSunglasses => '선글라스';

  @override
  String get itemBeard => '수염';

  @override
  String get focusSoundTitle => '집중 사운드';

  @override
  String get focusSoundWorld => '월드 소리';

  @override
  String get soundOff => '끄기';

  @override
  String get soundNature => '자연과 노이즈';

  @override
  String get soundMusic => '음악';

  @override
  String get soundRain => '비';

  @override
  String get soundForest => '숲';

  @override
  String get soundOcean => '파도 소리';

  @override
  String get soundFire => '벽난로';

  @override
  String get soundSpace => '우주';

  @override
  String get soundBrown => '브라운 노이즈';

  @override
  String get soundCafe => '카페';

  @override
  String get soundCabin => '기내';

  @override
  String get soundPiano => '잔잔한 피아노';

  @override
  String get soundPad => '앰비언트';

  @override
  String get showWorld => '내 월드 보기';

  @override
  String get backToFocus => '집중으로 돌아가기';

  @override
  String get settingsFocusMode => '집중 모드';

  @override
  String get focusFullscreen => '전체 화면 집중';

  @override
  String get focusFullscreenBody => '타이머와 키우는 대상을 전체 화면으로 보여줘요';

  @override
  String get strictMode => '엄격 모드';

  @override
  String get strictModeBody => '집중 중 앱을 나가면 세션이 끝나요';

  @override
  String get strictGrace => '앱 밖에서 허용되는 시간';

  @override
  String strictGraceValue(int seconds) {
    return '$seconds초';
  }

  @override
  String get strictFailedTitle => '세션 종료';

  @override
  String get strictFailedBody =>
      '엄격 모드에서 앱을 나가서 이 세션은 집계되지 않았어요. 가장 최근 작품이 조금 낡았어요.';

  @override
  String get strictNotifTitle => 'Focus: Study Mate로 돌아와요!';

  @override
  String strictNotifBody(int seconds) {
    return '엄격 모드: $seconds초 안에 돌아오지 않으면 세션이 끝나요.';
  }

  @override
  String get strictLocked => '세션이 끝날 때까지 앱을 나갈 수 없어요.';

  @override
  String get inviteFriend => '친구 초대';

  @override
  String inviteMessage(String code) {
    return 'Focus: Study Mate에서 같이 집중하자! 내 친구 코드로 추가해 줘: $code';
  }

  @override
  String get messageFriend => '메시지';

  @override
  String get chatHint => '메시지를 입력하세요…';

  @override
  String get chatSend => '보내기';

  @override
  String chatEmpty(String name) {
    return '$name에게 인사해 보세요 👋';
  }

  @override
  String eventMessage(String name) {
    return '$name님이 메시지를 보냈어요 💬';
  }

  @override
  String get quick1 => '공부하자! 📚';

  @override
  String get quick2 => '뭐 공부해?';

  @override
  String get quick3 => '쉬는 시간? ☕';

  @override
  String get quick4 => '넌 할 수 있어! 💪';

  @override
  String get reply1 => '좋아, 나도 할래! 📚';

  @override
  String get reply2 => '지금 수학, 거의 다 했어.';

  @override
  String get reply3 => '고마워, 너도! 💪';

  @override
  String get reply4 => '이 세션 끝나고 커피 어때? ☕';

  @override
  String get parachuteBye => '땅에서 만나요! 🪂';

  @override
  String get parachuteCost => '집중 중단: 가장 최근 작품이 조금 낡았어요 🥀';

  @override
  String get visitWorld => '월드 방문하기';

  @override
  String get leaveHeart => '하트 남기기';

  @override
  String get heartSent => '하트를 보냈어요! ❤️';

  @override
  String get leaderboard => '순위';

  @override
  String get rankWeek => '이번 주';

  @override
  String get rankMonth => '이번 달';

  @override
  String get rankAll => '전체';

  @override
  String playerLevel(int level) {
    return '레벨 $level';
  }

  @override
  String levelToNext(int minutes) {
    return '다음 레벨까지 $minutes분';
  }

  @override
  String get rankYou => '나';

  @override
  String rankPlace(int place) {
    return '$place위예요';
  }

  @override
  String rankBehind(int minutes, String name) {
    return '$name님을 앞지르려면 $minutes분';
  }

  @override
  String get rankLeading => '1등이에요! 계속 화이팅 🏆';

  @override
  String get weeklyChampion => '지난주 챔피언은 바로 당신! 🏆';

  @override
  String weeklyPodium(int place) {
    return '지난주 $place위를 했어요! 🎉';
  }

  @override
  String get weeklyRecap => '새로운 한 주가 시작됐어요';

  @override
  String weeklyMinutes(int minutes) {
    return '지난주 $minutes분 집중했어요.';
  }

  @override
  String weeklyPrize(int coins) {
    return '+$coins 🪙 상금';
  }

  @override
  String get weeklyGo => '이번 주도 보여주자 💪';

  @override
  String get weeklyNice => '좋아요!';

  @override
  String overtaken(String name) {
    return '$name님이 당신을 앞질렀어요! 집중을 시작해 되찾아요 🔥';
  }

  @override
  String heldNotices(int count) {
    return '집중하는 동안 알림 $count개가 왔어요';
  }

  @override
  String get seeAll => '보기';

  @override
  String get greetingLondon => 'Hello';

  @override
  String get factLondon => '빅벤은 사실 시계탑 안에 있는 큰 종의 이름이에요.';

  @override
  String get greetingMoscow => 'Privet';

  @override
  String get factMoscow => '성 바실리 대성당에는 예배당이 아홉 개 있고 각각 돔이 얹혀 있어요.';

  @override
  String get greetingDubai => 'Marhaba';

  @override
  String get factDubai => '부르즈 할리파는 828미터로 세계에서 가장 높은 건물이에요.';

  @override
  String get greetingAgra => 'Namaste';

  @override
  String get factAgra => '타지마할의 하얀 대리석은 새벽부터 해 질 녘까지 색이 바뀌는 것처럼 보여요.';

  @override
  String get greetingBeijing => 'Nǐ hǎo';

  @override
  String get factBeijing => '천단은 못을 하나도 쓰지 않고 지어졌어요.';

  @override
  String get greetingCapeTown => 'Howzit';

  @override
  String get factCapeTown => '테이블 마운틴은 지구에서 가장 오래된 산 중 하나예요.';

  @override
  String get greetingAntarctica => 'Brrr!';

  @override
  String get factAntarctica => '남극에는 지구 담수의 약 70%가 있어요.';

  @override
  String get greetingMachuPicchu => 'Hola';

  @override
  String get factMachuPicchu => '마추픽추는 잉카인들이 회반죽 없이 지었어요.';

  @override
  String get greetingMexico => '¡Hola!';

  @override
  String get factMexico => '춘분과 추분에는 치첸이트사 계단을 따라 그림자 뱀이 내려와요.';

  @override
  String get greetingSanFrancisco => 'Hey there';

  @override
  String get factSanFrancisco => '금문교는 \"인터내셔널 오렌지\"라는 색으로 칠해져 있어요.';

  @override
  String get stampAntarctica => '남극';

  @override
  String get stampAntarcticaHow => '남극에서 공부해 보세요.';

  @override
  String friendFocusing(int minutes) {
    return '집중 중 · 오늘 $minutes분';
  }

  @override
  String friendOnlineToday(int minutes) {
    return '온라인 · 오늘 $minutes분';
  }

  @override
  String get socialSignInTitle => '친구와 함께 공부해요';

  @override
  String get socialSignInBody =>
      '로그인하면 친구를 추가하고, 콕 찌르고, 누가 집중 중인지 볼 수 있어요. 나머지 기능은 계정 없이 사용할 수 있어요.';

  @override
  String get signInWithApple => 'Apple로 로그인';

  @override
  String get signInFailed => '로그인하지 못했어요. 다시 시도해 주세요.';

  @override
  String get nicknameTitle => '친구들에게 어떻게 보일까요?';

  @override
  String get nicknameHint => '닉네임';

  @override
  String get nicknameSave => '저장';

  @override
  String get accountMenu => '계정';

  @override
  String get signOut => '로그아웃';

  @override
  String get deleteAccount => '계정 삭제';

  @override
  String get deleteAccountBody =>
      '계정, 친구 목록, 보낸 모든 것이 영구적으로 삭제돼요. 정원과 통계는 이 휴대폰에 남아요.';

  @override
  String get deleteAccountDone => '계정이 삭제되었어요.';

  @override
  String get actionFailed => '문제가 생겼어요. 다시 시도해 주세요.';

  @override
  String get blockFriend => '차단';

  @override
  String get blockFriendBody => '친구 목록에서 제거되고 더 이상 나를 추가하거나 무언가를 보낼 수 없어요.';

  @override
  String get reportFriend => '신고';

  @override
  String get reportSent => '감사합니다. 확인해 볼게요.';

  @override
  String get renovate => '꾸미기';

  @override
  String get renovatePick => '옮길 것을 탭하세요';

  @override
  String renovatePlace(String name) {
    return '이제 $name을(를) 둘 곳을 탭하세요';
  }

  @override
  String get renovateCantGo => '거기에는 둘 수 없어요';

  @override
  String get renovateUnlockFirst => '먼저 잠금을 해제하세요';

  @override
  String get renovateDone => '완료';

  @override
  String get renovateReset => '초기화';

  @override
  String get deskLaptop => '노트북';

  @override
  String get deskNotebook => '공책';

  @override
  String get deskTablet => '태블릿';

  @override
  String get deskBook => '책';

  @override
  String get pickSeat => '빈 의자를 탭해서 앉으세요';

  @override
  String get greetingMecca => '앗살라무 알라이쿰';

  @override
  String get factMecca => '매년 수백만 명의 순례자가 대모스크 한가운데 있는 카바 주위를 돕니다.';

  @override
  String get charDone => '완료';

  @override
  String get charCancel => '취소';

  @override
  String get customColor => '원하는 색';

  @override
  String get outfitStyle => '스타일';

  @override
  String get hairSpiky => '뾰족';

  @override
  String get hairBraids => '땋은 머리';

  @override
  String get hairAfro => '아프로';

  @override
  String get hairMohawk => '모히칸';

  @override
  String get hairWavy => '웨이브';

  @override
  String get itemBeret => '베레모';

  @override
  String get itemBandana => '반다나';

  @override
  String get itemFlower => '꽃';

  @override
  String get itemCrown => '왕관';

  @override
  String get itemRoundGlasses => '동그란 안경';

  @override
  String get itemMustache => '콧수염';

  @override
  String get itemEarrings => '귀걸이';

  @override
  String get itemFreckles => '주근깨';

  @override
  String get outfitHoodie => '후드티';

  @override
  String get outfitCollar => '셔츠';

  @override
  String get outfitJacket => '재킷';

  @override
  String get outfitTie => '넥타이';

  @override
  String get outfitScarf => '목도리';

  @override
  String get townBuild => '마을 꾸미기';

  @override
  String get townHintPick => '무언가 고른 뒤 칸을 누르세요';

  @override
  String townHintPlace(Object name) {
    return '$name을(를) 놓을 칸을 누르세요';
  }

  @override
  String get townHintPaint => '칸을 눌러 칠하고, 다시 누르면 지워요';

  @override
  String get townHintSelected => '돌리거나 치우거나, 새 칸을 눌러 옮기세요';

  @override
  String get townTabBuildings => '건물';

  @override
  String get townTabDecor => '자연';

  @override
  String get townTabGround => '땅';

  @override
  String get townRoad => '길';

  @override
  String get townWater => '연못';

  @override
  String get townErase => '지우개';

  @override
  String get townTurn => '돌리기';

  @override
  String get townRemove => '치우기';

  @override
  String get townOnMap => '배치됨';

  @override
  String get townToPlace => '놓기';

  @override
  String openWithCoins(Object coins) {
    return '$coins코인으로 열기';
  }

  @override
  String get decorTree => '나무';

  @override
  String get decorPine => '소나무';

  @override
  String get decorFlowers => '꽃';

  @override
  String get decorFence => '울타리';

  @override
  String get decorRock => '바위';

  @override
  String get decorKennel => '개집';

  @override
  String get decorDock => '선착장';

  @override
  String get editWorld => '내 세계 편집';

  @override
  String get openRoom => '방 열기';

  @override
  String get openRoomBody => '친구들과 같은 시간에 집중하세요';

  @override
  String get liveNow => '지금';

  @override
  String get openRooms => '열린 방';

  @override
  String get noOpenRooms => '지금 열린 방이 없어요. 첫 테이블을 열어 보세요!';

  @override
  String get sitNext => '같이 앉기';

  @override
  String roomPeople(Object count) {
    return '$count명';
  }

  @override
  String get inviteEmptyTitle => '함께라서 더 좋아요';

  @override
  String get inviteEmptyBody => '친구를 초대해 같은 테이블에서 공부하세요.';

  @override
  String get weeklyGoalTitle => '주간 그룹 목표';

  @override
  String weeklyGoalBody(Object done, Object goal) {
    return '함께 $done / $goal시간';
  }

  @override
  String weeklyGoalDone(Object coins) {
    return '목표 달성! +$coins 🪙';
  }

  @override
  String get shareRoom => '공유';

  @override
  String shareRoomMessage(Object code) {
    return 'Focus: Study Mate에서 내 테이블로 와! 초대 코드: $code';
  }

  @override
  String togetherBonus(Object coins) {
    return '+$coins 🪙 함께 보너스';
  }

  @override
  String get togetherBonusHint => '친구와 끝낸 세션은 코인 +25%';

  @override
  String jointStreak(Object count) {
    return '함께 $count일 연속';
  }

  @override
  String get settingsAbout => '정보';

  @override
  String get privacyPolicy => '개인정보 처리방침';

  @override
  String get adPrivacy => '광고 개인정보 선택';

  @override
  String get supportPage => '지원';

  @override
  String get roomSignInTitle => '함께 공부하려면 로그인하세요';

  @override
  String get roomSignInBody =>
      '친구와 같은 방에서 공부하려면 로그인하세요. 계정 없이 이름만으로 게스트로 참여할 수도 있어요.';

  @override
  String get roomNeedsNickname => '먼저 함께 탭에서 닉네임을 정하세요.';

  @override
  String get signInWithGoogle => 'Google로 로그인';

  @override
  String get orGuest => '또는 계정 없이 참여';

  @override
  String get guestNameHint => '방에서 보일 이름';

  @override
  String get continueAsGuest => '게스트로 계속하기';

  @override
  String get faceMood => '표정';

  @override
  String get moodSmile => '미소';

  @override
  String get moodGrin => '함박웃음';

  @override
  String get moodWink => '윙크';

  @override
  String get moodSurprised => '깜짝';

  @override
  String get moodSleepy => '졸림';

  @override
  String get moodCalm => '차분함';

  @override
  String get widgetPaused => '일시정지됨';

  @override
  String get widgetIdle => '집중할 준비됐나요?';

  @override
  String widgetStreak(int n) {
    return '$n일 연속';
  }

  @override
  String get watchToUnlock => '동영상 보고 잠금 해제';

  @override
  String get adNotReady => '동영상이 아직 준비되지 않았어요. 잠시 후 다시 시도하세요.';

  @override
  String get coinAdTitle => '무료 코인';

  @override
  String coinAdBody(int coins) {
    return '짧은 영상을 보고 코인 $coins개를 받으세요. 3시간마다 한 번 가능해요.';
  }

  @override
  String get coinAdWatch => '영상 보기';

  @override
  String coinAdDone(int coins) {
    return '+$coins 코인!';
  }

  @override
  String get nameNotAllowed => '이 이름은 사용할 수 없어요. 다른 이름을 골라 주세요.';

  @override
  String get termsOfUse => '이용약관';

  @override
  String get signInAgree => '계속하면 이용약관 및 개인정보 처리방침에 동의하게 됩니다.';

  @override
  String get soundCredits => '사운드 출처';

  @override
  String get soundCreditsNote =>
      '집중 사운드에 사용된 녹음으로, 앱에 맞게 자르고 반복 처리했습니다. 탭하면 출처가 열립니다.';
}
