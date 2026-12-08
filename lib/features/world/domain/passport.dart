/// Pure passport rules: the flights a traveller has made (from the order of
/// their World Tour sessions) and the special stamps those flights earn.
library;

import '../../catalog/domain/catalog.dart';
import 'tour.dart';

/// One leg: a completed session in a different city than the last one.
class Flight {
  const Flight({required this.from, required this.to, required this.at, required this.km});
  final Level from, to;

  /// Landing time (the session's end).
  final DateTime at;
  final double km;

  bool get crossesEquator {
    final a = from.place?.lat, b = to.place?.lat;
    return a != null && b != null && a.sign != b.sign;
  }
}

enum SpecialStamp {
  firstFlight,
  europe,
  asia,
  africa,
  northAmerica,
  southAmerica,
  oceania,
  equator,
  longHaul,
  nightLanding,
  homecoming,
  explorer10k,
  aroundTheWorld,
  frequentFlyer,
  goldFlyer,
  worldTour,
  antarctica,
}

class PassportRules {
  const PassportRules._();

  static const longHaulKm = 8000.0;
  static const explorerKm = 10000.0;

  /// The length of the equator: flying this far is "around the world".
  static const aroundTheWorldKm = 40075.0;
  static const frequentFlights = 10;
  static const goldFlights = 25;

  static const continents = {
    'europe': SpecialStamp.europe,
    'asia': SpecialStamp.asia,
    'africa': SpecialStamp.africa,
    'northAmerica': SpecialStamp.northAmerica,
    'southAmerica': SpecialStamp.southAmerica,
    'oceania': SpecialStamp.oceania,
    'antarctica': SpecialStamp.antarctica,
  };

  static String emoji(SpecialStamp s) => switch (s) {
        SpecialStamp.firstFlight => '🛫',
        SpecialStamp.europe => '🏰',
        SpecialStamp.asia => '🏯',
        SpecialStamp.africa => '🦁',
        SpecialStamp.northAmerica => '🦅',
        SpecialStamp.southAmerica => '🦜',
        SpecialStamp.oceania => '🐨',
        SpecialStamp.antarctica => '🐧',
        SpecialStamp.equator => '🧭',
        SpecialStamp.longHaul => '🌏',
        SpecialStamp.nightLanding => '🌙',
        SpecialStamp.homecoming => '🏡',
        SpecialStamp.explorer10k => '🗺️',
        SpecialStamp.aroundTheWorld => '🌍',
        SpecialStamp.frequentFlyer => '🎫',
        SpecialStamp.goldFlyer => '👑',
        SpecialStamp.worldTour => '🏆',
      };

  /// Sessions in time order → flights. The traveller starts in the tour's
  /// first city; a session in the same city as the last one is not a flight.
  static List<Flight> flights(StudyTheme tour, List<({String levelId, DateTime at})> history) {
    if (tour.levels.isEmpty) return const [];
    final sorted = [...history]..sort((a, b) => a.at.compareTo(b.at));
    var here = tour.levels.first;
    final out = <Flight>[];
    for (final h in sorted) {
      final to = tour.levelById(h.levelId);
      if (to == null || to.id == here.id) continue;
      out.add(Flight(from: here, to: to, at: h.at, km: _km(here, to)));
      here = to;
    }
    return out;
  }

  static double _km(Level a, Level b) {
    final p = a.place, q = b.place;
    if (p?.lat == null || p?.lon == null || q?.lat == null || q?.lon == null) return 0;
    return TourRules.distanceKm(p!.lat!, p.lon!, q!.lat!, q.lon!);
  }

  /// Every special stamp earned so far, with the moment it was earned.
  /// [utcOffsetAt] gives a city's UTC offset at a moment (time zones live
  /// outside the domain); without it, night landings are not judged.
  static Map<SpecialStamp, DateTime> earned(
    StudyTheme tour,
    List<({String levelId, DateTime at})> history, {
    Duration? Function(Level city, DateTime at)? utcOffsetAt,
  }) {
    final out = <SpecialStamp, DateTime>{};
    void earn(SpecialStamp s, DateTime at) => out.putIfAbsent(s, () => at);

    final sorted = [...history]..sort((a, b) => a.at.compareTo(b.at));
    final home = tour.levels.isEmpty ? null : tour.levels.first;
    final visited = <String>{};
    for (final h in sorted) {
      final city = tour.levelById(h.levelId);
      if (city == null) continue;
      visited.add(city.id);
      if (PassportRules.continents[city.place?.continent] case final c?) earn(c, h.at);
      if (visited.length == tour.levels.length) earn(SpecialStamp.worldTour, h.at);
    }

    var km = 0.0;
    var awayFromHome = false;
    for (final (i, f) in flights(tour, history).indexed) {
      earn(SpecialStamp.firstFlight, f.at);
      if (f.crossesEquator) earn(SpecialStamp.equator, f.at);
      if (f.km >= longHaulKm) earn(SpecialStamp.longHaul, f.at);
      km += f.km;
      if (km >= explorerKm) earn(SpecialStamp.explorer10k, f.at);
      if (km >= aroundTheWorldKm) earn(SpecialStamp.aroundTheWorld, f.at);
      if (i + 1 >= frequentFlights) earn(SpecialStamp.frequentFlyer, f.at);
      if (i + 1 >= goldFlights) earn(SpecialStamp.goldFlyer, f.at);
      if (f.to.id == home?.id && awayFromHome) earn(SpecialStamp.homecoming, f.at);
      awayFromHome = f.to.id != home?.id;
      final offset = utcOffsetAt?.call(f.to, f.at);
      if (offset != null && TourRules.lightAt(f.at.toUtc(), offset) == CityLight.night) {
        earn(SpecialStamp.nightLanding, f.at);
      }
    }
    return out;
  }

  /// Stamps that [latest] (the newest session) earned, for the landing.
  static List<SpecialStamp> earnedAt(Map<SpecialStamp, DateTime> earned, DateTime latest) =>
      [for (final e in earned.entries) if (e.value == latest) e.key];

  /// Totals for the passport cover.
  static ({int flights, double km, int cities, int continents}) totals(
      StudyTheme tour, List<({String levelId, DateTime at})> history) {
    final fl = flights(tour, history);
    final cities = {for (final h in history) h.levelId}.where((id) => tour.levelById(id) != null).toSet();
    final conts = {
      for (final id in cities) ?tour.levelById(id)?.place?.continent,
    };
    return (
      flights: fl.length,
      km: fl.fold(0.0, (a, f) => a + f.km),
      cities: cities.length,
      continents: conts.length,
    );
  }
}
