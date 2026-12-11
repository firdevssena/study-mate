/// Pure unlock / reward rules.
library;

import '../../catalog/domain/catalog.dart';

enum UnlockVia { initial, time, coins, ad, purchase }

enum LevelState { unlocked, unlockableByTime, locked }

class ProgressRules {
  const ProgressRules({this.coinsPerMinute = 1});

  /// Phase 3 moves this rule to the server; the client value is only a
  /// preview there.
  final int coinsPerMinute;

  int coinsFor(int creditedMinutes) => creditedMinutes * coinsPerMinute;

  /// A level is open when it is the first one, was explicitly unlocked
  /// (coins/ad/purchase), or enough minutes were studied in the theme.
  bool isUnlocked({
    required Level level,
    required int themeMinutes,
    required Set<String> unlockedIds,
  }) =>
      level.order == 0 ||
      unlockedIds.contains(level.id) ||
      (level.timeUnlock && themeMinutes >= level.requiredMinutes);

  bool canBuy({
    required Level level,
    required int coins,
    required int themeMinutes,
    required Set<String> unlockedIds,
  }) =>
      !isUnlocked(
        level: level,
        themeMinutes: themeMinutes,
        unlockedIds: unlockedIds,
      ) &&
      coins >= level.coinPrice;

  /// Levels newly opened by time after a theme reaches [after] minutes.
  List<Level> newlyUnlockedByTime({
    required StudyTheme theme,
    required int before,
    required int after,
    required Set<String> unlockedIds,
  }) => [
    for (final l in theme.levels)
      if (l.order != 0 &&
          l.timeUnlock &&
          !unlockedIds.contains(l.id) &&
          l.requiredMinutes > before &&
          l.requiredMinutes <= after)
        l,
  ];
}
