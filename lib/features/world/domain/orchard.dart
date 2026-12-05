/// Pure orchard rules: where each planted tree stands, how far a growing
/// tree is, how mature older trees look, which zones are open, the real
/// season (hemisphere-aware) and the time-of-day light.
///
/// One completed focus session plants one tree of the selected fruit (the
/// existing reward rule). Every [groveSize] trees of a fruit merge into a
/// grove, so the number of drawn trees stays bounded.
library;

import '../../catalog/domain/catalog.dart';
import 'world_scene.dart';

/// A planted tree as the orchard needs it.
typedef PlantedTree = ({String levelId, bool wilted, DateTime at});

enum TreeStage { pit, seed, sprout, sapling, tree }

/// Visual only: trees fill out in the days after planting.
enum Maturity { young, growing, full, grand }

enum Season { spring, summer, autumn, winter }

enum DayLight { morning, noon, sunset }

/// One drawn tree, or a grove standing for [count] trees.
class OrchardTree {
  const OrchardTree({
    required this.levelId,
    required this.slot,
    required this.x,
    required this.y,
    required this.count,
    required this.plantedAt,
    required this.maturity,
    this.wilted = false,
    this.stage,
  });

  final String levelId;

  /// Index in its fruit's planting grid.
  final int slot;

  /// Normalised position.
  final double x, y;

  /// 1 = a single tree; more = a grove.
  final int count;

  /// Newest planting it stands for.
  final DateTime plantedAt;
  final Maturity maturity;
  final bool wilted;

  /// Set only for the tree growing in the running session.
  final TreeStage? stage;

  bool get isGrove => count > 1;
}

class OrchardRules {
  const OrchardRules._();

  static const groveSize = 10;

  /// Upper bound on drawn trees (groves count once).
  static const maxDrawn = 80;

  static TreeStage stageFor(double fraction) {
    final f = fraction.clamp(0.0, 1.0);
    return TreeStage.values[(f * 5).floor().clamp(0, 4)];
  }

  static Maturity maturityFor(DateTime plantedAt, DateTime now) {
    final days = now.difference(plantedAt).inHours / 24;
    if (days < 1) return Maturity.young;
    if (days < 3) return Maturity.growing;
    if (days < 7) return Maturity.full;
    return Maturity.grand;
  }

  /// Meteorological seasons; the southern hemisphere is six months off.
  static Season seasonFor(DateTime date, {bool southern = false}) {
    final m = southern ? (date.month + 5) % 12 + 1 : date.month;
    return switch (m) {
      3 || 4 || 5 => Season.spring,
      6 || 7 || 8 => Season.summer,
      9 || 10 || 11 => Season.autumn,
      _ => Season.winter,
    };
  }

  /// Countries (ISO region codes) where seasons are reversed.
  static const southernRegions = {
    'AR', 'AU', 'BO', 'BW', 'CL', 'FJ', 'LS', 'MG', 'MU', 'MW', 'MZ', 'NA', 'NZ', 'PE', 'PY',
    'SZ', 'UY', 'ZA', 'ZM', 'ZW', 'BR',
  };

  static bool isSouthern(String? regionCode) =>
      regionCode != null && southernRegions.contains(regionCode.toUpperCase());

  static DayLight dayLightAt(DateTime local) => switch (local.hour) {
        >= 5 && < 10 => DayLight.morning,
        >= 10 && < 17 => DayLight.noon,
        _ => DayLight.sunset,
      };

  /// A zone opens with the first unlocked fruit that grows in it.
  static Set<String> openZones(WorldScene scene) => {
        for (final p in scene.plots)
          if (p.status != PlotStatus.locked && p.level.place?.region != null) p.level.place!.region!,
      };

  /// Planting spot [i] of a fruit's grid (row by row).
  static Pt slotAt(Placement p, int i) {
    final (cols, rows, dx, dy) = p.grid;
    final cap = cols * rows;
    final s = i.clamp(0, cap - 1);
    final row = s ~/ cols, col = s % cols;
    // Every other row is shifted half a step: looks planted, not printed.
    return (p.x + col * dx + (row.isOdd ? dx / 2 : 0), p.y + row * dy);
  }

  /// All drawn trees of [scene]. [trees] are the planted ones (oldest
  /// first per fruit is not required); [growingFraction] is the running
  /// session's progress when a tree is being planted right now.
  static List<OrchardTree> layout(WorldScene scene, List<PlantedTree> trees, DateTime now,
      {double? growingFraction}) {
    final out = <OrchardTree>[];
    for (final plot in scene.plots) {
      final place = plot.level.place;
      if (place == null) continue;
      final mine = trees.where((t) => t.levelId == plot.level.id).toList()
        ..sort((a, b) => a.at.compareTo(b.at));
      final (cols, rows, _, _) = place.grid;
      final cap = cols * rows;

      // Full groups of ten become groves; the rest stand alone. If the grid
      // overflows, the last spot holds everything left as one grove.
      final groups = <List<PlantedTree>>[];
      final groves = mine.length ~/ groveSize;
      for (var g = 0; g < groves; g++) {
        groups.add(mine.sublist(g * groveSize, (g + 1) * groveSize));
      }
      for (final t in mine.skip(groves * groveSize)) {
        groups.add([t]);
      }
      if (groups.length > cap) {
        final tail = [for (final g in groups.skip(cap - 1)) ...g];
        groups
          ..removeRange(cap - 1, groups.length)
          ..add(tail);
      }
      for (final (i, g) in groups.indexed) {
        final (x, y) = slotAt(place, i);
        final newest = g.last;
        out.add(OrchardTree(
          levelId: plot.level.id,
          slot: i,
          x: x,
          y: y,
          count: g.length,
          plantedAt: newest.at,
          maturity: maturityFor(newest.at, now),
          wilted: g.length == 1 ? newest.wilted : g.any((t) => t.wilted),
        ));
      }

      if (plot.status == PlotStatus.construction && growingFraction != null) {
        final i = groups.length.clamp(0, cap - 1);
        final (x, y) = slotAt(place, i);
        out.add(OrchardTree(
          levelId: plot.level.id,
          slot: i,
          x: x,
          y: y,
          count: 1,
          plantedAt: now,
          maturity: Maturity.young,
          stage: stageFor(growingFraction),
        ));
      }
    }
    out.sort((a, b) => a.y.compareTo(b.y));
    return out.length > maxDrawn ? out.sublist(out.length - maxDrawn) : out;
  }
}
