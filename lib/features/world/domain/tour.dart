/// Pure World Tour rules: where the little plane flies from and to, its
/// arc and heading, and a city's light from its real local time.
library;

import 'dart:math' as math;

import '../../catalog/domain/catalog.dart';
import 'world_scene.dart';

enum CityLight { day, sunset, night }

/// Stamp outlines; every city gets its own.
enum StampShape { circle, oval, hexagon, rounded, octagon, scalloped, diamond, double }

class TourRules {
  const TourRules._();

  /// Local hour → light: day 7–17, sunset 17–20 and 5–7, night otherwise.
  static CityLight lightAt(DateTime utc, Duration offset) {
    final h = utc.toUtc().add(offset).hour;
    if (h >= 7 && h < 17) return CityLight.day;
    if ((h >= 17 && h < 20) || (h >= 5 && h < 7)) return CityLight.sunset;
    return CityLight.night;
  }

  /// The city the plane leaves from to reach [destination]: the most
  /// recently visited other city, else the first city of the tour.
  static String origin(WorldScene scene, String destination) {
    final visits = [...scene.history.where((h) => h.levelId != destination)]
      ..sort((a, b) => a.at.compareTo(b.at));
    if (visits.isNotEmpty) return visits.last.levelId;
    return scene.theme.levels.first.id;
  }

  /// Point on the flight arc at [f] (0–1): a quadratic curve bowed
  /// northwards (up on the map), more for longer flights.
  static Pt planeAt(Pt from, Pt to, double f) {
    final (cx, cy) = control(from, to);
    final k = f.clamp(0.0, 1.0);
    final a = (1 - k) * (1 - k), b = 2 * (1 - k) * k, c = k * k;
    return (a * from.$1 + b * cx + c * to.$1, a * from.$2 + b * cy + c * to.$2);
  }

  static Pt control(Pt from, Pt to) {
    final dist = math.sqrt(math.pow(to.$1 - from.$1, 2) + math.pow(to.$2 - from.$2, 2));
    return ((from.$1 + to.$1) / 2, math.min(from.$2, to.$2) - (0.04 + dist * 0.25));
  }

  /// Direction of travel (radians, 0 = east) at [f].
  static double headingAt(Pt from, Pt to, double f) {
    final a = planeAt(from, to, (f - 0.01).clamp(0.0, 1.0));
    final b = planeAt(from, to, (f + 0.01).clamp(0.0, 1.0));
    if ((b.$1 - a.$1).abs() + (b.$2 - a.$2).abs() < 1e-9) return 0;
    return math.atan2(b.$2 - a.$2, b.$1 - a.$1);
  }

  static StampShape stampFor(Level level) => StampShape.values[level.order % StampShape.values.length];

  /// First visit date per city (oldest planting of that level).
  static Map<String, DateTime> firstVisits(WorldScene scene) {
    final out = <String, DateTime>{};
    for (final h in scene.history) {
      final seen = out[h.levelId];
      if (seen == null || h.at.isBefore(seen)) out[h.levelId] = h.at;
    }
    return out;
  }
}
