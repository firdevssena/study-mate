import '../../catalog/domain/catalog.dart';
import '../../world/domain/world_scene.dart';
import 'social.dart';

/// What a friend has built, as you see it when you visit. Sample friends
/// get a stable world picked from their id.
class FriendWorld {
  const FriendWorld({
    required this.theme,
    required this.minutes,
    required this.items,
    required this.hearts,
  });

  final StudyTheme theme;
  final int minutes;
  final List<PlacedItem> items;

  /// Hearts other visitors have left.
  final int hearts;

  static int _hash(String s) => s.codeUnits.fold(7, (h, c) => (h * 31 + c) & 0x7fffffff);

  static FriendWorld of(Friend f, Catalog catalog) {
    final h = _hash(f.id);
    final pool = [
      for (final t in catalog.visibleThemes)
        if (t.sceneType != SceneType.worldTour) t,
    ];
    final theme = pool[h % pool.length];
    final minutes = 240 + h % 2400;
    return FriendWorld(
      theme: theme,
      minutes: minutes,
      items: [
        for (final l in theme.levels)
          if (l.order == 0 || minutes >= l.requiredMinutes) (levelId: l.id, wilted: false),
      ],
      hearts: 3 + (h ~/ 7) % 40,
    );
  }

  /// The scene at [now]; items were grown a few days apart (orchard trees
  /// need an age).
  WorldScene scene(DateTime now) => WorldSceneRules.build(
        theme: theme,
        themeMinutes: minutes,
        unlockedIds: const {},
        items: items,
        selectedLevelId: '',
        history: [
          for (final (i, it) in items.indexed)
            (levelId: it.levelId, wilted: false, at: now.subtract(Duration(days: 60 - i * 3))),
        ],
      );
}
