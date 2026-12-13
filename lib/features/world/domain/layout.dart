/// "Renovate": the player rearranges their world by moving each item to
/// another item's spot. A layout maps a level id to the id of the level
/// whose spot it now takes; unlisted levels stay home. Moves are swaps,
/// so every spot always holds exactly one item and nothing overlaps.
library;

import 'dart:convert';
import 'dart:math' as math;

import '../../catalog/domain/catalog.dart';

typedef WorldLayout = Map<String, String>;

class LayoutRules {
  const LayoutRules._();

  /// Worlds that can be renovated. The World Tour follows real geography.
  static bool canRenovate(StudyTheme t) =>
      t.sceneType != SceneType.worldTour && !t.freeBuild;

  /// Which items may trade places: anything on a town grid, any animal in
  /// the zoo; in the free worlds only items that move the same way (a crab
  /// stays on the sea floor, a planet keeps orbiting).
  static String _family(Level l) => switch (l.place?.motion) {
    null => 'tile',
    'crawl' || 'sidestep' || 'perch' => 'floor',
    'cruise' || 'dash' || 'pass' || 'school' => 'water',
    'float' || 'pulse' || 'spin' || 'docked' || 'station' => 'space',
    final m => m,
  };

  static bool compatible(Level a, Level b) => _family(a) == _family(b);

  /// Layout values starting with this name a habitat instead of a spot:
  /// a roaming animal moved there freely.
  static const habitat = '@';

  /// Whether [l] may be sent to any habitat (zoo animals).
  static bool roams(Level l) => l.place?.motion == 'roam';

  /// Moves [a] into the habitat [regionId], leaving its old spot empty.
  static WorldLayout moveToRegion(WorldLayout layout, String a, String regionId) =>
      {...layout, a: '$habitat$regionId'};

  /// The spot [levelId] stands on under [layout].
  static String spotOf(WorldLayout layout, String levelId) =>
      layout[levelId] ?? levelId;

  /// Moves [a] to [b]'s spot and [b] to [a]'s. Entries that end up home
  /// are dropped, so a layout that is back to normal is empty.
  static WorldLayout swap(WorldLayout layout, String a, String b) {
    if (a == b) return layout;
    final next = {...layout};
    final sa = spotOf(layout, a), sb = spotOf(layout, b);
    next[a] = sb;
    next[b] = sa;
    next.removeWhere((k, v) => k == v);
    return next;
  }

  /// [theme] with every level moved to its spot. Only the position moves:
  /// how an item looks and moves stays its own.
  static StudyTheme apply(StudyTheme theme, WorldLayout layout) {
    if (layout.isEmpty || !canRenovate(theme)) return theme;
    final byId = {for (final l in theme.levels) l.id: l};
    // Ignore anything stale (a removed level, a spot taken twice).
    final used = <String>{};
    final moves = <String, Level>{}; // id -> the item at its new place
    for (final e in layout.entries) {
      if (e.value.startsWith(habitat)) {
        final item = byId[e.key];
        final r = theme.freeScene?.region(e.value.substring(habitat.length));
        final p = item?.place;
        if (item == null || r == null || p == null || !roams(item)) return theme;
        moves[e.key] = item.placedAt(Placement(motion: p.motion, x: r.x, y: r.y, region: r.id));
        continue;
      }
      final item = byId[e.key], spot = byId[e.value];
      if (item == null ||
          spot == null ||
          !used.add(e.value) ||
          !compatible(item, spot)) {
        return theme;
      }
      moves[e.key] = item.movedTo(spot);
    }
    return theme.copyWith(
      levels: [
        for (final l in theme.levels)
          moves[l.id] ?? l,
      ],
    );
  }

  /// Worlds that start in a layout of their own, so no two players' towns
  /// look the same.
  static bool startsShuffled(StudyTheme t) => t.id == 'town' && !t.freeBuild;

  /// A random arrangement of [theme]: items trade spots only with items
  /// that move the same way, as with [swap].
  static WorldLayout shuffled(StudyTheme theme, math.Random rnd) {
    final families = <String, List<Level>>{};
    for (final l in theme.levels) {
      (families[_family(l)] ??= []).add(l);
    }
    final out = <String, String>{};
    for (final group in families.values) {
      final spots = [for (final l in group) l.id]..shuffle(rnd);
      for (final (i, l) in group.indexed) {
        if (spots[i] != l.id) out[l.id] = spots[i];
      }
    }
    return out;
  }

  static String encode(WorldLayout l) => jsonEncode(l);

  static WorldLayout decode(String? raw) {
    if (raw == null || raw.isEmpty) return const {};
    try {
      return Map<String, String>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return const {};
    }
  }
}
