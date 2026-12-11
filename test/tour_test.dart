import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study_mate/app.dart';
import 'package:study_mate/core/providers.dart';
import 'package:study_mate/data/app_database.dart';
import 'package:study_mate/features/catalog/data/catalog_repository.dart';
import 'package:study_mate/features/catalog/domain/catalog.dart';
import 'package:study_mate/features/timer/data/notification_service.dart';
import 'package:study_mate/features/world/domain/tour.dart';
import 'package:study_mate/features/world/domain/world_scene.dart';
import 'package:study_mate/features/world/presentation/tour/city_info.dart';
import 'package:study_mate/features/world/presentation/tour/city_screen.dart';
import 'package:study_mate/l10n/generated/app_localizations.dart';

class _Cat implements CatalogSource {
  @override
  Future<Catalog> load() async => Catalog.fromJson(
      jsonDecode(File('assets/catalog/catalog.json').readAsStringSync()) as Map<String, Object?>);
}

class _NoNotif implements SessionNotifier {
  @override
  Future<void> cancelSessionEnd() async {}
  @override
  Future<void> init() async {}
  @override
  Future<void> requestPermission() async {}
  @override
  Future<void> scheduleSessionEnd({required DateTime at, required String title, required String body}) async {}
}

void main() {
  final catalog = Catalog.fromJson(
      jsonDecode(File('assets/catalog/catalog.json').readAsStringSync()) as Map<String, Object?>);
  final tour = catalog.themeById('countries')!;

  WorldScene scene({List<({String levelId, bool wilted, DateTime at})> history = const [], String? selected}) =>
      WorldSceneRules.build(
        theme: tour,
        themeMinutes: 100000,
        unlockedIds: const {},
        items: [for (final h in history) (levelId: h.levelId, wilted: h.wilted)],
        selectedLevelId: selected ?? tour.levels.first.id,
        history: history,
      );

  group('catalog', () {
    test('World Tour: nineteen cities on all seven continents, each with a time zone and a pin', () {
      expect(tour.name.of('tr'), 'Dünya Turu');
      expect(tour.sceneType, SceneType.worldTour);
      expect(tour.levels.map((l) => l.id.split('.').last), [
        'istanbul', 'paris', 'london', 'rome', 'moscow', 'tokyo', 'beijing', 'cairo', 'mecca', 'dubai', 'agra', //
        'new_york', 'san_francisco', 'mexico', 'rio', 'machu_picchu', 'cape_town', 'sydney', 'antarctica',
      ]);
      expect({for (final l in tour.levels) l.place!.continent}, hasLength(7));
      for (final l in tour.levels) {
        final p = l.place!;
        expect(p.tz, isNotNull, reason: l.id);
        expect(p.x, inInclusiveRange(0, 1));
        expect(p.y, inInclusiveRange(0, 1));
      }
      // East of Istanbul is to the right; south is lower.
      double x(String k) => tour.levelById('countries.$k')!.place!.x;
      double y(String k) => tour.levelById('countries.$k')!.place!.y;
      expect(x('tokyo'), greaterThan(x('istanbul')));
      expect(x('new_york'), lessThan(x('paris')));
      expect(y('sydney'), greaterThan(y('cairo')));
    });

    test('every city has a greeting and a fact in both languages', () {
      for (final lang in ['tr', 'en']) {
        final l = lookupAppLocalizations(Locale(lang));
        for (final lv in tour.levels) {
          expect(CityInfo.greeting(l, lv.id), isNotEmpty, reason: '${lv.id} $lang');
          expect(CityInfo.fact(l, lv.id), isNotEmpty, reason: '${lv.id} $lang');
        }
      }
    });

    test('every city has its own stamp design', () {
      final shapes = {for (final l in tour.levels) (TourRules.stampFor(l), CityInfo.inkFor(l.id, l.order))};
      expect(shapes, hasLength(tour.levels.length));
    });
  });

  group('rules', () {
    test('city light follows its own local time', () {
      final noonIstanbul = DateTime.utc(2026, 12, 5, 9); // 12:00 in Istanbul
      expect(TourRules.lightAt(noonIstanbul, const Duration(hours: 3)), CityLight.day);
      expect(TourRules.lightAt(noonIstanbul, const Duration(hours: 9)), CityLight.sunset); // Tokyo 18:00
      expect(TourRules.lightAt(noonIstanbul, const Duration(hours: -5)), CityLight.night); // New York 04:00
      expect(TourRules.lightAt(DateTime.utc(2026, 1, 1, 23), Duration.zero), CityLight.night);
    });

    test('the plane leaves from the last city visited (not the destination)', () {
      final t0 = DateTime(2026, 12, 1);
      final s = scene(history: [
        (levelId: 'countries.istanbul', wilted: false, at: t0),
        (levelId: 'countries.paris', wilted: false, at: t0.add(const Duration(days: 1))),
        (levelId: 'countries.rome', wilted: false, at: t0.add(const Duration(days: 2))),
      ]);
      expect(TourRules.origin(s, 'countries.tokyo'), 'countries.rome');
      expect(TourRules.origin(s, 'countries.rome'), 'countries.paris');
      expect(TourRules.origin(scene(), 'countries.paris'), 'countries.istanbul');
    });

    test('flight arc starts and ends at the cities and bows north', () {
      const a = (0.2, 0.4), b = (0.8, 0.5);
      expect(TourRules.planeAt(a, b, 0), a);
      final end = TourRules.planeAt(a, b, 1);
      expect(end.$1, closeTo(b.$1, 1e-12));
      expect(end.$2, closeTo(b.$2, 1e-12));
      expect(TourRules.planeAt(a, b, 0.5).$2, lessThan(0.4), reason: 'above both cities');
      expect(TourRules.headingAt(a, b, 0.05), lessThan(0), reason: 'climbs at take-off (up = negative y)');
      expect(TourRules.headingAt(a, b, 0.95), greaterThan(0), reason: 'descends to land');
    });

    test('first visits per city', () {
      final t0 = DateTime(2026, 12, 1);
      final v = TourRules.firstVisits(scene(history: [
        (levelId: 'countries.paris', wilted: false, at: t0.add(const Duration(days: 3))),
        (levelId: 'countries.paris', wilted: false, at: t0),
      ]));
      expect(v, {'countries.paris': t0});
    });
  });

  testWidgets('every city paints in day, sunset and night light', (tester) async {
    final clock = ValueNotifier<double>(12.5);
    addTearDown(clock.dispose);
    for (final lv in tour.levels) {
      for (final light in CityLight.values) {
        await tester.pumpWidget(SizedBox(
          width: 390,
          height: 844,
          child: CustomPaint(
            painter: CityPainter(city: CityInfo.key(lv.id), light: light, clock: clock, animate: true),
          ),
        ));
        expect(tester.takeException(), isNull, reason: '${lv.id} $light');
      }
    }
  });

  testWidgets('landing: session ends → stamp + city scene → passport', (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'ui.locale': 'tr', 'game.themeId': 'countries', 'focus.fullscreen': false});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    var now = DateTime(2026, 12, 5, 9);

    Future<void> settle([int rounds = 5, int ms = 300]) async {
      for (var i = 0; i < rounds; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump(Duration(milliseconds: ms));
      }
    }

    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        databaseProvider.overrideWithValue(db),
        catalogSourceProvider.overrideWithValue(_Cat()),
        sessionNotifierProvider.overrideWithValue(_NoNotif()),
        clockProvider.overrideWithValue(() => now),
      ],
      child: const StudyMateApp(),
    ));
    await settle();
    expect(find.text('✈️ Dünya Turu'), findsOneWidget);

    await tester.tap(find.text('Başlat'));
    await settle(2);
    now = now.add(const Duration(minutes: 26));
    await settle(3, 1000);
    await settle(8, 500);
    // The city scene opened with its card, and the result sheet over it.
    expect(find.textContaining('İstanbul'), findsWidgets);
    expect(find.textContaining('Merhaba!'), findsOneWidget);
    expect(find.text('Seans tamamlandı!'), findsOneWidget);
    await tester.tap(find.text('Tamam'));
    await settle(2);

    await tester.tap(find.byTooltip('Pasaport'));
    await settle(3);
    expect(find.text('Pasaport'), findsWidgets);
    expect(find.textContaining('Ziyaret:'), findsOneWidget);
    expect(find.text('Henüz gidilmedi'), findsNWidgets(18));
    expect(find.text('Burada 25 dk çalıştın'), findsOneWidget);

    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
