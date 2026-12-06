import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:study_mate/features/catalog/domain/catalog.dart';
import 'package:study_mate/features/world/domain/passport.dart';
import 'package:study_mate/features/world/domain/tour.dart';
import 'package:study_mate/features/world/domain/tour_map.dart';

void main() {
  final catalog = Catalog.fromJson(
      jsonDecode(File('assets/catalog/catalog.json').readAsStringSync()) as Map<String, Object?>);
  final tour = catalog.themeById('countries')!;
  final t0 = DateTime.utc(2026, 12, 1, 12);
  var n = 0;
  ({String levelId, DateTime at}) visit(String city) =>
      (levelId: 'countries.$city', at: t0.add(Duration(hours: 3 * n++)));
  setUp(() => n = 0);

  group('map', () {
    test('city pins sit where the projection puts their real coordinates', () {
      for (final l in tour.levels) {
        final p = l.place!;
        final (x, y) = TourRules.project(p.lon!, p.lat!);
        expect(p.x, closeTo(x, 0.0002), reason: l.id);
        expect(p.y, closeTo(y, 0.0002), reason: l.id);
        expect(PassportRules.continents.keys, contains(p.continent), reason: l.id);
      }
    });

    test('projection keeps north up and the equator below Europe', () {
      final (_, eq) = TourRules.project(0, 0);
      final (_, paris) = TourRules.project(2.35, 48.86);
      final (_, sydney) = TourRules.project(151.2, -33.87);
      expect(paris, lessThan(eq));
      expect(sydney, greaterThan(eq));
      expect(TourRules.project(-180, 0).$1, 0);
      expect(TourRules.project(180, 0).$1, 1);
    });

    test('bundled Natural Earth map parses with every layer', () {
      final map = TourMap.fromJson(
          jsonDecode(File('assets/worlds/countries/map.json').readAsStringSync()) as Map<String, Object?>);
      expect(map.land.length, greaterThan(100));
      expect(map.borders, isNotEmpty);
      expect(map.rivers, isNotEmpty);
      expect(map.deserts, isNotEmpty);
      expect(map.mountains, isNotEmpty);
      for (final s in map.land) {
        for (final (x, y) in s) {
          expect(x, inInclusiveRange(-0.01, 1.01));
          expect(y, greaterThan(-0.05));
        }
      }
    });

    test('day/night line: sun overhead at noon UTC near Greenwich', () {
      final (lon, decl) = TourRules.subsolar(DateTime.utc(2026, 6, 21, 12));
      expect(lon, closeTo(0, 1));
      expect(decl, closeTo(23.4, 1));
      final (_, winter) = TourRules.subsolar(DateTime.utc(2026, 12, 21, 12));
      expect(winter, closeTo(-23.4, 1));
    });
  });

  group('flights', () {
    test('great-circle distances are realistic', () {
      expect(TourRules.distanceKm(41.01, 28.98, 48.86, 2.35), closeTo(2250, 60)); // Istanbul–Paris
      expect(TourRules.distanceKm(40.71, -74.0, 35.68, 139.7), closeTo(10850, 150)); // NY–Tokyo
    });

    test('the traveller starts in Istanbul; staying put is not a flight', () {
      final f = PassportRules.flights(tour, [visit('istanbul'), visit('paris'), visit('paris'), visit('rome')]);
      expect(f.map((x) => '${x.from.id}>${x.to.id}'),
          ['countries.istanbul>countries.paris', 'countries.paris>countries.rome']);
    });

    test('sessions out of order are sorted by time', () {
      final a = visit('paris'), b = visit('tokyo');
      final f = PassportRules.flights(tour, [b, a]);
      expect(f.first.to.id, 'countries.paris');
    });
  });

  group('special stamps', () {
    Map<SpecialStamp, DateTime> earned(List<({String levelId, DateTime at})> h,
            {Duration? Function(Level, DateTime)? offset}) =>
        PassportRules.earned(tour, h, utcOffsetAt: offset);

    test('nothing before the first session', () {
      expect(earned(const []), isEmpty);
    });

    test('first session at home: Europe, but no flight yet', () {
      final e = earned([visit('istanbul')]);
      expect(e.keys, [SpecialStamp.europe]);
    });

    test('first flight, continent and the moment each was earned', () {
      final h = [visit('istanbul'), visit('paris'), visit('cairo')];
      final e = earned(h);
      expect(e[SpecialStamp.firstFlight], h[1].at);
      expect(e[SpecialStamp.africa], h[2].at);
      expect(e.containsKey(SpecialStamp.asia), isFalse);
    });

    test('equator crossing and long haul', () {
      final e = earned([visit('rome'), visit('rio')]);
      expect(e.keys, containsAll([SpecialStamp.equator, SpecialStamp.longHaul]));
      expect(earned([visit('paris'), visit('rome')]).containsKey(SpecialStamp.longHaul), isFalse);
    });

    test('homecoming needs a trip away first', () {
      expect(earned([visit('istanbul')]).containsKey(SpecialStamp.homecoming), isFalse);
      final e = earned([visit('paris'), visit('istanbul')]);
      expect(e.containsKey(SpecialStamp.homecoming), isTrue);
    });

    test('kilometre and flight-count milestones', () {
      final h = <({String levelId, DateTime at})>[];
      for (var i = 0; i < 13; i++) {
        h.add(visit(i.isEven ? 'tokyo' : 'new_york')); // ~10,850 km each
      }
      final e = earned(h);
      expect(e[SpecialStamp.explorer10k], h[1].at, reason: 'Istanbul→Tokyo is ~8,950 km; the NY leg crosses 10,000');
      expect(e.containsKey(SpecialStamp.aroundTheWorld), isTrue);
      expect(e[SpecialStamp.frequentFlyer], h[9].at);
      expect(e.containsKey(SpecialStamp.goldFlyer), isFalse);
    });

    test('night landing uses the destination’s local time', () {
      // 12:00 UTC is 21:00 in Tokyo (night) and 07:00 in New York (day).
      final tokyo = (levelId: 'countries.tokyo', at: DateTime.utc(2026, 12, 1, 12));
      final ny = (levelId: 'countries.new_york', at: DateTime.utc(2026, 12, 2, 12));
      Duration offset(Level l, DateTime _) =>
          l.id.endsWith('tokyo') ? const Duration(hours: 9) : const Duration(hours: -5);
      final e = earned([tokyo, ny], offset: offset);
      expect(e[SpecialStamp.nightLanding], tokyo.at);
      expect(earned([tokyo]).containsKey(SpecialStamp.nightLanding), isFalse, reason: 'no time zones, no judgement');
    });

    test('world tour complete after every city', () {
      final h = [for (final l in tour.levels) visit(l.id.split('.').last)];
      final e = earned(h);
      expect(e[SpecialStamp.worldTour], h.last.at);
      for (final c in PassportRules.continents.values) {
        expect(e.containsKey(c), isTrue, reason: '$c');
      }
    });

    test('earnedAt lists only what the latest session earned', () {
      final h = [visit('istanbul'), visit('cairo')];
      final now = PassportRules.earnedAt(earned(h), h.last.at);
      expect(now, containsAll([SpecialStamp.firstFlight, SpecialStamp.africa]));
      expect(now, isNot(contains(SpecialStamp.europe)));
    });

    test('totals for the cover', () {
      final t = PassportRules.totals(tour, [visit('istanbul'), visit('paris'), visit('tokyo')]);
      expect(t.flights, 2);
      expect(t.cities, 3);
      expect(t.continents, 2);
      expect(t.km, greaterThan(11000));
    });
  });
}
